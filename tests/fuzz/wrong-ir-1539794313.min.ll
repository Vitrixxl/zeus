; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-14/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-14/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [32 x i1] [i1 false, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true, i1 true, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 false, i1 false, i1 false, i1 true, i1 false, i1 false, i1 false, i1 false, i1 true, i1 true, i1 true, i1 true, i1 true, i1 false, i1 true, i1 true, i1 true]
@g1 = global [8 x i32] [i32 3, i32 32, i32 -2147483648, i32 -320586431, i32 0, i32 2147483647, i32 -1, i32 2147483647]
@g2 = global [4 x i32] [i32 0, i32 0, i32 -1, i32 1691908326]
@g3 = global [8 x i1] [i1 true, i1 false, i1 true, i1 false, i1 false, i1 false, i1 true, i1 false]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i64 @f0(i32 %p0, i128 %p1, i64 %p2, i32 %p3, i32 %p4, i1 %p5, i1 %p6) {
entry:
  %v1 = sub i64 %p2, 1429782000159333453
  %v4 = zext i1 %p5 to i16
  %v5 = and i32 %p0, 7
  %v6 = or i32 %v5, 1
  %v7 = mul i32 %v6, 3
  br label %b2

b2:                                               ; preds = %b2, %entry
  %i8 = phi i32 [ 0, %entry ], [ %v14, %b2 ]
  %c9 = phi i1 [ %p6, %entry ], [ %c9, %b2 ]
  %c10 = phi i16 [ %v4, %entry ], [ %c10, %b2 ]
  %c11 = phi i16 [ 18741, %entry ], [ 32767, %b2 ]
  %v12 = icmp ugt i32 %p0, %p0
  %v13 = select i1 %v12, i128 34359738368, i128 %p1
  %v14 = add i32 %i8, 3
  %v15 = icmp ult i32 %v14, %v7
  br i1 %v15, label %b2, label %b3

b3:                                               ; preds = %b2
  %v16 = phi i16 [ %c10, %b2 ]
  %v17 = phi i128 [ %p1, %b2 ]
  %v18 = phi i128 [ 70368744177664, %b2 ]
  %v19 = mul i32 %p4, %p0
  br i1 false, label %b20, label %b22

b20:                                              ; preds = %b3
  %v23 = add i32 1, %v19
  %v24 = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %p4, i32 %p4)
  %v25 = extractvalue { i32, i1 } %v24, 0
  %v26 = extractvalue { i32, i1 } %v24, 1
  br i1 %p5, label %b27, label %b29

b27:                                              ; preds = %b20
  %v30 = and i1 %p6, %v26
  %v31 = and i64 4766724612279437811, 31
  %v32 = getelementptr inbounds i1, ptr @g0, i64 %v31
  %v33 = load i1, ptr %v32, align 1
  %v34 = lshr i64 %p2, 2
  %v35 = lshr i64 %p2, 2
  %v36 = add nuw nsw i64 %v34, %v35
  %v37 = sub nsw i64 %v34, %v35
  br label %b29

b29:                                              ; preds = %b27, %b20
  %v38 = phi i1 [ %p6, %b20 ], [ %v30, %b27 ]
  %v39 = add i64 %v1, %p2
  %v40 = sub i64 %p2, %v1
  br label %b22

b22:                                              ; preds = %b29, %b3
  %v41 = phi i64 [ %p2, %b3 ], [ 9223372036854775807, %b29 ]
  %v42 = phi i1 [ %p5, %b3 ], [ %v26, %b29 ]
  %v43 = sub i32 512, %p4
  br i1 %p5, label %b44, label %b46

b44:                                              ; preds = %b22
  %v47 = icmp sge i64 -4392496266573166686, %p2
  %v48 = select i1 %v47, i64 %v1, i64 %v41
  %v49 = sext i16 %v16 to i32
  %v50 = icmp ugt i128 %v17, %v17
  %v51 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g2, i64 0, i64 1), align 4
  %v52 = and i64 %v41, 31
  %v53 = getelementptr inbounds i1, ptr @g0, i64 %v52
  %v54 = load i1, ptr %v53, align 1
  br label %b46

b46:                                              ; preds = %b44, %b22
  %v55 = phi i1 [ %p6, %b22 ], [ %v50, %b44 ]
  %v56 = phi i64 [ %p2, %b22 ], [ %v41, %b44 ]
  %v57 = lshr i32 %p4, 1
  %v58 = srem i32 %v57, 100
  %v59 = call i64 @llvm.abs.i64(i64 %v56, i1 false)
  br i1 %v42, label %b60, label %b62

b60:                                              ; preds = %b46
  %v63 = or i32 %p0, %v58
  %v64 = or i32 %p4, 0
  %v65 = lshr i128 %p1, 2
  %v66 = lshr i128 %v17, 2
  %v67 = add nsw i128 %v65, %v66
  %v68 = sub nsw i128 %v65, %v66
  %v69 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 19), align 1
  br label %b62

b62:                                              ; preds = %b60, %b46
  %v70 = phi i1 [ %p6, %b46 ], [ %v55, %b60 ]
  %v71 = phi i1 [ %v55, %b46 ], [ %v69, %b60 ]
  %v72 = phi i128 [ %v18, %b46 ], [ %v18, %b60 ]
  ret i64 8558293914180464162
}

define i64 @f1() {
entry:
  %v73 = sub i1 false, true
  br i1 true, label %b74, label %b75

b74:                                              ; preds = %entry
  %v77 = zext i1 %v73 to i64
  %v78 = or i64 %v77, %v77
  br i1 %v73, label %b79, label %b80

b79:                                              ; preds = %b74
  %v82 = trunc i128 -1 to i32
  %v83 = and i64 %v78, 31
  %v84 = getelementptr inbounds i1, ptr @g0, i64 %v83
  store i1 %v73, ptr %v84, align 1
  %v85 = xor i32 -1, %v82
  %v86 = call i64 @llvm.fshr.i64(i64 %v77, i64 %v77, i64 %v78)
  %v87 = add i64 %v77, %v78
  br label %b81

b80:                                              ; preds = %b74
  %v88 = trunc i64 %v78 to i16
  %v89 = or i16 %v88, %v88
  %v90 = trunc i16 %v89 to i8
  %v91 = add i8 %v90, %v90
  br label %b81

b81:                                              ; preds = %b80, %b79
  %v92 = phi i64 [ 3, %b79 ], [ %v78, %b80 ]
  %v93 = phi i64 [ %v86, %b79 ], [ %v77, %b80 ]
  %v94 = phi i64 [ %v86, %b79 ], [ %v77, %b80 ]
  %v95 = and i64 %v78, 7
  %v96 = getelementptr inbounds i1, ptr @g3, i64 %v95
  store i1 %v73, ptr %v96, align 1
  %v97 = trunc i64 %v78 to i8
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v97, i64 28, i1 false)
  %v98 = trunc i64 %v94 to i32
  %v99 = icmp slt i32 %v98, %v98
  %v100 = zext i8 %v97 to i16
  %v101 = select i1 %v99, i16 %v100, i16 %v100
  br label %b76

b75:                                              ; preds = %entry
  %v102 = sext i1 %v73 to i128
  %v103 = icmp sgt i128 %v102, %v102
  %v104 = zext i1 %v73 to i64
  %v105 = and i64 %v104, 31
  %v106 = getelementptr inbounds i1, ptr @g0, i64 %v105
  store i1 %v103, ptr %v106, align 1
  %v107 = sext i1 %v73 to i32
  %v108 = call i32 @llvm.cttz.i32(i32 %v107, i1 false)
  %v109 = and i64 %v104, 7
  %v110 = getelementptr inbounds i1, ptr @g3, i64 %v109
  %v111 = load i1, ptr %v110, align 1
  %v112 = add i64 %v104, %v104
  br label %b76

