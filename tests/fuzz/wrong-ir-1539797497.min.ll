; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-19/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-19/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [8 x i64] [i64 9223372036854775807, i64 1048576, i64 -9223372036854775808, i64 34359738368, i64 9223372036854775807, i64 -9223372036854775808, i64 -3632130772436037265, i64 1]
@g1 = global [64 x i1] [i1 false, i1 false, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 true, i1 false, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 true, i1 true, i1 true, i1 true, i1 false, i1 false, i1 true, i1 true, i1 false, i1 true, i1 false, i1 true, i1 false, i1 true, i1 false, i1 false, i1 false, i1 false, i1 false, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 false, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 false, i1 false, i1 false, i1 true, i1 false, i1 false]
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: noinline
define i64 @f0(<16 x i8> %p0, <2 x double> %p1, float %p2, i32 %p3) #0 {
entry:
  %v1 = sext i32 %p3 to i64
  %v2 = and i64 %v1, 63
  %v3 = getelementptr inbounds i1, ptr @g1, i64 %v2
  store i1 true, ptr %v3, align 1
  %v4 = trunc i64 %v1 to i17
  %v5 = mul i17 %v4, %v4
  %v6 = trunc i32 %p3 to i16
  %v7 = sitofp i16 %v6 to double
  %v8 = fmul double %v7, %v7
  %v9 = and i64 %v1, 63
  %v10 = getelementptr inbounds i1, ptr @g1, i64 %v9
  %v11 = trunc i17 %v4 to i1
  store i1 %v11, ptr %v10, align 1
  %v12 = sext i1 %v11 to i16
  %v13 = insertelement <8 x i16> poison, i16 %v12, i32 0
  %v14 = shufflevector <8 x i16> %v13, <8 x i16> poison, <8 x i32> zeroinitializer
  %v15 = add <8 x i16> %v14, <i16 3, i16 3, i16 -1, i16 -32768, i16 -31921, i16 -32768, i16 -32768, i16 -1>
  %v16 = add <8 x i16> %v15, %v15
  %v17 = trunc i64 -9223372036854775808 to i8
  %v18 = and i64 %v1, 63
  %v19 = getelementptr inbounds i1, ptr @g1, i64 %v18
  store i1 %v11, ptr %v19, align 1
  %v20 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %v1, i64 %v1)
  %v21 = extractvalue { i64, i1 } %v20, 0
  %v22 = extractvalue { i64, i1 } %v20, 1
  %v23 = and i64 %v1, 7
  %v24 = getelementptr inbounds i64, ptr @g0, i64 %v23
  %v25 = load i64, ptr %v24, align 8
  %v26 = zext i17 %v5 to i64
  %v27 = insertelement <2 x i64> poison, i64 %v26, i32 0
  %v28 = shufflevector <2 x i64> %v27, <2 x i64> poison, <2 x i32> zeroinitializer
  %v29 = add <2 x i64> %v28, splat (i64 -1)
  %v30 = and <2 x i64> %v29, splat (i64 63)
  %v31 = lshr <2 x i64> %v29, %v30
  store i1 %v11, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 45), align 1
  %v32 = sext i1 %v11 to i32
  %v33 = sub i64 %v25, %v25
  %v34 = xor i1 %v22, %v11
  %v35 = or i32 %v32, 1
  %v36 = lshr i32 %v32, 1
  %v37 = srem i32 %v36, %v35
  %v38 = trunc i64 %v33 to i16
  %v39 = insertelement <16 x i16> poison, i16 %v38, i32 0
  %v40 = shufflevector <16 x i16> %v39, <16 x i16> poison, <16 x i32> zeroinitializer
  %v41 = add <16 x i16> %v40, <i16 1, i16 4096, i16 -1, i16 -32768, i16 2, i16 -32768, i16 -32768, i16 16, i16 -17905, i16 16126, i16 -32768, i16 12607, i16 -32768, i16 3, i16 3, i16 -7095>
  %v42 = sub <16 x i16> <i16 9237, i16 32767, i16 32767, i16 1024, i16 32767, i16 596, i16 32767, i16 -13533, i16 1, i16 -1, i16 32767, i16 -1, i16 -1, i16 32767, i16 32767, i16 512>, %v41
  %v43 = and i64 %v26, 15
  switch i64 %v43, label %b45 [
    i64 3, label %b46
    i64 4, label %b47
  ]

b46:                                              ; preds = %entry
  %v48 = trunc <4 x i32> zeroinitializer to <4 x i16>
  br label %b44

b47:                                              ; preds = %entry
  %v49 = add <16 x i16> %v42, %v41
  br label %b44

b45:                                              ; preds = %entry
  %v50 = zext i8 %v17 to i32
  %v51 = insertelement <3 x i32> poison, i32 %v50, i32 0
  %v52 = shufflevector <3 x i32> %v51, <3 x i32> poison, <3 x i32> zeroinitializer
  %v53 = add <3 x i32> %v52, <i32 -1, i32 3, i32 -81304145>
  %v54 = icmp ugt <3 x i32> %v53, %v53
  %v55 = select <3 x i1> %v54, <3 x i32> %v53, <3 x i32> <i32 2005513701, i32 16, i32 -1623767756>
  br label %b44

