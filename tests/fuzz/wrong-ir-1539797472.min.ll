; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-17/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [64 x i128] [i128 288230376151711744, i128 1125899906842624, i128 274877906944, i128 -1, i128 -1, i128 0, i128 1, i128 -1, i128 9223372036854775807, i128 -1883166178798299235, i128 -9223372036854775808, i128 5766755757735447598, i128 0, i128 9223372036854775807, i128 -5321480158713148052, i128 0, i128 -1, i128 -9223372036854775808, i128 506093735343626624, i128 -1, i128 1125899906842624, i128 -9223372036854775808, i128 -9223372036854775808, i128 -1, i128 -1, i128 1, i128 1, i128 3, i128 -4889545807417394993, i128 4511812975309503986, i128 3, i128 -9223372036854775808, i128 1, i128 9223372036854775807, i128 -1, i128 5804829365127147452, i128 9223372036854775807, i128 -9223372036854775808, i128 -1, i128 1763173115273485627, i128 -7277169754347976027, i128 -9223372036854775808, i128 2867299297339112571, i128 9223372036854775807, i128 5187975988099945365, i128 2, i128 2, i128 45600645022719889, i128 1, i128 -9223372036854775808, i128 -1, i128 9223372036854775807, i128 -1, i128 9223372036854775807, i128 -1, i128 -1, i128 128, i128 9223372036854775807, i128 -1, i128 -9223372036854775808, i128 9223372036854775807, i128 274877906944, i128 2, i128 268435456]
@g1 = global [32 x i32] [i32 3, i32 2147483647, i32 -1, i32 -1, i32 -1, i32 -1, i32 2, i32 -2147483648, i32 -2147483648, i32 -2054201145, i32 32768, i32 2147483647, i32 16384, i32 -2147483648, i32 -1, i32 1, i32 2147483647, i32 2147483647, i32 3, i32 2, i32 8388608, i32 -1, i32 -1, i32 2147483647, i32 2147483647, i32 2, i32 -2147483648, i32 -381486169, i32 271447945, i32 -2147483648, i32 -1800551006, i32 -2147483648]
@g2 = global [8 x i1] [i1 true, i1 false, i1 false, i1 true, i1 true, i1 true, i1 true, i1 true]
@g3 = global [64 x i1] [i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true, i1 true, i1 true, i1 false, i1 false, i1 false, i1 true, i1 false, i1 true, i1 false, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 false, i1 true, i1 true, i1 false, i1 true, i1 true, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 false, i1 false, i1 true, i1 false, i1 true, i1 false, i1 true, i1 false, i1 false, i1 false, i1 false, i1 true]
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: alwaysinline
define internal i32 @f0(i64 %p0, i64 %p1, i128 %p2, i64 %p3) #0 {
entry:
  %v1 = trunc i64 %p3 to i16
  %v2 = lshr i16 %v1, 1
  %v3 = srem i16 %v2, 8699
  %v4 = or i128 %p2, %p2
  %v5 = or i64 9007199254740992, 281474976710656
  %v6 = trunc i64 %v5 to i32
  %v7 = mul i32 %v6, %v6
  %v8 = trunc i64 %p3 to i8
  %v9 = call i8 @llvm.fshl.i8(i8 %v8, i8 %v8, i8 %v8)
  %v10 = and i32 %v7, 31
  %v11 = lshr i32 %v7, %v10
  %v12 = and i16 %v3, 15
  switch i16 %v12, label %b14 [
    i16 10, label %b15
    i16 2, label %b15
    i16 9, label %b15
    i16 6, label %b15
  ]

b15:                                              ; preds = %entry, %entry, %entry, %entry
  %v16 = trunc i64 %v5 to i1
  %v17 = and i1 %v16, false
  %v18 = or i64 %p1, 1
  %v19 = udiv i64 %v5, %v18
  %v20 = sub i128 512, %p2
  br label %b13

b14:                                              ; preds = %entry
  %v21 = trunc i32 %v7 to i1
  %v22 = sub i1 %v21, %v21
  br label %b23

b23:                                              ; preds = %b23, %b14
  %i25 = phi i64 [ 0, %b14 ], [ %v31, %b23 ]
  %c26 = phi i64 [ %p3, %b14 ], [ %v5, %b23 ]
  %c27 = phi i8 [ %v8, %b14 ], [ %c27, %b23 ]
  %c28 = phi i16 [ %v3, %b14 ], [ %v1, %b23 ]
  %c29 = phi i32 [ %v11, %b14 ], [ %v6, %b23 ]
  %v30 = sext i16 -22 to i64
  %v31 = add i64 %i25, 3
  %v32 = icmp ult i64 %v31, 102
  br i1 %v32, label %b23, label %b24

b24:                                              ; preds = %b23
  %v33 = phi i32 [ %v11, %b23 ]
  %v34 = phi i16 [ %v1, %b23 ]
  %v37 = and i64 -1, 7
  %v38 = or i64 %v37, 1
  %v39 = mul i64 %v38, 2
  br label %b35

b35:                                              ; preds = %b35, %b24
  %i40 = phi i64 [ 0, %b24 ], [ %v53, %b35 ]
  %c41 = phi i64 [ %p3, %b24 ], [ %v43, %b35 ]
  %c42 = phi i64 [ %v5, %b24 ], [ %c41, %b35 ]
  %v43 = sub i64 %i40, %c42
  %v44 = mul i64 %p3, %v43
  %v45 = mul i32 %v7, %v11
  %v46 = and i128 %p2, 127
  %v47 = lshr i128 %v4, %v46
  %v48 = call i8 @llvm.bitreverse.i8(i8 %v9)
  %v49 = lshr i32 %v33, 2
  %v50 = lshr i32 %v45, 2
  %v51 = add nuw nsw i32 %v49, %v50
  %v52 = sub nsw i32 %v49, %v50
  %v53 = add i64 %i40, 2
  %v54 = icmp ne i64 %v53, %v39
  br i1 %v54, label %b35, label %b36

b36:                                              ; preds = %b35
  %v55 = phi i128 [ %v4, %b35 ]
  %v56 = phi i64 [ %v44, %b35 ]
  %v57 = phi i32 [ %v45, %b35 ]
  br label %b13

b13:                                              ; preds = %b36, %b15
  %v58 = phi i1 [ %v16, %b15 ], [ %v21, %b36 ]
  %v59 = phi i128 [ %p2, %b15 ], [ %v4, %b36 ]
  %v60 = call i16 @llvm.bitreverse.i16(i16 %v1)
  %v61 = call i32 @llvm.smax.i32(i32 %v6, i32 %v11)
  %v62 = mul i32 %v6, %v61
  %v63 = xor i128 %v4, %p2
  %v64 = call i1 @llvm.uadd.sat.i1(i1 true, i1 %v58)
  br i1 %v58, label %b65, label %b67

b65:                                              ; preds = %b13
  br label %b67

b67:                                              ; preds = %b65, %b13
  %v68 = phi i32 [ 2147483647, %b13 ], [ %v11, %b65 ]
  %v69 = phi i32 [ %v62, %b13 ], [ %v62, %b65 ]
  %v70 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 43), align 1
  %v71 = icmp sge i16 %v3, -32768
  %v72 = select i1 %v71, i16 %v60, i16 %v3
  %v73 = mul i128 %v4, %v59
  %v74 = and i64 %p3, 31
  %v75 = getelementptr inbounds i32, ptr @g1, i64 %v74
  %v76 = load i32, ptr %v75, align 4
  %v77 = and i64 %p3, 7
  %v78 = getelementptr inbounds i1, ptr @g2, i64 %v77
  %v79 = load i1, ptr %v78, align 1
  %v80 = and i64 %p0, 63
  %v81 = lshr i64 %p3, %v80
  %v82 = icmp slt i32 %v68, %v69
  %v83 = select i1 %v82, i8 %v9, i8 %v9
  %v84 = and i32 %v62, %v68
  store i32 %v84, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 26), align 4
  br label %b85

b85:                                              ; preds = %b85, %b67
  %i87 = phi i64 [ 0, %b67 ], [ %v97, %b85 ]
  %c88 = phi i64 [ 9223372036854775807, %b67 ], [ %i87, %b85 ]
  %c89 = phi i32 [ %v69, %b67 ], [ %v69, %b85 ]
  %v90 = and i64 %i87, 63
  %v91 = getelementptr inbounds i1, ptr @g3, i64 %v90
  %v92 = load i1, ptr %v91, align 1
  %v93 = and i64 %c88, 63
  %v94 = getelementptr inbounds i128, ptr @g0, i64 %v93
  %v95 = load i128, ptr %v94, align 16
  %v96 = or i64 %v81, %i87
  %v97 = add i64 %i87, 3
  %v98 = icmp ult i64 %v97, 60
  br i1 %v98, label %b85, label %b86

b86:                                              ; preds = %b85
  %v99 = phi i64 [ %c88, %b85 ]
  %v100 = phi i1 [ %v82, %b85 ]
  %v101 = phi i64 [ %i87, %b85 ]
  %v102 = icmp sgt i1 %v100, %v79
  %v103 = and i64 %p0, 31
  %v104 = getelementptr inbounds i32, ptr @g1, i64 %v103
  %v105 = load i32, ptr %v104, align 4
  ret i32 %v76
}

define i32 @f1(i32 %p0, i64 %p1, i64 %p2) {
entry:
  %v106 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 40), align 16
  %v107 = icmp ne i64 %p1, %p2
  %v108 = select i1 %v107, i32 %p0, i32 %p0
  %v109 = trunc i64 %p1 to i8
  %v110 = or i8 %v109, %v109
  %v111 = icmp sle i64 %p2, %p1
  %v112 = select i1 %v111, i32 2147483647, i32 2
  %v113 = and i64 %p2, 7
  %v114 = getelementptr inbounds i1, ptr @g2, i64 %v113
  %v115 = load i1, ptr %v114, align 1
  %v116 = and i32 %v112, 31
  %v117 = ashr i32 %v112, %v116
  br i1 %v115, label %b118, label %b119

b118:                                             ; preds = %entry
  store i1 %v115, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 18), align 1
  %v121 = and i64 %p2, -9223372036854775808
  br label %b120

b119:                                             ; preds = %entry
  %v122 = and i32 %v108, %v108
  %v123 = trunc i32 %v112 to i16
  %v124 = and i16 %v123, 15
  %v125 = shl i16 %v123, %v124
  %v126 = and i64 %p2, 31
  %v127 = getelementptr inbounds i32, ptr @g1, i64 %v126
  store i32 %v108, ptr %v127, align 4
  %v128 = trunc i64 %p1 to i8
  br label %b120

b120:                                             ; preds = %b119, %b118
  %v129 = phi i64 [ %p1, %b118 ], [ %p2, %b119 ]
  %v130 = or i64 %p1, 1
  %v131 = urem i64 -7016721519833268489, %v130
  %v132 = call i64 @llvm.bswap.i64(i64 %v129)
  %v133 = zext i8 %v109 to i16
  %v134 = and i16 -32768, 15
  %v135 = lshr i16 %v133, %v134
  %v136 = call i32 @llvm.bitreverse.i32(i32 1326854431)
  %v137 = icmp sgt i32 %v108, %p0
  %v138 = select i1 %v137, i32 %v117, i32 %v108
  %v139 = xor i32 %v112, %v112
  %v140 = mul i64 %v131, %v132
  %v141 = sub i32 %v138, 2147483647
  %v142 = and i64 %v131, 31
  %v143 = getelementptr inbounds i32, ptr @g1, i64 %v142
  %v144 = load i32, ptr %v143, align 4
  %v145 = add i16 %v135, 0
  %v146 = icmp uge i64 %v132, %v129
  %v147 = select i1 %v146, i64 %v140, i64 %v131
  %v148 = lshr i64 %v147, 2
  %v149 = lshr i64 %v131, 2
  %v150 = add nuw i64 %v148, %v149
  %v151 = sub nsw i64 %v148, %v149
  %v152 = call i32 @llvm.bswap.i32(i32 %v144)
  %v153 = and i16 %v145, 15
  %v154 = ashr i16 %v135, %v153
  %v155 = sext i32 %v112 to i64
  %v156 = icmp ne i64 %v155, %v147
  %v157 = select i1 %v156, i64 %v151, i64 %v151
  ret i32 %v138
}

; Function Attrs: noinline
define i16 @f2(i16 %p0, i128 %p1, i1 %p2, i64 %p3, i128 %p4) #1 {
entry:
  %v158 = sub i128 %p1, %p1
  %v159 = zext i16 %p0 to i32
  %v160 = and i32 %v159, %v159
  br i1 %p2, label %b161, label %b163

b161:                                             ; preds = %entry
  br i1 %p2, label %b164, label %b165

b164:                                             ; preds = %b161
  store i32 %v159, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 27), align 4
  %v167 = and i1 true, true
  %v168 = and i64 %p3, 7
  %v169 = getelementptr inbounds i1, ptr @g2, i64 %v168
  %v170 = load i1, ptr %v169, align 1
  br label %b166

b165:                                             ; preds = %b161
  %v171 = or i64 %p3, 1
  %v172 = urem i64 %p3, %v171
  %v173 = and i64 %p3, 7
  %v174 = getelementptr inbounds i1, ptr @g2, i64 %v173
  %v175 = load i1, ptr %v174, align 1
  %v176 = or i16 %p0, %p0
  br label %b166

b166:                                             ; preds = %b165, %b164
  %v177 = phi i1 [ %p2, %b164 ], [ %p2, %b165 ]
  %v178 = phi i1 [ %v170, %b164 ], [ %v175, %b165 ]
  %v179 = phi i1 [ %p2, %b164 ], [ %p2, %b165 ]
  br i1 false, label %b180, label %b181

b180:                                             ; preds = %b166
  %v183 = and i64 %p3, 63
  %v184 = getelementptr inbounds i1, ptr @g3, i64 %v183
  store i1 %v177, ptr %v184, align 1
  %v185 = icmp slt i32 %v160, %v159
  br label %b182

