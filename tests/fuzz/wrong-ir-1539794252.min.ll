; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-11/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-11/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [8 x i32] [i32 -1, i32 2147483647, i32 2048, i32 3, i32 524288, i32 2147483647, i32 2147483647, i32 3]
@g1 = global [4 x i8] c"\04\08\02\02"
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: noinline
define <3 x i32> @f0(i8 %p0, i64 %p1, <2 x i64> %p2, i128 %p3) #0 {
entry:
  %v3 = trunc i64 %p1 to i32
  %v4 = insertelement <3 x i32> poison, i32 %v3, i32 0
  %v5 = shufflevector <3 x i32> %v4, <3 x i32> poison, <3 x i32> zeroinitializer
  %v6 = add <3 x i32> %v5, zeroinitializer
  %v7 = trunc i64 %p1 to i16
  %v8 = insertelement <4 x i16> poison, i16 %v7, i32 0
  %v9 = shufflevector <4 x i16> %v8, <4 x i16> poison, <4 x i32> zeroinitializer
  %v10 = add <4 x i16> %v9, zeroinitializer
  br label %b1

b1:                                               ; preds = %b1, %entry
  %i11 = phi i32 [ 0, %entry ], [ %v29, %b1 ]
  %c12 = phi <3 x i32> [ %v6, %entry ], [ %c12, %b1 ]
  %c13 = phi i64 [ %p1, %entry ], [ %c15, %b1 ]
  %c14 = phi <4 x i16> [ %v10, %entry ], [ %v10, %b1 ]
  %c15 = phi i64 [ %p1, %entry ], [ %c13, %b1 ]
  %v16 = trunc i32 %v3 to i8
  %v17 = insertelement <16 x i8> poison, i8 %v16, i32 0
  %v18 = shufflevector <16 x i8> %v17, <16 x i8> poison, <16 x i32> zeroinitializer
  %v19 = add <16 x i8> %v18, <i8 -128, i8 -1, i8 3, i8 -1, i8 16, i8 64, i8 -1, i8 1, i8 -16, i8 -119, i8 3, i8 1, i8 127, i8 -128, i8 3, i8 -20>
  %v20 = call <16 x i8> @llvm.abs.v16i8(<16 x i8> %v19, i1 false)
  %v21 = and i64 %c13, 3
  %v22 = getelementptr inbounds i8, ptr @g1, i64 %v21
  %v23 = load i8, ptr %v22, align 1
  %v24 = sext i16 %v7 to i32
  %v25 = insertelement <4 x i32> poison, i32 %v24, i32 0
  %v26 = shufflevector <4 x i32> %v25, <4 x i32> poison, <4 x i32> zeroinitializer
  %v27 = add <4 x i32> %v26, <i32 -2147483648, i32 -1, i32 4096, i32 -2147483648>
  %v28 = shufflevector <4 x i32> %v27, <4 x i32> %v27, <4 x i32> <i32 3, i32 2, i32 1, i32 0>
  %v29 = add i32 %i11, 3
  %v30 = icmp ne i32 %v29, 30
  br i1 %v30, label %b1, label %b2

b2:                                               ; preds = %b1
  %v31 = phi <4 x i16> [ %c14, %b1 ]
  %v32 = phi <16 x i8> [ %v20, %b1 ]
  %v33 = phi <4 x i16> [ %c14, %b1 ]
  %v34 = add i64 %p1, %p1
  %v35 = trunc i64 %v34 to i1
  %v36 = sub i1 false, %v35
  %v37 = and i64 %p1, 7
  %v38 = getelementptr inbounds i32, ptr @g0, i64 %v37
  %v39 = sext i1 %v36 to i32
  store i32 %v39, ptr %v38, align 4
  %v40 = mul i32 0, %v39
  %v41 = trunc i128 %p3 to i32
  %v42 = insertelement <3 x i32> poison, i32 %v41, i32 0
  %v43 = shufflevector <3 x i32> %v42, <3 x i32> poison, <3 x i32> zeroinitializer
  %v44 = add <3 x i32> %v43, <i32 -2147483648, i32 -1, i32 1>
  ret <3 x i32> %v44
}

define i32 @f1(i32 %p0, <8 x i32> %p1, i64 %p2, i128 %p3) {
entry:
  %v45 = trunc i128 %p3 to i16
  %v46 = insertelement <8 x i16> poison, i16 %v45, i32 0
  %v47 = shufflevector <8 x i16> %v46, <8 x i16> poison, <8 x i32> zeroinitializer
  %v48 = add <8 x i16> %v47, <i16 -13910, i16 -23746, i16 32767, i16 32767, i16 -1, i16 0, i16 3, i16 512>
  %v49 = call i16 @llvm.vector.reduce.mul.v8i16(<8 x i16> %v48)
  %v52 = insertelement <16 x i16> poison, i16 %v45, i32 0
  %v53 = shufflevector <16 x i16> %v52, <16 x i16> poison, <16 x i32> zeroinitializer
  %v54 = add <16 x i16> %v53, <i16 -4566, i16 -1, i16 32767, i16 -32768, i16 -1, i16 16384, i16 -6095, i16 -1, i16 10799, i16 3, i16 -32768, i16 32767, i16 3, i16 32767, i16 30627, i16 32767>
  br label %b50

b50:                                              ; preds = %b74, %entry
  %i55 = phi i32 [ 0, %entry ], [ %v83, %b74 ]
  %c56 = phi i16 [ %v45, %entry ], [ %c56, %b74 ]
  %c57 = phi <16 x i16> [ %v54, %entry ], [ %v54, %b74 ]
  %v58 = insertelement <4 x i16> poison, i16 %v45, i32 0
  %v59 = shufflevector <4 x i16> %v58, <4 x i16> poison, <4 x i32> zeroinitializer
  %v60 = add <4 x i16> %v59, <i16 32767, i16 -18865, i16 22401, i16 32767>
  %v61 = lshr <4 x i16> %v60, splat (i16 2)
  %v62 = lshr <4 x i16> %v60, splat (i16 2)
  %v63 = add nsw <4 x i16> %v61, %v62
  %v64 = sub nsw <4 x i16> %v61, %v62
  %v65 = call i16 @llvm.vector.reduce.smax.v8i16(<8 x i16> %v48)
  %v66 = and i64 %p2, 7
  %v67 = getelementptr inbounds i32, ptr @g0, i64 %v66
  store i32 %p0, ptr %v67, align 4
  %v68 = and i64 %p2, 7
  %v69 = getelementptr inbounds i32, ptr @g0, i64 %v68
  %v70 = load i32, ptr %v69, align 4
  %v71 = trunc i64 %p2 to i1
  br i1 %v71, label %b72, label %b73

b72:                                              ; preds = %b50
  %v75 = mul i1 %v71, %v71
  %v76 = icmp ugt i32 %p0, %i55
  %v77 = sub i32 %i55, %i55
  %v78 = trunc i128 %p3 to i8
  %v79 = sext i8 %v78 to i64
  br label %b74

b73:                                              ; preds = %b50
  %v80 = xor <2 x i64> <i64 1, i64 17592186044416>, <i64 -9223372036854775808, i64 -1223664970425469002>
  br label %b74

b74:                                              ; preds = %b73, %b72
  %v81 = phi i1 [ %v75, %b72 ], [ %v71, %b73 ]
  %v82 = phi i1 [ %v76, %b72 ], [ %v71, %b73 ]
  %v83 = add i32 %i55, 1
  %v84 = icmp ne i32 %v83, 38
  br i1 %v84, label %b50, label %b51

b51:                                              ; preds = %b74
  %v85 = phi i1 [ %v82, %b74 ]
  %v86 = and i64 %p2, 3
  %v87 = getelementptr inbounds i8, ptr @g1, i64 %v86
  store i8 -1, ptr %v87, align 1
  %v88 = and i64 %p2, 3
  %v89 = getelementptr inbounds i8, ptr @g1, i64 %v88
  %v90 = sext i1 %v85 to i8
  store i8 %v90, ptr %v89, align 1
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g0, i64 4, i1 false)
  %v91 = sext i32 %p0 to i64
  %v92 = insertelement <2 x i64> poison, i64 %v91, i32 0
  %v93 = shufflevector <2 x i64> %v92, <2 x i64> poison, <2 x i32> zeroinitializer
  %v94 = add <2 x i64> %v93, <i64 -9223372036854775808, i64 3>
  %v95 = call <3 x i32> @f0(i8 %v90, i64 %p2, <2 x i64> %v94, i128 %p3)
  %v96 = trunc i64 %p2 to i16
  %v97 = insertelement <4 x i16> poison, i16 %v96, i32 0
  %v98 = shufflevector <4 x i16> %v97, <4 x i16> poison, <4 x i32> zeroinitializer
  %v99 = add <4 x i16> %v98, <i16 32767, i16 7751, i16 11598, i16 -32768>
  %v100 = call <4 x i16> @llvm.bitreverse.v4i16(<4 x i16> %v99)
  %v101 = or i32 %p0, %p0
  %v102 = mul <4 x i16> <i16 0, i16 9568, i16 -32768, i16 2129>, <i16 -1, i16 32767, i16 -32768, i16 14457>
  %v103 = trunc i32 %p0 to i8
  %v104 = insertelement <16 x i8> poison, i8 %v103, i32 0
  %v105 = shufflevector <16 x i8> %v104, <16 x i8> poison, <16 x i32> zeroinitializer
  %v106 = add <16 x i8> %v105, <i8 1, i8 -128, i8 2, i8 -128, i8 -1, i8 3, i8 -128, i8 -71, i8 1, i8 127, i8 1, i8 0, i8 -128, i8 -1, i8 -128, i8 127>
  %v107 = sub <16 x i8> %v106, %v106
  %v108 = and i64 %v91, 7
  %v109 = getelementptr inbounds i32, ptr @g0, i64 %v108
  store i32 1024, ptr %v109, align 4
  %v110 = icmp ule i32 %v101, %p0
  %v111 = call <3 x i32> @f0(i8 %v103, i64 %p2, <2 x i64> %v94, i128 %p3)
  %v112 = call i16 @llvm.abs.i16(i16 %v45, i1 false)
  %v113 = and i64 %v91, 3
  %v114 = getelementptr inbounds i8, ptr @g1, i64 %v113
  %v115 = load i8, ptr %v114, align 1
  %v116 = and i64 %v91, 7
  %v117 = getelementptr inbounds i32, ptr @g0, i64 %v116
  %v118 = load i32, ptr %v117, align 4
  %v119 = and i64 %v91, 7
  %v120 = getelementptr inbounds i32, ptr @g0, i64 %v119
  store i32 %p0, ptr %v120, align 4
  %v121 = and <4 x i16> %v99, splat (i16 15)
  %v122 = lshr <4 x i16> %v102, %v121
  %v123 = zext i8 %v103 to i32
  %v124 = insertelement <2 x i32> poison, i32 %v123, i32 0
  %v125 = shufflevector <2 x i32> %v124, <2 x i32> poison, <2 x i32> zeroinitializer
  %v126 = add <2 x i32> %v125, <i32 -434970571, i32 1048576>
  %v127 = icmp sge <2 x i32> %v126, %v126
  %v128 = select <2 x i1> %v127, <2 x i32> %v126, <2 x i32> %v126
  %v129 = sub i1 %v85, %v110
  %v130 = and i64 %v91, 7
  %v131 = getelementptr inbounds i32, ptr @g0, i64 %v130
  %v132 = load i32, ptr %v131, align 4
  %v133 = call <2 x i64> @llvm.umax.v2i64(<2 x i64> %v94, <2 x i64> %v94)
  %v134 = call i8 @llvm.vector.reduce.umax.v16i8(<16 x i8> %v106)
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v103, i64 3, i1 false)
  %v135 = call <3 x i32> @f0(i8 %v90, i64 2, <2 x i64> %v133, i128 %p3)
  %v138 = and i16 %v49, 7
  %v139 = or i16 %v138, 1
  %v140 = mul i16 %v139, 3
  br label %b136

