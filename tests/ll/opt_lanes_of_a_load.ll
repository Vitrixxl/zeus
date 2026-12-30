; Lanes taken one by one from a vector just loaded are loads of their own: the right bytes, before the store that follows, and the vector still whole.
; wanted: exit 0
@a = global [4 x i32] [i32 11, i32 22, i32 33, i32 44], align 16
@p = global [2 x ptr] [ptr @a, ptr getelementptr (i8, ptr @a, i64 8)], align 16
define i32 @ints(ptr %p, ptr %out) noinline {
  %v = load <4 x i32>, ptr %p, align 4
  store i32 1000, ptr %p
  %e1 = extractelement <4 x i32> %v, i64 1
  %e0 = extractelement <4 x i32> %v, i64 0
  %e3 = extractelement <4 x i32> %v, i64 3
  %q = getelementptr i8, ptr %p, i64 12
  store i32 2000, ptr %q
  store <4 x i32> %v, ptr %out, align 4
  %m = mul i32 %e1, 3
  %s = sub i32 %m, %e0
  %t = add i32 %s, %e3
  ret i32 %t
}
define i32 @pointers(ptr %p, ptr %out) noinline {
  %v = load <2 x ptr>, ptr %p, align 8
  store <2 x ptr> %v, ptr %out, align 8
  %e = extractelement <2 x ptr> %v, i64 1
  %x = load i32, ptr %e
  ret i32 %x
}
define double @floats(ptr %p) noinline {
  %v = load <2 x double>, ptr %p, align 8
  store double 0.0, ptr %p
  %a = extractelement <2 x double> %v, i64 0
  %b = extractelement <2 x double> %v, i64 1
  %s = fsub double %b, %a
  ret double %s
}
define i32 @main() {
  %out = alloca [4 x i32], align 16
  %d = alloca [2 x double], align 16
  %r = call i32 @ints(ptr @a, ptr %out)
  %c1 = icmp ne i32 %r, 99
  %o3 = getelementptr i8, ptr %out, i64 12
  %l3 = load i32, ptr %o3
  %c2 = icmp ne i32 %l3, 44
  %x = call i32 @pointers(ptr @p, ptr %out)
  %c3 = icmp ne i32 %x, 33
  store double 1.5, ptr %d
  %d1 = getelementptr i8, ptr %d, i64 8
  store double 4.0, ptr %d1
  %f = call double @floats(ptr %d)
  %c4 = fcmp une double %f, 2.5
  %b1 = or i1 %c1, %c2
  %b2 = or i1 %c3, %c4
  %b = or i1 %b1, %b2
  %z = zext i1 %b to i32
  ret i32 %z
}
