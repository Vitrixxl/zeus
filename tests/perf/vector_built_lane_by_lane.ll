; clang passes two floats as one vector, taken apart and built again around each operation: a vector whose lanes are all written is as good a start for the SLP vectorizer as a group of stores. Prints
; -20 -9 20 33 0 12.
target triple = "x86_64-pc-linux-gnu"
%struct.V = type { float, float }
@.str = private unnamed_addr constant [19 x i8] c"%g %g %g %g %g %g\0A\00", align 1
define <2 x float> @span(ptr nofree readonly captures(none) %0, i32 %1, ptr nofree writeonly captures(none) %2) {
  %4 = load float, ptr %0, align 4
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %6 = load float, ptr %5, align 4
  %7 = load <2 x float>, ptr %0, align 4
  %8 = icmp sgt i32 %1, 1
  br i1 %8, label %9, label %11
9:                                                
  %10 = zext nneg i32 %1 to i64
  br label %16
11:                                               
  %12 = phi <2 x float> [ %7, %3 ], [ %36, %16 ]
  %13 = phi float [ %6, %3 ], [ %28, %16 ]
  %14 = phi float [ %4, %3 ], [ %24, %16 ]
  store float %14, ptr %2, align 4
  %15 = getelementptr inbounds nuw i8, ptr %2, i64 4
  store float %13, ptr %15, align 4
  ret <2 x float> %12
16:                                               
  %17 = phi i64 [ 1, %9 ], [ %37, %16 ]
  %18 = phi float [ %4, %9 ], [ %24, %16 ]
  %19 = phi float [ %6, %9 ], [ %28, %16 ]
  %20 = phi <2 x float> [ %7, %9 ], [ %36, %16 ]
  %21 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %17
  %22 = load float, ptr %21, align 4
  %23 = fcmp olt float %18, %22
  %24 = select i1 %23, float %18, float %22
  %25 = getelementptr inbounds nuw i8, ptr %21, i64 4
  %26 = load float, ptr %25, align 4
  %27 = fcmp olt float %19, %26
  %28 = select i1 %27, float %19, float %26
  %29 = extractelement <2 x float> %20, i64 0
  %30 = fcmp ogt float %29, %22
  %31 = select i1 %30, float %29, float %22
  %32 = insertelement <2 x float> poison, float %31, i64 0
  %33 = extractelement <2 x float> %20, i64 1
  %34 = fcmp ogt float %33, %26
  %35 = select i1 %34, float %33, float %26
  %36 = insertelement <2 x float> %32, float %35, i64 1
  %37 = add nuw nsw i64 %17, 1
  %38 = icmp eq i64 %37, %10
  br i1 %38, label %11, label %16
}
define <2 x float> @middle(<2 x float> %0, <2 x float> %1) {
  %3 = call fastcc <2 x float> @add(<2 x float> %0, <2 x float> %1)
  %4 = extractelement <2 x float> %3, i64 0
  %5 = fmul float %4, 5.000000e-01
  %6 = insertelement <2 x float> poison, float %5, i64 0
  %7 = extractelement <2 x float> %3, i64 1
  %8 = fmul float %7, 5.000000e-01
  %9 = insertelement <2 x float> %6, float %8, i64 1
  ret <2 x float> %9
}
define internal fastcc <2 x float> @add(<2 x float> %0, <2 x float> %1) unnamed_addr {
  %3 = fadd <2 x float> %0, %1
  ret <2 x float> %3
}
define i32 @main() {
  %1 = alloca [40 x %struct.V], align 16
  %2 = alloca %struct.V, align 8
  br label %21
3:                                                
  %4 = call <2 x float> @span(ptr nonnull %1, i32 40, ptr nonnull %2)
  %5 = load <2 x float>, ptr %2, align 8
  %6 = call <2 x float> @middle(<2 x float> %5, <2 x float> %4)
  %7 = load float, ptr %2, align 8
  %8 = fpext float %7 to double
  %9 = getelementptr inbounds nuw i8, ptr %2, i64 4
  %10 = load float, ptr %9, align 4
  %11 = fpext float %10 to double
  %12 = extractelement <2 x float> %4, i64 0
  %13 = fpext float %12 to double
  %14 = extractelement <2 x float> %4, i64 1
  %15 = fpext float %14 to double
  %16 = extractelement <2 x float> %6, i64 0
  %17 = fpext float %16 to double
  %18 = extractelement <2 x float> %6, i64 1
  %19 = fpext float %18 to double
  %20 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, double %8, double %11, double %13, double %15, double %17, double %19)
  ret i32 0
21:                                               
  %22 = phi i64 [ 0, %0 ], [ %35, %21 ]
  %23 = trunc i64 %22 to i32
  %24 = mul i32 %23, 7
  %25 = urem i32 %24, 41
  %26 = add nsw i32 %25, -20
  %27 = sitofp i32 %26 to float
  %28 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %22
  store float %27, ptr %28, align 8
  %29 = trunc i64 %22 to i32
  %30 = mul i32 %29, 11
  %31 = urem i32 %30, 43
  %32 = add nsw i32 %31, -9
  %33 = sitofp i32 %32 to float
  %34 = getelementptr inbounds nuw i8, ptr %28, i64 4
  store float %33, ptr %34, align 4
  %35 = add nuw nsw i64 %22, 1
  %36 = icmp eq i64 %35, 40
  br i1 %36, label %3, label %21
}
declare i32 @printf(ptr readonly captures(none), ...)
