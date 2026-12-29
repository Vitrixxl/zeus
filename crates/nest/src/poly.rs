//! Integer and pointer values as polynomials `k + Σ c·Πatoms` over the integers mod 2^64. Two addresses with the same terms
//! are a constant apart; a loop access is affine in an induction variable when that variable only shows with degree one.
use zeus_ir::{Func, Fl, Op, Val, sext, util::Map};

/// How a value narrower than 64 bits is widened. Always `S` for 64-bit values and pointers.
#[derive(Copy, Clone, PartialEq, Eq, Hash, Debug, PartialOrd, Ord)]
pub enum Ext {
    S,
    Z,
}

#[derive(Copy, Clone, PartialEq, Eq, Hash, Debug)]
pub enum Atom {
    Val(Val, Ext),
    /// Address of a symbol.
    Sym(u32),
    /// The canonical counter (0, 1, 2...) of a loop.
    Iv(u32),
}

/// Sorted atom numbers (1-based), 0 when unused; the unused ones come last.
pub type Mono = [u32; 4];

#[derive(Clone, PartialEq, Eq, Hash, Default, Debug)]
pub struct Poly {
    pub k: i64,
    /// Sorted, no zero coefficient.
    pub terms: Vec<(Mono, i64)>,
}

const MAX_TERMS: usize = 12;
const MAX_DEPTH: u32 = 24;

impl Poly {
    pub fn konst(k: i64) -> Poly {
        Poly { k, terms: Vec::new() }
    }
    pub fn atom(id: u32) -> Poly {
        Poly { k: 0, terms: vec![([id, 0, 0, 0], 1)] }
    }
    pub fn as_const(&self) -> Option<i64> {
        self.terms.is_empty().then_some(self.k)
    }
    /// `self + o * c`
    pub fn add_scaled(&self, o: &Poly, c: i64) -> Poly {
        let mut r = Poly { k: self.k.wrapping_add(o.k.wrapping_mul(c)), terms: Vec::with_capacity(self.terms.len() + o.terms.len()) };
        let (mut i, mut j) = (0, 0);
        while i < self.terms.len() || j < o.terms.len() {
            let take = match (self.terms.get(i), o.terms.get(j)) {
                (Some(a), Some(b)) => a.0.cmp(&b.0),
                (Some(_), None) => std::cmp::Ordering::Less,
                _ => std::cmp::Ordering::Greater,
            };
            let (m, v) = match take {
                std::cmp::Ordering::Less => {
                    i += 1;
                    self.terms[i - 1]
                }
                std::cmp::Ordering::Greater => {
                    j += 1;
                    (o.terms[j - 1].0, o.terms[j - 1].1.wrapping_mul(c))
                }
                std::cmp::Ordering::Equal => {
                    i += 1;
                    j += 1;
                    (self.terms[i - 1].0, self.terms[i - 1].1.wrapping_add(o.terms[j - 1].1.wrapping_mul(c)))
                }
            };
            if v != 0 {
                r.terms.push((m, v));
            }
        }
        r
    }
    pub fn add(&self, o: &Poly) -> Poly {
        self.add_scaled(o, 1)
    }
    pub fn sub(&self, o: &Poly) -> Poly {
        self.add_scaled(o, -1)
    }
    pub fn offset(&self, k: i64) -> Poly {
        Poly { k: self.k.wrapping_add(k), terms: self.terms.clone() }
    }
    pub fn scale(&self, c: i64) -> Poly {
        Poly::default().add_scaled(self, c)
    }
    /// `None` when the degree or the number of terms gets out of hand.
    pub fn mul(&self, o: &Poly) -> Option<Poly> {
        if let Some(c) = o.as_const() {
            return Some(self.scale(c));
        }
        if let Some(c) = self.as_const() {
            return Some(o.scale(c));
        }
        if (self.terms.len() + 1) * (o.terms.len() + 1) > 2 * MAX_TERMS {
            return None;
        }
        let mut r = self.scale(o.k);
        for &(m, c) in &o.terms {
            let mut part = Poly { k: 0, terms: vec![(m, self.k.wrapping_mul(c))] };
            part.terms.retain(|t| t.1 != 0);
            for &(n, d) in &self.terms {
                let p = Poly { k: 0, terms: vec![(mono_mul(m, n)?, c.wrapping_mul(d))] };
                part = part.add(&p);
            }
            part.terms.retain(|t| t.1 != 0);
            r = r.add(&part);
        }
        (r.terms.len() <= MAX_TERMS).then_some(r)
    }
    /// Constant distance `self - o` if the terms are the same.
    pub fn distance(&self, o: &Poly) -> Option<i64> {
        (self.terms == o.terms).then(|| self.k.wrapping_sub(o.k))
    }
    pub fn has(&self, atom: u32) -> bool {
        self.terms.iter().any(|t| t.0.contains(&atom))
    }
    /// `(c, r)` with `self = c * atom + r`, neither using `atom`. `None` when it shows with a higher degree.
    pub fn split(&self, atom: u32) -> Option<(Poly, Poly)> {
        let (mut c, mut r) = (Poly::default(), Poly::konst(self.k));
        for &(m, v) in &self.terms {
            match m.iter().filter(|&&a| a == atom).count() {
                0 => r.terms.push((m, v)),
                1 => {
                    let mut left = [0; 4];
                    let mut n = 0;
                    for a in m.into_iter().filter(|&a| a != atom && a != 0) {
                        left[n] = a;
                        n += 1;
                    }
                    if n == 0 {
                        c.k = c.k.wrapping_add(v);
                    } else {
                        c = c.add(&Poly { k: 0, terms: vec![(left, v)] });
                    }
                }
                _ => return None,
            }
        }
        Some((c, r))
    }
    /// Replaces an atom.
    pub fn subst(&self, atom: u32, by: &Poly) -> Option<Poly> {
        if !self.has(atom) {
            return Some(self.clone());
        }
        let (c, r) = self.split(atom)?;
        Some(r.add(&c.mul(by)?))
    }
}