b136:                                             ; preds = %b158, %b51
  %i141 = phi i16 [ 0, %b51 ], [ %v174, %b158 ]
  %c142 = phi i64 [ %v91, %b51 ], [ %c142, %b158 ]
  %c143 = phi <2 x i32> [ %v128, %b51 ], [ <i32 2124948855, i32 32768>, %b158 ]
  %c144 = phi i64 [ %v91, %b51 ], [ -6581299058333998627, %b158 ]
  %c145 = phi i32 [ %p0, %b51 ], [ -2147483648, %b158 ]
  %v146 = or i64 %c142, 1
  %v147 = lshr i64 %c144, 1
  %v148 = srem i64 %v147, %v146
  %v149 = and i64 %c144, 3
  %v150 = getelementptr inbounds i8, ptr @g1, i64 %v149
  %v151 = load i8, ptr %v150, align 1
  %v152 = icmp ugt i64 %c144, %p2
  %v153 = and i64 %p2, 7
  %v154 = getelementptr inbounds i32, ptr @g0, i64 %v153
  %v155 = load i32, ptr %v154, align 4
  %v156 = sub <2 x i64> <i64 4096, i64 -4404315986878959138>, %v133
  %v157 = and i16 %v112, 15
  switch i16 %v157, label %b159 [
    i16 9, label %b160
    i16 12, label %b160
    i16 4, label %b160
    i16 13, label %b160
  ]

b160:                                             ; preds = %b136, %b136, %b136, %b136
  store i8 %v151, ptr getelementptr inbounds ([4 x i8], ptr @g1, i64 0, i64 3), align 1
  %v161 = call i64 @llvm.fshl.i64(i64 %c142, i64 %c142, i64 36028797018963968)
  %v162 = xor i32 %v132, %c145
  br label %b158

b159:                                             ; preds = %b136
  %v163 = add i32 %v123, %v132
  %v164 = mul i64 %c142, %c144
  %v165 = and i32 %v155, 1
  %v166 = extractelement <2 x i32> %c143, i32 %v165
  br label %b158

b158:                                             ; preds = %b159, %b160
  %v167 = phi i32 [ %c145, %b160 ], [ %v155, %b159 ]
  %v168 = phi i32 [ %v155, %b160 ], [ %v163, %b159 ]
  %v169 = and i64 %v148, 7
  %v170 = getelementptr inbounds i32, ptr @g0, i64 %v169
  %v171 = load i32, ptr %v170, align 4
  %v172 = and i64 -9223372036854775808, 3
  %v173 = getelementptr inbounds i8, ptr @g1, i64 %v172
  store i8 %v103, ptr %v173, align 1
  %v174 = add i16 %i141, 3
  %v175 = icmp ne i16 %v174, %v140
  br i1 %v175, label %b136, label %b137

b137:                                             ; preds = %b158
  %v176 = phi i32 [ %v167, %b158 ]
  %v177 = shufflevector <8 x i16> zeroinitializer, <8 x i16> %v48, <8 x i32> <i32 0, i32 8, i32 1, i32 9, i32 2, i32 10, i32 3, i32 11>
  %v180 = insertelement <4 x i32> poison, i32 %v118, i32 0
  %v181 = shufflevector <4 x i32> %v180, <4 x i32> poison, <4 x i32> zeroinitializer
  %v182 = add <4 x i32> %v181, zeroinitializer
  %v183 = and i16 -1, 7
  %v184 = or i16 %v183, 1
  %v185 = mul i16 %v184, 2
  br label %b178

b178:                                             ; preds = %b178, %b137
  %i186 = phi i16 [ 0, %b137 ], [ %v200, %b178 ]
  %c187 = phi i8 [ %v134, %b137 ], [ %v115, %b178 ]
  %c188 = phi <4 x i32> [ %v182, %b137 ], [ %v182, %b178 ]
  %c189 = phi i128 [ %p3, %b137 ], [ %c189, %b178 ]
  %c190 = phi i64 [ %p2, %b137 ], [ %v91, %b178 ]
  %v191 = and i64 %p2, 7
  %v192 = getelementptr inbounds i32, ptr @g0, i64 %v191
  %v193 = load i32, ptr %v192, align 4
  %v194 = call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %v118, i32 %v123)
  %v195 = extractvalue { i32, i1 } %v194, 0
  %v196 = extractvalue { i32, i1 } %v194, 1
  %v197 = add i32 %v195, %v132
  %v198 = trunc i64 -1 to i1
  %v199 = call <3 x i32> @llvm.cttz.v3i32(<3 x i32> %v135, i1 false)
  %v200 = add i16 %i186, 2
  %v201 = icmp ult i16 %v200, %v185
  br i1 %v201, label %b178, label %b179

b179:                                             ; preds = %b178
  %v202 = phi i32 [ %v197, %b178 ]
  %v203 = phi <4 x i32> [ %v182, %b178 ]
  ret i32 0
}

