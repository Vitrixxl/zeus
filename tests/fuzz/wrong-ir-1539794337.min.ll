; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-15/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-15/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [16 x i64] [i64 -1, i64 -9223372036854775808, i64 3, i64 34359738368, i64 -1, i64 2, i64 -8283163718268363350, i64 -9223372036854775808, i64 -1, i64 4096, i64 2, i64 1024, i64 3, i64 -9223372036854775808, i64 -9223372036854775808, i64 -9223372036854775808]
@g1 = global [8 x i8] c"\FF\92\08\80\00@\03\FF"
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: noinline
define i32 @f0(i128 %p0, i32 %p1, <16 x i16> %p2, i32 %p3) #0 {
entry:
  %v1 = sub <3 x i32> zeroinitializer, zeroinitializer
  %v2 = trunc i128 %p0 to i32
  %v3 = insertelement <4 x i32> poison, i32 %v2, i32 0
  %v4 = shufflevector <4 x i32> %v3, <4 x i32> poison, <4 x i32> zeroinitializer
  %v5 = add <4 x i32> %v4, <i32 -1, i32 3, i32 1, i32 -1>
  %v6 = icmp sle <4 x i32> %v5, %v5
  %v7 = icmp ule i128 %p0, %p0
  %v8 = zext i32 %v2 to i64
  %v9 = call i64 @llvm.ctlz.i64(i64 %v8, i1 false)
  br i1 %v7, label %b10, label %b12

b10:                                              ; preds = %entry
  %v13 = or i64 %v8, -1
  %v14 = sub i64 %v8, %v8
  %v15 = icmp ule i32 %v2, %v2
  %v16 = select i1 %v15, i32 %v2, i32 %v2
  br label %b12

b12:                                              ; preds = %b10, %entry
  %v17 = phi i64 [ %v9, %entry ], [ %v9, %b10 ]
  %v18 = phi i64 [ %v9, %entry ], [ %v9, %b10 ]
  %v19 = trunc i32 %p1 to i8
  %v20 = or i8 %v19, 1
  %v21 = urem i8 %v19, %v20
  %v22 = and i8 %v21, 7
  %v23 = shl i8 %v19, %v22
  %v24 = shufflevector <16 x i16> <i16 0, i16 2048, i16 3, i16 64, i16 128, i16 0, i16 256, i16 32767, i16 -32768, i16 -1, i16 32767, i16 -32768, i16 29053, i16 32767, i16 8, i16 26892>, <16 x i16> %p2, <16 x i32> <i32 7, i32 27, i32 16, i32 29, i32 2, i32 30, i32 6, i32 14, i32 31, i32 23, i32 26, i32 13, i32 18, i32 3, i32 11, i32 1>
  br i1 %v7, label %b25, label %b26

b25:                                              ; preds = %b12
  %v28 = and i64 %v9, 15
  %v29 = getelementptr inbounds i64, ptr @g0, i64 %v28
  %v30 = load i64, ptr %v29, align 8
  %v31 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 2), align 8
  %v32 = icmp eq <8 x i32> <i32 -1528024093, i32 2147483647, i32 -2147483648, i32 -2147483648, i32 -1503537436, i32 350328220, i32 -1, i32 32>, zeroinitializer
  br i1 %v7, label %b33, label %b35

b33:                                              ; preds = %b25
  %v36 = add i32 %p1, %v2
  br label %b35

b35:                                              ; preds = %b33, %b25
  %v37 = phi i32 [ %p3, %b25 ], [ %v36, %b33 ]
  %v38 = extractelement <2 x i64> zeroinitializer, i32 1
  br label %b27

b26:                                              ; preds = %b12
  %v39 = and i64 %v18, 63
  %v40 = lshr i64 %v9, %v39
  %v41 = zext i1 %v7 to i64
  %v42 = insertelement <2 x i64> poison, i64 %v41, i32 0
  %v43 = shufflevector <2 x i64> %v42, <2 x i64> poison, <2 x i32> zeroinitializer
  %v44 = add <2 x i64> %v43, splat (i64 9223372036854775807)
  %v45 = mul <2 x i64> %v44, %v44
  %v46 = zext i8 %v21 to i16
  %v47 = xor i16 %v46, %v46
  br label %b27

b27:                                              ; preds = %b26, %b35
  %v48 = phi <8 x i1> [ %v32, %b35 ], [ <i1 false, i1 true, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true>, %b26 ]
  %v49 = insertelement <8 x i32> poison, i32 %v2, i32 0
  %v50 = shufflevector <8 x i32> %v49, <8 x i32> poison, <8 x i32> zeroinitializer
  %v51 = add <8 x i32> %v50, <i32 -2147483648, i32 536870912, i32 -2147483648, i32 2147483647, i32 4194304, i32 2147483647, i32 2147483647, i32 2147483647>
  %v52 = call <8 x i32> @llvm.umin.v8i32(<8 x i32> %v51, <8 x i32> <i32 2147483647, i32 16384, i32 16777216, i32 32768, i32 -1, i32 -1, i32 -1, i32 2147483647>)
  %v53 = zext i1 %v7 to i32
  %v54 = insertelement <2 x i32> poison, i32 %v53, i32 0
  %v55 = shufflevector <2 x i32> %v54, <2 x i32> poison, <2 x i32> zeroinitializer
  %v56 = add <2 x i32> %v55, zeroinitializer
  %v57 = add <2 x i32> <i32 4194304, i32 -2147483648>, %v56
  %v58 = call i32 @llvm.vector.reduce.add.v3i32(<3 x i32> %v1)
  %v59 = and i64 %v18, 15
  %v60 = getelementptr inbounds i64, ptr @g0, i64 %v59
  store i64 %v17, ptr %v60, align 8
  %v61 = and i128 %p0, %p0
  %v62 = add i32 %v2, %v53
  br i1 %v7, label %b63, label %b64

b63:                                              ; preds = %b27
  store i64 %v18, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 12), align 8
  br i1 true, label %b66, label %b68

b66:                                              ; preds = %b63
  br i1 %v7, label %b69, label %b71

b69:                                              ; preds = %b66
  %v72 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 4), align 1
  %v73 = icmp sge i64 %v9, %v18
  %v74 = select i1 %v73, i64 %v18, i64 %v17
  %v75 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 2), align 8
  br label %b71

b71:                                              ; preds = %b69, %b66
  %v76 = phi i8 [ %v19, %b66 ], [ %v21, %b69 ]
  %v77 = phi i1 [ %v7, %b66 ], [ %v7, %b69 ]
  %v78 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 6), align 8
  br label %b68

b68:                                              ; preds = %b71, %b63
  %v79 = phi i8 [ %v23, %b63 ], [ %v21, %b71 ]
  %v80 = phi i64 [ %v9, %b63 ], [ %v17, %b71 ]
  %v81 = trunc <4 x i32> %v5 to <4 x i8>
  %v82 = xor i64 %v9, %v18
  br label %b65

b64:                                              ; preds = %b27
  %v83 = and i32 -1, 31
  %v84 = ashr i32 %p3, %v83
  %v85 = add <2 x i32> %v57, %v56
  br label %b65

b65:                                              ; preds = %b64, %b68
  %v86 = phi i64 [ %v18, %b68 ], [ %v18, %b64 ]
  %v87 = phi i64 [ %v82, %b68 ], [ %v17, %b64 ]
  %v88 = trunc i32 %p3 to i16
  %v89 = add i16 1, %v88
  %v90 = and i64 %v86, 7
  %v91 = getelementptr inbounds i8, ptr @g1, i64 %v90
  %v92 = load i8, ptr %v91, align 1
  %v93 = sext i8 %v23 to i64
  %v94 = insertelement <2 x i64> poison, i64 %v93, i32 0
  %v95 = shufflevector <2 x i64> %v94, <2 x i64> poison, <2 x i32> zeroinitializer
  %v96 = add <2 x i64> %v95, <i64 256, i64 3>
  %v97 = icmp ugt <2 x i64> %v96, %v96
  %v98 = and i64 %v93, 15
  %v99 = getelementptr inbounds i64, ptr @g0, i64 %v98
  %v100 = load i64, ptr %v99, align 8
  %v101 = icmp sgt i32 %v58, %v58
  %v102 = and i64 -9223372036854775808, 7
  %v103 = getelementptr inbounds i8, ptr @g1, i64 %v102
  store i8 %v23, ptr %v103, align 1
  %v104 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %v53, i32 %v2)
  %v105 = extractvalue { i32, i1 } %v104, 0
  %v106 = extractvalue { i32, i1 } %v104, 1
  %v107 = call i32 @llvm.bitreverse.i32(i32 0)
  %v108 = trunc i32 %v107 to i8
  %v109 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 2), align 1
  %v110 = sext i8 %v92 to i16
  %v111 = insertelement <8 x i16> poison, i16 %v110, i32 0
  %v112 = shufflevector <8 x i16> %v111, <8 x i16> poison, <8 x i32> zeroinitializer
  %v113 = add <8 x i16> %v112, zeroinitializer
  %v114 = mul <8 x i16> %v113, %v113
  %v115 = trunc i32 %p1 to i8
  %v116 = insertelement <16 x i8> poison, i8 %v115, i32 0
  %v117 = shufflevector <16 x i8> %v116, <16 x i8> poison, <16 x i32> zeroinitializer
  %v118 = add <16 x i8> %v117, <i8 2, i8 16, i8 1, i8 2, i8 -128, i8 1, i8 4, i8 -1, i8 -128, i8 -1, i8 127, i8 -1, i8 -52, i8 1, i8 -128, i8 -72>
  %v119 = lshr <16 x i8> <i8 32, i8 -1, i8 127, i8 -1, i8 -128, i8 127, i8 -128, i8 -1, i8 101, i8 120, i8 -128, i8 99, i8 -1, i8 -128, i8 64, i8 -1>, splat (i8 1)
  %v120 = srem <16 x i8> %v119, <i8 113, i8 124, i8 32, i8 20, i8 104, i8 9, i8 4, i8 64, i8 16, i8 8, i8 16, i8 12, i8 77, i8 73, i8 4, i8 2>
  %v121 = and i64 %v86, 15
  %v122 = getelementptr inbounds i64, ptr @g0, i64 %v121
  store i64 %v87, ptr %v122, align 8
  %v123 = icmp eq i64 %v18, %v87
  %v124 = select i1 %v123, i64 %v87, i64 -1
  %v125 = mul i32 %v105, %v62
  %v126 = and i64 %v124, 15
  %v127 = getelementptr inbounds i64, ptr @g0, i64 %v126
  %v128 = load i64, ptr %v127, align 8
  %v129 = lshr i32 %v107, 2
  %v130 = lshr i32 %v105, 2
  %v131 = add nuw nsw i32 %v129, %v130
  %v132 = sub nsw i32 %v129, %v130
  %v133 = and i64 %v17, -9223372036854775808
  %v134 = call i64 @llvm.smin.i64(i64 -1, i64 %v93)
  %v135 = shufflevector <16 x i8> %v120, <16 x i8> %v118, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %v138 = and i64 %v133, 7
  %v139 = or i64 %v138, 1
  %v140 = mul i64 %v139, 1
  br label %b136

