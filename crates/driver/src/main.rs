//! The `zeus` command. Under the names `zeus-ld`, `zeus-cc` and `zeus-c++` it stands in for a linker and a C or C++
//! compiler driver, so that existing builds use Zeus without a change.
mod ar;
mod cc;
mod elf;
mod jobs;
mod link;
mod note;
mod pipeline;
mod profdata;
mod words;

use pipeline::{Emit, Options, Seen};
use std::path::PathBuf;
use std::process::ExitCode;

const HELP: &str = "\
zeus: optimizing compiler for LLVM IR

  zeus [options] <file.bc | file.ll>... -o <output>   compile (several files: as one program)
  zeus cc <arguments>                                 like clang, with Zeus as optimizer and linker (also: zeus c++)
  zeus ld <arguments>                                 like ld: compiles the bitcode among its inputs
  zeus profdata merge -o <output> <profile>...        like llvm-profdata, for the profiles of --instrument

Options:
  -O0 -O1 -O2 -O3        optimization level (default -O3)
  -c                     write an object (default)
  -S                     write assembly
  --emit-ll              write the optimized IR as LLVM text
  -march=<cpu>           x86-64 (default), x86-64-v2, x86-64-v3, native
  -mattr=<+a,-b>         processor extensions, as LLVM names them
  -fno-pic               position-dependent code
  --exe                  the inputs are a whole executable: only main and --keep=<name,...> stay visible
  --alloc                link Zeus's memory allocator in (automatic when linking an executable with zeus ld or zeus cc)
  --profile=<file>       use a profile
  --instrument           make a program that writes a profile when it ends (zeus.prof, or $ZEUS_PROFILE, or $LLVM_PROFILE_FILE)
  --threads=<n>          default: all cores, or what make -j lends
  --time                 print the time spent in each step
  --time-passes          the same for each pass (with --threads=1 to add up)
  --verify               check the IR after each pass
  --passes=<n>           stop optimizing after n passes (to find a bug; one thread)
  --only-func=<text>     optimize only functions whose name contains it
";

fn main() -> ExitCode {
    // A compiler bug ends the process on the spot: make would miss its tokens.
    let say = std::panic::take_hook();
    std::panic::set_hook(Box::new(move |p| {
        jobs::give_back();
        say(p);
    }));
    let mut args: Vec<String> = std::env::args_os().map(|a| a.to_string_lossy().into_owned()).collect();
    let program = args.first().map(|a| a.rsplit('/').next().unwrap_or_default().to_string()).unwrap_or_default();
    args.drain(..1.min(args.len()));
    let mode = match program.as_str() {
        "ld" | "ld.zeus" | "zeus-ld" => "ld",
        "zeus-cc" | "zeus-clang" => "cc",
        "zeus-c++" | "zeus-clang++" => "c++",
        "llvm-profdata" | "zeus-profdata" => "profdata",
        _ => match args.first().map(String::as_str) {
            Some("ld") => {
                args.remove(0);
                "ld"
            }
            Some("cc") => {
                args.remove(0);
                "cc"
            }
            Some("c++") => {
                args.remove(0);
                "c++"
            }
            Some("profdata") => {
                args.remove(0);
                "profdata"
            }
            _ => "",
        },
    };
    let result = match mode {
        "ld" => link::run(args),
        "profdata" => profdata::run(args),
        "" => compile(args),
        cc => cc::run(args, cc == "c++"),
    };
    match result {
        Ok(code) => ExitCode::from(code as u8),
        Err(e) => {
            eprintln!("zeus: {e}");
            ExitCode::FAILURE
        }
    }
}

fn compile(args: Vec<String>) -> Result<i32, String> {
    let mut o = Options::default();
    let mut inputs = Vec::new();
    let mut output = None;
    let mut keep: Option<Vec<Vec<u8>>> = None;
    let mut it = args.into_iter();
    while let Some(a) = it.next() {
        if a == "-o" {
            output = Some(PathBuf::from(it.next().ok_or("-o: missing file name")?));
        } else if a == "-h" || a == "--help" {
            print!("{HELP}");
            return Ok(0);
        } else if a == "--exe" {
            keep.get_or_insert_default().push(b"main".to_vec());
            o.exe = true;
            o.whole = true;
        } else if let Some(names) = a.strip_prefix("--keep=") {
            keep.get_or_insert_default().extend(names.split(',').map(|n| n.as_bytes().to_vec()));
        } else if a.starts_with('-') && a != "-" {
            o.option(&a)?;
        } else {
            inputs.push(a);
        }
    }
    if inputs.is_empty() {
        eprint!("{HELP}");
        return Ok(2);
    }
    let files = inputs
        .iter()
        .map(|p| {
            let mut data = Vec::new();
            let read = if p == "-" {
                std::io::Read::read_to_end(&mut std::io::stdin(), &mut data).map(|_| data)
            } else {
                std::fs::read(p)
            };
            read.map_err(|e| format!("{p}: {e}"))
        })
        .collect::<Result<Vec<_>, _>>()?;
    let modules: Vec<_> = inputs.iter().map(String::as_str).zip(files.iter().map(Vec::as_slice)).collect();
    let visible = |n: &[u8]| keep.as_ref().is_none_or(|keep| keep.iter().any(|k| k == n));
    let result = pipeline::whole_program(&modules, &o, &Seen { visible: &visible, native: &|_| false, shared: &|_| false })?;
    let output = output.unwrap_or_else(|| {
        let extension = match o.emit {
            Emit::Object => "o",
            Emit::Asm => "s",
            Emit::Ll => "opt.ll",
        };
        PathBuf::from(PathBuf::from(&inputs[0]).file_name().unwrap_or_default()).with_extension(extension)
    });
    if output.as_os_str() == "-" {
        std::io::Write::write_all(&mut std::io::stdout(), &result).map_err(|e| e.to_string())?;
    } else {
        std::fs::write(&output, result).map_err(|e| format!("{}: {e}", output.display()))?;
    }
    Ok(0)
}
