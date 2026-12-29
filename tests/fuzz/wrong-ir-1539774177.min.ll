; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-18/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-18/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [8 x i32] [i32 512, i32 2, i32 2147483647, i32 -1, i32 1310931692, i32 -2147483648, i32 -2147483648, i32 -1]
@g1 = global [16 x i1] [i1 true, i1 true, i1 false, i1 false, i1 false, i1 false, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 false, i1 false, i1 false, i1 true]
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: noinline
define i1 @f0(<3 x float> %p0, i64 %p1, i32 %p2, <16 x i16> %p3, i32 %p4, i5 %p5, <32 x i8> %p6) #0 {
entry:
  %v1 = lshr i32 %p2, 1
  %v2 = srem i32 %v1, 1048576
  %v3 = sub i32 %p4, %p2
  %v4 = trunc i32 %p4 to i8
  %v5 = icmp eq i8 %v4, %v4
  %v6 = call i32 @llvm.abs.i32(i32 %p2, i1 false)
  %v7 = trunc i32 %p4 to i16
  %v8 = insertelement <8 x i16> poison, i16 %v7, i32 0
  %v9 = shufflevector <8 x i16> %v8, <8 x i16> poison, <8 x i32> zeroinitializer
  %v10 = add <8 x i16> %v9, <i16 32767, i16 -1, i16 -1, i16 -32768, i16 -32768, i16 32767, i16 3, i16 3>
  %v11 = icmp ult <8 x i16> %v10, %v10
  %v12 = select <8 x i1> %v11, <8 x i16> %v10, <8 x i16> %v10
  %v13 = sext i5 %p5 to i32
  %v14 = insertelement <3 x i32> poison, i32 %v13, i32 0
  %v15 = shufflevector <3 x i32> %v14, <3 x i32> poison, <3 x i32> zeroinitializer
  %v16 = add <3 x i32> %v15, <i32 8388608, i32 -1434123165, i32 -2147483648>
  %v17 = trunc <3 x i32> %v16 to <3 x i8>
  %v18 = shufflevector <2 x i64> splat (i64 -1), <2 x i64> <i64 8389184204897241387, i64 2>, <2 x i32> <i32 0, i32 3>
  %v19 = icmp sle i32 %p2, %v6
  %v20 = and i64 %p1, 15
  %v21 = getelementptr inbounds i1, ptr @g1, i64 %v20
  %v22 = load i1, ptr %v21, align 1
  br i1 %v5, label %b23, label %b24

b23:                                              ; preds = %entry
  %v26 = mul <8 x i16> zeroinitializer, %v10
  br label %b25

b24:                                              ; preds = %entry
  %v27 = icmp ugt i16 %v7, %v7
  %v28 = select i1 %v27, i8 %v4, i8 -1
  br label %b25

b25:                                              ; preds = %b24, %b23
  %v29 = phi <8 x i16> [ <i16 14007, i16 4096, i16 128, i16 -32768, i16 -32768, i16 2, i16 -32768, i16 -1>, %b23 ], [ %v10, %b24 ]
  %v30 = phi <8 x i16> [ %v10, %b23 ], [ %v12, %b24 ]
  %v31 = phi <8 x i16> [ %v12, %b23 ], [ %v12, %b24 ]
  %v32 = and i16 %v7, 15
  switch i16 %v32, label %b34 [
    i16 9, label %b35
  ]

b35:                                              ; preds = %b25
  %v37 = or i32 %v3, 1
  %v38 = urem i32 %p2, %v37
  %v39 = mul i64 %p1, %p1
  br label %b33

b34:                                              ; preds = %b25
  %v40 = lshr i32 %v6, 2
  %v41 = lshr i32 -1212024972, 2
  %v42 = add nuw nsw i32 %v40, %v41
  %v43 = sub nsw i32 %v40, %v41
  br label %b33

b33:                                              ; preds = %b34, %b35
  %v44 = phi i32 [ %v13, %b35 ], [ %v43, %b34 ]
  %v45 = trunc <4 x i16> zeroinitializer to <4 x i8>
  %v46 = fpext float -7.250000e+00 to double
  %v47 = sub <3 x i32> %v16, %v16
  %v48 = call i64 @llvm.abs.i64(i64 9223372036854775807, i1 false)
  %v49 = mul <8 x i16> zeroinitializer, %v31
  %v50 = and i64 %v48, 7
  %v51 = getelementptr inbounds i32, ptr @g0, i64 %v50
  %v52 = load i32, ptr %v51, align 4
  %v53 = and i64 %p1, 7
  %v54 = getelementptr inbounds i32, ptr @g0, i64 %v53
  store i32 %v13, ptr %v54, align 4
  %v55 = trunc i32 %v44 to i16
  %v56 = sitofp i16 %v55 to float
  %v57 = fmul float %v56, %v56
  %v58 = or i64 %v48, 1
  %v59 = lshr i64 %v48, 1
  %v60 = srem i64 %v59, %v58
  %v61 = insertelement <4 x i32> poison, i32 %p4, i32 0
  %v62 = shufflevector <4 x i32> %v61, <4 x i32> poison, <4 x i32> zeroinitializer
  %v63 = add <4 x i32> %v62, zeroinitializer
  %v64 = call i32 @llvm.vector.reduce.or.v4i32(<4 x i32> %v63)
  %v65 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 2), align 4
  %v66 = icmp sge i32 %v65, %v44
  %v67 = select i1 %v66, i32 %v3, i32 %v44
  br i1 %v22, label %b68, label %b70

b68:                                              ; preds = %b33
  %v71 = trunc i32 %v44 to i24
  %v72 = sub i24 -8388608, %v71
  br label %b70

b70:                                              ; preds = %b68, %b33
  %v73 = phi i24 [ 1, %b33 ], [ %v72, %b68 ]
  %v74 = phi i24 [ 1, %b33 ], [ %v72, %b68 ]
  %v75 = phi i24 [ -1, %b33 ], [ %v71, %b68 ]
  %v76 = and i64 %v60, 7
  %v77 = getelementptr inbounds i32, ptr @g0, i64 %v76
  %v78 = load i32, ptr %v77, align 4
  %v79 = trunc i32 %v3 to i16
  %v80 = sitofp i16 %v79 to float
  %v81 = insertelement <4 x float> poison, float %v80, i32 0
  %v82 = shufflevector <4 x float> %v81, <4 x float> poison, <4 x i32> zeroinitializer
  %v83 = fadd <4 x float> %v82, <float 1.000000e+00, float 3.000000e+00, float 1.000000e+06, float 1.000000e+00>
  %v84 = and i32 %v67, 3
  %v85 = insertelement <4 x float> %v83, float 1.000000e+06, i32 %v84
  %v86 = zext i1 %v19 to i7
  %v87 = call i7 @llvm.umax.i7(i7 %v86, i7 %v86)
  %v88 = insertelement <8 x i32> poison, i32 %p4, i32 0
  %v89 = shufflevector <8 x i32> %v88, <8 x i32> poison, <8 x i32> zeroinitializer
  %v90 = add <8 x i32> %v89, <i32 451399799, i32 1, i32 -1, i32 0, i32 531449911, i32 1, i32 -1, i32 -1>
  %v91 = zext <8 x i32> %v90 to <8 x i64>
  %v92 = or i64 %v48, 1
  %v93 = lshr i64 %v60, 1
  %v94 = sdiv i64 %v93, %v92
  %v95 = and i32 %v67, 3
  %v96 = extractelement <4 x i16> <i16 32767, i16 -32768, i16 256, i16 2>, i32 %v95
  br i1 %v19, label %b97, label %b98

