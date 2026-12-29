//! Attributes: interned per context, kept as sorted lists as LLVM prints them.
use crate::graph::*;
use zeus_ir::util::Map;
use std::sync::OnceLock;

/// Kind of a string attribute.
pub const STRING: u32 = u32::MAX;

#[derive(Clone, PartialEq, Eq, Hash)]
pub enum AttrVal {
    None,
    Int(u64),
    Ty(T),
    Str(Box<[u8]>, Box<[u8]>),
    /// What is between the parentheses, kept as it is.
    Text(Box<[u8]>),
    /// Bits, then low and high bound.
    Range(u32, Box<[u64]>, Box<[u64]>),
}

pub struct Attr {
    pub kind: u32,
    pub val: AttrVal,
    /// Key and value of a string attribute, with a NUL.
    pub text: (Name, Name),
}

#[derive(Default)]
pub struct AttrTable {
    all: Vec<Box<Attr>>,
    map: Map<(u32, AttrVal), A>,
}

impl C {
    pub fn attr(mut self, kind: u32, val: AttrVal) -> A {
        let key = (kind, val);
        if let Some(&a) = self.attrs.map.get(&key) {
            return a;
        }
        let text = match &key.1 {
            AttrVal::Str(k, v) => (Name::new(k), Name::new(v)),
            _ => Default::default(),
        };
        let mut b = Box::new(Attr { kind, val: key.1.clone(), text });
        let a = A(&mut *b);
        self.attrs.all.push(b);
        self.attrs.map.insert(key, a);
        a
    }
    pub fn enum_attr(self, name: &str) -> A {
        self.attr(kind_id(name.as_bytes()), AttrVal::None)
    }
}

/// (name, class): 'e' enum, 'i' integer, 't' type, 'r' range, 'l' list of ranges. Index: LLVM 23.1's number.
pub fn kinds() -> &'static [(&'static str, u8)] {
    static KINDS: OnceLock<Vec<(&str, u8)>> = OnceLock::new();
    KINDS.get_or_init(|| {
        let mut v = vec![("", b'e')];
        for l in include_str!("tables/attrs.txt").lines() {
            let mut w = l.split(' ').skip(1);
            v.push((w.next().unwrap(), w.next().unwrap().as_bytes()[0]));
        }
        v
    })
}

/// 0 for an unknown name.
pub fn kind_id(name: &[u8]) -> u32 {
    static MAP: OnceLock<Map<&'static [u8], u32>> = OnceLock::new();
    let map = MAP.get_or_init(|| kinds().iter().enumerate().skip(1).map(|(i, k)| (k.0.as_bytes(), i as u32)).collect());
    map.get(name).copied().unwrap_or(0)
}

pub fn kind_name(id: u32) -> &'static str {
    kinds()[id as usize].0
}

/// Attributes of a function or a call.
#[derive(Clone, Default, PartialEq)]
pub struct AttrList {
    pub func: Vec<A>,
    pub ret: Vec<A>,
    pub params: Vec<Vec<A>>,
}

/// LLVMAttributeFunctionIndex.
pub const FN: u32 = u32::MAX;

impl AttrList {
    pub fn at(&self, idx: u32) -> &[A] {
        match idx {
            FN => &self.func,
            0 => &self.ret,
            i => self.params.get(i as usize - 1).map_or(&[], |v| v),
        }
    }
    pub fn at_mut(&mut self, idx: u32) -> &mut Vec<A> {
        match idx {
            FN => &mut self.func,
            0 => &mut self.ret,
            i => {
                let i = i as usize - 1;
                if self.params.len() <= i {
                    self.params.resize(i + 1, Vec::new());
                }
                &mut self.params[i]
            }
        }
    }
    pub fn param(&self, i: usize) -> &[A] {
        self.params.get(i).map_or(&[], |v| v)
    }
    pub fn add(&mut self, idx: u32, a: A) {
        let v = self.at_mut(idx);
        // Enum attributes by number, then strings by key.
        let at = v.binary_search_by(|x| x.kind.cmp(&a.kind).then_with(|| x.text.0.bytes().cmp(a.text.0.bytes())));
        match at {
            Ok(i) => v[i] = a,
            Err(i) => v.insert(i, a),
        }
    }
    pub fn get(&self, idx: u32, kind: u32) -> A {
        find(self.at(idx), kind)
    }
    pub fn get_str(&self, idx: u32, key: &[u8]) -> A {
        find_str(self.at(idx), key)
    }
    pub fn remove(&mut self, idx: u32, kind: u32) {
        self.at_mut(idx).retain(|a| a.kind != kind);
    }
    pub fn remove_str(&mut self, idx: u32, key: &[u8]) {
        self.at_mut(idx).retain(|a| a.kind != STRING || a.text.0.bytes() != key);
    }
}

