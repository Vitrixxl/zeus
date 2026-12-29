; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-271192-6/case.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g_3 = global i32 1, align 4
@.str.1 = constant [4 x i8] c"g_3\00", align 1
@g_39 = global i32 0, align 4
@.str.2 = constant [5 x i8] c"g_39\00", align 1
@g_41 = global i32 -1272849106, align 4
@.str.3 = constant [5 x i8] c"g_41\00", align 1
@g_62 = global i1 false, align 2
@.str.4 = constant [5 x i8] c"g_62\00", align 1
@.str.5 = constant [5 x i8] c"g_93\00", align 1
@g_97 = constant [9 x [4 x [7 x i32]]] [[4 x [7 x i32]] [[7 x i32] [i32 438625026, i32 -438371722, i32 1536213799, i32 571696597, i32 2, i32 -8, i32 -1646743073], [7 x i32] [i32 1968753944, i32 -1, i32 1, i32 0, i32 480276525, i32 -4, i32 -1144561322], [7 x i32] [i32 0, i32 0, i32 -622927138, i32 1, i32 874614850, i32 1, i32 0], [7 x i32] [i32 -622927138, i32 2, i32 -1988703198, i32 -275053103, i32 -374223729, i32 -7, i32 -121945826]], [4 x [7 x i32]] [[7 x i32] [i32 -219517534, i32 -267129764, i32 1, i32 2028999766, i32 282406024, i32 8, i32 0], [7 x i32] [i32 -249647534, i32 -1144561322, i32 1018271010, i32 1, i32 0, i32 260885159, i32 -222438276], [7 x i32] [i32 -438371722, i32 7, i32 382825187, i32 -5, i32 8, i32 -4, i32 0], [7 x i32] [i32 -1, i32 6, i32 638490120, i32 0, i32 -2, i32 -374223729, i32 -1]], [4 x [7 x i32]] [[7 x i32] [i32 -222438276, i32 -1144561322, i32 638490120, i32 0, i32 -5, i32 1450272345, i32 6], [7 x i32] [i32 1, i32 6, i32 -1202100351, i32 260885159, i32 -7, i32 0, i32 -219517534], [7 x i32] [i32 0, i32 -4, i32 1, i32 -1042111786, i32 1, i32 1536213799, i32 2], [7 x i32] [i32 1968753944, i32 245951993, i32 0, i32 2, i32 -4, i32 -2114736102, i32 1]], [4 x [7 x i32]] [[7 x i32] [i32 571696597, i32 1, i32 1, i32 1018271010, i32 -1, i32 -222438276, i32 -222438276], [7 x i32] [i32 7, i32 -1, i32 -3, i32 -1, i32 7, i32 -1, i32 9], [7 x i32] [i32 -2, i32 874614850, i32 -1988703198, i32 25717344, i32 -1, i32 -1202100351, i32 -1732051784], [7 x i32] [i32 -5, i32 1, i32 -2114736102, i32 -222438276, i32 480276525, i32 -2, i32 1409399824]], [4 x [7 x i32]] [[7 x i32] [i32 -2, i32 25717344, i32 8, i32 0, i32 1536213799, i32 0, i32 1], [7 x i32] [i32 7, i32 0, i32 -438371722, i32 -4, i32 6, i32 -1, i32 3], [7 x i32] [i32 571696597, i32 -5, i32 0, i32 282406024, i32 1, i32 0, i32 1968753944], [7 x i32] [i32 1968753944, i32 -622927138, i32 8, i32 0, i32 2, i32 -1144561322, i32 -374223729]], [4 x [7 x i32]] [[7 x i32] [i32 0, i32 -1, i32 -374223729, i32 906502720, i32 1, i32 0, i32 -249647534], [7 x i32] [i32 1, i32 1, i32 -75184098, i32 714485925, i32 1409399824, i32 480276525, i32 1], [7 x i32] [i32 -222438276, i32 -8, i32 -249647534, i32 -121945826, i32 1968753944, i32 480276525, i32 0], [7 x i32] [i32 -1, i32 -219517534, i32 260885159, i32 1536213799, i32 -208705333, i32 0, i32 -75184098]], [4 x [7 x i32]] [[7 x i32] [i32 -1, i32 1968753944, i32 -8, i32 -1, i32 -4, i32 -1144561322, i32 -1988703198], [7 x i32] [i32 1, i32 -1275815954, i32 1968753944, i32 9, i32 1, i32 0, i32 714485925], [7 x i32] [i32 -7, i32 9, i32 -1, i32 -1, i32 -1, i32 -1, i32 0], [7 x i32] [i32 -3, i32 260885159, i32 0, i32 2, i32 2, i32 0, i32 260885159]], [4 x [7 x i32]] [[7 x i32] [i32 -374223729, i32 1, i32 -267129764, i32 1, i32 638490120, i32 -2, i32 -7], [7 x i32] [i32 2, i32 -7, i32 9, i32 -1988703198, i32 -8, i32 -1202100351, i32 0], [7 x i32] [i32 6, i32 -121945826, i32 0, i32 1, i32 -1198821143, i32 -1, i32 -622927138], [7 x i32] [i32 0, i32 0, i32 480276525, i32 2, i32 9, i32 -222438276, i32 1450272345]], [4 x [7 x i32]] [[7 x i32] [i32 -1, i32 -6, i32 -4, i32 -1, i32 260885159, i32 -2114736102, i32 -7], [7 x i32] [i32 -249647534, i32 1409399824, i32 -4, i32 9, i32 -1202100351, i32 1536213799, i32 282406024], [7 x i32] [i32 1, i32 -275053103, i32 -1, i32 1, i32 480276525, i32 -1275815954, i32 1], [7 x i32] [i32 282406024, i32 -219517534, i32 1450272345, i32 -2114736102, i32 -1198821143, i32 714485925, i32 -8]]], align 16
@.str.6 = constant [14 x i8] c"g_97[i][j][k]\00", align 1
@.str.7 = constant [22 x i8] c"index = [%d][%d][%d]\0A\00", align 1
@g_113 = global i16 0, align 2
@.str.8 = constant [6 x i8] c"g_113\00", align 1
@.str.9 = constant [6 x i8] c"g_141\00", align 1
@.str.10 = constant [6 x i8] c"g_151\00", align 1
@g_161 = global [7 x i32] [i32 2085047158, i32 2085047158, i32 2085047158, i32 2085047158, i32 2085047158, i32 2085047158, i32 2085047158], align 16
@.str.11 = constant [9 x i8] c"g_161[i]\00", align 1
@.str.12 = constant [14 x i8] c"index = [%d]\0A\00", align 1
@g_246 = global i32 0, align 4
@.str.13 = constant [6 x i8] c"g_246\00", align 1
@g_249 = global i16 -20983, align 2
@.str.14 = constant [6 x i8] c"g_249\00", align 1
@g_295 = global i32 0, align 4
@.str.15 = constant [6 x i8] c"g_295\00", align 1
@.str.16 = constant [6 x i8] c"g_384\00", align 1
@.str.17 = constant [6 x i8] c"g_472\00", align 1
@g_671 = global i1 false, align 8
@.str.18 = constant [6 x i8] c"g_671\00", align 1
@g_724 = global i32 -1567174280, align 4
@.str.19 = constant [6 x i8] c"g_724\00", align 1
@.str.20 = constant [6 x i8] c"g_931\00", align 1
@.str.21 = constant [6 x i8] c"g_979\00", align 1
@g_987 = global i16 -21921, align 2
@.str.22 = constant [6 x i8] c"g_987\00", align 1
@g_1103 = global i16 14594, align 2
@.str.23 = constant [7 x i8] c"g_1103\00", align 1
@g_1137 = constant [10 x [6 x [2 x i8]]] [[6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"], [6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"], [6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"], [6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"], [6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"], [6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"], [6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"], [6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"], [6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"], [6 x [2 x i8]] [[2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD", [2 x i8] c"\CD\FF", [2 x i8] c"\CD\CD", [2 x i8] c"\FF\CD"]], align 16
@.str.24 = constant [16 x i8] c"g_1137[i][j][k]\00", align 1
@crc32_context = global i32 -1, align 4
@crc32_tab = global [256 x i32] zeroinitializer, align 16
@g_40 = global ptr @g_41, align 8
@g_731 = global [5 x ptr] [ptr @g_39, ptr @g_39, ptr @g_39, ptr @g_39, ptr @g_39], align 16
@g_894 = global ptr @g_246, align 8
@g_624 = global ptr @g_113, align 8
@g_730 = global ptr getelementptr inbounds nuw (i8, ptr @g_731, i64 16), align 8
@g_1135 = global ptr @g_39, align 8
@g_715 = global ptr @g_521, align 8
@g_1136 = global ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 12), align 8
@g_521 = global ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 12), align 8
@g_995 = global ptr @g_295, align 8
@g_807 = constant ptr @g_113, align 8
@.str.40 = constant [36 x i8] c"...checksum after hashing %s : %lX\0A\00", align 1
@.str.41 = constant [15 x i8] c"checksum = %X\0A\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) #0 {
  %3 = icmp eq i32 %0, 2
  br i1 %3, label %sub_0, label %vector.ph

sub_0:                                            ; preds = %2
  %4 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %5 = load ptr, ptr %4, align 8, !tbaa !9
  %6 = load i8, ptr %5, align 1
  %.not187 = icmp eq i8 %6, 49
  br i1 %.not187, label %sub_1, label %.tail

sub_1:                                            ; preds = %sub_0
  %7 = getelementptr inbounds nuw i8, ptr %5, i64 1
  %8 = load i8, ptr %7, align 1
  %9 = icmp ne i8 %8, 0
  br label %.tail

.tail:                                            ; preds = %sub_1, %sub_0
  %10 = phi i1 [ true, %sub_0 ], [ %9, %sub_1 ]
  %not. = xor i1 %10, true
  %spec.select62 = zext i1 %not. to i32
  br label %vector.ph

vector.ph:                                        ; preds = %.tail, %2
  %.not = phi i1 [ true, %2 ], [ %10, %.tail ]
  %.0 = phi i32 [ 0, %2 ], [ %spec.select62, %.tail ]
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %vec.ind = phi <4 x i32> [ <i32 0, i32 1, i32 2, i32 3>, %vector.ph ], [ %vec.ind.next, %vector.body ]
  %11 = and <4 x i32> %vec.ind, splat (i32 1)
  %12 = icmp eq <4 x i32> %11, zeroinitializer
  %13 = lshr <4 x i32> %vec.ind, splat (i32 1)
  %14 = xor <4 x i32> %13, splat (i32 -306674912)
  %15 = select <4 x i1> %12, <4 x i32> %13, <4 x i32> %14
  %16 = and <4 x i32> %15, splat (i32 1)
  %17 = icmp eq <4 x i32> %16, zeroinitializer
  %18 = lshr <4 x i32> %15, splat (i32 1)
  %19 = xor <4 x i32> %18, splat (i32 -306674912)
  %20 = select <4 x i1> %17, <4 x i32> %18, <4 x i32> %19
  %21 = and <4 x i32> %20, splat (i32 1)
  %22 = icmp eq <4 x i32> %21, zeroinitializer
  %23 = lshr <4 x i32> %20, splat (i32 1)
  %24 = xor <4 x i32> %23, splat (i32 -306674912)
  %25 = select <4 x i1> %22, <4 x i32> %23, <4 x i32> %24
  %26 = and <4 x i32> %25, splat (i32 1)
  %27 = icmp eq <4 x i32> %26, zeroinitializer
  %28 = lshr <4 x i32> %25, splat (i32 1)
  %29 = xor <4 x i32> %28, splat (i32 -306674912)
  %30 = select <4 x i1> %27, <4 x i32> %28, <4 x i32> %29
  %31 = and <4 x i32> %30, splat (i32 1)
  %32 = icmp eq <4 x i32> %31, zeroinitializer
  %33 = lshr <4 x i32> %30, splat (i32 1)
  %34 = xor <4 x i32> %33, splat (i32 -306674912)
  %35 = select <4 x i1> %32, <4 x i32> %33, <4 x i32> %34
  %36 = and <4 x i32> %35, splat (i32 1)
  %37 = icmp eq <4 x i32> %36, zeroinitializer
  %38 = lshr <4 x i32> %35, splat (i32 1)
  %39 = xor <4 x i32> %38, splat (i32 -306674912)
  %40 = select <4 x i1> %37, <4 x i32> %38, <4 x i32> %39
  %41 = and <4 x i32> %40, splat (i32 1)
  %42 = icmp eq <4 x i32> %41, zeroinitializer
  %43 = lshr <4 x i32> %40, splat (i32 1)
  %44 = xor <4 x i32> %43, splat (i32 -306674912)
  %45 = select <4 x i1> %42, <4 x i32> %43, <4 x i32> %44
  %46 = and <4 x i32> %45, splat (i32 1)
  %47 = icmp eq <4 x i32> %46, zeroinitializer
  %48 = lshr <4 x i32> %45, splat (i32 1)
  %49 = xor <4 x i32> %48, splat (i32 -306674912)
  %50 = select <4 x i1> %47, <4 x i32> %48, <4 x i32> %49
  %51 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %index
  store <4 x i32> %50, ptr %51, align 16, !tbaa !12
  %index.next = add nuw i64 %index, 4
  %vec.ind.next = add <4 x i32> %vec.ind, splat (i32 4)
  %52 = icmp eq i64 %index.next, 256
  br i1 %52, label %crc32_gentab.exit, label %vector.body, !llvm.loop !13

