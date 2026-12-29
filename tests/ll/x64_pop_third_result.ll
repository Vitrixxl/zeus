; The epilogue freed 8 bytes with `pop rcx`, although rcx holds the third part of the result.
; expected: 1 2 3
%T = type { i64, i64, i64 }
@fmt = private constant [13 x i8] c"%ld %ld %ld\0A\00"
@v = global [3 x i64] [i64 1, i64 2, i64 3]
declare i32 @printf(ptr, ...)
define ptr @at(ptr %p) noinline {
  ret ptr %p
}
define %T @get(ptr %p) noinline {
  %f = load volatile ptr, ptr @g
  %a = call ptr %f(ptr %p)
  %v0 = load i64, ptr %a
  %p1 = getelementptr i8, ptr %a, i64 8
  %v1 = load i64, ptr %p1
  %p2 = getelementptr i8, ptr %a, i64 16
  %v2 = load i64, ptr %p2
  %r0 = insertvalue %T poison, i64 %v0, 0
  %r1 = insertvalue %T %r0, i64 %v1, 1
  %r2 = insertvalue %T %r1, i64 %v2, 2
  ret %T %r2
}
@g = global ptr @at
define i32 @main() {
  %t = call %T @get(ptr @v)
  %a = extractvalue %T %t, 0
  %b = extractvalue %T %t, 1
  %c = extractvalue %T %t, 2
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %a, i64 %b, i64 %c)
  ret i32 0
}
