; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-15/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [4 x i32] [i32 1137826966, i32 1, i32 -2147483648, i32 -2147483648]
@g1 = global [8 x i32] [i32 1, i32 615634548, i32 131072, i32 -2147483648, i32 2097152, i32 -1, i32 0, i32 2147483647]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i64 @f0(i32 %p0, i32 %p1, i128 %p2) {
entry:
  %v1 = call i128 @llvm.ctpop.i128(i128 %p2)
  %v2 = trunc i128 %p2 to i64
  %v3 = mul i64 %v2, %v2
  %v4 = icmp uge i64 %v3, %v3
  %v5 = select i1 %v4, i64 %v2, i64 %v2
  %v6 = add i1 %v4, %v4
  %v9 = sext i1 %v6 to i8
  %v10 = and i8 -128, 7
  %v11 = or i8 %v10, 1
  %v12 = mul i8 %v11, 1
  br label %b7

b7:                                               ; preds = %b7, %entry
  %i13 = phi i8 [ 0, %entry ], [ %v28, %b7 ]
  %c14 = phi i64 [ %v2, %entry ], [ %v25, %b7 ]
  %c15 = phi i8 [ %v9, %entry ], [ %i13, %b7 ]
  %c16 = phi i1 [ %v4, %entry ], [ true, %b7 ]
  %v17 = sub i64 %v5, %v3
  %v18 = or i64 %v17, %c14
  %v19 = add i64 %c14, %v17
  %v20 = or i64 %v17, %c14
  %v21 = and i64 %v20, 7
  %v22 = getelementptr inbounds i32, ptr @g1, i64 %v21
  store i32 %p1, ptr %v22, align 4
  %v23 = sub i32 %p1, %p1
  %v24 = or i64 %c14, 1
  %v25 = urem i64 %v2, %v24
  %v26 = and i64 %v5, 3
  %v27 = getelementptr inbounds i32, ptr @g0, i64 %v26
  store i32 %p1, ptr %v27, align 4
  %v28 = add i8 %i13, 1
  %v29 = icmp ult i8 %v28, %v12
  br i1 %v29, label %b7, label %b8

b8:                                               ; preds = %b7
  %v30 = phi i64 [ %v19, %b7 ]
  %v31 = phi i64 [ 9223372036854775807, %b7 ]
  %v32 = trunc i64 %v30 to i8
  %v33 = call i8 @llvm.ctpop.i8(i8 %v32)
  switch i64 -3988326371004423553, label %b35 [
    i64 14, label %b36
    i64 15, label %b36
  ]

b36:                                              ; preds = %b8, %b8
  %v37 = urem i64 %v30, 100000
  %v38 = xor i1 %v6, %v4
  %v39 = sub i1 %v4, true
  br label %b34

b35:                                              ; preds = %b8
  %v40 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  br label %b34

b34:                                              ; preds = %b35, %b36
  %v41 = phi i1 [ %v38, %b36 ], [ %v6, %b35 ]
  %v42 = phi i1 [ true, %b36 ], [ %v4, %b35 ]
  %v43 = phi i1 [ %v6, %b36 ], [ %v4, %b35 ]
  ret i64 %v5
}

define i32 @f1(i64 %p0, i32 %p1, i8 %p2, i64 %p3, i128 %p4, i64 %p5) {
entry:
  %v44 = trunc i64 %p3 to i16
  %v45 = mul i16 32767, %v44
  %v46 = icmp ule i64 2, %p0
  %v47 = select i1 %v46, i64 %p5, i64 %p3
  %v48 = call i64 @llvm.ctpop.i64(i64 %p0)
  %v49 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 5), align 4
  %v50 = or i64 %p3, %p5
  %v51 = and i64 %p0, 7
  %v52 = getelementptr inbounds i32, ptr @g1, i64 %v51
  store i32 %v49, ptr %v52, align 4
  %v55 = and i8 %p2, 7
  %v56 = or i8 %v55, 1
  %v57 = mul i8 %v56, 3
  br label %b53

b53:                                              ; preds = %b100, %entry
  %i58 = phi i8 [ 0, %entry ], [ %v120, %b100 ]
  %c59 = phi i32 [ %p1, %entry ], [ %c61, %b100 ]
  %c60 = phi i64 [ %v48, %entry ], [ %v91, %b100 ]
  %c61 = phi i32 [ %v49, %entry ], [ %c61, %b100 ]
  %c62 = phi i128 [ %p4, %entry ], [ %c62, %b100 ]
  %v63 = icmp uge i8 %i58, %i58
  %v64 = select i1 %v63, i128 %c62, i128 %c62
  %v65 = sub i32 %c59, %v49
  br i1 %v63, label %b66, label %b67

