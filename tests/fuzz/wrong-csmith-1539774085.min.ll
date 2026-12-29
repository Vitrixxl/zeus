; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-66845-6/case.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%union.U3.0 = type { i64 }

@.str = constant [2 x i8] c"1\00", align 1
@.str.1 = constant [5 x i8] c"g_10\00", align 1
@.str.2 = constant [5 x i8] c"g_13\00", align 1
@g_29 = global i1 false, align 1
@.str.3 = constant [5 x i8] c"g_29\00", align 1
@.str.4 = constant [11 x i8] c"g_40[i][j]\00", align 1
@.str.5 = constant [18 x i8] c"index = [%d][%d]\0A\00", align 1
@g_42 = global i32 -238497262, align 4
@.str.6 = constant [5 x i8] c"g_42\00", align 1
@.str.7 = constant [5 x i8] c"g_44\00", align 1
@g_46 = global i32 -1848820626, align 4
@.str.8 = constant [5 x i8] c"g_46\00", align 1
@g_63 = global i1 false, align 4
@.str.9 = constant [5 x i8] c"g_63\00", align 1
@.str.10 = constant [8 x i8] c"g_72[i]\00", align 1
@.str.11 = constant [14 x i8] c"index = [%d]\0A\00", align 1
@.str.12 = constant [5 x i8] c"g_79\00", align 1
@.str.13 = constant [5 x i8] c"g_83\00", align 1
@g_86 = global i1 false, align 8
@.str.14 = constant [5 x i8] c"g_86\00", align 1
@g_88 = global i16 -31944, align 2
@.str.15 = constant [5 x i8] c"g_88\00", align 1
@g_91 = global i32 -10, align 4
@.str.16 = constant [5 x i8] c"g_91\00", align 1
@g_92 = global i64 -1, align 8
@.str.17 = constant [5 x i8] c"g_92\00", align 1
@.str.18 = constant [5 x i8] c"g_98\00", align 1
@.str.19 = constant [5 x i8] c"g_99\00", align 1
@g_101 = global i32 -362560403, align 4
@.str.20 = constant [6 x i8] c"g_101\00", align 1
@.str.21 = constant [6 x i8] c"g_104\00", align 1
@.str.22 = constant [6 x i8] c"g_105\00", align 1
@g_138 = global i32 -1874193891, align 4
@.str.23 = constant [6 x i8] c"g_138\00", align 1
@.str.24 = constant [6 x i8] c"g_211\00", align 1
@.str.25 = constant [12 x i8] c"g_283.f0.f0\00", align 1
@.str.26 = constant [12 x i8] c"g_283.f0.f1\00", align 1
@.str.27 = constant [12 x i8] c"g_283.f0.f2\00", align 1
@.str.28 = constant [12 x i8] c"g_283.f0.f3\00", align 1
@.str.29 = constant [12 x i8] c"g_283.f0.f4\00", align 1
@.str.30 = constant [12 x i8] c"g_283.f0.f5\00", align 1
@.str.31 = constant [12 x i8] c"g_283.f0.f6\00", align 1
@.str.32 = constant [12 x i8] c"g_283.f0.f7\00", align 1
@.str.33 = constant [12 x i8] c"g_283.f0.f8\00", align 1
@.str.34 = constant [12 x i8] c"g_283.f0.f9\00", align 1
@.str.35 = constant [6 x i8] c"g_317\00", align 1
@g_362 = constant [7 x [8 x i32]] [[8 x i32] [i32 1, i32 -1190240285, i32 355678279, i32 1577465494, i32 1577465494, i32 355678279, i32 -1190240285, i32 1], [8 x i32] [i32 1015644081, i32 1577465494, i32 -10, i32 2133696763, i32 1577465494, i32 2133696763, i32 -10, i32 1577465494], [8 x i32] [i32 1, i32 -10, i32 1015644081, i32 1, i32 2133696763, i32 2133696763, i32 1, i32 1015644081], [8 x i32] [i32 1015644081, i32 1015644081, i32 1577465494, i32 -10, i32 2133696763, i32 1577465494, i32 2133696763, i32 -10], [8 x i32] [i32 -1589482786, i32 -10, i32 -1589482786, i32 -1, i32 -10, i32 355678279, i32 355678279, i32 -10], [8 x i32] [i32 -10, i32 355678279, i32 355678279, i32 -10, i32 -1, i32 -1589482786, i32 -10, i32 -1589482786], [8 x i32] [i32 -10, i32 2133696763, i32 1577465494, i32 2133696763, i32 -10, i32 1577465494, i32 1015644081, i32 1015644081]], align 16
@.str.36 = constant [12 x i8] c"g_362[i][j]\00", align 1
@.str.37 = constant [6 x i8] c"g_380\00", align 1
@.str.38 = constant [6 x i8] c"g_393\00", align 1
@.str.39 = constant [6 x i8] c"g_402\00", align 1
@.str.40 = constant [6 x i8] c"g_403\00", align 1
@.str.41 = constant [6 x i8] c"g_404\00", align 1
@g_425 = constant [5 x [10 x [5 x i32]]] [[10 x [5 x i32]] [[5 x i32] [i32 6, i32 -1, i32 1154954062, i32 1707279093, i32 236717475], [5 x i32] [i32 -1, i32 -1510206962, i32 -5, i32 -444540866, i32 -109539654], [5 x i32] [i32 -1, i32 -1038143150, i32 105739958, i32 1707279093, i32 1757456861], [5 x i32] [i32 -246643453, i32 0, i32 1613894526, i32 -3, i32 -280645517], [5 x i32] [i32 1, i32 2, i32 -575217843, i32 -1403429848, i32 -1], [5 x i32] [i32 0, i32 3, i32 -280645517, i32 -8, i32 -6], [5 x i32] [i32 1, i32 1154954062, i32 -1267408708, i32 -3, i32 -126980661], [5 x i32] [i32 -1, i32 -830819241, i32 9, i32 -280645517, i32 1454390973], [5 x i32] [i32 1, i32 -1364698956, i32 -1, i32 -1, i32 -1364698956], [5 x i32] [i32 -830819241, i32 1, i32 -231761393, i32 -1, i32 0]], [10 x [5 x i32]] [[5 x i32] [i32 -1, i32 1, i32 0, i32 -1, i32 1], [5 x i32] [i32 282484465, i32 -444540866, i32 1, i32 1613894526, i32 -1432261801], [5 x i32] [i32 -1, i32 -8, i32 1406827673, i32 -1, i32 -3], [5 x i32] [i32 -830819241, i32 1, i32 282484465, i32 -109539654, i32 -1], [5 x i32] [i32 1, i32 -1, i32 -1, i32 6, i32 1], [5 x i32] [i32 -1, i32 9, i32 -258262682, i32 -142870650, i32 -231761393], [5 x i32] [i32 1, i32 -1, i32 196015012, i32 -1, i32 1], [5 x i32] [i32 0, i32 744207987, i32 -142870650, i32 -1621601286, i32 -1621601286], [5 x i32] [i32 1, i32 1766154019, i32 1, i32 -1267408708, i32 4], [5 x i32] [i32 -246643453, i32 -1, i32 -444540866, i32 0, i32 -258262682]], [10 x [5 x i32]] [[5 x i32] [i32 -1, i32 -1465507259, i32 1, i32 -1, i32 0], [5 x i32] [i32 -1, i32 -2, i32 -444540866, i32 -258262682, i32 0], [5 x i32] [i32 6, i32 -62417296, i32 1, i32 2, i32 -575217843], [5 x i32] [i32 -3, i32 -280645517, i32 -142870650, i32 1358793590, i32 -1], [5 x i32] [i32 -1, i32 0, i32 196015012, i32 -1, i32 0], [5 x i32] [i32 -1717821314, i32 -2087818843, i32 -258262682, i32 4, i32 2], [5 x i32] [i32 0, i32 0, i32 -1, i32 7, i32 -1], [5 x i32] [i32 1, i32 -246643453, i32 282484465, i32 -246643453, i32 1], [5 x i32] [i32 1, i32 1757456861, i32 1406827673, i32 -1, i32 1649238385], [5 x i32] [i32 3, i32 -1621601286, i32 1, i32 1454390973, i32 -246643453]], [10 x [5 x i32]] [[5 x i32] [i32 1766154019, i32 -1, i32 0, i32 1757456861, i32 1649238385], [5 x i32] [i32 1375338472, i32 1454390973, i32 -231761393, i32 -1, i32 0], [5 x i32] [i32 0, i32 -1364698956, i32 -1038143150, i32 1920259330, i32 1], [5 x i32] [i32 2, i32 -2087818843, i32 -7, i32 -1717821314, i32 1613894526], [5 x i32] [i32 -1, i32 -1, i32 1, i32 -1, i32 196015012], [5 x i32] [i32 1454390973, i32 -109539654, i32 -142870650, i32 -444540866, i32 -231761393], [5 x i32] [i32 -1, i32 0, i32 -8, i32 -62417296, i32 -8], [5 x i32] [i32 -3, i32 -3, i32 1375338472, i32 -7, i32 -1], [5 x i32] [i32 0, i32 -1, i32 236717475, i32 -3, i32 -1], [5 x i32] [i32 -830819241, i32 2, i32 -109539654, i32 1613894526, i32 3]], [10 x [5 x i32]] [[5 x i32] [i32 196015012, i32 -1, i32 1757456861, i32 -1364698956, i32 1], [5 x i32] [i32 9, i32 -3, i32 -280645517, i32 -1621601286, i32 1], [5 x i32] [i32 105739958, i32 0, i32 -1, i32 1, i32 2], [5 x i32] [i32 -2, i32 -109539654, i32 -6, i32 1081260415, i32 1454446950], [5 x i32] [i32 6, i32 -1, i32 -126980661, i32 -1, i32 -1], [5 x i32] [i32 282484465, i32 -2087818843, i32 1454390973, i32 1, i32 0], [5 x i32] [i32 1154954062, i32 -1364698956, i32 -1364698956, i32 1154954062, i32 0], [5 x i32] [i32 -444540866, i32 -3, i32 0, i32 -514841014, i32 1454390973], [5 x i32] [i32 1, i32 -1038143150, i32 1, i32 1649238385, i32 -62417296], [5 x i32] [i32 -1, i32 1, i32 -1432261801, i32 -514841014, i32 1358793590]]], align 16
@.str.42 = constant [15 x i8] c"g_425[i][j][k]\00", align 1
@.str.43 = constant [22 x i8] c"index = [%d][%d][%d]\0A\00", align 1
@.str.44 = constant [6 x i8] c"g_450\00", align 1
@.str.45 = constant [6 x i8] c"g_465\00", align 1
@.str.46 = constant [6 x i8] c"g_479\00", align 1
@g_485 = constant [5 x [3 x [3 x i8]]] [[3 x [3 x i8]] [[3 x i8] c"\00\01\01", [3 x i8] c"\00\C6J", [3 x i8] c"J\01\F6"], [3 x [3 x i8]] [[3 x i8] c"\01\BD\07", [3 x i8] c"J\06\AA", [3 x i8] zeroinitializer], [3 x [3 x i8]] [[3 x i8] c"\00\00\C6", [3 x i8] c"\01\06\00", [3 x i8] c"\AA\BD\D8"], [3 x [3 x i8]] [[3 x i8] c"\AA\01\00", [3 x i8] c"\01\C6\C6", [3 x i8] c"S\01\00"], [3 x [3 x i8]] [[3 x i8] c"S\00\AA", [3 x i8] c"\01\00\07", [3 x i8] c"\AA\AA\F6"]], align 16
@.str.47 = constant [15 x i8] c"g_485[i][j][k]\00", align 1
@.str.48 = constant [9 x i8] c"g_526.f0\00", align 1
@.str.49 = constant [9 x i8] c"g_526.f1\00", align 1
@.str.50 = constant [9 x i8] c"g_526.f2\00", align 1
@.str.51 = constant [9 x i8] c"g_526.f3\00", align 1
@.str.52 = constant [9 x i8] c"g_526.f4\00", align 1
@.str.53 = constant [9 x i8] c"g_526.f5\00", align 1
@.str.54 = constant [9 x i8] c"g_526.f6\00", align 1
@.str.55 = constant [9 x i8] c"g_526.f7\00", align 1
@.str.56 = constant [9 x i8] c"g_526.f8\00", align 1
@.str.57 = constant [9 x i8] c"g_526.f9\00", align 1
@g_581 = global %union.U3.0 { i64 4 }, align 8
@.str.58 = constant [9 x i8] c"g_581.f1\00", align 1
@.str.59 = constant [9 x i8] c"g_581.f2\00", align 1
@.str.60 = constant [6 x i8] c"g_651\00", align 1
@.str.61 = constant [9 x i8] c"g_663.f0\00", align 1
@.str.62 = constant [9 x i8] c"g_663.f1\00", align 1
@.str.63 = constant [9 x i8] c"g_663.f3\00", align 1
@.str.64 = constant [6 x i8] c"g_675\00", align 1
@.str.65 = constant [6 x i8] c"g_702\00", align 1
@g_732 = constant [4 x [4 x [10 x %union.U3.0]]] [[4 x [10 x %union.U3.0]] [[10 x %union.U3.0] [%union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 -5391682810840667208 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 -1 }, %union.U3.0 { i64 -3281541046435970893 }, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 -3281541046435970893 }, %union.U3.0 { i64 1 }], [10 x %union.U3.0] [%union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 -4924335293260326387 }, %union.U3.0 { i64 -1 }, %union.U3.0 { i64 -1 }, %union.U3.0 { i64 3 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 8 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 3 }, %union.U3.0 { i64 -1 }], [10 x %union.U3.0] [%union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 -4924335293260326387 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 -3281541046435970893 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 -3281541046435970893 }, %union.U3.0 { i64 -1 }], [10 x %union.U3.0] [%union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 -5391682810840667208 }, %union.U3.0 { i64 -1 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 3 }, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 8 }, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 3 }, %union.U3.0 { i64 1 }]], [4 x [10 x %union.U3.0]] [[10 x %union.U3.0] [%union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 -5391682810840667208 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 -1 }, %union.U3.0 { i64 -3281541046435970893 }, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 -3281541046435970893 }, %union.U3.0 { i64 1 }], [10 x %union.U3.0] [%union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 -4924335293260326387 }, %union.U3.0 { i64 -1 }, %union.U3.0 { i64 -1 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 -2011325381539321525 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 1 }], [10 x %union.U3.0] [%union.U3.0 zeroinitializer, %union.U3.0 { i64 -3598667272053251121 }, %union.U3.0 zeroinitializer, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 4030733888485834695 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 1 }], [10 x %union.U3.0] [%union.U3.0 { i64 -3324935318715552723 }, %union.U3.0 { i64 -2 }, %union.U3.0 { i64 -3 }, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 -2011325381539321525 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 -9 }]], [4 x [10 x %union.U3.0]] [[10 x %union.U3.0] [%union.U3.0 zeroinitializer, %union.U3.0 { i64 -2 }, %union.U3.0 zeroinitializer, %union.U3.0 { i64 1 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 4030733888485834695 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 -9 }], [10 x %union.U3.0] [%union.U3.0 { i64 -3324935318715552723 }, %union.U3.0 { i64 -3598667272053251121 }, %union.U3.0 { i64 -3 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 -2011325381539321525 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 1 }], [10 x %union.U3.0] [%union.U3.0 zeroinitializer, %union.U3.0 { i64 -3598667272053251121 }, %union.U3.0 zeroinitializer, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 4030733888485834695 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 1 }], [10 x %union.U3.0] [%union.U3.0 { i64 -3324935318715552723 }, %union.U3.0 { i64 -2 }, %union.U3.0 { i64 -3 }, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 -2011325381539321525 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 -9 }]], [4 x [10 x %union.U3.0]] [[10 x %union.U3.0] [%union.U3.0 zeroinitializer, %union.U3.0 { i64 -2 }, %union.U3.0 zeroinitializer, %union.U3.0 { i64 1 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 4030733888485834695 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 -9 }], [10 x %union.U3.0] [%union.U3.0 { i64 -3324935318715552723 }, %union.U3.0 { i64 -3598667272053251121 }, %union.U3.0 { i64 -3 }, %union.U3.0 { i64 1 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 -2011325381539321525 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 1 }], [10 x %union.U3.0] [%union.U3.0 zeroinitializer, %union.U3.0 { i64 -3598667272053251121 }, %union.U3.0 zeroinitializer, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 6150822970107663352 }, %union.U3.0 { i64 4030733888485834695 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 890789934521054234 }, %union.U3.0 { i64 1 }], [10 x %union.U3.0] [%union.U3.0 { i64 -3324935318715552723 }, %union.U3.0 { i64 -2 }, %union.U3.0 { i64 -3 }, %union.U3.0 { i64 -9 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 -2011325381539321525 }, %union.U3.0 { i64 -8 }, %union.U3.0 { i64 8203621784900776312 }, %union.U3.0 { i64 -9 }]]], align 16
@.str.66 = constant [18 x i8] c"g_732[i][j][k].f1\00", align 1
@.str.67 = constant [18 x i8] c"g_732[i][j][k].f2\00", align 1
@.str.68 = constant [9 x i8] c"g_772.f0\00", align 1
@.str.69 = constant [9 x i8] c"g_772.f1\00", align 1
@.str.70 = constant [9 x i8] c"g_772.f2\00", align 1
@.str.71 = constant [9 x i8] c"g_772.f3\00", align 1
@.str.72 = constant [9 x i8] c"g_772.f4\00", align 1
@.str.73 = constant [9 x i8] c"g_772.f5\00", align 1
@.str.74 = constant [9 x i8] c"g_772.f6\00", align 1
@.str.75 = constant [9 x i8] c"g_772.f7\00", align 1
@.str.76 = constant [9 x i8] c"g_772.f8\00", align 1
@.str.77 = constant [9 x i8] c"g_772.f9\00", align 1
@.str.78 = constant [6 x i8] c"g_826\00", align 1
@.str.79 = constant [6 x i8] c"g_829\00", align 1
@.str.80 = constant [6 x i8] c"g_830\00", align 1
@g_831 = global i32 392303520, align 4
@.str.81 = constant [6 x i8] c"g_831\00", align 1
@.str.82 = constant [6 x i8] c"g_912\00", align 1
@.str.83 = constant [6 x i8] c"g_913\00", align 1
@g_963 = constant [9 x [3 x i32]] [[3 x i32] [i32 -10, i32 3, i32 701457511], [3 x i32] [i32 94245621, i32 94245621, i32 1], [3 x i32] [i32 1861198232, i32 3, i32 3], [3 x i32] [i32 1, i32 1, i32 745432943], [3 x i32] [i32 1861198232, i32 -450192817, i32 1861198232], [3 x i32] [i32 94245621, i32 1, i32 1], [3 x i32] [i32 3, i32 3, i32 1861198232], [3 x i32] [i32 745432943, i32 918848589, i32 918848589], [3 x i32] [i32 1861198232, i32 -10, i32 -450192817]], align 16
@.str.84 = constant [12 x i8] c"g_963[i][j]\00", align 1
@.str.85 = constant [7 x i8] c"g_1001\00", align 1
@.str.86 = constant [7 x i8] c"g_1050\00", align 1
@crc32_context = global i32 -1, align 4
@crc32_tab = global [256 x i32] zeroinitializer, align 16
@.str.95 = constant [36 x i8] c"...checksum after hashing %s : %lX\0A\00", align 1
@g_283.3 = global i1 false, align 4
@.str.100 = constant [15 x i8] c"checksum = %X\0A\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) #0 {
  %3 = icmp eq i32 %0, 2
  br i1 %3, label %4, label %9

