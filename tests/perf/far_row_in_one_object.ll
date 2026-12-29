; loops: for (j = 0; j < 256; j++) { a[i] = aa[j][i] - a[i - 1]; aa[j][i] = a[i] + bb[j][i]; }  with a, aa and bb in one object, far apart. The distance
; between aa[j][i] and a[i] (or a[i - 1]) is a constant plus 1024 * j, never small: the load of a[i - 1] can leave the loop, and the store to a[i] wait
; for its end. clang -O3 does both, Zeus neither (TSVC s257: 0.5 to 0.6 of clang).
@g = global [400000 x float] zeroinitializer, align 16
define void @column() {
entry:
  br label %outer
outer:
  %i = phi i64 [ 1, %entry ], [ %i1, %next ]
  %q = getelementptr [4 x i8], ptr @g, i64 %i
  %b = getelementptr i8, ptr %q, i64 -4
  %a = getelementptr inbounds [4 x i8], ptr @g, i64 %i
  br label %loop
loop:
  %j = phi i64 [ 0, %outer ], [ %j1, %loop ]
  %r = getelementptr inbounds [1024 x i8], ptr getelementptr (i8, ptr @g, i64 640192), i64 %j
  %p = getelementptr inbounds [4 x i8], ptr %r, i64 %i
  %x = load float, ptr %p, align 4
  %y = load float, ptr %b, align 4
  %d = fsub float %x, %y
  store float %d, ptr %a, align 4
  %s = getelementptr inbounds [1024 x i8], ptr getelementptr (i8, ptr @g, i64 902416), i64 %j
  %t = getelementptr inbounds [4 x i8], ptr %s, i64 %i
  %z = load float, ptr %t, align 4
  %e = fadd float %d, %z
  store float %e, ptr %p, align 4
  %j1 = add nuw nsw i64 %j, 1
  %c = icmp ult i64 %j1, 256
  br i1 %c, label %loop, label %next
next:
  %i1 = add nuw nsw i64 %i, 1
  %o = icmp ult i64 %i1, 256
  br i1 %o, label %outer, label %exit
exit:
  ret void
}