crc32_gentab.exit:                                ; preds = %vector.body
  %53 = load i32, ptr @g_3, align 4, !tbaa !12
  %54 = mul i32 %53, 249
  %55 = and i32 %54, 255
  %56 = sub nsw i32 0, %55
  %57 = load i32, ptr @g_39, align 4, !tbaa !12
  %58 = or i32 %57, -7
  store i32 %58, ptr @g_39, align 4, !tbaa !12
  %59 = load volatile ptr, ptr @g_40, align 8, !tbaa !17
  %60 = load i32, ptr %59, align 4, !tbaa !12
  %61 = xor i32 %60, %56
  %62 = xor i32 %61, %58
  store i32 %62, ptr %59, align 4, !tbaa !12
  %63 = load i32, ptr @g_41, align 4, !tbaa !12
  %64 = load i32, ptr @g_3, align 4, !tbaa !12
  %65 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %65, align 2, !tbaa !21
  %66 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %66, align 2, !tbaa !21
  %67 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %67, align 2, !tbaa !21
  %68 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %68, align 2, !tbaa !21
  %69 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %69, align 2, !tbaa !21
  %70 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %70, align 2, !tbaa !21
  %71 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %71, align 2, !tbaa !21
  %72 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %72, align 2, !tbaa !21
  %73 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %73, align 2, !tbaa !21
  %74 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %74, align 2, !tbaa !21
  %75 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %75, align 2, !tbaa !21
  %76 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %76, align 2, !tbaa !21
  %77 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %77, align 2, !tbaa !21
  %78 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %78, align 2, !tbaa !21
  %79 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %79, align 2, !tbaa !21
  %80 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %80, align 2, !tbaa !21
  %81 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %81, align 2, !tbaa !21
  %82 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %82, align 2, !tbaa !21
  %83 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %83, align 2, !tbaa !21
  %84 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %84, align 2, !tbaa !21
  %85 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %85, align 2, !tbaa !21
  store i1 true, ptr @g_62, align 2
  %86 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %86, align 2, !tbaa !21
  %87 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %87, align 2, !tbaa !21
  %88 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %88, align 2, !tbaa !21
  %89 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %89, align 2, !tbaa !21
  %90 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %90, align 2, !tbaa !21
  %91 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %91, align 2, !tbaa !21
  %92 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %92, align 2, !tbaa !21
  store i1 true, ptr @g_671, align 8
  store i32 7, ptr @g_246, align 4, !tbaa !12
  %93 = load volatile ptr, ptr @g_730, align 8, !tbaa !23
  store i32 4, ptr @g_39, align 4, !tbaa !12
  %94 = and i32 %64, 65535
  %95 = icmp uge i32 %63, %94
  %96 = zext i1 %95 to i32
  store i32 %96, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  store i32 12, ptr @g_3, align 4, !tbaa !12
  %.not.i.i = icmp eq i32 %63, 0
  br i1 %.not.i.i, label %.preheader1.us.i.i.preheader, label %.preheader1.i.i

.preheader1.us.i.i.preheader:                     ; preds = %crc32_gentab.exit
  %g_3.promoted = load i32, ptr @g_3, align 4
  br label %.preheader1.us.i.i

97:                                               ; preds = %.preheader1.us.i.i
  %98 = shl i32 %101, 16
  %sext.us.i.i = add i32 %98, -589824
  %99 = ashr exact i32 %sext.us.i.i, 16
  store i32 %99, ptr @g_3, align 4, !tbaa !12
  %100 = icmp sgt i32 %99, -19
  br i1 %100, label %.preheader1.us.i.i.backedge, label %func_42.exit.i

.preheader1.us.i.i:                               ; preds = %.preheader1.us.i.i.backedge, %.preheader1.us.i.i.preheader
  %101 = phi i32 [ %g_3.promoted, %.preheader1.us.i.i.preheader ], [ %145, %.preheader1.us.i.i.backedge ]
  %.0274.us.i.i = phi i8 [ 28, %.preheader1.us.i.i.preheader ], [ %.0274.us.i.i.be, %.preheader1.us.i.i.backedge ]
  %102 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %102, align 4, !tbaa !12
  %103 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %103, align 4, !tbaa !12
  %104 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %104, align 4, !tbaa !12
  %105 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %105, align 4, !tbaa !12
  %106 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %106, align 4, !tbaa !12
  %107 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %107, align 4, !tbaa !12
  %108 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %108, align 4, !tbaa !12
  %109 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %109, align 4, !tbaa !12
  %110 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %110, align 4, !tbaa !12
  %111 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %111, align 4, !tbaa !12
  %112 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %112, align 4, !tbaa !12
  %113 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %113, align 4, !tbaa !12
  %114 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %114, align 4, !tbaa !12
  %115 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %115, align 4, !tbaa !12
  %116 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %116, align 4, !tbaa !12
  %117 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %117, align 4, !tbaa !12
  %118 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %118, align 4, !tbaa !12
  %119 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %119, align 4, !tbaa !12
  %120 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %120, align 4, !tbaa !12
  %121 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %121, align 4, !tbaa !12
  %122 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %122, align 4, !tbaa !12
  %123 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %123, align 4, !tbaa !12
  %124 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %124, align 4, !tbaa !12
  %125 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %125, align 4, !tbaa !12
  %126 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %126, align 4, !tbaa !12
  %127 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %127, align 4, !tbaa !12
  %128 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %128, align 4, !tbaa !12
  %129 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %129, align 4, !tbaa !12
  %130 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %130, align 4, !tbaa !12
  %131 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %131, align 4, !tbaa !12
  %132 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %132, align 4, !tbaa !12
  %133 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %133, align 4, !tbaa !12
  %134 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %134, align 4, !tbaa !12
  %135 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %135, align 4, !tbaa !12
  %136 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %136, align 4, !tbaa !12
  %137 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %137, align 4, !tbaa !12
  %138 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %138, align 4, !tbaa !12
  %139 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %139, align 4, !tbaa !12
  %140 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %140, align 4, !tbaa !12
  %141 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %141, align 4, !tbaa !12
  %142 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %142, align 4, !tbaa !12
  %143 = add nsw i8 %.0274.us.i.i, -7
  %144 = icmp samesign ugt i8 %.0274.us.i.i, 3
  br i1 %144, label %.preheader1.us.i.i.backedge, label %97

.preheader1.us.i.i.backedge:                      ; preds = %.preheader1.us.i.i, %97
  %145 = phi i32 [ %101, %.preheader1.us.i.i ], [ %99, %97 ]
  %.0274.us.i.i.be = phi i8 [ %143, %.preheader1.us.i.i ], [ 28, %97 ]
  br label %.preheader1.us.i.i, !llvm.loop !26

.preheader1.i.i:                                  ; preds = %.preheader1.i.i, %crc32_gentab.exit
  %.0274.i.i = phi i8 [ %187, %.preheader1.i.i ], [ 28, %crc32_gentab.exit ]
  %146 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %146, align 4, !tbaa !12
  %147 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %147, align 4, !tbaa !12
  %148 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %148, align 4, !tbaa !12
  %149 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %149, align 4, !tbaa !12
  %150 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %150, align 4, !tbaa !12
  %151 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %151, align 4, !tbaa !12
  %152 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %152, align 4, !tbaa !12
  %153 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %153, align 4, !tbaa !12
  %154 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %154, align 4, !tbaa !12
  %155 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %155, align 4, !tbaa !12
  %156 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %156, align 4, !tbaa !12
  %157 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %157, align 4, !tbaa !12
  %158 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %158, align 4, !tbaa !12
  %159 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %159, align 4, !tbaa !12
  %160 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %160, align 4, !tbaa !12
  %161 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %161, align 4, !tbaa !12
  %162 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %162, align 4, !tbaa !12
  %163 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %163, align 4, !tbaa !12
  %164 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %164, align 4, !tbaa !12
  %165 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %165, align 4, !tbaa !12
  %166 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %166, align 4, !tbaa !12
  %167 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %167, align 4, !tbaa !12
  %168 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %168, align 4, !tbaa !12
  %169 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %169, align 4, !tbaa !12
  %170 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %170, align 4, !tbaa !12
  %171 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %171, align 4, !tbaa !12
  %172 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %172, align 4, !tbaa !12
  %173 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %173, align 4, !tbaa !12
  %174 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %174, align 4, !tbaa !12
  %175 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %175, align 4, !tbaa !12
  %176 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %176, align 4, !tbaa !12
  %177 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %177, align 4, !tbaa !12
  %178 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %178, align 4, !tbaa !12
  %179 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %179, align 4, !tbaa !12
  %180 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %180, align 4, !tbaa !12
  %181 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %181, align 4, !tbaa !12
  %182 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %182, align 4, !tbaa !12
  %183 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %183, align 4, !tbaa !12
  %184 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %184, align 4, !tbaa !12
  %185 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %185, align 4, !tbaa !12
  %186 = load volatile ptr, ptr @g_995, align 8, !tbaa !17
  store i32 0, ptr %186, align 4, !tbaa !12
  %187 = add nsw i8 %.0274.i.i, -7
  %188 = icmp samesign ugt i8 %.0274.i.i, 3
  br i1 %188, label %.preheader1.i.i, label %func_42.exit.i, !llvm.loop !27

func_42.exit.i:                                   ; preds = %.preheader1.i.i, %97
  store i32 -1327533208, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %g_1103.promoted146.i = load i16, ptr @g_1103, align 2, !tbaa !21
  store i32 0, ptr @g_724, align 4, !tbaa !12
  %g_724.promoted = load i32, ptr @g_724, align 4
  br label %.preheader137.i

