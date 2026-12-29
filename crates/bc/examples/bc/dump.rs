//! A module as text that says all it holds, but neither the order of its symbols nor how its values are numbered: two readers
//! must give the same.
use std::fmt::Write;
use zeus_ir::*;

/// Functions with more scopes than bits: which ones got one depends on what was read first.
pub fn crowded(m: &Module) -> Vec<String> {
    m.funcs.iter().filter(|f| f.nscopes == 64).map(|f| name(&m.ctx, f.sym)).collect()
}

/// `crowded`: leaves scopes out of these functions.
pub fn dump(m: &Module, crowded: &[String]) -> String {
    let mut o = String::new();
    let c = &m.ctx;
    let mut names: Vec<(String, usize)> = c.syms.iter().enumerate().map(|(i, s)| (text(c, s.name), i)).collect();
    names.sort();
    let _ = writeln!(o, "pic {} pie {} triple {} source {}", c.pic, c.pie, text(c, c.triple), text(c, c.source_name));
    let _ = writeln!(o, "asm {:?}", String::from_utf8_lossy(&c.module_asm));
    for (what, list) in [("ctor", &c.ctors), ("dtor", &c.dtors)] {
        for (p, f, d) in list {
            let _ = writeln!(o, "{what} {p} {} {:?}", name(c, *f), d.map(|d| name(c, d)));
        }
    }
    for (n, i) in names {
        let s = &c.syms[i];
        let comdat = s.comdat.checked_sub(1).map(|i| (text(c, c.comdats[i as usize].0), c.comdats[i as usize].1));
        let _ = write!(
            o,
            "\n@{n} {:?} {:?} tls={:?} unnamed={} local={} used={} align={} section={:?} comdat={comdat:?} feat={:?} prefix={:?} ",
            s.linkage,
            s.visibility,
            s.tls,
            s.unnamed_addr,
            s.dso_local,
            s.used,
            s.align,
            text(c, s.section),
            s.feat,
            c.bytes(s.prefix),
        );
        let _ = match s.kind {
            SymKind::Alias { target, offset } => writeln!(o, "alias {}+{offset}", name(c, target)),
            SymKind::IFunc { resolver } => writeln!(o, "ifunc {}", name(c, resolver)),
            SymKind::Data { size, init, constant } => {
                let _ = writeln!(o, "data {size} constant={constant} {}", if init == Init::Zero { "zero" } else { "" });
                if let Some(b) = c.init_bytes(Sym(i as u32)) {
                    let _ = writeln!(o, "  bytes {}", b.iter().map(|b| format!("{b:02x}")).collect::<String>());
                }
                for r in c.init_relocs(Sym(i as u32)) {
                    let to = if r.kind == DataRelocKind::Block64 { position(m, r.sym, Block(r.addend as u32)) } else { r.addend };
                    let _ = writeln!(o, "  at {} {}+{to} {:?}", r.at, name(c, r.sym), r.kind);
                }
                Ok(())
            }
            SymKind::Func { sig: s, body, attrs } => {
                let _ = writeln!(o, "func {attrs:?} {}", sig(c, s));
                if let Some(b) = body {
                    func(m, &m.funcs[b as usize], crowded, &mut o);
                }
                Ok(())
            }
        };
    }
    o
}

fn text(c: &Ctx, s: Str) -> String {
    String::from_utf8_lossy(c.bytes(s)).into_owned()
}
fn name(c: &Ctx, s: Sym) -> String {
    text(c, c.sym(s).name)
}
fn ty(c: &Ctx, t: Ty) -> String {
    if !t.is_agg() {
        return format!("{t:?}");
    }
    let list = |l: &[Ty]| l.iter().map(|&t| ty(c, t)).collect::<Vec<_>>().join(",");
    match c.types.def(t) {
        TypeDef::Array { elem, len } => format!("[{len} x {}]", ty(c, *elem)),
        TypeDef::Struct { fields, packed } => format!("{}{{{}}}", if *packed { "packed" } else { "" }, list(fields)),
        TypeDef::Func { ret, params, vararg } => format!("{}({}{})", ty(c, *ret), list(params), if *vararg { "..." } else { "" }),
        TypeDef::Opaque => "opaque".into(),
    }
}
fn sig(c: &Ctx, s: SigId) -> String {
    let s = c.get_sig(s);
    let params: Vec<String> = s.params.iter().map(|&t| ty(c, t)).collect();
    format!("{:?} {} {:?} ({}) {} {:?}", s.cc, ty(c, s.ret), s.ret_attr, params.join(","), s.vararg, s.param_attrs)
}

/// Where a block is in its function: its number is up to the reader.
fn position(m: &Module, s: Sym, b: Block) -> i64 {
    match m.ctx.sym(s).kind {
        SymKind::Func { body: Some(f), .. } => m.funcs[f as usize].layout.iter().position(|&x| x == b).map_or(-1, |p| p as i64),
        _ => -1,
    }
}

