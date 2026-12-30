; A sum in strict order that starts again at each row, of a length nobody knows: two copies of the loop, one jump taken out of two. The processor works on several rows at once, the chain of one sum is not all. Prints
; 4.61021709526 559.
target triple = "x86_64-pc-linux-gnu"
@.str = private unnamed_addr constant [10 x i8] c"%.12g %d\0A\00", align 1
define void @product(i32 %0, ptr nofree readonly captures(none) %1, ptr nofree readonly captures(none) %2, ptr nofree readonly captures(none) %3, ptr nofree readonly captures(none) %4, ptr nofree writeonly captures(none) %5) {
  %7 = icmp sgt i32 %0, 0
  br i1 %7, label %8, label %10
8:                                                
  %9 = zext nneg i32 %0 to i64
  br label %11
10:                                               
  ret void
11:                                               
  %12 = phi i64 [ 0, %8 ], [ %15, %22 ]
  %13 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %12
  %14 = load i32, ptr %13, align 4
  %15 = add nuw nsw i64 %12, 1
  %16 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %15
  %17 = load i32, ptr %16, align 4
  %18 = icmp slt i32 %14, %17
  br i1 %18, label %19, label %22
19:                                               
  %20 = sext i32 %14 to i64
  %21 = sext i32 %17 to i64
  br label %26
22:                                               
  %23 = phi double [ 0.000000e+00, %11 ], [ %36, %26 ]
  %24 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %12
  store double %23, ptr %24, align 8
  %25 = icmp eq i64 %15, %9
  br i1 %25, label %10, label %11
26:                                               
  %27 = phi i64 [ %20, %19 ], [ %37, %26 ]
  %28 = phi double [ 0.000000e+00, %19 ], [ %36, %26 ]
  %29 = getelementptr inbounds [8 x i8], ptr %3, i64 %27
  %30 = load double, ptr %29, align 8
  %31 = getelementptr inbounds [4 x i8], ptr %2, i64 %27
  %32 = load i32, ptr %31, align 4
  %33 = sext i32 %32 to i64
  %34 = getelementptr inbounds [8 x i8], ptr %4, i64 %33
  %35 = load double, ptr %34, align 8
  %36 = call double @llvm.fmuladd.f64(double %30, double %35, double %28)
  %37 = add nsw i64 %27, 1
  %38 = icmp eq i64 %37, %21
  br i1 %38, label %22, label %26
}
declare double @llvm.fmuladd.f64(double, double, double)
define i32 @main() {
  %1 = alloca [41 x i32], align 16
  %2 = alloca [900 x i32], align 16
  %3 = alloca [900 x double], align 16
  %4 = alloca [40 x double], align 16
  %5 = alloca [40 x double], align 16
  br label %13
6:                                                
  %7 = trunc nsw i64 %41 to i32
  br label %8
8:                                                
  %9 = phi i32 [ %15, %13 ], [ %7, %6 ]
  %10 = icmp eq i64 %17, 40
  br i1 %10, label %11, label %13
11:                                               
  %12 = getelementptr inbounds nuw i8, ptr %1, i64 160
  store i32 %9, ptr %12, align 16
  call void @product(i32 40, ptr nonnull %1, ptr nonnull %2, ptr nonnull %3, ptr nonnull %4, ptr nonnull %5)
  br label %45
13:                                               
  %14 = phi i64 [ 0, %0 ], [ %17, %8 ]
  %15 = phi i32 [ 0, %0 ], [ %9, %8 ]
  %16 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %14
  store i32 %15, ptr %16, align 4
  %17 = add nuw nsw i64 %14, 1
  %18 = trunc nuw nsw i64 %17 to i32
  %19 = uitofp nneg i32 %18 to double
  %20 = fdiv double 1.000000e+00, %19
  %21 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %14
  store double %20, ptr %21, align 8
  %22 = trunc i64 %14 to i32
  %23 = mul i32 %22, 7
  %24 = urem i32 %23, 29
  %25 = icmp eq i32 %24, 0
  br i1 %25, label %8, label %26
26:                                               
  %27 = sext i32 %15 to i64
  %28 = trunc nuw nsw i64 %14 to i32
  br label %29
29:                                               
  %30 = phi i64 [ %27, %26 ], [ %41, %29 ]
  %31 = phi i32 [ 0, %26 ], [ %40, %29 ]
  %32 = mul nuw nsw i32 %31, 3
  %33 = add nuw nsw i32 %32, %28
  %34 = urem i32 %33, 40
  %35 = getelementptr inbounds [4 x i8], ptr %2, i64 %30
  store i32 %34, ptr %35, align 4
  %36 = add nsw i32 %31, -5
  %37 = sitofp i32 %36 to double
  %38 = fmul nnan double %37, 1.000000e-01
  %39 = getelementptr inbounds [8 x i8], ptr %3, i64 %30
  store double %38, ptr %39, align 8
  %40 = add nuw nsw i32 %31, 1
  %41 = add nsw i64 %30, 1
  %42 = icmp samesign ult i32 %40, %24
  br i1 %42, label %29, label %6
43:                                               
  %44 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, double %50, i32 %9)
  ret i32 0
45:                                               
  %46 = phi i64 [ 0, %11 ], [ %51, %45 ]
  %47 = phi double [ 0.000000e+00, %11 ], [ %50, %45 ]
  %48 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %46
  %49 = load double, ptr %48, align 8
  %50 = call double @llvm.fmuladd.f64(double %47, double 9.000000e-01, double %49)
  %51 = add nuw nsw i64 %46, 1
  %52 = icmp eq i64 %51, 40
  br i1 %52, label %43, label %45
}
declare i32 @printf(ptr readonly captures(none), ...)
