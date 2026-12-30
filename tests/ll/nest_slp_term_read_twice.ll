; A term of a sum that something else in the sum reads too: a number and its minimum with zero, a product and one of its factors. When that something becomes a vector, the term is still wanted. Prints
; -87932 -1782292771 -3777801180.
target triple = "x86_64-pc-linux-gnu"
@.str = private unnamed_addr constant [11 x i8] c"%d %d %ld\0A\00", align 1
define i32 @low(ptr nofree readonly captures(none) %0) {
  br label %3
2:                                                
  ret i32 %12
3:                                                
  %4 = phi i64 [ 0, %1 ], [ %13, %3 ]
  %5 = phi i32 [ 0, %1 ], [ %12, %3 ]
  %6 = shl nuw nsw i64 %4, 2
  %7 = getelementptr inbounds nuw i8, ptr %0, i64 %6
  %8 = load i16, ptr %7, align 2
  %9 = sext i16 %8 to i32
  %10 = call i32 @llvm.smin.i32(i32 %9, i32 0)
  %11 = add i32 %5, %9
  %12 = add i32 %11, %10
  %13 = add nuw nsw i64 %4, 1
  %14 = icmp eq i64 %13, 8
  br i1 %14, label %2, label %3
}
define i32 @close(ptr noalias nofree readonly captures(none) %0, ptr noalias nofree readonly captures(none) %1) {
  br label %12
3:                                                
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 6
  %5 = load i16, ptr %4, align 2
  %6 = sext i16 %5 to i32
  %7 = add nsw i32 %22, %6
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 12
  %9 = load i16, ptr %8, align 2
  %10 = sext i16 %9 to i32
  %11 = add nsw i32 %7, %10
  ret i32 %11
12:                                               
  %13 = phi i64 [ 0, %2 ], [ %23, %12 ]
  %14 = phi i32 [ 0, %2 ], [ %22, %12 ]
  %15 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %13
  %16 = load i16, ptr %15, align 2
  %17 = sext i16 %16 to i32
  %18 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %13
  %19 = load i16, ptr %18, align 2
  %20 = sext i16 %19 to i32
  %21 = mul nsw i32 %20, %17
  %22 = add nsw i32 %21, %14
  %23 = add nuw nsw i64 %13, 1
  %24 = icmp eq i64 %23, 8
  br i1 %24, label %3, label %12
}
define i64 @far(ptr noalias nofree readonly captures(none) %0, ptr noalias nofree readonly captures(none) %1) {
  br label %4
3:                                                
  ret i64 %18
4:                                                
  %5 = phi i64 [ 0, %2 ], [ %19, %4 ]
  %6 = phi i64 [ 0, %2 ], [ %18, %4 ]
  %7 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %5
  %8 = load i16, ptr %7, align 2
  %9 = sext i16 %8 to i64
  %10 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %5
  %11 = load i16, ptr %10, align 2
  %12 = sext i16 %11 to i64
  %13 = mul nsw i64 %12, %9
  %14 = and i64 %5, 5
  %15 = icmp eq i64 %14, 0
  %16 = select i1 %15, i64 0, i64 %12
  %17 = add i64 %16, %6
  %18 = add i64 %17, %13
  %19 = add nuw nsw i64 %5, 1
  %20 = icmp eq i64 %19, 16
  br i1 %20, label %3, label %4
}
define i32 @main() {
  %1 = alloca [16 x i16], align 16
  %2 = alloca [16 x i16], align 16
  br label %8
3:                                                
  %4 = call i32 @low(ptr nonnull %1)
  %5 = call i32 @close(ptr nonnull %1, ptr nonnull %2)
  %6 = call i64 @far(ptr nonnull %1, ptr nonnull %2)
  %7 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i32 %4, i32 %5, i64 %6)
  ret i32 0
8:                                                
  %9 = phi i64 [ 0, %0 ], [ %17, %8 ]
  %10 = trunc i64 %9 to i16
  %11 = mul nuw i16 %10, 4001
  %12 = add i16 %11, -30000
  %13 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %9
  store i16 %12, ptr %13, align 2
  %14 = mul i16 %10, -2777
  %15 = add i16 %14, 20000
  %16 = getelementptr inbounds nuw [2 x i8], ptr %2, i64 %9
  store i16 %15, ptr %16, align 2
  %17 = add nuw nsw i64 %9, 1
  %18 = icmp eq i64 %17, 16
  br i1 %18, label %3, label %8
}
declare i32 @printf(ptr readonly captures(none), ...)
declare i32 @llvm.smin.i32(i32, i32)