fn func(m: &Module, f: &Func, crowded: &[String], o: &mut String) {
    let c = &m.ctx;
    // Numbers in the order of the code.
    let mut num = vec![u32::MAX; f.insts.len()];
    let mut n = 0;
    let full = crowded.contains(&name(c, f.sym));
    let is_scope = |v: Val| f.op(v) == Op::Intrin && f.inst(v).sub == Intrinsic::NoAliasScope as u16;
    for &b in &f.layout {
        for v in f.block_insts(b).filter(|&v| !(full && is_scope(v))) {
            num[v.ix()] = n;
            n += 1;
        }
    }
    let mut place = vec![u32::MAX; f.blocks.len()];
    f.layout.iter().enumerate().for_each(|(i, b)| place[b.ix()] = i as u32);
    let block = |b: Block| format!("b{}", place[b.ix()]);
    let mut taken: Vec<String> = f.addr_taken.iter().map(|&b| block(b)).collect();
    taken.sort();
    let _ = writeln!(
        o,
        "  {:?} {} personality {:?} count {:?} taken {taken:?}",
        f.attrs,
        sig(c, f.sig),
        f.personality.map(|p| name(c, p)),
        f.entry_count
    );
    for &b in &f.layout {
        let _ = writeln!(o, " {}:", block(b));
        for v in f.block_insts(b).filter(|&v| !(full && is_scope(v))) {
            let i = f.inst(v);
            let _ = write!(o, "  %{} = {:?} {} {:#x} {:#x}", num[v.ix()], i.op, ty(c, i.ty), i.flags.0, i.sub);
            f.each_operand(v, |x| {
                let _ = match f.as_iconst(x) {
                    // So is the bit of each scope.
                    Some(mask) if is_scope(v) => write!(o, " {} scopes", mask.count_ones()),
                    _ => write!(o, " {}", value(m, f, &num, x)),
                };
            });
            let _ = match i.op {
                Op::Load | Op::Store if i.c != 0 && full => write!(o, " ; {}", tag(c, f.alias[i.c as usize - 1].tbaa)),
                Op::Load | Op::Store if full => write!(o, " ; {}", tag(c, 0)),
                Op::Load | Op::Store if i.c != 0 => {
                    let a = f.alias[i.c as usize - 1];
                    write!(o, " ; {} scopes {} noalias {}", tag(c, a.tbaa), a.scopes.count_ones(), a.noalias.count_ones())
                }
                Op::Gep => write!(o, " +{}", i.disp()),
                Op::Alloca => write!(o, " {} {}", i.a, ty(c, Ty(i.c))),
                Op::AtomicRmw => write!(o, " {:?}", Rmw::from(i.c as u16)),
                Op::ExtractValue => write!(o, " .{}", i.b),
                Op::InsertValue => write!(o, " .{}", i.c),
                Op::Shuffle => write!(o, " {:?}", &f.extra[i.c as usize..][..i.ty.lanes() as usize]),
                Op::Phi => write!(o, " from {:?}", f.phi_pairs(v).map(|p| block(p.1)).collect::<Vec<_>>()),
                Op::Call | Op::Invoke => write!(o, " : {}", sig(c, SigId(i.c))),
                Op::Asm => {
                    let a = &f.asms[i.c as usize];
                    let elems: Vec<String> = a.elem_types.iter().map(|&t| ty(c, t)).collect();
                    let s = |b: &[u8]| String::from_utf8_lossy(b).into_owned();
                    let how = [a.side_effect, a.align_stack, a.intel, a.can_unwind];
                    write!(o, " : {} {:?} {:?} {how:?} {elems:?}", sig(c, a.sig), s(&a.template), s(&a.constraints))
                }
                Op::LandingPad => write!(o, " kinds {:?}", f.extra[i.a as usize..][..2 * i.b as usize].iter().step_by(2).collect::<Vec<_>>()),
                Op::Switch => write!(o, " {:?}", f.switch_cases(v).map(|c| c.0 as i64).collect::<Vec<_>>()),
                Op::Intrin => write!(o, " {}", Intrinsic::from(i.sub).name()),
                _ => Ok(()),
            };
            if i.op.is_term() {
                f.each_succ(v, |b| {
                    let _ = write!(o, " ->{}", block(b));
                });
            }
            o.push('\n');
        }
    }
}

fn value(m: &Module, f: &Func, num: &[u32], v: Val) -> String {
    let c = &m.ctx;
    let i = f.inst(v);
    let t = ty(c, i.ty);
    match i.op {
        Op::Param => format!("p{}", i.a),
        Op::IConst | Op::FConst => format!("{t}:{:#x}", i.imm()),
        Op::WConst => format!("{t}:{:x?}", f.const_bytes(v).unwrap()),
        Op::Zero | Op::Undef | Op::Poison => format!("{t}:{:?}", i.op),
        Op::SymAddr => format!("@{}+{}", name(c, Sym(i.a)), i.sym_off()),
        Op::BlockAddr => format!("@{}.b{}", name(c, Sym(i.a)), position(m, Sym(i.a), Block(i.b))),
        Op::AggConst => {
            let l: Vec<String> = f.extra_vals(i.a, i.b).iter().map(|&x| value(m, f, num, x)).collect();
            format!("{t}:{{{}}}", l.join(", "))
        }
        _ => format!("%{}", num[v.ix()]),
    }
}

fn tag(c: &Ctx, t: u32) -> String {
    if t == 0 {
        return "tbaa none".into();
    }
    let t = c.tbaa_tags[t as usize - 1];
    let n = |t: u32| match c.tbaa_names.get(t as usize) {
        Some(&s) => text(c, s),
        None => String::new(),
    };
    let members = |t: u32| c.tbaa_types[t as usize].members.iter().map(|m| format!("{}@{}", n(m.1), m.0)).collect::<Vec<_>>();
    format!("tbaa {}{:?} {} +{} {}", n(t.base), members(t.base), n(t.access), t.offset, t.constant)
}
