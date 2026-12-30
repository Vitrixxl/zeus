//! Lines, files and functions of the source, from the debug metadata of clang, rustc and the others. Only what [`zeus_ir::Debug`] holds is decoded, and
//! only for the functions whose instructions have places.
use crate::bits::{R, Rec};
use crate::body::Worker;
use crate::md::MdBlock;
use std::sync::Arc;
use zeus_ir::util::Map;
use zeus_ir::*;

const LOCATION: u32 = 7;
const FILE: u32 = 16;
const COMPILE_UNIT: u32 = 20;
const SUBPROGRAM: u32 = 21;
const LEXICAL_BLOCK: u32 = 22;
const LEXICAL_BLOCK_FILE: u32 = 23;
/// Scopes in scopes, calls in calls: more than that is a loop in a broken file.
const DEPTH: u32 = 500;
const NONE: u32 = u32::MAX;

#[derive(Default)]
pub(crate) struct Reader {
    /// By id in the file. Those of the module stay from one function to the next.
    files: Map<u32, Arc<SrcFile>>,
    units: Map<u32, Arc<SrcUnit>>,
    funcs: Map<u32, Arc<SrcFunc>>,
    /// Of this function: the subprogram a scope belongs to and its file (in `list`), by id.
    scopes: Map<u32, (u32, u16)>,
    /// (subprogram, place of the call): in `debug.scopes`.
    copies: Map<(u32, u32), u32>,
    /// Places by id of the location, for those of calls.
    calls: Map<u32, u32>,
    list: Vec<Arc<SrcFile>>,
    places: Vec<Place>,
    known: Vec<Scope>,
    of: Vec<u32>,
    last: u32,
    rec: Rec,
}

impl Reader {
    fn clear(&mut self, first: u32) {
        // Numbers past those of the module mean something else in each function.
        self.files.retain(|&k, _| k < first);
        self.units.retain(|&k, _| k < first);
        self.funcs.retain(|&k, _| k < first);
        self.scopes.clear();
        self.copies.clear();
        self.calls.clear();
        self.list.clear();
        self.places.clear();
        self.known.clear();
        self.of.clear();
        self.last = 0;
    }
}

