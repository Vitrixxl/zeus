; Sums and differences of several words, written with 128 bits, with comparisons, with overflow intrinsics, in chains and in loops; comparisons of 128 and 256 bits. The carry stays in the
; flags from one word to the next (x64: `carry.rs`, `int::add_compare`; legal: `carry.rs`, `int::add_bit`). Prints a checksum. (Made from C by clang -O1.)
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@V = internal unnamed_addr constant [9 x i64] [i64 0, i64 1, i64 -1, i64 -2, i64 -9223372036854775808, i64 9223372036854775807, i64 7, i64 -8, i64 1311768467463790320], align 16
@.str = private unnamed_addr constant [5 x i8] c"%lx\0A\00", align 1
define dso_local noundef i128 @add128(i128 noundef %a, i128 noundef %b) {
entry:
  %add = add i128 %b, %a
  ret i128 %add
}
define dso_local noundef i128 @sub128(i128 noundef %a, i128 noundef %b) {
entry:
  %sub = sub i128 %a, %b
  ret i128 %sub
}
define dso_local void @two(ptr nofree noundef writeonly captures(none) initializes((0, 16)) %r, i64 noundef %a, i64 noundef %b, i64 noundef %c, i64 noundef %d) {
entry:
  %add = add i64 %b, %a
  %add1 = add i64 %d, %c
  %cmp = icmp ult i64 %add, %a
  %conv2 = zext i1 %cmp to i64
  %add3 = add i64 %add1, %conv2
  store i64 %add, ptr %r, align 8
  %arrayidx4 = getelementptr inbounds nuw i8, ptr %r, i64 8
  store i64 %add3, ptr %arrayidx4, align 8
  ret void
}
declare void @llvm.lifetime.start.p0(ptr captures(none))
declare void @llvm.lifetime.end.p0(ptr captures(none))
define dso_local void @one(ptr nofree noundef writeonly captures(none) initializes((0, 16)) %r, i64 noundef %a, i64 noundef %b, i64 noundef %c) {
entry:
  %add = add i64 %b, %a
  store i64 %add, ptr %r, align 8
  %cmp = icmp ult i64 %add, %b
  %conv1 = zext i1 %cmp to i64
  %add2 = add i64 %c, %conv1
  %arrayidx3 = getelementptr inbounds nuw i8, ptr %r, i64 8
  store i64 %add2, ptr %arrayidx3, align 8
  ret void
}
define dso_local void @sub2(ptr nofree noundef writeonly captures(none) initializes((0, 16)) %r, i64 noundef %a, i64 noundef %b, i64 noundef %c, i64 noundef %d) {
entry:
  %sub = sub i64 %a, %b
  store i64 %sub, ptr %r, align 8
  %sub1 = sub i64 %c, %d
  %cmp = icmp ult i64 %a, %b
  %conv2.neg = sext i1 %cmp to i64
  %sub3 = add i64 %sub1, %conv2.neg
  %arrayidx4 = getelementptr inbounds nuw i8, ptr %r, i64 8
  store i64 %sub3, ptr %arrayidx4, align 8
  ret void
}
define dso_local void @addk(ptr nofree noundef writeonly captures(none) initializes((0, 16)) %r, i64 noundef %a, i64 noundef %c) {
entry:
  %add = add i64 %a, 7
  store i64 %add, ptr %r, align 8
  %cmp = icmp ugt i64 %a, -8
  %conv1 = zext i1 %cmp to i64
  %add2 = add i64 %c, %conv1
  %arrayidx3 = getelementptr inbounds nuw i8, ptr %r, i64 8
  store i64 %add2, ptr %arrayidx3, align 8
  ret void
}
define dso_local void @three(ptr nofree noundef writeonly captures(none) initializes((0, 32)) %r, ptr nofree noundef readonly captures(none) %a, ptr nofree noundef readonly captures(none) %b) {
entry:
  %0 = load i64, ptr %a, align 8
  %1 = load i64, ptr %b, align 8
  %add.narrowed = add i64 %1, %0
  %add.narrowed.overflow = icmp ult i64 %add.narrowed, %0
  store i64 %add.narrowed, ptr %r, align 8
  %arrayidx5 = getelementptr inbounds nuw i8, ptr %a, i64 8
  %2 = load i64, ptr %arrayidx5, align 8
  %conv6 = zext i64 %2 to i128
  %arrayidx7 = getelementptr inbounds nuw i8, ptr %b, i64 8
  %3 = load i64, ptr %arrayidx7, align 8
  %conv8 = zext i64 %3 to i128
  %conv11 = zext i1 %add.narrowed.overflow to i128
  %add9 = add nuw nsw i128 %conv11, %conv6
  %add12 = add nuw nsw i128 %add9, %conv8
  %conv13 = trunc i128 %add12 to i64
  %arrayidx14 = getelementptr inbounds nuw i8, ptr %r, i64 8
  store i64 %conv13, ptr %arrayidx14, align 8
  %arrayidx15 = getelementptr inbounds nuw i8, ptr %a, i64 16
  %4 = load i64, ptr %arrayidx15, align 8
  %conv16 = zext i64 %4 to i128
  %arrayidx17 = getelementptr inbounds nuw i8, ptr %b, i64 16
  %5 = load i64, ptr %arrayidx17, align 8
  %conv18 = zext i64 %5 to i128
  %add19 = add nuw nsw i128 %conv18, %conv16
  %shr20 = lshr i128 %add12, 64
  %add23 = add nuw nsw i128 %add19, %shr20
  %conv24 = trunc i128 %add23 to i64
  %arrayidx25 = getelementptr inbounds nuw i8, ptr %r, i64 16
  store i64 %conv24, ptr %arrayidx25, align 8
  %shr26 = lshr i128 %add23, 64
  %conv27 = trunc nuw nsw i128 %shr26 to i64
  %arrayidx28 = getelementptr inbounds nuw i8, ptr %r, i64 24
  store i64 %conv27, ptr %arrayidx28, align 8
  ret void
}
define dso_local void @muladd(ptr nofree noundef writeonly captures(none) initializes((0, 16)) %r, i64 noundef %a, i64 noundef %b, i64 noundef %c, i64 noundef %d) {
entry:
  %conv = zext i64 %a to i128
  %conv1 = zext i64 %b to i128
  %mul = mul nuw i128 %conv1, %conv
  %conv2 = zext i64 %c to i128
  %add = add nuw i128 %mul, %conv2
  %conv3 = zext i64 %d to i128
  %add4 = add nuw i128 %add, %conv3
  %conv5 = trunc i128 %add4 to i64
  store i64 %conv5, ptr %r, align 8
  %shr = lshr i128 %add4, 64
  %conv6 = trunc nuw i128 %shr to i64
  %arrayidx7 = getelementptr inbounds nuw i8, ptr %r, i64 8
  store i64 %conv6, ptr %arrayidx7, align 8
  ret void
}
define dso_local void @loop(ptr nofree noundef writeonly captures(none) %r, ptr nofree noundef readonly captures(none) %a, ptr nofree noundef readonly captures(none) %b, i64 noundef %n) {
entry:
  %cmp17 = icmp sgt i64 %n, 0
  br i1 %cmp17, label %for.body, label %for.cond.cleanup
for.cond.cleanup:                                 ; preds = %for.body, %entry
  %c.0.lcssa = phi i64 [ 0, %entry ], [ %conv7, %for.body ]
  %arrayidx8 = getelementptr inbounds [8 x i8], ptr %r, i64 %n
  store i64 %c.0.lcssa, ptr %arrayidx8, align 8
  ret void
for.body:                                         ; preds = %entry, %for.body
  %c.019 = phi i64 [ %conv7, %for.body ], [ 0, %entry ]
  %i.018 = phi i64 [ %inc, %for.body ], [ 0, %entry ]
  %arrayidx = getelementptr inbounds nuw [8 x i8], ptr %a, i64 %i.018
  %0 = load i64, ptr %arrayidx, align 8
  %conv = zext i64 %0 to i128
  %arrayidx1 = getelementptr inbounds nuw [8 x i8], ptr %b, i64 %i.018
  %1 = load i64, ptr %arrayidx1, align 8
  %conv2 = zext i64 %1 to i128
  %conv3 = zext nneg i64 %c.019 to i128
  %add = add nuw nsw i128 %conv, %conv3
  %add4 = add nuw nsw i128 %add, %conv2
  %conv5 = trunc i128 %add4 to i64
  %arrayidx6 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %i.018
  store i64 %conv5, ptr %arrayidx6, align 8
  %shr = lshr i128 %add4, 64
  %conv7 = trunc nuw nsw i128 %shr to i64
  %inc = add nuw nsw i64 %i.018, 1
  %exitcond.not = icmp eq i64 %inc, %n
  br i1 %exitcond.not, label %for.cond.cleanup, label %for.body
}
define dso_local void @loops(ptr nofree noundef writeonly captures(none) %r, ptr nofree noundef readonly captures(none) %a, ptr nofree noundef readonly captures(none) %b, i64 noundef %n) {
entry:
  %cmp21 = icmp sgt i64 %n, 0
  br i1 %cmp21, label %for.body, label %for.cond.cleanup
for.cond.cleanup:                                 ; preds = %for.body, %entry
  %c.0.lcssa = phi i64 [ 0, %entry ], [ %conv6, %for.body ]
  %arrayidx8 = getelementptr inbounds [8 x i8], ptr %r, i64 %n
  store i64 %c.0.lcssa, ptr %arrayidx8, align 8
  ret void
for.body:                                         ; preds = %entry, %for.body
  %c.023 = phi i64 [ %conv6, %for.body ], [ 0, %entry ]
  %i.022 = phi i64 [ %inc, %for.body ], [ 0, %entry ]
  %arrayidx = getelementptr inbounds nuw [8 x i8], ptr %a, i64 %i.022
  %0 = load i64, ptr %arrayidx, align 8
  %arrayidx1 = getelementptr inbounds nuw [8 x i8], ptr %b, i64 %i.022
  %1 = load i64, ptr %arrayidx1, align 8
  %sub = sub i64 %0, %1
  %sub2 = sub i64 %sub, %c.023
  %cmp3 = icmp ult i64 %0, %1
  %cmp4 = icmp ult i64 %sub, %c.023
  %or20 = or i1 %cmp3, %cmp4
  %conv6 = zext i1 %or20 to i64
  %arrayidx7 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %i.022
  store i64 %sub2, ptr %arrayidx7, align 8
  %inc = add nuw nsw i64 %i.022, 1
  %exitcond.not = icmp eq i64 %inc, %n
  br i1 %exitcond.not, label %for.cond.cleanup, label %for.body
}
define dso_local i64 @mulloop(ptr nofree noundef captures(none) %r, ptr nofree noundef readonly captures(none) %a, i64 noundef %b, i64 noundef %n) {
entry:
  %cmp16 = icmp sgt i64 %n, 0
  br i1 %cmp16, label %for.body.lr.ph, label %for.cond.cleanup
for.body.lr.ph:                                   ; preds = %entry
  %conv1 = zext i64 %b to i128
  br label %for.body
for.cond.cleanup:                                 ; preds = %for.body, %entry
  %c.0.lcssa = phi i64 [ 0, %entry ], [ %conv8, %for.body ]
  ret i64 %c.0.lcssa
for.body:                                         ; preds = %for.body.lr.ph, %for.body
  %c.018 = phi i64 [ 0, %for.body.lr.ph ], [ %conv8, %for.body ]
  %i.017 = phi i64 [ 0, %for.body.lr.ph ], [ %inc, %for.body ]
  %arrayidx = getelementptr inbounds nuw [8 x i8], ptr %a, i64 %i.017
  %0 = load i64, ptr %arrayidx, align 8
  %conv = zext i64 %0 to i128
  %mul = mul nuw i128 %conv, %conv1
  %arrayidx2 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %i.017
  %1 = load i64, ptr %arrayidx2, align 8
  %conv3 = zext i64 %1 to i128
  %conv4 = zext i64 %c.018 to i128
  %add = add nuw nsw i128 %conv3, %conv4
  %add5 = add nuw i128 %add, %mul
  %conv6 = trunc i128 %add5 to i64
  store i64 %conv6, ptr %arrayidx2, align 8
  %shr = lshr i128 %add5, 64
  %conv8 = trunc nuw i128 %shr to i64
  %inc = add nuw nsw i64 %i.017, 1
  %exitcond.not = icmp eq i64 %inc, %n
  br i1 %exitcond.not, label %for.cond.cleanup, label %for.body
}
define dso_local noundef i32 @cnt(i32 noundef %x, i32 noundef %a, i32 noundef %b) {
entry:
  %cmp = icmp ult i32 %a, %b
  %conv = zext i1 %cmp to i32
  %add = add i32 %x, %conv
  ret i32 %add
}
define dso_local noundef i32 @cnt2(i32 noundef %x, i32 noundef %a, i32 noundef %b) {
entry:
  %cmp = icmp uge i32 %a, %b
  %conv.neg = sext i1 %cmp to i32
  %sub = add i32 %x, %conv.neg
  ret i32 %sub
}
define dso_local i64 @mix(i64 noundef %a, i64 noundef %b) {
entry:
  %conv = zext i64 %a to i128
  %conv1 = zext i64 %b to i128
  %mul = mul nuw i128 %conv1, %conv
  %shr = lshr i128 %mul, 64
  %conv2 = trunc nuw i128 %shr to i64
  %conv3 = trunc i128 %mul to i64
  %cmp = icmp ne i64 %conv3, 0
  %conv5 = zext i1 %cmp to i64
  %add = add nuw i64 %conv5, %conv2
  ret i64 %add
}
define dso_local void @rcarry(ptr nofree noundef writeonly captures(none) initializes((0, 32)) %r, i64 noundef %a, i64 noundef %b, i64 noundef %c, i64 noundef %d, i64 noundef %e, i64 noundef %f) {
entry:
  %0 = tail call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %a, i64 %b)
  %1 = extractvalue { i64, i1 } %0, 1
  %2 = extractvalue { i64, i1 } %0, 0
  store i64 %2, ptr %r, align 8
  %3 = tail call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %c, i64 %d)
  %4 = extractvalue { i64, i1 } %3, 1
  %5 = extractvalue { i64, i1 } %3, 0
  %conv2 = zext i1 %1 to i64
  %6 = tail call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %5, i64 %conv2)
  %7 = extractvalue { i64, i1 } %6, 1
  %8 = extractvalue { i64, i1 } %6, 0
  %arrayidx4 = getelementptr inbounds nuw i8, ptr %r, i64 8
  store i64 %8, ptr %arrayidx4, align 8
  %or18 = or i1 %4, %7
  %conv5 = zext i1 %or18 to i64
  %9 = tail call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %e, i64 %f)
  %10 = extractvalue { i64, i1 } %9, 1
  %11 = extractvalue { i64, i1 } %9, 0
  %12 = tail call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %11, i64 %conv5)
  %13 = extractvalue { i64, i1 } %12, 1
  %14 = extractvalue { i64, i1 } %12, 0
  %arrayidx8 = getelementptr inbounds nuw i8, ptr %r, i64 16
  store i64 %14, ptr %arrayidx8, align 8
  %or919 = or i1 %10, %13
  %conv10 = zext i1 %or919 to i64
  %arrayidx11 = getelementptr inbounds nuw i8, ptr %r, i64 24
  store i64 %conv10, ptr %arrayidx11, align 8
  ret void
}
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64)
define dso_local range(i32 0, 2) i32 @addc32(ptr nofree noundef writeonly captures(none) %r, ptr nofree noundef readonly captures(none) %a, ptr nofree noundef readonly captures(none) %b, i32 noundef %n) {
entry:
  %cmp24 = icmp sgt i32 %n, 0
  br i1 %cmp24, label %for.body.preheader, label %for.cond.cleanup
for.body.preheader:                               ; preds = %entry
  %wide.trip.count = zext nneg i32 %n to i64
  br label %for.body
for.cond.cleanup:                                 ; preds = %for.body, %entry
  %c.0.lcssa = phi i32 [ 0, %entry ], [ %or, %for.body ]
  ret i32 %c.0.lcssa
for.body:                                         ; preds = %for.body.preheader, %for.body
  %indvars.iv = phi i64 [ 0, %for.body.preheader ], [ %indvars.iv.next, %for.body ]
  %c.026 = phi i32 [ 0, %for.body.preheader ], [ %or, %for.body ]
  %arrayidx = getelementptr inbounds nuw [4 x i8], ptr %a, i64 %indvars.iv
  %0 = load i32, ptr %arrayidx, align 4
  %add = add i32 %0, %c.026
  %cmp1 = icmp ult i32 %add, %c.026
  %arrayidx3 = getelementptr inbounds nuw [4 x i8], ptr %b, i64 %indvars.iv
  %1 = load i32, ptr %arrayidx3, align 4
  %add4 = add i32 %add, %1
  %cmp7 = icmp ult i32 %add4, %1
  %or23 = or i1 %cmp1, %cmp7
  %or = zext i1 %or23 to i32
  %arrayidx10 = getelementptr inbounds nuw [4 x i8], ptr %r, i64 %indvars.iv
  store i32 %add4, ptr %arrayidx10, align 4
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, %wide.trip.count
  br i1 %exitcond.not, label %for.cond.cleanup, label %for.body
}
define dso_local void @sub3(ptr nofree noundef writeonly captures(none) %r, ptr nofree noundef readonly captures(none) %a, ptr nofree noundef readonly captures(none) %b) {
entry:
  br label %for.body
for.cond.cleanup:                                 ; preds = %for.body
  ret void
for.body:                                         ; preds = %entry, %for.body
  %indvars.iv = phi i64 [ 0, %entry ], [ %indvars.iv.next, %for.body ]
  %c.020 = phi i64 [ 0, %entry ], [ %conv7, %for.body ]
  %arrayidx = getelementptr inbounds nuw [8 x i8], ptr %a, i64 %indvars.iv
  %0 = load i64, ptr %arrayidx, align 8
  %arrayidx2 = getelementptr inbounds nuw [8 x i8], ptr %b, i64 %indvars.iv
  %1 = load i64, ptr %arrayidx2, align 8
  %sub = sub i64 %0, %1
  %sub3 = sub i64 %sub, %c.020
  %cmp4 = icmp ult i64 %0, %1
  %cmp5 = icmp ult i64 %sub, %c.020
  %or18 = or i1 %cmp4, %cmp5
  %conv7 = zext i1 %or18 to i64
  %arrayidx9 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv
  store i64 %sub3, ptr %arrayidx9, align 8
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, 4
  br i1 %exitcond.not, label %for.cond.cleanup, label %for.body
}
define dso_local range(i32 0, 2) i32 @lt256(ptr nofree noundef readonly captures(none) %a, ptr nofree noundef readonly captures(none) %b) {
entry:
  br label %for.body
for.cond.cleanup:                                 ; preds = %for.body
  %conv7 = zext i1 %or14 to i32
  ret i32 %conv7
for.body:                                         ; preds = %entry, %for.body
  %indvars.iv = phi i64 [ 0, %entry ], [ %indvars.iv.next, %for.body ]
  %c.016 = phi i64 [ 0, %entry ], [ %conv6, %for.body ]
  %arrayidx = getelementptr inbounds nuw [8 x i8], ptr %a, i64 %indvars.iv
  %0 = load i64, ptr %arrayidx, align 8
  %arrayidx2 = getelementptr inbounds nuw [8 x i8], ptr %b, i64 %indvars.iv
  %1 = load i64, ptr %arrayidx2, align 8
  %sub = sub i64 %0, %1
  %cmp3 = icmp ult i64 %0, %1
  %cmp4 = icmp ult i64 %sub, %c.016
  %or14 = or i1 %cmp3, %cmp4
  %conv6 = zext i1 %or14 to i64
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, 4
  br i1 %exitcond.not, label %for.cond.cleanup, label %for.body
}
define dso_local void @add256(ptr nofree noundef writeonly captures(none) %r, ptr nofree noundef readonly captures(none) %a, ptr nofree noundef readonly captures(none) %b) {
entry:
  br label %for.body
for.cond.cleanup:                                 ; preds = %for.body
  ret void
for.body:                                         ; preds = %entry, %for.body
  %indvars.iv = phi i64 [ 0, %entry ], [ %indvars.iv.next, %for.body ]
  %c.016 = phi i64 [ 0, %entry ], [ %conv9, %for.body ]
  %arrayidx = getelementptr inbounds nuw [8 x i8], ptr %a, i64 %indvars.iv
  %0 = load i64, ptr %arrayidx, align 8
  %conv = zext i64 %0 to i128
  %arrayidx2 = getelementptr inbounds nuw [8 x i8], ptr %b, i64 %indvars.iv
  %1 = load i64, ptr %arrayidx2, align 8
  %conv3 = zext i64 %1 to i128
  %conv4 = zext nneg i64 %c.016 to i128
  %add = add nuw nsw i128 %conv, %conv4
  %add5 = add nuw nsw i128 %add, %conv3
  %conv6 = trunc i128 %add5 to i64
  %arrayidx8 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv
  store i64 %conv6, ptr %arrayidx8, align 8
  %shr = lshr i128 %add5, 64
  %conv9 = trunc nuw nsw i128 %shr to i64
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, 4
  br i1 %exitcond.not, label %for.cond.cleanup, label %for.body
}
define dso_local range(i32 0, 2) i32 @ltu(i128 noundef %a, i128 noundef %b) {
entry:
  %cmp = icmp ult i128 %a, %b
  %conv = zext i1 %cmp to i32
  ret i32 %conv
}
define dso_local noundef i64 @maxu(i128 noundef %a, i128 noundef %b, i64 noundef %x, i64 noundef %y) {
entry:
  %cmp = icmp ult i128 %a, %b
  %cond = select i1 %cmp, i64 %x, i64 %y
  ret i64 %cond
}
define dso_local range(i32 0, 2) i32 @ges(i128 noundef %a, i128 noundef %b) {
entry:
  %cmp = icmp sge i128 %a, %b
  %conv = zext i1 %cmp to i32
  ret i32 %conv
}
define dso_local noundef i128 @clampadd(i128 noundef %a, i128 noundef %b) {
entry:
  %cond = tail call i128 @llvm.uadd.sat.i128(i128 %a, i128 %b)
  ret i128 %cond
}
define dso_local noundef i32 @main() {
entry:
  %a = alloca [8 x i64], align 16
  %b = alloca [8 x i64], align 16
  %r = alloca [16 x i64], align 16
  %ra = alloca [8 x i32], align 16
  %arrayidx31 = getelementptr inbounds nuw i8, ptr %a, i64 8
  %arrayidx64 = getelementptr inbounds nuw i8, ptr %a, i64 16
  %arrayidx65 = getelementptr inbounds nuw i8, ptr %a, i64 24
  %arrayidx81 = getelementptr inbounds nuw i8, ptr %b, i64 8
  %arrayidx100 = getelementptr inbounds nuw i8, ptr %b, i64 24
  %arrayidx42 = getelementptr inbounds nuw i8, ptr %b, i64 8
  %arrayidx274 = getelementptr inbounds nuw i8, ptr %b, i64 16
  %arrayidx368 = getelementptr inbounds nuw i8, ptr %a, i64 32
  %arrayidx369 = getelementptr inbounds nuw i8, ptr %a, i64 40
  br label %for.body
for.cond.cleanup:                                 ; preds = %if.end
  %call403 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %add395)
  ret i32 0
