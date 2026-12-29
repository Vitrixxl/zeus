; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-13/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-13/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [64 x i64] [i64 9223372036854775807, i64 -1, i64 -7702353459702994528, i64 9223372036854775807, i64 -9223372036854775808, i64 0, i64 -1, i64 -9223372036854775808, i64 9223372036854775807, i64 9223372036854775807, i64 -9223372036854775808, i64 0, i64 -1, i64 -9223372036854775808, i64 274877906944, i64 -1, i64 -3430024567200662392, i64 -1265453444153069734, i64 9223372036854775807, i64 -9223372036854775808, i64 5660274813975389336, i64 9223372036854775807, i64 -9223372036854775808, i64 2048, i64 9223372036854775807, i64 -9223372036854775808, i64 65536, i64 -2847528433152635695, i64 -1, i64 -1, i64 1073741824, i64 9223372036854775807, i64 444352753662306936, i64 9223372036854775807, i64 2, i64 -1, i64 409109532750835551, i64 2199023255552, i64 9223372036854775807, i64 -1, i64 2, i64 3, i64 2, i64 9223372036854775807, i64 6657164020826444457, i64 -9223372036854775808, i64 -9223372036854775808, i64 -1, i64 9223372036854775807, i64 4, i64 -9223372036854775808, i64 4398046511104, i64 -1, i64 -1, i64 -1, i64 9223372036854775807, i64 -9223372036854775808, i64 -9223372036854775808, i64 240824018952318196, i64 2, i64 9223372036854775807, i64 -9223372036854775808, i64 0, i64 1236147715070708416]
@g1 = global [64 x i32] [i32 -321118620, i32 3, i32 -2147483648, i32 -1361233404, i32 -1, i32 3, i32 -2147483648, i32 3, i32 3, i32 -2147483648, i32 1, i32 -1, i32 -1, i32 -1, i32 1, i32 2147483647, i32 0, i32 2147483647, i32 -2147483648, i32 -480362395, i32 -1217788869, i32 -1885418758, i32 3, i32 2147483647, i32 8, i32 8, i32 -1, i32 -1, i32 1112385585, i32 2147483647, i32 773517212, i32 -1, i32 -2147483648, i32 2147483647, i32 -2147483648, i32 -1, i32 -2147483648, i32 1570137264, i32 3, i32 2147483647, i32 2, i32 2, i32 761599044, i32 8192, i32 629099464, i32 -1, i32 2, i32 2147483647, i32 -2147483648, i32 2147483647, i32 812224707, i32 -2147483648, i32 3, i32 2147483647, i32 -1, i32 -2147483648, i32 -1, i32 -2147483648, i32 1, i32 512, i32 -1673335066, i32 2147483647, i32 -590702050, i32 524288]
@g2 = global [4 x i128] [i128 131072, i128 0, i128 -9223372036854775808, i128 536870912]
@g3 = global [8 x i32] [i32 -1, i32 -634617940, i32 -2147483648, i32 1278062974, i32 1, i32 -1385123414, i32 -2147483648, i32 -1]
@g4 = global [4 x i64] [i64 9223372036854775807, i64 9223372036854775807, i64 1, i64 3]
@g5 = global [8 x i32] [i32 1, i32 2147483647, i32 67108864, i32 -1, i32 3, i32 16777216, i32 -2147483648, i32 2147483647]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i64 @f0() {
entry:
  %v1 = and i64 -4510264114718735015, 7
  %v2 = getelementptr inbounds i32, ptr @g3, i64 %v1
  %v3 = load i32, ptr %v2, align 4
  %v4 = xor i32 %v3, %v3
  %v5 = and i64 -9223372036854775808, 3
  %v6 = getelementptr inbounds i64, ptr @g4, i64 %v5
  %v7 = load i64, ptr %v6, align 8
  %v8 = call i32 @llvm.smin.i32(i32 %v4, i32 -382675846)
  %v9 = zext i1 true to i32
  %v10 = zext i32 %v3 to i128
  %v11 = lshr i128 %v10, 1
  %v12 = srem i128 %v11, 137438953472
  %v13 = and i32 268435456, 31
  %v14 = shl i32 %v8, %v13
  call void @llvm.memcpy.p0.p0.i64(ptr @g2, ptr @g5, i64 1, i1 false)
  %v15 = and i64 %v7, 7
  %v16 = getelementptr inbounds i32, ptr @g3, i64 %v15
  store i32 %v14, ptr %v16, align 4
  %v17 = trunc i32 %v8 to i1
  %v18 = icmp uge i1 %v17, true
  %v19 = and i64 %v7, 63
  %v20 = shl i64 %v7, %v19
  %v21 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 2), align 4
  %v22 = or i32 %v21, %v4
  %v23 = trunc i64 %v7 to i8
  %v24 = sub i8 %v23, %v23
  %v25 = xor i32 %v14, %v14
  %v26 = add i32 1, %v21
  %v27 = or i128 %v12, %v12
  %v28 = add i32 -2147483648, %v21
  %v29 = call i32 @llvm.abs.i32(i32 %v26, i1 false)
  %v30 = sub i64 %v7, -1
  %v31 = add i32 %v25, %v28
  %v32 = and i64 %v30, 7
  %v33 = getelementptr inbounds i32, ptr @g5, i64 %v32
  store i32 %v3, ptr %v33, align 4
  %v34 = icmp ult i8 %v24, %v23
  %v35 = select i1 %v34, i64 %v20, i64 %v30
  %v36 = and i64 %v30, 63
  %v37 = getelementptr inbounds i32, ptr @g1, i64 %v36
  %v38 = load i32, ptr %v37, align 4
  %v39 = mul i64 %v7, 2198303076560567540
  br label %b40

b40:                                              ; preds = %b40, %entry
  %i42 = phi i16 [ 0, %entry ], [ %v49, %b40 ]
  %c43 = phi i32 [ %v8, %entry ], [ %v29, %b40 ]
  %c44 = phi i32 [ %v29, %entry ], [ %c45, %b40 ]
  %c45 = phi i32 [ %v4, %entry ], [ -1, %b40 ]
  %c46 = phi i64 [ %v35, %entry ], [ %v20, %b40 ]
  %v47 = call i32 @llvm.abs.i32(i32 1338752390, i1 false)
  %v48 = zext i32 %v25 to i64
  %v49 = add i16 %i42, 2
  %v50 = icmp ne i16 %v49, 42
  br i1 %v50, label %b40, label %b41

b41:                                              ; preds = %b40
  %v51 = phi i32 [ -1, %b40 ]
  %v52 = trunc i128 3 to i64
  %v53 = icmp eq i32 %v9, %v51
  %v54 = and i64 %v30, 63
  %v55 = getelementptr inbounds i64, ptr @g0, i64 %v54
  %v56 = load i64, ptr %v55, align 8
  %v57 = and i32 %v21, 31
  %v58 = lshr i32 %v51, %v57
  %v59 = and i64 %v56, 63
  %v60 = lshr i64 %v20, %v59
  br i1 %v34, label %b61, label %b63

b61:                                              ; preds = %b41
  %v64 = lshr i32 -2147483648, 1
  %v65 = sdiv i32 %v64, 32
  %v66 = call i128 @llvm.ctpop.i128(i128 %v12)
  %v67 = and i64 %v56, 7
  %v68 = getelementptr inbounds i32, ptr @g5, i64 %v67
  store i32 %v51, ptr %v68, align 4
  br label %b63

b63:                                              ; preds = %b61, %b41
  %v69 = phi i32 [ %v58, %b41 ], [ %v65, %b61 ]
  %v70 = phi i128 [ %v12, %b41 ], [ %v66, %b61 ]
  %v71 = phi i32 [ %v38, %b41 ], [ -1, %b61 ]
  br i1 %v53, label %b72, label %b73

b72:                                              ; preds = %b63
  %v75 = call i64 @llvm.usub.sat.i64(i64 %v52, i64 %v60)
  %v76 = trunc i32 %v31 to i16
  %v77 = sub i16 %v76, %v76
  br i1 %v17, label %b78, label %b79

b78:                                              ; preds = %b72
  %v81 = sub i32 1650502081, %v58
  br i1 %v18, label %b82, label %b84

b82:                                              ; preds = %b78
  %v85 = and i64 274877906944, 15
  switch i64 %v85, label %b87 [
    i64 12, label %b88
    i64 2, label %b89
    i64 9, label %b88
    i64 7, label %b89
    i64 8, label %b88
    i64 1, label %b89
  ]

b88:                                              ; preds = %b82, %b82, %b82
  %v90 = icmp ule i32 %v71, %v58
  br label %b86

b89:                                              ; preds = %b82, %b82, %b82
  %v91 = add i1 %v18, %v34
  %v92 = add i8 39, %v24
  br label %b86

b87:                                              ; preds = %b82
  %v93 = mul i64 %v60, %v75
  %v94 = lshr i64 %v75, 2
  %v95 = lshr i64 %v39, 2
  %v96 = add nuw i64 %v94, %v95
  %v97 = sub nsw i64 %v94, %v95
  call void @llvm.memset.p0.i64(ptr @g3, i8 %v23, i64 32, i1 false)
  br label %b86

b86:                                              ; preds = %b87, %b89, %b88
  %v98 = phi i1 [ %v34, %b88 ], [ true, %b89 ], [ %v53, %b87 ]
  br label %b84

b84:                                              ; preds = %b86, %b78
  %v99 = phi i1 [ %v34, %b78 ], [ %v53, %b86 ]
  %v100 = phi i1 [ %v34, %b78 ], [ %v34, %b86 ]
  %v101 = phi i1 [ %v34, %b78 ], [ %v34, %b86 ]
  %v102 = add i64 %v60, %v20
  %v103 = and i64 %v52, 7
  %v104 = getelementptr inbounds i32, ptr @g5, i64 %v103
  %v105 = load i32, ptr %v104, align 4
  br label %b80

