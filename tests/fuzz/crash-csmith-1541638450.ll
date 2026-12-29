; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-1247765-7/case.bc'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-1247765-7/case.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%union.U1 = type { i32 }
%union.U2 = type { i16 }
%union.U3 = type { i64 }
%struct.S0 = type <{ i32, i8, [3 x i8], i64, i64, i16, [2 x i8] }>

@.str = private unnamed_addr constant [2 x i8] c"1\00", align 1
@.str.1 = private unnamed_addr constant [8 x i8] c"g_15.f0\00", align 1
@g_18 = internal global i32 1, align 4
@.str.2 = private unnamed_addr constant [5 x i8] c"g_18\00", align 1
@g_24 = internal global i64 -1166178819827057403, align 8
@.str.3 = private unnamed_addr constant [5 x i8] c"g_24\00", align 1
@g_26 = internal global i64 7373384989808280860, align 8
@.str.4 = private unnamed_addr constant [5 x i8] c"g_26\00", align 1
@g_32 = internal global i32 2078419360, align 4
@.str.5 = private unnamed_addr constant [5 x i8] c"g_32\00", align 1
@.str.6 = private unnamed_addr constant [5 x i8] c"g_48\00", align 1
@.str.7 = private unnamed_addr constant [8 x i8] c"g_49.f0\00", align 1
@.str.8 = private unnamed_addr constant [8 x i8] c"g_49.f1\00", align 1
@.str.9 = private unnamed_addr constant [8 x i8] c"g_49.f2\00", align 1
@.str.10 = private unnamed_addr constant [8 x i8] c"g_49.f3\00", align 1
@.str.11 = private unnamed_addr constant [8 x i8] c"g_49.f4\00", align 1
@.str.12 = private unnamed_addr constant [8 x i8] c"g_49.f5\00", align 1
@.str.13 = private unnamed_addr constant [8 x i8] c"g_49.f6\00", align 1
@.str.14 = private unnamed_addr constant [8 x i8] c"g_49.f7\00", align 1
@.str.15 = private unnamed_addr constant [8 x i8] c"g_73.f0\00", align 1
@g_75 = internal global i32 0, align 4
@.str.16 = private unnamed_addr constant [5 x i8] c"g_75\00", align 1
@g_92 = internal global %union.U1 zeroinitializer, align 4
@.str.17 = private unnamed_addr constant [8 x i8] c"g_92.f0\00", align 1
@.str.18 = private unnamed_addr constant [8 x i8] c"g_92.f1\00", align 1
@.str.19 = private unnamed_addr constant [8 x i8] c"g_92.f2\00", align 1
@.str.20 = private unnamed_addr constant [8 x i8] c"g_92.f3\00", align 1
@.str.21 = private unnamed_addr constant [8 x i8] c"g_92.f4\00", align 1
@g_141 = internal global [6 x [3 x i8]] [[3 x i8] c"\01\01\05", [3 x i8] c"\01\01\BD", [3 x i8] c"\01\01\05", [3 x i8] c"\01\01\BD", [3 x i8] c"\01\01\05", [3 x i8] c"\01\01\BD"], align 16
@.str.22 = private unnamed_addr constant [12 x i8] c"g_141[i][j]\00", align 1
@.str.23 = private unnamed_addr constant [18 x i8] c"index = [%d][%d]\0A\00", align 1
@g_162 = internal global [9 x [2 x %union.U1]] zeroinitializer, align 16
@.str.24 = private unnamed_addr constant [15 x i8] c"g_162[i][j].f2\00", align 1
@g_202 = internal global %union.U2 { i16 -24850 }, align 2
@.str.25 = private unnamed_addr constant [9 x i8] c"g_202.f0\00", align 1
@g_218 = internal global i32 244284044, align 4
@.str.26 = private unnamed_addr constant [6 x i8] c"g_218\00", align 1
@.str.27 = private unnamed_addr constant [9 x i8] c"g_245.f0\00", align 1
@.str.28 = private unnamed_addr constant [9 x i8] c"g_245.f1\00", align 1
@.str.29 = private unnamed_addr constant [9 x i8] c"g_245.f2\00", align 1
@.str.30 = private unnamed_addr constant [9 x i8] c"g_245.f3\00", align 1
@.str.31 = private unnamed_addr constant [9 x i8] c"g_245.f4\00", align 1
@.str.32 = private unnamed_addr constant [9 x i8] c"g_245.f5\00", align 1
@.str.33 = private unnamed_addr constant [9 x i8] c"g_245.f6\00", align 1
@.str.34 = private unnamed_addr constant [9 x i8] c"g_245.f7\00", align 1
@g_283 = internal global i64 -9, align 8
@.str.35 = private unnamed_addr constant [6 x i8] c"g_283\00", align 1
@g_285 = internal global i16 -3109, align 2
@.str.36 = private unnamed_addr constant [6 x i8] c"g_285\00", align 1
@g_318 = internal global %union.U1 { i32 -5 }, align 4
@.str.37 = private unnamed_addr constant [9 x i8] c"g_318.f0\00", align 1
@.str.38 = private unnamed_addr constant [9 x i8] c"g_318.f1\00", align 1
@.str.39 = private unnamed_addr constant [9 x i8] c"g_318.f2\00", align 1
@.str.40 = private unnamed_addr constant [9 x i8] c"g_318.f3\00", align 1
@.str.41 = private unnamed_addr constant [9 x i8] c"g_318.f4\00", align 1
@g_329 = internal global [6 x %union.U1] [%union.U1 { i32 -1365238111 }, %union.U1 { i32 -1365238111 }, %union.U1 { i32 -1365238111 }, %union.U1 { i32 -1365238111 }, %union.U1 { i32 -1365238111 }, %union.U1 { i32 -1365238111 }], align 16
@.str.42 = private unnamed_addr constant [12 x i8] c"g_329[i].f0\00", align 1
@.str.43 = private unnamed_addr constant [12 x i8] c"g_329[i].f1\00", align 1
@.str.44 = private unnamed_addr constant [12 x i8] c"g_329[i].f2\00", align 1
@.str.45 = private unnamed_addr constant [12 x i8] c"g_329[i].f3\00", align 1
@.str.46 = private unnamed_addr constant [12 x i8] c"g_329[i].f4\00", align 1
@.str.47 = private unnamed_addr constant [14 x i8] c"index = [%d]\0A\00", align 1
@g_354 = internal constant [2 x [2 x %union.U1]] [[2 x %union.U1] [%union.U1 { i32 247324326 }, %union.U1 { i32 247324326 }], [2 x %union.U1] [%union.U1 { i32 247324326 }, %union.U1 { i32 247324326 }]], align 16
@.str.48 = private unnamed_addr constant [15 x i8] c"g_354[i][j].f0\00", align 1
@.str.49 = private unnamed_addr constant [15 x i8] c"g_354[i][j].f1\00", align 1
@.str.50 = private unnamed_addr constant [15 x i8] c"g_354[i][j].f2\00", align 1
@.str.51 = private unnamed_addr constant [15 x i8] c"g_354[i][j].f3\00", align 1
@.str.52 = private unnamed_addr constant [15 x i8] c"g_354[i][j].f4\00", align 1
@g_362 = internal global %union.U2 { i16 -13450 }, align 2
@.str.53 = private unnamed_addr constant [9 x i8] c"g_362.f0\00", align 1
@g_404 = internal global [10 x [4 x %union.U1]] [[4 x %union.U1] [%union.U1 zeroinitializer, %union.U1 { i32 -773372518 }, %union.U1 { i32 -1226875757 }, %union.U1 { i32 -1754222021 }], [4 x %union.U1] [%union.U1 { i32 -773372518 }, %union.U1 { i32 1 }, %union.U1 { i32 -1226875757 }, %union.U1 { i32 -1226875757 }], [4 x %union.U1] [%union.U1 zeroinitializer, %union.U1 zeroinitializer, %union.U1 { i32 -1298435740 }, %union.U1 { i32 1743032082 }], [4 x %union.U1] [%union.U1 { i32 1 }, %union.U1 zeroinitializer, %union.U1 { i32 -6 }, %union.U1 { i32 -1754222021 }], [4 x %union.U1] [%union.U1 { i32 -6 }, %union.U1 { i32 -1754222021 }, %union.U1 { i32 -773372518 }, %union.U1 { i32 -6 }], [4 x %union.U1] [%union.U1 zeroinitializer, %union.U1 { i32 -1754222021 }, %union.U1 { i32 959735302 }, %union.U1 { i32 -1754222021 }], [4 x %union.U1] [%union.U1 { i32 -1754222021 }, %union.U1 zeroinitializer, %union.U1 { i32 -1226875757 }, %union.U1 { i32 1743032082 }], [4 x %union.U1] [%union.U1 { i32 -133764854 }, %union.U1 zeroinitializer, %union.U1 { i32 -773372518 }, %union.U1 { i32 -1226875757 }], [4 x %union.U1] [%union.U1 { i32 1 }, %union.U1 { i32 1 }, %union.U1 { i32 1 }, %union.U1 { i32 -1754222021 }], [4 x %union.U1] [%union.U1 { i32 1 }, %union.U1 { i32 -773372518 }, %union.U1 { i32 -773372518 }, %union.U1 { i32 1 }]], align 16
@.str.54 = private unnamed_addr constant [15 x i8] c"g_404[i][j].f0\00", align 1
@.str.55 = private unnamed_addr constant [15 x i8] c"g_404[i][j].f1\00", align 1
@.str.56 = private unnamed_addr constant [15 x i8] c"g_404[i][j].f2\00", align 1
@.str.57 = private unnamed_addr constant [15 x i8] c"g_404[i][j].f3\00", align 1
@.str.58 = private unnamed_addr constant [15 x i8] c"g_404[i][j].f4\00", align 1
@.str.59 = private unnamed_addr constant [12 x i8] c"g_430[i].f0\00", align 1
@.str.60 = private unnamed_addr constant [9 x i8] c"g_440.f0\00", align 1
@g_441 = internal global i32 1613166199, align 4
@.str.61 = private unnamed_addr constant [6 x i8] c"g_441\00", align 1
@g_442 = internal constant %union.U2 { i16 2 }, align 2
@.str.62 = private unnamed_addr constant [9 x i8] c"g_442.f0\00", align 1
@.str.63 = private unnamed_addr constant [9 x i8] c"g_474.f0\00", align 1
@.str.64 = private unnamed_addr constant [9 x i8] c"g_474.f1\00", align 1
@.str.65 = private unnamed_addr constant [9 x i8] c"g_474.f2\00", align 1
@.str.66 = private unnamed_addr constant [9 x i8] c"g_474.f3\00", align 1
@.str.67 = private unnamed_addr constant [9 x i8] c"g_474.f4\00", align 1
@.str.68 = private unnamed_addr constant [9 x i8] c"g_474.f5\00", align 1
@.str.69 = private unnamed_addr constant [9 x i8] c"g_474.f6\00", align 1
@.str.70 = private unnamed_addr constant [9 x i8] c"g_474.f7\00", align 1
@g_478 = internal global %union.U1 { i32 4 }, align 4
@.str.71 = private unnamed_addr constant [9 x i8] c"g_478.f0\00", align 1
@.str.72 = private unnamed_addr constant [9 x i8] c"g_478.f1\00", align 1
@.str.73 = private unnamed_addr constant [9 x i8] c"g_478.f2\00", align 1
@.str.74 = private unnamed_addr constant [9 x i8] c"g_478.f3\00", align 1
@.str.75 = private unnamed_addr constant [9 x i8] c"g_478.f4\00", align 1
@g_483 = internal global [5 x %union.U1] [%union.U1 { i32 1493356219 }, %union.U1 { i32 1493356219 }, %union.U1 { i32 1493356219 }, %union.U1 { i32 1493356219 }, %union.U1 { i32 1493356219 }], align 16
@.str.76 = private unnamed_addr constant [12 x i8] c"g_483[i].f0\00", align 1
@.str.77 = private unnamed_addr constant [12 x i8] c"g_483[i].f1\00", align 1
@.str.78 = private unnamed_addr constant [12 x i8] c"g_483[i].f2\00", align 1
@.str.79 = private unnamed_addr constant [12 x i8] c"g_483[i].f3\00", align 1
@.str.80 = private unnamed_addr constant [12 x i8] c"g_483[i].f4\00", align 1
@crc32_context = internal global i32 -1, align 4
@crc32_tab = internal global [256 x i32] zeroinitializer, align 16
@__const.func_1.l_7 = private unnamed_addr constant [6 x [4 x [7 x i64]]] [[4 x [7 x i64]] [[7 x i64] [i64 1, i64 -1, i64 8, i64 2221128963111265998, i64 0, i64 -1, i64 7049704413689173994], [7 x i64] [i64 -8, i64 -1, i64 -2, i64 -8, i64 0, i64 1, i64 -1], [7 x i64] [i64 8298939125931248825, i64 -3666727862791204368, i64 6718964531011270440, i64 -6139408860485657251, i64 -6139408860485657251, i64 6718964531011270440, i64 -3666727862791204368], [7 x i64] [i64 0, i64 -7192985145595900326, i64 7667134627719579061, i64 6244642950469875433, i64 -2, i64 -1, i64 6377649892763483525]], [4 x [7 x i64]] [[7 x i64] [i64 -1, i64 8298939125931248825, i64 -4443671909031257608, i64 6, i64 -4, i64 -1, i64 0], [7 x i64] [i64 7014613510126645286, i64 7293913519672763756, i64 9, i64 6244642950469875433, i64 -945630369741628776, i64 -5, i64 -3], [7 x i64] [i64 7049704413689173994, i64 0, i64 6529351139078229723, i64 -6139408860485657251, i64 -3, i64 -1068897234286416916, i64 1], [7 x i64] [i64 -4726554726740666272, i64 6244642950469875433, i64 -8, i64 -8, i64 6244642950469875433, i64 -4726554726740666272, i64 1917444041149079755]], [4 x [7 x i64]] [[7 x i64] [i64 -4, i64 1, i64 0, i64 2221128963111265998, i64 -3666727862791204368, i64 -1, i64 2221128963111265998], [7 x i64] [i64 0, i64 -2476318145952596498, i64 541517481899336222, i64 6377649892763483525, i64 1917444041149079755, i64 0, i64 541517481899336222], [7 x i64] [i64 -2763419566210055367, i64 0, i64 6718964531011270440, i64 0, i64 8, i64 3915635262326842440, i64 -2763419566210055367], [7 x i64] [i64 -2, i64 -8, i64 0, i64 1, i64 -1, i64 7014613510126645286, i64 -1]], [4 x [7 x i64]] [[7 x i64] [i64 0, i64 1, i64 1, i64 0, i64 -8499408492558005777, i64 8, i64 6], [7 x i64] [i64 0, i64 7667134627719579061, i64 2847363990235227660, i64 -5, i64 -4301696120433899927, i64 2847363990235227660, i64 -1948100939170879581], [7 x i64] [i64 -1, i64 -8273043236503423752, i64 1, i64 6529351139078229723, i64 -1068897234286416916, i64 8298939125931248825, i64 6], [7 x i64] [i64 -4726554726740666272, i64 0, i64 -5, i64 -2476318145952596498, i64 0, i64 521978656454113576, i64 -1]], [4 x [7 x i64]] [[7 x i64] [i64 -1, i64 -1, i64 -2763419566210055367, i64 3, i64 -3, i64 3, i64 -2763419566210055367], [7 x i64] [i64 -1, i64 -1, i64 -1, i64 -4301696120433899927, i64 7667134627719579061, i64 -3, i64 541517481899336222], [7 x i64] [i64 -4443671909031257608, i64 3, i64 3915635262326842440, i64 0, i64 3, i64 -1, i64 -3], [7 x i64] [i64 0, i64 -2, i64 0, i64 -6, i64 7667134627719579061, i64 -1948100939170879581, i64 -6]], [4 x [7 x i64]] [[7 x i64] [i64 -1, i64 4035201939699478377, i64 5029256262299699458, i64 6, i64 -3, i64 1, i64 -4443671909031257608], [7 x i64] [i64 -2476318145952596498, i64 -4115714768485916812, i64 0, i64 -7192985145595900326, i64 0, i64 -4115714768485916812, i64 -2476318145952596498], [7 x i64] [i64 3915635262326842440, i64 6529351139078229723, i64 -1, i64 -1, i64 -1068897234286416916, i64 6718964531011270440, i64 1], [7 x i64] [i64 -2, i64 -1, i64 6377649892763483525, i64 -2, i64 -4301696120433899927, i64 8469927098398067878, i64 -7192985145595900326]]], align 16
@__const.func_1.l_14 = private unnamed_addr constant [7 x ptr] [ptr @g_15, ptr @g_15, ptr @g_15, ptr @g_15, ptr @g_15, ptr @g_15, ptr @g_15], align 16
@g_169 = internal global ptr @g_73, align 8
@g_201 = internal global ptr @g_202, align 8
@g_82 = internal global [4 x ptr] [ptr @g_75, ptr @g_75, ptr @g_75, ptr @g_75], align 16
@__const.func_2.l_468 = private unnamed_addr constant [8 x [8 x i64]] [[8 x i64] [i64 0, i64 -5610679440043339797, i64 1233396023506926161, i64 -1880817884711475793, i64 -5, i64 0, i64 -5677660541730981850, i64 -5610679440043339797], [8 x i64] [i64 1, i64 -1, i64 740866741567711205, i64 -7, i64 -1880817884711475793, i64 0, i64 -7, i64 1], [8 x i64] [i64 -7239666088114274605, i64 -5610679440043339797, i64 0, i64 -7, i64 1, i64 3359692647290259540, i64 1, i64 -7], [8 x i64] [i64 1, i64 -7, i64 1, i64 1389241465934459930, i64 -280376485655631274, i64 1233396023506926161, i64 -5677660541730981850, i64 -280376485655631274], [8 x i64] [i64 -3766969434844974597, i64 -5677660541730981850, i64 -1, i64 -3766969434844974597, i64 1389241465934459930, i64 740866741567711205, i64 -280376485655631274, i64 1], [8 x i64] [i64 -3766969434844974597, i64 -7, i64 3359692647290259540, i64 1, i64 -280376485655631274, i64 0, i64 -5, i64 -5], [8 x i64] [i64 1, i64 1, i64 -1880817884711475793, i64 -1880817884711475793, i64 1, i64 1, i64 -1, i64 1], [8 x i64] [i64 -7239666088114274605, i64 -5677660541730981850, i64 1389241465934459930, i64 -5610679440043339797, i64 -1880817884711475793, i64 -1, i64 -7239666088114274605, i64 0]], align 16
@__const.func_8.l_25 = private unnamed_addr constant [5 x [8 x [3 x ptr]]] [[8 x [3 x ptr]] [[3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr null, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr null, ptr @g_26, ptr null], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr null, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26]], [8 x [3 x ptr]] [[3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr null, ptr @g_26, ptr @g_26]], [8 x [3 x ptr]] [[3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr null, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26]], [8 x [3 x ptr]] [[3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr null, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr null, ptr @g_26]], [8 x [3 x ptr]] [[3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26], [3 x ptr] [ptr @g_26, ptr @g_26, ptr @g_26]]], align 16
@__const.func_8.l_33 = private unnamed_addr constant %union.U2 { i16 -1 }, align 2
@__const.func_8.l_210 = private unnamed_addr constant [8 x [4 x i32]] [[4 x i32] [i32 -1, i32 -387767742, i32 1149193027, i32 -1], [4 x i32] [i32 -1, i32 -638114951, i32 -638114951, i32 -1], [4 x i32] [i32 1, i32 -1, i32 6, i32 -638114951], [4 x i32] [i32 -1, i32 -387767742, i32 -523769226, i32 1332718938], [4 x i32] [i32 -4, i32 1, i32 -638114951, i32 1332718938], [4 x i32] [i32 0, i32 -387767742, i32 0, i32 -638114951], [4 x i32] [i32 -1, i32 -1, i32 0, i32 -1], [4 x i32] [i32 -4, i32 -638114951, i32 6, i32 -1]], align 16
@__const.func_8.l_395 = private unnamed_addr constant [3 x [5 x [3 x i16]]] [[5 x [3 x i16]] [[3 x i16] [i16 1, i16 1, i16 26755], [3 x i16] [i16 5, i16 -19197, i16 5], [3 x i16] [i16 1, i16 -1, i16 -1], [3 x i16] [i16 -10358, i16 -19197, i16 1182], [3 x i16] [i16 7, i16 1, i16 -1]], [5 x [3 x i16]] [[3 x i16] [i16 5, i16 1, i16 5], [3 x i16] [i16 7, i16 -1, i16 26755], [3 x i16] [i16 -10358, i16 1, i16 1182], [3 x i16] [i16 1, i16 1, i16 26755], [3 x i16] [i16 5, i16 -19197, i16 5]], [5 x [3 x i16]] [[3 x i16] [i16 1, i16 -1, i16 -1], [3 x i16] [i16 -10358, i16 -19197, i16 1182], [3 x i16] [i16 7, i16 1, i16 -1], [3 x i16] [i16 5, i16 1, i16 5], [3 x i16] [i16 7, i16 -1, i16 26755]]], align 16
@__const.func_8.l_79 = private unnamed_addr constant [8 x [5 x [6 x i32]]] [[5 x [6 x i32]] [[6 x i32] [i32 -1032232831, i32 1, i32 -4, i32 0, i32 1099673195, i32 1335375908], [6 x i32] [i32 0, i32 0, i32 -7, i32 8, i32 1, i32 2], [6 x i32] [i32 2, i32 -4, i32 -7, i32 -7, i32 -1879858438, i32 0], [6 x i32] [i32 -1, i32 1335375908, i32 0, i32 -1337968514, i32 0, i32 -2], [6 x i32] [i32 0, i32 8, i32 1, i32 0, i32 -1, i32 -1493865918]], [5 x [6 x i32]] [[6 x i32] [i32 0, i32 -7, i32 0, i32 -1337968514, i32 -4, i32 -1], [6 x i32] [i32 -1, i32 0, i32 0, i32 -7, i32 -2028450475, i32 0], [6 x i32] [i32 0, i32 0, i32 2084595112, i32 -1, i32 -4, i32 -7], [6 x i32] [i32 -1493865918, i32 -7, i32 -1337968514, i32 2084595112, i32 -1, i32 2084595112], [6 x i32] [i32 -1337968514, i32 8, i32 -1337968514, i32 -1, i32 0, i32 -7]], [5 x [6 x i32]] [[6 x i32] [i32 1022511938, i32 1335375908, i32 2084595112, i32 -2135695529, i32 -1879858438, i32 0], [6 x i32] [i32 -2135695529, i32 -1879858438, i32 0, i32 -2135695529, i32 0, i32 -1], [6 x i32] [i32 1022511938, i32 -2028450475, i32 0, i32 -1, i32 1814836279, i32 -1493865918], [6 x i32] [i32 -1337968514, i32 0, i32 1, i32 2084595112, i32 1814836279, i32 -2], [6 x i32] [i32 -1493865918, i32 -2028450475, i32 0, i32 -1, i32 0, i32 0]], [5 x [6 x i32]] [[6 x i32] [i32 0, i32 -1879858438, i32 -7, i32 -7, i32 -1879858438, i32 0], [6 x i32] [i32 -1, i32 1335375908, i32 0, i32 -1337968514, i32 0, i32 -2], [6 x i32] [i32 0, i32 8, i32 1, i32 0, i32 -1, i32 -1493865918], [6 x i32] [i32 0, i32 -7, i32 0, i32 -1337968514, i32 -4, i32 -1], [6 x i32] [i32 -1, i32 0, i32 0, i32 -7, i32 -2028450475, i32 0]], [5 x [6 x i32]] [[6 x i32] [i32 0, i32 0, i32 2084595112, i32 -1, i32 -4, i32 -7], [6 x i32] [i32 -1493865918, i32 -7, i32 -1337968514, i32 2084595112, i32 -1, i32 2084595112], [6 x i32] [i32 -1337968514, i32 8, i32 -1337968514, i32 -1, i32 0, i32 -7], [6 x i32] [i32 1022511938, i32 1335375908, i32 2084595112, i32 -2135695529, i32 -1879858438, i32 0], [6 x i32] [i32 -2135695529, i32 -1879858438, i32 0, i32 -2135695529, i32 0, i32 -1]], [5 x [6 x i32]] [[6 x i32] [i32 1022511938, i32 -2028450475, i32 0, i32 -1, i32 1814836279, i32 -1493865918], [6 x i32] [i32 -1337968514, i32 0, i32 1, i32 2084595112, i32 1814836279, i32 -2], [6 x i32] [i32 -1493865918, i32 -2028450475, i32 0, i32 -1, i32 0, i32 0], [6 x i32] [i32 0, i32 -1879858438, i32 -7, i32 -7, i32 -1879858438, i32 0], [6 x i32] [i32 -1, i32 1335375908, i32 0, i32 -1337968514, i32 0, i32 -2]], [5 x [6 x i32]] [[6 x i32] [i32 0, i32 8, i32 1, i32 0, i32 -1, i32 -1493865918], [6 x i32] [i32 0, i32 -7, i32 0, i32 -1337968514, i32 -4, i32 -1], [6 x i32] [i32 -1, i32 0, i32 0, i32 -7, i32 -2028450475, i32 0], [6 x i32] [i32 0, i32 0, i32 2084595112, i32 -1, i32 -4, i32 -7], [6 x i32] [i32 -1493865918, i32 0, i32 -4, i32 1, i32 1022511938, i32 1]], [5 x [6 x i32]] [[6 x i32] [i32 -4, i32 -1, i32 -4, i32 8, i32 2084595112, i32 1], [6 x i32] [i32 0, i32 -2, i32 1, i32 1, i32 -2135695529, i32 1623849779], [6 x i32] [i32 1, i32 -2135695529, i32 1623849779, i32 1, i32 -1493865918, i32 8], [6 x i32] [i32 0, i32 0, i32 0, i32 8, i32 -7, i32 -7], [6 x i32] [i32 -4, i32 -1493865918, i32 1099673195, i32 1, i32 -7, i32 -1610992471]]], align 16
@g_48 = internal constant i32 643328961, align 4
@g_81 = internal constant ptr getelementptr (i8, ptr @g_82, i64 24), align 8
@__const.func_8.l_113 = private unnamed_addr constant [6 x i32] [i32 1882978796, i32 1, i32 1, i32 1882978796, i32 1, i32 1], align 16
@__const.func_8.l_198 = private unnamed_addr constant %union.U2 { i16 4 }, align 2
@__const.func_8.l_111 = private unnamed_addr constant [6 x ptr] [ptr @g_73, ptr @g_73, ptr @g_73, ptr @g_73, ptr @g_73, ptr @g_73], align 16
@g_156 = internal global ptr getelementptr (i8, ptr @g_82, i64 24), align 8
@g_161 = internal global ptr getelementptr (i8, ptr @g_162, i64 20), align 8
@g_170 = internal global ptr @g_73, align 8
@__const.func_8.l_173 = private unnamed_addr constant [4 x i32] [i32 -7, i32 -7, i32 -7, i32 -7], align 16
@g_269 = internal global [6 x [7 x [6 x ptr]]] [[7 x [6 x ptr]] [[6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73, ptr null], [6 x ptr] [ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73], [6 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73], [6 x ptr] [ptr @g_15, ptr @g_15, ptr @g_73, ptr null, ptr @g_15, ptr @g_73], [6 x ptr] [ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73, ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr @g_15, ptr @g_15, ptr @g_73, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15]], [7 x [6 x ptr]] [[6 x ptr] [ptr @g_15, ptr @g_15, ptr @g_73, ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20)], [6 x ptr] [ptr @g_73, ptr @g_73, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20)], [6 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73], [6 x ptr] [ptr @g_15, ptr @g_73, ptr null, ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73], [6 x ptr] [ptr @g_73, ptr @g_73, ptr @g_15, ptr @g_15, ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73], [6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4)]], [7 x [6 x ptr]] [[6 x ptr] [ptr @g_73, ptr @g_73, ptr @g_73, ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15], [6 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr @g_73, ptr @g_15, ptr @g_73, ptr null], [6 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr @g_73, ptr @g_73], [6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr null, ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20)], [6 x ptr] [ptr @g_15, ptr @g_73, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73, ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20)]], [7 x [6 x ptr]] [[6 x ptr] [ptr @g_15, ptr @g_73, ptr null, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73, ptr @g_73], [6 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73, ptr @g_15, ptr null], [6 x ptr] [ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73, ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15], [6 x ptr] [ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73, ptr @g_15, ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73], [6 x ptr] [ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr @g_73, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr null, ptr @g_15, ptr @g_73]], [7 x [6 x ptr]] [[6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr null, ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73], [6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr @g_73, ptr getelementptr (i8, ptr @g_162, i64 20)], [6 x ptr] [ptr null, ptr null, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20)], [6 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73, ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr @g_15], [6 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73, ptr @g_15, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73, ptr @g_15], [6 x ptr] [ptr @g_73, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73, ptr @g_15, ptr @g_15]], [7 x [6 x ptr]] [[6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr null], [6 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15], [6 x ptr] [ptr @g_15, ptr null, ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr @g_15], [6 x ptr] [ptr @g_15, ptr @g_15, ptr @g_73, ptr @g_73, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr @g_73, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4)], [6 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr @g_15, ptr null]]], align 16
@__const.func_8.l_274 = private unnamed_addr constant [2 x [1 x [3 x i16]]] [[1 x [3 x i16]] [[3 x i16] [i16 1, i16 1, i16 1]], [1 x [3 x i16]] [[3 x i16] [i16 -1, i16 -1, i16 -1]]], align 2
@constinit = private constant [7 x ptr] zeroinitializer, align 8
@constinit.81 = private constant [7 x ptr] zeroinitializer, align 8
@constinit.82 = private constant [7 x ptr] [ptr @g_285, ptr getelementptr (i8, ptr @g_329, i64 8), ptr @g_285, ptr @g_285, ptr getelementptr (i8, ptr @g_329, i64 8), ptr @g_285, ptr @g_285], align 8
@constinit.83 = private constant [7 x ptr] [ptr getelementptr (i8, ptr @g_329, i64 8), ptr @g_285, ptr @g_285, ptr getelementptr (i8, ptr @g_329, i64 8), ptr @g_285, ptr @g_285, ptr getelementptr (i8, ptr @g_329, i64 8)], align 8
@__const.func_8.l_297 = private unnamed_addr constant [10 x [10 x ptr]] [[10 x ptr] [ptr @g_73, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20)], [10 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr null, ptr @g_15, ptr null, ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr @g_15, ptr null, ptr getelementptr (i8, ptr @g_162, i64 20)], [10 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr null, ptr @g_15, ptr @g_73, ptr @g_15, ptr null, ptr @g_15], [10 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr @g_15, ptr null, ptr @g_15, ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr @g_73, ptr @g_15, ptr @g_73], [10 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73], [10 x ptr] [ptr null, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr @g_73, ptr @g_73, ptr @g_15], [10 x ptr] [ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr @g_73, ptr @g_15, ptr null, ptr @g_15], [10 x ptr] [ptr null, ptr @g_73, ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr getelementptr (i8, ptr @g_245, i64 4), ptr null], [10 x ptr] [ptr @g_73, ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_73, ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr getelementptr (i8, ptr @g_162, i64 20)], [10 x ptr] [ptr getelementptr (i8, ptr @g_162, i64 20), ptr @g_15, ptr getelementptr (i8, ptr @g_162, i64 20), ptr getelementptr (i8, ptr @g_245, i64 4), ptr null, ptr @g_73, ptr getelementptr (i8, ptr @g_162, i64 20), ptr null, ptr null, ptr @g_15]], align 16
@__const.func_8.l_322 = private unnamed_addr constant %union.U2 { i16 18272 }, align 2
@__const.func_8.l_393 = private unnamed_addr constant %union.U2 { i16 -5857 }, align 2
@__const.func_8.l_400 = private unnamed_addr constant [8 x [10 x [3 x i32]]] [[10 x [3 x i32]] [[3 x i32] [i32 9, i32 -1, i32 -1], [3 x i32] [i32 9, i32 1, i32 1], [3 x i32] [i32 681201289, i32 329114627, i32 129677375], [3 x i32] [i32 1, i32 9, i32 1470530992], [3 x i32] [i32 -5, i32 1880888041, i32 9], [3 x i32] [i32 2067387748, i32 1794663278, i32 1000016546], [3 x i32] [i32 1, i32 -244445179, i32 -833591380], [3 x i32] [i32 -237948286, i32 -1, i32 329114627], [3 x i32] [i32 329114627, i32 1, i32 -9], [3 x i32] [i32 -1718057571, i32 129677375, i32 1]], [10 x [3 x i32]] [[3 x i32] [i32 -7, i32 1, i32 -650939753], [3 x i32] [i32 0, i32 -602674988, i32 0], [3 x i32] [i32 -9, i32 -9, i32 1000016546], [3 x i32] [i32 -1433844537, i32 -984982239, i32 -817743829], [3 x i32] [i32 9, i32 0, i32 3], [3 x i32] [i32 1, i32 1, i32 -1], [3 x i32] [i32 -3, i32 9, i32 3], [3 x i32] [i32 -7, i32 0, i32 -817743829], [3 x i32] [i32 0, i32 1880888041, i32 1000016546], [3 x i32] [i32 -1, i32 1, i32 0]], [10 x [3 x i32]] [[3 x i32] [i32 -1438442347, i32 2, i32 -650939753], [3 x i32] [i32 329114627, i32 0, i32 1], [3 x i32] [i32 -700120828, i32 1547184988, i32 -9], [3 x i32] [i32 1, i32 1, i32 329114627], [3 x i32] [i32 1, i32 3, i32 -833591380], [3 x i32] [i32 -1, i32 681201289, i32 1000016546], [3 x i32] [i32 1, i32 -1, i32 9], [3 x i32] [i32 -1433844537, i32 -1, i32 1470530992], [3 x i32] [i32 1, i32 -1, i32 129677375], [3 x i32] [i32 3, i32 -1433844537, i32 1]], [10 x [3 x i32]] [[3 x i32] [i32 1, i32 0, i32 -1], [3 x i32] [i32 2067387748, i32 0, i32 2040935621], [3 x i32] [i32 2, i32 -1433844537, i32 0], [3 x i32] [i32 1, i32 -832745043, i32 495411052], [3 x i32] [i32 -237948286, i32 -817743829, i32 1000016546], [3 x i32] [i32 0, i32 2118774961, i32 896753177], [3 x i32] [i32 -61452706, i32 3, i32 -832745043], [3 x i32] [i32 129677375, i32 -244445179, i32 0], [3 x i32] [i32 3, i32 896753177, i32 -1399706670], [3 x i32] [i32 0, i32 329114627, i32 13195799]], [10 x [3 x i32]] [[3 x i32] [i32 154813319, i32 1, i32 -1], [3 x i32] [i32 3, i32 2, i32 254062529], [3 x i32] [i32 -984982239, i32 154813319, i32 -984982239], [3 x i32] [i32 -61452706, i32 9, i32 0], [3 x i32] [i32 3, i32 -1, i32 -244445179], [3 x i32] [i32 -832745043, i32 -5, i32 8], [3 x i32] [i32 -193979891, i32 -237948286, i32 495411052], [3 x i32] [i32 -832745043, i32 1, i32 5], [3 x i32] [i32 3, i32 -650939753, i32 1000016546], [3 x i32] [i32 -61452706, i32 3, i32 -485387853]], [10 x [3 x i32]] [[3 x i32] [i32 -984982239, i32 9, i32 -853208375], [3 x i32] [i32 3, i32 896753177, i32 -244445179], [3 x i32] [i32 154813319, i32 2, i32 0], [3 x i32] [i32 0, i32 -1, i32 -1], [3 x i32] [i32 3, i32 -832745043, i32 -1], [3 x i32] [i32 129677375, i32 0, i32 469052736], [3 x i32] [i32 -61452706, i32 -1096596500, i32 -9], [3 x i32] [i32 0, i32 9, i32 0], [3 x i32] [i32 -237948286, i32 -5, i32 0], [3 x i32] [i32 1, i32 -485387853, i32 -680054675]], [10 x [3 x i32]] [[3 x i32] [i32 2, i32 -1, i32 5], [3 x i32] [i32 -6, i32 2118774961, i32 5], [3 x i32] [i32 0, i32 2040935621, i32 -680054675], [3 x i32] [i32 -984982239, i32 0, i32 0], [3 x i32] [i32 896753177, i32 3, i32 0], [3 x i32] [i32 259846452, i32 2, i32 -9], [3 x i32] [i32 154813319, i32 -640164695, i32 469052736], [3 x i32] [i32 2040935621, i32 -237948286, i32 -1], [3 x i32] [i32 -232795684, i32 154813319, i32 -1], [3 x i32] [i32 0, i32 1, i32 0]], [10 x [3 x i32]] [[3 x i32] [i32 0, i32 -1096596500, i32 -244445179], [3 x i32] [i32 -485387853, i32 259846452, i32 -853208375], [3 x i32] [i32 1, i32 -485387853, i32 -485387853], [3 x i32] [i32 -832745043, i32 -640164695, i32 1000016546], [3 x i32] [i32 1470530992, i32 329114627, i32 5], [3 x i32] [i32 -1, i32 3, i32 495411052], [3 x i32] [i32 129677375, i32 -1711480608, i32 8], [3 x i32] [i32 896753177, i32 3, i32 -244445179], [3 x i32] [i32 -5, i32 329114627, i32 0], [3 x i32] [i32 259846452, i32 -640164695, i32 -984982239]]], align 16
@__const.func_8.l_433 = private unnamed_addr constant [8 x ptr] [ptr getelementptr (i8, ptr @g_141, i64 4), ptr getelementptr (i8, ptr @g_141, i64 4), ptr getelementptr (i8, ptr @g_141, i64 4), ptr getelementptr (i8, ptr @g_141, i64 4), ptr getelementptr (i8, ptr @g_141, i64 4), ptr getelementptr (i8, ptr @g_141, i64 4), ptr getelementptr (i8, ptr @g_141, i64 4), ptr getelementptr (i8, ptr @g_141, i64 4)], align 16
@g_411 = internal constant [2 x ptr] [ptr @g_362, ptr @g_362], align 16
@g_436 = internal global ptr null, align 8
@.str.84 = private unnamed_addr constant [36 x i8] c"...checksum after hashing %s : %lX\0A\00", align 1
@g_15 = internal global { i8, [7 x i8] } { i8 101, [7 x i8] zeroinitializer }, align 8
@g_49 = internal global { i32, i8, [3 x i8], i8, i8, i8, i8, i8, [3 x i8], i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, [2 x i8] } { i32 -1, i8 1, [3 x i8] zeroinitializer, i8 115, i8 56, i8 0, i8 0, i8 1, [3 x i8] zeroinitializer, i8 -23, i8 36, i8 0, i8 0, i8 1, i8 52, i8 0, i8 0, i8 17, i8 0, [2 x i8] zeroinitializer }, align 4
@g_73 = internal global { i8, [7 x i8] } { i8 -85, [7 x i8] zeroinitializer }, align 8
@g_245 = internal global { i32, i8, [3 x i8], i8, i8, i8, i8, i8, [3 x i8], i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, [2 x i8] } { i32 547665471, i8 -6, [3 x i8] zeroinitializer, i8 -52, i8 -119, i8 0, i8 0, i8 10, [3 x i8] zeroinitializer, i8 22, i8 18, i8 0, i8 0, i8 12, i8 18, i8 0, i8 0, i8 -60, i8 0, [2 x i8] zeroinitializer }, align 4
@g_430 = internal global [1 x { i8, [7 x i8] }] [{ i8, [7 x i8] } { i8 109, [7 x i8] zeroinitializer }], align 8
@g_440 = internal global { i8, [7 x i8] } { i8 -33, [7 x i8] zeroinitializer }, align 8
@g_474 = internal constant { i32, i8, [3 x i8], i8, i8, i8, i8, i8, [3 x i8], i8, i8, i8, i8, i8, i8, i8, i8, i8, i8, [2 x i8] } { i32 7, i8 -59, [3 x i8] zeroinitializer, i8 -121, i8 31, i8 0, i8 0, i8 118, [3 x i8] zeroinitializer, i8 103, i8 83, i8 0, i8 0, i8 9, i8 13, i8 0, i8 0, i8 97, i8 0, [2 x i8] zeroinitializer }, align 4
@.str.92 = private unnamed_addr constant [15 x i8] c"checksum = %X\0A\00", align 1