b76:                                              ; preds = %b75, %b81
  %v113 = phi i32 [ %v98, %b81 ], [ %v107, %b75 ]
  %v114 = phi i64 [ %v94, %b81 ], [ %v104, %b75 ]
  %v115 = phi i16 [ %v100, %b81 ], [ -32768, %b75 ]
  %v116 = and i64 %v114, 7
  %v117 = getelementptr inbounds i1, ptr @g3, i64 %v116
  %v118 = load i1, ptr %v117, align 1
  %v119 = xor i64 %v114, -9223372036854775808
  %v120 = icmp ugt i32 302701810, %v113
  %v121 = select i1 %v120, i32 %v113, i32 %v113
  %v122 = lshr i32 %v113, 1
  %v123 = sdiv i32 %v122, 2097152
  %v124 = icmp sgt i16 %v115, %v115
  %v125 = icmp slt i1 %v118, %v118
  %v126 = zext i32 %v113 to i128
  %v127 = select i1 %v125, i128 %v126, i128 %v126
  %v128 = and i64 %v119, 7
  %v129 = getelementptr inbounds i32, ptr @g1, i64 %v128
  %v130 = load i32, ptr %v129, align 4
  %v131 = and i64 %v119, 3
  %v132 = getelementptr inbounds i32, ptr @g2, i64 %v131
  store i32 %v130, ptr %v132, align 4
  %v133 = and i64 %v114, 3
  %v134 = getelementptr inbounds i32, ptr @g2, i64 %v133
  %v135 = load i32, ptr %v134, align 4
  %v136 = sub i64 %v114, %v114
  %v137 = and i64 %v114, 63
  %v138 = ashr i64 %v136, %v137
  %v139 = and i64 %v136, 31
  %v140 = getelementptr inbounds i1, ptr @g0, i64 %v139
  store i1 %v125, ptr %v140, align 1
  %v141 = zext i1 %v73 to i8
  %v142 = and i8 %v141, 7
  %v143 = lshr i8 %v141, %v142
  %v144 = icmp ne i8 %v141, %v141
  %v145 = select i1 %v144, i64 %v119, i64 %v119
  %v146 = mul i1 %v118, %v124
  %v147 = lshr i64 %v145, 2
  %v148 = lshr i64 %v136, 2
  %v149 = add nuw nsw i64 %v147, %v148
  %v150 = sub nsw i64 %v147, %v148
  %v151 = add i64 %v145, %v138
  %v152 = sub i32 2, %v135
  %v153 = or i32 %v135, 1
  %v154 = lshr i32 %v135, 1
  %v155 = sdiv i32 %v154, %v153
  %v156 = add i1 %v124, %v124
  %v157 = and i64 %v136, 7
  %v158 = getelementptr inbounds i1, ptr @g3, i64 %v157
  %v159 = load i1, ptr %v158, align 1
  ret i64 %v150
}

; Function Attrs: noinline
define i128 @f2(i64 %p0) #0 {
entry:
  %v160 = trunc i64 %p0 to i8
  %v161 = call i8 @llvm.smax.i8(i8 -1, i8 %v160)
  %v162 = trunc i8 %v160 to i1
  br i1 %v162, label %b163, label %b164

b163:                                             ; preds = %entry
  %v166 = zext i8 %v161 to i32
  %v167 = add i32 %v166, %v166
  br label %b165

b164:                                             ; preds = %entry
  %v168 = add i64 %p0, %p0
  %v169 = trunc i64 %v168 to i32
  %v170 = add i32 %v169, %v169
  %v171 = and i64 %p0, 7
  %v172 = getelementptr inbounds i32, ptr @g1, i64 %v171
  store i32 -1, ptr %v172, align 4
  %v173 = zext i64 %v168 to i128
  %v174 = add i128 %v173, %v173
  br label %b165

b165:                                             ; preds = %b164, %b163
  %v175 = phi i32 [ %v166, %b163 ], [ -2147483648, %b164 ]
  %v176 = phi i32 [ %v167, %b163 ], [ %v170, %b164 ]
  %v177 = icmp sgt i32 %v176, %v175
  %v178 = and i64 %p0, 7
  %v179 = getelementptr inbounds i1, ptr @g3, i64 %v178
  %v180 = load i1, ptr %v179, align 1
  %v181 = sext i8 %v161 to i16
  %v182 = icmp eq i16 %v181, 32
  %v183 = sub i32 %v175, %v175
  %v184 = call i64 @f1()
  %v185 = or i8 -128, 1
  %v186 = lshr i8 %v160, 1
  %v187 = srem i8 %v186, %v185
  %v188 = sub i32 %v175, %v175
  %v189 = call i64 @f1()
  %v190 = lshr i8 %v187, 2
  %v191 = lshr i8 %v161, 2
  %v192 = add nuw nsw i8 %v190, %v191
  %v193 = sub nsw i8 %v190, %v191
  store i32 %v183, ptr getelementptr inbounds ([4 x i32], ptr @g2, i64 0, i64 1), align 4
  %v194 = call i64 @llvm.ctlz.i64(i64 %v184, i1 false)
  %v195 = sext i32 %v175 to i128
  %v196 = call i64 @f0(i32 %v175, i128 %v195, i64 %v184, i32 %v183, i32 %v188, i1 %v177, i1 %v177)
  %v197 = and i64 %v196, 63
  %v198 = ashr i64 %v194, %v197
  %v199 = and i32 %v188, 31
  %v200 = lshr i32 %v175, %v199
  %v201 = load i32, ptr @g2, align 4
  %v202 = add i64 %v194, -9223372036854775808
  %v203 = add i1 false, %v177
  %v204 = and i8 %v193, 15
  switch i8 %v204, label %b206 [
    i8 8, label %b207
    i8 14, label %b208
    i8 3, label %b209
  ]

b207:                                             ; preds = %b165
  %v210 = icmp slt i64 %v194, 9223372036854775807
  %v211 = select i1 %v210, i64 -1, i64 %v194
  %v212 = add i64 %v198, 190263242854062170
  %v213 = or i64 %v202, %v202
  br label %b205

b208:                                             ; preds = %b165
  %v214 = sub i64 %v196, %v202
  %v215 = and i32 %v188, 31
  %v216 = lshr i32 -1, %v215
  %v217 = add i8 %v192, %v192
  br label %b205

b209:                                             ; preds = %b165
  %v218 = icmp sge i16 %v181, %v181
  %v219 = select i1 %v218, i16 %v181, i16 1024
  br label %b205

b206:                                             ; preds = %b165
  %v220 = add i8 %v161, %v160
  %v221 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 7), align 4
  %v222 = or i1 %v182, %v203
  br label %b205

b205:                                             ; preds = %b206, %b209, %b208, %b207
  %v223 = phi i64 [ %v211, %b207 ], [ %v214, %b208 ], [ %v198, %b209 ], [ %v198, %b206 ]
  %v224 = phi i64 [ %v212, %b207 ], [ 2, %b208 ], [ %v196, %b209 ], [ %v196, %b206 ]
  %v225 = phi i1 [ %v182, %b207 ], [ %v180, %b208 ], [ %v218, %b209 ], [ true, %b206 ]
  %v226 = add i128 %v195, %v195
  %v227 = icmp eq i64 %v194, %v198
  store i32 %v201, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 3), align 4
  %v228 = or i64 %v198, %v198
  %v229 = sub i16 %v181, %v181
  br i1 %v227, label %b230, label %b231

b230:                                             ; preds = %b205
  br i1 %v225, label %b233, label %b234

b233:                                             ; preds = %b230
  %v238 = and i16 %v229, 7
  %v239 = or i16 %v238, 1
  %v240 = mul i16 %v239, 2
  br label %b236

