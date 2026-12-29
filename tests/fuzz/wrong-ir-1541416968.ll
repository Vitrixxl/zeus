target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = internal global [16 x i48] [i48 -1, i48 -1, i48 512, i48 3, i48 1, i48 536870912, i48 140737488355327, i48 1099511627776, i48 -1, i48 -1, i48 -1, i48 -140737488355328, i48 132535243293179, i48 -101605000395537, i48 1048576, i48 536870912]
@g1 = internal global [8 x i1] [i1 true, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 false]
@g2 = internal global [64 x i5] [i5 -16, i5 3, i5 15, i5 -1, i5 -16, i5 13, i5 -16, i5 15, i5 -16, i5 -16, i5 3, i5 15, i5 -1, i5 15, i5 10, i5 0, i5 -16, i5 -1, i5 -1, i5 -16, i5 1, i5 -1, i5 15, i5 -16, i5 2, i5 2, i5 -1, i5 -1, i5 -15, i5 15, i5 14, i5 -1, i5 -16, i5 -1, i5 -1, i5 -16, i5 -1, i5 15, i5 -1, i5 8, i5 15, i5 -11, i5 4, i5 2, i5 -1, i5 8, i5 -16, i5 3, i5 -1, i5 -16, i5 2, i5 -1, i5 0, i5 13, i5 -16, i5 15, i5 -16, i5 -16, i5 2, i5 -1, i5 10, i5 -1, i5 0, i5 15]
@g3 = internal global [8 x float] [float 0x4090000000000000, float 0xC01D000000000000, float 0x3FE0000000000000, float 0x4090000000000000, float 0x3FE0000000000000, float 0x412E848000000000, float 0x4008000000000000, float 0x412E848000000000]
@fmt = private constant [6 x i8] c"%llx\0A\00"

define internal double @f0(double %p0, float %p1, i128 %p2, i24 %p3, double %p4, i32 %p5) {
entry:
  %v1 = and i64 3254133596506988921, 7
  %v2 = getelementptr inbounds float, ptr @g3, i64 %v1
  %v3 = load float, ptr %v2
  switch i32 %p5, label %b5 [ i32 6, label %b6 i32 4, label %b7 i32 12, label %b8 i32 0, label %b9 i32 3, label %b6 i32 13, label %b7 ]
b6:
  %v10 = lshr i32 %p5, 1
  %v11 = sdiv i32 %v10, 10000
  %v12 = trunc i64 -1 to i16
  %v13 = sitofp i16 %v12 to double
  br label %b4
b7:
  %v14 = or i32 -2147483648, 1
  %v15 = udiv i32 %p5, %v14
  br label %b4
b8:
  br label %b16
b16:
  %i18 = phi i64 [ 0, %b8 ], [ %v36, %b33 ]
  %c19 = phi i32 [ %p5, %b8 ], [ %p5, %b33 ]
  %v20 = and i64 %i18, 63
  %v21 = getelementptr inbounds i5, ptr @g2, i64 %v20
  %v22 = trunc i32 %p5 to i5
  store i5 %v22, ptr %v21
  %v23 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 4)
  %v24 = fmul double %p0, %p0
  %v25 = trunc i32 %c19 to i7
  %v26 = add i7 %v25, %v25
  %v27 = sext i7 %v26 to i33
  %v28 = or i33 %v27, 1
  %v29 = lshr i33 %v27, 1
  %v30 = sdiv i33 %v29, %v28
  %v31 = fmul float %p1, %v3
  %v32 = trunc i7 %v26 to i1
  br i1 %v32, label %b17, label %b33
b33:
  %v34 = and i64 %i18, 15
  %v35 = getelementptr inbounds i48, ptr @g0, i64 %v34
  store i48 3, ptr %v35
  %v36 = add i64 %i18, 1
  %v37 = icmp ult i64 %v36, 39
  br i1 %v37, label %b16, label %b17
b17:
  %v38 = phi i7 [ 63, %b16 ], [ %v26, %b33 ]
  %v39 = fcmp uno float %v3, %p1
  br label %b4
b9:
  %v40 = fadd double %p0, %p0
  br label %b4
b5:
  %v41 = icmp sge i128 %p2, 3325191492201353906
  %v42 = select i1 %v41, i128 %p2, i128 %p2
  %v43 = trunc i128 %v42 to i64
  %v44 = add i64 6543102258207776241, %v43
  %v45 = call i32 @llvm.fptosi.sat.i32.f32(float %p1)
  br label %b4
b4:
  %v46 = phi i16 [ %v12, %b6 ], [ 128, %b7 ], [ -32768, %b17 ], [ 4096, %b9 ], [ 32767, %b5 ]
  %v47 = phi double [ %p4, %b6 ], [ 0x4008000000000000, %b7 ], [ %p0, %b17 ], [ 0xC01D000000000000, %b9 ], [ %p0, %b5 ]
  %v48 = sext i24 %p3 to i64
  %v49 = and i64 %v48, 63
  %v50 = getelementptr inbounds i5, ptr @g2, i64 %v49
  store i5 -1, ptr %v50
  %v51 = fcmp ord float %p1, %p1
  %v52 = select i1 %v51, float %v3, float %v3
  br i1 false, label %b53, label %b55
b53:
  %v56 = mul i32 %p5, 2097152
  br label %b55
b55:
  %v57 = phi i32 [ %p5, %b4 ], [ %p5, %b53 ]
  %v58 = phi i32 [ %p5, %b4 ], [ %v56, %b53 ]
  %v59 = phi i32 [ %p5, %b4 ], [ %v56, %b53 ]
  %v60 = xor i1 %v51, true
  %v61 = trunc i128 %p2 to i17
  %v62 = trunc i17 %v61 to i16
  %v63 = uitofp i16 %v62 to double
  %v64 = zext i16 %v46 to i48
  store i48 %v64, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 9)
  %v65 = fmul double 0x3FF0000000000000, %v63
  store i1 %v51, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 1)
  %v66 = and i64 %v48, 63
  %v67 = getelementptr inbounds i5, ptr @g2, i64 %v66
  store i5 -16, ptr %v67
  %v68 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 60)
  %v69 = call double @llvm.fma.f64(double %v65, double %p4, double %v47)
  br label %b70
b70:
  %i72 = phi i32 [ 0, %b55 ], [ %v116, %b87 ]
  %c73 = phi i32 [ %v58, %b55 ], [ 0, %b87 ]
  %c74 = phi i64 [ %v48, %b55 ], [ %v48, %b87 ]
  %v75 = trunc i64 %v48 to i32
  %v76 = or i1 %v51, %v51
  store i1 %v51, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 7)
  %v77 = trunc i64 %c74 to i32
  %v78 = and i64 %c74, 7
  %v79 = getelementptr inbounds float, ptr @g3, i64 %v78
  store float %p1, ptr %v79
  %v80 = sext i1 %v60 to i63
  %v81 = icmp sle i63 -4611686018427387904, %v80
  %v82 = select i1 %v81, i24 %p3, i24 %p3
  %v83 = and i32 %v58, 31
  %v84 = lshr i32 %i72, %v83
  br i1 %v60, label %b85, label %b86
