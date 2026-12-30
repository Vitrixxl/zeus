//! Addresses, loads, stores, atomics, block copies.
use super::*;

/// Bytes: copies that may go by eight at a time, see `just_written`.
const SMALL_COPY: u64 = 64;

impl Isel<'_> {
    // ---- addresses ----

    /// The best memory operand for a pointer.
    pub(super) fn addr(&mut self, p: Val) -> Res<Addr> {
        let mut a = Addr { base: R::NONE, idx: R::NONE, scale: 0, disp: 0 };
        let mut index: Option<(Val, u8)> = None;
        let mut p = self.origin(p);
        loop {
            let i = *self.f.inst(p);
            match i.op {
                Op::Gep if self.folds_gep(p, index.is_some()) => {
                    let Some(disp) = a.disp.checked_add(i.disp()) else { break };
                    if i.vb().is_some() {
                        let k = i.sub.trailing_zeros();
                        if i.sub.is_power_of_two() && k <= 3 {
                            index = Some((i.vb(), k as u8));
                        } else {
                            break;
                        }
                    }
                    a.disp = disp;
                    p = self.origin(i.va());
                }
                // Integer additions behind an inttoptr.
                Op::Add | Op::Or if i.op == Op::Add || i.flags.has(Fl::DISJOINT) => {
                    let Some(c) = self.f.as_sconst(i.vb()) else { break };
                    let Some(d) = (c as i32 as i64 == c).then(|| a.disp.checked_add(c as i32)).flatten() else { break };
                    if i.ty.bits() != 64 || self.s.vmap[p.ix()].is_some() {
                        break;
                    }
                    a.disp = d;
                    p = self.origin(i.va());
                }
                Op::Alloca if !i.flags.has(Fl::DYNAMIC) && i.sub <= 4 => {
                    a.base = R::FRAME;
                    a.disp += self.s.alloca[p.ix()];
                    self.index(&mut a, index)?;
                    return Ok(a);
                }
                Op::SymAddr if self.ctx.sym(Sym(i.a)).tls == Tls::No => {
                    let (s, off) = (Sym(i.a), i.sym_off());
                    let whole = off + a.disp as i64;
                    if !self.is_near(s) {
                        a.base = self.sym_base(s)?;
                        if whole as i32 as i64 == whole {
                            a.disp = whole as i32;
                        } else {
                            a.base = self.add_offset(a.base, off)?;
                        }
                        self.index(&mut a, index)?;
                        return Ok(a);
                    }
                    if index.is_none() && whole as i32 as i64 == whole {
                        let n = self.symref(MemKind::Sym, s.0);
                        return Ok(Addr::sym(n, whole as i32));
                    }
                    // One register for all the places of the symbol.
                    if whole as i32 as i64 == whole {
                        a.base = self.sym_base(s)?;
                        a.disp = whole as i32;
                        self.index(&mut a, index)?;
                        return Ok(a);
                    }
                    break;
                }
                Op::SymAddr => {
                    if let Some(m) = self.tls_mem(Sym(i.a), i.sym_off() + a.disp as i64, index.is_some())? {
                        a.base = m.base;
                        a.idx = m.idx;
                        a.disp = m.disp;
                        return Ok(a);
                    }
                    break;
                }
                Op::IConst => {
                    let c = (i.imm() as i64).wrapping_add(a.disp as i64);
                    if c as i32 as i64 == c && index.is_some() {
                        a.disp = c as i32;
                        self.index(&mut a, index)?;
                        return Ok(a);
                    }
                    break;
                }
                _ => break,
            }
        }
        if let Some((n, by)) = self.stepped(p)
            && let Some(d) = i32::try_from(by).ok().and_then(|by| a.disp.checked_add(by))
        {
            (p, a.disp) = (n, d);
        }
        a.base = self.reg(p)?;
        self.index(&mut a, index)?;
        Ok(a)
    }
    fn sym_base(&mut self, s: Sym) -> Res<R> {
        self.hoist((s.0, NONE), |this| this.symbol(s, 0))
    }
    fn index(&mut self, a: &mut Addr, index: Option<(Val, u8)>) -> Res {
        let Some((v, mut scale)) = index else { return Ok(()) };
        let mut v = self.origin(v);
        // index = (x + c) or (x << n), when nothing else wants it.
        for _ in 0..3 {
            let i = *self.f.inst(v);
            if self.s.vmap[v.ix()].is_some() || i.ty.bits() != 64 {
                break;
            }
            let c = self.rhs_signed(&i);
            match (i.op, c) {
                (Op::Add, Some(c)) | (Op::Or, Some(c)) if i.op == Op::Add || i.flags.has(Fl::DISJOINT) => {
                    let Some(d) = c.checked_mul(1 << scale).and_then(|c| c.checked_add(a.disp as i64)) else { break };
                    if d as i32 as i64 != d {
                        break;
                    }
                    a.disp = d as i32;
                }
                (Op::Shl, Some(c)) if c as u64 + scale as u64 <= 3 && self.s.uses[v.ix()] <= 2 => scale += c as u8,
                _ => break,
            }
            v = self.origin(i.va());
        }
        // `origin` went through a `zext`: a narrower constant is unsigned.
        let c = if self.f.ty(v).bits() < 64 { self.f.as_iconst(v).map(|c| c as i64) } else { self.f.as_sconst(v) };
        if let Some(c) = c {
            let d = c.wrapping_mul(1 << scale).wrapping_add(a.disp as i64);
            if d as i32 as i64 == d {
                a.disp = d as i32;
                return Ok(());
            }
        }
        if let Some(by) = self.lowered(v)
            && self.f.ty(v).bits() == 64
            && let d = (by as i64 * (1 << scale)).wrapping_add(a.disp as i64)
            && d as i32 as i64 == d
        {
            (a.idx, a.scale, a.disp) = (self.vreg_of(v), scale, d as i32);
            return Ok(());
        }
        if let Some((n, by)) = self.stepped(v)
            && self.f.ty(v).bits() == 64
            && let d = by.wrapping_mul(1 << scale).wrapping_add(a.disp as i64)
            && d as i32 as i64 == d
        {
            (v, a.disp) = (n, d as i32);
        }
        // ((x >> n) & m) << k, n <= k: x & (m << n), and what is left of the scale. (Tables read by a few bits of a number.)
        let i = *self.f.inst(v);
        if i.op == Op::And
            && self.single(v)
            && self.s.vmap[v.ix()].is_none()
            && let (Some(m), x) = (self.f.as_iconst(i.vb()), i.va())
            && let k = *self.f.inst(x)
            && k.op == Op::LShr
            && self.single(x)
            && self.s.vmap[x.ix()].is_none()
            && let Some(n) = self.f.as_iconst(k.vb())
            && (1..=scale as u64).contains(&n)
            && m << n <= i32::MAX as u64
        {
            let (from, t) = (self.reg(k.va())?, self.gpr(Size::D));
            self.emit(MInst::new(O::AND, Size::D).d(t).a(from).i((m << n) as i32));
            (a.idx, a.scale) = (t, scale - n as u8);
            return Ok(());
        }
        a.idx = self.reg(v)?;
        a.scale = scale;
        Ok(())
    }
    /// Should the parts of this address go in the memory operand rather than its result?
    fn folds_gep(&self, p: Val, indexed: bool) -> bool {
        let i = self.f.inst(p);
        let wanted = self.s.vmap[p.ix()].is_some();
        if self.s.off & if i.vb().is_none() { 16 } else { 4 } != 0 {
            return false;
        }
        if i.vb().is_none() {
            // Only a displacement: the base is as good as the sum, unless the sum is in a register anyway.
            return !wanted || self.f.op(i.va()).is_global() && self.f.op(i.va()) != Op::Param;
        }
        if indexed || wanted {
            return false;
        }
        // Computed out of this loop: one register instead of two.
        let b = self.f.block_of(p);
        if b != self.blk && self.loops.of[b.ix()] != self.loops.of[self.blk.ix()] {
            return false;
        }
        self.s.uses[p.ix()] <= 4
    }

    /// Another way to look at a pointer: base value and constant offset.
    fn base_offset(&self, p: Val) -> (Val, i64) {
        let mut p = self.origin(p);
        let mut off = 0;
        for _ in 0..8 {
            let i = self.f.inst(p);
            if i.op != Op::Gep || i.vb().is_some() {
                break;
            }
            off += i.disp() as i64;
            p = self.origin(i.va());
        }
        let i = self.f.inst(p);
        if i.op == Op::SymAddr { (Val(u32::MAX - 1 - i.a), off + i.sym_off()) } else { (p, off) }
    }
    /// Can the store `s` write what the load `l` reads?
    pub(super) fn may_clobber(&self, s: Val, l: Val) -> bool {
        let (si, li) = (self.f.inst(s), self.f.inst(l));
        if si.op != Op::Store {
            return true;
        }
        if !self.f.alias_info_may_overlap(self.ctx, s, l) {
            return false;
        }
        let ((b1, o1), (b2, o2)) = (self.base_offset(si.vb()), self.base_offset(li.va()));
        let (n1, n2) = (self.f.ty(si.va()).store_bytes() as i64, li.ty.store_bytes() as i64);
        if b1 == b2 {
            return o1 < o2 + n2 && o2 < o1 + n1;
        }
        // Two different objects.
        let object = |v: Val| v.0 > u32::MAX - 0x0fff_ffff || self.f.op(v) == Op::Alloca;
        !(object(b1) && object(b2))
    }
    /// Can the load `l` of this block be done at the current instruction instead?
    pub(super) fn moves_here(&self, l: Val) -> bool {
        if self.f.block_of(l) != self.blk {
            return false;
        }
        if self.s.epoch[l.ix()] == self.s.epoch[self.at.ix()] {
            return true;
        }
        let mut v = self.f.prev(self.at);
        for _ in 0..24 {
            if v == l || v.is_none() {
                return v == l;
            }
            let i = self.f.inst(v);
            if self.writes(i) && self.may_clobber(v, l) {
                return false;
            }
            v = self.f.prev(v);
        }
        false
    }
    /// If `v` is a load that only the current instruction needs, of at least `bytes` bytes: the address of its first ones.
    pub(super) fn foldable_load(&mut self, v: Val, bytes: u32) -> Option<Addr> {
        let l = self.loaded(v, bytes)?;
        self.addr(self.f.inst(l).va()).ok()
    }
    /// The same question, without computing the address.
    pub(super) fn loaded(&self, v: Val, bytes: u32) -> Option<Val> {
        if self.s.off & 1 != 0 {
            return None;
        }
        let mut l = v;
        loop {
            if self.s.uses[l.ix()] != 1 {
                return None;
            }
            match self.same(l) {
                // (A zero extension reads more than what is loaded.)
                Some(s) if self.f.op(l) != Op::ZExt || self.f.ty(s).store_bytes() >= bytes => l = s,
                _ => break,
            }
        }
        let i = self.f.inst(l);
        let ok = i.op == Op::Load
            && !i.flags.has(Fl::VOLATILE)
            && i.mem().order == Order::NotAtomic
            && i.ty.store_bytes() >= bytes
            && i.ty != Ty::F80
            && self.s.vmap[l.ix()].is_none()
            && self.moves_here(l);
        ok.then_some(l)
    }

    // ---- loads and stores ----

    /// The instruction that loads a type in a vector register.
    pub(super) fn load_op(&self, ty: Ty, aligned: bool) -> MInst {
        let v = match ty.store_bytes() {
            32 => return MInst::new(O::v(Shape::V2, if aligned { V::Movaps } else { V::Movups }), Size::Q).fl(MFl::Y),
            16 if aligned => V::Movaps,
            16 => V::Movups,
            8 => V::Movsd,
            _ => V::Movss,
        };
        MInst::new(O::v(Shape::V2, v), Size::Q)
    }
    pub(super) fn load(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let d = self.vreg_of(v);
        let bytes = i.ty.store_bytes();
        let a = self.addr(i.va())?;
        if class_of(i.ty).0 {
            if !matches!(bytes, 4 | 8 | 16 | 32) {
                return self.odd_vector_load(d, a, bytes);
            }
            let op = self.load_op(i.ty, 1u32 << i.mem().align.min(6) >= bytes);
            self.emit(op.d(d).mem(a));
            return Ok(());
        }
        self.emit(match bytes {
            1 => MInst::new(O::MOVZX, Size::B),
            2 => MInst::new(O::MOVZX, Size::W),
            4 => MInst::new(O::LD, Size::D),
            _ => MInst::new(O::LD, Size::Q),
        }
        .d(d)
        .mem(a));
        Ok(())
    }

    pub(super) fn store(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let (x, p) = (i.va(), i.vb());
        let ty = self.f.ty(x);
        if ty == Ty::F80 {
            return self.x87_store(v);
        }
        let m = i.mem();
        let bytes = ty.store_bytes();
        let plain = !i.flags.has(Fl::VOLATILE) && m.order <= Order::Release;
        if m.order == Order::SeqCst && !m.single {
            // xchg: a store and a full barrier.
            let a = self.addr(p)?;
            let sz = exact(ty);
            let r = if class_of(ty).0 { self.to_gpr(x)? } else { self.reg(x)? };
            let old = self.gpr(sz);
            self.emit(MInst::new(O::XCHG, sz).d(old).a(r).mem(a));
            return Ok(());
        }
        if class_of(ty).0 {
            if plain && m.order == Order::NotAtomic && matches!(bytes, 4 | 8) {
                // Float bits known: an integer store.
                if let Some(c) = (self.f.op(x) == Op::FConst).then(|| self.f.inst(x).imm()) {
                    let s = if bytes == 4 { c as i32 as i64 } else { c as i64 };
                    if s as i32 as i64 == s {
                        let a = self.addr(p)?;
                        self.emit(MInst::new(O::ST, if bytes == 4 { Size::D } else { Size::Q }).mem(a).i(s as i32));
                        return Ok(());
                    }
                }
            }
            if i.flags.has(Fl::NONTEMPORAL) && bytes >= 16 {
                let (a, r) = (self.addr(p)?, self.reg(x)?);
                let op = MInst::new(O::v(Shape::Store, V::Movntps), Size::Q).a(r).mem(a);
                self.emit(if bytes == 32 { op.fl(MFl::Y) } else { op });
                return Ok(());
            }
            if self.store_lane(x, p)? {
                return Ok(());
            }
            let r = self.reg(x)?;
            let a = self.addr(p)?;
            if !matches!(bytes, 4 | 8 | 16 | 32) {
                return self.odd_vector_store(r, a, bytes);
            }
            let l = self.load_op(ty, 1u32 << m.align.min(6) >= bytes);
            self.emit(MInst { op: O::v(Shape::Store, l.op.vop()), ..l }.a(r).mem(a));
            return Ok(());
        }
        let sz = exact(ty);
        if let Some(c) = self.stored_const(x)
            && c as i32 as i64 == c
        {
            let a = self.addr(p)?;
            self.emit(MInst::new(O::ST, sz).mem(a).i(c as i32));
            return Ok(());
        }
        if self.f.op(x) == Op::Undef || self.f.op(x) == Op::Poison {
            return Ok(());
        }
        if plain && m.order == Order::NotAtomic && self.read_modify_write(v, x, p, sz)? {
            return Ok(());
        }
        // A condition goes straight to memory.
        let o = self.origin(x);
        if ty.bits() <= 8 && self.single_chain(x) && matches!(self.f.op(o), Op::ICmp | Op::FCmp) && self.f.block_of(o) == self.blk {
            // (`x == y` between floats takes two flags, compared with false or true as well.)
            let mut i = self.f.inst(o);
            while i.op == Op::ICmp && matches!(self.f.op(self.wide_origin(i.va())), Op::ICmp | Op::FCmp) {
                i = self.f.inst(self.wide_origin(i.va()));
            }
            if !(i.op == Op::FCmp && matches!(i.fpred(), FPred::Oeq | FPred::Une)) {
                let a = self.addr(p)?;
                match self.flags_of(o)? {
                    Cond::Cc(cc) => self.emit(MInst::new(O::SETCCM, Size::B).mem(a).cc(cc)),
                    Cond::Const(b) => self.emit(MInst::new(O::ST, Size::B).mem(a).i(b as i32)),
                    _ => return Err("x64: comparison that takes two flags in memory".into()),
                }
                return Ok(());
            }
        }
        if self.feat.has(Feat::MOVBE)
            && self.single_chain(x)
            && self.f.op(o) == Op::Intrin
            && Intrinsic::from(self.f.inst(o).sub) == Intrinsic::Bswap
            && self.f.ty(o) == ty
            && self.f.block_of(o) == self.blk
        {
            let r = self.reg(self.f.args(o)[0])?;
            let a = self.addr(p)?;
            self.emit(MInst::new(O::STBE, sz).a(r).mem(a));
            return Ok(());
        }
        let r = self.reg(x)?;
        let a = self.addr(p)?;
        self.emit(MInst::new(O::ST, sz).a(r).mem(a));
        Ok(())
    }
    /// Is `v`, through its other names, used only once?
    pub(super) fn single_chain(&self, mut v: Val) -> bool {
        loop {
            if !self.single(v) {
                return false;
            }
            match self.same(v) {
                Some(s) => v = s,
                None => return self.s.vmap[v.ix()].is_none(),
            }
        }
    }

    /// What this value is, before it was extended.
    fn wide_origin(&self, v: Val) -> Val {
        let mut o = self.origin(v);
        while matches!(self.f.op(o), Op::ZExt | Op::SExt) {
            o = self.origin(self.f.inst(o).va());
        }
        o
    }
    /// `*p = *p op x`
    fn read_modify_write(&mut self, st: Val, x: Val, p: Val, sz: Size) -> Res<bool> {
        if !self.single_chain(x) || self.s.off & 2 != 0 {
            return Ok(false);
        }
        let o = self.origin(x);
        let i = *self.f.inst(o);
        if self.f.block_of(o) != self.blk || i.ty.is_vec() || i.ty.bits() < 8 * sz.bytes() {
            return Ok(false);
        }
        let place = self.base_index(p);
        // The operand that is a load of the same place, of which only the bytes stored matter.
        let is_load = |this: &Self, v: Val| -> bool {
            let mut l = v;
            loop {
                if !this.single(l) {
                    return false;
                }
                match this.same(l) {
                    Some(s) => l = s,
                    None => break,
                }
            }
            let k = this.f.inst(l);
            // Extended on the way: the bytes stored are the same, if what is extended has them all.
            let l = if matches!(k.op, Op::ZExt | Op::SExt) && this.f.ty(k.va()).bits() >= 8 * sz.bytes() && this.single(k.va()) {
                this.origin(k.va())
            } else {
                l
            };
            let k = this.f.inst(l);
            k.op == Op::Load
                && k.ty.store_bytes() == sz.bytes()
                && !k.flags.has(Fl::VOLATILE)
                && k.mem().order == Order::NotAtomic
                && this.s.vmap[l.ix()].is_none()
                && this.single(l)
                && this.base_index(k.va()) == place
                && this.moves_here(l)
        };
        let _ = st;
        let op = match i.op {
            Op::Add => O::ADDM,
            Op::Sub => O::SUBM,
            Op::And => O::ANDM,
            Op::Or => O::ORM,
            Op::Xor => O::XORM,
            Op::Shl => O::SHLM,
            Op::LShr => O::SHRM,
            Op::AShr => O::SARM,
            _ => return Ok(false),
        };
        let (l, y) = if is_load(self, i.va()) {
            (i.va(), i.vb())
        } else if i.op.is_commutative() && is_load(self, i.vb()) {
            (i.vb(), i.va())
        } else {
            // -*p
            if i.op == Op::Sub && self.f.as_iconst(i.va()) == Some(0) && is_load(self, i.vb()) {
                let a = self.addr(p)?;
                self.emit(MInst::new(O::NEGM, sz).mem(a));
                return Ok(true);
            }
            return Ok(false);
        };
        let _ = l;
        let c = self.f.as_sconst(y);
        if matches!(i.op, Op::Shl | Op::LShr | Op::AShr) {
            // Right shifts must have the width of the memory.
            if i.op != Op::Shl && i.ty.bits() != 8 * sz.bytes() {
                return Ok(false);
            }
            let Some(c) = c else { return Ok(false) };
            if c as u64 >= 8 * sz.bytes() as u64 {
                return Ok(false);
            }
            let a = self.addr(p)?;
            self.emit(MInst::new(op, sz).mem(a).i(c as i32));
            return Ok(true);
        }
        if let Some(c) = c {
            let c = sext(trunc(c as u64, 8 * sz.bytes()), 8 * sz.bytes());
            if i.op == Op::Xor && c == -1 {
                let a = self.addr(p)?;
                self.emit(MInst::new(O::NOTM, sz).mem(a));
                return Ok(true);
            }
            // (16-bit immediates are slow to decode.)
            if c as i32 as i64 == c && (sz != Size::W || c as i8 as i64 == c) {
                let a = self.addr(p)?;
                self.emit(MInst::new(op, sz).mem(a).i(c as i32));
                return Ok(true);
            }
        }
        let r = self.reg(y)?;
        let a = self.addr(p)?;
        self.emit(MInst::new(op, sz).a(r).mem(a));
        Ok(true)
    }
    /// A pointer as base, index, scale and offset, to compare two of them.
    fn base_index(&self, p: Val) -> (Val, Val, u16, i64) {
        let (b, off) = self.base_offset(p);
        if b.0 < self.f.insts.len() as u32 {
            let i = self.f.inst(b);
            if i.op == Op::Gep {
                let (b2, o2) = self.base_offset(i.va());
                return (b2, self.origin(i.vb()), i.sub, off + o2 + i.disp() as i64);
            }
        }
        (b, Val::NONE, 0, off)
    }

    /// Offset in the frame of an address that is an alloca, or a constant away from one.
    pub(super) fn in_frame(&self, mut v: Val) -> Option<i32> {
        let mut at = 0i32;
        for _ in 0..8 {
            v = self.origin(v);
            let i = self.f.inst(v);
            match i.op {
                Op::Gep if i.vb().is_none() => at = at.checked_add(i.disp())?,
                Op::Alloca if !i.flags.has(Fl::DYNAMIC) && i.sub <= 4 => return at.checked_add(self.s.alloca[v.ix()]),
                _ => return None,
            }
            v = i.va();
        }
        None
    }
    pub(super) fn gep(&mut self, v: Val) -> Res {
        let mut i = *self.f.inst(v);
        let d = self.vreg_of(v);
        let mut disp = i.disp();
        if i.vb().is_none() {
            // (p + n) + c, in one.
            let b = self.origin(i.va());
            let bi = *self.f.inst(b);
            if bi.op == Op::Gep && bi.vb().is_some() && self.s.vmap[b.ix()].is_none() && self.single(b) && self.f.block_of(b) == self.blk && disp.checked_add(bi.disp()).is_some() {
                disp += bi.disp();
                i = bi;
            }
        }
        if i.vb().is_none() {
            // A place in the frame: made again wherever it is needed, never kept in memory.
            if let Some(at) = self.in_frame(v) {
                let i = MInst::new(O::LEA, Size::Q).d(d).mem(Addr::base(R::FRAME, at));
                self.remat(d, i);
                self.emit(i);
                return Ok(());
            }
            let a = self.reg(i.va())?;
            self.emit(if disp == 0 { MInst::copy(d, a) } else { MInst::new(O::ADD, Size::Q).d(d).a(a).i(disp) });
            return Ok(());
        }
        // p + (0 - n): one operation on the way from n, not two.
        let n = self.origin(i.vb());
        let ni = *self.f.inst(n);
        if i.sub == 1 && ni.op == Op::Sub && ni.ty.bits() == 64 && self.f.as_iconst(ni.va()) == Some(0) && self.s.vmap[n.ix()].is_none() && self.single(n) {
            let (a, x) = (self.reg(i.va())?, self.reg(ni.vb())?);
            let t = if disp == 0 { d } else { self.gpr(Size::Q) };
            self.emit(MInst::new(O::SUB, Size::Q).d(t).a(a).b(x));
            if disp != 0 {
                self.emit(MInst::new(O::ADD, Size::Q).d(d).a(t).i(disp));
            }
            return Ok(());
        }
        let k = i.sub.trailing_zeros() as u8;
        if i.sub.is_power_of_two() && k <= 3 {
            // As an address of its own, base included.
            let mut a = Addr { base: R::NONE, idx: R::NONE, scale: 0, disp };
            let b = self.origin(i.va());
            let bi = *self.f.inst(b);
            if bi.op == Op::Gep && bi.vb().is_none() && self.s.vmap[b.ix()].is_none() && a.disp.checked_add(bi.disp()).is_some() {
                a.disp += bi.disp();
                a.base = self.reg(bi.va())?;
            } else if bi.op == Op::Alloca && !bi.flags.has(Fl::DYNAMIC) && bi.sub <= 4 {
                a.base = R::FRAME;
                a.disp += self.s.alloca[b.ix()];
            } else {
                a.base = self.reg(b)?;
            }
            self.index(&mut a, Some((i.vb(), k)))?;
            if a.idx.is_none() {
                self.emit(MInst::new(O::LEA, Size::Q).d(d).mem(a));
            } else if a.scale == 0 && a.disp == 0 && a.base.is_v() {
                self.emit(MInst::new(O::ADD, Size::Q).d(d).a(a.base).b(a.idx));
            } else {
                self.emit(MInst::new(O::LEA, Size::Q).d(d).mem(a));
            }
            return Ok(());
        }
        // 3, 5 or 9 times a power of two: the address itself takes care of the power.
        let z = i.sub.trailing_zeros();
        if matches!(i.sub >> z, 3 | 5 | 9) && z <= 3 {
            let (r, t) = (self.reg(i.vb())?, self.gpr(Size::Q));
            let m = Addr { base: r, idx: r, scale: ((i.sub >> z) - 1).trailing_zeros() as u8, disp: 0 };
            self.emit(MInst::new(O::LEA, Size::Q).d(t).mem(m));
            let a = self.reg(i.va())?;
            let m = Addr { base: a, idx: t, scale: z as u8, disp };
            self.emit(if z == 0 && disp == 0 { MInst::new(O::ADD, Size::Q).d(d).a(a).b(t) } else { MInst::new(O::LEA, Size::Q).d(d).mem(m) });
            return Ok(());
        }
        let x = self.scaled_index(i.vb(), i.sub as u64)?;
        let a = self.reg(i.va())?;
        if disp == 0 {
            self.emit(MInst::new(O::ADD, Size::Q).d(d).a(a).b(x));
        } else {
            self.emit(MInst::new(O::LEA, Size::Q).d(d).mem(Addr { base: a, idx: x, scale: 0, disp }));
        }
        Ok(())
    }
    fn scaled_index(&mut self, v: Val, scale: u64) -> Res<R> {
        let r = self.reg(v)?;
        let d = self.gpr(Size::Q);
        match scale {
            3 | 5 | 9 => self.emit(MInst::new(O::LEA, Size::Q).d(d).mem(Addr { base: r, idx: r, scale: (scale - 1).trailing_zeros() as u8, disp: 0 })),
            n if n.is_power_of_two() => self.emit(MInst::new(O::SHL, Size::Q).d(d).a(r).i(n.trailing_zeros() as i32)),
            n if n % 8 == 0 && matches!(n / 8, 3 | 5 | 9) || n % 4 == 0 && matches!(n / 4, 3 | 5 | 9) || n % 16 == 0 && matches!(n / 16, 3 | 5 | 9) => {
                let z = n.trailing_zeros();
                let t = self.gpr(Size::Q);
                self.emit(MInst::new(O::LEA, Size::Q).d(t).mem(Addr { base: r, idx: r, scale: ((n >> z) - 1).trailing_zeros() as u8, disp: 0 }));
                self.emit(MInst::new(O::SHL, Size::Q).d(d).a(t).i(z as i32));
            }
            n => self.emit(MInst::new(O::IMULI, Size::Q).d(d).a(r).i(n as i32)),
        }
        Ok(d)
    }

    pub(super) fn alloca(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let d = self.vreg_of(v);
        let align = 1i32 << i.sub;
        if !i.flags.has(Fl::DYNAMIC) {
            // Aligned to more than the stack is: by hand.
            let t = self.gpr(Size::Q);
            self.emit(MInst::new(O::LEA, Size::Q).d(t).mem(Addr::base(R::FRAME, self.s.alloca[v.ix()] + align - 1)));
            self.emit(MInst::new(O::AND, Size::Q).d(d).a(t).i(-align));
            return Ok(());
        }
        let extra = if align > 16 { align } else { 0 };
        let n = self.gpr(Size::Q);
        if let Some(c) = self.f.as_iconst(i.vb()) {
            self.emit(MInst::movi(n, (c + extra as u64).next_multiple_of(16)));
        } else {
            let s = self.reg(i.vb())?;
            let t = self.gpr(Size::Q);
            self.emit(MInst::new(O::ADD, Size::Q).d(t).a(s).i(15 + extra));
            self.emit(MInst::new(O::AND, Size::Q).d(n).a(t).i(-16));
        }
        if extra == 0 {
            self.emit(MInst::new(O::DYNALLOC, Size::Q).d(d).a(n));
        } else {
            let (b, t) = (self.gpr(Size::Q), self.gpr(Size::Q));
            self.emit(MInst::new(O::DYNALLOC, Size::Q).d(b).a(n));
            self.emit(MInst::new(O::ADD, Size::Q).d(t).a(b).i(align - 1));
            self.emit(MInst::new(O::AND, Size::Q).d(d).a(t).i(-align));
        }
        Ok(())
    }

    // ---- thread-local ----

    fn tls_model(&self, s: Sym) -> Tls {
        let y = self.ctx.sym(s);
        // The strongest model that holds, whatever was asked.
        let near = self.is_near(s) && !y.is_decl();
        if self.exe || !self.pic {
            return if near { Tls::LocalExec } else { Tls::InitialExec };
        }
        match y.tls {
            Tls::GeneralDynamic if near => Tls::LocalDynamic,
            t => t,
        }
    }
    /// `fs:` operand, when the offset is known at link time and there is no other register.
    fn tls_mem(&mut self, s: Sym, off: i64, _indexed: bool) -> Res<Option<Addr>> {
        if self.tls_model(s) != Tls::LocalExec || off as i32 as i64 != off || _indexed {
            return Ok(None);
        }
        let n = self.symref(MemKind::TpOff, s.0);
        Ok(Some(Addr { base: R::FS, idx: R::sym(n), scale: 0, disp: off as i32 }))
    }
    pub(super) fn tls_address(&mut self, s: Sym, off: i64) -> Res<R> {
        let tp = |this: &mut Self| {
            let t = this.gpr(Size::Q);
            this.emit(MInst::new(O::LD, Size::Q).d(t).mem(Addr::base(R::FS, 0)));
            t
        };
        let d = match self.tls_model(s) {
            Tls::LocalExec => {
                let t = tp(self);
                let n = self.symref(MemKind::TpOff, s.0);
                let d = self.gpr(Size::Q);
                self.emit(MInst::new(O::LEA, Size::Q).d(d).mem(Addr { base: t, idx: R::sym(n), scale: 0, disp: off as i32 }));
                return Ok(d);
            }
            Tls::InitialExec => {
                let t = tp(self);
                let n = self.symref(MemKind::GotTpOff, s.0);
                let d = self.gpr(Size::Q);
                self.emit(MInst::new(O::ADD, Size::Q).d(d).a(t).mem(Addr::sym(n, 0)));
                d
            }
            // (Local-dynamic pays when several variables share the call: general-dynamic does for one.)
            _ => {
                self.m.calls_any = true;
                let n = self.symref(MemKind::TlsGd, s.0);
                self.emit(MInst { idx: R::sym(n), ..MInst::new(O::TLSGD, Size::Q) });
                let d = self.gpr(Size::Q);
                self.emit(MInst::copy(d, R::phys(0)));
                d
            }
        };
        self.add_offset(d, off)
    }

    // ---- atomics ----

    pub(super) fn cmpxchg(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let ty = self.f.ty(i.vb());
        let sz = exact(ty);
        if ty.bits() > 64 {
            return Err("x64: 128-bit cmpxchg (legal expands it)".into());
        }
        let (old, ok) = (self.field(v, 0), self.field(v, 1));
        let (e, n) = (self.reg(i.vb())?, self.reg(i.vc())?);
        let a = self.addr(i.va())?;
        let zero = self.gpr(Size::D);
        if ok.is_some() {
            self.emit(MInst::movi(zero, 0));
        }
        self.emit(MInst::copy(R::phys(0), e));
        self.emit(MInst::new(O::CMPXCHG, sz).b(n).mem(a));
        if let Some(d) = ok {
            // (rax is still taken: the copy of the old value comes after.)
            let t = old.map(|_| self.gpr(Size::Q));
            if let Some(t) = t {
                self.emit(MInst::copy(t, R::phys(0)));
            }
            self.emit(MInst::new(O::SETCC, Size::B).d(d).a(zero).cc(Cc::E));
            if let (Some(o), Some(t)) = (old, t) {
                self.emit(MInst::copy(o, t));
            }
        } else if let Some(o) = old {
            self.emit(MInst::copy(o, R::phys(0)));
        }
        Ok(())
    }

    pub(super) fn atomic_rmw(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let op = Rmw::from(i.c as u16);
        let sz = exact(i.ty);
        let used = self.s.uses[v.ix()] > 0 && self.s.vmap[v.ix()].is_some();
        let d = self.vreg_of(v);
        let float = class_of(i.ty).0;
        if !float {
            match op {
                Rmw::Xchg => {
                    let (r, a) = (self.reg(i.vb())?, self.addr(i.va())?);
                    self.emit(MInst::new(O::XCHG, sz).d(d).a(r).mem(a));
                    return Ok(());
                }
                Rmw::Add | Rmw::Sub if used => {
                    let a = self.addr(i.va())?;
                    let r = if op == Rmw::Add {
                        self.reg(i.vb())?
                    } else {
                        let (r, t) = (self.reg(i.vb())?, self.gpr(sz));
                        self.emit(MInst::new(O::NEG, wide(i.ty)).d(t).a(r));
                        t
                    };
                    self.emit(MInst::new(O::XADD, sz).d(d).a(r).mem(a));
                    return Ok(());
                }
                Rmw::Add | Rmw::Sub | Rmw::And | Rmw::Or | Rmw::Xor if !used => {
                    let m = match op {
                        Rmw::Add => O::ADDM,
                        Rmw::Sub => O::SUBM,
                        Rmw::And => O::ANDM,
                        Rmw::Or => O::ORM,
                        _ => O::XORM,
                    };
                    let a = self.addr(i.va())?;
                    let x = MInst::new(m, sz).mem(a).fl(MFl::LOCK);
                    let c = self.f.as_sconst(i.vb()).filter(|&c| c as i32 as i64 == c);
                    let x = match c {
                        Some(c) => x.i(c as i32),
                        None => x.a(self.reg(i.vb())?),
                    };
                    self.emit(x);
                    return Ok(());
                }
                _ => {}
            }
        }
        // A loop around cmpxchg: head (first load) -> loop -> tail.
        let y = if float { self.reg(i.vb())? } else if i.ty.bits() < 32 && matches!(op, Rmw::Max | Rmw::Min) { self.sign_extended(i.vb(), Size::D)? } else if i.ty.bits() < 32 { self.zero_extended(i.vb())? } else { self.reg(i.vb())? };
        let a = self.addr(i.va())?;
        let before = std::mem::take(&mut self.s.seq);
        // Tail: takes the old value.
        let old = self.gpr(sz);
        if float {
            self.from_gpr(d, old, i.ty);
        } else {
            self.emit(MInst::copy(d, old));
        }
        let tail = self.cut();
        let freq = self.s.blocks[self.cur as usize].freq;
        let lp = self.new_block(freq * 1.05);
        self.s.blocks[lp as usize].header = false;
        // The loop: old = phi, new = old op y.
        let new = self.gpr(sz);
        self.rmw_op(op, i.ty, new, old, y)?;
        let seen = self.gpr(sz);
        self.emit(MInst::copy(R::phys(0), old));
        self.emit(MInst::new(O::CMPXCHG, sz).b(new).mem(a));
        self.emit(MInst::copy(seen, R::phys(0)));
        self.fill(lp);
        let start = self.m.phis.len() as u32;
        self.m.phis.push(old);
        self.s.blocks[lp as usize].phis = (start, start + 1);
        let again = self.m.args.len() as u32;
        self.m.args.push(seen);
        self.end(lp, Term::If(Cc::E), &[(tail, 0.95, 0), (lp, 0.05, again)]);
        // Before it.
        self.s.seq = before;
        let first = self.gpr(sz);
        self.emit(match sz {
            Size::B | Size::W => MInst::new(O::MOVZX, sz),
            _ => MInst::new(O::LD, sz),
        }
        .d(first)
        .mem(a));
        let enter = self.m.args.len() as u32;
        self.m.args.push(first);
        self.end(self.cur, Term::Jmp, &[(lp, 1.0, enter)]);
        Ok(())
    }
    fn rmw_op(&mut self, op: Rmw, ty: Ty, d: R, old: R, y: R) -> Res {
        let sz = wide(ty);
        let bits = ty.bits();
        let e = |o: O, d: R, a: R, b: R| MInst::new(o, sz).d(d).a(a).b(b);
        match op {
            Rmw::Add => self.emit(e(O::ADD, d, old, y)),
            Rmw::Sub => self.emit(e(O::SUB, d, old, y)),
            Rmw::And => self.emit(e(O::AND, d, old, y)),
            Rmw::Or => self.emit(e(O::OR, d, old, y)),
            Rmw::Xor => self.emit(e(O::XOR, d, old, y)),
            Rmw::Nand => {
                let t = self.gpr(sz);
                self.emit(e(O::AND, t, old, y));
                self.emit(MInst::new(O::NOT, sz).d(d).a(t));
            }
            Rmw::Max | Rmw::Min | Rmw::UMax | Rmw::UMin => {
                let signed = matches!(op, Rmw::Max | Rmw::Min);
                let mut o = old;
                if bits < 32 {
                    o = self.gpr(Size::D);
                    let m = MInst::new(if signed { O::MOVSX } else { O::MOVZX }, exact(ty)).d(o).b(old);
                    self.emit(m.sz2(Size::D));
                }
                self.emit(MInst::new(O::CMP, sz).a(o).b(y));
                let cc = match op {
                    Rmw::Max => Cc::L,
                    Rmw::Min => Cc::G,
                    Rmw::UMax => Cc::B,
                    _ => Cc::A,
                };
                self.emit(e(O::CMOV, d, o, y).cc(cc));
            }
            Rmw::FAdd | Rmw::FSub => {
                let (x, r) = (self.new_reg(ty), self.new_reg(ty));
                self.from_gpr(x, old, ty);
                let v = match (op, ty) {
                    (Rmw::FAdd, Ty::F32) => V::Addss,
                    (Rmw::FAdd, _) => V::Addsd,
                    (_, Ty::F32) => V::Subss,
                    _ => V::Subsd,
                };
                self.v3(v, r, x, y);
                self.emit(MInst::new(O::v(Shape::Store, if ty == Ty::F32 { V::Movd } else { V::MovqG }), Size::Q).d(d).a(r));
            }
            Rmw::Xchg if class_of(ty).0 => {
                self.emit(MInst::new(O::v(Shape::Store, if ty == Ty::F32 { V::Movd } else { V::MovqG }), Size::Q).d(d).a(y));
            }
            Rmw::Xchg => self.emit(MInst::copy(d, y)),
            _ => return Err(format!("x64: atomicrmw {op:?}")),
        }
        Ok(())
    }

    // ---- block copies ----

    /// Splits a length in register-sized pieces that may overlap: (offset, bytes).
    pub(super) fn pieces(&self, n: u32, max: u32) -> Vec<(i32, u32)> {
        let mut out = Vec::new();
        let mut at = 0;
        let mut size = max;
        while at < n {
            while size > n - at {
                size /= 2;
            }
            out.push((at as i32, size));
            at += size;
            // One piece less by overlapping: 7 bytes are 4 + 4, not 4 + 2 + 1.
            let rest = n - at;
            if rest > 0 && rest < size {
                let s = rest.next_power_of_two();
                out.push(((n - s) as i32, s));
                break;
            }
        }
        out
    }
    pub(super) fn vec_bytes(&self) -> u32 {
        if self.f.attrs.has(FnAttr::STRICTFP) { 8 } else if self.feat.has(Feat::AVX) { 32 } else { 16 }
    }
    pub(super) fn chunk_load(&mut self, a: Addr, bytes: u32) -> R {
        let ty = match bytes {
            32 => Ty::vec(4, Ty::F64).unwrap(),
            16 => Ty::vec(2, Ty::F64).unwrap(),
            n => Ty::int(8 * n),
        };
        let r = self.new_reg(ty);
        let i = match bytes {
            16 | 32 => self.load_op(ty, false),
            1 => MInst::new(O::MOVZX, Size::B),
            2 => MInst::new(O::MOVZX, Size::W),
            4 => MInst::new(O::LD, Size::D),
            _ => MInst::new(O::LD, Size::Q),
        };
        self.emit(i.d(r).mem(a));
        r
    }
    /// The same, but 16 bytes that were written as two halves (see `just_written`) come as two halves: no more operations than two loads and two stores, and one store
    /// that any later load can be served from.
    pub(super) fn chunk_load_as(&mut self, a: Addr, bytes: u32, halves: bool) -> R {
        if !halves || bytes != 16 {
            return self.chunk_load(a, bytes);
        }
        let (low, r) = (self.xmm(), self.xmm());
        self.emit(self.load_op(Ty::F64, false).d(low).mem(a));
        self.v3(V::Movhps, r, low, a.offset(8));
        r
    }
    pub(super) fn chunk_store(&mut self, a: Addr, r: R, bytes: u32) {
        self.emit(match bytes {
            32 => MInst::new(O::v(Shape::Store, V::Movups), Size::Q).fl(MFl::Y),
            16 => MInst::new(O::v(Shape::Store, V::Movups), Size::Q),
            n => MInst::new(O::ST, Size::from_bytes(n).unwrap()),
        }
        .a(r)
        .mem(a));
    }

    /// The pieces of a small copy whose source was written just before in pieces of 8 bytes: 16 bytes at a time, loaded as two halves, each inside one field, and
    /// stored whole: the next copy, that only sees this one, will read it whole. The payload of a Rust enum starts after its tag: a head up to the next field.
    pub(super) fn halves(&self, n: u32, at: u32) -> Vec<(i32, u32)> {
        let head = (at.wrapping_neg() % 8).min(n);
        let mut out = if head == 0 { Vec::new() } else { self.pieces(head, 4) };
        out.extend(self.pieces(n - head, 16).into_iter().map(|(o, b)| (o + head as i32, b)));
        out
    }
    /// Were the bytes at `from`, that `v` copies, written just before in pieces of 8 bytes? By a call that received the address (a result), or by stores. A load that
    /// needs two stores still on their way waits for both to reach the cache, some 15 cycles; one inside a single store does not. Returns where `from` is in its field.
    pub(super) fn just_written(&self, v: Val, from: Val, bytes: u64) -> Option<u32> {
        if !(16..=SMALL_COPY).contains(&bytes) || self.f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE) {
            return None;
        }
        let root = |mut p: Val| {
            while self.f.op(p) == Op::Gep && self.f.inst(p).vb().is_none() {
                p = self.f.inst(p).va();
            }
            p
        };
        let (mut at, mut p) = (0i32, from);
        while self.f.op(p) == Op::Gep && self.f.inst(p).vb().is_none() {
            at = at.wrapping_add(self.f.inst(p).disp());
            p = self.f.inst(p).va();
        }
        let (at, from) = (Some(at as u32 % 8), p);
        let (mut b, mut x) = (self.f.block_of(v), self.f.prev(v));
        for _ in 0..40 {
            if x.is_none() {
                let &[p] = self.s.cfg.preds(b) else { return None };
                (b, x) = (p, self.f.term(p));
            }
            let i = self.f.inst(x);
            match i.op {
                Op::Call | Op::Invoke => {
                    let (mut given, callee) = (false, self.f.callee(x));
                    self.f.each_operand(x, |o| given |= o != callee && root(o) == from);
                    if given {
                        // (Aligned to 8, it is made of fields of 8 bytes. With less or more, eight at a time would not be how they were written.)
                        return if self.f.op(from) == Op::Alloca && 1 << self.f.inst(from).sub == 8 { at } else { None };
                    }
                }
                Op::Store if root(i.vb()) == from => return if self.f.ty(i.va()).store_bytes() == 8 { at } else { None },
                Op::MemSet | Op::MemMove | Op::MemCpy if root(i.va()) == from => return None,
                _ => {}
            }
            x = self.f.prev(x);
        }
        None
    }
    /// The pieces of a small copy whose source got a field of 1, 2 or 4 bytes just before (a counter in a block of data): the 16 bytes around it by fields, the
    /// rest as usual. Read whole, they would wait for that store to leave.
    fn around_fields(&self, v: Val, from: Val, bytes: u64, max: u32) -> Option<Vec<(i32, u32)>> {
        if !(16..=SMALL_COPY).contains(&bytes) || bytes % 16 != 0 || max != 16 || self.f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE) {
            return None;
        }
        let place = |mut p: Val| {
            let mut at = 0i64;
            while self.f.op(p) == Op::Gep && self.f.inst(p).vb().is_none() {
                at += self.f.inst(p).disp() as i64;
                p = self.f.inst(p).va();
            }
            // (Each place of a global has its own address.)
            let i = self.f.inst(p);
            if i.op == Op::SymAddr { (Err(i.a), at + i.sym_off()) } else { (Ok(p), at) }
        };
        let (root, base) = place(from);
        let mut fields: Vec<(u32, u32)> = Vec::new();
        let (mut b, mut x) = (self.f.block_of(v), self.f.prev(v));
        for _ in 0..40 {
            while x.is_none() {
                // Coming around the loop, which is the way it mostly comes.
                let l = self.loops.of[b.ix()];
                let preds = self.s.cfg.preds(b);
                let mut back = preds.iter().filter(|p| preds.len() == 1 || l != NONE && self.loops.loops[l as usize].header == b && self.within(**p, l));
                let (Some(&p), None) = (back.next(), back.next()) else { break };
                (b, x) = (p, self.f.term(p));
            }
            if x.is_none() || x == v {
                break;
            }
            let i = self.f.inst(x);
            match i.op {
                Op::Call | Op::Invoke | Op::MemSet | Op::MemMove | Op::MemCpy => break,
                Op::Store => {
                    let (r, at) = place(i.vb());
                    let (at, n) = (at - base, self.f.ty(i.va()).store_bytes());
                    if r == root && at >= 0 && (at as u64) < bytes {
                        if !matches!(n, 1 | 2 | 4) || at % n as i64 != 0 {
                            break;
                        }
                        fields.push((at as u32, n));
                    }
                }
                _ => {}
            }
            x = self.f.prev(x);
        }
        if fields.is_empty() || fields.len() > 2 {
            return None;
        }
        let mut out = Vec::new();
        for c in (0..bytes as u32).step_by(16) {
            let mut at = c;
            while at < c + 16 {
                // The largest piece from here that cuts no field in two and takes none with something else.
                let clash = |n: u32| fields.iter().any(|&(f, k)| f < at + n && at < f + k && (f, k) != (at, n));
                let n = [16, 8, 4, 2, 1].into_iter().find(|&n| at % n == 0 && at + n <= c + 16 && !clash(n)).unwrap_or(1);
                out.push((at as i32, n));
                at += n;
            }
        }
        (out.len() <= bytes as usize / 16 + 3).then_some(out)
    }
    pub(super) fn memcpy(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let (to, from, len) = (i.va(), i.vb(), i.vc());
        let inline = i.flags.has(Fl::INLINE);
        if let Some(n) = self.f.as_iconst(len) {
            if n == 0 {
                return Ok(());
            }
            let max = self.vec_bytes();
            let small = self.f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE);
            let limit = max as u64 * if small { 2 } else { 8 };
            if n <= limit {
                let at = if i.op == Op::MemCpy { self.just_written(v, from, n) } else { None };
                let fields = if at.is_none() && i.op == Op::MemCpy { self.around_fields(v, from, n, max) } else { None };
                let p = match (at, fields) {
                    (Some(at), _) => self.halves(n as u32, at),
                    (_, Some(p)) => p,
                    _ => self.pieces(n as u32, max),
                };
                let (s, d) = (self.addr(from)?, self.addr(to)?);
                // Few registers at a time, unless the areas may overlap: then everything is read first.
                let batch = if i.op == Op::MemMove { p.len() } else { 2 };
                for c in p.chunks(batch) {
                    let regs: Vec<R> = c.iter().map(|&(o, b)| self.chunk_load_as(s.offset(o), b, at.is_some())).collect();
                    for (&(o, b), r) in c.iter().zip(regs) {
                        self.chunk_store(d.offset(o), r, b);
                    }
                }
                return Ok(());
            }
            if inline && i.op == Op::MemCpy {
                self.rep(O::REPMOVS, to, Some(from), len, R::NONE)?;
                return Ok(());
            }
        }
        if inline {
            if i.op == Op::MemCpy {
                return self.rep(O::REPMOVS, to, Some(from), len, R::NONE);
            }
            return Err("x64: inline memmove of variable size".into());
        }
        let name: &[u8] = if i.op == Op::MemCpy { b"memcpy" } else { b"memmove" };
        let args = [self.reg(to)?, self.reg(from)?, self.reg(len)?];
        // Ours, when legal has added it: it changes rax and vector registers only. (A constant size that comes here is a long one.)
        if self.f.as_iconst(len).is_none() && self.ctx.runtime.last().is_some_and(|r| r.0.0 != u32::MAX && self.ctx.name(r.0) == b"__zeus_copy")
            && !self.f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE)
        {
            self.runtime(b"__zeus_copy", &args, None);
            self.m.calls.last_mut().unwrap().clobbers = 1 | XMMS;
            return Ok(());
        }
        self.runtime(name, &args, None);
        Ok(())
    }
    fn rep(&mut self, op: O, to: Val, from: Option<Val>, len: Val, byte: R) -> Res {
        let mut pairs = vec![(R::phys(7), self.reg(to)?)];
        if let Some(f) = from {
            pairs.push((R::phys(6), self.reg(f)?));
        } else {
            pairs.push((R::phys(0), byte));
        }
        pairs.push((R::phys(1), self.reg(len)?));
        self.pcopy(&pairs);
        self.emit(MInst::new(op, Size::B));
        Ok(())
    }
    pub(super) fn pcopy(&mut self, pairs: &[(R, R)]) {
        if pairs.is_empty() {
            return;
        }
        let at = self.m.extra.len() as i32;
        self.m.extra.extend(pairs.iter().flat_map(|p| [p.0.0, p.1.0]));
        let mut i = MInst::new(O::PCOPY, Size::Q);
        (i.disp, i.imm) = (at, pairs.len() as i32);
        self.emit(i);
    }

    pub(super) fn memset(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let (to, byte, len) = (i.va(), i.vb(), i.vc());
        let konst = self.f.as_iconst(byte).map(|b| b as u8);
        if let Some(n) = self.f.as_iconst(len) {
            if n == 0 {
                return Ok(());
            }
            let max = self.vec_bytes();
            let small = self.f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE);
            // Twice as many stores as for a copy, which also has to load.
            let limit = max as u64 * if small { 2 } else { 16 };
            if n <= limit {
                let d = self.addr(to)?;
                if let (Some(b), true) = (konst, n < 16 || max < 16) {
                    // Immediates.
                    let word = u64::from_ne_bytes([b; 8]);
                    let mut wide = R::NONE;
                    for (o, s) in self.pieces(n as u32, 8) {
                        let sz = Size::from_bytes(s).unwrap();
                        if sz == Size::Q && word as i32 as i64 as u64 != word {
                            if wide.is_none() {
                                wide = self.gpr(Size::Q);
                                self.emit(MInst::movi(wide, word));
                            }
                            self.emit(MInst::new(O::ST, sz).a(wide).mem(d.offset(o)));
                        } else {
                            self.emit(MInst::new(O::ST, sz).mem(d.offset(o)).i(sext(word, 8 * s) as i32));
                        }
                    }
                    return Ok(());
                }
                // The byte everywhere in a register.
                let splat64 = |this: &mut Self| -> Res<R> {
                    if let Some(b) = konst {
                        let r = this.gpr(Size::Q);
                        this.emit(MInst::movi(r, u64::from_ne_bytes([b; 8])));
                        return Ok(r);
                    }
                    let z = this.zero_extended(byte)?;
                    let (k, r) = (this.gpr(Size::Q), this.gpr(Size::Q));
                    this.emit(MInst::movi(k, 0x0101_0101_0101_0101));
                    this.emit(MInst::new(O::IMUL, Size::Q).d(r).a(z).b(k));
                    Ok(r)
                };
                if n < 16 || max < 16 {
                    let r = splat64(self)?;
                    for (o, s) in self.pieces(n as u32, 8) {
                        self.chunk_store(d.offset(o), r, s);
                    }
                    return Ok(());
                }
                let p = self.pieces(n as u32, max);
                let biggest = p.iter().map(|p| p.1).max().unwrap();
                let ty = Ty::vec(biggest / 8, Ty::I64).unwrap();
                let x = match konst {
                    Some(0) => self.vzero(ty),
                    Some(b) => {
                        let a = self.pool(&vec![b; biggest as usize]);
                        self.load_xmm(ty, a)
                    }
                    None => {
                        let r = splat64(self)?;
                        let (t, x) = (self.xmm(), self.xmm());
                        self.v2(V::MovqG, t, r);
                        self.v3(V::Punpcklqdq, x, t, t);
                        if biggest == 32 {
                            let y = self.new_reg(ty);
                            self.emit(MInst::new(O::v(Shape::V3I, V::Vinsertf128), Size::Q).d(y).a(x).b(x).fl(MFl::IMM | MFl::Y));
                            self.s.seq.last_mut().unwrap().imm = 1;
                            y
                        } else {
                            x
                        }
                    }
                };
                for (o, s) in p {
                    if s >= 16 {
                        self.chunk_store(d.offset(o), x, s);
                    } else if konst.is_some() {
                        // The low bytes of the vector.
                        match s {
                            8 => self.emit(MInst::new(O::v(Shape::Store, V::Movsd), Size::Q).a(x).mem(d.offset(o))),
                            4 => self.emit(MInst::new(O::v(Shape::Store, V::Movss), Size::Q).a(x).mem(d.offset(o))),
                            _ => {
                                let b = konst.unwrap();
                                self.emit(MInst::new(O::ST, Size::from_bytes(s).unwrap()).mem(d.offset(o)).i(sext(u64::from_ne_bytes([b; 8]), 8 * s) as i32));
                            }
                        }
                    } else {
                        // Overlapping with what is before (there are at least 16 bytes).
                        self.chunk_store(d.offset(n as i32 - 16), x, 16);
                    }
                }
                return Ok(());
            }
        }
        if i.flags.has(Fl::INLINE) {
            let b = self.reg(byte)?;
            return self.rep(O::REPSTOS, to, None, len, b);
        }
        let b = self.zero_extended(byte)?;
        let args = [self.reg(to)?, b, self.reg(len)?];
        self.runtime(b"memset", &args, None);
        Ok(())
    }
}