b236:                                             ; preds = %b236, %b233
  %i241 = phi i16 [ 0, %b233 ], [ %v246, %b236 ]
  %c242 = phi i32 [ %v176, %b233 ], [ %v201, %b236 ]
  %c243 = phi i64 [ %v198, %b233 ], [ -9223372036854775808, %b236 ]
  %c244 = phi i32 [ 131072, %b233 ], [ %v188, %b236 ]
  %v245 = call i64 @f0(i32 %c242, i128 %v195, i64 %v223, i32 %v200, i32 %c242, i1 %v182, i1 false)
  %v246 = add i16 %i241, 2
  %v247 = icmp ne i16 %v246, %v240
  br i1 %v247, label %b236, label %b237

b237:                                             ; preds = %b236
  %v248 = phi i16 [ %v229, %b236 ]
  %v249 = mul i32 %v183, %v176
  %v250 = and i64 0, 7
  %v251 = getelementptr inbounds i1, ptr @g3, i64 %v250
  store i1 %v227, ptr %v251, align 1
  br label %b235

b234:                                             ; preds = %b230
  %v252 = udiv i64 %v224, 101192055651430401
  %v253 = icmp uge i64 %v252, %v252
  %v254 = mul i64 %v224, %v224
  br label %b235

b235:                                             ; preds = %b234, %b237
  %v255 = phi i16 [ 2084, %b237 ], [ %v229, %b234 ]
  %v256 = phi i16 [ %v181, %b237 ], [ %v229, %b234 ]
  br label %b232

b231:                                             ; preds = %b205
  %v257 = call i64 @f0(i32 %v200, i128 %v226, i64 %v224, i32 %v183, i32 %v200, i1 %v182, i1 %v225)
  %v258 = mul i32 %v183, %v183
  %v259 = and i64 9223372036854775807, 3
  %v260 = getelementptr inbounds i32, ptr @g2, i64 %v259
  %v261 = load i32, ptr %v260, align 4
  br label %b232

b232:                                             ; preds = %b231, %b235
  %v262 = phi i16 [ %v255, %b235 ], [ 4096, %b231 ]
  %v263 = phi i16 [ %v229, %b235 ], [ %v181, %b231 ]
  %v264 = add i64 %v223, %v198
  %v265 = mul i64 %v264, %v194
  %v266 = call i64 @llvm.bitreverse.i64(i64 %v265)
  %v267 = and i32 %v176, 31
  %v268 = lshr i32 %v200, %v267
  %v269 = call i64 @f0(i32 1806499214, i128 %v226, i64 %v202, i32 %v201, i32 %v175, i1 %v182, i1 %v227)
  %v270 = call i64 @llvm.umax.i64(i64 %v265, i64 %v265)
  %v271 = and i64 2, 3
  %v272 = getelementptr inbounds i32, ptr @g2, i64 %v271
  store i32 %v175, ptr %v272, align 4
  store i1 false, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 9), align 1
  %v273 = lshr i64 %v198, 2
  %v274 = lshr i64 %v270, 2
  %v275 = add nuw nsw i64 %v273, %v274
  %v276 = sub nsw i64 %v273, %v274
  %v277 = sub i32 16384, %v188
  %v278 = icmp uge i16 %v181, %v229
  %v279 = select i1 %v278, i128 %v195, i128 %v226
  %v280 = icmp ult i64 %v270, %v270
  %v281 = and i64 %v224, 3
  %v282 = getelementptr inbounds i32, ptr @g2, i64 %v281
  store i32 %v176, ptr %v282, align 4
  %v283 = and i64 %v275, 31
  %v284 = getelementptr inbounds i1, ptr @g0, i64 %v283
  %v285 = load i1, ptr %v284, align 1
  %v286 = call i8 @llvm.cttz.i8(i8 %v161, i1 false)
  %v287 = and i64 %v270, 7
  %v288 = getelementptr inbounds i32, ptr @g1, i64 %v287
  store i32 %v201, ptr %v288, align 4
  %v289 = icmp ugt i1 %v162, %v278
  %v290 = or i32 2113161026, %v188
  %v291 = add i128 %v226, -1
  %v292 = icmp slt i64 5246952225654557926, %v275
  %v293 = select i1 %v292, i64 %v266, i64 %v202
  %v294 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 7), align 1
  %v295 = mul i32 %v268, %v290
  %v296 = and i64 %v184, 7
  %v297 = getelementptr inbounds i1, ptr @g3, i64 %v296
  store i1 %v162, ptr %v297, align 1
  %v298 = and i32 -1932317109, %v290
  %v299 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g2, i64 0, i64 3), align 4
  %v300 = sub i1 %v227, %v294
  %v301 = icmp sge i128 %v195, %v226
  %v302 = mul i64 %v196, %v189
  %v303 = call i64 @llvm.abs.i64(i64 %v189, i1 false)
  %v304 = call i64 @f1()
  %v305 = and i64 144115188075855872, 31
  %v306 = getelementptr inbounds i1, ptr @g0, i64 %v305
  %v307 = load i1, ptr %v306, align 1
  %v308 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g2, i64 0, i64 2), align 4
  %v309 = and i64 %v198, 7
  %v310 = getelementptr inbounds i32, ptr @g1, i64 %v309
  %v311 = load i32, ptr %v310, align 4
  %v312 = or i64 %v189, %v303
  %v313 = call i32 @llvm.abs.i32(i32 %v298, i1 false)
  %v314 = icmp slt i32 %v299, %v313
  %v315 = call i64 @f1()
  %v316 = icmp sge i16 %v181, %v229
  %v317 = select i1 %v316, i16 %v262, i16 %v181
  %v318 = call i128 @llvm.ctlz.i128(i128 %v279, i1 false)
  %v319 = icmp sgt i32 %v311, %v308
  %v320 = select i1 %v319, i32 %v298, i32 %v298
  %v321 = icmp ne i64 %v304, %v315
  %v322 = select i1 %v321, i8 %v193, i8 %v286
  br i1 %v321, label %b323, label %b324

b323:                                             ; preds = %b232
  %v326 = icmp sge i128 %v195, %v226
  %v327 = mul i32 %v295, %v313
  %v328 = xor i1 %v326, %v319
  br i1 %v314, label %b329, label %b330

b329:                                             ; preds = %b323
  %v332 = and i64 %v304, 3
  %v333 = getelementptr inbounds i32, ptr @g2, i64 %v332
  store i32 %v311, ptr %v333, align 4
  %v334 = sub i64 %p0, 1
  %v335 = icmp sle i16 %v317, %v263
  %v336 = xor i128 %v279, %v226
  br label %b331

b330:                                             ; preds = %b323
  br i1 false, label %b337, label %b338

b337:                                             ; preds = %b330
  %v340 = and i64 %v228, 7
  %v341 = getelementptr inbounds i1, ptr @g3, i64 %v340
  store i1 %v225, ptr %v341, align 1
  br label %b339

b338:                                             ; preds = %b330
  br label %b339

b339:                                             ; preds = %b338, %b337
  %v342 = phi i32 [ %v313, %b337 ], [ %v320, %b338 ]
  %v343 = phi i32 [ %v327, %b337 ], [ %v313, %b338 ]
  %v344 = phi i32 [ %v320, %b337 ], [ %v313, %b338 ]
  br label %b331

b331:                                             ; preds = %b339, %b329
  %v345 = phi i1 [ true, %b329 ], [ false, %b339 ]
  br label %b325

b324:                                             ; preds = %b232
  br label %b325

b325:                                             ; preds = %b324, %b331
  %v346 = phi i32 [ %v320, %b331 ], [ %v320, %b324 ]
  %v347 = phi i1 [ %v326, %b331 ], [ %v321, %b324 ]
  %v348 = phi i1 [ %v328, %b331 ], [ false, %b324 ]
  ret i128 %v291
}

