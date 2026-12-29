//! The symbols of a module, for a linker.
use crate::bits::{Cursor, R, Sub};
use crate::module;
use std::borrow::Cow;
use zeus_ir::util::{Map, Set};
use zeus_ir::*;

/// A symbol other files can see, or that this one needs.
#[derive(Clone, PartialEq, Debug)]
pub struct SymbolInfo<'a> {
    /// The one of the object file.
    pub name: Cow<'a, [u8]>,
    pub linkage: Linkage,
    pub visibility: Visibility,
    /// Has a body or a value here. `AvailableExternally` ones do not count: they must be found elsewhere.
    pub defined: bool,
    pub func: bool,
    pub tls: bool,
    /// Size and alignment in bytes of a `Common` variable: the largest wins.
    pub common: Option<(u64, u64)>,
    pub comdat: Option<(Cow<'a, [u8]>, ComdatKind)>,
    /// Comes from module-level assembly, as far as its `.globl` and `.weak` tell.
    pub asm: bool,
}

pub fn read<'a>(data: &'a [u8], sub: Sub, names: &'a [u8]) -> R<Vec<SymbolInfo<'a>>> {
    let info = module::block_info(&mut Cursor::new(data, 0), sub)?;
    let ctx = module::read_symbols(data, sub, names, &info)?;
    let text = |s: Str| names.get(s.off as usize..(s.off + s.len) as usize);
    let mut out = Vec::with_capacity(ctx.syms.len());
    for s in &ctx.syms {
        if s.linkage.is_local() {
            continue;
        }
        // One without a name got one that is not in the file, and nobody can refer to it.
        let Some(name) = text(s.name) else { continue };
        out.push(SymbolInfo {
            name: name.into(),
            linkage: s.linkage,
            visibility: s.visibility,
            defined: !s.is_decl() && s.linkage != Linkage::AvailableExternally,
            func: s.is_func(),
            tls: s.tls != Tls::No,
            common: match s.kind {
                SymKind::Data { size, .. } if s.linkage == Linkage::Common => Some((size, 1 << s.align)),
                _ => None,
            },
            comdat: s.comdat.checked_sub(1).and_then(|c| {
                let (name, kind) = ctx.comdats[c as usize];
                Some((text(name)?.into(), kind))
            }),
            asm: false,
        });
    }
    from_asm(&ctx.module_asm, &mut out);
    Ok(out)
}

/// Symbols module-level assembly makes visible. It is defined there if it is a label or is given a value.
fn from_asm(asm: &[u8], out: &mut Vec<SymbolInfo>) {
    if asm.is_empty() {
        return;
    }
    let statements = || asm.split(|&c| c == b'\n' || c == b';').map(|s| s.trim_ascii());
    let mut labels: Set<&[u8]> = Set::default();
    for s in statements() {
        if let Some(at) = s.iter().position(|&c| c == b':') {
            labels.insert(s[..at].trim_ascii());
        }
        for d in [&b".set "[..], b".equ "] {
            if let Some(name) = s.strip_prefix(d).and_then(|r| r.split(|&c| c == b',').next()) {
                labels.insert(name.trim_ascii());
            }
        }
    }
    let mut known: Map<Vec<u8>, usize> = out.iter().enumerate().map(|(i, s)| (s.name.to_vec(), i)).collect();
    for s in statements() {
        for (d, linkage) in [(&b".globl"[..], Linkage::External), (b".global", Linkage::External), (b".weak", Linkage::Weak)] {
            let Some(rest) = s.strip_prefix(d).filter(|r| r.first().is_some_and(|c| c.is_ascii_whitespace())) else { continue };
            for name in rest.split(|&c| c == b',').map(|n| n.trim_ascii()).filter(|n| !n.is_empty()) {
                let defined = labels.contains(name);
                if let Some(&i) = known.get(name) {
                    out[i].defined |= defined;
                    continue;
                }
                known.insert(name.to_vec(), out.len());
                out.push(SymbolInfo {
                    name: name.to_vec().into(),
                    linkage,
                    visibility: Visibility::Default,
                    defined,
                    func: false,
                    tls: false,
                    common: None,
                    comdat: None,
                    asm: true,
                });
            }
        }
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn assembly() {
        let mut out = Vec::new();
        super::from_asm(b"\t.globl foo, bar\nfoo: ret; .weak baz\n.set baz, foo\n.globally x", &mut out);
        let names: Vec<_> = out.iter().map(|s| (&*s.name, s.defined)).collect();
        assert_eq!(names, [(&b"foo"[..], true), (b"bar", false), (b"baz", true)]);
    }
}
