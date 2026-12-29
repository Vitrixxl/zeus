; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-19/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-19/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [4 x i8] c"\03\80\80\01"
@g1 = global [32 x i32] [i32 -2147483648, i32 -2147483648, i32 1431266205, i32 8192, i32 -1, i32 3, i32 -1, i32 -1, i32 -1, i32 -1, i32 2, i32 -2147483648, i32 -2147483648, i32 -2147483648, i32 -575996453, i32 2147483647, i32 1878173414, i32 325637249, i32 -385978303, i32 2, i32 536870912, i32 -2147483648, i32 2097152, i32 -2147483648, i32 2147483647, i32 1, i32 1, i32 2147483647, i32 952406334, i32 -1, i32 -2147483648, i32 536870912]
@g2 = global [16 x <4 x i16>] [<4 x i16> <i16 512, i16 256, i16 32767, i16 1>, <4 x i16> <i16 2, i16 -32768, i16 2574, i16 -3329>, <4 x i16> <i16 -32768, i16 18504, i16 -32768, i16 -1>, <4 x i16> zeroinitializer, <4 x i16> <i16 -1, i16 3, i16 32767, i16 -32768>, <4 x i16> <i16 -32768, i16 -1, i16 -1, i16 6412>, <4 x i16> <i16 -1, i16 -1, i16 32767, i16 32767>, <4 x i16> zeroinitializer, <4 x i16> <i16 -32768, i16 -32768, i16 2, i16 128>, <4 x i16> <i16 -32768, i16 23265, i16 -199, i16 -1>, <4 x i16> <i16 3, i16 3, i16 64, i16 32767>, <4 x i16> <i16 32767, i16 32767, i16 -1, i16 1>, <4 x i16> <i16 -1, i16 -32768, i16 3, i16 -1>, <4 x i16> <i16 13616, i16 2, i16 0, i16 -1>, <4 x i16> <i16 -32768, i16 -10369, i16 32767, i16 32767>, <4 x i16> zeroinitializer]
@g3 = global [8 x i128] [i128 -1, i128 9223372036854775807, i128 5392202297190019357, i128 512, i128 9223372036854775807, i128 1073741824, i128 -9223372036854775808, i128 2]
@g4 = global [4 x i1] [i1 false, i1 true, i1 true, i1 true]
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: alwaysinline
define i64 @f0(<8 x i32> %p0, i8 %p1, i64 %p2, <8 x i32> %p3, i32 %p4) #0 {
entry:
  %v1 = insertelement <8 x i8> poison, i8 %p1, i32 0
  %v2 = shufflevector <8 x i8> %v1, <8 x i8> poison, <8 x i32> zeroinitializer
  %v3 = add <8 x i8> %v2, <i8 -34, i8 -128, i8 -1, i8 62, i8 -128, i8 -1, i8 -128, i8 -128>
  %v4 = sub <8 x i8> %v3, <i8 16, i8 -1, i8 -128, i8 8, i8 127, i8 8, i8 18, i8 2>
  %v5 = udiv i64 %p2, 100
  %v6 = add i32 %p4, %p4
  %v7 = and i32 %v6, 31
  %v8 = ashr i32 %v6, %v7
  %v9 = trunc i32 %p4 to i1
  %v10 = and i1 %v9, false
  %v11 = ashr i1 %v9, %v10
  %v12 = sub i32 %v8, 2147483647
  %v13 = or i32 %v12, 3
  %v14 = call i8 @llvm.fshr.i8(i8 %p1, i8 %p1, i8 %p1)
  %v15 = and i64 %p2, 31
  %v16 = getelementptr inbounds i32, ptr @g1, i64 %v15
  store i32 %v8, ptr %v16, align 4
  %v17 = xor i1 %v11, %v9
  %v18 = or i1 %v17, %v17
  %v19 = add i32 %v12, %v13
  %v20 = sext i8 %p1 to i64
  %v21 = insertelement <4 x i64> poison, i64 %v20, i32 0
  %v22 = shufflevector <4 x i64> %v21, <4 x i64> poison, <4 x i32> zeroinitializer
  %v23 = add <4 x i64> %v22, <i64 -9223372036854775808, i64 -9223372036854775808, i64 256, i64 -1>
  %v24 = sub <4 x i64> <i64 -1, i64 -9223372036854775808, i64 -1, i64 2>, %v23
  %v25 = icmp ugt i32 %v13, %v8
  %v26 = select i1 %v25, i32 %v12, i32 %p4
  %v27 = sext i1 %v18 to i16
  %v28 = add i16 %v27, %v27
  %v29 = insertelement <4 x i64> %v23, i64 %v20, i32 0
  %v30 = trunc i32 %v13 to i8
  %v31 = insertelement <16 x i8> poison, i8 %v30, i32 0
  %v32 = shufflevector <16 x i8> %v31, <16 x i8> poison, <16 x i32> zeroinitializer
  %v33 = add <16 x i8> %v32, <i8 0, i8 -1, i8 127, i8 8, i8 3, i8 127, i8 113, i8 127, i8 2, i8 127, i8 127, i8 1, i8 1, i8 -1, i8 -128, i8 -128>
  %v34 = urem <16 x i8> %v33, <i8 10, i8 104, i8 32, i8 1, i8 17, i8 1, i8 16, i8 60, i8 104, i8 106, i8 43, i8 4, i8 2, i8 32, i8 64, i8 10>
  %v35 = and i32 %v12, %v26
  %v36 = and i32 %v26, 7
  %v37 = extractelement <8 x i32> %p0, i32 %v36
  %v38 = and i64 %p2, 7
  %v39 = getelementptr inbounds i128, ptr @g3, i64 %v38
  %v40 = sext i32 %v35 to i128
  store i128 %v40, ptr %v39, align 16
  ret i64 %p2
}

define i64 @f1(i32 %p0, <2 x i64> %p1, i128 %p2, i32 %p3, i16 %p4) {
entry:
  %v41 = call i32 @llvm.bitreverse.i32(i32 %p0)
  %v42 = insertelement <8 x i32> poison, i32 %p3, i32 0
  %v43 = shufflevector <8 x i32> %v42, <8 x i32> poison, <8 x i32> zeroinitializer
  %v44 = add <8 x i32> %v43, <i32 2, i32 2, i32 -1236889205, i32 256, i32 2, i32 2147483647, i32 1073741824, i32 2>
  %v45 = icmp ule <8 x i32> %v44, %v44
  %v46 = select <8 x i1> %v45, <8 x i32> %v44, <8 x i32> zeroinitializer
  %v47 = and i64 0, 3
  %v48 = getelementptr inbounds i8, ptr @g0, i64 %v47
  %v49 = trunc i32 %p3 to i8
  store i8 %v49, ptr %v48, align 1
  %v50 = sext i32 %p0 to i64
  %v51 = add i64 3, %v50
  %v52 = and i64 %v51, 31
  %v53 = getelementptr inbounds i32, ptr @g1, i64 %v52
  %v54 = load i32, ptr %v53, align 4
  %v55 = trunc i16 %p4 to i1
  br i1 %v55, label %b56, label %b57

b56:                                              ; preds = %entry
  %v59 = icmp slt i32 %v54, %p3
  %v60 = select i1 %v59, i32 %v54, i32 -1
  %v61 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 2), align 16
  store i32 %p3, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 5), align 4
  br label %b58

b57:                                              ; preds = %entry
  %v62 = zext i8 %v49 to i32
  %v63 = insertelement <4 x i32> poison, i32 %v62, i32 0
  %v64 = shufflevector <4 x i32> %v63, <4 x i32> poison, <4 x i32> zeroinitializer
  %v65 = add <4 x i32> %v64, <i32 -2147483648, i32 2147483647, i32 2, i32 -2147483648>
  %v66 = or <4 x i32> <i32 2147483647, i32 -1, i32 -1934707776, i32 1024>, %v65
  %v67 = urem i16 %p4, 100
  %v68 = and i64 %v50, 31
  %v69 = getelementptr inbounds i32, ptr @g1, i64 %v68
  store i32 %v62, ptr %v69, align 4
  %v70 = udiv i8 %v49, 16
  br label %b58

b58:                                              ; preds = %b57, %b56
  %v71 = phi i128 [ 9223372036854775807, %b56 ], [ -9223372036854775808, %b57 ]
  %v72 = call i64 @f0(<8 x i32> %v46, i8 %v49, i64 %v50, <8 x i32> %v44, i32 %v41)
  %v73 = and i64 %v50, 3
  %v74 = getelementptr inbounds i8, ptr @g0, i64 %v73
  store i8 %v49, ptr %v74, align 1
  %v75 = xor i64 %v50, 0
  %v76 = and i64 %v72, 3
  %v77 = getelementptr inbounds i1, ptr @g4, i64 %v76
  store i1 %v55, ptr %v77, align 1
  br i1 %v55, label %b78, label %b79

b78:                                              ; preds = %b58
  %v81 = xor i64 18014398509481984, %v75
  %v82 = call i64 @f0(<8 x i32> %v46, i8 %v49, i64 %v72, <8 x i32> %v46, i32 %p3)
  br label %b80

b79:                                              ; preds = %b58
  %v83 = icmp slt i16 -1, %p4
  %v84 = select i1 %v83, i16 %p4, i16 %p4
  br label %b80

b80:                                              ; preds = %b79, %b78
  %v85 = phi i64 [ %v82, %b78 ], [ %v72, %b79 ]
  %v86 = phi i64 [ %v75, %b78 ], [ %v75, %b79 ]
  %v87 = phi i64 [ %v82, %b78 ], [ %v51, %b79 ]
  %v88 = trunc i128 %p2 to i8
  %v89 = insertelement <32 x i8> poison, i8 %v88, i32 0
  %v90 = shufflevector <32 x i8> %v89, <32 x i8> poison, <32 x i32> zeroinitializer
  %v91 = add <32 x i8> %v90, <i8 -128, i8 -1, i8 -110, i8 0, i8 -128, i8 -128, i8 1, i8 127, i8 2, i8 -128, i8 -128, i8 -19, i8 -128, i8 2, i8 127, i8 59, i8 -128, i8 -128, i8 1, i8 -1, i8 -128, i8 3, i8 3, i8 0, i8 127, i8 -128, i8 -128, i8 109, i8 127, i8 -1, i8 -128, i8 127>
  %v92 = and <32 x i8> %v91, %v91
  %v93 = call <8 x i32> @llvm.bswap.v8i32(<8 x i32> %v44)
  %v94 = and i64 -1, 15
  %v95 = getelementptr inbounds <4 x i16>, ptr @g2, i64 %v94
  %v96 = trunc i64 %v87 to i16
  %v97 = insertelement <4 x i16> poison, i16 %v96, i32 0
  %v98 = shufflevector <4 x i16> %v97, <4 x i16> poison, <4 x i32> zeroinitializer
  %v99 = add <4 x i16> %v98, zeroinitializer
  store <4 x i16> %v99, ptr %v95, align 8
  %v100 = sext i16 %v96 to i64
  %v101 = insertelement <4 x i64> poison, i64 %v100, i32 0
  %v102 = shufflevector <4 x i64> %v101, <4 x i64> poison, <4 x i32> zeroinitializer
  %v103 = add <4 x i64> %v102, splat (i64 -1)
  %v104 = add <4 x i64> %v103, %v103
  %v105 = trunc i64 %v75 to i8
  %v106 = insertelement <8 x i8> poison, i8 %v105, i32 0
  %v107 = shufflevector <8 x i8> %v106, <8 x i8> poison, <8 x i32> zeroinitializer
  %v108 = add <8 x i8> %v107, <i8 32, i8 -128, i8 127, i8 64, i8 -128, i8 -128, i8 -1, i8 -1>
  %v109 = or <8 x i8> %v108, %v108
  %v110 = add i16 %v96, %p4
  %v111 = trunc i64 %v72 to i16
  %v112 = insertelement <16 x i16> poison, i16 %v111, i32 0
  %v113 = shufflevector <16 x i16> %v112, <16 x i16> poison, <16 x i32> zeroinitializer
  %v114 = add <16 x i16> %v113, <i16 2048, i16 -1, i16 32767, i16 3, i16 -1, i16 -32768, i16 0, i16 32, i16 32767, i16 0, i16 -32768, i16 -32768, i16 128, i16 -1, i16 32767, i16 -32768>
  %v115 = icmp slt <16 x i16> %v114, %v114
  %v116 = select <16 x i1> %v115, <16 x i16> %v114, <16 x i16> %v114
  %v117 = icmp sle i16 -11858, %p4
  %v118 = select i1 %v117, <16 x i16> %v116, <16 x i16> %v116
  %v119 = icmp sgt i32 %v54, %v41
  %v120 = select i1 %v119, i32 %p3, i32 %v41
  %v121 = and i64 %v100, 3
  %v122 = getelementptr inbounds i1, ptr @g4, i64 %v121
  store i1 %v119, ptr %v122, align 1
  %v123 = zext i32 %v41 to i64
  %v124 = insertelement <4 x i16> %v99, i16 %v96, i32 0
  %v125 = trunc i32 %v120 to i16
  %v126 = insertelement <8 x i16> poison, i16 %v125, i32 0
  %v127 = shufflevector <8 x i16> %v126, <8 x i16> poison, <8 x i32> zeroinitializer
  %v128 = add <8 x i16> %v127, <i16 32767, i16 -32768, i16 -13776, i16 -21010, i16 3, i16 -15721, i16 32767, i16 -1>
  %v129 = or <8 x i16> %v128, splat (i16 1)
  %v130 = udiv <8 x i16> %v128, %v129
  %v131 = icmp sle i32 %p3, %v54
  %v132 = urem i128 %v71, 10
  %v133 = add i16 %v125, %v96
  %v134 = mul <32 x i8> %v92, %v91
  %v135 = and i64 -1, 15
  switch i64 %v135, label %b137 [
    i64 15, label %b138
    i64 0, label %b139
  ]

b138:                                             ; preds = %b80
  %v141 = sub i32 %v54, %v41
  %v142 = icmp ne i64 %v87, %v86
  br label %b136

b139:                                             ; preds = %b80
  %v143 = mul <16 x i16> %v116, %v114
  br label %b136

b137:                                             ; preds = %b80
  store i8 %v49, ptr @g0, align 1
  br label %b136