for.body:                                         ; preds = %entry, %if.end
  %z.0556 = phi i64 [ 1, %entry ], [ %add, %if.end ]
  %i.0555 = phi i32 [ 0, %entry ], [ %inc401, %if.end ]
  %H.0554 = phi i64 [ 0, %entry ], [ %add395, %if.end ]
  %0 = and i32 %i.0555, 7
  call void @llvm.lifetime.start.p0(ptr nonnull %a)
  call void @llvm.lifetime.start.p0(ptr nonnull %b)
  call void @llvm.lifetime.start.p0(ptr nonnull %r)
  call void @llvm.lifetime.start.p0(ptr nonnull %ra)
  br label %for.body4
for.cond.cleanup3:                                ; preds = %cond.end16
  %1 = load i64, ptr %a, align 16
  %conv = zext i64 %1 to i128
  %shl = shl nuw i128 %conv, 64
  %2 = load i64, ptr %arrayidx31, align 8
  %conv32 = zext i64 %2 to i128
  %or = or disjoint i128 %shl, %conv32
  %and = and i64 %add, 64
  %tobool33.not = icmp eq i64 %and, 0
  br i1 %tobool33.not, label %cond.false38, label %cond.true34
for.body4:                                        ; preds = %for.body, %cond.end16
  %indvars.iv = phi i64 [ 0, %for.body ], [ %indvars.iv.next, %cond.end16 ]
  %z.1526 = phi i64 [ %z.0556, %for.body ], [ %add, %cond.end16 ]
  %mul = mul i64 %z.1526, 6364136223846793005
  %add = add i64 %mul, 1442695040888963407
  %cmp5 = icmp ult i64 %add, -8070450532247928832
  br i1 %cmp5, label %cond.true, label %cond.false
