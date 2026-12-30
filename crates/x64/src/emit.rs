//! Last steps: frame layout, prologue and epilogue, order of the blocks, and encoding.
use crate::finish::Fin;
use crate::live::{Live, NONE};
use crate::mir::*;
use zeus_ir::{Block, Ctx, FnAttr, Func};
use zeus_obj::*;

#[derive(Default)]
pub struct Emit {
    /// Offset of each used slot in the slot area.
    slot_off: Vec<i32>,
    forward: Vec<u32>,
    order: Vec<u32>,
    slot_blocks: Vec<Vec<u64>>,
    /// By place in `order`: does the block deserve to start on a multiple of 16?
    aligned: Vec<bool>,
}

/// Where things are, from rsp (or rbp when `fp`), once the frame is set up.
#[derive(Copy, Clone, Debug)]
struct Frame {
    /// Bytes subtracted from rsp after the pushes.
    size: i32,
    slots: i32,
    allocas: i32,
    incoming: i32,
    /// Registers pushed.
    saved: Mask,
    /// Vector registers to give back, and where they are, 16 bytes each.
    saved_xmm: Mask,
    xmms: i32,
    /// There is a frame pointer: locals are addressed from rbp, unless the stack is realigned.
    fp: bool,
    /// What locals are addressed from.
    base: Reg,
    /// Locals live under rsp.
    red_zone: bool,
    args: i32,
}

/// What `-fstack-protector` puts under the return address: the C library chooses it when the program starts.
const SECRET: Mem = Mem::abs(0x28).seg(Seg::Fs);

/// Order in which the registers to give back are pushed. (After rbx: only for conventions that keep more of them than C's.)
const PUSH: [Reg; 14] = [RBP, R15, R14, R13, R12, RBX, RDI, RSI, RDX, RCX, R8, R9, R10, RAX];

struct Out<'a> {
    a: &'a mut Asm,
    m: &'a MFunc,
    fr: Frame,
    slot_off: &'a [i32],
    /// Label of each final block, then of each jump table made so far.
    labels: Label,
    tables: Vec<Option<Mem>>,
    edge_to: &'a [u32],
    ir_labels: Vec<(u32, u32)>,
    /// Where a function goes whose secret word has changed.
    smashed: Label,
    cfi: bool,
    /// The frame is set up in the block being written.
    framed: bool,
    /// What the unwind table says at this point.
    told: bool,
}

