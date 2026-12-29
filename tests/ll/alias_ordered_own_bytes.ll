; A seq_cst access touches its own bytes, even in a local object nobody else sees: the load must stay in the loop. Returns 10.
define i32 @main() {
entry:
  %a = alloca i32, align 4
  store i32 0, ptr %a, align 4
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %i1, %loop ]
  %s = phi i32 [ 0, %entry ], [ %s1, %loop ]
  %o = atomicrmw add ptr %a, i32 1 seq_cst, align 4
  %v = load i32, ptr %a, align 4
  %s1 = add i32 %s, %v
  %i1 = add nuw nsw i32 %i, 1
  %c = icmp ult i32 %i1, 4
  br i1 %c, label %loop, label %exit
exit:
  ret i32 %s1
}
