; loops, nest: for (j..10) { s = 0; for (k..10) s += a[k] * m[k][j]; r[j] = s; }  where m is a table of pointers to rows. Each turn of the inner loop has a row
; of its own: nothing for vectors, until it is unrolled whole. Then the ten rows are read once, before the loop on j, which takes vectors
; (more than 12 places to compare first). Shootout's matrix: 0.70 of clang -O3 to 2.4, and 0.77 to 1.09 in C++.
define void @row(ptr %a, ptr %m, ptr %r) {
entry:
  br label %outer
outer:
  %j = phi i64 [ 0, %entry ], [ %j1, %next ]
  br label %inner
inner:
  %k = phi i64 [ 0, %outer ], [ %k1, %inner ]
  %s = phi i32 [ 0, %outer ], [ %s1, %inner ]
  %ap = getelementptr inbounds [4 x i8], ptr %a, i64 %k
  %x = load i32, ptr %ap, align 4, !tbaa !1
  %mp = getelementptr inbounds [8 x i8], ptr %m, i64 %k
  %row = load ptr, ptr %mp, align 8, !tbaa !4
  %bp = getelementptr inbounds [4 x i8], ptr %row, i64 %j
  %y = load i32, ptr %bp, align 4, !tbaa !1
  %z = mul nsw i32 %x, %y
  %s1 = add nsw i32 %s, %z
  %k1 = add nuw nsw i64 %k, 1
  %c = icmp ult i64 %k1, 10
  br i1 %c, label %inner, label %next
next:
  %rp = getelementptr inbounds [4 x i8], ptr %r, i64 %j
  store i32 %s1, ptr %rp, align 4, !tbaa !1
  %j1 = add nuw nsw i64 %j, 1
  %d = icmp ult i64 %j1, 10
  br i1 %d, label %outer, label %exit
exit:
  ret void
}
!1 = !{!2, !2, i64 0}
!2 = !{!"int", !3}
!3 = !{!"char", !6}
!4 = !{!5, !5, i64 0}
!5 = !{!"pointer", !3}
!6 = !{!"C"}