b136:                                             ; preds = %b136, %b65
  %i141 = phi i64 [ 0, %b65 ], [ %v152, %b136 ]
  %c142 = phi i32 [ %p1, %b65 ], [ %v105, %b136 ]
  %c143 = phi i64 [ %v128, %b65 ], [ %v8, %b136 ]
  %c144 = phi i64 [ -1, %b65 ], [ %v151, %b136 ]
  %v145 = call i16 @llvm.ctpop.i16(i16 %v110)
  %v146 = and i64 %c143, 15
  %v147 = getelementptr inbounds i64, ptr @g0, i64 %v146
  %v148 = load i64, ptr %v147, align 8
  %v149 = load i64, ptr @g0, align 8
  %v150 = trunc i128 %p0 to i32
  %v151 = zext i1 %v123 to i64
  %v152 = add i64 %i141, 1
  %v153 = icmp ult i64 %v152, %v140
  br i1 %v153, label %b136, label %b137

b137:                                             ; preds = %b136
  %v154 = phi i32 [ %v150, %b136 ]
  %v155 = phi i32 [ %v150, %b136 ]
  %v156 = phi i64 [ %v151, %b136 ]
  %v157 = icmp ult i64 %v134, %v100
  %v158 = insertelement <3 x i32> %v1, i32 %v155, i32 1
  %v159 = and i64 %v134, 7
  %v160 = getelementptr inbounds i8, ptr @g1, i64 %v159
  %v161 = load i8, ptr %v160, align 1
  %v162 = trunc i64 %v128 to i8
  %v163 = insertelement <8 x i8> poison, i8 %v162, i32 0
  %v164 = shufflevector <8 x i8> %v163, <8 x i8> poison, <8 x i32> zeroinitializer
  %v165 = add <8 x i8> %v164, zeroinitializer
  %v166 = extractelement <8 x i8> %v165, i32 7
  br i1 %v157, label %b167, label %b168

b167:                                             ; preds = %b137
  %v170 = extractelement <3 x i32> <i32 -1588678630, i32 3, i32 -1107813708>, i32 1
  %v171 = call i32 @llvm.bswap.i32(i32 %v170)
  br label %b169

b168:                                             ; preds = %b137
  %v172 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %v131, i32 %v155)
  %v173 = extractvalue { i32, i1 } %v172, 0
  %v174 = extractvalue { i32, i1 } %v172, 1
  br i1 %v123, label %b175, label %b176

b175:                                             ; preds = %b168
  %v178 = and i64 %v134, 15
  switch i64 %v178, label %b180 [
    i64 13, label %b181
  ]

b181:                                             ; preds = %b175
  %v182 = add i32 %p1, %v155
  %v183 = add i64 %v156, %v133
  %v184 = trunc i128 %p0 to i32
  br label %b179

b180:                                             ; preds = %b175
  %v185 = udiv i64 %v124, 100
  store i64 9079935587540550196, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 14), align 8
  br label %b179

b179:                                             ; preds = %b180, %b181
  %v186 = phi i32 [ %v182, %b181 ], [ %v155, %b180 ]
  br label %b177

b176:                                             ; preds = %b168
  %v187 = mul i8 %v162, %v161
  %v188 = and i64 %v18, 7
  %v189 = getelementptr inbounds i8, ptr @g1, i64 %v188
  store i8 %v162, ptr %v189, align 1
  %v190 = add i64 %v156, -9223372036854775808
  %v191 = mul <8 x i32> %v52, %v52
  br label %b177

b177:                                             ; preds = %b176, %b179
  %v192 = phi i32 [ %v173, %b179 ], [ %v154, %b176 ]
  %v193 = phi i32 [ %v186, %b179 ], [ %v155, %b176 ]
  %v194 = phi i32 [ %v186, %b179 ], [ %v155, %b176 ]
  br i1 %v7, label %b195, label %b197

b195:                                             ; preds = %b177
  br label %b197

b197:                                             ; preds = %b195, %b177
  %v198 = phi i32 [ %v194, %b177 ], [ %v192, %b195 ]
  %v199 = phi i32 [ %v193, %b177 ], [ %v192, %b195 ]
  br label %b169

b169:                                             ; preds = %b197, %b167
  %v200 = phi i32 [ %v170, %b167 ], [ %v198, %b197 ]
  %v201 = phi i32 [ %v171, %b167 ], [ %v194, %b197 ]
  %v202 = phi i32 [ %v170, %b167 ], [ %v199, %b197 ]
  ret i32 %v202
}

; Function Attrs: noinline
define i32 @f1(i128 %p0, i16 %p1, i32 %p2, i8 %p3) #0 {
entry:
  %v203 = call i32 @f0(i128 %p0, i32 %p2, <16 x i16> zeroinitializer, i32 %p2)
  %v204 = trunc i8 %p3 to i1
  br i1 %v204, label %b205, label %b207

b205:                                             ; preds = %entry
  %v208 = sext i16 %p1 to i64
  %v209 = trunc i64 %v208 to i16
  %v210 = sext i1 %v204 to i16
  %v211 = insertelement <16 x i16> poison, i16 %v210, i32 0
  %v212 = shufflevector <16 x i16> %v211, <16 x i16> poison, <16 x i32> zeroinitializer
  %v213 = add <16 x i16> %v212, <i16 1024, i16 0, i16 -13417, i16 1, i16 -16705, i16 16384, i16 1, i16 1, i16 -32768, i16 6849, i16 -32768, i16 20342, i16 -1, i16 3, i16 2, i16 -6048>
  %v214 = and i32 %p2, 15
  %v215 = extractelement <16 x i16> %v213, i32 %v214
  br label %b207

b207:                                             ; preds = %b205, %entry
  %v216 = phi i16 [ %p1, %entry ], [ %v210, %b205 ]
  %v217 = sub i16 %p1, %v216
  %v218 = icmp ne i32 %v203, %p2
  %v219 = select i1 %v218, i32 %v203, i32 2147483647
  %v220 = sub i128 %p0, %p0
  %v221 = sext i1 %v204 to i64
  %v222 = and i64 %v221, 15
  %v223 = getelementptr inbounds i64, ptr @g0, i64 %v222
  %v224 = load i64, ptr %v223, align 8
  %v225 = and i64 %v221, 7
  %v226 = getelementptr inbounds i8, ptr @g1, i64 %v225
  %v227 = load i8, ptr %v226, align 1
  %v228 = icmp ult i32 -2097221222, %v203
  %v229 = icmp slt i32 %p2, %p2
  %v230 = select i1 %v229, i32 %p2, i32 %v219
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v227, i64 121, i1 false)
  %v231 = trunc i64 %v224 to i8
  %v232 = insertelement <16 x i8> poison, i8 %v231, i32 0
  %v233 = shufflevector <16 x i8> %v232, <16 x i8> poison, <16 x i32> zeroinitializer
  %v234 = add <16 x i8> %v233, <i8 -1, i8 -1, i8 -128, i8 -1, i8 -128, i8 127, i8 8, i8 -128, i8 127, i8 -128, i8 127, i8 2, i8 -128, i8 1, i8 -128, i8 -128>
  %v235 = xor <16 x i8> %v234, %v234
  %v236 = and i64 %v221, 15
  %v237 = getelementptr inbounds i64, ptr @g0, i64 %v236
  store i64 %v224, ptr %v237, align 8
  %v238 = or i128 %p0, 1
  %v239 = lshr i128 %v220, 1
  %v240 = sdiv i128 %v239, %v238
  %v241 = lshr i64 %v221, 1
  %v242 = srem i64 %v241, 8796093022208
  %v243 = and i8 %p3, 15
  switch i8 %v243, label %b245 [
    i8 2, label %b246
    i8 14, label %b247
    i8 12, label %b246
  ]

b246:                                             ; preds = %b207, %b207
  %v248 = call i8 @llvm.bitreverse.i8(i8 %p3)
  %v249 = trunc i128 %v240 to i32
  %v250 = insertelement <2 x i32> poison, i32 %v249, i32 0
  %v251 = shufflevector <2 x i32> %v250, <2 x i32> poison, <2 x i32> zeroinitializer
  %v252 = add <2 x i32> %v251, zeroinitializer
  %v253 = add <2 x i32> %v252, %v252
  br label %b254

b254:                                             ; preds = %b254, %b246
  %i256 = phi i32 [ 0, %b246 ], [ %v260, %b254 ]
  %c257 = phi i64 [ %v224, %b246 ], [ %c258, %b254 ]
  %c258 = phi i64 [ %v224, %b246 ], [ -1, %b254 ]
  %v259 = sub <16 x i8> %v235, %v235
  %v260 = add i32 %i256, 3
  %v261 = icmp ult i32 %v260, 30
  br i1 %v261, label %b254, label %b255

b255:                                             ; preds = %b254
  %v262 = phi i64 [ %v242, %b254 ]
  %v263 = phi i32 [ %v230, %b254 ]
  br label %b244

b247:                                             ; preds = %b207
  %v264 = trunc i32 %v203 to i16
  %v265 = insertelement <8 x i16> poison, i16 %v264, i32 0
  %v266 = shufflevector <8 x i16> %v265, <8 x i16> poison, <8 x i32> zeroinitializer
  %v267 = add <8 x i16> %v266, <i16 32767, i16 1, i16 -32768, i16 32767, i16 16384, i16 -32768, i16 -32768, i16 -10558>
  %v268 = call <8 x i16> @llvm.ctpop.v8i16(<8 x i16> %v267)
  br label %b244

b245:                                             ; preds = %b207
  %v269 = insertelement <32 x i8> <i8 -128, i8 -1, i8 0, i8 16, i8 -128, i8 41, i8 -128, i8 127, i8 -128, i8 64, i8 2, i8 64, i8 -128, i8 0, i8 127, i8 -128, i8 -128, i8 -93, i8 -35, i8 1, i8 -1, i8 4, i8 127, i8 127, i8 -128, i8 3, i8 -111, i8 16, i8 -1, i8 -128, i8 -53, i8 -128>, i8 %v227, i32 21
  %v270 = sext i16 %p1 to i32
  %v271 = insertelement <8 x i32> poison, i32 %v270, i32 0
  %v272 = shufflevector <8 x i32> %v271, <8 x i32> poison, <8 x i32> zeroinitializer
  %v273 = add <8 x i32> %v272, <i32 3, i32 -1, i32 -1, i32 1425372439, i32 3, i32 0, i32 2147483647, i32 754271571>
  %v274 = mul <8 x i32> %v273, %v273
  br label %b244

b244:                                             ; preds = %b245, %b247, %b255
  %v275 = phi <2 x i32> [ %v253, %b255 ], [ <i32 -1, i32 1116795438>, %b247 ], [ <i32 4, i32 -940903086>, %b245 ]
  %v276 = phi i32 [ %v263, %b255 ], [ %v230, %b247 ], [ %v270, %b245 ]
  %v277 = phi i8 [ %v231, %b255 ], [ %v227, %b247 ], [ %v227, %b245 ]
  br label %b278

b278:                                             ; preds = %b315, %b244
  %i280 = phi i32 [ 0, %b244 ], [ %v348, %b315 ]
  %c281 = phi i64 [ %v224, %b244 ], [ %v335, %b315 ]
  %v282 = trunc i64 %v221 to i16
  %v283 = insertelement <8 x i16> poison, i16 %v282, i32 0
  %v284 = shufflevector <8 x i16> %v283, <8 x i16> poison, <8 x i32> zeroinitializer
  %v285 = add <8 x i16> %v284, zeroinitializer
  %v286 = sub <8 x i16> %v285, %v285
  %v289 = and i16 %v216, 7
  %v290 = or i16 %v289, 1
  %v291 = mul i16 %v290, 1
  br label %b287

