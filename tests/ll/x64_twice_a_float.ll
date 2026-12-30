; x * 2 is x + x (x64, fp.rs), in scalars and vectors: zeros, infinities, NaN, the smallest and the largest numbers.
target triple = "x86_64-unknown-linux-gnu"
@fmt = private constant [21 x i8] c"%016lx %08x %lx %lx\0A\00"
@in = constant [10 x double] [double 0.0, double -0.0, double 1.5, double -3.0, double 0x7FF0000000000000, double 0xFFF0000000000000, double 0x7FF8000000001234, double 0x1, double 0x7FEFFFFFFFFFFFFF, double 0x000FFFFFFFFFFFFF]
declare i32 @printf(ptr, ...)
define double @d(double %x) noinline { 
  %r = fmul double %x, 2.0
  ret double %r
}
define float @f(float %x) noinline {
  %r = fmul float 2.0, %x
  ret float %r
}
define <2 x double> @v(ptr %p) noinline {
  %x = load <2 x double>, ptr %p, align 8
  %r = fmul <2 x double> %x, <double 2.0, double 2.0>
  ret <2 x double> %r
}
define <2 x double> @other(<2 x double> %x) noinline {
  %r = fmul <2 x double> %x, <double 2.0, double 1.0>
  ret <2 x double> %r
}
define i32 @main() {
  br label %l
l:
  %i = phi i64 [ 0, %0 ], [ %j, %l ]
  %p = getelementptr double, ptr @in, i64 %i
  %x = load double, ptr %p
  %a = call double @d(double %x)
  %n = fptrunc double %x to float
  %b = call float @f(float %n)
  %c = call <2 x double> @v(ptr %p)
  %e = call <2 x double> @other(<2 x double> %c)
  %ai = bitcast double %a to i64
  %bi = bitcast float %b to i32
  %e0 = extractelement <2 x double> %e, i32 0
  %e1 = extractelement <2 x double> %e, i32 1
  %e0i = bitcast double %e0 to i64
  %e1i = bitcast double %e1 to i64
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %ai, i32 %bi, i64 %e0i, i64 %e1i)
  %j = add i64 %i, 1
  %z = icmp ult i64 %j, 9
  br i1 %z, label %l, label %end
end:
  ret i32 0
}
