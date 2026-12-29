target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g2 = external global [8 x i33]

define i64 @f1(i64 %p2, i16 %p4) {
entry:
  %v279 = zext i16 %p4 to i33
  store i33 %v279, ptr @g2, align 8
  ret i64 0
}
