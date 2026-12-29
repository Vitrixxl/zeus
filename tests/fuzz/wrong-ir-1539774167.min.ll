; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-17/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-17/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [8 x i1] [i1 false, i1 true, i1 true, i1 false, i1 true, i1 false, i1 true, i1 true]
@g1 = global [16 x i1] [i1 true, i1 true, i1 true, i1 true, i1 true, i1 true, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true, i1 true, i1 true, i1 true, i1 false]
@g2 = global [8 x i8] c"\FF`\02\7F\80H\10`"
@g3 = global [4 x i7] [i7 4, i7 -64, i7 2, i7 -64]
@g4 = global [32 x double] [double 0.000000e+00, double 5.000000e-01, double -7.250000e+00, double 1.000000e+06, double 5.000000e-01, double 0.000000e+00, double 1.000000e+06, double -7.250000e+00, double 1.000000e+00, double 0.000000e+00, double 0.000000e+00, double 1.000000e+00, double 3.000000e+00, double -0.000000e+00, double 0.000000e+00, double -0.000000e+00, double 5.000000e-01, double -7.250000e+00, double -7.250000e+00, double 1.024000e+03, double 3.000000e+00, double 1.000000e+06, double -0.000000e+00, double 1.024000e+03, double 1.000000e+00, double 1.000000e+00, double 1.000000e+06, double 0.000000e+00, double 5.000000e-01, double 1.000000e+00, double 3.000000e+00, double 1.024000e+03]
@g5 = global [4 x double] [double -7.250000e+00, double -0.000000e+00, double 3.000000e+00, double -7.250000e+00]
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: noinline
define i48 @f0(i16 %p0, double %p1, i32 %p2, double %p3) #0 {
entry:
  %v1 = zext i32 %p2 to i63
  %v2 = call i63 @llvm.uadd.sat.i63(i63 %v1, i63 4491359348629914403)
  %v3 = zext i63 %v1 to i64
  %v4 = and i64 %v3, 7
  %v5 = getelementptr inbounds i1, ptr @g0, i64 %v4
  %v6 = load i1, ptr %v5, align 1
  %v7 = fmul double 1.000000e+00, %p3
  %v8 = and i64 %v3, 63
  %v9 = lshr i64 %v3, %v8
  %v10 = and i32 %p2, 15
  switch i32 %v10, label %b12 [
    i32 14, label %b13
    i32 3, label %b14
    i32 13, label %b13
    i32 4, label %b14
    i32 8, label %b13
    i32 1, label %b14
  ]

b13:                                              ; preds = %entry, %entry, %entry
  %v15 = trunc i63 %v2 to i16
  %v16 = sitofp i16 %v15 to float
  %v17 = fadd float 3.000000e+00, %v16
  %v18 = fmul float %v17, -0.000000e+00
  %v19 = icmp ugt i1 %v6, %v6
  %v20 = zext i1 %v19 to i8
  %v21 = select i1 %v19, i8 127, i8 %v20
  br label %b11

b14:                                              ; preds = %entry, %entry, %entry
  %v22 = or i64 %v3, %v9
  br label %b11

b12:                                              ; preds = %entry
  %v23 = add i32 %p2, %p2
  %v24 = trunc i32 %p2 to i7
  %v25 = call i7 @llvm.ctpop.i7(i7 %v24)
  br label %b11

b11:                                              ; preds = %b12, %b14, %b13
  %v26 = phi float [ %v16, %b13 ], [ 0.000000e+00, %b14 ], [ 1.024000e+03, %b12 ]
  %v27 = phi i8 [ 127, %b13 ], [ -128, %b14 ], [ -1, %b12 ]
  %v28 = phi i1 [ %v19, %b13 ], [ %v6, %b14 ], [ %v6, %b12 ]
  %v29 = and i64 %v3, 15
  %v30 = getelementptr inbounds i1, ptr @g1, i64 %v29
  store i1 false, ptr %v30, align 1
  %v33 = zext i1 %v6 to i5
  br label %b31

b31:                                              ; preds = %b45, %b11
  %i34 = phi i16 [ 0, %b11 ], [ %v68, %b45 ]
  %c35 = phi i5 [ %v33, %b11 ], [ %v33, %b45 ]
  %c36 = phi double [ %p1, %b11 ], [ %v40, %b45 ]
  %c37 = phi i63 [ %v1, %b11 ], [ %c37, %b45 ]
  %v38 = trunc i32 %p2 to i16
  %v39 = sitofp i16 %v38 to float
  %v40 = fdiv double 5.000000e-01, %p3
  %v41 = fsub float %v26, %v39
  %v42 = fcmp olt double %p3, %v40
  %v43 = select i1 %v42, double %p3, double -1.500000e+00
  %v46 = and i16 %v38, 7
  %v47 = or i16 %v46, 1
  %v48 = mul i16 %v47, 2
  br label %b44

b44:                                              ; preds = %b44, %b31
  %i49 = phi i16 [ 0, %b31 ], [ %v59, %b44 ]
  %c50 = phi double [ %v40, %b31 ], [ %p3, %b44 ]
  %v51 = and i64 %v9, 31
  %v52 = getelementptr inbounds double, ptr @g4, i64 %v51
  store double %c50, ptr %v52, align 8
  %v53 = and i64 562949953421312, 63
  %v54 = shl i64 %v3, %v53
  %v55 = and i64 %v3, 3
  %v56 = getelementptr inbounds i7, ptr @g3, i64 %v55
  %v57 = trunc i64 %v54 to i7
  store i7 %v57, ptr %v56, align 1
  %v58 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 5), align 1
  %v59 = add i16 %i49, 2
  %v60 = icmp ne i16 %v59, %v48
  br i1 %v60, label %b44, label %b45

b45:                                              ; preds = %b44
  %v61 = phi i1 [ %v42, %b44 ]
  %v62 = phi i64 [ %v3, %b44 ]
  %v63 = fadd double %c36, %v43
  %v64 = fmul float %v41, %v26
  %v65 = zext i16 %i34 to i48
  %v66 = icmp sge i48 %v65, %v65
  %v67 = select i1 %v66, i32 %p2, i32 %p2
  %v68 = add i16 %i34, 2
  %v69 = icmp ne i16 %v68, 64
  br i1 %v69, label %b31, label %b32

b32:                                              ; preds = %b45
  %v70 = phi double [ %v40, %b45 ]
  %v71 = phi i16 [ %p0, %b45 ]
  %v72 = fdiv double %v70, %p3
  %v73 = zext i63 %v2 to i128
  %v74 = icmp uge i128 %v73, %v73
  %v75 = select i1 %v74, i128 %v73, i128 %v73
  %v76 = call i32 @llvm.fptoui.sat.i32.f32(float %v26)
  %v77 = fdiv double %v72, %p3
  %v78 = trunc i64 %v9 to i16
  %v79 = sitofp i16 %v78 to double
  %v80 = load double, ptr getelementptr inbounds ([4 x double], ptr @g5, i64 0, i64 2), align 8
  %v81 = add i64 -7762715355285652575, %v3
  %v82 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %v81, i64 -9223372036854775808)
  %v83 = extractvalue { i64, i1 } %v82, 0
  %v84 = extractvalue { i64, i1 } %v82, 1
  %v85 = fdiv double %v72, %p1
  %v86 = call double @llvm.ceil.f64(double %v79)
  br i1 %v6, label %b87, label %b88

b87:                                              ; preds = %b32
  %v90 = and i64 %v83, 15
  %v91 = getelementptr inbounds i1, ptr @g1, i64 %v90
  store i1 %v74, ptr %v91, align 1
  %v92 = mul i16 %v78, %p0
  %v93 = fcmp one float %v26, %v26
  %v94 = select i1 %v93, float %v26, float %v26
  br label %b89

b88:                                              ; preds = %b32
  %v95 = fptrunc double 1.000000e+06 to float
  br label %b89

b89:                                              ; preds = %b88, %b87
  %v96 = phi i16 [ %v71, %b87 ], [ %v78, %b88 ]
  %v97 = phi i16 [ %v92, %b87 ], [ %p0, %b88 ]
  %v98 = trunc i8 %v27 to i7
  %v99 = lshr i7 %v98, 2
  %v100 = lshr i7 %v98, 2
  %v101 = add nuw i7 %v99, %v100
  %v102 = sub nsw i7 %v99, %v100
  %v103 = fptrunc double %v79 to float
  %v104 = fadd double %v86, %v79
  %v105 = add i128 67108864, %v75
  %v106 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 1), align 1
  br i1 %v84, label %b107, label %b108

b107:                                             ; preds = %b89
  %v110 = sext i16 %v71 to i48
  %v111 = and i48 536870912, 31
  %v112 = ashr i48 %v110, %v111
  %v113 = sub i32 %v76, %p2
  %v114 = add i32 %p2, %p2
  %v115 = fptrunc double %v85 to float
  %v118 = and i32 %v114, 7
  %v119 = or i32 %v118, 1
  %v120 = mul i32 %v119, 1
  br label %b116

b116:                                             ; preds = %b116, %b107
  %i121 = phi i32 [ 0, %b107 ], [ %v127, %b116 ]
  %c122 = phi float [ %v103, %b107 ], [ %c122, %b116 ]
  %c123 = phi double [ %v86, %b107 ], [ %v79, %b116 ]
  %c124 = phi double [ %v85, %b107 ], [ %v104, %b116 ]
  %c125 = phi i64 [ %v3, %b107 ], [ 0, %b116 ]
  %v126 = fmul float %v103, %v26
  %v127 = add i32 %i121, 1
  %v128 = icmp ne i32 %v127, %v120
  br i1 %v128, label %b116, label %b117