impl Out<'_> {
    fn reg(&self, r: R) -> Reg {
        debug_assert!(r.is_p() || r.is_none(), "{r:?} in the final code");
        Reg(r.0 as u8)
    }
    fn label(&self, b: u32) -> Label {
        Label(self.labels.0 + b)
    }
    fn mem_of(&mut self, x: Addr) -> Mem {
        let mut m = Mem::new(Reg::NONE, Reg::NONE, 1 << x.scale, x.disp);
        let local = self.fr.base;
        match x.base {
            R::NONE => {}
            R::FRAME => (m.base, m.disp) = (local, self.fr.allocas + x.disp - self.unpushed()),
            R::SLOT => (m.base, m.disp) = (local, self.fr.slots + self.slot_off[x.disp as usize] - self.unpushed()),
            R::ARGS => m.base = RSP,
            R::INARG if !self.framed => (m.base, m.disp) = (RSP, 8 + x.disp),
            R::INARG => (m.base, m.disp) = (if self.fr.fp { RBP } else { RSP }, self.fr.incoming + x.disp),
            R::FS => m.seg = Seg::Fs,
            r => m.base = Reg(r.0 as u8),
        }
        if let Some(n) = x.idx.as_sym() {
            let s = self.m.syms[n as usize];
            match s.kind {
                MemKind::Const => {
                    let (off, len) = self.m.consts[s.id as usize];
                    let c = self.a.constant(&self.m.const_bytes[off as usize..(off + len) as usize]);
                    m.kind = c.kind;
                    m.sym = c.sym;
                    m.disp += c.disp;
                }
                MemKind::Table => {
                    let id = s.id as usize;
                    let t = match self.tables[id] {
                        Some(t) => t,
                        None => {
                            let l = self.labels.0;
                            let e = self.edge_to;
                            let t = self.a.jump_table(
                                TableKind::Rel32,
                                self.m.tables[id].iter().map(|&n| Label(l + e[n as usize])),
                            );
                            self.tables[id] = Some(t);
                            t
                        }
                    };
                    m.kind = t.kind;
                    m.sym = t.sym;
                }
                MemKind::Label => {
                    let l = self.ir_label(s.id);
                    m.kind = MemKind::Label;
                    m.sym = l.0;
                }
                k => {
                    m.kind = k;
                    m.sym = s.id;
                }
            }
        } else if x.idx.is_some() {
            m.index = Reg(x.idx.0 as u8);
            if m.scale == 1 && (m.index == RSP || m.disp == 0 && m.base.0 & 7 == 5 && m.index.0 & 7 != 5) {
                std::mem::swap(&mut m.base, &mut m.index);
            }
        }
        m
    }
    /// How far rsp is from where the frame wants it, in a block that runs without: locals under rsp are used there too.
    fn unpushed(&self) -> i32 {
        if self.framed { 0 } else { 8 * self.fr.saved.count_ones() as i32 }
    }
    fn ir_label(&self, b: u32) -> Label {
        let k = self.ir_labels.partition_point(|x| x.0 < b);
        self.label(self.ir_labels[k].1)
    }
    fn mem(&mut self, i: &MInst) -> Mem {
        self.mem_of(i.addr())
    }
    fn b_or_mem(&mut self, i: &MInst) -> Rm {
        if i.has(MFl::MEM) { Rm::M(self.mem(i)) } else { Rm::R(self.reg(i.b)) }
    }
    fn a_or_mem(&mut self, i: &MInst) -> Rm {
        if i.has(MFl::MEM) { Rm::M(self.mem(i)) } else { Rm::R(self.reg(i.a)) }
    }

    fn vector(&mut self, i: &MInst) {
        let (op, y) = (i.op.vop(), i.has(MFl::Y));
        let (d, a) = (self.reg(i.d), self.reg(i.a));
        let imm = i.imm as u8;
        let rm = self.b_or_mem(i);
        let vex = self.a.vex;
        match i.op.shape() {
            Shape::V3 | Shape::V3I => {
                let mut s1 = a;
                if i.a.is_none() {
                    // The upper lanes come from anywhere: from a register that is ready.
                    s1 = d;
                    match rm {
                        Rm::R(r) if r.is_xmm() && vex => s1 = r,
                        Rm::R(r) if r == d => {}
                        _ if vex => {
                            self.a.v(V::Xorps, false, d, d, d);
                        }
                        _ => self.a.v(V::Xorps, false, d, d, d),
                    }
                }
                if i.op.shape() == Shape::V3 {
                    self.a.v(op, y, d, s1, rm);
                } else {
                    self.a.vi(op, y, d, s1, rm, imm);
                }
            }
            Shape::V2 => self.a.v2(op, y, d, rm),
            Shape::V2I => self.a.v2i(op, y, d, rm, imm),
            Shape::Flags => self.a.v2(op, y, a, rm),
            Shape::Store => {
                let to = if i.has(MFl::MEM) { rm } else { Rm::R(d) };
                self.a.v_store(op, y, to, a);
            }
            Shape::StoreI => {
                let to = if i.has(MFl::MEM) { rm } else { Rm::R(d) };
                self.a.v_store_i(op, y, to, a, imm);
            }
            Shape::ShiftI => self.a.v_shift_i(op, y, d, a, imm),
            Shape::Blend => {
                let mask = self.reg(i.idx);
                self.a.v_blend(op, y, d, a, self.reg(i.b), mask);
            }
            Shape::Gather => {
                let (m, mask) = (self.mem(i), self.reg(i.b));
                self.a.v_gather(op, y, d, m, mask);
            }
            Shape::MaskStore => {
                let (m, mask) = (self.mem(i), self.reg(i.b));
                self.a.v_mask_store(op, y, m, mask, a);
            }
            Shape::Fma => self.a.v(op, y, d, a, rm),
        }
    }

    fn inst(&mut self, ctx: &Ctx, f: &Func, i: &MInst) -> Result<(), String> {
        if i.op.is_vec() {
            self.vector(i);
            return Ok(());
        }
        let sz = i.size();
        let (d, a, b) = (self.reg(i.d), self.reg(i.a), self.reg(i.b));
        let alu = |o: O| match o {
            O::ADD | O::ADDM => Alu::Add,
            O::OR | O::ORM => Alu::Or,
            O::ADC | O::ADCM => Alu::Adc,
            O::SBB | O::SBBM => Alu::Sbb,
            O::AND | O::ANDM => Alu::And,
            O::SUB | O::SUBM => Alu::Sub,
            O::XOR | O::XORM => Alu::Xor,
            _ => Alu::Cmp,
        };
        let shift = |o: O| match o {
            O::ROL | O::ROLM => Shift::Rol,
            O::ROR | O::RORM => Shift::Ror,
            O::SHL | O::SHLM => Shift::Shl,
            O::SHR | O::SHRM => Shift::Shr,
            _ => Shift::Sar,
        };
        match i.op {
            O::NOP | O::LABEL | O::UNDEF => {}
            O::COPY => self.a.mov(sz, d, a),
            O::MOVI => self.a.mov_i(d, i.imm64()),
            O::ZERO => self.a.zero(d),
            O::VZERO => self.a.v(V::Xorps, false, d, d, d),
            O::VONES => self.a.v(V::Pcmpeqd, i.has(MFl::Y), d, d, d),
            O::LEA => {
                let m = self.mem(i);
                if m.kind == MemKind::Plain && m.index.is_none() && m.disp == 0 && m.base.is_some() {
                    if d != m.base || sz != Size::Q {
                        self.a.mov(sz, d, m.base);
                    }
                } else {
                    self.a.lea(sz, d, m);
                }
            }
            O::LD => {
                let m = self.mem(i);
                self.a.load(sz, d, m);
            }
            O::MOVZX => {
                let s = self.b_or_mem(i);
                match (sz, s) {
                    (Size::D, Rm::R(r)) => self.a.mov(Size::D, d, r),
                    (Size::D, Rm::M(m)) => self.a.load(Size::D, d, m),
                    _ => self.a.movzx(d, sz, s),
                }
            }
            O::MOVSX => {
                let s = self.b_or_mem(i);
                self.a.movsx(i.size2(), d, sz, s);
            }
            O::ST => {
                let m = self.mem(i);
                if i.has(MFl::IMM) { self.a.store_i(sz, m, i.imm) } else { self.a.store(sz, m, a) }
            }
            O::ADD | O::OR | O::ADC | O::SBB | O::AND | O::SUB | O::XOR => {
                debug_assert_eq!(d, a);
                if i.has(MFl::IMM) {
                    // One byte shorter, and what the flags say does not change but for the carry.
                    if i.imm.unsigned_abs() == 1 && matches!(i.op, O::ADD | O::SUB) && !i.has(MFl::FLAGS) {
                        let up = (i.op == O::ADD) == (i.imm == 1);
                        self.a.un(if up { Un::Inc } else { Un::Dec }, sz, d);
                    } else if i.op == O::ADD && i.imm == 128 && !i.has(MFl::FLAGS) {
                        self.a.alu_i(Alu::Sub, sz, d, -128);
                    } else if i.op == O::SUB && i.imm == 128 && !i.has(MFl::FLAGS) {
                        self.a.alu_i(Alu::Add, sz, d, -128);
                    } else {
                        self.a.alu_i(alu(i.op), sz, d, i.imm);
                    }
                } else {
                    let s = self.b_or_mem(i);
                    self.a.alu(alu(i.op), sz, d, s);
                }
            }
            O::CMP => {
                if i.has(MFl::IMM) {
                    if i.imm == 0 { self.a.test(sz, a, a) } else { self.a.alu_i(Alu::Cmp, sz, a, i.imm) }
                } else {
                    let s = self.b_or_mem(i);
                    self.a.alu(Alu::Cmp, sz, a, s);
                }
            }
            O::TEST => {
                if i.has(MFl::IMM) {
                    let s = self.a_or_mem(i);
                    self.a.test_i(sz, s, i.imm);
                } else if i.has(MFl::MEM) {
                    let m = self.mem(i);
                    self.a.test(sz, m, a);
                } else {
                    self.a.test(sz, a, b);
                }
            }
            O::CMPM | O::ADDM | O::ORM | O::ADCM | O::SBBM | O::ANDM | O::SUBM | O::XORM => {
                let m = self.mem(i);
                if i.has(MFl::LOCK) {
                    self.a.lock();
                }
                if i.has(MFl::IMM) && i.imm.unsigned_abs() == 1 && matches!(i.op, O::ADDM | O::SUBM) && !i.has(MFl::FLAGS) {
                    let up = (i.op == O::ADDM) == (i.imm == 1);
                    self.a.un(if up { Un::Inc } else { Un::Dec }, sz, m);
                } else if i.has(MFl::IMM) {
                    self.a.alu_i(alu(i.op), sz, m, i.imm);
                } else {
                    self.a.alu_mr(alu(i.op), sz, m, a);
                }
            }
            O::IMUL => {
                let s = self.b_or_mem(i);
                self.a.imul(sz, d, s);
            }
            O::IMULI => {
                let s = self.a_or_mem(i);
                self.a.imul_i(sz, d, s, i.imm);
            }
            O::ROL | O::ROR | O::SHL | O::SHR | O::SAR => {
                debug_assert_eq!(d, a);
                if i.has(MFl::IMM) {
                    if i.op == O::SHL && i.imm == 1 && !i.has(MFl::FLAGS) && sz >= Size::D {
                        self.a.alu(Alu::Add, sz, d, d);
                    } else {
                        self.a.shift_i(shift(i.op), sz, d, i.imm as u8);
                    }
                } else {
                    self.a.shift_cl(shift(i.op), sz, d);
                }
            }
            O::ROLM | O::RORM | O::SHLM | O::SHRM | O::SARM => {
                let m = self.mem(i);
                if i.has(MFl::IMM) {
                    self.a.shift_i(shift(i.op), sz, m, i.imm as u8);
                } else {
                    self.a.shift_cl(shift(i.op), sz, m);
                }
            }
            O::SHLX | O::SHRX | O::SARX | O::BZHI | O::BEXTR => {
                let s = self.a_or_mem(i);
                let op = match i.op {
                    O::SHLX => Bmi::Shlx,
                    O::SHRX => Bmi::Shrx,
                    O::SARX => Bmi::Sarx,
                    O::BZHI => Bmi::Bzhi,
                    _ => Bmi::Bextr,
                };
                self.a.bmi(op, sz, d, b, s);
            }
            O::RORX => {
                let s = self.a_or_mem(i);
                self.a.rorx(sz, d, s, i.imm as u8);
            }
            O::SHLD | O::SHRD => {
                let n = i.has(MFl::IMM).then_some(i.imm as u8);
                self.a.shift_double(i.op == O::SHLD, sz, d, b, n);
            }
            O::NEG => self.a.un(Un::Neg, sz, d),
            O::NOT => self.a.un(Un::Not, sz, d),
            O::NEGM | O::NOTM => {
                let m = self.mem(i);
                self.a.un(if i.op == O::NEGM { Un::Neg } else { Un::Not }, sz, m);
            }
            O::MULW | O::IMULW | O::DIV | O::IDIV => {
                let s = self.b_or_mem(i);
                let op = match i.op {
                    O::MULW => Un::Mul,
                    O::IMULW => Un::Imul,
                    O::DIV => Un::Div,
                    _ => Un::Idiv,
                };
                self.a.un(op, sz, s);
            }
            O::CDQ => self.a.fixed(if sz == Size::Q { Fixed::Cqo } else { Fixed::Cdq }),
            O::BSF | O::BSR | O::TZCNT | O::LZCNT | O::POPCNT => {
                let s = self.b_or_mem(i);
                let op = match i.op {
                    O::BSF => BitScan::Bsf,
                    O::BSR => BitScan::Bsr,
                    O::TZCNT => BitScan::Tzcnt,
                    O::LZCNT => BitScan::Lzcnt,
                    _ => BitScan::Popcnt,
                };
                self.a.scan(op, sz, d, s);
            }
            O::BSWAP => self.a.bswap(sz, d),
            O::LDBE => {
                let m = self.mem(i);
                self.a.movbe_load(sz, d, m);
            }
            O::STBE => {
                let m = self.mem(i);
                self.a.movbe_store(sz, m, a);
            }
            O::BT | O::BTS | O::BTR | O::BTC => {
                let op = match i.op {
                    O::BT => BitTest::Bt,
                    O::BTS => BitTest::Bts,
                    O::BTR => BitTest::Btr,
                    _ => BitTest::Btc,
                };
                if i.has(MFl::IMM) { self.a.bt_i(op, sz, a, i.imm as u8) } else { self.a.bt(op, sz, a, b) }
            }
            O::SETCC => self.a.setcc(i.cond(), d),
            O::SETCCM => {
                let m = self.mem(i);
                self.a.setcc(i.cond(), m);
            }
            O::CMOV => {
                let s = self.b_or_mem(i);
                self.a.cmov(i.cond(), sz.max(Size::D), d, s);
            }
            O::ANDN | O::PDEP | O::PEXT => {
                let s = self.b_or_mem(i);
                let op = match i.op {
                    O::ANDN => Bmi::Andn,
                    O::PDEP => Bmi::Pdep,
                    _ => Bmi::Pext,
                };
                self.a.bmi(op, sz, d, a, s);
            }
            O::BLSR | O::BLSI | O::BLSMSK => {
                let s = self.b_or_mem(i);
                let op = match i.op {
                    O::BLSR => Bmi::Blsr,
                    O::BLSI => Bmi::Blsi,
                    _ => Bmi::Blsmsk,
                };
                self.a.bmi(op, sz, d, Reg::NONE, s);
            }
            O::XCHG => {
                if i.has(MFl::MEM) {
                    let m = self.mem(i);
                    self.a.xchg(sz, m, d);
                } else {
                    self.a.xchg(sz, a, b);
                }
            }
            O::XADD => {
                let m = self.mem(i);
                self.a.lock();
                self.a.xadd(sz, m, d);
            }
            O::CMPXCHG => {
                let m = self.mem(i);
                self.a.lock();
                self.a.cmpxchg(sz, m, b);
            }
            O::CMPXCHG16 => {
                let m = self.mem(i);
                self.a.lock();
                self.a.cmpxchg_pair(sz == Size::Q, m);
            }
            O::CRC32 => {
                let s = self.b_or_mem(i);
                self.a.crc32(sz, d, s);
            }
            O::FIXED => self.a.fixed(Fixed::ALL[i.imm as usize]),
            O::PREFETCH => {
                let m = self.mem(i);
                self.a.prefetch(Prefetch::ALL[i.imm as usize], m);
            }
            O::CLFLUSH => {
                let m = self.mem(i);
                self.a.clflush(m);
            }
            O::REPMOVS => self.a.rep_movs(sz),
            O::REPSTOS => self.a.rep_stos(sz),
            O::VZEROUPPER => self.a.fixed(Fixed::Vzeroupper),
            O::CALL => {
                let c = self.m.calls[i.imm as usize];
                if self.m.ymm && !c.ymm {
                    self.a.fixed(Fixed::Vzeroupper);
                }
                let from = self.a.here();
                if i.has(MFl::MEM) {
                    let m = self.mem(i);
                    self.a.call_rm(m);
                } else if let Some(n) = i.idx.as_sym() {
                    let s = self.m.syms[n as usize];
                    let t = call_target(self.a, self.m, s);
                    self.a.call_to(t);
                } else {
                    self.a.call_rm(a);
                }
                if c.unwind != NONE {
                    let to = self.edge_to[c.unwind as usize];
                    self.a.call_site(from, Some((self.label(to), c.action)));
                } else if !c.attrs.has(FnAttr::NOUNWIND) {
                    self.a.call_site(from, None);
                }
                if c.popped != 0 {
                    self.a.alu_i(Alu::Sub, Size::Q, RSP, c.popped as i32);
                }
            }
            O::TAILCALL => {
                if self.m.ymm && !self.m.calls[i.imm as usize].ymm {
                    self.a.fixed(Fixed::Vzeroupper);
                }
                // (Where to go, among them.)
                self.check_guard(self.m.calls[i.imm as usize].uses | [i.a, i.base, i.idx].iter().filter(|r| r.is_p()).fold(0, |m, r| m | r.bit()));
                self.epilogue(false, true);
                if i.has(MFl::MEM) {
                    let m = self.mem(i);
                    self.a.jmp_rm(m);
                } else if let Some(n) = i.idx.as_sym() {
                    let s = self.m.syms[n as usize];
                    let t = call_target(self.a, self.m, s);
                    self.a.jmp_to(t);
                } else {
                    self.a.jmp_rm(a);
                }
            }
            O::RET => {
                if self.m.ymm && !i.has(MFl::Y) {
                    self.a.fixed(Fixed::Vzeroupper);
                }
                self.check_guard(i.disp as Mask);
                self.epilogue(true, true);
            }
            O::JMPR => {
                let s = self.a_or_mem(i);
                self.a.jmp_rm(s);
            }
            O::UD2 => self.a.fixed(Fixed::Ud2),
            O::SJSET => {
                let m = self.mem(i);
                let l = self.ir_label(i.imm as u32);
                // Any register will do, but that of the address.
                let t = if m.base == RAX || m.index == RAX { RCX } else { RAX };
                self.a.lea(Size::Q, t, Mem::label(l));
                self.a.store(Size::Q, m, t);
            }
            O::SJJMP => {
                let sp = self.reg(i.base);
                self.a.mov(Size::Q, RBP, b);
                self.a.mov(Size::Q, RSP, sp);
                self.a.jmp_rm(a);
            }
            O::MXCSR => {
                let m = self.mem(i);
                self.a.mxcsr(i.imm == 0, m);
            }
            O::DYNALLOC => {
                // rsp -= a, page by page; d = the bottom, above the outgoing arguments.
                let (more, done) = (self.a.label(), self.a.label());
                self.a.bind(more);
                self.a.alu_i(Alu::Cmp, Size::Q, d, 4096);
                self.a.jcc(Cc::B, done);
                self.a.alu_i(Alu::Sub, Size::Q, RSP, 4096);
                self.a.store_i(Size::Q, Mem::base(RSP, 0), 0);
                self.a.alu_i(Alu::Sub, Size::Q, d, 4096);
                self.a.jmp(more);
                self.a.bind(done);
                self.a.alu(Alu::Sub, Size::Q, RSP, d);
                self.align_args();
                self.a.lea(Size::Q, d, Mem::base(RSP, self.fr.args));
            }
            O::GETSP => self.a.mov(Size::Q, d, RSP),
            O::SETSP => self.a.mov(Size::Q, RSP, a),
            O::FRAMEADDR => {
                let m = Mem::base(if self.fr.fp { RBP } else { RSP }, self.fr.incoming - 8);
                match i.imm {
                    0 => self.a.lea(Size::Q, d, m),
                    1 => self.a.mov(Size::Q, d, RBP),
                    _ => self.a.load(Size::Q, d, m),
                }
            }
            O::VASAVE => {
                let base = self.mem_of(Addr::base(R::FRAME, i.disp));
                for (k, r) in [RDI, RSI, RDX, RCX, R8, R9].into_iter().enumerate() {
                    self.a.store(Size::Q, base.offset(8 * k as i32), r);
                }
                if i.imm != 0 {
                    let skip = self.a.label();
                    self.a.test(Size::B, RAX, RAX);
                    self.a.jcc(Cc::E, skip);
                    for k in 0..8 {
                        self.a.v_store(V::Movaps, false, base.offset(48 + 16 * k), Reg::xmm(k as u8));
                    }
                    self.a.bind(skip);
                }
            }
            O::X87LD => {
                let m = self.mem(i);
                self.a.x87_m(X87m::ALL[i.imm as usize], m);
            }
            O::X87ST => {
                let m = self.mem(i);
                self.a.x87_m(X87m::ALL[i.imm as usize], m);
            }
            O::X87OP => {
                if i.imm >= 1000 { self.a.x87_z(X87z::ALL[i.imm as usize - 1000]) } else { self.a.x87(X87::ALL[i.imm as usize], i.disp as u8) }
            }
            O::TLSGD => {
                let s = self.m.syms[i.idx.as_sym().unwrap() as usize];
                self.a.tls_general_dynamic(zeus_ir::Sym(s.id));
            }
            O::TLSLD => {
                let s = self.m.syms[i.idx.as_sym().unwrap() as usize];
                self.a.tls_local_dynamic(zeus_ir::Sym(s.id));
            }
            O::ASM => self.inline_asm(ctx, f, i)?,
            _ => return Err(format!("x64: cannot emit {}", i.op.name())),
        }
        Ok(())
    }

    fn inline_asm(&mut self, ctx: &Ctx, f: &Func, i: &MInst) -> Result<(), String> {
        use inline::Arg;
        let x = &self.m.asms[i.imm as usize];
        let mut args = Vec::with_capacity(x.ops.len());
        for o in &x.ops {
            args.push(match *o {
                AsmOp::Reg(r, s) => Arg::Reg(Reg(r), s),
                AsmOp::Vec(r, y) => Arg::Vec(Reg(r), y),
                AsmOp::St(n) => Arg::St(n),
                AsmOp::Mem(m) => Arg::Mem(self.mem_of(m), None),
                AsmOp::Imm(v) => Arg::Imm(v),
                AsmOp::Sym(s, off) => Arg::Sym(zeus_ir::Sym(s), off),
                AsmOp::Label(b) => Arg::Label(self.ir_label(b.0)),
            });
        }
        let t = &f.asms[x.id as usize];
        inline::assemble(self.a, ctx, &t.template, t.intel, &args)
    }

    fn align_args(&mut self) {
        if self.m.args_align > 16 {
            self.a.alu_i(Alu::And, Size::Q, RSP, -(self.m.args_align as i32));
        }
    }
    fn prologue(&mut self, probe: bool) {
        self.set_up(probe);
        self.align_args();
        if self.fr.base == RBX {
            self.a.mov(Size::Q, RBX, RSP);
        }
        if let Some(at) = self.m.guard {
            let m = self.mem_of(Addr::base(R::FRAME, at));
            let t = Reg(self.m.scratch().trailing_zeros() as u8);
            self.a.load(Size::Q, t, SECRET);
            self.a.store(Size::Q, m, t);
        }
        self.xmms(true);
    }
    /// The secret word is still the same, or the function does not return. `busy`: registers that somebody still reads.
    fn check_guard(&mut self, busy: Mask) {
        if let Some(at) = self.m.guard {
            let m = self.mem_of(Addr::base(R::FRAME, at));
            let t = [R11, R10, RBX, RAX, RCX, RDX, RSI, RDI, R8, R9].into_iter().find(|r| (busy | self.m.kept) >> r.0 & 1 == 0).unwrap_or(R11);
            self.a.load(Size::Q, t, m);
            self.a.alu(Alu::Cmp, Size::Q, t, SECRET);
            self.a.jcc(Cc::Ne, self.smashed);
        }
    }
    /// Saves the vector registers to give back, or brings them back.
    fn xmms(&mut self, save: bool) {
        let base = self.fr.base;
        for (k, r) in (0..16u8).filter(|r| self.fr.saved_xmm >> (16 + r) & 1 != 0).enumerate() {
            let m = Mem::base(base, self.fr.xmms + 16 * k as i32);
            if save { self.a.v_store(V::Movups, false, m, Reg::xmm(r)) } else { self.a.v2(V::Movups, false, Reg::xmm(r), m) }
        }
    }
    fn set_up(&mut self, probe: bool) {
        let mut cfa = 8;
        for r in PUSH {
            if self.fr.saved >> r.0 & 1 != 0 {
                self.a.push(r);
                cfa += 8;
                if self.cfi {
                    // (Once it is rbp + 16, the CFA no longer moves.)
                    if !self.fr.fp || r == RBP {
                        self.a.cfi(Cfi::CfaOffset(cfa));
                    }
                    self.a.cfi(Cfi::Save(r, -cfa));
                }
                if r == RBP && self.fr.fp {
                    self.a.mov(Size::Q, RBP, RSP);
                    if self.cfi {
                        self.a.cfi(Cfi::CfaReg(RBP));
                    }
                }
            }
        }
        if self.m.realign {
            self.a.alu_i(Alu::And, Size::Q, RSP, -16);
        }
        let n = self.fr.size;
        if n == 0 || self.fr.red_zone {
            return;
        }
        if n == 8 {
            self.a.push(RAX);
        } else if n < 4096 || !probe {
            self.a.alu_i(Alu::Sub, Size::Q, RSP, n);
        } else {
            let (pages, rest) = (n / 4096, n % 4096);
            if pages <= 4 {
                for _ in 0..pages {
                    self.a.alu_i(Alu::Sub, Size::Q, RSP, 4096);
                    self.a.store_i(Size::Q, Mem::base(RSP, 0), 0);
                }
            } else {
                let l = self.a.label();
                let t = Reg(self.m.scratch().trailing_zeros() as u8);
                self.a.lea(Size::Q, t, Mem::base(RSP, -(pages * 4096)));
                self.a.bind(l);
                self.a.alu_i(Alu::Sub, Size::Q, RSP, 4096);
                self.a.store_i(Size::Q, Mem::base(RSP, 0), 0);
                self.a.alu(Alu::Cmp, Size::Q, RSP, t);
                self.a.jcc(Cc::Ne, l);
            }
            if rest != 0 {
                self.a.alu_i(Alu::Sub, Size::Q, RSP, rest);
            }
        }
        if self.cfi && !self.fr.fp {
            self.a.cfi(Cfi::CfaOffset(cfa + n));
        }
    }

    /// Undoes the prologue. `last`: the function ends here, so that the blocks after it keep the frame.
    fn epilogue(&mut self, ret: bool, last: bool) {
        if !self.framed {
            if ret {
                self.a.ret();
            }
            return;
        }
        self.xmms(false);
        let pushed = PUSH.iter().filter(|r| self.fr.saved >> r.0 & 1 != 0).count() as i32;
        let n = if self.fr.red_zone { 0 } else { self.fr.size };
        let touches = pushed != 0 || n != 0;
        if self.cfi && touches && last {
            self.a.cfi(Cfi::Remember);
        }
        let mut cfa = 8 + 8 * pushed;
        if self.fr.fp {
            if self.m.dynamic || self.m.realign || n != 0 {
                let m = Mem::base(RBP, -8 * (pushed - 1));
                if m.disp == 0 { self.a.mov(Size::Q, RSP, RBP) } else { self.a.lea(Size::Q, RSP, m) }
            }
        } else if n != 0 {
            // One byte instead of four; rsi never holds a result (rax, rdx and rcx can).
            if n == 8 && ret && self.m.kept >> RSI.0 & 1 == 0 { self.a.pop(RSI) } else { self.a.alu_i(Alu::Add, Size::Q, RSP, n) }
            if self.cfi {
                self.a.cfi(Cfi::CfaOffset(cfa));
            }
        }
        for r in PUSH.into_iter().rev() {
            if self.fr.saved >> r.0 & 1 != 0 {
                self.a.pop(r);
                cfa -= 8;
                if self.cfi {
                    if !last {
                        self.a.cfi(Cfi::Restore(r));
                    }
                    if self.fr.fp {
                        if r == RBP {
                            self.a.cfi(Cfi::DefCfa(RSP, 8));
                        }
                    } else {
                        self.a.cfi(Cfi::CfaOffset(cfa));
                    }
                }
            }
        }
        if ret {
            self.a.ret();
        }
        if self.cfi && touches && last {
            self.a.cfi(Cfi::Recall);
        }
    }
    /// Brings the unwind table in line with the state of the block that starts here.
    fn tell(&mut self, framed: bool) {
        if self.told == framed || !self.cfi {
            self.told = framed;
            return;
        }
        self.told = framed;
        let mut cfa = 8;
        for r in PUSH {
            if self.fr.saved >> r.0 & 1 != 0 {
                cfa += 8;
                self.a.cfi(if framed { Cfi::Save(r, -cfa) } else { Cfi::Restore(r) });
            }
        }
        if !self.fr.red_zone {
            cfa += self.fr.size;
        }
        self.a.cfi(Cfi::CfaOffset(if framed { cfa } else { 8 }));
    }
}

