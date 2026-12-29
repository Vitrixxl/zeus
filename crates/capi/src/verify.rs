//! LLVM's verifier: the same rules in the same order, with the same messages, for what a front end can get wrong.
use crate::graph::*;
use crate::print::Printer;
use crate::types::*;
use zeus_ir::util::Map;

/// Stops checking this item, as LLVM's `Check` does.
macro_rules! check {
    ($s:ident, $ok:expr, $msg:expr $(, $v:expr)*) => {
        if !$ok {
            $s.fail($msg.as_ref());
            $($v.show($s);)*
            return;
        }
    };
}

struct Verifier {
    out: Vec<u8>,
    /// Names and numbers, made at the first message: a correct module costs nothing.
    printer: Option<Printer>,
    module: M,
    func: V,
    named: V,
    dom: Dom,
}

trait Show {
    fn show(&self, s: &mut Verifier);
}
impl Show for V {
    fn show(&self, s: &mut Verifier) {
        let f = s.func;
        let named = std::mem::replace(&mut s.named, f);
        let m = s.module;
        let p = s.printer.get_or_insert_with(|| Printer::for_module(m));
        if named != f && !f.is_null() {
            p.function(f);
        }
        p.out.clear();
        if self.is_inst() { p.inst(*self) } else { p.operand(*self, true) }
        p.out.push(b'\n');
        s.out.append(&mut p.out);
    }
}
impl Show for T {
    fn show(&self, s: &mut Verifier) {
        let m = s.module;
        let p = s.printer.get_or_insert_with(|| Printer::for_module(m));
        p.out.clear();
        p.out.push(b' ');
        p.ty(*self);
        s.out.append(&mut p.out);
    }
}

/// Immediate dominators of a function's reachable blocks.
#[derive(Default)]
struct Dom {
    /// Position in reverse postorder.
    order: Map<V, u32>,
    idom: Vec<u32>,
}

impl Dom {
    fn new(f: V) -> Dom {
        let mut post = Vec::new();
        let mut seen: Map<V, ()> = Map::default();
        let mut stack = vec![(f.glob().first, 0)];
        seen.insert(f.glob().first, ());
        while let Some((b, i)) = stack.last_mut() {
            let t = b.terminator();
            if !t.is_null() && *i < t.nsuccs() {
                let s = t.succ(*i);
                *i += 1;
                if s.kind == vk::BLOCK && seen.insert(s, ()).is_none() {
                    stack.push((s, 0));
                }
            } else {
                post.push(*b);
                stack.pop();
            }
        }
        post.reverse();
        let order: Map<V, u32> = post.iter().enumerate().map(|(i, &b)| (b, i as u32)).collect();
        let preds: Vec<Vec<u32>> = post.iter().map(|b| b.preds().filter_map(|p| order.get(&p).copied()).collect()).collect();
        const NONE: u32 = u32::MAX;
        let mut idom = vec![NONE; post.len()];
        idom[0] = 0;
        loop {
            let mut changed = false;
            for b in 1..post.len() {
                let mut new = NONE;
                for &p in preds[b].iter().filter(|&&p| idom[p as usize] != NONE) {
                    if new == NONE {
                        new = p;
                        continue;
                    }
                    let (mut x, mut y) = (p, new);
                    while x != y {
                        while x > y {
                            x = idom[x as usize];
                        }
                        while y > x {
                            y = idom[y as usize];
                        }
                    }
                    new = x;
                }
                if idom[b] != new {
                    idom[b] = new;
                    changed = true;
                }
            }
            if !changed {
                return Dom { order, idom };
            }
        }
    }
    fn reachable(&self, b: V) -> bool {
        self.order.contains_key(&b)
    }
    /// Everything dominates an unreachable block.
    fn dominates(&self, a: V, b: V) -> bool {
        let Some(&b) = self.order.get(&b) else { return true };
        let Some(&a) = self.order.get(&a) else { return false };
        let mut x = b;
        while x > a {
            x = self.idom[x as usize];
        }
        x == a
    }
}

