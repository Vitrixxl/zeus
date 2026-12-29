//! What the code is made for.
use crate::flags;

flags! {
    /// x86-64 extensions. The baseline (x86-64-v1) has SSE and SSE2 only.
    Feat: u32 {
        SSE3 = 0, SSSE3 = 1, SSE41 = 2, SSE42 = 3, POPCNT = 4,
        AVX = 5, AVX2 = 6, FMA = 7, BMI1 = 8, BMI2 = 9, LZCNT = 10, MOVBE = 11, F16C = 12,
        ADX = 13, PCLMUL = 14, AES = 15, SHA = 16, CX16 = 17,
        AVXVNNI = 18,
    }
}

impl Feat {
    pub const V2: Feat =
        Feat(Feat::SSE3.0 | Feat::SSSE3.0 | Feat::SSE41.0 | Feat::SSE42.0 | Feat::POPCNT.0 | Feat::CX16.0);
    /// Haswell and later, Zen and later.
    pub const V3: Feat = Feat(
        Feat::V2.0
            | Feat::AVX.0
            | Feat::AVX2.0
            | Feat::FMA.0
            | Feat::BMI1.0
            | Feat::BMI2.0
            | Feat::LZCNT.0
            | Feat::MOVBE.0
            | Feat::F16C.0,
    );

    /// LLVM's names of the features in here, in bit order.
    pub fn names(self) -> impl Iterator<Item = &'static str> {
        const NAMES: [&str; 19] = [
            "sse3", "ssse3", "sse4.1", "sse4.2", "popcnt", "avx", "avx2", "fma", "bmi", "bmi2", "lzcnt", "movbe", "f16c",
            "adx", "pclmul", "aes", "sha", "cx16", "avxvnni",
        ];
        NAMES.into_iter().enumerate().filter(move |n| self.0 >> n.0 & 1 != 0).map(|n| n.1)
    }
    /// Those of the machine we run on.
    #[cfg(target_arch = "x86_64")]
    pub fn native() -> Feat {
        let mut f = Feat::NONE;
        macro_rules! detect { ($($n:tt $f:ident),*) => { $(if std::is_x86_feature_detected!($n) { f |= Feat::$f; })* }; }
        detect!("sse3" SSE3, "ssse3" SSSE3, "sse4.1" SSE41, "sse4.2" SSE42, "popcnt" POPCNT, "avx" AVX, "avx2" AVX2, "fma" FMA,
            "bmi1" BMI1, "bmi2" BMI2, "lzcnt" LZCNT, "movbe" MOVBE, "f16c" F16C, "adx" ADX, "pclmulqdq" PCLMUL, "aes" AES,
            "sha" SHA, "cmpxchg16b" CX16);
        f
    }
    /// Parses LLVM's feature names ("+avx2,-fma"), on top of `self`.
    pub fn parse(mut self, list: &str) -> Feat {
        for item in list.split(',') {
            let (on, name) = match item.split_at_checked(1) {
                Some(("+", n)) => (true, n),
                Some(("-", n)) => (false, n),
                _ => continue,
            };
            // Each feature implies the ones before it in its line.
            let f = match name {
                "sse3" => Feat::SSE3,
                "ssse3" => Feat::SSE3 | Feat::SSSE3,
                "sse4.1" => Feat::SSE3 | Feat::SSSE3 | Feat::SSE41,
                "sse4.2" => Feat::SSE3 | Feat::SSSE3 | Feat::SSE41 | Feat::SSE42,
                "popcnt" => Feat::POPCNT,
                "avx" => Feat(Feat::V2.0 & !Feat::POPCNT.0 & !Feat::CX16.0) | Feat::AVX,
                "avx2" => Feat(Feat::V2.0 & !Feat::POPCNT.0 & !Feat::CX16.0) | Feat::AVX | Feat::AVX2,
                "fma" => Feat(Feat::V2.0 & !Feat::POPCNT.0 & !Feat::CX16.0) | Feat::AVX | Feat::FMA,
                "bmi" => Feat::BMI1,
                "bmi2" => Feat::BMI2,
                "lzcnt" => Feat::LZCNT,
                "movbe" => Feat::MOVBE,
                "f16c" => Feat(Feat::V2.0 & !Feat::POPCNT.0 & !Feat::CX16.0) | Feat::AVX | Feat::F16C,
                "adx" => Feat::ADX,
                "pclmul" => Feat::PCLMUL,
                "aes" => Feat::AES,
                "sha" => Feat::SHA,
                "cx16" => Feat::CX16,
                "avxvnni" => Feat::AVXVNNI,
                _ => continue,
            };
            // Turning one off only removes that one, and what needs it is the caller's business (as clang lists them all).
            self = if on { self | f } else { self.without(Feat(1 << (31 - f.0.leading_zeros()))) };
        }
        self
    }
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Target {
    pub feat: Feat,
    /// Position-independent: other modules' symbols go through the GOT and the PLT.
    pub pic: bool,
    /// The output is an executable (static or PIE): symbols defined in it cannot be replaced.
    pub exe: bool,
}

impl Default for Target {
    fn default() -> Target {
        Target { feat: Feat::NONE, pic: true, exe: false }
    }
}

impl Target {
    /// Widest vector registers, in bits.
    pub fn vector_bits(&self) -> u32 {
        if self.feat.has(Feat::AVX2) { 256 } else { 128 }
    }
}
