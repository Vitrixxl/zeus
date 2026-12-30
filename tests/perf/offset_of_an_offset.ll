; What is read after a loop comes from the next value of its counters: one constant for each, not one after the other. zlib's inflate_fast. Prints
; 6310657284829395699.
target triple = "x86_64-pc-linux-gnu"
@.str = private unnamed_addr constant [47 x i8] c"abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJ\00", align 1
@.str.1 = private unnamed_addr constant [5 x i8] c"%lu\0A\00", align 1
define nonnull ptr @copy3(ptr nofree writeonly captures(ret: address, provenance) %0, ptr nofree readonly captures(none) %1, i32 %2, ptr nofree writeonly captures(none) %3) {
  br label %5
5:                                                
  %6 = phi i32 [ %2, %4 ], [ %18, %5 ]
  %7 = phi ptr [ %1, %4 ], [ %17, %5 ]
  %8 = phi ptr [ %0, %4 ], [ %16, %5 ]
  %9 = load i8, ptr %7, align 1
  store i8 %9, ptr %8, align 1
  %10 = getelementptr inbounds nuw i8, ptr %7, i64 1
  %11 = load i8, ptr %10, align 1
  %12 = getelementptr inbounds nuw i8, ptr %8, i64 1
  store i8 %11, ptr %12, align 1
  %13 = getelementptr inbounds nuw i8, ptr %7, i64 2
  %14 = load i8, ptr %13, align 1
  %15 = getelementptr inbounds nuw i8, ptr %8, i64 2
  store i8 %14, ptr %15, align 1
  %16 = getelementptr inbounds nuw i8, ptr %8, i64 3
  %17 = getelementptr inbounds nuw i8, ptr %7, i64 3
  %18 = add i32 %6, -3
  %19 = add i32 %6, -6
  %20 = icmp ult i32 %19, 1000
  br i1 %20, label %5, label %21
21:                                               
  %22 = add i32 %6, 3
  store i32 %22, ptr %3, align 4
  %23 = getelementptr inbounds i8, ptr %8, i64 -1
  ret ptr %23
}
define i32 @main() {
  %1 = alloca [80 x i8], align 16
  %2 = alloca i32, align 4
  %3 = ptrtoint ptr %1 to i64
  br label %6
4:                                                
  %5 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str.1, i64 %28)
  ret i32 0
6:                                                
  %7 = phi i64 [ 0, %0 ], [ %28, %18 ]
  %8 = phi i32 [ 3, %0 ], [ %19, %18 ]
  call void @llvm.memset.p0.i64(ptr nonnull align 16 dereferenceable(80) %1, i8 120, i64 80, i1 false)
  %9 = call ptr @copy3(ptr nonnull %1, ptr nonnull @.str, i32 %8, ptr nonnull %2)
  %10 = mul i64 %7, 31
  %11 = ptrtoint ptr %9 to i64
  %12 = sub i64 %11, %3
  %13 = mul nsw i64 %12, 7
  %14 = load i32, ptr %2, align 4
  %15 = zext i32 %14 to i64
  %16 = add i64 %10, %15
  %17 = add i64 %16, %13
  br label %21
18:                                               
  %19 = add nuw nsw i32 %8, 1
  %20 = icmp eq i32 %19, 40
  br i1 %20, label %4, label %6
21:                                               
  %22 = phi i64 [ 0, %6 ], [ %29, %21 ]
  %23 = phi i64 [ %17, %6 ], [ %28, %21 ]
  %24 = mul i64 %23, 31
  %25 = getelementptr inbounds nuw i8, ptr %1, i64 %22
  %26 = load i8, ptr %25, align 1
  %27 = sext i8 %26 to i64
  %28 = add i64 %24, %27
  %29 = add nuw nsw i64 %22, 1
  %30 = icmp eq i64 %29, 64
  br i1 %30, label %18, label %21
}
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg)
declare i32 @printf(ptr readonly captures(none), ...)
