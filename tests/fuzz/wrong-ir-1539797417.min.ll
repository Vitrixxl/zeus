; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-14/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [4 x i32] [i32 2147483647, i32 2147483647, i32 -2147483648, i32 -1]
@g1 = global [4 x i32] [i32 2147483647, i32 -520166527, i32 2147483647, i32 1024]
@g2 = global [16 x i64] [i64 -1985331683992533956, i64 -1, i64 2199023255552, i64 524288, i64 9223372036854775807, i64 -1, i64 -9223372036854775808, i64 -9223372036854775808, i64 3, i64 3, i64 7480096680381821977, i64 -1, i64 -1, i64 -4430752404913657572, i64 -9223372036854775808, i64 -9223372036854775808]
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: alwaysinline
define internal i64 @f0(i32 %p0, i64 %p1, i32 %p2, i63 %p3, i17 %p4, i64 %p5) #0 {
entry:
  %v1 = and i32 %p2, %p0
  %v2 = trunc i64 %p1 to i8
  %v3 = insertelement <2 x i32> zeroinitializer, i32 8388608, i32 0
  %v4 = sext i8 %v2 to i128
  %v5 = call i128 @llvm.umax.i128(i128 %v4, i128 16384)
  %v6 = add i64 %p5, %p1
  %v7 = and i8 %v2, 7
  %v8 = lshr i8 %v2, %v7
  br label %b9

b9:                                               ; preds = %b18, %entry
  %i11 = phi i8 [ 0, %entry ], [ %v52, %b18 ]
  %c12 = phi i63 [ %p3, %entry ], [ %c12, %b18 ]
  %v13 = mul i64 %v6, %v6
  %v14 = trunc i63 %c12 to i1
  %v15 = add i1 %v14, %v14
  store i64 %v6, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 13), align 8
  %v16 = trunc i128 %v4 to i16
  %v17 = and i16 %v16, 15
  switch i16 %v17, label %b19 [
    i16 7, label %b20
    i16 3, label %b21
    i16 2, label %b20
    i16 14, label %b21
    i16 15, label %b20
  ]

b20:                                              ; preds = %b9, %b9, %b9
  %v22 = and i64 %p1, 15
  %v23 = getelementptr inbounds i64, ptr @g2, i64 %v22
  store i64 %p1, ptr %v23, align 8
  br label %b18

b21:                                              ; preds = %b9, %b9
  br i1 false, label %b24, label %b26

b24:                                              ; preds = %b21
  %v27 = icmp sgt i32 %v1, %p2
  br label %b28

b28:                                              ; preds = %b28, %b24
  %i30 = phi i32 [ 0, %b24 ], [ %v34, %b28 ]
  %c31 = phi i32 [ 8, %b24 ], [ %i30, %b28 ]
  %c32 = phi i8 [ %i11, %b24 ], [ %i11, %b28 ]
  %v33 = urem i32 %i30, 1771193635
  %v34 = add i32 %i30, 3
  %v35 = icmp ne i32 %v34, 27
  br i1 %v35, label %b28, label %b29

b29:                                              ; preds = %b28
  %v36 = phi i32 [ %c31, %b28 ]
  %v37 = phi i8 [ 127, %b28 ]
  %v38 = phi i32 [ %i30, %b28 ]
  %v39 = and i64 9223372036854775807, %p1
  br label %b26

b26:                                              ; preds = %b29, %b21
  %v40 = phi i64 [ %v6, %b21 ], [ %v6, %b29 ]
  %v41 = phi i1 [ %v15, %b21 ], [ %v15, %b29 ]
  br label %b18

b19:                                              ; preds = %b9
  %v42 = sext i8 %v8 to i48
  %v43 = sub i48 140737488355327, %v42
  %v44 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 1), align 4
  br label %b18

b18:                                              ; preds = %b19, %b26, %b20
  %v45 = phi i1 [ %v14, %b20 ], [ %v15, %b26 ], [ %v15, %b19 ]
  %v46 = phi i1 [ %v14, %b20 ], [ %v15, %b26 ], [ %v15, %b19 ]
  %v47 = icmp slt i64 2097152, %v13
  %v48 = select i1 %v47, i64 %p1, i64 %p5
  %v49 = and i64 %v48, 15
  %v50 = getelementptr inbounds i64, ptr @g2, i64 %v49
  %v51 = load i64, ptr %v50, align 8
  %v52 = add i8 %i11, 2
  %v53 = icmp ne i8 %v52, 12
  br i1 %v53, label %b9, label %b10

b10:                                              ; preds = %b18
  %v54 = phi i1 [ %v45, %b18 ]
  %v55 = phi i64 [ %v48, %b18 ]
  %v56 = phi i8 [ %v2, %b18 ]
  %v57 = and i128 9223372036854775807, 127
  %v58 = ashr i128 %v5, %v57
  %v59 = trunc i63 %p3 to i32
  %v60 = insertelement <8 x i32> poison, i32 %v59, i32 0
  %v61 = shufflevector <8 x i32> %v60, <8 x i32> poison, <8 x i32> zeroinitializer
  %v62 = add <8 x i32> %v61, <i32 -1, i32 2147483647, i32 2048, i32 2147483647, i32 16, i32 2147483647, i32 1635880350, i32 -53667909>
  %v63 = xor <8 x i32> %v62, %v62
  %v64 = zext i32 %v1 to i64
  %v65 = insertelement <4 x i64> poison, i64 %v64, i32 0
  %v66 = shufflevector <4 x i64> %v65, <4 x i64> poison, <4 x i32> zeroinitializer
  %v67 = add <4 x i64> %v66, <i64 -1, i64 9223372036854775807, i64 9223372036854775807, i64 -9223372036854775808>
  %v68 = shufflevector <4 x i64> %v67, <4 x i64> %v67, <4 x i32> <i32 5, i32 7, i32 1, i32 1>
  %v69 = and i64 %v6, 3
  %v70 = getelementptr inbounds i32, ptr @g0, i64 %v69
  %v71 = load i32, ptr %v70, align 4
  br i1 %v54, label %b72, label %b73

b72:                                              ; preds = %b10
  %v75 = mul i64 %p5, %v6
  %v76 = mul <4 x i64> %v68, <i64 9223372036854775807, i64 9223372036854775807, i64 2199023255552, i64 -9223372036854775808>
  br label %b74

b73:                                              ; preds = %b10
  %v77 = load i32, ptr @g1, align 4
  %v78 = and i64 %v55, 3
  %v79 = getelementptr inbounds i32, ptr @g0, i64 %v78
  %v80 = load i32, ptr %v79, align 4
  store i64 %v64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 9), align 8
  br label %b74

b74:                                              ; preds = %b73, %b72
  %v81 = phi i64 [ %v64, %b72 ], [ %v55, %b73 ]
  %v82 = phi <4 x i64> [ %v68, %b72 ], [ %v67, %b73 ]
  %v83 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 9), align 8
  %v84 = and i64 %v64, 15
  %v85 = getelementptr inbounds i64, ptr @g2, i64 %v84
  %v86 = load i64, ptr %v85, align 8
  %v87 = trunc i64 %p1 to i32
  %v88 = insertelement <3 x i32> poison, i32 %v87, i32 0
  %v89 = shufflevector <3 x i32> %v88, <3 x i32> poison, <3 x i32> zeroinitializer
  %v90 = add <3 x i32> %v89, <i32 1, i32 -215716406, i32 3>
  %v91 = shufflevector <3 x i32> %v90, <3 x i32> %v90, <3 x i32> <i32 0, i32 3, i32 1>
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v56, i64 16, i1 false)
  %v92 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  %v93 = and i64 %v81, 3
  %v94 = getelementptr inbounds i32, ptr @g0, i64 %v93
  store i32 2097152, ptr %v94, align 4
  %v95 = trunc i64 %v81 to i32
  %v96 = and i64 %v6, 3
  %v97 = getelementptr inbounds i32, ptr @g1, i64 %v96
  %v98 = load i32, ptr %v97, align 4
  br i1 false, label %b99, label %b101

