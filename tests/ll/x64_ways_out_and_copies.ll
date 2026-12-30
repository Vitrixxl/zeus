; Loops that are left from several places, with the counter as it was, one more or one less (x64: `isel/exits.rs`, `steps.rs`); copies, moves that overlap and comparisons of 0 to 400 bytes,
; with values alive across them (legal: `copies.rs`). Prints a checksum. (Made from C by clang -O1.)
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@main.a = internal global [1024 x i8] zeroinitializer, align 16
@main.t = internal global [256 x i8] zeroinitializer, align 16
@main.m = internal global [1024 x i8] zeroinitializer, align 16
@main.e = internal global [1024 x i8] zeroinitializer, align 16
@main.w = internal global [256 x i32] zeroinitializer, align 16
@main.tmp = internal unnamed_addr global [1024 x i8] zeroinitializer, align 16
@.str = private unnamed_addr constant [5 x i8] c"%lx\0A\00", align 1
define dso_local i64 @find2(ptr nofree noundef readonly captures(none) %0, i64 noundef %1, ptr nofree noundef readonly captures(none) %2) {
  %4 = icmp sgt i64 %1, 1
  br i1 %4, label %5, label %25
5:                                                ; preds = %3, %21
  %6 = phi i64 [ %22, %21 ], [ 0, %3 ]
  %7 = getelementptr inbounds nuw i8, ptr %0, i64 %6
  %8 = load i8, ptr %7, align 1
  %9 = zext i8 %8 to i64
  %10 = getelementptr inbounds nuw i8, ptr %2, i64 %9
  %11 = load i8, ptr %10, align 1
  %12 = icmp eq i8 %11, 0
  br i1 %12, label %13, label %28
13:                                               ; preds = %5
  %14 = or disjoint i64 %6, 1
  %15 = getelementptr inbounds nuw i8, ptr %0, i64 %14
  %16 = load i8, ptr %15, align 1
  %17 = zext i8 %16 to i64
  %18 = getelementptr inbounds nuw i8, ptr %2, i64 %17
  %19 = load i8, ptr %18, align 1
  %20 = icmp eq i8 %19, 0
  br i1 %20, label %21, label %28
21:                                               ; preds = %13
  %22 = add nuw nsw i64 %6, 2
  %23 = or disjoint i64 %22, 1
  %24 = icmp slt i64 %23, %1
  br i1 %24, label %5, label %25
25:                                               ; preds = %21, %3
  %26 = phi i64 [ 0, %3 ], [ %22, %21 ]
  %27 = sub nsw i64 0, %26
  br label %28
28:                                               ; preds = %13, %5, %25
  %29 = phi i64 [ %27, %25 ], [ %6, %5 ], [ %14, %13 ]
  ret i64 %29
}
declare void @llvm.lifetime.start.p0(ptr captures(none))
declare void @llvm.lifetime.end.p0(ptr captures(none))
define dso_local ptr @skip(ptr nofree noundef readonly captures(address, ret: address, provenance) %0, ptr nofree noundef readnone captures(address) %1) {
  %3 = ptrtoint ptr %0 to i64
  %4 = ptrtoint ptr %1 to i64
  %5 = sub i64 %4, %3
  %6 = getelementptr i8, ptr %0, i64 %5
  %7 = icmp eq ptr %0, %1
  br i1 %7, label %10, label %12
8:                                                ; preds = %12
  %9 = icmp eq ptr %15, %1
  br i1 %9, label %10, label %12
10:                                               ; preds = %8, %2
  %11 = getelementptr inbounds i8, ptr %6, i64 -1
  br label %24
12:                                               ; preds = %2, %8
  %13 = phi ptr [ %21, %8 ], [ undef, %2 ]
  %14 = phi ptr [ %15, %8 ], [ %0, %2 ]
  %15 = getelementptr inbounds nuw i8, ptr %14, i64 1
  %16 = load i8, ptr %14, align 1
  %17 = icmp ult i8 %16, 32
  %18 = icmp eq i8 %16, -1
  %19 = getelementptr inbounds i8, ptr %14, i64 -1
  %20 = select i1 %18, ptr %19, ptr %13
  %21 = select i1 %17, ptr %15, ptr %20
  %22 = add i8 %16, -32
  %23 = icmp ult i8 %22, -33
  br i1 %23, label %8, label %24
24:                                               ; preds = %12, %10
  %25 = phi ptr [ %11, %10 ], [ %21, %12 ]
  ret ptr %25
}
define dso_local i32 @back(ptr nofree noundef readonly captures(none) %0, i32 noundef %1, i32 noundef %2) {
  %4 = icmp sgt i32 %1, 0
  br i1 %4, label %5, label %22
5:                                                ; preds = %3
  %6 = zext nneg i32 %1 to i64
  br label %10
7:                                                ; preds = %15
  %8 = trunc nuw i64 %12 to i32
  %9 = icmp sgt i32 %8, 0
  br i1 %9, label %10, label %20
10:                                               ; preds = %5, %7
  %11 = phi i64 [ %12, %7 ], [ %6, %5 ]
  %12 = add nsw i64 %11, -3
  %13 = trunc nuw i64 %11 to i32
  %14 = icmp slt i32 %13, 3
  br i1 %14, label %20, label %15
15:                                               ; preds = %10
  %16 = and i64 %12, 4294967295
  %17 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %16
  %18 = load i32, ptr %17, align 4
  %19 = icmp eq i32 %18, %2
  br i1 %19, label %26, label %7
20:                                               ; preds = %10, %7
  %21 = trunc i64 %12 to i32
  br label %22
22:                                               ; preds = %20, %3
  %23 = phi i32 [ %1, %3 ], [ %21, %20 ]
  %24 = mul nsw i32 %23, 10
  %25 = add nsw i32 %24, %1
  br label %28
26:                                               ; preds = %15
  %27 = trunc nuw i64 %11 to i32
  br label %28
28:                                               ; preds = %26, %22
  %29 = phi i32 [ %25, %22 ], [ %27, %26 ]
  ret i32 %29
}
define dso_local i64 @both(ptr nofree noundef readonly captures(none) %0, i64 noundef %1, ptr nofree noundef writeonly captures(none) %2) {
  %4 = icmp sgt i64 %1, 0
  br i1 %4, label %5, label %20
5:                                                ; preds = %3
  %6 = add nsw i64 %1, -1
  br label %7
7:                                                ; preds = %5, %17
  %8 = phi i64 [ %13, %17 ], [ 0, %5 ]
  %9 = phi i64 [ %18, %17 ], [ 0, %5 ]
  %10 = getelementptr inbounds nuw i8, ptr %0, i64 %9
  %11 = load i8, ptr %10, align 1
  %12 = zext i8 %11 to i64
  %13 = add nuw nsw i64 %8, %12
  %14 = icmp samesign ugt i64 %13, 1000
  br i1 %14, label %15, label %17
15:                                               ; preds = %7
  store i64 %9, ptr %2, align 8
  %16 = add nuw nsw i64 %9, 1
  br label %23
17:                                               ; preds = %7
  %18 = add nuw nsw i64 %9, 1
  %19 = icmp eq i64 %18, %1
  br i1 %19, label %20, label %7
20:                                               ; preds = %17, %3
  %21 = phi i64 [ -1, %3 ], [ %6, %17 ]
  %22 = phi i64 [ 0, %3 ], [ %13, %17 ]
  store i64 %21, ptr %2, align 8
  br label %23
23:                                               ; preds = %20, %15
  %24 = phi i64 [ %16, %15 ], [ %22, %20 ]
  ret i64 %24
}
define dso_local i64 @nest(ptr nofree noundef readonly captures(none) %0, i32 noundef %1) {
  %3 = icmp sgt i32 %1, 0
  br i1 %3, label %4, label %38
4:                                                ; preds = %2
  %5 = zext nneg i32 %1 to i64
  %6 = zext nneg i32 %1 to i64
  %7 = zext nneg i32 %1 to i64
  br label %8
8:                                                ; preds = %4, %23
  %9 = phi i64 [ 0, %4 ], [ %33, %23 ]
  %10 = phi i64 [ 0, %4 ], [ %32, %23 ]
  %11 = mul nuw nsw i64 %9, %5
  %12 = getelementptr inbounds i8, ptr %0, i64 %11
  br label %13
13:                                               ; preds = %8, %18
  %14 = phi i64 [ 0, %8 ], [ %19, %18 ]
  %15 = getelementptr inbounds i8, ptr %12, i64 %14
  %16 = load i8, ptr %15, align 1
  %17 = icmp ugt i8 %16, -6
  br i1 %17, label %21, label %18
18:                                               ; preds = %13
  %19 = add nuw nsw i64 %14, 1
  %20 = icmp eq i64 %19, %7
  br i1 %20, label %23, label %13
21:                                               ; preds = %13
  %22 = trunc nuw nsw i64 %14 to i32
  br label %23
23:                                               ; preds = %18, %21
  %24 = phi i32 [ %22, %21 ], [ %1, %18 ]
  %25 = mul nuw nsw i32 %24, 7
  %26 = zext nneg i32 %25 to i64
  %27 = add nuw nsw i64 %9, %26
  %28 = add nsw i64 %10, %27
  %29 = add nuw nsw i32 %24, 1
  %30 = zext nneg i32 %29 to i64
  %31 = select i1 %17, i64 %30, i64 0
  %32 = xor i64 %28, %31
  %33 = add nuw nsw i64 %9, 1
  %34 = icmp eq i64 %33, %6
  br i1 %34, label %35, label %8
35:                                               ; preds = %23
  %36 = zext nneg i32 %1 to i64
  %37 = add nsw i64 %32, %36
  br label %38
38:                                               ; preds = %35, %2
  %39 = phi i64 [ 0, %2 ], [ %37, %35 ]
  ret i64 %39
}
define dso_local void @cpy(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i64 noundef %2) {
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %0, ptr align 1 %1, i64 %2, i1 false)
  ret void
}
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg)
define dso_local void @mov(ptr nofree noundef writeonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i64 noundef %2) {
  tail call void @llvm.memmove.p0.p0.i64(ptr align 1 %0, ptr align 1 %1, i64 %2, i1 false)
  ret void
}
declare void @llvm.memmove.p0.p0.i64(ptr writeonly captures(none), ptr readonly captures(none), i64, i1 immarg)
define dso_local range(i32 -1, 2) i32 @cmp(ptr nofree noundef readonly captures(none) %0, ptr nofree noundef readonly captures(none) %1, i64 noundef %2) {
  %4 = tail call i32 @memcmp(ptr noundef %0, ptr noundef %1, i64 noundef %2)
  %5 = tail call i32 @llvm.scmp.i32.i32(i32 %4, i32 0)
  ret i32 %5
}
declare i32 @memcmp(ptr noundef captures(none), ptr noundef captures(none), i64 noundef)
define dso_local i64 @keep(ptr nofree noundef captures(none) %0, ptr nofree noundef readonly captures(none) %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, double noundef %5) {
  %7 = mul nsw i64 %3, 3
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 1 %0, ptr align 1 %1, i64 %2, i1 false)
  %8 = fptosi double %5 to i64
  %9 = tail call i32 @bcmp(ptr %0, ptr %1, i64 %2)
  %10 = icmp ne i32 %9, 0
  %11 = zext i1 %10 to i64
  %12 = add i64 %3, %2
  %13 = add i64 %12, %4
  %14 = add i64 %13, %7
  %15 = add i64 %14, %8
  %16 = add nsw i64 %15, %11
  ret i64 %16
}
define dso_local noundef i32 @main() {
  %1 = alloca i64, align 8
  store i8 1, ptr getelementptr inbounds nuw (i8, ptr @main.t, i64 200), align 8
  store i8 1, ptr getelementptr inbounds nuw (i8, ptr @main.t, i64 7), align 1
  br label %2
2:                                                ; preds = %0, %160
  %3 = phi i64 [ 0, %0 ], [ %161, %160 ]
  %4 = phi i64 [ 3, %0 ], [ %18, %160 ]
  %5 = phi i64 [ 0, %0 ], [ %142, %160 ]
  %6 = and i64 %3, 7
  %7 = getelementptr i8, ptr @main.a, i64 %6
  br label %14
8:                                                ; preds = %160
  %9 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %142)
  ret i32 0
