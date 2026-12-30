; `*p = sext(low half of *p) | 1`: the upper half changes too, it is not an `or` in memory.
; found by csmith 2431890600; the others are the same thing with other sizes, and those that may be done in place.
target triple = "x86_64-pc-linux-gnu"
@f = constant [14 x i8] c"%lx %x %x %x\0A\00"
@a = global i64 -3638000811735492363
@b = global i32 -1412567297
@c = global i32 305419896
@d = global i8 100
declare i32 @printf(ptr, ...)
define void @half() noinline {
  %x = load i64, ptr @a
  %s = shl i64 %x, 32
  %e = ashr exact i64 %s, 32
  %o = or i64 %e, 1
  store i64 %o, ptr @a
  ret void
}
define void @byte() noinline {
  %x = load i32, ptr @b
  %t = trunc i32 %x to i8
  %e = zext i8 %t to i32
  %o = add i32 %e, 7
  store i32 %o, ptr @b
  ret void
}
define void @word(i32 %y) noinline {
  %x = load i32, ptr @c
  %t = trunc i32 %x to i16
  %e = sext i16 %t to i32
  %o = xor i32 %e, %y
  store i32 %o, ptr @c
  ret void
}
define void @whole(i32 %y) noinline {
  %x = load i8, ptr @d
  %e = sext i8 %x to i32
  %o = add i32 %e, %y
  %t = trunc i32 %o to i8
  store i8 %t, ptr @d
  ret void
}
define i32 @main() {
  call void @half()
  call void @byte()
  call void @word(i32 268435456)
  call void @whole(i32 1000)
  %a = load i64, ptr @a
  %b = load i32, ptr @b
  %c = load i32, ptr @c
  %d = load i8, ptr @d
  %e = zext i8 %d to i32
  %r = call i32 (ptr, ...) @printf(ptr @f, i64 %a, i32 %b, i32 %c, i32 %e)
  ret i32 0
}