b66:                                              ; preds = %b53
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g0, i64 1, i1 false)
  %v69 = or i1 %v63, false
  br label %b70

b70:                                              ; preds = %b70, %b66
  %i72 = phi i64 [ 0, %b66 ], [ %v75, %b70 ]
  %c73 = phi i64 [ %v47, %b66 ], [ %v50, %b70 ]
  %v74 = add i128 8589934592, %p4
  %v75 = add i64 %i72, 3
  %v76 = icmp ne i64 %v75, 15
  br i1 %v76, label %b70, label %b71

b71:                                              ; preds = %b70
  %v77 = phi i64 [ %c60, %b70 ]
  %v78 = phi i64 [ %i72, %b70 ]
  %v79 = phi i128 [ -1, %b70 ]
  %v80 = and i64 %p5, 3
  %v81 = getelementptr inbounds i32, ptr @g0, i64 %v80
  %v82 = load i32, ptr %v81, align 4
  %v83 = lshr i16 %v45, 2
  %v84 = lshr i16 %v44, 2
  %v85 = add nuw i16 %v83, %v84
  %v86 = sub nsw i16 %v83, %v84
  br label %b68

b67:                                              ; preds = %b53
  %v87 = mul i128 %p4, %c62
  %v88 = xor i64 %v47, %v50
  %v89 = call i64 @f0(i32 %c61, i32 %c59, i128 %c62)
  %v90 = mul i32 %v49, %v49
  br label %b68

b68:                                              ; preds = %b67, %b71
  %v91 = phi i64 [ %v78, %b71 ], [ %c60, %b67 ]
  %v92 = phi i64 [ %c60, %b71 ], [ %v89, %b67 ]
  %v93 = and i1 false, false
  %v94 = lshr i1 %v63, %v93
  %v95 = and i64 9223372036854775807, 7
  %v96 = getelementptr inbounds i32, ptr @g1, i64 %v95
  %v97 = load i32, ptr %v96, align 4
  br i1 %v94, label %b98, label %b99

b98:                                              ; preds = %b68
  %v101 = and i64 %v47, 3
  %v102 = getelementptr inbounds i32, ptr @g0, i64 %v101
  store i32 %p1, ptr %v102, align 4
  %v103 = xor i32 %v97, %v49
  %v104 = sub i1 %v46, %v94
  %v105 = call i64 @llvm.usub.sat.i64(i64 %v91, i64 %v92)
  br label %b100

b99:                                              ; preds = %b68
  %v106 = and i1 %v94, %v46
  %v107 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  br i1 %v106, label %b108, label %b110

b108:                                             ; preds = %b99
  %v111 = icmp sge i16 %v44, %v45
  %v112 = zext i32 %v107 to i64
  %v113 = sub i64 1, %v112
  br label %b110

b110:                                             ; preds = %b108, %b99
  %v114 = phi i1 [ %v94, %b99 ], [ %v94, %b108 ]
  br label %b100

b100:                                             ; preds = %b110, %b98
  %v115 = phi i64 [ %v105, %b98 ], [ %c60, %b110 ]
  %v116 = phi i32 [ %v65, %b98 ], [ %v65, %b110 ]
  %v117 = phi i64 [ %v105, %b98 ], [ %c60, %b110 ]
  %v118 = and i64 %p3, 3
  %v119 = getelementptr inbounds i32, ptr @g0, i64 %v118
  store i32 %v65, ptr %v119, align 4
  %v120 = add i8 %i58, 3
  %v121 = icmp ne i8 %v120, %v57
  br i1 %v121, label %b53, label %b54

