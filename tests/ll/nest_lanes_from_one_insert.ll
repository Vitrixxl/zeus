; A vector all of one value, and a lane written again: looking for its lanes, the compiler read a shuffle as if it wrote one, and stopped. Found by bench/zeus-small.
target triple = "x86_64-pc-linux-gnu"
@b = global [16 x i8] zeroinitializer
@fmt = constant [10 x i8] c"%lx %lx\0A\00\00"
declare i32 @printf(ptr, ...)
define void @f(i8 %x, i8 %y, ptr %q) noinline {
  %a = insertelement <16 x i8> zeroinitializer, i8 %x, i32 0
  %b = shufflevector <16 x i8> %a, <16 x i8> %a, <16 x i32> zeroinitializer
  %c = insertelement <16 x i8> %b, i8 %x, i32 14
  store <16 x i8> %c, ptr %q, align 1
  ret void
}
define i32 @main() {
  call void @f(i8 7, i8 9, ptr @b)
  %a = load i64, ptr @b
  %b = load i64, ptr getelementptr (i8, ptr @b, i64 8)
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i64 %a, i64 %b)
  ret i32 0
}
