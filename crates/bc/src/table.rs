//! The module's tables: types, attributes and constants, as compact arrays indexed by the ids of the file.
use crate::bits::{Block, BlockInfo, Cursor, Entry, R, Rec, Sub, bad, signed};
use zeus_ir::util::Map;
use zeus_ir::*;

/// Reads every record of a block, skipping the blocks inside.
pub fn records(cur: &mut Cursor, sub: Sub, info: &BlockInfo, rec: &mut Rec, mut f: impl FnMut(u32, &Rec) -> R<()>) -> R<()> {
    let mut block: Block = cur.enter(sub, info);
    loop {
        match cur.next(&mut block, rec)? {
            Entry::End => return Ok(()),
            Entry::Block(s) => cur.pos = s.end,
            Entry::Record(code) => f(code, rec)?,
        }
    }
}

// ---- types ----

/// Types the IR does not have are only refused where they are used: `Ty` has no tag 7.
const fn unknown(why: u32) -> Ty {
    Ty(why << 3 | 7)
}
const WHY: [&str; 10] = [
    "scalable vector types",
    "address spaces other than 0",
    "target extension types",
    "the x86_amx type",
    "the ppc_fp128 type",
    "vectors of this element type or length",
    "types this large or this deeply nested",
    "typed pointers (LLVM 16 and older)",
    "aggregates of types without a size",
    "loads of types without a size",
];

#[derive(Default)]
pub struct TypeTable {
    tys: Vec<Ty>,
    /// The same, without the types no value in memory has.
    data: Vec<Ty>,
}

/// A value of this type can be loaded, stored, chosen.
pub fn is_data(types: &Types, ty: Ty) -> bool {
    match ty.kind() {
        Kind::Void | Kind::Label | Kind::Metadata | Kind::Token => false,
        Kind::Agg(_) => !matches!(types.def(ty), TypeDef::Func { .. } | TypeDef::Opaque),
        _ => true,
    }
}

/// Bytes above which a type is refused, so that sizes never overflow.
const MAX_SIZE: u64 = 1 << 46;
const MAX_DEPTH: u32 = 200;