b97:                                              ; preds = %b70
  %v100 = zext i24 %v73 to i32
  %v101 = insertelement <2 x i32> poison, i32 %v100, i32 0
  %v102 = shufflevector <2 x i32> %v101, <2 x i32> poison, <2 x i32> zeroinitializer
  %v103 = add <2 x i32> %v102, <i32 -1, i32 -2147483648>
  %v104 = call i32 @llvm.vector.reduce.or.v2i32(<2 x i32> %v103)
  br label %b99

b98:                                              ; preds = %b70
  %v105 = icmp sge i64 %v94, %v48
  %v106 = select i1 %v105, <16 x i16> %p3, <16 x i16> %p3
  %v107 = bitcast <8 x i16> %v29 to i128
  %v110 = and i64 %v48, 7
  %v111 = or i64 %v110, 1
  %v112 = mul i64 %v111, 1
  br label %b108

b108:                                             ; preds = %b135, %b98
  %i113 = phi i64 [ 0, %b98 ], [ %v137, %b135 ]
  %c114 = phi i128 [ %v107, %b98 ], [ %v107, %b135 ]
  %c115 = phi i8 [ %v4, %b98 ], [ %c115, %b135 ]
  %c116 = phi <4 x i64> [ <i64 3, i64 4847705500717638873, i64 9223372036854775807, i64 -9223372036854775808>, %b98 ], [ %c116, %b135 ]
  br i1 %v66, label %b117, label %b119

b117:                                             ; preds = %b108
  %v120 = call i16 @llvm.bswap.i16(i16 %v79)
  %v121 = shufflevector <4 x i32> %v63, <4 x i32> %v63, <4 x i32> <i32 0, i32 4, i32 1, i32 5>
  %v122 = sext i1 %v66 to i17
  %v123 = or i17 %v122, 1
  %v124 = lshr i17 %v122, 1
  %v125 = sdiv i17 %v124, %v123
  %v126 = icmp uge i128 %v107, %c114
  %v127 = select i1 %v126, i128 -5105195405776465123, i128 %c114
  br label %b119

b119:                                             ; preds = %b117, %b108
  %v128 = phi <4 x i32> [ %v63, %b108 ], [ <i32 1, i32 3, i32 1818673773, i32 -1>, %b117 ]
  %v129 = phi i16 [ -1, %b108 ], [ %v96, %b117 ]
  %v130 = fcmp one double 1.000000e+00, %v46
  %v131 = or <4 x i32> zeroinitializer, splat (i32 1)
  %v132 = urem <4 x i32> <i32 -2147483648, i32 -2147483648, i32 2147483647, i32 -1>, %v131
  %v133 = fdiv double 3.000000e+00, %v46
  %v134 = add i16 %v79, %v96
  br i1 %v66, label %b109, label %b135

b135:                                             ; preds = %b119
  %v136 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 6), align 4
  %v137 = add i64 %i113, 1
  %v138 = icmp ult i64 %v137, %v112
  br i1 %v138, label %b108, label %b109

b109:                                             ; preds = %b135, %b119
  %v139 = phi i64 [ %i113, %b119 ], [ %v60, %b135 ]
  %v140 = phi double [ %v46, %b119 ], [ %v133, %b135 ]
  %v141 = phi i8 [ %v4, %b119 ], [ -106, %b135 ]
  br label %b99

b99:                                              ; preds = %b109, %b97
  %v142 = phi i32 [ %v104, %b97 ], [ %v67, %b109 ]
  %v143 = phi i32 [ %v100, %b97 ], [ %v65, %b109 ]
  %v144 = phi i32 [ %v78, %b97 ], [ 4, %b109 ]
  %v145 = icmp ule i64 %p1, %p1
  %v146 = select i1 %v145, i64 -1, i64 1591131862537415142
  %v147 = and i64 %v60, 15
  %v148 = getelementptr inbounds i1, ptr @g1, i64 %v147
  %v149 = load i1, ptr %v148, align 1
  %v150 = trunc i32 %v44 to i8
  %v151 = insertelement <8 x i8> poison, i8 %v150, i32 0
  %v152 = shufflevector <8 x i8> %v151, <8 x i8> poison, <8 x i32> zeroinitializer
  %v153 = add <8 x i8> %v152, <i8 1, i8 -128, i8 1, i8 -128, i8 -128, i8 -1, i8 66, i8 -128>
  %v154 = lshr <8 x i8> %v153, splat (i8 2)
  %v155 = lshr <8 x i8> %v153, splat (i8 2)
  %v156 = add nsw <8 x i8> %v154, %v155
  %v157 = sub nsw <8 x i8> %v154, %v155
  %v158 = mul i64 %p1, %v60
  %v159 = fsub double %v46, %v46
  br i1 %v22, label %b160, label %b161

b160:                                             ; preds = %b99
  %v163 = or i1 %v22, %v22
  br label %b162

b161:                                             ; preds = %b99
  %v164 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 3), align 4
  br i1 %v22, label %b165, label %b167

b165:                                             ; preds = %b161
  %v168 = mul i64 %v60, %v158
  %v169 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 6), align 1
  %v170 = and i64 %v94, 7
  %v171 = getelementptr inbounds i32, ptr @g0, i64 %v170
  %v172 = load i32, ptr %v171, align 4
  %v173 = mul <8 x i32> %v90, %v90
  %v174 = sext i32 %v65 to i33
  %v175 = call i33 @llvm.smax.i33(i33 %v174, i33 %v174)
  br label %b167

b167:                                             ; preds = %b165, %b161
  %v176 = phi i33 [ -4294967296, %b161 ], [ %v174, %b165 ]
  %v177 = insertelement <4 x i64> poison, i64 %v158, i32 0
  %v178 = shufflevector <4 x i64> %v177, <4 x i64> poison, <4 x i32> zeroinitializer
  %v179 = add <4 x i64> %v178, zeroinitializer
  %v180 = shufflevector <4 x i64> %v179, <4 x i64> %v179, <4 x i32> <i32 0, i32 5, i32 2, i32 7>
  br label %b162

