; The test reads the counter after a step that is not a constant: one counter, that starts one step early, does for the store and for the test. Prints
; 1028.
target triple = "x86_64-pc-linux-gnu"
@main.f = internal global [8193 x i8] zeroinitializer, align 16
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1
define i32 @sieve(ptr nofree captures(none) %0, i32 %1) {
  %3 = icmp slt i32 %1, 2
  br i1 %3, label %7, label %4
4:                                                
  %5 = add nuw i32 %1, 1
  %6 = zext i32 %5 to i64
  br label %9
7:                                                
  %8 = phi i32 [ 0, %2 ], [ %29, %28 ]
  ret i32 %8
9:                                                
  %10 = phi i64 [ 2, %4 ], [ %30, %28 ]
  %11 = phi i64 [ 4, %4 ], [ %31, %28 ]
  %12 = phi i32 [ 0, %4 ], [ %29, %28 ]
  %13 = getelementptr inbounds nuw i8, ptr %0, i64 %10
  %14 = load i8, ptr %13, align 1
  %15 = icmp eq i8 %14, 0
  br i1 %15, label %28, label %16
16:                                               
  %17 = trunc i64 %10 to i32
  %18 = shl i32 %17, 1
  %19 = icmp sgt i32 %18, %1
  br i1 %19, label %20, label %22
20:                                               
  %21 = add nsw i32 %12, 1
  br label %28
22:                                               
  %23 = phi i64 [ %25, %22 ], [ %11, %16 ]
  %24 = getelementptr inbounds nuw i8, ptr %0, i64 %23
  store i8 0, ptr %24, align 1
  %25 = add nuw nsw i64 %23, %10
  %26 = trunc nuw i64 %25 to i32
  %27 = icmp slt i32 %1, %26
  br i1 %27, label %20, label %22
28:                                               
  %29 = phi i32 [ %21, %20 ], [ %12, %9 ]
  %30 = add nuw nsw i64 %10, 1
  %31 = add nuw nsw i64 %11, 2
  %32 = icmp eq i64 %30, %6
  br i1 %32, label %7, label %9
}
define i32 @main() {
  call void @llvm.memset.p0.i64(ptr nonnull align 16 dereferenceable(8193) @main.f, i8 1, i64 8193, i1 false)
  %1 = call i32 @sieve(ptr nonnull @main.f, i32 8192)
  %2 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i32 %1)
  ret i32 0
}
declare i32 @printf(ptr readonly captures(none), ...)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg)
