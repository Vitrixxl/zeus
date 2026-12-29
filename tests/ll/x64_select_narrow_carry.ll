; A choice between two narrow constants is made as `255 + 4 * c`, which is 0x103 on 8 bits: the zext that follows was dropped as if
; nothing could be above bit 7. (yarpgen 1542998661 and 1542225561)
; expected: 3 255 7 65535
@fmt = private constant [13 x i8] c"%d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @byte(i32 %x) noinline {
  %c = icmp sgt i32 %x, 10
  %s = select i1 %c, i8 3, i8 -1
  %z = zext i8 %s to i32
  ret i32 %z
}
define i32 @word(i32 %x) noinline {
  %c = icmp sgt i32 %x, 10
  %s = select i1 %c, i16 -1, i16 7
  %z = zext i16 %s to i32
  ret i32 %z
}
define i32 @main() {
  %a = call i32 @byte(i32 11)
  %b = call i32 @byte(i32 1)
  %c = call i32 @word(i32 1)
  %d = call i32 @word(i32 11)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d)
  ret i32 0
}
