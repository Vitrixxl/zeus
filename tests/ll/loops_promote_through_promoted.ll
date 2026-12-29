; Two promotions in a row: once %slot lives in a register, the store through what was loaded from it goes to a different address at
; each iteration, and must stay in the loop. Returns 6 (three cells written, 1 + 2 + 3).
@cells = global [4 x i32] zeroinitializer
define i32 @main() {
entry:
  %slot = alloca ptr, align 8
  store ptr @cells, ptr %slot, align 8
  br label %loop
loop:
  %i = phi i32 [ 1, %entry ], [ %i1, %loop ]
  %p = load ptr, ptr %slot, align 8
  store i32 %i, ptr %p, align 4
  %q = getelementptr inbounds i8, ptr %p, i64 4
  store ptr %q, ptr %slot, align 8
  %i1 = add nuw nsw i32 %i, 1
  %c = icmp ult i32 %i1, 4
  br i1 %c, label %loop, label %exit
exit:
  %a = load i32, ptr @cells, align 4
  %b = load i32, ptr getelementptr inbounds (i8, ptr @cells, i64 4), align 4
  %d = load i32, ptr getelementptr inbounds (i8, ptr @cells, i64 8), align 4
  %s = add i32 %a, %b
  %t = add i32 %s, %d
  ret i32 %t
}
