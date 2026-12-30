//! The module level: symbols, tables, and where the function bodies are.
use crate::bits::{Block, BlockInfo, Cursor, Entry, R, Rec, Shape, Sub, bad, truncated};
use crate::init::{Global, Item, Space, Work, write};
use crate::md::{self, Md, MdBlock};
use crate::table::{AttrList, Attrs, Consts, CstKind, TypeTable, records};
use zeus_ir::lower::{Cst, Data};
use zeus_ir::util::Map;
use zeus_ir::*;

/// What operand bundles mean for Zeus.
#[derive(Copy, Clone, PartialEq, Debug)]
pub enum Bundle {
    /// Only there to help: can be dropped.
    Hint,
    /// Changes what the call does. Index in `bundle_names`.
    Refused(u32),
}

/// What function bodies are read with. Read-only by then.
pub struct Shared<'a, 'i> {
    pub data: &'a [u8],
    pub info: &'i BlockInfo,
    /// Abbreviations of the function blocks that are read the short way.
    pub shapes: [Shape; 32],
    pub tys: TypeTable,
    pub attrs: Attrs,
    pub consts: Consts,
    pub globals: Vec<Global>,
    /// The intrinsics declared: how to lower them, and their names for messages.
    pub intrinsics: Vec<(Option<lower::IntrinKind>, String)>,
    pub work: Work,
    pub md: MdBlock<'i>,
    /// Read where the instructions come from.
    pub debug: bool,
    pub kinds: Vec<md::Kind>,
    pub bundles: Vec<Bundle>,
    pub bundle_names: Vec<String>,
    /// syncscope("singlethread")? `None` for one we do not know.
    pub scopes: Vec<Option<bool>>,
}

/// A function to read.
#[derive(Copy, Clone)]
pub struct Todo {
    pub sym: Sym,
    pub sig: SigId,
    /// Its attribute list.
    pub attrs: u64,
    pub personality: Option<Sym>,
    pub sub: Sub,
}

#[derive(Default)]
struct Pending {
    /// Variable, type, initializer.
    vars: Vec<(Sym, Ty, u32)>,
    /// Alias or ifunc, target.
    aliases: Vec<(Sym, u32)>,
    /// llvm.used and the like: name, type, value.
    special: Vec<(Vec<u8>, Ty, u32)>,
    /// Functions with a body: symbol, signature, attribute list, personality and prefix (1 + value id).
    funcs: Vec<(Sym, SigId, u64, u32, u32)>,
}

/// Total size of the initial data above which a file is refused rather than trusted: a few bytes can ask for any size.
fn max_data(file: usize) -> usize {
    (256 << 20) + 64 * file
}

pub fn string(rec: &Rec) -> String {
    rec.iter().map(|&c| c as u8 as char).collect()
}

pub fn linkage(n: u64) -> Linkage {
    match n {
        2 => Linkage::Appending,
        3 => Linkage::Internal,
        7 => Linkage::ExternWeak,
        8 => Linkage::Common,
        9 | 13 | 14 => Linkage::Private,
        12 => Linkage::AvailableExternally,
        1 | 16 => Linkage::Weak,
        10 | 17 => Linkage::WeakOdr,
        4 | 18 => Linkage::LinkOnce,
        11 | 19 => Linkage::LinkOnceOdr,
        _ => Linkage::External,
    }
}
pub fn visibility(n: u64, linkage: Linkage) -> Visibility {
    match n {
        1 if !linkage.is_local() => Visibility::Hidden,
        2 if !linkage.is_local() => Visibility::Protected,
        _ => Visibility::Default,
    }
}
fn tls(n: u64) -> Tls {
    match n {
        0 => Tls::No,
        2 => Tls::LocalDynamic,
        3 => Tls::InitialExec,
        4 => Tls::LocalExec,
        _ => Tls::GeneralDynamic,
    }
}
fn dso_local(written: u64, s: &Symbol) -> bool {
    written == 1 || s.linkage.is_local() || (s.visibility != Visibility::Default && s.linkage != Linkage::ExternWeak)
}
/// Alignments are written as 1 + log2, 0 for none.
fn align_of(n: u64) -> R<u8> {
    if n > 33 { bad("bitcode: invalid alignment") } else { Ok((n as u8).saturating_sub(1)) }
}

/// Names are pieces of the string table, which starts the context's own.
pub struct Names {
    pub len: usize,
    unnamed: u32,
}