fn call_target(a: &mut Asm, m: &MFunc, s: SymRef) -> RelTarget {
    match s.kind {
        MemKind::Name => {
            let (off, len) = m.consts[s.id as usize];
            RelTarget::Name(a.name(&m.const_bytes[off as usize..(off + len) as usize]))
        }
        _ => RelTarget::Sym(zeus_ir::Sym(s.id)),
    }
}

/// Does this instruction only work once the frame is set up? `under`: locals can be reached under rsp from outside of it.
fn needs_frame(m: &MFunc, i: &MInst, saved: Mask, under: bool) -> bool {
    if matches!(i.op, O::CALL | O::TLSGD | O::TLSLD | O::ASM | O::FRAMEADDR | O::VASAVE | O::SJSET) {
        return true;
    }
    let r = [i.d, i.a, i.b, i.base, i.idx];
    r.iter().any(|r| r.is_p() && r.0 < 16 && saved & r.bit() != 0)
        || !under && matches!(i.base, R::FRAME | R::SLOT | R::ARGS)
        || i.op.flags().has(OFl::IMPL) && m.implicit(i).2 & saved != 0
}

impl Emit {
    /// Gives an offset to each spill slot; two values never needed in a same block can share one. Returns the size.
    fn slots(&mut self, m: &MFunc, l: &Live, fin: &Fin) -> i32 {
        self.slot_off.clear();
        self.slot_off.resize(m.vregs.len() + 2, 0);
        // Colors, by size: (log2 of the bytes, offset, blocks where it is busy).
        let words = m.blocks.len().div_ceil(64);
        let mut colors: Vec<(u8, i32)> = Vec::new();
        let mut size = 0i32;
        let mut mine = vec![0u64; words];
        self.slot_blocks.clear();
        // Those that share a slot, one after the other.
        let mut family: Vec<(u32, u32)> = (fin.home.iter().zip(0..)).filter(|x| fin.slots[*x.0 as usize]).map(|(&h, v)| (h, v)).collect();
        family.sort_unstable();
        // The biggest first, so that nothing needs padding.
        for want in [5u8, 4, 3, 2] {
            for all in family.chunk_by(|a, b| a.0 == b.0) {
                let home = all[0].0 as usize;
                if m.vregs[home].size != want {
                    continue;
                }
                mine.fill(0);
                for &(_, v) in all {
                    let v = v as usize;
                    let def = l.def_block[v] as usize;
                    if l.def_block[v] == NONE {
                        continue;
                    }
                    mine[def / 64] |= 1 << (def % 64);
                    // Phis are written at the end of the predecessors.
                    let bl = &m.blocks[def];
                    if m.phis[bl.phis.0 as usize..bl.phis.1 as usize].contains(&R::virt(v as u32)) {
                        for &e in m.pred_edges(def) {
                            let p = m.edges[e as usize].from as usize;
                            mine[p / 64] |= 1 << (p % 64);
                        }
                    }
                    if l.gnum[v] != NONE {
                        for b in 0..m.blocks.len() {
                            if l.is_live_in(b, v) {
                                mine[b / 64] |= 1 << (b % 64);
                            }
                        }
                    }
                }
                let hit = (if m.setjmp { &[][..] } else { &colors[..] })
                    .iter()
                    .enumerate()
                    .rev()
                    .take(64)
                    .find(|(k, c)| c.0 == want && self.slot_blocks[*k].iter().zip(&mine).all(|(a, b)| a & b == 0))
                    .map(|(k, _)| k);
                let k = hit.unwrap_or_else(|| {
                    colors.push((want, size));
                    size += 1 << want;
                    self.slot_blocks.push(vec![0; words]);
                    colors.len() - 1
                });
                self.slot_blocks[k].iter_mut().zip(&mine).for_each(|(a, b)| *a |= b);
                self.slot_off[home] = colors[k].1;
            }
        }
        if fin.scratch_slot {
            size = (size + 15) & !15;
            self.slot_off[m.vregs.len()] = size;
            self.slot_off[m.vregs.len() + 1] = size + 32;
            size += 64;
        }
        size
    }

