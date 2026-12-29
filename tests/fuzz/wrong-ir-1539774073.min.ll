; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-9/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g4 = global [16 x i32] [i32 2147483647, i32 3, i32 128, i32 -1, i32 -1, i32 -1, i32 2147483647, i32 -1, i32 -1, i32 2147483647, i32 128, i32 4194304, i32 -2147483648, i32 2147483647, i32 2147483647, i32 2147483647]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i1 @f2(i64 %p0, i64 %p1, i32 %p2, i8 %p3, i1 %p4, i32 %p5) {
entry:
  %v155 = xor i1 false, %p4
  %v175 = add i1 %v155, %v155
  br i1 %v175, label %b184, label %b190

b184:                                             ; preds = %entry
  ret i1 false

b190:                                             ; preds = %entry
  call void @llvm.memset.p0.i64(ptr @g4, i8 -128, i64 32, i1 false)
  ret i1 false
}

define i32 @main() {
entry:
  %v301 = call i1 @f2(i64 -1, i64 -9223372036854775808, i32 2147483647, i8 12, i1 true, i32 2147483647)
  %v881 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 7), align 4
  %v882 = zext i32 %v881 to i64
  %v885 = xor i64 0, %v882
  %v888 = call i64 @llvm.fshl.i64(i64 %v885, i64 %v885, i64 7)
  %v889 = mul i64 %v888, 6364136223846793005
  %v890 = xor i64 %v889, 0
  %v893 = call i64 @llvm.fshl.i64(i64 %v890, i64 %v890, i64 7)
  %v894 = mul i64 %v893, 6364136223846793005
  %v895 = xor i64 %v894, 0
  %v898 = call i64 @llvm.fshl.i64(i64 %v895, i64 %v895, i64 7)
  %v899 = mul i64 %v898, 6364136223846793005
  %v900 = xor i64 %v899, 0
  %v903 = call i64 @llvm.fshl.i64(i64 %v900, i64 %v900, i64 7)
  %v904 = mul i64 %v903, 6364136223846793005
  %v905 = xor i64 %v904, 0
  %v908 = call i64 @llvm.fshl.i64(i64 %v905, i64 %v905, i64 7)
  %v909 = mul i64 %v908, 6364136223846793005
  %v910 = xor i64 %v909, 0
  %v913 = call i64 @llvm.fshl.i64(i64 %v910, i64 %v910, i64 7)
  %v914 = mul i64 %v913, 6364136223846793005
  %v915 = xor i64 %v914, 0
  %v918 = call i64 @llvm.fshl.i64(i64 %v915, i64 %v915, i64 7)
  %v919 = mul i64 %v918, 6364136223846793005
  %v920 = xor i64 %v919, 0
  %v923 = call i64 @llvm.fshl.i64(i64 %v920, i64 %v920, i64 7)
  %v924 = mul i64 %v923, 6364136223846793005
  %v925 = xor i64 %v924, 0
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v925)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

; uselistorder directives
uselistorder ptr @llvm.fshl.i64, { 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
