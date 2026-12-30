//! SSE and AVX instructions: one table row each, one method per operand shape. With [`Asm::vex`] the VEX form of the same
//! instruction is used; without it `d` must be `s1` (two-operand form).
//!
//! `y`: 256-bit form (ymm). Registers are [`Reg`] 16 to 31, or 0 to 15 where the instruction takes an integer register.
use crate::asm::*;
use zeus_ir::{Feat, flags};

flags! {
    /// Shape of an instruction, besides its opcode.
    VFl: u32 {
        /// Commutative (scalar ones: in the low lane only, the others come from s1).
        C = 0,
        /// Takes an immediate byte.
        I = 1,
        /// Scalar, or 128 bits only.
        S = 2,
        /// Only exists in VEX form.
        N = 3,
        /// rm is an xmm even in the 256-bit form.
        RX = 4,
        /// Same, with a memory operand half as wide as the destination.
        H = 5,
        /// The destination is an xmm even in the 256-bit form.
        DX = 6,
        /// rm, when a register, is an integer one.
        GM = 7,
        /// The register operand is an integer one.
        GR = 8,
        /// rm must be memory.
        MO = 9,
        /// rm must be a register.
        RO = 10,
        /// Only exists in 256-bit form.
        YO = 11,
        /// VEX.W or REX.W.
        W1 = 12,
        /// Its memory operand never needs to be aligned.
        U = 13,
        /// Only a store: `v_store`, `v_store_i`.
        ST = 14,
        /// Only exists without VEX.
        L = 15,
        /// Blend by a mask register: `v_blend`. (The second opcode is the VEX one, in map 3.)
        B = 16,
        /// Gather, and its variants with a narrow index or a narrow destination.
        GA = 17, HX = 18, HD = 19,
        /// Masked move.
        MM = 20,
        /// Store from a ymm to an xmm or 128 bits.
        HS = 21,
        /// Shift by an immediate; the opcode extension is in the three bits above.
        SH = 22,
    }
}

/// What the table says of an instruction.
pub struct Row {
    /// Without the `v` of the VEX form, unless it only has that one.
    pub name: &'static str,
    pub pp: u8,
    pub map: u8,
    pub op: u8,
    pub flags: VFl,
    mem: u8,
    /// Needed for the legacy form (for the VEX one with [`VFl::N`]).
    pub feat: Feat,
    /// Needed for the 256-bit form; NONE when there is none.
    pub feat_y: Feat,
    /// Second opcode: that of the store.
    pub store: (u8, u8),
}