; Function Attrs: noinline
define i64 @f3(i32 %p0, i64 %p1) #0 {
entry:
  %v349 = and i64 %p1, 7
  %v350 = getelementptr inbounds i1, ptr @g3, i64 %v349
  %v351 = trunc i32 %p0 to i1
  store i1 %v351, ptr %v350, align 1
  %v352 = icmp ne i64 %p1, 562949953421312
  %v353 = sub i32 %p0, %p0
  %v354 = call i32 @llvm.abs.i32(i32 %p0, i1 false)
  br i1 %v351, label %b355, label %b356

b355:                                             ; preds = %entry
  %v358 = and i64 %p1, 7
  %v359 = getelementptr inbounds i32, ptr @g1, i64 %v358
  %v360 = load i32, ptr %v359, align 4
  br label %b357

b356:                                             ; preds = %entry
  %v361 = sext i8 -1 to i128
  br label %b357

b357:                                             ; preds = %b356, %b355
  %v362 = phi i32 [ %v360, %b355 ], [ %p0, %b356 ]
  %v363 = phi i32 [ %v353, %b355 ], [ %v353, %b356 ]
  %v364 = and i64 %p1, 7
  %v365 = getelementptr inbounds i32, ptr @g1, i64 %v364
  %v366 = load i32, ptr %v365, align 4
  br i1 %v352, label %b367, label %b368

b367:                                             ; preds = %b357
  %v370 = add i32 %v362, %v363
  %v371 = call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %p1, i64 %p1)
  %v372 = extractvalue { i64, i1 } %v371, 0
  %v373 = extractvalue { i64, i1 } %v371, 1
  %v374 = sext i64 %v372 to i128
  %v375 = icmp ne i128 7453448683563069103, %v374
  %v376 = select i1 %v375, i128 %v374, i128 %v374
  br label %b369

b368:                                             ; preds = %b357
  %v377 = add i32 %v366, %v363
  %v378 = trunc i32 %p0 to i16
  %v379 = lshr i16 %v378, 2
  %v380 = lshr i16 %v378, 2
  %v381 = add nuw i16 %v379, %v380
  %v382 = sub nsw i16 %v379, %v380
  br label %b369

b369:                                             ; preds = %b368, %b367
  %v383 = phi i128 [ %v376, %b367 ], [ 0, %b368 ]
  %v384 = phi i64 [ %v372, %b367 ], [ %p1, %b368 ]
  %v385 = phi i128 [ 256, %b367 ], [ -9223372036854775808, %b368 ]
  %v386 = xor i1 %v352, %v352
  %v387 = sub i128 %v383, %v385
  %v388 = sext i1 %v386 to i8
  %v389 = sub i8 %v388, %v388
  %v390 = and i64 %p1, 3
  %v391 = getelementptr inbounds i32, ptr @g2, i64 %v390
  %v392 = load i32, ptr %v391, align 4
  %v393 = lshr i8 %v389, 2
  %v394 = lshr i8 %v388, 2
  %v395 = add nuw i8 %v393, %v394
  %v396 = sub nsw i8 %v393, %v394
  %v397 = sub i32 %v366, %v362
  %v398 = and i64 %v384, 7
  %v399 = getelementptr inbounds i32, ptr @g1, i64 %v398
  %v400 = load i32, ptr %v399, align 4
  %v401 = add i64 %p1, %p1
  %v402 = add i64 %p1, -1
  %v403 = lshr i64 %v401, 2
  %v404 = lshr i64 %p1, 2
  %v405 = add nuw nsw i64 %v403, %v404
  %v406 = sub nsw i64 %v403, %v404
  %v407 = icmp ule i128 %v387, %v383
  %v408 = select i1 %v407, i64 %p1, i64 %v405
  %v409 = trunc i32 %v353 to i1
  %v410 = udiv i32 %v353, 1232443015
  %v411 = icmp sgt i1 %v386, %v352
  %v412 = select i1 %v411, i8 %v395, i8 %v388
  br label %b413

b413:                                             ; preds = %b413, %b369
  %i415 = phi i32 [ 0, %b369 ], [ %v423, %b413 ]
  %c416 = phi i64 [ 9223372036854775807, %b369 ], [ %v406, %b413 ]
  %c417 = phi i64 [ %p1, %b369 ], [ %v420, %b413 ]
  %c418 = phi i64 [ %v405, %b369 ], [ %v419, %b413 ]
  %v419 = add i64 %c416, %c417
  %v420 = sub i64 %c418, %c417
  %v421 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 6), align 4
  %v422 = icmp sge i32 %i415, %v400
  %v423 = add i32 %i415, 2
  %v424 = icmp ne i32 %v423, 60
  br i1 %v424, label %b413, label %b414

b414:                                             ; preds = %b413
  %v425 = phi i64 [ %v419, %b413 ]
  %v426 = phi i64 [ %c418, %b413 ]
  %v427 = phi i64 [ %v420, %b413 ]
  ret i64 %v408
}

; Function Attrs: alwaysinline
define i128 @f4(i64 %p0, i8 %p1, i32 %p2, i32 %p3, i64 %p4) #1 {
entry:
  %v428 = sext i64 %p4 to i128
  %v429 = trunc i32 %p2 to i1
  %v430 = call i64 @f0(i32 %p2, i128 %v428, i64 %p0, i32 %p2, i32 16384, i1 %v429, i1 %v429)
  %v431 = call i32 @llvm.abs.i32(i32 %p2, i1 false)
  %v432 = call i128 @llvm.bitreverse.i128(i128 %v428)
  %v433 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 2), align 4
  br i1 %v429, label %b434, label %b436

b434:                                             ; preds = %entry
  %v437 = trunc i32 %v433 to i16
  %v438 = or i16 %v437, %v437
  %v439 = and i64 %p4, 7
  %v440 = getelementptr inbounds i32, ptr @g1, i64 %v439
  store i32 %p3, ptr %v440, align 4
  %v441 = mul i32 %v433, %v433
  br label %b436

b436:                                             ; preds = %b434, %entry
  %v442 = phi i16 [ -32768, %entry ], [ %v438, %b434 ]
  %v443 = phi i16 [ 32, %entry ], [ %v437, %b434 ]
  switch i64 %p0, label %b445 [
    i64 9, label %b446
    i64 7, label %b446
    i64 10, label %b446
    i64 8, label %b446
    i64 6, label %b446
    i64 14, label %b446
    i64 3, label %b446
  ]

b446:                                             ; preds = %b436, %b436, %b436, %b436, %b436, %b436, %b436
  %v447 = icmp sge i32 %v431, %p2
  %v448 = select i1 %v447, i32 %p2, i32 %v431
  %v449 = call i128 @f2(i64 %v430)
  %v450 = and i64 %p4, 3
  %v451 = getelementptr inbounds i32, ptr @g2, i64 %v450
  %v452 = load i32, ptr %v451, align 4
  br label %b444

b445:                                             ; preds = %b436
  %v453 = sub i64 %v430, %p0
  br label %b444

b444:                                             ; preds = %b445, %b446
  %v454 = phi i1 [ %v447, %b446 ], [ %v429, %b445 ]
  %v455 = phi i1 [ %v429, %b446 ], [ %v429, %b445 ]
  br i1 false, label %b456, label %b458

b456:                                             ; preds = %b444
  %v459 = or i128 %v432, 1
  %v460 = lshr i128 9223372036854775807, 1
  %v461 = srem i128 %v460, %v459
  br label %b458