pub fn module(m: M) -> Result<(), String> {
    let mut s = Verifier::new(m);
    for f in m.funcs.iter() {
        s.function(f);
    }
    s.func = V::NULL;
    for g in m.globals.iter() {
        s.variable(g);
    }
    for a in m.aliases.iter() {
        s.alias(a);
    }
    s.end()
}
pub fn function(f: V) -> Result<(), String> {
    let mut s = Verifier::new(f.glob().module);
    s.function(f);
    s.end()
}

fn both_vectors(a: T, b: T) -> bool {
    a.is_vec() == b.is_vec()
}
fn same_lanes(a: T, b: T) -> bool {
    !a.is_vec() || !b.is_vec() || a.n == b.n && a.kind == b.kind
}

impl Verifier {
    fn new(module: M) -> Verifier {
        Verifier { out: Vec::new(), printer: None, module, func: V::NULL, named: V::NULL, dom: Dom::default() }
    }
    fn end(self) -> Result<(), String> {
        if self.out.is_empty() { Ok(()) } else { Err(String::from_utf8_lossy(&self.out).into_owned()) }
    }
    fn fail(&mut self, msg: &str) {
        self.out.extend_from_slice(msg.as_bytes());
        self.out.push(b'\n');
    }

    // ---- globals ----

    fn global(&mut self, g: V) {
        let x = g.glob();
        let decl = crate::module::is_decl(g);
        check!(self, !decl || matches!(x.linkage, 0 | 12), "Global is external, but doesn't have external or weak linkage!", g);
        check!(self, x.linkage != 7 || g.kind == vk::GLOBAL, "Only global variables can have appending linkage!", g);
        if x.linkage == 7 {
            check!(self, x.ty.kind == tk::ARRAY, "Only global arrays can have appending linkage!", g);
        }
        check!(self, !decl || x.comdat.is_null(), "Declaration may not be in a Comdat!", g);
        check!(self, !matches!(x.linkage, 8 | 9) || x.visibility == 0, "GlobalValue with local linkage must have default visibility!", g);
    }
    fn variable(&mut self, g: V) {
        let x = g.glob();
        if g.nops > 0 {
            check!(self, g.operand(0).ty == x.ty, "Global variable initializer type does not match global variable type!", g);
            check!(self, x.ty.is_sized(), "Global variable initializer must be sized", g);
            if x.linkage == 14 {
                check!(self, crate::consts::is_null(g.operand(0)), "'common' global must have a zero initializer!", g);
                check!(self, !x.constant, "'common' global may not be marked constant!", g);
                check!(self, x.comdat.is_null(), "'common' global may not be in a Comdat!", g);
            }
        }
        self.global(g);
    }
    fn alias(&mut self, g: V) {
        check!(self, !matches!(g.glob().linkage, 1 | 7 | 12 | 14), "Alias should have private, internal, linkonce, weak, linkonce_odr, weak_odr, external, or available_externally linkage!", g);
        let t = g.operand(0);
        check!(self, !t.is_null(), "Aliasee cannot be NULL!", g);
        check!(self, t.ty == g.ty, "Alias and aliasee types should match!", g);
        self.global(g);
    }

    // ---- functions ----

