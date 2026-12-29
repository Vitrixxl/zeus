//! What the functions of the C and C++ libraries do, by name.
use crate::calls;
use zeus_ir::util::Map;
use zeus_ir::*;
use std::sync::OnceLock;

/// `names | parameters | effects`.
///
/// Parameters, one letter each (`.` at the end: variadic): `i` not a pointer; pointers the callee does not keep: `r` only read,
/// `w` only written, `m` both; pointers that come back in the result: `s` only read, `d` written; `D` written and returned,
/// `E` read, written and returned; `x` nothing known.
///
/// Effects: `f` may free its arguments, `u` never unwinds, `w` always returns, `n` no memory at all, `r` only reads, `a` only through its arguments (and
/// memory the program cannot see), `e` as `a` but may set errno, `N` never returns, `c` cold, `A` returns fresh memory, `b` may call
/// back into the program, `t` returns twice.
const TABLE: &str = "
strlen | r | uwra
strnlen | ri | uwra
strcmp | rr | uwra
strncmp memcmp bcmp | rri | uwra
strcasecmp strcoll | rr | uwr
strncasecmp | rri | uwr
strchr strrchr index rindex strchrnul rawmemchr | si | uwra
memchr memrchr | sii | uwra
strstr strpbrk | sr | uwra
strcasestr | sr | uwr
strspn strcspn | rr | uwra
strcpy | Dr | uwa
stpcpy | dr | uwa
strcat | Er | uwa
strncpy | Dri | uwa
stpncpy | dri | uwa
strncat | Eri | uwa
memcpy memmove | Dri | uwa
mempcpy | dri | uwa
memset | Dii | uwa
bzero | wi | uwa
memccpy | drii | uwa
__memcpy_chk __memmove_chk | Drii | u
__memset_chk | Diii | u
__strcpy_chk | Dri | u
__strcat_chk | Eri | u
__strncpy_chk | Drii | u
strdup | r | uwAe
strndup | ri | uwAe
atoi atol atoll atof | r | uwr
strtol strtoll strtoul strtoull strtoq strtouq __isoc23_strtol __isoc23_strtoll __isoc23_strtoul __isoc23_strtoull | xwi | uw
strtod strtof strtold | xw | uw
abs labs llabs ffs ffsl ffsll | i | uwn
isalpha isdigit isalnum isspace isupper islower isprint ispunct isxdigit iscntrl isgraph toupper tolower | i | uwr
isascii toascii | i | uwn
__ctype_b_loc __ctype_tolower_loc __ctype_toupper_loc | | uwn
malloc | i | uwAe
calloc aligned_alloc memalign | ii | uwAe
valloc pvalloc | i | uwAe
realloc | mi | uwAef
reallocarray | mii | uwAef
free cfree | m | uwaf
posix_memalign | wii | uwe
malloc_usable_size | r | uwr
floor ceil trunc rint nearbyint round roundeven fabs lround llround lrint llrint logb ilogb isnan isinf | i | uwn
copysign fmin fmax | ii | uwn
fma | iii | uwn
sin cos tan asin acos atan sinh cosh tanh asinh acosh atanh exp exp2 exp10 expm1 log log2 log10 log1p sqrt cbrt erf erfc tgamma | i | uwE
pow atan2 hypot fmod remainder ldexp scalbn scalbln fdim nextafter | ii | uwE
modf frexp | iw | uwa
sincos | iww | uwe
remquo | iiw | uwe
lgamma | i | uw
printf | r. | u
fprintf | mr. | u
sprintf | wr. | u
snprintf | wir. | u
dprintf | ir. | u
__printf_chk | ir. | u
__fprintf_chk | mir. | u
__sprintf_chk | wiir. | u
__snprintf_chk | wiiir. | u
vprintf | rm | u
vfprintf | mrm | u
vsprintf | wrm | u
vsnprintf | wirm | u
__vsnprintf_chk | wiiirm | u
scanf | r. | u
fscanf | mr. | u
sscanf __isoc99_sscanf __isoc23_sscanf | rr. | u
puts perror remove unlink rmdir | r | u
putchar putchar_unlocked | i | u
getchar getchar_unlocked | | u
fputs fputs_unlocked | rm | u
fputc putc fputc_unlocked putc_unlocked ungetc | im | u
fgetc getc fgetc_unlocked getc_unlocked | m | u
fgets | xim | u
fwrite fwrite_unlocked | riim | u
fread fread_unlocked | wiim | u
fopen fopen64 | rr | uA
fdopen | ir | uA
tmpfile | | uA
fclose pclose | m | uf
fflush | m | u
fseek fseeko | mii | u
ftell ftello rewind feof ferror clearerr fileno | m | u
rename link symlink | rr | u
access mkdir chmod | ri | u
stat lstat stat64 lstat64 | rw | u
fstat fstat64 | iw | u
getenv | r | ur
exit | i | Nb
_exit _Exit | i | uN
abort __stack_chk_fail | | uNc
__assert_fail | rrir | uNc
__assert | rri | uNc
__chk_fail | | uNc
longjmp _longjmp siglongjmp __longjmp_chk | xi | N
setjmp _setjmp | x | t
sigsetjmp __sigsetjmp | xi | t
vfork | | t
time | w | uw
clock getpid getppid getuid geteuid getgid getegid | | uw
gettimeofday | wx | uw
clock_gettime | iw | uw
sched_yield | | u
read | iwi |
write | iri |
pread pread64 | iwii |
pwrite pwrite64 | irii |
pthread_mutex_lock pthread_mutex_unlock pthread_mutex_trylock pthread_mutex_destroy | m | u
pthread_self | | uwn
qsort | miix | b
bsearch | xxiix | b
_ZdlPv _ZdaPv | m | uwFf
_ZdlPvm _ZdaPvm _ZdlPvSt11align_val_t | mi | uwFf
_ZdlPvmSt11align_val_t | mii | uwFf
_Znwm _Znam | i | AF
_ZnwmSt11align_val_t _ZnamSt11align_val_t | ii | AF
_ZnwmRKSt9nothrow_t _ZnamRKSt9nothrow_t | ix | uAF
__cxa_allocate_exception | i | uwAa
__cxa_free_exception | m | uwaf
__cxa_throw | xxx | Nc
__cxa_rethrow | | Nc
__cxa_begin_catch | x | uw
__cxa_get_exception_ptr | x | uw
__cxa_pure_virtual __cxa_bad_cast __cxa_bad_typeid __cxa_throw_bad_array_new_length | | Nc
__cxa_guard_release __cxa_guard_abort | m | u
_ZSt9terminatev | | uNc
_Unwind_Resume | x | N
";