b117:                                             ; preds = %b116
  %v129 = phi double [ %v104, %b116 ]
  %v130 = phi float [ %c122, %b116 ]
  br label %b109

b108:                                             ; preds = %b89
  %v131 = and i64 %v9, 3
  %v132 = getelementptr inbounds double, ptr @g5, i64 %v131
  %v133 = load double, ptr %v132, align 8
  %v134 = fcmp ule double %v86, %v86
  %v135 = select i1 %v134, double 5.000000e-01, double %v85
  br label %b109

b109:                                             ; preds = %b108, %b117
  %v136 = phi i48 [ %v110, %b117 ], [ 32768, %b108 ]
  ret i48 %v136
}

; Function Attrs: alwaysinline
define i64 @f1(double %p0, i17 %p1, double %p2, i17 %p3, i32 %p4, float %p5, double %p6) #1 {
entry:
  %v137 = add i17 %p1, -1
  %v138 = trunc i17 %v137 to i1
  br i1 %v138, label %b139, label %b140

b139:                                             ; preds = %entry
  %v142 = trunc i32 %p4 to i16
  %v143 = call i48 @f0(i16 %v142, double %p2, i32 %p4, double %p2)
  %v144 = fcmp ult double %p2, %p2
  %v145 = sext i17 %p1 to i128
  %v146 = select i1 %v144, i128 -1, i128 %v145
  %v147 = and i64 1073741824, 3
  %v148 = getelementptr inbounds double, ptr @g5, i64 %v147
  %v149 = load double, ptr %v148, align 8
  br label %b141

b140:                                             ; preds = %entry
  %v150 = fmul double -1.500000e+00, %p6
  %v151 = fadd double %v150, %p0
  br label %b141

b141:                                             ; preds = %b140, %b139
  %v152 = phi double [ %v149, %b139 ], [ %v150, %b140 ]
  %v153 = phi i128 [ %v146, %b139 ], [ -209179870167192171, %b140 ]
  %v154 = phi i128 [ %v146, %b139 ], [ -8943281826125656173, %b140 ]
  %v155 = fadd float %p5, %p5
  %v156 = fcmp oeq double %p6, %p6
  %v157 = trunc i17 %v137 to i16
  %v158 = select i1 %v156, i16 %v157, i16 %v157
  %v161 = zext i17 %p1 to i64
  %v162 = and i64 %v161, 7
  %v163 = or i64 %v162, 1
  %v164 = mul i64 %v163, 1
  br label %b159

b159:                                             ; preds = %b159, %b141
  %i165 = phi i64 [ 0, %b141 ], [ %v170, %b159 ]
  %c166 = phi float [ %p5, %b141 ], [ %v155, %b159 ]
  %c167 = phi i32 [ %p4, %b141 ], [ %c167, %b159 ]
  %v168 = and i64 %v161, 15
  %v169 = getelementptr inbounds i1, ptr @g1, i64 %v168
  store i1 %v138, ptr %v169, align 1
  %v170 = add i64 %i165, 1
  %v171 = icmp ult i64 %v170, %v164
  br i1 %v171, label %b159, label %b160

b160:                                             ; preds = %b159
  %v172 = phi i32 [ %c167, %b159 ]
  %v173 = and i64 -1, 7
  %v174 = getelementptr inbounds i8, ptr @g2, i64 %v173
  %v175 = load i8, ptr %v174, align 1
  %v176 = sub i1 %v138, %v156
  %v177 = fcmp olt double %p6, %p2
  %v178 = select i1 %v177, double %p2, double %p2
  %v179 = fadd float %p5, %p5
  %v180 = sext i17 %v137 to i64
  %v181 = and i64 %v180, 3
  %v182 = getelementptr inbounds i7, ptr @g3, i64 %v181
  %v183 = trunc i16 %v157 to i7
  store i7 %v183, ptr %v182, align 1
  %v184 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 13), align 8
  %v187 = and i64 %v180, 7
  %v188 = or i64 %v187, 1
  %v189 = mul i64 %v188, 1
  br label %b185

b185:                                             ; preds = %b197, %b160
  %i190 = phi i64 [ 0, %b160 ], [ %v211, %b197 ]
  %c191 = phi float [ -7.250000e+00, %b160 ], [ %v179, %b197 ]
  %c192 = phi double [ -1.500000e+00, %b160 ], [ %c192, %b197 ]
  %c193 = phi i32 [ %p4, %b160 ], [ %c193, %b197 ]
  %c194 = phi float [ 1.024000e+03, %b160 ], [ %v179, %b197 ]
  br i1 %v138, label %b195, label %b196

b195:                                             ; preds = %b185
  %v198 = fcmp olt double %v152, %v178
  %v199 = select i1 %v198, double 3.000000e+00, double %v184
  br label %b197

b196:                                             ; preds = %b185
  %v200 = icmp eq i32 %v172, %p4
  br label %b197

b197:                                             ; preds = %b196, %b195
  %v201 = phi i1 [ %v198, %b195 ], [ %v177, %b196 ]
  %v202 = fdiv float %v179, %c191
  %v203 = and i64 %v180, 7
  %v204 = getelementptr inbounds i1, ptr @g0, i64 %v203
  store i1 false, ptr %v204, align 1
  %v205 = sub i8 %v175, 3
  %v206 = icmp eq i7 %v183, %v183
  %v207 = select i1 %v206, i7 %v183, i7 63
  %v208 = and i64 %v180, 7
  %v209 = getelementptr inbounds i8, ptr @g2, i64 %v208
  %v210 = load i8, ptr %v209, align 1
  %v211 = add i64 %i190, 1
  %v212 = icmp ne i64 %v211, %v189
  br i1 %v212, label %b185, label %b186

b186:                                             ; preds = %b197
  %v213 = phi i8 [ %v205, %b197 ]
  %v214 = phi float [ %c191, %b197 ]
  %v215 = and i64 %v180, 3
  %v216 = getelementptr inbounds double, ptr @g5, i64 %v215
  store double %p2, ptr %v216, align 8
  %v217 = and i64 %v180, 7
  %v218 = getelementptr inbounds i1, ptr @g0, i64 %v217
  %v219 = load i1, ptr %v218, align 1
  %v220 = call double @llvm.round.f64(double %v178)
  %v221 = sub i8 %v213, %v175
  %v222 = udiv i32 %p4, 1432059626
  %v223 = and i64 %v180, 3
  %v224 = getelementptr inbounds double, ptr @g5, i64 %v223
  store double %v178, ptr %v224, align 8
  %v225 = icmp ne i32 %p4, %v222
  %v226 = select i1 %v225, i32 %v172, i32 %v172
  %v227 = call double @llvm.fabs.f64(double %v220)
  %v228 = call double @llvm.sqrt.f64(double %v227)
  %v229 = and i64 %v180, 3
  %v230 = getelementptr inbounds i7, ptr @g3, i64 %v229
  %v231 = load i7, ptr %v230, align 1
  %v232 = and i32 %p4, 31
  %v233 = lshr i32 %v222, %v232
  %v234 = lshr i16 %v157, 2
  %v235 = lshr i16 %v157, 2
  %v236 = add nuw i16 %v234, %v235
  %v237 = sub nsw i16 %v234, %v235
  %v238 = sub i64 %v180, %v180
  %v239 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 18), align 8
  %v240 = fmul double %v220, %v184
  br i1 %v177, label %b241, label %b242

b241:                                             ; preds = %b186
  %v244 = and i64 %v180, 31
  %v245 = getelementptr inbounds double, ptr @g4, i64 %v244
  store double %v220, ptr %v245, align 8
  %v246 = fcmp oge double %v239, %v228
  %v247 = call i48 @f0(i16 %v157, double %v239, i32 %v222, double %v239)
  %v248 = call float @llvm.floor.f32(float %p5)
  br label %b243

b242:                                             ; preds = %b186
  %v249 = icmp eq i64 %v180, %v180
  %v250 = select i1 %v249, i64 %v238, i64 %v238
  br label %b243

b243:                                             ; preds = %b242, %b241
  %v251 = phi float [ %v248, %b241 ], [ %v179, %b242 ]
  %v252 = phi float [ %v214, %b241 ], [ %v214, %b242 ]
  %v253 = phi i1 [ false, %b241 ], [ %v249, %b242 ]
  %v254 = fmul double %v228, %v220
  %v255 = fdiv double 1.000000e+00, %v228
  %v256 = icmp ult i32 0, %v226
  store i8 %v221, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 4), align 1
  %v257 = and i64 %v238, 3
  %v258 = getelementptr inbounds double, ptr @g5, i64 %v257
  store double 1.000000e+00, ptr %v258, align 8
  %v259 = call i64 @llvm.fshl.i64(i64 %v180, i64 %v180, i64 %v238)
  %v260 = and i1 %v177, %v256
  %v261 = load i8, ptr @g2, align 1
  %v262 = and i64 %v259, 3
  %v263 = getelementptr inbounds i7, ptr @g3, i64 %v262
  %v264 = load i7, ptr %v263, align 1
  %v265 = icmp uge i128 %v154, %v154
  %v266 = and i64 %v180, 3
  %v267 = getelementptr inbounds double, ptr @g5, i64 %v266
  %v268 = load double, ptr %v267, align 8
  br i1 %v256, label %b269, label %b270

