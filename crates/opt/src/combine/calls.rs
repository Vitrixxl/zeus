//! Calls: identical ones, and those to the C library that are something simpler.
use super::*;
use crate::{alias, libc::Lib};

impl Cx<'_> {
    pub(super) fn visit_call(&mut self, v: Val) {
        let i = *self.f.inst(v);
        if let Some(l) = self.s.libs.of_call(self.ctx, self.f, v)
            && i.op == Op::Call
            && !i.flags.has(Fl::MUSTTAIL)
            && let Some(r) = self.library(v, l)
        {
            match r {
                Some(x) if self.uses(v) > 0 => self.replace(v, x),
                _ if matches!(self.f.op(v), Op::Call) => {
                    self.s.changes += 1;
                    self.erase(v);
                }
                // Rewritten in place.
                _ => {}
            }
            return;
        }
        // Integers known to be returned.
        self.set_bits(v);
        let at = alias::call_attrs(self.ctx, self.f, v);
        let quiet = FnAttr::NOUNWIND | FnAttr::WILLRETURN;
        if i.op != Op::Call || !at.has(quiet) || !at.any(FnAttr::READNONE | FnAttr::READONLY) || i.ty.is_void() {
            return;
        }
        // It could write when this walk started, through a pointer that turned out to be this function: what comes after goes back through it to what was
        // written before.
        if self.s.mem.before[v.ix()] != Version::UNSET {
            return;
        }
        // The same call, in the same memory.
        let ver = if at.has(FnAttr::READNONE) { Version::ENTRY } else { self.s.mem.resolve(self.version) };
        let h = mix(self.hash(v), ver.0 as u64);
        let slot = h >> (64 - self.s.heads.len().trailing_zeros());
        let mut n = self.s.heads[slot as usize];
        let mut limit = 16;
        while n != NONE && limit > 0 {
            let w = Val(n);
            if self.s.tag[w.ix()] == h as u32
                && w != v
                && self.f.op(w) == Op::Call
                && self.same(v, w)
                && self.s.mem.before[w.ix()] == ver
                && self.s.dom.dominates(self.f.block_of(w), self.block)
            {
                return self.replace(v, w);
            }
            n = self.s.chain[w.ix()];
            limit -= 1;
        }
        self.s.mem.before[v.ix()] = ver;
        self.remember_as(v, h);
    }

    /// The bytes from `p` on, when they are constant.
    fn const_tail(&self, p: Val) -> Option<&'_ [u8]> {
        let i = self.f.inst(p);
        if i.op != Op::SymAddr || i.sym_off() < 0 {
            return None;
        }
        let s = Sym(i.a);
        let (size, init) = fold::constant_data(self.ctx, s)?;
        let off = i.sym_off() as u64;
        if off > size {
            return None;
        }
        match init {
            Init::Bytes { off: at, .. } if self.ctx.init_relocs(s).is_empty() => {
                Some(&self.ctx.data[at + off as usize..at + size as usize])
            }
            Init::Zero if size > off => Some(&[0]),
            _ => None,
        }
    }
    /// A constant string, without its final zero.
    fn const_str(&self, p: Val) -> Option<Vec<u8>> {
        let b = self.const_tail(p)?;
        let n = b.iter().position(|&c| c == 0)?;
        Some(b[..n].to_vec())
    }

    fn load_here(&mut self, ty: Ty, p: Val, off: i64) -> Val {
        self.load_before(self.at, ty, p, off, self.version)
    }
    /// A new load of memory as of `ver`, right before `at`.
    fn load_before(&mut self, at: Val, ty: Ty, p: Val, off: i64, ver: Version) -> Val {
        if let Some(q) = fold::offset(self.f, p, off)
            && let Some(c) = fold::load(self.ctx, self.f, ty, q)
        {
            return c;
        }
        let mut q = p;
        if off != 0 {
            q = self.f.insert_before(at, Inst::offset(p, off as i32));
            self.grow();
            self.count_operands(q);
            self.s.done[q.ix()] = true;
            self.s.alias.add(self.ctx, self.f, q, at);
        }
        let x = self.f.insert_before(at, Inst::load(ty, q, Mem::plain(0)));
        self.grow();
        self.count_operands(x);
        self.s.done[x.ix()] = true;
        self.s.alias.add(self.ctx, self.f, x, at);
        self.s.mem.before[x.ix()] = ver;
        x
    }

    /// A call to another library function, when the module has it.
    fn call_lib(&mut self, l: Lib, args: &[Val]) -> Option<Val> {
        let s = self.s.libs.sym(l)?;
        let SymKind::Func { sig, .. } = self.ctx.sym(s).kind else { return None };
        let ret = self.ctx.get_sig(sig).ret;
        let callee = self.f.sym_addr(s, 0);
        let mut words = vec![callee];
        words.extend_from_slice(args);
        let a = self.f.add_extra_vals(&words);
        let v = self.f.insert_before(self.at, Inst::new(Op::Call, ret, a, args.len() as u32, sig.0));
        self.grow();
        self.count_operands(v);
        self.s.done[v.ix()] = true;
        self.s.alias.add(self.ctx, self.f, v, self.at);
        // It takes the place of the one being replaced in the chain of versions.
        self.insert_def(v);
        Some(v)
    }
    /// `v`, new and right before the instruction being visited, writes memory.
    fn insert_def(&mut self, v: Val) {
        let at = self.at;
        if !crate::memory::writes(self.ctx, self.f, v) {
            return;
        }
        debug_assert!(self.s.mem.before[at.ix()] != Version::UNSET);
        self.s.mem.before[v.ix()] = self.s.mem.before[at.ix()];
        self.s.mem.before[at.ix()] = Version(v.0);
        self.version = Version(v.0);
    }
    /// The call being visited becomes a copy or a fill. The value it returned was `dst`.
    fn become_bulk(&mut self, v: Val, op: Op, dst: Val, src: Val, n: Val) {
        let m = self.uses(v);
        if m > 0 {
            // The uses take the destination; the instruction stays.
            self.use_more(dst, m);
            self.s.uses[v.ix()] = 0;
            let new = self.f.detached(Inst::NOP);
            self.grow();
            // Swap: the old number is forwarded, the new one is the instruction.
            self.f.place_before(v, new);
            *self.f.inst_mut(new) = Inst::new(op, Ty::VOID, dst.0, src.0, n.0);
            self.count_operands(new);
            self.s.done[new.ix()] = true;
            self.insert_def(new);
            self.s.fwd.set(v, dst);
            self.s.alias.renamed(self.f, v, dst);
            let ty = self.f.ty(v);
            self.erase(v);
            self.f.inst_mut(v).ty = ty;
            self.s.changes += 1;
            return;
        }
        self.install(v, Inst::new(op, Ty::VOID, dst.0, src.0, n.0));
        self.visit_bulk(v);
    }

    /// `None`: nothing to do. `Some(None)`: the call can go, nothing uses it, or it was rewritten. `Some(Some(x))`: it is `x`.
    fn library(&mut self, v: Val, l: Lib) -> Option<Option<Val>> {
        use Lib::*;
        let i = *self.f.inst(v);
        let ty = i.ty;
        let args: [Val; 4] = std::array::from_fn(|k| self.f.args(v).get(k).copied().unwrap_or(Val::NONE));
        let [a, b, c, _] = args;
        let unused = self.uses(v) == 0;
        let num = |cx: &Self, v: Val| if v.is_some() { cx.f.as_iconst(v) } else { None };
        let konst = |cx: &mut Self, k: i64| Some(Some(cx.f.iconst(ty, k as u64)));
        let make = !self.f.attrs.has(FnAttr::NOBUILTIN);
        match l {
            Strlen => {
                if let Some(s) = self.const_str(a) {
                    return konst(self, s.len() as i64);
                }
                None
            }
            Strnlen => {
                let n = num(self, b)?;
                if n == 0 {
                    return konst(self, 0);
                }
                let s = self.const_str(a)?;
                konst(self, (s.len() as u64).min(n) as i64)
            }
            Strcmp | Strncmp => {
                if a == b {
                    return konst(self, 0);
                }
                let limit = if l == Strncmp { num(self, c)? } else { u64::MAX };
                if limit == 0 {
                    return konst(self, 0);
                }
                let (s, t) = (self.const_str(a), self.const_str(b));
                if let (Some(s), Some(t)) = (&s, &t) {
                    let cut = |s: &[u8]| s[..s.len().min(limit as usize)].to_vec();
                    return konst(self, cut(s).cmp(&cut(t)) as i64);
                }
                // Against an empty string, or one character only.
                if t.as_ref().is_some_and(|t| t.is_empty()) {
                    let x = self.load_here(Ty::I8, a, 0);
                    return Some(Some(self.un(Op::ZExt, ty, x)));
                }
                if s.as_ref().is_some_and(|s| s.is_empty()) {
                    let x = self.load_here(Ty::I8, b, 0);
                    let x = self.un(Op::ZExt, ty, x);
                    let z = self.f.zero(ty);
                    return Some(Some(self.bin(Op::Sub, z, x)));
                }
                if limit == 1 {
                    return Some(Some(self.byte_difference(a, b, ty)));
                }
                None
            }
            Memcmp | Bcmp => {
                if a == b {
                    return konst(self, 0);
                }
                let n = num(self, c)?;
                if n == 0 {
                    return konst(self, 0);
                }
                if let (Some(s), Some(t)) = (self.const_tail(a), self.const_tail(b))
                    && s.len() as u64 >= n
                    && t.len() as u64 >= n
                {
                    let r = s[..n as usize].cmp(&t[..n as usize]) as i64;
                    return konst(self, r);
                }
                if n == 1 {
                    return Some(Some(self.byte_difference(a, b, ty)));
                }
                if l == Memcmp && matches!(n, 2 | 4 | 8) && !self.zero_tested(v) {
                    // The first byte that differs decides: compare as big-endian numbers.
                    let t = Ty::int(8 * n as u32);
                    let (x, y) = (self.load_here(t, a, 0), self.load_here(t, b, 0));
                    let (x, y) = (self.call(Intrinsic::Bswap, t, &[x]), self.call(Intrinsic::Bswap, t, &[y]));
                    return Some(Some(self.call(Intrinsic::UCmp, ty, &[x, y])));
                }
                None
            }
            Memchr => {
                let n = num(self, c)?;
                if n == 0 {
                    return Some(Some(self.f.iconst(Ty::PTR, 0)));
                }
                let k = num(self, b)? as u8;
                let s = self.const_tail(a)?;
                if (s.len() as u64) < n {
                    return None;
                }
                let at = s[..n as usize].iter().position(|&x| x == k);
                Some(Some(match at {
                    Some(p) => fold::offset(self.f, a, p as i64)?,
                    None => self.f.iconst(Ty::PTR, 0),
                }))
            }
            Strchr | Strrchr => {
                let k = num(self, b)? as u8;
                if let Some(s) = self.const_str(a) {
                    let at = if k == 0 {
                        Some(s.len())
                    } else if l == Strchr {
                        s.iter().position(|&x| x == k)
                    } else {
                        s.iter().rposition(|&x| x == k)
                    };
                    return Some(Some(match at {
                        Some(p) => fold::offset(self.f, a, p as i64)?,
                        None => self.f.iconst(Ty::PTR, 0),
                    }));
                }
                if k == 0 && make {
                    let n = self.call_lib(Strlen, &[a])?;
                    return Some(Some(self.emit(Inst::gep(a, n, 1, 0))));
                }
                None
            }
            Strstr => {
                let t = self.const_str(b)?;
                if t.is_empty() || a == b {
                    return Some(Some(a));
                }
                let s = self.const_str(a)?;
                let at = s.windows(t.len()).position(|w| w == t);
                Some(Some(match at {
                    Some(p) => fold::offset(self.f, a, p as i64)?,
                    None => self.f.iconst(Ty::PTR, 0),
                }))
            }
            Strcpy | Stpcpy if make => {
                if a == b && l == Strcpy {
                    return Some(Some(a));
                }
                let n = self.const_str(b)?.len() as u64;
                let k = self.f.iconst(Ty::I64, n + 1);
                if l == Strcpy {
                    self.become_bulk(v, Op::MemCpy, a, b, k);
                    return Some(None);
                }
                let end = self.emit(Inst::offset(a, n as i32));
                self.new_bulk(Op::MemCpy, a, b, k);
                Some(Some(end))
            }
            Strcat if make => {
                let n = self.const_str(b)?.len() as u64;
                if n == 0 {
                    return Some(Some(a));
                }
                let end = self.call_lib(Strlen, &[a])?;
                let end = self.emit(Inst::gep(a, end, 1, 0));
                let k = self.f.iconst(Ty::I64, n + 1);
                self.new_bulk(Op::MemCpy, end, b, k);
                Some(Some(a))
            }
            Memcpy | Memmove | Memset if make => {
                let op = match l {
                    Memcpy => Op::MemCpy,
                    Memmove => Op::MemMove,
                    _ => Op::MemSet,
                };
                let x = if l == Memset { self.un(Op::Trunc, Ty::I8, b) } else { b };
                self.become_bulk(v, op, a, x, c);
                Some(None)
            }
            MemcpyChk | MemmoveChk | MemsetChk if make => {
                // The size of the destination is unknown, or large enough.
                let room = num(self, args[3])?;
                if room != u64::MAX && num(self, c).is_none_or(|n| n > room) {
                    return None;
                }
                let op = match l {
                    MemcpyChk => Op::MemCpy,
                    MemmoveChk => Op::MemMove,
                    _ => Op::MemSet,
                };
                let x = if l == MemsetChk { self.un(Op::Trunc, Ty::I8, b) } else { b };
                self.become_bulk(v, op, a, x, c);
                Some(None)
            }
            Mempcpy if make => {
                let end = self.emit(Inst::gep(a, c, 1, 0));
                self.new_bulk(Op::MemCpy, a, b, c);
                Some(Some(end))
            }
            Bzero if make => {
                let z = self.f.iconst(Ty::I8, 0);
                self.become_bulk(v, Op::MemSet, a, z, b);
                Some(None)
            }
            Free | Delete | DeleteSized | DeleteArray | DeleteArraySized => (num(self, a) == Some(0)).then_some(None),
            Realloc if num(self, a) == Some(0) => self.call_lib(Malloc, &[b]).map(Some),
            // Every malloc aligns its blocks to 8 at least, and to 16 when they are that long. Rust's allocator calls the one or the other, depending on the
            // size: they are the same then.
            PosixMemalign if make && (num(self, b) == Some(8) || num(self, b) == Some(16) && self.bits(c).lo >= 16) => {
                let p = self.call_lib(Malloc, &[c])?;
                let null = self.f.iconst(Ty::PTR, 0);
                // ENOMEM. (No allocator gives an address of zero to a block of no bytes.)
                let failed = self.emit(Inst::icmp(IPred::Eq, p, null));
                let (twelve, none) = (self.f.iconst(ty, 12), self.f.iconst(ty, 0));
                let r = self.emit(Inst::select(ty, failed, twelve, none));
                let s = self.f.insert_before(self.at, Inst::store(p, a, Mem::plain(3)));
                self.grow();
                self.count_operands(s);
                self.s.done[s.ix()] = true;
                self.insert_def(s);
                Some(Some(r))
            }
            Printf => {
                if !unused {
                    return None;
                }
                let s = self.const_str(a)?;
                let n = self.f.args(v).len();
                if s.is_empty() {
                    return Some(None);
                }
                if n == 1 && s.len() == 1 && s[0] != b'%' {
                    let k = self.f.iconst(Ty::I32, s[0] as u64);
                    return self.call_lib(Putchar, &[k]).map(|_| None);
                }
                if n == 2 && s == b"%s\n" && self.f.ty(b).is_ptr() {
                    return self.call_lib(Puts, &[b]).map(|_| None);
                }
                if n == 2 && s == b"%c" && self.f.ty(b) == Ty::I32 {
                    return self.call_lib(Putchar, &[b]).map(|_| None);
                }
                None
            }
            Fprintf if unused => {
                let s = self.const_str(b)?;
                let n = self.f.args(v).len();
                if s.is_empty() {
                    return Some(None);
                }
                if n == 2 && !s.contains(&b'%') {
                    let (len, one) = (self.f.iconst(Ty::I64, s.len() as u64), self.f.iconst(Ty::I64, 1));
                    return self.call_lib(Fwrite, &[b, len, one, a]).map(|_| None);
                }
                if n == 3 && s == b"%s" && self.f.ty(c).is_ptr() {
                    return self.call_lib(Fputs, &[c, a]).map(|_| None);
                }
                if n == 3 && s == b"%c" && self.f.ty(c) == Ty::I32 {
                    return self.call_lib(Fputc, &[c, a]).map(|_| None);
                }
                None
            }
            Fputs if unused => {
                let s = self.const_str(a)?;
                if s.is_empty() {
                    return Some(None);
                }
                let (len, one) = (self.f.iconst(Ty::I64, s.len() as u64), self.f.iconst(Ty::I64, 1));
                self.call_lib(Fwrite, &[a, len, one, b]).map(|_| None)
            }
            Sprintf if make => {
                let s = self.const_str(b)?;
                let n = self.f.args(v).len();
                if n == 2 && !s.contains(&b'%') {
                    let k = self.f.iconst(Ty::I64, s.len() as u64 + 1);
                    self.new_bulk(Op::MemCpy, a, b, k);
                    return Some(Some(self.f.iconst(ty, s.len() as u64)));
                }
                if n == 3 && s == b"%s" && unused {
                    return self.call_lib(Strcpy, &[a, c]).map(|_| None);
                }
                None
            }
            Atoi | Atol => {
                let s = self.const_str(a)?;
                let t = std::str::from_utf8(&s).ok()?;
                let t = t.trim_start_matches([' ', '\t', '\n', '\r', '\x0b', '\x0c']);
                let (neg, t) = match t.strip_prefix('-') {
                    Some(t) => (true, t),
                    None => (false, t.strip_prefix('+').unwrap_or(t)),
                };
                let t = &t[..t.bytes().position(|c| !c.is_ascii_digit()).unwrap_or(t.len())];
                let k: i64 = if t.is_empty() { 0 } else { t.parse().ok()? };
                let k = if neg { -k } else { k };
                if l == Atoi && k != k as i32 as i64 {
                    return None;
                }
                konst(self, k)
            }
            Abs | Labs | Llabs => {
                let yes = self.f.iconst(Ty::I1, 1);
                Some(Some(self.call(Intrinsic::Abs, ty, &[a, yes])))
            }
            Ffs | Ffsl | Ffsll => {
                let t = self.f.ty(a);
                let yes = self.f.iconst(Ty::I1, 1);
                let x = self.call(Intrinsic::Cttz, t, &[a, yes]);
                let one = self.int(t, 1);
                let x = self.bin(Op::Add, x, one);
                let x = if t == ty { x } else { self.un(Op::Trunc, ty, x) };
                let z = self.f.zero(t);
                let c = self.emit_cmp(IPred::Eq, a, z);
                let z = self.f.zero(ty);
                Some(Some(self.emit(Inst::select(ty, c, z, x))))
            }
            Isdigit => {
                let k = self.int(ty, (-48i128) as u128);
                let x = self.bin(Op::Add, a, k);
                let k = self.int(ty, 10);
                let c = self.emit_cmp(IPred::Ult, x, k);
                Some(Some(self.un(Op::ZExt, ty, c)))
            }
            Isascii => {
                let k = self.int(ty, 128);
                let c = self.emit_cmp(IPred::Ult, a, k);
                Some(Some(self.un(Op::ZExt, ty, c)))
            }
            Toascii => {
                let k = self.int(ty, 127);
                Some(Some(self.bin(Op::And, a, k)))
            }
            _ if ty == Ty::F64 || ty == Ty::F32 => self.math(v, l, a, b, ty),
            _ => None,
        }
    }

    /// A copy or a fill before the call being visited.
    fn new_bulk(&mut self, op: Op, dst: Val, src: Val, n: Val) {
        let v = self.f.insert_before(self.at, Inst::new(op, Ty::VOID, dst.0, src.0, n.0));
        self.grow();
        self.count_operands(v);
        self.s.done[v.ix()] = true;
        self.insert_def(v);
    }

    fn byte_difference(&mut self, a: Val, b: Val, ty: Ty) -> Val {
        let (x, y) = (self.load_here(Ty::I8, a, 0), self.load_here(Ty::I8, b, 0));
        let (x, y) = (self.un(Op::ZExt, ty, x), self.un(Op::ZExt, ty, y));
        self.bin_fl(Op::Sub, x, y, Fl::NSW)
    }

    /// Is the result only compared with zero? Looks at the next few instructions, where such a test is.
    fn zero_tested(&self, v: Val) -> bool {
        if self.uses(v) != 1 {
            return false;
        }
        let mut w = self.f.next(v);
        for _ in 0..8 {
            if w.is_none() {
                return false;
            }
            let i = self.f.inst(w);
            if i.op == Op::ICmp && i.va() == v {
                return matches!(i.ipred(), IPred::Eq | IPred::Ne) && self.f.as_iconst(i.vb()) == Some(0);
            }
            w = self.f.next(w);
        }
        false
    }

    /// `memcmp(a, b, n) == 0`, for small n: loads, where the call was. Called for the comparison.
    pub(super) fn equal_bytes(&mut self, call: Val) -> Option<Val> {
        if self.uses(call) != 1 || self.f.op(call) != Op::Call {
            return None;
        }
        let l = self.s.libs.of_call(self.ctx, self.f, call)?;
        if !matches!(l, Lib::Memcmp | Lib::Bcmp) {
            return None;
        }
        let args: [Val; 3] = self.f.args(call).try_into().ok()?;
        let n = self.f.as_iconst(args[2])? as i64;
        if !(2..=32).contains(&n) {
            return None;
        }
        let ver = self.s.mem.before[call.ix()];
        // Widest pieces first, the last one overlapping.
        let mut pieces = Vec::new();
        let mut at = 0;
        while at < n {
            let left = n - at;
            let size = [8, 4, 2, 1].into_iter().find(|&s| s <= left).unwrap();
            if size < 8 && left != size && n >= 2 * size {
                // One larger piece ending at the end.
                let up = 2 * size;
                pieces.push((n - up, up));
                break;
            }
            pieces.push((at, size));
            at += size;
        }
        let widest = pieces.iter().map(|p| p.1).max().unwrap();
        let ty = Ty::int(8 * widest as u32);
        let mut acc = Val::NONE;
        for (off, size) in pieces {
            let t = Ty::int(8 * size as u32);
            let x = self.load_before(call, t, args[0], off, ver);
            let y = self.load_before(call, t, args[1], off, ver);
            let d = self.bin(Op::Xor, x, y);
            let d = if t == ty { d } else { self.un(Op::ZExt, ty, d) };
            acc = if acc.is_none() { d } else { self.bin(Op::Or, acc, d) };
        }
        Some(acc)
    }

    /// Functions of <math.h>.
    fn math(&mut self, v: Val, l: Lib, a: Val, b: Val, ty: Ty) -> Option<Option<Val>> {
        use Intrinsic as I;
        use Lib::*;
        // No errno to set: the call is its intrinsic.
        let quiet = alias::call_attrs(self.ctx, self.f, v).has(FnAttr::READNONE);
        let exact = match l {
            Floor | Floorf => Some(I::Floor),
            Ceil | Ceilf => Some(I::Ceil),
            Trunc | Truncf => Some(I::TruncF),
            Rint | Rintf => Some(I::Rint),
            Nearbyint | Nearbyintf => Some(I::NearbyInt),
            Round | Roundf => Some(I::Round),
            Fabs | Fabsf => Some(I::Fabs),
            Copysign | Copysignf => Some(I::Copysign),
            Fmin | Fminf => Some(I::MinNum),
            Fmax | Fmaxf => Some(I::MaxNum),
            Sqrt | Sqrtf if quiet || self.never_negative(a) => Some(I::Sqrt),
            _ => None,
        };
        if let Some(n) = exact {
            let args = if b.is_some() { vec![a, b] } else { vec![a] };
            return Some(Some(self.call(n, ty, &args)));
        }
        let known = match l {
            Pow | Powf => Some(I::Pow),
            Exp | Expf => Some(I::Exp),
            Exp2 | Exp2f => Some(I::Exp2),
            Log | Logf => Some(I::Log),
            Log2 | Log2f => Some(I::Log2),
            Log10 | Log10f => Some(I::Log10),
            Sin | Sinf => Some(I::Sin),
            Cos | Cosf => Some(I::Cos),
            Tan | Tanf => Some(I::Tan),
            Asin | Asinf => Some(I::Asin),
            Acos | Acosf => Some(I::Acos),
            Atan | Atanf => Some(I::Atan),
            Atan2 | Atan2f => Some(I::Atan2),
            Sinh => Some(I::Sinh),
            Cosh => Some(I::Cosh),
            Tanh => Some(I::Tanh),
            Sqrt | Sqrtf => Some(I::Sqrt),
            _ => None,
        };
        // Constants, when the result is an ordinary number: no error to report.
        let n = known?;
        let args = if b.is_some() { vec![a, b] } else { vec![a] };
        if args.iter().all(|&x| self.f.op(x) == Op::FConst) {
            let i = self.intrin(n, ty, &args);
            let r = fold::inst(self.ctx, self.f, &i)?;
            let x = fold::as_f64(self.f, r)?;
            let input = args.iter().all(|&x| fold::as_f64(self.f, x).is_some_and(f64::is_finite));
            return (input && (x.is_normal() || x == 0.0 && n != I::Exp && n != I::Exp2 && n != I::Pow)).then_some(Some(r));
        }
        if n == I::Pow {
            let i = self.intrin(n, ty, &args);
            let k = fold::as_f64(self.f, b);
            // Without errno: squares and the like cannot fail in a way pow reports... a product that overflows does.
            if k == Some(0.0) || k == Some(1.0) || k == Some(2.0) || quiet {
                return match self.pow(&i, a, b) {
                    Some(To::Val(x)) => Some(Some(x)),
                    Some(To::Inst(i)) if k == Some(2.0) || quiet => Some(Some(self.emit(i))),
                    _ => None,
                };
            }
        }
        None
    }

    /// Positive, zero or a NaN: the square root sets no error.
    fn never_negative(&self, v: Val) -> bool {
        let i = self.f.inst(v);
        crate::simplify::float_nonneg(self.f, v)
            || i.op == Op::FMul && i.a == i.b
            || i.op == Op::FpExt && self.never_negative(i.va())
            || i.op == Op::FAdd && self.never_negative(i.va()) && self.never_negative(i.vb())
    }
}