    fn function(&mut self, f: V) {
        self.func = f;
        for b in f.blocks() {
            if b.terminator().is_null() {
                let n = crate::api::text(f.name.bytes());
                self.fail(&format!("Basic Block in function '{n}' does not have terminator!"));
                b.show(self);
                return;
            }
        }
        if !f.glob().first.is_null() {
            self.dom = Dom::new(f);
        }
        self.head(f);
        for b in f.blocks() {
            self.block(b);
            let mut before = Map::default();
            for (n, i) in b.insts().enumerate() {
                self.inst(i, &before);
                before.insert(i, n);
            }
        }
    }
    fn head(&mut self, f: V) {
        let start = self.out.len();
        self.global(f);
        if self.out.len() != start {
            return;
        }
        let t = f.glob().ty;
        let name = f.name.bytes();
        for &a in &f.glob().args {
            let meta = a.ty.kind == tk::METADATA && name.starts_with(b"llvm.");
            check!(self, a.ty.is_first_class() || meta, "Function arguments must have first-class types!", a);
        }
        let r = t.ret();
        check!(self, r.is_first_class() || r.is_void(), "Functions cannot return aggregate values!", f);
        if f.glob().intrinsic != 0
            && let Some(e) = crate::intrin::get(f.glob().intrinsic).and_then(|i| i.mismatch(f))
        {
            check!(self, false, e, f);
        }
        let e = f.glob().first;
        if e.is_null() {
            return;
        }
        check!(self, !name.starts_with(b"llvm."), "llvm intrinsics cannot be defined!", f);
        check!(self, e.preds().next().is_none(), "Entry block to function must not have predecessors!", e);
    }
    fn block(&mut self, b: V) {
        if !b.first_inst().is_op(op::PHI) {
            return;
        }
        let mut preds: Vec<V> = b.preds().collect();
        preds.sort();
        for p in b.insts().take_while(|i| i.op == op::PHI) {
            check!(self, p.nops as usize == preds.len(),
                "PHINode should have one entry for each predecessor of its parent basic block!", p);
            let mut l: Vec<(V, V)> = p.incoming().iter().copied().zip(p.operands()).collect();
            l.sort();
            for i in 0..l.len() {
                check!(self, i == 0 || l[i].0 != l[i - 1].0 || l[i].1 == l[i - 1].1,
                    "PHI node has multiple entries for the same basic block with different incoming values!", p, l[i].0, l[i].1, l[i - 1].1);
                check!(self, l[i].0 == preds[i], "PHI node entries do not match predecessors!", p, l[i].0, preds[i]);
            }
        }
    }

    // ---- instructions ----