.preheader137.i:                                  ; preds = %.preheader137.i, %func_42.exit.i
  %189 = phi i32 [ %g_724.promoted, %func_42.exit.i ], [ %343, %.preheader137.i ]
  %g_1103.promoted147148.i = phi i16 [ %g_1103.promoted146.i, %func_42.exit.i ], [ %290, %.preheader137.i ]
  %190 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %191 = sub i32 591305385, %190
  %192 = or i32 %191, -979165643
  %193 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %192, ptr %193, align 4, !tbaa !12
  %194 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %195 = sub i32 591305385, %194
  %196 = or i32 %195, -979165643
  %197 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %196, ptr %197, align 4, !tbaa !12
  %198 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %199 = sub i32 591305385, %198
  %200 = or i32 %199, -979165643
  %201 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %200, ptr %201, align 4, !tbaa !12
  %202 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %203 = sub i32 591305385, %202
  %204 = or i32 %203, -979165643
  %205 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %204, ptr %205, align 4, !tbaa !12
  %206 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %207 = sub i32 591305385, %206
  %208 = or i32 %207, -979165643
  %209 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %208, ptr %209, align 4, !tbaa !12
  %210 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %211 = sub i32 591305385, %210
  %212 = or i32 %211, -979165643
  %213 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %212, ptr %213, align 4, !tbaa !12
  %214 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %215 = sub i32 591305385, %214
  %216 = or i32 %215, -979165643
  %217 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %216, ptr %217, align 4, !tbaa !12
  %218 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %219 = sub i32 591305385, %218
  %220 = or i32 %219, -979165643
  %221 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %220, ptr %221, align 4, !tbaa !12
  %222 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %223 = sub i32 591305385, %222
  %224 = or i32 %223, -979165643
  %225 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %224, ptr %225, align 4, !tbaa !12
  %226 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %227 = sub i32 591305385, %226
  %228 = or i32 %227, -979165643
  %229 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %228, ptr %229, align 4, !tbaa !12
  %230 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %231 = sub i32 591305385, %230
  %232 = or i32 %231, -979165643
  %233 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %232, ptr %233, align 4, !tbaa !12
  %234 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %235 = sub i32 591305385, %234
  %236 = or i32 %235, -979165643
  %237 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %236, ptr %237, align 4, !tbaa !12
  %238 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %239 = sub i32 591305385, %238
  %240 = or i32 %239, -979165643
  %241 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %240, ptr %241, align 4, !tbaa !12
  %242 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %243 = sub i32 591305385, %242
  %244 = or i32 %243, -979165643
  %245 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %244, ptr %245, align 4, !tbaa !12
  %246 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %247 = sub i32 591305385, %246
  %248 = or i32 %247, -979165643
  %249 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %248, ptr %249, align 4, !tbaa !12
  %250 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %251 = sub i32 591305385, %250
  %252 = or i32 %251, -979165643
  %253 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %252, ptr %253, align 4, !tbaa !12
  %254 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %255 = sub i32 591305385, %254
  %256 = or i32 %255, -979165643
  %257 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %256, ptr %257, align 4, !tbaa !12
  %258 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %259 = sub i32 591305385, %258
  %260 = or i32 %259, -979165643
  %261 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %260, ptr %261, align 4, !tbaa !12
  %262 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %263 = sub i32 591305385, %262
  %264 = or i32 %263, -979165643
  %265 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %264, ptr %265, align 4, !tbaa !12
  %266 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %267 = sub i32 591305385, %266
  %268 = or i32 %267, -979165643
  %269 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %268, ptr %269, align 4, !tbaa !12
  %270 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %271 = sub i32 591305385, %270
  %272 = or i32 %271, -979165643
  %273 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %272, ptr %273, align 4, !tbaa !12
  %274 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %275 = sub i32 591305385, %274
  %276 = or i32 %275, -979165643
  %277 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %276, ptr %277, align 4, !tbaa !12
  %278 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %279 = sub i32 591305385, %278
  %280 = or i32 %279, -979165643
  %281 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %280, ptr %281, align 4, !tbaa !12
  %282 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %283 = sub i32 591305385, %282
  %284 = or i32 %283, -979165643
  %285 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %284, ptr %285, align 4, !tbaa !12
  %286 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %287 = sub i32 591305385, %286
  %288 = or i32 %287, -979165643
  %289 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %288, ptr %289, align 4, !tbaa !12
  %290 = add i16 %g_1103.promoted147148.i, -6
  store i16 %290, ptr @g_1103, align 2, !tbaa !21
  %291 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %292 = sub i32 591305385, %291
  %293 = or i32 %292, -979165643
  %294 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %293, ptr %294, align 4, !tbaa !12
  %295 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %296 = sub i32 591305385, %295
  %297 = or i32 %296, -979165643
  %298 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %297, ptr %298, align 4, !tbaa !12
  %299 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %300 = sub i32 591305385, %299
  %301 = or i32 %300, -979165643
  %302 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %301, ptr %302, align 4, !tbaa !12
  %303 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %304 = sub i32 591305385, %303
  %305 = or i32 %304, -979165643
  %306 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %305, ptr %306, align 4, !tbaa !12
  %307 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %308 = sub i32 591305385, %307
  %309 = or i32 %308, -979165643
  %310 = load volatile ptr, ptr @g_894, align 8, !tbaa !17
  store i32 %309, ptr %310, align 4, !tbaa !12
  %311 = load volatile ptr, ptr @g_624, align 8, !tbaa !19
  %312 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %312, align 2, !tbaa !21
  %313 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %313, align 2, !tbaa !21
  %314 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %314, align 2, !tbaa !21
  %315 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %315, align 2, !tbaa !21
  %316 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %316, align 2, !tbaa !21
  %317 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %317, align 2, !tbaa !21
  %318 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %318, align 2, !tbaa !21
  %319 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %319, align 2, !tbaa !21
  %320 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %320, align 2, !tbaa !21
  %321 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %321, align 2, !tbaa !21
  %322 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %322, align 2, !tbaa !21
  %323 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %323, align 2, !tbaa !21
  %324 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %324, align 2, !tbaa !21
  %325 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %325, align 2, !tbaa !21
  %326 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %326, align 2, !tbaa !21
  %327 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %327, align 2, !tbaa !21
  %328 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %328, align 2, !tbaa !21
  %329 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %329, align 2, !tbaa !21
  %330 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %330, align 2, !tbaa !21
  %331 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %331, align 2, !tbaa !21
  %332 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %332, align 2, !tbaa !21
  store i1 true, ptr @g_62, align 2
  %333 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %333, align 2, !tbaa !21
  %334 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %334, align 2, !tbaa !21
  %335 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %335, align 2, !tbaa !21
  %336 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %336, align 2, !tbaa !21
  %337 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %337, align 2, !tbaa !21
  %338 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %338, align 2, !tbaa !21
  %339 = load volatile ptr, ptr @g_807, align 8, !tbaa !19
  store i16 -1, ptr %339, align 2, !tbaa !21
  store i1 true, ptr @g_671, align 8
  store i32 7, ptr @g_246, align 4, !tbaa !12
  store i32 -9, ptr @g_3, align 4, !tbaa !12
  %340 = load volatile ptr, ptr @g_730, align 8, !tbaa !23
  %341 = load ptr, ptr %340, align 8, !tbaa !17
  %342 = load volatile ptr, ptr @g_730, align 8, !tbaa !23
  store ptr %341, ptr %342, align 8, !tbaa !17
  store ptr %341, ptr @g_1135, align 8, !tbaa !17
  %343 = add i32 %189, 1
  store i32 %343, ptr @g_724, align 4, !tbaa !12
  %344 = icmp ult i32 %343, 52
  br i1 %344, label %.preheader137.i, label %func_29.exit, !llvm.loop !28

func_29.exit:                                     ; preds = %.preheader137.i
  %345 = load volatile ptr, ptr @g_715, align 8, !tbaa !23
  %346 = load ptr, ptr %345, align 8, !tbaa !17
  store ptr %346, ptr @g_1136, align 8, !tbaa !17
  tail call fastcc void @transparent_crc(i64 noundef -9, ptr noundef nonnull @.str.1, i32 noundef %.0)
  %347 = load i32, ptr @g_39, align 4, !tbaa !12
  %348 = zext i32 %347 to i64
  tail call fastcc void @transparent_crc(i64 noundef %348, ptr noundef nonnull @.str.2, i32 noundef %.0)
  %349 = load i32, ptr @g_41, align 4, !tbaa !12
  %350 = zext i32 %349 to i64
  tail call fastcc void @transparent_crc(i64 noundef %350, ptr noundef nonnull @.str.3, i32 noundef %.0)
  %.b = load i1, ptr @g_62, align 2
  %351 = select i1 %.b, i64 0, i64 53587
  tail call fastcc void @transparent_crc(i64 noundef %351, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %352 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %353 = lshr i32 %352, 8
  %354 = and i32 %352, 255
  %355 = xor i32 %354, 19
  %356 = zext nneg i32 %355 to i64
  %357 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %356
  %358 = load i32, ptr %357, align 4, !tbaa !12
  %359 = xor i32 %353, %358
  %360 = lshr i32 %359, 8
  %361 = and i32 %359, 255
  %362 = zext nneg i32 %361 to i64
  %363 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %362
  %364 = load i32, ptr %363, align 4, !tbaa !12
  %365 = xor i32 %360, %364
  %366 = lshr i32 %365, 8
  %367 = and i32 %365, 255
  %368 = zext nneg i32 %367 to i64
  %369 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %368
  %370 = load i32, ptr %369, align 4, !tbaa !12
  %371 = xor i32 %366, %370
  %372 = lshr i32 %371, 8
  %373 = and i32 %371, 255
  %374 = zext nneg i32 %373 to i64
  %375 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %374
  %376 = load i32, ptr %375, align 4, !tbaa !12
  %377 = xor i32 %372, %376
  %378 = lshr i32 %377, 8
  %379 = and i32 %377, 255
  %380 = zext nneg i32 %379 to i64
  %381 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %380
  %382 = load i32, ptr %381, align 4, !tbaa !12
  %383 = xor i32 %378, %382
  %384 = lshr i32 %383, 8
  %385 = and i32 %383, 255
  %386 = zext nneg i32 %385 to i64
  %387 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %386
  %388 = load i32, ptr %387, align 4, !tbaa !12
  %389 = xor i32 %384, %388
  %390 = lshr i32 %389, 8
  %391 = and i32 %389, 255
  %392 = zext nneg i32 %391 to i64
  %393 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %392
  %394 = load i32, ptr %393, align 4, !tbaa !12
  %395 = xor i32 %390, %394
  %396 = lshr i32 %395, 8
  %397 = and i32 %395, 255
  %.tr.i20.masked.i.i = zext nneg i32 %397 to i64
  %398 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i
  %399 = load i32, ptr %398, align 4, !tbaa !12
  %400 = xor i32 %396, %399
  store i32 %400, ptr @crc32_context, align 4, !tbaa !12
  %.not.i64 = icmp eq i32 %.0, 0
  br i1 %.not.i64, label %.preheader163.preheader, label %401

401:                                              ; preds = %func_29.exit
  %402 = xor i32 %400, -1
  %403 = zext i32 %402 to i64
  %404 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.5, i64 noundef %403)
  br label %.preheader163.preheader

.preheader163.preheader:                          ; preds = %401, %func_29.exit
  br label %.preheader163

.preheader163:                                    ; preds = %657, %.preheader163.preheader
  %indvars.iv198 = phi i64 [ %indvars.iv.next199, %657 ], [ 0, %.preheader163.preheader ]
  %405 = getelementptr inbounds nuw [112 x i8], ptr @g_97, i64 %indvars.iv198
  %406 = trunc nuw nsw i64 %indvars.iv198 to i32
  br label %407

