//! Small fast building blocks: hashing, bit sets, flag types.
use std::hash::{BuildHasherDefault, Hasher};

pub type Map<K, V> = std::collections::HashMap<K, V, BuildHasherDefault<FxHasher>>;
pub type Set<K> = std::collections::HashSet<K, BuildHasherDefault<FxHasher>>;

#[derive(Default, Clone, Copy)]
pub struct FxHasher(u64);

const SEED: u64 = 0xf135_7aea_2e62_a9c5;

/// Mixes one more word into a hash.
#[inline]
pub const fn mix(h: u64, w: u64) -> u64 {
    h.wrapping_add(w).wrapping_mul(SEED)
}

impl Hasher for FxHasher {
    #[inline]
    fn finish(&self) -> u64 {
        self.0.rotate_left(26)
    }
    #[inline]
    fn write(&mut self, bytes: &[u8]) {
        let mut chunks = bytes.chunks_exact(8);
        for c in &mut chunks {
            self.write_u64(u64::from_le_bytes(c.try_into().unwrap()));
        }
        let r = chunks.remainder();
        if !r.is_empty() {
            let mut last = [0; 8];
            last[..r.len()].copy_from_slice(r);
            self.write_u64(u64::from_le_bytes(last));
        }
        self.write_u64(bytes.len() as u64);
    }
    #[inline]
    fn write_u8(&mut self, i: u8) {
        self.write_u64(i as u64);
    }
    #[inline]
    fn write_u16(&mut self, i: u16) {
        self.write_u64(i as u64);
    }
    #[inline]
    fn write_u32(&mut self, i: u32) {
        self.write_u64(i as u64);
    }
    #[inline]
    fn write_u64(&mut self, i: u64) {
        self.0 = mix(self.0, i);
    }
    #[inline]
    fn write_usize(&mut self, i: usize) {
        self.write_u64(i as u64);
    }
}

/// A fixed-size bit set.
#[derive(Clone, Default, PartialEq, Eq)]
pub struct BitSet {
    pub words: Vec<u64>,
}

impl BitSet {
    pub fn new(bits: usize) -> BitSet {
        BitSet { words: vec![0; bits.div_ceil(64)] }
    }
    /// Empties the set and makes room for `bits`, keeping the allocation.
    pub fn reset(&mut self, bits: usize) {
        self.words.clear();
        self.words.resize(bits.div_ceil(64), 0);
    }
    #[inline]
    pub fn has(&self, i: usize) -> bool {
        self.words[i / 64] >> (i % 64) & 1 != 0
    }
    /// Adds a bit; true if it was not there.
    #[inline]
    pub fn add(&mut self, i: usize) -> bool {
        let (w, m) = (&mut self.words[i / 64], 1 << (i % 64));
        let new = *w & m == 0;
        *w |= m;
        new
    }
    #[inline]
    pub fn del(&mut self, i: usize) {
        self.words[i / 64] &= !(1 << (i % 64));
    }
    /// Adds every bit of `o`; true if that changed something.
    pub fn union(&mut self, o: &BitSet) -> bool {
        let mut changed = 0;
        for (a, b) in self.words.iter_mut().zip(&o.words) {
            changed |= b & !*a;
            *a |= b;
        }
        changed != 0
    }
    pub fn iter(&self) -> impl Iterator<Item = usize> + '_ {
        self.words.iter().enumerate().flat_map(|(i, &w)| {
            let mut w = w;
            std::iter::from_fn(move || {
                if w == 0 {
                    return None;
                }
                let b = w.trailing_zeros() as usize;
                w &= w - 1;
                Some(i * 64 + b)
            })
        })
    }
}

/// Declares a set of flags over an integer.
#[macro_export]
macro_rules! flags {
    ($(#[$m:meta])* $name:ident: $int:ty { $($(#[$fm:meta])* $flag:ident = $bit:expr),* $(,)? }) => {
        $(#[$m])*
        #[derive(Copy, Clone, PartialEq, Eq, Hash, Default)]
        #[repr(transparent)]
        pub struct $name(pub $int);
        #[allow(clippy::identity_op)]
        impl $name {
            pub const NONE: $name = $name(0);
            $($(#[$fm])* pub const $flag: $name = $name(1 << $bit);)*
            /// True if every flag of `o` is set.
            #[inline] pub const fn has(self, o: $name) -> bool { self.0 & o.0 == o.0 }
            /// True if at least one flag of `o` is set.
            #[inline] pub const fn any(self, o: $name) -> bool { self.0 & o.0 != 0 }
            #[inline] pub const fn with(self, o: $name) -> $name { $name(self.0 | o.0) }
            #[inline] pub const fn without(self, o: $name) -> $name { $name(self.0 & !o.0) }
            #[inline] pub fn set(&mut self, o: $name) { self.0 |= o.0; }
        }
        impl std::ops::BitOr for $name { type Output = $name; fn bitor(self, o: $name) -> $name { $name(self.0 | o.0) } }
        impl std::ops::BitOrAssign for $name { fn bitor_assign(&mut self, o: $name) { self.0 |= o.0; } }
        impl std::fmt::Debug for $name {
            fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
                let mut first = true;
                $(if self.has($name::$flag) { if !first { f.write_str("|")?; } first = false; f.write_str(stringify!($flag))?; })*
                if first { f.write_str("-")?; }
                Ok(())
            }
        }
    };
}
