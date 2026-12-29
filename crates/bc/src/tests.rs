//! On the files of `tests/bc`: C, C++ and Rust, from LLVM 17 to 23, each with what `llvm-dis` says of it.
use super::*;

#[path = "../examples/bc/dump.rs"]
mod dump;

const DIR: &str = concat!(env!("CARGO_MANIFEST_DIR"), "/../../tests/bc/");
const FILES: [&str; 10] = [
    "eh", "mix-O2", "mix-raw-g", "rust-llvm17", "rust-llvm18", "rust-llvm19", "rust-llvm20", "rust-llvm21", "rust-llvm22",
    "rust-llvm23",
];

fn load(name: &str) -> Vec<u8> {
    std::fs::read(format!("{DIR}{name}")).unwrap()
}
fn text(m: &Module) -> String {
    verify(m).unwrap();
    dump::dump(m, &dump::crowded(m))
}
/// The function of that name.
fn func<'m>(m: &'m Module, name: &str) -> &'m Func {
    m.funcs.iter().find(|f| m.ctx.name(f.sym) == name.as_bytes()).unwrap()
}
fn ops(f: &Func) -> Vec<Op> {
    f.layout.iter().flat_map(|&b| f.block_insts(b)).map(|v| f.op(v)).collect()
}

#[test]
fn same_as_the_text() {
    for name in FILES {
        let m = read(&load(&format!("{name}.bc"))).unwrap_or_else(|e| panic!("{name}: {e}"));
        let t = zeus_ll::read(&load(&format!("{name}.ll"))).unwrap_or_else(|e| panic!("{name}: {e}"));
        let (a, b) = (text(&m), text(&t));
        for (a, b) in a.lines().zip(b.lines()) {
            assert_eq!(a, b, "{name}");
        }
        assert_eq!(a.len(), b.len(), "{name}");
    }
}

#[test]
fn same_with_any_number_of_threads() {
    for name in FILES {
        let data = load(&format!("{name}.bc"));
        let one = read(&data).unwrap();
        for threads in [2, 3, 8] {
            let m = read_with(&data, threads).unwrap();
            // To the last number: not only the same meaning.
            assert_eq!(print(&one), print(&m), "{name}, {threads} threads");
            let numbers = |m: &Module| m.funcs.iter().map(|f| (f.insts.clone(), f.extra.clone(), f.alias.clone())).collect::<Vec<_>>();
            assert!(numbers(&one) == numbers(&m) && one.ctx.sigs == m.ctx.sigs && one.ctx.tbaa_tags == m.ctx.tbaa_tags);
        }
    }
}

#[test]
fn details() {
    let m = read(&load("mix-O2.bc")).unwrap();
    let c = &m.ctx;
    let sym = |n: &str| c.syms.iter().position(|s| c.bytes(s.name) == n.as_bytes()).map(|i| Sym(i as u32)).unwrap();
    // struct S { char a; long b[3]; struct { short c; double d; } e; } s = {1, {2, 3}, {4, 5.5}}
    let b = c.init_bytes(sym("s")).unwrap();
    assert_eq!((b.len(), b[0], b[8], b[16], b[32]), (48, 1, 2, 3, 4));
    assert_eq!(b[40..], 5.5f64.to_le_bytes());
    let p = c.init_relocs(sym("p"))[0];
    assert_eq!((p.sym, p.addend, p.kind), (sym("s"), 24, DataRelocKind::Abs64));
    assert!(matches!(c.sym(sym("al2")).kind, SymKind::Alias { target, offset: 0 } if target == sym("al")));
    assert_eq!(c.sym(sym("tl")).tls, Tls::GeneralDynamic);
    assert_eq!(c.ctors.len(), 1);
    // Blocks whose address is in a table stay.
    assert_eq!(func(&m, "go").addr_taken.len(), 2);
    assert!(ops(func(&m, "go")).contains(&Op::IndirectBr));
    let f = func(&m, "as");
    assert_eq!((ops(f), &*f.asms[0].template), (vec![Op::Asm, Op::Ret], &b"bswap $0"[..]));
    let f = func(&m, "at");
    let rmw = *f.block_insts(f.entry()).map(|v| f.inst(v)).find(|i| i.op == Op::AtomicRmw).unwrap();
    assert_eq!((Rmw::from(rmw.c as u16), rmw.mem().order, rmw.mem().align), (Rmw::Add, Order::SeqCst, 2));
    // struct S by value: a copy on the stack.
    let s = c.get_sig(func(&m, "by").sig);
    let copy = s.param_attrs.iter().find(|p| p.attrs.has(ParamAttr::BYVAL)).unwrap();
    assert_eq!((copy.size, copy.align), (48, 3));

    let m = read(&load("eh.bc")).unwrap();
    let f = func(&m, "_Z4safei");
    assert_eq!(f.personality.map(|p| m.ctx.name(p)), Some(&b"__gxx_personality_v0"[..]));
    assert!(ops(f).contains(&Op::Invoke) && ops(f).contains(&Op::LandingPad) && ops(f).contains(&Op::Resume));
}