b162:                                             ; preds = %b167, %b160
  %v181 = phi i1 [ %v163, %b160 ], [ %v66, %b167 ]
  %v182 = and i64 %v94, 7
  %v183 = getelementptr inbounds i32, ptr @g0, i64 %v182
  store i32 %v144, ptr %v183, align 4
  %v184 = sext i32 %v44 to i63
  %v185 = trunc i63 %v184 to i8
  %v186 = call i16 @llvm.vector.reduce.umin.v8i16(<8 x i16> %v31)
  %v187 = call double @llvm.ceil.f64(double 1.000000e+06)
  store i32 %v144, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 1), align 4
  %v188 = icmp sle i64 %v158, %v60
  %v189 = select i1 %v188, float %v80, float %v57
  %v190 = zext i16 %v7 to i32
  %v191 = insertelement <2 x i32> poison, i32 %v190, i32 0
  %v192 = shufflevector <2 x i32> %v191, <2 x i32> poison, <2 x i32> zeroinitializer
  %v193 = add <2 x i32> %v192, <i32 1230672971, i32 -2147483648>
  %v194 = shufflevector <2 x i32> %v193, <2 x i32> %v193, <2 x i32> <i32 0, i32 2>
  %v195 = icmp ugt i32 %v67, 2147483647
  %v196 = select i1 %v195, i32 %v190, i32 %v190
  %v197 = and i64 %v94, 7
  %v198 = getelementptr inbounds i32, ptr @g0, i64 %v197
  store i32 %v196, ptr %v198, align 4
  %v199 = or i7 %v86, 1
  %v200 = lshr i7 %v87, 1
  %v201 = srem i7 %v200, %v199
  %v202 = and <2 x i32> %v194, splat (i32 31)
  %v203 = lshr <2 x i32> zeroinitializer, %v202
  ret i1 %v149
}

define i128 @f1(i32 %p0) {
entry:
  %v204 = trunc i32 %p0 to i16
  %v205 = and i16 %v204, 15
  %v206 = ashr i16 %v204, %v205
  %v207 = and i64 0, 7
  %v208 = getelementptr inbounds i32, ptr @g0, i64 %v207
  %v209 = load i32, ptr %v208, align 4
  store i32 %p0, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 4), align 4
  %v210 = and i64 9223372036854775807, 7
  %v211 = getelementptr inbounds i32, ptr @g0, i64 %v210
  store i32 %v209, ptr %v211, align 4
  %v212 = trunc i32 %v209 to i8
  %v213 = insertelement <32 x i8> poison, i8 %v212, i32 0
  %v214 = shufflevector <32 x i8> %v213, <32 x i8> poison, <32 x i32> zeroinitializer
  %v215 = add <32 x i8> %v214, <i8 -1, i8 -128, i8 -128, i8 -1, i8 127, i8 4, i8 8, i8 -128, i8 -128, i8 127, i8 17, i8 -78, i8 -128, i8 127, i8 -87, i8 127, i8 -1, i8 1, i8 0, i8 127, i8 -128, i8 127, i8 1, i8 -1, i8 44, i8 87, i8 -1, i8 -128, i8 -128, i8 -83, i8 -128, i8 -1>
  %v216 = call <32 x i8> @llvm.fshl.v32i8(<32 x i8> %v215, <32 x i8> %v215, <32 x i8> %v215)
  %v217 = zext i16 %v204 to i128
  %v218 = sub i128 9223372036854775807, %v217
  %v219 = zext i8 %v212 to i64
  %v220 = and i64 %v219, 15
  %v221 = getelementptr inbounds i1, ptr @g1, i64 %v220
  %v222 = trunc i16 %v206 to i1
  store i1 %v222, ptr %v221, align 1
  %v223 = sext i8 %v212 to i64
  %v224 = insertelement <4 x i64> poison, i64 %v223, i32 0
  %v225 = shufflevector <4 x i64> %v224, <4 x i64> poison, <4 x i32> zeroinitializer
  %v226 = add <4 x i64> %v225, <i64 9223372036854775807, i64 -1, i64 9223372036854775807, i64 9223372036854775807>
  %v227 = xor <4 x i64> %v226, %v226
  %v228 = sext i1 %v222 to i16
  %v229 = sitofp i16 %v228 to float
  %v230 = insertelement <4 x float> poison, float %v229, i32 0
  %v231 = shufflevector <4 x float> %v230, <4 x float> poison, <4 x i32> zeroinitializer
  %v232 = fadd <4 x float> %v231, <float 3.000000e+00, float 5.000000e-01, float 1.000000e+06, float 5.000000e-01>
  %v233 = call <4 x float> @llvm.fma.v4f32(<4 x float> %v232, <4 x float> %v232, <4 x float> <float -7.250000e+00, float 5.000000e-01, float 0.000000e+00, float -1.500000e+00>)
  %v234 = and i64 %v219, 63
  %v235 = shl i64 %v223, %v234
  %v236 = call i64 @llvm.vector.reduce.umin.v4i64(<4 x i64> %v227)
  %v237 = and i64 %v219, 7
  %v238 = getelementptr inbounds i32, ptr @g0, i64 %v237
  store i32 %p0, ptr %v238, align 4
  %v239 = and i64 %v223, 7
  %v240 = getelementptr inbounds i32, ptr @g0, i64 %v239
  %v241 = load i32, ptr %v240, align 4
  %v242 = trunc i64 %v223 to i33
  %v243 = zext <32 x i8> %v215 to <32 x i64>
  %v244 = and i64 %v235, 7
  %v245 = getelementptr inbounds i32, ptr @g0, i64 %v244
  store i32 %v241, ptr %v245, align 4
  %v246 = zext i8 %v212 to i32
  %v247 = insertelement <2 x i32> poison, i32 %v246, i32 0
  %v248 = shufflevector <2 x i32> %v247, <2 x i32> poison, <2 x i32> zeroinitializer
  %v249 = add <2 x i32> %v248, zeroinitializer
  %v250 = insertelement <2 x i32> %v249, i32 %v209, i32 0
  %v251 = zext i1 %v222 to i5
  %v252 = call i5 @llvm.smin.i5(i5 2, i5 %v251)
  %v253 = xor i64 %v219, %v223
  switch i32 %v209, label %b255 [
    i32 9, label %b256
    i32 15, label %b257
    i32 6, label %b258
    i32 12, label %b259
    i32 3, label %b256
    i32 1, label %b257
  ]

b256:                                             ; preds = %entry, %entry
  %v260 = mul i5 %v251, %v252
  %v261 = trunc i64 %v223 to i32
  %v262 = insertelement <4 x i32> poison, i32 %v261, i32 0
  %v263 = shufflevector <4 x i32> %v262, <4 x i32> poison, <4 x i32> zeroinitializer
  %v264 = add <4 x i32> %v263, zeroinitializer
  %v265 = zext <4 x i32> %v264 to <4 x i64>
  br label %b254