b79:                                              ; preds = %b72
  br i1 %v34, label %b106, label %b107

b106:                                             ; preds = %b79
  store i64 %v75, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 37), align 8
  %v109 = call i32 @llvm.ctlz.i32(i32 %v51, i1 false)
  br label %b108

b107:                                             ; preds = %b79
  %v110 = mul i1 %v53, %v34
  %v111 = call i64 @llvm.cttz.i64(i64 %v60, i1 false)
  br label %b108

b108:                                             ; preds = %b107, %b106
  %v112 = phi i32 [ %v69, %b106 ], [ %v58, %b107 ]
  %v113 = phi i32 [ -1, %b106 ], [ 536870912, %b107 ]
  %v114 = phi i32 [ %v71, %b106 ], [ %v71, %b107 ]
  %v115 = icmp sle i32 %v71, %v4
  %v116 = select i1 %v115, i32 %v114, i32 %v71
  %v117 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 41), align 4
  %v118 = trunc i64 %v20 to i32
  br i1 %v18, label %b119, label %b120

b119:                                             ; preds = %b108
  %v122 = sext i32 634526297 to i64
  %v123 = icmp ule i8 %v24, %v24
  %v124 = select i1 %v123, i8 %v23, i8 %v24
  %v125 = lshr i32 %v118, 2
  %v126 = lshr i32 %v117, 2
  %v127 = add nuw i32 %v125, %v126
  %v128 = sub nsw i32 %v125, %v126
  %v129 = call i64 @llvm.abs.i64(i64 %v56, i1 false)
  br label %b121

b120:                                             ; preds = %b108
  %v130 = icmp sge i64 %v30, %v60
  br i1 %v34, label %b131, label %b132

b131:                                             ; preds = %b120
  %v134 = lshr i64 %v75, 2
  %v135 = lshr i64 %v75, 2
  %v136 = add nuw i64 %v134, %v135
  %v137 = sub nsw i64 %v134, %v135
  br label %b133

b132:                                             ; preds = %b120
  br label %b133

b133:                                             ; preds = %b132, %b131
  %v138 = phi i64 [ %v136, %b131 ], [ %v60, %b132 ]
  br label %b121

b121:                                             ; preds = %b133, %b119
  %v139 = phi i32 [ %v118, %b119 ], [ %v116, %b133 ]
  br label %b80

b80:                                              ; preds = %b121, %b84
  %v140 = phi i1 [ %v99, %b84 ], [ %v53, %b121 ]
  br label %b74

b73:                                              ; preds = %b63
  br label %b74

b74:                                              ; preds = %b73, %b80
  %v141 = phi i16 [ %v77, %b80 ], [ -32768, %b73 ]
  %v142 = phi i64 [ 9223372036854775807, %b80 ], [ %v56, %b73 ]
  %v143 = phi i64 [ %v60, %b80 ], [ %v60, %b73 ]
  ret i64 %v7
}

define i64 @f1(i32 %p0, i32 %p1, i64 %p2, i32 %p3, i64 %p4, i64 %p5, i64 %p6) {
entry:
  %v144 = call i64 @f0()
  %v145 = call i64 @llvm.fshl.i64(i64 %p5, i64 %p5, i64 %v144)
  %v146 = mul i64 -1, %v145
  %v147 = or i32 %p0, 1
  %v148 = urem i32 %p0, %v147
  %v149 = trunc i64 %p4 to i1
  %v150 = xor i1 %v149, %v149
  %v151 = icmp ne i64 %p6, %p6
  %v152 = sext i64 %v145 to i128
  %v153 = icmp ule i128 %v152, %v152
  %v154 = trunc i64 %p2 to i16
  %v155 = select i1 %v153, i16 %v154, i16 %v154
  %v156 = trunc i128 %v152 to i8
  %v157 = call i8 @llvm.ctpop.i8(i8 %v156)
  %v158 = or i64 %v146, %v144
  br i1 %v151, label %b159, label %b161

b159:                                             ; preds = %entry
  br i1 %v153, label %b162, label %b163

b162:                                             ; preds = %b159
  %v165 = zext i32 %p3 to i64
  %v166 = and i64 %v146, 7
  %v167 = getelementptr inbounds i32, ptr @g5, i64 %v166
  store i32 -1838500980, ptr %v167, align 4
  %v168 = load i128, ptr @g2, align 16
  br i1 %v151, label %b169, label %b171

b169:                                             ; preds = %b162
  %v172 = call i8 @llvm.umin.i8(i8 %v157, i8 %v157)
  br label %b171

b171:                                             ; preds = %b169, %b162
  %v173 = phi i8 [ %v157, %b162 ], [ %v157, %b169 ]
  %v174 = phi i8 [ %v156, %b162 ], [ -1, %b169 ]
  br label %b164

b163:                                             ; preds = %b159
  %v175 = sub i32 %p3, %p1
  %v176 = call i128 @llvm.abs.i128(i128 %v152, i1 false)
  %v177 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 6), align 4
  %v178 = add i64 %v146, %v146
  %v179 = icmp sgt i128 %v176, %v176
  %v180 = select i1 %v179, i32 1290325255, i32 %p3
  br label %b164

b164:                                             ; preds = %b163, %b171
  %v181 = phi i128 [ %v168, %b171 ], [ %v176, %b163 ]
  %v182 = phi i8 [ %v157, %b171 ], [ %v156, %b163 ]
  %v183 = phi i8 [ %v174, %b171 ], [ 127, %b163 ]
  br label %b161

b161:                                             ; preds = %b164, %entry
  %v184 = phi i8 [ 1, %entry ], [ %v157, %b164 ]
  br i1 %v151, label %b185, label %b186

b185:                                             ; preds = %b161
  %v188 = sub i64 %v146, %p5
  %v189 = mul i16 %v154, %v155
  %v190 = xor i8 %v184, %v157
  br label %b187

b186:                                             ; preds = %b161
  %v191 = mul i1 %v153, %v149
  %v192 = sext i32 %p1 to i64
  br label %b187

b187:                                             ; preds = %b186, %b185
  %v193 = phi i8 [ %v157, %b185 ], [ 2, %b186 ]
  %v194 = icmp ugt i64 %v158, -1
  %v195 = select i1 %v194, i64 %v145, i64 %p6
  %v196 = and i64 %v146, 7
  %v197 = getelementptr inbounds i32, ptr @g5, i64 %v196
  %v198 = load i32, ptr %v197, align 4
  %v199 = and i64 %v146, 3
  %v200 = getelementptr inbounds i64, ptr @g4, i64 %v199
  %v201 = load i64, ptr %v200, align 8
  %v202 = and i16 %v154, 15
  %v203 = lshr i16 %v155, %v202
  %v204 = xor i32 %p1, %p3
  %v205 = mul i64 %v158, 4993751459297636276
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v193, i64 64, i1 false)
  %v206 = and i64 -1, 3
  %v207 = getelementptr inbounds i64, ptr @g4, i64 %v206
  store i64 %v195, ptr %v207, align 8
  %v208 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 8907854893142464185, i64 %v201)
  %v209 = extractvalue { i64, i1 } %v208, 0
  %v210 = extractvalue { i64, i1 } %v208, 1
  %v211 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 58), align 8
  %v212 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 2), align 16
  %v213 = or i32 %v204, 1
  %v214 = udiv i32 2147483647, %v213
  %v215 = call i64 @f0()
  %v218 = and i8 %v184, 7
  %v219 = or i8 %v218, 1
  %v220 = mul i8 %v219, 3
  br label %b216

b216:                                             ; preds = %b216, %b187
  %i221 = phi i8 [ 0, %b187 ], [ %v235, %b216 ]
  %c222 = phi i16 [ 1, %b187 ], [ %v154, %b216 ]
  %v223 = icmp sge i32 %v204, %v214
  %v224 = select i1 %v223, i32 %v148, i32 %v204
  %v225 = icmp sge i64 %v158, %v211
  %v226 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g4, i64 0, i64 1), align 8
  %v227 = and i64 %p5, 3
  %v228 = getelementptr inbounds i64, ptr @g4, i64 %v227
  %v229 = load i64, ptr %v228, align 8
  %v230 = call i32 @llvm.bitreverse.i32(i32 %p1)
  %v231 = lshr i128 %v212, 2
  %v232 = lshr i128 %v212, 2
  %v233 = add nuw i128 %v231, %v232
  %v234 = sub nsw i128 %v231, %v232
  %v235 = add i8 %i221, 3
  %v236 = icmp ne i8 %v235, %v220
  br i1 %v236, label %b216, label %b217

b217:                                             ; preds = %b216
  %v237 = phi i64 [ %v226, %b216 ]
  %v240 = and i64 %v211, 7
  %v241 = or i64 %v240, 1
  %v242 = mul i64 %v241, 2
  br label %b238

b238:                                             ; preds = %b238, %b217
  %i243 = phi i64 [ 0, %b217 ], [ %v251, %b238 ]
  %c244 = phi i64 [ %v201, %b217 ], [ %i243, %b238 ]
  %c245 = phi i32 [ %v148, %b217 ], [ %c245, %b238 ]
  %c246 = phi i128 [ %v152, %b217 ], [ %v152, %b238 ]
  %v247 = and i64 9223372036854775807, 63
  %v248 = getelementptr inbounds i32, ptr @g1, i64 %v247
  %v249 = load i32, ptr %v248, align 4
  %v250 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 3), align 4
  %v251 = add i64 %i243, 2
  %v252 = icmp ult i64 %v251, %v242
  br i1 %v252, label %b238, label %b239

