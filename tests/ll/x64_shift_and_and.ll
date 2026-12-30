; `bits - n` as a shift count, shared by many shifts in a loop: computed once, not folded into each. And of a loop-invariant condition with a compare: the compare first.
target triple = "x86_64-unknown-linux-gnu"
@.f = private constant [7 x i8] c"%d %d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @sum_shifts(ptr %p, i32 %n, i32 %bits) noinline {
entry:
  %amt = sub i32 32, %bits
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %i1, %loop ]
  %s = phi i32 [ 0, %entry ], [ %s1, %loop ]
  %gep = getelementptr i32, ptr %p, i32 %i
  %v = load i32, ptr %gep
  %h1 = lshr i32 %v, %amt
  %h2 = lshr i32 %h1, 1
  %sum = add i32 %h1, %h2
  %s1 = add i32 %s, %sum
  %i1 = add i32 %i, 1
  %done = icmp eq i32 %i1, %n
  br i1 %done, label %out, label %loop
out:
  ret i32 %s1
}
define i32 @andloop(ptr %p, i32 %n, i32 %flag, i32 %want) noinline {
entry:
  %fc = icmp ne i32 %flag, 0
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %i1, %cont ]
  %s = phi i32 [ 0, %entry ], [ %s1, %cont ]
  %gep = getelementptr i32, ptr %p, i32 %i
  %v = load i32, ptr %gep
  %vc = icmp eq i32 %v, %want
  %and = and i1 %fc, %vc
  br i1 %and, label %hit, label %cont
hit:
  br label %cont
cont:
  %add = phi i32 [ %v, %hit ], [ 0, %loop ]
  %s1 = add i32 %s, %add
  %i1 = add i32 %i, 1
  %done = icmp eq i32 %i1, %n
  br i1 %done, label %out, label %loop
out:
  ret i32 %s1
}
define i32 @main() {
  %a = alloca [6 x i32]
  store [6 x i32] [i32 2000000000, i32 7, i32 -250000000, i32 1073741830, i32 999, i32 41], ptr %a
  %b = alloca [6 x i32]
  store [6 x i32] [i32 100, i32 7, i32 250, i32 3, i32 999, i32 41], ptr %b
  %r1 = call i32 @sum_shifts(ptr %a, i32 6, i32 5)
  %r2 = call i32 @andloop(ptr %b, i32 6, i32 1, i32 3)
  %r3 = call i32 @andloop(ptr %b, i32 6, i32 0, i32 3)
  %p1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %r1, i32 %r2)
  %p2 = call i32 (ptr, ...) @printf(ptr @.f, i32 %r3, i32 0)
  ret i32 0
}