macro_rules! table {
    ($($(#[$m:meta])* $v:ident $name:literal $pp:ident $map:literal $op:literal, $($f:ident)|+, $mem:literal, $feat:ident, $y:ident
        $(, $spp:ident $sop:literal)?;)*) => {
        #[derive(Copy, Clone, PartialEq, Eq, Hash, Debug)]
        #[repr(u16)]
        pub enum V { $($(#[$m])* $v),* }
        impl V {
            pub const ALL: &[V] = &[$(V::$v),*];
        }
        static ROWS: &[Row] = &[$({
            #[allow(unused_mut, unused_assignments)]
            let mut store = (0, 0);
            $(store = (consts::$spp, $sop);)?
            Row { name: $name, pp: consts::$pp, map: $map, op: $op, flags: VFl(0 $(| consts::$f)+), mem: $mem,
                feat: consts::$feat, feat_y: consts::$y, store }
        }),*];
    };
}

/// Short names for the table.
#[allow(non_upper_case_globals)]
mod consts {
    use super::VFl;
    use zeus_ir::Feat;
    pub const NP: u8 = 0;
    pub const P66: u8 = 0x66;
    pub const PF3: u8 = 0xf3;
    pub const PF2: u8 = 0xf2;
    macro_rules! same { ($t:ident $u:ty: $($n:ident)*) => { $(pub const $n: $u = <$t>::$n.0 as $u;)* }; }
    same!(VFl u32: C I S N RX H DX GM GR MO RO YO W1 U ST L B GA HX HD MM HS);
    pub const NO: u32 = 0;
    pub const SH2: u32 = VFl::SH.0 | 2 << 24;
    pub const SH3: u32 = VFl::SH.0 | 3 << 24;
    pub const SH4: u32 = VFl::SH.0 | 4 << 24;
    pub const SH6: u32 = VFl::SH.0 | 6 << 24;
    pub const SH7: u32 = VFl::SH.0 | 7 << 24;
    macro_rules! feats { ($($n:ident)*) => { $(pub const $n: Feat = Feat::$n;)* }; }
    feats!(SSE3 SSSE3 SSE41 SSE42 AVX AVX2 FMA F16C AES PCLMUL SHA AVXVNNI);
    pub const SSE2: Feat = Feat::NONE;
    pub const NOY: Feat = Feat::NONE;
}

table! {
    // Moves. `v2` loads (or copies), `v_store` stores.
    Movaps "movaps" NP 1 0x28, NO, 0, SSE2, AVX, NP 0x29;
    Movapd "movapd" P66 1 0x28, NO, 0, SSE2, AVX, P66 0x29;
    Movups "movups" NP 1 0x10, U, 0, SSE2, AVX, NP 0x11;
    Movupd "movupd" P66 1 0x10, U, 0, SSE2, AVX, P66 0x11;
    Movdqa "movdqa" P66 1 0x6f, NO, 0, SSE2, AVX, P66 0x7f;
    Movdqu "movdqu" PF3 1 0x6f, U, 0, SSE2, AVX, PF3 0x7f;
    // From memory: clears the rest (`v2`). Between registers: `v`, low lane of rm, the rest of s1.
    Movss "movss" PF3 1 0x10, S, 4, SSE2, NOY, PF3 0x11;
    Movsd "movsd" PF2 1 0x10, S, 8, SSE2, NOY, PF2 0x11;
    // Half of a register, with memory: `v` loads (the other half comes from s1), `v_store` stores.
    Movlps "movlps" NP 1 0x12, MO|S, 8, SSE2, NOY, NP 0x13;
    Movhps "movhps" NP 1 0x16, MO|S, 8, SSE2, NOY, NP 0x17;
    Movlpd "movlpd" P66 1 0x12, MO|S, 8, SSE2, NOY, P66 0x13;
    Movhpd "movhpd" P66 1 0x16, MO|S, 8, SSE2, NOY, P66 0x17;
    Movhlps "movhlps" NP 1 0x12, RO|S, 0, SSE2, NOY;
    Movlhps "movlhps" NP 1 0x16, RO|S, 0, SSE2, NOY;
    Movddup "movddup" PF2 1 0x12, NO, 8, SSE3, AVX;
    Movshdup "movshdup" PF3 1 0x16, NO, 0, SSE3, AVX;
    Movsldup "movsldup" PF3 1 0x12, NO, 0, SSE3, AVX;
    Lddqu "lddqu" PF2 1 0xf0, U|MO, 0, SSE3, AVX;
    // Integer registers: 32 bits (Movd) or 64 (MovqG). `v2` to xmm, clearing the rest; `v_store` from it.
    Movd "movd" P66 1 0x6e, S|GM, 4, SSE2, NOY, P66 0x7e;
    MovqG "movq" P66 1 0x6e, S|GM|W1, 8, SSE2, NOY, P66 0x7e;
    // Low 64 bits between xmm or with memory, clearing the rest.
    Movq "movq" PF3 1 0x7e, S, 8, SSE2, NOY, P66 0xd6;
    Movntps "movntps" NP 1 0x00, ST, 0, SSE2, AVX, NP 0x2b;
    Movntpd "movntpd" P66 1 0x00, ST, 0, SSE2, AVX, P66 0x2b;
    Movntdq "movntdq" P66 1 0x00, ST, 0, SSE2, AVX, P66 0xe7;
    Movntdqa "movntdqa" P66 2 0x2a, MO, 0, SSE41, AVX2;
    Movmskps "movmskps" NP 1 0x50, RO|GR, 0, SSE2, AVX;
    Movmskpd "movmskpd" P66 1 0x50, RO|GR, 0, SSE2, AVX;
    Pmovmskb "pmovmskb" P66 1 0xd7, RO|GR, 0, SSE2, AVX2;
    Maskmovdqu "maskmovdqu" P66 1 0xf7, RO|S, 0, SSE2, NOY;
    // Float arithmetic.
    Addps "addps" NP 1 0x58, C, 0, SSE2, AVX;
    Addpd "addpd" P66 1 0x58, C, 0, SSE2, AVX;
    Addss "addss" PF3 1 0x58, S|C, 4, SSE2, NOY;
    Addsd "addsd" PF2 1 0x58, S|C, 8, SSE2, NOY;
    Mulps "mulps" NP 1 0x59, C, 0, SSE2, AVX;
    Mulpd "mulpd" P66 1 0x59, C, 0, SSE2, AVX;
    Mulss "mulss" PF3 1 0x59, S|C, 4, SSE2, NOY;
    Mulsd "mulsd" PF2 1 0x59, S|C, 8, SSE2, NOY;
    Subps "subps" NP 1 0x5c, NO, 0, SSE2, AVX;
    Subpd "subpd" P66 1 0x5c, NO, 0, SSE2, AVX;
    Subss "subss" PF3 1 0x5c, S, 4, SSE2, NOY;
    Subsd "subsd" PF2 1 0x5c, S, 8, SSE2, NOY;
    Divps "divps" NP 1 0x5e, NO, 0, SSE2, AVX;
    Divpd "divpd" P66 1 0x5e, NO, 0, SSE2, AVX;
    Divss "divss" PF3 1 0x5e, S, 4, SSE2, NOY;
    Divsd "divsd" PF2 1 0x5e, S, 8, SSE2, NOY;
    Minps "minps" NP 1 0x5d, NO, 0, SSE2, AVX;
    Minpd "minpd" P66 1 0x5d, NO, 0, SSE2, AVX;
    Minss "minss" PF3 1 0x5d, S, 4, SSE2, NOY;
    Minsd "minsd" PF2 1 0x5d, S, 8, SSE2, NOY;
    Maxps "maxps" NP 1 0x5f, NO, 0, SSE2, AVX;
    Maxpd "maxpd" P66 1 0x5f, NO, 0, SSE2, AVX;
    Maxss "maxss" PF3 1 0x5f, S, 4, SSE2, NOY;
    Maxsd "maxsd" PF2 1 0x5f, S, 8, SSE2, NOY;
    // Packed: `v2`; scalar: `v`, the upper lanes come from s1.
    Sqrtps "sqrtps" NP 1 0x51, NO, 0, SSE2, AVX;
    Sqrtpd "sqrtpd" P66 1 0x51, NO, 0, SSE2, AVX;
    Sqrtss "sqrtss" PF3 1 0x51, S, 4, SSE2, NOY;
    Sqrtsd "sqrtsd" PF2 1 0x51, S, 8, SSE2, NOY;
    Rcpps "rcpps" NP 1 0x53, NO, 0, SSE2, AVX;
    Rcpss "rcpss" PF3 1 0x53, S, 4, SSE2, NOY;
    Rsqrtps "rsqrtps" NP 1 0x52, NO, 0, SSE2, AVX;
    Rsqrtss "rsqrtss" PF3 1 0x52, S, 4, SSE2, NOY;
    Andps "andps" NP 1 0x54, C, 0, SSE2, AVX;
    Andpd "andpd" P66 1 0x54, C, 0, SSE2, AVX;
    Andnps "andnps" NP 1 0x55, NO, 0, SSE2, AVX;
    Andnpd "andnpd" P66 1 0x55, NO, 0, SSE2, AVX;
    Orps "orps" NP 1 0x56, C, 0, SSE2, AVX;
    Orpd "orpd" P66 1 0x56, C, 0, SSE2, AVX;
    Xorps "xorps" NP 1 0x57, C, 0, SSE2, AVX;
    Xorpd "xorpd" P66 1 0x57, C, 0, SSE2, AVX;
    // Predicate as immediate: 0 eq, 1 lt, 2 le, 3 unordered, 4 neq, 5 nlt, 6 nle, 7 ordered; up to 31 with VEX.
    Cmpps "cmpps" NP 1 0xc2, I, 0, SSE2, AVX;
    Cmppd "cmppd" P66 1 0xc2, I, 0, SSE2, AVX;
    Cmpss "cmpss" PF3 1 0xc2, I|S, 4, SSE2, NOY;
    Cmpsd "cmpsd" PF2 1 0xc2, I|S, 8, SSE2, NOY;
    Ucomiss "ucomiss" NP 1 0x2e, S, 4, SSE2, NOY;
    Ucomisd "ucomisd" P66 1 0x2e, S, 8, SSE2, NOY;
    Comiss "comiss" NP 1 0x2f, S, 4, SSE2, NOY;
    Comisd "comisd" P66 1 0x2f, S, 8, SSE2, NOY;
    Haddps "haddps" PF2 1 0x7c, NO, 0, SSE3, AVX;
    Haddpd "haddpd" P66 1 0x7c, NO, 0, SSE3, AVX;
    Hsubps "hsubps" PF2 1 0x7d, NO, 0, SSE3, AVX;
    Hsubpd "hsubpd" P66 1 0x7d, NO, 0, SSE3, AVX;
    Addsubps "addsubps" PF2 1 0xd0, NO, 0, SSE3, AVX;
    Addsubpd "addsubpd" P66 1 0xd0, NO, 0, SSE3, AVX;
    Dpps "dpps" P66 3 0x40, I|C, 0, SSE41, AVX;
    Dppd "dppd" P66 3 0x41, I|C, 0, SSE41, NOY;
    // Rounding: 0 nearest even, 1 down, 2 up, 3 to zero, 4 current mode; + 8 no inexact exception.
    Roundps "roundps" P66 3 0x08, I, 0, SSE41, AVX;
    Roundpd "roundpd" P66 3 0x09, I, 0, SSE41, AVX;
    Roundss "roundss" P66 3 0x0a, I|S, 4, SSE41, NOY;
    Roundsd "roundsd" P66 3 0x0b, I|S, 8, SSE41, NOY;
    // Conversions. H: one side is half as wide as the other.
    Cvtps2pd "cvtps2pd" NP 1 0x5a, H, 8, SSE2, AVX;
    Cvtpd2ps "cvtpd2ps" P66 1 0x5a, DX, 0, SSE2, AVX;
    Cvtss2sd "cvtss2sd" PF3 1 0x5a, S, 4, SSE2, NOY;
    Cvtsd2ss "cvtsd2ss" PF2 1 0x5a, S, 8, SSE2, NOY;
    Cvtdq2ps "cvtdq2ps" NP 1 0x5b, NO, 0, SSE2, AVX;
    Cvtps2dq "cvtps2dq" P66 1 0x5b, NO, 0, SSE2, AVX;
    Cvttps2dq "cvttps2dq" PF3 1 0x5b, NO, 0, SSE2, AVX;
    Cvtdq2pd "cvtdq2pd" PF3 1 0xe6, H, 8, SSE2, AVX;
    Cvttpd2dq "cvttpd2dq" P66 1 0xe6, DX, 0, SSE2, AVX;
    Cvtpd2dq "cvtpd2dq" PF2 1 0xe6, DX, 0, SSE2, AVX;
    Cvtsi2ss "cvtsi2ss" PF3 1 0x2a, S|GM, 4, SSE2, NOY;
    Cvtsi2ssQ "cvtsi2ss" PF3 1 0x2a, S|GM|W1, 8, SSE2, NOY;
    Cvtsi2sd "cvtsi2sd" PF2 1 0x2a, S|GM, 4, SSE2, NOY;
    Cvtsi2sdQ "cvtsi2sd" PF2 1 0x2a, S|GM|W1, 8, SSE2, NOY;
    Cvttss2si "cvttss2si" PF3 1 0x2c, S|GR, 4, SSE2, NOY;
    Cvttss2siQ "cvttss2si" PF3 1 0x2c, S|GR|W1, 4, SSE2, NOY;
    Cvtss2si "cvtss2si" PF3 1 0x2d, S|GR, 4, SSE2, NOY;
    Cvtss2siQ "cvtss2si" PF3 1 0x2d, S|GR|W1, 4, SSE2, NOY;
    Cvttsd2si "cvttsd2si" PF2 1 0x2c, S|GR, 8, SSE2, NOY;
    Cvttsd2siQ "cvttsd2si" PF2 1 0x2c, S|GR|W1, 8, SSE2, NOY;
    Cvtsd2si "cvtsd2si" PF2 1 0x2d, S|GR, 8, SSE2, NOY;
    Cvtsd2siQ "cvtsd2si" PF2 1 0x2d, S|GR|W1, 8, SSE2, NOY;
    Vcvtph2ps "vcvtph2ps" P66 2 0x13, N|H, 8, F16C, F16C;
    Vcvtps2ph "vcvtps2ph" P66 3 0x00, N|ST|I|HS, 8, F16C, F16C, P66 0x1d;
    // Float shuffles.
    Shufps "shufps" NP 1 0xc6, I, 0, SSE2, AVX;
    Shufpd "shufpd" P66 1 0xc6, I, 0, SSE2, AVX;
    Unpcklps "unpcklps" NP 1 0x14, NO, 0, SSE2, AVX;
    Unpcklpd "unpcklpd" P66 1 0x14, NO, 0, SSE2, AVX;
    Unpckhps "unpckhps" NP 1 0x15, NO, 0, SSE2, AVX;
    Unpckhpd "unpckhpd" P66 1 0x15, NO, 0, SSE2, AVX;
    Insertps "insertps" P66 3 0x21, I|S, 4, SSE41, NOY;
    Extractps "extractps" P66 3 0x00, I|ST|S|GM, 4, SSE41, NOY, P66 0x17;
    Blendps "blendps" P66 3 0x0c, I, 0, SSE41, AVX;
    Blendpd "blendpd" P66 3 0x0d, I, 0, SSE41, AVX;
    // `v_blend`: takes rm where the sign bit of the mask lane is set.
    Blendvps "blendvps" P66 2 0x14, B, 0, SSE41, AVX, P66 0x4a;
    Blendvpd "blendvpd" P66 2 0x15, B, 0, SSE41, AVX, P66 0x4b;
    Pblendvb "pblendvb" P66 2 0x10, B, 0, SSE41, AVX2, P66 0x4c;
    // Integer arithmetic.
    Paddb "paddb" P66 1 0xfc, C, 0, SSE2, AVX2;
    Paddw "paddw" P66 1 0xfd, C, 0, SSE2, AVX2;
    Paddd "paddd" P66 1 0xfe, C, 0, SSE2, AVX2;
    Paddq "paddq" P66 1 0xd4, C, 0, SSE2, AVX2;
    Psubb "psubb" P66 1 0xf8, NO, 0, SSE2, AVX2;
    Psubw "psubw" P66 1 0xf9, NO, 0, SSE2, AVX2;
    Psubd "psubd" P66 1 0xfa, NO, 0, SSE2, AVX2;
    Psubq "psubq" P66 1 0xfb, NO, 0, SSE2, AVX2;
    Paddsb "paddsb" P66 1 0xec, C, 0, SSE2, AVX2;
    Paddsw "paddsw" P66 1 0xed, C, 0, SSE2, AVX2;
    Paddusb "paddusb" P66 1 0xdc, C, 0, SSE2, AVX2;
    Paddusw "paddusw" P66 1 0xdd, C, 0, SSE2, AVX2;
    Psubsb "psubsb" P66 1 0xe8, NO, 0, SSE2, AVX2;
    Psubsw "psubsw" P66 1 0xe9, NO, 0, SSE2, AVX2;
    Psubusb "psubusb" P66 1 0xd8, NO, 0, SSE2, AVX2;
    Psubusw "psubusw" P66 1 0xd9, NO, 0, SSE2, AVX2;
    Pmullw "pmullw" P66 1 0xd5, C, 0, SSE2, AVX2;
    Pmulhw "pmulhw" P66 1 0xe5, C, 0, SSE2, AVX2;
    Pmulhuw "pmulhuw" P66 1 0xe4, C, 0, SSE2, AVX2;
    Pmuludq "pmuludq" P66 1 0xf4, C, 0, SSE2, AVX2;
    Pmaddwd "pmaddwd" P66 1 0xf5, C, 0, SSE2, AVX2;
    Psadbw "psadbw" P66 1 0xf6, C, 0, SSE2, AVX2;
    Pavgb "pavgb" P66 1 0xe0, C, 0, SSE2, AVX2;
    Pavgw "pavgw" P66 1 0xe3, C, 0, SSE2, AVX2;
    Pminub "pminub" P66 1 0xda, C, 0, SSE2, AVX2;
    Pminsw "pminsw" P66 1 0xea, C, 0, SSE2, AVX2;
    Pmaxub "pmaxub" P66 1 0xde, C, 0, SSE2, AVX2;
    Pmaxsw "pmaxsw" P66 1 0xee, C, 0, SSE2, AVX2;
    Pand "pand" P66 1 0xdb, C, 0, SSE2, AVX2;
    Pandn "pandn" P66 1 0xdf, NO, 0, SSE2, AVX2;
    Por "por" P66 1 0xeb, C, 0, SSE2, AVX2;
    Pxor "pxor" P66 1 0xef, C, 0, SSE2, AVX2;
    Pcmpeqb "pcmpeqb" P66 1 0x74, C, 0, SSE2, AVX2;
    Pcmpeqw "pcmpeqw" P66 1 0x75, C, 0, SSE2, AVX2;
    Pcmpeqd "pcmpeqd" P66 1 0x76, C, 0, SSE2, AVX2;
    Pcmpgtb "pcmpgtb" P66 1 0x64, NO, 0, SSE2, AVX2;
    Pcmpgtw "pcmpgtw" P66 1 0x65, NO, 0, SSE2, AVX2;
    Pcmpgtd "pcmpgtd" P66 1 0x66, NO, 0, SSE2, AVX2;
    Phaddw "phaddw" P66 2 0x01, NO, 0, SSSE3, AVX2;
    Phaddd "phaddd" P66 2 0x02, NO, 0, SSSE3, AVX2;
    Phaddsw "phaddsw" P66 2 0x03, NO, 0, SSSE3, AVX2;
    Pmaddubsw "pmaddubsw" P66 2 0x04, NO, 0, SSSE3, AVX2;
    Phsubw "phsubw" P66 2 0x05, NO, 0, SSSE3, AVX2;
    Phsubd "phsubd" P66 2 0x06, NO, 0, SSSE3, AVX2;
    Phsubsw "phsubsw" P66 2 0x07, NO, 0, SSSE3, AVX2;
    Psignb "psignb" P66 2 0x08, NO, 0, SSSE3, AVX2;
    Psignw "psignw" P66 2 0x09, NO, 0, SSSE3, AVX2;
    Psignd "psignd" P66 2 0x0a, NO, 0, SSSE3, AVX2;
    Pmulhrsw "pmulhrsw" P66 2 0x0b, C, 0, SSSE3, AVX2;
    Pabsb "pabsb" P66 2 0x1c, NO, 0, SSSE3, AVX2;
    Pabsw "pabsw" P66 2 0x1d, NO, 0, SSSE3, AVX2;
    Pabsd "pabsd" P66 2 0x1e, NO, 0, SSSE3, AVX2;
    Pmuldq "pmuldq" P66 2 0x28, C, 0, SSE41, AVX2;
    Pcmpeqq "pcmpeqq" P66 2 0x29, C, 0, SSE41, AVX2;
    Pminsb "pminsb" P66 2 0x38, C, 0, SSE41, AVX2;
    Pminsd "pminsd" P66 2 0x39, C, 0, SSE41, AVX2;
    Pminuw "pminuw" P66 2 0x3a, C, 0, SSE41, AVX2;
    Pminud "pminud" P66 2 0x3b, C, 0, SSE41, AVX2;
    Pmaxsb "pmaxsb" P66 2 0x3c, C, 0, SSE41, AVX2;
    Pmaxsd "pmaxsd" P66 2 0x3d, C, 0, SSE41, AVX2;
    Pmaxuw "pmaxuw" P66 2 0x3e, C, 0, SSE41, AVX2;
    Pmaxud "pmaxud" P66 2 0x3f, C, 0, SSE41, AVX2;
    Pmulld "pmulld" P66 2 0x40, C, 0, SSE41, AVX2;
    Phminposuw "phminposuw" P66 2 0x41, NO, 0, SSE41, NOY;
    Pcmpgtq "pcmpgtq" P66 2 0x37, NO, 0, SSE42, AVX2;
    Ptest "ptest" P66 2 0x17, NO, 0, SSE41, AVX;
    Mpsadbw "mpsadbw" P66 3 0x42, I, 0, SSE41, AVX2;
    // Shifts by the low 64 bits of an xmm (`v`), or of an immediate (`v_shift_i`).
    Psllw "psllw" P66 1 0xf1, RX, 16, SSE2, AVX2;
    PsllwI "psllw" P66 1 0x71, SH6|I|RO, 0, SSE2, AVX2;
    Pslld "pslld" P66 1 0xf2, RX, 16, SSE2, AVX2;
    PslldI "pslld" P66 1 0x72, SH6|I|RO, 0, SSE2, AVX2;
    Psllq "psllq" P66 1 0xf3, RX, 16, SSE2, AVX2;
    PsllqI "psllq" P66 1 0x73, SH6|I|RO, 0, SSE2, AVX2;
    Psrlw "psrlw" P66 1 0xd1, RX, 16, SSE2, AVX2;
    PsrlwI "psrlw" P66 1 0x71, SH2|I|RO, 0, SSE2, AVX2;
    Psrld "psrld" P66 1 0xd2, RX, 16, SSE2, AVX2;
    PsrldI "psrld" P66 1 0x72, SH2|I|RO, 0, SSE2, AVX2;
    Psrlq "psrlq" P66 1 0xd3, RX, 16, SSE2, AVX2;
    PsrlqI "psrlq" P66 1 0x73, SH2|I|RO, 0, SSE2, AVX2;
    Psraw "psraw" P66 1 0xe1, RX, 16, SSE2, AVX2;
    PsrawI "psraw" P66 1 0x71, SH4|I|RO, 0, SSE2, AVX2;
    Psrad "psrad" P66 1 0xe2, RX, 16, SSE2, AVX2;
    PsradI "psrad" P66 1 0x72, SH4|I|RO, 0, SSE2, AVX2;
    Pslldq "pslldq" P66 1 0x73, SH7|I|RO, 0, SSE2, AVX2;
    Psrldq "psrldq" P66 1 0x73, SH3|I|RO, 0, SSE2, AVX2;
    // Integer shuffles. On ymm, all but the last group work inside each 128-bit half.
    Packsswb "packsswb" P66 1 0x63, NO, 0, SSE2, AVX2;
    Packssdw "packssdw" P66 1 0x6b, NO, 0, SSE2, AVX2;
    Packuswb "packuswb" P66 1 0x67, NO, 0, SSE2, AVX2;
    Punpcklbw "punpcklbw" P66 1 0x60, NO, 0, SSE2, AVX2;
    Punpcklwd "punpcklwd" P66 1 0x61, NO, 0, SSE2, AVX2;
    Punpckldq "punpckldq" P66 1 0x62, NO, 0, SSE2, AVX2;
    Punpcklqdq "punpcklqdq" P66 1 0x6c, NO, 0, SSE2, AVX2;
    Punpckhbw "punpckhbw" P66 1 0x68, NO, 0, SSE2, AVX2;
    Punpckhwd "punpckhwd" P66 1 0x69, NO, 0, SSE2, AVX2;
    Punpckhdq "punpckhdq" P66 1 0x6a, NO, 0, SSE2, AVX2;
    Punpckhqdq "punpckhqdq" P66 1 0x6d, NO, 0, SSE2, AVX2;
    Packusdw "packusdw" P66 2 0x2b, NO, 0, SSE41, AVX2;
    Pshufd "pshufd" P66 1 0x70, I, 0, SSE2, AVX2;
    Pshufhw "pshufhw" PF3 1 0x70, I, 0, SSE2, AVX2;
    Pshuflw "pshuflw" PF2 1 0x70, I, 0, SSE2, AVX2;
    Pshufb "pshufb" P66 2 0x00, NO, 0, SSSE3, AVX2;
    Palignr "palignr" P66 3 0x0f, I, 0, SSSE3, AVX2;
    Pblendw "pblendw" P66 3 0x0e, I, 0, SSE41, AVX2;
    Pmovsxbw "pmovsxbw" P66 2 0x20, H, 8, SSE41, AVX2;
    Pmovsxbd "pmovsxbd" P66 2 0x21, H, 4, SSE41, AVX2;
    Pmovsxbq "pmovsxbq" P66 2 0x22, H, 2, SSE41, AVX2;
    Pmovsxwd "pmovsxwd" P66 2 0x23, H, 8, SSE41, AVX2;
    Pmovsxwq "pmovsxwq" P66 2 0x24, H, 4, SSE41, AVX2;
    Pmovsxdq "pmovsxdq" P66 2 0x25, H, 8, SSE41, AVX2;
    Pmovzxbw "pmovzxbw" P66 2 0x30, H, 8, SSE41, AVX2;
    Pmovzxbd "pmovzxbd" P66 2 0x31, H, 4, SSE41, AVX2;
    Pmovzxbq "pmovzxbq" P66 2 0x32, H, 2, SSE41, AVX2;
    Pmovzxwd "pmovzxwd" P66 2 0x33, H, 8, SSE41, AVX2;
    Pmovzxwq "pmovzxwq" P66 2 0x34, H, 4, SSE41, AVX2;
    Pmovzxdq "pmovzxdq" P66 2 0x35, H, 8, SSE41, AVX2;
    // `vi` inserts an integer register or memory in a lane, `v_store_i` extracts one (Pextrw2: SSE2, to a register only).
    Pinsrb "pinsrb" P66 3 0x20, I|S|GM, 1, SSE41, NOY;
    Pinsrw "pinsrw" P66 1 0xc4, I|S|GM, 2, SSE2, NOY;
    Pinsrd "pinsrd" P66 3 0x22, I|S|GM, 4, SSE41, NOY;
    Pinsrq "pinsrq" P66 3 0x22, I|S|GM|W1, 8, SSE41, NOY;
    Pextrb "pextrb" P66 3 0x00, I|ST|S|GM, 1, SSE41, NOY, P66 0x14;
    Pextrw "pextrw" P66 3 0x00, I|ST|S|GM, 2, SSE41, NOY, P66 0x15;
    Pextrd "pextrd" P66 3 0x00, I|ST|S|GM, 4, SSE41, NOY, P66 0x16;
    Pextrq "pextrq" P66 3 0x00, I|ST|S|GM|W1, 8, SSE41, NOY, P66 0x16;
    Pextrw2 "pextrw" P66 1 0xc5, I|S|GR|RO, 2, SSE2, NOY;
    // Strings, cryptography.
    Pcmpestrm "pcmpestrm" P66 3 0x60, I|S|U, 16, SSE42, NOY;
    Pcmpestri "pcmpestri" P66 3 0x61, I|S|U, 16, SSE42, NOY;
    Pcmpistrm "pcmpistrm" P66 3 0x62, I|S|U, 16, SSE42, NOY;
    Pcmpistri "pcmpistri" P66 3 0x63, I|S|U, 16, SSE42, NOY;
    Aesimc "aesimc" P66 2 0xdb, NO, 0, AES, NOY;
    Aesenc "aesenc" P66 2 0xdc, NO, 0, AES, NOY;
    Aesenclast "aesenclast" P66 2 0xdd, NO, 0, AES, NOY;
    Aesdec "aesdec" P66 2 0xde, NO, 0, AES, NOY;
    Aesdeclast "aesdeclast" P66 2 0xdf, NO, 0, AES, NOY;
    Aeskeygenassist "aeskeygenassist" P66 3 0xdf, I, 0, AES, NOY;
    Pclmulqdq "pclmulqdq" P66 3 0x44, I, 0, PCLMUL, NOY;
    Sha1nexte "sha1nexte" NP 2 0xc8, L, 0, SHA, NOY;
    Sha1msg1 "sha1msg1" NP 2 0xc9, L, 0, SHA, NOY;
    Sha1msg2 "sha1msg2" NP 2 0xca, L, 0, SHA, NOY;
    Sha256rnds2 "sha256rnds2" NP 2 0xcb, L, 0, SHA, NOY;
    // Only from assembly.
    Gf2p8mulb "gf2p8mulb" P66 2 0xcf, NO, 0, SSE2, AVX2;
    Gf2p8affineqb "gf2p8affineqb" P66 3 0xce, I|L, 0, SSE2, NOY;
    Gf2p8affineinvqb "gf2p8affineinvqb" P66 3 0xcf, I|L, 0, SSE2, NOY;
    Sha256msg1 "sha256msg1" NP 2 0xcc, L, 0, SHA, NOY;
    Sha256msg2 "sha256msg2" NP 2 0xcd, L, 0, SHA, NOY;
    Sha1rnds4 "sha1rnds4" NP 3 0xcc, I|L, 0, SHA, NOY;
    // AVX only from here. Broadcasts read memory, or (AVX2) the low lane of an xmm.
    Vbroadcastss "vbroadcastss" P66 2 0x18, N|RX, 4, AVX, AVX;
    Vbroadcastsd "vbroadcastsd" P66 2 0x19, N|RX|YO, 8, AVX, AVX;
    Vbroadcastf128 "vbroadcastf128" P66 2 0x1a, N|MO|YO, 16, AVX, AVX;
    Vbroadcasti128 "vbroadcasti128" P66 2 0x5a, N|MO|YO, 16, AVX2, AVX2;
    Vpbroadcastb "vpbroadcastb" P66 2 0x78, N|RX, 1, AVX2, AVX2;
    Vpbroadcastw "vpbroadcastw" P66 2 0x79, N|RX, 2, AVX2, AVX2;
    Vpbroadcastd "vpbroadcastd" P66 2 0x58, N|RX, 4, AVX2, AVX2;
    Vpbroadcastq "vpbroadcastq" P66 2 0x59, N|RX, 8, AVX2, AVX2;
    Vpermilps "vpermilps" P66 2 0x0c, N, 0, AVX, AVX;
    Vpermilpd "vpermilpd" P66 2 0x0d, N, 0, AVX, AVX;
    VpermilpsI "vpermilps" P66 3 0x04, N|I, 0, AVX, AVX;
    VpermilpdI "vpermilpd" P66 3 0x05, N|I, 0, AVX, AVX;
    Vtestps "vtestps" P66 2 0x0e, N, 0, AVX, AVX;
    Vtestpd "vtestpd" P66 2 0x0f, N, 0, AVX, AVX;
    // Whole register: 128-bit halves (immediate), 64-bit lanes (immediate), 32-bit lanes (indices in s1).
    Vperm2f128 "vperm2f128" P66 3 0x06, N|I|YO, 0, AVX, AVX;
    Vperm2i128 "vperm2i128" P66 3 0x46, N|I|YO, 0, AVX2, AVX2;
    Vinsertf128 "vinsertf128" P66 3 0x18, N|I|YO|RX, 16, AVX, AVX;
    Vinserti128 "vinserti128" P66 3 0x38, N|I|YO|RX, 16, AVX2, AVX2;
    Vextractf128 "vextractf128" P66 3 0x00, N|I|YO|ST|HS, 16, AVX, AVX, P66 0x19;
    Vextracti128 "vextracti128" P66 3 0x00, N|I|YO|ST|HS, 16, AVX2, AVX2, P66 0x39;
    Vpermq "vpermq" P66 3 0x00, N|I|YO|W1, 0, AVX2, AVX2;
    Vpermpd "vpermpd" P66 3 0x01, N|I|YO|W1, 0, AVX2, AVX2;
    Vpermd "vpermd" P66 2 0x36, N|YO, 0, AVX2, AVX2;
    Vpermps "vpermps" P66 2 0x16, N|YO, 0, AVX2, AVX2;
    Vpblendd "vpblendd" P66 3 0x02, N|I, 0, AVX2, AVX2;
    // Shifts by a count per lane.
    Vpsllvd "vpsllvd" P66 2 0x47, N, 0, AVX2, AVX2;
    Vpsllvq "vpsllvq" P66 2 0x47, N|W1, 0, AVX2, AVX2;
    Vpsrlvd "vpsrlvd" P66 2 0x45, N, 0, AVX2, AVX2;
    Vpsrlvq "vpsrlvq" P66 2 0x45, N|W1, 0, AVX2, AVX2;
    Vpsravd "vpsravd" P66 2 0x46, N, 0, AVX2, AVX2;
    // Masked by the sign bit of each lane of s1: `v` loads zeros where off, `v_mask_store` stores.
    Vmaskmovps "vmaskmovps" P66 2 0x2c, N|MO|MM, 0, AVX, AVX, P66 0x2e;
    Vmaskmovpd "vmaskmovpd" P66 2 0x2d, N|MO|MM, 0, AVX, AVX, P66 0x2f;
    Vpmaskmovd "vpmaskmovd" P66 2 0x8c, N|MO|MM, 0, AVX2, AVX2, P66 0x8e;
    Vpmaskmovq "vpmaskmovq" P66 2 0x8c, N|MO|MM|W1, 0, AVX2, AVX2, P66 0x8e;
    // `v_gather`. First letter: index size, second: element size.
    Vpgatherdd "vpgatherdd" P66 2 0x90, N|MO|GA, 4, AVX2, AVX2;
    Vpgatherdq "vpgatherdq" P66 2 0x90, N|MO|GA|W1|HX, 8, AVX2, AVX2;
    Vpgatherqd "vpgatherqd" P66 2 0x91, N|MO|GA|HD, 4, AVX2, AVX2;
    Vpgatherqq "vpgatherqq" P66 2 0x91, N|MO|GA|W1, 8, AVX2, AVX2;
    Vgatherdps "vgatherdps" P66 2 0x92, N|MO|GA, 4, AVX2, AVX2;
    Vgatherdpd "vgatherdpd" P66 2 0x92, N|MO|GA|W1|HX, 8, AVX2, AVX2;
    Vgatherqps "vgatherqps" P66 2 0x93, N|MO|GA|HD, 4, AVX2, AVX2;
    Vgatherqpd "vgatherqpd" P66 2 0x93, N|MO|GA|W1, 8, AVX2, AVX2;
    // AVX-VNNI: d += dot products of s1 and rm.
    Vpdpbusd "vpdpbusd" P66 2 0x50, N, 0, AVXVNNI, AVXVNNI;
    Vpdpbusds "vpdpbusds" P66 2 0x51, N, 0, AVXVNNI, AVXVNNI;
    Vpdpwssd "vpdpwssd" P66 2 0x52, N, 0, AVXVNNI, AVXVNNI;
    Vpdpwssds "vpdpwssds" P66 2 0x53, N, 0, AVXVNNI, AVXVNNI;
    // d, s1, rm: 132 is d = d*rm + s1, 213 is d = s1*d + rm, 231 is d = s1*rm + d.
    Vfmaddsub132ps "vfmaddsub132ps" P66 2 0x96, N, 0, FMA, FMA;
    Vfmaddsub132pd "vfmaddsub132pd" P66 2 0x96, N|W1, 0, FMA, FMA;
    Vfmaddsub213ps "vfmaddsub213ps" P66 2 0xa6, N, 0, FMA, FMA;
    Vfmaddsub213pd "vfmaddsub213pd" P66 2 0xa6, N|W1, 0, FMA, FMA;
    Vfmaddsub231ps "vfmaddsub231ps" P66 2 0xb6, N, 0, FMA, FMA;
    Vfmaddsub231pd "vfmaddsub231pd" P66 2 0xb6, N|W1, 0, FMA, FMA;
    Vfmsubadd132ps "vfmsubadd132ps" P66 2 0x97, N, 0, FMA, FMA;
    Vfmsubadd132pd "vfmsubadd132pd" P66 2 0x97, N|W1, 0, FMA, FMA;
    Vfmsubadd213ps "vfmsubadd213ps" P66 2 0xa7, N, 0, FMA, FMA;
    Vfmsubadd213pd "vfmsubadd213pd" P66 2 0xa7, N|W1, 0, FMA, FMA;
    Vfmsubadd231ps "vfmsubadd231ps" P66 2 0xb7, N, 0, FMA, FMA;
    Vfmsubadd231pd "vfmsubadd231pd" P66 2 0xb7, N|W1, 0, FMA, FMA;
    Vfmadd132ps "vfmadd132ps" P66 2 0x98, N, 0, FMA, FMA;
    Vfmadd132pd "vfmadd132pd" P66 2 0x98, N|W1, 0, FMA, FMA;
    Vfmadd132ss "vfmadd132ss" P66 2 0x99, N|S, 4, FMA, NOY;
    Vfmadd132sd "vfmadd132sd" P66 2 0x99, N|S|W1, 8, FMA, NOY;
    Vfmadd213ps "vfmadd213ps" P66 2 0xa8, N, 0, FMA, FMA;
    Vfmadd213pd "vfmadd213pd" P66 2 0xa8, N|W1, 0, FMA, FMA;
    Vfmadd213ss "vfmadd213ss" P66 2 0xa9, N|S, 4, FMA, NOY;
    Vfmadd213sd "vfmadd213sd" P66 2 0xa9, N|S|W1, 8, FMA, NOY;
    Vfmadd231ps "vfmadd231ps" P66 2 0xb8, N, 0, FMA, FMA;
    Vfmadd231pd "vfmadd231pd" P66 2 0xb8, N|W1, 0, FMA, FMA;
    Vfmadd231ss "vfmadd231ss" P66 2 0xb9, N|S, 4, FMA, NOY;
    Vfmadd231sd "vfmadd231sd" P66 2 0xb9, N|S|W1, 8, FMA, NOY;
    Vfmsub132ps "vfmsub132ps" P66 2 0x9a, N, 0, FMA, FMA;
    Vfmsub132pd "vfmsub132pd" P66 2 0x9a, N|W1, 0, FMA, FMA;
    Vfmsub132ss "vfmsub132ss" P66 2 0x9b, N|S, 4, FMA, NOY;
    Vfmsub132sd "vfmsub132sd" P66 2 0x9b, N|S|W1, 8, FMA, NOY;
    Vfmsub213ps "vfmsub213ps" P66 2 0xaa, N, 0, FMA, FMA;
    Vfmsub213pd "vfmsub213pd" P66 2 0xaa, N|W1, 0, FMA, FMA;
    Vfmsub213ss "vfmsub213ss" P66 2 0xab, N|S, 4, FMA, NOY;
    Vfmsub213sd "vfmsub213sd" P66 2 0xab, N|S|W1, 8, FMA, NOY;
    Vfmsub231ps "vfmsub231ps" P66 2 0xba, N, 0, FMA, FMA;
    Vfmsub231pd "vfmsub231pd" P66 2 0xba, N|W1, 0, FMA, FMA;
    Vfmsub231ss "vfmsub231ss" P66 2 0xbb, N|S, 4, FMA, NOY;
    Vfmsub231sd "vfmsub231sd" P66 2 0xbb, N|S|W1, 8, FMA, NOY;
    Vfnmadd132ps "vfnmadd132ps" P66 2 0x9c, N, 0, FMA, FMA;
    Vfnmadd132pd "vfnmadd132pd" P66 2 0x9c, N|W1, 0, FMA, FMA;
    Vfnmadd132ss "vfnmadd132ss" P66 2 0x9d, N|S, 4, FMA, NOY;
    Vfnmadd132sd "vfnmadd132sd" P66 2 0x9d, N|S|W1, 8, FMA, NOY;
    Vfnmadd213ps "vfnmadd213ps" P66 2 0xac, N, 0, FMA, FMA;
    Vfnmadd213pd "vfnmadd213pd" P66 2 0xac, N|W1, 0, FMA, FMA;
    Vfnmadd213ss "vfnmadd213ss" P66 2 0xad, N|S, 4, FMA, NOY;
    Vfnmadd213sd "vfnmadd213sd" P66 2 0xad, N|S|W1, 8, FMA, NOY;
    Vfnmadd231ps "vfnmadd231ps" P66 2 0xbc, N, 0, FMA, FMA;
    Vfnmadd231pd "vfnmadd231pd" P66 2 0xbc, N|W1, 0, FMA, FMA;
    Vfnmadd231ss "vfnmadd231ss" P66 2 0xbd, N|S, 4, FMA, NOY;
    Vfnmadd231sd "vfnmadd231sd" P66 2 0xbd, N|S|W1, 8, FMA, NOY;
    Vfnmsub132ps "vfnmsub132ps" P66 2 0x9e, N, 0, FMA, FMA;
    Vfnmsub132pd "vfnmsub132pd" P66 2 0x9e, N|W1, 0, FMA, FMA;
    Vfnmsub132ss "vfnmsub132ss" P66 2 0x9f, N|S, 4, FMA, NOY;
    Vfnmsub132sd "vfnmsub132sd" P66 2 0x9f, N|S|W1, 8, FMA, NOY;
    Vfnmsub213ps "vfnmsub213ps" P66 2 0xae, N, 0, FMA, FMA;
    Vfnmsub213pd "vfnmsub213pd" P66 2 0xae, N|W1, 0, FMA, FMA;
    Vfnmsub213ss "vfnmsub213ss" P66 2 0xaf, N|S, 4, FMA, NOY;
    Vfnmsub213sd "vfnmsub213sd" P66 2 0xaf, N|S|W1, 8, FMA, NOY;
    Vfnmsub231ps "vfnmsub231ps" P66 2 0xbe, N, 0, FMA, FMA;
    Vfnmsub231pd "vfnmsub231pd" P66 2 0xbe, N|W1, 0, FMA, FMA;
    Vfnmsub231ss "vfnmsub231ss" P66 2 0xbf, N|S, 4, FMA, NOY;
    Vfnmsub231sd "vfnmsub231sd" P66 2 0xbf, N|S|W1, 8, FMA, NOY;
}

impl V {
    #[inline]
    pub fn row(self) -> &'static Row {
        &ROWS[self as usize]
    }
    /// Bytes read or written by the memory operand.
    pub fn mem_bytes(self, y: bool) -> u32 {
        let r = self.row();
        match (r.mem, y) {
            (0, false) => 16,
            (0, true) => 32,
            // movddup reads one lane, but all of a ymm.
            (_, true) if self == V::Movddup => 32,
            (m, true) if r.flags.has(VFl::H) || self == V::Vcvtps2ph => m as u32 * 2,
            (m, _) => m as u32,
        }
    }
    /// Can this instruction read memory of any alignment? (The VEX forms always can, but for movaps, movapd, movdqa and the
    /// non-temporal ones.)
    pub fn unaligned_ok(self, vex: bool) -> bool {
        let r = self.row();
        match self {
            V::Movaps | V::Movapd | V::Movdqa | V::Movntps | V::Movntpd | V::Movntdq | V::Movntdqa => false,
            _ => vex || r.flags.has(VFl::U) || r.mem != 0 && r.mem < 16,
        }
    }
    /// Does the target have this form?
    pub fn exists(self, have: Feat, y: bool) -> bool {
        let r = self.row();
        let vex = have.has(Feat::AVX);
        if y {
            r.feat_y != Feat::NONE && have.has(r.feat_y)
        } else {
            have.has(r.feat) && !r.flags.has(VFl::YO) && (vex || !r.flags.has(VFl::N))
        }
    }
}

/// With memory, both movq do the same and the xmm one is shorter.
fn short_movq(op: V, rm: Rm) -> V {
    if op == V::MovqG && matches!(rm, Rm::M(_)) { V::Movq } else { op }
}

impl Asm {
    #[inline]
    fn v_enc(&mut self, r: &Row, o: Opc, y: bool, reg: u8, s1: u8, rm: Rm, tail: u8) {
        let w = r.flags.has(VFl::W1);
        if self.vex && !r.flags.has(VFl::L) {
            debug_assert!(!y || r.feat_y != Feat::NONE, "{}: no 256-bit form", r.name);
            self.enc_vex(o, w, y, reg & 15, s1 & 15, rm, tail);
        } else {
            debug_assert!(!y && !r.flags.has(VFl::N), "{} needs AVX", r.name);
            self.enc(o, w, false, reg & 15, rm, tail);
        }
    }
    /// `d = s1 op rm`
    pub fn v(&mut self, op: V, y: bool, d: Reg, mut s1: Reg, rm: impl Into<Rm>) {
        let (r, mut rm) = (op.row(), rm.into());
        debug_assert!(self.vex || d == s1 || r.flags.has(VFl::L) && d == s1, "{}: d must be s1", r.name);
        if let Rm::R(x) = rm
            && self.vex
            && r.map == 1
            && r.flags.0 & (VFl::C | VFl::S).0 == VFl::C.0
            && x.hw() >= 8
            && s1.hw() < 8
        {
            // One byte shorter this way round.
            (s1, rm) = (x, Rm::R(s1));
        }
        if let Rm::R(x) = rm
            && self.vex
            && matches!(op, V::Movss | V::Movsd)
            && x.hw() >= 8
            && d.hw() < 8
        {
            return self.v_enc(r, opc(r.store.0, 1, r.store.1), y, x.0, s1.0, Rm::R(d), 0);
        }
        self.v_enc(r, opc(r.pp, r.map, r.op), y, d.0, s1.0, rm, 0);
    }
    /// `d = s1 op rm`, with an immediate.
    pub fn vi(&mut self, op: V, y: bool, d: Reg, s1: Reg, rm: impl Into<Rm>, imm: u8) {
        let r = op.row();
        debug_assert!(self.vex && !r.flags.has(VFl::L) || d == s1, "{}: d must be s1", r.name);
        self.v_enc(r, opc(r.pp, r.map, r.op), y, d.0, s1.0, rm.into(), 1);
        self.u8(imm);
    }
    /// `d = op rm`: moves, conversions, comparisons to flags.
    pub fn v2(&mut self, op: V, y: bool, d: Reg, rm: impl Into<Rm>) {
        let rm = rm.into();
        let r = short_movq(op, rm).row();
        if let Rm::R(x) = rm
            && self.vex
            && x.hw() >= 8
            && d.hw() < 8
            && r.map == 1
            && r.store.1 != 0
            && (r.mem == 0 || op == V::Movq)
        {
            // One byte shorter as a store.
            return self.v_enc(r, opc(r.store.0, 1, r.store.1), y, x.0, 0, Rm::R(d), 0);
        }
        self.v_enc(r, opc(r.pp, r.map, r.op), y, d.0, 0, rm, 0);
    }
    /// `d = op rm`, with an immediate.
    pub fn v2i(&mut self, op: V, y: bool, d: Reg, rm: impl Into<Rm>, imm: u8) {
        let r = op.row();
        self.v_enc(r, opc(r.pp, r.map, r.op), y, d.0, 0, rm.into(), 1);
        self.u8(imm);
    }
    /// `m = s`
    pub fn v_store(&mut self, op: V, y: bool, m: impl Into<Rm>, s: Reg) {
        let m = m.into();
        let r = short_movq(op, m).row();
        debug_assert!(r.store.1 != 0, "{} is not a store", r.name);
        self.v_enc(r, opc(r.store.0, r.map, r.store.1), y, s.0, 0, m, 0);
    }
    /// `m = op s`, with an immediate: extractions. `m` can be a register.
    pub fn v_store_i(&mut self, op: V, y: bool, m: impl Into<Rm>, s: Reg, imm: u8) {
        let r = op.row();
        debug_assert!(r.store.1 != 0, "{} is not a store", r.name);
        self.v_enc(r, opc(r.store.0, r.map, r.store.1), y, s.0, 0, m.into(), 1);
        self.u8(imm);
    }
    /// `d = s` shifted by `n` (the `...I` instructions, Pslldq, Psrldq).
    pub fn v_shift_i(&mut self, op: V, y: bool, d: Reg, s: Reg, n: u8) {
        let r = op.row();
        debug_assert!(r.flags.has(VFl::SH) && (self.vex || d == s));
        self.v_enc(r, opc(r.pp, r.map, r.op), y, (r.flags.0 >> 24) as u8, d.0, Rm::R(if self.vex { s } else { d }), 1);
        self.u8(n);
    }
    /// `d = mask < 0 ? rm : s1`, lane by lane. Without VEX the mask must be xmm0.
    pub fn v_blend(&mut self, op: V, y: bool, d: Reg, s1: Reg, rm: impl Into<Rm>, mask: Reg) {
        let r = op.row();
        if self.vex {
            self.v_enc(r, opc(r.pp, 3, r.store.1), y, d.0, s1.0, rm.into(), 1);
            self.u8(mask.hw() << 4);
        } else {
            debug_assert!(mask == XMM0 && d == s1);
            self.v_enc(r, opc(r.pp, r.map, r.op), y, d.0, 0, rm.into(), 0);
        }
    }
    /// Loads the lanes of `d` whose mask is negative from `m`, whose index is a vector register. Clears the mask. `d`, the
    /// index and the mask must be three different registers. `y`: the wider of index and result is a ymm.
    pub fn v_gather(&mut self, op: V, y: bool, d: Reg, m: Mem, mask: Reg) {
        let r = op.row();
        // The encoder takes bit 3 of the index for the prefix and the low three for the SIB, as for integer registers.
        self.v_enc(r, opc(r.pp, r.map, r.op), y, d.0, mask.0, Rm::M(m), 0);
    }
    /// Stores the lanes of `s` whose mask is negative.
    pub fn v_mask_store(&mut self, op: V, y: bool, m: Mem, mask: Reg, s: Reg) {
        let r = op.row();
        self.v_enc(r, opc(r.store.0, r.map, r.store.1), y, s.0, mask.0, Rm::M(m), 0);
    }
}
