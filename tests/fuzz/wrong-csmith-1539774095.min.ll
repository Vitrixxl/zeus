; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-66845-4/case.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = constant [2 x i8] c"1\00", align 1
@g_2 = global i1 false, align 4
@.str.1 = constant [4 x i8] c"g_2\00", align 1
@.str.2 = constant [5 x i8] c"g_32\00", align 1
@g_39 = global i32 0, align 4
@.str.3 = constant [5 x i8] c"g_39\00", align 1
@g_50 = global [3 x [3 x [5 x i8]]] [[3 x [5 x i8]] [[5 x i8] c"\01\0833\08", [5 x i8] c"Y\F8\01\06\FF", [5 x i8] c"\01\0833\08"], [3 x [5 x i8]] [[5 x i8] c"Y\F8\01\06\FF", [5 x i8] c"\01\0833\08", [5 x i8] c"Y\F8\01\06\FF"], [3 x [5 x i8]] [[5 x i8] c"\01\0833\08", [5 x i8] c"Y\F8\01\06\FF", [5 x i8] c"\01\0833\08"]], align 16
@.str.4 = constant [14 x i8] c"g_50[i][j][k]\00", align 1
@.str.5 = constant [22 x i8] c"index = [%d][%d][%d]\0A\00", align 1
@.str.6 = constant [5 x i8] c"g_64\00", align 1
@g_73 = global i1 false, align 2
@.str.7 = constant [5 x i8] c"g_73\00", align 1
@.str.8 = constant [8 x i8] c"g_85[i]\00", align 1
@.str.9 = constant [14 x i8] c"index = [%d]\0A\00", align 1
@.str.10 = constant [11 x i8] c"g_99[i][j]\00", align 1
@.str.11 = constant [18 x i8] c"index = [%d][%d]\0A\00", align 1
@.str.12 = constant [9 x i8] c"g_121.f0\00", align 1
@.str.13 = constant [9 x i8] c"g_121.f1\00", align 1
@.str.14 = constant [9 x i8] c"g_121.f2\00", align 1
@.str.15 = constant [9 x i8] c"g_121.f3\00", align 1
@.str.16 = constant [9 x i8] c"g_121.f4\00", align 1
@.str.17 = constant [9 x i8] c"g_121.f5\00", align 1
@.str.18 = constant [9 x i8] c"g_121.f6\00", align 1
@.str.19 = constant [9 x i8] c"g_121.f7\00", align 1
@.str.20 = constant [9 x i8] c"g_138.f0\00", align 1
@.str.21 = constant [6 x i8] c"g_147\00", align 1
@.str.22 = constant [6 x i8] c"g_196\00", align 1
@.str.23 = constant [6 x i8] c"g_226\00", align 1
@.str.24 = constant [9 x i8] c"g_272.f0\00", align 1
@.str.25 = constant [9 x i8] c"g_272.f1\00", align 1
@.str.26 = constant [9 x i8] c"g_272.f2\00", align 1
@.str.27 = constant [9 x i8] c"g_272.f3\00", align 1
@.str.28 = constant [9 x i8] c"g_272.f4\00", align 1
@.str.29 = constant [9 x i8] c"g_272.f5\00", align 1
@.str.30 = constant [9 x i8] c"g_272.f6\00", align 1
@.str.31 = constant [9 x i8] c"g_272.f7\00", align 1
@.str.32 = constant [9 x i8] c"g_272.f8\00", align 1
@.str.33 = constant [6 x i8] c"g_278\00", align 1
@g_280 = constant [8 x [10 x [3 x i64]]] [[10 x [3 x i64]] [[3 x i64] [i64 -5954159977936390688, i64 7487929427362886817, i64 279638058472481232], [3 x i64] [i64 -7437855846050071955, i64 2774833648182305465, i64 -9], [3 x i64] [i64 -1, i64 1, i64 -647586484639242608], [3 x i64] [i64 -5960001307547356852, i64 -7437855846050071955, i64 -9], [3 x i64] [i64 5, i64 8034319374920400019, i64 279638058472481232], [3 x i64] [i64 1483943360225923106, i64 2, i64 -347270215966024902], [3 x i64] [i64 -2562668968014965561, i64 -2531444684958985775, i64 -7340664501120067138], [3 x i64] [i64 -984087024052697726, i64 -1408763990060065345, i64 8099588638312994547], [3 x i64] [i64 -7340664501120067138, i64 2, i64 -470781247252266227], [3 x i64] [i64 1, i64 -1408763990060065345, i64 2]], [10 x [3 x i64]] [[3 x i64] [i64 6412021607783112111, i64 -2531444684958985775, i64 6412021607783112111], [3 x i64] [i64 -1408763990060065345, i64 2, i64 -7437855846050071955], [3 x i64] [i64 -1, i64 8034319374920400019, i64 1], [3 x i64] [i64 2, i64 -7437855846050071955, i64 9022198099498631520], [3 x i64] [i64 -7, i64 1, i64 -140713490915711058], [3 x i64] [i64 2, i64 2774833648182305465, i64 -5960001307547356852], [3 x i64] [i64 -1, i64 7487929427362886817, i64 -6097750012692631247], [3 x i64] [i64 -1408763990060065345, i64 -9, i64 7425339792095974230], [3 x i64] [i64 6412021607783112111, i64 -8434013629778480000, i64 -1], [3 x i64] [i64 1, i64 -3, i64 -7]], [10 x [3 x i64]] [[3 x i64] [i64 -7340664501120067138, i64 7659471366328632373, i64 -1], [3 x i64] [i64 -984087024052697726, i64 7425339792095974230, i64 7425339792095974230], [3 x i64] [i64 -2562668968014965561, i64 0, i64 -6097750012692631247], [3 x i64] [i64 1483943360225923106, i64 -347270215966024902, i64 -5960001307547356852], [3 x i64] [i64 5, i64 -8293409428350036584, i64 -140713490915711058], [3 x i64] [i64 -5960001307547356852, i64 1, i64 9022198099498631520], [3 x i64] [i64 -3, i64 8034319374920400019, i64 6412021607783112111], [3 x i64] [i64 -8495879486899527319, i64 -3, i64 -8495879486899527319], [3 x i64] [i64 279638058472481232, i64 1, i64 -2368843236276099330], [3 x i64] [i64 -5960001307547356852, i64 9022198099498631520, i64 -7437855846050071955]], [10 x [3 x i64]] [[3 x i64] [i64 6412021607783112111, i64 0, i64 -647586484639242608], [3 x i64] [i64 -984087024052697726, i64 1, i64 -1408763990060065345], [3 x i64] [i64 6412021607783112111, i64 7487929427362886817, i64 -7], [3 x i64] [i64 -5960001307547356852, i64 -5960001307547356852, i64 -3], [3 x i64] [i64 279638058472481232, i64 -6, i64 -470781247252266227], [3 x i64] [i64 -8495879486899527319, i64 -9, i64 -5960001307547356852], [3 x i64] [i64 -3, i64 2, i64 1], [3 x i64] [i64 2, i64 -8495879486899527319, i64 -5960001307547356852], [3 x i64] [i64 -2562668968014965561, i64 -9117722290595001586, i64 -470781247252266227], [3 x i64] [i64 8099588638312994547, i64 -984087024052697726, i64 -3]], [10 x [3 x i64]] [[3 x i64] [i64 -140713490915711058, i64 1, i64 -7], [3 x i64] [i64 1483943360225923106, i64 7425339792095974230, i64 -1408763990060065345], [3 x i64] [i64 -7, i64 -8434013629778480000, i64 -647586484639242608], [3 x i64] [i64 2774833648182305465, i64 7425339792095974230, i64 -7437855846050071955], [3 x i64] [i64 -2368843236276099330, i64 1, i64 -2368843236276099330], [3 x i64] [i64 7425339792095974230, i64 -984087024052697726, i64 -8495879486899527319], [3 x i64] [i64 -7340664501120067138, i64 -9117722290595001586, i64 6412021607783112111], [3 x i64] [i64 -7437855846050071955, i64 -8495879486899527319, i64 -7], [3 x i64] [i64 5, i64 2, i64 -5954159977936390688], [3 x i64] [i64 -7437855846050071955, i64 -9, i64 2]], [10 x [3 x i64]] [[3 x i64] [i64 -7340664501120067138, i64 -6, i64 -6475354035088294024], [3 x i64] [i64 7425339792095974230, i64 -5960001307547356852, i64 9022198099498631520], [3 x i64] [i64 -2368843236276099330, i64 7487929427362886817, i64 -7340664501120067138], [3 x i64] [i64 2774833648182305465, i64 1, i64 2], [3 x i64] [i64 -7, i64 0, i64 -7340664501120067138], [3 x i64] [i64 1483943360225923106, i64 9022198099498631520, i64 9022198099498631520], [3 x i64] [i64 -140713490915711058, i64 1, i64 -6475354035088294024], [3 x i64] [i64 8099588638312994547, i64 -3, i64 2], [3 x i64] [i64 -2562668968014965561, i64 8034319374920400019, i64 -5954159977936390688], [3 x i64] [i64 2, i64 2774833648182305465, i64 -7]], [10 x [3 x i64]] [[3 x i64] [i64 -3, i64 8034319374920400019, i64 6412021607783112111], [3 x i64] [i64 -8495879486899527319, i64 -3, i64 -8495879486899527319], [3 x i64] [i64 279638058472481232, i64 1, i64 -2368843236276099330], [3 x i64] [i64 -5960001307547356852, i64 9022198099498631520, i64 -7437855846050071955], [3 x i64] [i64 6412021607783112111, i64 0, i64 -647586484639242608], [3 x i64] [i64 -984087024052697726, i64 1, i64 -1408763990060065345], [3 x i64] [i64 6412021607783112111, i64 7487929427362886817, i64 -7], [3 x i64] [i64 -5960001307547356852, i64 -5960001307547356852, i64 -3], [3 x i64] [i64 279638058472481232, i64 -6, i64 -470781247252266227], [3 x i64] [i64 -8495879486899527319, i64 -9, i64 -5960001307547356852]], [10 x [3 x i64]] [[3 x i64] [i64 -3, i64 2, i64 1], [3 x i64] [i64 2, i64 -8495879486899527319, i64 -5960001307547356852], [3 x i64] [i64 -2562668968014965561, i64 -9117722290595001586, i64 -470781247252266227], [3 x i64] [i64 8099588638312994547, i64 -984087024052697726, i64 -3], [3 x i64] [i64 -140713490915711058, i64 1, i64 -7], [3 x i64] [i64 1483943360225923106, i64 7425339792095974230, i64 -1408763990060065345], [3 x i64] [i64 -7, i64 -8434013629778480000, i64 -647586484639242608], [3 x i64] [i64 2774833648182305465, i64 7425339792095974230, i64 -7437855846050071955], [3 x i64] [i64 -2368843236276099330, i64 1, i64 -2368843236276099330], [3 x i64] [i64 7425339792095974230, i64 -984087024052697726, i64 -8495879486899527319]]], align 16
@.str.34 = constant [15 x i8] c"g_280[i][j][k]\00", align 1
@g_297 = global i32 0, align 4
@.str.35 = constant [6 x i8] c"g_297\00", align 1
@g_362 = global i16 -1, align 2
@.str.36 = constant [6 x i8] c"g_362\00", align 1
@.str.37 = constant [6 x i8] c"g_365\00", align 1
@.str.38 = constant [6 x i8] c"g_366\00", align 1
@.str.39 = constant [6 x i8] c"g_379\00", align 1
@.str.40 = constant [9 x i8] c"g_479.f0\00", align 1
@.str.41 = constant [9 x i8] c"g_479.f1\00", align 1
@.str.42 = constant [9 x i8] c"g_479.f2\00", align 1
@.str.43 = constant [9 x i8] c"g_479.f3\00", align 1
@.str.44 = constant [9 x i8] c"g_479.f4\00", align 1
@.str.45 = constant [9 x i8] c"g_479.f5\00", align 1
@.str.46 = constant [9 x i8] c"g_479.f6\00", align 1
@.str.47 = constant [9 x i8] c"g_479.f7\00", align 1
@.str.48 = constant [9 x i8] c"g_479.f8\00", align 1
@.str.49 = constant [6 x i8] c"g_517\00", align 1
@.str.50 = constant [6 x i8] c"g_574\00", align 1
@.str.51 = constant [6 x i8] c"g_606\00", align 1
@.str.52 = constant [6 x i8] c"g_638\00", align 1
@.str.53 = constant [6 x i8] c"g_932\00", align 1
@.str.54 = constant [6 x i8] c"g_934\00", align 1
@g_979 = global i32 -1, align 4
@.str.55 = constant [6 x i8] c"g_979\00", align 1
@g_1029 = global i1 false, align 1
@.str.56 = constant [7 x i8] c"g_1029\00", align 1
@crc32_context = global i32 -1, align 4
@crc32_tab = global [256 x i32] zeroinitializer, align 16
@g_136.0 = global ptr null, align 8
@.str.104 = constant [36 x i8] c"...checksum after hashing %s : %lX\0A\00", align 1
@g_479.1 = global i16 -20185, align 8
@.str.108 = constant [15 x i8] c"checksum = %X\0A\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) #0 {
  %3 = alloca i32, align 4
  %4 = icmp eq i32 %0, 2
  br i1 %4, label %5, label %10

