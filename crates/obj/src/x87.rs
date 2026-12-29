//! The x87 unit: 80-bit floats on a stack of eight registers.
use crate::asm::*;

macro_rules! table {
    ($(#[$m:meta])* $name:ident $rows:ident { $($(#[$vm:meta])* $v:ident $att:literal $intel:literal $a:literal $b:literal),* $(,)? }) => {
        $(#[$m])*
        #[derive(Copy, Clone, PartialEq, Eq, Hash, Debug)]
        #[repr(u8)]
        pub enum $name { $($(#[$vm])* $v),* }
        impl $name {
            pub const ALL: &[$name] = &[$($name::$v),*];
            /// AT&T name, Intel name, two opcode bytes.
            pub fn row(self) -> (&'static str, &'static str, u8, u8) { $rows[self as usize] }
        }
        static $rows: &[(&str, &str, u8, u8)] = &[$(($att, $intel, $a, $b)),*];
    };
}

table!(
    /// With a memory operand; the number is its size in bits. (Opcode, extension.)
    X87m MEM {
        Fld32 "flds" "fld" 0xd9 0, Fld64 "fldl" "fld" 0xdd 0, Fld80 "fldt" "fld" 0xdb 5,
        Fst32 "fsts" "fst" 0xd9 2, Fst64 "fstl" "fst" 0xdd 2,
        Fstp32 "fstps" "fstp" 0xd9 3, Fstp64 "fstpl" "fstp" 0xdd 3, Fstp80 "fstpt" "fstp" 0xdb 7,
        Fild16 "filds" "fild" 0xdf 0, Fild32 "fildl" "fild" 0xdb 0, Fild64 "fildll" "fild" 0xdf 5,
        Fist16 "fists" "fist" 0xdf 2, Fist32 "fistl" "fist" 0xdb 2,
        Fistp16 "fistps" "fistp" 0xdf 3, Fistp32 "fistpl" "fistp" 0xdb 3, Fistp64 "fistpll" "fistp" 0xdf 7,
        Fisttp16 "fisttps" "fisttp" 0xdf 1, Fisttp32 "fisttpl" "fisttp" 0xdb 1, Fisttp64 "fisttpll" "fisttp" 0xdd 1,
        Fadd32 "fadds" "fadd" 0xd8 0, Fadd64 "faddl" "fadd" 0xdc 0,
        Fmul32 "fmuls" "fmul" 0xd8 1, Fmul64 "fmull" "fmul" 0xdc 1,
        Fcom32 "fcoms" "fcom" 0xd8 2, Fcom64 "fcoml" "fcom" 0xdc 2,
        Fcomp32 "fcomps" "fcomp" 0xd8 3, Fcomp64 "fcompl" "fcomp" 0xdc 3,
        Fsub32 "fsubs" "fsub" 0xd8 4, Fsub64 "fsubl" "fsub" 0xdc 4,
        Fsubr32 "fsubrs" "fsubr" 0xd8 5, Fsubr64 "fsubrl" "fsubr" 0xdc 5,
        Fdiv32 "fdivs" "fdiv" 0xd8 6, Fdiv64 "fdivl" "fdiv" 0xdc 6,
        Fdivr32 "fdivrs" "fdivr" 0xd8 7, Fdivr64 "fdivrl" "fdivr" 0xdc 7,
        Fiadd16 "fiadds" "fiadd" 0xde 0, Fiadd32 "fiaddl" "fiadd" 0xda 0,
        Fimul16 "fimuls" "fimul" 0xde 1, Fimul32 "fimull" "fimul" 0xda 1,
        Fisub16 "fisubs" "fisub" 0xde 4, Fisub32 "fisubl" "fisub" 0xda 4,
        Fidiv16 "fidivs" "fidiv" 0xde 6, Fidiv32 "fidivl" "fidiv" 0xda 6,
        Fldcw "fldcw" "fldcw" 0xd9 5, Fnstcw "fnstcw" "fnstcw" 0xd9 7, FnstswM "fnstsw" "fnstsw" 0xdd 7,
        Fldenv "fldenv" "fldenv" 0xd9 4, Fnstenv "fnstenv" "fnstenv" 0xd9 6,
        Fnsave "fnsave" "fnsave" 0xdd 6, Frstor "frstor" "frstor" 0xdd 4,
    }
);

table!(
    /// With a stack register `st(i)`. (First byte, second byte of st(0).) `P`: pops afterwards.
    X87 REG {
        /// push st(i)
        Fld "fld" "fld" 0xd9 0xc0, Fxch "fxch" "fxch" 0xd9 0xc8,
        /// st(i) = st(0)
        Fst "fst" "fst" 0xdd 0xd0, Fstp "fstp" "fstp" 0xdd 0xd8, Ffree "ffree" "ffree" 0xdd 0xc0,
        /// st(0) = st(0) op st(i); r: operands reversed
        Fadd "fadd" "fadd" 0xd8 0xc0, Fmul "fmul" "fmul" 0xd8 0xc8, Fsub "fsub" "fsub" 0xd8 0xe0, Fsubr "fsubr" "fsubr" 0xd8 0xe8,
        Fdiv "fdiv" "fdiv" 0xd8 0xf0, Fdivr "fdivr" "fdivr" 0xd8 0xf8,
        /// st(i) = st(i) op st(0); r: operands reversed. AT&T exchanges the names of these.
        FaddTo "fadd" "fadd" 0xdc 0xc0, FmulTo "fmul" "fmul" 0xdc 0xc8, FsubTo "fsubr" "fsub" 0xdc 0xe8, FsubrTo "fsub" "fsubr" 0xdc 0xe0,
        FdivTo "fdivr" "fdiv" 0xdc 0xf8, FdivrTo "fdiv" "fdivr" 0xdc 0xf0,
        Faddp "faddp" "faddp" 0xde 0xc0, Fmulp "fmulp" "fmulp" 0xde 0xc8, Fsubp "fsubrp" "fsubp" 0xde 0xe8, Fsubrp "fsubp" "fsubrp" 0xde 0xe0,
        Fdivp "fdivrp" "fdivp" 0xde 0xf8, Fdivrp "fdivp" "fdivrp" 0xde 0xf0,
        /// Compare st(0) with st(i) and set ZF, PF, CF as ucomisd does.
        Fucomi "fucomi" "fucomi" 0xdb 0xe8, Fucomip "fucomip" "fucomip" 0xdf 0xe8, Fcomi "fcomi" "fcomi" 0xdb 0xf0, Fcomip "fcomip" "fcomip" 0xdf 0xf0,
        Fucom "fucom" "fucom" 0xdd 0xe0, Fucomp "fucomp" "fucomp" 0xdd 0xe8, Fcom "fcom" "fcom" 0xd8 0xd0, Fcomp "fcomp" "fcomp" 0xd8 0xd8,
        /// st(0) = st(i) if below, equal, below or equal, unordered, and their contraries
        Fcmovb "fcmovb" "fcmovb" 0xda 0xc0, Fcmove "fcmove" "fcmove" 0xda 0xc8, Fcmovbe "fcmovbe" "fcmovbe" 0xda 0xd0, Fcmovu "fcmovu" "fcmovu" 0xda 0xd8,
        Fcmovnb "fcmovnb" "fcmovnb" 0xdb 0xc0, Fcmovne "fcmovne" "fcmovne" 0xdb 0xc8, Fcmovnbe "fcmovnbe" "fcmovnbe" 0xdb 0xd0, Fcmovnu "fcmovnu" "fcmovnu" 0xdb 0xd8,
    }
);

table!(
    /// Without operand.
    X87z NONE {
        Fchs "fchs" "fchs" 0xd9 0xe0, Fabs "fabs" "fabs" 0xd9 0xe1, Ftst "ftst" "ftst" 0xd9 0xe4, Fxam "fxam" "fxam" 0xd9 0xe5,
        Fld1 "fld1" "fld1" 0xd9 0xe8, Fldl2t "fldl2t" "fldl2t" 0xd9 0xe9, Fldl2e "fldl2e" "fldl2e" 0xd9 0xea, Fldpi "fldpi" "fldpi" 0xd9 0xeb,
        Fldlg2 "fldlg2" "fldlg2" 0xd9 0xec, Fldln2 "fldln2" "fldln2" 0xd9 0xed, Fldz "fldz" "fldz" 0xd9 0xee,
        F2xm1 "f2xm1" "f2xm1" 0xd9 0xf0, Fyl2x "fyl2x" "fyl2x" 0xd9 0xf1, Fptan "fptan" "fptan" 0xd9 0xf2, Fpatan "fpatan" "fpatan" 0xd9 0xf3,
        Fxtract "fxtract" "fxtract" 0xd9 0xf4, Fprem1 "fprem1" "fprem1" 0xd9 0xf5, Fdecstp "fdecstp" "fdecstp" 0xd9 0xf6,
        Fincstp "fincstp" "fincstp" 0xd9 0xf7, Fprem "fprem" "fprem" 0xd9 0xf8, Fyl2xp1 "fyl2xp1" "fyl2xp1" 0xd9 0xf9,
        Fsqrt "fsqrt" "fsqrt" 0xd9 0xfa, Fsincos "fsincos" "fsincos" 0xd9 0xfb, Frndint "frndint" "frndint" 0xd9 0xfc,
        Fscale "fscale" "fscale" 0xd9 0xfd, Fsin "fsin" "fsin" 0xd9 0xfe, Fcos "fcos" "fcos" 0xd9 0xff, Fnop "fnop" "fnop" 0xd9 0xd0,
        Fninit "fninit" "fninit" 0xdb 0xe3, Fnclex "fnclex" "fnclex" 0xdb 0xe2, Fucompp "fucompp" "fucompp" 0xda 0xe9, Fcompp "fcompp" "fcompp" 0xde 0xd9,
        /// The status word in ax.
        FnstswAx "fnstsw" "fnstsw" 0xdf 0xe0,
    }
);

impl Asm {
    pub fn x87_m(&mut self, op: X87m, m: Mem) {
        let (_, _, a, n) = op.row();
        self.enc(opc(0, 0, a), false, false, n, m.into(), 0);
    }
    /// `i`: stack register, 0 to 7.
    pub fn x87(&mut self, op: X87, i: u8) {
        let (_, _, a, b) = op.row();
        self.raw(&[a, b + i]);
    }
    pub fn x87_z(&mut self, op: X87z) {
        let (_, _, a, b) = op.row();
        self.raw(&[a, b]);
    }
    /// Loads (or stores) the SSE control word, 32 bits.
    pub fn mxcsr(&mut self, load: bool, m: Mem) {
        if self.vex {
            self.enc_vex(opc(0, 1, 0xae), false, false, 3 - load as u8, 0, m.into(), 0);
        } else {
            self.enc(opc(0, 1, 0xae), false, false, 3 - load as u8, m.into(), 0);
        }
    }
}