; Function Attrs: noinline
define i64 @f2(<4 x i32> %p0) #0 {
entry:
  %v204 = call i64 @llvm.smax.i64(i64 -9223372036854775808, i64 2)
  %v205 = trunc i64 %v204 to i16
  %v206 = or i16 %v205, %v205
  %v207 = add i64 %v204, %v204
  %v208 = sub i64 %v204, %v204
  %v209 = icmp eq <4 x i32> %p0, %p0
  %v210 = trunc i64 %v204 to i32
  %v211 = insertelement <3 x i32> poison, i32 %v210, i32 0
  %v212 = shufflevector <3 x i32> %v211, <3 x i32> poison, <3 x i32> zeroinitializer
  %v213 = add <3 x i32> %v212, zeroinitializer
  %v214 = and <3 x i32> %v213, splat (i32 31)
  %v215 = shl <3 x i32> %v213, %v214
  %v216 = trunc i64 %v208 to i8
  %v217 = insertelement <16 x i8> poison, i8 %v216, i32 0
  %v218 = shufflevector <16 x i8> %v217, <16 x i8> poison, <16 x i32> zeroinitializer
  %v219 = add <16 x i8> %v218, <i8 3, i8 -128, i8 -1, i8 -128, i8 -128, i8 -128, i8 -1, i8 -100, i8 2, i8 127, i8 99, i8 127, i8 -128, i8 -128, i8 0, i8 -128>
  %v220 = add <16 x i8> %v219, %v219
  %v221 = trunc i64 %v208 to i8
  %v222 = insertelement <32 x i8> poison, i8 %v221, i32 0
  %v223 = shufflevector <32 x i8> %v222, <32 x i8> poison, <32 x i32> zeroinitializer
  %v224 = add <32 x i8> %v223, <i8 0, i8 -1, i8 2, i8 -1, i8 -128, i8 127, i8 -7, i8 127, i8 3, i8 45, i8 127, i8 127, i8 38, i8 -1, i8 -128, i8 127, i8 127, i8 -128, i8 -128, i8 -128, i8 -1, i8 -128, i8 -1, i8 0, i8 2, i8 127, i8 2, i8 -1, i8 127, i8 2, i8 -1, i8 -115>
  %v225 = extractelement <32 x i8> %v224, i32 25
  %v226 = lshr i32 %v210, 1
  %v227 = sdiv i32 %v226, 1
  %v228 = and i64 %v207, 3
  %v229 = getelementptr inbounds i8, ptr @g1, i64 %v228
  %v230 = load i8, ptr %v229, align 1
  %v231 = icmp sgt i32 %v227, %v227
  %v232 = sext i16 %v205 to i64
  %v233 = insertelement <2 x i64> poison, i64 %v232, i32 0
  %v234 = shufflevector <2 x i64> %v233, <2 x i64> poison, <2 x i32> zeroinitializer
  %v235 = add <2 x i64> %v234, <i64 -1, i64 64>
  %v236 = select i1 %v231, <2 x i64> <i64 -1, i64 -7728555651236537981>, <2 x i64> %v235
  %v237 = insertelement <4 x i16> poison, i16 %v205, i32 0
  %v238 = shufflevector <4 x i16> %v237, <4 x i16> poison, <4 x i32> zeroinitializer
  %v239 = add <4 x i16> %v238, <i16 -32768, i16 32767, i16 -32768, i16 -1>
  %v240 = shufflevector <4 x i16> %v239, <4 x i16> %v239, <4 x i32> <i32 0, i32 5, i32 2, i32 7>
  %v241 = and i64 %v232, 3
  %v242 = getelementptr inbounds i8, ptr @g1, i64 %v241
  %v243 = load i8, ptr %v242, align 1
  %v244 = and i64 %v204, 7
  %v245 = getelementptr inbounds i32, ptr @g0, i64 %v244
  store i32 %v210, ptr %v245, align 4
  %v246 = call i16 @llvm.ctpop.i16(i16 %v205)
  %v247 = and i32 %v227, 31
  %v248 = lshr i32 %v227, %v247
  %v249 = add i64 9223372036854775807, %v204
  %v250 = and i64 1, 7
  %v251 = getelementptr inbounds i32, ptr @g0, i64 %v250
  %v252 = load i32, ptr %v251, align 4
  %v253 = icmp uge i1 %v231, %v231
  %v254 = call i8 @llvm.bitreverse.i8(i8 %v225)
  %v255 = call i64 @llvm.ctpop.i64(i64 %v208)
  %v256 = and i64 %v255, 3
  %v257 = getelementptr inbounds i8, ptr @g1, i64 %v256
  store i8 %v221, ptr %v257, align 1
  %v258 = zext i8 %v230 to i32
  %v259 = insertelement <2 x i32> poison, i32 %v258, i32 0
  %v260 = shufflevector <2 x i32> %v259, <2 x i32> poison, <2 x i32> zeroinitializer
  %v261 = add <2 x i32> %v260, zeroinitializer
  %v262 = call <2 x i32> @llvm.fshr.v2i32(<2 x i32> %v261, <2 x i32> %v261, <2 x i32> %v261)
  %v263 = call i32 @llvm.fshl.i32(i32 %v227, i32 %v227, i32 %v227)
  %v264 = call i32 @llvm.ctpop.i32(i32 %v258)
  %v265 = icmp sle i64 1152921504606846976, %v208
  %v266 = select i1 %v265, i64 2, i64 -9223372036854775808
  %v267 = icmp eq <4 x i16> zeroinitializer, %v239
  %v268 = select <4 x i1> %v267, <4 x i16> %v239, <4 x i16> %v239
  %v269 = add i32 %v210, %v252
  %v270 = insertelement <8 x i8> poison, i8 %v230, i32 0
  %v271 = shufflevector <8 x i8> %v270, <8 x i8> poison, <8 x i32> zeroinitializer
  %v272 = add <8 x i8> %v271, <i8 127, i8 -75, i8 127, i8 0, i8 -128, i8 -128, i8 8, i8 -1>
  %v273 = extractelement <8 x i8> %v272, i32 7
  %v274 = and i64 %v208, 7
  %v275 = getelementptr inbounds i32, ptr @g0, i64 %v274
  %v276 = load i32, ptr %v275, align 4
  %v277 = add i32 %v276, %v276
  %v278 = trunc i64 %v266 to i32
  %v279 = insertelement <8 x i32> poison, i32 %v278, i32 0
  %v280 = shufflevector <8 x i32> %v279, <8 x i32> poison, <8 x i32> zeroinitializer
  %v281 = add <8 x i32> %v280, <i32 1, i32 2147483647, i32 864277968, i32 -2147483648, i32 2147483647, i32 -2147483648, i32 -1776667095, i32 -2147483648>
  %v282 = zext i32 %v264 to i128
  %v283 = call i32 @f1(i32 %v269, <8 x i32> %v281, i64 %v232, i128 %v282)
  ret i64 %v232
}

