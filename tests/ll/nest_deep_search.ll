; nest: five loops that fill an array, twelve places at a time. The stores may go in loops of their own, in any order, several iterations at a time: every
; combination was estimated from scratch (3 s for this alone). Must compile at once. Prints 3932160.
target triple = "x86_64-unknown-linux-gnu"
@a = global [393216 x i64] zeroinitializer, align 16
@fmt = constant [6 x i8] c"%lld\0A\00"
declare i32 @printf(ptr, ...)
define void @fill(ptr %a) noinline {
entry:
  br label %Li
Li:
  %i = phi i64 [ 0, %entry ], [ %i1, %Ei ]
  %pi = getelementptr [49152 x i64], ptr %a, i64 %i
  br label %Lj
Lj:
  %j = phi i64 [ 0, %Li ], [ %j1, %Ej ]
  %pj = getelementptr [6144 x i64], ptr %pi, i64 %j
  br label %Lk
Lk:
  %k = phi i64 [ 0, %Lj ], [ %k1, %Ek ]
  %pk = getelementptr [768 x i64], ptr %pj, i64 %k
  br label %Ll
Ll:
  %l = phi i64 [ 0, %Lk ], [ %l1, %El ]
  %pl = getelementptr [96 x i64], ptr %pk, i64 %l
  br label %Lm
Lm:
  %m = phi i64 [ 0, %Ll ], [ %m1, %Lm ]
  %pm = getelementptr [12 x i64], ptr %pl, i64 %m
  %q0 = getelementptr i64, ptr %pm, i64 0
  store i64 10, ptr %q0, align 8
  %q1 = getelementptr i64, ptr %pm, i64 1
  store i64 10, ptr %q1, align 8
  %q2 = getelementptr i64, ptr %pm, i64 2
  store i64 10, ptr %q2, align 8
  %q3 = getelementptr i64, ptr %pm, i64 3
  store i64 10, ptr %q3, align 8
  %q4 = getelementptr i64, ptr %pm, i64 4
  store i64 10, ptr %q4, align 8
  %q5 = getelementptr i64, ptr %pm, i64 5
  store i64 10, ptr %q5, align 8
  %q6 = getelementptr i64, ptr %pm, i64 6
  store i64 10, ptr %q6, align 8
  %q7 = getelementptr i64, ptr %pm, i64 7
  store i64 10, ptr %q7, align 8
  %q8 = getelementptr i64, ptr %pm, i64 8
  store i64 10, ptr %q8, align 8
  %q9 = getelementptr i64, ptr %pm, i64 9
  store i64 10, ptr %q9, align 8
  %q10 = getelementptr i64, ptr %pm, i64 10
  store i64 10, ptr %q10, align 8
  %q11 = getelementptr i64, ptr %pm, i64 11
  store i64 10, ptr %q11, align 8
  %m1 = add nuw nsw i64 %m, 1
  %cm = icmp eq i64 %m1, 8
  br i1 %cm, label %El, label %Lm
El:
  %l1 = add nuw nsw i64 %l, 1
  %cl = icmp eq i64 %l1, 8
  br i1 %cl, label %Ek, label %Ll
Ek:
  %k1 = add nuw nsw i64 %k, 1
  %ck = icmp eq i64 %k1, 8
  br i1 %ck, label %Ej, label %Lk
Ej:
  %j1 = add nuw nsw i64 %j, 1
  %cj = icmp eq i64 %j1, 8
  br i1 %cj, label %Ei, label %Lj
Ei:
  %i1 = add nuw nsw i64 %i, 1
  %ci = icmp eq i64 %i1, 8
  br i1 %ci, label %done, label %Li
done:
  ret void
}
define i32 @main() {
entry:
  call void @fill(ptr @a)
  br label %sum
sum:
  %j = phi i64 [ 0, %entry ], [ %j1, %sum ]
  %h = phi i64 [ 0, %entry ], [ %h1, %sum ]
  %q = getelementptr i64, ptr @a, i64 %j
  %y = load i64, ptr %q, align 8
  %h1 = add i64 %h, %y
  %j1 = add nuw nsw i64 %j, 1
  %d = icmp eq i64 %j1, 393216
  br i1 %d, label %end, label %sum
end:
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i64 %h1)
  ret i32 0
}
