; opt (combine): a converted integer is never a NaN, but what it is compared with can be. `fcmp uno (uitofp x), (x / 0.0)` was always false
; (random IR 1560106757). Prints 1 0 0 1 (x = 0 then 5: unordered, ordered).
target triple = "x86_64-pc-linux-gnu"
@fmt = constant [13 x i8] c"%d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @uno(i16 %v) noinline {
  %x = uitofp i16 %v to double
  %y = fdiv double %x, 0.0
  %c = fcmp uno double %x, %y
  %r = zext i1 %c to i32
  ret i32 %r
}
define i32 @ord(i16 %v) noinline {
  %x = sitofp i16 %v to double
  %y = fdiv double %x, 0.0
  %c = fcmp ord double %x, %y
  %r = zext i1 %c to i32
  ret i32 %r
}
define i32 @main() {
  %a = call i32 @uno(i16 0)
  %b = call i32 @ord(i16 0)
  %c = call i32 @uno(i16 5)
  %d = call i32 @ord(i16 5)
  %p = call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d)
  ret i32 0
}