; Function Attrs: nounwind sspstrong uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca %union.U1, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !9
  store ptr %1, ptr %5, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %6) #5
  call void @llvm.lifetime.start.p0(ptr %7) #5
  call void @llvm.lifetime.start.p0(ptr %8) #5
  call void @llvm.lifetime.start.p0(ptr %9) #5
  store i32 0, ptr %9, align 4, !tbaa !9
  %11 = load i32, ptr %4, align 4, !tbaa !9
  %12 = icmp eq i32 %11, 2
  br i1 %12, label %13, label %20

13:                                               ; preds = %2
  %14 = load ptr, ptr %5, align 8, !tbaa !10
  %15 = getelementptr inbounds ptr, ptr %14, i64 1
  %16 = load ptr, ptr %15, align 8, !tbaa !14
  %17 = call i32 @strcmp(ptr noundef %16, ptr noundef @.str) #6
  %18 = icmp eq i32 %17, 0
  br i1 %18, label %19, label %20

19:                                               ; preds = %13
  store i32 1, ptr %9, align 4, !tbaa !9
  br label %20

20:                                               ; preds = %19, %13, %2
  call void @platform_main_begin()
  call void @crc32_gentab()
  %21 = call i32 @func_1()
  %22 = getelementptr inbounds nuw %union.U1, ptr %10, i32 0, i32 0
  store i32 %21, ptr %22, align 4
  %23 = load i8, ptr @g_15, align 8, !tbaa !16
  %24 = zext i8 %23 to i64
  %25 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %24, ptr noundef @.str.1, i32 noundef %25)
  %26 = load i32, ptr @g_18, align 4, !tbaa !9
  %27 = sext i32 %26 to i64
  %28 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %27, ptr noundef @.str.2, i32 noundef %28)
  %29 = load i64, ptr @g_24, align 8, !tbaa !17
  %30 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %29, ptr noundef @.str.3, i32 noundef %30)
  %31 = load i64, ptr @g_26, align 8, !tbaa !17
  %32 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %31, ptr noundef @.str.4, i32 noundef %32)
  %33 = load i32, ptr @g_32, align 4, !tbaa !9
  %34 = zext i32 %33 to i64
  %35 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %34, ptr noundef @.str.5, i32 noundef %35)
  %36 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef 643328961, ptr noundef @.str.6, i32 noundef %36)
  %37 = load volatile i32, ptr @g_49, align 4, !tbaa !19
  %38 = sext i32 %37 to i64
  %39 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %38, ptr noundef @.str.7, i32 noundef %39)
  %40 = load volatile i8, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 4), align 4, !tbaa !21
  %41 = zext i8 %40 to i64
  %42 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %41, ptr noundef @.str.8, i32 noundef %42)
  %43 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 8), align 4
  %44 = and i64 %43, 2147483647
  %45 = trunc i64 %44 to i32
  %46 = zext i32 %45 to i64
  %47 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %46, ptr noundef @.str.9, i32 noundef %47)
  %48 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 8), align 4
  %49 = shl i64 %48, 25
  %50 = ashr i64 %49, 57
  %51 = trunc i64 %50 to i32
  %52 = sext i32 %51 to i64
  %53 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %52, ptr noundef @.str.10, i32 noundef %53)
  %54 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 16), align 4
  %55 = shl i64 %54, 34
  %56 = ashr i64 %55, 34
  %57 = trunc i64 %56 to i32
  %58 = sext i32 %57 to i64
  %59 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %58, ptr noundef @.str.11, i32 noundef %59)
  %60 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 16), align 4
  %61 = lshr i64 %60, 32
  %62 = and i64 %61, 255
  %63 = trunc i64 %62 to i32
  %64 = zext i32 %63 to i64
  %65 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %64, ptr noundef @.str.12, i32 noundef %65)
  %66 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 16), align 4
  %67 = lshr i64 %66, 40
  %68 = and i64 %67, 8191
  %69 = trunc i64 %68 to i32
  %70 = zext i32 %69 to i64
  %71 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %70, ptr noundef @.str.13, i32 noundef %71)
  %72 = load volatile i16, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 24), align 4
  %73 = zext i16 %72 to i32
  %74 = zext i32 %73 to i64
  %75 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %74, ptr noundef @.str.14, i32 noundef %75)
  %76 = load i8, ptr @g_73, align 8, !tbaa !16
  %77 = zext i8 %76 to i64
  %78 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %77, ptr noundef @.str.15, i32 noundef %78)
  %79 = load i32, ptr @g_75, align 4, !tbaa !9
  %80 = sext i32 %79 to i64
  %81 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %80, ptr noundef @.str.16, i32 noundef %81)
  %82 = load volatile i32, ptr @g_92, align 4, !tbaa !16
  %83 = zext i32 %82 to i64
  %84 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %83, ptr noundef @.str.17, i32 noundef %84)
  %85 = load volatile i16, ptr @g_92, align 4, !tbaa !16
  %86 = sext i16 %85 to i64
  %87 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %86, ptr noundef @.str.18, i32 noundef %87)
  %88 = load volatile i8, ptr @g_92, align 4, !tbaa !16
  %89 = zext i8 %88 to i64
  %90 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %89, ptr noundef @.str.19, i32 noundef %90)
  %91 = load volatile i16, ptr @g_92, align 4, !tbaa !16
  %92 = sext i16 %91 to i64
  %93 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %92, ptr noundef @.str.20, i32 noundef %93)
  %94 = load volatile i32, ptr @g_92, align 4, !tbaa !16
  %95 = sext i32 %94 to i64
  %96 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %95, ptr noundef @.str.21, i32 noundef %96)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %97

97:                                               ; preds = %125, %20
  %98 = load i32, ptr %6, align 4, !tbaa !9
  %99 = icmp slt i32 %98, 6
  br i1 %99, label %100, label %128

100:                                              ; preds = %97
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %101

101:                                              ; preds = %121, %100
  %102 = load i32, ptr %7, align 4, !tbaa !9
  %103 = icmp slt i32 %102, 3
  br i1 %103, label %104, label %124

104:                                              ; preds = %101
  %105 = load i32, ptr %6, align 4, !tbaa !9
  %106 = sext i32 %105 to i64
  %107 = getelementptr inbounds [6 x [3 x i8]], ptr @g_141, i64 0, i64 %106
  %108 = load i32, ptr %7, align 4, !tbaa !9
  %109 = sext i32 %108 to i64
  %110 = getelementptr inbounds [3 x i8], ptr %107, i64 0, i64 %109
  %111 = load i8, ptr %110, align 1, !tbaa !16
  %112 = sext i8 %111 to i64
  %113 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %112, ptr noundef @.str.22, i32 noundef %113)
  %114 = load i32, ptr %9, align 4, !tbaa !9
  %115 = icmp ne i32 %114, 0
  br i1 %115, label %116, label %120

116:                                              ; preds = %104
  %117 = load i32, ptr %6, align 4, !tbaa !9
  %118 = load i32, ptr %7, align 4, !tbaa !9
  %119 = call i32 (ptr, ...) @printf(ptr noundef @.str.23, i32 noundef %117, i32 noundef %118)
  br label %120

120:                                              ; preds = %116, %104
  br label %121

121:                                              ; preds = %120
  %122 = load i32, ptr %7, align 4, !tbaa !9
  %123 = add nsw i32 %122, 1
  store i32 %123, ptr %7, align 4, !tbaa !9
  br label %101, !llvm.loop !22

124:                                              ; preds = %101
  br label %125

125:                                              ; preds = %124
  %126 = load i32, ptr %6, align 4, !tbaa !9
  %127 = add nsw i32 %126, 1
  store i32 %127, ptr %6, align 4, !tbaa !9
  br label %97, !llvm.loop !24

128:                                              ; preds = %97
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %129

129:                                              ; preds = %157, %128
  %130 = load i32, ptr %6, align 4, !tbaa !9
  %131 = icmp slt i32 %130, 9
  br i1 %131, label %132, label %160

132:                                              ; preds = %129
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %133

133:                                              ; preds = %153, %132
  %134 = load i32, ptr %7, align 4, !tbaa !9
  %135 = icmp slt i32 %134, 2
  br i1 %135, label %136, label %156

136:                                              ; preds = %133
  %137 = load i32, ptr %6, align 4, !tbaa !9
  %138 = sext i32 %137 to i64
  %139 = getelementptr inbounds [9 x [2 x %union.U1]], ptr @g_162, i64 0, i64 %138
  %140 = load i32, ptr %7, align 4, !tbaa !9
  %141 = sext i32 %140 to i64
  %142 = getelementptr inbounds [2 x %union.U1], ptr %139, i64 0, i64 %141
  %143 = load i8, ptr %142, align 4, !tbaa !16
  %144 = zext i8 %143 to i64
  %145 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %144, ptr noundef @.str.24, i32 noundef %145)
  %146 = load i32, ptr %9, align 4, !tbaa !9
  %147 = icmp ne i32 %146, 0
  br i1 %147, label %148, label %152

148:                                              ; preds = %136
  %149 = load i32, ptr %6, align 4, !tbaa !9
  %150 = load i32, ptr %7, align 4, !tbaa !9
  %151 = call i32 (ptr, ...) @printf(ptr noundef @.str.23, i32 noundef %149, i32 noundef %150)
  br label %152

152:                                              ; preds = %148, %136
  br label %153

153:                                              ; preds = %152
  %154 = load i32, ptr %7, align 4, !tbaa !9
  %155 = add nsw i32 %154, 1
  store i32 %155, ptr %7, align 4, !tbaa !9
  br label %133, !llvm.loop !25

156:                                              ; preds = %133
  br label %157

157:                                              ; preds = %156
  %158 = load i32, ptr %6, align 4, !tbaa !9
  %159 = add nsw i32 %158, 1
  store i32 %159, ptr %6, align 4, !tbaa !9
  br label %129, !llvm.loop !26

160:                                              ; preds = %129
  %161 = load volatile i16, ptr @g_202, align 2, !tbaa !16
  %162 = zext i16 %161 to i64
  %163 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %162, ptr noundef @.str.25, i32 noundef %163)
  %164 = load volatile i32, ptr @g_218, align 4, !tbaa !9
  %165 = sext i32 %164 to i64
  %166 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %165, ptr noundef @.str.26, i32 noundef %166)
  %167 = load volatile i32, ptr @g_245, align 4, !tbaa !19
  %168 = sext i32 %167 to i64
  %169 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %168, ptr noundef @.str.27, i32 noundef %169)
  %170 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 4), align 4, !tbaa !21
  %171 = zext i8 %170 to i64
  %172 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %171, ptr noundef @.str.28, i32 noundef %172)
  %173 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 8), align 4
  %174 = and i64 %173, 2147483647
  %175 = trunc i64 %174 to i32
  %176 = zext i32 %175 to i64
  %177 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %176, ptr noundef @.str.29, i32 noundef %177)
  %178 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 8), align 4
  %179 = shl i64 %178, 25
  %180 = ashr i64 %179, 57
  %181 = trunc i64 %180 to i32
  %182 = sext i32 %181 to i64
  %183 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %182, ptr noundef @.str.30, i32 noundef %183)
  %184 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 16), align 4
  %185 = shl i64 %184, 34
  %186 = ashr i64 %185, 34
  %187 = trunc i64 %186 to i32
  %188 = sext i32 %187 to i64
  %189 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %188, ptr noundef @.str.31, i32 noundef %189)
  %190 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 16), align 4
  %191 = lshr i64 %190, 32
  %192 = and i64 %191, 255
  %193 = trunc i64 %192 to i32
  %194 = zext i32 %193 to i64
  %195 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %194, ptr noundef @.str.32, i32 noundef %195)
  %196 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 16), align 4
  %197 = lshr i64 %196, 40
  %198 = and i64 %197, 8191
  %199 = trunc i64 %198 to i32
  %200 = zext i32 %199 to i64
  %201 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %200, ptr noundef @.str.33, i32 noundef %201)
  %202 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 24), align 4
  %203 = zext i16 %202 to i32
  %204 = zext i32 %203 to i64
  %205 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %204, ptr noundef @.str.34, i32 noundef %205)
  %206 = load i64, ptr @g_283, align 8, !tbaa !17
  %207 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %206, ptr noundef @.str.35, i32 noundef %207)
  %208 = load i16, ptr @g_285, align 2, !tbaa !27
  %209 = sext i16 %208 to i64
  %210 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %209, ptr noundef @.str.36, i32 noundef %210)
  %211 = load volatile i32, ptr @g_318, align 4, !tbaa !16
  %212 = zext i32 %211 to i64
  %213 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %212, ptr noundef @.str.37, i32 noundef %213)
  %214 = load volatile i16, ptr @g_318, align 4, !tbaa !16
  %215 = sext i16 %214 to i64
  %216 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %215, ptr noundef @.str.38, i32 noundef %216)
  %217 = load volatile i8, ptr @g_318, align 4, !tbaa !16
  %218 = zext i8 %217 to i64
  %219 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %218, ptr noundef @.str.39, i32 noundef %219)
  %220 = load volatile i16, ptr @g_318, align 4, !tbaa !16
  %221 = sext i16 %220 to i64
  %222 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %221, ptr noundef @.str.40, i32 noundef %222)
  %223 = load volatile i32, ptr @g_318, align 4, !tbaa !16
  %224 = sext i32 %223 to i64
  %225 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %224, ptr noundef @.str.41, i32 noundef %225)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %226

226:                                              ; preds = %266, %160
  %227 = load i32, ptr %6, align 4, !tbaa !9
  %228 = icmp slt i32 %227, 6
  br i1 %228, label %229, label %269

229:                                              ; preds = %226
  %230 = load i32, ptr %6, align 4, !tbaa !9
  %231 = sext i32 %230 to i64
  %232 = getelementptr inbounds [6 x %union.U1], ptr @g_329, i64 0, i64 %231
  %233 = load i32, ptr %232, align 4, !tbaa !16
  %234 = zext i32 %233 to i64
  %235 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %234, ptr noundef @.str.42, i32 noundef %235)
  %236 = load i32, ptr %6, align 4, !tbaa !9
  %237 = sext i32 %236 to i64
  %238 = getelementptr inbounds [6 x %union.U1], ptr @g_329, i64 0, i64 %237
  %239 = load volatile i16, ptr %238, align 4, !tbaa !16
  %240 = sext i16 %239 to i64
  %241 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %240, ptr noundef @.str.43, i32 noundef %241)
  %242 = load i32, ptr %6, align 4, !tbaa !9
  %243 = sext i32 %242 to i64
  %244 = getelementptr inbounds [6 x %union.U1], ptr @g_329, i64 0, i64 %243
  %245 = load i8, ptr %244, align 4, !tbaa !16
  %246 = zext i8 %245 to i64
  %247 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %246, ptr noundef @.str.44, i32 noundef %247)
  %248 = load i32, ptr %6, align 4, !tbaa !9
  %249 = sext i32 %248 to i64
  %250 = getelementptr inbounds [6 x %union.U1], ptr @g_329, i64 0, i64 %249
  %251 = load i16, ptr %250, align 4, !tbaa !16
  %252 = sext i16 %251 to i64
  %253 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %252, ptr noundef @.str.45, i32 noundef %253)
  %254 = load i32, ptr %6, align 4, !tbaa !9
  %255 = sext i32 %254 to i64
  %256 = getelementptr inbounds [6 x %union.U1], ptr @g_329, i64 0, i64 %255
  %257 = load i32, ptr %256, align 4, !tbaa !16
  %258 = sext i32 %257 to i64
  %259 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %258, ptr noundef @.str.46, i32 noundef %259)
  %260 = load i32, ptr %9, align 4, !tbaa !9
  %261 = icmp ne i32 %260, 0
  br i1 %261, label %262, label %265

262:                                              ; preds = %229
  %263 = load i32, ptr %6, align 4, !tbaa !9
  %264 = call i32 (ptr, ...) @printf(ptr noundef @.str.47, i32 noundef %263)
  br label %265

265:                                              ; preds = %262, %229
  br label %266

266:                                              ; preds = %265
  %267 = load i32, ptr %6, align 4, !tbaa !9
  %268 = add nsw i32 %267, 1
  store i32 %268, ptr %6, align 4, !tbaa !9
  br label %226, !llvm.loop !29

269:                                              ; preds = %226
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %270

270:                                              ; preds = %334, %269
  %271 = load i32, ptr %6, align 4, !tbaa !9
  %272 = icmp slt i32 %271, 2
  br i1 %272, label %273, label %337

273:                                              ; preds = %270
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %274

274:                                              ; preds = %330, %273
  %275 = load i32, ptr %7, align 4, !tbaa !9
  %276 = icmp slt i32 %275, 2
  br i1 %276, label %277, label %333

277:                                              ; preds = %274
  %278 = load i32, ptr %6, align 4, !tbaa !9
  %279 = sext i32 %278 to i64
  %280 = getelementptr inbounds [2 x [2 x %union.U1]], ptr @g_354, i64 0, i64 %279
  %281 = load i32, ptr %7, align 4, !tbaa !9
  %282 = sext i32 %281 to i64
  %283 = getelementptr inbounds [2 x %union.U1], ptr %280, i64 0, i64 %282
  %284 = load i32, ptr %283, align 4, !tbaa !16
  %285 = zext i32 %284 to i64
  %286 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %285, ptr noundef @.str.48, i32 noundef %286)
  %287 = load i32, ptr %6, align 4, !tbaa !9
  %288 = sext i32 %287 to i64
  %289 = getelementptr inbounds [2 x [2 x %union.U1]], ptr @g_354, i64 0, i64 %288
  %290 = load i32, ptr %7, align 4, !tbaa !9
  %291 = sext i32 %290 to i64
  %292 = getelementptr inbounds [2 x %union.U1], ptr %289, i64 0, i64 %291
  %293 = load volatile i16, ptr %292, align 4, !tbaa !16
  %294 = sext i16 %293 to i64
  %295 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %294, ptr noundef @.str.49, i32 noundef %295)
  %296 = load i32, ptr %6, align 4, !tbaa !9
  %297 = sext i32 %296 to i64
  %298 = getelementptr inbounds [2 x [2 x %union.U1]], ptr @g_354, i64 0, i64 %297
  %299 = load i32, ptr %7, align 4, !tbaa !9
  %300 = sext i32 %299 to i64
  %301 = getelementptr inbounds [2 x %union.U1], ptr %298, i64 0, i64 %300
  %302 = load i8, ptr %301, align 4, !tbaa !16
  %303 = zext i8 %302 to i64
  %304 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %303, ptr noundef @.str.50, i32 noundef %304)
  %305 = load i32, ptr %6, align 4, !tbaa !9
  %306 = sext i32 %305 to i64
  %307 = getelementptr inbounds [2 x [2 x %union.U1]], ptr @g_354, i64 0, i64 %306
  %308 = load i32, ptr %7, align 4, !tbaa !9
  %309 = sext i32 %308 to i64
  %310 = getelementptr inbounds [2 x %union.U1], ptr %307, i64 0, i64 %309
  %311 = load i16, ptr %310, align 4, !tbaa !16
  %312 = sext i16 %311 to i64
  %313 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %312, ptr noundef @.str.51, i32 noundef %313)
  %314 = load i32, ptr %6, align 4, !tbaa !9
  %315 = sext i32 %314 to i64
  %316 = getelementptr inbounds [2 x [2 x %union.U1]], ptr @g_354, i64 0, i64 %315
  %317 = load i32, ptr %7, align 4, !tbaa !9
  %318 = sext i32 %317 to i64
  %319 = getelementptr inbounds [2 x %union.U1], ptr %316, i64 0, i64 %318
  %320 = load i32, ptr %319, align 4, !tbaa !16
  %321 = sext i32 %320 to i64
  %322 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %321, ptr noundef @.str.52, i32 noundef %322)
  %323 = load i32, ptr %9, align 4, !tbaa !9
  %324 = icmp ne i32 %323, 0
  br i1 %324, label %325, label %329

325:                                              ; preds = %277
  %326 = load i32, ptr %6, align 4, !tbaa !9
  %327 = load i32, ptr %7, align 4, !tbaa !9
  %328 = call i32 (ptr, ...) @printf(ptr noundef @.str.23, i32 noundef %326, i32 noundef %327)
  br label %329

329:                                              ; preds = %325, %277
  br label %330

330:                                              ; preds = %329
  %331 = load i32, ptr %7, align 4, !tbaa !9
  %332 = add nsw i32 %331, 1
  store i32 %332, ptr %7, align 4, !tbaa !9
  br label %274, !llvm.loop !30

333:                                              ; preds = %274
  br label %334

334:                                              ; preds = %333
  %335 = load i32, ptr %6, align 4, !tbaa !9
  %336 = add nsw i32 %335, 1
  store i32 %336, ptr %6, align 4, !tbaa !9
  br label %270, !llvm.loop !31

337:                                              ; preds = %270
  %338 = load i16, ptr @g_362, align 2, !tbaa !16
  %339 = zext i16 %338 to i64
  %340 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %339, ptr noundef @.str.53, i32 noundef %340)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %341

341:                                              ; preds = %405, %337
  %342 = load i32, ptr %6, align 4, !tbaa !9
  %343 = icmp slt i32 %342, 10
  br i1 %343, label %344, label %408

344:                                              ; preds = %341
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %345

345:                                              ; preds = %401, %344
  %346 = load i32, ptr %7, align 4, !tbaa !9
  %347 = icmp slt i32 %346, 4
  br i1 %347, label %348, label %404

348:                                              ; preds = %345
  %349 = load i32, ptr %6, align 4, !tbaa !9
  %350 = sext i32 %349 to i64
  %351 = getelementptr inbounds [10 x [4 x %union.U1]], ptr @g_404, i64 0, i64 %350
  %352 = load i32, ptr %7, align 4, !tbaa !9
  %353 = sext i32 %352 to i64
  %354 = getelementptr inbounds [4 x %union.U1], ptr %351, i64 0, i64 %353
  %355 = load volatile i32, ptr %354, align 4, !tbaa !16
  %356 = zext i32 %355 to i64
  %357 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %356, ptr noundef @.str.54, i32 noundef %357)
  %358 = load i32, ptr %6, align 4, !tbaa !9
  %359 = sext i32 %358 to i64
  %360 = getelementptr inbounds [10 x [4 x %union.U1]], ptr @g_404, i64 0, i64 %359
  %361 = load i32, ptr %7, align 4, !tbaa !9
  %362 = sext i32 %361 to i64
  %363 = getelementptr inbounds [4 x %union.U1], ptr %360, i64 0, i64 %362
  %364 = load volatile i16, ptr %363, align 4, !tbaa !16
  %365 = sext i16 %364 to i64
  %366 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %365, ptr noundef @.str.55, i32 noundef %366)
  %367 = load i32, ptr %6, align 4, !tbaa !9
  %368 = sext i32 %367 to i64
  %369 = getelementptr inbounds [10 x [4 x %union.U1]], ptr @g_404, i64 0, i64 %368
  %370 = load i32, ptr %7, align 4, !tbaa !9
  %371 = sext i32 %370 to i64
  %372 = getelementptr inbounds [4 x %union.U1], ptr %369, i64 0, i64 %371
  %373 = load volatile i8, ptr %372, align 4, !tbaa !16
  %374 = zext i8 %373 to i64
  %375 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %374, ptr noundef @.str.56, i32 noundef %375)
  %376 = load i32, ptr %6, align 4, !tbaa !9
  %377 = sext i32 %376 to i64
  %378 = getelementptr inbounds [10 x [4 x %union.U1]], ptr @g_404, i64 0, i64 %377
  %379 = load i32, ptr %7, align 4, !tbaa !9
  %380 = sext i32 %379 to i64
  %381 = getelementptr inbounds [4 x %union.U1], ptr %378, i64 0, i64 %380
  %382 = load volatile i16, ptr %381, align 4, !tbaa !16
  %383 = sext i16 %382 to i64
  %384 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %383, ptr noundef @.str.57, i32 noundef %384)
  %385 = load i32, ptr %6, align 4, !tbaa !9
  %386 = sext i32 %385 to i64
  %387 = getelementptr inbounds [10 x [4 x %union.U1]], ptr @g_404, i64 0, i64 %386
  %388 = load i32, ptr %7, align 4, !tbaa !9
  %389 = sext i32 %388 to i64
  %390 = getelementptr inbounds [4 x %union.U1], ptr %387, i64 0, i64 %389
  %391 = load volatile i32, ptr %390, align 4, !tbaa !16
  %392 = sext i32 %391 to i64
  %393 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %392, ptr noundef @.str.58, i32 noundef %393)
  %394 = load i32, ptr %9, align 4, !tbaa !9
  %395 = icmp ne i32 %394, 0
  br i1 %395, label %396, label %400