b287:                                             ; preds = %b305, %b278
  %i292 = phi i16 [ 0, %b278 ], [ %v309, %b305 ]
  %c293 = phi i16 [ %v217, %b278 ], [ %v282, %b305 ]
  %c294 = phi i64 [ %v224, %b278 ], [ %c294, %b305 ]
  %c295 = phi i32 [ %v219, %b278 ], [ %c295, %b305 ]
  %c296 = phi i16 [ %v282, %b278 ], [ %p1, %b305 ]
  %v297 = icmp ult i32 %i280, %c295
  %v298 = call i64 @llvm.uadd.sat.i64(i64 %c281, i64 %v224)
  %v299 = call i1 @llvm.umin.i1(i1 %v218, i1 %v229)
  %v300 = icmp eq i64 %v298, %v298
  %v301 = and i64 %v221, 15
  %v302 = getelementptr inbounds i64, ptr @g0, i64 %v301
  %v303 = load i64, ptr %v302, align 8
  %v304 = add i8 %v227, %v277
  br i1 %v297, label %b288, label %b305

b305:                                             ; preds = %b287
  %v306 = call i32 @llvm.abs.i32(i32 %c295, i1 false)
  %v307 = and i16 %c293, %i292
  %v308 = and i32 %c295, %i280
  %v309 = add i16 %i292, 1
  %v310 = icmp ne i16 %v309, %v291
  br i1 %v310, label %b287, label %b288

b288:                                             ; preds = %b305, %b287
  %v311 = phi i64 [ %v298, %b287 ], [ %v298, %b305 ]
  %v312 = phi i64 [ %v298, %b287 ], [ %c294, %b305 ]
  br i1 %v229, label %b313, label %b314

b313:                                             ; preds = %b288
  %v316 = icmp ule i32 %v219, %p2
  %v317 = and i64 %v242, 15
  %v318 = getelementptr inbounds i64, ptr @g0, i64 %v317
  %v319 = load i64, ptr %v318, align 8
  %v320 = sub <8 x i16> %v285, %v285
  %v321 = sub <2 x i32> <i32 1024, i32 -1>, <i32 -1, i32 67108864>
  %v322 = and i64 %v319, 7
  %v323 = getelementptr inbounds i8, ptr @g1, i64 %v322
  %v324 = load i8, ptr %v323, align 1
  br label %b315

b314:                                             ; preds = %b288
  %v325 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 2), align 1
  %v326 = icmp eq i32 %v230, %v230
  %v327 = call i64 @llvm.usub.sat.i64(i64 %c281, i64 %v312)
  %v328 = and i64 %v311, 15
  %v329 = getelementptr inbounds i64, ptr @g0, i64 %v328
  store i64 %c281, ptr %v329, align 8
  %v330 = insertelement <4 x i16> poison, i16 %v217, i32 0
  %v331 = shufflevector <4 x i16> %v330, <4 x i16> poison, <4 x i32> zeroinitializer
  %v332 = add <4 x i16> %v331, <i16 -32768, i16 512, i16 8192, i16 -32768>
  %v333 = mul <4 x i16> %v332, zeroinitializer
  br label %b315

b315:                                             ; preds = %b314, %b313
  %v334 = phi <2 x i32> [ %v321, %b313 ], [ %v275, %b314 ]
  %v335 = phi i64 [ %v319, %b313 ], [ %v311, %b314 ]
  %v336 = phi i8 [ %v231, %b313 ], [ %v231, %b314 ]
  %v337 = and i64 %v311, 7
  %v338 = getelementptr inbounds i8, ptr @g1, i64 %v337
  store i8 %v227, ptr %v338, align 1
  %v339 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 7), align 1
  %v340 = sub <8 x i16> %v286, %v285
  %v341 = and i64 %v335, 15
  %v342 = getelementptr inbounds i64, ptr @g0, i64 %v341
  %v343 = load i64, ptr %v342, align 8
  %v344 = lshr i32 %v276, 2
  %v345 = lshr i32 2147483647, 2
  %v346 = add nuw i32 %v344, %v345
  %v347 = sub nsw i32 %v344, %v345
  %v348 = add i32 %i280, 3
  %v349 = icmp ult i32 %v348, 60
  br i1 %v349, label %b278, label %b279

b279:                                             ; preds = %b315
  %v350 = phi i16 [ %v216, %b315 ]
  %v351 = phi i64 [ %v343, %b315 ]
  %v352 = lshr i16 1, 2
  %v353 = lshr i16 %p1, 2
  %v354 = add nuw nsw i16 %v352, %v353
  %v355 = sub nsw i16 %v352, %v353
  %v356 = icmp sge i64 %v242, %v351
  %v357 = sext i8 %v277 to i64
  %v358 = zext i1 %v204 to i8
  %v359 = insertelement <32 x i8> poison, i8 %v358, i32 0
  %v360 = shufflevector <32 x i8> %v359, <32 x i8> poison, <32 x i32> zeroinitializer
  %v361 = add <32 x i8> %v360, <i8 2, i8 3, i8 -92, i8 127, i8 -1, i8 -128, i8 -1, i8 9, i8 -1, i8 -128, i8 0, i8 127, i8 127, i8 -67, i8 -1, i8 -1, i8 127, i8 -128, i8 3, i8 127, i8 22, i8 0, i8 16, i8 -1, i8 -32, i8 0, i8 2, i8 3, i8 2, i8 3, i8 64, i8 127>
  %v362 = insertelement <32 x i8> %v361, i8 %v227, i32 6
  br i1 %v228, label %b363, label %b365

b363:                                             ; preds = %b279
  %v366 = and i64 %v351, 15
  %v367 = getelementptr inbounds i64, ptr @g0, i64 %v366
  store i64 %v351, ptr %v367, align 8
  %v368 = trunc i32 %v276 to i16
  %v369 = insertelement <16 x i16> poison, i16 %v368, i32 0
  %v370 = shufflevector <16 x i16> %v369, <16 x i16> poison, <16 x i32> zeroinitializer
  %v371 = add <16 x i16> %v370, <i16 -2789, i16 16034, i16 0, i16 16384, i16 -32768, i16 -1, i16 32767, i16 -32768, i16 -20129, i16 -1, i16 -32768, i16 -1, i16 512, i16 -32768, i16 32767, i16 -1>
  %v372 = call i32 @f0(i128 1, i32 2147483647, <16 x i16> %v371, i32 %v219)
  %v373 = add i64 %v351, 512
  br label %b365

b365:                                             ; preds = %b363, %b279
  %v374 = phi i32 [ %v230, %b279 ], [ 2147483647, %b363 ]
  %v375 = phi <16 x i16> [ <i16 -32768, i16 -1, i16 3, i16 32767, i16 -6607, i16 -1, i16 -1, i16 -32768, i16 16384, i16 -32768, i16 18334, i16 2048, i16 -1, i16 4, i16 469, i16 32767>, %b279 ], [ %v371, %b363 ]
  %v376 = trunc i64 %v224 to i8
  %v377 = mul i8 127, %v231
  %v378 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %v224, i64 %v357)
  %v379 = extractvalue { i64, i1 } %v378, 0
  %v380 = extractvalue { i64, i1 } %v378, 1
  %v381 = call i128 @llvm.fshr.i128(i128 %p0, i128 -9223372036854775808, i128 %p0)
  %v382 = zext i1 %v380 to i64
  %v383 = and i64 %v379, 7
  %v384 = getelementptr inbounds i8, ptr @g1, i64 %v383
  store i8 %v277, ptr %v384, align 1
  %v385 = xor i64 %v357, %v242
  %v386 = zext i16 %v216 to i32
  %v387 = insertelement <8 x i32> poison, i32 %v386, i32 0
  %v388 = shufflevector <8 x i32> %v387, <8 x i32> poison, <8 x i32> zeroinitializer
  %v389 = add <8 x i32> %v388, <i32 -1, i32 -1, i32 -2147483648, i32 -1, i32 -2147483648, i32 2147483647, i32 131072, i32 -2147483648>
  %v390 = add <8 x i32> zeroinitializer, %v389
  store i64 %v382, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 14), align 8
  %v391 = or i64 %v385, 1
  %v392 = urem i64 32, %v391
  %v393 = trunc i64 %v382 to i8
  %v394 = insertelement <8 x i8> poison, i8 %v393, i32 0
  %v395 = shufflevector <8 x i8> %v394, <8 x i8> poison, <8 x i32> zeroinitializer
  %v396 = add <8 x i8> %v395, <i8 2, i8 1, i8 127, i8 -128, i8 -128, i8 127, i8 127, i8 -1>
  %v397 = and <8 x i8> <i8 127, i8 127, i8 -1, i8 1, i8 -1, i8 -128, i8 -46, i8 -1>, splat (i8 7)
  %v398 = shl <8 x i8> %v396, %v397
  ret i32 %v386
}