impl Names {
    pub fn new(len: usize) -> Names {
        Names { len, unnamed: 0 }
    }
    pub fn get(&mut self, ctx: &mut Ctx, r: &Rec) -> R<Str> {
        let (off, len) = (r.at(0), r.at(1));
        if off.saturating_add(len) > self.len as u64 {
            return bad("bitcode: name out of the string table");
        }
        if len == 0 {
            // What LLVM's Mangler calls them.
            self.unnamed += 1;
            let name = format!("__unnamed_{}", self.unnamed);
            return Ok(ctx.str(name.as_bytes()));
        }
        let mut s = Str { off: off as u32, len: len as u32 };
        // \x01 asks for no change by the target's mangling, and ELF has none.
        if ctx.bytes(s)[0] == 1 && s.len > 1 {
            s = Str { off: s.off + 1, len: s.len - 1 };
        }
        Ok(s)
    }
}

/// Finds the BLOCKINFO block, that the abbreviations of the others come from.
pub fn block_info(cur: &mut Cursor, sub: Sub) -> R<BlockInfo> {
    let mut info = BlockInfo::default();
    let none = BlockInfo::default();
    let mut block: Block = cur.enter(sub, &none);
    let mut rec = Rec::default();
    loop {
        match cur.next(&mut block, &mut rec)? {
            Entry::End => return Ok(info),
            Entry::Block(s) if s.id == 0 => {
                cur.block_info(s, &mut info)?;
                return Ok(info);
            }
            Entry::Block(s) => cur.pos = s.end,
            Entry::Record(_) => {}
        }
    }
}

/// Function type, attribute list and calling convention of each signature.
pub type Sigs = Map<(Ty, u64, u64), SigId>;

/// Reads everything but the bodies.
pub fn read<'a, 'i>(data: &'a [u8], sub: Sub, strtab: &[u8], info: &'i BlockInfo) -> R<(Ctx, Shared<'a, 'i>, Vec<Todo>)> {
    let (mut ctx, mut sh, todo, bodies) = tables(data, sub, strtab, info, false)?;
    let todo = finish(&mut ctx, &mut sh, todo, &bodies)?;
    Ok((ctx, sh, todo))
}
/// Reads the symbols only: no initial value, no target of an alias.
pub fn read_symbols(data: &[u8], sub: Sub, strtab: &[u8], info: &BlockInfo) -> R<Ctx> {
    Ok(tables(data, sub, strtab, info, true)?.0)
}

type Tables<'a, 'i> = (Ctx, Shared<'a, 'i>, Pending, Vec<Sub>);

