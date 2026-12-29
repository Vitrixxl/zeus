//! Every small program of `tests/ll` through all the phases, checked after each one. What they compute is compared by `check.py`.
use zeus_ir::{Target, print_func, verify_func};
use zeus_loops::{LoopOpt, Phase};

fn each_module(run: impl Fn(&str, zeus_ir::Module)) {
    let dir = concat!(env!("CARGO_MANIFEST_DIR"), "/../../tests/ll");
    let mut files: Vec<_> = std::fs::read_dir(dir).unwrap().map(|e| e.unwrap().path()).collect();
    files.retain(|p| p.extension().is_some_and(|e| e == "ll"));
    files.sort();
    assert!(files.len() > 5);
    for p in files {
        // Some are there because a reader refuses them.
        if let Ok(m) = zeus_ll::read(&std::fs::read(&p).unwrap()) {
            run(p.file_name().unwrap().to_str().unwrap(), m);
        }
    }
}

#[test]
fn phases_keep_the_ir_valid() {
    let phases = [Phase::Canon, Phase::Unroll, Phase::Final];
    // One scratch for all functions, as in the compiler.
    let mut l = LoopOpt::default();
    let target = Target { feat: zeus_ir::Feat::V3, ..Default::default() };
    // Each phase alone, then all of them.
    for order in [&phases[..1], &phases[1..2], &phases[2..], &phases[..]] {
        let l = std::cell::RefCell::new(std::mem::take(&mut l));
        each_module(|name, mut m| {
            for f in &mut m.funcs {
                for &p in order {
                    l.borrow_mut().run(&m.ctx, f, &target, p);
                    if let Err(e) = verify_func(&m.ctx, f) {
                        panic!("{name}, {p:?}: {e}\n{}", print_func(&m.ctx, f));
                    }
                }
            }
        });
    }
}

/// The result of a function does not depend on the ones compiled before with the same scratch.
#[test]
fn scratch_does_not_show() {
    let target = Target::default();
    let shared = std::cell::RefCell::new(LoopOpt::default());
    each_module(|name, mut m| {
        for f in &mut m.funcs {
            let mut g = f.clone();
            for p in [Phase::Canon, Phase::Unroll, Phase::Final] {
                shared.borrow_mut().run(&m.ctx, f, &target, p);
                LoopOpt::default().run(&m.ctx, &mut g, &target, p);
                assert_eq!(print_func(&m.ctx, f), print_func(&m.ctx, &g), "{name}");
            }
        }
    });
}

/// The counter that replaces a 32-bit one keeps what is known of it: the loop vectorizer counts iterations from that.
#[test]
fn widened_counters_keep_their_flags() {
    use zeus_ir::{Fl, Op, Ty};
    let text = include_bytes!("../../../tests/ll/loops_widen_flags.ll");
    let mut m = zeus_ll::read(text).unwrap();
    let i = m.funcs.iter().position(|f| m.ctx.name(f.sym) == b"by3").unwrap();
    let f = &mut m.funcs[i];
    LoopOpt::default().run(&m.ctx, f, &Target::default(), Phase::Canon);
    let wide: Vec<_> = f.layout.iter().flat_map(|&b| f.block_insts(b)).map(|v| *f.inst(v)).filter(|i| i.op == Op::Add && i.ty == Ty::I64).collect();
    assert!(!wide.is_empty() && wide.iter().all(|i| i.flags.has(Fl::NUW | Fl::NSW)), "{}", print_func(&m.ctx, f));
    let an = zeus_loops::Analyses::new(f);
    let cx = zeus_loops::Cx { ctx: &m.ctx, f, an: &an };
    let mut se = zeus_loops::Scev::default();
    se.reset(f);
    assert!(se.trip(cx, 0).exact.is_some());
}
