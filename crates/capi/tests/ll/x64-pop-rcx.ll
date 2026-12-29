target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
%T = type { i32, i32, i32 }
declare ptr @at(ptr, i32)
define %T @get(ptr %p, i32 %i) {
  %a = call ptr @at(ptr %p, i32 %i)
  %v = load %T, ptr %a, align 4
  ret %T %v
}