5:                                                ; preds = %2
  %6 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %7 = load ptr, ptr %6, align 8, !tbaa !9
  %8 = tail call i32 null(ptr noundef nonnull dereferenceable(1) %7, ptr noundef nonnull dereferenceable(2) @.str) #3
  %9 = icmp ne i32 %8, 0
  %not. = xor i1 %9, true
  %spec.select105 = zext i1 %not. to i32
  br label %10

10:                                               ; preds = %5, %2
  %.not = phi i1 [ true, %2 ], [ %9, %5 ]
  %.0 = phi i32 [ 0, %2 ], [ %spec.select105, %5 ]
  br label %.preheader.i

.preheader.i:                                     ; preds = %.preheader.i, %10
  %indvars.iv.i = phi i64 [ 0, %10 ], [ %indvars.iv.next.i, %.preheader.i ]
  %11 = and i64 %indvars.iv.i, 1
  %.not.i = icmp eq i64 %11, 0
  %12 = trunc nuw nsw i64 %indvars.iv.i to i32
  %13 = lshr i32 %12, 1
  %14 = xor i32 %13, -306674912
  %.1.i = select i1 %.not.i, i32 %13, i32 %14
  %15 = and i32 %.1.i, 1
  %.not.1.i = icmp eq i32 %15, 0
  %16 = lshr i32 %.1.i, 1
  %17 = xor i32 %16, -306674912
  %.1.1.i = select i1 %.not.1.i, i32 %16, i32 %17
  %18 = and i32 %.1.1.i, 1
  %.not.2.i = icmp eq i32 %18, 0
  %19 = lshr i32 %.1.1.i, 1
  %20 = xor i32 %19, -306674912
  %.1.2.i = select i1 %.not.2.i, i32 %19, i32 %20
  %21 = and i32 %.1.2.i, 1
  %.not.3.i = icmp eq i32 %21, 0
  %22 = lshr i32 %.1.2.i, 1
  %23 = xor i32 %22, -306674912
  %.1.3.i = select i1 %.not.3.i, i32 %22, i32 %23
  %24 = and i32 %.1.3.i, 1
  %.not.4.i = icmp eq i32 %24, 0
  %25 = lshr i32 %.1.3.i, 1
  %26 = xor i32 %25, -306674912
  %.1.4.i = select i1 %.not.4.i, i32 %25, i32 %26
  %27 = and i32 %.1.4.i, 1
  %.not.5.i = icmp eq i32 %27, 0
  %28 = lshr i32 %.1.4.i, 1
  %29 = xor i32 %28, -306674912
  %.1.5.i = select i1 %.not.5.i, i32 %28, i32 %29
  %30 = and i32 %.1.5.i, 1
  %.not.6.i = icmp eq i32 %30, 0
  %31 = lshr i32 %.1.5.i, 1
  %32 = xor i32 %31, -306674912
  %.1.6.i = select i1 %.not.6.i, i32 %31, i32 %32
  %33 = and i32 %.1.6.i, 1
  %.not.7.i = icmp eq i32 %33, 0
  %34 = lshr i32 %.1.6.i, 1
  %35 = xor i32 %34, -306674912
  %.1.7.i = select i1 %.not.7.i, i32 %34, i32 %35
  %36 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %indvars.iv.i
  store i32 %.1.7.i, ptr %36, align 4, !tbaa !12
  %indvars.iv.next.i = add nuw nsw i64 %indvars.iv.i, 1
  %exitcond.not.i = icmp eq i64 %indvars.iv.next.i, 256
  br i1 %exitcond.not.i, label %crc32_gentab.exit, label %.preheader.i, !llvm.loop !13