b181:                                             ; preds = %b166
  %v186 = and i64 %p3, 31
  %v187 = getelementptr inbounds i32, ptr @g1, i64 %v186
  store i32 %v159, ptr %v187, align 4
  %v188 = icmp ule i128 %p4, %p4
  %v189 = select i1 %v188, i128 %p4, i128 %p4
  %v190 = and i64 %p3, 31
  %v191 = getelementptr inbounds i32, ptr @g1, i64 %v190
  store i32 %v159, ptr %v191, align 4
  br i1 true, label %b192, label %b193

b192:                                             ; preds = %b181
  %v195 = and i64 %p3, 63
  %v196 = getelementptr inbounds i1, ptr @g3, i64 %v195
  store i1 %v179, ptr %v196, align 1
  %v197 = icmp sge i128 %v189, 1073741824
  %v198 = udiv i16 %p0, 1546
  br label %b194

b193:                                             ; preds = %b181
  br i1 %v177, label %b199, label %b200

b199:                                             ; preds = %b193
  %v202 = call i64 @llvm.uadd.sat.i64(i64 %p3, i64 %p3)
  %v203 = and i64 %v202, 63
  %v204 = shl i64 %p3, %v203
  br label %b201

b200:                                             ; preds = %b193
  %v205 = call i32 @f0(i64 %p3, i64 %p3, i128 %p1, i64 %p3)
  %v206 = sub i32 2147483647, %v205
  store i32 %v206, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 22), align 4
  %v207 = xor i16 64, %p0
  br label %b201

b201:                                             ; preds = %b200, %b199
  %v208 = phi i64 [ -8006558467127339879, %b199 ], [ %p3, %b200 ]
  %v209 = phi i64 [ %p3, %b199 ], [ %p3, %b200 ]
  br i1 %v179, label %b210, label %b212

b210:                                             ; preds = %b201
  br label %b212

b212:                                             ; preds = %b210, %b201
  %v213 = phi i32 [ %v160, %b201 ], [ %v159, %b210 ]
  %v214 = phi i32 [ %v160, %b201 ], [ %v159, %b210 ]
  br label %b194

b194:                                             ; preds = %b212, %b192
  %v215 = phi i1 [ false, %b192 ], [ %v188, %b212 ]
  br label %b182

b182:                                             ; preds = %b194, %b180
  %v216 = phi i1 [ %v179, %b180 ], [ %v215, %b194 ]
  br label %b163

b163:                                             ; preds = %b182, %entry
  %v217 = phi i1 [ %p2, %entry ], [ %v216, %b182 ]
  ret i16 %p0
}

; Function Attrs: noinline
define i128 @f3(i64 %p0) #1 {
entry:
  %v218 = trunc i64 %p0 to i32
  %v219 = sub i32 %v218, %v218
  %v220 = and i64 %p0, 31
  %v221 = getelementptr inbounds i32, ptr @g1, i64 %v220
  %v222 = load i32, ptr %v221, align 4
  %v223 = trunc i64 9223372036854775807 to i1
  %v224 = and i64 -1, %p0
  %v225 = add i64 %p0, %v224
  %v226 = and i64 -1, 7
  %v227 = getelementptr inbounds i1, ptr @g2, i64 %v226
  %v228 = load i1, ptr %v227, align 1
  %v229 = mul i32 %v219, %v218
  %v230 = and i64 %p0, 7
  %v231 = getelementptr inbounds i1, ptr @g2, i64 %v230
  store i1 %v223, ptr %v231, align 1
  %v232 = and i64 %v225, 63
  %v233 = getelementptr inbounds i128, ptr @g0, i64 %v232
  %v234 = load i128, ptr %v233, align 16
  %v235 = mul i64 %p0, %v224
  %v236 = mul i128 %v234, %v234
  %v237 = and i64 0, 7
  %v238 = getelementptr inbounds i1, ptr @g2, i64 %v237
  store i1 %v228, ptr %v238, align 1
  %v239 = and i64 %v225, 63
  %v240 = getelementptr inbounds i1, ptr @g3, i64 %v239
  store i1 %v223, ptr %v240, align 1
  %v241 = mul i32 %v222, %v219
  %v242 = sub i64 %p0, %v224
  %v243 = trunc i128 %v236 to i64
  %v244 = trunc i64 %v243 to i8
  %v245 = and i8 %v244, 7
  %v246 = ashr i8 %v244, %v245
  %v247 = add i64 %v243, %v225
  %v248 = and i64 %v247, 31
  %v249 = getelementptr inbounds i32, ptr @g1, i64 %v248
  %v250 = load i32, ptr %v249, align 4
  %v251 = or i64 3, %v247
  %v252 = sext i16 22431 to i64
  %v253 = and i32 %v229, 31
  %v254 = shl i32 %v250, %v253
  switch i8 %v246, label %b256 [
    i8 2, label %b257
    i8 8, label %b258
    i8 14, label %b257
    i8 5, label %b258
  ]

b257:                                             ; preds = %entry, %entry
  br label %b255

b258:                                             ; preds = %entry, %entry
  %v259 = call i64 @llvm.bitreverse.i64(i64 %v243)
  %v260 = add i32 %v229, %v254
  %v261 = trunc i32 %v218 to i16
  br label %b255

b256:                                             ; preds = %entry
  %v262 = and i64 %v224, 63
  %v263 = getelementptr inbounds i128, ptr @g0, i64 %v262
  %v264 = load i128, ptr %v263, align 16
  store i32 %v250, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 2), align 4
  br label %b255

b255:                                             ; preds = %b256, %b258, %b257
  %v265 = phi i64 [ %v251, %b257 ], [ %v251, %b258 ], [ %v251, %b256 ]
  %v266 = mul i32 %v241, %v218
  %v267 = call i32 @f1(i32 %v266, i64 %v265, i64 %v247)
  %v268 = add i64 -1, %v247
  %v269 = or i64 3, %v235
  %v270 = call i1 @llvm.umax.i1(i1 %v223, i1 %v223)
  %v271 = and i64 %v269, 31
  %v272 = getelementptr inbounds i32, ptr @g1, i64 %v271
  %v273 = load i32, ptr %v272, align 4
  %v274 = or i64 %v268, 1
  %v275 = lshr i64 %v265, 1
  %v276 = srem i64 %v275, %v274
  %v277 = and i64 %v247, 31
  %v278 = getelementptr inbounds i32, ptr @g1, i64 %v277
  store i32 %v229, ptr %v278, align 4
  %v279 = and i32 %v250, 31
  %v280 = ashr i32 %v267, %v279
  %v281 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 18), align 4
  %v282 = mul i64 %v265, 9223372036854775807
  %v283 = and i64 %v269, 63
  %v284 = getelementptr inbounds i128, ptr @g0, i64 %v283
  %v285 = load i128, ptr %v284, align 16
  %v286 = and i128 %v285, 127
  %v287 = ashr i128 %v236, %v286
  %v288 = call i32 @f1(i32 %v280, i64 %v269, i64 %v268)
  %v289 = trunc i32 %v229 to i16
  %v290 = call i16 @f2(i16 %v289, i128 %v287, i1 %v228, i64 %v276, i128 %v234)
  br i1 %v228, label %b291, label %b293

b291:                                             ; preds = %b255
  %v294 = and i64 %v269, 63
  %v295 = getelementptr inbounds i1, ptr @g3, i64 %v294
  store i1 false, ptr %v295, align 1
  %v296 = mul i16 %v290, %v289
  %v297 = and i64 %v282, 31
  %v298 = getelementptr inbounds i32, ptr @g1, i64 %v297
  %v299 = load i32, ptr %v298, align 4
  br label %b293

b293:                                             ; preds = %b291, %b255
  %v300 = phi i32 [ %v280, %b255 ], [ %v281, %b291 ]
  %v301 = icmp ugt i64 %v269, %v269
  %v302 = select i1 %v301, i64 %v282, i64 %v235
  %v303 = icmp ne i64 %v224, -1
  %v304 = select i1 %v303, i64 %v302, i64 -9223372036854775808
  %v305 = and i64 %v269, 63
  %v306 = getelementptr inbounds i128, ptr @g0, i64 %v305
  store i128 %v236, ptr %v306, align 16
  %v309 = and i16 %v289, 7
  %v310 = or i16 %v309, 1
  %v311 = mul i16 %v310, 1
  br label %b307

b307:                                             ; preds = %b307, %b293
  %i312 = phi i16 [ 0, %b293 ], [ %v321, %b307 ]
  %c313 = phi i64 [ %v282, %b293 ], [ %v225, %b307 ]
  %c314 = phi i64 [ 2555268391060216910, %b293 ], [ %c316, %b307 ]
  %c315 = phi i64 [ %v302, %b293 ], [ %c316, %b307 ]
  %c316 = phi i64 [ %v282, %b293 ], [ %c316, %b307 ]
  %v317 = lshr i64 -7281828034937455317, 2
  %v318 = lshr i64 %c316, 2
  %v319 = add nuw nsw i64 %v317, %v318
  %v320 = sub nsw i64 %v317, %v318
  %v321 = add i16 %i312, 1
  %v322 = icmp ult i16 %v321, %v311
  br i1 %v322, label %b307, label %b308

b308:                                             ; preds = %b307
  %v323 = phi i64 [ 288230376151711744, %b307 ]
  %v324 = phi i64 [ %v320, %b307 ]
  %v325 = sub i32 %v280, %v281
  %v326 = sub i32 %v273, %v219
  %v327 = and i64 %v265, 31
  %v328 = getelementptr inbounds i32, ptr @g1, i64 %v327
  store i32 %v326, ptr %v328, align 4
  %v329 = mul i64 %v323, %v269
  %v330 = call i64 @llvm.fshl.i64(i64 %v269, i64 %v269, i64 9223372036854775807)
  %v331 = mul i32 %v300, %v281
  %v332 = and i64 %v329, %v329
  %v333 = and i16 %v289, 15
  %v334 = shl i16 %v290, %v333
  %v335 = call i32 @f1(i32 2147483647, i64 %v329, i64 %v332)
  %v336 = sub i32 %v326, %v335
  %v337 = call i64 @llvm.bswap.i64(i64 %v329)
  %v338 = call i128 @llvm.bitreverse.i128(i128 %v236)
  %v339 = add i1 %v301, %v270
  %v340 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g2, i64 0, i64 5), align 1
  %v341 = or i16 %v290, 1
  %v342 = urem i16 %v290, %v341
  %v343 = and i32 %v335, 31
  %v344 = ashr i32 %v331, %v343
  %v345 = lshr i64 %v332, 2
  %v346 = lshr i64 %v329, 2
  %v347 = add nsw i64 %v345, %v346
  %v348 = sub nsw i64 %v345, %v346
  %v351 = and i32 %v335, 7
  %v352 = or i32 %v351, 1
  %v353 = mul i32 %v352, 1
  br label %b349

b349:                                             ; preds = %b349, %b308
  %i354 = phi i32 [ 0, %b308 ], [ %v361, %b349 ]
  %c355 = phi i32 [ %v336, %b308 ], [ %v218, %b349 ]
  %c356 = phi i64 [ %v304, %b308 ], [ %c358, %b349 ]
  %c357 = phi i16 [ %v334, %b308 ], [ %v342, %b349 ]
  %c358 = phi i64 [ %v347, %b308 ], [ %c356, %b349 ]
  %v359 = sub i32 %v300, -1
  %v360 = call i64 @llvm.fshl.i64(i64 %v347, i64 %v242, i64 %v224)
  %v361 = add i32 %i354, 1
  %v362 = icmp ne i32 %v361, %v353
  br i1 %v362, label %b349, label %b350

b350:                                             ; preds = %b349
  %v363 = phi i32 [ %c355, %b349 ]
  %v364 = phi i64 [ %c356, %b349 ]
  %v365 = phi i64 [ %v360, %b349 ]
  ret i128 %v287
}

define i64 @f4(i128 %p0, i32 %p1) {
entry:
  %v366 = zext i32 %p1 to i64
  %v367 = add i64 %v366, 1460641647268356183
  %v368 = call i32 @f0(i64 %v367, i64 %v367, i128 %p0, i64 %v366)
  %v369 = icmp ult i32 %p1, %p1
  %v370 = zext i1 %v369 to i16
  %v371 = and i16 %v370, 15
  %v372 = shl i16 %v370, %v371
  %v373 = and i32 %p1, 31
  %v374 = shl i32 %p1, %v373
  %v375 = xor i1 %v369, %v369
  %v376 = and i64 %v366, 63
  %v377 = getelementptr inbounds i128, ptr @g0, i64 %v376
  store i128 %p0, ptr %v377, align 16
  %v378 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 17), align 4
  %v379 = mul i32 %v374, 2147483647
  %v380 = and i32 -40481065, %v379
  %v381 = call i64 @llvm.ssub.sat.i64(i64 %v366, i64 %v367)
  %v382 = sext i1 %v375 to i8
  %v383 = and i8 %v382, 15
  switch i8 %v383, label %b385 [
    i8 6, label %b386
    i8 5, label %b387
    i8 4, label %b388
    i8 1, label %b389
    i8 2, label %b386
    i8 8, label %b387
  ]

b386:                                             ; preds = %entry, %entry
  store i128 %p0, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 3), align 16
  %v390 = and i64 %v366, 31
  %v391 = getelementptr inbounds i32, ptr @g1, i64 %v390
  %v392 = load i32, ptr %v391, align 4
  %v393 = add i128 %p0, %p0
  br label %b384

b387:                                             ; preds = %entry, %entry
  %v394 = and i64 %v381, 31
  %v395 = getelementptr inbounds i32, ptr @g1, i64 %v394
  store i32 %v374, ptr %v395, align 4
  br label %b384

b388:                                             ; preds = %entry
  br label %b384

b389:                                             ; preds = %entry
  %v396 = call i1 @llvm.ctpop.i1(i1 %v375)
  %v397 = and i16 %v370, 15
  %v398 = lshr i16 -32768, %v397
  br label %b384

b385:                                             ; preds = %entry
  %v399 = sub i16 %v372, %v370
  %v400 = mul i8 %v382, %v382
  br label %b384

