; for (i = 0; i < 5; i++) for (j = i + 1; j < 5; j++) s += a[i] * a[j];  over a local array. The count of the inner loop is only a
; constant once the outer one (5 turns) is unrolled: then both go away, and the array with them. clang -O3 leaves no loop.
declare void @fill(ptr)
define double @pairs() {
entry:
  %a = alloca [5 x double], align 16
  call void @fill(ptr %a)
  br label %outer
outer:
  %i = phi i64 [ 0, %entry ], [ %i1, %latch ]
  %s = phi double [ 0.0, %entry ], [ %t, %latch ]
  %i1 = add nuw nsw i64 %i, 1
  %c = icmp ult i64 %i1, 5
  br i1 %c, label %pre, label %latch
pre:
  %ip = getelementptr [8 x i8], ptr %a, i64 %i
  %x = load double, ptr %ip, align 8
  br label %inner
inner:
  %j = phi i64 [ %i1, %pre ], [ %j1, %inner ]
  %u = phi double [ %s, %pre ], [ %u1, %inner ]
  %jp = getelementptr [8 x i8], ptr %a, i64 %j
  %y = load double, ptr %jp, align 8
  %m = fmul double %x, %y
  %u1 = fadd double %u, %m
  %j1 = add nuw nsw i64 %j, 1
  %d = icmp ult i64 %j1, 5
  br i1 %d, label %inner, label %latch
latch:
  %t = phi double [ %s, %outer ], [ %u1, %inner ]
  %e = icmp ult i64 %i1, 5
  br i1 %e, label %outer, label %exit
exit:
  ret double %t
}