crc32_gentab.exit:                                ; preds = %.preheader.i
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #4
  store i32 -2019969795, ptr %3, align 4, !tbaa !12
  store i1 true, ptr @g_2, align 4
  store ptr %3, ptr @g_136.0, align 8, !tbaa !15
  %g_39.promoted = load i32, ptr @g_39, align 4, !tbaa !12
  %37 = and i32 %g_39.promoted, -1620313746
  store i32 %37, ptr @g_39, align 4, !tbaa !12
  store i8 1, ptr getelementptr inbounds nuw (i8, ptr @g_50, i64 22), align 2, !tbaa !17
  %38 = or i32 %37, 17078
  store i32 %38, ptr @g_39, align 4, !tbaa !12
  store i16 0, ptr @g_479.1, align 8, !tbaa !18
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #4
  %.b200 = load i1, ptr @g_2, align 4
  %not..b200 = xor i1 %.b200, true
  %39 = sext i1 %not..b200 to i64
  call fastcc void @transparent_crc(i64 noundef %39, ptr noundef nonnull @.str.1, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 9272, ptr noundef nonnull @.str.2, i32 noundef %.0)
  %40 = load i32, ptr @g_39, align 4, !tbaa !12
  %41 = sext i32 %40 to i64
  call fastcc void @transparent_crc(i64 noundef %41, ptr noundef nonnull @.str.3, i32 noundef %.0)
  br label %.preheader112

