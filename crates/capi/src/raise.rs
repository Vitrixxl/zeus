//! From text or bitcode to the graph.
use crate::graph::*;

/// Text is read as it is. Bitcode goes through `zeus_bc`: names of local values and struct types are lost on the way.
pub fn read(c: C, data: &[u8], name: &[u8]) -> Result<M, String> {
    if !zeus_bc::is_bitcode(data) {
        return crate::parse::read(c, data, name);
    }
    let m = zeus_bc::read(data)?;
    let mut g = crate::parse::read(c, zeus_ir::print(&m).as_bytes(), name)?;
    g.id = Name::new(name);
    Ok(g)
}
