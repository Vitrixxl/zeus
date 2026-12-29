; nest: sums of products of 16-bit numbers by pmaddwd, in 64 and in 32 bits. Two times -32768 * -32768 is 2^31, one too many for 32 bits. Prints
; 9663643653 5 / -9663414267 262149 / 2502464350 -1047401709.
target triple = "x86_64-pc-linux-gnu"
@main.a = internal global [16 x i16] zeroinitializer, align 16
@main.b = internal global [16 x i16] zeroinitializer, align 16
@.str = private unnamed_addr constant [8 x i8] c"%ld %d\0A\00", align 1
define i64 @corr(ptr nofree readonly captures(none) %0, ptr nofree readonly captures(none) %1, i64 %2) {
  %4 = load i16, ptr %0, align 2
  %5 = sext i16 %4 to i64
  %6 = load i16, ptr %1, align 2
  %7 = sext i16 %6 to i64
  %8 = mul nsw i64 %7, %5
  %9 = add nsw i64 %8, %2
  %10 = getelementptr inbounds nuw i8, ptr %0, i64 2
  %11 = load i16, ptr %10, align 2
  %12 = sext i16 %11 to i64
  %13 = getelementptr inbounds nuw i8, ptr %1, i64 2
  %14 = load i16, ptr %13, align 2
  %15 = sext i16 %14 to i64
  %16 = mul nsw i64 %15, %12
  %17 = add nsw i64 %9, %16
  %18 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %19 = load i16, ptr %18, align 2
  %20 = sext i16 %19 to i64
  %21 = getelementptr inbounds nuw i8, ptr %1, i64 4
  %22 = load i16, ptr %21, align 2
  %23 = sext i16 %22 to i64
  %24 = mul nsw i64 %23, %20
  %25 = add nsw i64 %17, %24
  %26 = getelementptr inbounds nuw i8, ptr %0, i64 6
  %27 = load i16, ptr %26, align 2
  %28 = sext i16 %27 to i64
  %29 = getelementptr inbounds nuw i8, ptr %1, i64 6
  %30 = load i16, ptr %29, align 2
  %31 = sext i16 %30 to i64
  %32 = mul nsw i64 %31, %28
  %33 = add nsw i64 %25, %32
  %34 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %35 = load i16, ptr %34, align 2
  %36 = sext i16 %35 to i64
  %37 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %38 = load i16, ptr %37, align 2
  %39 = sext i16 %38 to i64
  %40 = mul nsw i64 %39, %36
  %41 = add nsw i64 %33, %40
  %42 = getelementptr inbounds nuw i8, ptr %0, i64 10
  %43 = load i16, ptr %42, align 2
  %44 = sext i16 %43 to i64
  %45 = getelementptr inbounds nuw i8, ptr %1, i64 10
  %46 = load i16, ptr %45, align 2
  %47 = sext i16 %46 to i64
  %48 = mul nsw i64 %47, %44
  %49 = add nsw i64 %41, %48
  %50 = getelementptr inbounds nuw i8, ptr %0, i64 12
  %51 = load i16, ptr %50, align 2
  %52 = sext i16 %51 to i64
  %53 = getelementptr inbounds nuw i8, ptr %1, i64 12
  %54 = load i16, ptr %53, align 2
  %55 = sext i16 %54 to i64
  %56 = mul nsw i64 %55, %52
  %57 = add nsw i64 %49, %56
  %58 = getelementptr inbounds nuw i8, ptr %0, i64 14
  %59 = load i16, ptr %58, align 2
  %60 = sext i16 %59 to i64
  %61 = getelementptr inbounds nuw i8, ptr %1, i64 14
  %62 = load i16, ptr %61, align 2
  %63 = sext i16 %62 to i64
  %64 = mul nsw i64 %63, %60
  %65 = add nsw i64 %57, %64
  %66 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %67 = load i16, ptr %66, align 2
  %68 = sext i16 %67 to i64
  %69 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %70 = load i16, ptr %69, align 2
  %71 = sext i16 %70 to i64
  %72 = mul nsw i64 %71, %68
  %73 = add nsw i64 %65, %72
  %74 = getelementptr inbounds nuw i8, ptr %0, i64 18
  %75 = load i16, ptr %74, align 2
  %76 = sext i16 %75 to i64
  %77 = add nsw i64 %73, %76
  ret i64 %77
}
define i32 @fir(ptr nofree readonly captures(none) %0, ptr nofree readonly captures(none) %1, i32 %2) {
  %4 = load i16, ptr %0, align 2
  %5 = sext i16 %4 to i32
  %6 = getelementptr inbounds nuw i8, ptr %1, i64 14
  %7 = load i16, ptr %6, align 2
  %8 = sext i16 %7 to i32
  %9 = mul nsw i32 %8, %5
  %10 = add i32 %9, %2
  %11 = getelementptr inbounds nuw i8, ptr %1, i64 12
  %12 = load i16, ptr %11, align 2
  %13 = sext i16 %12 to i32
  %14 = getelementptr inbounds nuw i8, ptr %0, i64 2
  %15 = load i16, ptr %14, align 2
  %16 = sext i16 %15 to i32
  %17 = mul nsw i32 %16, %13
  %18 = add i32 %10, %17
  %19 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %20 = load i16, ptr %19, align 2
  %21 = sext i16 %20 to i32
  %22 = getelementptr inbounds nuw i8, ptr %1, i64 10
  %23 = load i16, ptr %22, align 2
  %24 = sext i16 %23 to i32
  %25 = mul nsw i32 %24, %21
  %26 = add i32 %18, %25
  %27 = getelementptr inbounds nuw i8, ptr %0, i64 6
  %28 = load i16, ptr %27, align 2
  %29 = sext i16 %28 to i32
  %30 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %31 = load i16, ptr %30, align 2
  %32 = sext i16 %31 to i32
  %33 = mul nsw i32 %32, %29
  %34 = add i32 %26, %33
  %35 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %36 = load i16, ptr %35, align 2
  %37 = sext i16 %36 to i32
  %38 = getelementptr inbounds nuw i8, ptr %1, i64 6
  %39 = load i16, ptr %38, align 2
  %40 = sext i16 %39 to i32
  %41 = mul nsw i32 %40, %37
  %42 = add i32 %34, %41
  %43 = getelementptr inbounds nuw i8, ptr %0, i64 10
  %44 = load i16, ptr %43, align 2
  %45 = sext i16 %44 to i32
  %46 = getelementptr inbounds nuw i8, ptr %1, i64 4
  %47 = load i16, ptr %46, align 2
  %48 = sext i16 %47 to i32
  %49 = mul nsw i32 %48, %45
  %50 = add i32 %42, %49
  %51 = getelementptr inbounds nuw i8, ptr %1, i64 2
  %52 = load i16, ptr %51, align 2
  %53 = sext i16 %52 to i32
  %54 = getelementptr inbounds nuw i8, ptr %0, i64 12
  %55 = load i16, ptr %54, align 2
  %56 = sext i16 %55 to i32
  %57 = mul nsw i32 %56, %53
  %58 = add i32 %50, %57
  %59 = getelementptr inbounds nuw i8, ptr %0, i64 14
  %60 = load i16, ptr %59, align 2
  %61 = sext i16 %60 to i32
  %62 = load i16, ptr %1, align 2
  %63 = sext i16 %62 to i32
  %64 = mul nsw i32 %63, %61
  %65 = add i32 %58, %64
  ret i32 %65
}
define i32 @main() {
  br label %5
1:                                                
  %2 = call i64 @corr(ptr nonnull @main.a, ptr nonnull @main.b, i64 5)
  %3 = call i32 @fir(ptr nonnull @main.a, ptr nonnull @main.b, i32 5)
  %4 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %2, i32 %3)
  br label %15