impl TypeTable {
    #[inline(always)]
    pub fn get(&self, id: u64) -> R<Ty> {
        match self.tys.get(id as usize) {
            Some(&t) if t.0 & 7 != 7 => Ok(t),
            t => refuse(t),
        }
    }
    /// The same for a type that must have a size.
    #[inline(always)]
    pub fn data(&self, id: u64) -> R<Ty> {
        match self.data.get(id as usize) {
            Some(&t) if t.0 & 7 != 7 => Ok(t),
            t => refuse(t),
        }
    }
    pub fn read(cur: &mut Cursor, sub: Sub, info: &BlockInfo, types: &mut Types) -> R<TypeTable> {
        let mut tys: Vec<Ty> = Vec::new();
        // How deep aggregates nest: what walks them is recursive.
        let mut depth: Vec<u32> = Vec::new();
        records(cur, sub, info, &mut Rec::default(), |code, r| {
            let is_func = matches!(code, 9 | 21);
            let first_bad = |ids: &[u64]| -> R<Option<Ty>> {
                for &i in ids {
                    match tys.get(i as usize) {
                        Some(&t) if t.0 & 7 != 7 && !is_func && !is_data(types, t) => return Ok(Some(unknown(8))),
                        Some(&t) if t.0 & 7 != 7 => {}
                        Some(&t) => return Ok(Some(t)),
                        None => return bad("bitcode: recursive or missing type"),
                    }
                }
                Ok(None)
            };
            let below = |ids: &[u64]| 1 + ids.iter().map(|&i| depth[i as usize]).max().unwrap_or(0);
            let mut deep = 0;
            let ty = match code {
                // NUMENTRY and STRUCT_NAME: names never matter.
                1 | 19 => return Ok(()),
                2 => Ty::VOID,
                3 => Ty::F32,
                4 => Ty::F64,
                5 => Ty::LABEL,
                6 => types.intern(TypeDef::Opaque),
                // An integer, or LLVM 23's "byte", an integer that may hold pieces of pointers.
                7 | 27 => match r.at(0) {
                    n @ 1..=0x80_0000 => Ty::int(n as u32),
                    _ => return bad("bitcode: invalid integer width"),
                },
                8 => unknown(7),
                10 => Ty::F16,
                23 => Ty::BF16,
                13 => Ty::F80,
                14 => Ty::F128,
                15 => unknown(4),
                16 => Ty::METADATA,
                17 => Ty::vec(1, Ty::I64).unwrap(),
                22 => Ty::TOKEN,
                24 => unknown(3),
                25 if r.at(0) == 0 => Ty::PTR,
                25 => unknown(1),
                26 => unknown(2),
                11 => {
                    if let Some(t) = first_bad(&[r.at(1)])? {
                        t
                    } else {
                        let elem = tys[r.at(1) as usize];
                        deep = below(&[r.at(1)]);
                        match types.size(elem).checked_mul(r.at(0)) {
                            Some(n) if n <= MAX_SIZE && deep <= MAX_DEPTH => types.array(elem, r.at(0)),
                            _ => unknown(6),
                        }
                    }
                }
                12 => {
                    let elem = match first_bad(&[r.at(1)])? {
                        Some(t) => t,
                        None => tys[r.at(1) as usize],
                    };
                    if r.at(2) != 0 {
                        unknown(0)
                    } else if elem.0 & 7 == 7 {
                        elem
                    } else {
                        u32::try_from(r.at(0)).ok().and_then(|n| Ty::vec(n, elem)).unwrap_or(unknown(5))
                    }
                }
                18 | 20 | 21 | 9 => {
                    // [packed or variadic, fields]; the old function type has one unused field more.
                    let ids = r.get(if code == 9 { 2 } else { 1 }..).unwrap_or(&[]);
                    if let Some(t) = first_bad(ids)? {
                        t
                    } else {
                        let mut list = ids.iter().map(|&i| tys[i as usize]);
                        deep = below(ids);
                        if matches!(code, 9 | 21) {
                            let Some(ret) = list.next() else { return bad("bitcode: invalid function type") };
                            types.intern(TypeDef::Func { ret, params: list.collect(), vararg: r.at(0) != 0 })
                        } else {
                            let fields: Box<[Ty]> = list.collect();
                            // Padding is less than 16 bytes per field, or than the biggest vector.
                            let size = fields.iter().fold(0u64, |n, &t| n.saturating_add(types.size(t) + types.align(t) as u64));
                            if size > MAX_SIZE || deep > MAX_DEPTH {
                                unknown(6)
                            } else {
                                types.intern(TypeDef::Struct { fields, packed: r.at(0) != 0 })
                            }
                        }
                    }
                }
                _ => return bad(format!("bitcode: unknown type code {code}")),
            };
            tys.push(ty);
            depth.push(deep);
            Ok(())
        })?;
        let data = tys.iter().map(|&t| if t.0 & 7 == 7 || is_data(types, t) { t } else { unknown(9) }).collect();
        Ok(TypeTable { tys, data })
    }
}

#[cold]
#[inline(never)]
fn refuse<T>(t: Option<&Ty>) -> R<T> {
    match t {
        Some(t) => bad(format!("{} are not supported", WHY[(t.0 >> 3) as usize])),
        None => bad("bitcode: invalid type"),
    }
}

// ---- attributes ----

