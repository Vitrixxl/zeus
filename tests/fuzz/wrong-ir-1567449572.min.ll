; ModuleID = 'llvm-link'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [4 x i32] [i32 2147483647, i32 0, i32 2147483647, i32 2147483647]
@g2 = global [64 x double] [double -1.500000e+00, double 1.000000e+00, double -7.250000e+00, double 0.000000e+00, double -1.500000e+00, double 3.000000e+00, double 1.000000e+00, double 1.000000e+00, double -0.000000e+00, double 1.024000e+03, double -7.250000e+00, double 5.000000e-01, double 1.000000e+00, double 1.000000e+06, double -7.250000e+00, double -1.500000e+00, double 3.000000e+00, double 1.024000e+03, double 5.000000e-01, double 1.000000e+06, double -0.000000e+00, double 1.000000e+00, double -1.500000e+00, double 1.000000e+06, double -0.000000e+00, double 0.000000e+00, double 1.024000e+03, double -7.250000e+00, double -0.000000e+00, double -1.500000e+00, double -0.000000e+00, double 1.024000e+03, double 0.000000e+00, double 0.000000e+00, double 1.024000e+03, double 1.000000e+06, double -0.000000e+00, double 5.000000e-01, double 1.024000e+03, double -0.000000e+00, double -0.000000e+00, double 1.000000e+06, double 1.024000e+03, double -7.250000e+00, double -1.500000e+00, double 1.024000e+03, double 3.000000e+00, double 1.000000e+06, double 1.000000e+06, double -1.500000e+00, double 0.000000e+00, double -0.000000e+00, double 0.000000e+00, double 1.000000e+00, double 0.000000e+00, double -0.000000e+00, double -7.250000e+00, double 1.000000e+00, double -7.250000e+00, double 5.000000e-01, double 1.000000e+00, double 1.000000e+00, double 1.000000e+06, double -0.000000e+00]
@g3 = global [8 x double] [double 1.000000e+06, double 1.000000e+00, double 1.024000e+03, double -7.250000e+00, double 3.000000e+00, double 3.000000e+00, double 5.000000e-01, double 1.000000e+00]
@g4 = global [16 x i128] [i128 -2494441276360130858, i128 1, i128 -1, i128 6994186864085119428, i128 3, i128 -1, i128 -1, i128 2, i128 -1, i128 9223372036854775807, i128 512, i128 -9223372036854775808, i128 -1, i128 16777216, i128 3, i128 144115188075855872]
@g5 = global [16 x i33] [i33 4294967295, i33 -4294967296, i33 -4294967296, i33 4294967295, i33 -4294967296, i33 3, i33 262144, i33 -3980081993, i33 -4294967296, i33 -4294967296, i33 2147483648, i33 -1, i33 0, i33 -4294967296, i33 -1, i33 2]
@fmt = constant [6 x i8] c"%llx\0A\00"
@g1 = global [4 x i32] [i32 2147483647, i32 -2147483648, i32 2147483647, i32 -2147483648]

; Function Attrs: alwaysinline
define double @f0() #0 {
entry:
  %v1 = fneg double 5.000000e-01
  br label %b2

b2:                                               ; preds = %b2, %entry
  %i4 = phi i32 [ 0, %entry ], [ %v10, %b2 ]
  %c5 = phi float [ -7.250000e+00, %entry ], [ %c5, %b2 ]
  %c6 = phi i32 [ 2, %entry ], [ %c6, %b2 ]
  %v7 = sext i32 %i4 to i64
  %v8 = and i64 %v7, 3
  %v9 = getelementptr inbounds i32, ptr @g0, i64 %v8
  store i32 %i4, ptr %v9, align 4
  %v10 = add i32 %i4, 1
  %v11 = icmp ult i32 %v10, 17
  br i1 %v11, label %b2, label %b3

b3:                                               ; preds = %b2
  %v12 = phi float [ %c5, %b2 ]
  %v13 = phi i64 [ %v7, %b2 ]
  %v14 = trunc i64 %v13 to i1
  br i1 %v14, label %b15, label %b16

b15:                                              ; preds = %b3
  %v18 = and i64 %v13, 63
  %v19 = shl i64 %v13, %v18
  %v20 = and i64 %v19, 63
  %v21 = getelementptr inbounds double, ptr @g2, i64 %v20
  %v22 = load double, ptr %v21, align 8
  br label %b17

b16:                                              ; preds = %b3
  %v23 = zext i1 %v14 to i8
  %v24 = and i8 %v23, 7
  %v25 = ashr i8 -1, %v24
  %v26 = and i64 %v13, 3
  %v27 = getelementptr inbounds i32, ptr @g1, i64 %v26
  %v28 = sext i8 %v25 to i32
  store i32 %v28, ptr %v27, align 4
  %v29 = sext i1 %v14 to i17
  %v30 = icmp ult i17 512, %v29
  %v31 = select i1 %v30, i17 %v29, i17 %v29
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g4, i64 1, i1 false)
  br i1 %v14, label %b32, label %b33

b32:                                              ; preds = %b16
  %v35 = mul i32 %v28, -1
  %v36 = and i32 %v28, 31
  %v37 = lshr i32 %v35, %v36
  %v38 = trunc i64 %v13 to i24
  %v39 = or i24 %v38, 1
  %v40 = udiv i24 %v38, %v39
  %v41 = and i64 %v13, 15
  %v42 = getelementptr inbounds i128, ptr @g4, i64 %v41
  %v43 = sext i24 %v40 to i128
  store i128 %v43, ptr %v42, align 16
  %v44 = icmp sge i32 %v28, %v35
  %v45 = select i1 %v44, i32 %v37, i32 -1
  br label %b34

b33:                                              ; preds = %b16
  %v46 = call i64 @llvm.fptosi.sat.i64.f64(double %v1)
  %v47 = icmp uge i32 %v28, %v28
  %v48 = fsub double %v1, %v1
  %v49 = and i64 %v13, 15
  %v50 = getelementptr inbounds i128, ptr @g4, i64 %v49
  %v51 = load i128, ptr %v50, align 16
  br label %b34

b34:                                              ; preds = %b33, %b32
  %v52 = phi i32 [ %v35, %b32 ], [ %v28, %b33 ]
  %v53 = phi i32 [ %v37, %b32 ], [ %v28, %b33 ]
  br label %b17

b17:                                              ; preds = %b34, %b15
  %v54 = phi i64 [ %v13, %b15 ], [ %v13, %b34 ]
  %v55 = fsub float %v12, %v12
  %v56 = zext i1 %v14 to i128
  store i128 %v56, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 12), align 16
  %v57 = trunc i128 %v56 to i32
  %v58 = add i32 %v57, %v57
  %v59 = and i64 %v13, 15
  %v60 = getelementptr inbounds i33, ptr @g5, i64 %v59
  %v61 = trunc i64 %v54 to i33
  store i33 %v61, ptr %v60, align 8
  %v62 = fneg double %v1
  br i1 %v14, label %b63, label %b64

b63:                                              ; preds = %b17
  %v66 = fadd float %v55, %v55
  %v67 = trunc i64 %v54 to i16
  %v68 = icmp sgt i16 %v67, %v67
  %v69 = and i33 %v61, 31
  %v70 = ashr i33 %v61, %v69
  %v71 = mul i16 %v67, %v67
  %v72 = call i32 @llvm.bitreverse.i32(i32 %v58)
  br label %b65

b64:                                              ; preds = %b17
  br i1 %v14, label %b73, label %b75

b73:                                              ; preds = %b64
  %v76 = fmul float %v12, %v55
  %v77 = fcmp uno double %v1, %v1
  %v78 = select i1 %v77, double 1.024000e+03, double %v1
  %v79 = call double @llvm.copysign.f64(double %v1, double %v78)
  br label %b75

b75:                                              ; preds = %b73, %b64
  %v80 = phi double [ %v1, %b64 ], [ 1.024000e+03, %b73 ]
  %v81 = mul i64 %v13, %v54
  br label %b65

b65:                                              ; preds = %b75, %b63
  %v82 = phi i1 [ %v14, %b63 ], [ %v14, %b75 ]
  %v83 = phi i32 [ %v72, %b63 ], [ 2, %b75 ]
  %v84 = phi i32 [ %v72, %b63 ], [ %v58, %b75 ]
  %v85 = and i64 %v13, 7
  %v86 = getelementptr inbounds double, ptr @g3, i64 %v85
  %v87 = load double, ptr %v86, align 8
  %v88 = and i64 %v54, 3
  %v89 = getelementptr inbounds i32, ptr @g0, i64 %v88
  store i32 %v84, ptr %v89, align 4
  %v90 = udiv i64 %v54, 65536
  %v91 = icmp ne i128 %v56, %v56
  %v92 = add i64 -1, -9223372036854775808
  %v93 = zext i1 %v14 to i48
  %v94 = trunc i48 %v93 to i32
  %v95 = fsub float %v12, %v55
  %v96 = fmul float %v95, %v12
  %v97 = zext i1 %v14 to i16
  %v98 = and i16 %v97, 15
  switch i16 %v98, label %b100 [
    i16 0, label %b101
    i16 11, label %b102
    i16 14, label %b103
    i16 10, label %b104
  ]

