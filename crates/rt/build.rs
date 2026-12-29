//! Compiles the runtime to bitcode: Zeus links it into programs like any other module, so its fast paths get inlined.
use std::path::Path;
use std::process::Command;

fn main() {
    let out = std::env::var("OUT_DIR").unwrap();
    let rustc = std::env::var("RUSTC").unwrap();
    println!("cargo::rerun-if-changed=runtime");
    println!("cargo::rerun-if-changed=build.rs");
    for name in ["alloc"] {
        let status = Command::new(&rustc)
            // For #[thread_local]: a plain TLS variable, with no lazy initialization in the way.
            .env("RUSTC_BOOTSTRAP", "1")
            .args(["--edition=2024", "--crate-type=lib", "--target=x86_64-unknown-linux-gnu", "-Copt-level=3", "-Cpanic=abort"])
            .args(["-Ccodegen-units=1", "-Cno-prepopulate-passes", "-Coverflow-checks=off", "--emit=llvm-bc", "-o"])
            .arg(Path::new(&out).join(format!("{name}.bc")))
            .arg(format!("runtime/{name}.rs"))
            .status()
            .unwrap();
        assert!(status.success(), "runtime/{name}.rs does not compile");
    }
}
