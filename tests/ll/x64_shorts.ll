; Products of shorts and bytes in 32 bits, clamps that end in a narrower type, every other lane: on vectors of 16-bit lanes (legal: `shorts.rs`; x64: `shuffle::words`, `narrow_two`).
; Bounds, extreme values and odd lengths. Prints a checksum. (Made from C by clang -O1.)
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
%union.anon = type { [256 x i32] }
@main.a = internal global [256 x i16] zeroinitializer, align 16
@main.b = internal global [256 x i16] zeroinitializer, align 16
@main.c = internal global [256 x i32] zeroinitializer, align 16
@main.r = internal global %union.anon zeroinitializer, align 4
@V = internal unnamed_addr constant [16 x i32] [i32 0, i32 1, i32 -1, i32 127, i32 -128, i32 255, i32 256, i32 32767, i32 -32768, i32 32768, i32 -32769, i32 65535, i32 65536, i32 2147483647, i32 -2147483648, i32 1000], align 16
@.str = private unnamed_addr constant [4 x i8] c"%x\0A\00", align 1
define dso_local i32 @dot(ptr nofree noundef readonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %9
7:                                                ; preds = %9, %3
  %8 = phi i32 [ 0, %3 ], [ %19, %9 ]
  ret i32 %8
9:                                                ; preds = %5, %9
  %10 = phi i64 [ 0, %5 ], [ %20, %9 ]
  %11 = phi i32 [ 0, %5 ], [ %19, %9 ]
  %12 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %10
  %13 = load i16, ptr %12, align 2
  %14 = sext i16 %13 to i32
  %15 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %10
  %16 = load i16, ptr %15, align 2
  %17 = sext i16 %16 to i32
  %18 = mul nsw i32 %17, %14
  %19 = add i32 %18, %11
  %20 = add nuw nsw i64 %10, 1
  %21 = icmp eq i64 %20, %6
  br i1 %21, label %7, label %9
}
define dso_local void @mul32(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, ptr nofree noundef readonly captures(none) %2, i32 noundef %3) {
  %5 = icmp sgt i32 %3, 0
  br i1 %5, label %6, label %8
6:                                                ; preds = %4
  %7 = zext nneg i32 %3 to i64
  br label %9
8:                                                ; preds = %9, %4
  ret void
9:                                                ; preds = %6, %9
  %10 = phi i64 [ 0, %6 ], [ %19, %9 ]
  %11 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %10
  %12 = load i16, ptr %11, align 2
  %13 = sext i16 %12 to i32
  %14 = getelementptr inbounds nuw [2 x i8], ptr %2, i64 %10
  %15 = load i16, ptr %14, align 2
  %16 = sext i16 %15 to i32
  %17 = mul nsw i32 %16, %13
  %18 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %10
  store i32 %17, ptr %18, align 4
  %19 = add nuw nsw i64 %10, 1
  %20 = icmp eq i64 %19, %7
  br i1 %20, label %8, label %9
}
define dso_local void @umul32(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, ptr nofree noundef readonly captures(none) %2, i32 noundef %3) {
  %5 = icmp sgt i32 %3, 0
  br i1 %5, label %6, label %8
6:                                                ; preds = %4
  %7 = zext nneg i32 %3 to i64
  br label %9
8:                                                ; preds = %9, %4
  ret void
9:                                                ; preds = %6, %9
  %10 = phi i64 [ 0, %6 ], [ %19, %9 ]
  %11 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %10
  %12 = load i16, ptr %11, align 2
  %13 = zext i16 %12 to i32
  %14 = getelementptr inbounds nuw [2 x i8], ptr %2, i64 %10
  %15 = load i16, ptr %14, align 2
  %16 = zext i16 %15 to i32
  %17 = mul nuw i32 %16, %13
  %18 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %10
  store i32 %17, ptr %18, align 4
  %19 = add nuw nsw i64 %10, 1
  %20 = icmp eq i64 %19, %7
  br i1 %20, label %8, label %9
}
define dso_local void @mulk(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %8
7:                                                ; preds = %8, %3
  ret void
8:                                                ; preds = %5, %8
  %9 = phi i64 [ 0, %5 ], [ %15, %8 ]
  %10 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %9
  %11 = load i16, ptr %10, align 2
  %12 = sext i16 %11 to i32
  %13 = mul nsw i32 %12, 1234
  %14 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %9
  store i32 %13, ptr %14, align 4
  %15 = add nuw nsw i64 %9, 1
  %16 = icmp eq i64 %15, %6
  br i1 %16, label %7, label %8
}
define dso_local void @two(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, ptr nofree noundef readonly captures(none) %2, i32 noundef %3) {
  %5 = icmp sgt i32 %3, 0
  br i1 %5, label %6, label %8
6:                                                ; preds = %4
  %7 = zext nneg i32 %3 to i64
  br label %9
8:                                                ; preds = %9, %4
  ret void
9:                                                ; preds = %6, %9
  %10 = phi i64 [ 0, %6 ], [ %33, %9 ]
  %11 = shl i64 %10, 33
  %12 = ashr exact i64 %11, 32
  %13 = getelementptr inbounds [2 x i8], ptr %1, i64 %12
  %14 = load i16, ptr %13, align 2
  %15 = sext i16 %14 to i32
  %16 = getelementptr inbounds [2 x i8], ptr %2, i64 %12
  %17 = load i16, ptr %16, align 2
  %18 = sext i16 %17 to i32
  %19 = mul nsw i32 %18, %15
  %20 = trunc i64 %10 to i32
  %21 = shl i32 %20, 1
  %22 = or disjoint i32 %21, 1
  %23 = sext i32 %22 to i64
  %24 = getelementptr inbounds [2 x i8], ptr %1, i64 %23
  %25 = load i16, ptr %24, align 2
  %26 = sext i16 %25 to i32
  %27 = getelementptr inbounds [2 x i8], ptr %2, i64 %23
  %28 = load i16, ptr %27, align 2
  %29 = sext i16 %28 to i32
  %30 = mul nsw i32 %29, %26
  %31 = add i32 %30, %19
  %32 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %10
  store i32 %31, ptr %32, align 4
  %33 = add nuw nsw i64 %10, 1
  %34 = icmp eq i64 %33, %7
  br i1 %34, label %8, label %9
}
define dso_local void @sat(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %8
7:                                                ; preds = %8, %3
  ret void
8:                                                ; preds = %5, %8
  %9 = phi i64 [ 0, %5 ], [ %16, %8 ]
  %10 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %9
  %11 = load i32, ptr %10, align 4
  %12 = tail call i32 @llvm.smax.i32(i32 %11, i32 -32768)
  %13 = tail call i32 @llvm.smin.i32(i32 %12, i32 32767)
  %14 = trunc nsw i32 %13 to i16
  %15 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %9
  store i16 %14, ptr %15, align 2
  %16 = add nuw nsw i64 %9, 1
  %17 = icmp eq i64 %16, %6
  br i1 %17, label %7, label %8
}
define dso_local void @q15(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, ptr nofree noundef readonly captures(none) %2, i32 noundef %3) {
  %5 = icmp sgt i32 %3, 0
  br i1 %5, label %6, label %8
6:                                                ; preds = %4
  %7 = zext nneg i32 %3 to i64
  br label %9
8:                                                ; preds = %9, %4
  ret void
9:                                                ; preds = %6, %9
  %10 = phi i64 [ 0, %6 ], [ %22, %9 ]
  %11 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %10
  %12 = load i16, ptr %11, align 2
  %13 = sext i16 %12 to i32
  %14 = getelementptr inbounds nuw [2 x i8], ptr %2, i64 %10
  %15 = load i16, ptr %14, align 2
  %16 = sext i16 %15 to i32
  %17 = mul nsw i32 %16, %13
  %18 = add nsw i32 %17, 16384
  %19 = lshr i32 %18, 15
  %20 = trunc i32 %19 to i16
  %21 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %10
  store i16 %20, ptr %21, align 2
  %22 = add nuw nsw i64 %10, 1
  %23 = icmp eq i64 %22, %7
  br i1 %23, label %8, label %9
}
define dso_local void @trunc16(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %8
7:                                                ; preds = %8, %3
  ret void
8:                                                ; preds = %5, %8
  %9 = phi i64 [ 0, %5 ], [ %14, %8 ]
  %10 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %9
  %11 = load i32, ptr %10, align 4
  %12 = trunc i32 %11 to i16
  %13 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %9
  store i16 %12, ptr %13, align 2
  %14 = add nuw nsw i64 %9, 1
  %15 = icmp eq i64 %14, %6
  br i1 %15, label %7, label %8
}
define dso_local void @sum4(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, ptr nofree noundef readonly captures(none) %2, ptr nofree noundef readonly captures(none) %3, ptr nofree noundef readonly captures(none) %4, i32 noundef %5) {
  %7 = icmp sgt i32 %5, 0
  br i1 %7, label %8, label %10
8:                                                ; preds = %6
  %9 = zext nneg i32 %5 to i64
  br label %11
10:                                               ; preds = %11, %6
  ret void
11:                                               ; preds = %8, %11
  %12 = phi i64 [ 0, %8 ], [ %31, %11 ]
  %13 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %12
  %14 = load i16, ptr %13, align 2
  %15 = sext i16 %14 to i32
  %16 = getelementptr inbounds nuw [2 x i8], ptr %2, i64 %12
  %17 = load i16, ptr %16, align 2
  %18 = sext i16 %17 to i32
  %19 = mul nsw i32 %18, %15
  %20 = getelementptr inbounds nuw [2 x i8], ptr %3, i64 %12
  %21 = load i16, ptr %20, align 2
  %22 = sext i16 %21 to i32
  %23 = getelementptr inbounds nuw [2 x i8], ptr %4, i64 %12
  %24 = load i16, ptr %23, align 2
  %25 = sext i16 %24 to i32
  %26 = mul nsw i32 %25, %22
  %27 = add nsw i32 %19, 64
  %28 = add i32 %27, %26
  %29 = ashr i32 %28, 7
  %30 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %12
  store i32 %29, ptr %30, align 4
  %31 = add nuw nsw i64 %12, 1
  %32 = icmp eq i64 %31, %9
  br i1 %32, label %10, label %11
}
define dso_local i64 @dotl(ptr nofree noundef readonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %9
7:                                                ; preds = %9, %3
  %8 = phi i64 [ 0, %3 ], [ %19, %9 ]
  ret i64 %8
9:                                                ; preds = %5, %9
  %10 = phi i64 [ 0, %5 ], [ %20, %9 ]
  %11 = phi i64 [ 0, %5 ], [ %19, %9 ]
  %12 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %10
  %13 = load i16, ptr %12, align 2
  %14 = sext i16 %13 to i64
  %15 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %10
  %16 = load i16, ptr %15, align 2
  %17 = sext i16 %16 to i64
  %18 = mul nsw i64 %17, %14
  %19 = add i64 %18, %11
  %20 = add nuw nsw i64 %10, 1
  %21 = icmp eq i64 %20, %6
  br i1 %21, label %7, label %9
}
define dso_local void @bytes(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, ptr nofree noundef readonly captures(none) %2, i32 noundef %3) {
  %5 = icmp sgt i32 %3, 0
  br i1 %5, label %6, label %8
6:                                                ; preds = %4
  %7 = zext nneg i32 %3 to i64
  br label %9
8:                                                ; preds = %9, %4
  ret void
9:                                                ; preds = %6, %9
  %10 = phi i64 [ 0, %6 ], [ %19, %9 ]
  %11 = getelementptr inbounds nuw i8, ptr %1, i64 %10
  %12 = load i8, ptr %11, align 1
  %13 = zext i8 %12 to i16
  %14 = getelementptr inbounds nuw i8, ptr %2, i64 %10
  %15 = load i8, ptr %14, align 1
  %16 = zext i8 %15 to i16
  %17 = mul nuw i16 %16, %13
  %18 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %10
  store i16 %17, ptr %18, align 2
  %19 = add nuw nsw i64 %10, 1
  %20 = icmp eq i64 %19, %7
  br i1 %20, label %8, label %9
}
define dso_local i32 @sad(ptr nofree noundef readonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %9
7:                                                ; preds = %9, %3
  %8 = phi i32 [ 0, %3 ], [ %20, %9 ]
  ret i32 %8
9:                                                ; preds = %5, %9
  %10 = phi i64 [ 0, %5 ], [ %21, %9 ]
  %11 = phi i32 [ 0, %5 ], [ %20, %9 ]
  %12 = getelementptr inbounds nuw i8, ptr %0, i64 %10
  %13 = load i8, ptr %12, align 1
  %14 = zext i8 %13 to i32
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 %10
  %16 = load i8, ptr %15, align 1
  %17 = zext i8 %16 to i32
  %18 = sub nsw i32 %14, %17
  %19 = mul nsw i32 %18, %18
  %20 = add i32 %19, %11
  %21 = add nuw nsw i64 %10, 1
  %22 = icmp eq i64 %21, %6
  br i1 %22, label %7, label %9
}
define dso_local void @clamp8(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %8
7:                                                ; preds = %8, %3
  ret void
8:                                                ; preds = %5, %8
  %9 = phi i64 [ 0, %5 ], [ %17, %8 ]
  %10 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %9
  %11 = load i32, ptr %10, align 4
  %12 = ashr i32 %11, 3
  %13 = tail call i32 @llvm.smax.i32(i32 %12, i32 0)
  %14 = tail call i32 @llvm.smin.i32(i32 %13, i32 255)
  %15 = trunc nuw i32 %14 to i8
  %16 = getelementptr inbounds nuw i8, ptr %0, i64 %9
  store i8 %15, ptr %16, align 1
  %17 = add nuw nsw i64 %9, 1
  %18 = icmp eq i64 %17, %6
  br i1 %18, label %7, label %8
}
define dso_local void @clamp8s(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %8
7:                                                ; preds = %8, %3
  ret void
8:                                                ; preds = %5, %8
  %9 = phi i64 [ 0, %5 ], [ %16, %8 ]
  %10 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %9
  %11 = load i16, ptr %10, align 2
  %12 = tail call i16 @llvm.smax.i16(i16 %11, i16 -128)
  %13 = tail call i16 @llvm.smin.i16(i16 %12, i16 127)
  %14 = trunc nsw i16 %13 to i8
  %15 = getelementptr inbounds nuw i8, ptr %0, i64 %9
  store i8 %14, ptr %15, align 1
  %16 = add nuw nsw i64 %9, 1
  %17 = icmp eq i64 %16, %6
  br i1 %17, label %7, label %8
}
define dso_local void @clampin(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %8
7:                                                ; preds = %8, %3
  ret void
8:                                                ; preds = %5, %8
  %9 = phi i64 [ 0, %5 ], [ %16, %8 ]
  %10 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %9
  %11 = load i32, ptr %10, align 4
  %12 = tail call i32 @llvm.smax.i32(i32 %11, i32 -16)
  %13 = tail call i32 @llvm.smin.i32(i32 %12, i32 235)
  %14 = trunc nsw i32 %13 to i16
  %15 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %9
  store i16 %14, ptr %15, align 2
  %16 = add nuw nsw i64 %9, 1
  %17 = icmp eq i64 %16, %6
  br i1 %17, label %7, label %8
}
define dso_local void @bytes2(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %8
7:                                                ; preds = %8, %3
  ret void
8:                                                ; preds = %5, %8
  %9 = phi i64 [ 0, %5 ], [ %17, %8 ]
  %10 = trunc i64 %9 to i32
  %11 = shl i32 %10, 1
  %12 = sext i32 %11 to i64
  %13 = getelementptr i8, ptr %1, i64 %12
  %14 = getelementptr i8, ptr %13, i64 1
  %15 = load i8, ptr %14, align 1
  %16 = getelementptr inbounds nuw i8, ptr %0, i64 %9
  store i8 %15, ptr %16, align 1
  %17 = add nuw nsw i64 %9, 1
  %18 = icmp eq i64 %17, %6
  br i1 %18, label %7, label %8
}
define dso_local void @words2(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %8
7:                                                ; preds = %8, %3
  ret void
8:                                                ; preds = %5, %8
  %9 = phi i64 [ 0, %5 ], [ %16, %8 ]
  %10 = trunc i64 %9 to i32
  %11 = shl i32 %10, 1
  %12 = sext i32 %11 to i64
  %13 = getelementptr inbounds [2 x i8], ptr %1, i64 %12
  %14 = load i16, ptr %13, align 2
  %15 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %9
  store i16 %14, ptr %15, align 2
  %16 = add nuw nsw i64 %9, 1
  %17 = icmp eq i64 %16, %6
  br i1 %17, label %7, label %8
}
define dso_local void @swap2(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i32 noundef %2) {
  %4 = icmp sgt i32 %2, 0
  br i1 %4, label %5, label %7
5:                                                ; preds = %3
  %6 = zext nneg i32 %2 to i64
  br label %8
7:                                                ; preds = %8, %3
  ret void
8:                                                ; preds = %5, %8
  %9 = phi i64 [ 0, %5 ], [ %22, %8 ]
  %10 = shl i64 %9, 33
  %11 = ashr exact i64 %10, 32
  %12 = or disjoint i64 %11, 1
  %13 = getelementptr inbounds [2 x i8], ptr %1, i64 %12
  %14 = load i16, ptr %13, align 2
  %15 = trunc i64 %9 to i32
  %16 = shl i32 %15, 1
  %17 = sext i32 %16 to i64
  %18 = getelementptr inbounds [2 x i8], ptr %0, i64 %17
  store i16 %14, ptr %18, align 2
  %19 = getelementptr inbounds [2 x i8], ptr %1, i64 %17
  %20 = load i16, ptr %19, align 2
  %21 = getelementptr inbounds [2 x i8], ptr %0, i64 %12
  store i16 %20, ptr %21, align 2
  %22 = add nuw nsw i64 %9, 1
  %23 = icmp eq i64 %22, %6
  br i1 %23, label %7, label %8
}
define dso_local noundef i32 @main() {
  br label %1
1:                                                ; preds = %0, %226
  %2 = phi i64 [ 5, %0 ], [ %17, %226 ]
  %3 = phi i32 [ 0, %0 ], [ %221, %226 ]
  %4 = phi i32 [ 0, %0 ], [ %227, %226 ]
  br label %13
5:                                                ; preds = %226
  %6 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %221)
  ret i32 0