    #[allow(clippy::too_many_arguments)]
    pub fn run(
        &mut self,
        a: &mut Asm,
        ctx: &Ctx,
        f: &Func,
        m: &MFunc,
        l: &Live,
        fin: &mut Fin,
        saved: Mask,
    ) -> Result<(), String> {
        let slots = self.slots(m, l, fin);
        // Nothing but the body: no prologue, no epilogue.
        let naked = f.attrs.has(FnAttr::NAKED);
        if naked && (m.dynamic || slots as u32 + m.alloca_size + m.args_size > 0) {
            return Err("x64: naked function that needs a frame".into());
        }
        let fp = (m.frame_pointer || m.dynamic) && !naked;
        let saved = saved | if fp { 1 << RBP.0 } else { 0 } | if m.based() { 1 << RBX.0 } else { 0 };
        let (saved, saved_xmm) = (saved & GPRS, saved & XMMS);
        let pushed = saved.count_ones() as i32;
        let args = (m.args_size as i32 + 15) & !15;
        // From the bottom: outgoing arguments, slots (biggest first), allocas.
        let locals = ((slots + 15) & !15) + m.alloca_size as i32 + 16 * saved_xmm.count_ones() as i32;
        let mut size = args + locals;
        let leaf = !m.calls_any && !m.dynamic && !m.realign && !m.special && !f.attrs.has(FnAttr::NOREDZONE);
        let red_zone = leaf && size <= 128 - 8 && size > 0;
        // Keep rsp a multiple of 16 when something needs it.
        if size > 0 || m.calls_any && !naked {
            let mis = (8 + 8 * pushed + size) & 15;
            if m.calls_any || mis != 0 {
                size += (16 - mis) & 15;
            }
        }
        if m.realign {
            size = (args + locals + 15) & !15;
        }
        let from_rbp = fp && !m.realign;
        let fr = Frame {
            size,
            slots: if from_rbp { -(8 * (pushed - 1)) - size + args } else { args } - if red_zone && !fp { size } else { 0 },
            allocas: 0,
            saved_xmm,
            xmms: 0,
            incoming: if fp { 16 } else { 8 + 8 * pushed + if red_zone { 0 } else { size } },
            saved,
            fp,
            base: if m.based() { RBX } else if from_rbp { RBP } else { RSP },
            red_zone,
            args,
        };
        let allocas = fr.slots + ((slots + 15) & !15);
        let fr = Frame { allocas, xmms: allocas + m.alloca_size as i32, ..fr };
        let cfi = f.attrs.has(FnAttr::UWTABLE) || !f.attrs.has(FnAttr::NOUNWIND);
        a.vex = m.vex;
        a.uwtable = cfi;
        a.personality = f.personality;

        // (With a secret word, all the ways out go through the frame.)
        let wrap = if fp || m.special || m.guard.is_some() || saved == 0 && (red_zone || size == 0) {
            None
        } else {
            let under = red_zone && size + 8 * pushed <= 128;
            let needs: Vec<bool> = (fin.blocks.iter())
                .map(|b| b.pad.is_some() || b.keeps & saved != 0 || fin.insts[b.first as usize..b.end as usize].iter().any(|i| needs_frame(m, i, saved, under)))
                .collect();
            crate::wrap::plan(m, fin, needs, !under)
        };
        let wrap = wrap.map(|w| fin.wrap(m, w));
        fin.duplicate_ends(m, &f.addr_taken, |b| wrap.as_ref().is_none_or(|w| w[b]), pushed as usize + (size != 0 && !red_zone) as usize);
        self.place(m, fin);
        fin.repeat_latches(&self.order, &self.forward);
        fin.edge_to.iter_mut().for_each(|t| *t = self.forward[*t as usize]);
        self.align(m, fin);
        let labels = a.labels(fin.blocks.len() as u32);
        let mut ir_labels: Vec<(u32, u32)> = (fin.blocks.iter().enumerate())
            .filter(|b| b.1.ir != NONE)
            .map(|(n, b)| (b.ir, self.forward[n]))
            .collect();
        ir_labels.sort_unstable();
        let smashed = a.label();
        let mut o = Out {
            a,
            m,
            fr,
            slot_off: &self.slot_off,
            labels,
            tables: vec![None; m.tables.len()],
            edge_to: &fin.edge_to,
            ir_labels,
            smashed,
            cfi,
            framed: true,
            told: false,
        };
        o.a.align_func(4);
        for (k, &b) in self.order.iter().enumerate() {
            let bl = fin.blocks[b as usize];
            if k > 0 && self.aligned[k] {
                o.a.align_to(4, 15);
            }
            o.a.bind(o.label(b));
            let framed = wrap.as_ref().is_none_or(|w| w[b as usize]);
            if k == 0 && framed {
                o.prologue(f.attrs.has(FnAttr::PROBESTACK));
                o.told = true;
            } else {
                o.tell(framed);
            }
            o.framed = framed;
            for n in bl.first..bl.end {
                let i = &fin.insts[n as usize];
                if i.place != 0 {
                    o.a.from_place(i.place);
                }
                match i.op {
                    O::ENTER => {
                        o.prologue(f.attrs.has(FnAttr::PROBESTACK));
                        (o.framed, o.told) = (true, true);
                    }
                    O::LEAVE => {
                        o.framed = true;
                        o.epilogue(false, false);
                        (o.framed, o.told) = (false, false);
                    }
                    _ => o.inst(ctx, f, i)?,
                }
            }
            let next = self.order.get(k + 1).copied().unwrap_or(NONE);
            let [t, e] = bl.to.map(|t| if t == NONE { NONE } else { self.forward[t as usize] });
            match bl.term {
                Term::End => {
                }
                Term::Jmp | Term::Invoke => {
                    if t != next {
                        o.a.jmp(o.label(t));
                    }
                }
                Term::If(cc) => {
                    if t == e {
                        if t != next {
                            o.a.jmp(o.label(t));
                        }
                    } else if t == next {
                        o.a.jcc(cc.inverse(), o.label(e));
                    } else if e != next && bl.prob < 0.5 {
                        // Neither follows: the likely one in a single jump.
                        o.a.jcc(cc.inverse(), o.label(e));
                        o.a.jmp(o.label(t));
                    } else {
                        o.a.jcc(cc, o.label(t));
                        if e != next {
                            o.a.jmp(o.label(e));
                        }
                    }
                }
                Term::IfOeq => {
                    if t == e {
                        if t != next {
                            o.a.jmp(o.label(t));
                        }
                    } else {
                        o.a.jcc(Cc::Ne, o.label(e));
                        if e == next {
                            o.a.jcc(Cc::Np, o.label(t));
                        } else {
                            o.a.jcc(Cc::P, o.label(e));
                            if t != next {
                                o.a.jmp(o.label(t));
                            }
                        }
                    }
                }
            }
        }
        if m.guard.is_some() {
            o.tell(true);
            o.a.bind(smashed);
            let name = o.a.name(b"__stack_chk_fail");
            o.a.call_to(RelTarget::Name(name));
        }
        for &b in &f.addr_taken {
            if o.ir_labels.binary_search_by_key(&b.0, |x| x.0).is_ok() {
                let l = o.ir_label(b.0);
                o.a.export_block(Block(b.0), l);
            }
        }
        Ok(())
    }

