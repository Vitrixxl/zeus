; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-20/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g4 = global [16 x i1] [i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true]
@fmt = constant [6 x i8] c"%llx\0A\00"

define <8 x i16> @f0(<2 x i32> %p0, double %p1, <16 x i16> %p2) {
entry:
  store i1 true, ptr getelementptr inbounds ([16 x i1], ptr @g4, i64 0, i64 6), align 1
  ret <8 x i16> zeroinitializer
}

define i32 @main() {
entry:
  %v321 = call <8 x i16> @f0(<2 x i32> <i32 -1115457556, i32 -2147483648>, double 1.024000e+03, <16 x i16> <i16 -32768, i16 3, i16 128, i16 1024, i16 4119, i16 1, i16 1, i16 8192, i16 -1, i16 -32768, i16 -23508, i16 32767, i16 0, i16 0, i16 32767, i16 64>)
  %v1879 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g4, i64 0, i64 6), align 1
  %v1880 = sext i1 %v1879 to i64
  %v1883 = xor i64 0, %v1880
  %v1886 = call i64 @llvm.fshl.i64(i64 %v1883, i64 %v1883, i64 7)
  %v1887 = mul i64 %v1886, 6364136223846793005
  %v1888 = xor i64 %v1887, 0
  %v1891 = call i64 @llvm.fshl.i64(i64 %v1888, i64 %v1888, i64 7)
  %v1892 = mul i64 %v1891, 6364136223846793005
  %v1893 = xor i64 %v1892, 0
  %v1896 = call i64 @llvm.fshl.i64(i64 %v1893, i64 %v1893, i64 7)
  %v1897 = mul i64 %v1896, 6364136223846793005
  %v1898 = xor i64 %v1897, 0
  %v1901 = call i64 @llvm.fshl.i64(i64 %v1898, i64 %v1898, i64 7)
  %v1902 = mul i64 %v1901, 6364136223846793005
  %v1903 = xor i64 %v1902, 0
  %v1906 = call i64 @llvm.fshl.i64(i64 %v1903, i64 %v1903, i64 7)
  %v1907 = mul i64 %v1906, 6364136223846793005
  %v1908 = xor i64 %v1907, 0
  %v1911 = call i64 @llvm.fshl.i64(i64 %v1908, i64 %v1908, i64 7)
  %v1912 = mul i64 %v1911, 6364136223846793005
  %v1913 = xor i64 %v1912, 0
  %v1916 = call i64 @llvm.fshl.i64(i64 %v1913, i64 %v1913, i64 7)
  %v1917 = mul i64 %v1916, 6364136223846793005
  %v1918 = xor i64 %v1917, 0
  %v1921 = call i64 @llvm.fshl.i64(i64 %v1918, i64 %v1918, i64 7)
  %v1922 = mul i64 %v1921, 6364136223846793005
  %v1923 = xor i64 %v1922, 0
  %v1926 = call i64 @llvm.fshl.i64(i64 %v1923, i64 %v1923, i64 7)
  %v1927 = mul i64 %v1926, 6364136223846793005
  %v1928 = xor i64 %v1927, 0
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1928)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

; uselistorder directives
uselistorder ptr @llvm.fshl.i64, { 8, 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