b269:                                             ; preds = %b243
  %v272 = fcmp one double -0.000000e+00, -1.500000e+00
  %v273 = select i1 %v272, double -7.250000e+00, double %v240
  br label %b271

b270:                                             ; preds = %b243
  br label %b271

b271:                                             ; preds = %b270, %b269
  %v274 = phi double [ %v273, %b269 ], [ %v268, %b270 ]
  %v275 = phi double [ %v268, %b269 ], [ %v255, %b270 ]
  %v276 = phi double [ %v255, %b269 ], [ %v268, %b270 ]
  ret i64 %v259
}

; Function Attrs: noinline
define i16 @f2(i64 %p0, i33 %p1, i32 %p2, i32 %p3, i48 %p4, double %p5) #0 {
entry:
  %v277 = zext i33 %p1 to i128
  %v278 = and i128 %v277, 127
  %v279 = lshr i128 9223372036854775807, %v278
  %v282 = and i64 %p0, 7
  %v283 = or i64 %v282, 1
  %v284 = mul i64 %v283, 3
  br label %b280

b280:                                             ; preds = %b280, %entry
  %i285 = phi i64 [ 0, %entry ], [ %v292, %b280 ]
  %c286 = phi i32 [ 384069935, %entry ], [ %c286, %b280 ]
  %c287 = phi i64 [ %p0, %entry ], [ %i285, %b280 ]
  %v288 = mul i64 %p0, -9223372036854775808
  %v289 = trunc i64 %c287 to i7
  %v290 = and i7 %v289, 3
  %v291 = ashr i7 %v289, %v290
  %v292 = add i64 %i285, 3
  %v293 = icmp ult i64 %v292, %v284
  br i1 %v293, label %b280, label %b281

b281:                                             ; preds = %b280
  %v294 = phi i7 [ 26, %b280 ]
  %v295 = phi i32 [ -1, %b280 ]
  %v296 = phi i64 [ %i285, %b280 ]
  %v297 = sext i7 %v294 to i8
  %v298 = mul i8 %v297, -128
  %v299 = trunc i32 %p3 to i24
  %v300 = sext i7 %v294 to i16
  %v301 = and i16 17504, %v300
  %v302 = uitofp i16 %v300 to float
  %v303 = call i64 @f1(double %p5, i17 1, double %p5, i17 16384, i32 %v295, float %v302, double %p5)
  %v304 = or i64 18014398509481984, 1
  %v305 = udiv i64 %v303, %v304
  %v306 = or i64 %v296, %v305
  %v307 = and i7 %v294, 3
  %v308 = shl i7 %v294, %v307
  %v309 = or i32 %p3, %v295
  %v310 = mul i32 %p3, %p2
  %v311 = fneg float %v302
  %v312 = and i8 %v298, 7
  %v313 = ashr i8 %v297, %v312
  %v314 = fmul double %p5, %p5
  %v315 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 27), align 8
  %v316 = call i128 @llvm.fshr.i128(i128 %v279, i128 %v279, i128 %v279)
  %v317 = fmul float %v302, %v302
  %v318 = sub i33 %p1, %p1
  %v319 = mul i64 %v305, 3
  %v320 = call i8 @llvm.fptosi.sat.i8.f64(double %v315)
  %v321 = and i64 %p0, 31
  %v322 = getelementptr inbounds double, ptr @g4, i64 %v321
  %v323 = load double, ptr %v322, align 8
  %v324 = call i48 @f0(i16 %v300, double %v314, i32 %v295, double %v323)
  %v325 = call i128 @llvm.smax.i128(i128 %v279, i128 %v316)
  %v326 = call double @llvm.fma.f64(double 5.000000e-01, double %v315, double %v315)
  %v327 = fmul float %v317, %v302
  %v328 = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %v310, i32 %p3)
  %v329 = extractvalue { i32, i1 } %v328, 0
  %v330 = extractvalue { i32, i1 } %v328, 1
  %v331 = call double @llvm.fma.f64(double %v326, double %v315, double %v314)
  %v332 = and i64 0, 7
  %v333 = getelementptr inbounds i1, ptr @g0, i64 %v332
  %v334 = load i1, ptr %v333, align 1
  store i1 %v334, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 2), align 1
  %v335 = and i64 %v305, 3
  %v336 = getelementptr inbounds double, ptr @g5, i64 %v335
  store double %v331, ptr %v336, align 8
  br i1 %v334, label %b337, label %b339

b337:                                             ; preds = %b281
  %v340 = and i64 %v306, 31
  %v341 = getelementptr inbounds double, ptr @g4, i64 %v340
  %v342 = load double, ptr %v341, align 8
  %v343 = call i16 @llvm.fptosi.sat.i16.f64(double %v326)
  %v344 = fneg double %v326
  %v345 = and i64 -9223372036854775808, 3
  %v346 = getelementptr inbounds double, ptr @g5, i64 %v345
  %v347 = load double, ptr %v346, align 8
  br label %b339

b339:                                             ; preds = %b337, %b281
  %v348 = phi double [ %v323, %b281 ], [ %v342, %b337 ]
  %v349 = add i64 %v319, %v305
  %v350 = and i1 %v330, false
  %v351 = shl i1 false, %v350
  %v352 = call float @llvm.roundeven.f32(float %v317)
  %v353 = and i32 %v295, %v309
  %v354 = trunc i64 %v303 to i17
  %v355 = call i64 @f1(double %v348, i17 %v354, double %v348, i17 %v354, i32 %v310, float %v302, double %v314)
  %v356 = call float @llvm.fabs.f32(float %v352)
  %v357 = call float @llvm.sqrt.f32(float %v356)
  %v358 = and i32 %v329, 31
  %v359 = ashr i32 %v329, %v358
  %v360 = call i64 @f1(double %v326, i17 %v354, double %v323, i17 %v354, i32 %p3, float %v357, double %v323)
  %v361 = fdiv double %v331, %v315
  %v362 = fdiv double %v348, %v331
  %v363 = fadd float %v302, %v311
  br i1 false, label %b364, label %b365

b364:                                             ; preds = %b339
  %v367 = or i128 %v277, %v325
  %v368 = call float @llvm.fabs.f32(float %v317)
  %v369 = call float @llvm.sqrt.f32(float %v368)
  %v370 = fadd double 1.000000e+06, 1.000000e+00
  br label %b366

b365:                                             ; preds = %b339
  %v371 = lshr i128 %v325, 2
  %v372 = lshr i128 %v279, 2
  %v373 = add nuw nsw i128 %v371, %v372
  %v374 = sub nsw i128 %v371, %v372
  %v375 = icmp eq i64 9223372036854775807, %v306
  %v376 = and i64 %v349, 31
  %v377 = getelementptr inbounds double, ptr @g4, i64 %v376
  store double %v361, ptr %v377, align 8
  br label %b366

b366:                                             ; preds = %b365, %b364
  %v378 = phi i128 [ %v325, %b364 ], [ %v373, %b365 ]
  %v379 = phi float [ %v369, %b364 ], [ -0.000000e+00, %b365 ]
  %v380 = or i32 %v353, %v310
  %v381 = and i32 %v310, %v329
  br i1 %v334, label %b382, label %b384

b382:                                             ; preds = %b366
  %v385 = or i24 %v299, 1
  %v386 = lshr i24 %v299, 1
  %v387 = sdiv i24 %v386, %v385
  %v388 = fmul double -7.250000e+00, %v361
  br label %b384

b384:                                             ; preds = %b382, %b366
  %v389 = phi double [ %v361, %b366 ], [ %v362, %b382 ]
  %v390 = phi i24 [ %v299, %b366 ], [ %v299, %b382 ]
  %v391 = phi i24 [ %v299, %b366 ], [ %v299, %b382 ]
  %v392 = or i32 %v381, %v381
  %v393 = xor i128 %v325, %v325
  %v394 = and i64 %v303, 7
  %v395 = getelementptr inbounds i1, ptr @g0, i64 %v394
  %v396 = load i1, ptr %v395, align 1
  %v397 = add i16 %v300, %v300
  %v398 = fmul double %v362, %v348
  br i1 %v351, label %b399, label %b401

b399:                                             ; preds = %b384
  %v402 = sub i64 -1, %v349
  %v403 = sub i17 %v354, %v354
  %v404 = icmp eq i32 %v359, %v310
  %v405 = select i1 %v404, i128 %v325, i128 %v316
  %v406 = and i64 %v402, 3
  %v407 = getelementptr inbounds double, ptr @g5, i64 %v406
  %v408 = load double, ptr %v407, align 8
  %v409 = xor i128 %v378, %v405
  br label %b401

