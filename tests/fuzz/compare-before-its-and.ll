; Two comparisons of one `and`: the first test must not come before the `and` is computed.
@fmt = constant [6 x i8] c"%llx\0A\00"
declare i32 @printf(ptr, ...)
define i64 @f(i64 %x) noinline {
  %a = and i64 %x, 1
  %c = icmp eq i64 %a, 0
  %s = sext i1 %c to i32
  %t = add nsw i32 %s, 2
  %u = zext nneg i32 %t to i64
  %m = mul i64 %u, %x
  %d = icmp ne i64 %a, 0
  %e = sext i1 %d to i32
  %g = add nsw i32 %e, 2
  %h = zext nneg i32 %g to i64
  %r = shl i64 %h, 32
  %z = or i64 %r, %m
  ret i64 %z
}
define i32 @main() {
  %a = call i64 @f(i64 8)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %a)
  %b = call i64 @f(i64 9)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %b)
  ret i32 0
}
