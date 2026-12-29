; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-15/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-15/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [4 x i32] [i32 536870912, i32 2147483647, i32 -1, i32 1623479910]
@g1 = global [4 x i32] [i32 2147483647, i32 1, i32 -1, i32 900326921]
@g2 = global [64 x double] [double 1.024000e+03, double -1.500000e+00, double 3.000000e+00, double -1.500000e+00, double 1.000000e+00, double 1.000000e+00, double 3.000000e+00, double -1.500000e+00, double -7.250000e+00, double -0.000000e+00, double -1.500000e+00, double 3.000000e+00, double 1.000000e+06, double 1.000000e+06, double -0.000000e+00, double 1.000000e+06, double 1.000000e+06, double -1.500000e+00, double -0.000000e+00, double 1.000000e+00, double 1.000000e+06, double 1.000000e+06, double 3.000000e+00, double 0.000000e+00, double 3.000000e+00, double 0.000000e+00, double 1.024000e+03, double 1.000000e+06, double -0.000000e+00, double -7.250000e+00, double 1.000000e+06, double 1.000000e+06, double 1.024000e+03, double 3.000000e+00, double 1.000000e+06, double 1.000000e+00, double 1.000000e+06, double 1.000000e+06, double -0.000000e+00, double -0.000000e+00, double -1.500000e+00, double 3.000000e+00, double 3.000000e+00, double 3.000000e+00, double -1.500000e+00, double 1.024000e+03, double 5.000000e-01, double 5.000000e-01, double -1.500000e+00, double 1.000000e+00, double 1.000000e+00, double 3.000000e+00, double -1.500000e+00, double 1.000000e+06, double 1.024000e+03, double -1.500000e+00, double 1.024000e+03, double 1.000000e+06, double 0.000000e+00, double -7.250000e+00, double -7.250000e+00, double 1.000000e+00, double -7.250000e+00, double 0.000000e+00]
@g3 = global [64 x double] [double 5.000000e-01, double 1.024000e+03, double 3.000000e+00, double 1.024000e+03, double 5.000000e-01, double -0.000000e+00, double -7.250000e+00, double 1.024000e+03, double 5.000000e-01, double 3.000000e+00, double -1.500000e+00, double 5.000000e-01, double 5.000000e-01, double -0.000000e+00, double 3.000000e+00, double 1.024000e+03, double 3.000000e+00, double 3.000000e+00, double -0.000000e+00, double 5.000000e-01, double -0.000000e+00, double -7.250000e+00, double 1.000000e+00, double 1.000000e+06, double 5.000000e-01, double 0.000000e+00, double 1.000000e+06, double -1.500000e+00, double -0.000000e+00, double 3.000000e+00, double -1.500000e+00, double -1.500000e+00, double 1.024000e+03, double 1.024000e+03, double 1.000000e+00, double 1.000000e+06, double -0.000000e+00, double -7.250000e+00, double 1.000000e+06, double 1.024000e+03, double 5.000000e-01, double 3.000000e+00, double -1.500000e+00, double 0.000000e+00, double -7.250000e+00, double -1.500000e+00, double 1.024000e+03, double 3.000000e+00, double -0.000000e+00, double 1.000000e+06, double 0.000000e+00, double 1.000000e+00, double -1.500000e+00, double -0.000000e+00, double 0.000000e+00, double -1.500000e+00, double 1.000000e+00, double 5.000000e-01, double 1.024000e+03, double -1.500000e+00, double -7.250000e+00, double 3.000000e+00, double 1.024000e+03, double 1.000000e+00]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i32 @f0(double %p0, i8 %p1, float %p2, i1 %p3, float %p4, i8 %p5) {
entry:
  %v1 = zext i8 %p5 to i64
  %v2 = and i64 %v1, 63
  %v3 = getelementptr inbounds double, ptr @g3, i64 %v2
  %v4 = load double, ptr %v3, align 8
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g1, i64 12, i1 false)
  store double %p0, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 9), align 8
  %v5 = call i64 @llvm.fshl.i64(i64 %v1, i64 %v1, i64 %v1)
  %v6 = and i64 %v5, 63
  %v7 = getelementptr inbounds double, ptr @g3, i64 %v6
  store double %v4, ptr %v7, align 8
  %v8 = icmp sle i64 %v5, %v1
  br i1 %p3, label %b9, label %b10

b9:                                               ; preds = %entry
  %v12 = zext i1 %p3 to i32
  %v13 = icmp ule i32 %v12, %v12
  br label %b11

b10:                                              ; preds = %entry
  br i1 false, label %b14, label %b15

b14:                                              ; preds = %b10
  %v17 = fneg double %v4
  %v18 = fdiv float %p2, %p4
  br label %b16

b15:                                              ; preds = %b10
  %v19 = fadd double 1.000000e+00, -7.250000e+00
  %v20 = call i32 @llvm.fptosi.sat.i32.f64(double %v19)
  %v21 = fmul double %v19, %p0
  %v22 = call double @llvm.floor.f64(double %v19)
  br label %b16

b16:                                              ; preds = %b15, %b14
  %v23 = phi float [ %v18, %b14 ], [ 0.000000e+00, %b15 ]
  %v24 = phi double [ 3.000000e+00, %b14 ], [ %v19, %b15 ]
  %v25 = call double @llvm.round.f64(double %v24)
  br label %b11

b11:                                              ; preds = %b16, %b9
  %v26 = phi i1 [ %v13, %b9 ], [ %v8, %b16 ]
  %v27 = fsub double %p0, %p0
  %v28 = add i64 %v5, %v1
  %v29 = and i64 %v28, 63
  %v30 = getelementptr inbounds double, ptr @g2, i64 %v29
  %v31 = load double, ptr %v30, align 8
  %v32 = sext i1 %v8 to i32
  %v33 = zext i32 %v32 to i64
  %v34 = and i64 %v1, 63
  %v35 = lshr i64 %v28, %v34
  %v36 = fadd double %p0, %p0
  %v37 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 1), align 4
  %v38 = add i8 -1, %p5
  br i1 %v26, label %b39, label %b40

b39:                                              ; preds = %b11
  %v42 = and i64 %v33, 3
  %v43 = getelementptr inbounds i32, ptr @g0, i64 %v42
  store i32 %v32, ptr %v43, align 4
  %v44 = or i32 -1, %v37
  br label %b41

b40:                                              ; preds = %b11
  br i1 %v8, label %b45, label %b46

b45:                                              ; preds = %b40
  %v48 = fcmp ult double %v31, %v4
  %v49 = select i1 %v48, double %v4, double %v4
  %v50 = zext i1 %p3 to i16
  %v51 = call i16 @llvm.fshr.i16(i16 %v50, i16 %v50, i16 %v50)
  br i1 %p3, label %b52, label %b54

b52:                                              ; preds = %b45
  %v55 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 44), align 8
  %v56 = call i32 @llvm.ctpop.i32(i32 %v32)
  %v57 = call i64 @llvm.umin.i64(i64 %v5, i64 %v33)
  br label %b54

b54:                                              ; preds = %b52, %b45
  %v58 = phi double [ %v31, %b45 ], [ %v55, %b52 ]
  %v59 = phi double [ %v49, %b45 ], [ %v49, %b52 ]
  %v60 = phi i32 [ %v32, %b45 ], [ %v56, %b52 ]
  %v61 = xor i1 %v48, %v8
  %v62 = or i8 %v38, %p1
  br label %b47

b46:                                              ; preds = %b40
  %v63 = fadd double %v4, %v36
  %v64 = call i32 @llvm.bitreverse.i32(i32 %v37)
  %v65 = and i64 %v35, 63
  %v66 = getelementptr inbounds double, ptr @g3, i64 %v65
  store double %v31, ptr %v66, align 8
  %v67 = xor i1 %v26, %v26
  br label %b47

b47:                                              ; preds = %b46, %b54
  %v68 = phi i16 [ %v50, %b54 ], [ 1, %b46 ]
  br label %b41

b41:                                              ; preds = %b47, %b39
  %v69 = phi i32 [ %v32, %b39 ], [ %v37, %b47 ]
  %v70 = zext i64 %v5 to i128
  %v71 = mul i128 %v70, %v70
  %v72 = icmp sle i64 %v35, 0
  %v73 = select i1 %v72, float %p4, float %p2
  %v74 = sub i32 %v69, %v32
  %v75 = fadd double %v27, 1.000000e+00
  %v76 = mul i64 %v33, %v1
  %v77 = add i128 %v70, %v71
  %v78 = add i64 %v35, %v76
  %v79 = call i32 @llvm.smin.i32(i32 %v32, i32 %v69)
  %v80 = fcmp oge float %v73, %p2
  %v81 = select i1 %v80, double %v75, double 1.000000e+00
  %v82 = and i64 %v33, 3
  %v83 = getelementptr inbounds i32, ptr @g1, i64 %v82
  %v84 = load i32, ptr %v83, align 4
  br i1 %v26, label %b85, label %b86

b85:                                              ; preds = %b41
  br i1 %v26, label %b88, label %b90

b88:                                              ; preds = %b85
  %v91 = add i32 %v84, %v74
  br label %b90

b90:                                              ; preds = %b88, %b85
  %v92 = phi i32 [ %v74, %b85 ], [ %v91, %b88 ]
  %v93 = phi i32 [ %v74, %b85 ], [ %v84, %b88 ]
  %v94 = phi i32 [ %v74, %b85 ], [ %v91, %b88 ]
  %v95 = icmp ule i32 %v92, %v69
  %v96 = select i1 %v95, i32 %v84, i32 %v74
  %v97 = and i64 %v33, 63
  %v98 = getelementptr inbounds double, ptr @g2, i64 %v97
  store double %v81, ptr %v98, align 8
  %v99 = and i64 %v35, 63
  %v100 = getelementptr inbounds double, ptr @g2, i64 %v99
  store double %v27, ptr %v100, align 8
  br label %b87

b86:                                              ; preds = %b41
  %v101 = sub i64 %v33, %v28
  %v102 = fdiv double 1.000000e+06, %v36
  %v103 = icmp sge i32 %v32, %v74
  %v104 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  %v105 = fmul double %v75, %v102
  br label %b87

b87:                                              ; preds = %b86, %b90
  %v106 = phi i32 [ 2147483647, %b90 ], [ %v84, %b86 ]
  %v107 = phi i32 [ %v94, %b90 ], [ %v84, %b86 ]
  %v108 = phi i32 [ %v96, %b90 ], [ %v79, %b86 ]
  ret i32 %v106
}

