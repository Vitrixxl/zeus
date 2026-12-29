; Rotation: the first block of the body starts with a phi that copies one of the header. Returns 63 (0, 1, 3, 7, ... 6 times).
define i32 @main(i32 %argc, ptr %argv) {
entry:
  %n = add i32 %argc, 5
  br label %head
head:
  %i = phi i32 [ 0, %entry ], [ %i1, %body ]
  %x = phi i32 [ 0, %entry ], [ %y, %body ]
  %c = icmp slt i32 %i, %n
  br i1 %c, label %body, label %exit
body:
  %copy = phi i32 [ %x, %head ]
  %two = shl i32 %copy, 1
  %y = or disjoint i32 %two, 1
  %i1 = add nsw i32 %i, 1
  br label %head
exit:
  ret i32 %x
}
