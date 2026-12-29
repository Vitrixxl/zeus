; legal: four lanes out of two vectors of eight. With -march=x86-64-v3, the lanes come out wrong (inter: expected 0 8 1 9 | 4 12 5 13 | 2 10 7 15).
; RUN: exit code 0
target triple = "x86_64-unknown-linux-gnu"
@a = global [8 x float] [float 0.0, float 1.0, float 2.0, float 3.0, float 4.0, float 5.0, float 6.0, float 7.0]
@b = global [8 x float] [float 8.0, float 9.0, float 10.0, float 11.0, float 12.0, float 13.0, float 14.0, float 15.0]
define i32 @main() {
  %x = load <8 x float>, ptr @a, align 4
  %y = load <8 x float>, ptr @b, align 4
  %p = shufflevector <8 x float> %x, <8 x float> %y, <4 x i32> <i32 0, i32 8, i32 1, i32 9>
  %q = shufflevector <8 x float> %x, <8 x float> %y, <4 x i32> <i32 4, i32 12, i32 5, i32 13>
  %r = shufflevector <8 x float> %x, <8 x float> %y, <4 x i32> <i32 2, i32 10, i32 7, i32 15>
  %c = fcmp une <4 x float> %p, <float 0.0, float 8.0, float 1.0, float 9.0>
  %d = fcmp une <4 x float> %q, <float 4.0, float 12.0, float 5.0, float 13.0>
  %e = fcmp une <4 x float> %r, <float 2.0, float 10.0, float 7.0, float 15.0>
  %f = or <4 x i1> %c, %d
  %g = or <4 x i1> %f, %e
  %h = bitcast <4 x i1> %g to i4
  %i = zext i4 %h to i32
  ret i32 %i
}
