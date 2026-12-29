//! From the graph to code: the one place that knows the other crates. The order of the passes is the driver's.
use crate::api::target::Machine;
use crate::finish::Waiting;
use crate::graph::*;
use std::sync::OnceLock;
use zeus_ir::util::Map;

#[allow(dead_code)]
#[path = "../../driver/src/pipeline.rs"]
mod driver;

/// Few functions: starting threads would take longer than compiling.
const ALONE: usize = 16;

fn options(m: M, t: &Machine) -> Result<driver::Options, String> {
    let triple = if m.triple.is_empty() { t.triple.as_bytes() } else { m.triple.bytes() };
    crate::api::target::check_triple(triple)?;
    let target = t.target();
    let attrs: Vec<String> = target.feat.names().map(|n| format!("+{n}")).collect();
    let level = match m.level {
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
    let text = crate::print::short(m, false);
    let object = driver::whole_program(&[("module", &text)], &o, &|_| true, &|_| false)?;
    if asm { crate::asm::from_object(&object) } else { Ok(object) }
}

/// The optimized form of a text of ours, as text.
pub fn optimize(m: M, text: &[u8]) -> Result<Vec<u8>, String> {
    let mut o = options(m, &Machine::host())?;
    // Whoever reads the result must be able to run it anywhere.
    o.attrs.clear();
    o.emit = driver::Emit::Ll;
    driver::whole_program(&[("module", text)], &o, &|_| true, &|_| false)
}

// ---- pass pipelines ----

/// LLVMRunPasses: checks the pipeline as LLVM does and remembers how much optimization it means.
///
/// Nothing is done at once: optimizing when code is made spares a trip back to the graph. Who looks at the module first gets
/// it optimized ([`crate::finish`]).
pub fn request(mut m: M, mut f: V, passes: &str) -> Result<(), String> {
    let list = split(passes).ok_or_else(|| format!("invalid pipeline '{passes}'"))?;
    let one = !f.is_null();
    // For one function, the message tells where it was.
    let mut whole = false;
    let level = level_of(&list, if one { b'f' } else { b' ' }, &mut whole)
        .map_err(|e| if one { format!("{e} in pipeline '{passes}'") } else { e })?;
    if list.iter().any(|p| p.name == "verify")
        && let Err(e) = crate::verify::module(m)
    {
        crate::api::error::fatal(&format!("Broken module found, compilation aborted!\n{e}"));
    }
    m.level = m.level.max(level);
    if level > 0 {
        let wait = if whole { Waiting::Module } else { Waiting::Functions };
        if one { f.glob_mut().waiting = true } else { m.waiting = m.waiting.max(wait) }
    }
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

/// 0 for nothing, else 1 + the level. `whole`: a pass may touch more than the insides of functions.
fn level_of(list: &[Pass], place: u8, whole: &mut bool) -> Result<u8, String> {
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
            level = level.max(level_of(inner, k, whole)?);
            continue;
        }
        if matches!(base, "default" | "thinlto-pre-link" | "thinlto" | "lto-pre-link" | "lto") {
            place = b'm';
            *whole = true;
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
        *whole |= matches!(k, b'm' | b'c');
        // Vectorizers and the inliner mean the full pipeline, any other the cheap one.
        level = level.max(match base {
            _ if NEUTRAL.contains(&base) => 0,
            "inline" | "slp-vectorizer" | "loop-vectorize" => 3,
            _ => 2,
        });
    }
    Ok(level)
}