define float @f1(double %p0, double %p1, i16 %p2) {
entry:
  %v109 = sext i16 %p2 to i128
  %v110 = or i128 %v109, 1
  %v111 = urem i128 9223372036854775807, %v110
  %v112 = zext i16 %p2 to i32
  store i32 %v112, ptr @g0, align 4
  %v113 = fmul double %p0, %p1
  %v114 = xor i32 %v112, %v112
  %v115 = trunc i128 %v109 to i1
  %v116 = add i1 %v115, %v115
  %v117 = trunc i32 %v114 to i16
  %v118 = sitofp i16 %v117 to float
  %v119 = fcmp uge float %v118, %v118
  %v120 = select i1 %v119, i1 %v116, i1 true
  %v121 = trunc i16 %v117 to i8
  %v122 = call i32 @f0(double %v113, i8 %v121, float 1.024000e+03, i1 %v116, float %v118, i8 3)
  %v123 = fcmp olt double %v113, %v113
  %v124 = select i1 %v123, double %v113, double %p0
  %v125 = sext i16 %p2 to i64
  %v126 = lshr i64 %v125, 1
  %v127 = srem i64 %v126, 10
  %v128 = and i64 %v125, 63
  %v129 = getelementptr inbounds double, ptr @g2, i64 %v128
  %v130 = load double, ptr %v129, align 8
  %v131 = lshr i128 %v111, 2
  %v132 = lshr i128 %v111, 2
  %v133 = add nuw nsw i128 %v131, %v132
  %v134 = sub nsw i128 %v131, %v132
  %v137 = and i16 %v117, 7
  %v138 = or i16 %v137, 1
  %v139 = mul i16 %v138, 3
  br label %b135

b135:                                             ; preds = %b151, %entry
  %i140 = phi i16 [ 0, %entry ], [ %v153, %b151 ]
  %c141 = phi double [ %v124, %entry ], [ %c141, %b151 ]
  %v142 = call float @llvm.rint.f32(float 5.000000e-01)
  %v143 = icmp ult i8 %v121, %v121
  %v144 = or i32 %v114, 1
  %v145 = udiv i32 %v122, %v144
  %v146 = and i64 %v127, 3
  %v147 = getelementptr inbounds i32, ptr @g1, i64 %v146
  %v148 = load i32, ptr %v147, align 4
  %v149 = mul i16 -32768, %v117
  %v150 = call i32 @f0(double 1.000000e+06, i8 %v121, float %v142, i1 %v120, float %v118, i8 %v121)
  br i1 true, label %b136, label %b151

b151:                                             ; preds = %b135
  %v152 = call i64 @llvm.ctpop.i64(i64 %v125)
  %v153 = add i16 %i140, 3
  %v154 = icmp ne i16 %v153, %v139
  br i1 %v154, label %b135, label %b136

b136:                                             ; preds = %b151, %b135
  %v155 = phi i32 [ %v145, %b135 ], [ %v148, %b151 ]
  %v156 = phi double [ %v124, %b135 ], [ %v130, %b151 ]
  %v157 = phi i32 [ -190616253, %b135 ], [ %v150, %b151 ]
  %v158 = fmul double %v130, %v130
  %v159 = xor i64 -1, %v127
  %v160 = call i8 @llvm.bitreverse.i8(i8 127)
  %v161 = icmp slt i64 %v127, %v125
  %v162 = select i1 %v161, i32 %v114, i32 %v122
  %v163 = call double @llvm.rint.f64(double %v156)
  %v164 = fneg double %v156
  br i1 %v123, label %b165, label %b167

b165:                                             ; preds = %b136
  %v168 = fcmp ogt double %v158, %v156
  %v169 = select i1 %v168, double %p0, double -1.500000e+00
  br label %b170

b170:                                             ; preds = %b200, %b165
  %i172 = phi i16 [ 0, %b165 ], [ %v228, %b200 ]
  %c173 = phi i32 [ %v112, %b165 ], [ %v155, %b200 ]
  %c174 = phi double [ %v164, %b165 ], [ %v198, %b200 ]
  %c175 = phi double [ %p1, %b165 ], [ %v169, %b200 ]
  %c176 = phi i64 [ %v127, %b165 ], [ %c176, %b200 ]
  %v177 = and i64 140737488355328, 3
  %v178 = getelementptr inbounds i32, ptr @g0, i64 %v177
  %v179 = load i32, ptr %v178, align 4
  %v180 = and i32 %v155, 31
  %v181 = shl i32 %v122, %v180
  %v182 = call i32 @f0(double -0.000000e+00, i8 %v160, float %v118, i1 %v115, float %v118, i8 %v121)
  br i1 %v161, label %b183, label %b185

b183:                                             ; preds = %b170
  %v186 = trunc i32 %v157 to i16
  %v187 = uitofp i16 %v186 to float
  %v188 = fcmp ueq double %v156, %c174
  %v189 = select i1 %v188, double %c175, double %v158
  %v190 = sub i128 %v134, %v111
  %v191 = and i64 %v159, 3
  %v192 = getelementptr inbounds i32, ptr @g1, i64 %v191
  %v193 = load i32, ptr %v192, align 4
  %v194 = sub i32 %v162, %v179
  br label %b185

b185:                                             ; preds = %b183, %b170
  %v195 = phi i32 [ %v182, %b170 ], [ %v194, %b183 ]
  %v196 = and i64 %v127, 63
  %v197 = getelementptr inbounds double, ptr @g2, i64 %v196
  %v198 = load double, ptr %v197, align 8
  %v199 = and i32 %v182, 15
  switch i32 %v199, label %b201 [
    i32 6, label %b202
    i32 12, label %b203
    i32 14, label %b204
    i32 3, label %b205
  ]

b202:                                             ; preds = %b185
  br label %b206

b206:                                             ; preds = %b216, %b202
  %i208 = phi i16 [ 0, %b202 ], [ %v221, %b216 ]
  %c209 = phi i32 [ %v179, %b202 ], [ %c210, %b216 ]
  %c210 = phi i32 [ %v179, %b202 ], [ %v155, %b216 ]
  %c211 = phi float [ %v118, %b202 ], [ %c211, %b216 ]
  %c212 = phi float [ %v118, %b202 ], [ %c212, %b216 ]
  %v213 = fcmp ord float %v118, %v118
  %v214 = select i1 %v213, double %v198, double %c175
  %v215 = fdiv float %c211, %v118
  br i1 %v213, label %b207, label %b216

b216:                                             ; preds = %b206
  %v217 = and i128 %v134, 127
  %v218 = ashr i128 %v109, %v217
  %v219 = fmul float %v215, %v215
  %v220 = mul i32 %v155, %v157
  %v221 = add i16 %i208, 3
  %v222 = icmp ult i16 %v221, 9
  br i1 %v222, label %b206, label %b207

b207:                                             ; preds = %b216, %b206
  %v223 = phi float [ %c211, %b206 ], [ %v215, %b216 ]
  %v224 = phi i1 [ %v213, %b206 ], [ %v213, %b216 ]
  br label %b200

b203:                                             ; preds = %b185
  br label %b200

b204:                                             ; preds = %b185
  br label %b200

b205:                                             ; preds = %b185
  br label %b200

b201:                                             ; preds = %b185
  br label %b200

b200:                                             ; preds = %b201, %b205, %b204, %b203, %b207
  %v225 = phi i1 [ %v168, %b207 ], [ %v161, %b203 ], [ %v123, %b204 ], [ %v123, %b205 ], [ false, %b201 ]
  %v226 = phi i1 [ %v168, %b207 ], [ %v168, %b203 ], [ %v161, %b204 ], [ true, %b205 ], [ %v168, %b201 ]
  %v227 = phi i1 [ %v161, %b207 ], [ %v161, %b203 ], [ %v161, %b204 ], [ %v168, %b205 ], [ %v168, %b201 ]
  %v228 = add i16 %i172, 3
  %v229 = icmp ult i16 %v228, 69
  br i1 %v229, label %b170, label %b171

b171:                                             ; preds = %b200
  %v230 = phi i16 [ 256, %b200 ]
  %v231 = phi double [ %c174, %b200 ]
  br label %b167

b167:                                             ; preds = %b171, %b136
  %v232 = phi i16 [ %v117, %b136 ], [ %p2, %b171 ]
  %v233 = phi double [ %v164, %b136 ], [ %v164, %b171 ]
  %v234 = phi i1 [ true, %b136 ], [ %v161, %b171 ]
  ret float %v118
}

; Function Attrs: alwaysinline
define float @f2(i32 %p0, double %p1, i8 %p2, i32 %p3, i32 %p4, i128 %p5) #0 {
entry:
  %v235 = zext i32 %p3 to i64
  %v236 = icmp slt i64 7892624024652483325, %v235
  %v237 = select i1 %v236, i64 %v235, i64 %v235
  %v238 = trunc i32 %p0 to i16
  %v239 = uitofp i16 %v238 to float
  %v240 = fcmp uge float %v239, %v239
  %v241 = fmul float %v239, %v239
  %v242 = call i32 @f0(double %p1, i8 %p2, float %v241, i1 false, float 1.000000e+06, i8 %p2)
  %v243 = fadd float %v241, %v239
  %v244 = and i64 %v237, 3
  %v245 = getelementptr inbounds i32, ptr @g1, i64 %v244
  %v246 = load i32, ptr %v245, align 4
  %v247 = trunc i128 %p5 to i16
  %v248 = uitofp i16 %v247 to double
  %v249 = fmul float %v241, %v239
  %v250 = add i32 %p3, %v242
  %v251 = add i64 %v235, %v235
  %v252 = and i64 %v251, 63
  %v253 = shl i64 %v235, %v252
  %v254 = mul i128 %p5, %p5
  %v255 = fmul float %v241, 5.000000e-01
  %v256 = fadd double %v248, %v248
  %v257 = or i32 %v246, 1
  %v258 = lshr i32 %p4, 1
  %v259 = srem i32 %v258, %v257
  %v260 = fdiv float %v243, %v243
  %v261 = call double @llvm.trunc.f64(double %v256)
  %v262 = and i8 %p2, %p2
  store double %v261, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 18), align 8
  %v263 = icmp uge i32 %v250, 0
  %v264 = and i64 %v253, 63
  %v265 = getelementptr inbounds double, ptr @g2, i64 %v264
  store double %v256, ptr %v265, align 8
  %v266 = call float @llvm.fabs.f32(float %v260)
  %v267 = and i64 %v235, 3
  %v268 = getelementptr inbounds i32, ptr @g1, i64 %v267
  %v269 = load i32, ptr %v268, align 4
  %v270 = xor i8 %p2, %v262
  %v271 = and i64 %v251, 3
  %v272 = getelementptr inbounds i32, ptr @g1, i64 %v271
  %v273 = load i32, ptr %v272, align 4
  %v274 = sub i32 -2147483648, -1
  %v275 = and i32 %v250, 31
  %v276 = ashr i32 %v273, %v275
  %v277 = mul i128 9223372036854775807, %v254
  %v278 = and i16 %v238, 15
  switch i16 %v278, label %b280 [
    i16 12, label %b281
    i16 5, label %b281
    i16 6, label %b281
    i16 7, label %b281
  ]

b281:                                             ; preds = %entry, %entry, %entry, %entry
  %v282 = and i64 %v253, 3
  %v283 = getelementptr inbounds i32, ptr @g1, i64 %v282
  store i32 %v274, ptr %v283, align 4
  %v284 = fcmp ole float %v255, %v243
  %v285 = select i1 %v284, i128 %v277, i128 %v254
  br label %b279

b280:                                             ; preds = %entry
  %v288 = and i16 %v238, 7
  %v289 = or i16 %v288, 1
  %v290 = mul i16 %v289, 1
  br label %b286

b286:                                             ; preds = %b298, %b280
  %i291 = phi i16 [ 0, %b280 ], [ %v311, %b298 ]
  %c292 = phi i8 [ %p2, %b280 ], [ %c292, %b298 ]
  %v293 = fcmp ole double %v261, %v256
  %v294 = select i1 %v293, i32 %v276, i32 %v276
  %v295 = xor i1 %v293, %v240
  br i1 true, label %b287, label %b296

b296:                                             ; preds = %b286
  %v297 = and i16 %v247, 15
  switch i16 %v297, label %b299 [
    i16 2, label %b300
    i16 7, label %b301
    i16 12, label %b300
  ]

b300:                                             ; preds = %b296, %b296
  %v302 = fmul double %v261, %p1
  %v303 = call double @llvm.ceil.f64(double %v261)
  %v304 = call i32 @f0(double %v302, i8 %c292, float -1.500000e+00, i1 %v240, float %v260, i8 %p2)
  br label %b298

b301:                                             ; preds = %b296
  %v305 = call double @llvm.fabs.f64(double %v256)
  br label %b298

b299:                                             ; preds = %b296
  %v306 = fmul double %v248, %p1
  br label %b298

b298:                                             ; preds = %b299, %b301, %b300
  %v307 = phi double [ %v302, %b300 ], [ %v256, %b301 ], [ %v306, %b299 ]
  %v308 = phi double [ %v302, %b300 ], [ %v261, %b301 ], [ %v261, %b299 ]
  %v309 = and i64 %v251, 63
  %v310 = getelementptr inbounds double, ptr @g2, i64 %v309
  store double %v256, ptr %v310, align 8
  store i32 %v242, ptr @g0, align 4
  %v311 = add i16 %i291, 1
  %v312 = icmp ne i16 %v311, %v290
  br i1 %v312, label %b286, label %b287

b287:                                             ; preds = %b298, %b286
  %v313 = phi i8 [ %c292, %b286 ], [ 4, %b298 ]
  %v314 = call i1 @llvm.sadd.sat.i1(i1 true, i1 false)
  br label %b279

b279:                                             ; preds = %b287, %b281
  %v315 = phi i1 [ %v284, %b281 ], [ true, %b287 ]
  %v316 = phi i1 [ %v284, %b281 ], [ %v263, %b287 ]
  %v317 = call i64 @llvm.fptosi.sat.i64.f64(double %v261)
  %v318 = fdiv float %v266, %v266
  %v319 = fadd double %v248, %p1
  %v320 = mul i32 %v274, %v273
  %v321 = and i64 %v237, 63
  %v322 = lshr i64 %v317, %v321
  %v323 = and i64 %v251, 3
  %v324 = getelementptr inbounds i32, ptr @g1, i64 %v323
  store i32 %v274, ptr %v324, align 4
  %v325 = fptrunc double %v256 to float
  %v326 = lshr i32 %v320, 2
  %v327 = lshr i32 %v320, 2
  %v328 = add nuw nsw i32 %v326, %v327
  %v329 = sub nsw i32 %v326, %v327
  %v330 = and i32 %v276, 31
  %v331 = shl i32 128, %v330
  %v332 = sub i32 %v320, %v276
  %v333 = and i64 %v235, 63
  %v334 = getelementptr inbounds double, ptr @g3, i64 %v333
  %v335 = load double, ptr %v334, align 8
  %v336 = fsub double %v256, 0.000000e+00
  %v337 = add i32 %v332, %v329
  %v338 = fneg float %v325
  br i1 %v240, label %b339, label %b341

b339:                                             ; preds = %b279
  %v342 = add i64 %v251, %v317
  %v343 = sub i32 %v259, 2147483647
  br label %b341

b341:                                             ; preds = %b339, %b279
  %v344 = phi i32 [ %v337, %b279 ], [ %v332, %b339 ]
  %v345 = phi i64 [ %v322, %b279 ], [ %v317, %b339 ]
  %v346 = fmul float 1.000000e+00, %v249
  %v347 = add i32 -1429215072, %v320
  %v348 = call float @llvm.fma.f32(float %v346, float 1.000000e+06, float %v338)
  %v349 = call i32 @f0(double %v261, i8 %v262, float %v338, i1 %v240, float %v243, i8 %v262)
  %v350 = trunc i32 %v347 to i8
  store i32 %v337, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  %v351 = and i8 %v262, 7
  %v352 = lshr i8 %v350, %v351
  %v353 = fmul double %v335, %v319
  %v354 = and i64 %v235, 63
  %v355 = getelementptr inbounds double, ptr @g2, i64 %v354
  %v356 = load double, ptr %v355, align 8
  %v357 = and i8 %v350, 7
  %v358 = shl i8 %v350, %v357
  %v359 = trunc i32 %v246 to i16
  %v360 = sitofp i16 %v359 to double
  %v361 = call i32 @f0(double %v356, i8 %v262, float %v338, i1 %v315, float %v346, i8 127)
  %v362 = add i32 1073741824, %v347
  %v363 = icmp sgt i32 %v362, 2147483647
  %v364 = select i1 %v363, i32 2147483647, i32 %v328
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v358, i64 10, i1 false)
  %v365 = call float @llvm.trunc.f32(float %v243)
  %v366 = icmp eq i64 %v237, %v345
  %v367 = select i1 %v366, double %v356, double %v360
  %v368 = and i64 %v235, 63
  %v369 = getelementptr inbounds double, ptr @g3, i64 %v368
  %v370 = load double, ptr %v369, align 8
  %v371 = trunc i32 %v320 to i16
  %v372 = uitofp i16 %v371 to double
  %v373 = trunc i64 9007199254740992 to i16
  %v374 = and i64 %v322, 63
  %v375 = getelementptr inbounds double, ptr @g2, i64 %v374
  store double %v256, ptr %v375, align 8
  %v376 = call double @llvm.ceil.f64(double %v367)
  %v377 = add i32 -2147483648, %v349
  %v378 = fneg double %v367
  %v379 = and i64 %v317, 63
  %v380 = getelementptr inbounds double, ptr @g2, i64 %v379
  %v381 = load double, ptr %v380, align 8
  %v382 = and i64 %v322, 3
  %v383 = getelementptr inbounds i32, ptr @g1, i64 %v382
  %v384 = load i32, ptr %v383, align 4
  %v385 = and i64 %v345, 63
  %v386 = getelementptr inbounds double, ptr @g2, i64 %v385
  %v387 = load double, ptr %v386, align 8
  %v388 = add i64 %v322, %v235
  %v389 = sub i16 %v373, %v373
  %v390 = and i64 %v322, 63
  %v391 = getelementptr inbounds double, ptr @g2, i64 %v390
  store double %v261, ptr %v391, align 8
  %v392 = xor i32 %v364, %v361
  %v393 = fsub float %v365, -1.500000e+00
  br i1 %v236, label %b394, label %b395

