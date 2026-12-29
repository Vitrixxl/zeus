; The ends of a slice compared as numbers, as rustc writes `iter.is_empty()`: known when both are in one object at constant places, an index otherwise.
@g = private constant [6 x i8] c"abcdef"
@fmt = private constant [16 x i8] c"%d %d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
declare void @fill(ptr) 
define i32 @local(ptr %q) noinline {
  %a = alloca [6 x i8], align 1
  %v = load i8, ptr %q
  store i8 %v, ptr %a
  %e = getelementptr i8, ptr %a, i64 6
  %x = ptrtoint ptr %e to i64
  %y = ptrtoint ptr %a to i64
  %c = icmp eq i64 %x, %y
  %d = icmp ugt i64 %x, %y
  %m = select i1 %c, i32 100, i32 1
  %n = select i1 %d, i32 10, i32 1000
  %w = load i8, ptr %a
  %z = zext i8 %w to i32
  %s = add i32 %m, %n
  %t = add i32 %s, %z
  ret i32 %t
}
define i32 @constant() noinline {
  %x = ptrtoint ptr getelementptr (i8, ptr @g, i64 1) to i64
  %y = ptrtoint ptr @g to i64
  %c = icmp ne i64 %x, %y
  %r = select i1 %c, i32 7, i32 8
  ret i32 %r
}
define i32 @index(ptr %p, i64 %i, i64 %j) noinline {
  %a = getelementptr inbounds i32, ptr %p, i64 %i
  %b = getelementptr inbounds i32, ptr %p, i64 %j
  %x = ptrtoint ptr %a to i64
  %y = ptrtoint ptr %b to i64
  %c = icmp eq i64 %x, %y
  %d = icmp ult i64 %x, %y
  %e = icmp slt i64 %x, %y
  %m = select i1 %c, i32 1, i32 2
  %n = select i1 %d, i32 10, i32 20
  %o = select i1 %e, i32 100, i32 200
  %s = add i32 %m, %n
  %t = add i32 %s, %o
  ret i32 %t
}
define i32 @main() {
  %m = alloca [16 x i32]
  %a = call i32 @local(ptr @g)
  %b = call i32 @constant()
  %c = call i32 @index(ptr %m, i64 3, i64 5)
  %d = call i32 @index(ptr %m, i64 5, i64 5)
  %e = call i32 @index(ptr %m, i64 7, i64 5)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d, i32 %e)
  ret i32 0
}
