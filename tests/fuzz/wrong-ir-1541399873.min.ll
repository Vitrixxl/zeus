; ModuleID = 'llvm-link'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [4 x i32] [i32 -1, i32 -2147483648, i32 -2147483648, i32 2042234809]
@g1 = global [4 x <8 x i16>] [<8 x i16> zeroinitializer, <8 x i16> <i16 128, i16 -32768, i16 -32768, i16 64, i16 -1, i16 9541, i16 32767, i16 -13477>, <8 x i16> <i16 3, i16 8192, i16 32767, i16 32767, i16 -1, i16 16, i16 2, i16 -1>, <8 x i16> <i16 1, i16 32, i16 0, i16 30054, i16 -10998, i16 256, i16 9176, i16 1024>]
@g3 = global [4 x i1] [i1 false, i1 true, i1 false, i1 true]
@g4 = global [64 x <2 x i32>] [<2 x i32> <i32 -1150996720, i32 3>, <2 x i32> splat (i32 -2147483648), <2 x i32> zeroinitializer, <2 x i32> zeroinitializer, <2 x i32> <i32 2, i32 -1>, <2 x i32> <i32 1, i32 1532048292>, <2 x i32> zeroinitializer, <2 x i32> zeroinitializer, <2 x i32> <i32 -2147483648, i32 2147483647>, <2 x i32> <i32 -2147483648, i32 1>, <2 x i32> <i32 1406378431, i32 -1>, <2 x i32> zeroinitializer, <2 x i32> <i32 3, i32 -265794545>, <2 x i32> <i32 -2147483648, i32 1048576>, <2 x i32> splat (i32 -2147483648), <2 x i32> <i32 -1, i32 2147483647>, <2 x i32> zeroinitializer, <2 x i32> zeroinitializer, <2 x i32> <i32 -332786114, i32 2147483647>, <2 x i32> <i32 2147483647, i32 -1>, <2 x i32> zeroinitializer, <2 x i32> <i32 2, i32 0>, <2 x i32> zeroinitializer, <2 x i32> zeroinitializer, <2 x i32> <i32 -1899293076, i32 -2147483648>, <2 x i32> <i32 2147483647, i32 1>, <2 x i32> zeroinitializer, <2 x i32> <i32 3, i32 1721162553>, <2 x i32> <i32 2101529120, i32 3>, <2 x i32> <i32 2, i32 128>, <2 x i32> <i32 -1, i32 1024>, <2 x i32> <i32 -1, i32 1>, <2 x i32> <i32 -2147483648, i32 -1>, <2 x i32> <i32 -1, i32 1>, <2 x i32> <i32 -2147483648, i32 -1>, <2 x i32> <i32 457439454, i32 -431914695>, <2 x i32> <i32 1030672500, i32 2147483647>, <2 x i32> <i32 2147483647, i32 1619621602>, <2 x i32> <i32 1, i32 0>, <2 x i32> <i32 1, i32 -933678081>, <2 x i32> <i32 -1, i32 -2147483648>, <2 x i32> <i32 -2147483648, i32 -205125994>, <2 x i32> <i32 -2147483648, i32 2147483647>, <2 x i32> <i32 -1, i32 2147483647>, <2 x i32> <i32 -2147483648, i32 3>, <2 x i32> zeroinitializer, <2 x i32> <i32 -2147483648, i32 1664232174>, <2 x i32> <i32 2147483647, i32 -1>, <2 x i32> splat (i32 -2147483648), <2 x i32> <i32 2147483647, i32 2>, <2 x i32> <i32 -1, i32 268435456>, <2 x i32> <i32 -2147483648, i32 1>, <2 x i32> splat (i32 2147483647), <2 x i32> <i32 -1, i32 -965394735>, <2 x i32> <i32 -1, i32 2147483647>, <2 x i32> <i32 -2147483648, i32 524288>, <2 x i32> zeroinitializer, <2 x i32> <i32 -1701644934, i32 -516747614>, <2 x i32> <i32 2, i32 43770994>, <2 x i32> <i32 -2147483648, i32 -1050159676>, <2 x i32> <i32 2, i32 0>, <2 x i32> zeroinitializer, <2 x i32> zeroinitializer, <2 x i32> <i32 2147483647, i32 134217728>]
@g5 = global [32 x i16] [i16 -8619, i16 8, i16 1612, i16 -32768, i16 -32768, i16 8192, i16 32767, i16 -32768, i16 14563, i16 -23410, i16 2048, i16 1, i16 0, i16 2, i16 32767, i16 1, i16 2, i16 -32768, i16 16384, i16 2901, i16 -1, i16 1, i16 -11585, i16 -19598, i16 32767, i16 0, i16 32767, i16 -1, i16 1, i16 1024, i16 32767, i16 2]
@fmt = constant [6 x i8] c"%llx\0A\00"
@g2 = global [8 x i33] [i33 4294967295, i33 0, i33 2, i33 4294967295, i33 4294967295, i33 -2180296688, i33 0, i33 8]

; Function Attrs: alwaysinline
define i32 @f0(i32 %p0, i32 %p1, i64 %p2) #0 {
entry:
  %v1 = trunc i32 %p1 to i16
  %v2 = sitofp i16 %v1 to double
  %v3 = fadd double %v2, %v2
  %v4 = or i32 531962999, %p0
  %v5 = insertelement <3 x i32> poison, i32 %p0, i32 0
  %v6 = shufflevector <3 x i32> %v5, <3 x i32> poison, <3 x i32> zeroinitializer
  %v7 = add <3 x i32> %v6, <i32 16384, i32 1024, i32 -2147483648>
  %v8 = shufflevector <3 x i32> %v7, <3 x i32> %v7, <3 x i32> <i32 0, i32 3, i32 1>
  %v11 = sext i32 %p0 to i48
  %v12 = and i32 %v4, 7
  %v13 = or i32 %v12, 1
  %v14 = mul i32 %v13, 3
  br label %b9

b9:                                               ; preds = %b9, %entry
  %i15 = phi i32 [ 0, %entry ], [ %v19, %b9 ]
  %c16 = phi double [ %v3, %entry ], [ %v3, %b9 ]
  %c17 = phi i48 [ %v11, %entry ], [ %v11, %b9 ]
  %v18 = or i64 %p2, %p2
  %v19 = add i32 %i15, 3
  %v20 = icmp ult i32 %v19, %v14
  br i1 %v20, label %b9, label %b10

b10:                                              ; preds = %b9
  %v21 = phi i32 [ 1309665593, %b9 ]
  %v22 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g3, i64 0, i64 1), align 1
  %v23 = and i64 -9223372036854775808, 3
  %v24 = getelementptr inbounds <8 x i16>, ptr @g1, i64 %v23
  %v25 = trunc i64 %p2 to i16
  %v26 = insertelement <8 x i16> poison, i16 %v25, i32 0
  %v27 = shufflevector <8 x i16> %v26, <8 x i16> poison, <8 x i32> zeroinitializer
  %v28 = add <8 x i16> %v27, zeroinitializer
  store <8 x i16> %v28, ptr %v24, align 16
  %v29 = and i32 %v4, 31
  %v30 = shl i32 2147483647, %v29
  %v31 = zext i32 %p0 to i64
  %v32 = insertelement <4 x i64> poison, i64 %v31, i32 0
  %v33 = shufflevector <4 x i64> %v32, <4 x i64> poison, <4 x i32> zeroinitializer
  %v34 = add <4 x i64> %v33, <i64 36028797018963968, i64 1, i64 9223372036854775807, i64 9223372036854775807>
  %v35 = icmp eq <4 x i64> %v34, %v34
  %v36 = select <4 x i1> %v35, <4 x i64> %v34, <4 x i64> %v34
  %v37 = and i64 %v31, 63
  %v38 = getelementptr inbounds <2 x i32>, ptr @g4, i64 %v37
  %v39 = insertelement <2 x i32> poison, i32 %v4, i32 0
  %v40 = shufflevector <2 x i32> %v39, <2 x i32> poison, <2 x i32> zeroinitializer
  %v41 = add <2 x i32> %v40, <i32 -1, i32 -2147483648>
  store <2 x i32> %v41, ptr %v38, align 8
  %v42 = icmp uge i32 %v30, %p1
  %v43 = select i1 %v42, i16 %v1, i16 %v1
  %v44 = zext i1 %v42 to i16
  %v45 = uitofp i16 %v44 to float
  %v46 = fmul float %v45, 1.000000e+06
  %v47 = trunc i64 %v31 to i16
  %v48 = and i64 %p2, 3
  %v49 = getelementptr inbounds i32, ptr @g0, i64 %v48
  store i32 %p1, ptr %v49, align 4
  %v50 = sub i64 %p2, %v31
  %v51 = call i64 @llvm.bitreverse.i64(i64 %v31)
  %v52 = sext i16 %v25 to i48
  %v53 = call i48 @llvm.ssub.sat.i48(i48 %v52, i48 %v52)
  %v54 = trunc i64 %v51 to i7
  %v55 = add i7 %v54, %v54
  store i16 %v43, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 14), align 2
  %v56 = fcmp ord float 1.024000e+03, %v45
  %v57 = trunc i16 %v44 to i8
  %v58 = insertelement <32 x i8> poison, i8 %v57, i32 0
  %v59 = shufflevector <32 x i8> %v58, <32 x i8> poison, <32 x i32> zeroinitializer
  %v60 = add <32 x i8> %v59, <i8 8, i8 -128, i8 -1, i8 4, i8 32, i8 -128, i8 -1, i8 2, i8 112, i8 -128, i8 8, i8 32, i8 -63, i8 32, i8 127, i8 -128, i8 -1, i8 4, i8 -1, i8 -127, i8 57, i8 127, i8 -22, i8 127, i8 2, i8 1, i8 127, i8 -1, i8 -1, i8 -73, i8 -62, i8 -1>
  %v61 = add <32 x i8> %v60, %v60
  %v62 = call i64 @llvm.ctlz.i64(i64 %v31, i1 false)
  %v63 = and i64 %v62, 3
  %v64 = getelementptr inbounds i1, ptr @g3, i64 %v63
  store i1 %v56, ptr %v64, align 1
  %v67 = uitofp i16 %v1 to float
  %v68 = insertelement <3 x float> poison, float %v67, i32 0
  %v69 = shufflevector <3 x float> %v68, <3 x float> poison, <3 x i32> zeroinitializer
  %v70 = fadd <3 x float> %v69, <float -7.250000e+00, float 3.000000e+00, float -7.250000e+00>
  %v71 = and i32 %p1, 7
  %v72 = or i32 %v71, 1
  %v73 = mul i32 %v72, 2
  br label %b65

b65:                                              ; preds = %b65, %b10
  %i74 = phi i32 [ 0, %b10 ], [ %v82, %b65 ]
  %c75 = phi i64 [ %v51, %b10 ], [ %p2, %b65 ]
  %c76 = phi <3 x float> [ %v70, %b10 ], [ %c78, %b65 ]
  %c77 = phi double [ %v3, %b10 ], [ %v3, %b65 ]
  %c78 = phi <3 x float> [ %v70, %b10 ], [ %c78, %b65 ]
  %v79 = call <8 x i16> @llvm.bitreverse.v8i16(<8 x i16> %v28)
  %v80 = and i64 %v62, 3
  %v81 = getelementptr inbounds i1, ptr @g3, i64 %v80
  store i1 false, ptr %v81, align 1
  %v82 = add i32 %i74, 2
  %v83 = icmp ult i32 %v82, %v73
  br i1 %v83, label %b65, label %b66

b66:                                              ; preds = %b65
  %v84 = phi <8 x i16> [ %v28, %b65 ]
  %v85 = phi <3 x float> [ zeroinitializer, %b65 ]
  %v86 = phi <3 x float> [ %c78, %b65 ]
  %v87 = and i64 %v50, 7
  %v88 = getelementptr inbounds i33, ptr @g2, i64 %v87
  %v89 = load i33, ptr %v88, align 8
  br i1 true, label %b90, label %b91

b90:                                              ; preds = %b66
  %v93 = trunc i32 %p0 to i8
  %v94 = insertelement <16 x i8> poison, i8 %v93, i32 0
  %v95 = shufflevector <16 x i8> %v94, <16 x i8> poison, <16 x i32> zeroinitializer
  %v96 = add <16 x i8> %v95, <i8 -1, i8 1, i8 -1, i8 21, i8 76, i8 -6, i8 112, i8 -30, i8 127, i8 127, i8 -12, i8 4, i8 2, i8 -1, i8 -1, i8 -1>
  %v97 = sub <16 x i8> %v96, %v96
  %v98 = xor i48 %v53, %v53
  br label %b92

b91:                                              ; preds = %b66
  br i1 %v22, label %b99, label %b100

b99:                                              ; preds = %b91
  %v102 = and i64 1848174078065434997, 7
  %v103 = getelementptr inbounds i33, ptr @g2, i64 %v102
  store i33 %v89, ptr %v103, align 8
  %v104 = and i5 1, 3
  %v105 = shl i5 -16, %v104
  %v106 = trunc i32 %p1 to i16
  %v107 = sitofp i16 %v106 to double
  %v108 = insertelement <2 x double> poison, double %v107, i32 0
  %v109 = shufflevector <2 x double> %v108, <2 x double> poison, <2 x i32> zeroinitializer
  %v110 = fadd <2 x double> %v109, <double -1.500000e+00, double 5.000000e-01>
  %v111 = fdiv <2 x double> %v110, zeroinitializer
  %v112 = insertelement <3 x float> %v86, float %v46, i32 2
  br label %b101

b100:                                             ; preds = %b91
  %v113 = trunc <3 x i32> %v7 to <3 x i16>
  %v114 = sext i1 %v22 to i17
  %v115 = and i17 -65536, %v114
  br i1 %v22, label %b116, label %b118

b116:                                             ; preds = %b100
  %v121 = trunc i64 %v50 to i32
  %v122 = insertelement <8 x i32> poison, i32 %v121, i32 0
  %v123 = shufflevector <8 x i32> %v122, <8 x i32> poison, <8 x i32> zeroinitializer
  %v124 = add <8 x i32> %v123, zeroinitializer
  %v125 = zext i7 %v54 to i128
  %v126 = and i32 %p1, 7
  %v127 = or i32 %v126, 1
  %v128 = mul i32 %v127, 3
  br label %b119

b119:                                             ; preds = %b145, %b116
  %i129 = phi i32 [ 0, %b116 ], [ %v151, %b145 ]
  %c130 = phi <8 x i32> [ %v124, %b116 ], [ %v124, %b145 ]
  %c131 = phi i32 [ %v4, %b116 ], [ %v149, %b145 ]
  %c132 = phi i128 [ %v125, %b116 ], [ %v125, %b145 ]
  %v133 = fdiv double %v3, %v3
  %v134 = trunc i48 %v53 to i8
  %v135 = insertelement <8 x i8> poison, i8 %v134, i32 0
  %v136 = shufflevector <8 x i8> %v135, <8 x i8> poison, <8 x i32> zeroinitializer
  %v137 = add <8 x i8> %v136, <i8 127, i8 64, i8 -1, i8 -128, i8 -3, i8 1, i8 -128, i8 -1>
  %v138 = sub <8 x i8> %v137, %v137
  %v139 = trunc i64 %v51 to i16
  %v140 = insertelement <16 x i16> poison, i16 %v139, i32 0
  %v141 = shufflevector <16 x i16> %v140, <16 x i16> poison, <16 x i32> zeroinitializer
  %v142 = add <16 x i16> %v141, <i16 0, i16 32767, i16 -2786, i16 -32768, i16 -32768, i16 -32768, i16 -32768, i16 -1, i16 3, i16 3, i16 -5267, i16 0, i16 2, i16 32767, i16 3, i16 -8770>
  %v143 = sub <16 x i16> <i16 32767, i16 -32768, i16 32767, i16 3, i16 128, i16 -1, i16 -1, i16 -32768, i16 5028, i16 3, i16 32767, i16 16384, i16 -1, i16 1, i16 -1, i16 3>, %v142
  %v144 = urem i64 %v50, 433787276677222174
  br i1 true, label %b120, label %b145

b145:                                             ; preds = %b119
  %v146 = and i64 %v50, 31
  %v147 = getelementptr inbounds i16, ptr @g5, i64 %v146
  %v148 = load i16, ptr %v147, align 2
  %v149 = mul i32 %v121, %i129
  %v150 = call <3 x float> @llvm.fma.v3f32(<3 x float> %v86, <3 x float> %v85, <3 x float> zeroinitializer)
  %v151 = add i32 %i129, 3
  %v152 = icmp ne i32 %v151, %v128
  br i1 %v152, label %b119, label %b120

b120:                                             ; preds = %b145, %b119
  %v153 = phi i32 [ %c131, %b119 ], [ 2147483647, %b145 ]
  %v154 = sext i1 %v56 to i128
  %v155 = sub i128 %v154, %v154
  br label %b118

b118:                                             ; preds = %b120, %b100
  %v156 = phi i128 [ -1, %b100 ], [ %v154, %b120 ]
  %v157 = phi i128 [ 1099511627776, %b100 ], [ %v154, %b120 ]
  br label %b101

b101:                                             ; preds = %b118, %b99
  %v158 = phi <3 x float> [ %v86, %b99 ], [ %v85, %b118 ]
  %v159 = phi i16 [ %v47, %b99 ], [ %v44, %b118 ]
  br label %b92