b85:
  %v90 = and i64 %c74, 7
  %v91 = or i64 %v90, 1
  %v92 = mul i64 %v91, 3
  br label %b88
b88:
  %i93 = phi i64 [ 0, %b85 ], [ %v98, %b88 ]
  %c94 = phi i32 [ %v84, %b85 ], [ %c94, %b88 ]
  %c95 = phi i128 [ %p2, %b85 ], [ %c95, %b88 ]
  %v96 = fdiv double %v69, %v69
  %v97 = call i32 @llvm.ctpop.i32(i32 %v77)
  %v98 = add i64 %i93, 3
  %v99 = icmp ne i64 %v98, %v92
  br i1 %v99, label %b88, label %b89
b89:
  %v100 = phi i64 [ 1, %b88 ]
  %v101 = phi i128 [ -9223372036854775808, %b88 ]
  %v102 = and i64 %v100, 15
  %v103 = getelementptr inbounds i48, ptr @g0, i64 %v102
  store i48 %v64, ptr %v103
  br label %b87
b86:
  %v104 = fcmp oeq float %v52, %v3
  %v105 = select i1 %v104, float %v52, float %p1
  br i1 %v51, label %b106, label %b108
b106:
  %v109 = trunc i64 %c74 to i32
  %v110 = icmp slt i32 %v75, %v84
  %v111 = select i1 %v110, i32 1024, i32 %p5
  br label %b108
b108:
  %v112 = phi i32 [ %v84, %b86 ], [ %v111, %b106 ]
  %v113 = phi i32 [ %v77, %b86 ], [ %v84, %b106 ]
  br label %b87
b87:
  %v114 = phi i128 [ %p2, %b89 ], [ %p2, %b108 ]
  %v115 = phi i128 [ %p2, %b89 ], [ %p2, %b108 ]
  %v116 = add i32 %i72, 1
  %v117 = icmp ult i32 %v116, 27
  br i1 %v117, label %b70, label %b71
b71:
  %v118 = phi i64 [ %c74, %b87 ]
  %v119 = phi i128 [ %v114, %b87 ]
  ret double %p0
}

define internal i24 @f1(i64 %p0, double %p1, i32 %p2, i16 %p3) noinline {
entry:
  %v120 = fcmp ord double %p1, %p1
  br i1 %v120, label %b121, label %b122
b121:
  %v124 = sub i64 %p0, %p0
  %v127 = trunc i64 %p0 to i16
  %v128 = uitofp i16 %v127 to float
  br label %b125
b125:
  %i129 = phi i32 [ 0, %b121 ], [ %v180, %b141 ]
  %c130 = phi float [ %v128, %b121 ], [ %v138, %b141 ]
  %c131 = phi i64 [ 512, %b121 ], [ 3, %b141 ]
  %c132 = phi float [ %v128, %b121 ], [ %c132, %b141 ]
  %v133 = trunc i32 %p2 to i8
  %v134 = icmp ule i8 %v133, %v133
  %v135 = select i1 %v134, i8 %v133, i8 %v133
  %v136 = sub i8 %v135, %v135
  %v137 = fcmp ult float %v128, 0x4008000000000000
  %v138 = select i1 %v137, float %c130, float %c132
  br i1 %v137, label %b139, label %b140
b139:
  %v142 = and i64 %v124, 15
  %v143 = getelementptr inbounds i48, ptr @g0, i64 %v142
  %v144 = load i48, ptr %v143
  %v145 = fadd float %v138, %c132
  %v146 = call double @llvm.rint.f64(double 0xBFF8000000000000)
  %v147 = and i64 %p0, 7
  %v148 = getelementptr inbounds i1, ptr @g1, i64 %v147
  %v149 = load i1, ptr %v148
  %v150 = fadd float %c130, %v138
  br label %b141
b140:
  %v151 = zext i16 %p3 to i128
  %v152 = call i128 @llvm.fshl.i128(i128 %v151, i128 %v151, i128 -1)
  br i1 %v134, label %b153, label %b154
b153:
  %v156 = and i64 %p0, 7
  %v157 = getelementptr inbounds float, ptr @g3, i64 %v156
  store float %c130, ptr %v157
  %v158 = call float @llvm.floor.f32(float 0x3FF0000000000000)
  %v159 = icmp slt i32 %i129, %p2
  %v160 = select i1 %v159, i32 %i129, i32 %p2
  %v161 = sub i32 %v160, %v160
  %v162 = fmul double %p1, %p1
  br label %b155
b154:
  %v163 = trunc i32 %i129 to i5
  %v164 = lshr i5 %v163, 2
  %v165 = lshr i5 %v163, 2
  %v166 = add nsw i5 %v164, %v165
  %v167 = sub nsw i5 %v164, %v165
  %v168 = call i8 @llvm.fshr.i8(i8 %v136, i8 %v136, i8 %v133)
  %v169 = and i1 %v120, false
  %v170 = lshr i1 %v134, %v169
  %v171 = fneg double %p1
  br label %b155
b155:
  %v172 = phi i1 [ false, %b153 ], [ %v137, %b154 ]
  %v173 = phi i1 [ %v159, %b153 ], [ %v134, %b154 ]
  %v174 = phi i1 [ %v137, %b153 ], [ true, %b154 ]
  %v175 = fneg double %p1
  %v176 = and i64 %c131, 7
  %v177 = getelementptr inbounds float, ptr @g3, i64 %v176
  store float %c130, ptr %v177
  br label %b141
b141:
  %v178 = phi double [ %v146, %b139 ], [ %p1, %b155 ]
  %v179 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 0)
  %v180 = add i32 %i129, 2
  %v181 = icmp ne i32 %v180, 80
  br i1 %v181, label %b125, label %b126
b126:
  %v182 = phi float [ %v138, %b141 ]
  %v183 = phi i8 [ %v135, %b141 ]
  %v184 = phi i8 [ 16, %b141 ]
  br i1 false, label %b185, label %b186
b185:
  %v188 = call i32 @llvm.fptosi.sat.i32.f32(float %v182)
  %v189 = fadd float %v182, %v182
  br label %b187
b186:
  %v190 = fadd float %v182, %v182
  %v191 = call i32 @llvm.bswap.i32(i32 %p2)
  %v192 = fadd double %p1, %p1
  %v193 = call double @llvm.fabs.f64(double %p1)
  %v194 = call double @llvm.sqrt.f64(double %v193)
  br label %b187
b187:
  %v195 = phi float [ %v189, %b185 ], [ 0x0000000000000000, %b186 ]
  %v196 = phi i32 [ %v188, %b185 ], [ %v191, %b186 ]
  %v199 = and i64 %v124, 7
  %v200 = or i64 %v199, 1
  %v201 = mul i64 %v200, 2
  br label %b197
