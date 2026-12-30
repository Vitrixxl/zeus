; A field 16 bytes into an object is not in a variable of 4 bytes, wherever the object comes from: the variable can be kept in a register around the loop. It can be in one that is long enough, or
; behind an offset that says nothing of where the pointer is.
@fmt = private constant [13 x i8] c"%d %d %d %d\0A\00"
@small = global i32 1
@large = global [6 x i32] [i32 1, i32 2, i32 3, i32 4, i32 5, i32 6]
declare i32 @printf(ptr, ...)

define i32 @field(ptr %p, i32 %x) noinline {
  store i32 %x, ptr @small
  %f = getelementptr inbounds i8, ptr %p, i64 16
  store i32 9, ptr %f
  %r = load i32, ptr @small
  ret i32 %r
}
define i32 @in_large(ptr %p, i32 %x) noinline {
  store i32 %x, ptr getelementptr (i8, ptr @large, i64 16)
  %f = getelementptr inbounds i8, ptr %p, i64 16
  store i32 9, ptr %f
  %r = load i32, ptr getelementptr (i8, ptr @large, i64 16)
  ret i32 %r
}
define i32 @anywhere(ptr %p, i32 %x) noinline {
  store i32 %x, ptr @small
  %f = getelementptr i8, ptr %p, i64 16
  store i32 9, ptr %f
  %r = load i32, ptr @small
  ret i32 %r
}
define i32 @back(ptr %p, i32 %x) noinline {
  store i32 %x, ptr @large
  %e = getelementptr inbounds i8, ptr %p, i64 20
  %f = getelementptr inbounds i8, ptr %e, i64 -20
  store i32 9, ptr %f
  %r = load i32, ptr @large
  ret i32 %r
}
define i32 @main() {
  %o = alloca [8 x i32]
  %a = call i32 @field(ptr %o, i32 5)
  %b = call i32 @in_large(ptr @large, i32 6)
  %q = getelementptr i8, ptr @small, i64 -16
  %c = call i32 @anywhere(ptr %q, i32 7)
  %d = call i32 @back(ptr @large, i32 8)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d)
  ret i32 0
}