b239:                                             ; preds = %b238
  %v253 = phi i32 [ %v249, %b238 ]
  %v254 = phi i128 [ %v212, %b238 ]
  %v255 = phi i64 [ 1, %b238 ]
  %v256 = call i64 @f0()
  %v257 = mul i32 %v198, -1
  %v258 = and i16 %v155, 15
  switch i16 %v258, label %b260 [
    i16 8, label %b261
    i16 13, label %b262
    i16 10, label %b263
    i16 11, label %b264
    i16 6, label %b261
  ]

b261:                                             ; preds = %b239, %b239
  %v265 = sub i128 %v254, -9223372036854775808
  %v266 = icmp sle i8 %v156, %v193
  %v267 = select i1 %v266, i64 %v256, i64 %v215
  br label %b259

b262:                                             ; preds = %b239
  %v268 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 3), align 4
  br label %b259

b263:                                             ; preds = %b239
  %v269 = and i8 %v156, 15
  switch i8 %v269, label %b271 [
    i8 7, label %b272
    i8 9, label %b272
    i8 13, label %b272
    i8 8, label %b272
    i8 12, label %b272
  ]

b272:                                             ; preds = %b263, %b263, %b263, %b263, %b263
  %v273 = call i1 @llvm.ctlz.i1(i1 %v210, i1 false)
  %v274 = and i64 %v144, 3
  %v275 = getelementptr inbounds i128, ptr @g2, i64 %v274
  store i128 -9223372036854775808, ptr %v275, align 16
  %v276 = and i8 %v184, 15
  switch i8 %v276, label %b278 [
    i8 7, label %b279
    i8 6, label %b280
    i8 15, label %b281
    i8 2, label %b279
    i8 1, label %b280
  ]

b279:                                             ; preds = %b272, %b272
  %v282 = call i64 @f0()
  %v283 = icmp ule i32 %v253, %v257
  %v284 = select i1 %v283, i32 -434975406, i32 %v204
  br label %b277

b280:                                             ; preds = %b272, %b272
  %v285 = sext i32 %v257 to i128
  br label %b277

b281:                                             ; preds = %b272
  store i64 %v215, ptr @g4, align 8
  br i1 %v273, label %b286, label %b288

b286:                                             ; preds = %b281
  %v289 = mul i32 %p3, %v257
  %v290 = add i32 %v214, %v198
  %v291 = icmp slt i64 %v237, %v255
  %v292 = select i1 %v291, i64 %v237, i64 4194304
  %v293 = call i64 @llvm.fshl.i64(i64 -1, i64 -1, i64 %v211)
  br label %b288

b288:                                             ; preds = %b286, %b281
  %v294 = phi i1 [ false, %b281 ], [ %v291, %b286 ]
  br label %b277

b278:                                             ; preds = %b272
  br label %b277

b277:                                             ; preds = %b278, %b288, %b280, %b279
  %v295 = phi i32 [ %v284, %b279 ], [ %v253, %b280 ], [ 3, %b288 ], [ %v257, %b278 ]
  %v296 = phi i32 [ %v257, %b279 ], [ %v253, %b280 ], [ %v253, %b288 ], [ %v214, %b278 ]
  %v297 = phi i64 [ %v255, %b279 ], [ %v237, %b280 ], [ %v237, %b288 ], [ %v255, %b278 ]
  br label %b270

b271:                                             ; preds = %b263
  br label %b270

b270:                                             ; preds = %b271, %b277
  %v298 = phi i1 [ %v210, %b277 ], [ %v210, %b271 ]
  br label %b259

b264:                                             ; preds = %b239
  br label %b259

b260:                                             ; preds = %b239
  br label %b259

b259:                                             ; preds = %b260, %b264, %b270, %b262, %b261
  %v299 = phi i128 [ %v254, %b261 ], [ %v254, %b262 ], [ %v152, %b270 ], [ %v254, %b264 ], [ %v152, %b260 ]
  %v300 = phi i64 [ %v255, %b261 ], [ -2159856032163043652, %b262 ], [ %v237, %b270 ], [ %v237, %b264 ], [ %v256, %b260 ]
  ret i64 %v300
}

; Function Attrs: noinline
define i64 @f2(i32 %p0, i128 %p1, i16 %p2) #0 {
entry:
  %v301 = and i64 -9223372036854775808, 3
  %v302 = getelementptr inbounds i128, ptr @g2, i64 %v301
  %v303 = load i128, ptr %v302, align 16
  %v304 = trunc i128 %v303 to i8
  %v305 = mul i8 3, %v304
  %v308 = and i32 %p0, 7
  %v309 = or i32 %v308, 1
  %v310 = mul i32 %v309, 3
  br label %b306

b306:                                             ; preds = %b306, %entry
  %i311 = phi i32 [ 0, %entry ], [ %v325, %b306 ]
  %c312 = phi i32 [ %p0, %entry ], [ %i311, %b306 ]
  %v313 = zext i32 %i311 to i64
  %v314 = and i64 %v313, 63
  %v315 = getelementptr inbounds i64, ptr @g0, i64 %v314
  store i64 %v313, ptr %v315, align 8
  %v316 = and i64 %v313, 3
  %v317 = getelementptr inbounds i64, ptr @g4, i64 %v316
  %v318 = load i64, ptr %v317, align 8
  %v319 = and i32 %i311, %p0
  %v320 = or i128 %p1, %p1
  store i64 %v318, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 59), align 8
  %v321 = trunc i32 %p0 to i8
  %v322 = and i64 %v318, 7
  %v323 = getelementptr inbounds i32, ptr @g3, i64 %v322
  store i32 %v319, ptr %v323, align 4
  %v324 = icmp sle i32 %v319, 2147483647
  %v325 = add i32 %i311, 3
  %v326 = icmp ult i32 %v325, %v310
  br i1 %v326, label %b306, label %b307

b307:                                             ; preds = %b306
  %v327 = phi i64 [ %v313, %b306 ]
  %v328 = phi i32 [ %i311, %b306 ]
  %v329 = lshr i64 %v327, 2
  %v330 = lshr i64 %v327, 2
  %v331 = add nuw i64 %v329, %v330
  %v332 = sub nsw i64 %v329, %v330
  %v333 = zext i32 %p0 to i64
  %v334 = call i64 @llvm.abs.i64(i64 %v331, i1 false)
  %v335 = and i32 %v328, %p0
  %v336 = icmp slt i64 %v332, %v331
  %v337 = mul i64 -1, %v333
  %v338 = lshr i64 %v332, 1
  %v339 = srem i64 %v338, 234919916543628769
  %v340 = icmp ne i64 %v333, %v337
  %v341 = select i1 %v340, i32 %v328, i32 %v335
  %v342 = add i1 %v340, %v340
  %v343 = mul i32 %v328, %v341
  %v344 = call i128 @llvm.fshr.i128(i128 -1, i128 %p1, i128 -9223372036854775808)
  %v345 = add i64 %v339, %v339
  %v346 = and i64 %v339, 7
  %v347 = getelementptr inbounds i32, ptr @g5, i64 %v346
  %v348 = load i32, ptr %v347, align 4
  %v349 = call { i32, i1 } @llvm.usub.with.overflow.i32(i32 %v328, i32 %v348)
  %v350 = extractvalue { i32, i1 } %v349, 0
  %v351 = extractvalue { i32, i1 } %v349, 1
  %v352 = call i32 @llvm.bitreverse.i32(i32 %v341)
  %v353 = trunc i16 %p2 to i1
  %v354 = call i64 @f1(i32 %v348, i32 %v352, i64 %v337, i32 %v348, i64 %v337, i64 %v337, i64 %v339)
  %v355 = mul i16 %p2, %p2
  %v356 = mul i64 %v332, %v334
  %v357 = zext i32 %v348 to i64
  %v358 = icmp uge i64 %v354, %v354
  %v359 = select i1 %v358, i32 %v348, i32 %v348
  %v360 = mul i128 %v344, %p1
  %v361 = lshr i32 %v348, 1
  %v362 = sdiv i32 %v361, 1186107072
  %v363 = or i32 2, 1
  %v364 = lshr i32 %v350, 1
  %v365 = sdiv i32 %v364, %v363
  %v366 = icmp ne i64 %v345, %v345
  %v367 = and i64 2709700770766081308, 3
  %v368 = getelementptr inbounds i64, ptr @g4, i64 %v367
  store i64 %v356, ptr %v368, align 8
  %v369 = and i64 %v354, 7
  %v370 = getelementptr inbounds i32, ptr @g3, i64 %v369
  store i32 %v362, ptr %v370, align 4
  %v371 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 24), align 4
  %v372 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %v345, i64 %v354)
  %v373 = extractvalue { i64, i1 } %v372, 0
  %v374 = extractvalue { i64, i1 } %v372, 1
  %v375 = add i64 %v373, %v337
  %v376 = add i8 %v305, %v305
  %v377 = and i64 %v357, 63
  %v378 = getelementptr inbounds i64, ptr @g0, i64 %v377
  %v379 = load i64, ptr %v378, align 8
  %v380 = and i64 %v373, 3
  %v381 = getelementptr inbounds i128, ptr @g2, i64 %v380
  store i128 -1, ptr %v381, align 16
  %v382 = icmp ule i1 %v358, %v358
  %v383 = select i1 %v382, i1 %v358, i1 %v374
  %v384 = call i8 @llvm.smin.i8(i8 4, i8 %v304)
  %v385 = and i64 %v357, 7
  %v386 = getelementptr inbounds i32, ptr @g5, i64 %v385
  store i32 %v359, ptr %v386, align 4
  %v387 = call i64 @f1(i32 %v365, i32 %v371, i64 %v373, i32 %v365, i64 -5035695017805443332, i64 %v373, i64 %v356)
  %v388 = and i64 %v333, 7
  %v389 = getelementptr inbounds i32, ptr @g5, i64 %v388
  %v390 = load i32, ptr %v389, align 4
  %v391 = icmp eq i64 %v354, %v375
  %v392 = select i1 %v391, i64 %v373, i64 %v339
  br i1 %v342, label %b393, label %b394