b54:                                              ; preds = %b100
  %v122 = phi i128 [ %p4, %b100 ]
  %v123 = phi i64 [ %v117, %b100 ]
  %v124 = phi i1 [ %v94, %b100 ]
  %v125 = mul i32 %p1, -2147483648
  %v126 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 2147483647, i32 %p1)
  %v127 = extractvalue { i32, i1 } %v126, 0
  %v128 = extractvalue { i32, i1 } %v126, 1
  %v129 = mul i1 %v124, %v124
  %v130 = and i64 3, 3
  %v131 = getelementptr inbounds i32, ptr @g0, i64 %v130
  store i32 %v49, ptr %v131, align 4
  %v132 = mul i32 %v125, %v127
  %v133 = and i16 -32768, 15
  %v134 = lshr i16 %v45, %v133
  %v135 = call i64 @llvm.fshr.i64(i64 %p3, i64 %p3, i64 %p3)
  %v136 = lshr i16 %v45, 2
  %v137 = lshr i16 %v45, 2
  %v138 = add nuw i16 %v136, %v137
  %v139 = sub nsw i16 %v136, %v137
  switch i64 %v50, label %b141 [
    i64 7, label %b142
    i64 11, label %b143
    i64 5, label %b144
    i64 4, label %b145
    i64 6, label %b142
    i64 14, label %b143
    i64 2, label %b144
  ]

b142:                                             ; preds = %b54, %b54
  %v146 = call i64 @llvm.fshr.i64(i64 %v123, i64 %v123, i64 %v135)
  br label %b140

b143:                                             ; preds = %b54, %b54
  br label %b140

b144:                                             ; preds = %b54, %b54
  br label %b140

b145:                                             ; preds = %b54
  br label %b140

b141:                                             ; preds = %b54
  br label %b140

b140:                                             ; preds = %b141, %b145, %b144, %b143, %b142
  %v147 = phi i64 [ 32768, %b142 ], [ %v135, %b143 ], [ 9223372036854775807, %b144 ], [ %v123, %b145 ], [ %v135, %b141 ]
  %v148 = phi i64 [ 1, %b142 ], [ %v50, %b143 ], [ %v50, %b144 ], [ %v123, %b145 ], [ %v123, %b141 ]
  %v149 = phi i64 [ %v146, %b142 ], [ %v50, %b143 ], [ %v123, %b144 ], [ %v135, %b145 ], [ -9223372036854775808, %b141 ]
  ret i32 %p1
}