b257:                                             ; preds = %entry, %entry
  br i1 %v222, label %b266, label %b268

b266:                                             ; preds = %b257
  store i1 %v222, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 10), align 1
  %v269 = trunc i64 %v236 to i8
  %v270 = insertelement <8 x i8> poison, i8 %v269, i32 0
  %v271 = shufflevector <8 x i8> %v270, <8 x i8> poison, <8 x i32> zeroinitializer
  %v272 = add <8 x i8> %v271, <i8 47, i8 -128, i8 -1, i8 2, i8 127, i8 1, i8 64, i8 1>
  %v273 = shufflevector <8 x i8> %v272, <8 x i8> %v272, <8 x i32> <i32 0, i32 8, i32 1, i32 9, i32 2, i32 10, i32 3, i32 11>
  %v274 = or i64 %v223, 1
  %v275 = udiv i64 %v236, %v274
  br label %b268

b268:                                             ; preds = %b266, %b257
  %v276 = phi <8 x i8> [ <i8 69, i8 123, i8 4, i8 127, i8 127, i8 -128, i8 -128, i8 -1>, %b257 ], [ %v272, %b266 ]
  %v277 = phi i64 [ %v236, %b257 ], [ %v275, %b266 ]
  br label %b254

b258:                                             ; preds = %entry
  %v278 = fsub <2 x double> <double 1.000000e+00, double 1.024000e+03>, <double -7.250000e+00, double 5.000000e-01>
  %v279 = zext i32 %v241 to i64
  %v280 = insertelement <2 x i64> poison, i64 %v279, i32 0
  %v281 = shufflevector <2 x i64> %v280, <2 x i64> poison, <2 x i32> zeroinitializer
  %v282 = add <2 x i64> %v281, <i64 2164433944963786471, i64 -9223372036854775808>
  %v283 = call <2 x i64> @llvm.bitreverse.v2i64(<2 x i64> %v282)
  br label %b254

b259:                                             ; preds = %entry
  %v284 = trunc i32 %p0 to i8
  %v285 = icmp uge i5 %v251, %v252
  %v286 = select i1 %v285, <2 x i32> %v249, <2 x i32> %v249
  br label %b254

b255:                                             ; preds = %entry
  %v287 = and i64 %v235, 7
  %v288 = getelementptr inbounds i32, ptr @g0, i64 %v287
  store i32 1370136044, ptr %v288, align 4
  br label %b254

b254:                                             ; preds = %b255, %b259, %b258, %b268, %b256
  %v289 = phi i5 [ %v251, %b256 ], [ %v251, %b268 ], [ %v251, %b258 ], [ %v251, %b259 ], [ %v252, %b255 ]
  %v290 = phi <4 x i32> [ %v264, %b256 ], [ <i32 -1, i32 0, i32 -1, i32 0>, %b268 ], [ zeroinitializer, %b258 ], [ <i32 3, i32 2, i32 1037561973, i32 -1>, %b259 ], [ <i32 -1, i32 -2147483648, i32 -680898239, i32 -2147483648>, %b255 ]
  %v291 = phi i32 [ %v246, %b256 ], [ %v209, %b268 ], [ %v209, %b258 ], [ %v209, %b259 ], [ %v209, %b255 ]
  %v292 = sext i16 %v204 to i64
  %v293 = insertelement <2 x i64> poison, i64 %v292, i32 0
  %v294 = shufflevector <2 x i64> %v293, <2 x i64> poison, <2 x i32> zeroinitializer
  %v295 = add <2 x i64> %v294, <i64 -9223372036854775808, i64 2545244627917974622>
  %v296 = shufflevector <2 x i64> %v295, <2 x i64> %v295, <2 x i32> <i32 0, i32 2>
  br i1 %v222, label %b297, label %b299

b297:                                             ; preds = %b254
  %v300 = urem <4 x i32> %v290, <i32 512, i32 100, i32 1000, i32 131072>
  %v301 = extractelement <4 x i64> zeroinitializer, i32 2
  %v302 = add i8 %v212, %v212
  %v303 = fcmp uno float %v229, %v229
  %v304 = select i1 %v303, float 0.000000e+00, float %v229
  %v305 = call float @llvm.copysign.f32(float %v229, float %v304)
  br label %b299

b299:                                             ; preds = %b297, %b254
  %v306 = phi float [ %v229, %b254 ], [ %v305, %b297 ]
  %v307 = icmp ugt i64 %v236, %v292
  %v308 = trunc i128 %v217 to i16
  %v309 = sitofp i16 %v308 to double
  %v310 = select i1 %v307, double %v309, double %v309
  %v313 = trunc i64 %v223 to i17
  br label %b311

b311:                                             ; preds = %b311, %b299
  %i314 = phi i16 [ 0, %b299 ], [ %v326, %b311 ]
  %c315 = phi i32 [ %v209, %b299 ], [ %v323, %b311 ]
  %c316 = phi i64 [ %v236, %b299 ], [ %c316, %b311 ]
  %c317 = phi i17 [ %v313, %b299 ], [ %c317, %b311 ]
  %c318 = phi i16 [ %v204, %b299 ], [ 0, %b311 ]
  %v319 = trunc i16 %v228 to i7
  %v320 = icmp sge i7 %v319, %v319
  %v321 = and i64 %v236, 7
  %v322 = getelementptr inbounds i32, ptr @g0, i64 %v321
  store i32 %c315, ptr %v322, align 4
  %v323 = or i32 %c315, %v241
  %v324 = call <2 x i32> @llvm.bitreverse.v2i32(<2 x i32> %v249)
  %v325 = icmp sgt i8 %v212, 42
  %v326 = add i16 %i314, 1
  %v327 = icmp ult i16 %v326, 30
  br i1 %v327, label %b311, label %b312

b312:                                             ; preds = %b311
  %v328 = phi i17 [ %v313, %b311 ]
  store i1 true, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 7), align 1
  store i32 %v209, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 5), align 4
  %v329 = mul i32 %v246, %v246
  %v330 = extractelement <3 x float> <float -1.500000e+00, float -7.250000e+00, float 5.000000e-01>, i32 0
  %v331 = or i1 %v307, %v222
  %v332 = and i64 %v223, 7
  %v333 = getelementptr inbounds i32, ptr @g0, i64 %v332
  %v334 = load i32, ptr %v333, align 4
  %v335 = trunc i32 %v246 to i16
  %v336 = insertelement <4 x i16> poison, i16 %v335, i32 0
  %v337 = shufflevector <4 x i16> %v336, <4 x i16> poison, <4 x i32> zeroinitializer
  %v338 = add <4 x i16> %v337, <i16 21328, i16 -32768, i16 3, i16 -32768>
  %v339 = add <4 x i16> %v338, %v338
  %v340 = sext i5 %v251 to i7
  %v341 = icmp slt i7 %v340, 63
  %v342 = call double @llvm.fabs.f64(double %v309)
  %v343 = add i1 %v331, %v341
  ret i128 %v218
}

