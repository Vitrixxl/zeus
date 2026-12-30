; What a turn computes serves in the next two (jpeg's chroma), and the count goes down to zero in 32 bits, from `n - 2` with `n != 2` for all proof: vectors all the same. Prints
; 2119634318.
target triple = "x86_64-pc-linux-gnu"
@main.a = internal global [200 x i8] zeroinitializer, align 16
@main.b = internal global [200 x i8] zeroinitializer, align 16
@main.o = internal global [400 x i8] zeroinitializer, align 16
@.str = private unnamed_addr constant [4 x i8] c"%u\0A\00", align 1
define void @up(ptr noalias nofree readonly captures(none) %0, ptr noalias nofree readonly captures(none) %1, ptr noalias nofree writeonly captures(none) initializes((0, 2)) %2, i32 %3) {
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 1
  %6 = load i8, ptr %0, align 1
  %7 = zext i8 %6 to i32
  %8 = mul nuw nsw i32 %7, 3
  %9 = getelementptr inbounds nuw i8, ptr %1, i64 1
  %10 = load i8, ptr %1, align 1
  %11 = zext i8 %10 to i32
  %12 = add nuw nsw i32 %8, %11
  %13 = load i8, ptr %5, align 1
  %14 = zext i8 %13 to i32
  %15 = mul nuw nsw i32 %14, 3
  %16 = load i8, ptr %9, align 1
  %17 = zext i8 %16 to i32
  %18 = add nuw nsw i32 %15, %17
  %19 = shl nuw nsw i32 %12, 2
  %20 = add nuw nsw i32 %19, 8
  %21 = lshr i32 %20, 4
  %22 = trunc nuw i32 %21 to i8
  %23 = getelementptr inbounds nuw i8, ptr %2, i64 1
  store i8 %22, ptr %2, align 1
  %24 = mul nuw nsw i32 %12, 3
  %25 = add nuw nsw i32 %24, 7
  %26 = add nuw nsw i32 %25, %18
  %27 = lshr i32 %26, 4
  %28 = trunc nuw i32 %27 to i8
  store i8 %28, ptr %23, align 1
  %29 = add i32 %3, -2
  %30 = getelementptr inbounds nuw i8, ptr %2, i64 2
  %31 = icmp eq i32 %29, 0
  br i1 %31, label %35, label %32
32:                                               
  %33 = getelementptr inbounds nuw i8, ptr %1, i64 2
  %34 = getelementptr inbounds nuw i8, ptr %0, i64 2
  br label %50
35:                                               
  %36 = phi ptr [ %2, %4 ], [ %51, %50 ]
  %37 = phi i32 [ %18, %4 ], [ %65, %50 ]
  %38 = phi i32 [ %12, %4 ], [ %54, %50 ]
  %39 = phi ptr [ %30, %4 ], [ %77, %50 ]
  %40 = mul nuw nsw i32 %37, 3
  %41 = add nuw nsw i32 %38, 8
  %42 = add nuw nsw i32 %41, %40
  %43 = lshr i32 %42, 4
  %44 = trunc nuw i32 %43 to i8
  %45 = getelementptr inbounds nuw i8, ptr %36, i64 3
  store i8 %44, ptr %39, align 1
  %46 = shl nuw nsw i32 %37, 2
  %47 = add nuw nsw i32 %46, 4
  %48 = lshr i32 %47, 4
  %49 = trunc nuw i32 %48 to i8
  store i8 %49, ptr %45, align 1
  ret void
50:                                               
  %51 = phi ptr [ %77, %50 ], [ %30, %32 ]
  %52 = phi i32 [ %76, %50 ], [ %29, %32 ]
  %53 = phi i32 [ %54, %50 ], [ %12, %32 ]
  %54 = phi i32 [ %65, %50 ], [ %18, %32 ]
  %55 = phi ptr [ %58, %50 ], [ %34, %32 ]
  %56 = phi ptr [ %51, %50 ], [ %2, %32 ]
  %57 = phi ptr [ %62, %50 ], [ %33, %32 ]
  %58 = getelementptr inbounds nuw i8, ptr %55, i64 1
  %59 = load i8, ptr %55, align 1
  %60 = zext i8 %59 to i32
  %61 = mul nuw nsw i32 %60, 3
  %62 = getelementptr inbounds nuw i8, ptr %57, i64 1
  %63 = load i8, ptr %57, align 1
  %64 = zext i8 %63 to i32
  %65 = add nuw nsw i32 %61, %64
  %66 = mul nuw nsw i32 %54, 3
  %67 = add nuw nsw i32 %53, 8
  %68 = add nuw nsw i32 %67, %66
  %69 = lshr i32 %68, 4
  %70 = trunc nuw i32 %69 to i8
  %71 = getelementptr inbounds nuw i8, ptr %56, i64 3
  store i8 %70, ptr %51, align 1
  %72 = add nuw nsw i32 %66, 7
  %73 = add nuw nsw i32 %72, %65
  %74 = lshr i32 %73, 4
  %75 = trunc nuw i32 %74 to i8
  store i8 %75, ptr %71, align 1
  %76 = add i32 %52, -1
  %77 = getelementptr inbounds nuw i8, ptr %51, i64 2
  %78 = icmp eq i32 %76, 0
  br i1 %78, label %35, label %50
}
define i32 @main() {
  br label %1
1:                                                
  %2 = phi i64 [ 0, %0 ], [ %9, %1 ]
  %3 = trunc i64 %2 to i8
  %4 = mul i8 %3, 37
  %5 = getelementptr inbounds nuw i8, ptr @main.a, i64 %2
  store i8 %4, ptr %5, align 1
  %6 = mul nuw nsw i64 %2, %2
  %7 = trunc i64 %6 to i8
  %8 = getelementptr inbounds nuw i8, ptr @main.b, i64 %2
  store i8 %7, ptr %8, align 1
  %9 = add nuw nsw i64 %2, 1
  %10 = icmp eq i64 %9, 200
  br i1 %10, label %13, label %1
11:                                               
  %12 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i32 %28)
  ret i32 0
13:                                               
  %14 = phi i64 [ %19, %17 ], [ 4, %1 ]
  %15 = phi i32 [ %18, %17 ], [ 2, %1 ]
  %16 = phi i32 [ %28, %17 ], [ 0, %1 ]
  call void @up(ptr nonnull @main.a, ptr nonnull @main.b, ptr nonnull @main.o, i32 %15)
  br label %21
17:                                               
  %18 = add nuw nsw i32 %15, 1
  %19 = add nuw nsw i64 %14, 2
  %20 = icmp eq i32 %18, 200
  br i1 %20, label %11, label %13
21:                                               
  %22 = phi i64 [ 0, %13 ], [ %29, %21 ]
  %23 = phi i32 [ %16, %13 ], [ %28, %21 ]
  %24 = mul i32 %23, 31
  %25 = getelementptr inbounds nuw i8, ptr @main.o, i64 %22
  %26 = load i8, ptr %25, align 1
  %27 = zext i8 %26 to i32
  %28 = add i32 %24, %27
  %29 = add nuw nsw i64 %22, 1
  %30 = icmp eq i64 %29, %14
  br i1 %30, label %17, label %21
}
declare i32 @printf(ptr readonly captures(none), ...)
