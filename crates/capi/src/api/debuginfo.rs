//! DebugInfo.h. Nodes and records are built, read back and printed as LLVM does, but the code generator drops them for now: no
//! DWARF.
use super::*;
use crate::consts::int;
use crate::meta::*;
use crate::module;
use std::collections::BTreeMap;

pub fn node_name(kind: u8) -> &'static str {
    match kind {
        mk::LOCATION => "DILocation",
        mk::EXPRESSION => "DIExpression",
        mk::GLOBAL_EXPR => "DIGlobalVariableExpression",
        mk::SUBRANGE => "DISubrange",
        mk::ENUMERATOR => "DIEnumerator",
        mk::BASIC => "DIBasicType",
        mk::DERIVED => "DIDerivedType",
        mk::COMPOSITE => "DICompositeType",
        mk::SUBROUTINE => "DISubroutineType",
        mk::FILE => "DIFile",
        mk::UNIT => "DICompileUnit",
        mk::SUBPROGRAM => "DISubprogram",
        mk::BLOCK => "DILexicalBlock",
        mk::BLOCK_FILE => "DILexicalBlockFile",
        mk::NAMESPACE => "DINamespace",
        mk::MODULE => "DIModule",
        mk::GLOBAL_VAR => "DIGlobalVariable",
        mk::LOCAL_VAR => "DILocalVariable",
        mk::LABEL => "DILabel",
        mk::OBJC_PROPERTY => "DIObjCProperty",
        mk::IMPORTED => "DIImportedEntity",
        mk::MACRO => "DIMacro",
        mk::MACRO_FILE => "DIMacroFile",
        mk::SUBRANGE_TYPE => "DISubrangeType",
        8 => "GenericDINode",
        22 => "DITemplateTypeParameter",
        23 => "DITemplateValueParameter",
        31 => "DICommonBlock",
        32 => "DIStringType",
        33 => "DIGenericSubrange",
        mk::ARG_LIST => "DIArgList",
        35 => "DIAssignID",
        37 => "DIFixedPointType",
        _ => "DINode",
    }
}

/// Fields the text form may give.
const FIELDS: [&str; 93] = [
    "align", "allocated", "annotations", "apinotes", "arg", "associated", "atomGroup", "atomRank", "attributes", "baseType",
    "bias", "bitStride", "cc", "checksum", "checksumkind", "column", "configMacros", "containingType", "count", "dataLocation",
    "debugInfoForProfiling", "declaration", "directory", "discriminator", "dwarfAddressSpace", "dwoId", "elements",
    "emissionKind", "encoding", "entity", "enums", "exportSymbols", "expr", "extraData", "file", "filename", "flags", "getter",
    "globals", "header", "identifier", "imports", "includePath", "inlinedAt", "isDefinition", "isImplicitCode", "isLocal",
    "isOptimized", "isUnsigned", "keyInstructions", "language", "line", "linkageName", "lowerBound", "macros", "name",
    "nameTableKind", "offset", "operands", "producer", "ptrAuthKey", "rangesBaseAddress", "rank", "retainedNodes",
    "retainedTypes", "runtimeLang", "runtimeVersion", "scope", "scopeLine", "sdk", "setter", "size", "sizeInBits", "source",
    "sourceLanguageVersion", "spFlags", "splitDebugFilename", "splitDebugInlining", "stride", "sysroot", "tag",
    "targetFuncName", "templateParams", "thisAdjustment", "thrownTypes", "type", "types", "unit", "upperBound", "value", "var",
    "virtualIndex", "vtableHolder",
];
pub fn field_name(n: &[u8]) -> Option<&'static str> {
    FIELDS.iter().copied().find(|f| f.as_bytes() == n)
}
pub fn tag_number(s: &str) -> Option<u16> {
    (0..0x50).find(|&t| tag_name(t) == s).or_else(|| s.parse().ok())
}