407:                                              ; preds = %467, %.preheader163
  %indvars.iv = phi i64 [ 0, %.preheader163 ], [ %indvars.iv.next, %467 ]
  %408 = getelementptr inbounds nuw [4 x i8], ptr %405, i64 %indvars.iv
  %409 = load i32, ptr %408, align 4, !tbaa !12
  %410 = sext i32 %409 to i64
  %411 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %412 = lshr i32 %411, 8
  %.tr.i.i.i65 = zext i32 %411 to i64
  %.narrow.i.i.i66 = xor i64 %.tr.i.i.i65, %410
  %413 = and i64 %.narrow.i.i.i66, 255
  %414 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %413
  %415 = load i32, ptr %414, align 4, !tbaa !12
  %416 = xor i32 %412, %415
  %417 = lshr i64 %410, 8
  %418 = lshr i32 %416, 8
  %.tr.i8.i.i67 = zext i32 %416 to i64
  %.narrow.i9.i.i = xor i64 %417, %.tr.i8.i.i67
  %419 = and i64 %.narrow.i9.i.i, 255
  %420 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %419
  %421 = load i32, ptr %420, align 4, !tbaa !12
  %422 = xor i32 %418, %421
  %423 = lshr i64 %410, 16
  %424 = lshr i32 %422, 8
  %.tr.i10.i.i68 = zext i32 %422 to i64
  %.narrow.i11.i.i = xor i64 %423, %.tr.i10.i.i68
  %425 = and i64 %.narrow.i11.i.i, 255
  %426 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %425
  %427 = load i32, ptr %426, align 4, !tbaa !12
  %428 = xor i32 %424, %427
  %429 = lshr i64 %410, 24
  %430 = lshr i32 %428, 8
  %.tr.i12.i.i69 = zext i32 %428 to i64
  %.narrow.i13.i.i = xor i64 %429, %.tr.i12.i.i69
  %431 = and i64 %.narrow.i13.i.i, 255
  %432 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %431
  %433 = load i32, ptr %432, align 4, !tbaa !12
  %434 = xor i32 %430, %433
  %435 = lshr i64 %410, 32
  %436 = lshr i32 %434, 8
  %.tr.i14.i.i70 = zext i32 %434 to i64
  %.narrow.i15.i.i = xor i64 %435, %.tr.i14.i.i70
  %437 = and i64 %.narrow.i15.i.i, 255
  %438 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %437
  %439 = load i32, ptr %438, align 4, !tbaa !12
  %440 = xor i32 %436, %439
  %441 = lshr i64 %410, 40
  %442 = lshr i32 %440, 8
  %.tr.i16.i.i71 = zext i32 %440 to i64
  %.narrow.i17.i.i = xor i64 %441, %.tr.i16.i.i71
  %443 = and i64 %.narrow.i17.i.i, 255
  %444 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %443
  %445 = load i32, ptr %444, align 4, !tbaa !12
  %446 = xor i32 %442, %445
  %447 = lshr i64 %410, 48
  %448 = lshr i32 %446, 8
  %.tr.i18.i.i72 = zext i32 %446 to i64
  %.narrow.i19.i.i = xor i64 %447, %.tr.i18.i.i72
  %449 = and i64 %.narrow.i19.i.i, 255
  %450 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %449
  %451 = load i32, ptr %450, align 4, !tbaa !12
  %452 = xor i32 %448, %451
  %453 = lshr i64 %410, 56
  %454 = lshr i32 %452, 8
  %455 = and i32 %452, 255
  %.tr.i20.masked.i.i73 = zext nneg i32 %455 to i64
  %456 = xor i64 %453, %.tr.i20.masked.i.i73
  %457 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %456
  %458 = load i32, ptr %457, align 4, !tbaa !12
  %459 = xor i32 %454, %458
  store i32 %459, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i64, label %transparent_crc.exit75, label %460

460:                                              ; preds = %407
  %461 = xor i32 %459, -1
  %462 = zext i32 %461 to i64
  %463 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.6, i64 noundef %462)
  br label %transparent_crc.exit75

transparent_crc.exit75:                           ; preds = %460, %407
  br i1 %.not, label %467, label %464

464:                                              ; preds = %transparent_crc.exit75
  %465 = trunc nuw nsw i64 %indvars.iv to i32
  %466 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, i32 noundef %406, i32 noundef 0, i32 noundef %465)
  br label %467

467:                                              ; preds = %464, %transparent_crc.exit75
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, 7
  br i1 %exitcond.not, label %.preheader162.1, label %407, !llvm.loop !29

.preheader162.1:                                  ; preds = %467
  %468 = getelementptr inbounds nuw i8, ptr %405, i64 28
  %469 = trunc nuw nsw i64 %indvars.iv198 to i32
  br label %470

470:                                              ; preds = %530, %.preheader162.1
  %indvars.iv.1 = phi i64 [ 0, %.preheader162.1 ], [ %indvars.iv.next.1, %530 ]
  %471 = getelementptr inbounds nuw [4 x i8], ptr %468, i64 %indvars.iv.1
  %472 = load i32, ptr %471, align 4, !tbaa !12
  %473 = sext i32 %472 to i64
  %474 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %475 = lshr i32 %474, 8
  %.tr.i.i.i65.1 = zext i32 %474 to i64
  %.narrow.i.i.i66.1 = xor i64 %.tr.i.i.i65.1, %473
  %476 = and i64 %.narrow.i.i.i66.1, 255
  %477 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %476
  %478 = load i32, ptr %477, align 4, !tbaa !12
  %479 = xor i32 %475, %478
  %480 = lshr i64 %473, 8
  %481 = lshr i32 %479, 8
  %.tr.i8.i.i67.1 = zext i32 %479 to i64
  %.narrow.i9.i.i.1 = xor i64 %480, %.tr.i8.i.i67.1
  %482 = and i64 %.narrow.i9.i.i.1, 255
  %483 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %482
  %484 = load i32, ptr %483, align 4, !tbaa !12
  %485 = xor i32 %481, %484
  %486 = lshr i64 %473, 16
  %487 = lshr i32 %485, 8
  %.tr.i10.i.i68.1 = zext i32 %485 to i64
  %.narrow.i11.i.i.1 = xor i64 %486, %.tr.i10.i.i68.1
  %488 = and i64 %.narrow.i11.i.i.1, 255
  %489 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %488
  %490 = load i32, ptr %489, align 4, !tbaa !12
  %491 = xor i32 %487, %490
  %492 = lshr i64 %473, 24
  %493 = lshr i32 %491, 8
  %.tr.i12.i.i69.1 = zext i32 %491 to i64
  %.narrow.i13.i.i.1 = xor i64 %492, %.tr.i12.i.i69.1
  %494 = and i64 %.narrow.i13.i.i.1, 255
  %495 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %494
  %496 = load i32, ptr %495, align 4, !tbaa !12
  %497 = xor i32 %493, %496
  %498 = lshr i64 %473, 32
  %499 = lshr i32 %497, 8
  %.tr.i14.i.i70.1 = zext i32 %497 to i64
  %.narrow.i15.i.i.1 = xor i64 %498, %.tr.i14.i.i70.1
  %500 = and i64 %.narrow.i15.i.i.1, 255
  %501 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %500
  %502 = load i32, ptr %501, align 4, !tbaa !12
  %503 = xor i32 %499, %502
  %504 = lshr i64 %473, 40
  %505 = lshr i32 %503, 8
  %.tr.i16.i.i71.1 = zext i32 %503 to i64
  %.narrow.i17.i.i.1 = xor i64 %504, %.tr.i16.i.i71.1
  %506 = and i64 %.narrow.i17.i.i.1, 255
  %507 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %506
  %508 = load i32, ptr %507, align 4, !tbaa !12
  %509 = xor i32 %505, %508
  %510 = lshr i64 %473, 48
  %511 = lshr i32 %509, 8
  %.tr.i18.i.i72.1 = zext i32 %509 to i64
  %.narrow.i19.i.i.1 = xor i64 %510, %.tr.i18.i.i72.1
  %512 = and i64 %.narrow.i19.i.i.1, 255
  %513 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %512
  %514 = load i32, ptr %513, align 4, !tbaa !12
  %515 = xor i32 %511, %514
  %516 = lshr i64 %473, 56
  %517 = lshr i32 %515, 8
  %518 = and i32 %515, 255
  %.tr.i20.masked.i.i73.1 = zext nneg i32 %518 to i64
  %519 = xor i64 %516, %.tr.i20.masked.i.i73.1
  %520 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %519
  %521 = load i32, ptr %520, align 4, !tbaa !12
  %522 = xor i32 %517, %521
  store i32 %522, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i64, label %transparent_crc.exit75.1, label %523

523:                                              ; preds = %470
  %524 = xor i32 %522, -1
  %525 = zext i32 %524 to i64
  %526 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.6, i64 noundef %525)
  br label %transparent_crc.exit75.1

transparent_crc.exit75.1:                         ; preds = %523, %470
  br i1 %.not, label %530, label %527

527:                                              ; preds = %transparent_crc.exit75.1
  %528 = trunc nuw nsw i64 %indvars.iv.1 to i32
  %529 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, i32 noundef %469, i32 noundef 1, i32 noundef %528)
  br label %530

530:                                              ; preds = %527, %transparent_crc.exit75.1
  %indvars.iv.next.1 = add nuw nsw i64 %indvars.iv.1, 1
  %exitcond.1.not = icmp eq i64 %indvars.iv.next.1, 7
  br i1 %exitcond.1.not, label %.preheader162.2, label %470, !llvm.loop !29

.preheader162.2:                                  ; preds = %530
  %531 = getelementptr inbounds nuw i8, ptr %405, i64 56
  %532 = trunc nuw nsw i64 %indvars.iv198 to i32
  br label %533

533:                                              ; preds = %593, %.preheader162.2
  %indvars.iv.2 = phi i64 [ 0, %.preheader162.2 ], [ %indvars.iv.next.2, %593 ]
  %534 = getelementptr inbounds nuw [4 x i8], ptr %531, i64 %indvars.iv.2
  %535 = load i32, ptr %534, align 4, !tbaa !12
  %536 = sext i32 %535 to i64
  %537 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %538 = lshr i32 %537, 8
  %.tr.i.i.i65.2 = zext i32 %537 to i64
  %.narrow.i.i.i66.2 = xor i64 %.tr.i.i.i65.2, %536
  %539 = and i64 %.narrow.i.i.i66.2, 255
  %540 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %539
  %541 = load i32, ptr %540, align 4, !tbaa !12
  %542 = xor i32 %538, %541
  %543 = lshr i64 %536, 8
  %544 = lshr i32 %542, 8
  %.tr.i8.i.i67.2 = zext i32 %542 to i64
  %.narrow.i9.i.i.2 = xor i64 %543, %.tr.i8.i.i67.2
  %545 = and i64 %.narrow.i9.i.i.2, 255
  %546 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %545
  %547 = load i32, ptr %546, align 4, !tbaa !12
  %548 = xor i32 %544, %547
  %549 = lshr i64 %536, 16
  %550 = lshr i32 %548, 8
  %.tr.i10.i.i68.2 = zext i32 %548 to i64
  %.narrow.i11.i.i.2 = xor i64 %549, %.tr.i10.i.i68.2
  %551 = and i64 %.narrow.i11.i.i.2, 255
  %552 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %551
  %553 = load i32, ptr %552, align 4, !tbaa !12
  %554 = xor i32 %550, %553
  %555 = lshr i64 %536, 24
  %556 = lshr i32 %554, 8
  %.tr.i12.i.i69.2 = zext i32 %554 to i64
  %.narrow.i13.i.i.2 = xor i64 %555, %.tr.i12.i.i69.2
  %557 = and i64 %.narrow.i13.i.i.2, 255
  %558 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %557
  %559 = load i32, ptr %558, align 4, !tbaa !12
  %560 = xor i32 %556, %559
  %561 = lshr i64 %536, 32
  %562 = lshr i32 %560, 8
  %.tr.i14.i.i70.2 = zext i32 %560 to i64
  %.narrow.i15.i.i.2 = xor i64 %561, %.tr.i14.i.i70.2
  %563 = and i64 %.narrow.i15.i.i.2, 255
  %564 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %563
  %565 = load i32, ptr %564, align 4, !tbaa !12
  %566 = xor i32 %562, %565
  %567 = lshr i64 %536, 40
  %568 = lshr i32 %566, 8
  %.tr.i16.i.i71.2 = zext i32 %566 to i64
  %.narrow.i17.i.i.2 = xor i64 %567, %.tr.i16.i.i71.2
  %569 = and i64 %.narrow.i17.i.i.2, 255
  %570 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %569
  %571 = load i32, ptr %570, align 4, !tbaa !12
  %572 = xor i32 %568, %571
  %573 = lshr i64 %536, 48
  %574 = lshr i32 %572, 8
  %.tr.i18.i.i72.2 = zext i32 %572 to i64
  %.narrow.i19.i.i.2 = xor i64 %573, %.tr.i18.i.i72.2
  %575 = and i64 %.narrow.i19.i.i.2, 255
  %576 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %575
  %577 = load i32, ptr %576, align 4, !tbaa !12
  %578 = xor i32 %574, %577
  %579 = lshr i64 %536, 56
  %580 = lshr i32 %578, 8
  %581 = and i32 %578, 255
  %.tr.i20.masked.i.i73.2 = zext nneg i32 %581 to i64
  %582 = xor i64 %579, %.tr.i20.masked.i.i73.2
  %583 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %582
  %584 = load i32, ptr %583, align 4, !tbaa !12
  %585 = xor i32 %580, %584
  store i32 %585, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i64, label %transparent_crc.exit75.2, label %586

586:                                              ; preds = %533
  %587 = xor i32 %585, -1
  %588 = zext i32 %587 to i64
  %589 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.6, i64 noundef %588)
  br label %transparent_crc.exit75.2

transparent_crc.exit75.2:                         ; preds = %586, %533
  br i1 %.not, label %593, label %590