10:                                               ; preds = %14
  %11 = trunc nuw nsw i64 %3 to i32
  %12 = urem i32 %11, 3
  %13 = icmp eq i32 %12, 0
  br label %44
14:                                               ; preds = %2, %14
  %15 = phi i64 [ 0, %2 ], [ %27, %14 ]
  %16 = phi i64 [ %4, %2 ], [ %18, %14 ]
  %17 = mul i64 %16, 6364136223846793005
  %18 = add i64 %17, 1442695040888963407
  %19 = lshr i64 %18, 41
  %20 = trunc i64 %19 to i8
  %21 = getelementptr inbounds nuw i8, ptr @main.a, i64 %15
  store i8 %20, ptr %21, align 1
  %22 = lshr i64 %18, 50
  %23 = trunc nuw nsw i64 %22 to i32
  %24 = and i32 %23, 15
  %25 = and i64 %15, 255
  %26 = getelementptr inbounds nuw [4 x i8], ptr @main.w, i64 %25
  store i32 %24, ptr %26, align 4
  %27 = add nuw nsw i64 %15, 1
  %28 = icmp eq i64 %27, 1024
  br i1 %28, label %10, label %14
29:                                               ; preds = %52
  call void @llvm.lifetime.start.p0(ptr nonnull %1)
  %30 = trunc i64 %18 to i32
  %31 = lshr i32 %30, 20
  %32 = and i32 %31, 63
  %33 = shl nuw nsw i32 %32, 2
  %34 = zext nneg i32 %33 to i64
  %35 = tail call i64 @find2(ptr noundef nonnull @main.a, i64 noundef %34, ptr noundef nonnull @main.t)
  %36 = tail call ptr @skip(ptr noundef nonnull getelementptr inbounds nuw (i8, ptr @main.a, i64 2), ptr noundef nonnull getelementptr inbounds nuw (i8, ptr @main.a, i64 500))
  %37 = mul nuw nsw i32 %32, 3
  %38 = tail call i32 @back(ptr noundef nonnull @main.w, i32 noundef %37, i32 noundef 5)
  %39 = zext nneg i32 %32 to i64
  %40 = call i64 @both(ptr noundef nonnull @main.a, i64 noundef %39, ptr noundef nonnull %1)
  %41 = load i64, ptr %1, align 8
  %42 = and i32 %31, 15
  %43 = tail call i64 @nest(ptr noundef nonnull @main.a, i32 noundef %42)
  br label %85