pub fn find(v: &[A], kind: u32) -> A {
    v.iter().copied().find(|a| a.kind == kind).unwrap_or(A::NULL)
}
pub fn find_str(v: &[A], key: &[u8]) -> A {
    v.iter().copied().find(|a| a.kind == STRING && a.text.0.bytes() == key).unwrap_or(A::NULL)
}
pub fn has(v: &[A], name: &str) -> bool {
    !find(v, kind_id(name.as_bytes())).is_null()
}
pub fn int(v: &[A], name: &str) -> Option<u64> {
    match find(v, kind_id(name.as_bytes())).some()?.val {
        AttrVal::Int(n) => Some(n),
        _ => None,
    }
}
pub fn ty(v: &[A], name: &str) -> Option<T> {
    match find(v, kind_id(name.as_bytes())).some()?.val {
        AttrVal::Ty(t) => Some(t),
        _ => None,
    }
}

/// Bytes of an attribute's text, as in LLVM's assembly. `types` prints a type.
pub fn write(out: &mut Vec<u8>, a: A, in_group: bool, types: &mut dyn FnMut(&mut Vec<u8>, T)) {
    use std::io::Write;
    let name = if a.kind == STRING { "" } else { kind_name(a.kind) };
    match &a.val {
        AttrVal::None => out.extend_from_slice(name.as_bytes()),
        AttrVal::Str(k, v) => {
            crate::print::quoted(out, k);
            if !v.is_empty() {
                out.push(b'=');
                crate::print::quoted(out, v);
            }
        }
        AttrVal::Ty(t) => {
            out.extend_from_slice(name.as_bytes());
            if !t.is_null() {
                out.push(b'(');
                types(out, *t);
                out.push(b')');
            }
        }
        AttrVal::Text(t) => {
            let _ = write!(out, "{name}({})", String::from_utf8_lossy(t));
        }
        AttrVal::Range(bits, lo, hi) => {
            let _ = write!(out, "{name}(i{bits} ");
            let s = |w: &[u64]| crate::big::to_signed_string(w, *bits);
            let _ = write!(out, "{}, {})", s(lo), s(hi));
        }
        AttrVal::Int(n) => {
            let n = *n;
            let _ = match name {
                "align" if in_group => write!(out, "align={n}"),
                "align" => write!(out, "align {n}"),
                "alignstack" if in_group => write!(out, "alignstack={n}"),
                "dereferenceable" | "dereferenceable_or_null" | "alignstack" => write!(out, "{name}({n})"),
                "uwtable" => match n {
                    1 => write!(out, "uwtable(sync)"),
                    _ => write!(out, "uwtable"),
                },
                "vscale_range" => write!(out, "vscale_range({},{})", n >> 32, n as u32),
                "allocsize" => match n as u32 {
                    u32::MAX => write!(out, "allocsize({})", n >> 32),
                    second => write!(out, "allocsize({},{second})", n >> 32),
                },
                "allockind" => {
                    let list: Vec<&str> = (0..6).filter(|i| n >> i & 1 != 0).map(|i| ALLOC_KINDS[i]).collect();
                    write!(out, "allockind(\"{}\")", list.join(","))
                }
                "memory" => write!(out, "memory({})", memory(n)),
                "captures" => write!(out, "captures({})", captures(n)),
                "nofpclass" => write!(out, "nofpclass({})", fpclass(n as u32)),
                "dead_on_return" if n == u64::MAX => write!(out, "dead_on_return"),
                "denormal_fpenv" => write!(out, "denormal_fpenv({})", denormal(n)),
                _ => write!(out, "{name}({n})"),
            };
        }
    }
}

const MODREF: [&str; 4] = ["none", "read", "write", "readwrite"];

fn memory(n: u64) -> String {
    let at = |loc: u32| (n >> (2 * loc) & 3) as usize;
    // Argument memory, inaccessible memory, errno, then the rest, then target memories.
    let other = at(3);
    let mut out = Vec::new();
    if other != 0 || (0..3).all(|l| at(l) == other) && (4..6).all(|l| at(l) == other) {
        out.push(MODREF[other].to_string());
    }
    let same = at(4) == at(5);
    let targets = if same { [(4, "target_mem"), (3, "")] } else { [(4, "target_mem0"), (5, "target_mem1")] };
    for (l, name) in [(0, "argmem"), (1, "inaccessiblemem"), (2, "errnomem")].into_iter().chain(targets) {
        if l != 3 && at(l) != other {
            out.push(format!("{name}: {}", MODREF[at(l)]));
        }
    }
    out.join(", ")
}

fn captures(n: u64) -> String {
    let part = |c: u64| -> String {
        let mut v = Vec::new();
        if c & 3 == 1 {
            v.push("address_is_null");
        } else if c & 2 != 0 {
            v.push("address");
        }
        if c & 12 == 4 {
            v.push("read_provenance");
        } else if c & 12 == 12 {
            v.push("provenance");
        }
        if c == 0 { "none".into() } else { v.join(", ") }
    };
    let (other, ret) = (n >> 4 & 15, n & 15);
    let mut out = Vec::new();
    if other != 0 || ret == other {
        out.push(part(other));
    }
    if ret != other {
        out.push(format!("ret: {}", part(ret)));
    }
    out.join(", ")
}

