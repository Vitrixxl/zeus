//! `legal in.ll out.ll [+avx2,+fma]`: legalizes a module and prints it as LLVM text that llc can compile. `-t`: only times it.
use zeus_ir::*;

/// Bodies for the intrinsics that only legal makes.
const DEFS: &str = include_str!("../tests/made.ll");

fn main() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let text = std::fs::read(&args[0]).map_err(|e| e.to_string())?;
    let mut m = zeus_ll::read(&text)?;
    let feat = args.get(2).map_or(Feat::NONE, |f| Feat::NONE.parse(f));
    let target = Target { feat, ..Default::default() };
    if args[1] == "-t" {
        let t = std::time::Instant::now();
        zeus_legal::libcalls(&mut m.ctx);
        let first = t.elapsed();
        let mut changed = 0;
        for f in &mut m.funcs {
            changed += zeus_legal::run(&m.ctx, f, &target)? as u32;
        }
        let all = t.elapsed();
        // Nothing is left to do: what a scan costs.
        for _ in 0..100 {
            for f in &mut m.funcs {
                zeus_legal::run(&m.ctx, f, &target)?;
            }
        }
        let n: usize = m.funcs.iter().map(|f| f.insts.len()).sum();
        println!("{} functions, {n} values, {changed} changed, {first:?} + {:?}, again {:?}", m.funcs.len(), all - first, (t.elapsed() - all) / 100);
        return Ok(());
    }
    zeus_legal::libcalls(&mut m.ctx);
    let mut errors = 0;
    for f in &mut m.funcs {
        let name = String::from_utf8_lossy(m.ctx.name(f.sym)).to_string();
        let r = zeus_legal::run(&m.ctx, f, &target)
            .and_then(|_| verify_func(&m.ctx, f).map_err(|e| format!("verifier: {e}")))
            .and_then(|_| zeus_legal::needs::check(&m.ctx, f, &target));
        if let Err(e) = r {
            eprintln!("{name}: {e}");
            errors += 1;
        }
    }
    let mut out = print(&m);
    if out.contains("@zeus.") {
        let lines: Vec<&str> = out.lines().filter(|l| !(l.starts_with("declare") && l.contains("@zeus."))).collect();
        out = lines.join("\n") + "\n" + DEFS;
    }
    std::fs::write(&args[1], out).map_err(|e| e.to_string())?;
    if errors > 0 { Err(format!("{errors} errors")) } else { Ok(()) }
}
