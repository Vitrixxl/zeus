//! Types, constants and attributes.
use super::*;
use zeus_ir::lower::At;

words! {
    I1 "i1", I8 "i8", I16 "i16", I32 "i32", I64 "i64", I128 "i128", VOID "void", HALF "half", BFLOAT "bfloat", FLOAT "float",
    DOUBLE "double", X86_FP80 "x86_fp80", FP128 "fp128", LABEL "label", METADATA "metadata", TOKEN "token", X "x",
    VSCALE "vscale",
    TRUE "true", FALSE "false", UNDEF "undef", POISON "poison", ZEROINITIALIZER "zeroinitializer", SPLAT "splat",
    GETELEMENTPTR "getelementptr", PTRTOINT "ptrtoint", PTRTOADDR "ptrtoaddr", INTTOPTR "inttoptr", BITCAST "bitcast",
    ADDRSPACECAST "addrspacecast", TRUNC "trunc", ADD "add", SUB "sub", XOR "xor", BLOCKADDRESS "blockaddress",
    DSO_LOCAL_EQUIVALENT "dso_local_equivalent", NO_CFI "no_cfi", TO "to", INRANGE "inrange",
    NOUNDEF "noundef", NONNULL "nonnull", SIGNEXT "signext", ZEROEXT "zeroext", NOALIAS "noalias", READONLY "readonly",
    WRITEONLY "writeonly", READNONE "readnone", NOCAPTURE "nocapture", RETURNED "returned", NOFREE "nofree",
    IMMARG "immarg", INREG "inreg", NEST "nest", NOEXT "noext", SWIFTSELF "swiftself", SWIFTERROR "swifterror",
    SWIFTASYNC "swiftasync", ALLOCALIGN "allocalign", ALLOCPTR "allocptr", WRITABLE "writable",
    DEAD_ON_UNWIND "dead_on_unwind", DEAD_ON_RETURN "dead_on_return", NOMERGE "nomerge",
    DEREFERENCEABLE "dereferenceable", DEREFERENCEABLE_OR_NULL "dereferenceable_or_null", CAPTURES "captures",
    BYVAL "byval", BYREF "byref", SRET "sret", ELEMENTTYPE "elementtype", INALLOCA "inalloca", PREALLOCATED "preallocated",
    RANGE "range", INITIALIZES "initializes", NOFPCLASS "nofpclass", ALIGNSTACK "alignstack",
    MEMORY "memory", READ "read", WRITE "write", READWRITE "readwrite", ARGMEM "argmem", INACCESSIBLEMEM "inaccessiblemem",
    ERRNOMEM "errnomem", ADDRESS "address", ADDRESS_IS_NULL "address_is_null", PROVENANCE "provenance",
    READ_PROVENANCE "read_provenance", RET "ret",
}
pub(crate) const PTR: u64 = key(b"ptr");
const NO: u64 = key(b"none");