7:                                                ; preds = %55
  %8 = and i32 %4, 63
  %9 = add nuw nsw i32 %8, 1
  %10 = mul i32 %3, 31
  %11 = tail call i32 @dot(ptr noundef nonnull getelementptr inbounds nuw (i8, ptr @main.a, i64 2), ptr noundef nonnull @main.b, i32 noundef %9)
  %12 = add i32 %11, %10
  tail call void @mul32(ptr noundef nonnull @main.r, ptr noundef nonnull @main.a, ptr noundef nonnull getelementptr inbounds nuw (i8, ptr @main.b, i64 2), i32 noundef %9)
  br label %61
13:                                               ; preds = %1, %55
  %14 = phi i64 [ 0, %1 ], [ %58, %55 ]
  %15 = phi i64 [ %2, %1 ], [ %17, %55 ]
  %16 = mul i64 %15, 6364136223846793005
  %17 = add i64 %16, 1442695040888963407
  %18 = icmp ult i64 %17, 6917529027641081856
  br i1 %18, label %19, label %25
19:                                               ; preds = %13
  %20 = lshr i64 %17, 40
  %21 = and i64 %20, 15
  %22 = getelementptr inbounds nuw [4 x i8], ptr @V, i64 %21
  %23 = load i32, ptr %22, align 4
  %24 = zext i32 %23 to i64
  br label %27
