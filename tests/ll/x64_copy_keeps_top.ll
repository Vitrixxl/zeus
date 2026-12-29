; Operations that end up as a copy (shift by 0, division by 1, rotation by 0, select on a known condition) must still clear the top
; half of a 32-bit result: the zext that follows counts on it. When both sides share a register, here rdi, a plain copy is nothing.
; (At -O0: the optimizer folds them.)
; expected: 5 5 5 5 5
@fmt = private constant [21 x i8] c"%lx %lx %lx %lx %lx\0A\00"
@big = global i64 21474836485
declare i32 @printf(ptr, ...)
declare i32 @llvm.fshl.i32(i32, i32, i32)
define i64 @id(i64 %x) noinline {
  ret i64 %x
}
define i64 @shift(i64 %x) noinline {
  %t = trunc i64 %x to i32
  %s = lshr i32 %t, 0
  %z = zext i32 %s to i64
  %r = call i64 @id(i64 %z)
  ret i64 %r
}
define i64 @udiv(i64 %x) noinline {
  %t = trunc i64 %x to i32
  %s = udiv i32 %t, 1
  %z = zext i32 %s to i64
  %r = call i64 @id(i64 %z)
  ret i64 %r
}
define i64 @sdiv(i64 %x) noinline {
  %t = trunc i64 %x to i32
  %s = sdiv i32 %t, 1
  %z = zext i32 %s to i64
  %r = call i64 @id(i64 %z)
  ret i64 %r
}
define i64 @rot(i64 %x) noinline {
  %t = trunc i64 %x to i32
  %s = call i32 @llvm.fshl.i32(i32 %t, i32 %t, i32 32)
  %z = zext i32 %s to i64
  %r = call i64 @id(i64 %z)
  ret i64 %r
}
define i64 @choice(i64 %x, i32 %y) noinline {
  %t = trunc i64 %x to i32
  %c = icmp uge i32 %y, 0
  %s = select i1 %c, i32 %t, i32 %y
  %z = zext i32 %s to i64
  %r = call i64 @id(i64 %z)
  ret i64 %r
}
define i32 @main() {
  %x = load i64, ptr @big
  %a = call i64 @shift(i64 %x)
  %b = call i64 @udiv(i64 %x)
  %c = call i64 @sdiv(i64 %x)
  %d = call i64 @rot(i64 %x)
  %e = call i64 @choice(i64 %x, i32 7)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %a, i64 %b, i64 %c, i64 %d, i64 %e)
  ret i32 0
}