590:                                              ; preds = %transparent_crc.exit75.2
  %591 = trunc nuw nsw i64 %indvars.iv.2 to i32
  %592 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, i32 noundef %532, i32 noundef 2, i32 noundef %591)
  br label %593

593:                                              ; preds = %590, %transparent_crc.exit75.2
  %indvars.iv.next.2 = add nuw nsw i64 %indvars.iv.2, 1
  %exitcond.2.not = icmp eq i64 %indvars.iv.next.2, 7
  br i1 %exitcond.2.not, label %.preheader162.3, label %533, !llvm.loop !29

.preheader162.3:                                  ; preds = %593
  %594 = getelementptr inbounds nuw i8, ptr %405, i64 84
  %595 = trunc nuw nsw i64 %indvars.iv198 to i32
  br label %596

596:                                              ; preds = %656, %.preheader162.3
  %indvars.iv.3 = phi i64 [ 0, %.preheader162.3 ], [ %indvars.iv.next.3, %656 ]
  %597 = getelementptr inbounds nuw [4 x i8], ptr %594, i64 %indvars.iv.3
  %598 = load i32, ptr %597, align 4, !tbaa !12
  %599 = sext i32 %598 to i64
  %600 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %601 = lshr i32 %600, 8
  %.tr.i.i.i65.3 = zext i32 %600 to i64
  %.narrow.i.i.i66.3 = xor i64 %.tr.i.i.i65.3, %599
  %602 = and i64 %.narrow.i.i.i66.3, 255
  %603 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %602
  %604 = load i32, ptr %603, align 4, !tbaa !12
  %605 = xor i32 %601, %604
  %606 = lshr i64 %599, 8
  %607 = lshr i32 %605, 8
  %.tr.i8.i.i67.3 = zext i32 %605 to i64
  %.narrow.i9.i.i.3 = xor i64 %606, %.tr.i8.i.i67.3
  %608 = and i64 %.narrow.i9.i.i.3, 255
  %609 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %608
  %610 = load i32, ptr %609, align 4, !tbaa !12
  %611 = xor i32 %607, %610
  %612 = lshr i64 %599, 16
  %613 = lshr i32 %611, 8
  %.tr.i10.i.i68.3 = zext i32 %611 to i64
  %.narrow.i11.i.i.3 = xor i64 %612, %.tr.i10.i.i68.3
  %614 = and i64 %.narrow.i11.i.i.3, 255
  %615 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %614
  %616 = load i32, ptr %615, align 4, !tbaa !12
  %617 = xor i32 %613, %616
  %618 = lshr i64 %599, 24
  %619 = lshr i32 %617, 8
  %.tr.i12.i.i69.3 = zext i32 %617 to i64
  %.narrow.i13.i.i.3 = xor i64 %618, %.tr.i12.i.i69.3
  %620 = and i64 %.narrow.i13.i.i.3, 255
  %621 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %620
  %622 = load i32, ptr %621, align 4, !tbaa !12
  %623 = xor i32 %619, %622
  %624 = lshr i64 %599, 32
  %625 = lshr i32 %623, 8
  %.tr.i14.i.i70.3 = zext i32 %623 to i64
  %.narrow.i15.i.i.3 = xor i64 %624, %.tr.i14.i.i70.3
  %626 = and i64 %.narrow.i15.i.i.3, 255
  %627 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %626
  %628 = load i32, ptr %627, align 4, !tbaa !12
  %629 = xor i32 %625, %628
  %630 = lshr i64 %599, 40
  %631 = lshr i32 %629, 8
  %.tr.i16.i.i71.3 = zext i32 %629 to i64
  %.narrow.i17.i.i.3 = xor i64 %630, %.tr.i16.i.i71.3
  %632 = and i64 %.narrow.i17.i.i.3, 255
  %633 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %632
  %634 = load i32, ptr %633, align 4, !tbaa !12
  %635 = xor i32 %631, %634
  %636 = lshr i64 %599, 48
  %637 = lshr i32 %635, 8
  %.tr.i18.i.i72.3 = zext i32 %635 to i64
  %.narrow.i19.i.i.3 = xor i64 %636, %.tr.i18.i.i72.3
  %638 = and i64 %.narrow.i19.i.i.3, 255
  %639 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %638
  %640 = load i32, ptr %639, align 4, !tbaa !12
  %641 = xor i32 %637, %640
  %642 = lshr i64 %599, 56
  %643 = lshr i32 %641, 8
  %644 = and i32 %641, 255
  %.tr.i20.masked.i.i73.3 = zext nneg i32 %644 to i64
  %645 = xor i64 %642, %.tr.i20.masked.i.i73.3
  %646 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %645
  %647 = load i32, ptr %646, align 4, !tbaa !12
  %648 = xor i32 %643, %647
  store i32 %648, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i64, label %transparent_crc.exit75.3, label %649

649:                                              ; preds = %596
  %650 = xor i32 %648, -1
  %651 = zext i32 %650 to i64
  %652 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.6, i64 noundef %651)
  br label %transparent_crc.exit75.3

transparent_crc.exit75.3:                         ; preds = %649, %596
  br i1 %.not, label %656, label %653

653:                                              ; preds = %transparent_crc.exit75.3
  %654 = trunc nuw nsw i64 %indvars.iv.3 to i32
  %655 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, i32 noundef %595, i32 noundef 3, i32 noundef %654)
  br label %656

656:                                              ; preds = %653, %transparent_crc.exit75.3
  %indvars.iv.next.3 = add nuw nsw i64 %indvars.iv.3, 1
  %exitcond.3.not = icmp eq i64 %indvars.iv.next.3, 7
  br i1 %exitcond.3.not, label %657, label %596, !llvm.loop !29

657:                                              ; preds = %656
  %indvars.iv.next199 = add nuw nsw i64 %indvars.iv198, 1
  %exitcond201.not = icmp eq i64 %indvars.iv.next199, 9
  br i1 %exitcond201.not, label %658, label %.preheader163, !llvm.loop !30

658:                                              ; preds = %657
  %659 = load i16, ptr @g_113, align 2, !tbaa !21
  %660 = sext i16 %659 to i64
  tail call fastcc void @transparent_crc(i64 noundef %660, ptr noundef nonnull @.str.8, i32 noundef %.0)
  %661 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %662 = lshr i32 %661, 8
  %663 = and i32 %661, 255
  %664 = zext nneg i32 %663 to i64
  %665 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %664
  %666 = load i32, ptr %665, align 4, !tbaa !12
  %667 = xor i32 %662, %666
  %668 = lshr i32 %667, 8
  %669 = and i32 %667, 255
  %670 = zext nneg i32 %669 to i64
  %671 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %670
  %672 = load i32, ptr %671, align 4, !tbaa !12
  %673 = xor i32 %668, %672
  %674 = lshr i32 %673, 8
  %675 = and i32 %673, 255
  %676 = zext nneg i32 %675 to i64
  %677 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %676
  %678 = load i32, ptr %677, align 4, !tbaa !12
  %679 = xor i32 %674, %678
  %680 = lshr i32 %679, 8
  %681 = and i32 %679, 255
  %682 = zext nneg i32 %681 to i64
  %683 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %682
  %684 = load i32, ptr %683, align 4, !tbaa !12
  %685 = xor i32 %680, %684
  %686 = lshr i32 %685, 8
  %687 = and i32 %685, 255
  %688 = zext nneg i32 %687 to i64
  %689 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %688
  %690 = load i32, ptr %689, align 4, !tbaa !12
  %691 = xor i32 %686, %690
  %692 = lshr i32 %691, 8
  %693 = and i32 %691, 255
  %694 = zext nneg i32 %693 to i64
  %695 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %694
  %696 = load i32, ptr %695, align 4, !tbaa !12
  %697 = xor i32 %692, %696
  %698 = lshr i32 %697, 8
  %699 = and i32 %697, 255
  %700 = zext nneg i32 %699 to i64
  %701 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %700
  %702 = load i32, ptr %701, align 4, !tbaa !12
  %703 = xor i32 %698, %702
  %704 = lshr i32 %703, 8
  %705 = and i32 %703, 255
  %.tr.i20.masked.i.i90 = zext nneg i32 %705 to i64
  %706 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i90
  %707 = load i32, ptr %706, align 4, !tbaa !12
  %708 = xor i32 %704, %707
  store i32 %708, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i64, label %transparent_crc.exit92, label %709

709:                                              ; preds = %658
  %710 = xor i32 %708, -1
  %711 = zext i32 %710 to i64
  %712 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.9, i64 noundef %711)
  br label %transparent_crc.exit92

transparent_crc.exit92:                           ; preds = %709, %658
  tail call fastcc void @transparent_crc(i64 noundef -11, ptr noundef nonnull @.str.10, i32 noundef %.0)
  %713 = load i32, ptr @g_161, align 16, !tbaa !12
  %714 = sext i32 %713 to i64
  tail call fastcc void @transparent_crc(i64 noundef %714, ptr noundef nonnull @.str.11, i32 noundef %.0)
  br i1 %.not, label %transparent_crc.exit92.split.us.preheader, label %transparent_crc.exit92.split.preheader

transparent_crc.exit92.split.preheader:           ; preds = %transparent_crc.exit92
  %715 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, i32 noundef 0)
  %716 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 4), align 4, !tbaa !12
  %717 = sext i32 %716 to i64
  tail call fastcc void @transparent_crc(i64 noundef %717, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %718 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, i32 noundef 1)
  %719 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %720 = sext i32 %719 to i64
  tail call fastcc void @transparent_crc(i64 noundef %720, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %721 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, i32 noundef 2)
  %722 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 12), align 4, !tbaa !12
  %723 = sext i32 %722 to i64
  tail call fastcc void @transparent_crc(i64 noundef %723, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %724 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, i32 noundef 3)
  %725 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 16), align 16, !tbaa !12
  %726 = sext i32 %725 to i64
  tail call fastcc void @transparent_crc(i64 noundef %726, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %727 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, i32 noundef 4)
  %728 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 20), align 4, !tbaa !12
  %729 = sext i32 %728 to i64
  tail call fastcc void @transparent_crc(i64 noundef %729, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %730 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, i32 noundef 5)
  %731 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 24), align 8, !tbaa !12
  %732 = sext i32 %731 to i64
  tail call fastcc void @transparent_crc(i64 noundef %732, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %733 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, i32 noundef 6)
  br label %.split.us

transparent_crc.exit92.split.us.preheader:        ; preds = %transparent_crc.exit92
  %734 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 4), align 4, !tbaa !12
  %735 = sext i32 %734 to i64
  tail call fastcc void @transparent_crc(i64 noundef %735, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %736 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 8), align 8, !tbaa !12
  %737 = sext i32 %736 to i64
  tail call fastcc void @transparent_crc(i64 noundef %737, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %738 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 12), align 4, !tbaa !12
  %739 = sext i32 %738 to i64
  tail call fastcc void @transparent_crc(i64 noundef %739, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %740 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 16), align 16, !tbaa !12
  %741 = sext i32 %740 to i64
  tail call fastcc void @transparent_crc(i64 noundef %741, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %742 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 20), align 4, !tbaa !12
  %743 = sext i32 %742 to i64
  tail call fastcc void @transparent_crc(i64 noundef %743, ptr noundef nonnull @.str.11, i32 noundef %.0)
  %744 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_161, i64 24), align 8, !tbaa !12
  %745 = sext i32 %744 to i64
  tail call fastcc void @transparent_crc(i64 noundef %745, ptr noundef nonnull @.str.11, i32 noundef %.0)
  br label %.split.us