b92:                                              ; preds = %b101, %b90
  %v160 = phi i8 [ %v57, %b90 ], [ %v57, %b101 ]
  %v161 = phi i48 [ %v98, %b90 ], [ %v52, %b101 ]
  %v162 = phi i48 [ %v52, %b90 ], [ %v52, %b101 ]
  ret i32 %p1
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i48 @llvm.ssub.sat.i48(i48, i48) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i16> @llvm.bitreverse.v8i16(<8 x i16>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <3 x float> @llvm.fma.v3f32(<3 x float>, <3 x float>, <3 x float>) #1

; Function Attrs: noinline
define double @f2() #3 {
entry:
  %v327 = add i32 -2147483648, 67108864
  %v328 = sext i32 %v327 to i64
  %v329 = and i64 %v328, 3
  %v330 = getelementptr inbounds i1, ptr @g3, i64 %v329
  %v331 = load i1, ptr %v330, align 1
  %v332 = xor i32 %v327, %v327
  %v333 = and i32 %v332, 31
  %v334 = ashr i32 %v332, %v333
  store <2 x i32> <i32 -1, i32 356520600>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 14), align 8
  %v335 = trunc i64 %v328 to i16
  %v336 = sitofp i16 %v335 to float
  %v337 = fadd float %v336, %v336
  %v338 = and i64 %v328, 3
  %v339 = getelementptr inbounds i32, ptr @g0, i64 %v338
  %v340 = load i32, ptr %v339, align 4
  %v341 = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %v334, i32 %v334)
  %v342 = extractvalue { i32, i1 } %v341, 0
  %v343 = extractvalue { i32, i1 } %v341, 1
  %v344 = and i64 %v328, 3
  %v345 = getelementptr inbounds i1, ptr @g3, i64 %v344
  store i1 %v343, ptr %v345, align 1
  %v346 = zext i1 %v331 to i8
  %v347 = insertelement <8 x i8> poison, i8 %v346, i32 0
  %v348 = shufflevector <8 x i8> %v347, <8 x i8> poison, <8 x i32> zeroinitializer
  %v349 = add <8 x i8> %v348, <i8 1, i8 1, i8 43, i8 1, i8 8, i8 2, i8 55, i8 5>
  %v350 = xor <8 x i8> <i8 -128, i8 1, i8 127, i8 -1, i8 8, i8 -128, i8 127, i8 -128>, %v349
  %v351 = sext i8 %v346 to i16
  %v352 = uitofp i16 %v351 to double
  %v353 = fsub double 0.000000e+00, %v352
  %v354 = and i64 %v328, 7
  %v355 = getelementptr inbounds i33, ptr @g2, i64 %v354
  %v356 = sext i8 %v346 to i33
  store i33 %v356, ptr %v355, align 8
  %v357 = trunc i64 %v328 to i8
  %v358 = insertelement <16 x i8> poison, i8 %v357, i32 0
  %v359 = shufflevector <16 x i8> %v358, <16 x i8> poison, <16 x i32> zeroinitializer
  %v360 = add <16 x i8> %v359, <i8 1, i8 0, i8 3, i8 -1, i8 -128, i8 2, i8 32, i8 2, i8 -128, i8 -128, i8 2, i8 -128, i8 127, i8 -128, i8 -1, i8 -128>
  %v361 = shufflevector <16 x i8> %v360, <16 x i8> %v360, <16 x i32> <i32 12, i32 19, i32 1, i32 6, i32 9, i32 14, i32 11, i32 12, i32 20, i32 4, i32 3, i32 16, i32 25, i32 31, i32 15, i32 1>
  %v362 = and i64 %v328, 7
  %v363 = getelementptr inbounds i33, ptr @g2, i64 %v362
  store i33 %v356, ptr %v363, align 8
  %v364 = and i64 %v328, 31
  %v365 = getelementptr inbounds i16, ptr @g5, i64 %v364
  store i16 %v351, ptr %v365, align 2
  %v366 = add i33 %v356, %v356
  %v367 = call i64 @f1(float %v336, <8 x i8> %v349, i64 %v328, <2 x double> <double 1.000000e+00, double -7.250000e+00>, i16 %v351)
  %v368 = zext i1 %v331 to i16
  %v369 = insertelement <8 x i16> poison, i16 %v368, i32 0
  %v370 = shufflevector <8 x i16> %v369, <8 x i16> poison, <8 x i32> zeroinitializer
  %v371 = add <8 x i16> %v370, <i16 32767, i16 -14086, i16 -1, i16 -1, i16 1, i16 -32768, i16 -32768, i16 -29479>
  %v372 = zext <8 x i16> %v371 to <8 x i64>
  %v373 = trunc i64 %v367 to i32
  %v374 = call <8 x i8> @llvm.uadd.sat.v8i8(<8 x i8> %v349, <8 x i8> %v349)
  %v375 = trunc i32 %v342 to i16
  %v376 = sitofp i16 %v375 to float
  %v377 = insertelement <4 x float> poison, float %v376, i32 0
  %v378 = shufflevector <4 x float> %v377, <4 x float> poison, <4 x i32> zeroinitializer
  %v379 = fadd <4 x float> %v378, <float -0.000000e+00, float -0.000000e+00, float 1.000000e+06, float 3.000000e+00>
  %v380 = fpext <4 x float> %v379 to <4 x double>
  %v381 = trunc i32 %v334 to i16
  %v382 = insertelement <16 x i16> poison, i16 %v381, i32 0
  %v383 = shufflevector <16 x i16> %v382, <16 x i16> poison, <16 x i32> zeroinitializer
  %v384 = add <16 x i16> %v383, <i16 3, i16 32767, i16 3, i16 16384, i16 32767, i16 2, i16 32767, i16 32767, i16 -1, i16 32767, i16 0, i16 -32768, i16 -1, i16 1024, i16 -32768, i16 512>
  %v385 = mul <16 x i16> %v384, %v384
  %v386 = and i64 %v328, 3
  %v387 = getelementptr inbounds i32, ptr @g0, i64 %v386
  store i32 %v340, ptr %v387, align 4
  %v388 = add i16 %v375, %v368
  %v389 = sub <16 x i8> %v360, %v361
  %v390 = mul i64 7923224249368459153, %v367
  %v391 = and i64 %v328, 3
  %v392 = getelementptr inbounds i32, ptr @g0, i64 %v391
  store i32 %v327, ptr %v392, align 4
  %v393 = and i64 %v367, 3
  %v394 = getelementptr inbounds <8 x i16>, ptr @g1, i64 %v393
  %v395 = load <8 x i16>, ptr %v394, align 16
  %v396 = trunc i64 %v328 to i32
  %v397 = zext i16 %v375 to i128
  %v398 = add i128 %v397, %v397
  call void @llvm.memset.p0.i64(ptr @g0, i8 64, i64 6, i1 false)
  %v399 = trunc i64 %v328 to i8
  %v400 = insertelement <32 x i8> poison, i8 %v399, i32 0
  %v401 = shufflevector <32 x i8> %v400, <32 x i8> poison, <32 x i32> zeroinitializer
  %v402 = add <32 x i8> %v401, <i8 -78, i8 -43, i8 2, i8 2, i8 1, i8 1, i8 127, i8 -73, i8 64, i8 -128, i8 127, i8 127, i8 -1, i8 4, i8 12, i8 -128, i8 -125, i8 1, i8 2, i8 3, i8 -108, i8 -15, i8 106, i8 -128, i8 1, i8 1, i8 -128, i8 64, i8 -128, i8 -65, i8 1, i8 127>
  %v403 = shufflevector <32 x i8> zeroinitializer, <32 x i8> %v402, <32 x i32> <i32 0, i32 32, i32 1, i32 33, i32 2, i32 34, i32 3, i32 35, i32 4, i32 36, i32 5, i32 37, i32 6, i32 38, i32 7, i32 39, i32 8, i32 40, i32 9, i32 41, i32 10, i32 42, i32 11, i32 43, i32 12, i32 44, i32 13, i32 45, i32 14, i32 46, i32 15, i32 47>
  %v404 = call i64 @llvm.sadd.sat.i64(i64 %v328, i64 -9223372036854775808)
  %v405 = and i64 %v367, 3
  %v406 = getelementptr inbounds i32, ptr @g0, i64 %v405
  store i32 %v327, ptr %v406, align 4
  %v407 = sub i64 -1, %v367
  %v408 = insertelement <4 x i16> poison, i16 %v388, i32 0
  %v409 = shufflevector <4 x i16> %v408, <4 x i16> poison, <4 x i32> zeroinitializer
  %v410 = add <4 x i16> %v409, zeroinitializer
  %v411 = shufflevector <4 x i16> <i16 -32768, i16 8192, i16 -32768, i16 -32768>, <4 x i16> %v410, <4 x i32> <i32 0, i32 4, i32 1, i32 5>
  %v412 = zext i16 %v351 to i48
  %v413 = call i48 @llvm.ctpop.i48(i48 %v412)
  %v414 = and i64 %v404, 31
  %v415 = getelementptr inbounds i16, ptr @g5, i64 %v414
  %v416 = load i16, ptr %v415, align 2
  %v417 = fneg double %v353
  %v418 = and i64 %v404, 3
  %v419 = getelementptr inbounds i1, ptr @g3, i64 %v418
  %v420 = load i1, ptr %v419, align 1
  br i1 %v343, label %b421, label %b423

b421:                                             ; preds = %entry
  %v426 = trunc i64 %v404 to i32
  %v427 = insertelement <8 x i32> poison, i32 %v426, i32 0
  %v428 = shufflevector <8 x i32> %v427, <8 x i32> poison, <8 x i32> zeroinitializer
  %v429 = add <8 x i32> %v428, zeroinitializer
  br label %b424

b424:                                             ; preds = %b451, %b421
  %i430 = phi i8 [ 0, %b421 ], [ %v458, %b451 ]
  %c431 = phi i64 [ %v407, %b421 ], [ -1, %b451 ]
  %c432 = phi <8 x i32> [ %v429, %b421 ], [ %c432, %b451 ]
  %c433 = phi <8 x i8> [ %v349, %b421 ], [ %v349, %b451 ]
  %v434 = call i32 @llvm.ctpop.i32(i32 %v340)
  %v435 = and i64 %v390, 3
  %v436 = getelementptr inbounds i1, ptr @g3, i64 %v435
  store i1 %v420, ptr %v436, align 1
  %v437 = trunc i64 %v404 to i7
  %v438 = icmp ugt i7 %v437, %v437
  %v439 = icmp sge <8 x i16> zeroinitializer, %v395
  %v440 = select <8 x i1> %v439, <8 x i16> %v371, <8 x i16> <i16 128, i16 -32768, i16 512, i16 -32768, i16 -7773, i16 1, i16 8, i16 3>
  %v441 = sext i8 %v346 to i64
  %v442 = insertelement <4 x i64> poison, i64 %v441, i32 0
  %v443 = shufflevector <4 x i64> %v442, <4 x i64> poison, <4 x i32> zeroinitializer
  %v444 = add <4 x i64> %v443, <i64 -1, i64 9223372036854775807, i64 9223372036854775807, i64 -7898924359811461476>
  %v445 = shufflevector <4 x i64> <i64 3, i64 -1, i64 9223372036854775807, i64 -9223372036854775808>, <4 x i64> %v444, <4 x i32> <i32 1, i32 0, i32 1, i32 6>
  store i1 %v343, ptr getelementptr inbounds ([4 x i1], ptr @g3, i64 0, i64 1), align 1
  %v446 = and i64 %v390, 3
  %v447 = getelementptr inbounds i32, ptr @g0, i64 %v446
  %v448 = load i32, ptr %v447, align 4
  %v449 = and i64 %v441, 31
  %v450 = getelementptr inbounds i16, ptr @g5, i64 %v449
  store i16 %v388, ptr %v450, align 2
  br i1 %v438, label %b425, label %b451

b451:                                             ; preds = %b424
  %v452 = add i32 %v448, %v434
  %v453 = and i64 %v404, 3
  %v454 = getelementptr inbounds i1, ptr @g3, i64 %v453
  store i1 %v331, ptr %v454, align 1
  %v455 = and i64 %v404, 63
  %v456 = getelementptr inbounds <2 x i32>, ptr @g4, i64 %v455
  %v457 = load <2 x i32>, ptr %v456, align 8
  %v458 = add i8 %i430, 3
  %v459 = icmp ne i8 %v458, 111
  br i1 %v459, label %b424, label %b425

b425:                                             ; preds = %b451, %b424
  %v460 = phi i32 [ %v426, %b424 ], [ %v452, %b451 ]
  %v461 = phi <8 x i32> [ %c432, %b424 ], [ %v429, %b451 ]
  %v462 = urem i33 1048576, 10000
  %v463 = fcmp ord double %v352, %v352
  %v464 = sitofp i16 %v375 to float
  %v465 = insertelement <8 x float> poison, float %v464, i32 0
  %v466 = shufflevector <8 x float> %v465, <8 x float> poison, <8 x i32> zeroinitializer
  %v467 = fadd <8 x float> %v466, <float -7.250000e+00, float 1.024000e+03, float -7.250000e+00, float -1.500000e+00, float -0.000000e+00, float 1.024000e+03, float 3.000000e+00, float -1.500000e+00>
  %v468 = select i1 %v463, <8 x float> <float 1.024000e+03, float -0.000000e+00, float 1.000000e+06, float 1.024000e+03, float -7.250000e+00, float 1.024000e+03, float 1.024000e+03, float 0.000000e+00>, <8 x float> %v467
  %v469 = bitcast <16 x i8> %v360 to i128
  %v470 = and i64 %v328, 3
  %v471 = getelementptr inbounds i32, ptr @g0, i64 %v470
  store i32 %v342, ptr %v471, align 4
  br label %b423

