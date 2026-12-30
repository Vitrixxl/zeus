; What Rust's allocator becomes once its body is known (whole program): malloc, or posix_memalign when the size is less than the alignment. With an alignment of 8 they are the same call.
@fmt = private constant [17 x i8] c"%d %d %llx %lld\0A\00"
declare ptr @malloc(i64)
declare i32 @posix_memalign(ptr, i64, i64)
declare void @free(ptr)
declare i32 @printf(ptr, ...)

define noalias ptr @alloc(i64 %n, i64 %align) alwaysinline {
  %s = alloca ptr
  %small = icmp ult i64 %n, %align
  %big = icmp ugt i64 %align, 16
  %c = or i1 %small, %big
  br i1 %c, label %aligned, label %plain
aligned:
  store ptr null, ptr %s
  %e = call i32 @posix_memalign(ptr %s, i64 %align, i64 %n)
  %ok = icmp eq i32 %e, 0
  %p = load ptr, ptr %s
  %r = select i1 %ok, ptr %p, ptr null
  ret ptr %r
plain:
  %m = call ptr @malloc(i64 %n)
  ret ptr %m
}
define i64 @use(i64 %n) noinline {
  %a = call ptr @alloc(i64 %n, i64 8)
  %b = call ptr @alloc(i64 %n, i64 8)
  store i8 7, ptr %a
  store i8 9, ptr %b
  %x = load i8, ptr %a
  %i = ptrtoint ptr %a to i64
  %l = and i64 %i, 7
  %z = zext i8 %x to i64
  %r = add i64 %l, %z
  call void @free(ptr %a)
  call void @free(ptr %b)
  ret i64 %r
}
define i64 @wide(i64 %n) noinline {
  %a = call ptr @alloc(i64 %n, i64 64)
  store i8 1, ptr %a
  %i = ptrtoint ptr %a to i64
  %l = and i64 %i, 63
  call void @free(ptr %a)
  ret i64 %l
}
define i32 @fails(i64 %n) noinline {
  %s = alloca ptr
  %e = call i32 @posix_memalign(ptr %s, i64 8, i64 %n)
  ret i32 %e
}
define i32 @wrong(i64 %n) noinline {
  %s = alloca ptr
  %e = call i32 @posix_memalign(ptr %s, i64 4, i64 %n)
  ret i32 %e
}
define i32 @main() {
  %a = call i64 @use(i64 3)
  %b = call i64 @use(i64 100)
  %w = call i64 @wide(i64 100)
  %x = add i64 %a, %b
  %y = add i64 %x, %w
  %f = call i32 @fails(i64 40)
  %g = call i32 @wrong(i64 10)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %f, i32 %g, i64 %x, i64 %y)
  ret i32 0
}
