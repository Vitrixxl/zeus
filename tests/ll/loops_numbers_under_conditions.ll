; loops, nest: indices that move under a condition, from negative ones, tested without their sign; a state that comes back to itself, and one that only
; seems to for five turns; a common factor with subtractions and overflow. Prints
; 20 63.558151 / -55 2734322974 / 16050 534702 435950915.
target triple = "x86_64-pc-linux-gnu"
@a = internal unnamed_addr global [300 x float] zeroinitializer, align 16
@c = internal unnamed_addr global [300 x i32] zeroinitializer, align 16
@main.b = internal global [100 x float] zeroinitializer, align 16
@.str = private unnamed_addr constant [9 x i8] c"%d %.6f\0A\00", align 1
@.str.1 = private unnamed_addr constant [7 x i8] c"%d %u\0A\00", align 1
@main.x = internal constant [4 x i32] [i32 -294967296, i32 5, i32 77, i32 123456789], align 16
@.str.2 = private unnamed_addr constant [10 x i8] c"%d %d %u\0A\00", align 1
define i32 @pack(ptr nofree readonly captures(none) %0, i32 %1, i32 %2) {
  %4 = icmp sgt i32 %1, 0
  br i1 %4, label %5, label %7
5:                                                
  %6 = zext nneg i32 %1 to i64
  br label %9
7:                                                
  %8 = phi i32 [ %2, %3 ], [ %21, %20 ]
  ret i32 %8
9:                                                
  %10 = phi i64 [ 0, %5 ], [ %22, %20 ]
  %11 = phi i32 [ %2, %5 ], [ %21, %20 ]
  %12 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %10
  %13 = load float, ptr %12, align 4
  %14 = fcmp ogt float %13, 0.000000e+00
  br i1 %14, label %15, label %20
15:                                               
  %16 = sext i32 %11 to i64
  %17 = getelementptr [4 x i8], ptr @a, i64 %16
  %18 = getelementptr i8, ptr %17, i64 600
  store float %13, ptr %18, align 4
  %19 = add nsw i32 %11, 1
  br label %20
20:                                               
  %21 = phi i32 [ %19, %15 ], [ %11, %9 ]
  %22 = add nuw nsw i64 %10, 1
  %23 = icmp eq i64 %22, %6
  br i1 %23, label %7, label %9
}
define i32 @down(ptr nofree readonly captures(none) %0, i32 %1, i32 %2, i32 %3) {
  %5 = icmp sgt i32 %1, 0
  br i1 %5, label %6, label %8
6:                                                
  %7 = zext nneg i32 %1 to i64
  br label %10
8:                                                
  %9 = phi i32 [ %2, %4 ], [ %25, %20 ]
  ret i32 %9
10:                                               
  %11 = phi i64 [ 0, %6 ], [ %26, %20 ]
  %12 = phi i32 [ %2, %6 ], [ %25, %20 ]
  %13 = icmp ult i32 %12, %3
  br i1 %13, label %14, label %20
14:                                               
  %15 = sext i32 %12 to i64
  %16 = getelementptr [4 x i8], ptr @c, i64 %15
  %17 = getelementptr i8, ptr %16, i64 600
  %18 = load i32, ptr %17, align 4
  %19 = add nsw i32 %18, 1
  store i32 %19, ptr %17, align 4
  br label %20
20:                                               
  %21 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %11
  %22 = load float, ptr %21, align 4
  %23 = fcmp olt float %22, 2.000000e+00
  %24 = sext i1 %23 to i32
  %25 = add nsw i32 %12, %24
  %26 = add nuw nsw i64 %11, 1
  %27 = icmp eq i64 %26, %7
  br i1 %27, label %8, label %10
}
define i32 @state(i32 %0) {
  %2 = call i32 @llvm.smax.i32(i32 %0, i32 0)
  %3 = mul i32 %2, 321
  ret i32 %3
}
define i32 @late(i32 %0) {
  %2 = icmp sgt i32 %0, 0
  br i1 %2, label %5, label %3
3:                                                
  %4 = phi i32 [ 0, %1 ], [ %12, %5 ]
  ret i32 %4
5:                                                
  %6 = phi i32 [ %18, %5 ], [ 0, %1 ]
  %7 = phi i32 [ %12, %5 ], [ 0, %1 ]
  %8 = phi i32 [ %15, %5 ], [ 2, %1 ]
  %9 = phi i32 [ %17, %5 ], [ 1, %1 ]
  %10 = mul nsw i32 %7, 3
  %11 = mul nsw i32 %8, %9
  %12 = add nsw i32 %10, %11
  %13 = icmp eq i32 %6, 5
  %14 = zext i1 %13 to i32
  %15 = add nuw nsw i32 %8, %14
  %16 = add nsw i32 %15, -1
  %17 = mul nsw i32 %16, %9
  %18 = add nuw nsw i32 %6, 1
  %19 = icmp eq i32 %18, %0
  br i1 %19, label %3, label %5
}
define i32 @sum(ptr nofree readonly captures(none) %0, i32 %1, i32 %2) {
  %4 = load i32, ptr %0, align 4
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %6 = load i32, ptr %5, align 4
  %7 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %8 = load i32, ptr %7, align 4
  %9 = getelementptr inbounds nuw i8, ptr %0, i64 12
  %10 = load i32, ptr %9, align 4
  %11 = add i32 %8, %4
  %12 = add i32 %6, %10
  %13 = sub i32 %11, %12
  %14 = mul i32 %13, %1
  %15 = add i32 %2, 7
  %16 = add i32 %15, %14
  ret i32 %16
}
define i32 @main() {
  br label %3
1:                                                
  %2 = call i32 @pack(ptr nonnull @main.b, i32 100, i32 -40)
  br label %15
3:                                                
  %4 = phi i64 [ 0, %0 ], [ %10, %3 ]
  %5 = trunc nuw nsw i64 %4 to i32
  %6 = urem i32 %5, 5
  %7 = add nsw i32 %6, -1
  %8 = sitofp i32 %7 to float
  %9 = getelementptr inbounds nuw [4 x i8], ptr @main.b, i64 %4
  store float %8, ptr %9, align 4
  %10 = add nuw nsw i64 %4, 1
  %11 = icmp eq i64 %10, 100
  br i1 %11, label %1, label %3
12:                                               
  %13 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i32 %2, double %21)
  %14 = call i32 @down(ptr nonnull @main.b, i32 100, i32 5, i32 -294967296)
  br label %30