.preheader112:                                    ; preds = %151, %crc32_gentab.exit
  %indvars.iv = phi i64 [ 0, %crc32_gentab.exit ], [ %indvars.iv.next, %151 ]
  %42 = getelementptr inbounds nuw [15 x i8], ptr @g_50, i64 %indvars.iv
  %43 = load i8, ptr %42, align 1, !tbaa !17
  %44 = zext i8 %43 to i64
  call fastcc void @transparent_crc(i64 noundef %44, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.critedge, label %45

45:                                               ; preds = %.preheader112
  %46 = trunc nuw nsw i64 %indvars.iv to i32
  %47 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %46, i32 noundef 0, i32 noundef 0)
  %48 = getelementptr inbounds nuw i8, ptr %42, i64 1
  %49 = load i8, ptr %48, align 1, !tbaa !17
  %50 = zext i8 %49 to i64
  call fastcc void @transparent_crc(i64 noundef %50, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %51 = trunc nuw nsw i64 %indvars.iv to i32
  %52 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %51, i32 noundef 0, i32 noundef 1)
  br label %56

.critedge:                                        ; preds = %.preheader112
  %53 = getelementptr inbounds nuw i8, ptr %42, i64 1
  %54 = load i8, ptr %53, align 1, !tbaa !17
  %55 = zext i8 %54 to i64
  call fastcc void @transparent_crc(i64 noundef %55, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %56

56:                                               ; preds = %.critedge, %45
  %57 = getelementptr inbounds nuw i8, ptr %42, i64 2
  %58 = load i8, ptr %57, align 1, !tbaa !17
  %59 = zext i8 %58 to i64
  call fastcc void @transparent_crc(i64 noundef %59, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.critedge164, label %60

60:                                               ; preds = %56
  %61 = trunc nuw nsw i64 %indvars.iv to i32
  %62 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %61, i32 noundef 0, i32 noundef 2)
  %63 = getelementptr inbounds nuw i8, ptr %42, i64 3
  %64 = load i8, ptr %63, align 1, !tbaa !17
  %65 = zext i8 %64 to i64
  call fastcc void @transparent_crc(i64 noundef %65, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %66 = trunc nuw nsw i64 %indvars.iv to i32
  %67 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %66, i32 noundef 0, i32 noundef 3)
  br label %71

.critedge164:                                     ; preds = %56
  %68 = getelementptr inbounds nuw i8, ptr %42, i64 3
  %69 = load i8, ptr %68, align 1, !tbaa !17
  %70 = zext i8 %69 to i64
  call fastcc void @transparent_crc(i64 noundef %70, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %71

71:                                               ; preds = %.critedge164, %60
  %72 = getelementptr inbounds nuw i8, ptr %42, i64 4
  %73 = load i8, ptr %72, align 1, !tbaa !17
  %74 = zext i8 %73 to i64
  call fastcc void @transparent_crc(i64 noundef %74, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.critedge167, label %.preheader111.1

.preheader111.1:                                  ; preds = %71
  %75 = trunc nuw nsw i64 %indvars.iv to i32
  %76 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %75, i32 noundef 0, i32 noundef 4)
  %77 = getelementptr inbounds nuw i8, ptr %42, i64 5
  %78 = load i8, ptr %77, align 1, !tbaa !17
  %79 = zext i8 %78 to i64
  call fastcc void @transparent_crc(i64 noundef %79, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %80 = trunc nuw nsw i64 %indvars.iv to i32
  %81 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %80, i32 noundef 1, i32 noundef 0)
  br label %85

.critedge167:                                     ; preds = %71
  %82 = getelementptr inbounds nuw i8, ptr %42, i64 5
  %83 = load i8, ptr %82, align 1, !tbaa !17
  %84 = zext i8 %83 to i64
  call fastcc void @transparent_crc(i64 noundef %84, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %85

85:                                               ; preds = %.critedge167, %.preheader111.1
  %86 = getelementptr inbounds nuw i8, ptr %42, i64 6
  %87 = load i8, ptr %86, align 1, !tbaa !17
  %88 = zext i8 %87 to i64
  call fastcc void @transparent_crc(i64 noundef %88, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.critedge171, label %89

89:                                               ; preds = %85
  %90 = trunc nuw nsw i64 %indvars.iv to i32
  %91 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %90, i32 noundef 1, i32 noundef 1)
  %92 = getelementptr inbounds nuw i8, ptr %42, i64 7
  %93 = load i8, ptr %92, align 1, !tbaa !17
  %94 = zext i8 %93 to i64
  call fastcc void @transparent_crc(i64 noundef %94, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %95 = trunc nuw nsw i64 %indvars.iv to i32
  %96 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %95, i32 noundef 1, i32 noundef 2)
  br label %100

.critedge171:                                     ; preds = %85
  %97 = getelementptr inbounds nuw i8, ptr %42, i64 7
  %98 = load i8, ptr %97, align 1, !tbaa !17
  %99 = zext i8 %98 to i64
  call fastcc void @transparent_crc(i64 noundef %99, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %100

100:                                              ; preds = %.critedge171, %89
  %101 = getelementptr inbounds nuw i8, ptr %42, i64 8
  %102 = load i8, ptr %101, align 1, !tbaa !17
  %103 = zext i8 %102 to i64
  call fastcc void @transparent_crc(i64 noundef %103, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.preheader111.2.critedge, label %104

104:                                              ; preds = %100
  %105 = trunc nuw nsw i64 %indvars.iv to i32
  %106 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %105, i32 noundef 1, i32 noundef 3)
  %107 = getelementptr inbounds nuw i8, ptr %42, i64 9
  %108 = load i8, ptr %107, align 1, !tbaa !17
  %109 = zext i8 %108 to i64
  call fastcc void @transparent_crc(i64 noundef %109, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %110 = trunc nuw nsw i64 %indvars.iv to i32
  %111 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %110, i32 noundef 1, i32 noundef 4)
  br label %.preheader111.2

.preheader111.2.critedge:                         ; preds = %100
  %112 = getelementptr inbounds nuw i8, ptr %42, i64 9
  %113 = load i8, ptr %112, align 1, !tbaa !17
  %114 = zext i8 %113 to i64
  call fastcc void @transparent_crc(i64 noundef %114, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %.preheader111.2

.preheader111.2:                                  ; preds = %.preheader111.2.critedge, %104
  %115 = getelementptr inbounds nuw i8, ptr %42, i64 10
  %116 = load i8, ptr %115, align 1, !tbaa !17
  %117 = zext i8 %116 to i64
  call fastcc void @transparent_crc(i64 noundef %117, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.critedge178, label %118

118:                                              ; preds = %.preheader111.2
  %119 = trunc nuw nsw i64 %indvars.iv to i32
  %120 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %119, i32 noundef 2, i32 noundef 0)
  %121 = getelementptr inbounds nuw i8, ptr %42, i64 11
  %122 = load i8, ptr %121, align 1, !tbaa !17
  %123 = zext i8 %122 to i64
  call fastcc void @transparent_crc(i64 noundef %123, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %124 = trunc nuw nsw i64 %indvars.iv to i32
  %125 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %124, i32 noundef 2, i32 noundef 1)
  br label %129

.critedge178:                                     ; preds = %.preheader111.2
  %126 = getelementptr inbounds nuw i8, ptr %42, i64 11
  %127 = load i8, ptr %126, align 1, !tbaa !17
  %128 = zext i8 %127 to i64
  call fastcc void @transparent_crc(i64 noundef %128, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %129

129:                                              ; preds = %.critedge178, %118
  %130 = getelementptr inbounds nuw i8, ptr %42, i64 12
  %131 = load i8, ptr %130, align 1, !tbaa !17
  %132 = zext i8 %131 to i64
  call fastcc void @transparent_crc(i64 noundef %132, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.critedge182, label %133

133:                                              ; preds = %129
  %134 = trunc nuw nsw i64 %indvars.iv to i32
  %135 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %134, i32 noundef 2, i32 noundef 2)
  %136 = getelementptr inbounds nuw i8, ptr %42, i64 13
  %137 = load i8, ptr %136, align 1, !tbaa !17
  %138 = zext i8 %137 to i64
  call fastcc void @transparent_crc(i64 noundef %138, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %139 = trunc nuw nsw i64 %indvars.iv to i32
  %140 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %139, i32 noundef 2, i32 noundef 3)
  br label %144

.critedge182:                                     ; preds = %129
  %141 = getelementptr inbounds nuw i8, ptr %42, i64 13
  %142 = load i8, ptr %141, align 1, !tbaa !17
  %143 = zext i8 %142 to i64
  call fastcc void @transparent_crc(i64 noundef %143, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %144

144:                                              ; preds = %.critedge182, %133
  %145 = getelementptr inbounds nuw i8, ptr %42, i64 14
  %146 = load i8, ptr %145, align 1, !tbaa !17
  %147 = zext i8 %146 to i64
  call fastcc void @transparent_crc(i64 noundef %147, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %151, label %148

148:                                              ; preds = %144
  %149 = trunc nuw nsw i64 %indvars.iv to i32
  %150 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %149, i32 noundef 2, i32 noundef 4)
  br label %151

151:                                              ; preds = %148, %144
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, 3
  br i1 %exitcond.not, label %152, label %.preheader112, !llvm.loop !22

152:                                              ; preds = %151
  call fastcc void @transparent_crc(i64 noundef 8792689135841420374, ptr noundef nonnull @.str.6, i32 noundef %.0)
  %.b201 = load i1, ptr @g_73, align 2
  %153 = select i1 %.b201, i64 1, i64 -28251
  call fastcc void @transparent_crc(i64 noundef %153, ptr noundef nonnull @.str.7, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.8, i32 noundef %.0)
  br i1 %.not, label %.critedge186, label %154

154:                                              ; preds = %152
  %155 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.9, i32 noundef 0)
  call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.8, i32 noundef %.0)
  %156 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.9, i32 noundef 1)
  br label %157

.critedge186:                                     ; preds = %152
  call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.8, i32 noundef %.0)
  br label %157

157:                                              ; preds = %.critedge186, %154
  call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.8, i32 noundef %.0)
  br i1 %.not, label %.preheader109.preheader.critedge, label %158

158:                                              ; preds = %157
  %159 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.9, i32 noundef 2)
  call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.8, i32 noundef %.0)
  %160 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.9, i32 noundef 3)
  br label %.preheader109