define i64 @f2(i32 %p0, <32 x i8> %p1, <2 x i32> %p2, i32 %p3, <4 x i32> %p4, i32 %p5, i32 %p6) {
entry:
  %v399 = or <32 x i8> %p1, splat (i8 1)
  %v400 = urem <32 x i8> %p1, %v399
  %v401 = call i32 @llvm.fshr.i32(i32 1759749972, i32 1759749972, i32 %p6)
  %v402 = or i32 %p3, 1
  %v403 = lshr i32 %p6, 1
  %v404 = sdiv i32 %v403, %v402
  %v405 = zext i32 %p0 to i128
  %v406 = lshr i128 %v405, 2
  %v407 = lshr i128 3, 2
  %v408 = add nuw i128 %v406, %v407
  %v409 = sub nsw i128 %v406, %v407
  %v412 = zext i32 %p0 to i64
  %v413 = trunc i32 %p5 to i16
  %v414 = and i16 %v413, 7
  %v415 = or i16 %v414, 1
  %v416 = mul i16 %v415, 2
  br label %b410

b410:                                             ; preds = %b410, %entry
  %i417 = phi i16 [ 0, %entry ], [ %v426, %b410 ]
  %c418 = phi i32 [ -1, %entry ], [ %c418, %b410 ]
  %c419 = phi i32 [ %v404, %entry ], [ %c418, %b410 ]
  %c420 = phi i64 [ %v412, %entry ], [ %v412, %b410 ]
  %v421 = trunc i32 %p3 to i16
  %v422 = insertelement <4 x i16> poison, i16 %v421, i32 0
  %v423 = shufflevector <4 x i16> %v422, <4 x i16> poison, <4 x i32> zeroinitializer
  %v424 = add <4 x i16> %v423, <i16 24385, i16 1, i16 2, i16 32767>
  %v425 = or <4 x i16> %v424, %v424
  %v426 = add i16 %i417, 2
  %v427 = icmp ult i16 %v426, %v416
  br i1 %v427, label %b410, label %b411

b411:                                             ; preds = %b410
  %v428 = phi i32 [ %v404, %b410 ]
  %v429 = lshr <32 x i8> %p1, splat (i8 2)
  %v430 = lshr <32 x i8> %p1, splat (i8 2)
  %v431 = add nuw nsw <32 x i8> %v429, %v430
  %v432 = sub nsw <32 x i8> %v429, %v430
  %v433 = trunc i32 %p6 to i16
  %v434 = insertelement <4 x i16> poison, i16 %v433, i32 0
  %v435 = shufflevector <4 x i16> %v434, <4 x i16> poison, <4 x i32> zeroinitializer
  %v436 = add <4 x i16> %v435, <i16 3, i16 -32768, i16 -1, i16 1>
  %v437 = sext <4 x i16> %v436 to <4 x i64>
  %v438 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 4), align 8
  %v439 = trunc i32 %v428 to i16
  %v440 = insertelement <16 x i16> poison, i16 %v439, i32 0
  %v441 = shufflevector <16 x i16> %v440, <16 x i16> poison, <16 x i32> zeroinitializer
  %v442 = add <16 x i16> %v441, <i16 -32768, i16 32767, i16 -32768, i16 -1163, i16 4096, i16 0, i16 32767, i16 11212, i16 -1, i16 -32768, i16 -32768, i16 -1, i16 1, i16 -32768, i16 -1, i16 32767>
  %v443 = call i32 @f0(i128 5912463133006517783, i32 %p6, <16 x i16> %v442, i32 %v401)
  %v444 = udiv i32 %v404, 1424858178
  %v445 = lshr i128 %v405, 2
  %v446 = lshr i128 %v409, 2
  %v447 = add nsw i128 %v445, %v446
  %v448 = sub nsw i128 %v445, %v446
  %v449 = and i64 %v438, 15
  %v450 = getelementptr inbounds i64, ptr @g0, i64 %v449
  %v451 = load i64, ptr %v450, align 8
  %v452 = and i64 %v438, 7
  %v453 = getelementptr inbounds i8, ptr @g1, i64 %v452
  %v454 = load i8, ptr %v453, align 1
  %v455 = icmp uge i64 %v438, -1
  %v456 = select i1 %v455, i64 %v451, i64 9223372036854775807
  %v457 = trunc i32 %p3 to i8
  %v458 = insertelement <3 x i32> poison, i32 %v428, i32 0
  %v459 = shufflevector <3 x i32> %v458, <3 x i32> poison, <3 x i32> zeroinitializer
  %v460 = add <3 x i32> %v459, <i32 -1, i32 1074614105, i32 3>
  %v461 = mul <3 x i32> %v460, %v460
  %v462 = zext i8 %v454 to i32
  %v463 = and i64 %v438, 15
  %v464 = getelementptr inbounds i64, ptr @g0, i64 %v463
  %v465 = load i64, ptr %v464, align 8
  %v466 = and i64 %v456, 63
  %v467 = lshr i64 %v456, %v466
  %v468 = and i64 %v438, 15
  %v469 = getelementptr inbounds i64, ptr @g0, i64 %v468
  store i64 %v456, ptr %v469, align 8
  %v470 = sub i8 %v454, -128
  %v471 = and i64 %v465, %v451
  %v472 = xor i32 %v462, 1024606340
  %v473 = call i16 @llvm.bitreverse.i16(i16 %v433)
  %v474 = and i64 %v456, 15
  %v475 = getelementptr inbounds i64, ptr @g0, i64 %v474
  %v476 = load i64, ptr %v475, align 8
  %v477 = and i64 %v467, 15
  %v478 = getelementptr inbounds i64, ptr @g0, i64 %v477
  store i64 %v476, ptr %v478, align 8
  store i8 %v470, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 4), align 1
  %v479 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 1), align 1
  %v480 = or i16 %v433, %v439
  %v481 = icmp eq i64 %v465, %v465
  %v482 = and i64 %v467, 15
  %v483 = getelementptr inbounds i64, ptr @g0, i64 %v482
  %v484 = load i64, ptr %v483, align 8
  %v485 = icmp ne i64 %v471, %v476
  %v486 = select i1 %v485, i64 4539841985428342317, i64 %v471
  %v487 = icmp uge i64 %v471, %v451
  %v488 = and i64 %v465, 9223372036854775807
  %v489 = add <4 x i32> %p4, %p4
  br i1 %v481, label %b490, label %b492

b490:                                             ; preds = %b411
  %v493 = trunc i32 %v472 to i8
  %v494 = insertelement <16 x i8> poison, i8 %v493, i32 0
  %v495 = shufflevector <16 x i8> %v494, <16 x i8> poison, <16 x i32> zeroinitializer
  %v496 = add <16 x i8> %v495, <i8 48, i8 127, i8 18, i8 -59, i8 -128, i8 -128, i8 1, i8 -105, i8 -1, i8 -128, i8 -128, i8 116, i8 15, i8 1, i8 127, i8 1>
  %v497 = shufflevector <16 x i8> %v496, <16 x i8> %v496, <16 x i32> <i32 0, i32 16, i32 1, i32 17, i32 2, i32 18, i32 3, i32 19, i32 4, i32 20, i32 5, i32 21, i32 6, i32 22, i32 7, i32 23>
  %v498 = call i8 @llvm.umin.i8(i8 %v470, i8 %v457)
  %v499 = add i16 %v433, %v473
  %v500 = zext <8 x i8> zeroinitializer to <8 x i16>
  br label %b492

b492:                                             ; preds = %b490, %b411
  %v501 = phi i8 [ %v470, %b411 ], [ %v493, %b490 ]
  %v502 = phi <16 x i8> [ zeroinitializer, %b411 ], [ %v497, %b490 ]
  %v503 = phi i16 [ %v439, %b411 ], [ %v480, %b490 ]
  store i64 %v486, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 14), align 8
  %v504 = icmp ne i128 %v448, %v447
  %v505 = zext i32 %p3 to i64
  %v506 = insertelement <2 x i64> poison, i64 %v505, i32 0
  %v507 = shufflevector <2 x i64> %v506, <2 x i64> poison, <2 x i32> zeroinitializer
  %v508 = add <2 x i64> %v507, zeroinitializer
  %v509 = sub <2 x i64> %v508, %v508
  %v510 = sub i64 -1, %v484
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v470, i64 128, i1 false)
  %v511 = lshr i64 %v505, 1
  %v512 = sdiv i64 %v511, 50063809045162573
  %v513 = add i32 %v462, %v444
  %v514 = call i64 @llvm.umax.i64(i64 %v510, i64 %v456)
  %v515 = icmp eq <16 x i16> %v442, <i16 8, i16 -32768, i16 -1, i16 0, i16 -1, i16 -1, i16 -9081, i16 -12150, i16 1, i16 32767, i16 32767, i16 0, i16 1, i16 2, i16 32767, i16 -32768>
  %v516 = select <16 x i1> %v515, <16 x i16> zeroinitializer, <16 x i16> %v442
  %v517 = lshr i32 %v513, 2
  %v518 = lshr i32 %v513, 2
  %v519 = add nuw i32 %v517, %v518
  %v520 = sub nsw i32 %v517, %v518
  %v521 = icmp uge i32 %v519, %v519
  %v522 = trunc i64 %v438 to i32
  %v523 = insertelement <8 x i32> poison, i32 %v522, i32 0
  %v524 = shufflevector <8 x i32> %v523, <8 x i32> poison, <8 x i32> zeroinitializer
  %v525 = add <8 x i32> %v524, zeroinitializer
  %v526 = select i1 %v521, <8 x i32> %v525, <8 x i32> %v525
  %v527 = icmp ugt i64 %v486, %v514
  store i64 %v505, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 7), align 8
  br i1 %v527, label %b528, label %b529

b528:                                             ; preds = %b492
  %v531 = or i16 %v503, %v473
  %v532 = shufflevector <4 x i64> %v437, <4 x i64> %v437, <4 x i32> <i32 0, i32 4, i32 1, i32 5>
  %v533 = call <16 x i16> @llvm.umax.v16i16(<16 x i16> %v442, <16 x i16> %v442)
  br label %b530

b529:                                             ; preds = %b492
  %v534 = sext <4 x i32> %v489 to <4 x i64>
  %v535 = call i32 @f1(i128 %v409, i16 -1, i32 %p3, i8 %v470)
  br label %b530

b530:                                             ; preds = %b529, %b528
  %v536 = phi <16 x i16> [ %v442, %b528 ], [ %v442, %b529 ]
  %v537 = phi i16 [ %v531, %b528 ], [ %v503, %b529 ]
  %v538 = and i64 %v512, 7
  %v539 = getelementptr inbounds i8, ptr @g1, i64 %v538
  %v540 = load i8, ptr %v539, align 1
  %v541 = call i32 @llvm.bitreverse.i32(i32 %v519)
  %v542 = call i32 @f1(i128 -9223372036854775808, i16 %v537, i32 %v522, i8 -1)
  %v543 = sub <4 x i32> %p4, %p4
  %v544 = sub i128 %v447, %v448
  %v545 = and i64 %v486, 7
  %v546 = getelementptr inbounds i8, ptr @g1, i64 %v545
  store i8 %v470, ptr %v546, align 1
  %v547 = call i64 @llvm.fshr.i64(i64 -9223372036854775808, i64 -9223372036854775808, i64 %v505)
  %v548 = and <8 x i32> %v525, splat (i32 31)
  %v549 = ashr <8 x i32> %v526, %v548
  %v550 = trunc i32 %v513 to i8
  %v551 = insertelement <8 x i8> poison, i8 %v550, i32 0
  %v552 = shufflevector <8 x i8> %v551, <8 x i8> poison, <8 x i32> zeroinitializer
  %v553 = add <8 x i8> %v552, zeroinitializer
  %v554 = add <8 x i8> %v553, %v553
  %v555 = and i64 %v514, 7
  %v556 = getelementptr inbounds i8, ptr @g1, i64 %v555
  store i8 -128, ptr %v556, align 1
  %v557 = and i64 %v510, 15
  %v558 = getelementptr inbounds i64, ptr @g0, i64 %v557
  store i64 2112706111715748044, ptr %v558, align 8
  %v559 = and i64 3033963001591511816, 7
  %v560 = getelementptr inbounds i8, ptr @g1, i64 %v559
  %v561 = load i8, ptr %v560, align 1
  %v562 = and i1 %v487, %v521
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v561, i64 2, i1 false)
  br i1 false, label %b563, label %b565

b563:                                             ; preds = %b530
  %v566 = add i64 %v514, %v547
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v540, i64 8, i1 false)
  br label %b565

b565:                                             ; preds = %b563, %b530
  %v567 = phi i64 [ %v514, %b530 ], [ %v514, %b563 ]
  %v568 = phi i64 [ %v512, %b530 ], [ %v514, %b563 ]
  %v569 = phi i64 [ -1, %b530 ], [ %v547, %b563 ]
  %v570 = lshr i64 %v510, 2
  %v571 = lshr i64 %v568, 2
  %v572 = add nsw i64 %v570, %v571
  %v573 = sub nsw i64 %v570, %v571
  switch i8 127, label %b575 [
    i8 6, label %b576
    i8 4, label %b577
  ]

b576:                                             ; preds = %b565
  %v579 = trunc i32 %v404 to i16
  %v580 = insertelement <8 x i16> poison, i16 %v579, i32 0
  %v581 = shufflevector <8 x i16> %v580, <8 x i16> poison, <8 x i32> zeroinitializer
  %v582 = add <8 x i16> %v581, <i16 -16675, i16 -32768, i16 8, i16 0, i16 12692, i16 32767, i16 0, i16 128>
  %v583 = mul <8 x i16> zeroinitializer, %v582
  br label %b574

b577:                                             ; preds = %b565
  %v586 = and i8 %v454, 7
  %v587 = or i8 %v586, 1
  %v588 = mul i8 %v587, 3
  br label %b584

b584:                                             ; preds = %b584, %b577
  %i589 = phi i8 [ 0, %b577 ], [ %v591, %b584 ]
  %c590 = phi i16 [ -1, %b577 ], [ %v433, %b584 ]
  %v591 = add i8 %i589, 3
  %v592 = icmp ult i8 %v591, %v588
  br i1 %v592, label %b584, label %b585

b585:                                             ; preds = %b584
  %v593 = phi i16 [ %v537, %b584 ]
  br label %b574

b575:                                             ; preds = %b565
  br label %b574