b136:                                             ; preds = %b137, %b139, %b138
  %v144 = phi i32 [ %v141, %b138 ], [ %v54, %b139 ], [ %v41, %b137 ]
  %v145 = phi i1 [ %v119, %b138 ], [ %v117, %b139 ], [ %v131, %b137 ]
  %v146 = sub i32 %v120, %v41
  %v147 = and <4 x i64> %v104, %v104
  %v148 = sub i32 %v41, %v146
  %v149 = call i64 @llvm.cttz.i64(i64 %v123, i1 false)
  %v150 = and i8 %v49, 7
  %v151 = shl i8 %v105, %v150
  %v152 = and i32 %v144, 31
  %v153 = shl i32 %v148, %v152
  %v154 = or i64 %v149, 1
  %v155 = udiv i64 %v149, %v154
  %v156 = icmp ugt i32 %v146, %v148
  %v157 = select i1 %v156, i32 %v146, i32 8
  %v158 = and i64 %v100, 15
  switch i64 %v158, label %b160 [
    i64 5, label %b161
    i64 12, label %b161
    i64 1, label %b161
    i64 15, label %b161
  ]

b161:                                             ; preds = %b136, %b136, %b136, %b136
  %v162 = and i16 %v133, 15
  %v163 = shl i16 %v125, %v162
  %v164 = mul i64 %v149, %v149
  br label %b159

b160:                                             ; preds = %b136
  %v165 = call i32 @llvm.smin.i32(i32 -2147483648, i32 -1)
  store <4 x i16> <i16 2, i16 32767, i16 -1, i16 -32768>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 10), align 8
  %v166 = lshr i64 %v100, 2
  %v167 = lshr i64 %v75, 2
  %v168 = add nuw nsw i64 %v166, %v167
  %v169 = sub nsw i64 %v166, %v167
  br label %b159

b159:                                             ; preds = %b160, %b161
  %v170 = phi i16 [ %v125, %b161 ], [ %v133, %b160 ]
  %v171 = icmp eq i16 -32768, %v133
  br i1 %v171, label %b172, label %b173

b172:                                             ; preds = %b159
  %v175 = and i64 %v155, 15
  %v176 = getelementptr inbounds <4 x i16>, ptr @g2, i64 %v175
  %v177 = load <4 x i16>, ptr %v176, align 8
  br label %b174

b173:                                             ; preds = %b159
  %v178 = and i64 %v155, 31
  %v179 = getelementptr inbounds i32, ptr @g1, i64 %v178
  store i32 %v157, ptr %v179, align 4
  %v180 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 5), align 16
  store i32 -1, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 28), align 4
  %v181 = and i64 %v50, 7
  %v182 = getelementptr inbounds i128, ptr @g3, i64 %v181
  store i128 %p2, ptr %v182, align 16
  br label %b174

b174:                                             ; preds = %b173, %b172
  %v183 = phi <4 x i16> [ %v124, %b172 ], [ %v124, %b173 ]
  %v184 = call i32 @llvm.cttz.i32(i32 %v157, i1 false)
  %v185 = add <8 x i8> %v109, %v108
  %v188 = and i8 %v88, 7
  %v189 = or i8 %v188, 1
  %v190 = mul i8 %v189, 1
  br label %b186

b186:                                             ; preds = %b186, %b174
  %i191 = phi i8 [ 0, %b174 ], [ %v204, %b186 ]
  %c192 = phi <8 x i8> [ %v185, %b174 ], [ %v185, %b186 ]
  %c193 = phi i16 [ %v125, %b174 ], [ 32767, %b186 ]
  %c194 = phi i1 [ %v171, %b174 ], [ %c194, %b186 ]
  %c195 = phi i32 [ 2147483647, %b174 ], [ %v153, %b186 ]
  %v196 = icmp ugt i64 %v100, %v87
  %v197 = select i1 %v196, i8 %i191, i8 %v105
  %v198 = icmp ne i32 %c195, %c195
  %v199 = and i64 %v123, 15
  %v200 = getelementptr inbounds <4 x i16>, ptr @g2, i64 %v199
  %v201 = load <4 x i16>, ptr %v200, align 8
  %v202 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 7), align 16
  %v203 = mul <2 x i64> %p1, %p1
  %v204 = add i8 %i191, 1
  %v205 = icmp ne i8 %v204, %v190
  br i1 %v205, label %b186, label %b187

b187:                                             ; preds = %b186
  %v206 = phi <2 x i64> [ zeroinitializer, %b186 ]
  %v207 = phi i8 [ %i191, %b186 ]
  %v208 = mul <4 x i64> %v147, %v147
  %v209 = trunc i64 %v85 to i32
  %v210 = insertelement <3 x i32> poison, i32 %v209, i32 0
  %v211 = shufflevector <3 x i32> %v210, <3 x i32> poison, <3 x i32> zeroinitializer
  %v212 = add <3 x i32> %v211, <i32 16384, i32 2147483647, i32 -2147483648>
  %v213 = and <3 x i32> %v212, splat (i32 31)
  %v214 = shl <3 x i32> %v212, %v213
  %v215 = add <32 x i8> %v91, %v134
  %v216 = sext i1 %v156 to i8
  %v217 = insertelement <16 x i8> poison, i8 %v216, i32 0
  %v218 = shufflevector <16 x i8> %v217, <16 x i8> poison, <16 x i32> zeroinitializer
  %v219 = add <16 x i8> %v218, <i8 -1, i8 -1, i8 -128, i8 -55, i8 1, i8 127, i8 127, i8 77, i8 -107, i8 4, i8 -1, i8 -1, i8 -1, i8 127, i8 -1, i8 3>
  %v220 = sext <16 x i8> %v219 to <16 x i16>
  ret i64 %v100
}

define i8 @f2(<8 x i16> %p0, i1 %p1) {
entry:
  %v221 = zext i1 %p1 to i32
  %v222 = sext i1 %p1 to i64
  %v223 = insertelement <2 x i64> poison, i64 %v222, i32 0
  %v224 = shufflevector <2 x i64> %v223, <2 x i64> poison, <2 x i32> zeroinitializer
  %v225 = add <2 x i64> %v224, <i64 131072, i64 9223372036854775807>
  %v226 = sext i1 %p1 to i128
  %v227 = sext i1 %p1 to i16
  %v228 = call i64 @f1(i32 %v221, <2 x i64> %v225, i128 %v226, i32 %v221, i16 %v227)
  br i1 %p1, label %b229, label %b230

b229:                                             ; preds = %entry
  %v232 = mul i128 %v226, -1
  %v233 = and i64 9223372036854775807, 15
  %v234 = getelementptr inbounds <4 x i16>, ptr @g2, i64 %v233
  %v235 = load <4 x i16>, ptr %v234, align 8
  %v236 = and i64 %v222, 31
  %v237 = getelementptr inbounds i32, ptr @g1, i64 %v236
  %v238 = load i32, ptr %v237, align 4
  %v239 = trunc i64 %v222 to i8
  %v240 = call i8 @llvm.umax.i8(i8 -128, i8 %v239)
  %v241 = icmp slt i32 %v221, %v221
  %v242 = select i1 %v241, i32 2, i32 %v221
  br label %b231

b230:                                             ; preds = %entry
  %v243 = and i64 %v222, 31
  %v244 = getelementptr inbounds i32, ptr @g1, i64 %v243
  %v245 = load i32, ptr %v244, align 4
  %v246 = trunc i32 %v221 to i16
  %v247 = add i128 %v226, %v226
  %v248 = icmp ugt i32 %v245, %v221
  %v249 = select i1 %v248, i32 %v221, i32 %v245
  %v250 = icmp slt i128 %v226, %v226
  %v251 = select i1 %v250, i128 %v247, i128 %v226
  br label %b231

b231:                                             ; preds = %b230, %b229
  %v252 = phi <4 x i16> [ %v235, %b229 ], [ <i16 32767, i16 32767, i16 -32768, i16 -32768>, %b230 ]
  %v253 = phi i128 [ 1, %b229 ], [ %v247, %b230 ]
  %v254 = phi i1 [ %v241, %b229 ], [ %p1, %b230 ]
  %v255 = and i64 %v222, 3
  %v256 = getelementptr inbounds i8, ptr @g0, i64 %v255
  %v257 = load i8, ptr %v256, align 1
  %v258 = icmp uge i8 %v257, %v257
  %v259 = select i1 %v258, i16 3, i16 %v227
  %v260 = sub i64 %v228, %v228
  %v261 = zext i16 %v259 to i32
  %v262 = call i16 @llvm.bitreverse.i16(i16 %v259)
  %v263 = and i64 %v222, 3
  %v264 = getelementptr inbounds i8, ptr @g0, i64 %v263
  %v265 = load i8, ptr %v264, align 1
  %v266 = call i64 @f1(i32 %v261, <2 x i64> %v225, i128 %v226, i32 %v261, i16 %v262)
  %v267 = icmp uge i16 %v227, -23045
  %v268 = sext i1 %v258 to i32
  %v269 = insertelement <3 x i32> poison, i32 %v268, i32 0
  %v270 = shufflevector <3 x i32> %v269, <3 x i32> poison, <3 x i32> zeroinitializer
  %v271 = add <3 x i32> %v270, <i32 1, i32 1, i32 -1>
  %v272 = select i1 %v267, <3 x i32> %v271, <3 x i32> <i32 -1, i32 -13751848, i32 1573163556>
  %v273 = add i64 %v260, %v266
  %v274 = and i64 %v228, 31
  %v275 = getelementptr inbounds i32, ptr @g1, i64 %v274
  store i32 %v261, ptr %v275, align 4
  %v276 = and i64 576460752303423488, 63
  %v277 = lshr i64 %v228, %v276
  %v278 = and i64 %v273, 3
  %v279 = getelementptr inbounds i8, ptr @g0, i64 %v278
  %v280 = load i8, ptr %v279, align 1
  %v281 = xor i32 %v261, %v268
  %v282 = icmp sge i64 %v260, 9223372036854775807
  %v283 = and i64 %v266, 31
  %v284 = getelementptr inbounds i32, ptr @g1, i64 %v283
  store i32 %v281, ptr %v284, align 4
  %v285 = add i64 %v260, %v277
  %v286 = xor i16 %v259, %v262
  %v287 = and i64 %v273, 7
  %v288 = getelementptr inbounds i128, ptr @g3, i64 %v287
  %v289 = load i128, ptr %v288, align 16
  br label %b290

b290:                                             ; preds = %b317, %b231
  %i292 = phi i64 [ 0, %b231 ], [ %v350, %b317 ]
  %c293 = phi i32 [ %v261, %b231 ], [ %v281, %b317 ]
  %v294 = and i128 %v253, 127
  %v295 = lshr i128 %v289, %v294
  br i1 %v282, label %b296, label %b298

b296:                                             ; preds = %b290
  br i1 %v254, label %b299, label %b301

b299:                                             ; preds = %b296
  %v302 = or i8 %v257, 1
  %v303 = urem i8 %v257, %v302
  %v304 = and i32 %v221, 31
  %v305 = ashr i32 %v268, %v304
  %v306 = call i64 @llvm.abs.i64(i64 %v285, i1 false)
  %v307 = and i128 %v253, %v289
  br label %b301

b301:                                             ; preds = %b299, %b296
  %v308 = phi i32 [ %v281, %b296 ], [ %v305, %b299 ]
  %v309 = phi i8 [ %v280, %b296 ], [ %v280, %b299 ]
  %v310 = and i64 %v273, 31
  %v311 = getelementptr inbounds i32, ptr @g1, i64 %v310
  %v312 = load i32, ptr %v311, align 4
  br label %b298

b298:                                             ; preds = %b301, %b290
  %v313 = phi i32 [ %v281, %b290 ], [ %v312, %b301 ]
  %v314 = and i64 -4299566383413811765, 7
  %v315 = getelementptr inbounds i128, ptr @g3, i64 %v314
  store i128 %v289, ptr %v315, align 16
  %v316 = and i64 %v228, 15
  switch i64 %v316, label %b318 [
    i64 11, label %b319
    i64 3, label %b320
    i64 9, label %b321
  ]

b319:                                             ; preds = %b298
  br i1 %p1, label %b322, label %b323

b322:                                             ; preds = %b319
  %v325 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %v273, i64 %v228)
  %v326 = extractvalue { i64, i1 } %v325, 0
  %v327 = extractvalue { i64, i1 } %v325, 1
  br label %b324

b323:                                             ; preds = %b319
  %v328 = and i64 %v273, 3
  %v329 = getelementptr inbounds i1, ptr @g4, i64 %v328
  %v330 = load i1, ptr %v329, align 1
  %v331 = zext i8 %v257 to i32
  %v332 = insertelement <8 x i32> poison, i32 %v331, i32 0
  %v333 = shufflevector <8 x i32> %v332, <8 x i32> poison, <8 x i32> zeroinitializer
  %v334 = add <8 x i32> %v333, <i32 2, i32 33554432, i32 1, i32 -1, i32 -2147483648, i32 -2147483648, i32 2, i32 524288>
  %v335 = icmp slt <8 x i32> %v334, %v334
  %v336 = and i64 %v273, 7
  %v337 = getelementptr inbounds i128, ptr @g3, i64 %v336
  %v338 = load i128, ptr %v337, align 16
  %v339 = add i64 %v273, %v285
  %v340 = mul i8 %v257, %v265
  br label %b324

b324:                                             ; preds = %b323, %b322
  %v341 = phi i64 [ %v326, %b322 ], [ %i292, %b323 ]
  %v342 = phi i64 [ %v326, %b322 ], [ %v285, %b323 ]
  %v343 = phi i1 [ %v282, %b322 ], [ %v267, %b323 ]
  %v344 = sub i32 %v221, %c293
  %v345 = and i64 %v342, 7
  %v346 = getelementptr inbounds i128, ptr @g3, i64 %v345
  %v347 = load i128, ptr %v346, align 16
  br label %b317

b320:                                             ; preds = %b298
  br label %b317

b321:                                             ; preds = %b298
  %v348 = call i64 @llvm.vector.reduce.smin.v2i64(<2 x i64> %v225)
  br label %b317

b318:                                             ; preds = %b298
  br label %b317

b317:                                             ; preds = %b318, %b321, %b320, %b324
  %v349 = phi i64 [ %v342, %b324 ], [ %v285, %b320 ], [ %i292, %b321 ], [ %i292, %b318 ]
  %v350 = add i64 %i292, 3
  %v351 = icmp ne i64 %v350, 93
  br i1 %v351, label %b290, label %b291

b291:                                             ; preds = %b317
  %v352 = phi i64 [ %v349, %b317 ]
  %v353 = phi i128 [ %v289, %b317 ]
  %v354 = icmp ult i32 %v261, %v261
  %v355 = select i1 %v354, i64 %v352, i64 %v285
  br i1 false, label %b356, label %b357

b356:                                             ; preds = %b291
  br label %b358

b357:                                             ; preds = %b291
  %v359 = or i16 %v286, 1
  %v360 = udiv i16 %v259, %v359
  br label %b358