396:                                              ; preds = %348
  %397 = load i32, ptr %6, align 4, !tbaa !9
  %398 = load i32, ptr %7, align 4, !tbaa !9
  %399 = call i32 (ptr, ...) @printf(ptr noundef @.str.23, i32 noundef %397, i32 noundef %398)
  br label %400

400:                                              ; preds = %396, %348
  br label %401

401:                                              ; preds = %400
  %402 = load i32, ptr %7, align 4, !tbaa !9
  %403 = add nsw i32 %402, 1
  store i32 %403, ptr %7, align 4, !tbaa !9
  br label %345, !llvm.loop !32

404:                                              ; preds = %345
  br label %405

405:                                              ; preds = %404
  %406 = load i32, ptr %6, align 4, !tbaa !9
  %407 = add nsw i32 %406, 1
  store i32 %407, ptr %6, align 4, !tbaa !9
  br label %341, !llvm.loop !33

408:                                              ; preds = %341
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %409

409:                                              ; preds = %425, %408
  %410 = load i32, ptr %6, align 4, !tbaa !9
  %411 = icmp slt i32 %410, 1
  br i1 %411, label %412, label %428

412:                                              ; preds = %409
  %413 = load i32, ptr %6, align 4, !tbaa !9
  %414 = sext i32 %413 to i64
  %415 = getelementptr inbounds [1 x %union.U3], ptr @g_430, i64 0, i64 %414
  %416 = load volatile i8, ptr %415, align 8, !tbaa !16
  %417 = zext i8 %416 to i64
  %418 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %417, ptr noundef @.str.59, i32 noundef %418)
  %419 = load i32, ptr %9, align 4, !tbaa !9
  %420 = icmp ne i32 %419, 0
  br i1 %420, label %421, label %424

421:                                              ; preds = %412
  %422 = load i32, ptr %6, align 4, !tbaa !9
  %423 = call i32 (ptr, ...) @printf(ptr noundef @.str.47, i32 noundef %422)
  br label %424

424:                                              ; preds = %421, %412
  br label %425

425:                                              ; preds = %424
  %426 = load i32, ptr %6, align 4, !tbaa !9
  %427 = add nsw i32 %426, 1
  store i32 %427, ptr %6, align 4, !tbaa !9
  br label %409, !llvm.loop !34

428:                                              ; preds = %409
  %429 = load i8, ptr @g_440, align 8, !tbaa !16
  %430 = zext i8 %429 to i64
  %431 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %430, ptr noundef @.str.60, i32 noundef %431)
  %432 = load i32, ptr @g_441, align 4, !tbaa !9
  %433 = zext i32 %432 to i64
  %434 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %433, ptr noundef @.str.61, i32 noundef %434)
  %435 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef 2, ptr noundef @.str.62, i32 noundef %435)
  %436 = load volatile i32, ptr @g_474, align 4, !tbaa !19
  %437 = sext i32 %436 to i64
  %438 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %437, ptr noundef @.str.63, i32 noundef %438)
  %439 = load volatile i8, ptr getelementptr inbounds nuw (i8, ptr @g_474, i64 4), align 4, !tbaa !21
  %440 = zext i8 %439 to i64
  %441 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %440, ptr noundef @.str.64, i32 noundef %441)
  %442 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_474, i64 8), align 4
  %443 = and i64 %442, 2147483647
  %444 = trunc i64 %443 to i32
  %445 = zext i32 %444 to i64
  %446 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %445, ptr noundef @.str.65, i32 noundef %446)
  %447 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_474, i64 8), align 4
  %448 = shl i64 %447, 25
  %449 = ashr i64 %448, 57
  %450 = trunc i64 %449 to i32
  %451 = sext i32 %450 to i64
  %452 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %451, ptr noundef @.str.66, i32 noundef %452)
  %453 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_474, i64 16), align 4
  %454 = shl i64 %453, 34
  %455 = ashr i64 %454, 34
  %456 = trunc i64 %455 to i32
  %457 = sext i32 %456 to i64
  %458 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %457, ptr noundef @.str.67, i32 noundef %458)
  %459 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_474, i64 16), align 4
  %460 = lshr i64 %459, 32
  %461 = and i64 %460, 255
  %462 = trunc i64 %461 to i32
  %463 = zext i32 %462 to i64
  %464 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %463, ptr noundef @.str.68, i32 noundef %464)
  %465 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_474, i64 16), align 4
  %466 = lshr i64 %465, 40
  %467 = and i64 %466, 8191
  %468 = trunc i64 %467 to i32
  %469 = zext i32 %468 to i64
  %470 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %469, ptr noundef @.str.69, i32 noundef %470)
  %471 = load volatile i16, ptr getelementptr inbounds nuw (i8, ptr @g_474, i64 24), align 4
  %472 = zext i16 %471 to i32
  %473 = zext i32 %472 to i64
  %474 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %473, ptr noundef @.str.70, i32 noundef %474)
  %475 = load i32, ptr @g_478, align 4, !tbaa !16
  %476 = zext i32 %475 to i64
  %477 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %476, ptr noundef @.str.71, i32 noundef %477)
  %478 = load volatile i16, ptr @g_478, align 4, !tbaa !16
  %479 = sext i16 %478 to i64
  %480 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %479, ptr noundef @.str.72, i32 noundef %480)
  %481 = load i8, ptr @g_478, align 4, !tbaa !16
  %482 = zext i8 %481 to i64
  %483 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %482, ptr noundef @.str.73, i32 noundef %483)
  %484 = load i16, ptr @g_478, align 4, !tbaa !16
  %485 = sext i16 %484 to i64
  %486 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %485, ptr noundef @.str.74, i32 noundef %486)
  %487 = load i32, ptr @g_478, align 4, !tbaa !16
  %488 = sext i32 %487 to i64
  %489 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %488, ptr noundef @.str.75, i32 noundef %489)
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %490

490:                                              ; preds = %530, %428
  %491 = load i32, ptr %6, align 4, !tbaa !9
  %492 = icmp slt i32 %491, 5
  br i1 %492, label %493, label %533

493:                                              ; preds = %490
  %494 = load i32, ptr %6, align 4, !tbaa !9
  %495 = sext i32 %494 to i64
  %496 = getelementptr inbounds [5 x %union.U1], ptr @g_483, i64 0, i64 %495
  %497 = load i32, ptr %496, align 4, !tbaa !16
  %498 = zext i32 %497 to i64
  %499 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %498, ptr noundef @.str.76, i32 noundef %499)
  %500 = load i32, ptr %6, align 4, !tbaa !9
  %501 = sext i32 %500 to i64
  %502 = getelementptr inbounds [5 x %union.U1], ptr @g_483, i64 0, i64 %501
  %503 = load volatile i16, ptr %502, align 4, !tbaa !16
  %504 = sext i16 %503 to i64
  %505 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %504, ptr noundef @.str.77, i32 noundef %505)
  %506 = load i32, ptr %6, align 4, !tbaa !9
  %507 = sext i32 %506 to i64
  %508 = getelementptr inbounds [5 x %union.U1], ptr @g_483, i64 0, i64 %507
  %509 = load i8, ptr %508, align 4, !tbaa !16
  %510 = zext i8 %509 to i64
  %511 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %510, ptr noundef @.str.78, i32 noundef %511)
  %512 = load i32, ptr %6, align 4, !tbaa !9
  %513 = sext i32 %512 to i64
  %514 = getelementptr inbounds [5 x %union.U1], ptr @g_483, i64 0, i64 %513
  %515 = load i16, ptr %514, align 4, !tbaa !16
  %516 = sext i16 %515 to i64
  %517 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %516, ptr noundef @.str.79, i32 noundef %517)
  %518 = load i32, ptr %6, align 4, !tbaa !9
  %519 = sext i32 %518 to i64
  %520 = getelementptr inbounds [5 x %union.U1], ptr @g_483, i64 0, i64 %519
  %521 = load i32, ptr %520, align 4, !tbaa !16
  %522 = sext i32 %521 to i64
  %523 = load i32, ptr %9, align 4, !tbaa !9
  call void @transparent_crc(i64 noundef %522, ptr noundef @.str.80, i32 noundef %523)
  %524 = load i32, ptr %9, align 4, !tbaa !9
  %525 = icmp ne i32 %524, 0
  br i1 %525, label %526, label %529

526:                                              ; preds = %493
  %527 = load i32, ptr %6, align 4, !tbaa !9
  %528 = call i32 (ptr, ...) @printf(ptr noundef @.str.47, i32 noundef %527)
  br label %529

529:                                              ; preds = %526, %493
  br label %530

530:                                              ; preds = %529
  %531 = load i32, ptr %6, align 4, !tbaa !9
  %532 = add nsw i32 %531, 1
  store i32 %532, ptr %6, align 4, !tbaa !9
  br label %490, !llvm.loop !35

533:                                              ; preds = %490
  %534 = load i32, ptr @crc32_context, align 4, !tbaa !9
  %535 = zext i32 %534 to i64
  %536 = xor i64 %535, 4294967295
  %537 = trunc i64 %536 to i32
  %538 = load i32, ptr %9, align 4, !tbaa !9
  call void @platform_main_end(i32 noundef %537, i32 noundef %538)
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
  br label %10, !llvm.loop !36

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
  br label %5, !llvm.loop !37

36:                                               ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #5
  call void @llvm.lifetime.end.p0(ptr %3) #5
  call void @llvm.lifetime.end.p0(ptr %2) #5
  call void @llvm.lifetime.end.p0(ptr %1) #5
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define internal i32 @func_1() #0 {
  %1 = alloca %union.U1, align 4
  %2 = alloca [6 x [4 x [7 x i64]]], align 16
  %3 = alloca [7 x ptr], align 16
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca %union.U2, align 2
  %12 = alloca %union.U2, align 2
  call void @llvm.lifetime.start.p0(ptr %2) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.func_1.l_7, i64 1344, i1 false)
  call void @llvm.lifetime.start.p0(ptr %3) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %3, ptr align 16 @__const.func_1.l_14, i64 56, i1 false)
  call void @llvm.lifetime.start.p0(ptr %4) #5
  store ptr null, ptr %4, align 8, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %5) #5
  store ptr null, ptr %5, align 8, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %6) #5
  store ptr @g_440, ptr %6, align 8, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %7) #5
  store ptr @g_169, ptr %7, align 8, !tbaa !40
  call void @llvm.lifetime.start.p0(ptr %8) #5
  call void @llvm.lifetime.start.p0(ptr %9) #5
  call void @llvm.lifetime.start.p0(ptr %10) #5
  %13 = getelementptr inbounds [6 x [4 x [7 x i64]]], ptr %2, i64 0, i64 2
  %14 = getelementptr inbounds [4 x [7 x i64]], ptr %13, i64 0, i64 3
  %15 = getelementptr inbounds [7 x i64], ptr %14, i64 0, i64 3
  %16 = load i64, ptr %15, align 8, !tbaa !17
  %17 = trunc i64 %16 to i16
  %18 = getelementptr inbounds [7 x ptr], ptr %3, i64 0, i64 3
  %19 = load ptr, ptr %18, align 8, !tbaa !38
  %20 = getelementptr inbounds [7 x ptr], ptr %3, i64 0, i64 3
  store ptr %19, ptr %20, align 8, !tbaa !38
  %21 = load ptr, ptr %4, align 8, !tbaa !38
  %22 = load ptr, ptr %5, align 8, !tbaa !38
  %23 = load i32, ptr @g_18, align 4, !tbaa !9
  %24 = call i16 @func_8(ptr noundef %19, ptr noundef %21, ptr noundef %22, ptr noundef @g_15, i32 noundef %23)
  %25 = getelementptr inbounds nuw %union.U2, ptr %12, i32 0, i32 0
  store i16 %24, ptr %25, align 2
  %26 = load ptr, ptr @g_201, align 8, !tbaa !42
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %11, ptr align 2 %26, i64 2, i1 true), !tbaa.struct !44
  %27 = load ptr, ptr %4, align 8, !tbaa !38
  %28 = load ptr, ptr %6, align 8, !tbaa !38
  %29 = icmp eq ptr %27, %28
  %30 = zext i1 %29 to i32
  %31 = load i32, ptr @g_441, align 4, !tbaa !9
  %32 = xor i32 %31, %30
  store i32 %32, ptr @g_441, align 4, !tbaa !9
  %33 = icmp ne i32 %32, 0
  br i1 %33, label %40, label %34

34:                                               ; preds = %0
  %35 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 16), align 4
  %36 = lshr i64 %35, 40
  %37 = and i64 %36, 8191
  %38 = trunc i64 %37 to i32
  %39 = icmp ne i32 %38, 0
  br label %40

40:                                               ; preds = %34, %0
  %41 = phi i1 [ true, %0 ], [ %39, %34 ]
  %42 = zext i1 %41 to i32
  %43 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 16), align 4
  %44 = lshr i64 %43, 32
  %45 = and i64 %44, 255
  %46 = trunc i64 %45 to i32
  %47 = call i32 @safe_div_func_int32_t_s_s(i32 noundef %42, i32 noundef %46)
  %48 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_354, i64 8), align 8, !tbaa !16
  %49 = zext i8 %48 to i32
  %50 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), align 8, !tbaa !16
  %51 = zext i8 %50 to i32
  %52 = or i32 %49, %51
  %53 = sext i32 %52 to i64
  %54 = icmp sge i64 %53, 589
  %55 = zext i1 %54 to i32
  %56 = sext i32 %55 to i64
  %57 = getelementptr inbounds nuw %union.U2, ptr %11, i32 0, i32 0
  %58 = load i16, ptr %57, align 2
  %59 = load i16, ptr @g_442, align 2
  %60 = call ptr @func_2(i16 noundef zeroext %17, i16 %58, i64 noundef %56, i16 %59)
  %61 = load ptr, ptr %7, align 8, !tbaa !40
  store ptr %60, ptr %61, align 8, !tbaa !38
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %1, ptr align 4 getelementptr inbounds nuw (i8, ptr @g_483, i64 4), i64 4, i1 false), !tbaa.struct !45
  call void @llvm.lifetime.end.p0(ptr %10) #5
  call void @llvm.lifetime.end.p0(ptr %9) #5
  call void @llvm.lifetime.end.p0(ptr %8) #5
  call void @llvm.lifetime.end.p0(ptr %7) #5
  call void @llvm.lifetime.end.p0(ptr %6) #5
  call void @llvm.lifetime.end.p0(ptr %5) #5
  call void @llvm.lifetime.end.p0(ptr %4) #5
  call void @llvm.lifetime.end.p0(ptr %3) #5
  call void @llvm.lifetime.end.p0(ptr %2) #5
  %62 = getelementptr inbounds nuw %union.U1, ptr %1, i32 0, i32 0
  %63 = load i32, ptr %62, align 4
  ret i32 %63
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
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str.84, ptr noundef %11, i64 noundef %14)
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
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str.92, i32 noundef %5)
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind sspstrong uwtable
define internal ptr @func_2(i16 noundef zeroext %0, i16 %1, i64 noundef %2, i16 %3) #0 {
  %5 = alloca ptr, align 8
  %6 = alloca %union.U2, align 2
  %7 = alloca %union.U2, align 2
  %8 = alloca i16, align 2
  %9 = alloca i64, align 8
  %10 = alloca ptr, align 8
  %11 = alloca ptr, align 8
  %12 = alloca ptr, align 8
  %13 = alloca ptr, align 8
  %14 = alloca ptr, align 8
  %15 = alloca ptr, align 8
  %16 = alloca ptr, align 8
  %17 = alloca ptr, align 8
  %18 = alloca ptr, align 8
  %19 = alloca i32, align 4
  %20 = alloca [8 x [8 x i64]], align 16
  %21 = alloca ptr, align 8
  %22 = alloca ptr, align 8
  %23 = alloca i32, align 4
  %24 = alloca i32, align 4
  %25 = alloca %struct.S0, align 4
  %26 = getelementptr inbounds nuw %union.U2, ptr %6, i32 0, i32 0
  store i16 %1, ptr %26, align 2
  %27 = getelementptr inbounds nuw %union.U2, ptr %7, i32 0, i32 0
  store i16 %3, ptr %27, align 2
  store i16 %0, ptr %8, align 2, !tbaa !27
  store i64 %2, ptr %9, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %10) #5
  store ptr @g_75, ptr %10, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %11) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 8), ptr %11, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %12) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_162, i64 20), ptr %12, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %13) #5
  store ptr @g_73, ptr %13, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %14) #5
  store ptr null, ptr %14, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %15) #5
  store ptr @g_362, ptr %15, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %16) #5
  store ptr null, ptr %16, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %17) #5
  store ptr @g_478, ptr %17, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %18) #5
  store ptr @g_73, ptr %18, align 8, !tbaa !38
  %28 = load ptr, ptr %10, align 8, !tbaa !46
  %29 = load ptr, ptr %11, align 8, !tbaa !48
  store ptr %28, ptr %29, align 8, !tbaa !46
  %30 = load i64, ptr %9, align 8, !tbaa !17
  %31 = trunc i64 %30 to i16
  %32 = load i16, ptr %6, align 2, !tbaa !16
  %33 = trunc i16 %32 to i8
  %34 = load ptr, ptr %10, align 8, !tbaa !46
  %35 = load i32, ptr %34, align 4, !tbaa !9
  %36 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef -177129076, i32 noundef %35)
  %37 = trunc i32 %36 to i8
  %38 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %33, i8 noundef signext %37)
  %39 = load ptr, ptr %12, align 8, !tbaa !14
  store i8 %38, ptr %39, align 1, !tbaa !16
  %40 = zext i8 %38 to i32
  %41 = load volatile i32, ptr @g_49, align 4, !tbaa !19
  %42 = load ptr, ptr %12, align 8, !tbaa !14
  %43 = load ptr, ptr %10, align 8, !tbaa !46
  %44 = load i32, ptr %43, align 4, !tbaa !9
  %45 = load i8, ptr @g_440, align 8, !tbaa !16
  %46 = zext i8 %45 to i32
  %47 = load ptr, ptr %10, align 8, !tbaa !46
  %48 = load i32, ptr %47, align 4, !tbaa !9
  %49 = icmp sle i32 %46, %48
  %50 = zext i1 %49 to i32
  %51 = icmp sle i32 %44, %50
  %52 = zext i1 %51 to i32
  %53 = load i16, ptr %7, align 2, !tbaa !16
  %54 = zext i16 %53 to i32
  %55 = xor i32 %52, %54
  %56 = load ptr, ptr %12, align 8, !tbaa !14
  %57 = icmp eq ptr %42, %56
  %58 = zext i1 %57 to i32
  %59 = load i16, ptr %6, align 2, !tbaa !16
  %60 = zext i16 %59 to i32
  %61 = load ptr, ptr %15, align 8, !tbaa !50
  %62 = load i16, ptr %61, align 2, !tbaa !27
  %63 = zext i16 %62 to i32
  %64 = and i32 %63, %60
  %65 = trunc i32 %64 to i16
  store i16 %65, ptr %61, align 2, !tbaa !27
  %66 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %65, i32 noundef 14)
  %67 = zext i16 %66 to i32
  %68 = load i16, ptr %7, align 2, !tbaa !16
  %69 = zext i16 %68 to i32
  %70 = or i32 %67, %69
  %71 = icmp sgt i32 %40, %70
  %72 = xor i1 %71, true
  %73 = zext i1 %72 to i32
  %74 = sext i32 %73 to i64
  %75 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %74, i64 noundef 0)
  %76 = load ptr, ptr %10, align 8, !tbaa !46
  %77 = load i32, ptr %76, align 4, !tbaa !9
  %78 = sext i32 %77 to i64
  %79 = and i64 %75, %78
  %80 = call zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext -6, i8 noundef zeroext -2)
  %81 = zext i8 %80 to i32
  %82 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %31, i32 noundef %81)
  %83 = icmp ne i16 %82, 0
  br i1 %83, label %84, label %85

84:                                               ; preds = %4
  store ptr @g_440, ptr %5, align 8
  store i32 1, ptr %19, align 4
  br label %135

85:                                               ; preds = %4
  call void @llvm.lifetime.start.p0(ptr %20) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %20, ptr align 16 @__const.func_2.l_468, i64 512, i1 false)
  call void @llvm.lifetime.start.p0(ptr %21) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), ptr %21, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %22) #5
  store ptr @g_283, ptr %22, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %23) #5
  call void @llvm.lifetime.start.p0(ptr %24) #5
  %86 = load i16, ptr %7, align 2, !tbaa !16
  %87 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext -443, i16 noundef signext %86)
  %88 = getelementptr inbounds [8 x [8 x i64]], ptr %20, i64 0, i64 3
  %89 = getelementptr inbounds [8 x i64], ptr %88, i64 0, i64 7
  %90 = load i64, ptr %89, align 8, !tbaa !17
  %91 = load i16, ptr %6, align 2, !tbaa !16
  %92 = trunc i16 %91 to i8
  %93 = load ptr, ptr %16, align 8, !tbaa !52
  %94 = icmp eq ptr %93, @g_201
  %95 = zext i1 %94 to i32
  %96 = call zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %92, i32 noundef %95)
  %97 = zext i8 %96 to i32
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %25, ptr align 4 @g_474, i64 28, i1 true), !tbaa.struct !56
  %98 = getelementptr inbounds [8 x [8 x i64]], ptr %20, i64 0, i64 7
  %99 = getelementptr inbounds [8 x i64], ptr %98, i64 0, i64 5
  %100 = load i64, ptr %99, align 8, !tbaa !17
  %101 = load ptr, ptr %21, align 8, !tbaa !46
  %102 = load i32, ptr %101, align 4, !tbaa !9
  %103 = add i32 %102, -1
  store i32 %103, ptr %101, align 4, !tbaa !9
  %104 = load ptr, ptr %12, align 8, !tbaa !14
  store i8 6, ptr %104, align 1, !tbaa !16
  %105 = icmp eq i64 %100, 6
  %106 = zext i1 %105 to i32
  %107 = sext i32 %106 to i64
  %108 = load ptr, ptr %22, align 8, !tbaa !54
  store i64 %107, ptr %108, align 8, !tbaa !17
  %109 = xor i64 %107, -10
  %110 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_354, i64 8), align 8, !tbaa !16
  %111 = sext i16 %110 to i64
  %112 = or i64 %109, %111
  %113 = trunc i64 %112 to i16
  %114 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %113, i32 noundef 15)
  %115 = zext i16 %114 to i32
  %116 = icmp sge i32 %97, %115
  %117 = zext i1 %116 to i32
  %118 = sext i32 %117 to i64
  %119 = icmp slt i64 %90, %118
  %120 = zext i1 %119 to i32
  %121 = call i32 @safe_unary_minus_func_uint32_t_u(i32 noundef %120)
  %122 = zext i32 %121 to i64
  %123 = getelementptr inbounds [8 x [8 x i64]], ptr %20, i64 0, i64 7
  %124 = getelementptr inbounds [8 x i64], ptr %123, i64 0, i64 0
  %125 = load i64, ptr %124, align 16, !tbaa !17
  %126 = icmp eq i64 %122, %125
  %127 = zext i1 %126 to i32
  %128 = trunc i32 %127 to i8
  %129 = call zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext %128, i32 noundef 7)
  %130 = zext i8 %129 to i32
  %131 = load ptr, ptr %10, align 8, !tbaa !46
  store i32 %130, ptr %131, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %24) #5
  call void @llvm.lifetime.end.p0(ptr %23) #5
  call void @llvm.lifetime.end.p0(ptr %22) #5
  call void @llvm.lifetime.end.p0(ptr %21) #5
  call void @llvm.lifetime.end.p0(ptr %20) #5
  br label %132

132:                                              ; preds = %85
  %133 = load ptr, ptr %17, align 8, !tbaa !46
  %134 = load ptr, ptr %11, align 8, !tbaa !48
  store ptr %133, ptr %134, align 8, !tbaa !46
  store ptr @g_73, ptr %5, align 8
  store i32 1, ptr %19, align 4
  br label %135

135:                                              ; preds = %132, %84
  call void @llvm.lifetime.end.p0(ptr %18) #5
  call void @llvm.lifetime.end.p0(ptr %17) #5
  call void @llvm.lifetime.end.p0(ptr %16) #5
  call void @llvm.lifetime.end.p0(ptr %15) #5
  call void @llvm.lifetime.end.p0(ptr %14) #5
  call void @llvm.lifetime.end.p0(ptr %13) #5
  call void @llvm.lifetime.end.p0(ptr %12) #5
  call void @llvm.lifetime.end.p0(ptr %11) #5
  call void @llvm.lifetime.end.p0(ptr %10) #5
  %136 = load ptr, ptr %5, align 8
  ret ptr %136
}

; Function Attrs: nounwind sspstrong uwtable
define internal i16 @func_8(ptr noundef %0, ptr noundef %1, ptr noundef %2, ptr noundef %3, i32 noundef %4) #0 {
  %6 = alloca %union.U2, align 2
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca ptr, align 8
  %14 = alloca ptr, align 8
  %15 = alloca [5 x [8 x [3 x ptr]]], align 16
  %16 = alloca ptr, align 8
  %17 = alloca %union.U2, align 2
  %18 = alloca i64, align 8
  %19 = alloca ptr, align 8
  %20 = alloca i16, align 2
  %21 = alloca [2 x ptr], align 16
  %22 = alloca i32, align 4
  %23 = alloca i32, align 4
  %24 = alloca [8 x [4 x i32]], align 16
  %25 = alloca i32, align 4
  %26 = alloca i32, align 4
  %27 = alloca i8, align 1
  %28 = alloca i32, align 4
  %29 = alloca [3 x [5 x [3 x i16]]], align 16
  %30 = alloca i32, align 4
  %31 = alloca i32, align 4
  %32 = alloca i16, align 2
  %33 = alloca i32, align 4
  %34 = alloca i32, align 4
  %35 = alloca i32, align 4
  %36 = alloca i32, align 4
  %37 = alloca i8, align 1
  %38 = alloca i32, align 4
  %39 = alloca [8 x [5 x [6 x i32]]], align 16
  %40 = alloca i64, align 8
  %41 = alloca i32, align 4
  %42 = alloca i16, align 2
  %43 = alloca ptr, align 8
  %44 = alloca ptr, align 8
  %45 = alloca ptr, align 8
  %46 = alloca i32, align 4
  %47 = alloca i32, align 4
  %48 = alloca i32, align 4
  %49 = alloca [2 x ptr], align 16
  %50 = alloca ptr, align 8
  %51 = alloca i32, align 4
  %52 = alloca ptr, align 8
  %53 = alloca ptr, align 8
  %54 = alloca ptr, align 8
  %55 = alloca i16, align 2
  %56 = alloca i32, align 4
  %57 = alloca i32, align 4
  %58 = alloca i32, align 4
  %59 = alloca i32, align 4
  %60 = alloca i32, align 4
  %61 = alloca ptr, align 8
  %62 = alloca ptr, align 8
  %63 = alloca i32, align 4
  %64 = alloca %struct.S0, align 4
  %65 = alloca ptr, align 8
  %66 = alloca [6 x i64], align 16
  %67 = alloca i32, align 4
  %68 = alloca ptr, align 8
  %69 = alloca [7 x ptr], align 16
  %70 = alloca i32, align 4
  %71 = alloca i32, align 4
  %72 = alloca i32, align 4
  %73 = alloca [8 x ptr], align 16
  %74 = alloca i32, align 4
  %75 = alloca %union.U1, align 4
  %76 = alloca ptr, align 8
  %77 = alloca ptr, align 8
  %78 = alloca [6 x i32], align 16
  %79 = alloca ptr, align 8
  %80 = alloca i32, align 4
  %81 = alloca [6 x ptr], align 16
  %82 = alloca i32, align 4
  %83 = alloca ptr, align 8
  %84 = alloca [4 x i32], align 16
  %85 = alloca i32, align 4
  %86 = alloca [2 x [3 x [6 x ptr]]], align 16
  %87 = alloca ptr, align 8
  %88 = alloca i32, align 4
  %89 = alloca i32, align 4
  %90 = alloca i32, align 4
  %91 = alloca ptr, align 8
  %92 = alloca ptr, align 8
  %93 = alloca ptr, align 8
  %94 = alloca ptr, align 8
  %95 = alloca ptr, align 8
  %96 = alloca i32, align 4
  %97 = alloca ptr, align 8
  %98 = alloca i32, align 4
  %99 = alloca ptr, align 8
  %100 = alloca [3 x ptr], align 16
  %101 = alloca [4 x i32], align 16
  %102 = alloca i16, align 2
  %103 = alloca i32, align 4
  %104 = alloca i32, align 4
  %105 = alloca i32, align 4
  %106 = alloca i32, align 4
  %107 = alloca i32, align 4
  %108 = alloca i32, align 4
  %109 = alloca i32, align 4
  %110 = alloca ptr, align 8
  %111 = alloca ptr, align 8
  %112 = alloca ptr, align 8
  %113 = alloca [5 x ptr], align 16
  %114 = alloca i32, align 4
  %115 = alloca [4 x ptr], align 16
  %116 = alloca ptr, align 8
  %117 = alloca i32, align 4
  %118 = alloca [2 x [1 x [3 x i16]]], align 2
  %119 = alloca ptr, align 8
  %120 = alloca ptr, align 8
  %121 = alloca ptr, align 8
  %122 = alloca [5 x ptr], align 16
  %123 = alloca ptr, align 8
  %124 = alloca ptr, align 8
  %125 = alloca ptr, align 8
  %126 = alloca ptr, align 8
  %127 = alloca [3 x [7 x ptr]], align 16
  %128 = alloca [1 x i8], align 1
  %129 = alloca i32, align 4
  %130 = alloca i32, align 4
  %131 = alloca i32, align 4
  %132 = alloca [7 x ptr], align 16
  %133 = alloca ptr, align 8
  %134 = alloca [2 x ptr], align 16
  %135 = alloca i32, align 4
  %136 = alloca ptr, align 8
  %137 = alloca i32, align 4
  %138 = alloca i16, align 2
  %139 = alloca ptr, align 8
  %140 = alloca i32, align 4
  %141 = alloca ptr, align 8
  %142 = alloca [4 x [7 x ptr]], align 16
  %143 = alloca ptr, align 8
  %144 = alloca i32, align 4
  %145 = alloca i32, align 4
  %146 = alloca [10 x [10 x ptr]], align 16
  %147 = alloca i32, align 4
  %148 = alloca i32, align 4
  %149 = alloca ptr, align 8
  %150 = alloca [9 x ptr], align 16
  %151 = alloca i32, align 4
  %152 = alloca i32, align 4
  %153 = alloca ptr, align 8
  %154 = alloca %union.U2, align 2
  %155 = alloca ptr, align 8
  %156 = alloca ptr, align 8
  %157 = alloca ptr, align 8
  %158 = alloca ptr, align 8
  %159 = alloca ptr, align 8
  %160 = alloca %union.U2, align 2
  %161 = alloca %union.U1, align 4
  %162 = alloca i16, align 2
  %163 = alloca [7 x ptr], align 16
  %164 = alloca ptr, align 8
  %165 = alloca i32, align 4
  %166 = alloca ptr, align 8
  %167 = alloca ptr, align 8
  %168 = alloca i32, align 4
  %169 = alloca i16, align 2
  %170 = alloca [5 x ptr], align 16
  %171 = alloca i32, align 4
  %172 = alloca i32, align 4
  %173 = alloca [8 x [10 x [3 x i32]]], align 16
  %174 = alloca ptr, align 8
  %175 = alloca [3 x [2 x [1 x ptr]]], align 16
  %176 = alloca [2 x [2 x i16]], align 2
  %177 = alloca i16, align 2
  %178 = alloca ptr, align 8
  %179 = alloca ptr, align 8
  %180 = alloca [8 x ptr], align 16
  %181 = alloca i64, align 8
  %182 = alloca i32, align 4
  %183 = alloca i32, align 4
  %184 = alloca i32, align 4
  %185 = alloca %union.U1, align 4
  %186 = alloca %union.U2, align 2
  %187 = alloca %union.U3, align 8
  store ptr %0, ptr %7, align 8, !tbaa !38
  store ptr %1, ptr %8, align 8, !tbaa !38
  store ptr %2, ptr %9, align 8, !tbaa !38
  store ptr %3, ptr %10, align 8, !tbaa !38
  store i32 %4, ptr %11, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %12) #5
  store i32 1, ptr %12, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %13) #5
  store ptr null, ptr %13, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %14) #5
  store ptr @g_24, ptr %14, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %15) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %15, ptr align 16 @__const.func_8.l_25, i64 960, i1 false)
  call void @llvm.lifetime.start.p0(ptr %16) #5
  store ptr @g_32, ptr %16, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %17) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %17, ptr align 2 @__const.func_8.l_33, i64 2, i1 false)
  call void @llvm.lifetime.start.p0(ptr %18) #5
  store i64 1, ptr %18, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %19) #5
  store ptr @g_73, ptr %19, align 8, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %20) #5
  store i16 -5, ptr %20, align 2, !tbaa !27
  call void @llvm.lifetime.start.p0(ptr %21) #5
  call void @llvm.lifetime.start.p0(ptr %22) #5
  store i32 -10, ptr %22, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %23) #5
  store i32 -4, ptr %23, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %24) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %24, ptr align 16 @__const.func_8.l_210, i64 128, i1 false)
  call void @llvm.lifetime.start.p0(ptr %25) #5
  store i32 -2135391773, ptr %25, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %26) #5
  store i32 -1639568817, ptr %26, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %27) #5
  store i8 -42, ptr %27, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %28) #5
  store i32 -7, ptr %28, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %29) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %29, ptr align 16 @__const.func_8.l_395, i64 90, i1 false)
  call void @llvm.lifetime.start.p0(ptr %30) #5
  store i32 -1593448047, ptr %30, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %31) #5
  store i32 1, ptr %31, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %32) #5
  store i16 21413, ptr %32, align 2, !tbaa !27
  call void @llvm.lifetime.start.p0(ptr %33) #5
  store i32 -752376088, ptr %33, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %34) #5
  call void @llvm.lifetime.start.p0(ptr %35) #5
  call void @llvm.lifetime.start.p0(ptr %36) #5
  store i32 0, ptr %34, align 4, !tbaa !9
  br label %188

