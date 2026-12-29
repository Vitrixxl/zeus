; Narrow arguments on the stack are extended to 32 bits when they say so, like those in registers: the callee counts on it. A
; constant was sign-extended whatever the attribute, a register stored with what it had above its type.
; expected: 200 44 -56 1
@fmt = private constant [13 x i8] c"%d %d %d %d\0A\00"
@b = global i8 100
@c = global i8 -56
declare i32 @printf(ptr, ...)
define i32 @z(i32 %a, i32 %b, i32 %c, i32 %d, i32 %e, i32 %f, i8 zeroext %x) noinline {
  %r = zext i8 %x to i32
  ret i32 %r
}
module asm ".text"
module asm "seventh: movl 8(%rsp), %eax"
module asm "ret"
declare i32 @seventh(i32, i32, i32, i32, i32, i32, i8 signext)
declare i32 @seventh1(i32, i32, i32, i32, i32, i32, i1 zeroext)
module asm "seventh1: movl 8(%rsp), %eax"
module asm "ret"
define i32 @main() {
  %a = call i32 @z(i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i8 zeroext 200)
  %b0 = load i8, ptr @b
  %b1 = add i8 %b0, %b0
  %b2 = add i8 %b1, %b0
  %b = call i32 @z(i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i8 zeroext %b2)
  %c0 = load i8, ptr @c
  %c = call i32 @seventh(i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i8 signext %c0)
  %d0 = icmp eq i8 %c0, -56
  %d = call i32 @seventh1(i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i1 zeroext %d0)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d)
  ret i32 0
}