44:                                               ; preds = %10, %52
  %45 = phi i64 [ 0, %10 ], [ %53, %52 ]
  %46 = getelementptr inbounds nuw i8, ptr @main.a, i64 %45
  %47 = load i8, ptr %46, align 1
  %48 = icmp ugt i8 %47, 31
  %49 = or i1 %13, %48
  br i1 %49, label %52, label %50
50:                                               ; preds = %44
  %51 = add nuw nsw i8 %47, 40
  store i8 %51, ptr %46, align 1
  br label %52
52:                                               ; preds = %44, %50
  %53 = add nuw nsw i64 %45, 1
  %54 = icmp eq i64 %53, 1024
  br i1 %54, label %29, label %44
55:                                               ; preds = %85
  %56 = mul i64 %5, 31
  %57 = add i64 %35, %56
  %58 = mul i64 %57, 31
  %59 = ptrtoint ptr %36 to i64
  %60 = add i64 %59, sub (i64 0, i64 ptrtoint (ptr @main.a to i64))
  %61 = add i64 %60, %58
  %62 = mul i64 %61, 31
  %63 = sext i32 %38 to i64
  %64 = add i64 %62, %63
  %65 = mul i64 %64, 31
  %66 = mul nsw i64 %41, 3
  %67 = add i64 %66, %40
  %68 = add i64 %67, %65
  %69 = mul i64 %68, 31
  %70 = add i64 %69, %43
  %71 = trunc nuw nsw i64 %3 to i32
  %72 = urem i32 %71, 7
  %73 = icmp eq i32 %72, 0
  %74 = select i1 %73, i64 400, i64 40
  %75 = urem i64 %18, %74
  %76 = lshr i64 %18, 33
  %77 = and i64 %76, 31
  %78 = getelementptr inbounds nuw i8, ptr @main.m, i64 %77
  %79 = and i64 %3, 7
  %80 = getelementptr inbounds nuw i8, ptr @main.a, i64 %79
  tail call void @cpy(ptr noundef nonnull %78, ptr noundef nonnull %80, i64 noundef %75)
  %81 = icmp eq i64 %75, 0
  br i1 %81, label %82, label %83