cond.true:                                        ; preds = %for.body4
  %shr6 = lshr i64 %add, 40
  %rem = urem i64 %shr6, 9
  %arrayidx = getelementptr inbounds nuw [8 x i8], ptr @V, i64 %rem
  %3 = load i64, ptr %arrayidx, align 8
  br label %cond.end
cond.false:                                       ; preds = %for.body4
  %shr7 = lshr i64 %add, 29
  %xor = xor i64 %shr7, %add
  br label %cond.end
cond.end:                                         ; preds = %cond.false, %cond.true
  %cond = phi i64 [ %3, %cond.true ], [ %xor, %cond.false ]
  %arrayidx8 = getelementptr inbounds nuw [8 x i8], ptr %a, i64 %indvars.iv
  store i64 %cond, ptr %arrayidx8, align 8
  %shr9 = lshr i64 %add, 13
  %rem10 = urem i64 %shr9, 3
  %tobool.not = icmp eq i64 %rem10, 0
  br i1 %tobool.not, label %cond.end16, label %cond.true11
cond.true11:                                      ; preds = %cond.end
  %shr12 = lshr i64 %add, 20
  %rem13 = urem i64 %shr12, 9
  %arrayidx14 = getelementptr inbounds nuw [8 x i8], ptr @V, i64 %rem13
  %4 = load i64, ptr %arrayidx14, align 8
  br label %cond.end16