; Function Attrs: alwaysinline
define i64 @f2(i32 %p0, i32 %p1, i64 %p2, i32 %p3, i64 %p4, <4 x double> %p5) #1 {
entry:
  %v344 = trunc i32 %p1 to i1
  br i1 %v344, label %b345, label %b346

b345:                                             ; preds = %entry
  %v348 = call i128 @f1(i32 %p0)
  %v349 = zext i1 %v344 to i7
  %v350 = sub i7 3, %v349
  br label %b347

b346:                                             ; preds = %entry
  %v351 = trunc i32 %p1 to i16
  %v352 = sitofp i16 %v351 to float
  %v353 = fcmp oeq float %v352, 5.000000e-01
  %v354 = select i1 %v353, i32 %p0, i32 -2147483648
  br label %b347

b347:                                             ; preds = %b346, %b345
  %v355 = phi i7 [ %v350, %b345 ], [ -1, %b346 ]
  %v356 = phi i7 [ %v350, %b345 ], [ -1, %b346 ]
  %v357 = phi i128 [ %v348, %b345 ], [ 3, %b346 ]
  br i1 %v344, label %b358, label %b359

b358:                                             ; preds = %b347
  %v361 = trunc i64 %p2 to i8
  %v362 = add i8 %v361, %v361
  %v363 = call i64 @llvm.ctlz.i64(i64 -1712785801729378111, i1 false)
  %v364 = trunc i64 %v363 to i16
  %v365 = sitofp i16 %v364 to double
  %v366 = insertelement <2 x double> poison, double %v365, i32 0
  %v367 = shufflevector <2 x double> %v366, <2 x double> poison, <2 x i32> zeroinitializer
  %v368 = fadd <2 x double> %v367, <double -0.000000e+00, double 1.024000e+03>
  %v369 = fneg <2 x double> %v368
  br label %b360

b359:                                             ; preds = %b347
  %v370 = trunc i32 %p1 to i16
  %v371 = sitofp i16 %v370 to double
  %v372 = insertelement <2 x double> poison, double %v371, i32 0
  %v373 = shufflevector <2 x double> %v372, <2 x double> poison, <2 x i32> zeroinitializer
  %v374 = fadd <2 x double> %v373, zeroinitializer
  %v375 = call <2 x i32> @llvm.fptosi.sat.v2i32.v2f64(<2 x double> %v374)
  %v376 = sitofp <2 x i32> %v375 to <2 x double>
  %v377 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 2), align 4
  br label %b360

b360:                                             ; preds = %b359, %b358
  %v378 = phi <2 x double> [ %v368, %b358 ], [ %v376, %b359 ]
  %v379 = phi i8 [ %v362, %b358 ], [ -128, %b359 ]
  %v382 = zext i7 %v355 to i16
  %v383 = uitofp i16 %v382 to double
  br label %b380

b380:                                             ; preds = %b380, %b360
  %i384 = phi i16 [ 0, %b360 ], [ %v413, %b380 ]
  %c385 = phi double [ %v383, %b360 ], [ %v383, %b380 ]
  %v386 = zext i7 %v355 to i16
  %v387 = sitofp i16 %v386 to float
  %v388 = insertelement <2 x float> poison, float %v387, i32 0
  %v389 = shufflevector <2 x float> %v388, <2 x float> poison, <2 x i32> zeroinitializer
  %v390 = fadd <2 x float> %v389, zeroinitializer
  %v391 = fadd <2 x float> %v390, %v390
  %v392 = sext i8 %v379 to i32
  %v393 = insertelement <4 x i32> poison, i32 %v392, i32 0
  %v394 = shufflevector <4 x i32> %v393, <4 x i32> poison, <4 x i32> zeroinitializer
  %v395 = add <4 x i32> %v394, zeroinitializer
  %v396 = and i32 %p1, 3
  %v397 = insertelement <4 x i32> %v395, i32 268435456, i32 %v396
  %v398 = and i64 %p4, 15
  %v399 = getelementptr inbounds i1, ptr @g1, i64 %v398
  store i1 %v344, ptr %v399, align 1
  %v400 = zext i8 %v379 to i16
  %v401 = uitofp i16 %v400 to float
  %v402 = insertelement <3 x float> poison, float %v401, i32 0
  %v403 = shufflevector <3 x float> %v402, <3 x float> poison, <3 x i32> zeroinitializer
  %v404 = fadd <3 x float> %v403, zeroinitializer
  %v405 = fdiv <3 x float> <float -7.250000e+00, float -1.500000e+00, float 0.000000e+00>, %v404
  %v406 = sub i64 -1, %p4
  %v407 = insertelement <4 x i64> poison, i64 %v406, i32 0
  %v408 = shufflevector <4 x i64> %v407, <4 x i64> poison, <4 x i32> zeroinitializer
  %v409 = add <4 x i64> %v408, <i64 -1, i64 524288, i64 2147483648, i64 3>
  %v410 = sub <4 x i64> %v409, %v409
  %v411 = and i64 %p4, 63
  %v412 = shl i64 %p2, %v411
  %v413 = add i16 %i384, 2
  %v414 = icmp ne i16 %v413, 76
  br i1 %v414, label %b380, label %b381

b381:                                             ; preds = %b380
  %v415 = phi <3 x float> [ zeroinitializer, %b380 ]
  %v416 = sext i7 %v356 to i48
  %v417 = sub i48 %v416, %v416
  %v418 = call i7 @llvm.umin.i7(i7 %v356, i7 %v355)
  store i32 %p3, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 1), align 4
  %v419 = add i32 %p0, %p3
  %v420 = insertelement <3 x i32> poison, i32 %p0, i32 0
  %v421 = shufflevector <3 x i32> %v420, <3 x i32> poison, <3 x i32> zeroinitializer
  %v422 = add <3 x i32> %v421, <i32 175137323, i32 2147483647, i32 3>
  %v423 = add <3 x i32> %v422, %v422
  %v424 = and i64 %p4, 15
  %v425 = getelementptr inbounds i1, ptr @g1, i64 %v424
  %v426 = load i1, ptr %v425, align 1
  ret i64 %p4
}

; Function Attrs: noinline
define i1 @f3(<3 x i32> %p0, <8 x i32> %p1, i33 %p2, <4 x i16> %p3, i64 %p4) #0 {
entry:
  %v427 = trunc i64 %p4 to i1
  %v428 = sub i1 %v427, %v427
  %v429 = zext i1 %v427 to i64
  %v430 = insertelement <4 x i64> poison, i64 %v429, i32 0
  %v431 = shufflevector <4 x i64> %v430, <4 x i64> poison, <4 x i32> zeroinitializer
  %v432 = add <4 x i64> %v431, <i64 -4194723821616030333, i64 -1, i64 -7819818505661013542, i64 -7485163902690768298>
  %v433 = call <4 x i64> @llvm.bswap.v4i64(<4 x i64> %v432)
  %v434 = trunc i33 %p2 to i32
  %v435 = and i32 %v434, %v434
  %v436 = and i32 %v434, 15
  switch i32 %v436, label %b438 [
    i32 3, label %b439
    i32 4, label %b440
    i32 9, label %b441
    i32 8, label %b442
  ]

