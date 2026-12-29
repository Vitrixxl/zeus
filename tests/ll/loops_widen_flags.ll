; Widened counters say that they do not wrap (nuw nsw going up from 0): without it, the number of iterations of a loop by steps of 3 with a
; symbolic bound is unknown and nest cannot vectorize it. Checked by crates/loops/tests/ll.rs. Returns 60 (4 x 15).
define i32 @by3(ptr %p, i32 %n) mustprogress noinline {
entry:
  %g = icmp sgt i32 %n, 0
  br i1 %g, label %loop, label %exit
loop:
  %i = phi i32 [ 0, %entry ], [ %i1, %loop ]
  %x = sext i32 %i to i64
  %q = getelementptr inbounds i32, ptr %p, i64 %x
  store i32 15, ptr %q
  %i1 = add nsw i32 %i, 3
  %c = icmp slt i32 %i1, %n
  br i1 %c, label %loop, label %exit
exit:
  ret i32 0
}
define i32 @main(i32 %argc, ptr %argv) {
  %buf = alloca [16 x i32], align 16
  call void @llvm.memset.p0.i64(ptr %buf, i8 0, i64 64, i1 false)
  %n = add i32 %argc, 10
  %r = call i32 @by3(ptr %buf, i32 %n)
  br label %loop
loop:
  %i = phi i64 [ 0, %0 ], [ %i1, %loop ]
  %s = phi i32 [ 0, %0 ], [ %s1, %loop ]
  %q = getelementptr inbounds i32, ptr %buf, i64 %i
  %v = load i32, ptr %q
  %s1 = add i32 %s, %v
  %i1 = add nuw nsw i64 %i, 1
  %c = icmp ult i64 %i1, 16
  br i1 %c, label %loop, label %exit
exit:
  ret i32 %s1
}
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
