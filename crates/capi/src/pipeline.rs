//! From the graph to code: the one place that knows the other crates. The order of the passes is the driver's.
use crate::api::target::Machine;
use crate::graph::*;
use crate::module;
use std::sync::OnceLock;
use zeus_ir::util::Map;

#[allow(dead_code)]
#[path = "../../driver/src/pipeline.rs"]
mod driver;

/// What LLVMRunPasses asked for: 0 nothing, else 1 + the optimization level.
///
/// Nothing is done at once: optimizing when code is made spares a trip back to the graph. Who prints or saves the module
/// first gets it optimized ([`finish`]).
pub type Pending = u8;

/// Few functions: starting threads would take longer than compiling.
const ALONE: usize = 16;

fn options(m: M, t: &Machine) -> Result<driver::Options, String> {
    let triple = if m.triple.is_empty() { t.triple.as_bytes() } else { m.triple.bytes() };
    crate::api::target::check_triple(triple)?;
    let target = t.target();
    let attrs: Vec<String> = target.feat.names().map(|n| format!("+{n}")).collect();
    let level = match m.pending {
        // Nobody asked for optimizations: the cheap ones, unless the code is for debugging.
        0 => (t.options.level >= 2) as u8,
        n => n - 1,
    };
    // LLVMRelocDefault and LLVMRelocStatic are both for executables; only the latter forbids a position-independent one.
    let exe = t.options.reloc < 2;
    Ok(driver::Options {
        level,
        attrs: attrs.join(","),
        pic: t.options.reloc != 1,
        exe,
        threads: (m.funcs.iter().take(ALONE).count() < ALONE) as usize,
        ..Default::default()
    })
}

/// An object file, or its assembly.
pub fn emit(m: M, t: &Machine, asm: bool) -> Result<Vec<u8>, String> {
    let o = options(m, t)?;
    let text = crate::print::short(m);
    let object = driver::whole_program(&[("module", &text)], &o, &|_| true, &|_| false)?;
    if asm { crate::asm::from_object(&object) } else { Ok(object) }
}

/// Does the optimizations that wait, for someone who looks at the module.
pub fn finish(mut m: M) {
    if m.pending == 0 {
        return;
    }
    let host = Machine::host();
    let r = options(m, &host).and_then(|mut o| {
        // Whoever reads the text must be able to run it anywhere.
        o.attrs.clear();
        o.emit = driver::Emit::Ll;
        let text = crate::print::short(m);
        let text = driver::whole_program(&[("module", &text)], &o, &|_| true, &|_| false)?;
        crate::parse::read(m.ctx, &text, m.id.bytes())
    });
    // Code made from what is printed still gets the cheap optimizations.
    m.pending = 0;
    match r {
        Ok(new) => replace(m, new),
        // The module as it was is as right as the optimized one.
        Err(e) => crate::api::error::diagnose(m.ctx, 1, &format!("not optimized: {e}")),
    }
}

/// Puts the content of `new` in `m`. Functions and variables that stay keep their address: programs hold them.
fn replace(mut m: M, new: M) {
    let list = |m: M| -> Vec<V> { [m.globals, m.funcs, m.aliases, m.ifuncs].iter().flat_map(|l| l.iter()).collect() };
    for f in m.funcs.iter() {
        module::delete_body(f);
    }
    let mut kept: Map<V, ()> = Map::default();
    for mut n in list(new) {
        let old = m.symtab.get(n.name.bytes());
        if old.is_null() || old.kind != n.kind || old.glob().args.len() != n.glob().args.len() {
            module::unlink_global(n);
            let name = n.name.bytes().to_vec();
            n.name = Name::default();
            n.glob_mut().module = m;
            module::list_of(m, n.kind).push(n);
            n.set_name(&name);
            kept.insert(n, ());
            continue;
        }
        // The new body and properties in the old object.
        let mut old = old;
        kept.insert(old, ());
        n.replace_all_uses(old);
        for (&a, &b) in n.glob().args.iter().zip(&old.glob().args) {
            let name = b.name.bytes().to_vec();
            b.set_name(b"");
            a.replace_all_uses(b);
            b.set_name(if name.is_empty() { a.name.bytes() } else { &name });
        }
        while let Some(b) = n.glob().first.some() {
            b.unlink_block();
            b.insert_block(old, V::NULL);
        }
        let ops: Vec<V> = n.operands().collect();
        n.drop_ops();
        old.drop_ops();
        old.init_ops(&ops);
        old.align = n.align;
        std::mem::swap(&mut old.mds, &mut n.mds);
        let (x, y) = (old.glob_mut(), n.glob());
        x.ty = y.ty;
        (x.linkage, x.visibility, x.unnamed, x.constant, x.dso_local) = (y.linkage, y.visibility, y.unnamed, y.constant, y.dso_local);
        if n.kind == vk::FUNC {
            x.attrs = y.attrs.clone();
            x.cc = y.cc;
        }
    }
    for g in list(m).into_iter().filter(|g| !kept.contains_key(g)) {
        module::erase_global(g);
    }
    m.named_md.retain(|n| n.name.bytes() != b"llvm.dbg.cu");
    module::dispose(new);
}

