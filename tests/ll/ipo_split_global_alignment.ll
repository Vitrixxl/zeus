; A global array cut in pieces: the piece from byte 22 to 48 holds a store of 16 bytes at 32, which counts on an address multiple of 16.
; wanted: exit 0
@a = global [33 x i16] zeroinitializer, align 16
define void @fill(i16 %x) noinline {
  %v = insertelement <8 x i16> poison, i16 %x, i64 0
  %w = shufflevector <8 x i16> %v, <8 x i16> poison, <8 x i32> zeroinitializer
  store <8 x i16> %w, ptr getelementptr (i8, ptr @a, i64 32), align 16
  store <8 x i16> zeroinitializer, ptr getelementptr (i8, ptr @a, i64 22), align 2
  ret void
}
define i32 @main() {
  call void @fill(i16 9)
  %p = load i16, ptr getelementptr (i8, ptr @a, i64 46), align 2
  %q = load i16, ptr getelementptr (i8, ptr @a, i64 36), align 4
  %r = load i16, ptr getelementptr (i8, ptr @a, i64 60), align 4
  %s = add i16 %p, %q
  %t = add i16 %s, %r
  %c = icmp ne i16 %t, 9
  %z = zext i1 %c to i32
  ret i32 %z
}