b401:                                             ; preds = %b399, %b384
  %v410 = phi i64 [ %v355, %b384 ], [ %v360, %b399 ]
  %v411 = phi i128 [ %v325, %b384 ], [ %v405, %b399 ]
  %v412 = phi double [ %v362, %b384 ], [ %v398, %b399 ]
  %v413 = add i32 %v392, %v381
  %v414 = call i48 @f0(i16 27471, double %v398, i32 %v413, double %v412)
  %v415 = call float @llvm.trunc.f32(float %v352)
  %v416 = fcmp ogt double %v389, %v362
  %v417 = select i1 %v416, double %v348, double %v362
  %v418 = and i64 %v410, 7
  %v419 = getelementptr inbounds i1, ptr @g0, i64 %v418
  store i1 %v334, ptr %v419, align 1
  %v420 = sub i32 %v381, %v392
  %v421 = urem i32 %v329, 487844206
  %v422 = lshr i16 %v300, 2
  %v423 = lshr i16 %v397, 2
  %v424 = add nsw i16 %v422, %v423
  %v425 = sub nsw i16 %v422, %v423
  %v426 = or i7 61, -1
  %v427 = add i64 %v360, %v355
  %v428 = and i64 %p0, 3
  %v429 = getelementptr inbounds double, ptr @g5, i64 %v428
  %v430 = load double, ptr %v429, align 8
  %v431 = and i32 %v392, 31
  %v432 = ashr i32 %v392, %v431
  %v433 = icmp ugt i64 %v355, %v427
  %v434 = call i64 @llvm.fptosi.sat.i64.f32(float %v327)
  %v435 = fadd double %v430, %v417
  %v436 = call i64 @f1(double %v417, i17 %v354, double %v417, i17 %v354, i32 1, float %v379, double %v412)
  %v437 = icmp sle i24 %v390, %v299
  %v438 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 25), align 8
  %v439 = call i16 @llvm.fptosi.sat.i16.f64(double %v438)
  %v440 = call i48 @f0(i16 %v439, double %v438, i32 %v420, double %v430)
  %v441 = call i64 @f1(double %v417, i17 %v354, double %v417, i17 %v354, i32 %v432, float %v415, double %v430)
  %v442 = and i1 %v437, %v433
  %v443 = fadd float %v363, %v415
  %v444 = fadd double 5.000000e-01, %v435
  %v445 = and i64 %v434, 15
  %v446 = getelementptr inbounds i1, ptr @g1, i64 %v445
  %v447 = load i1, ptr %v446, align 1
  %v448 = and i1 %v433, %v447
  %v449 = sub i32 2, %v432
  %v450 = and i64 %v441, 63
  %v451 = ashr i64 %v427, %v450
  %v452 = call i64 @llvm.smax.i64(i64 %v305, i64 %v436)
  %v453 = fadd float 3.000000e+00, %v327
  %v454 = sub i64 %v296, 1
  %v455 = xor i32 %v449, %v421
  %v456 = sub i64 %v436, %v427
  %v457 = sub i32 %v359, 2147483647
  %v458 = fdiv double %v323, 3.000000e+00
  %v459 = icmp sle i32 -1, %v457
  %v460 = select i1 %v459, i32 %p3, i32 %v455
  %v461 = trunc i128 %v325 to i16
  %v462 = sitofp i16 %v461 to float
  %v463 = fadd float %v453, %v462
  %v464 = trunc i64 %v452 to i32
  %v465 = call double @llvm.fabs.f64(double %v438)
  %v466 = mul i7 %v294, %v426
  %v467 = fptrunc double %v430 to float
  %v468 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 23), align 8
  %v469 = fadd double 1.000000e+00, %v468
  %v470 = fmul double %v458, %v458
  %v471 = sub i32 %v460, %v464
  %v472 = call i32 @llvm.ctpop.i32(i32 %v460)
  %v473 = and i64 %v451, 3
  %v474 = getelementptr inbounds double, ptr @g5, i64 %v473
  store double -7.250000e+00, ptr %v474, align 8
  br i1 %v437, label %b475, label %b476

b475:                                             ; preds = %b401
  br label %b477

b476:                                             ; preds = %b401
  br label %b477

b477:                                             ; preds = %b476, %b475
  %v478 = phi i32 [ %v472, %b475 ], [ -2147483648, %b476 ]
  %v479 = phi i32 [ %v472, %b475 ], [ %v472, %b476 ]
  ret i16 %v439
}

define i24 @f3(double %p0, double %p1) {
entry:
  %v480 = add i128 -9223372036854775808, -9223372036854775808
  %v481 = trunc i128 %v480 to i16
  %v482 = uitofp i16 %v481 to float
  %v483 = call float @llvm.fabs.f32(float %v482)
  %v484 = fmul float %v482, %v483
  %v485 = fadd double %p1, %p0
  %v486 = trunc i16 %v481 to i1
  %v487 = and i1 %v486, false
  %v488 = lshr i1 %v486, %v487
  %v489 = trunc i128 %v480 to i32
  %v490 = call i32 @llvm.ssub.sat.i32(i32 %v489, i32 -1)
  %v491 = lshr i32 %v490, 2
  %v492 = lshr i32 -2147483648, 2
  %v493 = add nuw nsw i32 %v491, %v492
  %v494 = sub nsw i32 %v491, %v492
  %v495 = fcmp uno double %p0, %p0
  %v496 = fsub double 0.000000e+00, %v485
  %v497 = zext i16 %v481 to i64
  %v498 = add i64 2, %v497
  %v499 = trunc i16 %v481 to i8
  %v500 = and i8 %v499, 15
  switch i8 %v500, label %b502 [
    i8 6, label %b503
    i8 2, label %b503
    i8 0, label %b503
    i8 9, label %b503
    i8 3, label %b503
    i8 11, label %b503
    i8 15, label %b503
  ]

b503:                                             ; preds = %entry, %entry, %entry, %entry, %entry, %entry, %entry
  %v504 = and i64 %v498, 15
  %v505 = getelementptr inbounds i1, ptr @g1, i64 %v504
  store i1 %v495, ptr %v505, align 1
  %v506 = and i16 %v481, 15
  switch i16 %v506, label %b508 [
    i16 0, label %b509
    i16 6, label %b510
    i16 8, label %b509
    i16 14, label %b510
    i16 7, label %b509
    i16 12, label %b510
    i16 9, label %b509
    i16 5, label %b510
  ]

b509:                                             ; preds = %b503, %b503, %b503, %b503
  %v511 = and i64 %v498, 31
  %v512 = getelementptr inbounds double, ptr @g4, i64 %v511
  %v513 = load double, ptr %v512, align 8
  br label %b507

b510:                                             ; preds = %b503, %b503, %b503, %b503
  %v514 = fsub float %v484, %v482
  %v515 = zext i32 %v490 to i63
  %v516 = icmp slt i63 %v515, %v515
  %v517 = select i1 %v516, i63 %v515, i63 1
  br label %b507

b508:                                             ; preds = %b503
  %v518 = fneg double %v496
  br label %b507

b507:                                             ; preds = %b508, %b510, %b509
  %v519 = phi double [ %v513, %b509 ], [ %v496, %b510 ], [ %v518, %b508 ]
  %v520 = trunc i64 %v497 to i48
  %v521 = and i48 %v520, %v520
  br label %b501

b502:                                             ; preds = %entry
  %v522 = fdiv float %v482, %v482
  %v523 = fcmp ugt double %p1, %p1
  br label %b501

b501:                                             ; preds = %b502, %b507
  %v524 = phi i48 [ %v520, %b507 ], [ 34359738368, %b502 ]
  %v525 = phi i48 [ %v520, %b507 ], [ 2048, %b502 ]
  %v526 = and i32 8388608, %v490
  %v527 = and i64 %v497, 7
  %v528 = getelementptr inbounds i8, ptr @g2, i64 %v527
  store i8 %v499, ptr %v528, align 1
  %v529 = and i8 %v499, 15
  switch i8 %v529, label %b531 [
    i8 0, label %b532
    i8 3, label %b533
    i8 8, label %b534
    i8 15, label %b535
    i8 9, label %b532
  ]

b532:                                             ; preds = %b501, %b501
  %v536 = mul i8 %v499, %v499
  br label %b530

b533:                                             ; preds = %b501
  %v537 = and i64 %v498, 15
  %v538 = getelementptr inbounds i1, ptr @g1, i64 %v537
  store i1 %v488, ptr %v538, align 1
  %v539 = icmp eq i64 %v498, %v497
  %v540 = select i1 %v539, i64 %v497, i64 %v497
  %v541 = fadd float %v483, 1.024000e+03
  br label %b530

b534:                                             ; preds = %b501
  %v542 = call i32 @llvm.abs.i32(i32 %v493, i1 false)
  %v543 = call double @llvm.fabs.f64(double %p0)
  %v544 = call double @llvm.sqrt.f64(double %v543)
  %v545 = and i64 %v498, 15
  switch i64 %v545, label %b547 [
    i64 3, label %b548
    i64 13, label %b549
    i64 11, label %b548
    i64 9, label %b549
    i64 1, label %b548
  ]

b548:                                             ; preds = %b534, %b534, %b534
  %v550 = fadd double %v496, %v485
  br label %b546

b549:                                             ; preds = %b534, %b534
  %v551 = icmp eq i32 %v542, %v526
  %v552 = select i1 %v551, i32 %v493, i32 %v526
  %v553 = fadd float %v482, %v482
  %v554 = and i8 %v499, %v499
  br label %b546

b547:                                             ; preds = %b534
  br i1 %v486, label %b555, label %b556

b555:                                             ; preds = %b547
  %v558 = lshr i32 %v494, 2
  %v559 = lshr i32 -2147483648, 2
  %v560 = add nsw i32 %v558, %v559
  %v561 = sub nsw i32 %v558, %v559
  %v562 = fcmp ugt double %v496, %p0
  %v563 = select i1 %v562, float %v482, float %v484
  %v564 = icmp sgt i64 %v497, 2
  %v565 = select i1 %v564, float %v483, float %v484
  %v566 = add i1 %v486, %v495
  br label %b557

b556:                                             ; preds = %b547
  %v567 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 4), align 1
  %v568 = fadd double %v485, %v485
  %v569 = add i32 2147483647, %v494
  %v570 = fadd double %p1, %v485
  br label %b557