4:                                                ; preds = %2
  %5 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %6 = load ptr, ptr %5, align 8, !tbaa !9
  %7 = tail call i32 null(ptr noundef nonnull dereferenceable(1) %6, ptr noundef nonnull dereferenceable(2) @.str) #2
  %8 = icmp ne i32 %7, 0
  %not. = xor i1 %8, true
  %spec.select175 = zext i1 %not. to i32
  br label %9

9:                                                ; preds = %4, %2
  %.not = phi i1 [ true, %2 ], [ %8, %4 ]
  %.0 = phi i32 [ 0, %2 ], [ %spec.select175, %4 ]
  br label %.preheader.i

.preheader.i:                                     ; preds = %.preheader.i, %9
  %indvars.iv.i = phi i64 [ 0, %9 ], [ %indvars.iv.next.i, %.preheader.i ]
  %10 = and i64 %indvars.iv.i, 1
  %.not.i = icmp eq i64 %10, 0
  %11 = trunc nuw nsw i64 %indvars.iv.i to i32
  %12 = lshr i32 %11, 1
  %13 = xor i32 %12, -306674912
  %.1.i = select i1 %.not.i, i32 %12, i32 %13
  %14 = and i32 %.1.i, 1
  %.not.1.i = icmp eq i32 %14, 0
  %15 = lshr i32 %.1.i, 1
  %16 = xor i32 %15, -306674912
  %.1.1.i = select i1 %.not.1.i, i32 %15, i32 %16
  %17 = and i32 %.1.1.i, 1
  %.not.2.i = icmp eq i32 %17, 0
  %18 = lshr i32 %.1.1.i, 1
  %19 = xor i32 %18, -306674912
  %.1.2.i = select i1 %.not.2.i, i32 %18, i32 %19
  %20 = and i32 %.1.2.i, 1
  %.not.3.i = icmp eq i32 %20, 0
  %21 = lshr i32 %.1.2.i, 1
  %22 = xor i32 %21, -306674912
  %.1.3.i = select i1 %.not.3.i, i32 %21, i32 %22
  %23 = and i32 %.1.3.i, 1
  %.not.4.i = icmp eq i32 %23, 0
  %24 = lshr i32 %.1.3.i, 1
  %25 = xor i32 %24, -306674912
  %.1.4.i = select i1 %.not.4.i, i32 %24, i32 %25
  %26 = and i32 %.1.4.i, 1
  %.not.5.i = icmp eq i32 %26, 0
  %27 = lshr i32 %.1.4.i, 1
  %28 = xor i32 %27, -306674912
  %.1.5.i = select i1 %.not.5.i, i32 %27, i32 %28
  %29 = and i32 %.1.5.i, 1
  %.not.6.i = icmp eq i32 %29, 0
  %30 = lshr i32 %.1.5.i, 1
  %31 = xor i32 %30, -306674912
  %.1.6.i = select i1 %.not.6.i, i32 %30, i32 %31
  %32 = and i32 %.1.6.i, 1
  %.not.7.i = icmp eq i32 %32, 0
  %33 = lshr i32 %.1.6.i, 1
  %34 = xor i32 %33, -306674912
  %.1.7.i = select i1 %.not.7.i, i32 %33, i32 %34
  %35 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %indvars.iv.i
  store i32 %.1.7.i, ptr %35, align 4, !tbaa !12
  %indvars.iv.next.i = add nuw nsw i64 %indvars.iv.i, 1
  %exitcond.not.i = icmp eq i64 %indvars.iv.next.i, 256
  br i1 %exitcond.not.i, label %.critedge.i.i, label %.preheader.i, !llvm.loop !13