/// A field of a node in bitcode: name, place in the record, and how to read it (see `bitcode::Reader::di`).
type Field = (&'static str, usize, u8);

/// Kind and fields, in the order they are printed, of a metadata record.
pub fn layout_of(code: u32) -> Option<(u8, &'static [Field])> {
    Some(match code {
        7 => (mk::LOCATION, &[("line", 1, b'N'), ("column", 2, b'n'), ("scope", 3, b'0'), ("inlinedAt", 4, b'm'), ("isImplicitCode", 5, b'b'), ("atomGroup", 6, b'n'), ("atomRank", 7, b'n')]),
        13 => (mk::SUBRANGE, &[("count", 1, b'c'), ("lowerBound", 2, b'c'), ("upperBound", 3, b'c'), ("stride", 4, b'c')]),
        14 => (mk::ENUMERATOR, &[]),
        15 => (mk::BASIC, &[("tag", 1, b't'), ("name", 2, b's'), ("size", 3, b'z'), ("align", 4, b'n'), ("encoding", 5, b'e'), ("flags", 6, b'f')]),
        16 => (mk::FILE, &[("filename", 1, b'S'), ("directory", 2, b'S'), ("checksumkind", 3, b'e'), ("checksum", 4, b's'), ("source", 5, b's')]),
        17 => (mk::DERIVED, &[
            ("tag", 1, b't'), ("name", 2, b's'), ("scope", 5, b'm'), ("file", 3, b'm'), ("line", 4, b'n'), ("baseType", 6, b'M'),
            ("size", 7, b'z'), ("align", 8, b'n'), ("offset", 9, b'z'), ("flags", 10, b'f'), ("extraData", 11, b'm'),
            ("dwarfAddressSpace", 12, b'a'), ("annotations", 13, b'm'),
        ]),
        18 => (mk::COMPOSITE, &[
            ("tag", 1, b't'), ("name", 2, b's'), ("scope", 5, b'm'), ("file", 3, b'm'), ("line", 4, b'n'), ("baseType", 6, b'm'),
            ("size", 7, b'z'), ("align", 8, b'n'), ("offset", 9, b'z'), ("flags", 10, b'f'), ("elements", 11, b'm'),
            ("runtimeLang", 12, b'e'), ("vtableHolder", 13, b'm'), ("templateParams", 14, b'm'), ("identifier", 15, b's'),
            ("discriminator", 16, b'm'), ("dataLocation", 17, b'm'), ("associated", 18, b'm'), ("allocated", 19, b'm'),
            ("rank", 20, b'm'), ("annotations", 21, b'm'),
        ]),
        19 => (mk::SUBROUTINE, &[("flags", 1, b'f'), ("cc", 3, b'e'), ("types", 2, b'M')]),
        20 => (mk::UNIT, &[
            ("language", 1, b'e'), ("file", 2, b'M'), ("producer", 3, b's'), ("isOptimized", 4, b'B'), ("flags", 5, b's'),
            ("runtimeVersion", 6, b'N'), ("splitDebugFilename", 7, b's'), ("emissionKind", 8, b'e'), ("enums", 9, b'm'),
            ("retainedTypes", 10, b'm'), ("globals", 12, b'm'), ("imports", 13, b'm'), ("macros", 15, b'm'), ("dwoId", 14, b'n'),
            ("splitDebugInlining", 16, b'i'), ("debugInfoForProfiling", 17, b'b'), ("nameTableKind", 18, b'e'),
            ("rangesBaseAddress", 19, b'b'), ("sysroot", 20, b's'), ("sdk", 21, b's'),
        ]),
        21 => (mk::SUBPROGRAM, &[
            ("name", 2, b's'), ("linkageName", 3, b's'), ("scope", 1, b'M'), ("file", 4, b'm'), ("line", 5, b'n'), ("type", 6, b'm'),
            ("scopeLine", 7, b'n'), ("containingType", 8, b'm'), ("virtualIndex", 10, b'n'), ("thisAdjustment", 16, b'n'),
            ("flags", 11, b'f'), ("spFlags", 9, b'e'), ("unit", 12, b'm'), ("templateParams", 13, b'm'), ("declaration", 14, b'm'),
            ("retainedNodes", 15, b'm'), ("thrownTypes", 17, b'm'), ("annotations", 18, b'm'), ("targetFuncName", 19, b's'),
            ("keyInstructions", 20, b'b'),
        ]),
        22 => (mk::BLOCK, &[("scope", 1, b'M'), ("file", 2, b'm'), ("line", 3, b'n'), ("column", 4, b'n')]),
        23 => (mk::BLOCK_FILE, &[("scope", 1, b'M'), ("file", 2, b'm'), ("discriminator", 3, b'N')]),
        24 => (mk::NAMESPACE, &[("name", 2, b's'), ("scope", 1, b'M'), ("exportSymbols", 0, b'x')]),
        25 => (22, &[("name", 1, b's'), ("type", 2, b'M'), ("defaulted", 3, b'b')]),
        26 => (23, &[("tag", 1, b't'), ("name", 2, b's'), ("type", 3, b'm'), ("defaulted", 4, b'b'), ("value", 5, b'M')]),
        27 => (mk::GLOBAL_VAR, &[
            ("name", 2, b's'), ("linkageName", 3, b's'), ("scope", 1, b'M'), ("file", 4, b'm'), ("line", 5, b'n'), ("type", 6, b'm'),
            ("isLocal", 7, b'B'), ("isDefinition", 8, b'B'), ("declaration", 9, b'm'), ("templateParams", 10, b'm'), ("align", 11, b'n'),
            ("annotations", 12, b'm'),
        ]),
        28 => (mk::LOCAL_VAR, &[
            ("name", 2, b's'), ("arg", 6, b'n'), ("scope", 1, b'M'), ("file", 3, b'm'), ("line", 4, b'n'), ("type", 5, b'm'),
            ("flags", 7, b'f'), ("align", 8, b'n'), ("annotations", 9, b'm'),
        ]),
        29 => (mk::EXPRESSION, &[]),
        31 => (mk::IMPORTED, &[
            ("tag", 1, b't'), ("name", 5, b's'), ("scope", 2, b'M'), ("entity", 3, b'm'), ("file", 6, b'm'), ("line", 4, b'n'),
            ("elements", 7, b'm'),
        ]),
        33 => (mk::MACRO, &[("type", 1, b'e'), ("line", 2, b'n'), ("name", 3, b's'), ("value", 4, b's')]),
        34 => (mk::MACRO_FILE, &[("line", 2, b'n'), ("file", 3, b'M'), ("nodes", 4, b'm')]),
        37 => (mk::GLOBAL_EXPR, &[("var", 1, b'M'), ("expr", 2, b'M')]),
        40 => (mk::LABEL, &[("scope", 1, b'M'), ("name", 2, b'S'), ("file", 3, b'm'), ("line", 4, b'n'), ("column", 5, b'n')]),
        46 => (mk::ARG_LIST, &[]),
        47 => (35, &[]),
        _ => return None,
    })
}
pub fn default_tag(kind: u8) -> u16 {
    match kind {
        mk::BASIC => 0x24,
        mk::SUBRANGE => 0x21,
        mk::ENUMERATOR => 0x28,
        mk::FILE => 0x29,
        mk::UNIT => 0x11,
        mk::SUBPROGRAM => 0x2e,
        mk::SUBROUTINE => 0x15,
        mk::BLOCK | mk::BLOCK_FILE => 0x0b,
        mk::NAMESPACE => 0x39,
        mk::MODULE => 0x1e,
        mk::GLOBAL_VAR | mk::LOCAL_VAR => 0x34,
        mk::LABEL => 0x0a,
        22 => 0x2f,
        23 => 0x30,
        _ => 0,
    }
}
/// Text of a tag when it is not the one every node of this kind has.
pub fn shown_tag(kind: u8, tag: u16) -> Option<String> {
    let usual = matches!(kind, mk::BASIC | 23) && tag == default_tag(kind);
    (!usual).then(|| tag_name(tag))
}
/// Text of a number that has a name.
pub fn enumeration(field: &str, n: u64) -> Option<String> {
    let pick = |l: &[&str]| l.get(n as usize).map(|s| s.to_string());
    match field {
        "encoding" if n == 0 => None,
        "encoding" => Some(encoding(n as c_uint)),
        "checksumkind" => if n == 0 { None } else { pick(&["", "CSK_MD5", "CSK_SHA1", "CSK_SHA256"]) },
        "language" => Some(language_code(n)),
        "runtimeLang" => (n != 0).then(|| language_code(n)),
        "emissionKind" => pick(&["NoDebug", "FullDebug", "LineTablesOnly", "DebugDirectivesOnly"]),
        "nameTableKind" => if n == 0 { None } else { pick(&["", "GNU", "None", "Apple"]) },
        "cc" => (n != 0).then(|| n.to_string()),
        "type" => Some(match n {
            1 => "DW_MACINFO_define".into(),
            2 => "DW_MACINFO_undef".into(),
            _ => n.to_string(),
        }),
        "spFlags" => {
            const N: [&str; 12] = [
                "LocalToUnit", "Definition", "Optimized", "Pure", "Elemental", "Recursive", "MainSubprogram", "Deleted", "", "ObjCDirect", "", "",
            ];
            let mut l: Vec<String> = Vec::new();
            match n & 3 {
                1 => l.push("DISPFlagVirtual".into()),
                2 => l.push("DISPFlagPureVirtual".into()),
                _ => {}
            }
            l.extend(N.iter().enumerate().filter(|x| n >> (x.0 + 2) & 1 != 0).map(|x| format!("DISPFlag{}", x.1)));
            Some(if l.is_empty() { "0".into() } else { l.join(" | ") })
        }
        _ => Some(n.to_string()),
    }
}
/// Names of DWARF's numbers for languages.
fn language_code(n: u64) -> String {
    const L: [&str; 48] = [
        "", "C89", "C", "Ada83", "C_plus_plus", "Cobol74", "Cobol85", "Fortran77", "Fortran90", "Pascal83", "Modula2", "Java", "C99",
        "Ada95", "Fortran95", "PLI", "ObjC", "ObjC_plus_plus", "UPC", "D", "Python", "OpenCL", "Go", "Modula3", "Haskell",
        "C_plus_plus_03", "C_plus_plus_11", "OCaml", "Rust", "C11", "Swift", "Julia", "Dylan", "C_plus_plus_14", "Fortran03",
        "Fortran08", "RenderScript", "BLISS", "Kotlin", "Zig", "Crystal", "", "C_plus_plus_17", "C_plus_plus_20", "C17", "Fortran18",
        "Ada2005", "Ada2012",
    ];
    match L.get(n as usize) {
        Some(s) if !s.is_empty() => format!("DW_LANG_{s}"),
        _ => n.to_string(),
    }
}

/// LLVMDIBuilderRef.
pub struct DiBuilder {
    m: M,
    unit: Md,
    enums: Vec<Md>,
    retained: Vec<Md>,
    globals: Vec<Md>,
    imports: Vec<Md>,
    macros: BTreeMap<Md, Vec<Md>>,
    /// Variables and labels to keep even if the code no longer has them, by function.
    kept: Vec<(Md, Vec<Md>)>,
}
handle!(D, DiBuilder);

/// Fields of a node; what LLVM leaves out when it is zero or null is left out here.
struct N(u8, u16, Vec<(&'static str, F)>);

impl N {
    fn new(kind: u8) -> N {
        N(kind, 0, Vec::new())
    }
    fn raw(mut self, k: &'static str, v: impl Into<String>) -> N {
        self.2.push((k, F::Raw(v.into())));
        self
    }
    fn tag(mut self, tag: u16) -> N {
        self.1 = tag;
        self.raw("tag", tag_name(tag))
    }
    /// Not printed: the default tag of its kind.
    fn hidden_tag(mut self, tag: u16) -> N {
        self.1 = tag;
        self
    }
    fn str(mut self, k: &'static str, s: &[u8]) -> N {
        if !s.is_empty() {
            self.2.push((k, F::Str(s.to_vec())));
        }
        self
    }
    /// A scope that is a unit is left out.
    fn scope(self, m: Md) -> N {
        self.md("scope", inner(m))
    }
    fn text(mut self, k: &'static str, s: &[u8]) -> N {
        self.2.push((k, F::Str(s.to_vec())));
        self
    }
    fn md(mut self, k: &'static str, m: Md) -> N {
        if !m.is_null() {
            self.2.push((k, F::Md(m)));
        }
        self
    }
    fn link(mut self, k: &'static str, m: Md) -> N {
        self.2.push((k, F::Md(m)));
        self
    }
    fn num(mut self, k: &'static str, n: u64) -> N {
        if n != 0 {
            self.2.push((k, F::UInt(n)));
        }
        self
    }
    fn always(mut self, k: &'static str, n: u64) -> N {
        self.2.push((k, F::UInt(n)));
        self
    }
    fn lang(self, l: c_uint) -> N {
        if l == 0 { self } else { self.raw("runtimeLang", language_code(l as u64)) }
    }
    fn flag(self, k: &'static str, on: bool) -> N {
        if on { self.raw(k, "true") } else { self }
    }
    fn flags(self, f: c_uint) -> N {
        if f == 0 { self } else { self.raw("flags", flag_names(f)) }.num("_flags", f as u64)
    }
    fn get(self, c: C) -> Md {
        c.md_di(Di { kind: self.0, tag: self.1, fields: self.2 }, false)
    }
    fn distinct(self, c: C) -> Md {
        c.md_di(Di { kind: self.0, tag: self.1, fields: self.2 }, true)
    }
    fn temp(self, c: C) -> Md {
        let mut m = self.distinct(c);
        m.temp = true;
        m
    }
}

fn inner(scope: Md) -> Md {
    if !scope.is_null() && scope.kind() == mk::UNIT { Md::NULL } else { scope }
}

fn tag_name(t: u16) -> String {
    let n = match t {
        0x01 => "array_type",
        0x02 => "class_type",
        0x04 => "enumeration_type",
        0x05 => "formal_parameter",
        0x08 => "imported_declaration",
        0x0d => "member",
        0x0f => "pointer_type",
        0x10 => "reference_type",
        0x13 => "structure_type",
        0x15 => "subroutine_type",
        0x16 => "typedef",
        0x17 => "union_type",
        0x1c => "inheritance",
        0x1f => "ptr_to_member_type",
        0x20 => "set_type",
        0x21 => "subrange_type",
        0x24 => "base_type",
        0x26 => "const_type",
        0x2a => "friend",
        0x33 => "variant_part",
        0x34 => "variable",
        0x35 => "volatile_type",
        0x37 => "restrict_type",
        0x3a => "imported_module",
        0x3b => "unspecified_type",
        0x42 => "rvalue_reference_type",
        0x47 => "atomic_type",
        _ => return t.to_string(),
    };
    format!("DW_TAG_{n}")
}
pub fn flag_names(f: c_uint) -> String {
    let mut out = Vec::new();
    match f & 3 {
        1 => out.push("DIFlagPrivate"),
        2 => out.push("DIFlagProtected"),
        3 => out.push("DIFlagPublic"),
        _ => {}
    }
    const NAMES: [(u32, &str); 25] = [
        (2, "FwdDecl"), (3, "AppleBlock"), (4, "ReservedBit4"), (5, "Virtual"), (6, "Artificial"), (7, "Explicit"),
        (8, "Prototyped"), (9, "ObjcClassComplete"), (10, "ObjectPointer"), (11, "Vector"), (12, "StaticMember"),
        (13, "LValueReference"), (14, "RValueReference"), (15, "ExportSymbols"), (18, "IntroducedVirtual"), (19, "BitField"),
        (20, "NoReturn"), (22, "TypePassByValue"), (23, "TypePassByReference"), (24, "EnumClass"), (25, "Thunk"),
        (26, "NonTrivial"), (27, "BigEndian"), (28, "LittleEndian"), (29, "AllCallsDescribed"),
    ];
    let mut s: Vec<String> = out.into_iter().map(String::from).collect();
    match f >> 16 & 3 {
        1 => s.push("DIFlagSingleInheritance".into()),
        2 => s.push("DIFlagMultipleInheritance".into()),
        3 => s.push("DIFlagVirtualInheritance".into()),
        _ => {}
    }
    s.extend(NAMES.iter().filter(|n| f >> n.0 & 1 != 0).map(|n| format!("DIFlag{}", n.1)));
    s.join(" | ")
}
fn encoding(e: c_uint) -> String {
    let n = match e {
        1 => "address",
        2 => "boolean",
        3 => "complex_float",
        4 => "float",
        5 => "signed",
        6 => "signed_char",
        7 => "unsigned",
        8 => "unsigned_char",
        9 => "imaginary_float",
        10 => "packed_decimal",
        11 => "numeric_string",
        12 => "edited",
        13 => "signed_fixed",
        14 => "unsigned_fixed",
        15 => "decimal_float",
        16 => "UTF",
        17 => "UCS",
        18 => "ASCII",
        _ => return e.to_string(),
    };
    format!("DW_ATE_{n}")
}
fn language(l: c_int) -> String {
    let n = include_str!("../tables/dwlang.txt").lines().nth(l as usize).unwrap_or("C");
    format!("DW_LANG_{n}")
}

/// Text of a DIExpression's operations.
pub fn expression(ops: &[u64]) -> Vec<String> {
    let mut out = Vec::new();
    let mut i = 0;
    while i < ops.len() {
        let (name, args) = match ops[i] {
            0x03 => ("addr".to_string(), 1),
            0x06 => ("deref".into(), 0),
            0x10 => ("constu".into(), 1),
            0x11 => ("consts".into(), 1),
            0x12 => ("dup".into(), 0),
            0x14 => ("over".into(), 0),
            0x16 => ("swap".into(), 0),
            0x18 => ("xderef".into(), 0),
            0x1a => ("and".into(), 0),
            0x1b => ("div".into(), 0),
            0x1c => ("minus".into(), 0),
            0x1d => ("mod".into(), 0),
            0x1e => ("mul".into(), 0),
            0x1f => ("neg".into(), 0),
            0x20 => ("not".into(), 0),
            0x21 => ("or".into(), 0),
            0x22 => ("plus".into(), 0),
            0x23 => ("plus_uconst".into(), 1),
            0x24 => ("shl".into(), 0),
            0x25 => ("shr".into(), 0),
            0x26 => ("shra".into(), 0),
            0x27 => ("xor".into(), 0),
            0x19 => ("abs".into(), 0),
            0x29 => ("eq".into(), 0),
            0x2a => ("ge".into(), 0),
            0x2b => ("gt".into(), 0),
            0x2c => ("le".into(), 0),
            0x2d => ("lt".into(), 0),
            0x2e => ("ne".into(), 0),
            l @ 0x30..=0x4f => (format!("lit{}", l - 0x30), 0),
            0x94 => ("deref_size".into(), 1),
            0x97 => ("push_object_address".into(), 0),
            0x9f => ("stack_value".into(), 0),
            0x1000 => ("LLVM_fragment".into(), 2),
            0x1001 => ("LLVM_convert".into(), 2),
            0x1002 => ("LLVM_tag_offset".into(), 1),
            0x1003 => ("LLVM_entry_value".into(), 1),
            0x1005 => ("LLVM_arg".into(), 1),
            n => {
                out.push(n.to_string());
                i += 1;
                continue;
            }
        };
        out.push(format!("DW_OP_{name}"));
        // The type of a conversion has a name.
        let named = |k: usize, n: u64| if ops[i] == 0x1001 && k == 1 { encoding(n as c_uint) } else { n.to_string() };
        out.extend(ops[i + 1..].iter().take(args).enumerate().map(|(k, &n)| named(k, n)));
        i += 1 + args;
    }
    out
}
fn expr_node(c: C, ops: &[u64]) -> Md {
    let mut n = N::new(mk::EXPRESSION);
    n.2 = expression(ops).into_iter().map(|s| ("", F::Raw(s))).collect();
    n.get(c)
}

fn record(kind: c_int, val: V, var: Md, expr: Md, loc: Md, at: V) -> *mut Record {
    let val = if val.is_null() { Md::NULL } else { val.ctx().md_val(val) };
    at.add_record(Record { kind, val, var, expr, loc, ..Default::default() })
}
/// Before the terminator of a block, or at its end when it has none yet.
fn end_of(b: V) -> V {
    b.terminator().some().unwrap_or(b)
}

fn i64_md(c: C, n: i64) -> Md {
    c.md_val(int(c.int(64), n as u64))
}

impl D {
    fn c(self) -> C {
        self.m.ctx
    }
    fn array(self, l: *const Md, n: usize) -> Md {
        self.c().md_node(list(l, n))
    }
    fn elements(self, l: *const Md, n: c_uint) -> Md {
        if n == 0 { self.c().md_node(&[]) } else { self.array(l, n as usize) }
    }
    fn derived(self, tag: u16, base: Md) -> N {
        let _ = self;
        N::new(mk::DERIVED).tag(tag).link("baseType", base)
    }
    fn import(mut self, tag: u16, scope: Md, name: &[u8], entity: Md, file: Md, line: c_uint, e: Md) -> Md {
        let m = N::new(mk::IMPORTED)
            .tag(tag)
            .str("name", name)
            .link("scope", scope)
            .md("entity", entity)
            .md("file", file)
            .num("line", line as u64)
            .md("elements", e)
            .get(self.c());
        self.imports.push(m);
        m
    }
}

fn str_out<L: TryFrom<usize>>(s: &[u8], len: *mut L) -> *const c_char {
    if let Ok(l) = L::try_from(s.len()) {
        put(len, l);
    }
    if s.is_empty() { std::ptr::null() } else { s.as_ptr().cast() }
}
fn field_str<L: TryFrom<usize>>(m: Md, k: &str, len: *mut L) -> *const c_char {
    match m.field(k) {
        Some(F::Str(s)) => str_out(s, len),
        _ => str_out(b"", len),
    }
}

capi! {
    fn LLVMDebugMetadataVersion() -> c_uint { 3 }
    fn LLVMGetModuleDebugMetadataVersion(m: M) -> c_uint {
        core::LLVMGetModuleFlag(m, c"Debug Info Version".as_ptr(), 18).some().and_then(|m| m.int()).unwrap_or(0) as c_uint
    }
    fn LLVMStripModuleDebugInfo(mut m: M) -> Bool {
        let n = m.named_md.len();
        m.named_md.retain(|n| !n.name.bytes().starts_with(b"llvm.dbg."));
        let mut changed = n != m.named_md.len();
        for mut f in m.funcs.iter() {
            changed |= !f.metadata(0).is_null();
            f.set_metadata(0, Md::NULL);
            for mut i in f.blocks().flat_map(|b| b.insts()) {
                changed |= !i.metadata(0).is_null();
                i.set_metadata(0, Md::NULL);
            }
        }
        changed as Bool
    }
    fn LLVMCreateDIBuilderDisallowUnresolved(m: M) -> D { LLVMCreateDIBuilder(m) }
    fn LLVMCreateDIBuilder(m: M) -> D {
        D(Box::into_raw(Box::new(DiBuilder {
            m, unit: Md::NULL, enums: Vec::new(), retained: Vec::new(), globals: Vec::new(), imports: Vec::new(), macros: BTreeMap::new(),
            kept: Vec::new(),
        })))
    }
    fn LLVMDisposeDIBuilder(d: D) { drop(unsafe { Box::from_raw(d.0) }); }
    fn LLVMDIBuilderFinalize(d: D) {
        let c = d.c();
        for (f, l) in &d.kept {
            f.set_field("retainedNodes", F::Md(c.md_node(l)));
        }
        if d.unit.is_null() {
            return;
        }
        // After emissionKind, in this order.
        for (k, l) in [("enums", &d.enums), ("retainedTypes", &d.retained), ("globals", &d.globals), ("imports", &d.imports)] {
            if !l.is_empty() {
                d.unit.set_field(k, F::Md(c.md_node(l)));
            }
        }
        // Files that include others are made last, when what they define is known.
        for (parent, l) in &d.macros {
            let nodes = F::Md(c.md_node(l));
            if parent.is_null() {
                d.unit.set_field("macros", nodes);
            } else if let Some(t) = parent.di().filter(|_| parent.temp) {
                let mut t = t.clone();
                t.fields.push(("nodes", nodes));
                parent.replace_temp(c.md_di(t, false));
            }
        }
        let mut unit = d.unit;
        if let MX::Di(u) = &mut unit.x {
            // These come right after the kind of emission.
            const ORDER: [&str; 6] = ["enums", "retainedTypes", "globals", "imports", "macros", "dwoId"];
            let start = u.fields.iter().position(|f| f.0 == "emissionKind").map_or(0, |i| i + 1);
            u.fields[start..].sort_by_key(|f| ORDER.iter().position(|o| *o == f.0).unwrap_or(ORDER.len()));
        }
    }
    fn LLVMDIBuilderFinalizeSubprogram(_d: D, _s: Md) {}

    fn LLVMDIBuilderCreateCompileUnit(
        mut d: D, lang: c_int, file: Md, producer: *const c_char, pl: usize, optimized: Bool, flags: *const c_char, fl: usize,
        runtime: c_uint, split: *const c_char, sl: usize, kind: c_int, dwo: c_uint, inlining: Bool, profiling: Bool,
        sysroot: *const c_char, rl: usize, sdk: *const c_char, kl: usize,
    ) -> Md {
        let mut n = N::new(mk::UNIT)
            .hidden_tag(0x11)
            .raw("language", language(lang))
            .link("file", file)
            .str("producer", bytes(producer, pl))
            .raw("isOptimized", if optimized != 0 { "true" } else { "false" })
            .str("flags", bytes(flags, fl))
            .always("runtimeVersion", runtime as u64)
            .str("splitDebugFilename", bytes(split, sl))
            .raw("emissionKind", ["NoDebug", "FullDebug", "LineTablesOnly"][kind as usize % 3])
            .num("dwoId", dwo as u64);
        if inlining == 0 {
            n = n.raw("splitDebugInlining", "false");
        }
        let u = n
            .flag("debugInfoForProfiling", profiling != 0)
            .str("sysroot", bytes(sysroot, rl))
            .str("sdk", bytes(sdk, kl))
            .distinct(d.c());
        d.unit = u;
        module::named_md(d.m, b"llvm.dbg.cu").ops.push(u);
        u
    }
    fn LLVMDIBuilderCreateFile(d: D, name: *const c_char, nl: usize, dir: *const c_char, dl: usize) -> Md {
        N::new(mk::FILE).hidden_tag(0x29).text("filename", bytes(name, nl)).text("directory", bytes(dir, dl)).get(d.c())
    }
    fn LLVMDIBuilderCreateFileWithChecksum(
        d: D, name: *const c_char, nl: usize, dir: *const c_char, dl: usize, kind: c_int, sum: *const c_char, sl: usize,
        source: *const c_char, ol: usize,
    ) -> Md {
        N::new(mk::FILE)
            .hidden_tag(0x29)
            .text("filename", bytes(name, nl))
            .text("directory", bytes(dir, dl))
            .raw("checksumkind", ["CSK_MD5", "CSK_SHA1", "CSK_SHA256"][kind as usize % 3])
            .text("checksum", bytes(sum, sl))
            .str("source", bytes(source, ol))
            .get(d.c())
    }
    fn LLVMDIBuilderCreateModule(d: D, scope: Md, name: *const c_char, nl: usize, macros: *const c_char, ml: usize, path: *const c_char, pl: usize, notes: *const c_char, al: usize) -> Md {
        N::new(mk::MODULE)
            .hidden_tag(0x1e)
            .link("scope", inner(scope))
            .str("name", bytes(name, nl))
            .str("configMacros", bytes(macros, ml))
            .str("includePath", bytes(path, pl))
            .str("apinotes", bytes(notes, al))
            .get(d.c())
    }
    fn LLVMDIBuilderCreateNameSpace(d: D, scope: Md, name: *const c_char, nl: usize, export: Bool) -> Md {
        N::new(mk::NAMESPACE).hidden_tag(0x39).str("name", bytes(name, nl)).link("scope", inner(scope)).flag("exportSymbols", export != 0).get(d.c())
    }
    fn LLVMDIBuilderCreateFunction(
        d: D, scope: Md, name: *const c_char, nl: usize, link: *const c_char, ll: usize, file: Md, line: c_uint, ty: Md,
        local: Bool, def: Bool, scope_line: c_uint, flags: c_uint, optimized: Bool,
    ) -> Md {
        let sp: Vec<&str> = [(local, "DISPFlagLocalToUnit"), (def, "DISPFlagDefinition"), (optimized, "DISPFlagOptimized")]
            .iter().filter(|f| f.0 != 0).map(|f| f.1).collect();
        let n = N::new(mk::SUBPROGRAM)
            .hidden_tag(0x2e)
            .str("name", bytes(name, nl))
            .str("linkageName", bytes(link, ll))
            .link("scope", inner(scope))
            .md("file", file)
            .num("line", line as u64)
            .md("type", ty)
            .num("scopeLine", scope_line as u64)
            .flags(flags)
            .raw("spFlags", if sp.is_empty() { "0".into() } else { sp.join(" | ") });
        if def != 0 { n.md("unit", d.unit).md("retainedNodes", d.c().md_node(&[])).distinct(d.c()) } else { n.get(d.c()) }
    }
    fn LLVMDIBuilderCreateLexicalBlock(d: D, scope: Md, file: Md, line: c_uint, col: c_uint) -> Md {
        N::new(mk::BLOCK).hidden_tag(0x0b).link("scope", scope).md("file", file).num("line", line as u64).num("column", col as u64).distinct(d.c())
    }
    fn LLVMDIBuilderCreateLexicalBlockFile(d: D, scope: Md, file: Md, disc: c_uint) -> Md {
        N::new(mk::BLOCK_FILE).hidden_tag(0x0b).link("scope", scope).md("file", file).always("discriminator", disc as u64).get(d.c())
    }
    fn LLVMDIBuilderCreateImportedModuleFromNamespace(d: D, scope: Md, ns: Md, file: Md, line: c_uint) -> Md {
        d.import(0x3a, scope, b"", ns, file, line, Md::NULL)
    }
    fn LLVMDIBuilderCreateImportedModuleFromAlias(d: D, scope: Md, e: Md, file: Md, line: c_uint, l: *const Md, n: c_uint) -> Md {
        d.import(0x3a, scope, b"", e, file, line, if n == 0 { Md::NULL } else { d.array(l, n as usize) })
    }
    fn LLVMDIBuilderCreateImportedModuleFromModule(d: D, scope: Md, e: Md, file: Md, line: c_uint, l: *const Md, n: c_uint) -> Md {
        d.import(0x3a, scope, b"", e, file, line, if n == 0 { Md::NULL } else { d.array(l, n as usize) })
    }
    fn LLVMDIBuilderCreateImportedDeclaration(d: D, scope: Md, e: Md, file: Md, line: c_uint, name: *const c_char, nl: usize, l: *const Md, n: c_uint) -> Md {
        d.import(0x08, scope, bytes(name, nl), e, file, line, if n == 0 { Md::NULL } else { d.array(l, n as usize) })
    }
    fn LLVMDIBuilderCreateDebugLocation(c: C, line: c_uint, col: c_uint, scope: Md, inlined: Md) -> Md {
        N::new(mk::LOCATION).always("line", line as u64).num("column", col as u64).link("scope", scope).md("inlinedAt", inlined).get(c)
    }
    fn LLVMDILocationGetLine(m: Md) -> c_uint { m.field_num("line") as c_uint }
    fn LLVMDILocationGetColumn(m: Md) -> c_uint { m.field_num("column") as c_uint }
    fn LLVMDILocationGetScope(m: Md) -> Md { m.field_md("scope") }
    fn LLVMDILocationGetInlinedAt(m: Md) -> Md { m.field_md("inlinedAt") }
    fn LLVMDIScopeGetFile(m: Md) -> Md { if m.kind() == mk::FILE { m } else { m.field_md("file") } }
    fn LLVMDIFileGetDirectory(m: Md, len: *mut c_uint) -> *const c_char { field_str(m, "directory", len) }
    fn LLVMDIFileGetFilename(m: Md, len: *mut c_uint) -> *const c_char { field_str(m, "filename", len) }
    fn LLVMDIFileGetSource(m: Md, len: *mut c_uint) -> *const c_char { field_str(m, "source", len) }

    fn LLVMDIBuilderGetOrCreateTypeArray(d: D, l: *const Md, n: usize) -> Md { d.array(l, n) }
    fn LLVMDIBuilderGetOrCreateArray(d: D, l: *const Md, n: usize) -> Md { d.array(l, n) }
    fn LLVMDIBuilderCreateSubroutineType(d: D, _file: Md, l: *const Md, n: c_uint, flags: c_uint) -> Md {
        N::new(mk::SUBROUTINE).hidden_tag(0x15).flags(flags).link("types", d.elements(l, n)).get(d.c())
    }
    fn LLVMDIBuilderCreateMacro(mut d: D, parent: Md, line: c_uint, kind: c_uint, name: *const c_char, nl: usize, val: *const c_char, vl: usize) -> Md {
        let m = N::new(mk::MACRO)
            .raw("type", if kind == 1 { "DW_MACINFO_define" } else { "DW_MACINFO_undef" })
            .num("line", line as u64)
            .str("name", bytes(name, nl))
            .str("value", bytes(val, vl))
            .get(d.c());
        d.macros.entry(parent).or_default().push(m);
        m
    }
    fn LLVMDIBuilderCreateTempMacroFile(mut d: D, parent: Md, line: c_uint, file: Md) -> Md {
        let m = N::new(mk::MACRO_FILE).num("line", line as u64).link("file", file).temp(d.c());
        d.macros.entry(parent).or_default().push(m);
        m
    }
    fn LLVMDIBuilderCreateEnumerator(d: D, name: *const c_char, nl: usize, v: i64, unsigned: Bool) -> Md {
        let n = N::new(mk::ENUMERATOR).hidden_tag(0x28).text("name", bytes(name, nl));
        let n = if unsigned != 0 { n.always("value", v as u64) } else { n.raw("value", v.to_string()) };
        n.flag("isUnsigned", unsigned != 0).get(d.c())
    }
    fn LLVMDIBuilderCreateEnumeratorOfArbitraryPrecision(d: D, name: *const c_char, nl: usize, bits: u64, w: *const u64, unsigned: Bool) -> Md {
        let w = list(w, bits.div_ceil(64) as usize);
        let s = if unsigned != 0 { crate::big::to_string(w) } else { crate::big::to_signed_string(w, bits as u32) };
        N::new(mk::ENUMERATOR).hidden_tag(0x28).text("name", bytes(name, nl)).raw("value", s).flag("isUnsigned", unsigned != 0).get(d.c())
    }
    fn LLVMDIBuilderCreateEnumerationType(mut d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, size: u64, align: u32, l: *const Md, n: c_uint, base: Md) -> Md {
        let m = N::new(mk::COMPOSITE).tag(0x04).str("name", bytes(name, nl)).scope(scope).md("file", file).num("line", line as u64)
            .md("baseType", base).num("size", size).num("align", align as u64).link("elements", d.elements(l, n)).get(d.c());
        d.enums.push(m);
        m
    }
    fn LLVMDIBuilderCreateUnionType(d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, size: u64, align: u32, flags: c_uint, l: *const Md, n: c_uint, lang: c_uint, id: *const c_char, il: usize) -> Md {
        N::new(mk::COMPOSITE).tag(0x17).str("name", bytes(name, nl)).scope(scope).md("file", file).num("line", line as u64)
            .num("size", size).num("align", align as u64).flags(flags).link("elements", d.elements(l, n)).lang(lang)
            .str("identifier", bytes(id, il)).get(d.c())
    }
    fn LLVMDIBuilderCreateArrayType(d: D, size: u64, align: u32, base: Md, l: *const Md, n: c_uint) -> Md {
        N::new(mk::COMPOSITE).tag(0x01).md("baseType", base).num("size", size).num("align", align as u64).link("elements", d.elements(l, n)).get(d.c())
    }
    fn LLVMDIBuilderCreateSetType(d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, size: u64, align: u32, base: Md) -> Md {
        N::new(mk::DERIVED).tag(0x20).str("name", bytes(name, nl)).scope(scope).md("file", file).num("line", line as u64)
            .link("baseType", base).num("size", size).num("align", align as u64).get(d.c())
    }
    fn LLVMDIBuilderCreateSubrangeType(d: D, scope: Md, name: *const c_char, nl: usize, line: c_uint, file: Md, size: u64, align: u32, flags: c_uint, base: Md, lo: Md, hi: Md, stride: Md, bias: Md) -> Md {
        N::new(mk::SUBRANGE_TYPE).hidden_tag(0x21).str("name", bytes(name, nl)).scope(scope).md("file", file).num("line", line as u64)
            .num("size", size).num("align", align as u64).flags(flags).md("baseType", base).md("lowerBound", lo).md("upperBound", hi)
            .md("stride", stride).md("bias", bias).get(d.c())
    }
    fn LLVMDIBuilderCreateDynamicArrayType(d: D, scope: Md, name: *const c_char, nl: usize, line: c_uint, file: Md, size: u64, align: u32, base: Md, l: *const Md, n: c_uint, loc: Md, assoc: Md, alloc: Md, rank: Md, stride: Md) -> Md {
        N::new(mk::COMPOSITE).tag(0x01).str("name", bytes(name, nl)).scope(scope).md("file", file).num("line", line as u64)
            .md("baseType", base).num("size", size).num("align", align as u64).link("elements", d.elements(l, n)).md("dataLocation", loc)
            .md("associated", assoc).md("allocated", alloc).md("rank", rank).md("bitStride", stride).get(d.c())
    }
    fn LLVMReplaceArrays(d: D, t: *mut Md, l: *const Md, n: c_uint) {
        let e = d.array(l, n as usize);
        // SAFETY: one composite type given by the caller.
        unsafe { (*t).set_field("elements", F::Md(e)) };
    }
    fn LLVMDIBuilderCreateVectorType(d: D, size: u64, align: u32, base: Md, l: *const Md, n: c_uint) -> Md {
        N::new(mk::COMPOSITE).tag(0x01).md("baseType", base).num("size", size).num("align", align as u64).flags(1 << 11)
            .link("elements", d.elements(l, n)).get(d.c())
    }
    fn LLVMDIBuilderCreateUnspecifiedType(d: D, name: *const c_char, nl: usize) -> Md {
        N::new(mk::BASIC).tag(0x3b).str("name", bytes(name, nl)).get(d.c())
    }
    fn LLVMDIBuilderCreateBasicType(d: D, name: *const c_char, nl: usize, size: u64, enc: c_uint, flags: c_uint) -> Md {
        let n = N::new(mk::BASIC).hidden_tag(0x24).str("name", bytes(name, nl)).num("size", size);
        if enc != 0 { n.raw("encoding", encoding(enc)) } else { n }.flags(flags).get(d.c())
    }
    fn LLVMDIBuilderCreatePointerType(d: D, base: Md, size: u64, align: u32, space: c_uint, name: *const c_char, nl: usize) -> Md {
        N::new(mk::DERIVED).tag(0x0f).str("name", bytes(name, nl)).link("baseType", base).num("size", size).num("align", align as u64)
            .always("dwarfAddressSpace", space as u64).get(d.c())
    }
    fn LLVMDIBuilderCreateStructType(d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, size: u64, align: u32, flags: c_uint, base: Md, l: *const Md, n: c_uint, lang: c_uint, vt: Md, id: *const c_char, il: usize) -> Md {
        N::new(mk::COMPOSITE).tag(0x13).str("name", bytes(name, nl)).scope(scope).md("file", file).num("line", line as u64)
            .md("baseType", base).num("size", size).num("align", align as u64).flags(flags).link("elements", d.elements(l, n))
            .lang(lang).md("vtableHolder", vt).str("identifier", bytes(id, il)).get(d.c())
    }
    fn LLVMDIBuilderCreateMemberType(d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, size: u64, align: u32, off: u64, flags: c_uint, base: Md) -> Md {
        d.member(0x0d, scope, bytes(name, nl), file, line, base, size, align, off, flags).get(d.c())
    }
    fn LLVMDIBuilderCreateStaticMemberType(d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, base: Md, flags: c_uint, v: V, align: u32) -> Md {
        let n = d.member(0x0d, scope, bytes(name, nl), file, line, base, 0, align, 0, flags | 1 << 12);
        if v.is_null() { n } else { n.md("extraData", v.ctx().md_val(v)) }.get(d.c())
    }
    fn LLVMDIBuilderCreateMemberPointerType(d: D, base: Md, class: Md, size: u64, align: u32, flags: c_uint) -> Md {
        d.derived(0x1f, base).num("size", size).num("align", align as u64).flags(flags).md("extraData", class).get(d.c())
    }
    fn LLVMDIBuilderCreateObjCIVar(d: D, name: *const c_char, nl: usize, file: Md, line: c_uint, size: u64, align: u32, off: u64, flags: c_uint, base: Md, prop: Md) -> Md {
        d.member(0x0d, file, bytes(name, nl), file, line, base, size, align, off, flags).md("extraData", prop).get(d.c())
    }
    fn LLVMDIBuilderCreateObjCProperty(d: D, name: *const c_char, nl: usize, file: Md, line: c_uint, get: *const c_char, gl: usize, set: *const c_char, sl: usize, attrs: c_uint, ty: Md) -> Md {
        N::new(mk::OBJC_PROPERTY).str("name", bytes(name, nl)).md("file", file).num("line", line as u64).str("setter", bytes(set, sl))
            .str("getter", bytes(get, gl)).num("attributes", attrs as u64).md("type", ty).get(d.c())
    }
    fn LLVMDIBuilderCreateObjectPointerType(d: D, t: Md, implicit: Bool) -> Md {
        with_flags(d.c(), t, 1 << 10 | if implicit != 0 { 1 << 6 } else { 0 })
    }
    fn LLVMDIBuilderCreateArtificialType(d: D, t: Md) -> Md { with_flags(d.c(), t, 1 << 6) }
    fn LLVMDIBuilderCreateQualifiedType(d: D, tag: c_uint, t: Md) -> Md { d.derived(tag as u16, t).get(d.c()) }
    fn LLVMDIBuilderCreateReferenceType(d: D, tag: c_uint, t: Md) -> Md { d.derived(tag as u16, t).get(d.c()) }
    fn LLVMDIBuilderCreateNullPtrType(d: D) -> Md { N::new(mk::BASIC).tag(0x3b).str("name", b"decltype(nullptr)").get(d.c()) }
    fn LLVMDIBuilderCreateTypedef(d: D, base: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, scope: Md, align: u32) -> Md {
        N::new(mk::DERIVED).tag(0x16).str("name", bytes(name, nl)).scope(scope).md("file", file).num("line", line as u64)
            .link("baseType", base).num("align", align as u64).get(d.c())
    }
    fn LLVMDIBuilderCreateInheritance(d: D, ty: Md, base: Md, off: u64, vb: u32, flags: c_uint) -> Md {
        let c = d.c();
        N::new(mk::DERIVED).tag(0x1c).md("scope", ty).link("baseType", base).num("offset", off).flags(flags)
            .md("extraData", c.md_val(int(c.int(32), vb as u64))).get(c)
    }
    fn LLVMDIBuilderCreateForwardDecl(d: D, tag: c_uint, name: *const c_char, nl: usize, scope: Md, file: Md, line: c_uint, lang: c_uint, size: u64, align: u32, id: *const c_char, il: usize) -> Md {
        d.composite(tag, bytes(name, nl), scope, file, line, size, align, 1 << 2, lang, bytes(id, il)).get(d.c())
    }
    fn LLVMDIBuilderCreateReplaceableCompositeType(d: D, tag: c_uint, name: *const c_char, nl: usize, scope: Md, file: Md, line: c_uint, lang: c_uint, size: u64, align: u32, flags: c_uint, id: *const c_char, il: usize) -> Md {
        d.composite(tag, bytes(name, nl), scope, file, line, size, align, flags, lang, bytes(id, il)).temp(d.c())
    }
    fn LLVMDIBuilderCreateBitFieldMemberType(d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, size: u64, off: u64, storage: u64, flags: c_uint, base: Md) -> Md {
        d.member(0x0d, scope, bytes(name, nl), file, line, base, size, 0, off, flags | 1 << 19).md("extraData", i64_md(d.c(), storage as i64)).get(d.c())
    }
    fn LLVMDIBuilderCreateClassType(d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, size: u64, align: u32, off: u64, flags: c_uint, base: Md, l: *const Md, n: c_uint, vt: Md, tp: Md, id: *const c_char, il: usize) -> Md {
        N::new(mk::COMPOSITE).tag(0x02).str("name", bytes(name, nl)).scope(scope).md("file", file).num("line", line as u64)
            .md("baseType", base).num("size", size).num("align", align as u64).num("offset", off).flags(flags)
            .link("elements", d.elements(l, n)).md("vtableHolder", vt).md("templateParams", tp).str("identifier", bytes(id, il)).get(d.c())
    }
    fn LLVMDITypeGetName(m: Md, len: *mut usize) -> *const c_char { field_str(m, "name", len) }
    fn LLVMDITypeGetSizeInBits(m: Md) -> u64 { m.field_num("size") }
    fn LLVMDITypeGetOffsetInBits(m: Md) -> u64 { m.field_num("offset") }
    fn LLVMDITypeGetAlignInBits(m: Md) -> u32 { m.field_num("align") as u32 }
    fn LLVMDITypeGetLine(m: Md) -> c_uint { m.field_num("line") as c_uint }
    fn LLVMDITypeGetFlags(m: Md) -> c_uint { m.field_num("_flags") as c_uint }
    fn LLVMDIBuilderGetOrCreateSubrange(d: D, lo: i64, count: i64) -> Md {
        N::new(mk::SUBRANGE).hidden_tag(0x21).raw("count", count.to_string()).raw("lowerBound", lo.to_string()).get(d.c())
    }
    fn LLVMDIBuilderCreateExpression(d: D, ops: *const u64, n: usize) -> Md { expr_node(d.c(), list(ops, n)) }
    fn LLVMDIBuilderCreateConstantValueExpression(d: D, v: u64) -> Md { expr_node(d.c(), &[0x10, v, 0x9f]) }
    fn LLVMDIBuilderCreateGlobalVariableExpression(mut d: D, scope: Md, name: *const c_char, nl: usize, link: *const c_char, ll: usize, file: Md, line: c_uint, ty: Md, local: Bool, expr: Md, decl: Md, align: u32) -> Md {
        let v = d.global_var(scope, bytes(name, nl), bytes(link, ll), file, line, ty, local, true, decl, align).distinct(d.c());
        let expr = expr.some().unwrap_or_else(|| expr_node(d.c(), &[]));
        let m = N::new(mk::GLOBAL_EXPR).link("var", v).link("expr", expr).get(d.c());
        d.globals.push(m);
        m
    }
    fn LLVMDIBuilderCreateTempGlobalVariableFwdDecl(d: D, scope: Md, name: *const c_char, nl: usize, link: *const c_char, ll: usize, file: Md, line: c_uint, ty: Md, local: Bool, decl: Md, align: u32) -> Md {
        d.global_var(scope, bytes(name, nl), bytes(link, ll), file, line, ty, local, false, decl, align).temp(d.c())
    }
    fn LLVMGetDINodeTag(m: Md) -> u16 { m.di().map_or(0, |d| d.tag) }
    fn LLVMDIGlobalVariableExpressionGetVariable(m: Md) -> Md { m.field_md("var") }
    fn LLVMDIGlobalVariableExpressionGetExpression(m: Md) -> Md { m.field_md("expr") }
    fn LLVMDIVariableGetFile(m: Md) -> Md { m.field_md("file") }
    fn LLVMDIVariableGetScope(m: Md) -> Md { m.field_md("scope") }
    fn LLVMDIVariableGetLine(m: Md) -> c_uint { m.field_num("line") as c_uint }
    fn LLVMTemporaryMDNode(c: C, l: *const Md, n: usize) -> Md { c.md_temp(list(l, n)) }
    fn LLVMDisposeTemporaryMDNode(m: Md) { m.replace_temp(Md::NULL); }
    fn LLVMMetadataReplaceAllUsesWith(m: Md, new: Md) { m.replace_temp(new); }

    fn LLVMDIBuilderInsertDeclareRecordBefore(_d: D, v: V, var: Md, expr: Md, loc: Md, at: V) -> *mut Record { record(1, v, var, expr, loc, at) }
    fn LLVMDIBuilderInsertDeclareRecordAtEnd(_d: D, v: V, var: Md, expr: Md, loc: Md, b: V) -> *mut Record { record(1, v, var, expr, loc, end_of(b)) }
    fn LLVMDIBuilderInsertDbgValueRecordBefore(_d: D, v: V, var: Md, expr: Md, loc: Md, at: V) -> *mut Record { record(2, v, var, expr, loc, at) }
    fn LLVMDIBuilderInsertDbgValueRecordAtEnd(_d: D, v: V, var: Md, expr: Md, loc: Md, b: V) -> *mut Record { record(2, v, var, expr, loc, end_of(b)) }
    fn LLVMDIBuilderInsertLabelBefore(_d: D, l: Md, loc: Md, at: V) -> *mut Record { record(0, V::NULL, l, Md::NULL, loc, at) }
    fn LLVMDIBuilderInsertLabelAtEnd(_d: D, l: Md, loc: Md, b: V) -> *mut Record { record(0, V::NULL, l, Md::NULL, loc, end_of(b)) }
    fn LLVMGetFirstDbgRecord(i: V) -> *mut Record { i.records().first().map_or(std::ptr::null_mut(), |r| &**r as *const Record as *mut Record) }
    fn LLVMGetLastDbgRecord(i: V) -> *mut Record { i.records().last().map_or(std::ptr::null_mut(), |r| &**r as *const Record as *mut Record) }
    fn LLVMGetNextDbgRecord(r: *mut Record) -> *mut Record { beside(r, 1) }
    fn LLVMGetPreviousDbgRecord(r: *mut Record) -> *mut Record { beside(r, -1) }
    fn LLVMDbgRecordGetDebugLoc(r: *mut Record) -> Md { unsafe { (*r).loc } }
    fn LLVMDbgRecordGetKind(r: *mut Record) -> c_int { unsafe { (*r).kind } }
    fn LLVMDbgVariableRecordGetValue(r: *mut Record, _i: c_uint) -> V { unsafe { (*r).val.some().and_then(|m| m.val()).unwrap_or(V::NULL) } }
    fn LLVMDbgVariableRecordGetVariable(r: *mut Record) -> Md { unsafe { (*r).var } }
    fn LLVMDbgVariableRecordGetExpression(r: *mut Record) -> Md { unsafe { (*r).expr } }
    fn LLVMPrintDbgRecordToString(r: *mut Record) -> *mut c_char {
        message(crate::print::record(unsafe { &*r }))
    }

    fn LLVMDIBuilderCreateAutoVariable(d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, ty: Md, keep: Bool, flags: c_uint, align: u32) -> Md {
        d.keep(scope, keep, d.local_var(scope, bytes(name, nl), 0, file, line, ty, flags, align))
    }
    fn LLVMDIBuilderCreateParameterVariable(d: D, scope: Md, name: *const c_char, nl: usize, arg: c_uint, file: Md, line: c_uint, ty: Md, keep: Bool, flags: c_uint) -> Md {
        d.keep(scope, keep, d.local_var(scope, bytes(name, nl), arg, file, line, ty, flags, 0))
    }
    fn LLVMDIBuilderCreateLabel(d: D, scope: Md, name: *const c_char, nl: usize, file: Md, line: c_uint, keep: Bool) -> Md {
        let m = N::new(mk::LABEL).hidden_tag(0x0a).link("scope", scope).text("name", bytes(name, nl)).md("file", file).num("line", line as u64).get(d.c());
        d.keep(scope, keep, m)
    }
    fn LLVMGetSubprogram(f: V) -> Md { f.metadata(0) }
    fn LLVMSetSubprogram(mut f: V, m: Md) { f.set_metadata(0, m); }
    fn LLVMDISubprogramGetLine(m: Md) -> c_uint { m.field_num("line") as c_uint }
    fn LLVMDISubprogramReplaceType(m: Md, t: Md) { m.set_field("type", F::Md(t)); }
    fn LLVMInstructionGetDebugLoc(i: V) -> Md { i.metadata(0) }
    fn LLVMInstructionSetDebugLoc(mut i: V, m: Md) { i.set_metadata(0, m); }
    fn LLVMGetMetadataKind(m: Md) -> c_uint { m.kind() as c_uint }

    fn LLVMGetDebugLocDirectory(v: V, len: *mut c_uint) -> *const c_char { field_str(file_of(v), "directory", len) }
    fn LLVMGetDebugLocFilename(v: V, len: *mut c_uint) -> *const c_char { field_str(file_of(v), "filename", len) }
    fn LLVMGetDebugLocLine(v: V) -> c_uint { place(v).some().map_or(0, |m| m.field_num("line") as c_uint) }
    fn LLVMGetDebugLocColumn(v: V) -> c_uint { place(v).some().map_or(0, |m| m.field_num("column") as c_uint) }
}

fn beside(r: *mut Record, by: isize) -> *mut Record {
    let owner = unsafe { (*r).owner };
    let l = owner.records();
    let i = l.iter().position(|x| std::ptr::eq(&**x, r)).unwrap_or(usize::MAX - 1);
    l.get(i.wrapping_add_signed(by)).map_or(std::ptr::null_mut(), |r| &**r as *const Record as *mut Record)
}

/// Location of an instruction, description of a function or of a variable.
fn place(v: V) -> Md {
    let m = v.metadata(0);
    if !m.is_null() && m.kind() == mk::GLOBAL_EXPR { m.field_md("var") } else { m }
}
fn file_of(v: V) -> Md {
    let mut m = place(v);
    while let Some(x) = m.some() {
        if x.kind() == mk::FILE {
            break;
        }
        let f = x.field_md("file");
        m = if f.is_null() { x.field_md("scope") } else { f };
    }
    m.some().unwrap_or_else(|| v.ctx().md_node(&[]))
}

fn with_flags(c: C, t: Md, f: u32) -> Md {
    let Some(d) = t.di() else { return t };
    let all = t.field_num("_flags") as u32 | f;
    let mut n = N(d.kind, d.tag, Vec::new());
    // Flags come before what follows the offset.
    let after = ["elements", "extraData", "dwarfAddressSpace", "runtimeLang", "vtableHolder", "templateParams", "identifier"];
    let mut done = false;
    for (k, v) in d.fields.iter().filter(|f| !matches!(f.0, "flags" | "_flags")) {
        if !done && after.contains(k) {
            n = n.flags(all);
            done = true;
        }
        n.2.push((k, v.clone()));
    }
    if done { n } else { n.flags(all) }.get(c)
}

#[allow(clippy::too_many_arguments)]
impl D {
    fn keep(mut self, scope: Md, keep: Bool, m: Md) -> Md {
        let mut f = scope;
        while !f.is_null() && f.kind() != mk::SUBPROGRAM {
            f = f.field_md("scope");
        }
        if keep != 0 && !f.is_null() {
            match self.kept.iter_mut().find(|k| k.0 == f) {
                Some(k) => k.1.push(m),
                None => self.kept.push((f, vec![m])),
            }
        }
        m
    }
    fn member(self, tag: u16, scope: Md, name: &[u8], file: Md, line: c_uint, base: Md, size: u64, align: u32, off: u64, flags: c_uint) -> N {
        N::new(mk::DERIVED).tag(tag).str("name", name).scope(scope).md("file", file).num("line", line as u64)
            .link("baseType", base).num("size", size).num("align", align as u64).num("offset", off).flags(flags)
    }
    fn composite(self, tag: c_uint, name: &[u8], scope: Md, file: Md, line: c_uint, size: u64, align: u32, flags: c_uint, lang: c_uint, id: &[u8]) -> N {
        N::new(mk::COMPOSITE).tag(tag as u16).str("name", name).scope(scope).md("file", file).num("line", line as u64)
            .num("size", size).num("align", align as u64).flags(flags).lang(lang).str("identifier", id)
    }
    fn global_var(self, scope: Md, name: &[u8], link: &[u8], file: Md, line: c_uint, ty: Md, local: Bool, def: bool, decl: Md, align: u32) -> N {
        N::new(mk::GLOBAL_VAR).hidden_tag(0x34).str("name", name).str("linkageName", link).link("scope", scope).md("file", file)
            .num("line", line as u64).md("type", ty).raw("isLocal", if local != 0 { "true" } else { "false" })
            .raw("isDefinition", if def { "true" } else { "false" }).md("declaration", decl).num("align", align as u64)
    }
    fn local_var(self, scope: Md, name: &[u8], arg: c_uint, file: Md, line: c_uint, ty: Md, flags: c_uint, align: u32) -> Md {
        N::new(mk::LOCAL_VAR).hidden_tag(0x34).str("name", name).num("arg", arg as u64).link("scope", scope).md("file", file)
            .num("line", line as u64).md("type", ty).flags(flags).num("align", align as u64).get(self.c())
    }
}