define internal i128 @f2(i8 %p0, i128 %p1, i32 %p2) {
entry:
  %v150 = add i32 %p2, %p2
  %v151 = sext i32 %p2 to i64
  %v152 = and i64 %v151, 3
  %v153 = getelementptr inbounds i32, ptr @g0, i64 %v152
  store i32 %v150, ptr %v153, align 4
  %v154 = call i32 @llvm.bswap.i32(i32 %p2)
  %v155 = and i64 -9223372036854775808, 63
  %v156 = lshr i64 %v151, %v155
  %v157 = add i128 %p1, %p1
  br i1 false, label %b158, label %b159

b158:                                             ; preds = %entry
  %v161 = icmp ugt i32 -1235561056, %v150
  %v162 = select i1 %v161, i32 %v154, i32 %p2
  switch i8 %p0, label %b164 [
    i8 0, label %b165
    i8 5, label %b165
    i8 12, label %b165
    i8 10, label %b165
    i8 14, label %b165
    i8 7, label %b165
    i8 1, label %b165
    i8 8, label %b165
  ]

b165:                                             ; preds = %b158, %b158, %b158, %b158, %b158, %b158, %b158, %b158
  br i1 true, label %b166, label %b167

b166:                                             ; preds = %b165
  %v169 = and i32 %v150, 31
  %v170 = shl i32 %v154, %v169
  %v171 = add i32 %v170, %v162
  %v172 = or i32 %v171, %v162
  %v173 = sub i32 %v170, %v172
  br label %b168

b167:                                             ; preds = %b165
  %v174 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  %v175 = add i128 %p1, -9223372036854775808
  br i1 %v161, label %b176, label %b178

b176:                                             ; preds = %b167
  %v179 = add i64 %v156, %v156
  %v180 = add i64 992988532931737349, %v179
  %v181 = icmp sge i64 %v156, %v179
  %v182 = select i1 %v181, i64 -9223372036854775808, i64 %v180
  br label %b178

b178:                                             ; preds = %b176, %b167
  %v183 = phi i64 [ %v156, %b167 ], [ %v179, %b176 ]
  %v184 = phi i1 [ %v161, %b167 ], [ %v181, %b176 ]
  br i1 %v184, label %b185, label %b187

b185:                                             ; preds = %b178
  %v188 = add i32 %v154, %v174
  %v189 = mul i32 %v174, %v174
  %v190 = and i64 %v151, 7
  %v191 = getelementptr inbounds i32, ptr @g1, i64 %v190
  store i32 %v174, ptr %v191, align 4
  br label %b187

b187:                                             ; preds = %b185, %b178
  %v192 = phi i32 [ %v162, %b178 ], [ %v174, %b185 ]
  %v193 = phi i32 [ %v154, %b178 ], [ %v174, %b185 ]
  %v194 = phi i32 [ %v174, %b178 ], [ -2147483648, %b185 ]
  br label %b168

b168:                                             ; preds = %b187, %b166
  %v195 = phi i32 [ %v173, %b166 ], [ %v194, %b187 ]
  %v196 = phi i32 [ %v173, %b166 ], [ %v192, %b187 ]
  br label %b163

b164:                                             ; preds = %b158
  %v197 = lshr i64 %v156, 2
  %v198 = lshr i64 %v151, 2
  %v199 = add nsw i64 %v197, %v198
  %v200 = sub nsw i64 %v197, %v198
  %v201 = and i64 %v156, 3
  %v202 = getelementptr inbounds i32, ptr @g0, i64 %v201
  store i32 %v150, ptr %v202, align 4
  %v203 = add i64 %v151, %v151
  br label %b163

b163:                                             ; preds = %b164, %b168
  %v204 = phi i32 [ 16777216, %b168 ], [ %v154, %b164 ]
  %v205 = add i32 %v162, %v154
  %v206 = and i8 %p0, %p0
  br label %b160

b159:                                             ; preds = %entry
  %v207 = and i8 %p0, 7
  %v208 = lshr i8 %p0, %v207
  %v209 = and i64 %v156, 63
  %v210 = lshr i64 %v151, %v209
  br label %b160

b160:                                             ; preds = %b159, %b163
  %v211 = phi i32 [ %v162, %b163 ], [ %v150, %b159 ]
  %v212 = phi i1 [ %v161, %b163 ], [ false, %b159 ]
  %v213 = phi i1 [ %v161, %b163 ], [ false, %b159 ]
  %v214 = add i1 %v213, %v213
  %v215 = call i32 @f1(i64 %v151, i32 %v211, i8 %p0, i64 %v156, i128 2, i64 %v156)
  switch i8 %p0, label %b217 [
    i8 2, label %b218
    i8 12, label %b218
    i8 10, label %b218
    i8 8, label %b218
  ]

b218:                                             ; preds = %b160, %b160, %b160, %b160
  %v219 = add i64 %v151, %v156
  %v220 = and i64 %v151, 7
  %v221 = getelementptr inbounds i32, ptr @g1, i64 %v220
  store i32 %v211, ptr %v221, align 4
  %v222 = and i32 341790081, 31
  %v223 = lshr i32 %v154, %v222
  br label %b216

b217:                                             ; preds = %b160
  store i32 %v211, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 2), align 4
  br i1 %v212, label %b224, label %b226

b224:                                             ; preds = %b217
  %v227 = and i64 %v156, 7
  %v228 = getelementptr inbounds i32, ptr @g1, i64 %v227
  %v229 = load i32, ptr %v228, align 4
  br label %b226

b226:                                             ; preds = %b224, %b217
  %v230 = phi i32 [ -1, %b217 ], [ %v215, %b224 ]
  %v231 = phi i32 [ 3, %b217 ], [ %v211, %b224 ]
  br label %b216

b216:                                             ; preds = %b226, %b218
  %v232 = phi i64 [ %v151, %b218 ], [ %v156, %b226 ]
  %v233 = phi i32 [ %v211, %b218 ], [ %v230, %b226 ]
  %v234 = icmp uge i64 %v156, %v151
  %v235 = select i1 %v234, i32 %v150, i32 -2147483648
  %v236 = icmp sge i64 %v232, %v156
  %v237 = select i1 %v236, i64 %v232, i64 9223372036854775807
  %v238 = sub i8 %p0, %p0
  %v239 = add i1 %v234, %v234
  br i1 %v239, label %b240, label %b241

b240:                                             ; preds = %b216
  %v243 = add i1 %v234, false
  %v244 = or i32 %v233, %v233
  br label %b242

b241:                                             ; preds = %b216
  %v245 = and i64 %v232, 3
  %v246 = getelementptr inbounds i32, ptr @g0, i64 %v245
  store i32 %v154, ptr %v246, align 4
  %v247 = and i64 %v232, %v156
  %v248 = icmp ule i32 %v235, %v211
  %v249 = and i64 %v247, 3
  %v250 = getelementptr inbounds i32, ptr @g0, i64 %v249
  store i32 -2147483648, ptr %v250, align 4
  br label %b242