.critedge.i.i:                                    ; preds = %.preheader.i
  %g_88.promoted.i.i = load i16, ptr @g_88, align 2, !tbaa !15
  %g_92.promoted.i.i = load i64, ptr @g_92, align 8, !tbaa !17
  %g_101.promoted.i.i = load i32, ptr @g_101, align 4
  %.b348 = load i1, ptr @g_29, align 1
  %36 = select i1 %.b348, i32 1, i32 39
  store i32 0, ptr @g_42, align 4, !tbaa !12
  %37 = load i32, ptr @g_46, align 4, !tbaa !12
  %38 = and i32 %37, %36
  store i32 %38, ptr @g_46, align 4, !tbaa !12
  store i32 1, ptr @g_42, align 4, !tbaa !12
  %39 = add i16 %g_88.promoted.i.i, -1
  %40 = add i64 %g_92.promoted.i.i, -1
  %41 = add i32 %g_101.promoted.i.i, 1
  store i32 %41, ptr @g_101, align 4, !tbaa !12
  store i1 true, ptr @g_86, align 8
  store i1 true, ptr @g_63, align 4
  store i32 0, ptr @g_46, align 4, !tbaa !12
  store i16 %39, ptr @g_88, align 2, !tbaa !15
  store i32 0, ptr @g_91, align 4, !tbaa !12
  store i64 %40, ptr @g_92, align 8, !tbaa !17
  store i1 true, ptr @g_29, align 1
  %g_581.promoted97.i.i = load i16, ptr @g_581, align 8, !tbaa !15
  br label %.preheader.i.i

.preheader.i.i:                                   ; preds = %54, %.critedge.i.i
  %storemerge100.i.i = phi i16 [ 20, %.critedge.i.i ], [ %55, %54 ]
  br label %safe_div_func_uint64_t_u_u.exit.i.i

safe_div_func_uint64_t_u_u.exit.i.i:              ; preds = %safe_div_func_uint64_t_u_u.exit.i.i, %.preheader.i.i
  %42 = phi i32 [ %45, %safe_div_func_uint64_t_u_u.exit.i.i ], [ 0, %.preheader.i.i ]
  %43 = icmp sgt i32 %42, 2147483645
  %44 = add nsw i32 %42, 2
  %45 = select i1 %43, i32 %42, i32 %44
  %46 = icmp slt i32 %45, 9
  br i1 %46, label %safe_div_func_uint64_t_u_u.exit.i.i, label %47, !llvm.loop !19

47:                                               ; preds = %safe_div_func_uint64_t_u_u.exit.i.i
  %48 = icmp samesign ugt i16 %storemerge100.i.i, 8
  br i1 %48, label %safe_div_func_uint64_t_u_u.exit.i.i.1, label %func_1.exit

safe_div_func_uint64_t_u_u.exit.i.i.1:            ; preds = %safe_div_func_uint64_t_u_u.exit.i.i.1, %47
  %49 = phi i32 [ %52, %safe_div_func_uint64_t_u_u.exit.i.i.1 ], [ 0, %47 ]
  %50 = icmp sgt i32 %49, 2147483645
  %51 = add nsw i32 %49, 2
  %52 = select i1 %50, i32 %49, i32 %51
  %53 = icmp slt i32 %52, 9
  br i1 %53, label %safe_div_func_uint64_t_u_u.exit.i.i.1, label %54, !llvm.loop !19

54:                                               ; preds = %safe_div_func_uint64_t_u_u.exit.i.i.1
  %55 = add nsw i16 %storemerge100.i.i, -2
  br label %.preheader.i.i

func_1.exit:                                      ; preds = %47
  store i32 %45, ptr @g_46, align 4, !tbaa !12
  store i32 115, ptr @g_91, align 4, !tbaa !12
  store i32 -892463079, ptr @g_42, align 4, !tbaa !12
  %56 = and i16 %g_581.promoted97.i.i, -20807
  store i16 %56, ptr @g_581, align 8, !tbaa !15
  %57 = load i32, ptr @g_831, align 4, !tbaa !12
  %58 = add i32 %57, -1
  store i32 %58, ptr @g_831, align 4, !tbaa !12
  store i32 40166, ptr @g_91, align 4, !tbaa !12
  store i32 -10, ptr @g_42, align 4, !tbaa !12
  tail call fastcc void @transparent_crc(i64 noundef 4294967295, ptr noundef nonnull @.str.1, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 68, ptr noundef nonnull @.str.2, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 0, ptr noundef nonnull @.str.3, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -10, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.critedge, label %59

59:                                               ; preds = %func_1.exit
  %60 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 0, i32 noundef 0)
  tail call fastcc void @transparent_crc(i64 noundef -10, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %61 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 0, i32 noundef 1)
  br label %62