; Function Attrs: noinline
define i128 @f3(i64 %p0, i64 %p1) #0 {
entry:
  %v284 = trunc i64 %p1 to i1
  %v285 = sub i1 %v284, %v284
  %v286 = trunc i64 %p0 to i16
  %v287 = icmp ult i16 32, %v286
  %v288 = zext i1 %v287 to i32
  %v289 = select i1 %v287, i32 2147483647, i32 %v288
  %v290 = trunc i64 %p1 to i8
  %v291 = zext i1 %v285 to i64
  %v292 = insertelement <2 x i64> poison, i64 %v291, i32 0
  %v293 = shufflevector <2 x i64> %v292, <2 x i64> poison, <2 x i32> zeroinitializer
  %v294 = add <2 x i64> %v293, zeroinitializer
  %v295 = zext i16 %v286 to i128
  %v296 = call <3 x i32> @f0(i8 %v290, i64 9223372036854775807, <2 x i64> %v294, i128 %v295)
  %v297 = trunc i32 %v288 to i16
  %v298 = insertelement <16 x i16> poison, i16 %v297, i32 0
  %v299 = shufflevector <16 x i16> %v298, <16 x i16> poison, <16 x i32> zeroinitializer
  %v300 = add <16 x i16> %v299, <i16 0, i16 64, i16 2, i16 32767, i16 -32768, i16 32767, i16 32767, i16 -1, i16 -32768, i16 -1, i16 0, i16 32767, i16 2, i16 14494, i16 -32768, i16 3>
  %v301 = or <16 x i16> <i16 -1, i16 -32768, i16 -32768, i16 1, i16 2, i16 2, i16 -1, i16 -32768, i16 32767, i16 3, i16 -20529, i16 -32768, i16 -32768, i16 32767, i16 -32768, i16 256>, %v300
  %v302 = add i64 %p1, -6814409792284728812
  %v303 = and i64 %p0, 7
  %v304 = getelementptr inbounds i32, ptr @g0, i64 %v303
  %v305 = load i32, ptr %v304, align 4
  %v306 = and i8 %v290, 7
  %v307 = ashr i8 %v290, %v306
  %v308 = call i32 @llvm.bswap.i32(i32 %v289)
  %v309 = and i64 %v302, 7
  %v310 = getelementptr inbounds i32, ptr @g0, i64 %v309
  %v311 = load i32, ptr %v310, align 4
  %v312 = trunc i64 %v291 to i32
  %v313 = insertelement <2 x i32> poison, i32 %v312, i32 0
  %v314 = shufflevector <2 x i32> %v313, <2 x i32> poison, <2 x i32> zeroinitializer
  %v315 = add <2 x i32> %v314, zeroinitializer
  %v316 = call <2 x i32> @llvm.smin.v2i32(<2 x i32> %v315, <2 x i32> <i32 2147483647, i32 262144>)
  %v317 = zext i32 %v305 to i64
  %v318 = and i64 %p0, 7
  %v319 = getelementptr inbounds i32, ptr @g0, i64 %v318
  %v320 = load i32, ptr %v319, align 4
  %v321 = call <3 x i32> @f0(i8 %v290, i64 %p1, <2 x i64> zeroinitializer, i128 %v295)
  %v322 = add i32 -1, %v312
  %v323 = call i64 @llvm.ctpop.i64(i64 %v291)
  %v324 = add i1 true, false
  %v325 = sub <2 x i64> %v294, %v294
  %v326 = and i64 %v317, 3
  %v327 = getelementptr inbounds i8, ptr @g1, i64 %v326
  store i8 %v290, ptr %v327, align 1
  ret i128 %v295
}

; Function Attrs: noinline
define i32 @f4(<4 x i64> %p0, i1 %p1) #0 {
entry:
  %v328 = zext i1 %p1 to i64
  %v329 = call i64 @llvm.bitreverse.i64(i64 %v328)
  %v330 = trunc i64 %v329 to i16
  %v331 = insertelement <4 x i16> poison, i16 %v330, i32 0
  %v332 = shufflevector <4 x i16> %v331, <4 x i16> poison, <4 x i32> zeroinitializer
  %v333 = add <4 x i16> %v332, zeroinitializer
  %v334 = shufflevector <4 x i16> %v333, <4 x i16> %v333, <4 x i32> <i32 3, i32 2, i32 1, i32 0>
  br i1 %p1, label %b335, label %b336

b335:                                             ; preds = %entry
  %v338 = icmp slt i64 %v329, -4942252575023295139
  %v339 = call i16 @llvm.smin.i16(i16 -1, i16 %v330)
  br label %b340

b340:                                             ; preds = %b340, %b335
  %i342 = phi i32 [ 0, %b335 ], [ %v349, %b340 ]
  %c343 = phi i32 [ 2147483647, %b335 ], [ %c343, %b340 ]
  %v344 = trunc i64 %v329 to i8
  %v345 = add i8 %v344, %v344
  store i32 %i342, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 1), align 4
  %v346 = add i32 %i342, %i342
  %v347 = call i64 @llvm.ctpop.i64(i64 %v329)
  store i8 %v344, ptr getelementptr inbounds ([4 x i8], ptr @g1, i64 0, i64 3), align 1
  %v348 = call i8 @llvm.smin.i8(i8 %v345, i8 %v345)
  %v349 = add i32 %i342, 2
  %v350 = icmp ult i32 %v349, 2
  br i1 %v350, label %b340, label %b341

b341:                                             ; preds = %b340
  %v351 = phi i8 [ %v344, %b340 ]
  %v352 = phi i8 [ %v344, %b340 ]
  %v353 = call i64 @llvm.abs.i64(i64 %v329, i1 false)
  br label %b337

b336:                                             ; preds = %entry
  %v354 = and i64 %v329, 7
  %v355 = getelementptr inbounds i32, ptr @g0, i64 %v354
  %v356 = zext i1 %p1 to i32
  store i32 %v356, ptr %v355, align 4
  br label %b337

b337:                                             ; preds = %b336, %b341
  %v357 = phi i16 [ 512, %b341 ], [ %v330, %b336 ]
  %v358 = load i8, ptr getelementptr inbounds ([4 x i8], ptr @g1, i64 0, i64 3), align 1
  store i8 %v358, ptr getelementptr inbounds ([4 x i8], ptr @g1, i64 0, i64 3), align 1
  %v359 = trunc i64 %v329 to i8
  %v360 = insertelement <16 x i8> poison, i8 %v359, i32 0
  %v361 = shufflevector <16 x i8> %v360, <16 x i8> poison, <16 x i32> zeroinitializer
  %v362 = add <16 x i8> %v361, <i8 4, i8 -1, i8 -1, i8 75, i8 2, i8 127, i8 112, i8 24, i8 -128, i8 -128, i8 73, i8 -128, i8 -1, i8 2, i8 -128, i8 -25>
  %v363 = icmp ne <16 x i8> <i8 -128, i8 64, i8 8, i8 127, i8 2, i8 -128, i8 -128, i8 -128, i8 -128, i8 127, i8 -60, i8 -1, i8 -1, i8 -1, i8 0, i8 -1>, %v362
  %v364 = sub i64 %v329, 3907412746589240288
  %v365 = call i64 @llvm.ctpop.i64(i64 %v328)
  %v366 = zext i8 %v359 to i32
  %v369 = zext i16 %v357 to i32
  %v370 = insertelement <2 x i32> poison, i32 %v369, i32 0
  %v371 = shufflevector <2 x i32> %v370, <2 x i32> poison, <2 x i32> zeroinitializer
  %v372 = add <2 x i32> %v371, zeroinitializer
  %v373 = and i64 256, 7
  %v374 = or i64 %v373, 1
  %v375 = mul i64 %v374, 1
  br label %b367

b367:                                             ; preds = %b367, %b337
  %i376 = phi i64 [ 0, %b337 ], [ %v389, %b367 ]
  %c377 = phi i64 [ %v328, %b337 ], [ -6376779018873002594, %b367 ]
  %c378 = phi i64 [ %v328, %b337 ], [ %c377, %b367 ]
  %c379 = phi <2 x i32> [ %v372, %b337 ], [ %c379, %b367 ]
  %c380 = phi i32 [ -1, %b337 ], [ %c380, %b367 ]
  %v381 = trunc i32 %v366 to i8
  %v382 = insertelement <32 x i8> poison, i8 %v381, i32 0
  %v383 = shufflevector <32 x i8> %v382, <32 x i8> poison, <32 x i32> zeroinitializer
  %v384 = add <32 x i8> %v383, <i8 127, i8 79, i8 3, i8 127, i8 97, i8 3, i8 -21, i8 -63, i8 127, i8 -128, i8 2, i8 0, i8 -128, i8 -128, i8 4, i8 -100, i8 3, i8 127, i8 -128, i8 -128, i8 -6, i8 2, i8 -1, i8 1, i8 -1, i8 0, i8 -128, i8 7, i8 55, i8 95, i8 -128, i8 -128>
  %v385 = add <32 x i8> %v384, %v384
  %v386 = and i64 %c378, 3
  %v387 = getelementptr inbounds i8, ptr @g1, i64 %v386
  %v388 = load i8, ptr %v387, align 1
  %v389 = add i64 %i376, 1
  %v390 = icmp ult i64 %v389, %v375
  br i1 %v390, label %b367, label %b368

b368:                                             ; preds = %b367
  %v391 = phi i32 [ %v366, %b367 ]
  %v392 = phi i8 [ %v381, %b367 ]
  br i1 %p1, label %b393, label %b395

b393:                                             ; preds = %b368
  %v396 = or i64 -736747764940471007, %v365
  %v397 = zext i8 %v359 to i64
  %v398 = insertelement <2 x i64> poison, i64 %v397, i32 0
  %v399 = shufflevector <2 x i64> %v398, <2 x i64> poison, <2 x i32> zeroinitializer
  %v400 = add <2 x i64> %v399, splat (i64 9223372036854775807)
  %v401 = and i32 %v366, 1
  %v402 = extractelement <2 x i64> %v400, i32 %v401
  br label %b395

