; `c ? &a : &b`: a jump when the address is kept, passed on or compared (which object it is says what comes next), a `cmov` when it is read through. Two choices on
; one condition, a choice of choices, one read by a phi (x64, `guess::find_objects`).
@.f = private constant [13 x i8] c"%d %d %d %d\0A\00"
@yes = global i64 11
@no = global i64 22
@near = internal global [4 x i32] [i32 1, i32 2, i32 3, i32 4]
@far = internal global [4 x i32] [i32 10, i32 20, i32 30, i32 40]
@slot = global [4 x ptr] zeroinitializer
declare i32 @printf(ptr, ...)
define void @keep(i32 %x, i32 %y, i64 %at) noinline {
  %c = icmp slt i32 %x, %y
  %p = select i1 %c, ptr @yes, ptr @no
  %q = select i1 %c, ptr @no, ptr @yes
  %s = getelementptr ptr, ptr @slot, i64 %at
  store ptr %p, ptr %s
  %s1 = getelementptr ptr, ptr %s, i64 1
  store ptr %q, ptr %s1
  ret void
}
define i32 @table(i32 %x, i64 %i) noinline {
  %c = icmp eq i32 %x, 0
  %p = select i1 %c, ptr @near, ptr @far
  %q = getelementptr i32, ptr %p, i64 %i
  %v = load i32, ptr %q
  ret i32 %v
}
define ptr @three(i32 %x, double %d) noinline {
  %c = icmp ugt i32 %x, 5
  %e = fcmp olt double %d, 1.0
  %p = select i1 %c, ptr @yes, ptr @no
  %q = select i1 %e, ptr %p, ptr @slot
  ret ptr %q
}
define i32 @steps(i32 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %j, %loop ]
  %o = phi ptr [ @no, %entry ], [ %p, %loop ]
  %sum = phi i32 [ 0, %entry ], [ %s, %loop ]
  %same = icmp eq ptr %o, @yes
  %add = select i1 %same, i32 3, i32 1
  %s = add i32 %sum, %add
  %b = and i32 %i, 5
  %c = icmp eq i32 %b, 4
  %p = select i1 %c, ptr @yes, ptr @no
  %j = add i32 %i, 1
  %e = icmp eq i32 %j, %n
  br i1 %e, label %out, label %loop
out:
  ret i32 %s
}
define i32 @which(ptr %p) noinline {
  %a = icmp eq ptr %p, @yes
  %b = icmp eq ptr %p, @no
  %c = select i1 %a, i32 1, i32 0
  %d = select i1 %b, i32 2, i32 %c
  ret i32 %d
}
define i32 @main() {
  call void @keep(i32 1, i32 2, i64 0)
  call void @keep(i32 2, i32 1, i64 2)
  %s1 = getelementptr ptr, ptr @slot, i64 1
  %s2 = getelementptr ptr, ptr @slot, i64 2
  %s3 = getelementptr ptr, ptr @slot, i64 3
  %p0 = load ptr, ptr @slot
  %p1 = load ptr, ptr %s1
  %p2 = load ptr, ptr %s2
  %p3 = load ptr, ptr %s3
  %a = call i32 @which(ptr %p0)
  %b = call i32 @which(ptr %p1)
  %c = call i32 @which(ptr %p2)
  %d = call i32 @which(ptr %p3)
  %x1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %a, i32 %b, i32 %c, i32 %d)
  %e = call i32 @table(i32 0, i64 2)
  %f = call i32 @table(i32 1, i64 3)
  %g = call i32 @steps(i32 20)
  %h = call i32 @steps(i32 5)
  %x2 = call i32 (ptr, ...) @printf(ptr @.f, i32 %e, i32 %f, i32 %g, i32 %h)
  %t1 = call ptr @three(i32 9, double 0.5)
  %t2 = call ptr @three(i32 1, double 0.5)
  %t3 = call ptr @three(i32 9, double 1.5)
  %i = call i32 @which(ptr %t1)
  %j = call i32 @which(ptr %t2)
  %k = call i32 @which(ptr %t3)
  %x3 = call i32 (ptr, ...) @printf(ptr @.f, i32 %i, i32 %j, i32 %k, i32 0)
  ret i32 0
}