b384:                                             ; preds = %b385, %b389, %b388, %b387, %b386
  %v401 = phi i128 [ %p0, %b386 ], [ %p0, %b387 ], [ %p0, %b388 ], [ %p0, %b389 ], [ %p0, %b385 ]
  %v402 = trunc i32 3 to i8
  %v403 = icmp ult i128 %v401, %p0
  %v404 = select i1 %v403, i128 %v401, i128 %v401
  %v405 = add i8 -1, %v402
  %v406 = call i128 @f3(i64 %v367)
  %v407 = call i32 @llvm.ctpop.i32(i32 %v368)
  %v408 = zext i16 %v372 to i32
  %v409 = and i8 %v402, 7
  %v410 = shl i8 %v405, %v409
  br i1 %v369, label %b411, label %b412

b411:                                             ; preds = %b384
  %v414 = sext i8 %v382 to i128
  br label %b413

b412:                                             ; preds = %b384
  %v415 = icmp ule i1 %v403, %v375
  %v416 = select i1 %v415, i64 %v366, i64 17592186044416
  br label %b413

b413:                                             ; preds = %b412, %b411
  %v417 = phi i128 [ %v414, %b411 ], [ %v406, %b412 ]
  br i1 %v369, label %b418, label %b419

b418:                                             ; preds = %b413
  %v421 = call i128 @f3(i64 %v381)
  %v422 = lshr i64 %v366, 1
  %v423 = srem i64 %v422, 19
  br i1 true, label %b424, label %b426

b424:                                             ; preds = %b418
  %v427 = call i32 @llvm.ctlz.i32(i32 %v368, i1 false)
  br label %b426

b426:                                             ; preds = %b424, %b418
  %v428 = phi i32 [ %v408, %b418 ], [ %v407, %b424 ]
  %v429 = and i64 %v381, 63
  %v430 = getelementptr inbounds i1, ptr @g3, i64 %v429
  store i1 %v369, ptr %v430, align 1
  br label %b420

b419:                                             ; preds = %b413
  %v431 = icmp slt i32 %v407, %v380
  br label %b420

b420:                                             ; preds = %b419, %b426
  %v432 = phi i32 [ %v407, %b426 ], [ %v408, %b419 ]
  %v433 = call i32 @llvm.abs.i32(i32 %v408, i1 false)
  %v434 = icmp sge i32 %v380, %v433
  %v435 = select i1 %v434, i32 %v368, i32 %v433
  store i32 %v433, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 17), align 4
  %v436 = call i32 @llvm.smin.i32(i32 %v408, i32 %p1)
  %v437 = mul i32 %v380, %v379
  %v438 = add i128 %v406, %v404
  %v439 = icmp ult i32 %v435, %v436
  %v440 = select i1 %v439, i16 %v370, i16 %v372
  br i1 %v434, label %b441, label %b442

b441:                                             ; preds = %b420
  store i32 4194304, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 10), align 4
  %v444 = icmp ugt i32 %v433, %v435
  %v445 = select i1 %v444, i32 %v437, i32 %v433
  %v446 = call i8 @llvm.ctpop.i8(i8 %v402)
  %v447 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 9), align 4
  %v448 = and i16 %v372, 15
  switch i16 %v448, label %b450 [
    i16 5, label %b451
    i16 0, label %b452
    i16 12, label %b453
    i16 3, label %b454
    i16 1, label %b451
    i16 15, label %b452
  ]

b451:                                             ; preds = %b441, %b441
  %v455 = and i64 288230376151711744, 7
  %v456 = getelementptr inbounds i1, ptr @g2, i64 %v455
  %v457 = load i1, ptr %v456, align 1
  br label %b449

b452:                                             ; preds = %b441, %b441
  %v458 = add i32 %v437, %v408
  br i1 %v403, label %b459, label %b461

b459:                                             ; preds = %b452
  %v462 = and i64 %v366, 31
  %v463 = getelementptr inbounds i32, ptr @g1, i64 %v462
  store i32 %v380, ptr %v463, align 4
  br i1 false, label %b464, label %b466

b464:                                             ; preds = %b459
  %v467 = sub i64 %v381, %v366
  %v468 = mul i64 %v467, %v381
  %v469 = add i32 %p1, %v447
  %v470 = icmp ule i32 %v374, 2147483647
  %v471 = select i1 %v470, i32 %v469, i32 %v458
  br label %b466

b466:                                             ; preds = %b464, %b459
  %v472 = phi i64 [ 9223372036854775807, %b459 ], [ %v467, %b464 ]
  %v473 = phi i1 [ %v434, %b459 ], [ true, %b464 ]
  %v474 = phi i1 [ %v439, %b459 ], [ %v444, %b464 ]
  br i1 %v474, label %b475, label %b476

b475:                                             ; preds = %b466
  %v478 = and i64 %v472, 31
  %v479 = getelementptr inbounds i32, ptr @g1, i64 %v478
  %v480 = load i32, ptr %v479, align 4
  %v481 = call i1 @llvm.fshr.i1(i1 %v444, i1 %v375, i1 false)
  %v482 = call i128 @llvm.fshl.i128(i128 %v406, i128 %v406, i128 %v406)
  %v483 = mul i8 %v410, %v382
  br label %b477

b476:                                             ; preds = %b466
  %v484 = icmp eq i32 %v445, %v408
  %v485 = select i1 %v484, i32 %v379, i32 %v437
  %v486 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 32), align 1
  %v487 = add i64 %v367, %v381
  %v488 = or i32 %v445, %v380
  br label %b477

b477:                                             ; preds = %b476, %b475
  %v489 = phi i128 [ %v438, %b475 ], [ %v417, %b476 ]
  %v490 = phi i1 [ %v473, %b475 ], [ %v474, %b476 ]
  %v491 = and i32 %v437, 31
  %v492 = shl i32 %v445, %v491
  %v493 = add i32 %v445, %v447
  br label %b461

b461:                                             ; preds = %b477, %b452
  %v494 = phi i1 [ %v444, %b452 ], [ true, %b477 ]
  %v495 = phi i64 [ 4194304, %b452 ], [ %v367, %b477 ]
  %v496 = and i64 %v367, 63
  %v497 = getelementptr inbounds i1, ptr @g3, i64 %v496
  store i1 %v434, ptr %v497, align 1
  br label %b449

b453:                                             ; preds = %b441
  %v498 = call i64 @llvm.abs.i64(i64 %v381, i1 false)
  br label %b449

b454:                                             ; preds = %b441
  %v499 = trunc i64 %v367 to i32
  br label %b449

b450:                                             ; preds = %b441
  %v500 = add i64 %v366, %v366
  store i32 %v445, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 23), align 4
  br label %b449

b449:                                             ; preds = %b450, %b454, %b453, %b461, %b451
  %v501 = phi i1 [ %v457, %b451 ], [ %v444, %b461 ], [ %v434, %b453 ], [ %v434, %b454 ], [ %v444, %b450 ]
  %v502 = phi i1 [ %v444, %b451 ], [ false, %b461 ], [ %v444, %b453 ], [ %v434, %b454 ], [ %v439, %b450 ]
  br label %b443

b442:                                             ; preds = %b420
  br i1 %v375, label %b503, label %b504

b503:                                             ; preds = %b442
  %v506 = or i64 %v367, %v366
  %v507 = sub i16 %v440, %v440
  %v508 = and i8 %v382, 7
  %v509 = shl i8 %v402, %v508
  %v510 = icmp slt i16 %v370, %v440
  %v511 = add i32 2, %v436
  br label %b505

b504:                                             ; preds = %b442
  %v512 = trunc i32 2147483647 to i16
  %v513 = add i128 %v401, %v417
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v402, i64 68, i1 false)
  br label %b505

b505:                                             ; preds = %b504, %b503
  %v514 = phi i8 [ %v509, %b503 ], [ %v405, %b504 ]
  %v515 = zext i32 %v437 to i64
  %v516 = sub i64 %v367, %v515
  br label %b443

b443:                                             ; preds = %b505, %b449
  %v517 = phi i1 [ false, %b449 ], [ true, %b505 ]
  %v518 = add i32 %v433, %v435
  store i128 %v406, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 15), align 16
  %v519 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %v381, i64 %v366)
  %v520 = extractvalue { i64, i1 } %v519, 0
  %v521 = extractvalue { i64, i1 } %v519, 1
  br i1 %v517, label %b522, label %b523

b522:                                             ; preds = %b443
  %v525 = icmp sge i32 %v437, %v379
  %v526 = sub i16 %v440, %v370
  %v527 = sub i64 9102987108800562442, %v520
  %v528 = mul i32 %v437, 262144
  br label %b524

b523:                                             ; preds = %b443
  br i1 true, label %b529, label %b531

b529:                                             ; preds = %b523
  %v532 = zext i8 %v410 to i64
  %v533 = icmp sle i64 %v520, 274877906944
  %v534 = select i1 %v533, i64 %v367, i64 %v532
  %v535 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %v532, i64 %v381)
  %v536 = extractvalue { i64, i1 } %v535, 0
  %v537 = extractvalue { i64, i1 } %v535, 1
  %v538 = mul i32 %v432, %v407
  %v539 = icmp sge i32 %v380, %v378
  %v540 = select i1 %v539, i32 %v368, i32 %v518
  br label %b531

b531:                                             ; preds = %b529, %b523
  %v541 = phi i1 [ %v439, %b523 ], [ false, %b529 ]
  %v542 = phi i1 [ %v521, %b523 ], [ %v537, %b529 ]
  %v543 = phi i1 [ %v439, %b523 ], [ %v533, %b529 ]
  br label %b524

b524:                                             ; preds = %b531, %b522
  %v544 = phi i1 [ %v521, %b522 ], [ false, %b531 ]
  ret i64 %v381
}

; Function Attrs: alwaysinline
define i16 @f5(i32 %p0, i128 %p1, i32 %p2, i1 %p3, i64 %p4, i16 %p5, i32 %p6) #0 {
entry:
  %v545 = trunc i64 %p4 to i8
  %v546 = trunc i8 %v545 to i1
  %v547 = icmp ule i32 %p2, %p2
  %v548 = select i1 %v547, i32 0, i32 %p2
  %v549 = add i128 %p1, %p1
  %v550 = and i64 1125899906842624, 7
  %v551 = getelementptr inbounds i1, ptr @g2, i64 %v550
  store i1 %v546, ptr %v551, align 1
  %v552 = call i32 @llvm.sadd.sat.i32(i32 %p2, i32 2147483647)
  %v553 = or i32 1, %v552
  %v554 = icmp ugt i32 %p6, %p6
  %v555 = mul i64 %p4, %p4
  %v556 = icmp slt i32 %p6, %v548
  %v557 = select i1 %v556, i32 %v548, i32 %v552
  %v558 = add i32 %v553, %v553
  %v559 = lshr i32 %v558, 2
  %v560 = lshr i32 %v558, 2
  %v561 = add nuw i32 %v559, %v560
  %v562 = sub nsw i32 %v559, %v560
  br i1 %v556, label %b563, label %b565

b563:                                             ; preds = %entry
  %v566 = or i64 512, 1
  %v567 = lshr i64 %v555, 1
  %v568 = sdiv i64 %v567, %v566
  br label %b565

b565:                                             ; preds = %b563, %entry
  %v569 = phi i64 [ %v555, %entry ], [ %v568, %b563 ]
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g0, i64 68, i1 false)
  %v570 = and i64 %v569, 31
  %v571 = getelementptr inbounds i32, ptr @g1, i64 %v570
  %v572 = load i32, ptr %v571, align 4
  %v573 = sub i8 -1, %v545
  %v574 = and i64 9223372036854775807, 31
  %v575 = getelementptr inbounds i32, ptr @g1, i64 %v574
  %v576 = load i32, ptr %v575, align 4
  %v577 = sub i64 %v555, %p4
  %v578 = and i16 %p5, 15
  switch i16 %v578, label %b580 [
    i16 2, label %b581
    i16 1, label %b582
    i16 9, label %b583
    i16 3, label %b581
    i16 15, label %b582
    i16 4, label %b583
  ]

b581:                                             ; preds = %b565, %b565
  %v584 = and i64 %v577, 63
  %v585 = ashr i64 %p4, %v584
  %v588 = and i32 %v553, 7
  %v589 = or i32 %v588, 1
  %v590 = mul i32 %v589, 1
  br label %b586

b586:                                             ; preds = %b598, %b581
  %i591 = phi i32 [ 0, %b581 ], [ %v609, %b598 ]
  %c592 = phi i64 [ %p4, %b581 ], [ -9223372036854775808, %b598 ]
  %c593 = phi i1 [ %v547, %b581 ], [ %c593, %b598 ]
  %c594 = phi i64 [ %v585, %b581 ], [ -858134280845807990, %b598 ]
  %v595 = icmp ult i32 %i591, -2147483648
  br i1 %v556, label %b596, label %b597

b596:                                             ; preds = %b586
  %v599 = mul i16 %p5, 1
  %v600 = call i64 @llvm.umax.i64(i64 %p4, i64 %v585)
  br label %b598

b597:                                             ; preds = %b586
  %v601 = and i64 %v585, 63
  %v602 = ashr i64 %c594, %v601
  br label %b598

b598:                                             ; preds = %b597, %b596
  %v603 = phi i16 [ %v599, %b596 ], [ %p5, %b597 ]
  %v604 = mul i32 %v562, 0
  %v605 = lshr i32 524288, 2
  %v606 = lshr i32 2147483647, 2
  %v607 = add nuw i32 %v605, %v606
  %v608 = sub nsw i32 %v605, %v606
  %v609 = add i32 %i591, 1
  %v610 = icmp ne i32 %v609, %v590
  br i1 %v610, label %b586, label %b587

b587:                                             ; preds = %b598
  %v611 = phi i1 [ %v595, %b598 ]
  %v612 = phi i32 [ %v604, %b598 ]
  %v613 = call i32 @llvm.ctlz.i32(i32 %v612, i1 false)
  br label %b579

b582:                                             ; preds = %b565, %b565
  %v614 = icmp eq i1 %v556, %v554
  %v615 = and i64 %p4, 63
  %v616 = getelementptr inbounds i1, ptr @g3, i64 %v615
  store i1 %v547, ptr %v616, align 1
  br label %b579

