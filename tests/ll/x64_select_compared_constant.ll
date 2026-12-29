; `x == 5 ? 5 : y` reads x instead of 5, but a narrow x can have anything above its type: here 0x10005, and the zext was dropped.
; (Found by reading, next to x64_select_narrow_carry.ll.)
; expected: 5 9
@fmt = private constant [7 x i8] c"%d %d\0A\00"
@y = global i16 9
declare i32 @printf(ptr, ...)
define i32 @f(i16 %a, i16 %b) noinline {
  %x = add i16 %a, %b
  %y = load i16, ptr @y
  %c = icmp eq i16 %x, 5
  %s = select i1 %c, i16 5, i16 %y
  %z = zext i16 %s to i32
  ret i32 %z
}
define i32 @main() {
  %a = call i32 @f(i16 zeroext -1, i16 zeroext 6)
  %b = call i32 @f(i16 zeroext 1, i16 zeroext 6)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b)
  ret i32 0
}