b574:                                             ; preds = %b575, %b585, %b576
  %v594 = phi <8 x i16> [ %v582, %b576 ], [ <i16 3, i16 -1, i16 -1, i16 1024, i16 32767, i16 1, i16 -1, i16 32767>, %b585 ], [ <i16 -32768, i16 -32768, i16 -32768, i16 -32768, i16 -1, i16 0, i16 16, i16 31414>, %b575 ]
  ret i64 %v569
}

define i16 @f3() {
entry:
  %v595 = xor <3 x i32> <i32 2147483647, i32 1, i32 -2026855985>, <i32 -1, i32 2, i32 -1142621575>
  %v596 = call i32 @f1(i128 70368744177664, i16 2, i32 2, i8 -28)
  %v597 = zext i32 %v596 to i64
  %v598 = mul i64 %v597, %v597
  %v599 = sub i64 %v598, %v598
  %v600 = and i64 %v599, %v599
  %v601 = trunc i64 %v598 to i8
  %v602 = insertelement <16 x i8> poison, i8 %v601, i32 0
  %v603 = shufflevector <16 x i8> %v602, <16 x i8> poison, <16 x i32> zeroinitializer
  %v604 = add <16 x i8> %v603, <i8 64, i8 -1, i8 75, i8 127, i8 -112, i8 -128, i8 127, i8 127, i8 127, i8 -1, i8 -7, i8 8, i8 -128, i8 -1, i8 127, i8 -128>
  %v605 = call i8 @llvm.vector.reduce.smax.v16i8(<16 x i8> %v604)
  %v606 = trunc i64 %v597 to i1
  br i1 %v606, label %b607, label %b608

b607:                                             ; preds = %entry
  %v610 = call i8 @llvm.bitreverse.i8(i8 %v605)
  br label %b609

b608:                                             ; preds = %entry
  %v611 = add i32 %v596, -1
  br label %b609

b609:                                             ; preds = %b608, %b607
  %v612 = phi i8 [ %v610, %b607 ], [ %v601, %b608 ]
  %v613 = phi i8 [ %v601, %b607 ], [ %v601, %b608 ]
  %v614 = phi i8 [ %v601, %b607 ], [ %v605, %b608 ]
  %v615 = icmp sle i64 %v599, %v599
  %v616 = select i1 %v615, i64 %v600, i64 %v599
  %v617 = and i64 -9223372036854775808, 7
  %v618 = getelementptr inbounds i8, ptr @g1, i64 %v617
  store i8 %v613, ptr %v618, align 1
  store i64 %v599, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 4), align 8
  %v619 = sext i64 %v598 to i128
  %v620 = or i128 %v619, 1
  %v621 = lshr i128 %v619, 1
  %v622 = srem i128 %v621, %v620
  %v623 = icmp ne i8 %v612, %v605
  %v624 = select i1 %v623, i8 %v612, i8 %v614
  %v625 = zext i32 %v596 to i64
  %v626 = insertelement <2 x i64> poison, i64 %v625, i32 0
  %v627 = shufflevector <2 x i64> %v626, <2 x i64> poison, <2 x i32> zeroinitializer
  %v628 = add <2 x i64> %v627, <i64 -1, i64 -8178192450598177357>
  %v629 = call i64 @llvm.vector.reduce.xor.v2i64(<2 x i64> %v628)
  %v630 = and i64 %v616, 7
  %v631 = getelementptr inbounds i8, ptr @g1, i64 %v630
  %v632 = load i8, ptr %v631, align 1
  %v633 = trunc i8 %v624 to i1
  %v634 = or i1 %v606, %v623
  %v635 = and i32 %v596, 31
  %v636 = lshr i32 %v596, %v635
  %v637 = and i64 %v599, 15
  %v638 = getelementptr inbounds i64, ptr @g0, i64 %v637
  %v639 = load i64, ptr %v638, align 8
  %v640 = shufflevector <3 x i32> %v595, <3 x i32> %v595, <3 x i32> <i32 2, i32 1, i32 0>
  %v641 = and i32 %v596, %v596
  %v642 = trunc i64 %v600 to i16
  %v643 = insertelement <16 x i16> poison, i16 %v642, i32 0
  %v644 = shufflevector <16 x i16> %v643, <16 x i16> poison, <16 x i32> zeroinitializer
  %v645 = add <16 x i16> %v644, <i16 32767, i16 -21537, i16 -30250, i16 -32768, i16 29572, i16 128, i16 32767, i16 512, i16 -32768, i16 0, i16 -18152, i16 -1, i16 32767, i16 -1, i16 -7972, i16 -32768>
  %v646 = shufflevector <16 x i16> %v645, <16 x i16> %v645, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %v647 = insertelement <32 x i8> poison, i8 %v614, i32 0
  %v648 = shufflevector <32 x i8> %v647, <32 x i8> poison, <32 x i32> zeroinitializer
  %v649 = add <32 x i8> %v648, zeroinitializer
  %v650 = shufflevector <32 x i8> %v649, <32 x i8> <i8 127, i8 -128, i8 62, i8 -128, i8 42, i8 127, i8 -1, i8 -1, i8 127, i8 -1, i8 -33, i8 127, i8 127, i8 -38, i8 -48, i8 2, i8 2, i8 -128, i8 -1, i8 -1, i8 -1, i8 -1, i8 -1, i8 3, i8 -1, i8 -21, i8 -1, i8 2, i8 62, i8 2, i8 32, i8 20>, <32 x i32> <i32 25, i32 29, i32 14, i32 60, i32 0, i32 54, i32 37, i32 58, i32 59, i32 47, i32 38, i32 1, i32 42, i32 41, i32 2, i32 48, i32 31, i32 54, i32 2, i32 0, i32 26, i32 9, i32 9, i32 58, i32 62, i32 32, i32 32, i32 24, i32 24, i32 12, i32 36, i32 28>
  br i1 %v623, label %b651, label %b652

b651:                                             ; preds = %b609
  %v654 = sext i8 %v624 to i16
  %v655 = insertelement <8 x i16> poison, i16 %v654, i32 0
  %v656 = shufflevector <8 x i16> %v655, <8 x i16> poison, <8 x i32> zeroinitializer
  %v657 = add <8 x i16> %v656, <i16 -32768, i16 2048, i16 -32768, i16 18869, i16 1, i16 32, i16 32767, i16 -1>
  %v658 = and <8 x i16> %v657, %v657
  %v659 = insertelement <4 x i64> poison, i64 %v629, i32 0
  %v660 = shufflevector <4 x i64> %v659, <4 x i64> poison, <4 x i32> zeroinitializer
  %v661 = add <4 x i64> %v660, <i64 2216086899921662331, i64 7272265857028209004, i64 5822686104982149382, i64 -931784984058378318>
  %v662 = icmp ult <4 x i64> %v661, %v661
  %v663 = select <4 x i1> %v662, <4 x i64> %v661, <4 x i64> <i64 1955524891725142724, i64 -9223372036854775808, i64 -3483812262504388176, i64 -6672923781349463299>
  %v664 = shufflevector <32 x i8> %v649, <32 x i8> %v649, <32 x i32> <i32 0, i32 32, i32 1, i32 33, i32 2, i32 34, i32 3, i32 35, i32 4, i32 36, i32 5, i32 37, i32 6, i32 38, i32 7, i32 39, i32 8, i32 40, i32 9, i32 41, i32 10, i32 42, i32 11, i32 43, i32 12, i32 44, i32 13, i32 45, i32 14, i32 46, i32 15, i32 47>
  br label %b653

b652:                                             ; preds = %b609
  %v665 = urem i32 %v636, 100
  %v666 = and i32 %v641, 15
  switch i32 %v666, label %b668 [
    i32 1, label %b669
    i32 11, label %b670
    i32 6, label %b671
    i32 9, label %b669
    i32 4, label %b670
  ]

b669:                                             ; preds = %b652, %b652
  %v672 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 10), align 8
  br label %b667

b670:                                             ; preds = %b652, %b652
  %v673 = and i64 %v629, 15
  %v674 = getelementptr inbounds i64, ptr @g0, i64 %v673
  %v675 = load i64, ptr %v674, align 8
  br label %b667

b671:                                             ; preds = %b652
  br i1 %v615, label %b676, label %b677

b676:                                             ; preds = %b671
  %v679 = and i64 %v629, 15
  %v680 = getelementptr inbounds i64, ptr @g0, i64 %v679
  %v681 = load i64, ptr %v680, align 8
  %v682 = trunc i128 %v622 to i32
  %v683 = insertelement <8 x i32> poison, i32 %v682, i32 0
  %v684 = shufflevector <8 x i32> %v683, <8 x i32> poison, <8 x i32> zeroinitializer
  %v685 = add <8 x i32> %v684, <i32 -2147483648, i32 1, i32 -2147483648, i32 3, i32 2147483647, i32 3, i32 1248528959, i32 -1046293872>
  %v686 = call <8 x i32> @llvm.ctlz.v8i32(<8 x i32> %v685, i1 false)
  %v687 = and i64 %v625, 7
  %v688 = getelementptr inbounds i8, ptr @g1, i64 %v687
  store i8 %v613, ptr %v688, align 1
  %v689 = sub i8 %v624, %v624
  br label %b678

b677:                                             ; preds = %b671
  %v690 = call i64 @llvm.fshl.i64(i64 %v625, i64 9223372036854775807, i64 %v597)
  br label %b678

b678:                                             ; preds = %b677, %b676
  %v691 = phi i32 [ %v665, %b676 ], [ %v641, %b677 ]
  %v692 = and i8 %v601, 7
  %v693 = shl i8 %v624, %v692
  %v694 = and i64 %v639, 15
  %v695 = getelementptr inbounds i64, ptr @g0, i64 %v694
  %v696 = load i64, ptr %v695, align 8
  br label %b667

b668:                                             ; preds = %b652
  %v697 = zext i32 %v636 to i128
  br label %b667

b667:                                             ; preds = %b668, %b678, %b670, %b669
  %v698 = phi i64 [ %v629, %b669 ], [ %v639, %b670 ], [ %v639, %b678 ], [ %v629, %b668 ]
  %v699 = phi i64 [ %v639, %b669 ], [ %v675, %b670 ], [ %v639, %b678 ], [ %v629, %b668 ]
  %v700 = phi i64 [ %v672, %b669 ], [ %v675, %b670 ], [ %v639, %b678 ], [ %v625, %b668 ]
  %v701 = trunc i128 %v622 to i32
  %v702 = insertelement <4 x i32> poison, i32 %v701, i32 0
  %v703 = shufflevector <4 x i32> %v702, <4 x i32> poison, <4 x i32> zeroinitializer
  %v704 = add <4 x i32> %v703, <i32 2, i32 -2147483648, i32 -2147483648, i32 847791134>
  %v705 = add <4 x i32> %v704, %v704
  br label %b653

b653:                                             ; preds = %b667, %b651
  %v706 = phi <8 x i16> [ %v657, %b651 ], [ <i16 -32768, i16 18275, i16 32767, i16 32767, i16 512, i16 128, i16 -32768, i16 -1>, %b667 ]
  %v707 = phi <8 x i16> [ %v657, %b651 ], [ <i16 3, i16 -32768, i16 25030, i16 32767, i16 -32768, i16 21862, i16 22817, i16 -1>, %b667 ]
  ret i16 %v642
}

; Function Attrs: noinline
define i128 @f4(<4 x i64> %p0, i32 %p1, <4 x i32> %p2, i1 %p3, <8 x i16> %p4, i1 %p5, i1 %p6) #0 {
entry:
  %v708 = zext i1 %p6 to i64
  %v709 = and i64 %v708, 7
  %v710 = getelementptr inbounds i8, ptr @g1, i64 %v709
  %v711 = load i8, ptr %v710, align 1
  br i1 %p3, label %b712, label %b713