b395:                                             ; preds = %b393, %b368
  %v403 = phi i64 [ %v365, %b368 ], [ %v402, %b393 ]
  %v404 = phi i64 [ %v329, %b368 ], [ %v396, %b393 ]
  %v405 = phi i64 [ %v365, %b368 ], [ %v397, %b393 ]
  %v406 = icmp ugt i64 -1, %v403
  %v407 = trunc i64 %v329 to i32
  %v408 = add i8 %v392, %v359
  %v409 = sub i64 %v404, -1
  %v410 = and i64 %v364, 7
  %v411 = getelementptr inbounds i32, ptr @g0, i64 %v410
  %v412 = load i32, ptr %v411, align 4
  %v413 = mul i8 %v392, %v359
  %v414 = sub i32 %v366, %v412
  %v415 = extractelement <4 x i16> %v333, i32 3
  %v416 = trunc i64 %v328 to i16
  %v417 = insertelement <16 x i16> poison, i16 %v416, i32 0
  %v418 = shufflevector <16 x i16> %v417, <16 x i16> poison, <16 x i32> zeroinitializer
  %v419 = add <16 x i16> %v418, zeroinitializer
  %v420 = shufflevector <16 x i16> %v419, <16 x i16> %v419, <16 x i32> <i32 14, i32 26, i32 7, i32 28, i32 22, i32 5, i32 22, i32 26, i32 20, i32 0, i32 28, i32 20, i32 15, i32 1, i32 7, i32 11>
  %v421 = zext i16 %v415 to i32
  %v422 = insertelement <8 x i32> poison, i32 %v421, i32 0
  %v423 = shufflevector <8 x i32> %v422, <8 x i32> poison, <8 x i32> zeroinitializer
  %v424 = add <8 x i32> %v423, zeroinitializer
  %v425 = call i32 @f1(i32 %v414, <8 x i32> %v424, i64 %v404, i128 9223372036854775807)
  %v426 = insertelement <2 x i64> poison, i64 %v328, i32 0
  %v427 = shufflevector <2 x i64> %v426, <2 x i64> poison, <2 x i32> zeroinitializer
  %v428 = add <2 x i64> %v427, <i64 140737488355328, i64 -9223372036854775808>
  %v429 = call <3 x i32> @f0(i8 %v408, i64 %v409, <2 x i64> %v428, i128 16384)
  %v430 = add i64 140737488355328, %v409
  %v431 = call i32 @llvm.fshr.i32(i32 %v421, i32 %v414, i32 %v425)
  %v432 = mul i64 %v365, %v405
  %v433 = trunc i64 %v432 to i32
  %v434 = icmp slt i8 %v359, 3
  %v435 = select i1 %v434, i8 %v359, i8 %v392
  %v436 = sext i8 %v392 to i128
  %v437 = sub i128 %v436, %v436
  %v438 = sub <16 x i8> %v362, %v362
  %v439 = add i32 %v391, %v421
  %v440 = trunc i32 %v412 to i16
  %v441 = insertelement <8 x i16> poison, i16 %v440, i32 0
  %v442 = shufflevector <8 x i16> %v441, <8 x i16> poison, <8 x i32> zeroinitializer
  %v443 = add <8 x i16> %v442, <i16 256, i16 -32768, i16 -32768, i16 32767, i16 -30032, i16 -32768, i16 -1, i16 2048>
  %v444 = and <8 x i16> %v443, splat (i16 15)
  %v445 = shl <8 x i16> <i16 -1, i16 3, i16 -1, i16 -1, i16 24099, i16 -1, i16 32767, i16 -32768>, %v444
  %v446 = sext i8 %v408 to i32
  %v447 = insertelement <2 x i32> poison, i32 %v446, i32 0
  %v448 = shufflevector <2 x i32> %v447, <2 x i32> poison, <2 x i32> zeroinitializer
  %v449 = add <2 x i32> %v448, splat (i32 1)
  %v450 = zext <2 x i32> %v449 to <2 x i64>
  %v451 = call i64 @llvm.vector.reduce.or.v2i64(<2 x i64> %v428)
  %v452 = and i64 %v432, 7
  %v453 = getelementptr inbounds i32, ptr @g0, i64 %v452
  store i32 %v431, ptr %v453, align 4
  %v454 = icmp sgt <32 x i8> <i8 -42, i8 127, i8 4, i8 -1, i8 -1, i8 -128, i8 -128, i8 -1, i8 -128, i8 0, i8 127, i8 -57, i8 127, i8 -128, i8 -1, i8 64, i8 32, i8 -128, i8 -1, i8 8, i8 4, i8 127, i8 -128, i8 32, i8 -128, i8 -112, i8 1, i8 77, i8 1, i8 0, i8 -1, i8 -128>, <i8 127, i8 4, i8 1, i8 127, i8 -6, i8 64, i8 2, i8 -1, i8 -128, i8 3, i8 127, i8 -1, i8 2, i8 -39, i8 -128, i8 -1, i8 15, i8 127, i8 -1, i8 127, i8 -1, i8 -1, i8 -1, i8 44, i8 -98, i8 -34, i8 10, i8 -128, i8 -1, i8 -1, i8 -1, i8 127>
  %v455 = trunc i64 7975806324459789649 to i8
  %v456 = sub i8 %v392, -1
  %v457 = add i8 %v455, -1
  %v458 = and i64 %v432, 7
  %v459 = getelementptr inbounds i32, ptr @g0, i64 %v458
  store i32 %v433, ptr %v459, align 4
  %v460 = mul i32 %v425, %v439
  %v461 = trunc i64 %v432 to i32
  %v462 = and i32 %v446, 7
  %v463 = extractelement <8 x i16> %v445, i32 %v462
  %v464 = call <3 x i32> @llvm.abs.v3i32(<3 x i32> %v429, i1 false)
  br i1 %v434, label %b465, label %b467

b465:                                             ; preds = %b395
  br label %b468

b468:                                             ; preds = %b468, %b465
  %i470 = phi i64 [ 0, %b465 ], [ %v473, %b468 ]
  %c471 = phi i32 [ 3, %b465 ], [ -2147483648, %b468 ]
  %v472 = zext i1 %v434 to i32
  %v473 = add i64 %i470, 3
  %v474 = icmp ne i64 %v473, 108
  br i1 %v474, label %b468, label %b469

b469:                                             ; preds = %b468
  %v475 = phi i64 [ %v451, %b468 ]
  %v476 = phi i32 [ %c471, %b468 ]
  %v477 = zext i16 %v440 to i32
  %v478 = call i32 @f1(i32 %v477, <8 x i32> <i32 1276822995, i32 2147483647, i32 2, i32 -2147483648, i32 -2147483648, i32 2, i32 -2147483648, i32 2147483647>, i64 %v451, i128 %v437)
  %v479 = and i32 16777216, %v478
  br label %b467

b467:                                             ; preds = %b469, %b395
  %v480 = phi i64 [ %v430, %b395 ], [ %v475, %b469 ]
  %v481 = phi i32 [ -2147483648, %b395 ], [ %v477, %b469 ]
  %v482 = trunc i64 %v480 to i32
  %v483 = insertelement <4 x i32> poison, i32 %v482, i32 0
  %v484 = shufflevector <4 x i32> %v483, <4 x i32> poison, <4 x i32> zeroinitializer
  %v485 = add <4 x i32> %v484, <i32 -1, i32 -2147483648, i32 -1, i32 1975703113>
  %v486 = xor <4 x i32> %v485, %v485
  %v487 = call i64 @llvm.fshl.i64(i64 %v409, i64 %v409, i64 %v430)
  br i1 true, label %b488, label %b490

b488:                                             ; preds = %b467
  %v491 = lshr i32 %v391, 2
  %v492 = lshr i32 %v460, 2
  %v493 = add nuw nsw i32 %v491, %v492
  %v494 = sub nsw i32 %v491, %v492
  br i1 %v406, label %b495, label %b496

b495:                                             ; preds = %b488
  %v498 = sub <2 x i32> <i32 -496216845, i32 -1>, splat (i32 2147483647)
  %v499 = lshr <16 x i8> %v438, splat (i8 2)
  %v500 = lshr <16 x i8> %v362, splat (i8 2)
  %v501 = add nuw <16 x i8> %v499, %v500
  %v502 = sub nsw <16 x i8> %v499, %v500
  %v503 = and i64 %v451, 7
  %v504 = getelementptr inbounds i32, ptr @g0, i64 %v503
  store i32 %v482, ptr %v504, align 4
  br label %b497