.critedge:                                        ; preds = %func_1.exit
  tail call fastcc void @transparent_crc(i64 noundef -10, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %62

62:                                               ; preds = %.critedge, %59
  tail call fastcc void @transparent_crc(i64 noundef -10, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.critedge285, label %.preheader204.1

.preheader204.1:                                  ; preds = %62
  %63 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 0, i32 noundef 2)
  tail call fastcc void @transparent_crc(i64 noundef 2, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %64 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 1, i32 noundef 0)
  br label %65

.critedge285:                                     ; preds = %62
  tail call fastcc void @transparent_crc(i64 noundef 2, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %65

65:                                               ; preds = %.critedge285, %.preheader204.1
  tail call fastcc void @transparent_crc(i64 noundef 65, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.preheader204.2.critedge, label %66

66:                                               ; preds = %65
  %67 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 1, i32 noundef 1)
  tail call fastcc void @transparent_crc(i64 noundef 2, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %68 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 1, i32 noundef 2)
  br label %.preheader204.2

.preheader204.2.critedge:                         ; preds = %65
  tail call fastcc void @transparent_crc(i64 noundef 2, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %.preheader204.2

.preheader204.2:                                  ; preds = %.preheader204.2.critedge, %66
  tail call fastcc void @transparent_crc(i64 noundef -10, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %.critedge292, label %69

69:                                               ; preds = %.preheader204.2
  %70 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 2, i32 noundef 0)
  tail call fastcc void @transparent_crc(i64 noundef -10, ptr noundef nonnull @.str.4, i32 noundef %.0)
  %71 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 2, i32 noundef 1)
  br label %72

.critedge292:                                     ; preds = %.preheader204.2
  tail call fastcc void @transparent_crc(i64 noundef -10, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br label %72

72:                                               ; preds = %.critedge292, %69
  tail call fastcc void @transparent_crc(i64 noundef -10, ptr noundef nonnull @.str.4, i32 noundef %.0)
  br i1 %.not, label %75, label %73

73:                                               ; preds = %72
  %74 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 2, i32 noundef 2)
  br label %75

75:                                               ; preds = %73, %72
  %76 = load i32, ptr @g_42, align 4, !tbaa !12
  %77 = sext i32 %76 to i64
  tail call fastcc void @transparent_crc(i64 noundef %77, ptr noundef nonnull @.str.6, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.7, i32 noundef %.0)
  %78 = load i32, ptr @g_46, align 4, !tbaa !12
  %79 = sext i32 %78 to i64
  tail call fastcc void @transparent_crc(i64 noundef %79, ptr noundef nonnull @.str.8, i32 noundef %.0)
  %.b345 = load i1, ptr @g_63, align 4
  %80 = select i1 %.b345, i64 7, i64 2797266604
  tail call fastcc void @transparent_crc(i64 noundef %80, ptr noundef nonnull @.str.9, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -18030, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br i1 %.not, label %.critedge296, label %81

81:                                               ; preds = %75
  %82 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 0)
  tail call fastcc void @transparent_crc(i64 noundef -23755, ptr noundef nonnull @.str.10, i32 noundef %.0)
  %83 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 1)
  br label %84

.critedge296:                                     ; preds = %75
  tail call fastcc void @transparent_crc(i64 noundef -23755, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br label %84

84:                                               ; preds = %.critedge296, %81
  tail call fastcc void @transparent_crc(i64 noundef -18030, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br i1 %.not, label %.critedge300, label %85

85:                                               ; preds = %84
  %86 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 2)
  tail call fastcc void @transparent_crc(i64 noundef -18030, ptr noundef nonnull @.str.10, i32 noundef %.0)
  %87 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 3)
  br label %88

.critedge300:                                     ; preds = %84
  tail call fastcc void @transparent_crc(i64 noundef -18030, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br label %88

88:                                               ; preds = %.critedge300, %85
  tail call fastcc void @transparent_crc(i64 noundef -23755, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br i1 %.not, label %.critedge304, label %89

89:                                               ; preds = %88
  %90 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 4)
  tail call fastcc void @transparent_crc(i64 noundef -18030, ptr noundef nonnull @.str.10, i32 noundef %.0)
  %91 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 5)
  br label %92

.critedge304:                                     ; preds = %88
  tail call fastcc void @transparent_crc(i64 noundef -18030, ptr noundef nonnull @.str.10, i32 noundef %.0)
  br label %92

92:                                               ; preds = %.critedge304, %89
  tail call fastcc void @transparent_crc(i64 noundef -5636311694544002696, ptr noundef nonnull @.str.12, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 1, ptr noundef nonnull @.str.13, i32 noundef %.0)
  %.b346 = load i1, ptr @g_86, align 8
  %93 = select i1 %.b346, i64 3, i64 0
  tail call fastcc void @transparent_crc(i64 noundef %93, ptr noundef nonnull @.str.14, i32 noundef %.0)
  %94 = load i16, ptr @g_88, align 2, !tbaa !15
  %95 = zext i16 %94 to i64
  tail call fastcc void @transparent_crc(i64 noundef %95, ptr noundef nonnull @.str.15, i32 noundef %.0)
  %96 = load i32, ptr @g_91, align 4, !tbaa !12
  %97 = zext i32 %96 to i64
  tail call fastcc void @transparent_crc(i64 noundef %97, ptr noundef nonnull @.str.16, i32 noundef %.0)
  %98 = load i64, ptr @g_92, align 8, !tbaa !17
  tail call fastcc void @transparent_crc(i64 noundef %98, ptr noundef nonnull @.str.17, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -4, ptr noundef nonnull @.str.18, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -1550935809, ptr noundef nonnull @.str.19, i32 noundef %.0)
  %99 = load i32, ptr @g_101, align 4, !tbaa !12
  %100 = zext i32 %99 to i64
  tail call fastcc void @transparent_crc(i64 noundef %100, ptr noundef nonnull @.str.20, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 3, ptr noundef nonnull @.str.21, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 176, ptr noundef nonnull @.str.22, i32 noundef %.0)
  %101 = load i32, ptr @g_138, align 4, !tbaa !12
  %102 = zext i32 %101 to i64
  tail call fastcc void @transparent_crc(i64 noundef %102, ptr noundef nonnull @.str.23, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 4294967295, ptr noundef nonnull @.str.24, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.25, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -850237210746459824, ptr noundef nonnull @.str.26, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 3319571153, ptr noundef nonnull @.str.27, i32 noundef %.0)
  %.b = load i1, ptr @g_283.3, align 4
  %103 = select i1 %.b, i64 0, i64 2717178872
  tail call fastcc void @transparent_crc(i64 noundef %103, ptr noundef nonnull @.str.28, i32 noundef %.0)
  %104 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %105 = lshr i32 %104, 8
  %106 = and i32 %104, 255
  %107 = zext nneg i32 %106 to i64
  %108 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %107
  %109 = load i32, ptr %108, align 4, !tbaa !12
  %110 = xor i32 %105, %109
  store i32 %110, ptr @crc32_context, align 4, !tbaa !12
  %111 = lshr i32 %110, 8
  %112 = and i32 %110, 255
  %113 = zext nneg i32 %112 to i64
  %114 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %113
  %115 = load i32, ptr %114, align 4, !tbaa !12
  %116 = xor i32 %111, %115
  store i32 %116, ptr @crc32_context, align 4, !tbaa !12
  %117 = lshr i32 %116, 8
  %118 = and i32 %116, 255
  %119 = zext nneg i32 %118 to i64
  %120 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %119
  %121 = load i32, ptr %120, align 4, !tbaa !12
  %122 = xor i32 %117, %121
  store i32 %122, ptr @crc32_context, align 4, !tbaa !12
  %123 = lshr i32 %122, 8
  %124 = and i32 %122, 255
  %125 = zext nneg i32 %124 to i64
  %126 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %125
  %127 = load i32, ptr %126, align 4, !tbaa !12
  %128 = xor i32 %123, %127
  store i32 %128, ptr @crc32_context, align 4, !tbaa !12
  %129 = lshr i32 %128, 8
  %130 = and i32 %128, 255
  %131 = zext nneg i32 %130 to i64
  %132 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %131
  %133 = load i32, ptr %132, align 4, !tbaa !12
  %134 = xor i32 %129, %133
  store i32 %134, ptr @crc32_context, align 4, !tbaa !12
  %135 = lshr i32 %134, 8
  %136 = and i32 %134, 255
  %137 = zext nneg i32 %136 to i64
  %138 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %137
  %139 = load i32, ptr %138, align 4, !tbaa !12
  %140 = xor i32 %135, %139
  store i32 %140, ptr @crc32_context, align 4, !tbaa !12
  %141 = lshr i32 %140, 8
  %142 = and i32 %140, 255
  %143 = zext nneg i32 %142 to i64
  %144 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %143
  %145 = load i32, ptr %144, align 4, !tbaa !12
  %146 = xor i32 %141, %145
  store i32 %146, ptr @crc32_context, align 4, !tbaa !12
  %147 = lshr i32 %146, 8
  %148 = and i32 %146, 255
  %.tr.i20.masked.i.i = zext nneg i32 %148 to i64
  %149 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i
  %150 = load i32, ptr %149, align 4, !tbaa !12
  %151 = xor i32 %147, %150
  store i32 %151, ptr @crc32_context, align 4, !tbaa !12
  %.not.i176 = icmp eq i32 %.0, 0
  br i1 %.not.i176, label %transparent_crc.exit, label %152

152:                                              ; preds = %92
  %153 = xor i32 %151, -1
  %154 = zext i32 %153 to i64
  %155 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.95, ptr noundef nonnull @.str.29, i64 noundef %154)
  br label %transparent_crc.exit