b242:                                             ; preds = %b241, %b240
  %v251 = phi i32 [ %v233, %b240 ], [ %v215, %b241 ]
  %v252 = phi i32 [ %v233, %b240 ], [ %v215, %b241 ]
  br i1 %v236, label %b253, label %b255

b253:                                             ; preds = %b242
  %v256 = call i32 @llvm.abs.i32(i32 %p2, i1 false)
  %v257 = sub i64 %v232, %v232
  br label %b255

b255:                                             ; preds = %b253, %b242
  %v258 = phi i32 [ 8192, %b242 ], [ %v256, %b253 ]
  %v259 = or i8 %v238, %p0
  %v260 = or i8 %p0, 1
  %v261 = udiv i8 0, %v260
  %v262 = mul i64 -1, %v237
  %v263 = icmp uge i64 %v232, %v237
  %v264 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  %v265 = and i64 %v156, 3
  %v266 = getelementptr inbounds i32, ptr @g0, i64 %v265
  %v267 = load i32, ptr %v266, align 4
  %v268 = icmp sge i64 %v232, %v151
  %v269 = select i1 %v268, i64 %v262, i64 %v232
  %v270 = call i64 @llvm.bswap.i64(i64 %v269)
  %v271 = and i64 %v270, 3
  %v272 = getelementptr inbounds i32, ptr @g0, i64 %v271
  %v273 = load i32, ptr %v272, align 4
  %v274 = mul i128 %p1, %p1
  %v275 = zext i8 %v238 to i16
  %v276 = icmp eq i16 8, %v275
  %v277 = urem i64 %v269, 512
  %v278 = and i32 %v154, 31
  %v279 = shl i32 %v258, %v278
  %v280 = add i32 %v264, %v211
  %v281 = and i64 %v262, 3
  %v282 = getelementptr inbounds i32, ptr @g0, i64 %v281
  %v283 = load i32, ptr %v282, align 4
  %v284 = sub i8 64, -66
  %v285 = sub i128 %v274, %p1
  br i1 %v239, label %b286, label %b287

b286:                                             ; preds = %b255
  %v289 = lshr i16 %v275, 2
  %v290 = lshr i16 %v275, 2
  %v291 = add nuw nsw i16 %v289, %v290
  %v292 = sub nsw i16 %v289, %v290
  %v293 = mul i32 %v258, %v150
  br label %b288

b287:                                             ; preds = %b255
  br label %b288

b288:                                             ; preds = %b287, %b286
  %v294 = phi i16 [ %v275, %b286 ], [ %v275, %b287 ]
  %v295 = phi i16 [ %v292, %b286 ], [ -3693, %b287 ]
  ret i128 %v157
}