fn mono_mul(a: Mono, b: Mono) -> Option<Mono> {
    let mut r = [0; 4];
    let mut n = 0;
    for x in a.into_iter().chain(b).filter(|&x| x != 0) {
        *r.get_mut(n)? = x;
        n += 1;
    }
    r[..n].sort_unstable();
    Some(r)
}

/// The atoms of one function, and what was already computed.
#[derive(Default)]
pub struct Polys {
    pub atoms: Vec<Atom>,
    ids: Map<Atom, u32>,
    memo: Map<(Val, Ext), Poly>,
}

impl Polys {
    pub fn clear(&mut self) {
        self.atoms.clear();
        self.ids.clear();
        self.memo.clear();
    }
    pub fn id(&mut self, a: Atom) -> u32 {
        let next = self.atoms.len() as u32 + 1;
        let id = *self.ids.entry(a).or_insert(next);
        if id == next {
            self.atoms.push(a);
        }
        id
    }
    pub fn kind(&self, id: u32) -> Atom {
        self.atoms[id as usize - 1]
    }
    /// Fixes the polynomial of a value (induction variables) before anything using it is asked for.
    pub fn set(&mut self, v: Val, e: Ext, p: Poly) {
        self.memo.insert((v, e), p);
    }
    pub fn known(&self, v: Val, e: Ext) -> Option<&Poly> {
        self.memo.get(&(v, e))
    }
    /// A 64-bit integer or a pointer.
    pub fn get(&mut self, f: &Func, v: Val) -> Poly {
        self.ext(f, v, Ext::S)
    }
    /// An integer of 64 bits or less, widened to 64.
    ///
    /// Where an operation that cannot wrap (nsw, nuw) wraps all the same, the value is poison and the polynomial is one of
    /// the values it may take: this is only good for what is computed where the original was.
    pub fn ext(&mut self, f: &Func, v: Val, e: Ext) -> Poly {
        self.eval(f, v, e, 0)
    }
    fn eval(&mut self, f: &Func, v: Val, e: Ext, depth: u32) -> Poly {
        let i = *f.inst(v);
        let bits = i.ty.bits();
        debug_assert!(i.ty.is_int_or_ptr() && bits <= 64);
        let e = if bits == 64 { Ext::S } else { e };
        match i.op {
            Op::IConst => return Poly::konst(if e == Ext::S { sext(i.imm(), bits) } else { i.imm() as i64 }),
            Op::SymAddr => return Poly { k: i.sym_off(), ..Poly::atom(self.id(Atom::Sym(i.a))) },
            _ => {}
        }
        if let Some(p) = self.memo.get(&(v, e)) {
            return p.clone();
        }
        let p = if depth < MAX_DEPTH { self.compute(f, v, e, depth + 1) } else { None };
        let p = match p {
            Some(p) if p.terms.len() <= MAX_TERMS => p,
            _ => Poly::atom(self.id(Atom::Val(v, e))),
        };
        self.memo.insert((v, e), p.clone());
        p
    }
    fn compute(&mut self, f: &Func, v: Val, e: Ext, d: u32) -> Option<Poly> {
        let i = *f.inst(v);
        let bits = i.ty.bits();
        let exact = bits == 64
            || match e {
                Ext::S => i.flags.has(Fl::NSW),
                Ext::Z => i.flags.has(Fl::NUW),
            };
        Some(match i.op {
            Op::Add if exact => self.eval(f, i.va(), e, d).add(&self.eval(f, i.vb(), e, d)),
            Op::Or if i.flags.has(Fl::DISJOINT) => self.eval(f, i.va(), e, d).add(&self.eval(f, i.vb(), e, d)),
            Op::Sub if exact => self.eval(f, i.va(), e, d).sub(&self.eval(f, i.vb(), e, d)),
            Op::Mul if exact => self.eval(f, i.va(), e, d).mul(&self.eval(f, i.vb(), e, d))?,
            Op::Shl if exact => {
                let s = f.as_iconst(i.vb()).filter(|&s| s + 1 < bits as u64)?;
                self.eval(f, i.va(), e, d).scale(1 << s)
            }
            // The complement of a number is what is left to -1.
            Op::Xor if e == Ext::S && f.as_sconst(i.vb()) == Some(-1) => {
                Poly::konst(-1).sub(&self.eval(f, i.va(), e, d))
            }
            Op::SExt if e == Ext::S => self.eval(f, i.va(), Ext::S, d),
            // Both extensions agree: prefer the one signed counters use.
            Op::ZExt if i.flags.has(Fl::NNEG) => self.eval(f, i.va(), Ext::S, d),
            Op::ZExt => self.eval(f, i.va(), Ext::Z, d),
            Op::Trunc
                if f.ty(i.va()).bits() == 64 && i.flags.has(if e == Ext::S { Fl::NSW } else { Fl::NUW }) =>
            {
                self.eval(f, i.va(), Ext::S, d)
            }
            Op::Gep => {
                let mut p = self.eval(f, i.va(), Ext::S, d);
                if i.vb().is_some() {
                    p = p.add_scaled(&self.eval(f, i.vb(), Ext::S, d), i.sub as i64);
                }
                p.k = p.k.wrapping_add(i.disp() as i64);
                p
            }
            Op::PtrToInt if bits == 64 => self.eval(f, i.va(), Ext::S, d),
            Op::IntToPtr if f.ty(i.va()).bits() == 64 => self.eval(f, i.va(), Ext::S, d),
            _ => return None,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn algebra() {
        let (x, y) = (Poly::atom(1), Poly::atom(2));
        // (x + 3)(y - 2) = xy - 2x + 3y - 6
        let p = x.offset(3).mul(&y.offset(-2)).unwrap();
        assert_eq!((p.k, p.terms.len()), (-6, 3));
        assert_eq!(p, y.offset(-2).mul(&x.offset(3)).unwrap());
        let (c, r) = p.split(1).unwrap();
        assert_eq!(c, y.offset(-2));
        assert_eq!(r, y.scale(3).offset(-6));
        assert_eq!(p.sub(&p), Poly::konst(0));
        assert_eq!(p.offset(8).distance(&p), Some(8));
        assert_eq!(p.subst(1, &Poly::konst(-3)).unwrap(), Poly::konst(0));
        assert!(x.mul(&x).unwrap().split(1).is_none());
    }
}