.split.us:                                        ; preds = %transparent_crc.exit92.split.us.preheader, %transparent_crc.exit92.split.preheader
  %746 = load i32, ptr @g_246, align 4, !tbaa !12
  %747 = zext i32 %746 to i64
  tail call fastcc void @transparent_crc(i64 noundef %747, ptr noundef nonnull @.str.13, i32 noundef %.0)
  %748 = load volatile i16, ptr @g_249, align 2, !tbaa !21
  %749 = sext i16 %748 to i64
  tail call fastcc void @transparent_crc(i64 noundef %749, ptr noundef nonnull @.str.14, i32 noundef %.0)
  %750 = load i32, ptr @g_295, align 4, !tbaa !12
  %751 = sext i32 %750 to i64
  tail call fastcc void @transparent_crc(i64 noundef %751, ptr noundef nonnull @.str.15, i32 noundef %.0)
  %752 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %753 = lshr i32 %752, 8
  %754 = and i32 %752, 255
  %755 = xor i32 %754, 110
  %756 = zext nneg i32 %755 to i64
  %757 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %756
  %758 = load i32, ptr %757, align 4, !tbaa !12
  %759 = xor i32 %753, %758
  %760 = lshr i32 %759, 8
  %761 = and i32 %759, 255
  %762 = zext nneg i32 %761 to i64
  %763 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %762
  %764 = load i32, ptr %763, align 4, !tbaa !12
  %765 = xor i32 %760, %764
  %766 = lshr i32 %765, 8
  %767 = and i32 %765, 255
  %768 = zext nneg i32 %767 to i64
  %769 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %768
  %770 = load i32, ptr %769, align 4, !tbaa !12
  %771 = xor i32 %766, %770
  %772 = lshr i32 %771, 8
  %773 = and i32 %771, 255
  %774 = zext nneg i32 %773 to i64
  %775 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %774
  %776 = load i32, ptr %775, align 4, !tbaa !12
  %777 = xor i32 %772, %776
  %778 = lshr i32 %777, 8
  %779 = and i32 %777, 255
  %780 = zext nneg i32 %779 to i64
  %781 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %780
  %782 = load i32, ptr %781, align 4, !tbaa !12
  %783 = xor i32 %778, %782
  %784 = lshr i32 %783, 8
  %785 = and i32 %783, 255
  %786 = zext nneg i32 %785 to i64
  %787 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %786
  %788 = load i32, ptr %787, align 4, !tbaa !12
  %789 = xor i32 %784, %788
  %790 = lshr i32 %789, 8
  %791 = and i32 %789, 255
  %792 = zext nneg i32 %791 to i64
  %793 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %792
  %794 = load i32, ptr %793, align 4, !tbaa !12
  %795 = xor i32 %790, %794
  %796 = lshr i32 %795, 8
  %797 = and i32 %795, 255
  %.tr.i20.masked.i.i107 = zext nneg i32 %797 to i64
  %798 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i107
  %799 = load i32, ptr %798, align 4, !tbaa !12
  %800 = xor i32 %796, %799
  store i32 %800, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i64, label %transparent_crc.exit109, label %801

801:                                              ; preds = %.split.us
  %802 = xor i32 %800, -1
  %803 = zext i32 %802 to i64
  %804 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.16, i64 noundef %803)
  %.pre = load i32, ptr @crc32_context, align 4, !tbaa !12
  br label %transparent_crc.exit109

transparent_crc.exit109:                          ; preds = %801, %.split.us
  %805 = phi i32 [ %800, %.split.us ], [ %.pre, %801 ]
  %806 = lshr i32 %805, 8
  %807 = and i32 %805, 255
  %808 = xor i32 %807, 5
  %809 = zext nneg i32 %808 to i64
  %810 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %809
  %811 = load i32, ptr %810, align 4, !tbaa !12
  %812 = xor i32 %806, %811
  %813 = lshr i32 %812, 8
  %814 = and i32 %812, 255
  %815 = xor i32 %814, 171
  %816 = zext nneg i32 %815 to i64
  %817 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %816
  %818 = load i32, ptr %817, align 4, !tbaa !12
  %819 = xor i32 %813, %818
  %820 = lshr i32 %819, 8
  %821 = and i32 %819, 255
  %822 = xor i32 %821, 154
  %823 = zext nneg i32 %822 to i64
  %824 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %823
  %825 = load i32, ptr %824, align 4, !tbaa !12
  %826 = xor i32 %820, %825
  %827 = lshr i32 %826, 8
  %828 = and i32 %826, 255
  %829 = xor i32 %828, 48
  %830 = zext nneg i32 %829 to i64
  %831 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %830
  %832 = load i32, ptr %831, align 4, !tbaa !12
  %833 = xor i32 %827, %832
  %834 = lshr i32 %833, 8
  %835 = and i32 %833, 255
  %836 = xor i32 %835, 42
  %837 = zext nneg i32 %836 to i64
  %838 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %837
  %839 = load i32, ptr %838, align 4, !tbaa !12
  %840 = xor i32 %834, %839
  %841 = lshr i32 %840, 8
  %842 = and i32 %840, 255
  %843 = xor i32 %842, 237
  %844 = zext nneg i32 %843 to i64
  %845 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %844
  %846 = load i32, ptr %845, align 4, !tbaa !12
  %847 = xor i32 %841, %846
  %848 = lshr i32 %847, 8
  %849 = and i32 %847, 255
  %850 = xor i32 %849, 196
  %851 = zext nneg i32 %850 to i64
  %852 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %851
  %853 = load i32, ptr %852, align 4, !tbaa !12
  %854 = xor i32 %848, %853
  %855 = lshr i32 %854, 8
  %856 = and i32 %854, 255
  %857 = xor i32 %856, 169
  %858 = zext nneg i32 %857 to i64
  %859 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %858
  %860 = load i32, ptr %859, align 4, !tbaa !12
  %861 = xor i32 %855, %860
  store i32 %861, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i64, label %transparent_crc.exit126, label %862

862:                                              ; preds = %transparent_crc.exit109
  %863 = xor i32 %861, -1
  %864 = zext i32 %863 to i64
  %865 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.17, i64 noundef %864)
  br label %transparent_crc.exit126

transparent_crc.exit126:                          ; preds = %862, %transparent_crc.exit109
  %.b245 = load i1, ptr @g_671, align 8
  %866 = select i1 %.b245, i64 4, i64 1
  tail call fastcc void @transparent_crc(i64 noundef %866, ptr noundef nonnull @.str.18, i32 noundef %.0)
  %867 = load i32, ptr @g_724, align 4, !tbaa !12
  %868 = zext i32 %867 to i64
  tail call fastcc void @transparent_crc(i64 noundef %868, ptr noundef nonnull @.str.19, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 6, ptr noundef nonnull @.str.20, i32 noundef %.0)
  %869 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %870 = lshr i32 %869, 8
  %871 = and i32 %869, 255
  %872 = xor i32 %871, 126
  %873 = zext nneg i32 %872 to i64
  %874 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %873
  %875 = load i32, ptr %874, align 4, !tbaa !12
  %876 = xor i32 %870, %875
  %877 = lshr i32 %876, 8
  %878 = and i32 %876, 255
  %879 = zext nneg i32 %878 to i64
  %880 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %879
  %881 = load i32, ptr %880, align 4, !tbaa !12
  %882 = xor i32 %877, %881
  %883 = lshr i32 %882, 8
  %884 = and i32 %882, 255
  %885 = zext nneg i32 %884 to i64
  %886 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %885
  %887 = load i32, ptr %886, align 4, !tbaa !12
  %888 = xor i32 %883, %887
  %889 = lshr i32 %888, 8
  %890 = and i32 %888, 255
  %891 = zext nneg i32 %890 to i64
  %892 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %891
  %893 = load i32, ptr %892, align 4, !tbaa !12
  %894 = xor i32 %889, %893
  %895 = lshr i32 %894, 8
  %896 = and i32 %894, 255
  %897 = zext nneg i32 %896 to i64
  %898 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %897
  %899 = load i32, ptr %898, align 4, !tbaa !12
  %900 = xor i32 %895, %899
  %901 = lshr i32 %900, 8
  %902 = and i32 %900, 255
  %903 = zext nneg i32 %902 to i64
  %904 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %903
  %905 = load i32, ptr %904, align 4, !tbaa !12
  %906 = xor i32 %901, %905
  %907 = lshr i32 %906, 8
  %908 = and i32 %906, 255
  %909 = zext nneg i32 %908 to i64
  %910 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %909
  %911 = load i32, ptr %910, align 4, !tbaa !12
  %912 = xor i32 %907, %911
  %913 = lshr i32 %912, 8
  %914 = and i32 %912, 255
  %.tr.i20.masked.i.i141 = zext nneg i32 %914 to i64
  %915 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i141
  %916 = load i32, ptr %915, align 4, !tbaa !12
  %917 = xor i32 %913, %916
  store i32 %917, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i64, label %transparent_crc.exit143.split.us.critedge, label %transparent_crc.exit143

transparent_crc.exit143:                          ; preds = %transparent_crc.exit126
  %918 = xor i32 %917, -1
  %919 = zext i32 %918 to i64
  %920 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.21, i64 noundef %919)
  %921 = load volatile i16, ptr @g_987, align 2, !tbaa !21
  %922 = sext i16 %921 to i64
  tail call fastcc void @transparent_crc(i64 noundef %922, ptr noundef nonnull @.str.22, i32 noundef 1)
  %923 = load i16, ptr @g_1103, align 2, !tbaa !21
  %924 = zext i16 %923 to i64
  tail call fastcc void @transparent_crc(i64 noundef %924, ptr noundef nonnull @.str.23, i32 noundef 1)
  br label %.preheader161

transparent_crc.exit143.split.us.critedge:        ; preds = %transparent_crc.exit126
  %925 = load volatile i16, ptr @g_987, align 2, !tbaa !21
  %926 = sext i16 %925 to i64
  tail call fastcc void @transparent_crc(i64 noundef %926, ptr noundef nonnull @.str.22, i32 noundef 0)
  %927 = load i16, ptr @g_1103, align 2, !tbaa !21
  %928 = zext i16 %927 to i64
  tail call fastcc void @transparent_crc(i64 noundef %928, ptr noundef nonnull @.str.23, i32 noundef 0)
  br i1 %.not, label %transparent_crc.exit143.split.us.split.us, label %.preheader161.us

transparent_crc.exit143.split.us.split.us:        ; preds = %transparent_crc.exit143.split.us.critedge
  %crc32_context.promoted = load i32, ptr @crc32_context, align 4, !tbaa !12
  br label %.preheader161.us.us

.preheader161.us.us:                              ; preds = %.split175.us.split.us.us.us, %transparent_crc.exit143.split.us.split.us
  %indvars.iv239 = phi i64 [ %indvars.iv.next240, %.split175.us.split.us.us.us ], [ 0, %transparent_crc.exit143.split.us.split.us ]
  %.lcssa176.us.lcssa.us.us186 = phi i32 [ %1031, %.split175.us.split.us.us.us ], [ %crc32_context.promoted, %transparent_crc.exit143.split.us.split.us ]
  %929 = getelementptr inbounds nuw [12 x i8], ptr @g_1137, i64 %indvars.iv239
  br label %.preheader.us.us.us.us