b439:                                             ; preds = %entry
  %v443 = add i32 %v434, %v434
  %v444 = zext i1 %v428 to i16
  %v445 = uitofp i16 %v444 to double
  %v446 = fcmp uno double %v445, %v445
  %v447 = select i1 %v446, double 3.000000e+00, double %v445
  %v448 = call double @llvm.copysign.f64(double %v445, double %v447)
  %v449 = zext i1 %v427 to i16
  %v450 = insertelement <16 x i16> poison, i16 %v449, i32 0
  %v451 = shufflevector <16 x i16> %v450, <16 x i16> poison, <16 x i32> zeroinitializer
  %v452 = add <16 x i16> %v451, <i16 -1, i16 32767, i16 -1, i16 32767, i16 -32768, i16 -32768, i16 1, i16 -32768, i16 -32768, i16 8660, i16 64, i16 1, i16 1, i16 512, i16 1, i16 1>
  %v453 = add <16 x i16> zeroinitializer, %v452
  br label %b437

b440:                                             ; preds = %entry
  %v454 = zext i1 %v427 to i16
  %v455 = uitofp i16 %v454 to float
  %v456 = insertelement <3 x float> poison, float %v455, i32 0
  %v457 = shufflevector <3 x float> %v456, <3 x float> poison, <3 x i32> zeroinitializer
  %v458 = fadd <3 x float> %v457, zeroinitializer
  %v459 = trunc i64 %v429 to i16
  %v460 = insertelement <16 x i16> poison, i16 %v459, i32 0
  %v461 = shufflevector <16 x i16> %v460, <16 x i16> poison, <16 x i32> zeroinitializer
  %v462 = add <16 x i16> %v461, <i16 4096, i16 1, i16 -32768, i16 907, i16 11997, i16 -32768, i16 1024, i16 1, i16 2, i16 0, i16 -1, i16 8, i16 -1, i16 0, i16 -29077, i16 1024>
  %v463 = trunc i32 %v434 to i5
  %v464 = trunc i32 %v435 to i8
  %v465 = insertelement <32 x i8> poison, i8 %v464, i32 0
  %v466 = shufflevector <32 x i8> %v465, <32 x i8> poison, <32 x i32> zeroinitializer
  %v467 = add <32 x i8> %v466, zeroinitializer
  %v468 = call i1 @f0(<3 x float> %v458, i64 %v429, i32 %v435, <16 x i16> %v462, i32 %v434, i5 %v463, <32 x i8> %v467)
  %v469 = and i64 %v429, 7
  %v470 = getelementptr inbounds i32, ptr @g0, i64 %v469
  %v471 = load i32, ptr %v470, align 4
  %v472 = uitofp i16 %v459 to double
  %v473 = insertelement <4 x double> poison, double %v472, i32 0
  %v474 = shufflevector <4 x double> %v473, <4 x double> poison, <4 x i32> zeroinitializer
  %v475 = fadd <4 x double> %v474, <double -1.500000e+00, double -0.000000e+00, double -7.250000e+00, double 3.000000e+00>
  %v476 = call i64 @f2(i32 %v471, i32 %v434, i64 %p4, i32 %v435, i64 %v429, <4 x double> %v475)
  br label %b437

b441:                                             ; preds = %entry
  %v477 = and i64 %v429, %p4
  %v478 = extractelement <2 x i64> <i64 4398046511104, i64 -1>, i32 1
  br label %b437

b442:                                             ; preds = %entry
  %v479 = and i64 %v429, 7
  %v480 = getelementptr inbounds i32, ptr @g0, i64 %v479
  %v481 = load i32, ptr %v480, align 4
  br label %b437

b438:                                             ; preds = %entry
  %v482 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %v435, i32 %v434)
  %v483 = extractvalue { i32, i1 } %v482, 0
  %v484 = extractvalue { i32, i1 } %v482, 1
  %v485 = trunc i32 %v434 to i16
  %v486 = insertelement <8 x i16> poison, i16 %v485, i32 0
  %v487 = shufflevector <8 x i16> %v486, <8 x i16> poison, <8 x i32> zeroinitializer
  %v488 = add <8 x i16> %v487, zeroinitializer
  %v489 = icmp ugt <8 x i16> %v488, %v488
  %v490 = select <8 x i1> %v489, <8 x i16> <i16 32, i16 -1, i16 1024, i16 -32768, i16 -32768, i16 -32768, i16 -32768, i16 -1>, <8 x i16> %v488
  %v493 = trunc i33 %p2 to i8
  %v494 = insertelement <16 x i8> poison, i8 %v493, i32 0
  %v495 = shufflevector <16 x i8> %v494, <16 x i8> poison, <16 x i32> zeroinitializer
  %v496 = add <16 x i8> %v495, <i8 -128, i8 127, i8 127, i8 -79, i8 -128, i8 -1, i8 47, i8 -128, i8 4, i8 1, i8 1, i8 32, i8 4, i8 3, i8 66, i8 127>
  br label %b491

b491:                                             ; preds = %b491, %b438
  %i497 = phi i32 [ 0, %b438 ], [ %v520, %b491 ]
  %c498 = phi i32 [ %v435, %b438 ], [ %v515, %b491 ]
  %c499 = phi <16 x i8> [ %v496, %b438 ], [ %c499, %b491 ]
  %v500 = zext i1 %v427 to i16
  %v501 = uitofp i16 %v500 to double
  %v502 = fcmp uno double %v501, %v501
  %v503 = select i1 %v502, double 1.024000e+03, double %v501
  %v504 = call double @llvm.copysign.f64(double 1.000000e+06, double %v503)
  %v505 = trunc i32 %v483 to i16
  %v506 = insertelement <16 x i16> poison, i16 %v505, i32 0
  %v507 = shufflevector <16 x i16> %v506, <16 x i16> poison, <16 x i32> zeroinitializer
  %v508 = add <16 x i16> %v507, <i16 0, i16 0, i16 -32768, i16 -1, i16 2, i16 32767, i16 64, i16 -32768, i16 -1, i16 512, i16 19058, i16 0, i16 3, i16 -32768, i16 128, i16 128>
  %v509 = trunc i16 %v500 to i5
  %v510 = trunc i32 %v434 to i8
  %v511 = insertelement <32 x i8> poison, i8 %v510, i32 0
  %v512 = shufflevector <32 x i8> %v511, <32 x i8> poison, <32 x i32> zeroinitializer
  %v513 = add <32 x i8> %v512, zeroinitializer
  %v514 = call i1 @f0(<3 x float> <float -0.000000e+00, float 1.024000e+03, float 3.000000e+00>, i64 %p4, i32 %v435, <16 x i16> %v508, i32 %v435, i5 %v509, <32 x i8> %v513)
  %v515 = zext i16 %v500 to i32
  %v516 = insertelement <4 x i32> poison, i32 %v515, i32 0
  %v517 = shufflevector <4 x i32> %v516, <4 x i32> poison, <4 x i32> zeroinitializer
  %v518 = add <4 x i32> %v517, <i32 -2147483648, i32 1, i32 4096, i32 0>
  %v519 = or <4 x i32> %v518, %v518
  %v520 = add i32 %i497, 2
  %v521 = icmp ne i32 %v520, 42
  br i1 %v521, label %b491, label %b492

