; irgen 132743342. A part of a slot that stays in memory got a slot of its own, that starts where the part does: a vector 3 bytes further, that was at offset 16 and read as aligned, is not
; aligned any more (killed by a signal). The part now starts at the same distance from an aligned address.
@fmt = private constant [6 x i8] c"%llx\0A\00"
declare i32 @printf(ptr, ...)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)

define void @f(ptr %out) noinline {
  %a = alloca [2 x <4 x i32>], align 16
  call void @llvm.memset.p0.i64(ptr %a, i8 1, i64 32, i1 false)
  %p = getelementptr i8, ptr %a, i64 13
  store i128 0, ptr %p, align 1
  %q = getelementptr i8, ptr %a, i64 16
  %v = load <4 x i32>, ptr %q, align 16
  store <4 x i32> %v, ptr %out, align 16
  ret void
}

define i32 @main() {
  %o = alloca <4 x i32>, align 16
  call void @f(ptr %o)
  %l = load i64, ptr %o
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %l)
  %p = getelementptr i8, ptr %o, i64 8
  %h = load i64, ptr %p
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %h)
  ret i32 0
}