b358:                                             ; preds = %b357, %b356
  %v361 = phi i16 [ %v259, %b356 ], [ %v262, %b357 ]
  br i1 %v258, label %b362, label %b364

b362:                                             ; preds = %b358
  %v365 = mul i16 %v259, %v227
  br label %b364

b364:                                             ; preds = %b362, %b358
  %v366 = phi i16 [ %v262, %b358 ], [ %v365, %b362 ]
  %v367 = phi i16 [ %v262, %b358 ], [ %v365, %b362 ]
  ret i8 %v265
}

; Function Attrs: noinline
define i16 @f3(<3 x i32> %p0, i32 %p1, i8 %p2, i32 %p3, <3 x i32> %p4, i128 %p5) #1 {
entry:
  %v368 = trunc i32 %p3 to i16
  %v369 = sub i16 %v368, %v368
  %v370 = lshr i128 %p5, 2
  %v371 = lshr i128 3, 2
  %v372 = add nuw i128 %v370, %v371
  %v373 = sub nsw i128 %v370, %v371
  %v374 = sext i32 %p3 to i64
  %v375 = and i64 %v374, -9223372036854775808
  %v376 = and i64 %v374, 3
  %v377 = getelementptr inbounds i1, ptr @g4, i64 %v376
  %v378 = load i1, ptr %v377, align 1
  br label %b379

b379:                                             ; preds = %b379, %entry
  %i381 = phi i16 [ 0, %entry ], [ %v397, %b379 ]
  %c382 = phi i32 [ %p1, %entry ], [ 128, %b379 ]
  %c383 = phi i16 [ %v369, %entry ], [ %c383, %b379 ]
  %c384 = phi i64 [ %v374, %entry ], [ %c384, %b379 ]
  %v385 = lshr i64 %c384, 2
  %v386 = lshr i64 %c384, 2
  %v387 = add nsw i64 %v385, %v386
  %v388 = sub nsw i64 %v385, %v386
  %v389 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 9), align 4
  %v390 = call i32 @llvm.bitreverse.i32(i32 %v389)
  %v391 = trunc i16 %i381 to i8
  %v392 = insertelement <16 x i8> poison, i8 %v391, i32 0
  %v393 = shufflevector <16 x i8> %v392, <16 x i8> poison, <16 x i32> zeroinitializer
  %v394 = add <16 x i8> %v393, zeroinitializer
  %v395 = sub <16 x i8> %v394, %v394
  %v396 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 11), align 4
  %v397 = add i16 %i381, 3
  %v398 = icmp ne i16 %v397, 51
  br i1 %v398, label %b379, label %b380

b380:                                             ; preds = %b379
  %v399 = phi i32 [ %v389, %b379 ]
  %v400 = phi i32 [ %v390, %b379 ]
  %v401 = phi i64 [ %v388, %b379 ]
  %v402 = and i64 %v374, 3
  %v403 = getelementptr inbounds i8, ptr @g0, i64 %v402
  %v404 = load i8, ptr %v403, align 1
  %v405 = trunc i128 %p5 to i8
  %v406 = trunc i128 %p5 to i16
  %v407 = insertelement <4 x i16> poison, i16 %v406, i32 0
  %v408 = shufflevector <4 x i16> %v407, <4 x i16> poison, <4 x i32> zeroinitializer
  %v409 = add <4 x i16> %v408, <i16 -13625, i16 2, i16 -32768, i16 32767>
  %v410 = extractelement <4 x i16> %v409, i32 2
  %v411 = and i64 %v374, 15
  %v412 = getelementptr inbounds <4 x i16>, ptr @g2, i64 %v411
  %v413 = load <4 x i16>, ptr %v412, align 8
  %v414 = trunc i64 %v401 to i8
  %v415 = insertelement <32 x i8> poison, i8 %v414, i32 0
  %v416 = shufflevector <32 x i8> %v415, <32 x i8> poison, <32 x i32> zeroinitializer
  %v417 = add <32 x i8> %v416, <i8 127, i8 79, i8 2, i8 -128, i8 1, i8 -1, i8 2, i8 127, i8 1, i8 127, i8 -1, i8 124, i8 0, i8 1, i8 2, i8 1, i8 0, i8 -128, i8 16, i8 -1, i8 -128, i8 127, i8 77, i8 3, i8 2, i8 1, i8 -128, i8 127, i8 -128, i8 16, i8 -1, i8 127>
  %v418 = and <32 x i8> zeroinitializer, splat (i8 7)
  %v419 = ashr <32 x i8> %v417, %v418
  store i32 2147483647, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 31), align 4
  %v420 = and i64 %v401, 31
  %v421 = getelementptr inbounds i32, ptr @g1, i64 %v420
  %v422 = load i32, ptr %v421, align 4
  %v423 = xor i1 %v378, %v378
  %v424 = and i64 %v375, 31
  %v425 = getelementptr inbounds i32, ptr @g1, i64 %v424
  %v426 = load i32, ptr %v425, align 4
  %v427 = icmp eq i32 %p3, %v426
  %v428 = trunc i64 %v401 to i16
  %v429 = icmp ule i16 %v428, %v406
  %v430 = select i1 %v429, i64 %v374, i64 %v374
  %v431 = and i64 %v430, 7
  %v432 = getelementptr inbounds i128, ptr @g3, i64 %v431
  %v433 = load i128, ptr %v432, align 16
  br i1 %v429, label %b434, label %b435

b434:                                             ; preds = %b380
  %v437 = sext i1 %v423 to i16
  %v438 = insertelement <8 x i16> poison, i16 %v437, i32 0
  %v439 = shufflevector <8 x i16> %v438, <8 x i16> poison, <8 x i32> zeroinitializer
  %v440 = add <8 x i16> %v439, <i16 32767, i16 -32768, i16 -1, i16 2, i16 2, i16 0, i16 -32768, i16 8192>
  %v441 = add <8 x i16> %v440, %v440
  %v442 = and i16 %v406, 15
  %v443 = lshr i16 %v410, %v442
  %v444 = and i64 %v374, 15
  switch i64 %v444, label %b446 [
    i64 11, label %b447
    i64 0, label %b448
    i64 3, label %b447
    i64 9, label %b448
    i64 2, label %b447
    i64 1, label %b448
  ]

b447:                                             ; preds = %b434, %b434, %b434
  %v449 = lshr i32 %v400, 2
  %v450 = lshr i32 %v399, 2
  %v451 = add nsw i32 %v449, %v450
  %v452 = sub nsw i32 %v449, %v450
  br label %b445

b448:                                             ; preds = %b434, %b434, %b434
  %v453 = and i64 %v430, 31
  %v454 = getelementptr inbounds i32, ptr @g1, i64 %v453
  store i32 %v426, ptr %v454, align 4
  br label %b445

b446:                                             ; preds = %b434
  %v455 = and i64 %v374, 31
  %v456 = getelementptr inbounds i32, ptr @g1, i64 %v455
  store i32 %v399, ptr %v456, align 4
  %v457 = sub i32 %v399, %v399
  br label %b445

b445:                                             ; preds = %b446, %b448, %b447
  %v458 = phi i32 [ %v452, %b447 ], [ %v426, %b448 ], [ %v422, %b446 ]
  %v459 = phi i32 [ %v451, %b447 ], [ -2147483648, %b448 ], [ %v457, %b446 ]
  %v460 = call i8 @f2(<8 x i16> %v441, i1 %v378)
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v460, i64 4, i1 false)
  br label %b436

b435:                                             ; preds = %b380
  br i1 %v427, label %b461, label %b462

b461:                                             ; preds = %b435
  %v464 = and i64 %v401, 63
  %v465 = shl i64 %v375, %v464
  %v466 = and i64 %v465, 7
  %v467 = getelementptr inbounds i128, ptr @g3, i64 %v466
  store i128 %v372, ptr %v467, align 16
  %v468 = zext i8 %p2 to i16
  %v469 = insertelement <8 x i16> poison, i16 %v468, i32 0
  %v470 = shufflevector <8 x i16> %v469, <8 x i16> poison, <8 x i32> zeroinitializer
  %v471 = add <8 x i16> %v470, zeroinitializer
  %v472 = add <8 x i16> zeroinitializer, %v471
  %v473 = sext i8 %v405 to i32
  %v474 = insertelement <2 x i32> poison, i32 %v473, i32 0
  %v475 = shufflevector <2 x i32> %v474, <2 x i32> poison, <2 x i32> zeroinitializer
  %v476 = add <2 x i32> %v475, <i32 2147483647, i32 -1>
  %v477 = call <2 x i32> @llvm.sadd.sat.v2i32(<2 x i32> %v476, <2 x i32> <i32 1, i32 2147483647>)
  br label %b463

b462:                                             ; preds = %b435
  %v478 = sext i32 %v426 to i64
  %v479 = insertelement <4 x i64> poison, i64 %v478, i32 0
  %v480 = shufflevector <4 x i64> %v479, <4 x i64> poison, <4 x i32> zeroinitializer
  %v481 = add <4 x i64> %v480, <i64 -9223372036854775808, i64 -9223372036854775808, i64 5461569857944717003, i64 3>
  %v482 = and <4 x i64> %v481, splat (i64 63)
  %v483 = lshr <4 x i64> %v481, %v482
  br label %b463

b463:                                             ; preds = %b462, %b461
  %v484 = phi <2 x i32> [ %v476, %b461 ], [ zeroinitializer, %b462 ]
  %v485 = phi <8 x i16> [ %v472, %b461 ], [ <i16 -17763, i16 2438, i16 -1, i16 -1, i16 4096, i16 1, i16 1, i16 2048>, %b462 ]
  %v486 = phi <2 x i32> [ %v476, %b461 ], [ zeroinitializer, %b462 ]
  %v487 = or i64 %v375, %v375
  %v488 = and i64 -9223372036854775808, 15
  %v489 = getelementptr inbounds <4 x i16>, ptr @g2, i64 %v488
  %v490 = load <4 x i16>, ptr %v489, align 8
  %v491 = and i64 %v375, 15
  %v492 = getelementptr inbounds <4 x i16>, ptr @g2, i64 %v491
  store <4 x i16> %v413, ptr %v492, align 8
  %v493 = sext i32 -1 to i64
  br label %b436

b436:                                             ; preds = %b463, %b445
  %v494 = phi <8 x i16> [ %v441, %b445 ], [ %v485, %b463 ]
  %v495 = phi i32 [ %v426, %b445 ], [ %v422, %b463 ]
  %v496 = insertelement <8 x i8> poison, i8 %p2, i32 0
  %v497 = shufflevector <8 x i8> %v496, <8 x i8> poison, <8 x i32> zeroinitializer
  %v498 = add <8 x i8> %v497, <i8 127, i8 -1, i8 64, i8 2, i8 8, i8 0, i8 127, i8 0>
  %v499 = icmp sgt <8 x i8> <i8 127, i8 1, i8 2, i8 -76, i8 0, i8 0, i8 3, i8 4>, %v498
  %v500 = select <8 x i1> %v499, <8 x i8> <i8 127, i8 -1, i8 64, i8 43, i8 -1, i8 3, i8 -29, i8 -1>, <8 x i8> %v498
  %v501 = icmp ule i1 %v427, %v423
  %v502 = select i1 %v501, i1 %v429, i1 %v429
  %v503 = extractelement <3 x i32> %p0, i32 0
  %v504 = trunc i64 %v430 to i32
  %v505 = insertelement <2 x i32> poison, i32 %v504, i32 0
  %v506 = shufflevector <2 x i32> %v505, <2 x i32> poison, <2 x i32> zeroinitializer
  %v507 = add <2 x i32> %v506, <i32 1073741824, i32 1627683818>
  %v508 = sub <2 x i32> zeroinitializer, %v507
  %v509 = call i64 @llvm.bitreverse.i64(i64 %v374)
  %v510 = and i64 -9223372036854775808, 3
  %v511 = getelementptr inbounds i1, ptr @g4, i64 %v510
  store i1 %v429, ptr %v511, align 1
  br label %b512

b512:                                             ; preds = %b512, %b436
  %i514 = phi i64 [ 0, %b436 ], [ %v518, %b512 ]
  %c515 = phi i32 [ 1506581973, %b436 ], [ -2147483648, %b512 ]
  %c516 = phi i32 [ %v503, %b436 ], [ %v422, %b512 ]
  %v517 = sub i16 %v428, %v406
  %v518 = add i64 %i514, 1
  %v519 = icmp ult i64 %v518, 27
  br i1 %v519, label %b512, label %b513

b513:                                             ; preds = %b512
  %v520 = phi i64 [ %v430, %b512 ]
  %v521 = phi i32 [ %c516, %b512 ]
  %v522 = phi i32 [ %v504, %b512 ]
  %v523 = sext i16 %v368 to i32
  %v524 = insertelement <8 x i32> poison, i32 %v523, i32 0
  %v525 = shufflevector <8 x i32> %v524, <8 x i32> poison, <8 x i32> zeroinitializer
  %v526 = add <8 x i32> %v525, zeroinitializer
  %v527 = xor <8 x i32> %v526, %v526
  %v528 = xor i1 %v502, %v501
  %v529 = call i64 @f0(<8 x i32> %v526, i8 %v414, i64 %v401, <8 x i32> %v527, i32 %v522)
  %v530 = add <8 x i8> %v498, %v500
  br i1 %v502, label %b531, label %b532

b531:                                             ; preds = %b513
  %v534 = and i64 %v509, 3
  %v535 = getelementptr inbounds i8, ptr @g0, i64 %v534
  %v536 = load i8, ptr %v535, align 1
  %v537 = call <2 x i32> @llvm.fshl.v2i32(<2 x i32> %v508, <2 x i32> %v508, <2 x i32> %v507)
  %v538 = icmp ne i8 %v405, -128
  %v539 = and i64 %v520, 31
  %v540 = getelementptr inbounds i32, ptr @g1, i64 %v539
  store i32 3, ptr %v540, align 4
  %v541 = or i128 %v373, %v373
  br label %b533

b532:                                             ; preds = %b513
  %v542 = and i64 -9223372036854775808, 7
  %v543 = getelementptr inbounds i128, ptr @g3, i64 %v542
  %v544 = load i128, ptr %v543, align 16
  %v545 = icmp sle <4 x i16> %v409, %v413
  %v546 = select <4 x i1> %v545, <4 x i16> <i16 32767, i16 -32768, i16 32767, i16 -32768>, <4 x i16> %v413
  %v547 = and i32 %v399, 31
  %v548 = shl i32 %v504, %v547
  br label %b533