/// Functions the code generator or late passes may call without the module saying so: their definitions must stay visible.
const RUNTIME: &str = "memcpy memmove memset memcmp bcmp bzero strlen puts putchar fwrite fputc fputs
__stack_chk_fail __stack_chk_guard __tls_get_addr _Unwind_Resume __cxa_call_unexpected __cxa_begin_catch _ZSt9terminatev
__probestack __morestack __chkstk_ms __gxx_personality_v0 rust_eh_personality
sin cos tan asin acos atan atan2 sinh cosh tanh exp exp2 exp10 log log2 log10 pow fmod floor ceil trunc rint nearbyint round
roundeven lround llround lrint llrint fma fmin fmax fminimum fmaximum fminimum_num fmaximum_num ldexp frexp sincos sqrt modf
__divti3 __modti3 __udivti3 __umodti3 __multi3 __ashlti3 __ashrti3 __lshrti3 __muloti4 __mulodi4 __powisf2 __powidf2 __powixf2 __powitf2
__fixsfti __fixdfti __fixxfti __fixtfti __fixunssfti __fixunsdfti __fixunsxfti __fixunstfti __floattisf __floattidf __floattixf
__floattitf __floatuntisf __floatuntidf __floatuntixf __floatuntitf __extendhfsf2 __gnu_h2f_ieee __truncsfhf2 __truncdfhf2
__truncxfhf2 __trunctfhf2 __gnu_f2h_ieee __truncsfbf2 __truncdfbf2 __extendhfxf2 __extendhftf2 __addtf3 __subtf3 __multf3 __divtf3 __eqtf2 __netf2
__lttf2 __letf2 __gttf2 __getf2 __unordtf2 __extendsftf2 __extenddftf2 __extendxftf2 __trunctfsf2 __trunctfdf2 __trunctfxf2
__fixtfsi __fixtfdi __fixunstfsi __fixunstfdi __floatsitf __floatditf __floatunsitf __floatunditf
__cpu_model __cpu_indicator_init __popcountdi2 main _start _init _fini";

