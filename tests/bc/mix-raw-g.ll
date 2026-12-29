; ModuleID = 'mix-raw-g.bc'
source_filename = "mix.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }
%struct.S = type { i8, [3 x i64], %struct.anon }
%struct.anon = type { i16, double }

@s = dso_local global { i8, [7 x i8], [3 x i64], { i16, [6 x i8], double } } { i8 1, [7 x i8] zeroinitializer, [3 x i64] [i64 2, i64 3, i64 0], { i16, [6 x i8], double } { i16 4, [6 x i8] zeroinitializer, double 5.500000e+00 } }, align 8, !dbg !0
@.str = private unnamed_addr constant [2 x i8] c"a\00", align 1, !dbg !10
@.str.1 = private unnamed_addr constant [3 x i8] c"bc\00", align 1, !dbg !16
@.str.2 = private unnamed_addr constant [4 x i8] c"def\00", align 1, !dbg !21
@names = dso_local constant [3 x ptr] [ptr @.str, ptr @.str.1, ptr @.str.2], align 16, !dbg !26
@p = dso_local global ptr getelementptr (i8, ptr @s, i64 24), align 8, !dbg !32
@fp = dso_local global ptr null, align 8, !dbg !36
@tl = dso_local thread_local global i32 0, align 4, !dbg !41
@go.l = internal global [2 x ptr] [ptr blockaddress(@go, %8), ptr blockaddress(@go, %9)], align 16, !dbg !61
@tab = internal global [2 x ptr] zeroinitializer, align 16, !dbg !46
@common_ = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !43
@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @init, ptr null }]

@al2 = dso_local alias i32 (i32), ptr @al

; Function Attrs: nounwind sspstrong uwtable
define dso_local i32 @al(i32 noundef %0) #0 !dbg !81 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !84
    #dbg_declare(ptr %2, !83, !DIExpression(), !85)
  %3 = load i32, ptr %2, align 4, !dbg !86, !tbaa !84
  %4 = add nsw i32 %3, 1, !dbg !87
  ret i32 %4, !dbg !88
}

; Function Attrs: nounwind sspstrong uwtable
define internal void @init() #0 !dbg !89 {
  %1 = call align 4 ptr @llvm.threadlocal.address.p0(ptr align 4 @tl), !dbg !92
  store i32 3, ptr %1, align 4, !dbg !93, !tbaa !84
  ret void, !dbg !94
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare nonnull ptr @llvm.threadlocal.address.p0(ptr nonnull) #1

; Function Attrs: nounwind sspstrong uwtable
define dso_local <4 x i32> @vec(<4 x i32> noundef %0, <4 x i32> noundef %1) #2 !dbg !95 {
  %3 = alloca <4 x i32>, align 16
  %4 = alloca <4 x i32>, align 16
  %5 = alloca <4 x i32>, align 16
  store <4 x i32> %0, ptr %3, align 16, !tbaa !103
    #dbg_declare(ptr %3, !101, !DIExpression(), !104)
  store <4 x i32> %1, ptr %4, align 16, !tbaa !103
    #dbg_declare(ptr %4, !102, !DIExpression(), !105)
  %6 = load <4 x i32>, ptr %3, align 16, !dbg !106, !tbaa !103
  %7 = load <4 x i32>, ptr %4, align 16, !dbg !107, !tbaa !103
  %8 = mul <4 x i32> %6, %7, !dbg !108
  %9 = load <4 x i32>, ptr %3, align 16, !dbg !109, !tbaa !103
  %10 = shufflevector <4 x i32> %8, <4 x i32> %9, <4 x i32> <i32 0, i32 5, i32 2, i32 7>, !dbg !110
  store <4 x i32> <i32 1, i32 2, i32 3, i32 4>, ptr %5, align 16, !dbg !111, !tbaa !103
  %11 = load <4 x i32>, ptr %5, align 16, !dbg !112, !tbaa !103
  %12 = add <4 x i32> %10, %11, !dbg !113
  ret <4 x i32> %12, !dbg !114
}

; Function Attrs: nounwind sspstrong uwtable
define dso_local i32 @sw(i64 noundef %0) #0 !dbg !115 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !120
    #dbg_declare(ptr %3, !119, !DIExpression(), !122)
  %4 = load i64, ptr %3, align 8, !dbg !123, !tbaa !120
  switch i64 %4, label %8 [
    i64 1, label %5
    i64 -7, label %6
    i64 1000000000000, label %7
  ], !dbg !124

5:                                                ; preds = %1
  store i32 5, ptr %2, align 4, !dbg !125
  br label %12, !dbg !125

6:                                                ; preds = %1
  store i32 6, ptr %2, align 4, !dbg !127
  br label %12, !dbg !127

7:                                                ; preds = %1
  store i32 7, ptr %2, align 4, !dbg !128
  br label %12, !dbg !128

8:                                                ; preds = %1
  %9 = load i64, ptr %3, align 8, !dbg !129, !tbaa !120
  %10 = trunc i64 %9 to i32, !dbg !129
  %11 = call i32 @al2(i32 noundef %10), !dbg !130
  store i32 %11, ptr %2, align 4, !dbg !131
  br label %12, !dbg !131

12:                                               ; preds = %8, %7, %6, %5
  %13 = load i32, ptr %2, align 4, !dbg !132
  ret i32 %13, !dbg !133
}