    fn inst(&mut self, i: V, before: &Map<V, usize>) {
        if i.operands().any(|o| o.is_null()) {
            check!(self, false, "Instruction has null operand!", i);
        }
        if i.is_term() {
            check!(self, i.next.is_null(), "Terminator found in the middle of a basic block!", i.parent);
        }
        let o = |n: u32| i.operand(n);
        match i.op {
            op::RET => {
                let r = self.func.glob().ty.ret();
                if r.is_void() {
                    check!(self, i.nops == 0, "Found return instr that returns non-void in Function of void return type!", i, r);
                } else {
                    check!(self, i.nops == 1 && o(0).ty == r, "Function return type does not match operand type of return inst!", i, r);
                }
            }
            op::CONDBR => check!(self, o(0).ty.is_int() && o(0).ty.n == 1, "Branch condition is not 'i1' type!", i, o(0)),
            op::SWITCH => {
                check!(self, o(0).ty.is_int(), "Switch must have integer condition type!", i);
                let X::Cases(c) = &i.x else { return };
                let mut seen: Map<V, ()> = Map::default();
                for &v in c {
                    check!(self, v.ty == o(0).ty, "Switch constants must all be same type as switch value!", i);
                    check!(self, seen.insert(v, ()).is_none(), "Duplicate integer as switch case", i, v);
                }
            }
            op::INDIRECTBR => check!(self, o(0).ty.is_ptr(), "Indirectbr operand must have pointer type!", i),
            op::FNEG => {
                check!(self, i.ty == o(0).ty, "Unary operators must have same type foroperands and result!", i);
                check!(self, i.ty.scalar().is_float(), "FNeg operator only works with float types!", i);
            }
            _ if op::is_bin(i.op) => {
                let t = o(0).ty;
                check!(self, t == o(1).ty, "Both operands to a binary operator are not of the same type!", i);
                let same = i.ty == t;
                let e = t.scalar();
                let (ok, what) = match i.op {
                    op::ADD | op::SUB | op::MUL | op::UDIV | op::SDIV | op::UREM | op::SREM => {
                        (e.is_int(), ["Integer arithmetic operators", " only work with integral types!"])
                    }
                    op::AND | op::OR | op::XOR => (e.is_int(), ["Logical operators", " only work with integral types!"]),
                    op::SHL | op::LSHR | op::ASHR => (e.is_int(), ["Shifts", " only work with integral types!"]),
                    _ => (e.is_float(), ["Floating-point arithmetic operators", " only work with floating-point types!"]),
                };
                check!(self, ok, what.concat(), i);
                check!(self, same, format!("{} must have same type for operands and result!", what[0]), i);
            }
            op::ICMP => {
                let t = o(0).ty;
                check!(self, t == o(1).ty, "Both operands to ICmp instruction are not of the same type!", i);
                check!(self, t.scalar().is_int() || t.scalar().is_ptr(), "Invalid operand types for ICmp instruction", i);
            }
            op::FCMP => {
                let t = o(0).ty;
                check!(self, t == o(1).ty, "Both operands to FCmp instruction are not of the same type!", i);
                check!(self, t.scalar().is_float(), "Invalid operand types for FCmp instruction", i);
            }
            op::SELECT => {
                let (c, t) = (o(0).ty, o(1).ty);
                let ok = t == o(2).ty && c.scalar().is_int() && c.scalar().n == 1 && (!c.is_vec() || t.is_vec() && t.n == c.n);
                check!(self, ok, "Invalid operands for select instruction!", i);
                check!(self, t == i.ty, "Selected values must have same type as select instruction!", i);
            }
            _ if op::is_cast(i.op) => {
                if let Some(m) = cast_error(i.op, o(0).ty, i.ty) {
                    check!(self, false, m, i);
                }
            }
            op::PHI => {
                check!(self, i.prev.is_null() || i.prev.op == op::PHI, "PHI nodes not grouped at top of basic block!", i, i.parent);
                check!(self, i.operands().all(|v| v.ty == i.ty), "PHI node operands are not the same type as the result!", i);
            }
            op::CALL | op::INVOKE | op::CALLBR => {
                if !self.call(i) {
                    return;
                }
            }
            op::ALLOCA => {
                check!(self, i.elem_ty().is_sized(), "Cannot allocate unsized type", i);
                check!(self, o(0).ty.is_int(), "Alloca array size must have integer type", i);
            }
            op::LOAD => {
                check!(self, o(0).ty.is_ptr(), "Load operand must be a pointer.", i);
                check!(self, i.ty.is_sized(), "loading unsized types is not allowed", i);
                check!(self, !matches!(i.order, 5 | 6), "Load cannot have Release ordering", i);
                if i.order != 0 {
                    let t = i.ty.scalar();
                    check!(self, t.is_int() || t.is_ptr() || t.is_float(),
                        "atomic load operand must have integer, pointer, floating point, or vector type!", i.ty, i);
                }
            }
            op::STORE => {
                check!(self, o(1).ty.is_ptr(), "Store operand must be a pointer.", i);
                check!(self, o(0).ty.is_sized(), "storing unsized types is not allowed", i);
                check!(self, !matches!(i.order, 4 | 6), "Store cannot have Acquire ordering", i);
                if i.order != 0 {
                    let t = o(0).ty.scalar();
                    check!(self, t.is_int() || t.is_ptr() || t.is_float(),
                        "atomic store operand must have integer, pointer, floating point, or vector type!", o(0).ty, i);
                }
            }
            op::CMPXCHG => {
                check!(self, o(0).ty.is_ptr(), "First cmpxchg operand must be a pointer.", i);
                let t = o(1).ty;
                check!(self, t.is_int() || t.is_ptr(), "cmpxchg operand must have integer or pointer type", t, i);
            }
            op::ATOMICRMW => {
                check!(self, i.order != 1, "atomicrmw instructions cannot be unordered.", i);
                let (t, e) = (o(1).ty, o(1).ty.scalar());
                let name = crate::print::rmw_name(i.pred);
                let (ok, what) = match i.pred {
                    0 => (e.is_int() || e.is_float() || e.is_ptr(), "integer or floating point type!"),
                    11..=14 | 19..=22 => (e.is_float(), "floating-point or fixed vector of floating-point type!"),
                    _ => (e.is_int(), "integer or fixed vector of integer type!"),
                };
                check!(self, ok, format!("atomicrmw {name} operand must have {what}"), i, t);
            }
            op::FENCE => check!(self, i.order >= 4,
                "fence instructions may only have acquire, release, acq_rel, or seq_cst ordering.", i),
            op::GEP => {
                check!(self, o(0).ty.scalar().is_ptr(), "GEP base pointer is not a vector or a vector of pointers", i);
                check!(self, i.elem_ty().is_sized(), "GEP into unsized type!", i);
                let idx: Vec<V> = i.operands().skip(1).collect();
                check!(self, idx.iter().all(|v| v.ty.scalar().is_int()), "GEP indexes must be integers", i);
                let ok = !indexed(i.elem_ty(), &idx[1..]).is_null();
                check!(self, ok, "Invalid indices for GEP pointer type!", i);
            }
            op::EXTRACTELT => check!(self, o(0).ty.is_vec() && o(1).ty.is_int(), "Invalid extractelement operands!", i),
            op::INSERTELT => {
                let t = o(0).ty;
                check!(self, t.is_vec() && o(1).ty == t.subs[0] && o(2).ty.is_int(), "Invalid insertelement operands!", i);
            }
            op::SHUFFLE => check!(self, o(0).ty.is_vec() && o(0).ty == o(1).ty, "Invalid shufflevector operands!", i),
            op::EXTRACTVALUE | op::INSERTVALUE => {
                let X::Idx(x) = &i.x else { return };
                let mut t = Some(o(0).ty);
                for &n in x {
                    t = t.filter(|t| t.is_agg() && (n as u64) < t.nfields()).map(|t| t.field(n as u64));
                }
                if i.op == op::EXTRACTVALUE {
                    check!(self, t == Some(i.ty), "Invalid ExtractValueInst operands!", i);
                } else {
                    check!(self, t == Some(o(1).ty), "Invalid InsertValueInst operands!", i);
                }
            }
            op::LANDINGPAD => {
                check!(self, i.nops > 0 || i.has(fl::CLEANUP), "LandingPadInst needs at least one clause or to be a cleanup.", i);
                let only = i.parent.uses().filter(|u| u.user.is_term()).all(|u| u.user.op == op::INVOKE && u.user.succ(0) != i.parent);
                check!(self, only, "Block containing LandingPadInst must be jumped to only by the unwind edge of an invoke.", i);
                let has = self.func.nops > 0 && !self.func.operand(0).is_null();
                check!(self, has, "LandingPadInst needs to be in a function with a personality.", i);
                let first = i.parent.insts().find(|x| x.op != op::PHI) == Some(i);
                check!(self, first, "LandingPadInst not the first non-PHI instruction in the block.", i);
            }
            op::RESUME => {
                let has = self.func.nops > 0 && !self.func.operand(0).is_null();
                check!(self, has, "ResumeInst needs to be in a function with a personality.", i);
            }
            _ => {}
        }
        self.operands(i, before);
    }
    fn call(&mut self, i: V) -> bool {
        let n = self.out.len();
        self.call_checks(i);
        self.out.len() == n
    }
    fn call_checks(&mut self, i: V) {
        let t = i.call().fty.unwrap();
        check!(self, i.callee().ty.is_ptr(), "Called function must be a pointer!", i);
        let (na, np) = (i.nargs() as usize, t.params().len());
        if t.flag {
            check!(self, na >= np, "Called function requires more parameters than were provided!", i);
        } else {
            check!(self, na == np, "Incorrect number of arguments passed to called function!", i);
        }
        for (k, &p) in t.params().iter().enumerate() {
            let a = i.operand(k as u32);
            check!(self, a.ty == p, "Call parameter type does not match function signature!", a, p, i);
        }
        if i.op == op::INVOKE {
            let pad = i.succ(1).insts().find(|x| x.op != op::PHI);
            let ok = pad.is_some_and(|p| matches!(p.op, op::LANDINGPAD | op::CATCHSWITCH | op::CLEANUPPAD));
            check!(self, ok, "The unwind destination does not have an exception handling instruction!", i);
        }
        if i.flags >> fl::TAIL_SHIFT & 3 == 2 {
            let r = i.next;
            let ok = !r.is_null() && r.op == op::RET && (r.nops == 0 || r.operand(0) == i || crate::consts::is_undef(r.operand(0)));
            check!(self, ok, "musttail call must precede a ret with an optional bitcast", i);
            check!(self, i.call().cc == self.func.glob().cc, "mismatched calling conv", i);
        }
    }
    /// What holds for any instruction.
    fn operands(&mut self, i: V, before: &Map<V, usize>) {
        let b = i.parent;
        if i.op != op::PHI {
            let own = i.uses().any(|u| u.user == i);
            check!(self, !own || !self.dom.reachable(b), "Only PHI nodes may reference their own value!", i);
        }
        check!(self, i.ty.is_void() || i.ty.is_first_class(), "Instruction returns a non-scalar type!", i);
        for u in i.uses() {
            check!(self, !u.user.parent.is_null() || !u.user.is_inst(),
                "Instruction referencing instruction not embedded in a basic block!", i, u.user);
        }
        let f = self.func;
        for (k, o) in i.operands().enumerate() {
            match o.kind {
                vk::BLOCK => check!(self, o.parent == f, "Referring to a basic block in another function!", i),
                vk::ARG => check!(self, o.parent == f, "Referring to an argument in another function!", i),
                vk::INST => {
                    check!(self, o.function() == f, "Referring to an instruction in another function!", i);
                    if !self.dominates(o, i, k, before) {
                        check!(self, false, "Instruction does not dominate all uses!", o, i);
                    }
                }
                vk::FUNC if o.glob().module != self.module => {
                    check!(self, false, "Referencing function in another module!", i)
                }
                vk::GLOBAL if o.glob().module != self.module => {
                    check!(self, false, "Referencing global in another module!", i)
                }
                vk::FUNC if o.glob().intrinsic != 0 => {
                    let called = op::is_call(i.op) && k as u32 == i.nops - 1;
                    check!(self, called, "Cannot take the address of an intrinsic!", i);
                }
                _ => {}
            }
        }
    }
    fn dominates(&self, def: V, user: V, operand: usize, before: &Map<V, usize>) -> bool {
        let (d, mut u) = (def.parent, user.parent);
        if user.op == op::PHI {
            u = user.incoming()[operand];
        } else if d == u && def.op != op::INVOKE {
            return before.contains_key(&def) || !self.dom.reachable(u);
        }
        if def.op == op::INVOKE || def.op == op::CALLBR {
            // Only available along the normal edge.
            let n = def.succ(0);
            if user.op == op::PHI && user.parent == n && u == d {
                return true;
            }
            return !self.dom.reachable(u) || self.dom.dominates(n, u) && n.preds().count() == 1;
        }
        self.dom.dominates(d, u)
    }
}