#[derive(Copy, Clone)]
struct Entry {
    params: &'static str,
    effects: &'static str,
}

fn table() -> &'static Map<&'static [u8], Entry> {
    static MAP: OnceLock<Map<&'static [u8], Entry>> = OnceLock::new();
    MAP.get_or_init(|| {
        let mut m = Map::default();
        for line in TABLE.lines() {
            let mut cols = line.split('|').map(str::trim);
            let (Some(names), Some(params), Some(effects)) = (cols.next(), cols.next(), cols.next()) else { continue };
            let e = Entry { params, effects };
            m.extend(names.split_whitespace().map(|n| (n.as_bytes(), e)));
        }
        m
    })
}

/// The entry of a function, float and long double forms of the math ones included.
fn find(name: &[u8]) -> Option<Entry> {
    let t = table();
    if let Some(&e) = t.get(name) {
        return Some(e);
    }
    let (last, base) = name.split_last()?;
    let e = *t.get(base)?;
    let math = !e.params.is_empty() && e.params.starts_with('i') && (e.effects.contains('E') || e.effects == "uwn" || base == b"modf" || base == b"frexp" || base == b"sincos");
    (math && matches!(last, b'f' | b'l') && !matches!(name, b"absl" | b"absf")).then_some(e)
}

/// Is there something about this function in the table?
pub fn is_known(name: &[u8]) -> bool {
    find(name).is_some() || is_throw(name)
}

/// True for a symbol compiled code may need although no instruction names it.
pub fn is_runtime(name: &[u8]) -> bool {
    static SET: OnceLock<util::Set<&'static [u8]>> = OnceLock::new();
    let set = SET.get_or_init(|| RUNTIME.split_whitespace().map(str::as_bytes).collect());
    set.contains(name)
        || matches!(name.split_last(), Some((b'f' | b'l', base)) if set.contains(base) && find(name).is_some())
}

/// Names whose presence means the program looks at errno, directly or through a message.
const ERRNO_READERS: [&[u8]; 14] = [
    b"__errno_location", b"errno", b"perror", b"err", b"errx", b"warn", b"verr", b"vwarn", b"error", b"syslog", b"__error", b"_errno",
    b"dlsym", b"strerror",
];