/// LLVM's names by number (`AttributeKindCodes`): [`lower::Attrs`] knows what they mean.
const ATTRS: [&str; 110] = [
    "", "align", "alwaysinline", "byval", "inlinehint", "inreg", "minsize", "naked", "nest", "noalias", "nobuiltin",
    "nocapture", "noduplicate", "noimplicitfloat", "noinline", "nonlazybind", "noredzone", "noreturn", "nounwind",
    "optsize", "readnone", "readonly", "returned", "returns_twice", "signext", "alignstack", "ssp", "sspreq", "sspstrong",
    "sret", "sanitize_address", "sanitize_thread", "sanitize_memory", "uwtable", "zeroext", "builtin", "cold", "optnone",
    "inalloca", "nonnull", "jumptable", "dereferenceable", "dereferenceable_or_null", "convergent", "safestack",
    "argmemonly", "swiftself", "swifterror", "norecurse", "inaccessiblememonly", "inaccessiblemem_or_argmemonly",
    "allocsize", "writeonly", "speculatable", "strictfp", "sanitize_hwaddress", "nocf_check", "optforfuzzing",
    "shadowcallstack", "speculative_load_hardening", "immarg", "willreturn", "nofree", "nosync", "sanitize_memtag",
    "preallocated", "nomerge", "null_pointer_is_valid", "noundef", "byref", "mustprogress", "nocallback", "hot",
    "noprofile", "vscale_range", "swiftasync", "nosanitize_coverage", "elementtype", "disable_sanitizer_instrumentation",
    "nosanitize_bounds", "allocalign", "allocptr", "allockind", "presplitcoroutine", "fn_ret_thunk_extern", "skipprofile",
    "memory", "nofpclass", "optdebug", "writable", "coro_only_destroy_when_complete", "dead_on_unwind", "range",
    "sanitize_numerical_stability", "initializes", "hybrid_patchable", "sanitize_realtime", "sanitize_realtime_blocking",
    "coro_elide_safe", "noext", "nodivergencesource", "sanitize_type", "captures", "dead_on_return",
    "sanitize_alloc_token", "nocreateundeforpoison", "denormal_fpenv", "nooutline", "flatten", "noipa",
];

/// What an attribute list says, decoded once.
#[derive(Clone, Default)]
pub struct AttrList {
    /// Of the function, or of the call.
    pub func: lower::Attrs,
    pub ret: Param,
    /// Without the trailing ones that say nothing.
    pub params: Box<[Param]>,
    /// `elementtype` by parameter, empty when there is none.
    pub elems: Box<[Ty]>,
    /// Attributes that change what the program must do, and that Zeus does not have.
    pub refused: Option<&'static str>,
}

struct Group {
    /// 0 for the returned value, 1 and up for parameters, `u32::MAX` for the function.
    index: u32,
    attrs: lower::Attrs,
}

#[derive(Default)]
pub struct Attrs {
    groups: Map<u64, Group>,
    lists: Vec<AttrList>,
}

impl Attrs {
    /// `id` is 0 for none.
    #[inline]
    pub fn get(&self, id: u64) -> R<Option<&AttrList>> {
        if id == 0 {
            return Ok(None);
        }
        match self.lists.get(id as usize - 1) {
            None => bad("bitcode: invalid attribute list"),
            l => Ok(l),
        }
    }

    pub fn read_groups(&mut self, cur: &mut Cursor, sub: Sub, info: &BlockInfo, tys: &TypeTable, types: &Types) -> R<()> {
        records(cur, sub, info, &mut Rec::default(), |code, r| {
            if code != 3 {
                return Ok(());
            }
            if r.len() < 2 {
                return bad("bitcode: invalid attribute group");
            }
            let mut g = Group { index: r[1] as u32, attrs: lower::Attrs::default() };
            let mut i = 2;
            while i < r.len() {
                let form = r[i];
                let name = ATTRS.get(r.at(i + 1) as usize).copied().unwrap_or("").as_bytes();
                i += 2;
                match form {
                    0 | 5 => match name {
                        b"byval" => return bad("byval without its type (LLVM 16 and older) is not supported"),
                        _ => g.attrs.flag(name),
                    },
                    1 => {
                        let v = r.at(i);
                        i += 1;
                        g.attrs.int(name, if name == b"memory" { memory(v) } else { v });
                    }
                    6 => {
                        let ty = tys.get(r.at(i))?;
                        i += 1;
                        g.attrs.typed(name, ty, types.size(ty), types.align(ty));
                    }
                    // Strings: [name, 0], or [name, 0, value, 0].
                    3 | 4 => {
                        i -= 1;
                        let mut string = || {
                            let s: Vec<u8> = r[i.min(r.len())..].iter().take_while(|&&c| c != 0).map(|&c| c as u8).collect();
                            i += s.len() + 1;
                            s
                        };
                        let key = string();
                        let value = if form == 4 { string() } else { Vec::new() };
                        g.attrs.string(&key, &value);
                    }
                    // Ranges only help optimizations. [width, low, high], or [count, width, count x (low, high)].
                    7 | 8 => {
                        let (n, width) = if form == 7 { (1, r.at(i)) } else { (r.at(i), r.at(i + 1)) };
                        i += form as usize - 6;
                        for _ in 0..n {
                            i += 2;
                            if width > 64 {
                                let words = r.at(i - 2);
                                i = (i - 1).saturating_add(words as u32 as usize).saturating_add((words >> 32) as usize);
                            }
                            if i > r.len() {
                                return bad("bitcode: invalid attribute group");
                            }
                        }
                    }
                    _ => return bad("bitcode: invalid attribute group"),
                }
            }
            self.groups.insert(r[0], g);
            Ok(())
        })
    }