; Function Attrs: nounwind sspstrong uwtable
define dso_local i32 @va(i32 noundef %0, ...) #0 !dbg !134 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !84
    #dbg_declare(ptr %2, !138, !DIExpression(), !154)
  call void @llvm.lifetime.start.p0(ptr %3) #7, !dbg !155
    #dbg_declare(ptr %3, !139, !DIExpression(), !156)
  %5 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !157
  call void @llvm.va_start.p0(ptr %5), !dbg !157
  call void @llvm.lifetime.start.p0(ptr %4) #7, !dbg !158
    #dbg_declare(ptr %4, !153, !DIExpression(), !159)
  store i32 0, ptr %4, align 4, !dbg !160, !tbaa !84
  br label %6, !dbg !161

6:                                                ; preds = %24, %1
  %7 = load i32, ptr %2, align 4, !dbg !162, !tbaa !84
  %8 = add nsw i32 %7, -1, !dbg !163
  store i32 %8, ptr %2, align 4, !dbg !164, !tbaa !84
  %9 = icmp ne i32 %7, 0, !dbg !165
  br i1 %9, label %10, label %29, !dbg !166

10:                                               ; preds = %6
  %11 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !167
  %12 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %11, i32 0, i32 0, !dbg !167
  %13 = load i32, ptr %12, align 16, !dbg !167
  %14 = icmp ule i32 %13, 40, !dbg !167
  br i1 %14, label %15, label %20, !dbg !167

15:                                               ; preds = %10
  %16 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %11, i32 0, i32 3, !dbg !167
  %17 = load ptr, ptr %16, align 16, !dbg !167
  %18 = getelementptr i8, ptr %17, i32 %13, !dbg !167
  %19 = add i32 %13, 8, !dbg !167
  store i32 %19, ptr %12, align 16, !dbg !167
  br label %24, !dbg !167

20:                                               ; preds = %10
  %21 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %11, i32 0, i32 2, !dbg !167
  %22 = load ptr, ptr %21, align 8, !dbg !167
  %23 = getelementptr i8, ptr %22, i32 8, !dbg !167
  store ptr %23, ptr %21, align 8, !dbg !167
  br label %24, !dbg !167

24:                                               ; preds = %20, %15
  %25 = phi ptr [ %18, %15 ], [ %22, %20 ], !dbg !167
  %26 = load i32, ptr %25, align 4, !dbg !167, !tbaa !84
  %27 = load i32, ptr %4, align 4, !dbg !168, !tbaa !84
  %28 = add nsw i32 %27, %26, !dbg !169
  store i32 %28, ptr %4, align 4, !dbg !170, !tbaa !84
  br label %6, !dbg !161, !llvm.loop !171

29:                                               ; preds = %6
  %30 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !174
  call void @llvm.va_end.p0(ptr %30), !dbg !174
  %31 = load i32, ptr %4, align 4, !dbg !175, !tbaa !84
  call void @llvm.lifetime.end.p0(ptr %4) #7, !dbg !176
  call void @llvm.lifetime.end.p0(ptr %3) #7, !dbg !176
  ret i32 %31, !dbg !177
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #3

; Function Attrs: nounwind sspstrong uwtable
define dso_local i32 @at(ptr noundef %0, ptr noundef %1) #0 !dbg !178 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i8, align 1
  %9 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !187
    #dbg_declare(ptr %3, !185, !DIExpression(), !189)
  store ptr %1, ptr %4, align 8, !tbaa !190
    #dbg_declare(ptr %4, !186, !DIExpression(), !192)
  %10 = load ptr, ptr %3, align 8, !dbg !193, !tbaa !187
  store i32 2, ptr %5, align 4, !dbg !194, !tbaa !84
  %11 = load i32, ptr %5, align 4, !dbg !195
  %12 = atomicrmw add ptr %10, i32 %11 seq_cst, align 4, !dbg !196
  store i32 %12, ptr %6, align 4, !dbg !194
  %13 = load i32, ptr %6, align 4, !dbg !195, !tbaa !84
  %14 = load ptr, ptr %3, align 8, !dbg !197, !tbaa !187
  %15 = load ptr, ptr %4, align 8, !dbg !198, !tbaa !190
  store i32 7, ptr %7, align 4, !dbg !199, !tbaa !84
  %16 = load i32, ptr %15, align 4, !dbg !200
  %17 = load i32, ptr %7, align 4, !dbg !200
  %18 = cmpxchg ptr %14, i32 %16, i32 %17 seq_cst seq_cst, align 4, !dbg !200
  %19 = extractvalue { i32, i1 } %18, 0, !dbg !201
  %20 = extractvalue { i32, i1 } %18, 1, !dbg !202
  br i1 %20, label %22, label %21, !dbg !200

21:                                               ; preds = %2
  store i32 %19, ptr %15, align 4, !dbg !199
  br label %22, !dbg !200

