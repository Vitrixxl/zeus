//! From text or bitcode to the graph.
use crate::graph::*;

pub fn read(c: C, data: &[u8], name: &[u8]) -> Result<M, String> {
    if !zeus_bc::is_bitcode(data) {
        return crate::parse::read(c, data, name);
    }
    crate::bitcode::read(c, data, name)
}