transparent_crc.exit:                             ; preds = %152, %92
  tail call fastcc void @transparent_crc(i64 noundef -9009, ptr noundef nonnull @.str.30, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 1, ptr noundef nonnull @.str.31, i32 noundef %.0)
  %156 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %157 = lshr i32 %156, 8
  %158 = and i32 %156, 255
  %159 = zext nneg i32 %158 to i64
  %160 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %159
  %161 = load i32, ptr %160, align 4, !tbaa !12
  %162 = xor i32 %157, %161
  store i32 %162, ptr @crc32_context, align 4, !tbaa !12
  %163 = lshr i32 %162, 8
  %164 = and i32 %162, 255
  %165 = zext nneg i32 %164 to i64
  %166 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %165
  %167 = load i32, ptr %166, align 4, !tbaa !12
  %168 = xor i32 %163, %167
  store i32 %168, ptr @crc32_context, align 4, !tbaa !12
  %169 = lshr i32 %168, 8
  %170 = and i32 %168, 255
  %171 = zext nneg i32 %170 to i64
  %172 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %171
  %173 = load i32, ptr %172, align 4, !tbaa !12
  %174 = xor i32 %169, %173
  store i32 %174, ptr @crc32_context, align 4, !tbaa !12
  %175 = lshr i32 %174, 8
  %176 = and i32 %174, 255
  %177 = zext nneg i32 %176 to i64
  %178 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %177
  %179 = load i32, ptr %178, align 4, !tbaa !12
  %180 = xor i32 %175, %179
  store i32 %180, ptr @crc32_context, align 4, !tbaa !12
  %181 = lshr i32 %180, 8
  %182 = and i32 %180, 255
  %183 = zext nneg i32 %182 to i64
  %184 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %183
  %185 = load i32, ptr %184, align 4, !tbaa !12
  %186 = xor i32 %181, %185
  store i32 %186, ptr @crc32_context, align 4, !tbaa !12
  %187 = lshr i32 %186, 8
  %188 = and i32 %186, 255
  %189 = zext nneg i32 %188 to i64
  %190 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %189
  %191 = load i32, ptr %190, align 4, !tbaa !12
  %192 = xor i32 %187, %191
  store i32 %192, ptr @crc32_context, align 4, !tbaa !12
  %193 = lshr i32 %192, 8
  %194 = and i32 %192, 255
  %195 = zext nneg i32 %194 to i64
  %196 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %195
  %197 = load i32, ptr %196, align 4, !tbaa !12
  %198 = xor i32 %193, %197
  store i32 %198, ptr @crc32_context, align 4, !tbaa !12
  %199 = lshr i32 %198, 8
  %200 = and i32 %198, 255
  %.tr.i20.masked.i.i184 = zext nneg i32 %200 to i64
  %201 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i184
  %202 = load i32, ptr %201, align 4, !tbaa !12
  %203 = xor i32 %199, %202
  store i32 %203, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i176, label %transparent_crc.exit186, label %204

204:                                              ; preds = %transparent_crc.exit
  %205 = xor i32 %203, -1
  %206 = zext i32 %205 to i64
  %207 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.95, ptr noundef nonnull @.str.32, i64 noundef %206)
  br label %transparent_crc.exit186

transparent_crc.exit186:                          ; preds = %204, %transparent_crc.exit
  tail call fastcc void @transparent_crc(i64 noundef -57, ptr noundef nonnull @.str.33, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -1085239240395960636, ptr noundef nonnull @.str.34, i32 noundef %.0)
  %208 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %209 = lshr i32 %208, 8
  %210 = and i32 %208, 255
  %211 = zext nneg i32 %210 to i64
  %212 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %211
  %213 = load i32, ptr %212, align 4, !tbaa !12
  %214 = xor i32 %209, %213
  store i32 %214, ptr @crc32_context, align 4, !tbaa !12
  %215 = lshr i32 %214, 8
  %216 = and i32 %214, 255
  %217 = zext nneg i32 %216 to i64
  %218 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %217
  %219 = load i32, ptr %218, align 4, !tbaa !12
  %220 = xor i32 %215, %219
  store i32 %220, ptr @crc32_context, align 4, !tbaa !12
  %221 = lshr i32 %220, 8
  %222 = and i32 %220, 255
  %223 = zext nneg i32 %222 to i64
  %224 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %223
  %225 = load i32, ptr %224, align 4, !tbaa !12
  %226 = xor i32 %221, %225
  store i32 %226, ptr @crc32_context, align 4, !tbaa !12
  %227 = lshr i32 %226, 8
  %228 = and i32 %226, 255
  %229 = zext nneg i32 %228 to i64
  %230 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %229
  %231 = load i32, ptr %230, align 4, !tbaa !12
  %232 = xor i32 %227, %231
  store i32 %232, ptr @crc32_context, align 4, !tbaa !12
  %233 = lshr i32 %232, 8
  %234 = and i32 %232, 255
  %235 = zext nneg i32 %234 to i64
  %236 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %235
  %237 = load i32, ptr %236, align 4, !tbaa !12
  %238 = xor i32 %233, %237
  store i32 %238, ptr @crc32_context, align 4, !tbaa !12
  %239 = lshr i32 %238, 8
  %240 = and i32 %238, 255
  %241 = zext nneg i32 %240 to i64
  %242 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %241
  %243 = load i32, ptr %242, align 4, !tbaa !12
  %244 = xor i32 %239, %243
  store i32 %244, ptr @crc32_context, align 4, !tbaa !12
  %245 = lshr i32 %244, 8
  %246 = and i32 %244, 255
  %247 = zext nneg i32 %246 to i64
  %248 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %247
  %249 = load i32, ptr %248, align 4, !tbaa !12
  %250 = xor i32 %245, %249
  store i32 %250, ptr @crc32_context, align 4, !tbaa !12
  %251 = lshr i32 %250, 8
  %252 = and i32 %250, 255
  %.tr.i20.masked.i.i194 = zext nneg i32 %252 to i64
  %253 = getelementptr inbounds nuw [4 x i8], ptr @crc32_tab, i64 %.tr.i20.masked.i.i194
  %254 = load i32, ptr %253, align 4, !tbaa !12
  %255 = xor i32 %251, %254
  store i32 %255, ptr @crc32_context, align 4, !tbaa !12
  br i1 %.not.i176, label %.preheader203.preheader, label %256

256:                                              ; preds = %transparent_crc.exit186
  %257 = xor i32 %255, -1
  %258 = zext i32 %257 to i64
  %259 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.95, ptr noundef nonnull @.str.35, i64 noundef %258)
  br label %.preheader203.preheader

.preheader203.preheader:                          ; preds = %256, %transparent_crc.exit186
  br label %.preheader203

.preheader203:                                    ; preds = %319, %.preheader203.preheader
  %indvars.iv = phi i64 [ %indvars.iv.next, %319 ], [ 0, %.preheader203.preheader ]
  %260 = getelementptr inbounds nuw [32 x i8], ptr @g_362, i64 %indvars.iv
  %261 = load i32, ptr %260, align 16, !tbaa !12
  %262 = sext i32 %261 to i64
  tail call fastcc void @transparent_crc(i64 noundef %262, ptr noundef nonnull @.str.36, i32 noundef %.0)
  br i1 %.not, label %.critedge306, label %263

263:                                              ; preds = %.preheader203
  %264 = trunc nuw nsw i64 %indvars.iv to i32
  %265 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %264, i32 noundef 0)
  %266 = getelementptr inbounds nuw i8, ptr %260, i64 4
  %267 = load i32, ptr %266, align 4, !tbaa !12
  %268 = sext i32 %267 to i64
  tail call fastcc void @transparent_crc(i64 noundef %268, ptr noundef nonnull @.str.36, i32 noundef %.0)
  %269 = trunc nuw nsw i64 %indvars.iv to i32
  %270 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %269, i32 noundef 1)
  br label %274

.critedge306:                                     ; preds = %.preheader203
  %271 = getelementptr inbounds nuw i8, ptr %260, i64 4
  %272 = load i32, ptr %271, align 4, !tbaa !12
  %273 = sext i32 %272 to i64
  tail call fastcc void @transparent_crc(i64 noundef %273, ptr noundef nonnull @.str.36, i32 noundef %.0)
  br label %274

274:                                              ; preds = %.critedge306, %263
  %275 = getelementptr inbounds nuw i8, ptr %260, i64 8
  %276 = load i32, ptr %275, align 8, !tbaa !12
  %277 = sext i32 %276 to i64
  tail call fastcc void @transparent_crc(i64 noundef %277, ptr noundef nonnull @.str.36, i32 noundef %.0)
  br i1 %.not, label %.critedge310, label %278

278:                                              ; preds = %274
  %279 = trunc nuw nsw i64 %indvars.iv to i32
  %280 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %279, i32 noundef 2)
  %281 = getelementptr inbounds nuw i8, ptr %260, i64 12
  %282 = load i32, ptr %281, align 4, !tbaa !12
  %283 = sext i32 %282 to i64
  tail call fastcc void @transparent_crc(i64 noundef %283, ptr noundef nonnull @.str.36, i32 noundef %.0)
  %284 = trunc nuw nsw i64 %indvars.iv to i32
  %285 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %284, i32 noundef 3)
  br label %289

.critedge310:                                     ; preds = %274
  %286 = getelementptr inbounds nuw i8, ptr %260, i64 12
  %287 = load i32, ptr %286, align 4, !tbaa !12
  %288 = sext i32 %287 to i64
  tail call fastcc void @transparent_crc(i64 noundef %288, ptr noundef nonnull @.str.36, i32 noundef %.0)
  br label %289