.preheader109.preheader.critedge:                 ; preds = %157
  call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.8, i32 noundef %.0)
  br label %.preheader109

.preheader109:                                    ; preds = %.preheader109.preheader.critedge, %158
  call fastcc void @transparent_crc(i64 noundef 2630242382, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br i1 %.not, label %.preheader109.2.critedge, label %.preheader109.1

.preheader109.1:                                  ; preds = %.preheader109
  %161 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 0, i32 noundef 0)
  call fastcc void @transparent_crc(i64 noundef 2630242382, ptr noundef nonnull @.str.10, i32 noundef %.0)
  %162 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 1, i32 noundef 0)
  br label %.preheader109.2

.preheader109.2.critedge:                         ; preds = %.preheader109
  call fastcc void @transparent_crc(i64 noundef 2630242382, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br label %.preheader109.2

.preheader109.2:                                  ; preds = %.preheader109.2.critedge, %.preheader109.1
  call fastcc void @transparent_crc(i64 noundef 2630242382, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br i1 %.not, label %.preheader109.4.critedge, label %.preheader109.3

.preheader109.3:                                  ; preds = %.preheader109.2
  %163 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 2, i32 noundef 0)
  call fastcc void @transparent_crc(i64 noundef 2630242382, ptr noundef nonnull @.str.10, i32 noundef %.0)
  %164 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 3, i32 noundef 0)
  br label %.preheader109.4