22:                                               ; preds = %21, %2
  %23 = zext i1 %20 to i8, !dbg !201
  store i8 %23, ptr %8, align 1, !dbg !199, !tbaa !203
  %24 = load i8, ptr %8, align 1, !dbg !200, !tbaa !203, !range !205, !noundef !206
  %25 = trunc i8 %24 to i1, !dbg !200
  %26 = zext i1 %25 to i32, !dbg !200
  %27 = load ptr, ptr %3, align 8, !dbg !207, !tbaa !187
  %28 = load atomic i32, ptr %27 seq_cst, align 4, !dbg !208
  store i32 %28, ptr %9, align 4, !dbg !209
  %29 = load i32, ptr %9, align 4, !dbg !210, !tbaa !84
  %30 = add nsw i32 %26, %29, !dbg !211
  ret i32 %30, !dbg !212
}

; Function Attrs: nounwind sspstrong uwtable
define dso_local i32 @go(i32 noundef %0) #0 !dbg !63 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !84
    #dbg_declare(ptr %3, !67, !DIExpression(), !213)
  store ptr blockaddress(@go, %9), ptr @tab, align 16, !dbg !214, !tbaa !187
  %4 = load i32, ptr %3, align 4, !dbg !215, !tbaa !84
  %5 = sext i32 %4 to i64, !dbg !216
  %6 = getelementptr inbounds [2 x ptr], ptr @go.l, i64 0, i64 %5, !dbg !216
  %7 = load ptr, ptr %6, align 8, !dbg !216, !tbaa !187
  br label %12, !dbg !217

8:                                                ; preds = %12
    #dbg_label(!68, !218)
  store i32 1, ptr %2, align 4, !dbg !219
  br label %10, !dbg !219

9:                                                ; preds = %12, %12
    #dbg_label(!69, !220)
  store i32 2, ptr %2, align 4, !dbg !221
  br label %10, !dbg !221

10:                                               ; preds = %9, %8
  %11 = load i32, ptr %2, align 4, !dbg !222
  ret i32 %11, !dbg !223

12:                                               ; preds = %1
  %13 = phi ptr [ %7, %1 ]
  indirectbr ptr %13, [label %8, label %9, label %9]
}

; Function Attrs: nounwind sspstrong uwtable
define dso_local i32 @as(i32 noundef %0) #0 !dbg !224 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !84
    #dbg_declare(ptr %2, !228, !DIExpression(), !229)
  %3 = load i32, ptr %2, align 4, !dbg !230, !tbaa !84
  %4 = call i32 asm sideeffect "bswap $0", "=r,0,~{cc},~{dirflag},~{fpsr},~{flags}"(i32 %3) #7, !dbg !231, !srcloc !232
  store i32 %4, ptr %2, align 4, !dbg !233, !tbaa !84
  %5 = load i32, ptr %2, align 4, !dbg !234, !tbaa !84
  ret i32 %5, !dbg !235
}

; Function Attrs: nounwind sspstrong uwtable
define dso_local void @by(ptr dead_on_unwind noalias writable sret(%struct.S) align 8 %0, ptr noundef byval(%struct.S) align 8 %1, i32 noundef %2) #0 !dbg !236 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
    #dbg_declare(ptr %1, !240, !DIExpression(), !248)
  store i32 %2, ptr %4, align 4, !tbaa !84
    #dbg_declare(ptr %4, !241, !DIExpression(), !249)
  %7 = load i32, ptr %4, align 4, !dbg !250, !tbaa !84
  %8 = zext i32 %7 to i64, !dbg !251
  %9 = call ptr @llvm.stacksave.p0(), !dbg !251
  store ptr %9, ptr %5, align 8, !dbg !251
  %10 = alloca i8, i64 %8, align 16, !dbg !251
  store i64 %8, ptr %6, align 8, !dbg !251
    #dbg_declare(ptr %6, !242, !DIExpression(), !252)
    #dbg_declare(ptr %10, !244, !DIExpression(), !253)
  %11 = load i32, ptr %4, align 4, !dbg !254, !tbaa !84
  %12 = sext i32 %11 to i64, !dbg !254
  call void @llvm.memset.p0.i64(ptr align 16 %10, i8 0, i64 %12, i1 false), !dbg !255
  %13 = load i32, ptr %4, align 4, !dbg !256, !tbaa !84
  %14 = sext i32 %13 to i64, !dbg !256
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1, ptr align 16 %10, i64 %14, i1 false), !dbg !257
  %15 = load i32, ptr %4, align 4, !dbg !258, !tbaa !84
  %16 = sitofp i32 %15 to x86_fp80, !dbg !259
  %17 = fptrunc x86_fp80 %16 to double, !dbg !260
  %18 = getelementptr inbounds nuw %struct.S, ptr %1, i32 0, i32 2, !dbg !261
  %19 = getelementptr inbounds nuw %struct.anon, ptr %18, i32 0, i32 1, !dbg !262
  %20 = load double, ptr %19, align 8, !dbg !263, !tbaa !264
  %21 = fadd double %20, %17, !dbg !269
  store double %21, ptr %19, align 8, !dbg !270, !tbaa !264
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %0, ptr align 8 %1, i64 48, i1 false), !dbg !271, !tbaa.struct !272
  %22 = load ptr, ptr %5, align 8, !dbg !275
  call void @llvm.stackrestore.p0(ptr %22), !dbg !275
  ret void, !dbg !276
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #4