pub fn fpclass(mut m: u32) -> String {
    if m == 0 {
        return "none".into();
    }
    let mut out = Vec::new();
    for (bits, name) in CLASSES {
        if m & bits == bits {
            out.push(name);
            m &= !bits;
        }
    }
    out.join(" ")
}

fn denormal(n: u64) -> String {
    let kind = |k: u64| DENORMALS[(k & 3) as usize];
    let pair = |p: u64| {
        let (o, i) = (kind(p >> 2), kind(p));
        if o == i { o.to_string() } else { format!("{o}|{i}") }
    };
    let (def, float) = (n & 15, n >> 4 & 15);
    if def == float { pair(def) } else { format!("{}, float: {}", pair(def), pair(float)) }
}

pub fn parse_memory(s: &str) -> Result<u64, String> {
    let modref = |s: &str| MODREF.iter().position(|m| *m == s.trim()).map(|i| i as u64).ok_or("expected memory effects");
    let mut all = 0;
    let mut out = [None; 6];
    for part in s.split(',') {
        match part.split_once(':') {
            None => all = modref(part)?,
            Some((k, v)) => {
                let v = modref(v)?;
                match k.trim() {
                    "argmem" => out[0] = Some(v),
                    "inaccessiblemem" => out[1] = Some(v),
                    "errnomem" => out[2] = Some(v),
                    "target_mem" => (out[4], out[5]) = (Some(v), Some(v)),
                    "target_mem0" => out[4] = Some(v),
                    "target_mem1" => out[5] = Some(v),
                    _ => return Err("expected memory location".into()),
                }
            }
        }
    }
    Ok(out.iter().enumerate().map(|(i, v)| v.unwrap_or(all) << (2 * i)).sum())
}
pub fn parse_captures(s: &str) -> Result<u64, String> {
    let (mut other, mut ret, mut in_ret) = (0, None, false);
    for part in s.split(',') {
        let mut p = part.trim();
        if let Some(r) = p.strip_prefix("ret:") {
            in_ret = true;
            ret = Some(0);
            p = r.trim();
        }
        let v = match p {
            "none" => 0,
            "address_is_null" => 1,
            "address" => 3,
            "read_provenance" => 4,
            "provenance" => 12,
            _ => return Err("expected one of 'none', 'address', 'address_is_null', 'provenance' or 'read_provenance'".into()),
        };
        if in_ret { ret = ret.map(|r| r | v) } else { other |= v }
    }
    Ok(other << 4 | ret.unwrap_or(other))
}
const CLASSES: [(u32, &str); 16] = [
    (1023, "all"), (3, "nan"), (1, "snan"), (2, "qnan"), (516, "inf"), (4, "ninf"), (512, "pinf"), (96, "zero"), (32, "nzero"),
    (64, "pzero"), (144, "sub"), (16, "nsub"), (128, "psub"), (264, "norm"), (8, "nnorm"), (256, "pnorm"),
];
pub fn parse_fpclass(s: &str) -> Result<u64, String> {
    if let Ok(n) = s.trim().parse() {
        return Ok(n);
    }
    s.split_whitespace().try_fold(0, |m, w| match CLASSES.iter().find(|c| c.1 == w) {
        Some(c) => Ok(m | c.0 as u64),
        None => Err("expected nofpclass test mask".into()),
    })
}
const ALLOC_KINDS: [&str; 6] = ["alloc", "realloc", "free", "uninitialized", "zeroed", "aligned"];
pub fn parse_allockind(s: &str) -> Result<u64, String> {
    s.split(',').filter(|w| !w.is_empty()).try_fold(0, |m, w| match ALLOC_KINDS.iter().position(|k| *k == w.trim()) {
        Some(i) => Ok(m | 1 << i),
        None => Err(format!("unknown allockind {w}")),
    })
}
const DENORMALS: [&str; 4] = ["ieee", "preservesign", "positivezero", "dynamic"];
pub fn parse_denormal(s: &str) -> Result<u64, String> {
    let one = |s: &str| DENORMALS.iter().position(|k| *k == s.trim()).map(|i| i as u64).ok_or("expected denormal mode");
    let pair = |s: &str| -> Result<u64, String> {
        let (a, b) = s.split_once('|').unwrap_or((s, s));
        Ok(one(a)? << 2 | one(b)?)
    };
    let mut parts = s.split(',');
    let def = pair(parts.next().unwrap_or(""))?;
    let float = parts.next().and_then(|p| p.trim().strip_prefix("float:").map(pair)).transpose()?.unwrap_or(def);
    Ok(def | float << 4)
}
