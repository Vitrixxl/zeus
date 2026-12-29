; Both halves of a clamp test %x itself. The result must be min(max(x, lo), hi), then trunc: the vectorizer looks for that.
; Returns 0.
define i16 @sat(i32 %x) noinline {
  %a = icmp sgt i32 %x, 32767
  %b = icmp slt i32 %x, -32768
  %lo = select i1 %b, i32 -32768, i32 %x
  %r = select i1 %a, i32 32767, i32 %lo
  %t = trunc i32 %r to i16
  ret i16 %t
}
define i8 @usat(i32 %x) noinline {
  %b = icmp slt i32 %x, 0
  %a = icmp sge i32 %x, 255
  %lo = select i1 %b, i32 0, i32 %x
  %r = select i1 %a, i32 255, i32 %lo
  %t = trunc i32 %r to i8
  ret i8 %t
}
; Not a clamp: the limits cross.
define i32 @cross(i32 %x) noinline {
  %a = icmp sgt i32 %x, 10
  %m = call i32 @llvm.smax.i32(i32 %x, i32 20)
  %r = select i1 %a, i32 10, i32 %m
  ret i32 %r
}
declare i32 @llvm.smax.i32(i32, i32)
define i32 @main() {
  %a = call i16 @sat(i32 40000)
  %b = call i16 @sat(i32 -40000)
  %c = call i16 @sat(i32 -7)
  %d = call i8 @usat(i32 300)
  %e = call i8 @usat(i32 -1)
  %f = call i32 @cross(i32 5)
  %g = call i32 @cross(i32 15)
  %a1 = icmp ne i16 %a, 32767
  %b1 = icmp ne i16 %b, -32768
  %c1 = icmp ne i16 %c, -7
  %d1 = icmp ne i8 %d, -1
  %e1 = icmp ne i8 %e, 0
  %f1 = icmp ne i32 %f, 20
  %g1 = icmp ne i32 %g, 10
  %o1 = or i1 %a1, %b1
  %o2 = or i1 %c1, %d1
  %o3 = or i1 %e1, %f1
  %o4 = or i1 %o1, %o2
  %o5 = or i1 %o3, %g1
  %o = or i1 %o4, %o5
  %r = zext i1 %o to i32
  ret i32 %r
}