b44:                                              ; preds = %b45, %b47, %b46
  %v56 = phi <4 x i16> [ %v48, %b46 ], [ <i16 -1, i16 -1, i16 -1, i16 -25693>, %b47 ], [ zeroinitializer, %b45 ]
  %v57 = phi <4 x i16> [ %v48, %b46 ], [ zeroinitializer, %b47 ], [ zeroinitializer, %b45 ]
  %v58 = phi <4 x i16> [ %v48, %b46 ], [ zeroinitializer, %b47 ], [ <i16 32767, i16 2, i16 32767, i16 3>, %b45 ]
  br i1 %v34, label %b59, label %b60

b59:                                              ; preds = %b44
  %v62 = add i32 %v32, %p3
  %v63 = and i64 %v26, 15
  switch i64 %v63, label %b65 [
    i64 6, label %b66
    i64 4, label %b66
    i64 15, label %b66
    i64 9, label %b66
    i64 11, label %b66
  ]

b66:                                              ; preds = %b59, %b59, %b59, %b59, %b59
  store i64 %v21, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 5), align 8
  %v67 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 4), align 8
  %v68 = trunc i64 %v26 to i16
  %v69 = sitofp i16 %v68 to float
  %v70 = insertelement <8 x float> poison, float %v69, i32 0
  %v71 = shufflevector <8 x float> %v70, <8 x float> poison, <8 x i32> zeroinitializer
  %v72 = fadd <8 x float> %v71, zeroinitializer
  %v73 = fneg <8 x float> %v72
  br label %b64

b65:                                              ; preds = %b59
  %v74 = fcmp one double %v7, %v8
  %v75 = sext i1 %v11 to i32
  %v76 = insertelement <2 x i32> poison, i32 %v75, i32 0
  %v77 = shufflevector <2 x i32> %v76, <2 x i32> poison, <2 x i32> zeroinitializer
  %v78 = add <2 x i32> %v77, <i32 2147483647, i32 4194304>
  %v79 = add <2 x i32> zeroinitializer, %v78
  %v80 = icmp uge i32 %p3, %v75
  %v81 = select i1 %v80, i32 -1, i32 %v37
  br label %b64

b64:                                              ; preds = %b65, %b66
  %v82 = phi <8 x float> [ %v73, %b66 ], [ <float -1.500000e+00, float -7.250000e+00, float -1.500000e+00, float 0.000000e+00, float 3.000000e+00, float -0.000000e+00, float 1.024000e+03, float -0.000000e+00>, %b65 ]
  %v83 = phi i64 [ %v67, %b66 ], [ %v26, %b65 ]
  %v84 = and i32 %v62, 31
  %v85 = lshr i32 %v62, %v84
  br i1 false, label %b86, label %b88

b86:                                              ; preds = %b64
  %v89 = mul <16 x i8> <i8 -128, i8 -103, i8 127, i8 1, i8 -1, i8 16, i8 -1, i8 127, i8 127, i8 2, i8 -128, i8 127, i8 -128, i8 -1, i8 3, i8 127>, %p0
  %v92 = and i64 %v25, 7
  %v93 = or i64 %v92, 1
  %v94 = mul i64 %v93, 1
  br label %b90

b90:                                              ; preds = %b102, %b86
  %i95 = phi i64 [ 0, %b86 ], [ %v130, %b102 ]
  %c96 = phi <16 x i16> [ %v42, %b86 ], [ %c96, %b102 ]
  %c97 = phi <16 x i8> [ %p0, %b86 ], [ %v89, %b102 ]
  %c98 = phi double [ %v8, %b86 ], [ %c98, %b102 ]
  %c99 = phi float [ %p2, %b86 ], [ %v122, %b102 ]
  br i1 %v22, label %b100, label %b101

b100:                                             ; preds = %b90
  %v103 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 7), align 8
  %v104 = trunc i16 %v6 to i8
  %v105 = insertelement <8 x i8> poison, i8 %v104, i32 0
  %v106 = shufflevector <8 x i8> %v105, <8 x i8> poison, <8 x i32> zeroinitializer
  %v107 = add <8 x i8> %v106, <i8 127, i8 2, i8 8, i8 -128, i8 127, i8 127, i8 1, i8 -128>
  %v108 = add <8 x i8> %v107, %v107
  %v109 = trunc i64 %i95 to i24
  %v110 = sub i24 %v109, %v109
  %v111 = insertelement <8 x float> %v82, float %p2, i32 2
  br label %b102

b101:                                             ; preds = %b90
  %v112 = trunc i64 %v33 to i63
  %v113 = add i63 %v112, %v112
  br label %b102