b458:                                             ; preds = %b456, %b444
  %v462 = phi i128 [ %v432, %b444 ], [ %v428, %b456 ]
  %v463 = phi i128 [ %v428, %b444 ], [ %v461, %b456 ]
  %v464 = or i64 %p4, 1
  %v465 = lshr i64 %p0, 1
  %v466 = srem i64 %v465, %v464
  %v467 = and i64 %p4, %p0
  %v468 = and i64 %v466, 31
  %v469 = getelementptr inbounds i1, ptr @g0, i64 %v468
  store i1 %v455, ptr %v469, align 1
  %v470 = mul i1 %v455, false
  %v471 = or i64 %p4, 1
  %v472 = urem i64 %v466, %v471
  %v473 = call i32 @llvm.ctpop.i32(i32 %p3)
  %v474 = call i64 @llvm.bswap.i64(i64 %v430)
  %v475 = icmp ult i64 %p4, %v430
  %v476 = select i1 %v475, i32 %v433, i32 %v473
  call void @llvm.memset.p0.i64(ptr @g1, i8 %p1, i64 32, i1 false)
  %v477 = lshr i64 %v472, 2
  %v478 = lshr i64 9223372036854775807, 2
  %v479 = add nuw nsw i64 %v477, %v478
  %v480 = sub nsw i64 %v477, %v478
  br i1 %v455, label %b481, label %b482

b481:                                             ; preds = %b458
  %v484 = or i64 %v474, 1
  %v485 = lshr i64 %v480, 1
  %v486 = sdiv i64 %v485, %v484
  %v487 = mul i128 %v463, %v462
  %v488 = and i64 %v486, 63
  %v489 = ashr i64 %v480, %v488
  br label %b483

b482:                                             ; preds = %b458
  br label %b490

b490:                                             ; preds = %b490, %b482
  %i492 = phi i32 [ 0, %b482 ], [ %v508, %b490 ]
  %c493 = phi i64 [ %v472, %b482 ], [ %v503, %b490 ]
  %c494 = phi i64 [ %v472, %b482 ], [ %p0, %b490 ]
  %c495 = phi i32 [ 1, %b482 ], [ %c495, %b490 ]
  %v496 = and i64 %c494, 7
  %v497 = getelementptr inbounds i1, ptr @g3, i64 %v496
  %v498 = load i1, ptr %v497, align 1
  %v499 = call { i1, i1 } @llvm.umul.with.overflow.i1(i1 %v475, i1 %v475)
  %v500 = extractvalue { i1, i1 } %v499, 0
  %v501 = extractvalue { i1, i1 } %v499, 1
  %v502 = sub i32 %p2, %p3
  %v503 = call i64 @llvm.abs.i64(i64 %v479, i1 false)
  %v504 = and i64 %c494, 63
  %v505 = ashr i64 %c494, %v504
  %v506 = call i32 @llvm.fshr.i32(i32 536870912, i32 536870912, i32 %i492)
  %v507 = icmp uge i32 32, %i492
  %v508 = add i32 %i492, 1
  %v509 = icmp ult i32 %v508, 27
  br i1 %v509, label %b490, label %b491

b491:                                             ; preds = %b490
  %v510 = phi i1 [ %v507, %b490 ]
  %v511 = and i64 %v480, 3
  %v512 = getelementptr inbounds i32, ptr @g2, i64 %v511
  %v513 = load i32, ptr %v512, align 4
  br label %b483

b483:                                             ; preds = %b491, %b481
  %v514 = phi i64 [ %v489, %b481 ], [ %v479, %b491 ]
  %v515 = add i8 %p1, %p1
  %v516 = call i32 @llvm.bswap.i32(i32 %v473)
  %v517 = and i32 %p2, 31
  %v518 = shl i32 %v433, %v517
  %v519 = lshr i64 %v474, 2
  %v520 = lshr i64 %v514, 2
  %v521 = add nsw i64 %v519, %v520
  %v522 = sub nsw i64 %v519, %v520
  switch i64 %v480, label %b524 [
    i64 2, label %b525
    i64 7, label %b526
    i64 13, label %b525
  ]

b525:                                             ; preds = %b483, %b483
  %v527 = icmp ugt i32 %v473, %v518
  %v528 = select i1 %v527, i32 %v473, i32 %v518
  %v529 = trunc i64 %v430 to i32
  %v530 = and i64 %v514, 63
  %v531 = shl i64 %v514, %v530
  br label %b523

b526:                                             ; preds = %b483
  %v532 = icmp sle i8 %p1, %p1
  %v533 = select i1 %v532, i64 %v522, i64 %v514
  %v534 = and i32 %v518, %v518
  %v535 = sub i128 %v463, %v463
  br label %b523

b524:                                             ; preds = %b483
  %v536 = xor i64 %v521, 3226773544996209720
  %v537 = sext i16 %v442 to i128
  %v538 = and i64 3, 7
  %v539 = getelementptr inbounds i32, ptr @g1, i64 %v538
  %v540 = load i32, ptr %v539, align 4
  br label %b523

b523:                                             ; preds = %b524, %b526, %b525
  %v541 = phi i32 [ %v528, %b525 ], [ %v518, %b526 ], [ %v516, %b524 ]
  %v542 = phi i32 [ 8388608, %b525 ], [ %v516, %b526 ], [ %v540, %b524 ]
  %v543 = call i128 @llvm.cttz.i128(i128 %v428, i1 false)
  %v544 = and i8 %v515, 7
  %v545 = shl i8 %v515, %v544
  %v546 = and i64 %v521, 7
  %v547 = getelementptr inbounds i32, ptr @g1, i64 %v546
  %v548 = load i32, ptr %v547, align 4
  store i1 true, ptr @g0, align 1
  %v549 = call i32 @llvm.umin.i32(i32 %v542, i32 %v431)
  %v550 = and i16 -32768, 15
  %v551 = ashr i16 %v442, %v550
  %v554 = and i32 %v542, 7
  %v555 = or i32 %v554, 1
  %v556 = mul i32 %v555, 3
  br label %b552

b552:                                             ; preds = %b573, %b523
  %i557 = phi i32 [ 0, %b523 ], [ %v580, %b573 ]
  %c558 = phi i32 [ %p2, %b523 ], [ 2147483647, %b573 ]
  %c559 = phi i32 [ %v549, %b523 ], [ %v579, %b573 ]
  %c560 = phi i8 [ %v545, %b523 ], [ %v545, %b573 ]
  %c561 = phi i32 [ 4096, %b523 ], [ %c561, %b573 ]
  %v562 = and i64 %v522, 31
  %v563 = getelementptr inbounds i1, ptr @g0, i64 %v562
  %v564 = load i1, ptr %v563, align 1
  %v565 = xor i64 %v474, %v430
  %v566 = and i64 %v522, 7
  %v567 = getelementptr inbounds i32, ptr @g1, i64 %v566
  %v568 = load i32, ptr %v567, align 4
  %v569 = add i64 %v522, %p4
  %v570 = add i32 %c558, %i557
  br i1 %v475, label %b571, label %b572

b571:                                             ; preds = %b552
  %v574 = icmp sgt i32 %c559, %v568
  %v575 = select i1 %v574, i32 637857616, i32 %v518
  %v576 = call i32 @llvm.smax.i32(i32 %v433, i32 268435456)
  %v577 = call i64 @f1()
  br label %b573

b572:                                             ; preds = %b552
  %v578 = mul i64 %v569, %v430
  br label %b573

b573:                                             ; preds = %b572, %b571
  %v579 = phi i32 [ %v575, %b571 ], [ 2147483647, %b572 ]
  %v580 = add i32 %i557, 3
  %v581 = icmp ult i32 %v580, %v556
  br i1 %v581, label %b552, label %b553

b553:                                             ; preds = %b573
  %v582 = phi i64 [ %v565, %b573 ]
  ret i128 %v543
}