.preheader109.4.critedge:                         ; preds = %.preheader109.2
  call fastcc void @transparent_crc(i64 noundef 2630242382, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br label %.preheader109.4

.preheader109.4:                                  ; preds = %.preheader109.4.critedge, %.preheader109.3
  call fastcc void @transparent_crc(i64 noundef 2630242382, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br i1 %.not, label %167, label %165

165:                                              ; preds = %.preheader109.4
  %166 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 4, i32 noundef 0)
  br label %167

167:                                              ; preds = %165, %.preheader109.4
  call fastcc void @transparent_crc(i64 noundef 29, ptr noundef nonnull @.str.12, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 3, ptr noundef nonnull @.str.13, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 5077, ptr noundef nonnull @.str.14, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 227, ptr noundef nonnull @.str.15, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 397, ptr noundef nonnull @.str.16, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 0, ptr noundef nonnull @.str.17, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -715, ptr noundef nonnull @.str.18, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -1189, ptr noundef nonnull @.str.19, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 2533612090, ptr noundef nonnull @.str.20, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 597217841, ptr noundef nonnull @.str.21, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -511636531, ptr noundef nonnull @.str.22, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 1, ptr noundef nonnull @.str.23, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 0, ptr noundef nonnull @.str.24, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -5765, ptr noundef nonnull @.str.25, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 2535181423, ptr noundef nonnull @.str.26, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 2926821532, ptr noundef nonnull @.str.27, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 7521863127875979777, ptr noundef nonnull @.str.28, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 0, ptr noundef nonnull @.str.29, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -16431, ptr noundef nonnull @.str.30, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 2517680147, ptr noundef nonnull @.str.31, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 7262, ptr noundef nonnull @.str.32, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -2, ptr noundef nonnull @.str.33, i32 noundef %.0)
  br label %.preheader108

.preheader108:                                    ; preds = %190, %167
  %indvars.iv154 = phi i64 [ 0, %167 ], [ %indvars.iv.next155, %190 ]
  %168 = getelementptr inbounds nuw [240 x i8], ptr @g_280, i64 %indvars.iv154
  %169 = trunc nuw nsw i64 %indvars.iv154 to i32
  %170 = trunc nuw nsw i64 %indvars.iv154 to i32
  %171 = trunc nuw nsw i64 %indvars.iv154 to i32
  br label %.preheader

.preheader:                                       ; preds = %189, %.preheader108
  %indvars.iv150 = phi i64 [ 0, %.preheader108 ], [ %indvars.iv.next151, %189 ]
  %172 = getelementptr inbounds nuw [24 x i8], ptr %168, i64 %indvars.iv150
  %173 = load i64, ptr %172, align 8, !tbaa !23
  call fastcc void @transparent_crc(i64 noundef %173, ptr noundef nonnull @.str.34, i32 noundef %.0)
  br i1 %.not, label %.critedge196, label %174

174:                                              ; preds = %.preheader
  %175 = trunc nuw nsw i64 %indvars.iv150 to i32
  %176 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %169, i32 noundef %175, i32 noundef 0)
  %177 = getelementptr inbounds nuw i8, ptr %172, i64 8
  %178 = load i64, ptr %177, align 8, !tbaa !23
  call fastcc void @transparent_crc(i64 noundef %178, ptr noundef nonnull @.str.34, i32 noundef %.0)
  %179 = trunc nuw nsw i64 %indvars.iv150 to i32
  %180 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %170, i32 noundef %179, i32 noundef 1)
  br label %183

