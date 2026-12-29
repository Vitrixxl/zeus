; Loop sinking: %dead is read by nobody and its block does not dominate the exit. It must not move there. Prints nothing, returns 3.
define i32 @main(i32 %argc, ptr %argv) {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %i1, %next ]
  %c = icmp eq i32 %i, %argc
  br i1 %c, label %then, label %next
then:
  %x = icmp sgt i32 %i, 1
  %dead = zext i1 %x to i64
  %y = select i1 %x, i32 5, i32 6
  store volatile i32 %y, ptr @g
  br label %next
next:
  %i1 = add nsw i32 %i, 1
  %d = icmp slt i32 %i1, 3
  br i1 %d, label %loop, label %exit
exit:
  ret i32 %i1
}
@g = global i32 0