define i16 @f5(i64 %p0, i8 %p1, i32 %p2, i8 %p3, i32 %p4) {
entry:
  %v583 = trunc i8 %p1 to i1
  br i1 %v583, label %b584, label %b585

b584:                                             ; preds = %entry
  %v587 = lshr i8 %p1, 2
  %v588 = lshr i8 -128, 2
  %v589 = add nuw nsw i8 %v587, %v588
  %v590 = sub nsw i8 %v587, %v588
  %v591 = icmp eq i1 %v583, %v583
  %v592 = select i1 %v591, i8 %v590, i8 %p1
  %v593 = and i64 9223372036854775807, 3
  %v594 = getelementptr inbounds i32, ptr @g2, i64 %v593
  %v595 = load i32, ptr %v594, align 4
  br label %b586

b585:                                             ; preds = %entry
  %v596 = call i32 @llvm.ssub.sat.i32(i32 %p4, i32 %p4)
  %v597 = lshr i64 -1, 2
  %v598 = lshr i64 %p0, 2
  %v599 = add nsw i64 %v597, %v598
  %v600 = sub nsw i64 %v597, %v598
  %v601 = icmp sle i32 %p4, %p2
  %v602 = select i1 %v601, i32 -1732763774, i32 %p2
  br label %b586

b586:                                             ; preds = %b585, %b584
  %v603 = phi i1 [ %v583, %b584 ], [ %v601, %b585 ]
  br i1 %v583, label %b604, label %b605

b604:                                             ; preds = %b586
  %v607 = and i64 %p0, 31
  %v608 = getelementptr inbounds i1, ptr @g0, i64 %v607
  store i1 %v583, ptr %v608, align 1
  br label %b606

b605:                                             ; preds = %b586
  %v609 = icmp ule i1 %v583, %v603
  %v610 = and i64 %p0, 7
  %v611 = getelementptr inbounds i32, ptr @g1, i64 %v610
  store i32 %p2, ptr %v611, align 4
  br i1 %v583, label %b612, label %b613

b612:                                             ; preds = %b605
  %v615 = mul i64 %p0, %p0
  br label %b614

b613:                                             ; preds = %b605
  br i1 %v583, label %b616, label %b618

b616:                                             ; preds = %b613
  %v619 = icmp eq i8 %p3, %p1
  %v620 = xor i32 %p2, %p4
  br label %b618

b618:                                             ; preds = %b616, %b613
  %v621 = phi i32 [ %p4, %b613 ], [ %p4, %b616 ]
  %v622 = and i64 %p0, 7
  %v623 = getelementptr inbounds i1, ptr @g3, i64 %v622
  %v624 = load i1, ptr %v623, align 1
  %v625 = sub i32 %v621, %p2
  %v626 = call i1 @llvm.fshl.i1(i1 true, i1 %v603, i1 %v583)
  br label %b614

b614:                                             ; preds = %b618, %b612
  %v627 = phi i64 [ %v615, %b612 ], [ -1, %b618 ]
  %v628 = phi i64 [ %v615, %b612 ], [ %p0, %b618 ]
  %v629 = mul i64 %p0, %p0
  br label %b606

b606:                                             ; preds = %b614, %b604
  %v630 = phi i64 [ %p0, %b604 ], [ %v629, %b614 ]
  %v631 = phi i1 [ %v583, %b604 ], [ %v609, %b614 ]
  %v632 = add i32 %p2, %p4
  %v633 = and i32 %p4, 31
  %v634 = ashr i32 16384, %v633
  %v635 = and i64 3, 7
  %v636 = getelementptr inbounds i32, ptr @g1, i64 %v635
  store i32 64, ptr %v636, align 4
  %v637 = icmp ugt i1 %v631, %v583
  br i1 %v583, label %b638, label %b639

b638:                                             ; preds = %b606
  %v641 = and i64 65536, 7
  %v642 = getelementptr inbounds i32, ptr @g1, i64 %v641
  %v643 = load i32, ptr %v642, align 4
  br label %b640

b639:                                             ; preds = %b606
  %v644 = add i64 %v630, %p0
  %v645 = or i64 -9223372036854775808, %p0
  %v646 = sext i1 %v583 to i128
  %v647 = trunc i128 %v646 to i32
  br label %b640

b640:                                             ; preds = %b639, %b638
  %v648 = phi i32 [ %v643, %b638 ], [ %v647, %b639 ]
  %v649 = phi i32 [ -2147483648, %b638 ], [ %v647, %b639 ]
  %v650 = phi i32 [ %v632, %b638 ], [ %v634, %b639 ]
  %v651 = trunc i64 %v630 to i16
  ret i16 %v651
}