b393:                                             ; preds = %b307
  %v396 = mul i16 %p2, %p2
  %v397 = and i64 %v375, 7
  %v398 = getelementptr inbounds i32, ptr @g5, i64 %v397
  store i32 %v350, ptr %v398, align 4
  %v399 = sub i32 %v362, %v371
  br i1 %v383, label %b400, label %b402

b400:                                             ; preds = %b393
  call void @llvm.memcpy.p0.p0.i64(ptr @g2, ptr @g4, i64 2, i1 false)
  br label %b402

b402:                                             ; preds = %b400, %b393
  %v403 = phi i32 [ %v399, %b393 ], [ %v371, %b400 ]
  br label %b395

b394:                                             ; preds = %b307
  %v404 = icmp slt i64 -9223372036854775808, %v332
  %v405 = select i1 %v404, i64 %v392, i64 %v357
  %v406 = call i1 @llvm.abs.i1(i1 %v383, i1 false)
  %v407 = and i64 %v405, 3
  %v408 = getelementptr inbounds i128, ptr @g2, i64 %v407
  store i128 3, ptr %v408, align 16
  call void @llvm.memset.p0.i64(ptr @g4, i8 %v376, i64 32, i1 false)
  br label %b409

b409:                                             ; preds = %b409, %b394
  %i411 = phi i32 [ 0, %b394 ], [ %v421, %b409 ]
  %c412 = phi i32 [ %v362, %b394 ], [ %v416, %b409 ]
  %c413 = phi i8 [ %v376, %b394 ], [ %v384, %b409 ]
  %c414 = phi i32 [ %v343, %b394 ], [ %c412, %b409 ]
  %c415 = phi i64 [ 3, %b394 ], [ %v327, %b409 ]
  store i64 %c415, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 7), align 8
  %v416 = xor i32 -1965386040, %i411
  %v417 = and i64 %v339, 63
  %v418 = getelementptr inbounds i64, ptr @g0, i64 %v417
  %v419 = load i64, ptr %v418, align 8
  %v420 = or i64 %v375, %c415
  call void @llvm.memcpy.p0.p0.i64(ptr @g3, ptr @g5, i64 32, i1 false)
  %v421 = add i32 %i411, 1
  %v422 = icmp ne i32 %v421, 16
  br i1 %v422, label %b409, label %b410

b410:                                             ; preds = %b409
  %v423 = phi i8 [ %c413, %b409 ]
  br label %b395

b395:                                             ; preds = %b410, %b402
  %v424 = phi i32 [ %v403, %b402 ], [ %v365, %b410 ]
  %v425 = phi i32 [ -2147483648, %b402 ], [ %v371, %b410 ]
  %v426 = phi i32 [ %v390, %b402 ], [ %v390, %b410 ]
  %v427 = and i128 %p1, 127
  %v428 = lshr i128 %v360, %v427
  %v429 = mul i64 9223372036854775807, %v392
  %v430 = call i128 @llvm.ssub.sat.i128(i128 %p1, i128 %v344)
  %v431 = call i64 @llvm.bswap.i64(i64 %v392)
  %v432 = xor i32 %v426, %v424
  %v433 = add i32 %v424, %v352
  %v434 = add i32 %p0, %v433
  %v435 = or i32 0, 1
  %v436 = urem i32 %v371, %v435
  %v437 = icmp ne i32 0, -1
  %v438 = and i64 %v429, 63
  %v439 = getelementptr inbounds i32, ptr @g1, i64 %v438
  %v440 = load i32, ptr %v439, align 4
  %v441 = icmp ule i32 %v434, %v365
  %v442 = select i1 %v441, i32 %v335, i32 %v440
  ret i64 %v429
}