fn tables<'a, 'i>(data: &'a [u8], sub: Sub, strtab: &[u8], info: &'i BlockInfo, light: bool) -> R<Tables<'a, 'i>> {
    if strtab.len() > 1 << 30 {
        return bad("a string table over 1 GiB is not supported");
    }
    let mut ctx = Ctx::default();
    ctx.strtab = strtab.to_vec();
    let mut names = Names::new(strtab.len());
    let mut sh = Shared {
        data,
        info,
        shapes: Block::shapes(info.get(12)),
        tys: TypeTable::default(),
        attrs: Attrs::default(),
        consts: Consts::default(),
        globals: Vec::new(),
        intrinsics: Vec::new(),
        work: Work::new(data.len()),
        md: MdBlock::default(),
        debug: false,
        kinds: Vec::new(),
        bundles: Vec::new(),
        bundle_names: Vec::new(),
        scopes: Vec::new(),
    };
    let mut todo = Pending::default();
    let mut bodies: Vec<Sub> = Vec::new();
    let mut sections: Vec<Str> = Vec::new();
    let mut sigs = Sigs::default();
    let mut version = 0;

    let mut cur = Cursor::new(data, 0);
    let mut block = cur.enter(sub, info);
    let mut rec = Rec::default();
    loop {
        let code = match cur.next(&mut block, &mut rec)? {
            Entry::End => break,
            Entry::Block(s) => {
                let c = &mut Cursor::new(data, 0);
                match s.id {
                    9 => sh.attrs.read_lists(c, s, info)?,
                    10 => sh.attrs.read_groups(c, s, info, &sh.tys, &ctx.types)?,
                    11 | 15 if light => {}
                    11 => sh.consts.read(c, s, info, &mut rec, &sh.tys, &ctx.types)?,
                    12 => bodies.push(s),
                    15 => sh.md.index(c, s, info, &mut rec)?,
                    17 => sh.tys = TypeTable::read(c, s, info, &mut ctx.types)?,
                    21 => records(c, s, info, &mut rec, |_, r| {
                        let name = string(r);
                        sh.bundles.push(match &name[..] {
                            "assume" | "nonnull" | "align" | "dereferenceable" | "cold" | "separate_storage" => Bundle::Hint,
                            _ => Bundle::Refused(sh.bundle_names.len() as u32),
                        });
                        sh.bundle_names.push(name);
                        Ok(())
                    })?,
                    22 => md::read_kinds(c, s, info, &mut sh.kinds)?,
                    26 => records(c, s, info, &mut rec, |_, r| {
                        sh.scopes.push(match &string(r)[..] {
                            "" => Some(false),
                            "singlethread" => Some(true),
                            _ => None,
                        });
                        Ok(())
                    })?,
                    _ => {}
                }
                cur.pos = s.end;
                continue;
            }
            Entry::Record(code) => code,
        };
        let r = &rec;
        match code {
            1 => version = r.at(0),
            2 => ctx.triple = ctx.str(&r.bytes()),
            3 => check_layout(&string(r))?,
            4 => {
                ctx.module_asm.extend(r.iter().map(|&c| c as u8));
                if ctx.module_asm.last().is_some_and(|&c| c != b'\n') {
                    ctx.module_asm.push(b'\n');
                }
            }
            // Name, zero, value. These two only say what the assembler may accept, and ours takes everything it knows.
            19 => match string(r).split('\0').next() {
                Some("target_features" | "target_cpu" | "target-features" | "target-cpu") => {}
                name => return bad(format!("the property {name:?} of module-level assembly is not supported")),
            },
            5 => {
                let s = ctx.str(&r.bytes());
                sections.push(s);
            }
            // [name, name length, kind]
            12 => {
                let name = names.get(&mut ctx, r)?;
                ctx.comdats.push((
                    name,
                    match r.at(2) {
                        2 => ComdatKind::ExactMatch,
                        3 => ComdatKind::Largest,
                        4 => ComdatKind::NoDeduplicate,
                        5 => ComdatKind::SameSize,
                        _ => ComdatKind::Any,
                    },
                ));
            }
            16 => ctx.source_name = ctx.str(&r.bytes()),
            7 | 8 | 14 | 18 => {
                if version < 2 {
                    return bad("bitcode of LLVM 4 or older is not supported");
                }
                if r.len() < 8 {
                    return bad("bitcode: invalid symbol");
                }
                let name = names.get(&mut ctx, r)?;
                match code {
                    7 => variable(&mut ctx, &mut sh, &mut todo, name, r, &sections)?,
                    8 => function(&mut ctx, &mut sh, &mut todo, name, r, &sections, &mut sigs)?,
                    _ => alias(&mut ctx, &mut sh, &mut todo, name, r, code == 18)?,
                }
            }
            9 => return bad("bitcode of LLVM 3.7 or older is not supported"),
            _ => {}
        }
    }
    Ok((ctx, sh, todo, bodies))
}

/// Zeus lays types out for 64-bit little-endian ELF targets.
fn check_layout(s: &str) -> R<()> {
    let ok = |f: &str| match f.split_once(':') {
        Some(("p" | "p0", rest)) => rest.starts_with("64"),
        Some(("m", m)) => m == "e",
        _ => f != "E",
    };
    if s.split('-').all(ok) { Ok(()) } else { bad(format!("the data layout {s:?} is not supported")) }
}

fn section(sections: &[Str], n: u64) -> R<Str> {
    match n {
        0 => Ok(Str::default()),
        n => sections.get(n as usize - 1).copied().ok_or_else(|| "bitcode: invalid section".to_string().into()),
    }
}
fn comdat(ctx: &Ctx, n: u64) -> R<u32> {
    if n > ctx.comdats.len() as u64 { bad("bitcode: invalid comdat") } else { Ok(n as u32) }
}