    pub fn read_lists(&mut self, cur: &mut Cursor, sub: Sub, info: &BlockInfo) -> R<()> {
        let groups = &self.groups;
        let lists = &mut self.lists;
        records(cur, sub, info, &mut Rec::default(), |code, r| {
            let mut l = AttrList::default();
            let (mut params, mut elems): (Vec<Param>, Vec<Ty>) = (Vec::new(), Vec::new());
            if code != 2 {
                return bad("bitcode: attributes of LLVM 3.2 or older");
            }
            for &id in r.iter() {
                let Some(g) = groups.get(&id) else { return bad("bitcode: invalid attribute group") };
                l.refused = l.refused.or(g.attrs.refused);
                match g.index {
                    u32::MAX => l.func = g.attrs.clone(),
                    0 => l.ret = g.attrs.p,
                    n if n <= 1 << 16 => {
                        let n = n as usize;
                        params.resize(params.len().max(n), Param::default());
                        params[n - 1] = g.attrs.p;
                        if !g.attrs.elem.is_void() {
                            elems.resize(elems.len().max(n), Ty::VOID);
                            elems[n - 1] = g.attrs.elem;
                        }
                    }
                    _ => return bad("bitcode: invalid attribute group"),
                }
            }
            if l.ret.attrs.has(ParamAttr::NOALIAS) {
                l.func.f.set(FnAttr::ALLOC);
            }
            while params.last() == Some(&Param::default()) {
                params.pop();
            }
            (l.params, l.elems) = (params.into(), elems.into());
            lists.push(l);
            Ok(())
        })
    }
}

/// The value of a `memory` attribute as written today. The version is in the high byte: the first had three places only
/// (arguments, inaccessible, other), and "other" held errno.
fn memory(v: u64) -> u64 {
    let other = v >> 4 & 3;
    if v >> 56 == 0 { v & 15 | other << 4 | other << 6 } else { v & (1 << 56) - 1 }
}

// ---- constants ----

#[derive(Copy, Clone, PartialEq, Debug)]
pub enum CstKind {
    /// Zero of any type.
    Null,
    Undef,
    Poison,
    /// Integer, pointer or float of 64 bits at most: a, b: low and high half.
    Bits,
    /// Anything else without symbols, as in memory (vectors of small integers are packed): a: offset in `bytes`, b: length.
    /// For an array, elements are spaced as in memory too.
    Bytes,
    /// a: offset in `ids`, b: how many.
    Agg,
    /// op, flags, sub, a, b: value ids.
    Bin,
    /// op, a: value id, b: type of the operand.
    Cast,
    /// a: offset in `ids` (base first), b: how many, c: type the first index steps over. flags: INBOUNDS, NUW.
    Gep,
    /// a: offset in `ids` of the operands. op: Select, ExtractElt, InsertElt, Shuffle.
    Many,
    /// a: value id of the function, b: number of the block.
    BlockAddr,
    /// dso_local_equivalent, no_cfi. a: value id.
    Same,
    /// a: index in `asms`.
    Asm,
    /// a: index in `refused`.
    Refused,
}

#[derive(Copy, Clone, Debug)]
pub struct Const {
    pub kind: CstKind,
    pub op: Op,
    pub flags: Fl,
    pub sub: u16,
    pub ty: Ty,
    pub a: u32,
    pub b: u32,
    pub c: u32,
}