#[test]
fn wrapper_and_padding() {
    let data = load("eh.bc");
    let mut d = WRAPPER.to_vec();
    for w in [0, 20, data.len() as u32, 0x0100_0007] {
        d.extend(w.to_le_bytes());
    }
    d.extend(&data);
    d.extend([0; 12]);
    assert!(is_bitcode(&d) && is_bitcode(&data) && !is_bitcode(b"; ModuleID"));
    assert_eq!(print(&read(&d).unwrap()), print(&read(&data).unwrap()));
    // Zeros after the end, as archives leave.
    let mut d = data.clone();
    d.extend([0; 20]);
    assert_eq!(print(&read(&d).unwrap()), print(&read(&data).unwrap()));
}

#[test]
fn several_modules() {
    let data = load("two-modules.bc");
    assert!(read(&data).err().unwrap().contains("2 modules"));
    let f = File::open(&data).unwrap();
    assert_eq!(f.len(), 2);
    for (i, name) in ["mix-O2.bc", "eh.bc"].into_iter().enumerate() {
        assert_eq!(print(&f.read(i, 1).unwrap()), print(&read(&load(name)).unwrap()));
    }
}

#[test]
fn symbols() {
    let data = load("two-modules.bc");
    let f = File::open(&data).unwrap();
    let (c, cpp) = (f.symbols(0).unwrap(), f.symbols(1).unwrap());
    let find = |l: &[SymbolInfo<'static>], n: &str| l.iter().find(|s| *s.name == *n.as_bytes()).cloned();
    let (c, cpp): (Vec<_>, Vec<_>) = (c.into_iter().map(own).collect(), cpp.into_iter().map(own).collect());
    // `init` is static: nobody else sees it.
    assert!(find(&c, "init").is_none());
    let s = find(&c, "sqrt").unwrap();
    assert!(!s.defined && s.func);
    let s = find(&c, "tl").unwrap();
    assert!(s.defined && !s.func && s.tls);
    assert!(find(&c, "al2").unwrap().defined);
    let s = find(&cpp, "_ZNK4Base2idEv").unwrap();
    assert_eq!((s.linkage, s.defined), (Linkage::LinkOnceOdr, true));
    assert_eq!(s.comdat.unwrap(), (s.name.clone(), ComdatKind::Any));

    fn own(s: SymbolInfo) -> SymbolInfo<'static> {
        SymbolInfo {
            name: s.name.into_owned().into(),
            comdat: s.comdat.map(|(n, k)| (n.into_owned().into(), k)),
            linkage: s.linkage,
            visibility: s.visibility,
            defined: s.defined,
            func: s.func,
            tls: s.tls,
            common: s.common,
            asm: s.asm,
        }
    }
}

#[test]
fn damaged() {
    let data = load("rust-llvm23.bc");
    // Cut anywhere: never read whole, never a panic.
    for n in (0..data.len() - 8).step_by(7) {
        assert!(read(&data[..n]).is_err(), "cut at {n}");
    }
    let data = load("eh.bc");
    let mut d = data.clone();
    // A small part of what `bc fuzz` does.
    for i in (0..data.len()).step_by(17) {
        for bit in [1, 0x10, 0x80] {
            d[i] ^= bit;
            let _ = read_with(&d, 1 + i % 2);
            let _ = File::open(&d).map(|f| (0..f.len()).for_each(|i| drop(f.symbols(i))));
            d[i] = data[i];
        }
    }
}

#[test]
fn refused_by_name() {
    for (data, what) in [(&b"BC\xC0\xDE"[..], "no module"), (b"\x7fELF", "not a bitcode file"), (b"", "not a bitcode file")] {
        let e = read(data).err().unwrap();
        assert!(e.contains(what), "{e}");
    }
}

/// A module with one variable, `i64 @x`, whose initial value is the last of the constants written by `consts`.
fn with_constants(last: u64, consts: impl FnOnce(&mut bits::tests::W)) -> Vec<u8> {
    let mut w = bits::tests::W::default();
    MAGIC.iter().for_each(|&b| w.fixed(b as u64, 8));
    w.block(2, 8, |w| {
        w.record(1, &[2]);
        w.block(3, 17, |w| {
            w.record(1, &[1]);
            w.record(7, &[64]);
        });
        // name, type, explicit type, initial value, linkage, alignment, section
        w.record(7, &[0, 0, 0, 2, last + 1, 0, 0, 0]);
        w.block(3, 11, |w| {
            w.record(1, &[0]);
            consts(w);
        });
    });
    w.bytes()
}

#[test]
fn constant_bombs() {
    // x + x, 3 times: 8 * 5.
    let data = with_constants(4, |w| {
        w.record(4, &[10]);
        (1..4).for_each(|i| w.record(10, &[0, i, i]));
    });
    let m = read(&data).unwrap();
    assert_eq!(m.ctx.init_bytes(Sym(0)).unwrap(), 40u64.to_le_bytes());
    // 120 times: two calls each would never end.
    let data = with_constants(121, |w| {
        w.record(4, &[10]);
        (1..121).for_each(|i| w.record(10, &[0, i, i]));
    });
    assert!(data.len() < 1000 && read(&data).err().unwrap().contains("too complex"));
    // Made of itself.
    let data = with_constants(1, |w| w.record(10, &[0, 1, 1]));
    assert!(read(&data).err().unwrap().contains("too complex"));
}
