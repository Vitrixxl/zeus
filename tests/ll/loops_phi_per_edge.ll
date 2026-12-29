; A phi made to repair SSA has one entry per edge, like any other: the switch goes to %join by two cases. Unrolling, then removing one
; of the edges, must leave the other entry. Returns 21.
@g = global i32 0
define i32 @main(i32 %argc, ptr %argv) {
entry:
  %n = add i32 %argc, 6
  br label %head
head:
  %i = phi i32 [ 0, %entry ], [ %i1, %join ]
  %x = phi i32 [ 0, %entry ], [ %y, %join ]
  %c = icmp slt i32 %i, %n
  br i1 %c, label %body, label %exit
body:
  %o = and i32 %i, 3
  switch i32 %o, label %other [
    i32 0, label %join
    i32 2, label %join
  ]
other:
  %x1 = add i32 %x, %i
  store volatile i32 %x1, ptr @g
  br label %join
join:
  %z = phi i32 [ %x, %body ], [ %x, %body ], [ %x1, %other ]
  %e = sub i32 %n, %i
  %even = and i32 %i, 1
  %odd = xor i32 %even, 1
  %d = mul i32 %odd, %i
  %y = add i32 %z, %d
  %i1 = add nsw i32 %i, 1
  br label %head
exit:
  ret i32 %x
}
