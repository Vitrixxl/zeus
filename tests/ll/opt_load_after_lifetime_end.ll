; The local is dead when it is read: the load is undefined, but `ret` must still name a value. The IR must stay valid. Returns 0.
declare void @llvm.lifetime.start.p0(ptr)
declare void @llvm.lifetime.end.p0(ptr)
declare void @use(ptr)
define ptr @f(i64 %n, ptr %q) noinline {
  %p = alloca ptr
  call void @llvm.lifetime.start.p0(ptr %p)
  %c = icmp eq i64 %n, 0
  br i1 %c, label %a, label %b
a:
  store ptr null, ptr %p
  br label %j
b:
  store ptr %q, ptr %p
  br label %j
j:
  call void @llvm.lifetime.end.p0(ptr %p)
  %x = load ptr, ptr %p
  ret ptr %x
}
define i32 @main() {
  %x = call ptr @f(i64 1, ptr null)
  ret i32 0
}
