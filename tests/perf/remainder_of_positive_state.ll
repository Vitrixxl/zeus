; loops: x = 1325; for (..) { x = 3125 * x % 65536; a[i] = (x - 32768.0) / 16384.0; }  x starts positive, and so does 3125 * x, which does not overflow: true for all the
; loops around at once, or not at all (`still.rs`, `positive`). Then the signed remainder is `x & 65535`: 4 cycles in the chain instead of 8.
; ss-linpack-pc: 0.72 of clang -O3 to 0.91.
; opt, not done: `(float)(((double)x - 32768.0) * 2^-14)` is `(float)(x - 32768) * 2^-14f`, as clang -O3 writes it.
define void @matgen(ptr %a, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1325, %entry ], [ %x1, %loop ]
  %m = mul nsw i32 %x, 3125
  %x1 = srem i32 %m, 65536
  %d = sitofp i32 %x1 to double
  %s = fadd double %d, -3.276800e+04
  %q = fmul double %s, 6.103515625e-05
  %f = fptrunc double %q to float
  %p = getelementptr inbounds [4 x i8], ptr %a, i64 %i
  store float %f, ptr %p, align 4
  %i1 = add nuw nsw i64 %i, 1
  %c = icmp ult i64 %i1, %n
  br i1 %c, label %loop, label %exit
exit:
  ret void
}