b101:                                             ; preds = %b65
  %v105 = fsub float %v55, %v55
  br label %b99

b102:                                             ; preds = %b65
  %v106 = and i64 %v90, 3
  %v107 = getelementptr inbounds i32, ptr @g0, i64 %v106
  store i32 %v94, ptr %v107, align 4
  br label %b99

b103:                                             ; preds = %b65
  %v108 = and i64 %v90, 3
  %v109 = getelementptr inbounds i32, ptr @g1, i64 %v108
  store i32 %v58, ptr %v109, align 4
  %v110 = and i64 %v90, 63
  %v111 = shl i64 %v92, %v110
  br label %b99

b104:                                             ; preds = %b65
  br i1 %v14, label %b112, label %b113

b112:                                             ; preds = %b104
  %v115 = call i64 @llvm.smin.i64(i64 %v13, i64 %v90)
  br i1 %v91, label %b116, label %b118

b116:                                             ; preds = %b112
  br i1 %v91, label %b119, label %b121

b119:                                             ; preds = %b116
  %v122 = and i64 3, 15
  %v123 = getelementptr inbounds i128, ptr @g4, i64 %v122
  store i128 %v56, ptr %v123, align 16
  %v124 = call float @llvm.roundeven.f32(float %v96)
  br label %b121

b121:                                             ; preds = %b119, %b116
  %v125 = phi float [ %v95, %b116 ], [ 5.000000e-01, %b119 ]
  br label %b118

b118:                                             ; preds = %b121, %b112
  %v126 = phi float [ %v95, %b112 ], [ %v95, %b121 ]
  %v127 = phi float [ %v96, %b112 ], [ %v96, %b121 ]
  %v128 = phi float [ %v95, %b112 ], [ %v95, %b121 ]
  br label %b114

b113:                                             ; preds = %b104
  store i32 %v58, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 2), align 4
  br label %b114

b114:                                             ; preds = %b113, %b118
  %v129 = phi float [ %v126, %b118 ], [ 0.000000e+00, %b113 ]
  br label %b99

b100:                                             ; preds = %b65
  %v130 = and i64 %v54, 63
  %v131 = getelementptr inbounds double, ptr @g2, i64 %v130
  store double %v62, ptr %v131, align 8
  %v132 = icmp ult i128 %v56, %v56
  br label %b99

b99:                                              ; preds = %b100, %b114, %b103, %b102, %b101
  %v133 = phi float [ %v96, %b101 ], [ %v96, %b102 ], [ %v55, %b103 ], [ %v95, %b114 ], [ %v96, %b100 ]
  %v134 = phi float [ %v95, %b101 ], [ %v55, %b102 ], [ %v96, %b103 ], [ %v96, %b114 ], [ %v55, %b100 ]
  %v135 = or i32 %v94, %v94
  %v136 = fsub double %v62, 3.000000e+00
  ret double %v87
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fptosi.sat.i64.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smin.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.roundeven.f32(float) #2

; Function Attrs: noinline
define double @f1(double %p0, i63 %p1, double %p2) #3 {
entry:
  %v137 = fptrunc double %p0 to float
  %v138 = trunc i63 %p1 to i7
  %v139 = and i7 16, %v138
  %v140 = fneg double -1.500000e+00
  %v141 = call double @f0()
  %v142 = zext i7 %v139 to i64
  %v143 = and i64 %v142, 3
  %v144 = getelementptr inbounds i32, ptr @g0, i64 %v143
  %v145 = load i32, ptr %v144, align 4
  %v146 = zext i7 %v139 to i16
  %v147 = lshr i16 %v146, 2
  %v148 = lshr i16 1, 2
  %v149 = add nuw i16 %v147, %v148
  %v150 = sub nsw i16 %v147, %v148
  %v151 = fmul double %v140, %v141
  %v152 = icmp sge i32 %v145, %v145
  %v153 = and i64 %v142, 3
  %v154 = getelementptr inbounds i32, ptr @g1, i64 %v153
  %v155 = load i32, ptr %v154, align 4
  %v156 = mul i32 %v145, %v155
  %v157 = call float @llvm.fabs.f32(float %v137)
  %v158 = trunc i32 %v145 to i16
  %v159 = uitofp i16 %v158 to float
  %v160 = and i32 %v155, 31
  %v161 = ashr i32 %v156, %v160
  %v162 = call double @f0()
  %v163 = fneg double %v141
  %v164 = fmul float %v159, %v159
  %v165 = load i32, ptr @g0, align 4
  %v166 = call double @llvm.fabs.f64(double %v163)
  %v167 = call double @llvm.sqrt.f64(double %v166)
  %v168 = fmul double -7.250000e+00, -7.250000e+00
  %v169 = and i32 %v156, 31
  %v170 = lshr i32 %v145, %v169
  %v171 = xor i64 %v142, %v142
  %v172 = and i64 %v142, 3
  %v173 = getelementptr inbounds i32, ptr @g1, i64 %v172
  %v174 = load i32, ptr %v173, align 4
  %v175 = trunc i32 %v170 to i8
  %v176 = icmp uge i8 %v175, 127
  %v177 = lshr i7 %v138, 2
  %v178 = lshr i7 %v138, 2
  %v179 = add nsw i7 %v177, %v178
  %v180 = sub nsw i7 %v177, %v178
  %v181 = and i64 %v171, 15
  %v182 = getelementptr inbounds i33, ptr @g5, i64 %v181
  %v183 = load i33, ptr %v182, align 8
  %v184 = and i8 64, %v175
  %v185 = fmul float -0.000000e+00, %v159
  %v186 = mul i16 %v146, %v158
  %v187 = and i64 %v142, 3
  %v188 = getelementptr inbounds i32, ptr @g0, i64 %v187
  %v189 = load i32, ptr %v188, align 4
  %v190 = zext i63 %p1 to i128
  store i128 %v190, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 14), align 16
  %v191 = load double, ptr getelementptr inbounds ([8 x double], ptr @g3, i64 0, i64 7), align 8
  %v192 = call i32 @llvm.uadd.sat.i32(i32 %v174, i32 %v165)
  %v193 = load double, ptr getelementptr inbounds ([8 x double], ptr @g3, i64 0, i64 7), align 8
  %v194 = fcmp oge double %v191, %v193
  %v195 = select i1 %v194, double %v167, double %v193
  %v196 = fneg float %v159
  %v197 = load i32, ptr @g0, align 4
  %v198 = fsub double %v163, %v191
  %v199 = fmul double %v198, %v193
  %v200 = and i64 %v171, 15
  %v201 = getelementptr inbounds i128, ptr @g4, i64 %v200
  %v202 = load i128, ptr %v201, align 16
  %v203 = and i64 %v171, 7
  %v204 = getelementptr inbounds double, ptr @g3, i64 %v203
  %v205 = load double, ptr %v204, align 8
  %v206 = and i64 %v171, 15
  %v207 = getelementptr inbounds i128, ptr @g4, i64 %v206
  store i128 %v202, ptr %v207, align 16
  %v208 = fsub float %v159, %v164
  %v209 = fdiv float %v185, %v208
  %v210 = and i64 70368744177664, 15
  %v211 = getelementptr inbounds i128, ptr @g4, i64 %v210
  store i128 %v202, ptr %v211, align 16
  %v212 = fneg double -7.250000e+00
  %v213 = fmul double %v198, %p2
  %v214 = lshr i64 %v171, 1
  %v215 = sdiv i64 %v214, 100
  %v216 = fcmp uge double %v205, %v213
  switch i8 %v175, label %b218 [
    i8 2, label %b219
    i8 13, label %b219
    i8 12, label %b219
    i8 0, label %b219
    i8 4, label %b219
    i8 10, label %b219
  ]

b219:                                             ; preds = %entry, %entry, %entry, %entry, %entry, %entry
  %v220 = lshr i32 %v174, 2
  %v221 = lshr i32 %v155, 2
  %v222 = add nsw i32 %v220, %v221
  %v223 = sub nsw i32 %v220, %v221
  %v224 = lshr i64 %v215, 2
  %v225 = lshr i64 -9223372036854775808, 2
  %v226 = add nuw nsw i64 %v224, %v225
  %v227 = sub nsw i64 %v224, %v225
  br label %b217

b218:                                             ; preds = %entry
  %v228 = sub i64 %v142, %v171
  br label %b217

