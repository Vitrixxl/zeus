//! LLVM's intrinsics: numbers, signatures and attributes, from the table dumped by `gen/tables.sh`. Target-independent and
//! x86 ones.
use crate::attrs::*;
use crate::graph::*;
use crate::types::*;
use std::sync::OnceLock;
use zeus_ir::util::Map;

pub struct Intrin {
    pub id: u32,
    /// With "llvm.".
    pub name: std::ffi::CString,
    pub overloaded: bool,
    /// Signature: see the generator.
    desc: &'static str,
    attrs: &'static str,
}

struct Table {
    list: Vec<Intrin>,
    by_name: Map<&'static [u8], u32>,
    sets: Vec<&'static str>,
}

fn table() -> &'static Table {
    static T: OnceLock<Table> = OnceLock::new();
    T.get_or_init(|| {
        let mut l = include_str!("tables/intrinsics.txt").lines();
        let n: usize = l.next().unwrap().parse().unwrap();
        let sets = (0..n).map(|_| l.next().unwrap()).collect();
        let mut by_name = Map::default();
        let list: Vec<Intrin> = l
            .enumerate()
            .map(|(i, line)| {
                let mut w = line.split('|');
                let id = w.next().unwrap().parse().unwrap();
                let short = w.next().unwrap();
                by_name.insert(short.as_bytes(), i as u32);
                Intrin {
                    id,
                    name: std::ffi::CString::new(format!("llvm.{short}")).unwrap(),
                    overloaded: w.next() == Some("o"),
                    desc: w.next().unwrap(),
                    attrs: w.next().unwrap(),
                }
            })
            .collect();
        Table { list, by_name, sets }
    })
}

/// By LLVM's number.
pub fn get(id: u32) -> Option<&'static Intrin> {
    let t = table();
    t.list.binary_search_by_key(&id, |i| i.id).ok().map(|i| &t.list[i])
}

/// The intrinsic a function of that name is, type suffixes included.
pub fn find(name: &[u8]) -> Option<&'static Intrin> {
    let t = table();
    let mut n = name.strip_prefix(b"llvm.")?;
    let full = n.len();
    loop {
        if let Some(&i) = t.by_name.get(n) {
            let i = &t.list[i as usize];
            return (n.len() == full || i.overloaded).then_some(i);
        }
        n = &n[..n.iter().rposition(|&c| c == b'.')?];
    }
}

impl Intrin {
    /// The function type for these overloaded types.
    pub fn ty(&self, c: C, over: &[T]) -> Option<T> {
        let mut w = self.desc.split(' ').peekable();
        let ret = decode(c, &mut w, over)?;
        let mut params = Vec::new();
        let mut vararg = false;
        while let Some(&x) = w.peek() {
            if x == "..." {
                vararg = true;
                break;
            }
            params.push(decode(c, &mut w, over)?);
        }
        Some(c.func(ret, &params, vararg))
    }
    /// Why the type of this declaration is not one of the intrinsic's.
    pub fn mismatch(&self, f: V) -> Option<String> {
        let (c, t) = (f.ctx(), f.glob().ty);
        // Each overloaded type is that of the first place that names it.
        let mut over: Vec<T> = Vec::new();
        let places: Vec<T> = t.subs.clone();
        let mut at = places.iter();
        let mut w = self.desc.split(' ').peekable();
        while let Some(&x) = w.peek() {
            if x == "..." {
                break;
            }
            if let Some(n) = x.strip_prefix("k0:")
                && let Ok(info) = n.parse::<u32>()
                && (info & 15) as usize == over.len()
            {
                over.push(*at.next()?);
                w.next();
                continue;
            }
            if x.starts_with('s') {
                // A structure of overloaded types: too rare to look inside.
                return None;
            }
            let known = over.clone();
            if decode(c, &mut w, &known).is_none() {
                return None;
            }
            at.next()?;
        }
        (self.ty(c, &over) != Some(t)).then(|| "Intrinsic has incorrect argument type!".into())
    }
    pub fn attrs(&self, c: C) -> AttrList {
        let t = table();
        let set = |n: &str| -> Vec<A> {
            t.sets[n.parse::<usize>().unwrap()]
                .split(' ')
                .filter(|s| !s.is_empty())
                .map(|s| match s.split_once('=') {
                    Some((k, v)) => c.attr(k.parse().unwrap(), AttrVal::Int(v.parse().unwrap())),
                    None => c.attr(s.parse().unwrap(), AttrVal::None),
                })
                .collect()
        };
        let mut w = self.attrs.split(',');
        let func = set(w.next().unwrap());
        let ret = w.next().map(set).unwrap_or_default();
        AttrList { func, ret, params: w.map(set).collect() }
    }
    pub fn full_name(&self, over: &[T]) -> Vec<u8> {
        let mut s = self.name.as_bytes().to_vec();
        for &t in over {
            s.push(b'.');
            mangle(&mut s, t);
        }
        s
    }
}

