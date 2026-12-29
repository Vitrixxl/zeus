; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-3973000-9/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-3973000-9/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g_16 = internal global { i16, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8 } { i16 -10, i8 81, i8 122, i8 0, i8 -64, i8 1, i8 30, i8 0, i8 0, i8 47, i8 9, i8 0, i8 116, i8 47, i8 0, i8 68, i8 -12, i8 -1, i8 28, i8 -32, i8 7 }, align 1

define i32 @main() {
  %1 = load i160, ptr @g_16, align 1
  %2 = trunc i160 %1 to i32
  %3 = zext i32 %2 to i64
  call void null(i64 %3, ptr null, i32 0)
  ret i32 0
}
