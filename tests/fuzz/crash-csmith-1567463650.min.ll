; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-1534661-8/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-1534661-8/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g_71 = internal global { i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, i8 } { i8 -50, i8 12, i8 0, i8 -24, i8 -125, i8 -1, i8 -41, i8 3, i8 -40, i8 23, i8 38, i8 2, i8 0, i8 112, i8 -19, i8 1, i8 0, i8 -24, i8 9, i8 0, i8 84, i8 23, i8 0, i8 1, i8 0 }, align 1

define i32 @main() {
  %1 = load i184, ptr @g_71, align 1
  %2 = trunc i184 %1 to i32
  %3 = zext i32 %2 to i64
  call void null(i64 %3, ptr null, i32 0)
  ret i32 0
}
