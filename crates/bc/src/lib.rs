//! Reader of LLVM bitcode (.bc), as written by LLVM 17 to 23.
//!
//! ```ignore
//! let module = zeus_bc::read(&bytes)?;            // the only module of a file
//! let file = zeus_bc::File::open(&bytes)?;        // or: several modules, threads, symbols without the bodies
//! ```
//!
//! The module level is read first (types, attributes, symbols, constants, an index of the metadata). Function bodies then only
//! need that, read-only, so several threads share them. What a body cannot number alone (signatures, TBAA) is numbered per
//! thread, then renumbered in the order of the functions: the result never depends on the number of threads.
mod bits;
mod body;
mod init;
mod debug;
mod md;
mod module;
mod symbols;
mod table;
mod tbaa;
#[cfg(test)]
mod tests;

use bits::{BlockInfo, Cursor, Entry, R, Rec, Sub, bad, truncated};
use body::{Body, Late, Worker};
use module::{Shared, Todo};
use std::sync::atomic::{AtomicUsize, Ordering};
pub use symbols::SymbolInfo;
use zeus_ir::*;

const MAGIC: [u8; 4] = [b'B', b'C', 0xC0, 0xDE];
/// Header some tools put in front: magic, version, offset, size, processor (32 bits each).
const WRAPPER: [u8; 4] = [0xDE, 0xC0, 0x17, 0x0B];

/// Does this start like bitcode, bare or in the wrapper?
pub fn is_bitcode(data: &[u8]) -> bool {
    data.starts_with(&MAGIC) || data.starts_with(&WRAPPER)
}

/// Reads the module of a file that has only one, on this thread.
pub fn read(data: &[u8]) -> Result<Module, String> {
    read_with(data, 1)
}

/// Same as [`read`], with several threads and the same result.
pub fn read_with(data: &[u8], threads: usize) -> Result<Module, String> {
    let file = File::open(data)?;
    match file.len() {
        1 => file.read(0, threads),
        n => Err(format!("{n} modules in this bitcode file, where one was expected")),
    }
}

/// A bitcode file: one module, or several put together.
pub struct File<'a> {
    /// Without the wrapper: alignment counts from there.
    data: &'a [u8],
    modules: Vec<(Sub, &'a [u8])>,
    /// Whether to read where the code comes from, when the file says it: [`Func::debug`].
    pub debug: bool,
}