/// Constants in the order of their value ids, with what they refer to in side arrays.
#[derive(Default)]
pub struct Consts {
    pub list: Vec<Const>,
    pub ids: Vec<u32>,
    pub bytes: Vec<u8>,
    pub asms: Vec<InlineAsm>,
    /// Function type of each of `asms`: signatures are interned at the call.
    pub asm_ty: Vec<Ty>,
    pub refused: Vec<String>,
}

pub fn cast_op(code: u64) -> Option<Op> {
    use Op::*;
    // PTRTOADDR, the last one, only drops the provenance.
    [Trunc, ZExt, SExt, FpToUi, FpToSi, UiToFp, SiToFp, FpTrunc, FpExt, PtrToInt, IntToPtr, BitCast, BitCast, PtrToInt]
        .get(code as usize)
        .copied()
}
/// Binary operation of a type, with its flags.
#[inline]
pub fn bin_op(code: u64, float: bool, flags: u64) -> Option<(Op, Fl)> {
    use Op::*;
    if float {
        let op = match code {
            0 => FAdd,
            1 => FSub,
            2 => FMul,
            4 => FDiv,
            6 => FRem,
            _ => return None,
        };
        return Some((op, fast_math(flags)));
    }
    let op = *[Add, Sub, Mul, UDiv, SDiv, URem, SRem, Shl, LShr, AShr, And, Or, Xor].get(code as usize)?;
    let fl = match op {
        // Same bits: 0 for no unsigned wrap, 1 for no signed wrap.
        Add | Sub | Mul | Shl => Fl(flags as u8 & 3),
        UDiv | SDiv | LShr | AShr if flags & 1 != 0 => Fl::EXACT,
        Or if flags & 1 != 0 => Fl::DISJOINT,
        _ => Fl::NONE,
    };
    Some((op, fl))
}
/// LLVM's bit 0 is the old "everything", and the others are ours one place up.
#[inline(always)]
pub fn fast_math(flags: u64) -> Fl {
    // Legacy bit 0 (unsafe algebra), then nnan ninf nsz arcp contract afn reassoc.
    if flags & 1 != 0 { Fl(0x7f) } else { Fl((flags >> 1) as u8 & 0x7f) }
}
#[inline(always)]
pub fn gep_flags(flags: u64) -> Fl {
    let mut fl = Fl::NONE;
    if flags & 1 != 0 {
        fl |= Fl::INBOUNDS;
    }
    if flags & 4 != 0 {
        fl |= Fl::NUW;
    }
    fl
}

impl Consts {
    /// The value ids of an Agg, a Gep or a Many.
    #[inline]
    pub fn ids_of(&self, c: &Const) -> &[u32] {
        &self.ids[c.a as usize..(c.a + c.b) as usize]
    }
    #[inline]
    pub fn bytes_of(&self, c: &Const) -> &[u8] {
        &self.bytes[c.a as usize..(c.a + c.b) as usize]
    }
    pub fn clear(&mut self) {
        self.list.clear();
        self.ids.clear();
        self.bytes.clear();
        self.asms.clear();
        self.asm_ty.clear();
        self.refused.clear();
    }

    pub fn read(&mut self, cur: &mut Cursor, sub: Sub, info: &BlockInfo, rec: &mut Rec, tys: &TypeTable, types: &Types) -> R<()> {
        let mut block = cur.enter(sub, info);
        let mut ty = Ty::I32;
        // A type the IR does not have makes its constants unusable, not the file.
        let mut why: Option<String> = None;
        loop {
            let code = match cur.next(&mut block, rec)? {
                Entry::End => return Ok(()),
                Entry::Block(s) => {
                    cur.pos = s.end;
                    continue;
                }
                Entry::Record(code) => code,
            };
            if code == 1 {
                match tys.get(rec.at(0)) {
                    Ok(t) if t.is_void() || t == Ty::LABEL => return bad("bitcode: invalid type of constant"),
                    Ok(t) => (ty, why) = (t, None),
                    Err(e) => (ty, why) = (Ty::I32, Some(e.to_string())),
                }
                continue;
            }
            let c = match why {
                None => self.one(code, rec, ty, tys, types)?,
                Some(ref w) => self.refuse(ty, w.clone()),
            };
            self.list.push(c);
        }
    }