define i32 @main() {
entry:
  %v652 = call i64 @f0(i32 0, i128 -9223372036854775808, i64 274877906944, i32 8388608, i32 -2147483648, i1 true, i1 true)
  %v653 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v654 = mul i64 %v653, 6364136223846793005
  %v655 = xor i64 %v654, %v652
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v655)
  %v656 = call i64 @f1()
  %v657 = call i64 @llvm.fshl.i64(i64 %v655, i64 %v655, i64 7)
  %v658 = mul i64 %v657, 6364136223846793005
  %v659 = xor i64 %v658, %v656
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v659)
  %v660 = call i128 @f2(i64 -9223372036854775808)
  %v661 = lshr i128 %v660, 64
  %v662 = trunc i128 %v661 to i64
  %v663 = trunc i128 %v660 to i64
  %v664 = xor i64 %v662, %v663
  %v665 = call i64 @llvm.fshl.i64(i64 %v659, i64 %v659, i64 7)
  %v666 = mul i64 %v665, 6364136223846793005
  %v667 = xor i64 %v666, %v664
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v667)
  %v668 = call i128 @f2(i64 -1542621917396628530)
  %v669 = lshr i128 %v668, 64
  %v670 = trunc i128 %v669 to i64
  %v671 = trunc i128 %v668 to i64
  %v672 = xor i64 %v670, %v671
  %v673 = call i64 @llvm.fshl.i64(i64 %v667, i64 %v667, i64 7)
  %v674 = mul i64 %v673, 6364136223846793005
  %v675 = xor i64 %v674, %v672
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v675)
  %v676 = call i64 @f3(i32 0, i64 9223372036854775807)
  %v677 = call i64 @llvm.fshl.i64(i64 %v675, i64 %v675, i64 7)
  %v678 = mul i64 %v677, 6364136223846793005
  %v679 = xor i64 %v678, %v676
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v679)
  %v680 = call i128 @f4(i64 -9223372036854775808, i8 2, i32 2147483647, i32 -2147483648, i64 3)
  %v681 = lshr i128 %v680, 64
  %v682 = trunc i128 %v681 to i64
  %v683 = trunc i128 %v680 to i64
  %v684 = xor i64 %v682, %v683
  %v685 = call i64 @llvm.fshl.i64(i64 %v679, i64 %v679, i64 7)
  %v686 = mul i64 %v685, 6364136223846793005
  %v687 = xor i64 %v686, %v684
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v687)
  %v688 = call i16 @f5(i64 9223372036854775807, i8 41, i32 2147483647, i8 -128, i32 64)
  %v689 = zext i16 %v688 to i64
  %v690 = call i64 @llvm.fshl.i64(i64 %v687, i64 %v687, i64 7)
  %v691 = mul i64 %v690, 6364136223846793005
  %v692 = xor i64 %v691, %v689
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v692)
  %v693 = call i16 @f5(i64 9223372036854775807, i8 3, i32 -1, i8 1, i32 -1)
  %v694 = zext i16 %v693 to i64
  %v695 = call i64 @llvm.fshl.i64(i64 %v692, i64 %v692, i64 7)
  %v696 = mul i64 %v695, 6364136223846793005
  %v697 = xor i64 %v696, %v694
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v697)
  %v698 = load i1, ptr @g0, align 1
  %v699 = sext i1 %v698 to i64
  %v700 = call i64 @llvm.fshl.i64(i64 %v697, i64 %v697, i64 7)
  %v701 = mul i64 %v700, 6364136223846793005
  %v702 = xor i64 %v701, %v699
  %v703 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 1), align 1
  %v704 = sext i1 %v703 to i64
  %v705 = call i64 @llvm.fshl.i64(i64 %v702, i64 %v702, i64 7)
  %v706 = mul i64 %v705, 6364136223846793005
  %v707 = xor i64 %v706, %v704
  %v708 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 2), align 1
  %v709 = sext i1 %v708 to i64
  %v710 = call i64 @llvm.fshl.i64(i64 %v707, i64 %v707, i64 7)
  %v711 = mul i64 %v710, 6364136223846793005
  %v712 = xor i64 %v711, %v709
  %v713 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 3), align 1
  %v714 = sext i1 %v713 to i64
  %v715 = call i64 @llvm.fshl.i64(i64 %v712, i64 %v712, i64 7)
  %v716 = mul i64 %v715, 6364136223846793005
  %v717 = xor i64 %v716, %v714
  %v718 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 4), align 1
  %v719 = sext i1 %v718 to i64
  %v720 = call i64 @llvm.fshl.i64(i64 %v717, i64 %v717, i64 7)
  %v721 = mul i64 %v720, 6364136223846793005
  %v722 = xor i64 %v721, %v719
  %v723 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 5), align 1
  %v724 = sext i1 %v723 to i64
  %v725 = call i64 @llvm.fshl.i64(i64 %v722, i64 %v722, i64 7)
  %v726 = mul i64 %v725, 6364136223846793005
  %v727 = xor i64 %v726, %v724
  %v728 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 6), align 1
  %v729 = sext i1 %v728 to i64
  %v730 = call i64 @llvm.fshl.i64(i64 %v727, i64 %v727, i64 7)
  %v731 = mul i64 %v730, 6364136223846793005
  %v732 = xor i64 %v731, %v729
  %v733 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 7), align 1
  %v734 = sext i1 %v733 to i64
  %v735 = call i64 @llvm.fshl.i64(i64 %v732, i64 %v732, i64 7)
  %v736 = mul i64 %v735, 6364136223846793005
  %v737 = xor i64 %v736, %v734
  %v738 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 8), align 1
  %v739 = sext i1 %v738 to i64
  %v740 = call i64 @llvm.fshl.i64(i64 %v737, i64 %v737, i64 7)
  %v741 = mul i64 %v740, 6364136223846793005
  %v742 = xor i64 %v741, %v739
  %v743 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 9), align 1
  %v744 = sext i1 %v743 to i64
  %v745 = call i64 @llvm.fshl.i64(i64 %v742, i64 %v742, i64 7)
  %v746 = mul i64 %v745, 6364136223846793005
  %v747 = xor i64 %v746, %v744
  %v748 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 10), align 1
  %v749 = sext i1 %v748 to i64
  %v750 = call i64 @llvm.fshl.i64(i64 %v747, i64 %v747, i64 7)
  %v751 = mul i64 %v750, 6364136223846793005
  %v752 = xor i64 %v751, %v749
  %v753 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 11), align 1
  %v754 = sext i1 %v753 to i64
  %v755 = call i64 @llvm.fshl.i64(i64 %v752, i64 %v752, i64 7)
  %v756 = mul i64 %v755, 6364136223846793005
  %v757 = xor i64 %v756, %v754
  %v758 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 12), align 1
  %v759 = sext i1 %v758 to i64
  %v760 = call i64 @llvm.fshl.i64(i64 %v757, i64 %v757, i64 7)
  %v761 = mul i64 %v760, 6364136223846793005
  %v762 = xor i64 %v761, %v759
  %v763 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 13), align 1
  %v764 = sext i1 %v763 to i64
  %v765 = call i64 @llvm.fshl.i64(i64 %v762, i64 %v762, i64 7)
  %v766 = mul i64 %v765, 6364136223846793005
  %v767 = xor i64 %v766, %v764
  %v768 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 14), align 1
  %v769 = sext i1 %v768 to i64
  %v770 = call i64 @llvm.fshl.i64(i64 %v767, i64 %v767, i64 7)
  %v771 = mul i64 %v770, 6364136223846793005
  %v772 = xor i64 %v771, %v769
  %v773 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 15), align 1
  %v774 = sext i1 %v773 to i64
  %v775 = call i64 @llvm.fshl.i64(i64 %v772, i64 %v772, i64 7)
  %v776 = mul i64 %v775, 6364136223846793005
  %v777 = xor i64 %v776, %v774
  %v778 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 16), align 1
  %v779 = sext i1 %v778 to i64
  %v780 = call i64 @llvm.fshl.i64(i64 %v777, i64 %v777, i64 7)
  %v781 = mul i64 %v780, 6364136223846793005
  %v782 = xor i64 %v781, %v779
  %v783 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 17), align 1
  %v784 = sext i1 %v783 to i64
  %v785 = call i64 @llvm.fshl.i64(i64 %v782, i64 %v782, i64 7)
  %v786 = mul i64 %v785, 6364136223846793005
  %v787 = xor i64 %v786, %v784
  %v788 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 18), align 1
  %v789 = sext i1 %v788 to i64
  %v790 = call i64 @llvm.fshl.i64(i64 %v787, i64 %v787, i64 7)
  %v791 = mul i64 %v790, 6364136223846793005
  %v792 = xor i64 %v791, %v789
  %v793 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 19), align 1
  %v794 = sext i1 %v793 to i64
  %v795 = call i64 @llvm.fshl.i64(i64 %v792, i64 %v792, i64 7)
  %v796 = mul i64 %v795, 6364136223846793005
  %v797 = xor i64 %v796, %v794
  %v798 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 20), align 1
  %v799 = sext i1 %v798 to i64
  %v800 = call i64 @llvm.fshl.i64(i64 %v797, i64 %v797, i64 7)
  %v801 = mul i64 %v800, 6364136223846793005
  %v802 = xor i64 %v801, %v799
  %v803 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 21), align 1
  %v804 = sext i1 %v803 to i64
  %v805 = call i64 @llvm.fshl.i64(i64 %v802, i64 %v802, i64 7)
  %v806 = mul i64 %v805, 6364136223846793005
  %v807 = xor i64 %v806, %v804
  %v808 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 22), align 1
  %v809 = sext i1 %v808 to i64
  %v810 = call i64 @llvm.fshl.i64(i64 %v807, i64 %v807, i64 7)
  %v811 = mul i64 %v810, 6364136223846793005
  %v812 = xor i64 %v811, %v809
  %v813 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 23), align 1
  %v814 = sext i1 %v813 to i64
  %v815 = call i64 @llvm.fshl.i64(i64 %v812, i64 %v812, i64 7)
  %v816 = mul i64 %v815, 6364136223846793005
  %v817 = xor i64 %v816, %v814
  %v818 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 24), align 1
  %v819 = sext i1 %v818 to i64
  %v820 = call i64 @llvm.fshl.i64(i64 %v817, i64 %v817, i64 7)
  %v821 = mul i64 %v820, 6364136223846793005
  %v822 = xor i64 %v821, %v819
  %v823 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 25), align 1
  %v824 = sext i1 %v823 to i64
  %v825 = call i64 @llvm.fshl.i64(i64 %v822, i64 %v822, i64 7)
  %v826 = mul i64 %v825, 6364136223846793005
  %v827 = xor i64 %v826, %v824
  %v828 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 26), align 1
  %v829 = sext i1 %v828 to i64
  %v830 = call i64 @llvm.fshl.i64(i64 %v827, i64 %v827, i64 7)
  %v831 = mul i64 %v830, 6364136223846793005
  %v832 = xor i64 %v831, %v829
  %v833 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 27), align 1
  %v834 = sext i1 %v833 to i64
  %v835 = call i64 @llvm.fshl.i64(i64 %v832, i64 %v832, i64 7)
  %v836 = mul i64 %v835, 6364136223846793005
  %v837 = xor i64 %v836, %v834
  %v838 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 28), align 1
  %v839 = sext i1 %v838 to i64
  %v840 = call i64 @llvm.fshl.i64(i64 %v837, i64 %v837, i64 7)
  %v841 = mul i64 %v840, 6364136223846793005
  %v842 = xor i64 %v841, %v839
  %v843 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 29), align 1
  %v844 = sext i1 %v843 to i64
  %v845 = call i64 @llvm.fshl.i64(i64 %v842, i64 %v842, i64 7)
  %v846 = mul i64 %v845, 6364136223846793005
  %v847 = xor i64 %v846, %v844
  %v848 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 30), align 1
  %v849 = sext i1 %v848 to i64
  %v850 = call i64 @llvm.fshl.i64(i64 %v847, i64 %v847, i64 7)
  %v851 = mul i64 %v850, 6364136223846793005
  %v852 = xor i64 %v851, %v849
  %v853 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g0, i64 0, i64 31), align 1
  %v854 = sext i1 %v853 to i64
  %v855 = call i64 @llvm.fshl.i64(i64 %v852, i64 %v852, i64 7)
  %v856 = mul i64 %v855, 6364136223846793005
  %v857 = xor i64 %v856, %v854
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v857)
  %v858 = load i32, ptr @g1, align 4
  %v859 = zext i32 %v858 to i64
  %v860 = call i64 @llvm.fshl.i64(i64 %v857, i64 %v857, i64 7)
  %v861 = mul i64 %v860, 6364136223846793005
  %v862 = xor i64 %v861, %v859
  %v863 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 1), align 4
  %v864 = zext i32 %v863 to i64
  %v865 = call i64 @llvm.fshl.i64(i64 %v862, i64 %v862, i64 7)
  %v866 = mul i64 %v865, 6364136223846793005
  %v867 = xor i64 %v866, %v864
  %v868 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 2), align 4
  %v869 = zext i32 %v868 to i64
  %v870 = call i64 @llvm.fshl.i64(i64 %v867, i64 %v867, i64 7)
  %v871 = mul i64 %v870, 6364136223846793005
  %v872 = xor i64 %v871, %v869
  %v873 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 3), align 4
  %v874 = zext i32 %v873 to i64
  %v875 = call i64 @llvm.fshl.i64(i64 %v872, i64 %v872, i64 7)
  %v876 = mul i64 %v875, 6364136223846793005
  %v877 = xor i64 %v876, %v874
  %v878 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 4), align 4
  %v879 = zext i32 %v878 to i64
  %v880 = call i64 @llvm.fshl.i64(i64 %v877, i64 %v877, i64 7)
  %v881 = mul i64 %v880, 6364136223846793005
  %v882 = xor i64 %v881, %v879
  %v883 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 5), align 4
  %v884 = zext i32 %v883 to i64
  %v885 = call i64 @llvm.fshl.i64(i64 %v882, i64 %v882, i64 7)
  %v886 = mul i64 %v885, 6364136223846793005
  %v887 = xor i64 %v886, %v884
  %v888 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 6), align 4
  %v889 = zext i32 %v888 to i64
  %v890 = call i64 @llvm.fshl.i64(i64 %v887, i64 %v887, i64 7)
  %v891 = mul i64 %v890, 6364136223846793005
  %v892 = xor i64 %v891, %v889
  %v893 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 7), align 4
  %v894 = zext i32 %v893 to i64
  %v895 = call i64 @llvm.fshl.i64(i64 %v892, i64 %v892, i64 7)
  %v896 = mul i64 %v895, 6364136223846793005
  %v897 = xor i64 %v896, %v894
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v897)
  %v898 = load i32, ptr @g2, align 4
  %v899 = zext i32 %v898 to i64
  %v900 = call i64 @llvm.fshl.i64(i64 %v897, i64 %v897, i64 7)
  %v901 = mul i64 %v900, 6364136223846793005
  %v902 = xor i64 %v901, %v899
  %v903 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g2, i64 0, i64 1), align 4
  %v904 = zext i32 %v903 to i64
  %v905 = call i64 @llvm.fshl.i64(i64 %v902, i64 %v902, i64 7)
  %v906 = mul i64 %v905, 6364136223846793005
  %v907 = xor i64 %v906, %v904
  %v908 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g2, i64 0, i64 2), align 4
  %v909 = zext i32 %v908 to i64
  %v910 = call i64 @llvm.fshl.i64(i64 %v907, i64 %v907, i64 7)
  %v911 = mul i64 %v910, 6364136223846793005
  %v912 = xor i64 %v911, %v909
  %v913 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g2, i64 0, i64 3), align 4
  %v914 = zext i32 %v913 to i64
  %v915 = call i64 @llvm.fshl.i64(i64 %v912, i64 %v912, i64 7)
  %v916 = mul i64 %v915, 6364136223846793005
  %v917 = xor i64 %v916, %v914
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v917)
  %v918 = load i1, ptr @g3, align 1
  %v919 = sext i1 %v918 to i64
  %v920 = call i64 @llvm.fshl.i64(i64 %v917, i64 %v917, i64 7)
  %v921 = mul i64 %v920, 6364136223846793005
  %v922 = xor i64 %v921, %v919
  %v923 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 1), align 1
  %v924 = sext i1 %v923 to i64
  %v925 = call i64 @llvm.fshl.i64(i64 %v922, i64 %v922, i64 7)
  %v926 = mul i64 %v925, 6364136223846793005
  %v927 = xor i64 %v926, %v924
  %v928 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 2), align 1
  %v929 = sext i1 %v928 to i64
  %v930 = call i64 @llvm.fshl.i64(i64 %v927, i64 %v927, i64 7)
  %v931 = mul i64 %v930, 6364136223846793005
  %v932 = xor i64 %v931, %v929
  %v933 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 3), align 1
  %v934 = sext i1 %v933 to i64
  %v935 = call i64 @llvm.fshl.i64(i64 %v932, i64 %v932, i64 7)
  %v936 = mul i64 %v935, 6364136223846793005
  %v937 = xor i64 %v936, %v934
  %v938 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 4), align 1
  %v939 = sext i1 %v938 to i64
  %v940 = call i64 @llvm.fshl.i64(i64 %v937, i64 %v937, i64 7)
  %v941 = mul i64 %v940, 6364136223846793005
  %v942 = xor i64 %v941, %v939
  %v943 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 5), align 1
  %v944 = sext i1 %v943 to i64
  %v945 = call i64 @llvm.fshl.i64(i64 %v942, i64 %v942, i64 7)
  %v946 = mul i64 %v945, 6364136223846793005
  %v947 = xor i64 %v946, %v944
  %v948 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 6), align 1
  %v949 = sext i1 %v948 to i64
  %v950 = call i64 @llvm.fshl.i64(i64 %v947, i64 %v947, i64 7)
  %v951 = mul i64 %v950, 6364136223846793005
  %v952 = xor i64 %v951, %v949
  %v953 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 7), align 1
  %v954 = sext i1 %v953 to i64
  %v955 = call i64 @llvm.fshl.i64(i64 %v952, i64 %v952, i64 7)
  %v956 = mul i64 %v955, 6364136223846793005
  %v957 = xor i64 %v956, %v954
  %11 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v957)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.fshl.i1(i1, i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.bitreverse.i128(i128) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ctlz.i128(i128, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.cttz.i128(i128, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshr.i32(i32, i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ssub.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshr.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.cttz.i8(i8, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.smax.i8(i8, i8) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i1, i1 } @llvm.umul.with.overflow.i1(i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.umul.with.overflow.i64(i64, i64) #2

; uselistorder directives
uselistorder ptr @printf, { 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.abs.i32, { 2, 1, 0 }
uselistorder ptr @llvm.abs.i64, { 2, 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.memset.p0.i64, { 1, 0 }

attributes #0 = { noinline }
attributes #1 = { alwaysinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
