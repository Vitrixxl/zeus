//! x86-64 code generator: instruction selection, register allocation, emission.
//!
//! `isel` turns SSA into machine IR (`mir`) on virtual registers, `layout` orders the blocks, `reuse` drops comparisons whose answer is
//! in the flags already, `chain` orders sums, `live` computes live ranges, `spill` brings the register pressure under what the processor has, `color` chooses registers, `finish` adds the copies that are left and
//! `emit` lays out the frame and encodes.
mod carry;
mod chain;
mod check;
mod color;
mod dump;
mod emit;
mod finish;
mod isel;
mod layout;
mod live;
mod mir;
mod peep;
mod reuse;
mod spill;
mod steps;
mod wrap;

use mir::Mask;
use zeus_ir::{Ctx, Dom, FnAttr, Freq, Func, Loops, Target};
use zeus_obj::{Asm, Code};

/// Buffers reused from one function to the next: one per thread.
#[derive(Default)]
pub struct Scratch {
    m: mir::MFunc,
    isel: isel::Scratch,
    layout: layout::Layout,
    reuse: reuse::Reuse,
    chain: chain::Chain,
    steps: steps::Steps,
    live: live::Live,
    spill: spill::Spill,
    color: color::Color,
    fin: finish::Fin,
    emit: emit::Emit,
    asm: Asm,
    /// Where to write the machine IR of each step, when asked.
    text: Option<String>,
    /// Verify the work of the register allocator (slow, for tests).
    pub check: bool,
}

/// Compiles a function that went through `zeus_legal::run`.
pub fn compile(ctx: &Ctx, f: &Func, target: &Target, s: &mut Scratch) -> Result<Code, String> {
    let r = go(ctx, f, target, s);
    if r.is_err() {
        s.asm.reset();
    }
    r.map_err(|e| format!("{}: {e}", String::from_utf8_lossy(ctx.name(f.sym))))
}

impl Scratch {
    /// Turns parts of the instruction selection off (bits, see `isel::Scratch::off`), to find which one breaks a program.
    pub fn turn_off(&mut self, what: u32) {
        self.isel.off = what;
    }
}

/// The machine IR of a function after each step.
pub fn dump(ctx: &Ctx, f: &Func, target: &Target) -> String {
    let mut s = Scratch { text: Some(String::new()), ..Default::default() };
    let r = compile(ctx, f, target, &mut s);
    let mut out = s.text.unwrap();
    if let Err(e) = r {
        out.push_str(&format!("error: {e}\n"));
    }
    out
}

fn go(ctx: &Ctx, f: &Func, target: &Target, s: &mut Scratch) -> Result<Code, String> {
    s.asm.reset();
    s.isel.cfg.compute(f);
    let dom = Dom::new(&s.isel.cfg);
    let loops = Loops::new(&s.isel.cfg, &dom);
    let freq = Freq::new(ctx, f, &s.isel.cfg, &loops);
    let m = &mut s.m;
    isel::run(ctx, f, target, m, &mut s.isel, &mut s.asm, &dom, &loops, &freq)?;
    s.layout.run(m, s.isel.graph());
    isel::finish(m, &mut s.isel, &s.layout.order);
    if s.isel.off & 512 == 0 {
        s.reuse.run(m);
    }
    if s.isel.off & 1024 == 0 {
        s.chain.run(m);
    }
    if let Some(t) = &mut s.text {
        dump::machine(t, "selected", m, None);
    }

    let l = &mut s.live;
    l.compute_rpo(m);
    l.compute_sets(m);
    if s.isel.off & 1 << 17 == 0 {
        s.steps.rebase(m, l);
    }
    s.steps.run(m, l);
    let mut reserved: Mask = 1 << 4;
    if m.frame_pointer || m.dynamic {
        reserved |= 1 << 5;
    }
    if m.based() {
        reserved |= 1 << 3;
        let rbx = mir::R::phys(3);
        let takes = |i: &mir::MInst| {
            let (u, d, c) = m.implicit(i);
            (u | d | c) & rbx.bit() != 0 || [i.d, i.a, i.b, i.base, i.idx].contains(&rbx) || i.op == mir::O::PCOPY && m.pairs(i).contains(&rbx.0)
        };
        if m.insts.iter().any(takes) || m.sjlj {
            return Err("x64: stackrealign with an alloca of variable size, and rbx already taken (inline assembly, setjmp)".into());
        }
    }
    l.build(m, reserved, None);
    let entry = m.blocks[0].freq;
    let frame = wrap::early(m, l);
    let cost = frame.as_ref().map_or(2.0 * entry, |f| f.1);
    l.budget(m, reserved, cost, frame.as_ref().map(|f| &f.0[..]));
    s.spill.active = false;
    if l.min_room[0] < 0 || l.min_room[1] < 0 {
        s.spill.run(m, l)?;
        l.build(m, l.reserved, Some(&mut s.spill));
        if let Some(t) = &mut s.text {
            dump::machine(t, "spilled", m, None);
        }
    }
    let sp = s.spill.active.then_some(&s.spill);
    s.color.run(m, l, cost)?;
    if let Some(t) = &mut s.text {
        dump::machine(t, "colored", m, Some(&s.color));
    }
    s.fin.traced = s.check;
    s.fin.run(m, l, sp, &s.color);
    if s.check {
        check::run(m, &s.fin)?;
    }
    peep::run(m, &mut s.fin);
    if let Some(t) = &mut s.text {
        dump::last(t, m, &s.fin);
    }
    // (What a naked function overwrites is its own business.)
    let saved = if f.attrs.has(FnAttr::NAKED) { 0 } else { s.color.saved };
    s.emit.run(&mut s.asm, ctx, f, m, l, &mut s.fin, saved)?;
    let mut code = s.asm.finish(f.sym)?;
    code.debug = f.debug.as_ref().map(|d| Box::new(d.renumbered(|_| None)));
    Ok(code)
}