b99:                                              ; preds = %b74
  %v102 = insertelement <2 x i32> %v3, i32 %v98, i32 1
  %v103 = and i64 %v86, 15
  %v104 = getelementptr inbounds i64, ptr @g2, i64 %v103
  %v105 = load i64, ptr %v104, align 8
  %v106 = mul i32 %v98, %v98
  %v107 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 3), align 4
  %v108 = icmp sgt i8 %v2, %v56
  %v109 = select i1 %v108, i8 %v56, i8 %v2
  br label %b101

b101:                                             ; preds = %b99, %b74
  %v110 = phi i32 [ %v92, %b74 ], [ %v98, %b99 ]
  %v111 = and i64 %v86, 3
  %v112 = getelementptr inbounds i32, ptr @g0, i64 %v111
  %v113 = load i32, ptr %v112, align 4
  %v114 = and i64 %v64, 3
  %v115 = getelementptr inbounds i32, ptr @g0, i64 %v114
  %v116 = load i32, ptr %v115, align 4
  %v117 = lshr i32 %v116, 1
  %v118 = srem i32 %v117, 64
  %v119 = add i32 %v116, %v113
  %v120 = and i64 %p5, 15
  %v121 = getelementptr inbounds i64, ptr @g2, i64 %v120
  %v122 = load i64, ptr %v121, align 8
  %v123 = and i64 9223372036854775807, 3
  %v124 = getelementptr inbounds i32, ptr @g0, i64 %v123
  store i32 %v119, ptr %v124, align 4
  %v125 = sext i32 %v110 to i64
  %v126 = insertelement <2 x i64> poison, i64 %v125, i32 0
  %v127 = shufflevector <2 x i64> %v126, <2 x i64> poison, <2 x i32> zeroinitializer
  %v128 = add <2 x i64> %v127, splat (i64 -1)
  %v129 = and i32 2147483647, 1
  %v130 = extractelement <2 x i64> %v128, i32 %v129
  %v131 = trunc i64 %v86 to i16
  %v132 = call i16 @llvm.bitreverse.i16(i16 %v131)
  store i32 %v119, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 2), align 4
  %v133 = icmp sle i64 2, %v130
  br i1 %v133, label %b134, label %b135

b134:                                             ; preds = %b101
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v8, i64 15, i1 false)
  %v137 = trunc i64 %v64 to i5
  %v138 = sub i5 %v137, %v137
  br label %b136

b135:                                             ; preds = %b101
  br i1 %v133, label %b139, label %b141

b139:                                             ; preds = %b135
  %v142 = icmp ule <3 x i32> %v91, %v91
  %v143 = select <3 x i1> %v142, <3 x i32> <i32 2147483647, i32 32, i32 -1>, <3 x i32> %v91
  %v144 = trunc i64 %v86 to i16
  %v145 = insertelement <16 x i16> poison, i16 %v144, i32 0
  %v146 = shufflevector <16 x i16> %v145, <16 x i16> poison, <16 x i32> zeroinitializer
  %v147 = add <16 x i16> %v146, <i16 32767, i16 8192, i16 32767, i16 16, i16 -32768, i16 328, i16 128, i16 32767, i16 -266, i16 2048, i16 -32768, i16 -1, i16 16, i16 12869, i16 -32490, i16 -1>
  %v148 = insertelement <16 x i16> %v147, i16 %v131, i32 11
  br label %b141

b141:                                             ; preds = %b139, %b135
  %v149 = phi <3 x i32> [ %v90, %b135 ], [ %v143, %b139 ]
  %v150 = phi i16 [ %v131, %b135 ], [ %v132, %b139 ]
  br i1 %v133, label %b151, label %b152

b151:                                             ; preds = %b141
  %v154 = mul i64 %v122, %v122
  %v155 = add i32 %v118, %v118
  %v156 = and i64 %v125, 15
  %v157 = getelementptr inbounds i64, ptr @g2, i64 %v156
  store i64 %v154, ptr %v157, align 8
  %v158 = zext i8 %v2 to i16
  %v159 = insertelement <8 x i16> poison, i16 %v158, i32 0
  %v160 = shufflevector <8 x i16> %v159, <8 x i16> poison, <8 x i32> zeroinitializer
  %v161 = add <8 x i16> %v160, <i16 2, i16 2, i16 -1, i16 32441, i16 1024, i16 256, i16 -18705, i16 32767>
  %v162 = add <8 x i16> %v161, %v161
  br label %b153

b152:                                             ; preds = %b141
  %v163 = add <3 x i32> %v90, %v91
  %v164 = shufflevector <3 x i32> %v91, <3 x i32> %v149, <3 x i32> <i32 0, i32 3, i32 1>
  %v165 = urem i8 %v2, 1
  %v166 = call <4 x i64> @llvm.fshr.v4i64(<4 x i64> %v67, <4 x i64> %v67, <4 x i64> %v67)
  br label %b153

b153:                                             ; preds = %b152, %b151
  %v167 = phi i64 [ %v125, %b151 ], [ %v122, %b152 ]
  %v168 = phi <8 x i16> [ %v162, %b151 ], [ zeroinitializer, %b152 ]
  %v169 = extractelement <8 x i16> %v168, i32 4
  %v170 = and i64 %v122, 15
  %v171 = getelementptr inbounds i64, ptr @g2, i64 %v170
  %v172 = load i64, ptr %v171, align 8
  %v173 = add i32 %v118, %v119
  br label %b136

b136:                                             ; preds = %b153, %b134
  %v174 = phi i5 [ %v137, %b134 ], [ -16, %b153 ]
  %v175 = sub i32 %v116, 0
  %v176 = or <3 x i32> %v91, splat (i32 1)
  %v177 = lshr <3 x i32> %v90, splat (i32 1)
  %v178 = srem <3 x i32> %v177, %v176
  br i1 %v54, label %b179, label %b180

b179:                                             ; preds = %b136
  %v182 = and i64 %v83, 3
  %v183 = getelementptr inbounds i32, ptr @g0, i64 %v182
  %v184 = load i32, ptr %v183, align 4
  br label %b181

b180:                                             ; preds = %b136
  br label %b181

b181:                                             ; preds = %b180, %b179
  %v185 = phi i32 [ %v119, %b179 ], [ -2147483648, %b180 ]
  %v186 = phi i32 [ %v119, %b179 ], [ %v119, %b180 ]
  ret i64 %v125
}

