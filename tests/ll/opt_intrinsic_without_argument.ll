; `FLT_ROUNDS == 1` (CPython's dtoa.c, and every copy of it): the compiler looked at the first argument of an intrinsic that has none; then the intrinsic itself was refused.
@fmt = private constant [4 x i8] c"%d\0A\00"
declare i32 @llvm.get.rounding()
declare i32 @printf(ptr, ...)
declare i32 @fesetround(i32)
define void @show() noinline {
  %r = call i32 @llvm.get.rounding()
  %c = icmp eq i32 %r, 1
  %z = zext i1 %c to i32
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %z)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %r)
  ret void
}
define i32 @main() {
  call void @show()
  call i32 @fesetround(i32 1024)
  call void @show()
  call i32 @fesetround(i32 2048)
  call void @show()
  call i32 @fesetround(i32 3072)
  call void @show()
  call i32 @fesetround(i32 0)
  ret i32 0
}