impl<'i> Worker<'_, '_, 'i> {
    fn md_of(&self, id: u32) -> &MdBlock<'i> {
        if id < self.sh.md.len() { &self.sh.md } else { &self.md }
    }
    /// The fields of a node, `None` when it is not one of these kinds.
    fn fields(&mut self, id: u32, kinds: &[u32]) -> R<Option<(u32, Vec<u64>)>> {
        let mut rec = std::mem::take(&mut self.places.rec);
        let code = self.md_of(id).record(self.sh.data, id, &mut rec);
        let r = code.map(|c| c.filter(|c| kinds.contains(c)).map(|c| (c, rec.iter().copied().collect())));
        self.places.rec = rec;
        r
    }
    /// The string of a field: 0, or 1 + its id.
    fn text(&self, field: u64) -> Box<[u8]> {
        let id = (field as u32).wrapping_sub(1);
        if field == 0 { Box::default() } else { self.md_of(id).string(self.sh.data, id).unwrap_or_default().into() }
    }
    fn file(&mut self, field: u64) -> R<Arc<SrcFile>> {
        let id = (field as u32).wrapping_sub(1);
        if let Some(f) = self.places.files.get(&id) {
            return Ok(f.clone());
        }
        let f = match field {
            0 => None,
            _ => self.fields(id, &[FILE])?,
        };
        let at = |n: usize| f.as_ref().and_then(|f| f.1.get(n)).copied().unwrap_or(0);
        let f = Arc::new(SrcFile { name: self.text(at(1)), dir: self.text(at(2)) });
        self.places.files.insert(id, f.clone());
        Ok(f)
    }
    fn unit(&mut self, field: u64) -> R<Arc<SrcUnit>> {
        let id = (field as u32).wrapping_sub(1);
        if let Some(u) = self.places.units.get(&id) {
            return Ok(u.clone());
        }
        let u = if field == 0 { None } else { self.fields(id, &[COMPILE_UNIT])? };
        let at = |n: usize| u.as_ref().and_then(|u| u.1.get(n)).copied().unwrap_or(0);
        let u = Arc::new(SrcUnit { language: at(1) as u16, file: self.file(at(2))? });
        self.places.units.insert(id, u.clone());
        Ok(u)
    }
    fn source_func(&mut self, id: u32) -> R<Option<Arc<SrcFunc>>> {
        if let Some(f) = self.places.funcs.get(&id) {
            return Ok(Some(f.clone()));
        }
        let Some((_, r)) = self.fields(id, &[SUBPROGRAM])? else { return Ok(None) };
        let at = |n: usize| r.get(n).copied().unwrap_or(0);
        let f = Arc::new(SrcFunc { name: self.text(at(2)), linkage: self.text(at(3)), file: self.file(at(4))?, line: at(5) as u32, unit: self.unit(at(12))? });
        self.places.funcs.insert(id, f.clone());
        Ok(Some(f))
    }
    /// The subprogram around a scope (NONE if there is none), and the file of that scope.
    fn scope(&mut self, id: u32, depth: u32) -> R<(u32, u16)> {
        if let Some(&s) = self.places.scopes.get(&id) {
            return Ok(s);
        }
        let s = match self.fields(id, &[SUBPROGRAM, LEXICAL_BLOCK, LEXICAL_BLOCK_FILE])? {
            Some((SUBPROGRAM, r)) => (id, self.file_number(r.get(4).copied().unwrap_or(0))?),
            Some((_, r)) if r.len() > 2 && r[1] != 0 && depth < DEPTH => {
                let around = self.scope(r[1] as u32 - 1, depth + 1)?;
                (around.0, if r[2] == 0 { around.1 } else { self.file_number(r[2])? })
            }
            _ => (NONE, 0),
        };
        self.places.scopes.insert(id, s);
        Ok(s)
    }
    fn file_number(&mut self, field: u64) -> R<u16> {
        let f = self.file(field)?;
        let list = &mut self.places.list;
        let at = list.iter().position(|x| Arc::ptr_eq(x, &f)).unwrap_or_else(|| {
            list.push(f);
            list.len() - 1
        });
        Ok(at.min(u16::MAX as usize) as u16)
    }
    /// The number of a place: 0 when it means nothing.
    fn src_place(&mut self, line: u64, column: u64, scope: u64, call: u64, depth: u32) -> R<u32> {
        if scope == 0 || depth > DEPTH {
            return Ok(0);
        }
        let (func, file) = self.scope(scope as u32 - 1, 0)?;
        if func == NONE {
            return Ok(0);
        }
        let call = if call == 0 { 0 } else { self.src_call(call as u32 - 1, depth + 1)? };
        let scope = match self.places.copies.get(&(func, call)) {
            Some(&s) => s,
            None => {
                let Some(f) = self.source_func(func)? else { return Ok(0) };
                self.places.known.push(Scope { func: f, call });
                let s = self.places.known.len() as u32 - 1;
                self.places.copies.insert((func, call), s);
                s
            }
        };
        let p = Place { line: line as u32, column: column.min(u16::MAX as u64) as u16, file, scope };
        if self.places.places.last() != Some(&p) {
            self.places.places.push(p);
        }
        Ok(self.places.places.len() as u32)
    }
    /// The place of a call that was replaced by the function called, by id.
    fn src_call(&mut self, id: u32, depth: u32) -> R<u32> {
        if let Some(&p) = self.places.calls.get(&id) {
            return Ok(p);
        }
        let p = match self.fields(id, &[LOCATION])? {
            Some((_, r)) if r.len() >= 5 => self.src_place(r[1], r[2], r[3] + 1, r[4], depth)?,
            _ => 0,
        };
        self.places.calls.insert(id, p);
        Ok(p)
    }
    /// DEBUG_LOC: [line, column, scope, place of the call...], for the instruction before; DEBUG_LOC_AGAIN: as the one before.
    pub(crate) fn debug_loc(&mut self, r: Option<&[u64]>) -> R<()> {
        if !self.sh.debug {
            return Ok(());
        }
        if let Some(r) = r {
            let at = |n: usize| r.get(n).copied().unwrap_or(0);
            self.places.last = self.src_place(at(0), at(1), at(2), at(3), 0)?;
        }
        let p = self.places.last;
        // All that this record of the file became, and the place that was kept for it.
        let new = self.func().insts.len();
        let from = self.mark.min(new);
        let of = &mut self.places.of;
        of.resize(new, 0);
        of[from..].fill(p);
        if let Some(v) = self.insts.last().filter(|v| v.is_some()) {
            of[v.ix()] = p;
        }
        Ok(())
    }
    /// Before each function.
    pub(crate) fn no_places(&mut self) {
        if self.sh.debug {
            self.places.clear(self.sh.md.len());
        }
    }
    /// After it. `own`: id of its subprogram.
    pub(crate) fn finish_places(&mut self) -> R<()> {
        let own = match self.own_places.take() {
            Some(id) if self.sh.debug && !self.places.places.is_empty() => id,
            _ => return Ok(()),
        };
        let Some(func) = self.source_func(own)? else { return Ok(()) };
        // The function itself comes first.
        let mine = self.places.copies.get(&(own, 0)).copied();
        let d = &mut self.places;
        let to = match mine {
            Some(m) => m,
            None => {
                d.known.push(Scope { func, call: 0 });
                d.known.len() as u32 - 1
            }
        };
        d.known.swap(0, to as usize);
        for p in &mut d.places {
            p.scope = if p.scope == to { 0 } else if p.scope == 0 { to } else { p.scope };
        }
        let made = Some(Box::new(Debug::new(std::mem::take(&mut d.places), std::mem::take(&mut d.known), std::mem::take(&mut d.list), std::mem::take(&mut d.of))));
        self.func().debug = made;
        Ok(())
    }
}