b496:                                             ; preds = %b488
  %v505 = mul i32 -2147483648, 2147483647
  br label %b497

b497:                                             ; preds = %b496, %b495
  %v506 = phi <16 x i8> [ %v501, %b495 ], [ %v362, %b496 ]
  %v507 = phi <2 x i32> [ <i32 2147483647, i32 33554432>, %b495 ], [ %v449, %b496 ]
  %v508 = phi <2 x i32> [ %v449, %b495 ], [ %v449, %b496 ]
  br i1 %v406, label %b509, label %b511

b509:                                             ; preds = %b497
  %v512 = icmp slt i1 %v434, %v406
  %v513 = select i1 %v512, i32 %v482, i32 %v412
  br i1 false, label %b514, label %b515

b514:                                             ; preds = %b509
  %v517 = call i32 @llvm.ctpop.i32(i32 %v513)
  br label %b516

b515:                                             ; preds = %b509
  br label %b516

b516:                                             ; preds = %b515, %b514
  %v518 = phi i32 [ %v513, %b514 ], [ %v493, %b515 ]
  br label %b511

b511:                                             ; preds = %b516, %b497
  %v519 = phi i32 [ %v493, %b497 ], [ %v518, %b516 ]
  br label %b490

b490:                                             ; preds = %b511, %b467
  %v520 = phi i32 [ %v461, %b467 ], [ %v493, %b511 ]
  %v521 = phi i32 [ %v461, %b467 ], [ %v519, %b511 ]
  %v522 = phi i32 [ 2147483647, %b467 ], [ %v519, %b511 ]
  ret i32 %v521
}

define i32 @f5(i32 %p0, i64 %p1, i32 %p2, i16 %p3, i32 %p4, <4 x i16> %p5) {
entry:
  %v523 = and i64 -1, 7
  %v524 = getelementptr inbounds i32, ptr @g0, i64 %v523
  %v525 = load i32, ptr %v524, align 4
  %v526 = trunc i32 %p0 to i8
  store i8 %v526, ptr @g1, align 1
  %v527 = and i64 %p1, 7
  %v528 = getelementptr inbounds i32, ptr @g0, i64 %v527
  store i32 %p2, ptr %v528, align 4
  %v529 = add i32 %p4, %p0
  %v532 = and i8 %v526, 7
  %v533 = or i8 %v532, 1
  %v534 = mul i8 %v533, 3
  br label %b530

b530:                                             ; preds = %b541, %entry
  %i535 = phi i8 [ 0, %entry ], [ %v575, %b541 ]
  %c536 = phi i32 [ %p2, %entry ], [ 2147483647, %b541 ]
  %v537 = icmp ne i32 -2147483648, %c536
  %v538 = select i1 %v537, i32 %p2, i32 %v525
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g0, i64 2, i1 false)
  br i1 true, label %b539, label %b540

b539:                                             ; preds = %b530
  %v542 = icmp eq i64 %p1, %p1
  br i1 %v537, label %b543, label %b545

b543:                                             ; preds = %b539
  %v546 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %p1, i64 2)
  %v547 = extractvalue { i64, i1 } %v546, 0
  %v548 = extractvalue { i64, i1 } %v546, 1
  %v549 = icmp ult i16 %p3, %p3
  %v550 = trunc i32 %v538 to i1
  %v551 = sub i64 %v547, %p1
  %v552 = and i32 3, 31
  %v553 = lshr i32 -1, %v552
  br label %b545

b545:                                             ; preds = %b543, %b539
  %v554 = phi i1 [ %v537, %b539 ], [ %v549, %b543 ]
  %v555 = phi i1 [ %v537, %b539 ], [ %v550, %b543 ]
  %v556 = call i16 @llvm.bitreverse.i16(i16 %p3)
  br label %b541

b540:                                             ; preds = %b530
  br i1 true, label %b557, label %b559

b557:                                             ; preds = %b540
  %v560 = zext i8 %v526 to i32
  %v561 = insertelement <4 x i32> poison, i32 %v560, i32 0
  %v562 = shufflevector <4 x i32> %v561, <4 x i32> poison, <4 x i32> zeroinitializer
  %v563 = add <4 x i32> %v562, <i32 -2147483648, i32 2147483647, i32 0, i32 2147483647>
  %v564 = icmp sgt <4 x i32> %v563, %v563
  %v565 = select <4 x i1> %v564, <4 x i32> %v563, <4 x i32> zeroinitializer
  br label %b559

b559:                                             ; preds = %b557, %b540
  %v566 = phi <4 x i32> [ <i32 16, i32 2147483647, i32 3, i32 3>, %b540 ], [ %v565, %b557 ]
  %v567 = and i32 %v529, 31
  %v568 = lshr i32 %c536, %v567
  %v569 = and i64 3, 7
  %v570 = getelementptr inbounds i32, ptr @g0, i64 %v569
  store i32 %c536, ptr %v570, align 4
  %v571 = mul i64 4185254085030025326, %p1
  br label %b541

b541:                                             ; preds = %b559, %b545
  %v572 = phi i1 [ %v542, %b545 ], [ %v537, %b559 ]
  %v573 = icmp ult i64 9223372036854775807, %p1
  %v574 = load i8, ptr @g1, align 1
  %v575 = add i8 %i535, 3
  %v576 = icmp ult i8 %v575, %v534
  br i1 %v576, label %b530, label %b531

b531:                                             ; preds = %b541
  %v577 = phi i1 [ %v573, %b541 ]
  %v578 = zext i1 %v577 to i32
  %v579 = insertelement <4 x i32> poison, i32 %v578, i32 0
  %v580 = shufflevector <4 x i32> %v579, <4 x i32> poison, <4 x i32> zeroinitializer
  %v581 = add <4 x i32> %v580, zeroinitializer
  %v582 = call i64 @f2(<4 x i32> %v581)
  %v583 = and i64 %v582, 63
  %v584 = shl i64 65536, %v583
  %v585 = and i64 %v582, 7
  %v586 = getelementptr inbounds i32, ptr @g0, i64 %v585
  store i32 %v529, ptr %v586, align 4
  %v587 = zext i32 %v529 to i64
  %v588 = insertelement <2 x i64> poison, i64 %v587, i32 0
  %v589 = shufflevector <2 x i64> %v588, <2 x i64> poison, <2 x i32> zeroinitializer
  %v590 = add <2 x i64> %v589, zeroinitializer
  %v591 = trunc <2 x i64> %v590 to <2 x i32>
  br label %b592

b592:                                             ; preds = %b622, %b531
  %i594 = phi i8 [ 0, %b531 ], [ %v624, %b622 ]
  %c595 = phi <2 x i64> [ %v590, %b531 ], [ %v590, %b622 ]
  %c596 = phi <4 x i16> [ %p5, %b531 ], [ <i16 32767, i16 16384, i16 32767, i16 32767>, %b622 ]
  %c597 = phi i32 [ %p4, %b531 ], [ %v525, %b622 ]
  %c598 = phi <4 x i32> [ %v581, %b531 ], [ %v581, %b622 ]
  %v599 = sub <2 x i32> %v591, %v591
  %v600 = and i64 %p1, %v584
  %v601 = and i64 %v582, 7
  %v602 = getelementptr inbounds i32, ptr @g0, i64 %v601
  store i32 %v525, ptr %v602, align 4
  %v603 = insertelement <8 x i8> zeroinitializer, i8 %v526, i32 2
  br i1 %v577, label %b604, label %b606

b604:                                             ; preds = %b592
  %v607 = icmp sge i64 -5014870649591977417, %v582
  %v608 = select i1 %v607, i64 %v582, i64 %v584
  %v609 = and i64 %v600, 3
  %v610 = getelementptr inbounds i8, ptr @g1, i64 %v609
  %v611 = load i8, ptr %v610, align 1
  br label %b606

