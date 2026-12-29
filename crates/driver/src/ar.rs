//! Unix archives (`.a`, `.rlib`), thin ones included.
use std::path::Path;

pub struct Member<'a> {
    pub name: String,
    pub data: std::borrow::Cow<'a, [u8]>,
}

pub fn is_archive(b: &[u8]) -> bool {
    b.starts_with(b"!<arch>\n") || b.starts_with(b"!<thin>\n")
}

pub fn read<'a>(b: &'a [u8], path: &Path) -> Result<Vec<Member<'a>>, String> {
    let thin = b.starts_with(b"!<thin>\n");
    let bad = || format!("{}: malformed archive", path.display());
    let mut at = 8;
    let mut long_names: &[u8] = &[];
    let mut out = Vec::new();
    while at + 60 <= b.len() {
        let h = &b[at..at + 60];
        let size: usize = std::str::from_utf8(&h[48..58]).ok().and_then(|s| s.trim().parse().ok()).ok_or_else(bad)?;
        let field = std::str::from_utf8(&h[..16]).map_err(|_| bad())?.trim_end();
        at += 60;
        let special = matches!(field, "/" | "//" | "/SYM64/" | "__.SYMDEF");
        let body = if thin && !special { &[][..] } else { b.get(at..at + size).ok_or_else(bad)? };
        at = (at + body.len()).next_multiple_of(2);
        if special {
            if field == "//" {
                long_names = body;
            }
            continue;
        }
        let (name, body) = if let Some(len) = field.strip_prefix("#1/") {
            // BSD: the name comes first in the data.
            let (n, d) = len.parse().ok().and_then(|n| body.split_at_checked(n)).ok_or_else(bad)?;
            (n.split(|&c| c == 0).next().unwrap_or_default(), d)
        } else if let Some(off) = field.strip_prefix('/') {
            let s = off.parse().ok().and_then(|o: usize| long_names.get(o..)).ok_or_else(bad)?;
            (s.split(|&c| c == b'\n').next().unwrap_or_default(), body)
        } else {
            (field.as_bytes(), body)
        };
        let name = String::from_utf8_lossy(name).trim_end_matches('/').to_string();
        let data = if thin {
            let file = path.parent().unwrap_or(Path::new("")).join(&name);
            std::fs::read(&file).map_err(|e| format!("{}: {e}", file.display()))?.into()
        } else {
            body.into()
        };
        out.push(Member { name, data });
    }
    Ok(out)
}

/// An archive with a symbol index, `members` being (name, contents, symbols defined).
pub fn write(members: &[(&str, &[u8], Vec<&[u8]>)]) -> Vec<u8> {
    let header = |name: &str, size: usize| format!("{name:<16}{:<12}{:<6}{:<6}{:<8}{size:<10}`\n", 0, 0, 0, 644);
    let mut names = String::new();
    let fields: Vec<String> = members
        .iter()
        .map(|(n, ..)| {
            if n.len() < 16 {
                return format!("{n}/");
            }
            names += n;
            names += "/\n";
            format!("/{}", names.len() - n.len() - 2)
        })
        .collect();
    let symbols: usize = members.iter().map(|m| m.2.len()).sum();
    let index_size = 8 + 8 * symbols + members.iter().flat_map(|m| &m.2).map(|s| s.len() + 1).sum::<usize>();
    let padded = |n: usize| n.next_multiple_of(2);
    let mut at = 8 + 60 + padded(index_size) + if names.is_empty() { 0 } else { 60 + padded(names.len()) };
    let mut index = (symbols as u64).to_be_bytes().to_vec();
    for (_, data, syms) in members {
        for _ in syms {
            index.extend((at as u64).to_be_bytes());
        }
        at += 60 + padded(data.len());
    }
    for s in members.iter().flat_map(|m| &m.2) {
        index.extend(*s);
        index.push(0);
    }
    let mut out = b"!<arch>\n".to_vec();
    let mut add = |field: &str, data: &[u8]| {
        out.extend(header(field, data.len()).as_bytes());
        out.extend(data);
        if data.len() % 2 != 0 {
            out.push(b'\n');
        }
    };
    add("/SYM64/", &index);
    if !names.is_empty() {
        add("//", names.as_bytes());
    }
    for (field, (_, data, _)) in fields.iter().zip(members) {
        add(field, data);
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn round_trip() {
        let long = "a_name_longer_than_sixteen_bytes.o";
        let a = write(&[("x.o", b"abc", vec![b"f", b"g"]), (long, b"defg", vec![b"h"])]);
        let m = read(&a, Path::new("t.a")).unwrap();
        assert_eq!((m.len(), &m[0].name[..], &m[0].data[..]), (2, "x.o", &b"abc"[..]));
        assert_eq!((&m[1].name[..], &m[1].data[..]), (long, &b"defg"[..]));
    }
}