/// Why this conversion is not one.
fn cast_error(o: u8, s: T, d: T) -> Option<String> {
    let (a, b) = (s.scalar(), d.scalar());
    let (x, y) = (a.bits(), b.bits());
    let name = match o {
        op::TRUNC => "Trunc",
        op::ZEXT => "ZExt",
        op::SEXT => "SExt",
        op::FPTRUNC => "FPTrunc",
        op::FPEXT => "FPExt",
        op::UITOFP => "UIToFP",
        op::SITOFP => "SIToFP",
        op::FPTOUI => "FPToUI",
        op::FPTOSI => "FPToSI",
        op::PTRTOINT => "PtrToInt",
        op::PTRTOADDR => "PtrToAddr",
        op::INTTOPTR => "IntToPtr",
        op::ADDRSPACECAST => "AddrSpaceCast",
        _ => "",
    };
    let first = |l: &[(bool, String)]| l.iter().find(|c| !c.0).map(|c| c.1.clone());
    let neither = |ok: bool| (ok, format!("{} source and destination must both be a vector or neither", op::name(o)));
    match o {
        op::TRUNC => first(&[
            (a.is_int(), "Trunc only operates on integer".into()),
            (b.is_int(), "Trunc only produces integer".into()),
            neither(both_vectors(s, d)),
            (x > y, "DestTy too big for Trunc".into()),
        ]),
        op::ZEXT | op::SEXT => first(&[
            (a.is_int(), format!("{name} only operates on integer")),
            (b.is_int(), format!("{name} only produces an integer")),
            neither(both_vectors(s, d)),
            (x < y, format!("Type too small for {name}")),
        ]),
        op::FPTRUNC | op::FPEXT => first(&[
            (a.is_float(), format!("{name} only operates on FP")),
            (b.is_float(), format!("{name} only produces an FP")),
            neither(both_vectors(s, d)),
            (o == op::FPEXT || x > y, "DestTy too big for FPTrunc".into()),
            (o == op::FPTRUNC || x < y, "DestTy too small for FPExt".into()),
        ]),
        op::UITOFP | op::SITOFP => first(&[
            (both_vectors(s, d), format!("{name} source and dest must both be vector or scalar")),
            (a.is_int(), format!("{name} source must be integer or integer vector")),
            (b.is_float(), format!("{name} result must be FP or FP vector")),
            (same_lanes(s, d), format!("{name} source and dest vector length mismatch")),
        ]),
        op::FPTOUI | op::FPTOSI => first(&[
            (both_vectors(s, d), format!("{name} source and dest must both be vector or scalar")),
            (a.is_float(), format!("{name} source must be FP or FP vector")),
            (b.is_int(), format!("{name} result must be integer or integer vector")),
            (same_lanes(s, d), format!("{name} source and dest vector length mismatch")),
        ]),
        op::PTRTOINT | op::PTRTOADDR => first(&[
            (a.is_ptr(), format!("{name} source must be pointer")),
            (b.is_int(), format!("{name} result must be integral")),
            (both_vectors(s, d), format!("{} type mismatch", op::name(o))),
            (same_lanes(s, d), format!("{name} Vector length mismatch")),
        ]),
        op::INTTOPTR => first(&[
            (a.is_int(), "IntToPtr source must be an integral".into()),
            (b.is_ptr(), "IntToPtr result must be a pointer".into()),
            (both_vectors(s, d), "inttoptr type mismatch".into()),
            (same_lanes(s, d), "IntToPtr Vector length mismatch".into()),
        ]),
        op::ADDRSPACECAST => first(&[
            (a.is_ptr(), "AddrSpaceCast source must be a pointer".into()),
            (b.is_ptr(), "AddrSpaceCast result must be a pointer".into()),
            (a.n != b.n, "AddrSpaceCast must be between different address spaces".into()),
        ]),
        _ => {
            let bits = |t: T, e: T| e.bits() as u64 * if t.is_vec() { t.n } else { 1 };
            let ok = if a.is_ptr() || b.is_ptr() { a == b && same_lanes(s, d) } else { bits(s, a) == bits(d, b) && bits(s, a) != 0 };
            first(&[(ok, "Invalid bitcast".into())])
        }
    }
}