b217:                                             ; preds = %b218, %b219
  %v229 = phi i64 [ %v215, %b219 ], [ %v171, %b218 ]
  %v230 = phi i32 [ %v223, %b219 ], [ %v192, %b218 ]
  %v231 = phi i64 [ -9223372036854775808, %b219 ], [ %v228, %b218 ]
  %v232 = and i64 %v231, 3
  %v233 = getelementptr inbounds i32, ptr @g1, i64 %v232
  %v234 = load i32, ptr %v233, align 4
  %v235 = call double @f0()
  %v238 = and i64 %v171, 7
  %v239 = or i64 %v238, 1
  %v240 = mul i64 %v239, 3
  br label %b236

b236:                                             ; preds = %b236, %b217
  %i241 = phi i64 [ 0, %b217 ], [ %v252, %b236 ]
  %c242 = phi i16 [ %v150, %b217 ], [ %v186, %b236 ]
  %c243 = phi float [ %v196, %b217 ], [ %c243, %b236 ]
  %c244 = phi float [ %v209, %b217 ], [ %c243, %b236 ]
  %c245 = phi double [ %v205, %b217 ], [ %c245, %b236 ]
  %v246 = and i64 %v229, 15
  %v247 = getelementptr inbounds i128, ptr @g4, i64 %v246
  store i128 %v202, ptr %v247, align 16
  %v248 = fmul double %c245, %v167
  %v249 = add i63 %p1, %p1
  %v250 = and i64 5935119188669439262, 15
  %v251 = getelementptr inbounds i128, ptr @g4, i64 %v250
  store i128 %v190, ptr %v251, align 16
  %v252 = add i64 %i241, 3
  %v253 = icmp ne i64 %v252, %v240
  br i1 %v253, label %b236, label %b237

b237:                                             ; preds = %b236
  %v254 = phi i64 [ -1, %b236 ]
  %v255 = phi double [ %c245, %b236 ]
  %v256 = phi i64 [ %v231, %b236 ]
  %v257 = trunc i32 %v170 to i16
  %v258 = uitofp i16 %v257 to double
  %v259 = trunc i128 %v190 to i16
  %v260 = sitofp i16 %v259 to float
  %v261 = and i64 %v254, 15
  %v262 = getelementptr inbounds i33, ptr @g5, i64 %v261
  %v263 = load i33, ptr %v262, align 8
  %v264 = icmp sle i32 %v234, %v161
  %v265 = select i1 %v264, i32 %v230, i32 %v192
  %v266 = call i32 @llvm.uadd.sat.i32(i32 %v265, i32 %v234)
  %v267 = call double @f0()
  br i1 %v264, label %b268, label %b269

b268:                                             ; preds = %b237
  %v271 = fsub float %v157, %v196
  %v272 = fmul double %v258, %v151
  %v273 = and i64 9071388842938609820, 3
  %v274 = getelementptr inbounds i32, ptr @g1, i64 %v273
  store i32 %v230, ptr %v274, align 4
  %v275 = xor i32 %v155, %v265
  br label %b270

b269:                                             ; preds = %b237
  %v276 = call double @llvm.floor.f64(double %v255)
  %v277 = fcmp one float %v196, 0.000000e+00
  %v278 = select i1 %v277, double %v255, double %v276
  %v279 = add i7 %v139, %v138
  %v280 = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %v234, i32 %v265)
  %v281 = extractvalue { i32, i1 } %v280, 0
  %v282 = extractvalue { i32, i1 } %v280, 1
  br label %b270

b270:                                             ; preds = %b269, %b268
  %v283 = phi double [ %v258, %b268 ], [ %v278, %b269 ]
  %v284 = fdiv double 5.000000e-01, %v258
  %v285 = lshr i48 1099511627776, 2
  %v286 = lshr i48 -55865530118086, 2
  %v287 = add nsw i48 %v285, %v286
  %v288 = sub nsw i48 %v285, %v286
  ret double %v199
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.sqrt.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.uadd.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32) #2