define i32 @f1(i32 %p0, i32 %p1, i16 %p2) {
entry:
  %v187 = insertelement <2 x i32> poison, i32 %p1, i32 0
  %v188 = shufflevector <2 x i32> %v187, <2 x i32> poison, <2 x i32> zeroinitializer
  %v189 = add <2 x i32> %v188, zeroinitializer
  %v190 = call <2 x i32> @llvm.ctlz.v2i32(<2 x i32> %v189, i1 false)
  %v191 = zext i32 %p0 to i64
  %v192 = zext i32 %p1 to i63
  %v193 = call i64 @f0(i32 %p1, i64 %v191, i32 65536, i63 %v192, i17 0, i64 %v191)
  %v194 = xor i32 %p0, 1
  %v197 = and i64 %v193, 7
  %v198 = or i64 %v197, 1
  %v199 = mul i64 %v198, 3
  br label %b195

b195:                                             ; preds = %b195, %entry
  %i200 = phi i64 [ 0, %entry ], [ %v208, %b195 ]
  %c201 = phi i64 [ 2, %entry ], [ %v191, %b195 ]
  %c202 = phi i32 [ %p1, %entry ], [ %v194, %b195 ]
  %c203 = phi i32 [ %v194, %entry ], [ %c202, %b195 ]
  %v204 = insertelement <16 x i16> poison, i16 %p2, i32 0
  %v205 = shufflevector <16 x i16> %v204, <16 x i16> poison, <16 x i32> zeroinitializer
  %v206 = add <16 x i16> %v205, zeroinitializer
  %v207 = call <16 x i16> @llvm.smin.v16i16(<16 x i16> %v206, <16 x i16> %v206)
  %v208 = add i64 %i200, 3
  %v209 = icmp ult i64 %v208, %v199
  br i1 %v209, label %b195, label %b196

b196:                                             ; preds = %b195
  %v210 = phi <16 x i16> [ %v207, %b195 ]
  %v211 = phi i64 [ %c201, %b195 ]
  %v212 = sub i64 34359738368, 9223372036854775807
  %v213 = zext i32 %p0 to i64
  %v214 = insertelement <4 x i64> poison, i64 %v213, i32 0
  %v215 = shufflevector <4 x i64> %v214, <4 x i64> poison, <4 x i32> zeroinitializer
  %v216 = add <4 x i64> %v215, zeroinitializer
  %v217 = call <4 x i64> @llvm.ctlz.v4i64(<4 x i64> <i64 -9223372036854775808, i64 8388608, i64 5064885860054770586, i64 3261357938075684987>, i1 false)
  %v218 = and i64 %v191, 3
  %v219 = getelementptr inbounds i32, ptr @g0, i64 %v218
  store i32 2147483647, ptr %v219, align 4
  store i32 %p1, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 3), align 4
  %v220 = icmp sle i16 %p2, %p2
  %v221 = trunc i64 %v213 to i8
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v221, i64 1, i1 false)
  %v222 = call { i8, i1 } @llvm.ssub.with.overflow.i8(i8 %v221, i8 %v221)
  %v223 = extractvalue { i8, i1 } %v222, 0
  %v224 = extractvalue { i8, i1 } %v222, 1
  br i1 %v220, label %b225, label %b226

b225:                                             ; preds = %b196
  %v228 = and i32 %p1, 31
  %v229 = ashr i32 %v194, %v228
  %v230 = icmp sgt i32 %v229, %v229
  %v231 = select i1 %v230, i1 %v220, i1 %v224
  %v232 = zext i1 %v224 to i128
  %v233 = add i128 %v232, %v232
  store i32 1073741824, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  br i1 %v230, label %b234, label %b235

b234:                                             ; preds = %b225
  br i1 %v220, label %b237, label %b238

b237:                                             ; preds = %b234
  %v240 = sub i64 %v212, %v191
  %v241 = insertelement <2 x i32> %v190, i32 %v229, i32 0
  %v242 = icmp eq i8 %v221, %v221
  %v243 = sext i8 %v223 to i17
  %v244 = select i1 %v242, i17 %v243, i17 %v243
  br label %b239

b238:                                             ; preds = %b234
  %v245 = and i32 2147483647, 15
  switch i32 %v245, label %b247 [
    i32 7, label %b248
    i32 14, label %b249
    i32 9, label %b248
    i32 11, label %b249
    i32 3, label %b248
  ]

b248:                                             ; preds = %b238, %b238, %b238
  %v250 = trunc i64 %v212 to i32
  %v251 = insertelement <4 x i32> poison, i32 %v250, i32 0
  %v252 = shufflevector <4 x i32> %v251, <4 x i32> poison, <4 x i32> zeroinitializer
  %v253 = add <4 x i32> %v252, <i32 3, i32 -2147483648, i32 -2147483648, i32 -140269975>
  %v254 = icmp uge <4 x i32> zeroinitializer, %v253
  %v255 = xor i1 %v230, %v231
  %v256 = and i64 -1792145791660766335, 3
  %v257 = getelementptr inbounds i32, ptr @g1, i64 %v256
  %v258 = load i32, ptr %v257, align 4
  br label %b246

b249:                                             ; preds = %b238, %b238
  %v259 = icmp uge i64 %v193, %v213
  %v260 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 0, i32 %v229)
  %v261 = extractvalue { i32, i1 } %v260, 0
  %v262 = extractvalue { i32, i1 } %v260, 1
  br label %b246

b247:                                             ; preds = %b238
  %v263 = call i64 @llvm.bswap.i64(i64 %v211)
  br label %b246

b246:                                             ; preds = %b247, %b249, %b248
  %v264 = phi i1 [ %v255, %b248 ], [ %v231, %b249 ], [ %v230, %b247 ]
  %v265 = phi i32 [ %v250, %b248 ], [ %v194, %b249 ], [ %v194, %b247 ]
  %v266 = zext i32 %v194 to i33
  %v267 = icmp ugt i33 %v266, %v266
  %v268 = mul i64 %v213, %v213
  %v269 = and i8 %v223, 15
  switch i8 %v269, label %b271 [
    i8 13, label %b272
    i8 5, label %b273
  ]

b272:                                             ; preds = %b246
  %v274 = zext i1 %v224 to i16
  %v275 = insertelement <8 x i16> poison, i16 %v274, i32 0
  %v276 = shufflevector <8 x i16> %v275, <8 x i16> poison, <8 x i32> zeroinitializer
  %v277 = add <8 x i16> %v276, <i16 -1, i16 -32063, i16 -32768, i16 -1, i16 256, i16 2, i16 2, i16 32767>
  %v278 = call <8 x i16> @llvm.fshr.v8i16(<8 x i16> %v277, <8 x i16> %v277, <8 x i16> %v277)
  %v279 = icmp ult i32 %v194, %p0
  %v280 = select i1 %v279, i32 %p0, i32 -2147483648
  %v281 = call i128 @llvm.abs.i128(i128 %v232, i1 false)
  br label %b270

b273:                                             ; preds = %b246
  %v282 = sext i1 %v230 to i24
  %v283 = mul i24 6938810, %v282
  call void @llvm.memset.p0.i64(ptr @g2, i8 %v223, i64 119, i1 false)
  br label %b270

b271:                                             ; preds = %b246
  %v284 = and i64 %v212, 3
  %v285 = getelementptr inbounds i32, ptr @g0, i64 %v284
  %v286 = load i32, ptr %v285, align 4
  br label %b270

b270:                                             ; preds = %b271, %b273, %b272
  %v287 = phi i32 [ %v229, %b272 ], [ -2147483648, %b273 ], [ %v229, %b271 ]
  %v288 = phi i16 [ %p2, %b272 ], [ %p2, %b273 ], [ %p2, %b271 ]
  %v289 = phi i1 [ %v279, %b272 ], [ %v264, %b273 ], [ %v231, %b271 ]
  br label %b239

b239:                                             ; preds = %b270, %b237
  %v290 = phi i17 [ %v244, %b237 ], [ 0, %b270 ]
  %v291 = phi i17 [ %v244, %b237 ], [ 23470, %b270 ]
  %v292 = urem i16 %p2, 7
  %v293 = icmp sle i64 -9223372036854775808, 9223372036854775807
  %v294 = trunc i128 %v232 to i8
  %v295 = insertelement <32 x i8> poison, i8 %v294, i32 0
  %v296 = shufflevector <32 x i8> %v295, <32 x i8> poison, <32 x i32> zeroinitializer
  %v297 = add <32 x i8> %v296, zeroinitializer
  %v298 = select i1 %v293, <32 x i8> %v297, <32 x i8> <i8 3, i8 -128, i8 64, i8 -50, i8 127, i8 -128, i8 -99, i8 120, i8 -128, i8 3, i8 -128, i8 4, i8 1, i8 127, i8 -128, i8 127, i8 -1, i8 2, i8 -85, i8 1, i8 4, i8 2, i8 -1, i8 3, i8 127, i8 1, i8 -128, i8 127, i8 -1, i8 0, i8 127, i8 1>
  %v299 = add i32 %p0, %p0
  br label %b236

