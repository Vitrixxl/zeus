//! `zllc in.ll [-o out.o] [-mcpu=native|x86-64-v3|...] [-dump=function] [-no-pic] [-time] [-keep]`: IR to object, with nothing but the code
//! generator, to compare with `llc -O2`. `-keep`: functions refused are listed and left out.
use std::time::{Duration, Instant};
use zeus_ir::*;

fn main() {
    let mut input = String::new();
    let mut out = String::new();
    let (mut dump, mut time, mut keep, mut check) = (None, false, false, false);
    let mut off = 0;
    let mut target = Target { feat: Feat::NONE, pic: true, exe: false };
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        let (n, v) = a.split_once('=').unwrap_or((&a, ""));
        match n {
            "-o" => out = args.next().expect("-o"),
            "-mcpu" => {
                target.feat = match v {
                    "native" => Feat::native(),
                    "x86-64-v2" => Feat::V2,
                    "x86-64-v3" => Feat::V3,
                    _ => Feat::NONE,
                }
            }
            "-mattr" => target.feat = target.feat.parse(v),
            "-dump" => dump = Some(v.to_string()),
            "-no-pic" => target.pic = false,
            "-exe" => target.exe = true,
            "-time" => time = true,
            "-keep" => keep = true,
            "-check" => check = true,
            "-off" => off = v.parse().expect("-off"),
            _ => input = a,
        }
    }
    let data = std::fs::read(&input).expect("input");
    let mut m = zeus_ll::read(&data).unwrap_or_else(|e| fail(&format!("{input}: {e}")));
    zeus_legal::prepare(&mut m, &target);
    let ctx = &m.ctx;
    let mut s = zeus_x64::Scratch::default();
    s.check = check;
    s.turn_off(off);
    let mut codes = Vec::new();
    let (mut legal, mut gen_, mut bad) = (Duration::ZERO, Duration::ZERO, 0);
    for f in &mut m.funcs {
        let t0 = Instant::now();
        if ctx.sym(f.sym).linkage == Linkage::AvailableExternally {
            continue;
        }
        let mut r = zeus_legal::run(ctx, f, &target);
        if check && r.is_ok() && let Err(e) = verify_func(ctx, f) {
            r = Err(format!("wrong IR after legal: {e}"));
        }
        let t1 = Instant::now();
        legal += t1 - t0;
        let name = String::from_utf8_lossy(ctx.name(f.sym)).into_owned();
        if dump.as_deref() == Some(&name) {
            println!("{}", print_func(ctx, f));
            println!("{}", zeus_x64::dump(ctx, f, &target));
        }
        let t1 = Instant::now();
        let r = r.map_err(|e| format!("legal: {name}: {e}")).and_then(|_| zeus_x64::compile(ctx, f, &target, &mut s));
        gen_ += t1.elapsed();
        match r {
            Ok(c) => codes.push(c),
            Err(e) => {
                bad += 1;
                eprintln!("{e}");
            }
        }
    }
    if time {
        let n: usize = codes.iter().map(|c| c.bytes.len()).sum();
        eprintln!("{} functions, {n} bytes, legal {:.1} ms, x64 {:.1} ms", codes.len(), legal.as_secs_f64() * 1e3, gen_.as_secs_f64() * 1e3);
    }
    if bad > 0 && !keep {
        fail(&format!("{bad} functions refused"));
    }
    if !out.is_empty() {
        let o = zeus_obj::write_object(ctx, &target, &Default::default(), &codes, &[]).unwrap_or_else(|e| fail(&e));
        std::fs::write(out, o).unwrap();
    }
}

fn fail(m: &str) -> ! {
    eprintln!("{m}");
    std::process::exit(1)
}