b533:                                             ; preds = %b532, %b531
  %v549 = phi i8 [ %v414, %b531 ], [ %v405, %b532 ]
  %v550 = phi i128 [ %v541, %b531 ], [ %v433, %b532 ]
  %v551 = phi <2 x i32> [ %v537, %b531 ], [ %v508, %b532 ]
  store i32 2147483647, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 2), align 4
  %v552 = call i1 @llvm.cttz.i1(i1 %v501, i1 false)
  %v553 = trunc i128 -1 to i32
  %v554 = insertelement <2 x i64> poison, i64 %v375, i32 0
  %v555 = shufflevector <2 x i64> %v554, <2 x i64> poison, <2 x i32> zeroinitializer
  %v556 = add <2 x i64> %v555, <i64 3, i64 -393978890453822486>
  %v557 = call i64 @f1(i32 %v553, <2 x i64> %v556, i128 %v372, i32 %v522, i16 %v428)
  ret i16 9489
}

; Function Attrs: noinline
define <32 x i8> @f4() #1 {
entry:
  %v558 = and i64 9223372036854775807, 7
  %v559 = getelementptr inbounds i128, ptr @g3, i64 %v558
  %v560 = load i128, ptr %v559, align 16
  %v561 = trunc i128 %v560 to i16
  %v562 = insertelement <16 x i16> poison, i16 %v561, i32 0
  %v563 = shufflevector <16 x i16> %v562, <16 x i16> poison, <16 x i32> zeroinitializer
  %v564 = add <16 x i16> %v563, <i16 -32768, i16 2048, i16 -1, i16 -32768, i16 2048, i16 32767, i16 16, i16 2, i16 -1, i16 -759, i16 16, i16 32767, i16 1, i16 -32768, i16 -32768, i16 0>
  %v565 = icmp sge <16 x i16> %v564, %v564
  %v566 = trunc i128 %v560 to i32
  %v567 = insertelement <2 x i32> poison, i32 %v566, i32 0
  %v568 = shufflevector <2 x i32> %v567, <2 x i32> poison, <2 x i32> zeroinitializer
  %v569 = add <2 x i32> %v568, <i32 0, i32 65536>
  %v570 = and <2 x i32> %v569, splat (i32 31)
  %v571 = ashr <2 x i32> %v569, %v570
  br i1 false, label %b572, label %b573

b572:                                             ; preds = %entry
  %v575 = trunc i128 %v560 to i32
  %v576 = insertelement <8 x i32> poison, i32 %v575, i32 0
  %v577 = shufflevector <8 x i32> %v576, <8 x i32> poison, <8 x i32> zeroinitializer
  %v578 = add <8 x i32> %v577, <i32 -1, i32 2147483647, i32 1, i32 -1, i32 -2147483648, i32 262144, i32 2147483647, i32 1>
  %v579 = call <8 x i32> @llvm.abs.v8i32(<8 x i32> %v578, i1 false)
  %v580 = icmp slt i16 %v561, %v561
  %v581 = zext i1 %v580 to i64
  %v582 = icmp sgt i64 %v581, -1
  %v583 = select i1 %v582, i32 %v575, i32 %v566
  %v584 = trunc i64 %v581 to i8
  %v585 = trunc i32 %v583 to i16
  %v586 = insertelement <4 x i16> poison, i16 %v585, i32 0
  %v587 = shufflevector <4 x i16> %v586, <4 x i16> poison, <4 x i32> zeroinitializer
  %v588 = add <4 x i16> %v587, <i16 0, i16 -32768, i16 32767, i16 8>
  %v589 = and <4 x i16> %v588, splat (i16 15)
  %v590 = ashr <4 x i16> %v588, %v589
  br label %b574

b573:                                             ; preds = %entry
  %v591 = zext i32 %v566 to i64
  %v592 = and i64 %v591, 3
  %v593 = getelementptr inbounds i1, ptr @g4, i64 %v592
  %v594 = load i1, ptr %v593, align 1
  store i8 1, ptr @g0, align 1
  br i1 %v594, label %b595, label %b596

b595:                                             ; preds = %b573
  %v598 = and i64 %v591, 3
  %v599 = getelementptr inbounds i8, ptr @g0, i64 %v598
  %v600 = load i8, ptr %v599, align 1
  br label %b597

b596:                                             ; preds = %b573
  %v601 = trunc i32 %v566 to i8
  %v602 = insertelement <8 x i8> poison, i8 %v601, i32 0
  %v603 = shufflevector <8 x i8> %v602, <8 x i8> poison, <8 x i32> zeroinitializer
  %v604 = add <8 x i8> %v603, <i8 4, i8 27, i8 -37, i8 127, i8 -128, i8 -128, i8 8, i8 -1>
  %v605 = sub <8 x i8> %v604, <i8 0, i8 -118, i8 2, i8 32, i8 16, i8 127, i8 3, i8 -57>
  %v606 = and i64 %v591, 3
  %v607 = getelementptr inbounds i1, ptr @g4, i64 %v606
  %v608 = load i1, ptr %v607, align 1
  %v609 = and i64 %v591, 31
  %v610 = getelementptr inbounds i32, ptr @g1, i64 %v609
  %v611 = load i32, ptr %v610, align 4
  %v612 = or i32 %v566, %v611
  %v613 = sub i32 %v611, %v612
  br label %b597

b597:                                             ; preds = %b596, %b595
  %v614 = phi i8 [ %v600, %b595 ], [ %v601, %b596 ]
  %v615 = phi i8 [ %v600, %b595 ], [ %v601, %b596 ]
  %v616 = phi i8 [ %v600, %b595 ], [ %v601, %b596 ]
  %v617 = and i64 %v591, 7
  %v618 = getelementptr inbounds i128, ptr @g3, i64 %v617
  store i128 %v560, ptr %v618, align 16
  %v619 = sext i8 %v615 to i32
  %v620 = insertelement <8 x i32> poison, i32 %v619, i32 0
  %v621 = shufflevector <8 x i32> %v620, <8 x i32> poison, <8 x i32> zeroinitializer
  %v622 = add <8 x i32> %v621, <i32 -1, i32 -2147483648, i32 -2147483648, i32 3, i32 -1, i32 -1, i32 2147483647, i32 1>
  %v623 = call i64 @f0(<8 x i32> <i32 4, i32 0, i32 2147483647, i32 2147483647, i32 656152941, i32 0, i32 -1, i32 1>, i8 %v615, i64 %v591, <8 x i32> %v622, i32 %v619)
  br label %b574

b574:                                             ; preds = %b597, %b572
  %v624 = phi <4 x i16> [ %v590, %b572 ], [ <i16 4184, i16 -1, i16 1, i16 1>, %b597 ]
  %v625 = and i16 %v561, 15
  switch i16 %v625, label %b627 [
    i16 0, label %b628
    i16 6, label %b629
    i16 12, label %b630
    i16 7, label %b631
  ]

b628:                                             ; preds = %b574
  %v632 = sext i32 %v566 to i64
  %v633 = insertelement <2 x i64> poison, i64 %v632, i32 0
  %v634 = shufflevector <2 x i64> %v633, <2 x i64> poison, <2 x i32> zeroinitializer
  %v635 = add <2 x i64> %v634, <i64 9223372036854775807, i64 -3088092289636737664>
  %v636 = call <2 x i64> @llvm.bitreverse.v2i64(<2 x i64> %v635)
  %v637 = xor <2 x i32> %v569, %v571
  br label %b626

b629:                                             ; preds = %b574
  %v638 = trunc i32 %v566 to i8
  %v639 = insertelement <8 x i8> poison, i8 %v638, i32 0
  %v640 = shufflevector <8 x i8> %v639, <8 x i8> poison, <8 x i32> zeroinitializer
  %v641 = add <8 x i8> %v640, <i8 -1, i8 -1, i8 -1, i8 95, i8 127, i8 127, i8 32, i8 127>
  %v642 = shufflevector <8 x i8> <i8 8, i8 32, i8 127, i8 55, i8 1, i8 127, i8 1, i8 64>, <8 x i8> %v641, <8 x i32> <i32 0, i32 9, i32 2, i32 11, i32 4, i32 13, i32 6, i32 15>
  %v643 = trunc i128 %v560 to i8
  %v644 = insertelement <16 x i8> poison, i8 %v643, i32 0
  %v645 = shufflevector <16 x i8> %v644, <16 x i8> poison, <16 x i32> zeroinitializer
  %v646 = add <16 x i8> %v645, <i8 127, i8 127, i8 -1, i8 127, i8 2, i8 3, i8 -128, i8 127, i8 127, i8 -1, i8 2, i8 1, i8 32, i8 -1, i8 -3, i8 127>
  %v647 = shufflevector <16 x i8> %v646, <16 x i8> %v646, <16 x i32> <i32 0, i32 16, i32 1, i32 17, i32 2, i32 18, i32 3, i32 19, i32 4, i32 20, i32 5, i32 21, i32 6, i32 22, i32 7, i32 23>
  br label %b626

b630:                                             ; preds = %b574
  %v648 = trunc i32 %v566 to i16
  %v649 = or i32 %v566, %v566
  br label %b626

b631:                                             ; preds = %b574
  %v650 = sub i32 %v566, %v566
  br label %b626

b627:                                             ; preds = %b574
  %v651 = trunc i32 %v566 to i8
  %v652 = mul i8 %v651, %v651
  br label %b626

b626:                                             ; preds = %b627, %b631, %b630, %b629, %b628
  %v653 = phi i64 [ %v632, %b628 ], [ -1, %b629 ], [ 6826307649079091112, %b630 ], [ 1024, %b631 ], [ 9223372036854775807, %b627 ]
  %v654 = trunc i32 %v566 to i8
  %v655 = insertelement <32 x i8> poison, i8 %v654, i32 0
  %v656 = shufflevector <32 x i8> %v655, <32 x i8> poison, <32 x i32> zeroinitializer
  %v657 = add <32 x i8> %v656, zeroinitializer
  ret <32 x i8> %v657
}

