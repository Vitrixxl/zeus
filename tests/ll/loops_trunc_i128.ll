; Scalar evolution stops at values wider than 64 bits: a loop whose bound is the low part of an i128. Returns 45.
define i32 @main(i32 %argc, ptr %argv) {
entry:
  %w = zext i32 %argc to i128
  %x = mul i128 %w, 10
  %n = trunc i128 %x to i32
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %i1, %loop ]
  %s = phi i32 [ 0, %entry ], [ %s1, %loop ]
  %s1 = add i32 %s, %i
  %i1 = add nuw nsw i32 %i, 1
  %c = icmp slt i32 %i1, %n
  br i1 %c, label %loop, label %exit
exit:
  ret i32 %s1
}