/// Writes on every known library function, and on the calls to them, what it does. `whole`: the module is the whole program.
pub fn annotate(m: &mut Module, whole: bool, threads: usize) -> bool {
    let mut uses_errno = !whole;
    // This module knows where errno is: for it, a function that sets errno writes memory like any other. (Elsewhere, nothing but a pointer to
    // errno received from another module could see it: not looked for.)
    let mut has_errno = false;
    let mut new_handler = !whole;
    for s in &m.ctx.syms {
        let name = m.ctx.bytes(s.name);
        uses_errno |= ERRNO_READERS.contains(&name);
        has_errno |= matches!(name, b"__errno_location" | b"errno" | b"__error" | b"_errno");
        // A replaced operator new or delete, or a handler, can do anything.
        new_handler |= name.starts_with(b"_ZSt15set_new_handler")
            || !s.is_decl() && (name.starts_with(b"_Zn") || name.starts_with(b"_Zd")) && table().contains_key(name);
    }
    let mut changed = false;
    for i in 0..m.ctx.syms.len() {
        let s = &m.ctx.syms[i];
        let SymKind::Func { sig, body: None, attrs } = s.kind else { continue };
        let name = m.ctx.bytes(s.name);
        if name == b"__errno_location" {
            // Declared `const`, but then functions that set errno could be skipped over when only the pointer is known.
            m.ctx.syms[i].kind =
                SymKind::Func { sig, body: None, attrs: attrs.without(FnAttr::READNONE).with(FnAttr::NOUNWIND | FnAttr::WILLRETURN) };
            changed = true;
            continue;
        }
        let Some(e) = find(name) else {
            if is_throw(name) && !attrs.has(FnAttr::NORETURN | FnAttr::COLD) {
                m.ctx.syms[i].kind = SymKind::Func { sig, body: None, attrs: attrs | FnAttr::NORETURN | FnAttr::COLD };
                changed = true;
            }
            continue;
        };
        if attrs.has(FnAttr::NOBUILTIN) && !e.effects.contains('F') {
            continue;
        }
        let mut new = m.ctx.get_sig(sig).clone();
        if !fits(&new, e.params) {
            continue;
        }
        let mut a = attrs | FnAttr::NORECURSE;
        for c in e.effects.chars() {
            a |= match c {
                'u' => FnAttr::NOUNWIND,
                'w' => FnAttr::WILLRETURN,
                'n' => FnAttr::READNONE,
                'r' => FnAttr::READONLY,
                'e' | 'E' if has_errno => FnAttr::NONE,
                'a' | 'e' => FnAttr::ARGMEMONLY,
                // A math function that may set errno: nothing else, so pure when nobody looks.
                'E' if !uses_errno => FnAttr::READNONE,
                'E' => FnAttr::ARGMEMONLY,
                'F' if !new_handler => FnAttr::ARGMEMONLY,
                'N' => FnAttr::NORETURN,
                'c' => FnAttr::COLD,
                'A' => FnAttr::ALLOC,
                't' => FnAttr::RETURNS_TWICE,
                _ => FnAttr::NONE,
            };
            if c == 'b' {
                a = a.without(FnAttr::NORECURSE);
            }
        }
        if a.has(FnAttr::ALLOC) {
            new.ret_attr.attrs |= ParamAttr::NOALIAS;
        }
        // What a call back does is not known.
        let nofree = if e.effects.contains(['f', 'b']) { ParamAttr::NONE } else { ParamAttr::NOFREE };
        let mut pa = new.param_attrs.to_vec();
        for (i, c) in e.params.chars().enumerate() {
            use ParamAttr as P;
            let p = match c {
                'r' => P::READONLY | P::NOCAPTURE,
                'w' => P::WRITEONLY | P::NOCAPTURE,
                'm' => P::NOCAPTURE,
                's' => P::READONLY,
                'd' => P::WRITEONLY,
                'D' => P::WRITEONLY | P::RETURNED,
                'E' => P::RETURNED,
                _ => continue,
            };
            if pa.len() <= i {
                pa.resize(i + 1, Param::default());
            }
            pa[i].attrs |= p | nofree;
        }
        new.param_attrs = pa.into();
        let id = m.ctx.sig(new);
        changed |= id != sig || a != attrs;
        m.ctx.syms[i].kind = SymKind::Func { sig: id, body: None, attrs: a };
    }
    // Even if nothing is new here: what declarations say must be on the calls before anything reads them.
    calls::refresh(m, threads);
    changed
}

/// std::__throw_length_error(char const*) and its family.
fn is_throw(name: &[u8]) -> bool {
    name.starts_with(b"_ZSt") && name.len() > 14 && {
        let rest = &name[4..];
        let digits = rest.iter().take_while(|c| c.is_ascii_digit()).count();
        rest[digits..].starts_with(b"__throw_")
    }
}

fn fits(s: &Sig, params: &str) -> bool {
    let (fixed, vararg) = params.strip_suffix('.').map_or((params, false), |p| (p, true));
    s.params.len() == fixed.len()
        && s.vararg == vararg
        && s.params.iter().zip(fixed.bytes()).all(|(t, c)| t.is_ptr() == (c != b'i'))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn names() {
        for n in ["strlen", "sinf", "powl", "malloc", "roundevenf", "sincosf", "fabsl"] {
            assert!(find(n.as_bytes()).is_some(), "{n}");
        }
        for n in ["strlenf", "absf", "mallocl", "foo", "", "l"] {
            assert!(find(n.as_bytes()).is_none(), "{n}");
        }
        assert!(is_runtime(b"memcpy") && is_runtime(b"sinf") && !is_runtime(b"strlenf") && !is_runtime(b"foo"));
        assert!(is_throw(b"_ZSt20__throw_length_errorPKc") && !is_throw(b"_ZSt4cout"));
        assert!(table().values().all(|e| e.params.chars().all(|c| "irwmsdDEx.".contains(c))));
        assert!(table().values().all(|e| e.effects.chars().all(|c| "uwnraeENcAFbtf".contains(c))));
    }
}