b583:                                             ; preds = %b565, %b565
  %v617 = add i64 %v577, %v555
  br label %b579

b580:                                             ; preds = %b565
  %v618 = urem i64 %p4, 34973449872025717
  %v619 = xor i8 %v545, %v573
  br i1 %v547, label %b620, label %b622

b620:                                             ; preds = %b580
  %v623 = call { i8, i1 } @llvm.uadd.with.overflow.i8(i8 %v573, i8 %v573)
  %v624 = extractvalue { i8, i1 } %v623, 0
  %v625 = extractvalue { i8, i1 } %v623, 1
  br label %b622

b622:                                             ; preds = %b620, %b580
  %v626 = phi i8 [ %v619, %b580 ], [ %v619, %b620 ]
  br label %b579

b579:                                             ; preds = %b622, %b583, %b582, %b587
  %v627 = phi i1 [ %v554, %b587 ], [ %v554, %b582 ], [ %v554, %b583 ], [ %v547, %b622 ]
  %v628 = phi i1 [ %v556, %b587 ], [ %v556, %b582 ], [ %v547, %b583 ], [ %v554, %b622 ]
  %v629 = phi i32 [ %v576, %b587 ], [ %v562, %b582 ], [ %v576, %b583 ], [ %v572, %b622 ]
  %v630 = call i32 @f1(i32 %v557, i64 %p4, i64 2147483648)
  %v631 = add i32 %p0, %v552
  switch i64 %p4, label %b633 [
    i64 13, label %b634
    i64 0, label %b635
    i64 7, label %b634
    i64 3, label %b635
    i64 11, label %b634
    i64 2, label %b635
  ]

b634:                                             ; preds = %b579, %b579, %b579
  %v636 = call i16 @llvm.bitreverse.i16(i16 2)
  %v637 = xor i64 %v569, %v569
  %v638 = and i64 %p4, 31
  %v639 = getelementptr inbounds i32, ptr @g1, i64 %v638
  %v640 = load i32, ptr %v639, align 4
  br label %b632

b635:                                             ; preds = %b579, %b579, %b579
  %v641 = sext i1 %v627 to i64
  br label %b632

b633:                                             ; preds = %b579
  %v642 = sext i1 %v556 to i8
  %v643 = lshr i8 %v573, 1
  %v644 = srem i8 %v643, 29
  br i1 true, label %b645, label %b647

b645:                                             ; preds = %b633
  br i1 %v628, label %b648, label %b650

b648:                                             ; preds = %b645
  %v651 = and i16 %p5, 15
  %v652 = shl i16 %p5, %v651
  br i1 %v546, label %b653, label %b655

b653:                                             ; preds = %b648
  %v656 = lshr i64 %v577, 1
  %v657 = sdiv i64 %v656, 67108864
  br label %b655

b655:                                             ; preds = %b653, %b648
  %v658 = phi i64 [ %v569, %b648 ], [ %v577, %b653 ]
  %v659 = icmp eq i32 %v629, -27283324
  %v660 = or i128 %v549, 1
  %v661 = udiv i128 %v549, %v660
  br label %b650

b650:                                             ; preds = %b655, %b645
  %v662 = phi i1 [ %v627, %b645 ], [ %v628, %b655 ]
  %v663 = phi i1 [ %v627, %b645 ], [ %v659, %b655 ]
  %v664 = phi i1 [ %v556, %b645 ], [ %v627, %b655 ]
  %v665 = add i128 %p1, %v549
  br label %b647

b647:                                             ; preds = %b650, %b633
  %v666 = phi i1 [ %v556, %b633 ], [ %v662, %b650 ]
  %v667 = phi i1 [ %v627, %b633 ], [ %v663, %b650 ]
  %v668 = phi i1 [ %v627, %b633 ], [ %v663, %b650 ]
  br label %b632

b632:                                             ; preds = %b647, %b635, %b634
  %v669 = phi i64 [ %v577, %b634 ], [ %v577, %b635 ], [ %v577, %b647 ]
  %v670 = phi i64 [ %v577, %b634 ], [ %v577, %b635 ], [ %v577, %b647 ]
  %v671 = phi i32 [ 4194304, %b634 ], [ %v631, %b635 ], [ %v629, %b647 ]
  %v672 = xor i1 %v546, %v628
  %v673 = and i128 %p1, 127
  %v674 = lshr i128 3, %v673
  %v675 = icmp sge i64 %v670, %v555
  %v676 = select i1 %v675, i64 %v569, i64 %p4
  ret i16 %p5
}