25:                                               ; preds = %13
  %26 = lshr i64 %17, 33
  br label %27
27:                                               ; preds = %25, %19
  %28 = phi i64 [ %24, %19 ], [ %26, %25 ]
  %29 = trunc i64 %28 to i16
  %30 = getelementptr inbounds nuw [2 x i8], ptr @main.a, i64 %14
  store i16 %29, ptr %30, align 2
  %31 = and i64 %17, 6291456
  %32 = icmp eq i64 %31, 0
  br i1 %32, label %36, label %33
33:                                               ; preds = %27
  %34 = lshr i64 %17, 45
  %35 = trunc i64 %34 to i16
  br label %42
36:                                               ; preds = %27
  %37 = lshr i64 %17, 50
  %38 = and i64 %37, 15
  %39 = getelementptr inbounds nuw [4 x i8], ptr @V, i64 %38
  %40 = load i32, ptr %39, align 4
  %41 = trunc i32 %40 to i16
  br label %42
42:                                               ; preds = %36, %33
  %43 = phi i16 [ %35, %33 ], [ %41, %36 ]
  %44 = getelementptr inbounds nuw [2 x i8], ptr @main.b, i64 %14
  store i16 %43, ptr %44, align 2
  %45 = and i64 %17, 8192
  %46 = icmp eq i64 %45, 0
  br i1 %46, label %52, label %47
