; 15 turns, a table read at each: with 32 lanes the vectors never run, with 8 they pay more for their lanes than they save. Prints
; 254032 9960440.
target triple = "x86_64-pc-linux-gnu"
@main.in = internal global [4000 x i8] zeroinitializer, align 16
@main.table = internal global [600 x i8] zeroinitializer, align 16
@main.dist = internal global [225 x i8] zeroinitializer, align 16
@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1
define i32 @smooth(ptr noalias nofree readonly captures(none) %0, ptr noalias nofree readonly captures(none) %1, ptr noalias nofree readonly captures(none) %2, i32 %3, i32 %4, ptr noalias nofree writeonly captures(none) %5) {
  %7 = icmp sgt i32 %4, 0
  br i1 %7, label %8, label %18
8:                                                
  %9 = sub nsw i32 %3, %4
  %10 = sext i32 %9 to i64
  %11 = zext nneg i32 %4 to i64
  br label %12
12:                                               
  %13 = phi ptr [ %0, %8 ], [ %25, %21 ]
  %14 = phi ptr [ %2, %8 ], [ %22, %21 ]
  %15 = phi i32 [ 0, %8 ], [ %24, %21 ]
  %16 = phi i32 [ 0, %8 ], [ %47, %21 ]
  %17 = phi i32 [ 0, %8 ], [ %45, %21 ]
  br label %27
18:                                               
  %19 = phi i32 [ 0, %6 ], [ %45, %21 ]
  %20 = phi i32 [ 0, %6 ], [ %47, %21 ]
  store i32 %20, ptr %5, align 4
  ret i32 %19
21:                                               
  %22 = getelementptr i8, ptr %14, i64 %11
  %23 = getelementptr i8, ptr %13, i64 %11
  %24 = add nuw nsw i32 %15, 1
  %25 = getelementptr inbounds i8, ptr %23, i64 %10
  %26 = icmp eq i32 %24, %4
  br i1 %26, label %18, label %12
27:                                               
  %28 = phi ptr [ %33, %27 ], [ %13, %12 ]
  %29 = phi ptr [ %36, %27 ], [ %14, %12 ]
  %30 = phi i32 [ %48, %27 ], [ 0, %12 ]
  %31 = phi i32 [ %47, %27 ], [ %16, %12 ]
  %32 = phi i32 [ %45, %27 ], [ %17, %12 ]
  %33 = getelementptr inbounds nuw i8, ptr %28, i64 1
  %34 = load i8, ptr %28, align 1
  %35 = zext i8 %34 to i32
  %36 = getelementptr inbounds nuw i8, ptr %29, i64 1
  %37 = load i8, ptr %29, align 1
  %38 = zext i8 %37 to i32
  %39 = sub nsw i32 100, %35
  %40 = sext i32 %39 to i64
  %41 = getelementptr inbounds i8, ptr %1, i64 %40
  %42 = load i8, ptr %41, align 1
  %43 = zext i8 %42 to i32
  %44 = mul nuw nsw i32 %43, %38
  %45 = add nsw i32 %44, %32
  %46 = mul nuw nsw i32 %44, %35
  %47 = add nsw i32 %46, %31
  %48 = add nuw nsw i32 %30, 1
  %49 = icmp eq i32 %48, %4
  br i1 %49, label %21, label %27
}
define i32 @main() {
  %1 = alloca i32, align 4
  br label %2
2:                                                
  %3 = phi i64 [ 0, %0 ], [ %9, %2 ]
  %4 = trunc i64 %3 to i32
  %5 = mul i32 %4, 37
  %6 = urem i32 %5, 101
  %7 = trunc nuw nsw i32 %6 to i8
  %8 = getelementptr inbounds nuw i8, ptr @main.in, i64 %3
  store i8 %7, ptr %8, align 1
  %9 = add nuw nsw i64 %3, 1
  %10 = icmp eq i64 %9, 4000
  br i1 %10, label %11, label %2
11:                                               
  %12 = phi i64 [ %18, %11 ], [ 0, %2 ]
  %13 = trunc nuw nsw i64 %12 to i32
  %14 = urem i32 %13, 100
  %15 = trunc nuw nsw i32 %14 to i8
  %16 = sub nuw nsw i8 100, %15
  %17 = getelementptr inbounds nuw i8, ptr @main.table, i64 %12
  store i8 %16, ptr %17, align 1
  %18 = add nuw nsw i64 %12, 1
  %19 = icmp eq i64 %18, 600
  br i1 %19, label %24, label %11
20:                                               
  %21 = call i32 @smooth(ptr nonnull @main.in, ptr nonnull getelementptr inbounds nuw (i8, ptr @main.table, i64 256), ptr nonnull @main.dist, i32 100, i32 15, ptr nonnull %1)
  %22 = load i32, ptr %1, align 4
  %23 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i32 %21, i32 %22)
  ret i32 0
24:                                               
  %25 = phi i64 [ %30, %24 ], [ 0, %11 ]
  %26 = trunc nuw nsw i64 %25 to i32
  %27 = urem i32 %26, 50
  %28 = trunc nuw nsw i32 %27 to i8
  %29 = getelementptr inbounds nuw i8, ptr @main.dist, i64 %25
  store i8 %28, ptr %29, align 1
  %30 = add nuw nsw i64 %25, 1
  %31 = icmp eq i64 %30, 225
  br i1 %31, label %20, label %24
}
declare i32 @printf(ptr readonly captures(none), ...)
