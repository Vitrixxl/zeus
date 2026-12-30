; wanted: exit 7
; c = b, b a copy of *p, became c = *p past the lifetime.end of a variable p may lead to (p comes out of a call). Once the call is inlined, c is read from a dead variable.
declare void @llvm.lifetime.end.p0(ptr)
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
define ptr @get(ptr %p) {
  %q = call ptr @get2(ptr %p)
  ret ptr %q
}
define ptr @get2(ptr %p) {
  ret ptr %p
}
define i32 @f(i64 %x, i64 %y) noinline {
  %a = alloca { i64, i64 }, align 8
  %b = alloca { { i32, i32 }, i32 }, align 4
  %c = alloca { { i32, i32 }, i32 }, align 4
  %d = alloca { i64, i32 }, align 4
  call void @llvm.lifetime.start.p0(ptr %a)
  store i64 %x, ptr %a, align 4
  %a8 = getelementptr inbounds i8, ptr %a, i64 8
  store i64 %y, ptr %a8, align 4
  %p = call ptr @get(ptr %a)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %b, ptr align 4 %p, i64 12, i1 false)
  call void @llvm.lifetime.end.p0(ptr %a)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %c, ptr align 4 %b, i64 12, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %d, ptr align 4 %c, i64 12, i1 false)
  %l = load i64, ptr %d, align 4
  %c8 = getelementptr inbounds i8, ptr %d, i64 8
  %h = load i32, ptr %c8, align 4
  %l32 = trunc i64 %l to i32
  %s = add i32 %l32, %h
  ret i32 %s
}
define i32 @main() {
  %r = call i32 @f(i64 3, i64 4)
  ret i32 %r
}