    fn refuse(&mut self, ty: Ty, why: String) -> Const {
        self.refused.push(why);
        Const { a: self.refused.len() as u32 - 1, ..Const::new(CstKind::Refused, ty) }
    }
    fn put_ids(&mut self, ids: impl IntoIterator<Item = u64>) -> (u32, u32) {
        let at = self.ids.len();
        self.ids.extend(ids.into_iter().map(|i| i as u32));
        (at as u32, (self.ids.len() - at) as u32)
    }

    #[inline]
    fn one(&mut self, code: u32, r: &Rec, ty: Ty, tys: &TypeTable, types: &Types) -> R<Const> {
        let new = |kind| Const::new(kind, ty);
        let need = |n: usize| if r.len() < n { bad("bitcode: invalid constant") } else { Ok(()) };
        Ok(match code {
            2 => {
                if ty.is_agg() && matches!(types.def(ty), TypeDef::Func { .. } | TypeDef::Opaque) {
                    return bad("bitcode: invalid type of constant");
                }
                new(CstKind::Null)
            }
            3 => new(CstKind::Undef),
            26 => new(CstKind::Poison),
            // INTEGER and BYTE, then the wide ones.
            4 | 35 | 5 | 36 => {
                need(1)?;
                let s = ty.scalar();
                if !s.is_int() {
                    return bad("bitcode: invalid integer constant");
                }
                if matches!(code, 4 | 35) && !ty.is_vec() && ty.bits() <= 64 {
                    return Ok(Const::bits(ty, trunc(signed(r[0]) as u64, ty.bits())));
                }
                let mut words: Vec<u64> = r.iter().map(|&w| signed(w) as u64).collect();
                // Only the words that say something are written.
                if matches!(code, 4 | 35) && (words[0] as i64) < 0 {
                    words.resize(s.bits().div_ceil(64) as usize, u64::MAX);
                }
                self.splat(ty, &words)
            }
            6 => {
                need(1)?;
                let s = ty.scalar();
                if !s.is_float() {
                    return bad("bitcode: invalid float constant");
                }
                if !ty.is_vec() && s.bits() <= 64 {
                    return Ok(Const::bits(ty, trunc(r[0], s.bits())));
                }
                let words = match s {
                    // Stored with the sign and exponent apart.
                    Ty::F80 => vec![r.at(1) & 0xffff | r[0] << 16, r[0] >> 48],
                    _ => r.to_vec(),
                };
                self.splat(ty, &words)
            }
            7 => {
                if !(ty.is_agg() || ty.is_vec()) {
                    return bad("bitcode: invalid aggregate constant");
                }
                let n = if ty.is_vec() { ty.lanes() as u64 } else { types.fields(ty) };
                if n != r.len() as u64 {
                    return bad("bitcode: invalid number of elements in a constant");
                }
                let (a, b) = self.put_ids(r.iter().copied());
                Const { a, b, ..new(CstKind::Agg) }
            }
            // STRING, and CSTRING which adds the final zero.
            8 | 9 => {
                let a = self.bytes.len();
                self.bytes.extend(r.iter().map(|&c| c as u8));
                if code == 9 {
                    self.bytes.push(0);
                }
                self.check_data(ty, Ty::I8, self.bytes.len() - a, types)?;
                Const { a: a as u32, b: (self.bytes.len() - a) as u32, ..new(CstKind::Bytes) }
            }
            // DATA: elements of 1, 2, 4 or 8 bytes.
            22 => {
                let elt = if ty.is_vec() || (ty.is_agg() && types.fields(ty) > 0) { types.field(ty, 0).0 } else { Ty::VOID };
                let size = match elt.bits() {
                    n @ (8 | 16 | 32 | 64) if !elt.is_vec() => n as usize / 8,
                    _ => return bad("bitcode: invalid data constant"),
                };
                self.check_data(ty, elt, r.len(), types)?;
                let a = self.bytes.len();
                match size {
                    1 => self.bytes.extend(r.iter().map(|&v| v as u8)),
                    2 => self.bytes.extend(r.iter().flat_map(|&v| (v as u16).to_le_bytes())),
                    4 => self.bytes.extend(r.iter().flat_map(|&v| (v as u32).to_le_bytes())),
                    _ => self.bytes.extend(r.iter().flat_map(|&v| v.to_le_bytes())),
                }
                Const { a: a as u32, b: (self.bytes.len() - a) as u32, ..new(CstKind::Bytes) }
            }
            10 => {
                need(3)?;
                match bin_op(r[0], ty.scalar().is_float(), r.at(3)) {
                    Some((op, flags)) => Const { op, flags, a: r[1] as u32, b: r[2] as u32, ..new(CstKind::Bin) },
                    None => return bad("bitcode: invalid constant operation"),
                }
            }
            25 => {
                need(2)?;
                Const { op: Op::FNeg, a: r[1] as u32, b: ty.0, ..new(CstKind::Cast) }
            }
            11 => {
                need(3)?;
                let Some(op) = cast_op(r[0]) else { return bad("bitcode: invalid constant cast") };
                Const { op, a: r[2] as u32, b: tys.get(r[1])?.0, ..new(CstKind::Cast) }
            }
            // GEPs: [type, (flags), (range), (type, value) pairs].
            12 | 20 | 24 | 31 | 32 => {
                need(3)?;
                let mut at = 1;
                let mut flags = if code == 20 { Fl::INBOUNDS } else { Fl::NONE };
                if code >= 24 {
                    flags = gep_flags(if code == 24 { r[1] & 1 } else { r[1] });
                    at = 2;
                } else if r.len() % 2 == 0 {
                    return self.typed_pointers();
                }
                if code == 31 {
                    let width = r.at(at);
                    at += 3;
                    if width > 64 {
                        let words = r.at(at - 2);
                        at = at - 1 + words as u32 as usize + (words >> 32) as usize;
                    }
                }
                if at >= r.len() || (r.len() - at) % 2 != 0 {
                    return bad("bitcode: invalid constant address");
                }
                let step = tys.get(r[0])?;
                let (a, b) = self.put_ids(r[at..].chunks_exact(2).map(|p| p[1]));
                Const { flags, a, b, c: step.0, ..new(CstKind::Gep) }
            }
            13 => {
                need(3)?;
                let (a, b) = self.put_ids(r[..3].iter().copied());
                Const { op: Op::Select, a, b, ..new(CstKind::Many) }
            }
            // [type, value, (type), index]
            14 => {
                need(3)?;
                let (a, b) = self.put_ids([r[1], r[r.len().min(4) - 1]]);
                Const { op: Op::ExtractElt, a, b, ..new(CstKind::Many) }
            }
            15 => {
                need(3)?;
                let (a, b) = self.put_ids([r[0], r[1], r[r.len().min(4) - 1]]);
                Const { op: Op::InsertElt, a, b, ..new(CstKind::Many) }
            }
            16 | 19 => {
                let from = (code == 19) as usize;
                need(3 + from)?;
                let (a, b) = self.put_ids(r[from..from + 3].iter().copied());
                Const { op: Op::Shuffle, a, b, ..new(CstKind::Many) }
            }
            17 => {
                need(4)?;
                let float = tys.get(r[0])?.scalar().is_float();
                let (op, sub) = match r[3] {
                    p @ 0..=15 if float => (Op::FCmp, p as u16),
                    p @ 32..=41 if !float => (Op::ICmp, p as u16 - 32),
                    _ => return bad("bitcode: invalid comparison"),
                };
                Const { op, sub, a: r[1] as u32, b: r[2] as u32, ..new(CstKind::Bin) }
            }
            // [function type, flags, length, template, length, constraints]
            30 => {
                need(3)?;
                let fty = tys.get(r[0])?;
                if !(fty.is_agg() && matches!(types.def(fty), TypeDef::Func { .. })) {
                    return bad("bitcode: invalid inline assembly");
                }
                let mut rest = &r[2..];
                let mut string = || -> R<Box<[u8]>> {
                    match rest.split_first() {
                        Some((&n, tail)) if n <= tail.len() as u64 => {
                            let (s, tail) = tail.split_at(n as usize);
                            rest = tail;
                            Ok(s.iter().map(|&c| c as u8).collect())
                        }
                        _ => bad("bitcode: invalid inline assembly"),
                    }
                };
                self.asms.push(InlineAsm {
                    template: string()?,
                    constraints: string()?,
                    side_effect: r[1] & 1 != 0,
                    align_stack: r[1] & 2 != 0,
                    intel: r[1] & 4 != 0,
                    can_unwind: r[1] & 8 != 0,
                    sig: SigId(0),
                    elem_types: Box::default(),
                });
                self.asm_ty.push(fty);
                Const { a: self.asms.len() as u32 - 1, ..new(CstKind::Asm) }
            }
            18 | 23 | 28 => return self.typed_pointers(),
            21 => {
                need(3)?;
                Const { a: r[1] as u32, b: r[2] as u32, ..new(CstKind::BlockAddr) }
            }
            27 | 29 => {
                need(2)?;
                Const { a: r[1] as u32, ..new(CstKind::Same) }
            }
            33 | 34 => self.refuse(ty, "pointer authentication constants are not supported".into()),
            _ => return bad(format!("bitcode: unknown constant code {code}")),
        })
    }
    fn typed_pointers(&self) -> R<Const> {
        bad("typed pointers (LLVM 16 and older) are not supported")
    }