impl Reader<'_> {
    // ---- types ----

    #[inline]
    pub(crate) fn ty(&mut self) -> R<Ty> {
        let t = match self.word() {
            PTR => {
                self.next();
                if self.word() == ADDRSPACE {
                    self.next();
                    self.address_space()?;
                }
                Ty::PTR
            }
            I32 => self.simple(Ty::I32),
            I64 => self.simple(Ty::I64),
            I8 => self.simple(Ty::I8),
            I1 => self.simple(Ty::I1),
            _ => self.other_ty()?,
        };
        if self.is(b'(') { self.fn_ty(t) } else { Ok(t) }
    }
    #[inline]
    fn simple(&mut self, t: Ty) -> Ty {
        self.next();
        t
    }
    /// After `addrspace`.
    pub(crate) fn address_space(&mut self) -> R {
        self.expect(b'(')?;
        if self.l.text() != b"0" {
            return Err("only address space 0 is supported".into());
        }
        self.next();
        self.expect(b')')
    }
    fn other_ty(&mut self) -> R<Ty> {
        match self.l.k {
            K::Word => {
                let t = match self.l.key() {
                    VOID => Ty::VOID,
                    I16 => Ty::I16,
                    I128 => Ty::I128,
                    HALF => Ty::F16,
                    BFLOAT => Ty::BF16,
                    FLOAT => Ty::F32,
                    DOUBLE => Ty::F64,
                    X86_FP80 => Ty::F80,
                    FP128 => Ty::F128,
                    LABEL => Ty::LABEL,
                    METADATA => Ty::METADATA,
                    TOKEN => Ty::TOKEN,
                    OPAQUE => self.m.ctx.types.intern(TypeDef::Opaque),
                    _ => match self.l.text() {
                        [b'i', d @ ..] if num::int(d, 32).is_some() => match num::int(d, 32).unwrap() as u32 {
                            n @ 1..=4096 => Ty::int(n),
                            n => return Err(format!("integer type i{n} is not supported").into()),
                        },
                        t => return Err(format!("type '{}' is not supported", String::from_utf8_lossy(t)).into()),
                    },
                };
                self.next();
                Ok(t)
            }
            K::Local => {
                let i = *self.type_names.get(self.l.s, self.l.a, self.l.b);
                if i == NONE {
                    return Err(format!("undefined type %{}", self.show(self.range())).into());
                }
                let t = match self.type_slots[i as usize] {
                    TypeSlot::Done(t) => t,
                    TypeSlot::Busy => return Err("type that contains itself".into()),
                    TypeSlot::At(at) => {
                        self.type_slots[i as usize] = TypeSlot::Busy;
                        let here = self.l;
                        self.goto(at as usize);
                        let t = self.ty()?;
                        self.l = here;
                        self.type_slots[i as usize] = TypeSlot::Done(t);
                        t
                    }
                };
                self.next();
                Ok(t)
            }
            _ if self.is(b'{') => {
                self.next();
                let t = self.fields(false)?;
                self.expect(b'}')?;
                Ok(t)
            }
            _ if self.is(b'<') => {
                self.next();
                if self.eat(b'{') {
                    let t = self.fields(true)?;
                    self.expect(b'}')?;
                    self.expect(b'>')?;
                    return Ok(t);
                }
                if self.word() == VSCALE {
                    return Err("scalable vectors are not supported".into());
                }
                let n = self.number()?;
                self.expect_word(X, "'x'")?;
                let e = self.ty()?;
                self.expect(b'>')?;
                match Ty::vec(n.min(u32::MAX as u64) as u32, e) {
                    Some(t) => Ok(t),
                    None => Err(format!("vector type <{n} x {e:?}> is not supported").into()),
                }
            }
            _ if self.is(b'[') => {
                self.next();
                let n = self.number()?;
                self.expect_word(X, "'x'")?;
                let e = self.ty()?;
                self.expect(b']')?;
                if self.m.ctx.types.size(e).checked_mul(n).is_none_or(|s| s > 1 << 60) {
                    return Err("huge array type".into());
                }
                Ok(self.m.ctx.types.array(e, n))
            }
            _ => self.unexpected("a type"),
        }
    }
    fn fields(&mut self, packed: bool) -> R<Ty> {
        let mut f = Vec::new();
        while !self.is(b'}') {
            f.push(self.ty()?);
            if !self.is(b'}') {
                self.expect(b',')?;
            }
        }
        Ok(self.m.ctx.types.strukt(&f, packed))
    }
    fn fn_ty(&mut self, ret: Ty) -> R<Ty> {
        self.expect(b'(')?;
        let (mut p, mut vararg) = (Vec::new(), false);
        while !self.eat(b')') {
            if self.l.k == K::Dots {
                self.next();
                vararg = true;
            } else {
                p.push(self.ty()?);
            }
            if !self.is(b')') {
                self.expect(b',')?;
            }
        }
        Ok(self.m.ctx.types.func(ret, &p, vararg))
    }

    // ---- constants ----

    /// A literal of a scalar type, on a number.
    fn literal(&mut self, ty: Ty) -> R<Cst> {
        let text = self.l.text();
        if ty.is_int() {
            // Over 128 bits: only small ones here, see `wide`.
            let Some(n) = num::int(text, ty.bits().min(128)) else {
                return Err(format!("'{}' is not an {ty:?}", String::from_utf8_lossy(text)).into());
            };
            self.next();
            return Ok(Cst::Num(n));
        }
        self.next();
        let mut arg = None;
        if text.ends_with(b"nan") && self.eat(b'(') {
            arg = Some(self.l.text());
            self.next();
            self.expect(b')')?;
        }
        match num::float(text, arg, ty) {
            Some(n) => Ok(Cst::Num(n)),
            None => Err(format!("'{}' is not a {ty:?}", String::from_utf8_lossy(text)).into()),
        }
    }
    /// An integer over 128 bits, on a number. `None` when there is something else.
    fn wide(&mut self, ty: Ty) -> R<Option<Vec<u8>>> {
        let hex = self.l.k == K::Word && self.l.text().get(1..3) == Some(b"0x");
        if !ty.is_int() || ty.bits() <= 128 || !hex && self.l.k != K::Num {
            return Ok(None);
        }
        let Some(b) = num::wide_int(self.l.text(), ty.bits()) else {
            return Err(format!("'{}' is not an {ty:?}", self.show(self.range())).into());
        };
        self.next();
        Ok(Some(b))
    }
    /// A constant of a scalar type.
    pub(crate) fn cst(&mut self, ty: Ty) -> R<Cst> {
        match self.l.k {
            K::Num => return self.literal(ty),
            K::Global if ty.is_ptr() => return Ok(Cst::sym(self.sym()?)),
            K::Word => {}
            _ => return self.unexpected("a constant"),
        }
        let w = self.l.key();
        let c = match w {
            NULL if ty.is_ptr() => Cst::Num(0),
            ZEROINITIALIZER => Cst::Num(0),
            TRUE if ty == Ty::I1 => Cst::Num(1),
            FALSE if ty == Ty::I1 => Cst::Num(0),
            UNDEF => Cst::Undef,
            POISON => Cst::Poison,
            _ if self.l.text().get(1..3) == Some(b"0x") => return self.literal(ty),
            _ => {
                let c = self.expression(w)?;
                return Ok(c);
            }
        };
        self.next();
        Ok(c)
    }
    /// A typed scalar constant.
    fn typed_cst(&mut self) -> R<(Ty, Cst)> {
        let t = self.ty()?;
        if t.is_vec() || t.is_agg() {
            return Err("constant expression on a vector or an aggregate is not supported".into());
        }
        Ok((t, self.cst(t)?))
    }
    #[cold]
    fn expression(&mut self, w: u64) -> R<Cst> {
        let name = self.show(self.range());
        self.next();
        let no = || -> R<Cst> { Err(format!("constant expression '{name}' with these operands is not supported").into()) };
        match w {
            GETELEMENTPTR => {
                while !self.is(b'(') {
                    let inrange = self.word() == INRANGE;
                    if self.l.k != K::Word {
                        return self.unexpected("'('");
                    }
                    self.next();
                    if inrange {
                        self.skip_args()?;
                    }
                }
                self.expect(b'(')?;
                let elem = self.ty()?;
                self.expect(b',')?;
                let (_, base) = self.typed_cst()?;
                let (mut idx, mut sym) = (Vec::new(), None);
                while self.eat(b',') {
                    let (t, c) = self.typed_cst()?;
                    match c.as_i64(t.bits()) {
                        Some(i) => idx.push(i),
                        // `getelementptr (i8, ptr @a, i64 ptrtoint (...))`
                        None if idx.is_empty() && self.m.ctx.types.size(elem) == 1 && self.is(b')') => sym = Some(c),
                        None => return no(),
                    }
                }
                self.expect(b')')?;
                let off = lower::const_offset(&self.m.ctx.types, elem, &idx)?;
                base.add(sym.unwrap_or(Cst::Num(off as u64 as u128))).map_or_else(no, Ok)
            }
            PTRTOINT | PTRTOADDR | INTTOPTR | BITCAST | TRUNC | ADDRSPACECAST => {
                self.expect(b'(')?;
                let (from, c) = self.typed_cst()?;
                self.expect_word(TO, "'to'")?;
                let to = self.ty()?;
                self.expect(b')')?;
                if to.is_agg() || to.is_vec() || to.bits() > 64 && !matches!(c, Cst::Num(_)) {
                    return no();
                }
                // Narrower ones are extended with zeros.
                match c {
                    Cst::Num(n) => Ok(Cst::Num(n & u128::MAX >> (128 - from.bits().min(to.bits())))),
                    c if from.bits() < to.bits() => {
                        if matches!(c, Cst::Undef | Cst::Poison) { Ok(c) } else { no() }
                    }
                    c => Ok(c),
                }
            }
            ADD | SUB | XOR => {
                while self.l.k == K::Word {
                    self.next();
                }
                self.expect(b'(')?;
                let (t, a) = self.typed_cst()?;
                self.expect(b',')?;
                let (_, b) = self.typed_cst()?;
                self.expect(b')')?;
                match w {
                    ADD => a.add(b),
                    SUB => a.sub(b),
                    _ => a.xor(b, t.bits()),
                }
                .map_or_else(no, Ok)
            }
            BLOCKADDRESS => {
                self.expect(b'(')?;
                let func = self.sym()?;
                self.expect(b',')?;
                if self.l.k != K::Local {
                    return self.unexpected("a block");
                }
                self.block_refs.push(BlockRef { func, name: self.range(), at: self.l.a as u32 });
                self.next();
                self.expect(b')')?;
                Ok(Cst::Block { func, block: Block(self.block_refs.len() as u32 - 1) })
            }
            DSO_LOCAL_EQUIVALENT | NO_CFI => Ok(Cst::sym(self.sym()?)),
            _ => Err(format!("constant '{name}' is not supported").into()),
        }
    }

    /// Writes a constant of any type at offset `at` of the initializer `d`.
    pub(crate) fn init_part(&mut self, d: &Data, this: Sym, at: u64, ty: Ty) -> R {
        if !ty.is_agg() && !ty.is_vec() {
            if let Some(b) = self.wide(ty)? {
                d.bytes(&mut self.m.ctx, at, &b);
                return Ok(());
            }
            let c = self.cst(ty)?;
            d.scalar(&mut self.m.ctx, this, at, ty, c)?;
            return Ok(());
        }
        match self.word() {
            w @ (ZEROINITIALIZER | UNDEF | POISON) => {
                self.next();
                if w != ZEROINITIALIZER {
                    let n = self.m.ctx.types.size(ty);
                    self.m.ctx.add_hole(this, at, n);
                }
                return Ok(());
            }
            SPLAT => {
                self.next();
                self.expect(b'(')?;
                let (t, c) = self.typed_cst()?;
                self.expect(b')')?;
                if !ty.is_vec() || t != ty.scalar() {
                    return Err("splat of the wrong type".into());
                }
                for i in 0..ty.lanes() {
                    self.lane(d, this, at, t, i, c)?;
                }
                return Ok(());
            }
            0 => {}
            _ => return Err(format!("constant '{}' of this type is not supported", self.show(self.range())).into()),
        }
        if self.l.k == K::CStr {
            let mut v = Vec::new();
            unescape(self.l.text(), &mut v);
            if v.len() as u64 != self.m.ctx.types.size(ty) {
                return Err("string of the wrong length".into());
            }
            self.next();
            d.bytes(&mut self.m.ctx, at, &v);
            return Ok(());
        }
        let close = self.open()?;
        let n = if ty.is_vec() { ty.lanes() as u64 } else { self.m.ctx.types.fields(ty) };
        for i in 0..n {
            if i > 0 {
                self.expect(b',')?;
            }
            let t = self.ty()?;
            let (want, off) = self.m.ctx.types.field(ty, i);
            if t != want {
                return Err("element of the wrong type".into());
            }
            if ty.is_vec() {
                let c = self.cst(t)?;
                self.lane(d, this, at, t, i as u32, c)?;
            } else {
                self.init_part(d, this, at + off, t)?;
            }
        }
        self.close(close)
    }
    /// One lane of a vector in memory.
    fn lane(&mut self, d: &Data, this: Sym, at: u64, t: Ty, i: u32, c: Cst) -> R {
        if t.bits() % 8 == 0 {
            d.scalar(&mut self.m.ctx, this, at + (i * t.bits() / 8) as u64, t, c)?;
            return Ok(());
        }
        match c {
            Cst::Num(0) | Cst::Undef | Cst::Poison => Ok(()),
            _ => Err(format!("initializer with a vector of {t:?} is not supported").into()),
        }
    }
    /// Opening bracket of an aggregate; returns how it closes.
    fn open(&mut self) -> R<&'static [u8]> {
        if self.eat(b'<') {
            return Ok(if self.eat(b'{') { b"}>" } else { b">" });
        }
        if self.eat(b'[') {
            return Ok(b"]");
        }
        self.expect(b'{')?;
        Ok(b"}")
    }
    fn close(&mut self, with: &[u8]) -> R {
        with.iter().try_for_each(|&c| self.expect(c))
    }

    /// A value in a function: a local name or a constant. Instructions a constant takes go at `self.b.at`.
    #[inline]
    pub(crate) fn value(&mut self, ty: Ty) -> R<Val> {
        match self.l.k {
            K::Local => self.local(ty),
            K::Num if ty.is_int() && ty.bits() <= 64 => {
                let Some(n) = num::int(self.l.text(), ty.bits()) else {
                    return Err(format!("'{}' is not an {ty:?}", self.show(self.range())).into());
                };
                self.next();
                Ok(self.b.f.iconst(ty, n as u64))
            }
            K::Global if ty.is_ptr() => {
                let s = self.sym()?;
                Ok(self.b.f.sym_addr(s, 0))
            }
            _ if ty.is_vec() || ty.is_agg() => self.aggregate(ty),
            _ => {
                if let Some(b) = self.wide(ty)? {
                    return Ok(self.b.f.wconst(ty, &b));
                }
                let c = self.cst(ty)?;
                Ok(c.value(&mut self.b.f, self.b.at, ty)?)
            }
        }
    }
    /// A type, then a value.
    #[inline]
    pub(crate) fn typed(&mut self) -> R<(Ty, Val)> {
        let t = self.ty()?;
        Ok((t, self.value(t)?))
    }
    fn aggregate(&mut self, ty: Ty) -> R<Val> {
        let at: At = self.b.at;
        let v = match self.word() {
            ZEROINITIALIZER => self.b.f.zero(ty),
            UNDEF => self.b.f.undef(ty),
            POISON => self.b.f.poison(ty),
            SPLAT if ty.is_vec() => {
                self.next();
                self.expect(b'(')?;
                let (t, v) = self.typed()?;
                self.expect(b')')?;
                if t != ty.scalar() {
                    return Err("splat of the wrong type".into());
                }
                return Ok(lower::aggregate(&mut self.b.f, at, ty, &vec![v; ty.lanes() as usize]));
            }
            0 if self.l.k == K::CStr => {
                let mut v = Vec::new();
                unescape(self.l.text(), &mut v);
                self.next();
                if v.len() as u64 != self.m.ctx.types.size(ty) {
                    return Err("string of the wrong length".into());
                }
                let v: Vec<Val> = v.iter().map(|&b| self.b.f.iconst(Ty::I8, b as u64)).collect();
                return Ok(lower::aggregate(&mut self.b.f, at, ty, &v));
            }
            0 => {
                let close = self.open()?;
                let n = if ty.is_vec() { ty.lanes() as u64 } else { self.m.ctx.types.fields(ty) };
                let mut fields = Vec::new();
                for i in 0..n {
                    if i > 0 {
                        self.expect(b',')?;
                    }
                    let (t, v) = self.typed()?;
                    if t != self.m.ctx.types.field(ty, i).0 {
                        return Err("element of the wrong type".into());
                    }
                    fields.push(v);
                }
                self.close(close)?;
                return Ok(lower::aggregate(&mut self.b.f, at, ty, &fields));
            }
            _ => return Err(format!("constant '{}' of this type is not supported", self.show(self.range())).into()),
        };
        self.next();
        Ok(v)
    }

    // ---- attributes ----

    /// Attributes of a parameter, an argument or a return value; stops at the first word that is not one.
    #[inline]
    pub(crate) fn param_attrs(&mut self, a: &mut Attrs) -> R {
        while matches!(self.l.k, K::Word | K::Str) {
            if self.l.k == K::Str {
                self.string_attr(a)?;
                continue;
            }
            match self.l.key() {
                NOUNDEF => a.p.attrs.set(ParamAttr::NOUNDEF),
                NONNULL => a.p.attrs.set(ParamAttr::NONNULL),
                SIGNEXT => a.p.attrs.set(ParamAttr::SEXT),
                ZEROEXT => a.p.attrs.set(ParamAttr::ZEXT),
                ALIGN => {
                    self.next();
                    a.p.align = self.align()?;
                    continue;
                }
                DEREFERENCEABLE => {
                    self.next();
                    self.expect(b'(')?;
                    let n = self.number()?;
                    a.int(b"dereferenceable", n);
                    self.expect(b')')?;
                    continue;
                }
                CAPTURES => {
                    self.captures(a)?;
                    continue;
                }
                BYVAL | BYREF | SRET | ELEMENTTYPE | INALLOCA | PREALLOCATED => {
                    let name = self.l.text();
                    self.next();
                    self.expect(b'(')?;
                    let t = self.ty()?;
                    self.expect(b')')?;
                    let types = &self.m.ctx.types;
                    a.typed(name, t, types.size(t), types.align(t));
                    continue;
                }
                NOALIAS | READONLY | WRITEONLY | READNONE | NOCAPTURE | RETURNED | NOFREE | INREG | NEST | SWIFTSELF
                | SWIFTERROR | SWIFTASYNC => a.flag(self.l.text()),
                IMMARG | NOEXT | ALLOCALIGN | ALLOCPTR | WRITABLE | DEAD_ON_UNWIND | NOMERGE => {}
                RANGE | INITIALIZES | NOFPCLASS | DEREFERENCEABLE_OR_NULL | DEAD_ON_RETURN | ALIGNSTACK => {
                    self.next();
                    self.skip_args()?;
                    continue;
                }
                _ => break,
            }
            self.next();
        }
        Ok(())
    }
    /// `captures(none)`, `captures(address, ret: address, provenance)`: as the integer bitcode uses.
    fn captures(&mut self, a: &mut Attrs) -> R {
        self.next();
        self.expect(b'(')?;
        let (mut other, mut ret, mut in_ret) = (0, None, false);
        while !self.eat(b')') {
            if self.l.k == K::Label && self.l.key() == RET {
                (ret, in_ret) = (Some(0), true);
                self.next();
                continue;
            }
            let v = match self.word() {
                NO => 0,
                ADDRESS_IS_NULL => 1,
                ADDRESS => 3,
                READ_PROVENANCE => 4,
                PROVENANCE => 12,
                _ => return self.unexpected("what is captured"),
            };
            if in_ret { ret = Some(ret.unwrap_or(0) | v) } else { other |= v }
            self.next();
            self.eat(b',');
        }
        a.int(b"captures", other << 4 | ret.unwrap_or(other));
        Ok(())
    }
    fn string_attr(&mut self, a: &mut Attrs) -> R {
        let k = self.l.text();
        self.next();
        let mut v: &[u8] = b"";
        if self.eat(b'=') {
            if self.l.k != K::Str {
                return self.unexpected("a string");
            }
            v = self.l.text();
            self.next();
        }
        a.string(k, v);
        Ok(())
    }
    /// Attributes of a function or a call; stops at the first thing that cannot be one, or (`one_line`) at the end of the line.
    pub(crate) fn fn_attrs(&mut self, a: &mut Attrs, one_line: bool) -> R {
        while !(one_line && self.l.new_line()) {
            match self.l.k {
                K::AttrNum => {
                    let n = num::int(self.l.text(), 32).unwrap_or(NONE as u128) as usize;
                    let g = self.group(n)?;
                    a.f |= g.f;
                    a.feat |= g.feat;
                    a.builtin |= g.builtin;
                    a.no_builtins |= g.no_builtins;
                    a.refused = a.refused.or(g.refused);
                    self.next();
                }
                K::Str => self.string_attr(a)?,
                K::Word => match self.l.key() {
                    // What can follow attributes.
                    TO | SECTION | PARTITION | COMDAT | ALIGN | GC | PREFIX | PROLOGUE | PERSONALITY | UNNAMED_ADDR
                    | LOCAL_UNNAMED_ADDR | ADDRSPACE => return Ok(()),
                    _ => self.fn_attr(a)?,
                },
                _ => return Ok(()),
            }
        }
        Ok(())
    }
    fn fn_attr(&mut self, a: &mut Attrs) -> R {
        let (name, w) = (self.l.text(), self.l.key());
        self.next();
        match w {
            MEMORY => {
                self.expect(b'(')?;
                let mut bits = 0;
                while !self.eat(b')') {
                    let place = if self.l.k == K::Label {
                        let p = match self.l.key() {
                            ARGMEM => 0,
                            INACCESSIBLEMEM => 1,
                            ERRNOMEM => 2,
                            // target_mem0 and the like
                            _ => 4,
                        };
                        self.next();
                        Some(p)
                    } else {
                        None
                    };
                    let v = match self.word() {
                        NO => 0,
                        READ => 1,
                        WRITE => 2,
                        READWRITE => 3,
                        _ => return self.unexpected("a kind of access"),
                    };
                    self.next();
                    bits = match place {
                        // First, for every place: the next ones are exceptions.
                        None => v * 0x555,
                        Some(4) => bits | v << 8,
                        Some(p) => bits & !(3 << (2 * p)) | v << (2 * p),
                    };
                    self.eat(b',');
                }
                a.int(name, bits);
            }
            ALIGNSTACK => {
                let paren = self.eat(b'(');
                self.eat(b'=');
                let n = self.number()?;
                a.int(name, n);
                if paren {
                    self.expect(b')')?;
                }
            }
            _ => {
                a.flag(name);
                if self.eat(b'=') {
                    self.next();
                }
                self.skip_args()?;
            }
        }
        Ok(())
    }
    /// An attribute group, read the first time it is needed.
    fn group(&mut self, n: usize) -> R<&Attrs> {
        match self.groups.get(n) {
            Some((_, Some(_))) => {}
            Some(&(at, None)) if at > 0 => {
                let here = self.l;
                self.goto(at as usize);
                self.expect(b'{')?;
                let mut a = Attrs::default();
                while !self.is(b'}') {
                    match self.l.k {
                        K::Str => self.string_attr(&mut a)?,
                        K::Word => self.fn_attr(&mut a)?,
                        _ => return self.unexpected("an attribute"),
                    }
                }
                self.l = here;
                self.groups[n].1 = Some(Box::new(a));
            }
            _ => return Err(format!("undefined attribute group #{n}").into()),
        }
        Ok(self.groups[n].1.as_ref().unwrap())
    }
}