cond.end16:                                       ; preds = %cond.end, %cond.true11
  %cond17 = phi i64 [ %4, %cond.true11 ], [ %add, %cond.end ]
  %arrayidx19 = getelementptr inbounds nuw [8 x i8], ptr %b, i64 %indvars.iv
  store i64 %cond17, ptr %arrayidx19, align 8
  %xor24 = xor i64 %cond17, %cond
  %arrayidx26 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv
  store i64 %xor24, ptr %arrayidx26, align 8
  %arrayidx29 = getelementptr inbounds nuw i8, ptr %arrayidx26, i64 64
  store i64 0, ptr %arrayidx29, align 8
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, 8
  br i1 %exitcond.not, label %for.cond.cleanup3, label %for.body4
cond.true34:                                      ; preds = %for.cond.cleanup3
  %shr35 = lshr i64 %add, 62
  %conv36 = zext nneg i64 %shr35 to i128
  %add37 = add nsw i128 %conv36, -1
  %sub = add i128 %add37, %or
  br label %cond.end45
cond.false38:                                     ; preds = %for.cond.cleanup3
  %5 = load i64, ptr %b, align 16
  %conv40 = zext i64 %5 to i128
  %shl41 = shl nuw i128 %conv40, 64
  %6 = load i64, ptr %arrayidx42, align 8
  %conv43 = zext i64 %6 to i128
  %or44 = or disjoint i128 %shl41, %conv43
  br label %cond.end45