    /// Aligns the blocks that hot jumps go back to, unless the padding would itself be run often: the block before falls through.
    fn align(&mut self, m: &MFunc, fin: &Fin) {
        let mut at = vec![NONE; fin.blocks.len()];
        self.order.iter().zip(0..).for_each(|(&b, k)| at[b as usize] = k);
        // How often control comes from further down, and from right above.
        let mut ways = vec![(0f32, 0f32); self.order.len()];
        let mut go = |k: u32, t: u32, f: f32, falls: bool| {
            let t = at[self.forward[t as usize] as usize];
            if t != NONE && t <= k {
                ways[t as usize].0 += f;
            } else if t == k + 1 && falls {
                ways[t as usize].1 += f;
            }
        };
        for (&b, k) in self.order.iter().zip(0..) {
            let bl = &fin.blocks[b as usize];
            match bl.term {
                Term::End => {
                    if (b as usize) < m.blocks.len() {
                        for (n, e) in (m.blocks[b as usize].succs.0..).zip(m.succs(b as usize)) {
                            go(k, fin.edge_to[n as usize], bl.freq * e.prob, false);
                        }
                    }
                }
                Term::Jmp | Term::Invoke => go(k, bl.to[0], bl.freq, true),
                Term::If(_) | Term::IfOeq => {
                    go(k, bl.to[0], bl.freq * bl.prob, true);
                    go(k, bl.to[1], bl.freq * (1.0 - bl.prob), true);
                }
            }
        }
        self.aligned.clear();
        self.aligned.extend(ways.iter().map(|&(back, fall)| back > 1.0 && fall <= 0.25 * back));
    }