// ---- pass pipelines ----

/// LLVMRunPasses: checks the pipeline as LLVM does and remembers how much optimization it means.
pub fn request(mut m: M, f: V, passes: &str) -> Result<(), String> {
    let list = split(passes).ok_or_else(|| format!("invalid pipeline '{passes}'"))?;
    let one = !f.is_null();
    // For one function, the message tells where it was.
    let level = level_of(&list, if one { b'f' } else { b' ' })
        .map_err(|e| if one { format!("{e} in pipeline '{passes}'") } else { e })?;
    if list.iter().any(|p| p.name == "verify")
        && let Err(e) = crate::verify::module(m)
    {
        crate::api::error::fatal(&format!("Broken module found, compilation aborted!\n{e}"));
    }
    m.pending = m.pending.max(level);
    Ok(())
}

struct Pass<'a> {
    name: &'a str,
    inner: Option<Vec<Pass<'a>>>,
}

/// `a,b(c,d<e>)` as a tree; `None` when the parentheses do not match.
fn split(s: &str) -> Option<Vec<Pass<'_>>> {
    let (mut depth, mut start, mut out) = (0i32, 0, Vec::new());
    let one = |p| -> Option<Pass> {
        let p: &str = p;
        let Some(i) = p.find('(') else { return (!p.contains(')')).then_some(Pass { name: p, inner: None }) };
        Some(Pass { name: &p[..i], inner: Some(split(p[i + 1..].strip_suffix(')')?)?) })
    };
    for (i, c) in s.char_indices() {
        match c {
            '(' => depth += 1,
            ')' => depth -= 1,
            ',' if depth == 0 => {
                out.push(one(&s[start..i])?);
                start = i + 1;
            }
            _ => {}
        }
    }
    if depth != 0 {
        return None;
    }
    out.push(one(&s[start..])?);
    Some(out)
}

/// Kind of a pass ('m'odule, 'c'all graph, 'f'unction, 'l'oop) and whether it takes parameters.
fn known(name: &str) -> Option<(u8, bool)> {
    static T: OnceLock<Map<&str, (u8, bool)>> = OnceLock::new();
    let t = T.get_or_init(|| {
        let mut t = Map::default();
        for l in include_str!("tables/passes.txt").lines() {
            let (k, n) = l.split_once(' ').unwrap();
            t.entry(n).or_insert((k.as_bytes()[0], k.len() > 1));
        }
        t
    });
    t.get(name).copied()
}

/// Passes that ask for no optimization.
const NEUTRAL: [&str; 14] = [
    "verify", "print", "no-op-function", "no-op-module", "no-op-cgscc", "no-op-loop", "strip", "annotation2metadata", "lowerswitch",
    "invalidate", "require", "internalize", "strip-dead-prototypes", "name-anon-globals",
];

fn level_of(list: &[Pass], place: u8) -> Result<Pending, String> {
    let mut place = place;
    let mut level = 0;
    for (n, p) in list.iter().enumerate() {
        let (base, param) = match p.name.split_once('<') {
            Some((b, r)) => (b, r.strip_suffix('>')),
            None => (p.name, None),
        };
        if let Some(inner) = &p.inner {
            let k = match base {
                "module" => b'm',
                "cgscc" => b'c',
                "function" => b'f',
                "loop" | "loop-mssa" => b'l',
                _ => return Err(format!("unknown pipeline name '{}'", p.name)),
            };
            if n == 0 && place == b' ' {
                place = k;
            }
            level = level.max(level_of(inner, k)?);
            continue;
        }
        if matches!(base, "default" | "thinlto-pre-link" | "thinlto" | "lto-pre-link" | "lto") {
            place = b'm';
            level = level.max(match param.unwrap_or("") {
                "O0" => 0,
                "O1" => 2,
                "O2" => 3,
                "O3" => 4,
                s @ ("Os" | "Oz") => crate::api::error::fatal(&format!(
                    "The optimization level \"{s}\" is no longer supported. Use O2 in conjunction with the {} attribute instead.",
                    if s == "Os" { "optsize" } else { "minsize" }
                )),
                s => return Err(format!("invalid optimization level '{s}'")),
            });
            continue;
        }
        let k = match known(base) {
            Some((k, takes)) if takes || param.is_none() => k,
            _ if matches!(base, "require" | "invalidate") && param.is_some() => if place == b' ' { b'f' } else { place },
            _ => {
                let what = match place {
                    b'm' => "module ",
                    b'c' => "cgscc ",
                    b'f' => "function ",
                    b'l' => "loop ",
                    _ => "",
                };
                return Err(format!("unknown {what}pass {}'{}'", if what.is_empty() { "name " } else { "" }, p.name));
            }
        };
        if place == b' ' {
            place = k;
        }
        // Vectorizers and the inliner mean the full pipeline, any other the cheap one.
        level = level.max(match base {
            _ if NEUTRAL.contains(&base) => 0,
            "inline" | "slp-vectorizer" | "loop-vectorize" => 3,
            _ => 2,
        });
    }
    Ok(level)
}
