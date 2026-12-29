; The gradient of Perlin's noise (ss-perlin 0.41): u and v are chosen, then negated, by bits of a hash that nobody can predict. Two causes. opt: an empty
; `if` on a phi was threaded into four copies of what follows before it could become a `select` (`flow::choices` now goes first, as LLVM). x64: `c ? x : -x` on
; floats was a jump; now the bit goes to the place of the sign, and `c ? x : y` through a mask when c is a bit of a number that changes in the loop.
@perm = external global [512 x i32]
define double @noise(double %x, double %y, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %sum ]
  %t = phi double [ 0.0, %entry ], [ %t1, %sum ]
  %k = and i64 %i, 511
  %p = getelementptr i32, ptr @perm, i64 %k
  %h = load i32, ptr %p
  %c = and i32 %h, 8
  %low = icmp eq i32 %c, 0
  br i1 %low, label %a, label %b
a:
  br label %u
b:
  br label %u
u:
  %uu = phi double [ %x, %a ], [ %y, %b ]
  %h1 = and i32 %h, 1
  %even = icmp eq i32 %h1, 0
  br i1 %even, label %sum, label %minus
minus:
  %m = fneg double %uu
  br label %sum
sum:
  %s = phi double [ %uu, %u ], [ %m, %minus ]
  %t1 = fadd double %t, %s
  %i1 = add i64 %i, 1
  %e = icmp eq i64 %i1, %n
  br i1 %e, label %out, label %loop
out:
  ret double %t1
}