289:                                              ; preds = %.critedge310, %278
  %290 = getelementptr inbounds nuw i8, ptr %260, i64 16
  %291 = load i32, ptr %290, align 16, !tbaa !12
  %292 = sext i32 %291 to i64
  tail call fastcc void @transparent_crc(i64 noundef %292, ptr noundef nonnull @.str.36, i32 noundef %.0)
  br i1 %.not, label %.critedge314, label %293

293:                                              ; preds = %289
  %294 = trunc nuw nsw i64 %indvars.iv to i32
  %295 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %294, i32 noundef 4)
  %296 = getelementptr inbounds nuw i8, ptr %260, i64 20
  %297 = load i32, ptr %296, align 4, !tbaa !12
  %298 = sext i32 %297 to i64
  tail call fastcc void @transparent_crc(i64 noundef %298, ptr noundef nonnull @.str.36, i32 noundef %.0)
  %299 = trunc nuw nsw i64 %indvars.iv to i32
  %300 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %299, i32 noundef 5)
  br label %304

.critedge314:                                     ; preds = %289
  %301 = getelementptr inbounds nuw i8, ptr %260, i64 20
  %302 = load i32, ptr %301, align 4, !tbaa !12
  %303 = sext i32 %302 to i64
  tail call fastcc void @transparent_crc(i64 noundef %303, ptr noundef nonnull @.str.36, i32 noundef %.0)
  br label %304

304:                                              ; preds = %.critedge314, %293
  %305 = getelementptr inbounds nuw i8, ptr %260, i64 24
  %306 = load i32, ptr %305, align 8, !tbaa !12
  %307 = sext i32 %306 to i64
  tail call fastcc void @transparent_crc(i64 noundef %307, ptr noundef nonnull @.str.36, i32 noundef %.0)
  br i1 %.not, label %.critedge318, label %308

308:                                              ; preds = %304
  %309 = trunc nuw nsw i64 %indvars.iv to i32
  %310 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %309, i32 noundef 6)
  %311 = getelementptr inbounds nuw i8, ptr %260, i64 28
  %312 = load i32, ptr %311, align 4, !tbaa !12
  %313 = sext i32 %312 to i64
  tail call fastcc void @transparent_crc(i64 noundef %313, ptr noundef nonnull @.str.36, i32 noundef %.0)
  %314 = trunc nuw nsw i64 %indvars.iv to i32
  %315 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %314, i32 noundef 7)
  br label %319

.critedge318:                                     ; preds = %304
  %316 = getelementptr inbounds nuw i8, ptr %260, i64 28
  %317 = load i32, ptr %316, align 4, !tbaa !12
  %318 = sext i32 %317 to i64
  tail call fastcc void @transparent_crc(i64 noundef %318, ptr noundef nonnull @.str.36, i32 noundef %.0)
  br label %319

319:                                              ; preds = %.critedge318, %308
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, 7
  br i1 %exitcond.not, label %320, label %.preheader203, !llvm.loop !20

320:                                              ; preds = %319
  tail call fastcc void @transparent_crc(i64 noundef 44729, ptr noundef nonnull @.str.37, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 0, ptr noundef nonnull @.str.38, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 811574302, ptr noundef nonnull @.str.39, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -2612176447663933251, ptr noundef nonnull @.str.40, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 0, ptr noundef nonnull @.str.41, i32 noundef %.0)
  br label %.preheader202

.preheader202:                                    ; preds = %364, %320
  %indvars.iv246 = phi i64 [ 0, %320 ], [ %indvars.iv.next247, %364 ]
  %321 = getelementptr inbounds nuw [200 x i8], ptr @g_425, i64 %indvars.iv246
  %322 = trunc nuw nsw i64 %indvars.iv246 to i32
  %323 = trunc nuw nsw i64 %indvars.iv246 to i32
  %324 = trunc nuw nsw i64 %indvars.iv246 to i32
  %325 = trunc nuw nsw i64 %indvars.iv246 to i32
  %326 = trunc nuw nsw i64 %indvars.iv246 to i32
  br label %.preheader201

.preheader201:                                    ; preds = %363, %.preheader202
  %indvars.iv242 = phi i64 [ 0, %.preheader202 ], [ %indvars.iv.next243, %363 ]
  %327 = getelementptr inbounds nuw [20 x i8], ptr %321, i64 %indvars.iv242
  %328 = load i32, ptr %327, align 4, !tbaa !12
  %329 = zext i32 %328 to i64
  tail call fastcc void @transparent_crc(i64 noundef %329, ptr noundef nonnull @.str.42, i32 noundef %.0)
  br i1 %.not, label %.critedge320, label %330

330:                                              ; preds = %.preheader201
  %331 = trunc nuw nsw i64 %indvars.iv242 to i32
  %332 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %322, i32 noundef %331, i32 noundef 0)
  %333 = getelementptr inbounds nuw i8, ptr %327, i64 4
  %334 = load i32, ptr %333, align 4, !tbaa !12
  %335 = zext i32 %334 to i64
  tail call fastcc void @transparent_crc(i64 noundef %335, ptr noundef nonnull @.str.42, i32 noundef %.0)
  %336 = trunc nuw nsw i64 %indvars.iv242 to i32
  %337 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %323, i32 noundef %336, i32 noundef 1)
  br label %341

.critedge320:                                     ; preds = %.preheader201
  %338 = getelementptr inbounds nuw i8, ptr %327, i64 4
  %339 = load i32, ptr %338, align 4, !tbaa !12
  %340 = zext i32 %339 to i64
  tail call fastcc void @transparent_crc(i64 noundef %340, ptr noundef nonnull @.str.42, i32 noundef %.0)
  br label %341

341:                                              ; preds = %.critedge320, %330
  %342 = getelementptr inbounds nuw i8, ptr %327, i64 8
  %343 = load i32, ptr %342, align 4, !tbaa !12
  %344 = zext i32 %343 to i64
  tail call fastcc void @transparent_crc(i64 noundef %344, ptr noundef nonnull @.str.42, i32 noundef %.0)
  br i1 %.not, label %.critedge324, label %345

345:                                              ; preds = %341
  %346 = trunc nuw nsw i64 %indvars.iv242 to i32
  %347 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %324, i32 noundef %346, i32 noundef 2)
  %348 = getelementptr inbounds nuw i8, ptr %327, i64 12
  %349 = load i32, ptr %348, align 4, !tbaa !12
  %350 = zext i32 %349 to i64
  tail call fastcc void @transparent_crc(i64 noundef %350, ptr noundef nonnull @.str.42, i32 noundef %.0)
  %351 = trunc nuw nsw i64 %indvars.iv242 to i32
  %352 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %325, i32 noundef %351, i32 noundef 3)
  br label %356

.critedge324:                                     ; preds = %341
  %353 = getelementptr inbounds nuw i8, ptr %327, i64 12
  %354 = load i32, ptr %353, align 4, !tbaa !12
  %355 = zext i32 %354 to i64
  tail call fastcc void @transparent_crc(i64 noundef %355, ptr noundef nonnull @.str.42, i32 noundef %.0)
  br label %356

356:                                              ; preds = %.critedge324, %345
  %357 = getelementptr inbounds nuw i8, ptr %327, i64 16
  %358 = load i32, ptr %357, align 4, !tbaa !12
  %359 = zext i32 %358 to i64
  tail call fastcc void @transparent_crc(i64 noundef %359, ptr noundef nonnull @.str.42, i32 noundef %.0)
  br i1 %.not, label %363, label %360

360:                                              ; preds = %356
  %361 = trunc nuw nsw i64 %indvars.iv242 to i32
  %362 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %326, i32 noundef %361, i32 noundef 4)
  br label %363

363:                                              ; preds = %360, %356
  %indvars.iv.next243 = add nuw nsw i64 %indvars.iv242, 1
  %exitcond245.not = icmp eq i64 %indvars.iv.next243, 10
  br i1 %exitcond245.not, label %364, label %.preheader201, !llvm.loop !21

364:                                              ; preds = %363
  %indvars.iv.next247 = add nuw nsw i64 %indvars.iv246, 1
  %exitcond249.not = icmp eq i64 %indvars.iv.next247, 5
  br i1 %exitcond249.not, label %365, label %.preheader202, !llvm.loop !22

365:                                              ; preds = %364
  tail call fastcc void @transparent_crc(i64 noundef 1213475711, ptr noundef nonnull @.str.44, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 109, ptr noundef nonnull @.str.45, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 1, ptr noundef nonnull @.str.46, i32 noundef %.0)
  br label %.preheader200

.preheader200:                                    ; preds = %430, %365
  %indvars.iv258 = phi i64 [ 0, %365 ], [ %indvars.iv.next259, %430 ]
  %366 = getelementptr inbounds nuw [9 x i8], ptr @g_485, i64 %indvars.iv258
  %367 = load i8, ptr %366, align 1, !tbaa !23
  %368 = zext i8 %367 to i64
  tail call fastcc void @transparent_crc(i64 noundef %368, ptr noundef nonnull @.str.47, i32 noundef %.0)
  br i1 %.not, label %.critedge328, label %369

369:                                              ; preds = %.preheader200
  %370 = trunc nuw nsw i64 %indvars.iv258 to i32
  %371 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %370, i32 noundef 0, i32 noundef 0)
  %372 = getelementptr inbounds nuw i8, ptr %366, i64 1
  %373 = load i8, ptr %372, align 1, !tbaa !23
  %374 = zext i8 %373 to i64
  tail call fastcc void @transparent_crc(i64 noundef %374, ptr noundef nonnull @.str.47, i32 noundef %.0)
  %375 = trunc nuw nsw i64 %indvars.iv258 to i32
  %376 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %375, i32 noundef 0, i32 noundef 1)
  br label %380