b492:                                             ; preds = %b491
  %v522 = phi double [ %v501, %b491 ]
  %v523 = phi i16 [ 32767, %b491 ]
  br label %b437

b437:                                             ; preds = %b492, %b442, %b441, %b440, %b439
  %v524 = phi i32 [ 0, %b439 ], [ %v471, %b440 ], [ %v434, %b441 ], [ %v435, %b442 ], [ 0, %b492 ]
  %v525 = phi i32 [ %v435, %b439 ], [ %v471, %b440 ], [ %v434, %b441 ], [ %v434, %b442 ], [ %v434, %b492 ]
  %v526 = phi i16 [ %v444, %b439 ], [ %v454, %b440 ], [ -1, %b441 ], [ -1, %b442 ], [ %v485, %b492 ]
  ret i1 %v428
}

define i32 @main() {
entry:
  %v527 = call i1 @f0(<3 x float> zeroinitializer, i64 -9223372036854775808, i32 1, <16 x i16> zeroinitializer, i32 -1584802715, i5 14, <32 x i8> <i8 -1, i8 16, i8 80, i8 -10, i8 1, i8 -128, i8 1, i8 -128, i8 -1, i8 1, i8 3, i8 -1, i8 0, i8 -1, i8 3, i8 -128, i8 127, i8 -1, i8 -128, i8 -128, i8 83, i8 127, i8 -82, i8 16, i8 14, i8 -1, i8 -127, i8 2, i8 -19, i8 -128, i8 8, i8 127>)
  %v528 = sext i1 %v527 to i64
  %v529 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v530 = mul i64 %v529, 6364136223846793005
  %v531 = xor i64 %v530, %v528
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v531)
  %v532 = call i1 @f0(<3 x float> zeroinitializer, i64 -1, i32 1, <16 x i16> zeroinitializer, i32 1073741824, i5 -16, <32 x i8> <i8 -1, i8 -1, i8 41, i8 127, i8 -1, i8 127, i8 -1, i8 -128, i8 1, i8 32, i8 127, i8 2, i8 4, i8 -1, i8 127, i8 2, i8 127, i8 127, i8 127, i8 -128, i8 -128, i8 4, i8 64, i8 -1, i8 1, i8 127, i8 -1, i8 32, i8 -128, i8 1, i8 -128, i8 -128>)
  %v533 = sext i1 %v532 to i64
  %v534 = call i64 @llvm.fshl.i64(i64 %v531, i64 %v531, i64 7)
  %v535 = mul i64 %v534, 6364136223846793005
  %v536 = xor i64 %v535, %v533
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v536)
  %v537 = call i128 @f1(i32 1048576)
  %v538 = lshr i128 %v537, 64
  %v539 = trunc i128 %v538 to i64
  %v540 = trunc i128 %v537 to i64
  %v541 = xor i64 %v539, %v540
  %v542 = call i64 @llvm.fshl.i64(i64 %v536, i64 %v536, i64 7)
  %v543 = mul i64 %v542, 6364136223846793005
  %v544 = xor i64 %v543, %v541
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v544)
  %v545 = call i64 @f2(i32 8, i32 -1, i64 -982488630000122593, i32 2, i64 549755813888, <4 x double> zeroinitializer)
  %v546 = call i64 @llvm.fshl.i64(i64 %v544, i64 %v544, i64 7)
  %v547 = mul i64 %v546, 6364136223846793005
  %v548 = xor i64 %v547, %v545
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v548)
  %v549 = call i1 @f3(<3 x i32> <i32 -2147483648, i32 2147483647, i32 0>, <8 x i32> <i32 4194304, i32 -2147483648, i32 -1, i32 -1, i32 -1, i32 -2147483648, i32 2147483647, i32 2097152>, i33 4294967295, <4 x i16> <i16 4, i16 1, i16 2, i16 32767>, i64 9223372036854775807)
  %v550 = sext i1 %v549 to i64
  %v551 = call i64 @llvm.fshl.i64(i64 %v548, i64 %v548, i64 7)
  %v552 = mul i64 %v551, 6364136223846793005
  %v553 = xor i64 %v552, %v550
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v553)
  %v554 = call i1 @f3(<3 x i32> <i32 0, i32 32768, i32 -2147483648>, <8 x i32> zeroinitializer, i33 -3284803760, <4 x i16> <i16 32767, i16 2, i16 32767, i16 2>, i64 1)
  %v555 = sext i1 %v554 to i64
  %v556 = call i64 @llvm.fshl.i64(i64 %v553, i64 %v553, i64 7)
  %v557 = mul i64 %v556, 6364136223846793005
  %v558 = xor i64 %v557, %v555
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v558)
  %v559 = load i32, ptr @g0, align 4
  %v560 = zext i32 %v559 to i64
  %v561 = call i64 @llvm.fshl.i64(i64 %v558, i64 %v558, i64 7)
  %v562 = mul i64 %v561, 6364136223846793005
  %v563 = xor i64 %v562, %v560
  %v564 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 1), align 4
  %v565 = zext i32 %v564 to i64
  %v566 = call i64 @llvm.fshl.i64(i64 %v563, i64 %v563, i64 7)
  %v567 = mul i64 %v566, 6364136223846793005
  %v568 = xor i64 %v567, %v565
  %v569 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 2), align 4
  %v570 = zext i32 %v569 to i64
  %v571 = call i64 @llvm.fshl.i64(i64 %v568, i64 %v568, i64 7)
  %v572 = mul i64 %v571, 6364136223846793005
  %v573 = xor i64 %v572, %v570
  %v574 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 3), align 4
  %v575 = zext i32 %v574 to i64
  %v576 = call i64 @llvm.fshl.i64(i64 %v573, i64 %v573, i64 7)
  %v577 = mul i64 %v576, 6364136223846793005
  %v578 = xor i64 %v577, %v575
  %v579 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 4), align 4
  %v580 = zext i32 %v579 to i64
  %v581 = call i64 @llvm.fshl.i64(i64 %v578, i64 %v578, i64 7)
  %v582 = mul i64 %v581, 6364136223846793005
  %v583 = xor i64 %v582, %v580
  %v584 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 5), align 4
  %v585 = zext i32 %v584 to i64
  %v586 = call i64 @llvm.fshl.i64(i64 %v583, i64 %v583, i64 7)
  %v587 = mul i64 %v586, 6364136223846793005
  %v588 = xor i64 %v587, %v585
  %v589 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 6), align 4
  %v590 = zext i32 %v589 to i64
  %v591 = call i64 @llvm.fshl.i64(i64 %v588, i64 %v588, i64 7)
  %v592 = mul i64 %v591, 6364136223846793005
  %v593 = xor i64 %v592, %v590
  %v594 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 7), align 4
  %v595 = zext i32 %v594 to i64
  %v596 = call i64 @llvm.fshl.i64(i64 %v593, i64 %v593, i64 7)
  %v597 = mul i64 %v596, 6364136223846793005
  %v598 = xor i64 %v597, %v595
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v598)
  %v599 = load i1, ptr @g1, align 1
  %v600 = sext i1 %v599 to i64
  %v601 = call i64 @llvm.fshl.i64(i64 %v598, i64 %v598, i64 7)
  %v602 = mul i64 %v601, 6364136223846793005
  %v603 = xor i64 %v602, %v600
  %v604 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 1), align 1
  %v605 = sext i1 %v604 to i64
  %v606 = call i64 @llvm.fshl.i64(i64 %v603, i64 %v603, i64 7)
  %v607 = mul i64 %v606, 6364136223846793005
  %v608 = xor i64 %v607, %v605
  %v609 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 2), align 1
  %v610 = sext i1 %v609 to i64
  %v611 = call i64 @llvm.fshl.i64(i64 %v608, i64 %v608, i64 7)
  %v612 = mul i64 %v611, 6364136223846793005
  %v613 = xor i64 %v612, %v610
  %v614 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 3), align 1
  %v615 = sext i1 %v614 to i64
  %v616 = call i64 @llvm.fshl.i64(i64 %v613, i64 %v613, i64 7)
  %v617 = mul i64 %v616, 6364136223846793005
  %v618 = xor i64 %v617, %v615
  %v619 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 4), align 1
  %v620 = sext i1 %v619 to i64
  %v621 = call i64 @llvm.fshl.i64(i64 %v618, i64 %v618, i64 7)
  %v622 = mul i64 %v621, 6364136223846793005
  %v623 = xor i64 %v622, %v620
  %v624 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 5), align 1
  %v625 = sext i1 %v624 to i64
  %v626 = call i64 @llvm.fshl.i64(i64 %v623, i64 %v623, i64 7)
  %v627 = mul i64 %v626, 6364136223846793005
  %v628 = xor i64 %v627, %v625
  %v629 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 6), align 1
  %v630 = sext i1 %v629 to i64
  %v631 = call i64 @llvm.fshl.i64(i64 %v628, i64 %v628, i64 7)
  %v632 = mul i64 %v631, 6364136223846793005
  %v633 = xor i64 %v632, %v630
  %v634 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 7), align 1
  %v635 = sext i1 %v634 to i64
  %v636 = call i64 @llvm.fshl.i64(i64 %v633, i64 %v633, i64 7)
  %v637 = mul i64 %v636, 6364136223846793005
  %v638 = xor i64 %v637, %v635
  %v639 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 8), align 1
  %v640 = sext i1 %v639 to i64
  %v641 = call i64 @llvm.fshl.i64(i64 %v638, i64 %v638, i64 7)
  %v642 = mul i64 %v641, 6364136223846793005
  %v643 = xor i64 %v642, %v640
  %v644 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 9), align 1
  %v645 = sext i1 %v644 to i64
  %v646 = call i64 @llvm.fshl.i64(i64 %v643, i64 %v643, i64 7)
  %v647 = mul i64 %v646, 6364136223846793005
  %v648 = xor i64 %v647, %v645
  %v649 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 10), align 1
  %v650 = sext i1 %v649 to i64
  %v651 = call i64 @llvm.fshl.i64(i64 %v648, i64 %v648, i64 7)
  %v652 = mul i64 %v651, 6364136223846793005
  %v653 = xor i64 %v652, %v650
  %v654 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 11), align 1
  %v655 = sext i1 %v654 to i64
  %v656 = call i64 @llvm.fshl.i64(i64 %v653, i64 %v653, i64 7)
  %v657 = mul i64 %v656, 6364136223846793005
  %v658 = xor i64 %v657, %v655
  %v659 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 12), align 1
  %v660 = sext i1 %v659 to i64
  %v661 = call i64 @llvm.fshl.i64(i64 %v658, i64 %v658, i64 7)
  %v662 = mul i64 %v661, 6364136223846793005
  %v663 = xor i64 %v662, %v660
  %v664 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 13), align 1
  %v665 = sext i1 %v664 to i64
  %v666 = call i64 @llvm.fshl.i64(i64 %v663, i64 %v663, i64 7)
  %v667 = mul i64 %v666, 6364136223846793005
  %v668 = xor i64 %v667, %v665
  %v669 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 14), align 1
  %v670 = sext i1 %v669 to i64
  %v671 = call i64 @llvm.fshl.i64(i64 %v668, i64 %v668, i64 7)
  %v672 = mul i64 %v671, 6364136223846793005
  %v673 = xor i64 %v672, %v670
  %v674 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 15), align 1
  %v675 = sext i1 %v674 to i64
  %v676 = call i64 @llvm.fshl.i64(i64 %v673, i64 %v673, i64 7)
  %v677 = mul i64 %v676, 6364136223846793005
  %v678 = xor i64 %v677, %v675
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v678)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i32> @llvm.bitreverse.v2i32(<2 x i32>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i32> @llvm.fptosi.sat.v2i32.v2f64(<2 x double>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.bitreverse.v2i64(<2 x i64>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <32 x i8> @llvm.fshl.v32i8(<32 x i8>, <32 x i8>, <32 x i8>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x float> @llvm.fma.v4f32(<4 x float>, <4 x float>, <4 x float>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i64> @llvm.bswap.v4i64(<4 x i64>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.ceil.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.copysign.f32(float, float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bswap.i16(i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.vector.reduce.umin.v8i16(<8 x i16>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.or.v2i32(<2 x i32>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.or.v4i32(<4 x i32>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i33 @llvm.smax.i33(i33, i33) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i5 @llvm.smin.i5(i5, i5) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.vector.reduce.umin.v4i64(<4 x i64>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i7 @llvm.umax.i7(i7, i7) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i7 @llvm.umin.i7(i7, i7) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #2

; uselistorder directives
uselistorder ptr @printf, { 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.copysign.f64, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { noinline }
attributes #1 = { alwaysinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