b712:                                             ; preds = %entry
  %v715 = sub i32 %p1, %p1
  br label %b714

b713:                                             ; preds = %entry
  br i1 %p3, label %b716, label %b718

b716:                                             ; preds = %b713
  %v719 = trunc i64 %v708 to i16
  %v720 = insertelement <4 x i16> poison, i16 %v719, i32 0
  %v721 = shufflevector <4 x i16> %v720, <4 x i16> poison, <4 x i32> zeroinitializer
  %v722 = add <4 x i16> %v721, <i16 64, i16 -29832, i16 32767, i16 26165>
  %v723 = and i32 %p1, 3
  %v724 = extractelement <4 x i16> %v722, i32 %v723
  br i1 %p3, label %b725, label %b727

b725:                                             ; preds = %b716
  %v728 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 9), align 8
  %v729 = icmp ule i64 %v728, %v708
  %v730 = select i1 %v729, i64 %v728, i64 %v728
  %v731 = mul i32 %p1, %p1
  %v732 = add i32 %p1, %v731
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v711, i64 8, i1 false)
  br label %b727

b727:                                             ; preds = %b725, %b716
  %v733 = phi i64 [ %v708, %b716 ], [ %v728, %b725 ]
  br i1 %p3, label %b734, label %b735

b734:                                             ; preds = %b727
  %v737 = xor i16 %v724, %v724
  %v738 = icmp sle i64 %v708, %v708
  %v739 = select i1 %v738, i64 %v708, i64 %v708
  %v740 = icmp ult i32 %p1, %p1
  %v741 = and i64 %v708, 7
  %v742 = getelementptr inbounds i8, ptr @g1, i64 %v741
  %v743 = load i8, ptr %v742, align 1
  br label %b736

b735:                                             ; preds = %b727
  %v744 = add i8 %v711, %v711
  %v745 = call i16 @llvm.ctpop.i16(i16 %v724)
  br label %b736

b736:                                             ; preds = %b735, %b734
  %v746 = phi i16 [ %v724, %b734 ], [ -1, %b735 ]
  %v747 = phi i1 [ %v740, %b734 ], [ %p3, %b735 ]
  br i1 %p3, label %b748, label %b750

b748:                                             ; preds = %b736
  %v751 = add i32 %p1, %p1
  %v752 = call i32 @llvm.fshr.i32(i32 %p1, i32 %p1, i32 %p1)
  br i1 %p3, label %b753, label %b754

b753:                                             ; preds = %b748
  %v756 = mul i32 %v751, %v752
  %v757 = lshr i64 %v708, 2
  %v758 = lshr i64 %v708, 2
  %v759 = add nuw nsw i64 %v757, %v758
  %v760 = sub nsw i64 %v757, %v758
  br label %b755

b754:                                             ; preds = %b748
  %v761 = insertelement <2 x i32> poison, i32 %v752, i32 0
  %v762 = shufflevector <2 x i32> %v761, <2 x i32> poison, <2 x i32> zeroinitializer
  %v763 = add <2 x i32> %v762, <i32 2048, i32 2147483647>
  %v764 = and <2 x i32> %v763, splat (i32 31)
  %v765 = shl <2 x i32> <i32 2147483647, i32 -1>, %v764
  br label %b755

b755:                                             ; preds = %b754, %b753
  %v766 = phi i64 [ %v759, %b753 ], [ %v733, %b754 ]
  br label %b750

b750:                                             ; preds = %b755, %b736
  %v767 = phi i32 [ %p1, %b736 ], [ %v752, %b755 ]
  %v768 = phi i32 [ %p1, %b736 ], [ %v752, %b755 ]
  %v769 = phi i64 [ %v708, %b736 ], [ %v766, %b755 ]
  br label %b718

b718:                                             ; preds = %b750, %b713
  %v770 = phi i16 [ 32767, %b713 ], [ %v719, %b750 ]
  %v771 = phi i64 [ %v708, %b713 ], [ %v733, %b750 ]
  %v772 = call <8 x i16> @llvm.abs.v8i16(<8 x i16> %p4, i1 false)
  %v773 = sub i32 %p1, %p1
  br label %b714

b714:                                             ; preds = %b718, %b712
  %v774 = phi i32 [ %p1, %b712 ], [ %p1, %b718 ]
  %v775 = phi i32 [ %v715, %b712 ], [ %v773, %b718 ]
  %v776 = and i32 %v774, 31
  %v777 = ashr i32 %p1, %v776
  %v778 = call i32 @llvm.fshr.i32(i32 %p1, i32 %p1, i32 %v775)
  %v779 = lshr i8 %v711, 2
  %v780 = lshr i8 -91, 2
  %v781 = add nuw i8 %v779, %v780
  %v782 = sub nsw i8 %v779, %v780
  %v783 = sext i8 %v711 to i16
  %v784 = insertelement <16 x i16> poison, i16 %v783, i32 0
  %v785 = shufflevector <16 x i16> %v784, <16 x i16> poison, <16 x i32> zeroinitializer
  %v786 = add <16 x i16> %v785, <i16 -1, i16 -29797, i16 2048, i16 -1, i16 -32768, i16 -9113, i16 -32768, i16 -1, i16 -32768, i16 2048, i16 -32768, i16 13754, i16 -1, i16 2, i16 -32768, i16 32767>
  %v787 = sub <16 x i16> %v786, %v786
  %v788 = zext i32 %v778 to i64
  %v789 = trunc i64 %v708 to i32
  %v790 = add i32 %v777, 3
  %v791 = shufflevector <8 x i16> %p4, <8 x i16> %p4, <8 x i32> <i32 0, i32 8, i32 1, i32 9, i32 2, i32 10, i32 3, i32 11>
  %v792 = zext i32 %v775 to i64
  %v793 = insertelement <2 x i64> poison, i64 %v792, i32 0
  %v794 = shufflevector <2 x i64> %v793, <2 x i64> poison, <2 x i32> zeroinitializer
  %v795 = add <2 x i64> %v794, <i64 -9223372036854775808, i64 65536>
  %v796 = lshr <2 x i64> %v795, splat (i64 2)
  %v797 = lshr <2 x i64> %v795, splat (i64 2)
  %v798 = add nsw <2 x i64> %v796, %v797
  %v799 = sub nsw <2 x i64> %v796, %v797
  %v800 = and <16 x i16> %v787, %v786
  %v801 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 9), align 8
  %v802 = sext i64 %v792 to i128
  %v803 = icmp sgt i128 %v802, -9223372036854775808
  %v804 = select i1 %v803, i128 %v802, i128 %v802
  %v805 = and i64 %v792, 7
  %v806 = getelementptr inbounds i8, ptr @g1, i64 %v805
  %v807 = load i8, ptr %v806, align 1
  %v808 = and i64 %v792, %v801
  %v809 = and i64 %v808, 7
  %v810 = getelementptr inbounds i8, ptr @g1, i64 %v809
  store i8 %v781, ptr %v810, align 1
  %v811 = or i64 %v808, 1
  %v812 = udiv i64 %v708, %v811
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v782, i64 69, i1 false)
  %v813 = lshr i64 %v808, 2
  %v814 = lshr i64 %v792, 2
  %v815 = add nuw i64 %v813, %v814
  %v816 = sub nsw i64 %v813, %v814
  %v817 = zext i8 %v711 to i32
  call void @llvm.memset.p0.i64(ptr @g1, i8 -1, i64 4, i1 false)
  %v818 = sext i8 1 to i32
  %v819 = and i64 %v816, 15
  %v820 = getelementptr inbounds i64, ptr @g0, i64 %v819
  %v821 = load i64, ptr %v820, align 8
  %v822 = and i64 %v816, 15
  %v823 = getelementptr inbounds i64, ptr @g0, i64 %v822
  store i64 %v815, ptr %v823, align 8
  store i64 %v821, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 2), align 8
  %v824 = icmp sge i32 %v817, %v817
  %v825 = trunc i64 %v821 to i16
  %v826 = insertelement <4 x i16> poison, i16 %v825, i32 0
  %v827 = shufflevector <4 x i16> %v826, <4 x i16> poison, <4 x i32> zeroinitializer
  %v828 = add <4 x i16> %v827, zeroinitializer
  %v829 = xor <4 x i16> %v828, %v828
  %v830 = call { i8, i1 } @llvm.usub.with.overflow.i8(i8 %v807, i8 %v807)
  %v831 = extractvalue { i8, i1 } %v830, 0
  %v832 = extractvalue { i8, i1 } %v830, 1
  %v833 = mul <8 x i16> <i16 -1, i16 3, i16 3125, i16 3, i16 512, i16 32767, i16 2048, i16 -1>, %p4
  %v834 = add i64 %v816, %v821
  %v835 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %v789, i32 %v817)
  %v836 = extractvalue { i32, i1 } %v835, 0
  %v837 = extractvalue { i32, i1 } %v835, 1
  %v838 = mul i1 %v832, %v824
  %v839 = zext i1 %v838 to i32
  %v840 = insertelement <8 x i32> poison, i32 %v839, i32 0
  %v841 = shufflevector <8 x i32> %v840, <8 x i32> poison, <8 x i32> zeroinitializer
  %v842 = add <8 x i32> %v841, <i32 2147483647, i32 -2147483648, i32 3, i32 -1824541305, i32 -2147483648, i32 -2147483648, i32 -2147483648, i32 8192>
  %v843 = shufflevector <8 x i32> %v842, <8 x i32> %v842, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %v844 = sub i64 %v708, %v821
  %v845 = and i64 %v844, 7
  %v846 = getelementptr inbounds i8, ptr @g1, i64 %v845
  store i8 %v782, ptr %v846, align 1
  %v847 = and i64 %v801, 15
  %v848 = getelementptr inbounds i64, ptr @g0, i64 %v847
  store i64 %v801, ptr %v848, align 8
  br label %b849

b849:                                             ; preds = %b861, %b714
  %i851 = phi i16 [ 0, %b714 ], [ %v879, %b861 ]
  %c852 = phi i32 [ 2147483647, %b714 ], [ %v790, %b861 ]
  %c853 = phi i64 [ %v821, %b714 ], [ %v859, %b861 ]
  %c854 = phi i128 [ %v804, %b714 ], [ %v802, %b861 ]
  %c855 = phi i128 [ 3, %b714 ], [ %v804, %b861 ]
  %v856 = and i64 %c853, 15
  %v857 = getelementptr inbounds i64, ptr @g0, i64 %v856
  %v858 = load i64, ptr %v857, align 8
  %v859 = and i64 %v858, %v844
  br label %b860

b860:                                             ; preds = %b860, %b849
  %i862 = phi i8 [ 0, %b849 ], [ %v876, %b860 ]
  %c863 = phi <16 x i16> [ %v787, %b849 ], [ %v786, %b860 ]
  %v864 = trunc i64 %v808 to i8
  %v865 = insertelement <8 x i8> poison, i8 %v864, i32 0
  %v866 = shufflevector <8 x i8> %v865, <8 x i8> poison, <8 x i32> zeroinitializer
  %v867 = add <8 x i8> %v866, <i8 -128, i8 -128, i8 87, i8 -1, i8 -126, i8 -128, i8 109, i8 -128>
  %v868 = and <8 x i8> %v867, splat (i8 7)
  %v869 = ashr <8 x i8> %v867, %v868
  %v870 = and i64 %v801, %v858
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g1, i64 2, i1 false)
  %v871 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 7), align 8
  %v872 = xor i1 %v838, %v837
  %v873 = call i64 @llvm.ctlz.i64(i64 %v870, i1 false)
  %v874 = and i64 %v870, 15
  %v875 = getelementptr inbounds i64, ptr @g0, i64 %v874
  store i64 %v834, ptr %v875, align 8
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v831, i64 8, i1 false)
  %v876 = add i8 %i862, 2
  %v877 = icmp ult i8 %v876, 18
  br i1 %v877, label %b860, label %b861