b235:                                             ; preds = %b225
  %v300 = trunc i128 %v232 to i7
  %v301 = and i7 %v300, 3
  %v302 = lshr i7 %v300, %v301
  br label %b236

b236:                                             ; preds = %b235, %b239
  %v303 = phi i8 [ %v223, %b239 ], [ %v223, %b235 ]
  %v304 = phi i16 [ -32768, %b239 ], [ -18801, %b235 ]
  br label %b227

b226:                                             ; preds = %b196
  %v305 = trunc i32 %v194 to i8
  %v306 = insertelement <8 x i8> poison, i8 %v305, i32 0
  %v307 = shufflevector <8 x i8> %v306, <8 x i8> poison, <8 x i32> zeroinitializer
  %v308 = add <8 x i8> %v307, <i8 64, i8 127, i8 127, i8 127, i8 16, i8 0, i8 -128, i8 -1>
  %v309 = icmp ule <8 x i8> %v308, %v308
  %v310 = select <8 x i1> %v309, <8 x i8> %v308, <8 x i8> %v308
  br i1 %v220, label %b311, label %b312

b311:                                             ; preds = %b226
  %v314 = load i32, ptr @g0, align 4
  %v315 = shufflevector <4 x i64> %v216, <4 x i64> %v216, <4 x i32> <i32 0, i32 4, i32 1, i32 5>
  %v316 = icmp slt i16 %p2, %p2
  %v317 = select i1 %v316, i16 %p2, i16 %p2
  %v318 = insertelement <2 x i32> %v190, i32 %v314, i32 1
  %v319 = trunc i64 %v213 to i32
  %v320 = insertelement <3 x i32> poison, i32 %v319, i32 0
  %v321 = shufflevector <3 x i32> %v320, <3 x i32> poison, <3 x i32> zeroinitializer
  %v322 = add <3 x i32> %v321, zeroinitializer
  %v323 = add <3 x i32> %v322, %v322
  br label %b313

b312:                                             ; preds = %b226
  %v324 = and i64 %v211, 15
  %v325 = getelementptr inbounds i64, ptr @g2, i64 %v324
  %v326 = load i64, ptr %v325, align 8
  %v329 = insertelement <2 x i64> poison, i64 %v193, i32 0
  %v330 = shufflevector <2 x i64> %v329, <2 x i64> poison, <2 x i32> zeroinitializer
  %v331 = add <2 x i64> %v330, <i64 9223372036854775807, i64 16777216>
  %v332 = zext i8 %v305 to i16
  %v333 = insertelement <4 x i16> poison, i16 %v332, i32 0
  %v334 = shufflevector <4 x i16> %v333, <4 x i16> poison, <4 x i32> zeroinitializer
  %v335 = add <4 x i16> %v334, <i16 -1, i16 -1, i16 -32768, i16 16>
  %v336 = and i16 %p2, 7
  %v337 = or i16 %v336, 1
  %v338 = mul i16 %v337, 3
  br label %b327

b327:                                             ; preds = %b349, %b312
  %i339 = phi i16 [ 0, %b312 ], [ %v355, %b349 ]
  %c340 = phi i32 [ %p1, %b312 ], [ %v353, %b349 ]
  %c341 = phi <2 x i64> [ %v331, %b312 ], [ <i64 -9223372036854775808, i64 1>, %b349 ]
  %c342 = phi <4 x i16> [ %v335, %b312 ], [ %v343, %b349 ]
  %v343 = call <4 x i16> @llvm.smax.v4i16(<4 x i16> <i16 1, i16 32767, i16 -32768, i16 -1>, <4 x i16> %v335)
  %v344 = trunc i64 %v211 to i63
  %v345 = trunc i64 %v213 to i7
  %v346 = udiv i7 %v345, 16
  %v347 = sext i1 %v220 to i32
  %v348 = and i32 %c340, 15
  switch i32 %v348, label %b350 [
    i32 8, label %b351
    i32 4, label %b352
    i32 12, label %b351
    i32 2, label %b352
    i32 15, label %b351
    i32 13, label %b352
    i32 10, label %b351
    i32 1, label %b352
  ]

b351:                                             ; preds = %b327, %b327, %b327, %b327
  br label %b349

b352:                                             ; preds = %b327, %b327, %b327, %b327
  br label %b349

b350:                                             ; preds = %b327
  br label %b349

b349:                                             ; preds = %b350, %b352, %b351
  %v353 = phi i32 [ %c340, %b351 ], [ %v347, %b352 ], [ %v194, %b350 ]
  %v354 = phi i32 [ %c340, %b351 ], [ %c340, %b352 ], [ %v347, %b350 ]
  %v355 = add i16 %i339, 3
  %v356 = icmp ne i16 %v355, %v338
  br i1 %v356, label %b327, label %b328

b328:                                             ; preds = %b349
  %v357 = phi i32 [ %v354, %b349 ]
  %v358 = phi i32 [ 33554432, %b349 ]
  br label %b313

b313:                                             ; preds = %b328, %b311
  %v359 = phi <4 x i64> [ <i64 9223372036854775807, i64 0, i64 2, i64 -4767074019890983100>, %b311 ], [ %v217, %b328 ]
  %v360 = phi <2 x i32> [ %v190, %b311 ], [ %v190, %b328 ]
  br label %b227

b227:                                             ; preds = %b313, %b236
  %v361 = phi i128 [ %v232, %b236 ], [ 1649110005970552801, %b313 ]
  %v362 = phi i8 [ %v303, %b236 ], [ %v223, %b313 ]
  ret i32 %p0
}

define i64 @f2(i32 %p0, i24 %p1, i64 %p2) {
entry:
  %v363 = trunc i64 %p2 to i8
  %v364 = insertelement <8 x i8> poison, i8 %v363, i32 0
  %v365 = shufflevector <8 x i8> %v364, <8 x i8> poison, <8 x i32> zeroinitializer
  %v366 = add <8 x i8> %v365, zeroinitializer
  %v367 = or <8 x i8> %v366, %v366
  store i32 %p0, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 2), align 4
  %v368 = or i32 %p0, 1
  %v369 = lshr i32 -1, 1
  %v370 = sdiv i32 %v369, %v368
  %v371 = icmp ne i32 %v370, %p0
  %v372 = select i1 %v371, i32 %p0, i32 %v370
  %v373 = and i64 %p2, 3
  %v374 = getelementptr inbounds i32, ptr @g1, i64 %v373
  %v375 = load i32, ptr %v374, align 4
  %v376 = and i64 %p2, 3
  %v377 = getelementptr inbounds i32, ptr @g0, i64 %v376
  %v378 = load i32, ptr %v377, align 4
  %v379 = trunc i32 %p0 to i8
  %v380 = insertelement <32 x i8> poison, i8 %v379, i32 0
  %v381 = shufflevector <32 x i8> %v380, <32 x i8> poison, <32 x i32> zeroinitializer
  %v382 = add <32 x i8> %v381, <i8 1, i8 1, i8 26, i8 -1, i8 127, i8 -128, i8 32, i8 0, i8 -128, i8 -1, i8 4, i8 127, i8 -128, i8 66, i8 93, i8 127, i8 16, i8 1, i8 127, i8 -128, i8 -1, i8 -1, i8 -1, i8 -128, i8 32, i8 127, i8 127, i8 0, i8 -1, i8 127, i8 -1, i8 0>
  %v383 = and i32 %v370, 31
  %v384 = extractelement <32 x i8> %v382, i32 %v383
  %v385 = and i64 %p2, 3
  %v386 = getelementptr inbounds i32, ptr @g0, i64 %v385
  %v387 = load i32, ptr %v386, align 4
  %v388 = call i32 @f1(i32 %v372, i32 2147483647, i16 32767)
  %v389 = and i8 %v379, 7
  %v390 = shl i8 %v363, %v389
  %v391 = add i32 %v375, %v375
  %v392 = and i64 %p2, 15
  %v393 = getelementptr inbounds i64, ptr @g2, i64 %v392
  %v394 = load i64, ptr %v393, align 8
  %v395 = and i64 %v394, 3
  %v396 = getelementptr inbounds i32, ptr @g0, i64 %v395
  store i32 %v375, ptr %v396, align 4
  br i1 %v371, label %b397, label %b398