cond.end45:                                       ; preds = %cond.false38, %cond.true34
  %cond46 = phi i128 [ %sub, %cond.true34 ], [ %or44, %cond.false38 ]
  %call = tail call i128 @add128(i128 noundef %or, i128 noundef %cond46)
  %mul47 = mul i64 %H.0554, 31
  %conv48 = trunc i128 %call to i64
  %add49 = add i64 %mul47, %conv48
  %mul50 = mul i64 %add49, 31
  %shr51 = lshr i128 %call, 64
  %conv52 = trunc nuw i128 %shr51 to i64
  %add53 = add i64 %mul50, %conv52
  %call54 = tail call i128 @sub128(i128 noundef %or, i128 noundef %cond46)
  %mul55 = mul i64 %add53, 31
  %conv56 = trunc i128 %call54 to i64
  %add57 = add i64 %mul55, %conv56
  %mul58 = mul i64 %add57, 31
  %shr59 = lshr i128 %call54, 64
  %conv60 = trunc nuw i128 %shr59 to i64
  %add61 = add i64 %mul58, %conv60
  %7 = load i64, ptr %arrayidx64, align 16
  %8 = load i64, ptr %arrayidx65, align 8
  call void @two(ptr noundef nonnull %r, i64 noundef %1, i64 noundef %2, i64 noundef %7, i64 noundef %8)
  br label %for.body71
