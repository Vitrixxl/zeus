//! Checks against the reference LLVM tools. Skipped when they are not there.
use zeus_ir::*;
use std::{path::PathBuf, process::Command};

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..").canonicalize().unwrap()
}

/// A reference tool with its libraries, or `None`.
fn tool(name: &str) -> Option<Command> {
    let usr = root().join("outils/llvm/usr");
    let bin = usr.join("bin").join(name);
    bin.exists().then(|| {
        let mut c = Command::new(bin);
        c.env("LD_LIBRARY_PATH", usr.join("lib"));
        c
    })
}

fn tmp(name: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("zeus-ll-{}", std::process::id()));
    std::fs::create_dir_all(&d).unwrap();
    d.join(name)
}

/// What llvm-dis says of a text after llvm-as.
fn through_llvm(text: &str, name: &str) -> Option<String> {
    let (ll, bc) = (tmp(&format!("{name}.ll")), tmp(&format!("{name}.bc")));
    std::fs::write(&ll, text).unwrap();
    let r = tool("llvm-as")?.arg(&ll).arg("-o").arg(&bc).output().unwrap();
    assert!(r.status.success(), "{}: {}", ll.display(), String::from_utf8_lossy(&r.stderr));
    let r = tool("llvm-dis")?.arg(&bc).args(["-o", "-"]).output().unwrap();
    Some(String::from_utf8(r.stdout).unwrap())
}

/// Every intrinsic, with plausible types: LLVM must know the name we print, unchanged.
#[test]
fn intrinsic_names() {
    use Intrinsic::*;
    let mut ctx = Ctx::default();
    let v = |n, t| Ty::vec(n, t).unwrap();
    let (v4i32, v4f32, v4p, m4) = (v(4, Ty::I32), v(4, Ty::F32), v(4, Ty::PTR), v(4, Ty::I1));
    let ovf = ctx.types.strukt(&[Ty::I32, Ty::I1], false);
    let frexp = ctx.types.strukt(&[Ty::F64, Ty::I32], false);
    let two = ctx.types.strukt(&[Ty::F32, Ty::F32], false);
    let (i, l, f, d, p, b) = (Ty::I32, Ty::I64, Ty::F32, Ty::F64, Ty::PTR, Ty::I1);
    let mut cases: Vec<(Intrinsic, Ty, Vec<Ty>)> = Vec::new();
    for n in Intrinsic::all() {
        let c = match n {
            Ctpop | Bswap | BitReverse => (i, vec![i]),
            Ctlz | Cttz | Abs => (v4i32, vec![v4i32, b]),
            Fshl | Fshr => (l, vec![l, l, l]),
            SMin | SMax | UMin | UMax | SAddSat | UAddSat | SSubSat | USubSat | SShlSat | UShlSat => (i, vec![i, i]),
            UCmp | SCmp => (Ty::I8, vec![i, i]),
            SAddO | UAddO | SSubO | USubO | SMulO | UMulO => (ovf, vec![i, i]),
            Pdep | Pext => (l, vec![l, l]),
            Fma | FMulAdd => (v4f32, vec![v4f32; 3]),
            Copysign | MinNum | MaxNum | Minimum | Maximum | MinimumNum | MaximumNum | Pow | Atan2 => (d, vec![d, d]),
            LRint | LLRint | LRound | LLRound => (l, vec![d]),
            Powi | Ldexp => (d, vec![d, i]),
            Frexp => (frexp, vec![d]),
            SinCos => (two, vec![f]),
            IsFpClass => (b, vec![d, i]),
            FpToSiSat | FpToUiSat => (i, vec![d]),
            Fabs | Sqrt | Floor | Ceil | TruncF | Rint | NearbyInt | Round | RoundEven | Sin | Cos | Tan | Asin | Acos
            | Atan | Sinh | Cosh | Tanh | Exp | Exp2 | Exp10 | Log | Log2 | Log10 | Canonicalize => (f, vec![f]),
            ReduceAdd | ReduceMul | ReduceAnd | ReduceOr | ReduceXor | ReduceSMin | ReduceSMax | ReduceUMin | ReduceUMax => {
                (i, vec![v4i32])
            }
            ReduceFAdd | ReduceFMul => (f, vec![f, v4f32]),
            ReduceFMin | ReduceFMax | ReduceFMinimum | ReduceFMaximum => (f, vec![v4f32]),
            MaskedLoad => (v4i32, vec![p, m4, v4i32]),
            MaskedStore => (Ty::VOID, vec![v4i32, p, m4]),
            MaskedGather => (v4i32, vec![v4p, m4, v4i32]),
            MaskedScatter => (Ty::VOID, vec![v4i32, v4p, m4]),
            Assume => (Ty::VOID, vec![b]),
            Expect => (l, vec![l, l]),
            Prefetch => (Ty::VOID, vec![p, i, i, i]),
            IsConstant => (b, vec![i]),
            ObjectSize => (l, vec![p, b, b, b]),
            LaunderInvariant | StripInvariant | ThreadLocalAddress => (p, vec![p]),
            PtrMask => (p, vec![p, l]),
            Trap | DebugTrap => (Ty::VOID, vec![]),
            UbsanTrap => (Ty::VOID, vec![Ty::I8]),
            StackSave | AddressOfReturnAddress => (p, vec![]),
            StackRestore | VaStart | VaEnd => (Ty::VOID, vec![p]),
            FrameAddress | ReturnAddress => (p, vec![i]),
            ReadCycleCounter => (l, vec![]),
            VaCopy => (Ty::VOID, vec![p, p]),
            GetRounding => (i, vec![]),
            EhTypeid => (i, vec![p]),
            _ => continue,
        };
        cases.push((n, c.0, c.1));
    }
    let sig = ctx.sig(Sig::default());
    let vararg = ctx.sig(Sig { vararg: true, ..Default::default() });
    let mut funcs = Vec::new();
    for (k, (n, ret, args)) in cases.iter().enumerate() {
        let sig = if *n == VaStart { vararg } else { sig };
        let name = ctx.str(format!("f{k}").as_bytes());
        let s = ctx.add_sym(Symbol::new(name, SymKind::Func { sig, body: Some(k as u32), attrs: FnAttr::NONE }));
        let mut f = Func::new(&ctx, s, sig);
        let bb = f.add_block();
        let vals: Vec<Val> = args
            .iter()
            .enumerate()
            .map(|(j, &t)| match n {
                ThreadLocalAddress => f.sym_addr(Sym(0), 0),
                _ if j == 0 && t.is_ptr() => f.push(bb, Inst::new(Op::Alloca, Ty::PTR, 16, 0, 0)),
                Prefetch if j == 3 => f.iconst(t, 1),
                _ => f.zero(t),
            })
            .collect();
        let a = f.add_extra_vals(&vals);
        f.push(bb, Inst { sub: *n as u16, ..Inst::new(Op::Intrin, *ret, a, vals.len() as u32, 0) });
        f.push(bb, Inst::ret(Val::NONE));
        funcs.push(f);
    }
    let ctx_names: Vec<String> = cases.iter().map(|(n, r, a)| intrinsic_name(&ctx.types, *n, *r, a)).collect();
    // thread_local for llvm.threadlocal.address.
    let mut m = Module { ctx, funcs };
    let tls = m.ctx.str(b"tls");
    let mut s = Symbol::new(tls, SymKind::Data { size: 4, init: Init::Zero, constant: false });
    s.tls = Tls::GeneralDynamic;
    let tls = m.ctx.add_sym(s);
    for f in &mut m.funcs {
        for i in &mut f.insts {
            if i.op == Op::SymAddr {
                i.a = tls.0;
            }
        }
    }
    let Some(out) = through_llvm(&print(&m), "intrinsics") else { return };
    for n in ctx_names {
        assert!(out.contains(&format!("@{n}(")), "{n} was renamed by LLVM");
    }
}

