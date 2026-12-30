; Each random number is made from the one before: several copies of the loop make them all from the same one, their constants multiplied together, and the wait is shared. Prints
; 17560571648381998333.
target triple = "x86_64-pc-linux-gnu"
@main.f = internal global [100 x float] zeroinitializer, align 16
@main.w = internal global [100 x i32] zeroinitializer, align 16
@main.b = internal global [100 x i8] zeroinitializer, align 16
@.str = private unnamed_addr constant [6 x i8] c"%llu\0A\00", align 1
define i32 @masked(ptr nofree writeonly captures(none) %0, i32 %1, i32 %2) {
  %4 = icmp sgt i32 %1, 0
  br i1 %4, label %5, label %7
5:                                                
  %6 = zext nneg i32 %1 to i64
  br label %9
7:                                                
  %8 = phi i32 [ %2, %3 ], [ %13, %9 ]
  ret i32 %8
9:                                                
  %10 = phi i64 [ 0, %5 ], [ %18, %9 ]
  %11 = phi i32 [ %2, %5 ], [ %13, %9 ]
  %12 = mul nsw i32 %11, 3125
  %13 = srem i32 %12, 65536
  %14 = add nsw i32 %13, -32768
  %15 = sitofp i32 %14 to float
  %16 = fmul nnan float %15, f0x38800000
  %17 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %10
  store float %16, ptr %17, align 4
  %18 = add nuw nsw i64 %10, 1
  %19 = icmp eq i64 %18, %6
  br i1 %19, label %7, label %9
}
define i64 @wide(ptr nofree writeonly captures(none) %0, i32 %1, i64 %2) {
  %4 = icmp sgt i32 %1, 0
  br i1 %4, label %5, label %7
5:                                                
  %6 = zext nneg i32 %1 to i64
  br label %9
7:                                                
  %8 = phi i64 [ %2, %3 ], [ %13, %9 ]
  ret i64 %8
9:                                                
  %10 = phi i64 [ 0, %5 ], [ %17, %9 ]
  %11 = phi i64 [ %2, %5 ], [ %13, %9 ]
  %12 = mul i64 %11, 6364136223846793005
  %13 = add i64 %12, 1442695040888963407
  %14 = lshr i64 %13, 33
  %15 = trunc nuw nsw i64 %14 to i32
  %16 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %10
  store i32 %15, ptr %16, align 4
  %17 = add nuw nsw i64 %10, 1
  %18 = icmp eq i64 %17, %6
  br i1 %18, label %7, label %9
}
define i32 @both(ptr nofree captures(none) %0, i32 %1, i32 %2) {
  %4 = icmp sgt i32 %1, 0
  br i1 %4, label %5, label %7
5:                                                
  %6 = zext nneg i32 %1 to i64
  br label %11
7:                                                
  %8 = phi i32 [ 0, %3 ], [ %18, %11 ]
  %9 = phi i32 [ %2, %3 ], [ %19, %11 ]
  %10 = add i32 %9, %8
  ret i32 %10
11:                                               
  %12 = phi i64 [ 0, %5 ], [ %25, %11 ]
  %13 = phi i32 [ %2, %5 ], [ %19, %11 ]
  %14 = phi i32 [ 0, %5 ], [ %18, %11 ]
  %15 = mul i32 %13, 1309
  %16 = add i32 %15, 13849
  %17 = lshr i32 %16, 31
  %18 = add i32 %17, %14
  %19 = and i32 %16, 65535
  %20 = lshr i32 %16, 8
  %21 = getelementptr inbounds nuw i8, ptr %0, i64 %12
  %22 = load i8, ptr %21, align 1
  %23 = trunc i32 %20 to i8
  %24 = xor i8 %22, %23
  store i8 %24, ptr %21, align 1
  %25 = add nuw nsw i64 %12, 1
  %26 = icmp eq i64 %25, %6
  br i1 %26, label %7, label %11
}
define i32 @main() {
  br label %3
1:                                                
  %2 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %22)
  ret i32 0
3:                                                
  %4 = phi i64 [ 0, %0 ], [ %23, %21 ]
  %5 = phi i64 [ 0, %0 ], [ %22, %21 ]
  %6 = trunc i64 %4 to i32
  %7 = trunc nuw nsw i64 %4 to i32
  %8 = call i32 @masked(ptr nonnull @main.f, i32 %7, i32 1325)
  %9 = trunc nuw nsw i64 %4 to i32
  %10 = call i64 @wide(ptr nonnull @main.w, i32 %9, i64 42)
  %11 = add nuw nsw i32 %6, 74755
  %12 = trunc nuw nsw i64 %4 to i32
  %13 = call i32 @both(ptr nonnull @main.b, i32 %12, i32 %11)
  %14 = mul i64 %5, 31
  %15 = sext i32 %8 to i64
  %16 = add i64 %14, %15
  %17 = add i64 %16, %10
  %18 = zext i32 %13 to i64
  %19 = add i64 %17, %18
  %20 = icmp eq i64 %4, 0
  br i1 %20, label %21, label %25
21:                                               
  %22 = phi i64 [ %19, %3 ], [ %41, %25 ]
  %23 = add nuw nsw i64 %4, 1
  %24 = icmp eq i64 %23, 40
  br i1 %24, label %1, label %3
25:                                               
  %26 = phi i64 [ %42, %25 ], [ 0, %3 ]
  %27 = phi i64 [ %41, %25 ], [ %19, %3 ]
  %28 = mul i64 %27, 31
  %29 = getelementptr inbounds nuw [4 x i8], ptr @main.f, i64 %26
  %30 = load float, ptr %29, align 4
  %31 = fmul float %30, 1.638400e+04
  %32 = fptosi float %31 to i64
  %33 = add i64 %28, %32
  %34 = getelementptr inbounds nuw [4 x i8], ptr @main.w, i64 %26
  %35 = load i32, ptr %34, align 4
  %36 = zext i32 %35 to i64
  %37 = add i64 %33, %36
  %38 = getelementptr inbounds nuw i8, ptr @main.b, i64 %26
  %39 = load i8, ptr %38, align 1
  %40 = zext i8 %39 to i64
  %41 = add i64 %37, %40
  %42 = add nuw nsw i64 %26, 1
  %43 = icmp eq i64 %42, %4
  br i1 %43, label %21, label %25
}
declare i32 @printf(ptr readonly captures(none), ...)