define i32 @main() {
entry:
  %v658 = call i64 @f0(<8 x i32> <i32 1, i32 -1, i32 -1, i32 -2147483648, i32 -2147483648, i32 -2147483648, i32 2147483647, i32 2147483647>, i8 2, i64 9223372036854775807, <8 x i32> <i32 2147483647, i32 -2147483648, i32 32, i32 -2147483648, i32 2147483647, i32 1, i32 0, i32 819815653>, i32 2147483647)
  %v659 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v660 = mul i64 %v659, 6364136223846793005
  %v661 = xor i64 %v660, %v658
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v661)
  %v662 = call i64 @f1(i32 1, <2 x i64> <i64 3222846456596309930, i64 2436764807593877254>, i128 9223372036854775807, i32 16384, i16 3)
  %v663 = call i64 @llvm.fshl.i64(i64 %v661, i64 %v661, i64 7)
  %v664 = mul i64 %v663, 6364136223846793005
  %v665 = xor i64 %v664, %v662
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v665)
  %v666 = call i8 @f2(<8 x i16> zeroinitializer, i1 true)
  %v667 = zext i8 %v666 to i64
  %v668 = call i64 @llvm.fshl.i64(i64 %v665, i64 %v665, i64 7)
  %v669 = mul i64 %v668, 6364136223846793005
  %v670 = xor i64 %v669, %v667
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v670)
  %v671 = call i16 @f3(<3 x i32> <i32 1325626359, i32 535309496, i32 -770930171>, i32 3, i8 -128, i32 -1581221936, <3 x i32> <i32 2032087048, i32 1073741824, i32 2048>, i128 9022951837985201081)
  %v672 = zext i16 %v671 to i64
  %v673 = call i64 @llvm.fshl.i64(i64 %v670, i64 %v670, i64 7)
  %v674 = mul i64 %v673, 6364136223846793005
  %v675 = xor i64 %v674, %v672
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v675)
  %v676 = call <32 x i8> @f4()
  %v677 = extractelement <32 x i8> %v676, i32 0
  %v678 = zext i8 %v677 to i64
  %v679 = call i64 @llvm.fshl.i64(i64 %v675, i64 %v675, i64 7)
  %v680 = mul i64 %v679, 6364136223846793005
  %v681 = xor i64 %v680, %v678
  %v682 = extractelement <32 x i8> %v676, i32 1
  %v683 = zext i8 %v682 to i64
  %v684 = call i64 @llvm.fshl.i64(i64 %v681, i64 %v681, i64 7)
  %v685 = mul i64 %v684, 6364136223846793005
  %v686 = xor i64 %v685, %v683
  %v687 = extractelement <32 x i8> %v676, i32 2
  %v688 = zext i8 %v687 to i64
  %v689 = call i64 @llvm.fshl.i64(i64 %v686, i64 %v686, i64 7)
  %v690 = mul i64 %v689, 6364136223846793005
  %v691 = xor i64 %v690, %v688
  %v692 = extractelement <32 x i8> %v676, i32 3
  %v693 = zext i8 %v692 to i64
  %v694 = call i64 @llvm.fshl.i64(i64 %v691, i64 %v691, i64 7)
  %v695 = mul i64 %v694, 6364136223846793005
  %v696 = xor i64 %v695, %v693
  %v697 = extractelement <32 x i8> %v676, i32 4
  %v698 = zext i8 %v697 to i64
  %v699 = call i64 @llvm.fshl.i64(i64 %v696, i64 %v696, i64 7)
  %v700 = mul i64 %v699, 6364136223846793005
  %v701 = xor i64 %v700, %v698
  %v702 = extractelement <32 x i8> %v676, i32 5
  %v703 = zext i8 %v702 to i64
  %v704 = call i64 @llvm.fshl.i64(i64 %v701, i64 %v701, i64 7)
  %v705 = mul i64 %v704, 6364136223846793005
  %v706 = xor i64 %v705, %v703
  %v707 = extractelement <32 x i8> %v676, i32 6
  %v708 = zext i8 %v707 to i64
  %v709 = call i64 @llvm.fshl.i64(i64 %v706, i64 %v706, i64 7)
  %v710 = mul i64 %v709, 6364136223846793005
  %v711 = xor i64 %v710, %v708
  %v712 = extractelement <32 x i8> %v676, i32 7
  %v713 = zext i8 %v712 to i64
  %v714 = call i64 @llvm.fshl.i64(i64 %v711, i64 %v711, i64 7)
  %v715 = mul i64 %v714, 6364136223846793005
  %v716 = xor i64 %v715, %v713
  %v717 = extractelement <32 x i8> %v676, i32 8
  %v718 = zext i8 %v717 to i64
  %v719 = call i64 @llvm.fshl.i64(i64 %v716, i64 %v716, i64 7)
  %v720 = mul i64 %v719, 6364136223846793005
  %v721 = xor i64 %v720, %v718
  %v722 = extractelement <32 x i8> %v676, i32 9
  %v723 = zext i8 %v722 to i64
  %v724 = call i64 @llvm.fshl.i64(i64 %v721, i64 %v721, i64 7)
  %v725 = mul i64 %v724, 6364136223846793005
  %v726 = xor i64 %v725, %v723
  %v727 = extractelement <32 x i8> %v676, i32 10
  %v728 = zext i8 %v727 to i64
  %v729 = call i64 @llvm.fshl.i64(i64 %v726, i64 %v726, i64 7)
  %v730 = mul i64 %v729, 6364136223846793005
  %v731 = xor i64 %v730, %v728
  %v732 = extractelement <32 x i8> %v676, i32 11
  %v733 = zext i8 %v732 to i64
  %v734 = call i64 @llvm.fshl.i64(i64 %v731, i64 %v731, i64 7)
  %v735 = mul i64 %v734, 6364136223846793005
  %v736 = xor i64 %v735, %v733
  %v737 = extractelement <32 x i8> %v676, i32 12
  %v738 = zext i8 %v737 to i64
  %v739 = call i64 @llvm.fshl.i64(i64 %v736, i64 %v736, i64 7)
  %v740 = mul i64 %v739, 6364136223846793005
  %v741 = xor i64 %v740, %v738
  %v742 = extractelement <32 x i8> %v676, i32 13
  %v743 = zext i8 %v742 to i64
  %v744 = call i64 @llvm.fshl.i64(i64 %v741, i64 %v741, i64 7)
  %v745 = mul i64 %v744, 6364136223846793005
  %v746 = xor i64 %v745, %v743
  %v747 = extractelement <32 x i8> %v676, i32 14
  %v748 = zext i8 %v747 to i64
  %v749 = call i64 @llvm.fshl.i64(i64 %v746, i64 %v746, i64 7)
  %v750 = mul i64 %v749, 6364136223846793005
  %v751 = xor i64 %v750, %v748
  %v752 = extractelement <32 x i8> %v676, i32 15
  %v753 = zext i8 %v752 to i64
  %v754 = call i64 @llvm.fshl.i64(i64 %v751, i64 %v751, i64 7)
  %v755 = mul i64 %v754, 6364136223846793005
  %v756 = xor i64 %v755, %v753
  %v757 = extractelement <32 x i8> %v676, i32 16
  %v758 = zext i8 %v757 to i64
  %v759 = call i64 @llvm.fshl.i64(i64 %v756, i64 %v756, i64 7)
  %v760 = mul i64 %v759, 6364136223846793005
  %v761 = xor i64 %v760, %v758
  %v762 = extractelement <32 x i8> %v676, i32 17
  %v763 = zext i8 %v762 to i64
  %v764 = call i64 @llvm.fshl.i64(i64 %v761, i64 %v761, i64 7)
  %v765 = mul i64 %v764, 6364136223846793005
  %v766 = xor i64 %v765, %v763
  %v767 = extractelement <32 x i8> %v676, i32 18
  %v768 = zext i8 %v767 to i64
  %v769 = call i64 @llvm.fshl.i64(i64 %v766, i64 %v766, i64 7)
  %v770 = mul i64 %v769, 6364136223846793005
  %v771 = xor i64 %v770, %v768
  %v772 = extractelement <32 x i8> %v676, i32 19
  %v773 = zext i8 %v772 to i64
  %v774 = call i64 @llvm.fshl.i64(i64 %v771, i64 %v771, i64 7)
  %v775 = mul i64 %v774, 6364136223846793005
  %v776 = xor i64 %v775, %v773
  %v777 = extractelement <32 x i8> %v676, i32 20
  %v778 = zext i8 %v777 to i64
  %v779 = call i64 @llvm.fshl.i64(i64 %v776, i64 %v776, i64 7)
  %v780 = mul i64 %v779, 6364136223846793005
  %v781 = xor i64 %v780, %v778
  %v782 = extractelement <32 x i8> %v676, i32 21
  %v783 = zext i8 %v782 to i64
  %v784 = call i64 @llvm.fshl.i64(i64 %v781, i64 %v781, i64 7)
  %v785 = mul i64 %v784, 6364136223846793005
  %v786 = xor i64 %v785, %v783
  %v787 = extractelement <32 x i8> %v676, i32 22
  %v788 = zext i8 %v787 to i64
  %v789 = call i64 @llvm.fshl.i64(i64 %v786, i64 %v786, i64 7)
  %v790 = mul i64 %v789, 6364136223846793005
  %v791 = xor i64 %v790, %v788
  %v792 = extractelement <32 x i8> %v676, i32 23
  %v793 = zext i8 %v792 to i64
  %v794 = call i64 @llvm.fshl.i64(i64 %v791, i64 %v791, i64 7)
  %v795 = mul i64 %v794, 6364136223846793005
  %v796 = xor i64 %v795, %v793
  %v797 = extractelement <32 x i8> %v676, i32 24
  %v798 = zext i8 %v797 to i64
  %v799 = call i64 @llvm.fshl.i64(i64 %v796, i64 %v796, i64 7)
  %v800 = mul i64 %v799, 6364136223846793005
  %v801 = xor i64 %v800, %v798
  %v802 = extractelement <32 x i8> %v676, i32 25
  %v803 = zext i8 %v802 to i64
  %v804 = call i64 @llvm.fshl.i64(i64 %v801, i64 %v801, i64 7)
  %v805 = mul i64 %v804, 6364136223846793005
  %v806 = xor i64 %v805, %v803
  %v807 = extractelement <32 x i8> %v676, i32 26
  %v808 = zext i8 %v807 to i64
  %v809 = call i64 @llvm.fshl.i64(i64 %v806, i64 %v806, i64 7)
  %v810 = mul i64 %v809, 6364136223846793005
  %v811 = xor i64 %v810, %v808
  %v812 = extractelement <32 x i8> %v676, i32 27
  %v813 = zext i8 %v812 to i64
  %v814 = call i64 @llvm.fshl.i64(i64 %v811, i64 %v811, i64 7)
  %v815 = mul i64 %v814, 6364136223846793005
  %v816 = xor i64 %v815, %v813
  %v817 = extractelement <32 x i8> %v676, i32 28
  %v818 = zext i8 %v817 to i64
  %v819 = call i64 @llvm.fshl.i64(i64 %v816, i64 %v816, i64 7)
  %v820 = mul i64 %v819, 6364136223846793005
  %v821 = xor i64 %v820, %v818
  %v822 = extractelement <32 x i8> %v676, i32 29
  %v823 = zext i8 %v822 to i64
  %v824 = call i64 @llvm.fshl.i64(i64 %v821, i64 %v821, i64 7)
  %v825 = mul i64 %v824, 6364136223846793005
  %v826 = xor i64 %v825, %v823
  %v827 = extractelement <32 x i8> %v676, i32 30
  %v828 = zext i8 %v827 to i64
  %v829 = call i64 @llvm.fshl.i64(i64 %v826, i64 %v826, i64 7)
  %v830 = mul i64 %v829, 6364136223846793005
  %v831 = xor i64 %v830, %v828
  %v832 = extractelement <32 x i8> %v676, i32 31
  %v833 = zext i8 %v832 to i64
  %v834 = call i64 @llvm.fshl.i64(i64 %v831, i64 %v831, i64 7)
  %v835 = mul i64 %v834, 6364136223846793005
  %v836 = xor i64 %v835, %v833
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v836)
  %v837 = call <32 x i8> @f4()
  %v838 = extractelement <32 x i8> %v837, i32 0
  %v839 = zext i8 %v838 to i64
  %v840 = call i64 @llvm.fshl.i64(i64 %v836, i64 %v836, i64 7)
  %v841 = mul i64 %v840, 6364136223846793005
  %v842 = xor i64 %v841, %v839
  %v843 = extractelement <32 x i8> %v837, i32 1
  %v844 = zext i8 %v843 to i64
  %v845 = call i64 @llvm.fshl.i64(i64 %v842, i64 %v842, i64 7)
  %v846 = mul i64 %v845, 6364136223846793005
  %v847 = xor i64 %v846, %v844
  %v848 = extractelement <32 x i8> %v837, i32 2
  %v849 = zext i8 %v848 to i64
  %v850 = call i64 @llvm.fshl.i64(i64 %v847, i64 %v847, i64 7)
  %v851 = mul i64 %v850, 6364136223846793005
  %v852 = xor i64 %v851, %v849
  %v853 = extractelement <32 x i8> %v837, i32 3
  %v854 = zext i8 %v853 to i64
  %v855 = call i64 @llvm.fshl.i64(i64 %v852, i64 %v852, i64 7)
  %v856 = mul i64 %v855, 6364136223846793005
  %v857 = xor i64 %v856, %v854
  %v858 = extractelement <32 x i8> %v837, i32 4
  %v859 = zext i8 %v858 to i64
  %v860 = call i64 @llvm.fshl.i64(i64 %v857, i64 %v857, i64 7)
  %v861 = mul i64 %v860, 6364136223846793005
  %v862 = xor i64 %v861, %v859
  %v863 = extractelement <32 x i8> %v837, i32 5
  %v864 = zext i8 %v863 to i64
  %v865 = call i64 @llvm.fshl.i64(i64 %v862, i64 %v862, i64 7)
  %v866 = mul i64 %v865, 6364136223846793005
  %v867 = xor i64 %v866, %v864
  %v868 = extractelement <32 x i8> %v837, i32 6
  %v869 = zext i8 %v868 to i64
  %v870 = call i64 @llvm.fshl.i64(i64 %v867, i64 %v867, i64 7)
  %v871 = mul i64 %v870, 6364136223846793005
  %v872 = xor i64 %v871, %v869
  %v873 = extractelement <32 x i8> %v837, i32 7
  %v874 = zext i8 %v873 to i64
  %v875 = call i64 @llvm.fshl.i64(i64 %v872, i64 %v872, i64 7)
  %v876 = mul i64 %v875, 6364136223846793005
  %v877 = xor i64 %v876, %v874
  %v878 = extractelement <32 x i8> %v837, i32 8
  %v879 = zext i8 %v878 to i64
  %v880 = call i64 @llvm.fshl.i64(i64 %v877, i64 %v877, i64 7)
  %v881 = mul i64 %v880, 6364136223846793005
  %v882 = xor i64 %v881, %v879
  %v883 = extractelement <32 x i8> %v837, i32 9
  %v884 = zext i8 %v883 to i64
  %v885 = call i64 @llvm.fshl.i64(i64 %v882, i64 %v882, i64 7)
  %v886 = mul i64 %v885, 6364136223846793005
  %v887 = xor i64 %v886, %v884
  %v888 = extractelement <32 x i8> %v837, i32 10
  %v889 = zext i8 %v888 to i64
  %v890 = call i64 @llvm.fshl.i64(i64 %v887, i64 %v887, i64 7)
  %v891 = mul i64 %v890, 6364136223846793005
  %v892 = xor i64 %v891, %v889
  %v893 = extractelement <32 x i8> %v837, i32 11
  %v894 = zext i8 %v893 to i64
  %v895 = call i64 @llvm.fshl.i64(i64 %v892, i64 %v892, i64 7)
  %v896 = mul i64 %v895, 6364136223846793005
  %v897 = xor i64 %v896, %v894
  %v898 = extractelement <32 x i8> %v837, i32 12
  %v899 = zext i8 %v898 to i64
  %v900 = call i64 @llvm.fshl.i64(i64 %v897, i64 %v897, i64 7)
  %v901 = mul i64 %v900, 6364136223846793005
  %v902 = xor i64 %v901, %v899
  %v903 = extractelement <32 x i8> %v837, i32 13
  %v904 = zext i8 %v903 to i64
  %v905 = call i64 @llvm.fshl.i64(i64 %v902, i64 %v902, i64 7)
  %v906 = mul i64 %v905, 6364136223846793005
  %v907 = xor i64 %v906, %v904
  %v908 = extractelement <32 x i8> %v837, i32 14
  %v909 = zext i8 %v908 to i64
  %v910 = call i64 @llvm.fshl.i64(i64 %v907, i64 %v907, i64 7)
  %v911 = mul i64 %v910, 6364136223846793005
  %v912 = xor i64 %v911, %v909
  %v913 = extractelement <32 x i8> %v837, i32 15
  %v914 = zext i8 %v913 to i64
  %v915 = call i64 @llvm.fshl.i64(i64 %v912, i64 %v912, i64 7)
  %v916 = mul i64 %v915, 6364136223846793005
  %v917 = xor i64 %v916, %v914
  %v918 = extractelement <32 x i8> %v837, i32 16
  %v919 = zext i8 %v918 to i64
  %v920 = call i64 @llvm.fshl.i64(i64 %v917, i64 %v917, i64 7)
  %v921 = mul i64 %v920, 6364136223846793005
  %v922 = xor i64 %v921, %v919
  %v923 = extractelement <32 x i8> %v837, i32 17
  %v924 = zext i8 %v923 to i64
  %v925 = call i64 @llvm.fshl.i64(i64 %v922, i64 %v922, i64 7)
  %v926 = mul i64 %v925, 6364136223846793005
  %v927 = xor i64 %v926, %v924
  %v928 = extractelement <32 x i8> %v837, i32 18
  %v929 = zext i8 %v928 to i64
  %v930 = call i64 @llvm.fshl.i64(i64 %v927, i64 %v927, i64 7)
  %v931 = mul i64 %v930, 6364136223846793005
  %v932 = xor i64 %v931, %v929
  %v933 = extractelement <32 x i8> %v837, i32 19
  %v934 = zext i8 %v933 to i64
  %v935 = call i64 @llvm.fshl.i64(i64 %v932, i64 %v932, i64 7)
  %v936 = mul i64 %v935, 6364136223846793005
  %v937 = xor i64 %v936, %v934
  %v938 = extractelement <32 x i8> %v837, i32 20
  %v939 = zext i8 %v938 to i64
  %v940 = call i64 @llvm.fshl.i64(i64 %v937, i64 %v937, i64 7)
  %v941 = mul i64 %v940, 6364136223846793005
  %v942 = xor i64 %v941, %v939
  %v943 = extractelement <32 x i8> %v837, i32 21
  %v944 = zext i8 %v943 to i64
  %v945 = call i64 @llvm.fshl.i64(i64 %v942, i64 %v942, i64 7)
  %v946 = mul i64 %v945, 6364136223846793005
  %v947 = xor i64 %v946, %v944
  %v948 = extractelement <32 x i8> %v837, i32 22
  %v949 = zext i8 %v948 to i64
  %v950 = call i64 @llvm.fshl.i64(i64 %v947, i64 %v947, i64 7)
  %v951 = mul i64 %v950, 6364136223846793005
  %v952 = xor i64 %v951, %v949
  %v953 = extractelement <32 x i8> %v837, i32 23
  %v954 = zext i8 %v953 to i64
  %v955 = call i64 @llvm.fshl.i64(i64 %v952, i64 %v952, i64 7)
  %v956 = mul i64 %v955, 6364136223846793005
  %v957 = xor i64 %v956, %v954
  %v958 = extractelement <32 x i8> %v837, i32 24
  %v959 = zext i8 %v958 to i64
  %v960 = call i64 @llvm.fshl.i64(i64 %v957, i64 %v957, i64 7)
  %v961 = mul i64 %v960, 6364136223846793005
  %v962 = xor i64 %v961, %v959
  %v963 = extractelement <32 x i8> %v837, i32 25
  %v964 = zext i8 %v963 to i64
  %v965 = call i64 @llvm.fshl.i64(i64 %v962, i64 %v962, i64 7)
  %v966 = mul i64 %v965, 6364136223846793005
  %v967 = xor i64 %v966, %v964
  %v968 = extractelement <32 x i8> %v837, i32 26
  %v969 = zext i8 %v968 to i64
  %v970 = call i64 @llvm.fshl.i64(i64 %v967, i64 %v967, i64 7)
  %v971 = mul i64 %v970, 6364136223846793005
  %v972 = xor i64 %v971, %v969
  %v973 = extractelement <32 x i8> %v837, i32 27
  %v974 = zext i8 %v973 to i64
  %v975 = call i64 @llvm.fshl.i64(i64 %v972, i64 %v972, i64 7)
  %v976 = mul i64 %v975, 6364136223846793005
  %v977 = xor i64 %v976, %v974
  %v978 = extractelement <32 x i8> %v837, i32 28
  %v979 = zext i8 %v978 to i64
  %v980 = call i64 @llvm.fshl.i64(i64 %v977, i64 %v977, i64 7)
  %v981 = mul i64 %v980, 6364136223846793005
  %v982 = xor i64 %v981, %v979
  %v983 = extractelement <32 x i8> %v837, i32 29
  %v984 = zext i8 %v983 to i64
  %v985 = call i64 @llvm.fshl.i64(i64 %v982, i64 %v982, i64 7)
  %v986 = mul i64 %v985, 6364136223846793005
  %v987 = xor i64 %v986, %v984
  %v988 = extractelement <32 x i8> %v837, i32 30
  %v989 = zext i8 %v988 to i64
  %v990 = call i64 @llvm.fshl.i64(i64 %v987, i64 %v987, i64 7)
  %v991 = mul i64 %v990, 6364136223846793005
  %v992 = xor i64 %v991, %v989
  %v993 = extractelement <32 x i8> %v837, i32 31
  %v994 = zext i8 %v993 to i64
  %v995 = call i64 @llvm.fshl.i64(i64 %v992, i64 %v992, i64 7)
  %v996 = mul i64 %v995, 6364136223846793005
  %v997 = xor i64 %v996, %v994
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v997)
  %v998 = load i8, ptr @g0, align 1
  %v999 = zext i8 %v998 to i64
  %v1000 = call i64 @llvm.fshl.i64(i64 %v997, i64 %v997, i64 7)
  %v1001 = mul i64 %v1000, 6364136223846793005
  %v1002 = xor i64 %v1001, %v999
  %v1003 = load i8, ptr getelementptr inbounds ([4 x i8], ptr @g0, i64 0, i64 1), align 1
  %v1004 = zext i8 %v1003 to i64
  %v1005 = call i64 @llvm.fshl.i64(i64 %v1002, i64 %v1002, i64 7)
  %v1006 = mul i64 %v1005, 6364136223846793005
  %v1007 = xor i64 %v1006, %v1004
  %v1008 = load i8, ptr getelementptr inbounds ([4 x i8], ptr @g0, i64 0, i64 2), align 1
  %v1009 = zext i8 %v1008 to i64
  %v1010 = call i64 @llvm.fshl.i64(i64 %v1007, i64 %v1007, i64 7)
  %v1011 = mul i64 %v1010, 6364136223846793005
  %v1012 = xor i64 %v1011, %v1009
  %v1013 = load i8, ptr getelementptr inbounds ([4 x i8], ptr @g0, i64 0, i64 3), align 1
  %v1014 = zext i8 %v1013 to i64
  %v1015 = call i64 @llvm.fshl.i64(i64 %v1012, i64 %v1012, i64 7)
  %v1016 = mul i64 %v1015, 6364136223846793005
  %v1017 = xor i64 %v1016, %v1014
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1017)
  %v1018 = load i32, ptr @g1, align 4
  %v1019 = zext i32 %v1018 to i64
  %v1020 = call i64 @llvm.fshl.i64(i64 %v1017, i64 %v1017, i64 7)
  %v1021 = mul i64 %v1020, 6364136223846793005
  %v1022 = xor i64 %v1021, %v1019
  %v1023 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 1), align 4
  %v1024 = zext i32 %v1023 to i64
  %v1025 = call i64 @llvm.fshl.i64(i64 %v1022, i64 %v1022, i64 7)
  %v1026 = mul i64 %v1025, 6364136223846793005
  %v1027 = xor i64 %v1026, %v1024
  %v1028 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 2), align 4
  %v1029 = zext i32 %v1028 to i64
  %v1030 = call i64 @llvm.fshl.i64(i64 %v1027, i64 %v1027, i64 7)
  %v1031 = mul i64 %v1030, 6364136223846793005
  %v1032 = xor i64 %v1031, %v1029
  %v1033 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 3), align 4
  %v1034 = zext i32 %v1033 to i64
  %v1035 = call i64 @llvm.fshl.i64(i64 %v1032, i64 %v1032, i64 7)
  %v1036 = mul i64 %v1035, 6364136223846793005
  %v1037 = xor i64 %v1036, %v1034
  %v1038 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 4), align 4
  %v1039 = zext i32 %v1038 to i64
  %v1040 = call i64 @llvm.fshl.i64(i64 %v1037, i64 %v1037, i64 7)
  %v1041 = mul i64 %v1040, 6364136223846793005
  %v1042 = xor i64 %v1041, %v1039
  %v1043 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 5), align 4
  %v1044 = zext i32 %v1043 to i64
  %v1045 = call i64 @llvm.fshl.i64(i64 %v1042, i64 %v1042, i64 7)
  %v1046 = mul i64 %v1045, 6364136223846793005
  %v1047 = xor i64 %v1046, %v1044
  %v1048 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 6), align 4
  %v1049 = zext i32 %v1048 to i64
  %v1050 = call i64 @llvm.fshl.i64(i64 %v1047, i64 %v1047, i64 7)
  %v1051 = mul i64 %v1050, 6364136223846793005
  %v1052 = xor i64 %v1051, %v1049
  %v1053 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 7), align 4
  %v1054 = zext i32 %v1053 to i64
  %v1055 = call i64 @llvm.fshl.i64(i64 %v1052, i64 %v1052, i64 7)
  %v1056 = mul i64 %v1055, 6364136223846793005
  %v1057 = xor i64 %v1056, %v1054
  %v1058 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 8), align 4
  %v1059 = zext i32 %v1058 to i64
  %v1060 = call i64 @llvm.fshl.i64(i64 %v1057, i64 %v1057, i64 7)
  %v1061 = mul i64 %v1060, 6364136223846793005
  %v1062 = xor i64 %v1061, %v1059
  %v1063 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 9), align 4
  %v1064 = zext i32 %v1063 to i64
  %v1065 = call i64 @llvm.fshl.i64(i64 %v1062, i64 %v1062, i64 7)
  %v1066 = mul i64 %v1065, 6364136223846793005
  %v1067 = xor i64 %v1066, %v1064
  %v1068 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 10), align 4
  %v1069 = zext i32 %v1068 to i64
  %v1070 = call i64 @llvm.fshl.i64(i64 %v1067, i64 %v1067, i64 7)
  %v1071 = mul i64 %v1070, 6364136223846793005
  %v1072 = xor i64 %v1071, %v1069
  %v1073 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 11), align 4
  %v1074 = zext i32 %v1073 to i64
  %v1075 = call i64 @llvm.fshl.i64(i64 %v1072, i64 %v1072, i64 7)
  %v1076 = mul i64 %v1075, 6364136223846793005
  %v1077 = xor i64 %v1076, %v1074
  %v1078 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 12), align 4
  %v1079 = zext i32 %v1078 to i64
  %v1080 = call i64 @llvm.fshl.i64(i64 %v1077, i64 %v1077, i64 7)
  %v1081 = mul i64 %v1080, 6364136223846793005
  %v1082 = xor i64 %v1081, %v1079
  %v1083 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 13), align 4
  %v1084 = zext i32 %v1083 to i64
  %v1085 = call i64 @llvm.fshl.i64(i64 %v1082, i64 %v1082, i64 7)
  %v1086 = mul i64 %v1085, 6364136223846793005
  %v1087 = xor i64 %v1086, %v1084
  %v1088 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 14), align 4
  %v1089 = zext i32 %v1088 to i64
  %v1090 = call i64 @llvm.fshl.i64(i64 %v1087, i64 %v1087, i64 7)
  %v1091 = mul i64 %v1090, 6364136223846793005
  %v1092 = xor i64 %v1091, %v1089
  %v1093 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 15), align 4
  %v1094 = zext i32 %v1093 to i64
  %v1095 = call i64 @llvm.fshl.i64(i64 %v1092, i64 %v1092, i64 7)
  %v1096 = mul i64 %v1095, 6364136223846793005
  %v1097 = xor i64 %v1096, %v1094
  %v1098 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 16), align 4
  %v1099 = zext i32 %v1098 to i64
  %v1100 = call i64 @llvm.fshl.i64(i64 %v1097, i64 %v1097, i64 7)
  %v1101 = mul i64 %v1100, 6364136223846793005
  %v1102 = xor i64 %v1101, %v1099
  %v1103 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 17), align 4
  %v1104 = zext i32 %v1103 to i64
  %v1105 = call i64 @llvm.fshl.i64(i64 %v1102, i64 %v1102, i64 7)
  %v1106 = mul i64 %v1105, 6364136223846793005
  %v1107 = xor i64 %v1106, %v1104
  %v1108 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 18), align 4
  %v1109 = zext i32 %v1108 to i64
  %v1110 = call i64 @llvm.fshl.i64(i64 %v1107, i64 %v1107, i64 7)
  %v1111 = mul i64 %v1110, 6364136223846793005
  %v1112 = xor i64 %v1111, %v1109
  %v1113 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 19), align 4
  %v1114 = zext i32 %v1113 to i64
  %v1115 = call i64 @llvm.fshl.i64(i64 %v1112, i64 %v1112, i64 7)
  %v1116 = mul i64 %v1115, 6364136223846793005
  %v1117 = xor i64 %v1116, %v1114
  %v1118 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 20), align 4
  %v1119 = zext i32 %v1118 to i64
  %v1120 = call i64 @llvm.fshl.i64(i64 %v1117, i64 %v1117, i64 7)
  %v1121 = mul i64 %v1120, 6364136223846793005
  %v1122 = xor i64 %v1121, %v1119
  %v1123 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 21), align 4
  %v1124 = zext i32 %v1123 to i64
  %v1125 = call i64 @llvm.fshl.i64(i64 %v1122, i64 %v1122, i64 7)
  %v1126 = mul i64 %v1125, 6364136223846793005
  %v1127 = xor i64 %v1126, %v1124
  %v1128 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 22), align 4
  %v1129 = zext i32 %v1128 to i64
  %v1130 = call i64 @llvm.fshl.i64(i64 %v1127, i64 %v1127, i64 7)
  %v1131 = mul i64 %v1130, 6364136223846793005
  %v1132 = xor i64 %v1131, %v1129
  %v1133 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 23), align 4
  %v1134 = zext i32 %v1133 to i64
  %v1135 = call i64 @llvm.fshl.i64(i64 %v1132, i64 %v1132, i64 7)
  %v1136 = mul i64 %v1135, 6364136223846793005
  %v1137 = xor i64 %v1136, %v1134
  %v1138 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 24), align 4
  %v1139 = zext i32 %v1138 to i64
  %v1140 = call i64 @llvm.fshl.i64(i64 %v1137, i64 %v1137, i64 7)
  %v1141 = mul i64 %v1140, 6364136223846793005
  %v1142 = xor i64 %v1141, %v1139
  %v1143 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 25), align 4
  %v1144 = zext i32 %v1143 to i64
  %v1145 = call i64 @llvm.fshl.i64(i64 %v1142, i64 %v1142, i64 7)
  %v1146 = mul i64 %v1145, 6364136223846793005
  %v1147 = xor i64 %v1146, %v1144
  %v1148 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 26), align 4
  %v1149 = zext i32 %v1148 to i64
  %v1150 = call i64 @llvm.fshl.i64(i64 %v1147, i64 %v1147, i64 7)
  %v1151 = mul i64 %v1150, 6364136223846793005
  %v1152 = xor i64 %v1151, %v1149
  %v1153 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 27), align 4
  %v1154 = zext i32 %v1153 to i64
  %v1155 = call i64 @llvm.fshl.i64(i64 %v1152, i64 %v1152, i64 7)
  %v1156 = mul i64 %v1155, 6364136223846793005
  %v1157 = xor i64 %v1156, %v1154
  %v1158 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 28), align 4
  %v1159 = zext i32 %v1158 to i64
  %v1160 = call i64 @llvm.fshl.i64(i64 %v1157, i64 %v1157, i64 7)
  %v1161 = mul i64 %v1160, 6364136223846793005
  %v1162 = xor i64 %v1161, %v1159
  %v1163 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 29), align 4
  %v1164 = zext i32 %v1163 to i64
  %v1165 = call i64 @llvm.fshl.i64(i64 %v1162, i64 %v1162, i64 7)
  %v1166 = mul i64 %v1165, 6364136223846793005
  %v1167 = xor i64 %v1166, %v1164
  %v1168 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 30), align 4
  %v1169 = zext i32 %v1168 to i64
  %v1170 = call i64 @llvm.fshl.i64(i64 %v1167, i64 %v1167, i64 7)
  %v1171 = mul i64 %v1170, 6364136223846793005
  %v1172 = xor i64 %v1171, %v1169
  %v1173 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g1, i64 0, i64 31), align 4
  %v1174 = zext i32 %v1173 to i64
  %v1175 = call i64 @llvm.fshl.i64(i64 %v1172, i64 %v1172, i64 7)
  %v1176 = mul i64 %v1175, 6364136223846793005
  %v1177 = xor i64 %v1176, %v1174
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1177)
  %v1178 = load <4 x i16>, ptr @g2, align 8
  %v1179 = extractelement <4 x i16> %v1178, i32 0
  %v1180 = zext i16 %v1179 to i64
  %v1181 = call i64 @llvm.fshl.i64(i64 %v1177, i64 %v1177, i64 7)
  %v1182 = mul i64 %v1181, 6364136223846793005
  %v1183 = xor i64 %v1182, %v1180
  %v1184 = extractelement <4 x i16> %v1178, i32 1
  %v1185 = zext i16 %v1184 to i64
  %v1186 = call i64 @llvm.fshl.i64(i64 %v1183, i64 %v1183, i64 7)
  %v1187 = mul i64 %v1186, 6364136223846793005
  %v1188 = xor i64 %v1187, %v1185
  %v1189 = extractelement <4 x i16> %v1178, i32 2
  %v1190 = zext i16 %v1189 to i64
  %v1191 = call i64 @llvm.fshl.i64(i64 %v1188, i64 %v1188, i64 7)
  %v1192 = mul i64 %v1191, 6364136223846793005
  %v1193 = xor i64 %v1192, %v1190
  %v1194 = extractelement <4 x i16> %v1178, i32 3
  %v1195 = zext i16 %v1194 to i64
  %v1196 = call i64 @llvm.fshl.i64(i64 %v1193, i64 %v1193, i64 7)
  %v1197 = mul i64 %v1196, 6364136223846793005
  %v1198 = xor i64 %v1197, %v1195
  %v1199 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 1), align 8
  %v1200 = extractelement <4 x i16> %v1199, i32 0
  %v1201 = zext i16 %v1200 to i64
  %v1202 = call i64 @llvm.fshl.i64(i64 %v1198, i64 %v1198, i64 7)
  %v1203 = mul i64 %v1202, 6364136223846793005
  %v1204 = xor i64 %v1203, %v1201
  %v1205 = extractelement <4 x i16> %v1199, i32 1
  %v1206 = zext i16 %v1205 to i64
  %v1207 = call i64 @llvm.fshl.i64(i64 %v1204, i64 %v1204, i64 7)
  %v1208 = mul i64 %v1207, 6364136223846793005
  %v1209 = xor i64 %v1208, %v1206
  %v1210 = extractelement <4 x i16> %v1199, i32 2
  %v1211 = zext i16 %v1210 to i64
  %v1212 = call i64 @llvm.fshl.i64(i64 %v1209, i64 %v1209, i64 7)
  %v1213 = mul i64 %v1212, 6364136223846793005
  %v1214 = xor i64 %v1213, %v1211
  %v1215 = extractelement <4 x i16> %v1199, i32 3
  %v1216 = zext i16 %v1215 to i64
  %v1217 = call i64 @llvm.fshl.i64(i64 %v1214, i64 %v1214, i64 7)
  %v1218 = mul i64 %v1217, 6364136223846793005
  %v1219 = xor i64 %v1218, %v1216
  %v1220 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 2), align 8
  %v1221 = extractelement <4 x i16> %v1220, i32 0
  %v1222 = zext i16 %v1221 to i64
  %v1223 = call i64 @llvm.fshl.i64(i64 %v1219, i64 %v1219, i64 7)
  %v1224 = mul i64 %v1223, 6364136223846793005
  %v1225 = xor i64 %v1224, %v1222
  %v1226 = extractelement <4 x i16> %v1220, i32 1
  %v1227 = zext i16 %v1226 to i64
  %v1228 = call i64 @llvm.fshl.i64(i64 %v1225, i64 %v1225, i64 7)
  %v1229 = mul i64 %v1228, 6364136223846793005
  %v1230 = xor i64 %v1229, %v1227
  %v1231 = extractelement <4 x i16> %v1220, i32 2
  %v1232 = zext i16 %v1231 to i64
  %v1233 = call i64 @llvm.fshl.i64(i64 %v1230, i64 %v1230, i64 7)
  %v1234 = mul i64 %v1233, 6364136223846793005
  %v1235 = xor i64 %v1234, %v1232
  %v1236 = extractelement <4 x i16> %v1220, i32 3
  %v1237 = zext i16 %v1236 to i64
  %v1238 = call i64 @llvm.fshl.i64(i64 %v1235, i64 %v1235, i64 7)
  %v1239 = mul i64 %v1238, 6364136223846793005
  %v1240 = xor i64 %v1239, %v1237
  %v1241 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 3), align 8
  %v1242 = extractelement <4 x i16> %v1241, i32 0
  %v1243 = zext i16 %v1242 to i64
  %v1244 = call i64 @llvm.fshl.i64(i64 %v1240, i64 %v1240, i64 7)
  %v1245 = mul i64 %v1244, 6364136223846793005
  %v1246 = xor i64 %v1245, %v1243
  %v1247 = extractelement <4 x i16> %v1241, i32 1
  %v1248 = zext i16 %v1247 to i64
  %v1249 = call i64 @llvm.fshl.i64(i64 %v1246, i64 %v1246, i64 7)
  %v1250 = mul i64 %v1249, 6364136223846793005
  %v1251 = xor i64 %v1250, %v1248
  %v1252 = extractelement <4 x i16> %v1241, i32 2
  %v1253 = zext i16 %v1252 to i64
  %v1254 = call i64 @llvm.fshl.i64(i64 %v1251, i64 %v1251, i64 7)
  %v1255 = mul i64 %v1254, 6364136223846793005
  %v1256 = xor i64 %v1255, %v1253
  %v1257 = extractelement <4 x i16> %v1241, i32 3
  %v1258 = zext i16 %v1257 to i64
  %v1259 = call i64 @llvm.fshl.i64(i64 %v1256, i64 %v1256, i64 7)
  %v1260 = mul i64 %v1259, 6364136223846793005
  %v1261 = xor i64 %v1260, %v1258
  %v1262 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 4), align 8
  %v1263 = extractelement <4 x i16> %v1262, i32 0
  %v1264 = zext i16 %v1263 to i64
  %v1265 = call i64 @llvm.fshl.i64(i64 %v1261, i64 %v1261, i64 7)
  %v1266 = mul i64 %v1265, 6364136223846793005
  %v1267 = xor i64 %v1266, %v1264
  %v1268 = extractelement <4 x i16> %v1262, i32 1
  %v1269 = zext i16 %v1268 to i64
  %v1270 = call i64 @llvm.fshl.i64(i64 %v1267, i64 %v1267, i64 7)
  %v1271 = mul i64 %v1270, 6364136223846793005
  %v1272 = xor i64 %v1271, %v1269
  %v1273 = extractelement <4 x i16> %v1262, i32 2
  %v1274 = zext i16 %v1273 to i64
  %v1275 = call i64 @llvm.fshl.i64(i64 %v1272, i64 %v1272, i64 7)
  %v1276 = mul i64 %v1275, 6364136223846793005
  %v1277 = xor i64 %v1276, %v1274
  %v1278 = extractelement <4 x i16> %v1262, i32 3
  %v1279 = zext i16 %v1278 to i64
  %v1280 = call i64 @llvm.fshl.i64(i64 %v1277, i64 %v1277, i64 7)
  %v1281 = mul i64 %v1280, 6364136223846793005
  %v1282 = xor i64 %v1281, %v1279
  %v1283 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 5), align 8
  %v1284 = extractelement <4 x i16> %v1283, i32 0
  %v1285 = zext i16 %v1284 to i64
  %v1286 = call i64 @llvm.fshl.i64(i64 %v1282, i64 %v1282, i64 7)
  %v1287 = mul i64 %v1286, 6364136223846793005
  %v1288 = xor i64 %v1287, %v1285
  %v1289 = extractelement <4 x i16> %v1283, i32 1
  %v1290 = zext i16 %v1289 to i64
  %v1291 = call i64 @llvm.fshl.i64(i64 %v1288, i64 %v1288, i64 7)
  %v1292 = mul i64 %v1291, 6364136223846793005
  %v1293 = xor i64 %v1292, %v1290
  %v1294 = extractelement <4 x i16> %v1283, i32 2
  %v1295 = zext i16 %v1294 to i64
  %v1296 = call i64 @llvm.fshl.i64(i64 %v1293, i64 %v1293, i64 7)
  %v1297 = mul i64 %v1296, 6364136223846793005
  %v1298 = xor i64 %v1297, %v1295
  %v1299 = extractelement <4 x i16> %v1283, i32 3
  %v1300 = zext i16 %v1299 to i64
  %v1301 = call i64 @llvm.fshl.i64(i64 %v1298, i64 %v1298, i64 7)
  %v1302 = mul i64 %v1301, 6364136223846793005
  %v1303 = xor i64 %v1302, %v1300
  %v1304 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 6), align 8
  %v1305 = extractelement <4 x i16> %v1304, i32 0
  %v1306 = zext i16 %v1305 to i64
  %v1307 = call i64 @llvm.fshl.i64(i64 %v1303, i64 %v1303, i64 7)
  %v1308 = mul i64 %v1307, 6364136223846793005
  %v1309 = xor i64 %v1308, %v1306
  %v1310 = extractelement <4 x i16> %v1304, i32 1
  %v1311 = zext i16 %v1310 to i64
  %v1312 = call i64 @llvm.fshl.i64(i64 %v1309, i64 %v1309, i64 7)
  %v1313 = mul i64 %v1312, 6364136223846793005
  %v1314 = xor i64 %v1313, %v1311
  %v1315 = extractelement <4 x i16> %v1304, i32 2
  %v1316 = zext i16 %v1315 to i64
  %v1317 = call i64 @llvm.fshl.i64(i64 %v1314, i64 %v1314, i64 7)
  %v1318 = mul i64 %v1317, 6364136223846793005
  %v1319 = xor i64 %v1318, %v1316
  %v1320 = extractelement <4 x i16> %v1304, i32 3
  %v1321 = zext i16 %v1320 to i64
  %v1322 = call i64 @llvm.fshl.i64(i64 %v1319, i64 %v1319, i64 7)
  %v1323 = mul i64 %v1322, 6364136223846793005
  %v1324 = xor i64 %v1323, %v1321
  %v1325 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 7), align 8
  %v1326 = extractelement <4 x i16> %v1325, i32 0
  %v1327 = zext i16 %v1326 to i64
  %v1328 = call i64 @llvm.fshl.i64(i64 %v1324, i64 %v1324, i64 7)
  %v1329 = mul i64 %v1328, 6364136223846793005
  %v1330 = xor i64 %v1329, %v1327
  %v1331 = extractelement <4 x i16> %v1325, i32 1
  %v1332 = zext i16 %v1331 to i64
  %v1333 = call i64 @llvm.fshl.i64(i64 %v1330, i64 %v1330, i64 7)
  %v1334 = mul i64 %v1333, 6364136223846793005
  %v1335 = xor i64 %v1334, %v1332
  %v1336 = extractelement <4 x i16> %v1325, i32 2
  %v1337 = zext i16 %v1336 to i64
  %v1338 = call i64 @llvm.fshl.i64(i64 %v1335, i64 %v1335, i64 7)
  %v1339 = mul i64 %v1338, 6364136223846793005
  %v1340 = xor i64 %v1339, %v1337
  %v1341 = extractelement <4 x i16> %v1325, i32 3
  %v1342 = zext i16 %v1341 to i64
  %v1343 = call i64 @llvm.fshl.i64(i64 %v1340, i64 %v1340, i64 7)
  %v1344 = mul i64 %v1343, 6364136223846793005
  %v1345 = xor i64 %v1344, %v1342
  %v1346 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 8), align 8
  %v1347 = extractelement <4 x i16> %v1346, i32 0
  %v1348 = zext i16 %v1347 to i64
  %v1349 = call i64 @llvm.fshl.i64(i64 %v1345, i64 %v1345, i64 7)
  %v1350 = mul i64 %v1349, 6364136223846793005
  %v1351 = xor i64 %v1350, %v1348
  %v1352 = extractelement <4 x i16> %v1346, i32 1
  %v1353 = zext i16 %v1352 to i64
  %v1354 = call i64 @llvm.fshl.i64(i64 %v1351, i64 %v1351, i64 7)
  %v1355 = mul i64 %v1354, 6364136223846793005
  %v1356 = xor i64 %v1355, %v1353
  %v1357 = extractelement <4 x i16> %v1346, i32 2
  %v1358 = zext i16 %v1357 to i64
  %v1359 = call i64 @llvm.fshl.i64(i64 %v1356, i64 %v1356, i64 7)
  %v1360 = mul i64 %v1359, 6364136223846793005
  %v1361 = xor i64 %v1360, %v1358
  %v1362 = extractelement <4 x i16> %v1346, i32 3
  %v1363 = zext i16 %v1362 to i64
  %v1364 = call i64 @llvm.fshl.i64(i64 %v1361, i64 %v1361, i64 7)
  %v1365 = mul i64 %v1364, 6364136223846793005
  %v1366 = xor i64 %v1365, %v1363
  %v1367 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 9), align 8
  %v1368 = extractelement <4 x i16> %v1367, i32 0
  %v1369 = zext i16 %v1368 to i64
  %v1370 = call i64 @llvm.fshl.i64(i64 %v1366, i64 %v1366, i64 7)
  %v1371 = mul i64 %v1370, 6364136223846793005
  %v1372 = xor i64 %v1371, %v1369
  %v1373 = extractelement <4 x i16> %v1367, i32 1
  %v1374 = zext i16 %v1373 to i64
  %v1375 = call i64 @llvm.fshl.i64(i64 %v1372, i64 %v1372, i64 7)
  %v1376 = mul i64 %v1375, 6364136223846793005
  %v1377 = xor i64 %v1376, %v1374
  %v1378 = extractelement <4 x i16> %v1367, i32 2
  %v1379 = zext i16 %v1378 to i64
  %v1380 = call i64 @llvm.fshl.i64(i64 %v1377, i64 %v1377, i64 7)
  %v1381 = mul i64 %v1380, 6364136223846793005
  %v1382 = xor i64 %v1381, %v1379
  %v1383 = extractelement <4 x i16> %v1367, i32 3
  %v1384 = zext i16 %v1383 to i64
  %v1385 = call i64 @llvm.fshl.i64(i64 %v1382, i64 %v1382, i64 7)
  %v1386 = mul i64 %v1385, 6364136223846793005
  %v1387 = xor i64 %v1386, %v1384
  %v1388 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 10), align 8
  %v1389 = extractelement <4 x i16> %v1388, i32 0
  %v1390 = zext i16 %v1389 to i64
  %v1391 = call i64 @llvm.fshl.i64(i64 %v1387, i64 %v1387, i64 7)
  %v1392 = mul i64 %v1391, 6364136223846793005
  %v1393 = xor i64 %v1392, %v1390
  %v1394 = extractelement <4 x i16> %v1388, i32 1
  %v1395 = zext i16 %v1394 to i64
  %v1396 = call i64 @llvm.fshl.i64(i64 %v1393, i64 %v1393, i64 7)
  %v1397 = mul i64 %v1396, 6364136223846793005
  %v1398 = xor i64 %v1397, %v1395
  %v1399 = extractelement <4 x i16> %v1388, i32 2
  %v1400 = zext i16 %v1399 to i64
  %v1401 = call i64 @llvm.fshl.i64(i64 %v1398, i64 %v1398, i64 7)
  %v1402 = mul i64 %v1401, 6364136223846793005
  %v1403 = xor i64 %v1402, %v1400
  %v1404 = extractelement <4 x i16> %v1388, i32 3
  %v1405 = zext i16 %v1404 to i64
  %v1406 = call i64 @llvm.fshl.i64(i64 %v1403, i64 %v1403, i64 7)
  %v1407 = mul i64 %v1406, 6364136223846793005
  %v1408 = xor i64 %v1407, %v1405
  %v1409 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 11), align 8
  %v1410 = extractelement <4 x i16> %v1409, i32 0
  %v1411 = zext i16 %v1410 to i64
  %v1412 = call i64 @llvm.fshl.i64(i64 %v1408, i64 %v1408, i64 7)
  %v1413 = mul i64 %v1412, 6364136223846793005
  %v1414 = xor i64 %v1413, %v1411
  %v1415 = extractelement <4 x i16> %v1409, i32 1
  %v1416 = zext i16 %v1415 to i64
  %v1417 = call i64 @llvm.fshl.i64(i64 %v1414, i64 %v1414, i64 7)
  %v1418 = mul i64 %v1417, 6364136223846793005
  %v1419 = xor i64 %v1418, %v1416
  %v1420 = extractelement <4 x i16> %v1409, i32 2
  %v1421 = zext i16 %v1420 to i64
  %v1422 = call i64 @llvm.fshl.i64(i64 %v1419, i64 %v1419, i64 7)
  %v1423 = mul i64 %v1422, 6364136223846793005
  %v1424 = xor i64 %v1423, %v1421
  %v1425 = extractelement <4 x i16> %v1409, i32 3
  %v1426 = zext i16 %v1425 to i64
  %v1427 = call i64 @llvm.fshl.i64(i64 %v1424, i64 %v1424, i64 7)
  %v1428 = mul i64 %v1427, 6364136223846793005
  %v1429 = xor i64 %v1428, %v1426
  %v1430 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 12), align 8
  %v1431 = extractelement <4 x i16> %v1430, i32 0
  %v1432 = zext i16 %v1431 to i64
  %v1433 = call i64 @llvm.fshl.i64(i64 %v1429, i64 %v1429, i64 7)
  %v1434 = mul i64 %v1433, 6364136223846793005
  %v1435 = xor i64 %v1434, %v1432
  %v1436 = extractelement <4 x i16> %v1430, i32 1
  %v1437 = zext i16 %v1436 to i64
  %v1438 = call i64 @llvm.fshl.i64(i64 %v1435, i64 %v1435, i64 7)
  %v1439 = mul i64 %v1438, 6364136223846793005
  %v1440 = xor i64 %v1439, %v1437
  %v1441 = extractelement <4 x i16> %v1430, i32 2
  %v1442 = zext i16 %v1441 to i64
  %v1443 = call i64 @llvm.fshl.i64(i64 %v1440, i64 %v1440, i64 7)
  %v1444 = mul i64 %v1443, 6364136223846793005
  %v1445 = xor i64 %v1444, %v1442
  %v1446 = extractelement <4 x i16> %v1430, i32 3
  %v1447 = zext i16 %v1446 to i64
  %v1448 = call i64 @llvm.fshl.i64(i64 %v1445, i64 %v1445, i64 7)
  %v1449 = mul i64 %v1448, 6364136223846793005
  %v1450 = xor i64 %v1449, %v1447
  %v1451 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 13), align 8
  %v1452 = extractelement <4 x i16> %v1451, i32 0
  %v1453 = zext i16 %v1452 to i64
  %v1454 = call i64 @llvm.fshl.i64(i64 %v1450, i64 %v1450, i64 7)
  %v1455 = mul i64 %v1454, 6364136223846793005
  %v1456 = xor i64 %v1455, %v1453
  %v1457 = extractelement <4 x i16> %v1451, i32 1
  %v1458 = zext i16 %v1457 to i64
  %v1459 = call i64 @llvm.fshl.i64(i64 %v1456, i64 %v1456, i64 7)
  %v1460 = mul i64 %v1459, 6364136223846793005
  %v1461 = xor i64 %v1460, %v1458
  %v1462 = extractelement <4 x i16> %v1451, i32 2
  %v1463 = zext i16 %v1462 to i64
  %v1464 = call i64 @llvm.fshl.i64(i64 %v1461, i64 %v1461, i64 7)
  %v1465 = mul i64 %v1464, 6364136223846793005
  %v1466 = xor i64 %v1465, %v1463
  %v1467 = extractelement <4 x i16> %v1451, i32 3
  %v1468 = zext i16 %v1467 to i64
  %v1469 = call i64 @llvm.fshl.i64(i64 %v1466, i64 %v1466, i64 7)
  %v1470 = mul i64 %v1469, 6364136223846793005
  %v1471 = xor i64 %v1470, %v1468
  %v1472 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 14), align 8
  %v1473 = extractelement <4 x i16> %v1472, i32 0
  %v1474 = zext i16 %v1473 to i64
  %v1475 = call i64 @llvm.fshl.i64(i64 %v1471, i64 %v1471, i64 7)
  %v1476 = mul i64 %v1475, 6364136223846793005
  %v1477 = xor i64 %v1476, %v1474
  %v1478 = extractelement <4 x i16> %v1472, i32 1
  %v1479 = zext i16 %v1478 to i64
  %v1480 = call i64 @llvm.fshl.i64(i64 %v1477, i64 %v1477, i64 7)
  %v1481 = mul i64 %v1480, 6364136223846793005
  %v1482 = xor i64 %v1481, %v1479
  %v1483 = extractelement <4 x i16> %v1472, i32 2
  %v1484 = zext i16 %v1483 to i64
  %v1485 = call i64 @llvm.fshl.i64(i64 %v1482, i64 %v1482, i64 7)
  %v1486 = mul i64 %v1485, 6364136223846793005
  %v1487 = xor i64 %v1486, %v1484
  %v1488 = extractelement <4 x i16> %v1472, i32 3
  %v1489 = zext i16 %v1488 to i64
  %v1490 = call i64 @llvm.fshl.i64(i64 %v1487, i64 %v1487, i64 7)
  %v1491 = mul i64 %v1490, 6364136223846793005
  %v1492 = xor i64 %v1491, %v1489
  %v1493 = load <4 x i16>, ptr getelementptr inbounds ([16 x <4 x i16>], ptr @g2, i64 0, i64 15), align 8
  %v1494 = extractelement <4 x i16> %v1493, i32 0
  %v1495 = zext i16 %v1494 to i64
  %v1496 = call i64 @llvm.fshl.i64(i64 %v1492, i64 %v1492, i64 7)
  %v1497 = mul i64 %v1496, 6364136223846793005
  %v1498 = xor i64 %v1497, %v1495
  %v1499 = extractelement <4 x i16> %v1493, i32 1
  %v1500 = zext i16 %v1499 to i64
  %v1501 = call i64 @llvm.fshl.i64(i64 %v1498, i64 %v1498, i64 7)
  %v1502 = mul i64 %v1501, 6364136223846793005
  %v1503 = xor i64 %v1502, %v1500
  %v1504 = extractelement <4 x i16> %v1493, i32 2
  %v1505 = zext i16 %v1504 to i64
  %v1506 = call i64 @llvm.fshl.i64(i64 %v1503, i64 %v1503, i64 7)
  %v1507 = mul i64 %v1506, 6364136223846793005
  %v1508 = xor i64 %v1507, %v1505
  %v1509 = extractelement <4 x i16> %v1493, i32 3
  %v1510 = zext i16 %v1509 to i64
  %v1511 = call i64 @llvm.fshl.i64(i64 %v1508, i64 %v1508, i64 7)
  %v1512 = mul i64 %v1511, 6364136223846793005
  %v1513 = xor i64 %v1512, %v1510
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1513)
  %v1514 = load i128, ptr @g3, align 16
  %v1515 = lshr i128 %v1514, 64
  %v1516 = trunc i128 %v1515 to i64
  %v1517 = trunc i128 %v1514 to i64
  %v1518 = xor i64 %v1516, %v1517
  %v1519 = call i64 @llvm.fshl.i64(i64 %v1513, i64 %v1513, i64 7)
  %v1520 = mul i64 %v1519, 6364136223846793005
  %v1521 = xor i64 %v1520, %v1518
  %v1522 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 1), align 16
  %v1523 = lshr i128 %v1522, 64
  %v1524 = trunc i128 %v1523 to i64
  %v1525 = trunc i128 %v1522 to i64
  %v1526 = xor i64 %v1524, %v1525
  %v1527 = call i64 @llvm.fshl.i64(i64 %v1521, i64 %v1521, i64 7)
  %v1528 = mul i64 %v1527, 6364136223846793005
  %v1529 = xor i64 %v1528, %v1526
  %v1530 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 2), align 16
  %v1531 = lshr i128 %v1530, 64
  %v1532 = trunc i128 %v1531 to i64
  %v1533 = trunc i128 %v1530 to i64
  %v1534 = xor i64 %v1532, %v1533
  %v1535 = call i64 @llvm.fshl.i64(i64 %v1529, i64 %v1529, i64 7)
  %v1536 = mul i64 %v1535, 6364136223846793005
  %v1537 = xor i64 %v1536, %v1534
  %v1538 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 3), align 16
  %v1539 = lshr i128 %v1538, 64
  %v1540 = trunc i128 %v1539 to i64
  %v1541 = trunc i128 %v1538 to i64
  %v1542 = xor i64 %v1540, %v1541
  %v1543 = call i64 @llvm.fshl.i64(i64 %v1537, i64 %v1537, i64 7)
  %v1544 = mul i64 %v1543, 6364136223846793005
  %v1545 = xor i64 %v1544, %v1542
  %v1546 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 4), align 16
  %v1547 = lshr i128 %v1546, 64
  %v1548 = trunc i128 %v1547 to i64
  %v1549 = trunc i128 %v1546 to i64
  %v1550 = xor i64 %v1548, %v1549
  %v1551 = call i64 @llvm.fshl.i64(i64 %v1545, i64 %v1545, i64 7)
  %v1552 = mul i64 %v1551, 6364136223846793005
  %v1553 = xor i64 %v1552, %v1550
  %v1554 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 5), align 16
  %v1555 = lshr i128 %v1554, 64
  %v1556 = trunc i128 %v1555 to i64
  %v1557 = trunc i128 %v1554 to i64
  %v1558 = xor i64 %v1556, %v1557
  %v1559 = call i64 @llvm.fshl.i64(i64 %v1553, i64 %v1553, i64 7)
  %v1560 = mul i64 %v1559, 6364136223846793005
  %v1561 = xor i64 %v1560, %v1558
  %v1562 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 6), align 16
  %v1563 = lshr i128 %v1562, 64
  %v1564 = trunc i128 %v1563 to i64
  %v1565 = trunc i128 %v1562 to i64
  %v1566 = xor i64 %v1564, %v1565
  %v1567 = call i64 @llvm.fshl.i64(i64 %v1561, i64 %v1561, i64 7)
  %v1568 = mul i64 %v1567, 6364136223846793005
  %v1569 = xor i64 %v1568, %v1566
  %v1570 = load i128, ptr getelementptr inbounds ([8 x i128], ptr @g3, i64 0, i64 7), align 16
  %v1571 = lshr i128 %v1570, 64
  %v1572 = trunc i128 %v1571 to i64
  %v1573 = trunc i128 %v1570 to i64
  %v1574 = xor i64 %v1572, %v1573
  %v1575 = call i64 @llvm.fshl.i64(i64 %v1569, i64 %v1569, i64 7)
  %v1576 = mul i64 %v1575, 6364136223846793005
  %v1577 = xor i64 %v1576, %v1574
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1577)
  %v1578 = load i1, ptr @g4, align 1
  %v1579 = sext i1 %v1578 to i64
  %v1580 = call i64 @llvm.fshl.i64(i64 %v1577, i64 %v1577, i64 7)
  %v1581 = mul i64 %v1580, 6364136223846793005
  %v1582 = xor i64 %v1581, %v1579
  %v1583 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g4, i64 0, i64 1), align 1
  %v1584 = sext i1 %v1583 to i64
  %v1585 = call i64 @llvm.fshl.i64(i64 %v1582, i64 %v1582, i64 7)
  %v1586 = mul i64 %v1585, 6364136223846793005
  %v1587 = xor i64 %v1586, %v1584
  %v1588 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g4, i64 0, i64 2), align 1
  %v1589 = sext i1 %v1588 to i64
  %v1590 = call i64 @llvm.fshl.i64(i64 %v1587, i64 %v1587, i64 7)
  %v1591 = mul i64 %v1590, 6364136223846793005
  %v1592 = xor i64 %v1591, %v1589
  %v1593 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g4, i64 0, i64 3), align 1
  %v1594 = sext i1 %v1593 to i64
  %v1595 = call i64 @llvm.fshl.i64(i64 %v1592, i64 %v1592, i64 7)
  %v1596 = mul i64 %v1595, 6364136223846793005
  %v1597 = xor i64 %v1596, %v1594
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1597)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i32> @llvm.fshl.v2i32(<2 x i32>, <2 x i32>, <2 x i32>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i32> @llvm.sadd.sat.v2i32(<2 x i32>, <2 x i32>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.bitreverse.v2i64(<2 x i64>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i32> @llvm.abs.v8i32(<8 x i32>, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i32> @llvm.bswap.v8i32(<8 x i32>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.cttz.i1(i1, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bitreverse.i16(i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.vector.reduce.smin.v2i64(<2 x i64>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshr.i8(i8, i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.umax.i8(i8, i8) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #2

; uselistorder directives
uselistorder ptr @printf, { 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.bitreverse.i32, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 179, 178, 177, 176, 175, 174, 173, 172, 171, 170, 169, 168, 167, 166, 165, 164, 163, 162, 161, 160, 159, 158, 157, 156, 155, 154, 153, 152, 151, 150, 149, 148, 147, 146, 145, 144, 143, 142, 141, 140, 139, 138, 137, 136, 135, 134, 133, 132, 131, 130, 129, 128, 127, 126, 125, 124, 123, 122, 121, 120, 119, 118, 117, 116, 115, 114, 113, 112, 111, 110, 109, 108, 107, 106, 105, 104, 103, 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { alwaysinline }
attributes #1 = { noinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