5:                                                
  %6 = phi i64 [ 0, %0 ], [ %9, %5 ]
  %7 = getelementptr inbounds nuw [2 x i8], ptr @main.b, i64 %6
  store i16 -32768, ptr %7, align 2
  %8 = getelementptr inbounds nuw [2 x i8], ptr @main.a, i64 %6
  store i16 -32768, ptr %8, align 2
  %9 = add nuw nsw i64 %6, 1
  %10 = icmp eq i64 %9, 16
  br i1 %10, label %1, label %5
11:                                               
  %12 = call i64 @corr(ptr nonnull @main.a, ptr nonnull @main.b, i64 5)
  %13 = call i32 @fir(ptr nonnull @main.a, ptr nonnull @main.b, i32 5)
  %14 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %12, i32 %13)
  br label %24
15:                                               
  %16 = phi i64 [ 0, %1 ], [ %18, %15 ]
  %17 = getelementptr inbounds nuw [2 x i8], ptr @main.b, i64 %16
  store i16 32767, ptr %17, align 2
  %18 = add nuw nsw i64 %16, 1
  %19 = icmp eq i64 %18, 16
  br i1 %19, label %11, label %15
20:                                               
  %21 = call i64 @corr(ptr nonnull @main.a, ptr nonnull @main.b, i64 -5)
  %22 = call i32 @fir(ptr nonnull @main.a, ptr nonnull @main.b, i32 -5)
  %23 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %21, i32 %22)
  ret i32 0
24:                                               
  %25 = phi i64 [ 0, %11 ], [ %33, %24 ]
  %26 = trunc i64 %25 to i16
  %27 = mul i16 %26, 7919
  %28 = xor i16 %27, -32768
  %29 = getelementptr inbounds nuw [2 x i8], ptr @main.a, i64 %25
  store i16 %28, ptr %29, align 2
  %30 = mul i16 %26, 5003
  %31 = xor i16 %30, -32768
  %32 = getelementptr inbounds nuw [2 x i8], ptr @main.b, i64 %25
  store i16 %31, ptr %32, align 2
  %33 = add nuw nsw i64 %25, 1
  %34 = icmp eq i64 %33, 16
  br i1 %34, label %20, label %24
}
declare i32 @printf(ptr readonly captures(none), ...)
