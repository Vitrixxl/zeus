//! What `-c` was told that only the link can do, kept in the object: builds give `-fprofile-use` to the compilation of files alone.
//!
//! The object is bitcode in LLVM's own wrapper (a header that says where the bitcode is), which every tool of LLVM reads, with our words after it.
const WRAPPER: u32 = 0x0b17_c0de;
const HEADER: usize = 20;
const MARK: &[u8] = b"ZEUS-NOTE ";

fn word(data: &[u8], i: usize) -> Option<u32> {
    Some(u32::from_le_bytes(data.get(4 * i..4 * i + 4)?.try_into().ok()?))
}

/// Bitcode with a list of options for the link.
pub fn add(bitcode: &[u8], options: &[String]) -> Vec<u8> {
    let mut out = Vec::with_capacity(bitcode.len() + 64);
    // Version, place and size of the bitcode, processor (x86-64, as Mach-O numbers it).
    for w in [WRAPPER, 0, HEADER as u32, bitcode.len() as u32, 0x0100_0007] {
        out.extend(w.to_le_bytes());
    }
    out.extend(bitcode);
    out.extend(MARK);
    out.extend(options.join("\n").as_bytes());
    out.push(0);
    // LLVM wants whole words.
    out.resize(out.len().next_multiple_of(4), 0);
    out
}

/// The options in an object.
pub fn read(data: &[u8]) -> Vec<String> {
    let notes = || {
        if word(data, 0)? != WRAPPER {
            return None;
        }
        let end = (word(data, 2)? as usize).checked_add(word(data, 3)? as usize)?;
        let text = data.get(end..)?.strip_prefix(MARK)?;
        std::str::from_utf8(&text[..text.iter().position(|&c| c == 0)?]).ok()
    };
    notes().map(|t| t.lines().map(String::from).collect()).unwrap_or_default()
}

#[cfg(test)]
mod tests {
    #[test]
    fn round_trip() {
        let options = vec!["--profile=/a b/x.prof".to_string(), "--other".into()];
        let data = super::add(b"BC\xc0\xde....", &options);
        assert_eq!(super::read(&data), options);
        assert!(super::read(b"BC\xc0\xde....").is_empty() && super::read(&data[..20]).is_empty());
    }
}