b557:                                             ; preds = %b556, %b555
  %v571 = phi float [ %v563, %b555 ], [ %v482, %b556 ]
  %v572 = phi float [ %v484, %b555 ], [ %v484, %b556 ]
  br label %b546

b546:                                             ; preds = %b557, %b549, %b548
  %v573 = phi double [ %v496, %b548 ], [ %v496, %b549 ], [ 1.000000e+00, %b557 ]
  %v574 = phi double [ %v496, %b548 ], [ %v496, %b549 ], [ %v496, %b557 ]
  %v575 = phi double [ %v496, %b548 ], [ %v544, %b549 ], [ %v544, %b557 ]
  br label %b530

b535:                                             ; preds = %b501
  %v576 = mul i32 %v526, %v490
  %v577 = add i64 %v498, %v498
  br label %b530

b531:                                             ; preds = %b501
  %v578 = or i32 %v526, 2147483647
  %v579 = fadd float %v483, %v483
  %v580 = fneg double 1.000000e+00
  br label %b530

b530:                                             ; preds = %b531, %b535, %b546, %b533, %b532
  %v581 = phi i8 [ -1, %b532 ], [ %v499, %b533 ], [ %v499, %b546 ], [ %v499, %b535 ], [ %v499, %b531 ]
  %v582 = phi i8 [ %v499, %b532 ], [ %v499, %b533 ], [ 127, %b546 ], [ 0, %b535 ], [ %v499, %b531 ]
  %v583 = phi i8 [ %v499, %b532 ], [ %v499, %b533 ], [ %v499, %b546 ], [ %v499, %b535 ], [ %v499, %b531 ]
  %v584 = and i64 %v498, 15
  switch i64 %v584, label %b586 [
    i64 7, label %b587
    i64 6, label %b588
    i64 14, label %b589
    i64 11, label %b590
    i64 2, label %b587
  ]

b587:                                             ; preds = %b530, %b530
  %v591 = and i64 9223372036854775807, 15
  %v592 = getelementptr inbounds i1, ptr @g1, i64 %v591
  store i1 %v486, ptr %v592, align 1
  br label %b585

b588:                                             ; preds = %b530
  %v593 = fadd double %v496, %v485
  br i1 %v488, label %b594, label %b595

b594:                                             ; preds = %b588
  %v597 = and i64 1, 31
  %v598 = getelementptr inbounds double, ptr @g4, i64 %v597
  %v599 = load double, ptr %v598, align 8
  %v600 = and i32 %v490, 15
  switch i32 %v600, label %b602 [
    i32 13, label %b603
    i32 12, label %b604
    i32 3, label %b603
    i32 5, label %b604
    i32 4, label %b603
    i32 0, label %b604
    i32 15, label %b603
  ]

b603:                                             ; preds = %b594, %b594, %b594, %b594
  %v605 = fcmp oeq double %v599, %v485
  br label %b601

b604:                                             ; preds = %b594, %b594, %b594
  %v606 = and i64 %v497, 31
  %v607 = getelementptr inbounds double, ptr @g4, i64 %v606
  %v608 = load double, ptr %v607, align 8
  br label %b601

b602:                                             ; preds = %b594
  %v609 = icmp ugt i8 %v583, 2
  %v610 = lshr i32 %v493, 2
  %v611 = lshr i32 %v494, 2
  %v612 = add nuw i32 %v610, %v611
  %v613 = sub nsw i32 %v610, %v611
  br label %b601

b601:                                             ; preds = %b602, %b604, %b603
  %v614 = phi i1 [ %v605, %b603 ], [ %v486, %b604 ], [ %v488, %b602 ]
  %v615 = phi i1 [ %v488, %b603 ], [ %v495, %b604 ], [ %v609, %b602 ]
  %v616 = call i32 @llvm.fptosi.sat.i32.f64(double %v485)
  %v617 = trunc i64 %v498 to i32
  br label %b596

b595:                                             ; preds = %b588
  %v618 = fmul double %p1, %v496
  %v619 = fneg double %v485
  %v620 = call i64 @llvm.bswap.i64(i64 %v498)
  %v621 = and i64 %v497, 15
  %v622 = getelementptr inbounds i1, ptr @g1, i64 %v621
  store i1 %v488, ptr %v622, align 1
  br label %b596

b596:                                             ; preds = %b595, %b601
  %v623 = phi i32 [ %v526, %b601 ], [ %v494, %b595 ]
  br label %b585

b589:                                             ; preds = %b530
  %v624 = fcmp uno double %v485, %v485
  %v625 = select i1 %v624, double 0.000000e+00, double %v485
  %v626 = call double @llvm.copysign.f64(double %p0, double %v625)
  br label %b585

b590:                                             ; preds = %b530
  %v627 = fadd float %v482, %v484
  %v628 = zext i32 %v490 to i33
  %v629 = call i16 @f2(i64 %v498, i33 %v628, i32 %v490, i32 %v494, i48 %v524, double %p1)
  br label %b585

b586:                                             ; preds = %b530
  %v630 = and i64 %v498, 31
  %v631 = getelementptr inbounds double, ptr @g4, i64 %v630
  store double %v485, ptr %v631, align 8
  br label %b585

b585:                                             ; preds = %b586, %b590, %b589, %b596, %b587
  %v632 = phi i32 [ %v493, %b587 ], [ %v526, %b596 ], [ %v526, %b589 ], [ %v494, %b590 ], [ %v526, %b586 ]
  %v633 = phi i32 [ %v494, %b587 ], [ %v526, %b596 ], [ %v494, %b589 ], [ %v526, %b590 ], [ %v526, %b586 ]
  %v634 = trunc i128 %v480 to i8
  %v635 = zext i8 %v499 to i33
  %v636 = icmp eq i33 %v635, %v635
  %v637 = select i1 %v636, double %v485, double %v485
  %v638 = call double @llvm.roundeven.f64(double %v485)
  %v639 = xor i1 %v636, false
  %v640 = trunc i32 %v526 to i5
  %v641 = call { i5, i1 } @llvm.uadd.with.overflow.i5(i5 %v640, i5 %v640)
  %v642 = extractvalue { i5, i1 } %v641, 0
  %v643 = extractvalue { i5, i1 } %v641, 1
  %v644 = trunc i32 %v493 to i17
  %v645 = call i64 @f1(double %v637, i17 -33417, double %v637, i17 %v644, i32 %v632, float -7.250000e+00, double %p1)
  %v646 = and i64 %v498, 3
  %v647 = getelementptr inbounds i7, ptr @g3, i64 %v646
  %v648 = trunc i128 %v480 to i7
  store i7 %v648, ptr %v647, align 1
  %v649 = lshr i64 %v498, 2
  %v650 = lshr i64 %v497, 2
  %v651 = add nuw nsw i64 %v649, %v650
  %v652 = sub nsw i64 %v649, %v650
  %v653 = sext i8 %v582 to i24
  ret i24 %v653
}