b861:                                             ; preds = %b860
  %v878 = phi i64 [ 9223372036854775807, %b860 ]
  %v879 = add i16 %i851, 3
  %v880 = icmp ult i16 %v879, 60
  br i1 %v880, label %b849, label %b850

b850:                                             ; preds = %b861
  %v881 = phi i64 [ %v878, %b861 ]
  %v882 = phi i64 [ %v878, %b861 ]
  %v883 = phi i16 [ %v783, %b861 ]
  ret i128 %v804
}

define <4 x i32> @f5(i32 %p0) {
entry:
  %v884 = sext i32 %p0 to i128
  %v885 = trunc i32 %p0 to i16
  %v886 = insertelement <16 x i16> poison, i16 %v885, i32 0
  %v887 = shufflevector <16 x i16> %v886, <16 x i16> poison, <16 x i32> zeroinitializer
  %v888 = add <16 x i16> %v887, <i16 32767, i16 -1, i16 -32768, i16 -1, i16 32767, i16 28935, i16 3, i16 -32768, i16 6369, i16 -32768, i16 19517, i16 256, i16 -1, i16 0, i16 0, i16 512>
  %v889 = call i32 @f0(i128 %v884, i32 %p0, <16 x i16> %v888, i32 %p0)
  %v890 = trunc i32 %p0 to i1
  %v891 = and i1 %v890, %v890
  %v892 = and i32 %v889, 15
  switch i32 %v892, label %b894 [
    i32 11, label %b895
    i32 3, label %b896
    i32 1, label %b895
    i32 14, label %b896
    i32 6, label %b895
    i32 4, label %b896
  ]

b895:                                             ; preds = %entry, %entry, %entry
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g0, i64 8, i1 false)
  %v897 = sext i1 %v890 to i64
  %v898 = insertelement <2 x i64> poison, i64 %v897, i32 0
  %v899 = shufflevector <2 x i64> %v898, <2 x i64> poison, <2 x i32> zeroinitializer
  %v900 = add <2 x i64> %v899, <i64 -9223372036854775808, i64 2>
  %v901 = sub <2 x i64> %v900, %v900
  br label %b893

b896:                                             ; preds = %entry, %entry, %entry
  %v902 = sext i32 %v889 to i64
  store i64 %v902, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 6), align 8
  %v903 = and i16 %v885, 15
  %v904 = ashr i16 %v885, %v903
  br label %b893

b894:                                             ; preds = %entry
  %v905 = zext i1 %v891 to i64
  %v906 = mul i64 %v905, %v905
  %v907 = call i32 @f0(i128 %v884, i32 %p0, <16 x i16> %v888, i32 %v889)
  %v908 = insertelement <2 x i64> poison, i64 %v906, i32 0
  %v909 = shufflevector <2 x i64> %v908, <2 x i64> poison, <2 x i32> zeroinitializer
  %v910 = add <2 x i64> %v909, zeroinitializer
  %v911 = add <2 x i64> %v910, %v910
  br label %b893

b893:                                             ; preds = %b894, %b896, %b895
  %v912 = phi i64 [ %v897, %b895 ], [ %v902, %b896 ], [ %v905, %b894 ]
  %v913 = call i32 @f0(i128 %v884, i32 %p0, <16 x i16> %v888, i32 %v889)
  %v914 = and i64 %v912, 15
  %v915 = getelementptr inbounds i64, ptr @g0, i64 %v914
  store i64 %v912, ptr %v915, align 8
  %v916 = trunc i128 %v884 to i16
  %v917 = insertelement <8 x i16> poison, i16 %v916, i32 0
  %v918 = shufflevector <8 x i16> %v917, <8 x i16> poison, <8 x i32> zeroinitializer
  %v919 = add <8 x i16> %v918, zeroinitializer
  %v920 = insertelement <8 x i16> %v919, i16 %v916, i32 4
  %v921 = shufflevector <16 x i16> %v888, <16 x i16> %v888, <16 x i32> <i32 11, i32 6, i32 29, i32 27, i32 21, i32 19, i32 0, i32 20, i32 18, i32 31, i32 30, i32 4, i32 27, i32 25, i32 15, i32 16>
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g0, i64 2, i1 false)
  %v922 = shufflevector <2 x i64> <i64 9223372036854775807, i64 128>, <2 x i64> zeroinitializer, <2 x i32> <i32 0, i32 1>
  %v923 = mul i64 %v912, 0
  %v924 = trunc i32 %v913 to i1
  %v925 = add i32 %v889, %v913
  %v926 = mul i32 %v925, %p0
  %v927 = and i16 %v916, 15
  %v928 = shl i16 %v916, %v927
  %v929 = icmp sle i128 %v884, %v884
  %v930 = select i1 %v929, i128 %v884, i128 2
  %v931 = add i64 %v923, %v923
  %v932 = mul i64 %v931, %v931
  %v933 = lshr i32 -163897872, 2
  %v934 = lshr i32 %v925, 2
  %v935 = add nsw i32 %v933, %v934
  %v936 = sub nsw i32 %v933, %v934
  %v937 = xor i32 %v936, %v925
  %v938 = trunc i16 %v916 to i8
  %v939 = insertelement <16 x i8> poison, i8 %v938, i32 0
  %v940 = shufflevector <16 x i8> %v939, <16 x i8> poison, <16 x i32> zeroinitializer
  %v941 = add <16 x i8> %v940, <i8 -128, i8 3, i8 -1, i8 1, i8 28, i8 3, i8 -128, i8 -120, i8 3, i8 3, i8 64, i8 -1, i8 0, i8 3, i8 -1, i8 127>
  %v942 = mul <16 x i8> %v941, %v941
  %v943 = insertelement <3 x i32> poison, i32 %p0, i32 0
  %v944 = shufflevector <3 x i32> %v943, <3 x i32> poison, <3 x i32> zeroinitializer
  %v945 = add <3 x i32> %v944, zeroinitializer
  %v946 = sub <3 x i32> %v945, %v945
  %v947 = and i64 %v932, 7
  %v948 = getelementptr inbounds i8, ptr @g1, i64 %v947
  store i8 4, ptr %v948, align 1
  %v949 = add i32 %v935, %v913
  %v950 = and i64 %v923, 7
  %v951 = getelementptr inbounds i8, ptr @g1, i64 %v950
  store i8 %v938, ptr %v951, align 1
  br i1 %v929, label %b952, label %b954

b952:                                             ; preds = %b893
  %v955 = add i64 %v932, %v932
  %v956 = and i64 -9223372036854775808, 7
  %v957 = getelementptr inbounds i8, ptr @g1, i64 %v956
  store i8 %v938, ptr %v957, align 1
  %v958 = and i64 %v955, 63
  %v959 = shl i64 9223372036854775807, %v958
  %v960 = call i64 @llvm.bswap.i64(i64 -1)
  %v961 = add i32 %v935, %v937
  br label %b954

b954:                                             ; preds = %b952, %b893
  %v962 = phi i64 [ %v923, %b893 ], [ %v960, %b952 ]
  %v963 = icmp ne i32 %v949, %v949
  %v964 = select i1 %v963, i32 %v937, i32 %v949
  %v965 = mul i64 %v923, %v962
  %v966 = sub <16 x i8> %v941, %v941
  %v967 = trunc i128 %v930 to i1
  %v968 = icmp slt i64 %v932, %v931
  %v969 = select i1 %v968, i32 %v964, i32 65536
  %v970 = icmp ult i32 %p0, %v937
  %v971 = select i1 %v970, i32 %v969, i32 %v969
  %v972 = add i16 %v885, %v928
  br i1 %v970, label %b973, label %b974

b973:                                             ; preds = %b954
  %v976 = insertelement <8 x i32> poison, i32 %v936, i32 0
  %v977 = shufflevector <8 x i32> %v976, <8 x i32> poison, <8 x i32> zeroinitializer
  %v978 = add <8 x i32> %v977, <i32 -1070729796, i32 3, i32 787543747, i32 0, i32 -2147483648, i32 1034628994, i32 -1, i32 8192>
  %v979 = and <8 x i32> <i32 2147483647, i32 -1, i32 -2147483648, i32 1048576, i32 -1, i32 -1, i32 2147483647, i32 2147483647>, splat (i32 31)
  %v980 = ashr <8 x i32> %v978, %v979
  br i1 %v968, label %b981, label %b983

b981:                                             ; preds = %b973
  %v984 = icmp slt i64 %v965, %v962
  br label %b983

b983:                                             ; preds = %b981, %b973
  %v985 = phi i1 [ %v970, %b973 ], [ %v984, %b981 ]
  br label %b975

b974:                                             ; preds = %b954
  %v986 = icmp ne i64 %v923, %v932
  %v987 = select i1 %v986, i32 %v949, i32 %v936
  br label %b975

b975:                                             ; preds = %b974, %b983
  %v988 = phi <8 x i32> [ %v980, %b983 ], [ <i32 2147483647, i32 67108864, i32 0, i32 -972429300, i32 3, i32 -1, i32 -2147483648, i32 -1>, %b974 ]
  %v989 = phi <8 x i32> [ %v980, %b983 ], [ <i32 3, i32 -1248097121, i32 -1, i32 -1718131810, i32 -1, i32 -2147483648, i32 2048, i32 1908572562>, %b974 ]
  %v990 = sext i1 %v970 to i32
  %v991 = insertelement <4 x i32> poison, i32 %v990, i32 0
  %v992 = shufflevector <4 x i32> %v991, <4 x i32> poison, <4 x i32> zeroinitializer
  %v993 = add <4 x i32> %v992, <i32 1236698062, i32 -1, i32 3, i32 16777216>
  ret <4 x i32> %v993
}

