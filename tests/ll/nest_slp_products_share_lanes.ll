; Two groups of products of one sum use the same extended numbers: once the first group is a vector, the second one must ask again what they are. Prints
; -9878.
target triple = "x86_64-pc-linux-gnu"
@a = global [8 x i16] zeroinitializer, align 16
@b = global [16 x i16] zeroinitializer, align 16
@c = global [8 x i16] zeroinitializer, align 16
@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1
define range(i64 -17179344896, 17179869185) i64 @f(ptr noalias nofree readonly captures(none) %0, ptr noalias nofree readonly captures(none) %1, ptr noalias nofree readonly captures(none) %2) {
  %4 = load i16, ptr %0, align 2
  %5 = sext i16 %4 to i32
  %6 = load i16, ptr %1, align 2
  %7 = sext i16 %6 to i32
  %8 = mul nsw i32 %7, %5
  %9 = sext i32 %8 to i64
  %10 = getelementptr inbounds nuw i8, ptr %0, i64 2
  %11 = load i16, ptr %10, align 2
  %12 = sext i16 %11 to i32
  %13 = getelementptr inbounds nuw i8, ptr %1, i64 2
  %14 = load i16, ptr %13, align 2
  %15 = sext i16 %14 to i32
  %16 = mul nsw i32 %15, %12
  %17 = sext i32 %16 to i64
  %18 = add nsw i64 %17, %9
  %19 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %20 = load i16, ptr %19, align 2
  %21 = sext i16 %20 to i32
  %22 = getelementptr inbounds nuw i8, ptr %1, i64 4
  %23 = load i16, ptr %22, align 2
  %24 = sext i16 %23 to i32
  %25 = mul nsw i32 %24, %21
  %26 = sext i32 %25 to i64
  %27 = add nsw i64 %18, %26
  %28 = getelementptr inbounds nuw i8, ptr %0, i64 6
  %29 = load i16, ptr %28, align 2
  %30 = sext i16 %29 to i32
  %31 = getelementptr inbounds nuw i8, ptr %1, i64 6
  %32 = load i16, ptr %31, align 2
  %33 = sext i16 %32 to i32
  %34 = mul nsw i32 %33, %30
  %35 = sext i32 %34 to i64
  %36 = add nsw i64 %27, %35
  %37 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %38 = load i16, ptr %37, align 2
  %39 = sext i16 %38 to i64
  %40 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %41 = load i16, ptr %40, align 2
  %42 = sext i16 %41 to i64
  %43 = mul nsw i64 %42, %39
  %44 = add nsw i64 %36, %43
  %45 = getelementptr inbounds nuw i8, ptr %0, i64 10
  %46 = load i16, ptr %45, align 2
  %47 = sext i16 %46 to i64
  %48 = getelementptr inbounds nuw i8, ptr %1, i64 10
  %49 = load i16, ptr %48, align 2
  %50 = sext i16 %49 to i64
  %51 = mul nsw i64 %50, %47
  %52 = add nsw i64 %44, %51
  %53 = getelementptr inbounds nuw i8, ptr %0, i64 12
  %54 = load i16, ptr %53, align 2
  %55 = sext i16 %54 to i64
  %56 = getelementptr inbounds nuw i8, ptr %1, i64 12
  %57 = load i16, ptr %56, align 2
  %58 = sext i16 %57 to i64
  %59 = mul nsw i64 %58, %55
  %60 = add nsw i64 %52, %59
  %61 = getelementptr inbounds nuw i8, ptr %0, i64 14
  %62 = load i16, ptr %61, align 2
  %63 = sext i16 %62 to i64
  %64 = getelementptr inbounds nuw i8, ptr %1, i64 14
  %65 = load i16, ptr %64, align 2
  %66 = sext i16 %65 to i64
  %67 = mul nsw i64 %66, %63
  %68 = add nsw i64 %60, %67
  %69 = load i16, ptr %2, align 2
  %70 = sext i16 %69 to i64
  %71 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %72 = load i16, ptr %71, align 2
  %73 = sext i16 %72 to i64
  %74 = mul nsw i64 %73, %70
  %75 = add nsw i64 %68, %74
  %76 = getelementptr inbounds nuw i8, ptr %2, i64 2
  %77 = load i16, ptr %76, align 2
  %78 = sext i16 %77 to i64
  %79 = getelementptr inbounds nuw i8, ptr %1, i64 18
  %80 = load i16, ptr %79, align 2
  %81 = sext i16 %80 to i64
  %82 = mul nsw i64 %81, %78
  %83 = add nsw i64 %75, %82
  %84 = getelementptr inbounds nuw i8, ptr %2, i64 4
  %85 = load i16, ptr %84, align 2
  %86 = sext i16 %85 to i64
  %87 = getelementptr inbounds nuw i8, ptr %1, i64 20
  %88 = load i16, ptr %87, align 2
  %89 = sext i16 %88 to i64
  %90 = mul nsw i64 %89, %86
  %91 = add nsw i64 %83, %90
  %92 = getelementptr inbounds nuw i8, ptr %2, i64 6
  %93 = load i16, ptr %92, align 2
  %94 = sext i16 %93 to i64
  %95 = getelementptr inbounds nuw i8, ptr %1, i64 22
  %96 = load i16, ptr %95, align 2
  %97 = sext i16 %96 to i64
  %98 = mul nsw i64 %97, %94
  %99 = add nsw i64 %91, %98
  %100 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %101 = load i16, ptr %100, align 2
  %102 = sext i16 %101 to i32
  %103 = mul nsw i32 %102, %30
  %104 = sext i32 %103 to i64
  %105 = add nsw i64 %99, %104
  %106 = getelementptr inbounds nuw i8, ptr %1, i64 26
  %107 = load i16, ptr %106, align 2
  %108 = sext i16 %107 to i32
  %109 = mul nsw i32 %108, %21
  %110 = sext i32 %109 to i64
  %111 = add nsw i64 %105, %110
  %112 = getelementptr inbounds nuw i8, ptr %1, i64 28
  %113 = load i16, ptr %112, align 2
  %114 = sext i16 %113 to i32
  %115 = mul nsw i32 %114, %12
  %116 = sext i32 %115 to i64
  %117 = add nsw i64 %111, %116
  %118 = getelementptr inbounds nuw i8, ptr %1, i64 30
  %119 = load i16, ptr %118, align 2
  %120 = sext i16 %119 to i32
  %121 = mul nsw i32 %120, %5
  %122 = sext i32 %121 to i64
  %123 = add nsw i64 %117, %122
  ret i64 %123
}
define i32 @main() {
  br label %4
1:                                                
  %2 = call i64 @f(ptr nonnull @a, ptr nonnull @b, ptr nonnull @c)
  %3 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %2)
  ret i32 0
4:                                                
  %5 = phi i64 [ 0, %0 ], [ %18, %4 ]
  %6 = trunc i64 %5 to i16
  %7 = add nuw nsw i16 %6, 100
  %8 = getelementptr inbounds nuw [2 x i8], ptr @a, i64 %5
  store i16 %7, ptr %8, align 2
  %9 = mul nuw nsw i16 %6, 3
  %10 = add nsw i16 %9, -7
  %11 = getelementptr inbounds nuw [2 x i8], ptr @b, i64 %5
  store i16 %10, ptr %11, align 2
  %12 = sub nuw nsw i16 1000, %6
  %13 = getelementptr inbounds nuw [2 x i8], ptr @c, i64 %5
  store i16 %12, ptr %13, align 2
  %14 = mul nuw nsw i64 %5, %5
  %15 = trunc i64 %14 to i16
  %16 = add nsw i16 %15, -9
  %17 = getelementptr inbounds nuw i8, ptr %11, i64 16
  store i16 %16, ptr %17, align 2
  %18 = add nuw nsw i64 %5, 1
  %19 = icmp eq i64 %18, 8
  br i1 %19, label %1, label %4
}
declare i32 @printf(ptr readonly captures(none), ...)