188:                                              ; preds = %195, %5
  %189 = load i32, ptr %34, align 4, !tbaa !9
  %190 = icmp slt i32 %189, 2
  br i1 %190, label %191, label %198

191:                                              ; preds = %188
  %192 = load i32, ptr %34, align 4, !tbaa !9
  %193 = sext i32 %192 to i64
  %194 = getelementptr inbounds [2 x ptr], ptr %21, i64 0, i64 %193
  store ptr null, ptr %194, align 8, !tbaa !57
  br label %195

195:                                              ; preds = %191
  %196 = load i32, ptr %34, align 4, !tbaa !9
  %197 = add nsw i32 %196, 1
  store i32 %197, ptr %34, align 4, !tbaa !9
  br label %188, !llvm.loop !59

198:                                              ; preds = %188
  %199 = load i8, ptr @g_15, align 8, !tbaa !16
  %200 = load ptr, ptr %9, align 8, !tbaa !38
  %201 = icmp eq ptr @g_15, %200
  %202 = zext i1 %201 to i32
  %203 = sext i32 %202 to i64
  %204 = load i32, ptr %11, align 4, !tbaa !9
  %205 = load i32, ptr %12, align 4, !tbaa !9
  %206 = icmp eq i32 %204, %205
  %207 = zext i1 %206 to i32
  %208 = sext i32 %207 to i64
  %209 = load ptr, ptr %14, align 8, !tbaa !54
  %210 = load i64, ptr %209, align 8, !tbaa !17
  %211 = and i64 %210, %208
  store i64 %211, ptr %209, align 8, !tbaa !17
  %212 = load i64, ptr @g_26, align 8, !tbaa !17
  %213 = add i64 %212, 1
  store i64 %213, ptr @g_26, align 8, !tbaa !17
  %214 = icmp uge i64 %211, %213
  %215 = zext i1 %214 to i32
  %216 = sext i32 %215 to i64
  %217 = and i64 3907913897, %216
  %218 = icmp ne i64 %217, 0
  br i1 %218, label %227, label %219

219:                                              ; preds = %198
  %220 = load i32, ptr %11, align 4, !tbaa !9
  %221 = sext i32 %220 to i64
  %222 = xor i64 61531, %221
  %223 = trunc i64 %222 to i16
  %224 = call zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext %223, i16 noundef zeroext -28627)
  %225 = zext i16 %224 to i32
  %226 = icmp ne i32 %225, 0
  br label %227

227:                                              ; preds = %219, %198
  %228 = phi i1 [ true, %198 ], [ %226, %219 ]
  %229 = zext i1 %228 to i32
  %230 = load ptr, ptr %16, align 8, !tbaa !46
  store i32 %229, ptr %230, align 4, !tbaa !9
  %231 = zext i32 %229 to i64
  %232 = icmp ne i64 %231, 4294967295
  %233 = zext i1 %232 to i32
  %234 = load i8, ptr @g_15, align 8, !tbaa !16
  %235 = zext i8 %234 to i32
  %236 = icmp eq i32 %233, %235
  %237 = zext i1 %236 to i32
  %238 = trunc i32 %237 to i16
  %239 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %238, i16 noundef zeroext -5)
  %240 = icmp uge i64 %203, -4742996256277563141
  %241 = zext i1 %240 to i32
  %242 = load i32, ptr @g_18, align 4, !tbaa !9
  %243 = icmp eq i32 %241, %242
  %244 = zext i1 %243 to i32
  %245 = or i32 %244, 65535
  %246 = icmp ne i32 %245, 0
  br i1 %246, label %247, label %1279

247:                                              ; preds = %227
  call void @llvm.lifetime.start.p0(ptr %37) #5
  store i8 82, ptr %37, align 1, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %38) #5
  store i32 -268864393, ptr %38, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %39) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %39, ptr align 16 @__const.func_8.l_79, i64 960, i1 false)
  call void @llvm.lifetime.start.p0(ptr %40) #5
  store i64 -981242936584744705, ptr %40, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %41) #5
  store i32 604569931, ptr %41, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %42) #5
  store i16 1, ptr %42, align 2, !tbaa !27
  call void @llvm.lifetime.start.p0(ptr %43) #5
  store ptr null, ptr %43, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %44) #5
  store ptr %37, ptr %44, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %45) #5
  store ptr @g_15, ptr %45, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %46) #5
  call void @llvm.lifetime.start.p0(ptr %47) #5
  call void @llvm.lifetime.start.p0(ptr %48) #5
  %248 = load i32, ptr %12, align 4, !tbaa !9
  %249 = load i64, ptr %18, align 8, !tbaa !17
  %250 = load i8, ptr @g_15, align 8, !tbaa !16
  %251 = zext i8 %250 to i64
  %252 = icmp ule i64 %249, %251
  %253 = zext i1 %252 to i32
  %254 = load i8, ptr %37, align 1, !tbaa !16
  %255 = sext i8 %254 to i32
  %256 = and i32 %255, %253
  %257 = trunc i32 %256 to i8
  store i8 %257, ptr %37, align 1, !tbaa !16
  %258 = load ptr, ptr %16, align 8, !tbaa !46
  %259 = icmp eq ptr %258, null
  %260 = zext i1 %259 to i32
  %261 = load i32, ptr @g_18, align 4, !tbaa !9
  %262 = icmp sge i32 %260, %261
  %263 = zext i1 %262 to i32
  %264 = and i32 %248, %263
  %265 = trunc i32 %264 to i16
  %266 = load i64, ptr @g_24, align 8, !tbaa !17
  %267 = trunc i64 %266 to i16
  %268 = call zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext %265, i16 noundef zeroext %267)
  %269 = icmp ne i16 %268, 0
  br i1 %269, label %270, label %1214

270:                                              ; preds = %247
  call void @llvm.lifetime.start.p0(ptr %49) #5
  call void @llvm.lifetime.start.p0(ptr %50) #5
  %271 = getelementptr inbounds [2 x ptr], ptr %49, i64 0, i64 1
  store ptr %271, ptr %50, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %51) #5
  store i32 1, ptr %51, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %52) #5
  store ptr @g_75, ptr %52, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %53) #5
  store ptr @g_15, ptr %53, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %54) #5
  store ptr %37, ptr %54, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %55) #5
  store i16 2121, ptr %55, align 2, !tbaa !27
  call void @llvm.lifetime.start.p0(ptr %56) #5
  store i32 -1189946022, ptr %56, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %57) #5
  store i32 1708768355, ptr %57, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %58) #5
  store i32 -1, ptr %58, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %59) #5
  store i32 665508858, ptr %59, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %60) #5
  store i32 -613833123, ptr %60, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %61) #5
  store ptr %52, ptr %61, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %62) #5
  store ptr %61, ptr %62, align 8, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %63) #5
  store i32 0, ptr %63, align 4, !tbaa !9
  br label %272

272:                                              ; preds = %279, %270
  %273 = load i32, ptr %63, align 4, !tbaa !9
  %274 = icmp slt i32 %273, 2
  br i1 %274, label %275, label %282

275:                                              ; preds = %272
  %276 = load i32, ptr %63, align 4, !tbaa !9
  %277 = sext i32 %276 to i64
  %278 = getelementptr inbounds [2 x ptr], ptr %49, i64 0, i64 %277
  store ptr @g_48, ptr %278, align 8, !tbaa !46
  br label %279

279:                                              ; preds = %275
  %280 = load i32, ptr %63, align 4, !tbaa !9
  %281 = add nsw i32 %280, 1
  store i32 %281, ptr %63, align 4, !tbaa !9
  br label %272, !llvm.loop !63

282:                                              ; preds = %272
  %283 = load i32, ptr @g_18, align 4, !tbaa !9
  %284 = load ptr, ptr %50, align 8, !tbaa !48
  store ptr null, ptr %284, align 8, !tbaa !46
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %64, ptr align 4 @g_49, i64 28, i1 true), !tbaa.struct !56
  %285 = load i64, ptr @g_26, align 8, !tbaa !17
  %286 = load i32, ptr %11, align 4, !tbaa !9
  %287 = sext i32 %286 to i64
  %288 = icmp ne i64 %285, %287
  %289 = zext i1 %288 to i32
  %290 = load i32, ptr %11, align 4, !tbaa !9
  %291 = trunc i32 %290 to i16
  %292 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %291, i32 noundef 1)
  %293 = sext i16 %292 to i32
  %294 = icmp ne i32 %293, 0
  br i1 %294, label %295, label %347

295:                                              ; preds = %282
  %296 = load i32, ptr %11, align 4, !tbaa !9
  %297 = sext i32 %296 to i64
  %298 = load i32, ptr @g_18, align 4, !tbaa !9
  %299 = trunc i32 %298 to i16
  %300 = call zeroext i16 @safe_unary_minus_func_uint16_t_u(i16 noundef zeroext %299)
  %301 = zext i16 %300 to i32
  %302 = load i32, ptr %11, align 4, !tbaa !9
  %303 = icmp sgt i32 %301, %302
  %304 = zext i1 %303 to i32
  %305 = call i32 @safe_div_func_uint32_t_u_u(i32 noundef %304, i32 noundef 452125193)
  %306 = zext i32 %305 to i64
  %307 = load i64, ptr @g_26, align 8, !tbaa !17
  %308 = xor i64 %306, %307
  %309 = icmp ne i64 %308, 0
  br i1 %309, label %310, label %313

310:                                              ; preds = %295
  %311 = load i32, ptr %51, align 4, !tbaa !9
  %312 = icmp ne i32 %311, 0
  br label %313

313:                                              ; preds = %310, %295
  %314 = phi i1 [ false, %295 ], [ %312, %310 ]
  %315 = zext i1 %314 to i32
  %316 = trunc i32 %315 to i16
  %317 = load i32, ptr @g_32, align 4, !tbaa !9
  %318 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %316, i32 noundef %317)
  %319 = sext i16 %318 to i64
  %320 = load i8, ptr %37, align 1, !tbaa !16
  %321 = sext i8 %320 to i64
  %322 = call i64 @safe_mod_func_int64_t_s_s(i64 noundef %319, i64 noundef %321)
  %323 = trunc i64 %322 to i16
  %324 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %323, i16 noundef signext 3391)
  %325 = load ptr, ptr %19, align 8, !tbaa !38
  %326 = load ptr, ptr %7, align 8, !tbaa !38
  %327 = icmp eq ptr %325, %326
  %328 = zext i1 %327 to i32
  %329 = load ptr, ptr %52, align 8, !tbaa !46
  %330 = load i32, ptr %329, align 4, !tbaa !9
  %331 = and i32 %330, %328
  store i32 %331, ptr %329, align 4, !tbaa !9
  %332 = sext i32 %331 to i64
  %333 = load i64, ptr %18, align 8, !tbaa !17
  %334 = xor i64 %332, %333
  %335 = icmp uge i64 %297, %334
  br i1 %335, label %339, label %336

336:                                              ; preds = %313
  %337 = load i32, ptr @g_18, align 4, !tbaa !9
  %338 = icmp ne i32 %337, 0
  br label %339

339:                                              ; preds = %336, %313
  %340 = phi i1 [ true, %313 ], [ %338, %336 ]
  %341 = zext i1 %340 to i32
  %342 = sext i32 %341 to i64
  %343 = icmp sle i64 %342, -1
  %344 = zext i1 %343 to i32
  %345 = sext i32 %344 to i64
  %346 = icmp ne i64 %345, 0
  br label %347

347:                                              ; preds = %339, %282
  %348 = phi i1 [ false, %282 ], [ %346, %339 ]
  %349 = zext i1 %348 to i32
  %350 = load i32, ptr %11, align 4, !tbaa !9
  %351 = trunc i32 %350 to i8
  %352 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext 1, i8 noundef zeroext %351)
  %353 = zext i8 %352 to i32
  %354 = load ptr, ptr %53, align 8, !tbaa !14
  %355 = load i8, ptr %354, align 1, !tbaa !16
  %356 = zext i8 %355 to i32
  %357 = xor i32 %356, %353
  %358 = trunc i32 %357 to i8
  store i8 %358, ptr %354, align 1, !tbaa !16
  %359 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext %358, i8 noundef zeroext 1)
  %360 = zext i8 %359 to i64
  %361 = icmp sge i64 %360, 17698
  %362 = zext i1 %361 to i32
  %363 = load i64, ptr @g_26, align 8, !tbaa !17
  %364 = trunc i64 %363 to i8
  %365 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext 0, i8 noundef zeroext %364)
  %366 = load ptr, ptr %54, align 8, !tbaa !14
  store i8 %365, ptr %366, align 1, !tbaa !16
  %367 = sext i8 %365 to i32
  %368 = icmp sgt i32 %289, %367
  %369 = zext i1 %368 to i32
  %370 = trunc i32 %369 to i8
  %371 = call zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %370, i8 noundef zeroext -5)
  %372 = zext i8 %371 to i64
  %373 = icmp sgt i64 %372, 1146680363
  %374 = zext i1 %373 to i32
  %375 = trunc i32 %374 to i16
  %376 = load i32, ptr %11, align 4, !tbaa !9
  %377 = trunc i32 %376 to i16
  %378 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %375, i16 noundef signext %377)
  %379 = sext i16 %378 to i32
  %380 = load i32, ptr %38, align 4, !tbaa !9
  %381 = and i32 %379, %380
  %382 = load i8, ptr @g_73, align 8, !tbaa !16
  %383 = zext i8 %382 to i32
  %384 = icmp sge i32 %381, %383
  %385 = zext i1 %384 to i32
  store i32 %385, ptr %38, align 4, !tbaa !9
  %386 = trunc i32 %385 to i8
  %387 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext 0, i8 noundef signext %386)
  %388 = sext i8 %387 to i64
  %389 = icmp slt i64 %388, -2
  %390 = zext i1 %389 to i32
  %391 = trunc i32 %390 to i8
  %392 = load i32, ptr @g_18, align 4, !tbaa !9
  %393 = trunc i32 %392 to i8
  %394 = call zeroext i8 @safe_add_func_uint8_t_u_u(i8 noundef zeroext %391, i8 noundef zeroext %393)
  %395 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 1
  %396 = getelementptr inbounds [5 x [6 x i32]], ptr %395, i64 0, i64 3
  %397 = getelementptr inbounds [6 x i32], ptr %396, i64 0, i64 0
  %398 = load i32, ptr %397, align 8, !tbaa !9
  %399 = trunc i32 %398 to i8
  %400 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %394, i8 noundef signext %399)
  %401 = load i32, ptr %11, align 4, !tbaa !9
  %402 = trunc i32 %401 to i8
  %403 = call signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext %400, i8 noundef signext %402)
  %404 = sext i8 %403 to i32
  %405 = load i32, ptr %11, align 4, !tbaa !9
  %406 = icmp slt i32 %404, %405
  %407 = zext i1 %406 to i32
  %408 = and i32 %283, %407
  %409 = load i32, ptr %11, align 4, !tbaa !9
  %410 = icmp sgt i32 %408, %409
  %411 = zext i1 %410 to i32
  %412 = load i32, ptr %11, align 4, !tbaa !9
  %413 = sext i32 %412 to i64
  %414 = icmp ne i64 58549, %413
  br i1 %414, label %415, label %590

415:                                              ; preds = %347
  call void @llvm.lifetime.start.p0(ptr %65) #5
  store ptr @g_75, ptr %65, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %66) #5
  call void @llvm.memset.p0.i64(ptr align 16 %66, i8 0, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %67) #5
  %416 = load ptr, ptr %65, align 8, !tbaa !46
  %417 = load volatile ptr, ptr @g_81, align 8, !tbaa !48
  store ptr %416, ptr %417, align 8, !tbaa !46
  store i64 0, ptr @g_26, align 8, !tbaa !17
  br label %418

418:                                              ; preds = %586, %415
  %419 = load i64, ptr @g_26, align 8, !tbaa !17
  %420 = icmp ule i64 %419, 1
  br i1 %420, label %421, label %589

421:                                              ; preds = %418
  store i64 0, ptr @g_24, align 8, !tbaa !17
  br label %422

422:                                              ; preds = %446, %421
  %423 = load i64, ptr @g_24, align 8, !tbaa !17
  %424 = icmp ule i64 %423, 1
  br i1 %424, label %425, label %449

425:                                              ; preds = %422
  call void @llvm.lifetime.start.p0(ptr %68) #5
  %426 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 1
  %427 = getelementptr inbounds [5 x [6 x i32]], ptr %426, i64 0, i64 3
  %428 = getelementptr inbounds [6 x i32], ptr %427, i64 0, i64 0
  store ptr %428, ptr %68, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %69) #5
  call void @llvm.lifetime.start.p0(ptr %70) #5
  store i32 0, ptr %70, align 4, !tbaa !9
  br label %429

429:                                              ; preds = %439, %425
  %430 = load i32, ptr %70, align 4, !tbaa !9
  %431 = icmp slt i32 %430, 7
  br i1 %431, label %432, label %442

432:                                              ; preds = %429
  %433 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 1
  %434 = getelementptr inbounds [5 x [6 x i32]], ptr %433, i64 0, i64 3
  %435 = getelementptr inbounds [6 x i32], ptr %434, i64 0, i64 0
  %436 = load i32, ptr %70, align 4, !tbaa !9
  %437 = sext i32 %436 to i64
  %438 = getelementptr inbounds [7 x ptr], ptr %69, i64 0, i64 %437
  store ptr %435, ptr %438, align 8, !tbaa !46
  br label %439

439:                                              ; preds = %432
  %440 = load i32, ptr %70, align 4, !tbaa !9
  %441 = add nsw i32 %440, 1
  store i32 %441, ptr %70, align 4, !tbaa !9
  br label %429, !llvm.loop !64

442:                                              ; preds = %429
  %443 = getelementptr inbounds [6 x i64], ptr %66, i64 0, i64 1
  %444 = load i64, ptr %443, align 8, !tbaa !17
  %445 = add i64 %444, 1
  store i64 %445, ptr %443, align 8, !tbaa !17
  call void @llvm.lifetime.end.p0(ptr %70) #5
  call void @llvm.lifetime.end.p0(ptr %69) #5
  call void @llvm.lifetime.end.p0(ptr %68) #5
  br label %446

446:                                              ; preds = %442
  %447 = load i64, ptr @g_24, align 8, !tbaa !17
  %448 = add i64 %447, 1
  store i64 %448, ptr @g_24, align 8, !tbaa !17
  br label %422, !llvm.loop !65

449:                                              ; preds = %422
  %450 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 1
  %451 = getelementptr inbounds [5 x [6 x i32]], ptr %450, i64 0, i64 3
  %452 = getelementptr inbounds [6 x i32], ptr %451, i64 0, i64 0
  %453 = load i32, ptr %452, align 8, !tbaa !9
  %454 = icmp ne i32 %453, 0
  br i1 %454, label %455, label %456

455:                                              ; preds = %449
  br label %589

456:                                              ; preds = %449
  %457 = load i8, ptr @g_15, align 8, !tbaa !16
  %458 = zext i8 %457 to i16
  %459 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %458, i32 noundef 1)
  %460 = sext i16 %459 to i32
  %461 = load ptr, ptr %52, align 8, !tbaa !46
  %462 = load i32, ptr %461, align 4, !tbaa !9
  %463 = xor i32 %462, %460
  store i32 %463, ptr %461, align 4, !tbaa !9
  store i32 0, ptr @g_18, align 4, !tbaa !9
  br label %464

464:                                              ; preds = %582, %456
  %465 = load i32, ptr @g_18, align 4, !tbaa !9
  %466 = icmp sle i32 %465, 1
  br i1 %466, label %467, label %585

467:                                              ; preds = %464
  call void @llvm.lifetime.start.p0(ptr %71) #5
  store i32 -193685220, ptr %71, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %72) #5
  store i32 1697268372, ptr %72, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %73) #5
  %468 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 4
  %469 = getelementptr inbounds [5 x [6 x i32]], ptr %468, i64 0, i64 1
  %470 = getelementptr inbounds [6 x i32], ptr %469, i64 0, i64 3
  store ptr %470, ptr %73, align 8, !tbaa !46
  %471 = getelementptr inbounds ptr, ptr %73, i64 1
  store ptr null, ptr %471, align 8, !tbaa !46
  %472 = getelementptr inbounds ptr, ptr %73, i64 2
  %473 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 4
  %474 = getelementptr inbounds [5 x [6 x i32]], ptr %473, i64 0, i64 1
  %475 = getelementptr inbounds [6 x i32], ptr %474, i64 0, i64 3
  store ptr %475, ptr %472, align 8, !tbaa !46
  %476 = getelementptr inbounds ptr, ptr %73, i64 3
  store ptr null, ptr %476, align 8, !tbaa !46
  %477 = getelementptr inbounds ptr, ptr %73, i64 4
  %478 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 4
  %479 = getelementptr inbounds [5 x [6 x i32]], ptr %478, i64 0, i64 1
  %480 = getelementptr inbounds [6 x i32], ptr %479, i64 0, i64 3
  store ptr %480, ptr %477, align 8, !tbaa !46
  %481 = getelementptr inbounds ptr, ptr %73, i64 5
  store ptr null, ptr %481, align 8, !tbaa !46
  %482 = getelementptr inbounds ptr, ptr %73, i64 6
  %483 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 4
  %484 = getelementptr inbounds [5 x [6 x i32]], ptr %483, i64 0, i64 1
  %485 = getelementptr inbounds [6 x i32], ptr %484, i64 0, i64 3
  store ptr %485, ptr %482, align 8, !tbaa !46
  %486 = getelementptr inbounds ptr, ptr %73, i64 7
  store ptr null, ptr %486, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %74) #5
  %487 = load ptr, ptr %52, align 8, !tbaa !46
  %488 = load i32, ptr %487, align 4, !tbaa !9
  %489 = icmp ne i32 %488, 0
  br i1 %489, label %551, label %490

490:                                              ; preds = %467
  %491 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 16), align 4
  %492 = shl i64 %491, 34
  %493 = ashr i64 %492, 34
  %494 = trunc i64 %493 to i32
  %495 = icmp ne i32 %494, 0
  br i1 %495, label %496, label %546

496:                                              ; preds = %490
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %75, ptr align 4 @g_92, i64 4, i1 true), !tbaa.struct !45
  %497 = call zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext 2, i32 noundef 4)
  %498 = load volatile i16, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 24), align 4
  %499 = zext i16 %498 to i32
  %500 = load i32, ptr %11, align 4, !tbaa !9
  %501 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 1
  %502 = getelementptr inbounds [5 x [6 x i32]], ptr %501, i64 0, i64 3
  %503 = getelementptr inbounds [6 x i32], ptr %502, i64 0, i64 0
  %504 = load i32, ptr %503, align 8, !tbaa !9
  %505 = load i32, ptr %11, align 4, !tbaa !9
  %506 = icmp eq i32 %504, %505
  %507 = zext i1 %506 to i32
  %508 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 3
  %509 = getelementptr inbounds [5 x [6 x i32]], ptr %508, i64 0, i64 0
  %510 = getelementptr inbounds [6 x i32], ptr %509, i64 0, i64 2
  %511 = load i32, ptr %510, align 8, !tbaa !9
  %512 = icmp eq i32 %507, %511
  %513 = zext i1 %512 to i32
  %514 = trunc i32 %513 to i16
  %515 = load i32, ptr %11, align 4, !tbaa !9
  %516 = trunc i32 %515 to i16
  %517 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %514, i16 noundef signext %516)
  %518 = sext i16 %517 to i32
  %519 = load i8, ptr @g_15, align 8, !tbaa !16
  %520 = zext i8 %519 to i32
  %521 = icmp eq i32 %518, %520
  %522 = zext i1 %521 to i32
  %523 = icmp ne i32 %500, %522
  %524 = zext i1 %523 to i32
  %525 = sext i32 %524 to i64
  %526 = load i64, ptr @g_24, align 8, !tbaa !17
  %527 = icmp ule i64 %525, %526
  %528 = zext i1 %527 to i32
  %529 = load i32, ptr %11, align 4, !tbaa !9
  %530 = icmp sgt i32 %528, %529
  %531 = zext i1 %530 to i32
  %532 = load i32, ptr %71, align 4, !tbaa !9
  %533 = and i32 %532, %531
  store i32 %533, ptr %71, align 4, !tbaa !9
  %534 = load i32, ptr %11, align 4, !tbaa !9
  %535 = icmp slt i32 %533, %534
  %536 = zext i1 %535 to i32
  %537 = trunc i32 %536 to i16
  %538 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %537, i16 noundef zeroext -1)
  %539 = zext i16 %538 to i32
  %540 = icmp sge i32 %499, %539
  %541 = zext i1 %540 to i32
  %542 = trunc i32 %541 to i16
  %543 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %497, i16 noundef zeroext %542)
  %544 = zext i16 %543 to i32
  %545 = icmp ne i32 %544, 0
  br label %546

546:                                              ; preds = %496, %490
  %547 = phi i1 [ false, %490 ], [ %545, %496 ]
  %548 = zext i1 %547 to i32
  %549 = load i32, ptr %11, align 4, !tbaa !9
  %550 = icmp sle i32 %548, %549
  br label %551

551:                                              ; preds = %546, %467
  %552 = phi i1 [ true, %467 ], [ %550, %546 ]
  %553 = zext i1 %552 to i32
  %554 = load i32, ptr %72, align 4, !tbaa !9
  %555 = icmp slt i32 %553, %554
  %556 = zext i1 %555 to i32
  %557 = trunc i32 %556 to i16
  %558 = load i8, ptr @g_73, align 8, !tbaa !16
  %559 = zext i8 %558 to i32
  %560 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %557, i32 noundef %559)
  %561 = sext i16 %560 to i32
  %562 = load i32, ptr %11, align 4, !tbaa !9
  %563 = icmp sle i32 %561, %562
  %564 = zext i1 %563 to i32
  %565 = load i32, ptr @g_32, align 4, !tbaa !9
  %566 = xor i32 %564, %565
  %567 = zext i32 %566 to i64
  %568 = xor i64 1, %567
  %569 = load i32, ptr %72, align 4, !tbaa !9
  %570 = sext i32 %569 to i64
  %571 = xor i64 %568, %570
  %572 = load i32, ptr %72, align 4, !tbaa !9
  %573 = sext i32 %572 to i64
  %574 = icmp slt i64 %571, %573
  %575 = zext i1 %574 to i32
  %576 = load i32, ptr %51, align 4, !tbaa !9
  %577 = xor i32 %576, %575
  store i32 %577, ptr %51, align 4, !tbaa !9
  %578 = load i32, ptr @g_32, align 4, !tbaa !9
  %579 = icmp ule i32 %577, %578
  %580 = zext i1 %579 to i32
  %581 = load ptr, ptr %65, align 8, !tbaa !46
  store i32 %580, ptr %581, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %74) #5
  call void @llvm.lifetime.end.p0(ptr %73) #5
  call void @llvm.lifetime.end.p0(ptr %72) #5
  call void @llvm.lifetime.end.p0(ptr %71) #5
  br label %582

582:                                              ; preds = %551
  %583 = load i32, ptr @g_18, align 4, !tbaa !9
  %584 = add nsw i32 %583, 1
  store i32 %584, ptr @g_18, align 4, !tbaa !9
  br label %464, !llvm.loop !66

585:                                              ; preds = %464
  br label %586

586:                                              ; preds = %585
  %587 = load i64, ptr @g_26, align 8, !tbaa !17
  %588 = add i64 %587, 1
  store i64 %588, ptr @g_26, align 8, !tbaa !17
  br label %418, !llvm.loop !67

589:                                              ; preds = %455, %418
  call void @llvm.lifetime.end.p0(ptr %67) #5
  call void @llvm.lifetime.end.p0(ptr %66) #5
  call void @llvm.lifetime.end.p0(ptr %65) #5
  br label %593

590:                                              ; preds = %347
  call void @llvm.lifetime.start.p0(ptr %76) #5
  store ptr %38, ptr %76, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %77) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 24), ptr %77, align 8, !tbaa !48
  %591 = load ptr, ptr %76, align 8, !tbaa !46
  %592 = load ptr, ptr %77, align 8, !tbaa !48
  store ptr %591, ptr %592, align 8, !tbaa !46
  call void @llvm.lifetime.end.p0(ptr %77) #5
  call void @llvm.lifetime.end.p0(ptr %76) #5
  br label %593

593:                                              ; preds = %590, %589
  %594 = load i32, ptr @g_75, align 4, !tbaa !9
  %595 = icmp ne i32 %594, 0
  br i1 %595, label %596, label %597

596:                                              ; preds = %593
  br label %598

597:                                              ; preds = %593
  br label %598

598:                                              ; preds = %597, %596
  %599 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 8), align 4
  %600 = and i64 %599, 2147483647
  %601 = trunc i64 %600 to i32
  %602 = zext i32 %601 to i64
  %603 = call i64 @safe_add_func_int64_t_s_s(i64 noundef %602, i64 noundef 2390049802318171758)
  %604 = icmp ne i64 %603, 0
  br i1 %604, label %605, label %994