.preheader.us.us.us.us:                           ; preds = %.preheader.us.us.us.us, %.preheader161.us.us
  %indvars.iv235 = phi i64 [ %indvars.iv.next236, %.preheader.us.us.us.us ], [ 0, %.preheader161.us.us ]
  %.lcssa176.us177.us.us = phi i32 [ %1031, %.preheader.us.us.us.us ], [ %.lcssa176.us.lcssa.us.us186, %.preheader161.us.us ]
  %930 = getelementptr inbounds nuw [2 x i8], ptr %929, i64 %indvars.iv235
  %931 = load i8, ptr %930, align 2, !tbaa !31
  %932 = lshr i32 %.lcssa176.us177.us.us, 8
  %933 = and i32 %.lcssa176.us177.us.us, 255
  %934 = zext i8 %931 to i32
  %935 = xor i32 %933, %934
  %936 = zext nneg i32 %935 to i64
  %937 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %936
  %938 = load i32, ptr %937, align 4, !tbaa !12
  %939 = xor i32 %932, %938
  %940 = lshr i32 %939, 8
  %941 = and i32 %939, 255
  %942 = zext nneg i32 %941 to i64
  %943 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %942
  %944 = load i32, ptr %943, align 4, !tbaa !12
  %945 = xor i32 %940, %944
  %946 = lshr i32 %945, 8
  %947 = and i32 %945, 255
  %948 = zext nneg i32 %947 to i64
  %949 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %948
  %950 = load i32, ptr %949, align 4, !tbaa !12
  %951 = xor i32 %946, %950
  %952 = lshr i32 %951, 8
  %953 = and i32 %951, 255
  %954 = zext nneg i32 %953 to i64
  %955 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %954
  %956 = load i32, ptr %955, align 4, !tbaa !12
  %957 = xor i32 %952, %956
  %958 = lshr i32 %957, 8
  %959 = and i32 %957, 255
  %960 = zext nneg i32 %959 to i64
  %961 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %960
  %962 = load i32, ptr %961, align 4, !tbaa !12
  %963 = xor i32 %958, %962
  %964 = lshr i32 %963, 8
  %965 = and i32 %963, 255
  %966 = zext nneg i32 %965 to i64
  %967 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %966
  %968 = load i32, ptr %967, align 4, !tbaa !12
  %969 = xor i32 %964, %968
  %970 = lshr i32 %969, 8
  %971 = and i32 %969, 255
  %972 = zext nneg i32 %971 to i64
  %973 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %972
  %974 = load i32, ptr %973, align 4, !tbaa !12
  %975 = xor i32 %970, %974
  %976 = lshr i32 %975, 8
  %977 = and i32 %975, 255
  %.tr.i20.masked.i.i158.us.us.us.us.us.us = zext nneg i32 %977 to i64
  %978 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i158.us.us.us.us.us.us
  %979 = load i32, ptr %978, align 4, !tbaa !12
  %980 = xor i32 %976, %979
  %981 = getelementptr inbounds nuw i8, ptr %930, i64 1
  %982 = load i8, ptr %981, align 1, !tbaa !31
  %983 = lshr i32 %980, 8
  %984 = and i32 %980, 255
  %985 = zext i8 %982 to i32
  %986 = xor i32 %984, %985
  %987 = zext nneg i32 %986 to i64
  %988 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %987
  %989 = load i32, ptr %988, align 4, !tbaa !12
  %990 = xor i32 %983, %989
  %991 = lshr i32 %990, 8
  %992 = and i32 %990, 255
  %993 = zext nneg i32 %992 to i64
  %994 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %993
  %995 = load i32, ptr %994, align 4, !tbaa !12
  %996 = xor i32 %991, %995
  %997 = lshr i32 %996, 8
  %998 = and i32 %996, 255
  %999 = zext nneg i32 %998 to i64
  %1000 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %999
  %1001 = load i32, ptr %1000, align 4, !tbaa !12
  %1002 = xor i32 %997, %1001
  %1003 = lshr i32 %1002, 8
  %1004 = and i32 %1002, 255
  %1005 = zext nneg i32 %1004 to i64
  %1006 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1005
  %1007 = load i32, ptr %1006, align 4, !tbaa !12
  %1008 = xor i32 %1003, %1007
  %1009 = lshr i32 %1008, 8
  %1010 = and i32 %1008, 255
  %1011 = zext nneg i32 %1010 to i64
  %1012 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1011
  %1013 = load i32, ptr %1012, align 4, !tbaa !12
  %1014 = xor i32 %1009, %1013
  %1015 = lshr i32 %1014, 8
  %1016 = and i32 %1014, 255
  %1017 = zext nneg i32 %1016 to i64
  %1018 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1017
  %1019 = load i32, ptr %1018, align 4, !tbaa !12
  %1020 = xor i32 %1015, %1019
  %1021 = lshr i32 %1020, 8
  %1022 = and i32 %1020, 255
  %1023 = zext nneg i32 %1022 to i64
  %1024 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1023
  %1025 = load i32, ptr %1024, align 4, !tbaa !12
  %1026 = xor i32 %1021, %1025
  %1027 = lshr i32 %1026, 8
  %1028 = and i32 %1026, 255
  %.tr.i20.masked.i.i158.us.us.us.us.us.us.1 = zext nneg i32 %1028 to i64
  %1029 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i158.us.us.us.us.us.us.1
  %1030 = load i32, ptr %1029, align 4, !tbaa !12
  %1031 = xor i32 %1027, %1030
  %indvars.iv.next236 = add nuw nsw i64 %indvars.iv235, 1
  %exitcond238.not = icmp eq i64 %indvars.iv.next236, 6
  br i1 %exitcond238.not, label %.split175.us.split.us.us.us, label %.preheader.us.us.us.us, !llvm.loop !32

.split175.us.split.us.us.us:                      ; preds = %.preheader.us.us.us.us
  %indvars.iv.next240 = add nuw nsw i64 %indvars.iv239, 1
  %exitcond242.not = icmp eq i64 %indvars.iv.next240, 10
  br i1 %exitcond242.not, label %.split185.us.split.us, label %.preheader161.us.us, !llvm.loop !33

.split185.us.split.us:                            ; preds = %.split175.us.split.us.us.us
  store i32 %1031, ptr @crc32_context, align 4, !tbaa !12
  br label %.split185.us

.preheader161.us:                                 ; preds = %.split175.us.split.us182, %transparent_crc.exit143.split.us.critedge
  %indvars.iv228 = phi i64 [ %indvars.iv.next229, %.split175.us.split.us182 ], [ 0, %transparent_crc.exit143.split.us.critedge ]
  %1032 = getelementptr inbounds nuw [12 x i8], ptr @g_1137, i64 %indvars.iv228
  %1033 = trunc nuw nsw i64 %indvars.iv228 to i32
  br label %.preheader.us.us180

.preheader.us.us180:                              ; preds = %.preheader.us.us180, %.preheader161.us
  %indvars.iv224 = phi i64 [ 0, %.preheader161.us ], [ %indvars.iv.next225, %.preheader.us.us180 ]
  %1034 = getelementptr inbounds nuw [2 x i8], ptr %1032, i64 %indvars.iv224
  %1035 = load i8, ptr %1034, align 2, !tbaa !31
  %1036 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %1037 = lshr i32 %1036, 8
  %1038 = and i32 %1036, 255
  %1039 = zext i8 %1035 to i32
  %1040 = xor i32 %1038, %1039
  %1041 = zext nneg i32 %1040 to i64
  %1042 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1041
  %1043 = load i32, ptr %1042, align 4, !tbaa !12
  %1044 = xor i32 %1037, %1043
  %1045 = lshr i32 %1044, 8
  %1046 = and i32 %1044, 255
  %1047 = zext nneg i32 %1046 to i64
  %1048 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1047
  %1049 = load i32, ptr %1048, align 4, !tbaa !12
  %1050 = xor i32 %1045, %1049
  %1051 = lshr i32 %1050, 8
  %1052 = and i32 %1050, 255
  %1053 = zext nneg i32 %1052 to i64
  %1054 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1053
  %1055 = load i32, ptr %1054, align 4, !tbaa !12
  %1056 = xor i32 %1051, %1055
  %1057 = lshr i32 %1056, 8
  %1058 = and i32 %1056, 255
  %1059 = zext nneg i32 %1058 to i64
  %1060 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1059
  %1061 = load i32, ptr %1060, align 4, !tbaa !12
  %1062 = xor i32 %1057, %1061
  %1063 = lshr i32 %1062, 8
  %1064 = and i32 %1062, 255
  %1065 = zext nneg i32 %1064 to i64
  %1066 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1065
  %1067 = load i32, ptr %1066, align 4, !tbaa !12
  %1068 = xor i32 %1063, %1067
  %1069 = lshr i32 %1068, 8
  %1070 = and i32 %1068, 255
  %1071 = zext nneg i32 %1070 to i64
  %1072 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1071
  %1073 = load i32, ptr %1072, align 4, !tbaa !12
  %1074 = xor i32 %1069, %1073
  %1075 = lshr i32 %1074, 8
  %1076 = and i32 %1074, 255
  %1077 = zext nneg i32 %1076 to i64
  %1078 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1077
  %1079 = load i32, ptr %1078, align 4, !tbaa !12
  %1080 = xor i32 %1075, %1079
  %1081 = lshr i32 %1080, 8
  %1082 = and i32 %1080, 255
  %.tr.i20.masked.i.i158.us.us.us = zext nneg i32 %1082 to i64
  %1083 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i158.us.us.us
  %1084 = load i32, ptr %1083, align 4, !tbaa !12
  %1085 = xor i32 %1081, %1084
  store i32 %1085, ptr @crc32_context, align 4, !tbaa !12
  %1086 = trunc nuw nsw i64 %indvars.iv224 to i32
  %1087 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, i32 noundef %1033, i32 noundef %1086, i32 noundef 0)
  %1088 = getelementptr inbounds nuw i8, ptr %1034, i64 1
  %1089 = load i8, ptr %1088, align 1, !tbaa !31
  %1090 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %1091 = lshr i32 %1090, 8
  %1092 = and i32 %1090, 255
  %1093 = zext i8 %1089 to i32
  %1094 = xor i32 %1092, %1093
  %1095 = zext nneg i32 %1094 to i64
  %1096 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1095
  %1097 = load i32, ptr %1096, align 4, !tbaa !12
  %1098 = xor i32 %1091, %1097
  %1099 = lshr i32 %1098, 8
  %1100 = and i32 %1098, 255
  %1101 = zext nneg i32 %1100 to i64
  %1102 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1101
  %1103 = load i32, ptr %1102, align 4, !tbaa !12
  %1104 = xor i32 %1099, %1103
  %1105 = lshr i32 %1104, 8
  %1106 = and i32 %1104, 255
  %1107 = zext nneg i32 %1106 to i64
  %1108 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1107
  %1109 = load i32, ptr %1108, align 4, !tbaa !12
  %1110 = xor i32 %1105, %1109
  %1111 = lshr i32 %1110, 8
  %1112 = and i32 %1110, 255
  %1113 = zext nneg i32 %1112 to i64
  %1114 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1113
  %1115 = load i32, ptr %1114, align 4, !tbaa !12
  %1116 = xor i32 %1111, %1115
  %1117 = lshr i32 %1116, 8
  %1118 = and i32 %1116, 255
  %1119 = zext nneg i32 %1118 to i64
  %1120 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1119
  %1121 = load i32, ptr %1120, align 4, !tbaa !12
  %1122 = xor i32 %1117, %1121
  %1123 = lshr i32 %1122, 8
  %1124 = and i32 %1122, 255
  %1125 = zext nneg i32 %1124 to i64
  %1126 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1125
  %1127 = load i32, ptr %1126, align 4, !tbaa !12
  %1128 = xor i32 %1123, %1127
  %1129 = lshr i32 %1128, 8
  %1130 = and i32 %1128, 255
  %1131 = zext nneg i32 %1130 to i64
  %1132 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1131
  %1133 = load i32, ptr %1132, align 4, !tbaa !12
  %1134 = xor i32 %1129, %1133
  %1135 = lshr i32 %1134, 8
  %1136 = and i32 %1134, 255
  %.tr.i20.masked.i.i158.us.us.us.1 = zext nneg i32 %1136 to i64
  %1137 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i158.us.us.us.1
  %1138 = load i32, ptr %1137, align 4, !tbaa !12
  %1139 = xor i32 %1135, %1138
  store i32 %1139, ptr @crc32_context, align 4, !tbaa !12
  %1140 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, i32 noundef %1033, i32 noundef %1086, i32 noundef 1)
  %indvars.iv.next225 = add nuw nsw i64 %indvars.iv224, 1
  %exitcond227.not = icmp eq i64 %indvars.iv.next225, 6
  br i1 %exitcond227.not, label %.split175.us.split.us182, label %.preheader.us.us180, !llvm.loop !32

.split175.us.split.us182:                         ; preds = %.preheader.us.us180
  %indvars.iv.next229 = add nuw nsw i64 %indvars.iv228, 1
  %exitcond231.not = icmp eq i64 %indvars.iv.next229, 10
  br i1 %exitcond231.not, label %.split185.us, label %.preheader161.us, !llvm.loop !33

.preheader161:                                    ; preds = %.split175, %transparent_crc.exit143
  %indvars.iv217 = phi i64 [ 0, %transparent_crc.exit143 ], [ %indvars.iv.next218, %.split175 ]
  %1141 = getelementptr inbounds nuw [12 x i8], ptr @g_1137, i64 %indvars.iv217
  %1142 = trunc nuw nsw i64 %indvars.iv217 to i32
  %1143 = trunc nuw nsw i64 %indvars.iv217 to i32
  br label %.preheader