15:                                               
  %16 = phi i64 [ 0, %1 ], [ %22, %15 ]
  %17 = phi double [ 0.000000e+00, %1 ], [ %21, %15 ]
  %18 = getelementptr inbounds nuw [4 x i8], ptr @a, i64 %16
  %19 = load float, ptr %18, align 4
  %20 = fpext float %19 to double
  %21 = call double @llvm.fmuladd.f64(double %17, double f0x3FEFDF3B645A1CAC, double %20)
  %22 = add nuw nsw i64 %16, 1
  %23 = icmp eq i64 %22, 300
  br i1 %23, label %12, label %15
24:                                               
  %25 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str.1, i32 %14, i32 %36)
  %26 = call i32 @state(i32 50)
  %27 = call i32 @late(i32 12)
  %28 = call i32 @sum(ptr nonnull @main.x, i32 -1294967295, i32 9)
  %29 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str.2, i32 %26, i32 %27, i32 %28)
  ret i32 0
30:                                               
  %31 = phi i64 [ 0, %12 ], [ %37, %30 ]
  %32 = phi i32 [ 0, %12 ], [ %36, %30 ]
  %33 = mul i32 %32, 31
  %34 = getelementptr inbounds nuw [4 x i8], ptr @c, i64 %31
  %35 = load i32, ptr %34, align 4
  %36 = add i32 %35, %33
  %37 = add nuw nsw i64 %31, 1
  %38 = icmp eq i64 %37, 300
  br i1 %38, label %24, label %30
}
declare double @llvm.fmuladd.f64(double, double, double)
declare i32 @printf(ptr readonly captures(none), ...)
declare i32 @llvm.smax.i32(i32, i32)