b394:                                             ; preds = %b341
  %v397 = lshr i32 %v377, 2
  %v398 = lshr i32 %v392, 2
  %v399 = add nuw nsw i32 %v397, %v398
  %v400 = sub nsw i32 %v397, %v398
  br label %b396

b395:                                             ; preds = %b341
  %v401 = fcmp ord float %v346, %v346
  %v402 = fdiv float %v348, %v346
  %v403 = fcmp ugt float %v393, %v338
  %v404 = and i64 %v345, 63
  %v405 = getelementptr inbounds double, ptr @g2, i64 %v404
  store double %v378, ptr %v405, align 8
  br label %b396

b396:                                             ; preds = %b395, %b394
  %v406 = phi i32 [ %v392, %b394 ], [ %v377, %b395 ]
  %v407 = phi i32 [ %v392, %b394 ], [ %v384, %b395 ]
  %v408 = phi i32 [ %v399, %b394 ], [ %v377, %b395 ]
  ret float %v348
}

; Function Attrs: alwaysinline
define double @f3(float %p0) #0 {
entry:
  %v409 = and i1 true, false
  %v410 = lshr i1 false, %v409
  %v411 = sext i1 %v410 to i16
  %v412 = sitofp i16 %v411 to double
  %v413 = fmul double %v412, %v412
  %v414 = fmul double %v412, %v412
  %v415 = sext i16 %v411 to i64
  %v416 = icmp sge i64 %v415, %v415
  %v417 = and i64 %v415, 3
  %v418 = getelementptr inbounds i32, ptr @g0, i64 %v417
  %v419 = zext i1 %v416 to i32
  store i32 %v419, ptr %v418, align 4
  %v420 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 22), align 8
  %v421 = icmp ult i1 true, %v410
  %v422 = fmul double %v412, %v413
  br i1 %v410, label %b423, label %b425

b423:                                             ; preds = %entry
  %v426 = add i32 %v419, %v419
  %v427 = fcmp une float %p0, %p0
  br label %b425

b425:                                             ; preds = %b423, %entry
  %v428 = phi i32 [ %v419, %entry ], [ %v426, %b423 ]
  %v429 = phi i1 [ %v421, %entry ], [ %v427, %b423 ]
  %v430 = phi i32 [ %v419, %entry ], [ %v426, %b423 ]
  %v431 = fsub double %v414, %v413
  %v432 = and i64 %v415, 63
  %v433 = getelementptr inbounds double, ptr @g2, i64 %v432
  store double 5.000000e-01, ptr %v433, align 8
  %v434 = and i64 %v415, 63
  %v435 = getelementptr inbounds double, ptr @g2, i64 %v434
  %v436 = load double, ptr %v435, align 8
  %v437 = sext i32 %v419 to i128
  %v438 = xor i128 %v437, 3
  %v439 = sext i1 %v410 to i8
  %v440 = and i8 %v439, 7
  %v441 = ashr i8 %v439, %v440
  %v442 = and i128 %v437, -1
  %v443 = and i64 %v415, 3
  %v444 = getelementptr inbounds i32, ptr @g1, i64 %v443
  %v445 = load i32, ptr %v444, align 4
  %v448 = and i64 %v415, 7
  %v449 = or i64 %v448, 1
  %v450 = mul i64 %v449, 1
  br label %b446

b446:                                             ; preds = %b461, %b425
  %i451 = phi i64 [ 0, %b425 ], [ %v486, %b461 ]
  %c452 = phi i32 [ %v445, %b425 ], [ %v428, %b461 ]
  %c453 = phi i64 [ -1, %b425 ], [ %c453, %b461 ]
  %c454 = phi i1 [ %v410, %b425 ], [ true, %b461 ]
  %c455 = phi float [ %p0, %b425 ], [ %c455, %b461 ]
  %v456 = call i64 @llvm.abs.i64(i64 %c453, i1 false)
  %v457 = and i64 %i451, 63
  %v458 = getelementptr inbounds double, ptr @g2, i64 %v457
  store double %v420, ptr %v458, align 8
  br i1 %v429, label %b459, label %b460

b459:                                             ; preds = %b446
  %v462 = mul i32 %v430, -1
  %v463 = trunc i64 %i451 to i16
  %v464 = uitofp i16 %v463 to double
  %v465 = icmp ugt i1 true, %v416
  %v466 = select i1 %v465, i1 %v465, i1 %v429
  %v467 = call i32 @f0(double %v464, i8 %v439, float -0.000000e+00, i1 %v421, float %p0, i8 127)
  %v470 = and i32 131072, 7
  %v471 = or i32 %v470, 1
  %v472 = mul i32 %v471, 1
  br label %b468

b468:                                             ; preds = %b468, %b459
  %i473 = phi i32 [ 0, %b459 ], [ %v479, %b468 ]
  %c474 = phi double [ %v464, %b459 ], [ %v412, %b468 ]
  %c475 = phi i64 [ %i451, %b459 ], [ 9223372036854775807, %b468 ]
  %c476 = phi i32 [ %c452, %b459 ], [ %i473, %b468 ]
  %c477 = phi i1 [ %v466, %b459 ], [ %c454, %b468 ]
  %v478 = call i64 @llvm.fptoui.sat.i64.f32(float 1.000000e+06)
  %v479 = add i32 %i473, 1
  %v480 = icmp ult i32 %v479, %v472
  br i1 %v480, label %b468, label %b469

b469:                                             ; preds = %b468
  %v481 = phi i64 [ %c475, %b468 ]
  %v482 = phi i32 [ %c476, %b468 ]
  br label %b461

b460:                                             ; preds = %b446
  %v483 = sub i64 3, %v415
  br label %b461

b461:                                             ; preds = %b460, %b469
  %v484 = phi i1 [ %c454, %b469 ], [ %v429, %b460 ]
  %v485 = phi i64 [ %v456, %b469 ], [ %c453, %b460 ]
  %v486 = add i64 %i451, 1
  %v487 = icmp ult i64 %v486, %v450
  br i1 %v487, label %b446, label %b447

b447:                                             ; preds = %b461
  %v488 = phi i64 [ %v456, %b461 ]
  %v489 = sub i64 %v488, %v415
  %v490 = fmul double %v413, %v413
  %v491 = fdiv double %v436, %v490
  %v492 = fmul float %p0, %p0
  %v493 = sub i64 %v415, %v488
  br i1 %v416, label %b494, label %b495

b494:                                             ; preds = %b447
  %v497 = fsub double %v431, %v436
  br label %b496

b495:                                             ; preds = %b447
  %v498 = and i64 %v489, 3
  %v499 = getelementptr inbounds i32, ptr @g1, i64 %v498
  %v500 = load i32, ptr %v499, align 4
  %v501 = fmul float %p0, %p0
  br label %b496

b496:                                             ; preds = %b495, %b494
  %v502 = phi double [ %v490, %b494 ], [ %v490, %b495 ]
  %v503 = add i32 %v445, %v430
  %v504 = lshr i64 %v415, 2
  %v505 = lshr i64 %v493, 2
  %v506 = add nsw i64 %v504, %v505
  %v507 = sub nsw i64 %v504, %v505
  %v508 = and i16 32767, 15
  switch i16 %v508, label %b510 [
    i16 15, label %b511
    i16 4, label %b511
    i16 8, label %b511
    i16 3, label %b511
    i16 5, label %b511
  ]

b511:                                             ; preds = %b496, %b496, %b496, %b496, %b496
  %v512 = lshr i32 %v428, 2
  %v513 = lshr i32 %v503, 2
  %v514 = add nuw i32 %v512, %v513
  %v515 = sub nsw i32 %v512, %v513
  %v516 = fmul float %p0, %v492
  br label %b509

b510:                                             ; preds = %b496
  %v517 = lshr i32 %v503, 2
  %v518 = lshr i32 2, 2
  %v519 = add nuw i32 %v517, %v518
  %v520 = sub nsw i32 %v517, %v518
  %v521 = call float @f1(double 1.024000e+03, double %v491, i16 %v411)
  br i1 %v416, label %b522, label %b523

b522:                                             ; preds = %b510
  br i1 %v416, label %b525, label %b527

b525:                                             ; preds = %b522
  %v528 = mul i1 true, true
  %v531 = and i16 %v411, 7
  %v532 = or i16 %v531, 1
  %v533 = mul i16 %v532, 3
  br label %b529

b529:                                             ; preds = %b529, %b525
  %i534 = phi i16 [ 0, %b525 ], [ %v538, %b529 ]
  %c535 = phi i16 [ %v411, %b525 ], [ %c535, %b529 ]
  %c536 = phi i64 [ %v507, %b525 ], [ %c536, %b529 ]
  %c537 = phi i128 [ %v442, %b525 ], [ %v438, %b529 ]
  %v538 = add i16 %i534, 3
  %v539 = icmp ult i16 %v538, %v533
  br i1 %v539, label %b529, label %b530

b530:                                             ; preds = %b529
  %v540 = phi i128 [ %v438, %b529 ]
  %v541 = phi i16 [ %i534, %b529 ]
  %v542 = phi i64 [ %v506, %b529 ]
  br label %b527

b527:                                             ; preds = %b530, %b522
  %v543 = phi i16 [ %v411, %b522 ], [ %v541, %b530 ]
  %v544 = phi i128 [ 9223372036854775807, %b522 ], [ %v442, %b530 ]
  br label %b524

b523:                                             ; preds = %b510
  br label %b524

b524:                                             ; preds = %b523, %b527
  %v545 = phi i128 [ %v442, %b527 ], [ %v437, %b523 ]
  br label %b509

b509:                                             ; preds = %b524, %b511
  %v546 = phi i32 [ %v514, %b511 ], [ %v503, %b524 ]
  %v547 = phi i32 [ %v515, %b511 ], [ %v520, %b524 ]
  ret double %v431
}

; Function Attrs: alwaysinline
define float @f4(double %p0, i16 %p1, i128 %p2) #0 {
entry:
  %v548 = call float @f1(double %p0, double -1.500000e+00, i16 %p1)
  %v549 = add i128 %p2, %p2
  %v550 = trunc i128 %p2 to i32
  store i32 %v550, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 2), align 4
  %v551 = fcmp uno float %v548, %v548
  %v552 = select i1 %v551, float %v548, float %v548
  br i1 %v551, label %b553, label %b555

b553:                                             ; preds = %entry
  %v556 = fmul float %v552, %v552
  %v557 = icmp ult i32 %v550, %v550
  %v558 = zext i16 %p1 to i64
  %v559 = icmp sge i64 %v558, %v558
  %v560 = select i1 %v559, float %v552, float %v556
  %v561 = sub i64 %v558, %v558
  br label %b555

b555:                                             ; preds = %b553, %entry
  %v562 = phi i64 [ -3867652476478662523, %entry ], [ %v561, %b553 ]
  %v563 = phi i1 [ %v551, %entry ], [ %v559, %b553 ]
  br i1 %v563, label %b564, label %b565

b564:                                             ; preds = %b555
  %v567 = and i64 %v562, 3
  %v568 = getelementptr inbounds i32, ptr @g1, i64 %v567
  store i32 %v550, ptr %v568, align 4
  %v569 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 2), align 8
  br label %b566

b565:                                             ; preds = %b555
  %v570 = lshr i32 %v550, 2
  %v571 = lshr i32 %v550, 2
  %v572 = add nuw nsw i32 %v570, %v571
  %v573 = sub nsw i32 %v570, %v571
  store i32 %v573, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  %v574 = trunc i128 %p2 to i8
  %v575 = or i8 %v574, -128
  %v576 = mul i128 %v549, %v549
  br label %b566

b566:                                             ; preds = %b565, %b564
  %v577 = phi double [ %v569, %b564 ], [ %p0, %b565 ]
  %v578 = phi double [ %v569, %b564 ], [ %p0, %b565 ]
  %v579 = phi double [ %p0, %b564 ], [ %p0, %b565 ]
  %v580 = fcmp ogt float %v548, %v552
  %v581 = or i32 0, 1
  %v582 = lshr i32 %v550, 1
  %v583 = sdiv i32 %v582, %v581
  %v584 = call { i32, i1 } @llvm.uadd.with.overflow.i32(i32 %v550, i32 %v550)
  %v585 = extractvalue { i32, i1 } %v584, 0
  %v586 = extractvalue { i32, i1 } %v584, 1
  %v587 = fsub double %p0, 1.024000e+03
  %v588 = and i32 2147483647, 31
  %v589 = lshr i32 %v550, %v588
  %v590 = and i64 %v562, 3
  %v591 = getelementptr inbounds i32, ptr @g1, i64 %v590
  %v592 = load i32, ptr %v591, align 4
  %v593 = and i64 %v562, 63
  %v594 = getelementptr inbounds double, ptr @g2, i64 %v593
  %v595 = load double, ptr %v594, align 8
  %v596 = trunc i32 %v585 to i8
  %v597 = and i8 %v596, 7
  %v598 = shl i8 %v596, %v597
  %v599 = sub i64 %v562, %v562
  %v600 = sub i32 %v550, %v585
  %v601 = sub i16 %p1, %p1
  br i1 %v551, label %b602, label %b603

b602:                                             ; preds = %b566
  %v605 = or i64 %v562, 1
  %v606 = lshr i64 %v562, 1
  %v607 = sdiv i64 %v606, %v605
  store double %p0, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 24), align 8
  %v608 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  br label %b604

b603:                                             ; preds = %b566
  %v609 = call i16 @llvm.fptosi.sat.i16.f32(float %v548)
  %v610 = and i64 %v562, 3
  %v611 = getelementptr inbounds i32, ptr @g0, i64 %v610
  store i32 %v592, ptr %v611, align 4
  %v612 = or i64 %v562, %v599
  %v613 = sub i32 %v589, %v585
  %v614 = call double @llvm.ceil.f64(double %v587)
  br label %b604

