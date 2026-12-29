; LSR: the block after the loop holds a one-input phi and nothing but a jump. What it copies is computed there and takes its place.
; Returns 47 (38 + 9).
define i32 @main(i32 %argc, ptr %argv) {
entry:
  %n = add i32 %argc, 8
  %buf = alloca [64 x i8], align 16
  call void @llvm.memset.p0.i64(ptr %buf, i8 1, i64 64, i1 false)
  br label %loop
loop:
  %i = phi i64 [ 38, %entry ], [ %i1, %loop ]
  %k = phi i32 [ 0, %entry ], [ %k1, %loop ]
  %d = sub i64 %i, 38
  %p = getelementptr inbounds i8, ptr %buf, i64 %d
  %v = load i8, ptr %p
  %w = add i8 %v, 1
  store i8 %w, ptr %p
  %i1 = add nuw nsw i64 %i, 1
  %k1 = add nuw nsw i32 %k, 1
  %c = icmp slt i32 %k1, %n
  br i1 %c, label %loop, label %out
out:
  %copy = phi i64 [ %i1, %loop ]
  br label %join
join:
  %r = phi i64 [ %copy, %out ]
  %t = trunc i64 %r to i32
  ret i32 %t
}
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