47:                                               ; preds = %42
  %48 = lshr i64 %17, 17
  %49 = and i64 %48, 15
  %50 = getelementptr inbounds nuw [4 x i8], ptr @V, i64 %49
  %51 = load i32, ptr %50, align 4
  br label %55
52:                                               ; preds = %42
  %53 = lshr i64 %17, 29
  %54 = trunc i64 %53 to i32
  br label %55
55:                                               ; preds = %52, %47
  %56 = phi i32 [ %51, %47 ], [ %54, %52 ]
  %57 = getelementptr inbounds nuw [4 x i8], ptr @main.c, i64 %14
  store i32 %56, ptr %57, align 4
  %58 = add nuw nsw i64 %14, 1
  %59 = icmp eq i64 %58, 256
  br i1 %59, label %7, label %13
60:                                               ; preds = %61
  tail call void @umul32(ptr noundef nonnull @main.r, ptr noundef nonnull @main.a, ptr noundef nonnull @main.b, i32 noundef %9)
  br label %71
61:                                               ; preds = %7, %61
  %62 = phi i64 [ 0, %7 ], [ %68, %61 ]
  %63 = phi i32 [ %12, %7 ], [ %67, %61 ]
  %64 = mul i32 %63, 31
  %65 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %62
  %66 = load i32, ptr %65, align 4
  %67 = add i32 %66, %64
  %68 = add nuw nsw i64 %62, 1
  %69 = icmp eq i64 %68, 256
  br i1 %69, label %60, label %61
