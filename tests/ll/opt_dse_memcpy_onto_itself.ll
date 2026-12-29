; memcpy(p, b) with p == b must see what the store before wrote there: the first memcpy is not dead. Returns 0.
%S = type { [16 x i32] }
@p = global ptr null
define void @foo(ptr %a, ptr %b) noinline {
  store i32 7, ptr %a
  store ptr %b, ptr @p
  ret void
}
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
define i32 @main() {
  %a = alloca %S, align 4
  %b = alloca %S, align 4
  call void @llvm.memset.p0.i64(ptr %a, i8 0, i64 64, i1 false)
  call void @llvm.memset.p0.i64(ptr %b, i8 0, i64 64, i1 false)
  call void @foo(ptr %a, ptr %b)
  %q = load ptr, ptr @p
  call void @llvm.memcpy.p0.p0.i64(ptr %q, ptr %a, i64 64, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr %q, ptr %b, i64 64, i1 false)
  %x = load i32, ptr %b
  %r = sub i32 %x, 7
  ret i32 %r
}
