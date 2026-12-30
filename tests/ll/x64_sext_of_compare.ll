; sext(icmp ult) and its opposite, both operands plain values: `cmp; sbb` instead of `xor; cmp; setcc; neg`. Also with a constant (falls back), i8/i16/i32/i64, and used many times (not single use: must stay a real i1 elsewhere too).
@.f = private constant [14 x i8] c"%d %d %d %ld\0A\00"
declare i32 @printf(ptr, ...)
define i32 @ult32(i32 %a, i32 %b) noinline {
  %c = icmp ult i32 %a, %b
  %s = sext i1 %c to i32
  ret i32 %s
}
define i32 @uge32(i32 %a, i32 %b) noinline {
  %c = icmp uge i32 %a, %b
  %s = sext i1 %c to i32
  ret i32 %s
}
define i64 @ult64(i64 %a, i64 %b) noinline {
  %c = icmp ult i64 %a, %b
  %s = sext i1 %c to i64
  ret i64 %s
}
define i32 @ult8(i8 %a, i8 %b) noinline {
  %c = icmp ult i8 %a, %b
  %s = sext i1 %c to i32
  ret i32 %s
}
define i32 @constrhs(i32 %a) noinline {
  %c = icmp ult i32 %a, 100
  %s = sext i1 %c to i32
  ret i32 %s
}
define i32 @twice(i32 %a, i32 %b) noinline {
  %c = icmp ult i32 %a, %b
  %s = sext i1 %c to i32
  %z = zext i1 %c to i32
  %r = add i32 %s, %z
  ret i32 %r
}
define i32 @loadcmp(ptr %p, i32 %b) noinline {
  %a = load i32, ptr %p
  %c = icmp ult i32 %a, %b
  %s = sext i1 %c to i32
  ret i32 %s
}
define i32 @main() {
  %a1 = call i32 @ult32(i32 3, i32 5)
  %a2 = call i32 @ult32(i32 5, i32 3)
  %a3 = call i32 @uge32(i32 3, i32 5)
  %a4 = call i64 @ult64(i64 -1, i64 0)
  %p1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %a1, i32 %a2, i32 %a3, i64 %a4)
  %b1 = call i32 @ult8(i8 3, i8 200)
  %b2 = call i32 @constrhs(i32 50)
  %b3 = call i32 @twice(i32 3, i32 5)
  %b4 = call i64 @ult64(i64 5, i64 5)
  %p2 = call i32 (ptr, ...) @printf(ptr @.f, i32 %b1, i32 %b2, i32 %b3, i64 %b4)
  %x = alloca i32
  store i32 1, ptr %x
  %c1 = call i32 @loadcmp(ptr %x, i32 2)
  %p3 = call i32 (ptr, ...) @printf(ptr @.f, i32 %c1, i32 0, i32 0, i64 0)
  ret i32 0
}