605:                                              ; preds = %598
  call void @llvm.lifetime.start.p0(ptr %78) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %78, ptr align 16 @__const.func_8.l_113, i64 24, i1 false)
  call void @llvm.lifetime.start.p0(ptr %79) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_162, i64 28), ptr %79, align 8, !tbaa !57
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %6, ptr align 2 @__const.func_8.l_198, i64 2, i1 false)
  call void @llvm.lifetime.start.p0(ptr %80) #5
  store i8 0, ptr @g_15, align 8, !tbaa !16
  br label %606

606:                                              ; preds = %984, %605
  %607 = load i8, ptr @g_15, align 8, !tbaa !16
  %608 = zext i8 %607 to i32
  %609 = icmp sle i32 %608, 1
  br i1 %609, label %610, label %989

610:                                              ; preds = %606
  call void @llvm.lifetime.start.p0(ptr %81) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %81, ptr align 16 @__const.func_8.l_111, i64 48, i1 false)
  call void @llvm.lifetime.start.p0(ptr %82) #5
  store i32 0, ptr %82, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %83) #5
  store ptr null, ptr %83, align 8, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %84) #5
  call void @llvm.lifetime.start.p0(ptr %85) #5
  store i32 0, ptr %85, align 4, !tbaa !9
  br label %611

611:                                              ; preds = %618, %610
  %612 = load i32, ptr %85, align 4, !tbaa !9
  %613 = icmp slt i32 %612, 4
  br i1 %613, label %614, label %621

614:                                              ; preds = %611
  %615 = load i32, ptr %85, align 4, !tbaa !9
  %616 = sext i32 %615 to i64
  %617 = getelementptr inbounds [4 x i32], ptr %84, i64 0, i64 %616
  store i32 -627402126, ptr %617, align 4, !tbaa !9
  br label %618

618:                                              ; preds = %614
  %619 = load i32, ptr %85, align 4, !tbaa !9
  %620 = add nsw i32 %619, 1
  store i32 %620, ptr %85, align 4, !tbaa !9
  br label %611, !llvm.loop !68

621:                                              ; preds = %611
  %622 = load i32, ptr %11, align 4, !tbaa !9
  %623 = load i8, ptr @g_73, align 8, !tbaa !16
  %624 = zext i8 %623 to i64
  %625 = and i64 %624, 252
  %626 = trunc i64 %625 to i8
  store i8 %626, ptr @g_73, align 8, !tbaa !16
  %627 = zext i8 %626 to i32
  store i32 %627, ptr %82, align 4, !tbaa !9
  %628 = xor i32 %622, %627
  %629 = getelementptr inbounds [6 x i32], ptr %78, i64 0, i64 3
  %630 = load i32, ptr %629, align 4, !tbaa !9
  %631 = icmp ne i32 %630, 0
  %632 = zext i1 %631 to i32
  %633 = icmp eq i32 %628, %632
  %634 = zext i1 %633 to i32
  %635 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 8), align 4
  %636 = and i64 %635, 2147483647
  %637 = trunc i64 %636 to i32
  %638 = load i8, ptr @g_73, align 8, !tbaa !16
  %639 = zext i8 %638 to i32
  %640 = or i32 %637, %639
  %641 = trunc i32 %640 to i16
  store i16 %641, ptr %20, align 2, !tbaa !27
  %642 = call zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext %641, i16 noundef zeroext -4)
  %643 = zext i16 %642 to i64
  %644 = or i64 4024815369005546034, %643
  %645 = icmp ne i64 %644, 0
  br i1 %645, label %646, label %765

646:                                              ; preds = %621
  call void @llvm.lifetime.start.p0(ptr %86) #5
  store ptr null, ptr %86, align 8, !tbaa !48
  %647 = getelementptr inbounds ptr, ptr %86, i64 1
  store ptr @g_82, ptr %647, align 8, !tbaa !48
  %648 = getelementptr inbounds ptr, ptr %86, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 24), ptr %648, align 8, !tbaa !48
  %649 = getelementptr inbounds ptr, ptr %86, i64 3
  store ptr null, ptr %649, align 8, !tbaa !48
  %650 = getelementptr inbounds ptr, ptr %86, i64 4
  store ptr @g_82, ptr %650, align 8, !tbaa !48
  %651 = getelementptr inbounds ptr, ptr %86, i64 5
  store ptr %52, ptr %651, align 8, !tbaa !48
  %652 = getelementptr inbounds [6 x ptr], ptr %86, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 24), ptr %652, align 8, !tbaa !48
  %653 = getelementptr inbounds ptr, ptr %652, i64 1
  store ptr %52, ptr %653, align 8, !tbaa !48
  %654 = getelementptr inbounds ptr, ptr %652, i64 2
  store ptr %52, ptr %654, align 8, !tbaa !48
  %655 = getelementptr inbounds ptr, ptr %652, i64 3
  store ptr null, ptr %655, align 8, !tbaa !48
  %656 = getelementptr inbounds ptr, ptr %652, i64 4
  store ptr @g_82, ptr %656, align 8, !tbaa !48
  %657 = getelementptr inbounds ptr, ptr %652, i64 5
  store ptr null, ptr %657, align 8, !tbaa !48
  %658 = getelementptr inbounds [6 x ptr], ptr %86, i64 2
  store ptr %52, ptr %658, align 8, !tbaa !48
  %659 = getelementptr inbounds ptr, ptr %658, i64 1
  store ptr @g_82, ptr %659, align 8, !tbaa !48
  %660 = getelementptr inbounds ptr, ptr %658, i64 2
  store ptr %52, ptr %660, align 8, !tbaa !48
  %661 = getelementptr inbounds ptr, ptr %658, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 16), ptr %661, align 8, !tbaa !48
  %662 = getelementptr inbounds ptr, ptr %658, i64 4
  store ptr %52, ptr %662, align 8, !tbaa !48
  %663 = getelementptr inbounds ptr, ptr %658, i64 5
  store ptr %52, ptr %663, align 8, !tbaa !48
  %664 = getelementptr inbounds [3 x [6 x ptr]], ptr %86, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 24), ptr %664, align 8, !tbaa !48
  %665 = getelementptr inbounds ptr, ptr %664, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 16), ptr %665, align 8, !tbaa !48
  %666 = getelementptr inbounds ptr, ptr %664, i64 2
  store ptr @g_82, ptr %666, align 8, !tbaa !48
  %667 = getelementptr inbounds ptr, ptr %664, i64 3
  store ptr %52, ptr %667, align 8, !tbaa !48
  %668 = getelementptr inbounds ptr, ptr %664, i64 4
  store ptr null, ptr %668, align 8, !tbaa !48
  %669 = getelementptr inbounds ptr, ptr %664, i64 5
  store ptr %52, ptr %669, align 8, !tbaa !48
  %670 = getelementptr inbounds [6 x ptr], ptr %664, i64 1
  store ptr null, ptr %670, align 8, !tbaa !48
  %671 = getelementptr inbounds ptr, ptr %670, i64 1
  store ptr null, ptr %671, align 8, !tbaa !48
  %672 = getelementptr inbounds ptr, ptr %670, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 16), ptr %672, align 8, !tbaa !48
  %673 = getelementptr inbounds ptr, ptr %670, i64 3
  store ptr %52, ptr %673, align 8, !tbaa !48
  %674 = getelementptr inbounds ptr, ptr %670, i64 4
  store ptr %52, ptr %674, align 8, !tbaa !48
  %675 = getelementptr inbounds ptr, ptr %670, i64 5
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 16), ptr %675, align 8, !tbaa !48
  %676 = getelementptr inbounds [6 x ptr], ptr %664, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 24), ptr %676, align 8, !tbaa !48
  %677 = getelementptr inbounds ptr, ptr %676, i64 1
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 24), ptr %677, align 8, !tbaa !48
  %678 = getelementptr inbounds ptr, ptr %676, i64 2
  store ptr @g_82, ptr %678, align 8, !tbaa !48
  %679 = getelementptr inbounds ptr, ptr %676, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 16), ptr %679, align 8, !tbaa !48
  %680 = getelementptr inbounds ptr, ptr %676, i64 4
  store ptr @g_82, ptr %680, align 8, !tbaa !48
  %681 = getelementptr inbounds ptr, ptr %676, i64 5
  store ptr %52, ptr %681, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %87) #5
  %682 = getelementptr inbounds [2 x [3 x [6 x ptr]]], ptr %86, i64 0, i64 0
  %683 = getelementptr inbounds [3 x [6 x ptr]], ptr %682, i64 0, i64 0
  %684 = getelementptr inbounds [6 x ptr], ptr %683, i64 0, i64 3
  store ptr %684, ptr %87, align 8, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %88) #5
  call void @llvm.lifetime.start.p0(ptr %89) #5
  call void @llvm.lifetime.start.p0(ptr %90) #5
  %685 = load i64, ptr %18, align 8, !tbaa !17
  %686 = load i32, ptr %11, align 4, !tbaa !9
  %687 = load i32, ptr %11, align 4, !tbaa !9
  %688 = icmp ne i32 %686, %687
  %689 = zext i1 %688 to i32
  %690 = sext i32 %689 to i64
  %691 = icmp ugt i64 %685, %690
  %692 = zext i1 %691 to i32
  %693 = load volatile i8, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 4), align 4, !tbaa !21
  %694 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %693, i8 noundef signext -47)
  %695 = load i32, ptr %11, align 4, !tbaa !9
  %696 = sext i32 %695 to i64
  %697 = call signext i8 @safe_lshift_func_int8_t_s_u(i8 noundef signext 97, i32 noundef 2)
  %698 = sext i8 %697 to i64
  %699 = load i32, ptr %11, align 4, !tbaa !9
  %700 = sext i32 %699 to i64
  %701 = load i64, ptr @g_24, align 8, !tbaa !17
  %702 = or i64 %700, %701
  %703 = trunc i64 %702 to i16
  %704 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %703, i16 noundef zeroext 14727)
  %705 = load ptr, ptr %87, align 8, !tbaa !60
  store ptr null, ptr %705, align 8, !tbaa !48
  br i1 false, label %706, label %709

706:                                              ; preds = %646
  %707 = load i32, ptr %11, align 4, !tbaa !9
  %708 = icmp ne i32 %707, 0
  br label %709

709:                                              ; preds = %706, %646
  %710 = phi i1 [ false, %646 ], [ %708, %706 ]
  %711 = zext i1 %710 to i32
  %712 = load i32, ptr %11, align 4, !tbaa !9
  %713 = and i32 %711, %712
  %714 = trunc i32 %713 to i16
  %715 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %714, i16 noundef signext 2)
  %716 = sext i16 %715 to i32
  %717 = icmp ne i32 %716, 0
  br i1 %717, label %721, label %718

718:                                              ; preds = %709
  %719 = load i32, ptr %11, align 4, !tbaa !9
  %720 = icmp ne i32 %719, 0
  br label %721

721:                                              ; preds = %718, %709
  %722 = phi i1 [ true, %709 ], [ %720, %718 ]
  %723 = zext i1 %722 to i32
  %724 = trunc i32 %723 to i16
  %725 = load i64, ptr %18, align 8, !tbaa !17
  %726 = trunc i64 %725 to i32
  %727 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %724, i32 noundef %726)
  %728 = sext i16 %727 to i64
  %729 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %728, i64 noundef 0)
  %730 = icmp sge i64 %698, %729
  %731 = zext i1 %730 to i32
  %732 = load i32, ptr @g_18, align 4, !tbaa !9
  %733 = icmp sgt i32 %731, %732
  %734 = zext i1 %733 to i32
  %735 = load ptr, ptr %52, align 8, !tbaa !46
  %736 = load i32, ptr %735, align 4, !tbaa !9
  %737 = trunc i32 %736 to i8
  store i8 %737, ptr getelementptr inbounds nuw (i8, ptr @g_141, i64 4), align 1, !tbaa !16
  %738 = sext i8 %737 to i16
  %739 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %738, i32 noundef 65535)
  %740 = sext i16 %739 to i64
  %741 = load i64, ptr @g_24, align 8, !tbaa !17
  %742 = icmp ule i64 %740, %741
  %743 = zext i1 %742 to i32
  %744 = sext i32 %743 to i64
  %745 = call i64 @safe_add_func_int64_t_s_s(i64 noundef %696, i64 noundef %744)
  %746 = icmp ne i64 %745, 0
  br i1 %746, label %750, label %747

747:                                              ; preds = %721
  %748 = load i32, ptr %11, align 4, !tbaa !9
  %749 = icmp ne i32 %748, 0
  br label %750

750:                                              ; preds = %747, %721
  %751 = phi i1 [ true, %721 ], [ %749, %747 ]
  %752 = zext i1 %751 to i32
  %753 = load i32, ptr %11, align 4, !tbaa !9
  %754 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %694, i32 noundef %753)
  %755 = load i32, ptr %82, align 4, !tbaa !9
  %756 = call signext i8 @safe_rshift_func_int8_t_s_u(i8 noundef signext %754, i32 noundef %755)
  %757 = sext i8 %756 to i32
  %758 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %757, i32 noundef 373913737)
  %759 = zext i32 %758 to i64
  %760 = icmp ne i64 4294967287, %759
  %761 = zext i1 %760 to i32
  %762 = load i32, ptr %11, align 4, !tbaa !9
  %763 = call i32 @safe_add_func_uint32_t_u_u(i32 noundef %761, i32 noundef %762)
  %764 = load ptr, ptr %52, align 8, !tbaa !46
  store i32 %763, ptr %764, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %90) #5
  call void @llvm.lifetime.end.p0(ptr %89) #5
  call void @llvm.lifetime.end.p0(ptr %88) #5
  call void @llvm.lifetime.end.p0(ptr %87) #5
  call void @llvm.lifetime.end.p0(ptr %86) #5
  br label %844

765:                                              ; preds = %621
  call void @llvm.lifetime.start.p0(ptr %91) #5
  store ptr null, ptr %91, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %92) #5
  store ptr null, ptr %92, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %93) #5
  store ptr %20, ptr %93, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %94) #5
  %766 = getelementptr inbounds [2 x ptr], ptr %21, i64 0, i64 0
  store ptr %766, ptr %94, align 8, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %95) #5
  %767 = getelementptr inbounds [6 x i32], ptr %78, i64 0, i64 2
  store ptr %767, ptr %95, align 8, !tbaa !46
  %768 = load i32, ptr @g_75, align 4, !tbaa !9
  %769 = load i32, ptr %11, align 4, !tbaa !9
  %770 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 1
  %771 = getelementptr inbounds [5 x [6 x i32]], ptr %770, i64 0, i64 3
  %772 = getelementptr inbounds [6 x i32], ptr %771, i64 0, i64 0
  %773 = load i32, ptr %772, align 8, !tbaa !9
  %774 = load volatile i16, ptr @g_92, align 4, !tbaa !16
  %775 = sext i16 %774 to i32
  %776 = load ptr, ptr %91, align 8, !tbaa !48
  %777 = icmp ne ptr null, %776
  %778 = zext i1 %777 to i32
  %779 = icmp slt i32 %775, %778
  %780 = zext i1 %779 to i32
  %781 = icmp eq i32 1, %780
  %782 = zext i1 %781 to i32
  %783 = trunc i32 %782 to i8
  %784 = load i32, ptr %82, align 4, !tbaa !9
  %785 = call signext i8 @safe_rshift_func_int8_t_s_s(i8 noundef signext %783, i32 noundef %784)
  %786 = sext i8 %785 to i32
  %787 = icmp ne i32 %786, 0
  br i1 %787, label %788, label %791

788:                                              ; preds = %765
  %789 = load i32, ptr %11, align 4, !tbaa !9
  %790 = icmp ne i32 %789, 0
  br label %791

791:                                              ; preds = %788, %765
  %792 = phi i1 [ false, %765 ], [ %790, %788 ]
  %793 = zext i1 %792 to i32
  %794 = call i32 @safe_unary_minus_func_int32_t_s(i32 noundef %793)
  %795 = trunc i32 %794 to i16
  %796 = load ptr, ptr %93, align 8, !tbaa !50
  store i16 %795, ptr %796, align 2, !tbaa !27
  %797 = load i64, ptr %18, align 8, !tbaa !17
  %798 = trunc i64 %797 to i16
  %799 = call zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %795, i16 noundef zeroext %798)
  %800 = zext i16 %799 to i64
  %801 = icmp uge i64 %800, 0
  %802 = zext i1 %801 to i32
  %803 = load i16, ptr %55, align 2, !tbaa !27
  %804 = sext i16 %803 to i32
  %805 = and i32 %804, %802
  %806 = trunc i32 %805 to i16
  store i16 %806, ptr %55, align 2, !tbaa !27
  %807 = sext i16 %806 to i32
  %808 = icmp ne i32 %807, 0
  br i1 %808, label %809, label %812

809:                                              ; preds = %791
  %810 = load i32, ptr %11, align 4, !tbaa !9
  %811 = icmp ne i32 %810, 0
  br label %812

812:                                              ; preds = %809, %791
  %813 = phi i1 [ false, %791 ], [ %811, %809 ]
  %814 = zext i1 %813 to i32
  %815 = sext i32 %814 to i64
  %816 = load i32, ptr %82, align 4, !tbaa !9
  %817 = sext i32 %816 to i64
  %818 = call i64 @safe_add_func_int64_t_s_s(i64 noundef %815, i64 noundef %817)
  %819 = load i32, ptr %11, align 4, !tbaa !9
  %820 = icmp sgt i32 %768, %819
  %821 = zext i1 %820 to i32
  %822 = getelementptr inbounds [6 x i32], ptr %78, i64 0, i64 3
  %823 = load i32, ptr %822, align 4, !tbaa !9
  %824 = icmp sle i32 %821, %823
  %825 = zext i1 %824 to i32
  %826 = load ptr, ptr %52, align 8, !tbaa !46
  store i32 %825, ptr %826, align 4, !tbaa !9
  %827 = load i64, ptr %18, align 8, !tbaa !17
  %828 = icmp ne i64 %827, 0
  br i1 %828, label %829, label %830

829:                                              ; preds = %812
  store i32 21, ptr %96, align 4
  br label %841

830:                                              ; preds = %812
  %831 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 8), align 4
  %832 = and i64 %831, 2147483647
  %833 = trunc i64 %832 to i32
  %834 = icmp sgt i32 1, %833
  %835 = zext i1 %834 to i32
  %836 = getelementptr inbounds [2 x ptr], ptr %21, i64 0, i64 0
  %837 = load ptr, ptr %836, align 16, !tbaa !57
  %838 = load ptr, ptr %94, align 8, !tbaa !69
  store ptr %837, ptr %838, align 8, !tbaa !57
  %839 = load ptr, ptr %95, align 8, !tbaa !46
  %840 = load volatile ptr, ptr @g_156, align 8, !tbaa !48
  store ptr %839, ptr %840, align 8, !tbaa !46
  store i32 0, ptr %96, align 4
  br label %841

841:                                              ; preds = %830, %829
  call void @llvm.lifetime.end.p0(ptr %95) #5
  call void @llvm.lifetime.end.p0(ptr %94) #5
  call void @llvm.lifetime.end.p0(ptr %93) #5
  call void @llvm.lifetime.end.p0(ptr %92) #5
  call void @llvm.lifetime.end.p0(ptr %91) #5
  %842 = load i32, ptr %96, align 4
  switch i32 %842, label %981 [
    i32 0, label %843
  ]

843:                                              ; preds = %841
  br label %844

844:                                              ; preds = %843, %750
  store i32 4, ptr %11, align 4, !tbaa !9
  br label %845

845:                                              ; preds = %876, %844
  %846 = load i32, ptr %11, align 4, !tbaa !9
  %847 = icmp sge i32 %846, 0
  br i1 %847, label %848, label %879

848:                                              ; preds = %845
  call void @llvm.lifetime.start.p0(ptr %97) #5
  %849 = getelementptr inbounds [2 x ptr], ptr %21, i64 0, i64 0
  store ptr %849, ptr %97, align 8, !tbaa !69
  call void @llvm.lifetime.start.p0(ptr %98) #5
  store i32 1903848764, ptr %98, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %99) #5
  store ptr %83, ptr %99, align 8, !tbaa !40
  %850 = load ptr, ptr @g_161, align 8, !tbaa !57
  %851 = load ptr, ptr %97, align 8, !tbaa !69
  store ptr %850, ptr %851, align 8, !tbaa !57
  %852 = load ptr, ptr %79, align 8, !tbaa !57
  %853 = icmp ne ptr %850, %852
  %854 = zext i1 %853 to i32
  %855 = sext i32 %854 to i64
  %856 = call i64 @safe_mod_func_int64_t_s_s(i64 noundef %855, i64 noundef 5840796871835389881)
  %857 = trunc i64 %856 to i16
  %858 = load i32, ptr %98, align 4, !tbaa !9
  %859 = load i32, ptr %11, align 4, !tbaa !9
  %860 = icmp slt i32 %858, %859
  %861 = zext i1 %860 to i32
  %862 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %857, i32 noundef %861)
  %863 = sext i16 %862 to i32
  %864 = getelementptr inbounds [6 x i32], ptr %78, i64 0, i64 3
  store i32 %863, ptr %864, align 4, !tbaa !9
  %865 = load i64, ptr %40, align 8, !tbaa !17
  %866 = icmp ne i64 %865, 0
  br i1 %866, label %867, label %868

867:                                              ; preds = %848
  store i32 29, ptr %96, align 4
  br label %873

868:                                              ; preds = %848
  %869 = load ptr, ptr %97, align 8, !tbaa !69
  store ptr null, ptr %869, align 8, !tbaa !57
  %870 = load i32, ptr %11, align 4, !tbaa !9
  %871 = load ptr, ptr %83, align 8, !tbaa !38
  %872 = load ptr, ptr %99, align 8, !tbaa !40
  store ptr %871, ptr %872, align 8, !tbaa !38
  store ptr %871, ptr @g_169, align 8, !tbaa !38
  store ptr %871, ptr @g_170, align 8, !tbaa !38
  store i32 0, ptr %96, align 4
  br label %873

873:                                              ; preds = %868, %867
  call void @llvm.lifetime.end.p0(ptr %99) #5
  call void @llvm.lifetime.end.p0(ptr %98) #5
  call void @llvm.lifetime.end.p0(ptr %97) #5
  %874 = load i32, ptr %96, align 4
  switch i32 %874, label %1904 [
    i32 0, label %875
    i32 29, label %876
  ]

875:                                              ; preds = %873
  br label %876

876:                                              ; preds = %875, %873
  %877 = load i32, ptr %11, align 4, !tbaa !9
  %878 = sub nsw i32 %877, 1
  store i32 %878, ptr %11, align 4, !tbaa !9
  br label %845, !llvm.loop !71

879:                                              ; preds = %845
  %880 = load i8, ptr %37, align 1, !tbaa !16
  %881 = icmp ne i8 %880, 0
  br i1 %881, label %882, label %883

882:                                              ; preds = %879
  store i32 23, ptr %96, align 4
  br label %981

883:                                              ; preds = %879
  store i64 0, ptr @g_24, align 8, !tbaa !17
  br label %884

884:                                              ; preds = %977, %883
  %885 = load i64, ptr @g_24, align 8, !tbaa !17
  %886 = icmp ule i64 %885, 4
  br i1 %886, label %887, label %980

887:                                              ; preds = %884
  call void @llvm.lifetime.start.p0(ptr %100) #5
  call void @llvm.lifetime.start.p0(ptr %101) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %101, ptr align 16 @__const.func_8.l_173, i64 16, i1 false)
  call void @llvm.lifetime.start.p0(ptr %102) #5
  store i16 -1, ptr %102, align 2, !tbaa !27
  call void @llvm.lifetime.start.p0(ptr %103) #5
  store i32 0, ptr %103, align 4, !tbaa !9
  br label %888

888:                                              ; preds = %895, %887
  %889 = load i32, ptr %103, align 4, !tbaa !9
  %890 = icmp slt i32 %889, 3
  br i1 %890, label %891, label %898

891:                                              ; preds = %888
  %892 = load i32, ptr %103, align 4, !tbaa !9
  %893 = sext i32 %892 to i64
  %894 = getelementptr inbounds [3 x ptr], ptr %100, i64 0, i64 %893
  store ptr %82, ptr %894, align 8, !tbaa !46
  br label %895

895:                                              ; preds = %891
  %896 = load i32, ptr %103, align 4, !tbaa !9
  %897 = add nsw i32 %896, 1
  store i32 %897, ptr %103, align 4, !tbaa !9
  br label %888, !llvm.loop !72

898:                                              ; preds = %888
  %899 = load i32, ptr %11, align 4, !tbaa !9
  %900 = load ptr, ptr %52, align 8, !tbaa !46
  store i32 %899, ptr %900, align 4, !tbaa !9
  %901 = getelementptr inbounds [4 x i32], ptr %101, i64 0, i64 0
  %902 = load i32, ptr %901, align 16, !tbaa !9
  %903 = add i32 %902, -1
  store i32 %903, ptr %901, align 16, !tbaa !9
  %904 = load volatile i32, ptr @g_92, align 4, !tbaa !16
  %905 = call signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext -1, i8 noundef signext 75)
  %906 = sext i8 %905 to i32
  %907 = load i32, ptr %11, align 4, !tbaa !9
  %908 = getelementptr inbounds [2 x ptr], ptr %21, i64 0, i64 0
  %909 = load ptr, ptr %908, align 16, !tbaa !57
  %910 = icmp ne ptr %909, null
  %911 = zext i1 %910 to i32
  %912 = trunc i32 %911 to i16
  %913 = call signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %912, i32 noundef 13)
  %914 = sext i16 %913 to i32
  %915 = icmp ne i32 %914, 0
  br i1 %915, label %916, label %932

916:                                              ; preds = %898
  %917 = load i32, ptr %11, align 4, !tbaa !9
  %918 = icmp ne i32 %917, 0
  br i1 %918, label %927, label %919

919:                                              ; preds = %916
  %920 = getelementptr inbounds [4 x i32], ptr %84, i64 0, i64 0
  %921 = load i32, ptr %920, align 16, !tbaa !9
  %922 = load i32, ptr %82, align 4, !tbaa !9
  %923 = icmp sle i32 %921, %922
  %924 = zext i1 %923 to i32
  %925 = call i32 @safe_div_func_int32_t_s_s(i32 noundef %924, i32 noundef 2)
  %926 = icmp ne i32 %925, 0
  br label %927

927:                                              ; preds = %919, %916
  %928 = phi i1 [ true, %916 ], [ %926, %919 ]
  %929 = zext i1 %928 to i32
  %930 = load i32, ptr %11, align 4, !tbaa !9
  %931 = icmp ne i32 %930, 0
  br label %932

932:                                              ; preds = %927, %898
  %933 = phi i1 [ false, %898 ], [ %931, %927 ]
  %934 = zext i1 %933 to i32
  %935 = call i32 @safe_div_func_int32_t_s_s(i32 noundef %907, i32 noundef %934)
  %936 = icmp slt i32 %906, %935
  %937 = zext i1 %936 to i32
  %938 = load ptr, ptr %52, align 8, !tbaa !46
  store i32 %937, ptr %938, align 4, !tbaa !9
  br i1 %936, label %939, label %942

939:                                              ; preds = %932
  %940 = load i32, ptr %11, align 4, !tbaa !9
  %941 = icmp ne i32 %940, 0
  br label %942

942:                                              ; preds = %939, %932
  %943 = phi i1 [ false, %932 ], [ %941, %939 ]
  %944 = zext i1 %943 to i32
  %945 = trunc i32 %944 to i8
  %946 = call zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext %945, i32 noundef 0)
  %947 = zext i8 %946 to i32
  %948 = and i32 %904, %947
  %949 = zext i32 %948 to i64
  %950 = icmp uge i64 %949, -5106866976211894278
  %951 = zext i1 %950 to i32
  %952 = trunc i32 %951 to i16
  %953 = load i16, ptr %102, align 2, !tbaa !27
  %954 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %952, i16 noundef zeroext %953)
  %955 = load i8, ptr @g_15, align 8, !tbaa !16
  %956 = load i64, ptr @g_26, align 8, !tbaa !17
  %957 = trunc i64 %956 to i8
  %958 = call zeroext i8 @safe_mod_func_uint8_t_u_u(i8 noundef zeroext %955, i8 noundef zeroext %957)
  %959 = zext i8 %958 to i32
  %960 = load i32, ptr %11, align 4, !tbaa !9
  %961 = and i32 %959, %960
  %962 = trunc i32 %961 to i8
  %963 = call zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %962, i32 noundef 1)
  %964 = load i32, ptr %11, align 4, !tbaa !9
  %965 = trunc i32 %964 to i16
  %966 = call zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %965, i32 noundef 12)
  %967 = trunc i16 %966 to i8
  %968 = load i64, ptr @g_24, align 8, !tbaa !17
  %969 = trunc i64 %968 to i8
  %970 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %967, i8 noundef signext %969)
  %971 = sext i8 %970 to i32
  %972 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 0
  %973 = getelementptr inbounds [5 x [6 x i32]], ptr %972, i64 0, i64 1
  %974 = getelementptr inbounds [6 x i32], ptr %973, i64 0, i64 1
  %975 = load i32, ptr %974, align 4, !tbaa !9
  %976 = and i32 %975, %971
  store i32 %976, ptr %974, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %103) #5
  call void @llvm.lifetime.end.p0(ptr %102) #5
  call void @llvm.lifetime.end.p0(ptr %101) #5
  call void @llvm.lifetime.end.p0(ptr %100) #5
  br label %977

977:                                              ; preds = %942
  %978 = load i64, ptr @g_24, align 8, !tbaa !17
  %979 = add i64 %978, 1
  store i64 %979, ptr @g_24, align 8, !tbaa !17
  br label %884, !llvm.loop !73

980:                                              ; preds = %884
  store i32 0, ptr %96, align 4
  br label %981

981:                                              ; preds = %980, %882, %841
  call void @llvm.lifetime.end.p0(ptr %85) #5
  call void @llvm.lifetime.end.p0(ptr %84) #5
  call void @llvm.lifetime.end.p0(ptr %83) #5
  call void @llvm.lifetime.end.p0(ptr %82) #5
  call void @llvm.lifetime.end.p0(ptr %81) #5
  %982 = load i32, ptr %96, align 4
  switch i32 %982, label %1904 [
    i32 0, label %983
    i32 21, label %989
    i32 23, label %984
  ]

983:                                              ; preds = %981
  br label %984

984:                                              ; preds = %983, %981
  %985 = load i8, ptr @g_15, align 8, !tbaa !16
  %986 = zext i8 %985 to i32
  %987 = add nsw i32 %986, 1
  %988 = trunc i32 %987 to i8
  store i8 %988, ptr @g_15, align 8, !tbaa !16
  br label %606, !llvm.loop !74

989:                                              ; preds = %981, %606
  %990 = load volatile ptr, ptr @g_156, align 8, !tbaa !48
  %991 = load ptr, ptr %990, align 8, !tbaa !46
  %992 = load i32, ptr %991, align 4, !tbaa !9
  %993 = load ptr, ptr %52, align 8, !tbaa !46
  store i32 %992, ptr %993, align 4, !tbaa !9
  store i32 1, ptr %96, align 4
  call void @llvm.lifetime.end.p0(ptr %80) #5
  call void @llvm.lifetime.end.p0(ptr %79) #5
  call void @llvm.lifetime.end.p0(ptr %78) #5
  br label %1211

994:                                              ; preds = %598
  call void @llvm.lifetime.start.p0(ptr %104) #5
  store i32 1, ptr %104, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %105) #5
  store i32 191668740, ptr %105, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %106) #5
  store i32 -53315635, ptr %106, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %107) #5
  store i32 2060245523, ptr %107, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %108) #5
  store i32 -1, ptr %108, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %109) #5
  store i32 1, ptr %109, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %110) #5
  store ptr null, ptr %110, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %111) #5
  store ptr %20, ptr %111, align 8, !tbaa !50
  store i32 0, ptr %11, align 4, !tbaa !9
  br label %995

995:                                              ; preds = %1032, %994
  %996 = load i32, ptr %11, align 4, !tbaa !9
  %997 = icmp sge i32 %996, -5
  br i1 %997, label %998, label %1035

