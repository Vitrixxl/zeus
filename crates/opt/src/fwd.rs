//! Replacing values: a table filled during a pass, applied to all operands in one sweep.
use zeus_ir::*;

#[derive(Default)]
pub struct Fwd {
    to: Vec<Val>,
    any: bool,
}

impl Fwd {
    /// Forgets everything.
    pub fn reset(&mut self) {
        self.to.clear();
        self.any = false;
    }
    pub fn is_empty(&self) -> bool {
        !self.any
    }
    /// From now on `old` is `new`.
    pub fn set(&mut self, old: Val, new: Val) {
        debug_assert!(self.get(new) != old, "{old:?} and {new:?} stand for each other");
        if self.to.len() <= old.ix() {
            self.to.resize((old.ix() + 1).next_power_of_two(), Val::NONE);
        }
        self.to[old.ix()] = new;
        self.any = true;
    }
    #[inline]
    pub fn get(&mut self, v: Val) -> Val {
        match self.to.get(v.ix()) {
            Some(&n) if n.is_some() => self.chase(v, n),
            _ => v,
        }
    }
    #[cold]
    fn chase(&mut self, v: Val, first: Val) -> Val {
        let mut end = first;
        while let Some(&n) = self.to.get(end.ix()) {
            if n.is_none() {
                break;
            }
            end = n;
        }
        // Shorten the path.
        let mut x = v;
        while x != end {
            x = std::mem::replace(&mut self.to[x.ix()], end);
        }
        end
    }
    /// Rewrites every operand of the placed instructions and of the constant aggregates.
    pub fn apply(&mut self, f: &mut Func) {
        if !self.any {
            return;
        }
        for i in 0..f.layout.len() {
            let mut v = f.first(f.layout[i]);
            while v.is_some() {
                f.map_operands(v, |o| self.get(o));
                v = f.next(v);
            }
        }
    }
}