define i32 @main() {
entry:
  %v296 = call i64 @f0(i32 0, i32 -81803987, i128 9223372036854775807)
  %v297 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v298 = mul i64 %v297, 6364136223846793005
  %v299 = xor i64 %v298, %v296
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v299)
  %v300 = call i64 @f0(i32 -1, i32 3, i128 -1)
  %v301 = call i64 @llvm.fshl.i64(i64 %v299, i64 %v299, i64 7)
  %v302 = mul i64 %v301, 6364136223846793005
  %v303 = xor i64 %v302, %v300
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v303)
  %v304 = call i32 @f1(i64 9223372036854775807, i32 2147483647, i8 -1, i64 -1, i128 -9223372036854775808, i64 -9223372036854775808)
  %v305 = zext i32 %v304 to i64
  %v306 = call i64 @llvm.fshl.i64(i64 %v303, i64 %v303, i64 7)
  %v307 = mul i64 %v306, 6364136223846793005
  %v308 = xor i64 %v307, %v305
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v308)
  %v309 = call i32 @f1(i64 -504593047829261297, i32 -2147483648, i8 -1, i64 34359738368, i128 8796093022208, i64 9223372036854775807)
  %v310 = zext i32 %v309 to i64
  %v311 = call i64 @llvm.fshl.i64(i64 %v308, i64 %v308, i64 7)
  %v312 = mul i64 %v311, 6364136223846793005
  %v313 = xor i64 %v312, %v310
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v313)
  %v314 = call i128 @f2(i8 127, i128 -1, i32 -1)
  %v315 = lshr i128 %v314, 64
  %v316 = trunc i128 %v315 to i64
  %v317 = trunc i128 %v314 to i64
  %v318 = xor i64 %v316, %v317
  %v319 = call i64 @llvm.fshl.i64(i64 %v313, i64 %v313, i64 7)
  %v320 = mul i64 %v319, 6364136223846793005
  %v321 = xor i64 %v320, %v318
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v321)
  %v322 = call i128 @f2(i8 1, i128 -1, i32 -2147483648)
  %v323 = lshr i128 %v322, 64
  %v324 = trunc i128 %v323 to i64
  %v325 = trunc i128 %v322 to i64
  %v326 = xor i64 %v324, %v325
  %v327 = call i64 @llvm.fshl.i64(i64 %v321, i64 %v321, i64 7)
  %v328 = mul i64 %v327, 6364136223846793005
  %v329 = xor i64 %v328, %v326
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v329)
  %v330 = load i32, ptr @g0, align 4
  %v331 = zext i32 %v330 to i64
  %v332 = call i64 @llvm.fshl.i64(i64 %v329, i64 %v329, i64 7)
  %v333 = mul i64 %v332, 6364136223846793005
  %v334 = xor i64 %v333, %v331
  %v335 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  %v336 = zext i32 %v335 to i64
  %v337 = call i64 @llvm.fshl.i64(i64 %v334, i64 %v334, i64 7)
  %v338 = mul i64 %v337, 6364136223846793005
  %v339 = xor i64 %v338, %v336
  %v340 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 2), align 4
  %v341 = zext i32 %v340 to i64
  %v342 = call i64 @llvm.fshl.i64(i64 %v339, i64 %v339, i64 7)
  %v343 = mul i64 %v342, 6364136223846793005
  %v344 = xor i64 %v343, %v341
  %v345 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  %v346 = zext i32 %v345 to i64
  %v347 = call i64 @llvm.fshl.i64(i64 %v344, i64 %v344, i64 7)
  %v348 = mul i64 %v347, 6364136223846793005
  %v349 = xor i64 %v348, %v346
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v349)
  %v350 = load i32, ptr @g1, align 4
  %v351 = zext i32 %v350 to i64
  %v352 = call i64 @llvm.fshl.i64(i64 %v349, i64 %v349, i64 7)
  %v353 = mul i64 %v352, 6364136223846793005
  %v354 = xor i64 %v353, %v351
  %v355 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 1), align 4
  %v356 = zext i32 %v355 to i64
  %v357 = call i64 @llvm.fshl.i64(i64 %v354, i64 %v354, i64 7)
  %v358 = mul i64 %v357, 6364136223846793005
  %v359 = xor i64 %v358, %v356
  %v360 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 2), align 4
  %v361 = zext i32 %v360 to i64
  %v362 = call i64 @llvm.fshl.i64(i64 %v359, i64 %v359, i64 7)
  %v363 = mul i64 %v362, 6364136223846793005
  %v364 = xor i64 %v363, %v361
  %v365 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 3), align 4
  %v366 = zext i32 %v365 to i64
  %v367 = call i64 @llvm.fshl.i64(i64 %v364, i64 %v364, i64 7)
  %v368 = mul i64 %v367, 6364136223846793005
  %v369 = xor i64 %v368, %v366
  %v370 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 4), align 4
  %v371 = zext i32 %v370 to i64
  %v372 = call i64 @llvm.fshl.i64(i64 %v369, i64 %v369, i64 7)
  %v373 = mul i64 %v372, 6364136223846793005
  %v374 = xor i64 %v373, %v371
  %v375 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 5), align 4
  %v376 = zext i32 %v375 to i64
  %v377 = call i64 @llvm.fshl.i64(i64 %v374, i64 %v374, i64 7)
  %v378 = mul i64 %v377, 6364136223846793005
  %v379 = xor i64 %v378, %v376
  %v380 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 6), align 4
  %v381 = zext i32 %v380 to i64
  %v382 = call i64 @llvm.fshl.i64(i64 %v379, i64 %v379, i64 7)
  %v383 = mul i64 %v382, 6364136223846793005
  %v384 = xor i64 %v383, %v381
  %v385 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 7), align 4
  %v386 = zext i32 %v385 to i64
  %v387 = call i64 @llvm.fshl.i64(i64 %v384, i64 %v384, i64 7)
  %v388 = mul i64 %v387, 6364136223846793005
  %v389 = xor i64 %v388, %v386
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v389)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ctpop.i128(i128) #0

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshr.i64(i64, i64, i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ctpop.i8(i8) #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #0

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
