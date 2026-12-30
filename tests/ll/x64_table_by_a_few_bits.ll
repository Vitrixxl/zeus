; A table read by a few bits of a number: the mask goes on the number, and the shift in what is left of the scale. The bits from n to 31. Bits reversed.
@t2 = internal constant [16 x i16] [i16 3, i16 1, i16 4, i16 1, i16 5, i16 9, i16 2, i16 6, i16 5, i16 3, i16 5, i16 8, i16 9, i16 7, i16 9, i16 11]
@t4 = internal constant [16 x i32] [i32 13, i32 11, i32 14, i32 11, i32 15, i32 19, i32 12, i32 16, i32 25, i32 23, i32 25, i32 28, i32 29, i32 27, i32 29, i32 31]
@t8 = internal constant [8 x i64] [i64 100, i64 200, i64 300, i64 400, i64 500, i64 600, i64 700, i64 800]
@.f = private constant [6 x i8] c"%llx\0A\00"
declare i32 @printf(ptr, ...)
declare i32 @llvm.bitreverse.i32(i32)
declare i64 @llvm.bitreverse.i64(i64)
define i64 @tables(i64 %x, i64 %y) noinline {
  %a = lshr i64 %x, 1
  %a1 = and i64 %a, 15
  %pa = getelementptr [16 x i16], ptr @t2, i64 0, i64 %a1
  %va = load i16, ptr %pa
  %b = lshr i64 %x, 2
  %b1 = and i64 %b, 15
  %pb = getelementptr [16 x i32], ptr @t4, i64 0, i64 %b1
  %vb = load i32, ptr %pb
  %c = lshr i64 %x, 1
  %c1 = and i64 %c, 7
  %pc = getelementptr [8 x i64], ptr @t8, i64 0, i64 %c1
  %vc = load i64, ptr %pc
  %d = lshr i64 %y, 5
  %d1 = and i64 %d, 7
  %pd = getelementptr [8 x i64], ptr @t8, i64 0, i64 %d1
  %vd = load i64, ptr %pd
  %za = zext i16 %va to i64
  %zb = zext i32 %vb to i64
  %s1 = shl i64 %za, 48
  %s2 = shl i64 %zb, 32
  %s3 = shl i64 %vc, 16
  %o1 = add i64 %s1, %s2
  %o2 = add i64 %s3, %vd
  %o = add i64 %o1, %o2
  ret i64 %o
}
define i64 @middle(i64 %x) noinline {
  %a = lshr i64 %x, 9
  %b = and i64 %a, 8388607
  %c = lshr i64 %x, 31
  %d = and i64 %c, 1
  %e = shl i64 %d, 60
  %f = or i64 %b, %e
  ret i64 %f
}
define i64 @back(i64 %x) noinline {
  %a = call i64 @llvm.bitreverse.i64(i64 %x)
  %t = trunc i64 %x to i32
  %b = call i32 @llvm.bitreverse.i32(i32 %t)
  %c = zext i32 %b to i64
  %d = xor i64 %a, %c
  ret i64 %d
}
define i32 @main() {
  br label %l
l:
  %i = phi i64 [ 0, %0 ], [ %n, %l ]
  %x = phi i64 [ -81985529216486896, %0 ], [ %m, %l ]
  %y = xor i64 %x, 1229782938247303441
  %r = call i64 @tables(i64 %x, i64 %y)
  %p = call i32 (ptr, ...) @printf(ptr @.f, i64 %r)
  %r2 = call i64 @middle(i64 %x)
  %p2 = call i32 (ptr, ...) @printf(ptr @.f, i64 %r2)
  %r3 = call i64 @back(i64 %x)
  %p3 = call i32 (ptr, ...) @printf(ptr @.f, i64 %r3)
  %m1 = mul i64 %x, 6364136223846793005
  %m = add i64 %m1, 1442695040888963407
  %n = add i64 %i, 1
  %e = icmp eq i64 %n, 12
  br i1 %e, label %z, label %l
z:
  ret i32 0
}