b102:                                             ; preds = %b101, %b100
  %v114 = phi i64 [ %i95, %b100 ], [ %v33, %b101 ]
  %v115 = trunc i32 %v85 to i16
  %v116 = trunc i16 %v12 to i8
  %v117 = insertelement <32 x i8> poison, i8 %v116, i32 0
  %v118 = shufflevector <32 x i8> %v117, <32 x i8> poison, <32 x i32> zeroinitializer
  %v119 = add <32 x i8> %v118, <i8 -1, i8 -1, i8 4, i8 -128, i8 16, i8 -71, i8 127, i8 8, i8 4, i8 3, i8 0, i8 127, i8 -1, i8 127, i8 127, i8 127, i8 2, i8 4, i8 60, i8 -1, i8 3, i8 3, i8 -128, i8 4, i8 -63, i8 1, i8 -128, i8 -1, i8 -128, i8 127, i8 127, i8 -1>
  %v120 = extractelement <32 x i8> %v119, i32 6
  %v121 = fcmp oge float 0.000000e+00, %c99
  %v122 = fadd float 1.024000e+03, 1.000000e+06
  %v123 = zext i1 %v11 to i5
  %v124 = icmp uge i5 -3, %v123
  %v125 = trunc i64 %v33 to i32
  %v126 = insertelement <8 x i32> poison, i32 %v125, i32 0
  %v127 = shufflevector <8 x i32> %v126, <8 x i32> poison, <8 x i32> zeroinitializer
  %v128 = add <8 x i32> %v127, <i32 0, i32 -1, i32 65536, i32 -1, i32 -1, i32 -1, i32 -2147483648, i32 1889479886>
  %v129 = select i1 %v124, <8 x i32> %v128, <8 x i32> zeroinitializer
  %v130 = add i64 %i95, 1
  %v131 = icmp ne i64 %v130, %v94
  br i1 %v131, label %b90, label %b91

b91:                                              ; preds = %b102
  %v132 = phi <16 x i8> [ %p0, %b102 ]
  %v133 = phi <8 x i32> [ %v128, %b102 ]
  %v134 = phi <16 x i16> [ %v41, %b102 ]
  br label %b88

b88:                                              ; preds = %b91, %b64
  %v135 = phi <16 x i8> [ %p0, %b64 ], [ %p0, %b91 ]
  %v136 = phi <8 x i32> [ <i32 -1, i32 2, i32 -1044255464, i32 -577701683, i32 -1517309428, i32 2147483647, i32 0, i32 2147483647>, %b64 ], [ %v133, %b91 ]
  %v137 = phi <8 x i32> [ zeroinitializer, %b64 ], [ %v133, %b91 ]
  %v138 = and i64 %v25, 7
  %v139 = getelementptr inbounds i64, ptr @g0, i64 %v138
  %v140 = load i64, ptr %v139, align 8
  br label %b61

b60:                                              ; preds = %b44
  %v141 = trunc i64 %v21 to i16
  %v142 = uitofp i16 %v141 to double
  %v143 = and i64 %v26, 7
  %v144 = getelementptr inbounds i64, ptr @g0, i64 %v143
  store i64 %v25, ptr %v144, align 8
  %v145 = zext i16 %v38 to i128
  %v146 = mul i128 4622372491678977387, %v145
  br label %b61

b61:                                              ; preds = %b60, %b88
  %v147 = phi i32 [ %v37, %b88 ], [ %v32, %b60 ]
  %v148 = phi <8 x float> [ %v82, %b88 ], [ <float -1.500000e+00, float -0.000000e+00, float 5.000000e-01, float -7.250000e+00, float 5.000000e-01, float -1.500000e+00, float 1.000000e+00, float 1.000000e+06>, %b60 ]
  %v149 = and i64 %v26, 7
  %v150 = getelementptr inbounds i64, ptr @g0, i64 %v149
  %v151 = load i64, ptr %v150, align 8
  %v152 = zext i32 %v37 to i64
  %v153 = insertelement <4 x i64> poison, i64 %v152, i32 0
  %v154 = shufflevector <4 x i64> %v153, <4 x i64> poison, <4 x i32> zeroinitializer
  %v155 = add <4 x i64> %v154, <i64 -2749956828433875788, i64 -1, i64 1073741824, i64 3>
  %v156 = icmp ne <4 x i64> <i64 -1, i64 1, i64 4160727025402668808, i64 -9223372036854775808>, %v155
  ret i64 %v21
}

; Function Attrs: alwaysinline
define i64 @f1() #1 {
entry:
  br label %b157

b157:                                             ; preds = %b157, %entry
  %i159 = phi i64 [ 0, %entry ], [ %v177, %b157 ]
  %c160 = phi <3 x float> [ zeroinitializer, %entry ], [ %c160, %b157 ]
  %v161 = trunc i64 %i159 to i16
  %v162 = uitofp i16 %v161 to float
  %v163 = fsub float %v162, %v162
  %v164 = zext i16 %v161 to i32
  %v165 = icmp slt i32 %v164, %v164
  %v166 = zext i1 %v165 to i16
  %v167 = insertelement <4 x i16> poison, i16 %v166, i32 0
  %v168 = shufflevector <4 x i16> %v167, <4 x i16> poison, <4 x i32> zeroinitializer
  %v169 = add <4 x i16> %v168, <i16 32767, i16 -32768, i16 -32768, i16 -32768>
  %v170 = extractelement <4 x i16> %v169, i32 3
  %v171 = insertelement <16 x i16> poison, i16 %v166, i32 0
  %v172 = shufflevector <16 x i16> %v171, <16 x i16> poison, <16 x i32> zeroinitializer
  %v173 = add <16 x i16> %v172, <i16 -1, i16 1, i16 32767, i16 3, i16 2, i16 32767, i16 32767, i16 0, i16 32767, i16 -1, i16 -19740, i16 32767, i16 16384, i16 0, i16 7776, i16 -32768>
  %v174 = sub <16 x i16> %v173, %v173
  %v175 = and i64 %i159, 63
  %v176 = getelementptr inbounds i1, ptr @g1, i64 %v175
  store i1 %v165, ptr %v176, align 1
  %v177 = add i64 %i159, 2
  %v178 = icmp ult i64 %v177, 60
  br i1 %v178, label %b157, label %b158

