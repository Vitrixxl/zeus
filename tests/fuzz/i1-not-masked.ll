; -O0: arithmetic on i1 (ashr, add) must leave a clean 0 or 1 for the sext or branch that follows.
@fmt = constant [6 x i8] c"%llx\0A\00"
declare i32 @printf(ptr, ...)
define i64 @sx(i64 %a) noinline { %t = trunc i64 %a to i1
 %s = sext i1 %t to i64
 ret i64 %s }
define i64 @br(i64 %a) noinline { %t = trunc i64 %a to i1
 br i1 %t, label %y, label %n
y:
 ret i64 1
n:
 ret i64 0 }
define i1 @rt(i64 %a) noinline { %t = trunc i64 %a to i1
 ret i1 %t }
define i64 @sh(i64 %a) noinline { %t = trunc i64 %a to i1
 %u = ashr i1 %t, false
 %s = sext i1 %u to i64
 ret i64 %s }
define i64 @cm(i64 %a, i64 %b) noinline { %t = trunc i64 %a to i1
 %u = trunc i64 %b to i1
 %c = icmp eq i1 %t, %u
 %s = zext i1 %c to i64
 ret i64 %s }
define i64 @ad(i64 %a, i64 %b) noinline { %t = trunc i64 %a to i1
 %u = trunc i64 %b to i1
 %c = add i1 %t, %u
 br i1 %c, label %y, label %n
y:
 ret i64 1
n:
 ret i64 0 }
define i32 @main() {
 %a = call i64 @sx(i64 6)
 %b = call i64 @br(i64 6)
 %c1 = call i1 @rt(i64 6)
 %c = sext i1 %c1 to i64
 %d = call i64 @sh(i64 7)
 %e = call i64 @cm(i64 6, i64 4)
 %f = call i64 @ad(i64 7, i64 5)
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %a)
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %b)
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %c)
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %d)
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %e)
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %f)
 ret i32 0
}