define i32 @main() {
entry:
  %v994 = call i32 @f0(i128 -9223372036854775808, i32 -2147483648, <16 x i16> <i16 -32768, i16 16384, i16 32767, i16 2, i16 32767, i16 -15948, i16 2, i16 32767, i16 -1, i16 -1, i16 -10029, i16 -32768, i16 -1, i16 -32768, i16 -32768, i16 3>, i32 2147483647)
  %v995 = zext i32 %v994 to i64
  %v996 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v997 = mul i64 %v996, 6364136223846793005
  %v998 = xor i64 %v997, %v995
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v998)
  %v999 = call i32 @f0(i128 2, i32 -1477958764, <16 x i16> zeroinitializer, i32 0)
  %v1000 = zext i32 %v999 to i64
  %v1001 = call i64 @llvm.fshl.i64(i64 %v998, i64 %v998, i64 7)
  %v1002 = mul i64 %v1001, 6364136223846793005
  %v1003 = xor i64 %v1002, %v1000
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1003)
  %v1004 = call i32 @f1(i128 -9223372036854775808, i16 -19774, i32 256, i8 -1)
  %v1005 = zext i32 %v1004 to i64
  %v1006 = call i64 @llvm.fshl.i64(i64 %v1003, i64 %v1003, i64 7)
  %v1007 = mul i64 %v1006, 6364136223846793005
  %v1008 = xor i64 %v1007, %v1005
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1008)
  %v1009 = call i64 @f2(i32 -2147483648, <32 x i8> zeroinitializer, <2 x i32> <i32 33554432, i32 2>, i32 2147483647, <4 x i32> <i32 536870912, i32 -2147483648, i32 -1, i32 -2147483648>, i32 8388608, i32 -165230609)
  %v1010 = call i64 @llvm.fshl.i64(i64 %v1008, i64 %v1008, i64 7)
  %v1011 = mul i64 %v1010, 6364136223846793005
  %v1012 = xor i64 %v1011, %v1009
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1012)
  %v1013 = call i16 @f3()
  %v1014 = zext i16 %v1013 to i64
  %v1015 = call i64 @llvm.fshl.i64(i64 %v1012, i64 %v1012, i64 7)
  %v1016 = mul i64 %v1015, 6364136223846793005
  %v1017 = xor i64 %v1016, %v1014
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1017)
  %v1018 = call i128 @f4(<4 x i64> <i64 33554432, i64 -1645212071489717288, i64 9223372036854775807, i64 -1>, i32 2147483647, <4 x i32> <i32 -2147483648, i32 -1, i32 2107297528, i32 -1050053122>, i1 true, <8 x i16> <i16 2, i16 -566, i16 2, i16 1, i16 2, i16 16102, i16 0, i16 -32768>, i1 false, i1 false)
  %v1019 = lshr i128 %v1018, 64
  %v1020 = trunc i128 %v1019 to i64
  %v1021 = trunc i128 %v1018 to i64
  %v1022 = xor i64 %v1020, %v1021
  %v1023 = call i64 @llvm.fshl.i64(i64 %v1017, i64 %v1017, i64 7)
  %v1024 = mul i64 %v1023, 6364136223846793005
  %v1025 = xor i64 %v1024, %v1022
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1025)
  %v1026 = call <4 x i32> @f5(i32 2147483647)
  %v1027 = extractelement <4 x i32> %v1026, i32 0
  %v1028 = zext i32 %v1027 to i64
  %v1029 = call i64 @llvm.fshl.i64(i64 %v1025, i64 %v1025, i64 7)
  %v1030 = mul i64 %v1029, 6364136223846793005
  %v1031 = xor i64 %v1030, %v1028
  %v1032 = extractelement <4 x i32> %v1026, i32 1
  %v1033 = zext i32 %v1032 to i64
  %v1034 = call i64 @llvm.fshl.i64(i64 %v1031, i64 %v1031, i64 7)
  %v1035 = mul i64 %v1034, 6364136223846793005
  %v1036 = xor i64 %v1035, %v1033
  %v1037 = extractelement <4 x i32> %v1026, i32 2
  %v1038 = zext i32 %v1037 to i64
  %v1039 = call i64 @llvm.fshl.i64(i64 %v1036, i64 %v1036, i64 7)
  %v1040 = mul i64 %v1039, 6364136223846793005
  %v1041 = xor i64 %v1040, %v1038
  %v1042 = extractelement <4 x i32> %v1026, i32 3
  %v1043 = zext i32 %v1042 to i64
  %v1044 = call i64 @llvm.fshl.i64(i64 %v1041, i64 %v1041, i64 7)
  %v1045 = mul i64 %v1044, 6364136223846793005
  %v1046 = xor i64 %v1045, %v1043
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1046)
  %v1047 = load i64, ptr @g0, align 8
  %v1048 = call i64 @llvm.fshl.i64(i64 %v1046, i64 %v1046, i64 7)
  %v1049 = mul i64 %v1048, 6364136223846793005
  %v1050 = xor i64 %v1049, %v1047
  %v1051 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 1), align 8
  %v1052 = call i64 @llvm.fshl.i64(i64 %v1050, i64 %v1050, i64 7)
  %v1053 = mul i64 %v1052, 6364136223846793005
  %v1054 = xor i64 %v1053, %v1051
  %v1055 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 2), align 8
  %v1056 = call i64 @llvm.fshl.i64(i64 %v1054, i64 %v1054, i64 7)
  %v1057 = mul i64 %v1056, 6364136223846793005
  %v1058 = xor i64 %v1057, %v1055
  %v1059 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 3), align 8
  %v1060 = call i64 @llvm.fshl.i64(i64 %v1058, i64 %v1058, i64 7)
  %v1061 = mul i64 %v1060, 6364136223846793005
  %v1062 = xor i64 %v1061, %v1059
  %v1063 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 4), align 8
  %v1064 = call i64 @llvm.fshl.i64(i64 %v1062, i64 %v1062, i64 7)
  %v1065 = mul i64 %v1064, 6364136223846793005
  %v1066 = xor i64 %v1065, %v1063
  %v1067 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 5), align 8
  %v1068 = call i64 @llvm.fshl.i64(i64 %v1066, i64 %v1066, i64 7)
  %v1069 = mul i64 %v1068, 6364136223846793005
  %v1070 = xor i64 %v1069, %v1067
  %v1071 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 6), align 8
  %v1072 = call i64 @llvm.fshl.i64(i64 %v1070, i64 %v1070, i64 7)
  %v1073 = mul i64 %v1072, 6364136223846793005
  %v1074 = xor i64 %v1073, %v1071
  %v1075 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 7), align 8
  %v1076 = call i64 @llvm.fshl.i64(i64 %v1074, i64 %v1074, i64 7)
  %v1077 = mul i64 %v1076, 6364136223846793005
  %v1078 = xor i64 %v1077, %v1075
  %v1079 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 8), align 8
  %v1080 = call i64 @llvm.fshl.i64(i64 %v1078, i64 %v1078, i64 7)
  %v1081 = mul i64 %v1080, 6364136223846793005
  %v1082 = xor i64 %v1081, %v1079
  %v1083 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 9), align 8
  %v1084 = call i64 @llvm.fshl.i64(i64 %v1082, i64 %v1082, i64 7)
  %v1085 = mul i64 %v1084, 6364136223846793005
  %v1086 = xor i64 %v1085, %v1083
  %v1087 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 10), align 8
  %v1088 = call i64 @llvm.fshl.i64(i64 %v1086, i64 %v1086, i64 7)
  %v1089 = mul i64 %v1088, 6364136223846793005
  %v1090 = xor i64 %v1089, %v1087
  %v1091 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 11), align 8
  %v1092 = call i64 @llvm.fshl.i64(i64 %v1090, i64 %v1090, i64 7)
  %v1093 = mul i64 %v1092, 6364136223846793005
  %v1094 = xor i64 %v1093, %v1091
  %v1095 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 12), align 8
  %v1096 = call i64 @llvm.fshl.i64(i64 %v1094, i64 %v1094, i64 7)
  %v1097 = mul i64 %v1096, 6364136223846793005
  %v1098 = xor i64 %v1097, %v1095
  %v1099 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 13), align 8
  %v1100 = call i64 @llvm.fshl.i64(i64 %v1098, i64 %v1098, i64 7)
  %v1101 = mul i64 %v1100, 6364136223846793005
  %v1102 = xor i64 %v1101, %v1099
  %v1103 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 14), align 8
  %v1104 = call i64 @llvm.fshl.i64(i64 %v1102, i64 %v1102, i64 7)
  %v1105 = mul i64 %v1104, 6364136223846793005
  %v1106 = xor i64 %v1105, %v1103
  %v1107 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g0, i64 0, i64 15), align 8
  %v1108 = call i64 @llvm.fshl.i64(i64 %v1106, i64 %v1106, i64 7)
  %v1109 = mul i64 %v1108, 6364136223846793005
  %v1110 = xor i64 %v1109, %v1107
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1110)
  %v1111 = load i8, ptr @g1, align 1
  %v1112 = zext i8 %v1111 to i64
  %v1113 = call i64 @llvm.fshl.i64(i64 %v1110, i64 %v1110, i64 7)
  %v1114 = mul i64 %v1113, 6364136223846793005
  %v1115 = xor i64 %v1114, %v1112
  %v1116 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 1), align 1
  %v1117 = zext i8 %v1116 to i64
  %v1118 = call i64 @llvm.fshl.i64(i64 %v1115, i64 %v1115, i64 7)
  %v1119 = mul i64 %v1118, 6364136223846793005
  %v1120 = xor i64 %v1119, %v1117
  %v1121 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 2), align 1
  %v1122 = zext i8 %v1121 to i64
  %v1123 = call i64 @llvm.fshl.i64(i64 %v1120, i64 %v1120, i64 7)
  %v1124 = mul i64 %v1123, 6364136223846793005
  %v1125 = xor i64 %v1124, %v1122
  %v1126 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 3), align 1
  %v1127 = zext i8 %v1126 to i64
  %v1128 = call i64 @llvm.fshl.i64(i64 %v1125, i64 %v1125, i64 7)
  %v1129 = mul i64 %v1128, 6364136223846793005
  %v1130 = xor i64 %v1129, %v1127
  %v1131 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 4), align 1
  %v1132 = zext i8 %v1131 to i64
  %v1133 = call i64 @llvm.fshl.i64(i64 %v1130, i64 %v1130, i64 7)
  %v1134 = mul i64 %v1133, 6364136223846793005
  %v1135 = xor i64 %v1134, %v1132
  %v1136 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 5), align 1
  %v1137 = zext i8 %v1136 to i64
  %v1138 = call i64 @llvm.fshl.i64(i64 %v1135, i64 %v1135, i64 7)
  %v1139 = mul i64 %v1138, 6364136223846793005
  %v1140 = xor i64 %v1139, %v1137
  %v1141 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 6), align 1
  %v1142 = zext i8 %v1141 to i64
  %v1143 = call i64 @llvm.fshl.i64(i64 %v1140, i64 %v1140, i64 7)
  %v1144 = mul i64 %v1143, 6364136223846793005
  %v1145 = xor i64 %v1144, %v1142
  %v1146 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g1, i64 0, i64 7), align 1
  %v1147 = zext i8 %v1146 to i64
  %v1148 = call i64 @llvm.fshl.i64(i64 %v1145, i64 %v1145, i64 7)
  %v1149 = mul i64 %v1148, 6364136223846793005
  %v1150 = xor i64 %v1149, %v1147
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1150)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <16 x i16> @llvm.umax.v16i16(<16 x i16>, <16 x i16>) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i16> @llvm.abs.v8i16(<8 x i16>, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i16> @llvm.ctpop.v8i16(<8 x i16>) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i32> @llvm.ctlz.v8i32(<8 x i32>, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i32> @llvm.umin.v8i32(<8 x i32>, <8 x i32>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.umin.i1(i1, i1) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.fshr.i128(i128, i128, i128) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bitreverse.i16(i16) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctpop.i16(i16) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshr.i32(i32, i32, i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v3i32(<3 x i32>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshr.i64(i64, i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smin.i64(i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.vector.reduce.xor.v2i64(<2 x i64>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.bitreverse.i8(i8) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.umin.i8(i8, i8) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.smax.v16i8(<16 x i8>) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.usub.with.overflow.i8(i8, i8) #1

; uselistorder directives
uselistorder ptr @printf, { 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.ctpop.i16, { 1, 0 }
uselistorder ptr @llvm.bitreverse.i32, { 1, 0 }
uselistorder ptr @llvm.fshr.i32, { 2, 1, 0 }
uselistorder ptr @llvm.ctlz.i64, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.bitreverse.i8, { 1, 0 }
uselistorder ptr @llvm.memcpy.p0.p0.i64, { 2, 1, 0 }
uselistorder ptr @llvm.memset.p0.i64, { 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.sadd.with.overflow.i32, { 1, 0 }

attributes #0 = { noinline }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