/// Every file of tests/ll: read, verified, printed, and read again. When its first line says what it returns, lli must find the same in
/// what we print.
#[test]
fn shared_files() {
    let mut files: Vec<PathBuf> =
        std::fs::read_dir(root().join("tests/ll")).unwrap().map(|e| e.unwrap().path()).collect();
    files.retain(|f| f.extension().is_some_and(|e| e == "ll"));
    files.sort();
    let mut bad = Vec::new();
    std::thread::scope(|s| {
        let all: Vec<_> = files.iter().map(|f| s.spawn(move || (f, check(f)))).collect();
        bad.extend(all.into_iter().filter_map(|t| t.join().unwrap().1).collect::<Vec<_>>());
    });
    assert!(bad.is_empty(), "{bad:#?}");

    fn check(path: &std::path::Path) -> Option<String> {
        let name = path.file_stem().unwrap().to_str().unwrap();
        let again = |text: &str| -> Result<String, String> {
            let m = zeus_ll::read(text.as_bytes())?;
            verify(&m)?;
            Ok(print(&m))
        };
        let text = std::fs::read_to_string(path).unwrap();
        let out = match again(&text) {
            Ok(o) => o,
            Err(e) => return Some(format!("{name}: {e}")),
        };
        if let Err(e) = again(&out) {
            return Some(format!("{name}, printed and read again: {e}"));
        }
        through_llvm(&out, name)?;
        let first = text.lines().next()?;
        let want: i32 = first.rsplit_once("Returns ")?.1.split(|c: char| !c.is_ascii_digit()).next()?.parse().ok()?;
        let got = tool("lli")?.arg(tmp(&format!("{name}.ll"))).output().unwrap().status.code();
        (got != Some(want & 255)).then(|| format!("{name}: returns {got:?}, not {want}"))
    }
}
