; Three arrays read along a row, each with sizes of its own, as in himeno: index ((h * r + i) * c + j) * d + k. One counter and three addresses
; computed before the loop are enough (clang -O3). Zeus kept one 64-bit counter per array: lsr.rs finds the good form, then refuses it because
; the price of what goes before the loop does not subtract the starts of the counters that go away.
define float @rows(ptr %p, i32 %n, i32 %m, i32 %h, i32 %j, i32 %r0, i32 %c0, i32 %d0, i32 %r1, i32 %c1, i32 %d1, i32 %r2, i32 %c2, i32 %d2) {
entry:
  br label %row
row:
  %i = phi i32 [ 0, %entry ], [ %i1, %next ]
  %t = phi float [ 0.0, %entry ], [ %s3, %next ]
  %f0 = mul nsw i32 %h, %r0
  %g0 = add nsw i32 %f0, %i
  %a0 = mul nsw i32 %g0, %c0
  %l0 = add nsw i32 %a0, %j
  %b0 = mul nsw i32 %l0, %d0
  %f1 = mul nsw i32 %h, %r1
  %g1 = add nsw i32 %f1, %i
  %a1 = mul nsw i32 %g1, %c1
  %l1 = add nsw i32 %a1, %j
  %b1 = mul nsw i32 %l1, %d1
  %f2 = mul nsw i32 %h, %r2
  %g2 = add nsw i32 %f2, %i
  %a2 = mul nsw i32 %g2, %c2
  %l2 = add nsw i32 %a2, %j
  %b2 = mul nsw i32 %l2, %d2
  br label %loop
loop:
  %k = phi i32 [ 0, %row ], [ %k1, %loop ]
  %s = phi float [ %t, %row ], [ %s3, %loop ]
  %x0 = add nsw i32 %b0, %k
  %e0 = sext i32 %x0 to i64
  %q0 = getelementptr inbounds float, ptr %p, i64 %e0
  %v0 = load float, ptr %q0, align 4
  %s1 = fadd float %s, %v0
  %x1 = add nsw i32 %b1, %k
  %e1 = sext i32 %x1 to i64
  %q1 = getelementptr inbounds float, ptr %p, i64 %e1
  %v1 = load float, ptr %q1, align 4
  %s2 = fadd float %s1, %v1
  %x2 = add nsw i32 %b2, %k
  %e2 = sext i32 %x2 to i64
  %q2 = getelementptr inbounds float, ptr %p, i64 %e2
  %v2 = load float, ptr %q2, align 4
  %s3 = fadd float %s2, %v2
  %k1 = add nuw nsw i32 %k, 1
  %z = icmp slt i32 %k1, %n
  br i1 %z, label %loop, label %next
next:
  %i1 = add nuw nsw i32 %i, 1
  %w = icmp slt i32 %i1, %m
  br i1 %w, label %row, label %out
out:
  ret float %s3
}
