; The outer loop goes through a constant table of functions: unrolled, each copy calls what it knows, in line. Prints
; 12739 6660 500.
target triple = "x86_64-pc-linux-gnu"
@table = internal unnamed_addr constant [3 x ptr] [ptr @half, ptr @bits, ptr @odd], align 16
@.str = private unnamed_addr constant [13 x i8] c"%ld %ld %ld\0A\00", align 1
define void @run(ptr nofree writeonly captures(none) %0, i32 %1) {
  %3 = icmp sgt i32 %1, 0
  br label %5
4:                                                
  ret void
5:                                                
  %6 = phi i64 [ 0, %2 ], [ %14, %11 ]
  br i1 %3, label %7, label %11
7:                                                
  %8 = add nuw nsw i64 %6, 5
  %9 = getelementptr inbounds nuw [8 x i8], ptr @table, i64 %6
  %10 = load ptr, ptr %9, align 8
  br label %16
11:                                               
  %12 = phi i64 [ 0, %5 ], [ %22, %16 ]
  %13 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %6
  store i64 %12, ptr %13, align 8
  %14 = add nuw nsw i64 %6, 1
  %15 = icmp eq i64 %14, 3
  br i1 %15, label %4, label %5
16:                                               
  %17 = phi i32 [ 0, %7 ], [ %23, %16 ]
  %18 = phi i64 [ %8, %7 ], [ %24, %16 ]
  %19 = phi i64 [ 0, %7 ], [ %22, %16 ]
  %20 = call i32 %10(i64 %18)
  %21 = sext i32 %20 to i64
  %22 = add nsw i64 %19, %21
  %23 = add nuw nsw i32 %17, 1
  %24 = add nuw nsw i64 %18, 13
  %25 = icmp eq i32 %23, %1
  br i1 %25, label %11, label %16
}
define i32 @main() {
  %1 = alloca [3 x i64], align 16
  call void @run(ptr nonnull %1, i32 1000)
  %2 = load i64, ptr %1, align 16
  %3 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %4 = load i64, ptr %3, align 8
  %5 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %6 = load i64, ptr %5, align 16
  %7 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %2, i64 %4, i64 %6)
  ret i32 0
}
declare i32 @printf(ptr readonly captures(none), ...)
define internal i32 @half(i64 %0) {
  %2 = icmp sgt i64 %0, 0
  br i1 %2, label %3, label %9
3:                                                
  %4 = phi i32 [ %7, %3 ], [ 0, %1 ]
  %5 = phi i64 [ %6, %3 ], [ %0, %1 ]
  %6 = lshr i64 %5, 1
  %7 = add nuw nsw i32 %4, 1
  %8 = icmp eq i64 %6, 0
  br i1 %8, label %9, label %3
9:                                                
  %10 = phi i32 [ 0, %1 ], [ %7, %3 ]
  ret i32 %10
}
define internal i32 @bits(i64 %0) {
  %2 = icmp eq i64 %0, 0
  br i1 %2, label %10, label %3
3:                                                
  %4 = phi i32 [ %8, %3 ], [ 0, %1 ]
  %5 = phi i64 [ %7, %3 ], [ %0, %1 ]
  %6 = add nsw i64 %5, -1
  %7 = and i64 %6, %5
  %8 = add nuw nsw i32 %4, 1
  %9 = icmp eq i64 %7, 0
  br i1 %9, label %10, label %3
10:                                               
  %11 = phi i32 [ 0, %1 ], [ %8, %3 ]
  ret i32 %11
}
define internal range(i32 0, 2) i32 @odd(i64 %0) {
  %2 = trunc i64 %0 to i32
  %3 = and i32 %2, 1
  ret i32 %3
}
