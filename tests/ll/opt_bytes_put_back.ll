; `<[u8; 4]>::try_from(&s[i..i + 4]).unwrap()`: rustc passes the Result as an i40, tag in the first byte. The four bytes came out of it one part at a time
; and were put together again: a dozen instructions for one load (lz4_flex, every parser that reads numbers).
; Also bytes that are not all there, or not in order: these must stay.
@d = global [16 x i8] c"\F1\82\13\A4\55\E6\07\98\29\BA\4B\DC\6D\FE\0F\90", align 8
@fmt = private constant [21 x i8] c"%x %x %x %llx %x %x\0A\00"
declare i32 @printf(ptr, ...)
declare void @exit(i32)
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)

define i32 @unwrap(i40 %n0) {
  %n2 = alloca [4 x i8], align 1
  %n4 = alloca [8 x i8], align 8
  store i40 %n0, ptr %n4, align 8
  %n5 = load i8, ptr %n4, align 8
  %n6 = trunc i8 %n5 to i1
  br i1 %n6, label %b, label %g
b:
  call void @exit(i32 3)
  unreachable
g:
  %q = getelementptr i8, ptr %n4, i64 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %n2, ptr align 1 %q, i64 4, i1 false)
  %r = load i32, ptr %n2, align 1
  ret i32 %r
}
define i32 @get(ptr %s, i64 %len, i64 %i) noinline {
  %n7 = alloca [5 x i8], align 1
  %n5 = alloca [8 x i8], align 8
  %n6 = alloca [4 x i8], align 1
  %e = add i64 %i, 4
  %c = icmp ule i64 %e, %len
  br i1 %c, label %y, label %n
y:
  %p = getelementptr i8, ptr %s, i64 %i
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %n6, ptr align 1 %p, i64 4, i1 false)
  %n23 = getelementptr inbounds i8, ptr %n7, i64 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %n23, ptr align 1 %n6, i64 4, i1 false)
  store i8 0, ptr %n7, align 1
  br label %m
n:
  store i8 1, ptr %n7, align 1
  br label %m
m:
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %n5, ptr align 1 %n7, i64 5, i1 false)
  %n26 = load i40, ptr %n5, align 8
  %n27 = call i32 @unwrap(i40 %n26)
  ret i32 %n27
}
; Bytes 2 to 5 of a number of 64 bits.
define i32 @inside(i64 %x) noinline {
  %a = lshr i64 %x, 16
  %a8 = and i64 %a, 255
  %b = lshr i64 %x, 24
  %b8 = and i64 %b, 65535
  %c = lshr i64 %x, 40
  %c8 = and i64 %c, 255
  %b1 = shl i64 %b8, 8
  %c1 = shl i64 %c8, 24
  %o = or i64 %a8, %b1
  %q = or i64 %o, %c1
  %r = trunc i64 %q to i32
  ret i32 %r
}
; One byte missing.
define i32 @missing(i64 %x) noinline {
  %a8 = and i64 %x, 255
  %b8 = and i64 %x, 4294901760
  %o = or i64 %a8, %b8
  %r = trunc i64 %o to i32
  ret i32 %r
}
; Two halves swapped, in a wider number.
define i64 @swapped(i64 %x) noinline {
  %l = shl i64 %x, 32
  %h = lshr i64 %x, 32
  %o = or i64 %l, %h
  ret i64 %o
}
; Bytes of two numbers.
define i32 @two(i64 %x, i64 %y) noinline {
  %a = and i64 %x, 65535
  %b = and i64 %y, 65535
  %c = shl i64 %b, 16
  %o = or i64 %a, %c
  %r = trunc i64 %o to i32
  ret i32 %r
}
define i32 @main() {
  %a = call i32 @get(ptr @d, i64 16, i64 5)
  %x = load i64, ptr @d
  %y = load i64, ptr getelementptr (i8, ptr @d, i64 8)
  %b = call i32 @inside(i64 %x)
  %c = call i32 @missing(i64 %x)
  %e = call i64 @swapped(i64 %x)
  %f = call i32 @two(i64 %x, i64 %y)
  %g = call i32 @get(ptr @d, i64 16, i64 12)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i64 %e, i32 %f, i32 %g)
  ret i32 0
}
