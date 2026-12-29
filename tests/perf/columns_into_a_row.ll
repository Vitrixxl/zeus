; A few numbers of a column put side by side in a local array, that vectors read just after: written one by one, the loads would wait. And the multiplications of the row number are gone from what stays scalar. Prints
; -40.7710378.
target triple = "x86_64-pc-linux-gnu"
@P = global [100 x [8 x double]] zeroinitializer, align 16
@Q = global [100 x [8 x double]] zeroinitializer, align 16
@v = global [100 x [100 x double]] zeroinitializer, align 16
@.str = private unnamed_addr constant [7 x i8] c"%.10g\0A\00", align 1
define void @columns(ptr noalias nofree readonly captures(none) %0, double %1, double %2, double %3, double %4) {
  %6 = alloca [8 x double], align 16
  %7 = fneg double %3
  %8 = fneg double %1
  br label %10
9:                                                
  ret void
10:                                               
  %11 = phi i64 [ 1, %5 ], [ %23, %22 ]
  %12 = phi i32 [ 98, %5 ], [ %25, %22 ]
  %13 = call i32 @llvm.umin.i32(i32 %12, i32 8)
  call void @llvm.memset.p0.i64(ptr nonnull align 16 dereferenceable(64) @P, i8 0, i64 64, i1 false)
  br label %14
14:                                               
  %15 = phi i64 [ 0, %10 ], [ %17, %14 ]
  %16 = getelementptr inbounds nuw [8 x i8], ptr @Q, i64 %15
  store double 1.000000e+00, ptr %16, align 8
  %17 = add nuw nsw i64 %15, 1
  %18 = icmp eq i64 %17, 8
  br i1 %18, label %19, label %14
19:                                               
  %20 = zext nneg i32 %13 to i64
  %21 = getelementptr [800 x i8], ptr %0, i64 %11
  br label %26
22:                                               
  %23 = add nuw nsw i64 %11, 8
  %24 = icmp samesign ult i64 %11, 91
  %25 = add nsw i32 %12, -8
  br i1 %24, label %10, label %9
26:                                               
  %27 = phi i64 [ %68, %67 ], [ 1, %19 ]
  call void @llvm.memset.p0.i64(ptr nonnull align 16 dereferenceable(64) %6, i8 0, i64 64, i1 false)
  br label %34
28:                                               
  %29 = add nsw i64 %27, -1
  %30 = getelementptr inbounds [64 x i8], ptr @P, i64 %29
  %31 = getelementptr inbounds nuw [64 x i8], ptr @P, i64 %27
  %32 = getelementptr inbounds [64 x i8], ptr @Q, i64 %29
  %33 = getelementptr inbounds nuw [64 x i8], ptr @Q, i64 %27
  br label %51
34:                                               
  %35 = phi i64 [ 0, %26 ], [ %49, %34 ]
  %36 = getelementptr [800 x i8], ptr %21, i64 %35
  %37 = getelementptr i8, ptr %36, i64 -800
  %38 = getelementptr inbounds nuw [8 x i8], ptr %37, i64 %27
  %39 = load double, ptr %38, align 8
  %40 = getelementptr inbounds nuw [8 x i8], ptr %36, i64 %27
  %41 = load double, ptr %40, align 8
  %42 = fmul double %2, %41
  %43 = call double @llvm.fmuladd.f64(double %8, double %39, double %42)
  %44 = getelementptr inbounds nuw i8, ptr %36, i64 800
  %45 = getelementptr inbounds nuw [8 x i8], ptr %44, i64 %27
  %46 = load double, ptr %45, align 8
  %47 = call double @llvm.fmuladd.f64(double %8, double %46, double %43)
  %48 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %35
  store double %47, ptr %48, align 8
  %49 = add nuw nsw i64 %35, 1
  %50 = icmp eq i64 %49, %20
  br i1 %50, label %28, label %34
51:                                               
  %52 = phi i64 [ 0, %28 ], [ %65, %51 ]
  %53 = getelementptr inbounds nuw [8 x i8], ptr %30, i64 %52
  %54 = load double, ptr %53, align 8
  %55 = call double @llvm.fmuladd.f64(double %3, double %54, double %4)
  %56 = fdiv double %7, %55
  %57 = getelementptr inbounds nuw [8 x i8], ptr %31, i64 %52
  store double %56, ptr %57, align 8
  %58 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %52
  %59 = load double, ptr %58, align 8
  %60 = getelementptr inbounds nuw [8 x i8], ptr %32, i64 %52
  %61 = load double, ptr %60, align 8
  %62 = call double @llvm.fmuladd.f64(double %7, double %61, double %59)
  %63 = fdiv double %62, %55
  %64 = getelementptr inbounds nuw [8 x i8], ptr %33, i64 %52
  store double %63, ptr %64, align 8
  %65 = add nuw nsw i64 %52, 1
  %66 = icmp eq i64 %65, 8
  br i1 %66, label %67, label %51
67:                                               
  %68 = add nuw nsw i64 %27, 1
  %69 = icmp eq i64 %68, 99
  br i1 %69, label %22, label %26
}
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg)
declare double @llvm.fmuladd.f64(double, double, double)
define i32 @main() {
  br label %1
1:                                                
  %2 = phi i64 [ 0, %0 ], [ %6, %5 ]
  %3 = getelementptr inbounds nuw [800 x i8], ptr @v, i64 %2
  br label %8
4:                                                
  call void @columns(ptr nonnull @v, double 5.000000e-01, double 2.000000e+00, double 2.500000e-01, double 3.000000e+00)
  br label %17
5:                                                
  %6 = add nuw nsw i64 %2, 1
  %7 = icmp eq i64 %6, 100
  br i1 %7, label %4, label %1
8:                                                
  %9 = phi i64 [ 0, %1 ], [ %15, %8 ]
  %10 = mul nuw nsw i64 %9, %2
  %11 = trunc nuw nsw i64 %10 to i32
  %12 = urem i32 %11, 17
  %13 = uitofp nneg i32 %12 to double
  %14 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %9
  store double %13, ptr %14, align 8
  %15 = add nuw nsw i64 %9, 1
  %16 = icmp eq i64 %15, 100
  br i1 %16, label %5, label %8
17:                                               
  %18 = phi i64 [ 0, %4 ], [ %25, %24 ]
  %19 = phi double [ 0.000000e+00, %4 ], [ %34, %24 ]
  %20 = getelementptr inbounds nuw [64 x i8], ptr @P, i64 %18
  %21 = getelementptr inbounds nuw [64 x i8], ptr @Q, i64 %18
  br label %27
22:                                               
  %23 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, double %34)
  ret i32 0
24:                                               
  %25 = add nuw nsw i64 %18, 1
  %26 = icmp eq i64 %25, 100
  br i1 %26, label %22, label %17
27:                                               
  %28 = phi i64 [ 0, %17 ], [ %35, %27 ]
  %29 = phi double [ %19, %17 ], [ %34, %27 ]
  %30 = getelementptr inbounds nuw [8 x i8], ptr %20, i64 %28
  %31 = load double, ptr %30, align 8
  %32 = getelementptr inbounds nuw [8 x i8], ptr %21, i64 %28
  %33 = load double, ptr %32, align 8
  %34 = call double @llvm.fmuladd.f64(double %31, double %33, double %29)
  %35 = add nuw nsw i64 %28, 1
  %36 = icmp eq i64 %35, 8
  br i1 %36, label %24, label %27
}
declare i32 @printf(ptr readonly captures(none), ...)
declare i32 @llvm.umin.i32(i32, i32)