define i32 @main() {
entry:
  %v436 = call double @f0()
  %v437 = fcmp uno double %v436, %v436
  %v438 = select i1 %v437, double 1.000000e+00, double %v436
  %v439 = bitcast double %v438 to i64
  %v440 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v441 = mul i64 %v440, 6364136223846793005
  %v442 = xor i64 %v441, %v439
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v442)
  %v443 = call double @f0()
  %v444 = fcmp uno double %v443, %v443
  %v445 = select i1 %v444, double 1.000000e+00, double %v443
  %v446 = bitcast double %v445 to i64
  %v447 = call i64 @llvm.fshl.i64(i64 %v442, i64 %v442, i64 7)
  %v448 = mul i64 %v447, 6364136223846793005
  %v449 = xor i64 %v448, %v446
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v449)
  %v450 = call double @f1(double 1.024000e+03, i63 4611686018427387903, double 3.000000e+00)
  %v451 = fcmp uno double %v450, %v450
  %v452 = select i1 %v451, double 1.000000e+00, double %v450
  %v453 = bitcast double %v452 to i64
  %v454 = call i64 @llvm.fshl.i64(i64 %v449, i64 %v449, i64 7)
  %v455 = mul i64 %v454, 6364136223846793005
  %v456 = xor i64 %v455, %v453
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v456)
  %v457 = call double @f2(i128 -9223372036854775808, i1 false, i64 -9223372036854775808, double -1.500000e+00, i128 9223372036854775807, float 1.000000e+00, float -0.000000e+00)
  %v458 = fcmp uno double %v457, %v457
  %v459 = select i1 %v458, double 1.000000e+00, double %v457
  %v460 = bitcast double %v459 to i64
  %v461 = call i64 @llvm.fshl.i64(i64 %v456, i64 %v456, i64 7)
  %v462 = mul i64 %v461, 6364136223846793005
  %v463 = xor i64 %v462, %v460
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v463)
  %v464 = call double @f2(i128 3554224399089706149, i1 true, i64 -4681432218759656138, double 1.000000e+06, i128 -1, float 1.000000e+06, float 3.000000e+00)
  %v465 = fcmp uno double %v464, %v464
  %v466 = select i1 %v465, double 1.000000e+00, double %v464
  %v467 = bitcast double %v466 to i64
  %v468 = call i64 @llvm.fshl.i64(i64 %v463, i64 %v463, i64 7)
  %v469 = mul i64 %v468, 6364136223846793005
  %v470 = xor i64 %v469, %v467
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v470)
  %v471 = load i32, ptr @g0, align 4
  %v472 = zext i32 %v471 to i64
  %v473 = call i64 @llvm.fshl.i64(i64 %v470, i64 %v470, i64 7)
  %v474 = mul i64 %v473, 6364136223846793005
  %v475 = xor i64 %v474, %v472
  %v476 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  %v477 = zext i32 %v476 to i64
  %v478 = call i64 @llvm.fshl.i64(i64 %v475, i64 %v475, i64 7)
  %v479 = mul i64 %v478, 6364136223846793005
  %v480 = xor i64 %v479, %v477
  %v481 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 2), align 4
  %v482 = zext i32 %v481 to i64
  %v483 = call i64 @llvm.fshl.i64(i64 %v480, i64 %v480, i64 7)
  %v484 = mul i64 %v483, 6364136223846793005
  %v485 = xor i64 %v484, %v482
  %v486 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  %v487 = zext i32 %v486 to i64
  %v488 = call i64 @llvm.fshl.i64(i64 %v485, i64 %v485, i64 7)
  %v489 = mul i64 %v488, 6364136223846793005
  %v490 = xor i64 %v489, %v487
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v490)
  %v491 = load i32, ptr @g1, align 4
  %v492 = zext i32 %v491 to i64
  %v493 = call i64 @llvm.fshl.i64(i64 %v490, i64 %v490, i64 7)
  %v494 = mul i64 %v493, 6364136223846793005
  %v495 = xor i64 %v494, %v492
  %v496 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 1), align 4
  %v497 = zext i32 %v496 to i64
  %v498 = call i64 @llvm.fshl.i64(i64 %v495, i64 %v495, i64 7)
  %v499 = mul i64 %v498, 6364136223846793005
  %v500 = xor i64 %v499, %v497
  %v501 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 2), align 4
  %v502 = zext i32 %v501 to i64
  %v503 = call i64 @llvm.fshl.i64(i64 %v500, i64 %v500, i64 7)
  %v504 = mul i64 %v503, 6364136223846793005
  %v505 = xor i64 %v504, %v502
  %v506 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 3), align 4
  %v507 = zext i32 %v506 to i64
  %v508 = call i64 @llvm.fshl.i64(i64 %v505, i64 %v505, i64 7)
  %v509 = mul i64 %v508, 6364136223846793005
  %v510 = xor i64 %v509, %v507
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v510)
  %v511 = load double, ptr @g2, align 8
  %v512 = fcmp uno double %v511, %v511
  %v513 = select i1 %v512, double 1.000000e+00, double %v511
  %v514 = bitcast double %v513 to i64
  %v515 = call i64 @llvm.fshl.i64(i64 %v510, i64 %v510, i64 7)
  %v516 = mul i64 %v515, 6364136223846793005
  %v517 = xor i64 %v516, %v514
  %v518 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 1), align 8
  %v519 = fcmp uno double %v518, %v518
  %v520 = select i1 %v519, double 1.000000e+00, double %v518
  %v521 = bitcast double %v520 to i64
  %v522 = call i64 @llvm.fshl.i64(i64 %v517, i64 %v517, i64 7)
  %v523 = mul i64 %v522, 6364136223846793005
  %v524 = xor i64 %v523, %v521
  %v525 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 2), align 8
  %v526 = fcmp uno double %v525, %v525
  %v527 = select i1 %v526, double 1.000000e+00, double %v525
  %v528 = bitcast double %v527 to i64
  %v529 = call i64 @llvm.fshl.i64(i64 %v524, i64 %v524, i64 7)
  %v530 = mul i64 %v529, 6364136223846793005
  %v531 = xor i64 %v530, %v528
  %v532 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 3), align 8
  %v533 = fcmp uno double %v532, %v532
  %v534 = select i1 %v533, double 1.000000e+00, double %v532
  %v535 = bitcast double %v534 to i64
  %v536 = call i64 @llvm.fshl.i64(i64 %v531, i64 %v531, i64 7)
  %v537 = mul i64 %v536, 6364136223846793005
  %v538 = xor i64 %v537, %v535
  %v539 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 4), align 8
  %v540 = fcmp uno double %v539, %v539
  %v541 = select i1 %v540, double 1.000000e+00, double %v539
  %v542 = bitcast double %v541 to i64
  %v543 = call i64 @llvm.fshl.i64(i64 %v538, i64 %v538, i64 7)
  %v544 = mul i64 %v543, 6364136223846793005
  %v545 = xor i64 %v544, %v542
  %v546 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 5), align 8
  %v547 = fcmp uno double %v546, %v546
  %v548 = select i1 %v547, double 1.000000e+00, double %v546
  %v549 = bitcast double %v548 to i64
  %v550 = call i64 @llvm.fshl.i64(i64 %v545, i64 %v545, i64 7)
  %v551 = mul i64 %v550, 6364136223846793005
  %v552 = xor i64 %v551, %v549
  %v553 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 6), align 8
  %v554 = fcmp uno double %v553, %v553
  %v555 = select i1 %v554, double 1.000000e+00, double %v553
  %v556 = bitcast double %v555 to i64
  %v557 = call i64 @llvm.fshl.i64(i64 %v552, i64 %v552, i64 7)
  %v558 = mul i64 %v557, 6364136223846793005
  %v559 = xor i64 %v558, %v556
  %v560 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 7), align 8
  %v561 = fcmp uno double %v560, %v560
  %v562 = select i1 %v561, double 1.000000e+00, double %v560
  %v563 = bitcast double %v562 to i64
  %v564 = call i64 @llvm.fshl.i64(i64 %v559, i64 %v559, i64 7)
  %v565 = mul i64 %v564, 6364136223846793005
  %v566 = xor i64 %v565, %v563
  %v567 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 8), align 8
  %v568 = fcmp uno double %v567, %v567
  %v569 = select i1 %v568, double 1.000000e+00, double %v567
  %v570 = bitcast double %v569 to i64
  %v571 = call i64 @llvm.fshl.i64(i64 %v566, i64 %v566, i64 7)
  %v572 = mul i64 %v571, 6364136223846793005
  %v573 = xor i64 %v572, %v570
  %v574 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 9), align 8
  %v575 = fcmp uno double %v574, %v574
  %v576 = select i1 %v575, double 1.000000e+00, double %v574
  %v577 = bitcast double %v576 to i64
  %v578 = call i64 @llvm.fshl.i64(i64 %v573, i64 %v573, i64 7)
  %v579 = mul i64 %v578, 6364136223846793005
  %v580 = xor i64 %v579, %v577
  %v581 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 10), align 8
  %v582 = fcmp uno double %v581, %v581
  %v583 = select i1 %v582, double 1.000000e+00, double %v581
  %v584 = bitcast double %v583 to i64
  %v585 = call i64 @llvm.fshl.i64(i64 %v580, i64 %v580, i64 7)
  %v586 = mul i64 %v585, 6364136223846793005
  %v587 = xor i64 %v586, %v584
  %v588 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 11), align 8
  %v589 = fcmp uno double %v588, %v588
  %v590 = select i1 %v589, double 1.000000e+00, double %v588
  %v591 = bitcast double %v590 to i64
  %v592 = call i64 @llvm.fshl.i64(i64 %v587, i64 %v587, i64 7)
  %v593 = mul i64 %v592, 6364136223846793005
  %v594 = xor i64 %v593, %v591
  %v595 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 12), align 8
  %v596 = fcmp uno double %v595, %v595
  %v597 = select i1 %v596, double 1.000000e+00, double %v595
  %v598 = bitcast double %v597 to i64
  %v599 = call i64 @llvm.fshl.i64(i64 %v594, i64 %v594, i64 7)
  %v600 = mul i64 %v599, 6364136223846793005
  %v601 = xor i64 %v600, %v598
  %v602 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 13), align 8
  %v603 = fcmp uno double %v602, %v602
  %v604 = select i1 %v603, double 1.000000e+00, double %v602
  %v605 = bitcast double %v604 to i64
  %v606 = call i64 @llvm.fshl.i64(i64 %v601, i64 %v601, i64 7)
  %v607 = mul i64 %v606, 6364136223846793005
  %v608 = xor i64 %v607, %v605
  %v609 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 14), align 8
  %v610 = fcmp uno double %v609, %v609
  %v611 = select i1 %v610, double 1.000000e+00, double %v609
  %v612 = bitcast double %v611 to i64
  %v613 = call i64 @llvm.fshl.i64(i64 %v608, i64 %v608, i64 7)
  %v614 = mul i64 %v613, 6364136223846793005
  %v615 = xor i64 %v614, %v612
  %v616 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 15), align 8
  %v617 = fcmp uno double %v616, %v616
  %v618 = select i1 %v617, double 1.000000e+00, double %v616
  %v619 = bitcast double %v618 to i64
  %v620 = call i64 @llvm.fshl.i64(i64 %v615, i64 %v615, i64 7)
  %v621 = mul i64 %v620, 6364136223846793005
  %v622 = xor i64 %v621, %v619
  %v623 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 16), align 8
  %v624 = fcmp uno double %v623, %v623
  %v625 = select i1 %v624, double 1.000000e+00, double %v623
  %v626 = bitcast double %v625 to i64
  %v627 = call i64 @llvm.fshl.i64(i64 %v622, i64 %v622, i64 7)
  %v628 = mul i64 %v627, 6364136223846793005
  %v629 = xor i64 %v628, %v626
  %v630 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 17), align 8
  %v631 = fcmp uno double %v630, %v630
  %v632 = select i1 %v631, double 1.000000e+00, double %v630
  %v633 = bitcast double %v632 to i64
  %v634 = call i64 @llvm.fshl.i64(i64 %v629, i64 %v629, i64 7)
  %v635 = mul i64 %v634, 6364136223846793005
  %v636 = xor i64 %v635, %v633
  %v637 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 18), align 8
  %v638 = fcmp uno double %v637, %v637
  %v639 = select i1 %v638, double 1.000000e+00, double %v637
  %v640 = bitcast double %v639 to i64
  %v641 = call i64 @llvm.fshl.i64(i64 %v636, i64 %v636, i64 7)
  %v642 = mul i64 %v641, 6364136223846793005
  %v643 = xor i64 %v642, %v640
  %v644 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 19), align 8
  %v645 = fcmp uno double %v644, %v644
  %v646 = select i1 %v645, double 1.000000e+00, double %v644
  %v647 = bitcast double %v646 to i64
  %v648 = call i64 @llvm.fshl.i64(i64 %v643, i64 %v643, i64 7)
  %v649 = mul i64 %v648, 6364136223846793005
  %v650 = xor i64 %v649, %v647
  %v651 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 20), align 8
  %v652 = fcmp uno double %v651, %v651
  %v653 = select i1 %v652, double 1.000000e+00, double %v651
  %v654 = bitcast double %v653 to i64
  %v655 = call i64 @llvm.fshl.i64(i64 %v650, i64 %v650, i64 7)
  %v656 = mul i64 %v655, 6364136223846793005
  %v657 = xor i64 %v656, %v654
  %v658 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 21), align 8
  %v659 = fcmp uno double %v658, %v658
  %v660 = select i1 %v659, double 1.000000e+00, double %v658
  %v661 = bitcast double %v660 to i64
  %v662 = call i64 @llvm.fshl.i64(i64 %v657, i64 %v657, i64 7)
  %v663 = mul i64 %v662, 6364136223846793005
  %v664 = xor i64 %v663, %v661
  %v665 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 22), align 8
  %v666 = fcmp uno double %v665, %v665
  %v667 = select i1 %v666, double 1.000000e+00, double %v665
  %v668 = bitcast double %v667 to i64
  %v669 = call i64 @llvm.fshl.i64(i64 %v664, i64 %v664, i64 7)
  %v670 = mul i64 %v669, 6364136223846793005
  %v671 = xor i64 %v670, %v668
  %v672 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 23), align 8
  %v673 = fcmp uno double %v672, %v672
  %v674 = select i1 %v673, double 1.000000e+00, double %v672
  %v675 = bitcast double %v674 to i64
  %v676 = call i64 @llvm.fshl.i64(i64 %v671, i64 %v671, i64 7)
  %v677 = mul i64 %v676, 6364136223846793005
  %v678 = xor i64 %v677, %v675
  %v679 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 24), align 8
  %v680 = fcmp uno double %v679, %v679
  %v681 = select i1 %v680, double 1.000000e+00, double %v679
  %v682 = bitcast double %v681 to i64
  %v683 = call i64 @llvm.fshl.i64(i64 %v678, i64 %v678, i64 7)
  %v684 = mul i64 %v683, 6364136223846793005
  %v685 = xor i64 %v684, %v682
  %v686 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 25), align 8
  %v687 = fcmp uno double %v686, %v686
  %v688 = select i1 %v687, double 1.000000e+00, double %v686
  %v689 = bitcast double %v688 to i64
  %v690 = call i64 @llvm.fshl.i64(i64 %v685, i64 %v685, i64 7)
  %v691 = mul i64 %v690, 6364136223846793005
  %v692 = xor i64 %v691, %v689
  %v693 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 26), align 8
  %v694 = fcmp uno double %v693, %v693
  %v695 = select i1 %v694, double 1.000000e+00, double %v693
  %v696 = bitcast double %v695 to i64
  %v697 = call i64 @llvm.fshl.i64(i64 %v692, i64 %v692, i64 7)
  %v698 = mul i64 %v697, 6364136223846793005
  %v699 = xor i64 %v698, %v696
  %v700 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 27), align 8
  %v701 = fcmp uno double %v700, %v700
  %v702 = select i1 %v701, double 1.000000e+00, double %v700
  %v703 = bitcast double %v702 to i64
  %v704 = call i64 @llvm.fshl.i64(i64 %v699, i64 %v699, i64 7)
  %v705 = mul i64 %v704, 6364136223846793005
  %v706 = xor i64 %v705, %v703
  %v707 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 28), align 8
  %v708 = fcmp uno double %v707, %v707
  %v709 = select i1 %v708, double 1.000000e+00, double %v707
  %v710 = bitcast double %v709 to i64
  %v711 = call i64 @llvm.fshl.i64(i64 %v706, i64 %v706, i64 7)
  %v712 = mul i64 %v711, 6364136223846793005
  %v713 = xor i64 %v712, %v710
  %v714 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 29), align 8
  %v715 = fcmp uno double %v714, %v714
  %v716 = select i1 %v715, double 1.000000e+00, double %v714
  %v717 = bitcast double %v716 to i64
  %v718 = call i64 @llvm.fshl.i64(i64 %v713, i64 %v713, i64 7)
  %v719 = mul i64 %v718, 6364136223846793005
  %v720 = xor i64 %v719, %v717
  %v721 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 30), align 8
  %v722 = fcmp uno double %v721, %v721
  %v723 = select i1 %v722, double 1.000000e+00, double %v721
  %v724 = bitcast double %v723 to i64
  %v725 = call i64 @llvm.fshl.i64(i64 %v720, i64 %v720, i64 7)
  %v726 = mul i64 %v725, 6364136223846793005
  %v727 = xor i64 %v726, %v724
  %v728 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 31), align 8
  %v729 = fcmp uno double %v728, %v728
  %v730 = select i1 %v729, double 1.000000e+00, double %v728
  %v731 = bitcast double %v730 to i64
  %v732 = call i64 @llvm.fshl.i64(i64 %v727, i64 %v727, i64 7)
  %v733 = mul i64 %v732, 6364136223846793005
  %v734 = xor i64 %v733, %v731
  %v735 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 32), align 8
  %v736 = fcmp uno double %v735, %v735
  %v737 = select i1 %v736, double 1.000000e+00, double %v735
  %v738 = bitcast double %v737 to i64
  %v739 = call i64 @llvm.fshl.i64(i64 %v734, i64 %v734, i64 7)
  %v740 = mul i64 %v739, 6364136223846793005
  %v741 = xor i64 %v740, %v738
  %v742 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 33), align 8
  %v743 = fcmp uno double %v742, %v742
  %v744 = select i1 %v743, double 1.000000e+00, double %v742
  %v745 = bitcast double %v744 to i64
  %v746 = call i64 @llvm.fshl.i64(i64 %v741, i64 %v741, i64 7)
  %v747 = mul i64 %v746, 6364136223846793005
  %v748 = xor i64 %v747, %v745
  %v749 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 34), align 8
  %v750 = fcmp uno double %v749, %v749
  %v751 = select i1 %v750, double 1.000000e+00, double %v749
  %v752 = bitcast double %v751 to i64
  %v753 = call i64 @llvm.fshl.i64(i64 %v748, i64 %v748, i64 7)
  %v754 = mul i64 %v753, 6364136223846793005
  %v755 = xor i64 %v754, %v752
  %v756 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 35), align 8
  %v757 = fcmp uno double %v756, %v756
  %v758 = select i1 %v757, double 1.000000e+00, double %v756
  %v759 = bitcast double %v758 to i64
  %v760 = call i64 @llvm.fshl.i64(i64 %v755, i64 %v755, i64 7)
  %v761 = mul i64 %v760, 6364136223846793005
  %v762 = xor i64 %v761, %v759
  %v763 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 36), align 8
  %v764 = fcmp uno double %v763, %v763
  %v765 = select i1 %v764, double 1.000000e+00, double %v763
  %v766 = bitcast double %v765 to i64
  %v767 = call i64 @llvm.fshl.i64(i64 %v762, i64 %v762, i64 7)
  %v768 = mul i64 %v767, 6364136223846793005
  %v769 = xor i64 %v768, %v766
  %v770 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 37), align 8
  %v771 = fcmp uno double %v770, %v770
  %v772 = select i1 %v771, double 1.000000e+00, double %v770
  %v773 = bitcast double %v772 to i64
  %v774 = call i64 @llvm.fshl.i64(i64 %v769, i64 %v769, i64 7)
  %v775 = mul i64 %v774, 6364136223846793005
  %v776 = xor i64 %v775, %v773
  %v777 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 38), align 8
  %v778 = fcmp uno double %v777, %v777
  %v779 = select i1 %v778, double 1.000000e+00, double %v777
  %v780 = bitcast double %v779 to i64
  %v781 = call i64 @llvm.fshl.i64(i64 %v776, i64 %v776, i64 7)
  %v782 = mul i64 %v781, 6364136223846793005
  %v783 = xor i64 %v782, %v780
  %v784 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 39), align 8
  %v785 = fcmp uno double %v784, %v784
  %v786 = select i1 %v785, double 1.000000e+00, double %v784
  %v787 = bitcast double %v786 to i64
  %v788 = call i64 @llvm.fshl.i64(i64 %v783, i64 %v783, i64 7)
  %v789 = mul i64 %v788, 6364136223846793005
  %v790 = xor i64 %v789, %v787
  %v791 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 40), align 8
  %v792 = fcmp uno double %v791, %v791
  %v793 = select i1 %v792, double 1.000000e+00, double %v791
  %v794 = bitcast double %v793 to i64
  %v795 = call i64 @llvm.fshl.i64(i64 %v790, i64 %v790, i64 7)
  %v796 = mul i64 %v795, 6364136223846793005
  %v797 = xor i64 %v796, %v794
  %v798 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 41), align 8
  %v799 = fcmp uno double %v798, %v798
  %v800 = select i1 %v799, double 1.000000e+00, double %v798
  %v801 = bitcast double %v800 to i64
  %v802 = call i64 @llvm.fshl.i64(i64 %v797, i64 %v797, i64 7)
  %v803 = mul i64 %v802, 6364136223846793005
  %v804 = xor i64 %v803, %v801
  %v805 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 42), align 8
  %v806 = fcmp uno double %v805, %v805
  %v807 = select i1 %v806, double 1.000000e+00, double %v805
  %v808 = bitcast double %v807 to i64
  %v809 = call i64 @llvm.fshl.i64(i64 %v804, i64 %v804, i64 7)
  %v810 = mul i64 %v809, 6364136223846793005
  %v811 = xor i64 %v810, %v808
  %v812 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 43), align 8
  %v813 = fcmp uno double %v812, %v812
  %v814 = select i1 %v813, double 1.000000e+00, double %v812
  %v815 = bitcast double %v814 to i64
  %v816 = call i64 @llvm.fshl.i64(i64 %v811, i64 %v811, i64 7)
  %v817 = mul i64 %v816, 6364136223846793005
  %v818 = xor i64 %v817, %v815
  %v819 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 44), align 8
  %v820 = fcmp uno double %v819, %v819
  %v821 = select i1 %v820, double 1.000000e+00, double %v819
  %v822 = bitcast double %v821 to i64
  %v823 = call i64 @llvm.fshl.i64(i64 %v818, i64 %v818, i64 7)
  %v824 = mul i64 %v823, 6364136223846793005
  %v825 = xor i64 %v824, %v822
  %v826 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 45), align 8
  %v827 = fcmp uno double %v826, %v826
  %v828 = select i1 %v827, double 1.000000e+00, double %v826
  %v829 = bitcast double %v828 to i64
  %v830 = call i64 @llvm.fshl.i64(i64 %v825, i64 %v825, i64 7)
  %v831 = mul i64 %v830, 6364136223846793005
  %v832 = xor i64 %v831, %v829
  %v833 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 46), align 8
  %v834 = fcmp uno double %v833, %v833
  %v835 = select i1 %v834, double 1.000000e+00, double %v833
  %v836 = bitcast double %v835 to i64
  %v837 = call i64 @llvm.fshl.i64(i64 %v832, i64 %v832, i64 7)
  %v838 = mul i64 %v837, 6364136223846793005
  %v839 = xor i64 %v838, %v836
  %v840 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 47), align 8
  %v841 = fcmp uno double %v840, %v840
  %v842 = select i1 %v841, double 1.000000e+00, double %v840
  %v843 = bitcast double %v842 to i64
  %v844 = call i64 @llvm.fshl.i64(i64 %v839, i64 %v839, i64 7)
  %v845 = mul i64 %v844, 6364136223846793005
  %v846 = xor i64 %v845, %v843
  %v847 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 48), align 8
  %v848 = fcmp uno double %v847, %v847
  %v849 = select i1 %v848, double 1.000000e+00, double %v847
  %v850 = bitcast double %v849 to i64
  %v851 = call i64 @llvm.fshl.i64(i64 %v846, i64 %v846, i64 7)
  %v852 = mul i64 %v851, 6364136223846793005
  %v853 = xor i64 %v852, %v850
  %v854 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 49), align 8
  %v855 = fcmp uno double %v854, %v854
  %v856 = select i1 %v855, double 1.000000e+00, double %v854
  %v857 = bitcast double %v856 to i64
  %v858 = call i64 @llvm.fshl.i64(i64 %v853, i64 %v853, i64 7)
  %v859 = mul i64 %v858, 6364136223846793005
  %v860 = xor i64 %v859, %v857
  %v861 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 50), align 8
  %v862 = fcmp uno double %v861, %v861
  %v863 = select i1 %v862, double 1.000000e+00, double %v861
  %v864 = bitcast double %v863 to i64
  %v865 = call i64 @llvm.fshl.i64(i64 %v860, i64 %v860, i64 7)
  %v866 = mul i64 %v865, 6364136223846793005
  %v867 = xor i64 %v866, %v864
  %v868 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 51), align 8
  %v869 = fcmp uno double %v868, %v868
  %v870 = select i1 %v869, double 1.000000e+00, double %v868
  %v871 = bitcast double %v870 to i64
  %v872 = call i64 @llvm.fshl.i64(i64 %v867, i64 %v867, i64 7)
  %v873 = mul i64 %v872, 6364136223846793005
  %v874 = xor i64 %v873, %v871
  %v875 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 52), align 8
  %v876 = fcmp uno double %v875, %v875
  %v877 = select i1 %v876, double 1.000000e+00, double %v875
  %v878 = bitcast double %v877 to i64
  %v879 = call i64 @llvm.fshl.i64(i64 %v874, i64 %v874, i64 7)
  %v880 = mul i64 %v879, 6364136223846793005
  %v881 = xor i64 %v880, %v878
  %v882 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 53), align 8
  %v883 = fcmp uno double %v882, %v882
  %v884 = select i1 %v883, double 1.000000e+00, double %v882
  %v885 = bitcast double %v884 to i64
  %v886 = call i64 @llvm.fshl.i64(i64 %v881, i64 %v881, i64 7)
  %v887 = mul i64 %v886, 6364136223846793005
  %v888 = xor i64 %v887, %v885
  %v889 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 54), align 8
  %v890 = fcmp uno double %v889, %v889
  %v891 = select i1 %v890, double 1.000000e+00, double %v889
  %v892 = bitcast double %v891 to i64
  %v893 = call i64 @llvm.fshl.i64(i64 %v888, i64 %v888, i64 7)
  %v894 = mul i64 %v893, 6364136223846793005
  %v895 = xor i64 %v894, %v892
  %v896 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 55), align 8
  %v897 = fcmp uno double %v896, %v896
  %v898 = select i1 %v897, double 1.000000e+00, double %v896
  %v899 = bitcast double %v898 to i64
  %v900 = call i64 @llvm.fshl.i64(i64 %v895, i64 %v895, i64 7)
  %v901 = mul i64 %v900, 6364136223846793005
  %v902 = xor i64 %v901, %v899
  %v903 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 56), align 8
  %v904 = fcmp uno double %v903, %v903
  %v905 = select i1 %v904, double 1.000000e+00, double %v903
  %v906 = bitcast double %v905 to i64
  %v907 = call i64 @llvm.fshl.i64(i64 %v902, i64 %v902, i64 7)
  %v908 = mul i64 %v907, 6364136223846793005
  %v909 = xor i64 %v908, %v906
  %v910 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 57), align 8
  %v911 = fcmp uno double %v910, %v910
  %v912 = select i1 %v911, double 1.000000e+00, double %v910
  %v913 = bitcast double %v912 to i64
  %v914 = call i64 @llvm.fshl.i64(i64 %v909, i64 %v909, i64 7)
  %v915 = mul i64 %v914, 6364136223846793005
  %v916 = xor i64 %v915, %v913
  %v917 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 58), align 8
  %v918 = fcmp uno double %v917, %v917
  %v919 = select i1 %v918, double 1.000000e+00, double %v917
  %v920 = bitcast double %v919 to i64
  %v921 = call i64 @llvm.fshl.i64(i64 %v916, i64 %v916, i64 7)
  %v922 = mul i64 %v921, 6364136223846793005
  %v923 = xor i64 %v922, %v920
  %v924 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 59), align 8
  %v925 = fcmp uno double %v924, %v924
  %v926 = select i1 %v925, double 1.000000e+00, double %v924
  %v927 = bitcast double %v926 to i64
  %v928 = call i64 @llvm.fshl.i64(i64 %v923, i64 %v923, i64 7)
  %v929 = mul i64 %v928, 6364136223846793005
  %v930 = xor i64 %v929, %v927
  %v931 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 60), align 8
  %v932 = fcmp uno double %v931, %v931
  %v933 = select i1 %v932, double 1.000000e+00, double %v931
  %v934 = bitcast double %v933 to i64
  %v935 = call i64 @llvm.fshl.i64(i64 %v930, i64 %v930, i64 7)
  %v936 = mul i64 %v935, 6364136223846793005
  %v937 = xor i64 %v936, %v934
  %v938 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 61), align 8
  %v939 = fcmp uno double %v938, %v938
  %v940 = select i1 %v939, double 1.000000e+00, double %v938
  %v941 = bitcast double %v940 to i64
  %v942 = call i64 @llvm.fshl.i64(i64 %v937, i64 %v937, i64 7)
  %v943 = mul i64 %v942, 6364136223846793005
  %v944 = xor i64 %v943, %v941
  %v945 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 62), align 8
  %v946 = fcmp uno double %v945, %v945
  %v947 = select i1 %v946, double 1.000000e+00, double %v945
  %v948 = bitcast double %v947 to i64
  %v949 = call i64 @llvm.fshl.i64(i64 %v944, i64 %v944, i64 7)
  %v950 = mul i64 %v949, 6364136223846793005
  %v951 = xor i64 %v950, %v948
  %v952 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 63), align 8
  %v953 = fcmp uno double %v952, %v952
  %v954 = select i1 %v953, double 1.000000e+00, double %v952
  %v955 = bitcast double %v954 to i64
  %v956 = call i64 @llvm.fshl.i64(i64 %v951, i64 %v951, i64 7)
  %v957 = mul i64 %v956, 6364136223846793005
  %v958 = xor i64 %v957, %v955
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v958)
  %v959 = load double, ptr @g3, align 8
  %v960 = fcmp uno double %v959, %v959
  %v961 = select i1 %v960, double 1.000000e+00, double %v959
  %v962 = bitcast double %v961 to i64
  %v963 = call i64 @llvm.fshl.i64(i64 %v958, i64 %v958, i64 7)
  %v964 = mul i64 %v963, 6364136223846793005
  %v965 = xor i64 %v964, %v962
  %v966 = load double, ptr getelementptr inbounds ([8 x double], ptr @g3, i64 0, i64 1), align 8
  %v967 = fcmp uno double %v966, %v966
  %v968 = select i1 %v967, double 1.000000e+00, double %v966
  %v969 = bitcast double %v968 to i64
  %v970 = call i64 @llvm.fshl.i64(i64 %v965, i64 %v965, i64 7)
  %v971 = mul i64 %v970, 6364136223846793005
  %v972 = xor i64 %v971, %v969
  %v973 = load double, ptr getelementptr inbounds ([8 x double], ptr @g3, i64 0, i64 2), align 8
  %v974 = fcmp uno double %v973, %v973
  %v975 = select i1 %v974, double 1.000000e+00, double %v973
  %v976 = bitcast double %v975 to i64
  %v977 = call i64 @llvm.fshl.i64(i64 %v972, i64 %v972, i64 7)
  %v978 = mul i64 %v977, 6364136223846793005
  %v979 = xor i64 %v978, %v976
  %v980 = load double, ptr getelementptr inbounds ([8 x double], ptr @g3, i64 0, i64 3), align 8
  %v981 = fcmp uno double %v980, %v980
  %v982 = select i1 %v981, double 1.000000e+00, double %v980
  %v983 = bitcast double %v982 to i64
  %v984 = call i64 @llvm.fshl.i64(i64 %v979, i64 %v979, i64 7)
  %v985 = mul i64 %v984, 6364136223846793005
  %v986 = xor i64 %v985, %v983
  %v987 = load double, ptr getelementptr inbounds ([8 x double], ptr @g3, i64 0, i64 4), align 8
  %v988 = fcmp uno double %v987, %v987
  %v989 = select i1 %v988, double 1.000000e+00, double %v987
  %v990 = bitcast double %v989 to i64
  %v991 = call i64 @llvm.fshl.i64(i64 %v986, i64 %v986, i64 7)
  %v992 = mul i64 %v991, 6364136223846793005
  %v993 = xor i64 %v992, %v990
  %v994 = load double, ptr getelementptr inbounds ([8 x double], ptr @g3, i64 0, i64 5), align 8
  %v995 = fcmp uno double %v994, %v994
  %v996 = select i1 %v995, double 1.000000e+00, double %v994
  %v997 = bitcast double %v996 to i64
  %v998 = call i64 @llvm.fshl.i64(i64 %v993, i64 %v993, i64 7)
  %v999 = mul i64 %v998, 6364136223846793005
  %v1000 = xor i64 %v999, %v997
  %v1001 = load double, ptr getelementptr inbounds ([8 x double], ptr @g3, i64 0, i64 6), align 8
  %v1002 = fcmp uno double %v1001, %v1001
  %v1003 = select i1 %v1002, double 1.000000e+00, double %v1001
  %v1004 = bitcast double %v1003 to i64
  %v1005 = call i64 @llvm.fshl.i64(i64 %v1000, i64 %v1000, i64 7)
  %v1006 = mul i64 %v1005, 6364136223846793005
  %v1007 = xor i64 %v1006, %v1004
  %v1008 = load double, ptr getelementptr inbounds ([8 x double], ptr @g3, i64 0, i64 7), align 8
  %v1009 = fcmp uno double %v1008, %v1008
  %v1010 = select i1 %v1009, double 1.000000e+00, double %v1008
  %v1011 = bitcast double %v1010 to i64
  %v1012 = call i64 @llvm.fshl.i64(i64 %v1007, i64 %v1007, i64 7)
  %v1013 = mul i64 %v1012, 6364136223846793005
  %v1014 = xor i64 %v1013, %v1011
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1014)
  %v1015 = load i128, ptr @g4, align 16
  %v1016 = lshr i128 %v1015, 64
  %v1017 = trunc i128 %v1016 to i64
  %v1018 = trunc i128 %v1015 to i64
  %v1019 = xor i64 %v1017, %v1018
  %v1020 = call i64 @llvm.fshl.i64(i64 %v1014, i64 %v1014, i64 7)
  %v1021 = mul i64 %v1020, 6364136223846793005
  %v1022 = xor i64 %v1021, %v1019
  %v1023 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 1), align 16
  %v1024 = lshr i128 %v1023, 64
  %v1025 = trunc i128 %v1024 to i64
  %v1026 = trunc i128 %v1023 to i64
  %v1027 = xor i64 %v1025, %v1026
  %v1028 = call i64 @llvm.fshl.i64(i64 %v1022, i64 %v1022, i64 7)
  %v1029 = mul i64 %v1028, 6364136223846793005
  %v1030 = xor i64 %v1029, %v1027
  %v1031 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 2), align 16
  %v1032 = lshr i128 %v1031, 64
  %v1033 = trunc i128 %v1032 to i64
  %v1034 = trunc i128 %v1031 to i64
  %v1035 = xor i64 %v1033, %v1034
  %v1036 = call i64 @llvm.fshl.i64(i64 %v1030, i64 %v1030, i64 7)
  %v1037 = mul i64 %v1036, 6364136223846793005
  %v1038 = xor i64 %v1037, %v1035
  %v1039 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 3), align 16
  %v1040 = lshr i128 %v1039, 64
  %v1041 = trunc i128 %v1040 to i64
  %v1042 = trunc i128 %v1039 to i64
  %v1043 = xor i64 %v1041, %v1042
  %v1044 = call i64 @llvm.fshl.i64(i64 %v1038, i64 %v1038, i64 7)
  %v1045 = mul i64 %v1044, 6364136223846793005
  %v1046 = xor i64 %v1045, %v1043
  %v1047 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 4), align 16
  %v1048 = lshr i128 %v1047, 64
  %v1049 = trunc i128 %v1048 to i64
  %v1050 = trunc i128 %v1047 to i64
  %v1051 = xor i64 %v1049, %v1050
  %v1052 = call i64 @llvm.fshl.i64(i64 %v1046, i64 %v1046, i64 7)
  %v1053 = mul i64 %v1052, 6364136223846793005
  %v1054 = xor i64 %v1053, %v1051
  %v1055 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 5), align 16
  %v1056 = lshr i128 %v1055, 64
  %v1057 = trunc i128 %v1056 to i64
  %v1058 = trunc i128 %v1055 to i64
  %v1059 = xor i64 %v1057, %v1058
  %v1060 = call i64 @llvm.fshl.i64(i64 %v1054, i64 %v1054, i64 7)
  %v1061 = mul i64 %v1060, 6364136223846793005
  %v1062 = xor i64 %v1061, %v1059
  %v1063 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 6), align 16
  %v1064 = lshr i128 %v1063, 64
  %v1065 = trunc i128 %v1064 to i64
  %v1066 = trunc i128 %v1063 to i64
  %v1067 = xor i64 %v1065, %v1066
  %v1068 = call i64 @llvm.fshl.i64(i64 %v1062, i64 %v1062, i64 7)
  %v1069 = mul i64 %v1068, 6364136223846793005
  %v1070 = xor i64 %v1069, %v1067
  %v1071 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 7), align 16
  %v1072 = lshr i128 %v1071, 64
  %v1073 = trunc i128 %v1072 to i64
  %v1074 = trunc i128 %v1071 to i64
  %v1075 = xor i64 %v1073, %v1074
  %v1076 = call i64 @llvm.fshl.i64(i64 %v1070, i64 %v1070, i64 7)
  %v1077 = mul i64 %v1076, 6364136223846793005
  %v1078 = xor i64 %v1077, %v1075
  %v1079 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 8), align 16
  %v1080 = lshr i128 %v1079, 64
  %v1081 = trunc i128 %v1080 to i64
  %v1082 = trunc i128 %v1079 to i64
  %v1083 = xor i64 %v1081, %v1082
  %v1084 = call i64 @llvm.fshl.i64(i64 %v1078, i64 %v1078, i64 7)
  %v1085 = mul i64 %v1084, 6364136223846793005
  %v1086 = xor i64 %v1085, %v1083
  %v1087 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 9), align 16
  %v1088 = lshr i128 %v1087, 64
  %v1089 = trunc i128 %v1088 to i64
  %v1090 = trunc i128 %v1087 to i64
  %v1091 = xor i64 %v1089, %v1090
  %v1092 = call i64 @llvm.fshl.i64(i64 %v1086, i64 %v1086, i64 7)
  %v1093 = mul i64 %v1092, 6364136223846793005
  %v1094 = xor i64 %v1093, %v1091
  %v1095 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 10), align 16
  %v1096 = lshr i128 %v1095, 64
  %v1097 = trunc i128 %v1096 to i64
  %v1098 = trunc i128 %v1095 to i64
  %v1099 = xor i64 %v1097, %v1098
  %v1100 = call i64 @llvm.fshl.i64(i64 %v1094, i64 %v1094, i64 7)
  %v1101 = mul i64 %v1100, 6364136223846793005
  %v1102 = xor i64 %v1101, %v1099
  %v1103 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 11), align 16
  %v1104 = lshr i128 %v1103, 64
  %v1105 = trunc i128 %v1104 to i64
  %v1106 = trunc i128 %v1103 to i64
  %v1107 = xor i64 %v1105, %v1106
  %v1108 = call i64 @llvm.fshl.i64(i64 %v1102, i64 %v1102, i64 7)
  %v1109 = mul i64 %v1108, 6364136223846793005
  %v1110 = xor i64 %v1109, %v1107
  %v1111 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 12), align 16
  %v1112 = lshr i128 %v1111, 64
  %v1113 = trunc i128 %v1112 to i64
  %v1114 = trunc i128 %v1111 to i64
  %v1115 = xor i64 %v1113, %v1114
  %v1116 = call i64 @llvm.fshl.i64(i64 %v1110, i64 %v1110, i64 7)
  %v1117 = mul i64 %v1116, 6364136223846793005
  %v1118 = xor i64 %v1117, %v1115
  %v1119 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 13), align 16
  %v1120 = lshr i128 %v1119, 64
  %v1121 = trunc i128 %v1120 to i64
  %v1122 = trunc i128 %v1119 to i64
  %v1123 = xor i64 %v1121, %v1122
  %v1124 = call i64 @llvm.fshl.i64(i64 %v1118, i64 %v1118, i64 7)
  %v1125 = mul i64 %v1124, 6364136223846793005
  %v1126 = xor i64 %v1125, %v1123
  %v1127 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 14), align 16
  %v1128 = lshr i128 %v1127, 64
  %v1129 = trunc i128 %v1128 to i64
  %v1130 = trunc i128 %v1127 to i64
  %v1131 = xor i64 %v1129, %v1130
  %v1132 = call i64 @llvm.fshl.i64(i64 %v1126, i64 %v1126, i64 7)
  %v1133 = mul i64 %v1132, 6364136223846793005
  %v1134 = xor i64 %v1133, %v1131
  %v1135 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g4, i64 0, i64 15), align 16
  %v1136 = lshr i128 %v1135, 64
  %v1137 = trunc i128 %v1136 to i64
  %v1138 = trunc i128 %v1135 to i64
  %v1139 = xor i64 %v1137, %v1138
  %v1140 = call i64 @llvm.fshl.i64(i64 %v1134, i64 %v1134, i64 7)
  %v1141 = mul i64 %v1140, 6364136223846793005
  %v1142 = xor i64 %v1141, %v1139
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1142)
  %v1143 = load i33, ptr @g5, align 8
  %v1144 = sext i33 %v1143 to i64
  %v1145 = call i64 @llvm.fshl.i64(i64 %v1142, i64 %v1142, i64 7)
  %v1146 = mul i64 %v1145, 6364136223846793005
  %v1147 = xor i64 %v1146, %v1144
  %v1148 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 1), align 8
  %v1149 = sext i33 %v1148 to i64
  %v1150 = call i64 @llvm.fshl.i64(i64 %v1147, i64 %v1147, i64 7)
  %v1151 = mul i64 %v1150, 6364136223846793005
  %v1152 = xor i64 %v1151, %v1149
  %v1153 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 2), align 8
  %v1154 = sext i33 %v1153 to i64
  %v1155 = call i64 @llvm.fshl.i64(i64 %v1152, i64 %v1152, i64 7)
  %v1156 = mul i64 %v1155, 6364136223846793005
  %v1157 = xor i64 %v1156, %v1154
  %v1158 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 3), align 8
  %v1159 = sext i33 %v1158 to i64
  %v1160 = call i64 @llvm.fshl.i64(i64 %v1157, i64 %v1157, i64 7)
  %v1161 = mul i64 %v1160, 6364136223846793005
  %v1162 = xor i64 %v1161, %v1159
  %v1163 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 4), align 8
  %v1164 = sext i33 %v1163 to i64
  %v1165 = call i64 @llvm.fshl.i64(i64 %v1162, i64 %v1162, i64 7)
  %v1166 = mul i64 %v1165, 6364136223846793005
  %v1167 = xor i64 %v1166, %v1164
  %v1168 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 5), align 8
  %v1169 = sext i33 %v1168 to i64
  %v1170 = call i64 @llvm.fshl.i64(i64 %v1167, i64 %v1167, i64 7)
  %v1171 = mul i64 %v1170, 6364136223846793005
  %v1172 = xor i64 %v1171, %v1169
  %v1173 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 6), align 8
  %v1174 = sext i33 %v1173 to i64
  %v1175 = call i64 @llvm.fshl.i64(i64 %v1172, i64 %v1172, i64 7)
  %v1176 = mul i64 %v1175, 6364136223846793005
  %v1177 = xor i64 %v1176, %v1174
  %v1178 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 7), align 8
  %v1179 = sext i33 %v1178 to i64
  %v1180 = call i64 @llvm.fshl.i64(i64 %v1177, i64 %v1177, i64 7)
  %v1181 = mul i64 %v1180, 6364136223846793005
  %v1182 = xor i64 %v1181, %v1179
  %v1183 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 8), align 8
  %v1184 = sext i33 %v1183 to i64
  %v1185 = call i64 @llvm.fshl.i64(i64 %v1182, i64 %v1182, i64 7)
  %v1186 = mul i64 %v1185, 6364136223846793005
  %v1187 = xor i64 %v1186, %v1184
  %v1188 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 9), align 8
  %v1189 = sext i33 %v1188 to i64
  %v1190 = call i64 @llvm.fshl.i64(i64 %v1187, i64 %v1187, i64 7)
  %v1191 = mul i64 %v1190, 6364136223846793005
  %v1192 = xor i64 %v1191, %v1189
  %v1193 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 10), align 8
  %v1194 = sext i33 %v1193 to i64
  %v1195 = call i64 @llvm.fshl.i64(i64 %v1192, i64 %v1192, i64 7)
  %v1196 = mul i64 %v1195, 6364136223846793005
  %v1197 = xor i64 %v1196, %v1194
  %v1198 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 11), align 8
  %v1199 = sext i33 %v1198 to i64
  %v1200 = call i64 @llvm.fshl.i64(i64 %v1197, i64 %v1197, i64 7)
  %v1201 = mul i64 %v1200, 6364136223846793005
  %v1202 = xor i64 %v1201, %v1199
  %v1203 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 12), align 8
  %v1204 = sext i33 %v1203 to i64
  %v1205 = call i64 @llvm.fshl.i64(i64 %v1202, i64 %v1202, i64 7)
  %v1206 = mul i64 %v1205, 6364136223846793005
  %v1207 = xor i64 %v1206, %v1204
  %v1208 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 13), align 8
  %v1209 = sext i33 %v1208 to i64
  %v1210 = call i64 @llvm.fshl.i64(i64 %v1207, i64 %v1207, i64 7)
  %v1211 = mul i64 %v1210, 6364136223846793005
  %v1212 = xor i64 %v1211, %v1209
  %v1213 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 14), align 8
  %v1214 = sext i33 %v1213 to i64
  %v1215 = call i64 @llvm.fshl.i64(i64 %v1212, i64 %v1212, i64 7)
  %v1216 = mul i64 %v1215, 6364136223846793005
  %v1217 = xor i64 %v1216, %v1214
  %v1218 = load i33, ptr getelementptr inbounds ([16 x i33], ptr @g5, i64 0, i64 15), align 8
  %v1219 = sext i33 %v1218 to i64
  %v1220 = call i64 @llvm.fshl.i64(i64 %v1217, i64 %v1217, i64 7)
  %v1221 = mul i64 %v1220, 6364136223846793005
  %v1222 = xor i64 %v1221, %v1219
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1222)
  ret i32 0
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

declare i32 @printf(ptr, ...)

define double @f2(i128 %p0, i1 %p1, i64 %p2, i128 %p4) {
entry:
  %v300 = trunc i128 %p4 to i32
  %v302 = urem i32 %v300, -1
  store i32 %v302, ptr @g1, align 4
  ret double 0.000000e+00
}

attributes #0 = { alwaysinline }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { noinline }
