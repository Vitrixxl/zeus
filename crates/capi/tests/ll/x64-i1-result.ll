target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
declare i1 @f(i1)
declare i8 @g(i16)
define i32 @use(i32 %x) {
  %t = trunc i32 %x to i1
  %r = call i1 @f(i1 %t)
  br i1 %r, label %a, label %b
a:
  ret i32 1
b:
  %u = trunc i32 %x to i16
  %v = call i8 @g(i16 %u)
  %w = zext i8 %v to i32
  ret i32 %w
}
define i1 @ret(i32 %x) {
  %t = trunc i32 %x to i1
  ret i1 %t
}
define i32 @arg(i1 %x, i8 %y) {
  %s = select i1 %x, i32 5, i32 6
  %z = zext i8 %y to i32
  %q = add i32 %s, %z
  ret i32 %q
}
