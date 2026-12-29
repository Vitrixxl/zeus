; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-25/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [8 x i1] [i1 false, i1 true, i1 true, i1 true, i1 true, i1 true, i1 false, i1 true]
@g1 = global [8 x i64] [i64 -1, i64 -9223372036854775808, i64 -1, i64 1048576, i64 1048576, i64 -9223372036854775808, i64 1, i64 -9223372036854775808]
@g2 = global [4 x double] [double 1.024000e+03, double -1.500000e+00, double 3.000000e+00, double 1.024000e+03]
@g3 = global [16 x i64] [i64 -9223372036854775808, i64 8192, i64 -1, i64 -9223372036854775808, i64 -1, i64 -5702241506991319122, i64 -1, i64 -1, i64 0, i64 9223372036854775807, i64 -9223372036854775808, i64 524288, i64 -7116038283747620897, i64 2, i64 131072, i64 3]
@g4 = global [4 x i64] [i64 -8358410294668078569, i64 4503599627370496, i64 524288, i64 9223372036854775807]
@fmt = constant [6 x i8] c"%llx\0A\00"

define internal double @f0(i64 %p0, double %p1, i8 %p2, double %p3, i32 %p4, float %p5) {
entry:
  ret double 0.000000e+00
}

define i128 @f1(double %p0) {
entry:
  ret i128 0
}

; Function Attrs: noinline
define double @f2(i64 %p0, float %p1) #0 {
entry:
  %v161 = trunc i64 %p0 to i16
  %v162 = uitofp i16 %v161 to double
  %v168 = and i64 %p0, 7
  %v169 = getelementptr inbounds i1, ptr @g0, i64 %v168
  %v170 = trunc i16 %v161 to i1
  store i1 %v170, ptr %v169, align 1
  %v171 = or i64 %p0, %p0
  %v174 = add i64 %p0, %p0
  br label %b180

b180:                                             ; preds = %b200, %entry
  br label %b200

b200:                                             ; preds = %b180
  br i1 false, label %b180, label %b181

b181:                                             ; preds = %b200
  %v228 = and i64 %v174, 3
  %v229 = getelementptr inbounds double, ptr @g2, i64 %v228
  store double 0.000000e+00, ptr %v229, align 8
  %v240 = and i64 %v174, 15
  %v241 = getelementptr inbounds i64, ptr @g3, i64 %v240
  store i64 %p0, ptr %v241, align 8
  %v242 = and i64 %v171, 3
  %v243 = getelementptr inbounds double, ptr @g2, i64 %v242
  store double %v162, ptr %v243, align 8
  %v245 = lshr i64 %v171, 2
  %v246 = add nuw nsw i64 0, %v245
  %v260 = and i64 %v246, 3
  %v261 = getelementptr inbounds i64, ptr @g4, i64 %v260
  store i64 %v171, ptr %v261, align 8
  ret double 0.000000e+00
}

define i64 @f3(i32 %p0, i8 %p1) {
entry:
  ret i64 0
}

; Function Attrs: alwaysinline
define i32 @f4(i32 %p0, i32 %p1, i64 %p2) #1 {
entry:
  ret i32 0
}

define i16 @f5(i128 %p0, i16 %p1) {
entry:
  ret i16 0
}

define i32 @main() {
entry:
  %v750 = call double @f2(i64 -1, float 1.024000e+03)
  %v816 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 7), align 1
  %v817 = sext i1 %v816 to i64
  %v820 = xor i64 0, %v817
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v820)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fma.f64(double, double, double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.round.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fma.f32(float, float, float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.rint.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.sqrt.f32(float) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.abs.i128(i128, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ctlz.i128(i128, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ctpop.i128(i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fptoui.sat.i16.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.uadd.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshr.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ssub.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.bitreverse.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fptosi.sat.i8.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fptosi.sat.i8.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fptoui.sat.i8.f64(double) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i1, i1 } @llvm.smul.with.overflow.i1(i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i1, i1 } @llvm.ssub.with.overflow.i1(i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i128, i1 } @llvm.smul.with.overflow.i128(i128, i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #2

attributes #0 = { noinline }
attributes #1 = { alwaysinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