b397:                                             ; preds = %entry
  %v400 = call i8 @llvm.vector.reduce.add.v8i8(<8 x i8> %v367)
  br label %b399

b398:                                             ; preds = %entry
  %v401 = lshr i64 %v394, 2
  %v402 = lshr i64 %v394, 2
  %v403 = add nuw nsw i64 %v401, %v402
  %v404 = sub nsw i64 %v401, %v402
  store i32 %v370, ptr @g1, align 4
  %v405 = trunc i32 %v375 to i16
  %v406 = insertelement <16 x i16> poison, i16 %v405, i32 0
  %v407 = shufflevector <16 x i16> %v406, <16 x i16> poison, <16 x i32> zeroinitializer
  %v408 = add <16 x i16> %v407, <i16 2178, i16 3, i16 24999, i16 -1, i16 -1, i16 1, i16 -32768, i16 32767, i16 -1, i16 32767, i16 15801, i16 -1, i16 -1, i16 512, i16 3, i16 -32768>
  %v409 = call <16 x i16> @llvm.abs.v16i16(<16 x i16> zeroinitializer, i1 false)
  br label %b399

b399:                                             ; preds = %b398, %b397
  %v410 = phi i8 [ %v384, %b397 ], [ %v379, %b398 ]
  %v411 = phi i8 [ %v390, %b397 ], [ %v390, %b398 ]
  %v412 = trunc i32 %v388 to i1
  br i1 %v371, label %b413, label %b414

b413:                                             ; preds = %b399
  %v416 = sub i64 %v394, %p2
  br i1 %v412, label %b417, label %b419

b417:                                             ; preds = %b413
  %v420 = sext i24 %p1 to i32
  %v421 = insertelement <8 x i32> poison, i32 %v420, i32 0
  %v422 = shufflevector <8 x i32> %v421, <8 x i32> poison, <8 x i32> zeroinitializer
  %v423 = add <8 x i32> %v422, <i32 1048576, i32 -2147483648, i32 -706866731, i32 1, i32 -2147483648, i32 -2147483648, i32 3, i32 0>
  %v424 = lshr <8 x i32> <i32 2, i32 2147483647, i32 1, i32 -164455206, i32 262144, i32 -1, i32 -2147483648, i32 1>, splat (i32 2)
  %v425 = lshr <8 x i32> %v423, splat (i32 2)
  %v426 = add nuw nsw <8 x i32> %v424, %v425
  %v427 = sub nsw <8 x i32> %v424, %v425
  br label %b419

b419:                                             ; preds = %b417, %b413
  %v428 = phi i32 [ %v388, %b413 ], [ %v388, %b417 ]
  %v429 = phi i32 [ %v388, %b413 ], [ %v391, %b417 ]
  br label %b415

b414:                                             ; preds = %b399
  br i1 %v412, label %b430, label %b431

b430:                                             ; preds = %b414
  %v433 = icmp sle i32 %v387, %v391
  %v434 = and i64 %v394, 15
  %v435 = getelementptr inbounds i64, ptr @g2, i64 %v434
  store i64 %p2, ptr %v435, align 8
  %v436 = call i32 @llvm.abs.i32(i32 -2147483648, i1 false)
  %v437 = and i64 %v394, %p2
  br label %b432

b431:                                             ; preds = %b414
  %v438 = sub i32 %v378, %v391
  %v439 = zext i32 %v438 to i63
  %v440 = mul i63 %v439, %v439
  br label %b432

b432:                                             ; preds = %b431, %b430
  %v441 = phi i64 [ %v437, %b430 ], [ %p2, %b431 ]
  %v442 = phi i64 [ 140737488355328, %b430 ], [ %v394, %b431 ]
  br i1 %v412, label %b443, label %b444

b443:                                             ; preds = %b432
  %v446 = sext i32 %v387 to i64
  %v447 = insertelement <4 x i64> poison, i64 %v446, i32 0
  %v448 = shufflevector <4 x i64> %v447, <4 x i64> poison, <4 x i32> zeroinitializer
  %v449 = add <4 x i64> %v448, <i64 9223372036854775807, i64 9223372036854775807, i64 9223372036854775807, i64 -9223372036854775808>
  %v450 = call <4 x i64> @llvm.ctpop.v4i64(<4 x i64> %v449)
  br label %b445

b444:                                             ; preds = %b432
  %v451 = and i32 %v391, %v378
  %v452 = zext i8 %v379 to i63
  %v453 = call i64 @f0(i32 %v451, i64 %v441, i32 %v388, i63 %v452, i17 -1446, i64 %v441)
  br label %b445

b445:                                             ; preds = %b444, %b443
  %v454 = phi <4 x i64> [ zeroinitializer, %b443 ], [ <i64 1, i64 -735646295724622391, i64 2, i64 9223372036854775807>, %b444 ]
  br label %b415

b415:                                             ; preds = %b445, %b419
  %v455 = phi i32 [ %v391, %b419 ], [ %v388, %b445 ]
  %v456 = phi i64 [ %v416, %b419 ], [ %v441, %b445 ]
  %v457 = phi i64 [ %v394, %b419 ], [ %v441, %b445 ]
  ret i64 %v394
}

; Function Attrs: noinline
define i32 @f3(i32 %p0) #1 {
entry:
  %v458 = icmp sle i32 256, %p0
  %v459 = select i1 %v458, i32 -1, i32 %p0
  %v460 = xor i1 %v458, %v458
  %v461 = trunc i32 %v459 to i16
  %v462 = call i16 @llvm.ctlz.i16(i16 %v461, i1 false)
  %v463 = zext i32 %p0 to i48
  %v464 = trunc i48 %v463 to i32
  %v465 = sext i48 %v463 to i64
  %v466 = insertelement <2 x i64> poison, i64 %v465, i32 0
  %v467 = shufflevector <2 x i64> %v466, <2 x i64> poison, <2 x i32> zeroinitializer
  %v468 = add <2 x i64> %v467, <i64 -9223372036854775808, i64 1>
  %v469 = add <2 x i64> <i64 -2729235837651731366, i64 128>, %v468
  %v470 = and i64 16777216, 3
  %v471 = getelementptr inbounds i32, ptr @g0, i64 %v470
  %v472 = load i32, ptr %v471, align 4
  %v473 = lshr i32 %v472, 2
  %v474 = lshr i32 %v464, 2
  %v475 = add nuw i32 %v473, %v474
  %v476 = sub nsw i32 %v473, %v474
  %v477 = and i64 %v465, 15
  %v478 = getelementptr inbounds i64, ptr @g2, i64 %v477
  %v479 = load i64, ptr %v478, align 8
  %v480 = or i64 %v479, 1
  %v481 = lshr i64 %v479, 1
  %v482 = sdiv i64 %v481, %v480
  %v483 = add i32 %v476, %v464
  %v484 = and i32 %v475, 31
  %v485 = ashr i32 %v472, %v484
  %v486 = add i32 3, %v464
  br i1 %v458, label %b487, label %b488