b197:
  %i202 = phi i64 [ 0, %b187 ], [ %v209, %b197 ]
  %c203 = phi i32 [ %p2, %b187 ], [ %v206, %b197 ]
  %c204 = phi i64 [ %v124, %b187 ], [ %c204, %b197 ]
  %v205 = and i32 %p2, 31
  %v206 = ashr i32 %p2, %v205
  %v207 = call float @llvm.roundeven.f32(float %v182)
  %v208 = fcmp oge double %p1, %p1
  %v209 = add i64 %i202, 2
  %v210 = icmp ne i64 %v209, %v201
  br i1 %v210, label %b197, label %b198
b198:
  %v211 = phi float [ %v182, %b197 ]
  %v212 = phi float [ %v182, %b197 ]
  %v213 = phi float [ %v207, %b197 ]
  br label %b123
b122:
  %v214 = zext i16 %p3 to i17
  %v215 = sub i17 65535, %v214
  %v216 = and i64 %p0, 7
  %v217 = getelementptr inbounds i1, ptr @g1, i64 %v216
  %v218 = load i1, ptr %v217
  br label %b123
b123:
  %v219 = phi float [ %v211, %b198 ], [ 0xBFF8000000000000, %b122 ]
  %v220 = phi float [ %v213, %b198 ], [ 0x8000000000000000, %b122 ]
  %v221 = phi float [ 0x4090000000000000, %b198 ], [ 0x412E848000000000, %b122 ]
  %v222 = sext i1 %v120 to i24
  ret i24 %v222
}

define internal double @f2(i17 %p0, double %p1, double %p2) {
entry:
  %v223 = trunc i17 %p0 to i16
  %v224 = sitofp i16 %v223 to float
  %v225 = fcmp ule float 0x3FE0000000000000, %v224
  %v226 = call { i16, i1 } @llvm.usub.with.overflow.i16(i16 %v223, i16 %v223)
  %v227 = extractvalue { i16, i1 } %v226, 0
  %v228 = extractvalue { i16, i1 } %v226, 1
  %v229 = fpext float %v224 to double
  %v230 = trunc i17 %p0 to i5
  %v231 = add i5 -8, %v230
  %v232 = sext i5 %v230 to i64
  %v233 = and i64 %v232, 15
  %v234 = getelementptr inbounds i48, ptr @g0, i64 %v233
  %v235 = load i48, ptr %v234
  br label %b236
b236:
  %i238 = phi i64 [ 0, %entry ], [ %v249, %b245 ]
  %c239 = phi i1 [ true, %entry ], [ %c239, %b245 ]
  %c240 = phi i64 [ %v232, %entry ], [ %v244, %b245 ]
  %v241 = fadd float 0x3FE0000000000000, %v224
  %v242 = sub i64 %i238, %c240
  %v243 = and i64 %v232, 63
  %v244 = ashr i64 %v242, %v243
  br i1 %v225, label %b237, label %b245
b245:
  store float %v224, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 1)
  %v246 = fmul double %v229, %v229
  %v247 = icmp ule i64 %v242, -9223372036854775808
  %v248 = select i1 %v247, i64 %i238, i64 %i238
  %v249 = add i64 %i238, 2
  %v250 = icmp ult i64 %v249, 24
  br i1 %v250, label %b236, label %b237
b237:
  %v251 = phi i64 [ %v244, %b236 ], [ %v248, %b245 ]
  %v252 = phi i64 [ %v244, %b236 ], [ 9223372036854775807, %b245 ]
  %v253 = fneg double 0x0000000000000000
  %v254 = mul i5 %v230, %v230
  store i1 %v225, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 7)
  %v255 = sub i1 %v228, true
  %v256 = fsub float %v224, %v224
  %v257 = call i32 @llvm.fptosi.sat.i32.f64(double %v229)
  %v258 = or i64 %v251, %v232
  %v259 = call i32 @llvm.fptoui.sat.i32.f32(float 0x4008000000000000)
  %v260 = and i32 %v257, 15
  switch i32 %v260, label %b262 [ i32 2, label %b263 i32 0, label %b263 i32 7, label %b263 i32 14, label %b263 i32 1, label %b263 i32 13, label %b263 i32 9, label %b263 ]
b263:
  %v264 = and i64 %v232, 63
  %v265 = getelementptr inbounds i5, ptr @g2, i64 %v264
  %v266 = load i5, ptr %v265
  br label %b261
b262:
  %v267 = uitofp i16 %v223 to double
  %v268 = add i48 %v235, -140737488355328
  br label %b261
b261:
  %v269 = phi i5 [ %v254, %b263 ], [ 1, %b262 ]
  %v270 = phi i5 [ %v254, %b263 ], [ %v254, %b262 ]
  %v271 = phi i5 [ %v266, %b263 ], [ %v254, %b262 ]
  %v272 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 7)
  %v273 = zext i64 %v251 to i128
  %v274 = trunc i128 %v273 to i64
  %v275 = fmul double %v253, %v229
  store float %v256, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 4)
  %v276 = trunc i64 %v251 to i24
  %v277 = call double @f0(double 0x3FE0000000000000, float %v224, i128 %v273, i24 %v276, double %v253, i32 %v257)
  store i1 %v272, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 6)
  %v278 = fneg double %v277
  %v279 = call i64 @llvm.ctpop.i64(i64 %v258)
  store i1 %v255, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 0)
  %v280 = icmp ugt i64 %v279, %v279
  %v281 = select i1 %v280, i48 %v235, i48 %v235
  %v282 = and i32 %v257, %v259
  %v283 = and i1 %v228, false
  %v284 = xor i64 %v258, %v258
  %v285 = call i24 @f1(i64 %v274, double %v277, i32 -2147483648, i16 %v227)
  %v286 = call double @llvm.trunc.f64(double %p2)
  %v287 = icmp slt i17 8192, %p0
  %v288 = select i1 %v287, i17 0, i17 %p0
  %v289 = fadd float %v256, 0x0000000000000000
  %v290 = call i1 @llvm.usub.sat.i1(i1 %v283, i1 %v272)
  %v291 = and i64 %v284, 7
  %v292 = getelementptr inbounds i1, ptr @g1, i64 %v291
  store i1 %v283, ptr %v292
  %v293 = sub i32 %v282, %v259
  %v294 = call i32 @llvm.fptosi.sat.i32.f64(double %v253)
  %v295 = fdiv float %v289, %v224
  %v296 = zext i5 %v269 to i33
  %v297 = or i33 %v296, %v296
  %v298 = add i32 %v294, 2147483647
  %v299 = call i128 @llvm.bitreverse.i128(i128 %v273)
  %v300 = fneg double %p2
  %v301 = fmul float 0xBFF8000000000000, %v295
  %v302 = fadd double %v286, 0x0000000000000000
  %v303 = xor i64 %v284, %v274
  %v304 = call i24 @f1(i64 %v284, double %v277, i32 %v294, i16 %v227)
  %v305 = xor i32 %v294, 2147483647
  %v306 = call double @llvm.round.f64(double %v302)
  br i1 false, label %b307, label %b308
