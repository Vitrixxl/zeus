; for (int i = n; i < w * n; i++) d[i] = z[i] - z[i - n];  with 32-bit indices that do not overflow (stb_image_write's PNG filters). The distance
; between the two loads is n: with `i - n` left in 32 bits and extended at each turn, nothing sees it and no vector is made.
target triple = "x86_64-pc-linux-gnu"
define void @filter(ptr noalias %d, ptr %z, i32 %w, i32 %n) {
entry:
  %e = mul nsw i32 %w, %n
  %g = icmp slt i32 %n, %e
  br i1 %g, label %l, label %x
l:
  %i = phi i32 [ %n, %entry ], [ %i1, %l ]
  %a = sext i32 %i to i64
  %p = getelementptr inbounds i8, ptr %z, i64 %a
  %v = load i8, ptr %p, align 1
  %k = sub nsw i32 %i, %n
  %b = sext i32 %k to i64
  %q = getelementptr inbounds i8, ptr %z, i64 %b
  %u = load i8, ptr %q, align 1
  %s = sub i8 %v, %u
  %r = getelementptr inbounds i8, ptr %d, i64 %a
  store i8 %s, ptr %r, align 1
  %i1 = add nsw i32 %i, 1
  %c = icmp slt i32 %i1, %e
  br i1 %c, label %l, label %x
x:
  ret void
}