/// [name, length, type, const | explicit << 1 | space << 2, 1 + init, linkage, align, section, visibility, tls, unnamed_addr,
/// externally initialized, dll, comdat, attributes, dso_local, partition (2), sanitizer, code model]
fn variable(ctx: &mut Ctx, sh: &mut Shared, todo: &mut Pending, name: Str, r: &Rec, sections: &[Str]) -> R<()> {
    let id = sh.globals.len();
    if r[3] & 2 == 0 {
        return bad("typed pointers (LLVM 16 and older) are not supported");
    }
    if r[3] >> 2 != 0 {
        return bad(format!("{}: address spaces other than 0 are not supported", String::from_utf8_lossy(ctx.bytes(name))));
    }
    let ty = sh.tys.get(r[2])?;
    let linkage = linkage(r[5]);
    let text = ctx.bytes(name);
    if linkage == Linkage::Appending || text == b"llvm.used" || text == b"llvm.compiler.used" {
        let text = text.to_vec();
        if r[4] != 0 {
            todo.special.push((text, ty, r[4] as u32 - 1));
        }
        sh.globals.push(Global::Special);
        return Ok(());
    }
    if r.at(11) != 0 {
        return bad("externally_initialized variables are not supported");
    }
    let (size, natural) = (ctx.types.size(ty), ctx.types.align(ty));
    // A variable may be a placeholder for what the loader puts there: only its declaration has no size.
    let init = if r[4] == 0 { Init::Extern } else { Init::Zero };
    let mut s = Symbol::new(name, SymKind::Data { size, init, constant: r[3] & 1 != 0 });
    s.align = if r[6] == 0 { natural.trailing_zeros() as u8 } else { align_of(r[6])? };
    s.section = section(sections, r[7])?;
    s.linkage = linkage;
    s.visibility = visibility(r.at(8), linkage);
    s.tls = tls(r.at(9));
    s.unnamed_addr = r.at(10) == 1;
    s.comdat = comdat(ctx, r.at(13))?;
    s.dso_local = dso_local(r.at(15), &s);
    let sym = ctx.add_sym(s);
    debug_assert_eq!(id, sh.globals.len());
    sh.globals.push(Global::Sym(sym));
    if r[4] != 0 {
        todo.vars.push((sym, ty, r[4] as u32 - 1));
    }
    Ok(())
}

/// The signature a function type, attributes and a calling convention make.
pub fn signature(types: &Types, fty: Ty, attrs: Option<&AttrList>, cc: u64) -> R<Sig> {
    let def = if fty.is_agg() { types.def(fty) } else { &TypeDef::Opaque };
    let TypeDef::Func { ret, params, vararg } = def else { return bad("bitcode: call through something that is not a function type") };
    Ok(Sig {
        ret: *ret,
        params: params.clone(),
        vararg: *vararg,
        cc: match cc {
            // The one of the platform, and its explicit name.
            0 | 78 => CallConv::C,
            8 => CallConv::Fast,
            9 => CallConv::Cold,
            14 => CallConv::PreserveMost,
            15 => CallConv::PreserveAll,
            18 => CallConv::Tail,
            21 => CallConv::PreserveNone,
            79 => CallConv::Win64,
            92 => CallConv::RegCall,
            _ => CallConv::Other,
        },
        ret_attr: attrs.map_or(Param::default(), |a| a.ret),
        param_attrs: attrs.map_or(Box::default(), |a| a.params.clone()),
    })
}

/// [name, length, type, cc, is declaration, linkage, attributes, align, section, visibility, gc, unnamed_addr, 1 + prologue,
/// dll, comdat, 1 + prefix, 1 + personality, dso_local, space, partition (2), preferred align]
fn function(
    ctx: &mut Ctx, sh: &mut Shared, todo: &mut Pending, name: Str, r: &Rec, sections: &[Str], sigs: &mut Sigs,
) -> R<()> {
    let is_decl = r[4] != 0;
    let text = ctx.bytes(name);
    if is_decl && text.starts_with(b"llvm.") {
        sh.intrinsics.push((lower::intrinsic_kind(text), String::from_utf8_lossy(text).into_owned()));
        sh.globals.push(Global::Intrinsic(sh.intrinsics.len() as u32 - 1));
        return Ok(());
    }
    let fty = sh.tys.get(r[2])?;
    let list = sh.attrs.get(r[6])?;
    let sig = match sigs.get(&(fty, r[6], r[3])) {
        Some(&s) => s,
        None => {
            let sig = signature(&ctx.types, fty, list, r[3])?;
            let id = ctx.sig(sig);
            sigs.insert((fty, r[6], r[3]), id);
            id
        }
    };
    let attrs = list.map_or(FnAttr::NONE, |l| l.func.f);
    let body = (!is_decl).then_some(todo.funcs.len() as u32);
    let mut s = Symbol::new(name, SymKind::Func { sig, body, attrs });
    s.feat = list.map_or(Feat::NONE, |l| l.func.feat);
    s.linkage = linkage(r[5]);
    s.align = align_of(r[7])?;
    s.section = section(sections, r.at(8))?;
    s.visibility = visibility(r.at(9), s.linkage);
    s.unnamed_addr = r.at(11) == 1;
    s.comdat = comdat(ctx, r.at(14))?;
    s.dso_local = dso_local(r.at(17), &s);
    if !is_decl {
        if r.at(10) != 0 {
            return bad("garbage collection strategies are not supported");
        }
        if r.at(12) != 0 {
            return bad("prologue data is not supported");
        }
    }
    let sym = ctx.add_sym(s);
    sh.globals.push(Global::Sym(sym));
    if !is_decl {
        todo.funcs.push((sym, sig, r[6], r.at(16) as u32, r.at(15) as u32));
    }
    Ok(())
}

