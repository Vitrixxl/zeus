//! `ll in.ll [out.ll]`: reads, verifies and prints. `ll -b in.ll`: speed of each step.
use std::time::Instant;

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    if args[0] == "-b" {
        let text = std::fs::read(&args[1]).unwrap();
        let mb = text.len() as f64 / 1e6;
        let best = |f: &mut dyn FnMut()| {
            (0..10).map(|_| (Instant::now(), f()).0.elapsed().as_secs_f64()).fold(f64::MAX, f64::min)
        };
        let t = best(&mut || drop(zeus_ll::read(&text).unwrap()));
        let m = zeus_ll::read(&text).unwrap();
        let v = best(&mut || zeus_ir::verify(&m).unwrap());
        let p = best(&mut || drop(zeus_ir::print(&m)));
        let n: usize = m.funcs.iter().map(|f| f.layout.iter().map(|&b| f.block_insts(b).count()).sum::<usize>()).sum();
        println!("{mb:.1} MB, {n} instructions");
        println!("read {:.1} ms, {:.0} MB/s", t * 1e3, mb / t);
        println!("verify {:.1} ms, print {:.1} ms", v * 1e3, p * 1e3);
        return;
    }
    let text = std::fs::read(&args[0]).unwrap();
    let r = zeus_ll::read(&text).and_then(|m| {
        if let Err(e) = zeus_ir::verify(&m) {
            // What it was about, when asked for.
            if std::env::var_os("SHOW").is_some() {
                print!("{}", zeus_ir::print(&m));
            }
            return Err(format!("verifier: {e}"));
        }
        Ok(zeus_ir::print(&m))
    });
    match r {
        Ok(s) if args.len() > 1 => std::fs::write(&args[1], s).unwrap(),
        Ok(s) => print!("{s}"),
        Err(e) => {
            eprintln!("{}: {e}", args[0]);
            std::process::exit(1);
        }
    }
}