fn decode<'a>(c: C, w: &mut impl Iterator<Item = &'a str>, over: &[T]) -> Option<T> {
    let x = w.next()?;
    let n = || x[1..].parse::<u32>().ok();
    Some(match x.as_bytes()[0] {
        b'v' => c.simple(tk::VOID),
        b'm' => c.vec(c.int(64), 1),
        b't' => c.simple(tk::TOKEN),
        b'M' => c.simple(tk::METADATA),
        b'h' => c.simple(tk::HALF),
        b'b' => c.simple(tk::BFLOAT),
        b'f' => c.simple(tk::FLOAT),
        b'd' => c.simple(tk::DOUBLE),
        b'q' => c.simple(tk::F128),
        b'x' => c.simple(tk::AMX),
        b'i' => c.int(n()?),
        b'p' => c.ptr(n()?),
        b'V' => {
            let e = decode(c, w, over)?;
            c.vec(e, n()?)
        }
        b'S' => {
            let e = decode(c, w, over)?;
            c.scalable(e, n()?)
        }
        b's' => {
            let f: Option<Vec<T>> = (0..n()?).map(|_| decode(c, w, over)).collect();
            c.strukt(&f?, false)
        }
        b'k' => {
            let (k, info) = x[1..].split_once(':')?;
            let info: u32 = info.parse().ok()?;
            let t = *over.get((info & 15) as usize)?;
            let resize = |num: u64, den: u64| {
                let n = (t.n * num / den) as u32;
                if t.kind == tk::SVEC { c.scalable(t.subs[0], n) } else { c.vec(t.subs[0], n) }
            };
            match k {
                "0" | "1" => t,
                "2" | "3" => {
                    let e = t.scalar();
                    let b = if k == "2" { e.n as u32 * 2 } else { e.n as u32 / 2 };
                    t.with_scalar(c.int(b))
                }
                "4" => resize(1, (info >> 16) as u64),
                "5" => {
                    let e = decode(c, w, over)?;
                    t.with_scalar(e)
                }
                "6" => t.scalar(),
                "7" | "8" => {
                    let d = if k == "7" { 2 } else { 4 };
                    let e = t.scalar();
                    let half = c.int(e.bits() / d);
                    let n = t.n as u32 * d;
                    if t.kind == tk::SVEC { c.scalable(half, n) } else { c.vec(half, n) }
                }
                "9" => t.with_scalar(c.int(t.scalar().bits())),
                _ => t,
            }
        }
        _ => return None,
    })
}

/// A type in the name of an overloaded intrinsic.
fn mangle(s: &mut Vec<u8>, t: T) {
    use std::io::Write;
    let _ = match t.kind {
        tk::PTR => write!(s, "p{}", t.n),
        tk::ARRAY => {
            let _ = write!(s, "a{}", t.n);
            mangle(s, t.subs[0]);
            Ok(())
        }
        tk::STRUCT => {
            if t.identified {
                s.extend_from_slice(b"s_");
                s.extend_from_slice(t.name.bytes());
            } else {
                s.extend_from_slice(b"sl_");
                t.subs.iter().for_each(|&f| mangle(s, f));
            }
            write!(s, "s")
        }
        tk::FUNC => {
            s.extend_from_slice(b"f_");
            t.subs.iter().for_each(|&f| mangle(s, f));
            write!(s, "{}f", if t.flag { "vararg" } else { "" })
        }
        tk::VEC | tk::SVEC => {
            let _ = write!(s, "{}v{}", if t.kind == tk::SVEC { "nx" } else { "" }, t.n);
            mangle(s, t.subs[0]);
            Ok(())
        }
        tk::INT => write!(s, "i{}", t.n),
        tk::BYTE => write!(s, "b{}", t.n),
        tk::HALF => write!(s, "f16"),
        tk::BFLOAT => write!(s, "bf16"),
        tk::FLOAT => write!(s, "f32"),
        tk::DOUBLE => write!(s, "f64"),
        tk::F80 => write!(s, "f80"),
        tk::F128 => write!(s, "f128"),
        tk::PPC128 => write!(s, "ppcf128"),
        tk::METADATA => write!(s, "Metadata"),
        tk::VOID => write!(s, "isVoid"),
        tk::TARGET => {
            let _ = write!(s, "t");
            s.extend_from_slice(t.name.bytes());
            for &p in &t.subs {
                s.push(b'_');
                mangle(s, p);
            }
            t.ints.iter().for_each(|i| {
                let _ = write!(s, "_{i}");
            });
            write!(s, "t")
        }
        _ => write!(s, "x86amx"),
    };
}
