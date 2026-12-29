target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = external global [64 x i33]

define i128 @f3(i16 %p0) {
entry:
  %v337 = zext i16 %p0 to i33
  store i33 %v337, ptr @g0, align 8
  ret i128 0
}