.critedge196:                                     ; preds = %.preheader
  %181 = getelementptr inbounds nuw i8, ptr %172, i64 8
  %182 = load i64, ptr %181, align 8, !tbaa !23
  call fastcc void @transparent_crc(i64 noundef %182, ptr noundef nonnull @.str.34, i32 noundef %.0)
  br label %183

183:                                              ; preds = %.critedge196, %174
  %184 = getelementptr inbounds nuw i8, ptr %172, i64 16
  %185 = load i64, ptr %184, align 8, !tbaa !23
  call fastcc void @transparent_crc(i64 noundef %185, ptr noundef nonnull @.str.34, i32 noundef %.0)
  br i1 %.not, label %189, label %186

186:                                              ; preds = %183
  %187 = trunc nuw nsw i64 %indvars.iv150 to i32
  %188 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %171, i32 noundef %187, i32 noundef 2)
  br label %189

189:                                              ; preds = %186, %183
  %indvars.iv.next151 = add nuw nsw i64 %indvars.iv150, 1
  %exitcond153.not = icmp eq i64 %indvars.iv.next151, 10
  br i1 %exitcond153.not, label %190, label %.preheader, !llvm.loop !24

190:                                              ; preds = %189
  %indvars.iv.next155 = add nuw nsw i64 %indvars.iv154, 1
  %exitcond157.not = icmp eq i64 %indvars.iv.next155, 8
  br i1 %exitcond157.not, label %191, label %.preheader108, !llvm.loop !25

191:                                              ; preds = %190
  %192 = load i32, ptr @g_297, align 4, !tbaa !12
  %193 = sext i32 %192 to i64
  call fastcc void @transparent_crc(i64 noundef %193, ptr noundef nonnull @.str.35, i32 noundef %.0)
  %194 = load i16, ptr @g_362, align 2, !tbaa !26
  %195 = zext i16 %194 to i64
  call fastcc void @transparent_crc(i64 noundef %195, ptr noundef nonnull @.str.36, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 2644689472, ptr noundef nonnull @.str.37, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 1, ptr noundef nonnull @.str.38, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.39, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -7913389229662976254, ptr noundef nonnull @.str.40, i32 noundef %.0)
  %196 = load i16, ptr @g_479.1, align 8, !tbaa !18
  %197 = sext i16 %196 to i64
  call fastcc void @transparent_crc(i64 noundef %197, ptr noundef nonnull @.str.41, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 6, ptr noundef nonnull @.str.42, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 4029912264, ptr noundef nonnull @.str.43, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 1, ptr noundef nonnull @.str.44, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 1216314984, ptr noundef nonnull @.str.45, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 0, ptr noundef nonnull @.str.46, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 928682692, ptr noundef nonnull @.str.47, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 5329, ptr noundef nonnull @.str.48, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 4112805912, ptr noundef nonnull @.str.49, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef -10, ptr noundef nonnull @.str.50, i32 noundef %.0)
  %198 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %199 = lshr i32 %198, 8
  %200 = and i32 %198, 255
  %201 = zext nneg i32 %200 to i64
  %202 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %201
  %203 = load i32, ptr %202, align 4, !tbaa !12
  %204 = xor i32 %199, %203
  store i32 %204, ptr @crc32_context, align 4, !tbaa !12
  %205 = lshr i32 %204, 8
  %206 = and i32 %204, 255
  %207 = zext nneg i32 %206 to i64
  %208 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %207
  %209 = load i32, ptr %208, align 4, !tbaa !12
  %210 = xor i32 %205, %209
  store i32 %210, ptr @crc32_context, align 4, !tbaa !12
  %211 = lshr i32 %210, 8
  %212 = and i32 %210, 255
  %213 = zext nneg i32 %212 to i64
  %214 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %213
  %215 = load i32, ptr %214, align 4, !tbaa !12
  %216 = xor i32 %211, %215
  store i32 %216, ptr @crc32_context, align 4, !tbaa !12
  %217 = lshr i32 %216, 8
  %218 = and i32 %216, 255
  %219 = zext nneg i32 %218 to i64
  %220 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %219
  %221 = load i32, ptr %220, align 4, !tbaa !12
  %222 = xor i32 %217, %221
  store i32 %222, ptr @crc32_context, align 4, !tbaa !12
  %223 = lshr i32 %222, 8
  %224 = and i32 %222, 255
  %225 = zext nneg i32 %224 to i64
  %226 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %225
  %227 = load i32, ptr %226, align 4, !tbaa !12
  %228 = xor i32 %223, %227
  store i32 %228, ptr @crc32_context, align 4, !tbaa !12
  %229 = lshr i32 %228, 8
  %230 = and i32 %228, 255
  %231 = zext nneg i32 %230 to i64
  %232 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %231
  %233 = load i32, ptr %232, align 4, !tbaa !12
  %234 = xor i32 %229, %233
  store i32 %234, ptr @crc32_context, align 4, !tbaa !12
  %235 = lshr i32 %234, 8
  %236 = and i32 %234, 255
  %237 = zext nneg i32 %236 to i64
  %238 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %237
  %239 = load i32, ptr %238, align 4, !tbaa !12
  %240 = xor i32 %235, %239
  store i32 %240, ptr @crc32_context, align 4, !tbaa !12
  %241 = lshr i32 %240, 8
  %242 = and i32 %240, 255
  %.tr.i20.masked.i.i = zext nneg i32 %242 to i64
  %243 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i
  %244 = load i32, ptr %243, align 4, !tbaa !12
  %245 = xor i32 %241, %244
  store i32 %245, ptr @crc32_context, align 4, !tbaa !12
  %.not.i107 = icmp eq i32 %.0, 0
  br i1 %.not.i107, label %transparent_crc.exit, label %246

