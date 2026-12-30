; Terms bundled by four, and two left: the vectors are added together, then across once. Prints
; -1438110682 -306.
target triple = "x86_64-pc-linux-gnu"
@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1
define i32 @fourteen(ptr nofree readonly captures(none) %0, i32 %1) {
  %3 = icmp sgt i32 %1, 13
  br i1 %3, label %4, label %6
4:                                                
  %5 = zext nneg i32 %1 to i64
  br label %8
6:                                                
  %7 = phi i32 [ 0, %2 ], [ %53, %8 ]
  ret i32 %7
8:                                                
  %9 = phi i64 [ 0, %4 ], [ %54, %8 ]
  %10 = phi i32 [ 0, %4 ], [ %53, %8 ]
  %11 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %9
  %12 = load i32, ptr %11, align 4
  %13 = getelementptr inbounds nuw i8, ptr %11, i64 4
  %14 = load i32, ptr %13, align 4
  %15 = getelementptr inbounds nuw i8, ptr %11, i64 8
  %16 = load i32, ptr %15, align 4
  %17 = getelementptr inbounds nuw i8, ptr %11, i64 12
  %18 = load i32, ptr %17, align 4
  %19 = getelementptr inbounds nuw i8, ptr %11, i64 16
  %20 = load i32, ptr %19, align 4
  %21 = getelementptr inbounds nuw i8, ptr %11, i64 20
  %22 = load i32, ptr %21, align 4
  %23 = getelementptr inbounds nuw i8, ptr %11, i64 24
  %24 = load i32, ptr %23, align 4
  %25 = getelementptr inbounds nuw i8, ptr %11, i64 28
  %26 = load i32, ptr %25, align 4
  %27 = getelementptr inbounds nuw i8, ptr %11, i64 32
  %28 = load i32, ptr %27, align 4
  %29 = getelementptr inbounds nuw i8, ptr %11, i64 36
  %30 = load i32, ptr %29, align 4
  %31 = getelementptr inbounds nuw i8, ptr %11, i64 40
  %32 = load i32, ptr %31, align 4
  %33 = getelementptr inbounds nuw i8, ptr %11, i64 44
  %34 = load i32, ptr %33, align 4
  %35 = getelementptr inbounds nuw i8, ptr %11, i64 48
  %36 = load i32, ptr %35, align 4
  %37 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %9
  %38 = getelementptr inbounds nuw i8, ptr %37, i64 52
  %39 = load i32, ptr %38, align 4
  %40 = add i32 %12, %10
  %41 = add i32 %40, %14
  %42 = add i32 %41, %16
  %43 = add i32 %42, %18
  %44 = add i32 %43, %20
  %45 = add i32 %44, %22
  %46 = add i32 %45, %24
  %47 = add i32 %46, %26
  %48 = add i32 %47, %28
  %49 = add i32 %48, %30
  %50 = add i32 %49, %32
  %51 = add i32 %50, %34
  %52 = add i32 %51, %36
  %53 = add i32 %52, %39
  %54 = add nuw nsw i64 %9, 14
  %55 = add nuw nsw i64 %9, 27
  %56 = icmp samesign ult i64 %55, %5
  br i1 %56, label %8, label %6
}
define signext i16 @least(ptr nofree readonly captures(none) %0, ptr nofree readonly captures(none) %1) {
  br label %5
3:                                                
  %4 = trunc i32 %15 to i16
  ret i16 %4
5:                                                
  %6 = phi i64 [ 0, %2 ], [ %16, %5 ]
  %7 = phi i32 [ 32767, %2 ], [ %15, %5 ]
  %8 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %6
  %9 = load i16, ptr %8, align 2
  %10 = sext i16 %9 to i32
  %11 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %6
  %12 = load i16, ptr %11, align 2
  %13 = sext i16 %12 to i32
  %14 = sub nsw i32 %10, %13
  %15 = call i32 @llvm.smin.i32(i32 %7, i32 %14)
  %16 = add nuw nsw i64 %6, 1
  %17 = icmp eq i64 %16, 28
  br i1 %17, label %3, label %5
}
define i32 @main() {
  %1 = alloca [140 x i32], align 16
  %2 = alloca [28 x i16], align 16
  %3 = alloca [28 x i16], align 16
  br label %4
4:                                                
  %5 = phi i64 [ 0, %0 ], [ %12, %4 ]
  %6 = trunc i64 %5 to i32
  %7 = mul nuw nsw i32 %6, 7919
  %8 = trunc nuw nsw i64 %5 to i32
  %9 = mul i32 %7, %8
  %10 = add nsw i32 %9, -100000
  %11 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %5
  store i32 %10, ptr %11, align 4
  %12 = add nuw nsw i64 %5, 1
  %13 = icmp eq i64 %12, 140
  br i1 %13, label %19, label %4
14:                                               
  %15 = call i32 @fourteen(ptr nonnull %1, i32 140)
  %16 = call signext i16 @least(ptr nonnull %2, ptr nonnull %3)
  %17 = sext i16 %16 to i32
  %18 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i32 %15, i32 %17)
  ret i32 0
19:                                               
  %20 = phi i64 [ %31, %19 ], [ 0, %4 ]
  %21 = trunc i64 %20 to i32
  %22 = mul i32 %21, 100
  %23 = urem i32 %22, 731
  %24 = trunc nuw nsw i32 %23 to i16
  %25 = getelementptr inbounds nuw [2 x i8], ptr %2, i64 %20
  store i16 %24, ptr %25, align 2
  %26 = trunc i64 %20 to i32
  %27 = mul i32 %26, 37
  %28 = urem i32 %27, 501
  %29 = trunc nuw nsw i32 %28 to i16
  %30 = getelementptr inbounds nuw [2 x i8], ptr %3, i64 %20
  store i16 %29, ptr %30, align 2
  %31 = add nuw nsw i64 %20, 1
  %32 = icmp eq i64 %31, 28
  br i1 %32, label %14, label %19
}
declare i32 @printf(ptr readonly captures(none), ...)
declare i32 @llvm.smin.i32(i32, i32)