/// [name, length, type, space, target, linkage, visibility, ...]: dll, tls, unnamed_addr, dso_local for an alias, only dso_local
/// for an ifunc.
fn alias(ctx: &mut Ctx, sh: &mut Shared, todo: &mut Pending, name: Str, r: &Rec, ifunc: bool) -> R<()> {
    if r[3] != 0 {
        return bad("address spaces other than 0 are not supported");
    }
    // The target is known once the constants are read.
    let none = Sym(u32::MAX);
    let mut s = Symbol::new(name, if ifunc { SymKind::IFunc { resolver: none } } else { SymKind::Alias { target: none, offset: 0 } });
    s.linkage = linkage(r[5]);
    s.visibility = visibility(r.at(6), s.linkage);
    if !ifunc {
        s.tls = tls(r.at(8));
        s.unnamed_addr = r.at(9) == 1;
    }
    s.dso_local = dso_local(r.at(if ifunc { 7 } else { 10 }), &s);
    let sym = ctx.add_sym(s);
    sh.globals.push(Global::Sym(sym));
    todo.aliases.push((sym, r[4] as u32));
    Ok(())
}

/// What needs all constants: initializers, aliases, the special variables.
fn finish(ctx: &mut Ctx, sh: &mut Shared, todo: Pending, bodies: &[Sub]) -> R<Vec<Todo>> {
    if bodies.len() != todo.funcs.len() {
        return bad("bitcode: function bodies are missing");
    }
    let none = Consts::default();
    // Out of the context meanwhile, as constants refer to its types.
    let types = std::mem::take(&mut ctx.types);
    let space = Space { work: &sh.work, types: &types, globals: &sh.globals, module: &sh.consts, first: u32::MAX, local: &none };
    let address = |id: u32| -> R<(Sym, i64)> {
        match space.eval(id)? {
            Some(Cst::Addr { plus: Some(sym), minus: None, off }) => Ok((sym, off)),
            _ => bad("an alias, a personality or a list of symbols that does not name one is not supported"),
        }
    };

    for (sym, ty, init) in todo.vars {
        let size = types.size(ty);
        if space.ty(init) != Some(ty) {
            return bad("bitcode: initializer of another type");
        }
        if size == 0 || space.is_null(init) {
            if matches!(space.get(init), Some(Item::Cst(c, _)) if c.kind != CstKind::Null) {
                ctx.add_hole(sym, 0, size);
            }
            continue;
        }
        if size > max_data(sh.data.len()).saturating_sub(ctx.data.len()) as u64 {
            return bad("that much initialized data (over 256 MiB in a small file) is not supported");
        }
        let data = Data::begin(ctx, size)?;
        if let Err(e) = write(&space, ctx, &data, sym, init, ty, 0) {
            return bad(format!("{}: {e}", String::from_utf8_lossy(ctx.name(sym))));
        }
        let done = data.end(ctx);
        if let SymKind::Data { init, .. } = &mut ctx.syms[sym.0 as usize].kind {
            *init = done;
        }
    }

    for &(sym, target) in &todo.aliases {
        let (to, off) = address(target)?;
        match &mut ctx.syms[sym.0 as usize].kind {
            SymKind::Alias { target, offset } => (*target, *offset) = (to, off),
            SymKind::IFunc { resolver } if off == 0 => *resolver = to,
            _ => return bad("an ifunc whose resolver is not a function is not supported"),
        }
    }
    check_cycles(ctx, &todo.aliases)?;

    for (name, ty, init) in &todo.special {
        // Elements of the array, if there are any.
        let Some(ids) = space.elements(*init, *ty) else { return bad("bitcode: invalid list of symbols") };
        match &name[..] {
            b"llvm.used" | b"llvm.compiler.used" => {
                for &id in ids {
                    let (sym, _) = address(id)?;
                    ctx.syms[sym.0 as usize].used = true;
                }
            }
            b"llvm.global_ctors" | b"llvm.global_dtors" => {
                for &id in ids {
                    let fields = space.ty(id).and_then(|t| space.elements(id, t));
                    let Some(&[prio, func, data]) = fields else { return bad("bitcode: invalid list of constructors") };
                    let Some(Cst::Num(prio)) = space.eval(prio)? else { return bad("bitcode: invalid list of constructors") };
                    // An entry without function does nothing.
                    if space.eval(func)? == Some(Cst::Num(0)) {
                        continue;
                    }
                    let func = address(func)?.0;
                    let data = match space.eval(data)? {
                        Some(Cst::Num(0)) => None,
                        _ => Some(address(data)?.0),
                    };
                    let to = if name.ends_with(b"ctors") { &mut ctx.ctors } else { &mut ctx.dtors };
                    to.push((prio as u32, func, data));
                }
            }
            // Notes for tools, that never reach the object file.
            b"llvm.global.annotations" => {}
            _ => return bad(format!("the special variable {} is not supported", String::from_utf8_lossy(name))),
        }
    }

    let mut out = Vec::with_capacity(bodies.len());
    for (&(sym, sig, attrs, personality, prefix), &sub) in todo.funcs.iter().zip(bodies) {
        let personality = match personality {
            0 => None,
            p => Some(address(p - 1)?.0),
        };
        if prefix != 0 {
            let id = prefix - 1;
            let Some(ty) = space.ty(id).filter(|&t| types.size(t) < 1 << 20) else { return bad("bitcode: invalid prefix data") };
            let (at, relocs) = (ctx.data.len(), ctx.relocs.len());
            let data = Data::begin(ctx, types.size(ty))?;
            write(&space, ctx, &data, sym, id, ty, 0)?;
            if ctx.relocs.len() != relocs {
                return bad("prefix data holding an address is not supported");
            }
            let bytes = ctx.data.split_off(at);
            ctx.syms[sym.0 as usize].prefix = ctx.str(&bytes);
        }
        out.push(Todo { sym, sig, attrs, personality, sub });
    }
    ctx.sort_holes();
    module_flags(ctx, sh, &space)?;
    ctx.types = types;
    Ok(out)
}