b604:                                             ; preds = %b603, %b602
  %v615 = phi i64 [ %v607, %b602 ], [ %v562, %b603 ]
  %v616 = mul i1 %v586, false
  %v617 = call i64 @llvm.smax.i64(i64 %v562, i64 %v599)
  %v618 = and i64 %v617, 63
  %v619 = getelementptr inbounds double, ptr @g2, i64 %v618
  store double %v579, ptr %v619, align 8
  %v620 = lshr i8 %v596, 2
  %v621 = lshr i8 %v598, 2
  %v622 = add nsw i8 %v620, %v621
  %v623 = sub nsw i8 %v620, %v621
  %v624 = fadd double %v578, 3.000000e+00
  %v625 = fneg float %v548
  %v626 = and i128 %p2, 127
  %v627 = ashr i128 0, %v626
  %v628 = call float @llvm.fma.f32(float %v548, float %v625, float %v625)
  %v629 = icmp slt i8 %v622, %v622
  %v630 = select i1 %v629, i8 %v596, i8 %v623
  %v631 = sub i64 %v615, 1
  %v632 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 2), align 4
  %v633 = fadd double %v624, %v577
  %v634 = fdiv double 1.000000e+06, %v624
  %v635 = mul i32 %v589, %v600
  %v636 = and i64 %v631, 63
  %v637 = getelementptr inbounds double, ptr @g3, i64 %v636
  %v638 = load double, ptr %v637, align 8
  ret float %v552
}

; Function Attrs: noinline
define i64 @f5() #1 {
entry:
  %v639 = sub i32 32, 8388608
  %v640 = trunc i32 %v639 to i1
  %v641 = or i1 %v640, %v640
  %v642 = add i32 %v639, 807188045
  %v643 = sext i1 %v641 to i16
  %v644 = uitofp i16 %v643 to double
  %v645 = fmul double %v644, %v644
  %v646 = fcmp ord double %v645, %v644
  %v647 = select i1 %v646, i1 %v646, i1 %v640
  br i1 %v641, label %b648, label %b650

b648:                                             ; preds = %entry
  %v651 = sext i1 %v647 to i16
  %v652 = uitofp i16 %v651 to float
  %v653 = trunc i16 %v643 to i8
  %v654 = call i32 @f0(double %v644, i8 3, float %v652, i1 %v641, float -1.500000e+00, i8 %v653)
  %v655 = sext i1 %v640 to i64
  %v656 = icmp ugt i32 %v642, %v639
  %v657 = sub i8 %v653, %v653
  %v658 = mul i64 9007199254740992, %v655
  br label %b650

b650:                                             ; preds = %b648, %entry
  %v659 = phi i8 [ -128, %entry ], [ %v653, %b648 ]
  %v660 = phi i8 [ 1, %entry ], [ %v657, %b648 ]
  %v661 = phi i8 [ 1, %entry ], [ %v657, %b648 ]
  %v662 = add i8 %v660, 127
  br i1 %v641, label %b663, label %b665

b663:                                             ; preds = %b650
  %v666 = fadd double %v644, %v645
  %v667 = trunc i32 %v639 to i16
  %v668 = uitofp i16 %v667 to float
  br label %b665

b665:                                             ; preds = %b663, %b650
  %v669 = phi float [ 0.000000e+00, %b650 ], [ %v668, %b663 ]
  %v670 = phi double [ 3.000000e+00, %b650 ], [ %v645, %b663 ]
  %v671 = zext i16 %v643 to i64
  %v672 = add i64 %v671, %v671
  %v673 = fmul double %v644, %v645
  %v674 = call double @llvm.fabs.f64(double %v670)
  %v675 = and i64 %v672, 63
  %v676 = getelementptr inbounds double, ptr @g3, i64 %v675
  %v677 = load double, ptr %v676, align 8
  %v678 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 30), align 8
  %v679 = mul i32 %v642, 0
  %v680 = and i64 %v671, %v671
  %v681 = xor i64 -1, %v671
  %v682 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 54), align 8
  %v683 = and i32 %v679, 31
  %v684 = lshr i32 %v639, %v683
  %v685 = and i64 %v680, 63
  %v686 = getelementptr inbounds double, ptr @g2, i64 %v685
  store double %v645, ptr %v686, align 8
  %v687 = mul i8 %v661, %v660
  %v688 = fptrunc double %v674 to float
  %v689 = call i64 @llvm.bswap.i64(i64 %v672)
  %v690 = sext i64 %v689 to i128
  %v691 = trunc i128 %v690 to i64
  %v692 = and i64 %v680, %v691
  br i1 %v647, label %b693, label %b694

b693:                                             ; preds = %b665
  %v696 = call i8 @llvm.ctpop.i8(i8 %v660)
  %v697 = zext i8 %v661 to i16
  %v698 = uitofp i16 %v697 to double
  br label %b695

b694:                                             ; preds = %b665
  %v699 = fmul double %v674, %v682
  %v700 = call i32 @llvm.fptoui.sat.i32.f64(double %v677)
  %v701 = fsub double %v699, %v682
  br label %b695

b695:                                             ; preds = %b694, %b693
  %v702 = phi i8 [ %v696, %b693 ], [ %v662, %b694 ]
  %v703 = phi double [ %v678, %b693 ], [ %v682, %b694 ]
  %v704 = trunc i128 %v690 to i64
  %v705 = fcmp uno double %v673, %v703
  %v706 = and i32 -2147483648, 31
  %v707 = ashr i32 %v639, %v706
  %v708 = trunc i32 %v684 to i16
  %v709 = sitofp i16 %v708 to double
  %v710 = or i8 %v687, %v687
  %v711 = fcmp ueq double 1.024000e+03, %v703
  %v712 = select i1 %v711, i32 %v684, i32 2
  %v713 = fcmp uno float %v669, %v669
  %v714 = select i1 %v713, float 1.024000e+03, float %v669
  %v715 = call float @llvm.copysign.f32(float %v688, float %v714)
  %v716 = sub i64 %v680, %v704
  %v717 = fneg float %v669
  %v718 = fneg float -1.500000e+00
  %v719 = call i64 @llvm.cttz.i64(i64 %v716, i1 false)
  br i1 %v647, label %b720, label %b721

b720:                                             ; preds = %b695
  %v723 = and i1 %v647, %v711
  %v724 = fcmp ueq double %v644, %v709
  %v725 = select i1 %v724, float %v715, float %v717
  %v726 = call float @f4(double 0.000000e+00, i16 %v708, i128 %v690)
  br label %b722

b721:                                             ; preds = %b695
  %v727 = fadd float %v715, 3.000000e+00
  br label %b722

b722:                                             ; preds = %b721, %b720
  %v728 = phi float [ %v718, %b720 ], [ %v718, %b721 ]
  %v729 = phi float [ %v726, %b720 ], [ %v727, %b721 ]
  %v730 = fmul float %v728, %v718
  %v731 = add i64 %v672, %v704
  br i1 %v705, label %b732, label %b733

b732:                                             ; preds = %b722
  %v735 = fdiv float %v730, %v688
  %v736 = xor i64 %v692, 9223372036854775807
  %v737 = and i32 %v679, 31
  %v738 = shl i32 -1, %v737
  br label %b734

b733:                                             ; preds = %b722
  %v739 = and i64 -1, 63
  %v740 = getelementptr inbounds double, ptr @g3, i64 %v739
  store double %v673, ptr %v740, align 8
  %v741 = call i64 @llvm.fptoui.sat.i64.f32(float %v728)
  br label %b734

b734:                                             ; preds = %b733, %b732
  %v742 = phi i64 [ %v731, %b732 ], [ %v741, %b733 ]
  %v743 = phi i32 [ %v707, %b732 ], [ 0, %b733 ]
  %v744 = phi float [ %v735, %b732 ], [ %v730, %b733 ]
  %v745 = or i32 %v707, %v707
  %v746 = and i32 %v639, %v707
  br i1 %v705, label %b747, label %b748

b747:                                             ; preds = %b734
  br label %b749

b748:                                             ; preds = %b734
  br label %b749

b749:                                             ; preds = %b748, %b747
  %v750 = phi i32 [ %v746, %b747 ], [ 1308536755, %b748 ]
  %v751 = phi i32 [ %v746, %b747 ], [ %v745, %b748 ]
  ret i64 %v719
}