; Function Attrs: nounwind sspstrong uwtable
define dso_local double @fl(double noundef %0, float noundef %1) #0 !dbg !277 {
  %3 = alloca double, align 8
  %4 = alloca float, align 4
  store double %0, ptr %3, align 8, !tbaa !274
    #dbg_declare(ptr %3, !282, !DIExpression(), !284)
  store float %1, ptr %4, align 4, !tbaa !285
    #dbg_declare(ptr %4, !283, !DIExpression(), !287)
  %5 = load double, ptr %3, align 8, !dbg !288, !tbaa !274
  %6 = load float, ptr %4, align 4, !dbg !289, !tbaa !285
  %7 = fpext float %6 to double, !dbg !289
  %8 = fcmp ogt double %5, %7, !dbg !290
  br i1 %8, label %9, label %12, !dbg !291

9:                                                ; preds = %2
  %10 = load double, ptr %3, align 8, !dbg !292, !tbaa !274
  %11 = call double @sqrt(double noundef %10) #7, !dbg !293
  br label %22, !dbg !288

12:                                               ; preds = %2
  %13 = load double, ptr %3, align 8, !dbg !294, !tbaa !274
  %14 = fneg double %13, !dbg !295
  %15 = load float, ptr %4, align 4, !dbg !296, !tbaa !285
  %16 = fpext float %15 to double, !dbg !296
  %17 = fdiv double %14, %16, !dbg !297
  %18 = load double, ptr %3, align 8, !dbg !298, !tbaa !274
  %19 = fptosi double %18 to i32, !dbg !299
  %20 = sitofp i32 %19 to double, !dbg !299
  %21 = fadd double %17, %20, !dbg !300
  br label %22, !dbg !288

22:                                               ; preds = %12, %9
  %23 = phi double [ %11, %9 ], [ %21, %12 ], !dbg !301
  ret double %23, !dbg !302
}

; Function Attrs: nounwind
declare !dbg !303 double @sqrt(double noundef) #6