b307:
  %v310 = call double @llvm.fma.f64(double %v302, double %p1, double %v286)
  %v311 = call i24 @f1(i64 %v284, double %v277, i32 %v293, i16 %v227)
  br label %b309
b308:
  %v312 = fcmp ule double %v286, %v302
  %v313 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 5)
  %v314 = fadd double %p1, %v278
  br label %b309
b309:
  %v315 = phi i24 [ %v304, %b307 ], [ %v285, %b308 ]
  %v316 = xor i64 %v279, %v284
  %v317 = and i64 %v251, 15
  %v318 = getelementptr inbounds i48, ptr @g0, i64 %v317
  store i48 %v235, ptr %v318
  %v319 = call double @llvm.roundeven.f64(double %v306)
  %v320 = fsub double %v277, %v302
  %v321 = call i24 @f1(i64 %v279, double %v306, i32 %v294, i16 9218)
  %v322 = fadd float %v301, %v256
  %v323 = and i64 %v316, 63
  %v324 = lshr i64 %v284, %v323
  br i1 %v272, label %b325, label %b327
b325:
  %v328 = fcmp ogt double %v320, %v302
  %v329 = mul i64 %v303, %v284
  br label %b330
b330:
  %i332 = phi i8 [ 0, %b325 ], [ %v340, %b338 ]
  %c333 = phi i32 [ %v305, %b325 ], [ %v339, %b338 ]
  %c334 = phi i32 [ %v298, %b325 ], [ %v298, %b338 ]
  %v335 = or i64 %v303, 1
  %v336 = lshr i64 %v324, 1
  %v337 = srem i64 %v336, %v335
  br i1 %v328, label %b331, label %b338
b338:
  %v339 = add i32 %v282, %v294
  %v340 = add i8 %i332, 1
  %v341 = icmp ult i8 %v340, 32
  br i1 %v341, label %b330, label %b331
b331:
  %v342 = phi i64 [ %v337, %b330 ], [ %v337, %b338 ]
  br label %b327
b327:
  %v343 = phi i64 [ %v303, %b309 ], [ %v342, %b331 ]
  %v344 = phi i1 [ %v287, %b309 ], [ %v290, %b331 ]
  %v345 = add i32 %v282, %v259
  %v346 = mul i64 %v343, %v284
  %v347 = call i24 @f1(i64 %v346, double %v300, i32 %v294, i16 %v223)
  %v348 = call i1 @llvm.ctlz.i1(i1 %v344, i1 false)
  ret double %v302
}