70:                                               ; preds = %71
  tail call void @mulk(ptr noundef nonnull @main.r, ptr noundef nonnull @main.a, i32 noundef %9)
  br label %81
71:                                               ; preds = %60, %71
  %72 = phi i64 [ 0, %60 ], [ %78, %71 ]
  %73 = phi i32 [ %67, %60 ], [ %77, %71 ]
  %74 = mul i32 %73, 31
  %75 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %72
  %76 = load i32, ptr %75, align 4
  %77 = add i32 %76, %74
  %78 = add nuw nsw i64 %72, 1
  %79 = icmp eq i64 %78, 256
  br i1 %79, label %70, label %71
80:                                               ; preds = %81
  tail call void @two(ptr noundef nonnull @main.r, ptr noundef nonnull @main.a, ptr noundef nonnull @main.b, i32 noundef %9)
  br label %91
81:                                               ; preds = %70, %81
  %82 = phi i64 [ 0, %70 ], [ %88, %81 ]
  %83 = phi i32 [ %77, %70 ], [ %87, %81 ]
  %84 = mul i32 %83, 31
  %85 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %82
  %86 = load i32, ptr %85, align 4
  %87 = add i32 %86, %84
  %88 = add nuw nsw i64 %82, 1
  %89 = icmp eq i64 %88, 256
  br i1 %89, label %80, label %81
