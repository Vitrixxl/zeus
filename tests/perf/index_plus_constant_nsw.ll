; a[x + (k + 1)] with 32-bit indices that do not overflow. `(p + c) + y` becomes `(p + y) + c` in opt, which loses nsw: the extension to 64 bits
; can no longer go through the sum, and each turn computes `lea; movslq` again. @both can keep its flags (nuw and nsw on both sums, c >= 0);
; @signed cannot, and is better left alone. clang -O3 has no movslq in either loop.
define float @both(ptr %p, i32 %x, i32 %n) {
entry:
  br label %loop
loop:
  %k = phi i32 [ 0, %entry ], [ %k1, %loop ]
  %s = phi float [ 0.0, %entry ], [ %t, %loop ]
  %a = add nuw nsw i32 %k, 1
  %i = add nuw nsw i32 %a, %x
  %e = sext i32 %i to i64
  %q = getelementptr inbounds float, ptr %p, i64 %e
  %v = load float, ptr %q, align 4
  %t = fadd float %s, %v
  %k1 = add nuw nsw i32 %k, 1
  %c = icmp slt i32 %k1, %n
  br i1 %c, label %loop, label %out
out:
  ret float %t
}
define float @signed(ptr %p, i32 %x, i32 %n) {
entry:
  br label %loop
loop:
  %k = phi i32 [ 0, %entry ], [ %k1, %loop ]
  %s = phi float [ 0.0, %entry ], [ %t, %loop ]
  %a = add nsw i32 %k, -1
  %i = add nsw i32 %a, %x
  %e = sext i32 %i to i64
  %q = getelementptr inbounds float, ptr %p, i64 %e
  %v = load float, ptr %q, align 4
  %t = fadd float %s, %v
  %k1 = add nuw nsw i32 %k, 1
  %c = icmp slt i32 %k1, %n
  br i1 %c, label %loop, label %out
out:
  ret float %t
}