define i32 @main() {
entry:
  %v349 = call double @f0(double 0x8000000000000000, float 0x3FF0000000000000, i128 9223372036854775807, i24 -8388608, double 0x4008000000000000, i32 3)
  %v350 = fcmp uno double %v349, %v349
  %v351 = select i1 %v350, double 1.0, double %v349
  %v352 = bitcast double %v351 to i64
  %v353 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v354 = mul i64 %v353, 6364136223846793005
  %v355 = xor i64 %v354, %v352
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %v355)
  %v356 = call i24 @f1(i64 9223372036854775807, double 0x0000000000000000, i32 -943513838, i16 4)
  %v357 = zext i24 %v356 to i64
  %v358 = call i64 @llvm.fshl.i64(i64 %v355, i64 %v355, i64 7)
  %v359 = mul i64 %v358, 6364136223846793005
  %v360 = xor i64 %v359, %v357
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %v360)
  %v361 = call double @f2(i17 8192, double 0x8000000000000000, double 0x0000000000000000)
  %v362 = fcmp uno double %v361, %v361
  %v363 = select i1 %v362, double 1.0, double %v361
  %v364 = bitcast double %v363 to i64
  %v365 = call i64 @llvm.fshl.i64(i64 %v360, i64 %v360, i64 7)
  %v366 = mul i64 %v365, 6364136223846793005
  %v367 = xor i64 %v366, %v364
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %v367)
  %v368 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 0)
  %v369 = zext i48 %v368 to i64
  %v370 = call i64 @llvm.fshl.i64(i64 %v367, i64 %v367, i64 7)
  %v371 = mul i64 %v370, 6364136223846793005
  %v372 = xor i64 %v371, %v369
  %v373 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 1)
  %v374 = zext i48 %v373 to i64
  %v375 = call i64 @llvm.fshl.i64(i64 %v372, i64 %v372, i64 7)
  %v376 = mul i64 %v375, 6364136223846793005
  %v377 = xor i64 %v376, %v374
  %v378 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 2)
  %v379 = zext i48 %v378 to i64
  %v380 = call i64 @llvm.fshl.i64(i64 %v377, i64 %v377, i64 7)
  %v381 = mul i64 %v380, 6364136223846793005
  %v382 = xor i64 %v381, %v379
  %v383 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 3)
  %v384 = zext i48 %v383 to i64
  %v385 = call i64 @llvm.fshl.i64(i64 %v382, i64 %v382, i64 7)
  %v386 = mul i64 %v385, 6364136223846793005
  %v387 = xor i64 %v386, %v384
  %v388 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 4)
  %v389 = zext i48 %v388 to i64
  %v390 = call i64 @llvm.fshl.i64(i64 %v387, i64 %v387, i64 7)
  %v391 = mul i64 %v390, 6364136223846793005
  %v392 = xor i64 %v391, %v389
  %v393 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 5)
  %v394 = zext i48 %v393 to i64
  %v395 = call i64 @llvm.fshl.i64(i64 %v392, i64 %v392, i64 7)
  %v396 = mul i64 %v395, 6364136223846793005
  %v397 = xor i64 %v396, %v394
  %v398 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 6)
  %v399 = zext i48 %v398 to i64
  %v400 = call i64 @llvm.fshl.i64(i64 %v397, i64 %v397, i64 7)
  %v401 = mul i64 %v400, 6364136223846793005
  %v402 = xor i64 %v401, %v399
  %v403 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 7)
  %v404 = zext i48 %v403 to i64
  %v405 = call i64 @llvm.fshl.i64(i64 %v402, i64 %v402, i64 7)
  %v406 = mul i64 %v405, 6364136223846793005
  %v407 = xor i64 %v406, %v404
  %v408 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 8)
  %v409 = zext i48 %v408 to i64
  %v410 = call i64 @llvm.fshl.i64(i64 %v407, i64 %v407, i64 7)
  %v411 = mul i64 %v410, 6364136223846793005
  %v412 = xor i64 %v411, %v409
  %v413 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 9)
  %v414 = zext i48 %v413 to i64
  %v415 = call i64 @llvm.fshl.i64(i64 %v412, i64 %v412, i64 7)
  %v416 = mul i64 %v415, 6364136223846793005
  %v417 = xor i64 %v416, %v414
  %v418 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 10)
  %v419 = zext i48 %v418 to i64
  %v420 = call i64 @llvm.fshl.i64(i64 %v417, i64 %v417, i64 7)
  %v421 = mul i64 %v420, 6364136223846793005
  %v422 = xor i64 %v421, %v419
  %v423 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 11)
  %v424 = zext i48 %v423 to i64
  %v425 = call i64 @llvm.fshl.i64(i64 %v422, i64 %v422, i64 7)
  %v426 = mul i64 %v425, 6364136223846793005
  %v427 = xor i64 %v426, %v424
  %v428 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 12)
  %v429 = zext i48 %v428 to i64
  %v430 = call i64 @llvm.fshl.i64(i64 %v427, i64 %v427, i64 7)
  %v431 = mul i64 %v430, 6364136223846793005
  %v432 = xor i64 %v431, %v429
  %v433 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 13)
  %v434 = zext i48 %v433 to i64
  %v435 = call i64 @llvm.fshl.i64(i64 %v432, i64 %v432, i64 7)
  %v436 = mul i64 %v435, 6364136223846793005
  %v437 = xor i64 %v436, %v434
  %v438 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 14)
  %v439 = zext i48 %v438 to i64
  %v440 = call i64 @llvm.fshl.i64(i64 %v437, i64 %v437, i64 7)
  %v441 = mul i64 %v440, 6364136223846793005
  %v442 = xor i64 %v441, %v439
  %v443 = load i48, ptr getelementptr inbounds ([16 x i48], ptr @g0, i64 0, i64 15)
  %v444 = zext i48 %v443 to i64
  %v445 = call i64 @llvm.fshl.i64(i64 %v442, i64 %v442, i64 7)
  %v446 = mul i64 %v445, 6364136223846793005
  %v447 = xor i64 %v446, %v444
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %v447)
  %v448 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 0)
  %v449 = sext i1 %v448 to i64
  %v450 = call i64 @llvm.fshl.i64(i64 %v447, i64 %v447, i64 7)
  %v451 = mul i64 %v450, 6364136223846793005
  %v452 = xor i64 %v451, %v449
  %v453 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 1)
  %v454 = sext i1 %v453 to i64
  %v455 = call i64 @llvm.fshl.i64(i64 %v452, i64 %v452, i64 7)
  %v456 = mul i64 %v455, 6364136223846793005
  %v457 = xor i64 %v456, %v454
  %v458 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 2)
  %v459 = sext i1 %v458 to i64
  %v460 = call i64 @llvm.fshl.i64(i64 %v457, i64 %v457, i64 7)
  %v461 = mul i64 %v460, 6364136223846793005
  %v462 = xor i64 %v461, %v459
  %v463 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 3)
  %v464 = sext i1 %v463 to i64
  %v465 = call i64 @llvm.fshl.i64(i64 %v462, i64 %v462, i64 7)
  %v466 = mul i64 %v465, 6364136223846793005
  %v467 = xor i64 %v466, %v464
  %v468 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 4)
  %v469 = sext i1 %v468 to i64
  %v470 = call i64 @llvm.fshl.i64(i64 %v467, i64 %v467, i64 7)
  %v471 = mul i64 %v470, 6364136223846793005
  %v472 = xor i64 %v471, %v469
  %v473 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 5)
  %v474 = sext i1 %v473 to i64
  %v475 = call i64 @llvm.fshl.i64(i64 %v472, i64 %v472, i64 7)
  %v476 = mul i64 %v475, 6364136223846793005
  %v477 = xor i64 %v476, %v474
  %v478 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 6)
  %v479 = sext i1 %v478 to i64
  %v480 = call i64 @llvm.fshl.i64(i64 %v477, i64 %v477, i64 7)
  %v481 = mul i64 %v480, 6364136223846793005
  %v482 = xor i64 %v481, %v479
  %v483 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 7)
  %v484 = sext i1 %v483 to i64
  %v485 = call i64 @llvm.fshl.i64(i64 %v482, i64 %v482, i64 7)
  %v486 = mul i64 %v485, 6364136223846793005
  %v487 = xor i64 %v486, %v484
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %v487)
  %v488 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 0)
  %v489 = sext i5 %v488 to i64
  %v490 = call i64 @llvm.fshl.i64(i64 %v487, i64 %v487, i64 7)
  %v491 = mul i64 %v490, 6364136223846793005
  %v492 = xor i64 %v491, %v489
  %v493 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 1)
  %v494 = sext i5 %v493 to i64
  %v495 = call i64 @llvm.fshl.i64(i64 %v492, i64 %v492, i64 7)
  %v496 = mul i64 %v495, 6364136223846793005
  %v497 = xor i64 %v496, %v494
  %v498 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 2)
  %v499 = sext i5 %v498 to i64
  %v500 = call i64 @llvm.fshl.i64(i64 %v497, i64 %v497, i64 7)
  %v501 = mul i64 %v500, 6364136223846793005
  %v502 = xor i64 %v501, %v499
  %v503 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 3)
  %v504 = sext i5 %v503 to i64
  %v505 = call i64 @llvm.fshl.i64(i64 %v502, i64 %v502, i64 7)
  %v506 = mul i64 %v505, 6364136223846793005
  %v507 = xor i64 %v506, %v504
  %v508 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 4)
  %v509 = sext i5 %v508 to i64
  %v510 = call i64 @llvm.fshl.i64(i64 %v507, i64 %v507, i64 7)
  %v511 = mul i64 %v510, 6364136223846793005
  %v512 = xor i64 %v511, %v509
  %v513 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 5)
  %v514 = sext i5 %v513 to i64
  %v515 = call i64 @llvm.fshl.i64(i64 %v512, i64 %v512, i64 7)
  %v516 = mul i64 %v515, 6364136223846793005
  %v517 = xor i64 %v516, %v514
  %v518 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 6)
  %v519 = sext i5 %v518 to i64
  %v520 = call i64 @llvm.fshl.i64(i64 %v517, i64 %v517, i64 7)
  %v521 = mul i64 %v520, 6364136223846793005
  %v522 = xor i64 %v521, %v519
  %v523 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 7)
  %v524 = sext i5 %v523 to i64
  %v525 = call i64 @llvm.fshl.i64(i64 %v522, i64 %v522, i64 7)
  %v526 = mul i64 %v525, 6364136223846793005
  %v527 = xor i64 %v526, %v524
  %v528 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 8)
  %v529 = sext i5 %v528 to i64
  %v530 = call i64 @llvm.fshl.i64(i64 %v527, i64 %v527, i64 7)
  %v531 = mul i64 %v530, 6364136223846793005
  %v532 = xor i64 %v531, %v529
  %v533 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 9)
  %v534 = sext i5 %v533 to i64
  %v535 = call i64 @llvm.fshl.i64(i64 %v532, i64 %v532, i64 7)
  %v536 = mul i64 %v535, 6364136223846793005
  %v537 = xor i64 %v536, %v534
  %v538 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 10)
  %v539 = sext i5 %v538 to i64
  %v540 = call i64 @llvm.fshl.i64(i64 %v537, i64 %v537, i64 7)
  %v541 = mul i64 %v540, 6364136223846793005
  %v542 = xor i64 %v541, %v539
  %v543 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 11)
  %v544 = sext i5 %v543 to i64
  %v545 = call i64 @llvm.fshl.i64(i64 %v542, i64 %v542, i64 7)
  %v546 = mul i64 %v545, 6364136223846793005
  %v547 = xor i64 %v546, %v544
  %v548 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 12)
  %v549 = sext i5 %v548 to i64
  %v550 = call i64 @llvm.fshl.i64(i64 %v547, i64 %v547, i64 7)
  %v551 = mul i64 %v550, 6364136223846793005
  %v552 = xor i64 %v551, %v549
  %v553 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 13)
  %v554 = sext i5 %v553 to i64
  %v555 = call i64 @llvm.fshl.i64(i64 %v552, i64 %v552, i64 7)
  %v556 = mul i64 %v555, 6364136223846793005
  %v557 = xor i64 %v556, %v554
  %v558 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 14)
  %v559 = sext i5 %v558 to i64
  %v560 = call i64 @llvm.fshl.i64(i64 %v557, i64 %v557, i64 7)
  %v561 = mul i64 %v560, 6364136223846793005
  %v562 = xor i64 %v561, %v559
  %v563 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 15)
  %v564 = sext i5 %v563 to i64
  %v565 = call i64 @llvm.fshl.i64(i64 %v562, i64 %v562, i64 7)
  %v566 = mul i64 %v565, 6364136223846793005
  %v567 = xor i64 %v566, %v564
  %v568 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 16)
  %v569 = sext i5 %v568 to i64
  %v570 = call i64 @llvm.fshl.i64(i64 %v567, i64 %v567, i64 7)
  %v571 = mul i64 %v570, 6364136223846793005
  %v572 = xor i64 %v571, %v569
  %v573 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 17)
  %v574 = sext i5 %v573 to i64
  %v575 = call i64 @llvm.fshl.i64(i64 %v572, i64 %v572, i64 7)
  %v576 = mul i64 %v575, 6364136223846793005
  %v577 = xor i64 %v576, %v574
  %v578 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 18)
  %v579 = sext i5 %v578 to i64
  %v580 = call i64 @llvm.fshl.i64(i64 %v577, i64 %v577, i64 7)
  %v581 = mul i64 %v580, 6364136223846793005
  %v582 = xor i64 %v581, %v579
  %v583 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 19)
  %v584 = sext i5 %v583 to i64
  %v585 = call i64 @llvm.fshl.i64(i64 %v582, i64 %v582, i64 7)
  %v586 = mul i64 %v585, 6364136223846793005
  %v587 = xor i64 %v586, %v584
  %v588 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 20)
  %v589 = sext i5 %v588 to i64
  %v590 = call i64 @llvm.fshl.i64(i64 %v587, i64 %v587, i64 7)
  %v591 = mul i64 %v590, 6364136223846793005
  %v592 = xor i64 %v591, %v589
  %v593 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 21)
  %v594 = sext i5 %v593 to i64
  %v595 = call i64 @llvm.fshl.i64(i64 %v592, i64 %v592, i64 7)
  %v596 = mul i64 %v595, 6364136223846793005
  %v597 = xor i64 %v596, %v594
  %v598 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 22)
  %v599 = sext i5 %v598 to i64
  %v600 = call i64 @llvm.fshl.i64(i64 %v597, i64 %v597, i64 7)
  %v601 = mul i64 %v600, 6364136223846793005
  %v602 = xor i64 %v601, %v599
  %v603 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 23)
  %v604 = sext i5 %v603 to i64
  %v605 = call i64 @llvm.fshl.i64(i64 %v602, i64 %v602, i64 7)
  %v606 = mul i64 %v605, 6364136223846793005
  %v607 = xor i64 %v606, %v604
  %v608 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 24)
  %v609 = sext i5 %v608 to i64
  %v610 = call i64 @llvm.fshl.i64(i64 %v607, i64 %v607, i64 7)
  %v611 = mul i64 %v610, 6364136223846793005
  %v612 = xor i64 %v611, %v609
  %v613 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 25)
  %v614 = sext i5 %v613 to i64
  %v615 = call i64 @llvm.fshl.i64(i64 %v612, i64 %v612, i64 7)
  %v616 = mul i64 %v615, 6364136223846793005
  %v617 = xor i64 %v616, %v614
  %v618 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 26)
  %v619 = sext i5 %v618 to i64
  %v620 = call i64 @llvm.fshl.i64(i64 %v617, i64 %v617, i64 7)
  %v621 = mul i64 %v620, 6364136223846793005
  %v622 = xor i64 %v621, %v619
  %v623 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 27)
  %v624 = sext i5 %v623 to i64
  %v625 = call i64 @llvm.fshl.i64(i64 %v622, i64 %v622, i64 7)
  %v626 = mul i64 %v625, 6364136223846793005
  %v627 = xor i64 %v626, %v624
  %v628 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 28)
  %v629 = sext i5 %v628 to i64
  %v630 = call i64 @llvm.fshl.i64(i64 %v627, i64 %v627, i64 7)
  %v631 = mul i64 %v630, 6364136223846793005
  %v632 = xor i64 %v631, %v629
  %v633 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 29)
  %v634 = sext i5 %v633 to i64
  %v635 = call i64 @llvm.fshl.i64(i64 %v632, i64 %v632, i64 7)
  %v636 = mul i64 %v635, 6364136223846793005
  %v637 = xor i64 %v636, %v634
  %v638 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 30)
  %v639 = sext i5 %v638 to i64
  %v640 = call i64 @llvm.fshl.i64(i64 %v637, i64 %v637, i64 7)
  %v641 = mul i64 %v640, 6364136223846793005
  %v642 = xor i64 %v641, %v639
  %v643 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 31)
  %v644 = sext i5 %v643 to i64
  %v645 = call i64 @llvm.fshl.i64(i64 %v642, i64 %v642, i64 7)
  %v646 = mul i64 %v645, 6364136223846793005
  %v647 = xor i64 %v646, %v644
  %v648 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 32)
  %v649 = sext i5 %v648 to i64
  %v650 = call i64 @llvm.fshl.i64(i64 %v647, i64 %v647, i64 7)
  %v651 = mul i64 %v650, 6364136223846793005
  %v652 = xor i64 %v651, %v649
  %v653 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 33)
  %v654 = sext i5 %v653 to i64
  %v655 = call i64 @llvm.fshl.i64(i64 %v652, i64 %v652, i64 7)
  %v656 = mul i64 %v655, 6364136223846793005
  %v657 = xor i64 %v656, %v654
  %v658 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 34)
  %v659 = sext i5 %v658 to i64
  %v660 = call i64 @llvm.fshl.i64(i64 %v657, i64 %v657, i64 7)
  %v661 = mul i64 %v660, 6364136223846793005
  %v662 = xor i64 %v661, %v659
  %v663 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 35)
  %v664 = sext i5 %v663 to i64
  %v665 = call i64 @llvm.fshl.i64(i64 %v662, i64 %v662, i64 7)
  %v666 = mul i64 %v665, 6364136223846793005
  %v667 = xor i64 %v666, %v664
  %v668 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 36)
  %v669 = sext i5 %v668 to i64
  %v670 = call i64 @llvm.fshl.i64(i64 %v667, i64 %v667, i64 7)
  %v671 = mul i64 %v670, 6364136223846793005
  %v672 = xor i64 %v671, %v669
  %v673 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 37)
  %v674 = sext i5 %v673 to i64
  %v675 = call i64 @llvm.fshl.i64(i64 %v672, i64 %v672, i64 7)
  %v676 = mul i64 %v675, 6364136223846793005
  %v677 = xor i64 %v676, %v674
  %v678 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 38)
  %v679 = sext i5 %v678 to i64
  %v680 = call i64 @llvm.fshl.i64(i64 %v677, i64 %v677, i64 7)
  %v681 = mul i64 %v680, 6364136223846793005
  %v682 = xor i64 %v681, %v679
  %v683 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 39)
  %v684 = sext i5 %v683 to i64
  %v685 = call i64 @llvm.fshl.i64(i64 %v682, i64 %v682, i64 7)
  %v686 = mul i64 %v685, 6364136223846793005
  %v687 = xor i64 %v686, %v684
  %v688 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 40)
  %v689 = sext i5 %v688 to i64
  %v690 = call i64 @llvm.fshl.i64(i64 %v687, i64 %v687, i64 7)
  %v691 = mul i64 %v690, 6364136223846793005
  %v692 = xor i64 %v691, %v689
  %v693 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 41)
  %v694 = sext i5 %v693 to i64
  %v695 = call i64 @llvm.fshl.i64(i64 %v692, i64 %v692, i64 7)
  %v696 = mul i64 %v695, 6364136223846793005
  %v697 = xor i64 %v696, %v694
  %v698 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 42)
  %v699 = sext i5 %v698 to i64
  %v700 = call i64 @llvm.fshl.i64(i64 %v697, i64 %v697, i64 7)
  %v701 = mul i64 %v700, 6364136223846793005
  %v702 = xor i64 %v701, %v699
  %v703 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 43)
  %v704 = sext i5 %v703 to i64
  %v705 = call i64 @llvm.fshl.i64(i64 %v702, i64 %v702, i64 7)
  %v706 = mul i64 %v705, 6364136223846793005
  %v707 = xor i64 %v706, %v704
  %v708 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 44)
  %v709 = sext i5 %v708 to i64
  %v710 = call i64 @llvm.fshl.i64(i64 %v707, i64 %v707, i64 7)
  %v711 = mul i64 %v710, 6364136223846793005
  %v712 = xor i64 %v711, %v709
  %v713 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 45)
  %v714 = sext i5 %v713 to i64
  %v715 = call i64 @llvm.fshl.i64(i64 %v712, i64 %v712, i64 7)
  %v716 = mul i64 %v715, 6364136223846793005
  %v717 = xor i64 %v716, %v714
  %v718 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 46)
  %v719 = sext i5 %v718 to i64
  %v720 = call i64 @llvm.fshl.i64(i64 %v717, i64 %v717, i64 7)
  %v721 = mul i64 %v720, 6364136223846793005
  %v722 = xor i64 %v721, %v719
  %v723 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 47)
  %v724 = sext i5 %v723 to i64
  %v725 = call i64 @llvm.fshl.i64(i64 %v722, i64 %v722, i64 7)
  %v726 = mul i64 %v725, 6364136223846793005
  %v727 = xor i64 %v726, %v724
  %v728 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 48)
  %v729 = sext i5 %v728 to i64
  %v730 = call i64 @llvm.fshl.i64(i64 %v727, i64 %v727, i64 7)
  %v731 = mul i64 %v730, 6364136223846793005
  %v732 = xor i64 %v731, %v729
  %v733 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 49)
  %v734 = sext i5 %v733 to i64
  %v735 = call i64 @llvm.fshl.i64(i64 %v732, i64 %v732, i64 7)
  %v736 = mul i64 %v735, 6364136223846793005
  %v737 = xor i64 %v736, %v734
  %v738 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 50)
  %v739 = sext i5 %v738 to i64
  %v740 = call i64 @llvm.fshl.i64(i64 %v737, i64 %v737, i64 7)
  %v741 = mul i64 %v740, 6364136223846793005
  %v742 = xor i64 %v741, %v739
  %v743 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 51)
  %v744 = sext i5 %v743 to i64
  %v745 = call i64 @llvm.fshl.i64(i64 %v742, i64 %v742, i64 7)
  %v746 = mul i64 %v745, 6364136223846793005
  %v747 = xor i64 %v746, %v744
  %v748 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 52)
  %v749 = sext i5 %v748 to i64
  %v750 = call i64 @llvm.fshl.i64(i64 %v747, i64 %v747, i64 7)
  %v751 = mul i64 %v750, 6364136223846793005
  %v752 = xor i64 %v751, %v749
  %v753 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 53)
  %v754 = sext i5 %v753 to i64
  %v755 = call i64 @llvm.fshl.i64(i64 %v752, i64 %v752, i64 7)
  %v756 = mul i64 %v755, 6364136223846793005
  %v757 = xor i64 %v756, %v754
  %v758 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 54)
  %v759 = sext i5 %v758 to i64
  %v760 = call i64 @llvm.fshl.i64(i64 %v757, i64 %v757, i64 7)
  %v761 = mul i64 %v760, 6364136223846793005
  %v762 = xor i64 %v761, %v759
  %v763 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 55)
  %v764 = sext i5 %v763 to i64
  %v765 = call i64 @llvm.fshl.i64(i64 %v762, i64 %v762, i64 7)
  %v766 = mul i64 %v765, 6364136223846793005
  %v767 = xor i64 %v766, %v764
  %v768 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 56)
  %v769 = sext i5 %v768 to i64
  %v770 = call i64 @llvm.fshl.i64(i64 %v767, i64 %v767, i64 7)
  %v771 = mul i64 %v770, 6364136223846793005
  %v772 = xor i64 %v771, %v769
  %v773 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 57)
  %v774 = sext i5 %v773 to i64
  %v775 = call i64 @llvm.fshl.i64(i64 %v772, i64 %v772, i64 7)
  %v776 = mul i64 %v775, 6364136223846793005
  %v777 = xor i64 %v776, %v774
  %v778 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 58)
  %v779 = sext i5 %v778 to i64
  %v780 = call i64 @llvm.fshl.i64(i64 %v777, i64 %v777, i64 7)
  %v781 = mul i64 %v780, 6364136223846793005
  %v782 = xor i64 %v781, %v779
  %v783 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 59)
  %v784 = sext i5 %v783 to i64
  %v785 = call i64 @llvm.fshl.i64(i64 %v782, i64 %v782, i64 7)
  %v786 = mul i64 %v785, 6364136223846793005
  %v787 = xor i64 %v786, %v784
  %v788 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 60)
  %v789 = sext i5 %v788 to i64
  %v790 = call i64 @llvm.fshl.i64(i64 %v787, i64 %v787, i64 7)
  %v791 = mul i64 %v790, 6364136223846793005
  %v792 = xor i64 %v791, %v789
  %v793 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 61)
  %v794 = sext i5 %v793 to i64
  %v795 = call i64 @llvm.fshl.i64(i64 %v792, i64 %v792, i64 7)
  %v796 = mul i64 %v795, 6364136223846793005
  %v797 = xor i64 %v796, %v794
  %v798 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 62)
  %v799 = sext i5 %v798 to i64
  %v800 = call i64 @llvm.fshl.i64(i64 %v797, i64 %v797, i64 7)
  %v801 = mul i64 %v800, 6364136223846793005
  %v802 = xor i64 %v801, %v799
  %v803 = load i5, ptr getelementptr inbounds ([64 x i5], ptr @g2, i64 0, i64 63)
  %v804 = sext i5 %v803 to i64
  %v805 = call i64 @llvm.fshl.i64(i64 %v802, i64 %v802, i64 7)
  %v806 = mul i64 %v805, 6364136223846793005
  %v807 = xor i64 %v806, %v804
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %v807)
  %v808 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 0)
  %v809 = fcmp uno float %v808, %v808
  %v810 = select i1 %v809, float 1.0, float %v808
  %v811 = bitcast float %v810 to i32
  %v812 = zext i32 %v811 to i64
  %v813 = call i64 @llvm.fshl.i64(i64 %v807, i64 %v807, i64 7)
  %v814 = mul i64 %v813, 6364136223846793005
  %v815 = xor i64 %v814, %v812
  %v816 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 1)
  %v817 = fcmp uno float %v816, %v816
  %v818 = select i1 %v817, float 1.0, float %v816
  %v819 = bitcast float %v818 to i32
  %v820 = zext i32 %v819 to i64
  %v821 = call i64 @llvm.fshl.i64(i64 %v815, i64 %v815, i64 7)
  %v822 = mul i64 %v821, 6364136223846793005
  %v823 = xor i64 %v822, %v820
  %v824 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 2)
  %v825 = fcmp uno float %v824, %v824
  %v826 = select i1 %v825, float 1.0, float %v824
  %v827 = bitcast float %v826 to i32
  %v828 = zext i32 %v827 to i64
  %v829 = call i64 @llvm.fshl.i64(i64 %v823, i64 %v823, i64 7)
  %v830 = mul i64 %v829, 6364136223846793005
  %v831 = xor i64 %v830, %v828
  %v832 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 3)
  %v833 = fcmp uno float %v832, %v832
  %v834 = select i1 %v833, float 1.0, float %v832
  %v835 = bitcast float %v834 to i32
  %v836 = zext i32 %v835 to i64
  %v837 = call i64 @llvm.fshl.i64(i64 %v831, i64 %v831, i64 7)
  %v838 = mul i64 %v837, 6364136223846793005
  %v839 = xor i64 %v838, %v836
  %v840 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 4)
  %v841 = fcmp uno float %v840, %v840
  %v842 = select i1 %v841, float 1.0, float %v840
  %v843 = bitcast float %v842 to i32
  %v844 = zext i32 %v843 to i64
  %v845 = call i64 @llvm.fshl.i64(i64 %v839, i64 %v839, i64 7)
  %v846 = mul i64 %v845, 6364136223846793005
  %v847 = xor i64 %v846, %v844
  %v848 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 5)
  %v849 = fcmp uno float %v848, %v848
  %v850 = select i1 %v849, float 1.0, float %v848
  %v851 = bitcast float %v850 to i32
  %v852 = zext i32 %v851 to i64
  %v853 = call i64 @llvm.fshl.i64(i64 %v847, i64 %v847, i64 7)
  %v854 = mul i64 %v853, 6364136223846793005
  %v855 = xor i64 %v854, %v852
  %v856 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 6)
  %v857 = fcmp uno float %v856, %v856
  %v858 = select i1 %v857, float 1.0, float %v856
  %v859 = bitcast float %v858 to i32
  %v860 = zext i32 %v859 to i64
  %v861 = call i64 @llvm.fshl.i64(i64 %v855, i64 %v855, i64 7)
  %v862 = mul i64 %v861, 6364136223846793005
  %v863 = xor i64 %v862, %v860
  %v864 = load float, ptr getelementptr inbounds ([8 x float], ptr @g3, i64 0, i64 7)
  %v865 = fcmp uno float %v864, %v864
  %v866 = select i1 %v865, float 1.0, float %v864
  %v867 = bitcast float %v866 to i32
  %v868 = zext i32 %v867 to i64
  %v869 = call i64 @llvm.fshl.i64(i64 %v863, i64 %v863, i64 7)
  %v870 = mul i64 %v869, 6364136223846793005
  %v871 = xor i64 %v870, %v868
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %v871)
  ret i32 0
}