998:                                              ; preds = %995
  call void @llvm.lifetime.start.p0(ptr %112) #5
  store ptr @g_201, ptr %112, align 8, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %113) #5
  %999 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 2
  %1000 = getelementptr inbounds [5 x [6 x i32]], ptr %999, i64 0, i64 4
  %1001 = getelementptr inbounds [6 x i32], ptr %1000, i64 0, i64 1
  store ptr %1001, ptr %113, align 8, !tbaa !46
  %1002 = getelementptr inbounds ptr, ptr %113, i64 1
  %1003 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 2
  %1004 = getelementptr inbounds [5 x [6 x i32]], ptr %1003, i64 0, i64 4
  %1005 = getelementptr inbounds [6 x i32], ptr %1004, i64 0, i64 1
  store ptr %1005, ptr %1002, align 8, !tbaa !46
  %1006 = getelementptr inbounds ptr, ptr %113, i64 2
  %1007 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 2
  %1008 = getelementptr inbounds [5 x [6 x i32]], ptr %1007, i64 0, i64 4
  %1009 = getelementptr inbounds [6 x i32], ptr %1008, i64 0, i64 1
  store ptr %1009, ptr %1006, align 8, !tbaa !46
  %1010 = getelementptr inbounds ptr, ptr %113, i64 3
  %1011 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 2
  %1012 = getelementptr inbounds [5 x [6 x i32]], ptr %1011, i64 0, i64 4
  %1013 = getelementptr inbounds [6 x i32], ptr %1012, i64 0, i64 1
  store ptr %1013, ptr %1010, align 8, !tbaa !46
  %1014 = getelementptr inbounds ptr, ptr %113, i64 4
  %1015 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 2
  %1016 = getelementptr inbounds [5 x [6 x i32]], ptr %1015, i64 0, i64 4
  %1017 = getelementptr inbounds [6 x i32], ptr %1016, i64 0, i64 1
  store ptr %1017, ptr %1014, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %114) #5
  %1018 = load ptr, ptr @g_201, align 8, !tbaa !42
  %1019 = load ptr, ptr %112, align 8, !tbaa !52
  store ptr %1018, ptr %1019, align 8, !tbaa !42
  %1020 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 0
  %1021 = getelementptr inbounds [5 x [6 x i32]], ptr %1020, i64 0, i64 3
  %1022 = getelementptr inbounds [6 x i32], ptr %1021, i64 0, i64 2
  %1023 = load i32, ptr %1022, align 8, !tbaa !9
  %1024 = icmp ne i32 %1023, 0
  br i1 %1024, label %1025, label %1026

1025:                                             ; preds = %998
  store i32 36, ptr %96, align 4
  br label %1029

1026:                                             ; preds = %998
  %1027 = load i16, ptr %42, align 2, !tbaa !27
  %1028 = add i16 %1027, 1
  store i16 %1028, ptr %42, align 2, !tbaa !27
  store i32 0, ptr %96, align 4
  br label %1029

1029:                                             ; preds = %1026, %1025
  call void @llvm.lifetime.end.p0(ptr %114) #5
  call void @llvm.lifetime.end.p0(ptr %113) #5
  call void @llvm.lifetime.end.p0(ptr %112) #5
  %1030 = load i32, ptr %96, align 4
  switch i32 %1030, label %1904 [
    i32 0, label %1031
    i32 36, label %1035
  ]

1031:                                             ; preds = %1029
  br label %1032

1032:                                             ; preds = %1031
  %1033 = load i32, ptr %11, align 4, !tbaa !9
  %1034 = add nsw i32 %1033, -1
  store i32 %1034, ptr %11, align 4, !tbaa !9
  br label %995, !llvm.loop !75

1035:                                             ; preds = %1029, %995
  %1036 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_162, i64 20), align 4, !tbaa !16
  %1037 = load ptr, ptr %52, align 8, !tbaa !46
  %1038 = load i32, ptr %1037, align 4, !tbaa !9
  %1039 = load i32, ptr %22, align 4, !tbaa !9
  %1040 = load i32, ptr %11, align 4, !tbaa !9
  %1041 = sext i32 %1040 to i64
  %1042 = load i32, ptr %11, align 4, !tbaa !9
  %1043 = sext i32 %1042 to i64
  %1044 = xor i64 200, %1043
  %1045 = icmp sgt i64 %1041, %1044
  %1046 = zext i1 %1045 to i32
  %1047 = load i32, ptr %11, align 4, !tbaa !9
  %1048 = icmp sge i32 %1046, %1047
  %1049 = zext i1 %1048 to i32
  %1050 = sext i32 %1049 to i64
  %1051 = load i32, ptr %11, align 4, !tbaa !9
  %1052 = icmp ne i32 %1051, 0
  br i1 %1052, label %1057, label %1053

1053:                                             ; preds = %1035
  %1054 = load i32, ptr %11, align 4, !tbaa !9
  %1055 = load i32, ptr @g_75, align 4, !tbaa !9
  %1056 = icmp ne i32 %1054, %1055
  br label %1057

1057:                                             ; preds = %1053, %1035
  %1058 = phi i1 [ true, %1035 ], [ %1056, %1053 ]
  %1059 = zext i1 %1058 to i32
  %1060 = icmp ne i64 %1050, 3
  br i1 %1060, label %1061, label %1065

1061:                                             ; preds = %1057
  %1062 = load volatile i8, ptr @g_92, align 4, !tbaa !16
  %1063 = zext i8 %1062 to i32
  %1064 = icmp ne i32 %1063, 0
  br label %1065

1065:                                             ; preds = %1061, %1057
  %1066 = phi i1 [ false, %1057 ], [ %1064, %1061 ]
  %1067 = zext i1 %1066 to i32
  %1068 = or i32 %1039, %1067
  %1069 = load i32, ptr %11, align 4, !tbaa !9
  %1070 = trunc i32 %1069 to i8
  %1071 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %1070, i8 noundef zeroext -9)
  %1072 = zext i8 %1071 to i32
  %1073 = load i32, ptr %109, align 4, !tbaa !9
  %1074 = xor i32 %1072, %1073
  %1075 = icmp ne i32 %1074, 0
  br i1 %1075, label %1080, label %1076

1076:                                             ; preds = %1065
  %1077 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_141, i64 17), align 1, !tbaa !16
  %1078 = sext i8 %1077 to i32
  %1079 = icmp ne i32 %1078, 0
  br label %1080

1080:                                             ; preds = %1076, %1065
  %1081 = phi i1 [ true, %1065 ], [ %1079, %1076 ]
  %1082 = zext i1 %1081 to i32
  %1083 = sext i32 %1082 to i64
  %1084 = load i64, ptr @g_26, align 8, !tbaa !17
  %1085 = call i64 @safe_div_func_int64_t_s_s(i64 noundef %1083, i64 noundef %1084)
  %1086 = trunc i64 %1085 to i8
  %1087 = load i32, ptr %11, align 4, !tbaa !9
  %1088 = trunc i32 %1087 to i8
  %1089 = call signext i8 @safe_add_func_int8_t_s_s(i8 noundef signext %1086, i8 noundef signext %1088)
  %1090 = sext i8 %1089 to i32
  %1091 = load ptr, ptr %52, align 8, !tbaa !46
  %1092 = load i32, ptr %1091, align 4, !tbaa !9
  %1093 = icmp slt i32 %1090, %1092
  %1094 = zext i1 %1093 to i32
  %1095 = trunc i32 %1094 to i16
  %1096 = load i32, ptr @g_32, align 4, !tbaa !9
  %1097 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %1095, i32 noundef %1096)
  %1098 = trunc i16 %1097 to i8
  %1099 = load i32, ptr %11, align 4, !tbaa !9
  %1100 = call signext i8 @safe_rshift_func_int8_t_s_s(i8 noundef signext %1098, i32 noundef %1099)
  %1101 = sext i8 %1100 to i16
  %1102 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_141, i64 4), align 1, !tbaa !16
  %1103 = sext i8 %1102 to i16
  %1104 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %1101, i16 noundef signext %1103)
  %1105 = load i32, ptr %11, align 4, !tbaa !9
  %1106 = load ptr, ptr %52, align 8, !tbaa !46
  %1107 = load i32, ptr %1106, align 4, !tbaa !9
  %1108 = and i32 %1105, %1107
  %1109 = icmp sge i32 %1038, %1108
  %1110 = zext i1 %1109 to i32
  %1111 = sext i32 %1110 to i64
  %1112 = load i32, ptr %38, align 4, !tbaa !9
  %1113 = sext i32 %1112 to i64
  %1114 = call i64 @safe_div_func_uint64_t_u_u(i64 noundef %1111, i64 noundef %1113)
  %1115 = trunc i64 %1114 to i16
  %1116 = load ptr, ptr %111, align 8, !tbaa !50
  store i16 %1115, ptr %1116, align 2, !tbaa !27
  %1117 = call signext i8 @safe_div_func_int8_t_s_s(i8 noundef signext -68, i8 noundef signext -1)
  %1118 = sext i8 %1117 to i32
  %1119 = trunc i32 %1118 to i16
  %1120 = load i8, ptr @g_73, align 8, !tbaa !16
  %1121 = zext i8 %1120 to i16
  %1122 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %1119, i16 noundef signext %1121)
  %1123 = sext i16 %1122 to i32
  %1124 = load i32, ptr %11, align 4, !tbaa !9
  %1125 = or i32 %1123, %1124
  %1126 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 4
  %1127 = getelementptr inbounds [5 x [6 x i32]], ptr %1126, i64 0, i64 2
  %1128 = getelementptr inbounds [6 x i32], ptr %1127, i64 0, i64 2
  %1129 = load i32, ptr %1128, align 8, !tbaa !9
  %1130 = xor i32 %1129, %1125
  store i32 %1130, ptr %1128, align 8, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %111) #5
  call void @llvm.lifetime.end.p0(ptr %110) #5
  call void @llvm.lifetime.end.p0(ptr %109) #5
  call void @llvm.lifetime.end.p0(ptr %108) #5
  call void @llvm.lifetime.end.p0(ptr %107) #5
  call void @llvm.lifetime.end.p0(ptr %106) #5
  call void @llvm.lifetime.end.p0(ptr %105) #5
  call void @llvm.lifetime.end.p0(ptr %104) #5
  br label %1131

1131:                                             ; preds = %1080
  %1132 = load i32, ptr %11, align 4, !tbaa !9
  %1133 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 1
  %1134 = getelementptr inbounds [5 x [6 x i32]], ptr %1133, i64 0, i64 3
  %1135 = getelementptr inbounds [6 x i32], ptr %1134, i64 0, i64 0
  %1136 = load i32, ptr %1135, align 8, !tbaa !9
  %1137 = trunc i32 %1136 to i8
  %1138 = load volatile i32, ptr @g_49, align 4, !tbaa !19
  %1139 = trunc i32 %1138 to i8
  %1140 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %1137, i8 noundef signext %1139)
  %1141 = sext i8 %1140 to i32
  %1142 = load ptr, ptr %62, align 8, !tbaa !60
  %1143 = icmp eq ptr null, %1142
  %1144 = zext i1 %1143 to i32
  %1145 = sext i32 %1144 to i64
  %1146 = load ptr, ptr %53, align 8, !tbaa !14
  %1147 = load i8, ptr %1146, align 1, !tbaa !16
  %1148 = add i8 %1147, -1
  store i8 %1148, ptr %1146, align 1, !tbaa !16
  %1149 = zext i8 %1147 to i64
  %1150 = icmp sge i64 142, %1149
  %1151 = zext i1 %1150 to i32
  %1152 = trunc i32 %1151 to i16
  %1153 = load i32, ptr %11, align 4, !tbaa !9
  %1154 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 16), align 4
  %1155 = lshr i64 %1154, 32
  %1156 = and i64 %1155, 255
  %1157 = trunc i64 %1156 to i32
  %1158 = call i32 @safe_sub_func_uint32_t_u_u(i32 noundef %1153, i32 noundef %1157)
  %1159 = load ptr, ptr %62, align 8, !tbaa !60
  %1160 = load ptr, ptr %1159, align 8, !tbaa !48
  %1161 = load ptr, ptr %1160, align 8, !tbaa !46
  %1162 = load i32, ptr %1161, align 4, !tbaa !9
  %1163 = trunc i32 %1162 to i16
  %1164 = call signext i16 @safe_sub_func_int16_t_s_s(i16 noundef signext %1152, i16 noundef signext %1163)
  %1165 = icmp ule i64 %1145, -699937628881314910
  %1166 = zext i1 %1165 to i32
  %1167 = trunc i32 %1166 to i16
  %1168 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_162, i64 20), align 4, !tbaa !16
  %1169 = zext i8 %1168 to i32
  %1170 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %1167, i32 noundef %1169)
  %1171 = sext i16 %1170 to i32
  %1172 = load ptr, ptr %16, align 8, !tbaa !46
  store i32 %1171, ptr %1172, align 4, !tbaa !9
  %1173 = load ptr, ptr %52, align 8, !tbaa !46
  %1174 = load i32, ptr %1173, align 4, !tbaa !9
  %1175 = icmp ne i32 %1171, %1174
  %1176 = zext i1 %1175 to i32
  %1177 = sext i32 %1176 to i64
  %1178 = or i64 %1177, 1
  %1179 = load i32, ptr %11, align 4, !tbaa !9
  %1180 = sext i32 %1179 to i64
  %1181 = icmp eq i64 %1178, %1180
  %1182 = zext i1 %1181 to i32
  %1183 = load i32, ptr %11, align 4, !tbaa !9
  %1184 = icmp sge i32 %1182, %1183
  %1185 = zext i1 %1184 to i32
  %1186 = or i32 %1141, %1185
  %1187 = trunc i32 %1186 to i8
  %1188 = load i64, ptr %40, align 8, !tbaa !17
  %1189 = trunc i64 %1188 to i32
  %1190 = call signext i8 @safe_lshift_func_int8_t_s_s(i8 noundef signext %1187, i32 noundef %1189)
  %1191 = load i64, ptr %40, align 8, !tbaa !17
  %1192 = icmp sgt i64 5385899042420585505, %1191
  %1193 = zext i1 %1192 to i32
  %1194 = trunc i32 %1193 to i8
  %1195 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_141, i64 7), align 1, !tbaa !16
  %1196 = call zeroext i8 @safe_sub_func_uint8_t_u_u(i8 noundef zeroext %1194, i8 noundef zeroext %1195)
  %1197 = zext i8 %1196 to i32
  %1198 = load ptr, ptr %52, align 8, !tbaa !46
  %1199 = load i32, ptr %1198, align 4, !tbaa !9
  %1200 = icmp sgt i32 %1197, %1199
  %1201 = zext i1 %1200 to i32
  %1202 = load i32, ptr %11, align 4, !tbaa !9
  %1203 = icmp eq i32 %1201, %1202
  %1204 = zext i1 %1203 to i32
  %1205 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_141, i64 16), align 1, !tbaa !16
  %1206 = sext i8 %1205 to i32
  %1207 = icmp sge i32 %1132, %1206
  %1208 = zext i1 %1207 to i32
  %1209 = load ptr, ptr %61, align 8, !tbaa !48
  %1210 = load ptr, ptr %1209, align 8, !tbaa !46
  store i32 %1208, ptr %1210, align 4, !tbaa !9
  store i32 0, ptr %96, align 4
  br label %1211

1211:                                             ; preds = %1131, %989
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
  %1212 = load i32, ptr %96, align 4
  switch i32 %1212, label %1276 [
    i32 0, label %1213
  ]

1213:                                             ; preds = %1211
  br label %1215

1214:                                             ; preds = %247
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %6, ptr align 2 %17, i64 2, i1 false), !tbaa.struct !44
  store i32 1, ptr %96, align 4
  br label %1276

1215:                                             ; preds = %1213
  %1216 = getelementptr inbounds [8 x [5 x [6 x i32]]], ptr %39, i64 0, i64 7
  %1217 = getelementptr inbounds [5 x [6 x i32]], ptr %1216, i64 0, i64 3
  %1218 = getelementptr inbounds [6 x i32], ptr %1217, i64 0, i64 2
  %1219 = load i32, ptr %1218, align 8, !tbaa !9
  %1220 = trunc i32 %1219 to i8
  %1221 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 5
  %1222 = getelementptr inbounds [4 x i32], ptr %1221, i64 0, i64 0
  %1223 = icmp eq ptr %1222, null
  %1224 = zext i1 %1223 to i32
  %1225 = trunc i32 %1224 to i8
  %1226 = load ptr, ptr %44, align 8, !tbaa !14
  store i8 %1225, ptr %1226, align 1, !tbaa !16
  %1227 = sext i8 %1225 to i32
  %1228 = load i32, ptr %22, align 4, !tbaa !9
  %1229 = or i32 %1228, %1227
  store i32 %1229, ptr %22, align 4, !tbaa !9
  %1230 = trunc i32 %1229 to i8
  %1231 = call signext i8 @safe_mul_func_int8_t_s_s(i8 noundef signext %1230, i8 noundef signext 0)
  %1232 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %1220, i8 noundef zeroext %1231)
  %1233 = zext i8 %1232 to i32
  %1234 = icmp ne i32 %1233, 0
  br i1 %1234, label %1251, label %1235

1235:                                             ; preds = %1215
  %1236 = load i16, ptr getelementptr inbounds nuw (i8, ptr @g_162, i64 20), align 4, !tbaa !16
  %1237 = sext i16 %1236 to i32
  %1238 = load volatile ptr, ptr getelementptr inbounds nuw (i8, ptr @g_269, i64 208), align 16, !tbaa !14
  %1239 = icmp ne ptr null, %1238
  %1240 = zext i1 %1239 to i32
  %1241 = trunc i32 %1240 to i16
  %1242 = load ptr, ptr %45, align 8, !tbaa !50
  store i16 %1241, ptr %1242, align 2, !tbaa !27
  %1243 = zext i16 %1241 to i32
  %1244 = icmp sgt i32 %1237, %1243
  %1245 = zext i1 %1244 to i32
  %1246 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 5
  %1247 = getelementptr inbounds [4 x i32], ptr %1246, i64 0, i64 0
  %1248 = load i32, ptr %1247, align 16, !tbaa !9
  %1249 = xor i32 %1248, %1245
  store i32 %1249, ptr %1247, align 16, !tbaa !9
  %1250 = icmp ne i32 %1249, 0
  br i1 %1250, label %1251, label %1253

1251:                                             ; preds = %1235, %1215
  %1252 = load ptr, ptr @g_201, align 8, !tbaa !42
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %6, ptr align 2 %1252, i64 2, i1 true), !tbaa.struct !44
  store i32 1, ptr %96, align 4
  br label %1276

1253:                                             ; preds = %1235
  call void @llvm.lifetime.start.p0(ptr %115) #5
  call void @llvm.lifetime.start.p0(ptr %116) #5
  %1254 = getelementptr inbounds [4 x ptr], ptr %115, i64 0, i64 0
  store ptr %1254, ptr %116, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %117) #5
  store i32 0, ptr %117, align 4, !tbaa !9
  br label %1255

1255:                                             ; preds = %1262, %1253
  %1256 = load i32, ptr %117, align 4, !tbaa !9
  %1257 = icmp slt i32 %1256, 4
  br i1 %1257, label %1258, label %1265

1258:                                             ; preds = %1255
  %1259 = load i32, ptr %117, align 4, !tbaa !9
  %1260 = sext i32 %1259 to i64
  %1261 = getelementptr inbounds [4 x ptr], ptr %115, i64 0, i64 %1260
  store ptr %38, ptr %1261, align 8, !tbaa !46
  br label %1262

1262:                                             ; preds = %1258
  %1263 = load i32, ptr %117, align 4, !tbaa !9
  %1264 = add nsw i32 %1263, 1
  store i32 %1264, ptr %117, align 4, !tbaa !9
  br label %1255, !llvm.loop !76

1265:                                             ; preds = %1255
  %1266 = load i64, ptr %18, align 8, !tbaa !17
  %1267 = icmp ult i64 %1266, 3695025789
  %1268 = zext i1 %1267 to i32
  %1269 = load volatile ptr, ptr @g_81, align 8, !tbaa !48
  %1270 = load ptr, ptr %1269, align 8, !tbaa !46
  store i32 %1268, ptr %1270, align 4, !tbaa !9
  %1271 = load volatile ptr, ptr @g_81, align 8, !tbaa !48
  %1272 = load ptr, ptr %1271, align 8, !tbaa !46
  %1273 = load ptr, ptr %116, align 8, !tbaa !48
  store ptr %1272, ptr %1273, align 8, !tbaa !46
  %1274 = load volatile ptr, ptr @g_156, align 8, !tbaa !48
  store ptr %1272, ptr %1274, align 8, !tbaa !46
  call void @llvm.lifetime.end.p0(ptr %117) #5
  call void @llvm.lifetime.end.p0(ptr %116) #5
  call void @llvm.lifetime.end.p0(ptr %115) #5
  br label %1275

1275:                                             ; preds = %1265
  store i32 0, ptr %96, align 4
  br label %1276

1276:                                             ; preds = %1275, %1251, %1214, %1211
  call void @llvm.lifetime.end.p0(ptr %48) #5
  call void @llvm.lifetime.end.p0(ptr %47) #5
  call void @llvm.lifetime.end.p0(ptr %46) #5
  call void @llvm.lifetime.end.p0(ptr %45) #5
  call void @llvm.lifetime.end.p0(ptr %44) #5
  call void @llvm.lifetime.end.p0(ptr %43) #5
  call void @llvm.lifetime.end.p0(ptr %42) #5
  call void @llvm.lifetime.end.p0(ptr %41) #5
  call void @llvm.lifetime.end.p0(ptr %40) #5
  call void @llvm.lifetime.end.p0(ptr %39) #5
  call void @llvm.lifetime.end.p0(ptr %38) #5
  call void @llvm.lifetime.end.p0(ptr %37) #5
  %1277 = load i32, ptr %96, align 4
  switch i32 %1277, label %1901 [
    i32 0, label %1278
  ]

1278:                                             ; preds = %1276
  br label %1740

1279:                                             ; preds = %227
  call void @llvm.lifetime.start.p0(ptr %118) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %118, ptr align 2 @__const.func_8.l_274, i64 12, i1 false)
  call void @llvm.lifetime.start.p0(ptr %119) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 24), ptr %119, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %120) #5
  store ptr %18, ptr %120, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %121) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_162, i64 20), ptr %121, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %122) #5
  call void @llvm.lifetime.start.p0(ptr %123) #5
  store ptr @g_245, ptr %123, align 8, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %124) #5
  store ptr @g_362, ptr %124, align 8, !tbaa !42
  call void @llvm.lifetime.start.p0(ptr %125) #5
  store ptr %23, ptr %125, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %126) #5
  %1280 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 5
  %1281 = getelementptr inbounds [4 x i32], ptr %1280, i64 0, i64 0
  store ptr %1281, ptr %126, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %127) #5
  call void @llvm.memset.p0.i64(ptr align 8 %127, i8 0, i64 56, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %127, ptr align 8 @constinit, i64 56, i1 false), !tbaa.struct !79
  %1282 = getelementptr inbounds [7 x ptr], ptr %127, i64 1
  store ptr @g_75, ptr %1282, align 8, !tbaa !46
  %1283 = getelementptr inbounds ptr, ptr %1282, i64 1
  %1284 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 5
  %1285 = getelementptr inbounds [4 x i32], ptr %1284, i64 0, i64 2
  store ptr %1285, ptr %1283, align 8, !tbaa !46
  %1286 = getelementptr inbounds ptr, ptr %1282, i64 2
  store ptr @g_75, ptr %1286, align 8, !tbaa !46
  %1287 = getelementptr inbounds ptr, ptr %1282, i64 3
  %1288 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 5
  %1289 = getelementptr inbounds [4 x i32], ptr %1288, i64 0, i64 2
  store ptr %1289, ptr %1287, align 8, !tbaa !46
  %1290 = getelementptr inbounds ptr, ptr %1282, i64 4
  store ptr @g_75, ptr %1290, align 8, !tbaa !46
  %1291 = getelementptr inbounds ptr, ptr %1282, i64 5
  %1292 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 5
  %1293 = getelementptr inbounds [4 x i32], ptr %1292, i64 0, i64 2
  store ptr %1293, ptr %1291, align 8, !tbaa !46
  %1294 = getelementptr inbounds ptr, ptr %1282, i64 6
  store ptr @g_75, ptr %1294, align 8, !tbaa !46
  %1295 = getelementptr inbounds [7 x ptr], ptr %127, i64 2
  call void @llvm.memset.p0.i64(ptr align 8 %1295, i8 0, i64 56, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1295, ptr align 8 @constinit.81, i64 56, i1 false), !tbaa.struct !79
  call void @llvm.lifetime.start.p0(ptr %128) #5
  call void @llvm.lifetime.start.p0(ptr %129) #5
  call void @llvm.lifetime.start.p0(ptr %130) #5
  call void @llvm.lifetime.start.p0(ptr %131) #5
  store i32 0, ptr %129, align 4, !tbaa !9
  br label %1296

1296:                                             ; preds = %1303, %1279
  %1297 = load i32, ptr %129, align 4, !tbaa !9
  %1298 = icmp slt i32 %1297, 5
  br i1 %1298, label %1299, label %1306

1299:                                             ; preds = %1296
  %1300 = load i32, ptr %129, align 4, !tbaa !9
  %1301 = sext i32 %1300 to i64
  %1302 = getelementptr inbounds [5 x ptr], ptr %122, i64 0, i64 %1301
  store ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), ptr %1302, align 8, !tbaa !57
  br label %1303

1303:                                             ; preds = %1299
  %1304 = load i32, ptr %129, align 4, !tbaa !9
  %1305 = add nsw i32 %1304, 1
  store i32 %1305, ptr %129, align 4, !tbaa !9
  br label %1296, !llvm.loop !80

1306:                                             ; preds = %1296
  store i32 0, ptr %129, align 4, !tbaa !9
  br label %1307

1307:                                             ; preds = %1314, %1306
  %1308 = load i32, ptr %129, align 4, !tbaa !9
  %1309 = icmp slt i32 %1308, 1
  br i1 %1309, label %1310, label %1317

1310:                                             ; preds = %1307
  %1311 = load i32, ptr %129, align 4, !tbaa !9
  %1312 = sext i32 %1311 to i64
  %1313 = getelementptr inbounds [1 x i8], ptr %128, i64 0, i64 %1312
  store i8 5, ptr %1313, align 1, !tbaa !16
  br label %1314

1314:                                             ; preds = %1310
  %1315 = load i32, ptr %129, align 4, !tbaa !9
  %1316 = add nsw i32 %1315, 1
  store i32 %1316, ptr %129, align 4, !tbaa !9
  br label %1307, !llvm.loop !81

1317:                                             ; preds = %1307
  %1318 = load i32, ptr %11, align 4, !tbaa !9
  %1319 = trunc i32 %1318 to i16
  %1320 = getelementptr inbounds [2 x [1 x [3 x i16]]], ptr %118, i64 0, i64 0
  %1321 = getelementptr inbounds [1 x [3 x i16]], ptr %1320, i64 0, i64 0
  %1322 = getelementptr inbounds [3 x i16], ptr %1321, i64 0, i64 0
  store i16 %1319, ptr %1322, align 2, !tbaa !27
  %1323 = load i32, ptr %23, align 4, !tbaa !9
  %1324 = icmp ne i32 %1323, 0
  br i1 %1324, label %1325, label %1379

1325:                                             ; preds = %1317
  call void @llvm.lifetime.start.p0(ptr %132) #5
  call void @llvm.memset.p0.i64(ptr align 16 %132, i8 0, i64 56, i1 false)
  call void @llvm.lifetime.start.p0(ptr %133) #5
  %1326 = getelementptr inbounds [7 x ptr], ptr %132, i64 0, i64 5
  store ptr %1326, ptr %133, align 8, !tbaa !60
  call void @llvm.lifetime.start.p0(ptr %134) #5
  call void @llvm.lifetime.start.p0(ptr %135) #5
  store i32 1452596641, ptr %135, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %136) #5
  store ptr %135, ptr %136, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %137) #5
  store i32 0, ptr %137, align 4, !tbaa !9
  br label %1327

1327:                                             ; preds = %1334, %1325
  %1328 = load i32, ptr %137, align 4, !tbaa !9
  %1329 = icmp slt i32 %1328, 2
  br i1 %1329, label %1330, label %1337

1330:                                             ; preds = %1327
  %1331 = load i32, ptr %137, align 4, !tbaa !9
  %1332 = sext i32 %1331 to i64
  %1333 = getelementptr inbounds [2 x ptr], ptr %134, i64 0, i64 %1332
  store ptr @g_283, ptr %1333, align 8, !tbaa !54
  br label %1334

1334:                                             ; preds = %1330
  %1335 = load i32, ptr %137, align 4, !tbaa !9
  %1336 = add nsw i32 %1335, 1
  store i32 %1336, ptr %137, align 4, !tbaa !9
  br label %1327, !llvm.loop !82

1337:                                             ; preds = %1327
  %1338 = load ptr, ptr %10, align 8, !tbaa !38
  %1339 = load ptr, ptr %133, align 8, !tbaa !60
  store ptr getelementptr inbounds nuw (i8, ptr @g_82, i64 24), ptr %1339, align 8, !tbaa !48
  %1340 = load ptr, ptr getelementptr (i8, ptr @g_82, i64 24), align 8, !tbaa !46
  %1341 = load i32, ptr %1340, align 4, !tbaa !9
  %1342 = xor i32 %1341, 1
  store i32 %1342, ptr %1340, align 4, !tbaa !9
  %1343 = sext i32 %1342 to i64
  store i64 %1343, ptr @g_283, align 8, !tbaa !17
  %1344 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_141, i64 5), align 1, !tbaa !16
  %1345 = sext i8 %1344 to i64
  %1346 = icmp ne i64 %1345, 11827
  %1347 = zext i1 %1346 to i32
  %1348 = trunc i32 %1347 to i16
  store i16 %1348, ptr @g_285, align 2, !tbaa !27
  %1349 = icmp ne i16 %1348, 0
  %1350 = xor i1 %1349, true
  %1351 = zext i1 %1350 to i32
  %1352 = sext i32 %1351 to i64
  %1353 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %1343, i64 noundef %1352)
  %1354 = trunc i64 %1353 to i8
  %1355 = load ptr, ptr %120, align 8, !tbaa !54
  %1356 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 16), align 4
  %1357 = lshr i64 %1356, 40
  %1358 = and i64 %1357, 8191
  %1359 = trunc i64 %1358 to i32
  %1360 = load i32, ptr %11, align 4, !tbaa !9
  %1361 = sext i32 %1360 to i64
  %1362 = icmp ule i64 0, %1361
  %1363 = zext i1 %1362 to i32
  %1364 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 8), align 4
  %1365 = and i64 %1364, 2147483647
  %1366 = trunc i64 %1365 to i32
  %1367 = icmp slt i32 %1359, %1366
  %1368 = zext i1 %1367 to i32
  %1369 = getelementptr inbounds [2 x ptr], ptr %134, i64 0, i64 1
  %1370 = load ptr, ptr %1369, align 8, !tbaa !54
  %1371 = icmp ne ptr %1355, %1370
  %1372 = zext i1 %1371 to i32
  %1373 = call zeroext i8 @safe_lshift_func_uint8_t_u_u(i8 noundef zeroext %1354, i32 noundef %1372)
  %1374 = zext i8 %1373 to i32
  %1375 = load i32, ptr %135, align 4, !tbaa !9
  %1376 = icmp sgt i32 %1374, %1375
  %1377 = zext i1 %1376 to i32
  %1378 = load ptr, ptr %136, align 8, !tbaa !46
  store i32 %1377, ptr %1378, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %137) #5
  call void @llvm.lifetime.end.p0(ptr %136) #5
  call void @llvm.lifetime.end.p0(ptr %135) #5
  call void @llvm.lifetime.end.p0(ptr %134) #5
  call void @llvm.lifetime.end.p0(ptr %133) #5
  call void @llvm.lifetime.end.p0(ptr %132) #5
  br label %1736

