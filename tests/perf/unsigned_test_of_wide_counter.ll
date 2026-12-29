; loops: for (k = j; k < 850; k++) t[k] = max(t[k], x + u[k]);  with a 32-bit k known by its sign, tested without it. The counter became a 64-bit one and the
; test stayed on its low half: no vector. Extending both signs keeps the unsigned order too. tuned-nussinov: 0.30 of clang -O3 to 1.33.
define void @push(ptr noalias %t, ptr noalias %u, i32 %x, i32 %j) {
entry:
  br label %loop
loop:
  %k = phi i32 [ %j, %entry ], [ %k1, %loop ]
  %i = sext i32 %k to i64
  %p = getelementptr inbounds [4 x i8], ptr %t, i64 %i
  %a = load i32, ptr %p, align 4
  %q = getelementptr inbounds [4 x i8], ptr %u, i64 %i
  %b = load i32, ptr %q, align 4
  %c = add nsw i32 %x, %b
  %m = call i32 @llvm.smax.i32(i32 %a, i32 %c)
  store i32 %m, ptr %p, align 4
  %k1 = add nsw i32 %k, 1
  %d = icmp ult i32 %k, 849
  br i1 %d, label %loop, label %exit
exit:
  ret void
}
declare i32 @llvm.smax.i32(i32, i32)