.preheader:                                       ; preds = %.split172, %.preheader161
  %indvars.iv213 = phi i64 [ 0, %.preheader161 ], [ %indvars.iv.next214, %.split172 ]
  %1144 = getelementptr inbounds nuw [2 x i8], ptr %1141, i64 %indvars.iv213
  %1145 = load i8, ptr %1144, align 2, !tbaa !31
  %1146 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %1147 = lshr i32 %1146, 8
  %1148 = and i32 %1146, 255
  %1149 = zext i8 %1145 to i32
  %1150 = xor i32 %1148, %1149
  %1151 = zext nneg i32 %1150 to i64
  %1152 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1151
  %1153 = load i32, ptr %1152, align 4, !tbaa !12
  %1154 = xor i32 %1147, %1153
  %1155 = lshr i32 %1154, 8
  %1156 = and i32 %1154, 255
  %1157 = zext nneg i32 %1156 to i64
  %1158 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1157
  %1159 = load i32, ptr %1158, align 4, !tbaa !12
  %1160 = xor i32 %1155, %1159
  %1161 = lshr i32 %1160, 8
  %1162 = and i32 %1160, 255
  %1163 = zext nneg i32 %1162 to i64
  %1164 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1163
  %1165 = load i32, ptr %1164, align 4, !tbaa !12
  %1166 = xor i32 %1161, %1165
  %1167 = lshr i32 %1166, 8
  %1168 = and i32 %1166, 255
  %1169 = zext nneg i32 %1168 to i64
  %1170 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1169
  %1171 = load i32, ptr %1170, align 4, !tbaa !12
  %1172 = xor i32 %1167, %1171
  %1173 = lshr i32 %1172, 8
  %1174 = and i32 %1172, 255
  %1175 = zext nneg i32 %1174 to i64
  %1176 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1175
  %1177 = load i32, ptr %1176, align 4, !tbaa !12
  %1178 = xor i32 %1173, %1177
  %1179 = lshr i32 %1178, 8
  %1180 = and i32 %1178, 255
  %1181 = zext nneg i32 %1180 to i64
  %1182 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1181
  %1183 = load i32, ptr %1182, align 4, !tbaa !12
  %1184 = xor i32 %1179, %1183
  %1185 = lshr i32 %1184, 8
  %1186 = and i32 %1184, 255
  %1187 = zext nneg i32 %1186 to i64
  %1188 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1187
  %1189 = load i32, ptr %1188, align 4, !tbaa !12
  %1190 = xor i32 %1185, %1189
  %1191 = lshr i32 %1190, 8
  %1192 = and i32 %1190, 255
  %.tr.i20.masked.i.i158 = zext nneg i32 %1192 to i64
  %1193 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i158
  %1194 = load i32, ptr %1193, align 4, !tbaa !12
  %1195 = xor i32 %1191, %1194
  store i32 %1195, ptr @crc32_context, align 4, !tbaa !12
  %1196 = xor i32 %1195, -1
  %1197 = zext i32 %1196 to i64
  %1198 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.24, i64 noundef %1197)
  br i1 %.not, label %transparent_crc.exit160.1, label %1199

1199:                                             ; preds = %.preheader
  %1200 = trunc nuw nsw i64 %indvars.iv213 to i32
  %1201 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, i32 noundef %1142, i32 noundef %1200, i32 noundef 0)
  br label %transparent_crc.exit160.1

transparent_crc.exit160.1:                        ; preds = %1199, %.preheader
  %1202 = getelementptr inbounds nuw i8, ptr %1144, i64 1
  %1203 = load i8, ptr %1202, align 1, !tbaa !31
  %1204 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %1205 = lshr i32 %1204, 8
  %1206 = and i32 %1204, 255
  %1207 = zext i8 %1203 to i32
  %1208 = xor i32 %1206, %1207
  %1209 = zext nneg i32 %1208 to i64
  %1210 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1209
  %1211 = load i32, ptr %1210, align 4, !tbaa !12
  %1212 = xor i32 %1205, %1211
  %1213 = lshr i32 %1212, 8
  %1214 = and i32 %1212, 255
  %1215 = zext nneg i32 %1214 to i64
  %1216 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1215
  %1217 = load i32, ptr %1216, align 4, !tbaa !12
  %1218 = xor i32 %1213, %1217
  %1219 = lshr i32 %1218, 8
  %1220 = and i32 %1218, 255
  %1221 = zext nneg i32 %1220 to i64
  %1222 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1221
  %1223 = load i32, ptr %1222, align 4, !tbaa !12
  %1224 = xor i32 %1219, %1223
  %1225 = lshr i32 %1224, 8
  %1226 = and i32 %1224, 255
  %1227 = zext nneg i32 %1226 to i64
  %1228 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1227
  %1229 = load i32, ptr %1228, align 4, !tbaa !12
  %1230 = xor i32 %1225, %1229
  %1231 = lshr i32 %1230, 8
  %1232 = and i32 %1230, 255
  %1233 = zext nneg i32 %1232 to i64
  %1234 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1233
  %1235 = load i32, ptr %1234, align 4, !tbaa !12
  %1236 = xor i32 %1231, %1235
  %1237 = lshr i32 %1236, 8
  %1238 = and i32 %1236, 255
  %1239 = zext nneg i32 %1238 to i64
  %1240 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1239
  %1241 = load i32, ptr %1240, align 4, !tbaa !12
  %1242 = xor i32 %1237, %1241
  %1243 = lshr i32 %1242, 8
  %1244 = and i32 %1242, 255
  %1245 = zext nneg i32 %1244 to i64
  %1246 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %1245
  %1247 = load i32, ptr %1246, align 4, !tbaa !12
  %1248 = xor i32 %1243, %1247
  %1249 = lshr i32 %1248, 8
  %1250 = and i32 %1248, 255
  %.tr.i20.masked.i.i158.1 = zext nneg i32 %1250 to i64
  %1251 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i158.1
  %1252 = load i32, ptr %1251, align 4, !tbaa !12
  %1253 = xor i32 %1249, %1252
  store i32 %1253, ptr @crc32_context, align 4, !tbaa !12
  %1254 = xor i32 %1253, -1
  %1255 = zext i32 %1254 to i64
  %1256 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef nonnull @.str.24, i64 noundef %1255)
  br i1 %.not, label %.split172, label %1257

1257:                                             ; preds = %transparent_crc.exit160.1
  %1258 = trunc nuw nsw i64 %indvars.iv213 to i32
  %1259 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, i32 noundef %1143, i32 noundef %1258, i32 noundef 1)
  br label %.split172

.split172:                                        ; preds = %1257, %transparent_crc.exit160.1
  %indvars.iv.next214 = add nuw nsw i64 %indvars.iv213, 1
  %exitcond216.not = icmp eq i64 %indvars.iv.next214, 6
  br i1 %exitcond216.not, label %.split175, label %.preheader, !llvm.loop !32

.split175:                                        ; preds = %.split172
  %indvars.iv.next218 = add nuw nsw i64 %indvars.iv217, 1
  %exitcond220.not = icmp eq i64 %indvars.iv.next218, 10
  br i1 %exitcond220.not, label %.split185.us, label %.preheader161, !llvm.loop !33

.split185.us:                                     ; preds = %.split175, %.split175.us.split.us182, %.split185.us.split.us
  %1260 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %1261 = xor i32 %1260, -1
  %1262 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.41, i32 noundef %1261)
  ret i32 0
}

; Function Attrs: nofree nounwind sspstrong uwtable
define fastcc void @transparent_crc(i64 noundef %0, ptr noundef %1, i32 noundef range(i32 0, 2) %2) #0 {
  %4 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %5 = lshr i32 %4, 8
  %.tr.i.i = zext i32 %4 to i64
  %.narrow.i.i = xor i64 %0, %.tr.i.i
  %6 = and i64 %.narrow.i.i, 255
  %7 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %6
  %8 = load i32, ptr %7, align 4, !tbaa !12
  %9 = xor i32 %5, %8
  %10 = lshr i64 %0, 8
  %11 = lshr i32 %9, 8
  %.tr.i8.i = zext i32 %9 to i64
  %.narrow.i9.i = xor i64 %10, %.tr.i8.i
  %12 = and i64 %.narrow.i9.i, 255
  %13 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %12
  %14 = load i32, ptr %13, align 4, !tbaa !12
  %15 = xor i32 %11, %14
  %16 = lshr i64 %0, 16
  %17 = lshr i32 %15, 8
  %.tr.i10.i = zext i32 %15 to i64
  %.narrow.i11.i = xor i64 %16, %.tr.i10.i
  %18 = and i64 %.narrow.i11.i, 255
  %19 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %18
  %20 = load i32, ptr %19, align 4, !tbaa !12
  %21 = xor i32 %17, %20
  %22 = lshr i64 %0, 24
  %23 = lshr i32 %21, 8
  %.tr.i12.i = zext i32 %21 to i64
  %.narrow.i13.i = xor i64 %22, %.tr.i12.i
  %24 = and i64 %.narrow.i13.i, 255
  %25 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %24
  %26 = load i32, ptr %25, align 4, !tbaa !12
  %27 = xor i32 %23, %26
  %28 = lshr i64 %0, 32
  %29 = lshr i32 %27, 8
  %.tr.i14.i = zext i32 %27 to i64
  %.narrow.i15.i = xor i64 %28, %.tr.i14.i
  %30 = and i64 %.narrow.i15.i, 255
  %31 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %30
  %32 = load i32, ptr %31, align 4, !tbaa !12
  %33 = xor i32 %29, %32
  %34 = lshr i64 %0, 40
  %35 = lshr i32 %33, 8
  %.tr.i16.i = zext i32 %33 to i64
  %.narrow.i17.i = xor i64 %34, %.tr.i16.i
  %36 = and i64 %.narrow.i17.i, 255
  %37 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %36
  %38 = load i32, ptr %37, align 4, !tbaa !12
  %39 = xor i32 %35, %38
  %40 = lshr i64 %0, 48
  %41 = lshr i32 %39, 8
  %.tr.i18.i = zext i32 %39 to i64
  %.narrow.i19.i = xor i64 %40, %.tr.i18.i
  %42 = and i64 %.narrow.i19.i, 255
  %43 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %42
  %44 = load i32, ptr %43, align 4, !tbaa !12
  %45 = xor i32 %41, %44
  %46 = lshr i64 %0, 56
  %47 = lshr i32 %45, 8
  %48 = and i32 %45, 255
  %.tr.i20.masked.i = zext nneg i32 %48 to i64
  %49 = xor i64 %46, %.tr.i20.masked.i
  %50 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %49
  %51 = load i32, ptr %50, align 4, !tbaa !12
  %52 = xor i32 %47, %51
  store i32 %52, ptr @crc32_context, align 4, !tbaa !12
  %.not = icmp eq i32 %2, 0
  br i1 %.not, label %57, label %53

53:                                               ; preds = %3
  %54 = xor i32 %52, -1
  %55 = zext i32 %54 to i64
  %56 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.40, ptr noundef %1, i64 noundef %55)
  br label %57

57:                                               ; preds = %53, %3
  ret void
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) #1

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}
!llvm.errno.tbaa = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{!"clang version 23.1.7"}
!4 = !{!5, !6, i64 0}
!5 = !{!"__libc_errno", !6, i64 0}
!6 = !{!"int", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = !{!10, !10, i64 0}
!10 = !{!"p1 omnipotent char", !11, i64 0}
!11 = !{!"any pointer", !7, i64 0}
!12 = !{!6, !6, i64 0}
!13 = distinct !{!13, !14, !15, !16}
!14 = !{!"llvm.loop.mustprogress"}
!15 = !{!"llvm.loop.isvectorized", i32 1}
!16 = !{!"llvm.loop.unroll.runtime.disable"}
!17 = !{!18, !18, i64 0}
!18 = !{!"p1 int", !11, i64 0}
!19 = !{!20, !20, i64 0}
!20 = !{!"p1 short", !11, i64 0}
!21 = !{!22, !22, i64 0}
!22 = !{!"short", !7, i64 0}
!23 = !{!24, !24, i64 0}
!24 = !{!"p2 int", !25, i64 0}
!25 = !{!"any p2 pointer", !11, i64 0}
!26 = distinct !{!26, !14}
!27 = distinct !{!27, !14}
!28 = distinct !{!28, !14}
!29 = distinct !{!29, !14}
!30 = distinct !{!30, !14}
!31 = !{!7, !7, i64 0}
!32 = distinct !{!32, !14}
!33 = distinct !{!33, !14}