for.cond.cleanup70:                               ; preds = %for.body71
  %9 = load i64, ptr %arrayidx81, align 8
  call void @one(ptr noundef nonnull %r, i64 noundef %1, i64 noundef %9, i64 noundef %7)
  br label %for.body88
for.body71:                                       ; preds = %cond.end45, %for.body71
  %indvars.iv558 = phi i64 [ 0, %cond.end45 ], [ %indvars.iv.next559, %for.body71 ]
  %H.1527 = phi i64 [ %add61, %cond.end45 ], [ %add75, %for.body71 ]
  %mul72 = mul i64 %H.1527, 31
  %arrayidx74 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv558
  %10 = load i64, ptr %arrayidx74, align 8
  %add75 = add i64 %10, %mul72
  %indvars.iv.next559 = add nuw nsw i64 %indvars.iv558, 1
  %exitcond561.not = icmp eq i64 %indvars.iv.next559, 16
  br i1 %exitcond561.not, label %for.cond.cleanup70, label %for.body71
for.cond.cleanup87:                               ; preds = %for.body88
  %11 = load i64, ptr %arrayidx100, align 8
  call void @sub2(ptr noundef nonnull %r, i64 noundef %1, i64 noundef %9, i64 noundef %7, i64 noundef %11)
  br label %for.body106
for.body88:                                       ; preds = %for.cond.cleanup70, %for.body88
  %indvars.iv562 = phi i64 [ 0, %for.cond.cleanup70 ], [ %indvars.iv.next563, %for.body88 ]
  %H.2529 = phi i64 [ %add75, %for.cond.cleanup70 ], [ %add92, %for.body88 ]
  %mul89 = mul i64 %H.2529, 31
  %arrayidx91 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv562
  %12 = load i64, ptr %arrayidx91, align 8
  %add92 = add i64 %12, %mul89
  %indvars.iv.next563 = add nuw nsw i64 %indvars.iv562, 1
  %exitcond565.not = icmp eq i64 %indvars.iv.next563, 16
  br i1 %exitcond565.not, label %for.cond.cleanup87, label %for.body88
for.cond.cleanup105:                              ; preds = %for.body106
  %13 = load i64, ptr %b, align 16
  call void @addk(ptr noundef nonnull %r, i64 noundef %13, i64 noundef %2)
  br label %for.body122
for.body106:                                      ; preds = %for.cond.cleanup87, %for.body106
  %indvars.iv566 = phi i64 [ 0, %for.cond.cleanup87 ], [ %indvars.iv.next567, %for.body106 ]
  %H.3531 = phi i64 [ %add92, %for.cond.cleanup87 ], [ %add110, %for.body106 ]
  %mul107 = mul i64 %H.3531, 31
  %arrayidx109 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv566
  %14 = load i64, ptr %arrayidx109, align 8
  %add110 = add i64 %14, %mul107
  %indvars.iv.next567 = add nuw nsw i64 %indvars.iv566, 1
  %exitcond569.not = icmp eq i64 %indvars.iv.next567, 16
  br i1 %exitcond569.not, label %for.cond.cleanup105, label %for.body106
for.cond.cleanup121:                              ; preds = %for.body122
  call void @three(ptr noundef nonnull %r, ptr noundef nonnull %a, ptr noundef nonnull %b)
  br label %for.body138
for.body122:                                      ; preds = %for.cond.cleanup105, %for.body122
  %indvars.iv570 = phi i64 [ 0, %for.cond.cleanup105 ], [ %indvars.iv.next571, %for.body122 ]
  %H.4533 = phi i64 [ %add110, %for.cond.cleanup105 ], [ %add126, %for.body122 ]
  %mul123 = mul i64 %H.4533, 31
  %arrayidx125 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv570
  %15 = load i64, ptr %arrayidx125, align 8
  %add126 = add i64 %15, %mul123
  %indvars.iv.next571 = add nuw nsw i64 %indvars.iv570, 1
  %exitcond573.not = icmp eq i64 %indvars.iv.next571, 16
  br i1 %exitcond573.not, label %for.cond.cleanup121, label %for.body122
for.cond.cleanup137:                              ; preds = %for.body138
  call void @muladd(ptr noundef nonnull %r, i64 noundef %1, i64 noundef %9, i64 noundef %7, i64 noundef %11)
  br label %for.body156
for.body138:                                      ; preds = %for.cond.cleanup121, %for.body138
  %indvars.iv574 = phi i64 [ 0, %for.cond.cleanup121 ], [ %indvars.iv.next575, %for.body138 ]
  %H.5535 = phi i64 [ %add126, %for.cond.cleanup121 ], [ %add142, %for.body138 ]
  %mul139 = mul i64 %H.5535, 31
  %arrayidx141 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv574
  %16 = load i64, ptr %arrayidx141, align 8
  %add142 = add i64 %16, %mul139
  %indvars.iv.next575 = add nuw nsw i64 %indvars.iv574, 1
  %exitcond577.not = icmp eq i64 %indvars.iv.next575, 16
  br i1 %exitcond577.not, label %for.cond.cleanup137, label %for.body138
for.cond.cleanup155:                              ; preds = %for.body156
  %and167 = and i32 %i.0555, 7
  %conv168 = zext nneg i32 %and167 to i64
  call void @loop(ptr noundef nonnull %r, ptr noundef nonnull %a, ptr noundef nonnull %b, i64 noundef %conv168)
  br label %for.body174
for.body156:                                      ; preds = %for.cond.cleanup137, %for.body156
  %indvars.iv578 = phi i64 [ 0, %for.cond.cleanup137 ], [ %indvars.iv.next579, %for.body156 ]
  %H.6537 = phi i64 [ %add142, %for.cond.cleanup137 ], [ %add160, %for.body156 ]
  %mul157 = mul i64 %H.6537, 31
  %arrayidx159 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv578
  %17 = load i64, ptr %arrayidx159, align 8
  %add160 = add i64 %17, %mul157
  %indvars.iv.next579 = add nuw nsw i64 %indvars.iv578, 1
  %exitcond581.not = icmp eq i64 %indvars.iv.next579, 16
  br i1 %exitcond581.not, label %for.cond.cleanup155, label %for.body156