define i32 @main() {
entry:
  %v677 = call i32 @f0(i64 -1, i64 4294967296, i128 -3880820934041479000, i64 1)
  %v678 = zext i32 %v677 to i64
  %v679 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v680 = mul i64 %v679, 6364136223846793005
  %v681 = xor i64 %v680, %v678
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v681)
  %v682 = call i32 @f1(i32 2147483647, i64 9223372036854775807, i64 1099511627776)
  %v683 = zext i32 %v682 to i64
  %v684 = call i64 @llvm.fshl.i64(i64 %v681, i64 %v681, i64 7)
  %v685 = mul i64 %v684, 6364136223846793005
  %v686 = xor i64 %v685, %v683
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v686)
  %v687 = call i32 @f1(i32 2147483647, i64 -1, i64 -1)
  %v688 = zext i32 %v687 to i64
  %v689 = call i64 @llvm.fshl.i64(i64 %v686, i64 %v686, i64 7)
  %v690 = mul i64 %v689, 6364136223846793005
  %v691 = xor i64 %v690, %v688
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v691)
  %v692 = call i16 @f2(i16 -1, i128 1048576, i1 true, i64 -9223372036854775808, i128 7149214357979571282)
  %v693 = zext i16 %v692 to i64
  %v694 = call i64 @llvm.fshl.i64(i64 %v691, i64 %v691, i64 7)
  %v695 = mul i64 %v694, 6364136223846793005
  %v696 = xor i64 %v695, %v693
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v696)
  %v697 = call i16 @f2(i16 128, i128 0, i1 false, i64 -1, i128 9223372036854775807)
  %v698 = zext i16 %v697 to i64
  %v699 = call i64 @llvm.fshl.i64(i64 %v696, i64 %v696, i64 7)
  %v700 = mul i64 %v699, 6364136223846793005
  %v701 = xor i64 %v700, %v698
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v701)
  %v702 = call i128 @f3(i64 36028797018963968)
  %v703 = lshr i128 %v702, 64
  %v704 = trunc i128 %v703 to i64
  %v705 = trunc i128 %v702 to i64
  %v706 = xor i64 %v704, %v705
  %v707 = call i64 @llvm.fshl.i64(i64 %v701, i64 %v701, i64 7)
  %v708 = mul i64 %v707, 6364136223846793005
  %v709 = xor i64 %v708, %v706
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v709)
  %v710 = call i64 @f4(i128 32, i32 2147483647)
  %v711 = call i64 @llvm.fshl.i64(i64 %v709, i64 %v709, i64 7)
  %v712 = mul i64 %v711, 6364136223846793005
  %v713 = xor i64 %v712, %v710
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v713)
  %v714 = call i16 @f5(i32 -759283775, i128 1, i32 131072, i1 true, i64 9223372036854775807, i16 3, i32 2)
  %v715 = zext i16 %v714 to i64
  %v716 = call i64 @llvm.fshl.i64(i64 %v713, i64 %v713, i64 7)
  %v717 = mul i64 %v716, 6364136223846793005
  %v718 = xor i64 %v717, %v715
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v718)
  %v719 = call i16 @f5(i32 3, i128 9223372036854775807, i32 -1, i1 false, i64 -9223372036854775808, i16 -1, i32 2147483647)
  %v720 = zext i16 %v719 to i64
  %v721 = call i64 @llvm.fshl.i64(i64 %v718, i64 %v718, i64 7)
  %v722 = mul i64 %v721, 6364136223846793005
  %v723 = xor i64 %v722, %v720
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v723)
  %v724 = load i128, ptr @g0, align 16
  %v725 = lshr i128 %v724, 64
  %v726 = trunc i128 %v725 to i64
  %v727 = trunc i128 %v724 to i64
  %v728 = xor i64 %v726, %v727
  %v729 = call i64 @llvm.fshl.i64(i64 %v723, i64 %v723, i64 7)
  %v730 = mul i64 %v729, 6364136223846793005
  %v731 = xor i64 %v730, %v728
  %v732 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 1), align 16
  %v733 = lshr i128 %v732, 64
  %v734 = trunc i128 %v733 to i64
  %v735 = trunc i128 %v732 to i64
  %v736 = xor i64 %v734, %v735
  %v737 = call i64 @llvm.fshl.i64(i64 %v731, i64 %v731, i64 7)
  %v738 = mul i64 %v737, 6364136223846793005
  %v739 = xor i64 %v738, %v736
  %v740 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 2), align 16
  %v741 = lshr i128 %v740, 64
  %v742 = trunc i128 %v741 to i64
  %v743 = trunc i128 %v740 to i64
  %v744 = xor i64 %v742, %v743
  %v745 = call i64 @llvm.fshl.i64(i64 %v739, i64 %v739, i64 7)
  %v746 = mul i64 %v745, 6364136223846793005
  %v747 = xor i64 %v746, %v744
  %v748 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 3), align 16
  %v749 = lshr i128 %v748, 64
  %v750 = trunc i128 %v749 to i64
  %v751 = trunc i128 %v748 to i64
  %v752 = xor i64 %v750, %v751
  %v753 = call i64 @llvm.fshl.i64(i64 %v747, i64 %v747, i64 7)
  %v754 = mul i64 %v753, 6364136223846793005
  %v755 = xor i64 %v754, %v752
  %v756 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 4), align 16
  %v757 = lshr i128 %v756, 64
  %v758 = trunc i128 %v757 to i64
  %v759 = trunc i128 %v756 to i64
  %v760 = xor i64 %v758, %v759
  %v761 = call i64 @llvm.fshl.i64(i64 %v755, i64 %v755, i64 7)
  %v762 = mul i64 %v761, 6364136223846793005
  %v763 = xor i64 %v762, %v760
  %v764 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 5), align 16
  %v765 = lshr i128 %v764, 64
  %v766 = trunc i128 %v765 to i64
  %v767 = trunc i128 %v764 to i64
  %v768 = xor i64 %v766, %v767
  %v769 = call i64 @llvm.fshl.i64(i64 %v763, i64 %v763, i64 7)
  %v770 = mul i64 %v769, 6364136223846793005
  %v771 = xor i64 %v770, %v768
  %v772 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 6), align 16
  %v773 = lshr i128 %v772, 64
  %v774 = trunc i128 %v773 to i64
  %v775 = trunc i128 %v772 to i64
  %v776 = xor i64 %v774, %v775
  %v777 = call i64 @llvm.fshl.i64(i64 %v771, i64 %v771, i64 7)
  %v778 = mul i64 %v777, 6364136223846793005
  %v779 = xor i64 %v778, %v776
  %v780 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 7), align 16
  %v781 = lshr i128 %v780, 64
  %v782 = trunc i128 %v781 to i64
  %v783 = trunc i128 %v780 to i64
  %v784 = xor i64 %v782, %v783
  %v785 = call i64 @llvm.fshl.i64(i64 %v779, i64 %v779, i64 7)
  %v786 = mul i64 %v785, 6364136223846793005
  %v787 = xor i64 %v786, %v784
  %v788 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 8), align 16
  %v789 = lshr i128 %v788, 64
  %v790 = trunc i128 %v789 to i64
  %v791 = trunc i128 %v788 to i64
  %v792 = xor i64 %v790, %v791
  %v793 = call i64 @llvm.fshl.i64(i64 %v787, i64 %v787, i64 7)
  %v794 = mul i64 %v793, 6364136223846793005
  %v795 = xor i64 %v794, %v792
  %v796 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 9), align 16
  %v797 = lshr i128 %v796, 64
  %v798 = trunc i128 %v797 to i64
  %v799 = trunc i128 %v796 to i64
  %v800 = xor i64 %v798, %v799
  %v801 = call i64 @llvm.fshl.i64(i64 %v795, i64 %v795, i64 7)
  %v802 = mul i64 %v801, 6364136223846793005
  %v803 = xor i64 %v802, %v800
  %v804 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 10), align 16
  %v805 = lshr i128 %v804, 64
  %v806 = trunc i128 %v805 to i64
  %v807 = trunc i128 %v804 to i64
  %v808 = xor i64 %v806, %v807
  %v809 = call i64 @llvm.fshl.i64(i64 %v803, i64 %v803, i64 7)
  %v810 = mul i64 %v809, 6364136223846793005
  %v811 = xor i64 %v810, %v808
  %v812 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 11), align 16
  %v813 = lshr i128 %v812, 64
  %v814 = trunc i128 %v813 to i64
  %v815 = trunc i128 %v812 to i64
  %v816 = xor i64 %v814, %v815
  %v817 = call i64 @llvm.fshl.i64(i64 %v811, i64 %v811, i64 7)
  %v818 = mul i64 %v817, 6364136223846793005
  %v819 = xor i64 %v818, %v816
  %v820 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 12), align 16
  %v821 = lshr i128 %v820, 64
  %v822 = trunc i128 %v821 to i64
  %v823 = trunc i128 %v820 to i64
  %v824 = xor i64 %v822, %v823
  %v825 = call i64 @llvm.fshl.i64(i64 %v819, i64 %v819, i64 7)
  %v826 = mul i64 %v825, 6364136223846793005
  %v827 = xor i64 %v826, %v824
  %v828 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 13), align 16
  %v829 = lshr i128 %v828, 64
  %v830 = trunc i128 %v829 to i64
  %v831 = trunc i128 %v828 to i64
  %v832 = xor i64 %v830, %v831
  %v833 = call i64 @llvm.fshl.i64(i64 %v827, i64 %v827, i64 7)
  %v834 = mul i64 %v833, 6364136223846793005
  %v835 = xor i64 %v834, %v832
  %v836 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 14), align 16
  %v837 = lshr i128 %v836, 64
  %v838 = trunc i128 %v837 to i64
  %v839 = trunc i128 %v836 to i64
  %v840 = xor i64 %v838, %v839
  %v841 = call i64 @llvm.fshl.i64(i64 %v835, i64 %v835, i64 7)
  %v842 = mul i64 %v841, 6364136223846793005
  %v843 = xor i64 %v842, %v840
  %v844 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 15), align 16
  %v845 = lshr i128 %v844, 64
  %v846 = trunc i128 %v845 to i64
  %v847 = trunc i128 %v844 to i64
  %v848 = xor i64 %v846, %v847
  %v849 = call i64 @llvm.fshl.i64(i64 %v843, i64 %v843, i64 7)
  %v850 = mul i64 %v849, 6364136223846793005
  %v851 = xor i64 %v850, %v848
  %v852 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 16), align 16
  %v853 = lshr i128 %v852, 64
  %v854 = trunc i128 %v853 to i64
  %v855 = trunc i128 %v852 to i64
  %v856 = xor i64 %v854, %v855
  %v857 = call i64 @llvm.fshl.i64(i64 %v851, i64 %v851, i64 7)
  %v858 = mul i64 %v857, 6364136223846793005
  %v859 = xor i64 %v858, %v856
  %v860 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 17), align 16
  %v861 = lshr i128 %v860, 64
  %v862 = trunc i128 %v861 to i64
  %v863 = trunc i128 %v860 to i64
  %v864 = xor i64 %v862, %v863
  %v865 = call i64 @llvm.fshl.i64(i64 %v859, i64 %v859, i64 7)
  %v866 = mul i64 %v865, 6364136223846793005
  %v867 = xor i64 %v866, %v864
  %v868 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 18), align 16
  %v869 = lshr i128 %v868, 64
  %v870 = trunc i128 %v869 to i64
  %v871 = trunc i128 %v868 to i64
  %v872 = xor i64 %v870, %v871
  %v873 = call i64 @llvm.fshl.i64(i64 %v867, i64 %v867, i64 7)
  %v874 = mul i64 %v873, 6364136223846793005
  %v875 = xor i64 %v874, %v872
  %v876 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 19), align 16
  %v877 = lshr i128 %v876, 64
  %v878 = trunc i128 %v877 to i64
  %v879 = trunc i128 %v876 to i64
  %v880 = xor i64 %v878, %v879
  %v881 = call i64 @llvm.fshl.i64(i64 %v875, i64 %v875, i64 7)
  %v882 = mul i64 %v881, 6364136223846793005
  %v883 = xor i64 %v882, %v880
  %v884 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 20), align 16
  %v885 = lshr i128 %v884, 64
  %v886 = trunc i128 %v885 to i64
  %v887 = trunc i128 %v884 to i64
  %v888 = xor i64 %v886, %v887
  %v889 = call i64 @llvm.fshl.i64(i64 %v883, i64 %v883, i64 7)
  %v890 = mul i64 %v889, 6364136223846793005
  %v891 = xor i64 %v890, %v888
  %v892 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 21), align 16
  %v893 = lshr i128 %v892, 64
  %v894 = trunc i128 %v893 to i64
  %v895 = trunc i128 %v892 to i64
  %v896 = xor i64 %v894, %v895
  %v897 = call i64 @llvm.fshl.i64(i64 %v891, i64 %v891, i64 7)
  %v898 = mul i64 %v897, 6364136223846793005
  %v899 = xor i64 %v898, %v896
  %v900 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 22), align 16
  %v901 = lshr i128 %v900, 64
  %v902 = trunc i128 %v901 to i64
  %v903 = trunc i128 %v900 to i64
  %v904 = xor i64 %v902, %v903
  %v905 = call i64 @llvm.fshl.i64(i64 %v899, i64 %v899, i64 7)
  %v906 = mul i64 %v905, 6364136223846793005
  %v907 = xor i64 %v906, %v904
  %v908 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 23), align 16
  %v909 = lshr i128 %v908, 64
  %v910 = trunc i128 %v909 to i64
  %v911 = trunc i128 %v908 to i64
  %v912 = xor i64 %v910, %v911
  %v913 = call i64 @llvm.fshl.i64(i64 %v907, i64 %v907, i64 7)
  %v914 = mul i64 %v913, 6364136223846793005
  %v915 = xor i64 %v914, %v912
  %v916 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 24), align 16
  %v917 = lshr i128 %v916, 64
  %v918 = trunc i128 %v917 to i64
  %v919 = trunc i128 %v916 to i64
  %v920 = xor i64 %v918, %v919
  %v921 = call i64 @llvm.fshl.i64(i64 %v915, i64 %v915, i64 7)
  %v922 = mul i64 %v921, 6364136223846793005
  %v923 = xor i64 %v922, %v920
  %v924 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 25), align 16
  %v925 = lshr i128 %v924, 64
  %v926 = trunc i128 %v925 to i64
  %v927 = trunc i128 %v924 to i64
  %v928 = xor i64 %v926, %v927
  %v929 = call i64 @llvm.fshl.i64(i64 %v923, i64 %v923, i64 7)
  %v930 = mul i64 %v929, 6364136223846793005
  %v931 = xor i64 %v930, %v928
  %v932 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 26), align 16
  %v933 = lshr i128 %v932, 64
  %v934 = trunc i128 %v933 to i64
  %v935 = trunc i128 %v932 to i64
  %v936 = xor i64 %v934, %v935
  %v937 = call i64 @llvm.fshl.i64(i64 %v931, i64 %v931, i64 7)
  %v938 = mul i64 %v937, 6364136223846793005
  %v939 = xor i64 %v938, %v936
  %v940 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 27), align 16
  %v941 = lshr i128 %v940, 64
  %v942 = trunc i128 %v941 to i64
  %v943 = trunc i128 %v940 to i64
  %v944 = xor i64 %v942, %v943
  %v945 = call i64 @llvm.fshl.i64(i64 %v939, i64 %v939, i64 7)
  %v946 = mul i64 %v945, 6364136223846793005
  %v947 = xor i64 %v946, %v944
  %v948 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 28), align 16
  %v949 = lshr i128 %v948, 64
  %v950 = trunc i128 %v949 to i64
  %v951 = trunc i128 %v948 to i64
  %v952 = xor i64 %v950, %v951
  %v953 = call i64 @llvm.fshl.i64(i64 %v947, i64 %v947, i64 7)
  %v954 = mul i64 %v953, 6364136223846793005
  %v955 = xor i64 %v954, %v952
  %v956 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 29), align 16
  %v957 = lshr i128 %v956, 64
  %v958 = trunc i128 %v957 to i64
  %v959 = trunc i128 %v956 to i64
  %v960 = xor i64 %v958, %v959
  %v961 = call i64 @llvm.fshl.i64(i64 %v955, i64 %v955, i64 7)
  %v962 = mul i64 %v961, 6364136223846793005
  %v963 = xor i64 %v962, %v960
  %v964 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 30), align 16
  %v965 = lshr i128 %v964, 64
  %v966 = trunc i128 %v965 to i64
  %v967 = trunc i128 %v964 to i64
  %v968 = xor i64 %v966, %v967
  %v969 = call i64 @llvm.fshl.i64(i64 %v963, i64 %v963, i64 7)
  %v970 = mul i64 %v969, 6364136223846793005
  %v971 = xor i64 %v970, %v968
  %v972 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 31), align 16
  %v973 = lshr i128 %v972, 64
  %v974 = trunc i128 %v973 to i64
  %v975 = trunc i128 %v972 to i64
  %v976 = xor i64 %v974, %v975
  %v977 = call i64 @llvm.fshl.i64(i64 %v971, i64 %v971, i64 7)
  %v978 = mul i64 %v977, 6364136223846793005
  %v979 = xor i64 %v978, %v976
  %v980 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 32), align 16
  %v981 = lshr i128 %v980, 64
  %v982 = trunc i128 %v981 to i64
  %v983 = trunc i128 %v980 to i64
  %v984 = xor i64 %v982, %v983
  %v985 = call i64 @llvm.fshl.i64(i64 %v979, i64 %v979, i64 7)
  %v986 = mul i64 %v985, 6364136223846793005
  %v987 = xor i64 %v986, %v984
  %v988 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 33), align 16
  %v989 = lshr i128 %v988, 64
  %v990 = trunc i128 %v989 to i64
  %v991 = trunc i128 %v988 to i64
  %v992 = xor i64 %v990, %v991
  %v993 = call i64 @llvm.fshl.i64(i64 %v987, i64 %v987, i64 7)
  %v994 = mul i64 %v993, 6364136223846793005
  %v995 = xor i64 %v994, %v992
  %v996 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 34), align 16
  %v997 = lshr i128 %v996, 64
  %v998 = trunc i128 %v997 to i64
  %v999 = trunc i128 %v996 to i64
  %v1000 = xor i64 %v998, %v999
  %v1001 = call i64 @llvm.fshl.i64(i64 %v995, i64 %v995, i64 7)
  %v1002 = mul i64 %v1001, 6364136223846793005
  %v1003 = xor i64 %v1002, %v1000
  %v1004 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 35), align 16
  %v1005 = lshr i128 %v1004, 64
  %v1006 = trunc i128 %v1005 to i64
  %v1007 = trunc i128 %v1004 to i64
  %v1008 = xor i64 %v1006, %v1007
  %v1009 = call i64 @llvm.fshl.i64(i64 %v1003, i64 %v1003, i64 7)
  %v1010 = mul i64 %v1009, 6364136223846793005
  %v1011 = xor i64 %v1010, %v1008
  %v1012 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 36), align 16
  %v1013 = lshr i128 %v1012, 64
  %v1014 = trunc i128 %v1013 to i64
  %v1015 = trunc i128 %v1012 to i64
  %v1016 = xor i64 %v1014, %v1015
  %v1017 = call i64 @llvm.fshl.i64(i64 %v1011, i64 %v1011, i64 7)
  %v1018 = mul i64 %v1017, 6364136223846793005
  %v1019 = xor i64 %v1018, %v1016
  %v1020 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 37), align 16
  %v1021 = lshr i128 %v1020, 64
  %v1022 = trunc i128 %v1021 to i64
  %v1023 = trunc i128 %v1020 to i64
  %v1024 = xor i64 %v1022, %v1023
  %v1025 = call i64 @llvm.fshl.i64(i64 %v1019, i64 %v1019, i64 7)
  %v1026 = mul i64 %v1025, 6364136223846793005
  %v1027 = xor i64 %v1026, %v1024
  %v1028 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 38), align 16
  %v1029 = lshr i128 %v1028, 64
  %v1030 = trunc i128 %v1029 to i64
  %v1031 = trunc i128 %v1028 to i64
  %v1032 = xor i64 %v1030, %v1031
  %v1033 = call i64 @llvm.fshl.i64(i64 %v1027, i64 %v1027, i64 7)
  %v1034 = mul i64 %v1033, 6364136223846793005
  %v1035 = xor i64 %v1034, %v1032
  %v1036 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 39), align 16
  %v1037 = lshr i128 %v1036, 64
  %v1038 = trunc i128 %v1037 to i64
  %v1039 = trunc i128 %v1036 to i64
  %v1040 = xor i64 %v1038, %v1039
  %v1041 = call i64 @llvm.fshl.i64(i64 %v1035, i64 %v1035, i64 7)
  %v1042 = mul i64 %v1041, 6364136223846793005
  %v1043 = xor i64 %v1042, %v1040
  %v1044 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 40), align 16
  %v1045 = lshr i128 %v1044, 64
  %v1046 = trunc i128 %v1045 to i64
  %v1047 = trunc i128 %v1044 to i64
  %v1048 = xor i64 %v1046, %v1047
  %v1049 = call i64 @llvm.fshl.i64(i64 %v1043, i64 %v1043, i64 7)
  %v1050 = mul i64 %v1049, 6364136223846793005
  %v1051 = xor i64 %v1050, %v1048
  %v1052 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 41), align 16
  %v1053 = lshr i128 %v1052, 64
  %v1054 = trunc i128 %v1053 to i64
  %v1055 = trunc i128 %v1052 to i64
  %v1056 = xor i64 %v1054, %v1055
  %v1057 = call i64 @llvm.fshl.i64(i64 %v1051, i64 %v1051, i64 7)
  %v1058 = mul i64 %v1057, 6364136223846793005
  %v1059 = xor i64 %v1058, %v1056
  %v1060 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 42), align 16
  %v1061 = lshr i128 %v1060, 64
  %v1062 = trunc i128 %v1061 to i64
  %v1063 = trunc i128 %v1060 to i64
  %v1064 = xor i64 %v1062, %v1063
  %v1065 = call i64 @llvm.fshl.i64(i64 %v1059, i64 %v1059, i64 7)
  %v1066 = mul i64 %v1065, 6364136223846793005
  %v1067 = xor i64 %v1066, %v1064
  %v1068 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 43), align 16
  %v1069 = lshr i128 %v1068, 64
  %v1070 = trunc i128 %v1069 to i64
  %v1071 = trunc i128 %v1068 to i64
  %v1072 = xor i64 %v1070, %v1071
  %v1073 = call i64 @llvm.fshl.i64(i64 %v1067, i64 %v1067, i64 7)
  %v1074 = mul i64 %v1073, 6364136223846793005
  %v1075 = xor i64 %v1074, %v1072
  %v1076 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 44), align 16
  %v1077 = lshr i128 %v1076, 64
  %v1078 = trunc i128 %v1077 to i64
  %v1079 = trunc i128 %v1076 to i64
  %v1080 = xor i64 %v1078, %v1079
  %v1081 = call i64 @llvm.fshl.i64(i64 %v1075, i64 %v1075, i64 7)
  %v1082 = mul i64 %v1081, 6364136223846793005
  %v1083 = xor i64 %v1082, %v1080
  %v1084 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 45), align 16
  %v1085 = lshr i128 %v1084, 64
  %v1086 = trunc i128 %v1085 to i64
  %v1087 = trunc i128 %v1084 to i64
  %v1088 = xor i64 %v1086, %v1087
  %v1089 = call i64 @llvm.fshl.i64(i64 %v1083, i64 %v1083, i64 7)
  %v1090 = mul i64 %v1089, 6364136223846793005
  %v1091 = xor i64 %v1090, %v1088
  %v1092 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 46), align 16
  %v1093 = lshr i128 %v1092, 64
  %v1094 = trunc i128 %v1093 to i64
  %v1095 = trunc i128 %v1092 to i64
  %v1096 = xor i64 %v1094, %v1095
  %v1097 = call i64 @llvm.fshl.i64(i64 %v1091, i64 %v1091, i64 7)
  %v1098 = mul i64 %v1097, 6364136223846793005
  %v1099 = xor i64 %v1098, %v1096
  %v1100 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 47), align 16
  %v1101 = lshr i128 %v1100, 64
  %v1102 = trunc i128 %v1101 to i64
  %v1103 = trunc i128 %v1100 to i64
  %v1104 = xor i64 %v1102, %v1103
  %v1105 = call i64 @llvm.fshl.i64(i64 %v1099, i64 %v1099, i64 7)
  %v1106 = mul i64 %v1105, 6364136223846793005
  %v1107 = xor i64 %v1106, %v1104
  %v1108 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 48), align 16
  %v1109 = lshr i128 %v1108, 64
  %v1110 = trunc i128 %v1109 to i64
  %v1111 = trunc i128 %v1108 to i64
  %v1112 = xor i64 %v1110, %v1111
  %v1113 = call i64 @llvm.fshl.i64(i64 %v1107, i64 %v1107, i64 7)
  %v1114 = mul i64 %v1113, 6364136223846793005
  %v1115 = xor i64 %v1114, %v1112
  %v1116 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 49), align 16
  %v1117 = lshr i128 %v1116, 64
  %v1118 = trunc i128 %v1117 to i64
  %v1119 = trunc i128 %v1116 to i64
  %v1120 = xor i64 %v1118, %v1119
  %v1121 = call i64 @llvm.fshl.i64(i64 %v1115, i64 %v1115, i64 7)
  %v1122 = mul i64 %v1121, 6364136223846793005
  %v1123 = xor i64 %v1122, %v1120
  %v1124 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 50), align 16
  %v1125 = lshr i128 %v1124, 64
  %v1126 = trunc i128 %v1125 to i64
  %v1127 = trunc i128 %v1124 to i64
  %v1128 = xor i64 %v1126, %v1127
  %v1129 = call i64 @llvm.fshl.i64(i64 %v1123, i64 %v1123, i64 7)
  %v1130 = mul i64 %v1129, 6364136223846793005
  %v1131 = xor i64 %v1130, %v1128
  %v1132 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 51), align 16
  %v1133 = lshr i128 %v1132, 64
  %v1134 = trunc i128 %v1133 to i64
  %v1135 = trunc i128 %v1132 to i64
  %v1136 = xor i64 %v1134, %v1135
  %v1137 = call i64 @llvm.fshl.i64(i64 %v1131, i64 %v1131, i64 7)
  %v1138 = mul i64 %v1137, 6364136223846793005
  %v1139 = xor i64 %v1138, %v1136
  %v1140 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 52), align 16
  %v1141 = lshr i128 %v1140, 64
  %v1142 = trunc i128 %v1141 to i64
  %v1143 = trunc i128 %v1140 to i64
  %v1144 = xor i64 %v1142, %v1143
  %v1145 = call i64 @llvm.fshl.i64(i64 %v1139, i64 %v1139, i64 7)
  %v1146 = mul i64 %v1145, 6364136223846793005
  %v1147 = xor i64 %v1146, %v1144
  %v1148 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 53), align 16
  %v1149 = lshr i128 %v1148, 64
  %v1150 = trunc i128 %v1149 to i64
  %v1151 = trunc i128 %v1148 to i64
  %v1152 = xor i64 %v1150, %v1151
  %v1153 = call i64 @llvm.fshl.i64(i64 %v1147, i64 %v1147, i64 7)
  %v1154 = mul i64 %v1153, 6364136223846793005
  %v1155 = xor i64 %v1154, %v1152
  %v1156 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 54), align 16
  %v1157 = lshr i128 %v1156, 64
  %v1158 = trunc i128 %v1157 to i64
  %v1159 = trunc i128 %v1156 to i64
  %v1160 = xor i64 %v1158, %v1159
  %v1161 = call i64 @llvm.fshl.i64(i64 %v1155, i64 %v1155, i64 7)
  %v1162 = mul i64 %v1161, 6364136223846793005
  %v1163 = xor i64 %v1162, %v1160
  %v1164 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 55), align 16
  %v1165 = lshr i128 %v1164, 64
  %v1166 = trunc i128 %v1165 to i64
  %v1167 = trunc i128 %v1164 to i64
  %v1168 = xor i64 %v1166, %v1167
  %v1169 = call i64 @llvm.fshl.i64(i64 %v1163, i64 %v1163, i64 7)
  %v1170 = mul i64 %v1169, 6364136223846793005
  %v1171 = xor i64 %v1170, %v1168
  %v1172 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 56), align 16
  %v1173 = lshr i128 %v1172, 64
  %v1174 = trunc i128 %v1173 to i64
  %v1175 = trunc i128 %v1172 to i64
  %v1176 = xor i64 %v1174, %v1175
  %v1177 = call i64 @llvm.fshl.i64(i64 %v1171, i64 %v1171, i64 7)
  %v1178 = mul i64 %v1177, 6364136223846793005
  %v1179 = xor i64 %v1178, %v1176
  %v1180 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 57), align 16
  %v1181 = lshr i128 %v1180, 64
  %v1182 = trunc i128 %v1181 to i64
  %v1183 = trunc i128 %v1180 to i64
  %v1184 = xor i64 %v1182, %v1183
  %v1185 = call i64 @llvm.fshl.i64(i64 %v1179, i64 %v1179, i64 7)
  %v1186 = mul i64 %v1185, 6364136223846793005
  %v1187 = xor i64 %v1186, %v1184
  %v1188 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 58), align 16
  %v1189 = lshr i128 %v1188, 64
  %v1190 = trunc i128 %v1189 to i64
  %v1191 = trunc i128 %v1188 to i64
  %v1192 = xor i64 %v1190, %v1191
  %v1193 = call i64 @llvm.fshl.i64(i64 %v1187, i64 %v1187, i64 7)
  %v1194 = mul i64 %v1193, 6364136223846793005
  %v1195 = xor i64 %v1194, %v1192
  %v1196 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 59), align 16
  %v1197 = lshr i128 %v1196, 64
  %v1198 = trunc i128 %v1197 to i64
  %v1199 = trunc i128 %v1196 to i64
  %v1200 = xor i64 %v1198, %v1199
  %v1201 = call i64 @llvm.fshl.i64(i64 %v1195, i64 %v1195, i64 7)
  %v1202 = mul i64 %v1201, 6364136223846793005
  %v1203 = xor i64 %v1202, %v1200
  %v1204 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 60), align 16
  %v1205 = lshr i128 %v1204, 64
  %v1206 = trunc i128 %v1205 to i64
  %v1207 = trunc i128 %v1204 to i64
  %v1208 = xor i64 %v1206, %v1207
  %v1209 = call i64 @llvm.fshl.i64(i64 %v1203, i64 %v1203, i64 7)
  %v1210 = mul i64 %v1209, 6364136223846793005
  %v1211 = xor i64 %v1210, %v1208
  %v1212 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 61), align 16
  %v1213 = lshr i128 %v1212, 64
  %v1214 = trunc i128 %v1213 to i64
  %v1215 = trunc i128 %v1212 to i64
  %v1216 = xor i64 %v1214, %v1215
  %v1217 = call i64 @llvm.fshl.i64(i64 %v1211, i64 %v1211, i64 7)
  %v1218 = mul i64 %v1217, 6364136223846793005
  %v1219 = xor i64 %v1218, %v1216
  %v1220 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 62), align 16
  %v1221 = lshr i128 %v1220, 64
  %v1222 = trunc i128 %v1221 to i64
  %v1223 = trunc i128 %v1220 to i64
  %v1224 = xor i64 %v1222, %v1223
  %v1225 = call i64 @llvm.fshl.i64(i64 %v1219, i64 %v1219, i64 7)
  %v1226 = mul i64 %v1225, 6364136223846793005
  %v1227 = xor i64 %v1226, %v1224
  %v1228 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 63), align 16
  %v1229 = lshr i128 %v1228, 64
  %v1230 = trunc i128 %v1229 to i64
  %v1231 = trunc i128 %v1228 to i64
  %v1232 = xor i64 %v1230, %v1231
  %v1233 = call i64 @llvm.fshl.i64(i64 %v1227, i64 %v1227, i64 7)
  %v1234 = mul i64 %v1233, 6364136223846793005
  %v1235 = xor i64 %v1234, %v1232
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1235)
  %v1236 = load i32, ptr @g1, align 4
  %v1237 = zext i32 %v1236 to i64
  %v1238 = call i64 @llvm.fshl.i64(i64 %v1235, i64 %v1235, i64 7)
  %v1239 = mul i64 %v1238, 6364136223846793005
  %v1240 = xor i64 %v1239, %v1237
  %v1241 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 1), align 4
  %v1242 = zext i32 %v1241 to i64
  %v1243 = call i64 @llvm.fshl.i64(i64 %v1240, i64 %v1240, i64 7)
  %v1244 = mul i64 %v1243, 6364136223846793005
  %v1245 = xor i64 %v1244, %v1242
  %v1246 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 2), align 4
  %v1247 = zext i32 %v1246 to i64
  %v1248 = call i64 @llvm.fshl.i64(i64 %v1245, i64 %v1245, i64 7)
  %v1249 = mul i64 %v1248, 6364136223846793005
  %v1250 = xor i64 %v1249, %v1247
  %v1251 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 3), align 4
  %v1252 = zext i32 %v1251 to i64
  %v1253 = call i64 @llvm.fshl.i64(i64 %v1250, i64 %v1250, i64 7)
  %v1254 = mul i64 %v1253, 6364136223846793005
  %v1255 = xor i64 %v1254, %v1252
  %v1256 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 4), align 4
  %v1257 = zext i32 %v1256 to i64
  %v1258 = call i64 @llvm.fshl.i64(i64 %v1255, i64 %v1255, i64 7)
  %v1259 = mul i64 %v1258, 6364136223846793005
  %v1260 = xor i64 %v1259, %v1257
  %v1261 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 5), align 4
  %v1262 = zext i32 %v1261 to i64
  %v1263 = call i64 @llvm.fshl.i64(i64 %v1260, i64 %v1260, i64 7)
  %v1264 = mul i64 %v1263, 6364136223846793005
  %v1265 = xor i64 %v1264, %v1262
  %v1266 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 6), align 4
  %v1267 = zext i32 %v1266 to i64
  %v1268 = call i64 @llvm.fshl.i64(i64 %v1265, i64 %v1265, i64 7)
  %v1269 = mul i64 %v1268, 6364136223846793005
  %v1270 = xor i64 %v1269, %v1267
  %v1271 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 7), align 4
  %v1272 = zext i32 %v1271 to i64
  %v1273 = call i64 @llvm.fshl.i64(i64 %v1270, i64 %v1270, i64 7)
  %v1274 = mul i64 %v1273, 6364136223846793005
  %v1275 = xor i64 %v1274, %v1272
  %v1276 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 8), align 4
  %v1277 = zext i32 %v1276 to i64
  %v1278 = call i64 @llvm.fshl.i64(i64 %v1275, i64 %v1275, i64 7)
  %v1279 = mul i64 %v1278, 6364136223846793005
  %v1280 = xor i64 %v1279, %v1277
  %v1281 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 9), align 4
  %v1282 = zext i32 %v1281 to i64
  %v1283 = call i64 @llvm.fshl.i64(i64 %v1280, i64 %v1280, i64 7)
  %v1284 = mul i64 %v1283, 6364136223846793005
  %v1285 = xor i64 %v1284, %v1282
  %v1286 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 10), align 4
  %v1287 = zext i32 %v1286 to i64
  %v1288 = call i64 @llvm.fshl.i64(i64 %v1285, i64 %v1285, i64 7)
  %v1289 = mul i64 %v1288, 6364136223846793005
  %v1290 = xor i64 %v1289, %v1287
  %v1291 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 11), align 4
  %v1292 = zext i32 %v1291 to i64
  %v1293 = call i64 @llvm.fshl.i64(i64 %v1290, i64 %v1290, i64 7)
  %v1294 = mul i64 %v1293, 6364136223846793005
  %v1295 = xor i64 %v1294, %v1292
  %v1296 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 12), align 4
  %v1297 = zext i32 %v1296 to i64
  %v1298 = call i64 @llvm.fshl.i64(i64 %v1295, i64 %v1295, i64 7)
  %v1299 = mul i64 %v1298, 6364136223846793005
  %v1300 = xor i64 %v1299, %v1297
  %v1301 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 13), align 4
  %v1302 = zext i32 %v1301 to i64
  %v1303 = call i64 @llvm.fshl.i64(i64 %v1300, i64 %v1300, i64 7)
  %v1304 = mul i64 %v1303, 6364136223846793005
  %v1305 = xor i64 %v1304, %v1302
  %v1306 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 14), align 4
  %v1307 = zext i32 %v1306 to i64
  %v1308 = call i64 @llvm.fshl.i64(i64 %v1305, i64 %v1305, i64 7)
  %v1309 = mul i64 %v1308, 6364136223846793005
  %v1310 = xor i64 %v1309, %v1307
  %v1311 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 15), align 4
  %v1312 = zext i32 %v1311 to i64
  %v1313 = call i64 @llvm.fshl.i64(i64 %v1310, i64 %v1310, i64 7)
  %v1314 = mul i64 %v1313, 6364136223846793005
  %v1315 = xor i64 %v1314, %v1312
  %v1316 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 16), align 4
  %v1317 = zext i32 %v1316 to i64
  %v1318 = call i64 @llvm.fshl.i64(i64 %v1315, i64 %v1315, i64 7)
  %v1319 = mul i64 %v1318, 6364136223846793005
  %v1320 = xor i64 %v1319, %v1317
  %v1321 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 17), align 4
  %v1322 = zext i32 %v1321 to i64
  %v1323 = call i64 @llvm.fshl.i64(i64 %v1320, i64 %v1320, i64 7)
  %v1324 = mul i64 %v1323, 6364136223846793005
  %v1325 = xor i64 %v1324, %v1322
  %v1326 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 18), align 4
  %v1327 = zext i32 %v1326 to i64
  %v1328 = call i64 @llvm.fshl.i64(i64 %v1325, i64 %v1325, i64 7)
  %v1329 = mul i64 %v1328, 6364136223846793005
  %v1330 = xor i64 %v1329, %v1327
  %v1331 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 19), align 4
  %v1332 = zext i32 %v1331 to i64
  %v1333 = call i64 @llvm.fshl.i64(i64 %v1330, i64 %v1330, i64 7)
  %v1334 = mul i64 %v1333, 6364136223846793005
  %v1335 = xor i64 %v1334, %v1332
  %v1336 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 20), align 4
  %v1337 = zext i32 %v1336 to i64
  %v1338 = call i64 @llvm.fshl.i64(i64 %v1335, i64 %v1335, i64 7)
  %v1339 = mul i64 %v1338, 6364136223846793005
  %v1340 = xor i64 %v1339, %v1337
  %v1341 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 21), align 4
  %v1342 = zext i32 %v1341 to i64
  %v1343 = call i64 @llvm.fshl.i64(i64 %v1340, i64 %v1340, i64 7)
  %v1344 = mul i64 %v1343, 6364136223846793005
  %v1345 = xor i64 %v1344, %v1342
  %v1346 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 22), align 4
  %v1347 = zext i32 %v1346 to i64
  %v1348 = call i64 @llvm.fshl.i64(i64 %v1345, i64 %v1345, i64 7)
  %v1349 = mul i64 %v1348, 6364136223846793005
  %v1350 = xor i64 %v1349, %v1347
  %v1351 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 23), align 4
  %v1352 = zext i32 %v1351 to i64
  %v1353 = call i64 @llvm.fshl.i64(i64 %v1350, i64 %v1350, i64 7)
  %v1354 = mul i64 %v1353, 6364136223846793005
  %v1355 = xor i64 %v1354, %v1352
  %v1356 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 24), align 4
  %v1357 = zext i32 %v1356 to i64
  %v1358 = call i64 @llvm.fshl.i64(i64 %v1355, i64 %v1355, i64 7)
  %v1359 = mul i64 %v1358, 6364136223846793005
  %v1360 = xor i64 %v1359, %v1357
  %v1361 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 25), align 4
  %v1362 = zext i32 %v1361 to i64
  %v1363 = call i64 @llvm.fshl.i64(i64 %v1360, i64 %v1360, i64 7)
  %v1364 = mul i64 %v1363, 6364136223846793005
  %v1365 = xor i64 %v1364, %v1362
  %v1366 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 26), align 4
  %v1367 = zext i32 %v1366 to i64
  %v1368 = call i64 @llvm.fshl.i64(i64 %v1365, i64 %v1365, i64 7)
  %v1369 = mul i64 %v1368, 6364136223846793005
  %v1370 = xor i64 %v1369, %v1367
  %v1371 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 27), align 4
  %v1372 = zext i32 %v1371 to i64
  %v1373 = call i64 @llvm.fshl.i64(i64 %v1370, i64 %v1370, i64 7)
  %v1374 = mul i64 %v1373, 6364136223846793005
  %v1375 = xor i64 %v1374, %v1372
  %v1376 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 28), align 4
  %v1377 = zext i32 %v1376 to i64
  %v1378 = call i64 @llvm.fshl.i64(i64 %v1375, i64 %v1375, i64 7)
  %v1379 = mul i64 %v1378, 6364136223846793005
  %v1380 = xor i64 %v1379, %v1377
  %v1381 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 29), align 4
  %v1382 = zext i32 %v1381 to i64
  %v1383 = call i64 @llvm.fshl.i64(i64 %v1380, i64 %v1380, i64 7)
  %v1384 = mul i64 %v1383, 6364136223846793005
  %v1385 = xor i64 %v1384, %v1382
  %v1386 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 30), align 4
  %v1387 = zext i32 %v1386 to i64
  %v1388 = call i64 @llvm.fshl.i64(i64 %v1385, i64 %v1385, i64 7)
  %v1389 = mul i64 %v1388, 6364136223846793005
  %v1390 = xor i64 %v1389, %v1387
  %v1391 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 31), align 4
  %v1392 = zext i32 %v1391 to i64
  %v1393 = call i64 @llvm.fshl.i64(i64 %v1390, i64 %v1390, i64 7)
  %v1394 = mul i64 %v1393, 6364136223846793005
  %v1395 = xor i64 %v1394, %v1392
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1395)
  %v1396 = load i1, ptr @g2, align 1
  %v1397 = sext i1 %v1396 to i64
  %v1398 = call i64 @llvm.fshl.i64(i64 %v1395, i64 %v1395, i64 7)
  %v1399 = mul i64 %v1398, 6364136223846793005
  %v1400 = xor i64 %v1399, %v1397
  %v1401 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g2, i64 0, i64 1), align 1
  %v1402 = sext i1 %v1401 to i64
  %v1403 = call i64 @llvm.fshl.i64(i64 %v1400, i64 %v1400, i64 7)
  %v1404 = mul i64 %v1403, 6364136223846793005
  %v1405 = xor i64 %v1404, %v1402
  %v1406 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g2, i64 0, i64 2), align 1
  %v1407 = sext i1 %v1406 to i64
  %v1408 = call i64 @llvm.fshl.i64(i64 %v1405, i64 %v1405, i64 7)
  %v1409 = mul i64 %v1408, 6364136223846793005
  %v1410 = xor i64 %v1409, %v1407
  %v1411 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g2, i64 0, i64 3), align 1
  %v1412 = sext i1 %v1411 to i64
  %v1413 = call i64 @llvm.fshl.i64(i64 %v1410, i64 %v1410, i64 7)
  %v1414 = mul i64 %v1413, 6364136223846793005
  %v1415 = xor i64 %v1414, %v1412
  %v1416 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g2, i64 0, i64 4), align 1
  %v1417 = sext i1 %v1416 to i64
  %v1418 = call i64 @llvm.fshl.i64(i64 %v1415, i64 %v1415, i64 7)
  %v1419 = mul i64 %v1418, 6364136223846793005
  %v1420 = xor i64 %v1419, %v1417
  %v1421 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g2, i64 0, i64 5), align 1
  %v1422 = sext i1 %v1421 to i64
  %v1423 = call i64 @llvm.fshl.i64(i64 %v1420, i64 %v1420, i64 7)
  %v1424 = mul i64 %v1423, 6364136223846793005
  %v1425 = xor i64 %v1424, %v1422
  %v1426 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g2, i64 0, i64 6), align 1
  %v1427 = sext i1 %v1426 to i64
  %v1428 = call i64 @llvm.fshl.i64(i64 %v1425, i64 %v1425, i64 7)
  %v1429 = mul i64 %v1428, 6364136223846793005
  %v1430 = xor i64 %v1429, %v1427
  %v1431 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g2, i64 0, i64 7), align 1
  %v1432 = sext i1 %v1431 to i64
  %v1433 = call i64 @llvm.fshl.i64(i64 %v1430, i64 %v1430, i64 7)
  %v1434 = mul i64 %v1433, 6364136223846793005
  %v1435 = xor i64 %v1434, %v1432
  %11 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1435)
  %v1436 = load i1, ptr @g3, align 1
  %v1437 = sext i1 %v1436 to i64
  %v1438 = call i64 @llvm.fshl.i64(i64 %v1435, i64 %v1435, i64 7)
  %v1439 = mul i64 %v1438, 6364136223846793005
  %v1440 = xor i64 %v1439, %v1437
  %v1441 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 1), align 1
  %v1442 = sext i1 %v1441 to i64
  %v1443 = call i64 @llvm.fshl.i64(i64 %v1440, i64 %v1440, i64 7)
  %v1444 = mul i64 %v1443, 6364136223846793005
  %v1445 = xor i64 %v1444, %v1442
  %v1446 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 2), align 1
  %v1447 = sext i1 %v1446 to i64
  %v1448 = call i64 @llvm.fshl.i64(i64 %v1445, i64 %v1445, i64 7)
  %v1449 = mul i64 %v1448, 6364136223846793005
  %v1450 = xor i64 %v1449, %v1447
  %v1451 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 3), align 1
  %v1452 = sext i1 %v1451 to i64
  %v1453 = call i64 @llvm.fshl.i64(i64 %v1450, i64 %v1450, i64 7)
  %v1454 = mul i64 %v1453, 6364136223846793005
  %v1455 = xor i64 %v1454, %v1452
  %v1456 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 4), align 1
  %v1457 = sext i1 %v1456 to i64
  %v1458 = call i64 @llvm.fshl.i64(i64 %v1455, i64 %v1455, i64 7)
  %v1459 = mul i64 %v1458, 6364136223846793005
  %v1460 = xor i64 %v1459, %v1457
  %v1461 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 5), align 1
  %v1462 = sext i1 %v1461 to i64
  %v1463 = call i64 @llvm.fshl.i64(i64 %v1460, i64 %v1460, i64 7)
  %v1464 = mul i64 %v1463, 6364136223846793005
  %v1465 = xor i64 %v1464, %v1462
  %v1466 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 6), align 1
  %v1467 = sext i1 %v1466 to i64
  %v1468 = call i64 @llvm.fshl.i64(i64 %v1465, i64 %v1465, i64 7)
  %v1469 = mul i64 %v1468, 6364136223846793005
  %v1470 = xor i64 %v1469, %v1467
  %v1471 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 7), align 1
  %v1472 = sext i1 %v1471 to i64
  %v1473 = call i64 @llvm.fshl.i64(i64 %v1470, i64 %v1470, i64 7)
  %v1474 = mul i64 %v1473, 6364136223846793005
  %v1475 = xor i64 %v1474, %v1472
  %v1476 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 8), align 1
  %v1477 = sext i1 %v1476 to i64
  %v1478 = call i64 @llvm.fshl.i64(i64 %v1475, i64 %v1475, i64 7)
  %v1479 = mul i64 %v1478, 6364136223846793005
  %v1480 = xor i64 %v1479, %v1477
  %v1481 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 9), align 1
  %v1482 = sext i1 %v1481 to i64
  %v1483 = call i64 @llvm.fshl.i64(i64 %v1480, i64 %v1480, i64 7)
  %v1484 = mul i64 %v1483, 6364136223846793005
  %v1485 = xor i64 %v1484, %v1482
  %v1486 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 10), align 1
  %v1487 = sext i1 %v1486 to i64
  %v1488 = call i64 @llvm.fshl.i64(i64 %v1485, i64 %v1485, i64 7)
  %v1489 = mul i64 %v1488, 6364136223846793005
  %v1490 = xor i64 %v1489, %v1487
  %v1491 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 11), align 1
  %v1492 = sext i1 %v1491 to i64
  %v1493 = call i64 @llvm.fshl.i64(i64 %v1490, i64 %v1490, i64 7)
  %v1494 = mul i64 %v1493, 6364136223846793005
  %v1495 = xor i64 %v1494, %v1492
  %v1496 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 12), align 1
  %v1497 = sext i1 %v1496 to i64
  %v1498 = call i64 @llvm.fshl.i64(i64 %v1495, i64 %v1495, i64 7)
  %v1499 = mul i64 %v1498, 6364136223846793005
  %v1500 = xor i64 %v1499, %v1497
  %v1501 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 13), align 1
  %v1502 = sext i1 %v1501 to i64
  %v1503 = call i64 @llvm.fshl.i64(i64 %v1500, i64 %v1500, i64 7)
  %v1504 = mul i64 %v1503, 6364136223846793005
  %v1505 = xor i64 %v1504, %v1502
  %v1506 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 14), align 1
  %v1507 = sext i1 %v1506 to i64
  %v1508 = call i64 @llvm.fshl.i64(i64 %v1505, i64 %v1505, i64 7)
  %v1509 = mul i64 %v1508, 6364136223846793005
  %v1510 = xor i64 %v1509, %v1507
  %v1511 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 15), align 1
  %v1512 = sext i1 %v1511 to i64
  %v1513 = call i64 @llvm.fshl.i64(i64 %v1510, i64 %v1510, i64 7)
  %v1514 = mul i64 %v1513, 6364136223846793005
  %v1515 = xor i64 %v1514, %v1512
  %v1516 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 16), align 1
  %v1517 = sext i1 %v1516 to i64
  %v1518 = call i64 @llvm.fshl.i64(i64 %v1515, i64 %v1515, i64 7)
  %v1519 = mul i64 %v1518, 6364136223846793005
  %v1520 = xor i64 %v1519, %v1517
  %v1521 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 17), align 1
  %v1522 = sext i1 %v1521 to i64
  %v1523 = call i64 @llvm.fshl.i64(i64 %v1520, i64 %v1520, i64 7)
  %v1524 = mul i64 %v1523, 6364136223846793005
  %v1525 = xor i64 %v1524, %v1522
  %v1526 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 18), align 1
  %v1527 = sext i1 %v1526 to i64
  %v1528 = call i64 @llvm.fshl.i64(i64 %v1525, i64 %v1525, i64 7)
  %v1529 = mul i64 %v1528, 6364136223846793005
  %v1530 = xor i64 %v1529, %v1527
  %v1531 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 19), align 1
  %v1532 = sext i1 %v1531 to i64
  %v1533 = call i64 @llvm.fshl.i64(i64 %v1530, i64 %v1530, i64 7)
  %v1534 = mul i64 %v1533, 6364136223846793005
  %v1535 = xor i64 %v1534, %v1532
  %v1536 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 20), align 1
  %v1537 = sext i1 %v1536 to i64
  %v1538 = call i64 @llvm.fshl.i64(i64 %v1535, i64 %v1535, i64 7)
  %v1539 = mul i64 %v1538, 6364136223846793005
  %v1540 = xor i64 %v1539, %v1537
  %v1541 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 21), align 1
  %v1542 = sext i1 %v1541 to i64
  %v1543 = call i64 @llvm.fshl.i64(i64 %v1540, i64 %v1540, i64 7)
  %v1544 = mul i64 %v1543, 6364136223846793005
  %v1545 = xor i64 %v1544, %v1542
  %v1546 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 22), align 1
  %v1547 = sext i1 %v1546 to i64
  %v1548 = call i64 @llvm.fshl.i64(i64 %v1545, i64 %v1545, i64 7)
  %v1549 = mul i64 %v1548, 6364136223846793005
  %v1550 = xor i64 %v1549, %v1547
  %v1551 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 23), align 1
  %v1552 = sext i1 %v1551 to i64
  %v1553 = call i64 @llvm.fshl.i64(i64 %v1550, i64 %v1550, i64 7)
  %v1554 = mul i64 %v1553, 6364136223846793005
  %v1555 = xor i64 %v1554, %v1552
  %v1556 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 24), align 1
  %v1557 = sext i1 %v1556 to i64
  %v1558 = call i64 @llvm.fshl.i64(i64 %v1555, i64 %v1555, i64 7)
  %v1559 = mul i64 %v1558, 6364136223846793005
  %v1560 = xor i64 %v1559, %v1557
  %v1561 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 25), align 1
  %v1562 = sext i1 %v1561 to i64
  %v1563 = call i64 @llvm.fshl.i64(i64 %v1560, i64 %v1560, i64 7)
  %v1564 = mul i64 %v1563, 6364136223846793005
  %v1565 = xor i64 %v1564, %v1562
  %v1566 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 26), align 1
  %v1567 = sext i1 %v1566 to i64
  %v1568 = call i64 @llvm.fshl.i64(i64 %v1565, i64 %v1565, i64 7)
  %v1569 = mul i64 %v1568, 6364136223846793005
  %v1570 = xor i64 %v1569, %v1567
  %v1571 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 27), align 1
  %v1572 = sext i1 %v1571 to i64
  %v1573 = call i64 @llvm.fshl.i64(i64 %v1570, i64 %v1570, i64 7)
  %v1574 = mul i64 %v1573, 6364136223846793005
  %v1575 = xor i64 %v1574, %v1572
  %v1576 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 28), align 1
  %v1577 = sext i1 %v1576 to i64
  %v1578 = call i64 @llvm.fshl.i64(i64 %v1575, i64 %v1575, i64 7)
  %v1579 = mul i64 %v1578, 6364136223846793005
  %v1580 = xor i64 %v1579, %v1577
  %v1581 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 29), align 1
  %v1582 = sext i1 %v1581 to i64
  %v1583 = call i64 @llvm.fshl.i64(i64 %v1580, i64 %v1580, i64 7)
  %v1584 = mul i64 %v1583, 6364136223846793005
  %v1585 = xor i64 %v1584, %v1582
  %v1586 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 30), align 1
  %v1587 = sext i1 %v1586 to i64
  %v1588 = call i64 @llvm.fshl.i64(i64 %v1585, i64 %v1585, i64 7)
  %v1589 = mul i64 %v1588, 6364136223846793005
  %v1590 = xor i64 %v1589, %v1587
  %v1591 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 31), align 1
  %v1592 = sext i1 %v1591 to i64
  %v1593 = call i64 @llvm.fshl.i64(i64 %v1590, i64 %v1590, i64 7)
  %v1594 = mul i64 %v1593, 6364136223846793005
  %v1595 = xor i64 %v1594, %v1592
  %v1596 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 32), align 1
  %v1597 = sext i1 %v1596 to i64
  %v1598 = call i64 @llvm.fshl.i64(i64 %v1595, i64 %v1595, i64 7)
  %v1599 = mul i64 %v1598, 6364136223846793005
  %v1600 = xor i64 %v1599, %v1597
  %v1601 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 33), align 1
  %v1602 = sext i1 %v1601 to i64
  %v1603 = call i64 @llvm.fshl.i64(i64 %v1600, i64 %v1600, i64 7)
  %v1604 = mul i64 %v1603, 6364136223846793005
  %v1605 = xor i64 %v1604, %v1602
  %v1606 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 34), align 1
  %v1607 = sext i1 %v1606 to i64
  %v1608 = call i64 @llvm.fshl.i64(i64 %v1605, i64 %v1605, i64 7)
  %v1609 = mul i64 %v1608, 6364136223846793005
  %v1610 = xor i64 %v1609, %v1607
  %v1611 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 35), align 1
  %v1612 = sext i1 %v1611 to i64
  %v1613 = call i64 @llvm.fshl.i64(i64 %v1610, i64 %v1610, i64 7)
  %v1614 = mul i64 %v1613, 6364136223846793005
  %v1615 = xor i64 %v1614, %v1612
  %v1616 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 36), align 1
  %v1617 = sext i1 %v1616 to i64
  %v1618 = call i64 @llvm.fshl.i64(i64 %v1615, i64 %v1615, i64 7)
  %v1619 = mul i64 %v1618, 6364136223846793005
  %v1620 = xor i64 %v1619, %v1617
  %v1621 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 37), align 1
  %v1622 = sext i1 %v1621 to i64
  %v1623 = call i64 @llvm.fshl.i64(i64 %v1620, i64 %v1620, i64 7)
  %v1624 = mul i64 %v1623, 6364136223846793005
  %v1625 = xor i64 %v1624, %v1622
  %v1626 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 38), align 1
  %v1627 = sext i1 %v1626 to i64
  %v1628 = call i64 @llvm.fshl.i64(i64 %v1625, i64 %v1625, i64 7)
  %v1629 = mul i64 %v1628, 6364136223846793005
  %v1630 = xor i64 %v1629, %v1627
  %v1631 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 39), align 1
  %v1632 = sext i1 %v1631 to i64
  %v1633 = call i64 @llvm.fshl.i64(i64 %v1630, i64 %v1630, i64 7)
  %v1634 = mul i64 %v1633, 6364136223846793005
  %v1635 = xor i64 %v1634, %v1632
  %v1636 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 40), align 1
  %v1637 = sext i1 %v1636 to i64
  %v1638 = call i64 @llvm.fshl.i64(i64 %v1635, i64 %v1635, i64 7)
  %v1639 = mul i64 %v1638, 6364136223846793005
  %v1640 = xor i64 %v1639, %v1637
  %v1641 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 41), align 1
  %v1642 = sext i1 %v1641 to i64
  %v1643 = call i64 @llvm.fshl.i64(i64 %v1640, i64 %v1640, i64 7)
  %v1644 = mul i64 %v1643, 6364136223846793005
  %v1645 = xor i64 %v1644, %v1642
  %v1646 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 42), align 1
  %v1647 = sext i1 %v1646 to i64
  %v1648 = call i64 @llvm.fshl.i64(i64 %v1645, i64 %v1645, i64 7)
  %v1649 = mul i64 %v1648, 6364136223846793005
  %v1650 = xor i64 %v1649, %v1647
  %v1651 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 43), align 1
  %v1652 = sext i1 %v1651 to i64
  %v1653 = call i64 @llvm.fshl.i64(i64 %v1650, i64 %v1650, i64 7)
  %v1654 = mul i64 %v1653, 6364136223846793005
  %v1655 = xor i64 %v1654, %v1652
  %v1656 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 44), align 1
  %v1657 = sext i1 %v1656 to i64
  %v1658 = call i64 @llvm.fshl.i64(i64 %v1655, i64 %v1655, i64 7)
  %v1659 = mul i64 %v1658, 6364136223846793005
  %v1660 = xor i64 %v1659, %v1657
  %v1661 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 45), align 1
  %v1662 = sext i1 %v1661 to i64
  %v1663 = call i64 @llvm.fshl.i64(i64 %v1660, i64 %v1660, i64 7)
  %v1664 = mul i64 %v1663, 6364136223846793005
  %v1665 = xor i64 %v1664, %v1662
  %v1666 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 46), align 1
  %v1667 = sext i1 %v1666 to i64
  %v1668 = call i64 @llvm.fshl.i64(i64 %v1665, i64 %v1665, i64 7)
  %v1669 = mul i64 %v1668, 6364136223846793005
  %v1670 = xor i64 %v1669, %v1667
  %v1671 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 47), align 1
  %v1672 = sext i1 %v1671 to i64
  %v1673 = call i64 @llvm.fshl.i64(i64 %v1670, i64 %v1670, i64 7)
  %v1674 = mul i64 %v1673, 6364136223846793005
  %v1675 = xor i64 %v1674, %v1672
  %v1676 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 48), align 1
  %v1677 = sext i1 %v1676 to i64
  %v1678 = call i64 @llvm.fshl.i64(i64 %v1675, i64 %v1675, i64 7)
  %v1679 = mul i64 %v1678, 6364136223846793005
  %v1680 = xor i64 %v1679, %v1677
  %v1681 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 49), align 1
  %v1682 = sext i1 %v1681 to i64
  %v1683 = call i64 @llvm.fshl.i64(i64 %v1680, i64 %v1680, i64 7)
  %v1684 = mul i64 %v1683, 6364136223846793005
  %v1685 = xor i64 %v1684, %v1682
  %v1686 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 50), align 1
  %v1687 = sext i1 %v1686 to i64
  %v1688 = call i64 @llvm.fshl.i64(i64 %v1685, i64 %v1685, i64 7)
  %v1689 = mul i64 %v1688, 6364136223846793005
  %v1690 = xor i64 %v1689, %v1687
  %v1691 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 51), align 1
  %v1692 = sext i1 %v1691 to i64
  %v1693 = call i64 @llvm.fshl.i64(i64 %v1690, i64 %v1690, i64 7)
  %v1694 = mul i64 %v1693, 6364136223846793005
  %v1695 = xor i64 %v1694, %v1692
  %v1696 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 52), align 1
  %v1697 = sext i1 %v1696 to i64
  %v1698 = call i64 @llvm.fshl.i64(i64 %v1695, i64 %v1695, i64 7)
  %v1699 = mul i64 %v1698, 6364136223846793005
  %v1700 = xor i64 %v1699, %v1697
  %v1701 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 53), align 1
  %v1702 = sext i1 %v1701 to i64
  %v1703 = call i64 @llvm.fshl.i64(i64 %v1700, i64 %v1700, i64 7)
  %v1704 = mul i64 %v1703, 6364136223846793005
  %v1705 = xor i64 %v1704, %v1702
  %v1706 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 54), align 1
  %v1707 = sext i1 %v1706 to i64
  %v1708 = call i64 @llvm.fshl.i64(i64 %v1705, i64 %v1705, i64 7)
  %v1709 = mul i64 %v1708, 6364136223846793005
  %v1710 = xor i64 %v1709, %v1707
  %v1711 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 55), align 1
  %v1712 = sext i1 %v1711 to i64
  %v1713 = call i64 @llvm.fshl.i64(i64 %v1710, i64 %v1710, i64 7)
  %v1714 = mul i64 %v1713, 6364136223846793005
  %v1715 = xor i64 %v1714, %v1712
  %v1716 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 56), align 1
  %v1717 = sext i1 %v1716 to i64
  %v1718 = call i64 @llvm.fshl.i64(i64 %v1715, i64 %v1715, i64 7)
  %v1719 = mul i64 %v1718, 6364136223846793005
  %v1720 = xor i64 %v1719, %v1717
  %v1721 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 57), align 1
  %v1722 = sext i1 %v1721 to i64
  %v1723 = call i64 @llvm.fshl.i64(i64 %v1720, i64 %v1720, i64 7)
  %v1724 = mul i64 %v1723, 6364136223846793005
  %v1725 = xor i64 %v1724, %v1722
  %v1726 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 58), align 1
  %v1727 = sext i1 %v1726 to i64
  %v1728 = call i64 @llvm.fshl.i64(i64 %v1725, i64 %v1725, i64 7)
  %v1729 = mul i64 %v1728, 6364136223846793005
  %v1730 = xor i64 %v1729, %v1727
  %v1731 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 59), align 1
  %v1732 = sext i1 %v1731 to i64
  %v1733 = call i64 @llvm.fshl.i64(i64 %v1730, i64 %v1730, i64 7)
  %v1734 = mul i64 %v1733, 6364136223846793005
  %v1735 = xor i64 %v1734, %v1732
  %v1736 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 60), align 1
  %v1737 = sext i1 %v1736 to i64
  %v1738 = call i64 @llvm.fshl.i64(i64 %v1735, i64 %v1735, i64 7)
  %v1739 = mul i64 %v1738, 6364136223846793005
  %v1740 = xor i64 %v1739, %v1737
  %v1741 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 61), align 1
  %v1742 = sext i1 %v1741 to i64
  %v1743 = call i64 @llvm.fshl.i64(i64 %v1740, i64 %v1740, i64 7)
  %v1744 = mul i64 %v1743, 6364136223846793005
  %v1745 = xor i64 %v1744, %v1742
  %v1746 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 62), align 1
  %v1747 = sext i1 %v1746 to i64
  %v1748 = call i64 @llvm.fshl.i64(i64 %v1745, i64 %v1745, i64 7)
  %v1749 = mul i64 %v1748, 6364136223846793005
  %v1750 = xor i64 %v1749, %v1747
  %v1751 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g3, i64 0, i64 63), align 1
  %v1752 = sext i1 %v1751 to i64
  %v1753 = call i64 @llvm.fshl.i64(i64 %v1750, i64 %v1750, i64 7)
  %v1754 = mul i64 %v1753, 6364136223846793005
  %v1755 = xor i64 %v1754, %v1752
  %12 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1755)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.ctpop.i1(i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.fshr.i1(i1, i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.uadd.sat.i1(i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.umax.i1(i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.bitreverse.i128(i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.fshl.i128(i128, i128, i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bitreverse.i16(i16) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.sadd.sat.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ssub.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.bitreverse.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ctpop.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshl.i8(i8, i8, i8) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.uadd.with.overflow.i8(i8, i8) #2

attributes #0 = { alwaysinline }
attributes #1 = { noinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