b158:                                             ; preds = %b157
  %v179 = phi i64 [ %i159, %b157 ]
  %v180 = phi i1 [ %v165, %b157 ]
  br i1 %v180, label %b181, label %b183

b181:                                             ; preds = %b158
  %v184 = trunc i64 %v179 to i8
  %v185 = and i8 %v184, 15
  switch i8 %v185, label %b187 [
    i8 13, label %b188
    i8 3, label %b189
    i8 11, label %b188
    i8 10, label %b189
    i8 14, label %b188
  ]

b188:                                             ; preds = %b181, %b181, %b181
  %v190 = and i64 %v179, 63
  %v191 = shl i64 %v179, %v190
  br label %b186

b189:                                             ; preds = %b181, %b181
  %v192 = mul i8 %v184, %v184
  %v193 = zext i8 %v192 to i16
  %v194 = and i16 -1, %v193
  %v195 = trunc i64 %v179 to i32
  %v196 = icmp sle i32 %v195, %v195
  %v197 = select i1 %v196, i64 %v179, i64 %v179
  br label %b186

b187:                                             ; preds = %b181
  %v198 = insertelement <8 x i8> poison, i8 %v184, i32 0
  %v199 = shufflevector <8 x i8> %v198, <8 x i8> poison, <8 x i32> zeroinitializer
  %v200 = add <8 x i8> %v199, <i8 1, i8 3, i8 0, i8 -99, i8 1, i8 -1, i8 127, i8 -1>
  %v201 = add <8 x i8> %v200, %v200
  %v202 = and i64 %v179, 7
  %v203 = getelementptr inbounds i64, ptr @g0, i64 %v202
  %v204 = load i64, ptr %v203, align 8
  %v205 = zext i1 %v180 to i32
  %v206 = sub i32 %v205, %v205
  br label %b186

b186:                                             ; preds = %b187, %b189, %b188
  %v207 = phi i64 [ %v179, %b188 ], [ %v179, %b189 ], [ %v179, %b187 ]
  %v208 = phi i64 [ -9223372036854775808, %b188 ], [ %v197, %b189 ], [ %v179, %b187 ]
  %v209 = phi i64 [ %v179, %b188 ], [ %v197, %b189 ], [ 4398046511104, %b187 ]
  br label %b183

b183:                                             ; preds = %b186, %b158
  %v210 = phi i64 [ %v179, %b158 ], [ %v209, %b186 ]
  %v211 = trunc i64 %v179 to i8
  %v212 = sext i8 %v211 to i16
  %v213 = uitofp i16 %v212 to float
  %v214 = call i64 @llvm.umin.i64(i64 %v210, i64 %v210)
  %v215 = call i64 @llvm.abs.i64(i64 %v214, i1 false)
  %v216 = zext i1 %v180 to i16
  %v217 = sitofp i16 %v216 to double
  %v218 = fadd double %v217, %v217
  %v219 = icmp ne i64 %v214, %v210
  %v220 = select i1 %v219, i64 %v179, i64 %v179
  %v221 = and i64 %v179, 63
  %v222 = getelementptr inbounds i1, ptr @g1, i64 %v221
  %v223 = load i1, ptr %v222, align 1
  %v224 = mul i16 %v212, %v212
  %v225 = sext i1 %v223 to i32
  %v226 = insertelement <3 x i32> poison, i32 %v225, i32 0
  %v227 = shufflevector <3 x i32> %v226, <3 x i32> poison, <3 x i32> zeroinitializer
  %v228 = add <3 x i32> %v227, zeroinitializer
  %v229 = sext <3 x i32> %v228 to <3 x i64>
  %v230 = icmp eq i32 %v225, %v225
  %v231 = sext i1 %v230 to i16
  %v232 = uitofp i16 %v231 to float
  %v233 = insertelement <2 x float> poison, float %v232, i32 0
  %v234 = shufflevector <2 x float> %v233, <2 x float> poison, <2 x i32> zeroinitializer
  %v235 = fadd <2 x float> %v234, <float -0.000000e+00, float 0.000000e+00>
  %v236 = call <2 x i32> @llvm.fptosi.sat.v2i32.v2f32(<2 x float> %v235)
  %v237 = sitofp <2 x i32> %v236 to <2 x float>
  ret i64 %v215
}