    /// The length written must be that of the type: what follows relies on it.
    fn check_data(&self, ty: Ty, elt: Ty, n: usize, types: &Types) -> R<()> {
        if self.bytes.len() > u32::MAX as usize {
            return bad("constants over 4 GiB are not supported");
        }
        let ok = if ty.is_vec() {
            ty.scalar() == elt && ty.lanes() as usize == n
        } else {
            ty.is_agg() && matches!(types.def(ty), TypeDef::Array { elem, len } if *elem == elt && *len == n as u64)
        };
        if ok { Ok(()) } else { bad("bitcode: invalid data constant") }
    }

    /// A scalar given by its words, repeated in every lane of a vector.
    fn splat(&mut self, ty: Ty, words: &[u64]) -> Const {
        let s = ty.scalar();
        let bits = s.bits();
        let a = self.bytes.len();
        pack(&mut self.bytes, bits, (0..ty.lanes()).map(|_| words));
        Const { a: a as u32, b: (self.bytes.len() - a) as u32, ..Const::new(CstKind::Bytes, ty) }
    }
}

/// Appends integers of `bits` bits given by their words, packed as in a vector, up to a whole number of bytes.
pub fn pack<'w>(out: &mut Vec<u8>, bits: u32, lanes: impl Iterator<Item = &'w [u64]>) {
    let mut at = out.len() * 8;
    for words in lanes {
        let mut left = bits;
        for i in 0.. {
            if left == 0 {
                break;
            }
            let n = left.min(64);
            put_bits(out, at, words.get(i).copied().unwrap_or(0), n);
            at += n as usize;
            left -= n;
        }
    }
}
fn put_bits(out: &mut Vec<u8>, at: usize, v: u64, n: u32) {
    let v = trunc(v, n) as u128;
    let end = (at + n as usize).div_ceil(8);
    if out.len() < end {
        out.resize(end, 0);
    }
    for (o, b) in out[at / 8..end].iter_mut().zip((v << (at % 8)).to_le_bytes()) {
        *o |= b;
    }
}

impl Const {
    pub fn new(kind: CstKind, ty: Ty) -> Const {
        Const { kind, op: Op::Nop, flags: Fl::NONE, sub: 0, ty, a: 0, b: 0, c: 0 }
    }
    #[inline]
    pub fn imm(&self) -> u64 {
        self.a as u64 | (self.b as u64) << 32
    }
    pub fn bits(ty: Ty, v: u64) -> Const {
        Const { a: v as u32, b: (v >> 32) as u32, ..Const::new(CstKind::Bits, ty) }
    }
}
