; ipo: the pointer argument becomes the vector it points to, but caller and callee pass 256 bits in different ways. Prints 36.
target triple = "x86_64-unknown-linux-gnu"
@w = global [8 x i32] [i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8], align 32
@fmt = constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
declare i32 @llvm.vector.reduce.add.v8i32(<8 x i32>)
define internal i32 @sum(ptr %p) noinline "target-features"="+avx2" {
  %v = load <8 x i32>, ptr %p, align 32
  %s = call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %v)
  ret i32 %s
}
define i32 @main() {
  %a = alloca [8 x i32], align 32
  %v = load <8 x i32>, ptr @w, align 32
  store <8 x i32> %v, ptr %a, align 32
  %s = call i32 @sum(ptr %a)
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i32 %s)
  ret i32 0
}
