; A phi of a legal type whose first value has undefined lanes is rewritten: its users, legal themselves, must follow. Returns 73.
define i32 @main() {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %i1, %loop ]
  %last = phi <4 x i32> [ <i32 poison, i32 poison, i32 poison, i32 7>, %entry ], [ %v, %loop ]
  %sum = phi <4 x i32> [ zeroinitializer, %entry ], [ %sum1, %loop ]
  %first = insertelement <4 x i32> poison, i32 %i, i64 0
  %all = shufflevector <4 x i32> %first, <4 x i32> poison, <4 x i32> zeroinitializer
  %v = add <4 x i32> %all, <i32 1, i32 2, i32 3, i32 4>
  %before = shufflevector <4 x i32> %last, <4 x i32> %v, <4 x i32> <i32 3, i32 4, i32 5, i32 6>
  %sum1 = add <4 x i32> %sum, %before
  %i1 = add nuw nsw i32 %i, 4
  %c = icmp ult i32 %i1, 12
  br i1 %c, label %loop, label %exit
exit:
  %a = extractelement <4 x i32> %sum1, i64 0
  %b = extractelement <4 x i32> %sum1, i64 1
  %d = extractelement <4 x i32> %sum1, i64 2
  %e = extractelement <4 x i32> %sum1, i64 3
  %ab = add i32 %a, %b
  %de = add i32 %d, %e
  %r = add i32 %ab, %de
  ret i32 %r
}