82:                                               ; preds = %83, %55
  br label %93
83:                                               ; preds = %55
  %84 = getelementptr inbounds nuw i8, ptr @main.e, i64 %77
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %84, ptr align 1 %7, i64 %75, i1 false)
  br label %82
85:                                               ; preds = %29, %85
  %86 = phi i64 [ 0, %29 ], [ %91, %85 ]
  %87 = trunc i64 %86 to i8
  %88 = mul i8 %87, 3
  %89 = getelementptr inbounds nuw i8, ptr @main.e, i64 %86
  store i8 %88, ptr %89, align 1
  %90 = getelementptr inbounds nuw i8, ptr @main.m, i64 %86
  store i8 %88, ptr %90, align 1
  %91 = add nuw nsw i64 %86, 1
  %92 = icmp eq i64 %91, 1024
  br i1 %92, label %55, label %85
93:                                               ; preds = %82, %93
  %94 = phi i64 [ %103, %93 ], [ 0, %82 ]
  %95 = phi i64 [ %102, %93 ], [ %70, %82 ]
  %96 = getelementptr inbounds nuw i8, ptr @main.m, i64 %94
  %97 = load i8, ptr %96, align 1
  %98 = getelementptr inbounds nuw i8, ptr @main.e, i64 %94
  %99 = load i8, ptr %98, align 1
  %100 = icmp eq i8 %97, %99
  %101 = add i64 %95, 19088743
  %102 = select i1 %100, i64 %95, i64 %101
  %103 = add nuw nsw i64 %94, 1
  %104 = icmp eq i64 %103, 1024
  br i1 %104, label %110, label %93