.critedge328:                                     ; preds = %.preheader200
  %377 = getelementptr inbounds nuw i8, ptr %366, i64 1
  %378 = load i8, ptr %377, align 1, !tbaa !23
  %379 = zext i8 %378 to i64
  tail call fastcc void @transparent_crc(i64 noundef %379, ptr noundef nonnull @.str.47, i32 noundef %.0)
  br label %380

380:                                              ; preds = %.critedge328, %369
  %381 = getelementptr inbounds nuw i8, ptr %366, i64 2
  %382 = load i8, ptr %381, align 1, !tbaa !23
  %383 = zext i8 %382 to i64
  tail call fastcc void @transparent_crc(i64 noundef %383, ptr noundef nonnull @.str.47, i32 noundef %.0)
  br i1 %.not, label %.critedge331, label %.preheader199.1

.preheader199.1:                                  ; preds = %380
  %384 = trunc nuw nsw i64 %indvars.iv258 to i32
  %385 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %384, i32 noundef 0, i32 noundef 2)
  %386 = getelementptr inbounds nuw i8, ptr %366, i64 3
  %387 = load i8, ptr %386, align 1, !tbaa !23
  %388 = zext i8 %387 to i64
  tail call fastcc void @transparent_crc(i64 noundef %388, ptr noundef nonnull @.str.47, i32 noundef %.0)
  %389 = trunc nuw nsw i64 %indvars.iv258 to i32
  %390 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %389, i32 noundef 1, i32 noundef 0)
  br label %394

.critedge331:                                     ; preds = %380
  %391 = getelementptr inbounds nuw i8, ptr %366, i64 3
  %392 = load i8, ptr %391, align 1, !tbaa !23
  %393 = zext i8 %392 to i64
  tail call fastcc void @transparent_crc(i64 noundef %393, ptr noundef nonnull @.str.47, i32 noundef %.0)
  br label %394

394:                                              ; preds = %.critedge331, %.preheader199.1
  %395 = getelementptr inbounds nuw i8, ptr %366, i64 4
  %396 = load i8, ptr %395, align 1, !tbaa !23
  %397 = zext i8 %396 to i64
  tail call fastcc void @transparent_crc(i64 noundef %397, ptr noundef nonnull @.str.47, i32 noundef %.0)
  br i1 %.not, label %.preheader199.2.critedge, label %398

398:                                              ; preds = %394
  %399 = trunc nuw nsw i64 %indvars.iv258 to i32
  %400 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %399, i32 noundef 1, i32 noundef 1)
  %401 = getelementptr inbounds nuw i8, ptr %366, i64 5
  %402 = load i8, ptr %401, align 1, !tbaa !23
  %403 = zext i8 %402 to i64
  tail call fastcc void @transparent_crc(i64 noundef %403, ptr noundef nonnull @.str.47, i32 noundef %.0)
  %404 = trunc nuw nsw i64 %indvars.iv258 to i32
  %405 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %404, i32 noundef 1, i32 noundef 2)
  br label %.preheader199.2

.preheader199.2.critedge:                         ; preds = %394
  %406 = getelementptr inbounds nuw i8, ptr %366, i64 5
  %407 = load i8, ptr %406, align 1, !tbaa !23
  %408 = zext i8 %407 to i64
  tail call fastcc void @transparent_crc(i64 noundef %408, ptr noundef nonnull @.str.47, i32 noundef %.0)
  br label %.preheader199.2

.preheader199.2:                                  ; preds = %.preheader199.2.critedge, %398
  %409 = getelementptr inbounds nuw i8, ptr %366, i64 6
  %410 = load i8, ptr %409, align 1, !tbaa !23
  %411 = zext i8 %410 to i64
  tail call fastcc void @transparent_crc(i64 noundef %411, ptr noundef nonnull @.str.47, i32 noundef %.0)
  br i1 %.not, label %.critedge338, label %412

412:                                              ; preds = %.preheader199.2
  %413 = trunc nuw nsw i64 %indvars.iv258 to i32
  %414 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %413, i32 noundef 2, i32 noundef 0)
  %415 = getelementptr inbounds nuw i8, ptr %366, i64 7
  %416 = load i8, ptr %415, align 1, !tbaa !23
  %417 = zext i8 %416 to i64
  tail call fastcc void @transparent_crc(i64 noundef %417, ptr noundef nonnull @.str.47, i32 noundef %.0)
  %418 = trunc nuw nsw i64 %indvars.iv258 to i32
  %419 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %418, i32 noundef 2, i32 noundef 1)
  br label %423

.critedge338:                                     ; preds = %.preheader199.2
  %420 = getelementptr inbounds nuw i8, ptr %366, i64 7
  %421 = load i8, ptr %420, align 1, !tbaa !23
  %422 = zext i8 %421 to i64
  tail call fastcc void @transparent_crc(i64 noundef %422, ptr noundef nonnull @.str.47, i32 noundef %.0)
  br label %423

423:                                              ; preds = %.critedge338, %412
  %424 = getelementptr inbounds nuw i8, ptr %366, i64 8
  %425 = load i8, ptr %424, align 1, !tbaa !23
  %426 = zext i8 %425 to i64
  tail call fastcc void @transparent_crc(i64 noundef %426, ptr noundef nonnull @.str.47, i32 noundef %.0)
  br i1 %.not, label %430, label %427

427:                                              ; preds = %423
  %428 = trunc nuw nsw i64 %indvars.iv258 to i32
  %429 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %428, i32 noundef 2, i32 noundef 2)
  br label %430

430:                                              ; preds = %427, %423
  %indvars.iv.next259 = add nuw nsw i64 %indvars.iv258, 1
  %exitcond261.not = icmp eq i64 %indvars.iv.next259, 5
  br i1 %exitcond261.not, label %431, label %.preheader200, !llvm.loop !24

431:                                              ; preds = %430
  tail call fastcc void @transparent_crc(i64 noundef 1432345978, ptr noundef nonnull @.str.48, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -2, ptr noundef nonnull @.str.49, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 3092318060, ptr noundef nonnull @.str.50, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 4294967295, ptr noundef nonnull @.str.51, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.52, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 7, ptr noundef nonnull @.str.53, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 18, ptr noundef nonnull @.str.54, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 24538, ptr noundef nonnull @.str.55, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 3, ptr noundef nonnull @.str.56, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -5368362307497557615, ptr noundef nonnull @.str.57, i32 noundef %.0)
  %432 = load i8, ptr @g_581, align 8, !tbaa !23
  %433 = sext i8 %432 to i64
  tail call fastcc void @transparent_crc(i64 noundef %433, ptr noundef nonnull @.str.58, i32 noundef %.0)
  %434 = load i16, ptr @g_581, align 8, !tbaa !23
  %435 = zext i16 %434 to i64
  tail call fastcc void @transparent_crc(i64 noundef %435, ptr noundef nonnull @.str.59, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -5, ptr noundef nonnull @.str.60, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -1423019930, ptr noundef nonnull @.str.61, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -1423019930, ptr noundef nonnull @.str.62, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 28774, ptr noundef nonnull @.str.63, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.64, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 4294967295, ptr noundef nonnull @.str.65, i32 noundef %.0)
  br label %.preheader198

.preheader198:                                    ; preds = %484, %431
  %indvars.iv270 = phi i64 [ 0, %431 ], [ %indvars.iv.next271, %484 ]
  %436 = getelementptr inbounds nuw [320 x i8], ptr @g_732, i64 %indvars.iv270
  %437 = trunc nuw nsw i64 %indvars.iv270 to i32
  br label %438

438:                                              ; preds = %447, %.preheader198
  %indvars.iv262 = phi i64 [ 0, %.preheader198 ], [ %indvars.iv.next263, %447 ]
  %439 = getelementptr inbounds nuw [8 x i8], ptr %436, i64 %indvars.iv262
  %440 = load i8, ptr %439, align 8, !tbaa !23
  %441 = sext i8 %440 to i64
  tail call fastcc void @transparent_crc(i64 noundef %441, ptr noundef nonnull @.str.66, i32 noundef %.0)
  %442 = load i16, ptr %439, align 8, !tbaa !23
  %443 = zext i16 %442 to i64
  tail call fastcc void @transparent_crc(i64 noundef %443, ptr noundef nonnull @.str.67, i32 noundef %.0)
  br i1 %.not, label %447, label %444

444:                                              ; preds = %438
  %445 = trunc nuw nsw i64 %indvars.iv262 to i32
  %446 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %437, i32 noundef 0, i32 noundef %445)
  br label %447

447:                                              ; preds = %444, %438
  %indvars.iv.next263 = add nuw nsw i64 %indvars.iv262, 1
  %exitcond265.not = icmp eq i64 %indvars.iv.next263, 10
  br i1 %exitcond265.not, label %.preheader197.1, label %438, !llvm.loop !25

.preheader197.1:                                  ; preds = %447
  %448 = getelementptr inbounds nuw i8, ptr %436, i64 80
  %449 = trunc nuw nsw i64 %indvars.iv270 to i32
  br label %450