define i32 @main() {
entry:
  %v238 = call i64 @f0(<16 x i8> <i8 15, i8 1, i8 127, i8 -66, i8 -128, i8 -128, i8 -128, i8 127, i8 -91, i8 3, i8 2, i8 34, i8 127, i8 3, i8 127, i8 -128>, <2 x double> zeroinitializer, float -7.250000e+00, i32 3)
  %v239 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v240 = mul i64 %v239, 6364136223846793005
  %v241 = xor i64 %v240, %v238
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v241)
  %v242 = call i64 @f1()
  %v243 = call i64 @llvm.fshl.i64(i64 %v241, i64 %v241, i64 7)
  %v244 = mul i64 %v243, 6364136223846793005
  %v245 = xor i64 %v244, %v242
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v245)
  %v246 = call i64 @f1()
  %v247 = call i64 @llvm.fshl.i64(i64 %v245, i64 %v245, i64 7)
  %v248 = mul i64 %v247, 6364136223846793005
  %v249 = xor i64 %v248, %v246
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v249)
  %v250 = load i64, ptr @g0, align 8
  %v251 = call i64 @llvm.fshl.i64(i64 %v249, i64 %v249, i64 7)
  %v252 = mul i64 %v251, 6364136223846793005
  %v253 = xor i64 %v252, %v250
  %v254 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 1), align 8
  %v255 = call i64 @llvm.fshl.i64(i64 %v253, i64 %v253, i64 7)
  %v256 = mul i64 %v255, 6364136223846793005
  %v257 = xor i64 %v256, %v254
  %v258 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 2), align 8
  %v259 = call i64 @llvm.fshl.i64(i64 %v257, i64 %v257, i64 7)
  %v260 = mul i64 %v259, 6364136223846793005
  %v261 = xor i64 %v260, %v258
  %v262 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 3), align 8
  %v263 = call i64 @llvm.fshl.i64(i64 %v261, i64 %v261, i64 7)
  %v264 = mul i64 %v263, 6364136223846793005
  %v265 = xor i64 %v264, %v262
  %v266 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 4), align 8
  %v267 = call i64 @llvm.fshl.i64(i64 %v265, i64 %v265, i64 7)
  %v268 = mul i64 %v267, 6364136223846793005
  %v269 = xor i64 %v268, %v266
  %v270 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 5), align 8
  %v271 = call i64 @llvm.fshl.i64(i64 %v269, i64 %v269, i64 7)
  %v272 = mul i64 %v271, 6364136223846793005
  %v273 = xor i64 %v272, %v270
  %v274 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 6), align 8
  %v275 = call i64 @llvm.fshl.i64(i64 %v273, i64 %v273, i64 7)
  %v276 = mul i64 %v275, 6364136223846793005
  %v277 = xor i64 %v276, %v274
  %v278 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 7), align 8
  %v279 = call i64 @llvm.fshl.i64(i64 %v277, i64 %v277, i64 7)
  %v280 = mul i64 %v279, 6364136223846793005
  %v281 = xor i64 %v280, %v278
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v281)
  %v282 = load i1, ptr @g1, align 1
  %v283 = sext i1 %v282 to i64
  %v284 = call i64 @llvm.fshl.i64(i64 %v281, i64 %v281, i64 7)
  %v285 = mul i64 %v284, 6364136223846793005
  %v286 = xor i64 %v285, %v283
  %v287 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 1), align 1
  %v288 = sext i1 %v287 to i64
  %v289 = call i64 @llvm.fshl.i64(i64 %v286, i64 %v286, i64 7)
  %v290 = mul i64 %v289, 6364136223846793005
  %v291 = xor i64 %v290, %v288
  %v292 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 2), align 1
  %v293 = sext i1 %v292 to i64
  %v294 = call i64 @llvm.fshl.i64(i64 %v291, i64 %v291, i64 7)
  %v295 = mul i64 %v294, 6364136223846793005
  %v296 = xor i64 %v295, %v293
  %v297 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 3), align 1
  %v298 = sext i1 %v297 to i64
  %v299 = call i64 @llvm.fshl.i64(i64 %v296, i64 %v296, i64 7)
  %v300 = mul i64 %v299, 6364136223846793005
  %v301 = xor i64 %v300, %v298
  %v302 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 4), align 1
  %v303 = sext i1 %v302 to i64
  %v304 = call i64 @llvm.fshl.i64(i64 %v301, i64 %v301, i64 7)
  %v305 = mul i64 %v304, 6364136223846793005
  %v306 = xor i64 %v305, %v303
  %v307 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 5), align 1
  %v308 = sext i1 %v307 to i64
  %v309 = call i64 @llvm.fshl.i64(i64 %v306, i64 %v306, i64 7)
  %v310 = mul i64 %v309, 6364136223846793005
  %v311 = xor i64 %v310, %v308
  %v312 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 6), align 1
  %v313 = sext i1 %v312 to i64
  %v314 = call i64 @llvm.fshl.i64(i64 %v311, i64 %v311, i64 7)
  %v315 = mul i64 %v314, 6364136223846793005
  %v316 = xor i64 %v315, %v313
  %v317 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 7), align 1
  %v318 = sext i1 %v317 to i64
  %v319 = call i64 @llvm.fshl.i64(i64 %v316, i64 %v316, i64 7)
  %v320 = mul i64 %v319, 6364136223846793005
  %v321 = xor i64 %v320, %v318
  %v322 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 8), align 1
  %v323 = sext i1 %v322 to i64
  %v324 = call i64 @llvm.fshl.i64(i64 %v321, i64 %v321, i64 7)
  %v325 = mul i64 %v324, 6364136223846793005
  %v326 = xor i64 %v325, %v323
  %v327 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 9), align 1
  %v328 = sext i1 %v327 to i64
  %v329 = call i64 @llvm.fshl.i64(i64 %v326, i64 %v326, i64 7)
  %v330 = mul i64 %v329, 6364136223846793005
  %v331 = xor i64 %v330, %v328
  %v332 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 10), align 1
  %v333 = sext i1 %v332 to i64
  %v334 = call i64 @llvm.fshl.i64(i64 %v331, i64 %v331, i64 7)
  %v335 = mul i64 %v334, 6364136223846793005
  %v336 = xor i64 %v335, %v333
  %v337 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 11), align 1
  %v338 = sext i1 %v337 to i64
  %v339 = call i64 @llvm.fshl.i64(i64 %v336, i64 %v336, i64 7)
  %v340 = mul i64 %v339, 6364136223846793005
  %v341 = xor i64 %v340, %v338
  %v342 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 12), align 1
  %v343 = sext i1 %v342 to i64
  %v344 = call i64 @llvm.fshl.i64(i64 %v341, i64 %v341, i64 7)
  %v345 = mul i64 %v344, 6364136223846793005
  %v346 = xor i64 %v345, %v343
  %v347 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 13), align 1
  %v348 = sext i1 %v347 to i64
  %v349 = call i64 @llvm.fshl.i64(i64 %v346, i64 %v346, i64 7)
  %v350 = mul i64 %v349, 6364136223846793005
  %v351 = xor i64 %v350, %v348
  %v352 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 14), align 1
  %v353 = sext i1 %v352 to i64
  %v354 = call i64 @llvm.fshl.i64(i64 %v351, i64 %v351, i64 7)
  %v355 = mul i64 %v354, 6364136223846793005
  %v356 = xor i64 %v355, %v353
  %v357 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 15), align 1
  %v358 = sext i1 %v357 to i64
  %v359 = call i64 @llvm.fshl.i64(i64 %v356, i64 %v356, i64 7)
  %v360 = mul i64 %v359, 6364136223846793005
  %v361 = xor i64 %v360, %v358
  %v362 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 16), align 1
  %v363 = sext i1 %v362 to i64
  %v364 = call i64 @llvm.fshl.i64(i64 %v361, i64 %v361, i64 7)
  %v365 = mul i64 %v364, 6364136223846793005
  %v366 = xor i64 %v365, %v363
  %v367 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 17), align 1
  %v368 = sext i1 %v367 to i64
  %v369 = call i64 @llvm.fshl.i64(i64 %v366, i64 %v366, i64 7)
  %v370 = mul i64 %v369, 6364136223846793005
  %v371 = xor i64 %v370, %v368
  %v372 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 18), align 1
  %v373 = sext i1 %v372 to i64
  %v374 = call i64 @llvm.fshl.i64(i64 %v371, i64 %v371, i64 7)
  %v375 = mul i64 %v374, 6364136223846793005
  %v376 = xor i64 %v375, %v373
  %v377 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 19), align 1
  %v378 = sext i1 %v377 to i64
  %v379 = call i64 @llvm.fshl.i64(i64 %v376, i64 %v376, i64 7)
  %v380 = mul i64 %v379, 6364136223846793005
  %v381 = xor i64 %v380, %v378
  %v382 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 20), align 1
  %v383 = sext i1 %v382 to i64
  %v384 = call i64 @llvm.fshl.i64(i64 %v381, i64 %v381, i64 7)
  %v385 = mul i64 %v384, 6364136223846793005
  %v386 = xor i64 %v385, %v383
  %v387 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 21), align 1
  %v388 = sext i1 %v387 to i64
  %v389 = call i64 @llvm.fshl.i64(i64 %v386, i64 %v386, i64 7)
  %v390 = mul i64 %v389, 6364136223846793005
  %v391 = xor i64 %v390, %v388
  %v392 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 22), align 1
  %v393 = sext i1 %v392 to i64
  %v394 = call i64 @llvm.fshl.i64(i64 %v391, i64 %v391, i64 7)
  %v395 = mul i64 %v394, 6364136223846793005
  %v396 = xor i64 %v395, %v393
  %v397 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 23), align 1
  %v398 = sext i1 %v397 to i64
  %v399 = call i64 @llvm.fshl.i64(i64 %v396, i64 %v396, i64 7)
  %v400 = mul i64 %v399, 6364136223846793005
  %v401 = xor i64 %v400, %v398
  %v402 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 24), align 1
  %v403 = sext i1 %v402 to i64
  %v404 = call i64 @llvm.fshl.i64(i64 %v401, i64 %v401, i64 7)
  %v405 = mul i64 %v404, 6364136223846793005
  %v406 = xor i64 %v405, %v403
  %v407 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 25), align 1
  %v408 = sext i1 %v407 to i64
  %v409 = call i64 @llvm.fshl.i64(i64 %v406, i64 %v406, i64 7)
  %v410 = mul i64 %v409, 6364136223846793005
  %v411 = xor i64 %v410, %v408
  %v412 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 26), align 1
  %v413 = sext i1 %v412 to i64
  %v414 = call i64 @llvm.fshl.i64(i64 %v411, i64 %v411, i64 7)
  %v415 = mul i64 %v414, 6364136223846793005
  %v416 = xor i64 %v415, %v413
  %v417 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 27), align 1
  %v418 = sext i1 %v417 to i64
  %v419 = call i64 @llvm.fshl.i64(i64 %v416, i64 %v416, i64 7)
  %v420 = mul i64 %v419, 6364136223846793005
  %v421 = xor i64 %v420, %v418
  %v422 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 28), align 1
  %v423 = sext i1 %v422 to i64
  %v424 = call i64 @llvm.fshl.i64(i64 %v421, i64 %v421, i64 7)
  %v425 = mul i64 %v424, 6364136223846793005
  %v426 = xor i64 %v425, %v423
  %v427 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 29), align 1
  %v428 = sext i1 %v427 to i64
  %v429 = call i64 @llvm.fshl.i64(i64 %v426, i64 %v426, i64 7)
  %v430 = mul i64 %v429, 6364136223846793005
  %v431 = xor i64 %v430, %v428
  %v432 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 30), align 1
  %v433 = sext i1 %v432 to i64
  %v434 = call i64 @llvm.fshl.i64(i64 %v431, i64 %v431, i64 7)
  %v435 = mul i64 %v434, 6364136223846793005
  %v436 = xor i64 %v435, %v433
  %v437 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 31), align 1
  %v438 = sext i1 %v437 to i64
  %v439 = call i64 @llvm.fshl.i64(i64 %v436, i64 %v436, i64 7)
  %v440 = mul i64 %v439, 6364136223846793005
  %v441 = xor i64 %v440, %v438
  %v442 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 32), align 1
  %v443 = sext i1 %v442 to i64
  %v444 = call i64 @llvm.fshl.i64(i64 %v441, i64 %v441, i64 7)
  %v445 = mul i64 %v444, 6364136223846793005
  %v446 = xor i64 %v445, %v443
  %v447 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 33), align 1
  %v448 = sext i1 %v447 to i64
  %v449 = call i64 @llvm.fshl.i64(i64 %v446, i64 %v446, i64 7)
  %v450 = mul i64 %v449, 6364136223846793005
  %v451 = xor i64 %v450, %v448
  %v452 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 34), align 1
  %v453 = sext i1 %v452 to i64
  %v454 = call i64 @llvm.fshl.i64(i64 %v451, i64 %v451, i64 7)
  %v455 = mul i64 %v454, 6364136223846793005
  %v456 = xor i64 %v455, %v453
  %v457 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 35), align 1
  %v458 = sext i1 %v457 to i64
  %v459 = call i64 @llvm.fshl.i64(i64 %v456, i64 %v456, i64 7)
  %v460 = mul i64 %v459, 6364136223846793005
  %v461 = xor i64 %v460, %v458
  %v462 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 36), align 1
  %v463 = sext i1 %v462 to i64
  %v464 = call i64 @llvm.fshl.i64(i64 %v461, i64 %v461, i64 7)
  %v465 = mul i64 %v464, 6364136223846793005
  %v466 = xor i64 %v465, %v463
  %v467 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 37), align 1
  %v468 = sext i1 %v467 to i64
  %v469 = call i64 @llvm.fshl.i64(i64 %v466, i64 %v466, i64 7)
  %v470 = mul i64 %v469, 6364136223846793005
  %v471 = xor i64 %v470, %v468
  %v472 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 38), align 1
  %v473 = sext i1 %v472 to i64
  %v474 = call i64 @llvm.fshl.i64(i64 %v471, i64 %v471, i64 7)
  %v475 = mul i64 %v474, 6364136223846793005
  %v476 = xor i64 %v475, %v473
  %v477 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 39), align 1
  %v478 = sext i1 %v477 to i64
  %v479 = call i64 @llvm.fshl.i64(i64 %v476, i64 %v476, i64 7)
  %v480 = mul i64 %v479, 6364136223846793005
  %v481 = xor i64 %v480, %v478
  %v482 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 40), align 1
  %v483 = sext i1 %v482 to i64
  %v484 = call i64 @llvm.fshl.i64(i64 %v481, i64 %v481, i64 7)
  %v485 = mul i64 %v484, 6364136223846793005
  %v486 = xor i64 %v485, %v483
  %v487 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 41), align 1
  %v488 = sext i1 %v487 to i64
  %v489 = call i64 @llvm.fshl.i64(i64 %v486, i64 %v486, i64 7)
  %v490 = mul i64 %v489, 6364136223846793005
  %v491 = xor i64 %v490, %v488
  %v492 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 42), align 1
  %v493 = sext i1 %v492 to i64
  %v494 = call i64 @llvm.fshl.i64(i64 %v491, i64 %v491, i64 7)
  %v495 = mul i64 %v494, 6364136223846793005
  %v496 = xor i64 %v495, %v493
  %v497 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 43), align 1
  %v498 = sext i1 %v497 to i64
  %v499 = call i64 @llvm.fshl.i64(i64 %v496, i64 %v496, i64 7)
  %v500 = mul i64 %v499, 6364136223846793005
  %v501 = xor i64 %v500, %v498
  %v502 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 44), align 1
  %v503 = sext i1 %v502 to i64
  %v504 = call i64 @llvm.fshl.i64(i64 %v501, i64 %v501, i64 7)
  %v505 = mul i64 %v504, 6364136223846793005
  %v506 = xor i64 %v505, %v503
  %v507 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 45), align 1
  %v508 = sext i1 %v507 to i64
  %v509 = call i64 @llvm.fshl.i64(i64 %v506, i64 %v506, i64 7)
  %v510 = mul i64 %v509, 6364136223846793005
  %v511 = xor i64 %v510, %v508
  %v512 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 46), align 1
  %v513 = sext i1 %v512 to i64
  %v514 = call i64 @llvm.fshl.i64(i64 %v511, i64 %v511, i64 7)
  %v515 = mul i64 %v514, 6364136223846793005
  %v516 = xor i64 %v515, %v513
  %v517 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 47), align 1
  %v518 = sext i1 %v517 to i64
  %v519 = call i64 @llvm.fshl.i64(i64 %v516, i64 %v516, i64 7)
  %v520 = mul i64 %v519, 6364136223846793005
  %v521 = xor i64 %v520, %v518
  %v522 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 48), align 1
  %v523 = sext i1 %v522 to i64
  %v524 = call i64 @llvm.fshl.i64(i64 %v521, i64 %v521, i64 7)
  %v525 = mul i64 %v524, 6364136223846793005
  %v526 = xor i64 %v525, %v523
  %v527 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 49), align 1
  %v528 = sext i1 %v527 to i64
  %v529 = call i64 @llvm.fshl.i64(i64 %v526, i64 %v526, i64 7)
  %v530 = mul i64 %v529, 6364136223846793005
  %v531 = xor i64 %v530, %v528
  %v532 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 50), align 1
  %v533 = sext i1 %v532 to i64
  %v534 = call i64 @llvm.fshl.i64(i64 %v531, i64 %v531, i64 7)
  %v535 = mul i64 %v534, 6364136223846793005
  %v536 = xor i64 %v535, %v533
  %v537 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 51), align 1
  %v538 = sext i1 %v537 to i64
  %v539 = call i64 @llvm.fshl.i64(i64 %v536, i64 %v536, i64 7)
  %v540 = mul i64 %v539, 6364136223846793005
  %v541 = xor i64 %v540, %v538
  %v542 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 52), align 1
  %v543 = sext i1 %v542 to i64
  %v544 = call i64 @llvm.fshl.i64(i64 %v541, i64 %v541, i64 7)
  %v545 = mul i64 %v544, 6364136223846793005
  %v546 = xor i64 %v545, %v543
  %v547 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 53), align 1
  %v548 = sext i1 %v547 to i64
  %v549 = call i64 @llvm.fshl.i64(i64 %v546, i64 %v546, i64 7)
  %v550 = mul i64 %v549, 6364136223846793005
  %v551 = xor i64 %v550, %v548
  %v552 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 54), align 1
  %v553 = sext i1 %v552 to i64
  %v554 = call i64 @llvm.fshl.i64(i64 %v551, i64 %v551, i64 7)
  %v555 = mul i64 %v554, 6364136223846793005
  %v556 = xor i64 %v555, %v553
  %v557 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 55), align 1
  %v558 = sext i1 %v557 to i64
  %v559 = call i64 @llvm.fshl.i64(i64 %v556, i64 %v556, i64 7)
  %v560 = mul i64 %v559, 6364136223846793005
  %v561 = xor i64 %v560, %v558
  %v562 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 56), align 1
  %v563 = sext i1 %v562 to i64
  %v564 = call i64 @llvm.fshl.i64(i64 %v561, i64 %v561, i64 7)
  %v565 = mul i64 %v564, 6364136223846793005
  %v566 = xor i64 %v565, %v563
  %v567 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 57), align 1
  %v568 = sext i1 %v567 to i64
  %v569 = call i64 @llvm.fshl.i64(i64 %v566, i64 %v566, i64 7)
  %v570 = mul i64 %v569, 6364136223846793005
  %v571 = xor i64 %v570, %v568
  %v572 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 58), align 1
  %v573 = sext i1 %v572 to i64
  %v574 = call i64 @llvm.fshl.i64(i64 %v571, i64 %v571, i64 7)
  %v575 = mul i64 %v574, 6364136223846793005
  %v576 = xor i64 %v575, %v573
  %v577 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 59), align 1
  %v578 = sext i1 %v577 to i64
  %v579 = call i64 @llvm.fshl.i64(i64 %v576, i64 %v576, i64 7)
  %v580 = mul i64 %v579, 6364136223846793005
  %v581 = xor i64 %v580, %v578
  %v582 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 60), align 1
  %v583 = sext i1 %v582 to i64
  %v584 = call i64 @llvm.fshl.i64(i64 %v581, i64 %v581, i64 7)
  %v585 = mul i64 %v584, 6364136223846793005
  %v586 = xor i64 %v585, %v583
  %v587 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 61), align 1
  %v588 = sext i1 %v587 to i64
  %v589 = call i64 @llvm.fshl.i64(i64 %v586, i64 %v586, i64 7)
  %v590 = mul i64 %v589, 6364136223846793005
  %v591 = xor i64 %v590, %v588
  %v592 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 62), align 1
  %v593 = sext i1 %v592 to i64
  %v594 = call i64 @llvm.fshl.i64(i64 %v591, i64 %v591, i64 7)
  %v595 = mul i64 %v594, 6364136223846793005
  %v596 = xor i64 %v595, %v593
  %v597 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g1, i64 0, i64 63), align 1
  %v598 = sext i1 %v597 to i64
  %v599 = call i64 @llvm.fshl.i64(i64 %v596, i64 %v596, i64 7)
  %v600 = mul i64 %v599, 6364136223846793005
  %v601 = xor i64 %v600, %v598
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v601)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i32> @llvm.fptosi.sat.v2i32.v2f32(<2 x float>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64) #2

; uselistorder directives
uselistorder ptr @printf, { 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { noinline }
attributes #1 = { alwaysinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