1379:                                             ; preds = %1317
  call void @llvm.lifetime.start.p0(ptr %138) #5
  store i16 18491, ptr %138, align 2, !tbaa !27
  call void @llvm.lifetime.start.p0(ptr %139) #5
  store ptr @g_362, ptr %139, align 8, !tbaa !42
  call void @llvm.lifetime.start.p0(ptr %140) #5
  store i32 -786940273, ptr %140, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %141) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_141, i64 4), ptr %141, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %142) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %142, ptr align 8 @constinit.82, i64 56, i1 false), !tbaa.struct !79
  %1380 = getelementptr inbounds [7 x ptr], ptr %142, i64 1
  %1381 = getelementptr inbounds [2 x [1 x [3 x i16]]], ptr %118, i64 0, i64 0
  %1382 = getelementptr inbounds [1 x [3 x i16]], ptr %1381, i64 0, i64 0
  %1383 = getelementptr inbounds [3 x i16], ptr %1382, i64 0, i64 0
  store ptr %1383, ptr %1380, align 8, !tbaa !50
  %1384 = getelementptr inbounds ptr, ptr %1380, i64 1
  store ptr null, ptr %1384, align 8, !tbaa !50
  %1385 = getelementptr inbounds ptr, ptr %1380, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), ptr %1385, align 8, !tbaa !50
  %1386 = getelementptr inbounds ptr, ptr %1380, i64 3
  store ptr null, ptr %1386, align 8, !tbaa !50
  %1387 = getelementptr inbounds ptr, ptr %1380, i64 4
  %1388 = getelementptr inbounds [2 x [1 x [3 x i16]]], ptr %118, i64 0, i64 0
  %1389 = getelementptr inbounds [1 x [3 x i16]], ptr %1388, i64 0, i64 0
  %1390 = getelementptr inbounds [3 x i16], ptr %1389, i64 0, i64 0
  store ptr %1390, ptr %1387, align 8, !tbaa !50
  %1391 = getelementptr inbounds ptr, ptr %1380, i64 5
  %1392 = getelementptr inbounds [2 x [1 x [3 x i16]]], ptr %118, i64 0, i64 0
  %1393 = getelementptr inbounds [1 x [3 x i16]], ptr %1392, i64 0, i64 0
  %1394 = getelementptr inbounds [3 x i16], ptr %1393, i64 0, i64 0
  store ptr %1394, ptr %1391, align 8, !tbaa !50
  %1395 = getelementptr inbounds ptr, ptr %1380, i64 6
  %1396 = getelementptr inbounds [2 x [1 x [3 x i16]]], ptr %118, i64 0, i64 0
  %1397 = getelementptr inbounds [1 x [3 x i16]], ptr %1396, i64 0, i64 0
  %1398 = getelementptr inbounds [3 x i16], ptr %1397, i64 0, i64 0
  store ptr %1398, ptr %1395, align 8, !tbaa !50
  %1399 = getelementptr inbounds [7 x ptr], ptr %142, i64 2
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %1399, ptr align 8 @constinit.83, i64 56, i1 false), !tbaa.struct !79
  %1400 = getelementptr inbounds [7 x ptr], ptr %142, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), ptr %1400, align 8, !tbaa !50
  %1401 = getelementptr inbounds ptr, ptr %1400, i64 1
  store ptr null, ptr %1401, align 8, !tbaa !50
  %1402 = getelementptr inbounds ptr, ptr %1400, i64 2
  store ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), ptr %1402, align 8, !tbaa !50
  %1403 = getelementptr inbounds ptr, ptr %1400, i64 3
  store ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), ptr %1403, align 8, !tbaa !50
  %1404 = getelementptr inbounds ptr, ptr %1400, i64 4
  %1405 = getelementptr inbounds [2 x [1 x [3 x i16]]], ptr %118, i64 0, i64 0
  %1406 = getelementptr inbounds [1 x [3 x i16]], ptr %1405, i64 0, i64 0
  %1407 = getelementptr inbounds [3 x i16], ptr %1406, i64 0, i64 0
  store ptr %1407, ptr %1404, align 8, !tbaa !50
  %1408 = getelementptr inbounds ptr, ptr %1400, i64 5
  store ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), ptr %1408, align 8, !tbaa !50
  %1409 = getelementptr inbounds ptr, ptr %1400, i64 6
  store ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), ptr %1409, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %143) #5
  store ptr @g_15, ptr %143, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %144) #5
  call void @llvm.lifetime.start.p0(ptr %145) #5
  %1410 = load volatile ptr, ptr getelementptr inbounds nuw (i8, ptr @g_269, i64 408), align 8, !tbaa !14
  %1411 = load ptr, ptr %121, align 8, !tbaa !14
  %1412 = icmp eq ptr %1410, %1411
  br i1 %1412, label %1413, label %1487

1413:                                             ; preds = %1379
  store i8 0, ptr @g_73, align 8, !tbaa !16
  br label %1414

1414:                                             ; preds = %1483, %1413
  %1415 = load i8, ptr @g_73, align 8, !tbaa !16
  %1416 = zext i8 %1415 to i32
  %1417 = icmp slt i32 %1416, 45
  br i1 %1417, label %1418, label %1486

1418:                                             ; preds = %1414
  call void @llvm.lifetime.start.p0(ptr %146) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %146, ptr align 16 @__const.func_8.l_297, i64 800, i1 false)
  call void @llvm.lifetime.start.p0(ptr %147) #5
  store i32 0, ptr %147, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %148) #5
  store i32 -3, ptr %148, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %149) #5
  %1419 = getelementptr inbounds [2 x [1 x [3 x i16]]], ptr %118, i64 0, i64 0
  %1420 = getelementptr inbounds [1 x [3 x i16]], ptr %1419, i64 0, i64 0
  %1421 = getelementptr inbounds [3 x i16], ptr %1420, i64 0, i64 0
  store ptr %1421, ptr %149, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %150) #5
  store ptr null, ptr %150, align 8, !tbaa !46
  %1422 = getelementptr inbounds ptr, ptr %150, i64 1
  store ptr %22, ptr %1422, align 8, !tbaa !46
  %1423 = getelementptr inbounds ptr, ptr %150, i64 2
  store ptr %22, ptr %1423, align 8, !tbaa !46
  %1424 = getelementptr inbounds ptr, ptr %150, i64 3
  store ptr null, ptr %1424, align 8, !tbaa !46
  %1425 = getelementptr inbounds ptr, ptr %150, i64 4
  store ptr %22, ptr %1425, align 8, !tbaa !46
  %1426 = getelementptr inbounds ptr, ptr %150, i64 5
  store ptr %22, ptr %1426, align 8, !tbaa !46
  %1427 = getelementptr inbounds ptr, ptr %150, i64 6
  store ptr null, ptr %1427, align 8, !tbaa !46
  %1428 = getelementptr inbounds ptr, ptr %150, i64 7
  store ptr %22, ptr %1428, align 8, !tbaa !46
  %1429 = getelementptr inbounds ptr, ptr %150, i64 8
  store ptr %22, ptr %1429, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %151) #5
  call void @llvm.lifetime.start.p0(ptr %152) #5
  %1430 = load i32, ptr %11, align 4, !tbaa !9
  %1431 = icmp ne i32 %1430, 0
  br i1 %1431, label %1432, label %1433

1432:                                             ; preds = %1418
  store i32 51, ptr %96, align 4
  br label %1480

1433:                                             ; preds = %1418
  %1434 = load i32, ptr %22, align 4, !tbaa !9
  %1435 = load i32, ptr %11, align 4, !tbaa !9
  %1436 = load i32, ptr %11, align 4, !tbaa !9
  %1437 = xor i32 %1435, %1436
  %1438 = or i32 %1434, %1437
  store i32 %1438, ptr %147, align 4, !tbaa !9
  %1439 = trunc i32 %1438 to i16
  %1440 = load i32, ptr %148, align 4, !tbaa !9
  %1441 = icmp ne i32 %1440, 0
  br i1 %1441, label %1442, label %1443

1442:                                             ; preds = %1433
  br label %1443

1443:                                             ; preds = %1442, %1433
  %1444 = phi i1 [ false, %1433 ], [ true, %1442 ]
  %1445 = zext i1 %1444 to i32
  %1446 = call signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %1439, i32 noundef %1445)
  %1447 = trunc i16 %1446 to i8
  %1448 = load i32, ptr %148, align 4, !tbaa !9
  %1449 = load i32, ptr %11, align 4, !tbaa !9
  %1450 = sext i32 %1449 to i64
  %1451 = load i8, ptr getelementptr inbounds nuw (i8, ptr @g_162, i64 20), align 4, !tbaa !16
  %1452 = load i16, ptr %138, align 2, !tbaa !27
  %1453 = trunc i16 %1452 to i8
  %1454 = call signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %1451, i8 noundef signext %1453)
  %1455 = sext i8 %1454 to i16
  %1456 = call signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %1455, i16 noundef signext 24485)
  %1457 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 5
  %1458 = getelementptr inbounds [4 x i32], ptr %1457, i64 0, i64 1
  %1459 = load i32, ptr %1458, align 4, !tbaa !9
  %1460 = trunc i32 %1459 to i16
  %1461 = load volatile i16, ptr @g_202, align 2, !tbaa !16
  %1462 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %1460, i16 noundef signext %1461)
  %1463 = sext i16 %1462 to i64
  %1464 = load i16, ptr %138, align 2, !tbaa !27
  %1465 = zext i16 %1464 to i64
  %1466 = call i64 @safe_mod_func_int64_t_s_s(i64 noundef %1463, i64 noundef %1465)
  %1467 = load i32, ptr %11, align 4, !tbaa !9
  %1468 = trunc i32 %1467 to i16
  %1469 = load ptr, ptr %149, align 8, !tbaa !50
  store i16 %1468, ptr %1469, align 2, !tbaa !27
  %1470 = load ptr, ptr getelementptr (i8, ptr @g_82, i64 24), align 8, !tbaa !46
  %1471 = load i32, ptr %1470, align 4, !tbaa !9
  %1472 = sext i32 %1471 to i64
  %1473 = or i64 %1472, 8675518325631147628
  %1474 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %1450, i64 noundef %1473)
  %1475 = trunc i64 %1474 to i32
  %1476 = call zeroext i8 @safe_rshift_func_uint8_t_u_s(i8 noundef zeroext %1447, i32 noundef %1475)
  %1477 = zext i8 %1476 to i32
  %1478 = load i32, ptr %23, align 4, !tbaa !9
  %1479 = and i32 %1478, %1477
  store i32 %1479, ptr %23, align 4, !tbaa !9
  store i32 0, ptr %96, align 4
  br label %1480

1480:                                             ; preds = %1443, %1432
  call void @llvm.lifetime.end.p0(ptr %152) #5
  call void @llvm.lifetime.end.p0(ptr %151) #5
  call void @llvm.lifetime.end.p0(ptr %150) #5
  call void @llvm.lifetime.end.p0(ptr %149) #5
  call void @llvm.lifetime.end.p0(ptr %148) #5
  call void @llvm.lifetime.end.p0(ptr %147) #5
  call void @llvm.lifetime.end.p0(ptr %146) #5
  %1481 = load i32, ptr %96, align 4
  switch i32 %1481, label %1904 [
    i32 0, label %1482
    i32 51, label %1486
  ]

1482:                                             ; preds = %1480
  br label %1483

1483:                                             ; preds = %1482
  %1484 = load i8, ptr @g_73, align 8, !tbaa !16
  %1485 = add i8 %1484, 1
  store i8 %1485, ptr @g_73, align 8, !tbaa !16
  br label %1414, !llvm.loop !83

1486:                                             ; preds = %1480, %1414
  br label %1651

1487:                                             ; preds = %1379
  call void @llvm.lifetime.start.p0(ptr %153) #5
  store ptr @g_15, ptr %153, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %154) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %154, ptr align 2 @__const.func_8.l_322, i64 2, i1 false)
  call void @llvm.lifetime.start.p0(ptr %155) #5
  store ptr @g_32, ptr %155, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %156) #5
  store ptr @g_283, ptr %156, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %157) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_162, i64 20), ptr %157, align 8, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %158) #5
  store ptr getelementptr inbounds nuw (i8, ptr @g_354, i64 8), ptr %158, align 8, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %159) #5
  store ptr %158, ptr %159, align 8, !tbaa !69
  %1488 = load ptr, ptr %153, align 8, !tbaa !14
  store i8 58, ptr %1488, align 1, !tbaa !16
  br i1 true, label %1559, label %1489

1489:                                             ; preds = %1487
  %1490 = load ptr, ptr @g_201, align 8, !tbaa !42
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %160, ptr align 2 %1490, i64 2, i1 true), !tbaa.struct !44
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %161, ptr align 4 @g_318, i64 4, i1 true), !tbaa.struct !45
  %1491 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @g_49, i64 16), align 4
  %1492 = lshr i64 %1491, 32
  %1493 = and i64 %1492, 255
  %1494 = trunc i64 %1493 to i32
  %1495 = xor i32 %1494, -1
  %1496 = trunc i32 %1495 to i8
  %1497 = load ptr, ptr %155, align 8, !tbaa !46
  %1498 = icmp ne ptr @g_32, %1497
  %1499 = zext i1 %1498 to i32
  %1500 = getelementptr inbounds [5 x ptr], ptr %122, i64 0, i64 1
  %1501 = load ptr, ptr %1500, align 8, !tbaa !57
  store ptr %1501, ptr @g_161, align 8, !tbaa !57
  %1502 = icmp eq ptr %1501, null
  %1503 = zext i1 %1502 to i32
  %1504 = load i32, ptr %11, align 4, !tbaa !9
  %1505 = load i32, ptr %11, align 4, !tbaa !9
  %1506 = icmp ne i32 %1504, %1505
  %1507 = zext i1 %1506 to i32
  %1508 = trunc i32 %1507 to i16
  %1509 = load i32, ptr %25, align 4, !tbaa !9
  %1510 = trunc i32 %1509 to i16
  %1511 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %1508, i16 noundef signext %1510)
  %1512 = sext i16 %1511 to i64
  %1513 = load ptr, ptr %156, align 8, !tbaa !54
  store i64 %1512, ptr %1513, align 8, !tbaa !17
  %1514 = load i32, ptr %25, align 4, !tbaa !9
  %1515 = zext i32 %1514 to i64
  %1516 = and i64 %1512, %1515
  %1517 = trunc i64 %1516 to i8
  %1518 = call signext i8 @safe_sub_func_int8_t_s_s(i8 noundef signext %1517, i8 noundef signext -1)
  %1519 = load i32, ptr @g_32, align 4, !tbaa !9
  %1520 = trunc i32 %1519 to i16
  %1521 = load ptr, ptr %157, align 8, !tbaa !50
  store i16 %1520, ptr %1521, align 2, !tbaa !27
  %1522 = load i16, ptr %138, align 2, !tbaa !27
  %1523 = load i32, ptr %11, align 4, !tbaa !9
  %1524 = trunc i32 %1523 to i8
  %1525 = call zeroext i8 @safe_div_func_uint8_t_u_u(i8 noundef zeroext %1496, i8 noundef zeroext %1524)
  %1526 = zext i8 %1525 to i32
  %1527 = load i32, ptr getelementptr inbounds nuw (i8, ptr @g_329, i64 8), align 8, !tbaa !16
  %1528 = and i32 %1526, %1527
  %1529 = trunc i32 %1528 to i16
  %1530 = load i16, ptr @g_285, align 2, !tbaa !27
  %1531 = sext i16 %1530 to i32
  %1532 = call signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %1529, i32 noundef %1531)
  %1533 = sext i16 %1532 to i64
  %1534 = load i64, ptr @g_26, align 8, !tbaa !17
  %1535 = icmp ult i64 %1533, %1534
  %1536 = zext i1 %1535 to i32
  %1537 = trunc i32 %1536 to i16
  %1538 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 8), align 4
  %1539 = and i64 %1538, 2147483647
  %1540 = trunc i64 %1539 to i32
  %1541 = trunc i32 %1540 to i16
  %1542 = call signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %1537, i16 noundef signext %1541)
  %1543 = sext i16 %1542 to i64
  %1544 = icmp ne i64 %1543, 179
  br i1 %1544, label %1545, label %1549

1545:                                             ; preds = %1489
  %1546 = load i16, ptr %154, align 2, !tbaa !16
  %1547 = zext i16 %1546 to i32
  %1548 = icmp ne i32 %1547, 0
  br label %1549

1549:                                             ; preds = %1545, %1489
  %1550 = phi i1 [ false, %1489 ], [ %1548, %1545 ]
  %1551 = zext i1 %1550 to i32
  %1552 = sext i32 %1551 to i64
  %1553 = icmp ugt i64 %1552, 0
  %1554 = zext i1 %1553 to i32
  %1555 = load ptr, ptr getelementptr (i8, ptr @g_82, i64 24), align 8, !tbaa !46
  %1556 = load i32, ptr %1555, align 4, !tbaa !9
  %1557 = or i32 %1554, %1556
  %1558 = icmp ne i32 %1557, 0
  br label %1559

1559:                                             ; preds = %1549, %1487
  %1560 = phi i1 [ true, %1487 ], [ %1558, %1549 ]
  %1561 = zext i1 %1560 to i32
  %1562 = sext i32 %1561 to i64
  %1563 = xor i64 %1562, 0
  %1564 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 8), align 4
  %1565 = and i64 %1564, 2147483647
  %1566 = trunc i64 %1565 to i32
  %1567 = zext i32 %1566 to i64
  %1568 = icmp sge i64 %1563, %1567
  br i1 %1568, label %1569, label %1597

1569:                                             ; preds = %1559
  call void @llvm.lifetime.start.p0(ptr %162) #5
  store i16 1, ptr %162, align 2, !tbaa !27
  call void @llvm.lifetime.start.p0(ptr %163) #5
  call void @llvm.lifetime.start.p0(ptr %164) #5
  %1570 = getelementptr inbounds [7 x ptr], ptr %163, i64 0, i64 6
  store ptr %1570, ptr %164, align 8, !tbaa !84
  call void @llvm.lifetime.start.p0(ptr %165) #5
  store i32 0, ptr %165, align 4, !tbaa !9
  br label %1571

1571:                                             ; preds = %1578, %1569
  %1572 = load i32, ptr %165, align 4, !tbaa !9
  %1573 = icmp slt i32 %1572, 7
  br i1 %1573, label %1574, label %1581

1574:                                             ; preds = %1571
  %1575 = load i32, ptr %165, align 4, !tbaa !9
  %1576 = sext i32 %1575 to i64
  %1577 = getelementptr inbounds [7 x ptr], ptr %163, i64 0, i64 %1576
  store ptr @g_245, ptr %1577, align 8, !tbaa !77
  br label %1578

1578:                                             ; preds = %1574
  %1579 = load i32, ptr %165, align 4, !tbaa !9
  %1580 = add nsw i32 %1579, 1
  store i32 %1580, ptr %165, align 4, !tbaa !9
  br label %1571, !llvm.loop !86

1581:                                             ; preds = %1571
  store i64 12, ptr @g_24, align 8, !tbaa !17
  br label %1582

1582:                                             ; preds = %1590, %1581
  %1583 = load i64, ptr @g_24, align 8, !tbaa !17
  %1584 = icmp ne i64 %1583, 12
  br i1 %1584, label %1585, label %1595

1585:                                             ; preds = %1582
  call void @llvm.lifetime.start.p0(ptr %166) #5
  store ptr @g_75, ptr %166, align 8, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %167) #5
  %1586 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 5
  %1587 = getelementptr inbounds [4 x i32], ptr %1586, i64 0, i64 0
  store ptr %1587, ptr %167, align 8, !tbaa !46
  %1588 = load i16, ptr %162, align 2, !tbaa !27
  %1589 = add i16 %1588, 1
  store i16 %1589, ptr %162, align 2, !tbaa !27
  call void @llvm.lifetime.end.p0(ptr %167) #5
  call void @llvm.lifetime.end.p0(ptr %166) #5
  br label %1590

1590:                                             ; preds = %1585
  %1591 = load i64, ptr @g_24, align 8, !tbaa !17
  %1592 = trunc i64 %1591 to i16
  %1593 = call signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %1592, i16 noundef signext 9)
  %1594 = sext i16 %1593 to i64
  store i64 %1594, ptr @g_24, align 8, !tbaa !17
  br label %1582, !llvm.loop !87

1595:                                             ; preds = %1582
  %1596 = load ptr, ptr %164, align 8, !tbaa !84
  store ptr @g_245, ptr %1596, align 8, !tbaa !77
  call void @llvm.lifetime.end.p0(ptr %165) #5
  call void @llvm.lifetime.end.p0(ptr %164) #5
  call void @llvm.lifetime.end.p0(ptr %163) #5
  call void @llvm.lifetime.end.p0(ptr %162) #5
  br label %1600

1597:                                             ; preds = %1559
  call void @llvm.lifetime.start.p0(ptr %168) #5
  store i32 302608862, ptr %168, align 4, !tbaa !9
  %1598 = load i32, ptr %168, align 4, !tbaa !9
  %1599 = add i32 %1598, -1
  store i32 %1599, ptr %168, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %168) #5
  br label %1600

1600:                                             ; preds = %1597, %1595
  %1601 = load volatile i16, ptr getelementptr inbounds nuw (i8, ptr @g_162, i64 20), align 4, !tbaa !16
  %1602 = call zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext %1601, i16 noundef zeroext 24727)
  %1603 = load ptr, ptr %156, align 8, !tbaa !54
  %1604 = icmp ne ptr null, %1603
  %1605 = zext i1 %1604 to i32
  %1606 = load i32, ptr %11, align 4, !tbaa !9
  %1607 = icmp sgt i32 %1605, %1606
  %1608 = zext i1 %1607 to i32
  %1609 = sext i32 %1608 to i64
  %1610 = load ptr, ptr @g_161, align 8, !tbaa !57
  %1611 = load ptr, ptr @g_161, align 8, !tbaa !57
  %1612 = load ptr, ptr %159, align 8, !tbaa !69
  store ptr %1611, ptr %1612, align 8, !tbaa !57
  %1613 = icmp ne ptr %1610, %1611
  %1614 = zext i1 %1613 to i32
  %1615 = load i32, ptr %11, align 4, !tbaa !9
  %1616 = sext i32 %1615 to i64
  %1617 = call i64 @safe_unary_minus_func_int64_t_s(i64 noundef %1616)
  %1618 = load i16, ptr %154, align 2, !tbaa !16
  %1619 = zext i16 %1618 to i64
  %1620 = load ptr, ptr %156, align 8, !tbaa !54
  store i64 %1619, ptr %1620, align 8, !tbaa !17
  %1621 = call i64 @safe_div_func_int64_t_s_s(i64 noundef %1619, i64 noundef -2271389575379921412)
  %1622 = load i16, ptr %154, align 2, !tbaa !16
  %1623 = zext i16 %1622 to i64
  %1624 = icmp slt i64 %1621, %1623
  %1625 = zext i1 %1624 to i32
  %1626 = sext i32 %1625 to i64
  %1627 = icmp eq i64 %1617, %1626
  %1628 = zext i1 %1627 to i32
  %1629 = load i32, ptr %26, align 4, !tbaa !9
  %1630 = icmp ult i32 %1614, %1629
  %1631 = zext i1 %1630 to i32
  %1632 = load i32, ptr %11, align 4, !tbaa !9
  %1633 = load i32, ptr %11, align 4, !tbaa !9
  %1634 = icmp eq i32 %1632, %1633
  %1635 = zext i1 %1634 to i32
  %1636 = load i32, ptr @g_18, align 4, !tbaa !9
  %1637 = sext i32 %1636 to i64
  %1638 = icmp sgt i64 43105, %1637
  %1639 = zext i1 %1638 to i32
  %1640 = sext i32 %1639 to i64
  %1641 = load ptr, ptr getelementptr (i8, ptr @g_82, i64 24), align 8, !tbaa !46
  %1642 = load i32, ptr %1641, align 4, !tbaa !9
  %1643 = sext i32 %1642 to i64
  %1644 = call i64 @safe_mod_func_uint64_t_u_u(i64 noundef %1640, i64 noundef %1643)
  %1645 = xor i64 %1644, 65530
  %1646 = call i64 @safe_add_func_int64_t_s_s(i64 noundef %1645, i64 noundef -8063431685410372083)
  %1647 = icmp slt i64 %1609, %1646
  %1648 = zext i1 %1647 to i32
  %1649 = load ptr, ptr getelementptr (i8, ptr @g_82, i64 24), align 8, !tbaa !46
  store i32 %1648, ptr %1649, align 4, !tbaa !9
  %1650 = load ptr, ptr %139, align 8, !tbaa !42
  store ptr %1650, ptr %124, align 8, !tbaa !42
  call void @llvm.lifetime.end.p0(ptr %159) #5
  call void @llvm.lifetime.end.p0(ptr %158) #5
  call void @llvm.lifetime.end.p0(ptr %157) #5
  call void @llvm.lifetime.end.p0(ptr %156) #5
  call void @llvm.lifetime.end.p0(ptr %155) #5
  call void @llvm.lifetime.end.p0(ptr %154) #5
  call void @llvm.lifetime.end.p0(ptr %153) #5
  br label %1651

1651:                                             ; preds = %1600, %1486
  %1652 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g_245, i64 16), align 4
  %1653 = shl i64 %1652, 34
  %1654 = ashr i64 %1653, 34
  %1655 = trunc i64 %1654 to i32
  store i32 %1655, ptr %140, align 4, !tbaa !9
  %1656 = icmp ne i32 %1655, 0
  br i1 %1656, label %1732, label %1657

1657:                                             ; preds = %1651
  %1658 = call zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext -1856, i32 noundef 6)
  %1659 = zext i16 %1658 to i32
  %1660 = load ptr, ptr %141, align 8, !tbaa !14
  %1661 = load i8, ptr %1660, align 1, !tbaa !16
  %1662 = sext i8 %1661 to i32
  %1663 = xor i32 %1662, %1659
  %1664 = trunc i32 %1663 to i8
  store i8 %1664, ptr %1660, align 1, !tbaa !16
  %1665 = sext i8 %1664 to i32
  %1666 = load volatile i32, ptr @g_245, align 4, !tbaa !19
  %1667 = icmp ne i32 %1666, 0
  %1668 = xor i1 %1667, true
  %1669 = zext i1 %1668 to i32
  %1670 = call i32 @safe_unary_minus_func_uint32_t_u(i32 noundef %1669)
  %1671 = trunc i32 %1670 to i16
  %1672 = load i16, ptr %138, align 2, !tbaa !27
  %1673 = zext i16 %1672 to i32
  %1674 = load i32, ptr %11, align 4, !tbaa !9
  %1675 = icmp ne ptr %10, null
  %1676 = zext i1 %1675 to i32
  %1677 = trunc i32 %1676 to i8
  store i8 %1677, ptr %27, align 1, !tbaa !16
  %1678 = sext i8 %1677 to i32
  %1679 = icmp ne i32 %1678, 0
  br i1 %1679, label %1710, label %1680

1680:                                             ; preds = %1657
  %1681 = load ptr, ptr %143, align 8, !tbaa !14
  %1682 = load i8, ptr %1681, align 1, !tbaa !16
  %1683 = add i8 %1682, -1
  store i8 %1683, ptr %1681, align 1, !tbaa !16
  %1684 = load i32, ptr @g_18, align 4, !tbaa !9
  %1685 = sext i32 %1684 to i64
  %1686 = icmp slt i64 %1685, 0
  br i1 %1686, label %1690, label %1687

1687:                                             ; preds = %1680
  %1688 = load i32, ptr %28, align 4, !tbaa !9
  %1689 = icmp ne i32 %1688, 0
  br label %1690

1690:                                             ; preds = %1687, %1680
  %1691 = phi i1 [ true, %1680 ], [ %1689, %1687 ]
  %1692 = zext i1 %1691 to i32
  %1693 = call zeroext i8 @safe_rshift_func_uint8_t_u_u(i8 noundef zeroext %1682, i32 noundef %1692)
  %1694 = zext i8 %1693 to i16
  %1695 = call signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %1694, i32 noundef 6)
  %1696 = trunc i16 %1695 to i8
  %1697 = call zeroext i8 @safe_unary_minus_func_uint8_t_u(i8 noundef zeroext %1696)
  %1698 = zext i8 %1697 to i32
  %1699 = load ptr, ptr %16, align 8, !tbaa !46
  store i32 %1698, ptr %1699, align 4, !tbaa !9
  %1700 = load i32, ptr %11, align 4, !tbaa !9
  %1701 = call i32 @safe_div_func_uint32_t_u_u(i32 noundef %1698, i32 noundef %1700)
  %1702 = trunc i32 %1701 to i8
  %1703 = load i32, ptr %11, align 4, !tbaa !9
  %1704 = trunc i32 %1703 to i8
  %1705 = call zeroext i8 @safe_mul_func_uint8_t_u_u(i8 noundef zeroext %1702, i8 noundef zeroext %1704)
  %1706 = zext i8 %1705 to i32
  %1707 = load i32, ptr %11, align 4, !tbaa !9
  %1708 = icmp eq i32 %1706, %1707
  %1709 = zext i1 %1708 to i32
  br label %1710

1710:                                             ; preds = %1690, %1657
  %1711 = phi i1 [ true, %1657 ], [ true, %1690 ]
  %1712 = zext i1 %1711 to i32
  %1713 = icmp eq i32 %1674, %1712
  %1714 = zext i1 %1713 to i32
  %1715 = or i32 %1673, %1714
  %1716 = call zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext %1671, i32 noundef %1715)
  %1717 = zext i16 %1716 to i64
  %1718 = icmp sge i64 %1717, -5
  %1719 = zext i1 %1718 to i32
  %1720 = load i32, ptr %11, align 4, !tbaa !9
  %1721 = icmp slt i32 %1665, %1720
  %1722 = zext i1 %1721 to i32
  %1723 = sext i32 %1722 to i64
  %1724 = icmp ne i64 %1723, 4294967295
  %1725 = zext i1 %1724 to i32
  %1726 = load i8, ptr @g_73, align 8, !tbaa !16
  %1727 = zext i8 %1726 to i32
  %1728 = or i32 %1725, %1727
  %1729 = load i32, ptr %11, align 4, !tbaa !9
  %1730 = xor i32 %1728, %1729
  %1731 = icmp ne i32 %1730, 0
  br label %1732

1732:                                             ; preds = %1710, %1651
  %1733 = phi i1 [ true, %1651 ], [ %1731, %1710 ]
  %1734 = zext i1 %1733 to i32
  %1735 = load ptr, ptr getelementptr (i8, ptr @g_82, i64 24), align 8, !tbaa !46
  store i32 %1734, ptr %1735, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %145) #5
  call void @llvm.lifetime.end.p0(ptr %144) #5
  call void @llvm.lifetime.end.p0(ptr %143) #5
  call void @llvm.lifetime.end.p0(ptr %142) #5
  call void @llvm.lifetime.end.p0(ptr %141) #5
  call void @llvm.lifetime.end.p0(ptr %140) #5
  call void @llvm.lifetime.end.p0(ptr %139) #5
  call void @llvm.lifetime.end.p0(ptr %138) #5
  br label %1736

1736:                                             ; preds = %1732, %1337
  %1737 = getelementptr inbounds [1 x i8], ptr %128, i64 0, i64 0
  %1738 = load i8, ptr %1737, align 1, !tbaa !16
  %1739 = add i8 %1738, -1
  store i8 %1739, ptr %1737, align 1, !tbaa !16
  call void @llvm.lifetime.end.p0(ptr %131) #5
  call void @llvm.lifetime.end.p0(ptr %130) #5
  call void @llvm.lifetime.end.p0(ptr %129) #5
  call void @llvm.lifetime.end.p0(ptr %128) #5
  call void @llvm.lifetime.end.p0(ptr %127) #5
  call void @llvm.lifetime.end.p0(ptr %126) #5
  call void @llvm.lifetime.end.p0(ptr %125) #5
  call void @llvm.lifetime.end.p0(ptr %124) #5
  call void @llvm.lifetime.end.p0(ptr %123) #5
  call void @llvm.lifetime.end.p0(ptr %122) #5
  call void @llvm.lifetime.end.p0(ptr %121) #5
  call void @llvm.lifetime.end.p0(ptr %120) #5
  call void @llvm.lifetime.end.p0(ptr %119) #5
  call void @llvm.lifetime.end.p0(ptr %118) #5
  br label %1740

