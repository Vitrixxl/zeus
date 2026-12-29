; nest: a loop entered from two places (guards folded after `loops` made its preheader): the vectorizers want one, and make the missing block now. Shows with
; `nestopt -alone` only, the whole compiler makes that block for this small one. ss-st-oscar lost a third of its vectors that way.
define void @copy(ptr noalias %a, ptr noalias %b, i1 %c, i64 %n) {
entry:
  br i1 %c, label %one, label %two
one:
  store float 1.0, ptr %b, align 4
  br label %loop
two:
  store float 2.0, ptr %b, align 4
  br label %loop
loop:
  %i = phi i64 [ 0, %one ], [ 1, %two ], [ %i1, %loop ]
  %p = getelementptr inbounds [4 x i8], ptr %b, i64 %i
  %x = load float, ptr %p, align 4
  %y = fmul float %x, 3.0
  %q = getelementptr inbounds [4 x i8], ptr %a, i64 %i
  store float %y, ptr %q, align 4
  %i1 = add nuw nsw i64 %i, 1
  %d = icmp ult i64 %i1, %n
  br i1 %d, label %loop, label %exit
exit:
  ret void
}