; Function Attrs: nounwind sspstrong uwtable
define dso_local i128 @wide(i128 noundef %0, i8 noundef zeroext %1) #0 !dbg !306 {
  %3 = alloca i128, align 16
  %4 = alloca i8, align 1
  store i128 %0, ptr %3, align 16, !tbaa !313
    #dbg_declare(ptr %3, !311, !DIExpression(), !315)
  store i8 %1, ptr %4, align 1, !tbaa !103
    #dbg_declare(ptr %4, !312, !DIExpression(), !316)
  %5 = load i128, ptr %3, align 16, !dbg !317, !tbaa !313
  %6 = load i8, ptr %4, align 1, !dbg !318, !tbaa !103
  %7 = zext i8 %6 to i128, !dbg !318
  %8 = mul nsw i128 %5, %7, !dbg !319
  %9 = sub nsw i128 %8, 5902958103587056517120, !dbg !320
  ret i128 %9, !dbg !321
}

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nounwind sspstrong uwtable "min-legal-vector-width"="128" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nocallback nofree nosync nounwind willreturn }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!70, !71, !72, !73, !74}
!llvm.ident = !{!75}
!llvm.errno.tbaa = !{!76}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "s", scope: !2, file: !3, line: 6, type: !50, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.7", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !9, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "mix.c", directory: "/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus/tests/bc", checksumkind: CSK_MD5, checksum: "5945f493a02bf39b24754c1ed51e99c8")
!4 = !{!5, !6, !7, !8}
!5 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!6 = !DIBasicType(name: "long double", size: 128, encoding: DW_ATE_float)
!7 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!8 = !DIBasicType(name: "__int128", size: 128, encoding: DW_ATE_signed)
!9 = !{!0, !10, !16, !21, !26, !32, !36, !41, !43, !46}
!10 = !DIGlobalVariableExpression(var: !11, expr: !DIExpression())
!11 = distinct !DIGlobalVariable(scope: null, file: !3, line: 7, type: !12, isLocal: true, isDefinition: true)
!12 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 16, elements: !14)
!13 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!14 = !{!15}
!15 = !DISubrange(count: 2)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 7, type: !18, isLocal: true, isDefinition: true)
!18 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 24, elements: !19)
!19 = !{!20}
!20 = !DISubrange(count: 3)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(scope: null, file: !3, line: 7, type: !23, isLocal: true, isDefinition: true)
!23 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 32, elements: !24)
!24 = !{!25}
!25 = !DISubrange(count: 4)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(name: "names", scope: !2, file: !3, line: 7, type: !28, isLocal: false, isDefinition: true)
!28 = !DICompositeType(tag: DW_TAG_array_type, baseType: !29, size: 192, elements: !19)
!29 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !30)
!30 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!31 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !13)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 7, type: !34, isLocal: false, isDefinition: true)
!34 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !35, size: 64)
!35 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(name: "fp", scope: !2, file: !3, line: 7, type: !38, isLocal: false, isDefinition: true)
!38 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !39, size: 64)
!39 = !DISubroutineType(types: !40)
!40 = !{!7, !30, null}
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(name: "tl", scope: !2, file: !3, line: 5, type: !7, isLocal: false, isDefinition: true)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(name: "common_", scope: !2, file: !3, line: 5, type: !45, isLocal: false, isDefinition: true)
!45 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 128, elements: !24)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(name: "tab", scope: !2, file: !3, line: 6, type: !48, isLocal: true, isDefinition: true)
!48 = !DICompositeType(tag: DW_TAG_array_type, baseType: !49, size: 128, elements: !14)
!49 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!50 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "S", file: !3, line: 6, size: 384, elements: !51)
!51 = !{!52, !53, !55}
!52 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !50, file: !3, line: 6, baseType: !13, size: 8)
!53 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !50, file: !3, line: 6, baseType: !54, size: 192, offset: 64)
!54 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 192, elements: !19)
!55 = !DIDerivedType(tag: DW_TAG_member, name: "e", scope: !50, file: !3, line: 6, baseType: !56, size: 128, offset: 256)
!56 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !50, file: !3, line: 6, size: 128, elements: !57)
!57 = !{!58, !60}
!58 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !56, file: !3, line: 6, baseType: !59, size: 16)
!59 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!60 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !56, file: !3, line: 6, baseType: !5, size: 64, offset: 64)
!61 = !DIGlobalVariableExpression(var: !62, expr: !DIExpression())
!62 = distinct !DIGlobalVariable(name: "l", scope: !63, file: !3, line: 14, type: !48, isLocal: true, isDefinition: true)
!63 = distinct !DISubprogram(name: "go", scope: !3, file: !3, line: 14, type: !64, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !66, keyInstructions: true)
!64 = !DISubroutineType(types: !65)
!65 = !{!7, !7}
!66 = !{!67, !61, !68, !69}
!67 = !DILocalVariable(name: "i", arg: 1, scope: !63, file: !3, line: 14, type: !7)
!68 = !DILabel(scope: !63, name: "a", file: !3, line: 14, column: 74)
!69 = !DILabel(scope: !63, name: "b", file: !3, line: 14, column: 87)
!70 = !{i32 7, !"Dwarf Version", i32 5}
!71 = !{i32 2, !"Debug Info Version", i32 3}
!72 = !{i32 8, !"PIC Level", i32 2}
!73 = !{i32 7, !"PIE Level", i32 2}
!74 = !{i32 7, !"uwtable", i32 2}
!75 = !{!"clang version 23.1.7"}
!76 = !{!77, !78, i64 0}
!77 = !{!"__libc_errno", !78, i64 0}
!78 = !{!"int", !79, i64 0}
!79 = !{!"omnipotent char", !80, i64 0}
!80 = !{!"Simple C/C++ TBAA"}
!81 = distinct !DISubprogram(name: "al", scope: !3, file: !3, line: 8, type: !64, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !82, keyInstructions: true)
!82 = !{!83}
!83 = !DILocalVariable(name: "x", arg: 1, scope: !81, file: !3, line: 8, type: !7)
!84 = !{!78, !78, i64 0}
!85 = !DILocation(line: 8, column: 12, scope: !81)
!86 = !DILocation(line: 8, column: 24, scope: !81)
!87 = !DILocation(line: 8, column: 26, scope: !81, atomGroup: 1, atomRank: 2)
!88 = !DILocation(line: 8, column: 17, scope: !81, atomGroup: 1, atomRank: 1)
!89 = distinct !DISubprogram(name: "init", scope: !3, file: !3, line: 9, type: !90, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!90 = !DISubroutineType(types: !91)
!91 = !{null}
!92 = !DILocation(line: 9, column: 55, scope: !89)
!93 = !DILocation(line: 9, column: 58, scope: !89, atomGroup: 1, atomRank: 1)
!94 = !DILocation(line: 9, column: 63, scope: !89, atomGroup: 2, atomRank: 1)
!95 = distinct !DISubprogram(name: "vec", scope: !3, file: !3, line: 10, type: !96, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !100, keyInstructions: true)
!96 = !DISubroutineType(types: !97)
!97 = !{!98, !98, !98}
!98 = !DIDerivedType(tag: DW_TAG_typedef, name: "v4", file: !3, line: 4, baseType: !99)
!99 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 128, flags: DIFlagVector, elements: !24)
!100 = !{!101, !102}
!101 = !DILocalVariable(name: "a", arg: 1, scope: !95, file: !3, line: 10, type: !98)
!102 = !DILocalVariable(name: "b", arg: 2, scope: !95, file: !3, line: 10, type: !98)
!103 = !{!79, !79, i64 0}
!104 = !DILocation(line: 10, column: 11, scope: !95)
!105 = !DILocation(line: 10, column: 17, scope: !95)
!106 = !DILocation(line: 10, column: 53, scope: !95)
!107 = !DILocation(line: 10, column: 57, scope: !95)
!108 = !DILocation(line: 10, column: 55, scope: !95)
!109 = !DILocation(line: 10, column: 60, scope: !95)
!110 = !DILocation(line: 10, column: 29, scope: !95)
!111 = !DILocation(line: 10, column: 77, scope: !95, atomGroup: 1, atomRank: 1)
!112 = !DILocation(line: 10, column: 77, scope: !95)
!113 = !DILocation(line: 10, column: 75, scope: !95, atomGroup: 1, atomRank: 2)
!114 = !DILocation(line: 10, column: 22, scope: !95, atomGroup: 1, atomRank: 1)
!115 = distinct !DISubprogram(name: "sw", scope: !3, file: !3, line: 11, type: !116, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !118, keyInstructions: true)
!116 = !DISubroutineType(types: !117)
!117 = !{!7, !35}
!118 = !{!119}
!119 = !DILocalVariable(name: "x", arg: 1, scope: !115, file: !3, line: 11, type: !35)
!120 = !{!121, !121, i64 0}
!121 = !{!"long", !79, i64 0}
!122 = !DILocation(line: 11, column: 13, scope: !115)
!123 = !DILocation(line: 11, column: 26, scope: !115, atomGroup: 1, atomRank: 2)
!124 = !DILocation(line: 11, column: 18, scope: !115, atomGroup: 1, atomRank: 1)
!125 = !DILocation(line: 11, column: 39, scope: !126, atomGroup: 2, atomRank: 1)
!126 = distinct !DILexicalBlock(scope: !115, file: !3, line: 11, column: 29)
!127 = !DILocation(line: 11, column: 58, scope: !126, atomGroup: 3, atomRank: 1)
!128 = !DILocation(line: 11, column: 88, scope: !126, atomGroup: 4, atomRank: 1)
!129 = !DILocation(line: 11, column: 118, scope: !126)
!130 = !DILocation(line: 11, column: 114, scope: !126, atomGroup: 5, atomRank: 2)
!131 = !DILocation(line: 11, column: 107, scope: !126, atomGroup: 5, atomRank: 1)
!132 = !DILocation(line: 11, column: 124, scope: !115, atomGroup: 6, atomRank: 2)
!133 = !DILocation(line: 11, column: 124, scope: !115, atomGroup: 6, atomRank: 1)
!134 = distinct !DISubprogram(name: "va", scope: !3, file: !3, line: 12, type: !135, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !137, keyInstructions: true)
!135 = !DISubroutineType(types: !136)
!136 = !{!7, !7, null}
!137 = !{!138, !139, !153}
!138 = !DILocalVariable(name: "n", arg: 1, scope: !134, file: !3, line: 12, type: !7)
!139 = !DILocalVariable(name: "l", scope: !134, file: !3, line: 12, type: !140)
!140 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !141, line: 12, baseType: !142)
!141 = !DIFile(filename: "outils/llvm/usr/lib/clang/23/include/__stdarg_va_list.h", directory: "/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!142 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !3, baseType: !143)
!143 = !DICompositeType(tag: DW_TAG_array_type, baseType: !144, size: 192, elements: !151)
!144 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !145)
!145 = !{!146, !148, !149, !150}
!146 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !144, file: !3, line: 12, baseType: !147, size: 32)
!147 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!148 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !144, file: !3, line: 12, baseType: !147, size: 32, offset: 32)
!149 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !144, file: !3, line: 12, baseType: !49, size: 64, offset: 64)
!150 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !144, file: !3, line: 12, baseType: !49, size: 64, offset: 128)
!151 = !{!152}
!152 = !DISubrange(count: 1)
!153 = !DILocalVariable(name: "t", scope: !134, file: !3, line: 12, type: !7)
!154 = !DILocation(line: 12, column: 12, scope: !134)
!155 = !DILocation(line: 12, column: 22, scope: !134)
!156 = !DILocation(line: 12, column: 30, scope: !134)
!157 = !DILocation(line: 12, column: 33, scope: !134)
!158 = !DILocation(line: 12, column: 49, scope: !134)
!159 = !DILocation(line: 12, column: 53, scope: !134)
!160 = !DILocation(line: 12, column: 53, scope: !134, atomGroup: 1, atomRank: 1)
!161 = !DILocation(line: 12, column: 60, scope: !134)
!162 = !DILocation(line: 12, column: 68, scope: !134)
!163 = !DILocation(line: 12, column: 68, scope: !134, atomGroup: 2, atomRank: 2)
!164 = !DILocation(line: 12, column: 68, scope: !134, atomGroup: 2, atomRank: 1)
!165 = !DILocation(line: 12, column: 60, scope: !134, atomGroup: 3, atomRank: 1)
!166 = !DILocation(line: 12, column: 60, scope: !134, atomGroup: 4, atomRank: 1)
!167 = !DILocation(line: 12, column: 77, scope: !134)
!168 = !DILocation(line: 12, column: 74, scope: !134)
!169 = !DILocation(line: 12, column: 74, scope: !134, atomGroup: 5, atomRank: 2)
!170 = !DILocation(line: 12, column: 74, scope: !134, atomGroup: 5, atomRank: 1)
!171 = distinct !{!171, !161, !167, !172, !173}
!172 = !{!"llvm.loop.mustprogress"}
!173 = !{!"llvm.loop.unroll.disable"}
!174 = !DILocation(line: 12, column: 93, scope: !134)
!175 = !DILocation(line: 12, column: 111, scope: !134, atomGroup: 7, atomRank: 2)
!176 = !DILocation(line: 12, column: 114, scope: !134)
!177 = !DILocation(line: 12, column: 104, scope: !134, atomGroup: 7, atomRank: 1)
!178 = distinct !DISubprogram(name: "at", scope: !3, file: !3, line: 13, type: !179, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !184, keyInstructions: true)
!179 = !DISubroutineType(types: !180)
!180 = !{!7, !181, !183}
!181 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !182, size: 64)
!182 = !DIDerivedType(tag: DW_TAG_atomic_type, baseType: !7)
!183 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !7, size: 64)
!184 = !{!185, !186}
!185 = !DILocalVariable(name: "a", arg: 1, scope: !178, file: !3, line: 13, type: !181)
!186 = !DILocalVariable(name: "b", arg: 2, scope: !178, file: !3, line: 13, type: !183)
!187 = !{!188, !188, i64 0}
!188 = !{!"any pointer", !79, i64 0}
!189 = !DILocation(line: 13, column: 21, scope: !178)
!190 = !{!191, !191, i64 0}
!191 = !{!"p1 int", !188, i64 0}
!192 = !DILocation(line: 13, column: 29, scope: !178)
!193 = !DILocation(line: 13, column: 51, scope: !178)
!194 = !DILocation(line: 13, column: 34, scope: !178, atomGroup: 1, atomRank: 1)
!195 = !DILocation(line: 13, column: 34, scope: !178)
!196 = !DILocation(line: 13, column: 34, scope: !178, atomGroup: 1, atomRank: 2)
!197 = !DILocation(line: 13, column: 96, scope: !178)
!198 = !DILocation(line: 13, column: 99, scope: !178)
!199 = !DILocation(line: 13, column: 65, scope: !178, atomGroup: 3, atomRank: 1)
!200 = !DILocation(line: 13, column: 65, scope: !178)
!201 = !DILocation(line: 13, column: 65, scope: !178, atomGroup: 3, atomRank: 2)
!202 = !DILocation(line: 13, column: 65, scope: !178, atomGroup: 3, atomRank: 3)
!203 = !{!204, !204, i64 0}
!204 = !{!"_Bool", !79, i64 0}
!205 = !{i8 0, i8 2}
!206 = !{}
!207 = !DILocation(line: 13, column: 119, scope: !178)
!208 = !DILocation(line: 13, column: 107, scope: !178, atomGroup: 4, atomRank: 2)
!209 = !DILocation(line: 13, column: 107, scope: !178, atomGroup: 4, atomRank: 1)
!210 = !DILocation(line: 13, column: 107, scope: !178)
!211 = !DILocation(line: 13, column: 105, scope: !178, atomGroup: 2, atomRank: 2)
!212 = !DILocation(line: 13, column: 58, scope: !178, atomGroup: 2, atomRank: 1)
!213 = !DILocation(line: 14, column: 12, scope: !63)
!214 = !DILocation(line: 14, column: 55, scope: !63, atomGroup: 1, atomRank: 1)
!215 = !DILocation(line: 14, column: 70, scope: !63)
!216 = !DILocation(line: 14, column: 68, scope: !63)
!217 = !DILocation(line: 14, column: 62, scope: !63, atomGroup: 2, atomRank: 1)
!218 = !DILocation(line: 14, column: 74, scope: !63)
!219 = !DILocation(line: 14, column: 77, scope: !63, atomGroup: 3, atomRank: 1)
!220 = !DILocation(line: 14, column: 87, scope: !63)
!221 = !DILocation(line: 14, column: 90, scope: !63, atomGroup: 4, atomRank: 1)
!222 = !DILocation(line: 14, column: 100, scope: !63, atomGroup: 5, atomRank: 2)
!223 = !DILocation(line: 14, column: 100, scope: !63, atomGroup: 5, atomRank: 1)
!224 = distinct !DISubprogram(name: "as", scope: !3, file: !3, line: 15, type: !225, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !227, keyInstructions: true)
!225 = !DISubroutineType(types: !226)
!226 = !{!147, !147}
!227 = !{!228}
!228 = !DILocalVariable(name: "x", arg: 1, scope: !224, file: !3, line: 15, type: !147)
!229 = !DILocation(line: 15, column: 22, scope: !224)
!230 = !DILocation(line: 15, column: 27, scope: !224)
!231 = !DILocation(line: 15, column: 27, scope: !224, atomGroup: 1, atomRank: 1)
!232 = !{i64 1144}
!233 = !DILocation(line: 15, column: 27, scope: !224, atomGroup: 2, atomRank: 1)
!234 = !DILocation(line: 15, column: 83, scope: !224, atomGroup: 3, atomRank: 2)
!235 = !DILocation(line: 15, column: 76, scope: !224, atomGroup: 3, atomRank: 1)
!236 = distinct !DISubprogram(name: "by", scope: !3, file: !3, line: 16, type: !237, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !239, keyInstructions: true)
!237 = !DISubroutineType(types: !238)
!238 = !{!50, !50, !7}
!239 = !{!240, !241, !242, !244}
!240 = !DILocalVariable(name: "x", arg: 1, scope: !236, file: !3, line: 16, type: !50)
!241 = !DILocalVariable(name: "n", arg: 2, scope: !236, file: !3, line: 16, type: !7)
!242 = !DILocalVariable(name: "__vla_expr0", scope: !236, type: !243, flags: DIFlagArtificial)
!243 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!244 = !DILocalVariable(name: "buf", scope: !236, file: !3, line: 16, type: !245)
!245 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, elements: !246)
!246 = !{!247}
!247 = !DISubrange(count: !242)
!248 = !DILocation(line: 16, column: 22, scope: !236)
!249 = !DILocation(line: 16, column: 29, scope: !236)
!250 = !DILocation(line: 16, column: 43, scope: !236)
!251 = !DILocation(line: 16, column: 34, scope: !236)
!252 = !DILocation(line: 0, scope: !236)
!253 = !DILocation(line: 16, column: 39, scope: !236)
!254 = !DILocation(line: 16, column: 62, scope: !236)
!255 = !DILocation(line: 16, column: 47, scope: !236, atomGroup: 1, atomRank: 1)
!256 = !DILocation(line: 16, column: 82, scope: !236)
!257 = !DILocation(line: 16, column: 66, scope: !236, atomGroup: 2, atomRank: 1)
!258 = !DILocation(line: 16, column: 116, scope: !236)
!259 = !DILocation(line: 16, column: 103, scope: !236)
!260 = !DILocation(line: 16, column: 95, scope: !236)
!261 = !DILocation(line: 16, column: 88, scope: !236)
!262 = !DILocation(line: 16, column: 90, scope: !236)
!263 = !DILocation(line: 16, column: 92, scope: !236)
!264 = !{!265, !268, i64 40}
!265 = !{!"S", !79, i64 0, !79, i64 8, !266, i64 32}
!266 = !{!"", !267, i64 0, !268, i64 8}
!267 = !{!"short", !79, i64 0}
!268 = !{!"double", !79, i64 0}
!269 = !DILocation(line: 16, column: 92, scope: !236, atomGroup: 3, atomRank: 2)
!270 = !DILocation(line: 16, column: 92, scope: !236, atomGroup: 3, atomRank: 1)
!271 = !DILocation(line: 16, column: 126, scope: !236, atomGroup: 4, atomRank: 1)
!272 = !{i64 0, i64 1, !103, i64 8, i64 24, !103, i64 32, i64 2, !273, i64 40, i64 8, !274}
!273 = !{!267, !267, i64 0}
!274 = !{!268, !268, i64 0}
!275 = !DILocation(line: 16, column: 129, scope: !236)
!276 = !DILocation(line: 16, column: 129, scope: !236, atomGroup: 5, atomRank: 1)
!277 = distinct !DISubprogram(name: "fl", scope: !3, file: !3, line: 17, type: !278, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !281, keyInstructions: true)
!278 = !DISubroutineType(types: !279)
!279 = !{!5, !5, !280}
!280 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!281 = !{!282, !283}
!282 = !DILocalVariable(name: "x", arg: 1, scope: !277, file: !3, line: 17, type: !5)
!283 = !DILocalVariable(name: "y", arg: 2, scope: !277, file: !3, line: 17, type: !280)
!284 = !DILocation(line: 17, column: 18, scope: !277)
!285 = !{!286, !286, i64 0}
!286 = !{!"float", !79, i64 0}
!287 = !DILocation(line: 17, column: 27, scope: !277)
!288 = !DILocation(line: 17, column: 39, scope: !277)
!289 = !DILocation(line: 17, column: 43, scope: !277)
!290 = !DILocation(line: 17, column: 41, scope: !277, atomGroup: 2, atomRank: 2)
!291 = !DILocation(line: 17, column: 39, scope: !277, atomGroup: 2, atomRank: 1)
!292 = !DILocation(line: 17, column: 62, scope: !277)
!293 = !DILocation(line: 17, column: 47, scope: !277)
!294 = !DILocation(line: 17, column: 68, scope: !277)
!295 = !DILocation(line: 17, column: 67, scope: !277)
!296 = !DILocation(line: 17, column: 72, scope: !277)
!297 = !DILocation(line: 17, column: 70, scope: !277)
!298 = !DILocation(line: 17, column: 81, scope: !277)
!299 = !DILocation(line: 17, column: 76, scope: !277)
!300 = !DILocation(line: 17, column: 74, scope: !277)
!301 = !DILocation(line: 17, column: 39, scope: !277, atomGroup: 1, atomRank: 2)
!302 = !DILocation(line: 17, column: 32, scope: !277, atomGroup: 1, atomRank: 1)
!303 = !DISubprogram(name: "__builtin_sqrt", scope: !3, file: !3, line: 17, type: !304, flags: DIFlagArtificial | DIFlagPrototyped, spFlags: DISPFlagOptimized)
!304 = !DISubroutineType(types: !305)
!305 = !{!5, !5}
!306 = distinct !DISubprogram(name: "wide", scope: !3, file: !3, line: 18, type: !307, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !310, keyInstructions: true)
!307 = !DISubroutineType(types: !308)
!308 = !{!8, !8, !309}
!309 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!310 = !{!311, !312}
!311 = !DILocalVariable(name: "a", arg: 1, scope: !306, file: !3, line: 18, type: !8)
!312 = !DILocalVariable(name: "c", arg: 2, scope: !306, file: !3, line: 18, type: !309)
!313 = !{!314, !314, i64 0}
!314 = !{!"__int128", !79, i64 0}
!315 = !DILocation(line: 18, column: 24, scope: !306)
!316 = !DILocation(line: 18, column: 41, scope: !306)
!317 = !DILocation(line: 18, column: 53, scope: !306)
!318 = !DILocation(line: 18, column: 57, scope: !306)
!319 = !DILocation(line: 18, column: 55, scope: !306)
!320 = !DILocation(line: 18, column: 59, scope: !306, atomGroup: 1, atomRank: 2)
!321 = !DILocation(line: 18, column: 46, scope: !306, atomGroup: 1, atomRank: 1)