b487:                                             ; preds = %entry
  %v490 = add i16 %v462, -32768
  br label %b491

b491:                                             ; preds = %b504, %b487
  %i493 = phi i32 [ 0, %b487 ], [ %v567, %b504 ]
  %c494 = phi i16 [ 32, %b487 ], [ %v490, %b504 ]
  %c495 = phi i64 [ %v465, %b487 ], [ %c495, %b504 ]
  %v496 = and i64 %v482, 63
  %v497 = shl i64 %v482, %v496
  %v498 = insertelement <4 x i32> poison, i32 %v483, i32 0
  %v499 = shufflevector <4 x i32> %v498, <4 x i32> poison, <4 x i32> zeroinitializer
  %v500 = add <4 x i32> %v499, zeroinitializer
  %v501 = sub <4 x i32> zeroinitializer, %v500
  br i1 %v460, label %b502, label %b504

b502:                                             ; preds = %b491
  %v505 = and i64 %v482, 15
  %v506 = getelementptr inbounds i64, ptr @g2, i64 %v505
  %v507 = load i64, ptr %v506, align 8
  br i1 %v460, label %b508, label %b509

b508:                                             ; preds = %b502
  %v511 = lshr i32 %i493, 2
  %v512 = lshr i32 %v483, 2
  %v513 = add nsw i32 %v511, %v512
  %v514 = sub nsw i32 %v511, %v512
  %v515 = and <2 x i64> %v468, zeroinitializer
  %v516 = and i32 %v514, 31
  %v517 = ashr i32 %v513, %v516
  %v518 = trunc i32 %v486 to i8
  %v519 = insertelement <16 x i8> poison, i8 %v518, i32 0
  %v520 = shufflevector <16 x i8> %v519, <16 x i8> poison, <16 x i32> zeroinitializer
  %v521 = add <16 x i8> %v520, <i8 2, i8 -1, i8 127, i8 65, i8 3, i8 3, i8 2, i8 127, i8 39, i8 8, i8 6, i8 2, i8 -1, i8 101, i8 127, i8 -128>
  %v522 = sub <16 x i8> %v521, %v521
  br label %b510

b509:                                             ; preds = %b502
  %v523 = or i16 %v490, %c494
  %v524 = trunc i32 %v472 to i8
  %v525 = insertelement <8 x i8> poison, i8 %v524, i32 0
  %v526 = shufflevector <8 x i8> %v525, <8 x i8> poison, <8 x i32> zeroinitializer
  %v527 = add <8 x i8> %v526, <i8 8, i8 -71, i8 -1, i8 2, i8 127, i8 4, i8 -1, i8 -128>
  %v528 = extractelement <8 x i8> %v527, i32 5
  %v529 = and i64 %v507, 3
  %v530 = getelementptr inbounds i32, ptr @g1, i64 %v529
  %v531 = load i32, ptr %v530, align 4
  %v532 = urem i32 %v531, 134217728
  %v533 = add i8 %v524, %v524
  br label %b510

b510:                                             ; preds = %b509, %b508
  %v534 = phi <16 x i8> [ %v522, %b508 ], [ <i8 -128, i8 2, i8 -1, i8 127, i8 127, i8 -1, i8 -1, i8 16, i8 127, i8 2, i8 116, i8 127, i8 127, i8 -128, i8 -1, i8 127>, %b509 ]
  %v535 = phi i8 [ %v518, %b508 ], [ %v533, %b509 ]
  %v536 = phi i32 [ %v517, %b508 ], [ %i493, %b509 ]
  %v537 = and i5 15, -1
  %v538 = icmp sle i64 %v482, -9223372036854775808
  %v539 = select i1 %v538, i64 1, i64 %v507
  br i1 %v538, label %b540, label %b541

b540:                                             ; preds = %b510
  %v543 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 4), align 8
  %v544 = call i64 @llvm.cttz.i64(i64 -1, i1 false)
  br label %b542

b541:                                             ; preds = %b510
  %v545 = sext i16 %c494 to i32
  %v546 = insertelement <2 x i32> poison, i32 %v545, i32 0
  %v547 = shufflevector <2 x i32> %v546, <2 x i32> poison, <2 x i32> zeroinitializer
  %v548 = add <2 x i32> %v547, <i32 -1, i32 262144>
  %v549 = add <2 x i32> %v548, %v548
  %v550 = and i64 %v497, 3
  %v551 = getelementptr inbounds i32, ptr @g1, i64 %v550
  %v552 = load i32, ptr %v551, align 4
  %v553 = call i32 @llvm.cttz.i32(i32 %v486, i1 false)
  %v554 = and i1 %v460, false
  %v555 = lshr i1 %v460, %v554
  br label %b542

b542:                                             ; preds = %b541, %b540
  %v556 = phi i64 [ %v539, %b540 ], [ %v507, %b541 ]
  %v557 = phi i64 [ %v544, %b540 ], [ %v507, %b541 ]
  %v558 = phi i64 [ %v543, %b540 ], [ %v497, %b541 ]
  br label %b504

b504:                                             ; preds = %b542, %b491
  %v559 = phi <16 x i8> [ <i8 96, i8 -88, i8 -128, i8 -128, i8 2, i8 -1, i8 2, i8 3, i8 -128, i8 3, i8 -99, i8 -1, i8 127, i8 16, i8 -1, i8 2>, %b491 ], [ %v534, %b542 ]
  %v560 = phi i64 [ %v497, %b491 ], [ %v556, %b542 ]
  %v561 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 1), align 4
  %v562 = and i64 %v560, 3
  %v563 = getelementptr inbounds i32, ptr @g1, i64 %v562
  %v564 = load i32, ptr %v563, align 4
  %v565 = icmp sle i32 %v486, %v486
  %v566 = xor i64 %v497, %v482
  %v567 = add i32 %i493, 1
  %v568 = icmp ult i32 %v567, 14
  br i1 %v568, label %b491, label %b492

b492:                                             ; preds = %b504
  %v569 = phi i1 [ false, %b504 ]
  %v570 = phi i64 [ %v566, %b504 ]
  %v571 = trunc i32 %v486 to i8
  %v572 = icmp ugt i8 %v571, %v571
  br label %b573

b573:                                             ; preds = %b573, %b492
  %i575 = phi i64 [ 0, %b492 ], [ %v593, %b573 ]
  %c576 = phi i32 [ %v485, %b492 ], [ %c578, %b573 ]
  %c577 = phi i32 [ %v476, %b492 ], [ %v588, %b573 ]
  %c578 = phi i32 [ 3, %b492 ], [ %c578, %b573 ]
  %c579 = phi i8 [ %v571, %b492 ], [ %v571, %b573 ]
  %v580 = trunc i32 %v472 to i16
  %v581 = insertelement <4 x i16> poison, i16 %v580, i32 0
  %v582 = shufflevector <4 x i16> %v581, <4 x i16> poison, <4 x i32> zeroinitializer
  %v583 = add <4 x i16> %v582, zeroinitializer
  %v584 = sub <4 x i16> <i16 32767, i16 32767, i16 -1, i16 17273>, %v583
  %v585 = or i64 %v570, 1
  %v586 = urem i64 %v570, %v585
  %v587 = icmp uge i8 127, %v571
  %v588 = trunc i64 %v586 to i32
  %v589 = insertelement <4 x i32> poison, i32 %v588, i32 0
  %v590 = shufflevector <4 x i32> %v589, <4 x i32> poison, <4 x i32> zeroinitializer
  %v591 = add <4 x i32> %v590, <i32 1, i32 2147483647, i32 2147483647, i32 2147483647>
  %v592 = select i1 %v587, <4 x i32> %v591, <4 x i32> %v591
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g2, i64 16, i1 false)
  %v593 = add i64 %i575, 3
  %v594 = icmp ne i64 %v593, 18
  br i1 %v594, label %b573, label %b574