b423:                                             ; preds = %b425, %entry
  %v472 = phi i33 [ %v356, %entry ], [ 3, %b425 ]
  %v473 = phi <8 x float> [ zeroinitializer, %entry ], [ %v467, %b425 ]
  %v474 = phi i32 [ %v396, %entry ], [ %v396, %b425 ]
  %v475 = trunc i32 %v474 to i17
  %v476 = call i17 @llvm.umin.i17(i17 %v475, i17 %v475)
  ret double %v353
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i8> @llvm.uadd.sat.v8i8(<8 x i8>, <8 x i8>) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.sadd.sat.i64(i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i48 @llvm.ctpop.i48(i48) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i17 @llvm.umin.i17(i17, i17) #1

define i16 @f3(<3 x float> %p0) {
entry:
  %v477 = fadd <8 x float> <float 1.024000e+03, float 5.000000e-01, float -7.250000e+00, float 1.000000e+06, float 3.000000e+00, float 3.000000e+00, float -1.500000e+00, float 1.024000e+03>, <float 5.000000e-01, float -7.250000e+00, float -7.250000e+00, float 1.024000e+03, float 1.000000e+00, float 3.000000e+00, float 3.000000e+00, float 1.024000e+03>
  %v478 = fdiv <2 x float> <float 1.000000e+00, float -1.500000e+00>, zeroinitializer
  %v479 = and i32 131072, 31
  %v480 = lshr i32 1235961229, %v479
  %v481 = zext i32 %v480 to i64
  %v482 = insertelement <2 x i64> poison, i64 %v481, i32 0
  %v483 = shufflevector <2 x i64> %v482, <2 x i64> poison, <2 x i32> zeroinitializer
  %v484 = add <2 x i64> %v483, <i64 274877906944, i64 -9223372036854775808>
  %v485 = shufflevector <2 x i64> %v484, <2 x i64> <i64 -9223372036854775808, i64 4375533252904108257>, <2 x i32> <i32 1, i32 1>
  %v486 = trunc i32 %v480 to i16
  %v487 = uitofp i16 %v486 to double
  %v488 = fadd double 0.000000e+00, %v487
  %v489 = and i64 %v481, 3
  %v490 = getelementptr inbounds i32, ptr @g0, i64 %v489
  store i32 %v480, ptr %v490, align 4
  %v491 = fcmp one double %v488, %v488
  %v492 = trunc i64 %v481 to i32
  %v493 = insertelement <2 x i32> poison, i32 %v492, i32 0
  %v494 = shufflevector <2 x i32> %v493, <2 x i32> poison, <2 x i32> zeroinitializer
  %v495 = add <2 x i32> %v494, <i32 4, i32 -1>
  %v496 = icmp ule <2 x i32> %v495, %v495
  %v497 = and i64 -1, 3
  %v498 = getelementptr inbounds i1, ptr @g3, i64 %v497
  %v499 = load i1, ptr %v498, align 1
  %v500 = call double @llvm.round.f64(double %v488)
  %v501 = trunc i32 %v492 to i7
  %v502 = add i7 %v501, %v501
  br i1 %v499, label %b503, label %b504

b503:                                             ; preds = %entry
  %v506 = add i64 %v481, %v481
  br label %b505

b504:                                             ; preds = %entry
  %v507 = insertelement <8 x i16> poison, i16 %v486, i32 0
  %v508 = shufflevector <8 x i16> %v507, <8 x i16> poison, <8 x i32> zeroinitializer
  %v509 = add <8 x i16> %v508, <i16 32767, i16 1, i16 32767, i16 10264, i16 16384, i16 0, i16 32, i16 -32768>
  %v510 = icmp uge <8 x i16> %v509, %v509
  %v511 = select <8 x i1> %v510, <8 x i16> %v509, <8 x i16> %v509
  %v512 = call double @llvm.vector.reduce.fadd.v4f64(double 5.000000e-01, <4 x double> <double 1.000000e+00, double -0.000000e+00, double 0.000000e+00, double 5.000000e-01>)
  br label %b505

b505:                                             ; preds = %b504, %b503
  %v513 = phi i64 [ %v506, %b503 ], [ %v481, %b504 ]
  %v514 = call i1 @llvm.usub.sat.i1(i1 %v499, i1 %v491)
  %v515 = add i32 %v492, %v492
  %v516 = trunc i64 %v513 to i16
  %v517 = insertelement <8 x i16> poison, i16 %v516, i32 0
  %v518 = shufflevector <8 x i16> %v517, <8 x i16> poison, <8 x i32> zeroinitializer
  %v519 = add <8 x i16> %v518, <i16 -27753, i16 32767, i16 -32768, i16 -32768, i16 -16861, i16 -32768, i16 -32768, i16 -28603>
  %v520 = icmp eq <8 x i16> %v519, %v519
  %v521 = select <8 x i1> %v520, <8 x i16> <i16 0, i16 -12518, i16 -1, i16 32767, i16 4793, i16 3, i16 2, i16 -23448>, <8 x i16> <i16 -11686, i16 2, i16 2, i16 -1, i16 -32768, i16 -1, i16 -32768, i16 -32768>
  %v524 = sext i1 %v514 to i64
  %v525 = insertelement <4 x i64> poison, i64 %v524, i32 0
  %v526 = shufflevector <4 x i64> %v525, <4 x i64> poison, <4 x i32> zeroinitializer
  %v527 = add <4 x i64> %v526, <i64 8796093022208, i64 2, i64 1, i64 -5979178683525637779>
  %v528 = and i32 %v515, 7
  %v529 = or i32 %v528, 1
  %v530 = mul i32 %v529, 3
  br label %b522

b522:                                             ; preds = %b542, %b505
  %i531 = phi i32 [ 0, %b505 ], [ %v548, %b542 ]
  %c532 = phi i64 [ %v481, %b505 ], [ %v481, %b542 ]
  %c533 = phi <4 x i64> [ %v527, %b505 ], [ %v527, %b542 ]
  %c534 = phi i16 [ %v516, %b505 ], [ %c534, %b542 ]
  %v535 = zext i1 %v499 to i16
  %v536 = insertelement <4 x i16> poison, i16 %v535, i32 0
  %v537 = shufflevector <4 x i16> %v536, <4 x i16> poison, <4 x i32> zeroinitializer
  %v538 = add <4 x i16> %v537, <i16 -1, i16 32767, i16 -19364, i16 32767>
  %v539 = add <4 x i16> %v538, %v538
  %v540 = or <4 x i16> %v538, %v538
  %v541 = load <8 x i16>, ptr @g1, align 16
  br i1 %v514, label %b523, label %b542

b542:                                             ; preds = %b522
  %v543 = trunc i64 %c532 to i32
  %v544 = insertelement <4 x i32> poison, i32 %v543, i32 0
  %v545 = shufflevector <4 x i32> %v544, <4 x i32> poison, <4 x i32> zeroinitializer
  %v546 = add <4 x i32> %v545, <i32 -500891894, i32 -2147483648, i32 -2147483648, i32 2147483647>
  %v547 = call <4 x i32> @llvm.bitreverse.v4i32(<4 x i32> %v546)
  %v548 = add i32 %i531, 3
  %v549 = icmp ne i32 %v548, %v530
  br i1 %v549, label %b522, label %b523

b523:                                             ; preds = %b542, %b522
  %v550 = phi i16 [ %c534, %b522 ], [ %v535, %b542 ]
  %v551 = phi i64 [ %v524, %b522 ], [ %v513, %b542 ]
  %v552 = trunc i32 %v492 to i24
  %v553 = icmp ult i24 %v552, -8388608
  %v554 = sext i7 %v502 to i8
  %v555 = insertelement <32 x i8> poison, i8 %v554, i32 0
  %v556 = shufflevector <32 x i8> %v555, <32 x i8> poison, <32 x i32> zeroinitializer
  %v557 = add <32 x i8> %v556, zeroinitializer
  %v558 = icmp eq <32 x i8> %v557, %v557
  %v559 = select <32 x i1> %v558, <32 x i8> %v557, <32 x i8> zeroinitializer
  %v560 = and i64 -1, 3
  %v561 = getelementptr inbounds i32, ptr @g0, i64 %v560
  %v562 = load i32, ptr %v561, align 4
  %v563 = and i64 %v513, 3
  %v564 = getelementptr inbounds i32, ptr @g0, i64 %v563
  store i32 %v480, ptr %v564, align 4
  %v565 = sext i8 %v554 to i64
  %v566 = and i64 %v513, 3
  %v567 = getelementptr inbounds <8 x i16>, ptr @g1, i64 %v566
  store <8 x i16> %v519, ptr %v567, align 16
  %v568 = and i64 %v481, 3
  %v569 = getelementptr inbounds i32, ptr @g0, i64 %v568
  %v570 = load i32, ptr %v569, align 4
  %v571 = and i7 %v501, %v501
  %v572 = zext i7 %v501 to i32
  %v573 = insertelement <8 x i32> poison, i32 %v572, i32 0
  %v574 = shufflevector <8 x i32> %v573, <8 x i32> poison, <8 x i32> zeroinitializer
  %v575 = add <8 x i32> %v574, <i32 0, i32 4194304, i32 -2147483648, i32 -2147483648, i32 -2147483648, i32 2147483647, i32 -2147483648, i32 0>
  %v576 = and <8 x i32> %v575, splat (i32 31)
  %v577 = shl <8 x i32> %v575, %v576
  store <2 x i32> %v495, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 41), align 8
  %v578 = and i32 -2147483648, 15
  switch i32 %v578, label %b580 [
    i32 13, label %b581
    i32 12, label %b582
    i32 4, label %b583
    i32 14, label %b581
    i32 3, label %b582
    i32 9, label %b583
    i32 15, label %b581
    i32 10, label %b582
  ]

b581:                                             ; preds = %b523, %b523, %b523
  %v584 = call double @llvm.rint.f64(double %v487)
  %v585 = sext i32 %v562 to i64
  %v586 = insertelement <4 x i64> poison, i64 %v585, i32 0
  %v587 = shufflevector <4 x i64> %v586, <4 x i64> poison, <4 x i32> zeroinitializer
  %v588 = add <4 x i64> %v587, zeroinitializer
  %v589 = shufflevector <4 x i64> %v588, <4 x i64> %v588, <4 x i32> <i32 0, i32 5, i32 2, i32 7>
  br label %b579

b582:                                             ; preds = %b523, %b523, %b523
  %v590 = sub i64 %v481, %v481
  %v591 = call i1 @llvm.sadd.sat.i1(i1 %v553, i1 %v514)
  %v592 = zext i16 %v550 to i32
  %v593 = insertelement <4 x i32> poison, i32 %v592, i32 0
  %v594 = shufflevector <4 x i32> %v593, <4 x i32> poison, <4 x i32> zeroinitializer
  %v595 = add <4 x i32> %v594, <i32 0, i32 1073741824, i32 -1, i32 -2147483648>
  %v596 = mul <4 x i32> %v595, %v595
  br label %b579

b583:                                             ; preds = %b523, %b523
  %v597 = call i64 @llvm.bswap.i64(i64 %v513)
  br label %b579

b580:                                             ; preds = %b523
  call void @llvm.memcpy.p0.p0.i64(ptr @g5, ptr @g1, i64 64, i1 false)
  br label %b579

b579:                                             ; preds = %b580, %b583, %b582, %b581
  %v598 = phi double [ %v488, %b581 ], [ %v488, %b582 ], [ %v500, %b583 ], [ %v488, %b580 ]
  %v599 = phi <4 x i64> [ %v589, %b581 ], [ <i64 9223372036854775807, i64 262144, i64 -2376518218962049630, i64 -3263258758022375414>, %b582 ], [ zeroinitializer, %b583 ], [ zeroinitializer, %b580 ]
  %v600 = phi i64 [ 288230376151711744, %b581 ], [ %v565, %b582 ], [ %v551, %b583 ], [ %v551, %b580 ]
  %v601 = call i16 @llvm.bswap.i16(i16 %v516)
  %v602 = icmp sgt i8 %v554, %v554
  %v603 = select i1 %v602, i5 15, i5 -16
  %v604 = insertelement <8 x i8> <i8 -128, i8 -81, i8 -1, i8 1, i8 -114, i8 -1, i8 -1, i8 1>, i8 %v554, i32 6
  %v605 = and i64 -1, 3
  %v606 = getelementptr inbounds i1, ptr @g3, i64 %v605
  %v607 = load i1, ptr %v606, align 1
  %v608 = and i64 %v565, 3
  %v609 = getelementptr inbounds i32, ptr @g0, i64 %v608
  %v610 = load i32, ptr %v609, align 4
  %v611 = and i64 %v513, 3
  %v612 = getelementptr inbounds i32, ptr @g0, i64 %v611
  store i32 %v572, ptr %v612, align 4
  call void @llvm.memcpy.p0.p0.i64(ptr @g5, ptr @g0, i64 3, i1 false)
  %v613 = sext i64 %v481 to i128
  %v614 = mul i128 %v613, %v613
  %v615 = and i64 %v481, 3
  %v616 = getelementptr inbounds i1, ptr @g3, i64 %v615
  store i1 %v602, ptr %v616, align 1
  %v617 = call i32 @llvm.abs.i32(i32 %v562, i1 false)
  br i1 true, label %b618, label %b620

b618:                                             ; preds = %b579
  %v621 = icmp ult i64 %v565, %v551
  %v622 = select i1 %v621, i64 %v481, i64 %v513
  %v623 = sub i128 %v614, %v614
  %v624 = or i8 127, %v554
  %v625 = trunc i32 %v617 to i17
  %v626 = call i17 @llvm.cttz.i17(i17 %v625, i1 false)
  br label %b620

b620:                                             ; preds = %b618, %b579
  %v627 = phi i8 [ %v554, %b579 ], [ %v554, %b618 ]
  %v628 = phi i1 [ %v607, %b579 ], [ %v602, %b618 ]
  %v629 = urem i32 %v610, 1715922531
  %v630 = sub i64 %v551, %v551
  ret i16 %v486
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.round.f64(double) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.vector.reduce.fadd.v4f64(double, <4 x double>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.usub.sat.i1(i1, i1) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i32> @llvm.bitreverse.v4i32(<4 x i32>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.rint.f64(double) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.sadd.sat.i1(i1, i1) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bswap.i16(i16) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i17 @llvm.cttz.i17(i17, i1 immarg) #2

define <2 x i32> @f4(<16 x i8> %p0, <16 x i8> %p1, i32 %p2, <4 x i32> %p3, i16 %p4, i8 %p5, i64 %p6) {
entry:
  %v631 = trunc i64 %p6 to i16
  %v632 = uitofp i16 %v631 to float
  %v633 = insertelement <3 x float> poison, float %v632, i32 0
  %v634 = shufflevector <3 x float> %v633, <3 x float> poison, <3 x i32> zeroinitializer
  %v635 = fadd <3 x float> %v634, <float -1.500000e+00, float 1.000000e+00, float -1.500000e+00>
  %v636 = fmul <3 x float> <float 3.000000e+00, float 1.024000e+03, float 1.024000e+03>, %v635
  %v637 = and i64 %p6, 3
  %v638 = getelementptr inbounds i32, ptr @g0, i64 %v637
  %v639 = load i32, ptr %v638, align 4
  %v640 = call i32 @llvm.fshr.i32(i32 %v639, i32 %v639, i32 %v639)
  %v641 = insertelement <8 x i8> poison, i8 %p5, i32 0
  %v642 = shufflevector <8 x i8> %v641, <8 x i8> poison, <8 x i32> zeroinitializer
  %v643 = add <8 x i8> %v642, <i8 127, i8 -128, i8 -128, i8 127, i8 -1, i8 -128, i8 16, i8 -128>
  %v644 = trunc i32 %v639 to i16
  %v645 = uitofp i16 %v644 to double
  %v646 = insertelement <2 x double> poison, double %v645, i32 0
  %v647 = shufflevector <2 x double> %v646, <2 x double> poison, <2 x i32> zeroinitializer
  %v648 = fadd <2 x double> %v647, <double -7.250000e+00, double -0.000000e+00>
  %v649 = call i64 @f1(float 5.000000e-01, <8 x i8> %v643, i64 34359738368, <2 x double> %v648, i16 %v644)
  %v650 = mul i32 %v639, %v640
  %v651 = trunc i16 %p4 to i1
  %v652 = or i1 %v651, %v651
  %v653 = icmp sgt i64 %v649, %p6
  %v654 = zext i1 %v653 to i128
  %v655 = icmp sle i128 %v654, %v654
  %v656 = select i1 %v655, i128 %v654, i128 %v654
  br i1 %v653, label %b657, label %b658

b657:                                             ; preds = %entry
  %v662 = and i8 1, 7
  %v663 = or i8 %v662, 1
  %v664 = mul i8 %v663, 2
  br label %b660

b660:                                             ; preds = %b660, %b657
  %i665 = phi i8 [ 0, %b657 ], [ %v681, %b660 ]
  %c666 = phi i32 [ %v639, %b657 ], [ %p2, %b660 ]
  %c667 = phi i5 [ 8, %b657 ], [ -16, %b660 ]
  %c668 = phi i32 [ %v650, %b657 ], [ %c666, %b660 ]
  %c669 = phi i64 [ %v649, %b657 ], [ %c669, %b660 ]
  %v670 = zext i1 %v652 to i8
  %v671 = insertelement <32 x i8> poison, i8 %v670, i32 0
  %v672 = shufflevector <32 x i8> %v671, <32 x i8> poison, <32 x i32> zeroinitializer
  %v673 = add <32 x i8> %v672, <i8 28, i8 4, i8 2, i8 127, i8 32, i8 2, i8 127, i8 -1, i8 -1, i8 2, i8 -113, i8 1, i8 32, i8 -1, i8 -128, i8 2, i8 -10, i8 1, i8 -128, i8 -1, i8 0, i8 25, i8 -128, i8 -128, i8 -1, i8 -1, i8 -1, i8 94, i8 -128, i8 -50, i8 -128, i8 0>
  %v674 = icmp sgt <32 x i8> %v673, %v673
  %v675 = select <32 x i1> %v674, <32 x i8> %v673, <32 x i8> zeroinitializer
  %v676 = fdiv <2 x double> %v648, %v648
  %v677 = or i32 %v639, %p2
  %v678 = and i64 %c669, 3
  %v679 = getelementptr inbounds i32, ptr @g0, i64 %v678
  %v680 = load i32, ptr %v679, align 4
  %v681 = add i8 %i665, 2
  %v682 = icmp ne i8 %v681, %v664
  br i1 %v682, label %b660, label %b661

b661:                                             ; preds = %b660
  %v683 = phi <32 x i1> [ zeroinitializer, %b660 ]
  %v684 = and i64 %v649, 3
  %v685 = getelementptr inbounds <8 x i16>, ptr @g1, i64 %v684
  %v686 = insertelement <8 x i16> poison, i16 %p4, i32 0
  %v687 = shufflevector <8 x i16> %v686, <8 x i16> poison, <8 x i32> zeroinitializer
  %v688 = add <8 x i16> %v687, <i16 32767, i16 -32768, i16 23509, i16 32767, i16 -1, i16 64, i16 3, i16 -1>
  store <8 x i16> %v688, ptr %v685, align 16
  br label %b659

b658:                                             ; preds = %entry
  %v691 = and i64 %p6, 7
  %v692 = or i64 %v691, 1
  %v693 = mul i64 %v692, 1
  br label %b689

b689:                                             ; preds = %b712, %b658
  %i694 = phi i64 [ 0, %b658 ], [ %v716, %b712 ]
  %c695 = phi i32 [ %v639, %b658 ], [ 1339613000, %b712 ]
  %v696 = fdiv double %v645, %v645
  %v697 = sext i16 %p4 to i64
  %v698 = insertelement <4 x i64> poison, i64 %v697, i32 0
  %v699 = shufflevector <4 x i64> %v698, <4 x i64> poison, <4 x i32> zeroinitializer
  %v700 = add <4 x i64> %v699, <i64 9223372036854775807, i64 -9223372036854775808, i64 -9223372036854775808, i64 -317162347739208755>
  %v701 = shufflevector <4 x i64> <i64 9223372036854775807, i64 9223372036854775807, i64 -9223372036854775808, i64 9223372036854775807>, <4 x i64> %v700, <4 x i32> <i32 3, i32 2, i32 1, i32 0>
  %v702 = and i64 %i694, 63
  %v703 = getelementptr inbounds <2 x i32>, ptr @g4, i64 %v702
  store <2 x i32> splat (i32 -2147483648), ptr %v703, align 8
  %v704 = call i32 @f0(i32 %v650, i32 %v650, i64 %v697)
  %v705 = trunc i64 %v649 to i48
  %v706 = mul i48 %v705, %v705
  %v707 = add i64 %p6, %i694
  %v708 = and i32 65536, 31
  %v709 = ashr i32 %c695, %v708
  br i1 %v651, label %b710, label %b712

b710:                                             ; preds = %b689
  %v713 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 28), align 2
  br label %b712

b712:                                             ; preds = %b710, %b689
  %v714 = phi i16 [ %v644, %b689 ], [ -32768, %b710 ]
  %v715 = phi i16 [ %v631, %b689 ], [ %v713, %b710 ]
  %v716 = add i64 %i694, 1
  %v717 = icmp ne i64 %v716, %v693
  br i1 %v717, label %b689, label %b690

b690:                                             ; preds = %b712
  %v718 = phi i64 [ %v697, %b712 ]
  %v719 = sext i1 %v651 to i8
  %v720 = insertelement <32 x i8> poison, i8 %v719, i32 0
  %v721 = shufflevector <32 x i8> %v720, <32 x i8> poison, <32 x i32> zeroinitializer
  %v722 = add <32 x i8> %v721, <i8 1, i8 127, i8 1, i8 127, i8 32, i8 -1, i8 2, i8 127, i8 99, i8 127, i8 -1, i8 -128, i8 4, i8 127, i8 -128, i8 -1, i8 127, i8 2, i8 2, i8 -1, i8 8, i8 -1, i8 2, i8 127, i8 1, i8 99, i8 97, i8 1, i8 114, i8 -1, i8 18, i8 64>
  %v723 = mul <32 x i8> %v722, %v722
  %v724 = call i8 @llvm.vector.reduce.umin.v8i8(<8 x i8> %v643)
  br label %b659

b659:                                             ; preds = %b690, %b661
  %v725 = phi <8 x i16> [ %v688, %b661 ], [ <i16 32767, i16 0, i16 -32768, i16 -1, i16 -1, i16 2, i16 32, i16 -1>, %b690 ]
  %v726 = phi <8 x i16> [ %v688, %b661 ], [ <i16 4, i16 4096, i16 -1, i16 3, i16 18038, i16 2, i16 256, i16 32767>, %b690 ]
  %v727 = icmp slt <2 x i64> <i64 -9223372036854775808, i64 -5357235214421540446>, <i64 4096, i64 9223372036854775807>
  %v728 = and i64 %v649, 3
  %v729 = getelementptr inbounds i1, ptr @g3, i64 %v728
  store i1 %v651, ptr %v729, align 1
  %v730 = fmul double %v645, %v645
  %v731 = xor i32 %p2, 1
  %v732 = fcmp one double %v645, %v645
  %v733 = and i64 %p6, 3
  %v734 = getelementptr inbounds i1, ptr @g3, i64 %v733
  store i1 %v655, ptr %v734, align 1
  %v735 = and i16 %p4, 15
  %v736 = lshr i16 %p4, %v735
  %v737 = sext i1 %v655 to i16
  %v738 = insertelement <4 x i16> poison, i16 %v737, i32 0
  %v739 = shufflevector <4 x i16> %v738, <4 x i16> poison, <4 x i32> zeroinitializer
  %v740 = add <4 x i16> %v739, <i16 -32768, i16 512, i16 -1, i16 32767>
  %v741 = shufflevector <4 x i16> %v740, <4 x i16> %v740, <4 x i32> <i32 0, i32 5, i32 2, i32 7>
  %v742 = trunc i64 %v649 to i32
  %v743 = insertelement <2 x i32> poison, i32 %v742, i32 0
  %v744 = shufflevector <2 x i32> %v743, <2 x i32> poison, <2 x i32> zeroinitializer
  %v745 = add <2 x i32> %v744, <i32 2083258893, i32 -2147483648>
  ret <2 x i32> %v745
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshr.i32(i32, i32, i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.umin.v8i8(<8 x i8>) #1

define float @f5(i64 %p0, <32 x i8> %p1) {
entry:
  %v746 = trunc i64 %p0 to i1
  %v747 = xor i1 false, %v746
  %v748 = mul <32 x i8> zeroinitializer, %p1
  %v749 = sext i1 %v747 to i32
  %v750 = insertelement <2 x i32> poison, i32 %v749, i32 0
  %v751 = shufflevector <2 x i32> %v750, <2 x i32> poison, <2 x i32> zeroinitializer
  %v752 = add <2 x i32> %v751, <i32 1, i32 -1>
  store <2 x i32> %v752, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 53), align 8
  %v753 = insertelement <8 x i32> poison, i32 %v749, i32 0
  %v754 = shufflevector <8 x i32> %v753, <8 x i32> poison, <8 x i32> zeroinitializer
  %v755 = add <8 x i32> %v754, <i32 16384, i32 0, i32 -1568744954, i32 2147483647, i32 2147483647, i32 2147483647, i32 4194304, i32 2147483647>
  %v756 = lshr <8 x i32> %v755, splat (i32 2)
  %v757 = lshr <8 x i32> %v755, splat (i32 2)
  %v758 = add nsw <8 x i32> %v756, %v757
  %v759 = sub nsw <8 x i32> %v756, %v757
  %v760 = add i16 -32768, -1
  %v761 = sext i1 %v747 to i16
  %v762 = and i64 %p0, 3
  %v763 = getelementptr inbounds i1, ptr @g3, i64 %v762
  %v764 = load i1, ptr %v763, align 1
  %v765 = sitofp i16 %v760 to double
  %v766 = insertelement <2 x double> poison, double %v765, i32 0
  %v767 = shufflevector <2 x double> %v766, <2 x double> poison, <2 x i32> zeroinitializer
  %v768 = fadd <2 x double> %v767, <double -1.500000e+00, double 0.000000e+00>
  %v769 = fmul <2 x double> %v768, <double 1.000000e+00, double 1.024000e+03>
  %v770 = sext i1 %v746 to i8
  %v771 = insertelement <16 x i8> poison, i8 %v770, i32 0
  %v772 = shufflevector <16 x i8> %v771, <16 x i8> poison, <16 x i32> zeroinitializer
  %v773 = add <16 x i8> %v772, <i8 16, i8 3, i8 8, i8 -1, i8 1, i8 -21, i8 48, i8 1, i8 -91, i8 -1, i8 -20, i8 -128, i8 16, i8 -1, i8 -49, i8 -128>
  %v774 = icmp uge <16 x i8> %v773, %v773
  %v775 = select <16 x i1> %v774, <16 x i8> zeroinitializer, <16 x i8> %v773
  br i1 %v764, label %b776, label %b778

b776:                                             ; preds = %entry
  call void @llvm.memset.p0.i64(ptr @g4, i8 %v770, i64 13, i1 false)
  br label %b778

b778:                                             ; preds = %b776, %entry
  %v779 = phi i32 [ %v749, %entry ], [ %v749, %b776 ]
  %v780 = phi i32 [ %v749, %entry ], [ %v749, %b776 ]
  %v781 = phi i32 [ %v749, %entry ], [ %v749, %b776 ]
  %v782 = sext i1 %v746 to i16
  %v783 = insertelement <4 x i16> poison, i16 %v782, i32 0
  %v784 = shufflevector <4 x i16> %v783, <4 x i16> poison, <4 x i32> zeroinitializer
  %v785 = add <4 x i16> %v784, zeroinitializer
  %v786 = call <4 x i16> @llvm.umax.v4i16(<4 x i16> %v785, <4 x i16> %v785)
  %v787 = zext i32 %v749 to i128
  %v788 = mul i128 %v787, %v787
  %v789 = and i64 %p0, 31
  %v790 = getelementptr inbounds i16, ptr @g5, i64 %v789
  %v791 = load i16, ptr %v790, align 2
  %v792 = add <2 x i32> <i32 -1226079533, i32 4>, %v752
  %v793 = and i64 %p0, 63
  %v794 = getelementptr inbounds <2 x i32>, ptr @g4, i64 %v793
  %v795 = load <2 x i32>, ptr %v794, align 8
  br i1 %v747, label %b796, label %b797

b796:                                             ; preds = %b778
  %v799 = zext i1 %v764 to i33
  store i33 %v799, ptr getelementptr inbounds ([8 x i33], ptr @g2, i64 0, i64 2), align 8
  %v800 = insertelement <16 x i16> poison, i16 %v760, i32 0
  %v801 = shufflevector <16 x i16> %v800, <16 x i16> poison, <16 x i32> zeroinitializer
  %v802 = add <16 x i16> %v801, zeroinitializer
  %v803 = icmp uge <16 x i16> %v802, %v802
  br label %b798

b797:                                             ; preds = %b778
  %v804 = sub i1 %v764, %v764
  %v805 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 30), align 8
  %v806 = and <2 x i32> <i32 -1, i32 16>, %v795
  %v807 = and i64 3, 7
  %v808 = getelementptr inbounds i33, ptr @g2, i64 %v807
  %v809 = load i33, ptr %v808, align 8
  br label %b798

b798:                                             ; preds = %b797, %b796
  %v810 = phi <16 x i16> [ %v802, %b796 ], [ <i16 1, i16 -1, i16 0, i16 -32768, i16 0, i16 -32768, i16 -11884, i16 32767, i16 1, i16 -1, i16 32767, i16 -32768, i16 32767, i16 -32768, i16 32767, i16 32767>, %b797 ]
  %v811 = phi <16 x i1> [ %v803, %b796 ], [ %v774, %b797 ]
  %v812 = phi <16 x i16> [ %v802, %b796 ], [ <i16 32, i16 3, i16 -32768, i16 32767, i16 -32768, i16 32767, i16 32767, i16 2, i16 -25572, i16 32767, i16 -32768, i16 32, i16 3, i16 1, i16 -32768, i16 -32768>, %b797 ]
  %v813 = sext i32 %v781 to i64
  %v814 = insertelement <4 x i64> poison, i64 %v813, i32 0
  %v815 = shufflevector <4 x i64> %v814, <4 x i64> poison, <4 x i32> zeroinitializer
  %v816 = add <4 x i64> %v815, zeroinitializer
  %v817 = add <4 x i64> %v816, %v816
  %v818 = call double @llvm.fabs.f64(double %v765)
  %v819 = call double @llvm.sqrt.f64(double %v818)
  %v820 = call i1 @llvm.smin.i1(i1 %v747, i1 %v746)
  %v821 = lshr i64 %v813, 2
  %v822 = lshr i64 %p0, 2
  %v823 = add nuw nsw i64 %v821, %v822
  %v824 = sub nsw i64 %v821, %v822
  %v825 = sub i128 %v788, %v787
  %v826 = call i32 @f0(i32 %v781, i32 %v779, i64 %v813)
  %v827 = call double @llvm.fabs.f64(double %v819)
  %v828 = and i64 %v823, 3
  %v829 = getelementptr inbounds i32, ptr @g0, i64 %v828
  store i32 %v749, ptr %v829, align 4
  %v830 = and i32 %v780, 31
  %v831 = shl i32 %v781, %v830
  %v832 = trunc i32 %v781 to i16
  %v833 = insertelement <8 x i16> poison, i16 %v832, i32 0
  %v834 = shufflevector <8 x i16> %v833, <8 x i16> poison, <8 x i32> zeroinitializer
  %v835 = add <8 x i16> %v834, <i16 -32768, i16 2, i16 -1, i16 3, i16 -32768, i16 14556, i16 -32768, i16 -1>
  store <8 x i16> %v835, ptr @g1, align 16
  %v836 = icmp ne i32 %v826, %v826
  %v837 = fcmp ule double %v827, %v765
  store i1 %v764, ptr getelementptr inbounds ([4 x i1], ptr @g3, i64 0, i64 3), align 1
  %v838 = and i64 %p0, 3
  %v839 = getelementptr inbounds i1, ptr @g3, i64 %v838
  %v840 = load i1, ptr %v839, align 1
  %v841 = add <2 x i32> %v752, %v795
  %v842 = trunc i128 %v788 to i8
  %v843 = insertelement <8 x i8> poison, i8 %v842, i32 0
  %v844 = shufflevector <8 x i8> %v843, <8 x i8> poison, <8 x i32> zeroinitializer
  %v845 = add <8 x i8> %v844, <i8 3, i8 79, i8 0, i8 2, i8 16, i8 1, i8 3, i8 1>
  %v846 = call <8 x i8> @llvm.fshl.v8i8(<8 x i8> %v845, <8 x i8> %v845, <8 x i8> %v845)
  %v847 = and i32 %v831, 3
  %v848 = insertelement <4 x i32> <i32 131072, i32 67108864, i32 2147483647, i32 2>, i32 3, i32 %v847
  br i1 %v836, label %b849, label %b850

b849:                                             ; preds = %b798
  %v852 = call i64 @llvm.sadd.sat.i64(i64 %p0, i64 %v824)
  %v853 = shufflevector <2 x i64> zeroinitializer, <2 x i64> <i64 -1, i64 0>, <2 x i32> <i32 1, i32 0>
  br label %b851

b850:                                             ; preds = %b798
  %v854 = icmp sgt i1 %v840, %v820
  %v855 = and i32 %v831, 31
  %v856 = shl i32 -1960022741, %v855
  br label %b851

b851:                                             ; preds = %b850, %b849
  %v857 = phi <2 x i64> [ %v853, %b849 ], [ <i64 -2731578367857915843, i64 -1>, %b850 ]
  %v858 = phi <2 x i64> [ %v853, %b849 ], [ <i64 9223372036854775807, i64 1>, %b850 ]
  %v859 = icmp ult <2 x i64> %v858, %v857
  %v860 = select <2 x i1> %v859, <2 x i64> %v858, <2 x i64> <i64 -9223372036854775808, i64 -1>
  %v861 = trunc i64 -1 to i32
  br label %b862

b862:                                             ; preds = %b862, %b851
  %i864 = phi i64 [ 0, %b851 ], [ %v877, %b862 ]
  %c865 = phi i16 [ %v832, %b851 ], [ %c865, %b862 ]
  %c866 = phi i128 [ %v788, %b851 ], [ %c866, %b862 ]
  %v867 = and i64 %v824, 3
  %v868 = getelementptr inbounds i32, ptr @g0, i64 %v867
  store i32 %v749, ptr %v868, align 4
  %v869 = and i64 %v823, 7
  %v870 = getelementptr inbounds i33, ptr @g2, i64 %v869
  %v871 = load i33, ptr %v870, align 8
  %v872 = fadd double %v819, %v819
  %v873 = and i64 %v823, 31
  %v874 = getelementptr inbounds i16, ptr @g5, i64 %v873
  store i16 %c865, ptr %v874, align 2
  %v875 = call <8 x i8> @llvm.smin.v8i8(<8 x i8> %v845, <8 x i8> %v845)
  %v876 = call <32 x i8> @llvm.abs.v32i8(<32 x i8> %p1, i1 false)
  %v877 = add i64 %i864, 1
  %v878 = icmp ne i64 %v877, 17
  br i1 %v878, label %b862, label %b863

b863:                                             ; preds = %b862
  %v879 = phi i33 [ %v871, %b862 ]
  %v880 = and i128 %v825, 127
  %v881 = lshr i128 %v825, %v880
  %v882 = sext i1 %v820 to i17
  %v883 = sub i17 %v882, %v882
  %v884 = call i64 @llvm.abs.i64(i64 %v813, i1 false)
  %v885 = call <2 x double> @llvm.roundeven.v2f64(<2 x double> %v768)
  %v886 = fdiv double %v827, %v765
  %v887 = sitofp i16 %v782 to float
  %v888 = insertelement <3 x float> poison, float %v887, i32 0
  %v889 = shufflevector <3 x float> %v888, <3 x float> poison, <3 x i32> zeroinitializer
  %v890 = fadd <3 x float> %v889, <float 3.000000e+00, float -0.000000e+00, float -7.250000e+00>
  %v891 = call <3 x float> @llvm.fma.v3f32(<3 x float> zeroinitializer, <3 x float> %v890, <3 x float> %v890)
  %v892 = icmp sle <32 x i8> %p1, %v748
  %v893 = select <32 x i1> %v892, <32 x i8> %p1, <32 x i8> %v748
  %v894 = lshr i64 %v813, 2
  %v895 = lshr i64 %p0, 2
  %v896 = add nsw i64 %v894, %v895
  %v897 = sub nsw i64 %v894, %v895
  %v898 = and i64 %v884, 3
  %v899 = getelementptr inbounds i32, ptr @g0, i64 %v898
  store i32 %v826, ptr %v899, align 4
  %v900 = xor i32 %v861, %v781
  %v901 = or <32 x i8> %p1, splat (i8 1)
  %v902 = udiv <32 x i8> %p1, %v901
  %v903 = trunc i32 %v779 to i5
  %v904 = icmp ne i5 %v903, %v903
  %v905 = select i1 %v904, i5 %v903, i5 %v903
  %v906 = call <8 x i8> @llvm.ctlz.v8i8(<8 x i8> %v845, i1 false)
  %v907 = sub i64 %v824, %v824
  %v908 = call <2 x i32> @f4(<16 x i8> %v773, <16 x i8> %v773, i32 %v781, <4 x i32> %v848, i16 32767, i8 %v770, i64 %v897)
  ret float %v887
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i16> @llvm.umax.v4i16(<4 x i16>, <4 x i16>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.sqrt.f64(double) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.smin.i1(i1, i1) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i8> @llvm.fshl.v8i8(<8 x i8>, <8 x i8>, <8 x i8>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i8> @llvm.smin.v8i8(<8 x i8>, <8 x i8>) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <32 x i8> @llvm.abs.v32i8(<32 x i8>, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.roundeven.v2f64(<2 x double>) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i8> @llvm.ctlz.v8i8(<8 x i8>, i1 immarg) #2

define i32 @main() {
entry:
  %v909 = call i32 @f0(i32 1360357203, i32 1, i64 -1)
  %v910 = zext i32 %v909 to i64
  %v911 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v912 = mul i64 %v911, 6364136223846793005
  %v913 = xor i64 %v912, %v910
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v913)
  %v914 = call i64 @f1(float -7.250000e+00, <8 x i8> <i8 32, i8 -1, i8 32, i8 82, i8 -128, i8 -50, i8 -1, i8 8>, i64 -1, <2 x double> splat (double -1.500000e+00), i16 -1)
  %v915 = call i64 @llvm.fshl.i64(i64 %v913, i64 %v913, i64 7)
  %v916 = mul i64 %v915, 6364136223846793005
  %v917 = xor i64 %v916, %v914
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v917)
  %v918 = call i64 @f1(float -1.500000e+00, <8 x i8> zeroinitializer, i64 -9223372036854775808, <2 x double> <double -7.250000e+00, double 1.000000e+06>, i16 1)
  %v919 = call i64 @llvm.fshl.i64(i64 %v917, i64 %v917, i64 7)
  %v920 = mul i64 %v919, 6364136223846793005
  %v921 = xor i64 %v920, %v918
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v921)
  %v922 = call double @f2()
  %v923 = fcmp uno double %v922, %v922
  %v924 = select i1 %v923, double 1.000000e+00, double %v922
  %v925 = bitcast double %v924 to i64
  %v926 = call i64 @llvm.fshl.i64(i64 %v921, i64 %v921, i64 7)
  %v927 = mul i64 %v926, 6364136223846793005
  %v928 = xor i64 %v927, %v925
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v928)
  %v929 = call i16 @f3(<3 x float> <float 5.000000e-01, float 3.000000e+00, float 0.000000e+00>)
  %v930 = zext i16 %v929 to i64
  %v931 = call i64 @llvm.fshl.i64(i64 %v928, i64 %v928, i64 7)
  %v932 = mul i64 %v931, 6364136223846793005
  %v933 = xor i64 %v932, %v930
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v933)
  %v934 = call i16 @f3(<3 x float> <float 0.000000e+00, float 1.000000e+06, float -7.250000e+00>)
  %v935 = zext i16 %v934 to i64
  %v936 = call i64 @llvm.fshl.i64(i64 %v933, i64 %v933, i64 7)
  %v937 = mul i64 %v936, 6364136223846793005
  %v938 = xor i64 %v937, %v935
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v938)
  %v939 = call <2 x i32> @f4(<16 x i8> <i8 -1, i8 -128, i8 -128, i8 0, i8 3, i8 -23, i8 -128, i8 1, i8 -73, i8 16, i8 -128, i8 127, i8 -1, i8 127, i8 82, i8 2>, <16 x i8> <i8 -1, i8 -128, i8 3, i8 2, i8 0, i8 99, i8 -128, i8 -1, i8 127, i8 -128, i8 -1, i8 1, i8 -128, i8 10, i8 -1, i8 -128>, i32 0, <4 x i32> <i32 0, i32 134217728, i32 2147483647, i32 -1>, i16 -32768, i8 127, i64 -3416654820958264268)
  %v940 = extractelement <2 x i32> %v939, i32 0
  %v941 = zext i32 %v940 to i64
  %v942 = call i64 @llvm.fshl.i64(i64 %v938, i64 %v938, i64 7)
  %v943 = mul i64 %v942, 6364136223846793005
  %v944 = xor i64 %v943, %v941
  %v945 = extractelement <2 x i32> %v939, i32 1
  %v946 = zext i32 %v945 to i64
  %v947 = call i64 @llvm.fshl.i64(i64 %v944, i64 %v944, i64 7)
  %v948 = mul i64 %v947, 6364136223846793005
  %v949 = xor i64 %v948, %v946
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v949)
  %v950 = call float @f5(i64 -1, <32 x i8> <i8 -21, i8 0, i8 1, i8 -1, i8 -128, i8 -1, i8 -128, i8 16, i8 4, i8 102, i8 0, i8 64, i8 3, i8 38, i8 -1, i8 -1, i8 -128, i8 -1, i8 1, i8 2, i8 66, i8 127, i8 -1, i8 -128, i8 -128, i8 3, i8 3, i8 127, i8 124, i8 44, i8 -1, i8 32>)
  %v951 = fcmp uno float %v950, %v950
  %v952 = select i1 %v951, float 1.000000e+00, float %v950
  %v953 = bitcast float %v952 to i32
  %v954 = zext i32 %v953 to i64
  %v955 = call i64 @llvm.fshl.i64(i64 %v949, i64 %v949, i64 7)
  %v956 = mul i64 %v955, 6364136223846793005
  %v957 = xor i64 %v956, %v954
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v957)
  %v958 = load i32, ptr @g0, align 4
  %v959 = zext i32 %v958 to i64
  %v960 = call i64 @llvm.fshl.i64(i64 %v957, i64 %v957, i64 7)
  %v961 = mul i64 %v960, 6364136223846793005
  %v962 = xor i64 %v961, %v959
  %v963 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  %v964 = zext i32 %v963 to i64
  %v965 = call i64 @llvm.fshl.i64(i64 %v962, i64 %v962, i64 7)
  %v966 = mul i64 %v965, 6364136223846793005
  %v967 = xor i64 %v966, %v964
  %v968 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 2), align 4
  %v969 = zext i32 %v968 to i64
  %v970 = call i64 @llvm.fshl.i64(i64 %v967, i64 %v967, i64 7)
  %v971 = mul i64 %v970, 6364136223846793005
  %v972 = xor i64 %v971, %v969
  %v973 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  %v974 = zext i32 %v973 to i64
  %v975 = call i64 @llvm.fshl.i64(i64 %v972, i64 %v972, i64 7)
  %v976 = mul i64 %v975, 6364136223846793005
  %v977 = xor i64 %v976, %v974
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v977)
  %v978 = load <8 x i16>, ptr @g1, align 16
  %v979 = extractelement <8 x i16> %v978, i32 0
  %v980 = zext i16 %v979 to i64
  %v981 = call i64 @llvm.fshl.i64(i64 %v977, i64 %v977, i64 7)
  %v982 = mul i64 %v981, 6364136223846793005
  %v983 = xor i64 %v982, %v980
  %v984 = extractelement <8 x i16> %v978, i32 1
  %v985 = zext i16 %v984 to i64
  %v986 = call i64 @llvm.fshl.i64(i64 %v983, i64 %v983, i64 7)
  %v987 = mul i64 %v986, 6364136223846793005
  %v988 = xor i64 %v987, %v985
  %v989 = extractelement <8 x i16> %v978, i32 2
  %v990 = zext i16 %v989 to i64
  %v991 = call i64 @llvm.fshl.i64(i64 %v988, i64 %v988, i64 7)
  %v992 = mul i64 %v991, 6364136223846793005
  %v993 = xor i64 %v992, %v990
  %v994 = extractelement <8 x i16> %v978, i32 3
  %v995 = zext i16 %v994 to i64
  %v996 = call i64 @llvm.fshl.i64(i64 %v993, i64 %v993, i64 7)
  %v997 = mul i64 %v996, 6364136223846793005
  %v998 = xor i64 %v997, %v995
  %v999 = extractelement <8 x i16> %v978, i32 4
  %v1000 = zext i16 %v999 to i64
  %v1001 = call i64 @llvm.fshl.i64(i64 %v998, i64 %v998, i64 7)
  %v1002 = mul i64 %v1001, 6364136223846793005
  %v1003 = xor i64 %v1002, %v1000
  %v1004 = extractelement <8 x i16> %v978, i32 5
  %v1005 = zext i16 %v1004 to i64
  %v1006 = call i64 @llvm.fshl.i64(i64 %v1003, i64 %v1003, i64 7)
  %v1007 = mul i64 %v1006, 6364136223846793005
  %v1008 = xor i64 %v1007, %v1005
  %v1009 = extractelement <8 x i16> %v978, i32 6
  %v1010 = zext i16 %v1009 to i64
  %v1011 = call i64 @llvm.fshl.i64(i64 %v1008, i64 %v1008, i64 7)
  %v1012 = mul i64 %v1011, 6364136223846793005
  %v1013 = xor i64 %v1012, %v1010
  %v1014 = extractelement <8 x i16> %v978, i32 7
  %v1015 = zext i16 %v1014 to i64
  %v1016 = call i64 @llvm.fshl.i64(i64 %v1013, i64 %v1013, i64 7)
  %v1017 = mul i64 %v1016, 6364136223846793005
  %v1018 = xor i64 %v1017, %v1015
  %v1019 = load <8 x i16>, ptr getelementptr inbounds ([4 x <8 x i16>], ptr @g1, i64 0, i64 1), align 16
  %v1020 = extractelement <8 x i16> %v1019, i32 0
  %v1021 = zext i16 %v1020 to i64
  %v1022 = call i64 @llvm.fshl.i64(i64 %v1018, i64 %v1018, i64 7)
  %v1023 = mul i64 %v1022, 6364136223846793005
  %v1024 = xor i64 %v1023, %v1021
  %v1025 = extractelement <8 x i16> %v1019, i32 1
  %v1026 = zext i16 %v1025 to i64
  %v1027 = call i64 @llvm.fshl.i64(i64 %v1024, i64 %v1024, i64 7)
  %v1028 = mul i64 %v1027, 6364136223846793005
  %v1029 = xor i64 %v1028, %v1026
  %v1030 = extractelement <8 x i16> %v1019, i32 2
  %v1031 = zext i16 %v1030 to i64
  %v1032 = call i64 @llvm.fshl.i64(i64 %v1029, i64 %v1029, i64 7)
  %v1033 = mul i64 %v1032, 6364136223846793005
  %v1034 = xor i64 %v1033, %v1031
  %v1035 = extractelement <8 x i16> %v1019, i32 3
  %v1036 = zext i16 %v1035 to i64
  %v1037 = call i64 @llvm.fshl.i64(i64 %v1034, i64 %v1034, i64 7)
  %v1038 = mul i64 %v1037, 6364136223846793005
  %v1039 = xor i64 %v1038, %v1036
  %v1040 = extractelement <8 x i16> %v1019, i32 4
  %v1041 = zext i16 %v1040 to i64
  %v1042 = call i64 @llvm.fshl.i64(i64 %v1039, i64 %v1039, i64 7)
  %v1043 = mul i64 %v1042, 6364136223846793005
  %v1044 = xor i64 %v1043, %v1041
  %v1045 = extractelement <8 x i16> %v1019, i32 5
  %v1046 = zext i16 %v1045 to i64
  %v1047 = call i64 @llvm.fshl.i64(i64 %v1044, i64 %v1044, i64 7)
  %v1048 = mul i64 %v1047, 6364136223846793005
  %v1049 = xor i64 %v1048, %v1046
  %v1050 = extractelement <8 x i16> %v1019, i32 6
  %v1051 = zext i16 %v1050 to i64
  %v1052 = call i64 @llvm.fshl.i64(i64 %v1049, i64 %v1049, i64 7)
  %v1053 = mul i64 %v1052, 6364136223846793005
  %v1054 = xor i64 %v1053, %v1051
  %v1055 = extractelement <8 x i16> %v1019, i32 7
  %v1056 = zext i16 %v1055 to i64
  %v1057 = call i64 @llvm.fshl.i64(i64 %v1054, i64 %v1054, i64 7)
  %v1058 = mul i64 %v1057, 6364136223846793005
  %v1059 = xor i64 %v1058, %v1056
  %v1060 = load <8 x i16>, ptr getelementptr inbounds ([4 x <8 x i16>], ptr @g1, i64 0, i64 2), align 16
  %v1061 = extractelement <8 x i16> %v1060, i32 0
  %v1062 = zext i16 %v1061 to i64
  %v1063 = call i64 @llvm.fshl.i64(i64 %v1059, i64 %v1059, i64 7)
  %v1064 = mul i64 %v1063, 6364136223846793005
  %v1065 = xor i64 %v1064, %v1062
  %v1066 = extractelement <8 x i16> %v1060, i32 1
  %v1067 = zext i16 %v1066 to i64
  %v1068 = call i64 @llvm.fshl.i64(i64 %v1065, i64 %v1065, i64 7)
  %v1069 = mul i64 %v1068, 6364136223846793005
  %v1070 = xor i64 %v1069, %v1067
  %v1071 = extractelement <8 x i16> %v1060, i32 2
  %v1072 = zext i16 %v1071 to i64
  %v1073 = call i64 @llvm.fshl.i64(i64 %v1070, i64 %v1070, i64 7)
  %v1074 = mul i64 %v1073, 6364136223846793005
  %v1075 = xor i64 %v1074, %v1072
  %v1076 = extractelement <8 x i16> %v1060, i32 3
  %v1077 = zext i16 %v1076 to i64
  %v1078 = call i64 @llvm.fshl.i64(i64 %v1075, i64 %v1075, i64 7)
  %v1079 = mul i64 %v1078, 6364136223846793005
  %v1080 = xor i64 %v1079, %v1077
  %v1081 = extractelement <8 x i16> %v1060, i32 4
  %v1082 = zext i16 %v1081 to i64
  %v1083 = call i64 @llvm.fshl.i64(i64 %v1080, i64 %v1080, i64 7)
  %v1084 = mul i64 %v1083, 6364136223846793005
  %v1085 = xor i64 %v1084, %v1082
  %v1086 = extractelement <8 x i16> %v1060, i32 5
  %v1087 = zext i16 %v1086 to i64
  %v1088 = call i64 @llvm.fshl.i64(i64 %v1085, i64 %v1085, i64 7)
  %v1089 = mul i64 %v1088, 6364136223846793005
  %v1090 = xor i64 %v1089, %v1087
  %v1091 = extractelement <8 x i16> %v1060, i32 6
  %v1092 = zext i16 %v1091 to i64
  %v1093 = call i64 @llvm.fshl.i64(i64 %v1090, i64 %v1090, i64 7)
  %v1094 = mul i64 %v1093, 6364136223846793005
  %v1095 = xor i64 %v1094, %v1092
  %v1096 = extractelement <8 x i16> %v1060, i32 7
  %v1097 = zext i16 %v1096 to i64
  %v1098 = call i64 @llvm.fshl.i64(i64 %v1095, i64 %v1095, i64 7)
  %v1099 = mul i64 %v1098, 6364136223846793005
  %v1100 = xor i64 %v1099, %v1097
  %v1101 = load <8 x i16>, ptr getelementptr inbounds ([4 x <8 x i16>], ptr @g1, i64 0, i64 3), align 16
  %v1102 = extractelement <8 x i16> %v1101, i32 0
  %v1103 = zext i16 %v1102 to i64
  %v1104 = call i64 @llvm.fshl.i64(i64 %v1100, i64 %v1100, i64 7)
  %v1105 = mul i64 %v1104, 6364136223846793005
  %v1106 = xor i64 %v1105, %v1103
  %v1107 = extractelement <8 x i16> %v1101, i32 1
  %v1108 = zext i16 %v1107 to i64
  %v1109 = call i64 @llvm.fshl.i64(i64 %v1106, i64 %v1106, i64 7)
  %v1110 = mul i64 %v1109, 6364136223846793005
  %v1111 = xor i64 %v1110, %v1108
  %v1112 = extractelement <8 x i16> %v1101, i32 2
  %v1113 = zext i16 %v1112 to i64
  %v1114 = call i64 @llvm.fshl.i64(i64 %v1111, i64 %v1111, i64 7)
  %v1115 = mul i64 %v1114, 6364136223846793005
  %v1116 = xor i64 %v1115, %v1113
  %v1117 = extractelement <8 x i16> %v1101, i32 3
  %v1118 = zext i16 %v1117 to i64
  %v1119 = call i64 @llvm.fshl.i64(i64 %v1116, i64 %v1116, i64 7)
  %v1120 = mul i64 %v1119, 6364136223846793005
  %v1121 = xor i64 %v1120, %v1118
  %v1122 = extractelement <8 x i16> %v1101, i32 4
  %v1123 = zext i16 %v1122 to i64
  %v1124 = call i64 @llvm.fshl.i64(i64 %v1121, i64 %v1121, i64 7)
  %v1125 = mul i64 %v1124, 6364136223846793005
  %v1126 = xor i64 %v1125, %v1123
  %v1127 = extractelement <8 x i16> %v1101, i32 5
  %v1128 = zext i16 %v1127 to i64
  %v1129 = call i64 @llvm.fshl.i64(i64 %v1126, i64 %v1126, i64 7)
  %v1130 = mul i64 %v1129, 6364136223846793005
  %v1131 = xor i64 %v1130, %v1128
  %v1132 = extractelement <8 x i16> %v1101, i32 6
  %v1133 = zext i16 %v1132 to i64
  %v1134 = call i64 @llvm.fshl.i64(i64 %v1131, i64 %v1131, i64 7)
  %v1135 = mul i64 %v1134, 6364136223846793005
  %v1136 = xor i64 %v1135, %v1133
  %v1137 = extractelement <8 x i16> %v1101, i32 7
  %v1138 = zext i16 %v1137 to i64
  %v1139 = call i64 @llvm.fshl.i64(i64 %v1136, i64 %v1136, i64 7)
  %v1140 = mul i64 %v1139, 6364136223846793005
  %v1141 = xor i64 %v1140, %v1138
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1141)
  %v1142 = load i33, ptr @g2, align 8
  %v1143 = sext i33 %v1142 to i64
  %v1144 = call i64 @llvm.fshl.i64(i64 %v1141, i64 %v1141, i64 7)
  %v1145 = mul i64 %v1144, 6364136223846793005
  %v1146 = xor i64 %v1145, %v1143
  %v1147 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g2, i64 0, i64 1), align 8
  %v1148 = sext i33 %v1147 to i64
  %v1149 = call i64 @llvm.fshl.i64(i64 %v1146, i64 %v1146, i64 7)
  %v1150 = mul i64 %v1149, 6364136223846793005
  %v1151 = xor i64 %v1150, %v1148
  %v1152 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g2, i64 0, i64 2), align 8
  %v1153 = sext i33 %v1152 to i64
  %v1154 = call i64 @llvm.fshl.i64(i64 %v1151, i64 %v1151, i64 7)
  %v1155 = mul i64 %v1154, 6364136223846793005
  %v1156 = xor i64 %v1155, %v1153
  %v1157 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g2, i64 0, i64 3), align 8
  %v1158 = sext i33 %v1157 to i64
  %v1159 = call i64 @llvm.fshl.i64(i64 %v1156, i64 %v1156, i64 7)
  %v1160 = mul i64 %v1159, 6364136223846793005
  %v1161 = xor i64 %v1160, %v1158
  %v1162 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g2, i64 0, i64 4), align 8
  %v1163 = sext i33 %v1162 to i64
  %v1164 = call i64 @llvm.fshl.i64(i64 %v1161, i64 %v1161, i64 7)
  %v1165 = mul i64 %v1164, 6364136223846793005
  %v1166 = xor i64 %v1165, %v1163
  %v1167 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g2, i64 0, i64 5), align 8
  %v1168 = sext i33 %v1167 to i64
  %v1169 = call i64 @llvm.fshl.i64(i64 %v1166, i64 %v1166, i64 7)
  %v1170 = mul i64 %v1169, 6364136223846793005
  %v1171 = xor i64 %v1170, %v1168
  %v1172 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g2, i64 0, i64 6), align 8
  %v1173 = sext i33 %v1172 to i64
  %v1174 = call i64 @llvm.fshl.i64(i64 %v1171, i64 %v1171, i64 7)
  %v1175 = mul i64 %v1174, 6364136223846793005
  %v1176 = xor i64 %v1175, %v1173
  %v1177 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g2, i64 0, i64 7), align 8
  %v1178 = sext i33 %v1177 to i64
  %v1179 = call i64 @llvm.fshl.i64(i64 %v1176, i64 %v1176, i64 7)
  %v1180 = mul i64 %v1179, 6364136223846793005
  %v1181 = xor i64 %v1180, %v1178
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1181)
  %v1182 = load i1, ptr @g3, align 1
  %v1183 = sext i1 %v1182 to i64
  %v1184 = call i64 @llvm.fshl.i64(i64 %v1181, i64 %v1181, i64 7)
  %v1185 = mul i64 %v1184, 6364136223846793005
  %v1186 = xor i64 %v1185, %v1183
  %v1187 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g3, i64 0, i64 1), align 1
  %v1188 = sext i1 %v1187 to i64
  %v1189 = call i64 @llvm.fshl.i64(i64 %v1186, i64 %v1186, i64 7)
  %v1190 = mul i64 %v1189, 6364136223846793005
  %v1191 = xor i64 %v1190, %v1188
  %v1192 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g3, i64 0, i64 2), align 1
  %v1193 = sext i1 %v1192 to i64
  %v1194 = call i64 @llvm.fshl.i64(i64 %v1191, i64 %v1191, i64 7)
  %v1195 = mul i64 %v1194, 6364136223846793005
  %v1196 = xor i64 %v1195, %v1193
  %v1197 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g3, i64 0, i64 3), align 1
  %v1198 = sext i1 %v1197 to i64
  %v1199 = call i64 @llvm.fshl.i64(i64 %v1196, i64 %v1196, i64 7)
  %v1200 = mul i64 %v1199, 6364136223846793005
  %v1201 = xor i64 %v1200, %v1198
  %11 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1201)
  %v1202 = load <2 x i32>, ptr @g4, align 8
  %v1203 = extractelement <2 x i32> %v1202, i32 0
  %v1204 = zext i32 %v1203 to i64
  %v1205 = call i64 @llvm.fshl.i64(i64 %v1201, i64 %v1201, i64 7)
  %v1206 = mul i64 %v1205, 6364136223846793005
  %v1207 = xor i64 %v1206, %v1204
  %v1208 = extractelement <2 x i32> %v1202, i32 1
  %v1209 = zext i32 %v1208 to i64
  %v1210 = call i64 @llvm.fshl.i64(i64 %v1207, i64 %v1207, i64 7)
  %v1211 = mul i64 %v1210, 6364136223846793005
  %v1212 = xor i64 %v1211, %v1209
  %v1213 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 1), align 8
  %v1214 = extractelement <2 x i32> %v1213, i32 0
  %v1215 = zext i32 %v1214 to i64
  %v1216 = call i64 @llvm.fshl.i64(i64 %v1212, i64 %v1212, i64 7)
  %v1217 = mul i64 %v1216, 6364136223846793005
  %v1218 = xor i64 %v1217, %v1215
  %v1219 = extractelement <2 x i32> %v1213, i32 1
  %v1220 = zext i32 %v1219 to i64
  %v1221 = call i64 @llvm.fshl.i64(i64 %v1218, i64 %v1218, i64 7)
  %v1222 = mul i64 %v1221, 6364136223846793005
  %v1223 = xor i64 %v1222, %v1220
  %v1224 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 2), align 8
  %v1225 = extractelement <2 x i32> %v1224, i32 0
  %v1226 = zext i32 %v1225 to i64
  %v1227 = call i64 @llvm.fshl.i64(i64 %v1223, i64 %v1223, i64 7)
  %v1228 = mul i64 %v1227, 6364136223846793005
  %v1229 = xor i64 %v1228, %v1226
  %v1230 = extractelement <2 x i32> %v1224, i32 1
  %v1231 = zext i32 %v1230 to i64
  %v1232 = call i64 @llvm.fshl.i64(i64 %v1229, i64 %v1229, i64 7)
  %v1233 = mul i64 %v1232, 6364136223846793005
  %v1234 = xor i64 %v1233, %v1231
  %v1235 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 3), align 8
  %v1236 = extractelement <2 x i32> %v1235, i32 0
  %v1237 = zext i32 %v1236 to i64
  %v1238 = call i64 @llvm.fshl.i64(i64 %v1234, i64 %v1234, i64 7)
  %v1239 = mul i64 %v1238, 6364136223846793005
  %v1240 = xor i64 %v1239, %v1237
  %v1241 = extractelement <2 x i32> %v1235, i32 1
  %v1242 = zext i32 %v1241 to i64
  %v1243 = call i64 @llvm.fshl.i64(i64 %v1240, i64 %v1240, i64 7)
  %v1244 = mul i64 %v1243, 6364136223846793005
  %v1245 = xor i64 %v1244, %v1242
  %v1246 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 4), align 8
  %v1247 = extractelement <2 x i32> %v1246, i32 0
  %v1248 = zext i32 %v1247 to i64
  %v1249 = call i64 @llvm.fshl.i64(i64 %v1245, i64 %v1245, i64 7)
  %v1250 = mul i64 %v1249, 6364136223846793005
  %v1251 = xor i64 %v1250, %v1248
  %v1252 = extractelement <2 x i32> %v1246, i32 1
  %v1253 = zext i32 %v1252 to i64
  %v1254 = call i64 @llvm.fshl.i64(i64 %v1251, i64 %v1251, i64 7)
  %v1255 = mul i64 %v1254, 6364136223846793005
  %v1256 = xor i64 %v1255, %v1253
  %v1257 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 5), align 8
  %v1258 = extractelement <2 x i32> %v1257, i32 0
  %v1259 = zext i32 %v1258 to i64
  %v1260 = call i64 @llvm.fshl.i64(i64 %v1256, i64 %v1256, i64 7)
  %v1261 = mul i64 %v1260, 6364136223846793005
  %v1262 = xor i64 %v1261, %v1259
  %v1263 = extractelement <2 x i32> %v1257, i32 1
  %v1264 = zext i32 %v1263 to i64
  %v1265 = call i64 @llvm.fshl.i64(i64 %v1262, i64 %v1262, i64 7)
  %v1266 = mul i64 %v1265, 6364136223846793005
  %v1267 = xor i64 %v1266, %v1264
  %v1268 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 6), align 8
  %v1269 = extractelement <2 x i32> %v1268, i32 0
  %v1270 = zext i32 %v1269 to i64
  %v1271 = call i64 @llvm.fshl.i64(i64 %v1267, i64 %v1267, i64 7)
  %v1272 = mul i64 %v1271, 6364136223846793005
  %v1273 = xor i64 %v1272, %v1270
  %v1274 = extractelement <2 x i32> %v1268, i32 1
  %v1275 = zext i32 %v1274 to i64
  %v1276 = call i64 @llvm.fshl.i64(i64 %v1273, i64 %v1273, i64 7)
  %v1277 = mul i64 %v1276, 6364136223846793005
  %v1278 = xor i64 %v1277, %v1275
  %v1279 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 7), align 8
  %v1280 = extractelement <2 x i32> %v1279, i32 0
  %v1281 = zext i32 %v1280 to i64
  %v1282 = call i64 @llvm.fshl.i64(i64 %v1278, i64 %v1278, i64 7)
  %v1283 = mul i64 %v1282, 6364136223846793005
  %v1284 = xor i64 %v1283, %v1281
  %v1285 = extractelement <2 x i32> %v1279, i32 1
  %v1286 = zext i32 %v1285 to i64
  %v1287 = call i64 @llvm.fshl.i64(i64 %v1284, i64 %v1284, i64 7)
  %v1288 = mul i64 %v1287, 6364136223846793005
  %v1289 = xor i64 %v1288, %v1286
  %v1290 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 8), align 8
  %v1291 = extractelement <2 x i32> %v1290, i32 0
  %v1292 = zext i32 %v1291 to i64
  %v1293 = call i64 @llvm.fshl.i64(i64 %v1289, i64 %v1289, i64 7)
  %v1294 = mul i64 %v1293, 6364136223846793005
  %v1295 = xor i64 %v1294, %v1292
  %v1296 = extractelement <2 x i32> %v1290, i32 1
  %v1297 = zext i32 %v1296 to i64
  %v1298 = call i64 @llvm.fshl.i64(i64 %v1295, i64 %v1295, i64 7)
  %v1299 = mul i64 %v1298, 6364136223846793005
  %v1300 = xor i64 %v1299, %v1297
  %v1301 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 9), align 8
  %v1302 = extractelement <2 x i32> %v1301, i32 0
  %v1303 = zext i32 %v1302 to i64
  %v1304 = call i64 @llvm.fshl.i64(i64 %v1300, i64 %v1300, i64 7)
  %v1305 = mul i64 %v1304, 6364136223846793005
  %v1306 = xor i64 %v1305, %v1303
  %v1307 = extractelement <2 x i32> %v1301, i32 1
  %v1308 = zext i32 %v1307 to i64
  %v1309 = call i64 @llvm.fshl.i64(i64 %v1306, i64 %v1306, i64 7)
  %v1310 = mul i64 %v1309, 6364136223846793005
  %v1311 = xor i64 %v1310, %v1308
  %v1312 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 10), align 8
  %v1313 = extractelement <2 x i32> %v1312, i32 0
  %v1314 = zext i32 %v1313 to i64
  %v1315 = call i64 @llvm.fshl.i64(i64 %v1311, i64 %v1311, i64 7)
  %v1316 = mul i64 %v1315, 6364136223846793005
  %v1317 = xor i64 %v1316, %v1314
  %v1318 = extractelement <2 x i32> %v1312, i32 1
  %v1319 = zext i32 %v1318 to i64
  %v1320 = call i64 @llvm.fshl.i64(i64 %v1317, i64 %v1317, i64 7)
  %v1321 = mul i64 %v1320, 6364136223846793005
  %v1322 = xor i64 %v1321, %v1319
  %v1323 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 11), align 8
  %v1324 = extractelement <2 x i32> %v1323, i32 0
  %v1325 = zext i32 %v1324 to i64
  %v1326 = call i64 @llvm.fshl.i64(i64 %v1322, i64 %v1322, i64 7)
  %v1327 = mul i64 %v1326, 6364136223846793005
  %v1328 = xor i64 %v1327, %v1325
  %v1329 = extractelement <2 x i32> %v1323, i32 1
  %v1330 = zext i32 %v1329 to i64
  %v1331 = call i64 @llvm.fshl.i64(i64 %v1328, i64 %v1328, i64 7)
  %v1332 = mul i64 %v1331, 6364136223846793005
  %v1333 = xor i64 %v1332, %v1330
  %v1334 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 12), align 8
  %v1335 = extractelement <2 x i32> %v1334, i32 0
  %v1336 = zext i32 %v1335 to i64
  %v1337 = call i64 @llvm.fshl.i64(i64 %v1333, i64 %v1333, i64 7)
  %v1338 = mul i64 %v1337, 6364136223846793005
  %v1339 = xor i64 %v1338, %v1336
  %v1340 = extractelement <2 x i32> %v1334, i32 1
  %v1341 = zext i32 %v1340 to i64
  %v1342 = call i64 @llvm.fshl.i64(i64 %v1339, i64 %v1339, i64 7)
  %v1343 = mul i64 %v1342, 6364136223846793005
  %v1344 = xor i64 %v1343, %v1341
  %v1345 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 13), align 8
  %v1346 = extractelement <2 x i32> %v1345, i32 0
  %v1347 = zext i32 %v1346 to i64
  %v1348 = call i64 @llvm.fshl.i64(i64 %v1344, i64 %v1344, i64 7)
  %v1349 = mul i64 %v1348, 6364136223846793005
  %v1350 = xor i64 %v1349, %v1347
  %v1351 = extractelement <2 x i32> %v1345, i32 1
  %v1352 = zext i32 %v1351 to i64
  %v1353 = call i64 @llvm.fshl.i64(i64 %v1350, i64 %v1350, i64 7)
  %v1354 = mul i64 %v1353, 6364136223846793005
  %v1355 = xor i64 %v1354, %v1352
  %v1356 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 14), align 8
  %v1357 = extractelement <2 x i32> %v1356, i32 0
  %v1358 = zext i32 %v1357 to i64
  %v1359 = call i64 @llvm.fshl.i64(i64 %v1355, i64 %v1355, i64 7)
  %v1360 = mul i64 %v1359, 6364136223846793005
  %v1361 = xor i64 %v1360, %v1358
  %v1362 = extractelement <2 x i32> %v1356, i32 1
  %v1363 = zext i32 %v1362 to i64
  %v1364 = call i64 @llvm.fshl.i64(i64 %v1361, i64 %v1361, i64 7)
  %v1365 = mul i64 %v1364, 6364136223846793005
  %v1366 = xor i64 %v1365, %v1363
  %v1367 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 15), align 8
  %v1368 = extractelement <2 x i32> %v1367, i32 0
  %v1369 = zext i32 %v1368 to i64
  %v1370 = call i64 @llvm.fshl.i64(i64 %v1366, i64 %v1366, i64 7)
  %v1371 = mul i64 %v1370, 6364136223846793005
  %v1372 = xor i64 %v1371, %v1369
  %v1373 = extractelement <2 x i32> %v1367, i32 1
  %v1374 = zext i32 %v1373 to i64
  %v1375 = call i64 @llvm.fshl.i64(i64 %v1372, i64 %v1372, i64 7)
  %v1376 = mul i64 %v1375, 6364136223846793005
  %v1377 = xor i64 %v1376, %v1374
  %v1378 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 16), align 8
  %v1379 = extractelement <2 x i32> %v1378, i32 0
  %v1380 = zext i32 %v1379 to i64
  %v1381 = call i64 @llvm.fshl.i64(i64 %v1377, i64 %v1377, i64 7)
  %v1382 = mul i64 %v1381, 6364136223846793005
  %v1383 = xor i64 %v1382, %v1380
  %v1384 = extractelement <2 x i32> %v1378, i32 1
  %v1385 = zext i32 %v1384 to i64
  %v1386 = call i64 @llvm.fshl.i64(i64 %v1383, i64 %v1383, i64 7)
  %v1387 = mul i64 %v1386, 6364136223846793005
  %v1388 = xor i64 %v1387, %v1385
  %v1389 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 17), align 8
  %v1390 = extractelement <2 x i32> %v1389, i32 0
  %v1391 = zext i32 %v1390 to i64
  %v1392 = call i64 @llvm.fshl.i64(i64 %v1388, i64 %v1388, i64 7)
  %v1393 = mul i64 %v1392, 6364136223846793005
  %v1394 = xor i64 %v1393, %v1391
  %v1395 = extractelement <2 x i32> %v1389, i32 1
  %v1396 = zext i32 %v1395 to i64
  %v1397 = call i64 @llvm.fshl.i64(i64 %v1394, i64 %v1394, i64 7)
  %v1398 = mul i64 %v1397, 6364136223846793005
  %v1399 = xor i64 %v1398, %v1396
  %v1400 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 18), align 8
  %v1401 = extractelement <2 x i32> %v1400, i32 0
  %v1402 = zext i32 %v1401 to i64
  %v1403 = call i64 @llvm.fshl.i64(i64 %v1399, i64 %v1399, i64 7)
  %v1404 = mul i64 %v1403, 6364136223846793005
  %v1405 = xor i64 %v1404, %v1402
  %v1406 = extractelement <2 x i32> %v1400, i32 1
  %v1407 = zext i32 %v1406 to i64
  %v1408 = call i64 @llvm.fshl.i64(i64 %v1405, i64 %v1405, i64 7)
  %v1409 = mul i64 %v1408, 6364136223846793005
  %v1410 = xor i64 %v1409, %v1407
  %v1411 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 19), align 8
  %v1412 = extractelement <2 x i32> %v1411, i32 0
  %v1413 = zext i32 %v1412 to i64
  %v1414 = call i64 @llvm.fshl.i64(i64 %v1410, i64 %v1410, i64 7)
  %v1415 = mul i64 %v1414, 6364136223846793005
  %v1416 = xor i64 %v1415, %v1413
  %v1417 = extractelement <2 x i32> %v1411, i32 1
  %v1418 = zext i32 %v1417 to i64
  %v1419 = call i64 @llvm.fshl.i64(i64 %v1416, i64 %v1416, i64 7)
  %v1420 = mul i64 %v1419, 6364136223846793005
  %v1421 = xor i64 %v1420, %v1418
  %v1422 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 20), align 8
  %v1423 = extractelement <2 x i32> %v1422, i32 0
  %v1424 = zext i32 %v1423 to i64
  %v1425 = call i64 @llvm.fshl.i64(i64 %v1421, i64 %v1421, i64 7)
  %v1426 = mul i64 %v1425, 6364136223846793005
  %v1427 = xor i64 %v1426, %v1424
  %v1428 = extractelement <2 x i32> %v1422, i32 1
  %v1429 = zext i32 %v1428 to i64
  %v1430 = call i64 @llvm.fshl.i64(i64 %v1427, i64 %v1427, i64 7)
  %v1431 = mul i64 %v1430, 6364136223846793005
  %v1432 = xor i64 %v1431, %v1429
  %v1433 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 21), align 8
  %v1434 = extractelement <2 x i32> %v1433, i32 0
  %v1435 = zext i32 %v1434 to i64
  %v1436 = call i64 @llvm.fshl.i64(i64 %v1432, i64 %v1432, i64 7)
  %v1437 = mul i64 %v1436, 6364136223846793005
  %v1438 = xor i64 %v1437, %v1435
  %v1439 = extractelement <2 x i32> %v1433, i32 1
  %v1440 = zext i32 %v1439 to i64
  %v1441 = call i64 @llvm.fshl.i64(i64 %v1438, i64 %v1438, i64 7)
  %v1442 = mul i64 %v1441, 6364136223846793005
  %v1443 = xor i64 %v1442, %v1440
  %v1444 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 22), align 8
  %v1445 = extractelement <2 x i32> %v1444, i32 0
  %v1446 = zext i32 %v1445 to i64
  %v1447 = call i64 @llvm.fshl.i64(i64 %v1443, i64 %v1443, i64 7)
  %v1448 = mul i64 %v1447, 6364136223846793005
  %v1449 = xor i64 %v1448, %v1446
  %v1450 = extractelement <2 x i32> %v1444, i32 1
  %v1451 = zext i32 %v1450 to i64
  %v1452 = call i64 @llvm.fshl.i64(i64 %v1449, i64 %v1449, i64 7)
  %v1453 = mul i64 %v1452, 6364136223846793005
  %v1454 = xor i64 %v1453, %v1451
  %v1455 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 23), align 8
  %v1456 = extractelement <2 x i32> %v1455, i32 0
  %v1457 = zext i32 %v1456 to i64
  %v1458 = call i64 @llvm.fshl.i64(i64 %v1454, i64 %v1454, i64 7)
  %v1459 = mul i64 %v1458, 6364136223846793005
  %v1460 = xor i64 %v1459, %v1457
  %v1461 = extractelement <2 x i32> %v1455, i32 1
  %v1462 = zext i32 %v1461 to i64
  %v1463 = call i64 @llvm.fshl.i64(i64 %v1460, i64 %v1460, i64 7)
  %v1464 = mul i64 %v1463, 6364136223846793005
  %v1465 = xor i64 %v1464, %v1462
  %v1466 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 24), align 8
  %v1467 = extractelement <2 x i32> %v1466, i32 0
  %v1468 = zext i32 %v1467 to i64
  %v1469 = call i64 @llvm.fshl.i64(i64 %v1465, i64 %v1465, i64 7)
  %v1470 = mul i64 %v1469, 6364136223846793005
  %v1471 = xor i64 %v1470, %v1468
  %v1472 = extractelement <2 x i32> %v1466, i32 1
  %v1473 = zext i32 %v1472 to i64
  %v1474 = call i64 @llvm.fshl.i64(i64 %v1471, i64 %v1471, i64 7)
  %v1475 = mul i64 %v1474, 6364136223846793005
  %v1476 = xor i64 %v1475, %v1473
  %v1477 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 25), align 8
  %v1478 = extractelement <2 x i32> %v1477, i32 0
  %v1479 = zext i32 %v1478 to i64
  %v1480 = call i64 @llvm.fshl.i64(i64 %v1476, i64 %v1476, i64 7)
  %v1481 = mul i64 %v1480, 6364136223846793005
  %v1482 = xor i64 %v1481, %v1479
  %v1483 = extractelement <2 x i32> %v1477, i32 1
  %v1484 = zext i32 %v1483 to i64
  %v1485 = call i64 @llvm.fshl.i64(i64 %v1482, i64 %v1482, i64 7)
  %v1486 = mul i64 %v1485, 6364136223846793005
  %v1487 = xor i64 %v1486, %v1484
  %v1488 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 26), align 8
  %v1489 = extractelement <2 x i32> %v1488, i32 0
  %v1490 = zext i32 %v1489 to i64
  %v1491 = call i64 @llvm.fshl.i64(i64 %v1487, i64 %v1487, i64 7)
  %v1492 = mul i64 %v1491, 6364136223846793005
  %v1493 = xor i64 %v1492, %v1490
  %v1494 = extractelement <2 x i32> %v1488, i32 1
  %v1495 = zext i32 %v1494 to i64
  %v1496 = call i64 @llvm.fshl.i64(i64 %v1493, i64 %v1493, i64 7)
  %v1497 = mul i64 %v1496, 6364136223846793005
  %v1498 = xor i64 %v1497, %v1495
  %v1499 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 27), align 8
  %v1500 = extractelement <2 x i32> %v1499, i32 0
  %v1501 = zext i32 %v1500 to i64
  %v1502 = call i64 @llvm.fshl.i64(i64 %v1498, i64 %v1498, i64 7)
  %v1503 = mul i64 %v1502, 6364136223846793005
  %v1504 = xor i64 %v1503, %v1501
  %v1505 = extractelement <2 x i32> %v1499, i32 1
  %v1506 = zext i32 %v1505 to i64
  %v1507 = call i64 @llvm.fshl.i64(i64 %v1504, i64 %v1504, i64 7)
  %v1508 = mul i64 %v1507, 6364136223846793005
  %v1509 = xor i64 %v1508, %v1506
  %v1510 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 28), align 8
  %v1511 = extractelement <2 x i32> %v1510, i32 0
  %v1512 = zext i32 %v1511 to i64
  %v1513 = call i64 @llvm.fshl.i64(i64 %v1509, i64 %v1509, i64 7)
  %v1514 = mul i64 %v1513, 6364136223846793005
  %v1515 = xor i64 %v1514, %v1512
  %v1516 = extractelement <2 x i32> %v1510, i32 1
  %v1517 = zext i32 %v1516 to i64
  %v1518 = call i64 @llvm.fshl.i64(i64 %v1515, i64 %v1515, i64 7)
  %v1519 = mul i64 %v1518, 6364136223846793005
  %v1520 = xor i64 %v1519, %v1517
  %v1521 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 29), align 8
  %v1522 = extractelement <2 x i32> %v1521, i32 0
  %v1523 = zext i32 %v1522 to i64
  %v1524 = call i64 @llvm.fshl.i64(i64 %v1520, i64 %v1520, i64 7)
  %v1525 = mul i64 %v1524, 6364136223846793005
  %v1526 = xor i64 %v1525, %v1523
  %v1527 = extractelement <2 x i32> %v1521, i32 1
  %v1528 = zext i32 %v1527 to i64
  %v1529 = call i64 @llvm.fshl.i64(i64 %v1526, i64 %v1526, i64 7)
  %v1530 = mul i64 %v1529, 6364136223846793005
  %v1531 = xor i64 %v1530, %v1528
  %v1532 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 30), align 8
  %v1533 = extractelement <2 x i32> %v1532, i32 0
  %v1534 = zext i32 %v1533 to i64
  %v1535 = call i64 @llvm.fshl.i64(i64 %v1531, i64 %v1531, i64 7)
  %v1536 = mul i64 %v1535, 6364136223846793005
  %v1537 = xor i64 %v1536, %v1534
  %v1538 = extractelement <2 x i32> %v1532, i32 1
  %v1539 = zext i32 %v1538 to i64
  %v1540 = call i64 @llvm.fshl.i64(i64 %v1537, i64 %v1537, i64 7)
  %v1541 = mul i64 %v1540, 6364136223846793005
  %v1542 = xor i64 %v1541, %v1539
  %v1543 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 31), align 8
  %v1544 = extractelement <2 x i32> %v1543, i32 0
  %v1545 = zext i32 %v1544 to i64
  %v1546 = call i64 @llvm.fshl.i64(i64 %v1542, i64 %v1542, i64 7)
  %v1547 = mul i64 %v1546, 6364136223846793005
  %v1548 = xor i64 %v1547, %v1545
  %v1549 = extractelement <2 x i32> %v1543, i32 1
  %v1550 = zext i32 %v1549 to i64
  %v1551 = call i64 @llvm.fshl.i64(i64 %v1548, i64 %v1548, i64 7)
  %v1552 = mul i64 %v1551, 6364136223846793005
  %v1553 = xor i64 %v1552, %v1550
  %v1554 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 32), align 8
  %v1555 = extractelement <2 x i32> %v1554, i32 0
  %v1556 = zext i32 %v1555 to i64
  %v1557 = call i64 @llvm.fshl.i64(i64 %v1553, i64 %v1553, i64 7)
  %v1558 = mul i64 %v1557, 6364136223846793005
  %v1559 = xor i64 %v1558, %v1556
  %v1560 = extractelement <2 x i32> %v1554, i32 1
  %v1561 = zext i32 %v1560 to i64
  %v1562 = call i64 @llvm.fshl.i64(i64 %v1559, i64 %v1559, i64 7)
  %v1563 = mul i64 %v1562, 6364136223846793005
  %v1564 = xor i64 %v1563, %v1561
  %v1565 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 33), align 8
  %v1566 = extractelement <2 x i32> %v1565, i32 0
  %v1567 = zext i32 %v1566 to i64
  %v1568 = call i64 @llvm.fshl.i64(i64 %v1564, i64 %v1564, i64 7)
  %v1569 = mul i64 %v1568, 6364136223846793005
  %v1570 = xor i64 %v1569, %v1567
  %v1571 = extractelement <2 x i32> %v1565, i32 1
  %v1572 = zext i32 %v1571 to i64
  %v1573 = call i64 @llvm.fshl.i64(i64 %v1570, i64 %v1570, i64 7)
  %v1574 = mul i64 %v1573, 6364136223846793005
  %v1575 = xor i64 %v1574, %v1572
  %v1576 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 34), align 8
  %v1577 = extractelement <2 x i32> %v1576, i32 0
  %v1578 = zext i32 %v1577 to i64
  %v1579 = call i64 @llvm.fshl.i64(i64 %v1575, i64 %v1575, i64 7)
  %v1580 = mul i64 %v1579, 6364136223846793005
  %v1581 = xor i64 %v1580, %v1578
  %v1582 = extractelement <2 x i32> %v1576, i32 1
  %v1583 = zext i32 %v1582 to i64
  %v1584 = call i64 @llvm.fshl.i64(i64 %v1581, i64 %v1581, i64 7)
  %v1585 = mul i64 %v1584, 6364136223846793005
  %v1586 = xor i64 %v1585, %v1583
  %v1587 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 35), align 8
  %v1588 = extractelement <2 x i32> %v1587, i32 0
  %v1589 = zext i32 %v1588 to i64
  %v1590 = call i64 @llvm.fshl.i64(i64 %v1586, i64 %v1586, i64 7)
  %v1591 = mul i64 %v1590, 6364136223846793005
  %v1592 = xor i64 %v1591, %v1589
  %v1593 = extractelement <2 x i32> %v1587, i32 1
  %v1594 = zext i32 %v1593 to i64
  %v1595 = call i64 @llvm.fshl.i64(i64 %v1592, i64 %v1592, i64 7)
  %v1596 = mul i64 %v1595, 6364136223846793005
  %v1597 = xor i64 %v1596, %v1594
  %v1598 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 36), align 8
  %v1599 = extractelement <2 x i32> %v1598, i32 0
  %v1600 = zext i32 %v1599 to i64
  %v1601 = call i64 @llvm.fshl.i64(i64 %v1597, i64 %v1597, i64 7)
  %v1602 = mul i64 %v1601, 6364136223846793005
  %v1603 = xor i64 %v1602, %v1600
  %v1604 = extractelement <2 x i32> %v1598, i32 1
  %v1605 = zext i32 %v1604 to i64
  %v1606 = call i64 @llvm.fshl.i64(i64 %v1603, i64 %v1603, i64 7)
  %v1607 = mul i64 %v1606, 6364136223846793005
  %v1608 = xor i64 %v1607, %v1605
  %v1609 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 37), align 8
  %v1610 = extractelement <2 x i32> %v1609, i32 0
  %v1611 = zext i32 %v1610 to i64
  %v1612 = call i64 @llvm.fshl.i64(i64 %v1608, i64 %v1608, i64 7)
  %v1613 = mul i64 %v1612, 6364136223846793005
  %v1614 = xor i64 %v1613, %v1611
  %v1615 = extractelement <2 x i32> %v1609, i32 1
  %v1616 = zext i32 %v1615 to i64
  %v1617 = call i64 @llvm.fshl.i64(i64 %v1614, i64 %v1614, i64 7)
  %v1618 = mul i64 %v1617, 6364136223846793005
  %v1619 = xor i64 %v1618, %v1616
  %v1620 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 38), align 8
  %v1621 = extractelement <2 x i32> %v1620, i32 0
  %v1622 = zext i32 %v1621 to i64
  %v1623 = call i64 @llvm.fshl.i64(i64 %v1619, i64 %v1619, i64 7)
  %v1624 = mul i64 %v1623, 6364136223846793005
  %v1625 = xor i64 %v1624, %v1622
  %v1626 = extractelement <2 x i32> %v1620, i32 1
  %v1627 = zext i32 %v1626 to i64
  %v1628 = call i64 @llvm.fshl.i64(i64 %v1625, i64 %v1625, i64 7)
  %v1629 = mul i64 %v1628, 6364136223846793005
  %v1630 = xor i64 %v1629, %v1627
  %v1631 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 39), align 8
  %v1632 = extractelement <2 x i32> %v1631, i32 0
  %v1633 = zext i32 %v1632 to i64
  %v1634 = call i64 @llvm.fshl.i64(i64 %v1630, i64 %v1630, i64 7)
  %v1635 = mul i64 %v1634, 6364136223846793005
  %v1636 = xor i64 %v1635, %v1633
  %v1637 = extractelement <2 x i32> %v1631, i32 1
  %v1638 = zext i32 %v1637 to i64
  %v1639 = call i64 @llvm.fshl.i64(i64 %v1636, i64 %v1636, i64 7)
  %v1640 = mul i64 %v1639, 6364136223846793005
  %v1641 = xor i64 %v1640, %v1638
  %v1642 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 40), align 8
  %v1643 = extractelement <2 x i32> %v1642, i32 0
  %v1644 = zext i32 %v1643 to i64
  %v1645 = call i64 @llvm.fshl.i64(i64 %v1641, i64 %v1641, i64 7)
  %v1646 = mul i64 %v1645, 6364136223846793005
  %v1647 = xor i64 %v1646, %v1644
  %v1648 = extractelement <2 x i32> %v1642, i32 1
  %v1649 = zext i32 %v1648 to i64
  %v1650 = call i64 @llvm.fshl.i64(i64 %v1647, i64 %v1647, i64 7)
  %v1651 = mul i64 %v1650, 6364136223846793005
  %v1652 = xor i64 %v1651, %v1649
  %v1653 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 41), align 8
  %v1654 = extractelement <2 x i32> %v1653, i32 0
  %v1655 = zext i32 %v1654 to i64
  %v1656 = call i64 @llvm.fshl.i64(i64 %v1652, i64 %v1652, i64 7)
  %v1657 = mul i64 %v1656, 6364136223846793005
  %v1658 = xor i64 %v1657, %v1655
  %v1659 = extractelement <2 x i32> %v1653, i32 1
  %v1660 = zext i32 %v1659 to i64
  %v1661 = call i64 @llvm.fshl.i64(i64 %v1658, i64 %v1658, i64 7)
  %v1662 = mul i64 %v1661, 6364136223846793005
  %v1663 = xor i64 %v1662, %v1660
  %v1664 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 42), align 8
  %v1665 = extractelement <2 x i32> %v1664, i32 0
  %v1666 = zext i32 %v1665 to i64
  %v1667 = call i64 @llvm.fshl.i64(i64 %v1663, i64 %v1663, i64 7)
  %v1668 = mul i64 %v1667, 6364136223846793005
  %v1669 = xor i64 %v1668, %v1666
  %v1670 = extractelement <2 x i32> %v1664, i32 1
  %v1671 = zext i32 %v1670 to i64
  %v1672 = call i64 @llvm.fshl.i64(i64 %v1669, i64 %v1669, i64 7)
  %v1673 = mul i64 %v1672, 6364136223846793005
  %v1674 = xor i64 %v1673, %v1671
  %v1675 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 43), align 8
  %v1676 = extractelement <2 x i32> %v1675, i32 0
  %v1677 = zext i32 %v1676 to i64
  %v1678 = call i64 @llvm.fshl.i64(i64 %v1674, i64 %v1674, i64 7)
  %v1679 = mul i64 %v1678, 6364136223846793005
  %v1680 = xor i64 %v1679, %v1677
  %v1681 = extractelement <2 x i32> %v1675, i32 1
  %v1682 = zext i32 %v1681 to i64
  %v1683 = call i64 @llvm.fshl.i64(i64 %v1680, i64 %v1680, i64 7)
  %v1684 = mul i64 %v1683, 6364136223846793005
  %v1685 = xor i64 %v1684, %v1682
  %v1686 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 44), align 8
  %v1687 = extractelement <2 x i32> %v1686, i32 0
  %v1688 = zext i32 %v1687 to i64
  %v1689 = call i64 @llvm.fshl.i64(i64 %v1685, i64 %v1685, i64 7)
  %v1690 = mul i64 %v1689, 6364136223846793005
  %v1691 = xor i64 %v1690, %v1688
  %v1692 = extractelement <2 x i32> %v1686, i32 1
  %v1693 = zext i32 %v1692 to i64
  %v1694 = call i64 @llvm.fshl.i64(i64 %v1691, i64 %v1691, i64 7)
  %v1695 = mul i64 %v1694, 6364136223846793005
  %v1696 = xor i64 %v1695, %v1693
  %v1697 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 45), align 8
  %v1698 = extractelement <2 x i32> %v1697, i32 0
  %v1699 = zext i32 %v1698 to i64
  %v1700 = call i64 @llvm.fshl.i64(i64 %v1696, i64 %v1696, i64 7)
  %v1701 = mul i64 %v1700, 6364136223846793005
  %v1702 = xor i64 %v1701, %v1699
  %v1703 = extractelement <2 x i32> %v1697, i32 1
  %v1704 = zext i32 %v1703 to i64
  %v1705 = call i64 @llvm.fshl.i64(i64 %v1702, i64 %v1702, i64 7)
  %v1706 = mul i64 %v1705, 6364136223846793005
  %v1707 = xor i64 %v1706, %v1704
  %v1708 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 46), align 8
  %v1709 = extractelement <2 x i32> %v1708, i32 0
  %v1710 = zext i32 %v1709 to i64
  %v1711 = call i64 @llvm.fshl.i64(i64 %v1707, i64 %v1707, i64 7)
  %v1712 = mul i64 %v1711, 6364136223846793005
  %v1713 = xor i64 %v1712, %v1710
  %v1714 = extractelement <2 x i32> %v1708, i32 1
  %v1715 = zext i32 %v1714 to i64
  %v1716 = call i64 @llvm.fshl.i64(i64 %v1713, i64 %v1713, i64 7)
  %v1717 = mul i64 %v1716, 6364136223846793005
  %v1718 = xor i64 %v1717, %v1715
  %v1719 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 47), align 8
  %v1720 = extractelement <2 x i32> %v1719, i32 0
  %v1721 = zext i32 %v1720 to i64
  %v1722 = call i64 @llvm.fshl.i64(i64 %v1718, i64 %v1718, i64 7)
  %v1723 = mul i64 %v1722, 6364136223846793005
  %v1724 = xor i64 %v1723, %v1721
  %v1725 = extractelement <2 x i32> %v1719, i32 1
  %v1726 = zext i32 %v1725 to i64
  %v1727 = call i64 @llvm.fshl.i64(i64 %v1724, i64 %v1724, i64 7)
  %v1728 = mul i64 %v1727, 6364136223846793005
  %v1729 = xor i64 %v1728, %v1726
  %v1730 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 48), align 8
  %v1731 = extractelement <2 x i32> %v1730, i32 0
  %v1732 = zext i32 %v1731 to i64
  %v1733 = call i64 @llvm.fshl.i64(i64 %v1729, i64 %v1729, i64 7)
  %v1734 = mul i64 %v1733, 6364136223846793005
  %v1735 = xor i64 %v1734, %v1732
  %v1736 = extractelement <2 x i32> %v1730, i32 1
  %v1737 = zext i32 %v1736 to i64
  %v1738 = call i64 @llvm.fshl.i64(i64 %v1735, i64 %v1735, i64 7)
  %v1739 = mul i64 %v1738, 6364136223846793005
  %v1740 = xor i64 %v1739, %v1737
  %v1741 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 49), align 8
  %v1742 = extractelement <2 x i32> %v1741, i32 0
  %v1743 = zext i32 %v1742 to i64
  %v1744 = call i64 @llvm.fshl.i64(i64 %v1740, i64 %v1740, i64 7)
  %v1745 = mul i64 %v1744, 6364136223846793005
  %v1746 = xor i64 %v1745, %v1743
  %v1747 = extractelement <2 x i32> %v1741, i32 1
  %v1748 = zext i32 %v1747 to i64
  %v1749 = call i64 @llvm.fshl.i64(i64 %v1746, i64 %v1746, i64 7)
  %v1750 = mul i64 %v1749, 6364136223846793005
  %v1751 = xor i64 %v1750, %v1748
  %v1752 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 50), align 8
  %v1753 = extractelement <2 x i32> %v1752, i32 0
  %v1754 = zext i32 %v1753 to i64
  %v1755 = call i64 @llvm.fshl.i64(i64 %v1751, i64 %v1751, i64 7)
  %v1756 = mul i64 %v1755, 6364136223846793005
  %v1757 = xor i64 %v1756, %v1754
  %v1758 = extractelement <2 x i32> %v1752, i32 1
  %v1759 = zext i32 %v1758 to i64
  %v1760 = call i64 @llvm.fshl.i64(i64 %v1757, i64 %v1757, i64 7)
  %v1761 = mul i64 %v1760, 6364136223846793005
  %v1762 = xor i64 %v1761, %v1759
  %v1763 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 51), align 8
  %v1764 = extractelement <2 x i32> %v1763, i32 0
  %v1765 = zext i32 %v1764 to i64
  %v1766 = call i64 @llvm.fshl.i64(i64 %v1762, i64 %v1762, i64 7)
  %v1767 = mul i64 %v1766, 6364136223846793005
  %v1768 = xor i64 %v1767, %v1765
  %v1769 = extractelement <2 x i32> %v1763, i32 1
  %v1770 = zext i32 %v1769 to i64
  %v1771 = call i64 @llvm.fshl.i64(i64 %v1768, i64 %v1768, i64 7)
  %v1772 = mul i64 %v1771, 6364136223846793005
  %v1773 = xor i64 %v1772, %v1770
  %v1774 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 52), align 8
  %v1775 = extractelement <2 x i32> %v1774, i32 0
  %v1776 = zext i32 %v1775 to i64
  %v1777 = call i64 @llvm.fshl.i64(i64 %v1773, i64 %v1773, i64 7)
  %v1778 = mul i64 %v1777, 6364136223846793005
  %v1779 = xor i64 %v1778, %v1776
  %v1780 = extractelement <2 x i32> %v1774, i32 1
  %v1781 = zext i32 %v1780 to i64
  %v1782 = call i64 @llvm.fshl.i64(i64 %v1779, i64 %v1779, i64 7)
  %v1783 = mul i64 %v1782, 6364136223846793005
  %v1784 = xor i64 %v1783, %v1781
  %v1785 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 53), align 8
  %v1786 = extractelement <2 x i32> %v1785, i32 0
  %v1787 = zext i32 %v1786 to i64
  %v1788 = call i64 @llvm.fshl.i64(i64 %v1784, i64 %v1784, i64 7)
  %v1789 = mul i64 %v1788, 6364136223846793005
  %v1790 = xor i64 %v1789, %v1787
  %v1791 = extractelement <2 x i32> %v1785, i32 1
  %v1792 = zext i32 %v1791 to i64
  %v1793 = call i64 @llvm.fshl.i64(i64 %v1790, i64 %v1790, i64 7)
  %v1794 = mul i64 %v1793, 6364136223846793005
  %v1795 = xor i64 %v1794, %v1792
  %v1796 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 54), align 8
  %v1797 = extractelement <2 x i32> %v1796, i32 0
  %v1798 = zext i32 %v1797 to i64
  %v1799 = call i64 @llvm.fshl.i64(i64 %v1795, i64 %v1795, i64 7)
  %v1800 = mul i64 %v1799, 6364136223846793005
  %v1801 = xor i64 %v1800, %v1798
  %v1802 = extractelement <2 x i32> %v1796, i32 1
  %v1803 = zext i32 %v1802 to i64
  %v1804 = call i64 @llvm.fshl.i64(i64 %v1801, i64 %v1801, i64 7)
  %v1805 = mul i64 %v1804, 6364136223846793005
  %v1806 = xor i64 %v1805, %v1803
  %v1807 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 55), align 8
  %v1808 = extractelement <2 x i32> %v1807, i32 0
  %v1809 = zext i32 %v1808 to i64
  %v1810 = call i64 @llvm.fshl.i64(i64 %v1806, i64 %v1806, i64 7)
  %v1811 = mul i64 %v1810, 6364136223846793005
  %v1812 = xor i64 %v1811, %v1809
  %v1813 = extractelement <2 x i32> %v1807, i32 1
  %v1814 = zext i32 %v1813 to i64
  %v1815 = call i64 @llvm.fshl.i64(i64 %v1812, i64 %v1812, i64 7)
  %v1816 = mul i64 %v1815, 6364136223846793005
  %v1817 = xor i64 %v1816, %v1814
  %v1818 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 56), align 8
  %v1819 = extractelement <2 x i32> %v1818, i32 0
  %v1820 = zext i32 %v1819 to i64
  %v1821 = call i64 @llvm.fshl.i64(i64 %v1817, i64 %v1817, i64 7)
  %v1822 = mul i64 %v1821, 6364136223846793005
  %v1823 = xor i64 %v1822, %v1820
  %v1824 = extractelement <2 x i32> %v1818, i32 1
  %v1825 = zext i32 %v1824 to i64
  %v1826 = call i64 @llvm.fshl.i64(i64 %v1823, i64 %v1823, i64 7)
  %v1827 = mul i64 %v1826, 6364136223846793005
  %v1828 = xor i64 %v1827, %v1825
  %v1829 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 57), align 8
  %v1830 = extractelement <2 x i32> %v1829, i32 0
  %v1831 = zext i32 %v1830 to i64
  %v1832 = call i64 @llvm.fshl.i64(i64 %v1828, i64 %v1828, i64 7)
  %v1833 = mul i64 %v1832, 6364136223846793005
  %v1834 = xor i64 %v1833, %v1831
  %v1835 = extractelement <2 x i32> %v1829, i32 1
  %v1836 = zext i32 %v1835 to i64
  %v1837 = call i64 @llvm.fshl.i64(i64 %v1834, i64 %v1834, i64 7)
  %v1838 = mul i64 %v1837, 6364136223846793005
  %v1839 = xor i64 %v1838, %v1836
  %v1840 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 58), align 8
  %v1841 = extractelement <2 x i32> %v1840, i32 0
  %v1842 = zext i32 %v1841 to i64
  %v1843 = call i64 @llvm.fshl.i64(i64 %v1839, i64 %v1839, i64 7)
  %v1844 = mul i64 %v1843, 6364136223846793005
  %v1845 = xor i64 %v1844, %v1842
  %v1846 = extractelement <2 x i32> %v1840, i32 1
  %v1847 = zext i32 %v1846 to i64
  %v1848 = call i64 @llvm.fshl.i64(i64 %v1845, i64 %v1845, i64 7)
  %v1849 = mul i64 %v1848, 6364136223846793005
  %v1850 = xor i64 %v1849, %v1847
  %v1851 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 59), align 8
  %v1852 = extractelement <2 x i32> %v1851, i32 0
  %v1853 = zext i32 %v1852 to i64
  %v1854 = call i64 @llvm.fshl.i64(i64 %v1850, i64 %v1850, i64 7)
  %v1855 = mul i64 %v1854, 6364136223846793005
  %v1856 = xor i64 %v1855, %v1853
  %v1857 = extractelement <2 x i32> %v1851, i32 1
  %v1858 = zext i32 %v1857 to i64
  %v1859 = call i64 @llvm.fshl.i64(i64 %v1856, i64 %v1856, i64 7)
  %v1860 = mul i64 %v1859, 6364136223846793005
  %v1861 = xor i64 %v1860, %v1858
  %v1862 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 60), align 8
  %v1863 = extractelement <2 x i32> %v1862, i32 0
  %v1864 = zext i32 %v1863 to i64
  %v1865 = call i64 @llvm.fshl.i64(i64 %v1861, i64 %v1861, i64 7)
  %v1866 = mul i64 %v1865, 6364136223846793005
  %v1867 = xor i64 %v1866, %v1864
  %v1868 = extractelement <2 x i32> %v1862, i32 1
  %v1869 = zext i32 %v1868 to i64
  %v1870 = call i64 @llvm.fshl.i64(i64 %v1867, i64 %v1867, i64 7)
  %v1871 = mul i64 %v1870, 6364136223846793005
  %v1872 = xor i64 %v1871, %v1869
  %v1873 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 61), align 8
  %v1874 = extractelement <2 x i32> %v1873, i32 0
  %v1875 = zext i32 %v1874 to i64
  %v1876 = call i64 @llvm.fshl.i64(i64 %v1872, i64 %v1872, i64 7)
  %v1877 = mul i64 %v1876, 6364136223846793005
  %v1878 = xor i64 %v1877, %v1875
  %v1879 = extractelement <2 x i32> %v1873, i32 1
  %v1880 = zext i32 %v1879 to i64
  %v1881 = call i64 @llvm.fshl.i64(i64 %v1878, i64 %v1878, i64 7)
  %v1882 = mul i64 %v1881, 6364136223846793005
  %v1883 = xor i64 %v1882, %v1880
  %v1884 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 62), align 8
  %v1885 = extractelement <2 x i32> %v1884, i32 0
  %v1886 = zext i32 %v1885 to i64
  %v1887 = call i64 @llvm.fshl.i64(i64 %v1883, i64 %v1883, i64 7)
  %v1888 = mul i64 %v1887, 6364136223846793005
  %v1889 = xor i64 %v1888, %v1886
  %v1890 = extractelement <2 x i32> %v1884, i32 1
  %v1891 = zext i32 %v1890 to i64
  %v1892 = call i64 @llvm.fshl.i64(i64 %v1889, i64 %v1889, i64 7)
  %v1893 = mul i64 %v1892, 6364136223846793005
  %v1894 = xor i64 %v1893, %v1891
  %v1895 = load <2 x i32>, ptr getelementptr inbounds ([64 x <2 x i32>], ptr @g4, i64 0, i64 63), align 8
  %v1896 = extractelement <2 x i32> %v1895, i32 0
  %v1897 = zext i32 %v1896 to i64
  %v1898 = call i64 @llvm.fshl.i64(i64 %v1894, i64 %v1894, i64 7)
  %v1899 = mul i64 %v1898, 6364136223846793005
  %v1900 = xor i64 %v1899, %v1897
  %v1901 = extractelement <2 x i32> %v1895, i32 1
  %v1902 = zext i32 %v1901 to i64
  %v1903 = call i64 @llvm.fshl.i64(i64 %v1900, i64 %v1900, i64 7)
  %v1904 = mul i64 %v1903, 6364136223846793005
  %v1905 = xor i64 %v1904, %v1902
  %12 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1905)
  %v1906 = load i16, ptr @g5, align 2
  %v1907 = zext i16 %v1906 to i64
  %v1908 = call i64 @llvm.fshl.i64(i64 %v1905, i64 %v1905, i64 7)
  %v1909 = mul i64 %v1908, 6364136223846793005
  %v1910 = xor i64 %v1909, %v1907
  %v1911 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 1), align 2
  %v1912 = zext i16 %v1911 to i64
  %v1913 = call i64 @llvm.fshl.i64(i64 %v1910, i64 %v1910, i64 7)
  %v1914 = mul i64 %v1913, 6364136223846793005
  %v1915 = xor i64 %v1914, %v1912
  %v1916 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 2), align 2
  %v1917 = zext i16 %v1916 to i64
  %v1918 = call i64 @llvm.fshl.i64(i64 %v1915, i64 %v1915, i64 7)
  %v1919 = mul i64 %v1918, 6364136223846793005
  %v1920 = xor i64 %v1919, %v1917
  %v1921 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 3), align 2
  %v1922 = zext i16 %v1921 to i64
  %v1923 = call i64 @llvm.fshl.i64(i64 %v1920, i64 %v1920, i64 7)
  %v1924 = mul i64 %v1923, 6364136223846793005
  %v1925 = xor i64 %v1924, %v1922
  %v1926 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 4), align 2
  %v1927 = zext i16 %v1926 to i64
  %v1928 = call i64 @llvm.fshl.i64(i64 %v1925, i64 %v1925, i64 7)
  %v1929 = mul i64 %v1928, 6364136223846793005
  %v1930 = xor i64 %v1929, %v1927
  %v1931 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 5), align 2
  %v1932 = zext i16 %v1931 to i64
  %v1933 = call i64 @llvm.fshl.i64(i64 %v1930, i64 %v1930, i64 7)
  %v1934 = mul i64 %v1933, 6364136223846793005
  %v1935 = xor i64 %v1934, %v1932
  %v1936 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 6), align 2
  %v1937 = zext i16 %v1936 to i64
  %v1938 = call i64 @llvm.fshl.i64(i64 %v1935, i64 %v1935, i64 7)
  %v1939 = mul i64 %v1938, 6364136223846793005
  %v1940 = xor i64 %v1939, %v1937
  %v1941 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 7), align 2
  %v1942 = zext i16 %v1941 to i64
  %v1943 = call i64 @llvm.fshl.i64(i64 %v1940, i64 %v1940, i64 7)
  %v1944 = mul i64 %v1943, 6364136223846793005
  %v1945 = xor i64 %v1944, %v1942
  %v1946 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 8), align 2
  %v1947 = zext i16 %v1946 to i64
  %v1948 = call i64 @llvm.fshl.i64(i64 %v1945, i64 %v1945, i64 7)
  %v1949 = mul i64 %v1948, 6364136223846793005
  %v1950 = xor i64 %v1949, %v1947
  %v1951 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 9), align 2
  %v1952 = zext i16 %v1951 to i64
  %v1953 = call i64 @llvm.fshl.i64(i64 %v1950, i64 %v1950, i64 7)
  %v1954 = mul i64 %v1953, 6364136223846793005
  %v1955 = xor i64 %v1954, %v1952
  %v1956 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 10), align 2
  %v1957 = zext i16 %v1956 to i64
  %v1958 = call i64 @llvm.fshl.i64(i64 %v1955, i64 %v1955, i64 7)
  %v1959 = mul i64 %v1958, 6364136223846793005
  %v1960 = xor i64 %v1959, %v1957
  %v1961 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 11), align 2
  %v1962 = zext i16 %v1961 to i64
  %v1963 = call i64 @llvm.fshl.i64(i64 %v1960, i64 %v1960, i64 7)
  %v1964 = mul i64 %v1963, 6364136223846793005
  %v1965 = xor i64 %v1964, %v1962
  %v1966 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 12), align 2
  %v1967 = zext i16 %v1966 to i64
  %v1968 = call i64 @llvm.fshl.i64(i64 %v1965, i64 %v1965, i64 7)
  %v1969 = mul i64 %v1968, 6364136223846793005
  %v1970 = xor i64 %v1969, %v1967
  %v1971 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 13), align 2
  %v1972 = zext i16 %v1971 to i64
  %v1973 = call i64 @llvm.fshl.i64(i64 %v1970, i64 %v1970, i64 7)
  %v1974 = mul i64 %v1973, 6364136223846793005
  %v1975 = xor i64 %v1974, %v1972
  %v1976 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 14), align 2
  %v1977 = zext i16 %v1976 to i64
  %v1978 = call i64 @llvm.fshl.i64(i64 %v1975, i64 %v1975, i64 7)
  %v1979 = mul i64 %v1978, 6364136223846793005
  %v1980 = xor i64 %v1979, %v1977
  %v1981 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 15), align 2
  %v1982 = zext i16 %v1981 to i64
  %v1983 = call i64 @llvm.fshl.i64(i64 %v1980, i64 %v1980, i64 7)
  %v1984 = mul i64 %v1983, 6364136223846793005
  %v1985 = xor i64 %v1984, %v1982
  %v1986 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 16), align 2
  %v1987 = zext i16 %v1986 to i64
  %v1988 = call i64 @llvm.fshl.i64(i64 %v1985, i64 %v1985, i64 7)
  %v1989 = mul i64 %v1988, 6364136223846793005
  %v1990 = xor i64 %v1989, %v1987
  %v1991 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 17), align 2
  %v1992 = zext i16 %v1991 to i64
  %v1993 = call i64 @llvm.fshl.i64(i64 %v1990, i64 %v1990, i64 7)
  %v1994 = mul i64 %v1993, 6364136223846793005
  %v1995 = xor i64 %v1994, %v1992
  %v1996 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 18), align 2
  %v1997 = zext i16 %v1996 to i64
  %v1998 = call i64 @llvm.fshl.i64(i64 %v1995, i64 %v1995, i64 7)
  %v1999 = mul i64 %v1998, 6364136223846793005
  %v2000 = xor i64 %v1999, %v1997
  %v2001 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 19), align 2
  %v2002 = zext i16 %v2001 to i64
  %v2003 = call i64 @llvm.fshl.i64(i64 %v2000, i64 %v2000, i64 7)
  %v2004 = mul i64 %v2003, 6364136223846793005
  %v2005 = xor i64 %v2004, %v2002
  %v2006 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 20), align 2
  %v2007 = zext i16 %v2006 to i64
  %v2008 = call i64 @llvm.fshl.i64(i64 %v2005, i64 %v2005, i64 7)
  %v2009 = mul i64 %v2008, 6364136223846793005
  %v2010 = xor i64 %v2009, %v2007
  %v2011 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 21), align 2
  %v2012 = zext i16 %v2011 to i64
  %v2013 = call i64 @llvm.fshl.i64(i64 %v2010, i64 %v2010, i64 7)
  %v2014 = mul i64 %v2013, 6364136223846793005
  %v2015 = xor i64 %v2014, %v2012
  %v2016 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 22), align 2
  %v2017 = zext i16 %v2016 to i64
  %v2018 = call i64 @llvm.fshl.i64(i64 %v2015, i64 %v2015, i64 7)
  %v2019 = mul i64 %v2018, 6364136223846793005
  %v2020 = xor i64 %v2019, %v2017
  %v2021 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 23), align 2
  %v2022 = zext i16 %v2021 to i64
  %v2023 = call i64 @llvm.fshl.i64(i64 %v2020, i64 %v2020, i64 7)
  %v2024 = mul i64 %v2023, 6364136223846793005
  %v2025 = xor i64 %v2024, %v2022
  %v2026 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 24), align 2
  %v2027 = zext i16 %v2026 to i64
  %v2028 = call i64 @llvm.fshl.i64(i64 %v2025, i64 %v2025, i64 7)
  %v2029 = mul i64 %v2028, 6364136223846793005
  %v2030 = xor i64 %v2029, %v2027
  %v2031 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 25), align 2
  %v2032 = zext i16 %v2031 to i64
  %v2033 = call i64 @llvm.fshl.i64(i64 %v2030, i64 %v2030, i64 7)
  %v2034 = mul i64 %v2033, 6364136223846793005
  %v2035 = xor i64 %v2034, %v2032
  %v2036 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 26), align 2
  %v2037 = zext i16 %v2036 to i64
  %v2038 = call i64 @llvm.fshl.i64(i64 %v2035, i64 %v2035, i64 7)
  %v2039 = mul i64 %v2038, 6364136223846793005
  %v2040 = xor i64 %v2039, %v2037
  %v2041 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 27), align 2
  %v2042 = zext i16 %v2041 to i64
  %v2043 = call i64 @llvm.fshl.i64(i64 %v2040, i64 %v2040, i64 7)
  %v2044 = mul i64 %v2043, 6364136223846793005
  %v2045 = xor i64 %v2044, %v2042
  %v2046 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 28), align 2
  %v2047 = zext i16 %v2046 to i64
  %v2048 = call i64 @llvm.fshl.i64(i64 %v2045, i64 %v2045, i64 7)
  %v2049 = mul i64 %v2048, 6364136223846793005
  %v2050 = xor i64 %v2049, %v2047
  %v2051 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 29), align 2
  %v2052 = zext i16 %v2051 to i64
  %v2053 = call i64 @llvm.fshl.i64(i64 %v2050, i64 %v2050, i64 7)
  %v2054 = mul i64 %v2053, 6364136223846793005
  %v2055 = xor i64 %v2054, %v2052
  %v2056 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 30), align 2
  %v2057 = zext i16 %v2056 to i64
  %v2058 = call i64 @llvm.fshl.i64(i64 %v2055, i64 %v2055, i64 7)
  %v2059 = mul i64 %v2058, 6364136223846793005
  %v2060 = xor i64 %v2059, %v2057
  %v2061 = load i16, ptr getelementptr inbounds ([32 x i16], ptr @g5, i64 0, i64 31), align 2
  %v2062 = zext i16 %v2061 to i64
  %v2063 = call i64 @llvm.fshl.i64(i64 %v2060, i64 %v2060, i64 7)
  %v2064 = mul i64 %v2063, 6364136223846793005
  %v2065 = xor i64 %v2064, %v2062
  %13 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v2065)
  ret i32 0
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #1

declare i32 @printf(ptr, ...)

define i64 @f1(i64 %p2, i16 %p4) {
entry:
  %v279 = zext i16 %p4 to i33
  store i33 %v279, ptr @g2, align 8
  ret i64 0
}

attributes #0 = { alwaysinline }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { noinline }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
