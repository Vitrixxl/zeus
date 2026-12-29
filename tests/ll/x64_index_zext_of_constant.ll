; An index that is the `zext` of a constant, left there by the last pass before the code: x64 read `i1 true` as -1, so the element before the first.
@t = global [6 x i32] [i32 9, i32 2, i32 5, i32 7, i32 11, i32 13], align 4
@big = global [300 x i32] zeroinitializer, align 4
@fmt = private constant [10 x i8] c"%d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @bit(ptr %p) noinline optnone {
  %i = zext i1 true to i64
  %q = getelementptr [4 x i8], ptr %p, i64 %i
  %v = load i32, ptr %q, align 4
  ret i32 %v
}
define i32 @byte(ptr %p) noinline optnone {
  %i = zext i8 -56 to i64
  %q = getelementptr [4 x i8], ptr %p, i64 %i
  %v = load i32, ptr %q, align 4
  ret i32 %v
}
define i32 @negative(ptr %p) noinline optnone {
  %e = getelementptr i8, ptr %p, i64 20
  %i = sext i8 -2 to i64
  %q = getelementptr [4 x i8], ptr %e, i64 %i
  %v = load i32, ptr %q, align 4
  ret i32 %v
}
define i32 @main() {
  store i32 42, ptr getelementptr (i8, ptr @big, i64 800)
  %a = call i32 @bit(ptr getelementptr (i8, ptr @t, i64 4))
  %b = call i32 @byte(ptr @big)
  %c = call i32 @negative(ptr @t)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c)
  ret i32 0
}
