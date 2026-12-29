; nest: a search in an array of known length, by vectors: found in the first place, at the edges of vectors, in the last place, and nowhere. Prints
; 1280297099237 1024 / 2736845879272756 -1 5.
target triple = "x86_64-pc-linux-gnu"
@a = internal unnamed_addr global [1024 x i8] zeroinitializer, align 16
@b = internal unnamed_addr global [600 x i32] zeroinitializer, align 16
@main.where = internal unnamed_addr constant [10 x i32] [i32 0, i32 1, i32 15, i32 16, i32 17, i32 31, i32 32, i32 500, i32 1022, i32 1023], align 16
@.str = private unnamed_addr constant [9 x i8] c"%ld %ld\0A\00", align 1
@.str.1 = private unnamed_addr constant [11 x i8] c"%ld %d %d\0A\00", align 1
define i64 @find(i8 zeroext %0) {
  br label %2
2:                                                
  %3 = phi i64 [ 0, %1 ], [ %8, %7 ]
  %4 = getelementptr inbounds nuw i8, ptr @a, i64 %3
  %5 = load i8, ptr %4, align 1
  %6 = icmp eq i8 %5, %0
  br i1 %6, label %10, label %7
7:                                                
  %8 = add nuw nsw i64 %3, 1
  %9 = icmp eq i64 %8, 1024
  br i1 %9, label %10, label %2
10:                                               
  %11 = phi i64 [ %3, %2 ], [ 1024, %7 ]
  ret i64 %11
}
define i32 @above(i32 %0, ptr nofree writeonly captures(none) %1) {
  br label %3
3:                                                
  %4 = phi i64 [ 0, %2 ], [ %11, %10 ]
  %5 = getelementptr inbounds nuw [4 x i8], ptr @b, i64 %4
  %6 = load i32, ptr %5, align 4
  %7 = icmp sgt i32 %6, %0
  br i1 %7, label %8, label %10
8:                                                
  %9 = trunc nuw nsw i64 %4 to i32
  store i32 %6, ptr %1, align 4
  br label %13
10:                                               
  %11 = add nuw nsw i64 %4, 1
  %12 = icmp eq i64 %11, 600
  br i1 %12, label %13, label %3
13:                                               
  %14 = phi i32 [ %9, %8 ], [ -1, %10 ]
  ret i32 %14
}
define i32 @main() {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  br label %6
3:                                                
  %4 = call i64 @find(i8 zeroext 7)
  %5 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %15, i64 %4)
  br label %22
6:                                                
  %7 = phi i64 [ 0, %0 ], [ %16, %6 ]
  %8 = phi i64 [ 0, %0 ], [ %15, %6 ]
  %9 = getelementptr inbounds nuw [4 x i8], ptr @main.where, i64 %7
  %10 = load i32, ptr %9, align 4
  %11 = sext i32 %10 to i64
  %12 = getelementptr inbounds i8, ptr @a, i64 %11
  store i8 7, ptr %12, align 1
  %13 = call i64 @find(i8 zeroext 7)
  %14 = mul nsw i64 %8, 31
  %15 = add nsw i64 %13, %14
  store i8 0, ptr %12, align 1
  %16 = add nuw nsw i64 %7, 1
  %17 = icmp eq i64 %16, 10
  br i1 %17, label %3, label %6
18:                                               
  store i32 5, ptr %2, align 4
  %19 = call i32 @above(i32 99, ptr nonnull %2)
  %20 = load i32, ptr %2, align 4
  %21 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str.1, i64 %39, i32 %19, i32 %20)
  ret i32 0
22:                                               
  %23 = phi i64 [ 0, %3 ], [ %40, %22 ]
  %24 = phi i64 [ 0, %3 ], [ %39, %22 ]
  store i32 5, ptr %1, align 4
  %25 = getelementptr inbounds nuw [4 x i8], ptr @main.where, i64 %23
  %26 = load i32, ptr %25, align 4
  %27 = srem i32 %26, 600
  %28 = sext i32 %27 to i64
  %29 = getelementptr inbounds [4 x i8], ptr @b, i64 %28
  %30 = trunc i64 %23 to i32
  %31 = add i32 %30, 100
  store i32 %31, ptr %29, align 4
  %32 = mul nsw i64 %24, 31
  %33 = call i32 @above(i32 99, ptr nonnull %1)
  %34 = mul nsw i32 %33, 3
  %35 = sext i32 %34 to i64
  %36 = add nsw i64 %32, %35
  %37 = load i32, ptr %1, align 4
  %38 = sext i32 %37 to i64
  %39 = add nsw i64 %36, %38
  store i32 0, ptr %29, align 4
  %40 = add nuw nsw i64 %23, 1
  %41 = icmp eq i64 %40, 10
  br i1 %41, label %18, label %22
}
declare i32 @printf(ptr readonly captures(none), ...)