define i32 @main() {
entry:
  %v654 = call i48 @f0(i16 32767, double -1.500000e+00, i32 2147483647, double 0.000000e+00)
  %v655 = zext i48 %v654 to i64
  %v656 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v657 = mul i64 %v656, 6364136223846793005
  %v658 = xor i64 %v657, %v655
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v658)
  %v659 = call i48 @f0(i16 -1, double -1.500000e+00, i32 -2147483648, double 1.024000e+03)
  %v660 = zext i48 %v659 to i64
  %v661 = call i64 @llvm.fshl.i64(i64 %v658, i64 %v658, i64 7)
  %v662 = mul i64 %v661, 6364136223846793005
  %v663 = xor i64 %v662, %v660
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v663)
  %v664 = call i64 @f1(double 3.000000e+00, i17 65535, double 3.000000e+00, i17 16, i32 -1, float 1.024000e+03, double 1.000000e+06)
  %v665 = call i64 @llvm.fshl.i64(i64 %v663, i64 %v663, i64 7)
  %v666 = mul i64 %v665, 6364136223846793005
  %v667 = xor i64 %v666, %v664
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v667)
  %v668 = call i64 @f1(double -0.000000e+00, i17 -62630, double 1.000000e+06, i17 -65536, i32 -1, float 5.000000e-01, double -7.250000e+00)
  %v669 = call i64 @llvm.fshl.i64(i64 %v667, i64 %v667, i64 7)
  %v670 = mul i64 %v669, 6364136223846793005
  %v671 = xor i64 %v670, %v668
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v671)
  %v672 = call i16 @f2(i64 -9223372036854775808, i33 -4294967296, i32 -1, i32 -2147483648, i48 140737488355327, double 5.000000e-01)
  %v673 = zext i16 %v672 to i64
  %v674 = call i64 @llvm.fshl.i64(i64 %v671, i64 %v671, i64 7)
  %v675 = mul i64 %v674, 6364136223846793005
  %v676 = xor i64 %v675, %v673
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v676)
  %v677 = call i24 @f3(double -1.500000e+00, double -1.500000e+00)
  %v678 = zext i24 %v677 to i64
  %v679 = call i64 @llvm.fshl.i64(i64 %v676, i64 %v676, i64 7)
  %v680 = mul i64 %v679, 6364136223846793005
  %v681 = xor i64 %v680, %v678
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v681)
  %v682 = load i1, ptr @g0, align 1
  %v683 = sext i1 %v682 to i64
  %v684 = call i64 @llvm.fshl.i64(i64 %v681, i64 %v681, i64 7)
  %v685 = mul i64 %v684, 6364136223846793005
  %v686 = xor i64 %v685, %v683
  %v687 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 1), align 1
  %v688 = sext i1 %v687 to i64
  %v689 = call i64 @llvm.fshl.i64(i64 %v686, i64 %v686, i64 7)
  %v690 = mul i64 %v689, 6364136223846793005
  %v691 = xor i64 %v690, %v688
  %v692 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 2), align 1
  %v693 = sext i1 %v692 to i64
  %v694 = call i64 @llvm.fshl.i64(i64 %v691, i64 %v691, i64 7)
  %v695 = mul i64 %v694, 6364136223846793005
  %v696 = xor i64 %v695, %v693
  %v697 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 3), align 1
  %v698 = sext i1 %v697 to i64
  %v699 = call i64 @llvm.fshl.i64(i64 %v696, i64 %v696, i64 7)
  %v700 = mul i64 %v699, 6364136223846793005
  %v701 = xor i64 %v700, %v698
  %v702 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 4), align 1
  %v703 = sext i1 %v702 to i64
  %v704 = call i64 @llvm.fshl.i64(i64 %v701, i64 %v701, i64 7)
  %v705 = mul i64 %v704, 6364136223846793005
  %v706 = xor i64 %v705, %v703
  %v707 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 5), align 1
  %v708 = sext i1 %v707 to i64
  %v709 = call i64 @llvm.fshl.i64(i64 %v706, i64 %v706, i64 7)
  %v710 = mul i64 %v709, 6364136223846793005
  %v711 = xor i64 %v710, %v708
  %v712 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 6), align 1
  %v713 = sext i1 %v712 to i64
  %v714 = call i64 @llvm.fshl.i64(i64 %v711, i64 %v711, i64 7)
  %v715 = mul i64 %v714, 6364136223846793005
  %v716 = xor i64 %v715, %v713
  %v717 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g0, i64 0, i64 7), align 1
  %v718 = sext i1 %v717 to i64
  %v719 = call i64 @llvm.fshl.i64(i64 %v716, i64 %v716, i64 7)
  %v720 = mul i64 %v719, 6364136223846793005
  %v721 = xor i64 %v720, %v718
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v721)
  %v722 = load i1, ptr @g1, align 1
  %v723 = sext i1 %v722 to i64
  %v724 = call i64 @llvm.fshl.i64(i64 %v721, i64 %v721, i64 7)
  %v725 = mul i64 %v724, 6364136223846793005
  %v726 = xor i64 %v725, %v723
  %v727 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 1), align 1
  %v728 = sext i1 %v727 to i64
  %v729 = call i64 @llvm.fshl.i64(i64 %v726, i64 %v726, i64 7)
  %v730 = mul i64 %v729, 6364136223846793005
  %v731 = xor i64 %v730, %v728
  %v732 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 2), align 1
  %v733 = sext i1 %v732 to i64
  %v734 = call i64 @llvm.fshl.i64(i64 %v731, i64 %v731, i64 7)
  %v735 = mul i64 %v734, 6364136223846793005
  %v736 = xor i64 %v735, %v733
  %v737 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 3), align 1
  %v738 = sext i1 %v737 to i64
  %v739 = call i64 @llvm.fshl.i64(i64 %v736, i64 %v736, i64 7)
  %v740 = mul i64 %v739, 6364136223846793005
  %v741 = xor i64 %v740, %v738
  %v742 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 4), align 1
  %v743 = sext i1 %v742 to i64
  %v744 = call i64 @llvm.fshl.i64(i64 %v741, i64 %v741, i64 7)
  %v745 = mul i64 %v744, 6364136223846793005
  %v746 = xor i64 %v745, %v743
  %v747 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 5), align 1
  %v748 = sext i1 %v747 to i64
  %v749 = call i64 @llvm.fshl.i64(i64 %v746, i64 %v746, i64 7)
  %v750 = mul i64 %v749, 6364136223846793005
  %v751 = xor i64 %v750, %v748
  %v752 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 6), align 1
  %v753 = sext i1 %v752 to i64
  %v754 = call i64 @llvm.fshl.i64(i64 %v751, i64 %v751, i64 7)
  %v755 = mul i64 %v754, 6364136223846793005
  %v756 = xor i64 %v755, %v753
  %v757 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 7), align 1
  %v758 = sext i1 %v757 to i64
  %v759 = call i64 @llvm.fshl.i64(i64 %v756, i64 %v756, i64 7)
  %v760 = mul i64 %v759, 6364136223846793005
  %v761 = xor i64 %v760, %v758
  %v762 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 8), align 1
  %v763 = sext i1 %v762 to i64
  %v764 = call i64 @llvm.fshl.i64(i64 %v761, i64 %v761, i64 7)
  %v765 = mul i64 %v764, 6364136223846793005
  %v766 = xor i64 %v765, %v763
  %v767 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 9), align 1
  %v768 = sext i1 %v767 to i64
  %v769 = call i64 @llvm.fshl.i64(i64 %v766, i64 %v766, i64 7)
  %v770 = mul i64 %v769, 6364136223846793005
  %v771 = xor i64 %v770, %v768
  %v772 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 10), align 1
  %v773 = sext i1 %v772 to i64
  %v774 = call i64 @llvm.fshl.i64(i64 %v771, i64 %v771, i64 7)
  %v775 = mul i64 %v774, 6364136223846793005
  %v776 = xor i64 %v775, %v773
  %v777 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 11), align 1
  %v778 = sext i1 %v777 to i64
  %v779 = call i64 @llvm.fshl.i64(i64 %v776, i64 %v776, i64 7)
  %v780 = mul i64 %v779, 6364136223846793005
  %v781 = xor i64 %v780, %v778
  %v782 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 12), align 1
  %v783 = sext i1 %v782 to i64
  %v784 = call i64 @llvm.fshl.i64(i64 %v781, i64 %v781, i64 7)
  %v785 = mul i64 %v784, 6364136223846793005
  %v786 = xor i64 %v785, %v783
  %v787 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 13), align 1
  %v788 = sext i1 %v787 to i64
  %v789 = call i64 @llvm.fshl.i64(i64 %v786, i64 %v786, i64 7)
  %v790 = mul i64 %v789, 6364136223846793005
  %v791 = xor i64 %v790, %v788
  %v792 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 14), align 1
  %v793 = sext i1 %v792 to i64
  %v794 = call i64 @llvm.fshl.i64(i64 %v791, i64 %v791, i64 7)
  %v795 = mul i64 %v794, 6364136223846793005
  %v796 = xor i64 %v795, %v793
  %v797 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g1, i64 0, i64 15), align 1
  %v798 = sext i1 %v797 to i64
  %v799 = call i64 @llvm.fshl.i64(i64 %v796, i64 %v796, i64 7)
  %v800 = mul i64 %v799, 6364136223846793005
  %v801 = xor i64 %v800, %v798
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v801)
  %v802 = load i8, ptr @g2, align 1
  %v803 = zext i8 %v802 to i64
  %v804 = call i64 @llvm.fshl.i64(i64 %v801, i64 %v801, i64 7)
  %v805 = mul i64 %v804, 6364136223846793005
  %v806 = xor i64 %v805, %v803
  %v807 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 1), align 1
  %v808 = zext i8 %v807 to i64
  %v809 = call i64 @llvm.fshl.i64(i64 %v806, i64 %v806, i64 7)
  %v810 = mul i64 %v809, 6364136223846793005
  %v811 = xor i64 %v810, %v808
  %v812 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 2), align 1
  %v813 = zext i8 %v812 to i64
  %v814 = call i64 @llvm.fshl.i64(i64 %v811, i64 %v811, i64 7)
  %v815 = mul i64 %v814, 6364136223846793005
  %v816 = xor i64 %v815, %v813
  %v817 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 3), align 1
  %v818 = zext i8 %v817 to i64
  %v819 = call i64 @llvm.fshl.i64(i64 %v816, i64 %v816, i64 7)
  %v820 = mul i64 %v819, 6364136223846793005
  %v821 = xor i64 %v820, %v818
  %v822 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 4), align 1
  %v823 = zext i8 %v822 to i64
  %v824 = call i64 @llvm.fshl.i64(i64 %v821, i64 %v821, i64 7)
  %v825 = mul i64 %v824, 6364136223846793005
  %v826 = xor i64 %v825, %v823
  %v827 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 5), align 1
  %v828 = zext i8 %v827 to i64
  %v829 = call i64 @llvm.fshl.i64(i64 %v826, i64 %v826, i64 7)
  %v830 = mul i64 %v829, 6364136223846793005
  %v831 = xor i64 %v830, %v828
  %v832 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 6), align 1
  %v833 = zext i8 %v832 to i64
  %v834 = call i64 @llvm.fshl.i64(i64 %v831, i64 %v831, i64 7)
  %v835 = mul i64 %v834, 6364136223846793005
  %v836 = xor i64 %v835, %v833
  %v837 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 7), align 1
  %v838 = zext i8 %v837 to i64
  %v839 = call i64 @llvm.fshl.i64(i64 %v836, i64 %v836, i64 7)
  %v840 = mul i64 %v839, 6364136223846793005
  %v841 = xor i64 %v840, %v838
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v841)
  %v842 = load i7, ptr @g3, align 1
  %v843 = sext i7 %v842 to i64
  %v844 = call i64 @llvm.fshl.i64(i64 %v841, i64 %v841, i64 7)
  %v845 = mul i64 %v844, 6364136223846793005
  %v846 = xor i64 %v845, %v843
  %v847 = load i7, ptr getelementptr inbounds ([4 x i7], ptr @g3, i64 0, i64 1), align 1
  %v848 = sext i7 %v847 to i64
  %v849 = call i64 @llvm.fshl.i64(i64 %v846, i64 %v846, i64 7)
  %v850 = mul i64 %v849, 6364136223846793005
  %v851 = xor i64 %v850, %v848
  %v852 = load i7, ptr getelementptr inbounds ([4 x i7], ptr @g3, i64 0, i64 2), align 1
  %v853 = sext i7 %v852 to i64
  %v854 = call i64 @llvm.fshl.i64(i64 %v851, i64 %v851, i64 7)
  %v855 = mul i64 %v854, 6364136223846793005
  %v856 = xor i64 %v855, %v853
  %v857 = load i7, ptr getelementptr inbounds ([4 x i7], ptr @g3, i64 0, i64 3), align 1
  %v858 = sext i7 %v857 to i64
  %v859 = call i64 @llvm.fshl.i64(i64 %v856, i64 %v856, i64 7)
  %v860 = mul i64 %v859, 6364136223846793005
  %v861 = xor i64 %v860, %v858
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v861)
  %v862 = load double, ptr @g4, align 8
  %v863 = fcmp uno double %v862, %v862
  %v864 = select i1 %v863, double 1.000000e+00, double %v862
  %v865 = bitcast double %v864 to i64
  %v866 = call i64 @llvm.fshl.i64(i64 %v861, i64 %v861, i64 7)
  %v867 = mul i64 %v866, 6364136223846793005
  %v868 = xor i64 %v867, %v865
  %v869 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 1), align 8
  %v870 = fcmp uno double %v869, %v869
  %v871 = select i1 %v870, double 1.000000e+00, double %v869
  %v872 = bitcast double %v871 to i64
  %v873 = call i64 @llvm.fshl.i64(i64 %v868, i64 %v868, i64 7)
  %v874 = mul i64 %v873, 6364136223846793005
  %v875 = xor i64 %v874, %v872
  %v876 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 2), align 8
  %v877 = fcmp uno double %v876, %v876
  %v878 = select i1 %v877, double 1.000000e+00, double %v876
  %v879 = bitcast double %v878 to i64
  %v880 = call i64 @llvm.fshl.i64(i64 %v875, i64 %v875, i64 7)
  %v881 = mul i64 %v880, 6364136223846793005
  %v882 = xor i64 %v881, %v879
  %v883 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 3), align 8
  %v884 = fcmp uno double %v883, %v883
  %v885 = select i1 %v884, double 1.000000e+00, double %v883
  %v886 = bitcast double %v885 to i64
  %v887 = call i64 @llvm.fshl.i64(i64 %v882, i64 %v882, i64 7)
  %v888 = mul i64 %v887, 6364136223846793005
  %v889 = xor i64 %v888, %v886
  %v890 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 4), align 8
  %v891 = fcmp uno double %v890, %v890
  %v892 = select i1 %v891, double 1.000000e+00, double %v890
  %v893 = bitcast double %v892 to i64
  %v894 = call i64 @llvm.fshl.i64(i64 %v889, i64 %v889, i64 7)
  %v895 = mul i64 %v894, 6364136223846793005
  %v896 = xor i64 %v895, %v893
  %v897 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 5), align 8
  %v898 = fcmp uno double %v897, %v897
  %v899 = select i1 %v898, double 1.000000e+00, double %v897
  %v900 = bitcast double %v899 to i64
  %v901 = call i64 @llvm.fshl.i64(i64 %v896, i64 %v896, i64 7)
  %v902 = mul i64 %v901, 6364136223846793005
  %v903 = xor i64 %v902, %v900
  %v904 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 6), align 8
  %v905 = fcmp uno double %v904, %v904
  %v906 = select i1 %v905, double 1.000000e+00, double %v904
  %v907 = bitcast double %v906 to i64
  %v908 = call i64 @llvm.fshl.i64(i64 %v903, i64 %v903, i64 7)
  %v909 = mul i64 %v908, 6364136223846793005
  %v910 = xor i64 %v909, %v907
  %v911 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 7), align 8
  %v912 = fcmp uno double %v911, %v911
  %v913 = select i1 %v912, double 1.000000e+00, double %v911
  %v914 = bitcast double %v913 to i64
  %v915 = call i64 @llvm.fshl.i64(i64 %v910, i64 %v910, i64 7)
  %v916 = mul i64 %v915, 6364136223846793005
  %v917 = xor i64 %v916, %v914
  %v918 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 8), align 8
  %v919 = fcmp uno double %v918, %v918
  %v920 = select i1 %v919, double 1.000000e+00, double %v918
  %v921 = bitcast double %v920 to i64
  %v922 = call i64 @llvm.fshl.i64(i64 %v917, i64 %v917, i64 7)
  %v923 = mul i64 %v922, 6364136223846793005
  %v924 = xor i64 %v923, %v921
  %v925 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 9), align 8
  %v926 = fcmp uno double %v925, %v925
  %v927 = select i1 %v926, double 1.000000e+00, double %v925
  %v928 = bitcast double %v927 to i64
  %v929 = call i64 @llvm.fshl.i64(i64 %v924, i64 %v924, i64 7)
  %v930 = mul i64 %v929, 6364136223846793005
  %v931 = xor i64 %v930, %v928
  %v932 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 10), align 8
  %v933 = fcmp uno double %v932, %v932
  %v934 = select i1 %v933, double 1.000000e+00, double %v932
  %v935 = bitcast double %v934 to i64
  %v936 = call i64 @llvm.fshl.i64(i64 %v931, i64 %v931, i64 7)
  %v937 = mul i64 %v936, 6364136223846793005
  %v938 = xor i64 %v937, %v935
  %v939 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 11), align 8
  %v940 = fcmp uno double %v939, %v939
  %v941 = select i1 %v940, double 1.000000e+00, double %v939
  %v942 = bitcast double %v941 to i64
  %v943 = call i64 @llvm.fshl.i64(i64 %v938, i64 %v938, i64 7)
  %v944 = mul i64 %v943, 6364136223846793005
  %v945 = xor i64 %v944, %v942
  %v946 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 12), align 8
  %v947 = fcmp uno double %v946, %v946
  %v948 = select i1 %v947, double 1.000000e+00, double %v946
  %v949 = bitcast double %v948 to i64
  %v950 = call i64 @llvm.fshl.i64(i64 %v945, i64 %v945, i64 7)
  %v951 = mul i64 %v950, 6364136223846793005
  %v952 = xor i64 %v951, %v949
  %v953 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 13), align 8
  %v954 = fcmp uno double %v953, %v953
  %v955 = select i1 %v954, double 1.000000e+00, double %v953
  %v956 = bitcast double %v955 to i64
  %v957 = call i64 @llvm.fshl.i64(i64 %v952, i64 %v952, i64 7)
  %v958 = mul i64 %v957, 6364136223846793005
  %v959 = xor i64 %v958, %v956
  %v960 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 14), align 8
  %v961 = fcmp uno double %v960, %v960
  %v962 = select i1 %v961, double 1.000000e+00, double %v960
  %v963 = bitcast double %v962 to i64
  %v964 = call i64 @llvm.fshl.i64(i64 %v959, i64 %v959, i64 7)
  %v965 = mul i64 %v964, 6364136223846793005
  %v966 = xor i64 %v965, %v963
  %v967 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 15), align 8
  %v968 = fcmp uno double %v967, %v967
  %v969 = select i1 %v968, double 1.000000e+00, double %v967
  %v970 = bitcast double %v969 to i64
  %v971 = call i64 @llvm.fshl.i64(i64 %v966, i64 %v966, i64 7)
  %v972 = mul i64 %v971, 6364136223846793005
  %v973 = xor i64 %v972, %v970
  %v974 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 16), align 8
  %v975 = fcmp uno double %v974, %v974
  %v976 = select i1 %v975, double 1.000000e+00, double %v974
  %v977 = bitcast double %v976 to i64
  %v978 = call i64 @llvm.fshl.i64(i64 %v973, i64 %v973, i64 7)
  %v979 = mul i64 %v978, 6364136223846793005
  %v980 = xor i64 %v979, %v977
  %v981 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 17), align 8
  %v982 = fcmp uno double %v981, %v981
  %v983 = select i1 %v982, double 1.000000e+00, double %v981
  %v984 = bitcast double %v983 to i64
  %v985 = call i64 @llvm.fshl.i64(i64 %v980, i64 %v980, i64 7)
  %v986 = mul i64 %v985, 6364136223846793005
  %v987 = xor i64 %v986, %v984
  %v988 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 18), align 8
  %v989 = fcmp uno double %v988, %v988
  %v990 = select i1 %v989, double 1.000000e+00, double %v988
  %v991 = bitcast double %v990 to i64
  %v992 = call i64 @llvm.fshl.i64(i64 %v987, i64 %v987, i64 7)
  %v993 = mul i64 %v992, 6364136223846793005
  %v994 = xor i64 %v993, %v991
  %v995 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 19), align 8
  %v996 = fcmp uno double %v995, %v995
  %v997 = select i1 %v996, double 1.000000e+00, double %v995
  %v998 = bitcast double %v997 to i64
  %v999 = call i64 @llvm.fshl.i64(i64 %v994, i64 %v994, i64 7)
  %v1000 = mul i64 %v999, 6364136223846793005
  %v1001 = xor i64 %v1000, %v998
  %v1002 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 20), align 8
  %v1003 = fcmp uno double %v1002, %v1002
  %v1004 = select i1 %v1003, double 1.000000e+00, double %v1002
  %v1005 = bitcast double %v1004 to i64
  %v1006 = call i64 @llvm.fshl.i64(i64 %v1001, i64 %v1001, i64 7)
  %v1007 = mul i64 %v1006, 6364136223846793005
  %v1008 = xor i64 %v1007, %v1005
  %v1009 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 21), align 8
  %v1010 = fcmp uno double %v1009, %v1009
  %v1011 = select i1 %v1010, double 1.000000e+00, double %v1009
  %v1012 = bitcast double %v1011 to i64
  %v1013 = call i64 @llvm.fshl.i64(i64 %v1008, i64 %v1008, i64 7)
  %v1014 = mul i64 %v1013, 6364136223846793005
  %v1015 = xor i64 %v1014, %v1012
  %v1016 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 22), align 8
  %v1017 = fcmp uno double %v1016, %v1016
  %v1018 = select i1 %v1017, double 1.000000e+00, double %v1016
  %v1019 = bitcast double %v1018 to i64
  %v1020 = call i64 @llvm.fshl.i64(i64 %v1015, i64 %v1015, i64 7)
  %v1021 = mul i64 %v1020, 6364136223846793005
  %v1022 = xor i64 %v1021, %v1019
  %v1023 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 23), align 8
  %v1024 = fcmp uno double %v1023, %v1023
  %v1025 = select i1 %v1024, double 1.000000e+00, double %v1023
  %v1026 = bitcast double %v1025 to i64
  %v1027 = call i64 @llvm.fshl.i64(i64 %v1022, i64 %v1022, i64 7)
  %v1028 = mul i64 %v1027, 6364136223846793005
  %v1029 = xor i64 %v1028, %v1026
  %v1030 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 24), align 8
  %v1031 = fcmp uno double %v1030, %v1030
  %v1032 = select i1 %v1031, double 1.000000e+00, double %v1030
  %v1033 = bitcast double %v1032 to i64
  %v1034 = call i64 @llvm.fshl.i64(i64 %v1029, i64 %v1029, i64 7)
  %v1035 = mul i64 %v1034, 6364136223846793005
  %v1036 = xor i64 %v1035, %v1033
  %v1037 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 25), align 8
  %v1038 = fcmp uno double %v1037, %v1037
  %v1039 = select i1 %v1038, double 1.000000e+00, double %v1037
  %v1040 = bitcast double %v1039 to i64
  %v1041 = call i64 @llvm.fshl.i64(i64 %v1036, i64 %v1036, i64 7)
  %v1042 = mul i64 %v1041, 6364136223846793005
  %v1043 = xor i64 %v1042, %v1040
  %v1044 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 26), align 8
  %v1045 = fcmp uno double %v1044, %v1044
  %v1046 = select i1 %v1045, double 1.000000e+00, double %v1044
  %v1047 = bitcast double %v1046 to i64
  %v1048 = call i64 @llvm.fshl.i64(i64 %v1043, i64 %v1043, i64 7)
  %v1049 = mul i64 %v1048, 6364136223846793005
  %v1050 = xor i64 %v1049, %v1047
  %v1051 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 27), align 8
  %v1052 = fcmp uno double %v1051, %v1051
  %v1053 = select i1 %v1052, double 1.000000e+00, double %v1051
  %v1054 = bitcast double %v1053 to i64
  %v1055 = call i64 @llvm.fshl.i64(i64 %v1050, i64 %v1050, i64 7)
  %v1056 = mul i64 %v1055, 6364136223846793005
  %v1057 = xor i64 %v1056, %v1054
  %v1058 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 28), align 8
  %v1059 = fcmp uno double %v1058, %v1058
  %v1060 = select i1 %v1059, double 1.000000e+00, double %v1058
  %v1061 = bitcast double %v1060 to i64
  %v1062 = call i64 @llvm.fshl.i64(i64 %v1057, i64 %v1057, i64 7)
  %v1063 = mul i64 %v1062, 6364136223846793005
  %v1064 = xor i64 %v1063, %v1061
  %v1065 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 29), align 8
  %v1066 = fcmp uno double %v1065, %v1065
  %v1067 = select i1 %v1066, double 1.000000e+00, double %v1065
  %v1068 = bitcast double %v1067 to i64
  %v1069 = call i64 @llvm.fshl.i64(i64 %v1064, i64 %v1064, i64 7)
  %v1070 = mul i64 %v1069, 6364136223846793005
  %v1071 = xor i64 %v1070, %v1068
  %v1072 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 30), align 8
  %v1073 = fcmp uno double %v1072, %v1072
  %v1074 = select i1 %v1073, double 1.000000e+00, double %v1072
  %v1075 = bitcast double %v1074 to i64
  %v1076 = call i64 @llvm.fshl.i64(i64 %v1071, i64 %v1071, i64 7)
  %v1077 = mul i64 %v1076, 6364136223846793005
  %v1078 = xor i64 %v1077, %v1075
  %v1079 = load double, ptr getelementptr inbounds ([32 x double], ptr @g4, i64 0, i64 31), align 8
  %v1080 = fcmp uno double %v1079, %v1079
  %v1081 = select i1 %v1080, double 1.000000e+00, double %v1079
  %v1082 = bitcast double %v1081 to i64
  %v1083 = call i64 @llvm.fshl.i64(i64 %v1078, i64 %v1078, i64 7)
  %v1084 = mul i64 %v1083, 6364136223846793005
  %v1085 = xor i64 %v1084, %v1082
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1085)
  %v1086 = load double, ptr @g5, align 8
  %v1087 = fcmp uno double %v1086, %v1086
  %v1088 = select i1 %v1087, double 1.000000e+00, double %v1086
  %v1089 = bitcast double %v1088 to i64
  %v1090 = call i64 @llvm.fshl.i64(i64 %v1085, i64 %v1085, i64 7)
  %v1091 = mul i64 %v1090, 6364136223846793005
  %v1092 = xor i64 %v1091, %v1089
  %v1093 = load double, ptr getelementptr inbounds ([4 x double], ptr @g5, i64 0, i64 1), align 8
  %v1094 = fcmp uno double %v1093, %v1093
  %v1095 = select i1 %v1094, double 1.000000e+00, double %v1093
  %v1096 = bitcast double %v1095 to i64
  %v1097 = call i64 @llvm.fshl.i64(i64 %v1092, i64 %v1092, i64 7)
  %v1098 = mul i64 %v1097, 6364136223846793005
  %v1099 = xor i64 %v1098, %v1096
  %v1100 = load double, ptr getelementptr inbounds ([4 x double], ptr @g5, i64 0, i64 2), align 8
  %v1101 = fcmp uno double %v1100, %v1100
  %v1102 = select i1 %v1101, double 1.000000e+00, double %v1100
  %v1103 = bitcast double %v1102 to i64
  %v1104 = call i64 @llvm.fshl.i64(i64 %v1099, i64 %v1099, i64 7)
  %v1105 = mul i64 %v1104, 6364136223846793005
  %v1106 = xor i64 %v1105, %v1103
  %v1107 = load double, ptr getelementptr inbounds ([4 x double], ptr @g5, i64 0, i64 3), align 8
  %v1108 = fcmp uno double %v1107, %v1107
  %v1109 = select i1 %v1108, double 1.000000e+00, double %v1107
  %v1110 = bitcast double %v1109 to i64
  %v1111 = call i64 @llvm.fshl.i64(i64 %v1106, i64 %v1106, i64 7)
  %v1112 = mul i64 %v1111, 6364136223846793005
  %v1113 = xor i64 %v1112, %v1110
  %11 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1113)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.ceil.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fma.f64(double, double, double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.round.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.roundeven.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.sqrt.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.floor.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.roundeven.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.sqrt.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.trunc.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.fshr.i128(i128, i128, i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.smax.i128(i128, i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fptosi.sat.i16.f64(double) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fptosi.sat.i32.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fptoui.sat.i32.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ssub.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i63 @llvm.uadd.sat.i63(i63, i63) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fptosi.sat.i64.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smax.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i7 @llvm.ctpop.i7(i7) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fptosi.sat.i8.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i5, i1 } @llvm.uadd.with.overflow.i5(i5, i5) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #2

; uselistorder directives
uselistorder ptr @printf, { 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.fabs.f64, { 2, 1, 0 }
uselistorder ptr @llvm.fma.f64, { 1, 0 }
uselistorder ptr @llvm.sqrt.f64, { 1, 0 }
uselistorder ptr @llvm.fabs.f32, { 2, 1, 0 }
uselistorder ptr @llvm.sqrt.f32, { 1, 0 }
uselistorder ptr @llvm.fptosi.sat.i16.f64, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { noinline }
attributes #1 = { alwaysinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
