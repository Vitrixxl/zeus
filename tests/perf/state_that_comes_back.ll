; loops: j = 1, k = 2, l = 3; for (..) { j = j * (k - j) * (l - k); k = l * k - (l - j) * k; l = (l - k) * (k + j); a[l] = j + k + l; }  All three come back to
; what they were: constants, but only if all are supposed to be at once (`still.rs`). ss-whetstone: 0.86 of clang -O3 to 0.95.
define void @ints(ptr %a, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %l = phi i32 [ 3, %entry ], [ %l1, %loop ]
  %j = phi i32 [ 1, %entry ], [ %j1, %loop ]
  %k = phi i32 [ 2, %entry ], [ %k1, %loop ]
  %d = sub nsw i32 %k, %j
  %m = mul nsw i32 %j, %d
  %e = sub nsw i32 %l, %k
  %j1 = mul nsw i32 %m, %e
  %k1 = mul i32 %k, %j1
  %f = sub nsw i32 %l, %k1
  %g = add nsw i32 %j1, %k1
  %l1 = mul nsw i32 %f, %g
  %h = add nsw i32 %g, %l1
  %x = sext i32 %l1 to i64
  %p = getelementptr inbounds [4 x i8], ptr %a, i64 %x
  store i32 %h, ptr %p, align 4
  %i1 = add nuw nsw i64 %i, 1
  %c = icmp ult i64 %i1, %n
  br i1 %c, label %loop, label %exit
exit:
  ret void
}