b606:                                             ; preds = %b604, %b592
  %v612 = phi i8 [ %i594, %b592 ], [ %v526, %b604 ]
  %v613 = phi i8 [ %v526, %b592 ], [ -40, %b604 ]
  %v614 = phi i8 [ %v526, %b592 ], [ %v526, %b604 ]
  %v615 = add i64 %v584, %v582
  %v616 = add <4 x i16> %p5, %c596
  %v617 = trunc i64 %v600 to i8
  %v618 = insertelement <32 x i8> poison, i8 %v617, i32 0
  %v619 = shufflevector <32 x i8> %v618, <32 x i8> poison, <32 x i32> zeroinitializer
  %v620 = add <32 x i8> %v619, <i8 -62, i8 1, i8 -128, i8 3, i8 3, i8 -128, i8 127, i8 -128, i8 127, i8 -128, i8 -128, i8 127, i8 77, i8 1, i8 127, i8 -57, i8 -128, i8 17, i8 127, i8 -95, i8 -100, i8 0, i8 0, i8 -77, i8 -97, i8 43, i8 -128, i8 -19, i8 64, i8 0, i8 -128, i8 3>
  %v621 = add <32 x i8> %v620, <i8 8, i8 -1, i8 -128, i8 104, i8 57, i8 -128, i8 127, i8 3, i8 127, i8 -128, i8 64, i8 -1, i8 -128, i8 127, i8 -75, i8 64, i8 -1, i8 127, i8 1, i8 127, i8 -128, i8 -96, i8 127, i8 -74, i8 -85, i8 0, i8 64, i8 127, i8 -73, i8 1, i8 32, i8 -1>
  br i1 false, label %b593, label %b622

b622:                                             ; preds = %b606
  %v623 = zext <8 x i8> %v603 to <8 x i16>
  %v624 = add i8 %i594, 1
  %v625 = icmp ne i8 %v624, 10
  br i1 %v625, label %b592, label %b593

b593:                                             ; preds = %b622, %b606
  %v626 = phi i8 [ %v617, %b606 ], [ %v613, %b622 ]
  %v627 = phi <32 x i8> [ %v621, %b606 ], [ %v621, %b622 ]
  %v628 = phi <2 x i64> [ %v590, %b606 ], [ %c595, %b622 ]
  %v629 = trunc i32 %p4 to i8
  %v630 = insertelement <16 x i8> poison, i8 %v629, i32 0
  %v631 = shufflevector <16 x i8> %v630, <16 x i8> poison, <16 x i32> zeroinitializer
  %v632 = add <16 x i8> %v631, <i8 127, i8 -128, i8 -1, i8 -69, i8 -128, i8 127, i8 127, i8 3, i8 64, i8 -128, i8 127, i8 -1, i8 16, i8 -1, i8 -1, i8 16>
  %v633 = add <16 x i8> <i8 2, i8 -100, i8 3, i8 64, i8 -128, i8 96, i8 2, i8 -1, i8 127, i8 -1, i8 127, i8 127, i8 127, i8 3, i8 127, i8 0>, %v632
  %v634 = and i64 0, 7
  %v635 = getelementptr inbounds i32, ptr @g0, i64 %v634
  store i32 %v529, ptr %v635, align 4
  %v636 = sext <16 x i16> zeroinitializer to <16 x i64>
  %v637 = and i64 %v584, 7
  %v638 = getelementptr inbounds i32, ptr @g0, i64 %v637
  %v639 = load i32, ptr %v638, align 4
  %v640 = trunc i32 %p0 to i8
  %v641 = insertelement <8 x i8> poison, i8 %v640, i32 0
  %v642 = shufflevector <8 x i8> %v641, <8 x i8> poison, <8 x i32> zeroinitializer
  %v643 = add <8 x i8> %v642, zeroinitializer
  %v644 = and i32 -2147483648, 7
  %v645 = insertelement <8 x i8> %v643, i8 %v526, i32 %v644
  %v646 = and i64 %v587, 7
  %v647 = getelementptr inbounds i32, ptr @g0, i64 %v646
  store i32 %v529, ptr %v647, align 4
  store i8 %v526, ptr getelementptr inbounds ([4 x i8], ptr @g1, i64 0, i64 1), align 1
  %v648 = and i64 %p1, 7
  %v649 = getelementptr inbounds i32, ptr @g0, i64 %v648
  %v650 = load i32, ptr %v649, align 4
  %v651 = lshr <8 x i8> zeroinitializer, splat (i8 1)
  %v652 = sdiv <8 x i8> %v651, <i8 87, i8 1, i8 12, i8 20, i8 16, i8 15, i8 60, i8 1>
  %v653 = call i64 @llvm.bswap.i64(i64 %v587)
  br i1 %v577, label %b654, label %b655

b654:                                             ; preds = %b593
  %v657 = mul i32 %v639, %p2
  %v658 = and i64 %v584, 3
  %v659 = getelementptr inbounds i8, ptr @g1, i64 %v658
  %v660 = load i8, ptr %v659, align 1
  %v661 = and i64 %v582, 7
  %v662 = getelementptr inbounds i32, ptr @g0, i64 %v661
  %v663 = load i32, ptr %v662, align 4
  %v664 = and i64 %v582, 3
  %v665 = getelementptr inbounds i8, ptr @g1, i64 %v664
  store i8 0, ptr %v665, align 1
  br label %b656

b655:                                             ; preds = %b593
  store i8 %v629, ptr getelementptr inbounds ([4 x i8], ptr @g1, i64 0, i64 1), align 1
  %v666 = call i32 @llvm.umin.i32(i32 %v650, i32 %v639)
  br label %b656

b656:                                             ; preds = %b655, %b654
  %v667 = phi i8 [ %v660, %b654 ], [ %v640, %b655 ]
  %v668 = trunc i64 %v582 to i32
  %v669 = insertelement <8 x i32> poison, i32 %v668, i32 0
  %v670 = shufflevector <8 x i32> %v669, <8 x i32> poison, <8 x i32> zeroinitializer
  %v671 = add <8 x i32> %v670, <i32 -2147483648, i32 -863310995, i32 -2147483648, i32 -1, i32 -1, i32 1386498602, i32 33554432, i32 -1391693654>
  %v672 = sext i8 %v629 to i128
  %v673 = call i32 @f1(i32 1024, <8 x i32> %v671, i64 2, i128 %v672)
  br i1 %v577, label %b674, label %b676

b674:                                             ; preds = %b656
  %v677 = and i8 2, %v629
  %v678 = lshr i128 %v672, 2
  %v679 = lshr i128 %v672, 2
  %v680 = add nsw i128 %v678, %v679
  %v681 = sub nsw i128 %v678, %v679
  %v682 = or <4 x i16> %p5, %p5
  %v683 = or i32 %v673, %v668
  %v684 = call i8 @llvm.vector.reduce.umax.v8i8(<8 x i8> %v643)
  br label %b676

b676:                                             ; preds = %b674, %b656
  %v685 = phi i128 [ %v672, %b656 ], [ %v681, %b674 ]
  %v686 = phi i32 [ %v673, %b656 ], [ %v673, %b674 ]
  %v687 = phi i128 [ %v672, %b656 ], [ -2512096683385546452, %b674 ]
  ret i32 %v639
}

