; Neighbouring stores and loads joined, in both byte orders, and the cases where they must not be. Returns 0.
@buf = global [16 x i8] zeroinitializer, align 8
define void @put_le(ptr %p, i32 %x) noinline {
  %b0 = trunc i32 %x to i8
  store i8 %b0, ptr %p
  %s1 = lshr i32 %x, 8
  %b1 = trunc i32 %s1 to i8
  %p1 = getelementptr i8, ptr %p, i64 1
  store i8 %b1, ptr %p1
  %s2 = lshr i32 %x, 16
  %b2 = trunc i32 %s2 to i8
  %p2 = getelementptr i8, ptr %p, i64 2
  store i8 %b2, ptr %p2
  %s3 = lshr i32 %x, 24
  %b3 = trunc i32 %s3 to i8
  %p3 = getelementptr i8, ptr %p, i64 3
  store i8 %b3, ptr %p3
  ret void
}
define void @put_be(ptr %p, i32 %x) noinline {
  %s3 = lshr i32 %x, 24
  %b3 = trunc i32 %s3 to i8
  store i8 %b3, ptr %p
  %s2 = lshr i32 %x, 16
  %b2 = trunc i32 %s2 to i8
  %p1 = getelementptr i8, ptr %p, i64 1
  store i8 %b2, ptr %p1
  %s1 = lshr i32 %x, 8
  %b1 = trunc i32 %s1 to i8
  %p2 = getelementptr i8, ptr %p, i64 2
  store i8 %b1, ptr %p2
  %b0 = trunc i32 %x to i8
  %p3 = getelementptr i8, ptr %p, i64 3
  store i8 %b0, ptr %p3
  ret void
}
define i32 @get_be(ptr %p) noinline {
  %a = load i8, ptr %p
  %p1 = getelementptr i8, ptr %p, i64 1
  %b = load i8, ptr %p1
  %p2 = getelementptr i8, ptr %p, i64 2
  %c = load i8, ptr %p2
  %p3 = getelementptr i8, ptr %p, i64 3
  %d = load i8, ptr %p3
  %az = zext i8 %a to i32
  %bz = zext i8 %b to i32
  %cz = zext i8 %c to i32
  %dz = zext i8 %d to i32
  %as = shl i32 %az, 24
  %bs = shl i32 %bz, 16
  %cs = shl i32 %cz, 8
  %o1 = or i32 %as, %bs
  %o2 = or i32 %cs, %dz
  %o = or i32 %o1, %o2
  ret i32 %o
}
; %q may be %p + 1: the second load must see the store.
define i32 @between(ptr %p, ptr %q) noinline {
  %a = load i8, ptr %p
  store i8 9, ptr %q
  %p1 = getelementptr i8, ptr %p, i64 1
  %b = load i8, ptr %p1
  %az = zext i8 %a to i32
  %bz = zext i8 %b to i32
  %bs = shl i32 %bz, 8
  %o = or i32 %az, %bs
  ret i32 %o
}
; %q may be %p: the load between the stores must see the first one.
define i32 @seen(ptr %p, ptr %q) noinline {
  store i16 1, ptr %p
  %x = load i16, ptr %q
  %p2 = getelementptr i8, ptr %p, i64 2
  store i16 2, ptr %p2
  %z = zext i16 %x to i32
  ret i32 %z
}
define i32 @main() {
  call void @put_le(ptr @buf, i32 305419896)
  %a = load i32, ptr @buf
  %a1 = icmp ne i32 %a, 305419896
  %b4 = getelementptr i8, ptr @buf, i64 4
  call void @put_be(ptr %b4, i32 305419896)
  %b = call i32 @get_be(ptr %b4)
  %b1 = icmp ne i32 %b, 305419896
  %c = load i32, ptr %b4
  %c1 = icmp ne i32 %c, 2018915346
  %b8 = getelementptr i8, ptr @buf, i64 8
  %b9 = getelementptr i8, ptr @buf, i64 9
  store i16 0, ptr %b8
  %d = call i32 @between(ptr %b8, ptr %b9)
  %d1 = icmp ne i32 %d, 2304
  %e = call i32 @seen(ptr %b8, ptr %b8)
  %e1 = icmp ne i32 %e, 1
  %f = load i32, ptr %b8
  %f1 = icmp ne i32 %f, 131073
  %o1 = or i1 %a1, %b1
  %o2 = or i1 %c1, %d1
  %o3 = or i1 %e1, %f1
  %o4 = or i1 %o1, %o2
  %o = or i1 %o4, %o3
  %r = zext i1 %o to i32
  ret i32 %r
}