define i32 @main() {
entry:
  %v752 = call i32 @f0(double 1.000000e+06, i8 -1, float 0.000000e+00, i1 false, float 0.000000e+00, i8 1)
  %v753 = zext i32 %v752 to i64
  %v754 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v755 = mul i64 %v754, 6364136223846793005
  %v756 = xor i64 %v755, %v753
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v756)
  %v757 = call float @f1(double 0.000000e+00, double 1.024000e+03, i16 -32768)
  %v758 = fcmp uno float %v757, %v757
  %v759 = select i1 %v758, float 1.000000e+00, float %v757
  %v760 = bitcast float %v759 to i32
  %v761 = zext i32 %v760 to i64
  %v762 = call i64 @llvm.fshl.i64(i64 %v756, i64 %v756, i64 7)
  %v763 = mul i64 %v762, 6364136223846793005
  %v764 = xor i64 %v763, %v761
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v764)
  %v765 = call float @f1(double 0.000000e+00, double -7.250000e+00, i16 -1)
  %v766 = fcmp uno float %v765, %v765
  %v767 = select i1 %v766, float 1.000000e+00, float %v765
  %v768 = bitcast float %v767 to i32
  %v769 = zext i32 %v768 to i64
  %v770 = call i64 @llvm.fshl.i64(i64 %v764, i64 %v764, i64 7)
  %v771 = mul i64 %v770, 6364136223846793005
  %v772 = xor i64 %v771, %v769
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v772)
  %v773 = call float @f2(i32 -1, double 5.000000e-01, i8 127, i32 3, i32 2097152, i128 -5095836221555624000)
  %v774 = fcmp uno float %v773, %v773
  %v775 = select i1 %v774, float 1.000000e+00, float %v773
  %v776 = bitcast float %v775 to i32
  %v777 = zext i32 %v776 to i64
  %v778 = call i64 @llvm.fshl.i64(i64 %v772, i64 %v772, i64 7)
  %v779 = mul i64 %v778, 6364136223846793005
  %v780 = xor i64 %v779, %v777
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v780)
  %v781 = call float @f2(i32 4194304, double 1.000000e+00, i8 -128, i32 0, i32 2, i128 9223372036854775807)
  %v782 = fcmp uno float %v781, %v781
  %v783 = select i1 %v782, float 1.000000e+00, float %v781
  %v784 = bitcast float %v783 to i32
  %v785 = zext i32 %v784 to i64
  %v786 = call i64 @llvm.fshl.i64(i64 %v780, i64 %v780, i64 7)
  %v787 = mul i64 %v786, 6364136223846793005
  %v788 = xor i64 %v787, %v785
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v788)
  %v789 = call double @f3(float 0.000000e+00)
  %v790 = fcmp uno double %v789, %v789
  %v791 = select i1 %v790, double 1.000000e+00, double %v789
  %v792 = bitcast double %v791 to i64
  %v793 = call i64 @llvm.fshl.i64(i64 %v788, i64 %v788, i64 7)
  %v794 = mul i64 %v793, 6364136223846793005
  %v795 = xor i64 %v794, %v792
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v795)
  %v796 = call float @f4(double 0.000000e+00, i16 4, i128 -1)
  %v797 = fcmp uno float %v796, %v796
  %v798 = select i1 %v797, float 1.000000e+00, float %v796
  %v799 = bitcast float %v798 to i32
  %v800 = zext i32 %v799 to i64
  %v801 = call i64 @llvm.fshl.i64(i64 %v795, i64 %v795, i64 7)
  %v802 = mul i64 %v801, 6364136223846793005
  %v803 = xor i64 %v802, %v800
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v803)
  %v804 = call i64 @f5()
  %v805 = call i64 @llvm.fshl.i64(i64 %v803, i64 %v803, i64 7)
  %v806 = mul i64 %v805, 6364136223846793005
  %v807 = xor i64 %v806, %v804
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v807)
  %v808 = load i32, ptr @g0, align 4
  %v809 = zext i32 %v808 to i64
  %v810 = call i64 @llvm.fshl.i64(i64 %v807, i64 %v807, i64 7)
  %v811 = mul i64 %v810, 6364136223846793005
  %v812 = xor i64 %v811, %v809
  %v813 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  %v814 = zext i32 %v813 to i64
  %v815 = call i64 @llvm.fshl.i64(i64 %v812, i64 %v812, i64 7)
  %v816 = mul i64 %v815, 6364136223846793005
  %v817 = xor i64 %v816, %v814
  %v818 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 2), align 4
  %v819 = zext i32 %v818 to i64
  %v820 = call i64 @llvm.fshl.i64(i64 %v817, i64 %v817, i64 7)
  %v821 = mul i64 %v820, 6364136223846793005
  %v822 = xor i64 %v821, %v819
  %v823 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  %v824 = zext i32 %v823 to i64
  %v825 = call i64 @llvm.fshl.i64(i64 %v822, i64 %v822, i64 7)
  %v826 = mul i64 %v825, 6364136223846793005
  %v827 = xor i64 %v826, %v824
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v827)
  %v828 = load i32, ptr @g1, align 4
  %v829 = zext i32 %v828 to i64
  %v830 = call i64 @llvm.fshl.i64(i64 %v827, i64 %v827, i64 7)
  %v831 = mul i64 %v830, 6364136223846793005
  %v832 = xor i64 %v831, %v829
  %v833 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 1), align 4
  %v834 = zext i32 %v833 to i64
  %v835 = call i64 @llvm.fshl.i64(i64 %v832, i64 %v832, i64 7)
  %v836 = mul i64 %v835, 6364136223846793005
  %v837 = xor i64 %v836, %v834
  %v838 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 2), align 4
  %v839 = zext i32 %v838 to i64
  %v840 = call i64 @llvm.fshl.i64(i64 %v837, i64 %v837, i64 7)
  %v841 = mul i64 %v840, 6364136223846793005
  %v842 = xor i64 %v841, %v839
  %v843 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 3), align 4
  %v844 = zext i32 %v843 to i64
  %v845 = call i64 @llvm.fshl.i64(i64 %v842, i64 %v842, i64 7)
  %v846 = mul i64 %v845, 6364136223846793005
  %v847 = xor i64 %v846, %v844
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v847)
  %v848 = load double, ptr @g2, align 8
  %v849 = fcmp uno double %v848, %v848
  %v850 = select i1 %v849, double 1.000000e+00, double %v848
  %v851 = bitcast double %v850 to i64
  %v852 = call i64 @llvm.fshl.i64(i64 %v847, i64 %v847, i64 7)
  %v853 = mul i64 %v852, 6364136223846793005
  %v854 = xor i64 %v853, %v851
  %v855 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 1), align 8
  %v856 = fcmp uno double %v855, %v855
  %v857 = select i1 %v856, double 1.000000e+00, double %v855
  %v858 = bitcast double %v857 to i64
  %v859 = call i64 @llvm.fshl.i64(i64 %v854, i64 %v854, i64 7)
  %v860 = mul i64 %v859, 6364136223846793005
  %v861 = xor i64 %v860, %v858
  %v862 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 2), align 8
  %v863 = fcmp uno double %v862, %v862
  %v864 = select i1 %v863, double 1.000000e+00, double %v862
  %v865 = bitcast double %v864 to i64
  %v866 = call i64 @llvm.fshl.i64(i64 %v861, i64 %v861, i64 7)
  %v867 = mul i64 %v866, 6364136223846793005
  %v868 = xor i64 %v867, %v865
  %v869 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 3), align 8
  %v870 = fcmp uno double %v869, %v869
  %v871 = select i1 %v870, double 1.000000e+00, double %v869
  %v872 = bitcast double %v871 to i64
  %v873 = call i64 @llvm.fshl.i64(i64 %v868, i64 %v868, i64 7)
  %v874 = mul i64 %v873, 6364136223846793005
  %v875 = xor i64 %v874, %v872
  %v876 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 4), align 8
  %v877 = fcmp uno double %v876, %v876
  %v878 = select i1 %v877, double 1.000000e+00, double %v876
  %v879 = bitcast double %v878 to i64
  %v880 = call i64 @llvm.fshl.i64(i64 %v875, i64 %v875, i64 7)
  %v881 = mul i64 %v880, 6364136223846793005
  %v882 = xor i64 %v881, %v879
  %v883 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 5), align 8
  %v884 = fcmp uno double %v883, %v883
  %v885 = select i1 %v884, double 1.000000e+00, double %v883
  %v886 = bitcast double %v885 to i64
  %v887 = call i64 @llvm.fshl.i64(i64 %v882, i64 %v882, i64 7)
  %v888 = mul i64 %v887, 6364136223846793005
  %v889 = xor i64 %v888, %v886
  %v890 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 6), align 8
  %v891 = fcmp uno double %v890, %v890
  %v892 = select i1 %v891, double 1.000000e+00, double %v890
  %v893 = bitcast double %v892 to i64
  %v894 = call i64 @llvm.fshl.i64(i64 %v889, i64 %v889, i64 7)
  %v895 = mul i64 %v894, 6364136223846793005
  %v896 = xor i64 %v895, %v893
  %v897 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 7), align 8
  %v898 = fcmp uno double %v897, %v897
  %v899 = select i1 %v898, double 1.000000e+00, double %v897
  %v900 = bitcast double %v899 to i64
  %v901 = call i64 @llvm.fshl.i64(i64 %v896, i64 %v896, i64 7)
  %v902 = mul i64 %v901, 6364136223846793005
  %v903 = xor i64 %v902, %v900
  %v904 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 8), align 8
  %v905 = fcmp uno double %v904, %v904
  %v906 = select i1 %v905, double 1.000000e+00, double %v904
  %v907 = bitcast double %v906 to i64
  %v908 = call i64 @llvm.fshl.i64(i64 %v903, i64 %v903, i64 7)
  %v909 = mul i64 %v908, 6364136223846793005
  %v910 = xor i64 %v909, %v907
  %v911 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 9), align 8
  %v912 = fcmp uno double %v911, %v911
  %v913 = select i1 %v912, double 1.000000e+00, double %v911
  %v914 = bitcast double %v913 to i64
  %v915 = call i64 @llvm.fshl.i64(i64 %v910, i64 %v910, i64 7)
  %v916 = mul i64 %v915, 6364136223846793005
  %v917 = xor i64 %v916, %v914
  %v918 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 10), align 8
  %v919 = fcmp uno double %v918, %v918
  %v920 = select i1 %v919, double 1.000000e+00, double %v918
  %v921 = bitcast double %v920 to i64
  %v922 = call i64 @llvm.fshl.i64(i64 %v917, i64 %v917, i64 7)
  %v923 = mul i64 %v922, 6364136223846793005
  %v924 = xor i64 %v923, %v921
  %v925 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 11), align 8
  %v926 = fcmp uno double %v925, %v925
  %v927 = select i1 %v926, double 1.000000e+00, double %v925
  %v928 = bitcast double %v927 to i64
  %v929 = call i64 @llvm.fshl.i64(i64 %v924, i64 %v924, i64 7)
  %v930 = mul i64 %v929, 6364136223846793005
  %v931 = xor i64 %v930, %v928
  %v932 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 12), align 8
  %v933 = fcmp uno double %v932, %v932
  %v934 = select i1 %v933, double 1.000000e+00, double %v932
  %v935 = bitcast double %v934 to i64
  %v936 = call i64 @llvm.fshl.i64(i64 %v931, i64 %v931, i64 7)
  %v937 = mul i64 %v936, 6364136223846793005
  %v938 = xor i64 %v937, %v935
  %v939 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 13), align 8
  %v940 = fcmp uno double %v939, %v939
  %v941 = select i1 %v940, double 1.000000e+00, double %v939
  %v942 = bitcast double %v941 to i64
  %v943 = call i64 @llvm.fshl.i64(i64 %v938, i64 %v938, i64 7)
  %v944 = mul i64 %v943, 6364136223846793005
  %v945 = xor i64 %v944, %v942
  %v946 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 14), align 8
  %v947 = fcmp uno double %v946, %v946
  %v948 = select i1 %v947, double 1.000000e+00, double %v946
  %v949 = bitcast double %v948 to i64
  %v950 = call i64 @llvm.fshl.i64(i64 %v945, i64 %v945, i64 7)
  %v951 = mul i64 %v950, 6364136223846793005
  %v952 = xor i64 %v951, %v949
  %v953 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 15), align 8
  %v954 = fcmp uno double %v953, %v953
  %v955 = select i1 %v954, double 1.000000e+00, double %v953
  %v956 = bitcast double %v955 to i64
  %v957 = call i64 @llvm.fshl.i64(i64 %v952, i64 %v952, i64 7)
  %v958 = mul i64 %v957, 6364136223846793005
  %v959 = xor i64 %v958, %v956
  %v960 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 16), align 8
  %v961 = fcmp uno double %v960, %v960
  %v962 = select i1 %v961, double 1.000000e+00, double %v960
  %v963 = bitcast double %v962 to i64
  %v964 = call i64 @llvm.fshl.i64(i64 %v959, i64 %v959, i64 7)
  %v965 = mul i64 %v964, 6364136223846793005
  %v966 = xor i64 %v965, %v963
  %v967 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 17), align 8
  %v968 = fcmp uno double %v967, %v967
  %v969 = select i1 %v968, double 1.000000e+00, double %v967
  %v970 = bitcast double %v969 to i64
  %v971 = call i64 @llvm.fshl.i64(i64 %v966, i64 %v966, i64 7)
  %v972 = mul i64 %v971, 6364136223846793005
  %v973 = xor i64 %v972, %v970
  %v974 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 18), align 8
  %v975 = fcmp uno double %v974, %v974
  %v976 = select i1 %v975, double 1.000000e+00, double %v974
  %v977 = bitcast double %v976 to i64
  %v978 = call i64 @llvm.fshl.i64(i64 %v973, i64 %v973, i64 7)
  %v979 = mul i64 %v978, 6364136223846793005
  %v980 = xor i64 %v979, %v977
  %v981 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 19), align 8
  %v982 = fcmp uno double %v981, %v981
  %v983 = select i1 %v982, double 1.000000e+00, double %v981
  %v984 = bitcast double %v983 to i64
  %v985 = call i64 @llvm.fshl.i64(i64 %v980, i64 %v980, i64 7)
  %v986 = mul i64 %v985, 6364136223846793005
  %v987 = xor i64 %v986, %v984
  %v988 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 20), align 8
  %v989 = fcmp uno double %v988, %v988
  %v990 = select i1 %v989, double 1.000000e+00, double %v988
  %v991 = bitcast double %v990 to i64
  %v992 = call i64 @llvm.fshl.i64(i64 %v987, i64 %v987, i64 7)
  %v993 = mul i64 %v992, 6364136223846793005
  %v994 = xor i64 %v993, %v991
  %v995 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 21), align 8
  %v996 = fcmp uno double %v995, %v995
  %v997 = select i1 %v996, double 1.000000e+00, double %v995
  %v998 = bitcast double %v997 to i64
  %v999 = call i64 @llvm.fshl.i64(i64 %v994, i64 %v994, i64 7)
  %v1000 = mul i64 %v999, 6364136223846793005
  %v1001 = xor i64 %v1000, %v998
  %v1002 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 22), align 8
  %v1003 = fcmp uno double %v1002, %v1002
  %v1004 = select i1 %v1003, double 1.000000e+00, double %v1002
  %v1005 = bitcast double %v1004 to i64
  %v1006 = call i64 @llvm.fshl.i64(i64 %v1001, i64 %v1001, i64 7)
  %v1007 = mul i64 %v1006, 6364136223846793005
  %v1008 = xor i64 %v1007, %v1005
  %v1009 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 23), align 8
  %v1010 = fcmp uno double %v1009, %v1009
  %v1011 = select i1 %v1010, double 1.000000e+00, double %v1009
  %v1012 = bitcast double %v1011 to i64
  %v1013 = call i64 @llvm.fshl.i64(i64 %v1008, i64 %v1008, i64 7)
  %v1014 = mul i64 %v1013, 6364136223846793005
  %v1015 = xor i64 %v1014, %v1012
  %v1016 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 24), align 8
  %v1017 = fcmp uno double %v1016, %v1016
  %v1018 = select i1 %v1017, double 1.000000e+00, double %v1016
  %v1019 = bitcast double %v1018 to i64
  %v1020 = call i64 @llvm.fshl.i64(i64 %v1015, i64 %v1015, i64 7)
  %v1021 = mul i64 %v1020, 6364136223846793005
  %v1022 = xor i64 %v1021, %v1019
  %v1023 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 25), align 8
  %v1024 = fcmp uno double %v1023, %v1023
  %v1025 = select i1 %v1024, double 1.000000e+00, double %v1023
  %v1026 = bitcast double %v1025 to i64
  %v1027 = call i64 @llvm.fshl.i64(i64 %v1022, i64 %v1022, i64 7)
  %v1028 = mul i64 %v1027, 6364136223846793005
  %v1029 = xor i64 %v1028, %v1026
  %v1030 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 26), align 8
  %v1031 = fcmp uno double %v1030, %v1030
  %v1032 = select i1 %v1031, double 1.000000e+00, double %v1030
  %v1033 = bitcast double %v1032 to i64
  %v1034 = call i64 @llvm.fshl.i64(i64 %v1029, i64 %v1029, i64 7)
  %v1035 = mul i64 %v1034, 6364136223846793005
  %v1036 = xor i64 %v1035, %v1033
  %v1037 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 27), align 8
  %v1038 = fcmp uno double %v1037, %v1037
  %v1039 = select i1 %v1038, double 1.000000e+00, double %v1037
  %v1040 = bitcast double %v1039 to i64
  %v1041 = call i64 @llvm.fshl.i64(i64 %v1036, i64 %v1036, i64 7)
  %v1042 = mul i64 %v1041, 6364136223846793005
  %v1043 = xor i64 %v1042, %v1040
  %v1044 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 28), align 8
  %v1045 = fcmp uno double %v1044, %v1044
  %v1046 = select i1 %v1045, double 1.000000e+00, double %v1044
  %v1047 = bitcast double %v1046 to i64
  %v1048 = call i64 @llvm.fshl.i64(i64 %v1043, i64 %v1043, i64 7)
  %v1049 = mul i64 %v1048, 6364136223846793005
  %v1050 = xor i64 %v1049, %v1047
  %v1051 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 29), align 8
  %v1052 = fcmp uno double %v1051, %v1051
  %v1053 = select i1 %v1052, double 1.000000e+00, double %v1051
  %v1054 = bitcast double %v1053 to i64
  %v1055 = call i64 @llvm.fshl.i64(i64 %v1050, i64 %v1050, i64 7)
  %v1056 = mul i64 %v1055, 6364136223846793005
  %v1057 = xor i64 %v1056, %v1054
  %v1058 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 30), align 8
  %v1059 = fcmp uno double %v1058, %v1058
  %v1060 = select i1 %v1059, double 1.000000e+00, double %v1058
  %v1061 = bitcast double %v1060 to i64
  %v1062 = call i64 @llvm.fshl.i64(i64 %v1057, i64 %v1057, i64 7)
  %v1063 = mul i64 %v1062, 6364136223846793005
  %v1064 = xor i64 %v1063, %v1061
  %v1065 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 31), align 8
  %v1066 = fcmp uno double %v1065, %v1065
  %v1067 = select i1 %v1066, double 1.000000e+00, double %v1065
  %v1068 = bitcast double %v1067 to i64
  %v1069 = call i64 @llvm.fshl.i64(i64 %v1064, i64 %v1064, i64 7)
  %v1070 = mul i64 %v1069, 6364136223846793005
  %v1071 = xor i64 %v1070, %v1068
  %v1072 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 32), align 8
  %v1073 = fcmp uno double %v1072, %v1072
  %v1074 = select i1 %v1073, double 1.000000e+00, double %v1072
  %v1075 = bitcast double %v1074 to i64
  %v1076 = call i64 @llvm.fshl.i64(i64 %v1071, i64 %v1071, i64 7)
  %v1077 = mul i64 %v1076, 6364136223846793005
  %v1078 = xor i64 %v1077, %v1075
  %v1079 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 33), align 8
  %v1080 = fcmp uno double %v1079, %v1079
  %v1081 = select i1 %v1080, double 1.000000e+00, double %v1079
  %v1082 = bitcast double %v1081 to i64
  %v1083 = call i64 @llvm.fshl.i64(i64 %v1078, i64 %v1078, i64 7)
  %v1084 = mul i64 %v1083, 6364136223846793005
  %v1085 = xor i64 %v1084, %v1082
  %v1086 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 34), align 8
  %v1087 = fcmp uno double %v1086, %v1086
  %v1088 = select i1 %v1087, double 1.000000e+00, double %v1086
  %v1089 = bitcast double %v1088 to i64
  %v1090 = call i64 @llvm.fshl.i64(i64 %v1085, i64 %v1085, i64 7)
  %v1091 = mul i64 %v1090, 6364136223846793005
  %v1092 = xor i64 %v1091, %v1089
  %v1093 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 35), align 8
  %v1094 = fcmp uno double %v1093, %v1093
  %v1095 = select i1 %v1094, double 1.000000e+00, double %v1093
  %v1096 = bitcast double %v1095 to i64
  %v1097 = call i64 @llvm.fshl.i64(i64 %v1092, i64 %v1092, i64 7)
  %v1098 = mul i64 %v1097, 6364136223846793005
  %v1099 = xor i64 %v1098, %v1096
  %v1100 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 36), align 8
  %v1101 = fcmp uno double %v1100, %v1100
  %v1102 = select i1 %v1101, double 1.000000e+00, double %v1100
  %v1103 = bitcast double %v1102 to i64
  %v1104 = call i64 @llvm.fshl.i64(i64 %v1099, i64 %v1099, i64 7)
  %v1105 = mul i64 %v1104, 6364136223846793005
  %v1106 = xor i64 %v1105, %v1103
  %v1107 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 37), align 8
  %v1108 = fcmp uno double %v1107, %v1107
  %v1109 = select i1 %v1108, double 1.000000e+00, double %v1107
  %v1110 = bitcast double %v1109 to i64
  %v1111 = call i64 @llvm.fshl.i64(i64 %v1106, i64 %v1106, i64 7)
  %v1112 = mul i64 %v1111, 6364136223846793005
  %v1113 = xor i64 %v1112, %v1110
  %v1114 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 38), align 8
  %v1115 = fcmp uno double %v1114, %v1114
  %v1116 = select i1 %v1115, double 1.000000e+00, double %v1114
  %v1117 = bitcast double %v1116 to i64
  %v1118 = call i64 @llvm.fshl.i64(i64 %v1113, i64 %v1113, i64 7)
  %v1119 = mul i64 %v1118, 6364136223846793005
  %v1120 = xor i64 %v1119, %v1117
  %v1121 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 39), align 8
  %v1122 = fcmp uno double %v1121, %v1121
  %v1123 = select i1 %v1122, double 1.000000e+00, double %v1121
  %v1124 = bitcast double %v1123 to i64
  %v1125 = call i64 @llvm.fshl.i64(i64 %v1120, i64 %v1120, i64 7)
  %v1126 = mul i64 %v1125, 6364136223846793005
  %v1127 = xor i64 %v1126, %v1124
  %v1128 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 40), align 8
  %v1129 = fcmp uno double %v1128, %v1128
  %v1130 = select i1 %v1129, double 1.000000e+00, double %v1128
  %v1131 = bitcast double %v1130 to i64
  %v1132 = call i64 @llvm.fshl.i64(i64 %v1127, i64 %v1127, i64 7)
  %v1133 = mul i64 %v1132, 6364136223846793005
  %v1134 = xor i64 %v1133, %v1131
  %v1135 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 41), align 8
  %v1136 = fcmp uno double %v1135, %v1135
  %v1137 = select i1 %v1136, double 1.000000e+00, double %v1135
  %v1138 = bitcast double %v1137 to i64
  %v1139 = call i64 @llvm.fshl.i64(i64 %v1134, i64 %v1134, i64 7)
  %v1140 = mul i64 %v1139, 6364136223846793005
  %v1141 = xor i64 %v1140, %v1138
  %v1142 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 42), align 8
  %v1143 = fcmp uno double %v1142, %v1142
  %v1144 = select i1 %v1143, double 1.000000e+00, double %v1142
  %v1145 = bitcast double %v1144 to i64
  %v1146 = call i64 @llvm.fshl.i64(i64 %v1141, i64 %v1141, i64 7)
  %v1147 = mul i64 %v1146, 6364136223846793005
  %v1148 = xor i64 %v1147, %v1145
  %v1149 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 43), align 8
  %v1150 = fcmp uno double %v1149, %v1149
  %v1151 = select i1 %v1150, double 1.000000e+00, double %v1149
  %v1152 = bitcast double %v1151 to i64
  %v1153 = call i64 @llvm.fshl.i64(i64 %v1148, i64 %v1148, i64 7)
  %v1154 = mul i64 %v1153, 6364136223846793005
  %v1155 = xor i64 %v1154, %v1152
  %v1156 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 44), align 8
  %v1157 = fcmp uno double %v1156, %v1156
  %v1158 = select i1 %v1157, double 1.000000e+00, double %v1156
  %v1159 = bitcast double %v1158 to i64
  %v1160 = call i64 @llvm.fshl.i64(i64 %v1155, i64 %v1155, i64 7)
  %v1161 = mul i64 %v1160, 6364136223846793005
  %v1162 = xor i64 %v1161, %v1159
  %v1163 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 45), align 8
  %v1164 = fcmp uno double %v1163, %v1163
  %v1165 = select i1 %v1164, double 1.000000e+00, double %v1163
  %v1166 = bitcast double %v1165 to i64
  %v1167 = call i64 @llvm.fshl.i64(i64 %v1162, i64 %v1162, i64 7)
  %v1168 = mul i64 %v1167, 6364136223846793005
  %v1169 = xor i64 %v1168, %v1166
  %v1170 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 46), align 8
  %v1171 = fcmp uno double %v1170, %v1170
  %v1172 = select i1 %v1171, double 1.000000e+00, double %v1170
  %v1173 = bitcast double %v1172 to i64
  %v1174 = call i64 @llvm.fshl.i64(i64 %v1169, i64 %v1169, i64 7)
  %v1175 = mul i64 %v1174, 6364136223846793005
  %v1176 = xor i64 %v1175, %v1173
  %v1177 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 47), align 8
  %v1178 = fcmp uno double %v1177, %v1177
  %v1179 = select i1 %v1178, double 1.000000e+00, double %v1177
  %v1180 = bitcast double %v1179 to i64
  %v1181 = call i64 @llvm.fshl.i64(i64 %v1176, i64 %v1176, i64 7)
  %v1182 = mul i64 %v1181, 6364136223846793005
  %v1183 = xor i64 %v1182, %v1180
  %v1184 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 48), align 8
  %v1185 = fcmp uno double %v1184, %v1184
  %v1186 = select i1 %v1185, double 1.000000e+00, double %v1184
  %v1187 = bitcast double %v1186 to i64
  %v1188 = call i64 @llvm.fshl.i64(i64 %v1183, i64 %v1183, i64 7)
  %v1189 = mul i64 %v1188, 6364136223846793005
  %v1190 = xor i64 %v1189, %v1187
  %v1191 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 49), align 8
  %v1192 = fcmp uno double %v1191, %v1191
  %v1193 = select i1 %v1192, double 1.000000e+00, double %v1191
  %v1194 = bitcast double %v1193 to i64
  %v1195 = call i64 @llvm.fshl.i64(i64 %v1190, i64 %v1190, i64 7)
  %v1196 = mul i64 %v1195, 6364136223846793005
  %v1197 = xor i64 %v1196, %v1194
  %v1198 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 50), align 8
  %v1199 = fcmp uno double %v1198, %v1198
  %v1200 = select i1 %v1199, double 1.000000e+00, double %v1198
  %v1201 = bitcast double %v1200 to i64
  %v1202 = call i64 @llvm.fshl.i64(i64 %v1197, i64 %v1197, i64 7)
  %v1203 = mul i64 %v1202, 6364136223846793005
  %v1204 = xor i64 %v1203, %v1201
  %v1205 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 51), align 8
  %v1206 = fcmp uno double %v1205, %v1205
  %v1207 = select i1 %v1206, double 1.000000e+00, double %v1205
  %v1208 = bitcast double %v1207 to i64
  %v1209 = call i64 @llvm.fshl.i64(i64 %v1204, i64 %v1204, i64 7)
  %v1210 = mul i64 %v1209, 6364136223846793005
  %v1211 = xor i64 %v1210, %v1208
  %v1212 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 52), align 8
  %v1213 = fcmp uno double %v1212, %v1212
  %v1214 = select i1 %v1213, double 1.000000e+00, double %v1212
  %v1215 = bitcast double %v1214 to i64
  %v1216 = call i64 @llvm.fshl.i64(i64 %v1211, i64 %v1211, i64 7)
  %v1217 = mul i64 %v1216, 6364136223846793005
  %v1218 = xor i64 %v1217, %v1215
  %v1219 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 53), align 8
  %v1220 = fcmp uno double %v1219, %v1219
  %v1221 = select i1 %v1220, double 1.000000e+00, double %v1219
  %v1222 = bitcast double %v1221 to i64
  %v1223 = call i64 @llvm.fshl.i64(i64 %v1218, i64 %v1218, i64 7)
  %v1224 = mul i64 %v1223, 6364136223846793005
  %v1225 = xor i64 %v1224, %v1222
  %v1226 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 54), align 8
  %v1227 = fcmp uno double %v1226, %v1226
  %v1228 = select i1 %v1227, double 1.000000e+00, double %v1226
  %v1229 = bitcast double %v1228 to i64
  %v1230 = call i64 @llvm.fshl.i64(i64 %v1225, i64 %v1225, i64 7)
  %v1231 = mul i64 %v1230, 6364136223846793005
  %v1232 = xor i64 %v1231, %v1229
  %v1233 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 55), align 8
  %v1234 = fcmp uno double %v1233, %v1233
  %v1235 = select i1 %v1234, double 1.000000e+00, double %v1233
  %v1236 = bitcast double %v1235 to i64
  %v1237 = call i64 @llvm.fshl.i64(i64 %v1232, i64 %v1232, i64 7)
  %v1238 = mul i64 %v1237, 6364136223846793005
  %v1239 = xor i64 %v1238, %v1236
  %v1240 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 56), align 8
  %v1241 = fcmp uno double %v1240, %v1240
  %v1242 = select i1 %v1241, double 1.000000e+00, double %v1240
  %v1243 = bitcast double %v1242 to i64
  %v1244 = call i64 @llvm.fshl.i64(i64 %v1239, i64 %v1239, i64 7)
  %v1245 = mul i64 %v1244, 6364136223846793005
  %v1246 = xor i64 %v1245, %v1243
  %v1247 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 57), align 8
  %v1248 = fcmp uno double %v1247, %v1247
  %v1249 = select i1 %v1248, double 1.000000e+00, double %v1247
  %v1250 = bitcast double %v1249 to i64
  %v1251 = call i64 @llvm.fshl.i64(i64 %v1246, i64 %v1246, i64 7)
  %v1252 = mul i64 %v1251, 6364136223846793005
  %v1253 = xor i64 %v1252, %v1250
  %v1254 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 58), align 8
  %v1255 = fcmp uno double %v1254, %v1254
  %v1256 = select i1 %v1255, double 1.000000e+00, double %v1254
  %v1257 = bitcast double %v1256 to i64
  %v1258 = call i64 @llvm.fshl.i64(i64 %v1253, i64 %v1253, i64 7)
  %v1259 = mul i64 %v1258, 6364136223846793005
  %v1260 = xor i64 %v1259, %v1257
  %v1261 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 59), align 8
  %v1262 = fcmp uno double %v1261, %v1261
  %v1263 = select i1 %v1262, double 1.000000e+00, double %v1261
  %v1264 = bitcast double %v1263 to i64
  %v1265 = call i64 @llvm.fshl.i64(i64 %v1260, i64 %v1260, i64 7)
  %v1266 = mul i64 %v1265, 6364136223846793005
  %v1267 = xor i64 %v1266, %v1264
  %v1268 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 60), align 8
  %v1269 = fcmp uno double %v1268, %v1268
  %v1270 = select i1 %v1269, double 1.000000e+00, double %v1268
  %v1271 = bitcast double %v1270 to i64
  %v1272 = call i64 @llvm.fshl.i64(i64 %v1267, i64 %v1267, i64 7)
  %v1273 = mul i64 %v1272, 6364136223846793005
  %v1274 = xor i64 %v1273, %v1271
  %v1275 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 61), align 8
  %v1276 = fcmp uno double %v1275, %v1275
  %v1277 = select i1 %v1276, double 1.000000e+00, double %v1275
  %v1278 = bitcast double %v1277 to i64
  %v1279 = call i64 @llvm.fshl.i64(i64 %v1274, i64 %v1274, i64 7)
  %v1280 = mul i64 %v1279, 6364136223846793005
  %v1281 = xor i64 %v1280, %v1278
  %v1282 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 62), align 8
  %v1283 = fcmp uno double %v1282, %v1282
  %v1284 = select i1 %v1283, double 1.000000e+00, double %v1282
  %v1285 = bitcast double %v1284 to i64
  %v1286 = call i64 @llvm.fshl.i64(i64 %v1281, i64 %v1281, i64 7)
  %v1287 = mul i64 %v1286, 6364136223846793005
  %v1288 = xor i64 %v1287, %v1285
  %v1289 = load double, ptr getelementptr inbounds ([64 x double], ptr @g2, i64 0, i64 63), align 8
  %v1290 = fcmp uno double %v1289, %v1289
  %v1291 = select i1 %v1290, double 1.000000e+00, double %v1289
  %v1292 = bitcast double %v1291 to i64
  %v1293 = call i64 @llvm.fshl.i64(i64 %v1288, i64 %v1288, i64 7)
  %v1294 = mul i64 %v1293, 6364136223846793005
  %v1295 = xor i64 %v1294, %v1292
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1295)
  %v1296 = load double, ptr @g3, align 8
  %v1297 = fcmp uno double %v1296, %v1296
  %v1298 = select i1 %v1297, double 1.000000e+00, double %v1296
  %v1299 = bitcast double %v1298 to i64
  %v1300 = call i64 @llvm.fshl.i64(i64 %v1295, i64 %v1295, i64 7)
  %v1301 = mul i64 %v1300, 6364136223846793005
  %v1302 = xor i64 %v1301, %v1299
  %v1303 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 1), align 8
  %v1304 = fcmp uno double %v1303, %v1303
  %v1305 = select i1 %v1304, double 1.000000e+00, double %v1303
  %v1306 = bitcast double %v1305 to i64
  %v1307 = call i64 @llvm.fshl.i64(i64 %v1302, i64 %v1302, i64 7)
  %v1308 = mul i64 %v1307, 6364136223846793005
  %v1309 = xor i64 %v1308, %v1306
  %v1310 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 2), align 8
  %v1311 = fcmp uno double %v1310, %v1310
  %v1312 = select i1 %v1311, double 1.000000e+00, double %v1310
  %v1313 = bitcast double %v1312 to i64
  %v1314 = call i64 @llvm.fshl.i64(i64 %v1309, i64 %v1309, i64 7)
  %v1315 = mul i64 %v1314, 6364136223846793005
  %v1316 = xor i64 %v1315, %v1313
  %v1317 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 3), align 8
  %v1318 = fcmp uno double %v1317, %v1317
  %v1319 = select i1 %v1318, double 1.000000e+00, double %v1317
  %v1320 = bitcast double %v1319 to i64
  %v1321 = call i64 @llvm.fshl.i64(i64 %v1316, i64 %v1316, i64 7)
  %v1322 = mul i64 %v1321, 6364136223846793005
  %v1323 = xor i64 %v1322, %v1320
  %v1324 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 4), align 8
  %v1325 = fcmp uno double %v1324, %v1324
  %v1326 = select i1 %v1325, double 1.000000e+00, double %v1324
  %v1327 = bitcast double %v1326 to i64
  %v1328 = call i64 @llvm.fshl.i64(i64 %v1323, i64 %v1323, i64 7)
  %v1329 = mul i64 %v1328, 6364136223846793005
  %v1330 = xor i64 %v1329, %v1327
  %v1331 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 5), align 8
  %v1332 = fcmp uno double %v1331, %v1331
  %v1333 = select i1 %v1332, double 1.000000e+00, double %v1331
  %v1334 = bitcast double %v1333 to i64
  %v1335 = call i64 @llvm.fshl.i64(i64 %v1330, i64 %v1330, i64 7)
  %v1336 = mul i64 %v1335, 6364136223846793005
  %v1337 = xor i64 %v1336, %v1334
  %v1338 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 6), align 8
  %v1339 = fcmp uno double %v1338, %v1338
  %v1340 = select i1 %v1339, double 1.000000e+00, double %v1338
  %v1341 = bitcast double %v1340 to i64
  %v1342 = call i64 @llvm.fshl.i64(i64 %v1337, i64 %v1337, i64 7)
  %v1343 = mul i64 %v1342, 6364136223846793005
  %v1344 = xor i64 %v1343, %v1341
  %v1345 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 7), align 8
  %v1346 = fcmp uno double %v1345, %v1345
  %v1347 = select i1 %v1346, double 1.000000e+00, double %v1345
  %v1348 = bitcast double %v1347 to i64
  %v1349 = call i64 @llvm.fshl.i64(i64 %v1344, i64 %v1344, i64 7)
  %v1350 = mul i64 %v1349, 6364136223846793005
  %v1351 = xor i64 %v1350, %v1348
  %v1352 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 8), align 8
  %v1353 = fcmp uno double %v1352, %v1352
  %v1354 = select i1 %v1353, double 1.000000e+00, double %v1352
  %v1355 = bitcast double %v1354 to i64
  %v1356 = call i64 @llvm.fshl.i64(i64 %v1351, i64 %v1351, i64 7)
  %v1357 = mul i64 %v1356, 6364136223846793005
  %v1358 = xor i64 %v1357, %v1355
  %v1359 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 9), align 8
  %v1360 = fcmp uno double %v1359, %v1359
  %v1361 = select i1 %v1360, double 1.000000e+00, double %v1359
  %v1362 = bitcast double %v1361 to i64
  %v1363 = call i64 @llvm.fshl.i64(i64 %v1358, i64 %v1358, i64 7)
  %v1364 = mul i64 %v1363, 6364136223846793005
  %v1365 = xor i64 %v1364, %v1362
  %v1366 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 10), align 8
  %v1367 = fcmp uno double %v1366, %v1366
  %v1368 = select i1 %v1367, double 1.000000e+00, double %v1366
  %v1369 = bitcast double %v1368 to i64
  %v1370 = call i64 @llvm.fshl.i64(i64 %v1365, i64 %v1365, i64 7)
  %v1371 = mul i64 %v1370, 6364136223846793005
  %v1372 = xor i64 %v1371, %v1369
  %v1373 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 11), align 8
  %v1374 = fcmp uno double %v1373, %v1373
  %v1375 = select i1 %v1374, double 1.000000e+00, double %v1373
  %v1376 = bitcast double %v1375 to i64
  %v1377 = call i64 @llvm.fshl.i64(i64 %v1372, i64 %v1372, i64 7)
  %v1378 = mul i64 %v1377, 6364136223846793005
  %v1379 = xor i64 %v1378, %v1376
  %v1380 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 12), align 8
  %v1381 = fcmp uno double %v1380, %v1380
  %v1382 = select i1 %v1381, double 1.000000e+00, double %v1380
  %v1383 = bitcast double %v1382 to i64
  %v1384 = call i64 @llvm.fshl.i64(i64 %v1379, i64 %v1379, i64 7)
  %v1385 = mul i64 %v1384, 6364136223846793005
  %v1386 = xor i64 %v1385, %v1383
  %v1387 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 13), align 8
  %v1388 = fcmp uno double %v1387, %v1387
  %v1389 = select i1 %v1388, double 1.000000e+00, double %v1387
  %v1390 = bitcast double %v1389 to i64
  %v1391 = call i64 @llvm.fshl.i64(i64 %v1386, i64 %v1386, i64 7)
  %v1392 = mul i64 %v1391, 6364136223846793005
  %v1393 = xor i64 %v1392, %v1390
  %v1394 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 14), align 8
  %v1395 = fcmp uno double %v1394, %v1394
  %v1396 = select i1 %v1395, double 1.000000e+00, double %v1394
  %v1397 = bitcast double %v1396 to i64
  %v1398 = call i64 @llvm.fshl.i64(i64 %v1393, i64 %v1393, i64 7)
  %v1399 = mul i64 %v1398, 6364136223846793005
  %v1400 = xor i64 %v1399, %v1397
  %v1401 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 15), align 8
  %v1402 = fcmp uno double %v1401, %v1401
  %v1403 = select i1 %v1402, double 1.000000e+00, double %v1401
  %v1404 = bitcast double %v1403 to i64
  %v1405 = call i64 @llvm.fshl.i64(i64 %v1400, i64 %v1400, i64 7)
  %v1406 = mul i64 %v1405, 6364136223846793005
  %v1407 = xor i64 %v1406, %v1404
  %v1408 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 16), align 8
  %v1409 = fcmp uno double %v1408, %v1408
  %v1410 = select i1 %v1409, double 1.000000e+00, double %v1408
  %v1411 = bitcast double %v1410 to i64
  %v1412 = call i64 @llvm.fshl.i64(i64 %v1407, i64 %v1407, i64 7)
  %v1413 = mul i64 %v1412, 6364136223846793005
  %v1414 = xor i64 %v1413, %v1411
  %v1415 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 17), align 8
  %v1416 = fcmp uno double %v1415, %v1415
  %v1417 = select i1 %v1416, double 1.000000e+00, double %v1415
  %v1418 = bitcast double %v1417 to i64
  %v1419 = call i64 @llvm.fshl.i64(i64 %v1414, i64 %v1414, i64 7)
  %v1420 = mul i64 %v1419, 6364136223846793005
  %v1421 = xor i64 %v1420, %v1418
  %v1422 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 18), align 8
  %v1423 = fcmp uno double %v1422, %v1422
  %v1424 = select i1 %v1423, double 1.000000e+00, double %v1422
  %v1425 = bitcast double %v1424 to i64
  %v1426 = call i64 @llvm.fshl.i64(i64 %v1421, i64 %v1421, i64 7)
  %v1427 = mul i64 %v1426, 6364136223846793005
  %v1428 = xor i64 %v1427, %v1425
  %v1429 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 19), align 8
  %v1430 = fcmp uno double %v1429, %v1429
  %v1431 = select i1 %v1430, double 1.000000e+00, double %v1429
  %v1432 = bitcast double %v1431 to i64
  %v1433 = call i64 @llvm.fshl.i64(i64 %v1428, i64 %v1428, i64 7)
  %v1434 = mul i64 %v1433, 6364136223846793005
  %v1435 = xor i64 %v1434, %v1432
  %v1436 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 20), align 8
  %v1437 = fcmp uno double %v1436, %v1436
  %v1438 = select i1 %v1437, double 1.000000e+00, double %v1436
  %v1439 = bitcast double %v1438 to i64
  %v1440 = call i64 @llvm.fshl.i64(i64 %v1435, i64 %v1435, i64 7)
  %v1441 = mul i64 %v1440, 6364136223846793005
  %v1442 = xor i64 %v1441, %v1439
  %v1443 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 21), align 8
  %v1444 = fcmp uno double %v1443, %v1443
  %v1445 = select i1 %v1444, double 1.000000e+00, double %v1443
  %v1446 = bitcast double %v1445 to i64
  %v1447 = call i64 @llvm.fshl.i64(i64 %v1442, i64 %v1442, i64 7)
  %v1448 = mul i64 %v1447, 6364136223846793005
  %v1449 = xor i64 %v1448, %v1446
  %v1450 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 22), align 8
  %v1451 = fcmp uno double %v1450, %v1450
  %v1452 = select i1 %v1451, double 1.000000e+00, double %v1450
  %v1453 = bitcast double %v1452 to i64
  %v1454 = call i64 @llvm.fshl.i64(i64 %v1449, i64 %v1449, i64 7)
  %v1455 = mul i64 %v1454, 6364136223846793005
  %v1456 = xor i64 %v1455, %v1453
  %v1457 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 23), align 8
  %v1458 = fcmp uno double %v1457, %v1457
  %v1459 = select i1 %v1458, double 1.000000e+00, double %v1457
  %v1460 = bitcast double %v1459 to i64
  %v1461 = call i64 @llvm.fshl.i64(i64 %v1456, i64 %v1456, i64 7)
  %v1462 = mul i64 %v1461, 6364136223846793005
  %v1463 = xor i64 %v1462, %v1460
  %v1464 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 24), align 8
  %v1465 = fcmp uno double %v1464, %v1464
  %v1466 = select i1 %v1465, double 1.000000e+00, double %v1464
  %v1467 = bitcast double %v1466 to i64
  %v1468 = call i64 @llvm.fshl.i64(i64 %v1463, i64 %v1463, i64 7)
  %v1469 = mul i64 %v1468, 6364136223846793005
  %v1470 = xor i64 %v1469, %v1467
  %v1471 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 25), align 8
  %v1472 = fcmp uno double %v1471, %v1471
  %v1473 = select i1 %v1472, double 1.000000e+00, double %v1471
  %v1474 = bitcast double %v1473 to i64
  %v1475 = call i64 @llvm.fshl.i64(i64 %v1470, i64 %v1470, i64 7)
  %v1476 = mul i64 %v1475, 6364136223846793005
  %v1477 = xor i64 %v1476, %v1474
  %v1478 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 26), align 8
  %v1479 = fcmp uno double %v1478, %v1478
  %v1480 = select i1 %v1479, double 1.000000e+00, double %v1478
  %v1481 = bitcast double %v1480 to i64
  %v1482 = call i64 @llvm.fshl.i64(i64 %v1477, i64 %v1477, i64 7)
  %v1483 = mul i64 %v1482, 6364136223846793005
  %v1484 = xor i64 %v1483, %v1481
  %v1485 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 27), align 8
  %v1486 = fcmp uno double %v1485, %v1485
  %v1487 = select i1 %v1486, double 1.000000e+00, double %v1485
  %v1488 = bitcast double %v1487 to i64
  %v1489 = call i64 @llvm.fshl.i64(i64 %v1484, i64 %v1484, i64 7)
  %v1490 = mul i64 %v1489, 6364136223846793005
  %v1491 = xor i64 %v1490, %v1488
  %v1492 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 28), align 8
  %v1493 = fcmp uno double %v1492, %v1492
  %v1494 = select i1 %v1493, double 1.000000e+00, double %v1492
  %v1495 = bitcast double %v1494 to i64
  %v1496 = call i64 @llvm.fshl.i64(i64 %v1491, i64 %v1491, i64 7)
  %v1497 = mul i64 %v1496, 6364136223846793005
  %v1498 = xor i64 %v1497, %v1495
  %v1499 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 29), align 8
  %v1500 = fcmp uno double %v1499, %v1499
  %v1501 = select i1 %v1500, double 1.000000e+00, double %v1499
  %v1502 = bitcast double %v1501 to i64
  %v1503 = call i64 @llvm.fshl.i64(i64 %v1498, i64 %v1498, i64 7)
  %v1504 = mul i64 %v1503, 6364136223846793005
  %v1505 = xor i64 %v1504, %v1502
  %v1506 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 30), align 8
  %v1507 = fcmp uno double %v1506, %v1506
  %v1508 = select i1 %v1507, double 1.000000e+00, double %v1506
  %v1509 = bitcast double %v1508 to i64
  %v1510 = call i64 @llvm.fshl.i64(i64 %v1505, i64 %v1505, i64 7)
  %v1511 = mul i64 %v1510, 6364136223846793005
  %v1512 = xor i64 %v1511, %v1509
  %v1513 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 31), align 8
  %v1514 = fcmp uno double %v1513, %v1513
  %v1515 = select i1 %v1514, double 1.000000e+00, double %v1513
  %v1516 = bitcast double %v1515 to i64
  %v1517 = call i64 @llvm.fshl.i64(i64 %v1512, i64 %v1512, i64 7)
  %v1518 = mul i64 %v1517, 6364136223846793005
  %v1519 = xor i64 %v1518, %v1516
  %v1520 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 32), align 8
  %v1521 = fcmp uno double %v1520, %v1520
  %v1522 = select i1 %v1521, double 1.000000e+00, double %v1520
  %v1523 = bitcast double %v1522 to i64
  %v1524 = call i64 @llvm.fshl.i64(i64 %v1519, i64 %v1519, i64 7)
  %v1525 = mul i64 %v1524, 6364136223846793005
  %v1526 = xor i64 %v1525, %v1523
  %v1527 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 33), align 8
  %v1528 = fcmp uno double %v1527, %v1527
  %v1529 = select i1 %v1528, double 1.000000e+00, double %v1527
  %v1530 = bitcast double %v1529 to i64
  %v1531 = call i64 @llvm.fshl.i64(i64 %v1526, i64 %v1526, i64 7)
  %v1532 = mul i64 %v1531, 6364136223846793005
  %v1533 = xor i64 %v1532, %v1530
  %v1534 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 34), align 8
  %v1535 = fcmp uno double %v1534, %v1534
  %v1536 = select i1 %v1535, double 1.000000e+00, double %v1534
  %v1537 = bitcast double %v1536 to i64
  %v1538 = call i64 @llvm.fshl.i64(i64 %v1533, i64 %v1533, i64 7)
  %v1539 = mul i64 %v1538, 6364136223846793005
  %v1540 = xor i64 %v1539, %v1537
  %v1541 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 35), align 8
  %v1542 = fcmp uno double %v1541, %v1541
  %v1543 = select i1 %v1542, double 1.000000e+00, double %v1541
  %v1544 = bitcast double %v1543 to i64
  %v1545 = call i64 @llvm.fshl.i64(i64 %v1540, i64 %v1540, i64 7)
  %v1546 = mul i64 %v1545, 6364136223846793005
  %v1547 = xor i64 %v1546, %v1544
  %v1548 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 36), align 8
  %v1549 = fcmp uno double %v1548, %v1548
  %v1550 = select i1 %v1549, double 1.000000e+00, double %v1548
  %v1551 = bitcast double %v1550 to i64
  %v1552 = call i64 @llvm.fshl.i64(i64 %v1547, i64 %v1547, i64 7)
  %v1553 = mul i64 %v1552, 6364136223846793005
  %v1554 = xor i64 %v1553, %v1551
  %v1555 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 37), align 8
  %v1556 = fcmp uno double %v1555, %v1555
  %v1557 = select i1 %v1556, double 1.000000e+00, double %v1555
  %v1558 = bitcast double %v1557 to i64
  %v1559 = call i64 @llvm.fshl.i64(i64 %v1554, i64 %v1554, i64 7)
  %v1560 = mul i64 %v1559, 6364136223846793005
  %v1561 = xor i64 %v1560, %v1558
  %v1562 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 38), align 8
  %v1563 = fcmp uno double %v1562, %v1562
  %v1564 = select i1 %v1563, double 1.000000e+00, double %v1562
  %v1565 = bitcast double %v1564 to i64
  %v1566 = call i64 @llvm.fshl.i64(i64 %v1561, i64 %v1561, i64 7)
  %v1567 = mul i64 %v1566, 6364136223846793005
  %v1568 = xor i64 %v1567, %v1565
  %v1569 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 39), align 8
  %v1570 = fcmp uno double %v1569, %v1569
  %v1571 = select i1 %v1570, double 1.000000e+00, double %v1569
  %v1572 = bitcast double %v1571 to i64
  %v1573 = call i64 @llvm.fshl.i64(i64 %v1568, i64 %v1568, i64 7)
  %v1574 = mul i64 %v1573, 6364136223846793005
  %v1575 = xor i64 %v1574, %v1572
  %v1576 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 40), align 8
  %v1577 = fcmp uno double %v1576, %v1576
  %v1578 = select i1 %v1577, double 1.000000e+00, double %v1576
  %v1579 = bitcast double %v1578 to i64
  %v1580 = call i64 @llvm.fshl.i64(i64 %v1575, i64 %v1575, i64 7)
  %v1581 = mul i64 %v1580, 6364136223846793005
  %v1582 = xor i64 %v1581, %v1579
  %v1583 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 41), align 8
  %v1584 = fcmp uno double %v1583, %v1583
  %v1585 = select i1 %v1584, double 1.000000e+00, double %v1583
  %v1586 = bitcast double %v1585 to i64
  %v1587 = call i64 @llvm.fshl.i64(i64 %v1582, i64 %v1582, i64 7)
  %v1588 = mul i64 %v1587, 6364136223846793005
  %v1589 = xor i64 %v1588, %v1586
  %v1590 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 42), align 8
  %v1591 = fcmp uno double %v1590, %v1590
  %v1592 = select i1 %v1591, double 1.000000e+00, double %v1590
  %v1593 = bitcast double %v1592 to i64
  %v1594 = call i64 @llvm.fshl.i64(i64 %v1589, i64 %v1589, i64 7)
  %v1595 = mul i64 %v1594, 6364136223846793005
  %v1596 = xor i64 %v1595, %v1593
  %v1597 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 43), align 8
  %v1598 = fcmp uno double %v1597, %v1597
  %v1599 = select i1 %v1598, double 1.000000e+00, double %v1597
  %v1600 = bitcast double %v1599 to i64
  %v1601 = call i64 @llvm.fshl.i64(i64 %v1596, i64 %v1596, i64 7)
  %v1602 = mul i64 %v1601, 6364136223846793005
  %v1603 = xor i64 %v1602, %v1600
  %v1604 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 44), align 8
  %v1605 = fcmp uno double %v1604, %v1604
  %v1606 = select i1 %v1605, double 1.000000e+00, double %v1604
  %v1607 = bitcast double %v1606 to i64
  %v1608 = call i64 @llvm.fshl.i64(i64 %v1603, i64 %v1603, i64 7)
  %v1609 = mul i64 %v1608, 6364136223846793005
  %v1610 = xor i64 %v1609, %v1607
  %v1611 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 45), align 8
  %v1612 = fcmp uno double %v1611, %v1611
  %v1613 = select i1 %v1612, double 1.000000e+00, double %v1611
  %v1614 = bitcast double %v1613 to i64
  %v1615 = call i64 @llvm.fshl.i64(i64 %v1610, i64 %v1610, i64 7)
  %v1616 = mul i64 %v1615, 6364136223846793005
  %v1617 = xor i64 %v1616, %v1614
  %v1618 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 46), align 8
  %v1619 = fcmp uno double %v1618, %v1618
  %v1620 = select i1 %v1619, double 1.000000e+00, double %v1618
  %v1621 = bitcast double %v1620 to i64
  %v1622 = call i64 @llvm.fshl.i64(i64 %v1617, i64 %v1617, i64 7)
  %v1623 = mul i64 %v1622, 6364136223846793005
  %v1624 = xor i64 %v1623, %v1621
  %v1625 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 47), align 8
  %v1626 = fcmp uno double %v1625, %v1625
  %v1627 = select i1 %v1626, double 1.000000e+00, double %v1625
  %v1628 = bitcast double %v1627 to i64
  %v1629 = call i64 @llvm.fshl.i64(i64 %v1624, i64 %v1624, i64 7)
  %v1630 = mul i64 %v1629, 6364136223846793005
  %v1631 = xor i64 %v1630, %v1628
  %v1632 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 48), align 8
  %v1633 = fcmp uno double %v1632, %v1632
  %v1634 = select i1 %v1633, double 1.000000e+00, double %v1632
  %v1635 = bitcast double %v1634 to i64
  %v1636 = call i64 @llvm.fshl.i64(i64 %v1631, i64 %v1631, i64 7)
  %v1637 = mul i64 %v1636, 6364136223846793005
  %v1638 = xor i64 %v1637, %v1635
  %v1639 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 49), align 8
  %v1640 = fcmp uno double %v1639, %v1639
  %v1641 = select i1 %v1640, double 1.000000e+00, double %v1639
  %v1642 = bitcast double %v1641 to i64
  %v1643 = call i64 @llvm.fshl.i64(i64 %v1638, i64 %v1638, i64 7)
  %v1644 = mul i64 %v1643, 6364136223846793005
  %v1645 = xor i64 %v1644, %v1642
  %v1646 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 50), align 8
  %v1647 = fcmp uno double %v1646, %v1646
  %v1648 = select i1 %v1647, double 1.000000e+00, double %v1646
  %v1649 = bitcast double %v1648 to i64
  %v1650 = call i64 @llvm.fshl.i64(i64 %v1645, i64 %v1645, i64 7)
  %v1651 = mul i64 %v1650, 6364136223846793005
  %v1652 = xor i64 %v1651, %v1649
  %v1653 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 51), align 8
  %v1654 = fcmp uno double %v1653, %v1653
  %v1655 = select i1 %v1654, double 1.000000e+00, double %v1653
  %v1656 = bitcast double %v1655 to i64
  %v1657 = call i64 @llvm.fshl.i64(i64 %v1652, i64 %v1652, i64 7)
  %v1658 = mul i64 %v1657, 6364136223846793005
  %v1659 = xor i64 %v1658, %v1656
  %v1660 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 52), align 8
  %v1661 = fcmp uno double %v1660, %v1660
  %v1662 = select i1 %v1661, double 1.000000e+00, double %v1660
  %v1663 = bitcast double %v1662 to i64
  %v1664 = call i64 @llvm.fshl.i64(i64 %v1659, i64 %v1659, i64 7)
  %v1665 = mul i64 %v1664, 6364136223846793005
  %v1666 = xor i64 %v1665, %v1663
  %v1667 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 53), align 8
  %v1668 = fcmp uno double %v1667, %v1667
  %v1669 = select i1 %v1668, double 1.000000e+00, double %v1667
  %v1670 = bitcast double %v1669 to i64
  %v1671 = call i64 @llvm.fshl.i64(i64 %v1666, i64 %v1666, i64 7)
  %v1672 = mul i64 %v1671, 6364136223846793005
  %v1673 = xor i64 %v1672, %v1670
  %v1674 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 54), align 8
  %v1675 = fcmp uno double %v1674, %v1674
  %v1676 = select i1 %v1675, double 1.000000e+00, double %v1674
  %v1677 = bitcast double %v1676 to i64
  %v1678 = call i64 @llvm.fshl.i64(i64 %v1673, i64 %v1673, i64 7)
  %v1679 = mul i64 %v1678, 6364136223846793005
  %v1680 = xor i64 %v1679, %v1677
  %v1681 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 55), align 8
  %v1682 = fcmp uno double %v1681, %v1681
  %v1683 = select i1 %v1682, double 1.000000e+00, double %v1681
  %v1684 = bitcast double %v1683 to i64
  %v1685 = call i64 @llvm.fshl.i64(i64 %v1680, i64 %v1680, i64 7)
  %v1686 = mul i64 %v1685, 6364136223846793005
  %v1687 = xor i64 %v1686, %v1684
  %v1688 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 56), align 8
  %v1689 = fcmp uno double %v1688, %v1688
  %v1690 = select i1 %v1689, double 1.000000e+00, double %v1688
  %v1691 = bitcast double %v1690 to i64
  %v1692 = call i64 @llvm.fshl.i64(i64 %v1687, i64 %v1687, i64 7)
  %v1693 = mul i64 %v1692, 6364136223846793005
  %v1694 = xor i64 %v1693, %v1691
  %v1695 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 57), align 8
  %v1696 = fcmp uno double %v1695, %v1695
  %v1697 = select i1 %v1696, double 1.000000e+00, double %v1695
  %v1698 = bitcast double %v1697 to i64
  %v1699 = call i64 @llvm.fshl.i64(i64 %v1694, i64 %v1694, i64 7)
  %v1700 = mul i64 %v1699, 6364136223846793005
  %v1701 = xor i64 %v1700, %v1698
  %v1702 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 58), align 8
  %v1703 = fcmp uno double %v1702, %v1702
  %v1704 = select i1 %v1703, double 1.000000e+00, double %v1702
  %v1705 = bitcast double %v1704 to i64
  %v1706 = call i64 @llvm.fshl.i64(i64 %v1701, i64 %v1701, i64 7)
  %v1707 = mul i64 %v1706, 6364136223846793005
  %v1708 = xor i64 %v1707, %v1705
  %v1709 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 59), align 8
  %v1710 = fcmp uno double %v1709, %v1709
  %v1711 = select i1 %v1710, double 1.000000e+00, double %v1709
  %v1712 = bitcast double %v1711 to i64
  %v1713 = call i64 @llvm.fshl.i64(i64 %v1708, i64 %v1708, i64 7)
  %v1714 = mul i64 %v1713, 6364136223846793005
  %v1715 = xor i64 %v1714, %v1712
  %v1716 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 60), align 8
  %v1717 = fcmp uno double %v1716, %v1716
  %v1718 = select i1 %v1717, double 1.000000e+00, double %v1716
  %v1719 = bitcast double %v1718 to i64
  %v1720 = call i64 @llvm.fshl.i64(i64 %v1715, i64 %v1715, i64 7)
  %v1721 = mul i64 %v1720, 6364136223846793005
  %v1722 = xor i64 %v1721, %v1719
  %v1723 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 61), align 8
  %v1724 = fcmp uno double %v1723, %v1723
  %v1725 = select i1 %v1724, double 1.000000e+00, double %v1723
  %v1726 = bitcast double %v1725 to i64
  %v1727 = call i64 @llvm.fshl.i64(i64 %v1722, i64 %v1722, i64 7)
  %v1728 = mul i64 %v1727, 6364136223846793005
  %v1729 = xor i64 %v1728, %v1726
  %v1730 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 62), align 8
  %v1731 = fcmp uno double %v1730, %v1730
  %v1732 = select i1 %v1731, double 1.000000e+00, double %v1730
  %v1733 = bitcast double %v1732 to i64
  %v1734 = call i64 @llvm.fshl.i64(i64 %v1729, i64 %v1729, i64 7)
  %v1735 = mul i64 %v1734, 6364136223846793005
  %v1736 = xor i64 %v1735, %v1733
  %v1737 = load double, ptr getelementptr inbounds ([64 x double], ptr @g3, i64 0, i64 63), align 8
  %v1738 = fcmp uno double %v1737, %v1737
  %v1739 = select i1 %v1738, double 1.000000e+00, double %v1737
  %v1740 = bitcast double %v1739 to i64
  %v1741 = call i64 @llvm.fshl.i64(i64 %v1736, i64 %v1736, i64 7)
  %v1742 = mul i64 %v1741, 6364136223846793005
  %v1743 = xor i64 %v1742, %v1740
  %11 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1743)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.ceil.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.rint.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.round.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.trunc.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.copysign.f32(float, float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fma.f32(float, float, float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.rint.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.trunc.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.sadd.sat.i1(i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fptosi.sat.i16.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshr.i16(i16, i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fptosi.sat.i32.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fptoui.sat.i32.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fptosi.sat.i64.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fptoui.sat.i64.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smax.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.bitreverse.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ctpop.i8(i8) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.uadd.with.overflow.i32(i32, i32) #2

; uselistorder directives
uselistorder ptr @printf, { 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.ceil.f64, { 2, 1, 0 }
uselistorder ptr @llvm.fabs.f64, { 1, 0 }
uselistorder ptr @llvm.fma.f32, { 1, 0 }
uselistorder ptr @llvm.fptoui.sat.i64.f32, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 144, 143, 142, 141, 140, 139, 138, 137, 136, 135, 134, 133, 132, 131, 130, 129, 128, 127, 126, 125, 124, 123, 122, 121, 120, 119, 118, 117, 116, 115, 114, 113, 112, 111, 110, 109, 108, 107, 106, 105, 104, 103, 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { alwaysinline }
attributes #1 = { noinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
