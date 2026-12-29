; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-66845-3/case.bc'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-66845-3/case.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%union.U0 = type { i32 }

@.str = private unnamed_addr constant [2 x i8] c"1\00", align 1
@g_28 = internal global i8 -111, align 1
@.str.1 = private unnamed_addr constant [5 x i8] c"g_28\00", align 1
@g_30 = internal global [5 x i64] [i64 -2556239891108026631, i64 -2556239891108026631, i64 -2556239891108026631, i64 -2556239891108026631, i64 -2556239891108026631], align 16
@.str.2 = private unnamed_addr constant [8 x i8] c"g_30[i]\00", align 1
@.str.3 = private unnamed_addr constant [14 x i8] c"index = [%d]\0A\00", align 1
@g_38 = internal global i32 0, align 4
@.str.4 = private unnamed_addr constant [5 x i8] c"g_38\00", align 1
@g_46 = internal global i64 6878199690390966890, align 8
@.str.5 = private unnamed_addr constant [5 x i8] c"g_46\00", align 1
@g_47 = internal global [4 x i64] [i64 -3777607542183001610, i64 -3777607542183001610, i64 -3777607542183001610, i64 -3777607542183001610], align 16
@.str.6 = private unnamed_addr constant [8 x i8] c"g_47[i]\00", align 1
@g_48 = internal global i32 1, align 4
@.str.7 = private unnamed_addr constant [5 x i8] c"g_48\00", align 1
@.str.8 = private unnamed_addr constant [8 x i8] c"g_51.f0\00", align 1
@g_79 = internal global [9 x [5 x i64]] [[5 x i64] [i64 1, i64 1, i64 -3, i64 -1, i64 -3], [5 x i64] [i64 1, i64 1, i64 -3, i64 -1, i64 -3], [5 x i64] [i64 1, i64 1, i64 -3, i64 -1, i64 -3], [5 x i64] [i64 1, i64 1, i64 -3, i64 -1, i64 -3], [5 x i64] [i64 1, i64 1, i64 -3, i64 -1, i64 -3], [5 x i64] [i64 1, i64 1, i64 -3, i64 -1, i64 -3], [5 x i64] [i64 1, i64 1, i64 -3, i64 -1, i64 -3], [5 x i64] [i64 1, i64 1, i64 0, i64 8, i64 0], [5 x i64] [i64 -3, i64 -3, i64 0, i64 8, i64 0]], align 16
@.str.9 = private unnamed_addr constant [11 x i8] c"g_79[i][j]\00", align 1
@.str.10 = private unnamed_addr constant [18 x i8] c"index = [%d][%d]\0A\00", align 1
@g_80 = internal global i32 392037411, align 4
@.str.11 = private unnamed_addr constant [5 x i8] c"g_80\00", align 1
@g_97 = internal global i32 -4, align 4
@.str.12 = private unnamed_addr constant [5 x i8] c"g_97\00", align 1
@g_100 = internal global i32 -1235228153, align 4
@.str.13 = private unnamed_addr constant [6 x i8] c"g_100\00", align 1
@g_105 = internal global i16 -27584, align 2
@.str.14 = private unnamed_addr constant [6 x i8] c"g_105\00", align 1
@g_106 = internal global [4 x [2 x i64]] [[2 x i64] [i64 -6809236717413239217, i64 -6809236717413239217], [2 x i64] [i64 -6809236717413239217, i64 -6809236717413239217], [2 x i64] [i64 -6809236717413239217, i64 -6809236717413239217], [2 x i64] [i64 -6809236717413239217, i64 -6809236717413239217]], align 16
@.str.15 = private unnamed_addr constant [12 x i8] c"g_106[i][j]\00", align 1
@g_107 = internal global [3 x i32] [i32 1, i32 1, i32 1], align 4
@.str.16 = private unnamed_addr constant [9 x i8] c"g_107[i]\00", align 1
@g_129 = internal global [9 x [6 x i8]] [[6 x i8] c"#d\01\00\00\01", [6 x i8] c"\01\01\01\01\D0\8F", [6 x i8] c"\8F\92\01d\FA\01", [6 x i8] c"\01\8F\01#\01\8F", [6 x i8] c"\FF#\01\02\01\01", [6 x i8] c"\02\01\01\014\82", [6 x i8] c"\00\01\D0\D0\01\00", [6 x i8] c"\01#\8F\92\01d", [6 x i8] c"\D0\8F4\01\FA\00"], align 16
@.str.17 = private unnamed_addr constant [12 x i8] c"g_129[i][j]\00", align 1
@g_164 = internal global [6 x [6 x [3 x i16]]] [[6 x [3 x i16]] [[3 x i16] zeroinitializer, [3 x i16] [i16 26692, i16 0, i16 0], [3 x i16] [i16 0, i16 28044, i16 -9], [3 x i16] [i16 26692, i16 28044, i16 26692], [3 x i16] [i16 0, i16 0, i16 -9], [3 x i16] zeroinitializer], [6 x [3 x i16]] [[3 x i16] [i16 26692, i16 0, i16 0], [3 x i16] [i16 0, i16 28044, i16 -9], [3 x i16] [i16 26692, i16 28044, i16 26692], [3 x i16] [i16 0, i16 0, i16 -9], [3 x i16] zeroinitializer, [3 x i16] [i16 26692, i16 0, i16 0]], [6 x [3 x i16]] [[3 x i16] [i16 0, i16 28044, i16 -9], [3 x i16] [i16 26692, i16 28044, i16 26692], [3 x i16] [i16 0, i16 0, i16 -9], [3 x i16] zeroinitializer, [3 x i16] [i16 26692, i16 0, i16 0], [3 x i16] [i16 0, i16 28044, i16 -9]], [6 x [3 x i16]] [[3 x i16] [i16 26692, i16 28044, i16 26692], [3 x i16] [i16 0, i16 0, i16 -9], [3 x i16] zeroinitializer, [3 x i16] [i16 26692, i16 0, i16 0], [3 x i16] [i16 0, i16 28044, i16 -9], [3 x i16] [i16 26692, i16 28044, i16 26692]], [6 x [3 x i16]] [[3 x i16] [i16 0, i16 0, i16 -9], [3 x i16] zeroinitializer, [3 x i16] [i16 26692, i16 0, i16 0], [3 x i16] [i16 0, i16 28044, i16 -9], [3 x i16] [i16 26692, i16 28044, i16 26692], [3 x i16] [i16 0, i16 0, i16 -9]], [6 x [3 x i16]] [[3 x i16] zeroinitializer, [3 x i16] [i16 26692, i16 0, i16 0], [3 x i16] [i16 0, i16 28044, i16 -9], [3 x i16] [i16 26692, i16 28044, i16 26692], [3 x i16] [i16 0, i16 26692, i16 28044], [3 x i16] [i16 0, i16 0, i16 26692]]], align 16
@.str.18 = private unnamed_addr constant [15 x i8] c"g_164[i][j][k]\00", align 1
@.str.19 = private unnamed_addr constant [22 x i8] c"index = [%d][%d][%d]\0A\00", align 1
@g_306 = internal global i16 1, align 2
@.str.20 = private unnamed_addr constant [6 x i8] c"g_306\00", align 1
@g_369 = internal global [4 x i16] zeroinitializer, align 2
@.str.21 = private unnamed_addr constant [9 x i8] c"g_369[i]\00", align 1
@g_379 = internal global [5 x i32] [i32 1, i32 1, i32 1, i32 1, i32 1], align 16
@.str.22 = private unnamed_addr constant [9 x i8] c"g_379[i]\00", align 1
@g_419 = internal global [5 x i16] [i16 -1, i16 -1, i16 -1, i16 -1, i16 -1], align 2
@.str.23 = private unnamed_addr constant [9 x i8] c"g_419[i]\00", align 1
@g_471 = internal global i16 1, align 2
@.str.24 = private unnamed_addr constant [6 x i8] c"g_471\00", align 1
@g_487 = internal global i64 4920841437883943204, align 8
@.str.25 = private unnamed_addr constant [6 x i8] c"g_487\00", align 1
@g_520 = internal global i16 -3316, align 2
@.str.26 = private unnamed_addr constant [6 x i8] c"g_520\00", align 1
@g_567 = internal global i32 -894390708, align 4
@.str.27 = private unnamed_addr constant [6 x i8] c"g_567\00", align 1
@g_618 = internal global i64 -2252842893713877042, align 8
@.str.28 = private unnamed_addr constant [6 x i8] c"g_618\00", align 1
@g_642 = internal constant [1 x i64] [i64 -5919021443910110767], align 8
@.str.29 = private unnamed_addr constant [9 x i8] c"g_642[i]\00", align 1
@g_955 = internal global i32 8, align 4
@.str.30 = private unnamed_addr constant [6 x i8] c"g_955\00", align 1
@g_992 = internal global i32 1, align 4
@.str.31 = private unnamed_addr constant [6 x i8] c"g_992\00", align 1
@g_997 = internal global [3 x [3 x [9 x i32]]] [[3 x [9 x i32]] [[9 x i32] [i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825], [9 x i32] [i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3], [9 x i32] [i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825]], [3 x [9 x i32]] [[9 x i32] [i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3], [9 x i32] [i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825], [9 x i32] [i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3]], [3 x [9 x i32]] [[9 x i32] [i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825], [9 x i32] [i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3], [9 x i32] [i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825, i32 1703619825]]], align 16
@.str.32 = private unnamed_addr constant [15 x i8] c"g_997[i][j][k]\00", align 1
@g_1048 = internal global i32 -1, align 4
@.str.33 = private unnamed_addr constant [7 x i8] c"g_1048\00", align 1
@g_1131 = internal global i32 -10, align 4
@.str.34 = private unnamed_addr constant [7 x i8] c"g_1131\00", align 1
@g_1330 = internal global i32 1, align 4
@.str.35 = private unnamed_addr constant [7 x i8] c"g_1330\00", align 1
@g_1361 = internal global i64 -6147612429270398673, align 8
@.str.36 = private unnamed_addr constant [7 x i8] c"g_1361\00", align 1
@g_1459 = internal global [2 x i8] c"\01\01", align 1
@.str.37 = private unnamed_addr constant [10 x i8] c"g_1459[i]\00", align 1
@g_1498 = internal global i8 0, align 1
@.str.38 = private unnamed_addr constant [7 x i8] c"g_1498\00", align 1
@.str.39 = private unnamed_addr constant [7 x i8] c"g_1519\00", align 1
@g_1622 = internal global i16 -1, align 2
@.str.40 = private unnamed_addr constant [7 x i8] c"g_1622\00", align 1
@g_1686 = internal global i8 -1, align 1
@.str.41 = private unnamed_addr constant [7 x i8] c"g_1686\00", align 1
@g_1733 = internal global i8 5, align 1
@.str.42 = private unnamed_addr constant [7 x i8] c"g_1733\00", align 1
@g_1898 = internal global [1 x [9 x [7 x i32]]] [[9 x [7 x i32]] [[7 x i32] [i32 1785425737, i32 825127124, i32 1785425737, i32 -3, i32 1029534730, i32 1785425737, i32 -1455990752], [7 x i32] [i32 0, i32 1, i32 -887703482, i32 1, i32 1, i32 979076984, i32 1], [7 x i32] [i32 -1469871219, i32 -3, i32 -3, i32 -1469871219, i32 -1455990752, i32 1785425737, i32 1029534730], [7 x i32] [i32 0, i32 1, i32 -2, i32 -7, i32 0, i32 0, i32 0], [7 x i32] [i32 0, i32 1029534730, i32 1114406281, i32 1029534730, i32 0, i32 342633468, i32 1029534730], [7 x i32] [i32 -6, i32 9, i32 -1, i32 0, i32 -2, i32 -1, i32 1], [7 x i32] [i32 -3, i32 825127124, i32 1, i32 1, i32 825127124, i32 -3, i32 -1455990752], [7 x i32] [i32 -6, i32 0, i32 979076984, i32 -6, i32 1, i32 -185712960, i32 0], [7 x i32] [i32 0, i32 -1582810913, i32 -3, i32 -1635334849, i32 -3, i32 -1582810913, i32 0]]], align 16
@.str.43 = private unnamed_addr constant [16 x i8] c"g_1898[i][j][k]\00", align 1
@g_1900 = internal global i32 1045791159, align 4
@.str.44 = private unnamed_addr constant [7 x i8] c"g_1900\00", align 1
@g_1972 = internal global i16 29353, align 2
@.str.45 = private unnamed_addr constant [7 x i8] c"g_1972\00", align 1
@g_2183 = internal global [7 x i16] zeroinitializer, align 2
@.str.46 = private unnamed_addr constant [10 x i8] c"g_2183[i]\00", align 1
@g_2193 = internal global i32 -508625331, align 4
@.str.47 = private unnamed_addr constant [7 x i8] c"g_2193\00", align 1
@g_2196 = internal global i32 -5, align 4
@.str.48 = private unnamed_addr constant [7 x i8] c"g_2196\00", align 1
@g_2399 = internal global i64 8108497412969124546, align 8
@.str.49 = private unnamed_addr constant [7 x i8] c"g_2399\00", align 1
@g_2457 = internal global i8 -1, align 1
@.str.50 = private unnamed_addr constant [7 x i8] c"g_2457\00", align 1
@g_2504 = internal global i32 -865520140, align 4
@.str.51 = private unnamed_addr constant [7 x i8] c"g_2504\00", align 1
@g_2547 = internal global i64 6101040284291392871, align 8
@.str.52 = private unnamed_addr constant [7 x i8] c"g_2547\00", align 1
@g_2585 = internal global i32 -2103866341, align 4
@.str.53 = private unnamed_addr constant [7 x i8] c"g_2585\00", align 1
@g_2608 = internal global i32 -1286807054, align 4
@.str.54 = private unnamed_addr constant [7 x i8] c"g_2608\00", align 1
@g_2729 = internal global i32 -1, align 4
@.str.55 = private unnamed_addr constant [7 x i8] c"g_2729\00", align 1
@crc32_context = internal global i32 -1, align 4
@crc32_tab = internal global [256 x i32] zeroinitializer, align 16
@__const.func_1.l_8 = private unnamed_addr constant [9 x [4 x i16]] [[4 x i16] [i16 10934, i16 10934, i16 -3116, i16 2], [4 x i16] [i16 2, i16 24095, i16 -3116, i16 24095], [4 x i16] [i16 10934, i16 -5, i16 26491, i16 -3116], [4 x i16] [i16 24095, i16 -5, i16 -5, i16 24095], [4 x i16] [i16 -5, i16 24095, i16 10934, i16 2], [4 x i16] [i16 -5, i16 10934, i16 -5, i16 26491], [4 x i16] [i16 24095, i16 2, i16 26491, i16 26491], [4 x i16] [i16 10934, i16 10934, i16 -3116, i16 2], [4 x i16] [i16 2, i16 24095, i16 -3116, i16 24095]], align 16
@__const.func_1.l_2726 = private unnamed_addr constant [4 x [3 x [1 x i32]]] [[3 x [1 x i32]] [[1 x i32] [i32 2], [1 x i32] [i32 1986060267], [1 x i32] [i32 2]], [3 x [1 x i32]] [[1 x i32] [i32 -9], [1 x i32] [i32 -630778545], [1 x i32] [i32 -9]], [3 x [1 x i32]] [[1 x i32] [i32 2], [1 x i32] [i32 1986060267], [1 x i32] [i32 2]], [3 x [1 x i32]] [[1 x i32] [i32 -9], [1 x i32] [i32 -630778545], [1 x i32] [i32 -9]]], align 16
@__const.func_1.l_2731 = private unnamed_addr constant [7 x ptr] [ptr @g_618, ptr @g_618, ptr @g_618, ptr @g_618, ptr @g_618, ptr @g_618, ptr @g_618], align 16
@g_2227 = internal global ptr @g_1166, align 8
@g_715 = internal global ptr @g_100, align 8
@g_448 = internal global ptr getelementptr (i8, ptr @g_30, i64 24), align 8
@g_340 = internal global ptr getelementptr (i8, ptr @g_164, i64 194), align 8
@__const.func_2.l_2525 = private unnamed_addr constant [8 x [2 x [5 x i32]]] [[2 x [5 x i32]] [[5 x i32] [i32 -1, i32 -1, i32 -1, i32 -1, i32 -1], [5 x i32] [i32 258700247, i32 -971064855, i32 258700247, i32 -971064855, i32 258700247]], [2 x [5 x i32]] [[5 x i32] [i32 -1, i32 -1, i32 -1, i32 -1, i32 -1], [5 x i32] [i32 258700247, i32 -971064855, i32 258700247, i32 -971064855, i32 258700247]], [2 x [5 x i32]] [[5 x i32] [i32 -1, i32 -1, i32 -1, i32 -1, i32 -1], [5 x i32] [i32 258700247, i32 -971064855, i32 258700247, i32 -971064855, i32 258700247]], [2 x [5 x i32]] [[5 x i32] [i32 -1, i32 -1, i32 -1, i32 -1, i32 -1], [5 x i32] [i32 258700247, i32 -971064855, i32 258700247, i32 -971064855, i32 258700247]], [2 x [5 x i32]] [[5 x i32] [i32 -1, i32 -1, i32 -1, i32 -1, i32 -1], [5 x i32] [i32 258700247, i32 -971064855, i32 258700247, i32 -971064855, i32 258700247]], [2 x [5 x i32]] [[5 x i32] [i32 -1, i32 -1, i32 -1, i32 -1, i32 -1], [5 x i32] [i32 258700247, i32 -971064855, i32 258700247, i32 -971064855, i32 258700247]], [2 x [5 x i32]] [[5 x i32] [i32 -1, i32 -1, i32 -1, i32 -1, i32 -1], [5 x i32] [i32 258700247, i32 -971064855, i32 258700247, i32 -971064855, i32 258700247]], [2 x [5 x i32]] [[5 x i32] [i32 -1, i32 -1, i32 -1, i32 -1, i32 -1], [5 x i32] [i32 258700247, i32 -971064855, i32 258700247, i32 -971064855, i32 258700247]]], align 16
@__const.func_2.l_2603 = private unnamed_addr constant [9 x i8] c"\05\05\05\05\05\05\05\05\05", align 1
@g_121 = internal global ptr @g_122, align 8
@__const.func_2.l_2638 = private unnamed_addr constant [9 x [3 x [7 x ptr]]] [[3 x [7 x ptr]] [[7 x ptr] [ptr null, ptr @g_121, ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr null], [7 x ptr] [ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr @g_121]], [3 x [7 x ptr]] [[7 x ptr] [ptr null, ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr null], [7 x ptr] [ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr null, ptr @g_121], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121]], [3 x [7 x ptr]] [[7 x ptr] [ptr @g_121, ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr null], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121, ptr @g_121], [7 x ptr] [ptr null, ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121]], [3 x [7 x ptr]] [[7 x ptr] [ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121], [7 x ptr] [ptr @g_121, ptr null, ptr null, ptr @g_121, ptr null, ptr @g_121, ptr @g_121], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121]], [3 x [7 x ptr]] [[7 x ptr] [ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121], [7 x ptr] [ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr @g_121]], [3 x [7 x ptr]] [[7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr null], [7 x ptr] [ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121]], [3 x [7 x ptr]] [[7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121, ptr @g_121], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr @g_121], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121]], [3 x [7 x ptr]] [[7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121, ptr null, ptr @g_121], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr null, ptr @g_121], [7 x ptr] [ptr null, ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121]], [3 x [7 x ptr]] [[7 x ptr] [ptr null, ptr @g_121, ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121], [7 x ptr] [ptr null, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121], [7 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121]]], align 16
@__const.func_2.l_2662 = private unnamed_addr constant [4 x [9 x { i8, [3 x i8] }]] [[9 x { i8, [3 x i8] }] [{ i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }], [9 x { i8, [3 x i8] }] [{ i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }], [9 x { i8, [3 x i8] }] [{ i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }], [9 x { i8, [3 x i8] }] [{ i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 5, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }, { i8, [3 x i8] } { i8 -1, [3 x i8] zeroinitializer }]], align 16
@__const.func_2.l_2505 = private unnamed_addr constant [5 x [8 x [4 x i64]]] [[8 x [4 x i64]] [[4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452]], [8 x [4 x i64]] [[4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452]], [8 x [4 x i64]] [[4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452]], [8 x [4 x i64]] [[4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452]], [8 x [4 x i64]] [[4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452], [4 x i64] [i64 5643601952316275284, i64 6704813204501698452, i64 5643601952316275284, i64 0], [4 x i64] [i64 5643601952316275284, i64 0, i64 5643601952316275284, i64 6704813204501698452]]], align 16
@__const.func_2.l_2602 = private unnamed_addr constant [8 x i32] [i32 -5, i32 369385706, i32 -5, i32 -5, i32 369385706, i32 -5, i32 -5, i32 369385706], align 16
@g_465 = internal global ptr null, align 8
@__const.func_2.l_2665 = private unnamed_addr constant [10 x i8] c"\FF%%\FF\01\FF%%\FF\01", align 1
@g_867 = internal global [1 x [7 x [3 x ptr]]] [[7 x [3 x ptr]] [[3 x ptr] [ptr @g_38, ptr @g_38, ptr @g_38], [3 x ptr] [ptr @g_38, ptr @g_38, ptr @g_38], [3 x ptr] [ptr @g_38, ptr @g_38, ptr @g_38], [3 x ptr] [ptr @g_38, ptr @g_38, ptr @g_38], [3 x ptr] [ptr @g_38, ptr @g_38, ptr @g_38], [3 x ptr] [ptr @g_38, ptr @g_38, ptr @g_38], [3 x ptr] [ptr @g_38, ptr @g_38, ptr @g_38]]], align 16
@g_2464 = internal global ptr getelementptr (i8, ptr @g_2228, i64 16), align 8
@__const.func_2.l_2524 = private unnamed_addr constant [6 x i8] c"\F9\1E\F9\F9\1E\F9", align 1
@__const.func_2.l_2539 = private unnamed_addr constant [2 x [8 x [8 x i32]]] [[8 x [8 x i32]] [[8 x i32] [i32 -1739861905, i32 -2135713773, i32 0, i32 -3, i32 105162145, i32 0, i32 -2726157, i32 0], [8 x i32] [i32 -2135713773, i32 0, i32 -1739861905, i32 1, i32 -1739861905, i32 0, i32 -2135713773, i32 -2726157], [8 x i32] [i32 1, i32 1, i32 422825577, i32 -396165438, i32 1, i32 4, i32 105162145, i32 1], [8 x i32] [i32 -1699612754, i32 1, i32 -3, i32 0, i32 1, i32 0, i32 0, i32 1], [8 x i32] [i32 1, i32 -2726157, i32 -2726157, i32 1, i32 -1739861905, i32 -1699612754, i32 0, i32 0], [8 x i32] [i32 -2135713773, i32 0, i32 7, i32 -396165438, i32 105162145, i32 -5, i32 -396165438, i32 -2135713773], [8 x i32] [i32 -1739861905, i32 0, i32 -3, i32 -1699612754, i32 0, i32 -1699612754, i32 -3, i32 0], [8 x i32] [i32 0, i32 -2726157, i32 0, i32 105162145, i32 -910975401, i32 -5, i32 -1699612754, i32 -1]], [8 x [8 x i32]] [[8 x i32] [i32 -1699612754, i32 -2726157, i32 0, i32 0, i32 -339486285, i32 -2135713773, i32 -1699612754, i32 -1699612754], [8 x i32] [i32 7, i32 0, i32 -5, i32 -5, i32 0, i32 7, i32 -910975401, i32 -2726157], [8 x i32] [i32 0, i32 7, i32 -910975401, i32 -2726157, i32 422825577, i32 -5, i32 -3, i32 422825577], [8 x i32] [i32 -2726157, i32 -1699612754, i32 1, i32 -2726157, i32 -339486285, i32 -396165438, i32 -339486285, i32 -2726157], [8 x i32] [i32 1, i32 -339486285, i32 1, i32 -5, i32 -1739861905, i32 -910975401, i32 -5, i32 -1699612754], [8 x i32] [i32 -339486285, i32 -1, i32 -910975401, i32 0, i32 4, i32 422825577, i32 -1739861905, i32 -1], [8 x i32] [i32 -339486285, i32 -1699612754, i32 105162145, i32 -1739861905, i32 -1739861905, i32 105162145, i32 -1699612754, i32 -339486285], [8 x i32] [i32 1, i32 -2726157, i32 -1, i32 422825577, i32 -339486285, i32 7, i32 1, i32 -1699612754]]], align 16
@__const.func_2.l_2536 = private unnamed_addr constant [6 x [10 x i32]] [[10 x i32] [i32 -4, i32 -1983069516, i32 1387523158, i32 1901674597, i32 1866307952, i32 1866307952, i32 1901674597, i32 1387523158, i32 -1983069516, i32 -4], [10 x i32] [i32 -1983069516, i32 1, i32 -1019758747, i32 1901674597, i32 525127967, i32 -4, i32 525127967, i32 1901674597, i32 -1019758747, i32 1], [10 x i32] [i32 -8, i32 1387523158, i32 -4, i32 1, i32 525127967, i32 4, i32 4, i32 525127967, i32 1, i32 -4], [10 x i32] [i32 525127967, i32 525127967, i32 -1983069516, i32 -8, i32 1866307952, i32 4, i32 -1019758747, i32 4, i32 1866307952, i32 -8], [10 x i32] [i32 -8, i32 1412849471, i32 -8, i32 4, i32 1901674597, i32 -4, i32 -1019758747, i32 -1019758747, i32 -4, i32 1901674597], [10 x i32] [i32 -1983069516, i32 525127967, i32 525127967, i32 -1983069516, i32 -8, i32 1866307952, i32 4, i32 -1019758747, i32 4, i32 1866307952]], align 16
@g_2552 = internal global [10 x [6 x ptr]] [[6 x ptr] [ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr @g_2553], [6 x ptr] [ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr null, ptr @g_2553, ptr @g_2553], [6 x ptr] [ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr null, ptr @g_2553, ptr @g_2553], [6 x ptr] [ptr null, ptr @g_2553, ptr @g_2553, ptr null, ptr @g_2553, ptr @g_2553], [6 x ptr] [ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr null, ptr @g_2553, ptr @g_2553], [6 x ptr] [ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr @g_2553], [6 x ptr] [ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr null, ptr @g_2553, ptr @g_2553], [6 x ptr] [ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr null, ptr @g_2553, ptr @g_2553], [6 x ptr] [ptr null, ptr @g_2553, ptr @g_2553, ptr null, ptr @g_2553, ptr @g_2553], [6 x ptr] [ptr @g_2553, ptr @g_2553, ptr @g_2553, ptr null, ptr @g_2553, ptr @g_2553]], align 16
@__const.func_2.l_2523 = private unnamed_addr constant [6 x ptr] [ptr @g_2504, ptr @g_2504, ptr @g_2504, ptr @g_2504, ptr @g_2504, ptr @g_2504], align 16
@g_2550 = internal constant ptr @g_2551, align 8
@g_2442 = internal global ptr @g_2443, align 8
@__const.func_2.l_2558 = private unnamed_addr constant [5 x [3 x [7 x i32]]] [[3 x [7 x i32]] [[7 x i32] [i32 -7, i32 -7, i32 5, i32 1423473054, i32 1, i32 -570959577, i32 -856640615], [7 x i32] [i32 -1970292761, i32 4, i32 1321707118, i32 -5, i32 -7, i32 -784175252, i32 -578976069], [7 x i32] [i32 1, i32 -7, i32 -1, i32 -590633842, i32 -5, i32 -4, i32 1624364997]], [3 x [7 x i32]] [[7 x i32] [i32 7, i32 1423473054, i32 -7, i32 -442997758, i32 616356345, i32 5, i32 1217836323], [7 x i32] [i32 145556497, i32 -570959577, i32 1, i32 -1471339294, i32 616356345, i32 1423473054, i32 1423473054], [7 x i32] [i32 -5, i32 -1, i32 -1471339294, i32 -1, i32 -5, i32 -1970292761, i32 1]], [3 x [7 x i32]] [[7 x i32] [i32 -934812743, i32 616356345, i32 -1, i32 -7, i32 -7, i32 -1367581670, i32 -1], [7 x i32] [i32 -4, i32 6, i32 -103160618, i32 -856640615, i32 1, i32 -590633842, i32 -1], [7 x i32] [i32 -934812743, i32 -103160618, i32 -1367581670, i32 -1438296877, i32 616356345, i32 -590633842, i32 -1970292761]], [3 x [7 x i32]] [[7 x i32] [i32 1, i32 1321707118, i32 -578976069, i32 -1, i32 1820353249, i32 5, i32 -590633842], [7 x i32] [i32 -841308358, i32 -578976069, i32 -7, i32 -1, i32 -1, i32 -1, i32 -1], [7 x i32] [i32 -1438296877, i32 7, i32 7, i32 -1438296877, i32 -578976069, i32 -7, i32 1321707118]], [3 x [7 x i32]] [[7 x i32] [i32 -8, i32 -1438296877, i32 -7, i32 -4, i32 6, i32 -103160618, i32 -856640615], [7 x i32] [i32 7, i32 -7, i32 616356345, i32 -103160618, i32 1102430766, i32 -1970292761, i32 1321707118], [7 x i32] [i32 -590633842, i32 -1471339294, i32 1217836323, i32 1, i32 5, i32 -570959577, i32 -1]]], align 16
@g_724 = internal global ptr null, align 8
@g_2161 = internal global ptr getelementptr (i8, ptr @g_107, i64 4), align 8
@g_925 = internal global [6 x ptr] [ptr @g_618, ptr @g_618, ptr @g_618, ptr @g_618, ptr @g_618, ptr @g_618], align 16
@g_2572 = internal global ptr @g_2573, align 8
@g_2551 = internal global ptr @g_1048, align 8
@g_1146 = internal global ptr @g_471, align 8
@g_2587 = internal global ptr @g_955, align 8
@g_1145 = internal global ptr @g_1146, align 8
@__const.func_2.l_2625 = private unnamed_addr constant [2 x [7 x [7 x i32]]] [[7 x [7 x i32]] [[7 x i32] [i32 -2, i32 5, i32 -1584376372, i32 -4, i32 -1586249753, i32 5, i32 1], [7 x i32] [i32 -847443671, i32 -1, i32 9, i32 1, i32 3, i32 -1584376372, i32 -1586249753], [7 x i32] [i32 3, i32 -1584376372, i32 -528071763, i32 238105854, i32 193783695, i32 2, i32 -7], [7 x i32] [i32 -8, i32 -2, i32 -1839045387, i32 0, i32 1089162012, i32 -1, i32 -1519289159], [7 x i32] [i32 745133844, i32 -1337391336, i32 3, i32 0, i32 -1648619661, i32 2123410232, i32 9], [7 x i32] [i32 2, i32 1, i32 1, i32 238105854, i32 1, i32 1, i32 2], [7 x i32] [i32 -1648619661, i32 1504203642, i32 0, i32 1, i32 -1519289159, i32 -528071763, i32 -395691800]], [7 x [7 x i32]] [[7 x i32] [i32 3, i32 9, i32 9, i32 -4, i32 3, i32 1157186267, i32 0], [7 x i32] [i32 0, i32 193783695, i32 0, i32 1, i32 -7, i32 -1, i32 -10], [7 x i32] [i32 238105854, i32 -1586249753, i32 1, i32 745133844, i32 -4, i32 1504203642, i32 193783695], [7 x i32] [i32 5, i32 -1, i32 3, i32 -7, i32 -79140066, i32 -1352939034, i32 -1839045387], [7 x i32] [i32 -1, i32 -1, i32 -1839045387, i32 -1, i32 -847443671, i32 1, i32 1], [7 x i32] [i32 -1, i32 -1586249753, i32 -528071763, i32 -1586249753, i32 -1, i32 -1, i32 5], [7 x i32] [i32 -1586249753, i32 193783695, i32 9, i32 1504203642, i32 1, i32 -1337391336, i32 -2]]], align 16
@g_1549 = internal global ptr getelementptr (i8, ptr @g_1550, i64 480), align 8
@g_1553 = internal global ptr @g_1549, align 8
@g_338 = internal global ptr @g_339, align 8
@g_2630 = internal constant ptr getelementptr (i8, ptr @g_867, i64 8), align 8
@g_2643 = internal global ptr @g_724, align 8
@g_2181 = internal global ptr @g_2182, align 8
@g_2642 = internal global ptr @g_2643, align 8
@g_723 = internal global ptr @g_724, align 8
@g_2443 = internal global ptr getelementptr (i8, ptr @g_1661, i64 24), align 8
@g_2651 = internal global [3 x ptr] [ptr getelementptr (i8, ptr @g_2652, i64 1408), ptr getelementptr (i8, ptr @g_2652, i64 1408), ptr getelementptr (i8, ptr @g_2652, i64 1408)], align 16
@g_2654 = internal global ptr @g_520, align 8
@g_1221 = internal global ptr @g_47, align 8
@g_1144 = internal global ptr @g_1145, align 8
@g_1394 = internal global ptr @g_51, align 8
@g_122 = internal global ptr null, align 8
@g_2228 = internal global [4 x ptr] [ptr @g_1166, ptr @g_1166, ptr @g_1166, ptr @g_1166], align 16
@g_1166 = internal global ptr @g_46, align 8
@g_2553 = internal global ptr @g_724, align 8
@g_2573 = internal global ptr getelementptr (i8, ptr @g_206, i64 24), align 8
@g_206 = internal global [5 x ptr] [ptr @g_107, ptr @g_107, ptr @g_107, ptr @g_107, ptr @g_107], align 16
@g_1550 = internal global [3 x [7 x [3 x ptr]]] [[7 x [3 x ptr]] [[3 x ptr] [ptr @g_1551, ptr @g_1551, ptr @g_1551], [3 x ptr] [ptr @g_1551, ptr @g_1551, ptr null], [3 x ptr] [ptr @g_1551, ptr @g_1551, ptr @g_1551], [3 x ptr] [ptr @g_1551, ptr @g_1551, ptr @g_1551], [3 x ptr] zeroinitializer, [3 x ptr] [ptr @g_1551, ptr null, ptr @g_1551], [3 x ptr] [ptr null, ptr null, ptr @g_1551]], [7 x [3 x ptr]] [[3 x ptr] [ptr null, ptr @g_1551, ptr null], [3 x ptr] [ptr null, ptr null, ptr @g_1551], [3 x ptr] [ptr null, ptr null, ptr @g_1551], [3 x ptr] [ptr null, ptr null, ptr @g_1551], [3 x ptr] zeroinitializer, [3 x ptr] [ptr @g_1551, ptr null, ptr @g_1551], [3 x ptr] [ptr null, ptr null, ptr @g_1551]], [7 x [3 x ptr]] [[3 x ptr] [ptr null, ptr @g_1551, ptr null], [3 x ptr] [ptr null, ptr null, ptr @g_1551], [3 x ptr] [ptr null, ptr null, ptr @g_1551], [3 x ptr] [ptr null, ptr null, ptr @g_1551], [3 x ptr] zeroinitializer, [3 x ptr] [ptr @g_1551, ptr null, ptr @g_1551], [3 x ptr] [ptr null, ptr null, ptr @g_1551]]], align 16
@g_1551 = internal global ptr @g_1361, align 8
@g_339 = internal global ptr @g_340, align 8
@g_2182 = internal constant ptr getelementptr (i8, ptr @g_2183, i64 10), align 8
@g_1661 = internal global [8 x ptr] [ptr @g_1662, ptr @g_1662, ptr @g_1662, ptr @g_1662, ptr @g_1662, ptr @g_1662, ptr @g_1662, ptr @g_1662], align 16
@g_1662 = internal global ptr @g_51, align 8
@g_2652 = internal global [8 x [10 x [3 x ptr]]] [[10 x [3 x ptr]] [[3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653]], [10 x [3 x ptr]] [[3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr null, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr null, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653]], [10 x [3 x ptr]] [[3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr null, ptr @g_2653, ptr null], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653]], [10 x [3 x ptr]] [[3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr null, ptr null, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null], [3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr null, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653]], [10 x [3 x ptr]] [[3 x ptr] [ptr @g_2653, ptr null, ptr @g_2653], [3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null], [3 x ptr] [ptr @g_2653, ptr null, ptr @g_2653], [3 x ptr] [ptr null, ptr @g_2653, ptr null], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653]], [10 x [3 x ptr]] [[3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr null, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653]], [10 x [3 x ptr]] [[3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null]], [10 x [3 x ptr]] [[3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null], [3 x ptr] [ptr null, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr null, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr null], [3 x ptr] [ptr null, ptr @g_2653, ptr null], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653], [3 x ptr] [ptr @g_2653, ptr @g_2653, ptr @g_2653]]], align 16
@g_2653 = internal constant ptr @g_2654, align 8
@__const.func_16.l_2106 = private unnamed_addr constant [1 x [9 x [8 x i8]]] [[9 x [8 x i8]] [[8 x i8] c"\FF\FF\06\B5Z\FA\9D\FA", [8 x i8] c"r\FF\02\FFr\06\06j", [8 x i8] c"\06Zr\CF\FF\F9\FF\FF", [8 x i8] c"\9D\01rr\01\9D\FF\04", [8 x i8] c"\04\B5j\06\06r\FF\02", [8 x i8] c"j\F9\02\06\02\F9j\04", [8 x i8] c"Z\02\DA\FFr\04\FA\06", [8 x i8] c"\06\9D\01rr\01\9D\06", [8 x i8] c"Z\06\F9\06\02\9D\DA\B5"]], align 16
@__const.func_16.l_2286 = private unnamed_addr constant [5 x i32] [i32 1, i32 1, i32 1, i32 1, i32 1], align 16
@g_536 = internal global ptr @g_537, align 8
@__const.func_16.l_2211 = private unnamed_addr constant [10 x [1 x i8]] [[1 x i8] c"\01", [1 x i8] c"\14", [1 x i8] c"\01", [1 x i8] c"v", [1 x i8] c"v", [1 x i8] c"\01", [1 x i8] c"\14", [1 x i8] c"\01", [1 x i8] c"v", [1 x i8] c"v"], align 1
@__const.func_16.l_2230 = private unnamed_addr constant [3 x [8 x i16]] [[8 x i16] [i16 1, i16 549, i16 -1, i16 3646, i16 -25350, i16 6, i16 6, i16 -25350], [8 x i16] [i16 12679, i16 -25350, i16 -25350, i16 12679, i16 1, i16 -23002, i16 6, i16 24457], [8 x i16] [i16 549, i16 12679, i16 -1, i16 6, i16 -1, i16 12679, i16 549, i16 -4]], align 16
@__const.func_16.l_2401 = private unnamed_addr constant [3 x [9 x [8 x i16]]] [[9 x [8 x i16]] [[8 x i16] [i16 1, i16 -9, i16 -20152, i16 1, i16 -7, i16 -13287, i16 1, i16 1], [8 x i16] [i16 -10039, i16 -9, i16 -18681, i16 9896, i16 4459, i16 9896, i16 -18681, i16 -9], [8 x i16] [i16 -9, i16 -6, i16 -20489, i16 -7, i16 -18681, i16 -20489, i16 1, i16 -10039], [8 x i16] [i16 1, i16 4097, i16 0, i16 0, i16 -9, i16 -28357, i16 1, i16 1], [8 x i16] [i16 -3, i16 0, i16 -20489, i16 -20489, i16 0, i16 -3, i16 -18681, i16 4097], [8 x i16] [i16 0, i16 -3, i16 -18681, i16 4097, i16 9896, i16 -20489, i16 1, i16 9896], [8 x i16] [i16 4097, i16 1, i16 -20152, i16 4097, i16 -9, i16 -22726, i16 -9, i16 4097], [8 x i16] [i16 -6, i16 -9, i16 -6, i16 -20489, i16 -7, i16 -18681, i16 -20489, i16 1], [8 x i16] [i16 -9, i16 -10039, i16 -18681, i16 0, i16 17164, i16 9896, i16 -7, i16 -10039]], [9 x [8 x i16]] [[8 x i16] [i16 -9, i16 1, i16 3, i16 -7, i16 -7, i16 3, i16 1, i16 -9], [8 x i16] [i16 -6, i16 4097, i16 -10039, i16 9896, i16 -9, i16 -3, i16 -6, i16 1], [8 x i16] [i16 -6, i16 3, i16 -13287, i16 -18681, i16 3, i16 -20152, i16 -10039, i16 -20152], [8 x i16] [i16 -20489, i16 -6, i16 -9, i16 -6, i16 -20489, i16 -7, i16 -18681, i16 -20489], [8 x i16] [i16 -20152, i16 9896, i16 -22726, i16 -20152, i16 17164, i16 3, i16 0, i16 -6], [8 x i16] [i16 9896, i16 0, i16 -22726, i16 -18681, i16 0, i16 0, i16 -18681, i16 -22726], [8 x i16] [i16 17164, i16 17164, i16 -9, i16 -20489, i16 -3, i16 1, i16 -10039, i16 17164], [8 x i16] [i16 0, i16 9896, i16 -13287, i16 0, i16 -10039, i16 -13287, i16 -22726, i16 17164], [8 x i16] [i16 9896, i16 -20152, i16 0, i16 -20489, i16 0, i16 -20152, i16 9896, i16 -22726]], [9 x [8 x i16]] [[8 x i16] [i16 -6, i16 -20489, i16 -7, i16 -18681, i16 -20489, i16 1, i16 -10039, i16 -6], [8 x i16] [i16 3, i16 -6, i16 0, i16 -20152, i16 -20489, i16 -13287, i16 -13287, i16 -20489], [8 x i16] [i16 -6, i16 -22726, i16 -22726, i16 -6, i16 0, i16 3, i16 17164, i16 -20152], [8 x i16] [i16 9896, i16 17164, i16 0, i16 -18681, i16 -10039, i16 -9, i16 -18681, i16 9896], [8 x i16] [i16 0, i16 17164, i16 0, i16 3, i16 -3, i16 3, i16 0, i16 17164], [8 x i16] [i16 17164, i16 -22726, i16 -13287, i16 -10039, i16 0, i16 -13287, i16 9896, i16 0], [8 x i16] [i16 9896, i16 -6, i16 4459, i16 -20489, i16 17164, i16 1, i16 9896, i16 9896], [8 x i16] [i16 -20152, i16 -20489, i16 -13287, i16 -13287, i16 -20489, i16 -20152, i16 0, i16 -6], [8 x i16] [i16 -20489, i16 -20152, i16 0, i16 -6, i16 3, i16 -13287, i16 -18681, i16 3]]], align 16
@__const.func_16.l_2101 = private unnamed_addr constant [10 x [5 x i32]] [[5 x i32] [i32 1956865557, i32 -4, i32 -1614044550, i32 -4, i32 1956865557], [5 x i32] [i32 1, i32 -7, i32 1, i32 -9, i32 -7], [5 x i32] [i32 1956865557, i32 1048524001, i32 1048524001, i32 1956865557, i32 6], [5 x i32] [i32 1, i32 -1669569494, i32 -2, i32 -7, i32 -7], [5 x i32] [i32 1106409561, i32 1956865557, i32 1106409561, i32 6, i32 1956865557], [5 x i32] [i32 -7, i32 1, i32 -9, i32 -7, i32 -9], [5 x i32] [i32 9, i32 9, i32 -1614044550, i32 1956865557, i32 -4], [5 x i32] [i32 1, i32 1, i32 -9, i32 -9, i32 1], [5 x i32] [i32 -4, i32 1048524001, i32 1106409561, i32 -4, i32 6], [5 x i32] [i32 1, i32 -9, i32 -7, i32 -9, i32 1]], align 16
@__const.func_16.l_2066 = private unnamed_addr constant [8 x i32] [i32 1925855992, i32 344214277, i32 1925855992, i32 344214277, i32 1925855992, i32 344214277, i32 1925855992, i32 344214277], align 16
@g_534 = internal global ptr getelementptr (i8, ptr @g_535, i64 8), align 8
@g_470 = internal global ptr @g_471, align 8
@__const.func_16.l_2123 = private unnamed_addr constant { i8, [3 x i8] } { i8 120, [3 x i8] zeroinitializer }, align 4
@g_1755 = internal global ptr null, align 8
@g_2125 = internal global ptr getelementptr (i8, ptr @g_867, i64 16), align 8
@__const.func_16.l_2141 = private unnamed_addr constant [2 x [7 x i8]] [[7 x i8] c"\FF\FF\FF\FF\FF\FF\FF", [7 x i8] c"\FE\FE\FE\FE\FE\FE\FE"], align 1
@__const.func_16.l_2179 = private unnamed_addr constant [5 x [8 x ptr]] [[8 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146], [8 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146], [8 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146], [8 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146], [8 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146, ptr @g_1146]], align 16
@g_300 = internal global ptr @g_301, align 8
@g_760 = internal global ptr @g_121, align 8
@g_1723 = internal global ptr getelementptr (i8, ptr @g_997, i64 312), align 8
@g_2184 = internal global [3 x [3 x [3 x ptr]]] [[3 x [3 x ptr]] [[3 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146], [3 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146], [3 x ptr] [ptr @g_2182, ptr @g_1146, ptr null]], [3 x [3 x ptr]] [[3 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146], [3 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146], [3 x ptr] [ptr @g_2182, ptr @g_1146, ptr null]], [3 x [3 x ptr]] [[3 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_1146], [3 x ptr] [ptr @g_1146, ptr @g_1146, ptr @g_2182], [3 x ptr] [ptr @g_1146, ptr @g_2182, ptr @g_2182]]], align 16
@constinit = private constant [3 x ptr] zeroinitializer, align 8
@constinit.56 = private constant [3 x ptr] zeroinitializer, align 8
@constinit.57 = private constant [3 x ptr] zeroinitializer, align 8
@constinit.58 = private constant [3 x ptr] zeroinitializer, align 8
@constinit.59 = private constant [3 x ptr] zeroinitializer, align 8
@g_537 = internal global ptr @g_538, align 8
@__const.func_16.l_2482 = private unnamed_addr constant [7 x [2 x i64]] [[2 x i64] [i64 -7600377118515899183, i64 -1], [2 x i64] [i64 -1, i64 -7600377118515899183], [2 x i64] [i64 -1, i64 -1], [2 x i64] [i64 -7600377118515899183, i64 -1], [2 x i64] [i64 -1, i64 -7600377118515899183], [2 x i64] [i64 -1, i64 -1], [2 x i64] [i64 -7600377118515899183, i64 -1]], align 16
@g_971 = internal global ptr getelementptr (i8, ptr @g_107, i64 4), align 8
@__const.func_16.l_2285 = private unnamed_addr constant [1 x [6 x i32]] [[6 x i32] [i32 -1589288044, i32 -1589288044, i32 -1589288044, i32 -1589288044, i32 -1589288044, i32 -1589288044]], align 16
@g_1928 = internal global ptr @g_1929, align 8
@g_337 = internal global ptr @g_338, align 8
@g_963 = internal constant ptr @g_724, align 8
@g_2284 = internal global ptr getelementptr (i8, ptr @g_867, i64 160), align 8
@g_759 = internal global ptr @g_760, align 8
@g_1927 = internal global ptr @g_1928, align 8
@__const.func_16.l_2334 = private unnamed_addr constant [4 x [6 x i16]] [[6 x i16] [i16 -9264, i16 -9264, i16 -5, i16 -9264, i16 -9264, i16 -5], [6 x i16] [i16 -9264, i16 -9264, i16 -5, i16 -9264, i16 -9264, i16 -5], [6 x i16] [i16 -9264, i16 -9264, i16 -5, i16 -9264, i16 -9264, i16 -5], [6 x i16] [i16 -9264, i16 -9264, i16 -5, i16 -9264, i16 -9264, i16 -5]], align 16
@__const.func_16.l_2364 = private unnamed_addr constant [9 x ptr] [ptr null, ptr null, ptr @g_1048, ptr null, ptr null, ptr @g_1048, ptr null, ptr null, ptr @g_1048], align 16
@g_2388 = internal global ptr getelementptr (i8, ptr @g_867, i64 16), align 8
@__const.func_16.l_2397 = private unnamed_addr constant [8 x [7 x [4 x i64]]] [[7 x [4 x i64]] [[4 x i64] [i64 1, i64 -1, i64 8, i64 84682338584786903], [4 x i64] [i64 -6913330989202523986, i64 8, i64 8, i64 -6913330989202523986], [4 x i64] [i64 1, i64 7, i64 3705595031399744253, i64 -1583917047167688559], [4 x i64] [i64 1, i64 -1, i64 -1583917047167688559, i64 -5397402990042143689], [4 x i64] [i64 -1583917047167688559, i64 -5397402990042143689, i64 7, i64 -5397402990042143689], [4 x i64] [i64 8, i64 -1, i64 -1, i64 -1583917047167688559], [4 x i64] [i64 -7196160492408752231, i64 7, i64 -5397402990042143689, i64 -6913330989202523986]], [7 x [4 x i64]] [[4 x i64] [i64 -1, i64 8, i64 84682338584786903, i64 84682338584786903], [4 x i64] [i64 -1, i64 -1, i64 -5397402990042143689, i64 1], [4 x i64] [i64 -7196160492408752231, i64 84682338584786903, i64 -1, i64 7], [4 x i64] [i64 8, i64 1, i64 7, i64 -1], [4 x i64] [i64 -1583917047167688559, i64 1, i64 -1583917047167688559, i64 7], [4 x i64] [i64 1, i64 84682338584786903, i64 3705595031399744253, i64 1], [4 x i64] [i64 1, i64 -1, i64 8, i64 84682338584786903]], [7 x [4 x i64]] [[4 x i64] [i64 -6913330989202523986, i64 8, i64 8, i64 -6913330989202523986], [4 x i64] [i64 1, i64 7, i64 3705595031399744253, i64 -1583917047167688559], [4 x i64] [i64 1, i64 -1, i64 -1583917047167688559, i64 -5397402990042143689], [4 x i64] [i64 -1583917047167688559, i64 -5397402990042143689, i64 7, i64 -5397402990042143689], [4 x i64] [i64 8, i64 -1, i64 -1, i64 -1583917047167688559], [4 x i64] [i64 -7196160492408752231, i64 7, i64 -5397402990042143689, i64 -6913330989202523986], [4 x i64] [i64 -1, i64 8, i64 84682338584786903, i64 84682338584786903]], [7 x [4 x i64]] [[4 x i64] [i64 -1, i64 -1, i64 -5397402990042143689, i64 1], [4 x i64] [i64 -7196160492408752231, i64 84682338584786903, i64 -1, i64 7], [4 x i64] [i64 8, i64 1, i64 7, i64 -1], [4 x i64] [i64 -1583917047167688559, i64 1, i64 -1583917047167688559, i64 7], [4 x i64] [i64 1, i64 84682338584786903, i64 3705595031399744253, i64 1], [4 x i64] [i64 1, i64 -1, i64 8, i64 84682338584786903], [4 x i64] [i64 -1, i64 -6913330989202523986, i64 -6913330989202523986, i64 -1]], [7 x [4 x i64]] [[4 x i64] [i64 7, i64 -1, i64 7, i64 84682338584786903], [4 x i64] [i64 1, i64 3705595031399744253, i64 84682338584786903, i64 1], [4 x i64] [i64 84682338584786903, i64 1, i64 -7196160492408752231, i64 1], [4 x i64] [i64 -6913330989202523986, i64 3705595031399744253, i64 -5397402990042143689, i64 84682338584786903], [4 x i64] [i64 -1583917047167688559, i64 -1, i64 1, i64 -1], [4 x i64] [i64 -5397402990042143689, i64 -6913330989202523986, i64 8, i64 8], [4 x i64] [i64 -5397402990042143689, i64 -5397402990042143689, i64 1, i64 7]], [7 x [4 x i64]] [[4 x i64] [i64 -1583917047167688559, i64 8, i64 -5397402990042143689, i64 -1], [4 x i64] [i64 -6913330989202523986, i64 1, i64 -7196160492408752231, i64 -5397402990042143689], [4 x i64] [i64 84682338584786903, i64 1, i64 84682338584786903, i64 -1], [4 x i64] [i64 1, i64 8, i64 7, i64 7], [4 x i64] [i64 7, i64 -5397402990042143689, i64 -6913330989202523986, i64 8], [4 x i64] [i64 -1, i64 -6913330989202523986, i64 -6913330989202523986, i64 -1], [4 x i64] [i64 7, i64 -1, i64 7, i64 84682338584786903]], [7 x [4 x i64]] [[4 x i64] [i64 1, i64 3705595031399744253, i64 84682338584786903, i64 1], [4 x i64] [i64 84682338584786903, i64 1, i64 -7196160492408752231, i64 1], [4 x i64] [i64 -6913330989202523986, i64 3705595031399744253, i64 -5397402990042143689, i64 84682338584786903], [4 x i64] [i64 -1583917047167688559, i64 -1, i64 1, i64 -1], [4 x i64] [i64 -5397402990042143689, i64 -6913330989202523986, i64 8, i64 8], [4 x i64] [i64 -5397402990042143689, i64 -5397402990042143689, i64 1, i64 7], [4 x i64] [i64 -1583917047167688559, i64 8, i64 -5397402990042143689, i64 -1]], [7 x [4 x i64]] [[4 x i64] [i64 -6913330989202523986, i64 1, i64 -7196160492408752231, i64 -5397402990042143689], [4 x i64] [i64 84682338584786903, i64 1, i64 84682338584786903, i64 -1], [4 x i64] [i64 1, i64 8, i64 7, i64 7], [4 x i64] [i64 7, i64 -5397402990042143689, i64 -6913330989202523986, i64 8], [4 x i64] [i64 -1, i64 -6913330989202523986, i64 -6913330989202523986, i64 -1], [4 x i64] [i64 7, i64 -1, i64 7, i64 84682338584786903], [4 x i64] [i64 1, i64 3705595031399744253, i64 84682338584786903, i64 1]]], align 16
@__const.func_16.l_2449 = private unnamed_addr constant [3 x [6 x [6 x i32]]] [[6 x [6 x i32]] [[6 x i32] [i32 1522664245, i32 4, i32 4, i32 1522664245, i32 2, i32 -3], [6 x i32] [i32 -3, i32 1522664245, i32 -569107888, i32 1522664245, i32 -3, i32 0], [6 x i32] [i32 1522664245, i32 -3, i32 0, i32 0, i32 -3, i32 1522664245], [6 x i32] [i32 4, i32 1522664245, i32 2, i32 -3, i32 2, i32 1522664245], [6 x i32] [i32 2, i32 4, i32 0, i32 -569107888, i32 -569107888, i32 0], [6 x i32] [i32 2, i32 2, i32 -569107888, i32 -3, i32 1, i32 -3]], [6 x [6 x i32]] [[6 x i32] [i32 4, i32 2, i32 4, i32 0, i32 -569107888, i32 -569107888], [6 x i32] [i32 1522664245, i32 4, i32 4, i32 1522664245, i32 2, i32 -3], [6 x i32] [i32 -3, i32 1522664245, i32 -569107888, i32 1522664245, i32 -3, i32 0], [6 x i32] [i32 1522664245, i32 -3, i32 0, i32 0, i32 -3, i32 1522664245], [6 x i32] [i32 4, i32 1522664245, i32 2, i32 -3, i32 2, i32 1522664245], [6 x i32] [i32 2, i32 4, i32 0, i32 -569107888, i32 -569107888, i32 0]], [6 x [6 x i32]] [[6 x i32] [i32 2, i32 2, i32 -569107888, i32 0, i32 1522664245, i32 0], [6 x i32] [i32 -3, i32 1, i32 -3, i32 -569107888, i32 2, i32 2], [6 x i32] [i32 4, i32 -3, i32 -3, i32 4, i32 1, i32 0], [6 x i32] [i32 0, i32 4, i32 2, i32 4, i32 0, i32 -569107888], [6 x i32] [i32 4, i32 0, i32 -569107888, i32 -569107888, i32 0, i32 4], [6 x i32] [i32 -3, i32 4, i32 1, i32 0, i32 1, i32 4]]], align 16
@g_2462 = internal global ptr @g_2463, align 8
@__const.func_16.l_2488 = private unnamed_addr constant [8 x [9 x [3 x i32]]] [[9 x [3 x i32]] [[3 x i32] [i32 6, i32 1, i32 7], [3 x i32] [i32 -1999320297, i32 -1, i32 -1], [3 x i32] [i32 1559794098, i32 -2073289602, i32 -1], [3 x i32] [i32 -1, i32 0, i32 7], [3 x i32] [i32 -2013550824, i32 1, i32 -2013550824], [3 x i32] [i32 -6, i32 -1, i32 1], [3 x i32] [i32 -1, i32 -6, i32 1], [3 x i32] [i32 1559794098, i32 1, i32 0], [3 x i32] [i32 685924181, i32 -1099222497, i32 0]], [9 x [3 x i32]] [[3 x i32] [i32 1559794098, i32 1, i32 1042586249], [3 x i32] [i32 -1, i32 685924181, i32 7], [3 x i32] [i32 -6, i32 6, i32 1], [3 x i32] [i32 -2013550824, i32 -1, i32 -2073289602], [3 x i32] [i32 -1, i32 852401147, i32 1934977673], [3 x i32] [i32 1559794098, i32 852401147, i32 -948019808], [3 x i32] [i32 -1999320297, i32 -1, i32 0], [3 x i32] [i32 6, i32 6, i32 -1], [3 x i32] [i32 0, i32 685924181, i32 0]], [9 x [3 x i32]] [[3 x i32] [i32 1, i32 1, i32 1934977673], [3 x i32] [i32 -2013550824, i32 -1099222497, i32 1559794098], [3 x i32] [i32 -1, i32 1, i32 1934977673], [3 x i32] [i32 6, i32 -6, i32 0], [3 x i32] [i32 1, i32 -1, i32 -1], [3 x i32] [i32 -2073289602, i32 1, i32 0], [3 x i32] [i32 0, i32 0, i32 -948019808], [3 x i32] [i32 -6, i32 -2073289602, i32 1934977673], [3 x i32] [i32 -6, i32 -1, i32 -2073289602]], [9 x [3 x i32]] [[3 x i32] [i32 0, i32 1, i32 1], [3 x i32] [i32 -2073289602, i32 852401147, i32 7], [3 x i32] [i32 1, i32 -1099222497, i32 1042586249], [3 x i32] [i32 6, i32 -2073289602, i32 0], [3 x i32] [i32 -1, i32 -1999320297, i32 0], [3 x i32] [i32 -2013550824, i32 -2073289602, i32 1], [3 x i32] [i32 1, i32 -1099222497, i32 1], [3 x i32] [i32 0, i32 852401147, i32 -2013550824], [3 x i32] [i32 6, i32 1, i32 7]], [9 x [3 x i32]] [[3 x i32] [i32 -1999320297, i32 -1, i32 -1], [3 x i32] [i32 1559794098, i32 -2073289602, i32 -1], [3 x i32] [i32 -1, i32 0, i32 7], [3 x i32] [i32 -2013550824, i32 1, i32 -2013550824], [3 x i32] [i32 -6, i32 -1, i32 1], [3 x i32] [i32 -1, i32 -6, i32 1], [3 x i32] [i32 1559794098, i32 1, i32 0], [3 x i32] [i32 685924181, i32 -1099222497, i32 0], [3 x i32] [i32 1559794098, i32 1, i32 1042586249]], [9 x [3 x i32]] [[3 x i32] [i32 -1, i32 685924181, i32 7], [3 x i32] [i32 -6, i32 6, i32 1], [3 x i32] [i32 -2013550824, i32 -1, i32 -2073289602], [3 x i32] [i32 -1, i32 852401147, i32 1934977673], [3 x i32] [i32 1559794098, i32 852401147, i32 -948019808], [3 x i32] [i32 -1999320297, i32 -1, i32 0], [3 x i32] [i32 6, i32 6, i32 -1], [3 x i32] [i32 0, i32 685924181, i32 1042586249], [3 x i32] [i32 1, i32 759244777, i32 0]], [9 x [3 x i32]] [[3 x i32] [i32 -9, i32 -6, i32 -1084202030], [3 x i32] [i32 1, i32 1, i32 0], [3 x i32] [i32 1446037243, i32 685924181, i32 1042586249], [3 x i32] [i32 7, i32 -2013550824, i32 1559794098], [3 x i32] [i32 -9, i32 759244777, i32 1], [3 x i32] [i32 1934977673, i32 -225574738, i32 0], [3 x i32] [i32 685924181, i32 -9, i32 0], [3 x i32] [i32 685924181, i32 1, i32 -9], [3 x i32] [i32 1934977673, i32 1, i32 1]], [9 x [3 x i32]] [[3 x i32] [i32 -9, i32 -1999320297, i32 0], [3 x i32] [i32 7, i32 -6, i32 1], [3 x i32] [i32 1446037243, i32 -9, i32 1], [3 x i32] [i32 1, i32 0, i32 1042586249], [3 x i32] [i32 -9, i32 -9, i32 1], [3 x i32] [i32 1, i32 -6, i32 7], [3 x i32] [i32 1934977673, i32 -1999320297, i32 -9], [3 x i32] [i32 1446037243, i32 1, i32 0], [3 x i32] [i32 0, i32 1, i32 1559794098]]], align 16
@g_2463 = internal global ptr @g_2464, align 8
@g_535 = internal global [5 x ptr] [ptr @g_536, ptr @g_536, ptr @g_536, ptr @g_536, ptr @g_536], align 16
@g_301 = internal global ptr null, align 8
@g_538 = internal constant ptr null, align 8
@g_1929 = internal global ptr null, align 8
@__const.func_22.l_1417 = private unnamed_addr constant [4 x [5 x [1 x ptr]]] [[5 x [1 x ptr]] [[1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300]], [5 x [1 x ptr]] [[1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300]], [5 x [1 x ptr]] [[1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300]], [5 x [1 x ptr]] [[1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300], [1 x ptr] [ptr @g_300]]], align 16
@__const.func_22.l_1443 = private unnamed_addr constant [6 x [9 x [2 x i32]]] [[9 x [2 x i32]] [[2 x i32] [i32 1, i32 1], [2 x i32] [i32 -1677552504, i32 1], [2 x i32] [i32 -1439784383, i32 -1658149209], [2 x i32] [i32 1, i32 -7], [2 x i32] [i32 9, i32 1], [2 x i32] [i32 1258952007, i32 -1], [2 x i32] [i32 1258952007, i32 1], [2 x i32] [i32 9, i32 -7], [2 x i32] [i32 1, i32 -1658149209]], [9 x [2 x i32]] [[2 x i32] [i32 -1439784383, i32 1], [2 x i32] [i32 -1677552504, i32 1], [2 x i32] [i32 1, i32 1535063397], [2 x i32] [i32 -1, i32 -2], [2 x i32] [i32 -452475910, i32 1268711227], [2 x i32] [i32 -1, i32 -1439784383], [2 x i32] [i32 4, i32 -1729007354], [2 x i32] [i32 1727707099, i32 917189414], [2 x i32] [i32 1, i32 8]], [9 x [2 x i32]] [[2 x i32] [i32 -872395375, i32 9], [2 x i32] [i32 185930332, i32 4], [2 x i32] [i32 491149977, i32 -872395375], [2 x i32] [i32 -403636699, i32 9], [2 x i32] [i32 -1014764973, i32 -1], [2 x i32] [i32 3, i32 -105562081], [2 x i32] [i32 -7, i32 -105562081], [2 x i32] [i32 3, i32 -1], [2 x i32] [i32 -1014764973, i32 9]], [9 x [2 x i32]] [[2 x i32] [i32 -403636699, i32 -872395375], [2 x i32] [i32 491149977, i32 4], [2 x i32] [i32 185930332, i32 9], [2 x i32] [i32 -872395375, i32 8], [2 x i32] [i32 1, i32 917189414], [2 x i32] [i32 1727707099, i32 -1729007354], [2 x i32] [i32 4, i32 -1439784383], [2 x i32] [i32 -1, i32 1268711227], [2 x i32] [i32 -452475910, i32 -2]], [9 x [2 x i32]] [[2 x i32] [i32 -1, i32 1535063397], [2 x i32] [i32 1, i32 1], [2 x i32] [i32 -1677552504, i32 1], [2 x i32] [i32 -1439784383, i32 -1658149209], [2 x i32] [i32 1, i32 -7], [2 x i32] [i32 9, i32 1], [2 x i32] [i32 1258952007, i32 -1], [2 x i32] [i32 1258952007, i32 1], [2 x i32] [i32 9, i32 -7]], [9 x [2 x i32]] [[2 x i32] [i32 1, i32 -1658149209], [2 x i32] [i32 -1439784383, i32 1], [2 x i32] [i32 -1677552504, i32 1], [2 x i32] [i32 1, i32 1535063397], [2 x i32] [i32 -1, i32 -2], [2 x i32] [i32 -452475910, i32 1268711227], [2 x i32] [i32 -1, i32 -1439784383], [2 x i32] [i32 4, i32 -1729007354], [2 x i32] [i32 1727707099, i32 1535063397]]], align 16
@__const.func_22.l_1454 = private unnamed_addr constant [5 x ptr] [ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121, ptr @g_121], align 16
@__const.func_22.l_1746 = private unnamed_addr constant [6 x i32] [i32 1475101303, i32 -1, i32 1475101303, i32 1475101303, i32 -1, i32 1475101303], align 16
@__const.func_22.l_1811 = private unnamed_addr constant [3 x i32] [i32 1661389486, i32 1661389486, i32 1661389486], align 4
@__const.func_22.l_1822 = private unnamed_addr constant { i8, [3 x i8] } { i8 -7, [3 x i8] zeroinitializer }, align 4
@__const.func_22.l_1953 = private unnamed_addr constant [6 x [8 x [5 x i32]]] [[8 x [5 x i32]] [[5 x i32] [i32 1, i32 1, i32 0, i32 -1220649672, i32 0], [5 x i32] [i32 -464985555, i32 -464985555, i32 7, i32 -1, i32 1625570493], [5 x i32] [i32 -349461526, i32 -9, i32 0, i32 -3, i32 43264523], [5 x i32] [i32 -800696949, i32 0, i32 1902879737, i32 -7, i32 8], [5 x i32] [i32 -665402721, i32 -9, i32 399630877, i32 -356031498, i32 -348770207], [5 x i32] [i32 1494187970, i32 -464985555, i32 -1, i32 -1, i32 -239172020], [5 x i32] [i32 7, i32 1, i32 -665402721, i32 1625570493, i32 -903228321], [5 x i32] [i32 1238837505, i32 1, i32 1682486593, i32 9, i32 906635880]], [8 x [5 x i32]] [[5 x i32] [i32 -2000472681, i32 -3, i32 1494187970, i32 1, i32 1037233394], [5 x i32] [i32 0, i32 -611930225, i32 -1, i32 1037233394, i32 -1029201988], [5 x i32] [i32 -7, i32 -2057449802, i32 -1, i32 -348770207, i32 -1029201988], [5 x i32] [i32 0, i32 1682486593, i32 0, i32 -108000054, i32 1037233394], [5 x i32] [i32 1, i32 -108000054, i32 0, i32 1238837505, i32 906635880], [5 x i32] [i32 -108000054, i32 -349461526, i32 -348770207, i32 -339274326, i32 -903228321], [5 x i32] [i32 -5, i32 -1972025383, i32 9, i32 -239172020, i32 -239172020], [5 x i32] [i32 -7, i32 -1, i32 -7, i32 -2000472681, i32 -348770207]], [8 x [5 x i32]] [[5 x i32] [i32 -1029201988, i32 906635880, i32 -611930225, i32 1, i32 8], [5 x i32] [i32 -339274326, i32 -763336295, i32 -1, i32 0, i32 43264523], [5 x i32] [i32 399630877, i32 1, i32 -611930225, i32 8, i32 1625570493], [5 x i32] [i32 0, i32 -763336295, i32 -1972025383, i32 -2057449802, i32 -348770207], [5 x i32] [i32 -348770207, i32 1, i32 -356031498, i32 0, i32 0], [5 x i32] [i32 -1367338844, i32 -348770207, i32 399630877, i32 -339274326, i32 1625570493], [5 x i32] [i32 -1, i32 -7, i32 0, i32 14066086, i32 215569427], [5 x i32] [i32 -903228321, i32 -800696949, i32 -1, i32 0, i32 -9]], [8 x [5 x i32]] [[5 x i32] [i32 -2086456482, i32 0, i32 -1, i32 -3, i32 -349461526], [5 x i32] [i32 -2086456482, i32 0, i32 -7, i32 1, i32 -5], [5 x i32] [i32 -903228321, i32 -1367338844, i32 -800696949, i32 -9, i32 -1], [5 x i32] [i32 -1, i32 0, i32 -464985555, i32 8, i32 -763336295], [5 x i32] [i32 -1367338844, i32 1, i32 -3, i32 -800696949, i32 0], [5 x i32] [i32 -348770207, i32 1, i32 1, i32 -348770207, i32 14066086], [5 x i32] [i32 0, i32 -782553305, i32 -1, i32 1, i32 0], [5 x i32] [i32 -1, i32 -665402721, i32 -349461526, i32 0, i32 1]], [8 x [5 x i32]] [[5 x i32] [i32 1, i32 0, i32 -1822676303, i32 1, i32 -239172020], [5 x i32] [i32 -1, i32 -5, i32 1902879737, i32 -348770207, i32 1], [5 x i32] [i32 -1972025383, i32 -2057449802, i32 -348770207, i32 -800696949, i32 1682486593], [5 x i32] [i32 -1, i32 -239172020, i32 -1955778924, i32 8, i32 -1367338844], [5 x i32] [i32 -1029201988, i32 -1, i32 1, i32 -9, i32 -1], [5 x i32] [i32 1494187970, i32 -2086456482, i32 -1, i32 1, i32 7], [5 x i32] [i32 0, i32 -349461526, i32 0, i32 -3, i32 8], [5 x i32] [i32 -1, i32 -349461526, i32 -903228321, i32 0, i32 -1972025383]], [8 x [5 x i32]] [[5 x i32] [i32 -1822676303, i32 -2086456482, i32 7, i32 14066086, i32 -7], [5 x i32] [i32 0, i32 -1, i32 -763336295, i32 -339274326, i32 -782553305], [5 x i32] [i32 -599487166, i32 -239172020, i32 -1, i32 0, i32 1037233394], [5 x i32] [i32 1902879737, i32 -2057449802, i32 1, i32 -2057449802, i32 1902879737], [5 x i32] [i32 -800696949, i32 -5, i32 6, i32 -1220649672, i32 -1955778924], [5 x i32] [i32 -3, i32 0, i32 -2057449802, i32 -782553305, i32 -665402721], [5 x i32] [i32 -611572466, i32 -665402721, i32 -1, i32 -5, i32 -1955778924], [5 x i32] [i32 0, i32 -782553305, i32 1037233394, i32 0, i32 1902879737]]], align 16
@__const.func_22.l_1730 = private unnamed_addr constant [10 x [8 x i8]] [[8 x i8] c"\FF\01\00\01\00\01\FF\C0", [8 x i8] c"\00\01\FF\C0\0D\0D\C0\FF", [8 x i8] c"22\013\0D\01\06\01", [8 x i8] c"\00\FF3\FF\00\FA2\01", [8 x i8] c"\FF\0D\0633\06\0D\FF", [8 x i8] c"\01\FA\06\C02\002\C0", [8 x i8] c"3\013\01\C0\00\06\06", [8 x i8] c"\06\FA\01\01\FA\06\C02", [8 x i8] c"\06\0D\FF\FA\C0\FA\FF\0D", [8 x i8] c"3\FF\00\FA2\01\012"], align 16
@g_1418 = internal global [10 x [9 x ptr]] [[9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300], [9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300], [9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300], [9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300], [9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300], [9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300], [9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300], [9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300], [9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300], [9 x ptr] [ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300, ptr @g_300]], align 16
@__const.func_22.l_1644 = private unnamed_addr constant [3 x [1 x [10 x i32]]] [[1 x [10 x i32]] [[10 x i32] [i32 1344617225, i32 1344617225, i32 527954976, i32 -1, i32 1, i32 -1, i32 527954976, i32 1344617225, i32 1344617225, i32 527954976]], [1 x [10 x i32]] [[10 x i32] [i32 1647750554, i32 -1, i32 0, i32 0, i32 -1, i32 1647750554, i32 527954976, i32 1647750554, i32 -1, i32 0]], [1 x [10 x i32]] [[10 x i32] [i32 -5, i32 1344617225, i32 -5, i32 0, i32 527954976, i32 527954976, i32 0, i32 -5, i32 1344617225, i32 -5]]], align 16
@__const.func_22.l_1444 = private unnamed_addr constant [5 x [3 x i32]] [[3 x i32] [i32 -626409267, i32 1, i32 -5989904], [3 x i32] [i32 1, i32 -626409267, i32 -626409267], [3 x i32] [i32 -5989904, i32 -626409267, i32 -1522216163], [3 x i32] [i32 0, i32 1, i32 604818172], [3 x i32] [i32 -5989904, i32 -5989904, i32 604818172]], align 16
@__const.func_22.l_1490 = private unnamed_addr constant [7 x i32] [i32 2033937408, i32 2033937408, i32 2033937408, i32 2033937408, i32 2033937408, i32 2033937408, i32 2033937408], align 16
@g_1463 = internal global ptr getelementptr (i8, ptr @g_107, i64 4), align 8
@g_1464 = internal global ptr @g_992, align 8
@g_1195 = internal global ptr getelementptr (i8, ptr @g_867, i64 16), align 8
@g_1467 = internal global ptr getelementptr (i8, ptr @g_867, i64 16), align 8
@__const.func_22.l_1512 = private unnamed_addr constant { i8, [3 x i8] } { i8 -84, [3 x i8] zeroinitializer }, align 4
@__const.func_22.l_1520 = private unnamed_addr constant [10 x i32] [i32 105760267, i32 105760267, i32 105760267, i32 105760267, i32 105760267, i32 105760267, i32 105760267, i32 105760267, i32 105760267, i32 105760267], align 16
@__const.func_22.l_1547 = private unnamed_addr constant [10 x i8] c"\95\D9\95\D9\95\D9\95\D9\95\D9", align 1
@g_1071 = internal global ptr getelementptr (i8, ptr @g_107, i64 4), align 8
@__const.func_22.l_1589 = private unnamed_addr constant [8 x i32] [i32 -1, i32 1, i32 1, i32 -1, i32 1, i32 1, i32 -1, i32 1], align 16
@g_1577 = internal global ptr getelementptr (i8, ptr @g_867, i64 56), align 8
@g_1293 = internal constant ptr getelementptr (i8, ptr @g_867, i64 24), align 8
@g_1249 = internal global [2 x [6 x [10 x ptr]]] [[6 x [10 x ptr]] [[10 x ptr] [ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr null, ptr null, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250], [10 x ptr] [ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250], [10 x ptr] [ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250], [10 x ptr] [ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250], [10 x ptr] [ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr null, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr null], [10 x ptr] [ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250]], [6 x [10 x ptr]] [[10 x ptr] [ptr @g_1250, ptr null, ptr @g_1250, ptr null, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250], [10 x ptr] [ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr null, ptr @g_1250, ptr @g_1250, ptr @g_1250], [10 x ptr] [ptr null, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr null, ptr null, ptr @g_1250, ptr @g_1250], [10 x ptr] [ptr null, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr @g_1250, ptr null, ptr @g_1250, ptr null], [10 x ptr] [ptr @g_1250, ptr @g_1250, ptr null, ptr @g_1250, ptr null, ptr @g_1250, ptr null, ptr @g_1250, ptr @g_1250, ptr @g_1250], [10 x ptr] [ptr @g_1250, ptr @g_1250, ptr null, ptr null, ptr @g_1250, ptr @g_1250, ptr null, ptr null, ptr @g_1250, ptr @g_1250]]], align 16
@__const.func_22.l_1681 = private unnamed_addr constant [10 x [10 x i32]] [[10 x i32] [i32 -8, i32 1407274410, i32 1997125639, i32 -2075887422, i32 8, i32 -2075887422, i32 1997125639, i32 1407274410, i32 -8, i32 -2075887422], [10 x i32] [i32 3, i32 1407274410, i32 -1, i32 595888742, i32 923287418, i32 1407274410, i32 923287418, i32 -576918431, i32 3, i32 -2075887422], [10 x i32] [i32 -8, i32 -1, i32 -1378751728, i32 -576918431, i32 -1497277907, i32 -1, i32 1997125639, i32 -1, i32 -1497277907, i32 -576918431], [10 x i32] [i32 -1, i32 -576918431, i32 -1, i32 -1, i32 923287418, i32 -1, i32 -1, i32 -2075887422, i32 -1, i32 -1], [10 x i32] [i32 -8, i32 -2075887422, i32 1931634219, i32 -2075887422, i32 -8, i32 1407274410, i32 1997125639, i32 -2075887422, i32 8, i32 -2075887422], [10 x i32] [i32 923287418, i32 -1, i32 -1, i32 -576918431, i32 -1, i32 -1, i32 923287418, i32 -1, i32 -1, i32 -2075887422], [10 x i32] [i32 -1497277907, i32 -576918431, i32 -1378751728, i32 -1, i32 -8, i32 -1, i32 -1378751728, i32 -576918431, i32 -1497277907, i32 -1], [10 x i32] [i32 923287418, i32 -576918431, i32 3, i32 -2075887422, i32 923287418, i32 595888742, i32 923287418, i32 -2075887422, i32 3, i32 -576918431], [10 x i32] [i32 -8, i32 -1, i32 -1378751728, i32 -2075887422, i32 -1497277907, i32 -1, i32 1997125639, i32 -1, i32 -1497277907, i32 -2075887422], [10 x i32] [i32 -1, i32 -2075887422, i32 -1, i32 -1, i32 923287418, i32 -1, i32 -1, i32 -576918431, i32 -1, i32 -1]], align 16
@__const.func_22.l_1703 = private unnamed_addr constant [6 x [9 x i8]] [[9 x i8] c"\FA\FAg\FF\AEq\A8\00\A6", [9 x i8] c"\02\09E\1E\A6\1F\1F\A6\1E", [9 x i8] c"gqg\00\F9\09\A1\A6\AE", [9 x i8] c"qE\FA\AE\A1\00\1E\00\A1", [9 x i8] c"\00\1E\1E\00E\00\00g\A1", [9 x i8] c"gg\A8\1E\1F\AE\F9\F9\AE"], align 16
@g_1663 = internal global ptr @g_1662, align 8
@g_976 = internal global ptr getelementptr (i8, ptr @g_867, i64 160), align 8
@g_1250 = internal global ptr @g_122, align 8
@__const.func_22.l_1728 = private unnamed_addr constant [7 x [5 x [7 x i32]]] [[5 x [7 x i32]] [[7 x i32] [i32 0, i32 1527582336, i32 1, i32 65991285, i32 1, i32 0, i32 0], [7 x i32] [i32 -2032239621, i32 1, i32 -448550234, i32 1, i32 -2032239621, i32 -569877666, i32 2135446299], [7 x i32] [i32 0, i32 -1, i32 1539084619, i32 1428679122, i32 0, i32 2, i32 0], [7 x i32] [i32 0, i32 -2055997980, i32 1, i32 2135446299, i32 -526669316, i32 0, i32 1], [7 x i32] [i32 0, i32 1428679122, i32 -2032239621, i32 0, i32 -680117423, i32 1424604064, i32 1773209018]], [5 x [7 x i32]] [[7 x i32] [i32 792470072, i32 695682045, i32 2135446299, i32 0, i32 -2, i32 -2026667897, i32 1], [7 x i32] [i32 1, i32 -449901813, i32 3, i32 -4, i32 444253624, i32 3, i32 695682045], [7 x i32] [i32 0, i32 1, i32 4, i32 0, i32 -448550234, i32 1539084619, i32 0], [7 x i32] [i32 7, i32 1, i32 -1511611480, i32 1362090164, i32 -448550234, i32 4, i32 -4], [7 x i32] [i32 -2026667897, i32 0, i32 -2032239621, i32 0, i32 444253624, i32 -4, i32 -481476677]], [5 x [7 x i32]] [[7 x i32] [i32 0, i32 0, i32 7, i32 1527582336, i32 -2, i32 1, i32 1], [7 x i32] [i32 1827116798, i32 1527582336, i32 -1, i32 -1, i32 1527582336, i32 1827116798, i32 0], [7 x i32] [i32 -1511611480, i32 4, i32 0, i32 1428679122, i32 1773209018, i32 -2032239621, i32 7], [7 x i32] [i32 0, i32 4, i32 -1759681740, i32 -569877666, i32 0, i32 4, i32 1], [7 x i32] [i32 0, i32 4, i32 1, i32 -449901813, i32 792470072, i32 695682045, i32 2135446299]], [5 x [7 x i32]] [[7 x i32] [i32 0, i32 1527582336, i32 1424604064, i32 1773209018, i32 8, i32 1428679122, i32 3], [7 x i32] [i32 -1759681740, i32 0, i32 -2055997980, i32 8, i32 695682045, i32 1598137909, i32 0], [7 x i32] [i32 761739213, i32 0, i32 695682045, i32 -481476677, i32 -2032239621, i32 -680117423, i32 -1464062604], [7 x i32] [i32 3, i32 1, i32 -4, i32 7, i32 1, i32 -680117423, i32 1783034073], [7 x i32] [i32 1860289148, i32 1, i32 65991285, i32 0, i32 -4, i32 1598137909, i32 1362090164]], [5 x [7 x i32]] [[7 x i32] [i32 8, i32 -449901813, i32 1, i32 0, i32 -2055997980, i32 1428679122, i32 761739213], [7 x i32] [i32 0, i32 695682045, i32 0, i32 -858843814, i32 0, i32 695682045, i32 0], [7 x i32] [i32 1, i32 -1252324436, i32 1362090164, i32 0, i32 -526669316, i32 4, i32 1428679122], [7 x i32] [i32 1527582336, i32 1362090164, i32 1, i32 4, i32 1471316604, i32 -2032239621, i32 8], [7 x i32] [i32 -858843814, i32 1, i32 1362090164, i32 -4, i32 0, i32 1827116798, i32 -1511611480]], [5 x [7 x i32]] [[7 x i32] [i32 -569877666, i32 1860289148, i32 0, i32 1, i32 129339226, i32 1, i32 792470072], [7 x i32] [i32 -4, i32 -1, i32 1, i32 1424604064, i32 1, i32 -4, i32 -1], [7 x i32] [i32 1, i32 1598137909, i32 65991285, i32 0, i32 -569877666, i32 4, i32 1], [7 x i32] [i32 0, i32 1773209018, i32 -4, i32 2135446299, i32 -1759681740, i32 1539084619, i32 1], [7 x i32] [i32 -1464062604, i32 -5, i32 695682045, i32 0, i32 1, i32 3, i32 -1]], [5 x [7 x i32]] [[7 x i32] [i32 -449901813, i32 1, i32 -2055997980, i32 -680117423, i32 4, i32 -2026667897, i32 792470072], [7 x i32] [i32 3, i32 -1511611480, i32 1424604064, i32 1783034073, i32 1783034073, i32 1424604064, i32 -1511611480], [7 x i32] [i32 3, i32 1362090164, i32 7, i32 -1464062604, i32 1783034073, i32 4, i32 4], [7 x i32] [i32 -1, i32 2135446299, i32 0, i32 -2026667897, i32 0, i32 1, i32 -1252324436], [7 x i32] [i32 1539084619, i32 1, i32 -1, i32 -1464062604, i32 0, i32 -448550234, i32 0]]], align 16
@__const.func_22.l_1729 = private unnamed_addr constant [8 x i32] [i32 6, i32 6, i32 6, i32 6, i32 6, i32 6, i32 6, i32 6], align 16
@g_1381 = internal global ptr @g_955, align 8
@__const.func_22.l_1853 = private unnamed_addr constant [2 x [6 x i32]] [[6 x i32] [i32 -9, i32 -9, i32 -9, i32 -9, i32 -9, i32 -9], [6 x i32] [i32 -9, i32 -9, i32 -9, i32 -9, i32 -9, i32 -9]], align 16
@__const.func_22.l_1882 = private unnamed_addr constant [7 x [4 x i32]] [[4 x i32] [i32 792925655, i32 792925655, i32 356436699, i32 1], [4 x i32] [i32 1, i32 871440481, i32 1, i32 356436699], [4 x i32] [i32 1, i32 356436699, i32 356436699, i32 1], [4 x i32] [i32 792925655, i32 356436699, i32 1, i32 356436699], [4 x i32] [i32 356436699, i32 871440481, i32 1, i32 1], [4 x i32] [i32 792925655, i32 792925655, i32 356436699, i32 1], [4 x i32] [i32 1, i32 871440481, i32 1, i32 356436699]], align 16
@g_135 = internal global [3 x [5 x ptr]] [[5 x ptr] [ptr @g_38, ptr @g_38, ptr @g_38, ptr @g_38, ptr @g_38], [5 x ptr] [ptr @g_38, ptr @g_38, ptr null, ptr null, ptr @g_38], [5 x ptr] [ptr @g_38, ptr @g_38, ptr null, ptr @g_38, ptr @g_38]], align 16
@__const.func_22.l_1876 = private unnamed_addr constant [8 x [9 x i32]] [[9 x i32] [i32 1, i32 -2070760942, i32 -1, i32 -2070760942, i32 1, i32 0, i32 7, i32 0, i32 -2113736646], [9 x i32] [i32 7, i32 0, i32 1, i32 -2070760942, i32 -1, i32 -2070760942, i32 1, i32 0, i32 7], [9 x i32] [i32 138364004, i32 -1, i32 1, i32 1, i32 0, i32 0, i32 2, i32 0, i32 0], [9 x i32] [i32 -2113736646, i32 2, i32 2, i32 -2113736646, i32 -2070760942, i32 -1, i32 -8, i32 0, i32 1], [9 x i32] [i32 138364004, i32 0, i32 2, i32 585669116, i32 585669116, i32 2, i32 0, i32 138364004, i32 -1], [9 x i32] [i32 7, i32 585669116, i32 1, i32 138364004, i32 -2070760942, i32 0, i32 0, i32 -2070760942, i32 138364004], [9 x i32] [i32 1, i32 7, i32 1, i32 -1, i32 0, i32 585669116, i32 -8, i32 -1, i32 -1], [9 x i32] [i32 2, i32 7, i32 -1, i32 0, i32 -1, i32 7, i32 2, i32 -8, i32 1]], align 16
@__const.func_22.l_1941 = private unnamed_addr constant [5 x i32] [i32 -1660413707, i32 -1660413707, i32 -1660413707, i32 -1660413707, i32 -1660413707], align 16
@__const.func_22.l_1942 = private unnamed_addr constant [4 x [7 x [4 x i64]]] [[7 x [4 x i64]] [[4 x i64] [i64 -4374721770212519794, i64 -7349893763806511026, i64 -4656652402251956391, i64 -3321512399600620003], [4 x i64] [i64 8448317939528937026, i64 666807760132757818, i64 1, i64 -9], [4 x i64] [i64 1, i64 2, i64 0, i64 -3236928967074974831], [4 x i64] [i64 4958879148949019750, i64 8448317939528937026, i64 -2196574195403783752, i64 -5], [4 x i64] [i64 -4656652402251956391, i64 -4, i64 -3321512399600620003, i64 -4374721770212519794], [4 x i64] [i64 0, i64 -2111881892848343160, i64 -3236928967074974831, i64 -3031303432174398431], [4 x i64] [i64 -433298101520839494, i64 4958879148949019750, i64 -738314512967795799, i64 -7357608938953647932]], [7 x [4 x i64]] [[4 x i64] [i64 666511840127140412, i64 7291040476693967226, i64 7291040476693967226, i64 666511840127140412], [4 x i64] [i64 -738314512967795799, i64 2041247026381165329, i64 2973570171351273670, i64 2], [4 x i64] [i64 6, i64 -1, i64 8448317939528937026, i64 5656888747196979790], [4 x i64] [i64 666807760132757818, i64 -2196574195403783752, i64 -2111881892848343160, i64 5656888747196979790], [4 x i64] [i64 -3321512399600620003, i64 -1, i64 9, i64 2], [4 x i64] [i64 339574256895771866, i64 2041247026381165329, i64 1659980762020898793, i64 666511840127140412], [4 x i64] [i64 1, i64 7291040476693967226, i64 6, i64 -7357608938953647932]], [7 x [4 x i64]] [[4 x i64] [i64 -1, i64 4958879148949019750, i64 1, i64 -3031303432174398431], [4 x i64] [i64 -7287647533558771356, i64 -2111881892848343160, i64 -6959327055663221715, i64 -4374721770212519794], [4 x i64] [i64 -3, i64 -4, i64 2, i64 -5], [4 x i64] [i64 7291040476693967226, i64 8448317939528937026, i64 0, i64 -3236928967074974831], [4 x i64] [i64 -2196574195403783752, i64 2, i64 0, i64 -9], [4 x i64] [i64 -9, i64 666807760132757818, i64 -9, i64 -3321512399600620003], [4 x i64] [i64 -3031303432174398431, i64 -7349893763806511026, i64 -4, i64 1]], [7 x [4 x i64]] [[4 x i64] [i64 -1615036216549951375, i64 -7357608938953647932, i64 666807760132757818, i64 -7349893763806511026], [4 x i64] [i64 1, i64 9, i64 666807760132757818, i64 1659980762020898793], [4 x i64] [i64 -1615036216549951375, i64 2973570171351273670, i64 -4, i64 7291040476693967226], [4 x i64] [i64 -3031303432174398431, i64 1, i64 -9, i64 339574256895771866], [4 x i64] [i64 -9, i64 339574256895771866, i64 0, i64 -3], [4 x i64] [i64 -2196574195403783752, i64 666511840127140412, i64 0, i64 -433298101520839494], [4 x i64] [i64 7291040476693967226, i64 0, i64 2, i64 -738314512967795799]]], align 16
@__const.func_22.l_1938 = private unnamed_addr constant [8 x [3 x [6 x i8]]] [[3 x [6 x i8]] [[6 x i8] c"\01\F8\F8\01\FE\D5", [6 x i8] c"\07\92\D6\01\D5\AE", [6 x i8] c"\D6C\D4N\D5N"], [3 x [6 x i8]] [[6 x i8] c"\FE\1A\FE\07\92C", [6 x i8] c"\F7\1E\FF\AE\08\92", [6 x i8] c"\01N\07\AE\AE\07"], [3 x [6 x i8]] [[6 x i8] c"\F7\F7\1A\07\FF\FE", [6 x i8] c"\FE\D5\F7N\1E\1A", [6 x i8] c"\D6\FE\F7\01\F7\FE"], [3 x [6 x i8]] [[6 x i8] c"\08\01\1A\07\F8\07", [6 x i8] c"\07\F8\07\F7\D4\92", [6 x i8] c"C\F8\FF\FF\F8C"], [3 x [6 x i8]] [[6 x i8] c"\F8\01\FE\D5\F7N", [6 x i8] c"\FF\FE\D4\D6\1E\AE", [6 x i8] c"\FF\D5\D6\D5\FF\F7"], [3 x [6 x i8]] [[6 x i8] c"\F8\F7\1E\FF\AE\08", [6 x i8] c"CN\AE\F7\08\08", [6 x i8] c"\07\1E\1E\07\92\F7"], [3 x [6 x i8]] [[6 x i8] c"\08\1A\D6\01\D5\AE", [6 x i8] c"\D6C\D4N\D5N", [6 x i8] c"\FE\1A\FE\07\92C"], [3 x [6 x i8]] [[6 x i8] c"\F7\1E\FF\AE\08\92", [6 x i8] c"\01N\07\AE\AE\07", [6 x i8] c"\F7\F7\1A\07\FF\FE"]], align 16
@__const.func_22.l_1964 = private unnamed_addr constant [10 x i32] [i32 449113930, i32 -7, i32 -7, i32 449113930, i32 -7, i32 -7, i32 449113930, i32 -7, i32 -7, i32 449113930], align 16
@__const.func_56.l_1092 = private unnamed_addr constant [8 x [8 x ptr]] [[8 x ptr] [ptr null, ptr @g_306, ptr @g_520, ptr @g_306, ptr @g_306, ptr @g_306, ptr @g_520, ptr @g_306], [8 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 202), ptr @g_520, ptr null, ptr getelementptr (i8, ptr @g_164, i64 202), ptr @g_306, ptr @g_306, ptr getelementptr (i8, ptr @g_164, i64 202), ptr null], [8 x ptr] [ptr @g_306, ptr @g_306, ptr getelementptr (i8, ptr @g_164, i64 40), ptr @g_306, ptr getelementptr (i8, ptr @g_164, i64 202), ptr getelementptr (i8, ptr @g_164, i64 40), ptr getelementptr (i8, ptr @g_164, i64 202), ptr @g_306], [8 x ptr] [ptr null, ptr @g_306, ptr null, ptr @g_306, ptr @g_306, ptr @g_520, ptr @g_520, ptr @g_306], [8 x ptr] [ptr @g_306, ptr @g_520, ptr @g_520, ptr @g_306, ptr @g_306, ptr null, ptr @g_306, ptr null], [8 x ptr] [ptr @g_306, ptr getelementptr (i8, ptr @g_164, i64 202), ptr getelementptr (i8, ptr @g_164, i64 40), ptr getelementptr (i8, ptr @g_164, i64 202), ptr @g_306, ptr getelementptr (i8, ptr @g_164, i64 40), ptr @g_306, ptr @g_306], [8 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 202), ptr @g_306, ptr @g_306, ptr getelementptr (i8, ptr @g_164, i64 202), ptr null, ptr @g_520, ptr getelementptr (i8, ptr @g_164, i64 202)], [8 x ptr] [ptr @g_306, ptr @g_520, ptr @g_306, ptr @g_306, ptr @g_306, ptr @g_520, ptr @g_306, ptr null]], align 16
@__const.func_56.l_1168 = private unnamed_addr constant [4 x [1 x i32]] [[1 x i32] [i32 818478895], [1 x i32] [i32 7], [1 x i32] [i32 818478895], [1 x i32] [i32 7]], align 16
@__const.func_56.l_1049 = private unnamed_addr constant [4 x [5 x i64]] [[5 x i64] [i64 9096961715712484152, i64 -1, i64 9096961715712484152, i64 -1, i64 9096961715712484152], [5 x i64] [i64 8, i64 8, i64 8, i64 8, i64 8], [5 x i64] [i64 9096961715712484152, i64 -1, i64 9096961715712484152, i64 -1, i64 9096961715712484152], [5 x i64] [i64 8, i64 8, i64 8, i64 8, i64 8]], align 16
@__const.func_56.l_1056 = private unnamed_addr constant [8 x [10 x [2 x i32]]] [[10 x [2 x i32]] [[2 x i32] [i32 1237789994, i32 3], [2 x i32] [i32 979608518, i32 -1], [2 x i32] [i32 -6, i32 -1], [2 x i32] [i32 9, i32 -1], [2 x i32] [i32 159265659, i32 3], [2 x i32] [i32 -1108601536, i32 3], [2 x i32] [i32 159265659, i32 -1], [2 x i32] [i32 9, i32 -1], [2 x i32] [i32 -6, i32 -1], [2 x i32] [i32 979608518, i32 3]], [10 x [2 x i32]] [[2 x i32] [i32 1237789994, i32 3], [2 x i32] [i32 979608518, i32 -1], [2 x i32] [i32 -6, i32 -1], [2 x i32] [i32 9, i32 -1], [2 x i32] [i32 159265659, i32 3], [2 x i32] [i32 -1108601536, i32 3], [2 x i32] [i32 159265659, i32 -1], [2 x i32] [i32 9, i32 -1], [2 x i32] [i32 -6, i32 -1], [2 x i32] [i32 979608518, i32 3]], [10 x [2 x i32]] [[2 x i32] [i32 1237789994, i32 3], [2 x i32] [i32 979608518, i32 -1], [2 x i32] [i32 -6, i32 -1], [2 x i32] [i32 9, i32 -1], [2 x i32] [i32 159265659, i32 3], [2 x i32] [i32 -1108601536, i32 3], [2 x i32] [i32 159265659, i32 -1], [2 x i32] [i32 9, i32 -1], [2 x i32] [i32 -6, i32 -1], [2 x i32] [i32 979608518, i32 3]], [10 x [2 x i32]] [[2 x i32] [i32 1237789994, i32 3], [2 x i32] [i32 979608518, i32 -1], [2 x i32] [i32 -6, i32 -1], [2 x i32] [i32 9, i32 -1], [2 x i32] [i32 159265659, i32 3], [2 x i32] [i32 -1108601536, i32 3], [2 x i32] [i32 159265659, i32 -1], [2 x i32] [i32 9, i32 -1], [2 x i32] [i32 -6, i32 -1], [2 x i32] [i32 979608518, i32 3]], [10 x [2 x i32]] [[2 x i32] [i32 1237789994, i32 3], [2 x i32] [i32 979608518, i32 -1], [2 x i32] [i32 -6, i32 -1], [2 x i32] [i32 9, i32 -1], [2 x i32] [i32 159265659, i32 3], [2 x i32] [i32 -1108601536, i32 -1], [2 x i32] [i32 -1737358300, i32 999717476], [2 x i32] [i32 -1108601536, i32 -1], [2 x i32] [i32 1237789994, i32 999717476], [2 x i32] [i32 1, i32 -1]], [10 x [2 x i32]] [[2 x i32] [i32 159265659, i32 -1], [2 x i32] [i32 1, i32 999717476], [2 x i32] [i32 1237789994, i32 -1], [2 x i32] [i32 -1108601536, i32 999717476], [2 x i32] [i32 -1737358300, i32 -1], [2 x i32] [i32 979608518, i32 -1], [2 x i32] [i32 -1737358300, i32 999717476], [2 x i32] [i32 -1108601536, i32 -1], [2 x i32] [i32 1237789994, i32 999717476], [2 x i32] [i32 1, i32 -1]], [10 x [2 x i32]] [[2 x i32] [i32 159265659, i32 -1], [2 x i32] [i32 1, i32 999717476], [2 x i32] [i32 1237789994, i32 -1], [2 x i32] [i32 -1108601536, i32 999717476], [2 x i32] [i32 -1737358300, i32 -1], [2 x i32] [i32 979608518, i32 -1], [2 x i32] [i32 -1737358300, i32 999717476], [2 x i32] [i32 -1108601536, i32 -1], [2 x i32] [i32 1237789994, i32 999717476], [2 x i32] [i32 1, i32 -1]], [10 x [2 x i32]] [[2 x i32] [i32 159265659, i32 -1], [2 x i32] [i32 1, i32 999717476], [2 x i32] [i32 1237789994, i32 -1], [2 x i32] [i32 -1108601536, i32 999717476], [2 x i32] [i32 -1737358300, i32 -1], [2 x i32] [i32 979608518, i32 -1], [2 x i32] [i32 -1737358300, i32 999717476], [2 x i32] [i32 -1108601536, i32 -1], [2 x i32] [i32 1237789994, i32 999717476], [2 x i32] [i32 1, i32 -1]]], align 16
@__const.func_56.l_1076 = private unnamed_addr constant [4 x [7 x [7 x i64]]] [[7 x [7 x i64]] [[7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148]], [7 x [7 x i64]] [[7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1]], [7 x [7 x i64]] [[7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148]], [7 x [7 x i64]] [[7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1], [7 x i64] [i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148, i64 -4915211135259898148], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1, i64 -1]]], align 16
@__const.func_56.l_1101 = private unnamed_addr constant { i8, [3 x i8] } { i8 9, [3 x i8] zeroinitializer }, align 4
@__const.func_56.l_1132 = private unnamed_addr constant [3 x [4 x i32]] [[4 x i32] [i32 1, i32 1, i32 2063065003, i32 1], [4 x i32] [i32 1, i32 -12274795, i32 -12274795, i32 1], [4 x i32] [i32 -12274795, i32 1, i32 -12274795, i32 -12274795]], align 16
@__const.func_56.l_1382 = private unnamed_addr constant [6 x i8] c"\FF\FF2\FF\FF2", align 1
@__const.func_110.l_887 = private unnamed_addr constant [10 x [8 x i32]] [[8 x i32] [i32 606722387, i32 606722387, i32 -443214806, i32 -1393179035, i32 -443214806, i32 606722387, i32 606722387, i32 -443214806], [8 x i32] [i32 -10, i32 -443214806, i32 -443214806, i32 -10, i32 5, i32 -10, i32 -443214806, i32 -443214806], [8 x i32] [i32 -443214806, i32 5, i32 -1393179035, i32 -1393179035, i32 5, i32 -443214806, i32 5, i32 -1393179035], [8 x i32] [i32 -10, i32 5, i32 -10, i32 -443214806, i32 -443214806, i32 -10, i32 5, i32 -10], [8 x i32] [i32 606722387, i32 -443214806, i32 -1393179035, i32 -443214806, i32 606722387, i32 606722387, i32 -443214806, i32 -1393179035], [8 x i32] [i32 606722387, i32 606722387, i32 -443214806, i32 -1393179035, i32 -443214806, i32 606722387, i32 606722387, i32 -443214806], [8 x i32] [i32 -10, i32 -443214806, i32 -443214806, i32 -10, i32 5, i32 -10, i32 -443214806, i32 -443214806], [8 x i32] [i32 -443214806, i32 5, i32 -1393179035, i32 -1393179035, i32 5, i32 -443214806, i32 5, i32 -1393179035], [8 x i32] [i32 -10, i32 5, i32 -10, i32 -443214806, i32 -443214806, i32 -10, i32 5, i32 -10], [8 x i32] [i32 606722387, i32 -443214806, i32 -1393179035, i32 -443214806, i32 606722387, i32 606722387, i32 -443214806, i32 -1393179035]], align 16
@__const.func_110.l_901 = private unnamed_addr constant [5 x i32] [i32 -1933036816, i32 -1933036816, i32 -1933036816, i32 -1933036816, i32 -1933036816], align 16
@__const.func_110.l_902 = private unnamed_addr constant [9 x [7 x [1 x i8]]] [[7 x [1 x i8]] [[1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC"], [7 x [1 x i8]] [[1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF"], [7 x [1 x i8]] [[1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC"], [7 x [1 x i8]] [[1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF"], [7 x [1 x i8]] [[1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC"], [7 x [1 x i8]] [[1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF"], [7 x [1 x i8]] [[1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC"], [7 x [1 x i8]] [[1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF"], [7 x [1 x i8]] [[1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC", [1 x i8] c"\FF", [1 x i8] c"\FC"]], align 16
@__const.func_110.l_923 = private unnamed_addr constant { i8, [3 x i8] } { i8 -92, [3 x i8] zeroinitializer }, align 4
@__const.func_110.l_918 = private unnamed_addr constant [8 x [2 x [7 x ptr]]] [[2 x [7 x ptr]] [[7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16)], [7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16)]], [2 x [7 x ptr]] [[7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16)], [7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 8)]], [2 x [7 x ptr]] [[7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 144)], [7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16)]], [2 x [7 x ptr]] [[7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 8), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null], [7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 112), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 112)]], [2 x [7 x ptr]] [[7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 8), ptr getelementptr (i8, ptr @g_867, i64 80), ptr getelementptr (i8, ptr @g_867, i64 16)], [7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 64)]], [2 x [7 x ptr]] [[7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 72), ptr getelementptr (i8, ptr @g_867, i64 80), ptr null], [7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 48), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null]], [2 x [7 x ptr]] [[7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 112), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 48)], [7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_867, i64 48), ptr getelementptr (i8, ptr @g_867, i64 112), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16)]], [2 x [7 x ptr]] [[7 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr null, ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16)], [7 x ptr] [ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 72), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr getelementptr (i8, ptr @g_867, i64 16), ptr null, ptr null]]], align 16
@__const.func_110.l_946 = private unnamed_addr constant { i8, [3 x i8] } { i8 106, [3 x i8] zeroinitializer }, align 4
@__const.func_110.l_954 = private unnamed_addr constant [6 x ptr] [ptr @g_955, ptr @g_955, ptr @g_955, ptr @g_955, ptr @g_955, ptr @g_955], align 16
@__const.func_110.l_1009 = private unnamed_addr constant [8 x i64] [i64 -4146963350351236910, i64 -8, i64 -4146963350351236910, i64 -4146963350351236910, i64 -8, i64 -4146963350351236910, i64 -4146963350351236910, i64 -8], align 16
@__const.func_110.l_1010 = private unnamed_addr constant [3 x [1 x [7 x i8]]] [[1 x [7 x i8]] [[7 x i8] c"\83\FF\FF\83\FF\FF\83"], [1 x [7 x i8]] [[7 x i8] c"\FF\83\FF\FF\83\FF\FF"], [1 x [7 x i8]] [[7 x i8] c"\83\83\09\83\83\09\83"]], align 16
@__const.func_112.l_127 = private unnamed_addr constant [3 x [1 x [4 x i32]]] [[1 x [4 x i32]] [[4 x i32] [i32 -169812985, i32 0, i32 0, i32 -169812985]], [1 x [4 x i32]] [[4 x i32] [i32 0, i32 -169812985, i32 0, i32 0]], [1 x [4 x i32]] [[4 x i32] [i32 -169812985, i32 -169812985, i32 -380657544, i32 -169812985]]], align 16
@__const.func_112.l_209 = private unnamed_addr constant [8 x [10 x [2 x ptr]]] [[10 x [2 x ptr]] [[2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 76), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 198), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 18), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 66)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 66), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 58), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr null], [2 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 128)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 118), ptr null]], [10 x [2 x ptr]] [[2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 96)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 174), ptr getelementptr (i8, ptr @g_164, i64 96)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 22), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 76)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 118)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 158), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 156)]], [10 x [2 x ptr]] [[2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 62)], [2 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 100), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 20)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 20), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr null]], [10 x [2 x ptr]] [[2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 20), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 6), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 58), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 2), ptr null], [2 x ptr] zeroinitializer, [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 2), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 58), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 6), ptr null]], [10 x [2 x ptr]] [[2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 20), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 20), ptr getelementptr (i8, ptr @g_164, i64 20)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 100), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 62)]], [10 x [2 x ptr]] [[2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 156)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 158), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 118)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 76)], [2 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 22), ptr getelementptr (i8, ptr @g_164, i64 96)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 174), ptr null]], [10 x [2 x ptr]] [[2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 62), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 56)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 26), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 6), ptr getelementptr (i8, ptr @g_164, i64 32)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 58), ptr getelementptr (i8, ptr @g_164, i64 58)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 18), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 198)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr null]], [10 x [2 x ptr]] [[2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 20), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 68), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 68), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 20), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr getelementptr (i8, ptr @g_164, i64 198)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 42), ptr null], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 18), ptr getelementptr (i8, ptr @g_164, i64 58)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 58), ptr getelementptr (i8, ptr @g_164, i64 32)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 6), ptr getelementptr (i8, ptr @g_164, i64 42)], [2 x ptr] [ptr getelementptr (i8, ptr @g_164, i64 26), ptr null]]], align 16
@__const.func_112.l_255 = private unnamed_addr constant [9 x i32] [i32 -8, i32 -8, i32 -8, i32 -8, i32 -8, i32 -8, i32 -8, i32 -8, i32 -8], align 16
@__const.func_112.l_316 = private unnamed_addr constant [3 x [1 x [10 x i32]]] [[1 x [10 x i32]] [[10 x i32] [i32 1101283240, i32 1, i32 -780793875, i32 -780793875, i32 1, i32 1101283240, i32 -1, i32 1101283240, i32 1, i32 -780793875]], [1 x [10 x i32]] [[10 x i32] [i32 -1, i32 7, i32 -1, i32 -780793875, i32 -1, i32 -1, i32 -780793875, i32 -1, i32 7, i32 -1]], [1 x [10 x i32]] [[10 x i32] [i32 -1, i32 1101283240, i32 7, i32 1, i32 7, i32 1101283240, i32 -1, i32 -1, i32 1101283240, i32 7]]], align 16
@.str.60 = private unnamed_addr constant [36 x i8] c"...checksum after hashing %s : %lX\0A\00", align 1
@g_51 = internal global { i8, [3 x i8] } zeroinitializer, align 4
@.str.62 = private unnamed_addr constant [15 x i8] c"checksum = %X\0A\00", align 1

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
  call void @llvm.lifetime.start.p0(ptr %6) #6
  call void @llvm.lifetime.start.p0(ptr %7) #6
  call void @llvm.lifetime.start.p0(ptr %8) #6
  call void @llvm.lifetime.start.p0(ptr %9) #6
  store i32 0, ptr %9, align 4, !tbaa !9
  %10 = load i32, ptr %4, align 4, !tbaa !9
  %11 = icmp eq i32 %10, 2
  br i1 %11, label %12, label %19

12:                                               ; preds = %2
  %13 = load ptr, ptr %5, align 8, !tbaa !10
  %14 = getelementptr inbounds ptr, ptr %13, i64 1
  %15 = load ptr, ptr %14, align 8, !tbaa !14
  %16 = call i32 @strcmp(ptr noundef %15, ptr noundef @.str) #7
  %17 = icmp eq i32 %16, 0
  br i1 %17, label %18, label %19

18:                                               ; preds = %12
  store i32 1, ptr %9, align 4, !tbaa !9
  br label %19

19:                                               ; preds = %18, %12, %2
  call void @platform_main_begin()
  call void @crc32_gentab()
  %20 = call i32 @func_1()
  %21 = load i8, ptr @g_28, align 1, !tbaa !16
  %22 = zext i8 %21 to i64
  %23 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %22, ptr noundef @.str.1, i32 noundef %23)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %24

24:                                               ; preds = %39, %19
  %25 = load i32, ptr %6, align 4, !tbaa !9
  %26 = icmp slt i32 %25, 5
  br i1 %26, label %27, label %42

27:                                               ; preds = %24
  %28 = load i32, ptr %6, align 4, !tbaa !9
  %29 = sext i32 %28 to i64
  %30 = getelementptr inbounds [5 x i64], ptr @g_30, i64 0, i64 %29
  %31 = load i64, ptr %30, align 8, !tbaa !17
  %32 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %31, ptr noundef @.str.2, i32 noundef %32)
  %33 = load i32, ptr %9, align 4, !tbaa !9
  %34 = icmp ne i32 %33, 0
  br i1 %34, label %35, label %38

35:                                               ; preds = %27
  %36 = load i32, ptr %6, align 4, !tbaa !9
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %36)
  br label %38

38:                                               ; preds = %35, %27
  br label %39

39:                                               ; preds = %38
  %40 = load i32, ptr %6, align 4, !tbaa !9
  %41 = add nsw i32 %40, 1
  store i32 %41, ptr %6, align 4, !tbaa !9
  br label %24, !llvm.loop !19

42:                                               ; preds = %24
  %43 = load i32, ptr @g_38, align 4, !tbaa !9
  %44 = sext i32 %43 to i64
  %45 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %44, ptr noundef @.str.4, i32 noundef %45)
  %46 = load i64, ptr @g_46, align 8, !tbaa !17
  %47 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %46, ptr noundef @.str.5, i32 noundef %47)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %48

48:                                               ; preds = %63, %42
  %49 = load i32, ptr %6, align 4, !tbaa !9
  %50 = icmp slt i32 %49, 4
  br i1 %50, label %51, label %66

51:                                               ; preds = %48
  %52 = load i32, ptr %6, align 4, !tbaa !9
  %53 = sext i32 %52 to i64
  %54 = getelementptr inbounds [4 x i64], ptr @g_47, i64 0, i64 %53
  %55 = load i64, ptr %54, align 8, !tbaa !17
  %56 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %55, ptr noundef @.str.6, i32 noundef %56)
  %57 = load i32, ptr %9, align 4, !tbaa !9
  %58 = icmp ne i32 %57, 0
  br i1 %58, label %59, label %62

59:                                               ; preds = %51
  %60 = load i32, ptr %6, align 4, !tbaa !9
  %61 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %60)
  br label %62

62:                                               ; preds = %59, %51
  br label %63

63:                                               ; preds = %62
  %64 = load i32, ptr %6, align 4, !tbaa !9
  %65 = add nsw i32 %64, 1
  store i32 %65, ptr %6, align 4, !tbaa !9
  br label %48, !llvm.loop !21

66:                                               ; preds = %48
  %67 = load volatile i32, ptr @g_48, align 4, !tbaa !9
  %68 = zext i32 %67 to i64
  %69 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %68, ptr noundef @.str.7, i32 noundef %69)
  %70 = load i8, ptr @g_51, align 4, !tbaa !16
  %71 = sext i8 %70 to i64
  %72 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %71, ptr noundef @.str.8, i32 noundef %72)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %73

73:                                               ; preds = %100, %66
  %74 = load i32, ptr %6, align 4, !tbaa !9
  %75 = icmp slt i32 %74, 9
  br i1 %75, label %76, label %103

76:                                               ; preds = %73
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %77

77:                                               ; preds = %96, %76
  %78 = load i32, ptr %7, align 4, !tbaa !9
  %79 = icmp slt i32 %78, 5
  br i1 %79, label %80, label %99

80:                                               ; preds = %77
  %81 = load i32, ptr %6, align 4, !tbaa !9
  %82 = sext i32 %81 to i64
  %83 = getelementptr inbounds [9 x [5 x i64]], ptr @g_79, i64 0, i64 %82
  %84 = load i32, ptr %7, align 4, !tbaa !9
  %85 = sext i32 %84 to i64
  %86 = getelementptr inbounds [5 x i64], ptr %83, i64 0, i64 %85
  %87 = load i64, ptr %86, align 8, !tbaa !17
  %88 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %87, ptr noundef @.str.9, i32 noundef %88)
  %89 = load i32, ptr %9, align 4, !tbaa !9
  %90 = icmp ne i32 %89, 0
  br i1 %90, label %91, label %95

91:                                               ; preds = %80
  %92 = load i32, ptr %6, align 4, !tbaa !9
  %93 = load i32, ptr %7, align 4, !tbaa !9
  %94 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef %92, i32 noundef %93)
  br label %95

95:                                               ; preds = %91, %80
  br label %96

96:                                               ; preds = %95
  %97 = load i32, ptr %7, align 4, !tbaa !9
  %98 = add nsw i32 %97, 1
  store i32 %98, ptr %7, align 4, !tbaa !9
  br label %77, !llvm.loop !22

99:                                               ; preds = %77
  br label %100

100:                                              ; preds = %99
  %101 = load i32, ptr %6, align 4, !tbaa !9
  %102 = add nsw i32 %101, 1
  store i32 %102, ptr %6, align 4, !tbaa !9
  br label %73, !llvm.loop !23

103:                                              ; preds = %73
  %104 = load i32, ptr @g_80, align 4, !tbaa !9
  %105 = zext i32 %104 to i64
  %106 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %105, ptr noundef @.str.11, i32 noundef %106)
  %107 = load i32, ptr @g_97, align 4, !tbaa !9
  %108 = zext i32 %107 to i64
  %109 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %108, ptr noundef @.str.12, i32 noundef %109)
  %110 = load volatile i32, ptr @g_100, align 4, !tbaa !9
  %111 = sext i32 %110 to i64
  %112 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %111, ptr noundef @.str.13, i32 noundef %112)
  %113 = load volatile i16, ptr @g_105, align 2, !tbaa !24
  %114 = sext i16 %113 to i64
  %115 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %114, ptr noundef @.str.14, i32 noundef %115)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %116

116:                                              ; preds = %143, %103
  %117 = load i32, ptr %6, align 4, !tbaa !9
  %118 = icmp slt i32 %117, 4
  br i1 %118, label %119, label %146

119:                                              ; preds = %116
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %120

120:                                              ; preds = %139, %119
  %121 = load i32, ptr %7, align 4, !tbaa !9
  %122 = icmp slt i32 %121, 2
  br i1 %122, label %123, label %142

123:                                              ; preds = %120
  %124 = load i32, ptr %6, align 4, !tbaa !9
  %125 = sext i32 %124 to i64
  %126 = getelementptr inbounds [4 x [2 x i64]], ptr @g_106, i64 0, i64 %125
  %127 = load i32, ptr %7, align 4, !tbaa !9
  %128 = sext i32 %127 to i64
  %129 = getelementptr inbounds [2 x i64], ptr %126, i64 0, i64 %128
  %130 = load i64, ptr %129, align 8, !tbaa !17
  %131 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %130, ptr noundef @.str.15, i32 noundef %131)
  %132 = load i32, ptr %9, align 4, !tbaa !9
  %133 = icmp ne i32 %132, 0
  br i1 %133, label %134, label %138

134:                                              ; preds = %123
  %135 = load i32, ptr %6, align 4, !tbaa !9
  %136 = load i32, ptr %7, align 4, !tbaa !9
  %137 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef %135, i32 noundef %136)
  br label %138

138:                                              ; preds = %134, %123
  br label %139

139:                                              ; preds = %138
  %140 = load i32, ptr %7, align 4, !tbaa !9
  %141 = add nsw i32 %140, 1
  store i32 %141, ptr %7, align 4, !tbaa !9
  br label %120, !llvm.loop !26

142:                                              ; preds = %120
  br label %143

143:                                              ; preds = %142
  %144 = load i32, ptr %6, align 4, !tbaa !9
  %145 = add nsw i32 %144, 1
  store i32 %145, ptr %6, align 4, !tbaa !9
  br label %116, !llvm.loop !27

146:                                              ; preds = %116
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %147

147:                                              ; preds = %163, %146
  %148 = load i32, ptr %6, align 4, !tbaa !9
  %149 = icmp slt i32 %148, 3
  br i1 %149, label %150, label %166

150:                                              ; preds = %147
  %151 = load i32, ptr %6, align 4, !tbaa !9
  %152 = sext i32 %151 to i64
  %153 = getelementptr inbounds [3 x i32], ptr @g_107, i64 0, i64 %152
  %154 = load i32, ptr %153, align 4, !tbaa !9
  %155 = zext i32 %154 to i64
  %156 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %155, ptr noundef @.str.16, i32 noundef %156)
  %157 = load i32, ptr %9, align 4, !tbaa !9
  %158 = icmp ne i32 %157, 0
  br i1 %158, label %159, label %162

159:                                              ; preds = %150
  %160 = load i32, ptr %6, align 4, !tbaa !9
  %161 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %160)
  br label %162

162:                                              ; preds = %159, %150
  br label %163

163:                                              ; preds = %162
  %164 = load i32, ptr %6, align 4, !tbaa !9
  %165 = add nsw i32 %164, 1
  store i32 %165, ptr %6, align 4, !tbaa !9
  br label %147, !llvm.loop !28

166:                                              ; preds = %147
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %167

167:                                              ; preds = %195, %166
  %168 = load i32, ptr %6, align 4, !tbaa !9
  %169 = icmp slt i32 %168, 9
  br i1 %169, label %170, label %198

170:                                              ; preds = %167
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %171

171:                                              ; preds = %191, %170
  %172 = load i32, ptr %7, align 4, !tbaa !9
  %173 = icmp slt i32 %172, 6
  br i1 %173, label %174, label %194

174:                                              ; preds = %171
  %175 = load i32, ptr %6, align 4, !tbaa !9
  %176 = sext i32 %175 to i64
  %177 = getelementptr inbounds [9 x [6 x i8]], ptr @g_129, i64 0, i64 %176
  %178 = load i32, ptr %7, align 4, !tbaa !9
  %179 = sext i32 %178 to i64
  %180 = getelementptr inbounds [6 x i8], ptr %177, i64 0, i64 %179
  %181 = load i8, ptr %180, align 1, !tbaa !16
  %182 = zext i8 %181 to i64
  %183 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %182, ptr noundef @.str.17, i32 noundef %183)
  %184 = load i32, ptr %9, align 4, !tbaa !9
  %185 = icmp ne i32 %184, 0
  br i1 %185, label %186, label %190

186:                                              ; preds = %174
  %187 = load i32, ptr %6, align 4, !tbaa !9
  %188 = load i32, ptr %7, align 4, !tbaa !9
  %189 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef %187, i32 noundef %188)
  br label %190

190:                                              ; preds = %186, %174
  br label %191

191:                                              ; preds = %190
  %192 = load i32, ptr %7, align 4, !tbaa !9
  %193 = add nsw i32 %192, 1
  store i32 %193, ptr %7, align 4, !tbaa !9
  br label %171, !llvm.loop !29

194:                                              ; preds = %171
  br label %195

195:                                              ; preds = %194
  %196 = load i32, ptr %6, align 4, !tbaa !9
  %197 = add nsw i32 %196, 1
  store i32 %197, ptr %6, align 4, !tbaa !9
  br label %167, !llvm.loop !30

198:                                              ; preds = %167
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %199

199:                                              ; preds = %239, %198
  %200 = load i32, ptr %6, align 4, !tbaa !9
  %201 = icmp slt i32 %200, 6
  br i1 %201, label %202, label %242

202:                                              ; preds = %199
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %203

203:                                              ; preds = %235, %202
  %204 = load i32, ptr %7, align 4, !tbaa !9
  %205 = icmp slt i32 %204, 6
  br i1 %205, label %206, label %238

206:                                              ; preds = %203
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %207

207:                                              ; preds = %231, %206
  %208 = load i32, ptr %8, align 4, !tbaa !9
  %209 = icmp slt i32 %208, 3
  br i1 %209, label %210, label %234

210:                                              ; preds = %207
  %211 = load i32, ptr %6, align 4, !tbaa !9
  %212 = sext i32 %211 to i64
  %213 = getelementptr inbounds [6 x [6 x [3 x i16]]], ptr @g_164, i64 0, i64 %212
  %214 = load i32, ptr %7, align 4, !tbaa !9
  %215 = sext i32 %214 to i64
  %216 = getelementptr inbounds [6 x [3 x i16]], ptr %213, i64 0, i64 %215
  %217 = load i32, ptr %8, align 4, !tbaa !9
  %218 = sext i32 %217 to i64
  %219 = getelementptr inbounds [3 x i16], ptr %216, i64 0, i64 %218
  %220 = load i16, ptr %219, align 2, !tbaa !24
  %221 = sext i16 %220 to i64
  %222 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %221, ptr noundef @.str.18, i32 noundef %222)
  %223 = load i32, ptr %9, align 4, !tbaa !9
  %224 = icmp ne i32 %223, 0
  br i1 %224, label %225, label %230

225:                                              ; preds = %210
  %226 = load i32, ptr %6, align 4, !tbaa !9
  %227 = load i32, ptr %7, align 4, !tbaa !9
  %228 = load i32, ptr %8, align 4, !tbaa !9
  %229 = call i32 (ptr, ...) @printf(ptr noundef @.str.19, i32 noundef %226, i32 noundef %227, i32 noundef %228)
  br label %230

230:                                              ; preds = %225, %210
  br label %231

231:                                              ; preds = %230
  %232 = load i32, ptr %8, align 4, !tbaa !9
  %233 = add nsw i32 %232, 1
  store i32 %233, ptr %8, align 4, !tbaa !9
  br label %207, !llvm.loop !31

234:                                              ; preds = %207
  br label %235

235:                                              ; preds = %234
  %236 = load i32, ptr %7, align 4, !tbaa !9
  %237 = add nsw i32 %236, 1
  store i32 %237, ptr %7, align 4, !tbaa !9
  br label %203, !llvm.loop !32

238:                                              ; preds = %203
  br label %239

239:                                              ; preds = %238
  %240 = load i32, ptr %6, align 4, !tbaa !9
  %241 = add nsw i32 %240, 1
  store i32 %241, ptr %6, align 4, !tbaa !9
  br label %199, !llvm.loop !33

242:                                              ; preds = %199
  %243 = load i16, ptr @g_306, align 2, !tbaa !24
  %244 = sext i16 %243 to i64
  %245 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %244, ptr noundef @.str.20, i32 noundef %245)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %246

246:                                              ; preds = %262, %242
  %247 = load i32, ptr %6, align 4, !tbaa !9
  %248 = icmp slt i32 %247, 4
  br i1 %248, label %249, label %265

249:                                              ; preds = %246
  %250 = load i32, ptr %6, align 4, !tbaa !9
  %251 = sext i32 %250 to i64
  %252 = getelementptr inbounds [4 x i16], ptr @g_369, i64 0, i64 %251
  %253 = load volatile i16, ptr %252, align 2, !tbaa !24
  %254 = sext i16 %253 to i64
  %255 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %254, ptr noundef @.str.21, i32 noundef %255)
  %256 = load i32, ptr %9, align 4, !tbaa !9
  %257 = icmp ne i32 %256, 0
  br i1 %257, label %258, label %261

258:                                              ; preds = %249
  %259 = load i32, ptr %6, align 4, !tbaa !9
  %260 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %259)
  br label %261

261:                                              ; preds = %258, %249
  br label %262

262:                                              ; preds = %261
  %263 = load i32, ptr %6, align 4, !tbaa !9
  %264 = add nsw i32 %263, 1
  store i32 %264, ptr %6, align 4, !tbaa !9
  br label %246, !llvm.loop !34

265:                                              ; preds = %246
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %266

266:                                              ; preds = %282, %265
  %267 = load i32, ptr %6, align 4, !tbaa !9
  %268 = icmp slt i32 %267, 5
  br i1 %268, label %269, label %285

269:                                              ; preds = %266
  %270 = load i32, ptr %6, align 4, !tbaa !9
  %271 = sext i32 %270 to i64
  %272 = getelementptr inbounds [5 x i32], ptr @g_379, i64 0, i64 %271
  %273 = load i32, ptr %272, align 4, !tbaa !9
  %274 = sext i32 %273 to i64
  %275 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %274, ptr noundef @.str.22, i32 noundef %275)
  %276 = load i32, ptr %9, align 4, !tbaa !9
  %277 = icmp ne i32 %276, 0
  br i1 %277, label %278, label %281

278:                                              ; preds = %269
  %279 = load i32, ptr %6, align 4, !tbaa !9
  %280 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %279)
  br label %281

281:                                              ; preds = %278, %269
  br label %282

282:                                              ; preds = %281
  %283 = load i32, ptr %6, align 4, !tbaa !9
  %284 = add nsw i32 %283, 1
  store i32 %284, ptr %6, align 4, !tbaa !9
  br label %266, !llvm.loop !35

285:                                              ; preds = %266
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %286

286:                                              ; preds = %302, %285
  %287 = load i32, ptr %6, align 4, !tbaa !9
  %288 = icmp slt i32 %287, 5
  br i1 %288, label %289, label %305

289:                                              ; preds = %286
  %290 = load i32, ptr %6, align 4, !tbaa !9
  %291 = sext i32 %290 to i64
  %292 = getelementptr inbounds [5 x i16], ptr @g_419, i64 0, i64 %291
  %293 = load volatile i16, ptr %292, align 2, !tbaa !24
  %294 = sext i16 %293 to i64
  %295 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %294, ptr noundef @.str.23, i32 noundef %295)
  %296 = load i32, ptr %9, align 4, !tbaa !9
  %297 = icmp ne i32 %296, 0
  br i1 %297, label %298, label %301

298:                                              ; preds = %289
  %299 = load i32, ptr %6, align 4, !tbaa !9
  %300 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %299)
  br label %301

301:                                              ; preds = %298, %289
  br label %302

302:                                              ; preds = %301
  %303 = load i32, ptr %6, align 4, !tbaa !9
  %304 = add nsw i32 %303, 1
  store i32 %304, ptr %6, align 4, !tbaa !9
  br label %286, !llvm.loop !36

305:                                              ; preds = %286
  %306 = load i16, ptr @g_471, align 2, !tbaa !24
  %307 = zext i16 %306 to i64
  %308 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %307, ptr noundef @.str.24, i32 noundef %308)
  %309 = load volatile i64, ptr @g_487, align 8, !tbaa !17
  %310 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %309, ptr noundef @.str.25, i32 noundef %310)
  %311 = load i16, ptr @g_520, align 2, !tbaa !24
  %312 = sext i16 %311 to i64
  %313 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %312, ptr noundef @.str.26, i32 noundef %313)
  %314 = load volatile i32, ptr @g_567, align 4, !tbaa !9
  %315 = sext i32 %314 to i64
  %316 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %315, ptr noundef @.str.27, i32 noundef %316)
  %317 = load i64, ptr @g_618, align 8, !tbaa !17
  %318 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %317, ptr noundef @.str.28, i32 noundef %318)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %319

319:                                              ; preds = %334, %305
  %320 = load i32, ptr %6, align 4, !tbaa !9
  %321 = icmp slt i32 %320, 1
  br i1 %321, label %322, label %337

322:                                              ; preds = %319
  %323 = load i32, ptr %6, align 4, !tbaa !9
  %324 = sext i32 %323 to i64
  %325 = getelementptr inbounds [1 x i64], ptr @g_642, i64 0, i64 %324
  %326 = load i64, ptr %325, align 8, !tbaa !17
  %327 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %326, ptr noundef @.str.29, i32 noundef %327)
  %328 = load i32, ptr %9, align 4, !tbaa !9
  %329 = icmp ne i32 %328, 0
  br i1 %329, label %330, label %333

330:                                              ; preds = %322
  %331 = load i32, ptr %6, align 4, !tbaa !9
  %332 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %331)
  br label %333

333:                                              ; preds = %330, %322
  br label %334

334:                                              ; preds = %333
  %335 = load i32, ptr %6, align 4, !tbaa !9
  %336 = add nsw i32 %335, 1
  store i32 %336, ptr %6, align 4, !tbaa !9
  br label %319, !llvm.loop !37

337:                                              ; preds = %319
  %338 = load i32, ptr @g_955, align 4, !tbaa !9
  %339 = zext i32 %338 to i64
  %340 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %339, ptr noundef @.str.30, i32 noundef %340)
  %341 = load i32, ptr @g_992, align 4, !tbaa !9
  %342 = zext i32 %341 to i64
  %343 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %342, ptr noundef @.str.31, i32 noundef %343)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %344

344:                                              ; preds = %384, %337
  %345 = load i32, ptr %6, align 4, !tbaa !9
  %346 = icmp slt i32 %345, 3
  br i1 %346, label %347, label %387

347:                                              ; preds = %344
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %348

348:                                              ; preds = %380, %347
  %349 = load i32, ptr %7, align 4, !tbaa !9
  %350 = icmp slt i32 %349, 3
  br i1 %350, label %351, label %383

351:                                              ; preds = %348
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %352

352:                                              ; preds = %376, %351
  %353 = load i32, ptr %8, align 4, !tbaa !9
  %354 = icmp slt i32 %353, 9
  br i1 %354, label %355, label %379

355:                                              ; preds = %352
  %356 = load i32, ptr %6, align 4, !tbaa !9
  %357 = sext i32 %356 to i64
  %358 = getelementptr inbounds [3 x [3 x [9 x i32]]], ptr @g_997, i64 0, i64 %357
  %359 = load i32, ptr %7, align 4, !tbaa !9
  %360 = sext i32 %359 to i64
  %361 = getelementptr inbounds [3 x [9 x i32]], ptr %358, i64 0, i64 %360
  %362 = load i32, ptr %8, align 4, !tbaa !9
  %363 = sext i32 %362 to i64
  %364 = getelementptr inbounds [9 x i32], ptr %361, i64 0, i64 %363
  %365 = load i32, ptr %364, align 4, !tbaa !9
  %366 = zext i32 %365 to i64
  %367 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %366, ptr noundef @.str.32, i32 noundef %367)
  %368 = load i32, ptr %9, align 4, !tbaa !9
  %369 = icmp ne i32 %368, 0
  br i1 %369, label %370, label %375

370:                                              ; preds = %355
  %371 = load i32, ptr %6, align 4, !tbaa !9
  %372 = load i32, ptr %7, align 4, !tbaa !9
  %373 = load i32, ptr %8, align 4, !tbaa !9
  %374 = call i32 (ptr, ...) @printf(ptr noundef @.str.19, i32 noundef %371, i32 noundef %372, i32 noundef %373)
  br label %375

375:                                              ; preds = %370, %355
  br label %376

376:                                              ; preds = %375
  %377 = load i32, ptr %8, align 4, !tbaa !9
  %378 = add nsw i32 %377, 1
  store i32 %378, ptr %8, align 4, !tbaa !9
  br label %352, !llvm.loop !38

379:                                              ; preds = %352
  br label %380

380:                                              ; preds = %379
  %381 = load i32, ptr %7, align 4, !tbaa !9
  %382 = add nsw i32 %381, 1
  store i32 %382, ptr %7, align 4, !tbaa !9
  br label %348, !llvm.loop !39

383:                                              ; preds = %348
  br label %384

384:                                              ; preds = %383
  %385 = load i32, ptr %6, align 4, !tbaa !9
  %386 = add nsw i32 %385, 1
  store i32 %386, ptr %6, align 4, !tbaa !9
  br label %344, !llvm.loop !40

387:                                              ; preds = %344
  %388 = load i32, ptr @g_1048, align 4, !tbaa !9
  %389 = sext i32 %388 to i64
  %390 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %389, ptr noundef @.str.33, i32 noundef %390)
  %391 = load volatile i32, ptr @g_1131, align 4, !tbaa !9
  %392 = sext i32 %391 to i64
  %393 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %392, ptr noundef @.str.34, i32 noundef %393)
  %394 = load volatile i32, ptr @g_1330, align 4, !tbaa !9
  %395 = zext i32 %394 to i64
  %396 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %395, ptr noundef @.str.35, i32 noundef %396)
  %397 = load volatile i64, ptr @g_1361, align 8, !tbaa !17
  %398 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %397, ptr noundef @.str.36, i32 noundef %398)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %399

399:                                              ; preds = %415, %387
  %400 = load i32, ptr %6, align 4, !tbaa !9
  %401 = icmp slt i32 %400, 2
  br i1 %401, label %402, label %418

402:                                              ; preds = %399
  %403 = load i32, ptr %6, align 4, !tbaa !9
  %404 = sext i32 %403 to i64
  %405 = getelementptr inbounds [2 x i8], ptr @g_1459, i64 0, i64 %404
  %406 = load i8, ptr %405, align 1, !tbaa !16
  %407 = zext i8 %406 to i64
  %408 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %407, ptr noundef @.str.37, i32 noundef %408)
  %409 = load i32, ptr %9, align 4, !tbaa !9
  %410 = icmp ne i32 %409, 0
  br i1 %410, label %411, label %414

411:                                              ; preds = %402
  %412 = load i32, ptr %6, align 4, !tbaa !9
  %413 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %412)
  br label %414

414:                                              ; preds = %411, %402
  br label %415

415:                                              ; preds = %414
  %416 = load i32, ptr %6, align 4, !tbaa !9
  %417 = add nsw i32 %416, 1
  store i32 %417, ptr %6, align 4, !tbaa !9
  br label %399, !llvm.loop !41

418:                                              ; preds = %399
  %419 = load i8, ptr @g_1498, align 1, !tbaa !16
  %420 = sext i8 %419 to i64
  %421 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %420, ptr noundef @.str.38, i32 noundef %421)
  %422 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef 1, ptr noundef @.str.39, i32 noundef %422)
  %423 = load i16, ptr @g_1622, align 2, !tbaa !24
  %424 = zext i16 %423 to i64
  %425 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %424, ptr noundef @.str.40, i32 noundef %425)
  %426 = load i8, ptr @g_1686, align 1, !tbaa !16
  %427 = sext i8 %426 to i64
  %428 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %427, ptr noundef @.str.41, i32 noundef %428)
  %429 = load i8, ptr @g_1733, align 1, !tbaa !16
  %430 = zext i8 %429 to i64
  %431 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %430, ptr noundef @.str.42, i32 noundef %431)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %432

432:                                              ; preds = %472, %418
  %433 = load i32, ptr %6, align 4, !tbaa !9
  %434 = icmp slt i32 %433, 1
  br i1 %434, label %435, label %475

435:                                              ; preds = %432
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %436

436:                                              ; preds = %468, %435
  %437 = load i32, ptr %7, align 4, !tbaa !9
  %438 = icmp slt i32 %437, 9
  br i1 %438, label %439, label %471

439:                                              ; preds = %436
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %440

440:                                              ; preds = %464, %439
  %441 = load i32, ptr %8, align 4, !tbaa !9
  %442 = icmp slt i32 %441, 7
  br i1 %442, label %443, label %467

443:                                              ; preds = %440
  %444 = load i32, ptr %6, align 4, !tbaa !9
  %445 = sext i32 %444 to i64
  %446 = getelementptr inbounds [1 x [9 x [7 x i32]]], ptr @g_1898, i64 0, i64 %445
  %447 = load i32, ptr %7, align 4, !tbaa !9
  %448 = sext i32 %447 to i64
  %449 = getelementptr inbounds [9 x [7 x i32]], ptr %446, i64 0, i64 %448
  %450 = load i32, ptr %8, align 4, !tbaa !9
  %451 = sext i32 %450 to i64
  %452 = getelementptr inbounds [7 x i32], ptr %449, i64 0, i64 %451
  %453 = load volatile i32, ptr %452, align 4, !tbaa !9
  %454 = sext i32 %453 to i64
  %455 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %454, ptr noundef @.str.43, i32 noundef %455)
  %456 = load i32, ptr %9, align 4, !tbaa !9
  %457 = icmp ne i32 %456, 0
  br i1 %457, label %458, label %463

458:                                              ; preds = %443
  %459 = load i32, ptr %6, align 4, !tbaa !9
  %460 = load i32, ptr %7, align 4, !tbaa !9
  %461 = load i32, ptr %8, align 4, !tbaa !9
  %462 = call i32 (ptr, ...) @printf(ptr noundef @.str.19, i32 noundef %459, i32 noundef %460, i32 noundef %461)
  br label %463

463:                                              ; preds = %458, %443
  br label %464

464:                                              ; preds = %463
  %465 = load i32, ptr %8, align 4, !tbaa !9
  %466 = add nsw i32 %465, 1
  store i32 %466, ptr %8, align 4, !tbaa !9
  br label %440, !llvm.loop !42

467:                                              ; preds = %440
  br label %468

468:                                              ; preds = %467
  %469 = load i32, ptr %7, align 4, !tbaa !9
  %470 = add nsw i32 %469, 1
  store i32 %470, ptr %7, align 4, !tbaa !9
  br label %436, !llvm.loop !43

471:                                              ; preds = %436
  br label %472

472:                                              ; preds = %471
  %473 = load i32, ptr %6, align 4, !tbaa !9
  %474 = add nsw i32 %473, 1
  store i32 %474, ptr %6, align 4, !tbaa !9
  br label %432, !llvm.loop !44

475:                                              ; preds = %432
  %476 = load i32, ptr @g_1900, align 4, !tbaa !9
  %477 = zext i32 %476 to i64
  %478 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %477, ptr noundef @.str.44, i32 noundef %478)
  %479 = load volatile i16, ptr @g_1972, align 2, !tbaa !24
  %480 = sext i16 %479 to i64
  %481 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %480, ptr noundef @.str.45, i32 noundef %481)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %482

482:                                              ; preds = %498, %475
  %483 = load i32, ptr %6, align 4, !tbaa !9
  %484 = icmp slt i32 %483, 7
  br i1 %484, label %485, label %501

485:                                              ; preds = %482
  %486 = load i32, ptr %6, align 4, !tbaa !9
  %487 = sext i32 %486 to i64
  %488 = getelementptr inbounds [7 x i16], ptr @g_2183, i64 0, i64 %487
  %489 = load i16, ptr %488, align 2, !tbaa !24
  %490 = zext i16 %489 to i64
  %491 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %490, ptr noundef @.str.46, i32 noundef %491)
  %492 = load i32, ptr %9, align 4, !tbaa !9
  %493 = icmp ne i32 %492, 0
  br i1 %493, label %494, label %497

494:                                              ; preds = %485
  %495 = load i32, ptr %6, align 4, !tbaa !9
  %496 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %495)
  br label %497

497:                                              ; preds = %494, %485
  br label %498

498:                                              ; preds = %497
  %499 = load i32, ptr %6, align 4, !tbaa !9
  %500 = add nsw i32 %499, 1
  store i32 %500, ptr %6, align 4, !tbaa !9
  br label %482, !llvm.loop !45

501:                                              ; preds = %482
  %502 = load i32, ptr @g_2193, align 4, !tbaa !9
  %503 = zext i32 %502 to i64
  %504 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %503, ptr noundef @.str.47, i32 noundef %504)
  %505 = load i32, ptr @g_2196, align 4, !tbaa !9
  %506 = zext i32 %505 to i64
  %507 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %506, ptr noundef @.str.48, i32 noundef %507)
  %508 = load i64, ptr @g_2399, align 8, !tbaa !17
  %509 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %508, ptr noundef @.str.49, i32 noundef %509)
  %510 = load i8, ptr @g_2457, align 1, !tbaa !16
  %511 = zext i8 %510 to i64
  %512 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %511, ptr noundef @.str.50, i32 noundef %512)
  %513 = load i32, ptr @g_2504, align 4, !tbaa !9
  %514 = sext i32 %513 to i64
  %515 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %514, ptr noundef @.str.51, i32 noundef %515)
  %516 = load i64, ptr @g_2547, align 8, !tbaa !17
  %517 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %516, ptr noundef @.str.52, i32 noundef %517)
  %518 = load i32, ptr @g_2585, align 4, !tbaa !9
  %519 = zext i32 %518 to i64
  %520 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %519, ptr noundef @.str.53, i32 noundef %520)
  %521 = load volatile i32, ptr @g_2608, align 4, !tbaa !9
  %522 = sext i32 %521 to i64
  %523 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %522, ptr noundef @.str.54, i32 noundef %523)
  %524 = load i32, ptr @g_2729, align 4, !tbaa !9
  %525 = sext i32 %524 to i64
  %526 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %525, ptr noundef @.str.55, i32 noundef %526)
  %527 = load i32, ptr @crc32_context, align 4, !tbaa !9
  %528 = zext i32 %527 to i64
  %529 = xor i64 %528, 4294967295
  %530 = trunc i64 %529 to i32
  %531 = load i32, ptr %9, align 4, !tbaa !9
  call void @platform_main_end(i32 noundef %530, i32 noundef %531)
  call void @llvm.lifetime.end.p0(ptr %9) #6
  call void @llvm.lifetime.end.p0(ptr %8) #6
  call void @llvm.lifetime.end.p0(ptr %7) #6
  call void @llvm.lifetime.end.p0(ptr %6) #6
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
  call void @llvm.lifetime.start.p0(ptr %1) #6
  call void @llvm.lifetime.start.p0(ptr %2) #6
  store i32 -306674912, ptr %2, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #6
  call void @llvm.lifetime.start.p0(ptr %4) #6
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
  br label %10, !llvm.loop !46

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
  br label %5, !llvm.loop !47

36:                                               ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #6
  call void @llvm.lifetime.end.p0(ptr %3) #6
  call void @llvm.lifetime.end.p0(ptr %2) #6
  call void @llvm.lifetime.end.p0(ptr %1) #6
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @func_1() #0 {
  %1 = alloca i32, align 4
  %2 = alloca [9 x [4 x i16]], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca [4 x [3 x [1 x i32]]], align 16
  %6 = alloca ptr, align 8
  %7 = alloca [10 x ptr], align 16
  %8 = alloca i64, align 8
  %9 = alloca [7 x ptr], align 16
  %10 = alloca i8, align 1
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i8, align 1
  %16 = alloca i64, align 8
  %17 = alloca i32, align 4
  %18 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.func_1.l_8, i64 72, i1 false)
  call void @llvm.lifetime.start.p0(ptr %3) #6
  store i32 2120844534, ptr %3, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %4) #6
  store i32 1142341557, ptr %4, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %5) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %5, ptr align 16 @__const.func_1.l_2726, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %6) #6
  store ptr null, ptr %6, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %7) #6
  store ptr null, ptr %7, align 8, !tbaa !48
  %19 = getelementptr inbounds ptr, ptr %7, i64 1
  store ptr %3, ptr %19, align 8, !tbaa !48
  %20 = getelementptr inbounds ptr, ptr %7, i64 2
  store ptr null, ptr %20, align 8, !tbaa !48
  %21 = getelementptr inbounds ptr, ptr %7, i64 3
  store ptr %3, ptr %21, align 8, !tbaa !48
  %22 = getelementptr inbounds ptr, ptr %7, i64 4
  store ptr null, ptr %22, align 8, !tbaa !48
  %23 = getelementptr inbounds ptr, ptr %7, i64 5
  store ptr %3, ptr %23, align 8, !tbaa !48
  %24 = getelementptr inbounds ptr, ptr %7, i64 6
  store ptr null, ptr %24, align 8, !tbaa !48
  %25 = getelementptr inbounds ptr, ptr %7, i64 7
  store ptr %3, ptr %25, align 8, !tbaa !48
  %26 = getelementptr inbounds ptr, ptr %7, i64 8
  store ptr null, ptr %26, align 8, !tbaa !48
  %27 = getelementptr inbounds ptr, ptr %7, i64 9
  store ptr %3, ptr %27, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %8) #6
  store i64 6, ptr %8, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %9) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %9, ptr align 16 @__const.func_1.l_2731, i64 56, i1 false)
  call void @llvm.lifetime.start.p0(ptr %10) #6
  store i8 1, ptr %10, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %11) #6
  store i32 -993036775, ptr %11, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %12) #6
  call void @llvm.lifetime.start.p0(ptr %13) #6
  call void @llvm.lifetime.start.p0(ptr %14) #6
  %28 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %29 = getelementptr inbounds [4 x i16], ptr %28, i64 0, i64 1
  %30 = load i16, ptr %29, align 2, !tbaa !24
  %31 = zext i16 %30 to i32
  %32 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 4
  %33 = getelementptr inbounds [4 x i16], ptr %32, i64 0, i64 0
  %34 = load i16, ptr %33, align 16, !tbaa !24
  %35 = zext i16 %34 to i32
  %36 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 1
  %37 = getelementptr inbounds [4 x i16], ptr %36, i64 0, i64 0
  %38 = load i16, ptr %37, align 8, !tbaa !24
  %39 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 2
  %40 = getelementptr inbounds [4 x i16], ptr %39, i64 0, i64 3
  %41 = load i16, ptr %40, align 2, !tbaa !24
  %42 = zext i16 %41 to i32
  %43 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %44 = getelementptr inbounds [4 x i16], ptr %43, i64 0, i64 1
  %45 = load i16, ptr %44, align 2, !tbaa !24
  %46 = zext i16 %45 to i64
  %47 = call signext i8 @func_11(i32 noundef %35, i16 noundef signext %38, i32 noundef %42, i64 noundef %46)
  %48 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %49 = getelementptr inbounds [4 x i16], ptr %48, i64 0, i64 1
  %50 = load i16, ptr %49, align 2, !tbaa !24
  %51 = zext i16 %50 to i64
  %52 = and i64 %51, 0
  %53 = trunc i64 %52 to i8
  %54 = load i64, ptr @g_642, align 8, !tbaa !17
  %55 = trunc i64 %54 to i8
  %56 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %53, i8 noundef signext %55)
  %57 = sext i8 %56 to i64
  %58 = xor i64 %57, 4294967295
  %59 = xor i64 %58, 87
  %60 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %61 = getelementptr inbounds [4 x i16], ptr %60, i64 0, i64 1
  %62 = load i16, ptr %61, align 2, !tbaa !24
  %63 = zext i16 %62 to i64
  %64 = icmp eq i64 %59, %63
  %65 = zext i1 %64 to i32
  %66 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 2
  %67 = getelementptr inbounds [4 x i16], ptr %66, i64 0, i64 2
  %68 = load i16, ptr %67, align 4, !tbaa !24
  %69 = zext i16 %68 to i32
  %70 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 1
  %71 = getelementptr inbounds [4 x i16], ptr %70, i64 0, i64 3
  %72 = load i16, ptr %71, align 2, !tbaa !24
  %73 = zext i16 %72 to i32
  %74 = icmp sle i32 %69, %73
  %75 = zext i1 %74 to i32
  %76 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %77 = getelementptr inbounds [4 x i16], ptr %76, i64 0, i64 1
  %78 = load i16, ptr %77, align 2, !tbaa !24
  %79 = zext i16 %78 to i64
  %80 = icmp eq i64 0, %79
  %81 = zext i1 %80 to i32
  %82 = and i32 %31, %81
  %83 = sext i32 %82 to i64
  %84 = or i64 %83, 1
  %85 = and i64 %84, 1
  %86 = trunc i64 %85 to i16
  %87 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %88 = getelementptr inbounds [4 x i16], ptr %87, i64 0, i64 1
  %89 = load i16, ptr %88, align 2, !tbaa !24
  %90 = load i16, ptr getelementptr (i8, ptr @g_2183, i64 10), align 2, !tbaa !24
  %91 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %92 = getelementptr inbounds [4 x i16], ptr %91, i64 0, i64 1
  %93 = load i16, ptr %92, align 2, !tbaa !24
  %94 = trunc i16 %93 to i8
  %95 = load i16, ptr getelementptr (i8, ptr @g_2183, i64 10), align 2, !tbaa !24
  %96 = call zeroext i16 @func_2(i16 noundef zeroext %86, i16 noundef signext %89, i16 noundef zeroext %90, i8 noundef signext %94, i16 noundef zeroext %95)
  %97 = zext i16 %96 to i64
  %98 = and i64 52893, %97
  %99 = icmp sle i64 %98, 2039426878
  %100 = zext i1 %99 to i32
  %101 = load i32, ptr %3, align 4, !tbaa !9
  %102 = xor i32 %101, %100
  store i32 %102, ptr %3, align 4, !tbaa !9
  store i64 0, ptr @g_46, align 8, !tbaa !17
  br label %103

103:                                              ; preds = %171, %0
  %104 = load i64, ptr @g_46, align 8, !tbaa !17
  %105 = icmp eq i64 %104, 15
  br i1 %105, label %106, label %174

106:                                              ; preds = %103
  call void @llvm.lifetime.start.p0(ptr %15) #6
  store i8 -1, ptr %15, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %16) #6
  store i64 0, ptr %16, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %17) #6
  store i32 6, ptr %17, align 4, !tbaa !9
  %107 = load ptr, ptr @g_2227, align 8, !tbaa !50
  %108 = load ptr, ptr %107, align 8, !tbaa !52
  %109 = load i64, ptr %108, align 8, !tbaa !17
  %110 = load i32, ptr %3, align 4, !tbaa !9
  %111 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %112 = getelementptr inbounds [4 x i16], ptr %111, i64 0, i64 1
  %113 = load i16, ptr %112, align 2, !tbaa !24
  %114 = trunc i16 %113 to i8
  %115 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext -127, i8 noundef signext %114)
  %116 = load i8, ptr %15, align 1, !tbaa !16
  %117 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %115, i8 noundef signext %116)
  %118 = sext i8 %117 to i32
  %119 = icmp sgt i32 %110, %118
  %120 = zext i1 %119 to i32
  %121 = trunc i32 %120 to i8
  %122 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %121, i32 noundef 6)
  %123 = sext i8 %122 to i64
  %124 = icmp sgt i64 %109, %123
  %125 = zext i1 %124 to i32
  %126 = trunc i32 %125 to i16
  %127 = load i64, ptr %16, align 8, !tbaa !17
  %128 = trunc i64 %127 to i16
  %129 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %126, i16 noundef signext %128)
  %130 = load i64, ptr %16, align 8, !tbaa !17
  %131 = trunc i64 %130 to i32
  store i32 %131, ptr %17, align 4, !tbaa !9
  %132 = sext i32 %131 to i64
  %133 = icmp ult i64 %132, -8
  br i1 %133, label %135, label %134

134:                                              ; preds = %106
  br label %135

135:                                              ; preds = %134, %106
  %136 = phi i1 [ true, %106 ], [ true, %134 ]
  %137 = zext i1 %136 to i32
  %138 = load i32, ptr %17, align 4, !tbaa !9
  %139 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 4
  %140 = getelementptr inbounds [4 x i16], ptr %139, i64 0, i64 2
  %141 = load i16, ptr %140, align 4, !tbaa !24
  %142 = zext i16 %141 to i32
  %143 = icmp slt i32 %138, %142
  %144 = zext i1 %143 to i32
  %145 = load ptr, ptr @g_715, align 8, !tbaa !48
  %146 = load volatile i32, ptr %145, align 4, !tbaa !9
  %147 = or i32 %146, %144
  store volatile i32 %147, ptr %145, align 4, !tbaa !9
  %148 = load i32, ptr %3, align 4, !tbaa !9
  %149 = load ptr, ptr @g_715, align 8, !tbaa !48
  %150 = load volatile i32, ptr %149, align 4, !tbaa !9
  %151 = and i32 %150, %148
  store volatile i32 %151, ptr %149, align 4, !tbaa !9
  %152 = load i32, ptr @g_2193, align 4, !tbaa !9
  %153 = icmp ne i32 %152, 0
  br i1 %153, label %154, label %155

154:                                              ; preds = %135
  store i32 5, ptr %18, align 4
  br label %168

155:                                              ; preds = %135
  store i32 0, ptr @g_992, align 4, !tbaa !9
  br label %156

156:                                              ; preds = %164, %155
  %157 = load i32, ptr @g_992, align 4, !tbaa !9
  %158 = icmp ule i32 %157, 3
  br i1 %158, label %159, label %167

159:                                              ; preds = %156
  %160 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 1
  %161 = getelementptr inbounds [4 x i16], ptr %160, i64 0, i64 0
  %162 = load i16, ptr %161, align 8, !tbaa !24
  %163 = zext i16 %162 to i32
  store i32 %163, ptr %1, align 4
  store i32 1, ptr %18, align 4
  br label %168

164:                                              ; No predecessors!
  %165 = load i32, ptr @g_992, align 4, !tbaa !9
  %166 = add i32 %165, 1
  store i32 %166, ptr @g_992, align 4, !tbaa !9
  br label %156, !llvm.loop !54

167:                                              ; preds = %156
  store i32 0, ptr %18, align 4
  br label %168

168:                                              ; preds = %154, %167, %159
  call void @llvm.lifetime.end.p0(ptr %17) #6
  call void @llvm.lifetime.end.p0(ptr %16) #6
  call void @llvm.lifetime.end.p0(ptr %15) #6
  %169 = load i32, ptr %18, align 4
  switch i32 %169, label %253 [
    i32 0, label %170
    i32 5, label %175
  ]

170:                                              ; preds = %168
  br label %171

171:                                              ; preds = %170
  %172 = load i64, ptr @g_46, align 8, !tbaa !17
  %173 = add nsw i64 %172, 1
  store i64 %173, ptr @g_46, align 8, !tbaa !17
  br label %103, !llvm.loop !55

174:                                              ; preds = %103
  br label %175

175:                                              ; preds = %174, %168
  %176 = load i32, ptr %3, align 4, !tbaa !9
  %177 = sext i32 %176 to i64
  %178 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext 0, i16 noundef signext -1)
  br i1 true, label %185, label %179

179:                                              ; preds = %175
  %180 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %181 = getelementptr inbounds [4 x i16], ptr %180, i64 0, i64 1
  %182 = load i16, ptr %181, align 2, !tbaa !24
  %183 = zext i16 %182 to i32
  %184 = icmp ne i32 %183, 0
  br label %185

185:                                              ; preds = %179, %175
  %186 = phi i1 [ true, %175 ], [ %184, %179 ]
  %187 = zext i1 %186 to i32
  %188 = trunc i32 %187 to i8
  %189 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %190 = getelementptr inbounds [4 x i16], ptr %189, i64 0, i64 1
  %191 = load i16, ptr %190, align 2, !tbaa !24
  %192 = zext i16 %191 to i32
  %193 = call zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %188, i32 noundef %192)
  %194 = zext i8 %193 to i32
  %195 = load i32, ptr %4, align 4, !tbaa !9
  %196 = or i32 %195, %194
  store i32 %196, ptr %4, align 4, !tbaa !9
  %197 = sext i32 %196 to i64
  %198 = call i64 @safe_add_func_uint64_t_u_u(i64 noundef 8651601339621807572, i64 noundef %197)
  %199 = icmp ne i64 %177, %198
  br i1 %199, label %200, label %201

200:                                              ; preds = %185
  br label %201

201:                                              ; preds = %200, %185
  %202 = phi i1 [ false, %185 ], [ true, %200 ]
  %203 = zext i1 %202 to i32
  store i32 %203, ptr %3, align 4, !tbaa !9
  %204 = load i32, ptr %3, align 4, !tbaa !9
  %205 = getelementptr inbounds [4 x [3 x [1 x i32]]], ptr %5, i64 0, i64 2
  %206 = getelementptr inbounds [3 x [1 x i32]], ptr %205, i64 0, i64 2
  %207 = getelementptr inbounds [1 x i32], ptr %206, i64 0, i64 0
  %208 = load i32, ptr %207, align 8, !tbaa !9
  %209 = icmp ne i32 %208, 0
  br i1 %209, label %210, label %216

210:                                              ; preds = %201
  %211 = getelementptr inbounds [4 x [3 x [1 x i32]]], ptr %5, i64 0, i64 2
  %212 = getelementptr inbounds [3 x [1 x i32]], ptr %211, i64 0, i64 2
  %213 = getelementptr inbounds [1 x i32], ptr %212, i64 0, i64 0
  %214 = load i32, ptr %213, align 8, !tbaa !9
  %215 = icmp ne i32 %214, 0
  br label %216

216:                                              ; preds = %210, %201
  %217 = phi i1 [ false, %201 ], [ %215, %210 ]
  %218 = zext i1 %217 to i32
  %219 = getelementptr inbounds [9 x [4 x i16]], ptr %2, i64 0, i64 8
  %220 = getelementptr inbounds [4 x i16], ptr %219, i64 0, i64 1
  %221 = load i16, ptr %220, align 2, !tbaa !24
  %222 = zext i16 %221 to i32
  %223 = xor i32 %218, %222
  %224 = load i32, ptr %4, align 4, !tbaa !9
  %225 = icmp sle i32 %223, %224
  %226 = zext i1 %225 to i32
  %227 = trunc i32 %226 to i8
  %228 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %227, i8 noundef zeroext 0)
  %229 = zext i8 %228 to i32
  %230 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext -4, i32 noundef %229)
  %231 = zext i16 %230 to i64
  %232 = icmp eq i64 %231, 0
  %233 = zext i1 %232 to i32
  store i32 %233, ptr @g_2729, align 4, !tbaa !9
  %234 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_997, i64 76), align 4, !tbaa !9
  %235 = icmp ugt i32 %233, %234
  %236 = zext i1 %235 to i32
  %237 = sext i32 %236 to i64
  %238 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %237, i64 noundef -5440089906154444324)
  %239 = load i64, ptr %8, align 8, !tbaa !17
  %240 = load volatile ptr, ptr @g_448, align 8, !tbaa !52
  store i64 %239, ptr %240, align 8, !tbaa !17
  %241 = load ptr, ptr @g_340, align 8, !tbaa !56
  %242 = load i16, ptr %241, align 2, !tbaa !24
  %243 = sext i16 %242 to i64
  %244 = icmp ne i64 %239, %243
  %245 = zext i1 %244 to i32
  %246 = load i8, ptr %10, align 1, !tbaa !16
  %247 = zext i8 %246 to i32
  %248 = or i32 %245, %247
  %249 = icmp ne i32 %204, %248
  %250 = zext i1 %249 to i32
  %251 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %250, ptr %251, align 4, !tbaa !9
  %252 = load i32, ptr %11, align 4, !tbaa !9
  store i32 %252, ptr %1, align 4
  store i32 1, ptr %18, align 4
  br label %253

253:                                              ; preds = %216, %168
  call void @llvm.lifetime.end.p0(ptr %14) #6
  call void @llvm.lifetime.end.p0(ptr %13) #6
  call void @llvm.lifetime.end.p0(ptr %12) #6
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  call void @llvm.lifetime.end.p0(ptr %8) #6
  call void @llvm.lifetime.end.p0(ptr %7) #6
  call void @llvm.lifetime.end.p0(ptr %6) #6
  call void @llvm.lifetime.end.p0(ptr %5) #6
  call void @llvm.lifetime.end.p0(ptr %4) #6
  call void @llvm.lifetime.end.p0(ptr %3) #6
  call void @llvm.lifetime.end.p0(ptr %2) #6
  %254 = load i32, ptr %1, align 4
  ret i32 %254
}

; Function Attrs: nounwind sspstrong uwtable
define internal void @transparent_crc(i64 noundef %0, ptr noundef %1, i32 noundef %2) #0 {
  %4 = alloca i64, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i64 %0, ptr %4, align 8, !tbaa !17
  store ptr %1, ptr %5, align 8, !tbaa !14
  store i32 %2, ptr %6, align 4, !tbaa !9
  %7 = load i64, ptr %4, align 8, !tbaa !17
  call void @crc32_8bytes(i64 noundef %7)
  %8 = load i32, ptr %6, align 4, !tbaa !9
  %9 = icmp ne i32 %8, 0
  br i1 %9, label %10, label %16

10:                                               ; preds = %3
  %11 = load ptr, ptr %5, align 8, !tbaa !14
  %12 = load i32, ptr @crc32_context, align 4, !tbaa !9
  %13 = zext i32 %12 to i64
  %14 = xor i64 %13, 4294967295
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str.60, ptr noundef %11, i64 noundef %14)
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
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str.62, i32 noundef %5)
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @func_2(i16 noundef zeroext %0, i16 noundef signext %1, i16 noundef zeroext %2, i8 noundef signext %3, i16 noundef zeroext %4) #0 {
  %6 = alloca i16, align 2
  %7 = alloca i16, align 2
  %8 = alloca i16, align 2
  %9 = alloca i16, align 2
  %10 = alloca i8, align 1
  %11 = alloca i16, align 2
  %12 = alloca i32, align 4
  %13 = alloca [8 x [2 x [5 x i32]]], align 16
  %14 = alloca i64, align 8
  %15 = alloca ptr, align 8
  %16 = alloca [9 x i8], align 1
  %17 = alloca [9 x [3 x [7 x ptr]]], align 16
  %18 = alloca ptr, align 8
  %19 = alloca ptr, align 8
  %20 = alloca [5 x ptr], align 16
  %21 = alloca [1 x [1 x [7 x ptr]]], align 16
  %22 = alloca ptr, align 8
  %23 = alloca [4 x [9 x %union.U0]], align 16
  %24 = alloca i32, align 4
  %25 = alloca i8, align 1
  %26 = alloca ptr, align 8
  %27 = alloca i32, align 4
  %28 = alloca i32, align 4
  %29 = alloca i32, align 4
  %30 = alloca [5 x [8 x [4 x i64]]], align 16
  %31 = alloca i32, align 4
  %32 = alloca i32, align 4
  %33 = alloca i32, align 4
  %34 = alloca i32, align 4
  %35 = alloca i32, align 4
  %36 = alloca i32, align 4
  %37 = alloca i32, align 4
  %38 = alloca i16, align 2
  %39 = alloca i32, align 4
  %40 = alloca i32, align 4
  %41 = alloca i64, align 8
  %42 = alloca [8 x i32], align 16
  %43 = alloca ptr, align 8
  %44 = alloca ptr, align 8
  %45 = alloca ptr, align 8
  %46 = alloca [10 x i8], align 1
  %47 = alloca ptr, align 8
  %48 = alloca i16, align 2
  %49 = alloca i32, align 4
  %50 = alloca i32, align 4
  %51 = alloca i32, align 4
  %52 = alloca [6 x i8], align 1
  %53 = alloca i32, align 4
  %54 = alloca i32, align 4
  %55 = alloca [2 x [8 x [8 x i32]]], align 16
  %56 = alloca i32, align 4
  %57 = alloca i32, align 4
  %58 = alloca i32, align 4
  %59 = alloca i64, align 8
  %60 = alloca i32, align 4
  %61 = alloca i32, align 4
  %62 = alloca [6 x [10 x i32]], align 16
  %63 = alloca ptr, align 8
  %64 = alloca i32, align 4
  %65 = alloca i32, align 4
  %66 = alloca i32, align 4
  %67 = alloca i32, align 4
  %68 = alloca i32, align 4
  %69 = alloca i32, align 4
  %70 = alloca i32, align 4
  %71 = alloca i32, align 4
  %72 = alloca i32, align 4
  %73 = alloca i32, align 4
  %74 = alloca i32, align 4
  %75 = alloca i32, align 4
  %76 = alloca i32, align 4
  %77 = alloca i32, align 4
  %78 = alloca ptr, align 8
  %79 = alloca ptr, align 8
  %80 = alloca ptr, align 8
  %81 = alloca ptr, align 8
  %82 = alloca ptr, align 8
  %83 = alloca ptr, align 8
  %84 = alloca ptr, align 8
  %85 = alloca ptr, align 8
  %86 = alloca ptr, align 8
  %87 = alloca ptr, align 8
  %88 = alloca ptr, align 8
  %89 = alloca ptr, align 8
  %90 = alloca ptr, align 8
  %91 = alloca [6 x ptr], align 16
  %92 = alloca i32, align 4
  %93 = alloca i32, align 4
  %94 = alloca ptr, align 8
  %95 = alloca ptr, align 8
  %96 = alloca ptr, align 8
  %97 = alloca [5 x [3 x [7 x i32]]], align 16
  %98 = alloca [5 x ptr], align 16
  %99 = alloca i64, align 8
  %100 = alloca ptr, align 8
  %101 = alloca ptr, align 8
  %102 = alloca ptr, align 8
  %103 = alloca [3 x i64], align 16
  %104 = alloca ptr, align 8
  %105 = alloca i32, align 4
  %106 = alloca i32, align 4
  %107 = alloca i32, align 4
  %108 = alloca i64, align 8
  %109 = alloca [6 x [1 x i32]], align 16
  %110 = alloca i32, align 4
  %111 = alloca i32, align 4
  %112 = alloca i32, align 4
  %113 = alloca i32, align 4
  %114 = alloca [5 x ptr], align 16
  %115 = alloca i32, align 4
  %116 = alloca i32, align 4
  %117 = alloca i32, align 4
  %118 = alloca ptr, align 8
  %119 = alloca ptr, align 8
  %120 = alloca ptr, align 8
  %121 = alloca i32, align 4
  %122 = alloca i32, align 4
  %123 = alloca i32, align 4
  %124 = alloca i32, align 4
  %125 = alloca i32, align 4
  %126 = alloca i32, align 4
  %127 = alloca i32, align 4
  %128 = alloca i32, align 4
  %129 = alloca i8, align 1
  %130 = alloca i32, align 4
  %131 = alloca i32, align 4
  %132 = alloca i16, align 2
  %133 = alloca [10 x i32], align 16
  %134 = alloca i32, align 4
  %135 = alloca i32, align 4
  %136 = alloca i32, align 4
  %137 = alloca [2 x [7 x [7 x i32]]], align 16
  %138 = alloca i32, align 4
  %139 = alloca i32, align 4
  %140 = alloca i32, align 4
  %141 = alloca ptr, align 8
  %142 = alloca [3 x ptr], align 16
  %143 = alloca i32, align 4
  %144 = alloca i32, align 4
  %145 = alloca ptr, align 8
  %146 = alloca [9 x ptr], align 16
  %147 = alloca i32, align 4
  %148 = alloca i16, align 2
  %149 = alloca ptr, align 8
  %150 = alloca ptr, align 8
  %151 = alloca [8 x i32], align 16
  %152 = alloca i32, align 4
  %153 = alloca [2 x ptr], align 16
  %154 = alloca i32, align 4
  %155 = alloca i32, align 4
  %156 = alloca i32, align 4
  %157 = alloca [2 x ptr], align 16
  %158 = alloca i32, align 4
  %159 = alloca i32, align 4
  %160 = alloca i32, align 4
  store i16 %0, ptr %7, align 2, !tbaa !24
  store i16 %1, ptr %8, align 2, !tbaa !24
  store i16 %2, ptr %9, align 2, !tbaa !24
  store i8 %3, ptr %10, align 1, !tbaa !16
  store i16 %4, ptr %11, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %12) #6
  store i32 -9, ptr %12, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %13) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %13, ptr align 16 @__const.func_2.l_2525, i64 320, i1 false)
  call void @llvm.lifetime.start.p0(ptr %14) #6
  store i64 8455988371332660499, ptr %14, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %15) #6
  store ptr null, ptr %15, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %16) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %16, ptr align 1 @__const.func_2.l_2603, i64 9, i1 false)
  call void @llvm.lifetime.start.p0(ptr %17) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %17, ptr align 16 @__const.func_2.l_2638, i64 1512, i1 false)
  call void @llvm.lifetime.start.p0(ptr %18) #6
  %161 = getelementptr inbounds [9 x [3 x [7 x ptr]]], ptr %17, i64 0, i64 7
  %162 = getelementptr inbounds [3 x [7 x ptr]], ptr %161, i64 0, i64 1
  %163 = getelementptr inbounds [7 x ptr], ptr %162, i64 0, i64 2
  store ptr %163, ptr %18, align 8, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %19) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_164, i64 42), ptr %19, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %20) #6
  store ptr %19, ptr %20, align 8, !tbaa !64
  %164 = getelementptr inbounds ptr, ptr %20, i64 1
  store ptr %19, ptr %164, align 8, !tbaa !64
  %165 = getelementptr inbounds ptr, ptr %20, i64 2
  store ptr %19, ptr %165, align 8, !tbaa !64
  %166 = getelementptr inbounds ptr, ptr %20, i64 3
  store ptr %19, ptr %166, align 8, !tbaa !64
  %167 = getelementptr inbounds ptr, ptr %20, i64 4
  store ptr %19, ptr %167, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %21) #6
  call void @llvm.lifetime.start.p0(ptr %22) #6
  %168 = getelementptr inbounds [1 x [1 x [7 x ptr]]], ptr %21, i64 0, i64 0
  %169 = getelementptr inbounds [1 x [7 x ptr]], ptr %168, i64 0, i64 0
  %170 = getelementptr inbounds [7 x ptr], ptr %169, i64 0, i64 0
  store ptr %170, ptr %22, align 8, !tbaa !66
  call void @llvm.lifetime.start.p0(ptr %23) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %23, ptr align 16 @__const.func_2.l_2662, i64 144, i1 false)
  call void @llvm.lifetime.start.p0(ptr %24) #6
  store i32 -1447939591, ptr %24, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %25) #6
  store i8 2, ptr %25, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %26) #6
  store ptr null, ptr %26, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %27) #6
  call void @llvm.lifetime.start.p0(ptr %28) #6
  call void @llvm.lifetime.start.p0(ptr %29) #6
  store i32 0, ptr %27, align 4, !tbaa !9
  br label %171

171:                                              ; preds = %201, %5
  %172 = load i32, ptr %27, align 4, !tbaa !9
  %173 = icmp slt i32 %172, 1
  br i1 %173, label %174, label %204

174:                                              ; preds = %171
  store i32 0, ptr %28, align 4, !tbaa !9
  br label %175

175:                                              ; preds = %197, %174
  %176 = load i32, ptr %28, align 4, !tbaa !9
  %177 = icmp slt i32 %176, 1
  br i1 %177, label %178, label %200

178:                                              ; preds = %175
  store i32 0, ptr %29, align 4, !tbaa !9
  br label %179

179:                                              ; preds = %193, %178
  %180 = load i32, ptr %29, align 4, !tbaa !9
  %181 = icmp slt i32 %180, 7
  br i1 %181, label %182, label %196

182:                                              ; preds = %179
  %183 = getelementptr inbounds [5 x ptr], ptr %20, i64 0, i64 2
  %184 = load i32, ptr %27, align 4, !tbaa !9
  %185 = sext i32 %184 to i64
  %186 = getelementptr inbounds [1 x [1 x [7 x ptr]]], ptr %21, i64 0, i64 %185
  %187 = load i32, ptr %28, align 4, !tbaa !9
  %188 = sext i32 %187 to i64
  %189 = getelementptr inbounds [1 x [7 x ptr]], ptr %186, i64 0, i64 %188
  %190 = load i32, ptr %29, align 4, !tbaa !9
  %191 = sext i32 %190 to i64
  %192 = getelementptr inbounds [7 x ptr], ptr %189, i64 0, i64 %191
  store ptr %183, ptr %192, align 8, !tbaa !68
  br label %193

193:                                              ; preds = %182
  %194 = load i32, ptr %29, align 4, !tbaa !9
  %195 = add nsw i32 %194, 1
  store i32 %195, ptr %29, align 4, !tbaa !9
  br label %179, !llvm.loop !70

196:                                              ; preds = %179
  br label %197

197:                                              ; preds = %196
  %198 = load i32, ptr %28, align 4, !tbaa !9
  %199 = add nsw i32 %198, 1
  store i32 %199, ptr %28, align 4, !tbaa !9
  br label %175, !llvm.loop !71

200:                                              ; preds = %175
  br label %201

201:                                              ; preds = %200
  %202 = load i32, ptr %27, align 4, !tbaa !9
  %203 = add nsw i32 %202, 1
  store i32 %203, ptr %27, align 4, !tbaa !9
  br label %171, !llvm.loop !72

204:                                              ; preds = %171
  br label %205

205:                                              ; preds = %1009, %204
  store i8 0, ptr %10, align 1, !tbaa !16
  br label %206

206:                                              ; preds = %1012, %205
  %207 = load i8, ptr %10, align 1, !tbaa !16
  %208 = sext i8 %207 to i32
  %209 = icmp sle i32 %208, 4
  br i1 %209, label %210, label %1017

210:                                              ; preds = %206
  call void @llvm.lifetime.start.p0(ptr %30) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %30, ptr align 16 @__const.func_2.l_2505, i64 1280, i1 false)
  call void @llvm.lifetime.start.p0(ptr %31) #6
  store i32 1279754286, ptr %31, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %32) #6
  store i32 -1, ptr %32, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %33) #6
  store i32 -2059253064, ptr %33, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %34) #6
  store i32 -1258413836, ptr %34, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %35) #6
  store i32 0, ptr %35, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %36) #6
  store i32 937916089, ptr %36, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %37) #6
  store i32 -9, ptr %37, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %38) #6
  store i16 -19537, ptr %38, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %39) #6
  store i32 -1, ptr %39, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %40) #6
  store i32 -9, ptr %40, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %41) #6
  store i64 -7, ptr %41, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %42) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %42, ptr align 16 @__const.func_2.l_2602, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %43) #6
  store ptr @g_465, ptr %43, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %44) #6
  store ptr %43, ptr %44, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %45) #6
  %211 = getelementptr inbounds [9 x [3 x [7 x ptr]]], ptr %17, i64 0, i64 8
  %212 = getelementptr inbounds [3 x [7 x ptr]], ptr %211, i64 0, i64 1
  %213 = getelementptr inbounds [7 x ptr], ptr %212, i64 0, i64 6
  store ptr %213, ptr %45, align 8, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %46) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %46, ptr align 1 @__const.func_2.l_2665, i64 10, i1 false)
  call void @llvm.lifetime.start.p0(ptr %47) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_867, i64 16), ptr %47, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %48) #6
  store i16 3, ptr %48, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %49) #6
  call void @llvm.lifetime.start.p0(ptr %50) #6
  call void @llvm.lifetime.start.p0(ptr %51) #6
  %214 = load i16, ptr %9, align 2, !tbaa !24
  %215 = zext i16 %214 to i64
  %216 = icmp ule i64 %215, 0
  %217 = zext i1 %216 to i32
  %218 = sext i32 %217 to i64
  %219 = getelementptr inbounds [5 x [8 x [4 x i64]]], ptr %30, i64 0, i64 4
  %220 = getelementptr inbounds [8 x [4 x i64]], ptr %219, i64 0, i64 0
  %221 = getelementptr inbounds [4 x i64], ptr %220, i64 0, i64 1
  %222 = load i64, ptr %221, align 8, !tbaa !17
  %223 = or i64 %222, %218
  store i64 %223, ptr %221, align 8, !tbaa !17
  %224 = icmp ne i64 0, %223
  br i1 %224, label %225, label %229

225:                                              ; preds = %210
  %226 = load i16, ptr %11, align 2, !tbaa !24
  %227 = zext i16 %226 to i32
  %228 = icmp ne i32 %227, 0
  br label %229

229:                                              ; preds = %225, %210
  %230 = phi i1 [ false, %210 ], [ %228, %225 ]
  %231 = zext i1 %230 to i32
  %232 = getelementptr inbounds [5 x [8 x [4 x i64]]], ptr %30, i64 0, i64 2
  %233 = getelementptr inbounds [8 x [4 x i64]], ptr %232, i64 0, i64 6
  %234 = getelementptr inbounds [4 x i64], ptr %233, i64 0, i64 0
  %235 = load i64, ptr %234, align 16, !tbaa !17
  %236 = load ptr, ptr @g_2464, align 8, !tbaa !75
  %237 = load ptr, ptr %236, align 8, !tbaa !50
  %238 = load ptr, ptr %237, align 8, !tbaa !52
  store i64 %235, ptr %238, align 8, !tbaa !17
  %239 = icmp ne i64 %235, 0
  br i1 %239, label %240, label %337

240:                                              ; preds = %229
  call void @llvm.lifetime.start.p0(ptr %52) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %52, ptr align 1 @__const.func_2.l_2524, i64 6, i1 false)
  call void @llvm.lifetime.start.p0(ptr %53) #6
  store i32 4, ptr %53, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %54) #6
  store i32 -1750197143, ptr %54, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %55) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %55, ptr align 16 @__const.func_2.l_2539, i64 512, i1 false)
  call void @llvm.lifetime.start.p0(ptr %56) #6
  call void @llvm.lifetime.start.p0(ptr %57) #6
  call void @llvm.lifetime.start.p0(ptr %58) #6
  store i8 1, ptr @g_51, align 4, !tbaa !16
  br label %241

241:                                              ; preds = %329, %240
  %242 = load i8, ptr @g_51, align 4, !tbaa !16
  %243 = sext i8 %242 to i32
  %244 = icmp sle i32 %243, 4
  br i1 %244, label %245, label %334

245:                                              ; preds = %241
  call void @llvm.lifetime.start.p0(ptr %59) #6
  store i64 0, ptr %59, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %60) #6
  store i32 -733066185, ptr %60, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %61) #6
  store i32 0, ptr %61, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %62) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %62, ptr align 16 @__const.func_2.l_2536, i64 240, i1 false)
  call void @llvm.lifetime.start.p0(ptr %63) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_2552, i64 416), ptr %63, align 8, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %64) #6
  call void @llvm.lifetime.start.p0(ptr %65) #6
  store i32 4, ptr @g_38, align 4, !tbaa !9
  br label %246

246:                                              ; preds = %305, %245
  %247 = load i32, ptr @g_38, align 4, !tbaa !9
  %248 = icmp sge i32 %247, 0
  br i1 %248, label %249, label %308

249:                                              ; preds = %246
  call void @llvm.lifetime.start.p0(ptr %66) #6
  store i32 678574240, ptr %66, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %67) #6
  store i32 6, ptr %67, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %68) #6
  store i32 0, ptr %68, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %69) #6
  store i32 0, ptr %69, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %70) #6
  store i32 -1404001488, ptr %70, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %71) #6
  store i32 -88243254, ptr %71, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %72) #6
  store i32 -1, ptr %72, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %73) #6
  store i32 1304983182, ptr %73, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %74) #6
  store i32 -656202578, ptr %74, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %75) #6
  call void @llvm.lifetime.start.p0(ptr %76) #6
  %250 = load i64, ptr %59, align 8, !tbaa !17
  %251 = load i32, ptr @g_38, align 4, !tbaa !9
  %252 = add nsw i32 %251, 1
  %253 = sext i32 %252 to i64
  %254 = getelementptr inbounds [9 x [5 x i64]], ptr @g_79, i64 0, i64 %253
  %255 = load i8, ptr @g_51, align 4, !tbaa !16
  %256 = sext i8 %255 to i64
  %257 = getelementptr inbounds [5 x i64], ptr %254, i64 0, i64 %256
  %258 = load i64, ptr %257, align 8, !tbaa !17
  %259 = or i64 %258, %250
  store i64 %259, ptr %257, align 8, !tbaa !17
  store i32 0, ptr @g_80, align 4, !tbaa !9
  br label %260

260:                                              ; preds = %267, %249
  %261 = load i32, ptr @g_80, align 4, !tbaa !9
  %262 = icmp ule i32 %261, 5
  br i1 %262, label %263, label %270

263:                                              ; preds = %260
  call void @llvm.lifetime.start.p0(ptr %77) #6
  store i32 1, ptr %77, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %78) #6
  store ptr %31, ptr %78, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %79) #6
  store ptr %12, ptr %79, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %80) #6
  store ptr @g_1048, ptr %80, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %81) #6
  store ptr @g_2504, ptr %81, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %82) #6
  store ptr @g_1048, ptr %82, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %83) #6
  store ptr %31, ptr %83, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %84) #6
  store ptr @g_2504, ptr %84, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %85) #6
  store ptr @g_1048, ptr %85, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %86) #6
  store ptr %12, ptr %86, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %87) #6
  store ptr @g_2504, ptr %87, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %88) #6
  store ptr %12, ptr %88, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %89) #6
  store ptr %31, ptr %89, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %90) #6
  store ptr %31, ptr %90, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %91) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %91, ptr align 16 @__const.func_2.l_2523, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %92) #6
  %264 = load i32, ptr %12, align 4, !tbaa !9
  store i32 %264, ptr %77, align 4, !tbaa !9
  %265 = load i64, ptr @g_2547, align 8, !tbaa !17
  %266 = add i64 %265, 1
  store i64 %266, ptr @g_2547, align 8, !tbaa !17
  call void @llvm.lifetime.end.p0(ptr %92) #6
  call void @llvm.lifetime.end.p0(ptr %91) #6
  call void @llvm.lifetime.end.p0(ptr %90) #6
  call void @llvm.lifetime.end.p0(ptr %89) #6
  call void @llvm.lifetime.end.p0(ptr %88) #6
  call void @llvm.lifetime.end.p0(ptr %87) #6
  call void @llvm.lifetime.end.p0(ptr %86) #6
  call void @llvm.lifetime.end.p0(ptr %85) #6
  call void @llvm.lifetime.end.p0(ptr %84) #6
  call void @llvm.lifetime.end.p0(ptr %83) #6
  call void @llvm.lifetime.end.p0(ptr %82) #6
  call void @llvm.lifetime.end.p0(ptr %81) #6
  call void @llvm.lifetime.end.p0(ptr %80) #6
  call void @llvm.lifetime.end.p0(ptr %79) #6
  call void @llvm.lifetime.end.p0(ptr %78) #6
  call void @llvm.lifetime.end.p0(ptr %77) #6
  br label %267

267:                                              ; preds = %263
  %268 = load i32, ptr @g_80, align 4, !tbaa !9
  %269 = add i32 %268, 1
  store i32 %269, ptr @g_80, align 4, !tbaa !9
  br label %260, !llvm.loop !79

270:                                              ; preds = %260
  store i32 1, ptr %32, align 4, !tbaa !9
  br label %271

271:                                              ; preds = %301, %270
  %272 = load i32, ptr %32, align 4, !tbaa !9
  %273 = icmp sle i32 %272, 4
  br i1 %273, label %274, label %304

274:                                              ; preds = %271
  %275 = load i16, ptr %7, align 2, !tbaa !24
  %276 = zext i16 %275 to i32
  store i32 %276, ptr %61, align 4, !tbaa !9
  %277 = getelementptr inbounds [8 x [2 x [5 x i32]]], ptr %13, i64 0, i64 1
  %278 = getelementptr inbounds [2 x [5 x i32]], ptr %277, i64 0, i64 0
  %279 = getelementptr inbounds [5 x i32], ptr %278, i64 0, i64 0
  %280 = load i32, ptr %279, align 8, !tbaa !9
  %281 = load ptr, ptr @g_340, align 8, !tbaa !56
  %282 = load i16, ptr %281, align 2, !tbaa !24
  %283 = sext i16 %282 to i32
  %284 = or i32 %280, %283
  %285 = sext i32 %284 to i64
  %286 = icmp sle i64 %285, 3269736003
  %287 = zext i1 %286 to i32
  %288 = getelementptr inbounds [6 x [10 x i32]], ptr %62, i64 0, i64 0
  %289 = getelementptr inbounds [10 x i32], ptr %288, i64 0, i64 7
  %290 = load i32, ptr %289, align 4, !tbaa !9
  %291 = xor i32 %290, %287
  store i32 %291, ptr %289, align 4, !tbaa !9
  %292 = getelementptr inbounds [8 x [2 x [5 x i32]]], ptr %13, i64 0, i64 2
  %293 = getelementptr inbounds [2 x [5 x i32]], ptr %292, i64 0, i64 1
  %294 = getelementptr inbounds [5 x i32], ptr %293, i64 0, i64 2
  %295 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr %294, ptr %295, align 8, !tbaa !48
  %296 = load volatile ptr, ptr @g_2550, align 8, !tbaa !58
  store ptr %294, ptr %296, align 8, !tbaa !48
  %297 = load i8, ptr %10, align 1, !tbaa !16
  %298 = icmp ne i8 %297, 0
  br i1 %298, label %299, label %300

299:                                              ; preds = %274
  br label %304

300:                                              ; preds = %274
  br label %301

301:                                              ; preds = %300
  %302 = load i32, ptr %32, align 4, !tbaa !9
  %303 = add nsw i32 %302, 1
  store i32 %303, ptr %32, align 4, !tbaa !9
  br label %271, !llvm.loop !80

304:                                              ; preds = %299, %271
  call void @llvm.lifetime.end.p0(ptr %76) #6
  call void @llvm.lifetime.end.p0(ptr %75) #6
  call void @llvm.lifetime.end.p0(ptr %74) #6
  call void @llvm.lifetime.end.p0(ptr %73) #6
  call void @llvm.lifetime.end.p0(ptr %72) #6
  call void @llvm.lifetime.end.p0(ptr %71) #6
  call void @llvm.lifetime.end.p0(ptr %70) #6
  call void @llvm.lifetime.end.p0(ptr %69) #6
  call void @llvm.lifetime.end.p0(ptr %68) #6
  call void @llvm.lifetime.end.p0(ptr %67) #6
  call void @llvm.lifetime.end.p0(ptr %66) #6
  br label %305

305:                                              ; preds = %304
  %306 = load i32, ptr @g_38, align 4, !tbaa !9
  %307 = sub nsw i32 %306, 1
  store i32 %307, ptr @g_38, align 4, !tbaa !9
  br label %246, !llvm.loop !81

308:                                              ; preds = %246
  %309 = load volatile ptr, ptr @g_2442, align 8, !tbaa !77
  %310 = load ptr, ptr %309, align 8, !tbaa !82
  %311 = load ptr, ptr getelementptr inbounds nuw (i8, ptr @g_2552, i64 264), align 8, !tbaa !82
  %312 = load ptr, ptr %63, align 8, !tbaa !77
  store ptr %311, ptr %312, align 8, !tbaa !82
  %313 = icmp ne ptr %310, %311
  %314 = zext i1 %313 to i32
  %315 = load i16, ptr %8, align 2, !tbaa !24
  %316 = sext i16 %315 to i32
  %317 = icmp slt i32 %314, %316
  %318 = zext i1 %317 to i32
  %319 = sext i32 %318 to i64
  %320 = icmp sge i64 %319, 0
  %321 = zext i1 %320 to i32
  %322 = getelementptr inbounds [2 x [8 x [8 x i32]]], ptr %55, i64 0, i64 1
  %323 = getelementptr inbounds [8 x [8 x i32]], ptr %322, i64 0, i64 0
  %324 = getelementptr inbounds [8 x i32], ptr %323, i64 0, i64 3
  %325 = load i32, ptr %324, align 4, !tbaa !9
  %326 = sext i32 %325 to i64
  %327 = xor i64 %326, 112036983
  %328 = trunc i64 %327 to i32
  store i32 %328, ptr %324, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %65) #6
  call void @llvm.lifetime.end.p0(ptr %64) #6
  call void @llvm.lifetime.end.p0(ptr %63) #6
  call void @llvm.lifetime.end.p0(ptr %62) #6
  call void @llvm.lifetime.end.p0(ptr %61) #6
  call void @llvm.lifetime.end.p0(ptr %60) #6
  call void @llvm.lifetime.end.p0(ptr %59) #6
  br label %329

329:                                              ; preds = %308
  %330 = load i8, ptr @g_51, align 4, !tbaa !16
  %331 = sext i8 %330 to i32
  %332 = add nsw i32 %331, 1
  %333 = trunc i32 %332 to i8
  store i8 %333, ptr @g_51, align 4, !tbaa !16
  br label %241, !llvm.loop !84

334:                                              ; preds = %241
  %335 = load i32, ptr %31, align 4, !tbaa !9
  %336 = trunc i32 %335 to i16
  store i16 %336, ptr %6, align 2
  store i32 1, ptr %93, align 4
  call void @llvm.lifetime.end.p0(ptr %58) #6
  call void @llvm.lifetime.end.p0(ptr %57) #6
  call void @llvm.lifetime.end.p0(ptr %56) #6
  call void @llvm.lifetime.end.p0(ptr %55) #6
  call void @llvm.lifetime.end.p0(ptr %54) #6
  call void @llvm.lifetime.end.p0(ptr %53) #6
  call void @llvm.lifetime.end.p0(ptr %52) #6
  br label %1009

337:                                              ; preds = %229
  call void @llvm.lifetime.start.p0(ptr %94) #6
  store ptr %34, ptr %94, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %95) #6
  store ptr null, ptr %95, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %96) #6
  store ptr null, ptr %96, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %97) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %97, ptr align 16 @__const.func_2.l_2558, i64 420, i1 false)
  call void @llvm.lifetime.start.p0(ptr %98) #6
  %338 = getelementptr inbounds [8 x [2 x [5 x i32]]], ptr %13, i64 0, i64 5
  %339 = getelementptr inbounds [2 x [5 x i32]], ptr %338, i64 0, i64 1
  %340 = getelementptr inbounds [5 x i32], ptr %339, i64 0, i64 4
  store ptr %340, ptr %98, align 8, !tbaa !48
  %341 = getelementptr inbounds ptr, ptr %98, i64 1
  %342 = getelementptr inbounds [8 x [2 x [5 x i32]]], ptr %13, i64 0, i64 5
  %343 = getelementptr inbounds [2 x [5 x i32]], ptr %342, i64 0, i64 1
  %344 = getelementptr inbounds [5 x i32], ptr %343, i64 0, i64 4
  store ptr %344, ptr %341, align 8, !tbaa !48
  %345 = getelementptr inbounds ptr, ptr %98, i64 2
  %346 = getelementptr inbounds [8 x [2 x [5 x i32]]], ptr %13, i64 0, i64 5
  %347 = getelementptr inbounds [2 x [5 x i32]], ptr %346, i64 0, i64 1
  %348 = getelementptr inbounds [5 x i32], ptr %347, i64 0, i64 4
  store ptr %348, ptr %345, align 8, !tbaa !48
  %349 = getelementptr inbounds ptr, ptr %98, i64 3
  %350 = getelementptr inbounds [8 x [2 x [5 x i32]]], ptr %13, i64 0, i64 5
  %351 = getelementptr inbounds [2 x [5 x i32]], ptr %350, i64 0, i64 1
  %352 = getelementptr inbounds [5 x i32], ptr %351, i64 0, i64 4
  store ptr %352, ptr %349, align 8, !tbaa !48
  %353 = getelementptr inbounds ptr, ptr %98, i64 4
  %354 = getelementptr inbounds [8 x [2 x [5 x i32]]], ptr %13, i64 0, i64 5
  %355 = getelementptr inbounds [2 x [5 x i32]], ptr %354, i64 0, i64 1
  %356 = getelementptr inbounds [5 x i32], ptr %355, i64 0, i64 4
  store ptr %356, ptr %353, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %99) #6
  store i64 -4297900768125755657, ptr %99, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %100) #6
  store ptr @g_618, ptr %100, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %101) #6
  store ptr %100, ptr %101, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %102) #6
  store ptr %101, ptr %102, align 8, !tbaa !75
  call void @llvm.lifetime.start.p0(ptr %103) #6
  call void @llvm.lifetime.start.p0(ptr %104) #6
  store ptr %43, ptr %104, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %105) #6
  call void @llvm.lifetime.start.p0(ptr %106) #6
  call void @llvm.lifetime.start.p0(ptr %107) #6
  store i32 0, ptr %105, align 4, !tbaa !9
  br label %357

357:                                              ; preds = %364, %337
  %358 = load i32, ptr %105, align 4, !tbaa !9
  %359 = icmp slt i32 %358, 3
  br i1 %359, label %360, label %367

360:                                              ; preds = %357
  %361 = load i32, ptr %105, align 4, !tbaa !9
  %362 = sext i32 %361 to i64
  %363 = getelementptr inbounds [3 x i64], ptr %103, i64 0, i64 %362
  store i64 5, ptr %363, align 8, !tbaa !17
  br label %364

364:                                              ; preds = %360
  %365 = load i32, ptr %105, align 4, !tbaa !9
  %366 = add nsw i32 %365, 1
  store i32 %366, ptr %105, align 4, !tbaa !9
  br label %357, !llvm.loop !85

367:                                              ; preds = %357
  %368 = load i16, ptr %38, align 2, !tbaa !24
  %369 = add i16 %368, 1
  store i16 %369, ptr %38, align 2, !tbaa !24
  store i16 0, ptr %38, align 2, !tbaa !24
  br label %370

370:                                              ; preds = %684, %367
  %371 = load i16, ptr %38, align 2, !tbaa !24
  %372 = zext i16 %371 to i32
  %373 = icmp sle i32 %372, 2
  br i1 %373, label %374, label %689

374:                                              ; preds = %370
  call void @llvm.lifetime.start.p0(ptr %108) #6
  store i64 -1, ptr %108, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %109) #6
  call void @llvm.lifetime.start.p0(ptr %110) #6
  store i32 -1060807594, ptr %110, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %111) #6
  store i32 -1, ptr %111, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %112) #6
  call void @llvm.lifetime.start.p0(ptr %113) #6
  store i32 0, ptr %112, align 4, !tbaa !9
  br label %375

375:                                              ; preds = %393, %374
  %376 = load i32, ptr %112, align 4, !tbaa !9
  %377 = icmp slt i32 %376, 6
  br i1 %377, label %378, label %396

378:                                              ; preds = %375
  store i32 0, ptr %113, align 4, !tbaa !9
  br label %379

379:                                              ; preds = %389, %378
  %380 = load i32, ptr %113, align 4, !tbaa !9
  %381 = icmp slt i32 %380, 1
  br i1 %381, label %382, label %392

382:                                              ; preds = %379
  %383 = load i32, ptr %112, align 4, !tbaa !9
  %384 = sext i32 %383 to i64
  %385 = getelementptr inbounds [6 x [1 x i32]], ptr %109, i64 0, i64 %384
  %386 = load i32, ptr %113, align 4, !tbaa !9
  %387 = sext i32 %386 to i64
  %388 = getelementptr inbounds [1 x i32], ptr %385, i64 0, i64 %387
  store i32 -253182703, ptr %388, align 4, !tbaa !9
  br label %389

389:                                              ; preds = %382
  %390 = load i32, ptr %113, align 4, !tbaa !9
  %391 = add nsw i32 %390, 1
  store i32 %391, ptr %113, align 4, !tbaa !9
  br label %379, !llvm.loop !86

392:                                              ; preds = %379
  br label %393

393:                                              ; preds = %392
  %394 = load i32, ptr %112, align 4, !tbaa !9
  %395 = add nsw i32 %394, 1
  store i32 %395, ptr %112, align 4, !tbaa !9
  br label %375, !llvm.loop !87

396:                                              ; preds = %375
  store i64 2, ptr %99, align 8, !tbaa !17
  br label %397

397:                                              ; preds = %430, %396
  %398 = load i64, ptr %99, align 8, !tbaa !17
  %399 = icmp sge i64 %398, 0
  br i1 %399, label %400, label %433

400:                                              ; preds = %397
  call void @llvm.lifetime.start.p0(ptr %114) #6
  call void @llvm.lifetime.start.p0(ptr %115) #6
  store i32 -9, ptr %115, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %116) #6
  store i32 0, ptr %116, align 4, !tbaa !9
  br label %401

401:                                              ; preds = %408, %400
  %402 = load i32, ptr %116, align 4, !tbaa !9
  %403 = icmp slt i32 %402, 5
  br i1 %403, label %404, label %411

404:                                              ; preds = %401
  %405 = load i32, ptr %116, align 4, !tbaa !9
  %406 = sext i32 %405 to i64
  %407 = getelementptr inbounds [5 x ptr], ptr %114, i64 0, i64 %406
  store ptr @g_724, ptr %407, align 8, !tbaa !88
  br label %408

408:                                              ; preds = %404
  %409 = load i32, ptr %116, align 4, !tbaa !9
  %410 = add nsw i32 %409, 1
  store i32 %410, ptr %116, align 4, !tbaa !9
  br label %401, !llvm.loop !90

411:                                              ; preds = %401
  %412 = load volatile ptr, ptr @g_2161, align 8, !tbaa !48
  %413 = load i32, ptr %412, align 4, !tbaa !9
  %414 = getelementptr inbounds [5 x ptr], ptr %114, i64 0, i64 1
  %415 = load ptr, ptr %414, align 8, !tbaa !88
  %416 = icmp eq ptr null, %415
  %417 = zext i1 %416 to i32
  %418 = trunc i32 %417 to i16
  %419 = call zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %418, i16 noundef zeroext 4)
  %420 = zext i16 %419 to i32
  %421 = and i32 %413, %420
  %422 = load i16, ptr %9, align 2, !tbaa !24
  %423 = zext i16 %422 to i32
  %424 = and i32 %421, %423
  %425 = icmp ne i32 %424, 0
  br i1 %425, label %427, label %426

426:                                              ; preds = %411
  br label %427

427:                                              ; preds = %426, %411
  %428 = phi i1 [ true, %411 ], [ true, %426 ]
  %429 = zext i1 %428 to i32
  store i32 %429, ptr %115, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %116) #6
  call void @llvm.lifetime.end.p0(ptr %115) #6
  call void @llvm.lifetime.end.p0(ptr %114) #6
  br label %430

430:                                              ; preds = %427
  %431 = load i64, ptr %99, align 8, !tbaa !17
  %432 = sub nsw i64 %431, 1
  store i64 %432, ptr %99, align 8, !tbaa !17
  br label %397, !llvm.loop !91

433:                                              ; preds = %397
  %434 = load i16, ptr %8, align 2, !tbaa !24
  %435 = sext i16 %434 to i64
  %436 = and i64 %435, 45
  %437 = load i64, ptr %108, align 8, !tbaa !17
  %438 = xor i64 %437, -1131366403533841699
  %439 = icmp uge i64 %436, %438
  %440 = zext i1 %439 to i32
  %441 = load i32, ptr %12, align 4, !tbaa !9
  %442 = sext i32 %441 to i64
  %443 = icmp slt i64 1708118632421692324, %442
  %444 = zext i1 %443 to i32
  %445 = load i16, ptr %11, align 2, !tbaa !24
  %446 = zext i16 %445 to i32
  %447 = or i32 %444, %446
  %448 = sext i32 %447 to i64
  %449 = load i64, ptr %108, align 8, !tbaa !17
  %450 = or i64 %448, %449
  %451 = icmp ne i64 %450, 0
  br i1 %451, label %452, label %465

452:                                              ; preds = %433
  store i8 4, ptr @g_51, align 4, !tbaa !16
  br label %453

453:                                              ; preds = %459, %452
  %454 = load i8, ptr @g_51, align 4, !tbaa !16
  %455 = sext i8 %454 to i32
  %456 = icmp sge i32 %455, 0
  br i1 %456, label %457, label %464

457:                                              ; preds = %453
  %458 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 1, ptr %458, align 4, !tbaa !9
  br label %459

459:                                              ; preds = %457
  %460 = load i8, ptr @g_51, align 4, !tbaa !16
  %461 = sext i8 %460 to i32
  %462 = sub nsw i32 %461, 1
  %463 = trunc i32 %462 to i8
  store i8 %463, ptr @g_51, align 4, !tbaa !16
  br label %453, !llvm.loop !92

464:                                              ; preds = %453
  br label %561

465:                                              ; preds = %433
  call void @llvm.lifetime.start.p0(ptr %117) #6
  store i32 -4, ptr %117, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %118) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_925, i64 16), ptr %118, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %119) #6
  store ptr %118, ptr %119, align 8, !tbaa !75
  call void @llvm.lifetime.start.p0(ptr %120) #6
  store ptr %119, ptr %120, align 8, !tbaa !93
  call void @llvm.lifetime.start.p0(ptr %121) #6
  store i32 1, ptr %121, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %122) #6
  store i32 1453222425, ptr %122, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %123) #6
  store i32 1667582341, ptr %123, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %124) #6
  store i32 1, ptr %124, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %125) #6
  store i32 1, ptr %125, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %126) #6
  store i32 0, ptr %126, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %127) #6
  store i32 -1913017063, ptr %127, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %128) #6
  store i32 1, ptr %128, align 4, !tbaa !9
  %466 = load i64, ptr %14, align 8, !tbaa !17
  %467 = icmp ne i64 %466, 0
  br i1 %467, label %468, label %469

468:                                              ; preds = %465
  store i32 30, ptr %93, align 4
  br label %558

469:                                              ; preds = %465
  store i32 1, ptr @g_38, align 4, !tbaa !9
  br label %470

470:                                              ; preds = %484, %469
  %471 = load i32, ptr @g_38, align 4, !tbaa !9
  %472 = icmp sle i32 %471, 4
  br i1 %472, label %473, label %487

473:                                              ; preds = %470
  call void @llvm.lifetime.start.p0(ptr %129) #6
  store i8 -119, ptr %129, align 1, !tbaa !16
  %474 = load ptr, ptr %15, align 8, !tbaa !58
  %475 = load volatile ptr, ptr @g_2572, align 8, !tbaa !95
  store ptr %474, ptr %475, align 8, !tbaa !58
  %476 = load i16, ptr %9, align 2, !tbaa !24
  %477 = icmp ne i16 %476, 0
  br i1 %477, label %478, label %479

478:                                              ; preds = %473
  store i32 50, ptr %93, align 4
  br label %482

479:                                              ; preds = %473
  %480 = load i8, ptr %129, align 1, !tbaa !16
  %481 = sext i8 %480 to i16
  store i16 %481, ptr %6, align 2
  store i32 1, ptr %93, align 4
  br label %482

482:                                              ; preds = %479, %478
  call void @llvm.lifetime.end.p0(ptr %129) #6
  %483 = load i32, ptr %93, align 4
  switch i32 %483, label %558 [
    i32 50, label %484
  ]

484:                                              ; preds = %482
  %485 = load i32, ptr @g_38, align 4, !tbaa !9
  %486 = add nsw i32 %485, 1
  store i32 %486, ptr @g_38, align 4, !tbaa !9
  br label %470, !llvm.loop !97

487:                                              ; preds = %470
  %488 = load i32, ptr %117, align 4, !tbaa !9
  %489 = add i32 %488, -1
  store i32 %489, ptr %117, align 4, !tbaa !9
  %490 = load ptr, ptr %119, align 8, !tbaa !75
  %491 = load ptr, ptr %120, align 8, !tbaa !93
  store ptr %490, ptr %491, align 8, !tbaa !75
  %492 = load ptr, ptr %102, align 8, !tbaa !75
  %493 = icmp eq ptr %490, %492
  %494 = zext i1 %493 to i32
  %495 = load i16, ptr %8, align 2, !tbaa !24
  %496 = sext i16 %495 to i32
  %497 = icmp sge i32 %494, %496
  %498 = zext i1 %497 to i32
  %499 = load ptr, ptr @g_2551, align 8, !tbaa !48
  %500 = load i32, ptr %499, align 4, !tbaa !9
  %501 = xor i32 %500, %498
  store i32 %501, ptr %499, align 4, !tbaa !9
  %502 = load i16, ptr %8, align 2, !tbaa !24
  %503 = sext i16 %502 to i32
  %504 = xor i32 %489, %503
  %505 = getelementptr inbounds [3 x i64], ptr %103, i64 0, i64 0
  %506 = load i64, ptr %505, align 16, !tbaa !17
  %507 = icmp ne i64 %506, 0
  br i1 %507, label %508, label %535

508:                                              ; preds = %487
  call void @llvm.lifetime.start.p0(ptr %130) #6
  call void @llvm.lifetime.start.p0(ptr %131) #6
  %509 = load i8, ptr %10, align 1, !tbaa !16
  %510 = sext i8 %509 to i32
  %511 = add nsw i32 %510, 4
  %512 = sext i32 %511 to i64
  %513 = getelementptr inbounds [9 x [5 x i64]], ptr @g_79, i64 0, i64 %512
  %514 = load i16, ptr %38, align 2, !tbaa !24
  %515 = zext i16 %514 to i32
  %516 = add nsw i32 %515, 1
  %517 = sext i32 %516 to i64
  %518 = getelementptr inbounds [5 x i64], ptr %513, i64 0, i64 %517
  store i64 8, ptr %518, align 8, !tbaa !17
  %519 = load i16, ptr %8, align 2, !tbaa !24
  %520 = sext i16 %519 to i64
  %521 = icmp ne i64 %520, -1
  %522 = zext i1 %521 to i32
  %523 = load i32, ptr %117, align 4, !tbaa !9
  %524 = xor i32 %522, %523
  %525 = load i16, ptr %9, align 2, !tbaa !24
  %526 = zext i16 %525 to i32
  %527 = xor i32 %524, %526
  %528 = icmp eq i32 0, %527
  %529 = zext i1 %528 to i32
  %530 = sext i32 %529 to i64
  %531 = icmp ne i64 %530, 21124
  %532 = zext i1 %531 to i32
  %533 = load i16, ptr %9, align 2, !tbaa !24
  %534 = zext i16 %533 to i32
  store i32 %534, ptr %36, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %131) #6
  call void @llvm.lifetime.end.p0(ptr %130) #6
  br label %557

535:                                              ; preds = %487
  call void @llvm.lifetime.start.p0(ptr %132) #6
  store i16 10758, ptr %132, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %133) #6
  call void @llvm.lifetime.start.p0(ptr %134) #6
  store i32 0, ptr %134, align 4, !tbaa !9
  br label %536

536:                                              ; preds = %543, %535
  %537 = load i32, ptr %134, align 4, !tbaa !9
  %538 = icmp slt i32 %537, 10
  br i1 %538, label %539, label %546

539:                                              ; preds = %536
  %540 = load i32, ptr %134, align 4, !tbaa !9
  %541 = sext i32 %540 to i64
  %542 = getelementptr inbounds [10 x i32], ptr %133, i64 0, i64 %541
  store i32 839094678, ptr %542, align 4, !tbaa !9
  br label %543

543:                                              ; preds = %539
  %544 = load i32, ptr %134, align 4, !tbaa !9
  %545 = add nsw i32 %544, 1
  store i32 %545, ptr %134, align 4, !tbaa !9
  br label %536, !llvm.loop !98

546:                                              ; preds = %536
  %547 = load ptr, ptr @g_1146, align 8, !tbaa !56
  %548 = load i16, ptr %547, align 2, !tbaa !24
  %549 = load i32, ptr @g_2585, align 4, !tbaa !9
  store i32 %549, ptr %121, align 4, !tbaa !9
  %550 = load volatile ptr, ptr @g_2587, align 8, !tbaa !48
  store i32 %549, ptr %550, align 4, !tbaa !9
  %551 = load i16, ptr %9, align 2, !tbaa !24
  %552 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %553 = load ptr, ptr %552, align 8, !tbaa !56
  store i16 %551, ptr %553, align 2, !tbaa !24
  %554 = getelementptr inbounds [9 x i8], ptr %16, i64 0, i64 5
  %555 = load i8, ptr %554, align 1, !tbaa !16
  %556 = add i8 %555, -1
  store i8 %556, ptr %554, align 1, !tbaa !16
  call void @llvm.lifetime.end.p0(ptr %134) #6
  call void @llvm.lifetime.end.p0(ptr %133) #6
  call void @llvm.lifetime.end.p0(ptr %132) #6
  br label %557

557:                                              ; preds = %546, %508
  store i32 0, ptr %93, align 4
  br label %558

558:                                              ; preds = %557, %482, %468
  call void @llvm.lifetime.end.p0(ptr %128) #6
  call void @llvm.lifetime.end.p0(ptr %127) #6
  call void @llvm.lifetime.end.p0(ptr %126) #6
  call void @llvm.lifetime.end.p0(ptr %125) #6
  call void @llvm.lifetime.end.p0(ptr %124) #6
  call void @llvm.lifetime.end.p0(ptr %123) #6
  call void @llvm.lifetime.end.p0(ptr %122) #6
  call void @llvm.lifetime.end.p0(ptr %121) #6
  call void @llvm.lifetime.end.p0(ptr %120) #6
  call void @llvm.lifetime.end.p0(ptr %119) #6
  call void @llvm.lifetime.end.p0(ptr %118) #6
  call void @llvm.lifetime.end.p0(ptr %117) #6
  %559 = load i32, ptr %93, align 4
  switch i32 %559, label %681 [
    i32 0, label %560
  ]

560:                                              ; preds = %558
  br label %561

561:                                              ; preds = %560, %464
  store i32 3, ptr %32, align 4, !tbaa !9
  br label %562

562:                                              ; preds = %677, %561
  %563 = load i32, ptr %32, align 4, !tbaa !9
  %564 = icmp sge i32 %563, 0
  br i1 %564, label %565, label %680

565:                                              ; preds = %562
  call void @llvm.lifetime.start.p0(ptr %135) #6
  store i32 1722603707, ptr %135, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %136) #6
  store i32 557556051, ptr %136, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %137) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %137, ptr align 16 @__const.func_2.l_2625, i64 392, i1 false)
  call void @llvm.lifetime.start.p0(ptr %138) #6
  call void @llvm.lifetime.start.p0(ptr %139) #6
  call void @llvm.lifetime.start.p0(ptr %140) #6
  %566 = load i16, ptr %7, align 2, !tbaa !24
  %567 = zext i16 %566 to i32
  %568 = icmp eq i32 %567, 0
  %569 = zext i1 %568 to i32
  %570 = trunc i32 %569 to i16
  %571 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %570, i32 noundef 14)
  %572 = zext i16 %571 to i32
  %573 = load ptr, ptr @g_2551, align 8, !tbaa !48
  store i32 %572, ptr %573, align 4, !tbaa !9
  %574 = sext i32 %572 to i64
  %575 = icmp sle i64 %574, 3020028308
  %576 = zext i1 %575 to i32
  %577 = load volatile i32, ptr @g_2608, align 4, !tbaa !9
  %578 = icmp ne i32 %576, %577
  br i1 %578, label %579, label %664

579:                                              ; preds = %565
  call void @llvm.lifetime.start.p0(ptr %141) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_107, i64 4), ptr %141, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %142) #6
  call void @llvm.lifetime.start.p0(ptr %143) #6
  store i32 569392622, ptr %143, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %144) #6
  store i32 0, ptr %144, align 4, !tbaa !9
  br label %580

580:                                              ; preds = %587, %579
  %581 = load i32, ptr %144, align 4, !tbaa !9
  %582 = icmp slt i32 %581, 3
  br i1 %582, label %583, label %590

583:                                              ; preds = %580
  %584 = load i32, ptr %144, align 4, !tbaa !9
  %585 = sext i32 %584 to i64
  %586 = getelementptr inbounds [3 x ptr], ptr %142, i64 0, i64 %585
  store ptr @g_2196, ptr %586, align 8, !tbaa !48
  br label %587

587:                                              ; preds = %583
  %588 = load i32, ptr %144, align 4, !tbaa !9
  %589 = add nsw i32 %588, 1
  store i32 %589, ptr %144, align 4, !tbaa !9
  br label %580, !llvm.loop !99

590:                                              ; preds = %580
  %591 = load i16, ptr %9, align 2, !tbaa !24
  %592 = zext i16 %591 to i32
  %593 = load i8, ptr %10, align 1, !tbaa !16
  %594 = load ptr, ptr %44, align 8, !tbaa !73
  %595 = load ptr, ptr %104, align 8, !tbaa !73
  %596 = icmp eq ptr %594, %595
  %597 = zext i1 %596 to i32
  %598 = load i16, ptr %11, align 2, !tbaa !24
  %599 = zext i16 %598 to i32
  %600 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %597, i32 noundef %599)
  %601 = load ptr, ptr %141, align 8, !tbaa !48
  store i32 %600, ptr %601, align 4, !tbaa !9
  %602 = trunc i32 %600 to i8
  %603 = load i16, ptr %9, align 2, !tbaa !24
  %604 = zext i16 %603 to i32
  %605 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %602, i32 noundef %604)
  %606 = sext i8 %605 to i64
  %607 = or i64 %606, 64688
  %608 = load i32, ptr %135, align 4, !tbaa !9
  %609 = zext i32 %608 to i64
  %610 = or i64 %607, %609
  %611 = getelementptr inbounds [9 x i8], ptr %16, i64 0, i64 5
  %612 = load i8, ptr %611, align 1, !tbaa !16
  %613 = zext i8 %612 to i64
  %614 = icmp eq i64 %610, %613
  %615 = zext i1 %614 to i32
  store i32 372289956, ptr %111, align 4, !tbaa !9
  %616 = getelementptr inbounds [6 x [1 x i32]], ptr %109, i64 0, i64 0
  %617 = getelementptr inbounds [1 x i32], ptr %616, i64 0, i64 0
  %618 = load i32, ptr %617, align 16, !tbaa !9
  %619 = icmp ne i32 1, %618
  %620 = zext i1 %619 to i32
  %621 = load i32, ptr %136, align 4, !tbaa !9
  %622 = sext i32 %621 to i64
  %623 = xor i64 %622, -1375989208542813342
  %624 = trunc i64 %623 to i32
  store i32 %624, ptr %136, align 4, !tbaa !9
  %625 = getelementptr inbounds [8 x [2 x [5 x i32]]], ptr %13, i64 0, i64 4
  %626 = getelementptr inbounds [2 x [5 x i32]], ptr %625, i64 0, i64 0
  %627 = getelementptr inbounds [5 x i32], ptr %626, i64 0, i64 1
  %628 = load i32, ptr %627, align 4, !tbaa !9
  %629 = xor i32 %624, %628
  %630 = getelementptr inbounds [2 x [7 x [7 x i32]]], ptr %137, i64 0, i64 0
  %631 = getelementptr inbounds [7 x [7 x i32]], ptr %630, i64 0, i64 1
  %632 = getelementptr inbounds [7 x i32], ptr %631, i64 0, i64 2
  store i32 %629, ptr %632, align 4, !tbaa !9
  %633 = call i32 @safe_add_func_int32_t_s_s(i32 noundef %592, i32 noundef %629)
  %634 = sext i32 %633 to i64
  %635 = load i16, ptr %11, align 2, !tbaa !24
  %636 = zext i16 %635 to i64
  %637 = call i64 @safe_div_func_uint64_t_u_u(i64 noundef %634, i64 noundef %636)
  %638 = and i64 %637, 93
  %639 = load i16, ptr %9, align 2, !tbaa !24
  %640 = zext i16 %639 to i64
  %641 = icmp uge i64 %638, %640
  %642 = zext i1 %641 to i32
  %643 = sext i32 %642 to i64
  %644 = icmp ugt i64 %643, 65531
  %645 = zext i1 %644 to i32
  %646 = load ptr, ptr @g_715, align 8, !tbaa !48
  %647 = load volatile i32, ptr %646, align 4, !tbaa !9
  %648 = xor i32 %647, %645
  store volatile i32 %648, ptr %646, align 4, !tbaa !9
  %649 = load i32, ptr %12, align 4, !tbaa !9
  %650 = icmp ne i32 %649, 0
  br i1 %650, label %651, label %652

651:                                              ; preds = %590
  store i32 54, ptr %93, align 4
  br label %663

652:                                              ; preds = %590
  %653 = load i64, ptr %108, align 8, !tbaa !17
  %654 = icmp ne i64 %653, 0
  br i1 %654, label %655, label %656

655:                                              ; preds = %652
  store i32 11, ptr %93, align 4
  br label %663

656:                                              ; preds = %652
  %657 = load i32, ptr %143, align 4, !tbaa !9
  %658 = icmp ne i32 %657, 0
  br i1 %658, label %659, label %660

659:                                              ; preds = %656
  store i32 56, ptr %93, align 4
  br label %663

660:                                              ; preds = %656
  %661 = load i64, ptr %108, align 8, !tbaa !17
  %662 = trunc i64 %661 to i16
  store i16 %662, ptr %6, align 2
  store i32 1, ptr %93, align 4
  br label %663

663:                                              ; preds = %660, %659, %655, %651
  call void @llvm.lifetime.end.p0(ptr %144) #6
  call void @llvm.lifetime.end.p0(ptr %143) #6
  call void @llvm.lifetime.end.p0(ptr %142) #6
  call void @llvm.lifetime.end.p0(ptr %141) #6
  br label %674

664:                                              ; preds = %565
  call void @llvm.lifetime.start.p0(ptr %145) #6
  store ptr @g_1549, ptr %145, align 8, !tbaa !93
  call void @llvm.lifetime.start.p0(ptr %146) #6
  store ptr %145, ptr %146, align 8, !tbaa !100
  %665 = getelementptr inbounds ptr, ptr %146, i64 1
  store ptr %145, ptr %665, align 8, !tbaa !100
  %666 = getelementptr inbounds ptr, ptr %146, i64 2
  store ptr %145, ptr %666, align 8, !tbaa !100
  %667 = getelementptr inbounds ptr, ptr %146, i64 3
  store ptr %145, ptr %667, align 8, !tbaa !100
  %668 = getelementptr inbounds ptr, ptr %146, i64 4
  store ptr %145, ptr %668, align 8, !tbaa !100
  %669 = getelementptr inbounds ptr, ptr %146, i64 5
  store ptr %145, ptr %669, align 8, !tbaa !100
  %670 = getelementptr inbounds ptr, ptr %146, i64 6
  store ptr %145, ptr %670, align 8, !tbaa !100
  %671 = getelementptr inbounds ptr, ptr %146, i64 7
  store ptr %145, ptr %671, align 8, !tbaa !100
  %672 = getelementptr inbounds ptr, ptr %146, i64 8
  store ptr %145, ptr %672, align 8, !tbaa !100
  call void @llvm.lifetime.start.p0(ptr %147) #6
  store volatile ptr @g_1549, ptr @g_1553, align 8, !tbaa !93
  call void @llvm.lifetime.end.p0(ptr %147) #6
  call void @llvm.lifetime.end.p0(ptr %146) #6
  call void @llvm.lifetime.end.p0(ptr %145) #6
  br label %673

673:                                              ; preds = %664
  store i32 0, ptr %93, align 4
  br label %674

674:                                              ; preds = %673, %663
  call void @llvm.lifetime.end.p0(ptr %140) #6
  call void @llvm.lifetime.end.p0(ptr %139) #6
  call void @llvm.lifetime.end.p0(ptr %138) #6
  call void @llvm.lifetime.end.p0(ptr %137) #6
  call void @llvm.lifetime.end.p0(ptr %136) #6
  call void @llvm.lifetime.end.p0(ptr %135) #6
  %675 = load i32, ptr %93, align 4
  switch i32 %675, label %681 [
    i32 0, label %676
    i32 54, label %680
    i32 56, label %677
  ]

676:                                              ; preds = %674
  br label %677

677:                                              ; preds = %676, %674
  %678 = load i32, ptr %32, align 4, !tbaa !9
  %679 = sub nsw i32 %678, 1
  store i32 %679, ptr %32, align 4, !tbaa !9
  br label %562, !llvm.loop !103

680:                                              ; preds = %674, %562
  store i32 0, ptr %93, align 4
  br label %681

681:                                              ; preds = %680, %674, %558
  call void @llvm.lifetime.end.p0(ptr %113) #6
  call void @llvm.lifetime.end.p0(ptr %112) #6
  call void @llvm.lifetime.end.p0(ptr %111) #6
  call void @llvm.lifetime.end.p0(ptr %110) #6
  call void @llvm.lifetime.end.p0(ptr %109) #6
  call void @llvm.lifetime.end.p0(ptr %108) #6
  %682 = load i32, ptr %93, align 4
  switch i32 %682, label %829 [
    i32 0, label %683
    i32 30, label %689
  ]

683:                                              ; preds = %681
  br label %684

684:                                              ; preds = %683
  %685 = load i16, ptr %38, align 2, !tbaa !24
  %686 = zext i16 %685 to i32
  %687 = add nsw i32 %686, 1
  %688 = trunc i32 %687 to i16
  store i16 %688, ptr %38, align 2, !tbaa !24
  br label %370, !llvm.loop !104

689:                                              ; preds = %681, %370
  %690 = load i16, ptr %8, align 2, !tbaa !24
  %691 = icmp ne i16 %690, 0
  br i1 %691, label %692, label %822

692:                                              ; preds = %689
  call void @llvm.lifetime.start.p0(ptr %148) #6
  store i16 28198, ptr %148, align 2, !tbaa !24
  %693 = load ptr, ptr @g_338, align 8, !tbaa !68
  %694 = load ptr, ptr %693, align 8, !tbaa !64
  %695 = load ptr, ptr %694, align 8, !tbaa !56
  %696 = load i16, ptr %695, align 2, !tbaa !24
  %697 = call ptr @func_83(i16 noundef signext %696)
  %698 = load volatile ptr, ptr @g_2630, align 8, !tbaa !58
  store ptr %697, ptr %698, align 8, !tbaa !48
  %699 = load i16, ptr %9, align 2, !tbaa !24
  %700 = zext i16 %699 to i32
  %701 = load i16, ptr getelementptr (i8, ptr @g_2183, i64 10), align 2, !tbaa !24
  %702 = zext i16 %701 to i32
  %703 = and i32 %702, %700
  %704 = trunc i32 %703 to i16
  store i16 %704, ptr getelementptr (i8, ptr @g_2183, i64 10), align 2, !tbaa !24
  %705 = load ptr, ptr @g_338, align 8, !tbaa !68
  %706 = load ptr, ptr %705, align 8, !tbaa !64
  %707 = load ptr, ptr %706, align 8, !tbaa !56
  %708 = load i16, ptr %707, align 2, !tbaa !24
  %709 = sext i16 %708 to i32
  %710 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext 1, i32 noundef %709)
  %711 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext 8, i16 noundef zeroext %710)
  %712 = trunc i16 %711 to i8
  %713 = call zeroext i8 @safe_div_func_uint8_t_u_u(i8 noundef zeroext %712, i8 noundef zeroext 6)
  %714 = zext i8 %713 to i32
  %715 = icmp ne i32 %714, 0
  br i1 %715, label %720, label %716

716:                                              ; preds = %692
  %717 = load i16, ptr %8, align 2, !tbaa !24
  %718 = sext i16 %717 to i32
  %719 = icmp ne i32 %718, 0
  br label %720

720:                                              ; preds = %716, %692
  %721 = phi i1 [ true, %692 ], [ %719, %716 ]
  %722 = zext i1 %721 to i32
  %723 = load ptr, ptr %94, align 8, !tbaa !48
  store i32 %722, ptr %723, align 4, !tbaa !9
  store i32 0, ptr @g_2585, align 4, !tbaa !9
  br label %724

724:                                              ; preds = %818, %720
  %725 = load i32, ptr @g_2585, align 4, !tbaa !9
  %726 = icmp ule i32 %725, 4
  br i1 %726, label %727, label %821

727:                                              ; preds = %724
  call void @llvm.lifetime.start.p0(ptr %149) #6
  store ptr %18, ptr %149, align 8, !tbaa !105
  call void @llvm.lifetime.start.p0(ptr %150) #6
  store ptr @g_2643, ptr %150, align 8, !tbaa !82
  call void @llvm.lifetime.start.p0(ptr %151) #6
  call void @llvm.lifetime.start.p0(ptr %152) #6
  store i32 0, ptr %152, align 4, !tbaa !9
  br label %728

728:                                              ; preds = %735, %727
  %729 = load i32, ptr %152, align 4, !tbaa !9
  %730 = icmp slt i32 %729, 8
  br i1 %730, label %731, label %738

731:                                              ; preds = %728
  %732 = load i32, ptr %152, align 4, !tbaa !9
  %733 = sext i32 %732 to i64
  %734 = getelementptr inbounds [8 x i32], ptr %151, i64 0, i64 %733
  store i32 2, ptr %734, align 4, !tbaa !9
  br label %735

735:                                              ; preds = %731
  %736 = load i32, ptr %152, align 4, !tbaa !9
  %737 = add nsw i32 %736, 1
  store i32 %737, ptr %152, align 4, !tbaa !9
  br label %728, !llvm.loop !107

738:                                              ; preds = %728
  store i16 1, ptr @g_306, align 2, !tbaa !24
  br label %739

739:                                              ; preds = %748, %738
  %740 = load i16, ptr @g_306, align 2, !tbaa !24
  %741 = sext i16 %740 to i32
  %742 = icmp sle i32 %741, 4
  br i1 %742, label %743, label %753

743:                                              ; preds = %739
  %744 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr null, ptr %744, align 8, !tbaa !48
  %745 = load i16, ptr %7, align 2, !tbaa !24
  %746 = load ptr, ptr @g_2181, align 8, !tbaa !64
  %747 = load ptr, ptr %746, align 8, !tbaa !56
  store i16 %745, ptr %747, align 2, !tbaa !24
  br label %748

748:                                              ; preds = %743
  %749 = load i16, ptr @g_306, align 2, !tbaa !24
  %750 = sext i16 %749 to i32
  %751 = add nsw i32 %750, 1
  %752 = trunc i32 %751 to i16
  store i16 %752, ptr @g_306, align 2, !tbaa !24
  br label %739, !llvm.loop !108

753:                                              ; preds = %739
  %754 = load ptr, ptr %18, align 8, !tbaa !60
  %755 = load ptr, ptr %149, align 8, !tbaa !105
  store ptr %754, ptr %755, align 8, !tbaa !60
  %756 = load ptr, ptr %45, align 8, !tbaa !60
  %757 = icmp ne ptr %754, %756
  %758 = zext i1 %757 to i32
  %759 = load ptr, ptr @g_2551, align 8, !tbaa !48
  %760 = load i32, ptr %759, align 4, !tbaa !9
  %761 = or i32 %760, %758
  store i32 %761, ptr %759, align 4, !tbaa !9
  %762 = load i16, ptr %148, align 2, !tbaa !24
  %763 = icmp ne i16 %762, 0
  br i1 %763, label %764, label %789

764:                                              ; preds = %753
  call void @llvm.lifetime.start.p0(ptr %153) #6
  call void @llvm.lifetime.start.p0(ptr %154) #6
  store i32 1616484232, ptr %154, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %155) #6
  store i32 0, ptr %155, align 4, !tbaa !9
  br label %765

765:                                              ; preds = %772, %764
  %766 = load i32, ptr %155, align 4, !tbaa !9
  %767 = icmp slt i32 %766, 2
  br i1 %767, label %768, label %775

768:                                              ; preds = %765
  %769 = load i32, ptr %155, align 4, !tbaa !9
  %770 = sext i32 %769 to i64
  %771 = getelementptr inbounds [2 x ptr], ptr %153, i64 0, i64 %770
  store ptr @g_2642, ptr %771, align 8, !tbaa !77
  br label %772

772:                                              ; preds = %768
  %773 = load i32, ptr %155, align 4, !tbaa !9
  %774 = add nsw i32 %773, 1
  store i32 %774, ptr %155, align 4, !tbaa !9
  br label %765, !llvm.loop !109

775:                                              ; preds = %765
  %776 = load ptr, ptr @g_2642, align 8, !tbaa !82
  store ptr %776, ptr @g_2642, align 8, !tbaa !82
  store ptr %776, ptr %150, align 8, !tbaa !82
  %777 = load volatile ptr, ptr @g_723, align 8, !tbaa !88
  %778 = load ptr, ptr %777, align 8, !tbaa !110
  %779 = load ptr, ptr @g_2443, align 8, !tbaa !82
  %780 = load volatile ptr, ptr %779, align 8, !tbaa !88
  store ptr %778, ptr %780, align 8, !tbaa !110
  %781 = load i32, ptr %154, align 4, !tbaa !9
  %782 = icmp ne i32 %781, 0
  br i1 %782, label %783, label %784

783:                                              ; preds = %775
  store i32 60, ptr %93, align 4
  br label %786

784:                                              ; preds = %775
  %785 = load ptr, ptr %22, align 8, !tbaa !66
  store ptr %785, ptr @g_2651, align 16, !tbaa !66
  store i32 0, ptr %93, align 4
  br label %786

786:                                              ; preds = %784, %783
  call void @llvm.lifetime.end.p0(ptr %155) #6
  call void @llvm.lifetime.end.p0(ptr %154) #6
  call void @llvm.lifetime.end.p0(ptr %153) #6
  %787 = load i32, ptr %93, align 4
  switch i32 %787, label %815 [
    i32 0, label %788
  ]

788:                                              ; preds = %786
  br label %814

789:                                              ; preds = %753
  call void @llvm.lifetime.start.p0(ptr %156) #6
  store i32 1, ptr %156, align 4, !tbaa !9
  %790 = load i8, ptr %10, align 1, !tbaa !16
  %791 = sext i8 %790 to i32
  %792 = trunc i32 %791 to i16
  %793 = load i16, ptr %11, align 2, !tbaa !24
  %794 = zext i16 %793 to i32
  %795 = or i32 1, %794
  %796 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %792, i32 noundef %795)
  %797 = sext i16 %796 to i32
  %798 = load ptr, ptr %94, align 8, !tbaa !48
  %799 = load i32, ptr %798, align 4, !tbaa !9
  %800 = xor i32 %799, %797
  store i32 %800, ptr %798, align 4, !tbaa !9
  %801 = load i32, ptr %156, align 4, !tbaa !9
  %802 = add i32 %801, 1
  store i32 %802, ptr %156, align 4, !tbaa !9
  %803 = load i8, ptr %10, align 1, !tbaa !16
  %804 = icmp ne i8 %803, 0
  br i1 %804, label %805, label %806

805:                                              ; preds = %789
  store i32 62, ptr %93, align 4
  br label %811

806:                                              ; preds = %789
  %807 = getelementptr inbounds [4 x [9 x %union.U0]], ptr %23, i64 0, i64 1
  %808 = getelementptr inbounds [9 x %union.U0], ptr %807, i64 0, i64 6
  %809 = load i16, ptr %8, align 2, !tbaa !24
  %810 = load ptr, ptr @g_2654, align 8, !tbaa !56
  store i16 %809, ptr %810, align 2, !tbaa !24
  store i32 0, ptr %93, align 4
  br label %811

811:                                              ; preds = %806, %805
  call void @llvm.lifetime.end.p0(ptr %156) #6
  %812 = load i32, ptr %93, align 4
  switch i32 %812, label %815 [
    i32 0, label %813
  ]

813:                                              ; preds = %811
  br label %814

814:                                              ; preds = %813, %788
  store i32 0, ptr %93, align 4
  br label %815

815:                                              ; preds = %814, %811, %786
  call void @llvm.lifetime.end.p0(ptr %152) #6
  call void @llvm.lifetime.end.p0(ptr %151) #6
  call void @llvm.lifetime.end.p0(ptr %150) #6
  call void @llvm.lifetime.end.p0(ptr %149) #6
  %816 = load i32, ptr %93, align 4
  switch i32 %816, label %1030 [
    i32 0, label %817
    i32 60, label %821
    i32 62, label %818
  ]

817:                                              ; preds = %815
  br label %818

818:                                              ; preds = %817, %815
  %819 = load i32, ptr @g_2585, align 4, !tbaa !9
  %820 = add i32 %819, 1
  store i32 %820, ptr @g_2585, align 4, !tbaa !9
  br label %724, !llvm.loop !112

821:                                              ; preds = %815, %724
  call void @llvm.lifetime.end.p0(ptr %148) #6
  br label %825

822:                                              ; preds = %689
  %823 = load i32, ptr %24, align 4, !tbaa !9
  %824 = trunc i32 %823 to i16
  store i16 %824, ptr %6, align 2
  store i32 1, ptr %93, align 4
  br label %829

825:                                              ; preds = %821
  %826 = getelementptr inbounds [10 x i8], ptr %46, i64 0, i64 5
  %827 = load i8, ptr %826, align 1, !tbaa !16
  %828 = add i8 %827, 1
  store i8 %828, ptr %826, align 1, !tbaa !16
  store i32 0, ptr %93, align 4
  br label %829

829:                                              ; preds = %825, %822, %681
  call void @llvm.lifetime.end.p0(ptr %107) #6
  call void @llvm.lifetime.end.p0(ptr %106) #6
  call void @llvm.lifetime.end.p0(ptr %105) #6
  call void @llvm.lifetime.end.p0(ptr %104) #6
  call void @llvm.lifetime.end.p0(ptr %103) #6
  call void @llvm.lifetime.end.p0(ptr %102) #6
  call void @llvm.lifetime.end.p0(ptr %101) #6
  call void @llvm.lifetime.end.p0(ptr %100) #6
  call void @llvm.lifetime.end.p0(ptr %99) #6
  call void @llvm.lifetime.end.p0(ptr %98) #6
  call void @llvm.lifetime.end.p0(ptr %97) #6
  call void @llvm.lifetime.end.p0(ptr %96) #6
  call void @llvm.lifetime.end.p0(ptr %95) #6
  call void @llvm.lifetime.end.p0(ptr %94) #6
  %830 = load i32, ptr %93, align 4
  switch i32 %830, label %1009 [
    i32 0, label %831
  ]

831:                                              ; preds = %829
  br label %832

832:                                              ; preds = %831
  %833 = load i16, ptr %7, align 2, !tbaa !24
  %834 = call ptr @func_83(i16 noundef signext %833)
  %835 = load ptr, ptr %47, align 8, !tbaa !58
  store ptr %834, ptr %835, align 8, !tbaa !48
  store i32 4, ptr %32, align 4, !tbaa !9
  br label %836

836:                                              ; preds = %1005, %832
  %837 = load i32, ptr %32, align 4, !tbaa !9
  %838 = icmp sge i32 %837, 1
  br i1 %838, label %839, label %1008

839:                                              ; preds = %836
  call void @llvm.lifetime.start.p0(ptr %157) #6
  call void @llvm.lifetime.start.p0(ptr %158) #6
  store i32 9, ptr %158, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %159) #6
  store i32 0, ptr %159, align 4, !tbaa !9
  br label %840

840:                                              ; preds = %848, %839
  %841 = load i32, ptr %159, align 4, !tbaa !9
  %842 = icmp slt i32 %841, 2
  br i1 %842, label %843, label %851

843:                                              ; preds = %840
  %844 = getelementptr inbounds [5 x ptr], ptr %20, i64 0, i64 2
  %845 = load i32, ptr %159, align 4, !tbaa !9
  %846 = sext i32 %845 to i64
  %847 = getelementptr inbounds [2 x ptr], ptr %157, i64 0, i64 %846
  store ptr %844, ptr %847, align 8, !tbaa !68
  br label %848

848:                                              ; preds = %843
  %849 = load i32, ptr %159, align 4, !tbaa !9
  %850 = add nsw i32 %849, 1
  store i32 %850, ptr %159, align 4, !tbaa !9
  br label %840, !llvm.loop !113

851:                                              ; preds = %840
  %852 = getelementptr inbounds [2 x ptr], ptr %157, i64 0, i64 0
  %853 = load ptr, ptr %852, align 16, !tbaa !68
  %854 = load ptr, ptr %26, align 8, !tbaa !64
  %855 = icmp ne ptr null, %854
  %856 = zext i1 %855 to i32
  %857 = call signext i8 @safe_rshift_func_int8_t_s_u(i8 noundef signext 97, i32 noundef 4)
  %858 = sext i8 %857 to i32
  %859 = icmp ne i32 %858, 0
  br i1 %859, label %860, label %864

860:                                              ; preds = %851
  %861 = load volatile ptr, ptr @g_1221, align 8, !tbaa !52
  %862 = load i64, ptr %861, align 8, !tbaa !17
  %863 = icmp ne i64 %862, 0
  br label %864

864:                                              ; preds = %860, %851
  %865 = phi i1 [ false, %851 ], [ %863, %860 ]
  %866 = zext i1 %865 to i32
  %867 = trunc i32 %866 to i16
  %868 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %869 = load ptr, ptr %868, align 8, !tbaa !64
  %870 = load ptr, ptr %869, align 8, !tbaa !56
  %871 = load i16, ptr %870, align 2, !tbaa !24
  %872 = call zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %867, i16 noundef zeroext %871)
  %873 = zext i16 %872 to i64
  %874 = icmp ne i64 1554176383, %873
  %875 = zext i1 %874 to i32
  %876 = trunc i32 %875 to i16
  %877 = load i16, ptr %8, align 2, !tbaa !24
  %878 = sext i16 %877 to i32
  %879 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %876, i32 noundef %878)
  %880 = trunc i16 %879 to i8
  %881 = load i16, ptr %9, align 2, !tbaa !24
  %882 = trunc i16 %881 to i8
  %883 = call signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext %880, i8 noundef signext %882)
  %884 = sext i8 %883 to i32
  %885 = load i32, ptr %158, align 4, !tbaa !9
  %886 = call i32 @safe_sub_func_int32_t_s_s(i32 noundef %884, i32 noundef %885)
  %887 = load i16, ptr %8, align 2, !tbaa !24
  %888 = getelementptr inbounds [2 x ptr], ptr %157, i64 0, i64 0
  %889 = load ptr, ptr %888, align 16, !tbaa !68
  %890 = icmp eq ptr %853, %889
  %891 = zext i1 %890 to i32
  %892 = load ptr, ptr @g_2551, align 8, !tbaa !48
  store i32 %891, ptr %892, align 4, !tbaa !9
  %893 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %894 = load i8, ptr %893, align 1, !tbaa !16
  %895 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %896 = load i8, ptr %895, align 1, !tbaa !16
  %897 = call signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext %894, i8 noundef signext %896)
  %898 = sext i8 %897 to i32
  %899 = load ptr, ptr @g_338, align 8, !tbaa !68
  %900 = load ptr, ptr %899, align 8, !tbaa !64
  %901 = load ptr, ptr %900, align 8, !tbaa !56
  %902 = load i16, ptr %901, align 2, !tbaa !24
  %903 = sext i16 %902 to i32
  %904 = icmp ne i32 %903, 0
  br i1 %904, label %906, label %905

905:                                              ; preds = %864
  br label %906

906:                                              ; preds = %905, %864
  %907 = phi i1 [ true, %864 ], [ true, %905 ]
  %908 = zext i1 %907 to i32
  %909 = load i16, ptr %8, align 2, !tbaa !24
  %910 = sext i16 %909 to i32
  %911 = icmp eq i32 %908, %910
  %912 = zext i1 %911 to i32
  %913 = icmp eq i32 %898, %912
  %914 = zext i1 %913 to i32
  %915 = trunc i32 %914 to i16
  %916 = load i32, ptr %158, align 4, !tbaa !9
  %917 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %915, i32 noundef %916)
  %918 = zext i16 %917 to i32
  %919 = load ptr, ptr @g_2551, align 8, !tbaa !48
  store i32 %918, ptr %919, align 4, !tbaa !9
  %920 = trunc i32 %918 to i8
  %921 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %922 = load i8, ptr %921, align 1, !tbaa !16
  %923 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %920, i8 noundef signext %922)
  %924 = sext i8 %923 to i32
  store i32 %924, ptr %158, align 4, !tbaa !9
  %925 = load ptr, ptr @g_715, align 8, !tbaa !48
  %926 = load volatile i32, ptr %925, align 4, !tbaa !9
  %927 = or i32 %926, %924
  store volatile i32 %927, ptr %925, align 4, !tbaa !9
  store i32 0, ptr @g_2585, align 4, !tbaa !9
  br label %928

928:                                              ; preds = %998, %906
  %929 = load i32, ptr @g_2585, align 4, !tbaa !9
  %930 = icmp ule i32 %929, 4
  br i1 %930, label %931, label %1001

931:                                              ; preds = %928
  store i8 0, ptr @g_1498, align 1, !tbaa !16
  br label %932

932:                                              ; preds = %988, %931
  %933 = load i8, ptr @g_1498, align 1, !tbaa !16
  %934 = sext i8 %933 to i32
  %935 = icmp sle i32 %934, 1
  br i1 %935, label %936, label %993

936:                                              ; preds = %932
  call void @llvm.lifetime.start.p0(ptr %160) #6
  %937 = load i8, ptr @g_1498, align 1, !tbaa !16
  %938 = sext i8 %937 to i64
  %939 = getelementptr inbounds [2 x i8], ptr @g_1459, i64 0, i64 %938
  %940 = load i8, ptr %939, align 1, !tbaa !16
  %941 = zext i8 %940 to i32
  %942 = load i8, ptr @g_1498, align 1, !tbaa !16
  %943 = sext i8 %942 to i64
  %944 = getelementptr inbounds [2 x i8], ptr @g_1459, i64 0, i64 %943
  %945 = load i8, ptr %944, align 1, !tbaa !16
  %946 = zext i8 %945 to i64
  %947 = icmp slt i64 %946, 2933820911
  %948 = zext i1 %947 to i32
  %949 = load i16, ptr %48, align 2, !tbaa !24
  %950 = sext i16 %949 to i32
  %951 = icmp sle i32 %948, %950
  %952 = zext i1 %951 to i32
  %953 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %952, i32 noundef 0)
  %954 = load i16, ptr %9, align 2, !tbaa !24
  %955 = zext i16 %954 to i32
  %956 = icmp ule i32 %953, %955
  %957 = zext i1 %956 to i32
  %958 = trunc i32 %957 to i16
  %959 = load i16, ptr %9, align 2, !tbaa !24
  %960 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %958, i16 noundef signext %959)
  %961 = sext i16 %960 to i32
  %962 = and i32 %941, %961
  %963 = load i32, ptr %158, align 4, !tbaa !9
  %964 = or i32 %963, %962
  store i32 %964, ptr %158, align 4, !tbaa !9
  %965 = load i8, ptr @g_1498, align 1, !tbaa !16
  %966 = sext i8 %965 to i64
  %967 = getelementptr inbounds [2 x i8], ptr @g_1459, i64 0, i64 %966
  %968 = load i8, ptr %967, align 1, !tbaa !16
  %969 = load i8, ptr @g_1498, align 1, !tbaa !16
  %970 = sext i8 %969 to i64
  %971 = getelementptr inbounds [2 x i8], ptr @g_1459, i64 0, i64 %970
  store i8 %968, ptr %971, align 1, !tbaa !16
  store i32 3, ptr %34, align 4, !tbaa !9
  br label %972

972:                                              ; preds = %977, %936
  %973 = load i32, ptr %34, align 4, !tbaa !9
  %974 = icmp sge i32 %973, 0
  br i1 %974, label %975, label %980

975:                                              ; preds = %972
  %976 = load i16, ptr %8, align 2, !tbaa !24
  store i16 %976, ptr %6, align 2
  store i32 1, ptr %93, align 4
  br label %985

977:                                              ; No predecessors!
  %978 = load i32, ptr %34, align 4, !tbaa !9
  %979 = sub nsw i32 %978, 1
  store i32 %979, ptr %34, align 4, !tbaa !9
  br label %972, !llvm.loop !114

980:                                              ; preds = %972
  %981 = load i16, ptr %9, align 2, !tbaa !24
  %982 = icmp ne i16 %981, 0
  br i1 %982, label %983, label %984

983:                                              ; preds = %980
  store i32 81, ptr %93, align 4
  br label %985

984:                                              ; preds = %980
  store i32 0, ptr %93, align 4
  br label %985

985:                                              ; preds = %984, %983, %975
  call void @llvm.lifetime.end.p0(ptr %160) #6
  %986 = load i32, ptr %93, align 4
  switch i32 %986, label %1002 [
    i32 0, label %987
    i32 81, label %993
  ]

987:                                              ; preds = %985
  br label %988

988:                                              ; preds = %987
  %989 = load i8, ptr @g_1498, align 1, !tbaa !16
  %990 = sext i8 %989 to i32
  %991 = add nsw i32 %990, 1
  %992 = trunc i32 %991 to i8
  store i8 %992, ptr @g_1498, align 1, !tbaa !16
  br label %932, !llvm.loop !115

993:                                              ; preds = %985, %932
  %994 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %995 = load ptr, ptr %994, align 8, !tbaa !64
  %996 = load ptr, ptr %995, align 8, !tbaa !56
  %997 = load i16, ptr %996, align 2, !tbaa !24
  store i16 %997, ptr %6, align 2
  store i32 1, ptr %93, align 4
  br label %1002

998:                                              ; No predecessors!
  %999 = load i32, ptr @g_2585, align 4, !tbaa !9
  %1000 = add i32 %999, 1
  store i32 %1000, ptr @g_2585, align 4, !tbaa !9
  br label %928, !llvm.loop !116

1001:                                             ; preds = %928
  store i32 0, ptr %93, align 4
  br label %1002

1002:                                             ; preds = %1001, %993, %985
  call void @llvm.lifetime.end.p0(ptr %159) #6
  call void @llvm.lifetime.end.p0(ptr %158) #6
  call void @llvm.lifetime.end.p0(ptr %157) #6
  %1003 = load i32, ptr %93, align 4
  switch i32 %1003, label %1009 [
    i32 0, label %1004
  ]

1004:                                             ; preds = %1002
  br label %1005

1005:                                             ; preds = %1004
  %1006 = load i32, ptr %32, align 4, !tbaa !9
  %1007 = sub nsw i32 %1006, 1
  store i32 %1007, ptr %32, align 4, !tbaa !9
  br label %836, !llvm.loop !117

1008:                                             ; preds = %836
  store i32 0, ptr %93, align 4
  br label %1009

1009:                                             ; preds = %1008, %1002, %829, %334
  call void @llvm.lifetime.end.p0(ptr %51) #6
  call void @llvm.lifetime.end.p0(ptr %50) #6
  call void @llvm.lifetime.end.p0(ptr %49) #6
  call void @llvm.lifetime.end.p0(ptr %48) #6
  call void @llvm.lifetime.end.p0(ptr %47) #6
  call void @llvm.lifetime.end.p0(ptr %46) #6
  call void @llvm.lifetime.end.p0(ptr %45) #6
  call void @llvm.lifetime.end.p0(ptr %44) #6
  call void @llvm.lifetime.end.p0(ptr %43) #6
  call void @llvm.lifetime.end.p0(ptr %42) #6
  call void @llvm.lifetime.end.p0(ptr %41) #6
  call void @llvm.lifetime.end.p0(ptr %40) #6
  call void @llvm.lifetime.end.p0(ptr %39) #6
  call void @llvm.lifetime.end.p0(ptr %38) #6
  call void @llvm.lifetime.end.p0(ptr %37) #6
  call void @llvm.lifetime.end.p0(ptr %36) #6
  call void @llvm.lifetime.end.p0(ptr %35) #6
  call void @llvm.lifetime.end.p0(ptr %34) #6
  call void @llvm.lifetime.end.p0(ptr %33) #6
  call void @llvm.lifetime.end.p0(ptr %32) #6
  call void @llvm.lifetime.end.p0(ptr %31) #6
  call void @llvm.lifetime.end.p0(ptr %30) #6
  %1010 = load i32, ptr %93, align 4
  switch i32 %1010, label %1028 [
    i32 0, label %1011
    i32 11, label %205
  ]

1011:                                             ; preds = %1009
  br label %1012

1012:                                             ; preds = %1011
  %1013 = load i8, ptr %10, align 1, !tbaa !16
  %1014 = sext i8 %1013 to i32
  %1015 = add nsw i32 %1014, 1
  %1016 = trunc i32 %1015 to i8
  store i8 %1016, ptr %10, align 1, !tbaa !16
  br label %206, !llvm.loop !118

1017:                                             ; preds = %206
  store i32 2, ptr @g_80, align 4, !tbaa !9
  br label %1018

1018:                                             ; preds = %1023, %1017
  %1019 = load i32, ptr @g_80, align 4, !tbaa !9
  %1020 = icmp ugt i32 %1019, 33
  br i1 %1020, label %1021, label %1026

1021:                                             ; preds = %1018
  %1022 = load i16, ptr %11, align 2, !tbaa !24
  store i16 %1022, ptr %6, align 2
  store i32 1, ptr %93, align 4
  br label %1028

1023:                                             ; No predecessors!
  %1024 = load i32, ptr @g_80, align 4, !tbaa !9
  %1025 = add i32 %1024, 1
  store i32 %1025, ptr @g_80, align 4, !tbaa !9
  br label %1018, !llvm.loop !119

1026:                                             ; preds = %1018
  %1027 = load i16, ptr %9, align 2, !tbaa !24
  store i16 %1027, ptr %6, align 2
  store i32 1, ptr %93, align 4
  br label %1028

1028:                                             ; preds = %1026, %1021, %1009
  call void @llvm.lifetime.end.p0(ptr %29) #6
  call void @llvm.lifetime.end.p0(ptr %28) #6
  call void @llvm.lifetime.end.p0(ptr %27) #6
  call void @llvm.lifetime.end.p0(ptr %26) #6
  call void @llvm.lifetime.end.p0(ptr %25) #6
  call void @llvm.lifetime.end.p0(ptr %24) #6
  call void @llvm.lifetime.end.p0(ptr %23) #6
  call void @llvm.lifetime.end.p0(ptr %22) #6
  call void @llvm.lifetime.end.p0(ptr %21) #6
  call void @llvm.lifetime.end.p0(ptr %20) #6
  call void @llvm.lifetime.end.p0(ptr %19) #6
  call void @llvm.lifetime.end.p0(ptr %18) #6
  call void @llvm.lifetime.end.p0(ptr %17) #6
  call void @llvm.lifetime.end.p0(ptr %16) #6
  call void @llvm.lifetime.end.p0(ptr %15) #6
  call void @llvm.lifetime.end.p0(ptr %14) #6
  call void @llvm.lifetime.end.p0(ptr %13) #6
  call void @llvm.lifetime.end.p0(ptr %12) #6
  %1029 = load i16, ptr %6, align 2
  ret i16 %1029

1030:                                             ; preds = %815
  unreachable
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %3, align 1, !tbaa !16
  %6 = sext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !16
  %8 = sext i8 %7 to i32
  %9 = mul nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @func_11(i32 noundef %0, i16 noundef signext %1, i32 noundef %2, i64 noundef %3) #0 {
  %5 = alloca i32, align 4
  %6 = alloca i16, align 2
  %7 = alloca i32, align 4
  %8 = alloca i64, align 8
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca %union.U0, align 4
  store i32 %0, ptr %5, align 4, !tbaa !9
  store i16 %1, ptr %6, align 2, !tbaa !24
  store i32 %2, ptr %7, align 4, !tbaa !9
  store i64 %3, ptr %8, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %9) #6
  store ptr null, ptr %9, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %10) #6
  store ptr @g_2504, ptr %10, align 8, !tbaa !48
  %12 = load i8, ptr @g_28, align 1, !tbaa !16
  %13 = zext i8 %12 to i64
  %14 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_30, i64 24), align 8, !tbaa !17
  %15 = add i64 %14, -1
  store i64 %15, ptr getelementptr inbounds nuw (i8, ptr @g_30, i64 24), align 8, !tbaa !17
  %16 = load i64, ptr %8, align 8, !tbaa !17
  %17 = trunc i64 %16 to i32
  %18 = call i32 @func_33(i32 noundef %17)
  %19 = getelementptr inbounds nuw %union.U0, ptr %11, i32 0, i32 0
  store i32 %18, ptr %19, align 4
  %20 = load i32, ptr %7, align 4, !tbaa !9
  %21 = load i64, ptr %8, align 8, !tbaa !17
  %22 = trunc i64 %21 to i32
  %23 = getelementptr inbounds nuw %union.U0, ptr %11, i32 0, i32 0
  %24 = load i32, ptr %23, align 4
  %25 = call i32 @func_22(i64 noundef %13, i64 noundef %15, i32 %24, i32 noundef %20, i32 noundef %22)
  %26 = zext i32 %25 to i64
  %27 = load i64, ptr %8, align 8, !tbaa !17
  %28 = icmp ne i64 %26, %27
  %29 = zext i1 %28 to i32
  %30 = sext i32 %29 to i64
  %31 = load i64, ptr %8, align 8, !tbaa !17
  %32 = icmp slt i64 %30, %31
  %33 = zext i1 %32 to i32
  %34 = trunc i32 %33 to i16
  %35 = load i32, ptr %5, align 4, !tbaa !9
  %36 = trunc i32 %35 to i16
  %37 = call zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext %34, i16 noundef zeroext %36)
  %38 = load i32, ptr %7, align 4, !tbaa !9
  %39 = load i32, ptr %5, align 4, !tbaa !9
  %40 = trunc i32 %39 to i16
  %41 = call i32 @func_16(i16 noundef signext %37, i32 noundef %38, i16 noundef signext %40)
  %42 = load ptr, ptr %10, align 8, !tbaa !48
  %43 = load i32, ptr %42, align 4, !tbaa !9
  %44 = and i32 %43, %41
  store i32 %44, ptr %42, align 4, !tbaa !9
  %45 = load i64, ptr %8, align 8, !tbaa !17
  %46 = trunc i64 %45 to i8
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  ret i8 %46
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %3, align 2, !tbaa !24
  %6 = sext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !24
  %8 = sext i16 %7 to i32
  %9 = add nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i8, ptr %3, align 1, !tbaa !16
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
  %15 = load i8, ptr %3, align 1, !tbaa !16
  %16 = sext i8 %15 to i32
  %17 = load i32, ptr %4, align 4, !tbaa !9
  %18 = ashr i32 127, %17
  %19 = icmp sgt i32 %16, %18
  br i1 %19, label %20, label %23

20:                                               ; preds = %14, %11, %8, %2
  %21 = load i8, ptr %3, align 1, !tbaa !16
  %22 = sext i8 %21 to i32
  br label %28

23:                                               ; preds = %14
  %24 = load i8, ptr %3, align 1, !tbaa !16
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
define internal signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %3, align 1, !tbaa !16
  %6 = sext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !16
  %8 = sext i8 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_add_func_uint64_t_u_u(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !17
  store i64 %1, ptr %4, align 8, !tbaa !17
  %5 = load i64, ptr %3, align 8, !tbaa !17
  %6 = load i64, ptr %4, align 8, !tbaa !17
  %7 = add i64 %5, %6
  ret i64 %7
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %10, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sge i32 %8, 32
  br i1 %9, label %10, label %13

10:                                               ; preds = %7, %2
  %11 = load i8, ptr %3, align 1, !tbaa !16
  %12 = zext i8 %11 to i32
  br label %18

13:                                               ; preds = %7
  %14 = load i8, ptr %3, align 1, !tbaa !16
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
define internal signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %3, align 2, !tbaa !24
  %6 = sext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !24
  %8 = sext i16 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_sub_func_int64_t_s_s(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !17
  store i64 %1, ptr %4, align 8, !tbaa !17
  %5 = load i64, ptr %3, align 8, !tbaa !17
  %6 = load i64, ptr %4, align 8, !tbaa !17
  %7 = xor i64 %5, %6
  %8 = load i64, ptr %3, align 8, !tbaa !17
  %9 = load i64, ptr %3, align 8, !tbaa !17
  %10 = load i64, ptr %4, align 8, !tbaa !17
  %11 = xor i64 %9, %10
  %12 = and i64 %11, -9223372036854775808
  %13 = xor i64 %8, %12
  %14 = load i64, ptr %4, align 8, !tbaa !17
  %15 = sub nsw i64 %13, %14
  %16 = load i64, ptr %4, align 8, !tbaa !17
  %17 = xor i64 %15, %16
  %18 = and i64 %7, %17
  %19 = icmp slt i64 %18, 0
  br i1 %19, label %20, label %22

20:                                               ; preds = %2
  %21 = load i64, ptr %3, align 8, !tbaa !17
  br label %26

22:                                               ; preds = %2
  %23 = load i64, ptr %3, align 8, !tbaa !17
  %24 = load i64, ptr %4, align 8, !tbaa !17
  %25 = sub nsw i64 %23, %24
  br label %26

26:                                               ; preds = %22, %20
  %27 = phi i64 [ %21, %20 ], [ %25, %22 ]
  ret i64 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %7, label %10

7:                                                ; preds = %2
  %8 = load i16, ptr %3, align 2, !tbaa !24
  %9 = zext i16 %8 to i32
  br label %15

10:                                               ; preds = %2
  %11 = load i16, ptr %3, align 2, !tbaa !24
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
define internal zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %3, align 1, !tbaa !16
  %6 = zext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !16
  %8 = zext i8 %7 to i32
  %9 = mul i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %4, align 2, !tbaa !24
  %6 = zext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !24
  %10 = zext i16 %9 to i32
  br label %17

11:                                               ; preds = %2
  %12 = load i16, ptr %3, align 2, !tbaa !24
  %13 = zext i16 %12 to i32
  %14 = load i16, ptr %4, align 2, !tbaa !24
  %15 = zext i16 %14 to i32
  %16 = sdiv i32 %13, %15
  br label %17

17:                                               ; preds = %11, %8
  %18 = phi i32 [ %10, %8 ], [ %16, %11 ]
  %19 = trunc i32 %18 to i16
  ret i16 %19
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %13, label %7

7:                                                ; preds = %2
  %8 = load i16, ptr %3, align 2, !tbaa !24
  %9 = zext i16 %8 to i32
  %10 = load i32, ptr %4, align 4, !tbaa !9
  %11 = ashr i32 65535, %10
  %12 = icmp sgt i32 %9, %11
  br i1 %12, label %13, label %16

13:                                               ; preds = %7, %2
  %14 = load i16, ptr %3, align 2, !tbaa !24
  %15 = zext i16 %14 to i32
  br label %21

16:                                               ; preds = %7
  %17 = load i16, ptr %3, align 2, !tbaa !24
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
define internal i64 @safe_div_func_uint64_t_u_u(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !17
  store i64 %1, ptr %4, align 8, !tbaa !17
  %5 = load i64, ptr %4, align 8, !tbaa !17
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %7, label %9

7:                                                ; preds = %2
  %8 = load i64, ptr %3, align 8, !tbaa !17
  br label %13

9:                                                ; preds = %2
  %10 = load i64, ptr %3, align 8, !tbaa !17
  %11 = load i64, ptr %4, align 8, !tbaa !17
  %12 = udiv i64 %10, %11
  br label %13

13:                                               ; preds = %9, %7
  %14 = phi i64 [ %8, %7 ], [ %12, %9 ]
  ret i64 %14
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
define internal ptr @func_83(i16 noundef signext %0) #0 {
  %2 = alloca i16, align 2
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca [2 x ptr], align 16
  %12 = alloca i32, align 4
  %13 = alloca ptr, align 8
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  store i16 %0, ptr %2, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %3) #6
  store ptr @g_38, ptr %3, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %4) #6
  store ptr @g_38, ptr %4, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %5) #6
  store ptr @g_38, ptr %5, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %6) #6
  store ptr @g_38, ptr %6, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %7) #6
  store ptr @g_38, ptr %7, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %8) #6
  store ptr @g_38, ptr %8, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %9) #6
  store ptr @g_38, ptr %9, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %10) #6
  store ptr null, ptr %10, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %11) #6
  call void @llvm.lifetime.start.p0(ptr %12) #6
  store i32 0, ptr %12, align 4, !tbaa !9
  br label %16

16:                                               ; preds = %23, %1
  %17 = load i32, ptr %12, align 4, !tbaa !9
  %18 = icmp slt i32 %17, 2
  br i1 %18, label %19, label %26

19:                                               ; preds = %16
  %20 = load i32, ptr %12, align 4, !tbaa !9
  %21 = sext i32 %20 to i64
  %22 = getelementptr inbounds [2 x ptr], ptr %11, i64 0, i64 %21
  store ptr @g_38, ptr %22, align 8, !tbaa !48
  br label %23

23:                                               ; preds = %19
  %24 = load i32, ptr %12, align 4, !tbaa !9
  %25 = add nsw i32 %24, 1
  store i32 %25, ptr %12, align 4, !tbaa !9
  br label %16, !llvm.loop !120

26:                                               ; preds = %16
  store i32 1, ptr @g_51, align 4, !tbaa !16
  br label %27

27:                                               ; preds = %59, %26
  %28 = load i32, ptr @g_51, align 4, !tbaa !16
  %29 = icmp sle i32 %28, 4
  br i1 %29, label %30, label %62

30:                                               ; preds = %27
  call void @llvm.lifetime.start.p0(ptr %13) #6
  store ptr @g_38, ptr %13, align 8, !tbaa !48
  %31 = load i16, ptr %2, align 2, !tbaa !24
  %32 = sext i16 %31 to i32
  %33 = load i16, ptr %2, align 2, !tbaa !24
  %34 = sext i16 %33 to i32
  %35 = icmp eq i32 %32, %34
  %36 = zext i1 %35 to i32
  %37 = xor i32 %36, -1
  %38 = load ptr, ptr %13, align 8, !tbaa !48
  store i32 %37, ptr %38, align 4, !tbaa !9
  store i64 4, ptr @g_46, align 8, !tbaa !17
  br label %39

39:                                               ; preds = %55, %30
  %40 = load i64, ptr @g_46, align 8, !tbaa !17
  %41 = icmp sge i64 %40, 0
  br i1 %41, label %42, label %58

42:                                               ; preds = %39
  call void @llvm.lifetime.start.p0(ptr %14) #6
  call void @llvm.lifetime.start.p0(ptr %15) #6
  %43 = load i64, ptr @g_46, align 8, !tbaa !17
  %44 = add nsw i64 %43, 4
  %45 = getelementptr inbounds [9 x [5 x i64]], ptr @g_79, i64 0, i64 %44
  %46 = load i32, ptr @g_51, align 4, !tbaa !16
  %47 = sext i32 %46 to i64
  %48 = getelementptr inbounds [5 x i64], ptr %45, i64 0, i64 %47
  %49 = load i64, ptr %48, align 8, !tbaa !17
  %50 = icmp eq i64 %49, 46203
  %51 = zext i1 %50 to i32
  %52 = load ptr, ptr %13, align 8, !tbaa !48
  %53 = load i32, ptr %52, align 4, !tbaa !9
  %54 = or i32 %53, %51
  store i32 %54, ptr %52, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %15) #6
  call void @llvm.lifetime.end.p0(ptr %14) #6
  br label %55

55:                                               ; preds = %42
  %56 = load i64, ptr @g_46, align 8, !tbaa !17
  %57 = sub nsw i64 %56, 1
  store i64 %57, ptr @g_46, align 8, !tbaa !17
  br label %39, !llvm.loop !121

58:                                               ; preds = %39
  call void @llvm.lifetime.end.p0(ptr %13) #6
  br label %59

59:                                               ; preds = %58
  %60 = load i32, ptr @g_51, align 4, !tbaa !16
  %61 = add nsw i32 %60, 1
  store i32 %61, ptr @g_51, align 4, !tbaa !16
  br label %27, !llvm.loop !122

62:                                               ; preds = %27
  %63 = load i32, ptr @g_97, align 4, !tbaa !9
  %64 = add i32 %63, -1
  store i32 %64, ptr @g_97, align 4, !tbaa !9
  %65 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_107, i64 4), align 4, !tbaa !9
  %66 = add i32 %65, 1
  store i32 %66, ptr getelementptr inbounds nuw (i8, ptr @g_107, i64 4), align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %12) #6
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  call void @llvm.lifetime.end.p0(ptr %8) #6
  call void @llvm.lifetime.end.p0(ptr %7) #6
  call void @llvm.lifetime.end.p0(ptr %6) #6
  call void @llvm.lifetime.end.p0(ptr %5) #6
  call void @llvm.lifetime.end.p0(ptr %4) #6
  call void @llvm.lifetime.end.p0(ptr %3) #6
  ret ptr @g_38
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_div_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %4, align 1, !tbaa !16
  %6 = zext i8 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i8, ptr %3, align 1, !tbaa !16
  %10 = zext i8 %9 to i32
  br label %17

11:                                               ; preds = %2
  %12 = load i8, ptr %3, align 1, !tbaa !16
  %13 = zext i8 %12 to i32
  %14 = load i8, ptr %4, align 1, !tbaa !16
  %15 = zext i8 %14 to i32
  %16 = sdiv i32 %13, %15
  br label %17

17:                                               ; preds = %11, %8
  %18 = phi i32 [ %10, %8 ], [ %16, %11 ]
  %19 = trunc i32 %18 to i8
  ret i8 %19
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %3, align 2, !tbaa !24
  %6 = zext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !24
  %8 = zext i16 %7 to i32
  %9 = mul i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !24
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
  %15 = load i16, ptr %3, align 2, !tbaa !24
  %16 = sext i16 %15 to i32
  br label %22

17:                                               ; preds = %11
  %18 = load i16, ptr %3, align 2, !tbaa !24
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
define internal signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !24
  %6 = sext i16 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %17, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp uge i32 %9, 32
  br i1 %10, label %17, label %11

11:                                               ; preds = %8
  %12 = load i16, ptr %3, align 2, !tbaa !24
  %13 = sext i16 %12 to i32
  %14 = load i32, ptr %4, align 4, !tbaa !9
  %15 = ashr i32 32767, %14
  %16 = icmp sgt i32 %13, %15
  br i1 %16, label %17, label %20

17:                                               ; preds = %11, %8, %2
  %18 = load i16, ptr %3, align 2, !tbaa !24
  %19 = sext i16 %18 to i32
  br label %25

20:                                               ; preds = %11
  %21 = load i16, ptr %3, align 2, !tbaa !24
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
define internal signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %3, align 1, !tbaa !16
  %6 = sext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !16
  %8 = sext i8 %7 to i32
  %9 = add nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !24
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
  %15 = load i16, ptr %3, align 2, !tbaa !24
  %16 = sext i16 %15 to i32
  %17 = load i32, ptr %4, align 4, !tbaa !9
  %18 = ashr i32 32767, %17
  %19 = icmp sgt i32 %16, %18
  br i1 %19, label %20, label %23

20:                                               ; preds = %14, %11, %8, %2
  %21 = load i16, ptr %3, align 2, !tbaa !24
  %22 = sext i16 %21 to i32
  br label %28

23:                                               ; preds = %14
  %24 = load i16, ptr %3, align 2, !tbaa !24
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
define internal signext i8 @safe_rshift_func_int8_t_s_u(i8 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i8, ptr %3, align 1, !tbaa !16
  %6 = sext i8 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %11, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp uge i32 %9, 32
  br i1 %10, label %11, label %14

11:                                               ; preds = %8, %2
  %12 = load i8, ptr %3, align 1, !tbaa !16
  %13 = sext i8 %12 to i32
  br label %19

14:                                               ; preds = %8
  %15 = load i8, ptr %3, align 1, !tbaa !16
  %16 = sext i8 %15 to i32
  %17 = load i32, ptr %4, align 4, !tbaa !9
  %18 = ashr i32 %16, %17
  br label %19

19:                                               ; preds = %14, %11
  %20 = phi i32 [ %13, %11 ], [ %18, %14 ]
  %21 = trunc i32 %20 to i8
  ret i8 %21
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %4, align 1, !tbaa !16
  %6 = sext i8 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i8, ptr %3, align 1, !tbaa !16
  %10 = sext i8 %9 to i32
  %11 = icmp eq i32 %10, -128
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i8, ptr %4, align 1, !tbaa !16
  %14 = sext i8 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i8, ptr %3, align 1, !tbaa !16
  %18 = sext i8 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i8, ptr %3, align 1, !tbaa !16
  %21 = sext i8 %20 to i32
  %22 = load i8, ptr %4, align 1, !tbaa !16
  %23 = sext i8 %22 to i32
  %24 = sdiv i32 %21, %23
  br label %25

25:                                               ; preds = %19, %16
  %26 = phi i32 [ %18, %16 ], [ %24, %19 ]
  %27 = trunc i32 %26 to i8
  ret i8 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %4, align 2, !tbaa !24
  %6 = sext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !24
  %10 = sext i16 %9 to i32
  %11 = icmp eq i32 %10, -32768
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i16, ptr %4, align 2, !tbaa !24
  %14 = sext i16 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i16, ptr %3, align 2, !tbaa !24
  %18 = sext i16 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i16, ptr %3, align 2, !tbaa !24
  %21 = sext i16 %20 to i32
  %22 = load i16, ptr %4, align 2, !tbaa !24
  %23 = sext i16 %22 to i32
  %24 = srem i32 %21, %23
  br label %25

25:                                               ; preds = %19, %16
  %26 = phi i32 [ %18, %16 ], [ %24, %19 ]
  %27 = trunc i32 %26 to i16
  ret i16 %27
}

; Function Attrs: inlinehint nounwind sspstrong uwtable
define internal i32 @func_16(i16 noundef signext %0, i32 noundef %1, i16 noundef signext %2) #4 {
  %4 = alloca i32, align 4
  %5 = alloca i16, align 2
  %6 = alloca i32, align 4
  %7 = alloca i16, align 2
  %8 = alloca ptr, align 8
  %9 = alloca i32, align 4
  %10 = alloca [1 x [9 x [8 x i8]]], align 16
  %11 = alloca ptr, align 8
  %12 = alloca [1 x ptr], align 8
  %13 = alloca ptr, align 8
  %14 = alloca i8, align 1
  %15 = alloca i32, align 4
  %16 = alloca ptr, align 8
  %17 = alloca [1 x [1 x [4 x ptr]]], align 16
  %18 = alloca i8, align 1
  %19 = alloca ptr, align 8
  %20 = alloca ptr, align 8
  %21 = alloca [9 x ptr], align 16
  %22 = alloca i64, align 8
  %23 = alloca [5 x i32], align 16
  %24 = alloca [3 x i32], align 4
  %25 = alloca i8, align 1
  %26 = alloca ptr, align 8
  %27 = alloca ptr, align 8
  %28 = alloca ptr, align 8
  %29 = alloca ptr, align 8
  %30 = alloca i8, align 1
  %31 = alloca ptr, align 8
  %32 = alloca ptr, align 8
  %33 = alloca i32, align 4
  %34 = alloca i64, align 8
  %35 = alloca ptr, align 8
  %36 = alloca ptr, align 8
  %37 = alloca ptr, align 8
  %38 = alloca ptr, align 8
  %39 = alloca i32, align 4
  %40 = alloca i32, align 4
  %41 = alloca i32, align 4
  %42 = alloca ptr, align 8
  %43 = alloca i32, align 4
  %44 = alloca %union.U0, align 4
  %45 = alloca i32, align 4
  %46 = alloca i64, align 8
  %47 = alloca i32, align 4
  %48 = alloca i32, align 4
  %49 = alloca i32, align 4
  %50 = alloca i32, align 4
  %51 = alloca i32, align 4
  %52 = alloca i32, align 4
  %53 = alloca ptr, align 8
  %54 = alloca ptr, align 8
  %55 = alloca ptr, align 8
  %56 = alloca [3 x ptr], align 16
  %57 = alloca [7 x ptr], align 16
  %58 = alloca [10 x [1 x i8]], align 1
  %59 = alloca [3 x [8 x i16]], align 16
  %60 = alloca [9 x i32], align 16
  %61 = alloca i64, align 8
  %62 = alloca i16, align 2
  %63 = alloca i16, align 2
  %64 = alloca [3 x [9 x [8 x i16]]], align 16
  %65 = alloca ptr, align 8
  %66 = alloca ptr, align 8
  %67 = alloca i64, align 8
  %68 = alloca i32, align 4
  %69 = alloca i32, align 4
  %70 = alloca i32, align 4
  %71 = alloca ptr, align 8
  %72 = alloca ptr, align 8
  %73 = alloca i32, align 4
  %74 = alloca ptr, align 8
  %75 = alloca i16, align 2
  %76 = alloca [3 x i32], align 4
  %77 = alloca i32, align 4
  %78 = alloca i32, align 4
  %79 = alloca i64, align 8
  %80 = alloca ptr, align 8
  %81 = alloca ptr, align 8
  %82 = alloca i32, align 4
  %83 = alloca [3 x [6 x i32]], align 16
  %84 = alloca [10 x [5 x i32]], align 16
  %85 = alloca i32, align 4
  %86 = alloca i32, align 4
  %87 = alloca [8 x i32], align 16
  %88 = alloca ptr, align 8
  %89 = alloca ptr, align 8
  %90 = alloca i32, align 4
  %91 = alloca i16, align 2
  %92 = alloca ptr, align 8
  %93 = alloca ptr, align 8
  %94 = alloca ptr, align 8
  %95 = alloca [3 x ptr], align 16
  %96 = alloca i32, align 4
  %97 = alloca i8, align 1
  %98 = alloca i32, align 4
  %99 = alloca [8 x ptr], align 16
  %100 = alloca %union.U0, align 4
  %101 = alloca ptr, align 8
  %102 = alloca i8, align 1
  %103 = alloca i32, align 4
  %104 = alloca i32, align 4
  %105 = alloca [2 x [7 x i8]], align 1
  %106 = alloca i8, align 1
  %107 = alloca [5 x [8 x ptr]], align 16
  %108 = alloca i32, align 4
  %109 = alloca i32, align 4
  %110 = alloca ptr, align 8
  %111 = alloca ptr, align 8
  %112 = alloca ptr, align 8
  %113 = alloca i32, align 4
  %114 = alloca i32, align 4
  %115 = alloca i32, align 4
  %116 = alloca ptr, align 8
  %117 = alloca i32, align 4
  %118 = alloca ptr, align 8
  %119 = alloca ptr, align 8
  %120 = alloca ptr, align 8
  %121 = alloca ptr, align 8
  %122 = alloca [3 x [2 x ptr]], align 16
  %123 = alloca i32, align 4
  %124 = alloca i32, align 4
  %125 = alloca i32, align 4
  %126 = alloca i32, align 4
  %127 = alloca [8 x ptr], align 16
  %128 = alloca i32, align 4
  %129 = alloca i16, align 2
  %130 = alloca i16, align 2
  %131 = alloca ptr, align 8
  %132 = alloca [1 x [10 x [3 x ptr]]], align 16
  %133 = alloca i16, align 2
  %134 = alloca ptr, align 8
  %135 = alloca ptr, align 8
  %136 = alloca i32, align 4
  %137 = alloca ptr, align 8
  %138 = alloca ptr, align 8
  %139 = alloca [7 x [2 x i64]], align 16
  %140 = alloca i32, align 4
  %141 = alloca i32, align 4
  %142 = alloca i32, align 4
  %143 = alloca i8, align 1
  %144 = alloca ptr, align 8
  %145 = alloca ptr, align 8
  %146 = alloca [9 x [10 x ptr]], align 16
  %147 = alloca ptr, align 8
  %148 = alloca [8 x ptr], align 16
  %149 = alloca i32, align 4
  %150 = alloca i32, align 4
  %151 = alloca %union.U0, align 4
  %152 = alloca i8, align 1
  %153 = alloca ptr, align 8
  %154 = alloca i16, align 2
  %155 = alloca [1 x [6 x i32]], align 16
  %156 = alloca i32, align 4
  %157 = alloca i32, align 4
  %158 = alloca i16, align 2
  %159 = alloca [9 x i16], align 16
  %160 = alloca [3 x [1 x i32]], align 4
  %161 = alloca i32, align 4
  %162 = alloca i32, align 4
  %163 = alloca i32, align 4
  %164 = alloca [3 x i32], align 4
  %165 = alloca i32, align 4
  %166 = alloca i64, align 8
  %167 = alloca i32, align 4
  %168 = alloca i32, align 4
  %169 = alloca [9 x i32], align 16
  %170 = alloca i32, align 4
  %171 = alloca ptr, align 8
  %172 = alloca ptr, align 8
  %173 = alloca ptr, align 8
  %174 = alloca i32, align 4
  %175 = alloca i32, align 4
  %176 = alloca i32, align 4
  %177 = alloca [1 x i32], align 4
  %178 = alloca i32, align 4
  %179 = alloca i64, align 8
  %180 = alloca i32, align 4
  %181 = alloca [4 x [6 x i16]], align 16
  %182 = alloca ptr, align 8
  %183 = alloca i32, align 4
  %184 = alloca i32, align 4
  %185 = alloca ptr, align 8
  %186 = alloca ptr, align 8
  %187 = alloca ptr, align 8
  %188 = alloca i32, align 4
  %189 = alloca i64, align 8
  %190 = alloca [9 x ptr], align 16
  %191 = alloca ptr, align 8
  %192 = alloca i32, align 4
  %193 = alloca i32, align 4
  %194 = alloca i64, align 8
  %195 = alloca ptr, align 8
  %196 = alloca [1 x i32], align 4
  %197 = alloca i32, align 4
  %198 = alloca [8 x [7 x [4 x i64]]], align 16
  %199 = alloca i32, align 4
  %200 = alloca i32, align 4
  %201 = alloca i32, align 4
  %202 = alloca i32, align 4
  %203 = alloca i32, align 4
  %204 = alloca i8, align 1
  %205 = alloca i32, align 4
  %206 = alloca i32, align 4
  %207 = alloca i16, align 2
  %208 = alloca i32, align 4
  %209 = alloca i32, align 4
  %210 = alloca i8, align 1
  %211 = alloca i32, align 4
  %212 = alloca i32, align 4
  %213 = alloca i32, align 4
  %214 = alloca ptr, align 8
  %215 = alloca [2 x ptr], align 16
  %216 = alloca ptr, align 8
  %217 = alloca i32, align 4
  %218 = alloca i32, align 4
  %219 = alloca ptr, align 8
  %220 = alloca [3 x [6 x [6 x i32]]], align 16
  %221 = alloca i32, align 4
  %222 = alloca i32, align 4
  %223 = alloca i32, align 4
  %224 = alloca i64, align 8
  %225 = alloca i8, align 1
  %226 = alloca i32, align 4
  %227 = alloca i32, align 4
  %228 = alloca i32, align 4
  %229 = alloca i32, align 4
  %230 = alloca i32, align 4
  %231 = alloca [3 x ptr], align 16
  %232 = alloca i32, align 4
  %233 = alloca i64, align 8
  %234 = alloca [8 x [9 x [3 x i32]]], align 16
  %235 = alloca i16, align 2
  %236 = alloca i32, align 4
  %237 = alloca i32, align 4
  %238 = alloca i32, align 4
  %239 = alloca i32, align 4
  %240 = alloca i32, align 4
  %241 = alloca ptr, align 8
  %242 = alloca i32, align 4
  %243 = alloca i64, align 8
  %244 = alloca i32, align 4
  %245 = alloca [5 x ptr], align 16
  %246 = alloca i32, align 4
  store i16 %0, ptr %5, align 2, !tbaa !24
  store i32 %1, ptr %6, align 4, !tbaa !9
  store i16 %2, ptr %7, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %8) #6
  store ptr null, ptr %8, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %9) #6
  store i32 -1062684812, ptr %9, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %10) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %10, ptr align 16 @__const.func_16.l_2106, i64 72, i1 false)
  call void @llvm.lifetime.start.p0(ptr %11) #6
  store ptr @g_520, ptr %11, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %12) #6
  call void @llvm.lifetime.start.p0(ptr %13) #6
  %247 = getelementptr inbounds [1 x ptr], ptr %12, i64 0, i64 0
  store ptr %247, ptr %13, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %14) #6
  store i8 0, ptr %14, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %15) #6
  store i32 -967827245, ptr %15, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %16) #6
  store ptr @g_724, ptr %16, align 8, !tbaa !88
  call void @llvm.lifetime.start.p0(ptr %17) #6
  store ptr %16, ptr %17, align 8, !tbaa !82
  %248 = getelementptr inbounds ptr, ptr %17, i64 1
  store ptr %16, ptr %248, align 8, !tbaa !82
  %249 = getelementptr inbounds ptr, ptr %17, i64 2
  store ptr %16, ptr %249, align 8, !tbaa !82
  %250 = getelementptr inbounds ptr, ptr %17, i64 3
  store ptr %16, ptr %250, align 8, !tbaa !82
  call void @llvm.lifetime.start.p0(ptr %18) #6
  store i8 -1, ptr %18, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %19) #6
  store ptr @g_2196, ptr %19, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %20) #6
  store ptr %19, ptr %20, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %21) #6
  call void @llvm.memset.p0.i64(ptr align 16 %21, i8 0, i64 72, i1 false)
  call void @llvm.lifetime.start.p0(ptr %22) #6
  store i64 8557536505918603355, ptr %22, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %23) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %23, ptr align 16 @__const.func_16.l_2286, i64 20, i1 false)
  call void @llvm.lifetime.start.p0(ptr %24) #6
  call void @llvm.lifetime.start.p0(ptr %25) #6
  store i8 -24, ptr %25, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %26) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_925, i64 16), ptr %26, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %27) #6
  store ptr %26, ptr %27, align 8, !tbaa !75
  call void @llvm.lifetime.start.p0(ptr %28) #6
  store ptr null, ptr %28, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %29) #6
  store ptr %28, ptr %29, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %30) #6
  store i8 0, ptr %30, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %31) #6
  store ptr null, ptr %31, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %32) #6
  store ptr %15, ptr %32, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %33) #6
  store i32 -1385061850, ptr %33, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %34) #6
  store i64 -4335211609575247324, ptr %34, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %35) #6
  store ptr @g_536, ptr %35, align 8, !tbaa !66
  call void @llvm.lifetime.start.p0(ptr %36) #6
  store ptr %35, ptr %36, align 8, !tbaa !123
  call void @llvm.lifetime.start.p0(ptr %37) #6
  store ptr null, ptr %37, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %38) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_867, i64 16), ptr %38, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %39) #6
  call void @llvm.lifetime.start.p0(ptr %40) #6
  call void @llvm.lifetime.start.p0(ptr %41) #6
  store i32 0, ptr %39, align 4, !tbaa !9
  br label %251

251:                                              ; preds = %258, %3
  %252 = load i32, ptr %39, align 4, !tbaa !9
  %253 = icmp slt i32 %252, 1
  br i1 %253, label %254, label %261

254:                                              ; preds = %251
  %255 = load i32, ptr %39, align 4, !tbaa !9
  %256 = sext i32 %255 to i64
  %257 = getelementptr inbounds [1 x ptr], ptr %12, i64 0, i64 %256
  store ptr %11, ptr %257, align 8, !tbaa !64
  br label %258

258:                                              ; preds = %254
  %259 = load i32, ptr %39, align 4, !tbaa !9
  %260 = add nsw i32 %259, 1
  store i32 %260, ptr %39, align 4, !tbaa !9
  br label %251, !llvm.loop !125

261:                                              ; preds = %251
  store i32 0, ptr %39, align 4, !tbaa !9
  br label %262

262:                                              ; preds = %269, %261
  %263 = load i32, ptr %39, align 4, !tbaa !9
  %264 = icmp slt i32 %263, 3
  br i1 %264, label %265, label %272

265:                                              ; preds = %262
  %266 = load i32, ptr %39, align 4, !tbaa !9
  %267 = sext i32 %266 to i64
  %268 = getelementptr inbounds [3 x i32], ptr %24, i64 0, i64 %267
  store i32 1389100588, ptr %268, align 4, !tbaa !9
  br label %269

269:                                              ; preds = %265
  %270 = load i32, ptr %39, align 4, !tbaa !9
  %271 = add nsw i32 %270, 1
  store i32 %271, ptr %39, align 4, !tbaa !9
  br label %262, !llvm.loop !126

272:                                              ; preds = %262
  br label %273

273:                                              ; preds = %2431, %272
  store i8 0, ptr @g_28, align 1, !tbaa !16
  br label %274

274:                                              ; preds = %321, %273
  %275 = load i8, ptr @g_28, align 1, !tbaa !16
  %276 = zext i8 %275 to i32
  %277 = icmp eq i32 %276, 40
  br i1 %277, label %278, label %326

278:                                              ; preds = %274
  call void @llvm.lifetime.start.p0(ptr %42) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_164, i64 42), ptr %42, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %43) #6
  store i32 2144519986, ptr %43, align 4, !tbaa !9
  %279 = load ptr, ptr %8, align 8, !tbaa !14
  %280 = icmp eq ptr null, %279
  %281 = zext i1 %280 to i32
  store i32 %281, ptr %9, align 4, !tbaa !9
  %282 = load i32, ptr %6, align 4, !tbaa !9
  %283 = load i16, ptr %7, align 2, !tbaa !24
  %284 = sext i16 %283 to i32
  %285 = load ptr, ptr %42, align 8, !tbaa !56
  %286 = load i16, ptr %285, align 2, !tbaa !24
  %287 = sext i16 %286 to i32
  %288 = and i32 %287, %284
  %289 = trunc i32 %288 to i16
  store i16 %289, ptr %285, align 2, !tbaa !24
  %290 = load i32, ptr %43, align 4, !tbaa !9
  %291 = sext i32 %290 to i64
  %292 = call i64 @safe_mod_func_int64_t_s_s(i64 noundef -1, i64 noundef %291)
  %293 = trunc i64 %292 to i8
  %294 = load i32, ptr %6, align 4, !tbaa !9
  %295 = trunc i32 %294 to i8
  %296 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %293, i8 noundef zeroext %295)
  %297 = zext i8 %296 to i64
  %298 = or i64 %297, 65535
  %299 = trunc i64 %298 to i8
  %300 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %299, i8 noundef signext -1)
  %301 = sext i8 %300 to i16
  %302 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %301, i16 noundef signext 4015)
  %303 = sext i16 %302 to i32
  %304 = call i32 @func_33(i32 noundef %303)
  %305 = getelementptr inbounds nuw %union.U0, ptr %44, i32 0, i32 0
  store i32 %304, ptr %305, align 4
  %306 = load i16, ptr %5, align 2, !tbaa !24
  %307 = call zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext 15020, i16 noundef zeroext %306)
  %308 = zext i16 %307 to i32
  %309 = icmp sle i32 %281, %308
  %310 = zext i1 %309 to i32
  %311 = sext i32 %310 to i64
  %312 = icmp ult i64 %311, -4106904449582275055
  %313 = zext i1 %312 to i32
  store i32 %313, ptr %6, align 4, !tbaa !9
  %314 = load i32, ptr %43, align 4, !tbaa !9
  %315 = icmp ne i32 %314, 0
  br i1 %315, label %316, label %317

316:                                              ; preds = %278
  store i32 9, ptr %45, align 4
  br label %318

317:                                              ; preds = %278
  store i32 0, ptr %45, align 4
  br label %318

318:                                              ; preds = %317, %316
  call void @llvm.lifetime.end.p0(ptr %43) #6
  call void @llvm.lifetime.end.p0(ptr %42) #6
  %319 = load i32, ptr %45, align 4
  switch i32 %319, label %2444 [
    i32 0, label %320
    i32 9, label %326
  ]

320:                                              ; preds = %318
  br label %321

321:                                              ; preds = %320
  %322 = load i8, ptr @g_28, align 1, !tbaa !16
  %323 = zext i8 %322 to i32
  %324 = call i32 @safe_add_func_int32_t_s_s(i32 noundef %323, i32 noundef 3)
  %325 = trunc i32 %324 to i8
  store i8 %325, ptr @g_28, align 1, !tbaa !16
  br label %274, !llvm.loop !127

326:                                              ; preds = %318, %274
  store i32 0, ptr %9, align 4, !tbaa !9
  br label %327

327:                                              ; preds = %2433, %326
  %328 = load i32, ptr %9, align 4, !tbaa !9
  %329 = icmp sgt i32 %328, 10
  br i1 %329, label %330, label %2436

330:                                              ; preds = %327
  call void @llvm.lifetime.start.p0(ptr %46) #6
  store i64 -160067561023761298, ptr %46, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %47) #6
  store i32 -1392737859, ptr %47, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %48) #6
  store i32 0, ptr %48, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %49) #6
  store i32 1, ptr %49, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %50) #6
  store i32 0, ptr %50, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %51) #6
  store i32 3, ptr %51, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %52) #6
  store i32 -459537839, ptr %52, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %53) #6
  store ptr @g_38, ptr %53, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %54) #6
  store ptr null, ptr %54, align 8, !tbaa !95
  call void @llvm.lifetime.start.p0(ptr %55) #6
  store ptr @g_2193, ptr %55, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %56) #6
  call void @llvm.lifetime.start.p0(ptr %57) #6
  call void @llvm.lifetime.start.p0(ptr %58) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %58, ptr align 1 @__const.func_16.l_2211, i64 10, i1 false)
  call void @llvm.lifetime.start.p0(ptr %59) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %59, ptr align 16 @__const.func_16.l_2230, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %60) #6
  call void @llvm.memset.p0.i64(ptr align 16 %60, i8 0, i64 36, i1 false)
  call void @llvm.lifetime.start.p0(ptr %61) #6
  store i64 -1437606270098565651, ptr %61, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %62) #6
  store i16 18320, ptr %62, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %63) #6
  store i16 0, ptr %63, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %64) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %64, ptr align 16 @__const.func_16.l_2401, i64 432, i1 false)
  call void @llvm.lifetime.start.p0(ptr %65) #6
  store ptr @g_536, ptr %65, align 8, !tbaa !66
  call void @llvm.lifetime.start.p0(ptr %66) #6
  store ptr %65, ptr %66, align 8, !tbaa !123
  call void @llvm.lifetime.start.p0(ptr %67) #6
  store i64 3, ptr %67, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %68) #6
  call void @llvm.lifetime.start.p0(ptr %69) #6
  call void @llvm.lifetime.start.p0(ptr %70) #6
  store i32 0, ptr %68, align 4, !tbaa !9
  br label %331

331:                                              ; preds = %338, %330
  %332 = load i32, ptr %68, align 4, !tbaa !9
  %333 = icmp slt i32 %332, 3
  br i1 %333, label %334, label %341

334:                                              ; preds = %331
  %335 = load i32, ptr %68, align 4, !tbaa !9
  %336 = sext i32 %335 to i64
  %337 = getelementptr inbounds [3 x ptr], ptr %56, i64 0, i64 %336
  store ptr %55, ptr %337, align 8, !tbaa !58
  br label %338

338:                                              ; preds = %334
  %339 = load i32, ptr %68, align 4, !tbaa !9
  %340 = add nsw i32 %339, 1
  store i32 %340, ptr %68, align 4, !tbaa !9
  br label %331, !llvm.loop !128

341:                                              ; preds = %331
  store i32 0, ptr %68, align 4, !tbaa !9
  br label %342

342:                                              ; preds = %350, %341
  %343 = load i32, ptr %68, align 4, !tbaa !9
  %344 = icmp slt i32 %343, 7
  br i1 %344, label %345, label %353

345:                                              ; preds = %342
  %346 = getelementptr inbounds [3 x ptr], ptr %56, i64 0, i64 0
  %347 = load i32, ptr %68, align 4, !tbaa !9
  %348 = sext i32 %347 to i64
  %349 = getelementptr inbounds [7 x ptr], ptr %57, i64 0, i64 %348
  store ptr %346, ptr %349, align 8, !tbaa !95
  br label %350

350:                                              ; preds = %345
  %351 = load i32, ptr %68, align 4, !tbaa !9
  %352 = add nsw i32 %351, 1
  store i32 %352, ptr %68, align 4, !tbaa !9
  br label %342, !llvm.loop !129

353:                                              ; preds = %342
  store i64 17, ptr @g_618, align 8, !tbaa !17
  br label %354

354:                                              ; preds = %392, %353
  %355 = load i64, ptr @g_618, align 8, !tbaa !17
  %356 = icmp ne i64 %355, 17
  br i1 %356, label %357, label %397

357:                                              ; preds = %354
  call void @llvm.lifetime.start.p0(ptr %71) #6
  store ptr null, ptr %71, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %72) #6
  store ptr @g_38, ptr %72, align 8, !tbaa !48
  %358 = load i32, ptr %9, align 4, !tbaa !9
  %359 = load i16, ptr %5, align 2, !tbaa !24
  %360 = sext i16 %359 to i32
  %361 = icmp sle i32 %358, %360
  %362 = zext i1 %361 to i32
  %363 = load ptr, ptr %72, align 8, !tbaa !48
  store i32 %362, ptr %363, align 4, !tbaa !9
  %364 = trunc i32 %362 to i8
  %365 = call signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext %364, i32 noundef 7)
  %366 = sext i8 %365 to i32
  %367 = xor i32 %366, -1
  %368 = load i32, ptr %6, align 4, !tbaa !9
  %369 = icmp ne i32 %368, 0
  br i1 %369, label %370, label %373

370:                                              ; preds = %357
  %371 = load i32, ptr %9, align 4, !tbaa !9
  %372 = icmp ne i32 %371, 0
  br label %373

373:                                              ; preds = %370, %357
  %374 = phi i1 [ false, %357 ], [ %372, %370 ]
  %375 = zext i1 %374 to i32
  %376 = sext i32 %375 to i64
  %377 = icmp slt i64 %376, 57456
  %378 = zext i1 %377 to i32
  %379 = sext i32 %378 to i64
  %380 = icmp eq i64 %379, -7
  %381 = zext i1 %380 to i32
  %382 = icmp sgt i32 %367, %381
  %383 = zext i1 %382 to i32
  %384 = sext i32 %383 to i64
  %385 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %386 = load i64, ptr %385, align 8, !tbaa !17
  %387 = icmp slt i64 %384, %386
  %388 = zext i1 %387 to i32
  %389 = sext i32 %388 to i64
  %390 = load i64, ptr %46, align 8, !tbaa !17
  %391 = or i64 %390, %389
  store i64 %391, ptr %46, align 8, !tbaa !17
  call void @llvm.lifetime.end.p0(ptr %72) #6
  call void @llvm.lifetime.end.p0(ptr %71) #6
  br label %392

392:                                              ; preds = %373
  %393 = load i64, ptr @g_618, align 8, !tbaa !17
  %394 = trunc i64 %393 to i16
  %395 = call zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext %394, i16 noundef zeroext 8)
  %396 = zext i16 %395 to i64
  store i64 %396, ptr @g_618, align 8, !tbaa !17
  br label %354, !llvm.loop !130

397:                                              ; preds = %354
  %398 = load i32, ptr %6, align 4, !tbaa !9
  %399 = icmp ne i32 %398, 0
  br i1 %399, label %688, label %400

400:                                              ; preds = %397
  call void @llvm.lifetime.start.p0(ptr %73) #6
  store i32 0, ptr %73, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %74) #6
  store ptr @g_1733, ptr %74, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %75) #6
  store i16 -1, ptr %75, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %76) #6
  call void @llvm.lifetime.start.p0(ptr %77) #6
  store i32 0, ptr %77, align 4, !tbaa !9
  br label %401

401:                                              ; preds = %408, %400
  %402 = load i32, ptr %77, align 4, !tbaa !9
  %403 = icmp slt i32 %402, 3
  br i1 %403, label %404, label %411

404:                                              ; preds = %401
  %405 = load i32, ptr %77, align 4, !tbaa !9
  %406 = sext i32 %405 to i64
  %407 = getelementptr inbounds [3 x i32], ptr %76, i64 0, i64 %406
  store i32 1069814319, ptr %407, align 4, !tbaa !9
  br label %408

408:                                              ; preds = %404
  %409 = load i32, ptr %77, align 4, !tbaa !9
  %410 = add nsw i32 %409, 1
  store i32 %410, ptr %77, align 4, !tbaa !9
  br label %401, !llvm.loop !131

411:                                              ; preds = %401
  %412 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 310472947, ptr %412, align 4, !tbaa !9
  store i16 0, ptr @g_306, align 2, !tbaa !24
  br label %413

413:                                              ; preds = %681, %411
  %414 = load i16, ptr @g_306, align 2, !tbaa !24
  %415 = sext i16 %414 to i32
  %416 = icmp eq i32 %415, -3
  br i1 %416, label %417, label %684

417:                                              ; preds = %413
  call void @llvm.lifetime.start.p0(ptr %78) #6
  store i32 679344046, ptr %78, align 4, !tbaa !9
  store i16 1, ptr @g_1622, align 2, !tbaa !24
  br label %418

418:                                              ; preds = %634, %417
  %419 = load i16, ptr @g_1622, align 2, !tbaa !24
  %420 = zext i16 %419 to i32
  %421 = icmp sle i32 %420, 4
  br i1 %421, label %422, label %639

422:                                              ; preds = %418
  call void @llvm.lifetime.start.p0(ptr %79) #6
  store i64 0, ptr %79, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %80) #6
  store ptr @g_107, ptr %80, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %81) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_1459, i64 1), ptr %81, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %82) #6
  store i32 189304086, ptr %82, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %83) #6
  call void @llvm.memset.p0.i64(ptr align 16 %83, i8 0, i64 72, i1 false)
  call void @llvm.lifetime.start.p0(ptr %84) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %84, ptr align 16 @__const.func_16.l_2101, i64 200, i1 false)
  call void @llvm.lifetime.start.p0(ptr %85) #6
  call void @llvm.lifetime.start.p0(ptr %86) #6
  %423 = load i32, ptr %6, align 4, !tbaa !9
  %424 = icmp ne i32 %423, 0
  br i1 %424, label %425, label %426

425:                                              ; preds = %422
  store i32 30, ptr %45, align 4
  br label %631

426:                                              ; preds = %422
  %427 = load i16, ptr %7, align 2, !tbaa !24
  %428 = sext i16 %427 to i64
  %429 = icmp eq i64 -7, %428
  %430 = zext i1 %429 to i32
  %431 = load i32, ptr %73, align 4, !tbaa !9
  %432 = zext i32 %431 to i64
  %433 = load i64, ptr %79, align 8, !tbaa !17
  %434 = or i64 %432, %433
  %435 = trunc i64 %434 to i32
  %436 = load i16, ptr %5, align 2, !tbaa !24
  %437 = sext i16 %436 to i32
  %438 = call i32 @safe_mod_func_uint32_t_u_u(i32 noundef %435, i32 noundef %437)
  %439 = load ptr, ptr %80, align 8, !tbaa !48
  store i32 %438, ptr %439, align 4, !tbaa !9
  %440 = icmp ne i32 %438, 0
  br i1 %440, label %441, label %572

441:                                              ; preds = %426
  call void @llvm.lifetime.start.p0(ptr %87) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %87, ptr align 16 @__const.func_16.l_2066, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %88) #6
  store ptr @g_1048, ptr %88, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %89) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_867, i64 16), ptr %89, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %90) #6
  %442 = load i16, ptr %7, align 2, !tbaa !24
  %443 = sext i16 %442 to i32
  %444 = icmp ne i32 %443, 0
  br i1 %444, label %472, label %445

445:                                              ; preds = %441
  %446 = load i32, ptr %73, align 4, !tbaa !9
  %447 = load i64, ptr %46, align 8, !tbaa !17
  %448 = icmp ne i64 %447, 0
  br i1 %448, label %449, label %453

449:                                              ; preds = %445
  %450 = getelementptr inbounds [8 x i32], ptr %87, i64 0, i64 3
  %451 = load i32, ptr %450, align 4, !tbaa !9
  %452 = icmp ne i32 %451, 0
  br label %453

453:                                              ; preds = %449, %445
  %454 = phi i1 [ false, %445 ], [ %452, %449 ]
  %455 = zext i1 %454 to i32
  %456 = load i16, ptr %7, align 2, !tbaa !24
  %457 = sext i16 %456 to i32
  %458 = icmp ne i32 %457, 0
  br i1 %458, label %462, label %459

459:                                              ; preds = %453
  %460 = load i32, ptr %73, align 4, !tbaa !9
  %461 = icmp ne i32 %460, 0
  br label %462

462:                                              ; preds = %459, %453
  %463 = phi i1 [ true, %453 ], [ %461, %459 ]
  %464 = zext i1 %463 to i32
  %465 = icmp ule i32 %446, %464
  %466 = zext i1 %465 to i32
  %467 = trunc i32 %466 to i8
  %468 = load i32, ptr %6, align 4, !tbaa !9
  %469 = call signext i8 @safe_rshift_func_int8_t_s_u(i8 noundef signext %467, i32 noundef %468)
  %470 = sext i8 %469 to i32
  %471 = icmp ne i32 %470, 0
  br label %472

472:                                              ; preds = %462, %441
  %473 = phi i1 [ true, %441 ], [ %471, %462 ]
  %474 = zext i1 %473 to i32
  %475 = trunc i32 %474 to i16
  %476 = call zeroext i16 @safe_unary_minus_func_uint16_t_u(i16 noundef zeroext %475)
  %477 = zext i16 %476 to i32
  %478 = load ptr, ptr %88, align 8, !tbaa !48
  %479 = load i32, ptr %478, align 4, !tbaa !9
  %480 = and i32 %479, %477
  store i32 %480, ptr %478, align 4, !tbaa !9
  %481 = load i64, ptr %46, align 8, !tbaa !17
  %482 = trunc i64 %481 to i32
  %483 = call i32 @safe_sub_func_int32_t_s_s(i32 noundef %480, i32 noundef %482)
  %484 = load i16, ptr %5, align 2, !tbaa !24
  %485 = sext i16 %484 to i32
  %486 = icmp ne i32 %483, %485
  %487 = zext i1 %486 to i32
  %488 = load ptr, ptr @g_715, align 8, !tbaa !48
  %489 = load volatile i32, ptr %488, align 4, !tbaa !9
  %490 = or i32 %489, %487
  store volatile i32 %490, ptr %488, align 4, !tbaa !9
  %491 = load ptr, ptr @g_534, align 8, !tbaa !123
  %492 = load ptr, ptr %491, align 8, !tbaa !66
  %493 = load ptr, ptr %492, align 8, !tbaa !68
  %494 = load ptr, ptr %493, align 8, !tbaa !64
  %495 = load ptr, ptr @g_536, align 8, !tbaa !68
  store ptr %494, ptr %495, align 8, !tbaa !64
  %496 = load ptr, ptr %81, align 8, !tbaa !14
  %497 = load ptr, ptr %74, align 8, !tbaa !14
  %498 = icmp ne ptr %496, %497
  %499 = zext i1 %498 to i32
  %500 = icmp ne ptr %494, null
  %501 = zext i1 %500 to i32
  %502 = trunc i32 %501 to i8
  %503 = load i32, ptr %82, align 4, !tbaa !9
  %504 = call signext i8 @safe_rshift_func_int8_t_s_u(i8 noundef signext %502, i32 noundef %503)
  %505 = sext i8 %504 to i32
  %506 = load i32, ptr %47, align 4, !tbaa !9
  %507 = xor i32 %506, %505
  store i32 %507, ptr %47, align 4, !tbaa !9
  %508 = load i32, ptr %6, align 4, !tbaa !9
  %509 = trunc i32 %508 to i16
  %510 = load ptr, ptr @g_1146, align 8, !tbaa !56
  store i16 6, ptr %510, align 2, !tbaa !24
  %511 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %509, i16 noundef zeroext 6)
  %512 = zext i16 %511 to i32
  %513 = load i16, ptr %5, align 2, !tbaa !24
  %514 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %513, i32 noundef 5)
  %515 = sext i16 %514 to i32
  %516 = icmp ne i32 %515, 0
  br i1 %516, label %517, label %521

517:                                              ; preds = %472
  %518 = load i16, ptr %7, align 2, !tbaa !24
  %519 = sext i16 %518 to i32
  %520 = icmp ne i32 %519, 0
  br label %521

521:                                              ; preds = %517, %472
  %522 = phi i1 [ false, %472 ], [ %520, %517 ]
  %523 = zext i1 %522 to i32
  %524 = load ptr, ptr %88, align 8, !tbaa !48
  %525 = load i32, ptr %524, align 4, !tbaa !9
  %526 = xor i32 %525, %523
  store i32 %526, ptr %524, align 4, !tbaa !9
  %527 = sext i32 %526 to i64
  %528 = icmp sgt i64 %527, 1045880493
  %529 = zext i1 %528 to i32
  %530 = icmp sgt i32 %512, %529
  %531 = zext i1 %530 to i32
  %532 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %531, ptr %532, align 4, !tbaa !9
  %533 = load i64, ptr %46, align 8, !tbaa !17
  %534 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext 7, i32 noundef 6)
  %535 = load i16, ptr %75, align 2, !tbaa !24
  %536 = zext i16 %535 to i64
  %537 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %538 = load i64, ptr %537, align 8, !tbaa !17
  %539 = icmp ne i64 %536, %538
  %540 = zext i1 %539 to i32
  %541 = load i32, ptr %78, align 4, !tbaa !9
  %542 = icmp uge i32 %540, %541
  %543 = zext i1 %542 to i32
  %544 = load i32, ptr %6, align 4, !tbaa !9
  %545 = xor i32 %543, %544
  store i16 1, ptr %7, align 2, !tbaa !24
  %546 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %534, i32 noundef 1)
  %547 = zext i16 %546 to i64
  %548 = icmp ne i64 %533, %547
  %549 = zext i1 %548 to i32
  %550 = trunc i32 %549 to i8
  %551 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %552 = load i8, ptr %551, align 1, !tbaa !16
  %553 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %550, i8 noundef signext %552)
  %554 = sext i8 %553 to i32
  %555 = icmp ne i32 %554, 0
  br i1 %555, label %559, label %556

556:                                              ; preds = %521
  %557 = load i32, ptr %9, align 4, !tbaa !9
  %558 = icmp ne i32 %557, 0
  br label %559

559:                                              ; preds = %556, %521
  %560 = phi i1 [ true, %521 ], [ %558, %556 ]
  %561 = zext i1 %560 to i32
  %562 = load i16, ptr %7, align 2, !tbaa !24
  %563 = sext i16 %562 to i32
  %564 = call i32 @safe_add_func_int32_t_s_s(i32 noundef %563, i32 noundef 1)
  %565 = sext i32 %564 to i64
  %566 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %567 = load i64, ptr %566, align 8, !tbaa !17
  %568 = xor i64 %565, %567
  %569 = trunc i64 %568 to i16
  %570 = call ptr @func_83(i16 noundef signext %569)
  %571 = load ptr, ptr %89, align 8, !tbaa !58
  store ptr %570, ptr %571, align 8, !tbaa !48
  call void @llvm.lifetime.end.p0(ptr %90) #6
  call void @llvm.lifetime.end.p0(ptr %89) #6
  call void @llvm.lifetime.end.p0(ptr %88) #6
  call void @llvm.lifetime.end.p0(ptr %87) #6
  br label %615

572:                                              ; preds = %426
  call void @llvm.lifetime.start.p0(ptr %91) #6
  store i16 -27139, ptr %91, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %92) #6
  store ptr @g_38, ptr %92, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %93) #6
  store ptr null, ptr %93, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %94) #6
  store ptr %47, ptr %94, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %95) #6
  call void @llvm.lifetime.start.p0(ptr %96) #6
  store i32 0, ptr %96, align 4, !tbaa !9
  br label %573

573:                                              ; preds = %580, %572
  %574 = load i32, ptr %96, align 4, !tbaa !9
  %575 = icmp slt i32 %574, 3
  br i1 %575, label %576, label %583

576:                                              ; preds = %573
  %577 = load i32, ptr %96, align 4, !tbaa !9
  %578 = sext i32 %577 to i64
  %579 = getelementptr inbounds [3 x ptr], ptr %95, i64 0, i64 %578
  store ptr @g_1048, ptr %579, align 8, !tbaa !48
  br label %580

580:                                              ; preds = %576
  %581 = load i32, ptr %96, align 4, !tbaa !9
  %582 = add nsw i32 %581, 1
  store i32 %582, ptr %96, align 4, !tbaa !9
  br label %573, !llvm.loop !132

583:                                              ; preds = %573
  %584 = load ptr, ptr @g_1394, align 8, !tbaa !14
  store i8 -115, ptr %584, align 1, !tbaa !16
  %585 = getelementptr inbounds [3 x [6 x i32]], ptr %83, i64 0, i64 2
  %586 = getelementptr inbounds [6 x i32], ptr %585, i64 0, i64 0
  %587 = load i32, ptr %586, align 16, !tbaa !9
  %588 = trunc i32 %587 to i8
  %589 = load i16, ptr %7, align 2, !tbaa !24
  %590 = load i32, ptr %47, align 4, !tbaa !9
  %591 = trunc i32 %590 to i16
  %592 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %589, i16 noundef signext %591)
  %593 = sext i16 %592 to i32
  %594 = call zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %588, i32 noundef %593)
  %595 = zext i8 %594 to i32
  %596 = icmp sge i32 -115, %595
  %597 = zext i1 %596 to i32
  %598 = load i16, ptr %75, align 2, !tbaa !24
  %599 = load i16, ptr %7, align 2, !tbaa !24
  %600 = sext i16 %599 to i32
  %601 = load volatile ptr, ptr @g_470, align 8, !tbaa !56
  %602 = load i16, ptr %601, align 2, !tbaa !24
  %603 = zext i16 %602 to i32
  %604 = icmp sgt i32 %600, %603
  %605 = zext i1 %604 to i32
  %606 = load i16, ptr %91, align 2, !tbaa !24
  %607 = sext i16 %606 to i32
  %608 = or i32 %607, %605
  %609 = trunc i32 %608 to i16
  store i16 %609, ptr %91, align 2, !tbaa !24
  %610 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %611 = getelementptr inbounds [9 x [8 x i8]], ptr %610, i64 0, i64 6
  %612 = getelementptr inbounds [8 x i8], ptr %611, i64 0, i64 6
  %613 = load i8, ptr %612, align 2, !tbaa !16
  %614 = add i8 %613, 1
  store i8 %614, ptr %612, align 2, !tbaa !16
  call void @llvm.lifetime.end.p0(ptr %96) #6
  call void @llvm.lifetime.end.p0(ptr %95) #6
  call void @llvm.lifetime.end.p0(ptr %94) #6
  call void @llvm.lifetime.end.p0(ptr %93) #6
  call void @llvm.lifetime.end.p0(ptr %92) #6
  call void @llvm.lifetime.end.p0(ptr %91) #6
  br label %615

615:                                              ; preds = %583, %559
  %616 = load i32, ptr %78, align 4, !tbaa !9
  %617 = load volatile ptr, ptr @g_1221, align 8, !tbaa !52
  %618 = load i64, ptr %617, align 8, !tbaa !17
  %619 = icmp ne i64 %618, -1001219389585714138
  %620 = zext i1 %619 to i32
  %621 = icmp ugt i32 %616, %620
  br i1 %621, label %622, label %628

622:                                              ; preds = %615
  %623 = load ptr, ptr @g_715, align 8, !tbaa !48
  %624 = load volatile i32, ptr %623, align 4, !tbaa !9
  %625 = sext i32 %624 to i64
  %626 = xor i64 %625, 3939177779
  %627 = trunc i64 %626 to i32
  store volatile i32 %627, ptr %623, align 4, !tbaa !9
  br label %630

628:                                              ; preds = %615
  %629 = load i32, ptr %52, align 4, !tbaa !9
  store i32 %629, ptr %4, align 4
  store i32 1, ptr %45, align 4
  br label %631

630:                                              ; preds = %622
  store i32 0, ptr %45, align 4
  br label %631

631:                                              ; preds = %630, %628, %425
  call void @llvm.lifetime.end.p0(ptr %86) #6
  call void @llvm.lifetime.end.p0(ptr %85) #6
  call void @llvm.lifetime.end.p0(ptr %84) #6
  call void @llvm.lifetime.end.p0(ptr %83) #6
  call void @llvm.lifetime.end.p0(ptr %82) #6
  call void @llvm.lifetime.end.p0(ptr %81) #6
  call void @llvm.lifetime.end.p0(ptr %80) #6
  call void @llvm.lifetime.end.p0(ptr %79) #6
  %632 = load i32, ptr %45, align 4
  switch i32 %632, label %678 [
    i32 0, label %633
    i32 30, label %639
  ]

633:                                              ; preds = %631
  br label %634

634:                                              ; preds = %633
  %635 = load i16, ptr @g_1622, align 2, !tbaa !24
  %636 = zext i16 %635 to i32
  %637 = add nsw i32 %636, 1
  %638 = trunc i32 %637 to i16
  store i16 %638, ptr @g_1622, align 2, !tbaa !24
  br label %418, !llvm.loop !133

639:                                              ; preds = %631, %418
  store i32 -18, ptr @g_80, align 4, !tbaa !9
  br label %640

640:                                              ; preds = %658, %639
  %641 = load i32, ptr @g_80, align 4, !tbaa !9
  %642 = icmp eq i32 %641, 50
  br i1 %642, label %643, label %661

643:                                              ; preds = %640
  call void @llvm.lifetime.start.p0(ptr %97) #6
  store i8 -67, ptr %97, align 1, !tbaa !16
  store i8 0, ptr @g_1733, align 1, !tbaa !16
  br label %644

644:                                              ; preds = %651, %643
  %645 = load i8, ptr @g_1733, align 1, !tbaa !16
  %646 = zext i8 %645 to i32
  %647 = icmp ne i32 %646, 57
  br i1 %647, label %648, label %654

648:                                              ; preds = %644
  %649 = load i16, ptr %7, align 2, !tbaa !24
  %650 = sext i16 %649 to i32
  store i32 %650, ptr %4, align 4
  store i32 1, ptr %45, align 4
  br label %657

651:                                              ; No predecessors!
  %652 = load i8, ptr @g_1733, align 1, !tbaa !16
  %653 = call signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext %652, i8 noundef signext 1)
  store i8 %653, ptr @g_1733, align 1, !tbaa !16
  br label %644, !llvm.loop !134

654:                                              ; preds = %644
  %655 = load i8, ptr %97, align 1, !tbaa !16
  %656 = zext i8 %655 to i32
  store i32 %656, ptr %4, align 4
  store i32 1, ptr %45, align 4
  br label %657

657:                                              ; preds = %654, %648
  call void @llvm.lifetime.end.p0(ptr %97) #6
  br label %678

658:                                              ; No predecessors!
  %659 = load i32, ptr @g_80, align 4, !tbaa !9
  %660 = add i32 %659, 1
  store i32 %660, ptr @g_80, align 4, !tbaa !9
  br label %640, !llvm.loop !135

661:                                              ; preds = %640
  store i8 0, ptr @g_1733, align 1, !tbaa !16
  br label %662

662:                                              ; preds = %672, %661
  %663 = load i8, ptr @g_1733, align 1, !tbaa !16
  %664 = zext i8 %663 to i32
  %665 = icmp sle i32 %664, 1
  br i1 %665, label %666, label %677

666:                                              ; preds = %662
  call void @llvm.lifetime.start.p0(ptr %98) #6
  %667 = load i8, ptr @g_1733, align 1, !tbaa !16
  %668 = zext i8 %667 to i64
  %669 = getelementptr inbounds nuw [2 x i8], ptr @g_1459, i64 0, i64 %668
  %670 = load i8, ptr %669, align 1, !tbaa !16
  %671 = zext i8 %670 to i32
  store i32 %671, ptr %4, align 4
  store i32 1, ptr %45, align 4
  call void @llvm.lifetime.end.p0(ptr %98) #6
  br label %678

672:                                              ; No predecessors!
  %673 = load i8, ptr @g_1733, align 1, !tbaa !16
  %674 = zext i8 %673 to i32
  %675 = add nsw i32 %674, 1
  %676 = trunc i32 %675 to i8
  store i8 %676, ptr @g_1733, align 1, !tbaa !16
  br label %662, !llvm.loop !136

677:                                              ; preds = %662
  store i32 0, ptr %45, align 4
  br label %678

678:                                              ; preds = %677, %666, %657, %631
  call void @llvm.lifetime.end.p0(ptr %78) #6
  %679 = load i32, ptr %45, align 4
  switch i32 %679, label %685 [
    i32 0, label %680
  ]

680:                                              ; preds = %678
  br label %681

681:                                              ; preds = %680
  %682 = load i16, ptr @g_306, align 2, !tbaa !24
  %683 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %682, i16 noundef signext 8)
  store i16 %683, ptr @g_306, align 2, !tbaa !24
  br label %413, !llvm.loop !137

684:                                              ; preds = %413
  store i32 0, ptr %45, align 4
  br label %685

685:                                              ; preds = %684, %678
  call void @llvm.lifetime.end.p0(ptr %77) #6
  call void @llvm.lifetime.end.p0(ptr %76) #6
  call void @llvm.lifetime.end.p0(ptr %75) #6
  call void @llvm.lifetime.end.p0(ptr %74) #6
  call void @llvm.lifetime.end.p0(ptr %73) #6
  %686 = load i32, ptr %45, align 4
  switch i32 %686, label %2431 [
    i32 0, label %687
  ]

687:                                              ; preds = %685
  br label %1037

688:                                              ; preds = %397
  call void @llvm.lifetime.start.p0(ptr %99) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_129, i64 39), ptr %99, align 8, !tbaa !14
  %689 = getelementptr inbounds ptr, ptr %99, i64 1
  %690 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %691 = getelementptr inbounds [9 x [8 x i8]], ptr %690, i64 0, i64 6
  %692 = getelementptr inbounds [8 x i8], ptr %691, i64 0, i64 6
  store ptr %692, ptr %689, align 8, !tbaa !14
  %693 = getelementptr inbounds ptr, ptr %99, i64 2
  %694 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %695 = getelementptr inbounds [9 x [8 x i8]], ptr %694, i64 0, i64 6
  %696 = getelementptr inbounds [8 x i8], ptr %695, i64 0, i64 6
  store ptr %696, ptr %693, align 8, !tbaa !14
  %697 = getelementptr inbounds ptr, ptr %99, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_129, i64 39), ptr %697, align 8, !tbaa !14
  %698 = getelementptr inbounds ptr, ptr %99, i64 4
  %699 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %700 = getelementptr inbounds [9 x [8 x i8]], ptr %699, i64 0, i64 6
  %701 = getelementptr inbounds [8 x i8], ptr %700, i64 0, i64 6
  store ptr %701, ptr %698, align 8, !tbaa !14
  %702 = getelementptr inbounds ptr, ptr %99, i64 5
  %703 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %704 = getelementptr inbounds [9 x [8 x i8]], ptr %703, i64 0, i64 6
  %705 = getelementptr inbounds [8 x i8], ptr %704, i64 0, i64 6
  store ptr %705, ptr %702, align 8, !tbaa !14
  %706 = getelementptr inbounds ptr, ptr %99, i64 6
  store ptr getelementptr inbounds nuw (i8, ptr @g_129, i64 39), ptr %706, align 8, !tbaa !14
  %707 = getelementptr inbounds ptr, ptr %99, i64 7
  %708 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %709 = getelementptr inbounds [9 x [8 x i8]], ptr %708, i64 0, i64 6
  %710 = getelementptr inbounds [8 x i8], ptr %709, i64 0, i64 6
  store ptr %710, ptr %707, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %100) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %100, ptr align 4 @__const.func_16.l_2123, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %101) #6
  store ptr @g_1755, ptr %101, align 8, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %102) #6
  store i8 -1, ptr %102, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %103) #6
  store i32 -734513954, ptr %103, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %104) #6
  store i8 -49, ptr getelementptr inbounds nuw (i8, ptr @g_129, i64 39), align 1, !tbaa !16
  br i1 true, label %711, label %738

711:                                              ; preds = %688
  %712 = load i16, ptr %7, align 2, !tbaa !24
  %713 = sext i16 %712 to i64
  %714 = and i64 %713, 22
  %715 = load volatile ptr, ptr @g_1221, align 8, !tbaa !52
  %716 = load i64, ptr %715, align 8, !tbaa !17
  %717 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %714, i64 noundef %716)
  %718 = icmp ne i64 %717, 0
  br i1 %718, label %720, label %719

719:                                              ; preds = %711
  br label %720

720:                                              ; preds = %719, %711
  %721 = phi i1 [ true, %711 ], [ true, %719 ]
  %722 = zext i1 %721 to i32
  %723 = load i8, ptr %100, align 4, !tbaa !16
  %724 = sext i8 %723 to i32
  %725 = and i32 %722, %724
  %726 = sext i32 %725 to i64
  %727 = call i64 @safe_unary_minus_func_uint64_t_u(i64 noundef %726)
  %728 = trunc i64 %727 to i8
  %729 = load i16, ptr %5, align 2, !tbaa !24
  %730 = trunc i16 %729 to i8
  %731 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %728, i8 noundef signext %730)
  %732 = sext i8 %731 to i32
  %733 = call i32 @safe_add_func_int32_t_s_s(i32 noundef %732, i32 noundef -1541662605)
  %734 = sext i32 %733 to i64
  %735 = load i64, ptr %46, align 8, !tbaa !17
  %736 = and i64 %734, %735
  %737 = icmp ne i64 %736, 0
  br label %738

738:                                              ; preds = %720, %688
  %739 = phi i1 [ false, %688 ], [ %737, %720 ]
  %740 = zext i1 %739 to i32
  %741 = trunc i32 %740 to i16
  %742 = call ptr @func_83(i16 noundef signext %741)
  %743 = load volatile ptr, ptr @g_2125, align 8, !tbaa !58
  store ptr %742, ptr %743, align 8, !tbaa !48
  store i32 0, ptr @g_1048, align 4, !tbaa !9
  br label %744

744:                                              ; preds = %1025, %738
  %745 = load i32, ptr @g_1048, align 4, !tbaa !9
  %746 = icmp sle i32 %745, 4
  br i1 %746, label %747, label %1028

747:                                              ; preds = %744
  call void @llvm.lifetime.start.p0(ptr %105) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %105, ptr align 1 @__const.func_16.l_2141, i64 14, i1 false)
  call void @llvm.lifetime.start.p0(ptr %106) #6
  store i8 64, ptr %106, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %107) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %107, ptr align 16 @__const.func_16.l_2179, i64 320, i1 false)
  call void @llvm.lifetime.start.p0(ptr %108) #6
  call void @llvm.lifetime.start.p0(ptr %109) #6
  %748 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %749 = getelementptr inbounds [9 x [8 x i8]], ptr %748, i64 0, i64 6
  %750 = getelementptr inbounds [8 x i8], ptr %749, i64 0, i64 6
  %751 = load i8, ptr %750, align 2, !tbaa !16
  %752 = load ptr, ptr %13, align 8, !tbaa !68
  %753 = load ptr, ptr @g_300, align 8, !tbaa !66
  store ptr %752, ptr %753, align 8, !tbaa !68
  %754 = icmp eq ptr null, %752
  %755 = zext i1 %754 to i32
  %756 = load i8, ptr %14, align 1, !tbaa !16
  %757 = zext i8 %756 to i32
  %758 = and i32 %757, %755
  %759 = trunc i32 %758 to i8
  store i8 %759, ptr %14, align 1, !tbaa !16
  store i8 0, ptr %14, align 1, !tbaa !16
  br label %760

760:                                              ; preds = %1016, %747
  %761 = load i8, ptr %14, align 1, !tbaa !16
  %762 = zext i8 %761 to i32
  %763 = icmp sle i32 %762, 4
  br i1 %763, label %764, label %1021

764:                                              ; preds = %760
  call void @llvm.lifetime.start.p0(ptr %110) #6
  store ptr @g_1755, ptr %110, align 8, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %111) #6
  store ptr %48, ptr %111, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %112) #6
  store ptr %15, ptr %112, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %113) #6
  call void @llvm.lifetime.start.p0(ptr %114) #6
  call void @llvm.lifetime.start.p0(ptr %115) #6
  %765 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %766 = getelementptr inbounds [9 x [8 x i8]], ptr %765, i64 0, i64 8
  %767 = getelementptr inbounds [8 x i8], ptr %766, i64 0, i64 3
  %768 = load i8, ptr %767, align 1, !tbaa !16
  %769 = zext i8 %768 to i64
  %770 = icmp sge i64 %769, 52061
  %771 = zext i1 %770 to i32
  %772 = load i8, ptr %100, align 4, !tbaa !16
  %773 = sext i8 %772 to i32
  %774 = icmp eq i32 %771, %773
  %775 = zext i1 %774 to i32
  store i32 %775, ptr %15, align 4, !tbaa !9
  %776 = load i16, ptr %7, align 2, !tbaa !24
  %777 = sext i16 %776 to i32
  %778 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %779 = load i8, ptr %778, align 1, !tbaa !16
  %780 = load i16, ptr %7, align 2, !tbaa !24
  %781 = trunc i16 %780 to i8
  %782 = call signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %779, i8 noundef signext %781)
  %783 = sext i8 %782 to i32
  %784 = icmp slt i32 %777, %783
  %785 = zext i1 %784 to i32
  %786 = load i16, ptr %5, align 2, !tbaa !24
  %787 = sext i16 %786 to i32
  %788 = call i32 @safe_mod_func_uint32_t_u_u(i32 noundef %785, i32 noundef %787)
  %789 = icmp ne i32 %788, 0
  br i1 %789, label %790, label %819

790:                                              ; preds = %764
  call void @llvm.lifetime.start.p0(ptr %116) #6
  store ptr %101, ptr %116, align 8, !tbaa !140
  call void @llvm.lifetime.start.p0(ptr %117) #6
  store i32 -1003766242, ptr %117, align 4, !tbaa !9
  %791 = load ptr, ptr %101, align 8, !tbaa !138
  %792 = load ptr, ptr %116, align 8, !tbaa !140
  store ptr %791, ptr %792, align 8, !tbaa !138
  %793 = load i32, ptr %117, align 4, !tbaa !9
  %794 = icmp eq ptr %791, @g_1755
  %795 = zext i1 %794 to i32
  %796 = getelementptr inbounds [2 x [7 x i8]], ptr %105, i64 0, i64 0
  %797 = getelementptr inbounds [7 x i8], ptr %796, i64 0, i64 4
  %798 = load i8, ptr %797, align 1, !tbaa !16
  %799 = sext i8 %798 to i32
  %800 = and i32 %799, %795
  %801 = trunc i32 %800 to i8
  store i8 %801, ptr %797, align 1, !tbaa !16
  %802 = sext i8 %801 to i16
  %803 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %802, i32 noundef 5)
  %804 = sext i16 %803 to i32
  %805 = load i8, ptr %102, align 1, !tbaa !16
  %806 = sext i8 %805 to i32
  %807 = xor i32 %806, %804
  %808 = trunc i32 %807 to i8
  store i8 %808, ptr %102, align 1, !tbaa !16
  store ptr %6, ptr %53, align 8, !tbaa !48
  %809 = load ptr, ptr @g_760, align 8, !tbaa !95
  %810 = load volatile ptr, ptr %809, align 8, !tbaa !58
  store ptr %15, ptr %810, align 8, !tbaa !48
  store ptr %15, ptr %53, align 8, !tbaa !48
  %811 = load ptr, ptr @g_715, align 8, !tbaa !48
  %812 = load volatile i32, ptr %811, align 4, !tbaa !9
  %813 = icmp ne i32 %812, 0
  br i1 %813, label %814, label %815

814:                                              ; preds = %790
  store i32 50, ptr %45, align 4
  br label %816

815:                                              ; preds = %790
  store i32 0, ptr %45, align 4
  br label %816

816:                                              ; preds = %815, %814
  call void @llvm.lifetime.end.p0(ptr %117) #6
  call void @llvm.lifetime.end.p0(ptr %116) #6
  %817 = load i32, ptr %45, align 4
  switch i32 %817, label %1014 [
    i32 0, label %818
  ]

818:                                              ; preds = %816
  br label %852

819:                                              ; preds = %764
  call void @llvm.lifetime.start.p0(ptr %118) #6
  store ptr %50, ptr %118, align 8, !tbaa !48
  %820 = load i8, ptr %102, align 1, !tbaa !16
  %821 = sext i8 %820 to i32
  %822 = call signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext 123, i8 noundef signext 115)
  %823 = sext i8 %822 to i32
  %824 = icmp sgt i32 %821, %823
  %825 = zext i1 %824 to i32
  %826 = sext i32 %825 to i64
  %827 = icmp sle i64 %826, 15
  %828 = zext i1 %827 to i32
  %829 = load ptr, ptr %53, align 8, !tbaa !48
  %830 = load i32, ptr %829, align 4, !tbaa !9
  %831 = or i32 %830, %828
  store i32 %831, ptr %829, align 4, !tbaa !9
  store i32 %831, ptr %6, align 4, !tbaa !9
  %832 = trunc i32 %831 to i16
  %833 = load i16, ptr %5, align 2, !tbaa !24
  %834 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %832, i16 noundef signext %833)
  %835 = sext i16 %834 to i32
  %836 = icmp ne i32 %835, 0
  br i1 %836, label %837, label %838

837:                                              ; preds = %819
  br label %838

838:                                              ; preds = %837, %819
  %839 = phi i1 [ false, %819 ], [ true, %837 ]
  %840 = zext i1 %839 to i32
  %841 = load ptr, ptr %118, align 8, !tbaa !48
  store i32 %840, ptr %841, align 4, !tbaa !9
  %842 = load i16, ptr %7, align 2, !tbaa !24
  %843 = sext i16 %842 to i32
  %844 = or i32 %840, %843
  %845 = sext i32 %844 to i64
  %846 = icmp ugt i64 %845, 0
  %847 = zext i1 %846 to i32
  %848 = load ptr, ptr @g_715, align 8, !tbaa !48
  %849 = load volatile i32, ptr %848, align 4, !tbaa !9
  %850 = and i32 %849, %847
  store volatile i32 %850, ptr %848, align 4, !tbaa !9
  %851 = load i32, ptr %6, align 4, !tbaa !9
  store i32 %851, ptr %4, align 4
  store i32 1, ptr %45, align 4
  call void @llvm.lifetime.end.p0(ptr %118) #6
  br label %1014

852:                                              ; preds = %818
  call void @llvm.lifetime.start.p0(ptr %119) #6
  store ptr %15, ptr %119, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %120) #6
  store ptr %15, ptr %120, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %121) #6
  store ptr null, ptr %121, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %122) #6
  call void @llvm.lifetime.start.p0(ptr %123) #6
  store i32 0, ptr %123, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %124) #6
  call void @llvm.lifetime.start.p0(ptr %125) #6
  store i32 0, ptr %124, align 4, !tbaa !9
  br label %853

853:                                              ; preds = %871, %852
  %854 = load i32, ptr %124, align 4, !tbaa !9
  %855 = icmp slt i32 %854, 3
  br i1 %855, label %856, label %874

856:                                              ; preds = %853
  store i32 0, ptr %125, align 4, !tbaa !9
  br label %857

857:                                              ; preds = %867, %856
  %858 = load i32, ptr %125, align 4, !tbaa !9
  %859 = icmp slt i32 %858, 2
  br i1 %859, label %860, label %870

860:                                              ; preds = %857
  %861 = load i32, ptr %124, align 4, !tbaa !9
  %862 = sext i32 %861 to i64
  %863 = getelementptr inbounds [3 x [2 x ptr]], ptr %122, i64 0, i64 %862
  %864 = load i32, ptr %125, align 4, !tbaa !9
  %865 = sext i32 %864 to i64
  %866 = getelementptr inbounds [2 x ptr], ptr %863, i64 0, i64 %865
  store ptr %51, ptr %866, align 8, !tbaa !48
  br label %867

867:                                              ; preds = %860
  %868 = load i32, ptr %125, align 4, !tbaa !9
  %869 = add nsw i32 %868, 1
  store i32 %869, ptr %125, align 4, !tbaa !9
  br label %857, !llvm.loop !142

870:                                              ; preds = %857
  br label %871

871:                                              ; preds = %870
  %872 = load i32, ptr %124, align 4, !tbaa !9
  %873 = add nsw i32 %872, 1
  store i32 %873, ptr %124, align 4, !tbaa !9
  br label %853, !llvm.loop !143

874:                                              ; preds = %853
  %875 = load i32, ptr %123, align 4, !tbaa !9
  %876 = add i32 %875, -1
  store i32 %876, ptr %123, align 4, !tbaa !9
  %877 = load i16, ptr %5, align 2, !tbaa !24
  %878 = icmp ne i16 %877, 0
  br i1 %878, label %879, label %880

879:                                              ; preds = %874
  store i32 50, ptr %45, align 4
  br label %934

880:                                              ; preds = %874
  %881 = load i16, ptr %7, align 2, !tbaa !24
  %882 = sext i16 %881 to i32
  %883 = getelementptr inbounds [2 x [7 x i8]], ptr %105, i64 0, i64 0
  %884 = getelementptr inbounds [7 x i8], ptr %883, i64 0, i64 4
  %885 = load i8, ptr %884, align 1, !tbaa !16
  %886 = sext i8 %885 to i32
  %887 = load i16, ptr %7, align 2, !tbaa !24
  %888 = sext i16 %887 to i32
  %889 = icmp slt i32 %886, %888
  %890 = zext i1 %889 to i32
  %891 = xor i32 %882, %890
  %892 = trunc i32 %891 to i16
  %893 = call zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext 1, i16 noundef zeroext %892)
  %894 = zext i16 %893 to i32
  %895 = load volatile ptr, ptr @g_2161, align 8, !tbaa !48
  store i32 %894, ptr %895, align 4, !tbaa !9
  %896 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %897 = load ptr, ptr %896, align 8, !tbaa !64
  %898 = load ptr, ptr %897, align 8, !tbaa !56
  %899 = load i16, ptr %898, align 2, !tbaa !24
  %900 = call zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %899, i32 noundef 11)
  %901 = zext i16 %900 to i32
  %902 = icmp ne i32 %901, 0
  br i1 %902, label %903, label %919

903:                                              ; preds = %880
  %904 = load i16, ptr %5, align 2, !tbaa !24
  %905 = sext i16 %904 to i32
  %906 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %907 = getelementptr inbounds [9 x [8 x i8]], ptr %906, i64 0, i64 0
  %908 = getelementptr inbounds [8 x i8], ptr %907, i64 0, i64 7
  %909 = load i8, ptr %908, align 1, !tbaa !16
  %910 = zext i8 %909 to i32
  %911 = load volatile ptr, ptr @g_1723, align 8, !tbaa !48
  %912 = load i32, ptr %911, align 4, !tbaa !9
  %913 = and i32 %910, %912
  %914 = load ptr, ptr %53, align 8, !tbaa !48
  %915 = load i32, ptr %914, align 4, !tbaa !9
  %916 = icmp ule i32 %913, %915
  %917 = zext i1 %916 to i32
  %918 = icmp eq i32 %905, %917
  br label %919

919:                                              ; preds = %903, %880
  %920 = phi i1 [ false, %880 ], [ %918, %903 ]
  %921 = zext i1 %920 to i32
  %922 = load i16, ptr %5, align 2, !tbaa !24
  %923 = sext i16 %922 to i32
  %924 = icmp slt i32 %921, %923
  %925 = zext i1 %924 to i32
  %926 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %927 = load i8, ptr %926, align 1, !tbaa !16
  %928 = sext i8 %927 to i32
  %929 = icmp sle i32 %925, %928
  %930 = zext i1 %929 to i32
  %931 = load ptr, ptr @g_760, align 8, !tbaa !95
  %932 = load volatile ptr, ptr %931, align 8, !tbaa !58
  %933 = load ptr, ptr %932, align 8, !tbaa !48
  store i32 %930, ptr %933, align 4, !tbaa !9
  store i32 0, ptr %45, align 4
  br label %934

934:                                              ; preds = %919, %879
  call void @llvm.lifetime.end.p0(ptr %125) #6
  call void @llvm.lifetime.end.p0(ptr %124) #6
  call void @llvm.lifetime.end.p0(ptr %123) #6
  call void @llvm.lifetime.end.p0(ptr %122) #6
  call void @llvm.lifetime.end.p0(ptr %121) #6
  call void @llvm.lifetime.end.p0(ptr %120) #6
  call void @llvm.lifetime.end.p0(ptr %119) #6
  %935 = load i32, ptr %45, align 4
  switch i32 %935, label %1014 [
    i32 0, label %936
  ]

936:                                              ; preds = %934
  %937 = load i16, ptr %7, align 2, !tbaa !24
  %938 = sext i16 %937 to i64
  %939 = icmp ugt i64 0, %938
  %940 = zext i1 %939 to i32
  %941 = getelementptr inbounds [1 x [1 x [4 x ptr]]], ptr %17, i64 0, i64 0
  %942 = getelementptr inbounds [1 x [4 x ptr]], ptr %941, i64 0, i64 0
  %943 = getelementptr inbounds [4 x ptr], ptr %942, i64 0, i64 0
  %944 = load ptr, ptr %943, align 16, !tbaa !82
  %945 = icmp ne ptr getelementptr inbounds nuw (i8, ptr @g_1661, i64 40), %944
  %946 = zext i1 %945 to i32
  %947 = xor i32 %946, -1
  %948 = trunc i32 %947 to i16
  %949 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %948, i16 noundef signext 1)
  %950 = load i16, ptr %5, align 2, !tbaa !24
  %951 = sext i16 %950 to i32
  %952 = call signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext 1, i32 noundef %951)
  %953 = sext i8 %952 to i32
  %954 = load ptr, ptr @g_760, align 8, !tbaa !95
  %955 = load volatile ptr, ptr %954, align 8, !tbaa !58
  %956 = load ptr, ptr %955, align 8, !tbaa !48
  store i32 %953, ptr %956, align 4, !tbaa !9
  %957 = trunc i32 %953 to i16
  %958 = call zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext -30608, i16 noundef zeroext %957)
  %959 = zext i16 %958 to i32
  %960 = load i16, ptr %7, align 2, !tbaa !24
  %961 = sext i16 %960 to i32
  %962 = icmp ne i32 %959, %961
  %963 = zext i1 %962 to i32
  %964 = sext i32 %963 to i64
  %965 = icmp sgt i64 %964, 61588
  %966 = zext i1 %965 to i32
  br i1 false, label %967, label %968

967:                                              ; preds = %936
  br label %968

968:                                              ; preds = %967, %936
  %969 = phi i1 [ false, %936 ], [ true, %967 ]
  %970 = zext i1 %969 to i32
  %971 = load ptr, ptr %111, align 8, !tbaa !48
  store i32 %970, ptr %971, align 4, !tbaa !9
  br i1 %969, label %972, label %1011

972:                                              ; preds = %968
  %973 = load volatile ptr, ptr @g_1221, align 8, !tbaa !52
  %974 = load i64, ptr %973, align 8, !tbaa !17
  %975 = icmp ne i64 %974, 0
  br i1 %975, label %976, label %1011

976:                                              ; preds = %972
  call void @llvm.lifetime.start.p0(ptr %126) #6
  store i32 -891514562, ptr %126, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %127) #6
  call void @llvm.memset.p0.i64(ptr align 16 %127, i8 0, i64 64, i1 false)
  call void @llvm.lifetime.start.p0(ptr %128) #6
  %977 = load i16, ptr %5, align 2, !tbaa !24
  %978 = sext i16 %977 to i32
  %979 = load i32, ptr %126, align 4, !tbaa !9
  %980 = load i16, ptr %7, align 2, !tbaa !24
  %981 = sext i16 %980 to i32
  %982 = icmp sge i32 %979, %981
  %983 = zext i1 %982 to i32
  %984 = sext i32 %983 to i64
  %985 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %986 = load i64, ptr %985, align 8, !tbaa !17
  %987 = icmp eq i64 %984, %986
  %988 = zext i1 %987 to i32
  %989 = icmp ne i32 %978, %988
  %990 = zext i1 %989 to i32
  %991 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_129, i64 44), align 2, !tbaa !16
  %992 = zext i8 %991 to i64
  %993 = icmp slt i64 %992, 116
  %994 = zext i1 %993 to i32
  %995 = sext i32 %994 to i64
  %996 = xor i64 1, %995
  %997 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %998 = load i64, ptr %997, align 8, !tbaa !17
  %999 = call i64 @safe_div_func_uint64_t_u_u(i64 noundef %996, i64 noundef %998)
  %1000 = getelementptr inbounds [5 x [8 x ptr]], ptr %107, i64 0, i64 2
  %1001 = getelementptr inbounds [8 x ptr], ptr %1000, i64 0, i64 4
  %1002 = load ptr, ptr %1001, align 16, !tbaa !64
  store ptr %1002, ptr @g_2181, align 8, !tbaa !64
  store ptr %1002, ptr getelementptr inbounds nuw (i8, ptr @g_2184, i64 200), align 8, !tbaa !64
  %1003 = load ptr, ptr %53, align 8, !tbaa !48
  %1004 = load i32, ptr %1003, align 4, !tbaa !9
  %1005 = trunc i32 %1004 to i16
  %1006 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %1007 = load ptr, ptr %1006, align 8, !tbaa !56
  store i16 0, ptr %1007, align 2, !tbaa !24
  %1008 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %1005, i32 noundef 0)
  %1009 = call ptr @func_83(i16 noundef signext %1008)
  store ptr %1009, ptr %112, align 8, !tbaa !48
  %1010 = load i32, ptr %6, align 4, !tbaa !9
  store i32 %1010, ptr %4, align 4
  store i32 1, ptr %45, align 4
  call void @llvm.lifetime.end.p0(ptr %128) #6
  call void @llvm.lifetime.end.p0(ptr %127) #6
  call void @llvm.lifetime.end.p0(ptr %126) #6
  br label %1014

1011:                                             ; preds = %972, %968
  %1012 = load i8, ptr %18, align 1, !tbaa !16
  %1013 = zext i8 %1012 to i32
  store i32 %1013, ptr %4, align 4
  store i32 1, ptr %45, align 4
  br label %1014

1014:                                             ; preds = %1011, %976, %934, %838, %816
  call void @llvm.lifetime.end.p0(ptr %115) #6
  call void @llvm.lifetime.end.p0(ptr %114) #6
  call void @llvm.lifetime.end.p0(ptr %113) #6
  call void @llvm.lifetime.end.p0(ptr %112) #6
  call void @llvm.lifetime.end.p0(ptr %111) #6
  call void @llvm.lifetime.end.p0(ptr %110) #6
  %1015 = load i32, ptr %45, align 4
  switch i32 %1015, label %1022 [
    i32 50, label %1016
  ]

1016:                                             ; preds = %1014
  %1017 = load i8, ptr %14, align 1, !tbaa !16
  %1018 = zext i8 %1017 to i32
  %1019 = add nsw i32 %1018, 1
  %1020 = trunc i32 %1019 to i8
  store i8 %1020, ptr %14, align 1, !tbaa !16
  br label %760, !llvm.loop !144

1021:                                             ; preds = %760
  store i32 0, ptr %45, align 4
  br label %1022

1022:                                             ; preds = %1021, %1014
  call void @llvm.lifetime.end.p0(ptr %109) #6
  call void @llvm.lifetime.end.p0(ptr %108) #6
  call void @llvm.lifetime.end.p0(ptr %107) #6
  call void @llvm.lifetime.end.p0(ptr %106) #6
  call void @llvm.lifetime.end.p0(ptr %105) #6
  %1023 = load i32, ptr %45, align 4
  switch i32 %1023, label %1034 [
    i32 0, label %1024
  ]

1024:                                             ; preds = %1022
  br label %1025

1025:                                             ; preds = %1024
  %1026 = load i32, ptr @g_1048, align 4, !tbaa !9
  %1027 = add nsw i32 %1026, 1
  store i32 %1027, ptr @g_1048, align 4, !tbaa !9
  br label %744, !llvm.loop !145

1028:                                             ; preds = %744
  %1029 = load ptr, ptr @g_715, align 8, !tbaa !48
  %1030 = load volatile i32, ptr %1029, align 4, !tbaa !9
  %1031 = icmp ne i32 %1030, 0
  br i1 %1031, label %1032, label %1033

1032:                                             ; preds = %1028
  store i32 12, ptr %45, align 4
  br label %1034

1033:                                             ; preds = %1028
  store i32 0, ptr %45, align 4
  br label %1034

1034:                                             ; preds = %1033, %1032, %1022
  call void @llvm.lifetime.end.p0(ptr %104) #6
  call void @llvm.lifetime.end.p0(ptr %103) #6
  call void @llvm.lifetime.end.p0(ptr %102) #6
  call void @llvm.lifetime.end.p0(ptr %101) #6
  call void @llvm.lifetime.end.p0(ptr %100) #6
  call void @llvm.lifetime.end.p0(ptr %99) #6
  %1035 = load i32, ptr %45, align 4
  switch i32 %1035, label %2431 [
    i32 0, label %1036
  ]

1036:                                             ; preds = %1034
  br label %1037

1037:                                             ; preds = %1036, %687
  store ptr getelementptr inbounds nuw (i8, ptr @g_206, i64 24), ptr %20, align 8, !tbaa !58
  %1038 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %1039 = load ptr, ptr %1038, align 8, !tbaa !56
  %1040 = icmp eq ptr null, %1039
  %1041 = zext i1 %1040 to i32
  %1042 = icmp ne ptr getelementptr inbounds nuw (i8, ptr @g_206, i64 24), %19
  %1043 = zext i1 %1042 to i32
  %1044 = load volatile i32, ptr @g_1131, align 4, !tbaa !9
  %1045 = icmp eq i32 %1043, %1044
  br i1 %1045, label %1046, label %2417

1046:                                             ; preds = %1037
  call void @llvm.lifetime.start.p0(ptr %129) #6
  store i16 26516, ptr %129, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %130) #6
  store i16 0, ptr %130, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %131) #6
  store ptr @g_1166, ptr %131, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %132) #6
  store ptr %53, ptr %132, align 8, !tbaa !58
  %1047 = getelementptr inbounds ptr, ptr %132, i64 1
  store ptr %53, ptr %1047, align 8, !tbaa !58
  %1048 = getelementptr inbounds ptr, ptr %132, i64 2
  store ptr %53, ptr %1048, align 8, !tbaa !58
  %1049 = getelementptr inbounds [3 x ptr], ptr %132, i64 1
  call void @llvm.memset.p0.i64(ptr align 8 %1049, i8 0, i64 24, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1049, ptr align 8 @constinit, i64 24, i1 false), !tbaa.struct !146
  %1050 = getelementptr inbounds [3 x ptr], ptr %132, i64 2
  store ptr %53, ptr %1050, align 8, !tbaa !58
  %1051 = getelementptr inbounds ptr, ptr %1050, i64 1
  store ptr %53, ptr %1051, align 8, !tbaa !58
  %1052 = getelementptr inbounds ptr, ptr %1050, i64 2
  store ptr %53, ptr %1052, align 8, !tbaa !58
  %1053 = getelementptr inbounds [3 x ptr], ptr %132, i64 3
  call void @llvm.memset.p0.i64(ptr align 8 %1053, i8 0, i64 24, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1053, ptr align 8 @constinit.56, i64 24, i1 false), !tbaa.struct !146
  %1054 = getelementptr inbounds [3 x ptr], ptr %132, i64 4
  store ptr %53, ptr %1054, align 8, !tbaa !58
  %1055 = getelementptr inbounds ptr, ptr %1054, i64 1
  store ptr %53, ptr %1055, align 8, !tbaa !58
  %1056 = getelementptr inbounds ptr, ptr %1054, i64 2
  store ptr %53, ptr %1056, align 8, !tbaa !58
  %1057 = getelementptr inbounds [3 x ptr], ptr %132, i64 5
  call void @llvm.memset.p0.i64(ptr align 8 %1057, i8 0, i64 24, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1057, ptr align 8 @constinit.57, i64 24, i1 false), !tbaa.struct !146
  %1058 = getelementptr inbounds [3 x ptr], ptr %132, i64 6
  store ptr %53, ptr %1058, align 8, !tbaa !58
  %1059 = getelementptr inbounds ptr, ptr %1058, i64 1
  store ptr %53, ptr %1059, align 8, !tbaa !58
  %1060 = getelementptr inbounds ptr, ptr %1058, i64 2
  store ptr %53, ptr %1060, align 8, !tbaa !58
  %1061 = getelementptr inbounds [3 x ptr], ptr %132, i64 7
  call void @llvm.memset.p0.i64(ptr align 8 %1061, i8 0, i64 24, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1061, ptr align 8 @constinit.58, i64 24, i1 false), !tbaa.struct !146
  %1062 = getelementptr inbounds [3 x ptr], ptr %132, i64 8
  store ptr %53, ptr %1062, align 8, !tbaa !58
  %1063 = getelementptr inbounds ptr, ptr %1062, i64 1
  store ptr %53, ptr %1063, align 8, !tbaa !58
  %1064 = getelementptr inbounds ptr, ptr %1062, i64 2
  store ptr %53, ptr %1064, align 8, !tbaa !58
  %1065 = getelementptr inbounds [3 x ptr], ptr %132, i64 9
  call void @llvm.memset.p0.i64(ptr align 8 %1065, i8 0, i64 24, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1065, ptr align 8 @constinit.59, i64 24, i1 false), !tbaa.struct !146
  call void @llvm.lifetime.start.p0(ptr %133) #6
  store i16 -12450, ptr %133, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %134) #6
  store ptr @g_537, ptr %134, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %135) #6
  store ptr null, ptr %135, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %136) #6
  store i32 -2, ptr %136, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %137) #6
  store ptr @g_2228, ptr %137, align 8, !tbaa !75
  call void @llvm.lifetime.start.p0(ptr %138) #6
  store ptr %137, ptr %138, align 8, !tbaa !93
  call void @llvm.lifetime.start.p0(ptr %139) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %139, ptr align 16 @__const.func_16.l_2482, i64 112, i1 false)
  call void @llvm.lifetime.start.p0(ptr %140) #6
  call void @llvm.lifetime.start.p0(ptr %141) #6
  call void @llvm.lifetime.start.p0(ptr %142) #6
  %1066 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %1067 = getelementptr inbounds [9 x [8 x i8]], ptr %1066, i64 0, i64 5
  %1068 = getelementptr inbounds [8 x i8], ptr %1067, i64 0, i64 2
  %1069 = load i8, ptr %1068, align 2, !tbaa !16
  %1070 = zext i8 %1069 to i64
  %1071 = load volatile ptr, ptr @g_971, align 8, !tbaa !48
  %1072 = load i32, ptr %1071, align 4, !tbaa !9
  %1073 = load i16, ptr %5, align 2, !tbaa !24
  %1074 = sext i16 %1073 to i32
  %1075 = icmp ule i32 %1072, %1074
  %1076 = zext i1 %1075 to i32
  %1077 = trunc i32 %1076 to i16
  %1078 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext -7294, i16 noundef zeroext %1077)
  %1079 = zext i16 %1078 to i32
  %1080 = load i32, ptr %6, align 4, !tbaa !9
  %1081 = icmp sgt i32 %1079, %1080
  %1082 = zext i1 %1081 to i32
  %1083 = trunc i32 %1082 to i16
  %1084 = getelementptr inbounds [10 x [1 x i8]], ptr %58, i64 0, i64 8
  %1085 = getelementptr inbounds [1 x i8], ptr %1084, i64 0, i64 0
  %1086 = load i8, ptr %1085, align 1, !tbaa !16
  %1087 = sext i8 %1086 to i16
  %1088 = call zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext %1083, i16 noundef zeroext %1087)
  %1089 = zext i16 %1088 to i64
  %1090 = load i16, ptr %7, align 2, !tbaa !24
  %1091 = sext i16 %1090 to i64
  %1092 = call i64 @safe_div_func_int64_t_s_s(i64 noundef %1089, i64 noundef %1091)
  %1093 = icmp ne i64 %1092, 0
  br i1 %1093, label %1094, label %1097

1094:                                             ; preds = %1046
  %1095 = load i32, ptr %6, align 4, !tbaa !9
  %1096 = icmp ne i32 %1095, 0
  br label %1097

1097:                                             ; preds = %1094, %1046
  %1098 = phi i1 [ false, %1046 ], [ %1096, %1094 ]
  %1099 = zext i1 %1098 to i32
  %1100 = sext i32 %1099 to i64
  %1101 = icmp ne i64 %1100, 119
  %1102 = zext i1 %1101 to i32
  %1103 = load i32, ptr %9, align 4, !tbaa !9
  %1104 = sext i32 %1103 to i64
  %1105 = xor i64 5800243890544996280, %1104
  %1106 = load i32, ptr %6, align 4, !tbaa !9
  %1107 = sext i32 %1106 to i64
  %1108 = icmp ne i64 9, %1107
  %1109 = zext i1 %1108 to i32
  %1110 = trunc i32 %1109 to i16
  %1111 = load i16, ptr %5, align 2, !tbaa !24
  %1112 = sext i16 %1111 to i32
  %1113 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %1110, i32 noundef %1112)
  %1114 = load i8, ptr %18, align 1, !tbaa !16
  %1115 = load i16, ptr %7, align 2, !tbaa !24
  %1116 = trunc i16 %1115 to i8
  %1117 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %1114, i8 noundef signext %1116)
  %1118 = sext i8 %1117 to i32
  store i32 %1118, ptr @g_2196, align 4, !tbaa !9
  %1119 = zext i32 %1118 to i64
  %1120 = icmp eq i64 %1119, 0
  %1121 = zext i1 %1120 to i32
  %1122 = trunc i32 %1121 to i16
  %1123 = load i16, ptr %7, align 2, !tbaa !24
  %1124 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %1122, i16 noundef zeroext %1123)
  %1125 = zext i16 %1124 to i32
  %1126 = load i8, ptr %18, align 1, !tbaa !16
  %1127 = zext i8 %1126 to i32
  %1128 = icmp sle i32 %1125, %1127
  br i1 %1128, label %1133, label %1129

1129:                                             ; preds = %1097
  %1130 = load i16, ptr %7, align 2, !tbaa !24
  %1131 = sext i16 %1130 to i32
  %1132 = icmp ne i32 %1131, 0
  br label %1133

1133:                                             ; preds = %1129, %1097
  %1134 = phi i1 [ true, %1097 ], [ %1132, %1129 ]
  %1135 = zext i1 %1134 to i32
  %1136 = sext i32 %1135 to i64
  %1137 = call i64 @safe_mod_func_uint64_t_u_u(i64 noundef %1070, i64 noundef %1136)
  %1138 = icmp ne i64 %1137, 0
  br i1 %1138, label %1139, label %1309

1139:                                             ; preds = %1133
  call void @llvm.lifetime.start.p0(ptr %143) #6
  store i8 123, ptr %143, align 1, !tbaa !16
  %1140 = load ptr, ptr @g_715, align 8, !tbaa !48
  %1141 = load volatile i32, ptr %1140, align 4, !tbaa !9
  %1142 = sext i32 %1141 to i64
  %1143 = and i64 %1142, -10
  %1144 = trunc i64 %1143 to i32
  store volatile i32 %1144, ptr %1140, align 4, !tbaa !9
  %1145 = load i32, ptr %6, align 4, !tbaa !9
  %1146 = icmp ne i32 %1145, 0
  br i1 %1146, label %1147, label %1148

1147:                                             ; preds = %1139
  store i32 14, ptr %45, align 4
  br label %1306

1148:                                             ; preds = %1139
  store i16 -3, ptr @g_520, align 2, !tbaa !24
  br label %1149

1149:                                             ; preds = %1281, %1148
  %1150 = load i16, ptr @g_520, align 2, !tbaa !24
  %1151 = sext i16 %1150 to i32
  %1152 = icmp sle i32 %1151, -19
  br i1 %1152, label %1153, label %1284

1153:                                             ; preds = %1149
  call void @llvm.lifetime.start.p0(ptr %144) #6
  store ptr %47, ptr %144, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %145) #6
  store ptr %49, ptr %145, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %146) #6
  store ptr %48, ptr %146, align 8, !tbaa !48
  %1154 = getelementptr inbounds ptr, ptr %146, i64 1
  store ptr %49, ptr %1154, align 8, !tbaa !48
  %1155 = getelementptr inbounds ptr, ptr %146, i64 2
  store ptr %48, ptr %1155, align 8, !tbaa !48
  %1156 = getelementptr inbounds ptr, ptr %146, i64 3
  store ptr %49, ptr %1156, align 8, !tbaa !48
  %1157 = getelementptr inbounds ptr, ptr %146, i64 4
  store ptr %48, ptr %1157, align 8, !tbaa !48
  %1158 = getelementptr inbounds ptr, ptr %146, i64 5
  store ptr %49, ptr %1158, align 8, !tbaa !48
  %1159 = getelementptr inbounds ptr, ptr %146, i64 6
  store ptr %48, ptr %1159, align 8, !tbaa !48
  %1160 = getelementptr inbounds ptr, ptr %146, i64 7
  store ptr %49, ptr %1160, align 8, !tbaa !48
  %1161 = getelementptr inbounds ptr, ptr %146, i64 8
  store ptr %48, ptr %1161, align 8, !tbaa !48
  %1162 = getelementptr inbounds ptr, ptr %146, i64 9
  store ptr %49, ptr %1162, align 8, !tbaa !48
  %1163 = getelementptr inbounds [10 x ptr], ptr %146, i64 1
  store ptr null, ptr %1163, align 8, !tbaa !48
  %1164 = getelementptr inbounds ptr, ptr %1163, i64 1
  store ptr %49, ptr %1164, align 8, !tbaa !48
  %1165 = getelementptr inbounds ptr, ptr %1163, i64 2
  store ptr null, ptr %1165, align 8, !tbaa !48
  %1166 = getelementptr inbounds ptr, ptr %1163, i64 3
  store ptr %49, ptr %1166, align 8, !tbaa !48
  %1167 = getelementptr inbounds ptr, ptr %1163, i64 4
  store ptr null, ptr %1167, align 8, !tbaa !48
  %1168 = getelementptr inbounds ptr, ptr %1163, i64 5
  store ptr %49, ptr %1168, align 8, !tbaa !48
  %1169 = getelementptr inbounds ptr, ptr %1163, i64 6
  store ptr null, ptr %1169, align 8, !tbaa !48
  %1170 = getelementptr inbounds ptr, ptr %1163, i64 7
  store ptr %49, ptr %1170, align 8, !tbaa !48
  %1171 = getelementptr inbounds ptr, ptr %1163, i64 8
  store ptr null, ptr %1171, align 8, !tbaa !48
  %1172 = getelementptr inbounds ptr, ptr %1163, i64 9
  store ptr %49, ptr %1172, align 8, !tbaa !48
  %1173 = getelementptr inbounds [10 x ptr], ptr %146, i64 2
  store ptr %48, ptr %1173, align 8, !tbaa !48
  %1174 = getelementptr inbounds ptr, ptr %1173, i64 1
  store ptr %49, ptr %1174, align 8, !tbaa !48
  %1175 = getelementptr inbounds ptr, ptr %1173, i64 2
  store ptr %48, ptr %1175, align 8, !tbaa !48
  %1176 = getelementptr inbounds ptr, ptr %1173, i64 3
  store ptr %49, ptr %1176, align 8, !tbaa !48
  %1177 = getelementptr inbounds ptr, ptr %1173, i64 4
  store ptr %48, ptr %1177, align 8, !tbaa !48
  %1178 = getelementptr inbounds ptr, ptr %1173, i64 5
  store ptr %49, ptr %1178, align 8, !tbaa !48
  %1179 = getelementptr inbounds ptr, ptr %1173, i64 6
  store ptr %48, ptr %1179, align 8, !tbaa !48
  %1180 = getelementptr inbounds ptr, ptr %1173, i64 7
  store ptr %49, ptr %1180, align 8, !tbaa !48
  %1181 = getelementptr inbounds ptr, ptr %1173, i64 8
  store ptr %48, ptr %1181, align 8, !tbaa !48
  %1182 = getelementptr inbounds ptr, ptr %1173, i64 9
  store ptr %49, ptr %1182, align 8, !tbaa !48
  %1183 = getelementptr inbounds [10 x ptr], ptr %146, i64 3
  store ptr null, ptr %1183, align 8, !tbaa !48
  %1184 = getelementptr inbounds ptr, ptr %1183, i64 1
  store ptr %49, ptr %1184, align 8, !tbaa !48
  %1185 = getelementptr inbounds ptr, ptr %1183, i64 2
  store ptr null, ptr %1185, align 8, !tbaa !48
  %1186 = getelementptr inbounds ptr, ptr %1183, i64 3
  store ptr %49, ptr %1186, align 8, !tbaa !48
  %1187 = getelementptr inbounds ptr, ptr %1183, i64 4
  store ptr null, ptr %1187, align 8, !tbaa !48
  %1188 = getelementptr inbounds ptr, ptr %1183, i64 5
  store ptr %49, ptr %1188, align 8, !tbaa !48
  %1189 = getelementptr inbounds ptr, ptr %1183, i64 6
  store ptr null, ptr %1189, align 8, !tbaa !48
  %1190 = getelementptr inbounds ptr, ptr %1183, i64 7
  store ptr %49, ptr %1190, align 8, !tbaa !48
  %1191 = getelementptr inbounds ptr, ptr %1183, i64 8
  store ptr null, ptr %1191, align 8, !tbaa !48
  %1192 = getelementptr inbounds ptr, ptr %1183, i64 9
  store ptr %49, ptr %1192, align 8, !tbaa !48
  %1193 = getelementptr inbounds [10 x ptr], ptr %146, i64 4
  store ptr %48, ptr %1193, align 8, !tbaa !48
  %1194 = getelementptr inbounds ptr, ptr %1193, i64 1
  store ptr %49, ptr %1194, align 8, !tbaa !48
  %1195 = getelementptr inbounds ptr, ptr %1193, i64 2
  store ptr %48, ptr %1195, align 8, !tbaa !48
  %1196 = getelementptr inbounds ptr, ptr %1193, i64 3
  store ptr %49, ptr %1196, align 8, !tbaa !48
  %1197 = getelementptr inbounds ptr, ptr %1193, i64 4
  store ptr %48, ptr %1197, align 8, !tbaa !48
  %1198 = getelementptr inbounds ptr, ptr %1193, i64 5
  store ptr %49, ptr %1198, align 8, !tbaa !48
  %1199 = getelementptr inbounds ptr, ptr %1193, i64 6
  store ptr %48, ptr %1199, align 8, !tbaa !48
  %1200 = getelementptr inbounds ptr, ptr %1193, i64 7
  store ptr %49, ptr %1200, align 8, !tbaa !48
  %1201 = getelementptr inbounds ptr, ptr %1193, i64 8
  store ptr %48, ptr %1201, align 8, !tbaa !48
  %1202 = getelementptr inbounds ptr, ptr %1193, i64 9
  store ptr %49, ptr %1202, align 8, !tbaa !48
  %1203 = getelementptr inbounds [10 x ptr], ptr %146, i64 5
  store ptr null, ptr %1203, align 8, !tbaa !48
  %1204 = getelementptr inbounds ptr, ptr %1203, i64 1
  store ptr %49, ptr %1204, align 8, !tbaa !48
  %1205 = getelementptr inbounds ptr, ptr %1203, i64 2
  store ptr null, ptr %1205, align 8, !tbaa !48
  %1206 = getelementptr inbounds ptr, ptr %1203, i64 3
  store ptr %49, ptr %1206, align 8, !tbaa !48
  %1207 = getelementptr inbounds ptr, ptr %1203, i64 4
  store ptr null, ptr %1207, align 8, !tbaa !48
  %1208 = getelementptr inbounds ptr, ptr %1203, i64 5
  store ptr %49, ptr %1208, align 8, !tbaa !48
  %1209 = getelementptr inbounds ptr, ptr %1203, i64 6
  store ptr null, ptr %1209, align 8, !tbaa !48
  %1210 = getelementptr inbounds ptr, ptr %1203, i64 7
  store ptr %49, ptr %1210, align 8, !tbaa !48
  %1211 = getelementptr inbounds ptr, ptr %1203, i64 8
  store ptr null, ptr %1211, align 8, !tbaa !48
  %1212 = getelementptr inbounds ptr, ptr %1203, i64 9
  store ptr %49, ptr %1212, align 8, !tbaa !48
  %1213 = getelementptr inbounds [10 x ptr], ptr %146, i64 6
  store ptr %48, ptr %1213, align 8, !tbaa !48
  %1214 = getelementptr inbounds ptr, ptr %1213, i64 1
  store ptr %49, ptr %1214, align 8, !tbaa !48
  %1215 = getelementptr inbounds ptr, ptr %1213, i64 2
  store ptr %48, ptr %1215, align 8, !tbaa !48
  %1216 = getelementptr inbounds ptr, ptr %1213, i64 3
  store ptr %49, ptr %1216, align 8, !tbaa !48
  %1217 = getelementptr inbounds ptr, ptr %1213, i64 4
  store ptr %48, ptr %1217, align 8, !tbaa !48
  %1218 = getelementptr inbounds ptr, ptr %1213, i64 5
  store ptr %49, ptr %1218, align 8, !tbaa !48
  %1219 = getelementptr inbounds ptr, ptr %1213, i64 6
  store ptr %48, ptr %1219, align 8, !tbaa !48
  %1220 = getelementptr inbounds ptr, ptr %1213, i64 7
  store ptr %49, ptr %1220, align 8, !tbaa !48
  %1221 = getelementptr inbounds ptr, ptr %1213, i64 8
  store ptr %48, ptr %1221, align 8, !tbaa !48
  %1222 = getelementptr inbounds ptr, ptr %1213, i64 9
  store ptr %49, ptr %1222, align 8, !tbaa !48
  %1223 = getelementptr inbounds [10 x ptr], ptr %146, i64 7
  store ptr null, ptr %1223, align 8, !tbaa !48
  %1224 = getelementptr inbounds ptr, ptr %1223, i64 1
  store ptr %49, ptr %1224, align 8, !tbaa !48
  %1225 = getelementptr inbounds ptr, ptr %1223, i64 2
  store ptr null, ptr %1225, align 8, !tbaa !48
  %1226 = getelementptr inbounds ptr, ptr %1223, i64 3
  store ptr %49, ptr %1226, align 8, !tbaa !48
  %1227 = getelementptr inbounds ptr, ptr %1223, i64 4
  store ptr null, ptr %1227, align 8, !tbaa !48
  %1228 = getelementptr inbounds ptr, ptr %1223, i64 5
  store ptr %49, ptr %1228, align 8, !tbaa !48
  %1229 = getelementptr inbounds ptr, ptr %1223, i64 6
  store ptr null, ptr %1229, align 8, !tbaa !48
  %1230 = getelementptr inbounds ptr, ptr %1223, i64 7
  store ptr %49, ptr %1230, align 8, !tbaa !48
  %1231 = getelementptr inbounds ptr, ptr %1223, i64 8
  store ptr null, ptr %1231, align 8, !tbaa !48
  %1232 = getelementptr inbounds ptr, ptr %1223, i64 9
  store ptr %49, ptr %1232, align 8, !tbaa !48
  %1233 = getelementptr inbounds [10 x ptr], ptr %146, i64 8
  store ptr %48, ptr %1233, align 8, !tbaa !48
  %1234 = getelementptr inbounds ptr, ptr %1233, i64 1
  store ptr %49, ptr %1234, align 8, !tbaa !48
  %1235 = getelementptr inbounds ptr, ptr %1233, i64 2
  store ptr %48, ptr %1235, align 8, !tbaa !48
  %1236 = getelementptr inbounds ptr, ptr %1233, i64 3
  store ptr %49, ptr %1236, align 8, !tbaa !48
  %1237 = getelementptr inbounds ptr, ptr %1233, i64 4
  store ptr %48, ptr %1237, align 8, !tbaa !48
  %1238 = getelementptr inbounds ptr, ptr %1233, i64 5
  store ptr %49, ptr %1238, align 8, !tbaa !48
  %1239 = getelementptr inbounds ptr, ptr %1233, i64 6
  store ptr %48, ptr %1239, align 8, !tbaa !48
  %1240 = getelementptr inbounds ptr, ptr %1233, i64 7
  store ptr %49, ptr %1240, align 8, !tbaa !48
  %1241 = getelementptr inbounds ptr, ptr %1233, i64 8
  store ptr %48, ptr %1241, align 8, !tbaa !48
  %1242 = getelementptr inbounds ptr, ptr %1233, i64 9
  store ptr %49, ptr %1242, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %147) #6
  store ptr @g_1166, ptr %147, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %148) #6
  store ptr %147, ptr %148, align 8, !tbaa !75
  %1243 = getelementptr inbounds ptr, ptr %148, i64 1
  store ptr %147, ptr %1243, align 8, !tbaa !75
  %1244 = getelementptr inbounds ptr, ptr %148, i64 2
  store ptr %147, ptr %1244, align 8, !tbaa !75
  %1245 = getelementptr inbounds ptr, ptr %148, i64 3
  store ptr %147, ptr %1245, align 8, !tbaa !75
  %1246 = getelementptr inbounds ptr, ptr %148, i64 4
  store ptr %147, ptr %1246, align 8, !tbaa !75
  %1247 = getelementptr inbounds ptr, ptr %148, i64 5
  store ptr %147, ptr %1247, align 8, !tbaa !75
  %1248 = getelementptr inbounds ptr, ptr %148, i64 6
  store ptr %147, ptr %1248, align 8, !tbaa !75
  %1249 = getelementptr inbounds ptr, ptr %148, i64 7
  store ptr %147, ptr %1249, align 8, !tbaa !75
  call void @llvm.lifetime.start.p0(ptr %149) #6
  call void @llvm.lifetime.start.p0(ptr %150) #6
  %1250 = load i8, ptr %143, align 1, !tbaa !16
  %1251 = add i8 %1250, 1
  store i8 %1251, ptr %143, align 1, !tbaa !16
  %1252 = load i16, ptr %7, align 2, !tbaa !24
  %1253 = icmp ne i16 %1252, 0
  br i1 %1253, label %1254, label %1255

1254:                                             ; preds = %1153
  store i32 59, ptr %45, align 4
  br label %1278

1255:                                             ; preds = %1153
  %1256 = load i16, ptr %130, align 2, !tbaa !24
  %1257 = sext i16 %1256 to i32
  %1258 = icmp ne i32 %1257, 0
  br i1 %1258, label %1259, label %1272

1259:                                             ; preds = %1255
  %1260 = load ptr, ptr %131, align 8, !tbaa !50
  store ptr %1260, ptr %131, align 8, !tbaa !50
  store ptr %1260, ptr @g_2227, align 8, !tbaa !50
  store ptr %1260, ptr getelementptr inbounds nuw (i8, ptr @g_2228, i64 16), align 16, !tbaa !50
  %1261 = icmp ne ptr %1260, null
  %1262 = zext i1 %1261 to i32
  %1263 = load i16, ptr %7, align 2, !tbaa !24
  %1264 = sext i16 %1263 to i32
  %1265 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %1262, i32 noundef %1264)
  %1266 = getelementptr inbounds [1 x [10 x [3 x ptr]]], ptr %132, i64 0, i64 0
  %1267 = getelementptr inbounds [10 x [3 x ptr]], ptr %1266, i64 0, i64 3
  %1268 = getelementptr inbounds [3 x ptr], ptr %1267, i64 0, i64 2
  store ptr %53, ptr %1268, align 8, !tbaa !58
  %1269 = load ptr, ptr @g_760, align 8, !tbaa !95
  %1270 = load volatile ptr, ptr %1269, align 8, !tbaa !58
  %1271 = icmp eq ptr %53, %1270
  br label %1272

1272:                                             ; preds = %1259, %1255
  %1273 = phi i1 [ false, %1255 ], [ %1271, %1259 ]
  %1274 = zext i1 %1273 to i32
  %1275 = trunc i32 %1274 to i16
  %1276 = getelementptr inbounds [3 x [8 x i16]], ptr %59, i64 0, i64 2
  %1277 = getelementptr inbounds [8 x i16], ptr %1276, i64 0, i64 0
  store i16 %1275, ptr %1277, align 16, !tbaa !24
  store i32 0, ptr %45, align 4
  br label %1278

1278:                                             ; preds = %1272, %1254
  call void @llvm.lifetime.end.p0(ptr %150) #6
  call void @llvm.lifetime.end.p0(ptr %149) #6
  call void @llvm.lifetime.end.p0(ptr %148) #6
  call void @llvm.lifetime.end.p0(ptr %147) #6
  call void @llvm.lifetime.end.p0(ptr %146) #6
  call void @llvm.lifetime.end.p0(ptr %145) #6
  call void @llvm.lifetime.end.p0(ptr %144) #6
  %1279 = load i32, ptr %45, align 4
  switch i32 %1279, label %2444 [
    i32 0, label %1280
    i32 59, label %1281
  ]

1280:                                             ; preds = %1278
  br label %1281

1281:                                             ; preds = %1280, %1278
  %1282 = load i16, ptr @g_520, align 2, !tbaa !24
  %1283 = add i16 %1282, -1
  store i16 %1283, ptr @g_520, align 2, !tbaa !24
  br label %1149, !llvm.loop !147

1284:                                             ; preds = %1149
  %1285 = load i16, ptr %7, align 2, !tbaa !24
  %1286 = sext i16 %1285 to i32
  %1287 = call i32 @func_33(i32 noundef %1286)
  %1288 = getelementptr inbounds nuw %union.U0, ptr %151, i32 0, i32 0
  store i32 %1287, ptr %1288, align 4
  %1289 = load i8, ptr %143, align 1, !tbaa !16
  %1290 = zext i8 %1289 to i64
  %1291 = icmp sle i64 -1, %1290
  %1292 = zext i1 %1291 to i32
  %1293 = load i16, ptr %5, align 2, !tbaa !24
  %1294 = sext i16 %1293 to i64
  %1295 = or i64 %1294, 872772183
  %1296 = load i32, ptr %6, align 4, !tbaa !9
  %1297 = sext i32 %1296 to i64
  %1298 = icmp sge i64 %1295, %1297
  %1299 = zext i1 %1298 to i32
  %1300 = sext i32 %1299 to i64
  %1301 = icmp ule i64 %1300, 0
  %1302 = zext i1 %1301 to i32
  %1303 = load ptr, ptr %53, align 8, !tbaa !48
  %1304 = load i32, ptr %1303, align 4, !tbaa !9
  %1305 = xor i32 %1304, %1302
  store i32 %1305, ptr %1303, align 4, !tbaa !9
  store i32 0, ptr %45, align 4
  br label %1306

1306:                                             ; preds = %1284, %1147
  call void @llvm.lifetime.end.p0(ptr %143) #6
  %1307 = load i32, ptr %45, align 4
  switch i32 %1307, label %2414 [
    i32 0, label %1308
  ]

1308:                                             ; preds = %1306
  br label %1618

1309:                                             ; preds = %1133
  call void @llvm.lifetime.start.p0(ptr %152) #6
  store i8 -123, ptr %152, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %153) #6
  store ptr %51, ptr %153, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %154) #6
  store i16 0, ptr %154, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %155) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %155, ptr align 16 @__const.func_16.l_2285, i64 24, i1 false)
  call void @llvm.lifetime.start.p0(ptr %156) #6
  call void @llvm.lifetime.start.p0(ptr %157) #6
  %1310 = load i16, ptr getelementptr (i8, ptr @g_2183, i64 10), align 2, !tbaa !24
  %1311 = getelementptr inbounds [3 x ptr], ptr %56, i64 0, i64 0
  %1312 = icmp ne ptr @g_1928, %1311
  %1313 = zext i1 %1312 to i32
  %1314 = trunc i32 %1313 to i8
  %1315 = load i32, ptr %6, align 4, !tbaa !9
  %1316 = trunc i32 %1315 to i8
  %1317 = call zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext %1314, i8 noundef zeroext %1316)
  %1318 = load ptr, ptr %53, align 8, !tbaa !48
  %1319 = load i32, ptr %1318, align 4, !tbaa !9
  %1320 = call zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext %1317, i32 noundef %1319)
  %1321 = zext i8 %1320 to i16
  %1322 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %1310, i16 noundef zeroext %1321)
  %1323 = zext i16 %1322 to i32
  %1324 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %1325 = load i8, ptr %1324, align 1, !tbaa !16
  %1326 = sext i8 %1325 to i32
  %1327 = or i32 %1323, %1326
  %1328 = load ptr, ptr @g_1146, align 8, !tbaa !56
  %1329 = load i16, ptr %1328, align 2, !tbaa !24
  %1330 = zext i16 %1329 to i32
  %1331 = and i32 %1327, %1330
  %1332 = load i32, ptr %6, align 4, !tbaa !9
  %1333 = and i32 %1331, %1332
  %1334 = load ptr, ptr @g_2181, align 8, !tbaa !64
  %1335 = load ptr, ptr %1334, align 8, !tbaa !56
  %1336 = load i16, ptr %1335, align 2, !tbaa !24
  %1337 = load ptr, ptr @g_1146, align 8, !tbaa !56
  store i16 %1336, ptr %1337, align 2, !tbaa !24
  %1338 = zext i16 %1336 to i64
  %1339 = and i64 %1338, -5
  %1340 = icmp ne i64 %1339, 0
  br i1 %1340, label %1342, label %1341

1341:                                             ; preds = %1309
  br label %1342

1342:                                             ; preds = %1341, %1309
  %1343 = phi i1 [ true, %1309 ], [ true, %1341 ]
  %1344 = zext i1 %1343 to i32
  %1345 = load i8, ptr %18, align 1, !tbaa !16
  %1346 = zext i8 %1345 to i32
  %1347 = icmp sle i32 %1344, %1346
  br i1 %1347, label %1348, label %1445

1348:                                             ; preds = %1342
  call void @llvm.lifetime.start.p0(ptr %158) #6
  store i16 -6, ptr %158, align 2, !tbaa !24
  store i32 -5, ptr @g_51, align 4, !tbaa !16
  br label %1349

1349:                                             ; preds = %1441, %1348
  %1350 = load i32, ptr @g_51, align 4, !tbaa !16
  %1351 = icmp ne i32 %1350, 11
  br i1 %1351, label %1352, label %1444

1352:                                             ; preds = %1349
  call void @llvm.lifetime.start.p0(ptr %159) #6
  call void @llvm.lifetime.start.p0(ptr %160) #6
  call void @llvm.lifetime.start.p0(ptr %161) #6
  call void @llvm.lifetime.start.p0(ptr %162) #6
  store i32 0, ptr %161, align 4, !tbaa !9
  br label %1353

1353:                                             ; preds = %1360, %1352
  %1354 = load i32, ptr %161, align 4, !tbaa !9
  %1355 = icmp slt i32 %1354, 9
  br i1 %1355, label %1356, label %1363

1356:                                             ; preds = %1353
  %1357 = load i32, ptr %161, align 4, !tbaa !9
  %1358 = sext i32 %1357 to i64
  %1359 = getelementptr inbounds [9 x i16], ptr %159, i64 0, i64 %1358
  store i16 0, ptr %1359, align 2, !tbaa !24
  br label %1360

1360:                                             ; preds = %1356
  %1361 = load i32, ptr %161, align 4, !tbaa !9
  %1362 = add nsw i32 %1361, 1
  store i32 %1362, ptr %161, align 4, !tbaa !9
  br label %1353, !llvm.loop !148

1363:                                             ; preds = %1353
  store i32 0, ptr %161, align 4, !tbaa !9
  br label %1364

1364:                                             ; preds = %1382, %1363
  %1365 = load i32, ptr %161, align 4, !tbaa !9
  %1366 = icmp slt i32 %1365, 3
  br i1 %1366, label %1367, label %1385

1367:                                             ; preds = %1364
  store i32 0, ptr %162, align 4, !tbaa !9
  br label %1368

1368:                                             ; preds = %1378, %1367
  %1369 = load i32, ptr %162, align 4, !tbaa !9
  %1370 = icmp slt i32 %1369, 1
  br i1 %1370, label %1371, label %1381

1371:                                             ; preds = %1368
  %1372 = load i32, ptr %161, align 4, !tbaa !9
  %1373 = sext i32 %1372 to i64
  %1374 = getelementptr inbounds [3 x [1 x i32]], ptr %160, i64 0, i64 %1373
  %1375 = load i32, ptr %162, align 4, !tbaa !9
  %1376 = sext i32 %1375 to i64
  %1377 = getelementptr inbounds [1 x i32], ptr %1374, i64 0, i64 %1376
  store i32 -1, ptr %1377, align 4, !tbaa !9
  br label %1378

1378:                                             ; preds = %1371
  %1379 = load i32, ptr %162, align 4, !tbaa !9
  %1380 = add nsw i32 %1379, 1
  store i32 %1380, ptr %162, align 4, !tbaa !9
  br label %1368, !llvm.loop !149

1381:                                             ; preds = %1368
  br label %1382

1382:                                             ; preds = %1381
  %1383 = load i32, ptr %161, align 4, !tbaa !9
  %1384 = add nsw i32 %1383, 1
  store i32 %1384, ptr %161, align 4, !tbaa !9
  br label %1364, !llvm.loop !150

1385:                                             ; preds = %1364
  %1386 = getelementptr inbounds [9 x i16], ptr %159, i64 0, i64 7
  %1387 = load i16, ptr %1386, align 2, !tbaa !24
  %1388 = load ptr, ptr @g_2227, align 8, !tbaa !50
  %1389 = load ptr, ptr %1388, align 8, !tbaa !52
  %1390 = load i64, ptr %1389, align 8, !tbaa !17
  %1391 = xor i64 %1390, 0
  store i64 %1391, ptr %1389, align 8, !tbaa !17
  %1392 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %1391, i64 noundef 4)
  %1393 = load ptr, ptr @g_337, align 8, !tbaa !66
  %1394 = load ptr, ptr %1393, align 8, !tbaa !68
  %1395 = load ptr, ptr %1394, align 8, !tbaa !64
  %1396 = load ptr, ptr %1395, align 8, !tbaa !56
  %1397 = icmp ne ptr %130, %1396
  %1398 = zext i1 %1397 to i32
  %1399 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %1400 = getelementptr inbounds [9 x [8 x i8]], ptr %1399, i64 0, i64 6
  %1401 = getelementptr inbounds [8 x i8], ptr %1400, i64 0, i64 6
  %1402 = load i8, ptr %1401, align 2, !tbaa !16
  %1403 = zext i8 %1402 to i32
  %1404 = icmp sle i32 %1398, %1403
  %1405 = zext i1 %1404 to i32
  %1406 = load i32, ptr %6, align 4, !tbaa !9
  %1407 = icmp ne i32 %1405, %1406
  %1408 = zext i1 %1407 to i32
  %1409 = load i8, ptr %152, align 1, !tbaa !16
  %1410 = sext i8 %1409 to i32
  %1411 = call i32 @safe_sub_func_int32_t_s_s(i32 noundef %1408, i32 noundef %1410)
  %1412 = load i16, ptr %158, align 2, !tbaa !24
  %1413 = sext i16 %1412 to i32
  %1414 = icmp slt i32 %1411, %1413
  br i1 %1414, label %1415, label %1416

1415:                                             ; preds = %1385
  br label %1416

1416:                                             ; preds = %1415, %1385
  %1417 = phi i1 [ false, %1385 ], [ true, %1415 ]
  %1418 = zext i1 %1417 to i32
  %1419 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %1418, i32 noundef 689852776)
  %1420 = getelementptr inbounds [3 x [1 x i32]], ptr %160, i64 0, i64 0
  %1421 = getelementptr inbounds [1 x i32], ptr %1420, i64 0, i64 0
  store i32 %1419, ptr %1421, align 4, !tbaa !9
  %1422 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %1423 = load ptr, ptr %1422, align 8, !tbaa !56
  %1424 = load i16, ptr %1423, align 2, !tbaa !24
  %1425 = zext i16 %1424 to i64
  %1426 = xor i64 %1425, 7
  %1427 = load ptr, ptr %20, align 8, !tbaa !58
  %1428 = load ptr, ptr %1427, align 8, !tbaa !48
  %1429 = load i32, ptr %1428, align 4, !tbaa !9
  %1430 = zext i32 %1429 to i64
  %1431 = xor i64 %1430, %1426
  %1432 = trunc i64 %1431 to i32
  store i32 %1432, ptr %1428, align 4, !tbaa !9
  %1433 = load volatile ptr, ptr @g_963, align 8, !tbaa !88
  %1434 = load ptr, ptr %1433, align 8, !tbaa !110
  %1435 = load ptr, ptr %16, align 8, !tbaa !88
  store ptr %1434, ptr %1435, align 8, !tbaa !110
  %1436 = load ptr, ptr %53, align 8, !tbaa !48
  %1437 = load i32, ptr %1436, align 4, !tbaa !9
  %1438 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %1437, ptr %1438, align 4, !tbaa !9
  %1439 = load ptr, ptr @g_760, align 8, !tbaa !95
  %1440 = load volatile ptr, ptr %1439, align 8, !tbaa !58
  store ptr null, ptr %1440, align 8, !tbaa !48
  call void @llvm.lifetime.end.p0(ptr %162) #6
  call void @llvm.lifetime.end.p0(ptr %161) #6
  call void @llvm.lifetime.end.p0(ptr %160) #6
  call void @llvm.lifetime.end.p0(ptr %159) #6
  br label %1441

1441:                                             ; preds = %1416
  %1442 = load i32, ptr @g_51, align 4, !tbaa !16
  %1443 = add nsw i32 %1442, 1
  store i32 %1443, ptr @g_51, align 4, !tbaa !16
  br label %1349, !llvm.loop !151

1444:                                             ; preds = %1349
  call void @llvm.lifetime.end.p0(ptr %158) #6
  br label %1614

1445:                                             ; preds = %1342
  call void @llvm.lifetime.start.p0(ptr %163) #6
  store i32 -1326376045, ptr %163, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %164) #6
  call void @llvm.lifetime.start.p0(ptr %165) #6
  store i32 0, ptr %165, align 4, !tbaa !9
  br label %1446

1446:                                             ; preds = %1453, %1445
  %1447 = load i32, ptr %165, align 4, !tbaa !9
  %1448 = icmp slt i32 %1447, 3
  br i1 %1448, label %1449, label %1456

1449:                                             ; preds = %1446
  %1450 = load i32, ptr %165, align 4, !tbaa !9
  %1451 = sext i32 %1450 to i64
  %1452 = getelementptr inbounds [3 x i32], ptr %164, i64 0, i64 %1451
  store i32 758261901, ptr %1452, align 4, !tbaa !9
  br label %1453

1453:                                             ; preds = %1449
  %1454 = load i32, ptr %165, align 4, !tbaa !9
  %1455 = add nsw i32 %1454, 1
  store i32 %1455, ptr %165, align 4, !tbaa !9
  br label %1446, !llvm.loop !152

1456:                                             ; preds = %1446
  %1457 = getelementptr inbounds [9 x ptr], ptr %21, i64 0, i64 3
  %1458 = load ptr, ptr %1457, align 8, !tbaa !138
  %1459 = icmp eq ptr %1458, null
  %1460 = zext i1 %1459 to i32
  %1461 = load ptr, ptr %53, align 8, !tbaa !48
  %1462 = load i32, ptr %1461, align 4, !tbaa !9
  %1463 = and i32 %1462, %1460
  store i32 %1463, ptr %1461, align 4, !tbaa !9
  %1464 = load i8, ptr %152, align 1, !tbaa !16
  %1465 = load ptr, ptr @g_1394, align 8, !tbaa !14
  store i8 %1464, ptr %1465, align 1, !tbaa !16
  %1466 = sext i8 %1464 to i32
  %1467 = load i32, ptr %6, align 4, !tbaa !9
  %1468 = icmp ult i32 -1326376045, %1467
  %1469 = zext i1 %1468 to i32
  %1470 = trunc i32 %1469 to i8
  %1471 = call zeroext i8 @safe_unary_minus_func_uint8_t_u(i8 noundef zeroext %1470)
  %1472 = load i64, ptr %22, align 8, !tbaa !17
  %1473 = trunc i64 %1472 to i8
  %1474 = call signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext %1471, i8 noundef signext %1473)
  %1475 = sext i8 %1474 to i32
  %1476 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext -3, i32 noundef %1475)
  %1477 = zext i8 %1476 to i32
  %1478 = icmp ne i32 %1477, 0
  br i1 %1478, label %1483, label %1479

1479:                                             ; preds = %1456
  %1480 = getelementptr inbounds [3 x i32], ptr %164, i64 0, i64 1
  %1481 = load i32, ptr %1480, align 4, !tbaa !9
  %1482 = icmp ne i32 %1481, 0
  br label %1483

1483:                                             ; preds = %1479, %1456
  %1484 = phi i1 [ true, %1456 ], [ %1482, %1479 ]
  %1485 = zext i1 %1484 to i32
  %1486 = xor i32 %1466, %1485
  %1487 = load ptr, ptr @g_715, align 8, !tbaa !48
  %1488 = load volatile i32, ptr %1487, align 4, !tbaa !9
  %1489 = and i32 %1488, %1486
  store volatile i32 %1489, ptr %1487, align 4, !tbaa !9
  store ptr %15, ptr %153, align 8, !tbaa !48
  store i64 -12, ptr @g_618, align 8, !tbaa !17
  br label %1490

1490:                                             ; preds = %1608, %1483
  %1491 = load i64, ptr @g_618, align 8, !tbaa !17
  %1492 = icmp ne i64 %1491, 16
  br i1 %1492, label %1493, label %1613

1493:                                             ; preds = %1490
  call void @llvm.lifetime.start.p0(ptr %166) #6
  store i64 -5376778623029217225, ptr %166, align 8, !tbaa !17
  %1494 = load i16, ptr %7, align 2, !tbaa !24
  %1495 = sext i16 %1494 to i32
  %1496 = load i32, ptr %15, align 4, !tbaa !9
  %1497 = icmp ne i32 %1495, %1496
  %1498 = zext i1 %1497 to i32
  %1499 = load i16, ptr %5, align 2, !tbaa !24
  %1500 = load ptr, ptr @g_1551, align 8, !tbaa !52
  %1501 = load volatile i64, ptr %1500, align 8, !tbaa !17
  %1502 = load i64, ptr %166, align 8, !tbaa !17
  %1503 = icmp ugt i64 %1501, %1502
  %1504 = zext i1 %1503 to i32
  %1505 = load i16, ptr %7, align 2, !tbaa !24
  %1506 = sext i16 %1505 to i32
  %1507 = icmp ne i32 %1504, %1506
  %1508 = zext i1 %1507 to i32
  %1509 = trunc i32 %1508 to i16
  %1510 = load i16, ptr %7, align 2, !tbaa !24
  %1511 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %1509, i16 noundef signext %1510)
  %1512 = sext i16 %1511 to i32
  %1513 = icmp ne i32 %1512, 0
  br i1 %1513, label %1514, label %1518

1514:                                             ; preds = %1493
  %1515 = load ptr, ptr %53, align 8, !tbaa !48
  %1516 = load i32, ptr %1515, align 4, !tbaa !9
  %1517 = icmp ne i32 %1516, 0
  br label %1518

1518:                                             ; preds = %1514, %1493
  %1519 = phi i1 [ false, %1493 ], [ %1517, %1514 ]
  %1520 = zext i1 %1519 to i32
  %1521 = icmp sge i32 %1520, -12450
  %1522 = zext i1 %1521 to i32
  %1523 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_2183, i64 10), align 2, !tbaa !24
  %1524 = zext i16 %1523 to i32
  %1525 = xor i32 %1522, %1524
  %1526 = icmp sgt i32 %1498, %1525
  %1527 = zext i1 %1526 to i32
  %1528 = load ptr, ptr %153, align 8, !tbaa !48
  store i32 %1527, ptr %1528, align 4, !tbaa !9
  %1529 = load i32, ptr %6, align 4, !tbaa !9
  %1530 = load i32, ptr %6, align 4, !tbaa !9
  %1531 = call zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext -3, i32 noundef %1530)
  %1532 = zext i8 %1531 to i32
  %1533 = load ptr, ptr @g_715, align 8, !tbaa !48
  %1534 = load volatile i32, ptr %1533, align 4, !tbaa !9
  %1535 = call i32 @safe_div_func_uint32_t_u_u(i32 noundef %1532, i32 noundef %1534)
  %1536 = zext i32 %1535 to i64
  %1537 = load i64, ptr %166, align 8, !tbaa !17
  %1538 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %1536, i64 noundef %1537)
  %1539 = icmp sge i64 %1538, 1
  %1540 = zext i1 %1539 to i32
  %1541 = trunc i32 %1540 to i16
  %1542 = load ptr, ptr %53, align 8, !tbaa !48
  %1543 = load i32, ptr %1542, align 4, !tbaa !9
  %1544 = trunc i32 %1543 to i16
  %1545 = call zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext %1541, i16 noundef zeroext %1544)
  %1546 = icmp ne i16 %1545, 0
  %1547 = xor i1 %1546, true
  %1548 = zext i1 %1547 to i32
  %1549 = trunc i32 %1548 to i16
  %1550 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext 10420, i16 noundef zeroext %1549)
  %1551 = zext i16 %1550 to i64
  %1552 = xor i64 %1551, 138
  %1553 = load i8, ptr %14, align 1, !tbaa !16
  %1554 = zext i8 %1553 to i64
  %1555 = xor i64 %1552, %1554
  %1556 = load i16, ptr %5, align 2, !tbaa !24
  %1557 = sext i16 %1556 to i64
  %1558 = icmp ne i64 %1555, %1557
  %1559 = zext i1 %1558 to i32
  %1560 = load ptr, ptr %153, align 8, !tbaa !48
  store i32 %1559, ptr %1560, align 4, !tbaa !9
  %1561 = sext i32 %1559 to i64
  %1562 = icmp ule i64 %1561, 0
  %1563 = zext i1 %1562 to i32
  %1564 = and i32 %1529, %1563
  %1565 = load volatile ptr, ptr @g_448, align 8, !tbaa !52
  %1566 = load i64, ptr %1565, align 8, !tbaa !17
  %1567 = getelementptr inbounds [3 x i32], ptr %164, i64 0, i64 1
  %1568 = load i32, ptr %1567, align 4, !tbaa !9
  %1569 = sext i32 %1568 to i64
  %1570 = icmp eq i64 %1566, %1569
  %1571 = zext i1 %1570 to i32
  %1572 = trunc i32 %1571 to i16
  store i16 %1572, ptr %154, align 2, !tbaa !24
  %1573 = icmp eq ptr %22, null
  %1574 = zext i1 %1573 to i32
  %1575 = load i16, ptr %7, align 2, !tbaa !24
  %1576 = sext i16 %1575 to i32
  %1577 = or i32 %1574, %1576
  %1578 = icmp ne i32 %1577, 0
  br i1 %1578, label %1579, label %1583

1579:                                             ; preds = %1518
  %1580 = load i16, ptr %7, align 2, !tbaa !24
  %1581 = sext i16 %1580 to i32
  %1582 = icmp ne i32 %1581, 0
  br i1 %1582, label %1584, label %1583

1583:                                             ; preds = %1579, %1518
  br label %1584

1584:                                             ; preds = %1583, %1579
  %1585 = phi i1 [ true, %1579 ], [ true, %1583 ]
  %1586 = zext i1 %1585 to i32
  %1587 = getelementptr inbounds [3 x i32], ptr %164, i64 0, i64 1
  %1588 = load i32, ptr %1587, align 4, !tbaa !9
  %1589 = icmp sle i32 %1586, %1588
  %1590 = zext i1 %1589 to i32
  %1591 = load i64, ptr %166, align 8, !tbaa !17
  %1592 = load ptr, ptr %53, align 8, !tbaa !48
  %1593 = load i32, ptr %1592, align 4, !tbaa !9
  %1594 = getelementptr inbounds [3 x i32], ptr %164, i64 0, i64 0
  %1595 = load i32, ptr %1594, align 4, !tbaa !9
  %1596 = and i32 %1593, %1595
  %1597 = icmp ne i32 %1596, 0
  br i1 %1597, label %1598, label %1599

1598:                                             ; preds = %1584
  br label %1599

1599:                                             ; preds = %1598, %1584
  %1600 = phi i1 [ false, %1584 ], [ true, %1598 ]
  %1601 = zext i1 %1600 to i32
  %1602 = trunc i32 %1601 to i16
  %1603 = call ptr @func_83(i16 noundef signext %1602)
  %1604 = load volatile ptr, ptr @g_2284, align 8, !tbaa !58
  store ptr %1603, ptr %1604, align 8, !tbaa !48
  %1605 = getelementptr inbounds [3 x i32], ptr %24, i64 0, i64 1
  %1606 = load i32, ptr %1605, align 4, !tbaa !9
  %1607 = add i32 %1606, -1
  store i32 %1607, ptr %1605, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %166) #6
  br label %1608

1608:                                             ; preds = %1599
  %1609 = load i64, ptr @g_618, align 8, !tbaa !17
  %1610 = trunc i64 %1609 to i32
  %1611 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %1610, i32 noundef 1)
  %1612 = zext i32 %1611 to i64
  store i64 %1612, ptr @g_618, align 8, !tbaa !17
  br label %1490, !llvm.loop !153

1613:                                             ; preds = %1490
  call void @llvm.lifetime.end.p0(ptr %165) #6
  call void @llvm.lifetime.end.p0(ptr %164) #6
  call void @llvm.lifetime.end.p0(ptr %163) #6
  br label %1614

1614:                                             ; preds = %1613, %1444
  %1615 = load volatile ptr, ptr @g_759, align 8, !tbaa !60
  %1616 = load ptr, ptr %1615, align 8, !tbaa !95
  %1617 = load volatile ptr, ptr %1616, align 8, !tbaa !58
  store ptr %6, ptr %1617, align 8, !tbaa !48
  call void @llvm.lifetime.end.p0(ptr %157) #6
  call void @llvm.lifetime.end.p0(ptr %156) #6
  call void @llvm.lifetime.end.p0(ptr %155) #6
  call void @llvm.lifetime.end.p0(ptr %154) #6
  call void @llvm.lifetime.end.p0(ptr %153) #6
  call void @llvm.lifetime.end.p0(ptr %152) #6
  br label %1618

1618:                                             ; preds = %1614, %1308
  %1619 = load i16, ptr %7, align 2, !tbaa !24
  %1620 = icmp ne i16 %1619, 0
  br i1 %1620, label %1621, label %1774

1621:                                             ; preds = %1618
  call void @llvm.lifetime.start.p0(ptr %167) #6
  store i32 -10, ptr %167, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %168) #6
  store i32 1638530621, ptr %168, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %169) #6
  call void @llvm.memset.p0.i64(ptr align 16 %169, i8 -1, i64 36, i1 false)
  call void @llvm.lifetime.start.p0(ptr %170) #6
  %1622 = load i32, ptr %9, align 4, !tbaa !9
  %1623 = trunc i32 %1622 to i16
  %1624 = load i8, ptr %14, align 1, !tbaa !16
  %1625 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %1626 = load i8, ptr %1625, align 1, !tbaa !16
  %1627 = sext i8 %1626 to i32
  %1628 = call zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %1624, i32 noundef %1627)
  %1629 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %1630 = load ptr, ptr %1629, align 8, !tbaa !64
  %1631 = load ptr, ptr %1630, align 8, !tbaa !56
  %1632 = load i16, ptr %1631, align 2, !tbaa !24
  %1633 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %1623, i16 noundef signext %1632)
  %1634 = trunc i16 %1633 to i8
  %1635 = call zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext 96, i8 noundef zeroext %1634)
  %1636 = icmp ne i8 %1635, 0
  br i1 %1636, label %1637, label %1732

1637:                                             ; preds = %1621
  call void @llvm.lifetime.start.p0(ptr %171) #6
  store ptr @g_465, ptr %171, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %172) #6
  store ptr %171, ptr %172, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %173) #6
  store ptr %172, ptr %173, align 8, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %174) #6
  store i32 548740623, ptr %174, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %175) #6
  store i32 -8, ptr %175, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %176) #6
  store i32 -819229261, ptr %176, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %177) #6
  call void @llvm.lifetime.start.p0(ptr %178) #6
  store i32 0, ptr %178, align 4, !tbaa !9
  br label %1638

1638:                                             ; preds = %1645, %1637
  %1639 = load i32, ptr %178, align 4, !tbaa !9
  %1640 = icmp slt i32 %1639, 1
  br i1 %1640, label %1641, label %1648

1641:                                             ; preds = %1638
  %1642 = load i32, ptr %178, align 4, !tbaa !9
  %1643 = sext i32 %1642 to i64
  %1644 = getelementptr inbounds [1 x i32], ptr %177, i64 0, i64 %1643
  store i32 0, ptr %1644, align 4, !tbaa !9
  br label %1645

1645:                                             ; preds = %1641
  %1646 = load i32, ptr %178, align 4, !tbaa !9
  %1647 = add nsw i32 %1646, 1
  store i32 %1647, ptr %178, align 4, !tbaa !9
  br label %1638, !llvm.loop !154

1648:                                             ; preds = %1638
  store i64 0, ptr @g_618, align 8, !tbaa !17
  br label %1649

1649:                                             ; preds = %1682, %1648
  %1650 = load i64, ptr @g_618, align 8, !tbaa !17
  %1651 = icmp ult i64 %1650, 34
  br i1 %1651, label %1652, label %1685

1652:                                             ; preds = %1649
  %1653 = load i32, ptr %167, align 4, !tbaa !9
  %1654 = load volatile ptr, ptr @g_448, align 8, !tbaa !52
  %1655 = load i64, ptr %1654, align 8, !tbaa !17
  %1656 = icmp ne i64 %1655, 0
  br i1 %1656, label %1676, label %1657

1657:                                             ; preds = %1652
  %1658 = call signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext 34, i32 noundef 7)
  %1659 = sext i8 %1658 to i32
  %1660 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %1659, i32 noundef 0)
  %1661 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %1662 = load ptr, ptr %1661, align 8, !tbaa !56
  %1663 = load i16, ptr %1662, align 2, !tbaa !24
  %1664 = zext i16 %1663 to i32
  %1665 = icmp ule i32 %1660, %1664
  %1666 = zext i1 %1665 to i32
  %1667 = sext i32 %1666 to i64
  %1668 = and i64 %1667, 0
  %1669 = icmp ne i64 %1668, 0
  br i1 %1669, label %1671, label %1670

1670:                                             ; preds = %1657
  br label %1671

1671:                                             ; preds = %1670, %1657
  %1672 = phi i1 [ true, %1657 ], [ true, %1670 ]
  %1673 = zext i1 %1672 to i32
  %1674 = sext i32 %1673 to i64
  %1675 = icmp eq i64 %1674, 20862
  br label %1676

1676:                                             ; preds = %1671, %1652
  %1677 = phi i1 [ true, %1652 ], [ %1675, %1671 ]
  %1678 = zext i1 %1677 to i32
  %1679 = icmp sle i32 %1653, %1678
  %1680 = zext i1 %1679 to i32
  %1681 = load ptr, ptr %53, align 8, !tbaa !48
  store i32 %1680, ptr %1681, align 4, !tbaa !9
  br label %1682

1682:                                             ; preds = %1676
  %1683 = load i64, ptr @g_618, align 8, !tbaa !17
  %1684 = add i64 %1683, 1
  store i64 %1684, ptr @g_618, align 8, !tbaa !17
  br label %1649, !llvm.loop !155

1685:                                             ; preds = %1649
  %1686 = load volatile ptr, ptr @g_1927, align 8, !tbaa !95
  %1687 = load ptr, ptr %1686, align 8, !tbaa !58
  %1688 = load ptr, ptr %1687, align 8, !tbaa !48
  %1689 = icmp ne ptr null, %1688
  %1690 = zext i1 %1689 to i32
  %1691 = load ptr, ptr %172, align 8, !tbaa !73
  %1692 = load ptr, ptr %173, align 8, !tbaa !138
  store ptr %1691, ptr %1692, align 8, !tbaa !73
  %1693 = icmp eq ptr %1691, null
  %1694 = zext i1 %1693 to i32
  %1695 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext -659, i32 noundef 5)
  %1696 = zext i16 %1695 to i32
  store i32 %1696, ptr @g_2193, align 4, !tbaa !9
  %1697 = load i64, ptr %61, align 8, !tbaa !17
  %1698 = add i64 %1697, 1
  store i64 %1698, ptr %61, align 8, !tbaa !17
  %1699 = load i32, ptr %6, align 4, !tbaa !9
  %1700 = trunc i32 %1699 to i8
  %1701 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %1700, i32 noundef 4)
  %1702 = sext i8 %1701 to i32
  %1703 = call i32 @safe_unary_minus_func_int32_t_s(i32 noundef %1702)
  %1704 = icmp ne i32 %1703, 0
  br i1 %1704, label %1727, label %1705

1705:                                             ; preds = %1685
  %1706 = load i32, ptr %6, align 4, !tbaa !9
  %1707 = trunc i32 %1706 to i8
  %1708 = load ptr, ptr %134, align 8, !tbaa !68
  %1709 = icmp eq ptr null, %1708
  %1710 = zext i1 %1709 to i32
  %1711 = load ptr, ptr @g_337, align 8, !tbaa !66
  %1712 = load ptr, ptr %1711, align 8, !tbaa !68
  %1713 = load ptr, ptr %1712, align 8, !tbaa !64
  %1714 = load ptr, ptr %1713, align 8, !tbaa !56
  %1715 = load i16, ptr %1714, align 2, !tbaa !24
  %1716 = sext i16 %1715 to i32
  %1717 = icmp sle i32 %1710, %1716
  %1718 = zext i1 %1717 to i32
  %1719 = getelementptr inbounds [1 x i32], ptr %177, i64 0, i64 0
  %1720 = load i32, ptr %1719, align 4, !tbaa !9
  %1721 = icmp eq i32 %1718, %1720
  %1722 = zext i1 %1721 to i32
  %1723 = call signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext %1707, i32 noundef %1722)
  %1724 = load i32, ptr %6, align 4, !tbaa !9
  %1725 = load ptr, ptr %53, align 8, !tbaa !48
  store i32 %1724, ptr %1725, align 4, !tbaa !9
  %1726 = icmp ne i32 %1724, 0
  br label %1727

1727:                                             ; preds = %1705, %1685
  %1728 = phi i1 [ true, %1685 ], [ %1726, %1705 ]
  %1729 = zext i1 %1728 to i32
  %1730 = load ptr, ptr @g_760, align 8, !tbaa !95
  %1731 = load volatile ptr, ptr %1730, align 8, !tbaa !58
  store ptr %6, ptr %1731, align 8, !tbaa !48
  call void @llvm.lifetime.end.p0(ptr %178) #6
  call void @llvm.lifetime.end.p0(ptr %177) #6
  call void @llvm.lifetime.end.p0(ptr %176) #6
  call void @llvm.lifetime.end.p0(ptr %175) #6
  call void @llvm.lifetime.end.p0(ptr %174) #6
  call void @llvm.lifetime.end.p0(ptr %173) #6
  call void @llvm.lifetime.end.p0(ptr %172) #6
  call void @llvm.lifetime.end.p0(ptr %171) #6
  br label %1770

1732:                                             ; preds = %1621
  call void @llvm.lifetime.start.p0(ptr %179) #6
  store i64 6638424220657731018, ptr %179, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %180) #6
  store i32 -1256773406, ptr %180, align 4, !tbaa !9
  %1733 = load i32, ptr %167, align 4, !tbaa !9
  %1734 = icmp ne i32 %1733, 0
  br i1 %1734, label %1752, label %1735

1735:                                             ; preds = %1732
  %1736 = load i64, ptr %179, align 8, !tbaa !17
  %1737 = trunc i64 %1736 to i32
  %1738 = call i32 @safe_div_func_int32_t_s_s(i32 noundef %1737, i32 noundef -1)
  %1739 = icmp ne i32 %1738, 0
  br i1 %1739, label %1744, label %1740

1740:                                             ; preds = %1735
  %1741 = load i16, ptr %7, align 2, !tbaa !24
  %1742 = sext i16 %1741 to i32
  %1743 = icmp ne i32 %1742, 0
  br label %1744

1744:                                             ; preds = %1740, %1735
  %1745 = phi i1 [ true, %1735 ], [ %1743, %1740 ]
  %1746 = zext i1 %1745 to i32
  %1747 = trunc i32 %1746 to i16
  %1748 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %1747, i16 noundef signext 0)
  %1749 = sext i16 %1748 to i64
  %1750 = call i64 @safe_sub_func_uint64_t_u_u(i64 noundef 8, i64 noundef %1749)
  %1751 = icmp ne i64 %1750, 0
  br i1 %1751, label %1752, label %1756

1752:                                             ; preds = %1744, %1732
  %1753 = load i16, ptr %7, align 2, !tbaa !24
  %1754 = sext i16 %1753 to i32
  %1755 = icmp ne i32 %1754, 0
  br label %1756

1756:                                             ; preds = %1752, %1744
  %1757 = phi i1 [ false, %1744 ], [ %1755, %1752 ]
  %1758 = zext i1 %1757 to i32
  %1759 = load i32, ptr @g_2196, align 4, !tbaa !9
  %1760 = zext i32 %1759 to i64
  %1761 = icmp slt i64 %1760, 155
  %1762 = zext i1 %1761 to i32
  store i32 %1762, ptr %180, align 4, !tbaa !9
  %1763 = load i8, ptr @g_51, align 4, !tbaa !16
  %1764 = icmp ne i8 %1763, 0
  br i1 %1764, label %1765, label %1766

1765:                                             ; preds = %1756
  store i32 8, ptr %45, align 4
  br label %1767

1766:                                             ; preds = %1756
  store i32 0, ptr %45, align 4
  br label %1767

1767:                                             ; preds = %1766, %1765
  call void @llvm.lifetime.end.p0(ptr %180) #6
  call void @llvm.lifetime.end.p0(ptr %179) #6
  %1768 = load i32, ptr %45, align 4
  switch i32 %1768, label %1771 [
    i32 0, label %1769
  ]

1769:                                             ; preds = %1767
  br label %1770

1770:                                             ; preds = %1769, %1727
  store i32 0, ptr %45, align 4
  br label %1771

1771:                                             ; preds = %1770, %1767
  call void @llvm.lifetime.end.p0(ptr %170) #6
  call void @llvm.lifetime.end.p0(ptr %169) #6
  call void @llvm.lifetime.end.p0(ptr %168) #6
  call void @llvm.lifetime.end.p0(ptr %167) #6
  %1772 = load i32, ptr %45, align 4
  switch i32 %1772, label %2414 [
    i32 0, label %1773
  ]

1773:                                             ; preds = %1771
  br label %1840

1774:                                             ; preds = %1618
  call void @llvm.lifetime.start.p0(ptr %181) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %181, ptr align 16 @__const.func_16.l_2334, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %182) #6
  %1775 = getelementptr inbounds [3 x [8 x i16]], ptr %59, i64 0, i64 0
  %1776 = getelementptr inbounds [8 x i16], ptr %1775, i64 0, i64 5
  store ptr %1776, ptr %182, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %183) #6
  call void @llvm.lifetime.start.p0(ptr %184) #6
  %1777 = load i16, ptr %62, align 2, !tbaa !24
  %1778 = add i16 %1777, -1
  store i16 %1778, ptr %62, align 2, !tbaa !24
  %1779 = zext i16 %1777 to i32
  %1780 = load i16, ptr getelementptr (i8, ptr @g_2183, i64 10), align 2, !tbaa !24
  %1781 = load ptr, ptr @g_1146, align 8, !tbaa !56
  store i16 %1780, ptr %1781, align 2, !tbaa !24
  %1782 = zext i16 %1780 to i32
  %1783 = load i16, ptr %5, align 2, !tbaa !24
  %1784 = load ptr, ptr %182, align 8, !tbaa !56
  %1785 = load i16, ptr %1784, align 2, !tbaa !24
  %1786 = zext i16 %1785 to i64
  %1787 = or i64 %1786, 53234
  %1788 = trunc i64 %1787 to i16
  store i16 %1788, ptr %1784, align 2, !tbaa !24
  %1789 = zext i16 %1788 to i32
  %1790 = icmp eq i32 %1782, %1789
  %1791 = zext i1 %1790 to i32
  %1792 = xor i32 %1779, %1791
  %1793 = load ptr, ptr %53, align 8, !tbaa !48
  store i32 %1792, ptr %1793, align 4, !tbaa !9
  %1794 = load i16, ptr %5, align 2, !tbaa !24
  %1795 = icmp ne i16 %1794, 0
  br i1 %1795, label %1796, label %1797

1796:                                             ; preds = %1774
  store i32 14, ptr %45, align 4
  br label %1837

1797:                                             ; preds = %1774
  store i64 -20, ptr %22, align 8, !tbaa !17
  br label %1798

1798:                                             ; preds = %1833, %1797
  %1799 = load i64, ptr %22, align 8, !tbaa !17
  %1800 = icmp ne i64 %1799, 6
  br i1 %1800, label %1801, label %1836

1801:                                             ; preds = %1798
  call void @llvm.lifetime.start.p0(ptr %185) #6
  store ptr %27, ptr %185, align 8, !tbaa !93
  store i32 -2, ptr @g_1048, align 4, !tbaa !9
  br label %1802

1802:                                             ; preds = %1818, %1801
  %1803 = load i32, ptr @g_1048, align 4, !tbaa !9
  %1804 = icmp sgt i32 %1803, 9
  br i1 %1804, label %1805, label %1821

1805:                                             ; preds = %1802
  call void @llvm.lifetime.start.p0(ptr %186) #6
  %1806 = getelementptr inbounds [5 x i32], ptr %23, i64 0, i64 1
  store ptr %1806, ptr %186, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %187) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_867, i64 16), ptr %187, align 8, !tbaa !58
  %1807 = getelementptr inbounds [9 x i32], ptr %60, i64 0, i64 5
  store ptr %1807, ptr %186, align 8, !tbaa !48
  %1808 = load ptr, ptr %53, align 8, !tbaa !48
  %1809 = load i32, ptr %1808, align 4, !tbaa !9
  %1810 = trunc i32 %1809 to i16
  %1811 = call ptr @func_83(i16 noundef signext %1810)
  %1812 = load ptr, ptr %187, align 8, !tbaa !58
  store ptr %1811, ptr %1812, align 8, !tbaa !48
  %1813 = load ptr, ptr @g_715, align 8, !tbaa !48
  %1814 = load volatile i32, ptr %1813, align 4, !tbaa !9
  %1815 = sext i32 %1814 to i64
  %1816 = and i64 %1815, 509096681
  %1817 = trunc i64 %1816 to i32
  store volatile i32 %1817, ptr %1813, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %187) #6
  call void @llvm.lifetime.end.p0(ptr %186) #6
  br label %1818

1818:                                             ; preds = %1805
  %1819 = load i32, ptr @g_1048, align 4, !tbaa !9
  %1820 = add nsw i32 %1819, 1
  store i32 %1820, ptr @g_1048, align 4, !tbaa !9
  br label %1802, !llvm.loop !156

1821:                                             ; preds = %1802
  %1822 = getelementptr inbounds [4 x [6 x i16]], ptr %181, i64 0, i64 1
  %1823 = getelementptr inbounds [6 x i16], ptr %1822, i64 0, i64 4
  %1824 = load i16, ptr %1823, align 4, !tbaa !24
  %1825 = icmp ne i16 %1824, 0
  br i1 %1825, label %1826, label %1827

1826:                                             ; preds = %1821
  store i32 84, ptr %45, align 4
  br label %1830

1827:                                             ; preds = %1821
  %1828 = load ptr, ptr %27, align 8, !tbaa !75
  %1829 = load ptr, ptr %185, align 8, !tbaa !93
  store ptr %1828, ptr %1829, align 8, !tbaa !75
  store i32 0, ptr %45, align 4
  br label %1830

1830:                                             ; preds = %1827, %1826
  call void @llvm.lifetime.end.p0(ptr %185) #6
  %1831 = load i32, ptr %45, align 4
  switch i32 %1831, label %2444 [
    i32 0, label %1832
    i32 84, label %1836
  ]

1832:                                             ; preds = %1830
  br label %1833

1833:                                             ; preds = %1832
  %1834 = load i64, ptr %22, align 8, !tbaa !17
  %1835 = add nsw i64 %1834, 1
  store i64 %1835, ptr %22, align 8, !tbaa !17
  br label %1798, !llvm.loop !157

1836:                                             ; preds = %1830, %1798
  store i32 0, ptr %45, align 4
  br label %1837

1837:                                             ; preds = %1836, %1796
  call void @llvm.lifetime.end.p0(ptr %184) #6
  call void @llvm.lifetime.end.p0(ptr %183) #6
  call void @llvm.lifetime.end.p0(ptr %182) #6
  call void @llvm.lifetime.end.p0(ptr %181) #6
  %1838 = load i32, ptr %45, align 4
  switch i32 %1838, label %2414 [
    i32 0, label %1839
  ]

1839:                                             ; preds = %1837
  br label %1840

1840:                                             ; preds = %1839, %1773
  %1841 = load i16, ptr %7, align 2, !tbaa !24
  %1842 = sext i16 %1841 to i64
  %1843 = call i64 @safe_mod_func_int64_t_s_s(i64 noundef %1842, i64 noundef -1)
  %1844 = load i16, ptr %5, align 2, !tbaa !24
  %1845 = trunc i16 %1844 to i8
  %1846 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %1845, i8 noundef signext 92)
  %1847 = sext i8 %1846 to i64
  %1848 = call i64 @safe_mod_func_uint64_t_u_u(i64 noundef %1843, i64 noundef %1847)
  %1849 = icmp ne i64 %1848, 0
  br i1 %1849, label %1850, label %1855

1850:                                             ; preds = %1840
  call void @llvm.lifetime.start.p0(ptr %188) #6
  store i32 2, ptr %188, align 4, !tbaa !9
  %1851 = load i32, ptr %188, align 4, !tbaa !9
  %1852 = load ptr, ptr @g_715, align 8, !tbaa !48
  %1853 = load volatile i32, ptr %1852, align 4, !tbaa !9
  %1854 = and i32 %1853, %1851
  store volatile i32 %1854, ptr %1852, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %188) #6
  br label %2062

1855:                                             ; preds = %1840
  call void @llvm.lifetime.start.p0(ptr %189) #6
  store i64 9, ptr %189, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %190) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %190, ptr align 16 @__const.func_16.l_2364, i64 72, i1 false)
  call void @llvm.lifetime.start.p0(ptr %191) #6
  store ptr null, ptr %191, align 8, !tbaa !82
  call void @llvm.lifetime.start.p0(ptr %192) #6
  %1856 = load volatile ptr, ptr @g_2161, align 8, !tbaa !48
  %1857 = load i32, ptr %1856, align 4, !tbaa !9
  %1858 = call zeroext i16 @safe_unary_minus_func_uint16_t_u(i16 noundef zeroext 6)
  %1859 = zext i16 %1858 to i32
  %1860 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %1857, i32 noundef %1859)
  %1861 = zext i32 %1860 to i64
  %1862 = icmp ne i64 %1861, 0
  %1863 = zext i1 %1862 to i32
  %1864 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %1865 = load ptr, ptr %1864, align 8, !tbaa !64
  %1866 = load ptr, ptr %1865, align 8, !tbaa !56
  %1867 = load i16, ptr %1866, align 2, !tbaa !24
  %1868 = zext i16 %1867 to i32
  %1869 = icmp ne i32 %1863, %1868
  %1870 = zext i1 %1869 to i32
  %1871 = load i64, ptr %189, align 8, !tbaa !17
  %1872 = trunc i64 %1871 to i8
  %1873 = load i64, ptr @g_47, align 16, !tbaa !17
  %1874 = trunc i64 %1873 to i8
  %1875 = call signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext %1872, i8 noundef signext %1874)
  %1876 = icmp ne i8 %1875, 0
  br i1 %1876, label %1877, label %1921

1877:                                             ; preds = %1855
  store i16 3, ptr %7, align 2, !tbaa !24
  br label %1878

1878:                                             ; preds = %1885, %1877
  %1879 = load i16, ptr %7, align 2, !tbaa !24
  %1880 = sext i16 %1879 to i32
  %1881 = icmp sge i32 %1880, 0
  br i1 %1881, label %1882, label %1890

1882:                                             ; preds = %1878
  call void @llvm.lifetime.start.p0(ptr %193) #6
  %1883 = getelementptr inbounds [5 x i32], ptr %23, i64 0, i64 1
  %1884 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr %1883, ptr %1884, align 8, !tbaa !48
  call void @llvm.lifetime.end.p0(ptr %193) #6
  br label %1885

1885:                                             ; preds = %1882
  %1886 = load i16, ptr %7, align 2, !tbaa !24
  %1887 = sext i16 %1886 to i32
  %1888 = sub nsw i32 %1887, 1
  %1889 = trunc i32 %1888 to i16
  store i16 %1889, ptr %7, align 2, !tbaa !24
  br label %1878, !llvm.loop !158

1890:                                             ; preds = %1878
  store i32 0, ptr @g_1048, align 4, !tbaa !9
  br label %1891

1891:                                             ; preds = %1916, %1890
  %1892 = load i32, ptr @g_1048, align 4, !tbaa !9
  %1893 = icmp sge i32 %1892, -27
  br i1 %1893, label %1894, label %1919

1894:                                             ; preds = %1891
  call void @llvm.lifetime.start.p0(ptr %194) #6
  store i64 -6571161937730067454, ptr %194, align 8, !tbaa !17
  %1895 = getelementptr inbounds [9 x ptr], ptr %190, i64 0, i64 6
  %1896 = load ptr, ptr %1895, align 16, !tbaa !48
  store ptr %1896, ptr %53, align 8, !tbaa !48
  store i32 -1357917279, ptr %6, align 4, !tbaa !9
  %1897 = load ptr, ptr %135, align 8, !tbaa !64
  %1898 = load ptr, ptr %29, align 8, !tbaa !64
  %1899 = icmp ne ptr %1897, %1898
  %1900 = zext i1 %1899 to i32
  %1901 = load i64, ptr %194, align 8, !tbaa !17
  %1902 = trunc i64 %1901 to i32
  %1903 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %1900, i32 noundef %1902)
  %1904 = load i32, ptr @g_2196, align 4, !tbaa !9
  %1905 = xor i32 %1904, %1903
  store i32 %1905, ptr @g_2196, align 4, !tbaa !9
  %1906 = getelementptr inbounds [1 x [9 x [8 x i8]]], ptr %10, i64 0, i64 0
  %1907 = getelementptr inbounds [9 x [8 x i8]], ptr %1906, i64 0, i64 6
  %1908 = getelementptr inbounds [8 x i8], ptr %1907, i64 0, i64 6
  %1909 = load i8, ptr %1908, align 2, !tbaa !16
  %1910 = icmp ne i8 %1909, 0
  br i1 %1910, label %1911, label %1912

1911:                                             ; preds = %1894
  store i32 93, ptr %45, align 4
  br label %1913

1912:                                             ; preds = %1894
  store i32 0, ptr %45, align 4
  br label %1913

1913:                                             ; preds = %1912, %1911
  call void @llvm.lifetime.end.p0(ptr %194) #6
  %1914 = load i32, ptr %45, align 4
  switch i32 %1914, label %2444 [
    i32 0, label %1915
    i32 93, label %1919
  ]

1915:                                             ; preds = %1913
  br label %1916

1916:                                             ; preds = %1915
  %1917 = load i32, ptr @g_1048, align 4, !tbaa !9
  %1918 = add nsw i32 %1917, -1
  store i32 %1918, ptr @g_1048, align 4, !tbaa !9
  br label %1891, !llvm.loop !159

1919:                                             ; preds = %1913, %1891
  %1920 = load i32, ptr %6, align 4, !tbaa !9
  store i32 %1920, ptr %4, align 4
  store i32 1, ptr %45, align 4
  br label %2059

1921:                                             ; preds = %1855
  call void @llvm.lifetime.start.p0(ptr %195) #6
  store ptr %16, ptr %195, align 8, !tbaa !82
  call void @llvm.lifetime.start.p0(ptr %196) #6
  call void @llvm.lifetime.start.p0(ptr %197) #6
  store i32 0, ptr %197, align 4, !tbaa !9
  br label %1922

1922:                                             ; preds = %1929, %1921
  %1923 = load i32, ptr %197, align 4, !tbaa !9
  %1924 = icmp slt i32 %1923, 1
  br i1 %1924, label %1925, label %1932

1925:                                             ; preds = %1922
  %1926 = load i32, ptr %197, align 4, !tbaa !9
  %1927 = sext i32 %1926 to i64
  %1928 = getelementptr inbounds [1 x i32], ptr %196, i64 0, i64 %1927
  store i32 615289954, ptr %1928, align 4, !tbaa !9
  br label %1929

1929:                                             ; preds = %1925
  %1930 = load i32, ptr %197, align 4, !tbaa !9
  %1931 = add nsw i32 %1930, 1
  store i32 %1931, ptr %197, align 4, !tbaa !9
  br label %1922, !llvm.loop !160

1932:                                             ; preds = %1922
  %1933 = load ptr, ptr %191, align 8, !tbaa !82
  %1934 = load ptr, ptr %195, align 8, !tbaa !82
  %1935 = icmp eq ptr %1933, %1934
  %1936 = zext i1 %1935 to i32
  %1937 = getelementptr inbounds [1 x i32], ptr %196, i64 0, i64 0
  %1938 = load i32, ptr %1937, align 4, !tbaa !9
  %1939 = and i32 %1938, %1936
  store i32 %1939, ptr %1937, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %197) #6
  call void @llvm.lifetime.end.p0(ptr %196) #6
  call void @llvm.lifetime.end.p0(ptr %195) #6
  br label %1940

1940:                                             ; preds = %1932
  %1941 = load ptr, ptr @g_1146, align 8, !tbaa !56
  %1942 = load i16, ptr %1941, align 2, !tbaa !24
  %1943 = zext i16 %1942 to i32
  %1944 = load ptr, ptr @g_2181, align 8, !tbaa !64
  %1945 = load ptr, ptr %1944, align 8, !tbaa !56
  %1946 = load i16, ptr %1945, align 2, !tbaa !24
  %1947 = zext i16 %1946 to i32
  %1948 = xor i32 %1943, %1947
  %1949 = xor i32 %1948, -1
  %1950 = load i32, ptr @g_2193, align 4, !tbaa !9
  %1951 = and i32 %1950, %1949
  store i32 %1951, ptr @g_2193, align 4, !tbaa !9
  %1952 = load i32, ptr @g_2196, align 4, !tbaa !9
  %1953 = and i32 %1952, %1951
  store i32 %1953, ptr @g_2196, align 4, !tbaa !9
  %1954 = load ptr, ptr %53, align 8, !tbaa !48
  store i32 %1953, ptr %1954, align 4, !tbaa !9
  %1955 = trunc i32 %1953 to i8
  %1956 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %1955, i8 noundef signext 0)
  %1957 = sext i8 %1956 to i64
  %1958 = icmp ule i64 %1957, -1306231750521566374
  %1959 = zext i1 %1958 to i32
  %1960 = load i16, ptr %5, align 2, !tbaa !24
  %1961 = sext i16 %1960 to i32
  %1962 = load ptr, ptr @g_1146, align 8, !tbaa !56
  %1963 = load i16, ptr %1962, align 2, !tbaa !24
  %1964 = zext i16 %1963 to i32
  %1965 = xor i32 %1961, %1964
  %1966 = load i32, ptr %6, align 4, !tbaa !9
  %1967 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %1965, i32 noundef %1966)
  %1968 = load i32, ptr %6, align 4, !tbaa !9
  %1969 = call i32 @safe_div_func_int32_t_s_s(i32 noundef %1967, i32 noundef %1968)
  %1970 = trunc i32 %1969 to i16
  %1971 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext -12633, i16 noundef signext %1970)
  %1972 = trunc i16 %1971 to i8
  %1973 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %1972, i32 noundef 7)
  %1974 = zext i8 %1973 to i32
  %1975 = load i32, ptr %136, align 4, !tbaa !9
  %1976 = or i32 %1974, %1975
  %1977 = load i32, ptr %6, align 4, !tbaa !9
  %1978 = xor i32 %1976, %1977
  %1979 = trunc i32 %1978 to i16
  %1980 = call ptr @func_83(i16 noundef signext %1979)
  %1981 = load volatile ptr, ptr @g_2388, align 8, !tbaa !58
  store ptr %1980, ptr %1981, align 8, !tbaa !48
  store i64 26, ptr @g_618, align 8, !tbaa !17
  br label %1982

1982:                                             ; preds = %2008, %1940
  %1983 = load i64, ptr @g_618, align 8, !tbaa !17
  %1984 = icmp ne i64 %1983, 26
  br i1 %1984, label %1985, label %2013

1985:                                             ; preds = %1982
  call void @llvm.lifetime.start.p0(ptr %198) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %198, ptr align 16 @__const.func_16.l_2397, i64 1792, i1 false)
  call void @llvm.lifetime.start.p0(ptr %199) #6
  store i32 1309177925, ptr %199, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %200) #6
  store i32 3, ptr %200, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %201) #6
  call void @llvm.lifetime.start.p0(ptr %202) #6
  call void @llvm.lifetime.start.p0(ptr %203) #6
  store ptr null, ptr %32, align 8, !tbaa !48
  store i64 0, ptr %189, align 8, !tbaa !17
  br label %1986

1986:                                             ; preds = %2003, %1985
  %1987 = load i64, ptr %189, align 8, !tbaa !17
  %1988 = icmp ule i64 %1987, 1
  br i1 %1988, label %1989, label %2006

1989:                                             ; preds = %1986
  call void @llvm.lifetime.start.p0(ptr %204) #6
  store i8 -1, ptr %204, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %205) #6
  store i32 -1, ptr %205, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %206) #6
  store i32 0, ptr %206, align 4, !tbaa !9
  %1990 = getelementptr inbounds [3 x [9 x [8 x i16]]], ptr %64, i64 0, i64 1
  %1991 = getelementptr inbounds [9 x [8 x i16]], ptr %1990, i64 0, i64 7
  %1992 = getelementptr inbounds [8 x i16], ptr %1991, i64 0, i64 5
  %1993 = load i16, ptr %1992, align 2, !tbaa !24
  %1994 = add i16 %1993, 1
  store i16 %1994, ptr %1992, align 2, !tbaa !24
  %1995 = load ptr, ptr %53, align 8, !tbaa !48
  %1996 = load i32, ptr %1995, align 4, !tbaa !9
  %1997 = icmp ne i32 %1996, 0
  br i1 %1997, label %1998, label %1999

1998:                                             ; preds = %1989
  store i32 102, ptr %45, align 4
  br label %2000

1999:                                             ; preds = %1989
  store i32 0, ptr %45, align 4
  br label %2000

2000:                                             ; preds = %1999, %1998
  call void @llvm.lifetime.end.p0(ptr %206) #6
  call void @llvm.lifetime.end.p0(ptr %205) #6
  call void @llvm.lifetime.end.p0(ptr %204) #6
  %2001 = load i32, ptr %45, align 4
  switch i32 %2001, label %2444 [
    i32 0, label %2002
    i32 102, label %2006
  ]

2002:                                             ; preds = %2000
  br label %2003

2003:                                             ; preds = %2002
  %2004 = load i64, ptr %189, align 8, !tbaa !17
  %2005 = add i64 %2004, 1
  store i64 %2005, ptr %189, align 8, !tbaa !17
  br label %1986, !llvm.loop !161

2006:                                             ; preds = %2000, %1986
  %2007 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr null, ptr %2007, align 8, !tbaa !48
  call void @llvm.lifetime.end.p0(ptr %203) #6
  call void @llvm.lifetime.end.p0(ptr %202) #6
  call void @llvm.lifetime.end.p0(ptr %201) #6
  call void @llvm.lifetime.end.p0(ptr %200) #6
  call void @llvm.lifetime.end.p0(ptr %199) #6
  call void @llvm.lifetime.end.p0(ptr %198) #6
  br label %2008

2008:                                             ; preds = %2006
  %2009 = load i64, ptr @g_618, align 8, !tbaa !17
  %2010 = trunc i64 %2009 to i32
  %2011 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %2010, i32 noundef 6)
  %2012 = zext i32 %2011 to i64
  store i64 %2012, ptr @g_618, align 8, !tbaa !17
  br label %1982, !llvm.loop !162

2013:                                             ; preds = %1982
  store i16 4, ptr %62, align 2, !tbaa !24
  br label %2014

2014:                                             ; preds = %2055, %2013
  %2015 = load i16, ptr %62, align 2, !tbaa !24
  %2016 = zext i16 %2015 to i32
  %2017 = icmp ne i32 %2016, 38
  br i1 %2017, label %2018, label %2058

2018:                                             ; preds = %2014
  call void @llvm.lifetime.start.p0(ptr %207) #6
  store i16 1, ptr %207, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %208) #6
  store i32 9, ptr %208, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %209) #6
  store i32 -1484669328, ptr %209, align 4, !tbaa !9
  %2019 = load i16, ptr %207, align 2, !tbaa !24
  %2020 = add i16 %2019, 1
  store i16 %2020, ptr %207, align 2, !tbaa !24
  %2021 = load ptr, ptr @g_760, align 8, !tbaa !95
  %2022 = load volatile ptr, ptr %2021, align 8, !tbaa !58
  store ptr %6, ptr %2022, align 8, !tbaa !48
  %2023 = load i16, ptr %7, align 2, !tbaa !24
  %2024 = sext i16 %2023 to i64
  %2025 = load ptr, ptr @g_2227, align 8, !tbaa !50
  %2026 = load ptr, ptr %2025, align 8, !tbaa !52
  %2027 = load i64, ptr %2026, align 8, !tbaa !17
  %2028 = call i64 @safe_add_func_uint64_t_u_u(i64 noundef %2024, i64 noundef %2027)
  %2029 = icmp ne i64 %2028, 0
  %2030 = zext i1 %2029 to i32
  %2031 = sext i32 %2030 to i64
  %2032 = icmp slt i64 32326, %2031
  %2033 = zext i1 %2032 to i32
  %2034 = load i32, ptr %6, align 4, !tbaa !9
  %2035 = load i16, ptr %7, align 2, !tbaa !24
  %2036 = sext i16 %2035 to i32
  %2037 = load ptr, ptr %13, align 8, !tbaa !68
  %2038 = load ptr, ptr %2037, align 8, !tbaa !64
  %2039 = load ptr, ptr %2038, align 8, !tbaa !56
  %2040 = load i16, ptr %2039, align 2, !tbaa !24
  %2041 = sext i16 %2040 to i32
  %2042 = or i32 %2041, %2036
  %2043 = trunc i32 %2042 to i16
  store i16 %2043, ptr %2039, align 2, !tbaa !24
  %2044 = sext i16 %2043 to i32
  %2045 = load i32, ptr %208, align 4, !tbaa !9
  %2046 = and i32 %2045, %2044
  store i32 %2046, ptr %208, align 4, !tbaa !9
  %2047 = sext i32 %2046 to i64
  %2048 = icmp ne i64 %2047, 49554
  %2049 = zext i1 %2048 to i32
  %2050 = load i16, ptr %7, align 2, !tbaa !24
  %2051 = sext i16 %2050 to i32
  %2052 = and i32 %2049, %2051
  %2053 = load i32, ptr %209, align 4, !tbaa !9
  %2054 = xor i32 %2053, %2052
  store i32 %2054, ptr %209, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %209) #6
  call void @llvm.lifetime.end.p0(ptr %208) #6
  call void @llvm.lifetime.end.p0(ptr %207) #6
  br label %2055

2055:                                             ; preds = %2018
  %2056 = load i16, ptr %62, align 2, !tbaa !24
  %2057 = add i16 %2056, 1
  store i16 %2057, ptr %62, align 2, !tbaa !24
  br label %2014, !llvm.loop !163

2058:                                             ; preds = %2014
  store i32 0, ptr %45, align 4
  br label %2059

2059:                                             ; preds = %2058, %1919
  call void @llvm.lifetime.end.p0(ptr %192) #6
  call void @llvm.lifetime.end.p0(ptr %191) #6
  call void @llvm.lifetime.end.p0(ptr %190) #6
  call void @llvm.lifetime.end.p0(ptr %189) #6
  %2060 = load i32, ptr %45, align 4
  switch i32 %2060, label %2414 [
    i32 0, label %2061
  ]

2061:                                             ; preds = %2059
  br label %2062

2062:                                             ; preds = %2061, %1850
  %2063 = load i16, ptr %7, align 2, !tbaa !24
  %2064 = load i32, ptr %6, align 4, !tbaa !9
  %2065 = call zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %2063, i32 noundef %2064)
  %2066 = load ptr, ptr %66, align 8, !tbaa !123
  %2067 = icmp ne ptr %2066, null
  %2068 = zext i1 %2067 to i32
  %2069 = trunc i32 %2068 to i16
  %2070 = load i16, ptr %5, align 2, !tbaa !24
  %2071 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %2069, i16 noundef signext %2070)
  %2072 = load i16, ptr getelementptr (i8, ptr @g_2183, i64 10), align 2, !tbaa !24
  %2073 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %2071, i16 noundef signext %2072)
  %2074 = load i16, ptr %5, align 2, !tbaa !24
  %2075 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %2073, i16 noundef zeroext %2074)
  %2076 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %2065, i16 noundef zeroext %2075)
  %2077 = zext i16 %2076 to i32
  %2078 = load i32, ptr @g_2193, align 4, !tbaa !9
  %2079 = or i32 %2078, %2077
  store i32 %2079, ptr @g_2193, align 4, !tbaa !9
  %2080 = load ptr, ptr %53, align 8, !tbaa !48
  %2081 = load i32, ptr %2080, align 4, !tbaa !9
  %2082 = sext i32 %2081 to i64
  %2083 = and i64 %2082, 113
  %2084 = icmp ne i64 %2083, 0
  br i1 %2084, label %2085, label %2097

2085:                                             ; preds = %2062
  call void @llvm.lifetime.start.p0(ptr %210) #6
  store i8 -1, ptr %210, align 1, !tbaa !16
  %2086 = load i32, ptr %6, align 4, !tbaa !9
  %2087 = sext i32 %2086 to i64
  %2088 = and i64 %2087, 0
  %2089 = trunc i64 %2088 to i32
  store i32 %2089, ptr %6, align 4, !tbaa !9
  %2090 = load i32, ptr @g_80, align 4, !tbaa !9
  %2091 = icmp ne i32 %2090, 0
  br i1 %2091, label %2092, label %2093

2092:                                             ; preds = %2085
  store i32 8, ptr %45, align 4
  br label %2096

2093:                                             ; preds = %2085
  %2094 = load i8, ptr %210, align 1, !tbaa !16
  %2095 = sext i8 %2094 to i32
  store i32 %2095, ptr %4, align 4
  store i32 1, ptr %45, align 4
  br label %2096

2096:                                             ; preds = %2093, %2092
  call void @llvm.lifetime.end.p0(ptr %210) #6
  br label %2414

2097:                                             ; preds = %2062
  call void @llvm.lifetime.start.p0(ptr %211) #6
  store i32 -1, ptr %211, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %212) #6
  store i32 0, ptr %212, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %213) #6
  store i32 1454462205, ptr %213, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %214) #6
  store ptr null, ptr %214, align 8, !tbaa !110
  %2098 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %2099 = load i8, ptr %2098, align 1, !tbaa !16
  %2100 = load i32, ptr %6, align 4, !tbaa !9
  %2101 = load i16, ptr %5, align 2, !tbaa !24
  %2102 = sext i16 %2101 to i32
  %2103 = load i32, ptr %6, align 4, !tbaa !9
  %2104 = icmp sgt i32 %2102, %2103
  %2105 = zext i1 %2104 to i32
  %2106 = or i32 %2100, %2105
  %2107 = load i16, ptr %5, align 2, !tbaa !24
  %2108 = trunc i16 %2107 to i8
  %2109 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %2099, i8 noundef signext %2108)
  %2110 = icmp ne i8 %2109, 0
  br i1 %2110, label %2111, label %2165

2111:                                             ; preds = %2097
  store i32 0, ptr @g_2196, align 4, !tbaa !9
  br label %2112

2112:                                             ; preds = %2133, %2111
  %2113 = load i32, ptr @g_2196, align 4, !tbaa !9
  %2114 = icmp eq i32 %2113, 29
  br i1 %2114, label %2115, label %2136

2115:                                             ; preds = %2112
  call void @llvm.lifetime.start.p0(ptr %215) #6
  call void @llvm.lifetime.start.p0(ptr %216) #6
  %2116 = getelementptr inbounds [2 x ptr], ptr %215, i64 0, i64 0
  store ptr %2116, ptr %216, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %217) #6
  store i32 0, ptr %217, align 4, !tbaa !9
  br label %2117

2117:                                             ; preds = %2124, %2115
  %2118 = load i32, ptr %217, align 4, !tbaa !9
  %2119 = icmp slt i32 %2118, 2
  br i1 %2119, label %2120, label %2127

2120:                                             ; preds = %2117
  %2121 = load i32, ptr %217, align 4, !tbaa !9
  %2122 = sext i32 %2121 to i64
  %2123 = getelementptr inbounds [2 x ptr], ptr %215, i64 0, i64 %2122
  store ptr null, ptr %2123, align 8, !tbaa !48
  br label %2124

2124:                                             ; preds = %2120
  %2125 = load i32, ptr %217, align 4, !tbaa !9
  %2126 = add nsw i32 %2125, 1
  store i32 %2126, ptr %217, align 4, !tbaa !9
  br label %2117, !llvm.loop !164

2127:                                             ; preds = %2117
  %2128 = load i32, ptr %33, align 4, !tbaa !9
  %2129 = add i32 %2128, -1
  store i32 %2129, ptr %33, align 4, !tbaa !9
  %2130 = getelementptr inbounds [2 x ptr], ptr %215, i64 0, i64 0
  %2131 = load ptr, ptr %2130, align 16, !tbaa !48
  %2132 = load ptr, ptr %216, align 8, !tbaa !58
  store ptr %2131, ptr %2132, align 8, !tbaa !48
  call void @llvm.lifetime.end.p0(ptr %217) #6
  call void @llvm.lifetime.end.p0(ptr %216) #6
  call void @llvm.lifetime.end.p0(ptr %215) #6
  br label %2133

2133:                                             ; preds = %2127
  %2134 = load i32, ptr @g_2196, align 4, !tbaa !9
  %2135 = add i32 %2134, 1
  store i32 %2135, ptr @g_2196, align 4, !tbaa !9
  br label %2112, !llvm.loop !165

2136:                                             ; preds = %2112
  store i32 0, ptr %136, align 4, !tbaa !9
  br label %2137

2137:                                             ; preds = %2142, %2136
  %2138 = load i32, ptr %136, align 4, !tbaa !9
  %2139 = icmp uge i32 %2138, 28
  br i1 %2139, label %2140, label %2147

2140:                                             ; preds = %2137
  store i32 -469364047, ptr %6, align 4, !tbaa !9
  %2141 = load ptr, ptr %53, align 8, !tbaa !48
  store i32 -469364047, ptr %2141, align 4, !tbaa !9
  br label %2142

2142:                                             ; preds = %2140
  %2143 = load i32, ptr %136, align 4, !tbaa !9
  %2144 = trunc i32 %2143 to i16
  %2145 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %2144, i16 noundef signext 2)
  %2146 = sext i16 %2145 to i32
  store i32 %2146, ptr %136, align 4, !tbaa !9
  br label %2137, !llvm.loop !166

2147:                                             ; preds = %2137
  store i64 0, ptr %22, align 8, !tbaa !17
  br label %2148

2148:                                             ; preds = %2161, %2147
  %2149 = load i64, ptr %22, align 8, !tbaa !17
  %2150 = icmp sle i64 %2149, 2
  br i1 %2150, label %2151, label %2164

2151:                                             ; preds = %2148
  call void @llvm.lifetime.start.p0(ptr %218) #6
  %2152 = load i64, ptr %22, align 8, !tbaa !17
  %2153 = getelementptr inbounds [3 x i32], ptr %24, i64 0, i64 %2152
  %2154 = load i32, ptr %2153, align 4, !tbaa !9
  %2155 = icmp ne i32 %2154, 0
  br i1 %2155, label %2156, label %2157

2156:                                             ; preds = %2151
  store i32 117, ptr %45, align 4
  br label %2158

2157:                                             ; preds = %2151
  store i32 0, ptr %45, align 4
  br label %2158

2158:                                             ; preds = %2157, %2156
  call void @llvm.lifetime.end.p0(ptr %218) #6
  %2159 = load i32, ptr %45, align 4
  switch i32 %2159, label %2444 [
    i32 0, label %2160
    i32 117, label %2164
  ]

2160:                                             ; preds = %2158
  br label %2161

2161:                                             ; preds = %2160
  %2162 = load i64, ptr %22, align 8, !tbaa !17
  %2163 = add nsw i64 %2162, 1
  store i64 %2163, ptr %22, align 8, !tbaa !17
  br label %2148, !llvm.loop !167

2164:                                             ; preds = %2158, %2148
  br label %2167

2165:                                             ; preds = %2097
  %2166 = load i32, ptr %6, align 4, !tbaa !9
  store i32 %2166, ptr %4, align 4
  store i32 1, ptr %45, align 4
  br label %2410

2167:                                             ; preds = %2164
  %2168 = load i16, ptr %7, align 2, !tbaa !24
  %2169 = load ptr, ptr %11, align 8, !tbaa !56
  store i16 %2168, ptr %2169, align 2, !tbaa !24
  %2170 = icmp ne i16 %2168, 0
  br i1 %2170, label %2171, label %2238

2171:                                             ; preds = %2167
  call void @llvm.lifetime.start.p0(ptr %219) #6
  %2172 = getelementptr inbounds [3 x i32], ptr %24, i64 0, i64 1
  store ptr %2172, ptr %219, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %220) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %220, ptr align 16 @__const.func_16.l_2449, i64 432, i1 false)
  call void @llvm.lifetime.start.p0(ptr %221) #6
  call void @llvm.lifetime.start.p0(ptr %222) #6
  call void @llvm.lifetime.start.p0(ptr %223) #6
  %2173 = load ptr, ptr %53, align 8, !tbaa !48
  %2174 = load i32, ptr %2173, align 4, !tbaa !9
  %2175 = load ptr, ptr %219, align 8, !tbaa !48
  %2176 = icmp eq ptr %2175, %52
  %2177 = zext i1 %2176 to i32
  %2178 = sext i32 %2177 to i64
  %2179 = call i64 @safe_sub_func_uint64_t_u_u(i64 noundef %2178, i64 noundef -1053879496134817869)
  %2180 = trunc i64 %2179 to i8
  %2181 = load i32, ptr %6, align 4, !tbaa !9
  %2182 = trunc i32 %2181 to i8
  %2183 = call signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext %2180, i8 noundef signext %2182)
  %2184 = sext i8 %2183 to i32
  %2185 = icmp ne i32 %2184, 0
  br i1 %2185, label %2186, label %2190

2186:                                             ; preds = %2171
  %2187 = load i16, ptr %7, align 2, !tbaa !24
  %2188 = sext i16 %2187 to i32
  %2189 = icmp ne i32 %2188, 0
  br label %2190

2190:                                             ; preds = %2186, %2171
  %2191 = phi i1 [ false, %2171 ], [ %2189, %2186 ]
  %2192 = zext i1 %2191 to i32
  %2193 = icmp ne i32 %2174, %2192
  br i1 %2193, label %2194, label %2207

2194:                                             ; preds = %2190
  call void @llvm.lifetime.start.p0(ptr %224) #6
  store i64 -2696281243085906312, ptr %224, align 8, !tbaa !17
  %2195 = load volatile ptr, ptr @g_2442, align 8, !tbaa !77
  store ptr @g_1661, ptr %2195, align 8, !tbaa !82
  %2196 = load i64, ptr %34, align 8, !tbaa !17
  %2197 = icmp ne i64 %2196, 0
  br i1 %2197, label %2198, label %2199

2198:                                             ; preds = %2194
  store i32 12, ptr %45, align 4
  br label %2204

2199:                                             ; preds = %2194
  %2200 = load i64, ptr %224, align 8, !tbaa !17
  %2201 = xor i64 %2200, -1
  %2202 = load ptr, ptr @g_2227, align 8, !tbaa !50
  %2203 = load ptr, ptr %2202, align 8, !tbaa !52
  store i64 %2201, ptr %2203, align 8, !tbaa !17
  store i32 0, ptr %45, align 4
  br label %2204

2204:                                             ; preds = %2199, %2198
  call void @llvm.lifetime.end.p0(ptr %224) #6
  %2205 = load i32, ptr %45, align 4
  switch i32 %2205, label %2235 [
    i32 0, label %2206
  ]

2206:                                             ; preds = %2204
  br label %2219

2207:                                             ; preds = %2190
  call void @llvm.lifetime.start.p0(ptr %225) #6
  store i8 6, ptr %225, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %226) #6
  store i32 -1406113041, ptr %226, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %227) #6
  store i32 562849022, ptr %227, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %228) #6
  store i32 -682944340, ptr %228, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %229) #6
  store i32 1, ptr %229, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %230) #6
  store i32 -3, ptr %230, align 4, !tbaa !9
  %2208 = load i16, ptr %7, align 2, !tbaa !24
  %2209 = icmp ne i16 %2208, 0
  br i1 %2209, label %2210, label %2211

2210:                                             ; preds = %2207
  store i32 12, ptr %45, align 4
  br label %2216

2211:                                             ; preds = %2207
  %2212 = load i8, ptr @g_2457, align 1, !tbaa !16
  %2213 = add i8 %2212, 1
  store i8 %2213, ptr @g_2457, align 1, !tbaa !16
  %2214 = load ptr, ptr %138, align 8, !tbaa !93
  %2215 = load volatile ptr, ptr @g_2462, align 8, !tbaa !100
  store ptr %2214, ptr %2215, align 8, !tbaa !93
  store i32 0, ptr %45, align 4
  br label %2216

2216:                                             ; preds = %2211, %2210
  call void @llvm.lifetime.end.p0(ptr %230) #6
  call void @llvm.lifetime.end.p0(ptr %229) #6
  call void @llvm.lifetime.end.p0(ptr %228) #6
  call void @llvm.lifetime.end.p0(ptr %227) #6
  call void @llvm.lifetime.end.p0(ptr %226) #6
  call void @llvm.lifetime.end.p0(ptr %225) #6
  %2217 = load i32, ptr %45, align 4
  switch i32 %2217, label %2235 [
    i32 0, label %2218
  ]

2218:                                             ; preds = %2216
  br label %2219

2219:                                             ; preds = %2218, %2206
  %2220 = load i32, ptr %213, align 4, !tbaa !9
  %2221 = icmp ne ptr null, %136
  %2222 = zext i1 %2221 to i32
  %2223 = or i32 %2220, %2222
  %2224 = icmp ne i32 %2223, 0
  br i1 %2224, label %2225, label %2231

2225:                                             ; preds = %2219
  %2226 = getelementptr inbounds [3 x [6 x [6 x i32]]], ptr %220, i64 0, i64 1
  %2227 = getelementptr inbounds [6 x [6 x i32]], ptr %2226, i64 0, i64 1
  %2228 = getelementptr inbounds [6 x i32], ptr %2227, i64 0, i64 3
  %2229 = load i32, ptr %2228, align 4, !tbaa !9
  %2230 = icmp ne i32 %2229, 0
  br label %2231

2231:                                             ; preds = %2225, %2219
  %2232 = phi i1 [ false, %2219 ], [ %2230, %2225 ]
  %2233 = zext i1 %2232 to i32
  %2234 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %2233, ptr %2234, align 4, !tbaa !9
  store i32 0, ptr %45, align 4
  br label %2235

2235:                                             ; preds = %2231, %2216, %2204
  call void @llvm.lifetime.end.p0(ptr %223) #6
  call void @llvm.lifetime.end.p0(ptr %222) #6
  call void @llvm.lifetime.end.p0(ptr %221) #6
  call void @llvm.lifetime.end.p0(ptr %220) #6
  call void @llvm.lifetime.end.p0(ptr %219) #6
  %2236 = load i32, ptr %45, align 4
  switch i32 %2236, label %2410 [
    i32 0, label %2237
  ]

2237:                                             ; preds = %2235
  br label %2278

2238:                                             ; preds = %2167
  call void @llvm.lifetime.start.p0(ptr %231) #6
  call void @llvm.lifetime.start.p0(ptr %232) #6
  store i32 0, ptr %232, align 4, !tbaa !9
  br label %2239

2239:                                             ; preds = %2247, %2238
  %2240 = load i32, ptr %232, align 4, !tbaa !9
  %2241 = icmp slt i32 %2240, 3
  br i1 %2241, label %2242, label %2250

2242:                                             ; preds = %2239
  %2243 = getelementptr inbounds [5 x i32], ptr %23, i64 0, i64 3
  %2244 = load i32, ptr %232, align 4, !tbaa !9
  %2245 = sext i32 %2244 to i64
  %2246 = getelementptr inbounds [3 x ptr], ptr %231, i64 0, i64 %2245
  store ptr %2243, ptr %2246, align 8, !tbaa !48
  br label %2247

2247:                                             ; preds = %2242
  %2248 = load i32, ptr %232, align 4, !tbaa !9
  %2249 = add nsw i32 %2248, 1
  store i32 %2249, ptr %232, align 4, !tbaa !9
  br label %2239, !llvm.loop !168

2250:                                             ; preds = %2239
  store i16 8, ptr %63, align 2, !tbaa !24
  br label %2251

2251:                                             ; preds = %2266, %2250
  %2252 = load i16, ptr %63, align 2, !tbaa !24
  %2253 = sext i16 %2252 to i32
  %2254 = icmp sgt i32 %2253, -3
  br i1 %2254, label %2255, label %2269

2255:                                             ; preds = %2251
  %2256 = load i16, ptr @g_1622, align 2, !tbaa !24
  %2257 = icmp ne i16 %2256, 0
  br i1 %2257, label %2258, label %2259

2258:                                             ; preds = %2255
  store i32 8, ptr %45, align 4
  br label %2275

2259:                                             ; preds = %2255
  %2260 = getelementptr inbounds [3 x ptr], ptr %231, i64 0, i64 1
  %2261 = load ptr, ptr %2260, align 8, !tbaa !48
  %2262 = load ptr, ptr @g_760, align 8, !tbaa !95
  %2263 = load volatile ptr, ptr %2262, align 8, !tbaa !58
  store ptr %2261, ptr %2263, align 8, !tbaa !48
  %2264 = load ptr, ptr %214, align 8, !tbaa !110
  %2265 = load ptr, ptr %16, align 8, !tbaa !88
  store ptr %2264, ptr %2265, align 8, !tbaa !110
  store ptr %65, ptr %36, align 8, !tbaa !123
  br label %2266

2266:                                             ; preds = %2259
  %2267 = load i16, ptr %63, align 2, !tbaa !24
  %2268 = add i16 %2267, -1
  store i16 %2268, ptr %63, align 2, !tbaa !24
  br label %2251, !llvm.loop !169

2269:                                             ; preds = %2251
  %2270 = load i16, ptr %7, align 2, !tbaa !24
  %2271 = icmp ne i16 %2270, 0
  br i1 %2271, label %2272, label %2273

2272:                                             ; preds = %2269
  store i32 14, ptr %45, align 4
  br label %2275

2273:                                             ; preds = %2269
  %2274 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr %6, ptr %2274, align 8, !tbaa !48
  store i32 0, ptr %45, align 4
  br label %2275

2275:                                             ; preds = %2273, %2272, %2258
  call void @llvm.lifetime.end.p0(ptr %232) #6
  call void @llvm.lifetime.end.p0(ptr %231) #6
  %2276 = load i32, ptr %45, align 4
  switch i32 %2276, label %2410 [
    i32 0, label %2277
  ]

2277:                                             ; preds = %2275
  br label %2278

2278:                                             ; preds = %2277, %2237
  store i32 0, ptr @g_97, align 4, !tbaa !9
  br label %2279

2279:                                             ; preds = %2406, %2278
  %2280 = load i32, ptr @g_97, align 4, !tbaa !9
  %2281 = icmp ult i32 %2280, 19
  br i1 %2281, label %2282, label %2409

2282:                                             ; preds = %2279
  call void @llvm.lifetime.start.p0(ptr %233) #6
  store i64 3, ptr %233, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %234) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %234, ptr align 16 @__const.func_16.l_2488, i64 864, i1 false)
  call void @llvm.lifetime.start.p0(ptr %235) #6
  store i16 -5, ptr %235, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %236) #6
  store i32 0, ptr %236, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %237) #6
  call void @llvm.lifetime.start.p0(ptr %238) #6
  call void @llvm.lifetime.start.p0(ptr %239) #6
  %2283 = load volatile ptr, ptr @g_470, align 8, !tbaa !56
  %2284 = load i16, ptr %2283, align 2, !tbaa !24
  %2285 = load volatile ptr, ptr @g_971, align 8, !tbaa !48
  %2286 = load i32, ptr %2285, align 4, !tbaa !9
  %2287 = load ptr, ptr %53, align 8, !tbaa !48
  %2288 = load i32, ptr %2287, align 4, !tbaa !9
  %2289 = and i32 %2286, %2288
  %2290 = icmp ne i32 %2289, 0
  br i1 %2290, label %2291, label %2296

2291:                                             ; preds = %2282
  %2292 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %2293 = load i8, ptr %2292, align 1, !tbaa !16
  %2294 = sext i8 %2293 to i32
  %2295 = icmp ne i32 %2294, 0
  br label %2296

2296:                                             ; preds = %2291, %2282
  %2297 = phi i1 [ false, %2282 ], [ %2295, %2291 ]
  %2298 = zext i1 %2297 to i32
  %2299 = sext i32 %2298 to i64
  %2300 = load i64, ptr %233, align 8, !tbaa !17
  %2301 = icmp ne i64 %2299, %2300
  %2302 = zext i1 %2301 to i32
  %2303 = icmp ne ptr null, %233
  %2304 = zext i1 %2303 to i32
  %2305 = trunc i32 %2304 to i16
  %2306 = load i32, ptr %213, align 4, !tbaa !9
  %2307 = trunc i32 %2306 to i16
  %2308 = call zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %2305, i16 noundef zeroext %2307)
  %2309 = zext i16 %2308 to i64
  %2310 = xor i64 0, %2309
  %2311 = trunc i64 %2310 to i32
  %2312 = load ptr, ptr %53, align 8, !tbaa !48
  store i32 %2311, ptr %2312, align 4, !tbaa !9
  %2313 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %2311, ptr %2313, align 4, !tbaa !9
  store i32 0, ptr @g_992, align 4, !tbaa !9
  br label %2314

2314:                                             ; preds = %2379, %2296
  %2315 = load i32, ptr @g_992, align 4, !tbaa !9
  %2316 = icmp ule i32 %2315, 3
  br i1 %2316, label %2317, label %2382

2317:                                             ; preds = %2314
  call void @llvm.lifetime.start.p0(ptr %240) #6
  %2318 = load i32, ptr @g_992, align 4, !tbaa !9
  %2319 = zext i32 %2318 to i64
  %2320 = getelementptr inbounds nuw [4 x i64], ptr @g_47, i64 0, i64 %2319
  %2321 = load i64, ptr %2320, align 8, !tbaa !17
  %2322 = trunc i64 %2321 to i16
  %2323 = getelementptr inbounds [7 x [2 x i64]], ptr %139, i64 0, i64 5
  %2324 = getelementptr inbounds [2 x i64], ptr %2323, i64 0, i64 1
  %2325 = load i64, ptr %2324, align 8, !tbaa !17
  %2326 = trunc i64 %2325 to i8
  %2327 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %2326, i32 noundef 3)
  %2328 = zext i8 %2327 to i32
  %2329 = load volatile ptr, ptr @g_2442, align 8, !tbaa !77
  %2330 = load ptr, ptr %2329, align 8, !tbaa !82
  %2331 = load volatile ptr, ptr %2330, align 8, !tbaa !88
  %2332 = load ptr, ptr %2331, align 8, !tbaa !110
  %2333 = load i64, ptr %233, align 8, !tbaa !17
  %2334 = load ptr, ptr @g_2463, align 8, !tbaa !93
  %2335 = load ptr, ptr %2334, align 8, !tbaa !75
  %2336 = load ptr, ptr %2335, align 8, !tbaa !50
  %2337 = load ptr, ptr %2336, align 8, !tbaa !52
  %2338 = load i64, ptr %2337, align 8, !tbaa !17
  %2339 = xor i64 %2338, %2333
  store i64 %2339, ptr %2337, align 8, !tbaa !17
  %2340 = load i16, ptr %5, align 2, !tbaa !24
  %2341 = sext i16 %2340 to i64
  %2342 = icmp ne i64 %2339, %2341
  %2343 = zext i1 %2342 to i32
  %2344 = trunc i32 %2343 to i8
  %2345 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %2346 = load i8, ptr %2345, align 1, !tbaa !16
  %2347 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %2344, i8 noundef signext %2346)
  %2348 = sext i8 %2347 to i32
  %2349 = getelementptr inbounds [8 x [9 x [3 x i32]]], ptr %234, i64 0, i64 4
  %2350 = getelementptr inbounds [9 x [3 x i32]], ptr %2349, i64 0, i64 2
  %2351 = getelementptr inbounds [3 x i32], ptr %2350, i64 0, i64 1
  %2352 = load i32, ptr %2351, align 4, !tbaa !9
  %2353 = icmp uge i32 %2348, %2352
  %2354 = zext i1 %2353 to i32
  %2355 = trunc i32 %2354 to i8
  %2356 = load ptr, ptr %53, align 8, !tbaa !48
  %2357 = load i32, ptr %2356, align 4, !tbaa !9
  %2358 = call zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext %2355, i32 noundef %2357)
  %2359 = zext i8 %2358 to i64
  %2360 = call i64 @safe_unary_minus_func_uint64_t_u(i64 noundef %2359)
  %2361 = trunc i64 %2360 to i32
  %2362 = call i32 @safe_add_func_int32_t_s_s(i32 noundef %2328, i32 noundef %2361)
  %2363 = trunc i32 %2362 to i16
  %2364 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %2322, i16 noundef signext %2363)
  %2365 = sext i16 %2364 to i32
  %2366 = load ptr, ptr %20, align 8, !tbaa !58
  %2367 = load ptr, ptr %2366, align 8, !tbaa !48
  %2368 = load i32, ptr %2367, align 4, !tbaa !9
  %2369 = xor i32 %2368, %2365
  store i32 %2369, ptr %2367, align 4, !tbaa !9
  %2370 = load i16, ptr %5, align 2, !tbaa !24
  %2371 = load ptr, ptr %11, align 8, !tbaa !56
  store i16 %2370, ptr %2371, align 2, !tbaa !24
  store i16 %2370, ptr %7, align 2, !tbaa !24
  %2372 = load i16, ptr %5, align 2, !tbaa !24
  %2373 = icmp ne i16 %2372, 0
  br i1 %2373, label %2374, label %2375

2374:                                             ; preds = %2317
  store i32 131, ptr %45, align 4
  br label %2376

2375:                                             ; preds = %2317
  store i32 0, ptr %45, align 4
  br label %2376

2376:                                             ; preds = %2375, %2374
  call void @llvm.lifetime.end.p0(ptr %240) #6
  %2377 = load i32, ptr %45, align 4
  switch i32 %2377, label %2444 [
    i32 0, label %2378
    i32 131, label %2379
  ]

2378:                                             ; preds = %2376
  br label %2379

2379:                                             ; preds = %2378, %2376
  %2380 = load i32, ptr @g_992, align 4, !tbaa !9
  %2381 = add i32 %2380, 1
  store i32 %2381, ptr @g_992, align 4, !tbaa !9
  br label %2314, !llvm.loop !170

2382:                                             ; preds = %2314
  %2383 = load i16, ptr %235, align 2, !tbaa !24
  %2384 = sext i16 %2383 to i32
  store i32 %2384, ptr %236, align 4, !tbaa !9
  store i8 2, ptr @g_2457, align 1, !tbaa !16
  br label %2385

2385:                                             ; preds = %2400, %2382
  %2386 = load i8, ptr @g_2457, align 1, !tbaa !16
  %2387 = zext i8 %2386 to i32
  %2388 = icmp sle i32 %2387, 6
  br i1 %2388, label %2389, label %2405

2389:                                             ; preds = %2385
  call void @llvm.lifetime.start.p0(ptr %241) #6
  store ptr %15, ptr %241, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %242) #6
  store ptr %6, ptr %241, align 8, !tbaa !48
  %2390 = load i8, ptr @g_2457, align 1, !tbaa !16
  %2391 = zext i8 %2390 to i64
  %2392 = getelementptr inbounds nuw [7 x i16], ptr @g_2183, i64 0, i64 %2391
  %2393 = load i16, ptr %2392, align 2, !tbaa !24
  %2394 = icmp ne i16 %2393, 0
  br i1 %2394, label %2395, label %2396

2395:                                             ; preds = %2389
  store i32 134, ptr %45, align 4
  br label %2397

2396:                                             ; preds = %2389
  store i32 0, ptr %45, align 4
  br label %2397

2397:                                             ; preds = %2396, %2395
  call void @llvm.lifetime.end.p0(ptr %242) #6
  call void @llvm.lifetime.end.p0(ptr %241) #6
  %2398 = load i32, ptr %45, align 4
  switch i32 %2398, label %2444 [
    i32 0, label %2399
    i32 134, label %2400
  ]

2399:                                             ; preds = %2397
  br label %2400

2400:                                             ; preds = %2399, %2397
  %2401 = load i8, ptr @g_2457, align 1, !tbaa !16
  %2402 = zext i8 %2401 to i32
  %2403 = add nsw i32 %2402, 1
  %2404 = trunc i32 %2403 to i8
  store i8 %2404, ptr @g_2457, align 1, !tbaa !16
  br label %2385, !llvm.loop !171

2405:                                             ; preds = %2385
  call void @llvm.lifetime.end.p0(ptr %239) #6
  call void @llvm.lifetime.end.p0(ptr %238) #6
  call void @llvm.lifetime.end.p0(ptr %237) #6
  call void @llvm.lifetime.end.p0(ptr %236) #6
  call void @llvm.lifetime.end.p0(ptr %235) #6
  call void @llvm.lifetime.end.p0(ptr %234) #6
  call void @llvm.lifetime.end.p0(ptr %233) #6
  br label %2406

2406:                                             ; preds = %2405
  %2407 = load i32, ptr @g_97, align 4, !tbaa !9
  %2408 = add i32 %2407, 1
  store i32 %2408, ptr @g_97, align 4, !tbaa !9
  br label %2279, !llvm.loop !172

2409:                                             ; preds = %2279
  store i32 0, ptr %45, align 4
  br label %2410

2410:                                             ; preds = %2409, %2275, %2235, %2165
  call void @llvm.lifetime.end.p0(ptr %214) #6
  call void @llvm.lifetime.end.p0(ptr %213) #6
  call void @llvm.lifetime.end.p0(ptr %212) #6
  call void @llvm.lifetime.end.p0(ptr %211) #6
  %2411 = load i32, ptr %45, align 4
  switch i32 %2411, label %2414 [
    i32 0, label %2412
  ]

2412:                                             ; preds = %2410
  br label %2413

2413:                                             ; preds = %2412
  store i32 0, ptr %45, align 4
  br label %2414

2414:                                             ; preds = %2413, %2410, %2096, %2059, %1837, %1771, %1306
  call void @llvm.lifetime.end.p0(ptr %142) #6
  call void @llvm.lifetime.end.p0(ptr %141) #6
  call void @llvm.lifetime.end.p0(ptr %140) #6
  call void @llvm.lifetime.end.p0(ptr %139) #6
  call void @llvm.lifetime.end.p0(ptr %138) #6
  call void @llvm.lifetime.end.p0(ptr %137) #6
  call void @llvm.lifetime.end.p0(ptr %136) #6
  call void @llvm.lifetime.end.p0(ptr %135) #6
  call void @llvm.lifetime.end.p0(ptr %134) #6
  call void @llvm.lifetime.end.p0(ptr %133) #6
  call void @llvm.lifetime.end.p0(ptr %132) #6
  call void @llvm.lifetime.end.p0(ptr %131) #6
  call void @llvm.lifetime.end.p0(ptr %130) #6
  call void @llvm.lifetime.end.p0(ptr %129) #6
  %2415 = load i32, ptr %45, align 4
  switch i32 %2415, label %2431 [
    i32 0, label %2416
  ]

2416:                                             ; preds = %2414
  br label %2428

2417:                                             ; preds = %1037
  call void @llvm.lifetime.start.p0(ptr %243) #6
  store i64 -2786310784811660434, ptr %243, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %244) #6
  store i32 -1, ptr %244, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %245) #6
  store ptr %50, ptr %245, align 8, !tbaa !48
  %2418 = getelementptr inbounds ptr, ptr %245, i64 1
  store ptr %50, ptr %2418, align 8, !tbaa !48
  %2419 = getelementptr inbounds ptr, ptr %245, i64 2
  store ptr %50, ptr %2419, align 8, !tbaa !48
  %2420 = getelementptr inbounds ptr, ptr %245, i64 3
  store ptr %50, ptr %2420, align 8, !tbaa !48
  %2421 = getelementptr inbounds ptr, ptr %245, i64 4
  store ptr %50, ptr %2421, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %246) #6
  %2422 = load i64, ptr %243, align 8, !tbaa !17
  %2423 = add i64 %2422, 1
  store i64 %2423, ptr %243, align 8, !tbaa !17
  %2424 = load i16, ptr %7, align 2, !tbaa !24
  %2425 = load ptr, ptr %11, align 8, !tbaa !56
  store i16 %2424, ptr %2425, align 2, !tbaa !24
  %2426 = load i64, ptr %67, align 8, !tbaa !17
  %2427 = add i64 %2426, -1
  store i64 %2427, ptr %67, align 8, !tbaa !17
  call void @llvm.lifetime.end.p0(ptr %246) #6
  call void @llvm.lifetime.end.p0(ptr %245) #6
  call void @llvm.lifetime.end.p0(ptr %244) #6
  call void @llvm.lifetime.end.p0(ptr %243) #6
  br label %2428

2428:                                             ; preds = %2417, %2416
  %2429 = load i16, ptr %5, align 2, !tbaa !24
  %2430 = sext i16 %2429 to i32
  store i32 %2430, ptr %4, align 4
  store i32 1, ptr %45, align 4
  br label %2431

2431:                                             ; preds = %2428, %2414, %1034, %685
  call void @llvm.lifetime.end.p0(ptr %70) #6
  call void @llvm.lifetime.end.p0(ptr %69) #6
  call void @llvm.lifetime.end.p0(ptr %68) #6
  call void @llvm.lifetime.end.p0(ptr %67) #6
  call void @llvm.lifetime.end.p0(ptr %66) #6
  call void @llvm.lifetime.end.p0(ptr %65) #6
  call void @llvm.lifetime.end.p0(ptr %64) #6
  call void @llvm.lifetime.end.p0(ptr %63) #6
  call void @llvm.lifetime.end.p0(ptr %62) #6
  call void @llvm.lifetime.end.p0(ptr %61) #6
  call void @llvm.lifetime.end.p0(ptr %60) #6
  call void @llvm.lifetime.end.p0(ptr %59) #6
  call void @llvm.lifetime.end.p0(ptr %58) #6
  call void @llvm.lifetime.end.p0(ptr %57) #6
  call void @llvm.lifetime.end.p0(ptr %56) #6
  call void @llvm.lifetime.end.p0(ptr %55) #6
  call void @llvm.lifetime.end.p0(ptr %54) #6
  call void @llvm.lifetime.end.p0(ptr %53) #6
  call void @llvm.lifetime.end.p0(ptr %52) #6
  call void @llvm.lifetime.end.p0(ptr %51) #6
  call void @llvm.lifetime.end.p0(ptr %50) #6
  call void @llvm.lifetime.end.p0(ptr %49) #6
  call void @llvm.lifetime.end.p0(ptr %48) #6
  call void @llvm.lifetime.end.p0(ptr %47) #6
  call void @llvm.lifetime.end.p0(ptr %46) #6
  %2432 = load i32, ptr %45, align 4
  switch i32 %2432, label %2442 [
    i32 12, label %2436
    i32 14, label %2433
    i32 8, label %273
  ]

2433:                                             ; preds = %2431
  %2434 = load i32, ptr %9, align 4, !tbaa !9
  %2435 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %2434, i32 noundef 1)
  store i32 %2435, ptr %9, align 4, !tbaa !9
  br label %327, !llvm.loop !173

2436:                                             ; preds = %2431, %327
  %2437 = load i16, ptr %5, align 2, !tbaa !24
  %2438 = call ptr @func_83(i16 noundef signext %2437)
  %2439 = load ptr, ptr %38, align 8, !tbaa !58
  store ptr %2438, ptr %2439, align 8, !tbaa !48
  %2440 = load i16, ptr %7, align 2, !tbaa !24
  %2441 = sext i16 %2440 to i32
  store i32 %2441, ptr %4, align 4
  store i32 1, ptr %45, align 4
  br label %2442

2442:                                             ; preds = %2436, %2431
  call void @llvm.lifetime.end.p0(ptr %41) #6
  call void @llvm.lifetime.end.p0(ptr %40) #6
  call void @llvm.lifetime.end.p0(ptr %39) #6
  call void @llvm.lifetime.end.p0(ptr %38) #6
  call void @llvm.lifetime.end.p0(ptr %37) #6
  call void @llvm.lifetime.end.p0(ptr %36) #6
  call void @llvm.lifetime.end.p0(ptr %35) #6
  call void @llvm.lifetime.end.p0(ptr %34) #6
  call void @llvm.lifetime.end.p0(ptr %33) #6
  call void @llvm.lifetime.end.p0(ptr %32) #6
  call void @llvm.lifetime.end.p0(ptr %31) #6
  call void @llvm.lifetime.end.p0(ptr %30) #6
  call void @llvm.lifetime.end.p0(ptr %29) #6
  call void @llvm.lifetime.end.p0(ptr %28) #6
  call void @llvm.lifetime.end.p0(ptr %27) #6
  call void @llvm.lifetime.end.p0(ptr %26) #6
  call void @llvm.lifetime.end.p0(ptr %25) #6
  call void @llvm.lifetime.end.p0(ptr %24) #6
  call void @llvm.lifetime.end.p0(ptr %23) #6
  call void @llvm.lifetime.end.p0(ptr %22) #6
  call void @llvm.lifetime.end.p0(ptr %21) #6
  call void @llvm.lifetime.end.p0(ptr %20) #6
  call void @llvm.lifetime.end.p0(ptr %19) #6
  call void @llvm.lifetime.end.p0(ptr %18) #6
  call void @llvm.lifetime.end.p0(ptr %17) #6
  call void @llvm.lifetime.end.p0(ptr %16) #6
  call void @llvm.lifetime.end.p0(ptr %15) #6
  call void @llvm.lifetime.end.p0(ptr %14) #6
  call void @llvm.lifetime.end.p0(ptr %13) #6
  call void @llvm.lifetime.end.p0(ptr %12) #6
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  call void @llvm.lifetime.end.p0(ptr %8) #6
  %2443 = load i32, ptr %4, align 4
  ret i32 %2443

2444:                                             ; preds = %2397, %2376, %2158, %2000, %1913, %1830, %1278, %318
  unreachable
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %3, align 2, !tbaa !24
  %6 = zext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !24
  %8 = zext i16 %7 to i32
  %9 = add nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: inlinehint nounwind sspstrong uwtable
define internal i32 @func_22(i64 noundef %0, i64 noundef %1, i32 %2, i32 noundef %3, i32 noundef %4) #4 {
  %6 = alloca i32, align 4
  %7 = alloca %union.U0, align 4
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i16, align 2
  %13 = alloca i32, align 4
  %14 = alloca ptr, align 8
  %15 = alloca [4 x [5 x [1 x ptr]]], align 16
  %16 = alloca i32, align 4
  %17 = alloca [6 x [9 x [2 x i32]]], align 16
  %18 = alloca [5 x ptr], align 16
  %19 = alloca ptr, align 8
  %20 = alloca ptr, align 8
  %21 = alloca ptr, align 8
  %22 = alloca [2 x ptr], align 16
  %23 = alloca i16, align 2
  %24 = alloca i16, align 2
  %25 = alloca i16, align 2
  %26 = alloca [6 x i32], align 16
  %27 = alloca i64, align 8
  %28 = alloca [6 x ptr], align 16
  %29 = alloca [9 x [9 x ptr]], align 16
  %30 = alloca [3 x i32], align 4
  %31 = alloca i8, align 1
  %32 = alloca %union.U0, align 4
  %33 = alloca i32, align 4
  %34 = alloca i8, align 1
  %35 = alloca i16, align 2
  %36 = alloca [10 x i16], align 16
  %37 = alloca i32, align 4
  %38 = alloca [6 x [8 x [5 x i32]]], align 16
  %39 = alloca i32, align 4
  %40 = alloca i16, align 2
  %41 = alloca ptr, align 8
  %42 = alloca i32, align 4
  %43 = alloca i32, align 4
  %44 = alloca i32, align 4
  %45 = alloca ptr, align 8
  %46 = alloca ptr, align 8
  %47 = alloca ptr, align 8
  %48 = alloca ptr, align 8
  %49 = alloca i32, align 4
  %50 = alloca ptr, align 8
  %51 = alloca ptr, align 8
  %52 = alloca ptr, align 8
  %53 = alloca ptr, align 8
  %54 = alloca ptr, align 8
  %55 = alloca ptr, align 8
  %56 = alloca ptr, align 8
  %57 = alloca ptr, align 8
  %58 = alloca ptr, align 8
  %59 = alloca [6 x [9 x ptr]], align 16
  %60 = alloca ptr, align 8
  %61 = alloca i32, align 4
  %62 = alloca ptr, align 8
  %63 = alloca ptr, align 8
  %64 = alloca ptr, align 8
  %65 = alloca i32, align 4
  %66 = alloca ptr, align 8
  %67 = alloca [10 x [8 x i8]], align 16
  %68 = alloca i32, align 4
  %69 = alloca i32, align 4
  %70 = alloca [1 x i8], align 1
  %71 = alloca i16, align 2
  %72 = alloca ptr, align 8
  %73 = alloca i32, align 4
  %74 = alloca i32, align 4
  %75 = alloca i16, align 2
  %76 = alloca i8, align 1
  %77 = alloca i32, align 4
  %78 = alloca ptr, align 8
  %79 = alloca i32, align 4
  %80 = alloca ptr, align 8
  %81 = alloca i8, align 1
  %82 = alloca i32, align 4
  %83 = alloca i32, align 4
  %84 = alloca [10 x i32], align 16
  %85 = alloca i32, align 4
  %86 = alloca i32, align 4
  %87 = alloca i32, align 4
  %88 = alloca i32, align 4
  %89 = alloca [3 x [1 x [10 x i32]]], align 16
  %90 = alloca i32, align 4
  %91 = alloca i32, align 4
  %92 = alloca ptr, align 8
  %93 = alloca i32, align 4
  %94 = alloca i32, align 4
  %95 = alloca i32, align 4
  %96 = alloca i64, align 8
  %97 = alloca i32, align 4
  %98 = alloca i32, align 4
  %99 = alloca [5 x [3 x i32]], align 16
  %100 = alloca ptr, align 8
  %101 = alloca i32, align 4
  %102 = alloca i32, align 4
  %103 = alloca i32, align 4
  %104 = alloca i32, align 4
  %105 = alloca [7 x i32], align 16
  %106 = alloca i32, align 4
  %107 = alloca i32, align 4
  %108 = alloca i32, align 4
  %109 = alloca ptr, align 8
  %110 = alloca ptr, align 8
  %111 = alloca ptr, align 8
  %112 = alloca ptr, align 8
  %113 = alloca i32, align 4
  %114 = alloca [6 x ptr], align 16
  %115 = alloca i32, align 4
  %116 = alloca ptr, align 8
  %117 = alloca i32, align 4
  %118 = alloca %union.U0, align 4
  %119 = alloca i8, align 1
  %120 = alloca ptr, align 8
  %121 = alloca i32, align 4
  %122 = alloca [10 x i32], align 16
  %123 = alloca ptr, align 8
  %124 = alloca i32, align 4
  %125 = alloca [10 x i8], align 1
  %126 = alloca i32, align 4
  %127 = alloca i32, align 4
  %128 = alloca [3 x ptr], align 16
  %129 = alloca i32, align 4
  %130 = alloca i32, align 4
  %131 = alloca i32, align 4
  %132 = alloca [8 x i32], align 16
  %133 = alloca ptr, align 8
  %134 = alloca i32, align 4
  %135 = alloca ptr, align 8
  %136 = alloca i32, align 4
  %137 = alloca %union.U0, align 4
  %138 = alloca i32, align 4
  %139 = alloca [8 x ptr], align 16
  %140 = alloca ptr, align 8
  %141 = alloca i32, align 4
  %142 = alloca i32, align 4
  %143 = alloca ptr, align 8
  %144 = alloca i32, align 4
  %145 = alloca i32, align 4
  %146 = alloca %union.U0, align 4
  %147 = alloca [8 x ptr], align 16
  %148 = alloca [3 x i16], align 2
  %149 = alloca i32, align 4
  %150 = alloca [10 x [10 x i32]], align 16
  %151 = alloca [6 x [9 x i8]], align 16
  %152 = alloca ptr, align 8
  %153 = alloca i32, align 4
  %154 = alloca i32, align 4
  %155 = alloca i64, align 8
  %156 = alloca i32, align 4
  %157 = alloca i32, align 4
  %158 = alloca i16, align 2
  %159 = alloca i32, align 4
  %160 = alloca i32, align 4
  %161 = alloca i32, align 4
  %162 = alloca i32, align 4
  %163 = alloca i32, align 4
  %164 = alloca i32, align 4
  %165 = alloca i32, align 4
  %166 = alloca i32, align 4
  %167 = alloca i32, align 4
  %168 = alloca i32, align 4
  %169 = alloca i32, align 4
  %170 = alloca i32, align 4
  %171 = alloca i32, align 4
  %172 = alloca i32, align 4
  %173 = alloca i32, align 4
  %174 = alloca i32, align 4
  %175 = alloca i32, align 4
  %176 = alloca ptr, align 8
  %177 = alloca ptr, align 8
  %178 = alloca %union.U0, align 4
  %179 = alloca [4 x ptr], align 16
  %180 = alloca i8, align 1
  %181 = alloca ptr, align 8
  %182 = alloca ptr, align 8
  %183 = alloca i32, align 4
  %184 = alloca [1 x i16], align 2
  %185 = alloca i32, align 4
  %186 = alloca i32, align 4
  %187 = alloca i32, align 4
  %188 = alloca i32, align 4
  %189 = alloca [9 x i32], align 16
  %190 = alloca i32, align 4
  %191 = alloca [9 x ptr], align 16
  %192 = alloca i32, align 4
  %193 = alloca i32, align 4
  %194 = alloca %union.U0, align 4
  %195 = alloca %union.U0, align 4
  %196 = alloca [7 x [5 x [7 x i32]]], align 16
  %197 = alloca [8 x i32], align 16
  %198 = alloca i32, align 4
  %199 = alloca i32, align 4
  %200 = alloca i32, align 4
  %201 = alloca i32, align 4
  %202 = alloca i32, align 4
  %203 = alloca ptr, align 8
  %204 = alloca ptr, align 8
  %205 = alloca [10 x ptr], align 16
  %206 = alloca ptr, align 8
  %207 = alloca ptr, align 8
  %208 = alloca i8, align 1
  %209 = alloca i32, align 4
  %210 = alloca i32, align 4
  %211 = alloca [4 x ptr], align 16
  %212 = alloca i32, align 4
  %213 = alloca i32, align 4
  %214 = alloca i64, align 8
  %215 = alloca ptr, align 8
  %216 = alloca [2 x [6 x i32]], align 16
  %217 = alloca i32, align 4
  %218 = alloca i32, align 4
  %219 = alloca i32, align 4
  %220 = alloca i32, align 4
  %221 = alloca i32, align 4
  %222 = alloca i32, align 4
  %223 = alloca i32, align 4
  %224 = alloca i32, align 4
  %225 = alloca [7 x [4 x i32]], align 16
  %226 = alloca ptr, align 8
  %227 = alloca ptr, align 8
  %228 = alloca ptr, align 8
  %229 = alloca ptr, align 8
  %230 = alloca ptr, align 8
  %231 = alloca [5 x ptr], align 16
  %232 = alloca ptr, align 8
  %233 = alloca i16, align 2
  %234 = alloca i32, align 4
  %235 = alloca i32, align 4
  %236 = alloca i32, align 4
  %237 = alloca ptr, align 8
  %238 = alloca ptr, align 8
  %239 = alloca i32, align 4
  %240 = alloca [6 x ptr], align 16
  %241 = alloca i32, align 4
  %242 = alloca i32, align 4
  %243 = alloca i32, align 4
  %244 = alloca i32, align 4
  %245 = alloca i8, align 1
  %246 = alloca ptr, align 8
  %247 = alloca i32, align 4
  %248 = alloca i32, align 4
  %249 = alloca i8, align 1
  %250 = alloca i32, align 4
  %251 = alloca i32, align 4
  %252 = alloca i32, align 4
  %253 = alloca i32, align 4
  %254 = alloca [9 x i32], align 16
  %255 = alloca ptr, align 8
  %256 = alloca ptr, align 8
  %257 = alloca i32, align 4
  %258 = alloca i32, align 4
  %259 = alloca i32, align 4
  %260 = alloca i16, align 2
  %261 = alloca i8, align 1
  %262 = alloca ptr, align 8
  %263 = alloca %union.U0, align 4
  %264 = alloca i32, align 4
  %265 = alloca i32, align 4
  %266 = alloca i32, align 4
  %267 = alloca i32, align 4
  %268 = alloca i32, align 4
  %269 = alloca i32, align 4
  %270 = alloca i16, align 2
  %271 = alloca [8 x [9 x i32]], align 16
  %272 = alloca [1 x [7 x ptr]], align 16
  %273 = alloca ptr, align 8
  %274 = alloca ptr, align 8
  %275 = alloca i16, align 2
  %276 = alloca i64, align 8
  %277 = alloca [4 x [10 x [6 x ptr]]], align 16
  %278 = alloca i32, align 4
  %279 = alloca i32, align 4
  %280 = alloca i32, align 4
  %281 = alloca [7 x [6 x ptr]], align 16
  %282 = alloca i32, align 4
  %283 = alloca i32, align 4
  %284 = alloca i32, align 4
  %285 = alloca i32, align 4
  %286 = alloca i32, align 4
  %287 = alloca i16, align 2
  %288 = alloca ptr, align 8
  %289 = alloca ptr, align 8
  %290 = alloca ptr, align 8
  %291 = alloca ptr, align 8
  %292 = alloca [5 x i32], align 16
  %293 = alloca [4 x [7 x [4 x i64]]], align 16
  %294 = alloca i32, align 4
  %295 = alloca i32, align 4
  %296 = alloca i32, align 4
  %297 = alloca i32, align 4
  %298 = alloca i32, align 4
  %299 = alloca i32, align 4
  %300 = alloca i32, align 4
  %301 = alloca %union.U0, align 4
  %302 = alloca [8 x [3 x [6 x i8]]], align 16
  %303 = alloca i32, align 4
  %304 = alloca i32, align 4
  %305 = alloca i32, align 4
  %306 = alloca i32, align 4
  %307 = alloca i32, align 4
  %308 = alloca i32, align 4
  %309 = alloca [3 x i64], align 16
  %310 = alloca i32, align 4
  %311 = alloca i32, align 4
  %312 = alloca i32, align 4
  %313 = alloca i32, align 4
  %314 = alloca [10 x i32], align 16
  %315 = alloca ptr, align 8
  %316 = alloca i32, align 4
  %317 = alloca i32, align 4
  %318 = alloca i32, align 4
  %319 = alloca i16, align 2
  %320 = alloca i32, align 4
  %321 = alloca i64, align 8
  %322 = alloca i32, align 4
  %323 = alloca i32, align 4
  %324 = alloca i32, align 4
  %325 = alloca [1 x ptr], align 8
  %326 = alloca i32, align 4
  %327 = alloca i32, align 4
  %328 = alloca i32, align 4
  %329 = alloca i32, align 4
  %330 = alloca i64, align 8
  %331 = getelementptr inbounds nuw %union.U0, ptr %7, i32 0, i32 0
  store i32 %2, ptr %331, align 4
  store i64 %0, ptr %8, align 8, !tbaa !17
  store i64 %1, ptr %9, align 8, !tbaa !17
  store i32 %3, ptr %10, align 4, !tbaa !9
  store i32 %4, ptr %11, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %12) #6
  store i16 -6966, ptr %12, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %13) #6
  store i32 -1, ptr %13, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %14) #6
  store ptr %13, ptr %14, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %15) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %15, ptr align 16 @__const.func_22.l_1417, i64 160, i1 false)
  call void @llvm.lifetime.start.p0(ptr %16) #6
  store i32 1, ptr %16, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %17) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %17, ptr align 16 @__const.func_22.l_1443, i64 432, i1 false)
  call void @llvm.lifetime.start.p0(ptr %18) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %18, ptr align 16 @__const.func_22.l_1454, i64 40, i1 false)
  call void @llvm.lifetime.start.p0(ptr %19) #6
  store ptr @g_1145, ptr %19, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %20) #6
  store ptr null, ptr %20, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %21) #6
  store ptr %20, ptr %21, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %22) #6
  call void @llvm.lifetime.start.p0(ptr %23) #6
  store i16 -18317, ptr %23, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %24) #6
  store i16 -3, ptr %24, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %25) #6
  store i16 1, ptr %25, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %26) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %26, ptr align 16 @__const.func_22.l_1746, i64 24, i1 false)
  call void @llvm.lifetime.start.p0(ptr %27) #6
  store i64 -182155004045711779, ptr %27, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %28) #6
  call void @llvm.lifetime.start.p0(ptr %29) #6
  %332 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 0
  store ptr %332, ptr %29, align 8, !tbaa !10
  %333 = getelementptr inbounds ptr, ptr %29, i64 1
  %334 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 5
  store ptr %334, ptr %333, align 8, !tbaa !10
  %335 = getelementptr inbounds ptr, ptr %29, i64 2
  %336 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %336, ptr %335, align 8, !tbaa !10
  %337 = getelementptr inbounds ptr, ptr %29, i64 3
  %338 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %338, ptr %337, align 8, !tbaa !10
  %339 = getelementptr inbounds ptr, ptr %29, i64 4
  %340 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %340, ptr %339, align 8, !tbaa !10
  %341 = getelementptr inbounds ptr, ptr %29, i64 5
  %342 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 0
  store ptr %342, ptr %341, align 8, !tbaa !10
  %343 = getelementptr inbounds ptr, ptr %29, i64 6
  %344 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 3
  store ptr %344, ptr %343, align 8, !tbaa !10
  %345 = getelementptr inbounds ptr, ptr %29, i64 7
  %346 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 0
  store ptr %346, ptr %345, align 8, !tbaa !10
  %347 = getelementptr inbounds ptr, ptr %29, i64 8
  %348 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %348, ptr %347, align 8, !tbaa !10
  %349 = getelementptr inbounds [9 x ptr], ptr %29, i64 1
  %350 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %350, ptr %349, align 8, !tbaa !10
  %351 = getelementptr inbounds ptr, ptr %349, i64 1
  store ptr null, ptr %351, align 8, !tbaa !10
  %352 = getelementptr inbounds ptr, ptr %349, i64 2
  store ptr null, ptr %352, align 8, !tbaa !10
  %353 = getelementptr inbounds ptr, ptr %349, i64 3
  %354 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %354, ptr %353, align 8, !tbaa !10
  %355 = getelementptr inbounds ptr, ptr %349, i64 4
  store ptr null, ptr %355, align 8, !tbaa !10
  %356 = getelementptr inbounds ptr, ptr %349, i64 5
  %357 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %357, ptr %356, align 8, !tbaa !10
  %358 = getelementptr inbounds ptr, ptr %349, i64 6
  %359 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %359, ptr %358, align 8, !tbaa !10
  %360 = getelementptr inbounds ptr, ptr %349, i64 7
  store ptr null, ptr %360, align 8, !tbaa !10
  %361 = getelementptr inbounds ptr, ptr %349, i64 8
  store ptr null, ptr %361, align 8, !tbaa !10
  %362 = getelementptr inbounds [9 x ptr], ptr %29, i64 2
  %363 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %363, ptr %362, align 8, !tbaa !10
  %364 = getelementptr inbounds ptr, ptr %362, i64 1
  %365 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %365, ptr %364, align 8, !tbaa !10
  %366 = getelementptr inbounds ptr, ptr %362, i64 2
  %367 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 0
  store ptr %367, ptr %366, align 8, !tbaa !10
  %368 = getelementptr inbounds ptr, ptr %362, i64 3
  %369 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %369, ptr %368, align 8, !tbaa !10
  %370 = getelementptr inbounds ptr, ptr %362, i64 4
  store ptr null, ptr %370, align 8, !tbaa !10
  %371 = getelementptr inbounds ptr, ptr %362, i64 5
  %372 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %372, ptr %371, align 8, !tbaa !10
  %373 = getelementptr inbounds ptr, ptr %362, i64 6
  %374 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %374, ptr %373, align 8, !tbaa !10
  %375 = getelementptr inbounds ptr, ptr %362, i64 7
  store ptr null, ptr %375, align 8, !tbaa !10
  %376 = getelementptr inbounds ptr, ptr %362, i64 8
  %377 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %377, ptr %376, align 8, !tbaa !10
  %378 = getelementptr inbounds [9 x ptr], ptr %29, i64 3
  %379 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %379, ptr %378, align 8, !tbaa !10
  %380 = getelementptr inbounds ptr, ptr %378, i64 1
  store ptr null, ptr %380, align 8, !tbaa !10
  %381 = getelementptr inbounds ptr, ptr %378, i64 2
  %382 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %382, ptr %381, align 8, !tbaa !10
  %383 = getelementptr inbounds ptr, ptr %378, i64 3
  %384 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 0
  store ptr %384, ptr %383, align 8, !tbaa !10
  %385 = getelementptr inbounds ptr, ptr %378, i64 4
  store ptr null, ptr %385, align 8, !tbaa !10
  %386 = getelementptr inbounds ptr, ptr %378, i64 5
  store ptr null, ptr %386, align 8, !tbaa !10
  %387 = getelementptr inbounds ptr, ptr %378, i64 6
  %388 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 3
  store ptr %388, ptr %387, align 8, !tbaa !10
  %389 = getelementptr inbounds ptr, ptr %378, i64 7
  %390 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %390, ptr %389, align 8, !tbaa !10
  %391 = getelementptr inbounds ptr, ptr %378, i64 8
  %392 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %392, ptr %391, align 8, !tbaa !10
  %393 = getelementptr inbounds [9 x ptr], ptr %29, i64 4
  %394 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 5
  store ptr %394, ptr %393, align 8, !tbaa !10
  %395 = getelementptr inbounds ptr, ptr %393, i64 1
  %396 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 0
  store ptr %396, ptr %395, align 8, !tbaa !10
  %397 = getelementptr inbounds ptr, ptr %393, i64 2
  store ptr null, ptr %397, align 8, !tbaa !10
  %398 = getelementptr inbounds ptr, ptr %393, i64 3
  %399 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 1
  store ptr %399, ptr %398, align 8, !tbaa !10
  %400 = getelementptr inbounds ptr, ptr %393, i64 4
  %401 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %401, ptr %400, align 8, !tbaa !10
  %402 = getelementptr inbounds ptr, ptr %393, i64 5
  store ptr null, ptr %402, align 8, !tbaa !10
  %403 = getelementptr inbounds ptr, ptr %393, i64 6
  %404 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %404, ptr %403, align 8, !tbaa !10
  %405 = getelementptr inbounds ptr, ptr %393, i64 7
  %406 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 1
  store ptr %406, ptr %405, align 8, !tbaa !10
  %407 = getelementptr inbounds ptr, ptr %393, i64 8
  store ptr null, ptr %407, align 8, !tbaa !10
  %408 = getelementptr inbounds [9 x ptr], ptr %29, i64 5
  %409 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %409, ptr %408, align 8, !tbaa !10
  %410 = getelementptr inbounds ptr, ptr %408, i64 1
  %411 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %411, ptr %410, align 8, !tbaa !10
  %412 = getelementptr inbounds ptr, ptr %408, i64 2
  store ptr null, ptr %412, align 8, !tbaa !10
  %413 = getelementptr inbounds ptr, ptr %408, i64 3
  %414 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 0
  store ptr %414, ptr %413, align 8, !tbaa !10
  %415 = getelementptr inbounds ptr, ptr %408, i64 4
  %416 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 0
  store ptr %416, ptr %415, align 8, !tbaa !10
  %417 = getelementptr inbounds ptr, ptr %408, i64 5
  %418 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %418, ptr %417, align 8, !tbaa !10
  %419 = getelementptr inbounds ptr, ptr %408, i64 6
  store ptr null, ptr %419, align 8, !tbaa !10
  %420 = getelementptr inbounds ptr, ptr %408, i64 7
  %421 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %421, ptr %420, align 8, !tbaa !10
  %422 = getelementptr inbounds ptr, ptr %408, i64 8
  store ptr null, ptr %422, align 8, !tbaa !10
  %423 = getelementptr inbounds [9 x ptr], ptr %29, i64 6
  %424 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 3
  store ptr %424, ptr %423, align 8, !tbaa !10
  %425 = getelementptr inbounds ptr, ptr %423, i64 1
  %426 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %426, ptr %425, align 8, !tbaa !10
  %427 = getelementptr inbounds ptr, ptr %423, i64 2
  store ptr null, ptr %427, align 8, !tbaa !10
  %428 = getelementptr inbounds ptr, ptr %423, i64 3
  %429 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %429, ptr %428, align 8, !tbaa !10
  %430 = getelementptr inbounds ptr, ptr %423, i64 4
  %431 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %431, ptr %430, align 8, !tbaa !10
  %432 = getelementptr inbounds ptr, ptr %423, i64 5
  %433 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %433, ptr %432, align 8, !tbaa !10
  %434 = getelementptr inbounds ptr, ptr %423, i64 6
  %435 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %435, ptr %434, align 8, !tbaa !10
  %436 = getelementptr inbounds ptr, ptr %423, i64 7
  store ptr null, ptr %436, align 8, !tbaa !10
  %437 = getelementptr inbounds ptr, ptr %423, i64 8
  %438 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %438, ptr %437, align 8, !tbaa !10
  %439 = getelementptr inbounds [9 x ptr], ptr %29, i64 7
  %440 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 4
  store ptr %440, ptr %439, align 8, !tbaa !10
  %441 = getelementptr inbounds ptr, ptr %439, i64 1
  store ptr null, ptr %441, align 8, !tbaa !10
  %442 = getelementptr inbounds ptr, ptr %439, i64 2
  store ptr null, ptr %442, align 8, !tbaa !10
  %443 = getelementptr inbounds ptr, ptr %439, i64 3
  %444 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %444, ptr %443, align 8, !tbaa !10
  %445 = getelementptr inbounds ptr, ptr %439, i64 4
  %446 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %446, ptr %445, align 8, !tbaa !10
  %447 = getelementptr inbounds ptr, ptr %439, i64 5
  %448 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 0
  store ptr %448, ptr %447, align 8, !tbaa !10
  %449 = getelementptr inbounds ptr, ptr %439, i64 6
  %450 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %450, ptr %449, align 8, !tbaa !10
  %451 = getelementptr inbounds ptr, ptr %439, i64 7
  store ptr null, ptr %451, align 8, !tbaa !10
  %452 = getelementptr inbounds ptr, ptr %439, i64 8
  store ptr null, ptr %452, align 8, !tbaa !10
  %453 = getelementptr inbounds [9 x ptr], ptr %29, i64 8
  %454 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 1
  store ptr %454, ptr %453, align 8, !tbaa !10
  %455 = getelementptr inbounds ptr, ptr %453, i64 1
  %456 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 3
  store ptr %456, ptr %455, align 8, !tbaa !10
  %457 = getelementptr inbounds ptr, ptr %453, i64 2
  store ptr null, ptr %457, align 8, !tbaa !10
  %458 = getelementptr inbounds ptr, ptr %453, i64 3
  %459 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %459, ptr %458, align 8, !tbaa !10
  %460 = getelementptr inbounds ptr, ptr %453, i64 4
  %461 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 5
  store ptr %461, ptr %460, align 8, !tbaa !10
  %462 = getelementptr inbounds ptr, ptr %453, i64 5
  %463 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 2
  store ptr %463, ptr %462, align 8, !tbaa !10
  %464 = getelementptr inbounds ptr, ptr %453, i64 6
  store ptr null, ptr %464, align 8, !tbaa !10
  %465 = getelementptr inbounds ptr, ptr %453, i64 7
  %466 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 3
  store ptr %466, ptr %465, align 8, !tbaa !10
  %467 = getelementptr inbounds ptr, ptr %453, i64 8
  %468 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 1
  store ptr %468, ptr %467, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %30) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %30, ptr align 4 @__const.func_22.l_1811, i64 12, i1 false)
  call void @llvm.lifetime.start.p0(ptr %31) #6
  store i8 -21, ptr %31, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %32) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %32, ptr align 4 @__const.func_22.l_1822, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %33) #6
  store i32 -8, ptr %33, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %34) #6
  store i8 -59, ptr %34, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %35) #6
  store i16 -26123, ptr %35, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %36) #6
  call void @llvm.lifetime.start.p0(ptr %37) #6
  store i32 -7, ptr %37, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %38) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %38, ptr align 16 @__const.func_22.l_1953, i64 960, i1 false)
  call void @llvm.lifetime.start.p0(ptr %39) #6
  store i32 -1, ptr %39, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %40) #6
  store i16 -18404, ptr %40, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %41) #6
  store ptr %13, ptr %41, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %42) #6
  call void @llvm.lifetime.start.p0(ptr %43) #6
  call void @llvm.lifetime.start.p0(ptr %44) #6
  store i32 0, ptr %42, align 4, !tbaa !9
  br label %469

469:                                              ; preds = %476, %5
  %470 = load i32, ptr %42, align 4, !tbaa !9
  %471 = icmp slt i32 %470, 2
  br i1 %471, label %472, label %479

472:                                              ; preds = %469
  %473 = load i32, ptr %42, align 4, !tbaa !9
  %474 = sext i32 %473 to i64
  %475 = getelementptr inbounds [2 x ptr], ptr %22, i64 0, i64 %474
  store ptr @g_51, ptr %475, align 8, !tbaa !110
  br label %476

476:                                              ; preds = %472
  %477 = load i32, ptr %42, align 4, !tbaa !9
  %478 = add nsw i32 %477, 1
  store i32 %478, ptr %42, align 4, !tbaa !9
  br label %469, !llvm.loop !174

479:                                              ; preds = %469
  store i32 0, ptr %42, align 4, !tbaa !9
  br label %480

480:                                              ; preds = %487, %479
  %481 = load i32, ptr %42, align 4, !tbaa !9
  %482 = icmp slt i32 %481, 6
  br i1 %482, label %483, label %490

483:                                              ; preds = %480
  %484 = load i32, ptr %42, align 4, !tbaa !9
  %485 = sext i32 %484 to i64
  %486 = getelementptr inbounds [6 x ptr], ptr %28, i64 0, i64 %485
  store ptr getelementptr inbounds nuw (i8, ptr @g_129, i64 39), ptr %486, align 8, !tbaa !14
  br label %487

487:                                              ; preds = %483
  %488 = load i32, ptr %42, align 4, !tbaa !9
  %489 = add nsw i32 %488, 1
  store i32 %489, ptr %42, align 4, !tbaa !9
  br label %480, !llvm.loop !175

490:                                              ; preds = %480
  store i32 0, ptr %42, align 4, !tbaa !9
  br label %491

491:                                              ; preds = %498, %490
  %492 = load i32, ptr %42, align 4, !tbaa !9
  %493 = icmp slt i32 %492, 10
  br i1 %493, label %494, label %501

494:                                              ; preds = %491
  %495 = load i32, ptr %42, align 4, !tbaa !9
  %496 = sext i32 %495 to i64
  %497 = getelementptr inbounds [10 x i16], ptr %36, i64 0, i64 %496
  store i16 7, ptr %497, align 2, !tbaa !24
  br label %498

498:                                              ; preds = %494
  %499 = load i32, ptr %42, align 4, !tbaa !9
  %500 = add nsw i32 %499, 1
  store i32 %500, ptr %42, align 4, !tbaa !9
  br label %491, !llvm.loop !176

501:                                              ; preds = %491
  store i8 0, ptr @g_28, align 1, !tbaa !16
  br label %502

502:                                              ; preds = %1828, %501
  %503 = load i8, ptr @g_28, align 1, !tbaa !16
  %504 = zext i8 %503 to i32
  %505 = icmp sgt i32 %504, 48
  br i1 %505, label %506, label %1831

506:                                              ; preds = %502
  call void @llvm.lifetime.start.p0(ptr %45) #6
  store ptr @g_38, ptr %45, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %46) #6
  store ptr @g_38, ptr %46, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %47) #6
  store ptr @g_38, ptr %47, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %48) #6
  store ptr @g_38, ptr %48, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %49) #6
  store i32 1, ptr %49, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %50) #6
  store ptr @g_38, ptr %50, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %51) #6
  store ptr %49, ptr %51, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %52) #6
  store ptr @g_38, ptr %52, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %53) #6
  store ptr @g_38, ptr %53, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %54) #6
  store ptr %49, ptr %54, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %55) #6
  store ptr @g_38, ptr %55, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %56) #6
  store ptr @g_38, ptr %56, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %57) #6
  store ptr %49, ptr %57, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %58) #6
  store ptr %49, ptr %58, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %59) #6
  store ptr @g_38, ptr %59, align 8, !tbaa !48
  %507 = getelementptr inbounds ptr, ptr %59, i64 1
  store ptr %49, ptr %507, align 8, !tbaa !48
  %508 = getelementptr inbounds ptr, ptr %59, i64 2
  store ptr null, ptr %508, align 8, !tbaa !48
  %509 = getelementptr inbounds ptr, ptr %59, i64 3
  store ptr null, ptr %509, align 8, !tbaa !48
  %510 = getelementptr inbounds ptr, ptr %59, i64 4
  store ptr %49, ptr %510, align 8, !tbaa !48
  %511 = getelementptr inbounds ptr, ptr %59, i64 5
  store ptr @g_38, ptr %511, align 8, !tbaa !48
  %512 = getelementptr inbounds ptr, ptr %59, i64 6
  store ptr null, ptr %512, align 8, !tbaa !48
  %513 = getelementptr inbounds ptr, ptr %59, i64 7
  store ptr @g_38, ptr %513, align 8, !tbaa !48
  %514 = getelementptr inbounds ptr, ptr %59, i64 8
  store ptr @g_38, ptr %514, align 8, !tbaa !48
  %515 = getelementptr inbounds [9 x ptr], ptr %59, i64 1
  store ptr %49, ptr %515, align 8, !tbaa !48
  %516 = getelementptr inbounds ptr, ptr %515, i64 1
  store ptr @g_38, ptr %516, align 8, !tbaa !48
  %517 = getelementptr inbounds ptr, ptr %515, i64 2
  store ptr @g_38, ptr %517, align 8, !tbaa !48
  %518 = getelementptr inbounds ptr, ptr %515, i64 3
  store ptr %49, ptr %518, align 8, !tbaa !48
  %519 = getelementptr inbounds ptr, ptr %515, i64 4
  store ptr %49, ptr %519, align 8, !tbaa !48
  %520 = getelementptr inbounds ptr, ptr %515, i64 5
  store ptr @g_38, ptr %520, align 8, !tbaa !48
  %521 = getelementptr inbounds ptr, ptr %515, i64 6
  store ptr @g_38, ptr %521, align 8, !tbaa !48
  %522 = getelementptr inbounds ptr, ptr %515, i64 7
  store ptr %49, ptr %522, align 8, !tbaa !48
  %523 = getelementptr inbounds ptr, ptr %515, i64 8
  store ptr %49, ptr %523, align 8, !tbaa !48
  %524 = getelementptr inbounds [9 x ptr], ptr %59, i64 2
  store ptr @g_38, ptr %524, align 8, !tbaa !48
  %525 = getelementptr inbounds ptr, ptr %524, i64 1
  store ptr null, ptr %525, align 8, !tbaa !48
  %526 = getelementptr inbounds ptr, ptr %524, i64 2
  store ptr %49, ptr %526, align 8, !tbaa !48
  %527 = getelementptr inbounds ptr, ptr %524, i64 3
  store ptr null, ptr %527, align 8, !tbaa !48
  %528 = getelementptr inbounds ptr, ptr %524, i64 4
  store ptr @g_38, ptr %528, align 8, !tbaa !48
  %529 = getelementptr inbounds ptr, ptr %524, i64 5
  store ptr @g_38, ptr %529, align 8, !tbaa !48
  %530 = getelementptr inbounds ptr, ptr %524, i64 6
  store ptr null, ptr %530, align 8, !tbaa !48
  %531 = getelementptr inbounds ptr, ptr %524, i64 7
  store ptr %49, ptr %531, align 8, !tbaa !48
  %532 = getelementptr inbounds ptr, ptr %524, i64 8
  store ptr null, ptr %532, align 8, !tbaa !48
  %533 = getelementptr inbounds [9 x ptr], ptr %59, i64 3
  store ptr %49, ptr %533, align 8, !tbaa !48
  %534 = getelementptr inbounds ptr, ptr %533, i64 1
  store ptr %49, ptr %534, align 8, !tbaa !48
  %535 = getelementptr inbounds ptr, ptr %533, i64 2
  store ptr @g_38, ptr %535, align 8, !tbaa !48
  %536 = getelementptr inbounds ptr, ptr %533, i64 3
  store ptr %49, ptr %536, align 8, !tbaa !48
  %537 = getelementptr inbounds ptr, ptr %533, i64 4
  store ptr @g_38, ptr %537, align 8, !tbaa !48
  %538 = getelementptr inbounds ptr, ptr %533, i64 5
  store ptr null, ptr %538, align 8, !tbaa !48
  %539 = getelementptr inbounds ptr, ptr %533, i64 6
  store ptr null, ptr %539, align 8, !tbaa !48
  %540 = getelementptr inbounds ptr, ptr %533, i64 7
  store ptr @g_38, ptr %540, align 8, !tbaa !48
  %541 = getelementptr inbounds ptr, ptr %533, i64 8
  store ptr %49, ptr %541, align 8, !tbaa !48
  %542 = getelementptr inbounds [9 x ptr], ptr %59, i64 4
  store ptr %49, ptr %542, align 8, !tbaa !48
  %543 = getelementptr inbounds ptr, ptr %542, i64 1
  store ptr %49, ptr %543, align 8, !tbaa !48
  %544 = getelementptr inbounds ptr, ptr %542, i64 2
  store ptr %49, ptr %544, align 8, !tbaa !48
  %545 = getelementptr inbounds ptr, ptr %542, i64 3
  store ptr null, ptr %545, align 8, !tbaa !48
  %546 = getelementptr inbounds ptr, ptr %542, i64 4
  store ptr null, ptr %546, align 8, !tbaa !48
  %547 = getelementptr inbounds ptr, ptr %542, i64 5
  store ptr @g_38, ptr %547, align 8, !tbaa !48
  %548 = getelementptr inbounds ptr, ptr %542, i64 6
  store ptr @g_38, ptr %548, align 8, !tbaa !48
  %549 = getelementptr inbounds ptr, ptr %542, i64 7
  store ptr @g_38, ptr %549, align 8, !tbaa !48
  %550 = getelementptr inbounds ptr, ptr %542, i64 8
  store ptr @g_38, ptr %550, align 8, !tbaa !48
  %551 = getelementptr inbounds [9 x ptr], ptr %59, i64 5
  store ptr @g_38, ptr %551, align 8, !tbaa !48
  %552 = getelementptr inbounds ptr, ptr %551, i64 1
  store ptr %49, ptr %552, align 8, !tbaa !48
  %553 = getelementptr inbounds ptr, ptr %551, i64 2
  store ptr %49, ptr %553, align 8, !tbaa !48
  %554 = getelementptr inbounds ptr, ptr %551, i64 3
  store ptr %49, ptr %554, align 8, !tbaa !48
  %555 = getelementptr inbounds ptr, ptr %551, i64 4
  store ptr @g_38, ptr %555, align 8, !tbaa !48
  %556 = getelementptr inbounds ptr, ptr %551, i64 5
  store ptr null, ptr %556, align 8, !tbaa !48
  %557 = getelementptr inbounds ptr, ptr %551, i64 6
  store ptr null, ptr %557, align 8, !tbaa !48
  %558 = getelementptr inbounds ptr, ptr %551, i64 7
  store ptr %49, ptr %558, align 8, !tbaa !48
  %559 = getelementptr inbounds ptr, ptr %551, i64 8
  store ptr %49, ptr %559, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %60) #6
  store ptr null, ptr %60, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %61) #6
  store i32 0, ptr %61, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %62) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_925, i64 16), ptr %62, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %63) #6
  store ptr %62, ptr %63, align 8, !tbaa !75
  call void @llvm.lifetime.start.p0(ptr %64) #6
  store ptr %63, ptr %64, align 8, !tbaa !93
  call void @llvm.lifetime.start.p0(ptr %65) #6
  store i32 464825283, ptr %65, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %66) #6
  store ptr @g_51, ptr %66, align 8, !tbaa !110
  call void @llvm.lifetime.start.p0(ptr %67) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %67, ptr align 16 @__const.func_22.l_1730, i64 80, i1 false)
  call void @llvm.lifetime.start.p0(ptr %68) #6
  call void @llvm.lifetime.start.p0(ptr %69) #6
  %560 = load i32, ptr @g_80, align 4, !tbaa !9
  %561 = add i32 %560, 1
  store i32 %561, ptr @g_80, align 4, !tbaa !9
  %562 = zext i32 %561 to i64
  %563 = load ptr, ptr %14, align 8, !tbaa !48
  %564 = icmp eq ptr %13, %563
  %565 = zext i1 %564 to i32
  %566 = sext i32 %565 to i64
  %567 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_30, i64 8), align 8, !tbaa !17
  %568 = call i64 @safe_sub_func_uint64_t_u_u(i64 noundef %566, i64 noundef %567)
  %569 = load i8, ptr %7, align 4, !tbaa !16
  %570 = sext i8 %569 to i64
  %571 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %568, i64 noundef %570)
  %572 = trunc i64 %571 to i16
  %573 = call ptr @func_83(i16 noundef signext %572)
  %574 = load i64, ptr %9, align 8, !tbaa !17
  %575 = call zeroext i16 @func_56(i64 noundef %562, ptr noundef @g_38, ptr noundef %573, ptr noundef %49, i64 noundef %574)
  %576 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %575, i32 noundef 6)
  %577 = zext i16 %576 to i32
  %578 = load i32, ptr %13, align 4, !tbaa !9
  %579 = xor i32 %578, %577
  store i32 %579, ptr %13, align 4, !tbaa !9
  %580 = load ptr, ptr %14, align 8, !tbaa !48
  %581 = load i32, ptr %580, align 4, !tbaa !9
  %582 = icmp ne i32 %581, 0
  br i1 %582, label %583, label %594

583:                                              ; preds = %506
  %584 = load i64, ptr %8, align 8, !tbaa !17
  %585 = load i32, ptr %11, align 4, !tbaa !9
  %586 = trunc i32 %585 to i16
  %587 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %586, i32 noundef 6)
  %588 = zext i16 %587 to i64
  %589 = or i64 %584, %588
  %590 = load ptr, ptr %48, align 8, !tbaa !48
  %591 = load i32, ptr %590, align 4, !tbaa !9
  %592 = sext i32 %591 to i64
  %593 = icmp ult i64 %589, %592
  br label %594

594:                                              ; preds = %583, %506
  %595 = phi i1 [ false, %506 ], [ %593, %583 ]
  br i1 %595, label %596, label %726

596:                                              ; preds = %594
  call void @llvm.lifetime.start.p0(ptr %70) #6
  call void @llvm.lifetime.start.p0(ptr %71) #6
  store i16 14554, ptr %71, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %72) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_107, i64 4), ptr %72, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %73) #6
  store i32 1, ptr %73, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %74) #6
  store i32 0, ptr %74, align 4, !tbaa !9
  br label %597

597:                                              ; preds = %604, %596
  %598 = load i32, ptr %74, align 4, !tbaa !9
  %599 = icmp slt i32 %598, 1
  br i1 %599, label %600, label %607

600:                                              ; preds = %597
  %601 = load i32, ptr %74, align 4, !tbaa !9
  %602 = sext i32 %601 to i64
  %603 = getelementptr inbounds [1 x i8], ptr %70, i64 0, i64 %602
  store i8 -87, ptr %603, align 1, !tbaa !16
  br label %604

604:                                              ; preds = %600
  %605 = load i32, ptr %74, align 4, !tbaa !9
  %606 = add nsw i32 %605, 1
  store i32 %606, ptr %74, align 4, !tbaa !9
  br label %597, !llvm.loop !177

607:                                              ; preds = %597
  %608 = load ptr, ptr %46, align 8, !tbaa !48
  %609 = load i32, ptr %608, align 4, !tbaa !9
  %610 = getelementptr inbounds [1 x i8], ptr %70, i64 0, i64 0
  %611 = load i8, ptr %610, align 1, !tbaa !16
  %612 = add i8 %611, -1
  store i8 %612, ptr %610, align 1, !tbaa !16
  %613 = zext i8 %611 to i16
  %614 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %613, i32 noundef 15)
  %615 = zext i16 %614 to i32
  %616 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %617 = load i64, ptr %616, align 8, !tbaa !17
  %618 = getelementptr inbounds [4 x [5 x [1 x ptr]]], ptr %15, i64 0, i64 2
  %619 = getelementptr inbounds [5 x [1 x ptr]], ptr %618, i64 0, i64 3
  %620 = getelementptr inbounds [1 x ptr], ptr %619, i64 0, i64 0
  %621 = load ptr, ptr %620, align 8, !tbaa !123
  store ptr %621, ptr getelementptr inbounds nuw (i8, ptr @g_1418, i64 280), align 8, !tbaa !123
  %622 = icmp eq ptr %621, null
  %623 = zext i1 %622 to i32
  %624 = trunc i32 %623 to i8
  %625 = load i32, ptr %10, align 4, !tbaa !9
  %626 = trunc i32 %625 to i8
  %627 = call zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %624, i8 noundef zeroext %626)
  %628 = zext i8 %627 to i64
  %629 = icmp ne i64 %617, %628
  br i1 %629, label %634, label %630

630:                                              ; preds = %607
  %631 = load volatile ptr, ptr @g_1221, align 8, !tbaa !52
  %632 = load i64, ptr %631, align 8, !tbaa !17
  %633 = icmp ne i64 %632, 0
  br label %634

634:                                              ; preds = %630, %607
  %635 = phi i1 [ true, %607 ], [ %633, %630 ]
  %636 = zext i1 %635 to i32
  %637 = icmp sge i32 %615, %636
  %638 = zext i1 %637 to i32
  %639 = trunc i32 %638 to i8
  %640 = load i32, ptr @g_38, align 4, !tbaa !9
  %641 = call zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext %639, i32 noundef %640)
  %642 = zext i8 %641 to i32
  %643 = load ptr, ptr %50, align 8, !tbaa !48
  store i32 %642, ptr %643, align 4, !tbaa !9
  %644 = sext i32 %642 to i64
  %645 = or i64 %644, 8
  %646 = icmp ne i64 %645, 37
  br i1 %646, label %647, label %651

647:                                              ; preds = %634
  %648 = load ptr, ptr %48, align 8, !tbaa !48
  %649 = load i32, ptr %648, align 4, !tbaa !9
  %650 = icmp ne i32 %649, 0
  br label %651

651:                                              ; preds = %647, %634
  %652 = phi i1 [ false, %634 ], [ %650, %647 ]
  %653 = zext i1 %652 to i32
  %654 = getelementptr inbounds [1 x i8], ptr %70, i64 0, i64 0
  %655 = load i8, ptr %654, align 1, !tbaa !16
  %656 = load i64, ptr %9, align 8, !tbaa !17
  %657 = trunc i64 %656 to i32
  %658 = call zeroext i8 @safe_rshift_func_uint8_t_u_u(i8 noundef zeroext %655, i32 noundef %657)
  %659 = zext i8 %658 to i32
  %660 = load i16, ptr %71, align 2, !tbaa !24
  %661 = sext i16 %660 to i32
  %662 = or i32 %659, %661
  %663 = icmp ne i32 %662, 0
  br i1 %663, label %665, label %664

664:                                              ; preds = %651
  br label %665

665:                                              ; preds = %664, %651
  %666 = phi i1 [ true, %651 ], [ true, %664 ]
  %667 = zext i1 %666 to i32
  %668 = sext i32 %667 to i64
  %669 = icmp ne i64 %668, 3044340058
  %670 = zext i1 %669 to i32
  %671 = sext i32 %670 to i64
  %672 = load ptr, ptr %14, align 8, !tbaa !48
  %673 = load i32, ptr %672, align 4, !tbaa !9
  %674 = sext i32 %673 to i64
  %675 = call i64 @safe_mod_func_int64_t_s_s(i64 noundef %671, i64 noundef %674)
  %676 = trunc i64 %675 to i32
  %677 = load i8, ptr %7, align 4, !tbaa !16
  %678 = sext i8 %677 to i32
  %679 = call i32 @safe_sub_func_int32_t_s_s(i32 noundef %676, i32 noundef %678)
  %680 = load ptr, ptr %72, align 8, !tbaa !48
  store i32 %679, ptr %680, align 4, !tbaa !9
  %681 = zext i32 %679 to i64
  %682 = or i64 %681, -5023115856125374232
  %683 = trunc i64 %682 to i16
  %684 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %683, i16 noundef signext -24290)
  %685 = sext i16 %684 to i32
  %686 = icmp ne i32 %685, 0
  br i1 %686, label %692, label %687

687:                                              ; preds = %665
  %688 = load volatile ptr, ptr @g_470, align 8, !tbaa !56
  %689 = load i16, ptr %688, align 2, !tbaa !24
  %690 = zext i16 %689 to i32
  %691 = icmp ne i32 %690, 0
  br label %692

692:                                              ; preds = %687, %665
  %693 = phi i1 [ true, %665 ], [ %691, %687 ]
  %694 = zext i1 %693 to i32
  store i32 %694, ptr %73, align 4, !tbaa !9
  %695 = load ptr, ptr @g_337, align 8, !tbaa !66
  %696 = load ptr, ptr %695, align 8, !tbaa !68
  %697 = load ptr, ptr %696, align 8, !tbaa !64
  %698 = load ptr, ptr %697, align 8, !tbaa !56
  %699 = load i16, ptr %698, align 2, !tbaa !24
  %700 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %699, i32 noundef 15)
  %701 = sext i16 %700 to i32
  %702 = load ptr, ptr %57, align 8, !tbaa !48
  %703 = load i32, ptr %702, align 4, !tbaa !9
  %704 = load ptr, ptr %52, align 8, !tbaa !48
  %705 = load i32, ptr %704, align 4, !tbaa !9
  %706 = icmp sle i32 %703, %705
  %707 = zext i1 %706 to i32
  %708 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext -31636, i32 noundef %707)
  %709 = load i32, ptr %10, align 4, !tbaa !9
  %710 = sext i32 %709 to i64
  %711 = call i64 @safe_sub_func_uint64_t_u_u(i64 noundef 7307912638079302171, i64 noundef %710)
  %712 = load i32, ptr %10, align 4, !tbaa !9
  %713 = sext i32 %712 to i64
  %714 = icmp ult i64 %711, %713
  %715 = zext i1 %714 to i32
  %716 = trunc i32 %715 to i16
  %717 = load ptr, ptr @g_1146, align 8, !tbaa !56
  %718 = load i16, ptr %717, align 2, !tbaa !24
  %719 = zext i16 %718 to i32
  %720 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext %716, i32 noundef %719)
  %721 = zext i16 %720 to i32
  %722 = and i32 %701, %721
  %723 = load ptr, ptr %14, align 8, !tbaa !48
  %724 = load i32, ptr %723, align 4, !tbaa !9
  %725 = and i32 %722, %724
  store i32 %725, ptr %73, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %74) #6
  call void @llvm.lifetime.end.p0(ptr %73) #6
  call void @llvm.lifetime.end.p0(ptr %72) #6
  call void @llvm.lifetime.end.p0(ptr %71) #6
  call void @llvm.lifetime.end.p0(ptr %70) #6
  br label %1824

726:                                              ; preds = %594
  call void @llvm.lifetime.start.p0(ptr %75) #6
  store i16 -19134, ptr %75, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %76) #6
  store i8 -118, ptr %76, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %77) #6
  store i32 1, ptr %77, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %78) #6
  store ptr null, ptr %78, align 8, !tbaa !95
  call void @llvm.lifetime.start.p0(ptr %79) #6
  store i32 1103294371, ptr %79, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %80) #6
  store ptr @g_300, ptr %80, align 8, !tbaa !123
  call void @llvm.lifetime.start.p0(ptr %81) #6
  store i8 -2, ptr %81, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %82) #6
  store i32 -1763952397, ptr %82, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %83) #6
  store i32 -1768270393, ptr %83, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %84) #6
  call void @llvm.lifetime.start.p0(ptr %85) #6
  store i32 -582409821, ptr %85, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %86) #6
  store i32 -1, ptr %86, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %87) #6
  store i32 7, ptr %87, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %88) #6
  store i32 -554567564, ptr %88, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %89) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %89, ptr align 16 @__const.func_22.l_1644, i64 120, i1 false)
  call void @llvm.lifetime.start.p0(ptr %90) #6
  store i32 -1068196153, ptr %90, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %91) #6
  store i32 -931103632, ptr %91, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %92) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_106, i64 8), ptr %92, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %93) #6
  call void @llvm.lifetime.start.p0(ptr %94) #6
  call void @llvm.lifetime.start.p0(ptr %95) #6
  store i32 0, ptr %93, align 4, !tbaa !9
  br label %727

727:                                              ; preds = %734, %726
  %728 = load i32, ptr %93, align 4, !tbaa !9
  %729 = icmp slt i32 %728, 10
  br i1 %729, label %730, label %737

730:                                              ; preds = %727
  %731 = load i32, ptr %93, align 4, !tbaa !9
  %732 = sext i32 %731 to i64
  %733 = getelementptr inbounds [10 x i32], ptr %84, i64 0, i64 %732
  store i32 2, ptr %733, align 4, !tbaa !9
  br label %734

734:                                              ; preds = %730
  %735 = load i32, ptr %93, align 4, !tbaa !9
  %736 = add nsw i32 %735, 1
  store i32 %736, ptr %93, align 4, !tbaa !9
  br label %727, !llvm.loop !178

737:                                              ; preds = %727
  store i32 20, ptr @g_51, align 4, !tbaa !16
  br label %738

738:                                              ; preds = %925, %737
  %739 = load i32, ptr @g_51, align 4, !tbaa !16
  %740 = icmp slt i32 %739, 27
  br i1 %740, label %741, label %928

741:                                              ; preds = %738
  call void @llvm.lifetime.start.p0(ptr %96) #6
  store i64 6456196394816029632, ptr %96, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %97) #6
  store i32 1169277378, ptr %97, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %98) #6
  store i32 -179072594, ptr %98, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %99) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %99, ptr align 16 @__const.func_22.l_1444, i64 60, i1 false)
  call void @llvm.lifetime.start.p0(ptr %100) #6
  store ptr @g_1145, ptr %100, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %101) #6
  store i32 347171198, ptr %101, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %102) #6
  call void @llvm.lifetime.start.p0(ptr %103) #6
  %742 = load i64, ptr %96, align 8, !tbaa !17
  %743 = trunc i64 %742 to i16
  %744 = load ptr, ptr %14, align 8, !tbaa !48
  %745 = load i32, ptr %744, align 4, !tbaa !9
  store i32 %745, ptr %97, align 4, !tbaa !9
  %746 = trunc i32 %745 to i16
  %747 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %743, i16 noundef signext %746)
  %748 = sext i16 %747 to i32
  %749 = load i64, ptr %96, align 8, !tbaa !17
  %750 = load i64, ptr %96, align 8, !tbaa !17
  %751 = or i64 %750, 6
  %752 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %753 = load i8, ptr %752, align 1, !tbaa !16
  %754 = sext i8 %753 to i64
  %755 = icmp ne i64 %751, %754
  %756 = zext i1 %755 to i32
  %757 = icmp slt i32 %748, %756
  %758 = zext i1 %757 to i32
  %759 = sext i32 %758 to i64
  %760 = load i64, ptr %8, align 8, !tbaa !17
  %761 = or i64 %759, %760
  %762 = trunc i64 %761 to i16
  %763 = call zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext %762, i16 noundef zeroext -28924)
  %764 = icmp ne i16 %763, 0
  br i1 %764, label %765, label %766

765:                                              ; preds = %741
  store ptr null, ptr %51, align 8, !tbaa !48
  br label %780

766:                                              ; preds = %741
  store i16 0, ptr @g_306, align 2, !tbaa !24
  br label %767

767:                                              ; preds = %774, %766
  %768 = load i16, ptr @g_306, align 2, !tbaa !24
  %769 = sext i16 %768 to i32
  %770 = icmp ne i32 %769, 18
  br i1 %770, label %771, label %777

771:                                              ; preds = %767
  %772 = load i16, ptr %75, align 2, !tbaa !24
  %773 = sext i16 %772 to i32
  store i32 %773, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %922

774:                                              ; No predecessors!
  %775 = load i16, ptr @g_306, align 2, !tbaa !24
  %776 = add i16 %775, 1
  store i16 %776, ptr @g_306, align 2, !tbaa !24
  br label %767, !llvm.loop !179

777:                                              ; preds = %767
  %778 = load i8, ptr %76, align 1, !tbaa !16
  %779 = add i8 %778, -1
  store i8 %779, ptr %76, align 1, !tbaa !16
  br label %780

780:                                              ; preds = %777, %765
  store i16 0, ptr @g_520, align 2, !tbaa !24
  br label %781

781:                                              ; preds = %918, %780
  %782 = load i16, ptr @g_520, align 2, !tbaa !24
  %783 = sext i16 %782 to i32
  %784 = icmp sgt i32 %783, 28
  br i1 %784, label %785, label %921

785:                                              ; preds = %781
  call void @llvm.lifetime.start.p0(ptr %105) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %105, ptr align 16 @__const.func_22.l_1490, i64 28, i1 false)
  call void @llvm.lifetime.start.p0(ptr %106) #6
  store i32 0, ptr @g_955, align 4, !tbaa !9
  br label %786

786:                                              ; preds = %804, %785
  %787 = load i32, ptr @g_955, align 4, !tbaa !9
  %788 = icmp ule i32 %787, 2
  br i1 %788, label %789, label %807

789:                                              ; preds = %786
  call void @llvm.lifetime.start.p0(ptr %107) #6
  call void @llvm.lifetime.start.p0(ptr %108) #6
  %790 = load i32, ptr @g_955, align 4, !tbaa !9
  %791 = zext i32 %790 to i64
  %792 = getelementptr inbounds nuw [4 x i64], ptr @g_47, i64 0, i64 %791
  %793 = load i64, ptr %792, align 8, !tbaa !17
  %794 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext 1, i16 noundef signext 1)
  %795 = sext i16 %794 to i64
  %796 = icmp ne i64 187415601, %795
  %797 = zext i1 %796 to i32
  %798 = load i32, ptr @g_955, align 4, !tbaa !9
  %799 = zext i32 %798 to i64
  %800 = getelementptr inbounds nuw [5 x [3 x i32]], ptr %99, i64 0, i64 %799
  %801 = load i32, ptr @g_955, align 4, !tbaa !9
  %802 = zext i32 %801 to i64
  %803 = getelementptr inbounds nuw [3 x i32], ptr %800, i64 0, i64 %802
  store i32 %797, ptr %803, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %108) #6
  call void @llvm.lifetime.end.p0(ptr %107) #6
  br label %804

804:                                              ; preds = %789
  %805 = load i32, ptr @g_955, align 4, !tbaa !9
  %806 = add i32 %805, 1
  store i32 %806, ptr @g_955, align 4, !tbaa !9
  br label %786, !llvm.loop !180

807:                                              ; preds = %786
  store i32 0, ptr %49, align 4, !tbaa !9
  br label %808

808:                                              ; preds = %836, %807
  %809 = load i32, ptr %49, align 4, !tbaa !9
  %810 = icmp sgt i32 %809, -6
  br i1 %810, label %811, label %839

811:                                              ; preds = %808
  call void @llvm.lifetime.start.p0(ptr %109) #6
  store ptr @g_121, ptr %109, align 8, !tbaa !95
  call void @llvm.lifetime.start.p0(ptr %110) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_1459, i64 1), ptr %110, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %111) #6
  store ptr %110, ptr %111, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %112) #6
  store ptr %111, ptr %112, align 8, !tbaa !73
  %812 = getelementptr inbounds [5 x ptr], ptr %18, i64 0, i64 1
  %813 = load ptr, ptr %812, align 8, !tbaa !95
  %814 = load ptr, ptr %109, align 8, !tbaa !95
  %815 = icmp eq ptr %813, %814
  %816 = zext i1 %815 to i32
  %817 = load ptr, ptr %112, align 8, !tbaa !73
  store ptr null, ptr %817, align 8, !tbaa !10
  store ptr null, ptr %60, align 8, !tbaa !10
  %818 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %819 = load ptr, ptr %818, align 8, !tbaa !56
  %820 = load i16, ptr %819, align 2, !tbaa !24
  %821 = load i8, ptr %76, align 1, !tbaa !16
  store i8 %821, ptr getelementptr (i8, ptr @g_1459, i64 1), align 1, !tbaa !16
  %822 = zext i8 %821 to i32
  %823 = icmp ne i32 %822, 0
  br i1 %823, label %825, label %824

824:                                              ; preds = %811
  br label %825

825:                                              ; preds = %824, %811
  %826 = phi i1 [ true, %811 ], [ true, %824 ]
  %827 = zext i1 %826 to i32
  %828 = trunc i32 %827 to i16
  %829 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %820, i16 noundef zeroext %828)
  %830 = zext i16 %829 to i32
  %831 = load volatile ptr, ptr @g_1463, align 8, !tbaa !48
  store i32 %830, ptr %831, align 4, !tbaa !9
  %832 = load i32, ptr %11, align 4, !tbaa !9
  %833 = load volatile ptr, ptr @g_1464, align 8, !tbaa !48
  %834 = load i32, ptr %833, align 4, !tbaa !9
  %835 = or i32 %834, %832
  store i32 %835, ptr %833, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %112) #6
  call void @llvm.lifetime.end.p0(ptr %111) #6
  call void @llvm.lifetime.end.p0(ptr %110) #6
  call void @llvm.lifetime.end.p0(ptr %109) #6
  br label %836

836:                                              ; preds = %825
  %837 = load i32, ptr %49, align 4, !tbaa !9
  %838 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %837, i32 noundef 2)
  store i32 %838, ptr %49, align 4, !tbaa !9
  br label %808, !llvm.loop !181

839:                                              ; preds = %808
  store i32 23, ptr @g_1048, align 4, !tbaa !9
  br label %840

840:                                              ; preds = %882, %839
  %841 = load i32, ptr @g_1048, align 4, !tbaa !9
  %842 = icmp sle i32 %841, 18
  br i1 %842, label %843, label %885

843:                                              ; preds = %840
  call void @llvm.lifetime.start.p0(ptr %113) #6
  store i32 -824970949, ptr %113, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %114) #6
  call void @llvm.lifetime.start.p0(ptr %115) #6
  store i32 0, ptr %115, align 4, !tbaa !9
  br label %844

844:                                              ; preds = %851, %843
  %845 = load i32, ptr %115, align 4, !tbaa !9
  %846 = icmp slt i32 %845, 6
  br i1 %846, label %847, label %854

847:                                              ; preds = %844
  %848 = load i32, ptr %115, align 4, !tbaa !9
  %849 = sext i32 %848 to i64
  %850 = getelementptr inbounds [6 x ptr], ptr %114, i64 0, i64 %849
  store ptr null, ptr %850, align 8, !tbaa !48
  br label %851

851:                                              ; preds = %847
  %852 = load i32, ptr %115, align 4, !tbaa !9
  %853 = add nsw i32 %852, 1
  store i32 %853, ptr %115, align 4, !tbaa !9
  br label %844, !llvm.loop !182

854:                                              ; preds = %844
  %855 = load volatile ptr, ptr @g_1195, align 8, !tbaa !58
  %856 = load ptr, ptr %855, align 8, !tbaa !48
  %857 = load volatile ptr, ptr @g_1467, align 8, !tbaa !58
  store ptr %856, ptr %857, align 8, !tbaa !48
  %858 = load ptr, ptr %19, align 8, !tbaa !68
  store ptr %858, ptr %100, align 8, !tbaa !68
  %859 = load i32, ptr %113, align 4, !tbaa !9
  %860 = load ptr, ptr %21, align 8, !tbaa !50
  %861 = icmp ne ptr %860, @g_1221
  %862 = zext i1 %861 to i32
  %863 = trunc i32 %862 to i16
  %864 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %863, i32 noundef 9)
  %865 = sext i16 %864 to i64
  %866 = icmp eq i64 %865, -1
  %867 = zext i1 %866 to i32
  %868 = load i32, ptr %11, align 4, !tbaa !9
  %869 = trunc i32 %868 to i16
  %870 = load i8, ptr %76, align 1, !tbaa !16
  %871 = zext i8 %870 to i32
  %872 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %869, i32 noundef %871)
  %873 = load i8, ptr %76, align 1, !tbaa !16
  %874 = zext i8 %873 to i32
  %875 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %872, i32 noundef %874)
  %876 = sext i16 %875 to i64
  %877 = xor i64 %876, 65535
  %878 = trunc i64 %877 to i32
  %879 = call i32 @safe_div_func_int32_t_s_s(i32 noundef %859, i32 noundef %878)
  store i32 %879, ptr %113, align 4, !tbaa !9
  %880 = load i64, ptr %9, align 8, !tbaa !17
  %881 = trunc i64 %880 to i32
  store i32 %881, ptr %6, align 4
  store i32 1, ptr %104, align 4
  call void @llvm.lifetime.end.p0(ptr %115) #6
  call void @llvm.lifetime.end.p0(ptr %114) #6
  call void @llvm.lifetime.end.p0(ptr %113) #6
  br label %917

882:                                              ; No predecessors!
  %883 = load i32, ptr @g_1048, align 4, !tbaa !9
  %884 = add nsw i32 %883, -1
  store i32 %884, ptr @g_1048, align 4, !tbaa !9
  br label %840, !llvm.loop !183

885:                                              ; preds = %840
  %886 = load i32, ptr %101, align 4, !tbaa !9
  %887 = load i16, ptr %75, align 2, !tbaa !24
  %888 = sext i16 %887 to i32
  %889 = load i32, ptr %10, align 4, !tbaa !9
  %890 = and i32 %888, %889
  %891 = trunc i32 %890 to i8
  %892 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext 6, i8 noundef zeroext %891)
  %893 = load ptr, ptr %57, align 8, !tbaa !48
  %894 = load i32, ptr %893, align 4, !tbaa !9
  %895 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %892, i32 noundef %894)
  %896 = sext i8 %895 to i32
  %897 = icmp ne i32 %896, 0
  br i1 %897, label %898, label %902

898:                                              ; preds = %885
  %899 = load i8, ptr %76, align 1, !tbaa !16
  %900 = zext i8 %899 to i32
  %901 = icmp ne i32 %900, 0
  br label %902

902:                                              ; preds = %898, %885
  %903 = phi i1 [ false, %885 ], [ %901, %898 ]
  %904 = zext i1 %903 to i32
  %905 = sext i32 %904 to i64
  %906 = call i64 @safe_div_func_uint64_t_u_u(i64 noundef %905, i64 noundef -1)
  %907 = getelementptr inbounds [7 x i32], ptr %105, i64 0, i64 3
  %908 = load i32, ptr %907, align 4, !tbaa !9
  %909 = sext i32 %908 to i64
  %910 = icmp ugt i64 %906, %909
  br i1 %910, label %911, label %913

911:                                              ; preds = %902
  %912 = load i32, ptr %61, align 4, !tbaa !9
  store i32 %912, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %917

913:                                              ; preds = %902
  %914 = getelementptr inbounds [5 x [3 x i32]], ptr %99, i64 0, i64 1
  %915 = getelementptr inbounds [3 x i32], ptr %914, i64 0, i64 1
  %916 = load i32, ptr %915, align 4, !tbaa !9
  store i32 %916, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %917

917:                                              ; preds = %913, %911, %854
  call void @llvm.lifetime.end.p0(ptr %106) #6
  call void @llvm.lifetime.end.p0(ptr %105) #6
  br label %922

918:                                              ; No predecessors!
  %919 = load i16, ptr @g_520, align 2, !tbaa !24
  %920 = call zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext %919, i16 noundef zeroext 7)
  store i16 %920, ptr @g_520, align 2, !tbaa !24
  br label %781, !llvm.loop !184

921:                                              ; preds = %781
  store i32 0, ptr %104, align 4
  br label %922

922:                                              ; preds = %921, %917, %771
  call void @llvm.lifetime.end.p0(ptr %103) #6
  call void @llvm.lifetime.end.p0(ptr %102) #6
  call void @llvm.lifetime.end.p0(ptr %101) #6
  call void @llvm.lifetime.end.p0(ptr %100) #6
  call void @llvm.lifetime.end.p0(ptr %99) #6
  call void @llvm.lifetime.end.p0(ptr %98) #6
  call void @llvm.lifetime.end.p0(ptr %97) #6
  call void @llvm.lifetime.end.p0(ptr %96) #6
  %923 = load i32, ptr %104, align 4
  switch i32 %923, label %1821 [
    i32 0, label %924
  ]

924:                                              ; preds = %922
  br label %925

925:                                              ; preds = %924
  %926 = load i32, ptr @g_51, align 4, !tbaa !16
  %927 = add nsw i32 %926, 1
  store i32 %927, ptr @g_51, align 4, !tbaa !16
  br label %738, !llvm.loop !185

928:                                              ; preds = %738
  %929 = call signext i8 @safe_rshift_func_int8_t_s_u(i8 noundef signext -114, i32 noundef 2)
  %930 = icmp ne i8 %929, 0
  br i1 %930, label %931, label %1194

931:                                              ; preds = %928
  call void @llvm.lifetime.start.p0(ptr %116) #6
  store ptr @g_1498, ptr %116, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %117) #6
  store i32 1786305071, ptr %117, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %118) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %118, ptr align 4 @__const.func_22.l_1512, i64 4, i1 false)
  %932 = load i8, ptr %7, align 4, !tbaa !16
  %933 = sext i8 %932 to i32
  %934 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %935 = load i8, ptr %934, align 1, !tbaa !16
  %936 = sext i8 %935 to i32
  %937 = or i32 %936, %933
  %938 = trunc i32 %937 to i8
  store i8 %938, ptr %934, align 1, !tbaa !16
  %939 = sext i8 %938 to i32
  %940 = load ptr, ptr %116, align 8, !tbaa !14
  %941 = load i8, ptr %940, align 1, !tbaa !16
  %942 = sext i8 %941 to i32
  %943 = xor i32 %942, %939
  %944 = trunc i32 %943 to i8
  store i8 %944, ptr %940, align 1, !tbaa !16
  %945 = load i32, ptr @g_1048, align 4, !tbaa !9
  %946 = trunc i32 %945 to i8
  %947 = load ptr, ptr %55, align 8, !tbaa !48
  %948 = load i32, ptr %947, align 4, !tbaa !9
  %949 = trunc i32 %948 to i8
  %950 = call zeroext i8 @safe_div_func_uint8_t_u_u(i8 noundef zeroext %946, i8 noundef zeroext %949)
  %951 = zext i8 %950 to i64
  %952 = load i64, ptr %8, align 8, !tbaa !17
  %953 = and i64 %951, %952
  %954 = call zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext 1, i16 noundef zeroext 28357)
  %955 = zext i16 %954 to i32
  store i32 %955, ptr %77, align 4, !tbaa !9
  %956 = sext i32 %955 to i64
  %957 = or i64 -1, %956
  %958 = xor i64 %957, -1
  %959 = load i8, ptr %7, align 4, !tbaa !16
  %960 = sext i8 %959 to i64
  %961 = icmp sge i64 %958, %960
  %962 = xor i1 %961, true
  %963 = zext i1 %962 to i32
  %964 = sext i32 %963 to i64
  %965 = load i64, ptr %8, align 8, !tbaa !17
  %966 = icmp ule i64 %964, %965
  br i1 %966, label %968, label %967

967:                                              ; preds = %931
  br label %968

968:                                              ; preds = %967, %931
  %969 = phi i1 [ true, %931 ], [ true, %967 ]
  %970 = zext i1 %969 to i32
  %971 = load i32, ptr %117, align 4, !tbaa !9
  %972 = and i32 %971, %970
  store i32 %972, ptr %117, align 4, !tbaa !9
  %973 = trunc i32 %972 to i16
  %974 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %973, i16 noundef zeroext 0)
  %975 = zext i16 %974 to i32
  %976 = icmp ne i32 %975, 0
  br i1 %976, label %981, label %977

977:                                              ; preds = %968
  %978 = load i8, ptr %7, align 4, !tbaa !16
  %979 = sext i8 %978 to i32
  %980 = icmp ne i32 %979, 0
  br i1 %980, label %981, label %1108

981:                                              ; preds = %977, %968
  call void @llvm.lifetime.start.p0(ptr %119) #6
  store i8 -7, ptr %119, align 1, !tbaa !16
  store i16 0, ptr @g_306, align 2, !tbaa !24
  br label %982

982:                                              ; preds = %1040, %981
  %983 = load i16, ptr @g_306, align 2, !tbaa !24
  %984 = sext i16 %983 to i32
  %985 = icmp sgt i32 %984, -1
  br i1 %985, label %986, label %1043

986:                                              ; preds = %982
  call void @llvm.lifetime.start.p0(ptr %120) #6
  %987 = getelementptr inbounds [2 x ptr], ptr %22, i64 0, i64 0
  store ptr %987, ptr %120, align 8, !tbaa !88
  call void @llvm.lifetime.start.p0(ptr %121) #6
  store i32 -9, ptr %121, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %122) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %122, ptr align 16 @__const.func_22.l_1520, i64 40, i1 false)
  call void @llvm.lifetime.start.p0(ptr %123) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_129, i64 39), ptr %123, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %124) #6
  %988 = getelementptr inbounds [2 x ptr], ptr %22, i64 0, i64 1
  %989 = load ptr, ptr %988, align 8, !tbaa !110
  %990 = load ptr, ptr %120, align 8, !tbaa !88
  store ptr %989, ptr %990, align 8, !tbaa !110
  %991 = load ptr, ptr %53, align 8, !tbaa !48
  %992 = load i32, ptr %991, align 4, !tbaa !9
  %993 = and i32 %992, -9
  store i32 %993, ptr %991, align 4, !tbaa !9
  %994 = load ptr, ptr %120, align 8, !tbaa !88
  %995 = load ptr, ptr %994, align 8, !tbaa !110
  %996 = load ptr, ptr %120, align 8, !tbaa !88
  %997 = load ptr, ptr %996, align 8, !tbaa !110
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %995, ptr align 4 %997, i64 4, i1 false), !tbaa.struct !186
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %118, ptr align 4 %995, i64 4, i1 false), !tbaa.struct !186
  %998 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext 3, i32 noundef 0)
  %999 = sext i8 %998 to i32
  %1000 = icmp ne i32 %999, 0
  br i1 %1000, label %1001, label %1007

1001:                                             ; preds = %986
  %1002 = load volatile ptr, ptr @g_1467, align 8, !tbaa !58
  %1003 = load ptr, ptr %1002, align 8, !tbaa !48
  %1004 = load i32, ptr %1003, align 4, !tbaa !9
  %1005 = sext i32 %1004 to i64
  %1006 = icmp sgt i64 %1005, 278861618
  br label %1007

1007:                                             ; preds = %1001, %986
  %1008 = phi i1 [ false, %986 ], [ %1006, %1001 ]
  %1009 = zext i1 %1008 to i32
  %1010 = sext i32 %1009 to i64
  %1011 = or i64 %1010, -5
  %1012 = trunc i64 %1011 to i8
  %1013 = call zeroext i8 @safe_div_func_uint8_t_u_u(i8 noundef zeroext %1012, i8 noundef zeroext -122)
  %1014 = zext i8 %1013 to i64
  %1015 = icmp uge i64 %1014, 1
  br i1 %1015, label %1017, label %1016

1016:                                             ; preds = %1007
  br label %1017

1017:                                             ; preds = %1016, %1007
  %1018 = phi i1 [ true, %1007 ], [ true, %1016 ]
  %1019 = zext i1 %1018 to i32
  %1020 = icmp sge i32 %1019, 1
  %1021 = zext i1 %1020 to i32
  %1022 = getelementptr inbounds [10 x i32], ptr %122, i64 0, i64 1
  store i32 %1021, ptr %1022, align 4, !tbaa !9
  %1023 = trunc i32 %1021 to i16
  %1024 = call zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext %1023, i16 noundef zeroext -8)
  %1025 = zext i16 %1024 to i32
  %1026 = load ptr, ptr %45, align 8, !tbaa !48
  store i32 %1025, ptr %1026, align 4, !tbaa !9
  %1027 = icmp ne i32 %1025, 0
  %1028 = xor i1 %1027, true
  %1029 = zext i1 %1028 to i32
  %1030 = load i8, ptr %76, align 1, !tbaa !16
  %1031 = zext i8 %1030 to i32
  %1032 = load ptr, ptr %123, align 8, !tbaa !14
  %1033 = load i8, ptr %1032, align 1, !tbaa !16
  %1034 = zext i8 %1033 to i32
  %1035 = or i32 %1034, %1031
  %1036 = trunc i32 %1035 to i8
  store i8 %1036, ptr %1032, align 1, !tbaa !16
  %1037 = load ptr, ptr %120, align 8, !tbaa !88
  %1038 = load ptr, ptr %1037, align 8, !tbaa !110
  %1039 = load ptr, ptr %120, align 8, !tbaa !88
  store ptr %1038, ptr %1039, align 8, !tbaa !110
  call void @llvm.lifetime.end.p0(ptr %124) #6
  call void @llvm.lifetime.end.p0(ptr %123) #6
  call void @llvm.lifetime.end.p0(ptr %122) #6
  call void @llvm.lifetime.end.p0(ptr %121) #6
  call void @llvm.lifetime.end.p0(ptr %120) #6
  br label %1040

1040:                                             ; preds = %1017
  %1041 = load i16, ptr @g_306, align 2, !tbaa !24
  %1042 = call zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext %1041, i16 noundef zeroext 2)
  store i16 %1042, ptr @g_306, align 2, !tbaa !24
  br label %982, !llvm.loop !187

1043:                                             ; preds = %982
  %1044 = load ptr, ptr %53, align 8, !tbaa !48
  store i32 2, ptr %1044, align 4, !tbaa !9
  %1045 = load ptr, ptr %54, align 8, !tbaa !48
  %1046 = load i32, ptr %1045, align 4, !tbaa !9
  %1047 = icmp slt i32 2, %1046
  %1048 = zext i1 %1047 to i32
  %1049 = load ptr, ptr %54, align 8, !tbaa !48
  store i32 %1048, ptr %1049, align 4, !tbaa !9
  %1050 = load volatile i16, ptr getelementptr inbounds nuw (i8, ptr @g_369, i64 2), align 2, !tbaa !24
  %1051 = trunc i16 %1050 to i8
  %1052 = call zeroext i8 @safe_unary_minus_func_uint8_t_u(i8 noundef zeroext %1051)
  %1053 = zext i8 %1052 to i16
  %1054 = load i32, ptr %10, align 4, !tbaa !9
  %1055 = load ptr, ptr %54, align 8, !tbaa !48
  %1056 = load i32, ptr %1055, align 4, !tbaa !9
  %1057 = load i8, ptr %7, align 4, !tbaa !16
  %1058 = sext i8 %1057 to i32
  %1059 = icmp ne i32 %1056, %1058
  %1060 = zext i1 %1059 to i32
  %1061 = trunc i32 %1060 to i8
  %1062 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %1063 = load i8, ptr %1062, align 1, !tbaa !16
  %1064 = sext i8 %1063 to i32
  %1065 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %1061, i32 noundef %1064)
  %1066 = load i8, ptr %7, align 4, !tbaa !16
  %1067 = sext i8 %1066 to i32
  %1068 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %1065, i32 noundef %1067)
  %1069 = sext i8 %1068 to i32
  %1070 = load ptr, ptr %56, align 8, !tbaa !48
  store i32 %1069, ptr %1070, align 4, !tbaa !9
  %1071 = trunc i32 %1069 to i16
  %1072 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %1071, i16 noundef signext 1)
  %1073 = sext i16 %1072 to i32
  %1074 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %1075 = load i8, ptr %1074, align 1, !tbaa !16
  %1076 = sext i8 %1075 to i32
  %1077 = icmp ne i32 %1073, %1076
  %1078 = zext i1 %1077 to i32
  %1079 = load i8, ptr %118, align 4, !tbaa !16
  %1080 = sext i8 %1079 to i32
  %1081 = icmp slt i32 %1078, %1080
  %1082 = zext i1 %1081 to i32
  %1083 = trunc i32 %1082 to i16
  %1084 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %1053, i16 noundef zeroext %1083)
  %1085 = zext i16 %1084 to i32
  %1086 = load i8, ptr %119, align 1, !tbaa !16
  %1087 = sext i8 %1086 to i32
  %1088 = or i32 %1087, %1085
  %1089 = trunc i32 %1088 to i8
  store i8 %1089, ptr %119, align 1, !tbaa !16
  %1090 = sext i8 %1089 to i32
  store i32 %1090, ptr %77, align 4, !tbaa !9
  %1091 = trunc i32 %1090 to i8
  %1092 = load i32, ptr %11, align 4, !tbaa !9
  %1093 = call signext i8 @safe_rshift_func_int8_t_s_s(i8 noundef signext %1091, i32 noundef %1092)
  %1094 = load i8, ptr %7, align 4, !tbaa !16
  %1095 = sext i8 %1094 to i16
  %1096 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %1095, i16 noundef signext -1)
  %1097 = trunc i16 %1096 to i8
  %1098 = load i8, ptr @g_51, align 4, !tbaa !16
  %1099 = sext i8 %1098 to i32
  %1100 = call signext i8 @safe_rshift_func_int8_t_s_u(i8 noundef signext %1097, i32 noundef %1099)
  %1101 = load ptr, ptr %78, align 8, !tbaa !95
  %1102 = getelementptr inbounds [5 x ptr], ptr %18, i64 0, i64 4
  %1103 = load ptr, ptr %1102, align 16, !tbaa !95
  %1104 = icmp eq ptr %1101, %1103
  %1105 = zext i1 %1104 to i32
  %1106 = load i32, ptr %79, align 4, !tbaa !9
  %1107 = or i32 %1106, %1105
  store i32 %1107, ptr %79, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %119) #6
  br label %1193

1108:                                             ; preds = %977
  call void @llvm.lifetime.start.p0(ptr %125) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %125, ptr align 1 @__const.func_22.l_1547, i64 10, i1 false)
  call void @llvm.lifetime.start.p0(ptr %126) #6
  store i32 3, ptr %126, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %127) #6
  %1109 = load i64, ptr %8, align 8, !tbaa !17
  %1110 = icmp ne i64 %1109, 0
  br i1 %1110, label %1111, label %1152

1111:                                             ; preds = %1108
  call void @llvm.lifetime.start.p0(ptr %128) #6
  call void @llvm.lifetime.start.p0(ptr %129) #6
  store i32 -1, ptr %129, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %130) #6
  store i32 0, ptr %130, align 4, !tbaa !9
  br label %1112

1112:                                             ; preds = %1119, %1111
  %1113 = load i32, ptr %130, align 4, !tbaa !9
  %1114 = icmp slt i32 %1113, 3
  br i1 %1114, label %1115, label %1122

1115:                                             ; preds = %1112
  %1116 = load i32, ptr %130, align 4, !tbaa !9
  %1117 = sext i32 %1116 to i64
  %1118 = getelementptr inbounds [3 x ptr], ptr %128, i64 0, i64 %1117
  store ptr @g_955, ptr %1118, align 8, !tbaa !48
  br label %1119

1119:                                             ; preds = %1115
  %1120 = load i32, ptr %130, align 4, !tbaa !9
  %1121 = add nsw i32 %1120, 1
  store i32 %1121, ptr %130, align 4, !tbaa !9
  br label %1112, !llvm.loop !188

1122:                                             ; preds = %1112
  %1123 = load i32, ptr %11, align 4, !tbaa !9
  %1124 = icmp ne i32 %1123, 0
  %1125 = xor i1 %1124, true
  %1126 = zext i1 %1125 to i32
  %1127 = trunc i32 %1126 to i8
  %1128 = load ptr, ptr @g_1146, align 8, !tbaa !56
  %1129 = load i16, ptr %1128, align 2, !tbaa !24
  %1130 = load i32, ptr %10, align 4, !tbaa !9
  %1131 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %1132 = load ptr, ptr %1131, align 8, !tbaa !64
  %1133 = load ptr, ptr %1132, align 8, !tbaa !56
  %1134 = load i16, ptr %1133, align 2, !tbaa !24
  %1135 = zext i16 %1134 to i32
  %1136 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext %1129, i32 noundef %1135)
  %1137 = trunc i16 %1136 to i8
  %1138 = call signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %1127, i8 noundef signext %1137)
  %1139 = sext i8 %1138 to i32
  %1140 = getelementptr inbounds [10 x i8], ptr %125, i64 0, i64 8
  %1141 = load i8, ptr %1140, align 1, !tbaa !16
  %1142 = zext i8 %1141 to i32
  %1143 = xor i32 %1142, %1139
  %1144 = trunc i32 %1143 to i8
  store i8 %1144, ptr %1140, align 1, !tbaa !16
  store i32 56271, ptr %129, align 4, !tbaa !9
  %1145 = load volatile ptr, ptr @g_1549, align 8, !tbaa !75
  %1146 = load volatile ptr, ptr @g_1553, align 8, !tbaa !93
  store volatile ptr %1145, ptr %1146, align 8, !tbaa !75
  %1147 = load ptr, ptr %53, align 8, !tbaa !48
  %1148 = load i32, ptr %1147, align 4, !tbaa !9
  %1149 = sext i32 %1148 to i64
  %1150 = and i64 %1149, 4051458022
  %1151 = trunc i64 %1150 to i32
  store i32 %1151, ptr %1147, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %130) #6
  call void @llvm.lifetime.end.p0(ptr %129) #6
  call void @llvm.lifetime.end.p0(ptr %128) #6
  br label %1192

1152:                                             ; preds = %1108
  call void @llvm.lifetime.start.p0(ptr %131) #6
  store i32 -1238376403, ptr %131, align 4, !tbaa !9
  %1153 = load i32, ptr %131, align 4, !tbaa !9
  %1154 = add i32 %1153, -1
  store i32 %1154, ptr %131, align 4, !tbaa !9
  %1155 = load i64, ptr %8, align 8, !tbaa !17
  %1156 = icmp ne i64 %1155, 3515736091
  br i1 %1156, label %1157, label %1163

1157:                                             ; preds = %1152
  %1158 = load i32, ptr %117, align 4, !tbaa !9
  %1159 = sext i32 %1158 to i64
  %1160 = load volatile ptr, ptr @g_448, align 8, !tbaa !52
  %1161 = load i64, ptr %1160, align 8, !tbaa !17
  %1162 = icmp ne i64 %1159, %1161
  br label %1163

1163:                                             ; preds = %1157, %1152
  %1164 = phi i1 [ false, %1152 ], [ %1162, %1157 ]
  %1165 = zext i1 %1164 to i32
  %1166 = trunc i32 %1165 to i16
  %1167 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %1166, i32 noundef 13)
  %1168 = sext i16 %1167 to i32
  %1169 = load i32, ptr %117, align 4, !tbaa !9
  %1170 = icmp ne i32 %1168, %1169
  %1171 = zext i1 %1170 to i32
  %1172 = sext i32 %1171 to i64
  %1173 = icmp slt i64 %1172, 3823752438
  %1174 = zext i1 %1173 to i32
  %1175 = load ptr, ptr %55, align 8, !tbaa !48
  %1176 = load i32, ptr %1175, align 4, !tbaa !9
  %1177 = and i32 %1176, %1174
  store i32 %1177, ptr %1175, align 4, !tbaa !9
  %1178 = load i8, ptr %7, align 4, !tbaa !16
  %1179 = load ptr, ptr %80, align 8, !tbaa !123
  %1180 = icmp eq ptr null, %1179
  %1181 = zext i1 %1180 to i32
  %1182 = sext i32 %1181 to i64
  %1183 = icmp eq i64 %1182, 37024
  %1184 = zext i1 %1183 to i32
  %1185 = trunc i32 %1184 to i16
  %1186 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %1185, i16 noundef signext -1)
  %1187 = sext i16 %1186 to i32
  %1188 = load volatile ptr, ptr @g_1071, align 8, !tbaa !48
  store i32 %1187, ptr %1188, align 4, !tbaa !9
  %1189 = load i32, ptr %131, align 4, !tbaa !9
  %1190 = or i32 %1187, %1189
  %1191 = load ptr, ptr %45, align 8, !tbaa !48
  store i32 %1190, ptr %1191, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %131) #6
  br label %1192

1192:                                             ; preds = %1163, %1122
  call void @llvm.lifetime.end.p0(ptr %127) #6
  call void @llvm.lifetime.end.p0(ptr %126) #6
  call void @llvm.lifetime.end.p0(ptr %125) #6
  br label %1193

1193:                                             ; preds = %1192, %1043
  call void @llvm.lifetime.end.p0(ptr %118) #6
  call void @llvm.lifetime.end.p0(ptr %117) #6
  call void @llvm.lifetime.end.p0(ptr %116) #6
  br label %1359

1194:                                             ; preds = %928
  call void @llvm.lifetime.start.p0(ptr %132) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %132, ptr align 16 @__const.func_22.l_1589, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %133) #6
  store ptr null, ptr %133, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %134) #6
  store i16 4, ptr @g_520, align 2, !tbaa !24
  br label %1195

1195:                                             ; preds = %1330, %1194
  %1196 = load i16, ptr @g_520, align 2, !tbaa !24
  %1197 = sext i16 %1196 to i32
  %1198 = icmp sge i32 %1197, 0
  br i1 %1198, label %1199, label %1335

1199:                                             ; preds = %1195
  call void @llvm.lifetime.start.p0(ptr %135) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_107, i64 8), ptr %135, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %136) #6
  store i32 -947051238, ptr %136, align 4, !tbaa !9
  %1200 = load volatile ptr, ptr @g_1464, align 8, !tbaa !48
  %1201 = load i32, ptr %1200, align 4, !tbaa !9
  %1202 = call i32 @func_33(i32 noundef %1201)
  %1203 = getelementptr inbounds nuw %union.U0, ptr %137, i32 0, i32 0
  store i32 %1202, ptr %1203, align 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %7, ptr align 4 %7, i64 4, i1 false), !tbaa.struct !186
  %1204 = load i64, ptr %9, align 8, !tbaa !17
  store i64 %1204, ptr %8, align 8, !tbaa !17
  %1205 = trunc i64 %1204 to i16
  %1206 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %1205, i16 noundef signext 1)
  %1207 = trunc i16 %1206 to i8
  %1208 = call zeroext i8 @safe_div_func_uint8_t_u_u(i8 noundef zeroext %1207, i8 noundef zeroext -1)
  %1209 = zext i8 %1208 to i32
  %1210 = load ptr, ptr %135, align 8, !tbaa !48
  store i32 %1209, ptr %1210, align 4, !tbaa !9
  %1211 = trunc i32 %1209 to i16
  %1212 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %1211, i32 noundef 0)
  %1213 = icmp ne i16 %1212, 0
  br i1 %1213, label %1214, label %1222

1214:                                             ; preds = %1199
  call void @llvm.lifetime.start.p0(ptr %138) #6
  %1215 = load i32, ptr %136, align 4, !tbaa !9
  %1216 = icmp ne i32 %1215, 0
  br i1 %1216, label %1217, label %1218

1217:                                             ; preds = %1214
  store i32 47, ptr %104, align 4
  br label %1219

1218:                                             ; preds = %1214
  store i32 0, ptr %104, align 4
  br label %1219

1219:                                             ; preds = %1218, %1217
  call void @llvm.lifetime.end.p0(ptr %138) #6
  %1220 = load i32, ptr %104, align 4
  switch i32 %1220, label %1327 [
    i32 0, label %1221
  ]

1221:                                             ; preds = %1219
  br label %1242

1222:                                             ; preds = %1199
  %1223 = load volatile ptr, ptr @g_448, align 8, !tbaa !52
  %1224 = load i64, ptr %1223, align 8, !tbaa !17
  %1225 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext 1, i32 noundef 8)
  %1226 = zext i16 %1225 to i32
  %1227 = load i32, ptr %11, align 4, !tbaa !9
  %1228 = icmp ne i32 %1226, %1227
  %1229 = zext i1 %1228 to i32
  %1230 = load ptr, ptr %48, align 8, !tbaa !48
  store i32 %1229, ptr %1230, align 4, !tbaa !9
  %1231 = sext i32 %1229 to i64
  %1232 = icmp ne i64 %1224, %1231
  %1233 = zext i1 %1232 to i32
  %1234 = load i32, ptr %11, align 4, !tbaa !9
  %1235 = icmp ugt i32 %1233, %1234
  %1236 = zext i1 %1235 to i32
  %1237 = trunc i32 %1236 to i8
  %1238 = call signext i8 @safe_rshift_func_int8_t_s_s(i8 noundef signext %1237, i32 noundef 5)
  %1239 = sext i8 %1238 to i16
  %1240 = call ptr @func_83(i16 noundef signext %1239)
  %1241 = load volatile ptr, ptr @g_1577, align 8, !tbaa !58
  store ptr %1240, ptr %1241, align 8, !tbaa !48
  br label %1242

1242:                                             ; preds = %1222, %1221
  %1243 = load i32, ptr %10, align 4, !tbaa !9
  %1244 = icmp ne i32 %1243, 0
  br i1 %1244, label %1245, label %1246

1245:                                             ; preds = %1242
  store i32 47, ptr %104, align 4
  br label %1327

1246:                                             ; preds = %1242
  %1247 = load i64, ptr %8, align 8, !tbaa !17
  %1248 = icmp ne i64 %1247, 0
  br i1 %1248, label %1249, label %1258

1249:                                             ; preds = %1246
  %1250 = load volatile ptr, ptr @g_1293, align 8, !tbaa !58
  %1251 = load ptr, ptr %1250, align 8, !tbaa !48
  %1252 = load i32, ptr %1251, align 4, !tbaa !9
  %1253 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %1252, ptr %1253, align 4, !tbaa !9
  %1254 = load ptr, ptr @g_760, align 8, !tbaa !95
  %1255 = load volatile ptr, ptr %1254, align 8, !tbaa !58
  store ptr null, ptr %1255, align 8, !tbaa !48
  %1256 = load i8, ptr %7, align 4, !tbaa !16
  %1257 = sext i8 %1256 to i32
  store i32 %1257, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %1327

1258:                                             ; preds = %1246
  call void @llvm.lifetime.start.p0(ptr %139) #6
  call void @llvm.lifetime.start.p0(ptr %140) #6
  %1259 = getelementptr inbounds [8 x ptr], ptr %139, i64 0, i64 0
  store ptr %1259, ptr %140, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %141) #6
  store i32 1476376068, ptr %141, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %142) #6
  store i32 -150004735, ptr %142, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %143) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_997, i64 160), ptr %143, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %144) #6
  store i32 0, ptr %144, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %145) #6
  store i32 0, ptr %145, align 4, !tbaa !9
  br label %1260

1260:                                             ; preds = %1267, %1258
  %1261 = load i32, ptr %145, align 4, !tbaa !9
  %1262 = icmp slt i32 %1261, 8
  br i1 %1262, label %1263, label %1270

1263:                                             ; preds = %1260
  %1264 = load i32, ptr %145, align 4, !tbaa !9
  %1265 = sext i32 %1264 to i64
  %1266 = getelementptr inbounds [8 x ptr], ptr %139, i64 0, i64 %1265
  store ptr @g_471, ptr %1266, align 8, !tbaa !56
  br label %1267

1267:                                             ; preds = %1263
  %1268 = load i32, ptr %145, align 4, !tbaa !9
  %1269 = add nsw i32 %1268, 1
  store i32 %1269, ptr %145, align 4, !tbaa !9
  br label %1260, !llvm.loop !189

1270:                                             ; preds = %1260
  %1271 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %1272 = load ptr, ptr %1271, align 8, !tbaa !56
  %1273 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %1274 = load ptr, ptr %1273, align 8, !tbaa !64
  store ptr %1272, ptr %1274, align 8, !tbaa !56
  %1275 = load ptr, ptr %140, align 8, !tbaa !64
  store ptr @g_471, ptr %1275, align 8, !tbaa !56
  %1276 = icmp ne ptr %1272, @g_471
  %1277 = zext i1 %1276 to i32
  %1278 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext 1, i32 noundef %1277)
  %1279 = zext i16 %1278 to i32
  %1280 = load ptr, ptr %135, align 8, !tbaa !48
  %1281 = load i32, ptr %1280, align 4, !tbaa !9
  %1282 = xor i32 %1281, %1279
  store i32 %1282, ptr %1280, align 4, !tbaa !9
  %1283 = load i64, ptr %8, align 8, !tbaa !17
  %1284 = or i64 %1283, -5099033277714839280
  %1285 = load i8, ptr %7, align 4, !tbaa !16
  %1286 = sext i8 %1285 to i32
  %1287 = call i32 @func_33(i32 noundef %1286)
  %1288 = getelementptr inbounds nuw %union.U0, ptr %146, i32 0, i32 0
  store i32 %1287, ptr %1288, align 4
  %1289 = load ptr, ptr %64, align 8, !tbaa !93
  %1290 = icmp ne ptr %1289, null
  %1291 = zext i1 %1290 to i32
  %1292 = load ptr, ptr %57, align 8, !tbaa !48
  %1293 = load i32, ptr %1292, align 4, !tbaa !9
  %1294 = xor i32 %1293, %1291
  store i32 %1294, ptr %1292, align 4, !tbaa !9
  %1295 = load ptr, ptr %14, align 8, !tbaa !48
  %1296 = load i32, ptr %1295, align 4, !tbaa !9
  %1297 = icmp sge i32 %1294, %1296
  %1298 = zext i1 %1297 to i32
  %1299 = load i32, ptr %11, align 4, !tbaa !9
  %1300 = or i32 %1298, %1299
  store i32 %1300, ptr %141, align 4, !tbaa !9
  %1301 = load i32, ptr %142, align 4, !tbaa !9
  %1302 = or i32 %1300, %1301
  %1303 = load ptr, ptr %135, align 8, !tbaa !48
  store i32 %1302, ptr %1303, align 4, !tbaa !9
  %1304 = zext i32 %1302 to i64
  %1305 = and i64 %1284, %1304
  %1306 = trunc i64 %1305 to i32
  %1307 = load ptr, ptr %143, align 8, !tbaa !48
  store i32 %1306, ptr %1307, align 4, !tbaa !9
  %1308 = zext i32 %1306 to i64
  %1309 = icmp sge i64 %1308, 0
  br i1 %1309, label %1313, label %1310

1310:                                             ; preds = %1270
  %1311 = load i32, ptr %11, align 4, !tbaa !9
  %1312 = icmp ne i32 %1311, 0
  br label %1313

1313:                                             ; preds = %1310, %1270
  %1314 = phi i1 [ true, %1270 ], [ %1312, %1310 ]
  %1315 = zext i1 %1314 to i32
  %1316 = load ptr, ptr %53, align 8, !tbaa !48
  store i32 %1315, ptr %1316, align 4, !tbaa !9
  %1317 = load i32, ptr %144, align 4, !tbaa !9
  %1318 = xor i32 %1315, %1317
  %1319 = getelementptr inbounds [8 x i32], ptr %132, i64 0, i64 1
  store i32 %1318, ptr %1319, align 4, !tbaa !9
  %1320 = load ptr, ptr %133, align 8, !tbaa !48
  %1321 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr %1320, ptr %1321, align 8, !tbaa !48
  %1322 = load ptr, ptr %58, align 8, !tbaa !48
  store i32 0, ptr %1322, align 4, !tbaa !9
  %1323 = load ptr, ptr %56, align 8, !tbaa !48
  %1324 = load i32, ptr %1323, align 4, !tbaa !9
  %1325 = xor i32 %1324, 0
  store i32 %1325, ptr %1323, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %145) #6
  call void @llvm.lifetime.end.p0(ptr %144) #6
  call void @llvm.lifetime.end.p0(ptr %143) #6
  call void @llvm.lifetime.end.p0(ptr %142) #6
  call void @llvm.lifetime.end.p0(ptr %141) #6
  call void @llvm.lifetime.end.p0(ptr %140) #6
  call void @llvm.lifetime.end.p0(ptr %139) #6
  br label %1326

1326:                                             ; preds = %1313
  store i32 0, ptr %104, align 4
  br label %1327

1327:                                             ; preds = %1326, %1249, %1245, %1219
  call void @llvm.lifetime.end.p0(ptr %136) #6
  call void @llvm.lifetime.end.p0(ptr %135) #6
  %1328 = load i32, ptr %104, align 4
  switch i32 %1328, label %1356 [
    i32 0, label %1329
    i32 47, label %1335
  ]

1329:                                             ; preds = %1327
  br label %1330

1330:                                             ; preds = %1329
  %1331 = load i16, ptr @g_520, align 2, !tbaa !24
  %1332 = sext i16 %1331 to i32
  %1333 = sub nsw i32 %1332, 1
  %1334 = trunc i32 %1333 to i16
  store i16 %1334, ptr @g_520, align 2, !tbaa !24
  br label %1195, !llvm.loop !190

1335:                                             ; preds = %1327, %1195
  store i64 0, ptr %9, align 8, !tbaa !17
  br label %1336

1336:                                             ; preds = %1348, %1335
  %1337 = load i64, ptr %9, align 8, !tbaa !17
  %1338 = icmp eq i64 %1337, 19
  br i1 %1338, label %1339, label %1351

1339:                                             ; preds = %1336
  %1340 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %1341 = load ptr, ptr %1340, align 8, !tbaa !64
  %1342 = load ptr, ptr %1341, align 8, !tbaa !56
  %1343 = icmp ne ptr %1342, null
  %1344 = zext i1 %1343 to i32
  %1345 = load ptr, ptr %54, align 8, !tbaa !48
  %1346 = load i32, ptr %1345, align 4, !tbaa !9
  %1347 = or i32 %1346, %1344
  store i32 %1347, ptr %1345, align 4, !tbaa !9
  br label %1348

1348:                                             ; preds = %1339
  %1349 = load i64, ptr %9, align 8, !tbaa !17
  %1350 = add i64 %1349, 1
  store i64 %1350, ptr %9, align 8, !tbaa !17
  br label %1336, !llvm.loop !191

1351:                                             ; preds = %1336
  %1352 = load ptr, ptr %50, align 8, !tbaa !48
  store i32 9, ptr %1352, align 4, !tbaa !9
  %1353 = load ptr, ptr %54, align 8, !tbaa !48
  %1354 = load i32, ptr %1353, align 4, !tbaa !9
  %1355 = xor i32 %1354, 9
  store i32 %1355, ptr %1353, align 4, !tbaa !9
  store i32 0, ptr %104, align 4
  br label %1356

1356:                                             ; preds = %1351, %1327
  call void @llvm.lifetime.end.p0(ptr %134) #6
  call void @llvm.lifetime.end.p0(ptr %133) #6
  call void @llvm.lifetime.end.p0(ptr %132) #6
  %1357 = load i32, ptr %104, align 4
  switch i32 %1357, label %1821 [
    i32 0, label %1358
  ]

1358:                                             ; preds = %1356
  br label %1359

1359:                                             ; preds = %1358, %1193
  store i32 19880, ptr %79, align 4, !tbaa !9
  %1360 = load ptr, ptr %46, align 8, !tbaa !48
  store i32 19880, ptr %1360, align 4, !tbaa !9
  %1361 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %1362 = load ptr, ptr %1361, align 8, !tbaa !56
  %1363 = load i16, ptr %1362, align 2, !tbaa !24
  %1364 = zext i16 %1363 to i32
  %1365 = load ptr, ptr @g_339, align 8, !tbaa !64
  %1366 = load ptr, ptr %1365, align 8, !tbaa !56
  %1367 = load i16, ptr %1366, align 2, !tbaa !24
  %1368 = sext i16 %1367 to i64
  %1369 = and i64 %1368, 0
  %1370 = icmp ne i64 %1369, 0
  br i1 %1370, label %1371, label %1376

1371:                                             ; preds = %1359
  %1372 = load volatile ptr, ptr @g_470, align 8, !tbaa !56
  %1373 = load i16, ptr %1372, align 2, !tbaa !24
  %1374 = zext i16 %1373 to i32
  %1375 = icmp ne i32 %1374, 0
  br label %1376

1376:                                             ; preds = %1371, %1359
  %1377 = phi i1 [ false, %1359 ], [ %1375, %1371 ]
  %1378 = zext i1 %1377 to i32
  %1379 = xor i32 %1364, %1378
  %1380 = trunc i32 %1379 to i8
  %1381 = load i64, ptr %8, align 8, !tbaa !17
  %1382 = trunc i64 %1381 to i8
  %1383 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext %1380, i8 noundef zeroext %1382)
  %1384 = zext i8 %1383 to i32
  %1385 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext 19880, i32 noundef %1384)
  %1386 = trunc i16 %1385 to i8
  %1387 = call signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %1386, i8 noundef signext -15)
  %1388 = sext i8 %1387 to i32
  %1389 = load ptr, ptr %57, align 8, !tbaa !48
  %1390 = load i32, ptr %1389, align 4, !tbaa !9
  %1391 = and i32 %1390, %1388
  store i32 %1391, ptr %1389, align 4, !tbaa !9
  %1392 = load i64, ptr %9, align 8, !tbaa !17
  %1393 = icmp ne i64 %1392, 0
  br i1 %1393, label %1394, label %1815

1394:                                             ; preds = %1376
  call void @llvm.lifetime.start.p0(ptr %147) #6
  store ptr %79, ptr %147, align 8, !tbaa !48
  %1395 = getelementptr inbounds ptr, ptr %147, i64 1
  store ptr %79, ptr %1395, align 8, !tbaa !48
  %1396 = getelementptr inbounds ptr, ptr %147, i64 2
  store ptr %79, ptr %1396, align 8, !tbaa !48
  %1397 = getelementptr inbounds ptr, ptr %147, i64 3
  store ptr %79, ptr %1397, align 8, !tbaa !48
  %1398 = getelementptr inbounds ptr, ptr %147, i64 4
  store ptr %79, ptr %1398, align 8, !tbaa !48
  %1399 = getelementptr inbounds ptr, ptr %147, i64 5
  store ptr %79, ptr %1399, align 8, !tbaa !48
  %1400 = getelementptr inbounds ptr, ptr %147, i64 6
  store ptr %79, ptr %1400, align 8, !tbaa !48
  %1401 = getelementptr inbounds ptr, ptr %147, i64 7
  store ptr %79, ptr %1401, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %148) #6
  call void @llvm.lifetime.start.p0(ptr %149) #6
  store i32 1, ptr %149, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %150) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %150, ptr align 16 @__const.func_22.l_1681, i64 400, i1 false)
  call void @llvm.lifetime.start.p0(ptr %151) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %151, ptr align 16 @__const.func_22.l_1703, i64 54, i1 false)
  call void @llvm.lifetime.start.p0(ptr %152) #6
  store ptr @g_1146, ptr %152, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %153) #6
  call void @llvm.lifetime.start.p0(ptr %154) #6
  store i32 0, ptr %153, align 4, !tbaa !9
  br label %1402

1402:                                             ; preds = %1409, %1394
  %1403 = load i32, ptr %153, align 4, !tbaa !9
  %1404 = icmp slt i32 %1403, 3
  br i1 %1404, label %1405, label %1412

1405:                                             ; preds = %1402
  %1406 = load i32, ptr %153, align 4, !tbaa !9
  %1407 = sext i32 %1406 to i64
  %1408 = getelementptr inbounds [3 x i16], ptr %148, i64 0, i64 %1407
  store i16 -1, ptr %1408, align 2, !tbaa !24
  br label %1409

1409:                                             ; preds = %1405
  %1410 = load i32, ptr %153, align 4, !tbaa !9
  %1411 = add nsw i32 %1410, 1
  store i32 %1411, ptr %153, align 4, !tbaa !9
  br label %1402, !llvm.loop !192

1412:                                             ; preds = %1402
  %1413 = getelementptr inbounds [8 x ptr], ptr %147, i64 0, i64 4
  %1414 = load ptr, ptr %1413, align 16, !tbaa !48
  %1415 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr %1414, ptr %1415, align 8, !tbaa !48
  %1416 = load ptr, ptr @g_337, align 8, !tbaa !66
  %1417 = load ptr, ptr %1416, align 8, !tbaa !68
  %1418 = load ptr, ptr %1417, align 8, !tbaa !64
  %1419 = load ptr, ptr %1418, align 8, !tbaa !56
  %1420 = load i16, ptr %1419, align 2, !tbaa !24
  %1421 = load i64, ptr %8, align 8, !tbaa !17
  %1422 = xor i64 %1421, -1
  %1423 = trunc i64 %1422 to i16
  %1424 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %1420, i16 noundef signext %1423)
  %1425 = sext i16 %1424 to i32
  %1426 = sext i32 %1425 to i64
  %1427 = load i64, ptr %9, align 8, !tbaa !17
  %1428 = load i32, ptr %10, align 4, !tbaa !9
  %1429 = sext i32 %1428 to i64
  %1430 = icmp ult i64 %1427, %1429
  br i1 %1430, label %1435, label %1431

1431:                                             ; preds = %1412
  %1432 = load ptr, ptr %55, align 8, !tbaa !48
  %1433 = load i32, ptr %1432, align 4, !tbaa !9
  %1434 = icmp ne i32 %1433, 0
  br label %1435

1435:                                             ; preds = %1431, %1412
  %1436 = phi i1 [ true, %1412 ], [ %1434, %1431 ]
  %1437 = zext i1 %1436 to i32
  %1438 = sext i32 %1437 to i64
  %1439 = xor i64 %1438, 7
  %1440 = and i64 %1426, %1439
  %1441 = icmp uge i64 %1440, -1144821983019297643
  br i1 %1441, label %1442, label %1448

1442:                                             ; preds = %1435
  call void @llvm.lifetime.start.p0(ptr %155) #6
  store i64 -9, ptr %155, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %156) #6
  store i32 -438491246, ptr %156, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %157) #6
  store i32 821253132, ptr %157, align 4, !tbaa !9
  %1443 = getelementptr inbounds [3 x i16], ptr %148, i64 0, i64 0
  %1444 = load i16, ptr %1443, align 2, !tbaa !24
  %1445 = add i16 %1444, -1
  store i16 %1445, ptr %1443, align 2, !tbaa !24
  %1446 = load i32, ptr %65, align 4, !tbaa !9
  %1447 = add i32 %1446, 1
  store i32 %1447, ptr %65, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %157) #6
  call void @llvm.lifetime.end.p0(ptr %156) #6
  call void @llvm.lifetime.end.p0(ptr %155) #6
  br label %1769

1448:                                             ; preds = %1435
  call void @llvm.lifetime.start.p0(ptr %158) #6
  store i16 -1, ptr %158, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %159) #6
  store i32 0, ptr %159, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %160) #6
  store i32 -1, ptr %160, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %161) #6
  store i32 -606001761, ptr %161, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %162) #6
  store i32 1619264968, ptr %162, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %163) #6
  store i32 1873974343, ptr %163, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %164) #6
  store i32 -1, ptr %164, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %165) #6
  store i32 379506933, ptr %165, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %166) #6
  store i32 -1075512571, ptr %166, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %167) #6
  store i32 3, ptr %167, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %168) #6
  store i32 6, ptr %168, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %169) #6
  store i32 -930420710, ptr %169, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %170) #6
  store i32 0, ptr %170, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %171) #6
  store i32 453176816, ptr %171, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %172) #6
  store i32 1140979731, ptr %172, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %173) #6
  store i32 114974802, ptr %173, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %174) #6
  store i32 1, ptr %174, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %175) #6
  store i32 236410641, ptr %175, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %176) #6
  store ptr null, ptr %176, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %177) #6
  store ptr @g_618, ptr %177, align 8, !tbaa !52
  %1449 = load i16, ptr @g_1622, align 2, !tbaa !24
  %1450 = add i16 %1449, -1
  store i16 %1450, ptr @g_1622, align 2, !tbaa !24
  %1451 = load i32, ptr %149, align 4, !tbaa !9
  %1452 = add i32 %1451, -1
  store i32 %1452, ptr %149, align 4, !tbaa !9
  %1453 = load i64, ptr %9, align 8, !tbaa !17
  %1454 = trunc i64 %1453 to i16
  %1455 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext %1454, i32 noundef 10)
  %1456 = zext i16 %1455 to i32
  %1457 = load ptr, ptr %50, align 8, !tbaa !48
  store i32 %1456, ptr %1457, align 4, !tbaa !9
  %1458 = load volatile ptr, ptr @g_1071, align 8, !tbaa !48
  %1459 = load i32, ptr %1458, align 4, !tbaa !9
  %1460 = load i32, ptr %159, align 4, !tbaa !9
  %1461 = icmp ule i32 %1459, %1460
  %1462 = zext i1 %1461 to i32
  %1463 = icmp ule i32 %1451, %1462
  %1464 = zext i1 %1463 to i32
  %1465 = load i32, ptr %90, align 4, !tbaa !9
  %1466 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef 1750679451, i32 noundef %1465)
  %1467 = load ptr, ptr %57, align 8, !tbaa !48
  store i32 %1466, ptr %1467, align 4, !tbaa !9
  %1468 = load i32, ptr %11, align 4, !tbaa !9
  %1469 = call i32 @func_33(i32 noundef %1468)
  %1470 = getelementptr inbounds nuw %union.U0, ptr %178, i32 0, i32 0
  store i32 %1469, ptr %1470, align 4
  %1471 = load volatile ptr, ptr @g_1221, align 8, !tbaa !52
  %1472 = load i64, ptr %1471, align 8, !tbaa !17
  %1473 = load i32, ptr %10, align 4, !tbaa !9
  %1474 = sext i32 %1473 to i64
  %1475 = icmp sgt i64 %1472, %1474
  %1476 = zext i1 %1475 to i32
  %1477 = trunc i32 %1476 to i8
  %1478 = load i8, ptr %7, align 4, !tbaa !16
  %1479 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %1477, i8 noundef zeroext %1478)
  %1480 = zext i8 %1479 to i64
  %1481 = call i64 @safe_unary_minus_func_int64_t_s(i64 noundef %1480)
  %1482 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %1483 = load i8, ptr %1482, align 1, !tbaa !16
  %1484 = sext i8 %1483 to i64
  %1485 = xor i64 %1481, %1484
  br i1 true, label %1486, label %1495

1486:                                             ; preds = %1448
  %1487 = load ptr, ptr %66, align 8, !tbaa !110
  %1488 = load volatile ptr, ptr @g_1663, align 8, !tbaa !88
  store ptr %1487, ptr %1488, align 8, !tbaa !110
  %1489 = load ptr, ptr @g_121, align 8, !tbaa !58
  %1490 = load ptr, ptr %1489, align 8, !tbaa !48
  %1491 = load ptr, ptr @g_760, align 8, !tbaa !95
  %1492 = load volatile ptr, ptr %1491, align 8, !tbaa !58
  store ptr %1490, ptr %1492, align 8, !tbaa !48
  %1493 = load volatile ptr, ptr @g_976, align 8, !tbaa !58
  store ptr %1490, ptr %1493, align 8, !tbaa !48
  %1494 = load i32, ptr %10, align 4, !tbaa !9
  store i32 %1494, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %1766

1495:                                             ; preds = %1448
  call void @llvm.lifetime.start.p0(ptr %179) #6
  call void @llvm.lifetime.start.p0(ptr %180) #6
  store i8 62, ptr %180, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %181) #6
  store ptr null, ptr %181, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %182) #6
  store ptr null, ptr %182, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %183) #6
  store i32 0, ptr %183, align 4, !tbaa !9
  br label %1496

1496:                                             ; preds = %1503, %1495
  %1497 = load i32, ptr %183, align 4, !tbaa !9
  %1498 = icmp slt i32 %1497, 4
  br i1 %1498, label %1499, label %1506

1499:                                             ; preds = %1496
  %1500 = load i32, ptr %183, align 4, !tbaa !9
  %1501 = sext i32 %1500 to i64
  %1502 = getelementptr inbounds [4 x ptr], ptr %179, i64 0, i64 %1501
  store ptr %14, ptr %1502, align 8, !tbaa !58
  br label %1503

1503:                                             ; preds = %1499
  %1504 = load i32, ptr %183, align 4, !tbaa !9
  %1505 = add nsw i32 %1504, 1
  store i32 %1505, ptr %183, align 4, !tbaa !9
  br label %1496, !llvm.loop !193

1506:                                             ; preds = %1496
  %1507 = load volatile ptr, ptr @g_1577, align 8, !tbaa !58
  %1508 = load ptr, ptr %1507, align 8, !tbaa !48
  store ptr %1508, ptr %176, align 8, !tbaa !48
  %1509 = icmp eq ptr null, %149
  %1510 = zext i1 %1509 to i32
  %1511 = trunc i32 %1510 to i8
  %1512 = call signext i8 @safe_unary_minus_func_int8_t_s(i8 noundef signext %1511)
  %1513 = sext i8 %1512 to i32
  %1514 = load ptr, ptr %48, align 8, !tbaa !48
  %1515 = load i32, ptr %1514, align 4, !tbaa !9
  %1516 = sext i32 %1515 to i64
  %1517 = load volatile ptr, ptr @g_1221, align 8, !tbaa !52
  %1518 = load i64, ptr %1517, align 8, !tbaa !17
  %1519 = icmp sge i64 %1516, %1518
  %1520 = zext i1 %1519 to i32
  %1521 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %1520, i32 noundef 7)
  %1522 = zext i32 %1521 to i64
  %1523 = icmp eq i64 %1522, -1556605857381600692
  %1524 = zext i1 %1523 to i32
  %1525 = trunc i32 %1524 to i16
  %1526 = load i64, ptr %8, align 8, !tbaa !17
  %1527 = trunc i64 %1526 to i16
  %1528 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %1525, i16 noundef signext %1527)
  %1529 = sext i16 %1528 to i64
  %1530 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %1531 = load i64, ptr %1530, align 8, !tbaa !17
  %1532 = call i64 @safe_mod_func_int64_t_s_s(i64 noundef %1529, i64 noundef %1531)
  %1533 = icmp eq i64 %1532, 2665816361
  %1534 = zext i1 %1533 to i32
  %1535 = sext i32 %1534 to i64
  %1536 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %1537 = load i64, ptr %1536, align 8, !tbaa !17
  %1538 = call i64 @safe_sub_func_uint64_t_u_u(i64 noundef %1535, i64 noundef %1537)
  %1539 = load ptr, ptr %57, align 8, !tbaa !48
  %1540 = load i32, ptr %1539, align 4, !tbaa !9
  %1541 = sext i32 %1540 to i64
  %1542 = and i64 %1541, %1538
  %1543 = trunc i64 %1542 to i32
  store i32 %1543, ptr %1539, align 4, !tbaa !9
  %1544 = load i32, ptr %11, align 4, !tbaa !9
  %1545 = icmp ult i32 %1543, %1544
  %1546 = zext i1 %1545 to i32
  %1547 = sext i32 %1546 to i64
  %1548 = or i64 %1547, 1669
  %1549 = trunc i64 %1548 to i16
  %1550 = load i16, ptr %23, align 2, !tbaa !24
  %1551 = sext i16 %1550 to i32
  %1552 = call zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %1549, i32 noundef %1551)
  %1553 = zext i16 %1552 to i32
  %1554 = load ptr, ptr %56, align 8, !tbaa !48
  store i32 %1553, ptr %1554, align 4, !tbaa !9
  %1555 = load i32, ptr %10, align 4, !tbaa !9
  %1556 = icmp sle i32 %1553, %1555
  %1557 = zext i1 %1556 to i32
  %1558 = load i64, ptr %8, align 8, !tbaa !17
  %1559 = load i32, ptr %10, align 4, !tbaa !9
  %1560 = sext i32 %1559 to i64
  %1561 = and i64 %1558, %1560
  %1562 = trunc i64 %1561 to i8
  %1563 = call zeroext i8 @safe_rshift_func_uint8_t_u_u(i8 noundef zeroext %1562, i32 noundef 7)
  %1564 = zext i8 %1563 to i32
  %1565 = icmp ne i32 %1564, 0
  br i1 %1565, label %1570, label %1566

1566:                                             ; preds = %1506
  %1567 = load volatile ptr, ptr @g_1221, align 8, !tbaa !52
  %1568 = load i64, ptr %1567, align 8, !tbaa !17
  %1569 = icmp ne i64 %1568, 0
  br label %1570

1570:                                             ; preds = %1566, %1506
  %1571 = phi i1 [ true, %1506 ], [ %1569, %1566 ]
  %1572 = zext i1 %1571 to i32
  %1573 = or i32 %1513, %1572
  store i32 %1573, ptr %167, align 4, !tbaa !9
  %1574 = sext i32 %1573 to i64
  %1575 = or i64 %1574, 184365669
  %1576 = load i32, ptr %11, align 4, !tbaa !9
  %1577 = zext i32 %1576 to i64
  %1578 = icmp eq i64 %1575, %1577
  %1579 = zext i1 %1578 to i32
  %1580 = getelementptr inbounds [10 x [10 x i32]], ptr %150, i64 0, i64 7
  %1581 = getelementptr inbounds [10 x i32], ptr %1580, i64 0, i64 3
  %1582 = load i32, ptr %1581, align 4, !tbaa !9
  %1583 = icmp sge i32 %1579, %1582
  %1584 = zext i1 %1583 to i32
  store i32 %1584, ptr %91, align 4, !tbaa !9
  %1585 = load i32, ptr %10, align 4, !tbaa !9
  %1586 = icmp sgt i32 %1584, %1585
  %1587 = zext i1 %1586 to i32
  %1588 = load i32, ptr %11, align 4, !tbaa !9
  %1589 = icmp ne i32 %1587, %1588
  %1590 = zext i1 %1589 to i32
  store i32 %1590, ptr %160, align 4, !tbaa !9
  %1591 = load i32, ptr %10, align 4, !tbaa !9
  %1592 = load i8, ptr %180, align 1, !tbaa !16
  %1593 = add i8 %1592, 1
  store i8 %1593, ptr %180, align 1, !tbaa !16
  %1594 = zext i8 %1593 to i32
  %1595 = load ptr, ptr %182, align 8, !tbaa !56
  %1596 = icmp ne ptr null, %1595
  %1597 = zext i1 %1596 to i32
  %1598 = load ptr, ptr @g_1250, align 8, !tbaa !58
  %1599 = load ptr, ptr %1598, align 8, !tbaa !48
  store i32 %1597, ptr %1599, align 4, !tbaa !9
  br i1 %1596, label %1604, label %1600

1600:                                             ; preds = %1570
  %1601 = load volatile ptr, ptr @g_448, align 8, !tbaa !52
  %1602 = load i64, ptr %1601, align 8, !tbaa !17
  %1603 = icmp ne i64 %1602, 0
  br label %1604

1604:                                             ; preds = %1600, %1570
  %1605 = phi i1 [ true, %1570 ], [ %1603, %1600 ]
  %1606 = zext i1 %1605 to i32
  %1607 = load i32, ptr %10, align 4, !tbaa !9
  %1608 = icmp ne i32 %1594, %1607
  %1609 = zext i1 %1608 to i32
  %1610 = sext i32 %1609 to i64
  %1611 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_106, i64 40), align 8, !tbaa !17
  %1612 = icmp ne i64 %1610, %1611
  %1613 = zext i1 %1612 to i32
  %1614 = load i64, ptr %8, align 8, !tbaa !17
  %1615 = and i64 %1614, 4
  %1616 = icmp ne i64 %1615, 0
  br i1 %1616, label %1617, label %1620

1617:                                             ; preds = %1604
  %1618 = load i32, ptr @g_992, align 4, !tbaa !9
  %1619 = icmp ne i32 %1618, 0
  br label %1620

1620:                                             ; preds = %1617, %1604
  %1621 = phi i1 [ true, %1604 ], [ %1619, %1617 ]
  %1622 = zext i1 %1621 to i32
  %1623 = sext i32 %1622 to i64
  %1624 = load i64, ptr %9, align 8, !tbaa !17
  %1625 = icmp ule i64 %1623, %1624
  %1626 = zext i1 %1625 to i32
  %1627 = or i32 %1591, %1626
  %1628 = sext i32 %1627 to i64
  %1629 = icmp sgt i64 %1628, 8085
  %1630 = zext i1 %1629 to i32
  %1631 = trunc i32 %1630 to i16
  %1632 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %1631, i32 noundef 7)
  %1633 = sext i16 %1632 to i32
  %1634 = load i32, ptr %10, align 4, !tbaa !9
  %1635 = icmp ne i32 %1633, %1634
  %1636 = zext i1 %1635 to i32
  %1637 = load ptr, ptr %54, align 8, !tbaa !48
  store i32 %1636, ptr %1637, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %183) #6
  call void @llvm.lifetime.end.p0(ptr %182) #6
  call void @llvm.lifetime.end.p0(ptr %181) #6
  call void @llvm.lifetime.end.p0(ptr %180) #6
  call void @llvm.lifetime.end.p0(ptr %179) #6
  br label %1638

1638:                                             ; preds = %1620
  %1639 = load ptr, ptr @g_1146, align 8, !tbaa !56
  %1640 = load i16, ptr %1639, align 2, !tbaa !24
  %1641 = zext i16 %1640 to i32
  %1642 = call zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext 77, i32 noundef 3)
  %1643 = zext i8 %1642 to i32
  %1644 = xor i32 %1641, %1643
  %1645 = icmp ne i32 %1644, 0
  br i1 %1645, label %1646, label %1673

1646:                                             ; preds = %1638
  call void @llvm.lifetime.start.p0(ptr %184) #6
  call void @llvm.lifetime.start.p0(ptr %185) #6
  store i32 6, ptr %185, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %186) #6
  store i32 -795038759, ptr %186, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %187) #6
  store i32 1, ptr %187, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %188) #6
  store i32 -1337077326, ptr %188, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %189) #6
  call void @llvm.memset.p0.i64(ptr align 16 %189, i8 0, i64 36, i1 false)
  call void @llvm.lifetime.start.p0(ptr %190) #6
  store i32 0, ptr %190, align 4, !tbaa !9
  br label %1647

1647:                                             ; preds = %1654, %1646
  %1648 = load i32, ptr %190, align 4, !tbaa !9
  %1649 = icmp slt i32 %1648, 1
  br i1 %1649, label %1650, label %1657

1650:                                             ; preds = %1647
  %1651 = load i32, ptr %190, align 4, !tbaa !9
  %1652 = sext i32 %1651 to i64
  %1653 = getelementptr inbounds [1 x i16], ptr %184, i64 0, i64 %1652
  store i16 -11839, ptr %1653, align 2, !tbaa !24
  br label %1654

1654:                                             ; preds = %1650
  %1655 = load i32, ptr %190, align 4, !tbaa !9
  %1656 = add nsw i32 %1655, 1
  store i32 %1656, ptr %190, align 4, !tbaa !9
  br label %1647, !llvm.loop !194

1657:                                             ; preds = %1647
  %1658 = getelementptr inbounds [6 x [9 x i8]], ptr %151, i64 0, i64 5
  %1659 = getelementptr inbounds [9 x i8], ptr %1658, i64 0, i64 0
  %1660 = load i8, ptr %1659, align 1, !tbaa !16
  %1661 = add i8 %1660, -1
  store i8 %1661, ptr %1659, align 1, !tbaa !16
  %1662 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %1663 = load i8, ptr %1662, align 1, !tbaa !16
  %1664 = call signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext -5, i8 noundef signext %1663)
  %1665 = sext i8 %1664 to i64
  %1666 = load volatile i16, ptr getelementptr inbounds nuw (i8, ptr @g_369, i64 6), align 2, !tbaa !24
  %1667 = load i64, ptr %9, align 8, !tbaa !17
  %1668 = icmp ult i64 %1665, %1667
  %1669 = zext i1 %1668 to i32
  %1670 = load ptr, ptr @g_122, align 8, !tbaa !48
  %1671 = load i32, ptr %1670, align 4, !tbaa !9
  %1672 = xor i32 %1671, %1669
  store i32 %1672, ptr %1670, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %190) #6
  call void @llvm.lifetime.end.p0(ptr %189) #6
  call void @llvm.lifetime.end.p0(ptr %188) #6
  call void @llvm.lifetime.end.p0(ptr %187) #6
  call void @llvm.lifetime.end.p0(ptr %186) #6
  call void @llvm.lifetime.end.p0(ptr %185) #6
  call void @llvm.lifetime.end.p0(ptr %184) #6
  br label %1765

1673:                                             ; preds = %1638
  call void @llvm.lifetime.start.p0(ptr %191) #6
  %1674 = getelementptr inbounds [6 x [9 x i8]], ptr %151, i64 0, i64 2
  %1675 = getelementptr inbounds [9 x i8], ptr %1674, i64 0, i64 1
  store ptr %1675, ptr %191, align 8, !tbaa !14
  %1676 = getelementptr inbounds ptr, ptr %191, i64 1
  %1677 = getelementptr inbounds [6 x [9 x i8]], ptr %151, i64 0, i64 2
  %1678 = getelementptr inbounds [9 x i8], ptr %1677, i64 0, i64 1
  store ptr %1678, ptr %1676, align 8, !tbaa !14
  %1679 = getelementptr inbounds ptr, ptr %191, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_1459, i64 1), ptr %1679, align 8, !tbaa !14
  %1680 = getelementptr inbounds ptr, ptr %191, i64 3
  %1681 = getelementptr inbounds [6 x [9 x i8]], ptr %151, i64 0, i64 2
  %1682 = getelementptr inbounds [9 x i8], ptr %1681, i64 0, i64 1
  store ptr %1682, ptr %1680, align 8, !tbaa !14
  %1683 = getelementptr inbounds ptr, ptr %191, i64 4
  %1684 = getelementptr inbounds [6 x [9 x i8]], ptr %151, i64 0, i64 2
  %1685 = getelementptr inbounds [9 x i8], ptr %1684, i64 0, i64 1
  store ptr %1685, ptr %1683, align 8, !tbaa !14
  %1686 = getelementptr inbounds ptr, ptr %191, i64 5
  store ptr getelementptr inbounds nuw (i8, ptr @g_1459, i64 1), ptr %1686, align 8, !tbaa !14
  %1687 = getelementptr inbounds ptr, ptr %191, i64 6
  %1688 = getelementptr inbounds [6 x [9 x i8]], ptr %151, i64 0, i64 2
  %1689 = getelementptr inbounds [9 x i8], ptr %1688, i64 0, i64 1
  store ptr %1689, ptr %1687, align 8, !tbaa !14
  %1690 = getelementptr inbounds ptr, ptr %191, i64 7
  %1691 = getelementptr inbounds [6 x [9 x i8]], ptr %151, i64 0, i64 2
  %1692 = getelementptr inbounds [9 x i8], ptr %1691, i64 0, i64 1
  store ptr %1692, ptr %1690, align 8, !tbaa !14
  %1693 = getelementptr inbounds ptr, ptr %191, i64 8
  store ptr getelementptr inbounds nuw (i8, ptr @g_1459, i64 1), ptr %1693, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %192) #6
  store i32 -602856472, ptr %192, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %193) #6
  %1694 = load i8, ptr %7, align 4, !tbaa !16
  store i64 0, ptr @g_618, align 8, !tbaa !17
  %1695 = load ptr, ptr %57, align 8, !tbaa !48
  %1696 = load i32, ptr %1695, align 4, !tbaa !9
  %1697 = load i32, ptr %10, align 4, !tbaa !9
  %1698 = sext i32 %1697 to i64
  %1699 = icmp eq i64 0, %1698
  %1700 = zext i1 %1699 to i32
  %1701 = trunc i32 %1700 to i8
  %1702 = load ptr, ptr %53, align 8, !tbaa !48
  %1703 = load i32, ptr %1702, align 4, !tbaa !9
  %1704 = trunc i32 %1703 to i8
  %1705 = call zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext %1701, i8 noundef zeroext %1704)
  %1706 = zext i8 %1705 to i32
  %1707 = load i64, ptr %8, align 8, !tbaa !17
  %1708 = trunc i64 %1707 to i32
  %1709 = call i32 @safe_mod_func_uint32_t_u_u(i32 noundef %1706, i32 noundef %1708)
  %1710 = zext i32 %1709 to i64
  %1711 = load i64, ptr %9, align 8, !tbaa !17
  %1712 = and i64 %1710, %1711
  %1713 = trunc i64 %1712 to i16
  %1714 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %1715 = load ptr, ptr %1714, align 8, !tbaa !56
  %1716 = load i16, ptr %1715, align 2, !tbaa !24
  %1717 = call zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %1713, i16 noundef zeroext %1716)
  %1718 = zext i16 %1717 to i64
  %1719 = icmp sgt i64 %1718, 1
  br i1 %1719, label %1724, label %1720

1720:                                             ; preds = %1673
  %1721 = load ptr, ptr %14, align 8, !tbaa !48
  %1722 = load i32, ptr %1721, align 4, !tbaa !9
  %1723 = icmp ne i32 %1722, 0
  br label %1724

1724:                                             ; preds = %1720, %1673
  %1725 = phi i1 [ true, %1673 ], [ %1723, %1720 ]
  %1726 = zext i1 %1725 to i32
  %1727 = sext i32 %1726 to i64
  %1728 = load volatile ptr, ptr @g_1221, align 8, !tbaa !52
  %1729 = load i64, ptr %1728, align 8, !tbaa !17
  %1730 = and i64 %1727, %1729
  %1731 = trunc i64 %1730 to i32
  %1732 = call i32 @func_33(i32 noundef %1731)
  %1733 = getelementptr inbounds nuw %union.U0, ptr %194, i32 0, i32 0
  store i32 %1732, ptr %1733, align 4
  %1734 = load ptr, ptr %55, align 8, !tbaa !48
  store i32 -810291831, ptr %1734, align 4, !tbaa !9
  store i32 67, ptr %192, align 4, !tbaa !9
  %1735 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %1736 = load ptr, ptr %1735, align 8, !tbaa !64
  %1737 = load ptr, ptr %19, align 8, !tbaa !68
  store ptr %1736, ptr %1737, align 8, !tbaa !64
  %1738 = load ptr, ptr %152, align 8, !tbaa !64
  %1739 = icmp eq ptr %1736, %1738
  %1740 = zext i1 %1739 to i32
  %1741 = load volatile ptr, ptr @g_971, align 8, !tbaa !48
  %1742 = load i32, ptr %1741, align 4, !tbaa !9
  %1743 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %1740, i32 noundef %1742)
  %1744 = load i8, ptr %7, align 4, !tbaa !16
  %1745 = sext i8 %1744 to i32
  %1746 = call i32 @func_33(i32 noundef %1745)
  %1747 = getelementptr inbounds nuw %union.U0, ptr %195, i32 0, i32 0
  store i32 %1746, ptr %1747, align 4
  %1748 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext 67, i8 noundef zeroext -10)
  %1749 = zext i8 %1748 to i16
  %1750 = load i32, ptr %11, align 4, !tbaa !9
  %1751 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %1749, i32 noundef %1750)
  %1752 = trunc i16 %1751 to i8
  %1753 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext -5, i8 noundef signext %1752)
  %1754 = sext i8 %1753 to i32
  %1755 = load volatile ptr, ptr @g_1723, align 8, !tbaa !48
  store i32 %1754, ptr %1755, align 4, !tbaa !9
  %1756 = load volatile ptr, ptr @g_1195, align 8, !tbaa !58
  %1757 = load ptr, ptr %1756, align 8, !tbaa !48
  %1758 = load i32, ptr %1757, align 4, !tbaa !9
  %1759 = icmp ne i32 %1758, 0
  br i1 %1759, label %1760, label %1761

1760:                                             ; preds = %1724
  store i32 13, ptr %104, align 4
  br label %1762

1761:                                             ; preds = %1724
  store i32 0, ptr %104, align 4
  br label %1762

1762:                                             ; preds = %1761, %1760
  call void @llvm.lifetime.end.p0(ptr %193) #6
  call void @llvm.lifetime.end.p0(ptr %192) #6
  call void @llvm.lifetime.end.p0(ptr %191) #6
  %1763 = load i32, ptr %104, align 4
  switch i32 %1763, label %1766 [
    i32 0, label %1764
  ]

1764:                                             ; preds = %1762
  br label %1765

1765:                                             ; preds = %1764, %1657
  store i32 0, ptr %104, align 4
  br label %1766

1766:                                             ; preds = %1765, %1762, %1486
  call void @llvm.lifetime.end.p0(ptr %177) #6
  call void @llvm.lifetime.end.p0(ptr %176) #6
  call void @llvm.lifetime.end.p0(ptr %175) #6
  call void @llvm.lifetime.end.p0(ptr %174) #6
  call void @llvm.lifetime.end.p0(ptr %173) #6
  call void @llvm.lifetime.end.p0(ptr %172) #6
  call void @llvm.lifetime.end.p0(ptr %171) #6
  call void @llvm.lifetime.end.p0(ptr %170) #6
  call void @llvm.lifetime.end.p0(ptr %169) #6
  call void @llvm.lifetime.end.p0(ptr %168) #6
  call void @llvm.lifetime.end.p0(ptr %167) #6
  call void @llvm.lifetime.end.p0(ptr %166) #6
  call void @llvm.lifetime.end.p0(ptr %165) #6
  call void @llvm.lifetime.end.p0(ptr %164) #6
  call void @llvm.lifetime.end.p0(ptr %163) #6
  call void @llvm.lifetime.end.p0(ptr %162) #6
  call void @llvm.lifetime.end.p0(ptr %161) #6
  call void @llvm.lifetime.end.p0(ptr %160) #6
  call void @llvm.lifetime.end.p0(ptr %159) #6
  call void @llvm.lifetime.end.p0(ptr %158) #6
  %1767 = load i32, ptr %104, align 4
  switch i32 %1767, label %1814 [
    i32 0, label %1768
  ]

1768:                                             ; preds = %1766
  br label %1769

1769:                                             ; preds = %1768, %1442
  %1770 = load ptr, ptr %92, align 8, !tbaa !52
  %1771 = icmp eq ptr getelementptr inbounds nuw (i8, ptr @g_106, i64 8), %1770
  br i1 %1771, label %1772, label %1784

1772:                                             ; preds = %1769
  %1773 = load ptr, ptr %47, align 8, !tbaa !48
  %1774 = load i32, ptr %1773, align 4, !tbaa !9
  %1775 = icmp ne i32 %1774, 0
  br i1 %1775, label %1779, label %1776

1776:                                             ; preds = %1772
  %1777 = load i64, ptr %9, align 8, !tbaa !17
  %1778 = icmp ne i64 %1777, 0
  br label %1779

1779:                                             ; preds = %1776, %1772
  %1780 = phi i1 [ true, %1772 ], [ %1778, %1776 ]
  %1781 = zext i1 %1780 to i32
  %1782 = trunc i32 %1781 to i16
  %1783 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %1782, i32 noundef 9)
  br label %1784

1784:                                             ; preds = %1779, %1769
  %1785 = phi i1 [ false, %1769 ], [ true, %1779 ]
  %1786 = zext i1 %1785 to i32
  %1787 = load i16, ptr %24, align 2, !tbaa !24
  %1788 = zext i16 %1787 to i32
  %1789 = icmp sge i32 %1786, %1788
  br i1 %1789, label %1790, label %1808

1790:                                             ; preds = %1784
  call void @llvm.lifetime.start.p0(ptr %196) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %196, ptr align 16 @__const.func_22.l_1728, i64 980, i1 false)
  call void @llvm.lifetime.start.p0(ptr %197) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %197, ptr align 16 @__const.func_22.l_1729, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %198) #6
  call void @llvm.lifetime.start.p0(ptr %199) #6
  call void @llvm.lifetime.start.p0(ptr %200) #6
  %1791 = getelementptr inbounds [10 x [8 x i8]], ptr %67, i64 0, i64 0
  %1792 = getelementptr inbounds [8 x i8], ptr %1791, i64 0, i64 1
  %1793 = load i8, ptr %1792, align 1, !tbaa !16
  %1794 = add i8 %1793, 1
  store i8 %1794, ptr %1792, align 1, !tbaa !16
  store i32 5, ptr %7, align 4, !tbaa !16
  br label %1795

1795:                                             ; preds = %1801, %1790
  %1796 = load i32, ptr %7, align 4, !tbaa !16
  %1797 = icmp sge i32 %1796, 0
  br i1 %1797, label %1798, label %1804

1798:                                             ; preds = %1795
  %1799 = load i8, ptr @g_1733, align 1, !tbaa !16
  %1800 = zext i8 %1799 to i32
  store i32 %1800, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %1805

1801:                                             ; No predecessors!
  %1802 = load i32, ptr %7, align 4, !tbaa !16
  %1803 = sub nsw i32 %1802, 1
  store i32 %1803, ptr %7, align 4, !tbaa !16
  br label %1795, !llvm.loop !195

1804:                                             ; preds = %1795
  store i32 0, ptr %104, align 4
  br label %1805

1805:                                             ; preds = %1804, %1798
  call void @llvm.lifetime.end.p0(ptr %200) #6
  call void @llvm.lifetime.end.p0(ptr %199) #6
  call void @llvm.lifetime.end.p0(ptr %198) #6
  call void @llvm.lifetime.end.p0(ptr %197) #6
  call void @llvm.lifetime.end.p0(ptr %196) #6
  %1806 = load i32, ptr %104, align 4
  switch i32 %1806, label %1814 [
    i32 0, label %1807
  ]

1807:                                             ; preds = %1805
  br label %1811

1808:                                             ; preds = %1784
  call void @llvm.lifetime.start.p0(ptr %201) #6
  store i32 -2, ptr %201, align 4, !tbaa !9
  %1809 = load i32, ptr %201, align 4, !tbaa !9
  %1810 = add i32 %1809, 1
  store i32 %1810, ptr %201, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %201) #6
  br label %1811

1811:                                             ; preds = %1808, %1807
  %1812 = load volatile ptr, ptr @g_971, align 8, !tbaa !48
  %1813 = load i32, ptr %1812, align 4, !tbaa !9
  store i32 %1813, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %1814

1814:                                             ; preds = %1811, %1805, %1766
  call void @llvm.lifetime.end.p0(ptr %154) #6
  call void @llvm.lifetime.end.p0(ptr %153) #6
  call void @llvm.lifetime.end.p0(ptr %152) #6
  call void @llvm.lifetime.end.p0(ptr %151) #6
  call void @llvm.lifetime.end.p0(ptr %150) #6
  call void @llvm.lifetime.end.p0(ptr %149) #6
  call void @llvm.lifetime.end.p0(ptr %148) #6
  call void @llvm.lifetime.end.p0(ptr %147) #6
  br label %1821

1815:                                             ; preds = %1376
  %1816 = load i64, ptr %8, align 8, !tbaa !17
  %1817 = icmp ne i64 %1816, 0
  br i1 %1817, label %1818, label %1819

1818:                                             ; preds = %1815
  store i32 11, ptr %104, align 4
  br label %1821

1819:                                             ; preds = %1815
  br label %1820

1820:                                             ; preds = %1819
  store i32 0, ptr %104, align 4
  br label %1821

1821:                                             ; preds = %1820, %1818, %1814, %1356, %922
  call void @llvm.lifetime.end.p0(ptr %95) #6
  call void @llvm.lifetime.end.p0(ptr %94) #6
  call void @llvm.lifetime.end.p0(ptr %93) #6
  call void @llvm.lifetime.end.p0(ptr %92) #6
  call void @llvm.lifetime.end.p0(ptr %91) #6
  call void @llvm.lifetime.end.p0(ptr %90) #6
  call void @llvm.lifetime.end.p0(ptr %89) #6
  call void @llvm.lifetime.end.p0(ptr %88) #6
  call void @llvm.lifetime.end.p0(ptr %87) #6
  call void @llvm.lifetime.end.p0(ptr %86) #6
  call void @llvm.lifetime.end.p0(ptr %85) #6
  call void @llvm.lifetime.end.p0(ptr %84) #6
  call void @llvm.lifetime.end.p0(ptr %83) #6
  call void @llvm.lifetime.end.p0(ptr %82) #6
  call void @llvm.lifetime.end.p0(ptr %81) #6
  call void @llvm.lifetime.end.p0(ptr %80) #6
  call void @llvm.lifetime.end.p0(ptr %79) #6
  call void @llvm.lifetime.end.p0(ptr %78) #6
  call void @llvm.lifetime.end.p0(ptr %77) #6
  call void @llvm.lifetime.end.p0(ptr %76) #6
  call void @llvm.lifetime.end.p0(ptr %75) #6
  %1822 = load i32, ptr %104, align 4
  switch i32 %1822, label %1825 [
    i32 0, label %1823
  ]

1823:                                             ; preds = %1821
  br label %1824

1824:                                             ; preds = %1823, %692
  store i32 0, ptr %104, align 4
  br label %1825

1825:                                             ; preds = %1824, %1821
  call void @llvm.lifetime.end.p0(ptr %69) #6
  call void @llvm.lifetime.end.p0(ptr %68) #6
  call void @llvm.lifetime.end.p0(ptr %67) #6
  call void @llvm.lifetime.end.p0(ptr %66) #6
  call void @llvm.lifetime.end.p0(ptr %65) #6
  call void @llvm.lifetime.end.p0(ptr %64) #6
  call void @llvm.lifetime.end.p0(ptr %63) #6
  call void @llvm.lifetime.end.p0(ptr %62) #6
  call void @llvm.lifetime.end.p0(ptr %61) #6
  call void @llvm.lifetime.end.p0(ptr %60) #6
  call void @llvm.lifetime.end.p0(ptr %59) #6
  call void @llvm.lifetime.end.p0(ptr %58) #6
  call void @llvm.lifetime.end.p0(ptr %57) #6
  call void @llvm.lifetime.end.p0(ptr %56) #6
  call void @llvm.lifetime.end.p0(ptr %55) #6
  call void @llvm.lifetime.end.p0(ptr %54) #6
  call void @llvm.lifetime.end.p0(ptr %53) #6
  call void @llvm.lifetime.end.p0(ptr %52) #6
  call void @llvm.lifetime.end.p0(ptr %51) #6
  call void @llvm.lifetime.end.p0(ptr %50) #6
  call void @llvm.lifetime.end.p0(ptr %49) #6
  call void @llvm.lifetime.end.p0(ptr %48) #6
  call void @llvm.lifetime.end.p0(ptr %47) #6
  call void @llvm.lifetime.end.p0(ptr %46) #6
  call void @llvm.lifetime.end.p0(ptr %45) #6
  %1826 = load i32, ptr %104, align 4
  switch i32 %1826, label %3247 [
    i32 0, label %1827
    i32 13, label %1828
    i32 11, label %1831
  ]

1827:                                             ; preds = %1825
  br label %1828

1828:                                             ; preds = %1827, %1825
  %1829 = load i8, ptr @g_28, align 1, !tbaa !16
  %1830 = add i8 %1829, 1
  store i8 %1830, ptr @g_28, align 1, !tbaa !16
  br label %502, !llvm.loop !196

1831:                                             ; preds = %1825, %502
  %1832 = load i64, ptr %9, align 8, !tbaa !17
  %1833 = icmp ne i64 %1832, 0
  br i1 %1833, label %1834, label %1848

1834:                                             ; preds = %1831
  %1835 = load i16, ptr %25, align 2, !tbaa !24
  %1836 = zext i16 %1835 to i32
  %1837 = load ptr, ptr %14, align 8, !tbaa !48
  %1838 = load i32, ptr %1837, align 4, !tbaa !9
  %1839 = or i32 %1836, %1838
  %1840 = sext i32 %1839 to i64
  %1841 = icmp sge i64 %1840, 43427
  br i1 %1841, label %1842, label %1848

1842:                                             ; preds = %1834
  %1843 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %1844 = load ptr, ptr %1843, align 8, !tbaa !56
  %1845 = load i16, ptr %1844, align 2, !tbaa !24
  %1846 = zext i16 %1845 to i32
  %1847 = icmp ne i32 %1846, 0
  br label %1848

1848:                                             ; preds = %1842, %1834, %1831
  %1849 = phi i1 [ false, %1834 ], [ false, %1831 ], [ %1847, %1842 ]
  %1850 = zext i1 %1849 to i32
  %1851 = load volatile ptr, ptr @g_1381, align 8, !tbaa !48
  %1852 = load i32, ptr %1851, align 4, !tbaa !9
  %1853 = icmp eq i32 %1850, %1852
  %1854 = zext i1 %1853 to i32
  %1855 = call signext i8 @safe_rshift_func_int8_t_s_s(i8 noundef signext 121, i32 noundef %1854)
  %1856 = sext i8 %1855 to i16
  %1857 = load i64, ptr %8, align 8, !tbaa !17
  %1858 = trunc i64 %1857 to i32
  %1859 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %1856, i32 noundef %1858)
  %1860 = sext i16 %1859 to i32
  %1861 = getelementptr inbounds [6 x i32], ptr %26, i64 0, i64 0
  store i32 %1860, ptr %1861, align 16, !tbaa !9
  %1862 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_1459, i64 1), align 1, !tbaa !16
  %1863 = load i64, ptr %9, align 8, !tbaa !17
  %1864 = load i8, ptr @g_1733, align 1, !tbaa !16
  %1865 = zext i8 %1864 to i64
  %1866 = icmp ne i64 %1863, %1865
  %1867 = zext i1 %1866 to i32
  %1868 = load i32, ptr %10, align 4, !tbaa !9
  %1869 = call i32 @safe_div_func_int32_t_s_s(i32 noundef %1867, i32 noundef %1868)
  %1870 = sext i32 %1869 to i64
  %1871 = load i32, ptr %10, align 4, !tbaa !9
  %1872 = sext i32 %1871 to i64
  %1873 = call i64 @safe_add_func_uint64_t_u_u(i64 noundef %1870, i64 noundef %1872)
  %1874 = icmp ne i64 %1873, 0
  br i1 %1874, label %1875, label %1960

1875:                                             ; preds = %1848
  call void @llvm.lifetime.start.p0(ptr %202) #6
  store i32 0, ptr %202, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %203) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_129, i64 39), ptr %203, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %204) #6
  store ptr %203, ptr %204, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %205) #6
  store ptr %204, ptr %205, align 8, !tbaa !73
  %1876 = getelementptr inbounds ptr, ptr %205, i64 1
  store ptr %204, ptr %1876, align 8, !tbaa !73
  %1877 = getelementptr inbounds ptr, ptr %205, i64 2
  store ptr %204, ptr %1877, align 8, !tbaa !73
  %1878 = getelementptr inbounds ptr, ptr %205, i64 3
  store ptr %204, ptr %1878, align 8, !tbaa !73
  %1879 = getelementptr inbounds ptr, ptr %205, i64 4
  store ptr %204, ptr %1879, align 8, !tbaa !73
  %1880 = getelementptr inbounds ptr, ptr %205, i64 5
  store ptr %204, ptr %1880, align 8, !tbaa !73
  %1881 = getelementptr inbounds ptr, ptr %205, i64 6
  store ptr %204, ptr %1881, align 8, !tbaa !73
  %1882 = getelementptr inbounds ptr, ptr %205, i64 7
  store ptr %204, ptr %1882, align 8, !tbaa !73
  %1883 = getelementptr inbounds ptr, ptr %205, i64 8
  store ptr %204, ptr %1883, align 8, !tbaa !73
  %1884 = getelementptr inbounds ptr, ptr %205, i64 9
  store ptr %204, ptr %1884, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %206) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_206, i64 24), ptr %206, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %207) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_206, i64 24), ptr %207, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %208) #6
  store i8 27, ptr %208, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %209) #6
  store i32 -1905965465, ptr %209, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %210) #6
  %1885 = load i32, ptr %202, align 4, !tbaa !9
  %1886 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_1459, i64 1), align 1, !tbaa !16
  %1887 = load i64, ptr %9, align 8, !tbaa !17
  %1888 = trunc i64 %1887 to i8
  %1889 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_107, i64 4), align 4, !tbaa !9
  %1890 = trunc i32 %1889 to i8
  %1891 = call signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext %1888, i8 noundef signext %1890)
  %1892 = sext i8 %1891 to i32
  %1893 = icmp ne i32 %1892, 0
  br i1 %1893, label %1894, label %1897

1894:                                             ; preds = %1875
  %1895 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_997, i64 52), align 4, !tbaa !9
  %1896 = icmp ne i32 %1895, 0
  br label %1897

1897:                                             ; preds = %1894, %1875
  %1898 = phi i1 [ false, %1875 ], [ %1896, %1894 ]
  %1899 = zext i1 %1898 to i32
  %1900 = sext i32 %1899 to i64
  %1901 = icmp ule i64 %1900, 254
  %1902 = zext i1 %1901 to i32
  %1903 = call zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %1886, i32 noundef %1902)
  %1904 = zext i8 %1903 to i64
  %1905 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %1906 = load i64, ptr %1905, align 8, !tbaa !17
  %1907 = call i64 @safe_mod_func_uint64_t_u_u(i64 noundef %1904, i64 noundef %1906)
  %1908 = icmp ne i64 %1907, 0
  br i1 %1908, label %1914, label %1909

1909:                                             ; preds = %1897
  %1910 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %1911 = load i8, ptr %1910, align 1, !tbaa !16
  %1912 = sext i8 %1911 to i32
  %1913 = icmp ne i32 %1912, 0
  br label %1914

1914:                                             ; preds = %1909, %1897
  %1915 = phi i1 [ true, %1897 ], [ %1913, %1909 ]
  %1916 = zext i1 %1915 to i32
  %1917 = call i32 @safe_unary_minus_func_uint32_t_u(i32 noundef %1916)
  %1918 = load ptr, ptr @g_339, align 8, !tbaa !64
  %1919 = load ptr, ptr %1918, align 8, !tbaa !56
  %1920 = load i16, ptr %1919, align 2, !tbaa !24
  %1921 = sext i16 %1920 to i32
  %1922 = icmp uge i32 %1917, %1921
  %1923 = zext i1 %1922 to i32
  %1924 = load i32, ptr %11, align 4, !tbaa !9
  %1925 = and i32 %1923, %1924
  %1926 = or i32 %1885, %1925
  %1927 = icmp ne i32 %1926, 0
  br i1 %1927, label %1928, label %1955

1928:                                             ; preds = %1914
  call void @llvm.lifetime.start.p0(ptr %211) #6
  call void @llvm.lifetime.start.p0(ptr %212) #6
  store i32 8, ptr %212, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %213) #6
  store i32 0, ptr %213, align 4, !tbaa !9
  br label %1929

1929:                                             ; preds = %1936, %1928
  %1930 = load i32, ptr %213, align 4, !tbaa !9
  %1931 = icmp slt i32 %1930, 4
  br i1 %1931, label %1932, label %1939

1932:                                             ; preds = %1929
  %1933 = load i32, ptr %213, align 4, !tbaa !9
  %1934 = sext i32 %1933 to i64
  %1935 = getelementptr inbounds [4 x ptr], ptr %211, i64 0, i64 %1934
  store ptr @g_1755, ptr %1935, align 8, !tbaa !138
  br label %1936

1936:                                             ; preds = %1932
  %1937 = load i32, ptr %213, align 4, !tbaa !9
  %1938 = add nsw i32 %1937, 1
  store i32 %1938, ptr %213, align 4, !tbaa !9
  br label %1929, !llvm.loop !197

1939:                                             ; preds = %1929
  %1940 = load i64, ptr %8, align 8, !tbaa !17
  %1941 = load ptr, ptr @g_1551, align 8, !tbaa !52
  %1942 = load volatile i64, ptr %1941, align 8, !tbaa !17
  %1943 = or i64 %1942, %1940
  store volatile i64 %1943, ptr %1941, align 8, !tbaa !17
  %1944 = load ptr, ptr @g_1755, align 8, !tbaa !73
  %1945 = getelementptr inbounds [10 x ptr], ptr %205, i64 0, i64 6
  store ptr %1944, ptr %1945, align 16, !tbaa !73
  store ptr %1944, ptr @g_1755, align 8, !tbaa !73
  %1946 = load i64, ptr %9, align 8, !tbaa !17
  %1947 = icmp ne ptr %1944, null
  %1948 = zext i1 %1947 to i32
  %1949 = load i64, ptr %8, align 8, !tbaa !17
  %1950 = load i32, ptr %212, align 4, !tbaa !9
  %1951 = sext i32 %1950 to i64
  %1952 = icmp ule i64 %1949, %1951
  %1953 = zext i1 %1952 to i32
  %1954 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %1953, ptr %1954, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %213) #6
  call void @llvm.lifetime.end.p0(ptr %212) #6
  call void @llvm.lifetime.end.p0(ptr %211) #6
  br label %1959

1955:                                             ; preds = %1914
  store i32 8, ptr %202, align 4, !tbaa !9
  %1956 = load ptr, ptr @g_715, align 8, !tbaa !48
  %1957 = load volatile i32, ptr %1956, align 4, !tbaa !9
  %1958 = xor i32 %1957, 8
  store volatile i32 %1958, ptr %1956, align 4, !tbaa !9
  br label %1959

1959:                                             ; preds = %1955, %1939
  call void @llvm.lifetime.end.p0(ptr %210) #6
  call void @llvm.lifetime.end.p0(ptr %209) #6
  call void @llvm.lifetime.end.p0(ptr %208) #6
  call void @llvm.lifetime.end.p0(ptr %207) #6
  call void @llvm.lifetime.end.p0(ptr %206) #6
  call void @llvm.lifetime.end.p0(ptr %205) #6
  call void @llvm.lifetime.end.p0(ptr %204) #6
  call void @llvm.lifetime.end.p0(ptr %203) #6
  call void @llvm.lifetime.end.p0(ptr %202) #6
  br label %1967

1960:                                             ; preds = %1848
  br label %1961

1961:                                             ; preds = %3238, %1960
  %1962 = load ptr, ptr @g_715, align 8, !tbaa !48
  %1963 = load volatile i32, ptr %1962, align 4, !tbaa !9
  %1964 = sext i32 %1963 to i64
  %1965 = xor i64 %1964, 3
  %1966 = trunc i64 %1965 to i32
  store volatile i32 %1966, ptr %1962, align 4, !tbaa !9
  br label %1967

1967:                                             ; preds = %1961, %1959
  %1968 = load volatile ptr, ptr @g_976, align 8, !tbaa !58
  %1969 = load ptr, ptr %1968, align 8, !tbaa !48
  %1970 = icmp eq ptr null, %1969
  %1971 = xor i1 %1970, true
  %1972 = zext i1 %1971 to i32
  %1973 = trunc i32 %1972 to i16
  %1974 = load ptr, ptr @g_1146, align 8, !tbaa !56
  %1975 = load i16, ptr %1974, align 2, !tbaa !24
  %1976 = call zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext %1973, i16 noundef zeroext %1975)
  %1977 = icmp ne i16 %1976, 0
  br i1 %1977, label %1978, label %3241

1978:                                             ; preds = %1967
  call void @llvm.lifetime.start.p0(ptr %214) #6
  store i64 3334004181397778229, ptr %214, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %215) #6
  store ptr %33, ptr %215, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %216) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %216, ptr align 16 @__const.func_22.l_1853, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %217) #6
  call void @llvm.lifetime.start.p0(ptr %218) #6
  br label %1979

1979:                                             ; preds = %3231, %1978
  store i32 4, ptr %13, align 4, !tbaa !9
  br label %1980

1980:                                             ; preds = %3075, %1979
  %1981 = load i32, ptr %13, align 4, !tbaa !9
  %1982 = icmp sge i32 %1981, 0
  br i1 %1982, label %1983, label %3078

1983:                                             ; preds = %1980
  call void @llvm.lifetime.start.p0(ptr %219) #6
  store i32 -312428528, ptr %219, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %220) #6
  store i32 -1560858107, ptr %220, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %221) #6
  store i32 -3, ptr %221, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %222) #6
  store i32 0, ptr %222, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %223) #6
  store i32 -3, ptr %223, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %224) #6
  store i32 -827478469, ptr %224, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %225) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %225, ptr align 16 @__const.func_22.l_1882, i64 112, i1 false)
  call void @llvm.lifetime.start.p0(ptr %226) #6
  store ptr @g_1622, ptr %226, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %227) #6
  store ptr %226, ptr %227, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %228) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_925, i64 16), ptr %228, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %229) #6
  store ptr %228, ptr %229, align 8, !tbaa !75
  call void @llvm.lifetime.start.p0(ptr %230) #6
  store ptr %229, ptr %230, align 8, !tbaa !93
  call void @llvm.lifetime.start.p0(ptr %231) #6
  call void @llvm.lifetime.start.p0(ptr %232) #6
  %1984 = getelementptr inbounds [5 x ptr], ptr %231, i64 0, i64 2
  store ptr %1984, ptr %232, align 8, !tbaa !95
  call void @llvm.lifetime.start.p0(ptr %233) #6
  store i16 9, ptr %233, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %234) #6
  store i32 1, ptr %234, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %235) #6
  call void @llvm.lifetime.start.p0(ptr %236) #6
  store i32 0, ptr %235, align 4, !tbaa !9
  br label %1985

1985:                                             ; preds = %1992, %1983
  %1986 = load i32, ptr %235, align 4, !tbaa !9
  %1987 = icmp slt i32 %1986, 5
  br i1 %1987, label %1988, label %1995

1988:                                             ; preds = %1985
  %1989 = load i32, ptr %235, align 4, !tbaa !9
  %1990 = sext i32 %1989 to i64
  %1991 = getelementptr inbounds [5 x ptr], ptr %231, i64 0, i64 %1990
  store ptr getelementptr inbounds nuw (i8, ptr @g_206, i64 16), ptr %1991, align 8, !tbaa !58
  br label %1992

1992:                                             ; preds = %1988
  %1993 = load i32, ptr %235, align 4, !tbaa !9
  %1994 = add nsw i32 %1993, 1
  store i32 %1994, ptr %235, align 4, !tbaa !9
  br label %1985, !llvm.loop !198

1995:                                             ; preds = %1985
  store i32 0, ptr @g_992, align 4, !tbaa !9
  br label %1996

1996:                                             ; preds = %2055, %1995
  %1997 = load i32, ptr @g_992, align 4, !tbaa !9
  %1998 = icmp ule i32 %1997, 0
  br i1 %1998, label %1999, label %2058

1999:                                             ; preds = %1996
  call void @llvm.lifetime.start.p0(ptr %237) #6
  %2000 = getelementptr inbounds [5 x ptr], ptr %18, i64 0, i64 1
  store ptr %2000, ptr %237, align 8, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %238) #6
  store ptr %237, ptr %238, align 8, !tbaa !105
  call void @llvm.lifetime.start.p0(ptr %239) #6
  store i32 520200238, ptr %239, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %240) #6
  call void @llvm.memset.p0.i64(ptr align 16 %240, i8 0, i64 48, i1 false)
  %2001 = getelementptr inbounds [6 x ptr], ptr %240, i32 0, i32 0
  store ptr getelementptr (i8, ptr @g_107, i64 4), ptr %2001, align 16
  %2002 = getelementptr inbounds [6 x ptr], ptr %240, i32 0, i32 1
  store ptr getelementptr (i8, ptr @g_107, i64 4), ptr %2002, align 8
  %2003 = getelementptr inbounds [6 x ptr], ptr %240, i32 0, i32 2
  store ptr getelementptr (i8, ptr @g_997, i64 312), ptr %2003, align 16
  %2004 = getelementptr inbounds [6 x ptr], ptr %240, i32 0, i32 3
  store ptr getelementptr (i8, ptr @g_107, i64 4), ptr %2004, align 8
  %2005 = getelementptr inbounds [6 x ptr], ptr %240, i32 0, i32 4
  store ptr getelementptr (i8, ptr @g_107, i64 4), ptr %2005, align 16
  %2006 = getelementptr inbounds [6 x ptr], ptr %240, i32 0, i32 5
  store ptr getelementptr (i8, ptr @g_997, i64 312), ptr %2006, align 8
  call void @llvm.lifetime.start.p0(ptr %241) #6
  %2007 = load ptr, ptr %238, align 8, !tbaa !105
  %2008 = load ptr, ptr %14, align 8, !tbaa !48
  %2009 = load i32, ptr %2008, align 4, !tbaa !9
  %2010 = load i32, ptr %11, align 4, !tbaa !9
  %2011 = zext i32 %2010 to i64
  %2012 = icmp sge i64 %2011, 38440
  %2013 = zext i1 %2012 to i32
  %2014 = trunc i32 %2013 to i16
  %2015 = load ptr, ptr @g_1145, align 8, !tbaa !64
  %2016 = load ptr, ptr %2015, align 8, !tbaa !56
  %2017 = load i16, ptr %2016, align 2, !tbaa !24
  %2018 = zext i16 %2017 to i32
  %2019 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %2014, i32 noundef %2018)
  %2020 = trunc i16 %2019 to i8
  %2021 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_1459, i64 1), align 1, !tbaa !16
  %2022 = call zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %2020, i8 noundef zeroext %2021)
  %2023 = zext i8 %2022 to i32
  %2024 = icmp sgt i32 %2009, %2023
  %2025 = zext i1 %2024 to i32
  %2026 = icmp eq ptr %2007, null
  %2027 = zext i1 %2026 to i32
  store i32 %2027, ptr %239, align 4, !tbaa !9
  %2028 = load i8, ptr %7, align 4, !tbaa !16
  %2029 = load ptr, ptr @g_1394, align 8, !tbaa !14
  store i8 %2028, ptr %2029, align 1, !tbaa !16
  %2030 = load i32, ptr %219, align 4, !tbaa !9
  %2031 = trunc i32 %2030 to i8
  %2032 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext %2028, i8 noundef zeroext %2031)
  %2033 = zext i8 %2032 to i32
  store i32 %2033, ptr %33, align 4, !tbaa !9
  store i16 0, ptr %25, align 2, !tbaa !24
  br label %2034

2034:                                             ; preds = %2049, %1999
  %2035 = load i16, ptr %25, align 2, !tbaa !24
  %2036 = zext i16 %2035 to i32
  %2037 = icmp sle i32 %2036, 4
  br i1 %2037, label %2038, label %2054

2038:                                             ; preds = %2034
  call void @llvm.lifetime.start.p0(ptr %242) #6
  call void @llvm.lifetime.start.p0(ptr %243) #6
  call void @llvm.lifetime.start.p0(ptr %244) #6
  %2039 = load i32, ptr @g_992, align 4, !tbaa !9
  %2040 = zext i32 %2039 to i64
  %2041 = getelementptr inbounds nuw [1 x [7 x [3 x ptr]]], ptr @g_867, i64 0, i64 %2040
  %2042 = load i16, ptr %25, align 2, !tbaa !24
  %2043 = zext i16 %2042 to i64
  %2044 = getelementptr inbounds nuw [7 x [3 x ptr]], ptr %2041, i64 0, i64 %2043
  %2045 = load i32, ptr @g_992, align 4, !tbaa !9
  %2046 = add i32 %2045, 1
  %2047 = zext i32 %2046 to i64
  %2048 = getelementptr inbounds nuw [3 x ptr], ptr %2044, i64 0, i64 %2047
  store ptr null, ptr %2048, align 8, !tbaa !48
  call void @llvm.lifetime.end.p0(ptr %244) #6
  call void @llvm.lifetime.end.p0(ptr %243) #6
  call void @llvm.lifetime.end.p0(ptr %242) #6
  br label %2049

2049:                                             ; preds = %2038
  %2050 = load i16, ptr %25, align 2, !tbaa !24
  %2051 = zext i16 %2050 to i32
  %2052 = add nsw i32 %2051, 1
  %2053 = trunc i32 %2052 to i16
  store i16 %2053, ptr %25, align 2, !tbaa !24
  br label %2034, !llvm.loop !199

2054:                                             ; preds = %2034
  call void @llvm.lifetime.end.p0(ptr %241) #6
  call void @llvm.lifetime.end.p0(ptr %240) #6
  call void @llvm.lifetime.end.p0(ptr %239) #6
  call void @llvm.lifetime.end.p0(ptr %238) #6
  call void @llvm.lifetime.end.p0(ptr %237) #6
  br label %2055

2055:                                             ; preds = %2054
  %2056 = load i32, ptr @g_992, align 4, !tbaa !9
  %2057 = add i32 %2056, 1
  store i32 %2057, ptr @g_992, align 4, !tbaa !9
  br label %1996, !llvm.loop !200

2058:                                             ; preds = %1996
  store i8 0, ptr @g_51, align 4, !tbaa !16
  br label %2059

2059:                                             ; preds = %2727, %2058
  %2060 = load i8, ptr @g_51, align 4, !tbaa !16
  %2061 = sext i8 %2060 to i32
  %2062 = icmp sle i32 %2061, 4
  br i1 %2062, label %2063, label %2732

2063:                                             ; preds = %2059
  call void @llvm.lifetime.start.p0(ptr %245) #6
  store i8 -92, ptr %245, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %246) #6
  store ptr %219, ptr %246, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %247) #6
  store i32 1, ptr %247, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %248) #6
  store i32 -926816529, ptr %248, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %249) #6
  store i8 0, ptr %249, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %250) #6
  store i32 -1117102878, ptr %250, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %251) #6
  store i32 -2, ptr %251, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %252) #6
  store i32 -4, ptr %252, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %253) #6
  store i32 0, ptr %253, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %254) #6
  call void @llvm.lifetime.start.p0(ptr %255) #6
  store ptr null, ptr %255, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %256) #6
  store ptr %255, ptr %256, align 8, !tbaa !75
  call void @llvm.lifetime.start.p0(ptr %257) #6
  store i32 0, ptr %257, align 4, !tbaa !9
  br label %2064

2064:                                             ; preds = %2071, %2063
  %2065 = load i32, ptr %257, align 4, !tbaa !9
  %2066 = icmp slt i32 %2065, 9
  br i1 %2066, label %2067, label %2074

2067:                                             ; preds = %2064
  %2068 = load i32, ptr %257, align 4, !tbaa !9
  %2069 = sext i32 %2068 to i64
  %2070 = getelementptr inbounds [9 x i32], ptr %254, i64 0, i64 %2069
  store i32 -1, ptr %2070, align 4, !tbaa !9
  br label %2071

2071:                                             ; preds = %2067
  %2072 = load i32, ptr %257, align 4, !tbaa !9
  %2073 = add nsw i32 %2072, 1
  store i32 %2073, ptr %257, align 4, !tbaa !9
  br label %2064, !llvm.loop !201

2074:                                             ; preds = %2064
  store i64 0, ptr @g_46, align 8, !tbaa !17
  br label %2075

2075:                                             ; preds = %2086, %2074
  %2076 = load i64, ptr @g_46, align 8, !tbaa !17
  %2077 = icmp sle i64 %2076, 4
  br i1 %2077, label %2078, label %2089

2078:                                             ; preds = %2075
  call void @llvm.lifetime.start.p0(ptr %258) #6
  call void @llvm.lifetime.start.p0(ptr %259) #6
  %2079 = load i64, ptr @g_46, align 8, !tbaa !17
  %2080 = add nsw i64 %2079, 2
  %2081 = getelementptr inbounds [9 x [5 x i64]], ptr @g_79, i64 0, i64 %2080
  %2082 = load i64, ptr @g_46, align 8, !tbaa !17
  %2083 = getelementptr inbounds [5 x i64], ptr %2081, i64 0, i64 %2082
  %2084 = load i64, ptr %2083, align 8, !tbaa !17
  %2085 = trunc i64 %2084 to i32
  store i32 %2085, ptr %6, align 4
  store i32 1, ptr %104, align 4
  call void @llvm.lifetime.end.p0(ptr %259) #6
  call void @llvm.lifetime.end.p0(ptr %258) #6
  br label %2724

2086:                                             ; No predecessors!
  %2087 = load i64, ptr @g_46, align 8, !tbaa !17
  %2088 = add nsw i64 %2087, 1
  store i64 %2088, ptr @g_46, align 8, !tbaa !17
  br label %2075, !llvm.loop !202

2089:                                             ; preds = %2075
  store i8 0, ptr @g_1733, align 1, !tbaa !16
  br label %2090

2090:                                             ; preds = %2157, %2089
  %2091 = load i8, ptr @g_1733, align 1, !tbaa !16
  %2092 = zext i8 %2091 to i32
  %2093 = icmp sle i32 %2092, 2
  br i1 %2093, label %2094, label %2162

2094:                                             ; preds = %2090
  call void @llvm.lifetime.start.p0(ptr %260) #6
  store i16 7, ptr %260, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %261) #6
  store i8 15, ptr %261, align 1, !tbaa !16
  %2095 = load i64, ptr %8, align 8, !tbaa !17
  %2096 = load i8, ptr %245, align 1, !tbaa !16
  %2097 = sext i8 %2096 to i32
  %2098 = load i8, ptr %7, align 4, !tbaa !16
  %2099 = sext i8 %2098 to i64
  %2100 = icmp eq i64 249, %2099
  %2101 = zext i1 %2100 to i32
  %2102 = icmp sgt i32 %2097, %2101
  %2103 = zext i1 %2102 to i32
  %2104 = load i32, ptr %10, align 4, !tbaa !9
  %2105 = sext i32 %2104 to i64
  %2106 = and i64 %2095, %2105
  %2107 = trunc i64 %2106 to i16
  %2108 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %2107, i16 noundef zeroext -1)
  %2109 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %2110 = load ptr, ptr %2109, align 8, !tbaa !64
  %2111 = load ptr, ptr %2110, align 8, !tbaa !56
  %2112 = load i16, ptr %2111, align 2, !tbaa !24
  %2113 = zext i16 %2112 to i32
  %2114 = icmp ne i32 %2113, 0
  br i1 %2114, label %2118, label %2115

2115:                                             ; preds = %2094
  %2116 = load i32, ptr %10, align 4, !tbaa !9
  %2117 = icmp ne i32 %2116, 0
  br label %2118

2118:                                             ; preds = %2115, %2094
  %2119 = phi i1 [ true, %2094 ], [ %2117, %2115 ]
  %2120 = xor i1 %2119, true
  %2121 = zext i1 %2120 to i32
  %2122 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %2121, ptr %2122, align 4, !tbaa !9
  %2123 = load i16, ptr %260, align 2, !tbaa !24
  %2124 = sext i16 %2123 to i32
  %2125 = load i8, ptr %261, align 1, !tbaa !16
  %2126 = sext i8 %2125 to i32
  %2127 = or i32 %2126, %2124
  %2128 = trunc i32 %2127 to i8
  store i8 %2128, ptr %261, align 1, !tbaa !16
  %2129 = load i64, ptr %214, align 8, !tbaa !17
  %2130 = icmp ne i64 %2129, 0
  br i1 %2130, label %2131, label %2132

2131:                                             ; preds = %2118
  store i32 94, ptr %104, align 4
  br label %2154

2132:                                             ; preds = %2118
  %2133 = load ptr, ptr %215, align 8, !tbaa !48
  %2134 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr %2133, ptr %2134, align 8, !tbaa !48
  store i32 1, ptr %219, align 4, !tbaa !9
  br label %2135

2135:                                             ; preds = %2150, %2132
  %2136 = load i32, ptr %219, align 4, !tbaa !9
  %2137 = icmp ule i32 %2136, 4
  br i1 %2137, label %2138, label %2153

2138:                                             ; preds = %2135
  call void @llvm.lifetime.start.p0(ptr %262) #6
  store ptr @g_38, ptr %262, align 8, !tbaa !48
  %2139 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr @g_38, ptr %2139, align 8, !tbaa !48
  %2140 = load ptr, ptr %215, align 8, !tbaa !48
  %2141 = load i32, ptr %2140, align 4, !tbaa !9
  %2142 = icmp ne i32 %2141, 0
  br i1 %2142, label %2143, label %2144

2143:                                             ; preds = %2138
  store i32 99, ptr %104, align 4
  br label %2147

2144:                                             ; preds = %2138
  %2145 = load ptr, ptr @g_121, align 8, !tbaa !58
  %2146 = load ptr, ptr %2145, align 8, !tbaa !48
  store i32 -7, ptr %2146, align 4, !tbaa !9
  store i32 0, ptr %104, align 4
  br label %2147

2147:                                             ; preds = %2144, %2143
  call void @llvm.lifetime.end.p0(ptr %262) #6
  %2148 = load i32, ptr %104, align 4
  switch i32 %2148, label %3249 [
    i32 0, label %2149
    i32 99, label %2150
  ]

2149:                                             ; preds = %2147
  br label %2150

2150:                                             ; preds = %2149, %2147
  %2151 = load i32, ptr %219, align 4, !tbaa !9
  %2152 = add i32 %2151, 1
  store i32 %2152, ptr %219, align 4, !tbaa !9
  br label %2135, !llvm.loop !203

2153:                                             ; preds = %2135
  store i32 0, ptr %104, align 4
  br label %2154

2154:                                             ; preds = %2153, %2131
  call void @llvm.lifetime.end.p0(ptr %261) #6
  call void @llvm.lifetime.end.p0(ptr %260) #6
  %2155 = load i32, ptr %104, align 4
  switch i32 %2155, label %3249 [
    i32 0, label %2156
    i32 94, label %2162
  ]

2156:                                             ; preds = %2154
  br label %2157

2157:                                             ; preds = %2156
  %2158 = load i8, ptr @g_1733, align 1, !tbaa !16
  %2159 = zext i8 %2158 to i32
  %2160 = add nsw i32 %2159, 1
  %2161 = trunc i32 %2160 to i8
  store i8 %2161, ptr @g_1733, align 1, !tbaa !16
  br label %2090, !llvm.loop !204

2162:                                             ; preds = %2154, %2090
  %2163 = load i64, ptr %9, align 8, !tbaa !17
  %2164 = trunc i64 %2163 to i32
  %2165 = call i32 @func_33(i32 noundef %2164)
  %2166 = getelementptr inbounds nuw %union.U0, ptr %263, i32 0, i32 0
  store i32 %2165, ptr %2166, align 4
  %2167 = load i32, ptr %11, align 4, !tbaa !9
  %2168 = load ptr, ptr %246, align 8, !tbaa !48
  store i32 %2167, ptr %2168, align 4, !tbaa !9
  %2169 = trunc i32 %2167 to i16
  %2170 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %2169, i32 noundef 3)
  %2171 = call i64 @safe_mod_func_int64_t_s_s(i64 noundef 1135360978482301983, i64 noundef 2)
  %2172 = load i32, ptr %247, align 4, !tbaa !9
  %2173 = sext i32 %2172 to i64
  %2174 = or i64 %2173, %2171
  %2175 = trunc i64 %2174 to i32
  store i32 %2175, ptr %247, align 4, !tbaa !9
  store i64 0, ptr %8, align 8, !tbaa !17
  br label %2176

2176:                                             ; preds = %2224, %2162
  %2177 = load i64, ptr %8, align 8, !tbaa !17
  %2178 = icmp ule i64 %2177, 2
  br i1 %2178, label %2179, label %2227

2179:                                             ; preds = %2176
  call void @llvm.lifetime.start.p0(ptr %264) #6
  store i32 1003355761, ptr %264, align 4, !tbaa !9
  store i16 0, ptr @g_306, align 2, !tbaa !24
  br label %2180

2180:                                             ; preds = %2198, %2179
  %2181 = load i16, ptr @g_306, align 2, !tbaa !24
  %2182 = sext i16 %2181 to i32
  %2183 = icmp sle i32 %2182, 2
  br i1 %2183, label %2184, label %2203

2184:                                             ; preds = %2180
  call void @llvm.lifetime.start.p0(ptr %265) #6
  call void @llvm.lifetime.start.p0(ptr %266) #6
  %2185 = load i64, ptr %8, align 8, !tbaa !17
  %2186 = getelementptr inbounds nuw [3 x [5 x ptr]], ptr @g_135, i64 0, i64 %2185
  %2187 = load i8, ptr @g_51, align 4, !tbaa !16
  %2188 = sext i8 %2187 to i64
  %2189 = getelementptr inbounds [5 x ptr], ptr %2186, i64 0, i64 %2188
  %2190 = load volatile ptr, ptr %2189, align 8, !tbaa !48
  %2191 = load i64, ptr %8, align 8, !tbaa !17
  %2192 = getelementptr inbounds nuw [3 x [5 x ptr]], ptr @g_135, i64 0, i64 %2191
  %2193 = load i64, ptr %8, align 8, !tbaa !17
  %2194 = add i64 %2193, 1
  %2195 = getelementptr inbounds nuw [5 x ptr], ptr %2192, i64 0, i64 %2194
  store volatile ptr %2190, ptr %2195, align 8, !tbaa !48
  %2196 = load i8, ptr %249, align 1, !tbaa !16
  %2197 = add i8 %2196, 1
  store i8 %2197, ptr %249, align 1, !tbaa !16
  call void @llvm.lifetime.end.p0(ptr %266) #6
  call void @llvm.lifetime.end.p0(ptr %265) #6
  br label %2198

2198:                                             ; preds = %2184
  %2199 = load i16, ptr @g_306, align 2, !tbaa !24
  %2200 = sext i16 %2199 to i32
  %2201 = add nsw i32 %2200, 1
  %2202 = trunc i32 %2201 to i16
  store i16 %2202, ptr @g_306, align 2, !tbaa !24
  br label %2180, !llvm.loop !205

2203:                                             ; preds = %2180
  store i16 0, ptr %25, align 2, !tbaa !24
  br label %2204

2204:                                             ; preds = %2218, %2203
  %2205 = load i16, ptr %25, align 2, !tbaa !24
  %2206 = zext i16 %2205 to i32
  %2207 = icmp sle i32 %2206, 5
  br i1 %2207, label %2208, label %2223

2208:                                             ; preds = %2204
  call void @llvm.lifetime.start.p0(ptr %267) #6
  call void @llvm.lifetime.start.p0(ptr %268) #6
  call void @llvm.lifetime.start.p0(ptr %269) #6
  %2209 = load ptr, ptr @g_760, align 8, !tbaa !95
  %2210 = load volatile ptr, ptr %2209, align 8, !tbaa !58
  store ptr %248, ptr %2210, align 8, !tbaa !48
  %2211 = load i32, ptr %264, align 4, !tbaa !9
  %2212 = add i32 %2211, -1
  store i32 %2212, ptr %264, align 4, !tbaa !9
  %2213 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext 0, i32 noundef 12)
  %2214 = sext i16 %2213 to i64
  %2215 = load i64, ptr %8, align 8, !tbaa !17
  %2216 = call i64 @safe_div_func_uint64_t_u_u(i64 noundef %2214, i64 noundef %2215)
  %2217 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 1, ptr %2217, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %269) #6
  call void @llvm.lifetime.end.p0(ptr %268) #6
  call void @llvm.lifetime.end.p0(ptr %267) #6
  br label %2218

2218:                                             ; preds = %2208
  %2219 = load i16, ptr %25, align 2, !tbaa !24
  %2220 = zext i16 %2219 to i32
  %2221 = add nsw i32 %2220, 1
  %2222 = trunc i32 %2221 to i16
  store i16 %2222, ptr %25, align 2, !tbaa !24
  br label %2204, !llvm.loop !206

2223:                                             ; preds = %2204
  call void @llvm.lifetime.end.p0(ptr %264) #6
  br label %2224

2224:                                             ; preds = %2223
  %2225 = load i64, ptr %8, align 8, !tbaa !17
  %2226 = add i64 %2225, 1
  store i64 %2226, ptr %8, align 8, !tbaa !17
  br label %2176, !llvm.loop !207

2227:                                             ; preds = %2176
  store i8 8, ptr @g_1498, align 1, !tbaa !16
  br label %2228

2228:                                             ; preds = %2718, %2227
  %2229 = load i8, ptr @g_1498, align 1, !tbaa !16
  %2230 = sext i8 %2229 to i32
  %2231 = icmp sge i32 %2230, 0
  br i1 %2231, label %2232, label %2723

2232:                                             ; preds = %2228
  call void @llvm.lifetime.start.p0(ptr %270) #6
  store i16 -1, ptr %270, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %271) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %271, ptr align 16 @__const.func_22.l_1876, i64 288, i1 false)
  call void @llvm.lifetime.start.p0(ptr %272) #6
  call void @llvm.memset.p0.i64(ptr align 16 %272, i8 0, i64 56, i1 false)
  call void @llvm.lifetime.start.p0(ptr %273) #6
  %2233 = getelementptr inbounds [1 x [7 x ptr]], ptr %272, i64 0, i64 0
  %2234 = getelementptr inbounds [7 x ptr], ptr %2233, i64 0, i64 6
  store ptr %2234, ptr %273, align 8, !tbaa !82
  call void @llvm.lifetime.start.p0(ptr %274) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_997, i64 152), ptr %274, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %275) #6
  store i16 19553, ptr %275, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %276) #6
  store i64 3577169504536942169, ptr %276, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %277) #6
  store ptr %255, ptr %277, align 8, !tbaa !75
  %2235 = getelementptr inbounds ptr, ptr %277, i64 1
  store ptr %255, ptr %2235, align 8, !tbaa !75
  %2236 = getelementptr inbounds ptr, ptr %277, i64 2
  store ptr %255, ptr %2236, align 8, !tbaa !75
  %2237 = getelementptr inbounds ptr, ptr %277, i64 3
  store ptr %255, ptr %2237, align 8, !tbaa !75
  %2238 = getelementptr inbounds ptr, ptr %277, i64 4
  store ptr %255, ptr %2238, align 8, !tbaa !75
  %2239 = getelementptr inbounds ptr, ptr %277, i64 5
  store ptr %255, ptr %2239, align 8, !tbaa !75
  %2240 = getelementptr inbounds [6 x ptr], ptr %277, i64 1
  store ptr %255, ptr %2240, align 8, !tbaa !75
  %2241 = getelementptr inbounds ptr, ptr %2240, i64 1
  store ptr null, ptr %2241, align 8, !tbaa !75
  %2242 = getelementptr inbounds ptr, ptr %2240, i64 2
  store ptr null, ptr %2242, align 8, !tbaa !75
  %2243 = getelementptr inbounds ptr, ptr %2240, i64 3
  store ptr %255, ptr %2243, align 8, !tbaa !75
  %2244 = getelementptr inbounds ptr, ptr %2240, i64 4
  store ptr %255, ptr %2244, align 8, !tbaa !75
  %2245 = getelementptr inbounds ptr, ptr %2240, i64 5
  store ptr %255, ptr %2245, align 8, !tbaa !75
  %2246 = getelementptr inbounds [6 x ptr], ptr %277, i64 2
  store ptr %255, ptr %2246, align 8, !tbaa !75
  %2247 = getelementptr inbounds ptr, ptr %2246, i64 1
  store ptr %255, ptr %2247, align 8, !tbaa !75
  %2248 = getelementptr inbounds ptr, ptr %2246, i64 2
  store ptr %255, ptr %2248, align 8, !tbaa !75
  %2249 = getelementptr inbounds ptr, ptr %2246, i64 3
  store ptr %255, ptr %2249, align 8, !tbaa !75
  %2250 = getelementptr inbounds ptr, ptr %2246, i64 4
  store ptr %255, ptr %2250, align 8, !tbaa !75
  %2251 = getelementptr inbounds ptr, ptr %2246, i64 5
  store ptr %255, ptr %2251, align 8, !tbaa !75
  %2252 = getelementptr inbounds [6 x ptr], ptr %277, i64 3
  store ptr %255, ptr %2252, align 8, !tbaa !75
  %2253 = getelementptr inbounds ptr, ptr %2252, i64 1
  store ptr null, ptr %2253, align 8, !tbaa !75
  %2254 = getelementptr inbounds ptr, ptr %2252, i64 2
  store ptr %255, ptr %2254, align 8, !tbaa !75
  %2255 = getelementptr inbounds ptr, ptr %2252, i64 3
  store ptr %255, ptr %2255, align 8, !tbaa !75
  %2256 = getelementptr inbounds ptr, ptr %2252, i64 4
  store ptr %255, ptr %2256, align 8, !tbaa !75
  %2257 = getelementptr inbounds ptr, ptr %2252, i64 5
  store ptr null, ptr %2257, align 8, !tbaa !75
  %2258 = getelementptr inbounds [6 x ptr], ptr %277, i64 4
  store ptr %255, ptr %2258, align 8, !tbaa !75
  %2259 = getelementptr inbounds ptr, ptr %2258, i64 1
  store ptr %255, ptr %2259, align 8, !tbaa !75
  %2260 = getelementptr inbounds ptr, ptr %2258, i64 2
  store ptr %255, ptr %2260, align 8, !tbaa !75
  %2261 = getelementptr inbounds ptr, ptr %2258, i64 3
  store ptr %255, ptr %2261, align 8, !tbaa !75
  %2262 = getelementptr inbounds ptr, ptr %2258, i64 4
  store ptr %255, ptr %2262, align 8, !tbaa !75
  %2263 = getelementptr inbounds ptr, ptr %2258, i64 5
  store ptr %255, ptr %2263, align 8, !tbaa !75
  %2264 = getelementptr inbounds [6 x ptr], ptr %277, i64 5
  store ptr %255, ptr %2264, align 8, !tbaa !75
  %2265 = getelementptr inbounds ptr, ptr %2264, i64 1
  store ptr %255, ptr %2265, align 8, !tbaa !75
  %2266 = getelementptr inbounds ptr, ptr %2264, i64 2
  store ptr null, ptr %2266, align 8, !tbaa !75
  %2267 = getelementptr inbounds ptr, ptr %2264, i64 3
  store ptr null, ptr %2267, align 8, !tbaa !75
  %2268 = getelementptr inbounds ptr, ptr %2264, i64 4
  store ptr %255, ptr %2268, align 8, !tbaa !75
  %2269 = getelementptr inbounds ptr, ptr %2264, i64 5
  store ptr %255, ptr %2269, align 8, !tbaa !75
  %2270 = getelementptr inbounds [6 x ptr], ptr %277, i64 6
  store ptr %255, ptr %2270, align 8, !tbaa !75
  %2271 = getelementptr inbounds ptr, ptr %2270, i64 1
  store ptr null, ptr %2271, align 8, !tbaa !75
  %2272 = getelementptr inbounds ptr, ptr %2270, i64 2
  store ptr null, ptr %2272, align 8, !tbaa !75
  %2273 = getelementptr inbounds ptr, ptr %2270, i64 3
  store ptr %255, ptr %2273, align 8, !tbaa !75
  %2274 = getelementptr inbounds ptr, ptr %2270, i64 4
  store ptr null, ptr %2274, align 8, !tbaa !75
  %2275 = getelementptr inbounds ptr, ptr %2270, i64 5
  store ptr null, ptr %2275, align 8, !tbaa !75
  %2276 = getelementptr inbounds [6 x ptr], ptr %277, i64 7
  store ptr %255, ptr %2276, align 8, !tbaa !75
  %2277 = getelementptr inbounds ptr, ptr %2276, i64 1
  store ptr %255, ptr %2277, align 8, !tbaa !75
  %2278 = getelementptr inbounds ptr, ptr %2276, i64 2
  store ptr %255, ptr %2278, align 8, !tbaa !75
  %2279 = getelementptr inbounds ptr, ptr %2276, i64 3
  store ptr null, ptr %2279, align 8, !tbaa !75
  %2280 = getelementptr inbounds ptr, ptr %2276, i64 4
  store ptr null, ptr %2280, align 8, !tbaa !75
  %2281 = getelementptr inbounds ptr, ptr %2276, i64 5
  store ptr %255, ptr %2281, align 8, !tbaa !75
  %2282 = getelementptr inbounds [6 x ptr], ptr %277, i64 8
  store ptr %255, ptr %2282, align 8, !tbaa !75
  %2283 = getelementptr inbounds ptr, ptr %2282, i64 1
  store ptr %255, ptr %2283, align 8, !tbaa !75
  %2284 = getelementptr inbounds ptr, ptr %2282, i64 2
  store ptr %255, ptr %2284, align 8, !tbaa !75
  %2285 = getelementptr inbounds ptr, ptr %2282, i64 3
  store ptr %255, ptr %2285, align 8, !tbaa !75
  %2286 = getelementptr inbounds ptr, ptr %2282, i64 4
  store ptr %255, ptr %2286, align 8, !tbaa !75
  %2287 = getelementptr inbounds ptr, ptr %2282, i64 5
  store ptr %255, ptr %2287, align 8, !tbaa !75
  %2288 = getelementptr inbounds [6 x ptr], ptr %277, i64 9
  store ptr %255, ptr %2288, align 8, !tbaa !75
  %2289 = getelementptr inbounds ptr, ptr %2288, i64 1
  store ptr %255, ptr %2289, align 8, !tbaa !75
  %2290 = getelementptr inbounds ptr, ptr %2288, i64 2
  store ptr %255, ptr %2290, align 8, !tbaa !75
  %2291 = getelementptr inbounds ptr, ptr %2288, i64 3
  store ptr %255, ptr %2291, align 8, !tbaa !75
  %2292 = getelementptr inbounds ptr, ptr %2288, i64 4
  store ptr null, ptr %2292, align 8, !tbaa !75
  %2293 = getelementptr inbounds ptr, ptr %2288, i64 5
  store ptr %255, ptr %2293, align 8, !tbaa !75
  %2294 = getelementptr inbounds [10 x [6 x ptr]], ptr %277, i64 1
  store ptr %255, ptr %2294, align 8, !tbaa !75
  %2295 = getelementptr inbounds ptr, ptr %2294, i64 1
  store ptr %255, ptr %2295, align 8, !tbaa !75
  %2296 = getelementptr inbounds ptr, ptr %2294, i64 2
  store ptr %255, ptr %2296, align 8, !tbaa !75
  %2297 = getelementptr inbounds ptr, ptr %2294, i64 3
  store ptr %255, ptr %2297, align 8, !tbaa !75
  %2298 = getelementptr inbounds ptr, ptr %2294, i64 4
  store ptr null, ptr %2298, align 8, !tbaa !75
  %2299 = getelementptr inbounds ptr, ptr %2294, i64 5
  store ptr %255, ptr %2299, align 8, !tbaa !75
  %2300 = getelementptr inbounds [6 x ptr], ptr %2294, i64 1
  store ptr null, ptr %2300, align 8, !tbaa !75
  %2301 = getelementptr inbounds ptr, ptr %2300, i64 1
  store ptr null, ptr %2301, align 8, !tbaa !75
  %2302 = getelementptr inbounds ptr, ptr %2300, i64 2
  store ptr %255, ptr %2302, align 8, !tbaa !75
  %2303 = getelementptr inbounds ptr, ptr %2300, i64 3
  store ptr %255, ptr %2303, align 8, !tbaa !75
  %2304 = getelementptr inbounds ptr, ptr %2300, i64 4
  store ptr %255, ptr %2304, align 8, !tbaa !75
  %2305 = getelementptr inbounds ptr, ptr %2300, i64 5
  store ptr %255, ptr %2305, align 8, !tbaa !75
  %2306 = getelementptr inbounds [6 x ptr], ptr %2294, i64 2
  store ptr %255, ptr %2306, align 8, !tbaa !75
  %2307 = getelementptr inbounds ptr, ptr %2306, i64 1
  store ptr %255, ptr %2307, align 8, !tbaa !75
  %2308 = getelementptr inbounds ptr, ptr %2306, i64 2
  store ptr %255, ptr %2308, align 8, !tbaa !75
  %2309 = getelementptr inbounds ptr, ptr %2306, i64 3
  store ptr null, ptr %2309, align 8, !tbaa !75
  %2310 = getelementptr inbounds ptr, ptr %2306, i64 4
  store ptr %255, ptr %2310, align 8, !tbaa !75
  %2311 = getelementptr inbounds ptr, ptr %2306, i64 5
  store ptr %255, ptr %2311, align 8, !tbaa !75
  %2312 = getelementptr inbounds [6 x ptr], ptr %2294, i64 3
  store ptr null, ptr %2312, align 8, !tbaa !75
  %2313 = getelementptr inbounds ptr, ptr %2312, i64 1
  store ptr %255, ptr %2313, align 8, !tbaa !75
  %2314 = getelementptr inbounds ptr, ptr %2312, i64 2
  store ptr %255, ptr %2314, align 8, !tbaa !75
  %2315 = getelementptr inbounds ptr, ptr %2312, i64 3
  store ptr null, ptr %2315, align 8, !tbaa !75
  %2316 = getelementptr inbounds ptr, ptr %2312, i64 4
  store ptr %255, ptr %2316, align 8, !tbaa !75
  %2317 = getelementptr inbounds ptr, ptr %2312, i64 5
  store ptr %255, ptr %2317, align 8, !tbaa !75
  %2318 = getelementptr inbounds [6 x ptr], ptr %2294, i64 4
  store ptr %255, ptr %2318, align 8, !tbaa !75
  %2319 = getelementptr inbounds ptr, ptr %2318, i64 1
  store ptr %255, ptr %2319, align 8, !tbaa !75
  %2320 = getelementptr inbounds ptr, ptr %2318, i64 2
  store ptr %255, ptr %2320, align 8, !tbaa !75
  %2321 = getelementptr inbounds ptr, ptr %2318, i64 3
  store ptr %255, ptr %2321, align 8, !tbaa !75
  %2322 = getelementptr inbounds ptr, ptr %2318, i64 4
  store ptr %255, ptr %2322, align 8, !tbaa !75
  %2323 = getelementptr inbounds ptr, ptr %2318, i64 5
  store ptr null, ptr %2323, align 8, !tbaa !75
  %2324 = getelementptr inbounds [6 x ptr], ptr %2294, i64 5
  store ptr null, ptr %2324, align 8, !tbaa !75
  %2325 = getelementptr inbounds ptr, ptr %2324, i64 1
  store ptr %255, ptr %2325, align 8, !tbaa !75
  %2326 = getelementptr inbounds ptr, ptr %2324, i64 2
  store ptr null, ptr %2326, align 8, !tbaa !75
  %2327 = getelementptr inbounds ptr, ptr %2324, i64 3
  store ptr %255, ptr %2327, align 8, !tbaa !75
  %2328 = getelementptr inbounds ptr, ptr %2324, i64 4
  store ptr %255, ptr %2328, align 8, !tbaa !75
  %2329 = getelementptr inbounds ptr, ptr %2324, i64 5
  store ptr %255, ptr %2329, align 8, !tbaa !75
  %2330 = getelementptr inbounds [6 x ptr], ptr %2294, i64 6
  store ptr %255, ptr %2330, align 8, !tbaa !75
  %2331 = getelementptr inbounds ptr, ptr %2330, i64 1
  store ptr %255, ptr %2331, align 8, !tbaa !75
  %2332 = getelementptr inbounds ptr, ptr %2330, i64 2
  store ptr null, ptr %2332, align 8, !tbaa !75
  %2333 = getelementptr inbounds ptr, ptr %2330, i64 3
  store ptr %255, ptr %2333, align 8, !tbaa !75
  %2334 = getelementptr inbounds ptr, ptr %2330, i64 4
  store ptr %255, ptr %2334, align 8, !tbaa !75
  %2335 = getelementptr inbounds ptr, ptr %2330, i64 5
  store ptr %255, ptr %2335, align 8, !tbaa !75
  %2336 = getelementptr inbounds [6 x ptr], ptr %2294, i64 7
  store ptr %255, ptr %2336, align 8, !tbaa !75
  %2337 = getelementptr inbounds ptr, ptr %2336, i64 1
  store ptr %255, ptr %2337, align 8, !tbaa !75
  %2338 = getelementptr inbounds ptr, ptr %2336, i64 2
  store ptr %255, ptr %2338, align 8, !tbaa !75
  %2339 = getelementptr inbounds ptr, ptr %2336, i64 3
  store ptr %255, ptr %2339, align 8, !tbaa !75
  %2340 = getelementptr inbounds ptr, ptr %2336, i64 4
  store ptr %255, ptr %2340, align 8, !tbaa !75
  %2341 = getelementptr inbounds ptr, ptr %2336, i64 5
  store ptr %255, ptr %2341, align 8, !tbaa !75
  %2342 = getelementptr inbounds [6 x ptr], ptr %2294, i64 8
  store ptr %255, ptr %2342, align 8, !tbaa !75
  %2343 = getelementptr inbounds ptr, ptr %2342, i64 1
  store ptr %255, ptr %2343, align 8, !tbaa !75
  %2344 = getelementptr inbounds ptr, ptr %2342, i64 2
  store ptr null, ptr %2344, align 8, !tbaa !75
  %2345 = getelementptr inbounds ptr, ptr %2342, i64 3
  store ptr null, ptr %2345, align 8, !tbaa !75
  %2346 = getelementptr inbounds ptr, ptr %2342, i64 4
  store ptr %255, ptr %2346, align 8, !tbaa !75
  %2347 = getelementptr inbounds ptr, ptr %2342, i64 5
  store ptr %255, ptr %2347, align 8, !tbaa !75
  %2348 = getelementptr inbounds [6 x ptr], ptr %2294, i64 9
  store ptr %255, ptr %2348, align 8, !tbaa !75
  %2349 = getelementptr inbounds ptr, ptr %2348, i64 1
  store ptr null, ptr %2349, align 8, !tbaa !75
  %2350 = getelementptr inbounds ptr, ptr %2348, i64 2
  store ptr null, ptr %2350, align 8, !tbaa !75
  %2351 = getelementptr inbounds ptr, ptr %2348, i64 3
  store ptr %255, ptr %2351, align 8, !tbaa !75
  %2352 = getelementptr inbounds ptr, ptr %2348, i64 4
  store ptr null, ptr %2352, align 8, !tbaa !75
  %2353 = getelementptr inbounds ptr, ptr %2348, i64 5
  store ptr null, ptr %2353, align 8, !tbaa !75
  %2354 = getelementptr inbounds [10 x [6 x ptr]], ptr %277, i64 2
  store ptr %255, ptr %2354, align 8, !tbaa !75
  %2355 = getelementptr inbounds ptr, ptr %2354, i64 1
  store ptr %255, ptr %2355, align 8, !tbaa !75
  %2356 = getelementptr inbounds ptr, ptr %2354, i64 2
  store ptr %255, ptr %2356, align 8, !tbaa !75
  %2357 = getelementptr inbounds ptr, ptr %2354, i64 3
  store ptr null, ptr %2357, align 8, !tbaa !75
  %2358 = getelementptr inbounds ptr, ptr %2354, i64 4
  store ptr null, ptr %2358, align 8, !tbaa !75
  %2359 = getelementptr inbounds ptr, ptr %2354, i64 5
  store ptr %255, ptr %2359, align 8, !tbaa !75
  %2360 = getelementptr inbounds [6 x ptr], ptr %2354, i64 1
  store ptr %255, ptr %2360, align 8, !tbaa !75
  %2361 = getelementptr inbounds ptr, ptr %2360, i64 1
  store ptr %255, ptr %2361, align 8, !tbaa !75
  %2362 = getelementptr inbounds ptr, ptr %2360, i64 2
  store ptr %255, ptr %2362, align 8, !tbaa !75
  %2363 = getelementptr inbounds ptr, ptr %2360, i64 3
  store ptr %255, ptr %2363, align 8, !tbaa !75
  %2364 = getelementptr inbounds ptr, ptr %2360, i64 4
  store ptr %255, ptr %2364, align 8, !tbaa !75
  %2365 = getelementptr inbounds ptr, ptr %2360, i64 5
  store ptr %255, ptr %2365, align 8, !tbaa !75
  %2366 = getelementptr inbounds [6 x ptr], ptr %2354, i64 2
  store ptr %255, ptr %2366, align 8, !tbaa !75
  %2367 = getelementptr inbounds ptr, ptr %2366, i64 1
  store ptr %255, ptr %2367, align 8, !tbaa !75
  %2368 = getelementptr inbounds ptr, ptr %2366, i64 2
  store ptr %255, ptr %2368, align 8, !tbaa !75
  %2369 = getelementptr inbounds ptr, ptr %2366, i64 3
  store ptr %255, ptr %2369, align 8, !tbaa !75
  %2370 = getelementptr inbounds ptr, ptr %2366, i64 4
  store ptr null, ptr %2370, align 8, !tbaa !75
  %2371 = getelementptr inbounds ptr, ptr %2366, i64 5
  store ptr %255, ptr %2371, align 8, !tbaa !75
  %2372 = getelementptr inbounds [6 x ptr], ptr %2354, i64 3
  store ptr %255, ptr %2372, align 8, !tbaa !75
  %2373 = getelementptr inbounds ptr, ptr %2372, i64 1
  store ptr %255, ptr %2373, align 8, !tbaa !75
  %2374 = getelementptr inbounds ptr, ptr %2372, i64 2
  store ptr %255, ptr %2374, align 8, !tbaa !75
  %2375 = getelementptr inbounds ptr, ptr %2372, i64 3
  store ptr %255, ptr %2375, align 8, !tbaa !75
  %2376 = getelementptr inbounds ptr, ptr %2372, i64 4
  store ptr null, ptr %2376, align 8, !tbaa !75
  %2377 = getelementptr inbounds ptr, ptr %2372, i64 5
  store ptr %255, ptr %2377, align 8, !tbaa !75
  %2378 = getelementptr inbounds [6 x ptr], ptr %2354, i64 4
  store ptr null, ptr %2378, align 8, !tbaa !75
  %2379 = getelementptr inbounds ptr, ptr %2378, i64 1
  store ptr null, ptr %2379, align 8, !tbaa !75
  %2380 = getelementptr inbounds ptr, ptr %2378, i64 2
  store ptr %255, ptr %2380, align 8, !tbaa !75
  %2381 = getelementptr inbounds ptr, ptr %2378, i64 3
  store ptr %255, ptr %2381, align 8, !tbaa !75
  %2382 = getelementptr inbounds ptr, ptr %2378, i64 4
  store ptr %255, ptr %2382, align 8, !tbaa !75
  %2383 = getelementptr inbounds ptr, ptr %2378, i64 5
  store ptr %255, ptr %2383, align 8, !tbaa !75
  %2384 = getelementptr inbounds [6 x ptr], ptr %2354, i64 5
  store ptr %255, ptr %2384, align 8, !tbaa !75
  %2385 = getelementptr inbounds ptr, ptr %2384, i64 1
  store ptr %255, ptr %2385, align 8, !tbaa !75
  %2386 = getelementptr inbounds ptr, ptr %2384, i64 2
  store ptr %255, ptr %2386, align 8, !tbaa !75
  %2387 = getelementptr inbounds ptr, ptr %2384, i64 3
  store ptr null, ptr %2387, align 8, !tbaa !75
  %2388 = getelementptr inbounds ptr, ptr %2384, i64 4
  store ptr %255, ptr %2388, align 8, !tbaa !75
  %2389 = getelementptr inbounds ptr, ptr %2384, i64 5
  store ptr %255, ptr %2389, align 8, !tbaa !75
  %2390 = getelementptr inbounds [6 x ptr], ptr %2354, i64 6
  store ptr null, ptr %2390, align 8, !tbaa !75
  %2391 = getelementptr inbounds ptr, ptr %2390, i64 1
  store ptr %255, ptr %2391, align 8, !tbaa !75
  %2392 = getelementptr inbounds ptr, ptr %2390, i64 2
  store ptr %255, ptr %2392, align 8, !tbaa !75
  %2393 = getelementptr inbounds ptr, ptr %2390, i64 3
  store ptr null, ptr %2393, align 8, !tbaa !75
  %2394 = getelementptr inbounds ptr, ptr %2390, i64 4
  store ptr %255, ptr %2394, align 8, !tbaa !75
  %2395 = getelementptr inbounds ptr, ptr %2390, i64 5
  store ptr %255, ptr %2395, align 8, !tbaa !75
  %2396 = getelementptr inbounds [6 x ptr], ptr %2354, i64 7
  store ptr %255, ptr %2396, align 8, !tbaa !75
  %2397 = getelementptr inbounds ptr, ptr %2396, i64 1
  store ptr %255, ptr %2397, align 8, !tbaa !75
  %2398 = getelementptr inbounds ptr, ptr %2396, i64 2
  store ptr %255, ptr %2398, align 8, !tbaa !75
  %2399 = getelementptr inbounds ptr, ptr %2396, i64 3
  store ptr %255, ptr %2399, align 8, !tbaa !75
  %2400 = getelementptr inbounds ptr, ptr %2396, i64 4
  store ptr %255, ptr %2400, align 8, !tbaa !75
  %2401 = getelementptr inbounds ptr, ptr %2396, i64 5
  store ptr null, ptr %2401, align 8, !tbaa !75
  %2402 = getelementptr inbounds [6 x ptr], ptr %2354, i64 8
  store ptr null, ptr %2402, align 8, !tbaa !75
  %2403 = getelementptr inbounds ptr, ptr %2402, i64 1
  store ptr %255, ptr %2403, align 8, !tbaa !75
  %2404 = getelementptr inbounds ptr, ptr %2402, i64 2
  store ptr null, ptr %2404, align 8, !tbaa !75
  %2405 = getelementptr inbounds ptr, ptr %2402, i64 3
  store ptr %255, ptr %2405, align 8, !tbaa !75
  %2406 = getelementptr inbounds ptr, ptr %2402, i64 4
  store ptr %255, ptr %2406, align 8, !tbaa !75
  %2407 = getelementptr inbounds ptr, ptr %2402, i64 5
  store ptr %255, ptr %2407, align 8, !tbaa !75
  %2408 = getelementptr inbounds [6 x ptr], ptr %2354, i64 9
  store ptr %255, ptr %2408, align 8, !tbaa !75
  %2409 = getelementptr inbounds ptr, ptr %2408, i64 1
  store ptr %255, ptr %2409, align 8, !tbaa !75
  %2410 = getelementptr inbounds ptr, ptr %2408, i64 2
  store ptr null, ptr %2410, align 8, !tbaa !75
  %2411 = getelementptr inbounds ptr, ptr %2408, i64 3
  store ptr %255, ptr %2411, align 8, !tbaa !75
  %2412 = getelementptr inbounds ptr, ptr %2408, i64 4
  store ptr %255, ptr %2412, align 8, !tbaa !75
  %2413 = getelementptr inbounds ptr, ptr %2408, i64 5
  store ptr %255, ptr %2413, align 8, !tbaa !75
  %2414 = getelementptr inbounds [10 x [6 x ptr]], ptr %277, i64 3
  store ptr %255, ptr %2414, align 8, !tbaa !75
  %2415 = getelementptr inbounds ptr, ptr %2414, i64 1
  store ptr %255, ptr %2415, align 8, !tbaa !75
  %2416 = getelementptr inbounds ptr, ptr %2414, i64 2
  store ptr %255, ptr %2416, align 8, !tbaa !75
  %2417 = getelementptr inbounds ptr, ptr %2414, i64 3
  store ptr %255, ptr %2417, align 8, !tbaa !75
  %2418 = getelementptr inbounds ptr, ptr %2414, i64 4
  store ptr %255, ptr %2418, align 8, !tbaa !75
  %2419 = getelementptr inbounds ptr, ptr %2414, i64 5
  store ptr %255, ptr %2419, align 8, !tbaa !75
  %2420 = getelementptr inbounds [6 x ptr], ptr %2414, i64 1
  store ptr %255, ptr %2420, align 8, !tbaa !75
  %2421 = getelementptr inbounds ptr, ptr %2420, i64 1
  store ptr %255, ptr %2421, align 8, !tbaa !75
  %2422 = getelementptr inbounds ptr, ptr %2420, i64 2
  store ptr null, ptr %2422, align 8, !tbaa !75
  %2423 = getelementptr inbounds ptr, ptr %2420, i64 3
  store ptr null, ptr %2423, align 8, !tbaa !75
  %2424 = getelementptr inbounds ptr, ptr %2420, i64 4
  store ptr %255, ptr %2424, align 8, !tbaa !75
  %2425 = getelementptr inbounds ptr, ptr %2420, i64 5
  store ptr %255, ptr %2425, align 8, !tbaa !75
  %2426 = getelementptr inbounds [6 x ptr], ptr %2414, i64 2
  store ptr %255, ptr %2426, align 8, !tbaa !75
  %2427 = getelementptr inbounds ptr, ptr %2426, i64 1
  store ptr null, ptr %2427, align 8, !tbaa !75
  %2428 = getelementptr inbounds ptr, ptr %2426, i64 2
  store ptr null, ptr %2428, align 8, !tbaa !75
  %2429 = getelementptr inbounds ptr, ptr %2426, i64 3
  store ptr %255, ptr %2429, align 8, !tbaa !75
  %2430 = getelementptr inbounds ptr, ptr %2426, i64 4
  store ptr null, ptr %2430, align 8, !tbaa !75
  %2431 = getelementptr inbounds ptr, ptr %2426, i64 5
  store ptr null, ptr %2431, align 8, !tbaa !75
  %2432 = getelementptr inbounds [6 x ptr], ptr %2414, i64 3
  store ptr %255, ptr %2432, align 8, !tbaa !75
  %2433 = getelementptr inbounds ptr, ptr %2432, i64 1
  store ptr %255, ptr %2433, align 8, !tbaa !75
  %2434 = getelementptr inbounds ptr, ptr %2432, i64 2
  store ptr %255, ptr %2434, align 8, !tbaa !75
  %2435 = getelementptr inbounds ptr, ptr %2432, i64 3
  store ptr null, ptr %2435, align 8, !tbaa !75
  %2436 = getelementptr inbounds ptr, ptr %2432, i64 4
  store ptr null, ptr %2436, align 8, !tbaa !75
  %2437 = getelementptr inbounds ptr, ptr %2432, i64 5
  store ptr %255, ptr %2437, align 8, !tbaa !75
  %2438 = getelementptr inbounds [6 x ptr], ptr %2414, i64 4
  store ptr %255, ptr %2438, align 8, !tbaa !75
  %2439 = getelementptr inbounds ptr, ptr %2438, i64 1
  store ptr %255, ptr %2439, align 8, !tbaa !75
  %2440 = getelementptr inbounds ptr, ptr %2438, i64 2
  store ptr %255, ptr %2440, align 8, !tbaa !75
  %2441 = getelementptr inbounds ptr, ptr %2438, i64 3
  store ptr %255, ptr %2441, align 8, !tbaa !75
  %2442 = getelementptr inbounds ptr, ptr %2438, i64 4
  store ptr %255, ptr %2442, align 8, !tbaa !75
  %2443 = getelementptr inbounds ptr, ptr %2438, i64 5
  store ptr %255, ptr %2443, align 8, !tbaa !75
  %2444 = getelementptr inbounds [6 x ptr], ptr %2414, i64 5
  store ptr %255, ptr %2444, align 8, !tbaa !75
  %2445 = getelementptr inbounds ptr, ptr %2444, i64 1
  store ptr %255, ptr %2445, align 8, !tbaa !75
  %2446 = getelementptr inbounds ptr, ptr %2444, i64 2
  store ptr %255, ptr %2446, align 8, !tbaa !75
  %2447 = getelementptr inbounds ptr, ptr %2444, i64 3
  store ptr %255, ptr %2447, align 8, !tbaa !75
  %2448 = getelementptr inbounds ptr, ptr %2444, i64 4
  store ptr null, ptr %2448, align 8, !tbaa !75
  %2449 = getelementptr inbounds ptr, ptr %2444, i64 5
  store ptr %255, ptr %2449, align 8, !tbaa !75
  %2450 = getelementptr inbounds [6 x ptr], ptr %2414, i64 6
  store ptr %255, ptr %2450, align 8, !tbaa !75
  %2451 = getelementptr inbounds ptr, ptr %2450, i64 1
  store ptr null, ptr %2451, align 8, !tbaa !75
  %2452 = getelementptr inbounds ptr, ptr %2450, i64 2
  store ptr %255, ptr %2452, align 8, !tbaa !75
  %2453 = getelementptr inbounds ptr, ptr %2450, i64 3
  store ptr null, ptr %2453, align 8, !tbaa !75
  %2454 = getelementptr inbounds ptr, ptr %2450, i64 4
  store ptr %255, ptr %2454, align 8, !tbaa !75
  %2455 = getelementptr inbounds ptr, ptr %2450, i64 5
  store ptr %255, ptr %2455, align 8, !tbaa !75
  %2456 = getelementptr inbounds [6 x ptr], ptr %2414, i64 7
  store ptr %255, ptr %2456, align 8, !tbaa !75
  %2457 = getelementptr inbounds ptr, ptr %2456, i64 1
  store ptr %255, ptr %2457, align 8, !tbaa !75
  %2458 = getelementptr inbounds ptr, ptr %2456, i64 2
  store ptr %255, ptr %2458, align 8, !tbaa !75
  %2459 = getelementptr inbounds ptr, ptr %2456, i64 3
  store ptr %255, ptr %2459, align 8, !tbaa !75
  %2460 = getelementptr inbounds ptr, ptr %2456, i64 4
  store ptr %255, ptr %2460, align 8, !tbaa !75
  %2461 = getelementptr inbounds ptr, ptr %2456, i64 5
  store ptr %255, ptr %2461, align 8, !tbaa !75
  %2462 = getelementptr inbounds [6 x ptr], ptr %2414, i64 8
  store ptr %255, ptr %2462, align 8, !tbaa !75
  %2463 = getelementptr inbounds ptr, ptr %2462, i64 1
  store ptr %255, ptr %2463, align 8, !tbaa !75
  %2464 = getelementptr inbounds ptr, ptr %2462, i64 2
  store ptr %255, ptr %2464, align 8, !tbaa !75
  %2465 = getelementptr inbounds ptr, ptr %2462, i64 3
  store ptr %255, ptr %2465, align 8, !tbaa !75
  %2466 = getelementptr inbounds ptr, ptr %2462, i64 4
  store ptr %255, ptr %2466, align 8, !tbaa !75
  %2467 = getelementptr inbounds ptr, ptr %2462, i64 5
  store ptr %255, ptr %2467, align 8, !tbaa !75
  %2468 = getelementptr inbounds [6 x ptr], ptr %2414, i64 9
  store ptr %255, ptr %2468, align 8, !tbaa !75
  %2469 = getelementptr inbounds ptr, ptr %2468, i64 1
  store ptr %255, ptr %2469, align 8, !tbaa !75
  %2470 = getelementptr inbounds ptr, ptr %2468, i64 2
  store ptr %255, ptr %2470, align 8, !tbaa !75
  %2471 = getelementptr inbounds ptr, ptr %2468, i64 3
  store ptr %255, ptr %2471, align 8, !tbaa !75
  %2472 = getelementptr inbounds ptr, ptr %2468, i64 4
  store ptr %255, ptr %2472, align 8, !tbaa !75
  %2473 = getelementptr inbounds ptr, ptr %2468, i64 5
  store ptr %255, ptr %2473, align 8, !tbaa !75
  call void @llvm.lifetime.start.p0(ptr %278) #6
  call void @llvm.lifetime.start.p0(ptr %279) #6
  call void @llvm.lifetime.start.p0(ptr %280) #6
  %2474 = load i32, ptr @g_955, align 4, !tbaa !9
  %2475 = zext i32 %2474 to i64
  %2476 = load i8, ptr %7, align 4, !tbaa !16
  %2477 = sext i8 %2476 to i32
  %2478 = icmp ne i32 %2477, 0
  br i1 %2478, label %2503, label %2479

2479:                                             ; preds = %2232
  %2480 = load i8, ptr %34, align 1, !tbaa !16
  %2481 = add i8 %2480, 1
  store i8 %2481, ptr %34, align 1, !tbaa !16
  %2482 = zext i8 %2481 to i32
  %2483 = load ptr, ptr %215, align 8, !tbaa !48
  store i32 %2482, ptr %2483, align 4, !tbaa !9
  %2484 = load i16, ptr %270, align 2, !tbaa !24
  %2485 = sext i16 %2484 to i64
  %2486 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %2485, i64 noundef 7912225341559230858)
  %2487 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %2488 = load ptr, ptr %2487, align 8, !tbaa !64
  %2489 = load ptr, ptr %227, align 8, !tbaa !64
  %2490 = icmp eq ptr %2488, %2489
  %2491 = zext i1 %2490 to i32
  %2492 = trunc i32 %2491 to i16
  %2493 = call zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext %2492, i16 noundef zeroext 12125)
  %2494 = load ptr, ptr %273, align 8, !tbaa !82
  %2495 = icmp ne ptr %2494, null
  %2496 = zext i1 %2495 to i32
  %2497 = load volatile ptr, ptr @g_470, align 8, !tbaa !56
  %2498 = load i16, ptr %2497, align 2, !tbaa !24
  %2499 = zext i16 %2498 to i32
  %2500 = xor i32 %2496, %2499
  %2501 = and i32 %2482, %2500
  %2502 = icmp ne i32 %2501, 0
  br label %2503

2503:                                             ; preds = %2479, %2232
  %2504 = phi i1 [ true, %2232 ], [ %2502, %2479 ]
  %2505 = zext i1 %2504 to i32
  %2506 = sext i32 %2505 to i64
  %2507 = icmp sge i64 %2506, 197
  %2508 = zext i1 %2507 to i32
  %2509 = sext i32 %2508 to i64
  %2510 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %2511 = load i64, ptr %2510, align 8, !tbaa !17
  %2512 = call i64 @safe_add_func_uint64_t_u_u(i64 noundef %2509, i64 noundef %2511)
  %2513 = xor i64 %2475, %2512
  %2514 = trunc i64 %2513 to i32
  %2515 = load ptr, ptr %274, align 8, !tbaa !48
  store i32 %2514, ptr %2515, align 4, !tbaa !9
  %2516 = zext i32 %2514 to i64
  %2517 = icmp eq i64 %2516, 0
  %2518 = zext i1 %2517 to i32
  %2519 = trunc i32 %2518 to i16
  %2520 = load i32, ptr %11, align 4, !tbaa !9
  %2521 = trunc i32 %2520 to i16
  %2522 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %2519, i16 noundef signext %2521)
  %2523 = getelementptr inbounds [8 x [9 x i32]], ptr %271, i64 0, i64 2
  %2524 = getelementptr inbounds [9 x i32], ptr %2523, i64 0, i64 5
  %2525 = load i32, ptr %2524, align 4, !tbaa !9
  %2526 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %2522, i32 noundef %2525)
  %2527 = zext i16 %2526 to i64
  %2528 = xor i64 %2527, 1
  %2529 = load i32, ptr %10, align 4, !tbaa !9
  %2530 = sext i32 %2529 to i64
  %2531 = icmp sgt i64 %2528, %2530
  %2532 = zext i1 %2531 to i32
  %2533 = sext i32 %2532 to i64
  %2534 = load i64, ptr %9, align 8, !tbaa !17
  %2535 = icmp ugt i64 %2533, %2534
  %2536 = zext i1 %2535 to i32
  %2537 = trunc i32 %2536 to i8
  %2538 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %2537, i8 noundef zeroext 1)
  %2539 = icmp ne i8 %2538, 0
  br i1 %2539, label %2540, label %2627

2540:                                             ; preds = %2503
  call void @llvm.lifetime.start.p0(ptr %281) #6
  %2541 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 1
  %2542 = getelementptr inbounds [6 x i32], ptr %2541, i64 0, i64 4
  store ptr %2542, ptr %281, align 8, !tbaa !48
  %2543 = getelementptr inbounds ptr, ptr %281, i64 1
  %2544 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2545 = getelementptr inbounds [6 x i32], ptr %2544, i64 0, i64 5
  store ptr %2545, ptr %2543, align 8, !tbaa !48
  %2546 = getelementptr inbounds ptr, ptr %281, i64 2
  store ptr %221, ptr %2546, align 8, !tbaa !48
  %2547 = getelementptr inbounds ptr, ptr %281, i64 3
  %2548 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2549 = getelementptr inbounds [6 x i32], ptr %2548, i64 0, i64 5
  store ptr %2549, ptr %2547, align 8, !tbaa !48
  %2550 = getelementptr inbounds ptr, ptr %281, i64 4
  %2551 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 1
  %2552 = getelementptr inbounds [6 x i32], ptr %2551, i64 0, i64 4
  store ptr %2552, ptr %2550, align 8, !tbaa !48
  %2553 = getelementptr inbounds ptr, ptr %281, i64 5
  %2554 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2555 = getelementptr inbounds [6 x i32], ptr %2554, i64 0, i64 5
  store ptr %2555, ptr %2553, align 8, !tbaa !48
  %2556 = getelementptr inbounds [6 x ptr], ptr %281, i64 1
  call void @llvm.memset.p0.i64(ptr align 16 %2556, i8 0, i64 48, i1 false)
  %2557 = getelementptr inbounds ptr, ptr %2556, i64 1
  %2558 = getelementptr inbounds ptr, ptr %2556, i64 2
  %2559 = getelementptr inbounds ptr, ptr %2556, i64 3
  %2560 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2561 = getelementptr inbounds [6 x i32], ptr %2560, i64 0, i64 5
  store ptr %2561, ptr %2559, align 8, !tbaa !48
  %2562 = getelementptr inbounds ptr, ptr %2556, i64 4
  %2563 = getelementptr inbounds ptr, ptr %2556, i64 5
  %2564 = getelementptr inbounds [6 x ptr], ptr %281, i64 2
  %2565 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 1
  %2566 = getelementptr inbounds [6 x i32], ptr %2565, i64 0, i64 4
  store ptr %2566, ptr %2564, align 8, !tbaa !48
  %2567 = getelementptr inbounds ptr, ptr %2564, i64 1
  store ptr null, ptr %2567, align 8, !tbaa !48
  %2568 = getelementptr inbounds ptr, ptr %2564, i64 2
  store ptr %221, ptr %2568, align 8, !tbaa !48
  %2569 = getelementptr inbounds ptr, ptr %2564, i64 3
  store ptr null, ptr %2569, align 8, !tbaa !48
  %2570 = getelementptr inbounds ptr, ptr %2564, i64 4
  %2571 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 1
  %2572 = getelementptr inbounds [6 x i32], ptr %2571, i64 0, i64 4
  store ptr %2572, ptr %2570, align 8, !tbaa !48
  %2573 = getelementptr inbounds ptr, ptr %2564, i64 5
  store ptr null, ptr %2573, align 8, !tbaa !48
  %2574 = getelementptr inbounds [6 x ptr], ptr %281, i64 3
  store ptr null, ptr %2574, align 8, !tbaa !48
  %2575 = getelementptr inbounds ptr, ptr %2574, i64 1
  %2576 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2577 = getelementptr inbounds [6 x i32], ptr %2576, i64 0, i64 5
  store ptr %2577, ptr %2575, align 8, !tbaa !48
  %2578 = getelementptr inbounds ptr, ptr %2574, i64 2
  store ptr null, ptr %2578, align 8, !tbaa !48
  %2579 = getelementptr inbounds ptr, ptr %2574, i64 3
  store ptr null, ptr %2579, align 8, !tbaa !48
  %2580 = getelementptr inbounds ptr, ptr %2574, i64 4
  store ptr null, ptr %2580, align 8, !tbaa !48
  %2581 = getelementptr inbounds ptr, ptr %2574, i64 5
  %2582 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2583 = getelementptr inbounds [6 x i32], ptr %2582, i64 0, i64 5
  store ptr %2583, ptr %2581, align 8, !tbaa !48
  %2584 = getelementptr inbounds [6 x ptr], ptr %281, i64 4
  %2585 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 1
  %2586 = getelementptr inbounds [6 x i32], ptr %2585, i64 0, i64 4
  store ptr %2586, ptr %2584, align 8, !tbaa !48
  %2587 = getelementptr inbounds ptr, ptr %2584, i64 1
  %2588 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2589 = getelementptr inbounds [6 x i32], ptr %2588, i64 0, i64 5
  store ptr %2589, ptr %2587, align 8, !tbaa !48
  %2590 = getelementptr inbounds ptr, ptr %2584, i64 2
  store ptr %221, ptr %2590, align 8, !tbaa !48
  %2591 = getelementptr inbounds ptr, ptr %2584, i64 3
  %2592 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2593 = getelementptr inbounds [6 x i32], ptr %2592, i64 0, i64 5
  store ptr %2593, ptr %2591, align 8, !tbaa !48
  %2594 = getelementptr inbounds ptr, ptr %2584, i64 4
  %2595 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 1
  %2596 = getelementptr inbounds [6 x i32], ptr %2595, i64 0, i64 4
  store ptr %2596, ptr %2594, align 8, !tbaa !48
  %2597 = getelementptr inbounds ptr, ptr %2584, i64 5
  %2598 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2599 = getelementptr inbounds [6 x i32], ptr %2598, i64 0, i64 5
  store ptr %2599, ptr %2597, align 8, !tbaa !48
  %2600 = getelementptr inbounds [6 x ptr], ptr %281, i64 5
  call void @llvm.memset.p0.i64(ptr align 16 %2600, i8 0, i64 48, i1 false)
  %2601 = getelementptr inbounds ptr, ptr %2600, i64 1
  %2602 = getelementptr inbounds ptr, ptr %2600, i64 2
  %2603 = getelementptr inbounds ptr, ptr %2600, i64 3
  %2604 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 0
  %2605 = getelementptr inbounds [6 x i32], ptr %2604, i64 0, i64 5
  store ptr %2605, ptr %2603, align 8, !tbaa !48
  %2606 = getelementptr inbounds ptr, ptr %2600, i64 4
  %2607 = getelementptr inbounds ptr, ptr %2600, i64 5
  %2608 = getelementptr inbounds [6 x ptr], ptr %281, i64 6
  %2609 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 1
  %2610 = getelementptr inbounds [6 x i32], ptr %2609, i64 0, i64 4
  store ptr %2610, ptr %2608, align 8, !tbaa !48
  %2611 = getelementptr inbounds ptr, ptr %2608, i64 1
  store ptr null, ptr %2611, align 8, !tbaa !48
  %2612 = getelementptr inbounds ptr, ptr %2608, i64 2
  store ptr %221, ptr %2612, align 8, !tbaa !48
  %2613 = getelementptr inbounds ptr, ptr %2608, i64 3
  store ptr null, ptr %2613, align 8, !tbaa !48
  %2614 = getelementptr inbounds ptr, ptr %2608, i64 4
  %2615 = getelementptr inbounds [2 x [6 x i32]], ptr %216, i64 0, i64 1
  %2616 = getelementptr inbounds [6 x i32], ptr %2615, i64 0, i64 4
  store ptr %2616, ptr %2614, align 8, !tbaa !48
  %2617 = getelementptr inbounds ptr, ptr %2608, i64 5
  store ptr null, ptr %2617, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %282) #6
  call void @llvm.lifetime.start.p0(ptr %283) #6
  %2618 = getelementptr inbounds [7 x [6 x ptr]], ptr %281, i64 0, i64 0
  %2619 = getelementptr inbounds [6 x ptr], ptr %2618, i64 0, i64 1
  %2620 = load ptr, ptr %2619, align 8, !tbaa !48
  %2621 = load ptr, ptr @g_760, align 8, !tbaa !95
  %2622 = load volatile ptr, ptr %2621, align 8, !tbaa !58
  store ptr %2620, ptr %2622, align 8, !tbaa !48
  %2623 = load i32, ptr @g_1900, align 4, !tbaa !9
  %2624 = add i32 %2623, -1
  store i32 %2624, ptr @g_1900, align 4, !tbaa !9
  %2625 = load i16, ptr %275, align 2, !tbaa !24
  %2626 = add i16 %2625, -1
  store i16 %2626, ptr %275, align 2, !tbaa !24
  call void @llvm.lifetime.end.p0(ptr %283) #6
  call void @llvm.lifetime.end.p0(ptr %282) #6
  call void @llvm.lifetime.end.p0(ptr %281) #6
  br label %2661

2627:                                             ; preds = %2503
  %2628 = load i32, ptr %13, align 4, !tbaa !9
  %2629 = icmp ne i32 %2628, 0
  br i1 %2629, label %2630, label %2631

2630:                                             ; preds = %2627
  store i32 71, ptr %104, align 4
  br label %2715

2631:                                             ; preds = %2627
  %2632 = load i8, ptr %7, align 4, !tbaa !16
  %2633 = icmp ne i8 %2632, 0
  %2634 = xor i1 %2633, true
  %2635 = zext i1 %2634 to i32
  %2636 = load i8, ptr %7, align 4, !tbaa !16
  %2637 = sext i8 %2636 to i32
  %2638 = icmp ne i32 %2637, 0
  %2639 = zext i1 %2638 to i32
  %2640 = trunc i32 %2639 to i16
  %2641 = load i32, ptr %221, align 4, !tbaa !9
  %2642 = trunc i32 %2641 to i16
  %2643 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %2640, i16 noundef signext %2642)
  %2644 = sext i16 %2643 to i32
  %2645 = icmp sle i32 %2635, %2644
  %2646 = zext i1 %2645 to i32
  %2647 = load ptr, ptr %215, align 8, !tbaa !48
  store i32 %2646, ptr %2647, align 4, !tbaa !9
  %2648 = load i8, ptr %245, align 1, !tbaa !16
  %2649 = sext i8 %2648 to i64
  %2650 = load i64, ptr %9, align 8, !tbaa !17
  %2651 = and i64 %2649, %2650
  %2652 = load ptr, ptr %274, align 8, !tbaa !48
  %2653 = load i32, ptr %2652, align 4, !tbaa !9
  %2654 = zext i32 %2653 to i64
  %2655 = and i64 %2654, %2651
  %2656 = trunc i64 %2655 to i32
  store i32 %2656, ptr %2652, align 4, !tbaa !9
  %2657 = load i64, ptr %8, align 8, !tbaa !17
  %2658 = icmp ne i64 %2657, 0
  br i1 %2658, label %2659, label %2660

2659:                                             ; preds = %2631
  store i32 111, ptr %104, align 4
  br label %2715

2660:                                             ; preds = %2631
  br label %2661

2661:                                             ; preds = %2660, %2540
  store i16 0, ptr %25, align 2, !tbaa !24
  br label %2662

2662:                                             ; preds = %2682, %2661
  %2663 = load i16, ptr %25, align 2, !tbaa !24
  %2664 = zext i16 %2663 to i32
  %2665 = icmp sle i32 %2664, 1
  br i1 %2665, label %2666, label %2687

2666:                                             ; preds = %2662
  call void @llvm.lifetime.start.p0(ptr %284) #6
  call void @llvm.lifetime.start.p0(ptr %285) #6
  call void @llvm.lifetime.start.p0(ptr %286) #6
  %2667 = load i16, ptr %25, align 2, !tbaa !24
  %2668 = zext i16 %2667 to i64
  %2669 = getelementptr inbounds nuw [2 x [6 x i32]], ptr %216, i64 0, i64 %2668
  %2670 = load i16, ptr %25, align 2, !tbaa !24
  %2671 = zext i16 %2670 to i32
  %2672 = add nsw i32 %2671, 1
  %2673 = sext i32 %2672 to i64
  %2674 = getelementptr inbounds [6 x i32], ptr %2669, i64 0, i64 %2673
  %2675 = load i32, ptr %2674, align 4, !tbaa !9
  %2676 = icmp ne i32 %2675, 0
  br i1 %2676, label %2677, label %2678

2677:                                             ; preds = %2666
  store i32 112, ptr %104, align 4
  br label %2679

2678:                                             ; preds = %2666
  store i32 0, ptr %104, align 4
  br label %2679

2679:                                             ; preds = %2678, %2677
  call void @llvm.lifetime.end.p0(ptr %286) #6
  call void @llvm.lifetime.end.p0(ptr %285) #6
  call void @llvm.lifetime.end.p0(ptr %284) #6
  %2680 = load i32, ptr %104, align 4
  switch i32 %2680, label %3249 [
    i32 0, label %2681
    i32 112, label %2687
  ]

2681:                                             ; preds = %2679
  br label %2682

2682:                                             ; preds = %2681
  %2683 = load i16, ptr %25, align 2, !tbaa !24
  %2684 = zext i16 %2683 to i32
  %2685 = add nsw i32 %2684, 1
  %2686 = trunc i32 %2685 to i16
  store i16 %2686, ptr %25, align 2, !tbaa !24
  br label %2662, !llvm.loop !208

2687:                                             ; preds = %2679, %2662
  %2688 = load i64, ptr %276, align 8, !tbaa !17
  %2689 = getelementptr inbounds [2 x ptr], ptr %22, i64 0, i64 1
  %2690 = icmp eq ptr null, %2689
  %2691 = zext i1 %2690 to i32
  %2692 = trunc i32 %2691 to i16
  %2693 = load i8, ptr %7, align 4, !tbaa !16
  %2694 = sext i8 %2693 to i16
  %2695 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %2692, i16 noundef signext %2694)
  %2696 = sext i16 %2695 to i64
  %2697 = call i64 @safe_mod_func_int64_t_s_s(i64 noundef %2688, i64 noundef %2696)
  %2698 = trunc i64 %2697 to i32
  %2699 = load ptr, ptr %215, align 8, !tbaa !48
  store i32 %2698, ptr %2699, align 4, !tbaa !9
  %2700 = icmp ne i32 %2698, 0
  br i1 %2700, label %2701, label %2711

2701:                                             ; preds = %2687
  %2702 = load ptr, ptr %256, align 8, !tbaa !75
  %2703 = getelementptr inbounds [4 x [10 x [6 x ptr]]], ptr %277, i64 0, i64 2
  %2704 = getelementptr inbounds [10 x [6 x ptr]], ptr %2703, i64 0, i64 5
  %2705 = getelementptr inbounds [6 x ptr], ptr %2704, i64 0, i64 2
  %2706 = load ptr, ptr %2705, align 16, !tbaa !75
  %2707 = icmp ne ptr %2702, %2706
  %2708 = zext i1 %2707 to i32
  %2709 = getelementptr inbounds [8 x [9 x i32]], ptr %271, i64 0, i64 1
  %2710 = getelementptr inbounds [9 x i32], ptr %2709, i64 0, i64 7
  store i32 %2708, ptr %2710, align 4, !tbaa !9
  br label %2714

2711:                                             ; preds = %2687
  %2712 = load volatile ptr, ptr @g_1071, align 8, !tbaa !48
  %2713 = load i32, ptr %2712, align 4, !tbaa !9
  store i32 %2713, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %2715

2714:                                             ; preds = %2701
  store i32 0, ptr %104, align 4
  br label %2715

2715:                                             ; preds = %2714, %2711, %2659, %2630
  call void @llvm.lifetime.end.p0(ptr %280) #6
  call void @llvm.lifetime.end.p0(ptr %279) #6
  call void @llvm.lifetime.end.p0(ptr %278) #6
  call void @llvm.lifetime.end.p0(ptr %277) #6
  call void @llvm.lifetime.end.p0(ptr %276) #6
  call void @llvm.lifetime.end.p0(ptr %275) #6
  call void @llvm.lifetime.end.p0(ptr %274) #6
  call void @llvm.lifetime.end.p0(ptr %273) #6
  call void @llvm.lifetime.end.p0(ptr %272) #6
  call void @llvm.lifetime.end.p0(ptr %271) #6
  call void @llvm.lifetime.end.p0(ptr %270) #6
  %2716 = load i32, ptr %104, align 4
  switch i32 %2716, label %2724 [
    i32 0, label %2717
    i32 111, label %2718
  ]

2717:                                             ; preds = %2715
  br label %2718

2718:                                             ; preds = %2717, %2715
  %2719 = load i8, ptr @g_1498, align 1, !tbaa !16
  %2720 = sext i8 %2719 to i32
  %2721 = sub nsw i32 %2720, 1
  %2722 = trunc i32 %2721 to i8
  store i8 %2722, ptr @g_1498, align 1, !tbaa !16
  br label %2228, !llvm.loop !209

2723:                                             ; preds = %2228
  store i32 0, ptr %104, align 4
  br label %2724

2724:                                             ; preds = %2723, %2715, %2078
  call void @llvm.lifetime.end.p0(ptr %257) #6
  call void @llvm.lifetime.end.p0(ptr %256) #6
  call void @llvm.lifetime.end.p0(ptr %255) #6
  call void @llvm.lifetime.end.p0(ptr %254) #6
  call void @llvm.lifetime.end.p0(ptr %253) #6
  call void @llvm.lifetime.end.p0(ptr %252) #6
  call void @llvm.lifetime.end.p0(ptr %251) #6
  call void @llvm.lifetime.end.p0(ptr %250) #6
  call void @llvm.lifetime.end.p0(ptr %249) #6
  call void @llvm.lifetime.end.p0(ptr %248) #6
  call void @llvm.lifetime.end.p0(ptr %247) #6
  call void @llvm.lifetime.end.p0(ptr %246) #6
  call void @llvm.lifetime.end.p0(ptr %245) #6
  %2725 = load i32, ptr %104, align 4
  switch i32 %2725, label %3072 [
    i32 0, label %2726
  ]

2726:                                             ; preds = %2724
  br label %2727

2727:                                             ; preds = %2726
  %2728 = load i8, ptr @g_51, align 4, !tbaa !16
  %2729 = sext i8 %2728 to i32
  %2730 = add nsw i32 %2729, 1
  %2731 = trunc i32 %2730 to i8
  store i8 %2731, ptr @g_51, align 4, !tbaa !16
  br label %2059, !llvm.loop !210

2732:                                             ; preds = %2059
  store i16 0, ptr %25, align 2, !tbaa !24
  br label %2733

2733:                                             ; preds = %3002, %2732
  %2734 = load i16, ptr %25, align 2, !tbaa !24
  %2735 = zext i16 %2734 to i32
  %2736 = icmp sle i32 %2735, 4
  br i1 %2736, label %2737, label %3007

2737:                                             ; preds = %2733
  call void @llvm.lifetime.start.p0(ptr %287) #6
  store i16 -5, ptr %287, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %288) #6
  store ptr null, ptr %288, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %289) #6
  %2738 = getelementptr inbounds [5 x ptr], ptr %18, i64 0, i64 1
  store ptr %2738, ptr %289, align 8, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %290) #6
  store ptr %289, ptr %290, align 8, !tbaa !105
  call void @llvm.lifetime.start.p0(ptr %291) #6
  store ptr null, ptr %291, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %292) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %292, ptr align 16 @__const.func_22.l_1941, i64 20, i1 false)
  call void @llvm.lifetime.start.p0(ptr %293) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %293, ptr align 16 @__const.func_22.l_1942, i64 896, i1 false)
  call void @llvm.lifetime.start.p0(ptr %294) #6
  call void @llvm.lifetime.start.p0(ptr %295) #6
  call void @llvm.lifetime.start.p0(ptr %296) #6
  %2739 = load i32, ptr %220, align 4, !tbaa !9
  %2740 = icmp ne i32 %2739, 0
  br i1 %2740, label %2752, label %2741

2741:                                             ; preds = %2737
  %2742 = load ptr, ptr %230, align 8, !tbaa !93
  %2743 = icmp ne ptr %2742, null
  %2744 = zext i1 %2743 to i32
  %2745 = load i8, ptr %7, align 4, !tbaa !16
  %2746 = sext i8 %2745 to i32
  %2747 = icmp eq i32 %2744, %2746
  %2748 = zext i1 %2747 to i32
  %2749 = sext i32 %2748 to i64
  %2750 = load i64, ptr %9, align 8, !tbaa !17
  %2751 = icmp uge i64 %2749, %2750
  br label %2752

2752:                                             ; preds = %2741, %2737
  %2753 = phi i1 [ true, %2737 ], [ %2751, %2741 ]
  %2754 = zext i1 %2753 to i32
  %2755 = sext i32 %2754 to i64
  %2756 = load i64, ptr %8, align 8, !tbaa !17
  %2757 = and i64 %2755, %2756
  %2758 = trunc i64 %2757 to i8
  %2759 = load i16, ptr %287, align 2, !tbaa !24
  %2760 = trunc i16 %2759 to i8
  %2761 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %2758, i8 noundef signext %2760)
  %2762 = load ptr, ptr %215, align 8, !tbaa !48
  %2763 = load i32, ptr %2762, align 4, !tbaa !9
  %2764 = sext i32 %2763 to i64
  %2765 = xor i64 %2764, 0
  %2766 = trunc i64 %2765 to i32
  store i32 %2766, ptr %2762, align 4, !tbaa !9
  store i8 0, ptr @g_1498, align 1, !tbaa !16
  br label %2767

2767:                                             ; preds = %2859, %2752
  %2768 = load i8, ptr @g_1498, align 1, !tbaa !16
  %2769 = sext i8 %2768 to i32
  %2770 = icmp sle i32 %2769, 1
  br i1 %2770, label %2771, label %2864

2771:                                             ; preds = %2767
  call void @llvm.lifetime.start.p0(ptr %297) #6
  call void @llvm.lifetime.start.p0(ptr %298) #6
  call void @llvm.lifetime.start.p0(ptr %299) #6
  %2772 = load i8, ptr @g_1498, align 1, !tbaa !16
  %2773 = sext i8 %2772 to i32
  %2774 = add nsw i32 %2773, 2
  %2775 = sext i32 %2774 to i64
  %2776 = getelementptr inbounds [6 x [9 x [2 x i32]]], ptr %17, i64 0, i64 %2775
  %2777 = load i8, ptr @g_1498, align 1, !tbaa !16
  %2778 = sext i8 %2777 to i32
  %2779 = add nsw i32 %2778, 1
  %2780 = sext i32 %2779 to i64
  %2781 = getelementptr inbounds [9 x [2 x i32]], ptr %2776, i64 0, i64 %2780
  %2782 = load i8, ptr @g_1498, align 1, !tbaa !16
  %2783 = sext i8 %2782 to i64
  %2784 = getelementptr inbounds [2 x i32], ptr %2781, i64 0, i64 %2783
  %2785 = load i32, ptr %2784, align 4, !tbaa !9
  %2786 = trunc i32 %2785 to i16
  %2787 = call ptr @func_83(i16 noundef signext %2786)
  store ptr %2787, ptr %14, align 8, !tbaa !48
  store i8 0, ptr @g_51, align 4, !tbaa !16
  br label %2788

2788:                                             ; preds = %2798, %2771
  %2789 = load i8, ptr @g_51, align 4, !tbaa !16
  %2790 = sext i8 %2789 to i32
  %2791 = icmp sle i32 %2790, 0
  br i1 %2791, label %2792, label %2803

2792:                                             ; preds = %2788
  call void @llvm.lifetime.start.p0(ptr %300) #6
  %2793 = load i8, ptr @g_51, align 4, !tbaa !16
  %2794 = sext i8 %2793 to i64
  %2795 = getelementptr inbounds [2 x i8], ptr @g_1459, i64 0, i64 %2794
  %2796 = load i8, ptr %2795, align 1, !tbaa !16
  %2797 = zext i8 %2796 to i32
  store i32 %2797, ptr %6, align 4
  store i32 1, ptr %104, align 4
  call void @llvm.lifetime.end.p0(ptr %300) #6
  br label %2856

2798:                                             ; No predecessors!
  %2799 = load i8, ptr @g_51, align 4, !tbaa !16
  %2800 = sext i8 %2799 to i32
  %2801 = add nsw i32 %2800, 1
  %2802 = trunc i32 %2801 to i8
  store i8 %2802, ptr @g_51, align 4, !tbaa !16
  br label %2788, !llvm.loop !211

2803:                                             ; preds = %2788
  %2804 = load ptr, ptr %288, align 8, !tbaa !50
  %2805 = load ptr, ptr %229, align 8, !tbaa !75
  store ptr %2804, ptr %2805, align 8, !tbaa !50
  %2806 = load ptr, ptr %290, align 8, !tbaa !105
  %2807 = icmp eq ptr null, %2806
  %2808 = zext i1 %2807 to i32
  %2809 = load volatile ptr, ptr @g_1927, align 8, !tbaa !95
  %2810 = load ptr, ptr %232, align 8, !tbaa !95
  %2811 = icmp ne ptr %2809, %2810
  %2812 = zext i1 %2811 to i32
  %2813 = load i8, ptr @g_1498, align 1, !tbaa !16
  %2814 = sext i8 %2813 to i64
  %2815 = getelementptr inbounds [6 x ptr], ptr @g_925, i64 0, i64 %2814
  %2816 = icmp ne ptr %2804, %2815
  %2817 = zext i1 %2816 to i32
  %2818 = load i8, ptr @g_1498, align 1, !tbaa !16
  %2819 = sext i8 %2818 to i64
  %2820 = getelementptr inbounds [2 x i8], ptr @g_1459, i64 0, i64 %2819
  %2821 = load i8, ptr %2820, align 1, !tbaa !16
  %2822 = zext i8 %2821 to i32
  %2823 = icmp eq i32 %2817, %2822
  %2824 = zext i1 %2823 to i32
  %2825 = load i8, ptr %7, align 4, !tbaa !16
  %2826 = sext i8 %2825 to i32
  %2827 = icmp eq i32 %2824, %2826
  %2828 = zext i1 %2827 to i32
  %2829 = sext i32 %2828 to i64
  %2830 = icmp eq i64 %2829, 7
  %2831 = zext i1 %2830 to i32
  %2832 = load ptr, ptr %215, align 8, !tbaa !48
  %2833 = load i32, ptr %2832, align 4, !tbaa !9
  %2834 = and i32 %2833, %2831
  store i32 %2834, ptr %2832, align 4, !tbaa !9
  store i32 0, ptr %7, align 4, !tbaa !16
  br label %2835

2835:                                             ; preds = %2852, %2803
  %2836 = load i32, ptr %7, align 4, !tbaa !16
  %2837 = icmp sle i32 %2836, 0
  br i1 %2837, label %2838, label %2855

2838:                                             ; preds = %2835
  %2839 = load i32, ptr %7, align 4, !tbaa !16
  %2840 = call i32 @func_33(i32 noundef -653398672)
  %2841 = getelementptr inbounds nuw %union.U0, ptr %301, i32 0, i32 0
  store i32 %2840, ptr %2841, align 4
  %2842 = load ptr, ptr %227, align 8, !tbaa !64
  %2843 = load ptr, ptr %2842, align 8, !tbaa !56
  %2844 = load ptr, ptr @g_1144, align 8, !tbaa !68
  %2845 = load ptr, ptr %2844, align 8, !tbaa !64
  %2846 = load ptr, ptr %2845, align 8, !tbaa !56
  %2847 = icmp ne ptr %2843, %2846
  %2848 = zext i1 %2847 to i32
  %2849 = load i32, ptr %7, align 4, !tbaa !16
  %2850 = icmp sle i32 %2848, %2849
  %2851 = zext i1 %2850 to i32
  store i32 %2851, ptr %223, align 4, !tbaa !9
  br label %2852

2852:                                             ; preds = %2838
  %2853 = load i32, ptr %7, align 4, !tbaa !16
  %2854 = add nsw i32 %2853, 1
  store i32 %2854, ptr %7, align 4, !tbaa !16
  br label %2835, !llvm.loop !212

2855:                                             ; preds = %2835
  store i32 0, ptr %104, align 4
  br label %2856

2856:                                             ; preds = %2855, %2792
  call void @llvm.lifetime.end.p0(ptr %299) #6
  call void @llvm.lifetime.end.p0(ptr %298) #6
  call void @llvm.lifetime.end.p0(ptr %297) #6
  %2857 = load i32, ptr %104, align 4
  switch i32 %2857, label %3001 [
    i32 0, label %2858
  ]

2858:                                             ; preds = %2856
  br label %2859

2859:                                             ; preds = %2858
  %2860 = load i8, ptr @g_1498, align 1, !tbaa !16
  %2861 = sext i8 %2860 to i32
  %2862 = add nsw i32 %2861, 1
  %2863 = trunc i32 %2862 to i8
  store i8 %2863, ptr @g_1498, align 1, !tbaa !16
  br label %2767, !llvm.loop !213

2864:                                             ; preds = %2767
  store i32 0, ptr %224, align 4, !tbaa !9
  br label %2865

2865:                                             ; preds = %2996, %2864
  %2866 = load i32, ptr %224, align 4, !tbaa !9
  %2867 = icmp sle i32 %2866, 5
  br i1 %2867, label %2868, label %2999

2868:                                             ; preds = %2865
  call void @llvm.lifetime.start.p0(ptr %302) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %302, ptr align 16 @__const.func_22.l_1938, i64 144, i1 false)
  call void @llvm.lifetime.start.p0(ptr %303) #6
  call void @llvm.lifetime.start.p0(ptr %304) #6
  call void @llvm.lifetime.start.p0(ptr %305) #6
  %2869 = getelementptr inbounds [7 x [4 x i32]], ptr %225, i64 0, i64 4
  %2870 = getelementptr inbounds [4 x i32], ptr %2869, i64 0, i64 2
  %2871 = load i32, ptr %2870, align 8, !tbaa !9
  %2872 = icmp ne i32 %2871, 0
  br i1 %2872, label %2873, label %2881

2873:                                             ; preds = %2868
  %2874 = load ptr, ptr %291, align 8, !tbaa !14
  %2875 = icmp ne ptr @g_28, %2874
  %2876 = zext i1 %2875 to i32
  %2877 = load i32, ptr %11, align 4, !tbaa !9
  %2878 = or i32 %2876, %2877
  %2879 = icmp ne i32 %2878, 0
  br i1 %2879, label %2880, label %2881

2880:                                             ; preds = %2873
  br label %2881

2881:                                             ; preds = %2880, %2873, %2868
  %2882 = phi i1 [ false, %2873 ], [ false, %2868 ], [ true, %2880 ]
  %2883 = zext i1 %2882 to i32
  %2884 = load i64, ptr %8, align 8, !tbaa !17
  %2885 = trunc i64 %2884 to i32
  %2886 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %2883, i32 noundef %2885)
  %2887 = load i16, ptr %233, align 2, !tbaa !24
  %2888 = sext i16 %2887 to i32
  %2889 = icmp eq i32 %2886, %2888
  %2890 = zext i1 %2889 to i32
  %2891 = load i32, ptr %10, align 4, !tbaa !9
  %2892 = xor i32 %2890, %2891
  %2893 = sext i32 %2892 to i64
  %2894 = icmp eq i64 8, %2893
  %2895 = zext i1 %2894 to i32
  %2896 = sext i32 %2895 to i64
  %2897 = load ptr, ptr @g_1166, align 8, !tbaa !52
  %2898 = load i64, ptr %2897, align 8, !tbaa !17
  %2899 = and i64 %2896, %2898
  %2900 = load i32, ptr %221, align 4, !tbaa !9
  %2901 = sext i32 %2900 to i64
  %2902 = xor i64 %2901, %2899
  %2903 = trunc i64 %2902 to i32
  store i32 %2903, ptr %221, align 4, !tbaa !9
  store i32 0, ptr @g_1900, align 4, !tbaa !9
  br label %2904

2904:                                             ; preds = %2911, %2881
  %2905 = load i32, ptr @g_1900, align 4, !tbaa !9
  %2906 = icmp ult i32 %2905, 4
  br i1 %2906, label %2907, label %2914

2907:                                             ; preds = %2904
  %2908 = load i32, ptr @g_1900, align 4, !tbaa !9
  %2909 = zext i32 %2908 to i64
  %2910 = getelementptr inbounds nuw [4 x i16], ptr @g_369, i64 0, i64 %2909
  store volatile i16 22314, ptr %2910, align 2, !tbaa !24
  br label %2911

2911:                                             ; preds = %2907
  %2912 = load i32, ptr @g_1900, align 4, !tbaa !9
  %2913 = add i32 %2912, 1
  store i32 %2913, ptr @g_1900, align 4, !tbaa !9
  br label %2904, !llvm.loop !214

2914:                                             ; preds = %2904
  store i8 0, ptr @g_1733, align 1, !tbaa !16
  br label %2915

2915:                                             ; preds = %2990, %2914
  %2916 = load i8, ptr @g_1733, align 1, !tbaa !16
  %2917 = zext i8 %2916 to i32
  %2918 = icmp sle i32 %2917, 0
  br i1 %2918, label %2919, label %2995

2919:                                             ; preds = %2915
  call void @llvm.lifetime.start.p0(ptr %306) #6
  call void @llvm.lifetime.start.p0(ptr %307) #6
  call void @llvm.lifetime.start.p0(ptr %308) #6
  %2920 = load i8, ptr %7, align 4, !tbaa !16
  %2921 = sext i8 %2920 to i32
  %2922 = getelementptr inbounds [8 x [3 x [6 x i8]]], ptr %302, i64 0, i64 2
  %2923 = getelementptr inbounds [3 x [6 x i8]], ptr %2922, i64 0, i64 0
  %2924 = getelementptr inbounds [6 x i8], ptr %2923, i64 0, i64 5
  %2925 = load i8, ptr %2924, align 1, !tbaa !16
  %2926 = zext i8 %2925 to i32
  %2927 = icmp ne i32 %2926, 0
  br i1 %2927, label %2941, label %2928

2928:                                             ; preds = %2919
  %2929 = getelementptr inbounds [8 x [3 x [6 x i8]]], ptr %302, i64 0, i64 2
  %2930 = getelementptr inbounds [3 x [6 x i8]], ptr %2929, i64 0, i64 0
  %2931 = getelementptr inbounds [6 x i8], ptr %2930, i64 0, i64 5
  %2932 = load i8, ptr %2931, align 1, !tbaa !16
  %2933 = zext i8 %2932 to i32
  %2934 = load ptr, ptr %215, align 8, !tbaa !48
  store i32 %2933, ptr %2934, align 4, !tbaa !9
  %2935 = trunc i32 %2933 to i8
  %2936 = load i64, ptr %9, align 8, !tbaa !17
  %2937 = trunc i64 %2936 to i8
  %2938 = call zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext %2935, i8 noundef zeroext %2937)
  %2939 = zext i8 %2938 to i32
  %2940 = icmp ne i32 %2939, 0
  br label %2941

2941:                                             ; preds = %2928, %2919
  %2942 = phi i1 [ true, %2919 ], [ %2940, %2928 ]
  %2943 = zext i1 %2942 to i32
  %2944 = icmp eq i32 %2921, %2943
  br i1 %2944, label %2948, label %2945

2945:                                             ; preds = %2941
  %2946 = load i32, ptr %10, align 4, !tbaa !9
  %2947 = icmp ne i32 %2946, 0
  br label %2948

2948:                                             ; preds = %2945, %2941
  %2949 = phi i1 [ true, %2941 ], [ %2947, %2945 ]
  %2950 = zext i1 %2949 to i32
  %2951 = trunc i32 %2950 to i16
  %2952 = load i8, ptr %7, align 4, !tbaa !16
  %2953 = sext i8 %2952 to i32
  %2954 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %2951, i32 noundef %2953)
  %2955 = zext i16 %2954 to i32
  %2956 = icmp ne i32 %2955, 0
  br i1 %2956, label %2957, label %2958

2957:                                             ; preds = %2948
  br label %2958

2958:                                             ; preds = %2957, %2948
  %2959 = phi i1 [ false, %2948 ], [ true, %2957 ]
  %2960 = zext i1 %2959 to i32
  %2961 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %2960, ptr %2961, align 4, !tbaa !9
  %2962 = getelementptr inbounds [4 x [7 x [4 x i64]]], ptr %293, i64 0, i64 1
  %2963 = getelementptr inbounds [7 x [4 x i64]], ptr %2962, i64 0, i64 5
  %2964 = getelementptr inbounds [4 x i64], ptr %2963, i64 0, i64 3
  %2965 = load i64, ptr %2964, align 8, !tbaa !17
  %2966 = add i64 %2965, 1
  store i64 %2966, ptr %2964, align 8, !tbaa !17
  %2967 = load i64, ptr %9, align 8, !tbaa !17
  %2968 = icmp ne i64 %2967, 0
  br i1 %2968, label %2969, label %2970

2969:                                             ; preds = %2958
  store i32 133, ptr %104, align 4
  br label %2987

2970:                                             ; preds = %2958
  %2971 = load i64, ptr %9, align 8, !tbaa !17
  %2972 = icmp ne i64 %2971, 0
  br i1 %2972, label %2974, label %2973

2973:                                             ; preds = %2970
  br label %2974

2974:                                             ; preds = %2973, %2970
  %2975 = phi i1 [ true, %2970 ], [ true, %2973 ]
  %2976 = zext i1 %2975 to i32
  %2977 = load i32, ptr %11, align 4, !tbaa !9
  %2978 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %2979 = load i8, ptr %2978, align 1, !tbaa !16
  %2980 = sext i8 %2979 to i64
  %2981 = or i64 %2980, -6
  %2982 = trunc i64 %2981 to i8
  store i8 %2982, ptr %2978, align 1, !tbaa !16
  %2983 = sext i8 %2982 to i32
  %2984 = xor i32 %2983, -1
  %2985 = trunc i32 %2984 to i16
  %2986 = getelementptr inbounds [10 x i16], ptr %36, i64 0, i64 8
  store i16 %2985, ptr %2986, align 16, !tbaa !24
  store i32 0, ptr %104, align 4
  br label %2987

2987:                                             ; preds = %2974, %2969
  call void @llvm.lifetime.end.p0(ptr %308) #6
  call void @llvm.lifetime.end.p0(ptr %307) #6
  call void @llvm.lifetime.end.p0(ptr %306) #6
  %2988 = load i32, ptr %104, align 4
  switch i32 %2988, label %3249 [
    i32 0, label %2989
    i32 133, label %2995
  ]

2989:                                             ; preds = %2987
  br label %2990

2990:                                             ; preds = %2989
  %2991 = load i8, ptr @g_1733, align 1, !tbaa !16
  %2992 = zext i8 %2991 to i32
  %2993 = add nsw i32 %2992, 1
  %2994 = trunc i32 %2993 to i8
  store i8 %2994, ptr @g_1733, align 1, !tbaa !16
  br label %2915, !llvm.loop !215

2995:                                             ; preds = %2987, %2915
  call void @llvm.lifetime.end.p0(ptr %305) #6
  call void @llvm.lifetime.end.p0(ptr %304) #6
  call void @llvm.lifetime.end.p0(ptr %303) #6
  call void @llvm.lifetime.end.p0(ptr %302) #6
  br label %2996

2996:                                             ; preds = %2995
  %2997 = load i32, ptr %224, align 4, !tbaa !9
  %2998 = add nsw i32 %2997, 1
  store i32 %2998, ptr %224, align 4, !tbaa !9
  br label %2865, !llvm.loop !216

2999:                                             ; preds = %2865
  %3000 = load i32, ptr %11, align 4, !tbaa !9
  store i32 %3000, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %3001

3001:                                             ; preds = %2999, %2856
  call void @llvm.lifetime.end.p0(ptr %296) #6
  call void @llvm.lifetime.end.p0(ptr %295) #6
  call void @llvm.lifetime.end.p0(ptr %294) #6
  call void @llvm.lifetime.end.p0(ptr %293) #6
  call void @llvm.lifetime.end.p0(ptr %292) #6
  call void @llvm.lifetime.end.p0(ptr %291) #6
  call void @llvm.lifetime.end.p0(ptr %290) #6
  call void @llvm.lifetime.end.p0(ptr %289) #6
  call void @llvm.lifetime.end.p0(ptr %288) #6
  call void @llvm.lifetime.end.p0(ptr %287) #6
  br label %3072

3002:                                             ; No predecessors!
  %3003 = load i16, ptr %25, align 2, !tbaa !24
  %3004 = zext i16 %3003 to i32
  %3005 = add nsw i32 %3004, 1
  %3006 = trunc i32 %3005 to i16
  store i16 %3006, ptr %25, align 2, !tbaa !24
  br label %2733, !llvm.loop !217

3007:                                             ; preds = %2733
  store i32 0, ptr @g_80, align 4, !tbaa !9
  br label %3008

3008:                                             ; preds = %3023, %3007
  %3009 = load i32, ptr @g_80, align 4, !tbaa !9
  %3010 = icmp ule i32 %3009, 4
  br i1 %3010, label %3011, label %3026

3011:                                             ; preds = %3008
  call void @llvm.lifetime.start.p0(ptr %309) #6
  call void @llvm.lifetime.start.p0(ptr %310) #6
  store i32 0, ptr %310, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %311) #6
  store i32 1435034360, ptr %311, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %312) #6
  store i32 268767905, ptr %312, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %313) #6
  store i32 -5, ptr %313, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %314) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %314, ptr align 16 @__const.func_22.l_1964, i64 40, i1 false)
  call void @llvm.lifetime.start.p0(ptr %315) #6
  store ptr @g_1146, ptr %315, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %316) #6
  store i32 0, ptr %316, align 4, !tbaa !9
  br label %3012

3012:                                             ; preds = %3019, %3011
  %3013 = load i32, ptr %316, align 4, !tbaa !9
  %3014 = icmp slt i32 %3013, 3
  br i1 %3014, label %3015, label %3022

3015:                                             ; preds = %3012
  %3016 = load i32, ptr %316, align 4, !tbaa !9
  %3017 = sext i32 %3016 to i64
  %3018 = getelementptr inbounds [3 x i64], ptr %309, i64 0, i64 %3017
  store i64 -2591449019048085396, ptr %3018, align 8, !tbaa !17
  br label %3019

3019:                                             ; preds = %3015
  %3020 = load i32, ptr %316, align 4, !tbaa !9
  %3021 = add nsw i32 %3020, 1
  store i32 %3021, ptr %316, align 4, !tbaa !9
  br label %3012, !llvm.loop !218

3022:                                             ; preds = %3012
  call void @llvm.lifetime.end.p0(ptr %316) #6
  call void @llvm.lifetime.end.p0(ptr %315) #6
  call void @llvm.lifetime.end.p0(ptr %314) #6
  call void @llvm.lifetime.end.p0(ptr %313) #6
  call void @llvm.lifetime.end.p0(ptr %312) #6
  call void @llvm.lifetime.end.p0(ptr %311) #6
  call void @llvm.lifetime.end.p0(ptr %310) #6
  call void @llvm.lifetime.end.p0(ptr %309) #6
  br label %3023

3023:                                             ; preds = %3022
  %3024 = load i32, ptr @g_80, align 4, !tbaa !9
  %3025 = add i32 %3024, 1
  store i32 %3025, ptr @g_80, align 4, !tbaa !9
  br label %3008, !llvm.loop !219

3026:                                             ; preds = %3008
  store i64 0, ptr %27, align 8, !tbaa !17
  br label %3027

3027:                                             ; preds = %3068, %3026
  %3028 = load i64, ptr %27, align 8, !tbaa !17
  %3029 = icmp sle i64 %3028, 5
  br i1 %3029, label %3030, label %3071

3030:                                             ; preds = %3027
  call void @llvm.lifetime.start.p0(ptr %317) #6
  store i32 1, ptr %317, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %318) #6
  %3031 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext -102, i32 noundef 1)
  %3032 = sext i8 %3031 to i16
  store i16 %3032, ptr %40, align 2, !tbaa !24
  %3033 = icmp ne ptr null, %20
  %3034 = zext i1 %3033 to i32
  %3035 = load volatile ptr, ptr @g_759, align 8, !tbaa !60
  %3036 = load ptr, ptr %3035, align 8, !tbaa !95
  %3037 = icmp ne ptr %3036, null
  %3038 = zext i1 %3037 to i32
  %3039 = icmp eq i32 %3034, %3038
  %3040 = zext i1 %3039 to i32
  %3041 = load ptr, ptr @g_1394, align 8, !tbaa !14
  %3042 = load i8, ptr %3041, align 1, !tbaa !16
  %3043 = sext i8 %3042 to i32
  %3044 = call signext i8 @safe_rshift_func_int8_t_s_s(i8 noundef signext 1, i32 noundef %3043)
  %3045 = sext i8 %3044 to i32
  %3046 = load i32, ptr %317, align 4, !tbaa !9
  %3047 = icmp sge i32 %3045, %3046
  %3048 = zext i1 %3047 to i32
  %3049 = load ptr, ptr %215, align 8, !tbaa !48
  %3050 = load i32, ptr %3049, align 4, !tbaa !9
  %3051 = and i32 %3048, %3050
  %3052 = load i32, ptr %317, align 4, !tbaa !9
  %3053 = xor i32 %3051, %3052
  %3054 = sext i32 %3053 to i64
  %3055 = icmp slt i64 %3054, 81
  %3056 = zext i1 %3055 to i32
  %3057 = trunc i32 %3056 to i8
  %3058 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %3057, i32 noundef 1)
  %3059 = zext i8 %3058 to i64
  %3060 = and i64 %3059, 3393270729
  %3061 = load ptr, ptr %232, align 8, !tbaa !95
  %3062 = load ptr, ptr %3061, align 8, !tbaa !58
  %3063 = load ptr, ptr %3062, align 8, !tbaa !48
  %3064 = load i32, ptr %3063, align 4, !tbaa !9
  %3065 = zext i32 %3064 to i64
  %3066 = xor i64 %3065, %3060
  %3067 = trunc i64 %3066 to i32
  store i32 %3067, ptr %3063, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %318) #6
  call void @llvm.lifetime.end.p0(ptr %317) #6
  br label %3068

3068:                                             ; preds = %3030
  %3069 = load i64, ptr %27, align 8, !tbaa !17
  %3070 = add nsw i64 %3069, 1
  store i64 %3070, ptr %27, align 8, !tbaa !17
  br label %3027, !llvm.loop !220

3071:                                             ; preds = %3027
  store i32 0, ptr %104, align 4
  br label %3072

3072:                                             ; preds = %3071, %3001, %2724
  call void @llvm.lifetime.end.p0(ptr %236) #6
  call void @llvm.lifetime.end.p0(ptr %235) #6
  call void @llvm.lifetime.end.p0(ptr %234) #6
  call void @llvm.lifetime.end.p0(ptr %233) #6
  call void @llvm.lifetime.end.p0(ptr %232) #6
  call void @llvm.lifetime.end.p0(ptr %231) #6
  call void @llvm.lifetime.end.p0(ptr %230) #6
  call void @llvm.lifetime.end.p0(ptr %229) #6
  call void @llvm.lifetime.end.p0(ptr %228) #6
  call void @llvm.lifetime.end.p0(ptr %227) #6
  call void @llvm.lifetime.end.p0(ptr %226) #6
  call void @llvm.lifetime.end.p0(ptr %225) #6
  call void @llvm.lifetime.end.p0(ptr %224) #6
  call void @llvm.lifetime.end.p0(ptr %223) #6
  call void @llvm.lifetime.end.p0(ptr %222) #6
  call void @llvm.lifetime.end.p0(ptr %221) #6
  call void @llvm.lifetime.end.p0(ptr %220) #6
  call void @llvm.lifetime.end.p0(ptr %219) #6
  %3073 = load i32, ptr %104, align 4
  switch i32 %3073, label %3238 [
    i32 0, label %3074
  ]

3074:                                             ; preds = %3072
  br label %3075

3075:                                             ; preds = %3074
  %3076 = load i32, ptr %13, align 4, !tbaa !9
  %3077 = sub nsw i32 %3076, 1
  store i32 %3077, ptr %13, align 4, !tbaa !9
  br label %1980, !llvm.loop !221

3078:                                             ; preds = %1980
  store i32 0, ptr @g_97, align 4, !tbaa !9
  br label %3079

3079:                                             ; preds = %3234, %3078
  %3080 = load i32, ptr @g_97, align 4, !tbaa !9
  %3081 = icmp ule i32 %3080, 2
  br i1 %3081, label %3082, label %3237

3082:                                             ; preds = %3079
  call void @llvm.lifetime.start.p0(ptr %319) #6
  store i16 7800, ptr %319, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %320) #6
  store i32 -1, ptr %320, align 4, !tbaa !9
  %3083 = load i16, ptr %319, align 2, !tbaa !24
  %3084 = add i16 %3083, 1
  store i16 %3084, ptr %319, align 2, !tbaa !24
  store i8 0, ptr %7, align 4, !tbaa !16
  br label %3085

3085:                                             ; preds = %3225, %3082
  %3086 = load i8, ptr %7, align 4, !tbaa !16
  %3087 = sext i8 %3086 to i32
  %3088 = icmp sle i32 %3087, 2
  br i1 %3088, label %3089, label %3230

3089:                                             ; preds = %3085
  call void @llvm.lifetime.start.p0(ptr %321) #6
  store i64 -3481990513323076877, ptr %321, align 8, !tbaa !17
  store i8 0, ptr %32, align 4, !tbaa !16
  br label %3090

3090:                                             ; preds = %3143, %3089
  %3091 = load i8, ptr %32, align 4, !tbaa !16
  %3092 = sext i8 %3091 to i32
  %3093 = icmp sle i32 %3092, 2
  br i1 %3093, label %3094, label %3148

3094:                                             ; preds = %3090
  store i8 0, ptr @g_1498, align 1, !tbaa !16
  br label %3095

3095:                                             ; preds = %3137, %3094
  %3096 = load i8, ptr @g_1498, align 1, !tbaa !16
  %3097 = sext i8 %3096 to i32
  %3098 = icmp sle i32 %3097, 2
  br i1 %3098, label %3099, label %3142

3099:                                             ; preds = %3095
  call void @llvm.lifetime.start.p0(ptr %322) #6
  call void @llvm.lifetime.start.p0(ptr %323) #6
  call void @llvm.lifetime.start.p0(ptr %324) #6
  %3100 = load i32, ptr %320, align 4, !tbaa !9
  %3101 = sext i32 %3100 to i64
  %3102 = or i64 %3101, 4061368943
  %3103 = trunc i64 %3102 to i32
  store i32 %3103, ptr %320, align 4, !tbaa !9
  %3104 = load ptr, ptr %215, align 8, !tbaa !48
  store i32 %3103, ptr %3104, align 4, !tbaa !9
  %3105 = load i32, ptr @g_80, align 4, !tbaa !9
  %3106 = icmp ne i32 %3105, 0
  br i1 %3106, label %3107, label %3108

3107:                                             ; preds = %3099
  store i32 72, ptr %104, align 4
  br label %3134

3108:                                             ; preds = %3099
  %3109 = load ptr, ptr %41, align 8, !tbaa !48
  %3110 = load ptr, ptr @g_760, align 8, !tbaa !95
  %3111 = load volatile ptr, ptr %3110, align 8, !tbaa !58
  store ptr %3109, ptr %3111, align 8, !tbaa !48
  %3112 = load i8, ptr %7, align 4, !tbaa !16
  %3113 = sext i8 %3112 to i64
  %3114 = getelementptr inbounds [3 x [3 x [9 x i32]]], ptr @g_997, i64 0, i64 %3113
  %3115 = load i32, ptr @g_97, align 4, !tbaa !9
  %3116 = zext i32 %3115 to i64
  %3117 = getelementptr inbounds nuw [3 x [9 x i32]], ptr %3114, i64 0, i64 %3116
  %3118 = load i32, ptr @g_97, align 4, !tbaa !9
  %3119 = add i32 %3118, 4
  %3120 = zext i32 %3119 to i64
  %3121 = getelementptr inbounds nuw [9 x i32], ptr %3117, i64 0, i64 %3120
  %3122 = load i32, ptr %3121, align 4, !tbaa !9
  %3123 = load i32, ptr @g_97, align 4, !tbaa !9
  %3124 = zext i32 %3123 to i64
  %3125 = getelementptr inbounds nuw [3 x [3 x [9 x i32]]], ptr @g_997, i64 0, i64 %3124
  %3126 = load i32, ptr @g_97, align 4, !tbaa !9
  %3127 = zext i32 %3126 to i64
  %3128 = getelementptr inbounds nuw [3 x [9 x i32]], ptr %3125, i64 0, i64 %3127
  %3129 = load i8, ptr %32, align 4, !tbaa !16
  %3130 = sext i8 %3129 to i32
  %3131 = add nsw i32 %3130, 6
  %3132 = sext i32 %3131 to i64
  %3133 = getelementptr inbounds [9 x i32], ptr %3128, i64 0, i64 %3132
  store i32 %3122, ptr %3133, align 4, !tbaa !9
  store i32 0, ptr %104, align 4
  br label %3134

3134:                                             ; preds = %3108, %3107
  call void @llvm.lifetime.end.p0(ptr %324) #6
  call void @llvm.lifetime.end.p0(ptr %323) #6
  call void @llvm.lifetime.end.p0(ptr %322) #6
  %3135 = load i32, ptr %104, align 4
  switch i32 %3135, label %3222 [
    i32 0, label %3136
  ]

3136:                                             ; preds = %3134
  br label %3137

3137:                                             ; preds = %3136
  %3138 = load i8, ptr @g_1498, align 1, !tbaa !16
  %3139 = sext i8 %3138 to i32
  %3140 = add nsw i32 %3139, 1
  %3141 = trunc i32 %3140 to i8
  store i8 %3141, ptr @g_1498, align 1, !tbaa !16
  br label %3095, !llvm.loop !222

3142:                                             ; preds = %3095
  br label %3143

3143:                                             ; preds = %3142
  %3144 = load i8, ptr %32, align 4, !tbaa !16
  %3145 = sext i8 %3144 to i32
  %3146 = add nsw i32 %3145, 1
  %3147 = trunc i32 %3146 to i8
  store i8 %3147, ptr %32, align 4, !tbaa !16
  br label %3090, !llvm.loop !223

3148:                                             ; preds = %3090
  store i16 2, ptr %23, align 2, !tbaa !24
  br label %3149

3149:                                             ; preds = %3216, %3148
  %3150 = load i16, ptr %23, align 2, !tbaa !24
  %3151 = sext i16 %3150 to i32
  %3152 = icmp sge i32 %3151, 0
  br i1 %3152, label %3153, label %3221

3153:                                             ; preds = %3149
  call void @llvm.lifetime.start.p0(ptr %325) #6
  call void @llvm.lifetime.start.p0(ptr %326) #6
  store i32 0, ptr %326, align 4, !tbaa !9
  br label %3154

3154:                                             ; preds = %3164, %3153
  %3155 = load i32, ptr %326, align 4, !tbaa !9
  %3156 = icmp slt i32 %3155, 1
  br i1 %3156, label %3157, label %3167

3157:                                             ; preds = %3154
  %3158 = getelementptr inbounds [6 x [9 x [2 x i32]]], ptr %17, i64 0, i64 4
  %3159 = getelementptr inbounds [9 x [2 x i32]], ptr %3158, i64 0, i64 5
  %3160 = getelementptr inbounds [2 x i32], ptr %3159, i64 0, i64 1
  %3161 = load i32, ptr %326, align 4, !tbaa !9
  %3162 = sext i32 %3161 to i64
  %3163 = getelementptr inbounds [1 x ptr], ptr %325, i64 0, i64 %3162
  store ptr %3160, ptr %3163, align 8, !tbaa !48
  br label %3164

3164:                                             ; preds = %3157
  %3165 = load i32, ptr %326, align 4, !tbaa !9
  %3166 = add nsw i32 %3165, 1
  store i32 %3166, ptr %326, align 4, !tbaa !9
  br label %3154, !llvm.loop !224

3167:                                             ; preds = %3154
  store i16 0, ptr %24, align 2, !tbaa !24
  br label %3168

3168:                                             ; preds = %3191, %3167
  %3169 = load i16, ptr %24, align 2, !tbaa !24
  %3170 = zext i16 %3169 to i32
  %3171 = icmp sle i32 %3170, 2
  br i1 %3171, label %3172, label %3196

3172:                                             ; preds = %3168
  call void @llvm.lifetime.start.p0(ptr %327) #6
  call void @llvm.lifetime.start.p0(ptr %328) #6
  call void @llvm.lifetime.start.p0(ptr %329) #6
  %3173 = load i16, ptr %23, align 2, !tbaa !24
  %3174 = sext i16 %3173 to i64
  %3175 = getelementptr inbounds [3 x [3 x [9 x i32]]], ptr @g_997, i64 0, i64 %3174
  %3176 = load i16, ptr %24, align 2, !tbaa !24
  %3177 = zext i16 %3176 to i64
  %3178 = getelementptr inbounds nuw [3 x [9 x i32]], ptr %3175, i64 0, i64 %3177
  %3179 = load i16, ptr %23, align 2, !tbaa !24
  %3180 = sext i16 %3179 to i32
  %3181 = add nsw i32 %3180, 1
  %3182 = sext i32 %3181 to i64
  %3183 = getelementptr inbounds [9 x i32], ptr %3178, i64 0, i64 %3182
  %3184 = load i32, ptr %3183, align 4, !tbaa !9
  %3185 = icmp ne i32 %3184, 0
  br i1 %3185, label %3186, label %3187

3186:                                             ; preds = %3172
  store i32 163, ptr %104, align 4
  br label %3188

3187:                                             ; preds = %3172
  store i32 0, ptr %104, align 4
  br label %3188

3188:                                             ; preds = %3187, %3186
  call void @llvm.lifetime.end.p0(ptr %329) #6
  call void @llvm.lifetime.end.p0(ptr %328) #6
  call void @llvm.lifetime.end.p0(ptr %327) #6
  %3189 = load i32, ptr %104, align 4
  switch i32 %3189, label %3249 [
    i32 0, label %3190
    i32 163, label %3196
  ]

3190:                                             ; preds = %3188
  br label %3191

3191:                                             ; preds = %3190
  %3192 = load i16, ptr %24, align 2, !tbaa !24
  %3193 = zext i16 %3192 to i32
  %3194 = add nsw i32 %3193, 1
  %3195 = trunc i32 %3194 to i16
  store i16 %3195, ptr %24, align 2, !tbaa !24
  br label %3168, !llvm.loop !225

3196:                                             ; preds = %3188, %3168
  %3197 = getelementptr inbounds [1 x ptr], ptr %325, i64 0, i64 0
  %3198 = load ptr, ptr %3197, align 8, !tbaa !48
  %3199 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr %3198, ptr %3199, align 8, !tbaa !48
  store i8 0, ptr @g_51, align 4, !tbaa !16
  br label %3200

3200:                                             ; preds = %3207, %3196
  %3201 = load i8, ptr @g_51, align 4, !tbaa !16
  %3202 = sext i8 %3201 to i32
  %3203 = icmp sle i32 %3202, 2
  br i1 %3203, label %3204, label %3212

3204:                                             ; preds = %3200
  %3205 = load i64, ptr %321, align 8, !tbaa !17
  %3206 = trunc i64 %3205 to i32
  store i32 %3206, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %3213

3207:                                             ; No predecessors!
  %3208 = load i8, ptr @g_51, align 4, !tbaa !16
  %3209 = sext i8 %3208 to i32
  %3210 = add nsw i32 %3209, 1
  %3211 = trunc i32 %3210 to i8
  store i8 %3211, ptr @g_51, align 4, !tbaa !16
  br label %3200, !llvm.loop !226

3212:                                             ; preds = %3200
  store i32 0, ptr %104, align 4
  br label %3213

3213:                                             ; preds = %3212, %3204
  call void @llvm.lifetime.end.p0(ptr %326) #6
  call void @llvm.lifetime.end.p0(ptr %325) #6
  %3214 = load i32, ptr %104, align 4
  switch i32 %3214, label %3222 [
    i32 0, label %3215
  ]

3215:                                             ; preds = %3213
  br label %3216

3216:                                             ; preds = %3215
  %3217 = load i16, ptr %23, align 2, !tbaa !24
  %3218 = sext i16 %3217 to i32
  %3219 = sub nsw i32 %3218, 1
  %3220 = trunc i32 %3219 to i16
  store i16 %3220, ptr %23, align 2, !tbaa !24
  br label %3149, !llvm.loop !227

3221:                                             ; preds = %3149
  store i32 0, ptr %104, align 4
  br label %3222

3222:                                             ; preds = %3221, %3213, %3134
  call void @llvm.lifetime.end.p0(ptr %321) #6
  %3223 = load i32, ptr %104, align 4
  switch i32 %3223, label %3231 [
    i32 0, label %3224
  ]

3224:                                             ; preds = %3222
  br label %3225

3225:                                             ; preds = %3224
  %3226 = load i8, ptr %7, align 4, !tbaa !16
  %3227 = sext i8 %3226 to i32
  %3228 = add nsw i32 %3227, 1
  %3229 = trunc i32 %3228 to i8
  store i8 %3229, ptr %7, align 4, !tbaa !16
  br label %3085, !llvm.loop !228

3230:                                             ; preds = %3085
  store i32 0, ptr %104, align 4
  br label %3231

3231:                                             ; preds = %3230, %3222
  call void @llvm.lifetime.end.p0(ptr %320) #6
  call void @llvm.lifetime.end.p0(ptr %319) #6
  %3232 = load i32, ptr %104, align 4
  switch i32 %3232, label %3238 [
    i32 0, label %3233
    i32 72, label %1979
  ]

3233:                                             ; preds = %3231
  br label %3234

3234:                                             ; preds = %3233
  %3235 = load i32, ptr @g_97, align 4, !tbaa !9
  %3236 = add i32 %3235, 1
  store i32 %3236, ptr @g_97, align 4, !tbaa !9
  br label %3079, !llvm.loop !229

3237:                                             ; preds = %3079
  store i32 0, ptr %104, align 4
  br label %3238

3238:                                             ; preds = %3237, %3231, %3072
  call void @llvm.lifetime.end.p0(ptr %218) #6
  call void @llvm.lifetime.end.p0(ptr %217) #6
  call void @llvm.lifetime.end.p0(ptr %216) #6
  call void @llvm.lifetime.end.p0(ptr %215) #6
  call void @llvm.lifetime.end.p0(ptr %214) #6
  %3239 = load i32, ptr %104, align 4
  switch i32 %3239, label %3247 [
    i32 0, label %3240
    i32 71, label %1961
  ]

3240:                                             ; preds = %3238
  br label %3244

3241:                                             ; preds = %1967
  call void @llvm.lifetime.start.p0(ptr %330) #6
  store i64 6, ptr %330, align 8, !tbaa !17
  %3242 = load i64, ptr %330, align 8, !tbaa !17
  %3243 = trunc i64 %3242 to i32
  store i32 %3243, ptr %6, align 4
  store i32 1, ptr %104, align 4
  call void @llvm.lifetime.end.p0(ptr %330) #6
  br label %3247

3244:                                             ; preds = %3240
  %3245 = load i64, ptr %9, align 8, !tbaa !17
  %3246 = trunc i64 %3245 to i32
  store i32 %3246, ptr %6, align 4
  store i32 1, ptr %104, align 4
  br label %3247

3247:                                             ; preds = %3244, %3241, %3238, %1825
  call void @llvm.lifetime.end.p0(ptr %44) #6
  call void @llvm.lifetime.end.p0(ptr %43) #6
  call void @llvm.lifetime.end.p0(ptr %42) #6
  call void @llvm.lifetime.end.p0(ptr %41) #6
  call void @llvm.lifetime.end.p0(ptr %40) #6
  call void @llvm.lifetime.end.p0(ptr %39) #6
  call void @llvm.lifetime.end.p0(ptr %38) #6
  call void @llvm.lifetime.end.p0(ptr %37) #6
  call void @llvm.lifetime.end.p0(ptr %36) #6
  call void @llvm.lifetime.end.p0(ptr %35) #6
  call void @llvm.lifetime.end.p0(ptr %34) #6
  call void @llvm.lifetime.end.p0(ptr %33) #6
  call void @llvm.lifetime.end.p0(ptr %32) #6
  call void @llvm.lifetime.end.p0(ptr %31) #6
  call void @llvm.lifetime.end.p0(ptr %30) #6
  call void @llvm.lifetime.end.p0(ptr %29) #6
  call void @llvm.lifetime.end.p0(ptr %28) #6
  call void @llvm.lifetime.end.p0(ptr %27) #6
  call void @llvm.lifetime.end.p0(ptr %26) #6
  call void @llvm.lifetime.end.p0(ptr %25) #6
  call void @llvm.lifetime.end.p0(ptr %24) #6
  call void @llvm.lifetime.end.p0(ptr %23) #6
  call void @llvm.lifetime.end.p0(ptr %22) #6
  call void @llvm.lifetime.end.p0(ptr %21) #6
  call void @llvm.lifetime.end.p0(ptr %20) #6
  call void @llvm.lifetime.end.p0(ptr %19) #6
  call void @llvm.lifetime.end.p0(ptr %18) #6
  call void @llvm.lifetime.end.p0(ptr %17) #6
  call void @llvm.lifetime.end.p0(ptr %16) #6
  call void @llvm.lifetime.end.p0(ptr %15) #6
  call void @llvm.lifetime.end.p0(ptr %14) #6
  call void @llvm.lifetime.end.p0(ptr %13) #6
  call void @llvm.lifetime.end.p0(ptr %12) #6
  %3248 = load i32, ptr %6, align 4
  ret i32 %3248

3249:                                             ; preds = %3188, %2987, %2679, %2154, %2147
  unreachable
}

; Function Attrs: inlinehint nounwind sspstrong uwtable
define internal i32 @func_33(i32 noundef %0) #4 {
  %2 = alloca %union.U0, align 4
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca ptr, align 8
  %12 = alloca ptr, align 8
  %13 = alloca [3 x [9 x [9 x ptr]]], align 16
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %4) #6
  store i64 0, ptr %4, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %5) #6
  store ptr null, ptr %5, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %6) #6
  store ptr @g_38, ptr %6, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %7) #6
  store ptr @g_38, ptr %7, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %8) #6
  store i32 -1100486780, ptr %8, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %9) #6
  store ptr @g_38, ptr %9, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %10) #6
  store ptr %8, ptr %10, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %11) #6
  store ptr null, ptr %11, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %12) #6
  store ptr @g_38, ptr %12, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %13) #6
  store ptr %8, ptr %13, align 8, !tbaa !48
  %17 = getelementptr inbounds ptr, ptr %13, i64 1
  store ptr @g_38, ptr %17, align 8, !tbaa !48
  %18 = getelementptr inbounds ptr, ptr %13, i64 2
  store ptr @g_38, ptr %18, align 8, !tbaa !48
  %19 = getelementptr inbounds ptr, ptr %13, i64 3
  store ptr @g_38, ptr %19, align 8, !tbaa !48
  %20 = getelementptr inbounds ptr, ptr %13, i64 4
  store ptr null, ptr %20, align 8, !tbaa !48
  %21 = getelementptr inbounds ptr, ptr %13, i64 5
  store ptr @g_38, ptr %21, align 8, !tbaa !48
  %22 = getelementptr inbounds ptr, ptr %13, i64 6
  store ptr @g_38, ptr %22, align 8, !tbaa !48
  %23 = getelementptr inbounds ptr, ptr %13, i64 7
  store ptr @g_38, ptr %23, align 8, !tbaa !48
  %24 = getelementptr inbounds ptr, ptr %13, i64 8
  store ptr @g_38, ptr %24, align 8, !tbaa !48
  %25 = getelementptr inbounds [9 x ptr], ptr %13, i64 1
  store ptr @g_38, ptr %25, align 8, !tbaa !48
  %26 = getelementptr inbounds ptr, ptr %25, i64 1
  store ptr @g_38, ptr %26, align 8, !tbaa !48
  %27 = getelementptr inbounds ptr, ptr %25, i64 2
  store ptr %8, ptr %27, align 8, !tbaa !48
  %28 = getelementptr inbounds ptr, ptr %25, i64 3
  store ptr %8, ptr %28, align 8, !tbaa !48
  %29 = getelementptr inbounds ptr, ptr %25, i64 4
  store ptr %8, ptr %29, align 8, !tbaa !48
  %30 = getelementptr inbounds ptr, ptr %25, i64 5
  store ptr %8, ptr %30, align 8, !tbaa !48
  %31 = getelementptr inbounds ptr, ptr %25, i64 6
  store ptr @g_38, ptr %31, align 8, !tbaa !48
  %32 = getelementptr inbounds ptr, ptr %25, i64 7
  store ptr @g_38, ptr %32, align 8, !tbaa !48
  %33 = getelementptr inbounds ptr, ptr %25, i64 8
  store ptr @g_38, ptr %33, align 8, !tbaa !48
  %34 = getelementptr inbounds [9 x ptr], ptr %13, i64 2
  store ptr %8, ptr %34, align 8, !tbaa !48
  %35 = getelementptr inbounds ptr, ptr %34, i64 1
  store ptr @g_38, ptr %35, align 8, !tbaa !48
  %36 = getelementptr inbounds ptr, ptr %34, i64 2
  store ptr @g_38, ptr %36, align 8, !tbaa !48
  %37 = getelementptr inbounds ptr, ptr %34, i64 3
  store ptr @g_38, ptr %37, align 8, !tbaa !48
  %38 = getelementptr inbounds ptr, ptr %34, i64 4
  store ptr %8, ptr %38, align 8, !tbaa !48
  %39 = getelementptr inbounds ptr, ptr %34, i64 5
  store ptr %8, ptr %39, align 8, !tbaa !48
  %40 = getelementptr inbounds ptr, ptr %34, i64 6
  store ptr %8, ptr %40, align 8, !tbaa !48
  %41 = getelementptr inbounds ptr, ptr %34, i64 7
  store ptr @g_38, ptr %41, align 8, !tbaa !48
  %42 = getelementptr inbounds ptr, ptr %34, i64 8
  store ptr @g_38, ptr %42, align 8, !tbaa !48
  %43 = getelementptr inbounds [9 x ptr], ptr %13, i64 3
  store ptr null, ptr %43, align 8, !tbaa !48
  %44 = getelementptr inbounds ptr, ptr %43, i64 1
  store ptr @g_38, ptr %44, align 8, !tbaa !48
  %45 = getelementptr inbounds ptr, ptr %43, i64 2
  store ptr %8, ptr %45, align 8, !tbaa !48
  %46 = getelementptr inbounds ptr, ptr %43, i64 3
  store ptr %8, ptr %46, align 8, !tbaa !48
  %47 = getelementptr inbounds ptr, ptr %43, i64 4
  store ptr null, ptr %47, align 8, !tbaa !48
  %48 = getelementptr inbounds ptr, ptr %43, i64 5
  store ptr %8, ptr %48, align 8, !tbaa !48
  %49 = getelementptr inbounds ptr, ptr %43, i64 6
  store ptr %8, ptr %49, align 8, !tbaa !48
  %50 = getelementptr inbounds ptr, ptr %43, i64 7
  store ptr @g_38, ptr %50, align 8, !tbaa !48
  %51 = getelementptr inbounds ptr, ptr %43, i64 8
  store ptr null, ptr %51, align 8, !tbaa !48
  %52 = getelementptr inbounds [9 x ptr], ptr %13, i64 4
  store ptr %8, ptr %52, align 8, !tbaa !48
  %53 = getelementptr inbounds ptr, ptr %52, i64 1
  store ptr @g_38, ptr %53, align 8, !tbaa !48
  %54 = getelementptr inbounds ptr, ptr %52, i64 2
  store ptr null, ptr %54, align 8, !tbaa !48
  %55 = getelementptr inbounds ptr, ptr %52, i64 3
  store ptr %8, ptr %55, align 8, !tbaa !48
  %56 = getelementptr inbounds ptr, ptr %52, i64 4
  store ptr @g_38, ptr %56, align 8, !tbaa !48
  %57 = getelementptr inbounds ptr, ptr %52, i64 5
  store ptr %8, ptr %57, align 8, !tbaa !48
  %58 = getelementptr inbounds ptr, ptr %52, i64 6
  store ptr @g_38, ptr %58, align 8, !tbaa !48
  %59 = getelementptr inbounds ptr, ptr %52, i64 7
  store ptr %8, ptr %59, align 8, !tbaa !48
  %60 = getelementptr inbounds ptr, ptr %52, i64 8
  store ptr @g_38, ptr %60, align 8, !tbaa !48
  %61 = getelementptr inbounds [9 x ptr], ptr %13, i64 5
  store ptr %8, ptr %61, align 8, !tbaa !48
  %62 = getelementptr inbounds ptr, ptr %61, i64 1
  store ptr null, ptr %62, align 8, !tbaa !48
  %63 = getelementptr inbounds ptr, ptr %61, i64 2
  store ptr %8, ptr %63, align 8, !tbaa !48
  %64 = getelementptr inbounds ptr, ptr %61, i64 3
  store ptr @g_38, ptr %64, align 8, !tbaa !48
  %65 = getelementptr inbounds ptr, ptr %61, i64 4
  store ptr null, ptr %65, align 8, !tbaa !48
  %66 = getelementptr inbounds ptr, ptr %61, i64 5
  store ptr @g_38, ptr %66, align 8, !tbaa !48
  %67 = getelementptr inbounds ptr, ptr %61, i64 6
  store ptr %8, ptr %67, align 8, !tbaa !48
  %68 = getelementptr inbounds ptr, ptr %61, i64 7
  store ptr %8, ptr %68, align 8, !tbaa !48
  %69 = getelementptr inbounds ptr, ptr %61, i64 8
  store ptr @g_38, ptr %69, align 8, !tbaa !48
  %70 = getelementptr inbounds [9 x ptr], ptr %13, i64 6
  store ptr @g_38, ptr %70, align 8, !tbaa !48
  %71 = getelementptr inbounds ptr, ptr %70, i64 1
  store ptr @g_38, ptr %71, align 8, !tbaa !48
  %72 = getelementptr inbounds ptr, ptr %70, i64 2
  store ptr @g_38, ptr %72, align 8, !tbaa !48
  %73 = getelementptr inbounds ptr, ptr %70, i64 3
  store ptr @g_38, ptr %73, align 8, !tbaa !48
  %74 = getelementptr inbounds ptr, ptr %70, i64 4
  store ptr null, ptr %74, align 8, !tbaa !48
  %75 = getelementptr inbounds ptr, ptr %70, i64 5
  store ptr @g_38, ptr %75, align 8, !tbaa !48
  %76 = getelementptr inbounds ptr, ptr %70, i64 6
  store ptr @g_38, ptr %76, align 8, !tbaa !48
  %77 = getelementptr inbounds ptr, ptr %70, i64 7
  store ptr @g_38, ptr %77, align 8, !tbaa !48
  %78 = getelementptr inbounds ptr, ptr %70, i64 8
  store ptr %8, ptr %78, align 8, !tbaa !48
  %79 = getelementptr inbounds [9 x ptr], ptr %13, i64 7
  store ptr %8, ptr %79, align 8, !tbaa !48
  %80 = getelementptr inbounds ptr, ptr %79, i64 1
  store ptr @g_38, ptr %80, align 8, !tbaa !48
  %81 = getelementptr inbounds ptr, ptr %79, i64 2
  store ptr null, ptr %81, align 8, !tbaa !48
  %82 = getelementptr inbounds ptr, ptr %79, i64 3
  store ptr %8, ptr %82, align 8, !tbaa !48
  %83 = getelementptr inbounds ptr, ptr %79, i64 4
  store ptr null, ptr %83, align 8, !tbaa !48
  %84 = getelementptr inbounds ptr, ptr %79, i64 5
  store ptr %8, ptr %84, align 8, !tbaa !48
  %85 = getelementptr inbounds ptr, ptr %79, i64 6
  store ptr null, ptr %85, align 8, !tbaa !48
  %86 = getelementptr inbounds ptr, ptr %79, i64 7
  store ptr @g_38, ptr %86, align 8, !tbaa !48
  %87 = getelementptr inbounds ptr, ptr %79, i64 8
  store ptr @g_38, ptr %87, align 8, !tbaa !48
  %88 = getelementptr inbounds [9 x ptr], ptr %13, i64 8
  store ptr %8, ptr %88, align 8, !tbaa !48
  %89 = getelementptr inbounds ptr, ptr %88, i64 1
  store ptr %8, ptr %89, align 8, !tbaa !48
  %90 = getelementptr inbounds ptr, ptr %88, i64 2
  store ptr %8, ptr %90, align 8, !tbaa !48
  %91 = getelementptr inbounds ptr, ptr %88, i64 3
  store ptr %8, ptr %91, align 8, !tbaa !48
  %92 = getelementptr inbounds ptr, ptr %88, i64 4
  store ptr @g_38, ptr %92, align 8, !tbaa !48
  %93 = getelementptr inbounds ptr, ptr %88, i64 5
  store ptr @g_38, ptr %93, align 8, !tbaa !48
  %94 = getelementptr inbounds ptr, ptr %88, i64 6
  store ptr @g_38, ptr %94, align 8, !tbaa !48
  %95 = getelementptr inbounds ptr, ptr %88, i64 7
  store ptr %8, ptr %95, align 8, !tbaa !48
  %96 = getelementptr inbounds ptr, ptr %88, i64 8
  store ptr %8, ptr %96, align 8, !tbaa !48
  %97 = getelementptr inbounds [9 x [9 x ptr]], ptr %13, i64 1
  store ptr %8, ptr %97, align 8, !tbaa !48
  %98 = getelementptr inbounds ptr, ptr %97, i64 1
  store ptr @g_38, ptr %98, align 8, !tbaa !48
  %99 = getelementptr inbounds ptr, ptr %97, i64 2
  store ptr %8, ptr %99, align 8, !tbaa !48
  %100 = getelementptr inbounds ptr, ptr %97, i64 3
  store ptr %8, ptr %100, align 8, !tbaa !48
  %101 = getelementptr inbounds ptr, ptr %97, i64 4
  store ptr %8, ptr %101, align 8, !tbaa !48
  %102 = getelementptr inbounds ptr, ptr %97, i64 5
  store ptr @g_38, ptr %102, align 8, !tbaa !48
  %103 = getelementptr inbounds ptr, ptr %97, i64 6
  store ptr %8, ptr %103, align 8, !tbaa !48
  %104 = getelementptr inbounds ptr, ptr %97, i64 7
  store ptr %8, ptr %104, align 8, !tbaa !48
  %105 = getelementptr inbounds ptr, ptr %97, i64 8
  store ptr @g_38, ptr %105, align 8, !tbaa !48
  %106 = getelementptr inbounds [9 x ptr], ptr %97, i64 1
  store ptr %8, ptr %106, align 8, !tbaa !48
  %107 = getelementptr inbounds ptr, ptr %106, i64 1
  store ptr null, ptr %107, align 8, !tbaa !48
  %108 = getelementptr inbounds ptr, ptr %106, i64 2
  store ptr @g_38, ptr %108, align 8, !tbaa !48
  %109 = getelementptr inbounds ptr, ptr %106, i64 3
  store ptr %8, ptr %109, align 8, !tbaa !48
  %110 = getelementptr inbounds ptr, ptr %106, i64 4
  store ptr %8, ptr %110, align 8, !tbaa !48
  %111 = getelementptr inbounds ptr, ptr %106, i64 5
  store ptr %8, ptr %111, align 8, !tbaa !48
  %112 = getelementptr inbounds ptr, ptr %106, i64 6
  store ptr %8, ptr %112, align 8, !tbaa !48
  %113 = getelementptr inbounds ptr, ptr %106, i64 7
  store ptr %8, ptr %113, align 8, !tbaa !48
  %114 = getelementptr inbounds ptr, ptr %106, i64 8
  store ptr @g_38, ptr %114, align 8, !tbaa !48
  %115 = getelementptr inbounds [9 x ptr], ptr %97, i64 2
  store ptr null, ptr %115, align 8, !tbaa !48
  %116 = getelementptr inbounds ptr, ptr %115, i64 1
  store ptr %8, ptr %116, align 8, !tbaa !48
  %117 = getelementptr inbounds ptr, ptr %115, i64 2
  store ptr null, ptr %117, align 8, !tbaa !48
  %118 = getelementptr inbounds ptr, ptr %115, i64 3
  store ptr %8, ptr %118, align 8, !tbaa !48
  %119 = getelementptr inbounds ptr, ptr %115, i64 4
  store ptr null, ptr %119, align 8, !tbaa !48
  %120 = getelementptr inbounds ptr, ptr %115, i64 5
  store ptr @g_38, ptr %120, align 8, !tbaa !48
  %121 = getelementptr inbounds ptr, ptr %115, i64 6
  store ptr %8, ptr %121, align 8, !tbaa !48
  %122 = getelementptr inbounds ptr, ptr %115, i64 7
  store ptr %8, ptr %122, align 8, !tbaa !48
  %123 = getelementptr inbounds ptr, ptr %115, i64 8
  store ptr %8, ptr %123, align 8, !tbaa !48
  %124 = getelementptr inbounds [9 x ptr], ptr %97, i64 3
  store ptr @g_38, ptr %124, align 8, !tbaa !48
  %125 = getelementptr inbounds ptr, ptr %124, i64 1
  store ptr @g_38, ptr %125, align 8, !tbaa !48
  %126 = getelementptr inbounds ptr, ptr %124, i64 2
  store ptr @g_38, ptr %126, align 8, !tbaa !48
  %127 = getelementptr inbounds ptr, ptr %124, i64 3
  store ptr null, ptr %127, align 8, !tbaa !48
  %128 = getelementptr inbounds ptr, ptr %124, i64 4
  store ptr @g_38, ptr %128, align 8, !tbaa !48
  %129 = getelementptr inbounds ptr, ptr %124, i64 5
  store ptr @g_38, ptr %129, align 8, !tbaa !48
  %130 = getelementptr inbounds ptr, ptr %124, i64 6
  store ptr @g_38, ptr %130, align 8, !tbaa !48
  %131 = getelementptr inbounds ptr, ptr %124, i64 7
  store ptr %8, ptr %131, align 8, !tbaa !48
  %132 = getelementptr inbounds ptr, ptr %124, i64 8
  store ptr @g_38, ptr %132, align 8, !tbaa !48
  %133 = getelementptr inbounds [9 x ptr], ptr %97, i64 4
  store ptr %8, ptr %133, align 8, !tbaa !48
  %134 = getelementptr inbounds ptr, ptr %133, i64 1
  store ptr @g_38, ptr %134, align 8, !tbaa !48
  %135 = getelementptr inbounds ptr, ptr %133, i64 2
  store ptr null, ptr %135, align 8, !tbaa !48
  %136 = getelementptr inbounds ptr, ptr %133, i64 3
  store ptr @g_38, ptr %136, align 8, !tbaa !48
  %137 = getelementptr inbounds ptr, ptr %133, i64 4
  store ptr %8, ptr %137, align 8, !tbaa !48
  %138 = getelementptr inbounds ptr, ptr %133, i64 5
  store ptr null, ptr %138, align 8, !tbaa !48
  %139 = getelementptr inbounds ptr, ptr %133, i64 6
  store ptr %8, ptr %139, align 8, !tbaa !48
  %140 = getelementptr inbounds ptr, ptr %133, i64 7
  store ptr @g_38, ptr %140, align 8, !tbaa !48
  %141 = getelementptr inbounds ptr, ptr %133, i64 8
  store ptr null, ptr %141, align 8, !tbaa !48
  %142 = getelementptr inbounds [9 x ptr], ptr %97, i64 5
  store ptr @g_38, ptr %142, align 8, !tbaa !48
  %143 = getelementptr inbounds ptr, ptr %142, i64 1
  store ptr %8, ptr %143, align 8, !tbaa !48
  %144 = getelementptr inbounds ptr, ptr %142, i64 2
  store ptr @g_38, ptr %144, align 8, !tbaa !48
  %145 = getelementptr inbounds ptr, ptr %142, i64 3
  store ptr %8, ptr %145, align 8, !tbaa !48
  %146 = getelementptr inbounds ptr, ptr %142, i64 4
  store ptr %8, ptr %146, align 8, !tbaa !48
  %147 = getelementptr inbounds ptr, ptr %142, i64 5
  store ptr %8, ptr %147, align 8, !tbaa !48
  %148 = getelementptr inbounds ptr, ptr %142, i64 6
  store ptr @g_38, ptr %148, align 8, !tbaa !48
  %149 = getelementptr inbounds ptr, ptr %142, i64 7
  store ptr @g_38, ptr %149, align 8, !tbaa !48
  %150 = getelementptr inbounds ptr, ptr %142, i64 8
  store ptr %8, ptr %150, align 8, !tbaa !48
  %151 = getelementptr inbounds [9 x ptr], ptr %97, i64 6
  store ptr @g_38, ptr %151, align 8, !tbaa !48
  %152 = getelementptr inbounds ptr, ptr %151, i64 1
  store ptr @g_38, ptr %152, align 8, !tbaa !48
  %153 = getelementptr inbounds ptr, ptr %151, i64 2
  store ptr @g_38, ptr %153, align 8, !tbaa !48
  %154 = getelementptr inbounds ptr, ptr %151, i64 3
  store ptr @g_38, ptr %154, align 8, !tbaa !48
  %155 = getelementptr inbounds ptr, ptr %151, i64 4
  store ptr @g_38, ptr %155, align 8, !tbaa !48
  %156 = getelementptr inbounds ptr, ptr %151, i64 5
  store ptr @g_38, ptr %156, align 8, !tbaa !48
  %157 = getelementptr inbounds ptr, ptr %151, i64 6
  store ptr %8, ptr %157, align 8, !tbaa !48
  %158 = getelementptr inbounds ptr, ptr %151, i64 7
  store ptr %8, ptr %158, align 8, !tbaa !48
  %159 = getelementptr inbounds ptr, ptr %151, i64 8
  store ptr null, ptr %159, align 8, !tbaa !48
  %160 = getelementptr inbounds [9 x ptr], ptr %97, i64 7
  store ptr %8, ptr %160, align 8, !tbaa !48
  %161 = getelementptr inbounds ptr, ptr %160, i64 1
  store ptr null, ptr %161, align 8, !tbaa !48
  %162 = getelementptr inbounds ptr, ptr %160, i64 2
  store ptr %8, ptr %162, align 8, !tbaa !48
  %163 = getelementptr inbounds ptr, ptr %160, i64 3
  store ptr %8, ptr %163, align 8, !tbaa !48
  %164 = getelementptr inbounds ptr, ptr %160, i64 4
  store ptr %8, ptr %164, align 8, !tbaa !48
  %165 = getelementptr inbounds ptr, ptr %160, i64 5
  store ptr %8, ptr %165, align 8, !tbaa !48
  %166 = getelementptr inbounds ptr, ptr %160, i64 6
  store ptr %8, ptr %166, align 8, !tbaa !48
  %167 = getelementptr inbounds ptr, ptr %160, i64 7
  store ptr %8, ptr %167, align 8, !tbaa !48
  %168 = getelementptr inbounds ptr, ptr %160, i64 8
  store ptr %8, ptr %168, align 8, !tbaa !48
  %169 = getelementptr inbounds [9 x ptr], ptr %97, i64 8
  store ptr @g_38, ptr %169, align 8, !tbaa !48
  %170 = getelementptr inbounds ptr, ptr %169, i64 1
  store ptr @g_38, ptr %170, align 8, !tbaa !48
  %171 = getelementptr inbounds ptr, ptr %169, i64 2
  store ptr @g_38, ptr %171, align 8, !tbaa !48
  %172 = getelementptr inbounds ptr, ptr %169, i64 3
  store ptr null, ptr %172, align 8, !tbaa !48
  %173 = getelementptr inbounds ptr, ptr %169, i64 4
  store ptr %8, ptr %173, align 8, !tbaa !48
  %174 = getelementptr inbounds ptr, ptr %169, i64 5
  store ptr @g_38, ptr %174, align 8, !tbaa !48
  %175 = getelementptr inbounds ptr, ptr %169, i64 6
  store ptr %8, ptr %175, align 8, !tbaa !48
  %176 = getelementptr inbounds ptr, ptr %169, i64 7
  store ptr @g_38, ptr %176, align 8, !tbaa !48
  %177 = getelementptr inbounds ptr, ptr %169, i64 8
  store ptr %8, ptr %177, align 8, !tbaa !48
  %178 = getelementptr inbounds [9 x [9 x ptr]], ptr %13, i64 2
  store ptr @g_38, ptr %178, align 8, !tbaa !48
  %179 = getelementptr inbounds ptr, ptr %178, i64 1
  store ptr @g_38, ptr %179, align 8, !tbaa !48
  %180 = getelementptr inbounds ptr, ptr %178, i64 2
  store ptr @g_38, ptr %180, align 8, !tbaa !48
  %181 = getelementptr inbounds ptr, ptr %178, i64 3
  store ptr @g_38, ptr %181, align 8, !tbaa !48
  %182 = getelementptr inbounds ptr, ptr %178, i64 4
  store ptr %8, ptr %182, align 8, !tbaa !48
  %183 = getelementptr inbounds ptr, ptr %178, i64 5
  store ptr %8, ptr %183, align 8, !tbaa !48
  %184 = getelementptr inbounds ptr, ptr %178, i64 6
  store ptr @g_38, ptr %184, align 8, !tbaa !48
  %185 = getelementptr inbounds ptr, ptr %178, i64 7
  store ptr @g_38, ptr %185, align 8, !tbaa !48
  %186 = getelementptr inbounds ptr, ptr %178, i64 8
  store ptr %8, ptr %186, align 8, !tbaa !48
  %187 = getelementptr inbounds [9 x ptr], ptr %178, i64 1
  store ptr @g_38, ptr %187, align 8, !tbaa !48
  %188 = getelementptr inbounds ptr, ptr %187, i64 1
  store ptr %8, ptr %188, align 8, !tbaa !48
  %189 = getelementptr inbounds ptr, ptr %187, i64 2
  store ptr null, ptr %189, align 8, !tbaa !48
  %190 = getelementptr inbounds ptr, ptr %187, i64 3
  store ptr @g_38, ptr %190, align 8, !tbaa !48
  %191 = getelementptr inbounds ptr, ptr %187, i64 4
  store ptr null, ptr %191, align 8, !tbaa !48
  %192 = getelementptr inbounds ptr, ptr %187, i64 5
  store ptr null, ptr %192, align 8, !tbaa !48
  %193 = getelementptr inbounds ptr, ptr %187, i64 6
  store ptr null, ptr %193, align 8, !tbaa !48
  %194 = getelementptr inbounds ptr, ptr %187, i64 7
  store ptr %8, ptr %194, align 8, !tbaa !48
  %195 = getelementptr inbounds ptr, ptr %187, i64 8
  store ptr @g_38, ptr %195, align 8, !tbaa !48
  %196 = getelementptr inbounds [9 x ptr], ptr %178, i64 2
  store ptr %8, ptr %196, align 8, !tbaa !48
  %197 = getelementptr inbounds ptr, ptr %196, i64 1
  store ptr @g_38, ptr %197, align 8, !tbaa !48
  %198 = getelementptr inbounds ptr, ptr %196, i64 2
  store ptr @g_38, ptr %198, align 8, !tbaa !48
  %199 = getelementptr inbounds ptr, ptr %196, i64 3
  store ptr @g_38, ptr %199, align 8, !tbaa !48
  %200 = getelementptr inbounds ptr, ptr %196, i64 4
  store ptr %8, ptr %200, align 8, !tbaa !48
  %201 = getelementptr inbounds ptr, ptr %196, i64 5
  store ptr @g_38, ptr %201, align 8, !tbaa !48
  %202 = getelementptr inbounds ptr, ptr %196, i64 6
  store ptr @g_38, ptr %202, align 8, !tbaa !48
  %203 = getelementptr inbounds ptr, ptr %196, i64 7
  store ptr %8, ptr %203, align 8, !tbaa !48
  %204 = getelementptr inbounds ptr, ptr %196, i64 8
  store ptr @g_38, ptr %204, align 8, !tbaa !48
  %205 = getelementptr inbounds [9 x ptr], ptr %178, i64 3
  store ptr null, ptr %205, align 8, !tbaa !48
  %206 = getelementptr inbounds ptr, ptr %205, i64 1
  store ptr @g_38, ptr %206, align 8, !tbaa !48
  %207 = getelementptr inbounds ptr, ptr %205, i64 2
  store ptr null, ptr %207, align 8, !tbaa !48
  %208 = getelementptr inbounds ptr, ptr %205, i64 3
  store ptr @g_38, ptr %208, align 8, !tbaa !48
  %209 = getelementptr inbounds ptr, ptr %205, i64 4
  store ptr %8, ptr %209, align 8, !tbaa !48
  %210 = getelementptr inbounds ptr, ptr %205, i64 5
  store ptr @g_38, ptr %210, align 8, !tbaa !48
  %211 = getelementptr inbounds ptr, ptr %205, i64 6
  store ptr %8, ptr %211, align 8, !tbaa !48
  %212 = getelementptr inbounds ptr, ptr %205, i64 7
  store ptr %8, ptr %212, align 8, !tbaa !48
  %213 = getelementptr inbounds ptr, ptr %205, i64 8
  store ptr %8, ptr %213, align 8, !tbaa !48
  %214 = getelementptr inbounds [9 x ptr], ptr %178, i64 4
  store ptr @g_38, ptr %214, align 8, !tbaa !48
  %215 = getelementptr inbounds ptr, ptr %214, i64 1
  store ptr %8, ptr %215, align 8, !tbaa !48
  %216 = getelementptr inbounds ptr, ptr %214, i64 2
  store ptr %8, ptr %216, align 8, !tbaa !48
  %217 = getelementptr inbounds ptr, ptr %214, i64 3
  store ptr @g_38, ptr %217, align 8, !tbaa !48
  %218 = getelementptr inbounds ptr, ptr %214, i64 4
  store ptr %8, ptr %218, align 8, !tbaa !48
  %219 = getelementptr inbounds ptr, ptr %214, i64 5
  store ptr %8, ptr %219, align 8, !tbaa !48
  %220 = getelementptr inbounds ptr, ptr %214, i64 6
  store ptr @g_38, ptr %220, align 8, !tbaa !48
  %221 = getelementptr inbounds ptr, ptr %214, i64 7
  store ptr @g_38, ptr %221, align 8, !tbaa !48
  %222 = getelementptr inbounds ptr, ptr %214, i64 8
  store ptr %8, ptr %222, align 8, !tbaa !48
  %223 = getelementptr inbounds [9 x ptr], ptr %178, i64 5
  store ptr %8, ptr %223, align 8, !tbaa !48
  %224 = getelementptr inbounds ptr, ptr %223, i64 1
  store ptr @g_38, ptr %224, align 8, !tbaa !48
  %225 = getelementptr inbounds ptr, ptr %223, i64 2
  store ptr null, ptr %225, align 8, !tbaa !48
  %226 = getelementptr inbounds ptr, ptr %223, i64 3
  store ptr @g_38, ptr %226, align 8, !tbaa !48
  %227 = getelementptr inbounds ptr, ptr %223, i64 4
  store ptr @g_38, ptr %227, align 8, !tbaa !48
  %228 = getelementptr inbounds ptr, ptr %223, i64 5
  store ptr @g_38, ptr %228, align 8, !tbaa !48
  %229 = getelementptr inbounds ptr, ptr %223, i64 6
  store ptr @g_38, ptr %229, align 8, !tbaa !48
  %230 = getelementptr inbounds ptr, ptr %223, i64 7
  store ptr @g_38, ptr %230, align 8, !tbaa !48
  %231 = getelementptr inbounds ptr, ptr %223, i64 8
  store ptr null, ptr %231, align 8, !tbaa !48
  %232 = getelementptr inbounds [9 x ptr], ptr %178, i64 6
  store ptr @g_38, ptr %232, align 8, !tbaa !48
  %233 = getelementptr inbounds ptr, ptr %232, i64 1
  store ptr @g_38, ptr %233, align 8, !tbaa !48
  %234 = getelementptr inbounds ptr, ptr %232, i64 2
  store ptr %8, ptr %234, align 8, !tbaa !48
  %235 = getelementptr inbounds ptr, ptr %232, i64 3
  store ptr @g_38, ptr %235, align 8, !tbaa !48
  %236 = getelementptr inbounds ptr, ptr %232, i64 4
  store ptr %8, ptr %236, align 8, !tbaa !48
  %237 = getelementptr inbounds ptr, ptr %232, i64 5
  store ptr @g_38, ptr %237, align 8, !tbaa !48
  %238 = getelementptr inbounds ptr, ptr %232, i64 6
  store ptr %8, ptr %238, align 8, !tbaa !48
  %239 = getelementptr inbounds ptr, ptr %232, i64 7
  store ptr %8, ptr %239, align 8, !tbaa !48
  %240 = getelementptr inbounds ptr, ptr %232, i64 8
  store ptr %8, ptr %240, align 8, !tbaa !48
  %241 = getelementptr inbounds [9 x ptr], ptr %178, i64 7
  store ptr %8, ptr %241, align 8, !tbaa !48
  %242 = getelementptr inbounds ptr, ptr %241, i64 1
  store ptr null, ptr %242, align 8, !tbaa !48
  %243 = getelementptr inbounds ptr, ptr %241, i64 2
  store ptr @g_38, ptr %243, align 8, !tbaa !48
  %244 = getelementptr inbounds ptr, ptr %241, i64 3
  store ptr @g_38, ptr %244, align 8, !tbaa !48
  %245 = getelementptr inbounds ptr, ptr %241, i64 4
  store ptr %8, ptr %245, align 8, !tbaa !48
  %246 = getelementptr inbounds ptr, ptr %241, i64 5
  store ptr %8, ptr %246, align 8, !tbaa !48
  %247 = getelementptr inbounds ptr, ptr %241, i64 6
  store ptr @g_38, ptr %247, align 8, !tbaa !48
  %248 = getelementptr inbounds ptr, ptr %241, i64 7
  store ptr %8, ptr %248, align 8, !tbaa !48
  %249 = getelementptr inbounds ptr, ptr %241, i64 8
  store ptr %8, ptr %249, align 8, !tbaa !48
  %250 = getelementptr inbounds [9 x ptr], ptr %178, i64 8
  store ptr %8, ptr %250, align 8, !tbaa !48
  %251 = getelementptr inbounds ptr, ptr %250, i64 1
  store ptr %8, ptr %251, align 8, !tbaa !48
  %252 = getelementptr inbounds ptr, ptr %250, i64 2
  store ptr %8, ptr %252, align 8, !tbaa !48
  %253 = getelementptr inbounds ptr, ptr %250, i64 3
  store ptr @g_38, ptr %253, align 8, !tbaa !48
  %254 = getelementptr inbounds ptr, ptr %250, i64 4
  store ptr @g_38, ptr %254, align 8, !tbaa !48
  %255 = getelementptr inbounds ptr, ptr %250, i64 5
  store ptr @g_38, ptr %255, align 8, !tbaa !48
  %256 = getelementptr inbounds ptr, ptr %250, i64 6
  store ptr @g_38, ptr %256, align 8, !tbaa !48
  %257 = getelementptr inbounds ptr, ptr %250, i64 7
  store ptr %8, ptr %257, align 8, !tbaa !48
  %258 = getelementptr inbounds ptr, ptr %250, i64 8
  store ptr %8, ptr %258, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %14) #6
  call void @llvm.lifetime.start.p0(ptr %15) #6
  call void @llvm.lifetime.start.p0(ptr %16) #6
  %259 = load volatile i32, ptr @g_48, align 4, !tbaa !9
  %260 = add i32 %259, -1
  store volatile i32 %260, ptr @g_48, align 4, !tbaa !9
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 @g_51, i64 4, i1 false), !tbaa.struct !186
  call void @llvm.lifetime.end.p0(ptr %16) #6
  call void @llvm.lifetime.end.p0(ptr %15) #6
  call void @llvm.lifetime.end.p0(ptr %14) #6
  call void @llvm.lifetime.end.p0(ptr %13) #6
  call void @llvm.lifetime.end.p0(ptr %12) #6
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  call void @llvm.lifetime.end.p0(ptr %8) #6
  call void @llvm.lifetime.end.p0(ptr %7) #6
  call void @llvm.lifetime.end.p0(ptr %6) #6
  call void @llvm.lifetime.end.p0(ptr %5) #6
  call void @llvm.lifetime.end.p0(ptr %4) #6
  %261 = getelementptr inbounds nuw %union.U0, ptr %2, i32 0, i32 0
  %262 = load i32, ptr %261, align 4
  ret i32 %262
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %4, align 2, !tbaa !24
  %6 = zext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !24
  %10 = zext i16 %9 to i32
  br label %17

11:                                               ; preds = %2
  %12 = load i16, ptr %3, align 2, !tbaa !24
  %13 = zext i16 %12 to i32
  %14 = load i16, ptr %4, align 2, !tbaa !24
  %15 = zext i16 %14 to i32
  %16 = srem i32 %13, %15
  br label %17

17:                                               ; preds = %11, %8
  %18 = phi i32 [ %10, %8 ], [ %16, %11 ]
  %19 = trunc i32 %18 to i16
  ret i16 %19
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %4, align 2, !tbaa !24
  %6 = sext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !24
  %10 = sext i16 %9 to i32
  %11 = icmp eq i32 %10, -32768
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i16, ptr %4, align 2, !tbaa !24
  %14 = sext i16 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i16, ptr %3, align 2, !tbaa !24
  %18 = sext i16 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i16, ptr %3, align 2, !tbaa !24
  %21 = sext i16 %20 to i32
  %22 = load i16, ptr %4, align 2, !tbaa !24
  %23 = sext i16 %22 to i32
  %24 = sdiv i32 %21, %23
  br label %25

25:                                               ; preds = %19, %16
  %26 = phi i32 [ %18, %16 ], [ %24, %19 ]
  %27 = trunc i32 %26 to i16
  ret i16 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_mod_func_int64_t_s_s(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !17
  store i64 %1, ptr %4, align 8, !tbaa !17
  %5 = load i64, ptr %4, align 8, !tbaa !17
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %13, label %7

7:                                                ; preds = %2
  %8 = load i64, ptr %3, align 8, !tbaa !17
  %9 = icmp eq i64 %8, -9223372036854775808
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load i64, ptr %4, align 8, !tbaa !17
  %12 = icmp eq i64 %11, -1
  br i1 %12, label %13, label %15

13:                                               ; preds = %10, %2
  %14 = load i64, ptr %3, align 8, !tbaa !17
  br label %19

15:                                               ; preds = %10, %7
  %16 = load i64, ptr %3, align 8, !tbaa !17
  %17 = load i64, ptr %4, align 8, !tbaa !17
  %18 = srem i64 %16, %17
  br label %19

19:                                               ; preds = %15, %13
  %20 = phi i64 [ %14, %13 ], [ %18, %15 ]
  ret i64 %20
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i8, ptr %3, align 1, !tbaa !16
  %6 = sext i8 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %17, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp uge i32 %9, 32
  br i1 %10, label %17, label %11

11:                                               ; preds = %8
  %12 = load i8, ptr %3, align 1, !tbaa !16
  %13 = sext i8 %12 to i32
  %14 = load i32, ptr %4, align 4, !tbaa !9
  %15 = ashr i32 127, %14
  %16 = icmp sgt i32 %13, %15
  br i1 %16, label %17, label %20

17:                                               ; preds = %11, %8, %2
  %18 = load i8, ptr %3, align 1, !tbaa !16
  %19 = sext i8 %18 to i32
  br label %25

20:                                               ; preds = %11
  %21 = load i8, ptr %3, align 1, !tbaa !16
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
define internal zeroext i16 @safe_unary_minus_func_uint16_t_u(i16 noundef zeroext %0) #0 {
  %2 = alloca i16, align 2
  store i16 %0, ptr %2, align 2, !tbaa !24
  %3 = load i16, ptr %2, align 2, !tbaa !24
  %4 = zext i16 %3 to i32
  %5 = sub nsw i32 0, %4
  %6 = trunc i32 %5 to i16
  ret i16 %6
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %16, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sge i32 %8, 32
  br i1 %9, label %16, label %10

10:                                               ; preds = %7
  %11 = load i16, ptr %3, align 2, !tbaa !24
  %12 = zext i16 %11 to i32
  %13 = load i32, ptr %4, align 4, !tbaa !9
  %14 = ashr i32 65535, %13
  %15 = icmp sgt i32 %12, %14
  br i1 %15, label %16, label %19

16:                                               ; preds = %10, %7, %2
  %17 = load i16, ptr %3, align 2, !tbaa !24
  %18 = zext i16 %17 to i32
  br label %24

19:                                               ; preds = %10
  %20 = load i16, ptr %3, align 2, !tbaa !24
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
define internal signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %3, align 2, !tbaa !24
  %6 = sext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !24
  %8 = sext i16 %7 to i32
  %9 = mul nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_unary_minus_func_uint64_t_u(i64 noundef %0) #0 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !17
  %3 = load i64, ptr %2, align 8, !tbaa !17
  %4 = sub i64 0, %3
  ret i64 %4
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %0, i8 noundef signext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %4, align 1, !tbaa !16
  %6 = sext i8 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i8, ptr %3, align 1, !tbaa !16
  %10 = sext i8 %9 to i32
  %11 = icmp eq i32 %10, -128
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i8, ptr %4, align 1, !tbaa !16
  %14 = sext i8 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i8, ptr %3, align 1, !tbaa !16
  %18 = sext i8 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i8, ptr %3, align 1, !tbaa !16
  %21 = sext i8 %20 to i32
  %22 = load i8, ptr %4, align 1, !tbaa !16
  %23 = sext i8 %22 to i32
  %24 = srem i32 %21, %23
  br label %25

25:                                               ; preds = %19, %16
  %26 = phi i32 [ %18, %16 ], [ %24, %19 ]
  %27 = trunc i32 %26 to i8
  ret i8 %27
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !24
  %6 = sext i16 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %11, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp uge i32 %9, 32
  br i1 %10, label %11, label %14

11:                                               ; preds = %8, %2
  %12 = load i16, ptr %3, align 2, !tbaa !24
  %13 = sext i16 %12 to i32
  br label %19

14:                                               ; preds = %8
  %15 = load i16, ptr %3, align 2, !tbaa !24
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
define internal zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %10, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sge i32 %8, 32
  br i1 %9, label %10, label %13

10:                                               ; preds = %7, %2
  %11 = load i16, ptr %3, align 2, !tbaa !24
  %12 = zext i16 %11 to i32
  br label %18

13:                                               ; preds = %7
  %14 = load i16, ptr %3, align 2, !tbaa !24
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
define internal i64 @safe_mod_func_uint64_t_u_u(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !17
  store i64 %1, ptr %4, align 8, !tbaa !17
  %5 = load i64, ptr %4, align 8, !tbaa !17
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %7, label %9

7:                                                ; preds = %2
  %8 = load i64, ptr %3, align 8, !tbaa !17
  br label %13

9:                                                ; preds = %2
  %10 = load i64, ptr %3, align 8, !tbaa !17
  %11 = load i64, ptr %4, align 8, !tbaa !17
  %12 = urem i64 %10, %11
  br label %13

13:                                               ; preds = %9, %7
  %14 = phi i64 [ %8, %7 ], [ %12, %9 ]
  ret i64 %14
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_div_func_int64_t_s_s(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !17
  store i64 %1, ptr %4, align 8, !tbaa !17
  %5 = load i64, ptr %4, align 8, !tbaa !17
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %13, label %7

7:                                                ; preds = %2
  %8 = load i64, ptr %3, align 8, !tbaa !17
  %9 = icmp eq i64 %8, -9223372036854775808
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load i64, ptr %4, align 8, !tbaa !17
  %12 = icmp eq i64 %11, -1
  br i1 %12, label %13, label %15

13:                                               ; preds = %10, %2
  %14 = load i64, ptr %3, align 8, !tbaa !17
  br label %19

15:                                               ; preds = %10, %7
  %16 = load i64, ptr %3, align 8, !tbaa !17
  %17 = load i64, ptr %4, align 8, !tbaa !17
  %18 = sdiv i64 %16, %17
  br label %19

19:                                               ; preds = %15, %13
  %20 = phi i64 [ %14, %13 ], [ %18, %15 ]
  ret i64 %20
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %13, label %7

7:                                                ; preds = %2
  %8 = load i8, ptr %3, align 1, !tbaa !16
  %9 = zext i8 %8 to i32
  %10 = load i32, ptr %4, align 4, !tbaa !9
  %11 = ashr i32 255, %10
  %12 = icmp sgt i32 %9, %11
  br i1 %12, label %13, label %16

13:                                               ; preds = %7, %2
  %14 = load i8, ptr %3, align 1, !tbaa !16
  %15 = zext i8 %14 to i32
  br label %21

16:                                               ; preds = %7
  %17 = load i8, ptr %3, align 1, !tbaa !16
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
define internal zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %4, align 1, !tbaa !16
  %6 = zext i8 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i8, ptr %3, align 1, !tbaa !16
  %10 = zext i8 %9 to i32
  br label %17

11:                                               ; preds = %2
  %12 = load i8, ptr %3, align 1, !tbaa !16
  %13 = zext i8 %12 to i32
  %14 = load i8, ptr %4, align 1, !tbaa !16
  %15 = zext i8 %14 to i32
  %16 = srem i32 %13, %15
  br label %17

17:                                               ; preds = %11, %8
  %18 = phi i32 [ %10, %8 ], [ %16, %11 ]
  %19 = trunc i32 %18 to i8
  ret i8 %19
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %16, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sge i32 %8, 32
  br i1 %9, label %16, label %10

10:                                               ; preds = %7
  %11 = load i8, ptr %3, align 1, !tbaa !16
  %12 = zext i8 %11 to i32
  %13 = load i32, ptr %4, align 4, !tbaa !9
  %14 = ashr i32 255, %13
  %15 = icmp sgt i32 %12, %14
  br i1 %15, label %16, label %19

16:                                               ; preds = %10, %7, %2
  %17 = load i8, ptr %3, align 1, !tbaa !16
  %18 = zext i8 %17 to i32
  br label %24

19:                                               ; preds = %10
  %20 = load i8, ptr %3, align 1, !tbaa !16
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
define internal zeroext i8 @safe_unary_minus_func_uint8_t_u(i8 noundef zeroext %0) #0 {
  %2 = alloca i8, align 1
  store i8 %0, ptr %2, align 1, !tbaa !16
  %3 = load i8, ptr %2, align 1, !tbaa !16
  %4 = zext i8 %3 to i32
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
define internal i32 @safe_unary_minus_func_int32_t_s(i32 noundef %0) #0 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !9
  %3 = load i32, ptr %2, align 4, !tbaa !9
  %4 = icmp eq i32 %3, -2147483648
  br i1 %4, label %5, label %7

5:                                                ; preds = %1
  %6 = load i32, ptr %2, align 4, !tbaa !9
  br label %10

7:                                                ; preds = %1
  %8 = load i32, ptr %2, align 4, !tbaa !9
  %9 = sub nsw i32 0, %8
  br label %10

10:                                               ; preds = %7, %5
  %11 = phi i32 [ %6, %5 ], [ %9, %7 ]
  ret i32 %11
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_sub_func_uint64_t_u_u(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !17
  store i64 %1, ptr %4, align 8, !tbaa !17
  %5 = load i64, ptr %3, align 8, !tbaa !17
  %6 = load i64, ptr %4, align 8, !tbaa !17
  %7 = sub i64 %5, %6
  ret i64 %7
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @safe_div_func_int32_t_s_s(i32 noundef %0, i32 noundef %1) #0 {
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
  %18 = sdiv i32 %16, %17
  br label %19

19:                                               ; preds = %15, %13
  %20 = phi i32 [ %14, %13 ], [ %18, %15 ]
  ret i32 %20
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
define internal zeroext i16 @func_56(i64 noundef %0, ptr noundef %1, ptr noundef %2, ptr noundef %3, i64 noundef %4) #0 {
  %6 = alloca i16, align 2
  %7 = alloca i64, align 8
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca i64, align 8
  %12 = alloca i32, align 4
  %13 = alloca [4 x [1 x i32]], align 16
  %14 = alloca ptr, align 8
  %15 = alloca ptr, align 8
  %16 = alloca ptr, align 8
  %17 = alloca ptr, align 8
  %18 = alloca ptr, align 8
  %19 = alloca ptr, align 8
  %20 = alloca ptr, align 8
  %21 = alloca [8 x [8 x ptr]], align 16
  %22 = alloca ptr, align 8
  %23 = alloca ptr, align 8
  %24 = alloca ptr, align 8
  %25 = alloca ptr, align 8
  %26 = alloca [6 x ptr], align 16
  %27 = alloca [4 x [1 x i32]], align 16
  %28 = alloca ptr, align 8
  %29 = alloca ptr, align 8
  %30 = alloca i32, align 4
  %31 = alloca [8 x [1 x i16]], align 16
  %32 = alloca ptr, align 8
  %33 = alloca [4 x [1 x [5 x ptr]]], align 16
  %34 = alloca [4 x ptr], align 16
  %35 = alloca ptr, align 8
  %36 = alloca ptr, align 8
  %37 = alloca i32, align 4
  %38 = alloca i16, align 2
  %39 = alloca i32, align 4
  %40 = alloca i32, align 4
  %41 = alloca i32, align 4
  %42 = alloca [4 x [5 x i64]], align 16
  %43 = alloca [8 x [10 x [2 x i32]]], align 16
  %44 = alloca [1 x i8], align 1
  %45 = alloca i32, align 4
  %46 = alloca i32, align 4
  %47 = alloca i32, align 4
  %48 = alloca i32, align 4
  %49 = alloca ptr, align 8
  %50 = alloca ptr, align 8
  %51 = alloca ptr, align 8
  %52 = alloca ptr, align 8
  %53 = alloca [6 x ptr], align 16
  %54 = alloca i32, align 4
  %55 = alloca i32, align 4
  %56 = alloca ptr, align 8
  %57 = alloca ptr, align 8
  %58 = alloca ptr, align 8
  %59 = alloca ptr, align 8
  %60 = alloca ptr, align 8
  %61 = alloca [4 x [7 x [7 x i64]]], align 16
  %62 = alloca %union.U0, align 4
  %63 = alloca i32, align 4
  %64 = alloca [3 x [4 x i32]], align 16
  %65 = alloca i32, align 4
  %66 = alloca [3 x [3 x ptr]], align 16
  %67 = alloca i32, align 4
  %68 = alloca [4 x i32], align 16
  %69 = alloca i32, align 4
  %70 = alloca i64, align 8
  %71 = alloca [6 x i8], align 1
  %72 = alloca i32, align 4
  %73 = alloca i32, align 4
  %74 = alloca i32, align 4
  store i64 %0, ptr %7, align 8, !tbaa !17
  store ptr %1, ptr %8, align 8, !tbaa !48
  store ptr %2, ptr %9, align 8, !tbaa !48
  store ptr %3, ptr %10, align 8, !tbaa !48
  store i64 %4, ptr %11, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %12) #6
  store i32 -1892618925, ptr %12, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %13) #6
  call void @llvm.lifetime.start.p0(ptr %14) #6
  store ptr @g_122, ptr %14, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %15) #6
  store ptr @g_1048, ptr %15, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %16) #6
  store ptr %14, ptr %16, align 8, !tbaa !95
  call void @llvm.lifetime.start.p0(ptr %17) #6
  store ptr %16, ptr %17, align 8, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %18) #6
  store ptr @g_471, ptr %18, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %19) #6
  store ptr %18, ptr %19, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %20) #6
  store ptr @g_300, ptr %20, align 8, !tbaa !123
  call void @llvm.lifetime.start.p0(ptr %21) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %21, ptr align 16 @__const.func_56.l_1092, i64 512, i1 false)
  call void @llvm.lifetime.start.p0(ptr %22) #6
  %75 = getelementptr inbounds [8 x [8 x ptr]], ptr %21, i64 0, i64 0
  %76 = getelementptr inbounds [8 x ptr], ptr %75, i64 0, i64 0
  store ptr %76, ptr %22, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %23) #6
  store ptr %22, ptr %23, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %24) #6
  store ptr %23, ptr %24, align 8, !tbaa !66
  call void @llvm.lifetime.start.p0(ptr %25) #6
  store ptr %24, ptr %25, align 8, !tbaa !123
  call void @llvm.lifetime.start.p0(ptr %26) #6
  call void @llvm.lifetime.start.p0(ptr %27) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %27, ptr align 16 @__const.func_56.l_1168, i64 16, i1 false)
  call void @llvm.lifetime.start.p0(ptr %28) #6
  store ptr null, ptr %28, align 8, !tbaa !110
  call void @llvm.lifetime.start.p0(ptr %29) #6
  store ptr %28, ptr %29, align 8, !tbaa !88
  call void @llvm.lifetime.start.p0(ptr %30) #6
  store i32 0, ptr %30, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %31) #6
  call void @llvm.lifetime.start.p0(ptr %32) #6
  store ptr @g_465, ptr %32, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %33) #6
  call void @llvm.lifetime.start.p0(ptr %34) #6
  store ptr %30, ptr %34, align 8, !tbaa !48
  %77 = getelementptr inbounds ptr, ptr %34, i64 1
  store ptr %30, ptr %77, align 8, !tbaa !48
  %78 = getelementptr inbounds ptr, ptr %34, i64 2
  store ptr %30, ptr %78, align 8, !tbaa !48
  %79 = getelementptr inbounds ptr, ptr %34, i64 3
  store ptr %30, ptr %79, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %35) #6
  store ptr @g_51, ptr %35, align 8, !tbaa !110
  call void @llvm.lifetime.start.p0(ptr %36) #6
  store ptr null, ptr %36, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %37) #6
  store i32 308678987, ptr %37, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %38) #6
  store i16 -2, ptr %38, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %39) #6
  call void @llvm.lifetime.start.p0(ptr %40) #6
  call void @llvm.lifetime.start.p0(ptr %41) #6
  store i32 0, ptr %39, align 4, !tbaa !9
  br label %80

80:                                               ; preds = %98, %5
  %81 = load i32, ptr %39, align 4, !tbaa !9
  %82 = icmp slt i32 %81, 4
  br i1 %82, label %83, label %101

83:                                               ; preds = %80
  store i32 0, ptr %40, align 4, !tbaa !9
  br label %84

84:                                               ; preds = %94, %83
  %85 = load i32, ptr %40, align 4, !tbaa !9
  %86 = icmp slt i32 %85, 1
  br i1 %86, label %87, label %97

87:                                               ; preds = %84
  %88 = load i32, ptr %39, align 4, !tbaa !9
  %89 = sext i32 %88 to i64
  %90 = getelementptr inbounds [4 x [1 x i32]], ptr %13, i64 0, i64 %89
  %91 = load i32, ptr %40, align 4, !tbaa !9
  %92 = sext i32 %91 to i64
  %93 = getelementptr inbounds [1 x i32], ptr %90, i64 0, i64 %92
  store i32 -2, ptr %93, align 4, !tbaa !9
  br label %94

94:                                               ; preds = %87
  %95 = load i32, ptr %40, align 4, !tbaa !9
  %96 = add nsw i32 %95, 1
  store i32 %96, ptr %40, align 4, !tbaa !9
  br label %84, !llvm.loop !230

97:                                               ; preds = %84
  br label %98

98:                                               ; preds = %97
  %99 = load i32, ptr %39, align 4, !tbaa !9
  %100 = add nsw i32 %99, 1
  store i32 %100, ptr %39, align 4, !tbaa !9
  br label %80, !llvm.loop !231

101:                                              ; preds = %80
  store i32 0, ptr %39, align 4, !tbaa !9
  br label %102

102:                                              ; preds = %109, %101
  %103 = load i32, ptr %39, align 4, !tbaa !9
  %104 = icmp slt i32 %103, 6
  br i1 %104, label %105, label %112

105:                                              ; preds = %102
  %106 = load i32, ptr %39, align 4, !tbaa !9
  %107 = sext i32 %106 to i64
  %108 = getelementptr inbounds [6 x ptr], ptr %26, i64 0, i64 %107
  store ptr null, ptr %108, align 8, !tbaa !50
  br label %109

109:                                              ; preds = %105
  %110 = load i32, ptr %39, align 4, !tbaa !9
  %111 = add nsw i32 %110, 1
  store i32 %111, ptr %39, align 4, !tbaa !9
  br label %102, !llvm.loop !232

112:                                              ; preds = %102
  store i32 0, ptr %39, align 4, !tbaa !9
  br label %113

113:                                              ; preds = %131, %112
  %114 = load i32, ptr %39, align 4, !tbaa !9
  %115 = icmp slt i32 %114, 8
  br i1 %115, label %116, label %134

116:                                              ; preds = %113
  store i32 0, ptr %40, align 4, !tbaa !9
  br label %117

117:                                              ; preds = %127, %116
  %118 = load i32, ptr %40, align 4, !tbaa !9
  %119 = icmp slt i32 %118, 1
  br i1 %119, label %120, label %130

120:                                              ; preds = %117
  %121 = load i32, ptr %39, align 4, !tbaa !9
  %122 = sext i32 %121 to i64
  %123 = getelementptr inbounds [8 x [1 x i16]], ptr %31, i64 0, i64 %122
  %124 = load i32, ptr %40, align 4, !tbaa !9
  %125 = sext i32 %124 to i64
  %126 = getelementptr inbounds [1 x i16], ptr %123, i64 0, i64 %125
  store i16 1, ptr %126, align 2, !tbaa !24
  br label %127

127:                                              ; preds = %120
  %128 = load i32, ptr %40, align 4, !tbaa !9
  %129 = add nsw i32 %128, 1
  store i32 %129, ptr %40, align 4, !tbaa !9
  br label %117, !llvm.loop !233

130:                                              ; preds = %117
  br label %131

131:                                              ; preds = %130
  %132 = load i32, ptr %39, align 4, !tbaa !9
  %133 = add nsw i32 %132, 1
  store i32 %133, ptr %39, align 4, !tbaa !9
  br label %113, !llvm.loop !234

134:                                              ; preds = %113
  store i32 0, ptr %39, align 4, !tbaa !9
  br label %135

135:                                              ; preds = %164, %134
  %136 = load i32, ptr %39, align 4, !tbaa !9
  %137 = icmp slt i32 %136, 4
  br i1 %137, label %138, label %167

138:                                              ; preds = %135
  store i32 0, ptr %40, align 4, !tbaa !9
  br label %139

139:                                              ; preds = %160, %138
  %140 = load i32, ptr %40, align 4, !tbaa !9
  %141 = icmp slt i32 %140, 1
  br i1 %141, label %142, label %163

142:                                              ; preds = %139
  store i32 0, ptr %41, align 4, !tbaa !9
  br label %143

143:                                              ; preds = %156, %142
  %144 = load i32, ptr %41, align 4, !tbaa !9
  %145 = icmp slt i32 %144, 5
  br i1 %145, label %146, label %159

146:                                              ; preds = %143
  %147 = load i32, ptr %39, align 4, !tbaa !9
  %148 = sext i32 %147 to i64
  %149 = getelementptr inbounds [4 x [1 x [5 x ptr]]], ptr %33, i64 0, i64 %148
  %150 = load i32, ptr %40, align 4, !tbaa !9
  %151 = sext i32 %150 to i64
  %152 = getelementptr inbounds [1 x [5 x ptr]], ptr %149, i64 0, i64 %151
  %153 = load i32, ptr %41, align 4, !tbaa !9
  %154 = sext i32 %153 to i64
  %155 = getelementptr inbounds [5 x ptr], ptr %152, i64 0, i64 %154
  store ptr %32, ptr %155, align 8, !tbaa !73
  br label %156

156:                                              ; preds = %146
  %157 = load i32, ptr %41, align 4, !tbaa !9
  %158 = add nsw i32 %157, 1
  store i32 %158, ptr %41, align 4, !tbaa !9
  br label %143, !llvm.loop !235

159:                                              ; preds = %143
  br label %160

160:                                              ; preds = %159
  %161 = load i32, ptr %40, align 4, !tbaa !9
  %162 = add nsw i32 %161, 1
  store i32 %162, ptr %40, align 4, !tbaa !9
  br label %139, !llvm.loop !236

163:                                              ; preds = %139
  br label %164

164:                                              ; preds = %163
  %165 = load i32, ptr %39, align 4, !tbaa !9
  %166 = add nsw i32 %165, 1
  store i32 %166, ptr %39, align 4, !tbaa !9
  br label %135, !llvm.loop !237

167:                                              ; preds = %135
  %168 = load i32, ptr %12, align 4, !tbaa !9
  %169 = getelementptr inbounds [4 x [1 x i32]], ptr %13, i64 0, i64 0
  %170 = getelementptr inbounds [1 x i32], ptr %169, i64 0, i64 0
  %171 = load i32, ptr %170, align 16, !tbaa !9
  %172 = xor i32 %171, %168
  store i32 %172, ptr %170, align 16, !tbaa !9
  %173 = trunc i32 %172 to i16
  %174 = load i32, ptr %12, align 4, !tbaa !9
  %175 = sext i32 %174 to i64
  %176 = load volatile i16, ptr @g_105, align 2, !tbaa !24
  %177 = sext i16 %176 to i64
  %178 = call i64 @safe_add_func_uint64_t_u_u(i64 noundef 2072061710663838868, i64 noundef %177)
  %179 = icmp eq i64 %175, %178
  %180 = zext i1 %179 to i32
  %181 = sext i32 %180 to i64
  %182 = load ptr, ptr @g_121, align 8, !tbaa !58
  %183 = load i32, ptr @g_51, align 4
  %184 = call zeroext i8 @func_112(i16 noundef signext %173, i64 noundef %181, i32 %183, ptr noundef %182)
  %185 = call ptr @func_110(i8 noundef zeroext %184)
  store ptr %185, ptr %14, align 8, !tbaa !58
  %186 = getelementptr inbounds [4 x [1 x i32]], ptr %13, i64 0, i64 0
  %187 = getelementptr inbounds [1 x i32], ptr %186, i64 0, i64 0
  %188 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr %187, ptr %188, align 8, !tbaa !48
  %189 = getelementptr inbounds [4 x [1 x i32]], ptr %13, i64 0, i64 0
  %190 = getelementptr inbounds [1 x i32], ptr %189, i64 0, i64 0
  %191 = load i32, ptr %190, align 16, !tbaa !9
  %192 = load ptr, ptr %8, align 8, !tbaa !48
  %193 = load i32, ptr %192, align 4, !tbaa !9
  %194 = or i32 %193, %191
  store i32 %194, ptr %192, align 4, !tbaa !9
  %195 = load ptr, ptr %15, align 8, !tbaa !48
  %196 = load i32, ptr %195, align 4, !tbaa !9
  %197 = and i32 %196, %194
  store i32 %197, ptr %195, align 4, !tbaa !9
  %198 = icmp ne i32 %197, 0
  br i1 %198, label %199, label %320

199:                                              ; preds = %167
  call void @llvm.lifetime.start.p0(ptr %42) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %42, ptr align 16 @__const.func_56.l_1049, i64 160, i1 false)
  call void @llvm.lifetime.start.p0(ptr %43) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %43, ptr align 16 @__const.func_56.l_1056, i64 640, i1 false)
  call void @llvm.lifetime.start.p0(ptr %44) #6
  call void @llvm.lifetime.start.p0(ptr %45) #6
  call void @llvm.lifetime.start.p0(ptr %46) #6
  call void @llvm.lifetime.start.p0(ptr %47) #6
  store i32 0, ptr %45, align 4, !tbaa !9
  br label %200

200:                                              ; preds = %207, %199
  %201 = load i32, ptr %45, align 4, !tbaa !9
  %202 = icmp slt i32 %201, 1
  br i1 %202, label %203, label %210

203:                                              ; preds = %200
  %204 = load i32, ptr %45, align 4, !tbaa !9
  %205 = sext i32 %204 to i64
  %206 = getelementptr inbounds [1 x i8], ptr %44, i64 0, i64 %205
  store i8 1, ptr %206, align 1, !tbaa !16
  br label %207

207:                                              ; preds = %203
  %208 = load i32, ptr %45, align 4, !tbaa !9
  %209 = add nsw i32 %208, 1
  store i32 %209, ptr %45, align 4, !tbaa !9
  br label %200, !llvm.loop !238

210:                                              ; preds = %200
  %211 = icmp ne ptr null, %11
  %212 = zext i1 %211 to i32
  %213 = load ptr, ptr %8, align 8, !tbaa !48
  store i32 %212, ptr %213, align 4, !tbaa !9
  %214 = load volatile ptr, ptr @g_470, align 8, !tbaa !56
  %215 = load i16, ptr %214, align 2, !tbaa !24
  %216 = zext i16 %215 to i64
  %217 = load i64, ptr %7, align 8, !tbaa !17
  %218 = and i64 %216, %217
  %219 = icmp ne i64 %218, 0
  br i1 %219, label %220, label %240

220:                                              ; preds = %210
  call void @llvm.lifetime.start.p0(ptr %48) #6
  store i32 1203981601, ptr %48, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %49) #6
  %221 = getelementptr inbounds [4 x [1 x i32]], ptr %13, i64 0, i64 0
  %222 = getelementptr inbounds [1 x i32], ptr %221, i64 0, i64 0
  store ptr %222, ptr %49, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %50) #6
  store ptr @g_38, ptr %50, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %51) #6
  store ptr null, ptr %51, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %52) #6
  %223 = getelementptr inbounds [4 x [1 x i32]], ptr %13, i64 0, i64 0
  %224 = getelementptr inbounds [1 x i32], ptr %223, i64 0, i64 0
  store ptr %224, ptr %52, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %53) #6
  store ptr @g_38, ptr %53, align 8, !tbaa !48
  %225 = getelementptr inbounds ptr, ptr %53, i64 1
  %226 = getelementptr inbounds [4 x [1 x i32]], ptr %13, i64 0, i64 2
  %227 = getelementptr inbounds [1 x i32], ptr %226, i64 0, i64 0
  store ptr %227, ptr %225, align 8, !tbaa !48
  %228 = getelementptr inbounds ptr, ptr %53, i64 2
  store ptr @g_38, ptr %228, align 8, !tbaa !48
  %229 = getelementptr inbounds ptr, ptr %53, i64 3
  store ptr @g_38, ptr %229, align 8, !tbaa !48
  %230 = getelementptr inbounds ptr, ptr %53, i64 4
  %231 = getelementptr inbounds [4 x [1 x i32]], ptr %13, i64 0, i64 2
  %232 = getelementptr inbounds [1 x i32], ptr %231, i64 0, i64 0
  store ptr %232, ptr %230, align 8, !tbaa !48
  %233 = getelementptr inbounds ptr, ptr %53, i64 5
  store ptr @g_38, ptr %233, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %54) #6
  %234 = getelementptr inbounds [1 x i8], ptr %44, i64 0, i64 0
  %235 = load i8, ptr %234, align 1, !tbaa !16
  %236 = add i8 %235, -1
  store i8 %236, ptr %234, align 1, !tbaa !16
  %237 = load ptr, ptr %50, align 8, !tbaa !48
  %238 = load i32, ptr %237, align 4, !tbaa !9
  %239 = trunc i32 %238 to i16
  store i16 %239, ptr %6, align 2
  store i32 1, ptr %55, align 4
  call void @llvm.lifetime.end.p0(ptr %54) #6
  call void @llvm.lifetime.end.p0(ptr %53) #6
  call void @llvm.lifetime.end.p0(ptr %52) #6
  call void @llvm.lifetime.end.p0(ptr %51) #6
  call void @llvm.lifetime.end.p0(ptr %50) #6
  call void @llvm.lifetime.end.p0(ptr %49) #6
  call void @llvm.lifetime.end.p0(ptr %48) #6
  br label %317

240:                                              ; preds = %210
  call void @llvm.lifetime.start.p0(ptr %56) #6
  store ptr %16, ptr %56, align 8, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %57) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_106, i64 8), ptr %57, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %58) #6
  store ptr %15, ptr %58, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %59) #6
  store ptr %58, ptr %59, align 8, !tbaa !95
  call void @llvm.lifetime.start.p0(ptr %60) #6
  store ptr %59, ptr %60, align 8, !tbaa !60
  %241 = getelementptr inbounds [8 x [10 x [2 x i32]]], ptr %43, i64 0, i64 0
  %242 = getelementptr inbounds [10 x [2 x i32]], ptr %241, i64 0, i64 3
  %243 = getelementptr inbounds [2 x i32], ptr %242, i64 0, i64 1
  %244 = load i32, ptr %243, align 4, !tbaa !9
  %245 = load ptr, ptr @g_121, align 8, !tbaa !58
  %246 = load ptr, ptr %245, align 8, !tbaa !48
  %247 = load i32, ptr %246, align 4, !tbaa !9
  %248 = xor i32 %247, %244
  store i32 %248, ptr %246, align 4, !tbaa !9
  %249 = getelementptr inbounds [8 x [10 x [2 x i32]]], ptr %43, i64 0, i64 1
  %250 = getelementptr inbounds [10 x [2 x i32]], ptr %249, i64 0, i64 3
  %251 = getelementptr inbounds [2 x i32], ptr %250, i64 0, i64 0
  %252 = load i32, ptr %251, align 8, !tbaa !9
  %253 = load ptr, ptr %17, align 8, !tbaa !60
  store ptr %253, ptr %56, align 8, !tbaa !60
  %254 = load i64, ptr %11, align 8, !tbaa !17
  %255 = load ptr, ptr %57, align 8, !tbaa !52
  store i64 %254, ptr %255, align 8, !tbaa !17
  %256 = load ptr, ptr %60, align 8, !tbaa !60
  %257 = icmp ne ptr %253, %256
  %258 = zext i1 %257 to i32
  %259 = sext i32 %258 to i64
  %260 = icmp uge i64 %259, 65534
  %261 = zext i1 %260 to i32
  %262 = trunc i32 %261 to i8
  %263 = load i64, ptr %11, align 8, !tbaa !17
  %264 = trunc i64 %263 to i8
  %265 = call signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext %262, i8 noundef signext %264)
  %266 = sext i8 %265 to i32
  %267 = icmp ne i32 %252, %266
  %268 = zext i1 %267 to i32
  %269 = sext i32 %268 to i64
  %270 = load i64, ptr %7, align 8, !tbaa !17
  %271 = icmp ugt i64 %269, %270
  %272 = zext i1 %271 to i32
  %273 = load ptr, ptr %60, align 8, !tbaa !60
  %274 = load ptr, ptr %273, align 8, !tbaa !95
  %275 = load ptr, ptr %274, align 8, !tbaa !58
  %276 = load ptr, ptr %275, align 8, !tbaa !48
  %277 = load i32, ptr %276, align 4, !tbaa !9
  %278 = xor i32 %277, %272
  store i32 %278, ptr %276, align 4, !tbaa !9
  %279 = load i64, ptr %7, align 8, !tbaa !17
  %280 = trunc i64 %279 to i16
  %281 = load i64, ptr %7, align 8, !tbaa !17
  %282 = trunc i64 %281 to i16
  %283 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %280, i16 noundef signext %282)
  %284 = sext i16 %283 to i32
  %285 = load volatile ptr, ptr @g_1071, align 8, !tbaa !48
  store i32 %284, ptr %285, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %60) #6
  call void @llvm.lifetime.end.p0(ptr %59) #6
  call void @llvm.lifetime.end.p0(ptr %58) #6
  call void @llvm.lifetime.end.p0(ptr %57) #6
  call void @llvm.lifetime.end.p0(ptr %56) #6
  br label %286

286:                                              ; preds = %240
  %287 = load ptr, ptr %8, align 8, !tbaa !48
  %288 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr %287, ptr %288, align 8, !tbaa !48
  %289 = icmp eq ptr %287, null
  %290 = zext i1 %289 to i32
  %291 = sext i32 %290 to i64
  %292 = load i64, ptr %7, align 8, !tbaa !17
  %293 = load i64, ptr %11, align 8, !tbaa !17
  %294 = or i64 %292, %293
  %295 = icmp ne i64 %291, %294
  %296 = zext i1 %295 to i32
  %297 = load ptr, ptr %8, align 8, !tbaa !48
  store i32 -1, ptr %297, align 4, !tbaa !9
  %298 = load i64, ptr %11, align 8, !tbaa !17
  %299 = icmp ule i64 -4294967296, %298
  %300 = zext i1 %299 to i32
  %301 = getelementptr inbounds [8 x [10 x [2 x i32]]], ptr %43, i64 0, i64 6
  %302 = getelementptr inbounds [10 x [2 x i32]], ptr %301, i64 0, i64 6
  %303 = getelementptr inbounds [2 x i32], ptr %302, i64 0, i64 1
  %304 = load i32, ptr %303, align 4, !tbaa !9
  %305 = icmp eq i32 %300, %304
  br i1 %305, label %306, label %307

306:                                              ; preds = %286
  br label %307

307:                                              ; preds = %306, %286
  %308 = phi i1 [ false, %286 ], [ true, %306 ]
  %309 = zext i1 %308 to i32
  %310 = trunc i32 %309 to i8
  %311 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_107, i64 4), align 4, !tbaa !9
  %312 = call signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext %310, i32 noundef %311)
  %313 = sext i8 %312 to i16
  %314 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %313, i32 noundef 13)
  %315 = sext i16 %314 to i32
  %316 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %315, ptr %316, align 4, !tbaa !9
  store i32 0, ptr %55, align 4
  br label %317

317:                                              ; preds = %307, %220
  call void @llvm.lifetime.end.p0(ptr %47) #6
  call void @llvm.lifetime.end.p0(ptr %46) #6
  call void @llvm.lifetime.end.p0(ptr %45) #6
  call void @llvm.lifetime.end.p0(ptr %44) #6
  call void @llvm.lifetime.end.p0(ptr %43) #6
  call void @llvm.lifetime.end.p0(ptr %42) #6
  %318 = load i32, ptr %55, align 4
  switch i32 %318, label %349 [
    i32 0, label %319
  ]

319:                                              ; preds = %317
  br label %346

320:                                              ; preds = %167
  call void @llvm.lifetime.start.p0(ptr %61) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %61, ptr align 16 @__const.func_56.l_1076, i64 1568, i1 false)
  call void @llvm.lifetime.start.p0(ptr %62) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %62, ptr align 4 @__const.func_56.l_1101, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %63) #6
  store i32 -1413403323, ptr %63, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %64) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %64, ptr align 16 @__const.func_56.l_1132, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %65) #6
  store i32 0, ptr %65, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %66) #6
  call void @llvm.memset.p0.i64(ptr align 16 %66, i8 0, i64 72, i1 false)
  %321 = getelementptr inbounds [3 x [3 x ptr]], ptr %66, i32 0, i32 0
  %322 = getelementptr inbounds [3 x ptr], ptr %321, i32 0, i32 0
  store ptr getelementptr (i8, ptr @g_925, i64 32), ptr %322, align 16
  %323 = getelementptr inbounds [3 x ptr], ptr %321, i32 0, i32 1
  store ptr getelementptr (i8, ptr @g_925, i64 32), ptr %323, align 8
  %324 = getelementptr inbounds [3 x [3 x ptr]], ptr %66, i32 0, i32 1
  %325 = getelementptr inbounds [3 x ptr], ptr %324, i32 0, i32 0
  store ptr getelementptr (i8, ptr @g_925, i64 32), ptr %325, align 8
  %326 = getelementptr inbounds [3 x ptr], ptr %324, i32 0, i32 1
  store ptr getelementptr (i8, ptr @g_925, i64 32), ptr %326, align 8
  %327 = getelementptr inbounds [3 x [3 x ptr]], ptr %66, i32 0, i32 2
  %328 = getelementptr inbounds [3 x ptr], ptr %327, i32 0, i32 0
  store ptr getelementptr (i8, ptr @g_925, i64 32), ptr %328, align 16
  %329 = getelementptr inbounds [3 x ptr], ptr %327, i32 0, i32 1
  store ptr getelementptr (i8, ptr @g_925, i64 32), ptr %329, align 8
  call void @llvm.lifetime.start.p0(ptr %67) #6
  store i32 -1, ptr %67, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %68) #6
  call void @llvm.lifetime.start.p0(ptr %69) #6
  store i32 -1, ptr %69, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %70) #6
  store i64 0, ptr %70, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %71) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %71, ptr align 1 @__const.func_56.l_1382, i64 6, i1 false)
  call void @llvm.lifetime.start.p0(ptr %72) #6
  call void @llvm.lifetime.start.p0(ptr %73) #6
  call void @llvm.lifetime.start.p0(ptr %74) #6
  store i32 0, ptr %72, align 4, !tbaa !9
  br label %330

330:                                              ; preds = %337, %320
  %331 = load i32, ptr %72, align 4, !tbaa !9
  %332 = icmp slt i32 %331, 4
  br i1 %332, label %333, label %340

333:                                              ; preds = %330
  %334 = load i32, ptr %72, align 4, !tbaa !9
  %335 = sext i32 %334 to i64
  %336 = getelementptr inbounds [4 x i32], ptr %68, i64 0, i64 %335
  store i32 1257689757, ptr %336, align 4, !tbaa !9
  br label %337

337:                                              ; preds = %333
  %338 = load i32, ptr %72, align 4, !tbaa !9
  %339 = add nsw i32 %338, 1
  store i32 %339, ptr %72, align 4, !tbaa !9
  br label %330, !llvm.loop !239

340:                                              ; preds = %330
  %341 = getelementptr inbounds [4 x [7 x [7 x i64]]], ptr %61, i64 0, i64 0
  %342 = getelementptr inbounds [7 x [7 x i64]], ptr %341, i64 0, i64 0
  %343 = getelementptr inbounds [7 x i64], ptr %342, i64 0, i64 1
  %344 = load i64, ptr %343, align 8, !tbaa !17
  %345 = add i64 %344, 1
  store i64 %345, ptr %343, align 8, !tbaa !17
  call void @llvm.lifetime.end.p0(ptr %74) #6
  call void @llvm.lifetime.end.p0(ptr %73) #6
  call void @llvm.lifetime.end.p0(ptr %72) #6
  call void @llvm.lifetime.end.p0(ptr %71) #6
  call void @llvm.lifetime.end.p0(ptr %70) #6
  call void @llvm.lifetime.end.p0(ptr %69) #6
  call void @llvm.lifetime.end.p0(ptr %68) #6
  call void @llvm.lifetime.end.p0(ptr %67) #6
  call void @llvm.lifetime.end.p0(ptr %66) #6
  call void @llvm.lifetime.end.p0(ptr %65) #6
  call void @llvm.lifetime.end.p0(ptr %64) #6
  call void @llvm.lifetime.end.p0(ptr %63) #6
  call void @llvm.lifetime.end.p0(ptr %62) #6
  call void @llvm.lifetime.end.p0(ptr %61) #6
  br label %346

346:                                              ; preds = %340, %319
  %347 = load ptr, ptr @g_1146, align 8, !tbaa !56
  %348 = load i16, ptr %347, align 2, !tbaa !24
  store i16 %348, ptr %6, align 2
  store i32 1, ptr %55, align 4
  br label %349

349:                                              ; preds = %346, %317
  call void @llvm.lifetime.end.p0(ptr %41) #6
  call void @llvm.lifetime.end.p0(ptr %40) #6
  call void @llvm.lifetime.end.p0(ptr %39) #6
  call void @llvm.lifetime.end.p0(ptr %38) #6
  call void @llvm.lifetime.end.p0(ptr %37) #6
  call void @llvm.lifetime.end.p0(ptr %36) #6
  call void @llvm.lifetime.end.p0(ptr %35) #6
  call void @llvm.lifetime.end.p0(ptr %34) #6
  call void @llvm.lifetime.end.p0(ptr %33) #6
  call void @llvm.lifetime.end.p0(ptr %32) #6
  call void @llvm.lifetime.end.p0(ptr %31) #6
  call void @llvm.lifetime.end.p0(ptr %30) #6
  call void @llvm.lifetime.end.p0(ptr %29) #6
  call void @llvm.lifetime.end.p0(ptr %28) #6
  call void @llvm.lifetime.end.p0(ptr %27) #6
  call void @llvm.lifetime.end.p0(ptr %26) #6
  call void @llvm.lifetime.end.p0(ptr %25) #6
  call void @llvm.lifetime.end.p0(ptr %24) #6
  call void @llvm.lifetime.end.p0(ptr %23) #6
  call void @llvm.lifetime.end.p0(ptr %22) #6
  call void @llvm.lifetime.end.p0(ptr %21) #6
  call void @llvm.lifetime.end.p0(ptr %20) #6
  call void @llvm.lifetime.end.p0(ptr %19) #6
  call void @llvm.lifetime.end.p0(ptr %18) #6
  call void @llvm.lifetime.end.p0(ptr %17) #6
  call void @llvm.lifetime.end.p0(ptr %16) #6
  call void @llvm.lifetime.end.p0(ptr %15) #6
  call void @llvm.lifetime.end.p0(ptr %14) #6
  call void @llvm.lifetime.end.p0(ptr %13) #6
  call void @llvm.lifetime.end.p0(ptr %12) #6
  %350 = load i16, ptr %6, align 2
  ret i16 %350
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @safe_rshift_func_uint8_t_u_u(i8 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %7, label %10

7:                                                ; preds = %2
  %8 = load i8, ptr %3, align 1, !tbaa !16
  %9 = zext i8 %8 to i32
  br label %15

10:                                               ; preds = %2
  %11 = load i8, ptr %3, align 1, !tbaa !16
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
define internal zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %3, align 1, !tbaa !16
  %6 = zext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !16
  %8 = zext i8 %7 to i32
  %9 = add nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !24
  store i16 %1, ptr %4, align 2, !tbaa !24
  %5 = load i16, ptr %3, align 2, !tbaa !24
  %6 = zext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !24
  %8 = zext i16 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_rshift_func_int8_t_s_s(i8 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i8, ptr %3, align 1, !tbaa !16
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
  %15 = load i8, ptr %3, align 1, !tbaa !16
  %16 = sext i8 %15 to i32
  br label %22

17:                                               ; preds = %11
  %18 = load i8, ptr %3, align 1, !tbaa !16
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
define internal zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !16
  store i8 %1, ptr %4, align 1, !tbaa !16
  %5 = load i8, ptr %3, align 1, !tbaa !16
  %6 = zext i8 %5 to i32
  %7 = load i8, ptr %4, align 1, !tbaa !16
  %8 = zext i8 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i8
  ret i8 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_unary_minus_func_int64_t_s(i64 noundef %0) #0 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !17
  %3 = load i64, ptr %2, align 8, !tbaa !17
  %4 = icmp eq i64 %3, -9223372036854775808
  br i1 %4, label %5, label %7

5:                                                ; preds = %1
  %6 = load i64, ptr %2, align 8, !tbaa !17
  br label %10

7:                                                ; preds = %1
  %8 = load i64, ptr %2, align 8, !tbaa !17
  %9 = sub nsw i64 0, %8
  br label %10

10:                                               ; preds = %7, %5
  %11 = phi i64 [ %6, %5 ], [ %9, %7 ]
  ret i64 %11
}

; Function Attrs: nounwind sspstrong uwtable
define internal signext i8 @safe_unary_minus_func_int8_t_s(i8 noundef signext %0) #0 {
  %2 = alloca i8, align 1
  store i8 %0, ptr %2, align 1, !tbaa !16
  %3 = load i8, ptr %2, align 1, !tbaa !16
  %4 = sext i8 %3 to i32
  %5 = sub nsw i32 0, %4
  %6 = trunc i32 %5 to i8
  ret i8 %6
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
define internal ptr @func_110(i8 noundef zeroext %0) #0 {
  %2 = alloca ptr, align 8
  %3 = alloca i8, align 1
  %4 = alloca [10 x [8 x i32]], align 16
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca [5 x i32], align 16
  %11 = alloca i64, align 8
  %12 = alloca [1 x [10 x i16]], align 16
  %13 = alloca ptr, align 8
  %14 = alloca i32, align 4
  %15 = alloca ptr, align 8
  %16 = alloca ptr, align 8
  %17 = alloca [6 x i32], align 16
  %18 = alloca i8, align 1
  %19 = alloca [2 x i32], align 4
  %20 = alloca i32, align 4
  %21 = alloca i32, align 4
  %22 = alloca ptr, align 8
  %23 = alloca ptr, align 8
  %24 = alloca i32, align 4
  %25 = alloca i32, align 4
  %26 = alloca ptr, align 8
  %27 = alloca ptr, align 8
  %28 = alloca ptr, align 8
  %29 = alloca [1 x [6 x ptr]], align 16
  %30 = alloca [9 x [7 x [1 x i8]]], align 16
  %31 = alloca ptr, align 8
  %32 = alloca ptr, align 8
  %33 = alloca ptr, align 8
  %34 = alloca ptr, align 8
  %35 = alloca ptr, align 8
  %36 = alloca i32, align 4
  %37 = alloca i32, align 4
  %38 = alloca i32, align 4
  %39 = alloca ptr, align 8
  %40 = alloca %union.U0, align 4
  %41 = alloca ptr, align 8
  %42 = alloca i32, align 4
  %43 = alloca i32, align 4
  %44 = alloca [1 x ptr], align 8
  %45 = alloca ptr, align 8
  %46 = alloca [3 x [9 x [8 x ptr]]], align 16
  %47 = alloca [10 x [1 x [8 x ptr]]], align 16
  %48 = alloca i32, align 4
  %49 = alloca ptr, align 8
  %50 = alloca i32, align 4
  %51 = alloca i32, align 4
  %52 = alloca i32, align 4
  %53 = alloca i64, align 8
  %54 = alloca [8 x [2 x [7 x ptr]]], align 16
  %55 = alloca i32, align 4
  %56 = alloca i32, align 4
  %57 = alloca i32, align 4
  %58 = alloca ptr, align 8
  %59 = alloca ptr, align 8
  %60 = alloca i32, align 4
  %61 = alloca %union.U0, align 4
  %62 = alloca [2 x [6 x [7 x ptr]]], align 16
  %63 = alloca ptr, align 8
  %64 = alloca [6 x ptr], align 16
  %65 = alloca i32, align 4
  %66 = alloca i32, align 4
  %67 = alloca i32, align 4
  %68 = alloca i32, align 4
  %69 = alloca i32, align 4
  %70 = alloca i32, align 4
  %71 = alloca [10 x ptr], align 16
  %72 = alloca i32, align 4
  %73 = alloca [8 x i64], align 16
  %74 = alloca i32, align 4
  %75 = alloca i32, align 4
  %76 = alloca i32, align 4
  %77 = alloca i32, align 4
  %78 = alloca i64, align 8
  %79 = alloca i32, align 4
  %80 = alloca i32, align 4
  %81 = alloca [2 x i32], align 4
  %82 = alloca i16, align 2
  %83 = alloca [4 x [2 x [3 x ptr]]], align 16
  %84 = alloca i32, align 4
  %85 = alloca i32, align 4
  %86 = alloca i32, align 4
  %87 = alloca ptr, align 8
  %88 = alloca ptr, align 8
  %89 = alloca ptr, align 8
  %90 = alloca ptr, align 8
  %91 = alloca ptr, align 8
  %92 = alloca [1 x ptr], align 8
  %93 = alloca ptr, align 8
  %94 = alloca ptr, align 8
  %95 = alloca i32, align 4
  %96 = alloca [3 x [1 x [7 x i8]]], align 16
  %97 = alloca i32, align 4
  %98 = alloca i32, align 4
  %99 = alloca i32, align 4
  %100 = alloca i32, align 4
  %101 = alloca i32, align 4
  %102 = alloca i32, align 4
  %103 = alloca i32, align 4
  %104 = alloca i32, align 4
  %105 = alloca i32, align 4
  %106 = alloca i32, align 4
  %107 = alloca i32, align 4
  store i8 %0, ptr %3, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %4) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %4, ptr align 16 @__const.func_110.l_887, i64 320, i1 false)
  call void @llvm.lifetime.start.p0(ptr %5) #6
  store i32 -1, ptr %5, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %6) #6
  store i32 1, ptr %6, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %7) #6
  store i32 -1, ptr %7, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %8) #6
  store i32 -1114662614, ptr %8, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %9) #6
  store i32 345655673, ptr %9, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %10) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %10, ptr align 16 @__const.func_110.l_901, i64 20, i1 false)
  call void @llvm.lifetime.start.p0(ptr %11) #6
  store i64 -2979993055929921377, ptr %11, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %12) #6
  call void @llvm.lifetime.start.p0(ptr %13) #6
  store ptr null, ptr %13, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %14) #6
  store i32 1572741809, ptr %14, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %15) #6
  store ptr @g_51, ptr %15, align 8, !tbaa !110
  call void @llvm.lifetime.start.p0(ptr %16) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_30, i64 16), ptr %16, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %17) #6
  call void @llvm.lifetime.start.p0(ptr %18) #6
  store i8 -113, ptr %18, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %19) #6
  call void @llvm.lifetime.start.p0(ptr %20) #6
  call void @llvm.lifetime.start.p0(ptr %21) #6
  store i32 0, ptr %20, align 4, !tbaa !9
  br label %108

108:                                              ; preds = %126, %1
  %109 = load i32, ptr %20, align 4, !tbaa !9
  %110 = icmp slt i32 %109, 1
  br i1 %110, label %111, label %129

111:                                              ; preds = %108
  store i32 0, ptr %21, align 4, !tbaa !9
  br label %112

112:                                              ; preds = %122, %111
  %113 = load i32, ptr %21, align 4, !tbaa !9
  %114 = icmp slt i32 %113, 10
  br i1 %114, label %115, label %125

115:                                              ; preds = %112
  %116 = load i32, ptr %20, align 4, !tbaa !9
  %117 = sext i32 %116 to i64
  %118 = getelementptr inbounds [1 x [10 x i16]], ptr %12, i64 0, i64 %117
  %119 = load i32, ptr %21, align 4, !tbaa !9
  %120 = sext i32 %119 to i64
  %121 = getelementptr inbounds [10 x i16], ptr %118, i64 0, i64 %120
  store i16 -26956, ptr %121, align 2, !tbaa !24
  br label %122

122:                                              ; preds = %115
  %123 = load i32, ptr %21, align 4, !tbaa !9
  %124 = add nsw i32 %123, 1
  store i32 %124, ptr %21, align 4, !tbaa !9
  br label %112, !llvm.loop !240

125:                                              ; preds = %112
  br label %126

126:                                              ; preds = %125
  %127 = load i32, ptr %20, align 4, !tbaa !9
  %128 = add nsw i32 %127, 1
  store i32 %128, ptr %20, align 4, !tbaa !9
  br label %108, !llvm.loop !241

129:                                              ; preds = %108
  store i32 0, ptr %20, align 4, !tbaa !9
  br label %130

130:                                              ; preds = %137, %129
  %131 = load i32, ptr %20, align 4, !tbaa !9
  %132 = icmp slt i32 %131, 6
  br i1 %132, label %133, label %140

133:                                              ; preds = %130
  %134 = load i32, ptr %20, align 4, !tbaa !9
  %135 = sext i32 %134 to i64
  %136 = getelementptr inbounds [6 x i32], ptr %17, i64 0, i64 %135
  store i32 -2, ptr %136, align 4, !tbaa !9
  br label %137

137:                                              ; preds = %133
  %138 = load i32, ptr %20, align 4, !tbaa !9
  %139 = add nsw i32 %138, 1
  store i32 %139, ptr %20, align 4, !tbaa !9
  br label %130, !llvm.loop !242

140:                                              ; preds = %130
  store i32 0, ptr %20, align 4, !tbaa !9
  br label %141

141:                                              ; preds = %148, %140
  %142 = load i32, ptr %20, align 4, !tbaa !9
  %143 = icmp slt i32 %142, 2
  br i1 %143, label %144, label %151

144:                                              ; preds = %141
  %145 = load i32, ptr %20, align 4, !tbaa !9
  %146 = sext i32 %145 to i64
  %147 = getelementptr inbounds [2 x i32], ptr %19, i64 0, i64 %146
  store i32 -1704930114, ptr %147, align 4, !tbaa !9
  br label %148

148:                                              ; preds = %144
  %149 = load i32, ptr %20, align 4, !tbaa !9
  %150 = add nsw i32 %149, 1
  store i32 %150, ptr %20, align 4, !tbaa !9
  br label %141, !llvm.loop !243

151:                                              ; preds = %141
  store i16 0, ptr @g_520, align 2, !tbaa !24
  br label %152

152:                                              ; preds = %163, %151
  %153 = load i16, ptr @g_520, align 2, !tbaa !24
  %154 = sext i16 %153 to i32
  %155 = icmp ne i32 %154, -22
  br i1 %155, label %156, label %168

156:                                              ; preds = %152
  %157 = getelementptr inbounds [10 x [8 x i32]], ptr %4, i64 0, i64 1
  %158 = getelementptr inbounds [8 x i32], ptr %157, i64 0, i64 4
  %159 = load i32, ptr %158, align 16, !tbaa !9
  %160 = icmp ne i32 %159, 0
  br i1 %160, label %161, label %162

161:                                              ; preds = %156
  br label %168

162:                                              ; preds = %156
  br label %163

163:                                              ; preds = %162
  %164 = load i16, ptr @g_520, align 2, !tbaa !24
  %165 = sext i16 %164 to i32
  %166 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %165, i32 noundef 2)
  %167 = trunc i32 %166 to i16
  store i16 %167, ptr @g_520, align 2, !tbaa !24
  br label %152, !llvm.loop !244

168:                                              ; preds = %161, %152
  %169 = getelementptr inbounds [10 x [8 x i32]], ptr %4, i64 0, i64 1
  %170 = getelementptr inbounds [8 x i32], ptr %169, i64 0, i64 4
  %171 = load i32, ptr %170, align 16, !tbaa !9
  %172 = icmp ne i32 %171, 0
  br i1 %172, label %173, label %1038

173:                                              ; preds = %168
  call void @llvm.lifetime.start.p0(ptr %22) #6
  store ptr @g_38, ptr %22, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %23) #6
  store ptr @g_38, ptr %23, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %24) #6
  store i32 3, ptr %24, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %25) #6
  store i32 -1, ptr %25, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %26) #6
  store ptr null, ptr %26, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %27) #6
  store ptr %24, ptr %27, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %28) #6
  store ptr @g_38, ptr %28, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %29) #6
  store ptr %25, ptr %29, align 8, !tbaa !48
  %174 = getelementptr inbounds ptr, ptr %29, i64 1
  store ptr @g_38, ptr %174, align 8, !tbaa !48
  %175 = getelementptr inbounds ptr, ptr %29, i64 2
  store ptr @g_38, ptr %175, align 8, !tbaa !48
  %176 = getelementptr inbounds ptr, ptr %29, i64 3
  store ptr %25, ptr %176, align 8, !tbaa !48
  %177 = getelementptr inbounds ptr, ptr %29, i64 4
  store ptr @g_38, ptr %177, align 8, !tbaa !48
  %178 = getelementptr inbounds ptr, ptr %29, i64 5
  store ptr @g_38, ptr %178, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %30) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %30, ptr align 16 @__const.func_110.l_902, i64 63, i1 false)
  call void @llvm.lifetime.start.p0(ptr %31) #6
  store ptr @g_51, ptr %31, align 8, !tbaa !110
  call void @llvm.lifetime.start.p0(ptr %32) #6
  store ptr @g_51, ptr %32, align 8, !tbaa !110
  call void @llvm.lifetime.start.p0(ptr %33) #6
  store ptr null, ptr %33, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %34) #6
  store ptr null, ptr %34, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %35) #6
  store ptr %27, ptr %35, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %36) #6
  call void @llvm.lifetime.start.p0(ptr %37) #6
  call void @llvm.lifetime.start.p0(ptr %38) #6
  br label %179

179:                                              ; preds = %1026, %173
  %180 = getelementptr inbounds [9 x [7 x [1 x i8]]], ptr %30, i64 0, i64 2
  %181 = getelementptr inbounds [7 x [1 x i8]], ptr %180, i64 0, i64 3
  %182 = getelementptr inbounds [1 x i8], ptr %181, i64 0, i64 0
  %183 = load i8, ptr %182, align 1, !tbaa !16
  %184 = add i8 %183, -1
  store i8 %184, ptr %182, align 1, !tbaa !16
  %185 = load i8, ptr %3, align 1, !tbaa !16
  %186 = zext i8 %185 to i64
  %187 = icmp sge i64 %186, 1
  br i1 %187, label %211, label %188

188:                                              ; preds = %179
  %189 = load i8, ptr %3, align 1, !tbaa !16
  %190 = zext i8 %189 to i32
  %191 = load i8, ptr %3, align 1, !tbaa !16
  %192 = zext i8 %191 to i32
  %193 = icmp sgt i32 %190, %192
  %194 = zext i1 %193 to i32
  %195 = sext i32 %194 to i64
  %196 = icmp sgt i64 %195, 1
  %197 = zext i1 %196 to i32
  %198 = load volatile ptr, ptr @g_470, align 8, !tbaa !56
  %199 = load i16, ptr %198, align 2, !tbaa !24
  %200 = zext i16 %199 to i32
  %201 = icmp sle i32 %197, %200
  %202 = zext i1 %201 to i32
  %203 = load i64, ptr %11, align 8, !tbaa !17
  %204 = icmp ne i64 %203, 0
  br i1 %204, label %211, label %205

205:                                              ; preds = %188
  %206 = getelementptr inbounds [1 x [10 x i16]], ptr %12, i64 0, i64 0
  %207 = getelementptr inbounds [10 x i16], ptr %206, i64 0, i64 5
  %208 = load i16, ptr %207, align 2, !tbaa !24
  %209 = zext i16 %208 to i32
  %210 = icmp ne i32 %209, 0
  br label %211

211:                                              ; preds = %205, %188, %179
  %212 = phi i1 [ true, %188 ], [ true, %179 ], [ %210, %205 ]
  %213 = zext i1 %212 to i32
  %214 = load i8, ptr %3, align 1, !tbaa !16
  %215 = zext i8 %214 to i32
  %216 = icmp sgt i32 %213, %215
  %217 = zext i1 %216 to i32
  %218 = load i8, ptr %3, align 1, !tbaa !16
  %219 = zext i8 %218 to i32
  %220 = xor i32 %217, %219
  %221 = load ptr, ptr %23, align 8, !tbaa !48
  %222 = load i32, ptr %221, align 4, !tbaa !9
  %223 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %220, i32 noundef %222)
  %224 = load i8, ptr %3, align 1, !tbaa !16
  %225 = zext i8 %224 to i32
  %226 = icmp uge i32 %223, %225
  br i1 %226, label %227, label %1028

227:                                              ; preds = %211
  call void @llvm.lifetime.start.p0(ptr %39) #6
  store ptr %25, ptr %39, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %40) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %40, ptr align 4 @__const.func_110.l_923, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %41) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_30, i64 24), ptr %41, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %42) #6
  store i32 -1298792877, ptr %42, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %43) #6
  store i32 4, ptr %43, align 4, !tbaa !9
  %228 = load i8, ptr %3, align 1, !tbaa !16
  %229 = icmp ne i8 %228, 0
  br i1 %229, label %230, label %1008

230:                                              ; preds = %227
  call void @llvm.lifetime.start.p0(ptr %44) #6
  call void @llvm.lifetime.start.p0(ptr %45) #6
  store ptr @g_51, ptr %45, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %46) #6
  store ptr %45, ptr %46, align 8, !tbaa !10
  %231 = getelementptr inbounds ptr, ptr %46, i64 1
  store ptr %45, ptr %231, align 8, !tbaa !10
  %232 = getelementptr inbounds ptr, ptr %46, i64 2
  store ptr %45, ptr %232, align 8, !tbaa !10
  %233 = getelementptr inbounds ptr, ptr %46, i64 3
  store ptr %45, ptr %233, align 8, !tbaa !10
  %234 = getelementptr inbounds ptr, ptr %46, i64 4
  store ptr %45, ptr %234, align 8, !tbaa !10
  %235 = getelementptr inbounds ptr, ptr %46, i64 5
  store ptr null, ptr %235, align 8, !tbaa !10
  %236 = getelementptr inbounds ptr, ptr %46, i64 6
  store ptr %45, ptr %236, align 8, !tbaa !10
  %237 = getelementptr inbounds ptr, ptr %46, i64 7
  store ptr %45, ptr %237, align 8, !tbaa !10
  %238 = getelementptr inbounds [8 x ptr], ptr %46, i64 1
  store ptr null, ptr %238, align 8, !tbaa !10
  %239 = getelementptr inbounds ptr, ptr %238, i64 1
  store ptr null, ptr %239, align 8, !tbaa !10
  %240 = getelementptr inbounds ptr, ptr %238, i64 2
  store ptr %45, ptr %240, align 8, !tbaa !10
  %241 = getelementptr inbounds ptr, ptr %238, i64 3
  store ptr null, ptr %241, align 8, !tbaa !10
  %242 = getelementptr inbounds ptr, ptr %238, i64 4
  store ptr %45, ptr %242, align 8, !tbaa !10
  %243 = getelementptr inbounds ptr, ptr %238, i64 5
  store ptr null, ptr %243, align 8, !tbaa !10
  %244 = getelementptr inbounds ptr, ptr %238, i64 6
  store ptr null, ptr %244, align 8, !tbaa !10
  %245 = getelementptr inbounds ptr, ptr %238, i64 7
  store ptr %45, ptr %245, align 8, !tbaa !10
  %246 = getelementptr inbounds [8 x ptr], ptr %46, i64 2
  store ptr %45, ptr %246, align 8, !tbaa !10
  %247 = getelementptr inbounds ptr, ptr %246, i64 1
  store ptr null, ptr %247, align 8, !tbaa !10
  %248 = getelementptr inbounds ptr, ptr %246, i64 2
  store ptr %45, ptr %248, align 8, !tbaa !10
  %249 = getelementptr inbounds ptr, ptr %246, i64 3
  store ptr %45, ptr %249, align 8, !tbaa !10
  %250 = getelementptr inbounds ptr, ptr %246, i64 4
  store ptr %45, ptr %250, align 8, !tbaa !10
  %251 = getelementptr inbounds ptr, ptr %246, i64 5
  store ptr %45, ptr %251, align 8, !tbaa !10
  %252 = getelementptr inbounds ptr, ptr %246, i64 6
  store ptr %45, ptr %252, align 8, !tbaa !10
  %253 = getelementptr inbounds ptr, ptr %246, i64 7
  store ptr null, ptr %253, align 8, !tbaa !10
  %254 = getelementptr inbounds [8 x ptr], ptr %46, i64 3
  store ptr %45, ptr %254, align 8, !tbaa !10
  %255 = getelementptr inbounds ptr, ptr %254, i64 1
  store ptr %45, ptr %255, align 8, !tbaa !10
  %256 = getelementptr inbounds ptr, ptr %254, i64 2
  store ptr null, ptr %256, align 8, !tbaa !10
  %257 = getelementptr inbounds ptr, ptr %254, i64 3
  store ptr null, ptr %257, align 8, !tbaa !10
  %258 = getelementptr inbounds ptr, ptr %254, i64 4
  store ptr %45, ptr %258, align 8, !tbaa !10
  %259 = getelementptr inbounds ptr, ptr %254, i64 5
  store ptr %45, ptr %259, align 8, !tbaa !10
  %260 = getelementptr inbounds ptr, ptr %254, i64 6
  store ptr %45, ptr %260, align 8, !tbaa !10
  %261 = getelementptr inbounds ptr, ptr %254, i64 7
  store ptr null, ptr %261, align 8, !tbaa !10
  %262 = getelementptr inbounds [8 x ptr], ptr %46, i64 4
  store ptr %45, ptr %262, align 8, !tbaa !10
  %263 = getelementptr inbounds ptr, ptr %262, i64 1
  store ptr %45, ptr %263, align 8, !tbaa !10
  %264 = getelementptr inbounds ptr, ptr %262, i64 2
  store ptr %45, ptr %264, align 8, !tbaa !10
  %265 = getelementptr inbounds ptr, ptr %262, i64 3
  store ptr null, ptr %265, align 8, !tbaa !10
  %266 = getelementptr inbounds ptr, ptr %262, i64 4
  store ptr %45, ptr %266, align 8, !tbaa !10
  %267 = getelementptr inbounds ptr, ptr %262, i64 5
  store ptr %45, ptr %267, align 8, !tbaa !10
  %268 = getelementptr inbounds ptr, ptr %262, i64 6
  store ptr %45, ptr %268, align 8, !tbaa !10
  %269 = getelementptr inbounds ptr, ptr %262, i64 7
  store ptr %45, ptr %269, align 8, !tbaa !10
  %270 = getelementptr inbounds [8 x ptr], ptr %46, i64 5
  store ptr null, ptr %270, align 8, !tbaa !10
  %271 = getelementptr inbounds ptr, ptr %270, i64 1
  store ptr %45, ptr %271, align 8, !tbaa !10
  %272 = getelementptr inbounds ptr, ptr %270, i64 2
  store ptr %45, ptr %272, align 8, !tbaa !10
  %273 = getelementptr inbounds ptr, ptr %270, i64 3
  store ptr %45, ptr %273, align 8, !tbaa !10
  %274 = getelementptr inbounds ptr, ptr %270, i64 4
  store ptr %45, ptr %274, align 8, !tbaa !10
  %275 = getelementptr inbounds ptr, ptr %270, i64 5
  store ptr null, ptr %275, align 8, !tbaa !10
  %276 = getelementptr inbounds ptr, ptr %270, i64 6
  store ptr %45, ptr %276, align 8, !tbaa !10
  %277 = getelementptr inbounds ptr, ptr %270, i64 7
  store ptr %45, ptr %277, align 8, !tbaa !10
  %278 = getelementptr inbounds [8 x ptr], ptr %46, i64 6
  store ptr %45, ptr %278, align 8, !tbaa !10
  %279 = getelementptr inbounds ptr, ptr %278, i64 1
  store ptr %45, ptr %279, align 8, !tbaa !10
  %280 = getelementptr inbounds ptr, ptr %278, i64 2
  store ptr %45, ptr %280, align 8, !tbaa !10
  %281 = getelementptr inbounds ptr, ptr %278, i64 3
  store ptr %45, ptr %281, align 8, !tbaa !10
  %282 = getelementptr inbounds ptr, ptr %278, i64 4
  store ptr %45, ptr %282, align 8, !tbaa !10
  %283 = getelementptr inbounds ptr, ptr %278, i64 5
  store ptr %45, ptr %283, align 8, !tbaa !10
  %284 = getelementptr inbounds ptr, ptr %278, i64 6
  store ptr %45, ptr %284, align 8, !tbaa !10
  %285 = getelementptr inbounds ptr, ptr %278, i64 7
  store ptr %45, ptr %285, align 8, !tbaa !10
  %286 = getelementptr inbounds [8 x ptr], ptr %46, i64 7
  store ptr %45, ptr %286, align 8, !tbaa !10
  %287 = getelementptr inbounds ptr, ptr %286, i64 1
  store ptr null, ptr %287, align 8, !tbaa !10
  %288 = getelementptr inbounds ptr, ptr %286, i64 2
  store ptr %45, ptr %288, align 8, !tbaa !10
  %289 = getelementptr inbounds ptr, ptr %286, i64 3
  store ptr %45, ptr %289, align 8, !tbaa !10
  %290 = getelementptr inbounds ptr, ptr %286, i64 4
  store ptr %45, ptr %290, align 8, !tbaa !10
  %291 = getelementptr inbounds ptr, ptr %286, i64 5
  store ptr %45, ptr %291, align 8, !tbaa !10
  %292 = getelementptr inbounds ptr, ptr %286, i64 6
  store ptr %45, ptr %292, align 8, !tbaa !10
  %293 = getelementptr inbounds ptr, ptr %286, i64 7
  store ptr %45, ptr %293, align 8, !tbaa !10
  %294 = getelementptr inbounds [8 x ptr], ptr %46, i64 8
  store ptr %45, ptr %294, align 8, !tbaa !10
  %295 = getelementptr inbounds ptr, ptr %294, i64 1
  store ptr %45, ptr %295, align 8, !tbaa !10
  %296 = getelementptr inbounds ptr, ptr %294, i64 2
  store ptr %45, ptr %296, align 8, !tbaa !10
  %297 = getelementptr inbounds ptr, ptr %294, i64 3
  store ptr %45, ptr %297, align 8, !tbaa !10
  %298 = getelementptr inbounds ptr, ptr %294, i64 4
  store ptr null, ptr %298, align 8, !tbaa !10
  %299 = getelementptr inbounds ptr, ptr %294, i64 5
  store ptr %45, ptr %299, align 8, !tbaa !10
  %300 = getelementptr inbounds ptr, ptr %294, i64 6
  store ptr %45, ptr %300, align 8, !tbaa !10
  %301 = getelementptr inbounds ptr, ptr %294, i64 7
  store ptr %45, ptr %301, align 8, !tbaa !10
  %302 = getelementptr inbounds [9 x [8 x ptr]], ptr %46, i64 1
  store ptr %45, ptr %302, align 8, !tbaa !10
  %303 = getelementptr inbounds ptr, ptr %302, i64 1
  store ptr null, ptr %303, align 8, !tbaa !10
  %304 = getelementptr inbounds ptr, ptr %302, i64 2
  store ptr %45, ptr %304, align 8, !tbaa !10
  %305 = getelementptr inbounds ptr, ptr %302, i64 3
  store ptr null, ptr %305, align 8, !tbaa !10
  %306 = getelementptr inbounds ptr, ptr %302, i64 4
  store ptr %45, ptr %306, align 8, !tbaa !10
  %307 = getelementptr inbounds ptr, ptr %302, i64 5
  store ptr %45, ptr %307, align 8, !tbaa !10
  %308 = getelementptr inbounds ptr, ptr %302, i64 6
  store ptr %45, ptr %308, align 8, !tbaa !10
  %309 = getelementptr inbounds ptr, ptr %302, i64 7
  store ptr null, ptr %309, align 8, !tbaa !10
  %310 = getelementptr inbounds [8 x ptr], ptr %302, i64 1
  store ptr %45, ptr %310, align 8, !tbaa !10
  %311 = getelementptr inbounds ptr, ptr %310, i64 1
  store ptr %45, ptr %311, align 8, !tbaa !10
  %312 = getelementptr inbounds ptr, ptr %310, i64 2
  store ptr null, ptr %312, align 8, !tbaa !10
  %313 = getelementptr inbounds ptr, ptr %310, i64 3
  store ptr null, ptr %313, align 8, !tbaa !10
  %314 = getelementptr inbounds ptr, ptr %310, i64 4
  store ptr %45, ptr %314, align 8, !tbaa !10
  %315 = getelementptr inbounds ptr, ptr %310, i64 5
  store ptr %45, ptr %315, align 8, !tbaa !10
  %316 = getelementptr inbounds ptr, ptr %310, i64 6
  store ptr %45, ptr %316, align 8, !tbaa !10
  %317 = getelementptr inbounds ptr, ptr %310, i64 7
  store ptr null, ptr %317, align 8, !tbaa !10
  %318 = getelementptr inbounds [8 x ptr], ptr %302, i64 2
  store ptr null, ptr %318, align 8, !tbaa !10
  %319 = getelementptr inbounds ptr, ptr %318, i64 1
  store ptr null, ptr %319, align 8, !tbaa !10
  %320 = getelementptr inbounds ptr, ptr %318, i64 2
  store ptr null, ptr %320, align 8, !tbaa !10
  %321 = getelementptr inbounds ptr, ptr %318, i64 3
  store ptr %45, ptr %321, align 8, !tbaa !10
  %322 = getelementptr inbounds ptr, ptr %318, i64 4
  store ptr null, ptr %322, align 8, !tbaa !10
  %323 = getelementptr inbounds ptr, ptr %318, i64 5
  store ptr %45, ptr %323, align 8, !tbaa !10
  %324 = getelementptr inbounds ptr, ptr %318, i64 6
  store ptr %45, ptr %324, align 8, !tbaa !10
  %325 = getelementptr inbounds ptr, ptr %318, i64 7
  store ptr %45, ptr %325, align 8, !tbaa !10
  %326 = getelementptr inbounds [8 x ptr], ptr %302, i64 3
  store ptr %45, ptr %326, align 8, !tbaa !10
  %327 = getelementptr inbounds ptr, ptr %326, i64 1
  store ptr %45, ptr %327, align 8, !tbaa !10
  %328 = getelementptr inbounds ptr, ptr %326, i64 2
  store ptr %45, ptr %328, align 8, !tbaa !10
  %329 = getelementptr inbounds ptr, ptr %326, i64 3
  store ptr null, ptr %329, align 8, !tbaa !10
  %330 = getelementptr inbounds ptr, ptr %326, i64 4
  store ptr %45, ptr %330, align 8, !tbaa !10
  %331 = getelementptr inbounds ptr, ptr %326, i64 5
  store ptr %45, ptr %331, align 8, !tbaa !10
  %332 = getelementptr inbounds ptr, ptr %326, i64 6
  store ptr %45, ptr %332, align 8, !tbaa !10
  %333 = getelementptr inbounds ptr, ptr %326, i64 7
  store ptr %45, ptr %333, align 8, !tbaa !10
  %334 = getelementptr inbounds [8 x ptr], ptr %302, i64 4
  store ptr %45, ptr %334, align 8, !tbaa !10
  %335 = getelementptr inbounds ptr, ptr %334, i64 1
  store ptr %45, ptr %335, align 8, !tbaa !10
  %336 = getelementptr inbounds ptr, ptr %334, i64 2
  store ptr %45, ptr %336, align 8, !tbaa !10
  %337 = getelementptr inbounds ptr, ptr %334, i64 3
  store ptr %45, ptr %337, align 8, !tbaa !10
  %338 = getelementptr inbounds ptr, ptr %334, i64 4
  store ptr %45, ptr %338, align 8, !tbaa !10
  %339 = getelementptr inbounds ptr, ptr %334, i64 5
  store ptr %45, ptr %339, align 8, !tbaa !10
  %340 = getelementptr inbounds ptr, ptr %334, i64 6
  store ptr %45, ptr %340, align 8, !tbaa !10
  %341 = getelementptr inbounds ptr, ptr %334, i64 7
  store ptr null, ptr %341, align 8, !tbaa !10
  %342 = getelementptr inbounds [8 x ptr], ptr %302, i64 5
  store ptr null, ptr %342, align 8, !tbaa !10
  %343 = getelementptr inbounds ptr, ptr %342, i64 1
  store ptr %45, ptr %343, align 8, !tbaa !10
  %344 = getelementptr inbounds ptr, ptr %342, i64 2
  store ptr %45, ptr %344, align 8, !tbaa !10
  %345 = getelementptr inbounds ptr, ptr %342, i64 3
  store ptr %45, ptr %345, align 8, !tbaa !10
  %346 = getelementptr inbounds ptr, ptr %342, i64 4
  store ptr null, ptr %346, align 8, !tbaa !10
  %347 = getelementptr inbounds ptr, ptr %342, i64 5
  store ptr %45, ptr %347, align 8, !tbaa !10
  %348 = getelementptr inbounds ptr, ptr %342, i64 6
  store ptr %45, ptr %348, align 8, !tbaa !10
  %349 = getelementptr inbounds ptr, ptr %342, i64 7
  store ptr %45, ptr %349, align 8, !tbaa !10
  %350 = getelementptr inbounds [8 x ptr], ptr %302, i64 6
  store ptr %45, ptr %350, align 8, !tbaa !10
  %351 = getelementptr inbounds ptr, ptr %350, i64 1
  store ptr %45, ptr %351, align 8, !tbaa !10
  %352 = getelementptr inbounds ptr, ptr %350, i64 2
  store ptr %45, ptr %352, align 8, !tbaa !10
  %353 = getelementptr inbounds ptr, ptr %350, i64 3
  store ptr null, ptr %353, align 8, !tbaa !10
  %354 = getelementptr inbounds ptr, ptr %350, i64 4
  store ptr null, ptr %354, align 8, !tbaa !10
  %355 = getelementptr inbounds ptr, ptr %350, i64 5
  store ptr null, ptr %355, align 8, !tbaa !10
  %356 = getelementptr inbounds ptr, ptr %350, i64 6
  store ptr null, ptr %356, align 8, !tbaa !10
  %357 = getelementptr inbounds ptr, ptr %350, i64 7
  store ptr %45, ptr %357, align 8, !tbaa !10
  %358 = getelementptr inbounds [8 x ptr], ptr %302, i64 7
  store ptr %45, ptr %358, align 8, !tbaa !10
  %359 = getelementptr inbounds ptr, ptr %358, i64 1
  store ptr %45, ptr %359, align 8, !tbaa !10
  %360 = getelementptr inbounds ptr, ptr %358, i64 2
  store ptr %45, ptr %360, align 8, !tbaa !10
  %361 = getelementptr inbounds ptr, ptr %358, i64 3
  store ptr %45, ptr %361, align 8, !tbaa !10
  %362 = getelementptr inbounds ptr, ptr %358, i64 4
  store ptr %45, ptr %362, align 8, !tbaa !10
  %363 = getelementptr inbounds ptr, ptr %358, i64 5
  store ptr %45, ptr %363, align 8, !tbaa !10
  %364 = getelementptr inbounds ptr, ptr %358, i64 6
  store ptr %45, ptr %364, align 8, !tbaa !10
  %365 = getelementptr inbounds ptr, ptr %358, i64 7
  store ptr %45, ptr %365, align 8, !tbaa !10
  %366 = getelementptr inbounds [8 x ptr], ptr %302, i64 8
  store ptr null, ptr %366, align 8, !tbaa !10
  %367 = getelementptr inbounds ptr, ptr %366, i64 1
  store ptr %45, ptr %367, align 8, !tbaa !10
  %368 = getelementptr inbounds ptr, ptr %366, i64 2
  store ptr null, ptr %368, align 8, !tbaa !10
  %369 = getelementptr inbounds ptr, ptr %366, i64 3
  store ptr %45, ptr %369, align 8, !tbaa !10
  %370 = getelementptr inbounds ptr, ptr %366, i64 4
  store ptr %45, ptr %370, align 8, !tbaa !10
  %371 = getelementptr inbounds ptr, ptr %366, i64 5
  store ptr %45, ptr %371, align 8, !tbaa !10
  %372 = getelementptr inbounds ptr, ptr %366, i64 6
  store ptr %45, ptr %372, align 8, !tbaa !10
  %373 = getelementptr inbounds ptr, ptr %366, i64 7
  store ptr %45, ptr %373, align 8, !tbaa !10
  %374 = getelementptr inbounds [9 x [8 x ptr]], ptr %46, i64 2
  store ptr %45, ptr %374, align 8, !tbaa !10
  %375 = getelementptr inbounds ptr, ptr %374, i64 1
  store ptr %45, ptr %375, align 8, !tbaa !10
  %376 = getelementptr inbounds ptr, ptr %374, i64 2
  store ptr %45, ptr %376, align 8, !tbaa !10
  %377 = getelementptr inbounds ptr, ptr %374, i64 3
  store ptr null, ptr %377, align 8, !tbaa !10
  %378 = getelementptr inbounds ptr, ptr %374, i64 4
  store ptr null, ptr %378, align 8, !tbaa !10
  %379 = getelementptr inbounds ptr, ptr %374, i64 5
  store ptr null, ptr %379, align 8, !tbaa !10
  %380 = getelementptr inbounds ptr, ptr %374, i64 6
  store ptr %45, ptr %380, align 8, !tbaa !10
  %381 = getelementptr inbounds ptr, ptr %374, i64 7
  store ptr null, ptr %381, align 8, !tbaa !10
  %382 = getelementptr inbounds [8 x ptr], ptr %374, i64 1
  store ptr %45, ptr %382, align 8, !tbaa !10
  %383 = getelementptr inbounds ptr, ptr %382, i64 1
  store ptr %45, ptr %383, align 8, !tbaa !10
  %384 = getelementptr inbounds ptr, ptr %382, i64 2
  store ptr %45, ptr %384, align 8, !tbaa !10
  %385 = getelementptr inbounds ptr, ptr %382, i64 3
  store ptr null, ptr %385, align 8, !tbaa !10
  %386 = getelementptr inbounds ptr, ptr %382, i64 4
  store ptr %45, ptr %386, align 8, !tbaa !10
  %387 = getelementptr inbounds ptr, ptr %382, i64 5
  store ptr null, ptr %387, align 8, !tbaa !10
  %388 = getelementptr inbounds ptr, ptr %382, i64 6
  store ptr null, ptr %388, align 8, !tbaa !10
  %389 = getelementptr inbounds ptr, ptr %382, i64 7
  store ptr %45, ptr %389, align 8, !tbaa !10
  %390 = getelementptr inbounds [8 x ptr], ptr %374, i64 2
  store ptr null, ptr %390, align 8, !tbaa !10
  %391 = getelementptr inbounds ptr, ptr %390, i64 1
  store ptr %45, ptr %391, align 8, !tbaa !10
  %392 = getelementptr inbounds ptr, ptr %390, i64 2
  store ptr %45, ptr %392, align 8, !tbaa !10
  %393 = getelementptr inbounds ptr, ptr %390, i64 3
  store ptr %45, ptr %393, align 8, !tbaa !10
  %394 = getelementptr inbounds ptr, ptr %390, i64 4
  store ptr %45, ptr %394, align 8, !tbaa !10
  %395 = getelementptr inbounds ptr, ptr %390, i64 5
  store ptr %45, ptr %395, align 8, !tbaa !10
  %396 = getelementptr inbounds ptr, ptr %390, i64 6
  store ptr %45, ptr %396, align 8, !tbaa !10
  %397 = getelementptr inbounds ptr, ptr %390, i64 7
  store ptr %45, ptr %397, align 8, !tbaa !10
  %398 = getelementptr inbounds [8 x ptr], ptr %374, i64 3
  store ptr %45, ptr %398, align 8, !tbaa !10
  %399 = getelementptr inbounds ptr, ptr %398, i64 1
  store ptr %45, ptr %399, align 8, !tbaa !10
  %400 = getelementptr inbounds ptr, ptr %398, i64 2
  store ptr %45, ptr %400, align 8, !tbaa !10
  %401 = getelementptr inbounds ptr, ptr %398, i64 3
  store ptr %45, ptr %401, align 8, !tbaa !10
  %402 = getelementptr inbounds ptr, ptr %398, i64 4
  store ptr null, ptr %402, align 8, !tbaa !10
  %403 = getelementptr inbounds ptr, ptr %398, i64 5
  store ptr %45, ptr %403, align 8, !tbaa !10
  %404 = getelementptr inbounds ptr, ptr %398, i64 6
  store ptr %45, ptr %404, align 8, !tbaa !10
  %405 = getelementptr inbounds ptr, ptr %398, i64 7
  store ptr %45, ptr %405, align 8, !tbaa !10
  %406 = getelementptr inbounds [8 x ptr], ptr %374, i64 4
  store ptr %45, ptr %406, align 8, !tbaa !10
  %407 = getelementptr inbounds ptr, ptr %406, i64 1
  store ptr null, ptr %407, align 8, !tbaa !10
  %408 = getelementptr inbounds ptr, ptr %406, i64 2
  store ptr %45, ptr %408, align 8, !tbaa !10
  %409 = getelementptr inbounds ptr, ptr %406, i64 3
  store ptr %45, ptr %409, align 8, !tbaa !10
  %410 = getelementptr inbounds ptr, ptr %406, i64 4
  store ptr %45, ptr %410, align 8, !tbaa !10
  %411 = getelementptr inbounds ptr, ptr %406, i64 5
  store ptr %45, ptr %411, align 8, !tbaa !10
  %412 = getelementptr inbounds ptr, ptr %406, i64 6
  store ptr %45, ptr %412, align 8, !tbaa !10
  %413 = getelementptr inbounds ptr, ptr %406, i64 7
  store ptr %45, ptr %413, align 8, !tbaa !10
  %414 = getelementptr inbounds [8 x ptr], ptr %374, i64 5
  store ptr null, ptr %414, align 8, !tbaa !10
  %415 = getelementptr inbounds ptr, ptr %414, i64 1
  store ptr %45, ptr %415, align 8, !tbaa !10
  %416 = getelementptr inbounds ptr, ptr %414, i64 2
  store ptr %45, ptr %416, align 8, !tbaa !10
  %417 = getelementptr inbounds ptr, ptr %414, i64 3
  store ptr %45, ptr %417, align 8, !tbaa !10
  %418 = getelementptr inbounds ptr, ptr %414, i64 4
  store ptr %45, ptr %418, align 8, !tbaa !10
  %419 = getelementptr inbounds ptr, ptr %414, i64 5
  store ptr null, ptr %419, align 8, !tbaa !10
  %420 = getelementptr inbounds ptr, ptr %414, i64 6
  store ptr null, ptr %420, align 8, !tbaa !10
  %421 = getelementptr inbounds ptr, ptr %414, i64 7
  store ptr %45, ptr %421, align 8, !tbaa !10
  %422 = getelementptr inbounds [8 x ptr], ptr %374, i64 6
  store ptr %45, ptr %422, align 8, !tbaa !10
  %423 = getelementptr inbounds ptr, ptr %422, i64 1
  store ptr %45, ptr %423, align 8, !tbaa !10
  %424 = getelementptr inbounds ptr, ptr %422, i64 2
  store ptr null, ptr %424, align 8, !tbaa !10
  %425 = getelementptr inbounds ptr, ptr %422, i64 3
  store ptr %45, ptr %425, align 8, !tbaa !10
  %426 = getelementptr inbounds ptr, ptr %422, i64 4
  store ptr %45, ptr %426, align 8, !tbaa !10
  %427 = getelementptr inbounds ptr, ptr %422, i64 5
  store ptr %45, ptr %427, align 8, !tbaa !10
  %428 = getelementptr inbounds ptr, ptr %422, i64 6
  store ptr null, ptr %428, align 8, !tbaa !10
  %429 = getelementptr inbounds ptr, ptr %422, i64 7
  store ptr %45, ptr %429, align 8, !tbaa !10
  %430 = getelementptr inbounds [8 x ptr], ptr %374, i64 7
  store ptr %45, ptr %430, align 8, !tbaa !10
  %431 = getelementptr inbounds ptr, ptr %430, i64 1
  store ptr %45, ptr %431, align 8, !tbaa !10
  %432 = getelementptr inbounds ptr, ptr %430, i64 2
  store ptr %45, ptr %432, align 8, !tbaa !10
  %433 = getelementptr inbounds ptr, ptr %430, i64 3
  store ptr null, ptr %433, align 8, !tbaa !10
  %434 = getelementptr inbounds ptr, ptr %430, i64 4
  store ptr null, ptr %434, align 8, !tbaa !10
  %435 = getelementptr inbounds ptr, ptr %430, i64 5
  store ptr %45, ptr %435, align 8, !tbaa !10
  %436 = getelementptr inbounds ptr, ptr %430, i64 6
  store ptr %45, ptr %436, align 8, !tbaa !10
  %437 = getelementptr inbounds ptr, ptr %430, i64 7
  store ptr null, ptr %437, align 8, !tbaa !10
  %438 = getelementptr inbounds [8 x ptr], ptr %374, i64 8
  store ptr %45, ptr %438, align 8, !tbaa !10
  %439 = getelementptr inbounds ptr, ptr %438, i64 1
  store ptr %45, ptr %439, align 8, !tbaa !10
  %440 = getelementptr inbounds ptr, ptr %438, i64 2
  store ptr %45, ptr %440, align 8, !tbaa !10
  %441 = getelementptr inbounds ptr, ptr %438, i64 3
  store ptr null, ptr %441, align 8, !tbaa !10
  %442 = getelementptr inbounds ptr, ptr %438, i64 4
  store ptr %45, ptr %442, align 8, !tbaa !10
  %443 = getelementptr inbounds ptr, ptr %438, i64 5
  store ptr %45, ptr %443, align 8, !tbaa !10
  %444 = getelementptr inbounds ptr, ptr %438, i64 6
  store ptr %45, ptr %444, align 8, !tbaa !10
  %445 = getelementptr inbounds ptr, ptr %438, i64 7
  store ptr %45, ptr %445, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %47) #6
  store ptr null, ptr %47, align 8, !tbaa !73
  %446 = getelementptr inbounds ptr, ptr %47, i64 1
  %447 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %448 = getelementptr inbounds [9 x [8 x ptr]], ptr %447, i64 0, i64 3
  %449 = getelementptr inbounds [8 x ptr], ptr %448, i64 0, i64 3
  store ptr %449, ptr %446, align 8, !tbaa !73
  %450 = getelementptr inbounds ptr, ptr %47, i64 2
  store ptr null, ptr %450, align 8, !tbaa !73
  %451 = getelementptr inbounds ptr, ptr %47, i64 3
  %452 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %453 = getelementptr inbounds [9 x [8 x ptr]], ptr %452, i64 0, i64 7
  %454 = getelementptr inbounds [8 x ptr], ptr %453, i64 0, i64 5
  store ptr %454, ptr %451, align 8, !tbaa !73
  %455 = getelementptr inbounds ptr, ptr %47, i64 4
  %456 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %457 = getelementptr inbounds [9 x [8 x ptr]], ptr %456, i64 0, i64 5
  %458 = getelementptr inbounds [8 x ptr], ptr %457, i64 0, i64 7
  store ptr %458, ptr %455, align 8, !tbaa !73
  %459 = getelementptr inbounds ptr, ptr %47, i64 5
  %460 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %461 = getelementptr inbounds [9 x [8 x ptr]], ptr %460, i64 0, i64 3
  %462 = getelementptr inbounds [8 x ptr], ptr %461, i64 0, i64 3
  store ptr %462, ptr %459, align 8, !tbaa !73
  %463 = getelementptr inbounds ptr, ptr %47, i64 6
  %464 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %465 = getelementptr inbounds [9 x [8 x ptr]], ptr %464, i64 0, i64 3
  %466 = getelementptr inbounds [8 x ptr], ptr %465, i64 0, i64 3
  store ptr %466, ptr %463, align 8, !tbaa !73
  %467 = getelementptr inbounds ptr, ptr %47, i64 7
  store ptr null, ptr %467, align 8, !tbaa !73
  %468 = getelementptr inbounds [1 x [8 x ptr]], ptr %47, i64 1
  %469 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %470 = getelementptr inbounds [9 x [8 x ptr]], ptr %469, i64 0, i64 3
  %471 = getelementptr inbounds [8 x ptr], ptr %470, i64 0, i64 3
  store ptr %471, ptr %468, align 8, !tbaa !73
  %472 = getelementptr inbounds ptr, ptr %468, i64 1
  %473 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %474 = getelementptr inbounds [9 x [8 x ptr]], ptr %473, i64 0, i64 1
  %475 = getelementptr inbounds [8 x ptr], ptr %474, i64 0, i64 1
  store ptr %475, ptr %472, align 8, !tbaa !73
  %476 = getelementptr inbounds ptr, ptr %468, i64 2
  %477 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %478 = getelementptr inbounds [9 x [8 x ptr]], ptr %477, i64 0, i64 5
  %479 = getelementptr inbounds [8 x ptr], ptr %478, i64 0, i64 7
  store ptr %479, ptr %476, align 8, !tbaa !73
  %480 = getelementptr inbounds ptr, ptr %468, i64 3
  %481 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %482 = getelementptr inbounds [9 x [8 x ptr]], ptr %481, i64 0, i64 3
  %483 = getelementptr inbounds [8 x ptr], ptr %482, i64 0, i64 3
  store ptr %483, ptr %480, align 8, !tbaa !73
  %484 = getelementptr inbounds ptr, ptr %468, i64 4
  %485 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %486 = getelementptr inbounds [9 x [8 x ptr]], ptr %485, i64 0, i64 1
  %487 = getelementptr inbounds [8 x ptr], ptr %486, i64 0, i64 1
  store ptr %487, ptr %484, align 8, !tbaa !73
  %488 = getelementptr inbounds ptr, ptr %468, i64 5
  %489 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %490 = getelementptr inbounds [9 x [8 x ptr]], ptr %489, i64 0, i64 3
  %491 = getelementptr inbounds [8 x ptr], ptr %490, i64 0, i64 3
  store ptr %491, ptr %488, align 8, !tbaa !73
  %492 = getelementptr inbounds ptr, ptr %468, i64 6
  %493 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %494 = getelementptr inbounds [9 x [8 x ptr]], ptr %493, i64 0, i64 5
  %495 = getelementptr inbounds [8 x ptr], ptr %494, i64 0, i64 7
  store ptr %495, ptr %492, align 8, !tbaa !73
  %496 = getelementptr inbounds ptr, ptr %468, i64 7
  %497 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %498 = getelementptr inbounds [9 x [8 x ptr]], ptr %497, i64 0, i64 1
  %499 = getelementptr inbounds [8 x ptr], ptr %498, i64 0, i64 1
  store ptr %499, ptr %496, align 8, !tbaa !73
  %500 = getelementptr inbounds [1 x [8 x ptr]], ptr %47, i64 2
  %501 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %502 = getelementptr inbounds [9 x [8 x ptr]], ptr %501, i64 0, i64 1
  %503 = getelementptr inbounds [8 x ptr], ptr %502, i64 0, i64 1
  store ptr %503, ptr %500, align 8, !tbaa !73
  %504 = getelementptr inbounds ptr, ptr %500, i64 1
  %505 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %506 = getelementptr inbounds [9 x [8 x ptr]], ptr %505, i64 0, i64 3
  %507 = getelementptr inbounds [8 x ptr], ptr %506, i64 0, i64 3
  store ptr %507, ptr %504, align 8, !tbaa !73
  %508 = getelementptr inbounds ptr, ptr %500, i64 2
  %509 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %510 = getelementptr inbounds [9 x [8 x ptr]], ptr %509, i64 0, i64 7
  %511 = getelementptr inbounds [8 x ptr], ptr %510, i64 0, i64 5
  store ptr %511, ptr %508, align 8, !tbaa !73
  %512 = getelementptr inbounds ptr, ptr %500, i64 3
  %513 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %514 = getelementptr inbounds [9 x [8 x ptr]], ptr %513, i64 0, i64 3
  %515 = getelementptr inbounds [8 x ptr], ptr %514, i64 0, i64 3
  store ptr %515, ptr %512, align 8, !tbaa !73
  %516 = getelementptr inbounds ptr, ptr %500, i64 4
  %517 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %518 = getelementptr inbounds [9 x [8 x ptr]], ptr %517, i64 0, i64 3
  %519 = getelementptr inbounds [8 x ptr], ptr %518, i64 0, i64 3
  store ptr %519, ptr %516, align 8, !tbaa !73
  %520 = getelementptr inbounds ptr, ptr %500, i64 5
  %521 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 0
  %522 = getelementptr inbounds [9 x [8 x ptr]], ptr %521, i64 0, i64 6
  %523 = getelementptr inbounds [8 x ptr], ptr %522, i64 0, i64 4
  store ptr %523, ptr %520, align 8, !tbaa !73
  %524 = getelementptr inbounds ptr, ptr %500, i64 6
  %525 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %526 = getelementptr inbounds [9 x [8 x ptr]], ptr %525, i64 0, i64 3
  %527 = getelementptr inbounds [8 x ptr], ptr %526, i64 0, i64 3
  store ptr %527, ptr %524, align 8, !tbaa !73
  %528 = getelementptr inbounds ptr, ptr %500, i64 7
  store ptr null, ptr %528, align 8, !tbaa !73
  %529 = getelementptr inbounds [1 x [8 x ptr]], ptr %47, i64 3
  store ptr null, ptr %529, align 8, !tbaa !73
  %530 = getelementptr inbounds ptr, ptr %529, i64 1
  %531 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %532 = getelementptr inbounds [9 x [8 x ptr]], ptr %531, i64 0, i64 3
  %533 = getelementptr inbounds [8 x ptr], ptr %532, i64 0, i64 3
  store ptr %533, ptr %530, align 8, !tbaa !73
  %534 = getelementptr inbounds ptr, ptr %529, i64 2
  %535 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %536 = getelementptr inbounds [9 x [8 x ptr]], ptr %535, i64 0, i64 3
  %537 = getelementptr inbounds [8 x ptr], ptr %536, i64 0, i64 3
  store ptr %537, ptr %534, align 8, !tbaa !73
  %538 = getelementptr inbounds ptr, ptr %529, i64 3
  %539 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %540 = getelementptr inbounds [9 x [8 x ptr]], ptr %539, i64 0, i64 3
  %541 = getelementptr inbounds [8 x ptr], ptr %540, i64 0, i64 3
  store ptr %541, ptr %538, align 8, !tbaa !73
  %542 = getelementptr inbounds ptr, ptr %529, i64 4
  %543 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %544 = getelementptr inbounds [9 x [8 x ptr]], ptr %543, i64 0, i64 1
  %545 = getelementptr inbounds [8 x ptr], ptr %544, i64 0, i64 1
  store ptr %545, ptr %542, align 8, !tbaa !73
  %546 = getelementptr inbounds ptr, ptr %529, i64 5
  %547 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %548 = getelementptr inbounds [9 x [8 x ptr]], ptr %547, i64 0, i64 3
  %549 = getelementptr inbounds [8 x ptr], ptr %548, i64 0, i64 3
  store ptr %549, ptr %546, align 8, !tbaa !73
  %550 = getelementptr inbounds ptr, ptr %529, i64 6
  %551 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %552 = getelementptr inbounds [9 x [8 x ptr]], ptr %551, i64 0, i64 3
  %553 = getelementptr inbounds [8 x ptr], ptr %552, i64 0, i64 3
  store ptr %553, ptr %550, align 8, !tbaa !73
  %554 = getelementptr inbounds ptr, ptr %529, i64 7
  store ptr null, ptr %554, align 8, !tbaa !73
  %555 = getelementptr inbounds [1 x [8 x ptr]], ptr %47, i64 4
  %556 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 1
  %557 = getelementptr inbounds [9 x [8 x ptr]], ptr %556, i64 0, i64 2
  %558 = getelementptr inbounds [8 x ptr], ptr %557, i64 0, i64 7
  store ptr %558, ptr %555, align 8, !tbaa !73
  %559 = getelementptr inbounds ptr, ptr %555, i64 1
  %560 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %561 = getelementptr inbounds [9 x [8 x ptr]], ptr %560, i64 0, i64 3
  %562 = getelementptr inbounds [8 x ptr], ptr %561, i64 0, i64 3
  store ptr %562, ptr %559, align 8, !tbaa !73
  %563 = getelementptr inbounds ptr, ptr %555, i64 2
  %564 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %565 = getelementptr inbounds [9 x [8 x ptr]], ptr %564, i64 0, i64 7
  %566 = getelementptr inbounds [8 x ptr], ptr %565, i64 0, i64 5
  store ptr %566, ptr %563, align 8, !tbaa !73
  %567 = getelementptr inbounds ptr, ptr %555, i64 3
  %568 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 0
  %569 = getelementptr inbounds [9 x [8 x ptr]], ptr %568, i64 0, i64 6
  %570 = getelementptr inbounds [8 x ptr], ptr %569, i64 0, i64 4
  store ptr %570, ptr %567, align 8, !tbaa !73
  %571 = getelementptr inbounds ptr, ptr %555, i64 4
  store ptr null, ptr %571, align 8, !tbaa !73
  %572 = getelementptr inbounds ptr, ptr %555, i64 5
  %573 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 1
  %574 = getelementptr inbounds [9 x [8 x ptr]], ptr %573, i64 0, i64 2
  %575 = getelementptr inbounds [8 x ptr], ptr %574, i64 0, i64 7
  store ptr %575, ptr %572, align 8, !tbaa !73
  %576 = getelementptr inbounds ptr, ptr %555, i64 6
  %577 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %578 = getelementptr inbounds [9 x [8 x ptr]], ptr %577, i64 0, i64 5
  %579 = getelementptr inbounds [8 x ptr], ptr %578, i64 0, i64 7
  store ptr %579, ptr %576, align 8, !tbaa !73
  %580 = getelementptr inbounds ptr, ptr %555, i64 7
  %581 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %582 = getelementptr inbounds [9 x [8 x ptr]], ptr %581, i64 0, i64 4
  %583 = getelementptr inbounds [8 x ptr], ptr %582, i64 0, i64 4
  store ptr %583, ptr %580, align 8, !tbaa !73
  %584 = getelementptr inbounds [1 x [8 x ptr]], ptr %47, i64 5
  store ptr null, ptr %584, align 8, !tbaa !73
  %585 = getelementptr inbounds ptr, ptr %584, i64 1
  %586 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 1
  %587 = getelementptr inbounds [9 x [8 x ptr]], ptr %586, i64 0, i64 2
  %588 = getelementptr inbounds [8 x ptr], ptr %587, i64 0, i64 7
  store ptr %588, ptr %585, align 8, !tbaa !73
  %589 = getelementptr inbounds ptr, ptr %584, i64 2
  %590 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %591 = getelementptr inbounds [9 x [8 x ptr]], ptr %590, i64 0, i64 5
  %592 = getelementptr inbounds [8 x ptr], ptr %591, i64 0, i64 7
  store ptr %592, ptr %589, align 8, !tbaa !73
  %593 = getelementptr inbounds ptr, ptr %584, i64 3
  %594 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %595 = getelementptr inbounds [9 x [8 x ptr]], ptr %594, i64 0, i64 4
  %596 = getelementptr inbounds [8 x ptr], ptr %595, i64 0, i64 4
  store ptr %596, ptr %593, align 8, !tbaa !73
  %597 = getelementptr inbounds ptr, ptr %584, i64 4
  %598 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %599 = getelementptr inbounds [9 x [8 x ptr]], ptr %598, i64 0, i64 3
  %600 = getelementptr inbounds [8 x ptr], ptr %599, i64 0, i64 3
  store ptr %600, ptr %597, align 8, !tbaa !73
  %601 = getelementptr inbounds ptr, ptr %584, i64 5
  %602 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %603 = getelementptr inbounds [9 x [8 x ptr]], ptr %602, i64 0, i64 3
  %604 = getelementptr inbounds [8 x ptr], ptr %603, i64 0, i64 3
  store ptr %604, ptr %601, align 8, !tbaa !73
  %605 = getelementptr inbounds ptr, ptr %584, i64 6
  %606 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %607 = getelementptr inbounds [9 x [8 x ptr]], ptr %606, i64 0, i64 3
  %608 = getelementptr inbounds [8 x ptr], ptr %607, i64 0, i64 3
  store ptr %608, ptr %605, align 8, !tbaa !73
  %609 = getelementptr inbounds ptr, ptr %584, i64 7
  %610 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %611 = getelementptr inbounds [9 x [8 x ptr]], ptr %610, i64 0, i64 3
  %612 = getelementptr inbounds [8 x ptr], ptr %611, i64 0, i64 3
  store ptr %612, ptr %609, align 8, !tbaa !73
  %613 = getelementptr inbounds [1 x [8 x ptr]], ptr %47, i64 6
  %614 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %615 = getelementptr inbounds [9 x [8 x ptr]], ptr %614, i64 0, i64 3
  %616 = getelementptr inbounds [8 x ptr], ptr %615, i64 0, i64 3
  store ptr %616, ptr %613, align 8, !tbaa !73
  %617 = getelementptr inbounds ptr, ptr %613, i64 1
  store ptr null, ptr %617, align 8, !tbaa !73
  %618 = getelementptr inbounds ptr, ptr %613, i64 2
  store ptr null, ptr %618, align 8, !tbaa !73
  %619 = getelementptr inbounds ptr, ptr %613, i64 3
  %620 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %621 = getelementptr inbounds [9 x [8 x ptr]], ptr %620, i64 0, i64 3
  %622 = getelementptr inbounds [8 x ptr], ptr %621, i64 0, i64 3
  store ptr %622, ptr %619, align 8, !tbaa !73
  %623 = getelementptr inbounds ptr, ptr %613, i64 4
  %624 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %625 = getelementptr inbounds [9 x [8 x ptr]], ptr %624, i64 0, i64 3
  %626 = getelementptr inbounds [8 x ptr], ptr %625, i64 0, i64 3
  store ptr %626, ptr %623, align 8, !tbaa !73
  %627 = getelementptr inbounds ptr, ptr %613, i64 5
  %628 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %629 = getelementptr inbounds [9 x [8 x ptr]], ptr %628, i64 0, i64 3
  %630 = getelementptr inbounds [8 x ptr], ptr %629, i64 0, i64 3
  store ptr %630, ptr %627, align 8, !tbaa !73
  %631 = getelementptr inbounds ptr, ptr %613, i64 6
  %632 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %633 = getelementptr inbounds [9 x [8 x ptr]], ptr %632, i64 0, i64 1
  %634 = getelementptr inbounds [8 x ptr], ptr %633, i64 0, i64 1
  store ptr %634, ptr %631, align 8, !tbaa !73
  %635 = getelementptr inbounds ptr, ptr %613, i64 7
  %636 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %637 = getelementptr inbounds [9 x [8 x ptr]], ptr %636, i64 0, i64 3
  %638 = getelementptr inbounds [8 x ptr], ptr %637, i64 0, i64 3
  store ptr %638, ptr %635, align 8, !tbaa !73
  %639 = getelementptr inbounds [1 x [8 x ptr]], ptr %47, i64 7
  store ptr null, ptr %639, align 8, !tbaa !73
  %640 = getelementptr inbounds ptr, ptr %639, i64 1
  %641 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %642 = getelementptr inbounds [9 x [8 x ptr]], ptr %641, i64 0, i64 3
  %643 = getelementptr inbounds [8 x ptr], ptr %642, i64 0, i64 3
  store ptr %643, ptr %640, align 8, !tbaa !73
  %644 = getelementptr inbounds ptr, ptr %639, i64 2
  store ptr null, ptr %644, align 8, !tbaa !73
  %645 = getelementptr inbounds ptr, ptr %639, i64 3
  %646 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %647 = getelementptr inbounds [9 x [8 x ptr]], ptr %646, i64 0, i64 7
  %648 = getelementptr inbounds [8 x ptr], ptr %647, i64 0, i64 5
  store ptr %648, ptr %645, align 8, !tbaa !73
  %649 = getelementptr inbounds ptr, ptr %639, i64 4
  %650 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %651 = getelementptr inbounds [9 x [8 x ptr]], ptr %650, i64 0, i64 3
  %652 = getelementptr inbounds [8 x ptr], ptr %651, i64 0, i64 3
  store ptr %652, ptr %649, align 8, !tbaa !73
  %653 = getelementptr inbounds ptr, ptr %639, i64 5
  %654 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %655 = getelementptr inbounds [9 x [8 x ptr]], ptr %654, i64 0, i64 5
  %656 = getelementptr inbounds [8 x ptr], ptr %655, i64 0, i64 7
  store ptr %656, ptr %653, align 8, !tbaa !73
  %657 = getelementptr inbounds ptr, ptr %639, i64 6
  %658 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %659 = getelementptr inbounds [9 x [8 x ptr]], ptr %658, i64 0, i64 3
  %660 = getelementptr inbounds [8 x ptr], ptr %659, i64 0, i64 3
  store ptr %660, ptr %657, align 8, !tbaa !73
  %661 = getelementptr inbounds ptr, ptr %639, i64 7
  store ptr null, ptr %661, align 8, !tbaa !73
  %662 = getelementptr inbounds [1 x [8 x ptr]], ptr %47, i64 8
  %663 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %664 = getelementptr inbounds [9 x [8 x ptr]], ptr %663, i64 0, i64 3
  %665 = getelementptr inbounds [8 x ptr], ptr %664, i64 0, i64 3
  store ptr %665, ptr %662, align 8, !tbaa !73
  %666 = getelementptr inbounds ptr, ptr %662, i64 1
  %667 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %668 = getelementptr inbounds [9 x [8 x ptr]], ptr %667, i64 0, i64 3
  %669 = getelementptr inbounds [8 x ptr], ptr %668, i64 0, i64 3
  store ptr %669, ptr %666, align 8, !tbaa !73
  %670 = getelementptr inbounds ptr, ptr %662, i64 2
  %671 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %672 = getelementptr inbounds [9 x [8 x ptr]], ptr %671, i64 0, i64 3
  %673 = getelementptr inbounds [8 x ptr], ptr %672, i64 0, i64 3
  store ptr %673, ptr %670, align 8, !tbaa !73
  %674 = getelementptr inbounds ptr, ptr %662, i64 3
  %675 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %676 = getelementptr inbounds [9 x [8 x ptr]], ptr %675, i64 0, i64 3
  %677 = getelementptr inbounds [8 x ptr], ptr %676, i64 0, i64 3
  store ptr %677, ptr %674, align 8, !tbaa !73
  %678 = getelementptr inbounds ptr, ptr %662, i64 4
  store ptr null, ptr %678, align 8, !tbaa !73
  %679 = getelementptr inbounds ptr, ptr %662, i64 5
  %680 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %681 = getelementptr inbounds [9 x [8 x ptr]], ptr %680, i64 0, i64 3
  %682 = getelementptr inbounds [8 x ptr], ptr %681, i64 0, i64 3
  store ptr %682, ptr %679, align 8, !tbaa !73
  %683 = getelementptr inbounds ptr, ptr %662, i64 6
  %684 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %685 = getelementptr inbounds [9 x [8 x ptr]], ptr %684, i64 0, i64 3
  %686 = getelementptr inbounds [8 x ptr], ptr %685, i64 0, i64 3
  store ptr %686, ptr %683, align 8, !tbaa !73
  %687 = getelementptr inbounds ptr, ptr %662, i64 7
  %688 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %689 = getelementptr inbounds [9 x [8 x ptr]], ptr %688, i64 0, i64 3
  %690 = getelementptr inbounds [8 x ptr], ptr %689, i64 0, i64 3
  store ptr %690, ptr %687, align 8, !tbaa !73
  %691 = getelementptr inbounds [1 x [8 x ptr]], ptr %47, i64 9
  %692 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %693 = getelementptr inbounds [9 x [8 x ptr]], ptr %692, i64 0, i64 3
  %694 = getelementptr inbounds [8 x ptr], ptr %693, i64 0, i64 3
  store ptr %694, ptr %691, align 8, !tbaa !73
  %695 = getelementptr inbounds ptr, ptr %691, i64 1
  store ptr null, ptr %695, align 8, !tbaa !73
  %696 = getelementptr inbounds ptr, ptr %691, i64 2
  %697 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %698 = getelementptr inbounds [9 x [8 x ptr]], ptr %697, i64 0, i64 7
  %699 = getelementptr inbounds [8 x ptr], ptr %698, i64 0, i64 5
  store ptr %699, ptr %696, align 8, !tbaa !73
  %700 = getelementptr inbounds ptr, ptr %691, i64 3
  %701 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %702 = getelementptr inbounds [9 x [8 x ptr]], ptr %701, i64 0, i64 5
  %703 = getelementptr inbounds [8 x ptr], ptr %702, i64 0, i64 7
  store ptr %703, ptr %700, align 8, !tbaa !73
  %704 = getelementptr inbounds ptr, ptr %691, i64 4
  %705 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %706 = getelementptr inbounds [9 x [8 x ptr]], ptr %705, i64 0, i64 3
  %707 = getelementptr inbounds [8 x ptr], ptr %706, i64 0, i64 3
  store ptr %707, ptr %704, align 8, !tbaa !73
  %708 = getelementptr inbounds ptr, ptr %691, i64 5
  %709 = getelementptr inbounds [3 x [9 x [8 x ptr]]], ptr %46, i64 0, i64 2
  %710 = getelementptr inbounds [9 x [8 x ptr]], ptr %709, i64 0, i64 3
  %711 = getelementptr inbounds [8 x ptr], ptr %710, i64 0, i64 3
  store ptr %711, ptr %708, align 8, !tbaa !73
  %712 = getelementptr inbounds ptr, ptr %691, i64 6
  store ptr null, ptr %712, align 8, !tbaa !73
  %713 = getelementptr inbounds ptr, ptr %691, i64 7
  store ptr null, ptr %713, align 8, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %48) #6
  store i32 -2040576513, ptr %48, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %49) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_107, i64 4), ptr %49, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %50) #6
  call void @llvm.lifetime.start.p0(ptr %51) #6
  call void @llvm.lifetime.start.p0(ptr %52) #6
  store i32 0, ptr %50, align 4, !tbaa !9
  br label %714

714:                                              ; preds = %721, %230
  %715 = load i32, ptr %50, align 4, !tbaa !9
  %716 = icmp slt i32 %715, 1
  br i1 %716, label %717, label %724

717:                                              ; preds = %714
  %718 = load i32, ptr %50, align 4, !tbaa !9
  %719 = sext i32 %718 to i64
  %720 = getelementptr inbounds [1 x ptr], ptr %44, i64 0, i64 %719
  store ptr null, ptr %720, align 8, !tbaa !88
  br label %721

721:                                              ; preds = %717
  %722 = load i32, ptr %50, align 4, !tbaa !9
  %723 = add nsw i32 %722, 1
  store i32 %723, ptr %50, align 4, !tbaa !9
  br label %714, !llvm.loop !245

724:                                              ; preds = %714
  %725 = getelementptr inbounds [5 x i32], ptr %10, i64 0, i64 4
  %726 = load i32, ptr %725, align 16, !tbaa !9
  %727 = load volatile ptr, ptr @g_723, align 8, !tbaa !88
  %728 = load ptr, ptr %727, align 8, !tbaa !110
  store ptr %728, ptr %31, align 8, !tbaa !110
  %729 = icmp eq ptr %728, @g_51
  br i1 %729, label %730, label %731

730:                                              ; preds = %724
  br label %731

731:                                              ; preds = %730, %724
  %732 = phi i1 [ false, %724 ], [ true, %730 ]
  %733 = zext i1 %732 to i32
  %734 = icmp ne i32 %726, %733
  br i1 %734, label %735, label %782

735:                                              ; preds = %731
  call void @llvm.lifetime.start.p0(ptr %53) #6
  store i64 549216950975232132, ptr %53, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %54) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %54, ptr align 16 @__const.func_110.l_918, i64 896, i1 false)
  call void @llvm.lifetime.start.p0(ptr %55) #6
  call void @llvm.lifetime.start.p0(ptr %56) #6
  call void @llvm.lifetime.start.p0(ptr %57) #6
  %736 = load ptr, ptr %33, align 8, !tbaa !73
  %737 = getelementptr inbounds [10 x [1 x [8 x ptr]]], ptr %47, i64 0, i64 8
  %738 = getelementptr inbounds [1 x [8 x ptr]], ptr %737, i64 0, i64 0
  %739 = getelementptr inbounds [8 x ptr], ptr %738, i64 0, i64 2
  %740 = load ptr, ptr %739, align 16, !tbaa !73
  %741 = icmp eq ptr %736, %740
  %742 = zext i1 %741 to i32
  store i32 %742, ptr %48, align 4, !tbaa !9
  %743 = sext i32 %742 to i64
  %744 = load i64, ptr %53, align 8, !tbaa !17
  %745 = and i64 %744, %743
  store i64 %745, ptr %53, align 8, !tbaa !17
  %746 = load ptr, ptr %22, align 8, !tbaa !48
  %747 = load i32, ptr %746, align 4, !tbaa !9
  %748 = sext i32 %747 to i64
  %749 = or i64 %748, %745
  %750 = trunc i64 %749 to i32
  store i32 %750, ptr %746, align 4, !tbaa !9
  %751 = sext i32 %750 to i64
  %752 = xor i64 %751, 20550
  %753 = trunc i64 %752 to i16
  %754 = call ptr @func_83(i16 noundef signext %753)
  store ptr %754, ptr %39, align 8, !tbaa !48
  store i8 24, ptr %3, align 1, !tbaa !16
  br label %755

755:                                              ; preds = %778, %735
  %756 = load i8, ptr %3, align 1, !tbaa !16
  %757 = zext i8 %756 to i32
  %758 = icmp sle i32 %757, 52
  br i1 %758, label %759, label %781

759:                                              ; preds = %755
  call void @llvm.lifetime.start.p0(ptr %58) #6
  store ptr null, ptr %58, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %59) #6
  store ptr @g_206, ptr %59, align 8, !tbaa !58
  %760 = load volatile ptr, ptr @g_448, align 8, !tbaa !52
  %761 = load i64, ptr %760, align 8, !tbaa !17
  %762 = icmp ne i64 %761, 0
  %763 = xor i1 %762, true
  %764 = zext i1 %763 to i32
  %765 = load ptr, ptr %22, align 8, !tbaa !48
  %766 = load i32, ptr %765, align 4, !tbaa !9
  %767 = and i32 %766, %764
  store i32 %767, ptr %765, align 4, !tbaa !9
  %768 = load ptr, ptr %58, align 8, !tbaa !52
  store ptr %768, ptr getelementptr inbounds nuw (i8, ptr @g_925, i64 16), align 16, !tbaa !52
  %769 = load ptr, ptr %41, align 8, !tbaa !52
  %770 = icmp eq ptr %768, %769
  %771 = zext i1 %770 to i32
  %772 = load ptr, ptr %59, align 8, !tbaa !58
  store ptr @g_107, ptr %772, align 8, !tbaa !48
  %773 = load ptr, ptr %49, align 8, !tbaa !48
  %774 = icmp eq ptr @g_107, %773
  %775 = zext i1 %774 to i32
  %776 = trunc i32 %775 to i16
  %777 = call ptr @func_83(i16 noundef signext %776)
  store ptr %777, ptr %39, align 8, !tbaa !48
  call void @llvm.lifetime.end.p0(ptr %59) #6
  call void @llvm.lifetime.end.p0(ptr %58) #6
  br label %778

778:                                              ; preds = %759
  %779 = load i8, ptr %3, align 1, !tbaa !16
  %780 = add i8 %779, 1
  store i8 %780, ptr %3, align 1, !tbaa !16
  br label %755, !llvm.loop !246

781:                                              ; preds = %755
  call void @llvm.lifetime.end.p0(ptr %57) #6
  call void @llvm.lifetime.end.p0(ptr %56) #6
  call void @llvm.lifetime.end.p0(ptr %55) #6
  call void @llvm.lifetime.end.p0(ptr %54) #6
  call void @llvm.lifetime.end.p0(ptr %53) #6
  br label %1004

782:                                              ; preds = %731
  call void @llvm.lifetime.start.p0(ptr %60) #6
  store i32 1560049201, ptr %60, align 4, !tbaa !9
  br label %783

783:                                              ; preds = %988, %782
  %784 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_30, i64 24), align 8, !tbaa !17
  %785 = load i8, ptr %3, align 1, !tbaa !16
  %786 = zext i8 %785 to i32
  %787 = getelementptr inbounds [10 x [8 x i32]], ptr %4, i64 0, i64 1
  %788 = getelementptr inbounds [8 x i32], ptr %787, i64 0, i64 4
  %789 = load i32, ptr %788, align 16, !tbaa !9
  %790 = call i32 @safe_mod_func_uint32_t_u_u(i32 noundef %786, i32 noundef %789)
  %791 = zext i32 %790 to i64
  %792 = and i64 %791, 583137037
  %793 = icmp ne i64 %792, 0
  br i1 %793, label %795, label %794

794:                                              ; preds = %783
  br label %795

795:                                              ; preds = %794, %783
  %796 = phi i1 [ true, %783 ], [ true, %794 ]
  %797 = zext i1 %796 to i32
  %798 = load i32, ptr %60, align 4, !tbaa !9
  %799 = icmp eq i32 %797, %798
  %800 = zext i1 %799 to i32
  %801 = trunc i32 %800 to i8
  %802 = call signext i8 @safe_rshift_func_int8_t_s_u(i8 noundef signext %801, i32 noundef 4)
  %803 = sext i8 %802 to i32
  %804 = load i32, ptr %42, align 4, !tbaa !9
  %805 = xor i32 %804, %803
  store i32 %805, ptr %42, align 4, !tbaa !9
  %806 = sext i32 %805 to i64
  %807 = icmp slt i64 1, %806
  %808 = zext i1 %807 to i32
  %809 = load i8, ptr %3, align 1, !tbaa !16
  %810 = zext i8 %809 to i32
  %811 = icmp slt i32 %808, %810
  %812 = zext i1 %811 to i32
  %813 = load i32, ptr %48, align 4, !tbaa !9
  %814 = icmp sle i32 %812, %813
  %815 = zext i1 %814 to i32
  %816 = load ptr, ptr %27, align 8, !tbaa !48
  %817 = load i32, ptr %816, align 4, !tbaa !9
  %818 = xor i32 %817, %815
  store i32 %818, ptr %816, align 4, !tbaa !9
  %819 = sext i32 %818 to i64
  %820 = and i64 %784, %819
  %821 = trunc i64 %820 to i32
  %822 = load ptr, ptr %49, align 8, !tbaa !48
  store i32 %821, ptr %822, align 4, !tbaa !9
  store i64 -1, ptr %11, align 8, !tbaa !17
  br label %823

823:                                              ; preds = %982, %795
  %824 = load i64, ptr %11, align 8, !tbaa !17
  %825 = icmp ne i64 %824, -23
  br i1 %825, label %826, label %985

826:                                              ; preds = %823
  call void @llvm.lifetime.start.p0(ptr %61) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %61, ptr align 4 @__const.func_110.l_946, i64 4, i1 false)
  call void @llvm.lifetime.start.p0(ptr %62) #6
  store ptr %61, ptr %62, align 8, !tbaa !14
  %827 = getelementptr inbounds ptr, ptr %62, i64 1
  store ptr %40, ptr %827, align 8, !tbaa !14
  %828 = getelementptr inbounds ptr, ptr %62, i64 2
  store ptr @g_51, ptr %828, align 8, !tbaa !14
  %829 = getelementptr inbounds ptr, ptr %62, i64 3
  store ptr %40, ptr %829, align 8, !tbaa !14
  %830 = getelementptr inbounds ptr, ptr %62, i64 4
  store ptr @g_51, ptr %830, align 8, !tbaa !14
  %831 = getelementptr inbounds ptr, ptr %62, i64 5
  store ptr %40, ptr %831, align 8, !tbaa !14
  %832 = getelementptr inbounds ptr, ptr %62, i64 6
  store ptr @g_51, ptr %832, align 8, !tbaa !14
  %833 = getelementptr inbounds [7 x ptr], ptr %62, i64 1
  store ptr @g_51, ptr %833, align 8, !tbaa !14
  %834 = getelementptr inbounds ptr, ptr %833, i64 1
  store ptr @g_51, ptr %834, align 8, !tbaa !14
  %835 = getelementptr inbounds ptr, ptr %833, i64 2
  store ptr @g_51, ptr %835, align 8, !tbaa !14
  %836 = getelementptr inbounds ptr, ptr %833, i64 3
  store ptr @g_51, ptr %836, align 8, !tbaa !14
  %837 = getelementptr inbounds ptr, ptr %833, i64 4
  store ptr %40, ptr %837, align 8, !tbaa !14
  %838 = getelementptr inbounds ptr, ptr %833, i64 5
  store ptr null, ptr %838, align 8, !tbaa !14
  %839 = getelementptr inbounds ptr, ptr %833, i64 6
  store ptr %40, ptr %839, align 8, !tbaa !14
  %840 = getelementptr inbounds [7 x ptr], ptr %62, i64 2
  store ptr null, ptr %840, align 8, !tbaa !14
  %841 = getelementptr inbounds ptr, ptr %840, i64 1
  store ptr null, ptr %841, align 8, !tbaa !14
  %842 = getelementptr inbounds ptr, ptr %840, i64 2
  store ptr %40, ptr %842, align 8, !tbaa !14
  %843 = getelementptr inbounds ptr, ptr %840, i64 3
  store ptr %40, ptr %843, align 8, !tbaa !14
  %844 = getelementptr inbounds ptr, ptr %840, i64 4
  store ptr @g_51, ptr %844, align 8, !tbaa !14
  %845 = getelementptr inbounds ptr, ptr %840, i64 5
  store ptr @g_51, ptr %845, align 8, !tbaa !14
  %846 = getelementptr inbounds ptr, ptr %840, i64 6
  store ptr @g_51, ptr %846, align 8, !tbaa !14
  %847 = getelementptr inbounds [7 x ptr], ptr %62, i64 3
  store ptr %40, ptr %847, align 8, !tbaa !14
  %848 = getelementptr inbounds ptr, ptr %847, i64 1
  store ptr %61, ptr %848, align 8, !tbaa !14
  %849 = getelementptr inbounds ptr, ptr %847, i64 2
  store ptr @g_51, ptr %849, align 8, !tbaa !14
  %850 = getelementptr inbounds ptr, ptr %847, i64 3
  store ptr %61, ptr %850, align 8, !tbaa !14
  %851 = getelementptr inbounds ptr, ptr %847, i64 4
  store ptr %40, ptr %851, align 8, !tbaa !14
  %852 = getelementptr inbounds ptr, ptr %847, i64 5
  store ptr @g_51, ptr %852, align 8, !tbaa !14
  %853 = getelementptr inbounds ptr, ptr %847, i64 6
  store ptr @g_51, ptr %853, align 8, !tbaa !14
  %854 = getelementptr inbounds [7 x ptr], ptr %62, i64 4
  store ptr %61, ptr %854, align 8, !tbaa !14
  %855 = getelementptr inbounds ptr, ptr %854, i64 1
  store ptr null, ptr %855, align 8, !tbaa !14
  %856 = getelementptr inbounds ptr, ptr %854, i64 2
  store ptr %61, ptr %856, align 8, !tbaa !14
  %857 = getelementptr inbounds ptr, ptr %854, i64 3
  store ptr %61, ptr %857, align 8, !tbaa !14
  %858 = getelementptr inbounds ptr, ptr %854, i64 4
  store ptr @g_51, ptr %858, align 8, !tbaa !14
  %859 = getelementptr inbounds ptr, ptr %854, i64 5
  store ptr %40, ptr %859, align 8, !tbaa !14
  %860 = getelementptr inbounds ptr, ptr %854, i64 6
  store ptr %40, ptr %860, align 8, !tbaa !14
  %861 = getelementptr inbounds [7 x ptr], ptr %62, i64 5
  store ptr @g_51, ptr %861, align 8, !tbaa !14
  %862 = getelementptr inbounds ptr, ptr %861, i64 1
  store ptr %40, ptr %862, align 8, !tbaa !14
  %863 = getelementptr inbounds ptr, ptr %861, i64 2
  store ptr @g_51, ptr %863, align 8, !tbaa !14
  %864 = getelementptr inbounds ptr, ptr %861, i64 3
  store ptr null, ptr %864, align 8, !tbaa !14
  %865 = getelementptr inbounds ptr, ptr %861, i64 4
  store ptr null, ptr %865, align 8, !tbaa !14
  %866 = getelementptr inbounds ptr, ptr %861, i64 5
  store ptr @g_51, ptr %866, align 8, !tbaa !14
  %867 = getelementptr inbounds ptr, ptr %861, i64 6
  store ptr %40, ptr %867, align 8, !tbaa !14
  %868 = getelementptr inbounds [6 x [7 x ptr]], ptr %62, i64 1
  store ptr %61, ptr %868, align 8, !tbaa !14
  %869 = getelementptr inbounds ptr, ptr %868, i64 1
  store ptr %61, ptr %869, align 8, !tbaa !14
  %870 = getelementptr inbounds ptr, ptr %868, i64 2
  store ptr null, ptr %870, align 8, !tbaa !14
  %871 = getelementptr inbounds ptr, ptr %868, i64 3
  store ptr null, ptr %871, align 8, !tbaa !14
  %872 = getelementptr inbounds ptr, ptr %868, i64 4
  store ptr null, ptr %872, align 8, !tbaa !14
  %873 = getelementptr inbounds ptr, ptr %868, i64 5
  store ptr %40, ptr %873, align 8, !tbaa !14
  %874 = getelementptr inbounds ptr, ptr %868, i64 6
  store ptr %40, ptr %874, align 8, !tbaa !14
  %875 = getelementptr inbounds [7 x ptr], ptr %868, i64 1
  store ptr %40, ptr %875, align 8, !tbaa !14
  %876 = getelementptr inbounds ptr, ptr %875, i64 1
  store ptr null, ptr %876, align 8, !tbaa !14
  %877 = getelementptr inbounds ptr, ptr %875, i64 2
  store ptr %40, ptr %877, align 8, !tbaa !14
  %878 = getelementptr inbounds ptr, ptr %875, i64 3
  store ptr @g_51, ptr %878, align 8, !tbaa !14
  %879 = getelementptr inbounds ptr, ptr %875, i64 4
  store ptr %40, ptr %879, align 8, !tbaa !14
  %880 = getelementptr inbounds ptr, ptr %875, i64 5
  store ptr null, ptr %880, align 8, !tbaa !14
  %881 = getelementptr inbounds ptr, ptr %875, i64 6
  store ptr %40, ptr %881, align 8, !tbaa !14
  %882 = getelementptr inbounds [7 x ptr], ptr %868, i64 2
  store ptr null, ptr %882, align 8, !tbaa !14
  %883 = getelementptr inbounds ptr, ptr %882, i64 1
  store ptr %61, ptr %883, align 8, !tbaa !14
  %884 = getelementptr inbounds ptr, ptr %882, i64 2
  store ptr %61, ptr %884, align 8, !tbaa !14
  %885 = getelementptr inbounds ptr, ptr %882, i64 3
  store ptr null, ptr %885, align 8, !tbaa !14
  %886 = getelementptr inbounds ptr, ptr %882, i64 4
  store ptr @g_51, ptr %886, align 8, !tbaa !14
  %887 = getelementptr inbounds ptr, ptr %882, i64 5
  store ptr %40, ptr %887, align 8, !tbaa !14
  %888 = getelementptr inbounds ptr, ptr %882, i64 6
  store ptr %61, ptr %888, align 8, !tbaa !14
  %889 = getelementptr inbounds [7 x ptr], ptr %868, i64 3
  store ptr @g_51, ptr %889, align 8, !tbaa !14
  %890 = getelementptr inbounds ptr, ptr %889, i64 1
  store ptr %40, ptr %890, align 8, !tbaa !14
  %891 = getelementptr inbounds ptr, ptr %889, i64 2
  store ptr %40, ptr %891, align 8, !tbaa !14
  %892 = getelementptr inbounds ptr, ptr %889, i64 3
  store ptr null, ptr %892, align 8, !tbaa !14
  %893 = getelementptr inbounds ptr, ptr %889, i64 4
  store ptr %61, ptr %893, align 8, !tbaa !14
  %894 = getelementptr inbounds ptr, ptr %889, i64 5
  store ptr %61, ptr %894, align 8, !tbaa !14
  %895 = getelementptr inbounds ptr, ptr %889, i64 6
  store ptr %61, ptr %895, align 8, !tbaa !14
  %896 = getelementptr inbounds [7 x ptr], ptr %868, i64 4
  store ptr %61, ptr %896, align 8, !tbaa !14
  %897 = getelementptr inbounds ptr, ptr %896, i64 1
  store ptr @g_51, ptr %897, align 8, !tbaa !14
  %898 = getelementptr inbounds ptr, ptr %896, i64 2
  store ptr %40, ptr %898, align 8, !tbaa !14
  %899 = getelementptr inbounds ptr, ptr %896, i64 3
  store ptr %61, ptr %899, align 8, !tbaa !14
  %900 = getelementptr inbounds ptr, ptr %896, i64 4
  store ptr %40, ptr %900, align 8, !tbaa !14
  %901 = getelementptr inbounds ptr, ptr %896, i64 5
  store ptr @g_51, ptr %901, align 8, !tbaa !14
  %902 = getelementptr inbounds ptr, ptr %896, i64 6
  store ptr %61, ptr %902, align 8, !tbaa !14
  %903 = getelementptr inbounds [7 x ptr], ptr %868, i64 5
  store ptr @g_51, ptr %903, align 8, !tbaa !14
  %904 = getelementptr inbounds ptr, ptr %903, i64 1
  store ptr @g_51, ptr %904, align 8, !tbaa !14
  %905 = getelementptr inbounds ptr, ptr %903, i64 2
  store ptr null, ptr %905, align 8, !tbaa !14
  %906 = getelementptr inbounds ptr, ptr %903, i64 3
  store ptr %61, ptr %906, align 8, !tbaa !14
  %907 = getelementptr inbounds ptr, ptr %903, i64 4
  store ptr @g_51, ptr %907, align 8, !tbaa !14
  %908 = getelementptr inbounds ptr, ptr %903, i64 5
  store ptr %40, ptr %908, align 8, !tbaa !14
  %909 = getelementptr inbounds ptr, ptr %903, i64 6
  store ptr %40, ptr %909, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %63) #6
  store ptr null, ptr %63, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %64) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %64, ptr align 16 @__const.func_110.l_954, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %65) #6
  store i32 1, ptr %65, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %66) #6
  call void @llvm.lifetime.start.p0(ptr %67) #6
  call void @llvm.lifetime.start.p0(ptr %68) #6
  %910 = load i8, ptr %3, align 1, !tbaa !16
  %911 = zext i8 %910 to i16
  %912 = load ptr, ptr %34, align 8, !tbaa !14
  %913 = getelementptr inbounds [2 x [6 x [7 x ptr]]], ptr %62, i64 0, i64 0
  %914 = getelementptr inbounds [6 x [7 x ptr]], ptr %913, i64 0, i64 0
  %915 = getelementptr inbounds [7 x ptr], ptr %914, i64 0, i64 4
  %916 = load ptr, ptr %915, align 16, !tbaa !14
  %917 = icmp eq ptr %912, %916
  %918 = zext i1 %917 to i32
  %919 = trunc i32 %918 to i16
  %920 = load ptr, ptr %39, align 8, !tbaa !48
  %921 = load i32, ptr %920, align 4, !tbaa !9
  %922 = trunc i32 %921 to i16
  %923 = call zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %919, i16 noundef zeroext %922)
  %924 = zext i16 %923 to i32
  %925 = load i32, ptr %48, align 4, !tbaa !9
  %926 = or i32 %925, %924
  store i32 %926, ptr %48, align 4, !tbaa !9
  %927 = load i8, ptr %3, align 1, !tbaa !16
  %928 = zext i8 %927 to i32
  %929 = call i32 @safe_div_func_int32_t_s_s(i32 noundef %926, i32 noundef %928)
  %930 = load ptr, ptr %49, align 8, !tbaa !48
  store i32 %929, ptr %930, align 4, !tbaa !9
  %931 = icmp ne i32 %929, 0
  br i1 %931, label %936, label %932

932:                                              ; preds = %826
  %933 = load i8, ptr %3, align 1, !tbaa !16
  %934 = zext i8 %933 to i32
  %935 = icmp ne i32 %934, 0
  br label %936

936:                                              ; preds = %932, %826
  %937 = phi i1 [ true, %826 ], [ %935, %932 ]
  %938 = zext i1 %937 to i32
  %939 = trunc i32 %938 to i8
  %940 = load i8, ptr %3, align 1, !tbaa !16
  %941 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %939, i8 noundef signext %940)
  %942 = sext i8 %941 to i32
  %943 = load ptr, ptr %23, align 8, !tbaa !48
  store i32 %942, ptr %943, align 4, !tbaa !9
  br i1 true, label %944, label %948

944:                                              ; preds = %936
  %945 = load ptr, ptr %39, align 8, !tbaa !48
  %946 = load i32, ptr %945, align 4, !tbaa !9
  %947 = icmp ne i32 %946, 0
  br label %948

948:                                              ; preds = %944, %936
  %949 = phi i1 [ false, %936 ], [ %947, %944 ]
  %950 = zext i1 %949 to i32
  %951 = load volatile ptr, ptr @g_448, align 8, !tbaa !52
  %952 = load i64, ptr %951, align 8, !tbaa !17
  %953 = load i32, ptr @g_97, align 4, !tbaa !9
  %954 = zext i32 %953 to i64
  %955 = icmp ugt i64 %952, %954
  %956 = zext i1 %955 to i32
  %957 = trunc i32 %956 to i16
  %958 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %957, i16 noundef signext 0)
  %959 = sext i16 %958 to i32
  %960 = load i16, ptr @g_306, align 2, !tbaa !24
  %961 = sext i16 %960 to i32
  %962 = xor i32 %959, %961
  %963 = trunc i32 %962 to i16
  %964 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %963, i16 noundef zeroext -1)
  %965 = zext i16 %964 to i32
  %966 = load i8, ptr %3, align 1, !tbaa !16
  %967 = zext i8 %966 to i32
  %968 = icmp slt i32 %965, %967
  %969 = zext i1 %968 to i32
  %970 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %911, i32 noundef %969)
  %971 = zext i16 %970 to i32
  store i32 %971, ptr %42, align 4, !tbaa !9
  store i32 %971, ptr %65, align 4, !tbaa !9
  %972 = load ptr, ptr @g_760, align 8, !tbaa !95
  %973 = load volatile ptr, ptr %972, align 8, !tbaa !58
  store ptr %42, ptr %973, align 8, !tbaa !48
  %974 = load i8, ptr %3, align 1, !tbaa !16
  %975 = icmp ne i8 %974, 0
  br i1 %975, label %976, label %977

976:                                              ; preds = %948
  store i32 27, ptr %69, align 4
  br label %979

977:                                              ; preds = %948
  %978 = load ptr, ptr @g_121, align 8, !tbaa !58
  store ptr null, ptr %978, align 8, !tbaa !48
  store i32 0, ptr %69, align 4
  br label %979

979:                                              ; preds = %977, %976
  call void @llvm.lifetime.end.p0(ptr %68) #6
  call void @llvm.lifetime.end.p0(ptr %67) #6
  call void @llvm.lifetime.end.p0(ptr %66) #6
  call void @llvm.lifetime.end.p0(ptr %65) #6
  call void @llvm.lifetime.end.p0(ptr %64) #6
  call void @llvm.lifetime.end.p0(ptr %63) #6
  call void @llvm.lifetime.end.p0(ptr %62) #6
  call void @llvm.lifetime.end.p0(ptr %61) #6
  %980 = load i32, ptr %69, align 4
  switch i32 %980, label %1364 [
    i32 0, label %981
    i32 27, label %982
  ]

981:                                              ; preds = %979
  br label %982

982:                                              ; preds = %981, %979
  %983 = load i64, ptr %11, align 8, !tbaa !17
  %984 = add nsw i64 %983, -1
  store i64 %984, ptr %11, align 8, !tbaa !17
  br label %823, !llvm.loop !247

985:                                              ; preds = %823
  %986 = load i32, ptr %60, align 4, !tbaa !9
  %987 = icmp ne i32 %986, 0
  br i1 %987, label %988, label %989

988:                                              ; preds = %985
  br label %783

989:                                              ; preds = %985
  store i32 0, ptr %48, align 4, !tbaa !9
  br label %990

990:                                              ; preds = %995, %989
  %991 = load i32, ptr %48, align 4, !tbaa !9
  %992 = icmp ne i32 %991, 14
  br i1 %992, label %993, label %1000

993:                                              ; preds = %990
  %994 = load ptr, ptr %13, align 8, !tbaa !58
  store ptr %994, ptr %2, align 8
  store i32 1, ptr %69, align 4
  br label %1001

995:                                              ; No predecessors!
  %996 = load i32, ptr %48, align 4, !tbaa !9
  %997 = trunc i32 %996 to i8
  %998 = call zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %997, i8 noundef zeroext 2)
  %999 = zext i8 %998 to i32
  store i32 %999, ptr %48, align 4, !tbaa !9
  br label %990, !llvm.loop !248

1000:                                             ; preds = %990
  store i32 0, ptr %69, align 4
  br label %1001

1001:                                             ; preds = %1000, %993
  call void @llvm.lifetime.end.p0(ptr %60) #6
  %1002 = load i32, ptr %69, align 4
  switch i32 %1002, label %1005 [
    i32 0, label %1003
  ]

1003:                                             ; preds = %1001
  br label %1004

1004:                                             ; preds = %1003, %781
  store i32 0, ptr %69, align 4
  br label %1005

1005:                                             ; preds = %1004, %1001
  call void @llvm.lifetime.end.p0(ptr %52) #6
  call void @llvm.lifetime.end.p0(ptr %51) #6
  call void @llvm.lifetime.end.p0(ptr %50) #6
  call void @llvm.lifetime.end.p0(ptr %49) #6
  call void @llvm.lifetime.end.p0(ptr %48) #6
  call void @llvm.lifetime.end.p0(ptr %47) #6
  call void @llvm.lifetime.end.p0(ptr %46) #6
  call void @llvm.lifetime.end.p0(ptr %45) #6
  call void @llvm.lifetime.end.p0(ptr %44) #6
  %1006 = load i32, ptr %69, align 4
  switch i32 %1006, label %1026 [
    i32 0, label %1007
  ]

1007:                                             ; preds = %1005
  br label %1018

1008:                                             ; preds = %227
  %1009 = load i32, ptr @g_51, align 4, !tbaa !16
  %1010 = icmp ne i32 %1009, 0
  br i1 %1010, label %1011, label %1012

1011:                                             ; preds = %1008
  store i32 17, ptr %69, align 4
  br label %1026

1012:                                             ; preds = %1008
  %1013 = load volatile ptr, ptr @g_723, align 8, !tbaa !88
  %1014 = load ptr, ptr %1013, align 8, !tbaa !110
  %1015 = load volatile ptr, ptr @g_963, align 8, !tbaa !88
  store ptr %1014, ptr %1015, align 8, !tbaa !110
  %1016 = load i32, ptr %14, align 4, !tbaa !9
  %1017 = add i32 %1016, -1
  store i32 %1017, ptr %14, align 4, !tbaa !9
  br label %1018

1018:                                             ; preds = %1012, %1007
  %1019 = load i8, ptr %3, align 1, !tbaa !16
  %1020 = zext i8 %1019 to i16
  %1021 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext 1, i16 noundef zeroext %1020)
  %1022 = zext i16 %1021 to i32
  %1023 = load volatile ptr, ptr @g_971, align 8, !tbaa !48
  %1024 = load i32, ptr %1023, align 4, !tbaa !9
  %1025 = and i32 %1024, %1022
  store i32 %1025, ptr %1023, align 4, !tbaa !9
  store ptr @g_122, ptr %2, align 8
  store i32 1, ptr %69, align 4
  br label %1026

1026:                                             ; preds = %1018, %1011, %1005
  call void @llvm.lifetime.end.p0(ptr %43) #6
  call void @llvm.lifetime.end.p0(ptr %42) #6
  call void @llvm.lifetime.end.p0(ptr %41) #6
  call void @llvm.lifetime.end.p0(ptr %40) #6
  call void @llvm.lifetime.end.p0(ptr %39) #6
  %1027 = load i32, ptr %69, align 4
  switch i32 %1027, label %1035 [
    i32 17, label %179
  ]

1028:                                             ; preds = %211
  %1029 = load ptr, ptr %22, align 8, !tbaa !48
  %1030 = load i32, ptr %1029, align 4, !tbaa !9
  %1031 = load ptr, ptr @g_715, align 8, !tbaa !48
  %1032 = load volatile i32, ptr %1031, align 4, !tbaa !9
  %1033 = xor i32 %1032, %1030
  store volatile i32 %1033, ptr %1031, align 4, !tbaa !9
  br label %1034

1034:                                             ; preds = %1028
  store i32 0, ptr %69, align 4
  br label %1035

1035:                                             ; preds = %1034, %1026
  call void @llvm.lifetime.end.p0(ptr %38) #6
  call void @llvm.lifetime.end.p0(ptr %37) #6
  call void @llvm.lifetime.end.p0(ptr %36) #6
  call void @llvm.lifetime.end.p0(ptr %35) #6
  call void @llvm.lifetime.end.p0(ptr %34) #6
  call void @llvm.lifetime.end.p0(ptr %33) #6
  call void @llvm.lifetime.end.p0(ptr %32) #6
  call void @llvm.lifetime.end.p0(ptr %31) #6
  call void @llvm.lifetime.end.p0(ptr %30) #6
  call void @llvm.lifetime.end.p0(ptr %29) #6
  call void @llvm.lifetime.end.p0(ptr %28) #6
  call void @llvm.lifetime.end.p0(ptr %27) #6
  call void @llvm.lifetime.end.p0(ptr %26) #6
  call void @llvm.lifetime.end.p0(ptr %25) #6
  call void @llvm.lifetime.end.p0(ptr %24) #6
  call void @llvm.lifetime.end.p0(ptr %23) #6
  call void @llvm.lifetime.end.p0(ptr %22) #6
  %1036 = load i32, ptr %69, align 4
  switch i32 %1036, label %1362 [
    i32 0, label %1037
  ]

1037:                                             ; preds = %1035
  br label %1056

1038:                                             ; preds = %168
  call void @llvm.lifetime.start.p0(ptr %70) #6
  store i32 5, ptr %70, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %71) #6
  store ptr %70, ptr %71, align 8, !tbaa !48
  %1039 = getelementptr inbounds ptr, ptr %71, i64 1
  store ptr %70, ptr %1039, align 8, !tbaa !48
  %1040 = getelementptr inbounds ptr, ptr %71, i64 2
  store ptr %70, ptr %1040, align 8, !tbaa !48
  %1041 = getelementptr inbounds ptr, ptr %71, i64 3
  store ptr %70, ptr %1041, align 8, !tbaa !48
  %1042 = getelementptr inbounds ptr, ptr %71, i64 4
  store ptr %70, ptr %1042, align 8, !tbaa !48
  %1043 = getelementptr inbounds ptr, ptr %71, i64 5
  store ptr %70, ptr %1043, align 8, !tbaa !48
  %1044 = getelementptr inbounds ptr, ptr %71, i64 6
  store ptr %70, ptr %1044, align 8, !tbaa !48
  %1045 = getelementptr inbounds ptr, ptr %71, i64 7
  store ptr %70, ptr %1045, align 8, !tbaa !48
  %1046 = getelementptr inbounds ptr, ptr %71, i64 8
  store ptr %70, ptr %1046, align 8, !tbaa !48
  %1047 = getelementptr inbounds ptr, ptr %71, i64 9
  store ptr %70, ptr %1047, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %72) #6
  %1048 = load i32, ptr %70, align 4, !tbaa !9
  %1049 = add i32 %1048, -1
  store i32 %1049, ptr %70, align 4, !tbaa !9
  %1050 = load i8, ptr %3, align 1, !tbaa !16
  %1051 = zext i8 %1050 to i32
  %1052 = load i8, ptr %3, align 1, !tbaa !16
  %1053 = zext i8 %1052 to i32
  %1054 = xor i32 %1051, %1053
  %1055 = load volatile ptr, ptr @g_971, align 8, !tbaa !48
  store i32 %1054, ptr %1055, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %72) #6
  call void @llvm.lifetime.end.p0(ptr %71) #6
  call void @llvm.lifetime.end.p0(ptr %70) #6
  br label %1056

1056:                                             ; preds = %1038, %1037
  %1057 = load i8, ptr %3, align 1, !tbaa !16
  %1058 = zext i8 %1057 to i16
  %1059 = call ptr @func_83(i16 noundef signext %1058)
  %1060 = load volatile ptr, ptr @g_976, align 8, !tbaa !58
  store ptr %1059, ptr %1060, align 8, !tbaa !48
  store i16 0, ptr @g_471, align 2, !tbaa !24
  br label %1061

1061:                                             ; preds = %1357, %1056
  %1062 = load i16, ptr @g_471, align 2, !tbaa !24
  %1063 = zext i16 %1062 to i32
  %1064 = icmp sge i32 %1063, 29
  br i1 %1064, label %1065, label %1360

1065:                                             ; preds = %1061
  call void @llvm.lifetime.start.p0(ptr %73) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %73, ptr align 16 @__const.func_110.l_1009, i64 64, i1 false)
  call void @llvm.lifetime.start.p0(ptr %74) #6
  store i32 -2, ptr %74, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %75) #6
  store i32 -6, ptr %75, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %76) #6
  store i32 0, ptr %76, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %77) #6
  store i32 -23, ptr @g_97, align 4, !tbaa !9
  br label %1066

1066:                                             ; preds = %1350, %1065
  %1067 = load i32, ptr @g_97, align 4, !tbaa !9
  %1068 = icmp ult i32 %1067, 31
  br i1 %1068, label %1069, label %1353

1069:                                             ; preds = %1066
  call void @llvm.lifetime.start.p0(ptr %78) #6
  store i64 2267009967752447220, ptr %78, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %79) #6
  store i32 61817732, ptr %79, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %80) #6
  store i32 1486622694, ptr %80, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %81) #6
  call void @llvm.lifetime.start.p0(ptr %82) #6
  store i16 0, ptr %82, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %83) #6
  store ptr %6, ptr %83, align 8, !tbaa !48
  %1070 = getelementptr inbounds ptr, ptr %83, i64 1
  store ptr %6, ptr %1070, align 8, !tbaa !48
  %1071 = getelementptr inbounds ptr, ptr %83, i64 2
  store ptr %6, ptr %1071, align 8, !tbaa !48
  %1072 = getelementptr inbounds [3 x ptr], ptr %83, i64 1
  store ptr %6, ptr %1072, align 8, !tbaa !48
  %1073 = getelementptr inbounds ptr, ptr %1072, i64 1
  store ptr %6, ptr %1073, align 8, !tbaa !48
  %1074 = getelementptr inbounds ptr, ptr %1072, i64 2
  store ptr %6, ptr %1074, align 8, !tbaa !48
  %1075 = getelementptr inbounds [2 x [3 x ptr]], ptr %83, i64 1
  store ptr %6, ptr %1075, align 8, !tbaa !48
  %1076 = getelementptr inbounds ptr, ptr %1075, i64 1
  store ptr %6, ptr %1076, align 8, !tbaa !48
  %1077 = getelementptr inbounds ptr, ptr %1075, i64 2
  store ptr %6, ptr %1077, align 8, !tbaa !48
  %1078 = getelementptr inbounds [3 x ptr], ptr %1075, i64 1
  store ptr %6, ptr %1078, align 8, !tbaa !48
  %1079 = getelementptr inbounds ptr, ptr %1078, i64 1
  store ptr %6, ptr %1079, align 8, !tbaa !48
  %1080 = getelementptr inbounds ptr, ptr %1078, i64 2
  store ptr %6, ptr %1080, align 8, !tbaa !48
  %1081 = getelementptr inbounds [2 x [3 x ptr]], ptr %83, i64 2
  store ptr %6, ptr %1081, align 8, !tbaa !48
  %1082 = getelementptr inbounds ptr, ptr %1081, i64 1
  store ptr %6, ptr %1082, align 8, !tbaa !48
  %1083 = getelementptr inbounds ptr, ptr %1081, i64 2
  store ptr %6, ptr %1083, align 8, !tbaa !48
  %1084 = getelementptr inbounds [3 x ptr], ptr %1081, i64 1
  store ptr %6, ptr %1084, align 8, !tbaa !48
  %1085 = getelementptr inbounds ptr, ptr %1084, i64 1
  store ptr %6, ptr %1085, align 8, !tbaa !48
  %1086 = getelementptr inbounds ptr, ptr %1084, i64 2
  store ptr %6, ptr %1086, align 8, !tbaa !48
  %1087 = getelementptr inbounds [2 x [3 x ptr]], ptr %83, i64 3
  store ptr %6, ptr %1087, align 8, !tbaa !48
  %1088 = getelementptr inbounds ptr, ptr %1087, i64 1
  store ptr %6, ptr %1088, align 8, !tbaa !48
  %1089 = getelementptr inbounds ptr, ptr %1087, i64 2
  store ptr %6, ptr %1089, align 8, !tbaa !48
  %1090 = getelementptr inbounds [3 x ptr], ptr %1087, i64 1
  store ptr %6, ptr %1090, align 8, !tbaa !48
  %1091 = getelementptr inbounds ptr, ptr %1090, i64 1
  store ptr %6, ptr %1091, align 8, !tbaa !48
  %1092 = getelementptr inbounds ptr, ptr %1090, i64 2
  store ptr %6, ptr %1092, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %84) #6
  call void @llvm.lifetime.start.p0(ptr %85) #6
  call void @llvm.lifetime.start.p0(ptr %86) #6
  store i32 0, ptr %84, align 4, !tbaa !9
  br label %1093

1093:                                             ; preds = %1100, %1069
  %1094 = load i32, ptr %84, align 4, !tbaa !9
  %1095 = icmp slt i32 %1094, 2
  br i1 %1095, label %1096, label %1103

1096:                                             ; preds = %1093
  %1097 = load i32, ptr %84, align 4, !tbaa !9
  %1098 = sext i32 %1097 to i64
  %1099 = getelementptr inbounds [2 x i32], ptr %81, i64 0, i64 %1098
  store i32 724687802, ptr %1099, align 4, !tbaa !9
  br label %1100

1100:                                             ; preds = %1096
  %1101 = load i32, ptr %84, align 4, !tbaa !9
  %1102 = add nsw i32 %1101, 1
  store i32 %1102, ptr %84, align 4, !tbaa !9
  br label %1093, !llvm.loop !249

1103:                                             ; preds = %1093
  store i32 -24, ptr %6, align 4, !tbaa !9
  br label %1104

1104:                                             ; preds = %1332, %1103
  %1105 = load i32, ptr %6, align 4, !tbaa !9
  %1106 = icmp slt i32 %1105, -6
  br i1 %1106, label %1107, label %1335

1107:                                             ; preds = %1104
  call void @llvm.lifetime.start.p0(ptr %87) #6
  store ptr null, ptr %87, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %88) #6
  store ptr null, ptr %88, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %89) #6
  store ptr null, ptr %89, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %90) #6
  store ptr null, ptr %90, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %91) #6
  store ptr null, ptr %91, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %92) #6
  call void @llvm.lifetime.start.p0(ptr %93) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_129, i64 39), ptr %93, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %94) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_107, i64 4), ptr %94, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %95) #6
  store i32 0, ptr %95, align 4, !tbaa !9
  br label %1108

1108:                                             ; preds = %1115, %1107
  %1109 = load i32, ptr %95, align 4, !tbaa !9
  %1110 = icmp slt i32 %1109, 1
  br i1 %1110, label %1111, label %1118

1111:                                             ; preds = %1108
  %1112 = load i32, ptr %95, align 4, !tbaa !9
  %1113 = sext i32 %1112 to i64
  %1114 = getelementptr inbounds [1 x ptr], ptr %92, i64 0, i64 %1113
  store ptr @g_38, ptr %1114, align 8, !tbaa !48
  br label %1115

1115:                                             ; preds = %1111
  %1116 = load i32, ptr %95, align 4, !tbaa !9
  %1117 = add nsw i32 %1116, 1
  store i32 %1117, ptr %95, align 4, !tbaa !9
  br label %1108, !llvm.loop !250

1118:                                             ; preds = %1108
  %1119 = load ptr, ptr %16, align 8, !tbaa !52
  %1120 = icmp eq ptr @g_642, %1119
  %1121 = zext i1 %1120 to i32
  %1122 = load i32, ptr @g_992, align 4, !tbaa !9
  %1123 = add i32 %1122, -1
  store i32 %1123, ptr @g_992, align 4, !tbaa !9
  %1124 = getelementptr inbounds [6 x i32], ptr %17, i64 0, i64 0
  store i32 %1123, ptr %1124, align 16, !tbaa !9
  %1125 = icmp ne i32 %1123, 0
  br i1 %1125, label %1126, label %1130

1126:                                             ; preds = %1118
  %1127 = load i8, ptr %3, align 1, !tbaa !16
  %1128 = zext i8 %1127 to i32
  %1129 = icmp ne i32 %1128, 0
  br label %1130

1130:                                             ; preds = %1126, %1118
  %1131 = phi i1 [ false, %1118 ], [ %1129, %1126 ]
  %1132 = zext i1 %1131 to i32
  %1133 = sext i32 %1132 to i64
  %1134 = load i64, ptr %78, align 8, !tbaa !17
  %1135 = or i64 %1134, %1133
  store i64 %1135, ptr %78, align 8, !tbaa !17
  %1136 = trunc i64 %1135 to i16
  %1137 = load i8, ptr %3, align 1, !tbaa !16
  %1138 = zext i8 %1137 to i32
  %1139 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %1136, i32 noundef %1138)
  %1140 = sext i16 %1139 to i32
  %1141 = icmp eq i32 %1121, %1140
  %1142 = zext i1 %1141 to i32
  %1143 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_997, i64 312), align 8, !tbaa !9
  %1144 = and i32 %1143, %1142
  store i32 %1144, ptr getelementptr inbounds nuw (i8, ptr @g_997, i64 312), align 8, !tbaa !9
  %1145 = load i8, ptr %3, align 1, !tbaa !16
  %1146 = load ptr, ptr %93, align 8, !tbaa !14
  store i8 %1145, ptr %1146, align 1, !tbaa !16
  %1147 = load i64, ptr %78, align 8, !tbaa !17
  %1148 = icmp slt i64 43349, %1147
  %1149 = zext i1 %1148 to i32
  %1150 = call i32 @safe_unary_minus_func_int32_t_s(i32 noundef %1149)
  %1151 = icmp ne i32 %1150, 0
  br i1 %1151, label %1153, label %1152

1152:                                             ; preds = %1130
  br label %1153

1153:                                             ; preds = %1152, %1130
  %1154 = phi i1 [ true, %1130 ], [ true, %1152 ]
  %1155 = zext i1 %1154 to i32
  %1156 = load i8, ptr %3, align 1, !tbaa !16
  %1157 = zext i8 %1156 to i32
  %1158 = and i32 %1155, %1157
  %1159 = trunc i32 %1158 to i8
  %1160 = call signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %1145, i8 noundef signext %1159)
  %1161 = sext i8 %1160 to i32
  %1162 = load ptr, ptr %94, align 8, !tbaa !48
  store i32 %1161, ptr %1162, align 4, !tbaa !9
  %1163 = zext i32 %1161 to i64
  %1164 = icmp sge i64 %1163, 7759315921247060346
  %1165 = zext i1 %1164 to i32
  %1166 = load i64, ptr %78, align 8, !tbaa !17
  %1167 = icmp ne i64 %1166, 0
  br i1 %1167, label %1168, label %1212

1168:                                             ; preds = %1153
  call void @llvm.lifetime.start.p0(ptr %96) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %96, ptr align 16 @__const.func_110.l_1010, i64 21, i1 false)
  call void @llvm.lifetime.start.p0(ptr %97) #6
  store i32 -1, ptr %97, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %98) #6
  store i32 -1962505490, ptr %98, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %99) #6
  store i32 -1248118686, ptr %99, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %100) #6
  call void @llvm.lifetime.start.p0(ptr %101) #6
  call void @llvm.lifetime.start.p0(ptr %102) #6
  %1169 = load i8, ptr %3, align 1, !tbaa !16
  %1170 = load volatile ptr, ptr @g_971, align 8, !tbaa !48
  %1171 = load i32, ptr %1170, align 4, !tbaa !9
  %1172 = icmp ugt i32 0, %1171
  br i1 %1172, label %1177, label %1173

1173:                                             ; preds = %1168
  %1174 = load i8, ptr %3, align 1, !tbaa !16
  %1175 = zext i8 %1174 to i32
  %1176 = icmp ne i32 %1175, 0
  br label %1177

1177:                                             ; preds = %1173, %1168
  %1178 = phi i1 [ true, %1168 ], [ %1176, %1173 ]
  %1179 = zext i1 %1178 to i32
  %1180 = xor i32 %1179, -1
  %1181 = load i8, ptr %3, align 1, !tbaa !16
  %1182 = zext i8 %1181 to i64
  %1183 = getelementptr inbounds [8 x i64], ptr %73, i64 0, i64 3
  %1184 = load i64, ptr %1183, align 8, !tbaa !17
  %1185 = and i64 %1182, %1184
  %1186 = getelementptr inbounds [3 x [1 x [7 x i8]]], ptr %96, i64 0, i64 0
  %1187 = getelementptr inbounds [1 x [7 x i8]], ptr %1186, i64 0, i64 0
  %1188 = getelementptr inbounds [7 x i8], ptr %1187, i64 0, i64 5
  %1189 = load i8, ptr %1188, align 1, !tbaa !16
  %1190 = zext i8 %1189 to i64
  %1191 = call i64 @safe_div_func_uint64_t_u_u(i64 noundef %1185, i64 noundef %1190)
  %1192 = load i8, ptr %3, align 1, !tbaa !16
  %1193 = zext i8 %1192 to i16
  %1194 = call zeroext i16 @safe_add_func_uint16_t_u_u(i16 noundef zeroext -4, i16 noundef zeroext %1193)
  %1195 = zext i16 %1194 to i32
  %1196 = load i8, ptr %3, align 1, !tbaa !16
  %1197 = zext i8 %1196 to i32
  %1198 = icmp slt i32 %1195, %1197
  %1199 = zext i1 %1198 to i32
  %1200 = load i8, ptr %3, align 1, !tbaa !16
  %1201 = zext i8 %1200 to i32
  %1202 = or i32 %1199, %1201
  %1203 = icmp ne i32 %1202, 0
  br i1 %1203, label %1204, label %1209

1204:                                             ; preds = %1177
  call void @llvm.lifetime.start.p0(ptr %103) #6
  store i32 0, ptr %103, align 4, !tbaa !9
  %1205 = load i32, ptr %103, align 4, !tbaa !9
  %1206 = add i32 %1205, 1
  store i32 %1206, ptr %103, align 4, !tbaa !9
  %1207 = load ptr, ptr @g_760, align 8, !tbaa !95
  %1208 = load volatile ptr, ptr %1207, align 8, !tbaa !58
  store ptr %98, ptr %1208, align 8, !tbaa !48
  store ptr @g_122, ptr %2, align 8
  store i32 1, ptr %69, align 4
  call void @llvm.lifetime.end.p0(ptr %103) #6
  br label %1211

1209:                                             ; preds = %1177
  %1210 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 -171168041, ptr %1210, align 4, !tbaa !9
  store ptr @g_122, ptr %2, align 8
  store i32 1, ptr %69, align 4
  br label %1211

1211:                                             ; preds = %1209, %1204
  call void @llvm.lifetime.end.p0(ptr %102) #6
  call void @llvm.lifetime.end.p0(ptr %101) #6
  call void @llvm.lifetime.end.p0(ptr %100) #6
  call void @llvm.lifetime.end.p0(ptr %99) #6
  call void @llvm.lifetime.end.p0(ptr %98) #6
  call void @llvm.lifetime.end.p0(ptr %97) #6
  call void @llvm.lifetime.end.p0(ptr %96) #6
  br label %1329

1212:                                             ; preds = %1153
  call void @llvm.lifetime.start.p0(ptr %104) #6
  store i32 9, ptr %104, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %105) #6
  store i32 9, ptr %105, align 4, !tbaa !9
  store i64 1, ptr @g_618, align 8, !tbaa !17
  br label %1213

1213:                                             ; preds = %1247, %1212
  %1214 = load i64, ptr @g_618, align 8, !tbaa !17
  %1215 = icmp ule i64 %1214, 5
  br i1 %1215, label %1216, label %1250

1216:                                             ; preds = %1213
  call void @llvm.lifetime.start.p0(ptr %106) #6
  call void @llvm.lifetime.start.p0(ptr %107) #6
  %1217 = load i64, ptr @g_618, align 8, !tbaa !17
  %1218 = add i64 %1217, 2
  %1219 = getelementptr inbounds nuw [9 x [6 x i8]], ptr @g_129, i64 0, i64 %1218
  %1220 = load i64, ptr @g_618, align 8, !tbaa !17
  %1221 = getelementptr inbounds nuw [6 x i8], ptr %1219, i64 0, i64 %1220
  %1222 = load i8, ptr %1221, align 1, !tbaa !16
  %1223 = zext i8 %1222 to i32
  %1224 = load i8, ptr %3, align 1, !tbaa !16
  %1225 = load i32, ptr %74, align 4, !tbaa !9
  %1226 = trunc i32 %1225 to i8
  %1227 = call signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext %1224, i8 noundef signext %1226)
  %1228 = sext i8 %1227 to i32
  %1229 = load i8, ptr %3, align 1, !tbaa !16
  %1230 = zext i8 %1229 to i32
  %1231 = xor i32 %1228, %1230
  %1232 = sext i32 %1231 to i64
  %1233 = or i64 %1232, 52576
  %1234 = trunc i64 %1233 to i8
  %1235 = load i32, ptr %104, align 4, !tbaa !9
  %1236 = call zeroext i8 @safe_lshift_func_uint8_t_u_s(i8 noundef zeroext %1234, i32 noundef %1235)
  %1237 = zext i8 %1236 to i64
  %1238 = icmp eq i64 %1237, 246
  %1239 = zext i1 %1238 to i32
  %1240 = or i32 %1223, %1239
  %1241 = trunc i32 %1240 to i16
  %1242 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext -3332, i16 noundef signext %1241)
  %1243 = sext i16 %1242 to i32
  %1244 = load ptr, ptr %94, align 8, !tbaa !48
  %1245 = load i32, ptr %1244, align 4, !tbaa !9
  %1246 = xor i32 %1245, %1243
  store i32 %1246, ptr %1244, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %107) #6
  call void @llvm.lifetime.end.p0(ptr %106) #6
  br label %1247

1247:                                             ; preds = %1216
  %1248 = load i64, ptr @g_618, align 8, !tbaa !17
  %1249 = add i64 %1248, 1
  store i64 %1249, ptr @g_618, align 8, !tbaa !17
  br label %1213, !llvm.loop !251

1250:                                             ; preds = %1213
  %1251 = load i8, ptr %18, align 1, !tbaa !16
  %1252 = sext i8 %1251 to i32
  %1253 = icmp ne i32 %1252, 0
  br i1 %1253, label %1254, label %1318

1254:                                             ; preds = %1250
  %1255 = load volatile ptr, ptr @g_470, align 8, !tbaa !56
  %1256 = load i16, ptr %1255, align 2, !tbaa !24
  %1257 = load i8, ptr %3, align 1, !tbaa !16
  %1258 = zext i8 %1257 to i16
  %1259 = call zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %1256, i16 noundef zeroext %1258)
  %1260 = zext i16 %1259 to i32
  %1261 = load i8, ptr %3, align 1, !tbaa !16
  %1262 = zext i8 %1261 to i32
  %1263 = xor i32 %1260, %1262
  %1264 = load i8, ptr %3, align 1, !tbaa !16
  %1265 = load i32, ptr %74, align 4, !tbaa !9
  %1266 = load i32, ptr %75, align 4, !tbaa !9
  %1267 = and i32 %1265, %1266
  %1268 = sext i32 %1267 to i64
  %1269 = icmp uge i64 %1268, -6808196045892890810
  %1270 = zext i1 %1269 to i32
  %1271 = load i32, ptr %80, align 4, !tbaa !9
  %1272 = or i32 %1271, %1270
  store i32 %1272, ptr %80, align 4, !tbaa !9
  %1273 = icmp ne i32 %1272, 0
  br i1 %1273, label %1278, label %1274

1274:                                             ; preds = %1254
  %1275 = load i8, ptr %3, align 1, !tbaa !16
  %1276 = zext i8 %1275 to i32
  %1277 = icmp ne i32 %1276, 0
  br label %1278

1278:                                             ; preds = %1274, %1254
  %1279 = phi i1 [ true, %1254 ], [ %1277, %1274 ]
  %1280 = zext i1 %1279 to i32
  %1281 = trunc i32 %1280 to i16
  %1282 = call zeroext i16 @safe_lshift_func_uint16_t_u_s(i16 noundef zeroext %1281, i32 noundef 7)
  %1283 = zext i16 %1282 to i32
  store i32 %1283, ptr %75, align 4, !tbaa !9
  %1284 = sext i32 %1283 to i64
  %1285 = getelementptr inbounds [8 x i64], ptr %73, i64 0, i64 3
  %1286 = load i64, ptr %1285, align 8, !tbaa !17
  %1287 = icmp ule i64 %1284, %1286
  br i1 %1287, label %1289, label %1288

1288:                                             ; preds = %1278
  br label %1289

1289:                                             ; preds = %1288, %1278
  %1290 = phi i1 [ true, %1278 ], [ true, %1288 ]
  %1291 = zext i1 %1290 to i32
  %1292 = trunc i32 %1291 to i16
  %1293 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %1292, i16 noundef zeroext 13496)
  %1294 = zext i16 %1293 to i64
  %1295 = icmp ne i64 %1294, 5
  %1296 = zext i1 %1295 to i32
  %1297 = sext i32 %1296 to i64
  %1298 = and i64 %1297, 0
  %1299 = getelementptr inbounds [2 x i32], ptr %19, i64 0, i64 1
  %1300 = load i32, ptr %1299, align 4, !tbaa !9
  %1301 = load i8, ptr %3, align 1, !tbaa !16
  %1302 = zext i8 %1301 to i32
  %1303 = icmp ult i32 %1300, %1302
  %1304 = zext i1 %1303 to i32
  %1305 = trunc i32 %1304 to i16
  %1306 = load i8, ptr %3, align 1, !tbaa !16
  %1307 = zext i8 %1306 to i16
  %1308 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %1305, i16 noundef zeroext %1307)
  %1309 = trunc i16 %1308 to i8
  %1310 = load i8, ptr %3, align 1, !tbaa !16
  %1311 = zext i8 %1310 to i32
  %1312 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %1309, i32 noundef %1311)
  %1313 = icmp ne i8 %1312, 0
  %1314 = xor i1 %1313, true
  %1315 = zext i1 %1314 to i32
  %1316 = sext i32 %1315 to i64
  %1317 = icmp ne i64 1, %1316
  br label %1318

1318:                                             ; preds = %1289, %1250
  %1319 = phi i1 [ false, %1250 ], [ %1317, %1289 ]
  %1320 = zext i1 %1319 to i32
  %1321 = load i32, ptr %105, align 4, !tbaa !9
  %1322 = or i32 %1321, %1320
  store i32 %1322, ptr %105, align 4, !tbaa !9
  %1323 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %1322, ptr %1323, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %105) #6
  call void @llvm.lifetime.end.p0(ptr %104) #6
  br label %1324

1324:                                             ; preds = %1318
  %1325 = load i32, ptr %75, align 4, !tbaa !9
  %1326 = icmp ne i32 %1325, 0
  br i1 %1326, label %1327, label %1328

1327:                                             ; preds = %1324
  store i32 40, ptr %69, align 4
  br label %1329

1328:                                             ; preds = %1324
  store i32 0, ptr %69, align 4
  br label %1329

1329:                                             ; preds = %1328, %1327, %1211
  call void @llvm.lifetime.end.p0(ptr %95) #6
  call void @llvm.lifetime.end.p0(ptr %94) #6
  call void @llvm.lifetime.end.p0(ptr %93) #6
  call void @llvm.lifetime.end.p0(ptr %92) #6
  call void @llvm.lifetime.end.p0(ptr %91) #6
  call void @llvm.lifetime.end.p0(ptr %90) #6
  call void @llvm.lifetime.end.p0(ptr %89) #6
  call void @llvm.lifetime.end.p0(ptr %88) #6
  call void @llvm.lifetime.end.p0(ptr %87) #6
  %1330 = load i32, ptr %69, align 4
  switch i32 %1330, label %1347 [
    i32 0, label %1331
    i32 40, label %1335
  ]

1331:                                             ; preds = %1329
  br label %1332

1332:                                             ; preds = %1331
  %1333 = load i32, ptr %6, align 4, !tbaa !9
  %1334 = call i32 @safe_add_func_int32_t_s_s(i32 noundef %1333, i32 noundef 9)
  store i32 %1334, ptr %6, align 4, !tbaa !9
  br label %1104, !llvm.loop !252

1335:                                             ; preds = %1329, %1104
  %1336 = load i8, ptr %3, align 1, !tbaa !16
  %1337 = zext i8 %1336 to i64
  %1338 = icmp eq i64 32268, %1337
  %1339 = zext i1 %1338 to i32
  %1340 = load i8, ptr %3, align 1, !tbaa !16
  %1341 = zext i8 %1340 to i32
  %1342 = icmp eq i32 1, %1341
  %1343 = zext i1 %1342 to i32
  %1344 = getelementptr inbounds [5 x i32], ptr %10, i64 0, i64 2
  store i32 %1343, ptr %1344, align 8, !tbaa !9
  %1345 = and i32 %1339, %1343
  %1346 = load ptr, ptr @g_715, align 8, !tbaa !48
  store volatile i32 %1345, ptr %1346, align 4, !tbaa !9
  store i32 0, ptr %69, align 4
  br label %1347

1347:                                             ; preds = %1335, %1329
  call void @llvm.lifetime.end.p0(ptr %86) #6
  call void @llvm.lifetime.end.p0(ptr %85) #6
  call void @llvm.lifetime.end.p0(ptr %84) #6
  call void @llvm.lifetime.end.p0(ptr %83) #6
  call void @llvm.lifetime.end.p0(ptr %82) #6
  call void @llvm.lifetime.end.p0(ptr %81) #6
  call void @llvm.lifetime.end.p0(ptr %80) #6
  call void @llvm.lifetime.end.p0(ptr %79) #6
  call void @llvm.lifetime.end.p0(ptr %78) #6
  %1348 = load i32, ptr %69, align 4
  switch i32 %1348, label %1354 [
    i32 0, label %1349
  ]

1349:                                             ; preds = %1347
  br label %1350

1350:                                             ; preds = %1349
  %1351 = load i32, ptr @g_97, align 4, !tbaa !9
  %1352 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %1351, i32 noundef 5)
  store i32 %1352, ptr @g_97, align 4, !tbaa !9
  br label %1066, !llvm.loop !253

1353:                                             ; preds = %1066
  store i32 0, ptr %69, align 4
  br label %1354

1354:                                             ; preds = %1353, %1347
  call void @llvm.lifetime.end.p0(ptr %77) #6
  call void @llvm.lifetime.end.p0(ptr %76) #6
  call void @llvm.lifetime.end.p0(ptr %75) #6
  call void @llvm.lifetime.end.p0(ptr %74) #6
  call void @llvm.lifetime.end.p0(ptr %73) #6
  %1355 = load i32, ptr %69, align 4
  switch i32 %1355, label %1362 [
    i32 0, label %1356
  ]

1356:                                             ; preds = %1354
  br label %1357

1357:                                             ; preds = %1356
  %1358 = load i16, ptr @g_471, align 2, !tbaa !24
  %1359 = add i16 %1358, 1
  store i16 %1359, ptr @g_471, align 2, !tbaa !24
  br label %1061, !llvm.loop !254

1360:                                             ; preds = %1061
  %1361 = load ptr, ptr %13, align 8, !tbaa !58
  store ptr %1361, ptr %2, align 8
  store i32 1, ptr %69, align 4
  br label %1362

1362:                                             ; preds = %1360, %1354, %1035
  call void @llvm.lifetime.end.p0(ptr %21) #6
  call void @llvm.lifetime.end.p0(ptr %20) #6
  call void @llvm.lifetime.end.p0(ptr %19) #6
  call void @llvm.lifetime.end.p0(ptr %18) #6
  call void @llvm.lifetime.end.p0(ptr %17) #6
  call void @llvm.lifetime.end.p0(ptr %16) #6
  call void @llvm.lifetime.end.p0(ptr %15) #6
  call void @llvm.lifetime.end.p0(ptr %14) #6
  call void @llvm.lifetime.end.p0(ptr %13) #6
  call void @llvm.lifetime.end.p0(ptr %12) #6
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  call void @llvm.lifetime.end.p0(ptr %8) #6
  call void @llvm.lifetime.end.p0(ptr %7) #6
  call void @llvm.lifetime.end.p0(ptr %6) #6
  call void @llvm.lifetime.end.p0(ptr %5) #6
  call void @llvm.lifetime.end.p0(ptr %4) #6
  %1363 = load ptr, ptr %2, align 8
  ret ptr %1363

1364:                                             ; preds = %979
  unreachable
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i8 @func_112(i16 noundef signext %0, i64 noundef %1, i32 %2, ptr noundef %3) #0 {
  %5 = alloca %union.U0, align 4
  %6 = alloca i16, align 2
  %7 = alloca i64, align 8
  %8 = alloca ptr, align 8
  %9 = alloca [3 x [1 x [4 x i32]]], align 16
  %10 = alloca [3 x i32], align 4
  %11 = alloca [8 x [10 x [2 x ptr]]], align 16
  %12 = alloca i8, align 1
  %13 = alloca [9 x i32], align 16
  %14 = alloca i16, align 2
  %15 = alloca ptr, align 8
  %16 = alloca [3 x ptr], align 16
  %17 = alloca [7 x ptr], align 16
  %18 = alloca i8, align 1
  %19 = alloca [3 x [1 x [10 x i32]]], align 16
  %20 = alloca i32, align 4
  %21 = alloca i8, align 1
  %22 = alloca i32, align 4
  %23 = alloca i8, align 1
  %24 = alloca i8, align 1
  %25 = alloca i16, align 2
  %26 = alloca [9 x ptr], align 16
  %27 = alloca i16, align 2
  %28 = alloca ptr, align 8
  %29 = alloca i64, align 8
  %30 = alloca i8, align 1
  %31 = alloca i16, align 2
  %32 = alloca i16, align 2
  %33 = alloca [1 x [2 x i32]], align 4
  %34 = alloca [6 x i16], align 2
  %35 = alloca ptr, align 8
  %36 = alloca ptr, align 8
  %37 = alloca ptr, align 8
  %38 = alloca ptr, align 8
  %39 = alloca i32, align 4
  %40 = alloca i32, align 4
  %41 = alloca i32, align 4
  %42 = getelementptr inbounds nuw %union.U0, ptr %5, i32 0, i32 0
  store i32 %2, ptr %42, align 4
  store i16 %0, ptr %6, align 2, !tbaa !24
  store i64 %1, ptr %7, align 8, !tbaa !17
  store ptr %3, ptr %8, align 8, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %9) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %9, ptr align 16 @__const.func_112.l_127, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %10) #6
  call void @llvm.lifetime.start.p0(ptr %11) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %11, ptr align 16 @__const.func_112.l_209, i64 1280, i1 false)
  call void @llvm.lifetime.start.p0(ptr %12) #6
  store i8 1, ptr %12, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %13) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %13, ptr align 16 @__const.func_112.l_255, i64 36, i1 false)
  call void @llvm.lifetime.start.p0(ptr %14) #6
  store i16 4604, ptr %14, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %15) #6
  store ptr getelementptr inbounds nuw (i8, ptr @g_164, i64 42), ptr %15, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %16) #6
  store ptr %15, ptr %16, align 8, !tbaa !64
  %43 = getelementptr inbounds ptr, ptr %16, i64 1
  store ptr %15, ptr %43, align 8, !tbaa !64
  %44 = getelementptr inbounds ptr, ptr %16, i64 2
  store ptr %15, ptr %44, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %17) #6
  %45 = getelementptr inbounds [3 x ptr], ptr %16, i64 0, i64 0
  store ptr %45, ptr %17, align 8, !tbaa !68
  %46 = getelementptr inbounds ptr, ptr %17, i64 1
  %47 = getelementptr inbounds [3 x ptr], ptr %16, i64 0, i64 0
  store ptr %47, ptr %46, align 8, !tbaa !68
  %48 = getelementptr inbounds ptr, ptr %17, i64 2
  %49 = getelementptr inbounds [3 x ptr], ptr %16, i64 0, i64 0
  store ptr %49, ptr %48, align 8, !tbaa !68
  %50 = getelementptr inbounds ptr, ptr %17, i64 3
  %51 = getelementptr inbounds [3 x ptr], ptr %16, i64 0, i64 0
  store ptr %51, ptr %50, align 8, !tbaa !68
  %52 = getelementptr inbounds ptr, ptr %17, i64 4
  %53 = getelementptr inbounds [3 x ptr], ptr %16, i64 0, i64 0
  store ptr %53, ptr %52, align 8, !tbaa !68
  %54 = getelementptr inbounds ptr, ptr %17, i64 5
  %55 = getelementptr inbounds [3 x ptr], ptr %16, i64 0, i64 0
  store ptr %55, ptr %54, align 8, !tbaa !68
  %56 = getelementptr inbounds ptr, ptr %17, i64 6
  %57 = getelementptr inbounds [3 x ptr], ptr %16, i64 0, i64 0
  store ptr %57, ptr %56, align 8, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %18) #6
  store i8 -1, ptr %18, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %19) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %19, ptr align 16 @__const.func_112.l_316, i64 120, i1 false)
  call void @llvm.lifetime.start.p0(ptr %20) #6
  store i32 4, ptr %20, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %21) #6
  store i8 108, ptr %21, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %22) #6
  store i32 -1710113373, ptr %22, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %23) #6
  store i8 110, ptr %23, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %24) #6
  store i8 3, ptr %24, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %25) #6
  store i16 16545, ptr %25, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %26) #6
  store ptr %25, ptr %26, align 8, !tbaa !56
  %58 = getelementptr inbounds ptr, ptr %26, i64 1
  store ptr %25, ptr %58, align 8, !tbaa !56
  %59 = getelementptr inbounds ptr, ptr %26, i64 2
  store ptr %25, ptr %59, align 8, !tbaa !56
  %60 = getelementptr inbounds ptr, ptr %26, i64 3
  store ptr %25, ptr %60, align 8, !tbaa !56
  %61 = getelementptr inbounds ptr, ptr %26, i64 4
  store ptr %25, ptr %61, align 8, !tbaa !56
  %62 = getelementptr inbounds ptr, ptr %26, i64 5
  store ptr %25, ptr %62, align 8, !tbaa !56
  %63 = getelementptr inbounds ptr, ptr %26, i64 6
  store ptr %25, ptr %63, align 8, !tbaa !56
  %64 = getelementptr inbounds ptr, ptr %26, i64 7
  store ptr %25, ptr %64, align 8, !tbaa !56
  %65 = getelementptr inbounds ptr, ptr %26, i64 8
  store ptr %25, ptr %65, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %27) #6
  store i16 1, ptr %27, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %28) #6
  store ptr @g_300, ptr %28, align 8, !tbaa !123
  call void @llvm.lifetime.start.p0(ptr %29) #6
  store i64 1, ptr %29, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %30) #6
  store i8 -60, ptr %30, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %31) #6
  store i16 30498, ptr %31, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %32) #6
  store i16 -1, ptr %32, align 2, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr %33) #6
  call void @llvm.lifetime.start.p0(ptr %34) #6
  call void @llvm.lifetime.start.p0(ptr %35) #6
  store ptr @g_471, ptr %35, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %36) #6
  store ptr %35, ptr %36, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %37) #6
  store ptr @g_471, ptr %37, align 8, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %38) #6
  store ptr %37, ptr %38, align 8, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %39) #6
  call void @llvm.lifetime.start.p0(ptr %40) #6
  call void @llvm.lifetime.start.p0(ptr %41) #6
  store i32 0, ptr %39, align 4, !tbaa !9
  br label %66

66:                                               ; preds = %73, %4
  %67 = load i32, ptr %39, align 4, !tbaa !9
  %68 = icmp slt i32 %67, 3
  br i1 %68, label %69, label %76

69:                                               ; preds = %66
  %70 = load i32, ptr %39, align 4, !tbaa !9
  %71 = sext i32 %70 to i64
  %72 = getelementptr inbounds [3 x i32], ptr %10, i64 0, i64 %71
  store i32 -179254404, ptr %72, align 4, !tbaa !9
  br label %73

73:                                               ; preds = %69
  %74 = load i32, ptr %39, align 4, !tbaa !9
  %75 = add nsw i32 %74, 1
  store i32 %75, ptr %39, align 4, !tbaa !9
  br label %66, !llvm.loop !255

76:                                               ; preds = %66
  store i32 0, ptr %39, align 4, !tbaa !9
  br label %77

77:                                               ; preds = %95, %76
  %78 = load i32, ptr %39, align 4, !tbaa !9
  %79 = icmp slt i32 %78, 1
  br i1 %79, label %80, label %98

80:                                               ; preds = %77
  store i32 0, ptr %40, align 4, !tbaa !9
  br label %81

81:                                               ; preds = %91, %80
  %82 = load i32, ptr %40, align 4, !tbaa !9
  %83 = icmp slt i32 %82, 2
  br i1 %83, label %84, label %94

84:                                               ; preds = %81
  %85 = load i32, ptr %39, align 4, !tbaa !9
  %86 = sext i32 %85 to i64
  %87 = getelementptr inbounds [1 x [2 x i32]], ptr %33, i64 0, i64 %86
  %88 = load i32, ptr %40, align 4, !tbaa !9
  %89 = sext i32 %88 to i64
  %90 = getelementptr inbounds [2 x i32], ptr %87, i64 0, i64 %89
  store i32 -1401749406, ptr %90, align 4, !tbaa !9
  br label %91

91:                                               ; preds = %84
  %92 = load i32, ptr %40, align 4, !tbaa !9
  %93 = add nsw i32 %92, 1
  store i32 %93, ptr %40, align 4, !tbaa !9
  br label %81, !llvm.loop !256

94:                                               ; preds = %81
  br label %95

95:                                               ; preds = %94
  %96 = load i32, ptr %39, align 4, !tbaa !9
  %97 = add nsw i32 %96, 1
  store i32 %97, ptr %39, align 4, !tbaa !9
  br label %77, !llvm.loop !257

98:                                               ; preds = %77
  store i32 0, ptr %39, align 4, !tbaa !9
  br label %99

99:                                               ; preds = %106, %98
  %100 = load i32, ptr %39, align 4, !tbaa !9
  %101 = icmp slt i32 %100, 6
  br i1 %101, label %102, label %109

102:                                              ; preds = %99
  %103 = load i32, ptr %39, align 4, !tbaa !9
  %104 = sext i32 %103 to i64
  %105 = getelementptr inbounds [6 x i16], ptr %34, i64 0, i64 %104
  store i16 -1, ptr %105, align 2, !tbaa !24
  br label %106

106:                                              ; preds = %102
  %107 = load i32, ptr %39, align 4, !tbaa !9
  %108 = add nsw i32 %107, 1
  store i32 %108, ptr %39, align 4, !tbaa !9
  br label %99, !llvm.loop !258

109:                                              ; preds = %99
  store i32 0, ptr %5, align 4, !tbaa !16
  br label %110

110:                                              ; preds = %128, %109
  %111 = load i32, ptr %5, align 4, !tbaa !16
  %112 = icmp slt i32 %111, 9
  br i1 %112, label %113, label %131

113:                                              ; preds = %110
  store volatile i32 0, ptr @g_48, align 4, !tbaa !9
  br label %114

114:                                              ; preds = %124, %113
  %115 = load volatile i32, ptr @g_48, align 4, !tbaa !9
  %116 = icmp ult i32 %115, 5
  br i1 %116, label %117, label %127

117:                                              ; preds = %114
  %118 = load i32, ptr %5, align 4, !tbaa !16
  %119 = sext i32 %118 to i64
  %120 = getelementptr inbounds [9 x [5 x i64]], ptr @g_79, i64 0, i64 %119
  %121 = load volatile i32, ptr @g_48, align 4, !tbaa !9
  %122 = zext i32 %121 to i64
  %123 = getelementptr inbounds nuw [5 x i64], ptr %120, i64 0, i64 %122
  store i64 -1, ptr %123, align 8, !tbaa !17
  br label %124

124:                                              ; preds = %117
  %125 = load volatile i32, ptr @g_48, align 4, !tbaa !9
  %126 = add i32 %125, 1
  store volatile i32 %126, ptr @g_48, align 4, !tbaa !9
  br label %114, !llvm.loop !259

127:                                              ; preds = %114
  br label %128

128:                                              ; preds = %127
  %129 = load i32, ptr %5, align 4, !tbaa !16
  %130 = add nsw i32 %129, 1
  store i32 %130, ptr %5, align 4, !tbaa !16
  br label %110, !llvm.loop !260

131:                                              ; preds = %110
  %132 = load i32, ptr %5, align 4, !tbaa !16
  %133 = trunc i32 %132 to i8
  call void @llvm.lifetime.end.p0(ptr %41) #6
  call void @llvm.lifetime.end.p0(ptr %40) #6
  call void @llvm.lifetime.end.p0(ptr %39) #6
  call void @llvm.lifetime.end.p0(ptr %38) #6
  call void @llvm.lifetime.end.p0(ptr %37) #6
  call void @llvm.lifetime.end.p0(ptr %36) #6
  call void @llvm.lifetime.end.p0(ptr %35) #6
  call void @llvm.lifetime.end.p0(ptr %34) #6
  call void @llvm.lifetime.end.p0(ptr %33) #6
  call void @llvm.lifetime.end.p0(ptr %32) #6
  call void @llvm.lifetime.end.p0(ptr %31) #6
  call void @llvm.lifetime.end.p0(ptr %30) #6
  call void @llvm.lifetime.end.p0(ptr %29) #6
  call void @llvm.lifetime.end.p0(ptr %28) #6
  call void @llvm.lifetime.end.p0(ptr %27) #6
  call void @llvm.lifetime.end.p0(ptr %26) #6
  call void @llvm.lifetime.end.p0(ptr %25) #6
  call void @llvm.lifetime.end.p0(ptr %24) #6
  call void @llvm.lifetime.end.p0(ptr %23) #6
  call void @llvm.lifetime.end.p0(ptr %22) #6
  call void @llvm.lifetime.end.p0(ptr %21) #6
  call void @llvm.lifetime.end.p0(ptr %20) #6
  call void @llvm.lifetime.end.p0(ptr %19) #6
  call void @llvm.lifetime.end.p0(ptr %18) #6
  call void @llvm.lifetime.end.p0(ptr %17) #6
  call void @llvm.lifetime.end.p0(ptr %16) #6
  call void @llvm.lifetime.end.p0(ptr %15) #6
  call void @llvm.lifetime.end.p0(ptr %14) #6
  call void @llvm.lifetime.end.p0(ptr %13) #6
  call void @llvm.lifetime.end.p0(ptr %12) #6
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  ret i8 %133
}

; Function Attrs: nounwind sspstrong uwtable
define internal void @crc32_8bytes(i64 noundef %0) #0 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !17
  %3 = load i64, ptr %2, align 8, !tbaa !17
  %4 = lshr i64 %3, 0
  %5 = and i64 %4, 255
  %6 = trunc i64 %5 to i8
  call void @crc32_byte(i8 noundef zeroext %6)
  %7 = load i64, ptr %2, align 8, !tbaa !17
  %8 = lshr i64 %7, 8
  %9 = and i64 %8, 255
  %10 = trunc i64 %9 to i8
  call void @crc32_byte(i8 noundef zeroext %10)
  %11 = load i64, ptr %2, align 8, !tbaa !17
  %12 = lshr i64 %11, 16
  %13 = and i64 %12, 255
  %14 = trunc i64 %13 to i8
  call void @crc32_byte(i8 noundef zeroext %14)
  %15 = load i64, ptr %2, align 8, !tbaa !17
  %16 = lshr i64 %15, 24
  %17 = and i64 %16, 255
  %18 = trunc i64 %17 to i8
  call void @crc32_byte(i8 noundef zeroext %18)
  %19 = load i64, ptr %2, align 8, !tbaa !17
  %20 = lshr i64 %19, 32
  %21 = and i64 %20, 255
  %22 = trunc i64 %21 to i8
  call void @crc32_byte(i8 noundef zeroext %22)
  %23 = load i64, ptr %2, align 8, !tbaa !17
  %24 = lshr i64 %23, 40
  %25 = and i64 %24, 255
  %26 = trunc i64 %25 to i8
  call void @crc32_byte(i8 noundef zeroext %26)
  %27 = load i64, ptr %2, align 8, !tbaa !17
  %28 = lshr i64 %27, 48
  %29 = and i64 %28, 255
  %30 = trunc i64 %29 to i8
  call void @crc32_byte(i8 noundef zeroext %30)
  %31 = load i64, ptr %2, align 8, !tbaa !17
  %32 = lshr i64 %31, 56
  %33 = and i64 %32, 255
  %34 = trunc i64 %33 to i8
  call void @crc32_byte(i8 noundef zeroext %34)
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define internal void @crc32_byte(i8 noundef zeroext %0) #0 {
  %2 = alloca i8, align 1
  store i8 %0, ptr %2, align 1, !tbaa !16
  %3 = load i32, ptr @crc32_context, align 4, !tbaa !9
  %4 = lshr i32 %3, 8
  %5 = and i32 %4, 16777215
  %6 = load i32, ptr @crc32_context, align 4, !tbaa !9
  %7 = load i8, ptr %2, align 1, !tbaa !16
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

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { inlinehint nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { nounwind }
attributes #7 = { nounwind willreturn memory(read) }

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
!16 = !{!7, !7, i64 0}
!17 = !{!18, !18, i64 0}
!18 = !{!"long", !7, i64 0}
!19 = distinct !{!19, !20}
!20 = !{!"llvm.loop.mustprogress"}
!21 = distinct !{!21, !20}
!22 = distinct !{!22, !20}
!23 = distinct !{!23, !20}
!24 = !{!25, !25, i64 0}
!25 = !{!"short", !7, i64 0}
!26 = distinct !{!26, !20}
!27 = distinct !{!27, !20}
!28 = distinct !{!28, !20}
!29 = distinct !{!29, !20}
!30 = distinct !{!30, !20}
!31 = distinct !{!31, !20}
!32 = distinct !{!32, !20}
!33 = distinct !{!33, !20}
!34 = distinct !{!34, !20}
!35 = distinct !{!35, !20}
!36 = distinct !{!36, !20}
!37 = distinct !{!37, !20}
!38 = distinct !{!38, !20}
!39 = distinct !{!39, !20}
!40 = distinct !{!40, !20}
!41 = distinct !{!41, !20}
!42 = distinct !{!42, !20}
!43 = distinct !{!43, !20}
!44 = distinct !{!44, !20}
!45 = distinct !{!45, !20}
!46 = distinct !{!46, !20}
!47 = distinct !{!47, !20}
!48 = !{!49, !49, i64 0}
!49 = !{!"p1 int", !13, i64 0}
!50 = !{!51, !51, i64 0}
!51 = !{!"p2 long", !12, i64 0}
!52 = !{!53, !53, i64 0}
!53 = !{!"p1 long", !13, i64 0}
!54 = distinct !{!54, !20}
!55 = distinct !{!55, !20}
!56 = !{!57, !57, i64 0}
!57 = !{!"p1 short", !13, i64 0}
!58 = !{!59, !59, i64 0}
!59 = !{!"p2 int", !12, i64 0}
!60 = !{!61, !61, i64 0}
!61 = !{!"p4 int", !62, i64 0}
!62 = !{!"any p4 pointer", !63, i64 0}
!63 = !{!"any p3 pointer", !12, i64 0}
!64 = !{!65, !65, i64 0}
!65 = !{!"p2 short", !12, i64 0}
!66 = !{!67, !67, i64 0}
!67 = !{!"p4 short", !62, i64 0}
!68 = !{!69, !69, i64 0}
!69 = !{!"p3 short", !63, i64 0}
!70 = distinct !{!70, !20}
!71 = distinct !{!71, !20}
!72 = distinct !{!72, !20}
!73 = !{!74, !74, i64 0}
!74 = !{!"p3 omnipotent char", !63, i64 0}
!75 = !{!76, !76, i64 0}
!76 = !{!"p3 long", !63, i64 0}
!77 = !{!78, !78, i64 0}
!78 = !{!"p4 _ZTS2U0", !62, i64 0}
!79 = distinct !{!79, !20}
!80 = distinct !{!80, !20}
!81 = distinct !{!81, !20}
!82 = !{!83, !83, i64 0}
!83 = !{!"p3 _ZTS2U0", !63, i64 0}
!84 = distinct !{!84, !20}
!85 = distinct !{!85, !20}
!86 = distinct !{!86, !20}
!87 = distinct !{!87, !20}
!88 = !{!89, !89, i64 0}
!89 = !{!"p2 _ZTS2U0", !12, i64 0}
!90 = distinct !{!90, !20}
!91 = distinct !{!91, !20}
!92 = distinct !{!92, !20}
!93 = !{!94, !94, i64 0}
!94 = !{!"p4 long", !62, i64 0}
!95 = !{!96, !96, i64 0}
!96 = !{!"p3 int", !63, i64 0}
!97 = distinct !{!97, !20}
!98 = distinct !{!98, !20}
!99 = distinct !{!99, !20}
!100 = !{!101, !101, i64 0}
!101 = !{!"p5 long", !102, i64 0}
!102 = !{!"any p5 pointer", !62, i64 0}
!103 = distinct !{!103, !20}
!104 = distinct !{!104, !20}
!105 = !{!106, !106, i64 0}
!106 = !{!"p5 int", !102, i64 0}
!107 = distinct !{!107, !20}
!108 = distinct !{!108, !20}
!109 = distinct !{!109, !20}
!110 = !{!111, !111, i64 0}
!111 = !{!"p1 _ZTS2U0", !13, i64 0}
!112 = distinct !{!112, !20}
!113 = distinct !{!113, !20}
!114 = distinct !{!114, !20}
!115 = distinct !{!115, !20}
!116 = distinct !{!116, !20}
!117 = distinct !{!117, !20}
!118 = distinct !{!118, !20}
!119 = distinct !{!119, !20}
!120 = distinct !{!120, !20}
!121 = distinct !{!121, !20}
!122 = distinct !{!122, !20}
!123 = !{!124, !124, i64 0}
!124 = !{!"p5 short", !102, i64 0}
!125 = distinct !{!125, !20}
!126 = distinct !{!126, !20}
!127 = distinct !{!127, !20}
!128 = distinct !{!128, !20}
!129 = distinct !{!129, !20}
!130 = distinct !{!130, !20}
!131 = distinct !{!131, !20}
!132 = distinct !{!132, !20}
!133 = distinct !{!133, !20}
!134 = distinct !{!134, !20}
!135 = distinct !{!135, !20}
!136 = distinct !{!136, !20}
!137 = distinct !{!137, !20}
!138 = !{!139, !139, i64 0}
!139 = !{!"p4 omnipotent char", !62, i64 0}
!140 = !{!141, !141, i64 0}
!141 = !{!"p5 omnipotent char", !102, i64 0}
!142 = distinct !{!142, !20}
!143 = distinct !{!143, !20}
!144 = distinct !{!144, !20}
!145 = distinct !{!145, !20}
!146 = !{i64 0, i64 24, !16}
!147 = distinct !{!147, !20}
!148 = distinct !{!148, !20}
!149 = distinct !{!149, !20}
!150 = distinct !{!150, !20}
!151 = distinct !{!151, !20}
!152 = distinct !{!152, !20}
!153 = distinct !{!153, !20}
!154 = distinct !{!154, !20}
!155 = distinct !{!155, !20}
!156 = distinct !{!156, !20}
!157 = distinct !{!157, !20}
!158 = distinct !{!158, !20}
!159 = distinct !{!159, !20}
!160 = distinct !{!160, !20}
!161 = distinct !{!161, !20}
!162 = distinct !{!162, !20}
!163 = distinct !{!163, !20}
!164 = distinct !{!164, !20}
!165 = distinct !{!165, !20}
!166 = distinct !{!166, !20}
!167 = distinct !{!167, !20}
!168 = distinct !{!168, !20}
!169 = distinct !{!169, !20}
!170 = distinct !{!170, !20}
!171 = distinct !{!171, !20}
!172 = distinct !{!172, !20}
!173 = distinct !{!173, !20}
!174 = distinct !{!174, !20}
!175 = distinct !{!175, !20}
!176 = distinct !{!176, !20}
!177 = distinct !{!177, !20}
!178 = distinct !{!178, !20}
!179 = distinct !{!179, !20}
!180 = distinct !{!180, !20}
!181 = distinct !{!181, !20}
!182 = distinct !{!182, !20}
!183 = distinct !{!183, !20}
!184 = distinct !{!184, !20}
!185 = distinct !{!185, !20}
!186 = !{i64 0, i64 4, !16}
!187 = distinct !{!187, !20}
!188 = distinct !{!188, !20}
!189 = distinct !{!189, !20}
!190 = distinct !{!190, !20}
!191 = distinct !{!191, !20}
!192 = distinct !{!192, !20}
!193 = distinct !{!193, !20}
!194 = distinct !{!194, !20}
!195 = distinct !{!195, !20}
!196 = distinct !{!196, !20}
!197 = distinct !{!197, !20}
!198 = distinct !{!198, !20}
!199 = distinct !{!199, !20}
!200 = distinct !{!200, !20}
!201 = distinct !{!201, !20}
!202 = distinct !{!202, !20}
!203 = distinct !{!203, !20}
!204 = distinct !{!204, !20}
!205 = distinct !{!205, !20}
!206 = distinct !{!206, !20}
!207 = distinct !{!207, !20}
!208 = distinct !{!208, !20}
!209 = distinct !{!209, !20}
!210 = distinct !{!210, !20}
!211 = distinct !{!211, !20}
!212 = distinct !{!212, !20}
!213 = distinct !{!213, !20}
!214 = distinct !{!214, !20}
!215 = distinct !{!215, !20}
!216 = distinct !{!216, !20}
!217 = distinct !{!217, !20}
!218 = distinct !{!218, !20}
!219 = distinct !{!219, !20}
!220 = distinct !{!220, !20}
!221 = distinct !{!221, !20}
!222 = distinct !{!222, !20}
!223 = distinct !{!223, !20}
!224 = distinct !{!224, !20}
!225 = distinct !{!225, !20}
!226 = distinct !{!226, !20}
!227 = distinct !{!227, !20}
!228 = distinct !{!228, !20}
!229 = distinct !{!229, !20}
!230 = distinct !{!230, !20}
!231 = distinct !{!231, !20}
!232 = distinct !{!232, !20}
!233 = distinct !{!233, !20}
!234 = distinct !{!234, !20}
!235 = distinct !{!235, !20}
!236 = distinct !{!236, !20}
!237 = distinct !{!237, !20}
!238 = distinct !{!238, !20}
!239 = distinct !{!239, !20}
!240 = distinct !{!240, !20}
!241 = distinct !{!241, !20}
!242 = distinct !{!242, !20}
!243 = distinct !{!243, !20}
!244 = distinct !{!244, !20}
!245 = distinct !{!245, !20}
!246 = distinct !{!246, !20}
!247 = distinct !{!247, !20}
!248 = distinct !{!248, !20}
!249 = distinct !{!249, !20}
!250 = distinct !{!250, !20}
!251 = distinct !{!251, !20}
!252 = distinct !{!252, !20}
!253 = distinct !{!253, !20}
!254 = distinct !{!254, !20}
!255 = distinct !{!255, !20}
!256 = distinct !{!256, !20}
!257 = distinct !{!257, !20}
!258 = distinct !{!258, !20}
!259 = distinct !{!259, !20}
!260 = distinct !{!260, !20}
