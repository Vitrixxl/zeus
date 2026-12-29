; Rounding and counts of bits: `roundsd` and `popcnt` when the processor has them, by a flag set at start-up, the SSE2 sequences otherwise (legal: newer.rs).
; Both must give the same bits: signed zeros, halves, numbers past 2^52, infinities, NaN. The first line is printed by a constructor, which may run before the
; flag is set. LLVM gives the reference.
@fmt = private constant [8 x i8] c"%016lx\0A\00"
@xs = global [12 x double] [double 1.5, double -1.5, double 2.5, double -0.0, double -0.3, double 0.49999999999999994, double 4503599627370497.5, double -9007199254740993.0, double 0x7FF0000000000000, double 0x7FF8000000000001, double -4.0, double 1.0e300]
@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 0, ptr @all, ptr null }]
declare i32 @printf(ptr, ...)
declare double @llvm.floor.f64(double)
declare double @llvm.ceil.f64(double)
declare double @llvm.trunc.f64(double)
declare double @llvm.rint.f64(double)
declare double @llvm.nearbyint.f64(double)
declare double @llvm.roundeven.f64(double)
declare double @llvm.round.f64(double)
declare float @llvm.floor.f32(float)
declare <2 x double> @llvm.floor.v2f64(<2 x double>)
declare <4 x float> @llvm.ceil.v4f32(<4 x float>)
declare i64 @llvm.ctpop.i64(i64)
declare i32 @llvm.ctpop.i32(i32)
declare i8 @llvm.ctpop.i8(i8)
define void @all() {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %h = phi i64 [ 0, %entry ], [ %h9, %loop ]
  %p = getelementptr double, ptr @xs, i64 %i
  %x = load double, ptr %p
  %f1 = call double @llvm.floor.f64(double %x)
  %f2 = call double @llvm.ceil.f64(double %x)
  %f3 = call double @llvm.trunc.f64(double %x)
  %f4 = call double @llvm.rint.f64(double %x)
  %f5 = call double @llvm.nearbyint.f64(double %x)
  %f6 = call double @llvm.roundeven.f64(double %x)
  %f7 = call double @llvm.round.f64(double %x)
  %y = fptrunc double %x to float
  %g = call float @llvm.floor.f32(float %y)
  %g1 = fpext float %g to double
  %v0 = insertelement <2 x double> undef, double %x, i64 0
  %v1 = insertelement <2 x double> %v0, double 7.75, i64 1
  %v2 = call <2 x double> @llvm.floor.v2f64(<2 x double> %v1)
  %w0 = insertelement <4 x float> <float 1.25, float -2.5, float 3.0, float 4.5>, float %y, i64 2
  %w1 = call <4 x float> @llvm.ceil.v4f32(<4 x float> %w0)
  %b1 = bitcast double %f1 to i64
  %b2 = bitcast double %f2 to i64
  %b3 = bitcast double %f3 to i64
  %b4 = bitcast double %f4 to i64
  %b5 = bitcast double %f5 to i64
  %b6 = bitcast double %f6 to i64
  %b7 = bitcast double %f7 to i64
  %b8 = bitcast double %g1 to i64
  %vb = bitcast <2 x double> %v2 to <2 x i64>
  %v3 = extractelement <2 x i64> %vb, i64 0
  %v4 = extractelement <2 x i64> %vb, i64 1
  %wb = bitcast <4 x float> %w1 to <2 x i64>
  %w3 = extractelement <2 x i64> %wb, i64 0
  %w4 = extractelement <2 x i64> %wb, i64 1
  %h0 = mul i64 %h, 31
  %h1 = add i64 %h0, %b1
  %h2 = mul i64 %h1, 31
  %h3 = add i64 %h2, %b2
  %h4 = mul i64 %h3, 31
  %h5 = xor i64 %h4, %b3
  %h6 = mul i64 %h5, 31
  %h7 = add i64 %h6, %b4
  %k1 = xor i64 %b5, %b6
  %k2 = add i64 %k1, %b7
  %k3 = xor i64 %k2, %b8
  %k4 = add i64 %k3, %v3
  %k5 = xor i64 %k4, %v4
  %k6 = add i64 %k5, %w3
  %k7 = xor i64 %k6, %w4
  %c1 = call i64 @llvm.ctpop.i64(i64 %k7)
  %t = trunc i64 %k7 to i32
  %c2 = call i32 @llvm.ctpop.i32(i32 %t)
  %t8 = trunc i64 %k7 to i8
  %c3 = call i8 @llvm.ctpop.i8(i8 %t8)
  %c4 = zext i32 %c2 to i64
  %c5 = zext i8 %c3 to i64
  %n1 = mul i64 %c1, 65536
  %n2 = mul i64 %c4, 256
  %n3 = add i64 %n1, %n2
  %n4 = add i64 %n3, %c5
  %h8 = add i64 %h7, %k7
  %h9 = xor i64 %h8, %n4
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %h9)
  %j = add i64 %i, 1
  %e = icmp ult i64 %j, 12
  br i1 %e, label %loop, label %out
out:
  ret void
}
define i32 @main() {
  call void @all()
  ret i32 0
}
