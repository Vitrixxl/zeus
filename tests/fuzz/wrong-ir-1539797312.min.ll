; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-8/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [32 x i64] [i64 -1, i64 -9223372036854775808, i64 -9223372036854775808, i64 9223372036854775807, i64 -9223372036854775808, i64 2, i64 -9223372036854775808, i64 0, i64 -1, i64 -9223372036854775808, i64 -1, i64 9223372036854775807, i64 0, i64 1, i64 -1, i64 9223372036854775807, i64 -9223372036854775808, i64 4611686018427387904, i64 -1, i64 -1, i64 1, i64 -8860792159665219902, i64 -4446069924822293569, i64 4294967296, i64 2, i64 34359738368, i64 -5656871231560537857, i64 -9223372036854775808, i64 9223372036854775807, i64 2475463214420229089, i64 1, i64 2]
@g1 = global [64 x i32] [i32 2147483647, i32 -2147483648, i32 -172349470, i32 -2147483648, i32 1204353069, i32 16, i32 2147483647, i32 916559739, i32 -1, i32 2147483647, i32 -1, i32 2147483647, i32 -1, i32 1156554017, i32 1, i32 2147483647, i32 2097966835, i32 128, i32 -1, i32 1290759961, i32 -1441319647, i32 3, i32 2147483647, i32 2147483647, i32 -2147483648, i32 2147483647, i32 2097152, i32 -2147483648, i32 -2147483648, i32 -1, i32 2, i32 2147483647, i32 2, i32 1779952639, i32 -2147483648, i32 -1, i32 1024, i32 2147483647, i32 968752512, i32 2147483647, i32 -1, i32 2147483647, i32 262144, i32 0, i32 0, i32 1, i32 -2147483648, i32 485753439, i32 -2071266350, i32 1570848394, i32 1651790852, i32 -1735835843, i32 16384, i32 1812635444, i32 2, i32 1665260283, i32 0, i32 -1, i32 2147483647, i32 0, i32 -2122009544, i32 1, i32 131072, i32 33554432]
@g2 = global [4 x i48] [i48 16, i48 16384, i48 -1, i48 0]
@g3 = global [32 x i64] [i64 -4353610873084767913, i64 1, i64 1, i64 9223372036854775807, i64 9223372036854775807, i64 -1, i64 32, i64 -1, i64 3, i64 -9223372036854775808, i64 1, i64 3, i64 -9223372036854775808, i64 -1, i64 17179869184, i64 -9223372036854775808, i64 9223372036854775807, i64 -9223372036854775808, i64 4294967296, i64 -9223372036854775808, i64 3, i64 1, i64 144115188075855872, i64 140737488355328, i64 4611686018427387904, i64 9223372036854775807, i64 9223372036854775807, i64 8388608, i64 -9223372036854775808, i64 -1, i64 -1, i64 -1]
@g4 = global [8 x i1] [i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 true, i1 false]
@g5 = global [64 x i17] [i17 8192, i17 -65536, i17 65535, i17 2, i17 16384, i17 3, i17 4096, i17 -10603, i17 65535, i17 -1, i17 65535, i17 0, i17 2, i17 -65536, i17 -65536, i17 -1, i17 -1, i17 -1, i17 64, i17 -23482, i17 64, i17 4, i17 65535, i17 2, i17 -65536, i17 65535, i17 3, i17 128, i17 27572, i17 -65536, i17 57934, i17 -10754, i17 65535, i17 -47851, i17 -1, i17 65535, i17 -3519, i17 2, i17 65535, i17 65535, i17 -1, i17 65535, i17 3, i17 -65536, i17 3, i17 1300, i17 3, i17 -51693, i17 2048, i17 22409, i17 65535, i17 -65536, i17 2, i17 -1, i17 -1, i17 -1, i17 0, i17 1024, i17 65535, i17 4, i17 64, i17 -43421, i17 65535, i17 32728]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i32 @f0(i24 %p0, i32 %p1, i5 %p2, i64 %p3, i128 %p4, i16 %p5, i32 %p6) {
entry:
  ret i32 0
}

define i32 @f1(i64 %p0, i16 %p1) {
entry:
  %v100 = icmp sge i64 9223372036854775807, %p0
  %v103 = mul i1 %v100, %v100
  store i1 %v103, ptr getelementptr inbounds ([8 x i1], ptr @g4, i64 0, i64 5), align 1
  ret i32 0
}

; Function Attrs: noinline
define i5 @f2(i24 %p0, i17 %p1, i32 %p2) #0 {
entry:
  ret i5 0
}

; Function Attrs: noinline
define i128 @f3() #0 {
entry:
  ret i128 0
}

; Function Attrs: noinline
define i32 @f4(i8 %p0, i63 %p1, i32 %p2, i32 %p3, i8 %p4, i24 %p5, i64 %p6) #0 {
entry:
  ret i32 0
}

define i64 @f5(i64 %p0, i8 %p1) {
entry:
  ret i64 0
}

define i32 @main() {
entry:
  %v981 = call i32 @f1(i64 -1, i16 32767)
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 0)
  %v1639 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g4, i64 0, i64 5), align 1
  %v1640 = sext i1 %v1639 to i64
  %v1643 = xor i64 0, %v1640
  %v1646 = call i64 @llvm.fshl.i64(i64 %v1643, i64 %v1643, i64 7)
  %v1647 = mul i64 %v1646, 6364136223846793005
  %v1648 = xor i64 %v1647, 0
  %v1651 = call i64 @llvm.fshl.i64(i64 %v1648, i64 %v1648, i64 7)
  %v1652 = mul i64 %v1651, 6364136223846793005
  %v1653 = xor i64 %v1652, 0
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1653)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.abs.i1(i1, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.ctpop.i1(i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.fshr.i1(i1, i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.smin.i1(i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.umax.i1(i1, i1) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.abs.i128(i128, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.fshl.i128(i128, i128, i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshr.i16(i16, i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.uadd.sat.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i17 @llvm.fshr.i17(i17, i17, i17) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.sadd.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i33 @llvm.abs.i33(i33, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i48 @llvm.ctlz.i48(i48, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i48 @llvm.ctpop.i48(i48) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i48 @llvm.fshl.i48(i48, i48, i48) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i48 @llvm.fshr.i48(i48, i48, i48) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i5 @llvm.umin.i5(i5, i5) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ssub.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i7 @llvm.uadd.sat.i7(i7, i7) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i7 @llvm.umin.i7(i7, i7) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ctlz.i8(i8, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ctpop.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.smax.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.umin.i8(i8, i8) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i1, i1 } @llvm.smul.with.overflow.i1(i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i128, i1 } @llvm.sadd.with.overflow.i128(i128, i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i24, i1 } @llvm.umul.with.overflow.i24(i24, i24) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.usub.with.overflow.i8(i8, i8) #2

; uselistorder directives
uselistorder ptr @printf, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 1, 0 }

attributes #0 = { noinline }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
