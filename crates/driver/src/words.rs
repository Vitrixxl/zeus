//! Names of the program that only the text of its assembly speaks of: `asm("paddw five(%rip), %mm0")`. A compiler that makes a real object of
//! each file has nothing to do: the assembler finds them. Here the whole program must be told, or they are removed, renamed, or never linked in.
use zeus_ir::Module;
use zeus_ir::util::{Map, Set};

fn is_name(c: u8, first: bool) -> bool {
    c.is_ascii_alphabetic() || matches!(c, b'_' | b'.') || !first && (c.is_ascii_digit() || matches!(c, b'$' | b'@'))
}

/// Calls `f` with the place of each word that can be the name of a symbol: not an instruction or a directive, which starts its statement, nor a
/// register or an operand.
fn words(text: &[u8], mut f: impl FnMut(usize, usize)) {
    let (mut i, mut start) = (0, true);
    while i < text.len() {
        let c = text[i];
        match c {
            b'\n' | b';' => start = true,
            b'#' if start => {
                while i < text.len() && text[i] != b'\n' {
                    i += 1;
                }
                continue;
            }
            b'"' => {
                i += 1;
                while i < text.len() && text[i] != b'"' {
                    i += 1 + (text[i] == b'\\') as usize;
                }
            }
            // `%rax`, and LLVM's operands: `$0`, `${1:P}`; `$$` is a dollar.
            b'%' | b'$' if text.get(i + 1) != Some(&b'$') => {
                i += 1;
                if text.get(i) == Some(&b'{') {
                    while i < text.len() && text[i] != b'}' {
                        i += 1;
                    }
                } else if c == b'%' || text.get(i).is_some_and(u8::is_ascii_digit) {
                    while text.get(i).is_some_and(u8::is_ascii_alphanumeric) {
                        i += 1;
                    }
                }
                start = false;
                continue;
            }
            b'$' => i += 1,
            _ if is_name(c, true) => {
                let from = i;
                while text.get(i).is_some_and(|&c| is_name(c, false)) {
                    i += 1;
                }
                // What follows the `@` is how to refer to it, or its version.
                let end = text[from..i].iter().position(|&c| c == b'@').map_or(i, |n| from + n);
                if text.get(i) == Some(&b':') {
                    // A label, then a statement.
                    i += 1;
                    start = true;
                } else if !std::mem::take(&mut start) {
                    f(from, end);
                }
                continue;
            }
            // Numbers, with the letters in them.
            b'0'..=b'9' => {
                while text.get(i).is_some_and(u8::is_ascii_alphanumeric) {
                    i += 1;
                }
                if text.get(i) != Some(&b':') {
                    start = false;
                }
                continue;
            }
            _ => {}
        }
        i += 1;
    }
}

/// Every such word of a module.
pub fn of(m: &Module, out: &mut Set<Vec<u8>>) {
    let mut add = |t: &[u8]| {
        words(t, |a, b| {
            if !out.contains(&t[a..b]) {
                out.insert(t[a..b].to_vec());
            }
        })
    };
    add(&m.ctx.module_asm);
    m.funcs.iter().flat_map(|f| &f.asms).for_each(|a| add(&a.template));
}

/// Two files may each have their own `static` of one name, and speak of it in their assembly. Together in one object, only one can keep the name:
/// the others get a new one, in the text too.
pub fn rename_locals(modules: &mut [Module]) {
    if modules.len() < 2 {
        return;
    }
    let mut spoken: Vec<Set<Vec<u8>>> = Vec::new();
    for m in modules.iter() {
        let mut s = Set::default();
        of(m, &mut s);
        spoken.push(s);
    }
    if spoken.iter().all(|s| s.is_empty()) {
        return;
    }
    // In how many modules a name is that of a symbol.
    let mut times: Map<Vec<u8>, u32> = Map::default();
    for m in modules.iter() {
        let mut here: Set<&[u8]> = Set::default();
        for s in &m.ctx.syms {
            let name = m.ctx.bytes(s.name);
            if spoken.iter().any(|w| w.contains(name)) && here.insert(name) {
                *times.entry(name.to_vec()).or_default() += 1;
            }
        }
    }
    for (k, m) in modules.iter_mut().enumerate() {
        let mut new: Map<Vec<u8>, Vec<u8>> = Map::default();
        for i in 0..m.ctx.syms.len() {
            let s = &m.ctx.syms[i];
            let name = m.ctx.bytes(s.name);
            if s.linkage.is_local() && !s.is_decl() && spoken[k].contains(name) && times.get(name).is_some_and(|&n| n > 1) {
                let to = [name, format!(".zeus{k}").as_bytes()].concat();
                new.insert(name.to_vec(), to.clone());
                m.ctx.syms[i].name = m.ctx.str(&to);
            }
        }
        if new.is_empty() {
            continue;
        }
        let change = |t: &[u8]| {
            let (mut out, mut from) = (Vec::with_capacity(t.len()), 0);
            words(t, |a, b| {
                if let Some(to) = new.get(&t[a..b]) {
                    out.extend_from_slice(&t[from..a]);
                    out.extend_from_slice(to);
                    from = b;
                }
            });
            out.extend_from_slice(&t[from..]);
            out
        };
        for a in m.funcs.iter_mut().flat_map(|f| &mut f.asms) {
            a.template = change(&a.template).into();
        }
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn words() {
        let text = b"paddw five(%rip), %mm0; 1: call f@PLT\n\tmovq $$six, ${0:q}\n x: .quad tab+8, 0x1f # no\n#no no\njmp 1b; lea .Lt(,%rax,4), $1";
        let mut out = Vec::new();
        super::words(text, |a, b| out.push(std::str::from_utf8(&text[a..b]).unwrap()));
        assert_eq!(out, ["five", "f", "six", "tab", "no", ".Lt"]);
    }
}
