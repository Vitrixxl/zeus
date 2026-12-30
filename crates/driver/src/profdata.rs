//! `zeus profdata merge -o all.prof a.prof b.prof...`, with the arguments of `llvm-profdata`: a build made for clang only needs
//! `LLVM_PROFDATA=zeus-profdata`. Profiles that are not ours go to LLVM's own tool.
use std::path::PathBuf;
use std::process::Command;
use zeus_ipo::profile;

pub fn run(args: Vec<String>) -> Result<i32, String> {
    let mut output = None;
    let mut inputs = Vec::new();
    let mut it = args.iter().skip(1);
    while let Some(a) = it.next() {
        let bare = a.trim_start_matches('-');
        if !a.starts_with('-') || a == "-" {
            inputs.push(PathBuf::from(a));
        } else if matches!(bare, "o" | "output") {
            output = it.next().map(PathBuf::from);
        } else if let Some(o) = bare.strip_prefix("output=").or(bare.strip_prefix("o=")) {
            output = Some(o.into());
        } else if matches!(bare, "f" | "input-files") {
            let list = it.next().ok_or("missing file name")?;
            let text = std::fs::read_to_string(list).map_err(|e| format!("{list}: {e}"))?;
            inputs.extend(text.lines().map(str::trim).filter(|l| !l.is_empty() && !l.starts_with('#')).map(PathBuf::from));
        }
        // The others say how LLVM writes its files.
    }
    // A folder stands for the files in it.
    let mut files = Vec::new();
    for i in inputs {
        if i.is_dir() {
            let list = std::fs::read_dir(&i).map_err(|e| format!("{}: {e}", i.display()))?;
            let mut inside: Vec<PathBuf> = list.flatten().map(|e| e.path()).filter(|p| p.is_file()).collect();
            inside.sort();
            files.extend(inside);
        } else {
            files.push(i);
        }
    }
    let read = |p: &PathBuf| std::fs::read(p).map_err(|e| format!("{}: {e}", p.display()));
    let ours = |p: &PathBuf| std::fs::File::open(p).is_ok_and(|mut f| {
        let mut head = [0; 8];
        std::io::Read::read_exact(&mut f, &mut head).is_ok() && profile::is_profile(&head)
    });
    if args.first().is_none_or(|a| a != "merge") || !files.iter().any(ours) {
        let me = std::env::current_exe().and_then(std::fs::canonicalize).ok();
        let path = std::env::var_os("PATH").unwrap_or_default();
        let llvm = std::env::split_paths(&path).map(|d| d.join("llvm-profdata")).find(|p| p.is_file() && std::fs::canonicalize(p).ok() != me);
        let llvm = llvm.ok_or("no zeus profile among the files, and no llvm-profdata on the PATH")?;
        let status = Command::new(&llvm).args(&args).status().map_err(|e| format!("{}: {e}", llvm.display()))?;
        return Ok(status.code().unwrap_or(1));
    }
    let output = output.ok_or("-o: missing file name")?;
    let data = files.iter().map(read).collect::<Result<Vec<_>, _>>()?;
    let merged = profile::merge(&data.iter().map(Vec::as_slice).collect::<Vec<_>>())?;
    std::fs::write(&output, merged).map_err(|e| format!("{}: {e}", output.display()))?;
    Ok(0)
}