/// Whoever follows aliases must get to an end. Goes over each one once, marking what is done.
fn check_cycles(ctx: &Ctx, aliases: &[(Sym, u32)]) -> R<()> {
    let mut state = vec![0u32; ctx.syms.len()];
    for (n, &(sym, _)) in aliases.iter().enumerate() {
        let mark = n as u32 + 1;
        let mut at = sym;
        while let SymKind::Alias { target, .. } = ctx.sym(at).kind {
            match state[at.0 as usize] {
                0 => state[at.0 as usize] = mark,
                m if m == mark => return bad("bitcode: an alias of itself"),
                _ => break,
            }
            at = target;
        }
    }
    Ok(())
}

/// !llvm.module.flags = !{!{i32 behavior, !"name", value}, ...}
fn module_flags(ctx: &mut Ctx, sh: &Shared, space: &Space) -> R<()> {
    let Some((_, flags)) = sh.md.named.iter().find(|n| n.0 == b"llvm.module.flags") else { return Ok(()) };
    let mut rec = Rec::default();
    for &id in flags {
        if sh.md.node(sh.data, id, &mut rec)? != Md::Node || rec.len() != 3 {
            return truncated();
        }
        let (name, value) = (rec[1], rec[2]);
        let Some(name) = sh.md.string(sh.data, (name as u32).wrapping_sub(1)) else { return truncated() };
        let to = match name {
            b"PIC Level" => &mut ctx.pic,
            b"PIE Level" => &mut ctx.pie,
            _ => continue,
        };
        if let Md::Value(v) = sh.md.node(sh.data, (value as u32).wrapping_sub(1), &mut rec)?
            && let Some(Cst::Num(v)) = space.eval(v)?
        {
            *to = v.min(2) as u8;
        }
    }
    Ok(())
}
