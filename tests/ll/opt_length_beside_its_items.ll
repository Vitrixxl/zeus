; A length and its items in one object: writing an item does not change the length when the index is not negative, and may when it is (`back`).
target triple = "x86_64-pc-linux-gnu"
@s = global [12 x i32] zeroinitializer
@fmt = constant [13 x i8] c"%d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @push(ptr %v, i32 %n) noinline {
s:
  br label %h
h:
  %k = phi i32 [ 0, %s ], [ %k2, %h ]
  %len = load i32, ptr %v
  %i = zext i32 %len to i64
  %a = getelementptr inbounds i8, ptr %v, i64 4
  %e = getelementptr inbounds [4 x i8], ptr %a, i64 %i
  store i32 77, ptr %e
  %l2 = add i32 %len, 1
  store i32 %l2, ptr %v
  %k2 = add i32 %k, 1
  %c = icmp ult i32 %k2, %n
  br i1 %c, label %h, label %x
x:
  %r = load i32, ptr %v
  ret i32 %r
}
define i32 @back(ptr %v, i32 %at) noinline {
  %l = load i32, ptr %v
  %i = sext i32 %at to i64
  %a = getelementptr inbounds i8, ptr %v, i64 4
  %e = getelementptr inbounds [4 x i8], ptr %a, i64 %i
  store i32 50, ptr %e
  %m = load i32, ptr %v
  %r = sub i32 %m, %l
  ret i32 %r
}
define i32 @main() {
  %a = call i32 @push(ptr @s, i32 5)
  %b = call i32 @back(ptr @s, i32 3)
  %c = call i32 @back(ptr @s, i32 -1)
  %d = load i32, ptr @s
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d)
  ret i32 0
}
