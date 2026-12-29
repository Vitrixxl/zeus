; Blocks of the heap that are written and never read: they go, whatever their size, with what was only read to fill them (lowercase of LLVM's tests ran
; 80 M instructions for nothing). One that is read, one that is given to somebody, one whose address is compared, must work as before.
@fmt = private constant [13 x i8] c"%d %d %d %d\0A\00"
@kept = global ptr null
declare i32 @printf(ptr, ...)
declare noalias ptr @malloc(i64)
declare noalias ptr @calloc(i64, i64)
declare void @free(ptr)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
define i32 @nothing(i64 %n) noinline {
  %s = shl i64 %n, 2
  %a = call ptr @malloc(i64 %s)
  %b = call ptr @calloc(i64 %n, i64 4)
  call void @llvm.memset.p0.i64(ptr %a, i8 1, i64 %s, i1 false)
  %z = icmp eq ptr %b, null
  br i1 %z, label %bad, label %l
bad:
  ret i32 -1
l:
  %i = phi i64 [ 0, %0 ], [ %j, %l ]
  %p = getelementptr i32, ptr %a, i64 %i
  %v = load i32, ptr %p
  %w = mul i32 %v, 3
  %q = getelementptr i32, ptr %b, i64 %i
  store i32 %w, ptr %q
  %j = add i64 %i, 1
  %c = icmp ult i64 %j, %n
  br i1 %c, label %l, label %o
o:
  call void @free(ptr %b)
  ret i32 7
}
define i32 @read(i64 %n) noinline {
  %s = shl i64 %n, 2
  %a = call ptr @malloc(i64 %s)
  %b = call ptr @calloc(i64 %n, i64 4)
  store i32 5, ptr %a
  call void @llvm.memcpy.p0.p0.i64(ptr %b, ptr %a, i64 4, i1 false)
  %x = load i32, ptr %b
  %q = getelementptr i32, ptr %b, i64 1
  %y = load i32, ptr %q
  %r = add i32 %x, %y
  call void @free(ptr %a)
  call void @free(ptr %b)
  ret i32 %r
}
define i32 @given(i64 %n) noinline {
  %a = call ptr @malloc(i64 %n)
  store i32 11, ptr %a
  store ptr %a, ptr @kept
  ret i32 1
}
define i32 @compared(i64 %n) noinline {
  %a = call ptr @malloc(i64 %n)
  %b = call ptr @malloc(i64 %n)
  store i32 11, ptr %a
  store i32 12, ptr %b
  %c = icmp eq ptr %a, %b
  %r = select i1 %c, i32 2, i32 3
  ret i32 %r
}
; Both calls are the first instructions of the function.
define i32 @first() noinline {
  %a = call ptr @malloc(i64 24)
  %b = call ptr @malloc(i64 4000)
  store i32 1, ptr %a
  store ptr null, ptr %b
  ret i32 0
}
define i32 @main() {
  call i32 @first()
  %a = call i32 @nothing(i64 1000)
  %b = call i32 @read(i64 300)
  %c = call i32 @given(i64 400)
  %d = call i32 @compared(i64 500)
  %p = load ptr, ptr @kept
  %v = load i32, ptr %p
  %w = add i32 %c, %v
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %w, i32 %d)
  ret i32 0
}
