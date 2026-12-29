; LSR: two pointers that move together, 8 GiB apart. The distance does not fit in the displacement of an address, and must not be cut to
; 32 bits. Returns 12 (4 times 3).
@sink = global ptr null
define i32 @main(i32 %argc, ptr %argv) {
entry:
  %n = add i32 %argc, 3
  %buf = alloca [64 x i8], align 16
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %i1, %loop ]
  %p = phi ptr [ %buf, %entry ], [ %p1, %loop ]
  %s = phi i32 [ 0, %entry ], [ %s1, %loop ]
  store volatile ptr %p, ptr @sink
  %far = getelementptr i8, ptr %p, i64 8589934592
  store volatile ptr %far, ptr @sink
  %q = load volatile ptr, ptr @sink
  %a = ptrtoint ptr %q to i64
  %b = ptrtoint ptr %buf to i64
  %d = sub i64 %a, %b
  %hi = lshr i64 %d, 32
  %h = trunc i64 %hi to i32
  %h1 = add i32 %h, 1
  %s1 = add i32 %s, %h1
  %p1 = getelementptr inbounds i8, ptr %p, i64 8
  %i1 = add nuw nsw i32 %i, 1
  %c = icmp slt i32 %i1, %n
  br i1 %c, label %loop, label %exit
exit:
  ret i32 %s1
}