1740:                                             ; preds = %1736, %1278
  %1741 = load i32, ptr %11, align 4, !tbaa !9
  %1742 = icmp ne i32 %1741, 0
  br i1 %1742, label %1743, label %1744

1743:                                             ; preds = %1740
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %6, ptr align 2 @__const.func_8.l_393, i64 2, i1 false)
  store i32 1, ptr %96, align 4
  br label %1901

1744:                                             ; preds = %1740
  call void @llvm.lifetime.start.p0(ptr %169) #5
  store i16 -1, ptr %169, align 2, !tbaa !27
  call void @llvm.lifetime.start.p0(ptr %170) #5
  call void @llvm.memset.p0.i64(ptr align 16 %170, i8 0, i64 40, i1 false)
  %1745 = getelementptr inbounds [5 x ptr], ptr %170, i32 0, i32 0
  store ptr getelementptr (i8, ptr @g_162, i64 20), ptr %1745, align 16
  %1746 = getelementptr inbounds [5 x ptr], ptr %170, i32 0, i32 1
  store ptr getelementptr (i8, ptr @g_162, i64 20), ptr %1746, align 8
  %1747 = getelementptr inbounds [5 x ptr], ptr %170, i32 0, i32 2
  store ptr getelementptr (i8, ptr @g_162, i64 20), ptr %1747, align 16
  %1748 = getelementptr inbounds [5 x ptr], ptr %170, i32 0, i32 3
  store ptr getelementptr (i8, ptr @g_162, i64 20), ptr %1748, align 8
  %1749 = getelementptr inbounds [5 x ptr], ptr %170, i32 0, i32 4
  store ptr getelementptr (i8, ptr @g_162, i64 20), ptr %1749, align 16
  call void @llvm.lifetime.start.p0(ptr %171) #5
  store i32 1, ptr %171, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %172) #5
  store i32 -1, ptr %172, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %173) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %173, ptr align 16 @__const.func_8.l_400, i64 960, i1 false)
  call void @llvm.lifetime.start.p0(ptr %174) #5
  store ptr @g_283, ptr %174, align 8, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %175) #5
  call void @llvm.lifetime.start.p0(ptr %176) #5
  call void @llvm.lifetime.start.p0(ptr %177) #5
  store i16 0, ptr %177, align 2, !tbaa !27
  call void @llvm.lifetime.start.p0(ptr %178) #5
  store ptr @g_362, ptr %178, align 8, !tbaa !42
  call void @llvm.lifetime.start.p0(ptr %179) #5
  store ptr %16, ptr %179, align 8, !tbaa !48
  call void @llvm.lifetime.start.p0(ptr %180) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %180, ptr align 16 @__const.func_8.l_433, i64 64, i1 false)
  call void @llvm.lifetime.start.p0(ptr %181) #5
  store i64 3846572724086901640, ptr %181, align 8, !tbaa !17
  call void @llvm.lifetime.start.p0(ptr %182) #5
  call void @llvm.lifetime.start.p0(ptr %183) #5
  call void @llvm.lifetime.start.p0(ptr %184) #5
  store i32 0, ptr %182, align 4, !tbaa !9
  br label %1750

1750:                                             ; preds = %1779, %1744
  %1751 = load i32, ptr %182, align 4, !tbaa !9
  %1752 = icmp slt i32 %1751, 3
  br i1 %1752, label %1753, label %1782

1753:                                             ; preds = %1750
  store i32 0, ptr %183, align 4, !tbaa !9
  br label %1754

1754:                                             ; preds = %1775, %1753
  %1755 = load i32, ptr %183, align 4, !tbaa !9
  %1756 = icmp slt i32 %1755, 2
  br i1 %1756, label %1757, label %1778

1757:                                             ; preds = %1754
  store i32 0, ptr %184, align 4, !tbaa !9
  br label %1758

1758:                                             ; preds = %1771, %1757
  %1759 = load i32, ptr %184, align 4, !tbaa !9
  %1760 = icmp slt i32 %1759, 1
  br i1 %1760, label %1761, label %1774

1761:                                             ; preds = %1758
  %1762 = load i32, ptr %182, align 4, !tbaa !9
  %1763 = sext i32 %1762 to i64
  %1764 = getelementptr inbounds [3 x [2 x [1 x ptr]]], ptr %175, i64 0, i64 %1763
  %1765 = load i32, ptr %183, align 4, !tbaa !9
  %1766 = sext i32 %1765 to i64
  %1767 = getelementptr inbounds [2 x [1 x ptr]], ptr %1764, i64 0, i64 %1766
  %1768 = load i32, ptr %184, align 4, !tbaa !9
  %1769 = sext i32 %1768 to i64
  %1770 = getelementptr inbounds [1 x ptr], ptr %1767, i64 0, i64 %1769
  store ptr %172, ptr %1770, align 8, !tbaa !46
  br label %1771

1771:                                             ; preds = %1761
  %1772 = load i32, ptr %184, align 4, !tbaa !9
  %1773 = add nsw i32 %1772, 1
  store i32 %1773, ptr %184, align 4, !tbaa !9
  br label %1758, !llvm.loop !88

1774:                                             ; preds = %1758
  br label %1775

1775:                                             ; preds = %1774
  %1776 = load i32, ptr %183, align 4, !tbaa !9
  %1777 = add nsw i32 %1776, 1
  store i32 %1777, ptr %183, align 4, !tbaa !9
  br label %1754, !llvm.loop !89

1778:                                             ; preds = %1754
  br label %1779

1779:                                             ; preds = %1778
  %1780 = load i32, ptr %182, align 4, !tbaa !9
  %1781 = add nsw i32 %1780, 1
  store i32 %1781, ptr %182, align 4, !tbaa !9
  br label %1750, !llvm.loop !90

1782:                                             ; preds = %1750
  store i32 0, ptr %182, align 4, !tbaa !9
  br label %1783

1783:                                             ; preds = %1801, %1782
  %1784 = load i32, ptr %182, align 4, !tbaa !9
  %1785 = icmp slt i32 %1784, 2
  br i1 %1785, label %1786, label %1804

1786:                                             ; preds = %1783
  store i32 0, ptr %183, align 4, !tbaa !9
  br label %1787

1787:                                             ; preds = %1797, %1786
  %1788 = load i32, ptr %183, align 4, !tbaa !9
  %1789 = icmp slt i32 %1788, 2
  br i1 %1789, label %1790, label %1800

1790:                                             ; preds = %1787
  %1791 = load i32, ptr %182, align 4, !tbaa !9
  %1792 = sext i32 %1791 to i64
  %1793 = getelementptr inbounds [2 x [2 x i16]], ptr %176, i64 0, i64 %1792
  %1794 = load i32, ptr %183, align 4, !tbaa !9
  %1795 = sext i32 %1794 to i64
  %1796 = getelementptr inbounds [2 x i16], ptr %1793, i64 0, i64 %1795
  store i16 0, ptr %1796, align 2, !tbaa !27
  br label %1797

1797:                                             ; preds = %1790
  %1798 = load i32, ptr %183, align 4, !tbaa !9
  %1799 = add nsw i32 %1798, 1
  store i32 %1799, ptr %183, align 4, !tbaa !9
  br label %1787, !llvm.loop !91

1800:                                             ; preds = %1787
  br label %1801

1801:                                             ; preds = %1800
  %1802 = load i32, ptr %182, align 4, !tbaa !9
  %1803 = add nsw i32 %1802, 1
  store i32 %1803, ptr %182, align 4, !tbaa !9
  br label %1783, !llvm.loop !92

1804:                                             ; preds = %1783
  %1805 = load i16, ptr %169, align 2, !tbaa !27
  %1806 = zext i16 %1805 to i32
  %1807 = icmp ne i32 %1806, 0
  br i1 %1807, label %1808, label %1865

1808:                                             ; preds = %1804
  %1809 = getelementptr inbounds [3 x [5 x [3 x i16]]], ptr %29, i64 0, i64 0
  %1810 = getelementptr inbounds [5 x [3 x i16]], ptr %1809, i64 0, i64 4
  %1811 = getelementptr inbounds [3 x i16], ptr %1810, i64 0, i64 2
  %1812 = load i16, ptr %1811, align 4, !tbaa !27
  %1813 = load i32, ptr %30, align 4, !tbaa !9
  %1814 = add i32 %1813, -1
  store i32 %1814, ptr %30, align 4, !tbaa !9
  %1815 = xor i32 %1813, -1
  %1816 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 5
  %1817 = getelementptr inbounds [4 x i32], ptr %1816, i64 0, i64 0
  store i32 %1815, ptr %1817, align 16, !tbaa !9
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %185, ptr align 4 getelementptr inbounds nuw (i8, ptr @g_404, i64 60), i64 4, i1 true), !tbaa.struct !45
  %1818 = load volatile ptr, ptr @g_411, align 16, !tbaa !50
  %1819 = icmp ne ptr %1818, null
  %1820 = zext i1 %1819 to i32
  %1821 = sext i32 %1820 to i64
  %1822 = load i32, ptr @g_32, align 4, !tbaa !9
  %1823 = zext i32 %1822 to i64
  %1824 = load ptr, ptr %174, align 8, !tbaa !54
  %1825 = load i64, ptr %1824, align 8, !tbaa !17
  %1826 = or i64 %1825, %1823
  store i64 %1826, ptr %1824, align 8, !tbaa !17
  %1827 = call i64 @safe_div_func_uint64_t_u_u(i64 noundef %1821, i64 noundef %1826)
  %1828 = trunc i64 %1827 to i32
  %1829 = load i32, ptr @g_18, align 4, !tbaa !9
  %1830 = load i32, ptr %11, align 4, !tbaa !9
  %1831 = trunc i32 %1830 to i16
  %1832 = load i8, ptr @g_73, align 8, !tbaa !16
  %1833 = zext i8 %1832 to i64
  %1834 = xor i64 1, %1833
  %1835 = trunc i64 %1834 to i16
  %1836 = call zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext %1831, i16 noundef zeroext %1835)
  %1837 = zext i16 %1836 to i64
  %1838 = icmp eq i64 %1837, 3
  %1839 = zext i1 %1838 to i32
  %1840 = sext i32 %1839 to i64
  %1841 = load i32, ptr %22, align 4, !tbaa !9
  %1842 = sext i32 %1841 to i64
  %1843 = call i64 @safe_sub_func_int64_t_s_s(i64 noundef %1840, i64 noundef %1842)
  %1844 = load i32, ptr %11, align 4, !tbaa !9
  %1845 = sext i32 %1844 to i64
  %1846 = or i64 %1843, %1845
  %1847 = trunc i64 %1846 to i16
  %1848 = load i32, ptr %11, align 4, !tbaa !9
  %1849 = trunc i32 %1848 to i16
  %1850 = call signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %1847, i16 noundef signext %1849)
  %1851 = sext i16 %1850 to i32
  %1852 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 7
  %1853 = getelementptr inbounds [4 x i32], ptr %1852, i64 0, i64 2
  store i32 %1851, ptr %1853, align 8, !tbaa !9
  store i32 %1851, ptr %23, align 4, !tbaa !9
  %1854 = call i32 @safe_mod_func_int32_t_s_s(i32 noundef %1828, i32 noundef %1851)
  %1855 = trunc i32 %1854 to i8
  %1856 = load i32, ptr %11, align 4, !tbaa !9
  %1857 = trunc i32 %1856 to i8
  %1858 = call signext i8 @safe_mod_func_int8_t_s_s(i8 noundef signext %1855, i8 noundef signext %1857)
  %1859 = load ptr, ptr @g_201, align 8, !tbaa !42
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %186, ptr align 2 %1859, i64 2, i1 true), !tbaa.struct !44
  %1860 = getelementptr inbounds [2 x [2 x i16]], ptr %176, i64 0, i64 0
  %1861 = getelementptr inbounds [2 x i16], ptr %1860, i64 0, i64 0
  %1862 = load i16, ptr %1861, align 2, !tbaa !27
  %1863 = sext i16 %1862 to i64
  %1864 = icmp sge i64 -3, %1863
  br label %1865

1865:                                             ; preds = %1808, %1804
  %1866 = phi i1 [ false, %1804 ], [ %1864, %1808 ]
  %1867 = zext i1 %1866 to i32
  store i32 %1867, ptr %22, align 4, !tbaa !9
  %1868 = load i16, ptr %177, align 2, !tbaa !27
  %1869 = add i16 %1868, 1
  store i16 %1869, ptr %177, align 2, !tbaa !27
  %1870 = load i32, ptr %31, align 4, !tbaa !9
  %1871 = add i32 %1870, -1
  store i32 %1871, ptr %31, align 4, !tbaa !9
  %1872 = load i16, ptr %32, align 2, !tbaa !27
  %1873 = zext i16 %1872 to i32
  %1874 = xor i32 %1873, %1870
  %1875 = trunc i32 %1874 to i16
  store i16 %1875, ptr %32, align 2, !tbaa !27
  %1876 = zext i16 %1875 to i32
  store i32 %1876, ptr %22, align 4, !tbaa !9
  %1877 = load i32, ptr %11, align 4, !tbaa !9
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %187, ptr align 8 @g_430, i64 8, i1 true), !tbaa.struct !93
  %1878 = load ptr, ptr %178, align 8, !tbaa !42
  %1879 = load ptr, ptr @g_201, align 8, !tbaa !42
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %1878, ptr align 2 %1879, i64 2, i1 true), !tbaa.struct !44
  %1880 = load ptr, ptr %179, align 8, !tbaa !48
  %1881 = icmp ne ptr %16, %1880
  %1882 = zext i1 %1881 to i32
  %1883 = trunc i32 %1882 to i16
  %1884 = icmp ne ptr null, %27
  %1885 = zext i1 %1884 to i32
  %1886 = trunc i32 %1885 to i16
  %1887 = call zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %1883, i16 noundef zeroext %1886)
  %1888 = zext i16 %1887 to i32
  %1889 = icmp sle i32 %1876, %1888
  %1890 = zext i1 %1889 to i32
  %1891 = getelementptr inbounds [8 x [4 x i32]], ptr %24, i64 0, i64 2
  %1892 = getelementptr inbounds [4 x i32], ptr %1891, i64 0, i64 0
  %1893 = load i32, ptr %1892, align 16, !tbaa !9
  %1894 = or i32 %1893, %1890
  store i32 %1894, ptr %1892, align 16, !tbaa !9
  store i32 %1894, ptr %23, align 4, !tbaa !9
  %1895 = sext i32 %1894 to i64
  %1896 = load i64, ptr %181, align 8, !tbaa !17
  %1897 = and i64 %1896, %1895
  store i64 %1897, ptr %181, align 8, !tbaa !17
  %1898 = xor i64 %1897, 233
  %1899 = trunc i64 %1898 to i32
  store i32 %1899, ptr %33, align 4, !tbaa !9
  store ptr @g_161, ptr @g_436, align 8, !tbaa !69
  call void @llvm.lifetime.end.p0(ptr %184) #5
  call void @llvm.lifetime.end.p0(ptr %183) #5
  call void @llvm.lifetime.end.p0(ptr %182) #5
  call void @llvm.lifetime.end.p0(ptr %181) #5
  call void @llvm.lifetime.end.p0(ptr %180) #5
  call void @llvm.lifetime.end.p0(ptr %179) #5
  call void @llvm.lifetime.end.p0(ptr %178) #5
  call void @llvm.lifetime.end.p0(ptr %177) #5
  call void @llvm.lifetime.end.p0(ptr %176) #5
  call void @llvm.lifetime.end.p0(ptr %175) #5
  call void @llvm.lifetime.end.p0(ptr %174) #5
  call void @llvm.lifetime.end.p0(ptr %173) #5
  call void @llvm.lifetime.end.p0(ptr %172) #5
  call void @llvm.lifetime.end.p0(ptr %171) #5
  call void @llvm.lifetime.end.p0(ptr %170) #5
  call void @llvm.lifetime.end.p0(ptr %169) #5
  br label %1900

1900:                                             ; preds = %1865
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %6, ptr align 2 %17, i64 2, i1 false), !tbaa.struct !44
  store i32 1, ptr %96, align 4
  br label %1901

1901:                                             ; preds = %1900, %1743, %1276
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
  call void @llvm.lifetime.end.p0(ptr %18) #5
  call void @llvm.lifetime.end.p0(ptr %17) #5
  call void @llvm.lifetime.end.p0(ptr %16) #5
  call void @llvm.lifetime.end.p0(ptr %15) #5
  call void @llvm.lifetime.end.p0(ptr %14) #5
  call void @llvm.lifetime.end.p0(ptr %13) #5
  call void @llvm.lifetime.end.p0(ptr %12) #5
  %1902 = getelementptr inbounds nuw %union.U2, ptr %6, i32 0, i32 0
  %1903 = load i16, ptr %1902, align 2
  ret i16 %1903

1904:                                             ; preds = %1480, %1029, %981, %873
  unreachable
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
define internal zeroext i16 @safe_lshift_func_uint16_t_u_u(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %13, label %7

7:                                                ; preds = %2
  %8 = load i16, ptr %3, align 2, !tbaa !27
  %9 = zext i16 %8 to i32
  %10 = load i32, ptr %4, align 4, !tbaa !9
  %11 = ashr i32 65535, %10
  %12 = icmp sgt i32 %9, %11
  br i1 %12, label %13, label %16

13:                                               ; preds = %7, %2
  %14 = load i16, ptr %3, align 2, !tbaa !27
  %15 = zext i16 %14 to i32
  br label %21

16:                                               ; preds = %7
  %17 = load i16, ptr %3, align 2, !tbaa !27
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
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i16 %1, ptr %4, align 2, !tbaa !27
  %5 = load i16, ptr %3, align 2, !tbaa !27
  %6 = sext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !27
  %8 = sext i16 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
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
define internal zeroext i16 @safe_mul_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i16 %1, ptr %4, align 2, !tbaa !27
  %5 = load i16, ptr %3, align 2, !tbaa !27
  %6 = zext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !27
  %8 = zext i16 %7 to i32
  %9 = mul i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_mod_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i16 %1, ptr %4, align 2, !tbaa !27
  %5 = load i16, ptr %4, align 2, !tbaa !27
  %6 = zext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !27
  %10 = zext i16 %9 to i32
  br label %17

11:                                               ; preds = %2
  %12 = load i16, ptr %3, align 2, !tbaa !27
  %13 = zext i16 %12 to i32
  %14 = load i16, ptr %4, align 2, !tbaa !27
  %15 = zext i16 %14 to i32
  %16 = srem i32 %13, %15
  br label %17

17:                                               ; preds = %11, %8
  %18 = phi i32 [ %10, %8 ], [ %16, %11 ]
  %19 = trunc i32 %18 to i16
  ret i16 %19
}

; Function Attrs: nounwind sspstrong uwtable
define internal zeroext i16 @safe_sub_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i16 %1, ptr %4, align 2, !tbaa !27
  %5 = load i16, ptr %3, align 2, !tbaa !27
  %6 = zext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !27
  %8 = zext i16 %7 to i32
  %9 = sub nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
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
define internal signext i16 @safe_mod_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i16 %1, ptr %4, align 2, !tbaa !27
  %5 = load i16, ptr %4, align 2, !tbaa !27
  %6 = sext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !27
  %10 = sext i16 %9 to i32
  %11 = icmp eq i32 %10, -32768
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i16, ptr %4, align 2, !tbaa !27
  %14 = sext i16 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i16, ptr %3, align 2, !tbaa !27
  %18 = sext i16 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i16, ptr %3, align 2, !tbaa !27
  %21 = sext i16 %20 to i32
  %22 = load i16, ptr %4, align 2, !tbaa !27
  %23 = sext i16 %22 to i32
  %24 = srem i32 %21, %23
  br label %25

25:                                               ; preds = %19, %16
  %26 = phi i32 [ %18, %16 ], [ %24, %19 ]
  %27 = trunc i32 %26 to i16
  ret i16 %27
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
define internal signext i16 @safe_lshift_func_int16_t_s_u(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !27
  %6 = sext i16 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %17, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp uge i32 %9, 32
  br i1 %10, label %17, label %11

11:                                               ; preds = %8
  %12 = load i16, ptr %3, align 2, !tbaa !27
  %13 = sext i16 %12 to i32
  %14 = load i32, ptr %4, align 4, !tbaa !9
  %15 = ashr i32 32767, %14
  %16 = icmp sgt i32 %13, %15
  br i1 %16, label %17, label %20

17:                                               ; preds = %11, %8, %2
  %18 = load i16, ptr %3, align 2, !tbaa !27
  %19 = sext i16 %18 to i32
  br label %25

20:                                               ; preds = %11
  %21 = load i16, ptr %3, align 2, !tbaa !27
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
define internal signext i16 @safe_div_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i16 %1, ptr %4, align 2, !tbaa !27
  %5 = load i16, ptr %4, align 2, !tbaa !27
  %6 = sext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %16, label %8

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !27
  %10 = sext i16 %9 to i32
  %11 = icmp eq i32 %10, -32768
  br i1 %11, label %12, label %19

12:                                               ; preds = %8
  %13 = load i16, ptr %4, align 2, !tbaa !27
  %14 = sext i16 %13 to i32
  %15 = icmp eq i32 %14, -1
  br i1 %15, label %16, label %19

16:                                               ; preds = %12, %2
  %17 = load i16, ptr %3, align 2, !tbaa !27
  %18 = sext i16 %17 to i32
  br label %25

19:                                               ; preds = %12, %8
  %20 = load i16, ptr %3, align 2, !tbaa !27
  %21 = sext i16 %20 to i32
  %22 = load i16, ptr %4, align 2, !tbaa !27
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
define internal signext i16 @safe_lshift_func_int16_t_s_s(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !27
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
  %15 = load i16, ptr %3, align 2, !tbaa !27
  %16 = sext i16 %15 to i32
  %17 = load i32, ptr %4, align 4, !tbaa !9
  %18 = ashr i32 32767, %17
  %19 = icmp sgt i32 %16, %18
  br i1 %19, label %20, label %23

20:                                               ; preds = %14, %11, %8, %2
  %21 = load i16, ptr %3, align 2, !tbaa !27
  %22 = sext i16 %21 to i32
  br label %28

23:                                               ; preds = %14
  %24 = load i16, ptr %3, align 2, !tbaa !27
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
define internal zeroext i16 @safe_unary_minus_func_uint16_t_u(i16 noundef zeroext %0) #0 {
  %2 = alloca i16, align 2
  store i16 %0, ptr %2, align 2, !tbaa !27
  %3 = load i16, ptr %2, align 2, !tbaa !27
  %4 = zext i16 %3 to i32
  %5 = sub nsw i32 0, %4
  %6 = trunc i32 %5 to i16
  ret i16 %6
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nounwind sspstrong uwtable
define internal signext i16 @safe_rshift_func_int16_t_s_s(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !27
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
  %15 = load i16, ptr %3, align 2, !tbaa !27
  %16 = sext i16 %15 to i32
  br label %22

17:                                               ; preds = %11
  %18 = load i16, ptr %3, align 2, !tbaa !27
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
define internal signext i16 @safe_mul_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i16 %1, ptr %4, align 2, !tbaa !27
  %5 = load i16, ptr %3, align 2, !tbaa !27
  %6 = sext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !27
  %8 = sext i16 %7 to i32
  %9 = mul nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
}

; Function Attrs: nounwind sspstrong uwtable
define internal i64 @safe_add_func_int64_t_s_s(i64 noundef %0, i64 noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !17
  store i64 %1, ptr %4, align 8, !tbaa !17
  %5 = load i64, ptr %3, align 8, !tbaa !17
  %6 = icmp sgt i64 %5, 0
  br i1 %6, label %7, label %15

7:                                                ; preds = %2
  %8 = load i64, ptr %4, align 8, !tbaa !17
  %9 = icmp sgt i64 %8, 0
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load i64, ptr %3, align 8, !tbaa !17
  %12 = load i64, ptr %4, align 8, !tbaa !17
  %13 = sub nsw i64 9223372036854775807, %12
  %14 = icmp sgt i64 %11, %13
  br i1 %14, label %26, label %15

15:                                               ; preds = %10, %7, %2
  %16 = load i64, ptr %3, align 8, !tbaa !17
  %17 = icmp slt i64 %16, 0
  br i1 %17, label %18, label %28

18:                                               ; preds = %15
  %19 = load i64, ptr %4, align 8, !tbaa !17
  %20 = icmp slt i64 %19, 0
  br i1 %20, label %21, label %28

21:                                               ; preds = %18
  %22 = load i64, ptr %3, align 8, !tbaa !17
  %23 = load i64, ptr %4, align 8, !tbaa !17
  %24 = sub nsw i64 -9223372036854775808, %23
  %25 = icmp slt i64 %22, %24
  br i1 %25, label %26, label %28

26:                                               ; preds = %21, %10
  %27 = load i64, ptr %3, align 8, !tbaa !17
  br label %32

28:                                               ; preds = %21, %18, %15
  %29 = load i64, ptr %3, align 8, !tbaa !17
  %30 = load i64, ptr %4, align 8, !tbaa !17
  %31 = add nsw i64 %29, %30
  br label %32

32:                                               ; preds = %28, %26
  %33 = phi i64 [ %27, %26 ], [ %31, %28 ]
  ret i64 %33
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
define internal signext i16 @safe_rshift_func_int16_t_s_u(i16 noundef signext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i16, ptr %3, align 2, !tbaa !27
  %6 = sext i16 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %11, label %8

8:                                                ; preds = %2
  %9 = load i32, ptr %4, align 4, !tbaa !9
  %10 = icmp uge i32 %9, 32
  br i1 %10, label %11, label %14

11:                                               ; preds = %8, %2
  %12 = load i16, ptr %3, align 2, !tbaa !27
  %13 = sext i16 %12 to i32
  br label %19

14:                                               ; preds = %8
  %15 = load i16, ptr %3, align 2, !tbaa !27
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
define internal zeroext i16 @safe_div_func_uint16_t_u_u(i16 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i16 %1, ptr %4, align 2, !tbaa !27
  %5 = load i16, ptr %4, align 2, !tbaa !27
  %6 = zext i16 %5 to i32
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i16, ptr %3, align 2, !tbaa !27
  %10 = zext i16 %9 to i32
  br label %17

11:                                               ; preds = %2
  %12 = load i16, ptr %3, align 2, !tbaa !27
  %13 = zext i16 %12 to i32
  %14 = load i16, ptr %4, align 2, !tbaa !27
  %15 = zext i16 %14 to i32
  %16 = sdiv i32 %13, %15
  br label %17

17:                                               ; preds = %11, %8
  %18 = phi i32 [ %10, %8 ], [ %16, %11 ]
  %19 = trunc i32 %18 to i16
  ret i16 %19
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
define internal zeroext i16 @safe_rshift_func_uint16_t_u_s(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %10, label %7

7:                                                ; preds = %2
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = icmp sge i32 %8, 32
  br i1 %9, label %10, label %13

10:                                               ; preds = %7, %2
  %11 = load i16, ptr %3, align 2, !tbaa !27
  %12 = zext i16 %11 to i32
  br label %18

13:                                               ; preds = %7
  %14 = load i16, ptr %3, align 2, !tbaa !27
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
define internal signext i16 @safe_add_func_int16_t_s_s(i16 noundef signext %0, i16 noundef signext %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i16 %1, ptr %4, align 2, !tbaa !27
  %5 = load i16, ptr %3, align 2, !tbaa !27
  %6 = sext i16 %5 to i32
  %7 = load i16, ptr %4, align 2, !tbaa !27
  %8 = sext i16 %7 to i32
  %9 = add nsw i32 %6, %8
  %10 = trunc i32 %9 to i16
  ret i16 %10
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
define internal zeroext i16 @safe_rshift_func_uint16_t_u_u(i16 noundef zeroext %0, i32 noundef %1) #0 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !27
  store i32 %1, ptr %4, align 4, !tbaa !9
  %5 = load i32, ptr %4, align 4, !tbaa !9
  %6 = icmp uge i32 %5, 32
  br i1 %6, label %7, label %10

7:                                                ; preds = %2
  %8 = load i16, ptr %3, align 2, !tbaa !27
  %9 = zext i16 %8 to i32
  br label %15

10:                                               ; preds = %2
  %11 = load i16, ptr %3, align 2, !tbaa !27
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
!16 = !{!7, !7, i64 0}
!17 = !{!18, !18, i64 0}
!18 = !{!"long", !7, i64 0}
!19 = !{!20, !6, i64 0}
!20 = !{!"S0", !6, i64 0, !7, i64 4, !6, i64 8, !6, i64 12, !6, i64 16, !6, i64 20, !6, i64 21, !6, i64 24}
!21 = !{!20, !7, i64 4}
!22 = distinct !{!22, !23}
!23 = !{!"llvm.loop.mustprogress"}
!24 = distinct !{!24, !23}
!25 = distinct !{!25, !23}
!26 = distinct !{!26, !23}
!27 = !{!28, !28, i64 0}
!28 = !{!"short", !7, i64 0}
!29 = distinct !{!29, !23}
!30 = distinct !{!30, !23}
!31 = distinct !{!31, !23}
!32 = distinct !{!32, !23}
!33 = distinct !{!33, !23}
!34 = distinct !{!34, !23}
!35 = distinct !{!35, !23}
!36 = distinct !{!36, !23}
!37 = distinct !{!37, !23}
!38 = !{!39, !39, i64 0}
!39 = !{!"p1 _ZTS2U3", !13, i64 0}
!40 = !{!41, !41, i64 0}
!41 = !{!"p2 _ZTS2U3", !12, i64 0}
!42 = !{!43, !43, i64 0}
!43 = !{!"p1 _ZTS2U2", !13, i64 0}
!44 = !{i64 0, i64 2, !16}
!45 = !{i64 0, i64 4, !16}
!46 = !{!47, !47, i64 0}
!47 = !{!"p1 int", !13, i64 0}
!48 = !{!49, !49, i64 0}
!49 = !{!"p2 int", !12, i64 0}
!50 = !{!51, !51, i64 0}
!51 = !{!"p1 short", !13, i64 0}
!52 = !{!53, !53, i64 0}
!53 = !{!"p2 _ZTS2U2", !12, i64 0}
!54 = !{!55, !55, i64 0}
!55 = !{!"p1 long", !13, i64 0}
!56 = !{i64 0, i64 4, !9, i64 4, i64 1, !16, i64 8, i64 8, !16, i64 16, i64 8, !16, i64 24, i64 2, !16}
!57 = !{!58, !58, i64 0}
!58 = !{!"p1 _ZTS2U1", !13, i64 0}
!59 = distinct !{!59, !23}
!60 = !{!61, !61, i64 0}
!61 = !{!"p3 int", !62, i64 0}
!62 = !{!"any p3 pointer", !12, i64 0}
!63 = distinct !{!63, !23}
!64 = distinct !{!64, !23}
!65 = distinct !{!65, !23}
!66 = distinct !{!66, !23}
!67 = distinct !{!67, !23}
!68 = distinct !{!68, !23}
!69 = !{!70, !70, i64 0}
!70 = !{!"p2 _ZTS2U1", !12, i64 0}
!71 = distinct !{!71, !23}
!72 = distinct !{!72, !23}
!73 = distinct !{!73, !23}
!74 = distinct !{!74, !23}
!75 = distinct !{!75, !23}
!76 = distinct !{!76, !23}
!77 = !{!78, !78, i64 0}
!78 = !{!"p1 _ZTS2S0", !13, i64 0}
!79 = !{i64 0, i64 56, !16}
!80 = distinct !{!80, !23}
!81 = distinct !{!81, !23}
!82 = distinct !{!82, !23}
!83 = distinct !{!83, !23}
!84 = !{!85, !85, i64 0}
!85 = !{!"p2 _ZTS2S0", !12, i64 0}
!86 = distinct !{!86, !23}
!87 = distinct !{!87, !23}
!88 = distinct !{!88, !23}
!89 = distinct !{!89, !23}
!90 = distinct !{!90, !23}
!91 = distinct !{!91, !23}
!92 = distinct !{!92, !23}
!93 = !{i64 0, i64 8, !16}