90:                                               ; preds = %91
  tail call void @sat(ptr noundef nonnull @main.r, ptr noundef nonnull @main.c, i32 noundef %9)
  br label %101
91:                                               ; preds = %80, %91
  %92 = phi i64 [ 0, %80 ], [ %98, %91 ]
  %93 = phi i32 [ %87, %80 ], [ %97, %91 ]
  %94 = mul i32 %93, 31
  %95 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %92
  %96 = load i32, ptr %95, align 4
  %97 = add i32 %96, %94
  %98 = add nuw nsw i64 %92, 1
  %99 = icmp eq i64 %98, 256
  br i1 %99, label %90, label %91
100:                                              ; preds = %101
  tail call void @q15(ptr noundef nonnull @main.r, ptr noundef nonnull @main.a, ptr noundef nonnull @main.b, i32 noundef %9)
  br label %111
101:                                              ; preds = %90, %101
  %102 = phi i64 [ 0, %90 ], [ %108, %101 ]
  %103 = phi i32 [ %97, %90 ], [ %107, %101 ]
  %104 = mul i32 %103, 31
  %105 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %102
  %106 = load i32, ptr %105, align 4
  %107 = add i32 %106, %104
  %108 = add nuw nsw i64 %102, 1
  %109 = icmp eq i64 %108, 256
  br i1 %109, label %100, label %101