declare i32 @printf(ptr, ...)
declare double @llvm.fabs.f64(double)
declare double @llvm.fma.f64(double, double, double)
declare double @llvm.rint.f64(double)
declare double @llvm.round.f64(double)
declare double @llvm.roundeven.f64(double)
declare double @llvm.sqrt.f64(double)
declare double @llvm.trunc.f64(double)
declare float @llvm.floor.f32(float)
declare float @llvm.roundeven.f32(float)
declare i1 @llvm.ctlz.i1(i1, i1)
declare i1 @llvm.usub.sat.i1(i1, i1)
declare i128 @llvm.bitreverse.i128(i128)
declare i128 @llvm.fshl.i128(i128, i128, i128)
declare i32 @llvm.bswap.i32(i32)
declare i32 @llvm.ctpop.i32(i32)
declare i32 @llvm.fptosi.sat.i32.f32(float)
declare i32 @llvm.fptosi.sat.i32.f64(double)
declare i32 @llvm.fptoui.sat.i32.f32(float)
declare i64 @llvm.ctpop.i64(i64)
declare i64 @llvm.fshl.i64(i64, i64, i64)
declare i8 @llvm.fshr.i8(i8, i8, i8)
declare { i16, i1 } @llvm.usub.with.overflow.i16(i16, i16)