b574:                                             ; preds = %b573
  %v595 = phi i32 [ %c577, %b573 ]
  br label %b489

b488:                                             ; preds = %entry
  br i1 false, label %b596, label %b598

b596:                                             ; preds = %b488
  %v599 = trunc i32 %v485 to i8
  %v600 = or i8 %v599, 127
  br label %b598

b598:                                             ; preds = %b596, %b488
  %v601 = phi i8 [ 3, %b488 ], [ %v600, %b596 ]
  %v602 = phi i8 [ -1, %b488 ], [ %v600, %b596 ]
  %v603 = trunc i32 %v486 to i24
  %v604 = call i64 @f2(i32 %v476, i24 %v603, i64 %v465)
  br label %b489

b489:                                             ; preds = %b598, %b574
  %v605 = phi i16 [ %v461, %b574 ], [ %v462, %b598 ]
  %v606 = trunc i64 %v465 to i8
  %v607 = call i64 @llvm.ctlz.i64(i64 %v482, i1 false)
  %v608 = or i64 %v607, %v482
  %v609 = trunc i32 %v459 to i8
  %v610 = insertelement <32 x i8> poison, i8 %v609, i32 0
  %v611 = shufflevector <32 x i8> %v610, <32 x i8> poison, <32 x i32> zeroinitializer
  %v612 = add <32 x i8> %v611, <i8 127, i8 -1, i8 111, i8 -128, i8 16, i8 2, i8 -1, i8 4, i8 -128, i8 127, i8 0, i8 -128, i8 -1, i8 -1, i8 127, i8 1, i8 4, i8 -1, i8 -79, i8 -128, i8 0, i8 59, i8 127, i8 100, i8 -60, i8 3, i8 3, i8 127, i8 -128, i8 7, i8 8, i8 1>
  %v613 = add <32 x i8> %v612, zeroinitializer
  %v614 = call i64 @f2(i32 %v459, i24 8388607, i64 %v482)
  %v615 = add i16 %v461, %v462
  %v616 = insertelement <3 x i32> poison, i32 %v459, i32 0
  %v617 = shufflevector <3 x i32> %v616, <3 x i32> poison, <3 x i32> zeroinitializer
  %v618 = add <3 x i32> %v617, zeroinitializer
  %v619 = call <3 x i32> @llvm.fshr.v3i32(<3 x i32> <i32 -2147483648, i32 -2147483648, i32 2147483647>, <3 x i32> <i32 -2147483648, i32 -2147483648, i32 2147483647>, <3 x i32> %v618)
  %v620 = add i48 %v463, %v463
  br i1 %v458, label %b621, label %b622

b621:                                             ; preds = %b489
  %v624 = and i64 %v608, 15
  switch i64 %v624, label %b626 [
    i64 1, label %b627
    i64 10, label %b628
    i64 9, label %b629
    i64 4, label %b630
    i64 13, label %b627
    i64 7, label %b628
    i64 2, label %b629
    i64 15, label %b630
  ]

b627:                                             ; preds = %b621, %b621
  br i1 %v458, label %b631, label %b633

b631:                                             ; preds = %b627
  %v634 = and i64 %v608, 15
  %v635 = getelementptr inbounds i64, ptr @g2, i64 %v634
  store i64 %v614, ptr %v635, align 8
  br label %b633

b633:                                             ; preds = %b631, %b627
  %v636 = phi i32 [ %v486, %b627 ], [ 2147483647, %b631 ]
  %v637 = phi i32 [ 1, %b627 ], [ %v483, %b631 ]
  %v638 = trunc i48 %v620 to i32
  %v639 = insertelement <2 x i32> poison, i32 %v638, i32 0
  %v640 = shufflevector <2 x i32> %v639, <2 x i32> poison, <2 x i32> zeroinitializer
  %v641 = add <2 x i32> %v640, <i32 2147483647, i32 67108864>
  %v642 = icmp sgt <2 x i32> <i32 -2147483648, i32 1>, %v641
  %v643 = trunc i32 %v638 to i8
  br label %b625

b628:                                             ; preds = %b621, %b621
  br label %b625

b629:                                             ; preds = %b621, %b621
  br label %b625

b630:                                             ; preds = %b621, %b621
  br label %b625

b626:                                             ; preds = %b621
  br label %b625

b625:                                             ; preds = %b626, %b630, %b629, %b628, %b633
  %v644 = phi i32 [ %v638, %b633 ], [ %v485, %b628 ], [ %v486, %b629 ], [ %v486, %b630 ], [ %v485, %b626 ]
  %v645 = phi i32 [ %v638, %b633 ], [ %v486, %b628 ], [ %v485, %b629 ], [ %v483, %b630 ], [ -1, %b626 ]
  br label %b623

b622:                                             ; preds = %b489
  br label %b623

b623:                                             ; preds = %b622, %b625
  %v646 = phi i32 [ %v645, %b625 ], [ %v485, %b622 ]
  %v647 = phi i32 [ %v644, %b625 ], [ 33554432, %b622 ]
  ret i32 %v647
}