246:                                              ; preds = %191
  %247 = xor i32 %245, -1
  %248 = zext i32 %247 to i64
  %249 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.104, ptr noundef nonnull @.str.51, i64 noundef %248)
  br label %transparent_crc.exit

transparent_crc.exit:                             ; preds = %246, %191
  call fastcc void @transparent_crc(i64 noundef -370323078, ptr noundef nonnull @.str.52, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 6, ptr noundef nonnull @.str.53, i32 noundef %.0)
  call fastcc void @transparent_crc(i64 noundef 1308328110, ptr noundef nonnull @.str.54, i32 noundef %.0)
  %250 = load i32, ptr @g_979, align 4, !tbaa !12
  %251 = zext i32 %250 to i64
  call fastcc void @transparent_crc(i64 noundef %251, ptr noundef nonnull @.str.55, i32 noundef %.0)
  %.b = load i1, ptr @g_1029, align 1
  %252 = select i1 %.b, i64 0, i64 180
  call fastcc void @transparent_crc(i64 noundef %252, ptr noundef nonnull @.str.56, i32 noundef %.0)
  %253 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %254 = xor i32 %253, -1
  %255 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.108, i32 noundef %254)
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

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
  store i32 %9, ptr @crc32_context, align 4, !tbaa !12
  %10 = lshr i64 %0, 8
  %11 = lshr i32 %9, 8
  %.tr.i8.i = zext i32 %9 to i64
  %.narrow.i9.i = xor i64 %10, %.tr.i8.i
  %12 = and i64 %.narrow.i9.i, 255
  %13 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %12
  %14 = load i32, ptr %13, align 4, !tbaa !12
  %15 = xor i32 %11, %14
  store i32 %15, ptr @crc32_context, align 4, !tbaa !12
  %16 = lshr i64 %0, 16
  %17 = lshr i32 %15, 8
  %.tr.i10.i = zext i32 %15 to i64
  %.narrow.i11.i = xor i64 %16, %.tr.i10.i
  %18 = and i64 %.narrow.i11.i, 255
  %19 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %18
  %20 = load i32, ptr %19, align 4, !tbaa !12
  %21 = xor i32 %17, %20
  store i32 %21, ptr @crc32_context, align 4, !tbaa !12
  %22 = lshr i64 %0, 24
  %23 = lshr i32 %21, 8
  %.tr.i12.i = zext i32 %21 to i64
  %.narrow.i13.i = xor i64 %22, %.tr.i12.i
  %24 = and i64 %.narrow.i13.i, 255
  %25 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %24
  %26 = load i32, ptr %25, align 4, !tbaa !12
  %27 = xor i32 %23, %26
  store i32 %27, ptr @crc32_context, align 4, !tbaa !12
  %28 = lshr i64 %0, 32
  %29 = lshr i32 %27, 8
  %.tr.i14.i = zext i32 %27 to i64
  %.narrow.i15.i = xor i64 %28, %.tr.i14.i
  %30 = and i64 %.narrow.i15.i, 255
  %31 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %30
  %32 = load i32, ptr %31, align 4, !tbaa !12
  %33 = xor i32 %29, %32
  store i32 %33, ptr @crc32_context, align 4, !tbaa !12
  %34 = lshr i64 %0, 40
  %35 = lshr i32 %33, 8
  %.tr.i16.i = zext i32 %33 to i64
  %.narrow.i17.i = xor i64 %34, %.tr.i16.i
  %36 = and i64 %.narrow.i17.i, 255
  %37 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %36
  %38 = load i32, ptr %37, align 4, !tbaa !12
  %39 = xor i32 %35, %38
  store i32 %39, ptr @crc32_context, align 4, !tbaa !12
  %40 = lshr i64 %0, 48
  %41 = lshr i32 %39, 8
  %.tr.i18.i = zext i32 %39 to i64
  %.narrow.i19.i = xor i64 %40, %.tr.i18.i
  %42 = and i64 %.narrow.i19.i, 255
  %43 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %42
  %44 = load i32, ptr %43, align 4, !tbaa !12
  %45 = xor i32 %41, %44
  store i32 %45, ptr @crc32_context, align 4, !tbaa !12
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
  %56 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.104, ptr noundef %1, i64 noundef %55)
  br label %57

57:                                               ; preds = %53, %3
  ret void
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; uselistorder directives
uselistorder ptr @transparent_crc, { 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @printf, { 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) }
attributes #4 = { nounwind }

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
!13 = distinct !{!13, !14}
!14 = !{!"llvm.loop.mustprogress"}
!15 = !{!16, !16, i64 0}
!16 = !{!"p1 int", !11, i64 0}
!17 = !{!7, !7, i64 0}
!18 = !{!19, !21, i64 8}
!19 = !{!"S0", !20, i64 0, !21, i64 8, !6, i64 12, !6, i64 16, !20, i64 24, !6, i64 32, !21, i64 36, !6, i64 40, !6, i64 44}
!20 = !{!"long", !7, i64 0}
!21 = !{!"short", !7, i64 0}
!22 = distinct !{!22, !14}
!23 = !{!20, !20, i64 0}
!24 = distinct !{!24, !14}
!25 = distinct !{!25, !14}
!26 = !{!21, !21, i64 0}