450:                                              ; preds = %459, %.preheader197.1
  %indvars.iv262.1 = phi i64 [ 0, %.preheader197.1 ], [ %indvars.iv.next263.1, %459 ]
  %451 = getelementptr inbounds nuw [8 x i8], ptr %448, i64 %indvars.iv262.1
  %452 = load i8, ptr %451, align 8, !tbaa !23
  %453 = sext i8 %452 to i64
  tail call fastcc void @transparent_crc(i64 noundef %453, ptr noundef nonnull @.str.66, i32 noundef %.0)
  %454 = load i16, ptr %451, align 8, !tbaa !23
  %455 = zext i16 %454 to i64
  tail call fastcc void @transparent_crc(i64 noundef %455, ptr noundef nonnull @.str.67, i32 noundef %.0)
  br i1 %.not, label %459, label %456

456:                                              ; preds = %450
  %457 = trunc nuw nsw i64 %indvars.iv262.1 to i32
  %458 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %449, i32 noundef 1, i32 noundef %457)
  br label %459

459:                                              ; preds = %456, %450
  %indvars.iv.next263.1 = add nuw nsw i64 %indvars.iv262.1, 1
  %exitcond265.1.not = icmp eq i64 %indvars.iv.next263.1, 10
  br i1 %exitcond265.1.not, label %.preheader197.2, label %450, !llvm.loop !25

.preheader197.2:                                  ; preds = %459
  %460 = getelementptr inbounds nuw i8, ptr %436, i64 160
  %461 = trunc nuw nsw i64 %indvars.iv270 to i32
  br label %462

462:                                              ; preds = %471, %.preheader197.2
  %indvars.iv262.2 = phi i64 [ 0, %.preheader197.2 ], [ %indvars.iv.next263.2, %471 ]
  %463 = getelementptr inbounds nuw [8 x i8], ptr %460, i64 %indvars.iv262.2
  %464 = load i8, ptr %463, align 8, !tbaa !23
  %465 = sext i8 %464 to i64
  tail call fastcc void @transparent_crc(i64 noundef %465, ptr noundef nonnull @.str.66, i32 noundef %.0)
  %466 = load i16, ptr %463, align 8, !tbaa !23
  %467 = zext i16 %466 to i64
  tail call fastcc void @transparent_crc(i64 noundef %467, ptr noundef nonnull @.str.67, i32 noundef %.0)
  br i1 %.not, label %471, label %468

468:                                              ; preds = %462
  %469 = trunc nuw nsw i64 %indvars.iv262.2 to i32
  %470 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %461, i32 noundef 2, i32 noundef %469)
  br label %471

471:                                              ; preds = %468, %462
  %indvars.iv.next263.2 = add nuw nsw i64 %indvars.iv262.2, 1
  %exitcond265.2.not = icmp eq i64 %indvars.iv.next263.2, 10
  br i1 %exitcond265.2.not, label %.preheader197.3, label %462, !llvm.loop !25

.preheader197.3:                                  ; preds = %471
  %472 = getelementptr inbounds nuw i8, ptr %436, i64 240
  %473 = trunc nuw nsw i64 %indvars.iv270 to i32
  br label %474

474:                                              ; preds = %483, %.preheader197.3
  %indvars.iv262.3 = phi i64 [ 0, %.preheader197.3 ], [ %indvars.iv.next263.3, %483 ]
  %475 = getelementptr inbounds nuw [8 x i8], ptr %472, i64 %indvars.iv262.3
  %476 = load i8, ptr %475, align 8, !tbaa !23
  %477 = sext i8 %476 to i64
  tail call fastcc void @transparent_crc(i64 noundef %477, ptr noundef nonnull @.str.66, i32 noundef %.0)
  %478 = load i16, ptr %475, align 8, !tbaa !23
  %479 = zext i16 %478 to i64
  tail call fastcc void @transparent_crc(i64 noundef %479, ptr noundef nonnull @.str.67, i32 noundef %.0)
  br i1 %.not, label %483, label %480

480:                                              ; preds = %474
  %481 = trunc nuw nsw i64 %indvars.iv262.3 to i32
  %482 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.43, i32 noundef %473, i32 noundef 3, i32 noundef %481)
  br label %483

483:                                              ; preds = %480, %474
  %indvars.iv.next263.3 = add nuw nsw i64 %indvars.iv262.3, 1
  %exitcond265.3.not = icmp eq i64 %indvars.iv.next263.3, 10
  br i1 %exitcond265.3.not, label %484, label %474, !llvm.loop !25

484:                                              ; preds = %483
  %indvars.iv.next271 = add nuw nsw i64 %indvars.iv270, 1
  %exitcond273.not = icmp eq i64 %indvars.iv.next271, 4
  br i1 %exitcond273.not, label %485, label %.preheader198, !llvm.loop !26

485:                                              ; preds = %484
  tail call fastcc void @transparent_crc(i64 noundef 0, ptr noundef nonnull @.str.68, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 1, ptr noundef nonnull @.str.69, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 6, ptr noundef nonnull @.str.70, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 3006476068, ptr noundef nonnull @.str.71, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -2, ptr noundef nonnull @.str.72, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -28100, ptr noundef nonnull @.str.73, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -1, ptr noundef nonnull @.str.74, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -7, ptr noundef nonnull @.str.75, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -9, ptr noundef nonnull @.str.76, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 713528027569285517, ptr noundef nonnull @.str.77, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 285066706, ptr noundef nonnull @.str.78, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -73, ptr noundef nonnull @.str.79, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -5, ptr noundef nonnull @.str.80, i32 noundef %.0)
  %486 = load i32, ptr @g_831, align 4, !tbaa !12
  %487 = zext i32 %486 to i64
  tail call fastcc void @transparent_crc(i64 noundef %487, ptr noundef nonnull @.str.81, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef -8878, ptr noundef nonnull @.str.82, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 4294967288, ptr noundef nonnull @.str.83, i32 noundef %.0)
  br label %.preheader

.preheader:                                       ; preds = %509, %485
  %indvars.iv278 = phi i64 [ 0, %485 ], [ %indvars.iv.next279, %509 ]
  %488 = getelementptr inbounds nuw [12 x i8], ptr @g_963, i64 %indvars.iv278
  %489 = load i32, ptr %488, align 4, !tbaa !12
  %490 = sext i32 %489 to i64
  tail call fastcc void @transparent_crc(i64 noundef %490, ptr noundef nonnull @.str.84, i32 noundef %.0)
  br i1 %.not, label %.critedge342, label %491

491:                                              ; preds = %.preheader
  %492 = trunc nuw nsw i64 %indvars.iv278 to i32
  %493 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %492, i32 noundef 0)
  %494 = getelementptr inbounds nuw i8, ptr %488, i64 4
  %495 = load i32, ptr %494, align 4, !tbaa !12
  %496 = sext i32 %495 to i64
  tail call fastcc void @transparent_crc(i64 noundef %496, ptr noundef nonnull @.str.84, i32 noundef %.0)
  %497 = trunc nuw nsw i64 %indvars.iv278 to i32
  %498 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %497, i32 noundef 1)
  br label %502

.critedge342:                                     ; preds = %.preheader
  %499 = getelementptr inbounds nuw i8, ptr %488, i64 4
  %500 = load i32, ptr %499, align 4, !tbaa !12
  %501 = sext i32 %500 to i64
  tail call fastcc void @transparent_crc(i64 noundef %501, ptr noundef nonnull @.str.84, i32 noundef %.0)
  br label %502

502:                                              ; preds = %.critedge342, %491
  %503 = getelementptr inbounds nuw i8, ptr %488, i64 8
  %504 = load i32, ptr %503, align 4, !tbaa !12
  %505 = sext i32 %504 to i64
  tail call fastcc void @transparent_crc(i64 noundef %505, ptr noundef nonnull @.str.84, i32 noundef %.0)
  br i1 %.not, label %509, label %506

506:                                              ; preds = %502
  %507 = trunc nuw nsw i64 %indvars.iv278 to i32
  %508 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %507, i32 noundef 2)
  br label %509

509:                                              ; preds = %506, %502
  %indvars.iv.next279 = add nuw nsw i64 %indvars.iv278, 1
  %exitcond281.not = icmp eq i64 %indvars.iv.next279, 9
  br i1 %exitcond281.not, label %510, label %.preheader, !llvm.loop !27

510:                                              ; preds = %509
  tail call fastcc void @transparent_crc(i64 noundef -32749, ptr noundef nonnull @.str.85, i32 noundef %.0)
  tail call fastcc void @transparent_crc(i64 noundef 0, ptr noundef nonnull @.str.86, i32 noundef %.0)
  %511 = load i32, ptr @crc32_context, align 4, !tbaa !12
  %512 = xor i32 %511, -1
  %513 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.100, i32 noundef %512)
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
  %56 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.95, ptr noundef %1, i64 noundef %55)
  br label %57

57:                                               ; preds = %53, %3
  ret void
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) #1

; uselistorder directives
uselistorder ptr @transparent_crc, { 137, 136, 135, 134, 133, 132, 131, 130, 129, 128, 127, 126, 125, 124, 123, 122, 121, 120, 119, 118, 117, 116, 115, 114, 113, 112, 111, 110, 109, 108, 107, 106, 105, 104, 103, 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @printf, { 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind willreturn memory(read) }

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
!16 = !{!"short", !7, i64 0}
!17 = !{!18, !18, i64 0}
!18 = !{!"long", !7, i64 0}
!19 = distinct !{!19, !14}
!20 = distinct !{!20, !14}
!21 = distinct !{!21, !14}
!22 = distinct !{!22, !14}
!23 = !{!7, !7, i64 0}
!24 = distinct !{!24, !14}
!25 = distinct !{!25, !14}
!26 = distinct !{!26, !14}
!27 = distinct !{!27, !14}