define i32 @main() {
entry:
  %v648 = call i64 @f0(i32 -2006653128, i64 -1, i32 -1, i63 -1, i17 1, i64 0)
  %v649 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v650 = mul i64 %v649, 6364136223846793005
  %v651 = xor i64 %v650, %v648
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v651)
  %v652 = call i64 @f0(i32 2147483647, i64 1, i32 -1, i63 4611686018427387903, i17 65535, i64 -9223372036854775808)
  %v653 = call i64 @llvm.fshl.i64(i64 %v651, i64 %v651, i64 7)
  %v654 = mul i64 %v653, 6364136223846793005
  %v655 = xor i64 %v654, %v652
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v655)
  %v656 = call i32 @f1(i32 2, i32 -1, i16 -32768)
  %v657 = zext i32 %v656 to i64
  %v658 = call i64 @llvm.fshl.i64(i64 %v655, i64 %v655, i64 7)
  %v659 = mul i64 %v658, 6364136223846793005
  %v660 = xor i64 %v659, %v657
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v660)
  %v661 = call i64 @f2(i32 -1, i24 8388607, i64 0)
  %v662 = call i64 @llvm.fshl.i64(i64 %v660, i64 %v660, i64 7)
  %v663 = mul i64 %v662, 6364136223846793005
  %v664 = xor i64 %v663, %v661
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v664)
  %v665 = call i32 @f3(i32 -1)
  %v666 = zext i32 %v665 to i64
  %v667 = call i64 @llvm.fshl.i64(i64 %v664, i64 %v664, i64 7)
  %v668 = mul i64 %v667, 6364136223846793005
  %v669 = xor i64 %v668, %v666
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v669)
  %v670 = call i32 @f3(i32 -238693140)
  %v671 = zext i32 %v670 to i64
  %v672 = call i64 @llvm.fshl.i64(i64 %v669, i64 %v669, i64 7)
  %v673 = mul i64 %v672, 6364136223846793005
  %v674 = xor i64 %v673, %v671
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v674)
  %v675 = load i32, ptr @g0, align 4
  %v676 = zext i32 %v675 to i64
  %v677 = call i64 @llvm.fshl.i64(i64 %v674, i64 %v674, i64 7)
  %v678 = mul i64 %v677, 6364136223846793005
  %v679 = xor i64 %v678, %v676
  %v680 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 1), align 4
  %v681 = zext i32 %v680 to i64
  %v682 = call i64 @llvm.fshl.i64(i64 %v679, i64 %v679, i64 7)
  %v683 = mul i64 %v682, 6364136223846793005
  %v684 = xor i64 %v683, %v681
  %v685 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 2), align 4
  %v686 = zext i32 %v685 to i64
  %v687 = call i64 @llvm.fshl.i64(i64 %v684, i64 %v684, i64 7)
  %v688 = mul i64 %v687, 6364136223846793005
  %v689 = xor i64 %v688, %v686
  %v690 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g0, i64 0, i64 3), align 4
  %v691 = zext i32 %v690 to i64
  %v692 = call i64 @llvm.fshl.i64(i64 %v689, i64 %v689, i64 7)
  %v693 = mul i64 %v692, 6364136223846793005
  %v694 = xor i64 %v693, %v691
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v694)
  %v695 = load i32, ptr @g1, align 4
  %v696 = zext i32 %v695 to i64
  %v697 = call i64 @llvm.fshl.i64(i64 %v694, i64 %v694, i64 7)
  %v698 = mul i64 %v697, 6364136223846793005
  %v699 = xor i64 %v698, %v696
  %v700 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 1), align 4
  %v701 = zext i32 %v700 to i64
  %v702 = call i64 @llvm.fshl.i64(i64 %v699, i64 %v699, i64 7)
  %v703 = mul i64 %v702, 6364136223846793005
  %v704 = xor i64 %v703, %v701
  %v705 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 2), align 4
  %v706 = zext i32 %v705 to i64
  %v707 = call i64 @llvm.fshl.i64(i64 %v704, i64 %v704, i64 7)
  %v708 = mul i64 %v707, 6364136223846793005
  %v709 = xor i64 %v708, %v706
  %v710 = load i32, ptr getelementptr inbounds ([4 x i32], ptr @g1, i64 0, i64 3), align 4
  %v711 = zext i32 %v710 to i64
  %v712 = call i64 @llvm.fshl.i64(i64 %v709, i64 %v709, i64 7)
  %v713 = mul i64 %v712, 6364136223846793005
  %v714 = xor i64 %v713, %v711
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v714)
  %v715 = load i64, ptr @g2, align 8
  %v716 = call i64 @llvm.fshl.i64(i64 %v714, i64 %v714, i64 7)
  %v717 = mul i64 %v716, 6364136223846793005
  %v718 = xor i64 %v717, %v715
  %v719 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 1), align 8
  %v720 = call i64 @llvm.fshl.i64(i64 %v718, i64 %v718, i64 7)
  %v721 = mul i64 %v720, 6364136223846793005
  %v722 = xor i64 %v721, %v719
  %v723 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 2), align 8
  %v724 = call i64 @llvm.fshl.i64(i64 %v722, i64 %v722, i64 7)
  %v725 = mul i64 %v724, 6364136223846793005
  %v726 = xor i64 %v725, %v723
  %v727 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 3), align 8
  %v728 = call i64 @llvm.fshl.i64(i64 %v726, i64 %v726, i64 7)
  %v729 = mul i64 %v728, 6364136223846793005
  %v730 = xor i64 %v729, %v727
  %v731 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 4), align 8
  %v732 = call i64 @llvm.fshl.i64(i64 %v730, i64 %v730, i64 7)
  %v733 = mul i64 %v732, 6364136223846793005
  %v734 = xor i64 %v733, %v731
  %v735 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 5), align 8
  %v736 = call i64 @llvm.fshl.i64(i64 %v734, i64 %v734, i64 7)
  %v737 = mul i64 %v736, 6364136223846793005
  %v738 = xor i64 %v737, %v735
  %v739 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 6), align 8
  %v740 = call i64 @llvm.fshl.i64(i64 %v738, i64 %v738, i64 7)
  %v741 = mul i64 %v740, 6364136223846793005
  %v742 = xor i64 %v741, %v739
  %v743 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 7), align 8
  %v744 = call i64 @llvm.fshl.i64(i64 %v742, i64 %v742, i64 7)
  %v745 = mul i64 %v744, 6364136223846793005
  %v746 = xor i64 %v745, %v743
  %v747 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 8), align 8
  %v748 = call i64 @llvm.fshl.i64(i64 %v746, i64 %v746, i64 7)
  %v749 = mul i64 %v748, 6364136223846793005
  %v750 = xor i64 %v749, %v747
  %v751 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 9), align 8
  %v752 = call i64 @llvm.fshl.i64(i64 %v750, i64 %v750, i64 7)
  %v753 = mul i64 %v752, 6364136223846793005
  %v754 = xor i64 %v753, %v751
  %v755 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 10), align 8
  %v756 = call i64 @llvm.fshl.i64(i64 %v754, i64 %v754, i64 7)
  %v757 = mul i64 %v756, 6364136223846793005
  %v758 = xor i64 %v757, %v755
  %v759 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 11), align 8
  %v760 = call i64 @llvm.fshl.i64(i64 %v758, i64 %v758, i64 7)
  %v761 = mul i64 %v760, 6364136223846793005
  %v762 = xor i64 %v761, %v759
  %v763 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 12), align 8
  %v764 = call i64 @llvm.fshl.i64(i64 %v762, i64 %v762, i64 7)
  %v765 = mul i64 %v764, 6364136223846793005
  %v766 = xor i64 %v765, %v763
  %v767 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 13), align 8
  %v768 = call i64 @llvm.fshl.i64(i64 %v766, i64 %v766, i64 7)
  %v769 = mul i64 %v768, 6364136223846793005
  %v770 = xor i64 %v769, %v767
  %v771 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 14), align 8
  %v772 = call i64 @llvm.fshl.i64(i64 %v770, i64 %v770, i64 7)
  %v773 = mul i64 %v772, 6364136223846793005
  %v774 = xor i64 %v773, %v771
  %v775 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g2, i64 0, i64 15), align 8
  %v776 = call i64 @llvm.fshl.i64(i64 %v774, i64 %v774, i64 7)
  %v777 = mul i64 %v776, 6364136223846793005
  %v778 = xor i64 %v777, %v775
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v778)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <16 x i16> @llvm.abs.v16i16(<16 x i16>, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <16 x i16> @llvm.smin.v16i16(<16 x i16>, <16 x i16>) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i32> @llvm.ctlz.v2i32(<2 x i32>, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <3 x i32> @llvm.fshr.v3i32(<3 x i32>, <3 x i32>, <3 x i32>) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i16> @llvm.smax.v4i16(<4 x i16>, <4 x i16>) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i64> @llvm.ctlz.v4i64(<4 x i64>, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i64> @llvm.ctpop.v4i64(<4 x i64>) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i64> @llvm.fshr.v4i64(<4 x i64>, <4 x i64>, <4 x i64>) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i16> @llvm.fshr.v8i16(<8 x i16>, <8 x i16>, <8 x i16>) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.abs.i128(i128, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.umax.i128(i128, i128) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bitreverse.i16(i16) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctlz.i16(i16, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.add.v8i8(<8 x i8>) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.ssub.with.overflow.i8(i8, i8) #3

attributes #0 = { alwaysinline }
attributes #1 = { noinline }
attributes #2 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