110:                                              ; preds = %111
  tail call void @trunc16(ptr noundef nonnull @main.r, ptr noundef nonnull getelementptr inbounds nuw (i8, ptr @main.c, i64 4), i32 noundef %9)
  br label %121
111:                                              ; preds = %100, %111
  %112 = phi i64 [ 0, %100 ], [ %118, %111 ]
  %113 = phi i32 [ %107, %100 ], [ %117, %111 ]
  %114 = mul i32 %113, 31
  %115 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %112
  %116 = load i32, ptr %115, align 4
  %117 = add i32 %116, %114
  %118 = add nuw nsw i64 %112, 1
  %119 = icmp eq i64 %118, 256
  br i1 %119, label %110, label %111
120:                                              ; preds = %121
  tail call void @sum4(ptr noundef nonnull @main.r, ptr noundef nonnull @main.a, ptr noundef nonnull @main.b, ptr noundef nonnull getelementptr inbounds nuw (i8, ptr @main.a, i64 14), ptr noundef nonnull getelementptr inbounds nuw (i8, ptr @main.b, i64 18), i32 noundef %9)
  br label %139
121:                                              ; preds = %110, %121
  %122 = phi i64 [ 0, %110 ], [ %128, %121 ]
  %123 = phi i32 [ %117, %110 ], [ %127, %121 ]
  %124 = mul i32 %123, 31
  %125 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %122
  %126 = load i32, ptr %125, align 4
  %127 = add i32 %126, %124
  %128 = add nuw nsw i64 %122, 1
  %129 = icmp eq i64 %128, 256
  br i1 %129, label %120, label %121
130:                                              ; preds = %139
  %131 = urem i32 %4, 3
  %132 = shl nuw nsw i32 %131, 1
  %133 = zext nneg i32 %132 to i64
  %134 = getelementptr inbounds nuw i8, ptr @main.a, i64 %133
  %135 = mul i32 %145, 31
  %136 = tail call i64 @dotl(ptr noundef nonnull @main.a, ptr noundef nonnull @main.b, i32 noundef %9)
  %137 = trunc i64 %136 to i32
  %138 = add i32 %135, %137
  tail call void @bytes(ptr noundef nonnull @main.r, ptr noundef nonnull %134, ptr noundef nonnull @main.b, i32 noundef %9)
  br label %152
139:                                              ; preds = %120, %139
  %140 = phi i64 [ 0, %120 ], [ %146, %139 ]
  %141 = phi i32 [ %127, %120 ], [ %145, %139 ]
  %142 = mul i32 %141, 31
  %143 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %140
  %144 = load i32, ptr %143, align 4
  %145 = add i32 %144, %142
  %146 = add nuw nsw i64 %140, 1
  %147 = icmp eq i64 %146, 256
  br i1 %147, label %130, label %139
148:                                              ; preds = %152
  %149 = mul i32 %158, 31
  %150 = tail call i32 @sad(ptr noundef nonnull %134, ptr noundef nonnull @main.b, i32 noundef %9)
  %151 = add i32 %150, %149
  tail call void @clamp8(ptr noundef nonnull @main.r, ptr noundef nonnull @main.c, i32 noundef %9)
  br label %162
152:                                              ; preds = %130, %152
  %153 = phi i64 [ 0, %130 ], [ %159, %152 ]
  %154 = phi i32 [ %138, %130 ], [ %158, %152 ]
  %155 = mul i32 %154, 31
  %156 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %153
  %157 = load i32, ptr %156, align 4
  %158 = add i32 %157, %155
  %159 = add nuw nsw i64 %153, 1
  %160 = icmp eq i64 %159, 256
  br i1 %160, label %148, label %152
161:                                              ; preds = %162
  tail call void @clamp8s(ptr noundef nonnull @main.r, ptr noundef nonnull @main.a, i32 noundef %9)
  br label %172