105:                                              ; preds = %110
  %106 = lshr i64 %18, 39
  %107 = and i64 %106, 63
  %108 = icmp eq i64 %75, 0
  br i1 %108, label %121, label %109
109:                                              ; preds = %105
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 16 @main.tmp, ptr nonnull align 1 %78, i64 %75, i1 false)
  br label %121
110:                                              ; preds = %93, %110
  %111 = phi i64 [ %119, %110 ], [ 0, %93 ]
  %112 = trunc nuw nsw i64 %111 to i32
  %113 = lshr i32 %112, 8
  %114 = trunc i64 %111 to i32
  %115 = mul i32 %114, 5
  %116 = add nuw nsw i32 %115, %113
  %117 = trunc i32 %116 to i8
  %118 = getelementptr inbounds nuw i8, ptr @main.m, i64 %111
  store i8 %117, ptr %118, align 1
  %119 = add nuw nsw i64 %111, 1
  %120 = icmp eq i64 %119, 1024
  br i1 %120, label %105, label %110
121:                                              ; preds = %109, %105
  %122 = getelementptr inbounds nuw i8, ptr @main.m, i64 %107
  tail call void @mov(ptr noundef nonnull %122, ptr noundef nonnull %78, i64 noundef %75)
  %123 = icmp eq i64 %75, 0
  br i1 %123, label %124, label %146
124:                                              ; preds = %146, %121
  %125 = phi i64 [ %102, %121 ], [ %155, %146 ]
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(200) @main.e, ptr noundef nonnull align 16 dereferenceable(200) @main.a, i64 200, i1 false)
  %126 = and i64 %18, 12288
  %127 = icmp ne i64 %126, 0
  %128 = lshr i64 %18, 45
  %129 = and i64 %128, 63
  %130 = getelementptr inbounds nuw i8, ptr @main.e, i64 %129
  %131 = load i8, ptr %130, align 1
  %132 = zext i1 %127 to i8
  %133 = xor i8 %131, %132
  store i8 %133, ptr %130, align 1
  %134 = mul i64 %125, 31
  %135 = and i64 %75, 127
  %136 = tail call i32 @cmp(ptr noundef nonnull @main.e, ptr noundef nonnull @main.a, i64 noundef %135)
  %137 = sext i32 %136 to i64
  %138 = add i64 %134, %137
  %139 = mul i64 %138, 31
  %140 = tail call i64 @keep(ptr noundef nonnull @main.m, ptr noundef nonnull @main.a, i64 noundef %75, i64 noundef %3, i64 noundef 7, double noundef 2.500000e+00)
  %141 = add i64 %140, 31
  %142 = add i64 %141, %139
  %143 = trunc nuw nsw i64 %3 to i32
  %144 = urem i32 %143, 300
  %145 = icmp eq i32 %144, 0
  br i1 %145, label %158, label %160
146:                                              ; preds = %121, %146
  %147 = phi i64 [ %156, %146 ], [ 0, %121 ]
  %148 = phi i64 [ %155, %146 ], [ %102, %121 ]
  %149 = getelementptr inbounds nuw i8, ptr %122, i64 %147
  %150 = load i8, ptr %149, align 1
  %151 = getelementptr inbounds nuw i8, ptr @main.tmp, i64 %147
  %152 = load i8, ptr %151, align 1
  %153 = icmp eq i8 %150, %152
  %154 = add i64 %148, 124076833
  %155 = select i1 %153, i64 %148, i64 %154
  %156 = add nuw nsw i64 %147, 1
  %157 = icmp samesign ult i64 %156, %75
  br i1 %157, label %146, label %124
158:                                              ; preds = %124
  %159 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %142)
  br label %160
160:                                              ; preds = %158, %124
  call void @llvm.lifetime.end.p0(ptr nonnull %1)
  %161 = add nuw nsw i64 %3, 1
  %162 = icmp eq i64 %161, 1500
  br i1 %162, label %8, label %2
}
declare noundef i32 @printf(ptr noundef readonly captures(none), ...)
declare range(i32 -1, 2) i32 @llvm.scmp.i32.i32(i32, i32)
declare i32 @bcmp(ptr captures(none), ptr captures(none), i64)
