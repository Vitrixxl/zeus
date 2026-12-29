target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = external global [8 x i33]

define i32 @f3() {
entry:
  %v311 = trunc i32 1 to i16
  %v357 = zext i16 %v311 to i33
  store i33 %v357, ptr @g0, align 8
  ret i32 0
}