162:                                              ; preds = %148, %162
  %163 = phi i64 [ 0, %148 ], [ %169, %162 ]
  %164 = phi i32 [ %151, %148 ], [ %168, %162 ]
  %165 = mul i32 %164, 31
  %166 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %163
  %167 = load i32, ptr %166, align 4
  %168 = add i32 %167, %165
  %169 = add nuw nsw i64 %163, 1
  %170 = icmp eq i64 %169, 256
  br i1 %170, label %161, label %162
171:                                              ; preds = %172
  tail call void @clampin(ptr noundef nonnull @main.r, ptr noundef nonnull @main.c, i32 noundef %9)
  br label %182
172:                                              ; preds = %161, %172
  %173 = phi i64 [ 0, %161 ], [ %179, %172 ]
  %174 = phi i32 [ %168, %161 ], [ %178, %172 ]
  %175 = mul i32 %174, 31
  %176 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %173
  %177 = load i32, ptr %176, align 4
  %178 = add i32 %177, %175
  %179 = add nuw nsw i64 %173, 1
  %180 = icmp eq i64 %179, 256
  br i1 %180, label %171, label %172
181:                                              ; preds = %182
  tail call void @bytes2(ptr noundef nonnull @main.r, ptr noundef nonnull %134, i32 noundef %9)
  br label %192
182:                                              ; preds = %171, %182
  %183 = phi i64 [ 0, %171 ], [ %189, %182 ]
  %184 = phi i32 [ %178, %171 ], [ %188, %182 ]
  %185 = mul i32 %184, 31
  %186 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %183
  %187 = load i32, ptr %186, align 4
  %188 = add i32 %187, %185
  %189 = add nuw nsw i64 %183, 1
  %190 = icmp eq i64 %189, 256
  br i1 %190, label %181, label %182
191:                                              ; preds = %192
  tail call void @words2(ptr noundef nonnull @main.r, ptr noundef nonnull @main.a, i32 noundef %9)
  br label %203
192:                                              ; preds = %181, %192
  %193 = phi i64 [ 0, %181 ], [ %199, %192 ]
  %194 = phi i32 [ %188, %181 ], [ %198, %192 ]
  %195 = mul i32 %194, 31
  %196 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %193
  %197 = load i32, ptr %196, align 4
  %198 = add i32 %197, %195
  %199 = add nuw nsw i64 %193, 1
  %200 = icmp eq i64 %199, 256
  br i1 %200, label %191, label %192
201:                                              ; preds = %203
  %202 = lshr i32 %9, 1
  tail call void @swap2(ptr noundef nonnull @main.r, ptr noundef nonnull @main.b, i32 noundef %202)
  br label %215
203:                                              ; preds = %191, %203
  %204 = phi i64 [ 0, %191 ], [ %210, %203 ]
  %205 = phi i32 [ %198, %191 ], [ %209, %203 ]
  %206 = mul i32 %205, 31
  %207 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %204
  %208 = load i32, ptr %207, align 4
  %209 = add i32 %208, %206
  %210 = add nuw nsw i64 %204, 1
  %211 = icmp eq i64 %210, 256
  br i1 %211, label %201, label %203
212:                                              ; preds = %215
  %213 = urem i32 %4, 50
  %214 = icmp eq i32 %213, 0
  br i1 %214, label %224, label %226
215:                                              ; preds = %201, %215
  %216 = phi i64 [ 0, %201 ], [ %222, %215 ]
  %217 = phi i32 [ %209, %201 ], [ %221, %215 ]
  %218 = mul i32 %217, 31
  %219 = getelementptr inbounds nuw [4 x i8], ptr @main.r, i64 %216
  %220 = load i32, ptr %219, align 4
  %221 = add i32 %220, %218
  %222 = add nuw nsw i64 %216, 1
  %223 = icmp eq i64 %222, 256
  br i1 %223, label %212, label %215
224:                                              ; preds = %212
  %225 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %221)
  br label %226
226:                                              ; preds = %224, %212
  %227 = add nuw nsw i32 %4, 1
  %228 = icmp eq i32 %227, 400
  br i1 %228, label %5, label %1
}
declare noundef i32 @printf(ptr noundef readonly captures(none), ...)
declare i32 @llvm.smax.i32(i32, i32)
declare i32 @llvm.smin.i32(i32, i32)
declare i16 @llvm.smax.i16(i16, i16)
declare i16 @llvm.smin.i16(i16, i16)
