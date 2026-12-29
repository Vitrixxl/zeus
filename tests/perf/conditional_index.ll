; loops: for (i..32000) if (b[i] > 0) a[n++] = b[i];  with a 32-bit n. It is no counter, but all it is made of is exact: it lives in 64 bits, without an extension
; at each use (`web.rs`). And a jump back right after another branch costs more: 1.72 cycles alone, 1.22 by two, 1.03 by four (`unroll.rs`,
; only for a large count known here). tsvc-packing: 0.77 of clang -O3 to 1.23.
define i32 @pack(ptr noalias %a, ptr noalias %b) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %n = phi i32 [ 0, %entry ], [ %n2, %next ]
  %p = getelementptr inbounds [4 x i8], ptr %b, i64 %i
  %x = load float, ptr %p, align 4
  %c = fcmp ogt float %x, 0.0
  br i1 %c, label %keep, label %next
keep:
  %n1 = add nsw i32 %n, 1
  %e = sext i32 %n to i64
  %q = getelementptr inbounds [4 x i8], ptr %a, i64 %e
  store float %x, ptr %q, align 4
  br label %next
next:
  %n2 = phi i32 [ %n, %loop ], [ %n1, %keep ]
  %i1 = add nuw nsw i64 %i, 1
  %d = icmp ult i64 %i1, 32000
  br i1 %d, label %loop, label %exit
exit:
  ret i32 %n2
}