impl<'a> File<'a> {
    /// Finds the modules, without decoding anything.
    pub fn open(data: &'a [u8]) -> Result<File<'a>, String> {
        File::find(data).map_err(|e| *e.0)
    }
    fn find(mut data: &'a [u8]) -> R<File<'a>> {
        if data.starts_with(&WRAPPER) {
            let word = |i: usize| data.get(4 * i..4 * i + 4).map(|b| u32::from_le_bytes(b.try_into().unwrap()) as usize);
            let (Some(at), Some(len)) = (word(2), word(3)) else { return truncated() };
            match data.get(at..).and_then(|d| d.get(..len)) {
                Some(d) => data = d,
                None => return truncated(),
            }
        }
        if !data.starts_with(&MAGIC) {
            return bad("not a bitcode file");
        }
        if data.len() > u32::MAX as usize {
            return bad("bitcode over 4 GiB is not supported");
        }
        let none = BlockInfo::default();
        let mut modules: Vec<(Sub, Option<&'a [u8]>)> = Vec::new();
        let mut cur = Cursor::new(data, 32);
        let mut rec = Rec::default();
        // Archives and some tools pad files with zeros.
        while data[cur.pos / 8..].iter().any(|&b| b != 0) {
            let mut top = bits::Block::TOP;
            let Entry::Block(sub) = cur.next(&mut top, &mut rec)? else { return truncated() };
            match sub.id {
                8 => modules.push((sub, None)),
                // Names of all the modules before it that have none yet.
                23 => {
                    let mut names: &[u8] = &[];
                    table::records(&mut cur, sub, &none, &mut rec, |code, r| {
                        if code == 1 {
                            names = &data[r.blob.0..r.blob.1];
                        }
                        Ok(())
                    })?;
                    modules.iter_mut().for_each(|m| {
                        m.1.get_or_insert(names);
                    });
                }
                _ => {}
            }
            cur.pos = sub.end;
        }
        if modules.is_empty() {
            return bad("no module in this bitcode file");
        }
        Ok(File { data, debug: false, modules: modules.into_iter().map(|(s, n)| (s, n.unwrap_or(&[]))).collect() })
    }
    /// Number of modules.
    #[allow(clippy::len_without_is_empty)]
    pub fn len(&self) -> usize {
        self.modules.len()
    }
    /// Reads module `i`. The result is the same whatever the number of threads.
    pub fn read(&self, i: usize, threads: usize) -> Result<Module, String> {
        let (sub, names) = self.modules[i];
        read_module(self.data, sub, names, threads, self.debug).map_err(|e| *e.0)
    }
    /// What module `i` defines and needs, for a linker: neither bodies, constants nor metadata are read. Local symbols are left
    /// out.
    pub fn symbols(&self, i: usize) -> Result<Vec<SymbolInfo<'a>>, String> {
        let (sub, names) = self.modules[i];
        symbols::read(self.data, sub, names).map_err(|e| *e.0)
    }
}

/// A thread is worth starting for that many bytes of bodies. (Tests want them on small files.)
const PER_THREAD: usize = if cfg!(test) { 64 } else { 32 << 10 };

fn read_module(data: &[u8], sub: Sub, names: &[u8], threads: usize, debug: bool) -> R<Module> {
    let info = module::block_info(&mut Cursor::new(data, 0), sub)?;
    let (mut ctx, mut sh, todo) = module::read(data, sub, names, &info)?;
    // Without a unit there is nothing to find.
    sh.debug = debug && sh.md.named.iter().any(|n| n.0 == b"llvm.dbg.cu");
    lower::finish_symbols(&ctx)?;
    let mut funcs = Vec::with_capacity(todo.len());
    let mut addrs = body::block_addresses(&sh, &sh.consts)?;
    if !todo.is_empty() {
        let bytes: usize = todo.iter().map(|t| (t.sub.end - t.sub.start) / 8).sum();
        let n = threads.min(bytes / PER_THREAD + 1).min(todo.len()).clamp(1, 255);
        let parts = bodies(&ctx, &sh, &todo, n)?;
        merge(&mut ctx, data, todo.len(), parts, &mut funcs, &mut addrs)?;
    }
    // Blocks named from anywhere: they must exist, and stay.
    addrs.sort_unstable();
    addrs.dedup();
    for (sym, block) in addrs {
        let SymKind::Func { body: Some(n), .. } = ctx.sym(sym).kind else { return bad("bitcode: invalid blockaddress") };
        let f: &mut Func = &mut funcs[n as usize];
        if block.0 == 0 || block.ix() >= f.blocks.len() {
            return bad("bitcode: invalid blockaddress");
        }
        f.addr_taken.push(block);
    }
    Ok(Module { ctx, funcs })
}

/// What one thread read: bodies by position in the list, and its own numbers.
struct Part {
    bodies: Vec<(u32, Body)>,
    tbaa: tbaa::Tbaa,
    new_sigs: Vec<Sig>,
    error: Option<(u32, bits::Error)>,
}

fn bodies(ctx: &Ctx, sh: &Shared, todo: &[Todo], threads: usize) -> R<Vec<Part>> {
    // The largest first, so that no thread ends long after the others.
    let mut order: Vec<u32> = (0..todo.len() as u32).collect();
    if threads > 1 {
        order.sort_by_key(|&i| std::cmp::Reverse(todo[i as usize].sub.end - todo[i as usize].sub.start));
    }
    let next = AtomicUsize::new(0);
    let work = || {
        let mut w = Worker::new(sh, ctx, todo[0].sig);
        let mut rec = Rec::default();
        let mut bodies = Vec::with_capacity(todo.len() / threads + 8);
        let mut error: Option<(u32, bits::Error)> = None;
        while let Some(&i) = order.get(next.fetch_add(1, Ordering::Relaxed)) {
            let t = &todo[i as usize];
            match w.read(t, &mut rec) {
                Ok(b) => bodies.push((i, b)),
                // The rest is read all the same, so that the error reported does not depend on the threads.
                Err(e) if error.as_ref().is_none_or(|o| i < o.0) => error = Some((i, e)),
                Err(_) => {}
            }
        }
        Part { bodies, tbaa: w.tbaa, new_sigs: w.new_sigs, error }
    };
    let mut parts: Vec<Part> = std::thread::scope(|s| {
        let others: Vec<_> = (1..threads).map(|_| s.spawn(work)).collect();
        let mut parts = vec![work()];
        parts.extend(others.into_iter().map(|t| t.join().expect("a thread of the bitcode reader panicked")));
        parts
    });
    let first = parts.iter_mut().filter_map(|p| p.error.take()).min_by_key(|e| e.0);
    match first {
        Some((i, e)) => bad(format!("{}: {e}", String::from_utf8_lossy(ctx.name(todo[i as usize].sym)))),
        None => Ok(parts),
    }
}

/// Puts bodies in order, and gives signatures and TBAA descriptors their final numbers.
fn merge(ctx: &mut Ctx, data: &[u8], n: usize, parts: Vec<Part>, funcs: &mut Vec<Func>, addrs: &mut Vec<(Sym, Block)>) -> R<()> {
    let base = ctx.sigs.len();
    let alone = parts.len() == 1;
    let mut threads = Vec::with_capacity(parts.len());
    let mut bodies = Vec::with_capacity(parts.len());
    for p in parts {
        if alone {
            // Met in the order of the functions: they already have their numbers.
            for s in p.new_sigs {
                ctx.sig(s);
            }
            threads.push((Vec::new(), tbaa::Final::new(p.tbaa)));
        } else {
            threads.push((p.new_sigs.into_iter().map(|s| (Some(s), SigId(0))).collect(), tbaa::Final::new(p.tbaa)));
        }
        bodies.push(p.bodies);
    }
    // Which thread has each function. Each has its own in increasing order.
    let mut who = vec![0u8; n];
    for (t, list) in bodies.iter_mut().enumerate().filter(|_| !alone) {
        list.sort_unstable_by_key(|b| b.0);
        list.iter().for_each(|b| who[b.0 as usize] = t as u8);
    }
    let mut bodies: Vec<_> = bodies.into_iter().map(|b| b.into_iter()).collect();
    let mut tags = tbaa::Merger::default();
    for t in who {
        let Some((_, Body { mut f, late, addrs: a })) = bodies[t as usize].next() else { return truncated() };
        let (sigs, tbaa) = &mut threads[t as usize];
        for u in late {
            let id = match u {
                Late::Array(v, n) => {
                    let elem = Ty(f.inst(v).c);
                    f.inst_mut(v).c = ctx.types.array(elem, n).0;
                    continue;
                }
                _ if alone => continue,
                Late::Call(v) => &mut f.inst_mut(v).c,
                Late::Asm(n) => &mut f.asms[n as usize].sig.0,
            };
            let (new, known) = &mut sigs[*id as usize - base];
            if let Some(s) = new.take() {
                *known = ctx.sig(s);
            }
            *id = known.0;
        }
        for a in f.alias.iter_mut().filter(|a| a.tbaa != 0) {
            a.tbaa = tags.tag(ctx, data, tbaa, a.tbaa);
        }
        addrs.extend(a);
        funcs.push(f);
    }
    Ok(())
}
