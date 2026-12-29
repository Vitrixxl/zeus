; nest: the first iterations taken out of a loop that keeps the counters of the two iterations before (@kept), and of one where only the first store
; meets the place that is read (@first): 0, 1, 2, 3, 6 and 64 iterations, with what is left after the loop. Prints
; 904 3783805987, 9 589326253, 100 1547304222, 201 2958373931, 504 305756326, 6362 778210328, one pair on each line.
target triple = "x86_64-pc-linux-gnu"
@b = global [70 x i32] zeroinitializer, align 16
@a = global [70 x i32] zeroinitializer, align 16
@c = global [70 x i32] zeroinitializer, align 16
@main.sizes = internal unnamed_addr constant [6 x i32] [i32 0, i32 1, i32 2, i32 3, i32 6, i32 64], align 16
@.str = private unnamed_addr constant [8 x i8] c"%ld %u\0A\00", align 1
define range(i64 -2147483648, 2147483648) i64 @kept(i32 %0) {
  %2 = icmp sgt i32 %0, 0
  br i1 %2, label %3, label %10
3:                                                
  %4 = zext nneg i32 %0 to i64
  br label %12
5:                                                
  %6 = trunc nuw nsw i64 %13 to i32
  %7 = mul nuw nsw i32 %6, 100
  %8 = add nsw i32 %7, %15
  %9 = sext i32 %8 to i64
  br label %10
10:                                               
  %11 = phi i64 [ 904, %1 ], [ %9, %5 ]
  ret i64 %11
12:                                               
  %13 = phi i64 [ 0, %3 ], [ %28, %12 ]
  %14 = phi i32 [ 4, %3 ], [ %15, %12 ]
  %15 = phi i32 [ 9, %3 ], [ %29, %12 ]
  %16 = getelementptr inbounds nuw [4 x i8], ptr @b, i64 %13
  %17 = load i32, ptr %16, align 4
  %18 = zext nneg i32 %15 to i64
  %19 = getelementptr inbounds nuw [4 x i8], ptr @b, i64 %18
  %20 = load i32, ptr %19, align 4
  %21 = mul nsw i32 %20, 3
  %22 = add nsw i32 %21, %17
  %23 = sext i32 %14 to i64
  %24 = getelementptr inbounds [4 x i8], ptr @b, i64 %23
  %25 = load i32, ptr %24, align 4
  %26 = sub i32 %22, %25
  %27 = getelementptr inbounds nuw [4 x i8], ptr @a, i64 %13
  store i32 %26, ptr %27, align 4
  %28 = add nuw nsw i64 %13, 1
  %29 = trunc nuw nsw i64 %13 to i32
  %30 = icmp eq i64 %28, %4
  br i1 %30, label %5, label %12
}
define void @first(i64 %0) {
  %2 = icmp sgt i64 %0, 0
  br i1 %2, label %4, label %3
3:                                                
  ret void
4:                                                
  %5 = phi i64 [ %9, %4 ], [ 0, %1 ]
  %6 = load i32, ptr @c, align 16
  %7 = add nsw i32 %6, 1
  %8 = getelementptr inbounds nuw [4 x i8], ptr @c, i64 %5
  store i32 %7, ptr %8, align 4
  %9 = add nuw nsw i64 %5, 1
  %10 = icmp eq i64 %9, %0
  br i1 %10, label %3, label %4
}
define i32 @main() {
  br label %1
1:                                                
  %2 = phi i64 [ 0, %0 ], [ %8, %1 ]
  %3 = mul nuw nsw i64 %2, %2
  %4 = getelementptr inbounds nuw [4 x i8], ptr @b, i64 %2
  %5 = trunc nuw i64 %3 to i32
  store i32 %5, ptr %4, align 4
  %6 = getelementptr inbounds nuw [4 x i8], ptr @c, i64 %2
  %7 = trunc nuw nsw i64 %2 to i32
  store i32 %7, ptr %6, align 4
  %8 = add nuw nsw i64 %2, 1
  %9 = icmp eq i64 %8, 70
  br i1 %9, label %11, label %1
10:                                               
  ret i32 0
11:                                               
  %12 = phi i64 [ %19, %17 ], [ 0, %1 ]
  %13 = getelementptr inbounds nuw [4 x i8], ptr @main.sizes, i64 %12
  %14 = load i32, ptr %13, align 4
  %15 = call i64 @kept(i32 %14)
  %16 = sext i32 %14 to i64
  call void @first(i64 %16)
  br label %21
17:                                               
  %18 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %15, i32 %31)
  %19 = add nuw nsw i64 %12, 1
  %20 = icmp eq i64 %19, 6
  br i1 %20, label %10, label %11
21:                                               
  %22 = phi i64 [ 0, %11 ], [ %32, %21 ]
  %23 = phi i32 [ 0, %11 ], [ %31, %21 ]
  %24 = mul i32 %23, 31
  %25 = getelementptr inbounds nuw [4 x i8], ptr @a, i64 %22
  %26 = load i32, ptr %25, align 4
  %27 = mul nsw i32 %26, 7
  %28 = add i32 %27, %24
  %29 = getelementptr inbounds nuw [4 x i8], ptr @c, i64 %22
  %30 = load i32, ptr %29, align 4
  %31 = add i32 %28, %30
  %32 = add nuw nsw i64 %22, 1
  %33 = icmp eq i64 %32, 70
  br i1 %33, label %17, label %21
}
declare i32 @printf(ptr readonly captures(none), ...)