define i32 @main() {
entry:
  %v443 = call i64 @f0()
  %v444 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v445 = mul i64 %v444, 6364136223846793005
  %v446 = xor i64 %v445, %v443
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v446)
  %v447 = call i64 @f1(i32 524288, i32 1936003628, i64 -5219915538995234650, i32 1, i64 1, i64 8, i64 18014398509481984)
  %v448 = call i64 @llvm.fshl.i64(i64 %v446, i64 %v446, i64 7)
  %v449 = mul i64 %v448, 6364136223846793005
  %v450 = xor i64 %v449, %v447
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v450)
  %v451 = call i64 @f1(i32 512, i32 -2147483648, i64 2, i32 -2147483648, i64 -1, i64 9223372036854775807, i64 3)
  %v452 = call i64 @llvm.fshl.i64(i64 %v450, i64 %v450, i64 7)
  %v453 = mul i64 %v452, 6364136223846793005
  %v454 = xor i64 %v453, %v451
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v454)
  %v455 = call i64 @f2(i32 -2147483648, i128 -9223372036854775808, i16 3)
  %v456 = call i64 @llvm.fshl.i64(i64 %v454, i64 %v454, i64 7)
  %v457 = mul i64 %v456, 6364136223846793005
  %v458 = xor i64 %v457, %v455
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v458)
  %v459 = call i64 @f2(i32 2147483647, i128 4, i16 128)
  %v460 = call i64 @llvm.fshl.i64(i64 %v458, i64 %v458, i64 7)
  %v461 = mul i64 %v460, 6364136223846793005
  %v462 = xor i64 %v461, %v459
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v462)
  %v463 = load i64, ptr @g0, align 8
  %v464 = call i64 @llvm.fshl.i64(i64 %v462, i64 %v462, i64 7)
  %v465 = mul i64 %v464, 6364136223846793005
  %v466 = xor i64 %v465, %v463
  %v467 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 1), align 8
  %v468 = call i64 @llvm.fshl.i64(i64 %v466, i64 %v466, i64 7)
  %v469 = mul i64 %v468, 6364136223846793005
  %v470 = xor i64 %v469, %v467
  %v471 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 2), align 8
  %v472 = call i64 @llvm.fshl.i64(i64 %v470, i64 %v470, i64 7)
  %v473 = mul i64 %v472, 6364136223846793005
  %v474 = xor i64 %v473, %v471
  %v475 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 3), align 8
  %v476 = call i64 @llvm.fshl.i64(i64 %v474, i64 %v474, i64 7)
  %v477 = mul i64 %v476, 6364136223846793005
  %v478 = xor i64 %v477, %v475
  %v479 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 4), align 8
  %v480 = call i64 @llvm.fshl.i64(i64 %v478, i64 %v478, i64 7)
  %v481 = mul i64 %v480, 6364136223846793005
  %v482 = xor i64 %v481, %v479
  %v483 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 5), align 8
  %v484 = call i64 @llvm.fshl.i64(i64 %v482, i64 %v482, i64 7)
  %v485 = mul i64 %v484, 6364136223846793005
  %v486 = xor i64 %v485, %v483
  %v487 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 6), align 8
  %v488 = call i64 @llvm.fshl.i64(i64 %v486, i64 %v486, i64 7)
  %v489 = mul i64 %v488, 6364136223846793005
  %v490 = xor i64 %v489, %v487
  %v491 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 7), align 8
  %v492 = call i64 @llvm.fshl.i64(i64 %v490, i64 %v490, i64 7)
  %v493 = mul i64 %v492, 6364136223846793005
  %v494 = xor i64 %v493, %v491
  %v495 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 8), align 8
  %v496 = call i64 @llvm.fshl.i64(i64 %v494, i64 %v494, i64 7)
  %v497 = mul i64 %v496, 6364136223846793005
  %v498 = xor i64 %v497, %v495
  %v499 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 9), align 8
  %v500 = call i64 @llvm.fshl.i64(i64 %v498, i64 %v498, i64 7)
  %v501 = mul i64 %v500, 6364136223846793005
  %v502 = xor i64 %v501, %v499
  %v503 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 10), align 8
  %v504 = call i64 @llvm.fshl.i64(i64 %v502, i64 %v502, i64 7)
  %v505 = mul i64 %v504, 6364136223846793005
  %v506 = xor i64 %v505, %v503
  %v507 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 11), align 8
  %v508 = call i64 @llvm.fshl.i64(i64 %v506, i64 %v506, i64 7)
  %v509 = mul i64 %v508, 6364136223846793005
  %v510 = xor i64 %v509, %v507
  %v511 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 12), align 8
  %v512 = call i64 @llvm.fshl.i64(i64 %v510, i64 %v510, i64 7)
  %v513 = mul i64 %v512, 6364136223846793005
  %v514 = xor i64 %v513, %v511
  %v515 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 13), align 8
  %v516 = call i64 @llvm.fshl.i64(i64 %v514, i64 %v514, i64 7)
  %v517 = mul i64 %v516, 6364136223846793005
  %v518 = xor i64 %v517, %v515
  %v519 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 14), align 8
  %v520 = call i64 @llvm.fshl.i64(i64 %v518, i64 %v518, i64 7)
  %v521 = mul i64 %v520, 6364136223846793005
  %v522 = xor i64 %v521, %v519
  %v523 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 15), align 8
  %v524 = call i64 @llvm.fshl.i64(i64 %v522, i64 %v522, i64 7)
  %v525 = mul i64 %v524, 6364136223846793005
  %v526 = xor i64 %v525, %v523
  %v527 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 16), align 8
  %v528 = call i64 @llvm.fshl.i64(i64 %v526, i64 %v526, i64 7)
  %v529 = mul i64 %v528, 6364136223846793005
  %v530 = xor i64 %v529, %v527
  %v531 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 17), align 8
  %v532 = call i64 @llvm.fshl.i64(i64 %v530, i64 %v530, i64 7)
  %v533 = mul i64 %v532, 6364136223846793005
  %v534 = xor i64 %v533, %v531
  %v535 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 18), align 8
  %v536 = call i64 @llvm.fshl.i64(i64 %v534, i64 %v534, i64 7)
  %v537 = mul i64 %v536, 6364136223846793005
  %v538 = xor i64 %v537, %v535
  %v539 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 19), align 8
  %v540 = call i64 @llvm.fshl.i64(i64 %v538, i64 %v538, i64 7)
  %v541 = mul i64 %v540, 6364136223846793005
  %v542 = xor i64 %v541, %v539
  %v543 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 20), align 8
  %v544 = call i64 @llvm.fshl.i64(i64 %v542, i64 %v542, i64 7)
  %v545 = mul i64 %v544, 6364136223846793005
  %v546 = xor i64 %v545, %v543
  %v547 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 21), align 8
  %v548 = call i64 @llvm.fshl.i64(i64 %v546, i64 %v546, i64 7)
  %v549 = mul i64 %v548, 6364136223846793005
  %v550 = xor i64 %v549, %v547
  %v551 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 22), align 8
  %v552 = call i64 @llvm.fshl.i64(i64 %v550, i64 %v550, i64 7)
  %v553 = mul i64 %v552, 6364136223846793005
  %v554 = xor i64 %v553, %v551
  %v555 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 23), align 8
  %v556 = call i64 @llvm.fshl.i64(i64 %v554, i64 %v554, i64 7)
  %v557 = mul i64 %v556, 6364136223846793005
  %v558 = xor i64 %v557, %v555
  %v559 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 24), align 8
  %v560 = call i64 @llvm.fshl.i64(i64 %v558, i64 %v558, i64 7)
  %v561 = mul i64 %v560, 6364136223846793005
  %v562 = xor i64 %v561, %v559
  %v563 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 25), align 8
  %v564 = call i64 @llvm.fshl.i64(i64 %v562, i64 %v562, i64 7)
  %v565 = mul i64 %v564, 6364136223846793005
  %v566 = xor i64 %v565, %v563
  %v567 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 26), align 8
  %v568 = call i64 @llvm.fshl.i64(i64 %v566, i64 %v566, i64 7)
  %v569 = mul i64 %v568, 6364136223846793005
  %v570 = xor i64 %v569, %v567
  %v571 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 27), align 8
  %v572 = call i64 @llvm.fshl.i64(i64 %v570, i64 %v570, i64 7)
  %v573 = mul i64 %v572, 6364136223846793005
  %v574 = xor i64 %v573, %v571
  %v575 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 28), align 8
  %v576 = call i64 @llvm.fshl.i64(i64 %v574, i64 %v574, i64 7)
  %v577 = mul i64 %v576, 6364136223846793005
  %v578 = xor i64 %v577, %v575
  %v579 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 29), align 8
  %v580 = call i64 @llvm.fshl.i64(i64 %v578, i64 %v578, i64 7)
  %v581 = mul i64 %v580, 6364136223846793005
  %v582 = xor i64 %v581, %v579
  %v583 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 30), align 8
  %v584 = call i64 @llvm.fshl.i64(i64 %v582, i64 %v582, i64 7)
  %v585 = mul i64 %v584, 6364136223846793005
  %v586 = xor i64 %v585, %v583
  %v587 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 31), align 8
  %v588 = call i64 @llvm.fshl.i64(i64 %v586, i64 %v586, i64 7)
  %v589 = mul i64 %v588, 6364136223846793005
  %v590 = xor i64 %v589, %v587
  %v591 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 32), align 8
  %v592 = call i64 @llvm.fshl.i64(i64 %v590, i64 %v590, i64 7)
  %v593 = mul i64 %v592, 6364136223846793005
  %v594 = xor i64 %v593, %v591
  %v595 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 33), align 8
  %v596 = call i64 @llvm.fshl.i64(i64 %v594, i64 %v594, i64 7)
  %v597 = mul i64 %v596, 6364136223846793005
  %v598 = xor i64 %v597, %v595
  %v599 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 34), align 8
  %v600 = call i64 @llvm.fshl.i64(i64 %v598, i64 %v598, i64 7)
  %v601 = mul i64 %v600, 6364136223846793005
  %v602 = xor i64 %v601, %v599
  %v603 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 35), align 8
  %v604 = call i64 @llvm.fshl.i64(i64 %v602, i64 %v602, i64 7)
  %v605 = mul i64 %v604, 6364136223846793005
  %v606 = xor i64 %v605, %v603
  %v607 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 36), align 8
  %v608 = call i64 @llvm.fshl.i64(i64 %v606, i64 %v606, i64 7)
  %v609 = mul i64 %v608, 6364136223846793005
  %v610 = xor i64 %v609, %v607
  %v611 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 37), align 8
  %v612 = call i64 @llvm.fshl.i64(i64 %v610, i64 %v610, i64 7)
  %v613 = mul i64 %v612, 6364136223846793005
  %v614 = xor i64 %v613, %v611
  %v615 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 38), align 8
  %v616 = call i64 @llvm.fshl.i64(i64 %v614, i64 %v614, i64 7)
  %v617 = mul i64 %v616, 6364136223846793005
  %v618 = xor i64 %v617, %v615
  %v619 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 39), align 8
  %v620 = call i64 @llvm.fshl.i64(i64 %v618, i64 %v618, i64 7)
  %v621 = mul i64 %v620, 6364136223846793005
  %v622 = xor i64 %v621, %v619
  %v623 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 40), align 8
  %v624 = call i64 @llvm.fshl.i64(i64 %v622, i64 %v622, i64 7)
  %v625 = mul i64 %v624, 6364136223846793005
  %v626 = xor i64 %v625, %v623
  %v627 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 41), align 8
  %v628 = call i64 @llvm.fshl.i64(i64 %v626, i64 %v626, i64 7)
  %v629 = mul i64 %v628, 6364136223846793005
  %v630 = xor i64 %v629, %v627
  %v631 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 42), align 8
  %v632 = call i64 @llvm.fshl.i64(i64 %v630, i64 %v630, i64 7)
  %v633 = mul i64 %v632, 6364136223846793005
  %v634 = xor i64 %v633, %v631
  %v635 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 43), align 8
  %v636 = call i64 @llvm.fshl.i64(i64 %v634, i64 %v634, i64 7)
  %v637 = mul i64 %v636, 6364136223846793005
  %v638 = xor i64 %v637, %v635
  %v639 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 44), align 8
  %v640 = call i64 @llvm.fshl.i64(i64 %v638, i64 %v638, i64 7)
  %v641 = mul i64 %v640, 6364136223846793005
  %v642 = xor i64 %v641, %v639
  %v643 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 45), align 8
  %v644 = call i64 @llvm.fshl.i64(i64 %v642, i64 %v642, i64 7)
  %v645 = mul i64 %v644, 6364136223846793005
  %v646 = xor i64 %v645, %v643
  %v647 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 46), align 8
  %v648 = call i64 @llvm.fshl.i64(i64 %v646, i64 %v646, i64 7)
  %v649 = mul i64 %v648, 6364136223846793005
  %v650 = xor i64 %v649, %v647
  %v651 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 47), align 8
  %v652 = call i64 @llvm.fshl.i64(i64 %v650, i64 %v650, i64 7)
  %v653 = mul i64 %v652, 6364136223846793005
  %v654 = xor i64 %v653, %v651
  %v655 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 48), align 8
  %v656 = call i64 @llvm.fshl.i64(i64 %v654, i64 %v654, i64 7)
  %v657 = mul i64 %v656, 6364136223846793005
  %v658 = xor i64 %v657, %v655
  %v659 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 49), align 8
  %v660 = call i64 @llvm.fshl.i64(i64 %v658, i64 %v658, i64 7)
  %v661 = mul i64 %v660, 6364136223846793005
  %v662 = xor i64 %v661, %v659
  %v663 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 50), align 8
  %v664 = call i64 @llvm.fshl.i64(i64 %v662, i64 %v662, i64 7)
  %v665 = mul i64 %v664, 6364136223846793005
  %v666 = xor i64 %v665, %v663
  %v667 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 51), align 8
  %v668 = call i64 @llvm.fshl.i64(i64 %v666, i64 %v666, i64 7)
  %v669 = mul i64 %v668, 6364136223846793005
  %v670 = xor i64 %v669, %v667
  %v671 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 52), align 8
  %v672 = call i64 @llvm.fshl.i64(i64 %v670, i64 %v670, i64 7)
  %v673 = mul i64 %v672, 6364136223846793005
  %v674 = xor i64 %v673, %v671
  %v675 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 53), align 8
  %v676 = call i64 @llvm.fshl.i64(i64 %v674, i64 %v674, i64 7)
  %v677 = mul i64 %v676, 6364136223846793005
  %v678 = xor i64 %v677, %v675
  %v679 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 54), align 8
  %v680 = call i64 @llvm.fshl.i64(i64 %v678, i64 %v678, i64 7)
  %v681 = mul i64 %v680, 6364136223846793005
  %v682 = xor i64 %v681, %v679
  %v683 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 55), align 8
  %v684 = call i64 @llvm.fshl.i64(i64 %v682, i64 %v682, i64 7)
  %v685 = mul i64 %v684, 6364136223846793005
  %v686 = xor i64 %v685, %v683
  %v687 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 56), align 8
  %v688 = call i64 @llvm.fshl.i64(i64 %v686, i64 %v686, i64 7)
  %v689 = mul i64 %v688, 6364136223846793005
  %v690 = xor i64 %v689, %v687
  %v691 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 57), align 8
  %v692 = call i64 @llvm.fshl.i64(i64 %v690, i64 %v690, i64 7)
  %v693 = mul i64 %v692, 6364136223846793005
  %v694 = xor i64 %v693, %v691
  %v695 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 58), align 8
  %v696 = call i64 @llvm.fshl.i64(i64 %v694, i64 %v694, i64 7)
  %v697 = mul i64 %v696, 6364136223846793005
  %v698 = xor i64 %v697, %v695
  %v699 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 59), align 8
  %v700 = call i64 @llvm.fshl.i64(i64 %v698, i64 %v698, i64 7)
  %v701 = mul i64 %v700, 6364136223846793005
  %v702 = xor i64 %v701, %v699
  %v703 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 60), align 8
  %v704 = call i64 @llvm.fshl.i64(i64 %v702, i64 %v702, i64 7)
  %v705 = mul i64 %v704, 6364136223846793005
  %v706 = xor i64 %v705, %v703
  %v707 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 61), align 8
  %v708 = call i64 @llvm.fshl.i64(i64 %v706, i64 %v706, i64 7)
  %v709 = mul i64 %v708, 6364136223846793005
  %v710 = xor i64 %v709, %v707
  %v711 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 62), align 8
  %v712 = call i64 @llvm.fshl.i64(i64 %v710, i64 %v710, i64 7)
  %v713 = mul i64 %v712, 6364136223846793005
  %v714 = xor i64 %v713, %v711
  %v715 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g0, i64 0, i64 63), align 8
  %v716 = call i64 @llvm.fshl.i64(i64 %v714, i64 %v714, i64 7)
  %v717 = mul i64 %v716, 6364136223846793005
  %v718 = xor i64 %v717, %v715
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v718)
  %v719 = load i32, ptr @g1, align 4
  %v720 = zext i32 %v719 to i64
  %v721 = call i64 @llvm.fshl.i64(i64 %v718, i64 %v718, i64 7)
  %v722 = mul i64 %v721, 6364136223846793005
  %v723 = xor i64 %v722, %v720
  %v724 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 1), align 4
  %v725 = zext i32 %v724 to i64
  %v726 = call i64 @llvm.fshl.i64(i64 %v723, i64 %v723, i64 7)
  %v727 = mul i64 %v726, 6364136223846793005
  %v728 = xor i64 %v727, %v725
  %v729 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 2), align 4
  %v730 = zext i32 %v729 to i64
  %v731 = call i64 @llvm.fshl.i64(i64 %v728, i64 %v728, i64 7)
  %v732 = mul i64 %v731, 6364136223846793005
  %v733 = xor i64 %v732, %v730
  %v734 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 3), align 4
  %v735 = zext i32 %v734 to i64
  %v736 = call i64 @llvm.fshl.i64(i64 %v733, i64 %v733, i64 7)
  %v737 = mul i64 %v736, 6364136223846793005
  %v738 = xor i64 %v737, %v735
  %v739 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 4), align 4
  %v740 = zext i32 %v739 to i64
  %v741 = call i64 @llvm.fshl.i64(i64 %v738, i64 %v738, i64 7)
  %v742 = mul i64 %v741, 6364136223846793005
  %v743 = xor i64 %v742, %v740
  %v744 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 5), align 4
  %v745 = zext i32 %v744 to i64
  %v746 = call i64 @llvm.fshl.i64(i64 %v743, i64 %v743, i64 7)
  %v747 = mul i64 %v746, 6364136223846793005
  %v748 = xor i64 %v747, %v745
  %v749 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 6), align 4
  %v750 = zext i32 %v749 to i64
  %v751 = call i64 @llvm.fshl.i64(i64 %v748, i64 %v748, i64 7)
  %v752 = mul i64 %v751, 6364136223846793005
  %v753 = xor i64 %v752, %v750
  %v754 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 7), align 4
  %v755 = zext i32 %v754 to i64
  %v756 = call i64 @llvm.fshl.i64(i64 %v753, i64 %v753, i64 7)
  %v757 = mul i64 %v756, 6364136223846793005
  %v758 = xor i64 %v757, %v755
  %v759 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 8), align 4
  %v760 = zext i32 %v759 to i64
  %v761 = call i64 @llvm.fshl.i64(i64 %v758, i64 %v758, i64 7)
  %v762 = mul i64 %v761, 6364136223846793005
  %v763 = xor i64 %v762, %v760
  %v764 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 9), align 4
  %v765 = zext i32 %v764 to i64
  %v766 = call i64 @llvm.fshl.i64(i64 %v763, i64 %v763, i64 7)
  %v767 = mul i64 %v766, 6364136223846793005
  %v768 = xor i64 %v767, %v765
  %v769 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 10), align 4
  %v770 = zext i32 %v769 to i64
  %v771 = call i64 @llvm.fshl.i64(i64 %v768, i64 %v768, i64 7)
  %v772 = mul i64 %v771, 6364136223846793005
  %v773 = xor i64 %v772, %v770
  %v774 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 11), align 4
  %v775 = zext i32 %v774 to i64
  %v776 = call i64 @llvm.fshl.i64(i64 %v773, i64 %v773, i64 7)
  %v777 = mul i64 %v776, 6364136223846793005
  %v778 = xor i64 %v777, %v775
  %v779 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 12), align 4
  %v780 = zext i32 %v779 to i64
  %v781 = call i64 @llvm.fshl.i64(i64 %v778, i64 %v778, i64 7)
  %v782 = mul i64 %v781, 6364136223846793005
  %v783 = xor i64 %v782, %v780
  %v784 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 13), align 4
  %v785 = zext i32 %v784 to i64
  %v786 = call i64 @llvm.fshl.i64(i64 %v783, i64 %v783, i64 7)
  %v787 = mul i64 %v786, 6364136223846793005
  %v788 = xor i64 %v787, %v785
  %v789 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 14), align 4
  %v790 = zext i32 %v789 to i64
  %v791 = call i64 @llvm.fshl.i64(i64 %v788, i64 %v788, i64 7)
  %v792 = mul i64 %v791, 6364136223846793005
  %v793 = xor i64 %v792, %v790
  %v794 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 15), align 4
  %v795 = zext i32 %v794 to i64
  %v796 = call i64 @llvm.fshl.i64(i64 %v793, i64 %v793, i64 7)
  %v797 = mul i64 %v796, 6364136223846793005
  %v798 = xor i64 %v797, %v795
  %v799 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 16), align 4
  %v800 = zext i32 %v799 to i64
  %v801 = call i64 @llvm.fshl.i64(i64 %v798, i64 %v798, i64 7)
  %v802 = mul i64 %v801, 6364136223846793005
  %v803 = xor i64 %v802, %v800
  %v804 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 17), align 4
  %v805 = zext i32 %v804 to i64
  %v806 = call i64 @llvm.fshl.i64(i64 %v803, i64 %v803, i64 7)
  %v807 = mul i64 %v806, 6364136223846793005
  %v808 = xor i64 %v807, %v805
  %v809 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 18), align 4
  %v810 = zext i32 %v809 to i64
  %v811 = call i64 @llvm.fshl.i64(i64 %v808, i64 %v808, i64 7)
  %v812 = mul i64 %v811, 6364136223846793005
  %v813 = xor i64 %v812, %v810
  %v814 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 19), align 4
  %v815 = zext i32 %v814 to i64
  %v816 = call i64 @llvm.fshl.i64(i64 %v813, i64 %v813, i64 7)
  %v817 = mul i64 %v816, 6364136223846793005
  %v818 = xor i64 %v817, %v815
  %v819 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 20), align 4
  %v820 = zext i32 %v819 to i64
  %v821 = call i64 @llvm.fshl.i64(i64 %v818, i64 %v818, i64 7)
  %v822 = mul i64 %v821, 6364136223846793005
  %v823 = xor i64 %v822, %v820
  %v824 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 21), align 4
  %v825 = zext i32 %v824 to i64
  %v826 = call i64 @llvm.fshl.i64(i64 %v823, i64 %v823, i64 7)
  %v827 = mul i64 %v826, 6364136223846793005
  %v828 = xor i64 %v827, %v825
  %v829 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 22), align 4
  %v830 = zext i32 %v829 to i64
  %v831 = call i64 @llvm.fshl.i64(i64 %v828, i64 %v828, i64 7)
  %v832 = mul i64 %v831, 6364136223846793005
  %v833 = xor i64 %v832, %v830
  %v834 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 23), align 4
  %v835 = zext i32 %v834 to i64
  %v836 = call i64 @llvm.fshl.i64(i64 %v833, i64 %v833, i64 7)
  %v837 = mul i64 %v836, 6364136223846793005
  %v838 = xor i64 %v837, %v835
  %v839 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 24), align 4
  %v840 = zext i32 %v839 to i64
  %v841 = call i64 @llvm.fshl.i64(i64 %v838, i64 %v838, i64 7)
  %v842 = mul i64 %v841, 6364136223846793005
  %v843 = xor i64 %v842, %v840
  %v844 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 25), align 4
  %v845 = zext i32 %v844 to i64
  %v846 = call i64 @llvm.fshl.i64(i64 %v843, i64 %v843, i64 7)
  %v847 = mul i64 %v846, 6364136223846793005
  %v848 = xor i64 %v847, %v845
  %v849 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 26), align 4
  %v850 = zext i32 %v849 to i64
  %v851 = call i64 @llvm.fshl.i64(i64 %v848, i64 %v848, i64 7)
  %v852 = mul i64 %v851, 6364136223846793005
  %v853 = xor i64 %v852, %v850
  %v854 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 27), align 4
  %v855 = zext i32 %v854 to i64
  %v856 = call i64 @llvm.fshl.i64(i64 %v853, i64 %v853, i64 7)
  %v857 = mul i64 %v856, 6364136223846793005
  %v858 = xor i64 %v857, %v855
  %v859 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 28), align 4
  %v860 = zext i32 %v859 to i64
  %v861 = call i64 @llvm.fshl.i64(i64 %v858, i64 %v858, i64 7)
  %v862 = mul i64 %v861, 6364136223846793005
  %v863 = xor i64 %v862, %v860
  %v864 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 29), align 4
  %v865 = zext i32 %v864 to i64
  %v866 = call i64 @llvm.fshl.i64(i64 %v863, i64 %v863, i64 7)
  %v867 = mul i64 %v866, 6364136223846793005
  %v868 = xor i64 %v867, %v865
  %v869 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 30), align 4
  %v870 = zext i32 %v869 to i64
  %v871 = call i64 @llvm.fshl.i64(i64 %v868, i64 %v868, i64 7)
  %v872 = mul i64 %v871, 6364136223846793005
  %v873 = xor i64 %v872, %v870
  %v874 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 31), align 4
  %v875 = zext i32 %v874 to i64
  %v876 = call i64 @llvm.fshl.i64(i64 %v873, i64 %v873, i64 7)
  %v877 = mul i64 %v876, 6364136223846793005
  %v878 = xor i64 %v877, %v875
  %v879 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 32), align 4
  %v880 = zext i32 %v879 to i64
  %v881 = call i64 @llvm.fshl.i64(i64 %v878, i64 %v878, i64 7)
  %v882 = mul i64 %v881, 6364136223846793005
  %v883 = xor i64 %v882, %v880
  %v884 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 33), align 4
  %v885 = zext i32 %v884 to i64
  %v886 = call i64 @llvm.fshl.i64(i64 %v883, i64 %v883, i64 7)
  %v887 = mul i64 %v886, 6364136223846793005
  %v888 = xor i64 %v887, %v885
  %v889 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 34), align 4
  %v890 = zext i32 %v889 to i64
  %v891 = call i64 @llvm.fshl.i64(i64 %v888, i64 %v888, i64 7)
  %v892 = mul i64 %v891, 6364136223846793005
  %v893 = xor i64 %v892, %v890
  %v894 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 35), align 4
  %v895 = zext i32 %v894 to i64
  %v896 = call i64 @llvm.fshl.i64(i64 %v893, i64 %v893, i64 7)
  %v897 = mul i64 %v896, 6364136223846793005
  %v898 = xor i64 %v897, %v895
  %v899 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 36), align 4
  %v900 = zext i32 %v899 to i64
  %v901 = call i64 @llvm.fshl.i64(i64 %v898, i64 %v898, i64 7)
  %v902 = mul i64 %v901, 6364136223846793005
  %v903 = xor i64 %v902, %v900
  %v904 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 37), align 4
  %v905 = zext i32 %v904 to i64
  %v906 = call i64 @llvm.fshl.i64(i64 %v903, i64 %v903, i64 7)
  %v907 = mul i64 %v906, 6364136223846793005
  %v908 = xor i64 %v907, %v905
  %v909 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 38), align 4
  %v910 = zext i32 %v909 to i64
  %v911 = call i64 @llvm.fshl.i64(i64 %v908, i64 %v908, i64 7)
  %v912 = mul i64 %v911, 6364136223846793005
  %v913 = xor i64 %v912, %v910
  %v914 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 39), align 4
  %v915 = zext i32 %v914 to i64
  %v916 = call i64 @llvm.fshl.i64(i64 %v913, i64 %v913, i64 7)
  %v917 = mul i64 %v916, 6364136223846793005
  %v918 = xor i64 %v917, %v915
  %v919 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 40), align 4
  %v920 = zext i32 %v919 to i64
  %v921 = call i64 @llvm.fshl.i64(i64 %v918, i64 %v918, i64 7)
  %v922 = mul i64 %v921, 6364136223846793005
  %v923 = xor i64 %v922, %v920
  %v924 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 41), align 4
  %v925 = zext i32 %v924 to i64
  %v926 = call i64 @llvm.fshl.i64(i64 %v923, i64 %v923, i64 7)
  %v927 = mul i64 %v926, 6364136223846793005
  %v928 = xor i64 %v927, %v925
  %v929 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 42), align 4
  %v930 = zext i32 %v929 to i64
  %v931 = call i64 @llvm.fshl.i64(i64 %v928, i64 %v928, i64 7)
  %v932 = mul i64 %v931, 6364136223846793005
  %v933 = xor i64 %v932, %v930
  %v934 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 43), align 4
  %v935 = zext i32 %v934 to i64
  %v936 = call i64 @llvm.fshl.i64(i64 %v933, i64 %v933, i64 7)
  %v937 = mul i64 %v936, 6364136223846793005
  %v938 = xor i64 %v937, %v935
  %v939 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 44), align 4
  %v940 = zext i32 %v939 to i64
  %v941 = call i64 @llvm.fshl.i64(i64 %v938, i64 %v938, i64 7)
  %v942 = mul i64 %v941, 6364136223846793005
  %v943 = xor i64 %v942, %v940
  %v944 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 45), align 4
  %v945 = zext i32 %v944 to i64
  %v946 = call i64 @llvm.fshl.i64(i64 %v943, i64 %v943, i64 7)
  %v947 = mul i64 %v946, 6364136223846793005
  %v948 = xor i64 %v947, %v945
  %v949 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 46), align 4
  %v950 = zext i32 %v949 to i64
  %v951 = call i64 @llvm.fshl.i64(i64 %v948, i64 %v948, i64 7)
  %v952 = mul i64 %v951, 6364136223846793005
  %v953 = xor i64 %v952, %v950
  %v954 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 47), align 4
  %v955 = zext i32 %v954 to i64
  %v956 = call i64 @llvm.fshl.i64(i64 %v953, i64 %v953, i64 7)
  %v957 = mul i64 %v956, 6364136223846793005
  %v958 = xor i64 %v957, %v955
  %v959 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 48), align 4
  %v960 = zext i32 %v959 to i64
  %v961 = call i64 @llvm.fshl.i64(i64 %v958, i64 %v958, i64 7)
  %v962 = mul i64 %v961, 6364136223846793005
  %v963 = xor i64 %v962, %v960
  %v964 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 49), align 4
  %v965 = zext i32 %v964 to i64
  %v966 = call i64 @llvm.fshl.i64(i64 %v963, i64 %v963, i64 7)
  %v967 = mul i64 %v966, 6364136223846793005
  %v968 = xor i64 %v967, %v965
  %v969 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 50), align 4
  %v970 = zext i32 %v969 to i64
  %v971 = call i64 @llvm.fshl.i64(i64 %v968, i64 %v968, i64 7)
  %v972 = mul i64 %v971, 6364136223846793005
  %v973 = xor i64 %v972, %v970
  %v974 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 51), align 4
  %v975 = zext i32 %v974 to i64
  %v976 = call i64 @llvm.fshl.i64(i64 %v973, i64 %v973, i64 7)
  %v977 = mul i64 %v976, 6364136223846793005
  %v978 = xor i64 %v977, %v975
  %v979 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 52), align 4
  %v980 = zext i32 %v979 to i64
  %v981 = call i64 @llvm.fshl.i64(i64 %v978, i64 %v978, i64 7)
  %v982 = mul i64 %v981, 6364136223846793005
  %v983 = xor i64 %v982, %v980
  %v984 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 53), align 4
  %v985 = zext i32 %v984 to i64
  %v986 = call i64 @llvm.fshl.i64(i64 %v983, i64 %v983, i64 7)
  %v987 = mul i64 %v986, 6364136223846793005
  %v988 = xor i64 %v987, %v985
  %v989 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 54), align 4
  %v990 = zext i32 %v989 to i64
  %v991 = call i64 @llvm.fshl.i64(i64 %v988, i64 %v988, i64 7)
  %v992 = mul i64 %v991, 6364136223846793005
  %v993 = xor i64 %v992, %v990
  %v994 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 55), align 4
  %v995 = zext i32 %v994 to i64
  %v996 = call i64 @llvm.fshl.i64(i64 %v993, i64 %v993, i64 7)
  %v997 = mul i64 %v996, 6364136223846793005
  %v998 = xor i64 %v997, %v995
  %v999 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 56), align 4
  %v1000 = zext i32 %v999 to i64
  %v1001 = call i64 @llvm.fshl.i64(i64 %v998, i64 %v998, i64 7)
  %v1002 = mul i64 %v1001, 6364136223846793005
  %v1003 = xor i64 %v1002, %v1000
  %v1004 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 57), align 4
  %v1005 = zext i32 %v1004 to i64
  %v1006 = call i64 @llvm.fshl.i64(i64 %v1003, i64 %v1003, i64 7)
  %v1007 = mul i64 %v1006, 6364136223846793005
  %v1008 = xor i64 %v1007, %v1005
  %v1009 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 58), align 4
  %v1010 = zext i32 %v1009 to i64
  %v1011 = call i64 @llvm.fshl.i64(i64 %v1008, i64 %v1008, i64 7)
  %v1012 = mul i64 %v1011, 6364136223846793005
  %v1013 = xor i64 %v1012, %v1010
  %v1014 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 59), align 4
  %v1015 = zext i32 %v1014 to i64
  %v1016 = call i64 @llvm.fshl.i64(i64 %v1013, i64 %v1013, i64 7)
  %v1017 = mul i64 %v1016, 6364136223846793005
  %v1018 = xor i64 %v1017, %v1015
  %v1019 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 60), align 4
  %v1020 = zext i32 %v1019 to i64
  %v1021 = call i64 @llvm.fshl.i64(i64 %v1018, i64 %v1018, i64 7)
  %v1022 = mul i64 %v1021, 6364136223846793005
  %v1023 = xor i64 %v1022, %v1020
  %v1024 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 61), align 4
  %v1025 = zext i32 %v1024 to i64
  %v1026 = call i64 @llvm.fshl.i64(i64 %v1023, i64 %v1023, i64 7)
  %v1027 = mul i64 %v1026, 6364136223846793005
  %v1028 = xor i64 %v1027, %v1025
  %v1029 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 62), align 4
  %v1030 = zext i32 %v1029 to i64
  %v1031 = call i64 @llvm.fshl.i64(i64 %v1028, i64 %v1028, i64 7)
  %v1032 = mul i64 %v1031, 6364136223846793005
  %v1033 = xor i64 %v1032, %v1030
  %v1034 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g1, i64 0, i64 63), align 4
  %v1035 = zext i32 %v1034 to i64
  %v1036 = call i64 @llvm.fshl.i64(i64 %v1033, i64 %v1033, i64 7)
  %v1037 = mul i64 %v1036, 6364136223846793005
  %v1038 = xor i64 %v1037, %v1035
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1038)
  %v1039 = load i128, ptr @g2, align 16
  %v1040 = lshr i128 %v1039, 64
  %v1041 = trunc i128 %v1040 to i64
  %v1042 = trunc i128 %v1039 to i64
  %v1043 = xor i64 %v1041, %v1042
  %v1044 = call i64 @llvm.fshl.i64(i64 %v1038, i64 %v1038, i64 7)
  %v1045 = mul i64 %v1044, 6364136223846793005
  %v1046 = xor i64 %v1045, %v1043
  %v1047 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 1), align 16
  %v1048 = lshr i128 %v1047, 64
  %v1049 = trunc i128 %v1048 to i64
  %v1050 = trunc i128 %v1047 to i64
  %v1051 = xor i64 %v1049, %v1050
  %v1052 = call i64 @llvm.fshl.i64(i64 %v1046, i64 %v1046, i64 7)
  %v1053 = mul i64 %v1052, 6364136223846793005
  %v1054 = xor i64 %v1053, %v1051
  %v1055 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 2), align 16
  %v1056 = lshr i128 %v1055, 64
  %v1057 = trunc i128 %v1056 to i64
  %v1058 = trunc i128 %v1055 to i64
  %v1059 = xor i64 %v1057, %v1058
  %v1060 = call i64 @llvm.fshl.i64(i64 %v1054, i64 %v1054, i64 7)
  %v1061 = mul i64 %v1060, 6364136223846793005
  %v1062 = xor i64 %v1061, %v1059
  %v1063 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 3), align 16
  %v1064 = lshr i128 %v1063, 64
  %v1065 = trunc i128 %v1064 to i64
  %v1066 = trunc i128 %v1063 to i64
  %v1067 = xor i64 %v1065, %v1066
  %v1068 = call i64 @llvm.fshl.i64(i64 %v1062, i64 %v1062, i64 7)
  %v1069 = mul i64 %v1068, 6364136223846793005
  %v1070 = xor i64 %v1069, %v1067
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1070)
  %v1071 = load i32, ptr @g3, align 4
  %v1072 = zext i32 %v1071 to i64
  %v1073 = call i64 @llvm.fshl.i64(i64 %v1070, i64 %v1070, i64 7)
  %v1074 = mul i64 %v1073, 6364136223846793005
  %v1075 = xor i64 %v1074, %v1072
  %v1076 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 1), align 4
  %v1077 = zext i32 %v1076 to i64
  %v1078 = call i64 @llvm.fshl.i64(i64 %v1075, i64 %v1075, i64 7)
  %v1079 = mul i64 %v1078, 6364136223846793005
  %v1080 = xor i64 %v1079, %v1077
  %v1081 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 2), align 4
  %v1082 = zext i32 %v1081 to i64
  %v1083 = call i64 @llvm.fshl.i64(i64 %v1080, i64 %v1080, i64 7)
  %v1084 = mul i64 %v1083, 6364136223846793005
  %v1085 = xor i64 %v1084, %v1082
  %v1086 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 3), align 4
  %v1087 = zext i32 %v1086 to i64
  %v1088 = call i64 @llvm.fshl.i64(i64 %v1085, i64 %v1085, i64 7)
  %v1089 = mul i64 %v1088, 6364136223846793005
  %v1090 = xor i64 %v1089, %v1087
  %v1091 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 4), align 4
  %v1092 = zext i32 %v1091 to i64
  %v1093 = call i64 @llvm.fshl.i64(i64 %v1090, i64 %v1090, i64 7)
  %v1094 = mul i64 %v1093, 6364136223846793005
  %v1095 = xor i64 %v1094, %v1092
  %v1096 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 5), align 4
  %v1097 = zext i32 %v1096 to i64
  %v1098 = call i64 @llvm.fshl.i64(i64 %v1095, i64 %v1095, i64 7)
  %v1099 = mul i64 %v1098, 6364136223846793005
  %v1100 = xor i64 %v1099, %v1097
  %v1101 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 6), align 4
  %v1102 = zext i32 %v1101 to i64
  %v1103 = call i64 @llvm.fshl.i64(i64 %v1100, i64 %v1100, i64 7)
  %v1104 = mul i64 %v1103, 6364136223846793005
  %v1105 = xor i64 %v1104, %v1102
  %v1106 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g3, i64 0, i64 7), align 4
  %v1107 = zext i32 %v1106 to i64
  %v1108 = call i64 @llvm.fshl.i64(i64 %v1105, i64 %v1105, i64 7)
  %v1109 = mul i64 %v1108, 6364136223846793005
  %v1110 = xor i64 %v1109, %v1107
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1110)
  %v1111 = load i64, ptr @g4, align 8
  %v1112 = call i64 @llvm.fshl.i64(i64 %v1110, i64 %v1110, i64 7)
  %v1113 = mul i64 %v1112, 6364136223846793005
  %v1114 = xor i64 %v1113, %v1111
  %v1115 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g4, i64 0, i64 1), align 8
  %v1116 = call i64 @llvm.fshl.i64(i64 %v1114, i64 %v1114, i64 7)
  %v1117 = mul i64 %v1116, 6364136223846793005
  %v1118 = xor i64 %v1117, %v1115
  %v1119 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g4, i64 0, i64 2), align 8
  %v1120 = call i64 @llvm.fshl.i64(i64 %v1118, i64 %v1118, i64 7)
  %v1121 = mul i64 %v1120, 6364136223846793005
  %v1122 = xor i64 %v1121, %v1119
  %v1123 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g4, i64 0, i64 3), align 8
  %v1124 = call i64 @llvm.fshl.i64(i64 %v1122, i64 %v1122, i64 7)
  %v1125 = mul i64 %v1124, 6364136223846793005
  %v1126 = xor i64 %v1125, %v1123
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1126)
  %v1127 = load i32, ptr @g5, align 4
  %v1128 = zext i32 %v1127 to i64
  %v1129 = call i64 @llvm.fshl.i64(i64 %v1126, i64 %v1126, i64 7)
  %v1130 = mul i64 %v1129, 6364136223846793005
  %v1131 = xor i64 %v1130, %v1128
  %v1132 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g5, i64 0, i64 1), align 4
  %v1133 = zext i32 %v1132 to i64
  %v1134 = call i64 @llvm.fshl.i64(i64 %v1131, i64 %v1131, i64 7)
  %v1135 = mul i64 %v1134, 6364136223846793005
  %v1136 = xor i64 %v1135, %v1133
  %v1137 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g5, i64 0, i64 2), align 4
  %v1138 = zext i32 %v1137 to i64
  %v1139 = call i64 @llvm.fshl.i64(i64 %v1136, i64 %v1136, i64 7)
  %v1140 = mul i64 %v1139, 6364136223846793005
  %v1141 = xor i64 %v1140, %v1138
  %v1142 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g5, i64 0, i64 3), align 4
  %v1143 = zext i32 %v1142 to i64
  %v1144 = call i64 @llvm.fshl.i64(i64 %v1141, i64 %v1141, i64 7)
  %v1145 = mul i64 %v1144, 6364136223846793005
  %v1146 = xor i64 %v1145, %v1143
  %v1147 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g5, i64 0, i64 4), align 4
  %v1148 = zext i32 %v1147 to i64
  %v1149 = call i64 @llvm.fshl.i64(i64 %v1146, i64 %v1146, i64 7)
  %v1150 = mul i64 %v1149, 6364136223846793005
  %v1151 = xor i64 %v1150, %v1148
  %v1152 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g5, i64 0, i64 5), align 4
  %v1153 = zext i32 %v1152 to i64
  %v1154 = call i64 @llvm.fshl.i64(i64 %v1151, i64 %v1151, i64 7)
  %v1155 = mul i64 %v1154, 6364136223846793005
  %v1156 = xor i64 %v1155, %v1153
  %v1157 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g5, i64 0, i64 6), align 4
  %v1158 = zext i32 %v1157 to i64
  %v1159 = call i64 @llvm.fshl.i64(i64 %v1156, i64 %v1156, i64 7)
  %v1160 = mul i64 %v1159, 6364136223846793005
  %v1161 = xor i64 %v1160, %v1158
  %v1162 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g5, i64 0, i64 7), align 4
  %v1163 = zext i32 %v1162 to i64
  %v1164 = call i64 @llvm.fshl.i64(i64 %v1161, i64 %v1161, i64 7)
  %v1165 = mul i64 %v1164, 6364136223846793005
  %v1166 = xor i64 %v1165, %v1163
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1166)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.abs.i1(i1, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.ctlz.i1(i1, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.abs.i128(i128, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ctpop.i128(i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.fshr.i128(i128, i128, i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ssub.sat.i128(i128, i128) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ctpop.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.smin.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.umin.i8(i8, i8) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.usub.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #2

; uselistorder directives
uselistorder ptr @printf, { 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.abs.i32, { 1, 0 }
uselistorder ptr @llvm.bitreverse.i32, { 1, 0 }
uselistorder ptr @llvm.abs.i64, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 158, 157, 156, 155, 154, 153, 152, 151, 150, 149, 148, 147, 146, 145, 144, 143, 142, 141, 140, 139, 138, 137, 136, 135, 134, 133, 132, 131, 130, 129, 128, 127, 126, 125, 124, 123, 122, 121, 120, 119, 118, 117, 116, 115, 114, 113, 112, 111, 110, 109, 108, 107, 106, 105, 104, 103, 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.memcpy.p0.p0.i64, { 2, 1, 0 }
uselistorder ptr @llvm.memset.p0.i64, { 2, 1, 0 }

attributes #0 = { noinline }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