    /// Final order: that of the machine blocks, those made for edges put where they cost the least, empty ones skipped.
    fn place(&mut self, m: &MFunc, fin: &Fin) {
        let n = fin.blocks.len();
        self.forward.clear();
        self.forward.extend(0..n as u32);
        for b in 1..n {
            let mut t = b;
            // Follow empty blocks (a loop of nothing else stops anywhere).
            for _ in 0..n {
                let x = &fin.blocks[t];
                if x.first != x.end || x.term != Term::Jmp || x.pad.is_some() || x.to[0] == t as u32 {
                    break;
                }
                // Blocks done before know where they lead.
                t = if t < b { self.forward[t] as usize } else { x.to[0] as usize };
                if t == b {
                    break;
                }
            }
            self.forward[b] = t as u32;
        }
        // Several ways into a loop of empty blocks end at the same one.
        for b in 1..n {
            let t = self.forward[b] as usize;
            self.forward[b] = self.forward[t];
        }
        self.order.clear();
        let first_extra = m.blocks.len();
        let mut late = Vec::new();
        let mut at = 0;
        let mut by_source: Vec<(u32, u32, f32)> = Vec::new();
        for e in 0..m.edges.len() {
            let to = fin.edge_to[e];
            if to as usize >= first_extra && !fin.wrapped.iter().any(|w| w.1 == to) {
                by_source.push((m.edges[e].from, to, m.edges[e].prob));
            }
        }
        by_source.extend_from_slice(&fin.wrapped);
        by_source.sort_by_key(|x| x.0);
        for b in 0..first_extra {
            if self.forward[b] != b as u32 && b != 0 || fin.dead[b] {
                continue;
            }
            self.order.push(b as u32);
            while at < by_source.len() && by_source[at].0 < b as u32 {
                at += 1;
            }
            for x in by_source[at..].iter().take_while(|x| x.0 == b as u32) {
                // Little to tell which way is taken, and this one leads where many do (the slow path of an interpreter, an error): what follows stays in a row, or
                // the copies of the other way would be jumped over at each pass. (Two or three ways in are those of an `if` or a loop: the usual one, maybe.)
                let bl = &fin.blocks[b];
                let aside = (0.5..0.7).contains(&x.2) && matches!(bl.term, Term::If(_) | Term::IfOeq) && {
                    let to = fin.blocks[x.1 as usize].to[0] as usize;
                    let next = (b + 1..first_extra).find(|&n| self.forward[n] == n as u32 && !fin.dead[n]).map(|n| n as u32);
                    let other = bl.to.iter().find(|&&t| t != x.1).map(|&t| self.forward[t as usize]);
                    to < first_extra && m.pred_edges(to).len() >= 4 && next == other
                };
                if x.2 >= 0.5 && !aside && matches!(fin.blocks[b].term, Term::If(_) | Term::IfOeq | Term::Jmp) {
                    self.order.push(x.1);
                } else {
                    late.push(x.1);
                }
            }
        }
        // What follows an edge block, or a block that was skipped.
        self.order.extend(late.iter().filter(|&&b| !fin.dead[b as usize]));
        let mut placed = vec![false; n];
        self.order.iter().for_each(|&b| placed[b as usize] = true);
        for b in first_extra..n {
            if !placed[b] && self.forward[b] == b as u32 && !fin.dead[b] {
                self.order.push(b as u32);
            }
        }

    }
}
