; A value needed only on a rare way out of a loop, computed from a register that is still alive there: on that edge, not on every turn.
target triple = "x86_64-unknown-linux-gnu"
@.f = private constant [7 x i8] c"%d %d\0A\00"
declare i32 @printf(ptr, ...)
define void @find(ptr %p, i64 %n, i32 %want, ptr %atp, ptr %lenp) noinline {
entry:
  %end = getelementptr i32, ptr %p, i64 %n
  br label %loop
loop:
  %q = phi ptr [ %p, %entry ], [ %q1, %cont ]
  %v = load i32, ptr %q
  %hit = icmp eq i32 %v, %want
  br i1 %hit, label %found, label %cont
cont:
  %q1 = getelementptr i32, ptr %q, i64 1
  %done = icmp eq ptr %q1, %end
  br i1 %done, label %notfound, label %loop
found:
  %qi = ptrtoint ptr %q to i64
  %pi = ptrtoint ptr %p to i64
  %off = sub i64 %qi, %pi
  %idx = ashr exact i64 %off, 2
  %extra = add nsw i64 %idx, 1000
  store i64 %extra, ptr %atp
  store i32 1, ptr %lenp
  ret void
notfound:
  store i64 -1, ptr %atp
  store i32 0, ptr %lenp
  ret void
}
define i32 @main() {
  %a = alloca [8 x i32]
  store [8 x i32] [i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8], ptr %a
  %at = alloca i64
  %len = alloca i32
  call void @find(ptr %a, i64 8, i32 5, ptr %at, ptr %len)
  %v1 = load i64, ptr %at
  %l1 = load i32, ptr %len
  %r1 = call i32 (ptr, ...) @printf(ptr @.f, i64 %v1, i32 %l1)
  call void @find(ptr %a, i64 8, i32 99, ptr %at, ptr %len)
  %v2 = load i64, ptr %at
  %l2 = load i32, ptr %len
  %r2 = call i32 (ptr, ...) @printf(ptr @.f, i64 %v2, i32 %l2)
  ret i32 0
}