define i32 @main() {
entry:
  %v688 = call <3 x i32> @f0(i8 -1, i64 68719476736, <2 x i64> zeroinitializer, i128 -9223372036854775808)
  %v689 = extractelement <3 x i32> %v688, i32 0
  %v690 = zext i32 %v689 to i64
  %v691 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v692 = mul i64 %v691, 6364136223846793005
  %v693 = xor i64 %v692, %v690
  %v694 = extractelement <3 x i32> %v688, i32 1
  %v695 = zext i32 %v694 to i64
  %v696 = call i64 @llvm.fshl.i64(i64 %v693, i64 %v693, i64 7)
  %v697 = mul i64 %v696, 6364136223846793005
  %v698 = xor i64 %v697, %v695
  %v699 = extractelement <3 x i32> %v688, i32 2
  %v700 = zext i32 %v699 to i64
  %v701 = call i64 @llvm.fshl.i64(i64 %v698, i64 %v698, i64 7)
  %v702 = mul i64 %v701, 6364136223846793005
  %v703 = xor i64 %v702, %v700
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v703)
  %v704 = call <3 x i32> @f0(i8 127, i64 -1, <2 x i64> <i64 9223372036854775807, i64 4705452087459258418>, i128 -9223372036854775808)
  %v705 = extractelement <3 x i32> %v704, i32 0
  %v706 = zext i32 %v705 to i64
  %v707 = call i64 @llvm.fshl.i64(i64 %v703, i64 %v703, i64 7)
  %v708 = mul i64 %v707, 6364136223846793005
  %v709 = xor i64 %v708, %v706
  %v710 = extractelement <3 x i32> %v704, i32 1
  %v711 = zext i32 %v710 to i64
  %v712 = call i64 @llvm.fshl.i64(i64 %v709, i64 %v709, i64 7)
  %v713 = mul i64 %v712, 6364136223846793005
  %v714 = xor i64 %v713, %v711
  %v715 = extractelement <3 x i32> %v704, i32 2
  %v716 = zext i32 %v715 to i64
  %v717 = call i64 @llvm.fshl.i64(i64 %v714, i64 %v714, i64 7)
  %v718 = mul i64 %v717, 6364136223846793005
  %v719 = xor i64 %v718, %v716
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v719)
  %v720 = call i32 @f1(i32 2147483647, <8 x i32> zeroinitializer, i64 -9223372036854775808, i128 2)
  %v721 = zext i32 %v720 to i64
  %v722 = call i64 @llvm.fshl.i64(i64 %v719, i64 %v719, i64 7)
  %v723 = mul i64 %v722, 6364136223846793005
  %v724 = xor i64 %v723, %v721
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v724)
  %v725 = call i32 @f1(i32 0, <8 x i32> <i32 0, i32 -1847986381, i32 2147483647, i32 -1, i32 262144, i32 1, i32 2147483647, i32 2147483647>, i64 -9223372036854775808, i128 -1)
  %v726 = zext i32 %v725 to i64
  %v727 = call i64 @llvm.fshl.i64(i64 %v724, i64 %v724, i64 7)
  %v728 = mul i64 %v727, 6364136223846793005
  %v729 = xor i64 %v728, %v726
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v729)
  %v730 = call i64 @f2(<4 x i32> <i32 2, i32 32, i32 3, i32 633516783>)
  %v731 = call i64 @llvm.fshl.i64(i64 %v729, i64 %v729, i64 7)
  %v732 = mul i64 %v731, 6364136223846793005
  %v733 = xor i64 %v732, %v730
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v733)
  %v734 = call i64 @f2(<4 x i32> <i32 2, i32 2, i32 3, i32 1048576>)
  %v735 = call i64 @llvm.fshl.i64(i64 %v733, i64 %v733, i64 7)
  %v736 = mul i64 %v735, 6364136223846793005
  %v737 = xor i64 %v736, %v734
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v737)
  %v738 = call i128 @f3(i64 1, i64 9223372036854775807)
  %v739 = lshr i128 %v738, 64
  %v740 = trunc i128 %v739 to i64
  %v741 = trunc i128 %v738 to i64
  %v742 = xor i64 %v740, %v741
  %v743 = call i64 @llvm.fshl.i64(i64 %v737, i64 %v737, i64 7)
  %v744 = mul i64 %v743, 6364136223846793005
  %v745 = xor i64 %v744, %v742
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v745)
  %v746 = call i32 @f4(<4 x i64> <i64 -1, i64 -9223372036854775808, i64 -9223372036854775808, i64 3>, i1 false)
  %v747 = zext i32 %v746 to i64
  %v748 = call i64 @llvm.fshl.i64(i64 %v745, i64 %v745, i64 7)
  %v749 = mul i64 %v748, 6364136223846793005
  %v750 = xor i64 %v749, %v747
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v750)
  %v751 = call i32 @f5(i32 32768, i64 64, i32 1414429893, i16 -1, i32 2147483647, <4 x i16> zeroinitializer)
  %v752 = zext i32 %v751 to i64
  %v753 = call i64 @llvm.fshl.i64(i64 %v750, i64 %v750, i64 7)
  %v754 = mul i64 %v753, 6364136223846793005
  %v755 = xor i64 %v754, %v752
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v755)
  %v756 = load i32, ptr @g0, align 4
  %v757 = zext i32 %v756 to i64
  %v758 = call i64 @llvm.fshl.i64(i64 %v755, i64 %v755, i64 7)
  %v759 = mul i64 %v758, 6364136223846793005
  %v760 = xor i64 %v759, %v757
  %v761 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 1), align 4
  %v762 = zext i32 %v761 to i64
  %v763 = call i64 @llvm.fshl.i64(i64 %v760, i64 %v760, i64 7)
  %v764 = mul i64 %v763, 6364136223846793005
  %v765 = xor i64 %v764, %v762
  %v766 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 2), align 4
  %v767 = zext i32 %v766 to i64
  %v768 = call i64 @llvm.fshl.i64(i64 %v765, i64 %v765, i64 7)
  %v769 = mul i64 %v768, 6364136223846793005
  %v770 = xor i64 %v769, %v767
  %v771 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 3), align 4
  %v772 = zext i32 %v771 to i64
  %v773 = call i64 @llvm.fshl.i64(i64 %v770, i64 %v770, i64 7)
  %v774 = mul i64 %v773, 6364136223846793005
  %v775 = xor i64 %v774, %v772
  %v776 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 4), align 4
  %v777 = zext i32 %v776 to i64
  %v778 = call i64 @llvm.fshl.i64(i64 %v775, i64 %v775, i64 7)
  %v779 = mul i64 %v778, 6364136223846793005
  %v780 = xor i64 %v779, %v777
  %v781 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 5), align 4
  %v782 = zext i32 %v781 to i64
  %v783 = call i64 @llvm.fshl.i64(i64 %v780, i64 %v780, i64 7)
  %v784 = mul i64 %v783, 6364136223846793005
  %v785 = xor i64 %v784, %v782
  %v786 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 6), align 4
  %v787 = zext i32 %v786 to i64
  %v788 = call i64 @llvm.fshl.i64(i64 %v785, i64 %v785, i64 7)
  %v789 = mul i64 %v788, 6364136223846793005
  %v790 = xor i64 %v789, %v787
  %v791 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g0, i64 0, i64 7), align 4
  %v792 = zext i32 %v791 to i64
  %v793 = call i64 @llvm.fshl.i64(i64 %v790, i64 %v790, i64 7)
  %v794 = mul i64 %v793, 6364136223846793005
  %v795 = xor i64 %v794, %v792
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v795)
  %v796 = load i8, ptr @g1, align 1
  %v797 = zext i8 %v796 to i64
  %v798 = call i64 @llvm.fshl.i64(i64 %v795, i64 %v795, i64 7)
  %v799 = mul i64 %v798, 6364136223846793005
  %v800 = xor i64 %v799, %v797
  %v801 = load i8, ptr getelementptr inbounds ([4 x i8], ptr @g1, i64 0, i64 1), align 1
  %v802 = zext i8 %v801 to i64
  %v803 = call i64 @llvm.fshl.i64(i64 %v800, i64 %v800, i64 7)
  %v804 = mul i64 %v803, 6364136223846793005
  %v805 = xor i64 %v804, %v802
  %v806 = load i8, ptr getelementptr inbounds ([4 x i8], ptr @g1, i64 0, i64 2), align 1
  %v807 = zext i8 %v806 to i64
  %v808 = call i64 @llvm.fshl.i64(i64 %v805, i64 %v805, i64 7)
  %v809 = mul i64 %v808, 6364136223846793005
  %v810 = xor i64 %v809, %v807
  %v811 = load i8, ptr getelementptr inbounds ([4 x i8], ptr @g1, i64 0, i64 3), align 1
  %v812 = zext i8 %v811 to i64
  %v813 = call i64 @llvm.fshl.i64(i64 %v810, i64 %v810, i64 7)
  %v814 = mul i64 %v813, 6364136223846793005
  %v815 = xor i64 %v814, %v812
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v815)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <16 x i8> @llvm.abs.v16i8(<16 x i8>, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i32> @llvm.fshr.v2i32(<2 x i32>, <2 x i32>, <2 x i32>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i32> @llvm.smin.v2i32(<2 x i32>, <2 x i32>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.umax.v2i64(<2 x i64>, <2 x i64>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <3 x i32> @llvm.abs.v3i32(<3 x i32>, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <3 x i32> @llvm.cttz.v3i32(<3 x i32>, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i16> @llvm.bitreverse.v4i16(<4 x i16>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.abs.i16(i16, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bitreverse.i16(i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctpop.i16(i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.smin.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.vector.reduce.mul.v8i16(<8 x i16>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.vector.reduce.smax.v8i16(<8 x i16>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshr.i32(i32, i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smax.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.vector.reduce.or.v2i64(<2 x i64>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.bitreverse.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.smin.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.umax.v16i8(<16 x i8>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.umax.v8i8(<8 x i8>) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #2

; uselistorder directives
uselistorder ptr @printf, { 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.ctpop.i32, { 1, 0 }
uselistorder ptr @llvm.ctpop.i64, { 3, 2, 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.memcpy.p0.p0.i64, { 1, 0 }

attributes #0 = { noinline }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
