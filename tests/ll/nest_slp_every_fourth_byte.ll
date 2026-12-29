; nest: bytes four apart are read as integers of 32 bits, if what is between them can be read. Here nothing says so, and the last byte
; read is the last one of its page: a vector would go three bytes too far, and fault. Prints 3 7 11 15 19 23 27 31 / 9.
target triple = "x86_64-unknown-linux-gnu"
@d = global [32 x i8] c"\00\01\02\03\04\05\06\07\08\09\0A\0B\0C\0D\0E\0F\10\11\12\13\14\15\16\17\18\19\1A\1B\1C\1D\1E\1F", align 1
@o = global [8 x i16] zeroinitializer, align 16
@fmt = constant [4 x i8] c"%d \00"
@nl = constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
declare ptr @mmap(ptr, i64, i32, i32, i32, i64)
declare i32 @mprotect(ptr, i64, i32)
define void @one(ptr %p, ptr noalias %o) noinline {
  %p0 = getelementptr i8, ptr %p, i64 0
  %x0 = load i8, ptr %p0, align 1
  %z0 = zext i8 %x0 to i16
  %p1 = getelementptr i8, ptr %p, i64 4
  %x1 = load i8, ptr %p1, align 1
  %z1 = zext i8 %x1 to i16
  %p2 = getelementptr i8, ptr %p, i64 8
  %x2 = load i8, ptr %p2, align 1
  %z2 = zext i8 %x2 to i16
  %p3 = getelementptr i8, ptr %p, i64 12
  %x3 = load i8, ptr %p3, align 1
  %z3 = zext i8 %x3 to i16
  %p4 = getelementptr i8, ptr %p, i64 16
  %x4 = load i8, ptr %p4, align 1
  %z4 = zext i8 %x4 to i16
  %p5 = getelementptr i8, ptr %p, i64 20
  %x5 = load i8, ptr %p5, align 1
  %z5 = zext i8 %x5 to i16
  %p6 = getelementptr i8, ptr %p, i64 24
  %x6 = load i8, ptr %p6, align 1
  %z6 = zext i8 %x6 to i16
  %p7 = getelementptr i8, ptr %p, i64 28
  %x7 = load i8, ptr %p7, align 1
  %z7 = zext i8 %x7 to i16
  %o0 = getelementptr i8, ptr %o, i64 0
  store i16 %z0, ptr %o0, align 2
  %o1 = getelementptr i8, ptr %o, i64 2
  store i16 %z1, ptr %o1, align 2
  %o2 = getelementptr i8, ptr %o, i64 4
  store i16 %z2, ptr %o2, align 2
  %o3 = getelementptr i8, ptr %o, i64 6
  store i16 %z3, ptr %o3, align 2
  %o4 = getelementptr i8, ptr %o, i64 8
  store i16 %z4, ptr %o4, align 2
  %o5 = getelementptr i8, ptr %o, i64 10
  store i16 %z5, ptr %o5, align 2
  %o6 = getelementptr i8, ptr %o, i64 12
  store i16 %z6, ptr %o6, align 2
  %o7 = getelementptr i8, ptr %o, i64 14
  store i16 %z7, ptr %o7, align 2
  ret void
}
define i32 @main() {
entry:
  call void @one(ptr getelementptr (i8, ptr @d, i64 3), ptr @o)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %p = getelementptr i16, ptr @o, i64 %i
  %v = load i16, ptr %p, align 2
  %w = zext i16 %v to i32
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i32 %w)
  %i1 = add i64 %i, 1
  %c = icmp ult i64 %i1, 8
  br i1 %c, label %loop, label %page
page:
  %m = call ptr @mmap(ptr null, i64 8192, i32 3, i32 34, i32 -1, i64 0)
  %e = getelementptr i8, ptr %m, i64 4096
  %n = call i32 @mprotect(ptr %e, i64 4096, i32 0)
  %q = getelementptr i8, ptr %m, i64 4067
  %last = getelementptr i8, ptr %m, i64 4095
  store i8 9, ptr %last, align 1
  call void @one(ptr %q, ptr @o)
  %l = load i16, ptr getelementptr (i8, ptr @o, i64 14), align 2
  %k = zext i16 %l to i32
  %s = call i32 (ptr, ...) @printf(ptr @nl, i32 %k)
  ret i32 0
}
