; Products of 16-bit numbers in a sum of 64 bits: pmaddwd, eight at once. Prints
; -31200000.
target triple = "x86_64-pc-linux-gnu"
@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1
define range(i64 -17179344896, 17179869185) i64 @corr(ptr nofree readonly captures(none) %0, ptr nofree readonly captures(none) %1) {
  %3 = load i16, ptr %0, align 2
  %4 = sext i16 %3 to i64
  %5 = load i16, ptr %1, align 2
  %6 = sext i16 %5 to i64
  %7 = mul nsw i64 %6, %4
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 2
  %9 = load i16, ptr %8, align 2
  %10 = sext i16 %9 to i64
  %11 = getelementptr inbounds nuw i8, ptr %1, i64 2
  %12 = load i16, ptr %11, align 2
  %13 = sext i16 %12 to i64
  %14 = mul nsw i64 %13, %10
  %15 = add nsw i64 %14, %7
  %16 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %17 = load i16, ptr %16, align 2
  %18 = sext i16 %17 to i64
  %19 = getelementptr inbounds nuw i8, ptr %1, i64 4
  %20 = load i16, ptr %19, align 2
  %21 = sext i16 %20 to i64
  %22 = mul nsw i64 %21, %18
  %23 = add nsw i64 %15, %22
  %24 = getelementptr inbounds nuw i8, ptr %0, i64 6
  %25 = load i16, ptr %24, align 2
  %26 = sext i16 %25 to i64
  %27 = getelementptr inbounds nuw i8, ptr %1, i64 6
  %28 = load i16, ptr %27, align 2
  %29 = sext i16 %28 to i64
  %30 = mul nsw i64 %29, %26
  %31 = add nsw i64 %23, %30
  %32 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %33 = load i16, ptr %32, align 2
  %34 = sext i16 %33 to i64
  %35 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %36 = load i16, ptr %35, align 2
  %37 = sext i16 %36 to i64
  %38 = mul nsw i64 %37, %34
  %39 = add nsw i64 %31, %38
  %40 = getelementptr inbounds nuw i8, ptr %0, i64 10
  %41 = load i16, ptr %40, align 2
  %42 = sext i16 %41 to i64
  %43 = getelementptr inbounds nuw i8, ptr %1, i64 10
  %44 = load i16, ptr %43, align 2
  %45 = sext i16 %44 to i64
  %46 = mul nsw i64 %45, %42
  %47 = add nsw i64 %39, %46
  %48 = getelementptr inbounds nuw i8, ptr %0, i64 12
  %49 = load i16, ptr %48, align 2
  %50 = sext i16 %49 to i64
  %51 = getelementptr inbounds nuw i8, ptr %1, i64 12
  %52 = load i16, ptr %51, align 2
  %53 = sext i16 %52 to i64
  %54 = mul nsw i64 %53, %50
  %55 = add nsw i64 %47, %54
  %56 = getelementptr inbounds nuw i8, ptr %0, i64 14
  %57 = load i16, ptr %56, align 2
  %58 = sext i16 %57 to i64
  %59 = getelementptr inbounds nuw i8, ptr %1, i64 14
  %60 = load i16, ptr %59, align 2
  %61 = sext i16 %60 to i64
  %62 = mul nsw i64 %61, %58
  %63 = add nsw i64 %55, %62
  %64 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %65 = load i16, ptr %64, align 2
  %66 = sext i16 %65 to i64
  %67 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %68 = load i16, ptr %67, align 2
  %69 = sext i16 %68 to i64
  %70 = mul nsw i64 %69, %66
  %71 = add nsw i64 %63, %70
  %72 = getelementptr inbounds nuw i8, ptr %0, i64 18
  %73 = load i16, ptr %72, align 2
  %74 = sext i16 %73 to i64
  %75 = getelementptr inbounds nuw i8, ptr %1, i64 18
  %76 = load i16, ptr %75, align 2
  %77 = sext i16 %76 to i64
  %78 = mul nsw i64 %77, %74
  %79 = add nsw i64 %71, %78
  %80 = getelementptr inbounds nuw i8, ptr %0, i64 20
  %81 = load i16, ptr %80, align 2
  %82 = sext i16 %81 to i64
  %83 = getelementptr inbounds nuw i8, ptr %1, i64 20
  %84 = load i16, ptr %83, align 2
  %85 = sext i16 %84 to i64
  %86 = mul nsw i64 %85, %82
  %87 = add nsw i64 %79, %86
  %88 = getelementptr inbounds nuw i8, ptr %0, i64 22
  %89 = load i16, ptr %88, align 2
  %90 = sext i16 %89 to i64
  %91 = getelementptr inbounds nuw i8, ptr %1, i64 22
  %92 = load i16, ptr %91, align 2
  %93 = sext i16 %92 to i64
  %94 = mul nsw i64 %93, %90
  %95 = add nsw i64 %87, %94
  %96 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %97 = load i16, ptr %96, align 2
  %98 = sext i16 %97 to i64
  %99 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %100 = load i16, ptr %99, align 2
  %101 = sext i16 %100 to i64
  %102 = mul nsw i64 %101, %98
  %103 = add nsw i64 %95, %102
  %104 = getelementptr inbounds nuw i8, ptr %0, i64 26
  %105 = load i16, ptr %104, align 2
  %106 = sext i16 %105 to i64
  %107 = getelementptr inbounds nuw i8, ptr %1, i64 26
  %108 = load i16, ptr %107, align 2
  %109 = sext i16 %108 to i64
  %110 = mul nsw i64 %109, %106
  %111 = add nsw i64 %103, %110
  %112 = getelementptr inbounds nuw i8, ptr %0, i64 28
  %113 = load i16, ptr %112, align 2
  %114 = sext i16 %113 to i64
  %115 = getelementptr inbounds nuw i8, ptr %1, i64 28
  %116 = load i16, ptr %115, align 2
  %117 = sext i16 %116 to i64
  %118 = mul nsw i64 %117, %114
  %119 = add nsw i64 %111, %118
  %120 = getelementptr inbounds nuw i8, ptr %0, i64 30
  %121 = load i16, ptr %120, align 2
  %122 = sext i16 %121 to i64
  %123 = getelementptr inbounds nuw i8, ptr %1, i64 30
  %124 = load i16, ptr %123, align 2
  %125 = sext i16 %124 to i64
  %126 = mul nsw i64 %125, %122
  %127 = add nsw i64 %119, %126
  ret i64 %127
}
define i32 @main() {
  %1 = alloca [16 x i16], align 16
  %2 = alloca [16 x i16], align 16
  br label %6
3:                                                
  %4 = call i64 @corr(ptr nonnull %1, ptr nonnull %2)
  %5 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %4)
  ret i32 0
6:                                                
  %7 = phi i64 [ 0, %0 ], [ %15, %6 ]
  %8 = trunc i64 %7 to i16
  %9 = mul nuw i16 %8, 1000
  %10 = add nsw i16 %9, -9000
  %11 = getelementptr inbounds nuw [2 x i8], ptr %1, i64 %7
  store i16 %10, ptr %11, align 2
  %12 = mul nsw i16 %8, -90
  %13 = add nsw i16 %12, 700
  %14 = getelementptr inbounds nuw [2 x i8], ptr %2, i64 %7
  store i16 %13, ptr %14, align 2
  %15 = add nuw nsw i64 %7, 1
  %16 = icmp eq i64 %15, 16
  br i1 %16, label %3, label %6
}
declare i32 @printf(ptr readonly captures(none), ...)
