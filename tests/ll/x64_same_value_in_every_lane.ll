; `_mm_set1_epi8(x)`: sixteen insertions of one number are one, and a shuffle (x64, `build_vector`): 50 instructions one after the other before (brotli, 5 %).
; Bytes, words, 32 and 64 bits, floats, 256 bits, one lane that is not the same, one that is not given.
@.f = private constant [14 x i8] c"%016lx %016lx\00"
@.n = private constant [2 x i8] c"\0A\00"
declare i32 @printf(ptr, ...)
define <16 x i8> @b16(i8 %x) noinline {
  %a0 = insertelement <16 x i8> poison, i8 %x, i32 0
  %a1 = insertelement <16 x i8> %a0, i8 %x, i32 1
  %a2 = insertelement <16 x i8> %a1, i8 %x, i32 2
  %a3 = insertelement <16 x i8> %a2, i8 %x, i32 3
  %a4 = insertelement <16 x i8> %a3, i8 %x, i32 4
  %a5 = insertelement <16 x i8> %a4, i8 %x, i32 5
  %a6 = insertelement <16 x i8> %a5, i8 %x, i32 6
  %a7 = insertelement <16 x i8> %a6, i8 %x, i32 7
  %a8 = insertelement <16 x i8> %a7, i8 %x, i32 8
  %a9 = insertelement <16 x i8> %a8, i8 %x, i32 9
  %a10 = insertelement <16 x i8> %a9, i8 %x, i32 10
  %a11 = insertelement <16 x i8> %a10, i8 %x, i32 11
  %a12 = insertelement <16 x i8> %a11, i8 %x, i32 12
  %a13 = insertelement <16 x i8> %a12, i8 %x, i32 13
  %a14 = insertelement <16 x i8> %a13, i8 %x, i32 14
  %a15 = insertelement <16 x i8> %a14, i8 %x, i32 15
  ret <16 x i8> %a15
}
define <8 x i16> @w8(i16 %x) noinline {
  %a0 = insertelement <8 x i16> undef, i16 %x, i32 7
  %a1 = insertelement <8 x i16> %a0, i16 %x, i32 6
  %a2 = insertelement <8 x i16> %a1, i16 %x, i32 5
  %a3 = insertelement <8 x i16> %a2, i16 %x, i32 4
  %a4 = insertelement <8 x i16> %a3, i16 %x, i32 3
  %a5 = insertelement <8 x i16> %a4, i16 %x, i32 2
  %a6 = insertelement <8 x i16> %a5, i16 %x, i32 1
  %a7 = insertelement <8 x i16> %a6, i16 %x, i32 0
  ret <8 x i16> %a7
}
define <8 x i16> @other(i16 %x, i16 %y) noinline {
  %a0 = insertelement <8 x i16> zeroinitializer, i16 %x, i32 0
  %a1 = insertelement <8 x i16> %a0, i16 %x, i32 1
  %a2 = insertelement <8 x i16> %a1, i16 %x, i32 2
  %a3 = insertelement <8 x i16> %a2, i16 %y, i32 3
  %a4 = insertelement <8 x i16> %a3, i16 %x, i32 4
  %a6 = insertelement <8 x i16> %a4, i16 %x, i32 6
  %a7 = insertelement <8 x i16> %a6, i16 %x, i32 7
  ret <8 x i16> %a7
}
define <4 x i32> @d4(i32 %x) noinline {
  %a0 = insertelement <4 x i32> poison, i32 %x, i32 0
  %a1 = insertelement <4 x i32> %a0, i32 %x, i32 1
  %a2 = insertelement <4 x i32> %a1, i32 %x, i32 2
  %a3 = insertelement <4 x i32> %a2, i32 %x, i32 3
  ret <4 x i32> %a3
}
define <4 x float> @f4(float %x) noinline {
  %a0 = insertelement <4 x float> poison, float %x, i32 0
  %a1 = insertelement <4 x float> %a0, float %x, i32 1
  %a2 = insertelement <4 x float> %a1, float %x, i32 2
  %a3 = insertelement <4 x float> %a2, float %x, i32 3
  ret <4 x float> %a3
}
define void @wide(i32 %x, double %y, ptr %p) noinline {
  %a0 = insertelement <8 x i32> poison, i32 %x, i32 0
  %a1 = insertelement <8 x i32> %a0, i32 %x, i32 1
  %a2 = insertelement <8 x i32> %a1, i32 %x, i32 2
  %a3 = insertelement <8 x i32> %a2, i32 %x, i32 3
  %a4 = insertelement <8 x i32> %a3, i32 %x, i32 4
  %a5 = insertelement <8 x i32> %a4, i32 %x, i32 5
  %a6 = insertelement <8 x i32> %a5, i32 %x, i32 6
  %a7 = insertelement <8 x i32> %a6, i32 %x, i32 7
  store <8 x i32> %a7, ptr %p, align 4
  %b0 = insertelement <4 x double> poison, double %y, i32 0
  %b1 = insertelement <4 x double> %b0, double %y, i32 1
  %b2 = insertelement <4 x double> %b1, double %y, i32 2
  %b3 = insertelement <4 x double> %b2, double %y, i32 3
  %q = getelementptr i8, ptr %p, i64 32
  store <4 x double> %b3, ptr %q, align 8
  ret void
}
define void @show(<2 x i64> %v) noinline {
  %a = extractelement <2 x i64> %v, i32 0
  %b = extractelement <2 x i64> %v, i32 1
  %x = call i32 (ptr, ...) @printf(ptr @.f, i64 %a, i64 %b)
  %y = call i32 (ptr, ...) @printf(ptr @.n)
  ret void
}
define i32 @main() {
  %a = call <16 x i8> @b16(i8 -91)
  %a1 = bitcast <16 x i8> %a to <2 x i64>
  call void @show(<2 x i64> %a1)
  %b = call <8 x i16> @w8(i16 4660)
  %b1 = bitcast <8 x i16> %b to <2 x i64>
  call void @show(<2 x i64> %b1)
  %c = call <8 x i16> @other(i16 4660, i16 -1)
  %c1 = bitcast <8 x i16> %c to <2 x i64>
  call void @show(<2 x i64> %c1)
  %d = call <4 x i32> @d4(i32 305419896)
  %d1 = bitcast <4 x i32> %d to <2 x i64>
  call void @show(<2 x i64> %d1)
  %e = call <4 x float> @f4(float 1.5)
  %e1 = bitcast <4 x float> %e to <2 x i64>
  call void @show(<2 x i64> %e1)
  %m = alloca [8 x i64], align 32
  call void @wide(i32 -559038737, double 2.25, ptr %m)
  %w1 = load <2 x i64>, ptr %m
  call void @show(<2 x i64> %w1)
  %p2 = getelementptr i8, ptr %m, i64 16
  %w2 = load <2 x i64>, ptr %p2
  call void @show(<2 x i64> %w2)
  %p3 = getelementptr i8, ptr %m, i64 32
  %w3 = load <2 x i64>, ptr %p3
  call void @show(<2 x i64> %w3)
  %p4 = getelementptr i8, ptr %m, i64 48
  %w4 = load <2 x i64>, ptr %p4
  call void @show(<2 x i64> %w4)
  ret i32 0
}