for.cond.cleanup173:                              ; preds = %for.body174
  call void @loops(ptr noundef nonnull %r, ptr noundef nonnull %a, ptr noundef nonnull %b, i64 noundef %conv168)
  br label %for.body192
for.body174:                                      ; preds = %for.cond.cleanup155, %for.body174
  %indvars.iv582 = phi i64 [ 0, %for.cond.cleanup155 ], [ %indvars.iv.next583, %for.body174 ]
  %H.7539 = phi i64 [ %add160, %for.cond.cleanup155 ], [ %add178, %for.body174 ]
  %mul175 = mul i64 %H.7539, 31
  %arrayidx177 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv582
  %18 = load i64, ptr %arrayidx177, align 8
  %add178 = add i64 %18, %mul175
  %indvars.iv.next583 = add nuw nsw i64 %indvars.iv582, 1
  %exitcond585.not = icmp eq i64 %indvars.iv.next583, 16
  br i1 %exitcond585.not, label %for.cond.cleanup173, label %for.body174
for.cond.cleanup191:                              ; preds = %for.body192
  %call205 = call i64 @mulloop(ptr noundef nonnull %r, ptr noundef nonnull %a, i64 noundef %11, i64 noundef %conv168)
  %mul207 = mul i64 %add196, 31
  %add209 = add i64 %call205, %mul207
  %mul210 = mul i64 %add209, 31
  br label %for.body219
for.body192:                                      ; preds = %for.cond.cleanup173, %for.body192
  %indvars.iv586 = phi i64 [ 0, %for.cond.cleanup173 ], [ %indvars.iv.next587, %for.body192 ]
  %H.8541 = phi i64 [ %add178, %for.cond.cleanup173 ], [ %add196, %for.body192 ]
  %mul193 = mul i64 %H.8541, 31
  %arrayidx195 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv586
  %19 = load i64, ptr %arrayidx195, align 8
  %add196 = add i64 %19, %mul193
  %indvars.iv.next587 = add nuw nsw i64 %indvars.iv586, 1
  %exitcond589.not = icmp eq i64 %indvars.iv.next587, 16
  br i1 %exitcond589.not, label %for.cond.cleanup191, label %for.body192
for.cond.cleanup218:                              ; preds = %for.body219
  %conv228 = trunc i64 %1 to i32
  %conv230 = trunc i64 %2 to i32
  %conv232 = trunc i64 %9 to i32
  %call233 = tail call i32 @cnt(i32 noundef %conv228, i32 noundef %conv230, i32 noundef %conv232)
  %mul235 = mul i64 %add223, 31
  %conv236 = zext i32 %call233 to i64
  %add237 = add i64 %mul235, %conv236
  %call248 = tail call i32 @cnt2(i32 noundef %conv228, i32 noundef %conv230, i32 noundef %conv232)
  %mul250 = mul i64 %add237, 961
  %conv251 = zext i32 %call248 to i64
  %add252 = add i64 %mul250, %conv251
  %call259 = tail call i64 @mix(i64 noundef %1, i64 noundef %13)
  %mul261 = mul i64 %add252, 961
  %add263 = add i64 %mul261, %call259
  %mul264 = mul i64 %add263, 31
  %20 = load i64, ptr %arrayidx274, align 16
  call void @rcarry(ptr noundef nonnull %r, i64 noundef %1, i64 noundef %13, i64 noundef %2, i64 noundef %9, i64 noundef %7, i64 noundef %20)
  br label %for.body280
for.body219:                                      ; preds = %for.cond.cleanup191, %for.body219
  %indvars.iv590 = phi i64 [ 0, %for.cond.cleanup191 ], [ %indvars.iv.next591, %for.body219 ]
  %H.9543 = phi i64 [ %mul210, %for.cond.cleanup191 ], [ %add223, %for.body219 ]
  %mul220 = mul i64 %H.9543, 31
  %arrayidx222 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv590
  %21 = load i64, ptr %arrayidx222, align 8
  %add223 = add i64 %21, %mul220
  %indvars.iv.next591 = add nuw nsw i64 %indvars.iv590, 1
  %exitcond593.not = icmp eq i64 %indvars.iv.next591, 16
  br i1 %exitcond593.not, label %for.cond.cleanup218, label %for.body219
for.cond.cleanup279:                              ; preds = %for.body280
  %call292 = call i32 @addc32(ptr noundef nonnull %ra, ptr noundef nonnull %a, ptr noundef nonnull %b, i32 noundef %and167)
  %mul294 = mul i64 %add284, 31
  %conv295 = zext nneg i32 %call292 to i64
  %add296 = add i64 %mul294, %conv295
  %mul297 = mul i64 %add296, 31
  %cmp304547.not = icmp eq i32 %and167, 0
  br i1 %cmp304547.not, label %for.cond.cleanup306, label %for.body307.preheader
for.body307.preheader:                            ; preds = %for.cond.cleanup279
  %wide.trip.count = zext nneg i32 %0 to i64
  br label %for.body307
for.body280:                                      ; preds = %for.cond.cleanup218, %for.body280
  %indvars.iv594 = phi i64 [ 0, %for.cond.cleanup218 ], [ %indvars.iv.next595, %for.body280 ]
  %H.10545 = phi i64 [ %mul264, %for.cond.cleanup218 ], [ %add284, %for.body280 ]
  %mul281 = mul i64 %H.10545, 31
  %arrayidx283 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv594
  %22 = load i64, ptr %arrayidx283, align 8
  %add284 = add i64 %22, %mul281
  %indvars.iv.next595 = add nuw nsw i64 %indvars.iv594, 1
  %exitcond597.not = icmp eq i64 %indvars.iv.next595, 16
  br i1 %exitcond597.not, label %for.cond.cleanup279, label %for.body280
