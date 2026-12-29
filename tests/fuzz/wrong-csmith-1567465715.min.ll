; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-1534661-10/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-1534661-5/case.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.S0 = type { i32 }
%struct.S1 = type { i64, %struct.S0, i32, i8, i32, i64, i16, i16, i32 }

@.str = private unnamed_addr constant [2 x i8] c"1\00", align 1
@g_3 = internal global i32 1136572182, align 4
@.str.1 = private unnamed_addr constant [4 x i8] c"g_3\00", align 1
@g_30 = internal global i32 -1893264341, align 4
@.str.2 = private unnamed_addr constant [5 x i8] c"g_30\00", align 1
@g_44 = internal global i64 3552567962208159943, align 8
@.str.3 = private unnamed_addr constant [5 x i8] c"g_44\00", align 1
@g_61 = internal global [3 x i16] [i16 -23425, i16 -23425, i16 -23425], align 2
@.str.4 = private unnamed_addr constant [8 x i8] c"g_61[i]\00", align 1
@.str.5 = private unnamed_addr constant [14 x i8] c"index = [%d]\0A\00", align 1
@g_63 = internal global i32 -929011505, align 4
@.str.6 = private unnamed_addr constant [5 x i8] c"g_63\00", align 1
@.str.7 = private unnamed_addr constant [8 x i8] c"g_77.f0\00", align 1
@.str.8 = private unnamed_addr constant [11 x i8] c"g_77.f1.f0\00", align 1
@.str.9 = private unnamed_addr constant [8 x i8] c"g_77.f2\00", align 1
@.str.10 = private unnamed_addr constant [8 x i8] c"g_77.f3\00", align 1
@.str.11 = private unnamed_addr constant [8 x i8] c"g_77.f4\00", align 1
@.str.12 = private unnamed_addr constant [8 x i8] c"g_77.f5\00", align 1
@.str.13 = private unnamed_addr constant [8 x i8] c"g_77.f6\00", align 1
@.str.14 = private unnamed_addr constant [8 x i8] c"g_77.f7\00", align 1
@.str.15 = private unnamed_addr constant [8 x i8] c"g_77.f8\00", align 1
@g_90 = internal global [9 x i32] [i32 7, i32 -1, i32 7, i32 -1, i32 7, i32 -1, i32 7, i32 -1, i32 7], align 16
@.str.16 = private unnamed_addr constant [8 x i8] c"g_90[i]\00", align 1
@g_91 = internal global i32 -1059784536, align 4
@.str.17 = private unnamed_addr constant [5 x i8] c"g_91\00", align 1
@g_110 = internal global [6 x [6 x i32]] [[6 x i32] [i32 -10, i32 -1212552498, i32 66367055, i32 357357002, i32 -1212552498, i32 357357002], [6 x i32] [i32 -10, i32 1570003249, i32 -10, i32 357357002, i32 1570003249, i32 66367055], [6 x i32] [i32 -10, i32 -781183430, i32 357357002, i32 357357002, i32 -781183430, i32 -10], [6 x i32] [i32 -10, i32 -1212552498, i32 66367055, i32 357357002, i32 -1212552498, i32 357357002], [6 x i32] [i32 -10, i32 1570003249, i32 -10, i32 357357002, i32 1570003249, i32 66367055], [6 x i32] [i32 -10, i32 -781183430, i32 357357002, i32 357357002, i32 357357002, i32 1]], align 16
@.str.18 = private unnamed_addr constant [12 x i8] c"g_110[i][j]\00", align 1
@.str.19 = private unnamed_addr constant [18 x i8] c"index = [%d][%d]\0A\00", align 1
@g_111 = internal global [6 x i16] [i16 8, i16 -28013, i16 8, i16 8, i16 -28013, i16 8], align 2
@.str.20 = private unnamed_addr constant [9 x i8] c"g_111[i]\00", align 1
@g_112 = internal global i32 1, align 4
@.str.21 = private unnamed_addr constant [6 x i8] c"g_112\00", align 1
@g_130 = internal global i8 77, align 1
@.str.22 = private unnamed_addr constant [6 x i8] c"g_130\00", align 1
@g_295 = internal global %struct.S0 { i32 533008310 }, align 1
@.str.23 = private unnamed_addr constant [9 x i8] c"g_295.f0\00", align 1
@g_379 = internal global i32 -1699745794, align 4
@.str.24 = private unnamed_addr constant [6 x i8] c"g_379\00", align 1
@g_460 = internal global i32 0, align 4
@.str.25 = private unnamed_addr constant [6 x i8] c"g_460\00", align 1
@g_461 = internal global i8 1, align 1
@.str.26 = private unnamed_addr constant [6 x i8] c"g_461\00", align 1
@g_541 = internal global i16 -2, align 2
@.str.27 = private unnamed_addr constant [6 x i8] c"g_541\00", align 1
@.str.28 = private unnamed_addr constant [9 x i8] c"g_563.f0\00", align 1
@.str.29 = private unnamed_addr constant [12 x i8] c"g_563.f1.f0\00", align 1
@.str.30 = private unnamed_addr constant [9 x i8] c"g_563.f2\00", align 1
@.str.31 = private unnamed_addr constant [9 x i8] c"g_563.f3\00", align 1
@.str.32 = private unnamed_addr constant [9 x i8] c"g_563.f4\00", align 1
@.str.33 = private unnamed_addr constant [9 x i8] c"g_563.f5\00", align 1
@.str.34 = private unnamed_addr constant [9 x i8] c"g_563.f6\00", align 1
@.str.35 = private unnamed_addr constant [9 x i8] c"g_563.f7\00", align 1
@.str.36 = private unnamed_addr constant [9 x i8] c"g_563.f8\00", align 1
@g_742 = internal global [8 x i8] c"\00\00\01\00\00\01\00\00", align 1
@.str.37 = private unnamed_addr constant [9 x i8] c"g_742[i]\00", align 1
@.str.38 = private unnamed_addr constant [6 x i8] c"g_823\00", align 1
@g_827 = internal constant [2 x i32] [i32 -328374738, i32 -328374738], align 4
@.str.39 = private unnamed_addr constant [9 x i8] c"g_827[i]\00", align 1
@g_851 = internal global [7 x [2 x [3 x i8]]] [[2 x [3 x i8]] [[3 x i8] c"\00E\00", [3 x i8] c"\00\00\01"], [2 x [3 x i8]] [[3 x i8] c"\FF\00\FF", [3 x i8] c"\00\F7\F7"], [2 x [3 x i8]] [[3 x i8] zeroinitializer, [3 x i8] c"\05\00\F7"], [2 x [3 x i8]] [[3 x i8] c"\FFE\FF", [3 x i8] c"\05\F7\01"], [2 x [3 x i8]] [[3 x i8] c"\00E\00", [3 x i8] c"\00\00\01"], [2 x [3 x i8]] [[3 x i8] c"\FF\00\FF", [3 x i8] c"\00\F7\F7"], [2 x [3 x i8]] [[3 x i8] zeroinitializer, [3 x i8] c"\05\00\F7"]], align 16
@.str.40 = private unnamed_addr constant [15 x i8] c"g_851[i][j][k]\00", align 1
@.str.41 = private unnamed_addr constant [22 x i8] c"index = [%d][%d][%d]\0A\00", align 1
@g_858 = internal global i32 1446379656, align 4
@.str.42 = private unnamed_addr constant [6 x i8] c"g_858\00", align 1
@.str.43 = private unnamed_addr constant [12 x i8] c"g_900[i].f0\00", align 1
@.str.44 = private unnamed_addr constant [15 x i8] c"g_900[i].f1.f0\00", align 1
@.str.45 = private unnamed_addr constant [12 x i8] c"g_900[i].f2\00", align 1
@.str.46 = private unnamed_addr constant [12 x i8] c"g_900[i].f3\00", align 1
@.str.47 = private unnamed_addr constant [12 x i8] c"g_900[i].f4\00", align 1
@.str.48 = private unnamed_addr constant [12 x i8] c"g_900[i].f5\00", align 1
@.str.49 = private unnamed_addr constant [12 x i8] c"g_900[i].f6\00", align 1
@.str.50 = private unnamed_addr constant [12 x i8] c"g_900[i].f7\00", align 1
@.str.51 = private unnamed_addr constant [12 x i8] c"g_900[i].f8\00", align 1
@.str.52 = private unnamed_addr constant [12 x i8] c"g_904[i].f0\00", align 1
@.str.53 = private unnamed_addr constant [15 x i8] c"g_904[i].f1.f0\00", align 1
@.str.54 = private unnamed_addr constant [12 x i8] c"g_904[i].f2\00", align 1
@.str.55 = private unnamed_addr constant [12 x i8] c"g_904[i].f3\00", align 1
@.str.56 = private unnamed_addr constant [12 x i8] c"g_904[i].f4\00", align 1
@.str.57 = private unnamed_addr constant [12 x i8] c"g_904[i].f5\00", align 1
@.str.58 = private unnamed_addr constant [12 x i8] c"g_904[i].f6\00", align 1
@.str.59 = private unnamed_addr constant [12 x i8] c"g_904[i].f7\00", align 1
@.str.60 = private unnamed_addr constant [12 x i8] c"g_904[i].f8\00", align 1
@g_1125 = internal global i32 1, align 4
@.str.61 = private unnamed_addr constant [7 x i8] c"g_1125\00", align 1
@g_1135 = internal global [9 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], align 16
@.str.62 = private unnamed_addr constant [10 x i8] c"g_1135[i]\00", align 1
@g_1155 = internal global i32 987501342, align 4
@.str.63 = private unnamed_addr constant [7 x i8] c"g_1155\00", align 1
@g_1170 = internal global i32 1814681865, align 4
@.str.64 = private unnamed_addr constant [7 x i8] c"g_1170\00", align 1
@g_1193 = internal global i64 0, align 8
@.str.65 = private unnamed_addr constant [7 x i8] c"g_1193\00", align 1
@g_1244 = internal global [10 x [3 x i16]] [[3 x i16] [i16 -10831, i16 -9, i16 -9], [3 x i16] [i16 0, i16 -1, i16 10118], [3 x i16] [i16 -10831, i16 -7, i16 -10831], [3 x i16] [i16 -6, i16 0, i16 10118], [3 x i16] [i16 -30140, i16 -30140, i16 -9], [3 x i16] zeroinitializer, [3 x i16] [i16 -9, i16 -7, i16 0], [3 x i16] [i16 0, i16 -1, i16 0], [3 x i16] [i16 -30140, i16 -9, i16 0], [3 x i16] [i16 -6, i16 -6, i16 0]], align 16
@.str.66 = private unnamed_addr constant [13 x i8] c"g_1244[i][j]\00", align 1
@g_1278 = internal global i32 834154048, align 4
@.str.67 = private unnamed_addr constant [7 x i8] c"g_1278\00", align 1
@crc32_context = internal global i32 -1, align 4
@crc32_tab = internal global [256 x i32] zeroinitializer, align 16
@__const.func_1.l_636 = private unnamed_addr constant { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 -5119828639504532253, %struct.S0 { i32 -1 }, i32 -7, i8 34, [3 x i8] zeroinitializer, i32 5, i64 4989374717101044599, i16 20426, i16 -24320, i32 -1792037052 }, align 8
@g_1134 = internal global ptr getelementptr (i8, ptr @g_900, i64 194), align 8
@g_1070 = internal global ptr getelementptr (i8, ptr @g_851, i64 23), align 8
@g_1113 = internal global ptr @g_30, align 8
@g_903 = internal global ptr getelementptr (i8, ptr @g_904, i64 240), align 8
@g_597 = internal global [6 x ptr] [ptr @g_295, ptr @g_295, ptr @g_295, ptr @g_295, ptr @g_295, ptr @g_295], align 16
@__const.func_16.l_701 = private unnamed_addr constant %struct.S0 { i32 -1 }, align 1
@__const.func_16.l_789 = private unnamed_addr constant [5 x [3 x ptr]] [[3 x ptr] [ptr null, ptr null, ptr getelementptr (i8, ptr @g_61, i64 4)], [3 x ptr] [ptr getelementptr (i8, ptr @g_61, i64 4), ptr getelementptr (i8, ptr @g_61, i64 4), ptr getelementptr (i8, ptr @g_61, i64 4)], [3 x ptr] [ptr null, ptr null, ptr getelementptr (i8, ptr @g_61, i64 4)], [3 x ptr] [ptr getelementptr (i8, ptr @g_61, i64 4), ptr getelementptr (i8, ptr @g_61, i64 4), ptr getelementptr (i8, ptr @g_61, i64 4)], [3 x ptr] [ptr null, ptr null, ptr getelementptr (i8, ptr @g_61, i64 4)]], align 16
@__const.func_16.l_792 = private unnamed_addr constant [10 x [3 x %struct.S0]] [[3 x %struct.S0] [%struct.S0 { i32 -1 }, %struct.S0 { i32 -1 }, %struct.S0 { i32 555758008 }], [3 x %struct.S0] [%struct.S0 { i32 2 }, %struct.S0 { i32 2 }, %struct.S0 zeroinitializer], [3 x %struct.S0] [%struct.S0 { i32 -1 }, %struct.S0 { i32 -1 }, %struct.S0 { i32 555758008 }], [3 x %struct.S0] [%struct.S0 { i32 2 }, %struct.S0 { i32 2 }, %struct.S0 zeroinitializer], [3 x %struct.S0] [%struct.S0 { i32 -1 }, %struct.S0 { i32 -1 }, %struct.S0 { i32 555758008 }], [3 x %struct.S0] [%struct.S0 { i32 2 }, %struct.S0 { i32 2 }, %struct.S0 zeroinitializer], [3 x %struct.S0] [%struct.S0 { i32 -1 }, %struct.S0 { i32 -1 }, %struct.S0 { i32 555758008 }], [3 x %struct.S0] [%struct.S0 { i32 2 }, %struct.S0 { i32 2 }, %struct.S0 zeroinitializer], [3 x %struct.S0] [%struct.S0 { i32 -1 }, %struct.S0 { i32 -1 }, %struct.S0 { i32 555758008 }], [3 x %struct.S0] [%struct.S0 { i32 2 }, %struct.S0 { i32 2 }, %struct.S0 zeroinitializer]], align 16
@g_337 = internal global ptr null, align 8
@__const.func_16.l_1126 = private unnamed_addr constant [3 x %struct.S0] [%struct.S0 { i32 1 }, %struct.S0 { i32 1 }, %struct.S0 { i32 1 }], align 1
@__const.func_21.l_638 = private unnamed_addr constant [6 x [8 x [5 x ptr]]] [[8 x [5 x ptr]] [[5 x ptr] [ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 28), ptr getelementptr (i8, ptr @g_110, i64 32), ptr @g_379, ptr @g_3], [5 x ptr] [ptr @g_3, ptr @g_30, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 64)], [5 x ptr] [ptr null, ptr @g_379, ptr @g_3, ptr null, ptr @g_379], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 64), ptr getelementptr (i8, ptr @g_110, i64 52), ptr @g_30, ptr getelementptr (i8, ptr @g_110, i64 20), ptr @g_30], [5 x ptr] [ptr @g_379, ptr null, ptr @g_3, ptr @g_3, ptr null], [5 x ptr] [ptr null, ptr null, ptr @g_3, ptr @g_30, ptr @g_110], [5 x ptr] [ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 136), ptr @g_3, ptr @g_30, ptr @g_379], [5 x ptr] [ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 20), ptr @g_30, ptr @g_30]], [8 x [5 x ptr]] [[5 x ptr] [ptr @g_3, ptr null, ptr null, ptr @g_3, ptr @g_3], [5 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_110, i64 116), ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_379], [5 x ptr] [ptr @g_379, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 32), ptr @g_3], [5 x ptr] [ptr null, ptr null, ptr getelementptr (i8, ptr @g_110, i64 64), ptr getelementptr (i8, ptr @g_110, i64 48), ptr getelementptr (i8, ptr @g_110, i64 20)], [5 x ptr] [ptr @g_3, ptr @g_30, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 104), ptr @g_3], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 64), ptr getelementptr (i8, ptr @g_110, i64 20), ptr getelementptr (i8, ptr @g_110, i64 52), ptr null, ptr @g_110], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 104), ptr @g_30, ptr null, ptr @g_379, ptr @g_3], [5 x ptr] [ptr @g_3, ptr null, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_379]], [8 x [5 x ptr]] [[5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 136), ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 32), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124)], [5 x ptr] [ptr @g_30, ptr getelementptr (i8, ptr @g_110, i64 92), ptr @g_30, ptr @g_3, ptr @g_3], [5 x ptr] [ptr null, ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_379], [5 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_110, i64 116), ptr null, ptr @g_379, ptr null], [5 x ptr] [ptr null, ptr @g_379, ptr @g_3, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 32)], [5 x ptr] [ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 48), ptr @g_30, ptr null, ptr @g_30], [5 x ptr] [ptr @g_379, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 32), ptr @g_30, ptr @g_3], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 52), ptr @g_379, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 52), ptr getelementptr (i8, ptr @g_110, i64 116)]], [8 x [5 x ptr]] [[5 x ptr] [ptr @g_379, ptr @g_379, ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 48), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 52), ptr null, ptr null], [5 x ptr] [ptr null, ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_379], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 92), ptr @g_30, ptr getelementptr (i8, ptr @g_110, i64 64), ptr getelementptr (i8, ptr @g_110, i64 52), ptr @g_30], [5 x ptr] [ptr @g_379, ptr null, ptr @g_3, ptr @g_30, ptr getelementptr (i8, ptr @g_110, i64 124)], [5 x ptr] [ptr @g_379, ptr null, ptr @g_3, ptr null, ptr @g_379], [5 x ptr] [ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124)], [5 x ptr] [ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_379, ptr @g_379, ptr @g_379]], [8 x [5 x ptr]] [[5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 40), ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124)], [5 x ptr] [ptr @g_3, ptr @g_379, ptr @g_30, ptr @g_3, ptr @g_379], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 136), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124)], [5 x ptr] [ptr @g_379, ptr @g_30, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_30], [5 x ptr] [ptr @g_3, ptr null, ptr @g_30, ptr @g_379, ptr @g_379], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 124), ptr null, ptr getelementptr (i8, ptr @g_110, i64 116), ptr null, ptr null], [5 x ptr] [ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 40), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 104), ptr @g_3], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3, ptr @g_30, ptr getelementptr (i8, ptr @g_110, i64 48), ptr getelementptr (i8, ptr @g_110, i64 116)]], [8 x [5 x ptr]] [[5 x ptr] [ptr @g_3, ptr null, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 32), ptr @g_3], [5 x ptr] [ptr @g_379, ptr @g_30, ptr @g_30, ptr getelementptr (i8, ptr @g_110, i64 20), ptr @g_30], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr null, ptr getelementptr (i8, ptr @g_110, i64 32)], [5 x ptr] [ptr @g_3, ptr @g_30, ptr @g_30, ptr @g_3, ptr null], [5 x ptr] [ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 32), ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_379], [5 x ptr] [ptr @g_3, ptr @g_30, ptr getelementptr (i8, ptr @g_110, i64 92), ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3], [5 x ptr] [ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 136), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124)], [5 x ptr] [ptr @g_379, ptr @g_30, ptr getelementptr (i8, ptr @g_110, i64 20), ptr @g_379, ptr @g_379]]], align 16
@__const.func_33.l_529 = private unnamed_addr constant { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 4, %struct.S0 { i32 -6 }, i32 1, i8 40, [3 x i8] zeroinitializer, i32 5, i64 4526973984967885796, i16 -21082, i16 0, i32 -1 }, align 8
@__const.func_33.l_554 = private unnamed_addr constant [4 x [10 x i32]] [[10 x i32] [i32 1054216924, i32 1, i32 1, i32 1054216924, i32 2127052740, i32 1, i32 2127052740, i32 1, i32 3, i32 3], [10 x i32] [i32 2127052740, i32 3, i32 -1, i32 811116982, i32 811116982, i32 -1, i32 3, i32 2127052740, i32 3, i32 -1], [10 x i32] [i32 1, i32 1, i32 811116982, i32 1, i32 1, i32 -1, i32 -1, i32 1, i32 1, i32 811116982], [10 x i32] [i32 2127052740, i32 2127052740, i32 811116982, i32 1, i32 1054216924, i32 1, i32 811116982, i32 2127052740, i32 2127052740, i32 811116982]], align 16
@__const.func_33.l_603 = private unnamed_addr constant [6 x [8 x i32]] [[8 x i32] [i32 -1609481529, i32 -5, i32 -5, i32 -1, i32 1, i32 -1, i32 -5, i32 -5], [8 x i32] [i32 -1274643173, i32 -5, i32 -4, i32 -1, i32 -1417480982, i32 -7, i32 -7, i32 -1417480982], [8 x i32] [i32 600512868, i32 -1417480982, i32 -1417480982, i32 600512868, i32 -1274643173, i32 -5, i32 -7, i32 -1609481529], [8 x i32] [i32 -5, i32 600512868, i32 -4, i32 -7, i32 -4, i32 600512868, i32 -5, i32 1], [8 x i32] [i32 -4, i32 600512868, i32 -5, i32 1, i32 -5, i32 -5, i32 1, i32 -5], [8 x i32] [i32 -1417480982, i32 -1417480982, i32 600512868, i32 -1274643173, i32 -5, i32 -7, i32 -1609481529, i32 -7]], align 16
@__const.func_33.l_630 = private unnamed_addr constant [4 x [1 x i64]] [[1 x i64] [i64 1], [1 x i64] [i64 -2681575728975282304], [1 x i64] [i64 1], [1 x i64] [i64 -2681575728975282304]], align 16
@g_616 = internal global [7 x [4 x [7 x ptr]]] [[4 x [7 x ptr]] [[7 x ptr] [ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 60), ptr null, ptr null, ptr @g_379, ptr @g_379], [7 x ptr] [ptr null, ptr null, ptr @g_379, ptr null, ptr null, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124)], [7 x ptr] [ptr null, ptr @g_3, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 132), ptr getelementptr (i8, ptr @g_110, i64 124), ptr null, ptr @g_379], [7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 44), ptr getelementptr (i8, ptr @g_110, i64 36), ptr getelementptr (i8, ptr @g_110, i64 124)]], [4 x [7 x ptr]] [[7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_110, i64 132), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 32), ptr getelementptr (i8, ptr @g_110, i64 124), ptr null], [7 x ptr] [ptr null, ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 28)], [7 x ptr] [ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 28), ptr getelementptr (i8, ptr @g_110, i64 36)], [7 x ptr] [ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 60), ptr null, ptr null, ptr @g_379, ptr @g_379]], [4 x [7 x ptr]] [[7 x ptr] [ptr null, ptr null, ptr @g_379, ptr null, ptr null, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124)], [7 x ptr] [ptr null, ptr @g_3, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 132), ptr getelementptr (i8, ptr @g_110, i64 124), ptr null, ptr @g_379], [7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 44), ptr getelementptr (i8, ptr @g_110, i64 36), ptr getelementptr (i8, ptr @g_110, i64 124)], [7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_110, i64 132), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 32), ptr getelementptr (i8, ptr @g_110, i64 124), ptr null]], [4 x [7 x ptr]] [[7 x ptr] [ptr null, ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 28)], [7 x ptr] [ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 28), ptr getelementptr (i8, ptr @g_110, i64 36)], [7 x ptr] [ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 60), ptr null, ptr null, ptr @g_379, ptr @g_379], [7 x ptr] [ptr null, ptr null, ptr @g_379, ptr null, ptr null, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124)]], [4 x [7 x ptr]] [[7 x ptr] [ptr null, ptr @g_3, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 132), ptr getelementptr (i8, ptr @g_110, i64 124), ptr null, ptr @g_379], [7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 44), ptr getelementptr (i8, ptr @g_110, i64 36), ptr getelementptr (i8, ptr @g_110, i64 124)], [7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_110, i64 132), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 32), ptr getelementptr (i8, ptr @g_110, i64 124), ptr null], [7 x ptr] [ptr null, ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 28)]], [4 x [7 x ptr]] [[7 x ptr] [ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 28), ptr getelementptr (i8, ptr @g_110, i64 36)], [7 x ptr] [ptr null, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 60), ptr null, ptr null, ptr @g_379, ptr @g_379], [7 x ptr] [ptr null, ptr null, ptr @g_379, ptr null, ptr null, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124)], [7 x ptr] [ptr null, ptr @g_3, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 132), ptr getelementptr (i8, ptr @g_110, i64 124), ptr null, ptr @g_379]], [4 x [7 x ptr]] [[7 x ptr] [ptr @g_379, ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_3, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 60), ptr getelementptr (i8, ptr @g_110, i64 124)], [7 x ptr] [ptr @g_379, ptr null, ptr null, ptr @g_3, ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr @g_379], [7 x ptr] [ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 80), ptr null, ptr null, ptr @g_379, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124)], [7 x ptr] [ptr @g_379, ptr null, ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 124), ptr getelementptr (i8, ptr @g_110, i64 60)]]], align 16
@g_144 = internal global ptr null, align 8
@constinit = private constant [9 x ptr] [ptr null, ptr null, ptr getelementptr (i8, ptr @g_616, i64 216), ptr getelementptr (i8, ptr @g_616, i64 216), ptr getelementptr (i8, ptr @g_616, i64 216), ptr getelementptr (i8, ptr @g_616, i64 216), ptr getelementptr (i8, ptr @g_616, i64 216), ptr null, ptr null], align 8
@__const.func_33.l_489 = private unnamed_addr constant [3 x [2 x [9 x i32]]] [[2 x [9 x i32]] [[9 x i32] [i32 1527369427, i32 -9, i32 0, i32 1097288409, i32 1097288409, i32 0, i32 -9, i32 1527369427, i32 -9], [9 x i32] [i32 1352387582, i32 -1, i32 0, i32 0, i32 -1, i32 1352387582, i32 1097288409, i32 1352387582, i32 -1]], [2 x [9 x i32]] [[9 x i32] [i32 1352387582, i32 -9, i32 -9, i32 1352387582, i32 1527369427, i32 -1, i32 1527369427, i32 1352387582, i32 -9], [9 x i32] [i32 1527369427, i32 1527369427, i32 1097288409, i32 -1, i32 1352387582, i32 0, i32 1527369427, i32 1836794307, i32 1836794307]], [2 x [9 x i32]] [[9 x i32] [i32 -1, i32 -9, i32 1836794307, i32 0, i32 1836794307, i32 -9, i32 -1, i32 -1, i32 -9], [9 x i32] [i32 0, i32 -9, i32 1527369427, i32 -9, i32 0, i32 1097288409, i32 1097288409, i32 0, i32 -9]]], align 16
@g_493 = internal global ptr @g_130, align 8
@__const.func_33.l_566 = private unnamed_addr constant [3 x %struct.S0] [%struct.S0 { i32 1060529725 }, %struct.S0 { i32 1060529725 }, %struct.S0 { i32 1060529725 }], align 1
@__const.func_33.l_608 = private unnamed_addr constant [8 x [10 x [3 x i32]]] [[10 x [3 x i32]] [[3 x i32] [i32 7, i32 1, i32 1310091019], [3 x i32] [i32 1, i32 0, i32 1], [3 x i32] [i32 0, i32 2018944450, i32 0], [3 x i32] [i32 -115441737, i32 -1, i32 3], [3 x i32] [i32 1, i32 -1273479115, i32 1], [3 x i32] [i32 0, i32 -1143001948, i32 1], [3 x i32] [i32 -1143001948, i32 3, i32 1], [3 x i32] [i32 1, i32 -633157189, i32 1], [3 x i32] [i32 -1034237789, i32 -633157189, i32 8], [3 x i32] [i32 3, i32 3, i32 4]], [10 x [3 x i32]] [[3 x i32] [i32 -3, i32 -1143001948, i32 -115441737], [3 x i32] [i32 1428260490, i32 -1273479115, i32 7], [3 x i32] [i32 -1, i32 -1, i32 1], [3 x i32] [i32 -351287519, i32 2018944450, i32 -479138684], [3 x i32] [i32 2129541784, i32 0, i32 3], [3 x i32] [i32 1, i32 1, i32 1019960858], [3 x i32] [i32 1310091019, i32 2129541784, i32 3], [3 x i32] [i32 1, i32 -8, i32 -479138684], [3 x i32] [i32 -1273479115, i32 9, i32 1], [3 x i32] [i32 3, i32 1310091019, i32 7]], [10 x [3 x i32]] [[3 x i32] [i32 -3, i32 1655126321, i32 -115441737], [3 x i32] [i32 1, i32 -3, i32 4], [3 x i32] [i32 -1, i32 9, i32 8], [3 x i32] [i32 0, i32 -479138684, i32 1], [3 x i32] [i32 0, i32 4, i32 1], [3 x i32] [i32 -1, i32 1, i32 1], [3 x i32] [i32 1, i32 0, i32 1], [3 x i32] [i32 -3, i32 3, i32 3], [3 x i32] [i32 3, i32 1428260490, i32 0], [3 x i32] [i32 -1273479115, i32 958454218, i32 1]], [10 x [3 x i32]] [[3 x i32] [i32 1, i32 -1, i32 1310091019], [3 x i32] [i32 1310091019, i32 1, i32 9], [3 x i32] [i32 1, i32 -1, i32 3], [3 x i32] [i32 2129541784, i32 958454218, i32 -8], [3 x i32] [i32 -351287519, i32 1428260490, i32 1], [3 x i32] [i32 -1, i32 3, i32 2129541784], [3 x i32] [i32 1428260490, i32 0, i32 1], [3 x i32] [i32 -3, i32 1, i32 1655126321], [3 x i32] [i32 3, i32 4, i32 0], [3 x i32] [i32 -1034237789, i32 -479138684, i32 0]], [10 x [3 x i32]] [[3 x i32] [i32 1, i32 9, i32 1655126321], [3 x i32] [i32 -1143001948, i32 -3, i32 1], [3 x i32] [i32 0, i32 1655126321, i32 2129541784], [3 x i32] [i32 1, i32 1310091019, i32 1], [3 x i32] [i32 -115441737, i32 9, i32 -8], [3 x i32] [i32 0, i32 -8, i32 3], [3 x i32] [i32 1, i32 2129541784, i32 9], [3 x i32] [i32 7, i32 1, i32 1310091019], [3 x i32] [i32 1, i32 0, i32 1], [3 x i32] [i32 0, i32 2018944450, i32 0]], [10 x [3 x i32]] [[3 x i32] [i32 -115441737, i32 -1, i32 3], [3 x i32] [i32 1, i32 -1273479115, i32 1], [3 x i32] [i32 0, i32 -1143001948, i32 1], [3 x i32] [i32 -1143001948, i32 3, i32 1], [3 x i32] [i32 1, i32 -633157189, i32 0], [3 x i32] [i32 -351287519, i32 1, i32 -935597287], [3 x i32] [i32 1655126321, i32 0, i32 1019960858], [3 x i32] [i32 -1034237789, i32 7, i32 4], [3 x i32] [i32 3, i32 -3, i32 1], [3 x i32] [i32 -1, i32 -1, i32 0]], [10 x [3 x i32]] [[3 x i32] [i32 1, i32 -3, i32 9], [3 x i32] [i32 -1, i32 -1143001948, i32 0], [3 x i32] [i32 1, i32 -1, i32 -1273479115], [3 x i32] [i32 3, i32 -1, i32 0], [3 x i32] [i32 1, i32 1, i32 9], [3 x i32] [i32 -3, i32 -1632754323, i32 0], [3 x i32] [i32 0, i32 3, i32 1], [3 x i32] [i32 -479138684, i32 -115441737, i32 4], [3 x i32] [i32 -1292056085, i32 -479138684, i32 1019960858], [3 x i32] [i32 0, i32 1, i32 -935597287]], [10 x [3 x i32]] [[3 x i32] [i32 0, i32 9, i32 0], [3 x i32] [i32 0, i32 1019960858, i32 -1292056085], [3 x i32] [i32 0, i32 1, i32 1], [3 x i32] [i32 -1292056085, i32 1, i32 958454218], [3 x i32] [i32 -479138684, i32 1655126321, i32 1655126321], [3 x i32] [i32 0, i32 3, i32 0], [3 x i32] [i32 -3, i32 8, i32 -1], [3 x i32] [i32 1, i32 -633157189, i32 3], [3 x i32] [i32 3, i32 -1292056085, i32 1], [3 x i32] [i32 1, i32 -633157189, i32 1]]], align 16
@g_492 = internal global [9 x ptr] [ptr @g_493, ptr @g_493, ptr @g_493, ptr @g_493, ptr @g_493, ptr @g_493, ptr @g_493, ptr @g_493, ptr @g_493], align 16
@g_233 = internal global ptr @g_234, align 8
@__const.func_33.l_520 = private unnamed_addr constant [8 x i32] [i32 1, i32 1, i32 1, i32 1, i32 1, i32 1, i32 1, i32 1], align 16
@__const.func_33.l_579 = private unnamed_addr constant %struct.S0 { i32 -8 }, align 1
@constinit.68 = private constant [6 x ptr] [ptr @g_144, ptr @g_144, ptr @g_144, ptr @g_144, ptr @g_144, ptr @g_144], align 8
@__const.func_33.l_507 = private unnamed_addr constant [4 x [9 x i8]] [[9 x i8] c"\17\17\89\06\FF/\01\FD\01", [9 x i8] c"\17\E3//\E3\17\06\00\01", [9 x i8] c"\FD\00\89\01\E3\E3\01\89\00", [9 x i8] c"\E3\16\17\FF\FF\00\06\06\00"], align 16
@__const.func_33.l_516 = private unnamed_addr constant [5 x [6 x i32]] [[6 x i32] [i32 -1, i32 -1097184805, i32 -1092445064, i32 0, i32 -1092445064, i32 -1097184805], [6 x i32] [i32 -1092445064, i32 -1, i32 -25510709, i32 9, i32 9, i32 -25510709], [6 x i32] [i32 -1092445064, i32 -1092445064, i32 9, i32 0, i32 1, i32 0], [6 x i32] [i32 -1, i32 -1092445064, i32 -1, i32 -25510709, i32 9, i32 9], [6 x i32] [i32 -1097184805, i32 -1, i32 -1, i32 -1097184805, i32 -1092445064, i32 0]], align 16
@g_150 = internal global ptr getelementptr (i8, ptr @g_77, i64 8), align 8
@__const.func_33.l_524 = private unnamed_addr constant [1 x [1 x [5 x ptr]]] [[1 x [5 x ptr]] [[5 x ptr] [ptr @g_144, ptr @g_144, ptr @g_144, ptr @g_144, ptr @g_144]]], align 16
@__const.func_33.l_552 = private unnamed_addr constant [9 x [4 x [4 x i32]]] [[4 x [4 x i32]] [[4 x i32] [i32 12896614, i32 1615544578, i32 1802649506, i32 -1538955098], [4 x i32] [i32 1802649506, i32 -1538955098, i32 1, i32 1615544578], [4 x i32] [i32 12896614, i32 -1025597900, i32 1, i32 1119343450], [4 x i32] [i32 1802649506, i32 7, i32 1802649506, i32 -303737322]], [4 x [4 x i32]] [[4 x i32] [i32 12896614, i32 0, i32 1802649506, i32 614702528], [4 x i32] [i32 1802649506, i32 614702528, i32 1, i32 0], [4 x i32] [i32 12896614, i32 -303737322, i32 1, i32 7], [4 x i32] [i32 1802649506, i32 1119343450, i32 1802649506, i32 -1025597900]], [4 x [4 x i32]] [[4 x i32] [i32 12896614, i32 1615544578, i32 1802649506, i32 -1538955098], [4 x i32] [i32 1802649506, i32 -1538955098, i32 1, i32 1615544578], [4 x i32] [i32 12896614, i32 -1025597900, i32 1, i32 1119343450], [4 x i32] [i32 1802649506, i32 7, i32 1802649506, i32 -303737322]], [4 x [4 x i32]] [[4 x i32] [i32 12896614, i32 0, i32 1802649506, i32 614702528], [4 x i32] [i32 1802649506, i32 614702528, i32 1, i32 0], [4 x i32] [i32 12896614, i32 -303737322, i32 1, i32 7], [4 x i32] [i32 1802649506, i32 1119343450, i32 1802649506, i32 -1025597900]], [4 x [4 x i32]] [[4 x i32] [i32 12896614, i32 1615544578, i32 1802649506, i32 -1538955098], [4 x i32] [i32 1802649506, i32 -1538955098, i32 1, i32 1615544578], [4 x i32] [i32 12896614, i32 -1025597900, i32 1, i32 1119343450], [4 x i32] [i32 1802649506, i32 7, i32 1802649506, i32 -303737322]], [4 x [4 x i32]] [[4 x i32] [i32 12896614, i32 0, i32 1802649506, i32 614702528], [4 x i32] [i32 1802649506, i32 614702528, i32 1, i32 0], [4 x i32] [i32 12896614, i32 -303737322, i32 1, i32 7], [4 x i32] [i32 1802649506, i32 1119343450, i32 1802649506, i32 -1025597900]], [4 x [4 x i32]] [[4 x i32] [i32 12896614, i32 1615544578, i32 1802649506, i32 -1538955098], [4 x i32] [i32 1802649506, i32 -1538955098, i32 1, i32 1615544578], [4 x i32] [i32 12896614, i32 -1025597900, i32 1, i32 1119343450], [4 x i32] [i32 1802649506, i32 7, i32 1802649506, i32 -303737322]], [4 x [4 x i32]] [[4 x i32] [i32 12896614, i32 0, i32 1802649506, i32 614702528], [4 x i32] [i32 1802649506, i32 614702528, i32 1, i32 0], [4 x i32] [i32 12896614, i32 -303737322, i32 1, i32 7], [4 x i32] [i32 1802649506, i32 1119343450, i32 1802649506, i32 -1025597900]], [4 x [4 x i32]] [[4 x i32] [i32 12896614, i32 1615544578, i32 1802649506, i32 -1538955098], [4 x i32] [i32 1802649506, i32 -1538955098, i32 1, i32 1615544578], [4 x i32] [i32 12896614, i32 -1025597900, i32 1, i32 1119343450], [4 x i32] [i32 1802649506, i32 7, i32 1802649506, i32 -303737322]]], align 16
@g_148 = internal global ptr getelementptr (i8, ptr @g_77, i64 24), align 8
@g_595 = internal global ptr @g_596, align 8
@__const.func_33.l_602 = private unnamed_addr constant [9 x i32] [i32 -1, i32 -2, i32 -2, i32 -1, i32 -2, i32 -2, i32 -1, i32 -2, i32 -2], align 16
@g_234 = internal constant ptr getelementptr (i8, ptr @g_77, i64 36), align 8
@g_596 = internal global ptr getelementptr (i8, ptr @g_597, i64 40), align 8
@__const.func_39.l_49 = private unnamed_addr constant { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 -6041092782362681176, %struct.S0 { i32 -1243616505 }, i32 -888032871, i8 -4, [3 x i8] zeroinitializer, i32 1295220948, i64 -777992566464205054, i16 1, i16 -1, i32 1628134523 }, align 8
@__const.func_39.l_459 = private unnamed_addr constant [10 x [6 x i32]] [[6 x i32] [i32 196747056, i32 1, i32 -2, i32 1, i32 196747056, i32 2146967703], [6 x i32] [i32 0, i32 2146967703, i32 1957897208, i32 196747056, i32 5, i32 -1552843306], [6 x i32] [i32 0, i32 312479515, i32 5, i32 2146967703, i32 -1552843306, i32 -1552843306], [6 x i32] [i32 -3, i32 1957897208, i32 1957897208, i32 -3, i32 1741273320, i32 2146967703], [6 x i32] [i32 -1552843306, i32 -6, i32 -2, i32 2, i32 1, i32 5], [6 x i32] [i32 -2, i32 0, i32 -1, i32 312479515, i32 1, i32 312479515], [6 x i32] [i32 -853888856, i32 -6, i32 -853888856, i32 761061325, i32 1741273320, i32 0], [6 x i32] [i32 2146967703, i32 1957897208, i32 196747056, i32 5, i32 -1552843306, i32 1741273320], [6 x i32] [i32 2, i32 312479515, i32 761061325, i32 5, i32 5, i32 761061325], [6 x i32] [i32 2146967703, i32 2146967703, i32 -6, i32 761061325, i32 196747056, i32 -853888856]], align 16
@__const.func_39.l_47 = private unnamed_addr constant [10 x [6 x ptr]] [[6 x ptr] [ptr @g_3, ptr @g_3, ptr @g_3, ptr null, ptr null, ptr @g_3], [6 x ptr] [ptr @g_3, ptr @g_3, ptr @g_3, ptr null, ptr @g_3, ptr @g_3], [6 x ptr] [ptr @g_3, ptr @g_3, ptr null, ptr @g_3, ptr @g_3, ptr @g_3], [6 x ptr] [ptr @g_3, ptr null, ptr @g_3, ptr null, ptr @g_3, ptr @g_3], [6 x ptr] [ptr @g_3, ptr null, ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3], [6 x ptr] [ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3], [6 x ptr] [ptr @g_3, ptr @g_3, ptr @g_3, ptr null, ptr null, ptr @g_3], [6 x ptr] [ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3, ptr null, ptr @g_3], [6 x ptr] [ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3], [6 x ptr] [ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3, ptr @g_3]], align 16
@__const.func_39.l_133 = private unnamed_addr constant [9 x { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }] [{ i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 -1575760877 }, i32 -1, i8 3, [3 x i8] zeroinitializer, i32 1261105908, i64 -6, i16 -10155, i16 -7, i32 -315052255 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 5208572882274432927, %struct.S0 { i32 -1 }, i32 2, i8 -75, [3 x i8] zeroinitializer, i32 -1145799452, i64 -2859220170220481201, i16 -11348, i16 0, i32 5 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 -1575760877 }, i32 -1, i8 3, [3 x i8] zeroinitializer, i32 1261105908, i64 -6, i16 -10155, i16 -7, i32 -315052255 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 -1575760877 }, i32 -1, i8 3, [3 x i8] zeroinitializer, i32 1261105908, i64 -6, i16 -10155, i16 -7, i32 -315052255 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 5208572882274432927, %struct.S0 { i32 -1 }, i32 2, i8 -75, [3 x i8] zeroinitializer, i32 -1145799452, i64 -2859220170220481201, i16 -11348, i16 0, i32 5 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 -1575760877 }, i32 -1, i8 3, [3 x i8] zeroinitializer, i32 1261105908, i64 -6, i16 -10155, i16 -7, i32 -315052255 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 -1575760877 }, i32 -1, i8 3, [3 x i8] zeroinitializer, i32 1261105908, i64 -6, i16 -10155, i16 -7, i32 -315052255 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 5208572882274432927, %struct.S0 { i32 -1 }, i32 2, i8 -75, [3 x i8] zeroinitializer, i32 -1145799452, i64 -2859220170220481201, i16 -11348, i16 0, i32 5 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 -1575760877 }, i32 -1, i8 3, [3 x i8] zeroinitializer, i32 1261105908, i64 -6, i16 -10155, i16 -7, i32 -315052255 }], align 16
@__const.func_39.l_127 = private unnamed_addr constant %struct.S0 { i32 -1429265879 }, align 1
@__const.func_39.l_140 = private unnamed_addr constant %struct.S0 { i32 -1 }, align 1
@__const.func_39.l_463 = private unnamed_addr constant [10 x [2 x [7 x i32]]] [[2 x [7 x i32]] [[7 x i32] [i32 -9, i32 1057984867, i32 -1460126425, i32 -1460126425, i32 1057984867, i32 -9, i32 2042550629], [7 x i32] [i32 -845334906, i32 -1460126425, i32 6, i32 2042550629, i32 -4, i32 -845334906, i32 -4]], [2 x [7 x i32]] [[7 x i32] [i32 1057984867, i32 2042550629, i32 1057984867, i32 6, i32 -4, i32 -9, i32 9], [7 x i32] [i32 1052037398, i32 0, i32 -9, i32 6, i32 -9, i32 0, i32 1052037398]], [2 x [7 x i32]] [[7 x i32] [i32 0, i32 -1460126425, i32 9, i32 -4, i32 654954526, i32 -9, i32 654954526], [7 x i32] [i32 0, i32 654954526, i32 654954526, i32 0, i32 1057984867, i32 -845334906, i32 6]], [2 x [7 x i32]] [[7 x i32] [i32 1052037398, i32 -845334906, i32 9, i32 1057984867, i32 1057984867, i32 9, i32 -845334906], [7 x i32] [i32 1057984867, i32 1052037398, i32 -9, i32 -1460126425, i32 654954526, i32 6, i32 6]], [2 x [7 x i32]] [[7 x i32] [i32 -9, i32 1052037398, i32 1057984867, i32 1052037398, i32 -9, i32 -1460126425, i32 654954526], [7 x i32] [i32 9, i32 -845334906, i32 1052037398, i32 -1460126425, i32 -4, i32 -1460126425, i32 1052037398]], [2 x [7 x i32]] [[7 x i32] [i32 654954526, i32 654954526, i32 0, i32 1057984867, i32 -845334906, i32 6, i32 9], [7 x i32] [i32 9, i32 -1460126425, i32 0, i32 0, i32 -1460126425, i32 9, i32 -4]], [2 x [7 x i32]] [[7 x i32] [i32 -9, i32 0, i32 1052037398, i32 -4, i32 -845334906, i32 -845334906, i32 -4], [7 x i32] [i32 1057984867, i32 2042550629, i32 1057984867, i32 6, i32 -4, i32 -9, i32 9]], [2 x [7 x i32]] [[7 x i32] [i32 1052037398, i32 0, i32 -9, i32 6, i32 -9, i32 0, i32 1052037398], [7 x i32] [i32 0, i32 -1460126425, i32 9, i32 -4, i32 654954526, i32 -9, i32 654954526]], [2 x [7 x i32]] [[7 x i32] [i32 0, i32 654954526, i32 654954526, i32 0, i32 1057984867, i32 -845334906, i32 6], [7 x i32] [i32 1052037398, i32 -845334906, i32 9, i32 1057984867, i32 1057984867, i32 9, i32 -845334906]], [2 x [7 x i32]] [[7 x i32] [i32 1057984867, i32 1052037398, i32 -9, i32 -1460126425, i32 654954526, i32 6, i32 6], [7 x i32] [i32 -9, i32 1052037398, i32 1057984867, i32 1052037398, i32 -9, i32 -1460126425, i32 654954526]]], align 16
@constinit.69 = private constant [3 x ptr] [ptr getelementptr (i8, ptr @g_77, i64 24), ptr getelementptr (i8, ptr @g_77, i64 24), ptr @g_77], align 8
@constinit.70 = private constant [3 x ptr] [ptr getelementptr (i8, ptr @g_77, i64 24), ptr getelementptr (i8, ptr @g_77, i64 24), ptr @g_77], align 8
@constinit.71 = private constant [3 x ptr] [ptr getelementptr (i8, ptr @g_77, i64 24), ptr @g_77, ptr getelementptr (i8, ptr @g_77, i64 24)], align 8
@constinit.72 = private constant [3 x ptr] [ptr @g_77, ptr @g_77, ptr getelementptr (i8, ptr @g_77, i64 24)], align 8
@constinit.73 = private constant [3 x ptr] [ptr null, ptr @g_77, ptr @g_77], align 8
@constinit.74 = private constant [3 x ptr] [ptr getelementptr (i8, ptr @g_77, i64 24), ptr getelementptr (i8, ptr @g_77, i64 24), ptr getelementptr (i8, ptr @g_77, i64 24)], align 8
@__const.func_39.l_196 = private unnamed_addr constant [3 x [3 x i32]] [[3 x i32] [i32 2124017629, i32 2124017629, i32 1310775064], [3 x i32] [i32 2124017629, i32 2124017629, i32 1310775064], [3 x i32] [i32 2124017629, i32 2124017629, i32 1310775064]], align 16
@__const.func_39.l_253 = private unnamed_addr constant [10 x [4 x %struct.S0]] [[4 x %struct.S0] [%struct.S0 zeroinitializer, %struct.S0 { i32 -1270714307 }, %struct.S0 { i32 -1533570238 }, %struct.S0 zeroinitializer], [4 x %struct.S0] [%struct.S0 { i32 -1792014052 }, %struct.S0 { i32 -1533570238 }, %struct.S0 zeroinitializer, %struct.S0 { i32 1138108809 }], [4 x %struct.S0] [%struct.S0 { i32 -1792014052 }, %struct.S0 { i32 7 }, %struct.S0 { i32 -1533570238 }, %struct.S0 zeroinitializer], [4 x %struct.S0] [%struct.S0 zeroinitializer, %struct.S0 { i32 1138108809 }, %struct.S0 { i32 1138108809 }, %struct.S0 zeroinitializer], [4 x %struct.S0] [%struct.S0 { i32 -1 }, %struct.S0 { i32 -1154603190 }, %struct.S0 zeroinitializer, %struct.S0 { i32 1808441436 }], [4 x %struct.S0] [%struct.S0 zeroinitializer, %struct.S0 zeroinitializer, %struct.S0 { i32 1 }, %struct.S0 { i32 -1476648898 }], [4 x %struct.S0] [%struct.S0 { i32 1 }, %struct.S0 zeroinitializer, %struct.S0 { i32 -1914786317 }, %struct.S0 { i32 -1476648898 }], [4 x %struct.S0] [%struct.S0 { i32 -1154603190 }, %struct.S0 zeroinitializer, %struct.S0 { i32 343429626 }, %struct.S0 { i32 1808441436 }], [4 x %struct.S0] [%struct.S0 { i32 7 }, %struct.S0 { i32 -1154603190 }, %struct.S0 { i32 7 }, %struct.S0 zeroinitializer], [4 x %struct.S0] [%struct.S0 { i32 -1914786317 }, %struct.S0 { i32 1138108809 }, %struct.S0 { i32 -1792014052 }, %struct.S0 zeroinitializer]], align 16
@__const.func_39.l_327 = private unnamed_addr constant [9 x i32] [i32 4, i32 4, i32 4, i32 4, i32 4, i32 4, i32 4, i32 4, i32 4], align 16
@__const.func_39.l_399 = private unnamed_addr constant %struct.S0 { i32 -179694499 }, align 1
@__const.func_39.l_456 = private unnamed_addr constant [8 x [2 x [1 x i32]]] [[2 x [1 x i32]] [[1 x i32] [i32 2086520686], [1 x i32] [i32 2086520686]], [2 x [1 x i32]] [[1 x i32] [i32 732791089], [1 x i32] [i32 -782516163]], [2 x [1 x i32]] [[1 x i32] [i32 732791089], [1 x i32] [i32 2086520686]], [2 x [1 x i32]] [[1 x i32] [i32 2086520686], [1 x i32] [i32 732791089]], [2 x [1 x i32]] [[1 x i32] [i32 -782516163], [1 x i32] [i32 732791089]], [2 x [1 x i32]] [[1 x i32] [i32 2086520686], [1 x i32] [i32 2086520686]], [2 x [1 x i32]] [[1 x i32] [i32 732791089], [1 x i32] [i32 -782516163]], [2 x [1 x i32]] [[1 x i32] [i32 732791089], [1 x i32] [i32 2086520686]]], align 16
@g_404 = internal global ptr null, align 8
@__const.func_39.l_430 = private unnamed_addr constant [6 x [1 x [5 x i32]]] [[1 x [5 x i32]] [[5 x i32] [i32 1, i32 828358468, i32 703369864, i32 -1, i32 703369864]], [1 x [5 x i32]] [[5 x i32] [i32 610163127, i32 610163127, i32 -1, i32 -1658095205, i32 0]], [1 x [5 x i32]] [[5 x i32] [i32 828358468, i32 1, i32 1, i32 828358468, i32 703369864]], [1 x [5 x i32]] [[5 x i32] [i32 804319906, i32 -1658095205, i32 -736831805, i32 -736831805, i32 -1658095205]], [1 x [5 x i32]] [[5 x i32] [i32 703369864, i32 1, i32 -2061043220, i32 1829049696, i32 1829049696]], [1 x [5 x i32]] [[5 x i32] [i32 -434876119, i32 610163127, i32 -434876119, i32 -736831805, i32 -1]]], align 16
@.str.75 = private unnamed_addr constant [36 x i8] c"...checksum after hashing %s : %lX\0A\00", align 1
@g_77 = internal global { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 -2, %struct.S0 { i32 1 }, i32 -1891898870, i8 0, [3 x i8] zeroinitializer, i32 -1, i64 0, i16 0, i16 0, i32 1670908010 }, align 8
@g_563 = internal global { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 2448101652332902386, %struct.S0 { i32 -1 }, i32 0, i8 -1, [3 x i8] zeroinitializer, i32 247583589, i64 1, i16 1, i16 15455, i32 6 }, align 8
@g_900 = internal global [5 x { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }] [{ i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 1 }, i32 0, i8 -5, [3 x i8] zeroinitializer, i32 1, i64 4, i16 -23763, i16 -2, i32 425334056 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 1 }, i32 0, i8 -5, [3 x i8] zeroinitializer, i32 1, i64 4, i16 -23763, i16 -2, i32 425334056 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 1 }, i32 0, i8 -5, [3 x i8] zeroinitializer, i32 1, i64 4, i16 -23763, i16 -2, i32 425334056 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 1 }, i32 0, i8 -5, [3 x i8] zeroinitializer, i32 1, i64 4, i16 -23763, i16 -2, i32 425334056 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 0, %struct.S0 { i32 1 }, i32 0, i8 -5, [3 x i8] zeroinitializer, i32 1, i64 4, i16 -23763, i16 -2, i32 425334056 }], align 16
@g_904 = internal global [7 x { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }] [{ i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 3976061707291887886, %struct.S0 { i32 641491138 }, i32 -81624699, i8 0, [3 x i8] zeroinitializer, i32 -7, i64 9, i16 18050, i16 -1, i32 1 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 3976061707291887886, %struct.S0 { i32 641491138 }, i32 -81624699, i8 0, [3 x i8] zeroinitializer, i32 -7, i64 9, i16 18050, i16 -1, i32 1 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 3976061707291887886, %struct.S0 { i32 641491138 }, i32 -81624699, i8 0, [3 x i8] zeroinitializer, i32 -7, i64 9, i16 18050, i16 -1, i32 1 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 3976061707291887886, %struct.S0 { i32 641491138 }, i32 -81624699, i8 0, [3 x i8] zeroinitializer, i32 -7, i64 9, i16 18050, i16 -1, i32 1 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 3976061707291887886, %struct.S0 { i32 641491138 }, i32 -81624699, i8 0, [3 x i8] zeroinitializer, i32 -7, i64 9, i16 18050, i16 -1, i32 1 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 3976061707291887886, %struct.S0 { i32 641491138 }, i32 -81624699, i8 0, [3 x i8] zeroinitializer, i32 -7, i64 9, i16 18050, i16 -1, i32 1 }, { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 } { i64 3976061707291887886, %struct.S0 { i32 641491138 }, i32 -81624699, i8 0, [3 x i8] zeroinitializer, i32 -7, i64 9, i16 18050, i16 -1, i32 1 }], align 16
@.str.80 = private unnamed_addr constant [15 x i8] c"checksum = %X\0A\00", align 1

; Function Attrs: nounwind sspstrong uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !9
  store ptr %1, ptr %5, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %6) #5
  call void @llvm.lifetime.start.p0(ptr %7) #5
  call void @llvm.lifetime.start.p0(ptr %8) #5
  call void @llvm.lifetime.start.p0(ptr %9) #5
  store i32 0, ptr %9, align 4, !tbaa !9
  %10 = load i32, ptr %4, align 4, !tbaa !9
  %11 = icmp eq i32 %10, 2
  br i1 %11, label %12, label %19

12:                                               ; preds = %2
  %13 = load ptr, ptr %5, align 8, !tbaa !10
  %14 = getelementptr inbounds ptr, ptr %13, i64 1
  %15 = load ptr, ptr %14, align 8, !tbaa !14
  %16 = call i32 @strcmp(ptr noundef %15, ptr noundef @.str) #6
  %17 = icmp eq i32 %16, 0
  br i1 %17, label %18, label %19

18:                                               ; preds = %12
  store i32 1, ptr %9, align 4, !tbaa !9
  br label %19

19:                                               ; preds = %18, %12, %2
  call void @platform_main_begin()
  call void @crc32_gentab()
  %20 = call zeroext i8 @func_1()
  %21 = load i32, ptr @g_3, align 4, !tbaa !9
  %22 = sext i32 %21 to i64
  %23 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %22, ptr noundef @.str.1, i32 noundef %23)
  %24 = load i32, ptr @g_30, align 4, !tbaa !9
  %25 = sext i32 %24 to i64
  %26 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %25, ptr noundef @.str.2, i32 noundef %26)
  %27 = load i64, ptr @g_44, align 8, !tbaa !16
  %28 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %27, ptr noundef @.str.3, i32 noundef %28)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %29

29:                                               ; preds = %45, %19
  %30 = load i32, ptr %6, align 4, !tbaa !9
  %31 = icmp slt i32 %30, 3
  br i1 %31, label %32, label %48

32:                                               ; preds = %29
  %33 = load i32, ptr %6, align 4, !tbaa !9
  %34 = sext i32 %33 to i64
  %35 = getelementptr inbounds [3 x i16], ptr @g_61, i64 0, i64 %34
  %36 = load i16, ptr %35, align 2, !tbaa !18
  %37 = zext i16 %36 to i64
  %38 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %37, ptr noundef @.str.4, i32 noundef %38)
  %39 = load i32, ptr %9, align 4, !tbaa !9
  %40 = icmp ne i32 %39, 0
  br i1 %40, label %41, label %44

41:                                               ; preds = %32
  %42 = load i32, ptr %6, align 4, !tbaa !9
  %43 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %42)
  br label %44

44:                                               ; preds = %41, %32
  br label %45

45:                                               ; preds = %44
  %46 = load i32, ptr %6, align 4, !tbaa !9
  %47 = add nsw i32 %46, 1
  store i32 %47, ptr %6, align 4, !tbaa !9
  br label %29, !llvm.loop !20

48:                                               ; preds = %29
  %49 = load i32, ptr @g_63, align 4, !tbaa !9
  %50 = sext i32 %49 to i64
  %51 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %50, ptr noundef @.str.6, i32 noundef %51)
  %52 = load i64, ptr @g_77, align 8, !tbaa !22
  %53 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %52, ptr noundef @.str.7, i32 noundef %53)
  %54 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), align 8, !tbaa !25
  %55 = zext i32 %54 to i64
  %56 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %55, ptr noundef @.str.8, i32 noundef %56)
  %57 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 12), align 4, !tbaa !26
  %58 = sext i32 %57 to i64
  %59 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %58, ptr noundef @.str.9, i32 noundef %59)
  %60 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 16), align 8, !tbaa !27
  %61 = sext i8 %60 to i64
  %62 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %61, ptr noundef @.str.10, i32 noundef %62)
  %63 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 20), align 4, !tbaa !28
  %64 = sext i32 %63 to i64
  %65 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %64, ptr noundef @.str.11, i32 noundef %65)
  %66 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), align 8, !tbaa !29
  %67 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %66, ptr noundef @.str.12, i32 noundef %67)
  %68 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), align 8, !tbaa !30
  %69 = sext i16 %68 to i64
  %70 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %69, ptr noundef @.str.13, i32 noundef %70)
  %71 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  %72 = sext i16 %71 to i64
  %73 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %72, ptr noundef @.str.14, i32 noundef %73)
  %74 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 36), align 4, !tbaa !32
  %75 = zext i32 %74 to i64
  %76 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %75, ptr noundef @.str.15, i32 noundef %76)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %77

77:                                               ; preds = %93, %48
  %78 = load i32, ptr %6, align 4, !tbaa !9
  %79 = icmp slt i32 %78, 9
  br i1 %79, label %80, label %96

80:                                               ; preds = %77
  %81 = load i32, ptr %6, align 4, !tbaa !9
  %82 = sext i32 %81 to i64
  %83 = getelementptr inbounds [9 x i32], ptr @g_90, i64 0, i64 %82
  %84 = load i32, ptr %83, align 4, !tbaa !9
  %85 = zext i32 %84 to i64
  %86 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %85, ptr noundef @.str.16, i32 noundef %86)
  %87 = load i32, ptr %9, align 4, !tbaa !9
  %88 = icmp ne i32 %87, 0
  br i1 %88, label %89, label %92

89:                                               ; preds = %80
  %90 = load i32, ptr %6, align 4, !tbaa !9
  %91 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %90)
  br label %92

92:                                               ; preds = %89, %80
  br label %93

93:                                               ; preds = %92
  %94 = load i32, ptr %6, align 4, !tbaa !9
  %95 = add nsw i32 %94, 1
  store i32 %95, ptr %6, align 4, !tbaa !9
  br label %77, !llvm.loop !33

96:                                               ; preds = %77
  %97 = load i32, ptr @g_91, align 4, !tbaa !9
  %98 = zext i32 %97 to i64
  %99 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %98, ptr noundef @.str.17, i32 noundef %99)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %100

100:                                              ; preds = %128, %96
  %101 = load i32, ptr %6, align 4, !tbaa !9
  %102 = icmp slt i32 %101, 6
  br i1 %102, label %103, label %131

103:                                              ; preds = %100
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %104

104:                                              ; preds = %124, %103
  %105 = load i32, ptr %7, align 4, !tbaa !9
  %106 = icmp slt i32 %105, 6
  br i1 %106, label %107, label %127

107:                                              ; preds = %104
  %108 = load i32, ptr %6, align 4, !tbaa !9
  %109 = sext i32 %108 to i64
  %110 = getelementptr inbounds [6 x [6 x i32]], ptr @g_110, i64 0, i64 %109
  %111 = load i32, ptr %7, align 4, !tbaa !9
  %112 = sext i32 %111 to i64
  %113 = getelementptr inbounds [6 x i32], ptr %110, i64 0, i64 %112
  %114 = load i32, ptr %113, align 4, !tbaa !9
  %115 = sext i32 %114 to i64
  %116 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %115, ptr noundef @.str.18, i32 noundef %116)
  %117 = load i32, ptr %9, align 4, !tbaa !9
  %118 = icmp ne i32 %117, 0
  br i1 %118, label %119, label %123

119:                                              ; preds = %107
  %120 = load i32, ptr %6, align 4, !tbaa !9
  %121 = load i32, ptr %7, align 4, !tbaa !9
  %122 = call i32 (ptr, ...) @printf(ptr noundef @.str.19, i32 noundef %120, i32 noundef %121)
  br label %123

123:                                              ; preds = %119, %107
  br label %124

124:                                              ; preds = %123
  %125 = load i32, ptr %7, align 4, !tbaa !9
  %126 = add nsw i32 %125, 1
  store i32 %126, ptr %7, align 4, !tbaa !9
  br label %104, !llvm.loop !34

127:                                              ; preds = %104
  br label %128

128:                                              ; preds = %127
  %129 = load i32, ptr %6, align 4, !tbaa !9
  %130 = add nsw i32 %129, 1
  store i32 %130, ptr %6, align 4, !tbaa !9
  br label %100, !llvm.loop !35

131:                                              ; preds = %100
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %132

132:                                              ; preds = %148, %131
  %133 = load i32, ptr %6, align 4, !tbaa !9
  %134 = icmp slt i32 %133, 6
  br i1 %134, label %135, label %151

135:                                              ; preds = %132
  %136 = load i32, ptr %6, align 4, !tbaa !9
  %137 = sext i32 %136 to i64
  %138 = getelementptr inbounds [6 x i16], ptr @g_111, i64 0, i64 %137
  %139 = load i16, ptr %138, align 2, !tbaa !18
  %140 = sext i16 %139 to i64
  %141 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %140, ptr noundef @.str.20, i32 noundef %141)
  %142 = load i32, ptr %9, align 4, !tbaa !9
  %143 = icmp ne i32 %142, 0
  br i1 %143, label %144, label %147

144:                                              ; preds = %135
  %145 = load i32, ptr %6, align 4, !tbaa !9
  %146 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %145)
  br label %147

147:                                              ; preds = %144, %135
  br label %148

148:                                              ; preds = %147
  %149 = load i32, ptr %6, align 4, !tbaa !9
  %150 = add nsw i32 %149, 1
  store i32 %150, ptr %6, align 4, !tbaa !9
  br label %132, !llvm.loop !36

151:                                              ; preds = %132
  %152 = load i32, ptr @g_112, align 4, !tbaa !9
  %153 = zext i32 %152 to i64
  %154 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %153, ptr noundef @.str.21, i32 noundef %154)
  %155 = load i8, ptr @g_130, align 1, !tbaa !37
  %156 = sext i8 %155 to i64
  %157 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %156, ptr noundef @.str.22, i32 noundef %157)
  %158 = load i32, ptr @g_295, align 1, !tbaa !38
  %159 = zext i32 %158 to i64
  %160 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %159, ptr noundef @.str.23, i32 noundef %160)
  %161 = load i32, ptr @g_379, align 4, !tbaa !9
  %162 = sext i32 %161 to i64
  %163 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %162, ptr noundef @.str.24, i32 noundef %163)
  %164 = load i32, ptr @g_460, align 4, !tbaa !9
  %165 = sext i32 %164 to i64
  %166 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %165, ptr noundef @.str.25, i32 noundef %166)
  %167 = load i8, ptr @g_461, align 1, !tbaa !37
  %168 = sext i8 %167 to i64
  %169 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %168, ptr noundef @.str.26, i32 noundef %169)
  %170 = load i16, ptr @g_541, align 2, !tbaa !18
  %171 = zext i16 %170 to i64
  %172 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %171, ptr noundef @.str.27, i32 noundef %172)
  %173 = load i64, ptr @g_563, align 8, !tbaa !22
  %174 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %173, ptr noundef @.str.28, i32 noundef %174)
  %175 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 8), align 8, !tbaa !25
  %176 = zext i32 %175 to i64
  %177 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %176, ptr noundef @.str.29, i32 noundef %177)
  %178 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 12), align 4, !tbaa !26
  %179 = sext i32 %178 to i64
  %180 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %179, ptr noundef @.str.30, i32 noundef %180)
  %181 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 16), align 8, !tbaa !27
  %182 = sext i8 %181 to i64
  %183 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %182, ptr noundef @.str.31, i32 noundef %183)
  %184 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 20), align 4, !tbaa !28
  %185 = sext i32 %184 to i64
  %186 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %185, ptr noundef @.str.32, i32 noundef %186)
  %187 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 24), align 8, !tbaa !29
  %188 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %187, ptr noundef @.str.33, i32 noundef %188)
  %189 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 32), align 8, !tbaa !30
  %190 = sext i16 %189 to i64
  %191 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %190, ptr noundef @.str.34, i32 noundef %191)
  %192 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 34), align 2, !tbaa !31
  %193 = sext i16 %192 to i64
  %194 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %193, ptr noundef @.str.35, i32 noundef %194)
  %195 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 36), align 4, !tbaa !32
  %196 = zext i32 %195 to i64
  %197 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %196, ptr noundef @.str.36, i32 noundef %197)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %198

198:                                              ; preds = %214, %151
  %199 = load i32, ptr %6, align 4, !tbaa !9
  %200 = icmp slt i32 %199, 8
  br i1 %200, label %201, label %217

201:                                              ; preds = %198
  %202 = load i32, ptr %6, align 4, !tbaa !9
  %203 = sext i32 %202 to i64
  %204 = getelementptr inbounds [8 x i8], ptr @g_742, i64 0, i64 %203
  %205 = load i8, ptr %204, align 1, !tbaa !37
  %206 = zext i8 %205 to i64
  %207 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %206, ptr noundef @.str.37, i32 noundef %207)
  %208 = load i32, ptr %9, align 4, !tbaa !9
  %209 = icmp ne i32 %208, 0
  br i1 %209, label %210, label %213

210:                                              ; preds = %201
  %211 = load i32, ptr %6, align 4, !tbaa !9
  %212 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %211)
  br label %213

213:                                              ; preds = %210, %201
  br label %214

214:                                              ; preds = %213
  %215 = load i32, ptr %6, align 4, !tbaa !9
  %216 = add nsw i32 %215, 1
  store i32 %216, ptr %6, align 4, !tbaa !9
  br label %198, !llvm.loop !39

217:                                              ; preds = %198
  %218 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef 2045559280, ptr noundef @.str.38, i32 noundef %218)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %219

219:                                              ; preds = %235, %217
  %220 = load i32, ptr %6, align 4, !tbaa !9
  %221 = icmp slt i32 %220, 2
  br i1 %221, label %222, label %238

222:                                              ; preds = %219
  %223 = load i32, ptr %6, align 4, !tbaa !9
  %224 = sext i32 %223 to i64
  %225 = getelementptr inbounds [2 x i32], ptr @g_827, i64 0, i64 %224
  %226 = load i32, ptr %225, align 4, !tbaa !9
  %227 = sext i32 %226 to i64
  %228 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %227, ptr noundef @.str.39, i32 noundef %228)
  %229 = load i32, ptr %9, align 4, !tbaa !9
  %230 = icmp ne i32 %229, 0
  br i1 %230, label %231, label %234

231:                                              ; preds = %222
  %232 = load i32, ptr %6, align 4, !tbaa !9
  %233 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %232)
  br label %234

234:                                              ; preds = %231, %222
  br label %235

235:                                              ; preds = %234
  %236 = load i32, ptr %6, align 4, !tbaa !9
  %237 = add nsw i32 %236, 1
  store i32 %237, ptr %6, align 4, !tbaa !9
  br label %219, !llvm.loop !40

238:                                              ; preds = %219
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %239

239:                                              ; preds = %279, %238
  %240 = load i32, ptr %6, align 4, !tbaa !9
  %241 = icmp slt i32 %240, 7
  br i1 %241, label %242, label %282

242:                                              ; preds = %239
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %243

243:                                              ; preds = %275, %242
  %244 = load i32, ptr %7, align 4, !tbaa !9
  %245 = icmp slt i32 %244, 2
  br i1 %245, label %246, label %278

246:                                              ; preds = %243
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %247

247:                                              ; preds = %271, %246
  %248 = load i32, ptr %8, align 4, !tbaa !9
  %249 = icmp slt i32 %248, 3
  br i1 %249, label %250, label %274

250:                                              ; preds = %247
  %251 = load i32, ptr %6, align 4, !tbaa !9
  %252 = sext i32 %251 to i64
  %253 = getelementptr inbounds [7 x [2 x [3 x i8]]], ptr @g_851, i64 0, i64 %252
  %254 = load i32, ptr %7, align 4, !tbaa !9
  %255 = sext i32 %254 to i64
  %256 = getelementptr inbounds [2 x [3 x i8]], ptr %253, i64 0, i64 %255
  %257 = load i32, ptr %8, align 4, !tbaa !9
  %258 = sext i32 %257 to i64
  %259 = getelementptr inbounds [3 x i8], ptr %256, i64 0, i64 %258
  %260 = load i8, ptr %259, align 1, !tbaa !37
  %261 = sext i8 %260 to i64
  %262 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %261, ptr noundef @.str.40, i32 noundef %262)
  %263 = load i32, ptr %9, align 4, !tbaa !9
  %264 = icmp ne i32 %263, 0
  br i1 %264, label %265, label %270

265:                                              ; preds = %250
  %266 = load i32, ptr %6, align 4, !tbaa !9
  %267 = load i32, ptr %7, align 4, !tbaa !9
  %268 = load i32, ptr %8, align 4, !tbaa !9
  %269 = call i32 (ptr, ...) @printf(ptr noundef @.str.41, i32 noundef %266, i32 noundef %267, i32 noundef %268)
  br label %270

270:                                              ; preds = %265, %250
  br label %271

271:                                              ; preds = %270
  %272 = load i32, ptr %8, align 4, !tbaa !9
  %273 = add nsw i32 %272, 1
  store i32 %273, ptr %8, align 4, !tbaa !9
  br label %247, !llvm.loop !41

274:                                              ; preds = %247
  br label %275

275:                                              ; preds = %274
  %276 = load i32, ptr %7, align 4, !tbaa !9
  %277 = add nsw i32 %276, 1
  store i32 %277, ptr %7, align 4, !tbaa !9
  br label %243, !llvm.loop !42

278:                                              ; preds = %243
  br label %279

279:                                              ; preds = %278
  %280 = load i32, ptr %6, align 4, !tbaa !9
  %281 = add nsw i32 %280, 1
  store i32 %281, ptr %6, align 4, !tbaa !9
  br label %239, !llvm.loop !43

282:                                              ; preds = %239
  %283 = load i32, ptr @g_858, align 4, !tbaa !9
  %284 = sext i32 %283 to i64
  %285 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %284, ptr noundef @.str.42, i32 noundef %285)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %286

286:                                              ; preds = %358, %282
  %287 = load i32, ptr %6, align 4, !tbaa !9
  %288 = icmp slt i32 %287, 5
  br i1 %288, label %289, label %361

289:                                              ; preds = %286
  %290 = load i32, ptr %6, align 4, !tbaa !9
  %291 = sext i32 %290 to i64
  %292 = getelementptr inbounds [5 x %struct.S1], ptr @g_900, i64 0, i64 %291
  %293 = getelementptr inbounds nuw %struct.S1, ptr %292, i32 0, i32 0
  %294 = load i64, ptr %293, align 8, !tbaa !22
  %295 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %294, ptr noundef @.str.43, i32 noundef %295)
  %296 = load i32, ptr %6, align 4, !tbaa !9
  %297 = sext i32 %296 to i64
  %298 = getelementptr inbounds [5 x %struct.S1], ptr @g_900, i64 0, i64 %297
  %299 = getelementptr inbounds nuw %struct.S1, ptr %298, i32 0, i32 1
  %300 = getelementptr inbounds nuw %struct.S0, ptr %299, i32 0, i32 0
  %301 = load i32, ptr %300, align 8, !tbaa !25
  %302 = zext i32 %301 to i64
  %303 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %302, ptr noundef @.str.44, i32 noundef %303)
  %304 = load i32, ptr %6, align 4, !tbaa !9
  %305 = sext i32 %304 to i64
  %306 = getelementptr inbounds [5 x %struct.S1], ptr @g_900, i64 0, i64 %305
  %307 = getelementptr inbounds nuw %struct.S1, ptr %306, i32 0, i32 2
  %308 = load i32, ptr %307, align 4, !tbaa !26
  %309 = sext i32 %308 to i64
  %310 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %309, ptr noundef @.str.45, i32 noundef %310)
  %311 = load i32, ptr %6, align 4, !tbaa !9
  %312 = sext i32 %311 to i64
  %313 = getelementptr inbounds [5 x %struct.S1], ptr @g_900, i64 0, i64 %312
  %314 = getelementptr inbounds nuw %struct.S1, ptr %313, i32 0, i32 3
  %315 = load i8, ptr %314, align 8, !tbaa !27
  %316 = sext i8 %315 to i64
  %317 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %316, ptr noundef @.str.46, i32 noundef %317)
  %318 = load i32, ptr %6, align 4, !tbaa !9
  %319 = sext i32 %318 to i64
  %320 = getelementptr inbounds [5 x %struct.S1], ptr @g_900, i64 0, i64 %319
  %321 = getelementptr inbounds nuw %struct.S1, ptr %320, i32 0, i32 4
  %322 = load i32, ptr %321, align 4, !tbaa !28
  %323 = sext i32 %322 to i64
  %324 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %323, ptr noundef @.str.47, i32 noundef %324)
  %325 = load i32, ptr %6, align 4, !tbaa !9
  %326 = sext i32 %325 to i64
  %327 = getelementptr inbounds [5 x %struct.S1], ptr @g_900, i64 0, i64 %326
  %328 = getelementptr inbounds nuw %struct.S1, ptr %327, i32 0, i32 5
  %329 = load i64, ptr %328, align 8, !tbaa !29
  %330 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %329, ptr noundef @.str.48, i32 noundef %330)
  %331 = load i32, ptr %6, align 4, !tbaa !9
  %332 = sext i32 %331 to i64
  %333 = getelementptr inbounds [5 x %struct.S1], ptr @g_900, i64 0, i64 %332
  %334 = getelementptr inbounds nuw %struct.S1, ptr %333, i32 0, i32 6
  %335 = load i16, ptr %334, align 8, !tbaa !30
  %336 = sext i16 %335 to i64
  %337 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %336, ptr noundef @.str.49, i32 noundef %337)
  %338 = load i32, ptr %6, align 4, !tbaa !9
  %339 = sext i32 %338 to i64
  %340 = getelementptr inbounds [5 x %struct.S1], ptr @g_900, i64 0, i64 %339
  %341 = getelementptr inbounds nuw %struct.S1, ptr %340, i32 0, i32 7
  %342 = load i16, ptr %341, align 2, !tbaa !31
  %343 = sext i16 %342 to i64
  %344 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %343, ptr noundef @.str.50, i32 noundef %344)
  %345 = load i32, ptr %6, align 4, !tbaa !9
  %346 = sext i32 %345 to i64
  %347 = getelementptr inbounds [5 x %struct.S1], ptr @g_900, i64 0, i64 %346
  %348 = getelementptr inbounds nuw %struct.S1, ptr %347, i32 0, i32 8
  %349 = load i32, ptr %348, align 4, !tbaa !32
  %350 = zext i32 %349 to i64
  %351 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %350, ptr noundef @.str.51, i32 noundef %351)
  %352 = load i32, ptr %9, align 4, !tbaa !9
  %353 = icmp ne i32 %352, 0
  br i1 %353, label %354, label %357

354:                                              ; preds = %289
  %355 = load i32, ptr %6, align 4, !tbaa !9
  %356 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %355)
  br label %357

357:                                              ; preds = %354, %289
  br label %358

358:                                              ; preds = %357
  %359 = load i32, ptr %6, align 4, !tbaa !9
  %360 = add nsw i32 %359, 1
  store i32 %360, ptr %6, align 4, !tbaa !9
  br label %286, !llvm.loop !44

361:                                              ; preds = %286
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %362

362:                                              ; preds = %434, %361
  %363 = load i32, ptr %6, align 4, !tbaa !9
  %364 = icmp slt i32 %363, 7
  br i1 %364, label %365, label %437

365:                                              ; preds = %362
  %366 = load i32, ptr %6, align 4, !tbaa !9
  %367 = sext i32 %366 to i64
  %368 = getelementptr inbounds [7 x %struct.S1], ptr @g_904, i64 0, i64 %367
  %369 = getelementptr inbounds nuw %struct.S1, ptr %368, i32 0, i32 0
  %370 = load i64, ptr %369, align 8, !tbaa !22
  %371 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %370, ptr noundef @.str.52, i32 noundef %371)
  %372 = load i32, ptr %6, align 4, !tbaa !9
  %373 = sext i32 %372 to i64
  %374 = getelementptr inbounds [7 x %struct.S1], ptr @g_904, i64 0, i64 %373
  %375 = getelementptr inbounds nuw %struct.S1, ptr %374, i32 0, i32 1
  %376 = getelementptr inbounds nuw %struct.S0, ptr %375, i32 0, i32 0
  %377 = load i32, ptr %376, align 8, !tbaa !25
  %378 = zext i32 %377 to i64
  %379 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %378, ptr noundef @.str.53, i32 noundef %379)
  %380 = load i32, ptr %6, align 4, !tbaa !9
  %381 = sext i32 %380 to i64
  %382 = getelementptr inbounds [7 x %struct.S1], ptr @g_904, i64 0, i64 %381
  %383 = getelementptr inbounds nuw %struct.S1, ptr %382, i32 0, i32 2
  %384 = load i32, ptr %383, align 4, !tbaa !26
  %385 = sext i32 %384 to i64
  %386 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %385, ptr noundef @.str.54, i32 noundef %386)
  %387 = load i32, ptr %6, align 4, !tbaa !9
  %388 = sext i32 %387 to i64
  %389 = getelementptr inbounds [7 x %struct.S1], ptr @g_904, i64 0, i64 %388
  %390 = getelementptr inbounds nuw %struct.S1, ptr %389, i32 0, i32 3
  %391 = load i8, ptr %390, align 8, !tbaa !27
  %392 = sext i8 %391 to i64
  %393 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %392, ptr noundef @.str.55, i32 noundef %393)
  %394 = load i32, ptr %6, align 4, !tbaa !9
  %395 = sext i32 %394 to i64
  %396 = getelementptr inbounds [7 x %struct.S1], ptr @g_904, i64 0, i64 %395
  %397 = getelementptr inbounds nuw %struct.S1, ptr %396, i32 0, i32 4
  %398 = load i32, ptr %397, align 4, !tbaa !28
  %399 = sext i32 %398 to i64
  %400 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %399, ptr noundef @.str.56, i32 noundef %400)
  %401 = load i32, ptr %6, align 4, !tbaa !9
  %402 = sext i32 %401 to i64
  %403 = getelementptr inbounds [7 x %struct.S1], ptr @g_904, i64 0, i64 %402
  %404 = getelementptr inbounds nuw %struct.S1, ptr %403, i32 0, i32 5
  %405 = load i64, ptr %404, align 8, !tbaa !29
  %406 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %405, ptr noundef @.str.57, i32 noundef %406)
  %407 = load i32, ptr %6, align 4, !tbaa !9
  %408 = sext i32 %407 to i64
  %409 = getelementptr inbounds [7 x %struct.S1], ptr @g_904, i64 0, i64 %408
  %410 = getelementptr inbounds nuw %struct.S1, ptr %409, i32 0, i32 6
  %411 = load i16, ptr %410, align 8, !tbaa !30
  %412 = sext i16 %411 to i64
  %413 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %412, ptr noundef @.str.58, i32 noundef %413)
  %414 = load i32, ptr %6, align 4, !tbaa !9
  %415 = sext i32 %414 to i64
  %416 = getelementptr inbounds [7 x %struct.S1], ptr @g_904, i64 0, i64 %415
  %417 = getelementptr inbounds nuw %struct.S1, ptr %416, i32 0, i32 7
  %418 = load i16, ptr %417, align 2, !tbaa !31
  %419 = sext i16 %418 to i64
  %420 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %419, ptr noundef @.str.59, i32 noundef %420)
  %421 = load i32, ptr %6, align 4, !tbaa !9
  %422 = sext i32 %421 to i64
  %423 = getelementptr inbounds [7 x %struct.S1], ptr @g_904, i64 0, i64 %422
  %424 = getelementptr inbounds nuw %struct.S1, ptr %423, i32 0, i32 8
  %425 = load i32, ptr %424, align 4, !tbaa !32
  %426 = zext i32 %425 to i64
  %427 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %426, ptr noundef @.str.60, i32 noundef %427)
  %428 = load i32, ptr %9, align 4, !tbaa !9
  %429 = icmp ne i32 %428, 0
  br i1 %429, label %430, label %433

430:                                              ; preds = %365
  %431 = load i32, ptr %6, align 4, !tbaa !9
  %432 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %431)
  br label %433

433:                                              ; preds = %430, %365
  br label %434

434:                                              ; preds = %433
  %435 = load i32, ptr %6, align 4, !tbaa !9
  %436 = add nsw i32 %435, 1
  store i32 %436, ptr %6, align 4, !tbaa !9
  br label %362, !llvm.loop !45

437:                                              ; preds = %362
  %438 = load i32, ptr @g_1125, align 4, !tbaa !9
  %439 = sext i32 %438 to i64
  %440 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %439, ptr noundef @.str.61, i32 noundef %440)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %441

441:                                              ; preds = %456, %437
  %442 = load i32, ptr %6, align 4, !tbaa !9
  %443 = icmp slt i32 %442, 9
  br i1 %443, label %444, label %459

444:                                              ; preds = %441
  %445 = load i32, ptr %6, align 4, !tbaa !9
  %446 = sext i32 %445 to i64
  %447 = getelementptr inbounds [9 x i64], ptr @g_1135, i64 0, i64 %446
  %448 = load i64, ptr %447, align 8, !tbaa !16
  %449 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %448, ptr noundef @.str.62, i32 noundef %449)
  %450 = load i32, ptr %9, align 4, !tbaa !9
  %451 = icmp ne i32 %450, 0
  br i1 %451, label %452, label %455

452:                                              ; preds = %444
  %453 = load i32, ptr %6, align 4, !tbaa !9
  %454 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %453)
  br label %455

455:                                              ; preds = %452, %444
  br label %456

456:                                              ; preds = %455
  %457 = load i32, ptr %6, align 4, !tbaa !9
  %458 = add nsw i32 %457, 1
  store i32 %458, ptr %6, align 4, !tbaa !9
  br label %441, !llvm.loop !46

459:                                              ; preds = %441
  %460 = load i32, ptr @g_1155, align 4, !tbaa !9
  %461 = zext i32 %460 to i64
  %462 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %461, ptr noundef @.str.63, i32 noundef %462)
  %463 = load i32, ptr @g_1170, align 4, !tbaa !9
  %464 = zext i32 %463 to i64
  %465 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %464, ptr noundef @.str.64, i32 noundef %465)
  %466 = load i64, ptr @g_1193, align 8, !tbaa !16
  %467 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %466, ptr noundef @.str.65, i32 noundef %467)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %468

468:                                              ; preds = %496, %459
  %469 = load i32, ptr %6, align 4, !tbaa !9
  %470 = icmp slt i32 %469, 10
  br i1 %470, label %471, label %499

471:                                              ; preds = %468
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %472

472:                                              ; preds = %492, %471
  %473 = load i32, ptr %7, align 4, !tbaa !9
  %474 = icmp slt i32 %473, 3
  br i1 %474, label %475, label %495

475:                                              ; preds = %472
  %476 = load i32, ptr %6, align 4, !tbaa !9
  %477 = sext i32 %476 to i64
  %478 = getelementptr inbounds [10 x [3 x i16]], ptr @g_1244, i64 0, i64 %477
  %479 = load i32, ptr %7, align 4, !tbaa !9
  %480 = sext i32 %479 to i64
  %481 = getelementptr inbounds [3 x i16], ptr %478, i64 0, i64 %480
  %482 = load i16, ptr %481, align 2, !tbaa !18
  %483 = zext i16 %482 to i64
  %484 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %483, ptr noundef @.str.66, i32 noundef %484)
  %485 = load i32, ptr %9, align 4, !tbaa !9
  %486 = icmp ne i32 %485, 0
  br i1 %486, label %487, label %491

487:                                              ; preds = %475
  %488 = load i32, ptr %6, align 4, !tbaa !9
  %489 = load i32, ptr %7, align 4, !tbaa !9
  %490 = call i32 (ptr, ...) @printf(ptr noundef @.str.19, i32 noundef %488, i32 noundef %489)
  br label %491

491:                                              ; preds = %487, %475
  br label %492

492:                                              ; preds = %491
  %493 = load i32, ptr %7, align 4, !tbaa !9
  %494 = add nsw i32 %493, 1
  store i32 %494, ptr %7, align 4, !tbaa !9
  br label %472, !llvm.loop !47

495:                                              ; preds = %472
  br label %496

496:                                              ; preds = %495
  %497 = load i32, ptr %6, align 4, !tbaa !9
  %498 = add nsw i32 %497, 1
  store i32 %498, ptr %6, align 4, !tbaa !9
  br label %468, !llvm.loop !48

499:                                              ; preds = %468
  %500 = load i32, ptr @g_1278, align 4, !tbaa !9
  %501 = zext i32 %500 to i64
  %502 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %501, ptr noundef @.str.67, i32 noundef %502)
  %503 = load i32, ptr @crc32_context, align 4, !tbaa !9
  %504 = zext i32 %503 to i64
  %505 = xor i64 %504, 4294967295
  %506 = trunc i64 %505 to i32
  %507 = load i32, ptr %9, align 4, !tbaa !9
  call void @platform_main_end(i32 noundef %506, i32 noundef %507)
  call void @llvm.lifetime.end.p0(ptr %9) #5
  call void @llvm.lifetime.end.p0(ptr %8) #5
  call void @llvm.lifetime.end.p0(ptr %7) #5
  call void @llvm.lifetime.end.p0(ptr %6) #5
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind willreturn memory(read)
declare i32 @strcmp(ptr noundef, ptr noundef) #2

; Function Attrs: nounwind sspstrong uwtable
define internal void @platform_main_begin() #0 {
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define internal void @crc32_gentab() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %1) #5
  call void @llvm.lifetime.start.p0(ptr %2) #5
  store i32 -306674912, ptr %2, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #5
  call void @llvm.lifetime.start.p0(ptr %4) #5
  store i32 0, ptr %3, align 4, !tbaa !9
  br label %5

5:                                                ; preds = %33, %0
  %6 = load i32, ptr %3, align 4, !tbaa !9
  %7 = icmp slt i32 %6, 256
  br i1 %7, label %8, label %36

8:                                                ; preds = %5
  %9 = load i32, ptr %3, align 4, !tbaa !9
  store i32 %9, ptr %1, align 4, !tbaa !9
  store i32 8, ptr %4, align 4, !tbaa !9
  br label %10

10:                                               ; preds = %25, %8
  %11 = load i32, ptr %4, align 4, !tbaa !9
  %12 = icmp sgt i32 %11, 0
  br i1 %12, label %13, label %28

13:                                               ; preds = %10
  %14 = load i32, ptr %1, align 4, !tbaa !9
  %15 = and i32 %14, 1
  %16 = icmp ne i32 %15, 0
  br i1 %16, label %17, label %21

17:                                               ; preds = %13
  %18 = load i32, ptr %1, align 4, !tbaa !9
  %19 = lshr i32 %18, 1
  %20 = xor i32 %19, -306674912
  store i32 %20, ptr %1, align 4, !tbaa !9
  br label %24

21:                                               ; preds = %13
  %22 = load i32, ptr %1, align 4, !tbaa !9
  %23 = lshr i32 %22, 1
  store i32 %23, ptr %1, align 4, !tbaa !9
  br label %24

24:                                               ; preds = %21, %17
  br label %25

25:                                               ; preds = %24
  %26 = load i32, ptr %4, align 4, !tbaa !9
  %27 = add nsw i32 %26, -1
  store i32 %27, ptr %4, align 4, !tbaa !9
  br label %10, !llvm.loop !49

28:                                               ; preds = %10
  %29 = load i32, ptr %1, align 4, !tbaa !9
  %30 = load i32, ptr %3, align 4, !tbaa !9
  %31 = sext i32 %30 to i64
  %32 = getelementptr inbounds [256 x i32], ptr @crc32_tab, i64 0, i64 %31
  store i32 %29, ptr %32, align 4, !tbaa !9
  br label %33

33:                                               ; preds = %28
  %34 = load i32, ptr %3, align 4, !tbaa !9
  %35 = add nsw i32 %34, 1
  store i32 %35, ptr %3, align 4, !tbaa !9
  br label %5, !llvm.loop !50

36:                                               ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #5
  call void @llvm.lifetime.end.p0(ptr %3) #5
  call void @llvm.lifetime.end.p0(ptr %2) #5
  call void @llvm.lifetime.end.p0(ptr %1) #5
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @func_1() #0 {
  %1 = alloca [6 x i32], align 16
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca %struct.S1, align 8
  %7 = alloca i32, align 4
  %8 = alloca %struct.S1, align 8
  %9 = alloca i32, align 4
  %10 = alloca ptr, align 8
  %11 = alloca i64, align 8
  %12 = alloca i32, align 4
  %13 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #5
  call void @llvm.lifetime.start.p0(ptr %2) #5
  store i32 1719229805, ptr %2, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #5
  store i32 0, ptr %3, align 4, !tbaa !9
  br label %14

14:                                               ; preds = %21, %0
  %15 = load i32, ptr %3, align 4, !tbaa !9
  %16 = icmp slt i32 %15, 6
  br i1 %16, label %17, label %24

17:                                               ; preds = %14
  %18 = load i32, ptr %3, align 4, !tbaa !9
  %19 = sext i32 %18 to i64
  %20 = getelementptr inbounds [6 x i32], ptr %1, i64 0, i64 %19
  store i32 -1767602753, ptr %20, align 4, !tbaa !9
  br label %21

21:                                               ; preds = %17
  %22 = load i32, ptr %3, align 4, !tbaa !9
  %23 = add nsw i32 %22, 1
  store i32 %23, ptr %3, align 4, !tbaa !9
  br label %14, !llvm.loop !51

24:                                               ; preds = %14
  store i32 5, ptr @g_3, align 4, !tbaa !9
  br label %25

25:                                               ; preds = %112, %24
  %26 = load i32, ptr @g_3, align 4, !tbaa !9
  %27 = icmp sge i32 %26, 0
  br i1 %27, label %28, label %115

28:                                               ; preds = %25
  call void @llvm.lifetime.start.p0(ptr %4) #5
  store ptr @g_30, ptr %4, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %5) #5
  store ptr @g_44, ptr %5, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %6) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %6, ptr align 8 @__const.func_1.l_636, i64 40, i1 false)
  call void @llvm.lifetime.start.p0(ptr %7) #5
  %29 = load i32, ptr @g_3, align 4, !tbaa !9
  %30 = sext i32 %29 to i64
  %31 = getelementptr inbounds [6 x i32], ptr %1, i64 0, i64 %30
  %32 = load i32, ptr %31, align 4, !tbaa !9
  %33 = load i32, ptr @g_3, align 4, !tbaa !9
  %34 = sext i32 %33 to i64
  %35 = getelementptr inbounds [6 x i32], ptr %1, i64 0, i64 %34
  %36 = load i32, ptr %35, align 4, !tbaa !9
  %37 = icmp ne i32 %32, %36
  %38 = zext i1 %37 to i32
  %39 = load i32, ptr @g_3, align 4, !tbaa !9
  %40 = sext i32 %39 to i64
  %41 = icmp sgt i64 0, %40
  %42 = zext i1 %41 to i32
  %43 = trunc i32 %42 to i16
  %44 = call zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %43, i32 noundef 8)
  %45 = trunc i16 %44 to i8
  %46 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext 9, i8 noundef signext %45)
  %47 = sext i8 %46 to i32
  %48 = load ptr, ptr %4, align 8, !tbaa !52
  store i32 %47, ptr %48, align 4, !tbaa !9
  %49 = getelementptr inbounds [6 x i32], ptr %1, i64 0, i64 3
  %50 = load i32, ptr %49, align 4, !tbaa !9
  %51 = trunc i32 %50 to i16
  %52 = load i32, ptr @g_3, align 4, !tbaa !9
  %53 = trunc i32 %52 to i8
  %54 = load ptr, ptr %5, align 8, !tbaa !54
  %55 = load i64, ptr %54, align 8, !tbaa !16
  %56 = or i64 %55, -8511390880570984573
  store i64 %56, ptr %54, align 8, !tbaa !16
  %57 = xor i64 %56, 4534126424447733330
  %58 = load ptr, ptr %4, align 8, !tbaa !52
  %59 = load i32, ptr @g_3, align 4, !tbaa !9
  %60 = call ptr @func_39(i64 noundef %57, ptr noundef %58, i32 noundef %59)
  %61 = load i32, ptr getelementptr (i8, ptr @g_77, i64 36), align 4, !tbaa !9
  %62 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 16), align 8, !tbaa !27
  %63 = call signext i16 @func_33(i16 noundef signext %51, i8 noundef signext %53, ptr noundef %60, i32 noundef %61, i8 noundef signext %62)
  %64 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %63, i32 noundef 6)
  %65 = sext i16 %64 to i64
  %66 = icmp ule i64 %65, 254
  %67 = zext i1 %66 to i32
  %68 = icmp eq i32 %47, %67
  %69 = zext i1 %68 to i32
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %8, ptr align 8 %6, i64 40, i1 false), !tbaa.struct !56
  %70 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 34), align 2, !tbaa !31
  %71 = trunc i16 %70 to i8
  %72 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 36), align 4, !tbaa !32
  %73 = call signext i16 @func_21(ptr noundef byval(%struct.S1) align 8 %8, i8 noundef zeroext %71, i32 noundef %72)
  %74 = getelementptr inbounds [6 x i32], ptr %1, i64 0, i64 4
  %75 = load i32, ptr %74, align 16, !tbaa !9
  %76 = load i32, ptr @g_3, align 4, !tbaa !9
  %77 = trunc i32 %76 to i16
  %78 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 20), align 4, !tbaa !28
  %79 = sext i32 %78 to i64
  %80 = call i32 @func_16(i16 noundef signext %73, i32 noundef %75, i16 noundef zeroext %77, i64 noundef %79)
  %81 = getelementptr inbounds nuw %struct.S1, ptr %6, i32 0, i32 4
  %82 = load i32, ptr %81, align 4, !tbaa !28
  %83 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %80, i32 noundef %82)
  %84 = load ptr, ptr %4, align 8, !tbaa !52
  %85 = load i32, ptr %84, align 4, !tbaa !9
  %86 = trunc i32 %85 to i16
  %87 = getelementptr inbounds [6 x i32], ptr %1, i64 0, i64 5
  %88 = load i32, ptr %87, align 4, !tbaa !9
  %89 = trunc i32 %88 to i16
  %90 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %86, i16 noundef zeroext %89)
  %91 = zext i16 %90 to i64
  %92 = and i64 %91, 4678367760448044116
  %93 = load ptr, ptr @g_1134, align 8, !tbaa !57
  %94 = load i16, ptr %93, align 2, !tbaa !18
  %95 = call zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext 0, i16 noundef zeroext %94)
  %96 = zext i16 %95 to i32
  %97 = icmp sle i32 %38, %96
  %98 = zext i1 %97 to i32
  %99 = load ptr, ptr %4, align 8, !tbaa !52
  %100 = load i32, ptr %99, align 4, !tbaa !9
  %101 = getelementptr inbounds [6 x i32], ptr %1, i64 0, i64 4
  %102 = load i32, ptr %101, align 16, !tbaa !9
  %103 = trunc i32 %102 to i8
  %104 = getelementptr inbounds [6 x i32], ptr %1, i64 0, i64 0
  %105 = load i32, ptr %104, align 16, !tbaa !9
  %106 = load i32, ptr @g_3, align 4, !tbaa !9
  %107 = sext i32 %106 to i64
  %108 = load ptr, ptr @g_1070, align 8, !tbaa !14
  %109 = load i8, ptr %108, align 1, !tbaa !37
  %110 = call i32 @func_4(i32 noundef %100, i8 noundef signext %103, i32 noundef %105, i64 noundef %107, i8 noundef signext %109)
  %111 = load ptr, ptr @g_1113, align 8, !tbaa !52
  store i32 %110, ptr %111, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %7) #5
  call void @llvm.lifetime.end.p0(ptr %6) #5
  call void @llvm.lifetime.end.p0(ptr %5) #5
  call void @llvm.lifetime.end.p0(ptr %4) #5
  br label %112

112:                                              ; preds = %28
  %113 = load i32, ptr @g_3, align 4, !tbaa !9
  %114 = sub nsw i32 %113, 1
  store i32 %114, ptr @g_3, align 4, !tbaa !9
  br label %25, !llvm.loop !59

115:                                              ; preds = %25
  store i32 -16, ptr @g_30, align 4, !tbaa !9
  br label %116

116:                                              ; preds = %150, %115
  %117 = load i32, ptr @g_30, align 4, !tbaa !9
  %118 = icmp sge i32 %117, -23
  br i1 %118, label %119, label %153

119:                                              ; preds = %116
  call void @llvm.lifetime.start.p0(ptr %9) #5
  store i32 7, ptr %9, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %10) #5
  store ptr %2, ptr %10, align 8, !tbaa !52
  store i64 0, ptr @g_44, align 8, !tbaa !16
  br label %120

120:                                              ; preds = %136, %119
  %121 = load i64, ptr @g_44, align 8, !tbaa !16
  %122 = icmp sge i64 %121, -18
  br i1 %122, label %123, label %139

123:                                              ; preds = %120
  call void @llvm.lifetime.start.p0(ptr %11) #5
  store i64 5418855319905190539, ptr %11, align 8, !tbaa !16
  %124 = load i32, ptr %9, align 4, !tbaa !9
  store i32 %124, ptr %2, align 4, !tbaa !9
  %125 = sext i32 %124 to i64
  %126 = icmp sge i64 730140194, %125
  %127 = zext i1 %126 to i32
  %128 = sext i32 %127 to i64
  store i64 %128, ptr %11, align 8, !tbaa !16
  %129 = load i32, ptr %2, align 4, !tbaa !9
  %130 = icmp ne i32 %129, 0
  br i1 %130, label %131, label %132

131:                                              ; preds = %123
  store i32 11, ptr %12, align 4
  br label %133

132:                                              ; preds = %123
  store i32 0, ptr %12, align 4
  br label %133

133:                                              ; preds = %132, %131
  call void @llvm.lifetime.end.p0(ptr %11) #5
  %134 = load i32, ptr %12, align 4
  switch i32 %134, label %155 [
    i32 0, label %135
    i32 11, label %139
  ]

135:                                              ; preds = %133
  br label %136

136:                                              ; preds = %135
  %137 = load i64, ptr @g_44, align 8, !tbaa !16
  %138 = add nsw i64 %137, -1
  store i64 %138, ptr @g_44, align 8, !tbaa !16
  br label %120, !llvm.loop !60

139:                                              ; preds = %133, %120
  store i8 0, ptr @g_461, align 1, !tbaa !37
  br label %140

140:                                              ; preds = %146, %139
  %141 = load i8, ptr @g_461, align 1, !tbaa !37
  %142 = sext i8 %141 to i32
  %143 = icmp sle i32 %142, 1
  br i1 %143, label %144, label %149

144:                                              ; preds = %140
  call void @llvm.lifetime.start.p0(ptr %13) #5
  store ptr @g_858, ptr %13, align 8, !tbaa !52
  %145 = load ptr, ptr %13, align 8, !tbaa !52
  store ptr %145, ptr %10, align 8, !tbaa !52
  call void @llvm.lifetime.end.p0(ptr %13) #5
  br label %146

146:                                              ; preds = %144
  %147 = load i8, ptr @g_461, align 1, !tbaa !37
  %148 = add i8 %147, 1
  store i8 %148, ptr @g_461, align 1, !tbaa !37
  br label %140, !llvm.loop !61

149:                                              ; preds = %140
  call void @llvm.lifetime.end.p0(ptr %10) #5
  call void @llvm.lifetime.end.p0(ptr %9) #5
  br label %150

150:                                              ; preds = %149
  %151 = load i32, ptr @g_30, align 4, !tbaa !9
  %152 = add nsw i32 %151, -1
  store i32 %152, ptr @g_30, align 4, !tbaa !9
  br label %116, !llvm.loop !62

153:                                              ; preds = %116
  %154 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 16), align 8, !tbaa !27
  store i32 1, ptr %12, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #5
  call void @llvm.lifetime.end.p0(ptr %2) #5
  call void @llvm.lifetime.end.p0(ptr %1) #5
  ret i8 %154

155:                                              ; preds = %133
  unreachable
}

; Function Attrs: nounwind sspstrong uwtable
define internal void @transparent_crc(i64 noundef %0, ptr noundef %1, i32 noundef %2) #0 {
  %4 = alloca i64, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i64 %0, ptr %4, align 8, !tbaa !16
  store ptr %1, ptr %5, align 8, !tbaa !14
  store i32 %2, ptr %6, align 4, !tbaa !9
  %7 = load i64, ptr %4, align 8, !tbaa !16
  call void @crc32_8bytes(i64 noundef %7)
  %8 = load i32, ptr %6, align 4, !tbaa !9
  %9 = icmp ne i32 %8, 0
  br i1 %9, label %10, label %16

10:                                               ; preds = %3
  %11 = load ptr, ptr %5, align 8, !tbaa !14
  %12 = load i32, ptr @crc32_context, align 4, !tbaa !9
  %13 = zext i32 %12 to i64
  %14 = xor i64 %13, 4294967295
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str.75, ptr noundef %11, i64 noundef %14)
  br label %16

16:                                               ; preds = %10, %3
  ret void
}

declare i32 @printf(ptr noundef, ...) #3

; Function Attrs: nounwind sspstrong uwtable
define internal void @platform_main_end(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %3, align 4, !tbaa !9
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str.80, i32 noundef %5)
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @func_4(i32 noundef %0, i8 noundef signext %1, i32 noundef %2, i64 noundef %3, i8 noundef signext %4) #0 {
  %6 = alloca i32, align 4
  %7 = alloca i8, align 1
  %8 = alloca i32, align 4
  %9 = alloca i64, align 8
  %10 = alloca i8, align 1
  %11 = alloca ptr, align 8
  %12 = alloca i32, align 4
  store i32 %0, ptr %6, align 4, !tbaa !9
  store i8 %1, ptr %7, align 1, !tbaa !37
  store i32 %2, ptr %8, align 4, !tbaa !9
  store i64 %3, ptr %9, align 8, !tbaa !16
  store i8 %4, ptr %10, align 1, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %11) #5
  store ptr @g_77, ptr %11, align 8, !tbaa !63
  call void @llvm.lifetime.start.p0(ptr %12) #5
  store i32 0, ptr %12, align 4, !tbaa !9
  %13 = load ptr, ptr %11, align 8, !tbaa !63
  store ptr %13, ptr @g_903, align 8, !tbaa !63
  store i32 0, ptr @g_460, align 4, !tbaa !9
  br label %14

14:                                               ; preds = %21, %5
  %15 = load i32, ptr @g_460, align 4, !tbaa !9
  %16 = icmp slt i32 %15, 6
  br i1 %16, label %17, label %24

17:                                               ; preds = %14
  %18 = load i32, ptr @g_460, align 4, !tbaa !9
  %19 = sext i32 %18 to i64
  %20 = getelementptr inbounds [6 x ptr], ptr @g_597, i64 0, i64 %19
  store ptr getelementptr inbounds nuw (i8, ptr @g_904, i64 248), ptr %20, align 8, !tbaa !65
  br label %21

21:                                               ; preds = %17
  %22 = load i32, ptr @g_460, align 4, !tbaa !9
  %23 = add nsw i32 %22, 1
  store i32 %23, ptr @g_460, align 4, !tbaa !9
  br label %14, !llvm.loop !67

24:                                               ; preds = %14
  %25 = load i32, ptr %12, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %12) #5
  call void @llvm.lifetime.end.p0(ptr %11) #5
  ret i32 %25
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i16 %1, ptr %4, align 2, !tbaa !18
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = zext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !18
  %8 = zext i16 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i16 %1, ptr %4, align 2, !tbaa !18
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = zext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !18
  %8 = zext i16 %7 to i32
  %9 = mul i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @safe_mod_func_int32_t_s_s(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp eq i32 %5, 0
  br i1 %6, label %13, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %3, align 4, !tbaa !9
  %9 = icmp eq i32 %8, -2147483648
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load i32, ptr %4, align 4, !tbaa !9
  %12 = icmp eq i32 %11, -1
  br i1 %12, label %13, label %15

13:                                               ; preds = %10, %2
  %14 = load i32, ptr %3, align 4, !tbaa !9
  br label %19

15:                                               ; preds = %10, %7
  %16 = load i32, ptr %3, align 4, !tbaa !9
  %17 = load i32, ptr %4, align 4, !tbaa !9
  %18 = srem i32 %16, %17
  br label %19

19:                                               ; preds = %15, %13
  %20 = phi i32 [ %14, %13 ], [ %18, %15 ]
  ret i32 %20
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @func_16(i16 noundef signext %0, i32 noundef %1, i16 noundef zeroext %2, i64 noundef %3) #0 {
  %5 = alloca i16, align 2
  %6 = alloca i32, align 4
  %7 = alloca i16, align 2
  %8 = alloca i64, align 8
  %9 = alloca [5 x ptr], align 16
  %10 = alloca ptr, align 8
  %11 = alloca ptr, align 8
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca %struct.S0, align 1
  %15 = alloca %struct.S1, align 8
  %16 = alloca i8, align 1
  %17 = alloca i32, align 4
  %18 = alloca i32, align 4
  %19 = alloca [3 x [9 x ptr]], align 16
  %20 = alloca [5 x i32], align 16
  %21 = alloca i8, align 1
  %22 = alloca [5 x [3 x ptr]], align 16
  %23 = alloca [10 x [3 x %struct.S0]], align 16
  %24 = alloca ptr, align 8
  %25 = alloca [1 x i32], align 4
  %26 = alloca i64, align 8
  %27 = alloca [10 x i8], align 1
  %28 = alloca ptr, align 8
  %29 = alloca ptr, align 8
  %30 = alloca [3 x %struct.S0], align 1
  %31 = alloca i16, align 2
  %32 = alloca i64, align 8
  %33 = alloca i32, align 4
  %34 = alloca i32, align 4
  store i16 %0, ptr %5, align 2, !tbaa !18
  store i32 %1, ptr %6, align 4, !tbaa !9
  store i16 %2, ptr %7, align 2, !tbaa !18
  store i64 %3, ptr %8, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %9) #5
  call void @llvm.memset.p0.i64(ptr align 16 %9, i8 0, i64 40, i1 false)
  call void @llvm.lifetime.start.p0(ptr %10) #5
  %35 = getelementptr inbounds [5 x ptr], ptr %9, i64 0, i64 3
  store ptr %35, ptr %10, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %11) #5
  store ptr %10, ptr %11, align 8, !tbaa !70
  call void @llvm.lifetime.start.p0(ptr %12) #5
  store i32 1646684710, ptr %12, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %13) #5
  store i32 0, ptr %13, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %14) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %14, ptr align 1 @__const.func_16.l_701, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %15) #5
  call void @llvm.memset.p0.i64(ptr align 8 %15, i8 0, i64 40, i1 false)
  %36 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %15, i32 0, i32 0
  store i64 -8504005318487298106, ptr %36, align 8
  %37 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %15, i32 0, i32 3
  store i8 -1, ptr %37, align 8
  %38 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %15, i32 0, i32 5
  store i32 -1034765056, ptr %38, align 4
  %39 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %15, i32 0, i32 6
  store i64 1, ptr %39, align 8
  %40 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %15, i32 0, i32 7
  store i16 1, ptr %40, align 8
  %41 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %15, i32 0, i32 8
  store i16 1, ptr %41, align 2
  call void @llvm.lifetime.start.p0(ptr %16) #5
  store i8 119, ptr %16, align 1, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %17) #5
  store i32 -9, ptr %17, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %18) #5
  store i32 417236216, ptr %18, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %19) #5
  call void @llvm.lifetime.start.p0(ptr %20) #5
  call void @llvm.lifetime.start.p0(ptr %21) #5
  store i8 0, ptr %21, align 1, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %22) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %22, ptr align 16 @__const.func_16.l_789, i64 120, i1 false)
  call void @llvm.lifetime.start.p0(ptr %23) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %23, ptr align 16 @__const.func_16.l_792, i64 120, i1 false)
  call void @llvm.lifetime.start.p0(ptr %24) #5
  store ptr @g_30, ptr %24, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %25) #5
  call void @llvm.lifetime.start.p0(ptr %26) #5
  store i64 0, ptr %26, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %27) #5
  call void @llvm.lifetime.start.p0(ptr %28) #5
  store ptr @g_337, ptr %28, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %29) #5
  store ptr null, ptr %29, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %30) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %30, ptr align 1 @__const.func_16.l_1126, i64 12, i1 false)
  call void @llvm.lifetime.start.p0(ptr %31) #5
  store i16 -3241, ptr %31, align 2, !tbaa !18
  call void @llvm.lifetime.start.p0(ptr %32) #5
  store i64 3, ptr %32, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %33) #5
  call void @llvm.lifetime.start.p0(ptr %34) #5
  store i32 0, ptr %33, align 4, !tbaa !9
  br label %42

42:                                               ; preds = %60, %4
  %43 = load i32, ptr %33, align 4, !tbaa !9
  %44 = icmp slt i32 %43, 3
  br i1 %44, label %45, label %63

45:                                               ; preds = %42
  store i32 0, ptr %34, align 4, !tbaa !9
  br label %46

46:                                               ; preds = %56, %45
  %47 = load i32, ptr %34, align 4, !tbaa !9
  %48 = icmp slt i32 %47, 9
  br i1 %48, label %49, label %59

49:                                               ; preds = %46
  %50 = load i32, ptr %33, align 4, !tbaa !9
  %51 = sext i32 %50 to i64
  %52 = getelementptr inbounds [3 x [9 x ptr]], ptr %19, i64 0, i64 %51
  %53 = load i32, ptr %34, align 4, !tbaa !9
  %54 = sext i32 %53 to i64
  %55 = getelementptr inbounds [9 x ptr], ptr %52, i64 0, i64 %54
  store ptr null, ptr %55, align 8, !tbaa !54
  br label %56

56:                                               ; preds = %49
  %57 = load i32, ptr %34, align 4, !tbaa !9
  %58 = add nsw i32 %57, 1
  store i32 %58, ptr %34, align 4, !tbaa !9
  br label %46, !llvm.loop !75

59:                                               ; preds = %46
  br label %60

60:                                               ; preds = %59
  %61 = load i32, ptr %33, align 4, !tbaa !9
  %62 = add nsw i32 %61, 1
  store i32 %62, ptr %33, align 4, !tbaa !9
  br label %42, !llvm.loop !76

63:                                               ; preds = %42
  store i32 0, ptr %33, align 4, !tbaa !9
  br label %64

64:                                               ; preds = %71, %63
  %65 = load i32, ptr %33, align 4, !tbaa !9
  %66 = icmp slt i32 %65, 5
  br i1 %66, label %67, label %74

67:                                               ; preds = %64
  %68 = load i32, ptr %33, align 4, !tbaa !9
  %69 = sext i32 %68 to i64
  %70 = getelementptr inbounds [5 x i32], ptr %20, i64 0, i64 %69
  store i32 5, ptr %70, align 4, !tbaa !9
  br label %71

71:                                               ; preds = %67
  %72 = load i32, ptr %33, align 4, !tbaa !9
  %73 = add nsw i32 %72, 1
  store i32 %73, ptr %33, align 4, !tbaa !9
  br label %64, !llvm.loop !77

74:                                               ; preds = %64
  store i32 0, ptr %33, align 4, !tbaa !9
  br label %75

75:                                               ; preds = %82, %74
  %76 = load i32, ptr %33, align 4, !tbaa !9
  %77 = icmp slt i32 %76, 1
  br i1 %77, label %78, label %85

78:                                               ; preds = %75
  %79 = load i32, ptr %33, align 4, !tbaa !9
  %80 = sext i32 %79 to i64
  %81 = getelementptr inbounds [1 x i32], ptr %25, i64 0, i64 %80
  store i32 1, ptr %81, align 4, !tbaa !9
  br label %82

82:                                               ; preds = %78
  %83 = load i32, ptr %33, align 4, !tbaa !9
  %84 = add nsw i32 %83, 1
  store i32 %84, ptr %33, align 4, !tbaa !9
  br label %75, !llvm.loop !78

85:                                               ; preds = %75
  store i32 0, ptr %33, align 4, !tbaa !9
  br label %86

86:                                               ; preds = %93, %85
  %87 = load i32, ptr %33, align 4, !tbaa !9
  %88 = icmp slt i32 %87, 10
  br i1 %88, label %89, label %96

89:                                               ; preds = %86
  %90 = load i32, ptr %33, align 4, !tbaa !9
  %91 = sext i32 %90 to i64
  %92 = getelementptr inbounds [10 x i8], ptr %27, i64 0, i64 %91
  store i8 0, ptr %92, align 1, !tbaa !37
  br label %93

93:                                               ; preds = %89
  %94 = load i32, ptr %33, align 4, !tbaa !9
  %95 = add nsw i32 %94, 1
  store i32 %95, ptr %33, align 4, !tbaa !9
  br label %86, !llvm.loop !79

96:                                               ; preds = %86
  %97 = load ptr, ptr %10, align 8, !tbaa !68
  %98 = load ptr, ptr %11, align 8, !tbaa !70
  store ptr %97, ptr %98, align 8, !tbaa !68
  %99 = load ptr, ptr %24, align 8, !tbaa !52
  %100 = load i32, ptr %99, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %34) #5
  call void @llvm.lifetime.end.p0(ptr %33) #5
  call void @llvm.lifetime.end.p0(ptr %32) #5
  call void @llvm.lifetime.end.p0(ptr %31) #5
  call void @llvm.lifetime.end.p0(ptr %30) #5
  call void @llvm.lifetime.end.p0(ptr %29) #5
  call void @llvm.lifetime.end.p0(ptr %28) #5
  call void @llvm.lifetime.end.p0(ptr %27) #5
  call void @llvm.lifetime.end.p0(ptr %26) #5
  call void @llvm.lifetime.end.p0(ptr %25) #5
  call void @llvm.lifetime.end.p0(ptr %24) #5
  call void @llvm.lifetime.end.p0(ptr %23) #5
  call void @llvm.lifetime.end.p0(ptr %22) #5
  call void @llvm.lifetime.end.p0(ptr %21) #5
  call void @llvm.lifetime.end.p0(ptr %20) #5
  call void @llvm.lifetime.end.p0(ptr %19) #5
  call void @llvm.lifetime.end.p0(ptr %18) #5
  call void @llvm.lifetime.end.p0(ptr %17) #5
  call void @llvm.lifetime.end.p0(ptr %16) #5
  call void @llvm.lifetime.end.p0(ptr %15) #5
  call void @llvm.lifetime.end.p0(ptr %14) #5
  call void @llvm.lifetime.end.p0(ptr %13) #5
  call void @llvm.lifetime.end.p0(ptr %12) #5
  call void @llvm.lifetime.end.p0(ptr %11) #5
  call void @llvm.lifetime.end.p0(ptr %10) #5
  call void @llvm.lifetime.end.p0(ptr %9) #5
  ret i32 %100
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @func_21(ptr noundef byval(%struct.S1) align 8 %0, i8 noundef zeroext %1, i32 noundef %2) #0 {
  %4 = alloca i8, align 1
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca [6 x [8 x [5 x ptr]]], align 16
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i8 %1, ptr %4, align 1, !tbaa !37
  store i32 %2, ptr %5, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %6) #5
  store ptr @g_379, ptr %6, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %7) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %7, ptr align 16 @__const.func_21.l_638, i64 1920, i1 false)
  call void @llvm.lifetime.start.p0(ptr %8) #5
  store i32 0, ptr %8, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %9) #5
  store i32 -624207549, ptr %9, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %10) #5
  call void @llvm.lifetime.start.p0(ptr %11) #5
  call void @llvm.lifetime.start.p0(ptr %12) #5
  %13 = load i32, ptr %9, align 4, !tbaa !9
  %14 = add i32 %13, 1
  store i32 %14, ptr %9, align 4, !tbaa !9
  %15 = load ptr, ptr %6, align 8, !tbaa !52
  %16 = load i32, ptr %15, align 4, !tbaa !9
  %17 = sext i32 %16 to i64
  %18 = and i64 %17, -1
  %19 = trunc i64 %18 to i32
  store i32 %19, ptr %15, align 4, !tbaa !9
  %20 = getelementptr inbounds nuw %struct.S1, ptr %0, i32 0, i32 7
  %21 = load i16, ptr %20, align 2, !tbaa !31
  call void @llvm.lifetime.end.p0(ptr %12) #5
  call void @llvm.lifetime.end.p0(ptr %11) #5
  call void @llvm.lifetime.end.p0(ptr %10) #5
  call void @llvm.lifetime.end.p0(ptr %9) #5
  call void @llvm.lifetime.end.p0(ptr %8) #5
  call void @llvm.lifetime.end.p0(ptr %7) #5
  call void @llvm.lifetime.end.p0(ptr %6) #5
  ret i16 %21
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %3, align 1, !tbaa !37
  %6 = sext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !37
  %8 = sext i8 %7 to i32
  %9 = mul nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %10, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sge i32 %8, 32
  br i1 %9, label %10, label %13

10:                                               ; preds = %7, %2
  %11 = load i16, ptr %3, align 2, !tbaa !18
  %12 = zext i16 %11 to i32
  br label %18

13:                                               ; preds = %7
  %14 = load i16, ptr %3, align 2, !tbaa !18
  %15 = zext i16 %14 to i32
  %16 = load i32, ptr %4, align 4, !tbaa !9
  %17 = ashr i32 %15, %16
  br label %18

18:                                               ; preds = %13, %10
  %19 = phi i32 [ %12, %10 ], [ %17, %13 ]
  %20 = trunc i32 %19 to i16
  ret i16 %20
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = sext i16 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %11, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp uge i32 %9, 32
  br i1 %10, label %11, label %14

11:                                               ; preds = %8, %2
  %12 = load i16, ptr %3, align 2, !tbaa !18
  %13 = sext i16 %12 to i32
  br label %19

14:                                               ; preds = %8
  %15 = load i16, ptr %3, align 2, !tbaa !18
  %16 = sext i16 %15 to i32
  %17 = load i32, ptr %4, align 4, !tbaa !9
  %18 = ashr i32 %16, %17
  br label %19

19:                                               ; preds = %14, %11
  %20 = phi i32 [ %13, %11 ], [ %18, %14 ]
  %21 = trunc i32 %20 to i16
  ret i16 %21
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @func_33(i16 noundef signext %0, i8 noundef signext %1, ptr noundef %2, i32 noundef %3, i8 noundef signext %4) #0 {
  %6 = alloca i16, align 2
  %7 = alloca i16, align 2
  %8 = alloca i8, align 1
  %9 = alloca ptr, align 8
  %10 = alloca i32, align 4
  %11 = alloca i8, align 1
  %12 = alloca ptr, align 8
  %13 = alloca [5 x i32], align 16
  %14 = alloca %struct.S1, align 8
  %15 = alloca [4 x [10 x i32]], align 16
  %16 = alloca [6 x [8 x i32]], align 16
  %17 = alloca i64, align 8
  %18 = alloca [4 x [1 x i64]], align 16
  %19 = alloca [8 x [9 x ptr]], align 16
  %20 = alloca ptr, align 8
  %21 = alloca ptr, align 8
  %22 = alloca i32, align 4
  %23 = alloca i32, align 4
  %24 = alloca [3 x [2 x [9 x i32]]], align 16
  %25 = alloca i16, align 2
  %26 = alloca ptr, align 8
  %27 = alloca ptr, align 8
  %28 = alloca [3 x %struct.S0], align 1
  %29 = alloca ptr, align 8
  %30 = alloca [8 x [10 x [3 x i32]]], align 16
  %31 = alloca i32, align 4
  %32 = alloca i32, align 4
  %33 = alloca i32, align 4
  %34 = alloca ptr, align 8
  %35 = alloca ptr, align 8
  %36 = alloca i32, align 4
  %37 = alloca ptr, align 8
  %38 = alloca i32, align 4
  %39 = alloca i16, align 2
  %40 = alloca [8 x i32], align 16
  %41 = alloca %struct.S0, align 1
  %42 = alloca i32, align 4
  %43 = alloca i32, align 4
  %44 = alloca ptr, align 8
  %45 = alloca [6 x [7 x [6 x ptr]]], align 16
  %46 = alloca i32, align 4
  %47 = alloca i32, align 4
  %48 = alloca i32, align 4
  %49 = alloca [4 x [9 x i8]], align 16
  %50 = alloca i32, align 4
  %51 = alloca i32, align 4
  %52 = alloca i32, align 4
  %53 = alloca ptr, align 8
  %54 = alloca [10 x [8 x ptr]], align 16
  %55 = alloca ptr, align 8
  %56 = alloca ptr, align 8
  %57 = alloca ptr, align 8
  %58 = alloca ptr, align 8
  %59 = alloca ptr, align 8
  %60 = alloca ptr, align 8
  %61 = alloca ptr, align 8
  %62 = alloca ptr, align 8
  %63 = alloca ptr, align 8
  %64 = alloca ptr, align 8
  %65 = alloca ptr, align 8
  %66 = alloca ptr, align 8
  %67 = alloca ptr, align 8
  %68 = alloca i32, align 4
  %69 = alloca i32, align 4
  %70 = alloca [5 x [6 x i32]], align 16
  %71 = alloca ptr, align 8
  %72 = alloca [6 x [2 x [3 x ptr]]], align 16
  %73 = alloca i32, align 4
  %74 = alloca i32, align 4
  %75 = alloca i32, align 4
  %76 = alloca [8 x ptr], align 16
  %77 = alloca [1 x [1 x [5 x ptr]]], align 16
  %78 = alloca i32, align 4
  %79 = alloca i32, align 4
  %80 = alloca i32, align 4
  %81 = alloca ptr, align 8
  %82 = alloca [7 x [7 x ptr]], align 16
  %83 = alloca [9 x [4 x [4 x i32]]], align 16
  %84 = alloca ptr, align 8
  %85 = alloca [6 x ptr], align 16
  %86 = alloca ptr, align 8
  %87 = alloca ptr, align 8
  %88 = alloca ptr, align 8
  %89 = alloca ptr, align 8
  %90 = alloca i32, align 4
  %91 = alloca i32, align 4
  %92 = alloca i32, align 4
  %93 = alloca i32, align 4
  %94 = alloca ptr, align 8
  %95 = alloca ptr, align 8
  %96 = alloca i32, align 4
  %97 = alloca ptr, align 8
  %98 = alloca ptr, align 8
  %99 = alloca ptr, align 8
  %100 = alloca i16, align 2
  %101 = alloca ptr, align 8
  %102 = alloca [9 x ptr], align 16
  %103 = alloca i32, align 4
  %104 = alloca ptr, align 8
  %105 = alloca [9 x i32], align 16
  %106 = alloca i32, align 4
  %107 = alloca ptr, align 8
  %108 = alloca [6 x [2 x ptr]], align 16
  %109 = alloca [7 x [6 x [6 x ptr]]], align 16
  %110 = alloca i32, align 4
  %111 = alloca i32, align 4
  %112 = alloca i32, align 4
  store i16 %0, ptr %7, align 2, !tbaa !18
  store i8 %1, ptr %8, align 1, !tbaa !37
  store ptr %2, ptr %9, align 8, !tbaa !52
  store i32 %3, ptr %10, align 4, !tbaa !9
  store i8 %4, ptr %11, align 1, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %12) #5
  store ptr @g_3, ptr %12, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %13) #5
  call void @llvm.lifetime.start.p0(ptr %14) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %14, ptr align 8 @__const.func_33.l_529, i64 40, i1 false)
  call void @llvm.lifetime.start.p0(ptr %15) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %15, ptr align 16 @__const.func_33.l_554, i64 160, i1 false)
  call void @llvm.lifetime.start.p0(ptr %16) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %16, ptr align 16 @__const.func_33.l_603, i64 192, i1 false)
  call void @llvm.lifetime.start.p0(ptr %17) #5
  store i64 -10, ptr %17, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %18) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %18, ptr align 16 @__const.func_33.l_630, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %19) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 1504), ptr %19, align 8, !tbaa !68
  %113 = getelementptr inbounds ptr, ptr %19, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), ptr %113, align 8, !tbaa !68
  %114 = getelementptr inbounds ptr, ptr %19, i64 2
  store ptr null, ptr %114, align 8, !tbaa !68
  %115 = getelementptr inbounds ptr, ptr %19, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), ptr %115, align 8, !tbaa !68
  %116 = getelementptr inbounds ptr, ptr %19, i64 4
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 736), ptr %116, align 8, !tbaa !68
  %117 = getelementptr inbounds ptr, ptr %19, i64 5
  store ptr %12, ptr %117, align 8, !tbaa !68
  %118 = getelementptr inbounds ptr, ptr %19, i64 6
  store ptr %12, ptr %118, align 8, !tbaa !68
  %119 = getelementptr inbounds ptr, ptr %19, i64 7
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 736), ptr %119, align 8, !tbaa !68
  %120 = getelementptr inbounds ptr, ptr %19, i64 8
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), ptr %120, align 8, !tbaa !68
  %121 = getelementptr inbounds [9 x ptr], ptr %19, i64 1
  store ptr null, ptr %121, align 8, !tbaa !68
  %122 = getelementptr inbounds ptr, ptr %121, i64 1
  store ptr null, ptr %122, align 8, !tbaa !68
  %123 = getelementptr inbounds ptr, ptr %121, i64 2
  store ptr null, ptr %123, align 8, !tbaa !68
  %124 = getelementptr inbounds ptr, ptr %121, i64 3
  store ptr @g_144, ptr %124, align 8, !tbaa !68
  %125 = getelementptr inbounds ptr, ptr %121, i64 4
  store ptr %12, ptr %125, align 8, !tbaa !68
  %126 = getelementptr inbounds ptr, ptr %121, i64 5
  store ptr null, ptr %126, align 8, !tbaa !68
  %127 = getelementptr inbounds ptr, ptr %121, i64 6
  store ptr %12, ptr %127, align 8, !tbaa !68
  %128 = getelementptr inbounds ptr, ptr %121, i64 7
  store ptr %12, ptr %128, align 8, !tbaa !68
  %129 = getelementptr inbounds ptr, ptr %121, i64 8
  store ptr null, ptr %129, align 8, !tbaa !68
  %130 = getelementptr inbounds [9 x ptr], ptr %19, i64 2
  store ptr null, ptr %130, align 8, !tbaa !68
  %131 = getelementptr inbounds ptr, ptr %130, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), ptr %131, align 8, !tbaa !68
  %132 = getelementptr inbounds ptr, ptr %130, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 1504), ptr %132, align 8, !tbaa !68
  %133 = getelementptr inbounds ptr, ptr %130, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), ptr %133, align 8, !tbaa !68
  %134 = getelementptr inbounds ptr, ptr %130, i64 4
  store ptr null, ptr %134, align 8, !tbaa !68
  %135 = getelementptr inbounds ptr, ptr %130, i64 5
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), ptr %135, align 8, !tbaa !68
  %136 = getelementptr inbounds ptr, ptr %130, i64 6
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 736), ptr %136, align 8, !tbaa !68
  %137 = getelementptr inbounds ptr, ptr %130, i64 7
  store ptr %12, ptr %137, align 8, !tbaa !68
  %138 = getelementptr inbounds ptr, ptr %130, i64 8
  store ptr %12, ptr %138, align 8, !tbaa !68
  %139 = getelementptr inbounds [9 x ptr], ptr %19, i64 3
  store ptr @g_144, ptr %139, align 8, !tbaa !68
  %140 = getelementptr inbounds ptr, ptr %139, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 1552), ptr %140, align 8, !tbaa !68
  %141 = getelementptr inbounds ptr, ptr %139, i64 2
  store ptr null, ptr %141, align 8, !tbaa !68
  %142 = getelementptr inbounds ptr, ptr %139, i64 3
  store ptr @g_144, ptr %142, align 8, !tbaa !68
  %143 = getelementptr inbounds ptr, ptr %139, i64 4
  store ptr null, ptr %143, align 8, !tbaa !68
  %144 = getelementptr inbounds ptr, ptr %139, i64 5
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 1552), ptr %144, align 8, !tbaa !68
  %145 = getelementptr inbounds ptr, ptr %139, i64 6
  store ptr @g_144, ptr %145, align 8, !tbaa !68
  %146 = getelementptr inbounds ptr, ptr %139, i64 7
  store ptr %12, ptr %146, align 8, !tbaa !68
  %147 = getelementptr inbounds ptr, ptr %139, i64 8
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), ptr %147, align 8, !tbaa !68
  %148 = getelementptr inbounds [9 x ptr], ptr %19, i64 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %148, ptr align 8 @constinit, i64 72, i1 false), !tbaa.struct !80
  %149 = getelementptr inbounds [9 x ptr], ptr %19, i64 5
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 1552), ptr %149, align 8, !tbaa !68
  %150 = getelementptr inbounds ptr, ptr %149, i64 1
  store ptr @g_144, ptr %150, align 8, !tbaa !68
  %151 = getelementptr inbounds ptr, ptr %149, i64 2
  store ptr %12, ptr %151, align 8, !tbaa !68
  %152 = getelementptr inbounds ptr, ptr %149, i64 3
  store ptr %12, ptr %152, align 8, !tbaa !68
  %153 = getelementptr inbounds ptr, ptr %149, i64 4
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 304), ptr %153, align 8, !tbaa !68
  %154 = getelementptr inbounds ptr, ptr %149, i64 5
  store ptr null, ptr %154, align 8, !tbaa !68
  %155 = getelementptr inbounds ptr, ptr %149, i64 6
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 304), ptr %155, align 8, !tbaa !68
  %156 = getelementptr inbounds ptr, ptr %149, i64 7
  store ptr %12, ptr %156, align 8, !tbaa !68
  %157 = getelementptr inbounds ptr, ptr %149, i64 8
  store ptr %12, ptr %157, align 8, !tbaa !68
  %158 = getelementptr inbounds [9 x ptr], ptr %19, i64 6
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 736), ptr %158, align 8, !tbaa !68
  %159 = getelementptr inbounds ptr, ptr %158, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 736), ptr %159, align 8, !tbaa !68
  %160 = getelementptr inbounds ptr, ptr %158, i64 2
  store ptr null, ptr %160, align 8, !tbaa !68
  %161 = getelementptr inbounds ptr, ptr %158, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 1504), ptr %161, align 8, !tbaa !68
  %162 = getelementptr inbounds ptr, ptr %158, i64 4
  store ptr null, ptr %162, align 8, !tbaa !68
  %163 = getelementptr inbounds ptr, ptr %158, i64 5
  store ptr %12, ptr %163, align 8, !tbaa !68
  %164 = getelementptr inbounds ptr, ptr %158, i64 6
  store ptr null, ptr %164, align 8, !tbaa !68
  %165 = getelementptr inbounds ptr, ptr %158, i64 7
  store ptr %12, ptr %165, align 8, !tbaa !68
  %166 = getelementptr inbounds ptr, ptr %158, i64 8
  store ptr null, ptr %166, align 8, !tbaa !68
  %167 = getelementptr inbounds [9 x ptr], ptr %19, i64 7
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 1552), ptr %167, align 8, !tbaa !68
  %168 = getelementptr inbounds ptr, ptr %167, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 304), ptr %168, align 8, !tbaa !68
  %169 = getelementptr inbounds ptr, ptr %167, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 304), ptr %169, align 8, !tbaa !68
  %170 = getelementptr inbounds ptr, ptr %167, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 1552), ptr %170, align 8, !tbaa !68
  %171 = getelementptr inbounds ptr, ptr %167, i64 4
  store ptr null, ptr %171, align 8, !tbaa !68
  %172 = getelementptr inbounds ptr, ptr %167, i64 5
  store ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), ptr %172, align 8, !tbaa !68
  %173 = getelementptr inbounds ptr, ptr %167, i64 6
  store ptr @g_144, ptr %173, align 8, !tbaa !68
  %174 = getelementptr inbounds ptr, ptr %167, i64 7
  store ptr %12, ptr %174, align 8, !tbaa !68
  %175 = getelementptr inbounds ptr, ptr %167, i64 8
  store ptr @g_144, ptr %175, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %20) #5
  store ptr null, ptr %20, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %21) #5
  store ptr @g_295, ptr %21, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %22) #5
  call void @llvm.lifetime.start.p0(ptr %23) #5
  store i32 0, ptr %22, align 4, !tbaa !9
  br label %176

176:                                              ; preds = %183, %5
  %177 = load i32, ptr %22, align 4, !tbaa !9
  %178 = icmp slt i32 %177, 5
  br i1 %178, label %179, label %186

179:                                              ; preds = %176
  %180 = load i32, ptr %22, align 4, !tbaa !9
  %181 = sext i32 %180 to i64
  %182 = getelementptr inbounds [5 x i32], ptr %13, i64 0, i64 %181
  store i32 -5, ptr %182, align 4, !tbaa !9
  br label %183

183:                                              ; preds = %179
  %184 = load i32, ptr %22, align 4, !tbaa !9
  %185 = add nsw i32 %184, 1
  store i32 %185, ptr %22, align 4, !tbaa !9
  br label %176, !llvm.loop !81

186:                                              ; preds = %176
  store i8 -27, ptr @g_461, align 1, !tbaa !37
  br label %187

187:                                              ; preds = %1550, %186
  %188 = load i8, ptr @g_461, align 1, !tbaa !37
  %189 = sext i8 %188 to i32
  %190 = icmp ne i32 %189, 23
  br i1 %190, label %191, label %1555

191:                                              ; preds = %187
  call void @llvm.lifetime.start.p0(ptr %24) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %24, ptr align 16 @__const.func_33.l_489, i64 216, i1 false)
  call void @llvm.lifetime.start.p0(ptr %25) #5
  store i16 28416, ptr %25, align 2, !tbaa !18
  call void @llvm.lifetime.start.p0(ptr %26) #5
  store ptr @g_493, ptr %26, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %27) #5
  store ptr @g_563, ptr %27, align 8, !tbaa !63
  call void @llvm.lifetime.start.p0(ptr %28) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %28, ptr align 1 @__const.func_33.l_566, i64 12, i1 false)
  call void @llvm.lifetime.start.p0(ptr %29) #5
  store ptr @g_337, ptr %29, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %30) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %30, ptr align 16 @__const.func_33.l_608, i64 960, i1 false)
  call void @llvm.lifetime.start.p0(ptr %31) #5
  call void @llvm.lifetime.start.p0(ptr %32) #5
  call void @llvm.lifetime.start.p0(ptr %33) #5
  store i16 0, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  br label %192

192:                                              ; preds = %289, %191
  %193 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  %194 = sext i16 %193 to i32
  %195 = icmp sle i32 %194, 8
  br i1 %195, label %196, label %294

196:                                              ; preds = %192
  call void @llvm.lifetime.start.p0(ptr %34) #5
  store ptr @g_144, ptr %34, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %35) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_61, i64 4), ptr %35, align 8, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %36) #5
  store i32 261552437, ptr %36, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %37) #5
  store ptr %36, ptr %37, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %38) #5
  %197 = load ptr, ptr %12, align 8, !tbaa !52
  %198 = load ptr, ptr %34, align 8, !tbaa !68
  store ptr %197, ptr %198, align 8, !tbaa !52
  %199 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  %200 = sext i16 %199 to i64
  %201 = getelementptr inbounds [9 x i32], ptr @g_90, i64 0, i64 %200
  %202 = load i32, ptr %201, align 4, !tbaa !9
  %203 = trunc i32 %202 to i8
  %204 = load ptr, ptr %34, align 8, !tbaa !68
  %205 = load ptr, ptr %204, align 8, !tbaa !52
  %206 = load i32, ptr %205, align 4, !tbaa !9
  %207 = icmp ne i32 %206, 0
  br i1 %207, label %210, label %208

208:                                              ; preds = %196
  %209 = load ptr, ptr %35, align 8, !tbaa !57
  store i16 0, ptr %209, align 2, !tbaa !18
  br label %210

210:                                              ; preds = %208, %196
  %211 = phi i1 [ true, %196 ], [ true, %208 ]
  %212 = zext i1 %211 to i32
  %213 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %212, i32 noundef 0)
  %214 = trunc i32 %213 to i8
  %215 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext %203, i8 noundef zeroext %214)
  %216 = zext i8 %215 to i32
  %217 = load i16, ptr %7, align 2, !tbaa !18
  %218 = trunc i16 %217 to i8
  %219 = getelementptr inbounds [3 x [2 x [9 x i32]]], ptr %24, i64 0, i64 2
  %220 = getelementptr inbounds [2 x [9 x i32]], ptr %219, i64 0, i64 1
  %221 = getelementptr inbounds [9 x i32], ptr %220, i64 0, i64 7
  %222 = load i32, ptr %221, align 4, !tbaa !9
  %223 = load ptr, ptr getelementptr inbounds nuw (i8, ptr @g_492, i64 64), align 16, !tbaa !10
  %224 = icmp eq ptr null, %223
  %225 = zext i1 %224 to i32
  %226 = trunc i32 %225 to i16
  %227 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %226, i32 noundef 8)
  %228 = sext i16 %227 to i32
  %229 = call i32 @safe_mod_func_uint32_t_u_u(i32 noundef %222, i32 noundef %228)
  %230 = zext i32 %229 to i64
  %231 = icmp slt i64 %230, 918308115
  %232 = zext i1 %231 to i32
  %233 = sext i32 %232 to i64
  %234 = icmp sgt i64 %233, 1
  %235 = zext i1 %234 to i32
  %236 = trunc i32 %235 to i8
  %237 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %218, i8 noundef zeroext %236)
  %238 = zext i8 %237 to i32
  %239 = icmp ne i32 %238, 0
  br i1 %239, label %240, label %241

240:                                              ; preds = %210
  br label %241

241:                                              ; preds = %240, %210
  %242 = phi i1 [ false, %210 ], [ true, %240 ]
  %243 = zext i1 %242 to i32
  %244 = trunc i32 %243 to i16
  %245 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %244, i16 noundef signext 0)
  %246 = sext i16 %245 to i64
  %247 = icmp eq i64 -388420119, %246
  %248 = zext i1 %247 to i32
  %249 = load ptr, ptr @g_144, align 8, !tbaa !52
  %250 = load i32, ptr %249, align 4, !tbaa !9
  %251 = icmp sge i32 %248, %250
  %252 = zext i1 %251 to i32
  %253 = trunc i32 %252 to i16
  %254 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 16), align 8, !tbaa !27
  %255 = sext i8 %254 to i32
  %256 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %253, i32 noundef %255)
  %257 = trunc i16 %256 to i8
  %258 = load ptr, ptr %12, align 8, !tbaa !52
  %259 = load i32, ptr %258, align 4, !tbaa !9
  %260 = call signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext %257, i32 noundef %259)
  %261 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext %260, i8 noundef zeroext 77)
  %262 = zext i8 %261 to i32
  %263 = load ptr, ptr @g_233, align 8, !tbaa !68
  %264 = load ptr, ptr %263, align 8, !tbaa !52
  %265 = load i32, ptr %264, align 4, !tbaa !9
  %266 = icmp ne i32 %262, %265
  %267 = zext i1 %266 to i32
  %268 = icmp sgt i32 %216, %267
  %269 = zext i1 %268 to i32
  %270 = getelementptr inbounds [3 x [2 x [9 x i32]]], ptr %24, i64 0, i64 2
  %271 = getelementptr inbounds [2 x [9 x i32]], ptr %270, i64 0, i64 1
  %272 = getelementptr inbounds [9 x i32], ptr %271, i64 0, i64 7
  %273 = load i32, ptr %272, align 4, !tbaa !9
  %274 = and i32 %269, %273
  %275 = trunc i32 %274 to i16
  %276 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %275, i32 noundef 8)
  %277 = getelementptr inbounds [3 x [2 x [9 x i32]]], ptr %24, i64 0, i64 2
  %278 = getelementptr inbounds [2 x [9 x i32]], ptr %277, i64 0, i64 1
  %279 = getelementptr inbounds [9 x i32], ptr %278, i64 0, i64 7
  %280 = load i32, ptr %279, align 4, !tbaa !9
  store i32 %280, ptr %36, align 4, !tbaa !9
  %281 = load ptr, ptr @g_144, align 8, !tbaa !52
  %282 = load i32, ptr %281, align 4, !tbaa !9
  %283 = load ptr, ptr %37, align 8, !tbaa !52
  store i32 %282, ptr %283, align 4, !tbaa !9
  %284 = getelementptr inbounds [3 x [2 x [9 x i32]]], ptr %24, i64 0, i64 2
  %285 = getelementptr inbounds [2 x [9 x i32]], ptr %284, i64 0, i64 1
  %286 = getelementptr inbounds [9 x i32], ptr %285, i64 0, i64 7
  %287 = load i32, ptr %286, align 4, !tbaa !9
  %288 = or i32 %287, %282
  store i32 %288, ptr %286, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %38) #5
  call void @llvm.lifetime.end.p0(ptr %37) #5
  call void @llvm.lifetime.end.p0(ptr %36) #5
  call void @llvm.lifetime.end.p0(ptr %35) #5
  call void @llvm.lifetime.end.p0(ptr %34) #5
  br label %289

289:                                              ; preds = %241
  %290 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  %291 = sext i16 %290 to i32
  %292 = add nsw i32 %291, 1
  %293 = trunc i32 %292 to i16
  store i16 %293, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  br label %192, !llvm.loop !82

294:                                              ; preds = %192
  store i32 0, ptr @g_379, align 4, !tbaa !9
  br label %295

295:                                              ; preds = %1543, %294
  %296 = load i32, ptr @g_379, align 4, !tbaa !9
  %297 = icmp slt i32 %296, -25
  br i1 %297, label %298, label %1546

298:                                              ; preds = %295
  call void @llvm.lifetime.start.p0(ptr %39) #5
  store i16 -10, ptr %39, align 2, !tbaa !18
  call void @llvm.lifetime.start.p0(ptr %40) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %40, ptr align 16 @__const.func_33.l_520, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %41) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %41, ptr align 1 @__const.func_33.l_579, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %42) #5
  store i32 -2095683705, ptr %42, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %43) #5
  %299 = load i32, ptr @g_63, align 4, !tbaa !9
  %300 = icmp ne i32 %299, 0
  br i1 %300, label %301, label %571

301:                                              ; preds = %298
  store i16 0, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), align 8, !tbaa !30
  br label %302

302:                                              ; preds = %565, %301
  %303 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), align 8, !tbaa !30
  %304 = sext i16 %303 to i32
  %305 = icmp eq i32 %304, 17
  br i1 %305, label %306, label %570

306:                                              ; preds = %302
  call void @llvm.lifetime.start.p0(ptr %44) #5
  %307 = getelementptr inbounds [3 x [2 x [9 x i32]]], ptr %24, i64 0, i64 2
  %308 = getelementptr inbounds [2 x [9 x i32]], ptr %307, i64 0, i64 1
  %309 = getelementptr inbounds [9 x i32], ptr %308, i64 0, i64 7
  store ptr %309, ptr %44, align 8, !tbaa !52
  store i32 0, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 12), align 4, !tbaa !26
  br label %310

310:                                              ; preds = %561, %306
  %311 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 12), align 4, !tbaa !26
  %312 = icmp sle i32 %311, 5
  br i1 %312, label %313, label %564

313:                                              ; preds = %310
  call void @llvm.lifetime.start.p0(ptr %45) #5
  store ptr %12, ptr %45, align 8, !tbaa !68
  %314 = getelementptr inbounds ptr, ptr %45, i64 1
  store ptr null, ptr %314, align 8, !tbaa !68
  %315 = getelementptr inbounds ptr, ptr %45, i64 2
  store ptr %12, ptr %315, align 8, !tbaa !68
  %316 = getelementptr inbounds ptr, ptr %45, i64 3
  store ptr %12, ptr %316, align 8, !tbaa !68
  %317 = getelementptr inbounds ptr, ptr %45, i64 4
  store ptr %12, ptr %317, align 8, !tbaa !68
  %318 = getelementptr inbounds ptr, ptr %45, i64 5
  store ptr @g_144, ptr %318, align 8, !tbaa !68
  %319 = getelementptr inbounds [6 x ptr], ptr %45, i64 1
  store ptr @g_144, ptr %319, align 8, !tbaa !68
  %320 = getelementptr inbounds ptr, ptr %319, i64 1
  store ptr %12, ptr %320, align 8, !tbaa !68
  %321 = getelementptr inbounds ptr, ptr %319, i64 2
  store ptr @g_144, ptr %321, align 8, !tbaa !68
  %322 = getelementptr inbounds ptr, ptr %319, i64 3
  store ptr %12, ptr %322, align 8, !tbaa !68
  %323 = getelementptr inbounds ptr, ptr %319, i64 4
  store ptr null, ptr %323, align 8, !tbaa !68
  %324 = getelementptr inbounds ptr, ptr %319, i64 5
  store ptr %12, ptr %324, align 8, !tbaa !68
  %325 = getelementptr inbounds [6 x ptr], ptr %45, i64 2
  store ptr %12, ptr %325, align 8, !tbaa !68
  %326 = getelementptr inbounds ptr, ptr %325, i64 1
  store ptr @g_144, ptr %326, align 8, !tbaa !68
  %327 = getelementptr inbounds ptr, ptr %325, i64 2
  store ptr %12, ptr %327, align 8, !tbaa !68
  %328 = getelementptr inbounds ptr, ptr %325, i64 3
  store ptr %12, ptr %328, align 8, !tbaa !68
  %329 = getelementptr inbounds ptr, ptr %325, i64 4
  store ptr @g_144, ptr %329, align 8, !tbaa !68
  %330 = getelementptr inbounds ptr, ptr %325, i64 5
  store ptr %12, ptr %330, align 8, !tbaa !68
  %331 = getelementptr inbounds [6 x ptr], ptr %45, i64 3
  store ptr %12, ptr %331, align 8, !tbaa !68
  %332 = getelementptr inbounds ptr, ptr %331, i64 1
  store ptr %12, ptr %332, align 8, !tbaa !68
  %333 = getelementptr inbounds ptr, ptr %331, i64 2
  store ptr %12, ptr %333, align 8, !tbaa !68
  %334 = getelementptr inbounds ptr, ptr %331, i64 3
  store ptr %12, ptr %334, align 8, !tbaa !68
  %335 = getelementptr inbounds ptr, ptr %331, i64 4
  store ptr %12, ptr %335, align 8, !tbaa !68
  %336 = getelementptr inbounds ptr, ptr %331, i64 5
  store ptr %12, ptr %336, align 8, !tbaa !68
  %337 = getelementptr inbounds [6 x ptr], ptr %45, i64 4
  store ptr @g_144, ptr %337, align 8, !tbaa !68
  %338 = getelementptr inbounds ptr, ptr %337, i64 1
  store ptr @g_144, ptr %338, align 8, !tbaa !68
  %339 = getelementptr inbounds ptr, ptr %337, i64 2
  store ptr %12, ptr %339, align 8, !tbaa !68
  %340 = getelementptr inbounds ptr, ptr %337, i64 3
  store ptr @g_144, ptr %340, align 8, !tbaa !68
  %341 = getelementptr inbounds ptr, ptr %337, i64 4
  store ptr @g_144, ptr %341, align 8, !tbaa !68
  %342 = getelementptr inbounds ptr, ptr %337, i64 5
  store ptr %12, ptr %342, align 8, !tbaa !68
  %343 = getelementptr inbounds [6 x ptr], ptr %45, i64 5
  store ptr null, ptr %343, align 8, !tbaa !68
  %344 = getelementptr inbounds ptr, ptr %343, i64 1
  store ptr null, ptr %344, align 8, !tbaa !68
  %345 = getelementptr inbounds ptr, ptr %343, i64 2
  store ptr @g_144, ptr %345, align 8, !tbaa !68
  %346 = getelementptr inbounds ptr, ptr %343, i64 3
  store ptr @g_144, ptr %346, align 8, !tbaa !68
  %347 = getelementptr inbounds ptr, ptr %343, i64 4
  store ptr %12, ptr %347, align 8, !tbaa !68
  %348 = getelementptr inbounds ptr, ptr %343, i64 5
  store ptr @g_144, ptr %348, align 8, !tbaa !68
  %349 = getelementptr inbounds [6 x ptr], ptr %45, i64 6
  store ptr %12, ptr %349, align 8, !tbaa !68
  %350 = getelementptr inbounds ptr, ptr %349, i64 1
  store ptr %12, ptr %350, align 8, !tbaa !68
  %351 = getelementptr inbounds ptr, ptr %349, i64 2
  store ptr %12, ptr %351, align 8, !tbaa !68
  %352 = getelementptr inbounds ptr, ptr %349, i64 3
  store ptr %12, ptr %352, align 8, !tbaa !68
  %353 = getelementptr inbounds ptr, ptr %349, i64 4
  store ptr null, ptr %353, align 8, !tbaa !68
  %354 = getelementptr inbounds ptr, ptr %349, i64 5
  store ptr @g_144, ptr %354, align 8, !tbaa !68
  %355 = getelementptr inbounds [7 x [6 x ptr]], ptr %45, i64 1
  store ptr %12, ptr %355, align 8, !tbaa !68
  %356 = getelementptr inbounds ptr, ptr %355, i64 1
  store ptr %12, ptr %356, align 8, !tbaa !68
  %357 = getelementptr inbounds ptr, ptr %355, i64 2
  store ptr %12, ptr %357, align 8, !tbaa !68
  %358 = getelementptr inbounds ptr, ptr %355, i64 3
  store ptr %12, ptr %358, align 8, !tbaa !68
  %359 = getelementptr inbounds ptr, ptr %355, i64 4
  store ptr null, ptr %359, align 8, !tbaa !68
  %360 = getelementptr inbounds ptr, ptr %355, i64 5
  store ptr @g_144, ptr %360, align 8, !tbaa !68
  %361 = getelementptr inbounds [6 x ptr], ptr %355, i64 1
  store ptr %12, ptr %361, align 8, !tbaa !68
  %362 = getelementptr inbounds ptr, ptr %361, i64 1
  store ptr %12, ptr %362, align 8, !tbaa !68
  %363 = getelementptr inbounds ptr, ptr %361, i64 2
  store ptr @g_144, ptr %363, align 8, !tbaa !68
  %364 = getelementptr inbounds ptr, ptr %361, i64 3
  store ptr %12, ptr %364, align 8, !tbaa !68
  %365 = getelementptr inbounds ptr, ptr %361, i64 4
  store ptr null, ptr %365, align 8, !tbaa !68
  %366 = getelementptr inbounds ptr, ptr %361, i64 5
  store ptr %12, ptr %366, align 8, !tbaa !68
  %367 = getelementptr inbounds [6 x ptr], ptr %355, i64 2
  store ptr %12, ptr %367, align 8, !tbaa !68
  %368 = getelementptr inbounds ptr, ptr %367, i64 1
  store ptr null, ptr %368, align 8, !tbaa !68
  %369 = getelementptr inbounds ptr, ptr %367, i64 2
  store ptr %12, ptr %369, align 8, !tbaa !68
  %370 = getelementptr inbounds ptr, ptr %367, i64 3
  store ptr %12, ptr %370, align 8, !tbaa !68
  %371 = getelementptr inbounds ptr, ptr %367, i64 4
  store ptr @g_144, ptr %371, align 8, !tbaa !68
  %372 = getelementptr inbounds ptr, ptr %367, i64 5
  store ptr %12, ptr %372, align 8, !tbaa !68
  %373 = getelementptr inbounds [6 x ptr], ptr %355, i64 3
  store ptr null, ptr %373, align 8, !tbaa !68
  %374 = getelementptr inbounds ptr, ptr %373, i64 1
  store ptr %12, ptr %374, align 8, !tbaa !68
  %375 = getelementptr inbounds ptr, ptr %373, i64 2
  store ptr %12, ptr %375, align 8, !tbaa !68
  %376 = getelementptr inbounds ptr, ptr %373, i64 3
  store ptr @g_144, ptr %376, align 8, !tbaa !68
  %377 = getelementptr inbounds ptr, ptr %373, i64 4
  store ptr %12, ptr %377, align 8, !tbaa !68
  %378 = getelementptr inbounds ptr, ptr %373, i64 5
  store ptr %12, ptr %378, align 8, !tbaa !68
  %379 = getelementptr inbounds [6 x ptr], ptr %355, i64 4
  store ptr %12, ptr %379, align 8, !tbaa !68
  %380 = getelementptr inbounds ptr, ptr %379, i64 1
  store ptr @g_144, ptr %380, align 8, !tbaa !68
  %381 = getelementptr inbounds ptr, ptr %379, i64 2
  store ptr %12, ptr %381, align 8, !tbaa !68
  %382 = getelementptr inbounds ptr, ptr %379, i64 3
  store ptr @g_144, ptr %382, align 8, !tbaa !68
  %383 = getelementptr inbounds ptr, ptr %379, i64 4
  store ptr null, ptr %383, align 8, !tbaa !68
  %384 = getelementptr inbounds ptr, ptr %379, i64 5
  store ptr %12, ptr %384, align 8, !tbaa !68
  %385 = getelementptr inbounds [6 x ptr], ptr %355, i64 5
  store ptr null, ptr %385, align 8, !tbaa !68
  %386 = getelementptr inbounds ptr, ptr %385, i64 1
  store ptr %12, ptr %386, align 8, !tbaa !68
  %387 = getelementptr inbounds ptr, ptr %385, i64 2
  store ptr @g_144, ptr %387, align 8, !tbaa !68
  %388 = getelementptr inbounds ptr, ptr %385, i64 3
  store ptr @g_144, ptr %388, align 8, !tbaa !68
  %389 = getelementptr inbounds ptr, ptr %385, i64 4
  store ptr @g_144, ptr %389, align 8, !tbaa !68
  %390 = getelementptr inbounds ptr, ptr %385, i64 5
  store ptr @g_144, ptr %390, align 8, !tbaa !68
  %391 = getelementptr inbounds [6 x ptr], ptr %355, i64 6
  store ptr %12, ptr %391, align 8, !tbaa !68
  %392 = getelementptr inbounds ptr, ptr %391, i64 1
  store ptr %12, ptr %392, align 8, !tbaa !68
  %393 = getelementptr inbounds ptr, ptr %391, i64 2
  store ptr %12, ptr %393, align 8, !tbaa !68
  %394 = getelementptr inbounds ptr, ptr %391, i64 3
  store ptr %12, ptr %394, align 8, !tbaa !68
  %395 = getelementptr inbounds ptr, ptr %391, i64 4
  store ptr null, ptr %395, align 8, !tbaa !68
  %396 = getelementptr inbounds ptr, ptr %391, i64 5
  store ptr @g_144, ptr %396, align 8, !tbaa !68
  %397 = getelementptr inbounds [7 x [6 x ptr]], ptr %45, i64 2
  store ptr %12, ptr %397, align 8, !tbaa !68
  %398 = getelementptr inbounds ptr, ptr %397, i64 1
  store ptr @g_144, ptr %398, align 8, !tbaa !68
  %399 = getelementptr inbounds ptr, ptr %397, i64 2
  store ptr %12, ptr %399, align 8, !tbaa !68
  %400 = getelementptr inbounds ptr, ptr %397, i64 3
  store ptr %12, ptr %400, align 8, !tbaa !68
  %401 = getelementptr inbounds ptr, ptr %397, i64 4
  store ptr %12, ptr %401, align 8, !tbaa !68
  %402 = getelementptr inbounds ptr, ptr %397, i64 5
  store ptr %12, ptr %402, align 8, !tbaa !68
  %403 = getelementptr inbounds [6 x ptr], ptr %397, i64 1
  store ptr @g_144, ptr %403, align 8, !tbaa !68
  %404 = getelementptr inbounds ptr, ptr %403, i64 1
  store ptr %12, ptr %404, align 8, !tbaa !68
  %405 = getelementptr inbounds ptr, ptr %403, i64 2
  store ptr @g_144, ptr %405, align 8, !tbaa !68
  %406 = getelementptr inbounds ptr, ptr %403, i64 3
  store ptr %12, ptr %406, align 8, !tbaa !68
  %407 = getelementptr inbounds ptr, ptr %403, i64 4
  store ptr @g_144, ptr %407, align 8, !tbaa !68
  %408 = getelementptr inbounds ptr, ptr %403, i64 5
  store ptr %12, ptr %408, align 8, !tbaa !68
  %409 = getelementptr inbounds [6 x ptr], ptr %397, i64 2
  store ptr %12, ptr %409, align 8, !tbaa !68
  %410 = getelementptr inbounds ptr, ptr %409, i64 1
  store ptr null, ptr %410, align 8, !tbaa !68
  %411 = getelementptr inbounds ptr, ptr %409, i64 2
  store ptr %12, ptr %411, align 8, !tbaa !68
  %412 = getelementptr inbounds ptr, ptr %409, i64 3
  store ptr %12, ptr %412, align 8, !tbaa !68
  %413 = getelementptr inbounds ptr, ptr %409, i64 4
  store ptr null, ptr %413, align 8, !tbaa !68
  %414 = getelementptr inbounds ptr, ptr %409, i64 5
  store ptr %12, ptr %414, align 8, !tbaa !68
  %415 = getelementptr inbounds [6 x ptr], ptr %397, i64 3
  store ptr null, ptr %415, align 8, !tbaa !68
  %416 = getelementptr inbounds ptr, ptr %415, i64 1
  store ptr %12, ptr %416, align 8, !tbaa !68
  %417 = getelementptr inbounds ptr, ptr %415, i64 2
  store ptr @g_144, ptr %417, align 8, !tbaa !68
  %418 = getelementptr inbounds ptr, ptr %415, i64 3
  store ptr @g_144, ptr %418, align 8, !tbaa !68
  %419 = getelementptr inbounds ptr, ptr %415, i64 4
  store ptr null, ptr %419, align 8, !tbaa !68
  %420 = getelementptr inbounds ptr, ptr %415, i64 5
  store ptr %12, ptr %420, align 8, !tbaa !68
  %421 = getelementptr inbounds [6 x ptr], ptr %397, i64 4
  store ptr %12, ptr %421, align 8, !tbaa !68
  %422 = getelementptr inbounds ptr, ptr %421, i64 1
  store ptr %12, ptr %422, align 8, !tbaa !68
  %423 = getelementptr inbounds ptr, ptr %421, i64 2
  store ptr @g_144, ptr %423, align 8, !tbaa !68
  %424 = getelementptr inbounds ptr, ptr %421, i64 3
  store ptr @g_144, ptr %424, align 8, !tbaa !68
  %425 = getelementptr inbounds ptr, ptr %421, i64 4
  store ptr null, ptr %425, align 8, !tbaa !68
  %426 = getelementptr inbounds ptr, ptr %421, i64 5
  store ptr @g_144, ptr %426, align 8, !tbaa !68
  %427 = getelementptr inbounds [6 x ptr], ptr %397, i64 5
  store ptr %12, ptr %427, align 8, !tbaa !68
  %428 = getelementptr inbounds ptr, ptr %427, i64 1
  store ptr @g_144, ptr %428, align 8, !tbaa !68
  %429 = getelementptr inbounds ptr, ptr %427, i64 2
  store ptr @g_144, ptr %429, align 8, !tbaa !68
  %430 = getelementptr inbounds ptr, ptr %427, i64 3
  store ptr %12, ptr %430, align 8, !tbaa !68
  %431 = getelementptr inbounds ptr, ptr %427, i64 4
  store ptr %12, ptr %431, align 8, !tbaa !68
  %432 = getelementptr inbounds ptr, ptr %427, i64 5
  store ptr %12, ptr %432, align 8, !tbaa !68
  %433 = getelementptr inbounds [6 x ptr], ptr %397, i64 6
  store ptr @g_144, ptr %433, align 8, !tbaa !68
  %434 = getelementptr inbounds ptr, ptr %433, i64 1
  store ptr %12, ptr %434, align 8, !tbaa !68
  %435 = getelementptr inbounds ptr, ptr %433, i64 2
  store ptr %12, ptr %435, align 8, !tbaa !68
  %436 = getelementptr inbounds ptr, ptr %433, i64 3
  store ptr null, ptr %436, align 8, !tbaa !68
  %437 = getelementptr inbounds ptr, ptr %433, i64 4
  store ptr @g_144, ptr %437, align 8, !tbaa !68
  %438 = getelementptr inbounds ptr, ptr %433, i64 5
  store ptr %12, ptr %438, align 8, !tbaa !68
  %439 = getelementptr inbounds [7 x [6 x ptr]], ptr %45, i64 3
  store ptr %12, ptr %439, align 8, !tbaa !68
  %440 = getelementptr inbounds ptr, ptr %439, i64 1
  store ptr @g_144, ptr %440, align 8, !tbaa !68
  %441 = getelementptr inbounds ptr, ptr %439, i64 2
  store ptr null, ptr %441, align 8, !tbaa !68
  %442 = getelementptr inbounds ptr, ptr %439, i64 3
  store ptr @g_144, ptr %442, align 8, !tbaa !68
  %443 = getelementptr inbounds ptr, ptr %439, i64 4
  store ptr @g_144, ptr %443, align 8, !tbaa !68
  %444 = getelementptr inbounds ptr, ptr %439, i64 5
  store ptr %12, ptr %444, align 8, !tbaa !68
  %445 = getelementptr inbounds [6 x ptr], ptr %439, i64 1
  store ptr %12, ptr %445, align 8, !tbaa !68
  %446 = getelementptr inbounds ptr, ptr %445, i64 1
  store ptr %12, ptr %446, align 8, !tbaa !68
  %447 = getelementptr inbounds ptr, ptr %445, i64 2
  store ptr %12, ptr %447, align 8, !tbaa !68
  %448 = getelementptr inbounds ptr, ptr %445, i64 3
  store ptr %12, ptr %448, align 8, !tbaa !68
  %449 = getelementptr inbounds ptr, ptr %445, i64 4
  store ptr %12, ptr %449, align 8, !tbaa !68
  %450 = getelementptr inbounds ptr, ptr %445, i64 5
  store ptr @g_144, ptr %450, align 8, !tbaa !68
  %451 = getelementptr inbounds [6 x ptr], ptr %439, i64 2
  store ptr %12, ptr %451, align 8, !tbaa !68
  %452 = getelementptr inbounds ptr, ptr %451, i64 1
  store ptr %12, ptr %452, align 8, !tbaa !68
  %453 = getelementptr inbounds ptr, ptr %451, i64 2
  store ptr @g_144, ptr %453, align 8, !tbaa !68
  %454 = getelementptr inbounds ptr, ptr %451, i64 3
  store ptr @g_144, ptr %454, align 8, !tbaa !68
  %455 = getelementptr inbounds ptr, ptr %451, i64 4
  store ptr %12, ptr %455, align 8, !tbaa !68
  %456 = getelementptr inbounds ptr, ptr %451, i64 5
  store ptr %12, ptr %456, align 8, !tbaa !68
  %457 = getelementptr inbounds [6 x ptr], ptr %439, i64 3
  store ptr @g_144, ptr %457, align 8, !tbaa !68
  %458 = getelementptr inbounds ptr, ptr %457, i64 1
  store ptr null, ptr %458, align 8, !tbaa !68
  %459 = getelementptr inbounds ptr, ptr %457, i64 2
  store ptr %12, ptr %459, align 8, !tbaa !68
  %460 = getelementptr inbounds ptr, ptr %457, i64 3
  store ptr %12, ptr %460, align 8, !tbaa !68
  %461 = getelementptr inbounds ptr, ptr %457, i64 4
  store ptr null, ptr %461, align 8, !tbaa !68
  %462 = getelementptr inbounds ptr, ptr %457, i64 5
  store ptr %12, ptr %462, align 8, !tbaa !68
  %463 = getelementptr inbounds [6 x ptr], ptr %439, i64 4
  store ptr %12, ptr %463, align 8, !tbaa !68
  %464 = getelementptr inbounds ptr, ptr %463, i64 1
  store ptr @g_144, ptr %464, align 8, !tbaa !68
  %465 = getelementptr inbounds ptr, ptr %463, i64 2
  store ptr @g_144, ptr %465, align 8, !tbaa !68
  %466 = getelementptr inbounds ptr, ptr %463, i64 3
  store ptr %12, ptr %466, align 8, !tbaa !68
  %467 = getelementptr inbounds ptr, ptr %463, i64 4
  store ptr @g_144, ptr %467, align 8, !tbaa !68
  %468 = getelementptr inbounds ptr, ptr %463, i64 5
  store ptr @g_144, ptr %468, align 8, !tbaa !68
  %469 = getelementptr inbounds [6 x ptr], ptr %439, i64 5
  store ptr null, ptr %469, align 8, !tbaa !68
  %470 = getelementptr inbounds ptr, ptr %469, i64 1
  store ptr @g_144, ptr %470, align 8, !tbaa !68
  %471 = getelementptr inbounds ptr, ptr %469, i64 2
  store ptr %12, ptr %471, align 8, !tbaa !68
  %472 = getelementptr inbounds ptr, ptr %469, i64 3
  store ptr %12, ptr %472, align 8, !tbaa !68
  %473 = getelementptr inbounds ptr, ptr %469, i64 4
  store ptr %12, ptr %473, align 8, !tbaa !68
  %474 = getelementptr inbounds ptr, ptr %469, i64 5
  store ptr %12, ptr %474, align 8, !tbaa !68
  %475 = getelementptr inbounds [6 x ptr], ptr %439, i64 6
  store ptr @g_144, ptr %475, align 8, !tbaa !68
  %476 = getelementptr inbounds ptr, ptr %475, i64 1
  store ptr null, ptr %476, align 8, !tbaa !68
  %477 = getelementptr inbounds ptr, ptr %475, i64 2
  store ptr null, ptr %477, align 8, !tbaa !68
  %478 = getelementptr inbounds ptr, ptr %475, i64 3
  store ptr @g_144, ptr %478, align 8, !tbaa !68
  %479 = getelementptr inbounds ptr, ptr %475, i64 4
  store ptr %12, ptr %479, align 8, !tbaa !68
  %480 = getelementptr inbounds ptr, ptr %475, i64 5
  store ptr %12, ptr %480, align 8, !tbaa !68
  %481 = getelementptr inbounds [7 x [6 x ptr]], ptr %45, i64 4
  store ptr %12, ptr %481, align 8, !tbaa !68
  %482 = getelementptr inbounds ptr, ptr %481, i64 1
  store ptr %12, ptr %482, align 8, !tbaa !68
  %483 = getelementptr inbounds ptr, ptr %481, i64 2
  store ptr %12, ptr %483, align 8, !tbaa !68
  %484 = getelementptr inbounds ptr, ptr %481, i64 3
  store ptr %12, ptr %484, align 8, !tbaa !68
  %485 = getelementptr inbounds ptr, ptr %481, i64 4
  store ptr @g_144, ptr %485, align 8, !tbaa !68
  %486 = getelementptr inbounds ptr, ptr %481, i64 5
  store ptr %12, ptr %486, align 8, !tbaa !68
  %487 = getelementptr inbounds [6 x ptr], ptr %481, i64 1
  store ptr %12, ptr %487, align 8, !tbaa !68
  %488 = getelementptr inbounds ptr, ptr %487, i64 1
  store ptr null, ptr %488, align 8, !tbaa !68
  %489 = getelementptr inbounds ptr, ptr %487, i64 2
  store ptr @g_144, ptr %489, align 8, !tbaa !68
  %490 = getelementptr inbounds ptr, ptr %487, i64 3
  store ptr %12, ptr %490, align 8, !tbaa !68
  %491 = getelementptr inbounds ptr, ptr %487, i64 4
  store ptr %12, ptr %491, align 8, !tbaa !68
  %492 = getelementptr inbounds ptr, ptr %487, i64 5
  store ptr @g_144, ptr %492, align 8, !tbaa !68
  %493 = getelementptr inbounds [6 x ptr], ptr %481, i64 2
  store ptr %12, ptr %493, align 8, !tbaa !68
  %494 = getelementptr inbounds ptr, ptr %493, i64 1
  store ptr %12, ptr %494, align 8, !tbaa !68
  %495 = getelementptr inbounds ptr, ptr %493, i64 2
  store ptr @g_144, ptr %495, align 8, !tbaa !68
  %496 = getelementptr inbounds ptr, ptr %493, i64 3
  store ptr null, ptr %496, align 8, !tbaa !68
  %497 = getelementptr inbounds ptr, ptr %493, i64 4
  store ptr %12, ptr %497, align 8, !tbaa !68
  %498 = getelementptr inbounds ptr, ptr %493, i64 5
  store ptr %12, ptr %498, align 8, !tbaa !68
  %499 = getelementptr inbounds [6 x ptr], ptr %481, i64 3
  store ptr %12, ptr %499, align 8, !tbaa !68
  %500 = getelementptr inbounds ptr, ptr %499, i64 1
  store ptr null, ptr %500, align 8, !tbaa !68
  %501 = getelementptr inbounds ptr, ptr %499, i64 2
  store ptr @g_144, ptr %501, align 8, !tbaa !68
  %502 = getelementptr inbounds ptr, ptr %499, i64 3
  store ptr %12, ptr %502, align 8, !tbaa !68
  %503 = getelementptr inbounds ptr, ptr %499, i64 4
  store ptr @g_144, ptr %503, align 8, !tbaa !68
  %504 = getelementptr inbounds ptr, ptr %499, i64 5
  store ptr %12, ptr %504, align 8, !tbaa !68
  %505 = getelementptr inbounds [6 x ptr], ptr %481, i64 4
  store ptr %12, ptr %505, align 8, !tbaa !68
  %506 = getelementptr inbounds ptr, ptr %505, i64 1
  store ptr %12, ptr %506, align 8, !tbaa !68
  %507 = getelementptr inbounds ptr, ptr %505, i64 2
  store ptr null, ptr %507, align 8, !tbaa !68
  %508 = getelementptr inbounds ptr, ptr %505, i64 3
  store ptr @g_144, ptr %508, align 8, !tbaa !68
  %509 = getelementptr inbounds ptr, ptr %505, i64 4
  store ptr %12, ptr %509, align 8, !tbaa !68
  %510 = getelementptr inbounds ptr, ptr %505, i64 5
  store ptr @g_144, ptr %510, align 8, !tbaa !68
  %511 = getelementptr inbounds [6 x ptr], ptr %481, i64 5
  store ptr %12, ptr %511, align 8, !tbaa !68
  %512 = getelementptr inbounds ptr, ptr %511, i64 1
  store ptr null, ptr %512, align 8, !tbaa !68
  %513 = getelementptr inbounds ptr, ptr %511, i64 2
  store ptr @g_144, ptr %513, align 8, !tbaa !68
  %514 = getelementptr inbounds ptr, ptr %511, i64 3
  store ptr %12, ptr %514, align 8, !tbaa !68
  %515 = getelementptr inbounds ptr, ptr %511, i64 4
  store ptr %12, ptr %515, align 8, !tbaa !68
  %516 = getelementptr inbounds ptr, ptr %511, i64 5
  store ptr %12, ptr %516, align 8, !tbaa !68
  %517 = getelementptr inbounds [6 x ptr], ptr %481, i64 6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %517, ptr align 8 @constinit.68, i64 48, i1 false), !tbaa.struct !83
  %518 = getelementptr inbounds [7 x [6 x ptr]], ptr %45, i64 5
  store ptr %12, ptr %518, align 8, !tbaa !68
  %519 = getelementptr inbounds ptr, ptr %518, i64 1
  store ptr @g_144, ptr %519, align 8, !tbaa !68
  %520 = getelementptr inbounds ptr, ptr %518, i64 2
  store ptr %12, ptr %520, align 8, !tbaa !68
  %521 = getelementptr inbounds ptr, ptr %518, i64 3
  store ptr @g_144, ptr %521, align 8, !tbaa !68
  %522 = getelementptr inbounds ptr, ptr %518, i64 4
  store ptr null, ptr %522, align 8, !tbaa !68
  %523 = getelementptr inbounds ptr, ptr %518, i64 5
  store ptr %12, ptr %523, align 8, !tbaa !68
  %524 = getelementptr inbounds [6 x ptr], ptr %518, i64 1
  store ptr %12, ptr %524, align 8, !tbaa !68
  %525 = getelementptr inbounds ptr, ptr %524, i64 1
  store ptr null, ptr %525, align 8, !tbaa !68
  %526 = getelementptr inbounds ptr, ptr %524, i64 2
  store ptr %12, ptr %526, align 8, !tbaa !68
  %527 = getelementptr inbounds ptr, ptr %524, i64 3
  store ptr @g_144, ptr %527, align 8, !tbaa !68
  %528 = getelementptr inbounds ptr, ptr %524, i64 4
  store ptr %12, ptr %528, align 8, !tbaa !68
  %529 = getelementptr inbounds ptr, ptr %524, i64 5
  store ptr @g_144, ptr %529, align 8, !tbaa !68
  %530 = getelementptr inbounds [6 x ptr], ptr %518, i64 2
  store ptr %12, ptr %530, align 8, !tbaa !68
  %531 = getelementptr inbounds ptr, ptr %530, i64 1
  store ptr %12, ptr %531, align 8, !tbaa !68
  %532 = getelementptr inbounds ptr, ptr %530, i64 2
  store ptr null, ptr %532, align 8, !tbaa !68
  %533 = getelementptr inbounds ptr, ptr %530, i64 3
  store ptr @g_144, ptr %533, align 8, !tbaa !68
  %534 = getelementptr inbounds ptr, ptr %530, i64 4
  store ptr %12, ptr %534, align 8, !tbaa !68
  %535 = getelementptr inbounds ptr, ptr %530, i64 5
  store ptr %12, ptr %535, align 8, !tbaa !68
  %536 = getelementptr inbounds [6 x ptr], ptr %518, i64 3
  store ptr @g_144, ptr %536, align 8, !tbaa !68
  %537 = getelementptr inbounds ptr, ptr %536, i64 1
  store ptr %12, ptr %537, align 8, !tbaa !68
  %538 = getelementptr inbounds ptr, ptr %536, i64 2
  store ptr null, ptr %538, align 8, !tbaa !68
  %539 = getelementptr inbounds ptr, ptr %536, i64 3
  store ptr %12, ptr %539, align 8, !tbaa !68
  %540 = getelementptr inbounds ptr, ptr %536, i64 4
  store ptr @g_144, ptr %540, align 8, !tbaa !68
  %541 = getelementptr inbounds ptr, ptr %536, i64 5
  store ptr %12, ptr %541, align 8, !tbaa !68
  %542 = getelementptr inbounds [6 x ptr], ptr %518, i64 4
  store ptr %12, ptr %542, align 8, !tbaa !68
  %543 = getelementptr inbounds ptr, ptr %542, i64 1
  store ptr @g_144, ptr %543, align 8, !tbaa !68
  %544 = getelementptr inbounds ptr, ptr %542, i64 2
  store ptr @g_144, ptr %544, align 8, !tbaa !68
  %545 = getelementptr inbounds ptr, ptr %542, i64 3
  store ptr @g_144, ptr %545, align 8, !tbaa !68
  %546 = getelementptr inbounds ptr, ptr %542, i64 4
  store ptr @g_144, ptr %546, align 8, !tbaa !68
  %547 = getelementptr inbounds ptr, ptr %542, i64 5
  store ptr @g_144, ptr %547, align 8, !tbaa !68
  %548 = getelementptr inbounds [6 x ptr], ptr %518, i64 5
  store ptr %12, ptr %548, align 8, !tbaa !68
  %549 = getelementptr inbounds ptr, ptr %548, i64 1
  store ptr %12, ptr %549, align 8, !tbaa !68
  %550 = getelementptr inbounds ptr, ptr %548, i64 2
  store ptr @g_144, ptr %550, align 8, !tbaa !68
  %551 = getelementptr inbounds ptr, ptr %548, i64 3
  store ptr %12, ptr %551, align 8, !tbaa !68
  %552 = getelementptr inbounds ptr, ptr %548, i64 4
  store ptr %12, ptr %552, align 8, !tbaa !68
  %553 = getelementptr inbounds ptr, ptr %548, i64 5
  store ptr %12, ptr %553, align 8, !tbaa !68
  %554 = getelementptr inbounds [6 x ptr], ptr %518, i64 6
  store ptr %12, ptr %554, align 8, !tbaa !68
  %555 = getelementptr inbounds ptr, ptr %554, i64 1
  store ptr @g_144, ptr %555, align 8, !tbaa !68
  %556 = getelementptr inbounds ptr, ptr %554, i64 2
  store ptr null, ptr %556, align 8, !tbaa !68
  %557 = getelementptr inbounds ptr, ptr %554, i64 3
  store ptr null, ptr %557, align 8, !tbaa !68
  %558 = getelementptr inbounds ptr, ptr %554, i64 4
  store ptr null, ptr %558, align 8, !tbaa !68
  %559 = getelementptr inbounds ptr, ptr %554, i64 5
  store ptr @g_144, ptr %559, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %46) #5
  call void @llvm.lifetime.start.p0(ptr %47) #5
  call void @llvm.lifetime.start.p0(ptr %48) #5
  %560 = load ptr, ptr %9, align 8, !tbaa !52
  store ptr %560, ptr %44, align 8, !tbaa !52
  call void @llvm.lifetime.end.p0(ptr %48) #5
  call void @llvm.lifetime.end.p0(ptr %47) #5
  call void @llvm.lifetime.end.p0(ptr %46) #5
  call void @llvm.lifetime.end.p0(ptr %45) #5
  br label %561

561:                                              ; preds = %313
  %562 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 12), align 4, !tbaa !26
  %563 = add nsw i32 %562, 1
  store i32 %563, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 12), align 4, !tbaa !26
  br label %310, !llvm.loop !84

564:                                              ; preds = %310
  call void @llvm.lifetime.end.p0(ptr %44) #5
  br label %565

565:                                              ; preds = %564
  %566 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), align 8, !tbaa !30
  %567 = sext i16 %566 to i32
  %568 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %567, i32 noundef 9)
  %569 = trunc i32 %568 to i16
  store i16 %569, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), align 8, !tbaa !30
  br label %302, !llvm.loop !85

570:                                              ; preds = %302
  br label %1539

571:                                              ; preds = %298
  call void @llvm.lifetime.start.p0(ptr %49) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %49, ptr align 16 @__const.func_33.l_507, i64 36, i1 false)
  call void @llvm.lifetime.start.p0(ptr %50) #5
  store i32 4, ptr %50, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %51) #5
  store i32 1, ptr %51, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %52) #5
  store i32 906937566, ptr %52, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %53) #5
  store ptr @g_337, ptr %53, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %54) #5
  store ptr null, ptr %54, align 8, !tbaa !63
  %572 = getelementptr inbounds ptr, ptr %54, i64 1
  store ptr @g_563, ptr %572, align 8, !tbaa !63
  %573 = getelementptr inbounds ptr, ptr %54, i64 2
  store ptr %14, ptr %573, align 8, !tbaa !63
  %574 = getelementptr inbounds ptr, ptr %54, i64 3
  store ptr @g_77, ptr %574, align 8, !tbaa !63
  %575 = getelementptr inbounds ptr, ptr %54, i64 4
  store ptr %14, ptr %575, align 8, !tbaa !63
  %576 = getelementptr inbounds ptr, ptr %54, i64 5
  store ptr @g_563, ptr %576, align 8, !tbaa !63
  %577 = getelementptr inbounds ptr, ptr %54, i64 6
  store ptr null, ptr %577, align 8, !tbaa !63
  %578 = getelementptr inbounds ptr, ptr %54, i64 7
  store ptr @g_563, ptr %578, align 8, !tbaa !63
  %579 = getelementptr inbounds [8 x ptr], ptr %54, i64 1
  store ptr %14, ptr %579, align 8, !tbaa !63
  %580 = getelementptr inbounds ptr, ptr %579, i64 1
  store ptr @g_563, ptr %580, align 8, !tbaa !63
  %581 = getelementptr inbounds ptr, ptr %579, i64 2
  store ptr null, ptr %581, align 8, !tbaa !63
  %582 = getelementptr inbounds ptr, ptr %579, i64 3
  store ptr %14, ptr %582, align 8, !tbaa !63
  %583 = getelementptr inbounds ptr, ptr %579, i64 4
  store ptr %14, ptr %583, align 8, !tbaa !63
  %584 = getelementptr inbounds ptr, ptr %579, i64 5
  store ptr %14, ptr %584, align 8, !tbaa !63
  %585 = getelementptr inbounds ptr, ptr %579, i64 6
  store ptr %14, ptr %585, align 8, !tbaa !63
  %586 = getelementptr inbounds ptr, ptr %579, i64 7
  store ptr null, ptr %586, align 8, !tbaa !63
  %587 = getelementptr inbounds [8 x ptr], ptr %54, i64 2
  store ptr @g_77, ptr %587, align 8, !tbaa !63
  %588 = getelementptr inbounds ptr, ptr %587, i64 1
  store ptr @g_77, ptr %588, align 8, !tbaa !63
  %589 = getelementptr inbounds ptr, ptr %587, i64 2
  store ptr @g_77, ptr %589, align 8, !tbaa !63
  %590 = getelementptr inbounds ptr, ptr %587, i64 3
  store ptr null, ptr %590, align 8, !tbaa !63
  %591 = getelementptr inbounds ptr, ptr %587, i64 4
  store ptr %14, ptr %591, align 8, !tbaa !63
  %592 = getelementptr inbounds ptr, ptr %587, i64 5
  store ptr null, ptr %592, align 8, !tbaa !63
  %593 = getelementptr inbounds ptr, ptr %587, i64 6
  store ptr %14, ptr %593, align 8, !tbaa !63
  %594 = getelementptr inbounds ptr, ptr %587, i64 7
  store ptr null, ptr %594, align 8, !tbaa !63
  %595 = getelementptr inbounds [8 x ptr], ptr %54, i64 3
  store ptr %14, ptr %595, align 8, !tbaa !63
  %596 = getelementptr inbounds ptr, ptr %595, i64 1
  store ptr null, ptr %596, align 8, !tbaa !63
  %597 = getelementptr inbounds ptr, ptr %595, i64 2
  store ptr null, ptr %597, align 8, !tbaa !63
  %598 = getelementptr inbounds ptr, ptr %595, i64 3
  store ptr null, ptr %598, align 8, !tbaa !63
  %599 = getelementptr inbounds ptr, ptr %595, i64 4
  store ptr %14, ptr %599, align 8, !tbaa !63
  %600 = getelementptr inbounds ptr, ptr %595, i64 5
  store ptr @g_563, ptr %600, align 8, !tbaa !63
  %601 = getelementptr inbounds ptr, ptr %595, i64 6
  store ptr @g_77, ptr %601, align 8, !tbaa !63
  %602 = getelementptr inbounds ptr, ptr %595, i64 7
  store ptr null, ptr %602, align 8, !tbaa !63
  %603 = getelementptr inbounds [8 x ptr], ptr %54, i64 4
  store ptr null, ptr %603, align 8, !tbaa !63
  %604 = getelementptr inbounds ptr, ptr %603, i64 1
  store ptr %14, ptr %604, align 8, !tbaa !63
  %605 = getelementptr inbounds ptr, ptr %603, i64 2
  store ptr %14, ptr %605, align 8, !tbaa !63
  %606 = getelementptr inbounds ptr, ptr %603, i64 3
  store ptr null, ptr %606, align 8, !tbaa !63
  %607 = getelementptr inbounds ptr, ptr %603, i64 4
  store ptr null, ptr %607, align 8, !tbaa !63
  %608 = getelementptr inbounds ptr, ptr %603, i64 5
  store ptr %14, ptr %608, align 8, !tbaa !63
  %609 = getelementptr inbounds ptr, ptr %603, i64 6
  store ptr %14, ptr %609, align 8, !tbaa !63
  %610 = getelementptr inbounds ptr, ptr %603, i64 7
  store ptr null, ptr %610, align 8, !tbaa !63
  %611 = getelementptr inbounds [8 x ptr], ptr %54, i64 5
  store ptr @g_77, ptr %611, align 8, !tbaa !63
  %612 = getelementptr inbounds ptr, ptr %611, i64 1
  store ptr @g_563, ptr %612, align 8, !tbaa !63
  %613 = getelementptr inbounds ptr, ptr %611, i64 2
  store ptr %14, ptr %613, align 8, !tbaa !63
  %614 = getelementptr inbounds ptr, ptr %611, i64 3
  store ptr %14, ptr %614, align 8, !tbaa !63
  %615 = getelementptr inbounds ptr, ptr %611, i64 4
  store ptr @g_77, ptr %615, align 8, !tbaa !63
  %616 = getelementptr inbounds ptr, ptr %611, i64 5
  store ptr %14, ptr %616, align 8, !tbaa !63
  %617 = getelementptr inbounds ptr, ptr %611, i64 6
  store ptr @g_77, ptr %617, align 8, !tbaa !63
  %618 = getelementptr inbounds ptr, ptr %611, i64 7
  store ptr %14, ptr %618, align 8, !tbaa !63
  %619 = getelementptr inbounds [8 x ptr], ptr %54, i64 6
  store ptr null, ptr %619, align 8, !tbaa !63
  %620 = getelementptr inbounds ptr, ptr %619, i64 1
  store ptr @g_563, ptr %620, align 8, !tbaa !63
  %621 = getelementptr inbounds ptr, ptr %619, i64 2
  store ptr null, ptr %621, align 8, !tbaa !63
  %622 = getelementptr inbounds ptr, ptr %619, i64 3
  store ptr null, ptr %622, align 8, !tbaa !63
  %623 = getelementptr inbounds ptr, ptr %619, i64 4
  store ptr %14, ptr %623, align 8, !tbaa !63
  %624 = getelementptr inbounds ptr, ptr %619, i64 5
  store ptr %14, ptr %624, align 8, !tbaa !63
  %625 = getelementptr inbounds ptr, ptr %619, i64 6
  store ptr %14, ptr %625, align 8, !tbaa !63
  %626 = getelementptr inbounds ptr, ptr %619, i64 7
  store ptr %14, ptr %626, align 8, !tbaa !63
  %627 = getelementptr inbounds [8 x ptr], ptr %54, i64 7
  store ptr %14, ptr %627, align 8, !tbaa !63
  %628 = getelementptr inbounds ptr, ptr %627, i64 1
  store ptr @g_563, ptr %628, align 8, !tbaa !63
  %629 = getelementptr inbounds ptr, ptr %627, i64 2
  store ptr @g_77, ptr %629, align 8, !tbaa !63
  %630 = getelementptr inbounds ptr, ptr %627, i64 3
  store ptr @g_77, ptr %630, align 8, !tbaa !63
  %631 = getelementptr inbounds ptr, ptr %627, i64 4
  store ptr @g_563, ptr %631, align 8, !tbaa !63
  %632 = getelementptr inbounds ptr, ptr %627, i64 5
  store ptr %14, ptr %632, align 8, !tbaa !63
  %633 = getelementptr inbounds ptr, ptr %627, i64 6
  store ptr %14, ptr %633, align 8, !tbaa !63
  %634 = getelementptr inbounds ptr, ptr %627, i64 7
  store ptr @g_77, ptr %634, align 8, !tbaa !63
  %635 = getelementptr inbounds [8 x ptr], ptr %54, i64 8
  store ptr %14, ptr %635, align 8, !tbaa !63
  %636 = getelementptr inbounds ptr, ptr %635, i64 1
  store ptr %14, ptr %636, align 8, !tbaa !63
  %637 = getelementptr inbounds ptr, ptr %635, i64 2
  store ptr null, ptr %637, align 8, !tbaa !63
  %638 = getelementptr inbounds ptr, ptr %635, i64 3
  store ptr @g_563, ptr %638, align 8, !tbaa !63
  %639 = getelementptr inbounds ptr, ptr %635, i64 4
  store ptr %14, ptr %639, align 8, !tbaa !63
  %640 = getelementptr inbounds ptr, ptr %635, i64 5
  store ptr @g_563, ptr %640, align 8, !tbaa !63
  %641 = getelementptr inbounds ptr, ptr %635, i64 6
  store ptr null, ptr %641, align 8, !tbaa !63
  %642 = getelementptr inbounds ptr, ptr %635, i64 7
  store ptr %14, ptr %642, align 8, !tbaa !63
  %643 = getelementptr inbounds [8 x ptr], ptr %54, i64 9
  store ptr null, ptr %643, align 8, !tbaa !63
  %644 = getelementptr inbounds ptr, ptr %643, i64 1
  store ptr null, ptr %644, align 8, !tbaa !63
  %645 = getelementptr inbounds ptr, ptr %643, i64 2
  store ptr %14, ptr %645, align 8, !tbaa !63
  %646 = getelementptr inbounds ptr, ptr %643, i64 3
  store ptr @g_563, ptr %646, align 8, !tbaa !63
  %647 = getelementptr inbounds ptr, ptr %643, i64 4
  store ptr @g_77, ptr %647, align 8, !tbaa !63
  %648 = getelementptr inbounds ptr, ptr %643, i64 5
  store ptr null, ptr %648, align 8, !tbaa !63
  %649 = getelementptr inbounds ptr, ptr %643, i64 6
  store ptr null, ptr %649, align 8, !tbaa !63
  %650 = getelementptr inbounds ptr, ptr %643, i64 7
  store ptr @g_77, ptr %650, align 8, !tbaa !63
  call void @llvm.lifetime.start.p0(ptr %55) #5
  store ptr null, ptr %55, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %56) #5
  %651 = getelementptr inbounds [8 x [10 x [3 x i32]]], ptr %30, i64 0, i64 4
  %652 = getelementptr inbounds [10 x [3 x i32]], ptr %651, i64 0, i64 3
  %653 = getelementptr inbounds [3 x i32], ptr %652, i64 0, i64 1
  store ptr %653, ptr %56, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %57) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 104), ptr %57, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %58) #5
  %654 = getelementptr inbounds [6 x [8 x i32]], ptr %16, i64 0, i64 1
  %655 = getelementptr inbounds [8 x i32], ptr %654, i64 0, i64 0
  store ptr %655, ptr %58, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %59) #5
  store ptr null, ptr %59, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %60) #5
  store ptr null, ptr %60, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %61) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 84), ptr %61, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %62) #5
  store ptr null, ptr %62, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %63) #5
  store ptr %51, ptr %63, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %64) #5
  store ptr %50, ptr %64, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %65) #5
  store ptr null, ptr %65, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %66) #5
  store ptr %51, ptr %66, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %67) #5
  %656 = getelementptr inbounds [5 x i32], ptr %13, i64 0, i64 3
  store ptr %656, ptr %67, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %68) #5
  call void @llvm.lifetime.start.p0(ptr %69) #5
  store i16 4, ptr %7, align 2, !tbaa !18
  br label %657

657:                                              ; preds = %866, %571
  %658 = load i16, ptr %7, align 2, !tbaa !18
  %659 = sext i16 %658 to i32
  %660 = icmp sge i32 %659, 0
  br i1 %660, label %661, label %871

661:                                              ; preds = %657
  call void @llvm.lifetime.start.p0(ptr %70) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %70, ptr align 16 @__const.func_33.l_516, i64 120, i1 false)
  call void @llvm.lifetime.start.p0(ptr %71) #5
  store ptr %14, ptr %71, align 8, !tbaa !63
  call void @llvm.lifetime.start.p0(ptr %72) #5
  store ptr null, ptr %72, align 8, !tbaa !86
  %662 = getelementptr inbounds ptr, ptr %72, i64 1
  store ptr null, ptr %662, align 8, !tbaa !86
  %663 = getelementptr inbounds ptr, ptr %72, i64 2
  store ptr %71, ptr %663, align 8, !tbaa !86
  %664 = getelementptr inbounds [3 x ptr], ptr %72, i64 1
  store ptr null, ptr %664, align 8, !tbaa !86
  %665 = getelementptr inbounds ptr, ptr %664, i64 1
  store ptr null, ptr %665, align 8, !tbaa !86
  %666 = getelementptr inbounds ptr, ptr %664, i64 2
  store ptr %71, ptr %666, align 8, !tbaa !86
  %667 = getelementptr inbounds [2 x [3 x ptr]], ptr %72, i64 1
  store ptr null, ptr %667, align 8, !tbaa !86
  %668 = getelementptr inbounds ptr, ptr %667, i64 1
  store ptr null, ptr %668, align 8, !tbaa !86
  %669 = getelementptr inbounds ptr, ptr %667, i64 2
  store ptr %71, ptr %669, align 8, !tbaa !86
  %670 = getelementptr inbounds [3 x ptr], ptr %667, i64 1
  store ptr null, ptr %670, align 8, !tbaa !86
  %671 = getelementptr inbounds ptr, ptr %670, i64 1
  store ptr null, ptr %671, align 8, !tbaa !86
  %672 = getelementptr inbounds ptr, ptr %670, i64 2
  store ptr %71, ptr %672, align 8, !tbaa !86
  %673 = getelementptr inbounds [2 x [3 x ptr]], ptr %72, i64 2
  store ptr null, ptr %673, align 8, !tbaa !86
  %674 = getelementptr inbounds ptr, ptr %673, i64 1
  store ptr null, ptr %674, align 8, !tbaa !86
  %675 = getelementptr inbounds ptr, ptr %673, i64 2
  store ptr %71, ptr %675, align 8, !tbaa !86
  %676 = getelementptr inbounds [3 x ptr], ptr %673, i64 1
  store ptr null, ptr %676, align 8, !tbaa !86
  %677 = getelementptr inbounds ptr, ptr %676, i64 1
  store ptr null, ptr %677, align 8, !tbaa !86
  %678 = getelementptr inbounds ptr, ptr %676, i64 2
  store ptr %71, ptr %678, align 8, !tbaa !86
  %679 = getelementptr inbounds [2 x [3 x ptr]], ptr %72, i64 3
  store ptr null, ptr %679, align 8, !tbaa !86
  %680 = getelementptr inbounds ptr, ptr %679, i64 1
  store ptr null, ptr %680, align 8, !tbaa !86
  %681 = getelementptr inbounds ptr, ptr %679, i64 2
  store ptr %71, ptr %681, align 8, !tbaa !86
  %682 = getelementptr inbounds [3 x ptr], ptr %679, i64 1
  store ptr null, ptr %682, align 8, !tbaa !86
  %683 = getelementptr inbounds ptr, ptr %682, i64 1
  store ptr null, ptr %683, align 8, !tbaa !86
  %684 = getelementptr inbounds ptr, ptr %682, i64 2
  store ptr %71, ptr %684, align 8, !tbaa !86
  %685 = getelementptr inbounds [2 x [3 x ptr]], ptr %72, i64 4
  store ptr null, ptr %685, align 8, !tbaa !86
  %686 = getelementptr inbounds ptr, ptr %685, i64 1
  store ptr null, ptr %686, align 8, !tbaa !86
  %687 = getelementptr inbounds ptr, ptr %685, i64 2
  store ptr %71, ptr %687, align 8, !tbaa !86
  %688 = getelementptr inbounds [3 x ptr], ptr %685, i64 1
  store ptr null, ptr %688, align 8, !tbaa !86
  %689 = getelementptr inbounds ptr, ptr %688, i64 1
  store ptr null, ptr %689, align 8, !tbaa !86
  %690 = getelementptr inbounds ptr, ptr %688, i64 2
  store ptr %71, ptr %690, align 8, !tbaa !86
  %691 = getelementptr inbounds [2 x [3 x ptr]], ptr %72, i64 5
  store ptr null, ptr %691, align 8, !tbaa !86
  %692 = getelementptr inbounds ptr, ptr %691, i64 1
  store ptr null, ptr %692, align 8, !tbaa !86
  %693 = getelementptr inbounds ptr, ptr %691, i64 2
  store ptr %71, ptr %693, align 8, !tbaa !86
  %694 = getelementptr inbounds [3 x ptr], ptr %691, i64 1
  store ptr null, ptr %694, align 8, !tbaa !86
  %695 = getelementptr inbounds ptr, ptr %694, i64 1
  store ptr null, ptr %695, align 8, !tbaa !86
  %696 = getelementptr inbounds ptr, ptr %694, i64 2
  store ptr %71, ptr %696, align 8, !tbaa !86
  call void @llvm.lifetime.start.p0(ptr %73) #5
  call void @llvm.lifetime.start.p0(ptr %74) #5
  call void @llvm.lifetime.start.p0(ptr %75) #5
  %697 = load i16, ptr %7, align 2, !tbaa !18
  %698 = sext i16 %697 to i64
  %699 = getelementptr inbounds [6 x i16], ptr @g_111, i64 0, i64 %698
  %700 = load i16, ptr %699, align 2, !tbaa !18
  %701 = sext i16 %700 to i32
  %702 = load i16, ptr %25, align 2, !tbaa !18
  %703 = sext i16 %702 to i32
  %704 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 2), align 2, !tbaa !18
  %705 = load ptr, ptr @g_150, align 8, !tbaa !65
  %706 = load ptr, ptr %12, align 8, !tbaa !52
  %707 = load i32, ptr %706, align 4, !tbaa !9
  %708 = and i32 %703, %707
  %709 = sext i32 %708 to i64
  %710 = icmp sle i64 2250980947, %709
  %711 = zext i1 %710 to i32
  %712 = and i32 %701, %711
  %713 = getelementptr inbounds [4 x [9 x i8]], ptr %49, i64 0, i64 2
  %714 = getelementptr inbounds [9 x i8], ptr %713, i64 0, i64 2
  %715 = load i8, ptr %714, align 2, !tbaa !37
  %716 = zext i8 %715 to i32
  %717 = getelementptr inbounds [4 x [9 x i8]], ptr %49, i64 0, i64 2
  %718 = getelementptr inbounds [9 x i8], ptr %717, i64 0, i64 2
  %719 = load i8, ptr %718, align 2, !tbaa !37
  %720 = zext i8 %719 to i32
  %721 = call i32 @safe_add_func_int32_t_s_s(i32 noundef 1, i32 noundef %720)
  %722 = trunc i32 %721 to i16
  %723 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %722, i32 noundef 12)
  %724 = sext i16 %723 to i32
  %725 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %716, i32 noundef %724)
  %726 = trunc i32 %725 to i8
  %727 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %726, i8 noundef signext -8)
  %728 = sext i8 %727 to i32
  %729 = icmp sge i32 %712, %728
  br i1 %729, label %730, label %734

730:                                              ; preds = %661
  call void @llvm.lifetime.start.p0(ptr %76) #5
  call void @llvm.memset.p0.i64(ptr align 16 %76, i8 0, i64 64, i1 false)
  call void @llvm.lifetime.start.p0(ptr %77) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %77, ptr align 16 @__const.func_33.l_524, i64 40, i1 false)
  call void @llvm.lifetime.start.p0(ptr %78) #5
  call void @llvm.lifetime.start.p0(ptr %79) #5
  call void @llvm.lifetime.start.p0(ptr %80) #5
  %731 = load i32, ptr %52, align 4, !tbaa !9
  %732 = add i32 %731, -1
  store i32 %732, ptr %52, align 4, !tbaa !9
  %733 = load ptr, ptr %9, align 8, !tbaa !52
  store ptr %733, ptr %9, align 8, !tbaa !52
  call void @llvm.lifetime.end.p0(ptr %80) #5
  call void @llvm.lifetime.end.p0(ptr %79) #5
  call void @llvm.lifetime.end.p0(ptr %78) #5
  call void @llvm.lifetime.end.p0(ptr %77) #5
  call void @llvm.lifetime.end.p0(ptr %76) #5
  br label %862

734:                                              ; preds = %661
  call void @llvm.lifetime.start.p0(ptr %81) #5
  store ptr null, ptr %81, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %82) #5
  call void @llvm.lifetime.start.p0(ptr %83) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %83, ptr align 16 @__const.func_33.l_552, i64 576, i1 false)
  call void @llvm.lifetime.start.p0(ptr %84) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 72), ptr %84, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %85) #5
  call void @llvm.lifetime.start.p0(ptr %86) #5
  %735 = getelementptr inbounds [5 x i32], ptr %13, i64 0, i64 2
  store ptr %735, ptr %86, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %87) #5
  store ptr @g_77, ptr %87, align 8, !tbaa !63
  call void @llvm.lifetime.start.p0(ptr %88) #5
  store ptr %87, ptr %88, align 8, !tbaa !86
  call void @llvm.lifetime.start.p0(ptr %89) #5
  store ptr %12, ptr %89, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %90) #5
  call void @llvm.lifetime.start.p0(ptr %91) #5
  call void @llvm.lifetime.start.p0(ptr %92) #5
  store i32 0, ptr %90, align 4, !tbaa !9
  br label %736

736:                                              ; preds = %754, %734
  %737 = load i32, ptr %90, align 4, !tbaa !9
  %738 = icmp slt i32 %737, 7
  br i1 %738, label %739, label %757

739:                                              ; preds = %736
  store i32 0, ptr %91, align 4, !tbaa !9
  br label %740

740:                                              ; preds = %750, %739
  %741 = load i32, ptr %91, align 4, !tbaa !9
  %742 = icmp slt i32 %741, 7
  br i1 %742, label %743, label %753

743:                                              ; preds = %740
  %744 = load i32, ptr %90, align 4, !tbaa !9
  %745 = sext i32 %744 to i64
  %746 = getelementptr inbounds [7 x [7 x ptr]], ptr %82, i64 0, i64 %745
  %747 = load i32, ptr %91, align 4, !tbaa !9
  %748 = sext i32 %747 to i64
  %749 = getelementptr inbounds [7 x ptr], ptr %746, i64 0, i64 %748
  store ptr @g_44, ptr %749, align 8, !tbaa !54
  br label %750

750:                                              ; preds = %743
  %751 = load i32, ptr %91, align 4, !tbaa !9
  %752 = add nsw i32 %751, 1
  store i32 %752, ptr %91, align 4, !tbaa !9
  br label %740, !llvm.loop !88

753:                                              ; preds = %740
  br label %754

754:                                              ; preds = %753
  %755 = load i32, ptr %90, align 4, !tbaa !9
  %756 = add nsw i32 %755, 1
  store i32 %756, ptr %90, align 4, !tbaa !9
  br label %736, !llvm.loop !89

757:                                              ; preds = %736
  store i32 0, ptr %90, align 4, !tbaa !9
  br label %758

758:                                              ; preds = %765, %757
  %759 = load i32, ptr %90, align 4, !tbaa !9
  %760 = icmp slt i32 %759, 6
  br i1 %760, label %761, label %768

761:                                              ; preds = %758
  %762 = load i32, ptr %90, align 4, !tbaa !9
  %763 = sext i32 %762 to i64
  %764 = getelementptr inbounds [6 x ptr], ptr %85, i64 0, i64 %763
  store ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 32), ptr %764, align 8, !tbaa !52
  br label %765

765:                                              ; preds = %761
  %766 = load i32, ptr %90, align 4, !tbaa !9
  %767 = add nsw i32 %766, 1
  store i32 %767, ptr %90, align 4, !tbaa !9
  br label %758, !llvm.loop !90

768:                                              ; preds = %758
  %769 = load ptr, ptr @g_148, align 8, !tbaa !54
  %770 = load i64, ptr %769, align 8, !tbaa !16
  %771 = load i32, ptr @g_3, align 4, !tbaa !9
  %772 = load ptr, ptr %26, align 8, !tbaa !10
  %773 = load ptr, ptr %81, align 8, !tbaa !10
  %774 = icmp eq ptr %772, %773
  %775 = zext i1 %774 to i32
  %776 = trunc i32 %775 to i8
  %777 = call zeroext i8 @safe_div_func_uint8_t_u_u(i8 noundef zeroext %776, i8 noundef zeroext -110)
  %778 = load i8, ptr %8, align 1, !tbaa !37
  %779 = call zeroext i8 @safe_rshift_func_uint8_t_u_u(i8 noundef zeroext %778, i32 noundef 2)
  %780 = zext i8 %779 to i32
  %781 = load i64, ptr @g_44, align 8, !tbaa !16
  %782 = trunc i64 %781 to i16
  store i16 %782, ptr @g_541, align 2, !tbaa !18
  %783 = zext i16 %782 to i32
  %784 = load i8, ptr %11, align 1, !tbaa !37
  %785 = sext i8 %784 to i32
  %786 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext -9377, i32 noundef %785)
  %787 = load i8, ptr %11, align 1, !tbaa !37
  %788 = sext i8 %787 to i64
  %789 = call i64 @safe_add_func_int64_t_s_s(i64 noundef 2691834949432498885, i64 noundef %788)
  %790 = trunc i64 %789 to i16
  %791 = load i8, ptr %8, align 1, !tbaa !37
  %792 = sext i8 %791 to i32
  %793 = call zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %790, i32 noundef %792)
  br i1 true, label %794, label %798

794:                                              ; preds = %768
  %795 = load i16, ptr %7, align 2, !tbaa !18
  %796 = sext i16 %795 to i32
  %797 = icmp ne i32 %796, 0
  br label %798

798:                                              ; preds = %794, %768
  %799 = phi i1 [ false, %768 ], [ %797, %794 ]
  %800 = zext i1 %799 to i32
  %801 = trunc i32 %800 to i16
  %802 = getelementptr inbounds [9 x [4 x [4 x i32]]], ptr %83, i64 0, i64 6
  %803 = getelementptr inbounds [4 x [4 x i32]], ptr %802, i64 0, i64 3
  %804 = getelementptr inbounds [4 x i32], ptr %803, i64 0, i64 1
  %805 = load i32, ptr %804, align 4, !tbaa !9
  %806 = trunc i32 %805 to i16
  %807 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %801, i16 noundef signext %806)
  %808 = trunc i16 %807 to i8
  %809 = load ptr, ptr @g_493, align 8, !tbaa !14
  %810 = load i8, ptr %809, align 1, !tbaa !37
  %811 = call zeroext i8 @safe_div_func_uint8_t_u_u(i8 noundef zeroext %808, i8 noundef zeroext %810)
  %812 = zext i8 %811 to i32
  %813 = load ptr, ptr %84, align 8, !tbaa !52
  store i32 %812, ptr %813, align 4, !tbaa !9
  %814 = icmp slt i32 %783, %812
  br i1 %814, label %820, label %815

815:                                              ; preds = %798
  %816 = getelementptr inbounds [4 x [10 x i32]], ptr %15, i64 0, i64 1
  %817 = getelementptr inbounds [10 x i32], ptr %816, i64 0, i64 9
  %818 = load i32, ptr %817, align 4, !tbaa !9
  %819 = icmp ne i32 %818, 0
  br label %820

820:                                              ; preds = %815, %798
  %821 = phi i1 [ true, %798 ], [ %819, %815 ]
  %822 = zext i1 %821 to i32
  %823 = load ptr, ptr %12, align 8, !tbaa !52
  %824 = load i32, ptr %823, align 4, !tbaa !9
  %825 = icmp eq i32 %822, %824
  %826 = zext i1 %825 to i32
  %827 = trunc i32 %826 to i8
  %828 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 16), align 8, !tbaa !27
  %829 = call zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %827, i8 noundef zeroext %828)
  %830 = zext i8 %829 to i16
  %831 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %830, i32 noundef 15)
  %832 = zext i16 %831 to i32
  %833 = icmp sge i32 %780, %832
  %834 = zext i1 %833 to i32
  %835 = trunc i32 %834 to i16
  %836 = call zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext %835, i16 noundef zeroext 7786)
  %837 = zext i16 %836 to i32
  %838 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_61, i64 4), align 2, !tbaa !18
  %839 = zext i16 %838 to i32
  %840 = icmp sgt i32 %837, %839
  %841 = zext i1 %840 to i32
  %842 = call i32 @safe_mod_func_uint32_t_u_u(i32 noundef %841, i32 noundef -1)
  %843 = load i32, ptr %10, align 4, !tbaa !9
  %844 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 12), align 4, !tbaa !9
  %845 = xor i32 %844, %843
  store i32 %845, ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 12), align 4, !tbaa !9
  %846 = zext i32 %845 to i64
  %847 = icmp ne i64 %770, %846
  %848 = zext i1 %847 to i32
  %849 = load ptr, ptr %86, align 8, !tbaa !52
  %850 = load i32, ptr %849, align 4, !tbaa !9
  %851 = xor i32 %850, %848
  store i32 %851, ptr %849, align 4, !tbaa !9
  %852 = load i16, ptr %25, align 2, !tbaa !18
  %853 = icmp ne i16 %852, 0
  br i1 %853, label %854, label %855

854:                                              ; preds = %820
  store i32 20, ptr %93, align 4
  br label %859

855:                                              ; preds = %820
  %856 = load ptr, ptr %87, align 8, !tbaa !63
  %857 = load ptr, ptr %88, align 8, !tbaa !86
  store ptr %856, ptr %857, align 8, !tbaa !63
  %858 = load ptr, ptr %89, align 8, !tbaa !68
  store ptr null, ptr %858, align 8, !tbaa !52
  store i32 0, ptr %93, align 4
  br label %859

859:                                              ; preds = %855, %854
  call void @llvm.lifetime.end.p0(ptr %92) #5
  call void @llvm.lifetime.end.p0(ptr %91) #5
  call void @llvm.lifetime.end.p0(ptr %90) #5
  call void @llvm.lifetime.end.p0(ptr %89) #5
  call void @llvm.lifetime.end.p0(ptr %88) #5
  call void @llvm.lifetime.end.p0(ptr %87) #5
  call void @llvm.lifetime.end.p0(ptr %86) #5
  call void @llvm.lifetime.end.p0(ptr %85) #5
  call void @llvm.lifetime.end.p0(ptr %84) #5
  call void @llvm.lifetime.end.p0(ptr %83) #5
  call void @llvm.lifetime.end.p0(ptr %82) #5
  call void @llvm.lifetime.end.p0(ptr %81) #5
  %860 = load i32, ptr %93, align 4
  switch i32 %860, label %864 [
    i32 0, label %861
  ]

861:                                              ; preds = %859
  br label %862

862:                                              ; preds = %861, %730
  store ptr null, ptr %27, align 8, !tbaa !63
  %863 = load i16, ptr %7, align 2, !tbaa !18
  store i16 %863, ptr %6, align 2
  store i32 1, ptr %93, align 4
  br label %864

864:                                              ; preds = %862, %859
  call void @llvm.lifetime.end.p0(ptr %75) #5
  call void @llvm.lifetime.end.p0(ptr %74) #5
  call void @llvm.lifetime.end.p0(ptr %73) #5
  call void @llvm.lifetime.end.p0(ptr %72) #5
  call void @llvm.lifetime.end.p0(ptr %71) #5
  call void @llvm.lifetime.end.p0(ptr %70) #5
  %865 = load i32, ptr %93, align 4
  switch i32 %865, label %1536 [
    i32 20, label %871
  ]

866:                                              ; No predecessors!
  %867 = load i16, ptr %7, align 2, !tbaa !18
  %868 = sext i16 %867 to i32
  %869 = sub nsw i32 %868, 1
  %870 = trunc i32 %869 to i16
  store i16 %870, ptr %7, align 2, !tbaa !18
  br label %657, !llvm.loop !91

871:                                              ; preds = %864, %657
  %872 = getelementptr inbounds nuw %struct.S1, ptr %14, i32 0, i32 5
  store i64 0, ptr %872, align 8, !tbaa !29
  br label %873

873:                                              ; preds = %1519, %871
  %874 = getelementptr inbounds nuw %struct.S1, ptr %14, i32 0, i32 5
  %875 = load i64, ptr %874, align 8, !tbaa !29
  %876 = icmp ugt i64 %875, 24
  br i1 %876, label %877, label %1526

877:                                              ; preds = %873
  call void @llvm.lifetime.start.p0(ptr %94) #5
  store ptr null, ptr %94, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %95) #5
  %878 = getelementptr inbounds [3 x %struct.S0], ptr %28, i64 0, i64 2
  store ptr %878, ptr %95, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %96) #5
  store i32 -3, ptr %96, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %97) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 20), ptr %97, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %98) #5
  store ptr @g_112, ptr %98, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %99) #5
  %879 = getelementptr inbounds [5 x i32], ptr %13, i64 0, i64 2
  store ptr %879, ptr %99, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %100) #5
  store i16 -26391, ptr %100, align 2, !tbaa !18
  call void @llvm.lifetime.start.p0(ptr %101) #5
  store ptr %95, ptr %101, align 8, !tbaa !92
  call void @llvm.lifetime.start.p0(ptr %102) #5
  store ptr %101, ptr %102, align 8, !tbaa !94
  %880 = getelementptr inbounds ptr, ptr %102, i64 1
  store ptr %101, ptr %880, align 8, !tbaa !94
  %881 = getelementptr inbounds ptr, ptr %102, i64 2
  store ptr %101, ptr %881, align 8, !tbaa !94
  %882 = getelementptr inbounds ptr, ptr %102, i64 3
  store ptr %101, ptr %882, align 8, !tbaa !94
  %883 = getelementptr inbounds ptr, ptr %102, i64 4
  store ptr %101, ptr %883, align 8, !tbaa !94
  %884 = getelementptr inbounds ptr, ptr %102, i64 5
  store ptr %101, ptr %884, align 8, !tbaa !94
  %885 = getelementptr inbounds ptr, ptr %102, i64 6
  store ptr %101, ptr %885, align 8, !tbaa !94
  %886 = getelementptr inbounds ptr, ptr %102, i64 7
  store ptr %101, ptr %886, align 8, !tbaa !94
  %887 = getelementptr inbounds ptr, ptr %102, i64 8
  store ptr %101, ptr %887, align 8, !tbaa !94
  call void @llvm.lifetime.start.p0(ptr %103) #5
  %888 = load ptr, ptr %95, align 8, !tbaa !65
  %889 = getelementptr inbounds [3 x %struct.S0], ptr %28, i64 0, i64 2
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %888, ptr align 1 %889, i64 4, i1 false), !tbaa.struct !96
  %890 = load i32, ptr %96, align 4, !tbaa !9
  %891 = load ptr, ptr %12, align 8, !tbaa !52
  %892 = load i32, ptr %891, align 4, !tbaa !9
  %893 = load i32, ptr %10, align 4, !tbaa !9
  %894 = load ptr, ptr %97, align 8, !tbaa !52
  %895 = load i32, ptr %894, align 4, !tbaa !9
  %896 = xor i32 %895, %893
  store i32 %896, ptr %894, align 4, !tbaa !9
  %897 = load ptr, ptr %98, align 8, !tbaa !52
  store i32 %896, ptr %897, align 4, !tbaa !9
  %898 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), align 4, !tbaa !9
  %899 = trunc i32 %898 to i16
  %900 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %899, i32 noundef 10)
  %901 = sext i16 %900 to i32
  %902 = call i32 @safe_unary_minus_func_uint32_t_u(i32 noundef %901)
  %903 = load i16, ptr %7, align 2, !tbaa !18
  %904 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext -30125, i16 noundef signext %903)
  %905 = sext i16 %904 to i64
  %906 = icmp ne i64 %905, 26638
  %907 = zext i1 %906 to i32
  %908 = load ptr, ptr %29, align 8, !tbaa !73
  %909 = load ptr, ptr %53, align 8, !tbaa !73
  %910 = icmp ne ptr %908, %909
  %911 = zext i1 %910 to i32
  %912 = load ptr, ptr %99, align 8, !tbaa !52
  store i32 %911, ptr %912, align 4, !tbaa !9
  %913 = sext i32 %911 to i64
  %914 = xor i64 %913, -3
  %915 = load i16, ptr %100, align 2, !tbaa !18
  %916 = zext i16 %915 to i64
  %917 = icmp eq i64 %914, %916
  %918 = zext i1 %917 to i32
  %919 = and i32 1, %918
  %920 = icmp ule i32 %896, %919
  %921 = zext i1 %920 to i32
  %922 = and i32 %892, %921
  %923 = load i32, ptr @g_379, align 4, !tbaa !9
  %924 = load ptr, ptr @g_595, align 8, !tbaa !94
  %925 = getelementptr inbounds [9 x ptr], ptr %102, i64 0, i64 5
  %926 = load ptr, ptr %925, align 8, !tbaa !94
  %927 = icmp eq ptr %924, %926
  %928 = zext i1 %927 to i32
  %929 = trunc i32 %928 to i8
  %930 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_563, i64 16), align 8, !tbaa !27
  %931 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %929, i8 noundef signext %930)
  %932 = sext i8 %931 to i32
  %933 = load i8, ptr %8, align 1, !tbaa !37
  %934 = sext i8 %933 to i32
  %935 = or i32 %932, %934
  %936 = getelementptr inbounds [4 x [9 x i8]], ptr %49, i64 0, i64 2
  %937 = getelementptr inbounds [9 x i8], ptr %936, i64 0, i64 2
  %938 = load i8, ptr %937, align 2, !tbaa !37
  %939 = zext i8 %938 to i32
  %940 = icmp ne i32 %939, 0
  br i1 %940, label %941, label %945

941:                                              ; preds = %877
  %942 = load i8, ptr %8, align 1, !tbaa !37
  %943 = sext i8 %942 to i32
  %944 = icmp ne i32 %943, 0
  br label %945

945:                                              ; preds = %941, %877
  %946 = phi i1 [ false, %877 ], [ %944, %941 ]
  %947 = zext i1 %946 to i32
  %948 = trunc i32 %947 to i8
  %949 = load i32, ptr %52, align 4, !tbaa !9
  %950 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %948, i32 noundef %949)
  %951 = load i32, ptr %10, align 4, !tbaa !9
  %952 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %950, i32 noundef %951)
  %953 = zext i8 %952 to i64
  %954 = load i32, ptr %96, align 4, !tbaa !9
  %955 = sext i32 %954 to i64
  %956 = call i64 @safe_mod_func_uint64_t_u_u(i64 noundef %953, i64 noundef %955)
  %957 = load i16, ptr %7, align 2, !tbaa !18
  %958 = sext i16 %957 to i64
  %959 = icmp eq i64 1, %958
  %960 = zext i1 %959 to i32
  %961 = trunc i32 %960 to i16
  %962 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %961, i32 noundef 1)
  %963 = trunc i16 %962 to i8
  %964 = load ptr, ptr %12, align 8, !tbaa !52
  %965 = load i32, ptr %964, align 4, !tbaa !9
  %966 = trunc i32 %965 to i8
  %967 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %963, i8 noundef zeroext %966)
  %968 = icmp ne i8 %967, 0
  br i1 %968, label %969, label %985

969:                                              ; preds = %945
  call void @llvm.lifetime.start.p0(ptr %104) #5
  store ptr @g_563, ptr %104, align 8, !tbaa !63
  %970 = load ptr, ptr %104, align 8, !tbaa !63
  %971 = getelementptr inbounds [10 x [8 x ptr]], ptr %54, i64 0, i64 4
  %972 = getelementptr inbounds [8 x ptr], ptr %971, i64 0, i64 3
  store ptr %970, ptr %972, align 8, !tbaa !63
  %973 = load i32, ptr %50, align 4, !tbaa !9
  %974 = icmp ne i32 %973, 0
  br i1 %974, label %975, label %976

975:                                              ; preds = %969
  store i32 34, ptr %93, align 4
  br label %982

976:                                              ; preds = %969
  %977 = load ptr, ptr %12, align 8, !tbaa !52
  %978 = load i32, ptr %977, align 4, !tbaa !9
  %979 = icmp ne i32 %978, 0
  br i1 %979, label %980, label %981

980:                                              ; preds = %976
  store i32 34, ptr %93, align 4
  br label %982

981:                                              ; preds = %976
  store i32 0, ptr %93, align 4
  br label %982

982:                                              ; preds = %981, %980, %975
  call void @llvm.lifetime.end.p0(ptr %104) #5
  %983 = load i32, ptr %93, align 4
  switch i32 %983, label %1516 [
    i32 0, label %984
  ]

984:                                              ; preds = %982
  br label %996

985:                                              ; preds = %945
  call void @llvm.lifetime.start.p0(ptr %105) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %105, ptr align 16 @__const.func_33.l_602, i64 36, i1 false)
  call void @llvm.lifetime.start.p0(ptr %106) #5
  %986 = load ptr, ptr %99, align 8, !tbaa !52
  store i32 1, ptr %986, align 4, !tbaa !9
  %987 = getelementptr inbounds [9 x i32], ptr %105, i64 0, i64 2
  store i32 1, ptr %987, align 8, !tbaa !9
  %988 = getelementptr inbounds [6 x [8 x i32]], ptr %16, i64 0, i64 1
  %989 = getelementptr inbounds [8 x i32], ptr %988, i64 0, i64 0
  store i32 1, ptr %989, align 16, !tbaa !9
  %990 = getelementptr inbounds [8 x i32], ptr %40, i64 0, i64 3
  %991 = load i32, ptr %990, align 4, !tbaa !9
  %992 = load ptr, ptr %99, align 8, !tbaa !52
  %993 = load i32, ptr %992, align 4, !tbaa !9
  %994 = and i32 %993, %991
  store i32 %994, ptr %992, align 4, !tbaa !9
  %995 = load i16, ptr %7, align 2, !tbaa !18
  store i16 %995, ptr %6, align 2
  store i32 1, ptr %93, align 4
  call void @llvm.lifetime.end.p0(ptr %106) #5
  call void @llvm.lifetime.end.p0(ptr %105) #5
  br label %1516

996:                                              ; preds = %984
  %997 = getelementptr inbounds nuw %struct.S0, ptr %41, i32 0, i32 0
  store i32 0, ptr %997, align 1, !tbaa !38
  br label %998

998:                                              ; preds = %1508, %996
  %999 = getelementptr inbounds nuw %struct.S0, ptr %41, i32 0, i32 0
  %1000 = load i32, ptr %999, align 1, !tbaa !38
  %1001 = icmp uge i32 %1000, 32
  br i1 %1001, label %1002, label %1515

1002:                                             ; preds = %998
  call void @llvm.lifetime.start.p0(ptr %107) #5
  store ptr null, ptr %107, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %108) #5
  store ptr %50, ptr %108, align 8, !tbaa !52
  %1003 = getelementptr inbounds ptr, ptr %108, i64 1
  %1004 = getelementptr inbounds [6 x [8 x i32]], ptr %16, i64 0, i64 1
  %1005 = getelementptr inbounds [8 x i32], ptr %1004, i64 0, i64 0
  store ptr %1005, ptr %1003, align 8, !tbaa !52
  %1006 = getelementptr inbounds [2 x ptr], ptr %108, i64 1
  store ptr %50, ptr %1006, align 8, !tbaa !52
  %1007 = getelementptr inbounds ptr, ptr %1006, i64 1
  %1008 = getelementptr inbounds [6 x [8 x i32]], ptr %16, i64 0, i64 1
  %1009 = getelementptr inbounds [8 x i32], ptr %1008, i64 0, i64 0
  store ptr %1009, ptr %1007, align 8, !tbaa !52
  %1010 = getelementptr inbounds [2 x ptr], ptr %108, i64 2
  store ptr %50, ptr %1010, align 8, !tbaa !52
  %1011 = getelementptr inbounds ptr, ptr %1010, i64 1
  %1012 = getelementptr inbounds [6 x [8 x i32]], ptr %16, i64 0, i64 1
  %1013 = getelementptr inbounds [8 x i32], ptr %1012, i64 0, i64 0
  store ptr %1013, ptr %1011, align 8, !tbaa !52
  %1014 = getelementptr inbounds [2 x ptr], ptr %108, i64 3
  store ptr %50, ptr %1014, align 8, !tbaa !52
  %1015 = getelementptr inbounds ptr, ptr %1014, i64 1
  %1016 = getelementptr inbounds [6 x [8 x i32]], ptr %16, i64 0, i64 1
  %1017 = getelementptr inbounds [8 x i32], ptr %1016, i64 0, i64 0
  store ptr %1017, ptr %1015, align 8, !tbaa !52
  %1018 = getelementptr inbounds [2 x ptr], ptr %108, i64 4
  store ptr %50, ptr %1018, align 8, !tbaa !52
  %1019 = getelementptr inbounds ptr, ptr %1018, i64 1
  %1020 = getelementptr inbounds [6 x [8 x i32]], ptr %16, i64 0, i64 1
  %1021 = getelementptr inbounds [8 x i32], ptr %1020, i64 0, i64 0
  store ptr %1021, ptr %1019, align 8, !tbaa !52
  %1022 = getelementptr inbounds [2 x ptr], ptr %108, i64 5
  store ptr %50, ptr %1022, align 8, !tbaa !52
  %1023 = getelementptr inbounds ptr, ptr %1022, i64 1
  %1024 = getelementptr inbounds [6 x [8 x i32]], ptr %16, i64 0, i64 1
  %1025 = getelementptr inbounds [8 x i32], ptr %1024, i64 0, i64 0
  store ptr %1025, ptr %1023, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %109) #5
  %1026 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1027 = getelementptr inbounds [2 x ptr], ptr %1026, i64 0, i64 0
  store ptr %1027, ptr %109, align 8, !tbaa !68
  %1028 = getelementptr inbounds ptr, ptr %109, i64 1
  store ptr %107, ptr %1028, align 8, !tbaa !68
  %1029 = getelementptr inbounds ptr, ptr %109, i64 2
  store ptr %12, ptr %1029, align 8, !tbaa !68
  %1030 = getelementptr inbounds ptr, ptr %109, i64 3
  %1031 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1032 = getelementptr inbounds [2 x ptr], ptr %1031, i64 0, i64 1
  store ptr %1032, ptr %1030, align 8, !tbaa !68
  %1033 = getelementptr inbounds ptr, ptr %109, i64 4
  %1034 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1035 = getelementptr inbounds [2 x ptr], ptr %1034, i64 0, i64 0
  store ptr %1035, ptr %1033, align 8, !tbaa !68
  %1036 = getelementptr inbounds ptr, ptr %109, i64 5
  %1037 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1038 = getelementptr inbounds [2 x ptr], ptr %1037, i64 0, i64 0
  store ptr %1038, ptr %1036, align 8, !tbaa !68
  %1039 = getelementptr inbounds [6 x ptr], ptr %109, i64 1
  store ptr %99, ptr %1039, align 8, !tbaa !68
  %1040 = getelementptr inbounds ptr, ptr %1039, i64 1
  %1041 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1042 = getelementptr inbounds [2 x ptr], ptr %1041, i64 0, i64 0
  store ptr %1042, ptr %1040, align 8, !tbaa !68
  %1043 = getelementptr inbounds ptr, ptr %1039, i64 2
  store ptr %99, ptr %1043, align 8, !tbaa !68
  %1044 = getelementptr inbounds ptr, ptr %1039, i64 3
  store ptr null, ptr %1044, align 8, !tbaa !68
  %1045 = getelementptr inbounds ptr, ptr %1039, i64 4
  %1046 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1047 = getelementptr inbounds [2 x ptr], ptr %1046, i64 0, i64 0
  store ptr %1047, ptr %1045, align 8, !tbaa !68
  %1048 = getelementptr inbounds ptr, ptr %1039, i64 5
  store ptr null, ptr %1048, align 8, !tbaa !68
  %1049 = getelementptr inbounds [6 x ptr], ptr %109, i64 2
  %1050 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1051 = getelementptr inbounds [2 x ptr], ptr %1050, i64 0, i64 0
  store ptr %1051, ptr %1049, align 8, !tbaa !68
  %1052 = getelementptr inbounds ptr, ptr %1049, i64 1
  store ptr %107, ptr %1052, align 8, !tbaa !68
  %1053 = getelementptr inbounds ptr, ptr %1049, i64 2
  %1054 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1055 = getelementptr inbounds [2 x ptr], ptr %1054, i64 0, i64 0
  store ptr %1055, ptr %1053, align 8, !tbaa !68
  %1056 = getelementptr inbounds ptr, ptr %1049, i64 3
  %1057 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1058 = getelementptr inbounds [2 x ptr], ptr %1057, i64 0, i64 0
  store ptr %1058, ptr %1056, align 8, !tbaa !68
  %1059 = getelementptr inbounds ptr, ptr %1049, i64 4
  store ptr %107, ptr %1059, align 8, !tbaa !68
  %1060 = getelementptr inbounds ptr, ptr %1049, i64 5
  store ptr %107, ptr %1060, align 8, !tbaa !68
  %1061 = getelementptr inbounds [6 x ptr], ptr %109, i64 3
  store ptr %99, ptr %1061, align 8, !tbaa !68
  %1062 = getelementptr inbounds ptr, ptr %1061, i64 1
  %1063 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1064 = getelementptr inbounds [2 x ptr], ptr %1063, i64 0, i64 0
  store ptr %1064, ptr %1062, align 8, !tbaa !68
  %1065 = getelementptr inbounds ptr, ptr %1061, i64 2
  store ptr %99, ptr %1065, align 8, !tbaa !68
  %1066 = getelementptr inbounds ptr, ptr %1061, i64 3
  %1067 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1068 = getelementptr inbounds [2 x ptr], ptr %1067, i64 0, i64 0
  store ptr %1068, ptr %1066, align 8, !tbaa !68
  %1069 = getelementptr inbounds ptr, ptr %1061, i64 4
  store ptr %99, ptr %1069, align 8, !tbaa !68
  %1070 = getelementptr inbounds ptr, ptr %1061, i64 5
  store ptr null, ptr %1070, align 8, !tbaa !68
  %1071 = getelementptr inbounds [6 x ptr], ptr %109, i64 4
  store ptr %12, ptr %1071, align 8, !tbaa !68
  %1072 = getelementptr inbounds ptr, ptr %1071, i64 1
  store ptr %107, ptr %1072, align 8, !tbaa !68
  %1073 = getelementptr inbounds ptr, ptr %1071, i64 2
  %1074 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1075 = getelementptr inbounds [2 x ptr], ptr %1074, i64 0, i64 0
  store ptr %1075, ptr %1073, align 8, !tbaa !68
  %1076 = getelementptr inbounds ptr, ptr %1071, i64 3
  %1077 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1078 = getelementptr inbounds [2 x ptr], ptr %1077, i64 0, i64 0
  store ptr %1078, ptr %1076, align 8, !tbaa !68
  %1079 = getelementptr inbounds ptr, ptr %1071, i64 4
  store ptr null, ptr %1079, align 8, !tbaa !68
  %1080 = getelementptr inbounds ptr, ptr %1071, i64 5
  %1081 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1082 = getelementptr inbounds [2 x ptr], ptr %1081, i64 0, i64 0
  store ptr %1082, ptr %1080, align 8, !tbaa !68
  %1083 = getelementptr inbounds [6 x ptr], ptr %109, i64 5
  store ptr %99, ptr %1083, align 8, !tbaa !68
  %1084 = getelementptr inbounds ptr, ptr %1083, i64 1
  %1085 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1086 = getelementptr inbounds [2 x ptr], ptr %1085, i64 0, i64 1
  store ptr %1086, ptr %1084, align 8, !tbaa !68
  %1087 = getelementptr inbounds ptr, ptr %1083, i64 2
  store ptr %107, ptr %1087, align 8, !tbaa !68
  %1088 = getelementptr inbounds ptr, ptr %1083, i64 3
  %1089 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1090 = getelementptr inbounds [2 x ptr], ptr %1089, i64 0, i64 0
  store ptr %1090, ptr %1088, align 8, !tbaa !68
  %1091 = getelementptr inbounds ptr, ptr %1083, i64 4
  store ptr %107, ptr %1091, align 8, !tbaa !68
  %1092 = getelementptr inbounds ptr, ptr %1083, i64 5
  %1093 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1094 = getelementptr inbounds [2 x ptr], ptr %1093, i64 0, i64 1
  store ptr %1094, ptr %1092, align 8, !tbaa !68
  %1095 = getelementptr inbounds [6 x [6 x ptr]], ptr %109, i64 1
  %1096 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1097 = getelementptr inbounds [2 x ptr], ptr %1096, i64 0, i64 0
  store ptr %1097, ptr %1095, align 8, !tbaa !68
  %1098 = getelementptr inbounds ptr, ptr %1095, i64 1
  store ptr null, ptr %1098, align 8, !tbaa !68
  %1099 = getelementptr inbounds ptr, ptr %1095, i64 2
  %1100 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1101 = getelementptr inbounds [2 x ptr], ptr %1100, i64 0, i64 1
  store ptr %1101, ptr %1099, align 8, !tbaa !68
  %1102 = getelementptr inbounds ptr, ptr %1095, i64 3
  store ptr null, ptr %1102, align 8, !tbaa !68
  %1103 = getelementptr inbounds ptr, ptr %1095, i64 4
  store ptr %12, ptr %1103, align 8, !tbaa !68
  %1104 = getelementptr inbounds ptr, ptr %1095, i64 5
  %1105 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1106 = getelementptr inbounds [2 x ptr], ptr %1105, i64 0, i64 0
  store ptr %1106, ptr %1104, align 8, !tbaa !68
  %1107 = getelementptr inbounds [6 x ptr], ptr %1095, i64 1
  store ptr %99, ptr %1107, align 8, !tbaa !68
  %1108 = getelementptr inbounds ptr, ptr %1107, i64 1
  store ptr null, ptr %1108, align 8, !tbaa !68
  %1109 = getelementptr inbounds ptr, ptr %1107, i64 2
  store ptr %107, ptr %1109, align 8, !tbaa !68
  %1110 = getelementptr inbounds ptr, ptr %1107, i64 3
  %1111 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1112 = getelementptr inbounds [2 x ptr], ptr %1111, i64 0, i64 1
  store ptr %1112, ptr %1110, align 8, !tbaa !68
  %1113 = getelementptr inbounds ptr, ptr %1107, i64 4
  %1114 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1115 = getelementptr inbounds [2 x ptr], ptr %1114, i64 0, i64 0
  store ptr %1115, ptr %1113, align 8, !tbaa !68
  %1116 = getelementptr inbounds ptr, ptr %1107, i64 5
  store ptr null, ptr %1116, align 8, !tbaa !68
  %1117 = getelementptr inbounds [6 x ptr], ptr %1095, i64 2
  %1118 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1119 = getelementptr inbounds [2 x ptr], ptr %1118, i64 0, i64 0
  store ptr %1119, ptr %1117, align 8, !tbaa !68
  %1120 = getelementptr inbounds ptr, ptr %1117, i64 1
  store ptr null, ptr %1120, align 8, !tbaa !68
  %1121 = getelementptr inbounds ptr, ptr %1117, i64 2
  %1122 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1123 = getelementptr inbounds [2 x ptr], ptr %1122, i64 0, i64 1
  store ptr %1123, ptr %1121, align 8, !tbaa !68
  %1124 = getelementptr inbounds ptr, ptr %1117, i64 3
  store ptr %99, ptr %1124, align 8, !tbaa !68
  %1125 = getelementptr inbounds ptr, ptr %1117, i64 4
  store ptr %12, ptr %1125, align 8, !tbaa !68
  %1126 = getelementptr inbounds ptr, ptr %1117, i64 5
  store ptr %107, ptr %1126, align 8, !tbaa !68
  %1127 = getelementptr inbounds [6 x ptr], ptr %1095, i64 3
  store ptr %107, ptr %1127, align 8, !tbaa !68
  %1128 = getelementptr inbounds ptr, ptr %1127, i64 1
  store ptr null, ptr %1128, align 8, !tbaa !68
  %1129 = getelementptr inbounds ptr, ptr %1127, i64 2
  store ptr %99, ptr %1129, align 8, !tbaa !68
  %1130 = getelementptr inbounds ptr, ptr %1127, i64 3
  store ptr null, ptr %1130, align 8, !tbaa !68
  %1131 = getelementptr inbounds ptr, ptr %1127, i64 4
  store ptr %99, ptr %1131, align 8, !tbaa !68
  %1132 = getelementptr inbounds ptr, ptr %1127, i64 5
  %1133 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1134 = getelementptr inbounds [2 x ptr], ptr %1133, i64 0, i64 1
  store ptr %1134, ptr %1132, align 8, !tbaa !68
  %1135 = getelementptr inbounds [6 x ptr], ptr %1095, i64 4
  %1136 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1137 = getelementptr inbounds [2 x ptr], ptr %1136, i64 0, i64 1
  store ptr %1137, ptr %1135, align 8, !tbaa !68
  %1138 = getelementptr inbounds ptr, ptr %1135, i64 1
  store ptr %107, ptr %1138, align 8, !tbaa !68
  %1139 = getelementptr inbounds ptr, ptr %1135, i64 2
  store ptr %12, ptr %1139, align 8, !tbaa !68
  %1140 = getelementptr inbounds ptr, ptr %1135, i64 3
  %1141 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1142 = getelementptr inbounds [2 x ptr], ptr %1141, i64 0, i64 0
  store ptr %1142, ptr %1140, align 8, !tbaa !68
  %1143 = getelementptr inbounds ptr, ptr %1135, i64 4
  %1144 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1145 = getelementptr inbounds [2 x ptr], ptr %1144, i64 0, i64 1
  store ptr %1145, ptr %1143, align 8, !tbaa !68
  %1146 = getelementptr inbounds ptr, ptr %1135, i64 5
  store ptr %107, ptr %1146, align 8, !tbaa !68
  %1147 = getelementptr inbounds [6 x ptr], ptr %1095, i64 5
  %1148 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1149 = getelementptr inbounds [2 x ptr], ptr %1148, i64 0, i64 0
  store ptr %1149, ptr %1147, align 8, !tbaa !68
  %1150 = getelementptr inbounds ptr, ptr %1147, i64 1
  %1151 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1152 = getelementptr inbounds [2 x ptr], ptr %1151, i64 0, i64 0
  store ptr %1152, ptr %1150, align 8, !tbaa !68
  %1153 = getelementptr inbounds ptr, ptr %1147, i64 2
  store ptr %12, ptr %1153, align 8, !tbaa !68
  %1154 = getelementptr inbounds ptr, ptr %1147, i64 3
  store ptr %107, ptr %1154, align 8, !tbaa !68
  %1155 = getelementptr inbounds ptr, ptr %1147, i64 4
  %1156 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1157 = getelementptr inbounds [2 x ptr], ptr %1156, i64 0, i64 0
  store ptr %1157, ptr %1155, align 8, !tbaa !68
  %1158 = getelementptr inbounds ptr, ptr %1147, i64 5
  store ptr %107, ptr %1158, align 8, !tbaa !68
  %1159 = getelementptr inbounds [6 x [6 x ptr]], ptr %109, i64 2
  %1160 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1161 = getelementptr inbounds [2 x ptr], ptr %1160, i64 0, i64 0
  store ptr %1161, ptr %1159, align 8, !tbaa !68
  %1162 = getelementptr inbounds ptr, ptr %1159, i64 1
  store ptr %107, ptr %1162, align 8, !tbaa !68
  %1163 = getelementptr inbounds ptr, ptr %1159, i64 2
  store ptr %12, ptr %1163, align 8, !tbaa !68
  %1164 = getelementptr inbounds ptr, ptr %1159, i64 3
  %1165 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1166 = getelementptr inbounds [2 x ptr], ptr %1165, i64 0, i64 1
  store ptr %1166, ptr %1164, align 8, !tbaa !68
  %1167 = getelementptr inbounds ptr, ptr %1159, i64 4
  store ptr null, ptr %1167, align 8, !tbaa !68
  %1168 = getelementptr inbounds ptr, ptr %1159, i64 5
  %1169 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1170 = getelementptr inbounds [2 x ptr], ptr %1169, i64 0, i64 1
  store ptr %1170, ptr %1168, align 8, !tbaa !68
  %1171 = getelementptr inbounds [6 x ptr], ptr %1159, i64 1
  %1172 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1173 = getelementptr inbounds [2 x ptr], ptr %1172, i64 0, i64 0
  store ptr %1173, ptr %1171, align 8, !tbaa !68
  %1174 = getelementptr inbounds ptr, ptr %1171, i64 1
  store ptr %99, ptr %1174, align 8, !tbaa !68
  %1175 = getelementptr inbounds ptr, ptr %1171, i64 2
  %1176 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1177 = getelementptr inbounds [2 x ptr], ptr %1176, i64 0, i64 0
  store ptr %1177, ptr %1175, align 8, !tbaa !68
  %1178 = getelementptr inbounds ptr, ptr %1171, i64 3
  store ptr null, ptr %1178, align 8, !tbaa !68
  %1179 = getelementptr inbounds ptr, ptr %1171, i64 4
  %1180 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1181 = getelementptr inbounds [2 x ptr], ptr %1180, i64 0, i64 0
  store ptr %1181, ptr %1179, align 8, !tbaa !68
  %1182 = getelementptr inbounds ptr, ptr %1171, i64 5
  store ptr null, ptr %1182, align 8, !tbaa !68
  %1183 = getelementptr inbounds [6 x ptr], ptr %1159, i64 2
  store ptr %12, ptr %1183, align 8, !tbaa !68
  %1184 = getelementptr inbounds ptr, ptr %1183, i64 1
  store ptr %107, ptr %1184, align 8, !tbaa !68
  %1185 = getelementptr inbounds ptr, ptr %1183, i64 2
  %1186 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1187 = getelementptr inbounds [2 x ptr], ptr %1186, i64 0, i64 0
  store ptr %1187, ptr %1185, align 8, !tbaa !68
  %1188 = getelementptr inbounds ptr, ptr %1183, i64 3
  store ptr null, ptr %1188, align 8, !tbaa !68
  %1189 = getelementptr inbounds ptr, ptr %1183, i64 4
  %1190 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1191 = getelementptr inbounds [2 x ptr], ptr %1190, i64 0, i64 0
  store ptr %1191, ptr %1189, align 8, !tbaa !68
  %1192 = getelementptr inbounds ptr, ptr %1183, i64 5
  %1193 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1194 = getelementptr inbounds [2 x ptr], ptr %1193, i64 0, i64 0
  store ptr %1194, ptr %1192, align 8, !tbaa !68
  %1195 = getelementptr inbounds [6 x ptr], ptr %1159, i64 3
  store ptr %12, ptr %1195, align 8, !tbaa !68
  %1196 = getelementptr inbounds ptr, ptr %1195, i64 1
  %1197 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1198 = getelementptr inbounds [2 x ptr], ptr %1197, i64 0, i64 0
  store ptr %1198, ptr %1196, align 8, !tbaa !68
  %1199 = getelementptr inbounds ptr, ptr %1195, i64 2
  %1200 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1201 = getelementptr inbounds [2 x ptr], ptr %1200, i64 0, i64 0
  store ptr %1201, ptr %1199, align 8, !tbaa !68
  %1202 = getelementptr inbounds ptr, ptr %1195, i64 3
  store ptr null, ptr %1202, align 8, !tbaa !68
  %1203 = getelementptr inbounds ptr, ptr %1195, i64 4
  store ptr %107, ptr %1203, align 8, !tbaa !68
  %1204 = getelementptr inbounds ptr, ptr %1195, i64 5
  store ptr null, ptr %1204, align 8, !tbaa !68
  %1205 = getelementptr inbounds [6 x ptr], ptr %1159, i64 4
  store ptr %12, ptr %1205, align 8, !tbaa !68
  %1206 = getelementptr inbounds ptr, ptr %1205, i64 1
  store ptr %107, ptr %1206, align 8, !tbaa !68
  %1207 = getelementptr inbounds ptr, ptr %1205, i64 2
  %1208 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1209 = getelementptr inbounds [2 x ptr], ptr %1208, i64 0, i64 1
  store ptr %1209, ptr %1207, align 8, !tbaa !68
  %1210 = getelementptr inbounds ptr, ptr %1205, i64 3
  store ptr null, ptr %1210, align 8, !tbaa !68
  %1211 = getelementptr inbounds ptr, ptr %1205, i64 4
  %1212 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1213 = getelementptr inbounds [2 x ptr], ptr %1212, i64 0, i64 1
  store ptr %1213, ptr %1211, align 8, !tbaa !68
  %1214 = getelementptr inbounds ptr, ptr %1205, i64 5
  store ptr %107, ptr %1214, align 8, !tbaa !68
  %1215 = getelementptr inbounds [6 x ptr], ptr %1159, i64 5
  %1216 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1217 = getelementptr inbounds [2 x ptr], ptr %1216, i64 0, i64 0
  store ptr %1217, ptr %1215, align 8, !tbaa !68
  %1218 = getelementptr inbounds ptr, ptr %1215, i64 1
  store ptr %107, ptr %1218, align 8, !tbaa !68
  %1219 = getelementptr inbounds ptr, ptr %1215, i64 2
  store ptr %99, ptr %1219, align 8, !tbaa !68
  %1220 = getelementptr inbounds ptr, ptr %1215, i64 3
  %1221 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1222 = getelementptr inbounds [2 x ptr], ptr %1221, i64 0, i64 1
  store ptr %1222, ptr %1220, align 8, !tbaa !68
  %1223 = getelementptr inbounds ptr, ptr %1215, i64 4
  store ptr %12, ptr %1223, align 8, !tbaa !68
  %1224 = getelementptr inbounds ptr, ptr %1215, i64 5
  store ptr null, ptr %1224, align 8, !tbaa !68
  %1225 = getelementptr inbounds [6 x [6 x ptr]], ptr %109, i64 3
  %1226 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1227 = getelementptr inbounds [2 x ptr], ptr %1226, i64 0, i64 0
  store ptr %1227, ptr %1225, align 8, !tbaa !68
  %1228 = getelementptr inbounds ptr, ptr %1225, i64 1
  %1229 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1230 = getelementptr inbounds [2 x ptr], ptr %1229, i64 0, i64 1
  store ptr %1230, ptr %1228, align 8, !tbaa !68
  %1231 = getelementptr inbounds ptr, ptr %1225, i64 2
  store ptr %12, ptr %1231, align 8, !tbaa !68
  %1232 = getelementptr inbounds ptr, ptr %1225, i64 3
  store ptr %107, ptr %1232, align 8, !tbaa !68
  %1233 = getelementptr inbounds ptr, ptr %1225, i64 4
  %1234 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1235 = getelementptr inbounds [2 x ptr], ptr %1234, i64 0, i64 0
  store ptr %1235, ptr %1233, align 8, !tbaa !68
  %1236 = getelementptr inbounds ptr, ptr %1225, i64 5
  %1237 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1238 = getelementptr inbounds [2 x ptr], ptr %1237, i64 0, i64 0
  store ptr %1238, ptr %1236, align 8, !tbaa !68
  %1239 = getelementptr inbounds [6 x ptr], ptr %1225, i64 1
  %1240 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1241 = getelementptr inbounds [2 x ptr], ptr %1240, i64 0, i64 0
  store ptr %1241, ptr %1239, align 8, !tbaa !68
  %1242 = getelementptr inbounds ptr, ptr %1239, i64 1
  %1243 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1244 = getelementptr inbounds [2 x ptr], ptr %1243, i64 0, i64 1
  store ptr %1244, ptr %1242, align 8, !tbaa !68
  %1245 = getelementptr inbounds ptr, ptr %1239, i64 2
  store ptr %99, ptr %1245, align 8, !tbaa !68
  %1246 = getelementptr inbounds ptr, ptr %1239, i64 3
  %1247 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1248 = getelementptr inbounds [2 x ptr], ptr %1247, i64 0, i64 0
  store ptr %1248, ptr %1246, align 8, !tbaa !68
  %1249 = getelementptr inbounds ptr, ptr %1239, i64 4
  store ptr %12, ptr %1249, align 8, !tbaa !68
  %1250 = getelementptr inbounds ptr, ptr %1239, i64 5
  store ptr null, ptr %1250, align 8, !tbaa !68
  %1251 = getelementptr inbounds [6 x ptr], ptr %1225, i64 2
  %1252 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1253 = getelementptr inbounds [2 x ptr], ptr %1252, i64 0, i64 1
  store ptr %1253, ptr %1251, align 8, !tbaa !68
  %1254 = getelementptr inbounds ptr, ptr %1251, i64 1
  store ptr %107, ptr %1254, align 8, !tbaa !68
  %1255 = getelementptr inbounds ptr, ptr %1251, i64 2
  %1256 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1257 = getelementptr inbounds [2 x ptr], ptr %1256, i64 0, i64 0
  store ptr %1257, ptr %1255, align 8, !tbaa !68
  %1258 = getelementptr inbounds ptr, ptr %1251, i64 3
  store ptr %107, ptr %1258, align 8, !tbaa !68
  %1259 = getelementptr inbounds ptr, ptr %1251, i64 4
  %1260 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1261 = getelementptr inbounds [2 x ptr], ptr %1260, i64 0, i64 1
  store ptr %1261, ptr %1259, align 8, !tbaa !68
  %1262 = getelementptr inbounds ptr, ptr %1251, i64 5
  %1263 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1264 = getelementptr inbounds [2 x ptr], ptr %1263, i64 0, i64 1
  store ptr %1264, ptr %1262, align 8, !tbaa !68
  %1265 = getelementptr inbounds [6 x ptr], ptr %1225, i64 3
  store ptr %99, ptr %1265, align 8, !tbaa !68
  %1266 = getelementptr inbounds ptr, ptr %1265, i64 1
  store ptr %107, ptr %1266, align 8, !tbaa !68
  %1267 = getelementptr inbounds ptr, ptr %1265, i64 2
  store ptr null, ptr %1267, align 8, !tbaa !68
  %1268 = getelementptr inbounds ptr, ptr %1265, i64 3
  %1269 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1270 = getelementptr inbounds [2 x ptr], ptr %1269, i64 0, i64 0
  store ptr %1270, ptr %1268, align 8, !tbaa !68
  %1271 = getelementptr inbounds ptr, ptr %1265, i64 4
  store ptr %107, ptr %1271, align 8, !tbaa !68
  %1272 = getelementptr inbounds ptr, ptr %1265, i64 5
  store ptr %107, ptr %1272, align 8, !tbaa !68
  %1273 = getelementptr inbounds [6 x ptr], ptr %1225, i64 4
  store ptr %12, ptr %1273, align 8, !tbaa !68
  %1274 = getelementptr inbounds ptr, ptr %1273, i64 1
  %1275 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1276 = getelementptr inbounds [2 x ptr], ptr %1275, i64 0, i64 0
  store ptr %1276, ptr %1274, align 8, !tbaa !68
  %1277 = getelementptr inbounds ptr, ptr %1273, i64 2
  %1278 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1279 = getelementptr inbounds [2 x ptr], ptr %1278, i64 0, i64 1
  store ptr %1279, ptr %1277, align 8, !tbaa !68
  %1280 = getelementptr inbounds ptr, ptr %1273, i64 3
  store ptr %107, ptr %1280, align 8, !tbaa !68
  %1281 = getelementptr inbounds ptr, ptr %1273, i64 4
  %1282 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1283 = getelementptr inbounds [2 x ptr], ptr %1282, i64 0, i64 0
  store ptr %1283, ptr %1281, align 8, !tbaa !68
  %1284 = getelementptr inbounds ptr, ptr %1273, i64 5
  store ptr %107, ptr %1284, align 8, !tbaa !68
  %1285 = getelementptr inbounds [6 x ptr], ptr %1225, i64 5
  store ptr %99, ptr %1285, align 8, !tbaa !68
  %1286 = getelementptr inbounds ptr, ptr %1285, i64 1
  store ptr %107, ptr %1286, align 8, !tbaa !68
  %1287 = getelementptr inbounds ptr, ptr %1285, i64 2
  store ptr null, ptr %1287, align 8, !tbaa !68
  %1288 = getelementptr inbounds ptr, ptr %1285, i64 3
  %1289 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1290 = getelementptr inbounds [2 x ptr], ptr %1289, i64 0, i64 1
  store ptr %1290, ptr %1288, align 8, !tbaa !68
  %1291 = getelementptr inbounds ptr, ptr %1285, i64 4
  %1292 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1293 = getelementptr inbounds [2 x ptr], ptr %1292, i64 0, i64 0
  store ptr %1293, ptr %1291, align 8, !tbaa !68
  %1294 = getelementptr inbounds ptr, ptr %1285, i64 5
  %1295 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1296 = getelementptr inbounds [2 x ptr], ptr %1295, i64 0, i64 1
  store ptr %1296, ptr %1294, align 8, !tbaa !68
  %1297 = getelementptr inbounds [6 x [6 x ptr]], ptr %109, i64 4
  %1298 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1299 = getelementptr inbounds [2 x ptr], ptr %1298, i64 0, i64 0
  store ptr %1299, ptr %1297, align 8, !tbaa !68
  %1300 = getelementptr inbounds ptr, ptr %1297, i64 1
  store ptr %99, ptr %1300, align 8, !tbaa !68
  %1301 = getelementptr inbounds ptr, ptr %1297, i64 2
  %1302 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1303 = getelementptr inbounds [2 x ptr], ptr %1302, i64 0, i64 0
  store ptr %1303, ptr %1301, align 8, !tbaa !68
  %1304 = getelementptr inbounds ptr, ptr %1297, i64 3
  store ptr null, ptr %1304, align 8, !tbaa !68
  %1305 = getelementptr inbounds ptr, ptr %1297, i64 4
  store ptr null, ptr %1305, align 8, !tbaa !68
  %1306 = getelementptr inbounds ptr, ptr %1297, i64 5
  store ptr null, ptr %1306, align 8, !tbaa !68
  %1307 = getelementptr inbounds [6 x ptr], ptr %1297, i64 1
  store ptr null, ptr %1307, align 8, !tbaa !68
  %1308 = getelementptr inbounds ptr, ptr %1307, i64 1
  store ptr %107, ptr %1308, align 8, !tbaa !68
  %1309 = getelementptr inbounds ptr, ptr %1307, i64 2
  store ptr %99, ptr %1309, align 8, !tbaa !68
  %1310 = getelementptr inbounds ptr, ptr %1307, i64 3
  store ptr null, ptr %1310, align 8, !tbaa !68
  %1311 = getelementptr inbounds ptr, ptr %1307, i64 4
  %1312 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1313 = getelementptr inbounds [2 x ptr], ptr %1312, i64 0, i64 0
  store ptr %1313, ptr %1311, align 8, !tbaa !68
  %1314 = getelementptr inbounds ptr, ptr %1307, i64 5
  %1315 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1316 = getelementptr inbounds [2 x ptr], ptr %1315, i64 0, i64 0
  store ptr %1316, ptr %1314, align 8, !tbaa !68
  %1317 = getelementptr inbounds [6 x ptr], ptr %1297, i64 2
  %1318 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1319 = getelementptr inbounds [2 x ptr], ptr %1318, i64 0, i64 1
  store ptr %1319, ptr %1317, align 8, !tbaa !68
  %1320 = getelementptr inbounds ptr, ptr %1317, i64 1
  %1321 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1322 = getelementptr inbounds [2 x ptr], ptr %1321, i64 0, i64 0
  store ptr %1322, ptr %1320, align 8, !tbaa !68
  %1323 = getelementptr inbounds ptr, ptr %1317, i64 2
  store ptr %12, ptr %1323, align 8, !tbaa !68
  %1324 = getelementptr inbounds ptr, ptr %1317, i64 3
  store ptr null, ptr %1324, align 8, !tbaa !68
  %1325 = getelementptr inbounds ptr, ptr %1317, i64 4
  %1326 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1327 = getelementptr inbounds [2 x ptr], ptr %1326, i64 0, i64 1
  store ptr %1327, ptr %1325, align 8, !tbaa !68
  %1328 = getelementptr inbounds ptr, ptr %1317, i64 5
  store ptr null, ptr %1328, align 8, !tbaa !68
  %1329 = getelementptr inbounds [6 x ptr], ptr %1297, i64 3
  store ptr null, ptr %1329, align 8, !tbaa !68
  %1330 = getelementptr inbounds ptr, ptr %1329, i64 1
  store ptr %107, ptr %1330, align 8, !tbaa !68
  %1331 = getelementptr inbounds ptr, ptr %1329, i64 2
  store ptr %99, ptr %1331, align 8, !tbaa !68
  %1332 = getelementptr inbounds ptr, ptr %1329, i64 3
  store ptr null, ptr %1332, align 8, !tbaa !68
  %1333 = getelementptr inbounds ptr, ptr %1329, i64 4
  store ptr %99, ptr %1333, align 8, !tbaa !68
  %1334 = getelementptr inbounds ptr, ptr %1329, i64 5
  store ptr %107, ptr %1334, align 8, !tbaa !68
  %1335 = getelementptr inbounds [6 x ptr], ptr %1297, i64 4
  %1336 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1337 = getelementptr inbounds [2 x ptr], ptr %1336, i64 0, i64 0
  store ptr %1337, ptr %1335, align 8, !tbaa !68
  %1338 = getelementptr inbounds ptr, ptr %1335, i64 1
  store ptr %107, ptr %1338, align 8, !tbaa !68
  %1339 = getelementptr inbounds ptr, ptr %1335, i64 2
  %1340 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1341 = getelementptr inbounds [2 x ptr], ptr %1340, i64 0, i64 1
  store ptr %1341, ptr %1339, align 8, !tbaa !68
  %1342 = getelementptr inbounds ptr, ptr %1335, i64 3
  %1343 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1344 = getelementptr inbounds [2 x ptr], ptr %1343, i64 0, i64 1
  store ptr %1344, ptr %1342, align 8, !tbaa !68
  %1345 = getelementptr inbounds ptr, ptr %1335, i64 4
  %1346 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1347 = getelementptr inbounds [2 x ptr], ptr %1346, i64 0, i64 1
  store ptr %1347, ptr %1345, align 8, !tbaa !68
  %1348 = getelementptr inbounds ptr, ptr %1335, i64 5
  store ptr null, ptr %1348, align 8, !tbaa !68
  %1349 = getelementptr inbounds [6 x ptr], ptr %1297, i64 5
  store ptr %99, ptr %1349, align 8, !tbaa !68
  %1350 = getelementptr inbounds ptr, ptr %1349, i64 1
  %1351 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1352 = getelementptr inbounds [2 x ptr], ptr %1351, i64 0, i64 1
  store ptr %1352, ptr %1350, align 8, !tbaa !68
  %1353 = getelementptr inbounds ptr, ptr %1349, i64 2
  %1354 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1355 = getelementptr inbounds [2 x ptr], ptr %1354, i64 0, i64 0
  store ptr %1355, ptr %1353, align 8, !tbaa !68
  %1356 = getelementptr inbounds ptr, ptr %1349, i64 3
  store ptr %107, ptr %1356, align 8, !tbaa !68
  %1357 = getelementptr inbounds ptr, ptr %1349, i64 4
  store ptr %107, ptr %1357, align 8, !tbaa !68
  %1358 = getelementptr inbounds ptr, ptr %1349, i64 5
  %1359 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1360 = getelementptr inbounds [2 x ptr], ptr %1359, i64 0, i64 0
  store ptr %1360, ptr %1358, align 8, !tbaa !68
  %1361 = getelementptr inbounds [6 x [6 x ptr]], ptr %109, i64 5
  store ptr %12, ptr %1361, align 8, !tbaa !68
  %1362 = getelementptr inbounds ptr, ptr %1361, i64 1
  %1363 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1364 = getelementptr inbounds [2 x ptr], ptr %1363, i64 0, i64 1
  store ptr %1364, ptr %1362, align 8, !tbaa !68
  %1365 = getelementptr inbounds ptr, ptr %1361, i64 2
  %1366 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1367 = getelementptr inbounds [2 x ptr], ptr %1366, i64 0, i64 0
  store ptr %1367, ptr %1365, align 8, !tbaa !68
  %1368 = getelementptr inbounds ptr, ptr %1361, i64 3
  %1369 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1370 = getelementptr inbounds [2 x ptr], ptr %1369, i64 0, i64 0
  store ptr %1370, ptr %1368, align 8, !tbaa !68
  %1371 = getelementptr inbounds ptr, ptr %1361, i64 4
  %1372 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1373 = getelementptr inbounds [2 x ptr], ptr %1372, i64 0, i64 1
  store ptr %1373, ptr %1371, align 8, !tbaa !68
  %1374 = getelementptr inbounds ptr, ptr %1361, i64 5
  store ptr null, ptr %1374, align 8, !tbaa !68
  %1375 = getelementptr inbounds [6 x ptr], ptr %1361, i64 1
  store ptr %99, ptr %1375, align 8, !tbaa !68
  %1376 = getelementptr inbounds ptr, ptr %1375, i64 1
  store ptr %107, ptr %1376, align 8, !tbaa !68
  %1377 = getelementptr inbounds ptr, ptr %1375, i64 2
  %1378 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1379 = getelementptr inbounds [2 x ptr], ptr %1378, i64 0, i64 0
  store ptr %1379, ptr %1377, align 8, !tbaa !68
  %1380 = getelementptr inbounds ptr, ptr %1375, i64 3
  store ptr %107, ptr %1380, align 8, !tbaa !68
  %1381 = getelementptr inbounds ptr, ptr %1375, i64 4
  store ptr %99, ptr %1381, align 8, !tbaa !68
  %1382 = getelementptr inbounds ptr, ptr %1375, i64 5
  %1383 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1384 = getelementptr inbounds [2 x ptr], ptr %1383, i64 0, i64 1
  store ptr %1384, ptr %1382, align 8, !tbaa !68
  %1385 = getelementptr inbounds [6 x ptr], ptr %1361, i64 2
  %1386 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1387 = getelementptr inbounds [2 x ptr], ptr %1386, i64 0, i64 1
  store ptr %1387, ptr %1385, align 8, !tbaa !68
  %1388 = getelementptr inbounds ptr, ptr %1385, i64 1
  store ptr %107, ptr %1388, align 8, !tbaa !68
  %1389 = getelementptr inbounds ptr, ptr %1385, i64 2
  store ptr %12, ptr %1389, align 8, !tbaa !68
  %1390 = getelementptr inbounds ptr, ptr %1385, i64 3
  %1391 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1392 = getelementptr inbounds [2 x ptr], ptr %1391, i64 0, i64 0
  store ptr %1392, ptr %1390, align 8, !tbaa !68
  %1393 = getelementptr inbounds ptr, ptr %1385, i64 4
  %1394 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1395 = getelementptr inbounds [2 x ptr], ptr %1394, i64 0, i64 1
  store ptr %1395, ptr %1393, align 8, !tbaa !68
  %1396 = getelementptr inbounds ptr, ptr %1385, i64 5
  store ptr %107, ptr %1396, align 8, !tbaa !68
  %1397 = getelementptr inbounds [6 x ptr], ptr %1361, i64 3
  %1398 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1399 = getelementptr inbounds [2 x ptr], ptr %1398, i64 0, i64 0
  store ptr %1399, ptr %1397, align 8, !tbaa !68
  %1400 = getelementptr inbounds ptr, ptr %1397, i64 1
  %1401 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1402 = getelementptr inbounds [2 x ptr], ptr %1401, i64 0, i64 0
  store ptr %1402, ptr %1400, align 8, !tbaa !68
  %1403 = getelementptr inbounds ptr, ptr %1397, i64 2
  store ptr %12, ptr %1403, align 8, !tbaa !68
  %1404 = getelementptr inbounds ptr, ptr %1397, i64 3
  store ptr %107, ptr %1404, align 8, !tbaa !68
  %1405 = getelementptr inbounds ptr, ptr %1397, i64 4
  %1406 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1407 = getelementptr inbounds [2 x ptr], ptr %1406, i64 0, i64 0
  store ptr %1407, ptr %1405, align 8, !tbaa !68
  %1408 = getelementptr inbounds ptr, ptr %1397, i64 5
  store ptr %107, ptr %1408, align 8, !tbaa !68
  %1409 = getelementptr inbounds [6 x ptr], ptr %1361, i64 4
  %1410 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1411 = getelementptr inbounds [2 x ptr], ptr %1410, i64 0, i64 0
  store ptr %1411, ptr %1409, align 8, !tbaa !68
  %1412 = getelementptr inbounds ptr, ptr %1409, i64 1
  store ptr %107, ptr %1412, align 8, !tbaa !68
  %1413 = getelementptr inbounds ptr, ptr %1409, i64 2
  store ptr %12, ptr %1413, align 8, !tbaa !68
  %1414 = getelementptr inbounds ptr, ptr %1409, i64 3
  %1415 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1416 = getelementptr inbounds [2 x ptr], ptr %1415, i64 0, i64 1
  store ptr %1416, ptr %1414, align 8, !tbaa !68
  %1417 = getelementptr inbounds ptr, ptr %1409, i64 4
  store ptr null, ptr %1417, align 8, !tbaa !68
  %1418 = getelementptr inbounds ptr, ptr %1409, i64 5
  %1419 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1420 = getelementptr inbounds [2 x ptr], ptr %1419, i64 0, i64 1
  store ptr %1420, ptr %1418, align 8, !tbaa !68
  %1421 = getelementptr inbounds [6 x ptr], ptr %1361, i64 5
  %1422 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1423 = getelementptr inbounds [2 x ptr], ptr %1422, i64 0, i64 0
  store ptr %1423, ptr %1421, align 8, !tbaa !68
  %1424 = getelementptr inbounds ptr, ptr %1421, i64 1
  store ptr %99, ptr %1424, align 8, !tbaa !68
  %1425 = getelementptr inbounds ptr, ptr %1421, i64 2
  %1426 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1427 = getelementptr inbounds [2 x ptr], ptr %1426, i64 0, i64 0
  store ptr %1427, ptr %1425, align 8, !tbaa !68
  %1428 = getelementptr inbounds ptr, ptr %1421, i64 3
  store ptr null, ptr %1428, align 8, !tbaa !68
  %1429 = getelementptr inbounds ptr, ptr %1421, i64 4
  %1430 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1431 = getelementptr inbounds [2 x ptr], ptr %1430, i64 0, i64 0
  store ptr %1431, ptr %1429, align 8, !tbaa !68
  %1432 = getelementptr inbounds ptr, ptr %1421, i64 5
  store ptr null, ptr %1432, align 8, !tbaa !68
  %1433 = getelementptr inbounds [6 x [6 x ptr]], ptr %109, i64 6
  store ptr %12, ptr %1433, align 8, !tbaa !68
  %1434 = getelementptr inbounds ptr, ptr %1433, i64 1
  store ptr %107, ptr %1434, align 8, !tbaa !68
  %1435 = getelementptr inbounds ptr, ptr %1433, i64 2
  %1436 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1437 = getelementptr inbounds [2 x ptr], ptr %1436, i64 0, i64 0
  store ptr %1437, ptr %1435, align 8, !tbaa !68
  %1438 = getelementptr inbounds ptr, ptr %1433, i64 3
  store ptr null, ptr %1438, align 8, !tbaa !68
  %1439 = getelementptr inbounds ptr, ptr %1433, i64 4
  %1440 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1441 = getelementptr inbounds [2 x ptr], ptr %1440, i64 0, i64 0
  store ptr %1441, ptr %1439, align 8, !tbaa !68
  %1442 = getelementptr inbounds ptr, ptr %1433, i64 5
  %1443 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1444 = getelementptr inbounds [2 x ptr], ptr %1443, i64 0, i64 0
  store ptr %1444, ptr %1442, align 8, !tbaa !68
  %1445 = getelementptr inbounds [6 x ptr], ptr %1433, i64 1
  store ptr %12, ptr %1445, align 8, !tbaa !68
  %1446 = getelementptr inbounds ptr, ptr %1445, i64 1
  %1447 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1448 = getelementptr inbounds [2 x ptr], ptr %1447, i64 0, i64 0
  store ptr %1448, ptr %1446, align 8, !tbaa !68
  %1449 = getelementptr inbounds ptr, ptr %1445, i64 2
  %1450 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1451 = getelementptr inbounds [2 x ptr], ptr %1450, i64 0, i64 0
  store ptr %1451, ptr %1449, align 8, !tbaa !68
  %1452 = getelementptr inbounds ptr, ptr %1445, i64 3
  store ptr null, ptr %1452, align 8, !tbaa !68
  %1453 = getelementptr inbounds ptr, ptr %1445, i64 4
  store ptr %107, ptr %1453, align 8, !tbaa !68
  %1454 = getelementptr inbounds ptr, ptr %1445, i64 5
  store ptr null, ptr %1454, align 8, !tbaa !68
  %1455 = getelementptr inbounds [6 x ptr], ptr %1433, i64 2
  store ptr %12, ptr %1455, align 8, !tbaa !68
  %1456 = getelementptr inbounds ptr, ptr %1455, i64 1
  store ptr %107, ptr %1456, align 8, !tbaa !68
  %1457 = getelementptr inbounds ptr, ptr %1455, i64 2
  %1458 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1459 = getelementptr inbounds [2 x ptr], ptr %1458, i64 0, i64 1
  store ptr %1459, ptr %1457, align 8, !tbaa !68
  %1460 = getelementptr inbounds ptr, ptr %1455, i64 3
  store ptr null, ptr %1460, align 8, !tbaa !68
  %1461 = getelementptr inbounds ptr, ptr %1455, i64 4
  %1462 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1463 = getelementptr inbounds [2 x ptr], ptr %1462, i64 0, i64 1
  store ptr %1463, ptr %1461, align 8, !tbaa !68
  %1464 = getelementptr inbounds ptr, ptr %1455, i64 5
  store ptr %107, ptr %1464, align 8, !tbaa !68
  %1465 = getelementptr inbounds [6 x ptr], ptr %1433, i64 3
  %1466 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1467 = getelementptr inbounds [2 x ptr], ptr %1466, i64 0, i64 0
  store ptr %1467, ptr %1465, align 8, !tbaa !68
  %1468 = getelementptr inbounds ptr, ptr %1465, i64 1
  store ptr %107, ptr %1468, align 8, !tbaa !68
  %1469 = getelementptr inbounds ptr, ptr %1465, i64 2
  store ptr %99, ptr %1469, align 8, !tbaa !68
  %1470 = getelementptr inbounds ptr, ptr %1465, i64 3
  %1471 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1472 = getelementptr inbounds [2 x ptr], ptr %1471, i64 0, i64 1
  store ptr %1472, ptr %1470, align 8, !tbaa !68
  %1473 = getelementptr inbounds ptr, ptr %1465, i64 4
  store ptr %12, ptr %1473, align 8, !tbaa !68
  %1474 = getelementptr inbounds ptr, ptr %1465, i64 5
  store ptr null, ptr %1474, align 8, !tbaa !68
  %1475 = getelementptr inbounds [6 x ptr], ptr %1433, i64 4
  %1476 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1477 = getelementptr inbounds [2 x ptr], ptr %1476, i64 0, i64 0
  store ptr %1477, ptr %1475, align 8, !tbaa !68
  %1478 = getelementptr inbounds ptr, ptr %1475, i64 1
  %1479 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1480 = getelementptr inbounds [2 x ptr], ptr %1479, i64 0, i64 1
  store ptr %1480, ptr %1478, align 8, !tbaa !68
  %1481 = getelementptr inbounds ptr, ptr %1475, i64 2
  store ptr %12, ptr %1481, align 8, !tbaa !68
  %1482 = getelementptr inbounds ptr, ptr %1475, i64 3
  store ptr %107, ptr %1482, align 8, !tbaa !68
  %1483 = getelementptr inbounds ptr, ptr %1475, i64 4
  %1484 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 3
  %1485 = getelementptr inbounds [2 x ptr], ptr %1484, i64 0, i64 0
  store ptr %1485, ptr %1483, align 8, !tbaa !68
  %1486 = getelementptr inbounds ptr, ptr %1475, i64 5
  %1487 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1488 = getelementptr inbounds [2 x ptr], ptr %1487, i64 0, i64 0
  store ptr %1488, ptr %1486, align 8, !tbaa !68
  %1489 = getelementptr inbounds [6 x ptr], ptr %1433, i64 5
  %1490 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 2
  %1491 = getelementptr inbounds [2 x ptr], ptr %1490, i64 0, i64 0
  store ptr %1491, ptr %1489, align 8, !tbaa !68
  %1492 = getelementptr inbounds ptr, ptr %1489, i64 1
  %1493 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 4
  %1494 = getelementptr inbounds [2 x ptr], ptr %1493, i64 0, i64 1
  store ptr %1494, ptr %1492, align 8, !tbaa !68
  %1495 = getelementptr inbounds ptr, ptr %1489, i64 2
  store ptr %99, ptr %1495, align 8, !tbaa !68
  %1496 = getelementptr inbounds ptr, ptr %1489, i64 3
  store ptr %107, ptr %1496, align 8, !tbaa !68
  %1497 = getelementptr inbounds ptr, ptr %1489, i64 4
  store ptr %99, ptr %1497, align 8, !tbaa !68
  %1498 = getelementptr inbounds ptr, ptr %1489, i64 5
  %1499 = getelementptr inbounds [6 x [2 x ptr]], ptr %108, i64 0, i64 0
  %1500 = getelementptr inbounds [2 x ptr], ptr %1499, i64 0, i64 0
  store ptr %1500, ptr %1498, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %110) #5
  call void @llvm.lifetime.start.p0(ptr %111) #5
  call void @llvm.lifetime.start.p0(ptr %112) #5
  %1501 = load i64, ptr %17, align 8, !tbaa !16
  %1502 = add i64 %1501, -1
  store i64 %1502, ptr %17, align 8, !tbaa !16
  %1503 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext 1, i16 noundef signext 0)
  %1504 = sext i16 %1503 to i32
  %1505 = load ptr, ptr %99, align 8, !tbaa !52
  %1506 = load i32, ptr %1505, align 4, !tbaa !9
  %1507 = or i32 %1506, %1504
  store i32 %1507, ptr %1505, align 4, !tbaa !9
  store ptr %51, ptr @g_144, align 8, !tbaa !52
  store ptr %51, ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), align 8, !tbaa !52
  call void @llvm.lifetime.end.p0(ptr %112) #5
  call void @llvm.lifetime.end.p0(ptr %111) #5
  call void @llvm.lifetime.end.p0(ptr %110) #5
  call void @llvm.lifetime.end.p0(ptr %109) #5
  call void @llvm.lifetime.end.p0(ptr %108) #5
  call void @llvm.lifetime.end.p0(ptr %107) #5
  br label %1508

1508:                                             ; preds = %1002
  %1509 = getelementptr inbounds nuw %struct.S0, ptr %41, i32 0, i32 0
  %1510 = load i32, ptr %1509, align 1, !tbaa !38
  %1511 = trunc i32 %1510 to i16
  %1512 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %1511, i16 noundef signext 3)
  %1513 = sext i16 %1512 to i32
  %1514 = getelementptr inbounds nuw %struct.S0, ptr %41, i32 0, i32 0
  store i32 %1513, ptr %1514, align 1, !tbaa !38
  br label %998, !llvm.loop !97

1515:                                             ; preds = %998
  store i32 0, ptr %93, align 4
  br label %1516

1516:                                             ; preds = %1515, %985, %982
  call void @llvm.lifetime.end.p0(ptr %103) #5
  call void @llvm.lifetime.end.p0(ptr %102) #5
  call void @llvm.lifetime.end.p0(ptr %101) #5
  call void @llvm.lifetime.end.p0(ptr %100) #5
  call void @llvm.lifetime.end.p0(ptr %99) #5
  call void @llvm.lifetime.end.p0(ptr %98) #5
  call void @llvm.lifetime.end.p0(ptr %97) #5
  call void @llvm.lifetime.end.p0(ptr %96) #5
  call void @llvm.lifetime.end.p0(ptr %95) #5
  call void @llvm.lifetime.end.p0(ptr %94) #5
  %1517 = load i32, ptr %93, align 4
  switch i32 %1517, label %1536 [
    i32 0, label %1518
    i32 34, label %1519
  ]

1518:                                             ; preds = %1516
  br label %1519

1519:                                             ; preds = %1518, %1516
  %1520 = getelementptr inbounds nuw %struct.S1, ptr %14, i32 0, i32 5
  %1521 = load i64, ptr %1520, align 8, !tbaa !29
  %1522 = trunc i64 %1521 to i32
  %1523 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %1522, i32 noundef 4)
  %1524 = zext i32 %1523 to i64
  %1525 = getelementptr inbounds nuw %struct.S1, ptr %14, i32 0, i32 5
  store i64 %1524, ptr %1525, align 8, !tbaa !29
  br label %873, !llvm.loop !98

1526:                                             ; preds = %873
  %1527 = getelementptr inbounds [4 x [1 x i64]], ptr %18, i64 0, i64 3
  %1528 = getelementptr inbounds [1 x i64], ptr %1527, i64 0, i64 0
  %1529 = load i64, ptr %1528, align 8, !tbaa !16
  %1530 = add i64 %1529, -1
  store i64 %1530, ptr %1528, align 8, !tbaa !16
  %1531 = getelementptr inbounds nuw %struct.S0, ptr %41, i32 0, i32 0
  %1532 = load i32, ptr %1531, align 1, !tbaa !38
  %1533 = icmp ne i32 %1532, 0
  br i1 %1533, label %1534, label %1535

1534:                                             ; preds = %1526
  store i32 11, ptr %93, align 4
  br label %1536

1535:                                             ; preds = %1526
  store i32 0, ptr %93, align 4
  br label %1536

1536:                                             ; preds = %1535, %1534, %1516, %864
  call void @llvm.lifetime.end.p0(ptr %69) #5
  call void @llvm.lifetime.end.p0(ptr %68) #5
  call void @llvm.lifetime.end.p0(ptr %67) #5
  call void @llvm.lifetime.end.p0(ptr %66) #5
  call void @llvm.lifetime.end.p0(ptr %65) #5
  call void @llvm.lifetime.end.p0(ptr %64) #5
  call void @llvm.lifetime.end.p0(ptr %63) #5
  call void @llvm.lifetime.end.p0(ptr %62) #5
  call void @llvm.lifetime.end.p0(ptr %61) #5
  call void @llvm.lifetime.end.p0(ptr %60) #5
  call void @llvm.lifetime.end.p0(ptr %59) #5
  call void @llvm.lifetime.end.p0(ptr %58) #5
  call void @llvm.lifetime.end.p0(ptr %57) #5
  call void @llvm.lifetime.end.p0(ptr %56) #5
  call void @llvm.lifetime.end.p0(ptr %55) #5
  call void @llvm.lifetime.end.p0(ptr %54) #5
  call void @llvm.lifetime.end.p0(ptr %53) #5
  call void @llvm.lifetime.end.p0(ptr %52) #5
  call void @llvm.lifetime.end.p0(ptr %51) #5
  call void @llvm.lifetime.end.p0(ptr %50) #5
  call void @llvm.lifetime.end.p0(ptr %49) #5
  %1537 = load i32, ptr %93, align 4
  switch i32 %1537, label %1540 [
    i32 0, label %1538
  ]

1538:                                             ; preds = %1536
  br label %1539

1539:                                             ; preds = %1538, %570
  store i32 0, ptr %93, align 4
  br label %1540

1540:                                             ; preds = %1539, %1536
  call void @llvm.lifetime.end.p0(ptr %43) #5
  call void @llvm.lifetime.end.p0(ptr %42) #5
  call void @llvm.lifetime.end.p0(ptr %41) #5
  call void @llvm.lifetime.end.p0(ptr %40) #5
  call void @llvm.lifetime.end.p0(ptr %39) #5
  %1541 = load i32, ptr %93, align 4
  switch i32 %1541, label %1547 [
    i32 0, label %1542
    i32 11, label %1546
  ]

1542:                                             ; preds = %1540
  br label %1543

1543:                                             ; preds = %1542
  %1544 = load i32, ptr @g_379, align 4, !tbaa !9
  %1545 = add nsw i32 %1544, -1
  store i32 %1545, ptr @g_379, align 4, !tbaa !9
  br label %295, !llvm.loop !99

1546:                                             ; preds = %1540, %295
  store i32 0, ptr %93, align 4
  br label %1547

1547:                                             ; preds = %1546, %1540
  call void @llvm.lifetime.end.p0(ptr %33) #5
  call void @llvm.lifetime.end.p0(ptr %32) #5
  call void @llvm.lifetime.end.p0(ptr %31) #5
  call void @llvm.lifetime.end.p0(ptr %30) #5
  call void @llvm.lifetime.end.p0(ptr %29) #5
  call void @llvm.lifetime.end.p0(ptr %28) #5
  call void @llvm.lifetime.end.p0(ptr %27) #5
  call void @llvm.lifetime.end.p0(ptr %26) #5
  call void @llvm.lifetime.end.p0(ptr %25) #5
  call void @llvm.lifetime.end.p0(ptr %24) #5
  %1548 = load i32, ptr %93, align 4
  switch i32 %1548, label %1561 [
    i32 0, label %1549
  ]

1549:                                             ; preds = %1547
  br label %1550

1550:                                             ; preds = %1549
  %1551 = load i8, ptr @g_461, align 1, !tbaa !37
  %1552 = sext i8 %1551 to i32
  %1553 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %1552, i32 noundef 1)
  %1554 = trunc i32 %1553 to i8
  store i8 %1554, ptr @g_461, align 1, !tbaa !37
  br label %187, !llvm.loop !100

1555:                                             ; preds = %187
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 120), ptr getelementptr inbounds nuw (i8, ptr @g_616, i64 216), align 8, !tbaa !52
  %1556 = load ptr, ptr %21, align 8, !tbaa !65
  %1557 = getelementptr inbounds nuw %struct.S1, ptr %14, i32 0, i32 1
  %1558 = getelementptr inbounds nuw %struct.S1, ptr %14, i32 0, i32 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1557, ptr align 8 %1558, i64 4, i1 false), !tbaa.struct !96
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %1556, ptr align 8 %1557, i64 4, i1 false), !tbaa.struct !96
  %1559 = load i32, ptr %10, align 4, !tbaa !9
  %1560 = trunc i32 %1559 to i16
  store i16 %1560, ptr %6, align 2
  store i32 1, ptr %93, align 4
  br label %1561

1561:                                             ; preds = %1555, %1547
  call void @llvm.lifetime.end.p0(ptr %23) #5
  call void @llvm.lifetime.end.p0(ptr %22) #5
  call void @llvm.lifetime.end.p0(ptr %21) #5
  call void @llvm.lifetime.end.p0(ptr %20) #5
  call void @llvm.lifetime.end.p0(ptr %19) #5
  call void @llvm.lifetime.end.p0(ptr %18) #5
  call void @llvm.lifetime.end.p0(ptr %17) #5
  call void @llvm.lifetime.end.p0(ptr %16) #5
  call void @llvm.lifetime.end.p0(ptr %15) #5
  call void @llvm.lifetime.end.p0(ptr %14) #5
  call void @llvm.lifetime.end.p0(ptr %13) #5
  call void @llvm.lifetime.end.p0(ptr %12) #5
  %1562 = load i16, ptr %6, align 2
  ret i16 %1562
}

; Function Attrs: nounwind sspstrong uwtable
define internal ptr @func_39(i64 noundef %0, ptr noundef %1, i32 noundef %2) #0 {
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i8, align 1
  %9 = alloca %struct.S1, align 8
  %10 = alloca [9 x i32], align 16
  %11 = alloca i32, align 4
  %12 = alloca [10 x [4 x ptr]], align 16
  %13 = alloca ptr, align 8
  %14 = alloca ptr, align 8
  %15 = alloca [6 x i64], align 16
  %16 = alloca [10 x [6 x i32]], align 16
  %17 = alloca i32, align 4
  %18 = alloca i32, align 4
  %19 = alloca [10 x [6 x ptr]], align 16
  %20 = alloca i32, align 4
  %21 = alloca ptr, align 8
  %22 = alloca ptr, align 8
  %23 = alloca ptr, align 8
  %24 = alloca i32, align 4
  %25 = alloca [9 x %struct.S1], align 16
  %26 = alloca i16, align 2
  %27 = alloca i64, align 8
  %28 = alloca ptr, align 8
  %29 = alloca i32, align 4
  %30 = alloca i32, align 4
  %31 = alloca i32, align 4
  %32 = alloca i32, align 4
  %33 = alloca i32, align 4
  %34 = alloca i32, align 4
  %35 = alloca i32, align 4
  %36 = alloca i32, align 4
  %37 = alloca i32, align 4
  %38 = alloca [3 x i32], align 4
  %39 = alloca i8, align 1
  %40 = alloca i64, align 8
  %41 = alloca i64, align 8
  %42 = alloca i32, align 4
  %43 = alloca i32, align 4
  %44 = alloca ptr, align 8
  %45 = alloca [9 x i32], align 16
  %46 = alloca %struct.S0, align 1
  %47 = alloca i32, align 4
  %48 = alloca ptr, align 8
  %49 = alloca ptr, align 8
  %50 = alloca ptr, align 8
  %51 = alloca ptr, align 8
  %52 = alloca ptr, align 8
  %53 = alloca i32, align 4
  %54 = alloca i32, align 4
  %55 = alloca i16, align 2
  %56 = alloca %struct.S0, align 1
  %57 = alloca [2 x [1 x i32]], align 4
  %58 = alloca i32, align 4
  %59 = alloca ptr, align 8
  %60 = alloca [3 x [1 x i8]], align 1
  %61 = alloca i32, align 4
  %62 = alloca i16, align 2
  %63 = alloca i32, align 4
  %64 = alloca ptr, align 8
  %65 = alloca [10 x [2 x [7 x i32]]], align 16
  %66 = alloca i32, align 4
  %67 = alloca i32, align 4
  %68 = alloca i32, align 4
  %69 = alloca ptr, align 8
  %70 = alloca i32, align 4
  %71 = alloca i32, align 4
  %72 = alloca i32, align 4
  %73 = alloca i32, align 4
  %74 = alloca i32, align 4
  %75 = alloca i32, align 4
  %76 = alloca i32, align 4
  %77 = alloca i32, align 4
  %78 = alloca i32, align 4
  %79 = alloca i32, align 4
  %80 = alloca i32, align 4
  %81 = alloca i32, align 4
  %82 = alloca i32, align 4
  %83 = alloca [8 x i32], align 16
  %84 = alloca ptr, align 8
  %85 = alloca ptr, align 8
  %86 = alloca i32, align 4
  %87 = alloca i8, align 1
  %88 = alloca i64, align 8
  %89 = alloca i64, align 8
  %90 = alloca i32, align 4
  %91 = alloca ptr, align 8
  %92 = alloca [7 x [6 x [3 x ptr]]], align 16
  %93 = alloca ptr, align 8
  %94 = alloca ptr, align 8
  %95 = alloca i32, align 4
  %96 = alloca i32, align 4
  %97 = alloca i32, align 4
  %98 = alloca ptr, align 8
  %99 = alloca [5 x [7 x ptr]], align 16
  %100 = alloca ptr, align 8
  %101 = alloca i32, align 4
  %102 = alloca i32, align 4
  %103 = alloca [1 x i32], align 4
  %104 = alloca [9 x ptr], align 16
  %105 = alloca i32, align 4
  %106 = alloca i32, align 4
  %107 = alloca ptr, align 8
  %108 = alloca ptr, align 8
  %109 = alloca [3 x [3 x i32]], align 16
  %110 = alloca ptr, align 8
  %111 = alloca i32, align 4
  %112 = alloca i32, align 4
  %113 = alloca i32, align 4
  %114 = alloca ptr, align 8
  %115 = alloca i64, align 8
  %116 = alloca ptr, align 8
  %117 = alloca [10 x [4 x %struct.S0]], align 16
  %118 = alloca i32, align 4
  %119 = alloca i32, align 4
  %120 = alloca ptr, align 8
  %121 = alloca ptr, align 8
  %122 = alloca ptr, align 8
  %123 = alloca [6 x [10 x [4 x ptr]]], align 16
  %124 = alloca i32, align 4
  %125 = alloca i32, align 4
  %126 = alloca i32, align 4
  %127 = alloca i32, align 4
  %128 = alloca i32, align 4
  %129 = alloca ptr, align 8
  %130 = alloca [7 x ptr], align 16
  %131 = alloca i32, align 4
  %132 = alloca i32, align 4
  %133 = alloca i32, align 4
  %134 = alloca i32, align 4
  %135 = alloca [9 x i32], align 16
  %136 = alloca i8, align 1
  %137 = alloca i32, align 4
  %138 = alloca %struct.S1, align 8
  %139 = alloca i32, align 4
  %140 = alloca ptr, align 8
  %141 = alloca [8 x ptr], align 16
  %142 = alloca i32, align 4
  %143 = alloca i64, align 8
  %144 = alloca ptr, align 8
  %145 = alloca ptr, align 8
  %146 = alloca [8 x [1 x [5 x ptr]]], align 16
  %147 = alloca i32, align 4
  %148 = alloca ptr, align 8
  %149 = alloca i32, align 4
  %150 = alloca i32, align 4
  %151 = alloca i32, align 4
  %152 = alloca ptr, align 8
  %153 = alloca ptr, align 8
  %154 = alloca ptr, align 8
  %155 = alloca %struct.S0, align 1
  %156 = alloca ptr, align 8
  %157 = alloca i16, align 2
  %158 = alloca [8 x [2 x [1 x i32]]], align 16
  %159 = alloca i32, align 4
  %160 = alloca i32, align 4
  %161 = alloca i32, align 4
  %162 = alloca ptr, align 8
  %163 = alloca ptr, align 8
  %164 = alloca [1 x ptr], align 8
  %165 = alloca ptr, align 8
  %166 = alloca ptr, align 8
  %167 = alloca ptr, align 8
  %168 = alloca ptr, align 8
  %169 = alloca i32, align 4
  %170 = alloca i32, align 4
  %171 = alloca i32, align 4
  %172 = alloca ptr, align 8
  %173 = alloca ptr, align 8
  %174 = alloca i32, align 4
  %175 = alloca [6 x [1 x [5 x i32]]], align 16
  %176 = alloca i32, align 4
  %177 = alloca i32, align 4
  %178 = alloca i32, align 4
  store i64 %0, ptr %5, align 8, !tbaa !16
  store ptr %1, ptr %6, align 8, !tbaa !52
  store i32 %2, ptr %7, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %8) #5
  store i8 -3, ptr %8, align 1, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %9) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %9, ptr align 8 @__const.func_39.l_49, i64 40, i1 false)
  call void @llvm.lifetime.start.p0(ptr %10) #5
  call void @llvm.lifetime.start.p0(ptr %11) #5
  store i32 -1578271598, ptr %11, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %12) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %12, align 8, !tbaa !65
  %179 = getelementptr inbounds ptr, ptr %12, i64 1
  %180 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %180, ptr %179, align 8, !tbaa !65
  %181 = getelementptr inbounds ptr, ptr %12, i64 2
  %182 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %182, ptr %181, align 8, !tbaa !65
  %183 = getelementptr inbounds ptr, ptr %12, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %183, align 8, !tbaa !65
  %184 = getelementptr inbounds [4 x ptr], ptr %12, i64 1
  store ptr null, ptr %184, align 8, !tbaa !65
  %185 = getelementptr inbounds ptr, ptr %184, i64 1
  %186 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %186, ptr %185, align 8, !tbaa !65
  %187 = getelementptr inbounds ptr, ptr %184, i64 2
  %188 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %188, ptr %187, align 8, !tbaa !65
  %189 = getelementptr inbounds ptr, ptr %184, i64 3
  %190 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %190, ptr %189, align 8, !tbaa !65
  %191 = getelementptr inbounds [4 x ptr], ptr %12, i64 2
  %192 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %192, ptr %191, align 8, !tbaa !65
  %193 = getelementptr inbounds ptr, ptr %191, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %193, align 8, !tbaa !65
  %194 = getelementptr inbounds ptr, ptr %191, i64 2
  %195 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %195, ptr %194, align 8, !tbaa !65
  %196 = getelementptr inbounds ptr, ptr %191, i64 3
  %197 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %197, ptr %196, align 8, !tbaa !65
  %198 = getelementptr inbounds [4 x ptr], ptr %12, i64 3
  store ptr null, ptr %198, align 8, !tbaa !65
  %199 = getelementptr inbounds ptr, ptr %198, i64 1
  store ptr null, ptr %199, align 8, !tbaa !65
  %200 = getelementptr inbounds ptr, ptr %198, i64 2
  %201 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %201, ptr %200, align 8, !tbaa !65
  %202 = getelementptr inbounds ptr, ptr %198, i64 3
  %203 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %203, ptr %202, align 8, !tbaa !65
  %204 = getelementptr inbounds [4 x ptr], ptr %12, i64 4
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %204, align 8, !tbaa !65
  %205 = getelementptr inbounds ptr, ptr %204, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %205, align 8, !tbaa !65
  %206 = getelementptr inbounds ptr, ptr %204, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %206, align 8, !tbaa !65
  %207 = getelementptr inbounds ptr, ptr %204, i64 3
  %208 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %208, ptr %207, align 8, !tbaa !65
  %209 = getelementptr inbounds [4 x ptr], ptr %12, i64 5
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %209, align 8, !tbaa !65
  %210 = getelementptr inbounds ptr, ptr %209, i64 1
  %211 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %211, ptr %210, align 8, !tbaa !65
  %212 = getelementptr inbounds ptr, ptr %209, i64 2
  %213 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %213, ptr %212, align 8, !tbaa !65
  %214 = getelementptr inbounds ptr, ptr %209, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %214, align 8, !tbaa !65
  %215 = getelementptr inbounds [4 x ptr], ptr %12, i64 6
  store ptr null, ptr %215, align 8, !tbaa !65
  %216 = getelementptr inbounds ptr, ptr %215, i64 1
  %217 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %217, ptr %216, align 8, !tbaa !65
  %218 = getelementptr inbounds ptr, ptr %215, i64 2
  %219 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %219, ptr %218, align 8, !tbaa !65
  %220 = getelementptr inbounds ptr, ptr %215, i64 3
  %221 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %221, ptr %220, align 8, !tbaa !65
  %222 = getelementptr inbounds [4 x ptr], ptr %12, i64 7
  %223 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %223, ptr %222, align 8, !tbaa !65
  %224 = getelementptr inbounds ptr, ptr %222, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %224, align 8, !tbaa !65
  %225 = getelementptr inbounds ptr, ptr %222, i64 2
  %226 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %226, ptr %225, align 8, !tbaa !65
  %227 = getelementptr inbounds ptr, ptr %222, i64 3
  %228 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %228, ptr %227, align 8, !tbaa !65
  %229 = getelementptr inbounds [4 x ptr], ptr %12, i64 8
  store ptr null, ptr %229, align 8, !tbaa !65
  %230 = getelementptr inbounds ptr, ptr %229, i64 1
  store ptr null, ptr %230, align 8, !tbaa !65
  %231 = getelementptr inbounds ptr, ptr %229, i64 2
  %232 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %232, ptr %231, align 8, !tbaa !65
  %233 = getelementptr inbounds ptr, ptr %229, i64 3
  %234 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %234, ptr %233, align 8, !tbaa !65
  %235 = getelementptr inbounds [4 x ptr], ptr %12, i64 9
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %235, align 8, !tbaa !65
  %236 = getelementptr inbounds ptr, ptr %235, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %236, align 8, !tbaa !65
  %237 = getelementptr inbounds ptr, ptr %235, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %237, align 8, !tbaa !65
  %238 = getelementptr inbounds ptr, ptr %235, i64 3
  %239 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %239, ptr %238, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %13) #5
  store ptr @g_295, ptr %13, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %14) #5
  store ptr %13, ptr %14, align 8, !tbaa !92
  call void @llvm.lifetime.start.p0(ptr %15) #5
  call void @llvm.memset.p0.i64(ptr align 16 %15, i8 0, i64 48, i1 false)
  %240 = getelementptr inbounds [6 x i64], ptr %15, i32 0, i32 0
  store i64 1893466251795275640, ptr %240, align 16
  %241 = getelementptr inbounds [6 x i64], ptr %15, i32 0, i32 1
  store i64 7577232748385418841, ptr %241, align 8
  %242 = getelementptr inbounds [6 x i64], ptr %15, i32 0, i32 2
  store i64 1893466251795275640, ptr %242, align 16
  %243 = getelementptr inbounds [6 x i64], ptr %15, i32 0, i32 3
  store i64 1893466251795275640, ptr %243, align 8
  %244 = getelementptr inbounds [6 x i64], ptr %15, i32 0, i32 4
  store i64 7577232748385418841, ptr %244, align 16
  %245 = getelementptr inbounds [6 x i64], ptr %15, i32 0, i32 5
  store i64 1893466251795275640, ptr %245, align 8
  call void @llvm.lifetime.start.p0(ptr %16) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %16, ptr align 16 @__const.func_39.l_459, i64 240, i1 false)
  call void @llvm.lifetime.start.p0(ptr %17) #5
  call void @llvm.lifetime.start.p0(ptr %18) #5
  store i32 0, ptr %17, align 4, !tbaa !9
  br label %246

246:                                              ; preds = %253, %3
  %247 = load i32, ptr %17, align 4, !tbaa !9
  %248 = icmp slt i32 %247, 9
  br i1 %248, label %249, label %256

249:                                              ; preds = %246
  %250 = load i32, ptr %17, align 4, !tbaa !9
  %251 = sext i32 %250 to i64
  %252 = getelementptr inbounds [9 x i32], ptr %10, i64 0, i64 %251
  store i32 6, ptr %252, align 4, !tbaa !9
  br label %253

253:                                              ; preds = %249
  %254 = load i32, ptr %17, align 4, !tbaa !9
  %255 = add nsw i32 %254, 1
  store i32 %255, ptr %17, align 4, !tbaa !9
  br label %246, !llvm.loop !101

256:                                              ; preds = %246
  store i64 -11, ptr @g_44, align 8, !tbaa !16
  br label %257

257:                                              ; preds = %2336, %256
  %258 = load i64, ptr @g_44, align 8, !tbaa !16
  %259 = icmp slt i64 %258, 29
  br i1 %259, label %260, label %2339

260:                                              ; preds = %257
  call void @llvm.lifetime.start.p0(ptr %19) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %19, ptr align 16 @__const.func_39.l_47, i64 480, i1 false)
  call void @llvm.lifetime.start.p0(ptr %20) #5
  store i32 0, ptr %20, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %21) #5
  store ptr null, ptr %21, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %22) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 12), ptr %22, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %23) #5
  store ptr null, ptr %23, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %24) #5
  store i32 -1852066368, ptr %24, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %25) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %25, ptr align 16 @__const.func_39.l_133, i64 360, i1 false)
  call void @llvm.lifetime.start.p0(ptr %26) #5
  store i16 1, ptr %26, align 2, !tbaa !18
  call void @llvm.lifetime.start.p0(ptr %27) #5
  store i64 0, ptr %27, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %28) #5
  %261 = getelementptr inbounds [10 x [4 x ptr]], ptr %12, i64 0, i64 4
  %262 = getelementptr inbounds [4 x ptr], ptr %261, i64 0, i64 1
  store ptr %262, ptr %28, align 8, !tbaa !92
  call void @llvm.lifetime.start.p0(ptr %29) #5
  store i32 4, ptr %29, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %30) #5
  store i32 1162540251, ptr %30, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %31) #5
  store i32 5, ptr %31, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %32) #5
  store i32 -1066320227, ptr %32, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %33) #5
  store i32 0, ptr %33, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %34) #5
  store i32 0, ptr %34, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %35) #5
  store i32 -122733168, ptr %35, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %36) #5
  store i32 1, ptr %36, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %37) #5
  store i32 1144143007, ptr %37, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %38) #5
  call void @llvm.lifetime.start.p0(ptr %39) #5
  store i8 7, ptr %39, align 1, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %40) #5
  store i64 1750736037749962455, ptr %40, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %41) #5
  store i64 0, ptr %41, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %42) #5
  call void @llvm.lifetime.start.p0(ptr %43) #5
  store i32 0, ptr %42, align 4, !tbaa !9
  br label %263

263:                                              ; preds = %270, %260
  %264 = load i32, ptr %42, align 4, !tbaa !9
  %265 = icmp slt i32 %264, 3
  br i1 %265, label %266, label %273

266:                                              ; preds = %263
  %267 = load i32, ptr %42, align 4, !tbaa !9
  %268 = sext i32 %267 to i64
  %269 = getelementptr inbounds [3 x i32], ptr %38, i64 0, i64 %268
  store i32 0, ptr %269, align 4, !tbaa !9
  br label %270

270:                                              ; preds = %266
  %271 = load i32, ptr %42, align 4, !tbaa !9
  %272 = add nsw i32 %271, 1
  store i32 %272, ptr %42, align 4, !tbaa !9
  br label %263, !llvm.loop !102

273:                                              ; preds = %263
  %274 = load i8, ptr %8, align 1, !tbaa !37
  %275 = zext i8 %274 to i64
  %276 = or i64 %275, 1522175342
  %277 = trunc i64 %276 to i8
  store i8 %277, ptr %8, align 1, !tbaa !37
  %278 = load i64, ptr @g_44, align 8, !tbaa !16
  %279 = load i32, ptr @g_3, align 4, !tbaa !9
  %280 = load i32, ptr %7, align 4, !tbaa !9
  %281 = trunc i32 %280 to i16
  %282 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %281, i16 noundef zeroext -4676)
  %283 = trunc i16 %282 to i8
  %284 = load i64, ptr @g_44, align 8, !tbaa !16
  %285 = trunc i64 %284 to i8
  %286 = call zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %283, i8 noundef zeroext %285)
  %287 = zext i8 %286 to i32
  %288 = icmp ne i32 %287, 0
  br i1 %288, label %289, label %301

289:                                              ; preds = %273
  %290 = load i32, ptr @g_3, align 4, !tbaa !9
  %291 = trunc i32 %290 to i8
  %292 = load i32, ptr %20, align 4, !tbaa !9
  %293 = trunc i32 %292 to i8
  %294 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %291, i8 noundef signext %293)
  %295 = sext i8 %294 to i16
  store i16 %295, ptr getelementptr inbounds nuw (i8, ptr @g_61, i64 4), align 2, !tbaa !18
  %296 = zext i16 %295 to i32
  %297 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  %298 = getelementptr inbounds nuw %struct.S0, ptr %297, i32 0, i32 0
  %299 = load i32, ptr %298, align 8, !tbaa !25
  %300 = icmp ule i32 %296, %299
  br label %301

301:                                              ; preds = %289, %273
  %302 = phi i1 [ false, %273 ], [ %300, %289 ]
  %303 = zext i1 %302 to i32
  %304 = trunc i32 %303 to i8
  %305 = load i64, ptr %5, align 8, !tbaa !16
  %306 = trunc i64 %305 to i32
  %307 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %304, i32 noundef %306)
  %308 = zext i8 %307 to i64
  %309 = load i64, ptr @g_44, align 8, !tbaa !16
  %310 = or i64 %308, %309
  %311 = getelementptr inbounds [9 x i32], ptr %10, i64 0, i64 5
  %312 = load i32, ptr %311, align 4, !tbaa !9
  %313 = sext i32 %312 to i64
  %314 = or i64 %310, %313
  %315 = trunc i64 %314 to i32
  %316 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext -99, i32 noundef %315)
  %317 = zext i8 %316 to i32
  %318 = load i32, ptr %7, align 4, !tbaa !9
  %319 = icmp eq i32 %317, %318
  %320 = zext i1 %319 to i32
  %321 = load i32, ptr @g_63, align 4, !tbaa !9
  %322 = and i32 %321, %320
  store i32 %322, ptr @g_63, align 4, !tbaa !9
  %323 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_61, i64 4), align 2, !tbaa !18
  %324 = zext i16 %323 to i32
  %325 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 6
  %326 = load i16, ptr %325, align 8, !tbaa !30
  %327 = getelementptr inbounds [9 x i32], ptr %10, i64 0, i64 5
  %328 = load i32, ptr %327, align 4, !tbaa !9
  %329 = load i32, ptr @g_3, align 4, !tbaa !9
  %330 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  %331 = getelementptr inbounds nuw %struct.S0, ptr %330, i32 0, i32 0
  %332 = load i32, ptr %331, align 8, !tbaa !25
  %333 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %329, i32 noundef %332)
  %334 = load i64, ptr %5, align 8, !tbaa !16
  %335 = trunc i64 %334 to i16
  %336 = load i32, ptr %7, align 4, !tbaa !9
  %337 = trunc i32 %336 to i16
  %338 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %335, i16 noundef signext %337)
  %339 = sext i16 %338 to i32
  %340 = load i32, ptr @g_63, align 4, !tbaa !9
  %341 = or i32 %339, %340
  %342 = icmp eq i32 %333, %341
  %343 = zext i1 %342 to i32
  %344 = trunc i32 %343 to i16
  %345 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), align 8, !tbaa !25
  %346 = call zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %344, i32 noundef %345)
  %347 = zext i16 %346 to i64
  %348 = load i64, ptr %5, align 8, !tbaa !16
  %349 = or i64 %347, %348
  %350 = trunc i64 %349 to i16
  %351 = load i32, ptr @g_63, align 4, !tbaa !9
  %352 = trunc i32 %351 to i16
  %353 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %350, i16 noundef signext %352)
  %354 = sext i16 %353 to i32
  %355 = load i32, ptr @g_63, align 4, !tbaa !9
  %356 = and i32 %354, %355
  %357 = load i32, ptr %7, align 4, !tbaa !9
  %358 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 8
  %359 = load i32, ptr %358, align 4, !tbaa !32
  %360 = zext i32 %359 to i64
  %361 = call i64 @safe_add_func_uint64_t_u_u(i64 noundef %360, i64 noundef 521185473656811311)
  %362 = trunc i64 %361 to i32
  %363 = load ptr, ptr %22, align 8, !tbaa !52
  store i32 %362, ptr %363, align 4, !tbaa !9
  %364 = zext i32 %362 to i64
  %365 = icmp ne i64 %364, 1090796098
  %366 = zext i1 %365 to i32
  %367 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), align 8, !tbaa !30
  %368 = sext i16 %367 to i32
  %369 = icmp sgt i32 %366, %368
  %370 = zext i1 %369 to i32
  %371 = trunc i32 %370 to i8
  %372 = getelementptr inbounds [9 x i32], ptr %10, i64 0, i64 7
  %373 = load i32, ptr %372, align 4, !tbaa !9
  %374 = call zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext %371, i32 noundef %373)
  %375 = zext i8 %374 to i32
  %376 = xor i32 %328, %375
  %377 = load i32, ptr @g_3, align 4, !tbaa !9
  %378 = and i32 %376, %377
  %379 = icmp ne i32 %378, 0
  %380 = xor i1 %379, true
  %381 = zext i1 %380 to i32
  %382 = icmp eq ptr %5, %5
  %383 = zext i1 %382 to i32
  %384 = icmp sle i32 %324, %383
  %385 = zext i1 %384 to i32
  %386 = trunc i32 %385 to i16
  %387 = call zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext %386, i16 noundef zeroext 18627)
  %388 = trunc i16 %387 to i8
  %389 = load i32, ptr %7, align 4, !tbaa !9
  %390 = trunc i32 %389 to i8
  %391 = call signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %388, i8 noundef signext %390)
  %392 = sext i8 %391 to i64
  %393 = load i64, ptr %5, align 8, !tbaa !16
  %394 = icmp slt i64 %392, %393
  %395 = zext i1 %394 to i32
  %396 = trunc i32 %395 to i8
  %397 = load i32, ptr %7, align 4, !tbaa !9
  %398 = trunc i32 %397 to i8
  %399 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %396, i8 noundef signext %398)
  %400 = sext i8 %399 to i16
  %401 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  %402 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %400, i16 noundef signext %401)
  %403 = sext i16 %402 to i32
  store i32 %403, ptr @g_91, align 4, !tbaa !9
  %404 = load i32, ptr %7, align 4, !tbaa !9
  %405 = icmp ugt i32 %403, %404
  %406 = zext i1 %405 to i32
  br i1 true, label %407, label %532

407:                                              ; preds = %301
  %408 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 2
  %409 = load i32, ptr %408, align 4, !tbaa !26
  %410 = icmp ne i32 %409, 0
  br i1 %410, label %411, label %532

411:                                              ; preds = %407
  call void @llvm.lifetime.start.p0(ptr %44) #5
  store ptr @g_44, ptr %44, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %45) #5
  call void @llvm.lifetime.start.p0(ptr %46) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %46, ptr align 1 @__const.func_39.l_127, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %47) #5
  store i32 0, ptr %47, align 4, !tbaa !9
  br label %412

412:                                              ; preds = %419, %411
  %413 = load i32, ptr %47, align 4, !tbaa !9
  %414 = icmp slt i32 %413, 9
  br i1 %414, label %415, label %422

415:                                              ; preds = %412
  %416 = load i32, ptr %47, align 4, !tbaa !9
  %417 = sext i32 %416 to i64
  %418 = getelementptr inbounds [9 x i32], ptr %45, i64 0, i64 %417
  store i32 -1796913416, ptr %418, align 4, !tbaa !9
  br label %419

419:                                              ; preds = %415
  %420 = load i32, ptr %47, align 4, !tbaa !9
  %421 = add nsw i32 %420, 1
  store i32 %421, ptr %47, align 4, !tbaa !9
  br label %412, !llvm.loop !103

422:                                              ; preds = %412
  store i32 0, ptr @g_91, align 4, !tbaa !9
  br label %423

423:                                              ; preds = %528, %422
  %424 = load i32, ptr @g_91, align 4, !tbaa !9
  %425 = icmp ne i32 %424, 31
  br i1 %425, label %426, label %531

426:                                              ; preds = %423
  call void @llvm.lifetime.start.p0(ptr %48) #5
  %427 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 7
  store ptr %427, ptr %48, align 8, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %49) #5
  store ptr null, ptr %49, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %50) #5
  %428 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %428, ptr %50, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %51) #5
  %429 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %429, ptr %51, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %52) #5
  %430 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %430, ptr %52, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %53) #5
  store i32 -84483981, ptr %53, align 4, !tbaa !9
  %431 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  %432 = sext i16 %431 to i32
  %433 = load ptr, ptr %48, align 8, !tbaa !57
  %434 = load i16, ptr %433, align 2, !tbaa !18
  %435 = sext i16 %434 to i32
  %436 = and i32 %435, %432
  %437 = trunc i32 %436 to i16
  store i16 %437, ptr %433, align 2, !tbaa !18
  %438 = load ptr, ptr %50, align 8, !tbaa !65
  %439 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %438, ptr align 8 %439, i64 4, i1 false), !tbaa.struct !96
  %440 = load ptr, ptr %23, align 8, !tbaa !54
  %441 = load ptr, ptr %44, align 8, !tbaa !54
  %442 = icmp ne ptr %440, %441
  %443 = zext i1 %442 to i32
  %444 = trunc i32 %443 to i8
  %445 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 12), align 4, !tbaa !9
  %446 = trunc i32 %445 to i16
  %447 = getelementptr inbounds [9 x i32], ptr %45, i64 0, i64 0
  %448 = load i32, ptr %447, align 16, !tbaa !9
  store i32 %448, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), align 4, !tbaa !9
  %449 = trunc i32 %448 to i16
  store i16 %449, ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 2), align 2, !tbaa !18
  %450 = sext i16 %449 to i32
  %451 = load i32, ptr @g_112, align 4, !tbaa !9
  %452 = add i32 %451, -1
  store i32 %452, ptr @g_112, align 4, !tbaa !9
  %453 = icmp ne i32 %450, %452
  %454 = zext i1 %453 to i32
  %455 = sext i32 %454 to i64
  %456 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), align 8, !tbaa !29
  %457 = load ptr, ptr %51, align 8, !tbaa !54
  store i64 %456, ptr %457, align 8, !tbaa !16
  %458 = load ptr, ptr %52, align 8, !tbaa !54
  store i64 %456, ptr %458, align 8, !tbaa !16
  %459 = icmp ult i64 %455, %456
  %460 = zext i1 %459 to i32
  %461 = sext i32 %460 to i64
  %462 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 8
  %463 = load i32, ptr %462, align 4, !tbaa !32
  %464 = trunc i32 %463 to i8
  %465 = call zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %464, i32 noundef 6)
  %466 = zext i8 %465 to i32
  %467 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  %468 = getelementptr inbounds nuw %struct.S0, ptr %467, i32 0, i32 0
  %469 = load i32, ptr %468, align 8, !tbaa !25
  %470 = load i32, ptr %7, align 4, !tbaa !9
  %471 = or i32 %469, %470
  %472 = zext i32 %471 to i64
  %473 = icmp ugt i64 1, %472
  %474 = zext i1 %473 to i32
  %475 = trunc i32 %474 to i16
  %476 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %475, i32 noundef 15)
  %477 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %476, i16 noundef signext 27069)
  %478 = sext i16 %477 to i32
  %479 = load i32, ptr @g_63, align 4, !tbaa !9
  %480 = icmp sge i32 %478, %479
  %481 = zext i1 %480 to i32
  %482 = call i32 @safe_add_func_int32_t_s_s(i32 noundef %466, i32 noundef %481)
  %483 = load i32, ptr %24, align 4, !tbaa !9
  %484 = icmp ult i32 %482, %483
  %485 = zext i1 %484 to i32
  %486 = load i64, ptr %5, align 8, !tbaa !16
  %487 = icmp ne i64 %486, 0
  br i1 %487, label %488, label %489

488:                                              ; preds = %426
  br label %489

489:                                              ; preds = %488, %426
  %490 = phi i1 [ false, %426 ], [ true, %488 ]
  %491 = zext i1 %490 to i32
  %492 = sext i32 %491 to i64
  %493 = and i64 %492, 0
  %494 = xor i64 %461, %493
  %495 = getelementptr inbounds nuw %struct.S0, ptr %46, i32 0, i32 0
  %496 = load i32, ptr %495, align 1, !tbaa !38
  %497 = zext i32 %496 to i64
  %498 = icmp ne i64 %494, %497
  %499 = zext i1 %498 to i32
  %500 = load i32, ptr %7, align 4, !tbaa !9
  %501 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %446, i32 noundef %500)
  %502 = trunc i16 %501 to i8
  %503 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), align 8, !tbaa !30
  %504 = trunc i16 %503 to i8
  %505 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %502, i8 noundef signext %504)
  %506 = sext i8 %505 to i32
  %507 = load i32, ptr %7, align 4, !tbaa !9
  %508 = icmp sle i32 %506, %507
  %509 = zext i1 %508 to i32
  %510 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %444, i32 noundef %509)
  %511 = load i32, ptr %7, align 4, !tbaa !9
  %512 = trunc i32 %511 to i16
  %513 = load i32, ptr %53, align 4, !tbaa !9
  %514 = trunc i32 %513 to i16
  %515 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %512, i16 noundef signext %514)
  %516 = sext i16 %515 to i64
  %517 = load i32, ptr %7, align 4, !tbaa !9
  %518 = sext i32 %517 to i64
  %519 = call i64 @safe_div_func_int64_t_s_s(i64 noundef %516, i64 noundef %518)
  %520 = trunc i64 %519 to i8
  store i8 %520, ptr @g_130, align 1, !tbaa !37
  %521 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 36), align 4, !tbaa !32
  %522 = icmp ne i32 %521, 0
  br i1 %522, label %523, label %524

523:                                              ; preds = %489
  store i32 14, ptr %54, align 4
  br label %525

524:                                              ; preds = %489
  store i32 0, ptr %54, align 4
  br label %525

525:                                              ; preds = %524, %523
  call void @llvm.lifetime.end.p0(ptr %53) #5
  call void @llvm.lifetime.end.p0(ptr %52) #5
  call void @llvm.lifetime.end.p0(ptr %51) #5
  call void @llvm.lifetime.end.p0(ptr %50) #5
  call void @llvm.lifetime.end.p0(ptr %49) #5
  call void @llvm.lifetime.end.p0(ptr %48) #5
  %526 = load i32, ptr %54, align 4
  switch i32 %526, label %2343 [
    i32 0, label %527
    i32 14, label %531
  ]

527:                                              ; preds = %525
  br label %528

528:                                              ; preds = %527
  %529 = load i32, ptr @g_91, align 4, !tbaa !9
  %530 = add i32 %529, 1
  store i32 %530, ptr @g_91, align 4, !tbaa !9
  br label %423, !llvm.loop !104

531:                                              ; preds = %525, %423
  call void @llvm.lifetime.end.p0(ptr %47) #5
  call void @llvm.lifetime.end.p0(ptr %46) #5
  call void @llvm.lifetime.end.p0(ptr %45) #5
  call void @llvm.lifetime.end.p0(ptr %44) #5
  br label %2332

532:                                              ; preds = %407, %301
  call void @llvm.lifetime.start.p0(ptr %55) #5
  store i16 1, ptr %55, align 2, !tbaa !18
  call void @llvm.lifetime.start.p0(ptr %56) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %56, ptr align 1 @__const.func_39.l_140, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %57) #5
  call void @llvm.lifetime.start.p0(ptr %58) #5
  store i32 300003608, ptr %58, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %59) #5
  store ptr %22, ptr %59, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %60) #5
  call void @llvm.lifetime.start.p0(ptr %61) #5
  store i32 436456882, ptr %61, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %62) #5
  store i16 28852, ptr %62, align 2, !tbaa !18
  call void @llvm.lifetime.start.p0(ptr %63) #5
  store i32 1889578894, ptr %63, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %64) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 4), ptr %64, align 8, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %65) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %65, ptr align 16 @__const.func_39.l_463, i64 560, i1 false)
  call void @llvm.lifetime.start.p0(ptr %66) #5
  call void @llvm.lifetime.start.p0(ptr %67) #5
  call void @llvm.lifetime.start.p0(ptr %68) #5
  store i32 0, ptr %66, align 4, !tbaa !9
  br label %533

533:                                              ; preds = %551, %532
  %534 = load i32, ptr %66, align 4, !tbaa !9
  %535 = icmp slt i32 %534, 2
  br i1 %535, label %536, label %554

536:                                              ; preds = %533
  store i32 0, ptr %67, align 4, !tbaa !9
  br label %537

537:                                              ; preds = %547, %536
  %538 = load i32, ptr %67, align 4, !tbaa !9
  %539 = icmp slt i32 %538, 1
  br i1 %539, label %540, label %550

540:                                              ; preds = %537
  %541 = load i32, ptr %66, align 4, !tbaa !9
  %542 = sext i32 %541 to i64
  %543 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 %542
  %544 = load i32, ptr %67, align 4, !tbaa !9
  %545 = sext i32 %544 to i64
  %546 = getelementptr inbounds [1 x i32], ptr %543, i64 0, i64 %545
  store i32 -3, ptr %546, align 4, !tbaa !9
  br label %547

547:                                              ; preds = %540
  %548 = load i32, ptr %67, align 4, !tbaa !9
  %549 = add nsw i32 %548, 1
  store i32 %549, ptr %67, align 4, !tbaa !9
  br label %537, !llvm.loop !105

550:                                              ; preds = %537
  br label %551

551:                                              ; preds = %550
  %552 = load i32, ptr %66, align 4, !tbaa !9
  %553 = add nsw i32 %552, 1
  store i32 %553, ptr %66, align 4, !tbaa !9
  br label %533, !llvm.loop !106

554:                                              ; preds = %533
  store i32 0, ptr %66, align 4, !tbaa !9
  br label %555

555:                                              ; preds = %573, %554
  %556 = load i32, ptr %66, align 4, !tbaa !9
  %557 = icmp slt i32 %556, 3
  br i1 %557, label %558, label %576

558:                                              ; preds = %555
  store i32 0, ptr %67, align 4, !tbaa !9
  br label %559

559:                                              ; preds = %569, %558
  %560 = load i32, ptr %67, align 4, !tbaa !9
  %561 = icmp slt i32 %560, 1
  br i1 %561, label %562, label %572

562:                                              ; preds = %559
  %563 = load i32, ptr %66, align 4, !tbaa !9
  %564 = sext i32 %563 to i64
  %565 = getelementptr inbounds [3 x [1 x i8]], ptr %60, i64 0, i64 %564
  %566 = load i32, ptr %67, align 4, !tbaa !9
  %567 = sext i32 %566 to i64
  %568 = getelementptr inbounds [1 x i8], ptr %565, i64 0, i64 %567
  store i8 98, ptr %568, align 1, !tbaa !37
  br label %569

569:                                              ; preds = %562
  %570 = load i32, ptr %67, align 4, !tbaa !9
  %571 = add nsw i32 %570, 1
  store i32 %571, ptr %67, align 4, !tbaa !9
  br label %559, !llvm.loop !107

572:                                              ; preds = %559
  br label %573

573:                                              ; preds = %572
  %574 = load i32, ptr %66, align 4, !tbaa !9
  %575 = add nsw i32 %574, 1
  store i32 %575, ptr %66, align 4, !tbaa !9
  br label %555, !llvm.loop !108

576:                                              ; preds = %555
  %577 = load i64, ptr @g_77, align 8, !tbaa !22
  %578 = icmp ne i64 %577, 0
  br i1 %578, label %582, label %579

579:                                              ; preds = %576
  %580 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 20), align 4, !tbaa !28
  %581 = icmp ne i32 %580, 0
  br i1 %581, label %582, label %2020

582:                                              ; preds = %579, %576
  call void @llvm.lifetime.start.p0(ptr %69) #5
  store ptr %20, ptr %69, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %70) #5
  store i32 -3, ptr %70, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %71) #5
  store i32 1, ptr %71, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %72) #5
  store i32 0, ptr %72, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %73) #5
  store i32 2033764057, ptr %73, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %74) #5
  store i32 -8, ptr %74, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %75) #5
  store i32 -910750189, ptr %75, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %76) #5
  store i32 -1, ptr %76, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %77) #5
  store i32 -844458792, ptr %77, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %78) #5
  store i32 972538075, ptr %78, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %79) #5
  store i32 -1, ptr %79, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %80) #5
  store i32 1, ptr %80, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %81) #5
  store i32 0, ptr %81, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %82) #5
  store i32 1729319255, ptr %82, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %83) #5
  call void @llvm.lifetime.start.p0(ptr %84) #5
  store ptr %21, ptr %84, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %85) #5
  store ptr @g_144, ptr %85, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %86) #5
  store i32 715843866, ptr %86, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %87) #5
  store i8 6, ptr %87, align 1, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %88) #5
  store i64 -1814633581801954926, ptr %88, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %89) #5
  store i64 -1, ptr %89, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %90) #5
  store i32 0, ptr %90, align 4, !tbaa !9
  br label %583

583:                                              ; preds = %590, %582
  %584 = load i32, ptr %90, align 4, !tbaa !9
  %585 = icmp slt i32 %584, 8
  br i1 %585, label %586, label %593

586:                                              ; preds = %583
  %587 = load i32, ptr %90, align 4, !tbaa !9
  %588 = sext i32 %587 to i64
  %589 = getelementptr inbounds [8 x i32], ptr %83, i64 0, i64 %588
  store i32 1670010612, ptr %589, align 4, !tbaa !9
  br label %590

590:                                              ; preds = %586
  %591 = load i32, ptr %90, align 4, !tbaa !9
  %592 = add nsw i32 %591, 1
  store i32 %592, ptr %90, align 4, !tbaa !9
  br label %583, !llvm.loop !109

593:                                              ; preds = %583
  store i32 0, ptr %20, align 4, !tbaa !9
  br label %594

594:                                              ; preds = %940, %593
  %595 = load i32, ptr %20, align 4, !tbaa !9
  %596 = icmp ne i32 %595, 29
  br i1 %596, label %597, label %945

597:                                              ; preds = %594
  call void @llvm.lifetime.start.p0(ptr %91) #5
  store ptr null, ptr %91, align 8, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %92) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %92, ptr align 8 @constinit.69, i64 24, i1 false), !tbaa.struct !110
  %598 = getelementptr inbounds [3 x ptr], ptr %92, i64 1
  store ptr @g_77, ptr %598, align 8, !tbaa !54
  %599 = getelementptr inbounds ptr, ptr %598, i64 1
  %600 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %601 = getelementptr inbounds nuw %struct.S1, ptr %600, i32 0, i32 0
  store ptr %601, ptr %599, align 8, !tbaa !54
  %602 = getelementptr inbounds ptr, ptr %598, i64 2
  store ptr null, ptr %602, align 8, !tbaa !54
  %603 = getelementptr inbounds [3 x ptr], ptr %92, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %603, align 8, !tbaa !54
  %604 = getelementptr inbounds ptr, ptr %603, i64 1
  %605 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %605, ptr %604, align 8, !tbaa !54
  %606 = getelementptr inbounds ptr, ptr %603, i64 2
  %607 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %607, ptr %606, align 8, !tbaa !54
  %608 = getelementptr inbounds [3 x ptr], ptr %92, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %608, align 8, !tbaa !54
  %609 = getelementptr inbounds ptr, ptr %608, i64 1
  %610 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %611 = getelementptr inbounds nuw %struct.S1, ptr %610, i32 0, i32 5
  store ptr %611, ptr %609, align 8, !tbaa !54
  %612 = getelementptr inbounds ptr, ptr %608, i64 2
  store ptr null, ptr %612, align 8, !tbaa !54
  %613 = getelementptr inbounds [3 x ptr], ptr %92, i64 4
  %614 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %614, ptr %613, align 8, !tbaa !54
  %615 = getelementptr inbounds ptr, ptr %613, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %615, align 8, !tbaa !54
  %616 = getelementptr inbounds ptr, ptr %613, i64 2
  %617 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %617, ptr %616, align 8, !tbaa !54
  %618 = getelementptr inbounds [3 x ptr], ptr %92, i64 5
  %619 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %619, ptr %618, align 8, !tbaa !54
  %620 = getelementptr inbounds ptr, ptr %618, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %620, align 8, !tbaa !54
  %621 = getelementptr inbounds ptr, ptr %618, i64 2
  store ptr null, ptr %621, align 8, !tbaa !54
  %622 = getelementptr inbounds [6 x [3 x ptr]], ptr %92, i64 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %622, ptr align 8 @constinit.70, i64 24, i1 false), !tbaa.struct !110
  %623 = getelementptr inbounds [3 x ptr], ptr %622, i64 1
  %624 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %624, ptr %623, align 8, !tbaa !54
  %625 = getelementptr inbounds ptr, ptr %623, i64 1
  %626 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %627 = getelementptr inbounds nuw %struct.S1, ptr %626, i32 0, i32 5
  store ptr %627, ptr %625, align 8, !tbaa !54
  %628 = getelementptr inbounds ptr, ptr %623, i64 2
  %629 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %630 = getelementptr inbounds nuw %struct.S1, ptr %629, i32 0, i32 0
  store ptr %630, ptr %628, align 8, !tbaa !54
  %631 = getelementptr inbounds [3 x ptr], ptr %622, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %631, align 8, !tbaa !54
  %632 = getelementptr inbounds ptr, ptr %631, i64 1
  %633 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %633, ptr %632, align 8, !tbaa !54
  %634 = getelementptr inbounds ptr, ptr %631, i64 2
  %635 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %635, ptr %634, align 8, !tbaa !54
  %636 = getelementptr inbounds [3 x ptr], ptr %622, i64 3
  %637 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %637, ptr %636, align 8, !tbaa !54
  %638 = getelementptr inbounds ptr, ptr %636, i64 1
  %639 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %640 = getelementptr inbounds nuw %struct.S1, ptr %639, i32 0, i32 5
  store ptr %640, ptr %638, align 8, !tbaa !54
  %641 = getelementptr inbounds ptr, ptr %636, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %641, align 8, !tbaa !54
  %642 = getelementptr inbounds [3 x ptr], ptr %622, i64 4
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %642, align 8, !tbaa !54
  %643 = getelementptr inbounds ptr, ptr %642, i64 1
  %644 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %645 = getelementptr inbounds nuw %struct.S1, ptr %644, i32 0, i32 0
  store ptr %645, ptr %643, align 8, !tbaa !54
  %646 = getelementptr inbounds ptr, ptr %642, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %646, align 8, !tbaa !54
  %647 = getelementptr inbounds [3 x ptr], ptr %622, i64 5
  %648 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %648, ptr %647, align 8, !tbaa !54
  %649 = getelementptr inbounds ptr, ptr %647, i64 1
  store ptr null, ptr %649, align 8, !tbaa !54
  %650 = getelementptr inbounds ptr, ptr %647, i64 2
  %651 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %651, ptr %650, align 8, !tbaa !54
  %652 = getelementptr inbounds [6 x [3 x ptr]], ptr %92, i64 2
  %653 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %653, ptr %652, align 8, !tbaa !54
  %654 = getelementptr inbounds ptr, ptr %652, i64 1
  store ptr @g_77, ptr %654, align 8, !tbaa !54
  %655 = getelementptr inbounds ptr, ptr %652, i64 2
  store ptr null, ptr %655, align 8, !tbaa !54
  %656 = getelementptr inbounds [3 x ptr], ptr %652, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %656, align 8, !tbaa !54
  %657 = getelementptr inbounds ptr, ptr %656, i64 1
  store ptr null, ptr %657, align 8, !tbaa !54
  %658 = getelementptr inbounds ptr, ptr %656, i64 2
  %659 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %659, ptr %658, align 8, !tbaa !54
  %660 = getelementptr inbounds [3 x ptr], ptr %652, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %660, align 8, !tbaa !54
  %661 = getelementptr inbounds ptr, ptr %660, i64 1
  %662 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %663 = getelementptr inbounds nuw %struct.S1, ptr %662, i32 0, i32 0
  store ptr %663, ptr %661, align 8, !tbaa !54
  %664 = getelementptr inbounds ptr, ptr %660, i64 2
  %665 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %666 = getelementptr inbounds nuw %struct.S1, ptr %665, i32 0, i32 5
  store ptr %666, ptr %664, align 8, !tbaa !54
  %667 = getelementptr inbounds [3 x ptr], ptr %652, i64 3
  store ptr @g_77, ptr %667, align 8, !tbaa !54
  %668 = getelementptr inbounds ptr, ptr %667, i64 1
  %669 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %670 = getelementptr inbounds nuw %struct.S1, ptr %669, i32 0, i32 5
  store ptr %670, ptr %668, align 8, !tbaa !54
  %671 = getelementptr inbounds ptr, ptr %667, i64 2
  store ptr null, ptr %671, align 8, !tbaa !54
  %672 = getelementptr inbounds [3 x ptr], ptr %652, i64 4
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %672, align 8, !tbaa !54
  %673 = getelementptr inbounds ptr, ptr %672, i64 1
  %674 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %674, ptr %673, align 8, !tbaa !54
  %675 = getelementptr inbounds ptr, ptr %672, i64 2
  %676 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %677 = getelementptr inbounds nuw %struct.S1, ptr %676, i32 0, i32 0
  store ptr %677, ptr %675, align 8, !tbaa !54
  %678 = getelementptr inbounds [3 x ptr], ptr %652, i64 5
  store ptr null, ptr %678, align 8, !tbaa !54
  %679 = getelementptr inbounds ptr, ptr %678, i64 1
  %680 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %681 = getelementptr inbounds nuw %struct.S1, ptr %680, i32 0, i32 5
  store ptr %681, ptr %679, align 8, !tbaa !54
  %682 = getelementptr inbounds ptr, ptr %678, i64 2
  store ptr null, ptr %682, align 8, !tbaa !54
  %683 = getelementptr inbounds [6 x [3 x ptr]], ptr %92, i64 3
  %684 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %684, ptr %683, align 8, !tbaa !54
  %685 = getelementptr inbounds ptr, ptr %683, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %685, align 8, !tbaa !54
  %686 = getelementptr inbounds ptr, ptr %683, i64 2
  %687 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %688 = getelementptr inbounds nuw %struct.S1, ptr %687, i32 0, i32 5
  store ptr %688, ptr %686, align 8, !tbaa !54
  %689 = getelementptr inbounds [3 x ptr], ptr %683, i64 1
  store ptr @g_77, ptr %689, align 8, !tbaa !54
  %690 = getelementptr inbounds ptr, ptr %689, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %690, align 8, !tbaa !54
  %691 = getelementptr inbounds ptr, ptr %689, i64 2
  %692 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %692, ptr %691, align 8, !tbaa !54
  %693 = getelementptr inbounds [3 x ptr], ptr %683, i64 2
  %694 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %694, ptr %693, align 8, !tbaa !54
  %695 = getelementptr inbounds ptr, ptr %693, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %695, align 8, !tbaa !54
  %696 = getelementptr inbounds ptr, ptr %693, i64 2
  store ptr null, ptr %696, align 8, !tbaa !54
  %697 = getelementptr inbounds [3 x ptr], ptr %683, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %697, align 8, !tbaa !54
  %698 = getelementptr inbounds ptr, ptr %697, i64 1
  %699 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %700 = getelementptr inbounds nuw %struct.S1, ptr %699, i32 0, i32 0
  store ptr %700, ptr %698, align 8, !tbaa !54
  %701 = getelementptr inbounds ptr, ptr %697, i64 2
  store ptr null, ptr %701, align 8, !tbaa !54
  %702 = getelementptr inbounds [3 x ptr], ptr %683, i64 4
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %702, align 8, !tbaa !54
  %703 = getelementptr inbounds ptr, ptr %702, i64 1
  %704 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %705 = getelementptr inbounds nuw %struct.S1, ptr %704, i32 0, i32 5
  store ptr %705, ptr %703, align 8, !tbaa !54
  %706 = getelementptr inbounds ptr, ptr %702, i64 2
  store ptr @g_77, ptr %706, align 8, !tbaa !54
  %707 = getelementptr inbounds [3 x ptr], ptr %683, i64 5
  store ptr null, ptr %707, align 8, !tbaa !54
  %708 = getelementptr inbounds ptr, ptr %707, i64 1
  %709 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %710 = getelementptr inbounds nuw %struct.S1, ptr %709, i32 0, i32 5
  store ptr %710, ptr %708, align 8, !tbaa !54
  %711 = getelementptr inbounds ptr, ptr %707, i64 2
  %712 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %712, ptr %711, align 8, !tbaa !54
  %713 = getelementptr inbounds [6 x [3 x ptr]], ptr %92, i64 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %713, ptr align 8 @constinit.71, i64 24, i1 false), !tbaa.struct !110
  %714 = getelementptr inbounds [3 x ptr], ptr %713, i64 1
  store ptr null, ptr %714, align 8, !tbaa !54
  %715 = getelementptr inbounds ptr, ptr %714, i64 1
  %716 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %717 = getelementptr inbounds nuw %struct.S1, ptr %716, i32 0, i32 5
  store ptr %717, ptr %715, align 8, !tbaa !54
  %718 = getelementptr inbounds ptr, ptr %714, i64 2
  store ptr @g_77, ptr %718, align 8, !tbaa !54
  %719 = getelementptr inbounds [3 x ptr], ptr %713, i64 2
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %719, ptr align 8 @constinit.72, i64 24, i1 false), !tbaa.struct !110
  %720 = getelementptr inbounds [3 x ptr], ptr %713, i64 3
  %721 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %721, ptr %720, align 8, !tbaa !54
  %722 = getelementptr inbounds ptr, ptr %720, i64 1
  %723 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %724 = getelementptr inbounds nuw %struct.S1, ptr %723, i32 0, i32 5
  store ptr %724, ptr %722, align 8, !tbaa !54
  %725 = getelementptr inbounds ptr, ptr %720, i64 2
  %726 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %727 = getelementptr inbounds nuw %struct.S1, ptr %726, i32 0, i32 0
  store ptr %727, ptr %725, align 8, !tbaa !54
  %728 = getelementptr inbounds [3 x ptr], ptr %713, i64 4
  %729 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %729, ptr %728, align 8, !tbaa !54
  %730 = getelementptr inbounds ptr, ptr %728, i64 1
  %731 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %732 = getelementptr inbounds nuw %struct.S1, ptr %731, i32 0, i32 5
  store ptr %732, ptr %730, align 8, !tbaa !54
  %733 = getelementptr inbounds ptr, ptr %728, i64 2
  %734 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %735 = getelementptr inbounds nuw %struct.S1, ptr %734, i32 0, i32 0
  store ptr %735, ptr %733, align 8, !tbaa !54
  %736 = getelementptr inbounds [3 x ptr], ptr %713, i64 5
  %737 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %737, ptr %736, align 8, !tbaa !54
  %738 = getelementptr inbounds ptr, ptr %736, i64 1
  %739 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %740 = getelementptr inbounds nuw %struct.S1, ptr %739, i32 0, i32 0
  store ptr %740, ptr %738, align 8, !tbaa !54
  %741 = getelementptr inbounds ptr, ptr %736, i64 2
  %742 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %742, ptr %741, align 8, !tbaa !54
  %743 = getelementptr inbounds [6 x [3 x ptr]], ptr %92, i64 5
  %744 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %745 = getelementptr inbounds nuw %struct.S1, ptr %744, i32 0, i32 0
  store ptr %745, ptr %743, align 8, !tbaa !54
  %746 = getelementptr inbounds ptr, ptr %743, i64 1
  %747 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %747, ptr %746, align 8, !tbaa !54
  %748 = getelementptr inbounds ptr, ptr %743, i64 2
  %749 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %750 = getelementptr inbounds nuw %struct.S1, ptr %749, i32 0, i32 0
  store ptr %750, ptr %748, align 8, !tbaa !54
  %751 = getelementptr inbounds [3 x ptr], ptr %743, i64 1
  store ptr null, ptr %751, align 8, !tbaa !54
  %752 = getelementptr inbounds ptr, ptr %751, i64 1
  %753 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %754 = getelementptr inbounds nuw %struct.S1, ptr %753, i32 0, i32 5
  store ptr %754, ptr %752, align 8, !tbaa !54
  %755 = getelementptr inbounds ptr, ptr %751, i64 2
  %756 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %757 = getelementptr inbounds nuw %struct.S1, ptr %756, i32 0, i32 0
  store ptr %757, ptr %755, align 8, !tbaa !54
  %758 = getelementptr inbounds [3 x ptr], ptr %743, i64 2
  %759 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %759, ptr %758, align 8, !tbaa !54
  %760 = getelementptr inbounds ptr, ptr %758, i64 1
  %761 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %761, ptr %760, align 8, !tbaa !54
  %762 = getelementptr inbounds ptr, ptr %758, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %762, align 8, !tbaa !54
  %763 = getelementptr inbounds [3 x ptr], ptr %743, i64 3
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %763, ptr align 8 @constinit.73, i64 24, i1 false), !tbaa.struct !110
  %764 = getelementptr inbounds [3 x ptr], ptr %743, i64 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %764, ptr align 8 @constinit.74, i64 24, i1 false), !tbaa.struct !110
  %765 = getelementptr inbounds [3 x ptr], ptr %743, i64 5
  store ptr null, ptr %765, align 8, !tbaa !54
  %766 = getelementptr inbounds ptr, ptr %765, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %766, align 8, !tbaa !54
  %767 = getelementptr inbounds ptr, ptr %765, i64 2
  %768 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %768, ptr %767, align 8, !tbaa !54
  %769 = getelementptr inbounds [6 x [3 x ptr]], ptr %92, i64 6
  %770 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %770, ptr %769, align 8, !tbaa !54
  %771 = getelementptr inbounds ptr, ptr %769, i64 1
  %772 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %772, ptr %771, align 8, !tbaa !54
  %773 = getelementptr inbounds ptr, ptr %769, i64 2
  store ptr @g_77, ptr %773, align 8, !tbaa !54
  %774 = getelementptr inbounds [3 x ptr], ptr %769, i64 1
  store ptr null, ptr %774, align 8, !tbaa !54
  %775 = getelementptr inbounds ptr, ptr %774, i64 1
  %776 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %777 = getelementptr inbounds nuw %struct.S1, ptr %776, i32 0, i32 0
  store ptr %777, ptr %775, align 8, !tbaa !54
  %778 = getelementptr inbounds ptr, ptr %774, i64 2
  store ptr null, ptr %778, align 8, !tbaa !54
  %779 = getelementptr inbounds [3 x ptr], ptr %769, i64 2
  %780 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %781 = getelementptr inbounds nuw %struct.S1, ptr %780, i32 0, i32 0
  store ptr %781, ptr %779, align 8, !tbaa !54
  %782 = getelementptr inbounds ptr, ptr %779, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %782, align 8, !tbaa !54
  %783 = getelementptr inbounds ptr, ptr %779, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %783, align 8, !tbaa !54
  %784 = getelementptr inbounds [3 x ptr], ptr %769, i64 3
  %785 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  store ptr %785, ptr %784, align 8, !tbaa !54
  %786 = getelementptr inbounds ptr, ptr %784, i64 1
  %787 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %788 = getelementptr inbounds nuw %struct.S1, ptr %787, i32 0, i32 0
  store ptr %788, ptr %786, align 8, !tbaa !54
  %789 = getelementptr inbounds ptr, ptr %784, i64 2
  store ptr @g_77, ptr %789, align 8, !tbaa !54
  %790 = getelementptr inbounds [3 x ptr], ptr %769, i64 4
  %791 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %791, ptr %790, align 8, !tbaa !54
  %792 = getelementptr inbounds ptr, ptr %790, i64 1
  %793 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %793, ptr %792, align 8, !tbaa !54
  %794 = getelementptr inbounds ptr, ptr %790, i64 2
  store ptr null, ptr %794, align 8, !tbaa !54
  %795 = getelementptr inbounds [3 x ptr], ptr %769, i64 5
  %796 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store ptr %796, ptr %795, align 8, !tbaa !54
  %797 = getelementptr inbounds ptr, ptr %795, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), ptr %797, align 8, !tbaa !54
  %798 = getelementptr inbounds ptr, ptr %795, i64 2
  store ptr null, ptr %798, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %93) #5
  %799 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 2
  %800 = getelementptr inbounds [6 x ptr], ptr %799, i64 0, i64 3
  store ptr %800, ptr %93, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %94) #5
  store ptr @g_144, ptr %94, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %95) #5
  call void @llvm.lifetime.start.p0(ptr %96) #5
  call void @llvm.lifetime.start.p0(ptr %97) #5
  %801 = load i32, ptr @g_91, align 4, !tbaa !9
  %802 = icmp ne i32 %801, 0
  br i1 %802, label %803, label %807

803:                                              ; preds = %597
  %804 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 12), align 4, !tbaa !9
  %805 = load i32, ptr @g_63, align 4, !tbaa !9
  %806 = icmp ugt i32 %804, %805
  br label %807

807:                                              ; preds = %803, %597
  %808 = phi i1 [ false, %597 ], [ %806, %803 ]
  %809 = zext i1 %808 to i32
  %810 = sext i32 %809 to i64
  %811 = load i64, ptr %5, align 8, !tbaa !16
  %812 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 2), align 2, !tbaa !18
  %813 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %814 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 2), align 2, !tbaa !18
  %815 = sext i16 %814 to i32
  %816 = load i16, ptr %55, align 2, !tbaa !18
  %817 = zext i16 %816 to i32
  %818 = icmp slt i32 %815, %817
  %819 = zext i1 %818 to i32
  %820 = sext i32 %819 to i64
  %821 = icmp slt i64 0, %820
  %822 = zext i1 %821 to i32
  %823 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 36), align 4, !tbaa !32
  %824 = icmp uge i32 %822, %823
  %825 = zext i1 %824 to i32
  %826 = sext i32 %825 to i64
  %827 = and i64 %811, %826
  %828 = icmp sgt i64 %810, %827
  %829 = zext i1 %828 to i32
  %830 = sext i32 %829 to i64
  %831 = icmp sle i64 %830, 1568217618
  %832 = zext i1 %831 to i32
  %833 = getelementptr inbounds [9 x i32], ptr %10, i64 0, i64 7
  store i32 %832, ptr %833, align 4, !tbaa !9
  %834 = load ptr, ptr %91, align 8, !tbaa !57
  %835 = load ptr, ptr %91, align 8, !tbaa !57
  %836 = icmp eq ptr %834, %835
  %837 = zext i1 %836 to i32
  %838 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext 12666, i32 noundef 7)
  %839 = zext i16 %838 to i32
  %840 = icmp sle i32 %837, %839
  %841 = zext i1 %840 to i32
  %842 = trunc i32 %841 to i8
  %843 = call signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext %842, i32 noundef 6)
  %844 = icmp ne i8 %843, 0
  br i1 %844, label %845, label %847

845:                                              ; preds = %807
  call void @llvm.lifetime.start.p0(ptr %98) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %98, align 8, !tbaa !65
  %846 = load ptr, ptr %98, align 8, !tbaa !65
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %846, ptr align 1 %56, i64 4, i1 false), !tbaa.struct !96
  call void @llvm.lifetime.end.p0(ptr %98) #5
  br label %914

847:                                              ; preds = %807
  call void @llvm.lifetime.start.p0(ptr %99) #5
  store ptr %69, ptr %99, align 8, !tbaa !68
  %848 = getelementptr inbounds ptr, ptr %99, i64 1
  store ptr %69, ptr %848, align 8, !tbaa !68
  %849 = getelementptr inbounds ptr, ptr %99, i64 2
  store ptr %69, ptr %849, align 8, !tbaa !68
  %850 = getelementptr inbounds ptr, ptr %99, i64 3
  store ptr %69, ptr %850, align 8, !tbaa !68
  %851 = getelementptr inbounds ptr, ptr %99, i64 4
  store ptr %69, ptr %851, align 8, !tbaa !68
  %852 = getelementptr inbounds ptr, ptr %99, i64 5
  store ptr %69, ptr %852, align 8, !tbaa !68
  %853 = getelementptr inbounds ptr, ptr %99, i64 6
  store ptr %69, ptr %853, align 8, !tbaa !68
  %854 = getelementptr inbounds [7 x ptr], ptr %99, i64 1
  %855 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %856 = getelementptr inbounds [6 x ptr], ptr %855, i64 0, i64 4
  store ptr %856, ptr %854, align 8, !tbaa !68
  %857 = getelementptr inbounds ptr, ptr %854, i64 1
  %858 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 5
  %859 = getelementptr inbounds [6 x ptr], ptr %858, i64 0, i64 4
  store ptr %859, ptr %857, align 8, !tbaa !68
  %860 = getelementptr inbounds ptr, ptr %854, i64 2
  %861 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %862 = getelementptr inbounds [6 x ptr], ptr %861, i64 0, i64 4
  store ptr %862, ptr %860, align 8, !tbaa !68
  %863 = getelementptr inbounds ptr, ptr %854, i64 3
  %864 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %865 = getelementptr inbounds [6 x ptr], ptr %864, i64 0, i64 4
  store ptr %865, ptr %863, align 8, !tbaa !68
  %866 = getelementptr inbounds ptr, ptr %854, i64 4
  store ptr null, ptr %866, align 8, !tbaa !68
  %867 = getelementptr inbounds ptr, ptr %854, i64 5
  %868 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %869 = getelementptr inbounds [6 x ptr], ptr %868, i64 0, i64 4
  store ptr %869, ptr %867, align 8, !tbaa !68
  %870 = getelementptr inbounds ptr, ptr %854, i64 6
  %871 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %872 = getelementptr inbounds [6 x ptr], ptr %871, i64 0, i64 4
  store ptr %872, ptr %870, align 8, !tbaa !68
  %873 = getelementptr inbounds [7 x ptr], ptr %99, i64 2
  store ptr %69, ptr %873, align 8, !tbaa !68
  %874 = getelementptr inbounds ptr, ptr %873, i64 1
  store ptr %69, ptr %874, align 8, !tbaa !68
  %875 = getelementptr inbounds ptr, ptr %873, i64 2
  %876 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %877 = getelementptr inbounds [6 x ptr], ptr %876, i64 0, i64 4
  store ptr %877, ptr %875, align 8, !tbaa !68
  %878 = getelementptr inbounds ptr, ptr %873, i64 3
  store ptr %69, ptr %878, align 8, !tbaa !68
  %879 = getelementptr inbounds ptr, ptr %873, i64 4
  store ptr %69, ptr %879, align 8, !tbaa !68
  %880 = getelementptr inbounds ptr, ptr %873, i64 5
  %881 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %882 = getelementptr inbounds [6 x ptr], ptr %881, i64 0, i64 4
  store ptr %882, ptr %880, align 8, !tbaa !68
  %883 = getelementptr inbounds ptr, ptr %873, i64 6
  store ptr %69, ptr %883, align 8, !tbaa !68
  %884 = getelementptr inbounds [7 x ptr], ptr %99, i64 3
  store ptr null, ptr %884, align 8, !tbaa !68
  %885 = getelementptr inbounds ptr, ptr %884, i64 1
  %886 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %887 = getelementptr inbounds [6 x ptr], ptr %886, i64 0, i64 4
  store ptr %887, ptr %885, align 8, !tbaa !68
  %888 = getelementptr inbounds ptr, ptr %884, i64 2
  %889 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %890 = getelementptr inbounds [6 x ptr], ptr %889, i64 0, i64 4
  store ptr %890, ptr %888, align 8, !tbaa !68
  %891 = getelementptr inbounds ptr, ptr %884, i64 3
  %892 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 5
  %893 = getelementptr inbounds [6 x ptr], ptr %892, i64 0, i64 4
  store ptr %893, ptr %891, align 8, !tbaa !68
  %894 = getelementptr inbounds ptr, ptr %884, i64 4
  %895 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %896 = getelementptr inbounds [6 x ptr], ptr %895, i64 0, i64 4
  store ptr %896, ptr %894, align 8, !tbaa !68
  %897 = getelementptr inbounds ptr, ptr %884, i64 5
  %898 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %899 = getelementptr inbounds [6 x ptr], ptr %898, i64 0, i64 4
  store ptr %899, ptr %897, align 8, !tbaa !68
  %900 = getelementptr inbounds ptr, ptr %884, i64 6
  store ptr null, ptr %900, align 8, !tbaa !68
  %901 = getelementptr inbounds [7 x ptr], ptr %99, i64 4
  store ptr %69, ptr %901, align 8, !tbaa !68
  %902 = getelementptr inbounds ptr, ptr %901, i64 1
  store ptr %69, ptr %902, align 8, !tbaa !68
  %903 = getelementptr inbounds ptr, ptr %901, i64 2
  store ptr %69, ptr %903, align 8, !tbaa !68
  %904 = getelementptr inbounds ptr, ptr %901, i64 3
  store ptr %69, ptr %904, align 8, !tbaa !68
  %905 = getelementptr inbounds ptr, ptr %901, i64 4
  store ptr %69, ptr %905, align 8, !tbaa !68
  %906 = getelementptr inbounds ptr, ptr %901, i64 5
  store ptr %69, ptr %906, align 8, !tbaa !68
  %907 = getelementptr inbounds ptr, ptr %901, i64 6
  store ptr %69, ptr %907, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %100) #5
  store ptr @g_77, ptr %100, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %101) #5
  call void @llvm.lifetime.start.p0(ptr %102) #5
  %908 = load ptr, ptr %69, align 8, !tbaa !52
  store ptr %908, ptr @g_144, align 8, !tbaa !52
  %909 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  %910 = load i64, ptr %909, align 8, !tbaa !29
  %911 = load ptr, ptr %100, align 8, !tbaa !54
  store i64 %910, ptr %911, align 8, !tbaa !16
  %912 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), align 8, !tbaa !29
  %913 = or i64 %912, %910
  store i64 %913, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), align 8, !tbaa !29
  call void @llvm.lifetime.end.p0(ptr %102) #5
  call void @llvm.lifetime.end.p0(ptr %101) #5
  call void @llvm.lifetime.end.p0(ptr %100) #5
  call void @llvm.lifetime.end.p0(ptr %99) #5
  br label %914

914:                                              ; preds = %847, %845
  store i8 0, ptr %8, align 1, !tbaa !37
  br label %915

915:                                              ; preds = %932, %914
  %916 = load i8, ptr %8, align 1, !tbaa !37
  %917 = zext i8 %916 to i32
  %918 = icmp eq i32 %917, 55
  br i1 %918, label %919, label %937

919:                                              ; preds = %915
  %920 = load ptr, ptr @g_148, align 8, !tbaa !54
  %921 = getelementptr inbounds [7 x [6 x [3 x ptr]]], ptr %92, i64 0, i64 0
  %922 = getelementptr inbounds [6 x [3 x ptr]], ptr %921, i64 0, i64 4
  %923 = getelementptr inbounds [3 x ptr], ptr %922, i64 0, i64 2
  %924 = load ptr, ptr %923, align 16, !tbaa !54
  %925 = icmp ne ptr %920, %924
  %926 = zext i1 %925 to i32
  %927 = load ptr, ptr @g_150, align 8, !tbaa !65
  %928 = icmp ne ptr %56, %927
  %929 = zext i1 %928 to i32
  %930 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 0
  %931 = getelementptr inbounds [1 x i32], ptr %930, i64 0, i64 0
  store i32 %929, ptr %931, align 4, !tbaa !9
  store i32 1745890745, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 136), align 8, !tbaa !9
  br label %932

932:                                              ; preds = %919
  %933 = load i8, ptr %8, align 1, !tbaa !37
  %934 = zext i8 %933 to i16
  %935 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %934, i16 noundef signext 8)
  %936 = trunc i16 %935 to i8
  store i8 %936, ptr %8, align 1, !tbaa !37
  br label %915, !llvm.loop !111

937:                                              ; preds = %915
  %938 = load ptr, ptr %93, align 8, !tbaa !68
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %938, align 8, !tbaa !52
  %939 = load ptr, ptr %94, align 8, !tbaa !68
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %939, align 8, !tbaa !52
  call void @llvm.lifetime.end.p0(ptr %97) #5
  call void @llvm.lifetime.end.p0(ptr %96) #5
  call void @llvm.lifetime.end.p0(ptr %95) #5
  call void @llvm.lifetime.end.p0(ptr %94) #5
  call void @llvm.lifetime.end.p0(ptr %93) #5
  call void @llvm.lifetime.end.p0(ptr %92) #5
  call void @llvm.lifetime.end.p0(ptr %91) #5
  br label %940

940:                                              ; preds = %937
  %941 = load i32, ptr %20, align 4, !tbaa !9
  %942 = trunc i32 %941 to i16
  %943 = call zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext %942, i16 noundef zeroext 1)
  %944 = zext i16 %943 to i32
  store i32 %944, ptr %20, align 4, !tbaa !9
  br label %594, !llvm.loop !112

945:                                              ; preds = %594
  %946 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_61, i64 4), align 2, !tbaa !18
  %947 = zext i16 %946 to i64
  %948 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 12), align 4, !tbaa !9
  %949 = trunc i32 %948 to i16
  %950 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext %949, i32 noundef 1)
  %951 = load i8, ptr @g_130, align 1, !tbaa !37
  %952 = sext i8 %951 to i64
  %953 = icmp eq i64 65526, %952
  %954 = zext i1 %953 to i32
  %955 = load i64, ptr %27, align 8, !tbaa !16
  %956 = add i64 %955, 1
  store i64 %956, ptr %27, align 8, !tbaa !16
  %957 = trunc i64 %956 to i32
  %958 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 2
  %959 = load i32, ptr %958, align 4, !tbaa !26
  %960 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %957, i32 noundef %959)
  %961 = icmp ne i32 %960, 0
  br i1 %961, label %992, label %962

962:                                              ; preds = %945
  %963 = load ptr, ptr %84, align 8, !tbaa !68
  store ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 16), ptr %963, align 8, !tbaa !52
  %964 = load ptr, ptr %69, align 8, !tbaa !52
  %965 = load i32, ptr %964, align 4, !tbaa !9
  %966 = load ptr, ptr %69, align 8, !tbaa !52
  store i32 %965, ptr %966, align 4, !tbaa !9
  %967 = sext i32 %965 to i64
  %968 = load i64, ptr %5, align 8, !tbaa !16
  %969 = xor i64 %968, 3491617037
  %970 = icmp slt i64 %967, %969
  %971 = zext i1 %970 to i32
  %972 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  %973 = getelementptr inbounds nuw %struct.S0, ptr %972, i32 0, i32 0
  %974 = load i32, ptr %973, align 8, !tbaa !25
  %975 = icmp uge i32 %971, %974
  %976 = zext i1 %975 to i32
  %977 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 10), align 2, !tbaa !18
  %978 = sext i16 %977 to i64
  %979 = icmp sge i64 3122355077, %978
  %980 = zext i1 %979 to i32
  %981 = icmp sgt i32 0, %980
  %982 = zext i1 %981 to i32
  %983 = sext i32 %982 to i64
  %984 = icmp ne i64 %983, 1407066697
  %985 = zext i1 %984 to i32
  %986 = load i32, ptr %7, align 4, !tbaa !9
  %987 = and i32 %985, %986
  %988 = trunc i32 %987 to i8
  %989 = call signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext %988, i8 noundef signext -9)
  %990 = sext i8 %989 to i32
  %991 = icmp ne i32 %990, 0
  br label %992

992:                                              ; preds = %962, %945
  %993 = phi i1 [ true, %945 ], [ %991, %962 ]
  %994 = zext i1 %993 to i32
  %995 = icmp sgt i32 %954, %994
  %996 = zext i1 %995 to i32
  %997 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 0
  %998 = getelementptr inbounds [1 x i32], ptr %997, i64 0, i64 0
  store i32 %996, ptr %998, align 4, !tbaa !9
  %999 = load i32, ptr %58, align 4, !tbaa !9
  %1000 = or i32 %999, %996
  store i32 %1000, ptr %58, align 4, !tbaa !9
  %1001 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), align 4, !tbaa !9
  %1002 = xor i32 %1000, %1001
  %1003 = load i64, ptr %5, align 8, !tbaa !16
  %1004 = and i64 0, %1003
  %1005 = icmp ugt i64 %1004, 1
  %1006 = zext i1 %1005 to i32
  %1007 = sext i32 %1006 to i64
  %1008 = call i64 @safe_div_func_int64_t_s_s(i64 noundef %1007, i64 noundef -6693273250385466116)
  %1009 = load i32, ptr %7, align 4, !tbaa !9
  %1010 = sext i32 %1009 to i64
  %1011 = or i64 %1008, %1010
  %1012 = and i64 %947, %1011
  %1013 = icmp ne i64 %1012, 0
  br i1 %1013, label %1014, label %1179

1014:                                             ; preds = %992
  call void @llvm.lifetime.start.p0(ptr %103) #5
  call void @llvm.lifetime.start.p0(ptr %104) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %104, align 8, !tbaa !52
  %1015 = getelementptr inbounds ptr, ptr %104, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %1015, align 8, !tbaa !52
  %1016 = getelementptr inbounds ptr, ptr %104, i64 2
  %1017 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 0
  %1018 = getelementptr inbounds [1 x i32], ptr %1017, i64 0, i64 0
  store ptr %1018, ptr %1016, align 8, !tbaa !52
  %1019 = getelementptr inbounds ptr, ptr %104, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %1019, align 8, !tbaa !52
  %1020 = getelementptr inbounds ptr, ptr %104, i64 4
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %1020, align 8, !tbaa !52
  %1021 = getelementptr inbounds ptr, ptr %104, i64 5
  %1022 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 0
  %1023 = getelementptr inbounds [1 x i32], ptr %1022, i64 0, i64 0
  store ptr %1023, ptr %1021, align 8, !tbaa !52
  %1024 = getelementptr inbounds ptr, ptr %104, i64 6
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %1024, align 8, !tbaa !52
  %1025 = getelementptr inbounds ptr, ptr %104, i64 7
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %1025, align 8, !tbaa !52
  %1026 = getelementptr inbounds ptr, ptr %104, i64 8
  %1027 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 0
  %1028 = getelementptr inbounds [1 x i32], ptr %1027, i64 0, i64 0
  store ptr %1028, ptr %1026, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %105) #5
  store i32 0, ptr %105, align 4, !tbaa !9
  br label %1029

1029:                                             ; preds = %1036, %1014
  %1030 = load i32, ptr %105, align 4, !tbaa !9
  %1031 = icmp slt i32 %1030, 1
  br i1 %1031, label %1032, label %1039

1032:                                             ; preds = %1029
  %1033 = load i32, ptr %105, align 4, !tbaa !9
  %1034 = sext i32 %1033 to i64
  %1035 = getelementptr inbounds [1 x i32], ptr %103, i64 0, i64 %1034
  store i32 -1320349414, ptr %1035, align 4, !tbaa !9
  br label %1036

1036:                                             ; preds = %1032
  %1037 = load i32, ptr %105, align 4, !tbaa !9
  %1038 = add nsw i32 %1037, 1
  store i32 %1038, ptr %105, align 4, !tbaa !9
  br label %1029, !llvm.loop !113

1039:                                             ; preds = %1029
  store i32 0, ptr %73, align 4, !tbaa !9
  br label %1040

1040:                                             ; preds = %1115, %1039
  %1041 = load i32, ptr %73, align 4, !tbaa !9
  %1042 = icmp ne i32 %1041, -24
  br i1 %1042, label %1043, label %1120

1043:                                             ; preds = %1040
  call void @llvm.lifetime.start.p0(ptr %106) #5
  store i32 640375838, ptr %106, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %107) #5
  %1044 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %1045 = getelementptr inbounds nuw %struct.S1, ptr %1044, i32 0, i32 1
  store ptr %1045, ptr %107, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %108) #5
  store ptr %107, ptr %108, align 8, !tbaa !92
  call void @llvm.lifetime.start.p0(ptr %109) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %109, ptr align 16 @__const.func_39.l_196, i64 36, i1 false)
  call void @llvm.lifetime.start.p0(ptr %110) #5
  %1046 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %1047 = getelementptr inbounds nuw %struct.S1, ptr %1046, i32 0, i32 1
  store ptr %1047, ptr %110, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %111) #5
  store i32 0, ptr %111, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %112) #5
  call void @llvm.lifetime.start.p0(ptr %113) #5
  %1048 = load i32, ptr %106, align 4, !tbaa !9
  %1049 = add i32 %1048, -1
  store i32 %1049, ptr %106, align 4, !tbaa !9
  %1050 = trunc i32 %1048 to i16
  %1051 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 0
  %1052 = getelementptr inbounds [1 x i32], ptr %1051, i64 0, i64 0
  %1053 = load i32, ptr %1052, align 4, !tbaa !9
  %1054 = call zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %1050, i32 noundef %1053)
  %1055 = zext i16 %1054 to i32
  %1056 = load ptr, ptr %108, align 8, !tbaa !92
  store ptr %56, ptr %1056, align 8, !tbaa !65
  %1057 = load ptr, ptr @g_150, align 8, !tbaa !65
  %1058 = icmp eq ptr %56, %1057
  %1059 = zext i1 %1058 to i32
  %1060 = getelementptr inbounds [3 x [3 x i32]], ptr %109, i64 0, i64 2
  %1061 = getelementptr inbounds [3 x i32], ptr %1060, i64 0, i64 2
  %1062 = load i32, ptr %1061, align 8, !tbaa !9
  %1063 = load i32, ptr %7, align 4, !tbaa !9
  %1064 = trunc i32 %1063 to i16
  %1065 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %1064, i32 noundef 3)
  %1066 = trunc i16 %1065 to i8
  %1067 = load ptr, ptr %110, align 8, !tbaa !65
  %1068 = load ptr, ptr @g_150, align 8, !tbaa !65
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %1067, ptr align 1 %1068, i64 4, i1 false), !tbaa.struct !96
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr align 1 %1067, i64 4, i1 false), !tbaa.struct !96
  %1069 = load i32, ptr %7, align 4, !tbaa !9
  %1070 = getelementptr inbounds [3 x [3 x i32]], ptr %109, i64 0, i64 0
  %1071 = getelementptr inbounds [3 x i32], ptr %1070, i64 0, i64 2
  %1072 = load i32, ptr %1071, align 8, !tbaa !9
  %1073 = icmp ne i32 %1072, 0
  br i1 %1073, label %1084, label %1074

1074:                                             ; preds = %1043
  %1075 = load i64, ptr %5, align 8, !tbaa !16
  %1076 = trunc i64 %1075 to i8
  %1077 = call signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext %1076, i32 noundef 7)
  %1078 = sext i8 %1077 to i32
  %1079 = getelementptr inbounds [9 x i32], ptr %10, i64 0, i64 4
  %1080 = load i32, ptr %1079, align 16, !tbaa !9
  %1081 = xor i32 %1080, %1078
  store i32 %1081, ptr %1079, align 16, !tbaa !9
  %1082 = sext i32 %1081 to i64
  %1083 = icmp ne i64 %1082, 2782769862671437131
  br label %1084

1084:                                             ; preds = %1074, %1043
  %1085 = phi i1 [ true, %1043 ], [ %1083, %1074 ]
  %1086 = zext i1 %1085 to i32
  %1087 = or i32 %1069, %1086
  %1088 = load i32, ptr @g_112, align 4, !tbaa !9
  %1089 = icmp ne i32 %1087, %1088
  %1090 = zext i1 %1089 to i32
  %1091 = trunc i32 %1090 to i8
  %1092 = load i32, ptr %111, align 4, !tbaa !9
  %1093 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %1091, i32 noundef %1092)
  %1094 = sext i8 %1093 to i32
  %1095 = call zeroext i8 @safe_rshift_func_uint8_t_u_u(i8 noundef zeroext %1066, i32 noundef %1094)
  %1096 = getelementptr inbounds [1 x i32], ptr %103, i64 0, i64 0
  %1097 = load i32, ptr %1096, align 4, !tbaa !9
  %1098 = icmp slt i32 %1062, %1097
  %1099 = zext i1 %1098 to i32
  %1100 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %1059, i32 noundef %1099)
  %1101 = zext i32 %1100 to i64
  %1102 = icmp sle i64 %1101, 48312
  %1103 = zext i1 %1102 to i32
  %1104 = icmp sle i32 %1055, %1103
  %1105 = zext i1 %1104 to i32
  %1106 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %1105, i32 noundef 1844341603)
  %1107 = load i32, ptr %111, align 4, !tbaa !9
  %1108 = and i32 %1106, %1107
  %1109 = load ptr, ptr %69, align 8, !tbaa !52
  %1110 = load i32, ptr %1109, align 4, !tbaa !9
  %1111 = and i32 %1110, %1108
  store i32 %1111, ptr %1109, align 4, !tbaa !9
  %1112 = load ptr, ptr %108, align 8, !tbaa !92
  %1113 = load ptr, ptr %1112, align 8, !tbaa !65
  %1114 = load ptr, ptr @g_150, align 8, !tbaa !65
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %1113, ptr align 1 %1114, i64 4, i1 false), !tbaa.struct !96
  call void @llvm.lifetime.end.p0(ptr %113) #5
  call void @llvm.lifetime.end.p0(ptr %112) #5
  call void @llvm.lifetime.end.p0(ptr %111) #5
  call void @llvm.lifetime.end.p0(ptr %110) #5
  call void @llvm.lifetime.end.p0(ptr %109) #5
  call void @llvm.lifetime.end.p0(ptr %108) #5
  call void @llvm.lifetime.end.p0(ptr %107) #5
  call void @llvm.lifetime.end.p0(ptr %106) #5
  br label %1115

1115:                                             ; preds = %1084
  %1116 = load i32, ptr %73, align 4, !tbaa !9
  %1117 = sext i32 %1116 to i64
  %1118 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %1117, i64 noundef 4)
  %1119 = trunc i64 %1118 to i32
  store i32 %1119, ptr %73, align 4, !tbaa !9
  br label %1040, !llvm.loop !114

1120:                                             ; preds = %1040
  %1121 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 108), align 4, !tbaa !9
  %1122 = call i32 @safe_unary_minus_func_uint32_t_u(i32 noundef %1121)
  %1123 = getelementptr inbounds [1 x i32], ptr %103, i64 0, i64 0
  %1124 = load i32, ptr %1123, align 4, !tbaa !9
  %1125 = trunc i32 %1124 to i16
  %1126 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %1125, i32 noundef 10)
  %1127 = zext i16 %1126 to i32
  %1128 = icmp ne i32 %1127, 0
  br i1 %1128, label %1129, label %1146

1129:                                             ; preds = %1120
  %1130 = getelementptr inbounds [10 x [4 x ptr]], ptr %12, i64 0, i64 4
  %1131 = getelementptr inbounds [4 x ptr], ptr %1130, i64 0, i64 1
  %1132 = load ptr, ptr %1131, align 8, !tbaa !65
  %1133 = icmp ne ptr %1132, null
  %1134 = zext i1 %1133 to i32
  %1135 = trunc i32 %1134 to i16
  %1136 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 16), align 8, !tbaa !27
  %1137 = sext i8 %1136 to i16
  %1138 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %1135, i16 noundef signext %1137)
  %1139 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), align 4, !tbaa !9
  %1140 = sext i32 %1139 to i64
  %1141 = icmp sle i64 631878033, %1140
  %1142 = zext i1 %1141 to i32
  %1143 = sext i32 %1142 to i64
  %1144 = or i64 %1143, -1
  %1145 = icmp ne i64 %1144, 0
  br label %1146

1146:                                             ; preds = %1129, %1120
  %1147 = phi i1 [ false, %1120 ], [ %1145, %1129 ]
  %1148 = zext i1 %1147 to i32
  %1149 = trunc i32 %1148 to i8
  %1150 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext 46, i8 noundef zeroext %1149)
  %1151 = icmp ne i8 %1150, 0
  br i1 %1151, label %1152, label %1155

1152:                                             ; preds = %1146
  %1153 = load i64, ptr @g_77, align 8, !tbaa !22
  %1154 = icmp ne i64 %1153, 0
  br label %1155

1155:                                             ; preds = %1152, %1146
  %1156 = phi i1 [ true, %1146 ], [ %1154, %1152 ]
  %1157 = zext i1 %1156 to i32
  %1158 = load i32, ptr %7, align 4, !tbaa !9
  %1159 = trunc i32 %1158 to i8
  %1160 = call signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext 51, i8 noundef signext %1159)
  %1161 = sext i8 %1160 to i32
  %1162 = load i32, ptr %11, align 4, !tbaa !9
  %1163 = icmp sge i32 %1161, %1162
  %1164 = zext i1 %1163 to i32
  %1165 = sext i32 %1164 to i64
  %1166 = load i64, ptr %5, align 8, !tbaa !16
  %1167 = icmp sgt i64 %1165, %1166
  %1168 = zext i1 %1167 to i32
  %1169 = icmp ugt i32 %1122, %1168
  br i1 %1169, label %1170, label %1173

1170:                                             ; preds = %1155
  call void @llvm.lifetime.start.p0(ptr %114) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 8), ptr %114, align 8, !tbaa !52
  %1171 = load i32, ptr @g_91, align 4, !tbaa !9
  %1172 = load ptr, ptr %114, align 8, !tbaa !52
  store i32 %1171, ptr %1172, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %114) #5
  br label %1175

1173:                                             ; preds = %1155
  %1174 = load ptr, ptr %6, align 8, !tbaa !52
  store ptr %1174, ptr %4, align 8
  store i32 1, ptr %54, align 4
  br label %1176

1175:                                             ; preds = %1170
  store i32 0, ptr %54, align 4
  br label %1176

1176:                                             ; preds = %1175, %1173
  call void @llvm.lifetime.end.p0(ptr %105) #5
  call void @llvm.lifetime.end.p0(ptr %104) #5
  call void @llvm.lifetime.end.p0(ptr %103) #5
  %1177 = load i32, ptr %54, align 4
  switch i32 %1177, label %2017 [
    i32 0, label %1178
  ]

1178:                                             ; preds = %1176
  br label %1507

1179:                                             ; preds = %992
  call void @llvm.lifetime.start.p0(ptr %115) #5
  store i64 4, ptr %115, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %116) #5
  store ptr %59, ptr %116, align 8, !tbaa !70
  call void @llvm.lifetime.start.p0(ptr %117) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %117, ptr align 16 @__const.func_39.l_253, i64 160, i1 false)
  call void @llvm.lifetime.start.p0(ptr %118) #5
  call void @llvm.lifetime.start.p0(ptr %119) #5
  %1180 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 5
  %1181 = load i64, ptr %1180, align 8, !tbaa !29
  %1182 = trunc i64 %1181 to i16
  %1183 = load i32, ptr %7, align 4, !tbaa !9
  %1184 = icmp sgt i32 %1183, 1
  %1185 = zext i1 %1184 to i32
  %1186 = load ptr, ptr @g_233, align 8, !tbaa !68
  %1187 = load ptr, ptr %6, align 8, !tbaa !52
  %1188 = icmp ne ptr %1187, null
  %1189 = zext i1 %1188 to i32
  %1190 = sext i32 %1189 to i64
  %1191 = load i32, ptr %7, align 4, !tbaa !9
  %1192 = sext i32 %1191 to i64
  %1193 = call i64 @safe_div_func_uint64_t_u_u(i64 noundef %1190, i64 noundef %1192)
  %1194 = load i32, ptr %11, align 4, !tbaa !9
  %1195 = load i64, ptr %115, align 8, !tbaa !16
  %1196 = trunc i64 %1195 to i32
  %1197 = call i32 @safe_div_func_uint32_t_u_u(i32 noundef %1194, i32 noundef %1196)
  %1198 = load i32, ptr @g_112, align 4, !tbaa !9
  %1199 = zext i32 %1198 to i64
  %1200 = icmp slt i64 26668, %1199
  %1201 = zext i1 %1200 to i32
  %1202 = xor i32 %1201, -1
  %1203 = trunc i32 %1202 to i8
  %1204 = call signext i8 @safe_unary_minus_func_int8_t_s(i8 noundef signext %1203)
  %1205 = sext i8 %1204 to i64
  %1206 = load i64, ptr %115, align 8, !tbaa !16
  %1207 = icmp uge i64 %1205, %1206
  %1208 = zext i1 %1207 to i32
  %1209 = load i32, ptr %7, align 4, !tbaa !9
  %1210 = icmp ne i32 %1208, %1209
  %1211 = zext i1 %1210 to i32
  %1212 = trunc i32 %1211 to i8
  %1213 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext %1212, i8 noundef zeroext 102)
  %1214 = zext i8 %1213 to i32
  %1215 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %1214, i32 noundef -1732137875)
  %1216 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), align 4, !tbaa !9
  %1217 = icmp sle i32 %1215, %1216
  %1218 = zext i1 %1217 to i32
  %1219 = sext i32 %1218 to i64
  %1220 = load i64, ptr @g_77, align 8, !tbaa !22
  %1221 = icmp eq i64 %1219, %1220
  %1222 = zext i1 %1221 to i32
  %1223 = load i32, ptr @g_90, align 16, !tbaa !9
  %1224 = or i32 %1222, %1223
  %1225 = icmp ne i32 %1224, 0
  br i1 %1225, label %1229, label %1226

1226:                                             ; preds = %1179
  %1227 = load i32, ptr @g_63, align 4, !tbaa !9
  %1228 = icmp ne i32 %1227, 0
  br label %1229

1229:                                             ; preds = %1226, %1179
  %1230 = phi i1 [ true, %1179 ], [ %1228, %1226 ]
  %1231 = zext i1 %1230 to i32
  %1232 = load ptr, ptr %59, align 8, !tbaa !68
  %1233 = load ptr, ptr %116, align 8, !tbaa !70
  store ptr %1232, ptr %1233, align 8, !tbaa !68
  %1234 = icmp ne ptr %1186, %1232
  %1235 = zext i1 %1234 to i32
  %1236 = sext i32 %1235 to i64
  %1237 = icmp slt i64 %1236, -10
  %1238 = zext i1 %1237 to i32
  %1239 = sext i32 %1238 to i64
  %1240 = icmp eq i64 %1239, 15327
  %1241 = zext i1 %1240 to i32
  %1242 = sext i32 %1241 to i64
  %1243 = icmp uge i64 %1242, 0
  %1244 = zext i1 %1243 to i32
  %1245 = load i64, ptr %115, align 8, !tbaa !16
  %1246 = trunc i64 %1245 to i8
  %1247 = call zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext 0, i8 noundef zeroext %1246)
  %1248 = zext i8 %1247 to i16
  %1249 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %1248, i16 noundef signext -30724)
  %1250 = sext i16 %1249 to i32
  %1251 = trunc i32 %1250 to i16
  %1252 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %1182, i16 noundef signext %1251)
  %1253 = trunc i16 %1252 to i8
  %1254 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), align 4, !tbaa !9
  %1255 = call zeroext i8 @safe_rshift_func_uint8_t_u_u(i8 noundef zeroext %1253, i32 noundef %1254)
  %1256 = icmp ne i8 %1255, 0
  br i1 %1256, label %1257, label %1259

1257:                                             ; preds = %1229
  %1258 = load ptr, ptr %6, align 8, !tbaa !52
  store ptr %1258, ptr %4, align 8
  store i32 1, ptr %54, align 4
  br label %1506

1259:                                             ; preds = %1229
  call void @llvm.lifetime.start.p0(ptr %120) #5
  store ptr null, ptr %120, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %121) #5
  store ptr %120, ptr %121, align 8, !tbaa !70
  call void @llvm.lifetime.start.p0(ptr %122) #5
  %1260 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 8
  %1261 = getelementptr inbounds [6 x ptr], ptr %1260, i64 0, i64 1
  store ptr %1261, ptr %122, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %123) #5
  store ptr null, ptr %123, align 8, !tbaa !70
  %1262 = getelementptr inbounds ptr, ptr %123, i64 1
  store ptr %122, ptr %1262, align 8, !tbaa !70
  %1263 = getelementptr inbounds ptr, ptr %123, i64 2
  store ptr null, ptr %1263, align 8, !tbaa !70
  %1264 = getelementptr inbounds ptr, ptr %123, i64 3
  store ptr %122, ptr %1264, align 8, !tbaa !70
  %1265 = getelementptr inbounds [4 x ptr], ptr %123, i64 1
  store ptr %122, ptr %1265, align 8, !tbaa !70
  %1266 = getelementptr inbounds ptr, ptr %1265, i64 1
  store ptr %122, ptr %1266, align 8, !tbaa !70
  %1267 = getelementptr inbounds ptr, ptr %1265, i64 2
  store ptr null, ptr %1267, align 8, !tbaa !70
  %1268 = getelementptr inbounds ptr, ptr %1265, i64 3
  store ptr %122, ptr %1268, align 8, !tbaa !70
  %1269 = getelementptr inbounds [4 x ptr], ptr %123, i64 2
  store ptr null, ptr %1269, align 8, !tbaa !70
  %1270 = getelementptr inbounds ptr, ptr %1269, i64 1
  store ptr %122, ptr %1270, align 8, !tbaa !70
  %1271 = getelementptr inbounds ptr, ptr %1269, i64 2
  store ptr %122, ptr %1271, align 8, !tbaa !70
  %1272 = getelementptr inbounds ptr, ptr %1269, i64 3
  store ptr %122, ptr %1272, align 8, !tbaa !70
  %1273 = getelementptr inbounds [4 x ptr], ptr %123, i64 3
  store ptr %122, ptr %1273, align 8, !tbaa !70
  %1274 = getelementptr inbounds ptr, ptr %1273, i64 1
  store ptr %122, ptr %1274, align 8, !tbaa !70
  %1275 = getelementptr inbounds ptr, ptr %1273, i64 2
  store ptr %122, ptr %1275, align 8, !tbaa !70
  %1276 = getelementptr inbounds ptr, ptr %1273, i64 3
  store ptr %122, ptr %1276, align 8, !tbaa !70
  %1277 = getelementptr inbounds [4 x ptr], ptr %123, i64 4
  store ptr %122, ptr %1277, align 8, !tbaa !70
  %1278 = getelementptr inbounds ptr, ptr %1277, i64 1
  store ptr %122, ptr %1278, align 8, !tbaa !70
  %1279 = getelementptr inbounds ptr, ptr %1277, i64 2
  store ptr %122, ptr %1279, align 8, !tbaa !70
  %1280 = getelementptr inbounds ptr, ptr %1277, i64 3
  store ptr %122, ptr %1280, align 8, !tbaa !70
  %1281 = getelementptr inbounds [4 x ptr], ptr %123, i64 5
  store ptr null, ptr %1281, align 8, !tbaa !70
  %1282 = getelementptr inbounds ptr, ptr %1281, i64 1
  store ptr %122, ptr %1282, align 8, !tbaa !70
  %1283 = getelementptr inbounds ptr, ptr %1281, i64 2
  store ptr null, ptr %1283, align 8, !tbaa !70
  %1284 = getelementptr inbounds ptr, ptr %1281, i64 3
  store ptr %122, ptr %1284, align 8, !tbaa !70
  %1285 = getelementptr inbounds [4 x ptr], ptr %123, i64 6
  store ptr %122, ptr %1285, align 8, !tbaa !70
  %1286 = getelementptr inbounds ptr, ptr %1285, i64 1
  store ptr %122, ptr %1286, align 8, !tbaa !70
  %1287 = getelementptr inbounds ptr, ptr %1285, i64 2
  store ptr null, ptr %1287, align 8, !tbaa !70
  %1288 = getelementptr inbounds ptr, ptr %1285, i64 3
  store ptr %122, ptr %1288, align 8, !tbaa !70
  %1289 = getelementptr inbounds [4 x ptr], ptr %123, i64 7
  store ptr null, ptr %1289, align 8, !tbaa !70
  %1290 = getelementptr inbounds ptr, ptr %1289, i64 1
  store ptr %122, ptr %1290, align 8, !tbaa !70
  %1291 = getelementptr inbounds ptr, ptr %1289, i64 2
  store ptr %122, ptr %1291, align 8, !tbaa !70
  %1292 = getelementptr inbounds ptr, ptr %1289, i64 3
  store ptr %122, ptr %1292, align 8, !tbaa !70
  %1293 = getelementptr inbounds [4 x ptr], ptr %123, i64 8
  store ptr %122, ptr %1293, align 8, !tbaa !70
  %1294 = getelementptr inbounds ptr, ptr %1293, i64 1
  store ptr %122, ptr %1294, align 8, !tbaa !70
  %1295 = getelementptr inbounds ptr, ptr %1293, i64 2
  store ptr %122, ptr %1295, align 8, !tbaa !70
  %1296 = getelementptr inbounds ptr, ptr %1293, i64 3
  store ptr %122, ptr %1296, align 8, !tbaa !70
  %1297 = getelementptr inbounds [4 x ptr], ptr %123, i64 9
  store ptr null, ptr %1297, align 8, !tbaa !70
  %1298 = getelementptr inbounds ptr, ptr %1297, i64 1
  store ptr %122, ptr %1298, align 8, !tbaa !70
  %1299 = getelementptr inbounds ptr, ptr %1297, i64 2
  store ptr %122, ptr %1299, align 8, !tbaa !70
  %1300 = getelementptr inbounds ptr, ptr %1297, i64 3
  store ptr %122, ptr %1300, align 8, !tbaa !70
  %1301 = getelementptr inbounds [10 x [4 x ptr]], ptr %123, i64 1
  store ptr %122, ptr %1301, align 8, !tbaa !70
  %1302 = getelementptr inbounds ptr, ptr %1301, i64 1
  store ptr %122, ptr %1302, align 8, !tbaa !70
  %1303 = getelementptr inbounds ptr, ptr %1301, i64 2
  store ptr %122, ptr %1303, align 8, !tbaa !70
  %1304 = getelementptr inbounds ptr, ptr %1301, i64 3
  store ptr %122, ptr %1304, align 8, !tbaa !70
  %1305 = getelementptr inbounds [4 x ptr], ptr %1301, i64 1
  store ptr %122, ptr %1305, align 8, !tbaa !70
  %1306 = getelementptr inbounds ptr, ptr %1305, i64 1
  store ptr %122, ptr %1306, align 8, !tbaa !70
  %1307 = getelementptr inbounds ptr, ptr %1305, i64 2
  store ptr %122, ptr %1307, align 8, !tbaa !70
  %1308 = getelementptr inbounds ptr, ptr %1305, i64 3
  store ptr %122, ptr %1308, align 8, !tbaa !70
  %1309 = getelementptr inbounds [4 x ptr], ptr %1301, i64 2
  store ptr %122, ptr %1309, align 8, !tbaa !70
  %1310 = getelementptr inbounds ptr, ptr %1309, i64 1
  store ptr %122, ptr %1310, align 8, !tbaa !70
  %1311 = getelementptr inbounds ptr, ptr %1309, i64 2
  store ptr %122, ptr %1311, align 8, !tbaa !70
  %1312 = getelementptr inbounds ptr, ptr %1309, i64 3
  store ptr %122, ptr %1312, align 8, !tbaa !70
  %1313 = getelementptr inbounds [4 x ptr], ptr %1301, i64 3
  store ptr null, ptr %1313, align 8, !tbaa !70
  %1314 = getelementptr inbounds ptr, ptr %1313, i64 1
  store ptr %122, ptr %1314, align 8, !tbaa !70
  %1315 = getelementptr inbounds ptr, ptr %1313, i64 2
  store ptr null, ptr %1315, align 8, !tbaa !70
  %1316 = getelementptr inbounds ptr, ptr %1313, i64 3
  store ptr %122, ptr %1316, align 8, !tbaa !70
  %1317 = getelementptr inbounds [4 x ptr], ptr %1301, i64 4
  store ptr null, ptr %1317, align 8, !tbaa !70
  %1318 = getelementptr inbounds ptr, ptr %1317, i64 1
  store ptr %122, ptr %1318, align 8, !tbaa !70
  %1319 = getelementptr inbounds ptr, ptr %1317, i64 2
  store ptr %122, ptr %1319, align 8, !tbaa !70
  %1320 = getelementptr inbounds ptr, ptr %1317, i64 3
  store ptr %122, ptr %1320, align 8, !tbaa !70
  %1321 = getelementptr inbounds [4 x ptr], ptr %1301, i64 5
  store ptr %122, ptr %1321, align 8, !tbaa !70
  %1322 = getelementptr inbounds ptr, ptr %1321, i64 1
  store ptr %122, ptr %1322, align 8, !tbaa !70
  %1323 = getelementptr inbounds ptr, ptr %1321, i64 2
  store ptr %122, ptr %1323, align 8, !tbaa !70
  %1324 = getelementptr inbounds ptr, ptr %1321, i64 3
  store ptr %122, ptr %1324, align 8, !tbaa !70
  %1325 = getelementptr inbounds [4 x ptr], ptr %1301, i64 6
  store ptr %122, ptr %1325, align 8, !tbaa !70
  %1326 = getelementptr inbounds ptr, ptr %1325, i64 1
  store ptr %122, ptr %1326, align 8, !tbaa !70
  %1327 = getelementptr inbounds ptr, ptr %1325, i64 2
  store ptr %122, ptr %1327, align 8, !tbaa !70
  %1328 = getelementptr inbounds ptr, ptr %1325, i64 3
  store ptr %122, ptr %1328, align 8, !tbaa !70
  %1329 = getelementptr inbounds [4 x ptr], ptr %1301, i64 7
  store ptr %122, ptr %1329, align 8, !tbaa !70
  %1330 = getelementptr inbounds ptr, ptr %1329, i64 1
  store ptr %122, ptr %1330, align 8, !tbaa !70
  %1331 = getelementptr inbounds ptr, ptr %1329, i64 2
  store ptr %122, ptr %1331, align 8, !tbaa !70
  %1332 = getelementptr inbounds ptr, ptr %1329, i64 3
  store ptr %122, ptr %1332, align 8, !tbaa !70
  %1333 = getelementptr inbounds [4 x ptr], ptr %1301, i64 8
  store ptr null, ptr %1333, align 8, !tbaa !70
  %1334 = getelementptr inbounds ptr, ptr %1333, i64 1
  store ptr %122, ptr %1334, align 8, !tbaa !70
  %1335 = getelementptr inbounds ptr, ptr %1333, i64 2
  store ptr null, ptr %1335, align 8, !tbaa !70
  %1336 = getelementptr inbounds ptr, ptr %1333, i64 3
  store ptr %122, ptr %1336, align 8, !tbaa !70
  %1337 = getelementptr inbounds [4 x ptr], ptr %1301, i64 9
  store ptr null, ptr %1337, align 8, !tbaa !70
  %1338 = getelementptr inbounds ptr, ptr %1337, i64 1
  store ptr %122, ptr %1338, align 8, !tbaa !70
  %1339 = getelementptr inbounds ptr, ptr %1337, i64 2
  store ptr %122, ptr %1339, align 8, !tbaa !70
  %1340 = getelementptr inbounds ptr, ptr %1337, i64 3
  store ptr %122, ptr %1340, align 8, !tbaa !70
  %1341 = getelementptr inbounds [10 x [4 x ptr]], ptr %123, i64 2
  store ptr %122, ptr %1341, align 8, !tbaa !70
  %1342 = getelementptr inbounds ptr, ptr %1341, i64 1
  store ptr %122, ptr %1342, align 8, !tbaa !70
  %1343 = getelementptr inbounds ptr, ptr %1341, i64 2
  store ptr %122, ptr %1343, align 8, !tbaa !70
  %1344 = getelementptr inbounds ptr, ptr %1341, i64 3
  store ptr %122, ptr %1344, align 8, !tbaa !70
  %1345 = getelementptr inbounds [4 x ptr], ptr %1341, i64 1
  store ptr %122, ptr %1345, align 8, !tbaa !70
  %1346 = getelementptr inbounds ptr, ptr %1345, i64 1
  store ptr %122, ptr %1346, align 8, !tbaa !70
  %1347 = getelementptr inbounds ptr, ptr %1345, i64 2
  store ptr %122, ptr %1347, align 8, !tbaa !70
  %1348 = getelementptr inbounds ptr, ptr %1345, i64 3
  store ptr %122, ptr %1348, align 8, !tbaa !70
  %1349 = getelementptr inbounds [4 x ptr], ptr %1341, i64 2
  store ptr %122, ptr %1349, align 8, !tbaa !70
  %1350 = getelementptr inbounds ptr, ptr %1349, i64 1
  store ptr %122, ptr %1350, align 8, !tbaa !70
  %1351 = getelementptr inbounds ptr, ptr %1349, i64 2
  store ptr %122, ptr %1351, align 8, !tbaa !70
  %1352 = getelementptr inbounds ptr, ptr %1349, i64 3
  store ptr %122, ptr %1352, align 8, !tbaa !70
  %1353 = getelementptr inbounds [4 x ptr], ptr %1341, i64 3
  store ptr null, ptr %1353, align 8, !tbaa !70
  %1354 = getelementptr inbounds ptr, ptr %1353, i64 1
  store ptr %122, ptr %1354, align 8, !tbaa !70
  %1355 = getelementptr inbounds ptr, ptr %1353, i64 2
  store ptr null, ptr %1355, align 8, !tbaa !70
  %1356 = getelementptr inbounds ptr, ptr %1353, i64 3
  store ptr %122, ptr %1356, align 8, !tbaa !70
  %1357 = getelementptr inbounds [4 x ptr], ptr %1341, i64 4
  store ptr null, ptr %1357, align 8, !tbaa !70
  %1358 = getelementptr inbounds ptr, ptr %1357, i64 1
  store ptr %122, ptr %1358, align 8, !tbaa !70
  %1359 = getelementptr inbounds ptr, ptr %1357, i64 2
  store ptr %122, ptr %1359, align 8, !tbaa !70
  %1360 = getelementptr inbounds ptr, ptr %1357, i64 3
  store ptr %122, ptr %1360, align 8, !tbaa !70
  %1361 = getelementptr inbounds [4 x ptr], ptr %1341, i64 5
  store ptr %122, ptr %1361, align 8, !tbaa !70
  %1362 = getelementptr inbounds ptr, ptr %1361, i64 1
  store ptr %122, ptr %1362, align 8, !tbaa !70
  %1363 = getelementptr inbounds ptr, ptr %1361, i64 2
  store ptr %122, ptr %1363, align 8, !tbaa !70
  %1364 = getelementptr inbounds ptr, ptr %1361, i64 3
  store ptr %122, ptr %1364, align 8, !tbaa !70
  %1365 = getelementptr inbounds [4 x ptr], ptr %1341, i64 6
  store ptr %122, ptr %1365, align 8, !tbaa !70
  %1366 = getelementptr inbounds ptr, ptr %1365, i64 1
  store ptr %122, ptr %1366, align 8, !tbaa !70
  %1367 = getelementptr inbounds ptr, ptr %1365, i64 2
  store ptr %122, ptr %1367, align 8, !tbaa !70
  %1368 = getelementptr inbounds ptr, ptr %1365, i64 3
  store ptr %122, ptr %1368, align 8, !tbaa !70
  %1369 = getelementptr inbounds [4 x ptr], ptr %1341, i64 7
  store ptr %122, ptr %1369, align 8, !tbaa !70
  %1370 = getelementptr inbounds ptr, ptr %1369, i64 1
  store ptr %122, ptr %1370, align 8, !tbaa !70
  %1371 = getelementptr inbounds ptr, ptr %1369, i64 2
  store ptr %122, ptr %1371, align 8, !tbaa !70
  %1372 = getelementptr inbounds ptr, ptr %1369, i64 3
  store ptr %122, ptr %1372, align 8, !tbaa !70
  %1373 = getelementptr inbounds [4 x ptr], ptr %1341, i64 8
  store ptr null, ptr %1373, align 8, !tbaa !70
  %1374 = getelementptr inbounds ptr, ptr %1373, i64 1
  store ptr %122, ptr %1374, align 8, !tbaa !70
  %1375 = getelementptr inbounds ptr, ptr %1373, i64 2
  store ptr null, ptr %1375, align 8, !tbaa !70
  %1376 = getelementptr inbounds ptr, ptr %1373, i64 3
  store ptr %122, ptr %1376, align 8, !tbaa !70
  %1377 = getelementptr inbounds [4 x ptr], ptr %1341, i64 9
  store ptr null, ptr %1377, align 8, !tbaa !70
  %1378 = getelementptr inbounds ptr, ptr %1377, i64 1
  store ptr %122, ptr %1378, align 8, !tbaa !70
  %1379 = getelementptr inbounds ptr, ptr %1377, i64 2
  store ptr %122, ptr %1379, align 8, !tbaa !70
  %1380 = getelementptr inbounds ptr, ptr %1377, i64 3
  store ptr %122, ptr %1380, align 8, !tbaa !70
  %1381 = getelementptr inbounds [10 x [4 x ptr]], ptr %123, i64 3
  store ptr %122, ptr %1381, align 8, !tbaa !70
  %1382 = getelementptr inbounds ptr, ptr %1381, i64 1
  store ptr %122, ptr %1382, align 8, !tbaa !70
  %1383 = getelementptr inbounds ptr, ptr %1381, i64 2
  store ptr %122, ptr %1383, align 8, !tbaa !70
  %1384 = getelementptr inbounds ptr, ptr %1381, i64 3
  store ptr %122, ptr %1384, align 8, !tbaa !70
  %1385 = getelementptr inbounds [4 x ptr], ptr %1381, i64 1
  store ptr %122, ptr %1385, align 8, !tbaa !70
  %1386 = getelementptr inbounds ptr, ptr %1385, i64 1
  store ptr %122, ptr %1386, align 8, !tbaa !70
  %1387 = getelementptr inbounds ptr, ptr %1385, i64 2
  store ptr %122, ptr %1387, align 8, !tbaa !70
  %1388 = getelementptr inbounds ptr, ptr %1385, i64 3
  store ptr %122, ptr %1388, align 8, !tbaa !70
  %1389 = getelementptr inbounds [4 x ptr], ptr %1381, i64 2
  store ptr %122, ptr %1389, align 8, !tbaa !70
  %1390 = getelementptr inbounds ptr, ptr %1389, i64 1
  store ptr %122, ptr %1390, align 8, !tbaa !70
  %1391 = getelementptr inbounds ptr, ptr %1389, i64 2
  store ptr %122, ptr %1391, align 8, !tbaa !70
  %1392 = getelementptr inbounds ptr, ptr %1389, i64 3
  store ptr %122, ptr %1392, align 8, !tbaa !70
  %1393 = getelementptr inbounds [4 x ptr], ptr %1381, i64 3
  store ptr null, ptr %1393, align 8, !tbaa !70
  %1394 = getelementptr inbounds ptr, ptr %1393, i64 1
  store ptr %122, ptr %1394, align 8, !tbaa !70
  %1395 = getelementptr inbounds ptr, ptr %1393, i64 2
  store ptr null, ptr %1395, align 8, !tbaa !70
  %1396 = getelementptr inbounds ptr, ptr %1393, i64 3
  store ptr %122, ptr %1396, align 8, !tbaa !70
  %1397 = getelementptr inbounds [4 x ptr], ptr %1381, i64 4
  store ptr null, ptr %1397, align 8, !tbaa !70
  %1398 = getelementptr inbounds ptr, ptr %1397, i64 1
  store ptr %122, ptr %1398, align 8, !tbaa !70
  %1399 = getelementptr inbounds ptr, ptr %1397, i64 2
  store ptr %122, ptr %1399, align 8, !tbaa !70
  %1400 = getelementptr inbounds ptr, ptr %1397, i64 3
  store ptr %122, ptr %1400, align 8, !tbaa !70
  %1401 = getelementptr inbounds [4 x ptr], ptr %1381, i64 5
  store ptr %122, ptr %1401, align 8, !tbaa !70
  %1402 = getelementptr inbounds ptr, ptr %1401, i64 1
  store ptr %122, ptr %1402, align 8, !tbaa !70
  %1403 = getelementptr inbounds ptr, ptr %1401, i64 2
  store ptr %122, ptr %1403, align 8, !tbaa !70
  %1404 = getelementptr inbounds ptr, ptr %1401, i64 3
  store ptr %122, ptr %1404, align 8, !tbaa !70
  %1405 = getelementptr inbounds [4 x ptr], ptr %1381, i64 6
  store ptr %122, ptr %1405, align 8, !tbaa !70
  %1406 = getelementptr inbounds ptr, ptr %1405, i64 1
  store ptr %122, ptr %1406, align 8, !tbaa !70
  %1407 = getelementptr inbounds ptr, ptr %1405, i64 2
  store ptr %122, ptr %1407, align 8, !tbaa !70
  %1408 = getelementptr inbounds ptr, ptr %1405, i64 3
  store ptr %122, ptr %1408, align 8, !tbaa !70
  %1409 = getelementptr inbounds [4 x ptr], ptr %1381, i64 7
  store ptr %122, ptr %1409, align 8, !tbaa !70
  %1410 = getelementptr inbounds ptr, ptr %1409, i64 1
  store ptr %122, ptr %1410, align 8, !tbaa !70
  %1411 = getelementptr inbounds ptr, ptr %1409, i64 2
  store ptr %122, ptr %1411, align 8, !tbaa !70
  %1412 = getelementptr inbounds ptr, ptr %1409, i64 3
  store ptr %122, ptr %1412, align 8, !tbaa !70
  %1413 = getelementptr inbounds [4 x ptr], ptr %1381, i64 8
  store ptr null, ptr %1413, align 8, !tbaa !70
  %1414 = getelementptr inbounds ptr, ptr %1413, i64 1
  store ptr %122, ptr %1414, align 8, !tbaa !70
  %1415 = getelementptr inbounds ptr, ptr %1413, i64 2
  store ptr null, ptr %1415, align 8, !tbaa !70
  %1416 = getelementptr inbounds ptr, ptr %1413, i64 3
  store ptr %122, ptr %1416, align 8, !tbaa !70
  %1417 = getelementptr inbounds [4 x ptr], ptr %1381, i64 9
  store ptr null, ptr %1417, align 8, !tbaa !70
  %1418 = getelementptr inbounds ptr, ptr %1417, i64 1
  store ptr %122, ptr %1418, align 8, !tbaa !70
  %1419 = getelementptr inbounds ptr, ptr %1417, i64 2
  store ptr %122, ptr %1419, align 8, !tbaa !70
  %1420 = getelementptr inbounds ptr, ptr %1417, i64 3
  store ptr %122, ptr %1420, align 8, !tbaa !70
  %1421 = getelementptr inbounds [10 x [4 x ptr]], ptr %123, i64 4
  store ptr %122, ptr %1421, align 8, !tbaa !70
  %1422 = getelementptr inbounds ptr, ptr %1421, i64 1
  store ptr %122, ptr %1422, align 8, !tbaa !70
  %1423 = getelementptr inbounds ptr, ptr %1421, i64 2
  store ptr %122, ptr %1423, align 8, !tbaa !70
  %1424 = getelementptr inbounds ptr, ptr %1421, i64 3
  store ptr %122, ptr %1424, align 8, !tbaa !70
  %1425 = getelementptr inbounds [4 x ptr], ptr %1421, i64 1
  store ptr %122, ptr %1425, align 8, !tbaa !70
  %1426 = getelementptr inbounds ptr, ptr %1425, i64 1
  store ptr %122, ptr %1426, align 8, !tbaa !70
  %1427 = getelementptr inbounds ptr, ptr %1425, i64 2
  store ptr %122, ptr %1427, align 8, !tbaa !70
  %1428 = getelementptr inbounds ptr, ptr %1425, i64 3
  store ptr %122, ptr %1428, align 8, !tbaa !70
  %1429 = getelementptr inbounds [4 x ptr], ptr %1421, i64 2
  store ptr %122, ptr %1429, align 8, !tbaa !70
  %1430 = getelementptr inbounds ptr, ptr %1429, i64 1
  store ptr %122, ptr %1430, align 8, !tbaa !70
  %1431 = getelementptr inbounds ptr, ptr %1429, i64 2
  store ptr %122, ptr %1431, align 8, !tbaa !70
  %1432 = getelementptr inbounds ptr, ptr %1429, i64 3
  store ptr %122, ptr %1432, align 8, !tbaa !70
  %1433 = getelementptr inbounds [4 x ptr], ptr %1421, i64 3
  store ptr null, ptr %1433, align 8, !tbaa !70
  %1434 = getelementptr inbounds ptr, ptr %1433, i64 1
  store ptr %122, ptr %1434, align 8, !tbaa !70
  %1435 = getelementptr inbounds ptr, ptr %1433, i64 2
  store ptr null, ptr %1435, align 8, !tbaa !70
  %1436 = getelementptr inbounds ptr, ptr %1433, i64 3
  store ptr %122, ptr %1436, align 8, !tbaa !70
  %1437 = getelementptr inbounds [4 x ptr], ptr %1421, i64 4
  store ptr null, ptr %1437, align 8, !tbaa !70
  %1438 = getelementptr inbounds ptr, ptr %1437, i64 1
  store ptr %122, ptr %1438, align 8, !tbaa !70
  %1439 = getelementptr inbounds ptr, ptr %1437, i64 2
  store ptr %122, ptr %1439, align 8, !tbaa !70
  %1440 = getelementptr inbounds ptr, ptr %1437, i64 3
  store ptr %122, ptr %1440, align 8, !tbaa !70
  %1441 = getelementptr inbounds [4 x ptr], ptr %1421, i64 5
  store ptr %122, ptr %1441, align 8, !tbaa !70
  %1442 = getelementptr inbounds ptr, ptr %1441, i64 1
  store ptr %122, ptr %1442, align 8, !tbaa !70
  %1443 = getelementptr inbounds ptr, ptr %1441, i64 2
  store ptr %122, ptr %1443, align 8, !tbaa !70
  %1444 = getelementptr inbounds ptr, ptr %1441, i64 3
  store ptr %122, ptr %1444, align 8, !tbaa !70
  %1445 = getelementptr inbounds [4 x ptr], ptr %1421, i64 6
  store ptr %122, ptr %1445, align 8, !tbaa !70
  %1446 = getelementptr inbounds ptr, ptr %1445, i64 1
  store ptr %122, ptr %1446, align 8, !tbaa !70
  %1447 = getelementptr inbounds ptr, ptr %1445, i64 2
  store ptr %122, ptr %1447, align 8, !tbaa !70
  %1448 = getelementptr inbounds ptr, ptr %1445, i64 3
  store ptr %122, ptr %1448, align 8, !tbaa !70
  %1449 = getelementptr inbounds [4 x ptr], ptr %1421, i64 7
  store ptr %122, ptr %1449, align 8, !tbaa !70
  %1450 = getelementptr inbounds ptr, ptr %1449, i64 1
  store ptr %122, ptr %1450, align 8, !tbaa !70
  %1451 = getelementptr inbounds ptr, ptr %1449, i64 2
  store ptr %122, ptr %1451, align 8, !tbaa !70
  %1452 = getelementptr inbounds ptr, ptr %1449, i64 3
  store ptr %122, ptr %1452, align 8, !tbaa !70
  %1453 = getelementptr inbounds [4 x ptr], ptr %1421, i64 8
  store ptr null, ptr %1453, align 8, !tbaa !70
  %1454 = getelementptr inbounds ptr, ptr %1453, i64 1
  store ptr %122, ptr %1454, align 8, !tbaa !70
  %1455 = getelementptr inbounds ptr, ptr %1453, i64 2
  store ptr null, ptr %1455, align 8, !tbaa !70
  %1456 = getelementptr inbounds ptr, ptr %1453, i64 3
  store ptr %122, ptr %1456, align 8, !tbaa !70
  %1457 = getelementptr inbounds [4 x ptr], ptr %1421, i64 9
  store ptr null, ptr %1457, align 8, !tbaa !70
  %1458 = getelementptr inbounds ptr, ptr %1457, i64 1
  store ptr %122, ptr %1458, align 8, !tbaa !70
  %1459 = getelementptr inbounds ptr, ptr %1457, i64 2
  store ptr %122, ptr %1459, align 8, !tbaa !70
  %1460 = getelementptr inbounds ptr, ptr %1457, i64 3
  store ptr %122, ptr %1460, align 8, !tbaa !70
  %1461 = getelementptr inbounds [10 x [4 x ptr]], ptr %123, i64 5
  store ptr %122, ptr %1461, align 8, !tbaa !70
  %1462 = getelementptr inbounds ptr, ptr %1461, i64 1
  store ptr %122, ptr %1462, align 8, !tbaa !70
  %1463 = getelementptr inbounds ptr, ptr %1461, i64 2
  store ptr %122, ptr %1463, align 8, !tbaa !70
  %1464 = getelementptr inbounds ptr, ptr %1461, i64 3
  store ptr %122, ptr %1464, align 8, !tbaa !70
  %1465 = getelementptr inbounds [4 x ptr], ptr %1461, i64 1
  store ptr %122, ptr %1465, align 8, !tbaa !70
  %1466 = getelementptr inbounds ptr, ptr %1465, i64 1
  store ptr %122, ptr %1466, align 8, !tbaa !70
  %1467 = getelementptr inbounds ptr, ptr %1465, i64 2
  store ptr %122, ptr %1467, align 8, !tbaa !70
  %1468 = getelementptr inbounds ptr, ptr %1465, i64 3
  store ptr %122, ptr %1468, align 8, !tbaa !70
  %1469 = getelementptr inbounds [4 x ptr], ptr %1461, i64 2
  store ptr %122, ptr %1469, align 8, !tbaa !70
  %1470 = getelementptr inbounds ptr, ptr %1469, i64 1
  store ptr %122, ptr %1470, align 8, !tbaa !70
  %1471 = getelementptr inbounds ptr, ptr %1469, i64 2
  store ptr %122, ptr %1471, align 8, !tbaa !70
  %1472 = getelementptr inbounds ptr, ptr %1469, i64 3
  store ptr %122, ptr %1472, align 8, !tbaa !70
  %1473 = getelementptr inbounds [4 x ptr], ptr %1461, i64 3
  store ptr null, ptr %1473, align 8, !tbaa !70
  %1474 = getelementptr inbounds ptr, ptr %1473, i64 1
  store ptr %122, ptr %1474, align 8, !tbaa !70
  %1475 = getelementptr inbounds ptr, ptr %1473, i64 2
  store ptr null, ptr %1475, align 8, !tbaa !70
  %1476 = getelementptr inbounds ptr, ptr %1473, i64 3
  store ptr %122, ptr %1476, align 8, !tbaa !70
  %1477 = getelementptr inbounds [4 x ptr], ptr %1461, i64 4
  store ptr null, ptr %1477, align 8, !tbaa !70
  %1478 = getelementptr inbounds ptr, ptr %1477, i64 1
  store ptr %122, ptr %1478, align 8, !tbaa !70
  %1479 = getelementptr inbounds ptr, ptr %1477, i64 2
  store ptr %122, ptr %1479, align 8, !tbaa !70
  %1480 = getelementptr inbounds ptr, ptr %1477, i64 3
  store ptr %122, ptr %1480, align 8, !tbaa !70
  %1481 = getelementptr inbounds [4 x ptr], ptr %1461, i64 5
  store ptr %122, ptr %1481, align 8, !tbaa !70
  %1482 = getelementptr inbounds ptr, ptr %1481, i64 1
  store ptr %122, ptr %1482, align 8, !tbaa !70
  %1483 = getelementptr inbounds ptr, ptr %1481, i64 2
  store ptr %122, ptr %1483, align 8, !tbaa !70
  %1484 = getelementptr inbounds ptr, ptr %1481, i64 3
  store ptr %122, ptr %1484, align 8, !tbaa !70
  %1485 = getelementptr inbounds [4 x ptr], ptr %1461, i64 6
  store ptr %122, ptr %1485, align 8, !tbaa !70
  %1486 = getelementptr inbounds ptr, ptr %1485, i64 1
  store ptr %122, ptr %1486, align 8, !tbaa !70
  %1487 = getelementptr inbounds ptr, ptr %1485, i64 2
  store ptr null, ptr %1487, align 8, !tbaa !70
  %1488 = getelementptr inbounds ptr, ptr %1485, i64 3
  store ptr %122, ptr %1488, align 8, !tbaa !70
  %1489 = getelementptr inbounds [4 x ptr], ptr %1461, i64 7
  store ptr %122, ptr %1489, align 8, !tbaa !70
  %1490 = getelementptr inbounds ptr, ptr %1489, i64 1
  store ptr %122, ptr %1490, align 8, !tbaa !70
  %1491 = getelementptr inbounds ptr, ptr %1489, i64 2
  store ptr null, ptr %1491, align 8, !tbaa !70
  %1492 = getelementptr inbounds ptr, ptr %1489, i64 3
  store ptr %122, ptr %1492, align 8, !tbaa !70
  %1493 = getelementptr inbounds [4 x ptr], ptr %1461, i64 8
  store ptr %122, ptr %1493, align 8, !tbaa !70
  %1494 = getelementptr inbounds ptr, ptr %1493, i64 1
  store ptr %122, ptr %1494, align 8, !tbaa !70
  %1495 = getelementptr inbounds ptr, ptr %1493, i64 2
  store ptr %122, ptr %1495, align 8, !tbaa !70
  %1496 = getelementptr inbounds ptr, ptr %1493, i64 3
  store ptr %122, ptr %1496, align 8, !tbaa !70
  %1497 = getelementptr inbounds [4 x ptr], ptr %1461, i64 9
  store ptr %122, ptr %1497, align 8, !tbaa !70
  %1498 = getelementptr inbounds ptr, ptr %1497, i64 1
  store ptr %122, ptr %1498, align 8, !tbaa !70
  %1499 = getelementptr inbounds ptr, ptr %1497, i64 2
  store ptr null, ptr %1499, align 8, !tbaa !70
  %1500 = getelementptr inbounds ptr, ptr %1497, i64 3
  store ptr %122, ptr %1500, align 8, !tbaa !70
  call void @llvm.lifetime.start.p0(ptr %124) #5
  call void @llvm.lifetime.start.p0(ptr %125) #5
  call void @llvm.lifetime.start.p0(ptr %126) #5
  %1501 = load ptr, ptr %121, align 8, !tbaa !70
  store ptr %6, ptr %1501, align 8, !tbaa !68
  store ptr %6, ptr %85, align 8, !tbaa !68
  store ptr @g_3, ptr @g_144, align 8, !tbaa !52
  %1502 = getelementptr inbounds [9 x %struct.S1], ptr %25, i64 0, i64 4
  %1503 = getelementptr inbounds nuw %struct.S1, ptr %1502, i32 0, i32 1
  %1504 = getelementptr inbounds [10 x [4 x %struct.S0]], ptr %117, i64 0, i64 0
  %1505 = getelementptr inbounds [4 x %struct.S0], ptr %1504, i64 0, i64 0
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1503, ptr align 16 %1505, i64 4, i1 false), !tbaa.struct !96
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %4, align 8
  store i32 1, ptr %54, align 4
  call void @llvm.lifetime.end.p0(ptr %126) #5
  call void @llvm.lifetime.end.p0(ptr %125) #5
  call void @llvm.lifetime.end.p0(ptr %124) #5
  call void @llvm.lifetime.end.p0(ptr %123) #5
  call void @llvm.lifetime.end.p0(ptr %122) #5
  call void @llvm.lifetime.end.p0(ptr %121) #5
  call void @llvm.lifetime.end.p0(ptr %120) #5
  br label %1506

1506:                                             ; preds = %1259, %1257
  call void @llvm.lifetime.end.p0(ptr %119) #5
  call void @llvm.lifetime.end.p0(ptr %118) #5
  call void @llvm.lifetime.end.p0(ptr %117) #5
  call void @llvm.lifetime.end.p0(ptr %116) #5
  call void @llvm.lifetime.end.p0(ptr %115) #5
  br label %2017

1507:                                             ; preds = %1178
  store i16 26, ptr %26, align 2, !tbaa !18
  br label %1508

1508:                                             ; preds = %2013, %1507
  %1509 = load i16, ptr %26, align 2, !tbaa !18
  %1510 = sext i16 %1509 to i32
  %1511 = icmp sle i32 %1510, 17
  br i1 %1511, label %1512, label %2016

1512:                                             ; preds = %1508
  call void @llvm.lifetime.start.p0(ptr %127) #5
  store i32 -1897354391, ptr %127, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %128) #5
  store i32 679414599, ptr %128, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %129) #5
  %1513 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 1
  store ptr %1513, ptr %129, align 8, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %130) #5
  store ptr %28, ptr %130, align 8, !tbaa !94
  %1514 = getelementptr inbounds ptr, ptr %130, i64 1
  store ptr %28, ptr %1514, align 8, !tbaa !94
  %1515 = getelementptr inbounds ptr, ptr %130, i64 2
  store ptr %28, ptr %1515, align 8, !tbaa !94
  %1516 = getelementptr inbounds ptr, ptr %130, i64 3
  store ptr %28, ptr %1516, align 8, !tbaa !94
  %1517 = getelementptr inbounds ptr, ptr %130, i64 4
  store ptr %28, ptr %1517, align 8, !tbaa !94
  %1518 = getelementptr inbounds ptr, ptr %130, i64 5
  store ptr %28, ptr %1518, align 8, !tbaa !94
  %1519 = getelementptr inbounds ptr, ptr %130, i64 6
  store ptr %28, ptr %1519, align 8, !tbaa !94
  call void @llvm.lifetime.start.p0(ptr %131) #5
  store i32 -1174523618, ptr %131, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %132) #5
  store i32 1242662848, ptr %132, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %133) #5
  store i32 0, ptr %133, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %134) #5
  store i32 -141829466, ptr %134, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %135) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %135, ptr align 16 @__const.func_39.l_327, i64 36, i1 false)
  call void @llvm.lifetime.start.p0(ptr %136) #5
  store i8 -2, ptr %136, align 1, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %137) #5
  store i32 -178728038, ptr %137, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %138) #5
  call void @llvm.memset.p0.i64(ptr align 8 %138, i8 0, i64 40, i1 false)
  %1520 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %138, i32 0, i32 0
  store i64 5338402528608397725, ptr %1520, align 8
  %1521 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %138, i32 0, i32 2
  store i32 769369823, ptr %1521, align 4
  %1522 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %138, i32 0, i32 5
  store i32 -566577362, ptr %1522, align 4
  %1523 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %138, i32 0, i32 6
  store i64 -2021586300069743652, ptr %1523, align 8
  %1524 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %138, i32 0, i32 7
  store i16 -16752, ptr %1524, align 8
  %1525 = getelementptr inbounds { i64, %struct.S0, i32, i8, [3 x i8], i32, i64, i16, i16, i32 }, ptr %138, i32 0, i32 8
  store i16 -24108, ptr %1525, align 2
  call void @llvm.lifetime.start.p0(ptr %139) #5
  %1526 = load ptr, ptr %85, align 8, !tbaa !68
  store ptr null, ptr %1526, align 8, !tbaa !52
  %1527 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 12), align 4, !tbaa !26
  %1528 = load ptr, ptr @g_148, align 8, !tbaa !54
  %1529 = load i64, ptr %1528, align 8, !tbaa !16
  %1530 = xor i64 %1529, -1
  %1531 = trunc i64 %1530 to i32
  %1532 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 0
  %1533 = getelementptr inbounds [1 x i32], ptr %1532, i64 0, i64 0
  %1534 = load i32, ptr %1533, align 4, !tbaa !9
  %1535 = sext i32 %1534 to i64
  %1536 = and i64 %1535, 0
  %1537 = icmp ne i64 %1536, 0
  br i1 %1537, label %1574, label %1538

1538:                                             ; preds = %1512
  %1539 = load i32, ptr %7, align 4, !tbaa !9
  %1540 = load i32, ptr %127, align 4, !tbaa !9
  %1541 = icmp ne i32 %1540, 0
  br i1 %1541, label %1550, label %1542

1542:                                             ; preds = %1538
  %1543 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 12), align 4, !tbaa !26
  %1544 = trunc i32 %1543 to i8
  %1545 = load i32, ptr %127, align 4, !tbaa !9
  %1546 = trunc i32 %1545 to i8
  %1547 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %1544, i8 noundef zeroext %1546)
  %1548 = zext i8 %1547 to i32
  %1549 = icmp ne i32 %1548, 0
  br label %1550

1550:                                             ; preds = %1542, %1538
  %1551 = phi i1 [ true, %1538 ], [ %1549, %1542 ]
  %1552 = zext i1 %1551 to i32
  %1553 = sext i32 %1552 to i64
  %1554 = icmp ule i64 %1553, 1
  %1555 = zext i1 %1554 to i32
  %1556 = sext i32 %1555 to i64
  %1557 = icmp uge i64 %1556, 4294967295
  %1558 = zext i1 %1557 to i32
  %1559 = load i32, ptr %58, align 4, !tbaa !9
  %1560 = icmp ne i32 %1558, %1559
  %1561 = zext i1 %1560 to i32
  %1562 = trunc i32 %1561 to i8
  %1563 = load i32, ptr @g_3, align 4, !tbaa !9
  %1564 = trunc i32 %1563 to i8
  %1565 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %1562, i8 noundef zeroext %1564)
  %1566 = zext i8 %1565 to i32
  %1567 = load i32, ptr %7, align 4, !tbaa !9
  %1568 = icmp slt i32 %1566, %1567
  %1569 = zext i1 %1568 to i32
  %1570 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), align 4, !tbaa !9
  %1571 = icmp sgt i32 %1569, %1570
  %1572 = zext i1 %1571 to i32
  %1573 = icmp sgt i32 %1539, %1572
  br label %1574

1574:                                             ; preds = %1550, %1512
  %1575 = phi i1 [ true, %1512 ], [ %1573, %1550 ]
  %1576 = zext i1 %1575 to i32
  %1577 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %1531, i32 noundef %1576)
  %1578 = trunc i32 %1577 to i8
  %1579 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %1578, i8 noundef signext 5)
  %1580 = sext i8 %1579 to i32
  %1581 = icmp eq i32 %1527, %1580
  %1582 = zext i1 %1581 to i32
  %1583 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 136), align 8, !tbaa !9
  %1584 = and i32 %1582, %1583
  %1585 = icmp ne i32 %1584, 0
  br i1 %1585, label %1586, label %1601

1586:                                             ; preds = %1574
  call void @llvm.lifetime.start.p0(ptr %140) #5
  store ptr null, ptr %140, align 8, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %141) #5
  call void @llvm.lifetime.start.p0(ptr %142) #5
  store i32 0, ptr %142, align 4, !tbaa !9
  br label %1587

1587:                                             ; preds = %1594, %1586
  %1588 = load i32, ptr %142, align 4, !tbaa !9
  %1589 = icmp slt i32 %1588, 8
  br i1 %1589, label %1590, label %1597

1590:                                             ; preds = %1587
  %1591 = load i32, ptr %142, align 4, !tbaa !9
  %1592 = sext i32 %1591 to i64
  %1593 = getelementptr inbounds [8 x ptr], ptr %141, i64 0, i64 %1592
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), ptr %1593, align 8, !tbaa !57
  br label %1594

1594:                                             ; preds = %1590
  %1595 = load i32, ptr %142, align 4, !tbaa !9
  %1596 = add nsw i32 %1595, 1
  store i32 %1596, ptr %142, align 4, !tbaa !9
  br label %1587, !llvm.loop !115

1597:                                             ; preds = %1587
  %1598 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 8), align 2, !tbaa !18
  %1599 = sext i16 %1598 to i32
  store i32 %1599, ptr %128, align 4, !tbaa !9
  %1600 = load ptr, ptr %69, align 8, !tbaa !52
  store i32 %1599, ptr %1600, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %142) #5
  call void @llvm.lifetime.end.p0(ptr %141) #5
  call void @llvm.lifetime.end.p0(ptr %140) #5
  br label %1613

1601:                                             ; preds = %1574
  %1602 = load ptr, ptr %85, align 8, !tbaa !68
  store ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), ptr %1602, align 8, !tbaa !52
  %1603 = load ptr, ptr %6, align 8, !tbaa !52
  %1604 = load ptr, ptr %85, align 8, !tbaa !68
  store ptr %1603, ptr %1604, align 8, !tbaa !52
  %1605 = load i32, ptr %127, align 4, !tbaa !9
  %1606 = trunc i32 %1605 to i8
  %1607 = call zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext 1, i8 noundef zeroext %1606)
  %1608 = zext i8 %1607 to i32
  %1609 = load ptr, ptr %59, align 8, !tbaa !68
  %1610 = load ptr, ptr %1609, align 8, !tbaa !52
  store i32 %1608, ptr %1610, align 4, !tbaa !9
  %1611 = load i32, ptr %86, align 4, !tbaa !9
  %1612 = add i32 %1611, 1
  store i32 %1612, ptr %86, align 4, !tbaa !9
  br label %1613

1613:                                             ; preds = %1601, %1597
  %1614 = load ptr, ptr %129, align 8, !tbaa !65
  %1615 = icmp ne ptr null, %1614
  %1616 = zext i1 %1615 to i32
  %1617 = load ptr, ptr %69, align 8, !tbaa !52
  %1618 = load i32, ptr %1617, align 4, !tbaa !9
  %1619 = xor i32 %1618, -1
  %1620 = icmp ne i32 %1619, 0
  br i1 %1620, label %1622, label %1621

1621:                                             ; preds = %1613
  br label %1622

1622:                                             ; preds = %1621, %1613
  %1623 = phi i1 [ true, %1613 ], [ true, %1621 ]
  %1624 = zext i1 %1623 to i32
  %1625 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef 0, i32 noundef %1624)
  %1626 = icmp ne i32 %1625, 0
  br i1 %1626, label %1667, label %1627

1627:                                             ; preds = %1622
  %1628 = load i8, ptr %87, align 1, !tbaa !37
  %1629 = add i8 %1628, -1
  store i8 %1629, ptr %87, align 1, !tbaa !37
  %1630 = zext i8 %1629 to i32
  %1631 = load i64, ptr %5, align 8, !tbaa !16
  %1632 = load i16, ptr %62, align 2, !tbaa !18
  %1633 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %1632, i32 noundef 13)
  %1634 = sext i16 %1633 to i32
  %1635 = load i32, ptr %127, align 4, !tbaa !9
  %1636 = zext i32 %1635 to i64
  %1637 = load i64, ptr %5, align 8, !tbaa !16
  %1638 = icmp ne i64 %1636, %1637
  %1639 = zext i1 %1638 to i32
  %1640 = trunc i32 %1639 to i16
  %1641 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %1640, i32 noundef 12)
  %1642 = sext i16 %1641 to i32
  %1643 = icmp ne i32 %1642, 0
  br i1 %1643, label %1647, label %1644

1644:                                             ; preds = %1627
  %1645 = load i32, ptr %127, align 4, !tbaa !9
  %1646 = icmp ne i32 %1645, 0
  br label %1647

1647:                                             ; preds = %1644, %1627
  %1648 = phi i1 [ true, %1627 ], [ %1646, %1644 ]
  %1649 = zext i1 %1648 to i32
  %1650 = trunc i32 %1649 to i8
  %1651 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 1
  %1652 = getelementptr inbounds [1 x i32], ptr %1651, i64 0, i64 0
  %1653 = load i32, ptr %1652, align 4, !tbaa !9
  %1654 = trunc i32 %1653 to i8
  %1655 = call zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %1650, i8 noundef zeroext %1654)
  %1656 = load i64, ptr %5, align 8, !tbaa !16
  %1657 = trunc i64 %1656 to i8
  %1658 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %1655, i8 noundef zeroext %1657)
  %1659 = zext i8 %1658 to i32
  %1660 = icmp sgt i32 %1634, %1659
  %1661 = zext i1 %1660 to i32
  %1662 = load ptr, ptr %28, align 8, !tbaa !92
  store ptr %1662, ptr %14, align 8, !tbaa !92
  %1663 = icmp eq ptr %1662, null
  %1664 = zext i1 %1663 to i32
  %1665 = icmp ne i32 %1630, %1664
  %1666 = zext i1 %1665 to i32
  br i1 true, label %1667, label %1879

1667:                                             ; preds = %1647, %1622
  call void @llvm.lifetime.start.p0(ptr %143) #5
  store i64 -7, ptr %143, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %144) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), ptr %144, align 8, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %145) #5
  %1668 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %1669 = getelementptr inbounds [6 x ptr], ptr %1668, i64 0, i64 4
  store ptr %1669, ptr %145, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %146) #5
  store ptr null, ptr %146, align 8, !tbaa !52
  %1670 = getelementptr inbounds ptr, ptr %146, i64 1
  store ptr %78, ptr %1670, align 8, !tbaa !52
  %1671 = getelementptr inbounds ptr, ptr %146, i64 2
  store ptr null, ptr %1671, align 8, !tbaa !52
  %1672 = getelementptr inbounds ptr, ptr %146, i64 3
  store ptr null, ptr %1672, align 8, !tbaa !52
  %1673 = getelementptr inbounds ptr, ptr %146, i64 4
  store ptr %78, ptr %1673, align 8, !tbaa !52
  %1674 = getelementptr inbounds [1 x [5 x ptr]], ptr %146, i64 1
  store ptr %78, ptr %1674, align 8, !tbaa !52
  %1675 = getelementptr inbounds ptr, ptr %1674, i64 1
  store ptr null, ptr %1675, align 8, !tbaa !52
  %1676 = getelementptr inbounds ptr, ptr %1674, i64 2
  store ptr null, ptr %1676, align 8, !tbaa !52
  %1677 = getelementptr inbounds ptr, ptr %1674, i64 3
  store ptr %78, ptr %1677, align 8, !tbaa !52
  %1678 = getelementptr inbounds ptr, ptr %1674, i64 4
  store ptr null, ptr %1678, align 8, !tbaa !52
  %1679 = getelementptr inbounds [1 x [5 x ptr]], ptr %146, i64 2
  store ptr %78, ptr %1679, align 8, !tbaa !52
  %1680 = getelementptr inbounds ptr, ptr %1679, i64 1
  store ptr %78, ptr %1680, align 8, !tbaa !52
  %1681 = getelementptr inbounds ptr, ptr %1679, i64 2
  store ptr %11, ptr %1681, align 8, !tbaa !52
  %1682 = getelementptr inbounds ptr, ptr %1679, i64 3
  store ptr %78, ptr %1682, align 8, !tbaa !52
  %1683 = getelementptr inbounds ptr, ptr %1679, i64 4
  store ptr %78, ptr %1683, align 8, !tbaa !52
  %1684 = getelementptr inbounds [1 x [5 x ptr]], ptr %146, i64 3
  store ptr null, ptr %1684, align 8, !tbaa !52
  %1685 = getelementptr inbounds ptr, ptr %1684, i64 1
  store ptr %78, ptr %1685, align 8, !tbaa !52
  %1686 = getelementptr inbounds ptr, ptr %1684, i64 2
  store ptr null, ptr %1686, align 8, !tbaa !52
  %1687 = getelementptr inbounds ptr, ptr %1684, i64 3
  store ptr null, ptr %1687, align 8, !tbaa !52
  %1688 = getelementptr inbounds ptr, ptr %1684, i64 4
  store ptr %78, ptr %1688, align 8, !tbaa !52
  %1689 = getelementptr inbounds [1 x [5 x ptr]], ptr %146, i64 4
  store ptr %78, ptr %1689, align 8, !tbaa !52
  %1690 = getelementptr inbounds ptr, ptr %1689, i64 1
  store ptr null, ptr %1690, align 8, !tbaa !52
  %1691 = getelementptr inbounds ptr, ptr %1689, i64 2
  store ptr null, ptr %1691, align 8, !tbaa !52
  %1692 = getelementptr inbounds ptr, ptr %1689, i64 3
  store ptr %78, ptr %1692, align 8, !tbaa !52
  %1693 = getelementptr inbounds ptr, ptr %1689, i64 4
  store ptr null, ptr %1693, align 8, !tbaa !52
  %1694 = getelementptr inbounds [1 x [5 x ptr]], ptr %146, i64 5
  store ptr %78, ptr %1694, align 8, !tbaa !52
  %1695 = getelementptr inbounds ptr, ptr %1694, i64 1
  store ptr %78, ptr %1695, align 8, !tbaa !52
  %1696 = getelementptr inbounds ptr, ptr %1694, i64 2
  store ptr %11, ptr %1696, align 8, !tbaa !52
  %1697 = getelementptr inbounds ptr, ptr %1694, i64 3
  store ptr %78, ptr %1697, align 8, !tbaa !52
  %1698 = getelementptr inbounds ptr, ptr %1694, i64 4
  store ptr %78, ptr %1698, align 8, !tbaa !52
  %1699 = getelementptr inbounds [1 x [5 x ptr]], ptr %146, i64 6
  store ptr null, ptr %1699, align 8, !tbaa !52
  %1700 = getelementptr inbounds ptr, ptr %1699, i64 1
  store ptr %78, ptr %1700, align 8, !tbaa !52
  %1701 = getelementptr inbounds ptr, ptr %1699, i64 2
  store ptr null, ptr %1701, align 8, !tbaa !52
  %1702 = getelementptr inbounds ptr, ptr %1699, i64 3
  store ptr null, ptr %1702, align 8, !tbaa !52
  %1703 = getelementptr inbounds ptr, ptr %1699, i64 4
  store ptr %78, ptr %1703, align 8, !tbaa !52
  %1704 = getelementptr inbounds [1 x [5 x ptr]], ptr %146, i64 7
  store ptr %78, ptr %1704, align 8, !tbaa !52
  %1705 = getelementptr inbounds ptr, ptr %1704, i64 1
  store ptr null, ptr %1705, align 8, !tbaa !52
  %1706 = getelementptr inbounds ptr, ptr %1704, i64 2
  store ptr null, ptr %1706, align 8, !tbaa !52
  %1707 = getelementptr inbounds ptr, ptr %1704, i64 3
  store ptr %78, ptr %1707, align 8, !tbaa !52
  %1708 = getelementptr inbounds ptr, ptr %1704, i64 4
  store ptr null, ptr %1708, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %147) #5
  store i32 496269958, ptr %147, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %148) #5
  store ptr %23, ptr %148, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %149) #5
  call void @llvm.lifetime.start.p0(ptr %150) #5
  call void @llvm.lifetime.start.p0(ptr %151) #5
  %1709 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 124), align 4, !tbaa !9
  %1710 = load i32, ptr %7, align 4, !tbaa !9
  %1711 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 24), align 8, !tbaa !29
  %1712 = icmp ule i64 4, %1711
  %1713 = zext i1 %1712 to i32
  %1714 = trunc i32 %1713 to i16
  %1715 = load i32, ptr %7, align 4, !tbaa !9
  %1716 = trunc i32 %1715 to i16
  %1717 = call zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %1714, i16 noundef zeroext %1716)
  %1718 = zext i16 %1717 to i64
  %1719 = load i64, ptr %143, align 8, !tbaa !16
  %1720 = and i64 %1719, %1718
  store i64 %1720, ptr %143, align 8, !tbaa !16
  %1721 = getelementptr inbounds [6 x i64], ptr %15, i64 0, i64 3
  %1722 = load i64, ptr %1721, align 8, !tbaa !16
  %1723 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 32), align 8, !tbaa !30
  %1724 = sext i16 %1723 to i32
  %1725 = trunc i32 %1724 to i16
  %1726 = load ptr, ptr %144, align 8, !tbaa !57
  store i16 %1725, ptr %1726, align 2, !tbaa !18
  %1727 = sext i16 %1725 to i64
  %1728 = icmp ugt i64 %1722, %1727
  %1729 = zext i1 %1728 to i32
  %1730 = load i64, ptr %5, align 8, !tbaa !16
  %1731 = trunc i64 %1730 to i32
  %1732 = load ptr, ptr %69, align 8, !tbaa !52
  %1733 = load i32, ptr %1732, align 4, !tbaa !9
  %1734 = xor i32 %1733, 0
  store i32 %1734, ptr %1732, align 4, !tbaa !9
  %1735 = sext i32 %1734 to i64
  %1736 = and i64 %1735, 145
  %1737 = getelementptr inbounds [10 x [6 x ptr]], ptr %19, i64 0, i64 4
  %1738 = getelementptr inbounds [6 x ptr], ptr %1737, i64 0, i64 1
  %1739 = load ptr, ptr %1738, align 8, !tbaa !52
  %1740 = load ptr, ptr %85, align 8, !tbaa !68
  store ptr %1739, ptr %1740, align 8, !tbaa !52
  %1741 = load ptr, ptr %145, align 8, !tbaa !68
  store ptr %1739, ptr %1741, align 8, !tbaa !52
  %1742 = load ptr, ptr %6, align 8, !tbaa !52
  %1743 = icmp ne ptr %1739, %1742
  %1744 = zext i1 %1743 to i32
  %1745 = load i8, ptr %136, align 1, !tbaa !37
  %1746 = add i8 %1745, 1
  store i8 %1746, ptr %136, align 1, !tbaa !37
  %1747 = zext i8 %1746 to i16
  %1748 = call zeroext i16 @safe_unary_minus_func_uint16_t_u(i16 noundef zeroext %1747)
  %1749 = zext i16 %1748 to i32
  %1750 = icmp ne i32 %1744, %1749
  %1751 = zext i1 %1750 to i32
  %1752 = trunc i32 %1751 to i8
  %1753 = load ptr, ptr %144, align 8, !tbaa !57
  %1754 = icmp ne ptr null, %1753
  %1755 = zext i1 %1754 to i32
  %1756 = trunc i32 %1755 to i8
  %1757 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %1752, i8 noundef zeroext %1756)
  %1758 = zext i8 %1757 to i32
  %1759 = load i32, ptr %7, align 4, !tbaa !9
  %1760 = icmp sge i32 %1758, %1759
  %1761 = zext i1 %1760 to i32
  %1762 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 2), align 2, !tbaa !18
  %1763 = sext i16 %1762 to i32
  %1764 = icmp slt i32 %1761, %1763
  %1765 = zext i1 %1764 to i32
  %1766 = sext i32 %1765 to i64
  %1767 = icmp sge i64 %1736, %1766
  %1768 = zext i1 %1767 to i32
  %1769 = trunc i32 %1768 to i16
  %1770 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  %1771 = sext i16 %1770 to i32
  %1772 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %1769, i32 noundef %1771)
  %1773 = sext i16 %1772 to i32
  %1774 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %1731, i32 noundef %1773)
  %1775 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 7
  %1776 = load i16, ptr %1775, align 2, !tbaa !31
  %1777 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 48), align 16, !tbaa !9
  %1778 = xor i32 %1777, 0
  store i32 %1778, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 48), align 16, !tbaa !9
  %1779 = sext i32 %1778 to i64
  %1780 = load i64, ptr %5, align 8, !tbaa !16
  %1781 = icmp slt i64 %1779, %1780
  %1782 = zext i1 %1781 to i32
  %1783 = load ptr, ptr @g_233, align 8, !tbaa !68
  %1784 = load ptr, ptr %1783, align 8, !tbaa !52
  %1785 = load i32, ptr %1784, align 4, !tbaa !9
  %1786 = or i32 %1782, %1785
  %1787 = load ptr, ptr %22, align 8, !tbaa !52
  store i32 %1786, ptr %1787, align 4, !tbaa !9
  %1788 = load ptr, ptr %69, align 8, !tbaa !52
  %1789 = load i32, ptr %1788, align 4, !tbaa !9
  %1790 = load ptr, ptr %148, align 8, !tbaa !73
  store ptr @g_44, ptr %1790, align 8, !tbaa !54
  store ptr @g_44, ptr @g_337, align 8, !tbaa !54
  %1791 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 116), align 4, !tbaa !9
  %1792 = xor i32 %1791, 1
  store i32 %1792, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 116), align 4, !tbaa !9
  %1793 = sext i32 %1792 to i64
  %1794 = or i64 35108, %1793
  %1795 = trunc i64 %1794 to i32
  store i32 %1795, ptr %58, align 4, !tbaa !9
  %1796 = trunc i32 %1795 to i16
  %1797 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext -25789, i16 noundef signext %1796)
  %1798 = sext i16 %1797 to i32
  %1799 = icmp ne i32 %1798, 0
  br i1 %1799, label %1800, label %1867

1800:                                             ; preds = %1667
  %1801 = load ptr, ptr @g_337, align 8, !tbaa !54
  %1802 = load i64, ptr %1801, align 8, !tbaa !16
  %1803 = load ptr, ptr @g_233, align 8, !tbaa !68
  %1804 = load ptr, ptr %1803, align 8, !tbaa !52
  %1805 = load i32, ptr %1804, align 4, !tbaa !9
  %1806 = load i32, ptr %7, align 4, !tbaa !9
  %1807 = sext i32 %1806 to i64
  %1808 = load i32, ptr %7, align 4, !tbaa !9
  %1809 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext 1, i32 noundef %1808)
  %1810 = zext i16 %1809 to i64
  %1811 = load i64, ptr @g_44, align 8, !tbaa !16
  %1812 = or i64 %1810, %1811
  %1813 = trunc i64 %1812 to i16
  %1814 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 10), align 2, !tbaa !18
  %1815 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %1813, i16 noundef signext %1814)
  %1816 = sext i16 %1815 to i64
  %1817 = or i64 %1816, 0
  %1818 = or i64 %1807, %1817
  %1819 = trunc i64 %1818 to i32
  %1820 = call i32 @safe_mod_func_uint32_t_u_u(i32 noundef %1805, i32 noundef %1819)
  %1821 = zext i32 %1820 to i64
  %1822 = load i64, ptr %5, align 8, !tbaa !16
  %1823 = icmp sge i64 %1821, %1822
  %1824 = zext i1 %1823 to i32
  %1825 = trunc i32 %1824 to i16
  %1826 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %1825, i32 noundef 8)
  %1827 = sext i16 %1826 to i64
  %1828 = icmp ne i64 %1827, -8
  %1829 = zext i1 %1828 to i32
  %1830 = sext i32 %1829 to i64
  %1831 = icmp sle i64 %1802, %1830
  %1832 = zext i1 %1831 to i32
  %1833 = load i64, ptr %5, align 8, !tbaa !16
  %1834 = icmp ne i64 %1833, 0
  br i1 %1834, label %1835, label %1840

1835:                                             ; preds = %1800
  %1836 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 6
  %1837 = load i16, ptr %1836, align 8, !tbaa !30
  %1838 = sext i16 %1837 to i32
  %1839 = icmp ne i32 %1838, 0
  br label %1840

1840:                                             ; preds = %1835, %1800
  %1841 = phi i1 [ false, %1800 ], [ %1839, %1835 ]
  %1842 = zext i1 %1841 to i32
  %1843 = load i32, ptr %134, align 4, !tbaa !9
  %1844 = and i32 %1843, %1842
  store i32 %1844, ptr %134, align 4, !tbaa !9
  %1845 = load ptr, ptr @g_233, align 8, !tbaa !68
  %1846 = load ptr, ptr %1845, align 8, !tbaa !52
  %1847 = load i32, ptr %1846, align 4, !tbaa !9
  %1848 = xor i32 %1844, %1847
  %1849 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 7
  %1850 = load i16, ptr %1849, align 2, !tbaa !31
  %1851 = sext i16 %1850 to i32
  %1852 = icmp uge i32 %1848, %1851
  %1853 = zext i1 %1852 to i32
  %1854 = sext i32 %1853 to i64
  %1855 = call i64 @safe_add_func_int64_t_s_s(i64 noundef %1854, i64 noundef -10)
  %1856 = load i32, ptr %7, align 4, !tbaa !9
  %1857 = sext i32 %1856 to i64
  %1858 = call i64 @safe_div_func_int64_t_s_s(i64 noundef %1855, i64 noundef %1857)
  %1859 = load i32, ptr @g_3, align 4, !tbaa !9
  %1860 = sext i32 %1859 to i64
  %1861 = icmp sgt i64 %1858, %1860
  %1862 = zext i1 %1861 to i32
  %1863 = load i64, ptr %89, align 8, !tbaa !16
  %1864 = trunc i64 %1863 to i32
  %1865 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %1862, i32 noundef %1864)
  %1866 = icmp ne i32 %1865, 0
  br label %1867

1867:                                             ; preds = %1840, %1667
  %1868 = phi i1 [ false, %1667 ], [ %1866, %1840 ]
  %1869 = zext i1 %1868 to i32
  %1870 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 16), align 8, !tbaa !27
  %1871 = sext i8 %1870 to i32
  %1872 = icmp eq i32 %1869, %1871
  %1873 = zext i1 %1872 to i32
  %1874 = icmp sgt i32 %1789, %1873
  %1875 = zext i1 %1874 to i32
  %1876 = load i32, ptr %132, align 4, !tbaa !9
  %1877 = and i32 %1876, %1875
  store i32 %1877, ptr %132, align 4, !tbaa !9
  %1878 = load ptr, ptr %145, align 8, !tbaa !68
  store ptr @g_3, ptr %1878, align 8, !tbaa !52
  call void @llvm.lifetime.end.p0(ptr %151) #5
  call void @llvm.lifetime.end.p0(ptr %150) #5
  call void @llvm.lifetime.end.p0(ptr %149) #5
  call void @llvm.lifetime.end.p0(ptr %148) #5
  call void @llvm.lifetime.end.p0(ptr %147) #5
  call void @llvm.lifetime.end.p0(ptr %146) #5
  call void @llvm.lifetime.end.p0(ptr %145) #5
  call void @llvm.lifetime.end.p0(ptr %144) #5
  call void @llvm.lifetime.end.p0(ptr %143) #5
  br label %1938

1879:                                             ; preds = %1647
  call void @llvm.lifetime.start.p0(ptr %152) #5
  store ptr null, ptr %152, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %153) #5
  %1880 = getelementptr inbounds [3 x [1 x i8]], ptr %60, i64 0, i64 1
  %1881 = getelementptr inbounds [1 x i8], ptr %1880, i64 0, i64 0
  store ptr %1881, ptr %153, align 8, !tbaa !14
  %1882 = load i8, ptr %136, align 1, !tbaa !37
  %1883 = icmp ne i8 %1882, 0
  br i1 %1883, label %1884, label %1885

1884:                                             ; preds = %1879
  store i32 44, ptr %54, align 4
  br label %1935

1885:                                             ; preds = %1879
  %1886 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 36), align 4, !tbaa !32
  %1887 = trunc i32 %1886 to i16
  %1888 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext 1, i16 noundef signext %1887)
  %1889 = sext i16 %1888 to i32
  %1890 = load ptr, ptr @g_148, align 8, !tbaa !54
  %1891 = load i64, ptr %1890, align 8, !tbaa !16
  %1892 = trunc i64 %1891 to i16
  %1893 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %1892, i32 noundef 11)
  %1894 = sext i16 %1893 to i32
  %1895 = icmp ne i32 %1894, 0
  br i1 %1895, label %1900, label %1896

1896:                                             ; preds = %1885
  %1897 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 16), align 8, !tbaa !27
  %1898 = sext i8 %1897 to i32
  %1899 = icmp ne i32 %1898, 0
  br label %1900

1900:                                             ; preds = %1896, %1885
  %1901 = phi i1 [ true, %1885 ], [ %1899, %1896 ]
  %1902 = zext i1 %1901 to i32
  %1903 = icmp slt i32 %1889, %1902
  %1904 = zext i1 %1903 to i32
  %1905 = sext i32 %1904 to i64
  %1906 = load i32, ptr %131, align 4, !tbaa !9
  %1907 = load i16, ptr @g_61, align 2, !tbaa !18
  %1908 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 80), align 8, !tbaa !9
  store i32 %1908, ptr %134, align 4, !tbaa !9
  %1909 = trunc i32 %1908 to i16
  %1910 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %1907, i16 noundef signext %1909)
  %1911 = sext i16 %1910 to i32
  %1912 = icmp sle i32 %1906, %1911
  %1913 = zext i1 %1912 to i32
  %1914 = load ptr, ptr %153, align 8, !tbaa !14
  store i8 123, ptr %1914, align 1, !tbaa !37
  %1915 = load i8, ptr %136, align 1, !tbaa !37
  %1916 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext 123, i8 noundef signext %1915)
  %1917 = sext i8 %1916 to i64
  %1918 = icmp eq i64 %1917, 222
  %1919 = zext i1 %1918 to i32
  %1920 = trunc i32 %1919 to i8
  %1921 = load i64, ptr %5, align 8, !tbaa !16
  %1922 = trunc i64 %1921 to i32
  %1923 = call zeroext i8 @safe_rshift_func_uint8_t_u_u(i8 noundef zeroext %1920, i32 noundef %1922)
  %1924 = zext i8 %1923 to i16
  %1925 = load i32, ptr %128, align 4, !tbaa !9
  %1926 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %1924, i32 noundef %1925)
  %1927 = sext i16 %1926 to i32
  %1928 = and i32 %1913, %1927
  %1929 = sext i32 %1928 to i64
  %1930 = or i64 %1929, 1
  %1931 = icmp ule i64 %1905, %1930
  %1932 = zext i1 %1931 to i32
  %1933 = load i32, ptr %58, align 4, !tbaa !9
  %1934 = and i32 %1933, %1932
  store i32 %1934, ptr %58, align 4, !tbaa !9
  store i32 0, ptr %54, align 4
  br label %1935

1935:                                             ; preds = %1900, %1884
  call void @llvm.lifetime.end.p0(ptr %153) #5
  call void @llvm.lifetime.end.p0(ptr %152) #5
  %1936 = load i32, ptr %54, align 4
  switch i32 %1936, label %2010 [
    i32 0, label %1937
  ]

1937:                                             ; preds = %1935
  br label %1938

1938:                                             ; preds = %1937, %1867
  %1939 = getelementptr inbounds [3 x [1 x i8]], ptr %60, i64 0, i64 2
  %1940 = getelementptr inbounds [1 x i8], ptr %1939, i64 0, i64 0
  %1941 = load i8, ptr %1940, align 1, !tbaa !37
  %1942 = sext i8 %1941 to i32
  %1943 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 2
  %1944 = load i32, ptr %1943, align 4, !tbaa !26
  %1945 = load i32, ptr %128, align 4, !tbaa !9
  %1946 = load ptr, ptr @g_150, align 8, !tbaa !65
  %1947 = load i32, ptr %137, align 4, !tbaa !9
  %1948 = add i32 %1947, 1
  store i32 %1948, ptr %137, align 4, !tbaa !9
  %1949 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 1
  %1950 = getelementptr inbounds [1 x i32], ptr %1949, i64 0, i64 0
  %1951 = load i32, ptr %1950, align 4, !tbaa !9
  %1952 = load ptr, ptr %6, align 8, !tbaa !52
  %1953 = load ptr, ptr @g_233, align 8, !tbaa !68
  %1954 = load ptr, ptr %1953, align 8, !tbaa !52
  %1955 = icmp eq ptr %1952, %1954
  %1956 = zext i1 %1955 to i32
  %1957 = load i64, ptr %5, align 8, !tbaa !16
  %1958 = icmp eq i64 %1957, 0
  %1959 = zext i1 %1958 to i32
  %1960 = icmp ne i32 %1951, %1959
  %1961 = zext i1 %1960 to i32
  %1962 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 12), align 4, !tbaa !9
  %1963 = load ptr, ptr %59, align 8, !tbaa !68
  %1964 = load ptr, ptr %1963, align 8, !tbaa !52
  store i32 %1962, ptr %1964, align 4, !tbaa !9
  %1965 = trunc i32 %1962 to i8
  %1966 = load i32, ptr %7, align 4, !tbaa !9
  %1967 = trunc i32 %1966 to i8
  %1968 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %1965, i8 noundef signext %1967)
  %1969 = load i64, ptr %5, align 8, !tbaa !16
  %1970 = trunc i64 %1969 to i32
  %1971 = call signext i8 @safe_rshift_func_int8_t_s_s(i8 noundef signext %1968, i32 noundef %1970)
  %1972 = sext i8 %1971 to i64
  %1973 = load i64, ptr %40, align 8, !tbaa !16
  %1974 = icmp eq i64 %1972, %1973
  %1975 = zext i1 %1974 to i32
  %1976 = load i32, ptr @g_379, align 4, !tbaa !9
  %1977 = icmp sge i32 %1975, %1976
  %1978 = zext i1 %1977 to i32
  store i32 %1978, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 60), align 4, !tbaa !9
  %1979 = load i32, ptr %7, align 4, !tbaa !9
  %1980 = icmp ult i32 %1947, %1979
  %1981 = zext i1 %1980 to i32
  %1982 = sext i32 %1981 to i64
  %1983 = and i64 %1982, 7
  %1984 = load i64, ptr %5, align 8, !tbaa !16
  %1985 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %1984, i64 noundef 4816552273194479259)
  %1986 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext 1, i32 noundef 2)
  %1987 = sext i8 %1986 to i64
  %1988 = icmp eq i64 %1987, 1
  %1989 = zext i1 %1988 to i32
  %1990 = trunc i32 %1989 to i16
  %1991 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext -1, i16 noundef signext %1990)
  %1992 = load i32, ptr %132, align 4, !tbaa !9
  %1993 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 20), align 4, !tbaa !28
  %1994 = icmp ne i32 %1992, %1993
  %1995 = zext i1 %1994 to i32
  %1996 = trunc i32 %1995 to i8
  %1997 = load i32, ptr %63, align 4, !tbaa !9
  %1998 = trunc i32 %1997 to i8
  %1999 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %1996, i8 noundef signext %1998)
  %2000 = sext i8 %1999 to i32
  %2001 = icmp sge i32 %1945, %2000
  %2002 = zext i1 %2001 to i32
  %2003 = icmp sgt i32 %1944, %2002
  %2004 = zext i1 %2003 to i32
  %2005 = icmp sgt i32 %1942, %2004
  %2006 = zext i1 %2005 to i32
  %2007 = load ptr, ptr %69, align 8, !tbaa !52
  %2008 = load i32, ptr %2007, align 4, !tbaa !9
  %2009 = or i32 %2008, %2006
  store i32 %2009, ptr %2007, align 4, !tbaa !9
  store i32 0, ptr %54, align 4
  br label %2010

2010:                                             ; preds = %1938, %1935
  call void @llvm.lifetime.end.p0(ptr %139) #5
  call void @llvm.lifetime.end.p0(ptr %138) #5
  call void @llvm.lifetime.end.p0(ptr %137) #5
  call void @llvm.lifetime.end.p0(ptr %136) #5
  call void @llvm.lifetime.end.p0(ptr %135) #5
  call void @llvm.lifetime.end.p0(ptr %134) #5
  call void @llvm.lifetime.end.p0(ptr %133) #5
  call void @llvm.lifetime.end.p0(ptr %132) #5
  call void @llvm.lifetime.end.p0(ptr %131) #5
  call void @llvm.lifetime.end.p0(ptr %130) #5
  call void @llvm.lifetime.end.p0(ptr %129) #5
  call void @llvm.lifetime.end.p0(ptr %128) #5
  call void @llvm.lifetime.end.p0(ptr %127) #5
  %2011 = load i32, ptr %54, align 4
  switch i32 %2011, label %2343 [
    i32 0, label %2012
    i32 44, label %2016
  ]

2012:                                             ; preds = %2010
  br label %2013

2013:                                             ; preds = %2012
  %2014 = load i16, ptr %26, align 2, !tbaa !18
  %2015 = add i16 %2014, -1
  store i16 %2015, ptr %26, align 2, !tbaa !18
  br label %1508, !llvm.loop !116

2016:                                             ; preds = %2010, %1508
  store i32 0, ptr %54, align 4
  br label %2017

2017:                                             ; preds = %2016, %1506, %1176
  call void @llvm.lifetime.end.p0(ptr %90) #5
  call void @llvm.lifetime.end.p0(ptr %89) #5
  call void @llvm.lifetime.end.p0(ptr %88) #5
  call void @llvm.lifetime.end.p0(ptr %87) #5
  call void @llvm.lifetime.end.p0(ptr %86) #5
  call void @llvm.lifetime.end.p0(ptr %85) #5
  call void @llvm.lifetime.end.p0(ptr %84) #5
  call void @llvm.lifetime.end.p0(ptr %83) #5
  call void @llvm.lifetime.end.p0(ptr %82) #5
  call void @llvm.lifetime.end.p0(ptr %81) #5
  call void @llvm.lifetime.end.p0(ptr %80) #5
  call void @llvm.lifetime.end.p0(ptr %79) #5
  call void @llvm.lifetime.end.p0(ptr %78) #5
  call void @llvm.lifetime.end.p0(ptr %77) #5
  call void @llvm.lifetime.end.p0(ptr %76) #5
  call void @llvm.lifetime.end.p0(ptr %75) #5
  call void @llvm.lifetime.end.p0(ptr %74) #5
  call void @llvm.lifetime.end.p0(ptr %73) #5
  call void @llvm.lifetime.end.p0(ptr %72) #5
  call void @llvm.lifetime.end.p0(ptr %71) #5
  call void @llvm.lifetime.end.p0(ptr %70) #5
  call void @llvm.lifetime.end.p0(ptr %69) #5
  %2018 = load i32, ptr %54, align 4
  switch i32 %2018, label %2329 [
    i32 0, label %2019
  ]

2019:                                             ; preds = %2017
  br label %2321

2020:                                             ; preds = %579
  call void @llvm.lifetime.start.p0(ptr %154) #5
  %2021 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 2
  store ptr %2021, ptr %154, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %155) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %155, ptr align 1 @__const.func_39.l_399, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %156) #5
  %2022 = getelementptr inbounds [3 x [1 x i8]], ptr %60, i64 0, i64 1
  %2023 = getelementptr inbounds [1 x i8], ptr %2022, i64 0, i64 0
  store ptr %2023, ptr %156, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %157) #5
  store i16 1, ptr %157, align 2, !tbaa !18
  call void @llvm.lifetime.start.p0(ptr %158) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %158, ptr align 16 @__const.func_39.l_456, i64 64, i1 false)
  call void @llvm.lifetime.start.p0(ptr %159) #5
  call void @llvm.lifetime.start.p0(ptr %160) #5
  call void @llvm.lifetime.start.p0(ptr %161) #5
  %2024 = load i32, ptr %7, align 4, !tbaa !9
  %2025 = load ptr, ptr %154, align 8, !tbaa !52
  store i32 %2024, ptr %2025, align 4, !tbaa !9
  %2026 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  store i64 26, ptr %2026, align 8, !tbaa !22
  br label %2027

2027:                                             ; preds = %2315, %2020
  %2028 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  %2029 = load i64, ptr %2028, align 8, !tbaa !22
  %2030 = icmp ult i64 %2029, 20
  br i1 %2030, label %2031, label %2319

2031:                                             ; preds = %2027
  call void @llvm.lifetime.start.p0(ptr %162) #5
  store ptr %64, ptr %162, align 8, !tbaa !117
  call void @llvm.lifetime.start.p0(ptr %163) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 2), ptr %163, align 8, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %164) #5
  call void @llvm.lifetime.start.p0(ptr %165) #5
  store ptr %156, ptr %165, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %166) #5
  store ptr null, ptr %166, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %167) #5
  %2032 = getelementptr inbounds [3 x [1 x i8]], ptr %60, i64 0, i64 1
  %2033 = getelementptr inbounds [1 x i8], ptr %2032, i64 0, i64 0
  store ptr %2033, ptr %167, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %168) #5
  store ptr %167, ptr %168, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %169) #5
  store i32 1205621611, ptr %169, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %170) #5
  store i32 -478179070, ptr %170, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %171) #5
  store i32 0, ptr %171, align 4, !tbaa !9
  br label %2034

2034:                                             ; preds = %2041, %2031
  %2035 = load i32, ptr %171, align 4, !tbaa !9
  %2036 = icmp slt i32 %2035, 1
  br i1 %2036, label %2037, label %2044

2037:                                             ; preds = %2034
  %2038 = load i32, ptr %171, align 4, !tbaa !9
  %2039 = sext i32 %2038 to i64
  %2040 = getelementptr inbounds [1 x ptr], ptr %164, i64 0, i64 %2039
  store ptr %163, ptr %2040, align 8, !tbaa !117
  br label %2041

2041:                                             ; preds = %2037
  %2042 = load i32, ptr %171, align 4, !tbaa !9
  %2043 = add nsw i32 %2042, 1
  store i32 %2043, ptr %171, align 4, !tbaa !9
  br label %2034, !llvm.loop !119

2044:                                             ; preds = %2034
  %2045 = load ptr, ptr @g_150, align 8, !tbaa !65
  %2046 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 0
  %2047 = getelementptr inbounds [1 x i32], ptr %2046, i64 0, i64 0
  %2048 = load i32, ptr %2047, align 4, !tbaa !9
  %2049 = sext i32 %2048 to i64
  %2050 = xor i64 %2049, -5
  %2051 = trunc i64 %2050 to i32
  store i32 %2051, ptr %2047, align 4, !tbaa !9
  %2052 = load ptr, ptr %64, align 8, !tbaa !57
  %2053 = load ptr, ptr %162, align 8, !tbaa !117
  store ptr %2052, ptr %2053, align 8, !tbaa !57
  store ptr getelementptr inbounds nuw (i8, ptr @g_111, i64 2), ptr @g_404, align 8, !tbaa !57
  %2054 = icmp eq ptr %2052, getelementptr inbounds nuw (i8, ptr @g_111, i64 2)
  %2055 = zext i1 %2054 to i32
  store i32 %2055, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 112), align 16, !tbaa !9
  %2056 = load i32, ptr %7, align 4, !tbaa !9
  %2057 = and i32 %2055, %2056
  %2058 = load ptr, ptr %156, align 8, !tbaa !14
  %2059 = load ptr, ptr %165, align 8, !tbaa !10
  store ptr %2058, ptr %2059, align 8, !tbaa !14
  %2060 = getelementptr inbounds [3 x [1 x i8]], ptr %60, i64 0, i64 1
  %2061 = getelementptr inbounds [1 x i8], ptr %2060, i64 0, i64 0
  %2062 = load ptr, ptr %168, align 8, !tbaa !10
  store ptr %2061, ptr %2062, align 8, !tbaa !14
  %2063 = icmp eq ptr %2058, %2061
  %2064 = zext i1 %2063 to i32
  %2065 = load i64, ptr %5, align 8, !tbaa !16
  %2066 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 20), align 4, !tbaa !28
  %2067 = load ptr, ptr %154, align 8, !tbaa !52
  store i32 %2066, ptr %2067, align 4, !tbaa !9
  %2068 = getelementptr inbounds nuw %struct.S0, ptr %155, i32 0, i32 0
  %2069 = load i32, ptr %2068, align 1, !tbaa !38
  %2070 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_61, i64 4), align 2, !tbaa !18
  %2071 = zext i16 %2070 to i32
  %2072 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %2069, i32 noundef %2071)
  %2073 = load i32, ptr %7, align 4, !tbaa !9
  %2074 = icmp ult i32 %2072, %2073
  %2075 = zext i1 %2074 to i32
  %2076 = trunc i32 %2075 to i8
  %2077 = load i32, ptr %11, align 4, !tbaa !9
  %2078 = trunc i32 %2077 to i8
  %2079 = call zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext %2076, i8 noundef zeroext %2078)
  %2080 = zext i8 %2079 to i16
  %2081 = load i64, ptr %5, align 8, !tbaa !16
  %2082 = trunc i64 %2081 to i32
  %2083 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %2080, i32 noundef %2082)
  %2084 = getelementptr inbounds nuw %struct.S0, ptr %155, i32 0, i32 0
  %2085 = load i32, ptr %2084, align 1, !tbaa !38
  %2086 = trunc i32 %2085 to i16
  %2087 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %2083, i16 noundef signext %2086)
  %2088 = load ptr, ptr %28, align 8, !tbaa !92
  %2089 = load ptr, ptr %2088, align 8, !tbaa !65
  %2090 = icmp ne ptr null, %2089
  %2091 = zext i1 %2090 to i32
  %2092 = sext i32 %2091 to i64
  %2093 = icmp eq i64 %2065, %2092
  %2094 = zext i1 %2093 to i32
  %2095 = call i32 @safe_sub_func_int32_t_s_s(i32 noundef %2064, i32 noundef %2094)
  %2096 = icmp ne i32 %2095, 0
  br i1 %2096, label %2100, label %2097

2097:                                             ; preds = %2044
  %2098 = load i32, ptr %7, align 4, !tbaa !9
  %2099 = icmp ne i32 %2098, 0
  br label %2100

2100:                                             ; preds = %2097, %2044
  %2101 = phi i1 [ true, %2044 ], [ %2099, %2097 ]
  %2102 = zext i1 %2101 to i32
  %2103 = sext i32 %2102 to i64
  %2104 = load i64, ptr %41, align 8, !tbaa !16
  %2105 = icmp ugt i64 %2103, %2104
  %2106 = zext i1 %2105 to i32
  %2107 = sext i32 %2106 to i64
  %2108 = icmp sgt i64 %2107, 5
  %2109 = zext i1 %2108 to i32
  %2110 = sext i32 %2109 to i64
  %2111 = load ptr, ptr @g_148, align 8, !tbaa !54
  %2112 = load i64, ptr %2111, align 8, !tbaa !16
  %2113 = or i64 %2110, %2112
  %2114 = trunc i64 %2113 to i32
  %2115 = call i32 @safe_mod_func_uint32_t_u_u(i32 noundef %2057, i32 noundef %2114)
  %2116 = icmp ne i32 %2115, 0
  br i1 %2116, label %2122, label %2117

2117:                                             ; preds = %2100
  %2118 = load ptr, ptr @g_233, align 8, !tbaa !68
  %2119 = load ptr, ptr %2118, align 8, !tbaa !52
  %2120 = load i32, ptr %2119, align 4, !tbaa !9
  %2121 = icmp ne i32 %2120, 0
  br label %2122

2122:                                             ; preds = %2117, %2100
  %2123 = phi i1 [ true, %2100 ], [ %2121, %2117 ]
  %2124 = zext i1 %2123 to i32
  %2125 = sext i32 %2124 to i64
  %2126 = xor i64 %2125, 1
  %2127 = getelementptr inbounds [9 x i32], ptr %10, i64 0, i64 6
  %2128 = load i32, ptr %2127, align 8, !tbaa !9
  %2129 = sext i32 %2128 to i64
  %2130 = icmp eq i64 %2126, %2129
  br i1 %2130, label %2131, label %2140

2131:                                             ; preds = %2122
  call void @llvm.lifetime.start.p0(ptr %172) #5
  store ptr null, ptr %172, align 8, !tbaa !63
  call void @llvm.lifetime.start.p0(ptr %173) #5
  store ptr %172, ptr %173, align 8, !tbaa !86
  %2132 = load ptr, ptr %173, align 8, !tbaa !86
  store ptr null, ptr %2132, align 8, !tbaa !63
  %2133 = load i32, ptr %11, align 4, !tbaa !9
  %2134 = icmp ne i32 %2133, 0
  br i1 %2134, label %2135, label %2136

2135:                                             ; preds = %2131
  store i32 52, ptr %54, align 4
  br label %2137

2136:                                             ; preds = %2131
  store i32 0, ptr %54, align 4
  br label %2137

2137:                                             ; preds = %2136, %2135
  call void @llvm.lifetime.end.p0(ptr %173) #5
  call void @llvm.lifetime.end.p0(ptr %172) #5
  %2138 = load i32, ptr %54, align 4
  switch i32 %2138, label %2312 [
    i32 0, label %2139
  ]

2139:                                             ; preds = %2137
  br label %2225

2140:                                             ; preds = %2122
  call void @llvm.lifetime.start.p0(ptr %174) #5
  store i32 2139366582, ptr %174, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %175) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %175, ptr align 16 @__const.func_39.l_430, i64 120, i1 false)
  call void @llvm.lifetime.start.p0(ptr %176) #5
  call void @llvm.lifetime.start.p0(ptr %177) #5
  call void @llvm.lifetime.start.p0(ptr %178) #5
  %2141 = getelementptr inbounds nuw %struct.S0, ptr %155, i32 0, i32 0
  %2142 = load i32, ptr %2141, align 1, !tbaa !38
  %2143 = zext i32 %2142 to i64
  %2144 = icmp ule i64 1, %2143
  %2145 = zext i1 %2144 to i32
  %2146 = load i64, ptr %5, align 8, !tbaa !16
  %2147 = icmp slt i64 %2146, 1
  %2148 = zext i1 %2147 to i32
  %2149 = load i32, ptr %174, align 4, !tbaa !9
  store i32 %2149, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 132), align 4, !tbaa !9
  %2150 = getelementptr inbounds [6 x [1 x [5 x i32]]], ptr %175, i64 0, i64 4
  %2151 = getelementptr inbounds [1 x [5 x i32]], ptr %2150, i64 0, i64 0
  %2152 = getelementptr inbounds [5 x i32], ptr %2151, i64 0, i64 0
  %2153 = load i32, ptr %2152, align 16, !tbaa !9
  %2154 = or i32 %2153, %2149
  store i32 %2154, ptr %2152, align 16, !tbaa !9
  store i32 %2154, ptr %174, align 4, !tbaa !9
  %2155 = icmp ne i32 %2154, 0
  br i1 %2155, label %2156, label %2200

2156:                                             ; preds = %2140
  %2157 = getelementptr inbounds [6 x [1 x [5 x i32]]], ptr %175, i64 0, i64 4
  %2158 = getelementptr inbounds [1 x [5 x i32]], ptr %2157, i64 0, i64 0
  %2159 = getelementptr inbounds [5 x i32], ptr %2158, i64 0, i64 0
  %2160 = load i32, ptr %2159, align 16, !tbaa !9
  %2161 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_61, i64 4), align 2, !tbaa !18
  %2162 = zext i16 %2161 to i64
  %2163 = and i64 %2162, 0
  %2164 = trunc i64 %2163 to i16
  store i16 %2164, ptr getelementptr inbounds nuw (i8, ptr @g_61, i64 4), align 2, !tbaa !18
  %2165 = zext i16 %2164 to i32
  %2166 = load ptr, ptr @g_404, align 8, !tbaa !57
  %2167 = load i16, ptr %2166, align 2, !tbaa !18
  %2168 = sext i16 %2167 to i32
  %2169 = icmp slt i32 %2165, %2168
  %2170 = zext i1 %2169 to i32
  %2171 = sext i32 %2170 to i64
  %2172 = load i64, ptr %5, align 8, !tbaa !16
  %2173 = and i64 %2171, %2172
  %2174 = load i32, ptr %169, align 4, !tbaa !9
  %2175 = sext i32 %2174 to i64
  %2176 = call i64 @safe_add_func_uint64_t_u_u(i64 noundef %2173, i64 noundef %2175)
  %2177 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 128), align 8, !tbaa !9
  %2178 = sext i32 %2177 to i64
  %2179 = or i64 %2178, %2176
  %2180 = trunc i64 %2179 to i32
  store i32 %2180, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 128), align 8, !tbaa !9
  %2181 = sext i32 %2180 to i64
  %2182 = load i64, ptr %5, align 8, !tbaa !16
  %2183 = icmp sle i64 %2181, %2182
  %2184 = zext i1 %2183 to i32
  %2185 = load i32, ptr @g_379, align 4, !tbaa !9
  %2186 = or i32 %2185, %2184
  store i32 %2186, ptr @g_379, align 4, !tbaa !9
  %2187 = trunc i32 %2186 to i16
  %2188 = load i64, ptr %5, align 8, !tbaa !16
  %2189 = trunc i64 %2188 to i16
  %2190 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %2187, i16 noundef signext %2189)
  %2191 = sext i16 %2190 to i64
  %2192 = icmp ne i64 4294967295, %2191
  %2193 = zext i1 %2192 to i32
  %2194 = load ptr, ptr %6, align 8, !tbaa !52
  %2195 = icmp eq ptr @g_91, %2194
  %2196 = zext i1 %2195 to i32
  %2197 = load i16, ptr %157, align 2, !tbaa !18
  %2198 = sext i16 %2197 to i32
  %2199 = icmp ne i32 %2198, 0
  br label %2200

2200:                                             ; preds = %2156, %2140
  %2201 = phi i1 [ false, %2140 ], [ %2199, %2156 ]
  %2202 = zext i1 %2201 to i32
  %2203 = or i32 %2148, %2202
  %2204 = sext i32 %2203 to i64
  %2205 = load i64, ptr @g_77, align 8, !tbaa !22
  %2206 = icmp eq i64 %2204, %2205
  %2207 = zext i1 %2206 to i32
  %2208 = trunc i32 %2207 to i8
  %2209 = load i32, ptr @g_91, align 4, !tbaa !9
  %2210 = trunc i32 %2209 to i8
  %2211 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %2208, i8 noundef signext %2210)
  %2212 = sext i8 %2211 to i32
  %2213 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %2212, i32 noundef 5)
  %2214 = icmp eq i32 %2145, %2213
  %2215 = zext i1 %2214 to i32
  %2216 = sext i32 %2215 to i64
  %2217 = and i64 %2216, 0
  %2218 = xor i64 %2217, -1
  %2219 = load ptr, ptr %59, align 8, !tbaa !68
  %2220 = load ptr, ptr %2219, align 8, !tbaa !52
  %2221 = load i32, ptr %2220, align 4, !tbaa !9
  %2222 = zext i32 %2221 to i64
  %2223 = and i64 %2222, %2218
  %2224 = trunc i64 %2223 to i32
  store i32 %2224, ptr %2220, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %178) #5
  call void @llvm.lifetime.end.p0(ptr %177) #5
  call void @llvm.lifetime.end.p0(ptr %176) #5
  call void @llvm.lifetime.end.p0(ptr %175) #5
  call void @llvm.lifetime.end.p0(ptr %174) #5
  br label %2225

2225:                                             ; preds = %2200, %2139
  %2226 = getelementptr inbounds [2 x [1 x i32]], ptr %57, i64 0, i64 0
  %2227 = getelementptr inbounds [1 x i32], ptr %2226, i64 0, i64 0
  %2228 = load i32, ptr %2227, align 4, !tbaa !9
  %2229 = load i64, ptr %5, align 8, !tbaa !16
  %2230 = getelementptr inbounds nuw %struct.S0, ptr %155, i32 0, i32 0
  %2231 = load i32, ptr %2230, align 1, !tbaa !38
  %2232 = icmp ne i32 %2231, 0
  br i1 %2232, label %2278, label %2233

2233:                                             ; preds = %2225
  %2234 = getelementptr inbounds [8 x [2 x [1 x i32]]], ptr %158, i64 0, i64 5
  %2235 = getelementptr inbounds [2 x [1 x i32]], ptr %2234, i64 0, i64 0
  %2236 = getelementptr inbounds [1 x i32], ptr %2235, i64 0, i64 0
  %2237 = load i32, ptr %2236, align 8, !tbaa !9
  %2238 = xor i32 %2237, -1
  %2239 = trunc i32 %2238 to i16
  %2240 = load i64, ptr %5, align 8, !tbaa !16
  %2241 = trunc i64 %2240 to i16
  %2242 = load i64, ptr @g_77, align 8, !tbaa !22
  %2243 = trunc i64 %2242 to i32
  %2244 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext %2241, i32 noundef %2243)
  %2245 = zext i16 %2244 to i32
  %2246 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 84), align 4, !tbaa !9
  %2247 = or i32 %2246, %2245
  store i32 %2247, ptr getelementptr inbounds nuw (i8, ptr @g_110, i64 84), align 4, !tbaa !9
  %2248 = trunc i32 %2247 to i16
  %2249 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %2239, i16 noundef signext %2248)
  %2250 = sext i16 %2249 to i32
  %2251 = load i32, ptr %169, align 4, !tbaa !9
  %2252 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_90, i64 12), align 4, !tbaa !9
  %2253 = icmp ugt i32 %2251, %2252
  %2254 = zext i1 %2253 to i32
  %2255 = load ptr, ptr @g_404, align 8, !tbaa !57
  %2256 = load i16, ptr %2255, align 2, !tbaa !18
  %2257 = sext i16 %2256 to i32
  %2258 = icmp sge i32 %2254, %2257
  %2259 = zext i1 %2258 to i32
  %2260 = load i16, ptr %55, align 2, !tbaa !18
  %2261 = zext i16 %2260 to i32
  %2262 = icmp sge i32 %2250, %2261
  %2263 = zext i1 %2262 to i32
  %2264 = trunc i32 %2263 to i8
  %2265 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 34), align 2, !tbaa !31
  %2266 = trunc i16 %2265 to i8
  %2267 = call signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext %2264, i8 noundef signext %2266)
  %2268 = sext i8 %2267 to i32
  %2269 = getelementptr inbounds [10 x [6 x i32]], ptr %16, i64 0, i64 0
  %2270 = getelementptr inbounds [6 x i32], ptr %2269, i64 0, i64 4
  %2271 = load i32, ptr %2270, align 16, !tbaa !9
  %2272 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %2268, i32 noundef %2271)
  %2273 = trunc i32 %2272 to i16
  %2274 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %2273, i16 noundef zeroext -31268)
  %2275 = zext i16 %2274 to i32
  %2276 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_77, i64 12), align 4, !tbaa !26
  %2277 = icmp sgt i32 %2275, %2276
  br label %2278

2278:                                             ; preds = %2233, %2225
  %2279 = phi i1 [ true, %2225 ], [ %2277, %2233 ]
  %2280 = zext i1 %2279 to i32
  %2281 = sext i32 %2280 to i64
  %2282 = call i64 @safe_div_func_int64_t_s_s(i64 noundef 0, i64 noundef %2281)
  %2283 = icmp slt i64 %2229, %2282
  %2284 = zext i1 %2283 to i32
  %2285 = load ptr, ptr @g_233, align 8, !tbaa !68
  %2286 = load ptr, ptr %2285, align 8, !tbaa !52
  %2287 = load i32, ptr %2286, align 4, !tbaa !9
  %2288 = call i32 @safe_add_func_int32_t_s_s(i32 noundef %2284, i32 noundef %2287)
  %2289 = load ptr, ptr @g_404, align 8, !tbaa !57
  %2290 = load i16, ptr %2289, align 2, !tbaa !18
  %2291 = sext i16 %2290 to i32
  %2292 = icmp sgt i32 %2288, %2291
  %2293 = zext i1 %2292 to i32
  %2294 = load i32, ptr @g_91, align 4, !tbaa !9
  %2295 = trunc i32 %2294 to i8
  %2296 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %2295, i8 noundef zeroext -2)
  %2297 = zext i8 %2296 to i32
  %2298 = icmp sgt i32 %2228, %2297
  %2299 = zext i1 %2298 to i32
  %2300 = load i64, ptr %5, align 8, !tbaa !16
  %2301 = trunc i64 %2300 to i16
  %2302 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext -1, i16 noundef signext %2301)
  %2303 = sext i16 %2302 to i32
  store i32 %2303, ptr @g_379, align 4, !tbaa !9
  store i32 %2303, ptr @g_460, align 4, !tbaa !9
  %2304 = load i8, ptr @g_461, align 1, !tbaa !37
  %2305 = sext i8 %2304 to i32
  %2306 = xor i32 %2305, %2303
  %2307 = trunc i32 %2306 to i8
  store i8 %2307, ptr @g_461, align 1, !tbaa !37
  %2308 = call signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %2307, i8 noundef signext 121)
  %2309 = sext i8 %2308 to i32
  %2310 = load i32, ptr %170, align 4, !tbaa !9
  %2311 = and i32 %2310, %2309
  store i32 %2311, ptr %170, align 4, !tbaa !9
  store i32 0, ptr %54, align 4
  br label %2312

2312:                                             ; preds = %2278, %2137
  call void @llvm.lifetime.end.p0(ptr %171) #5
  call void @llvm.lifetime.end.p0(ptr %170) #5
  call void @llvm.lifetime.end.p0(ptr %169) #5
  call void @llvm.lifetime.end.p0(ptr %168) #5
  call void @llvm.lifetime.end.p0(ptr %167) #5
  call void @llvm.lifetime.end.p0(ptr %166) #5
  call void @llvm.lifetime.end.p0(ptr %165) #5
  call void @llvm.lifetime.end.p0(ptr %164) #5
  call void @llvm.lifetime.end.p0(ptr %163) #5
  call void @llvm.lifetime.end.p0(ptr %162) #5
  %2313 = load i32, ptr %54, align 4
  switch i32 %2313, label %2343 [
    i32 0, label %2314
    i32 52, label %2315
  ]

2314:                                             ; preds = %2312
  br label %2315

2315:                                             ; preds = %2314, %2312
  %2316 = getelementptr inbounds nuw %struct.S1, ptr %9, i32 0, i32 0
  %2317 = load i64, ptr %2316, align 8, !tbaa !22
  %2318 = add i64 %2317, -1
  store i64 %2318, ptr %2316, align 8, !tbaa !22
  br label %2027, !llvm.loop !120

2319:                                             ; preds = %2027
  %2320 = load ptr, ptr @g_150, align 8, !tbaa !65
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 @g_295, ptr align 1 %2320, i64 4, i1 false), !tbaa.struct !96
  call void @llvm.lifetime.end.p0(ptr %161) #5
  call void @llvm.lifetime.end.p0(ptr %160) #5
  call void @llvm.lifetime.end.p0(ptr %159) #5
  call void @llvm.lifetime.end.p0(ptr %158) #5
  call void @llvm.lifetime.end.p0(ptr %157) #5
  call void @llvm.lifetime.end.p0(ptr %156) #5
  call void @llvm.lifetime.end.p0(ptr %155) #5
  call void @llvm.lifetime.end.p0(ptr %154) #5
  br label %2321

2321:                                             ; preds = %2319, %2019
  %2322 = getelementptr inbounds [10 x [2 x [7 x i32]]], ptr %65, i64 0, i64 1
  %2323 = getelementptr inbounds [2 x [7 x i32]], ptr %2322, i64 0, i64 0
  %2324 = getelementptr inbounds [7 x i32], ptr %2323, i64 0, i64 6
  %2325 = load i32, ptr %2324, align 8, !tbaa !9
  %2326 = icmp ne i32 %2325, 0
  br i1 %2326, label %2327, label %2328

2327:                                             ; preds = %2321
  store i32 5, ptr %54, align 4
  br label %2329

2328:                                             ; preds = %2321
  store i32 0, ptr %54, align 4
  br label %2329

2329:                                             ; preds = %2328, %2327, %2017
  call void @llvm.lifetime.end.p0(ptr %68) #5
  call void @llvm.lifetime.end.p0(ptr %67) #5
  call void @llvm.lifetime.end.p0(ptr %66) #5
  call void @llvm.lifetime.end.p0(ptr %65) #5
  call void @llvm.lifetime.end.p0(ptr %64) #5
  call void @llvm.lifetime.end.p0(ptr %63) #5
  call void @llvm.lifetime.end.p0(ptr %62) #5
  call void @llvm.lifetime.end.p0(ptr %61) #5
  call void @llvm.lifetime.end.p0(ptr %60) #5
  call void @llvm.lifetime.end.p0(ptr %59) #5
  call void @llvm.lifetime.end.p0(ptr %58) #5
  call void @llvm.lifetime.end.p0(ptr %57) #5
  call void @llvm.lifetime.end.p0(ptr %56) #5
  call void @llvm.lifetime.end.p0(ptr %55) #5
  %2330 = load i32, ptr %54, align 4
  switch i32 %2330, label %2334 [
    i32 0, label %2331
  ]

2331:                                             ; preds = %2329
  br label %2332

2332:                                             ; preds = %2331, %531
  %2333 = load ptr, ptr %6, align 8, !tbaa !52
  store ptr %2333, ptr %4, align 8
  store i32 1, ptr %54, align 4
  br label %2334

2334:                                             ; preds = %2332, %2329
  call void @llvm.lifetime.end.p0(ptr %43) #5
  call void @llvm.lifetime.end.p0(ptr %42) #5
  call void @llvm.lifetime.end.p0(ptr %41) #5
  call void @llvm.lifetime.end.p0(ptr %40) #5
  call void @llvm.lifetime.end.p0(ptr %39) #5
  call void @llvm.lifetime.end.p0(ptr %38) #5
  call void @llvm.lifetime.end.p0(ptr %37) #5
  call void @llvm.lifetime.end.p0(ptr %36) #5
  call void @llvm.lifetime.end.p0(ptr %35) #5
  call void @llvm.lifetime.end.p0(ptr %34) #5
  call void @llvm.lifetime.end.p0(ptr %33) #5
  call void @llvm.lifetime.end.p0(ptr %32) #5
  call void @llvm.lifetime.end.p0(ptr %31) #5
  call void @llvm.lifetime.end.p0(ptr %30) #5
  call void @llvm.lifetime.end.p0(ptr %29) #5
  call void @llvm.lifetime.end.p0(ptr %28) #5
  call void @llvm.lifetime.end.p0(ptr %27) #5
  call void @llvm.lifetime.end.p0(ptr %26) #5
  call void @llvm.lifetime.end.p0(ptr %25) #5
  call void @llvm.lifetime.end.p0(ptr %24) #5
  call void @llvm.lifetime.end.p0(ptr %23) #5
  call void @llvm.lifetime.end.p0(ptr %22) #5
  call void @llvm.lifetime.end.p0(ptr %21) #5
  call void @llvm.lifetime.end.p0(ptr %20) #5
  call void @llvm.lifetime.end.p0(ptr %19) #5
  %2335 = load i32, ptr %54, align 4
  switch i32 %2335, label %2341 [
    i32 5, label %2339
  ]

2336:                                             ; No predecessors!
  %2337 = load i64, ptr @g_44, align 8, !tbaa !16
  %2338 = add nsw i64 %2337, 1
  store i64 %2338, ptr @g_44, align 8, !tbaa !16
  br label %257, !llvm.loop !121

2339:                                             ; preds = %2334, %257
  %2340 = load ptr, ptr %6, align 8, !tbaa !52
  store ptr %2340, ptr %4, align 8
  store i32 1, ptr %54, align 4
  br label %2341

2341:                                             ; preds = %2339, %2334
  call void @llvm.lifetime.end.p0(ptr %18) #5
  call void @llvm.lifetime.end.p0(ptr %17) #5
  call void @llvm.lifetime.end.p0(ptr %16) #5
  call void @llvm.lifetime.end.p0(ptr %15) #5
  call void @llvm.lifetime.end.p0(ptr %14) #5
  call void @llvm.lifetime.end.p0(ptr %13) #5
  call void @llvm.lifetime.end.p0(ptr %12) #5
  call void @llvm.lifetime.end.p0(ptr %11) #5
  call void @llvm.lifetime.end.p0(ptr %10) #5
  call void @llvm.lifetime.end.p0(ptr %9) #5
  call void @llvm.lifetime.end.p0(ptr %8) #5
  %2342 = load ptr, ptr %4, align 8
  ret ptr %2342

2343:                                             ; preds = %2312, %2010, %525
  unreachable
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %16, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sge i32 %8, 32
  br i1 %9, label %16, label %10

10:                                               ; preds = %7
  %11 = load i16, ptr %3, align 2, !tbaa !18
  %12 = zext i16 %11 to i32
  %13 = load i32, ptr %4, align 4, !tbaa !9
  %14 = ashr i32 65535, %13
  %15 = icmp sgt i32 %12, %14
  br i1 %15, label %16, label %19

16:                                               ; preds = %10, %7, %2
  %17 = load i16, ptr %3, align 2, !tbaa !18
  %18 = zext i16 %17 to i32
  br label %24

19:                                               ; preds = %10
  %20 = load i16, ptr %3, align 2, !tbaa !18
  %21 = zext i16 %20 to i32
  %22 = load i32, ptr %4, align 4, !tbaa !9
  %23 = shl i32 %21, %22
  br label %24

24:                                               ; preds = %19, %16
  %25 = phi i32 [ %18, %16 ], [ %23, %19 ]
  %26 = trunc i32 %25 to i16
  ret i16 %26
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %3, align 1, !tbaa !37
  %6 = zext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !37
  %8 = zext i8 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @safe_sub_func_uint32_t_u_u(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %3, align 4, !tbaa !9
  %6 = load i32, ptr %4, align 4, !tbaa !9
  %7 = sub i32 %5, %6
  ret i32 %7
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i8, ptr %3, align 1, !tbaa !37
  %6 = sext i8 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %17, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp uge i32 %9, 32
  br i1 %10, label %17, label %11

11:                                               ; preds = %8
  %12 = load i8, ptr %3, align 1, !tbaa !37
  %13 = sext i8 %12 to i32
  %14 = load i32, ptr %4, align 4, !tbaa !9
  %15 = ashr i32 127, %14
  %16 = icmp sgt i32 %13, %15
  br i1 %16, label %17, label %20

17:                                               ; preds = %11, %8, %2
  %18 = load i8, ptr %3, align 1, !tbaa !37
  %19 = sext i8 %18 to i32
  br label %25

20:                                               ; preds = %11
  %21 = load i8, ptr %3, align 1, !tbaa !37
  %22 = sext i8 %21 to i32
  %23 = load i32, ptr %4, align 4, !tbaa !9
  %24 = shl i32 %22, %23
  br label %25

25:                                               ; preds = %20, %17
  %26 = phi i32 [ %19, %17 ], [ %24, %20 ]
  %27 = trunc i32 %26 to i8
  ret i8 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = sext i16 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %17, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp uge i32 %9, 32
  br i1 %10, label %17, label %11

11:                                               ; preds = %8
  %12 = load i16, ptr %3, align 2, !tbaa !18
  %13 = sext i16 %12 to i32
  %14 = load i32, ptr %4, align 4, !tbaa !9
  %15 = ashr i32 32767, %14
  %16 = icmp sgt i32 %13, %15
  br i1 %16, label %17, label %20

17:                                               ; preds = %11, %8, %2
  %18 = load i16, ptr %3, align 2, !tbaa !18
  %19 = sext i16 %18 to i32
  br label %25

20:                                               ; preds = %11
  %21 = load i16, ptr %3, align 2, !tbaa !18
  %22 = sext i16 %21 to i32
  %23 = load i32, ptr %4, align 4, !tbaa !9
  %24 = shl i32 %22, %23
  br label %25

25:                                               ; preds = %20, %17
  %26 = phi i32 [ %19, %17 ], [ %24, %20 ]
  %27 = trunc i32 %26 to i16
  ret i16 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i16 %1, ptr %4, align 2, !tbaa !18
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = sext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !18
  %8 = sext i16 %7 to i32
  %9 = add nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %3, align 1, !tbaa !37
  %6 = zext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !37
  %8 = zext i8 %7 to i32
  %9 = mul i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @safe_mod_func_uint32_t_u_u(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp eq i32 %5, 0
  br i1 %6, label %7, label %9

7:                                                ; preds = %2
  %8 = load i32, ptr %3, align 4, !tbaa !9
  br label %13

9:                                                ; preds = %2
  %10 = load i32, ptr %3, align 4, !tbaa !9
  %11 = load i32, ptr %4, align 4, !tbaa !9
  %12 = urem i32 %10, %11
  br label %13

13:                                               ; preds = %9, %7
  %14 = phi i32 [ %8, %7 ], [ %12, %9 ]
  ret i32 %14
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @safe_add_func_uint32_t_u_u(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %3, align 4, !tbaa !9
  %6 = load i32, ptr %4, align 4, !tbaa !9
  %7 = add i32 %5, %6
  ret i32 %7
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = sext i16 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %20, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp slt i32 %9, 0
  br i1 %10, label %20, label %11

11:                                               ; preds = %8
  %12 = load i32, ptr %4, align 4, !tbaa !9
  %13 = icmp sge i32 %12, 32
  br i1 %13, label %20, label %14

14:                                               ; preds = %11
  %15 = load i16, ptr %3, align 2, !tbaa !18
  %16 = sext i16 %15 to i32
  %17 = load i32, ptr %4, align 4, !tbaa !9
  %18 = ashr i32 32767, %17
  %19 = icmp sgt i32 %16, %18
  br i1 %19, label %20, label %23

20:                                               ; preds = %14, %11, %8, %2
  %21 = load i16, ptr %3, align 2, !tbaa !18
  %22 = sext i16 %21 to i32
  br label %28

23:                                               ; preds = %14
  %24 = load i16, ptr %3, align 2, !tbaa !18
  %25 = sext i16 %24 to i32
  %26 = load i32, ptr %4, align 4, !tbaa !9
  %27 = shl i32 %25, %26
  br label %28

28:                                               ; preds = %23, %20
  %29 = phi i32 [ %22, %20 ], [ %27, %23 ]
  %30 = trunc i32 %29 to i16
  ret i16 %30
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @safe_add_func_int32_t_s_s(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %3, align 4, !tbaa !9
  %6 = icmp sgt i32 %5, 0
  br i1 %6, label %7, label %15

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sgt i32 %8, 0
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load i32, ptr %3, align 4, !tbaa !9
  %12 = load i32, ptr %4, align 4, !tbaa !9
  %13 = sub nsw i32 2147483647, %12
  %14 = icmp sgt i32 %11, %13
  br i1 %14, label %26, label %15

15:                                               ; preds = %10, %7, %2
  %16 = load i32, ptr %3, align 4, !tbaa !9
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %18, label %28

18:                                               ; preds = %15
  %19 = load i32, ptr %4, align 4, !tbaa !9
  %20 = icmp slt i32 %19, 0
  br i1 %20, label %21, label %28

21:                                               ; preds = %18
  %22 = load i32, ptr %3, align 4, !tbaa !9
  %23 = load i32, ptr %4, align 4, !tbaa !9
  %24 = sub nsw i32 -2147483648, %23
  %25 = icmp slt i32 %22, %24
  br i1 %25, label %26, label %28

26:                                               ; preds = %21, %10
  %27 = load i32, ptr %3, align 4, !tbaa !9
  br label %32

28:                                               ; preds = %21, %18, %15
  %29 = load i32, ptr %3, align 4, !tbaa !9
  %30 = load i32, ptr %4, align 4, !tbaa !9
  %31 = add nsw i32 %29, %30
  br label %32

32:                                               ; preds = %28, %26
  %33 = phi i32 [ %27, %26 ], [ %31, %28 ]
  ret i32 %33
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_div_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %4, align 1, !tbaa !37
  %6 = zext i8 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i8, ptr %3, align 1, !tbaa !37
  %10 = zext i8 %9 to i32
  br label %17

11:                                               ; preds = %2
  %12 = load i8, ptr %3, align 1, !tbaa !37
  %13 = zext i8 %12 to i32
  %14 = load i8, ptr %4, align 1, !tbaa !37
  %15 = zext i8 %14 to i32
  %16 = sdiv i32 %13, %15
  br label %17

17:                                               ; preds = %11, %8
  %18 = phi i32 [ %10, %8 ], [ %16, %11 ]
  %19 = trunc i32 %18 to i8
  ret i8 %19
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_rshift_func_uint8_t_u_u(i8 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %7, label %10

7:                                                ; preds = %2
  %8 = load i8, ptr %3, align 1, !tbaa !37
  %9 = zext i8 %8 to i32
  br label %15

10:                                               ; preds = %2
  %11 = load i8, ptr %3, align 1, !tbaa !37
  %12 = zext i8 %11 to i32
  %13 = load i32, ptr %4, align 4, !tbaa !9
  %14 = ashr i32 %12, %13
  br label %15

15:                                               ; preds = %10, %7
  %16 = phi i32 [ %9, %7 ], [ %14, %10 ]
  %17 = trunc i32 %16 to i8
  ret i8 %17
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %13, label %7

7:                                                ; preds = %2
  %8 = load i16, ptr %3, align 2, !tbaa !18
  %9 = zext i16 %8 to i32
  %10 = load i32, ptr %4, align 4, !tbaa !9
  %11 = ashr i32 65535, %10
  %12 = icmp sgt i32 %9, %11
  br i1 %12, label %13, label %16

13:                                               ; preds = %7, %2
  %14 = load i16, ptr %3, align 2, !tbaa !18
  %15 = zext i16 %14 to i32
  br label %21

16:                                               ; preds = %7
  %17 = load i16, ptr %3, align 2, !tbaa !18
  %18 = zext i16 %17 to i32
  %19 = load i32, ptr %4, align 4, !tbaa !9
  %20 = shl i32 %18, %19
  br label %21

21:                                               ; preds = %16, %13
  %22 = phi i32 [ %15, %13 ], [ %20, %16 ]
  %23 = trunc i32 %22 to i16
  ret i16 %23
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %3, align 1, !tbaa !37
  %6 = zext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !37
  %8 = zext i8 %7 to i32
  %9 = add nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i16 %1, ptr %4, align 2, !tbaa !18
  %5 = load i16, ptr %4, align 2, !tbaa !18
  %6 = sext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !18
  %10 = sext i16 %9 to i32
  %11 = icmp eq i32 %10, -32768
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i16, ptr %4, align 2, !tbaa !18
  %14 = sext i16 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i16, ptr %3, align 2, !tbaa !18
  %18 = sext i16 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i16, ptr %3, align 2, !tbaa !18
  %21 = sext i16 %20 to i32
  %22 = load i16, ptr %4, align 2, !tbaa !18
  %23 = sext i16 %22 to i32
  %24 = sdiv i32 %21, %23
  br label %25

25:                                               ; preds = %19, %16
  %26 = phi i32 [ %18, %16 ], [ %24, %19 ]
  %27 = trunc i32 %26 to i16
  ret i16 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_add_func_int64_t_s_s(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !16
  store i64 %1, ptr %4, align 8, !tbaa !16
  %5 = load i64, ptr %3, align 8, !tbaa !16
  %6 = icmp sgt i64 %5, 0
  br i1 %6, label %7, label %15

7:                                                ; preds = %2
  %8 = load i64, ptr %4, align 8, !tbaa !16
  %9 = icmp sgt i64 %8, 0
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load i64, ptr %3, align 8, !tbaa !16
  %12 = load i64, ptr %4, align 8, !tbaa !16
  %13 = sub nsw i64 9223372036854775807, %12
  %14 = icmp sgt i64 %11, %13
  br i1 %14, label %26, label %15

15:                                               ; preds = %10, %7, %2
  %16 = load i64, ptr %3, align 8, !tbaa !16
  %17 = icmp slt i64 %16, 0
  br i1 %17, label %18, label %28

18:                                               ; preds = %15
  %19 = load i64, ptr %4, align 8, !tbaa !16
  %20 = icmp slt i64 %19, 0
  br i1 %20, label %21, label %28

21:                                               ; preds = %18
  %22 = load i64, ptr %3, align 8, !tbaa !16
  %23 = load i64, ptr %4, align 8, !tbaa !16
  %24 = sub nsw i64 -9223372036854775808, %23
  %25 = icmp slt i64 %22, %24
  br i1 %25, label %26, label %28

26:                                               ; preds = %21, %10
  %27 = load i64, ptr %3, align 8, !tbaa !16
  br label %32

28:                                               ; preds = %21, %18, %15
  %29 = load i64, ptr %3, align 8, !tbaa !16
  %30 = load i64, ptr %4, align 8, !tbaa !16
  %31 = add nsw i64 %29, %30
  br label %32

32:                                               ; preds = %28, %26
  %33 = phi i64 [ %27, %26 ], [ %31, %28 ]
  ret i64 %33
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %7, label %10

7:                                                ; preds = %2
  %8 = load i16, ptr %3, align 2, !tbaa !18
  %9 = zext i16 %8 to i32
  br label %15

10:                                               ; preds = %2
  %11 = load i16, ptr %3, align 2, !tbaa !18
  %12 = zext i16 %11 to i32
  %13 = load i32, ptr %4, align 4, !tbaa !9
  %14 = ashr i32 %12, %13
  br label %15

15:                                               ; preds = %10, %7
  %16 = phi i32 [ %9, %7 ], [ %14, %10 ]
  %17 = trunc i32 %16 to i16
  ret i16 %17
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_mod_func_uint64_t_u_u(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !16
  store i64 %1, ptr %4, align 8, !tbaa !16
  %5 = load i64, ptr %4, align 8, !tbaa !16
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %7, label %9

7:                                                ; preds = %2
  %8 = load i64, ptr %3, align 8, !tbaa !16
  br label %13

9:                                                ; preds = %2
  %10 = load i64, ptr %3, align 8, !tbaa !16
  %11 = load i64, ptr %4, align 8, !tbaa !16
  %12 = urem i64 %10, %11
  br label %13

13:                                               ; preds = %9, %7
  %14 = phi i64 [ %8, %7 ], [ %12, %9 ]
  ret i64 %14
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %16, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sge i32 %8, 32
  br i1 %9, label %16, label %10

10:                                               ; preds = %7
  %11 = load i8, ptr %3, align 1, !tbaa !37
  %12 = zext i8 %11 to i32
  %13 = load i32, ptr %4, align 4, !tbaa !9
  %14 = ashr i32 255, %13
  %15 = icmp sgt i32 %12, %14
  br i1 %15, label %16, label %19

16:                                               ; preds = %10, %7, %2
  %17 = load i8, ptr %3, align 1, !tbaa !37
  %18 = zext i8 %17 to i32
  br label %24

19:                                               ; preds = %10
  %20 = load i8, ptr %3, align 1, !tbaa !37
  %21 = zext i8 %20 to i32
  %22 = load i32, ptr %4, align 4, !tbaa !9
  %23 = shl i32 %21, %22
  br label %24

24:                                               ; preds = %19, %16
  %25 = phi i32 [ %18, %16 ], [ %23, %19 ]
  %26 = trunc i32 %25 to i8
  ret i8 %26
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @safe_unary_minus_func_uint32_t_u(i32 noundef %0) #0 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !9
  %3 = load i32, ptr %2, align 4, !tbaa !9
  %4 = sub i32 0, %3
  ret i32 %4
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i16 %1, ptr %4, align 2, !tbaa !18
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = sext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !18
  %8 = sext i16 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %3, align 1, !tbaa !37
  %6 = sext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !37
  %8 = sext i8 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i16 %1, ptr %4, align 2, !tbaa !18
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = sext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !18
  %8 = sext i16 %7 to i32
  %9 = mul nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %4, align 1, !tbaa !37
  %6 = sext i8 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i8, ptr %3, align 1, !tbaa !37
  %10 = sext i8 %9 to i32
  %11 = icmp eq i32 %10, -128
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i8, ptr %4, align 1, !tbaa !37
  %14 = sext i8 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i8, ptr %3, align 1, !tbaa !37
  %18 = sext i8 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i8, ptr %3, align 1, !tbaa !37
  %21 = sext i8 %20 to i32
  %22 = load i8, ptr %4, align 1, !tbaa !37
  %23 = sext i8 %22 to i32
  %24 = srem i32 %21, %23
  br label %25

25:                                               ; preds = %19, %16
  %26 = phi i32 [ %18, %16 ], [ %24, %19 ]
  %27 = trunc i32 %26 to i8
  ret i8 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i16 %1, ptr %4, align 2, !tbaa !18
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = zext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !18
  %8 = zext i16 %7 to i32
  %9 = add nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %13, label %7

7:                                                ; preds = %2
  %8 = load i8, ptr %3, align 1, !tbaa !37
  %9 = zext i8 %8 to i32
  %10 = load i32, ptr %4, align 4, !tbaa !9
  %11 = ashr i32 255, %10
  %12 = icmp sgt i32 %9, %11
  br i1 %12, label %13, label %16

13:                                               ; preds = %7, %2
  %14 = load i8, ptr %3, align 1, !tbaa !37
  %15 = zext i8 %14 to i32
  br label %21

16:                                               ; preds = %7
  %17 = load i8, ptr %3, align 1, !tbaa !37
  %18 = zext i8 %17 to i32
  %19 = load i32, ptr %4, align 4, !tbaa !9
  %20 = shl i32 %18, %19
  br label %21

21:                                               ; preds = %16, %13
  %22 = phi i32 [ %15, %13 ], [ %20, %16 ]
  %23 = trunc i32 %22 to i8
  ret i8 %23
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_add_func_uint64_t_u_u(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !16
  store i64 %1, ptr %4, align 8, !tbaa !16
  %5 = load i64, ptr %3, align 8, !tbaa !16
  %6 = load i64, ptr %4, align 8, !tbaa !16
  %7 = add i64 %5, %6
  ret i64 %7
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_div_func_int64_t_s_s(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !16
  store i64 %1, ptr %4, align 8, !tbaa !16
  %5 = load i64, ptr %4, align 8, !tbaa !16
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %13, label %7

7:                                                ; preds = %2
  %8 = load i64, ptr %3, align 8, !tbaa !16
  %9 = icmp eq i64 %8, -9223372036854775808
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load i64, ptr %4, align 8, !tbaa !16
  %12 = icmp eq i64 %11, -1
  br i1 %12, label %13, label %15

13:                                               ; preds = %10, %2
  %14 = load i64, ptr %3, align 8, !tbaa !16
  br label %19

15:                                               ; preds = %10, %7
  %16 = load i64, ptr %3, align 8, !tbaa !16
  %17 = load i64, ptr %4, align 8, !tbaa !16
  %18 = sdiv i64 %16, %17
  br label %19

19:                                               ; preds = %15, %13
  %20 = phi i64 [ %14, %13 ], [ %18, %15 ]
  ret i64 %20
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i8, ptr %3, align 1, !tbaa !37
  %6 = sext i8 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %20, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp slt i32 %9, 0
  br i1 %10, label %20, label %11

11:                                               ; preds = %8
  %12 = load i32, ptr %4, align 4, !tbaa !9
  %13 = icmp sge i32 %12, 32
  br i1 %13, label %20, label %14

14:                                               ; preds = %11
  %15 = load i8, ptr %3, align 1, !tbaa !37
  %16 = sext i8 %15 to i32
  %17 = load i32, ptr %4, align 4, !tbaa !9
  %18 = ashr i32 127, %17
  %19 = icmp sgt i32 %16, %18
  br i1 %19, label %20, label %23

20:                                               ; preds = %14, %11, %8, %2
  %21 = load i8, ptr %3, align 1, !tbaa !37
  %22 = sext i8 %21 to i32
  br label %28

23:                                               ; preds = %14
  %24 = load i8, ptr %3, align 1, !tbaa !37
  %25 = sext i8 %24 to i32
  %26 = load i32, ptr %4, align 4, !tbaa !9
  %27 = shl i32 %25, %26
  br label %28

28:                                               ; preds = %23, %20
  %29 = phi i32 [ %22, %20 ], [ %27, %23 ]
  %30 = trunc i32 %29 to i8
  ret i8 %30
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %10, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sge i32 %8, 32
  br i1 %9, label %10, label %13

10:                                               ; preds = %7, %2
  %11 = load i8, ptr %3, align 1, !tbaa !37
  %12 = zext i8 %11 to i32
  br label %18

13:                                               ; preds = %7
  %14 = load i8, ptr %3, align 1, !tbaa !37
  %15 = zext i8 %14 to i32
  %16 = load i32, ptr %4, align 4, !tbaa !9
  %17 = ashr i32 %15, %16
  br label %18

18:                                               ; preds = %13, %10
  %19 = phi i32 [ %12, %10 ], [ %17, %13 ]
  %20 = trunc i32 %19 to i8
  ret i8 %20
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %4, align 1, !tbaa !37
  %6 = sext i8 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i8, ptr %3, align 1, !tbaa !37
  %10 = sext i8 %9 to i32
  %11 = icmp eq i32 %10, -128
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i8, ptr %4, align 1, !tbaa !37
  %14 = sext i8 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i8, ptr %3, align 1, !tbaa !37
  %18 = sext i8 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i8, ptr %3, align 1, !tbaa !37
  %21 = sext i8 %20 to i32
  %22 = load i8, ptr %4, align 1, !tbaa !37
  %23 = sext i8 %22 to i32
  %24 = sdiv i32 %21, %23
  br label %25

25:                                               ; preds = %19, %16
  %26 = phi i32 [ %18, %16 ], [ %24, %19 ]
  %27 = trunc i32 %26 to i8
  ret i8 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !18
  %6 = sext i16 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %14, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp slt i32 %9, 0
  br i1 %10, label %14, label %11

11:                                               ; preds = %8
  %12 = load i32, ptr %4, align 4, !tbaa !9
  %13 = icmp sge i32 %12, 32
  br i1 %13, label %14, label %17

14:                                               ; preds = %11, %8, %2
  %15 = load i16, ptr %3, align 2, !tbaa !18
  %16 = sext i16 %15 to i32
  br label %22

17:                                               ; preds = %11
  %18 = load i16, ptr %3, align 2, !tbaa !18
  %19 = sext i16 %18 to i32
  %20 = load i32, ptr %4, align 4, !tbaa !9
  %21 = ashr i32 %19, %20
  br label %22

22:                                               ; preds = %17, %14
  %23 = phi i32 [ %16, %14 ], [ %21, %17 ]
  %24 = trunc i32 %23 to i16
  ret i16 %24
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_sub_func_int64_t_s_s(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !16
  store i64 %1, ptr %4, align 8, !tbaa !16
  %5 = load i64, ptr %3, align 8, !tbaa !16
  %6 = load i64, ptr %4, align 8, !tbaa !16
  %7 = xor i64 %5, %6
  %8 = load i64, ptr %3, align 8, !tbaa !16
  %9 = load i64, ptr %3, align 8, !tbaa !16
  %10 = load i64, ptr %4, align 8, !tbaa !16
  %11 = xor i64 %9, %10
  %12 = and i64 %11, -9223372036854775808
  %13 = xor i64 %8, %12
  %14 = load i64, ptr %4, align 8, !tbaa !16
  %15 = sub nsw i64 %13, %14
  %16 = load i64, ptr %4, align 8, !tbaa !16
  %17 = xor i64 %15, %16
  %18 = and i64 %7, %17
  %19 = icmp slt i64 %18, 0
  br i1 %19, label %20, label %22

20:                                               ; preds = %2
  %21 = load i64, ptr %3, align 8, !tbaa !16
  br label %26

22:                                               ; preds = %2
  %23 = load i64, ptr %3, align 8, !tbaa !16
  %24 = load i64, ptr %4, align 8, !tbaa !16
  %25 = sub nsw i64 %23, %24
  br label %26

26:                                               ; preds = %22, %20
  %27 = phi i64 [ %21, %20 ], [ %25, %22 ]
  ret i64 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %3, align 1, !tbaa !37
  %6 = sext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !37
  %8 = sext i8 %7 to i32
  %9 = add nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i16 %1, ptr %4, align 2, !tbaa !18
  %5 = load i16, ptr %4, align 2, !tbaa !18
  %6 = sext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !18
  %10 = sext i16 %9 to i32
  %11 = icmp eq i32 %10, -32768
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i16, ptr %4, align 2, !tbaa !18
  %14 = sext i16 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i16, ptr %3, align 2, !tbaa !18
  %18 = sext i16 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i16, ptr %3, align 2, !tbaa !18
  %21 = sext i16 %20 to i32
  %22 = load i16, ptr %4, align 2, !tbaa !18
  %23 = sext i16 %22 to i32
  %24 = srem i32 %21, %23
  br label %25

25:                                               ; preds = %19, %16
  %26 = phi i32 [ %18, %16 ], [ %24, %19 ]
  %27 = trunc i32 %26 to i16
  ret i16 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_unary_minus_func_int8_t_s(i8 noundef signext %0) #0 {
  %2 = alloca i8, align 1
  store i8 %0, ptr %2, align 1, !tbaa !37
  %3 = load i8, ptr %2, align 1, !tbaa !37
  %4 = sext i8 %3 to i32
  %5 = sub nsw i32 0, %4
  %6 = trunc i32 %5 to i8
  ret i8 %6
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @safe_div_func_uint32_t_u_u(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp eq i32 %5, 0
  br i1 %6, label %7, label %9

7:                                                ; preds = %2
  %8 = load i32, ptr %3, align 4, !tbaa !9
  br label %13

9:                                                ; preds = %2
  %10 = load i32, ptr %3, align 4, !tbaa !9
  %11 = load i32, ptr %4, align 4, !tbaa !9
  %12 = udiv i32 %10, %11
  br label %13

13:                                               ; preds = %9, %7
  %14 = phi i32 [ %8, %7 ], [ %12, %9 ]
  ret i32 %14
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_div_func_uint64_t_u_u(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !16
  store i64 %1, ptr %4, align 8, !tbaa !16
  %5 = load i64, ptr %4, align 8, !tbaa !16
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %7, label %9

7:                                                ; preds = %2
  %8 = load i64, ptr %3, align 8, !tbaa !16
  br label %13

9:                                                ; preds = %2
  %10 = load i64, ptr %3, align 8, !tbaa !16
  %11 = load i64, ptr %4, align 8, !tbaa !16
  %12 = udiv i64 %10, %11
  br label %13

13:                                               ; preds = %9, %7
  %14 = phi i64 [ %8, %7 ], [ %12, %9 ]
  ret i64 %14
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i8 %1, ptr %4, align 1, !tbaa !37
  %5 = load i8, ptr %4, align 1, !tbaa !37
  %6 = zext i8 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i8, ptr %3, align 1, !tbaa !37
  %10 = zext i8 %9 to i32
  br label %17

11:                                               ; preds = %2
  %12 = load i8, ptr %3, align 1, !tbaa !37
  %13 = zext i8 %12 to i32
  %14 = load i8, ptr %4, align 1, !tbaa !37
  %15 = zext i8 %14 to i32
  %16 = srem i32 %13, %15
  br label %17

17:                                               ; preds = %11, %8
  %18 = phi i32 [ %10, %8 ], [ %16, %11 ]
  %19 = trunc i32 %18 to i8
  ret i8 %19
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !18
  store i16 %1, ptr %4, align 2, !tbaa !18
  %5 = load i16, ptr %4, align 2, !tbaa !18
  %6 = zext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !18
  %10 = zext i16 %9 to i32
  br label %17

11:                                               ; preds = %2
  %12 = load i16, ptr %3, align 2, !tbaa !18
  %13 = zext i16 %12 to i32
  %14 = load i16, ptr %4, align 2, !tbaa !18
  %15 = zext i16 %14 to i32
  %16 = sdiv i32 %13, %15
  br label %17

17:                                               ; preds = %11, %8
  %18 = phi i32 [ %10, %8 ], [ %16, %11 ]
  %19 = trunc i32 %18 to i16
  ret i16 %19
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_unary_minus_func_uint16_t_u(i16 noundef zeroext %0) #0 {
  %2 = alloca i16, align 2
  store i16 %0, ptr %2, align 2, !tbaa !18
  %3 = load i16, ptr %2, align 2, !tbaa !18
  %4 = zext i16 %3 to i32
  %5 = sub nsw i32 0, %4
  %6 = trunc i32 %5 to i16
  ret i16 %6
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_rshift_func_int8_t_s_s(i8 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !37
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i8, ptr %3, align 1, !tbaa !37
  %6 = sext i8 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %14, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp slt i32 %9, 0
  br i1 %10, label %14, label %11

11:                                               ; preds = %8
  %12 = load i32, ptr %4, align 4, !tbaa !9
  %13 = icmp sge i32 %12, 32
  br i1 %13, label %14, label %17

14:                                               ; preds = %11, %8, %2
  %15 = load i8, ptr %3, align 1, !tbaa !37
  %16 = sext i8 %15 to i32
  br label %22

17:                                               ; preds = %11
  %18 = load i8, ptr %3, align 1, !tbaa !37
  %19 = sext i8 %18 to i32
  %20 = load i32, ptr %4, align 4, !tbaa !9
  %21 = ashr i32 %19, %20
  br label %22

22:                                               ; preds = %17, %14
  %23 = phi i32 [ %16, %14 ], [ %21, %17 ]
  %24 = trunc i32 %23 to i8
  ret i8 %24
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @safe_sub_func_int32_t_s_s(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %3, align 4, !tbaa !9
  %6 = load i32, ptr %4, align 4, !tbaa !9
  %7 = xor i32 %5, %6
  %8 = load i32, ptr %3, align 4, !tbaa !9
  %9 = load i32, ptr %3, align 4, !tbaa !9
  %10 = load i32, ptr %4, align 4, !tbaa !9
  %11 = xor i32 %9, %10
  %12 = and i32 %11, -2147483648
  %13 = xor i32 %8, %12
  %14 = load i32, ptr %4, align 4, !tbaa !9
  %15 = sub nsw i32 %13, %14
  %16 = load i32, ptr %4, align 4, !tbaa !9
  %17 = xor i32 %15, %16
  %18 = and i32 %7, %17
  %19 = icmp slt i32 %18, 0
  br i1 %19, label %20, label %22

20:                                               ; preds = %2
  %21 = load i32, ptr %3, align 4, !tbaa !9
  br label %26

22:                                               ; preds = %2
  %23 = load i32, ptr %3, align 4, !tbaa !9
  %24 = load i32, ptr %4, align 4, !tbaa !9
  %25 = sub nsw i32 %23, %24
  br label %26

26:                                               ; preds = %22, %20
  %27 = phi i32 [ %21, %20 ], [ %25, %22 ]
  ret i32 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal void @crc32_8bytes(i64 noundef %0) #0 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !16
  %3 = load i64, ptr %2, align 8, !tbaa !16
  %4 = lshr i64 %3, 0
  %5 = and i64 %4, 255
  %6 = trunc i64 %5 to i8
  call void @crc32_byte(i8 noundef zeroext %6)
  %7 = load i64, ptr %2, align 8, !tbaa !16
  %8 = lshr i64 %7, 8
  %9 = and i64 %8, 255
  %10 = trunc i64 %9 to i8
  call void @crc32_byte(i8 noundef zeroext %10)
  %11 = load i64, ptr %2, align 8, !tbaa !16
  %12 = lshr i64 %11, 16
  %13 = and i64 %12, 255
  %14 = trunc i64 %13 to i8
  call void @crc32_byte(i8 noundef zeroext %14)
  %15 = load i64, ptr %2, align 8, !tbaa !16
  %16 = lshr i64 %15, 24
  %17 = and i64 %16, 255
  %18 = trunc i64 %17 to i8
  call void @crc32_byte(i8 noundef zeroext %18)
  %19 = load i64, ptr %2, align 8, !tbaa !16
  %20 = lshr i64 %19, 32
  %21 = and i64 %20, 255
  %22 = trunc i64 %21 to i8
  call void @crc32_byte(i8 noundef zeroext %22)
  %23 = load i64, ptr %2, align 8, !tbaa !16
  %24 = lshr i64 %23, 40
  %25 = and i64 %24, 255
  %26 = trunc i64 %25 to i8
  call void @crc32_byte(i8 noundef zeroext %26)
  %27 = load i64, ptr %2, align 8, !tbaa !16
  %28 = lshr i64 %27, 48
  %29 = and i64 %28, 255
  %30 = trunc i64 %29 to i8
  call void @crc32_byte(i8 noundef zeroext %30)
  %31 = load i64, ptr %2, align 8, !tbaa !16
  %32 = lshr i64 %31, 56
  %33 = and i64 %32, 255
  %34 = trunc i64 %33 to i8
  call void @crc32_byte(i8 noundef zeroext %34)
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define internal void @crc32_byte(i8 noundef zeroext %0) #0 {
  %2 = alloca i8, align 1
  store i8 %0, ptr %2, align 1, !tbaa !37
  %3 = load i32, ptr @crc32_context, align 4, !tbaa !9
  %4 = lshr i32 %3, 8
  %5 = and i32 %4, 16777215
  %6 = load i32, ptr @crc32_context, align 4, !tbaa !9
  %7 = load i8, ptr %2, align 1, !tbaa !37
  %8 = zext i8 %7 to i32
  %9 = xor i32 %6, %8
  %10 = and i32 %9, 255
  %11 = zext i32 %10 to i64
  %12 = getelementptr inbounds nuw [256 x i32], ptr @crc32_tab, i64 0, i64 %11
  %13 = load i32, ptr %12, align 4, !tbaa !9
  %14 = xor i32 %5, %13
  store i32 %14, ptr @crc32_context, align 4, !tbaa !9
  ret void
}

; uselistorder directives
uselistorder ptr @g_77, { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 44, 43, 46, 45 }

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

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
!9 = !{!6, !6, i64 0}
!10 = !{!11, !11, i64 0}
!11 = !{!"p2 omnipotent char", !12, i64 0}
!12 = !{!"any p2 pointer", !13, i64 0}
!13 = !{!"any pointer", !7, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"p1 omnipotent char", !13, i64 0}
!16 = !{!17, !17, i64 0}
!17 = !{!"long", !7, i64 0}
!18 = !{!19, !19, i64 0}
!19 = !{!"short", !7, i64 0}
!20 = distinct !{!20, !21}
!21 = !{!"llvm.loop.mustprogress"}
!22 = !{!23, !17, i64 0}
!23 = !{!"S1", !17, i64 0, !24, i64 8, !6, i64 12, !7, i64 16, !6, i64 20, !17, i64 24, !19, i64 32, !19, i64 34, !6, i64 36}
!24 = !{!"S0", !6, i64 0}
!25 = !{!23, !6, i64 8}
!26 = !{!23, !6, i64 12}
!27 = !{!23, !7, i64 16}
!28 = !{!23, !6, i64 20}
!29 = !{!23, !17, i64 24}
!30 = !{!23, !19, i64 32}
!31 = !{!23, !19, i64 34}
!32 = !{!23, !6, i64 36}
!33 = distinct !{!33, !21}
!34 = distinct !{!34, !21}
!35 = distinct !{!35, !21}
!36 = distinct !{!36, !21}
!37 = !{!7, !7, i64 0}
!38 = !{!24, !6, i64 0}
!39 = distinct !{!39, !21}
!40 = distinct !{!40, !21}
!41 = distinct !{!41, !21}
!42 = distinct !{!42, !21}
!43 = distinct !{!43, !21}
!44 = distinct !{!44, !21}
!45 = distinct !{!45, !21}
!46 = distinct !{!46, !21}
!47 = distinct !{!47, !21}
!48 = distinct !{!48, !21}
!49 = distinct !{!49, !21}
!50 = distinct !{!50, !21}
!51 = distinct !{!51, !21}
!52 = !{!53, !53, i64 0}
!53 = !{!"p1 int", !13, i64 0}
!54 = !{!55, !55, i64 0}
!55 = !{!"p1 long", !13, i64 0}
!56 = !{i64 0, i64 8, !16, i64 8, i64 4, !9, i64 12, i64 4, !9, i64 16, i64 1, !37, i64 20, i64 4, !9, i64 24, i64 8, !16, i64 32, i64 2, !18, i64 34, i64 2, !18, i64 36, i64 4, !9}
!57 = !{!58, !58, i64 0}
!58 = !{!"p1 short", !13, i64 0}
!59 = distinct !{!59, !21}
!60 = distinct !{!60, !21}
!61 = distinct !{!61, !21}
!62 = distinct !{!62, !21}
!63 = !{!64, !64, i64 0}
!64 = !{!"p1 _ZTS2S1", !13, i64 0}
!65 = !{!66, !66, i64 0}
!66 = !{!"p1 _ZTS2S0", !13, i64 0}
!67 = distinct !{!67, !21}
!68 = !{!69, !69, i64 0}
!69 = !{!"p2 int", !12, i64 0}
!70 = !{!71, !71, i64 0}
!71 = !{!"p3 int", !72, i64 0}
!72 = !{!"any p3 pointer", !12, i64 0}
!73 = !{!74, !74, i64 0}
!74 = !{!"p2 long", !12, i64 0}
!75 = distinct !{!75, !21}
!76 = distinct !{!76, !21}
!77 = distinct !{!77, !21}
!78 = distinct !{!78, !21}
!79 = distinct !{!79, !21}
!80 = !{i64 0, i64 72, !37}
!81 = distinct !{!81, !21}
!82 = distinct !{!82, !21}
!83 = !{i64 0, i64 48, !37}
!84 = distinct !{!84, !21}
!85 = distinct !{!85, !21}
!86 = !{!87, !87, i64 0}
!87 = !{!"p2 _ZTS2S1", !12, i64 0}
!88 = distinct !{!88, !21}
!89 = distinct !{!89, !21}
!90 = distinct !{!90, !21}
!91 = distinct !{!91, !21}
!92 = !{!93, !93, i64 0}
!93 = !{!"p2 _ZTS2S0", !12, i64 0}
!94 = !{!95, !95, i64 0}
!95 = !{!"p3 _ZTS2S0", !72, i64 0}
!96 = !{i64 0, i64 4, !9}
!97 = distinct !{!97, !21}
!98 = distinct !{!98, !21}
!99 = distinct !{!99, !21}
!100 = distinct !{!100, !21}
!101 = distinct !{!101, !21}
!102 = distinct !{!102, !21}
!103 = distinct !{!103, !21}
!104 = distinct !{!104, !21}
!105 = distinct !{!105, !21}
!106 = distinct !{!106, !21}
!107 = distinct !{!107, !21}
!108 = distinct !{!108, !21}
!109 = distinct !{!109, !21}
!110 = !{i64 0, i64 24, !37}
!111 = distinct !{!111, !21}
!112 = distinct !{!112, !21}
!113 = distinct !{!113, !21}
!114 = distinct !{!114, !21}
!115 = distinct !{!115, !21}
!116 = distinct !{!116, !21}
!117 = !{!118, !118, i64 0}
!118 = !{!"p2 short", !12, i64 0}
!119 = distinct !{!119, !21}
!120 = distinct !{!120, !21}
!121 = distinct !{!121, !21}