for.cond.cleanup306:                              ; preds = %for.body307, %for.cond.cleanup279
  %H.11.lcssa = phi i64 [ %mul297, %for.cond.cleanup279 ], [ %add312, %for.body307 ]
  call void @sub3(ptr noundef nonnull %r, ptr noundef nonnull %a, ptr noundef nonnull %b)
  br label %for.body324
for.body307:                                      ; preds = %for.body307.preheader, %for.body307
  %indvars.iv598 = phi i64 [ 0, %for.body307.preheader ], [ %indvars.iv.next599, %for.body307 ]
  %H.11548 = phi i64 [ %mul297, %for.body307.preheader ], [ %add312, %for.body307 ]
  %mul308 = mul i64 %H.11548, 31
  %arrayidx310 = getelementptr inbounds nuw [4 x i8], ptr %ra, i64 %indvars.iv598
  %23 = load i32, ptr %arrayidx310, align 4
  %conv311 = zext i32 %23 to i64
  %add312 = add i64 %mul308, %conv311
  %indvars.iv.next599 = add nuw nsw i64 %indvars.iv598, 1
  %exitcond603.not = icmp eq i64 %indvars.iv.next599, %wide.trip.count
  br i1 %exitcond603.not, label %for.cond.cleanup306, label %for.body307
for.cond.cleanup323:                              ; preds = %for.body324
  %call334 = call i32 @lt256(ptr noundef nonnull %a, ptr noundef nonnull %b)
  %mul336 = mul i64 %add328, 31
  %conv337 = zext nneg i32 %call334 to i64
  %add338 = add i64 %mul336, %conv337
  %mul339 = mul i64 %add338, 31
  call void @add256(ptr noundef nonnull %r, ptr noundef nonnull %a, ptr noundef nonnull %b)
  br label %for.body351
for.body324:                                      ; preds = %for.cond.cleanup306, %for.body324
  %indvars.iv604 = phi i64 [ 0, %for.cond.cleanup306 ], [ %indvars.iv.next605, %for.body324 ]
  %H.12550 = phi i64 [ %H.11.lcssa, %for.cond.cleanup306 ], [ %add328, %for.body324 ]
  %mul325 = mul i64 %H.12550, 31
  %arrayidx327 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv604
  %24 = load i64, ptr %arrayidx327, align 8
  %add328 = add i64 %24, %mul325
  %indvars.iv.next605 = add nuw nsw i64 %indvars.iv604, 1
  %exitcond607.not = icmp eq i64 %indvars.iv.next605, 16
  br i1 %exitcond607.not, label %for.cond.cleanup323, label %for.body324
for.cond.cleanup350:                              ; preds = %for.body351
  %call359 = tail call i32 @ltu(i128 noundef %or, i128 noundef %cond46)
  %mul361 = mul i64 %add355, 31
  %conv362 = zext nneg i32 %call359 to i64
  %add363 = add i64 %mul361, %conv362
  %25 = load i64, ptr %arrayidx368, align 16
  %26 = load i64, ptr %arrayidx369, align 8
  %call370 = tail call i64 @maxu(i128 noundef %or, i128 noundef %cond46, i64 noundef %25, i64 noundef %26)
  %mul372 = mul i64 %add363, 961
  %add374 = add i64 %mul372, %call370
  %call379 = tail call i32 @ges(i128 noundef %or, i128 noundef %cond46)
  %mul381 = mul i64 %add374, 961
  %conv382 = zext nneg i32 %call379 to i64
  %add383 = add i64 %mul381, %conv382
  %call388 = tail call i128 @clampadd(i128 noundef %or, i128 noundef %cond46)
  %mul389 = mul i64 %add383, 961
  %conv390 = trunc i128 %call388 to i64
  %add391 = add i64 %mul389, %conv390
  %mul392 = mul i64 %add391, 31
  %shr393 = lshr i128 %call388, 64
  %conv394 = trunc nuw i128 %shr393 to i64
  %add395 = add i64 %mul392, %conv394
  %rem396 = urem i32 %i.0555, 400
  %cmp397 = icmp eq i32 %rem396, 0
  br i1 %cmp397, label %if.then, label %if.end
for.body351:                                      ; preds = %for.cond.cleanup323, %for.body351
  %indvars.iv608 = phi i64 [ 0, %for.cond.cleanup323 ], [ %indvars.iv.next609, %for.body351 ]
  %H.13552 = phi i64 [ %mul339, %for.cond.cleanup323 ], [ %add355, %for.body351 ]
  %mul352 = mul i64 %H.13552, 31
  %arrayidx354 = getelementptr inbounds nuw [8 x i8], ptr %r, i64 %indvars.iv608
  %27 = load i64, ptr %arrayidx354, align 8
  %add355 = add i64 %27, %mul352
  %indvars.iv.next609 = add nuw nsw i64 %indvars.iv608, 1
  %exitcond611.not = icmp eq i64 %indvars.iv.next609, 16
  br i1 %exitcond611.not, label %for.cond.cleanup350, label %for.body351
if.then:                                          ; preds = %for.cond.cleanup350
  %call399 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %add395)
  br label %if.end
if.end:                                           ; preds = %if.then, %for.cond.cleanup350
  call void @llvm.lifetime.end.p0(ptr nonnull %ra)
  call void @llvm.lifetime.end.p0(ptr nonnull %r)
  call void @llvm.lifetime.end.p0(ptr nonnull %b)
  call void @llvm.lifetime.end.p0(ptr nonnull %a)
  %inc401 = add nuw nsw i32 %i.0555, 1
  %exitcond613.not = icmp eq i32 %inc401, 4000
  br i1 %exitcond613.not, label %for.cond.cleanup, label %for.body
}
declare noundef i32 @printf(ptr noundef readonly captures(none), ...)
declare i128 @llvm.uadd.sat.i128(i128, i128)
