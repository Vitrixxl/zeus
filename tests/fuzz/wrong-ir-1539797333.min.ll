; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-10/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-10/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [16 x i32] [i32 3, i32 2, i32 -2004810284, i32 3, i32 0, i32 -2147483648, i32 -2147483648, i32 134217728, i32 -1, i32 -1, i32 1048576, i32 134217728, i32 -2147483648, i32 -1125917006, i32 -2147483648, i32 3]
@g1 = global [8 x i32] [i32 1283841125, i32 -1, i32 -1, i32 -2147483648, i32 -2147483648, i32 134217728, i32 1691943505, i32 -1]
@g2 = global [4 x i128] [i128 -1, i128 9223372036854775807, i128 3, i128 2]
@g3 = global [32 x i1] [i1 false, i1 false, i1 false, i1 true, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 true, i1 true, i1 false, i1 false, i1 false, i1 true, i1 false, i1 true, i1 false, i1 true, i1 false, i1 true, i1 true, i1 true, i1 true, i1 true, i1 true, i1 true, i1 true, i1 false]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i64 @f0(i64 %p0, i32 %p1, i64 %p2, <8 x i16> %p3, i1 %p4, i32 %p5) {
entry:
  %v1 = and i32 %p1, 31
  %v2 = ashr i32 -2147483648, %v1
  %v3 = trunc i64 %p0 to i16
  %v4 = sub i16 %v3, %v3
  %v5 = and i16 %v4, %v4
  %v6 = and i64 %p2, 31
  %v7 = getelementptr inbounds i1, ptr @g3, i64 %v6
  %v8 = load i1, ptr %v7, align 1
  %v9 = and i64 %p2, 63
  %v10 = shl i64 %p2, %v9
  %v11 = insertelement <4 x i64> poison, i64 %p0, i32 0
  %v12 = shufflevector <4 x i64> %v11, <4 x i64> poison, <4 x i32> zeroinitializer
  %v13 = add <4 x i64> %v12, zeroinitializer
  %v14 = mul <4 x i64> <i64 6515538303228031391, i64 9223372036854775807, i64 -9223372036854775808, i64 -9223372036854775808>, %v13
  %v15 = call i32 @llvm.abs.i32(i32 2147483647, i1 false)
  %v16 = xor i64 %v10, %v10
  %v17 = and i32 %p1, 31
  %v18 = lshr i32 %p5, %v17
  %v19 = and i64 %v16, 15
  %v20 = getelementptr inbounds i32, ptr @g0, i64 %v19
  store i32 996506091, ptr %v20, align 4
  %v21 = and i64 %p0, 31
  %v22 = getelementptr inbounds i1, ptr @g3, i64 %v21
  %v23 = load i1, ptr %v22, align 1
  %v24 = zext i64 %v10 to i128
  %v25 = or i128 %v24, 1
  %v26 = lshr i128 %v24, 1
  %v27 = srem i128 %v26, %v25
  %v28 = add i64 %p2, %p0
  store i128 %v27, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 3), align 16
  %v29 = icmp ne i128 %v27, %v27
  %v30 = select i1 %v29, i128 %v27, i128 %v24
  %v31 = and i32 %v18, 15
  switch i32 %v31, label %b33 [
    i32 11, label %b34
    i32 6, label %b35
    i32 12, label %b34
    i32 13, label %b35
  ]

b34:                                              ; preds = %entry, %entry
  %v36 = and i64 %v28, 3
  %v37 = getelementptr inbounds i128, ptr @g2, i64 %v36
  %v38 = load i128, ptr %v37, align 16
  br label %b32

b35:                                              ; preds = %entry, %entry
  %v39 = mul i32 %v18, %v2
  %v40 = sext i1 %v8 to i8
  %v41 = or i8 %v40, %v40
  br label %b32

b33:                                              ; preds = %entry
  %v42 = call i64 @llvm.smin.i64(i64 %v16, i64 -3008162685173964143)
  br label %b32

b32:                                              ; preds = %b33, %b35, %b34
  %v43 = phi i128 [ %v38, %b34 ], [ %v24, %b35 ], [ %v30, %b33 ]
  %v44 = phi i128 [ %v30, %b34 ], [ %v24, %b35 ], [ %v30, %b33 ]
  %v45 = phi i128 [ %v30, %b34 ], [ %v27, %b35 ], [ %v27, %b33 ]
  %v46 = icmp sgt i128 -1, %v43
  %v47 = trunc i128 %v45 to i32
  %v48 = insertelement <4 x i32> poison, i32 %v47, i32 0
  %v49 = shufflevector <4 x i32> %v48, <4 x i32> poison, <4 x i32> zeroinitializer
  %v50 = add <4 x i32> %v49, <i32 -576514615, i32 -1, i32 1, i32 -1>
  %v51 = select i1 %v46, <4 x i32> <i32 -1, i32 -2147483648, i32 -1, i32 -2147483648>, <4 x i32> %v50
  %v52 = call i32 @llvm.ctpop.i32(i32 %v47)
  %v53 = and i32 %v18, 31
  %v54 = shl i32 %v15, %v53
  %v55 = shufflevector <4 x i64> zeroinitializer, <4 x i64> %v14, <4 x i32> <i32 0, i32 5, i32 2, i32 7>
  %v56 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 2), align 4
  %v57 = add i32 %v56, %v52
  %v58 = trunc i128 %v24 to i8
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v58, i64 64, i1 false)
  %v59 = add i64 %v28, -9223372036854775808
  %v60 = add i64 %v16, %v59
  %v61 = call i64 @llvm.ctlz.i64(i64 %v16, i1 false)
  %v62 = call i16 @llvm.ctlz.i16(i16 %v4, i1 false)
  store i1 %v8, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 4), align 1
  %v63 = insertelement <3 x i32> poison, i32 %v52, i32 0
  %v64 = shufflevector <3 x i32> %v63, <3 x i32> poison, <3 x i32> zeroinitializer
  %v65 = add <3 x i32> %v64, <i32 2035631566, i32 -1, i32 1048576>
  %v66 = mul <3 x i32> %v65, %v65
  %v67 = call i128 @llvm.bitreverse.i128(i128 2)
  %v68 = and i64 %v59, 3
  %v69 = getelementptr inbounds i128, ptr @g2, i64 %v68
  %v70 = load i128, ptr %v69, align 16
  %v71 = or <4 x i64> %v14, %v13
  %v72 = sub i8 48, %v58
  %v73 = zext i16 %v3 to i32
  br i1 %v8, label %b74, label %b75

b74:                                              ; preds = %b32
  %v77 = trunc i32 %v2 to i8
  %v78 = insertelement <16 x i8> poison, i8 %v77, i32 0
  %v79 = shufflevector <16 x i8> %v78, <16 x i8> poison, <16 x i32> zeroinitializer
  %v80 = add <16 x i8> %v79, zeroinitializer
  %v81 = and <16 x i8> %v80, splat (i8 7)
  %v82 = shl <16 x i8> %v80, %v81
  br label %b83

b83:                                              ; preds = %b83, %b74
  %i85 = phi i64 [ 0, %b74 ], [ %v90, %b83 ]
  %c86 = phi i64 [ %v28, %b74 ], [ %v89, %b83 ]
  %c87 = phi i8 [ %v58, %b74 ], [ %c87, %b83 ]
  %c88 = phi <4 x i32> [ %v50, %b74 ], [ %v50, %b83 ]
  %v89 = add i64 %v61, %v10
  %v90 = add i64 %i85, 3
  %v91 = icmp ne i64 %v90, 93
  br i1 %v91, label %b83, label %b84

b84:                                              ; preds = %b83
  %v92 = phi i64 [ %i85, %b83 ]
  %v93 = phi i8 [ %v77, %b83 ]
  %v94 = and i64 %v61, 7
  %v95 = getelementptr inbounds i32, ptr @g1, i64 %v94
  store i32 %v56, ptr %v95, align 4
  br label %b76

b75:                                              ; preds = %b32
  br label %b76

b76:                                              ; preds = %b75, %b84
  %v96 = phi i64 [ %v61, %b84 ], [ %v59, %b75 ]
  %v97 = phi i64 [ %v60, %b84 ], [ %v60, %b75 ]
  %v98 = phi i8 [ %v77, %b84 ], [ %v58, %b75 ]
  %v99 = trunc <4 x i64> %v71 to <4 x i8>
  br i1 %v29, label %b100, label %b101

b100:                                             ; preds = %b76
  br i1 true, label %b103, label %b104

b103:                                             ; preds = %b100
  %v106 = trunc i64 %v60 to i32
  br label %b105

b104:                                             ; preds = %b100
  %v107 = xor i64 %v60, %v28
  %v108 = mul i32 %v57, %v54
  br label %b105

b105:                                             ; preds = %b104, %b103
  %v109 = phi i32 [ %v73, %b103 ], [ %v57, %b104 ]
  br label %b102

b101:                                             ; preds = %b76
  %v110 = and i64 %v96, 31
  %v111 = getelementptr inbounds i1, ptr @g3, i64 %v110
  %v112 = load i1, ptr %v111, align 1
  %v113 = urem i32 %v56, 4
  %v114 = sub i32 %v57, %v47
  br label %b102

b102:                                             ; preds = %b101, %b105
  %v115 = phi i32 [ 1, %b105 ], [ %v73, %b101 ]
  %v116 = phi i32 [ %v57, %b105 ], [ %v114, %b101 ]
  %v117 = and i64 %v60, 7
  %v118 = getelementptr inbounds i32, ptr @g1, i64 %v117
  store i32 %v18, ptr %v118, align 4
  %v119 = and i64 9223372036854775807, 7
  %v120 = getelementptr inbounds i32, ptr @g1, i64 %v119
  %v121 = load i32, ptr %v120, align 4
  %v122 = and i64 %v96, 3
  %v123 = getelementptr inbounds i128, ptr @g2, i64 %v122
  store i128 %v27, ptr %v123, align 16
  %v124 = sub i64 %p2, %v60
  %v125 = sext i16 %v3 to i64
  %v126 = insertelement <2 x i64> poison, i64 %v125, i32 0
  %v127 = shufflevector <2 x i64> %v126, <2 x i64> poison, <2 x i32> zeroinitializer
  %v128 = add <2 x i64> %v127, <i64 137438953472, i64 -9223372036854775808>
  %v129 = call <2 x i64> @llvm.ctlz.v2i64(<2 x i64> %v128, i1 false)
  %v130 = call i1 @llvm.ctpop.i1(i1 %v46)
  %v131 = and i64 %v124, 7
  %v132 = getelementptr inbounds i32, ptr @g1, i64 %v131
  store i32 %v115, ptr %v132, align 4
  store i128 %v70, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 1), align 16
  %v133 = sext i8 %v72 to i32
  %v134 = insertelement <8 x i32> poison, i32 %v133, i32 0
  %v135 = shufflevector <8 x i32> %v134, <8 x i32> poison, <8 x i32> zeroinitializer
  %v136 = add <8 x i32> %v135, <i32 2147483647, i32 2, i32 128, i32 -2147483648, i32 512, i32 -1, i32 -2147483648, i32 2147483647>
  %v137 = mul <8 x i32> <i32 706402465, i32 134217728, i32 -1515984026, i32 2147483647, i32 2147483647, i32 2147483647, i32 2147483647, i32 -1588751388>, %v136
  %v138 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 4), align 4
  %v139 = call i128 @llvm.abs.i128(i128 %v70, i1 false)
  %v140 = call { i32, i1 } @llvm.uadd.with.overflow.i32(i32 2147483647, i32 %v133)
  %v141 = extractvalue { i32, i1 } %v140, 0
  %v142 = extractvalue { i32, i1 } %v140, 1
  br i1 true, label %b143, label %b145

b143:                                             ; preds = %b102
  %v146 = trunc i64 %v61 to i32
  %v147 = sub <4 x i16> <i16 -32768, i16 32767, i16 2, i16 -32768>, <i16 128, i16 -17272, i16 18340, i16 1>
  %v148 = and i64 %v124, 15
  %v149 = getelementptr inbounds i32, ptr @g0, i64 %v148
  %v150 = load i32, ptr %v149, align 4
  %v151 = add i32 %v141, %v56
  %v152 = lshr <4 x i32> %v50, splat (i32 2)
  %v153 = lshr <4 x i32> %v51, splat (i32 2)
  %v154 = add nuw <4 x i32> %v152, %v153
  %v155 = sub nsw <4 x i32> %v152, %v153
  br label %b145

b145:                                             ; preds = %b143, %b102
  %v156 = phi i32 [ %v141, %b102 ], [ %v151, %b143 ]
  %v157 = phi i32 [ %v133, %b102 ], [ %v151, %b143 ]
  ret i64 %v96
}

define i32 @f1(i64 %p0, i32 %p1, <4 x i64> %p2, <32 x i8> %p3, i64 %p4, i64 %p5) {
entry:
  %v158 = trunc i32 %p1 to i1
  br i1 %v158, label %b159, label %b160

b159:                                             ; preds = %entry
  %v162 = call i32 @llvm.abs.i32(i32 %p1, i1 false)
  %v163 = mul i64 %p5, %p5
  br label %b161

b160:                                             ; preds = %entry
  %v164 = mul i1 %v158, %v158
  %v165 = and i16 64, 15
  switch i16 %v165, label %b167 [
    i16 11, label %b168
    i16 7, label %b169
    i16 10, label %b170
    i16 3, label %b171
    i16 14, label %b168
    i16 12, label %b169
    i16 2, label %b170
  ]

b168:                                             ; preds = %b160, %b160
  %v172 = shufflevector <4 x i64> %p2, <4 x i64> %p2, <4 x i32> <i32 0, i32 4, i32 1, i32 5>
  br label %b166

b169:                                             ; preds = %b160, %b160
  %v173 = lshr <4 x i64> %p2, splat (i64 2)
  %v174 = lshr <4 x i64> %p2, splat (i64 2)
  %v175 = add nuw <4 x i64> %v173, %v174
  %v176 = sub nsw <4 x i64> %v173, %v174
  br label %b166

b170:                                             ; preds = %b160, %b160
  %v177 = and i64 %p0, 7
  %v178 = getelementptr inbounds i32, ptr @g1, i64 %v177
  store i32 %p1, ptr %v178, align 4
  %v179 = trunc i64 %p5 to i16
  %v180 = insertelement <8 x i16> poison, i16 %v179, i32 0
  %v181 = shufflevector <8 x i16> %v180, <8 x i16> poison, <8 x i32> zeroinitializer
  %v182 = add <8 x i16> %v181, <i16 -1, i16 -1, i16 3, i16 14375, i16 -32768, i16 1, i16 2, i16 -32768>
  %v183 = call i64 @f0(i64 %p4, i32 %p1, i64 %p5, <8 x i16> %v182, i1 false, i32 %p1)
  %v184 = add i1 %v164, %v158
  br label %b166

b171:                                             ; preds = %b160
  %v185 = trunc i64 %p0 to i8
  %v186 = insertelement <16 x i8> poison, i8 %v185, i32 0
  %v187 = shufflevector <16 x i8> %v186, <16 x i8> poison, <16 x i32> zeroinitializer
  %v188 = add <16 x i8> %v187, <i8 -128, i8 64, i8 2, i8 2, i8 -128, i8 106, i8 -128, i8 1, i8 4, i8 -59, i8 -128, i8 -128, i8 0, i8 1, i8 64, i8 -31>
  %v189 = extractelement <16 x i8> %v188, i32 1
  %v190 = trunc i64 %p0 to i32
  %v191 = insertelement <4 x i32> poison, i32 %v190, i32 0
  %v192 = shufflevector <4 x i32> %v191, <4 x i32> poison, <4 x i32> zeroinitializer
  %v193 = add <4 x i32> %v192, zeroinitializer
  %v194 = shufflevector <4 x i32> %v193, <4 x i32> <i32 -2147483648, i32 -1, i32 -1803763748, i32 -1>, <4 x i32> <i32 0, i32 5, i32 2, i32 7>
  br i1 %v158, label %b195, label %b196

b195:                                             ; preds = %b171
  br i1 %v158, label %b198, label %b199

b198:                                             ; preds = %b195
  %v201 = lshr <32 x i8> %p3, splat (i8 2)
  %v202 = lshr <32 x i8> %p3, splat (i8 2)
  %v203 = add nuw nsw <32 x i8> %v201, %v202
  %v204 = sub nsw <32 x i8> %v201, %v202
  store i1 %v158, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 20), align 1
  %v205 = icmp uge i64 %p0, %p0
  %v206 = sext i32 %p1 to i64
  %v207 = insertelement <2 x i64> poison, i64 %v206, i32 0
  %v208 = shufflevector <2 x i64> %v207, <2 x i64> poison, <2 x i32> zeroinitializer
  %v209 = add <2 x i64> %v208, <i64 2048, i64 -9223372036854775808>
  %v210 = select i1 %v205, <2 x i64> %v209, <2 x i64> %v209
  %v211 = sub i32 %v190, 2147483647
  br label %b200

b199:                                             ; preds = %b195
  %v212 = trunc i64 %p4 to i16
  %v213 = insertelement <4 x i16> poison, i16 %v212, i32 0
  %v214 = shufflevector <4 x i16> %v213, <4 x i16> poison, <4 x i32> zeroinitializer
  %v215 = add <4 x i16> %v214, <i16 -32768, i16 -1, i16 -13129, i16 32767>
  %v216 = shufflevector <4 x i16> <i16 8, i16 -32768, i16 32, i16 -32768>, <4 x i16> %v215, <4 x i32> <i32 3, i32 5, i32 4, i32 6>
  %v217 = xor i64 %p0, %p4
  %v218 = trunc i64 %p4 to i16
  %v219 = insertelement <8 x i16> poison, i16 %v218, i32 0
  %v220 = shufflevector <8 x i16> %v219, <8 x i16> poison, <8 x i32> zeroinitializer
  %v221 = add <8 x i16> %v220, <i16 25430, i16 2552, i16 20403, i16 -32768, i16 32767, i16 3, i16 -1, i16 32767>
  %v222 = and <8 x i16> %v221, splat (i16 15)
  %v223 = ashr <8 x i16> %v221, %v222
  %v224 = and i64 %p4, 15
  %v225 = getelementptr inbounds i32, ptr @g0, i64 %v224
  store i32 %p1, ptr %v225, align 4
  %v226 = or i32 %v190, 1
  %v227 = lshr i32 %p1, 1
  %v228 = srem i32 %v227, %v226
  br label %b200

b200:                                             ; preds = %b199, %b198
  %v229 = phi i32 [ %p1, %b198 ], [ %v228, %b199 ]
  %v230 = phi <2 x i64> [ %v209, %b198 ], [ <i64 -1, i64 -9223372036854775808>, %b199 ]
  %v231 = phi <32 x i8> [ %v204, %b198 ], [ %p3, %b199 ]
  br label %b197

b196:                                             ; preds = %b171
  %v232 = call <16 x i8> @llvm.abs.v16i8(<16 x i8> <i8 -1, i8 1, i8 2, i8 1, i8 -1, i8 -1, i8 -128, i8 3, i8 32, i8 127, i8 -1, i8 1, i8 3, i8 -64, i8 32, i8 127>, i1 false)
  %v233 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 2), align 1
  %v234 = add i1 true, %v233
  %v235 = icmp eq i1 %v158, %v164
  %v236 = sub i64 %p0, %p0
  br label %b197

b197:                                             ; preds = %b196, %b200
  %v237 = phi <2 x i64> [ %v230, %b200 ], [ <i64 2, i64 2462489767038414060>, %b196 ]
  br label %b166

b167:                                             ; preds = %b160
  %v238 = and i32 %p1, 15
  switch i32 %v238, label %b240 [
    i32 5, label %b241
    i32 1, label %b242
    i32 14, label %b241
    i32 12, label %b242
    i32 15, label %b241
  ]

b241:                                             ; preds = %b167, %b167, %b167
  %v243 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %p1, i32 %p1)
  %v244 = extractvalue { i32, i1 } %v243, 0
  %v245 = extractvalue { i32, i1 } %v243, 1
  %v246 = and i64 %p5, 15
  %v247 = getelementptr inbounds i32, ptr @g0, i64 %v246
  %v248 = load i32, ptr %v247, align 4
  br label %b239

b242:                                             ; preds = %b167, %b167
  %v249 = icmp ult <16 x i16> <i16 -32768, i16 -8069, i16 32767, i16 -1, i16 3, i16 -32768, i16 -32768, i16 0, i16 32767, i16 2, i16 -1, i16 14185, i16 32767, i16 22307, i16 32767, i16 16384>, <i16 1543, i16 -1, i16 -32768, i16 8192, i16 -1, i16 -32768, i16 23428, i16 -32768, i16 3, i16 -1, i16 -19290, i16 32767, i16 64, i16 256, i16 -32768, i16 1>
  br label %b239

b240:                                             ; preds = %b167
  %v250 = icmp uge i64 %p0, 9223372036854775807
  %v251 = select i1 %v250, i64 %p5, i64 %p4
  br i1 %v250, label %b252, label %b254

b252:                                             ; preds = %b240
  %v255 = insertelement <4 x i32> poison, i32 %p1, i32 0
  %v256 = shufflevector <4 x i32> %v255, <4 x i32> poison, <4 x i32> zeroinitializer
  %v257 = add <4 x i32> %v256, <i32 1872953411, i32 -1034398668, i32 2147483647, i32 -1>
  %v258 = and <4 x i32> %v257, %v257
  %v259 = and i32 %p1, %p1
  %v260 = and i32 %p1, 31
  %v261 = ashr i32 %v259, %v260
  %v262 = add i64 %p0, %v251
  br label %b254

b254:                                             ; preds = %b252, %b240
  %v263 = phi i32 [ %p1, %b240 ], [ 1637013737, %b252 ]
  %v264 = phi <4 x i32> [ <i32 -1, i32 -1, i32 536870912, i32 -1>, %b240 ], [ %v257, %b252 ]
  %v265 = phi i32 [ %p1, %b240 ], [ %v261, %b252 ]
  br label %b239

b239:                                             ; preds = %b254, %b242, %b241
  %v266 = phi i32 [ %p1, %b241 ], [ %p1, %b242 ], [ %v265, %b254 ]
  %v267 = phi i1 [ %v164, %b241 ], [ %v158, %b242 ], [ %v164, %b254 ]
  %v268 = phi i32 [ %v248, %b241 ], [ %p1, %b242 ], [ %v265, %b254 ]
  %v269 = and <4 x i64> %p2, splat (i64 63)
  %v270 = ashr <4 x i64> <i64 648925281109432562, i64 -9223372036854775808, i64 1, i64 0>, %v269
  br label %b166

b166:                                             ; preds = %b239, %b197, %b170, %b169, %b168
  %v271 = phi <4 x i64> [ %v172, %b168 ], [ %v175, %b169 ], [ %p2, %b170 ], [ %p2, %b197 ], [ %p2, %b239 ]
  %v272 = trunc i64 %p0 to i32
  %v273 = insertelement <3 x i32> poison, i32 %v272, i32 0
  %v274 = shufflevector <3 x i32> %v273, <3 x i32> poison, <3 x i32> zeroinitializer
  %v275 = add <3 x i32> %v274, <i32 -2147483648, i32 -1, i32 -1>
  %v276 = add <3 x i32> zeroinitializer, %v275
  br label %b161

b161:                                             ; preds = %b166, %b159
  %v277 = phi i64 [ %v163, %b159 ], [ %p5, %b166 ]
  %v278 = phi i32 [ %v162, %b159 ], [ %v272, %b166 ]
  %v279 = phi i64 [ %p4, %b159 ], [ %p0, %b166 ]
  %v280 = and i64 %p4, 15
  %v281 = getelementptr inbounds i32, ptr @g0, i64 %v280
  %v282 = load i32, ptr %v281, align 4
  %v283 = and <4 x i64> %p2, splat (i64 63)
  %v284 = shl <4 x i64> %p2, %v283
  %v285 = shufflevector <4 x i64> %v284, <4 x i64> %p2, <4 x i32> <i32 4, i32 0, i32 4, i32 0>
  %v286 = and i64 %v279, 7
  %v287 = getelementptr inbounds i32, ptr @g1, i64 %v286
  store i32 %v282, ptr %v287, align 4
  %v288 = and i64 %v279, 31
  %v289 = getelementptr inbounds i1, ptr @g3, i64 %v288
  store i1 %v158, ptr %v289, align 1
  %v290 = and i64 %p5, 7
  %v291 = getelementptr inbounds i32, ptr @g1, i64 %v290
  %v292 = load i32, ptr %v291, align 4
  %v293 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 29), align 1
  %v294 = trunc i64 %p0 to i16
  %v295 = insertelement <16 x i16> poison, i16 %v294, i32 0
  %v296 = shufflevector <16 x i16> %v295, <16 x i16> poison, <16 x i32> zeroinitializer
  %v297 = add <16 x i16> %v296, zeroinitializer
  %v298 = icmp ult <16 x i16> zeroinitializer, %v297
  %v299 = trunc i64 %p4 to i32
  %v300 = insertelement <3 x i32> poison, i32 %v299, i32 0
  %v301 = shufflevector <3 x i32> %v300, <3 x i32> poison, <3 x i32> zeroinitializer
  %v302 = add <3 x i32> %v301, zeroinitializer
  %v303 = mul <3 x i32> %v302, %v302
  %v304 = call i32 @llvm.fshr.i32(i32 %v299, i32 %v299, i32 %v292)
  %v305 = and i64 %p0, 31
  %v306 = getelementptr inbounds i1, ptr @g3, i64 %v305
  store i1 %v158, ptr %v306, align 1
  %v307 = mul i1 %v158, %v158
  br i1 %v293, label %b308, label %b309

b308:                                             ; preds = %b161
  %v311 = or i32 %v292, 1
  %v312 = lshr i32 %v282, 1
  %v313 = srem i32 %v312, %v311
  %v314 = sext i1 %v293 to i32
  %v315 = insertelement <4 x i32> poison, i32 %v314, i32 0
  %v316 = shufflevector <4 x i32> %v315, <4 x i32> poison, <4 x i32> zeroinitializer
  %v317 = add <4 x i32> %v316, <i32 1, i32 -2147483648, i32 2147483647, i32 -2147483648>
  %v318 = add <4 x i32> zeroinitializer, %v317
  %v319 = shufflevector <4 x i32> <i32 32768, i32 256, i32 -1, i32 1>, <4 x i32> %v318, <4 x i32> <i32 2, i32 1, i32 6, i32 6>
  %v320 = and i32 %v314, %v314
  br label %b310

b309:                                             ; preds = %b161
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g1, i64 28, i1 false)
  %v321 = icmp ult i64 %p5, %v277
  %v322 = select i1 %v321, i64 0, i64 %p5
  br label %b310

b310:                                             ; preds = %b309, %b308
  %v323 = phi i32 [ %v313, %b308 ], [ %v292, %b309 ]
  %v324 = phi <4 x i32> [ %v319, %b308 ], [ <i32 -1, i32 2147483647, i32 -2147483648, i32 64>, %b309 ]
  %v325 = phi <4 x i32> [ %v318, %b308 ], [ <i32 -2147483648, i32 16777216, i32 8192, i32 1811005049>, %b309 ]
  %v326 = xor i32 %v304, %p1
  %v327 = and i64 %v277, 31
  %v328 = getelementptr inbounds i1, ptr @g3, i64 %v327
  store i1 %v158, ptr %v328, align 1
  %v329 = add i16 %v294, %v294
  %v330 = shufflevector <16 x i16> zeroinitializer, <16 x i16> %v297, <16 x i32> <i32 16, i32 7, i32 5, i32 11, i32 31, i32 8, i32 4, i32 15, i32 28, i32 16, i32 30, i32 6, i32 26, i32 16, i32 23, i32 24>
  %v331 = and i64 %p4, 3
  %v332 = getelementptr inbounds i128, ptr @g2, i64 %v331
  %v333 = sext i32 %v304 to i128
  store i128 %v333, ptr %v332, align 16
  %v334 = icmp sgt i32 -1, %v282
  %v337 = insertelement <8 x i32> poison, i32 %p1, i32 0
  %v338 = shufflevector <8 x i32> %v337, <8 x i32> poison, <8 x i32> zeroinitializer
  %v339 = add <8 x i32> %v338, <i32 2147483647, i32 -662664684, i32 268435456, i32 2, i32 8388608, i32 -2147483648, i32 -2147483648, i32 -1>
  br label %b335

b335:                                             ; preds = %b352, %b310
  %i340 = phi i16 [ 0, %b310 ], [ %v353, %b352 ]
  %c341 = phi i64 [ %p5, %b310 ], [ -1314952371787964844, %b352 ]
  %c342 = phi <8 x i32> [ %v339, %b310 ], [ %c342, %b352 ]
  %c343 = phi i32 [ %v304, %b310 ], [ %v304, %b352 ]
  %v344 = trunc i32 %v304 to i8
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v344, i64 64, i1 false)
  %v345 = and i64 %v277, 63
  %v346 = ashr i64 %p0, %v345
  %v347 = insertelement <8 x i8> poison, i8 %v344, i32 0
  %v348 = shufflevector <8 x i8> %v347, <8 x i8> poison, <8 x i32> zeroinitializer
  %v349 = add <8 x i8> %v348, <i8 -119, i8 -128, i8 -1, i8 6, i8 -128, i8 127, i8 -1, i8 -128>
  %v350 = and <8 x i8> %v349, splat (i8 7)
  %v351 = ashr <8 x i8> %v349, %v350
  br i1 %v334, label %b336, label %b352

b352:                                             ; preds = %b335
  %v353 = add i16 %i340, 1
  %v354 = icmp ne i16 %v353, 39
  br i1 %v354, label %b335, label %b336

b336:                                             ; preds = %b352, %b335
  %v355 = phi i32 [ %v323, %b335 ], [ 128, %b352 ]
  %v356 = phi i64 [ %v346, %b335 ], [ %v279, %b352 ]
  ret i32 %v292
}

define i128 @f2(<3 x i32> %p0, i64 %p1, i64 %p2, i8 %p3, <4 x i16> %p4, i8 %p5) {
entry:
  %v357 = zext i8 %p3 to i64
  %v358 = insertelement <4 x i64> poison, i64 %v357, i32 0
  %v359 = shufflevector <4 x i64> %v358, <4 x i64> poison, <4 x i32> zeroinitializer
  %v360 = add <4 x i64> %v359, <i64 9223372036854775807, i64 -1645520893205650703, i64 3, i64 -1>
  %v361 = icmp sgt <4 x i64> %v360, %v360
  %v362 = select <4 x i1> %v361, <4 x i64> %v360, <4 x i64> %v360
  %v363 = trunc i64 %p2 to i1
  %v364 = icmp ule i1 %v363, %v363
  %v365 = select i1 %v364, i1 %v364, i1 %v364
  %v366 = and i64 %p2, 7
  %v367 = getelementptr inbounds i32, ptr @g1, i64 %v366
  %v368 = trunc i64 %p2 to i32
  store i32 %v368, ptr %v367, align 4
  %v369 = or <3 x i32> %p0, %p0
  store i1 %v364, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 3), align 1
  %v370 = xor i8 %p5, %p3
  %v371 = and i64 %v357, 63
  %v372 = lshr i64 %p1, %v371
  %v373 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 3), align 4
  %v374 = and i64 %v372, 7
  %v375 = getelementptr inbounds i32, ptr @g1, i64 %v374
  %v376 = load i32, ptr %v375, align 4
  %v377 = sext i8 %v370 to i16
  %v378 = and i16 %v377, 15
  switch i16 %v378, label %b380 [
    i16 13, label %b381
    i16 5, label %b382
  ]

b381:                                             ; preds = %entry
  %v384 = mul i64 %p1, %p1
  %v385 = trunc i64 %v372 to i8
  %v386 = insertelement <16 x i8> poison, i8 %v385, i32 0
  %v387 = shufflevector <16 x i8> %v386, <16 x i8> poison, <16 x i32> zeroinitializer
  %v388 = add <16 x i8> %v387, <i8 127, i8 74, i8 -128, i8 127, i8 -1, i8 -128, i8 -128, i8 8, i8 2, i8 127, i8 16, i8 -117, i8 127, i8 127, i8 -128, i8 1>
  %v389 = shufflevector <16 x i8> %v388, <16 x i8> %v388, <16 x i32> <i32 0, i32 17, i32 2, i32 19, i32 4, i32 21, i32 6, i32 23, i32 8, i32 25, i32 10, i32 27, i32 12, i32 29, i32 14, i32 31>
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g2, i64 29, i1 false)
  br label %b379

b382:                                             ; preds = %entry
  %v390 = sub i64 %p1, -1
  %v391 = and i64 %p2, 63
  %v392 = shl i64 %v390, %v391
  br label %b379

b380:                                             ; preds = %entry
  %v393 = and i64 %v372, 15
  switch i64 %v393, label %b395 [
    i64 8, label %b396
    i64 2, label %b396
    i64 7, label %b396
    i64 14, label %b396
    i64 15, label %b396
    i64 4, label %b396
    i64 9, label %b396
    i64 11, label %b396
  ]

b396:                                             ; preds = %b380, %b380, %b380, %b380, %b380, %b380, %b380, %b380
  %v397 = insertelement <16 x i8> zeroinitializer, i8 -128, i32 13
  br label %b394

b395:                                             ; preds = %b380
  %v398 = xor i128 0, 0
  br label %b394

b394:                                             ; preds = %b395, %b396
  %v399 = phi <16 x i8> [ %v397, %b396 ], [ <i8 2, i8 4, i8 8, i8 9, i8 7, i8 -1, i8 127, i8 -128, i8 1, i8 64, i8 -128, i8 1, i8 1, i8 -1, i8 -128, i8 -128>, %b395 ]
  %v400 = phi <16 x i8> [ %v397, %b396 ], [ <i8 127, i8 3, i8 127, i8 -128, i8 -1, i8 127, i8 -1, i8 127, i8 127, i8 3, i8 127, i8 -1, i8 3, i8 37, i8 16, i8 -30>, %b395 ]
  %v401 = phi <16 x i8> [ %v397, %b396 ], [ zeroinitializer, %b395 ]
  %v402 = add i64 %v372, 536870912
  br label %b379

b379:                                             ; preds = %b394, %b382, %b381
  %v403 = phi i64 [ %v384, %b381 ], [ %v390, %b382 ], [ %v402, %b394 ]
  %v404 = zext i8 %p3 to i16
  %v405 = insertelement <8 x i16> poison, i16 %v404, i32 0
  %v406 = shufflevector <8 x i16> %v405, <8 x i16> poison, <8 x i32> zeroinitializer
  %v407 = add <8 x i16> %v406, <i16 128, i16 -32768, i16 2, i16 -32768, i16 3, i16 -32768, i16 -32768, i16 -32768>
  %v408 = shufflevector <8 x i16> zeroinitializer, <8 x i16> %v407, <8 x i32> <i32 11, i32 14, i32 0, i32 8, i32 9, i32 8, i32 9, i32 13>
  %v409 = and i64 %v357, 7
  %v410 = getelementptr inbounds i32, ptr @g1, i64 %v409
  store i32 %v373, ptr %v410, align 4
  %v411 = trunc i64 %v372 to i8
  %v412 = insertelement <16 x i8> poison, i8 %v411, i32 0
  %v413 = shufflevector <16 x i8> %v412, <16 x i8> poison, <16 x i32> zeroinitializer
  %v414 = add <16 x i8> %v413, <i8 -1, i8 2, i8 -1, i8 -128, i8 -1, i8 28, i8 127, i8 3, i8 2, i8 1, i8 127, i8 127, i8 127, i8 2, i8 0, i8 0>
  %v415 = lshr <16 x i8> <i8 0, i8 -1, i8 1, i8 127, i8 -128, i8 2, i8 127, i8 -1, i8 -1, i8 48, i8 1, i8 127, i8 127, i8 0, i8 127, i8 -128>, splat (i8 2)
  %v416 = lshr <16 x i8> %v414, splat (i8 2)
  %v417 = add nsw <16 x i8> %v415, %v416
  %v418 = sub nsw <16 x i8> %v415, %v416
  %v419 = lshr <8 x i16> <i16 2, i16 32767, i16 -9641, i16 32767, i16 -32768, i16 3, i16 -1, i16 2>, splat (i16 2)
  %v420 = lshr <8 x i16> %v408, splat (i16 2)
  %v421 = add nuw nsw <8 x i16> %v419, %v420
  %v422 = sub nsw <8 x i16> %v419, %v420
  %v423 = trunc i64 %p2 to i8
  %v424 = insertelement <8 x i8> poison, i8 %v423, i32 0
  %v425 = shufflevector <8 x i8> %v424, <8 x i8> poison, <8 x i32> zeroinitializer
  %v426 = add <8 x i8> %v425, <i8 2, i8 2, i8 -128, i8 -1, i8 -1, i8 127, i8 -1, i8 1>
  %v427 = call <8 x i8> @llvm.cttz.v8i8(<8 x i8> %v426, i1 false)
  %v428 = sext i16 %v377 to i64
  %v429 = insertelement <2 x i64> poison, i64 %v428, i32 0
  %v430 = shufflevector <2 x i64> %v429, <2 x i64> poison, <2 x i32> zeroinitializer
  %v431 = add <2 x i64> %v430, <i64 2, i64 -1>
  %v432 = icmp sle <2 x i64> %v431, %v431
  %v433 = select <2 x i1> %v432, <2 x i64> %v431, <2 x i64> %v431
  %v434 = and i64 %v403, 7
  %v435 = getelementptr inbounds i32, ptr @g1, i64 %v434
  %v436 = load i32, ptr %v435, align 4
  %v437 = icmp ult i32 %v376, %v376
  %v438 = select i1 %v437, i32 -2147483648, i32 %v436
  %v439 = add i16 %v404, %v377
  %v440 = sub i32 %v376, %v438
  %v441 = mul i64 %p1, %p2
  %v442 = sext i64 %v428 to i128
  %v443 = icmp ugt i128 %v442, -9223372036854775808
  %v444 = select i1 %v443, i128 %v442, i128 %v442
  %v445 = icmp eq i1 %v365, %v443
  store i1 %v445, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 15), align 1
  %v446 = add <4 x i64> <i64 1099511627776, i64 -9223372036854775808, i64 -5199012741191700757, i64 7342815818047398445>, <i64 9223372036854775807, i64 -1, i64 -1, i64 9223372036854775807>
  br i1 %v364, label %b447, label %b448

b447:                                             ; preds = %b379
  %v450 = icmp ne i32 %v440, %v376
  %v451 = select i1 %v450, i32 %v436, i32 %v436
  %v452 = shufflevector <8 x i16> %v421, <8 x i16> %v408, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  br label %b449

b448:                                             ; preds = %b379
  %v453 = and i64 %v372, 63
  %v454 = shl i64 %v403, %v453
  %v455 = call i32 @llvm.abs.i32(i32 %v436, i1 false)
  %v456 = add i16 %v439, %v439
  %v457 = and i64 %v454, 15
  %v458 = getelementptr inbounds i32, ptr @g0, i64 %v457
  store i32 %v436, ptr %v458, align 4
  br label %b449

b449:                                             ; preds = %b448, %b447
  %v459 = phi i32 [ %v438, %b447 ], [ %v438, %b448 ]
  %v460 = and i64 %v372, 15
  %v461 = getelementptr inbounds i32, ptr @g0, i64 %v460
  %v462 = load i32, ptr %v461, align 4
  %v463 = call i16 @llvm.umin.i16(i16 %v439, i16 %v377)
  %v466 = trunc i32 %v376 to i16
  %v467 = insertelement <16 x i16> poison, i16 %v466, i32 0
  %v468 = shufflevector <16 x i16> %v467, <16 x i16> poison, <16 x i32> zeroinitializer
  %v469 = add <16 x i16> %v468, <i16 -2775, i16 -1, i16 32, i16 -1, i16 1, i16 -1, i16 3, i16 27706, i16 -1, i16 -32768, i16 256, i16 -24168, i16 -32768, i16 32767, i16 -32768, i16 3>
  %v470 = trunc i64 %p1 to i8
  %v471 = insertelement <32 x i8> poison, i8 %v470, i32 0
  %v472 = shufflevector <32 x i8> %v471, <32 x i8> poison, <32 x i32> zeroinitializer
  %v473 = add <32 x i8> %v472, zeroinitializer
  br label %b464

b464:                                             ; preds = %b481, %b449
  %i474 = phi i8 [ 0, %b449 ], [ %v529, %b481 ]
  %c475 = phi i32 [ %v368, %b449 ], [ %v459, %b481 ]
  %c476 = phi <16 x i16> [ %v469, %b449 ], [ %v469, %b481 ]
  %c477 = phi <8 x i32> [ zeroinitializer, %b449 ], [ %c477, %b481 ]
  %c478 = phi <32 x i8> [ %v473, %b449 ], [ %v473, %b481 ]
  br i1 %v365, label %b479, label %b480

b479:                                             ; preds = %b464
  %v482 = and i16 32767, 15
  %v483 = shl i16 %v463, %v482
  %v484 = sub i64 %v441, %v428
  %v485 = and i64 -1, 15
  switch i64 %v485, label %b487 [
    i64 5, label %b488
    i64 15, label %b489
    i64 1, label %b490
    i64 3, label %b491
    i64 10, label %b488
    i64 9, label %b489
    i64 13, label %b490
  ]

b488:                                             ; preds = %b479, %b479
  %v492 = and i64 -9116180545570572198, 3
  %v493 = getelementptr inbounds i128, ptr @g2, i64 %v492
  %v494 = load i128, ptr %v493, align 16
  %v495 = add <8 x i16> %v422, %v421
  %v496 = add i64 %v403, %v484
  br label %b486

b489:                                             ; preds = %b479, %b479
  %v497 = and i64 %v428, 3
  %v498 = getelementptr inbounds i128, ptr @g2, i64 %v497
  store i128 %v442, ptr %v498, align 16
  br i1 true, label %b499, label %b500

b499:                                             ; preds = %b489
  %v502 = sub <2 x i64> %v433, %v433
  %v503 = and i64 %v403, 63
  %v504 = lshr i64 %v372, %v503
  br label %b501

b500:                                             ; preds = %b489
  br label %b501

b501:                                             ; preds = %b500, %b499
  %v505 = phi <2 x i64> [ %v433, %b499 ], [ %v431, %b500 ]
  %v506 = and i64 %v441, 3
  %v507 = getelementptr inbounds i128, ptr @g2, i64 %v506
  store i128 %v442, ptr %v507, align 16
  br label %b486

b490:                                             ; preds = %b479, %b479
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v470, i64 64, i1 false)
  %v508 = mul i32 %v440, %v440
  %v509 = call i32 @f1(i64 %v441, i32 %v436, <4 x i64> %v362, <32 x i8> %v473, i64 %v357, i64 %v372)
  br label %b486

b491:                                             ; preds = %b479
  %v510 = and i64 %p2, 7
  %v511 = getelementptr inbounds i32, ptr @g1, i64 %v510
  store i32 %v459, ptr %v511, align 4
  %v512 = and i64 %v428, 15
  %v513 = getelementptr inbounds i32, ptr @g0, i64 %v512
  store i32 %v438, ptr %v513, align 4
  %v514 = add i32 %c475, %v459
  br label %b486

b487:                                             ; preds = %b479
  %v515 = lshr i64 %v484, 2
  %v516 = lshr i64 2, 2
  %v517 = add nuw i64 %v515, %v516
  %v518 = sub nsw i64 %v515, %v516
  br label %b486

b486:                                             ; preds = %b487, %b491, %b490, %b501, %b488
  %v519 = phi <8 x i16> [ %v422, %b488 ], [ %v408, %b501 ], [ %v421, %b490 ], [ %v421, %b491 ], [ %v408, %b487 ]
  %v520 = phi i64 [ %v496, %b488 ], [ %v428, %b501 ], [ %v428, %b490 ], [ %v441, %b491 ], [ %v518, %b487 ]
  %v521 = phi i128 [ %v444, %b488 ], [ %v442, %b501 ], [ %v444, %b490 ], [ 9223372036854775807, %b491 ], [ %v444, %b487 ]
  br label %b481

b480:                                             ; preds = %b464
  %v522 = shufflevector <4 x i16> <i16 -13397, i16 1, i16 13190, i16 15548>, <4 x i16> %p4, <4 x i32> <i32 5, i32 3, i32 3, i32 3>
  %v523 = add i32 211011303, %v376
  br label %b481

b481:                                             ; preds = %b480, %b486
  %v524 = phi i128 [ 3309185145709757509, %b486 ], [ %v444, %b480 ]
  %v525 = phi <8 x i16> [ %v421, %b486 ], [ %v408, %b480 ]
  %v526 = phi i64 [ %v484, %b486 ], [ %v428, %b480 ]
  %v527 = icmp slt i32 %v462, %v459
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g2, i64 64, i1 false)
  %v528 = add i32 1, %v440
  %v529 = add i8 %i474, 1
  %v530 = icmp ne i8 %v529, 15
  br i1 %v530, label %b464, label %b465

b465:                                             ; preds = %b481
  %v531 = phi i32 [ %v528, %b481 ]
  %v532 = phi <8 x i16> [ %v525, %b481 ]
  store i32 %v440, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 9), align 4
  %v533 = add i64 %v372, %v372
  %v534 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 3), align 4
  %v535 = and i64 %v441, 31
  %v536 = getelementptr inbounds i1, ptr @g3, i64 %v535
  %v537 = load i1, ptr %v536, align 1
  %v538 = or i64 %v403, %v403
  %v539 = sub i128 %v442, -1
  %v540 = insertelement <4 x i32> poison, i32 %v440, i32 0
  %v541 = shufflevector <4 x i32> %v540, <4 x i32> poison, <4 x i32> zeroinitializer
  %v542 = add <4 x i32> %v541, <i32 -1, i32 -1593505111, i32 0, i32 -880415991>
  %v543 = and i32 %v534, 3
  %v544 = extractelement <4 x i32> %v542, i32 %v543
  %v545 = add i8 %p5, 1
  ret i128 3
}

define i128 @f3(i32 %p0, i64 %p1, <8 x i32> %p2, i1 %p3, <2 x i32> %p4, i64 %p5, <3 x i32> %p6) {
entry:
  %v546 = trunc i64 %p5 to i8
  %v547 = sext i8 %v546 to i16
  %v548 = insertelement <4 x i16> poison, i16 %v547, i32 0
  %v549 = shufflevector <4 x i16> %v548, <4 x i16> poison, <4 x i32> zeroinitializer
  %v550 = add <4 x i16> %v549, <i16 4, i16 0, i16 -32768, i16 32767>
  %v551 = call i128 @f2(<3 x i32> %p6, i64 %p5, i64 %p1, i8 %v546, <4 x i16> %v550, i8 %v546)
  %v552 = or i32 %p0, 1
  %v553 = urem i32 %p0, %v552
  %v554 = and i64 %p5, 15
  %v555 = getelementptr inbounds i32, ptr @g0, i64 %v554
  store i32 %p0, ptr %v555, align 4
  %v556 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %p5, i64 %p1)
  %v557 = extractvalue { i64, i1 } %v556, 0
  %v558 = extractvalue { i64, i1 } %v556, 1
  %v559 = insertelement <4 x i64> poison, i64 %p5, i32 0
  %v560 = shufflevector <4 x i64> %v559, <4 x i64> poison, <4 x i32> zeroinitializer
  %v561 = add <4 x i64> %v560, zeroinitializer
  %v562 = and <4 x i64> <i64 -9223372036854775808, i64 -1, i64 3, i64 -1>, splat (i64 63)
  %v563 = shl <4 x i64> %v561, %v562
  %v564 = trunc i128 %v551 to i64
  %v565 = insertelement <2 x i64> poison, i64 %v564, i32 0
  %v566 = shufflevector <2 x i64> %v565, <2 x i64> poison, <2 x i32> zeroinitializer
  %v567 = add <2 x i64> %v566, <i64 8192, i64 -1>
  %v568 = xor <2 x i64> %v567, %v567
  %v569 = sub i32 %v553, %p0
  %v570 = and i32 %v569, 1
  %v571 = extractelement <2 x i32> %p4, i32 %v570
  %v572 = mul <2 x i32> %p4, %p4
  %v573 = zext i32 %v571 to i64
  %v574 = or i64 %v573, 1
  %v575 = urem i64 9223372036854775807, %v574
  %v576 = call i64 @llvm.abs.i64(i64 %v564, i1 false)
  %v577 = icmp sgt i1 true, %p3
  %v578 = select i1 %v577, i1 %v558, i1 false
  %v579 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 1), align 16
  %v580 = xor i32 %v553, -1
  br i1 %p3, label %b581, label %b582

b581:                                             ; preds = %entry
  %v584 = and i64 %v564, 3
  %v585 = getelementptr inbounds i128, ptr @g2, i64 %v584
  %v586 = load i128, ptr %v585, align 16
  %v587 = sext i1 %v577 to i8
  %v588 = insertelement <32 x i8> poison, i8 %v587, i32 0
  %v589 = shufflevector <32 x i8> %v588, <32 x i8> poison, <32 x i32> zeroinitializer
  %v590 = add <32 x i8> %v589, <i8 0, i8 -1, i8 3, i8 0, i8 1, i8 -128, i8 -6, i8 127, i8 -128, i8 -1, i8 69, i8 1, i8 -1, i8 1, i8 16, i8 -98, i8 -1, i8 -83, i8 -128, i8 3, i8 3, i8 -1, i8 -89, i8 16, i8 -128, i8 2, i8 127, i8 -1, i8 -128, i8 -1, i8 -128, i8 1>
  %v591 = shufflevector <32 x i8> %v590, <32 x i8> %v590, <32 x i32> <i32 46, i32 44, i32 21, i32 56, i32 39, i32 20, i32 22, i32 44, i32 28, i32 40, i32 5, i32 11, i32 53, i32 0, i32 36, i32 37, i32 32, i32 7, i32 21, i32 1, i32 43, i32 1, i32 54, i32 1, i32 23, i32 7, i32 20, i32 38, i32 46, i32 2, i32 31, i32 38>
  br i1 %v577, label %b592, label %b593

b592:                                             ; preds = %b581
  %v595 = icmp eq i64 %v576, %v573
  %v596 = select i1 %v595, i128 %v586, i128 %v586
  %v597 = and i64 %v573, 3
  %v598 = getelementptr inbounds i128, ptr @g2, i64 %v597
  store i128 %v551, ptr %v598, align 16
  %v599 = sub i64 -9223372036854775808, 1
  %v600 = icmp sge i1 %v595, %v558
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v546, i64 32, i1 false)
  br label %b594

b593:                                             ; preds = %b581
  %v601 = insertelement <4 x i32> poison, i32 %v580, i32 0
  %v602 = shufflevector <4 x i32> %v601, <4 x i32> poison, <4 x i32> zeroinitializer
  %v603 = add <4 x i32> %v602, <i32 393219981, i32 -1761763667, i32 4096, i32 -1>
  %v604 = icmp ule <4 x i32> %v603, %v603
  %v605 = call i128 @llvm.bitreverse.i128(i128 %v551)
  br label %b594

b594:                                             ; preds = %b593, %b592
  %v606 = phi i1 [ %v600, %b592 ], [ %v578, %b593 ]
  %v607 = phi i1 [ %v595, %b592 ], [ %v558, %b593 ]
  br label %b583

b582:                                             ; preds = %entry
  %v608 = and i32 %v571, 31
  %v609 = shl i32 %v571, %v608
  store i32 %v569, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 10), align 4
  br i1 %v578, label %b610, label %b611

b610:                                             ; preds = %b582
  %v613 = or i32 %v609, %v569
  %v614 = sext i8 2 to i32
  br label %b612

b611:                                             ; preds = %b582
  %v615 = and i64 %v576, 15
  %v616 = getelementptr inbounds i32, ptr @g0, i64 %v615
  %v617 = load i32, ptr %v616, align 4
  br i1 false, label %b618, label %b619

b618:                                             ; preds = %b611
  %v621 = and i64 %v576, 3
  %v622 = getelementptr inbounds i128, ptr @g2, i64 %v621
  store i128 -1, ptr %v622, align 16
  %v623 = and i64 %v573, 15
  %v624 = getelementptr inbounds i32, ptr @g0, i64 %v623
  store i32 %v609, ptr %v624, align 4
  br label %b620

b619:                                             ; preds = %b611
  %v625 = call i32 @llvm.fshl.i32(i32 134217728, i32 %p0, i32 %v553)
  br label %b620

b620:                                             ; preds = %b619, %b618
  %v626 = phi i32 [ %v580, %b618 ], [ %v609, %b619 ]
  br label %b612

b612:                                             ; preds = %b620, %b610
  %v627 = phi i32 [ %v613, %b610 ], [ %v609, %b620 ]
  br label %b583

b583:                                             ; preds = %b612, %b594
  %v628 = phi i8 [ %v546, %b594 ], [ %v546, %b612 ]
  %v629 = phi i128 [ %v551, %b594 ], [ -9223372036854775808, %b612 ]
  %v630 = phi <32 x i8> [ %v590, %b594 ], [ <i8 2, i8 127, i8 1, i8 -128, i8 -1, i8 -128, i8 127, i8 82, i8 -128, i8 -4, i8 -1, i8 -128, i8 -128, i8 127, i8 -128, i8 2, i8 2, i8 32, i8 127, i8 -1, i8 127, i8 -1, i8 64, i8 16, i8 0, i8 -105, i8 1, i8 1, i8 127, i8 2, i8 11, i8 -1>, %b612 ]
  %v631 = zext i1 %v558 to i16
  %v632 = insertelement <8 x i16> poison, i16 %v631, i32 0
  %v633 = shufflevector <8 x i16> %v632, <8 x i16> poison, <8 x i32> zeroinitializer
  %v634 = add <8 x i16> %v633, zeroinitializer
  %v635 = and i32 %v580, 7
  %v636 = insertelement <8 x i16> %v634, i16 %v547, i32 %v635
  %v637 = zext i1 %p3 to i32
  %v638 = insertelement <4 x i32> poison, i32 %v637, i32 0
  %v639 = shufflevector <4 x i32> %v638, <4 x i32> poison, <4 x i32> zeroinitializer
  %v640 = add <4 x i32> %v639, <i32 2147483647, i32 4194304, i32 32, i32 -2147483648>
  %v641 = and <4 x i32> %v640, %v640
  %v642 = call i128 @f2(<3 x i32> %p6, i64 134217728, i64 %v575, i8 %v546, <4 x i16> %v550, i8 %v628)
  %v643 = and i64 %v573, 63
  %v644 = lshr i64 %v573, %v643
  %v645 = and i64 -1, 63
  %v646 = shl i64 %p1, %v645
  %v647 = sub i64 %v573, 9223372036854775807
  %v648 = and i64 %v644, 15
  %v649 = getelementptr inbounds i32, ptr @g0, i64 %v648
  %v650 = load i32, ptr %v649, align 4
  %v651 = and i16 -32768, 15
  switch i16 %v651, label %b653 [
    i16 14, label %b654
    i16 9, label %b655
  ]

b654:                                             ; preds = %b583
  br i1 %v578, label %b657, label %b658

b657:                                             ; preds = %b654
  %v660 = add i32 %p0, %v580
  %v661 = lshr i8 %v546, 2
  %v662 = lshr i8 %v628, 2
  %v663 = add nsw i8 %v661, %v662
  %v664 = sub nsw i8 %v661, %v662
  %v665 = and i64 %v647, 15
  %v666 = getelementptr inbounds i32, ptr @g0, i64 %v665
  %v667 = load i32, ptr %v666, align 4
  %v668 = lshr i64 %v647, 2
  %v669 = lshr i64 %v647, 2
  %v670 = add nuw nsw i64 %v668, %v669
  %v671 = sub nsw i64 %v668, %v669
  br label %b659

b658:                                             ; preds = %b654
  %v672 = lshr i8 %v546, 2
  %v673 = lshr i8 -128, 2
  %v674 = add nuw nsw i8 %v672, %v673
  %v675 = sub nsw i8 %v672, %v673
  %v676 = zext i32 %v571 to i64
  %v677 = and i32 %v650, 31
  %v678 = lshr i32 %v650, %v677
  %v679 = shufflevector <4 x i64> %v561, <4 x i64> %v563, <4 x i32> <i32 3, i32 2, i32 1, i32 0>
  br i1 %p3, label %b680, label %b681

b680:                                             ; preds = %b658
  %v683 = and i8 %v546, %v628
  br label %b682

b681:                                             ; preds = %b658
  %v684 = and i32 %v637, %v580
  %v685 = and i1 %v558, false
  %v686 = ashr i1 false, %v685
  br label %b682

b682:                                             ; preds = %b681, %b680
  %v687 = phi i8 [ %v683, %b680 ], [ %v675, %b681 ]
  %v688 = phi i8 [ %v675, %b680 ], [ %v674, %b681 ]
  %v689 = phi i8 [ %v675, %b680 ], [ %v674, %b681 ]
  br label %b659

b659:                                             ; preds = %b682, %b657
  %v690 = phi i32 [ %v660, %b657 ], [ %v650, %b682 ]
  %v691 = phi i32 [ 2014547265, %b657 ], [ %v678, %b682 ]
  %v692 = call i128 @llvm.ctlz.i128(i128 %v551, i1 false)
  %v693 = mul i64 -9223372036854775808, %v646
  br label %b652

b655:                                             ; preds = %b583
  %v694 = and i64 %v644, 7
  %v695 = getelementptr inbounds i32, ptr @g1, i64 %v694
  %v696 = load i32, ptr %v695, align 4
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g0, i64 32, i1 false)
  br label %b652

b653:                                             ; preds = %b583
  %v697 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 4), align 4
  br label %b652

b652:                                             ; preds = %b653, %b655, %b659
  %v698 = phi i64 [ %v647, %b659 ], [ %v644, %b655 ], [ %v647, %b653 ]
  %v699 = phi i32 [ %v650, %b659 ], [ %v696, %b655 ], [ %v650, %b653 ]
  br i1 %v577, label %b700, label %b701

b700:                                             ; preds = %b652
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g1, i64 9, i1 false)
  %v703 = and i64 3, 15
  switch i64 %v703, label %b705 [
    i64 5, label %b706
  ]

b706:                                             ; preds = %b700
  %v709 = trunc i64 %v573 to i16
  %v710 = insertelement <16 x i16> poison, i16 %v709, i32 0
  %v711 = shufflevector <16 x i16> %v710, <16 x i16> poison, <16 x i32> zeroinitializer
  %v712 = add <16 x i16> %v711, <i16 4096, i16 -19913, i16 2, i16 4, i16 2048, i16 1, i16 32767, i16 -1, i16 32767, i16 -1, i16 512, i16 -31572, i16 32767, i16 -1, i16 -20642, i16 -32768>
  %v713 = and <16 x i16> %v712, splat (i16 15)
  %v714 = lshr <16 x i16> %v712, %v713
  %v715 = icmp ugt i128 %v551, %v642
  %v716 = select i1 %v715, i8 %v628, i8 %v546
  br label %b704

b705:                                             ; preds = %b700
  %v717 = mul i64 -1, %v698
  br label %b704

b704:                                             ; preds = %b705, %b706
  %v718 = phi i8 [ %v628, %b706 ], [ %v628, %b705 ]
  %v719 = call i32 @llvm.bitreverse.i32(i32 %v580)
  %v720 = icmp sge i64 %v647, %v576
  %v721 = select i1 %v720, i8 %v546, i8 4
  br label %b702

b701:                                             ; preds = %b652
  %v722 = and <3 x i32> %p6, splat (i32 31)
  %v723 = lshr <3 x i32> %p6, %v722
  br label %b702

b702:                                             ; preds = %b701, %b704
  %v724 = phi i1 [ %v720, %b704 ], [ %v578, %b701 ]
  %v725 = phi i8 [ %v718, %b704 ], [ %v628, %b701 ]
  %v726 = phi i32 [ %v719, %b704 ], [ %v637, %b701 ]
  %v727 = and i64 %v698, 15
  %v728 = getelementptr inbounds i32, ptr @g0, i64 %v727
  store i32 -1, ptr %v728, align 4
  %v729 = and i64 9223372036854775807, 15
  %v730 = getelementptr inbounds i32, ptr @g0, i64 %v729
  store i32 %v699, ptr %v730, align 4
  %v731 = and i64 %v647, 31
  %v732 = getelementptr inbounds i1, ptr @g3, i64 %v731
  %v733 = load i1, ptr %v732, align 1
  %v734 = mul <4 x i32> %v640, <i32 -1582830508, i32 -2147483648, i32 2147483647, i32 2147483647>
  ret i128 %v629
}

; Function Attrs: noinline
define i8 @f4(<32 x i8> %p0) #0 {
entry:
  %v735 = sub i32 2147483647, 16
  %v736 = and i64 16777216, 7
  %v737 = getelementptr inbounds i32, ptr @g1, i64 %v736
  %v738 = load i32, ptr %v737, align 4
  %v739 = trunc i32 %v735 to i16
  %v740 = and i16 %v739, 15
  %v741 = shl i16 %v739, %v740
  %v742 = sext i32 %v738 to i64
  %v743 = lshr i64 %v742, 2
  %v744 = lshr i64 %v742, 2
  %v745 = add nsw i64 %v743, %v744
  %v746 = sub nsw i64 %v743, %v744
  %v747 = call i64 @llvm.bitreverse.i64(i64 %v745)
  %v748 = add i32 %v735, %v738
  %v749 = and i64 %v746, 7
  %v750 = getelementptr inbounds i32, ptr @g1, i64 %v749
  %v751 = load i32, ptr %v750, align 4
  %v752 = trunc i64 %v747 to i1
  br i1 %v752, label %b753, label %b754

b753:                                             ; preds = %entry
  %v756 = lshr i64 %v742, 1
  %v757 = sdiv i64 %v756, 334575958542391403
  %v758 = call i32 @llvm.bitreverse.i32(i32 %v748)
  %v759 = zext i16 %v741 to i32
  %v760 = insertelement <8 x i32> poison, i32 %v759, i32 0
  %v761 = shufflevector <8 x i32> %v760, <8 x i32> poison, <8 x i32> zeroinitializer
  %v762 = add <8 x i32> %v761, zeroinitializer
  %v763 = trunc i64 %v746 to i32
  %v764 = insertelement <2 x i32> poison, i32 %v763, i32 0
  %v765 = shufflevector <2 x i32> %v764, <2 x i32> poison, <2 x i32> zeroinitializer
  %v766 = add <2 x i32> %v765, <i32 2, i32 -1>
  %v767 = insertelement <3 x i32> poison, i32 %v759, i32 0
  %v768 = shufflevector <3 x i32> %v767, <3 x i32> poison, <3 x i32> zeroinitializer
  %v769 = add <3 x i32> %v768, <i32 2147483647, i32 -1, i32 2097152>
  %v770 = call i128 @f3(i32 1, i64 -1, <8 x i32> %v762, i1 true, <2 x i32> %v766, i64 %v745, <3 x i32> %v769)
  br label %b755

b754:                                             ; preds = %entry
  %v771 = add i32 %v735, %v735
  %v772 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 3), align 16
  %v773 = and i64 %v745, 7
  %v774 = getelementptr inbounds i32, ptr @g1, i64 %v773
  %v775 = load i32, ptr %v774, align 4
  call void @llvm.memcpy.p0.p0.i64(ptr @g2, ptr @g0, i64 8, i1 false)
  %v776 = xor i1 %v752, true
  br label %b755

b755:                                             ; preds = %b754, %b753
  %v777 = phi i64 [ %v757, %b753 ], [ %v746, %b754 ]
  %v778 = phi i32 [ %v763, %b753 ], [ %v775, %b754 ]
  %v779 = and i32 %v751, 2147483647
  %v780 = icmp ule i32 %v748, %v748
  %v781 = zext i32 %v779 to i64
  %v782 = insertelement <4 x i64> poison, i64 %v781, i32 0
  %v783 = shufflevector <4 x i64> %v782, <4 x i64> poison, <4 x i32> zeroinitializer
  %v784 = add <4 x i64> %v783, <i64 -1, i64 -1, i64 9223372036854775807, i64 0>
  %v785 = select i1 %v780, <4 x i64> %v784, <4 x i64> %v784
  %v786 = mul i64 %v781, %v746
  %v787 = trunc i32 %v778 to i16
  %v788 = sext i32 %v735 to i128
  %v789 = add i128 %v788, %v788
  %v790 = sub i32 %v778, %v778
  %v791 = trunc i16 %v741 to i8
  %v792 = insertelement <16 x i8> poison, i8 %v791, i32 0
  %v793 = shufflevector <16 x i8> %v792, <16 x i8> poison, <16 x i32> zeroinitializer
  %v794 = add <16 x i8> %v793, <i8 2, i8 -128, i8 127, i8 1, i8 127, i8 -128, i8 2, i8 -128, i8 64, i8 4, i8 -1, i8 64, i8 127, i8 50, i8 -1, i8 -128>
  %v795 = shufflevector <16 x i8> %v794, <16 x i8> <i8 2, i8 -1, i8 -53, i8 127, i8 -15, i8 127, i8 3, i8 2, i8 -32, i8 127, i8 0, i8 -102, i8 -1, i8 127, i8 3, i8 50>, <16 x i32> <i32 0, i32 16, i32 1, i32 17, i32 2, i32 18, i32 3, i32 19, i32 4, i32 20, i32 5, i32 21, i32 6, i32 22, i32 7, i32 23>
  %v796 = add i32 %v778, %v751
  %v797 = and i64 %v786, 7
  %v798 = getelementptr inbounds i32, ptr @g1, i64 %v797
  store i32 %v796, ptr %v798, align 4
  %v799 = trunc i64 %v781 to i16
  %v800 = insertelement <8 x i16> poison, i16 %v799, i32 0
  %v801 = shufflevector <8 x i16> %v800, <8 x i16> poison, <8 x i32> zeroinitializer
  %v802 = add <8 x i16> %v801, <i16 -31277, i16 2048, i16 -1, i16 1024, i16 32767, i16 0, i16 512, i16 4>
  %v803 = and <8 x i16> %v802, splat (i16 15)
  %v804 = ashr <8 x i16> %v802, %v803
  %v805 = icmp sge i64 -5478582587366538404, %v777
  %v806 = select i1 %v805, i16 %v799, i16 %v739
  %v807 = sub i64 %v746, %v742
  %v808 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 1), align 4
  %v809 = sext i32 %v735 to i64
  %v810 = insertelement <2 x i64> poison, i64 %v809, i32 0
  %v811 = shufflevector <2 x i64> %v810, <2 x i64> poison, <2 x i32> zeroinitializer
  %v812 = add <2 x i64> %v811, <i64 2, i64 -4195231469246429502>
  %v813 = add <2 x i64> %v812, %v812
  %v814 = call i64 @llvm.vector.reduce.xor.v2i64(<2 x i64> %v813)
  %v815 = icmp ult i1 %v752, %v752
  %v816 = call i64 @llvm.uadd.sat.i64(i64 -4579132074192045967, i64 %v814)
  %v817 = sub i64 %v816, %v746
  %v818 = and i64 %v781, 3
  %v819 = getelementptr inbounds i128, ptr @g2, i64 %v818
  store i128 %v789, ptr %v819, align 16
  %v820 = and i64 %v745, 3
  %v821 = getelementptr inbounds i128, ptr @g2, i64 %v820
  store i128 %v789, ptr %v821, align 16
  %v822 = and i1 %v815, %v815
  %v823 = and i64 -2084037056970833340, %v777
  %v824 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 1), align 4
  %v825 = insertelement <3 x i32> poison, i32 %v796, i32 0
  %v826 = shufflevector <3 x i32> %v825, <3 x i32> poison, <3 x i32> zeroinitializer
  %v827 = add <3 x i32> %v826, <i32 3, i32 -1, i32 3>
  %v828 = trunc i64 %v809 to i16
  %v829 = insertelement <4 x i16> poison, i16 %v828, i32 0
  %v830 = shufflevector <4 x i16> %v829, <4 x i16> poison, <4 x i32> zeroinitializer
  %v831 = add <4 x i16> %v830, zeroinitializer
  %v832 = call i128 @f2(<3 x i32> %v827, i64 -1, i64 %v816, i8 %v791, <4 x i16> %v831, i8 -1)
  %v833 = icmp slt i64 %v817, %v817
  %v834 = zext <32 x i8> %p0 to <32 x i32>
  %v835 = sub i8 %v791, %v791
  %v836 = lshr i64 -9223372036854775808, 2
  %v837 = lshr i64 %v747, 2
  %v838 = add nuw nsw i64 %v836, %v837
  %v839 = sub nsw i64 %v836, %v837
  %v840 = and i64 %v823, 31
  %v841 = getelementptr inbounds i1, ptr @g3, i64 %v840
  %v842 = load i1, ptr %v841, align 1
  %v843 = call <4 x i64> @llvm.umin.v4i64(<4 x i64> <i64 2835898190141152386, i64 3, i64 16384, i64 2>, <4 x i64> %v785)
  %v844 = sub i16 %v799, %v787
  %v845 = trunc i32 -155427521 to i16
  %v846 = sext i16 %v806 to i32
  %v847 = insertelement <8 x i32> poison, i32 %v846, i32 0
  %v848 = shufflevector <8 x i32> %v847, <8 x i32> poison, <8 x i32> zeroinitializer
  %v849 = add <8 x i32> %v848, <i32 64, i32 -2147483648, i32 1, i32 0, i32 -2147483648, i32 -2147483648, i32 3, i32 815233882>
  %v850 = and <8 x i32> %v849, splat (i32 31)
  %v851 = ashr <8 x i32> %v849, %v850
  ret i8 %v835
}

; Function Attrs: noinline
define <3 x i32> @f5() #0 {
entry:
  %v852 = add i32 0, 2048
  %v853 = trunc i32 %v852 to i16
  %v854 = zext i16 %v853 to i128
  %v855 = trunc i128 %v854 to i8
  %v856 = insertelement <16 x i8> poison, i8 %v855, i32 0
  %v857 = shufflevector <16 x i8> %v856, <16 x i8> poison, <16 x i32> zeroinitializer
  %v858 = add <16 x i8> %v857, zeroinitializer
  %v859 = or <16 x i8> %v858, splat (i8 1)
  %v860 = lshr <16 x i8> %v858, splat (i8 1)
  %v861 = srem <16 x i8> %v860, %v859
  %v862 = sext i32 %v852 to i64
  %v863 = insertelement <8 x i16> poison, i16 %v853, i32 0
  %v864 = shufflevector <8 x i16> %v863, <8 x i16> poison, <8 x i32> zeroinitializer
  %v865 = add <8 x i16> %v864, <i16 -13876, i16 -1, i16 -1, i16 -22812, i16 -32768, i16 -1, i16 -1, i16 -1>
  %v866 = trunc i32 %v852 to i1
  %v867 = call i64 @f0(i64 %v862, i32 -2147483648, i64 %v862, <8 x i16> %v865, i1 %v866, i32 %v852)
  %v868 = icmp ne i32 %v852, %v852
  %v869 = and i8 %v855, 15
  switch i8 %v869, label %b871 [
    i8 8, label %b872
    i8 6, label %b873
    i8 11, label %b874
  ]

b872:                                             ; preds = %entry
  %v875 = and i64 %v862, 31
  %v876 = getelementptr inbounds i1, ptr @g3, i64 %v875
  %v877 = load i1, ptr %v876, align 1
  %v878 = insertelement <2 x i64> poison, i64 %v867, i32 0
  %v879 = shufflevector <2 x i64> %v878, <2 x i64> poison, <2 x i32> zeroinitializer
  %v880 = add <2 x i64> %v879, zeroinitializer
  %v881 = and i32 %v852, 1
  %v882 = insertelement <2 x i64> %v880, i64 %v862, i32 %v881
  %v883 = insertelement <2 x i32> zeroinitializer, i32 %v852, i32 0
  br label %b870

b873:                                             ; preds = %entry
  %v884 = add i8 %v855, %v855
  %v885 = and i64 %v862, 15
  %v886 = getelementptr inbounds i32, ptr @g0, i64 %v885
  %v887 = load i32, ptr %v886, align 4
  %v888 = call i64 @f0(i64 %v862, i32 %v852, i64 %v862, <8 x i16> %v865, i1 %v866, i32 %v852)
  br label %b870

b874:                                             ; preds = %entry
  br i1 %v868, label %b889, label %b890

b889:                                             ; preds = %b874
  %v892 = trunc i128 %v854 to i64
  %v893 = insertelement <4 x i64> poison, i64 %v892, i32 0
  %v894 = shufflevector <4 x i64> %v893, <4 x i64> poison, <4 x i32> zeroinitializer
  %v895 = add <4 x i64> %v894, <i64 1, i64 9223372036854775807, i64 4194304, i64 -461969520023088007>
  %v896 = call i32 @llvm.bitreverse.i32(i32 %v852)
  %v897 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 28), align 1
  br label %b891

b890:                                             ; preds = %b874
  %v898 = sext i32 %v852 to i64
  %v899 = insertelement <2 x i64> poison, i64 %v898, i32 0
  %v900 = shufflevector <2 x i64> %v899, <2 x i64> poison, <2 x i32> zeroinitializer
  %v901 = add <2 x i64> %v900, <i64 5938747695585330851, i64 -5965535083676073887>
  %v902 = call i64 @llvm.vector.reduce.mul.v2i64(<2 x i64> %v901)
  br label %b891

b891:                                             ; preds = %b890, %b889
  %v903 = phi i32 [ %v852, %b889 ], [ %v852, %b890 ]
  %v904 = phi i64 [ 9223372036854775807, %b889 ], [ %v902, %b890 ]
  %v905 = and i64 %v904, 31
  %v906 = getelementptr inbounds i1, ptr @g3, i64 %v905
  %v907 = load i1, ptr %v906, align 1
  %v908 = trunc i64 %v867 to i32
  %v909 = insertelement <8 x i32> poison, i32 %v908, i32 0
  %v910 = shufflevector <8 x i32> %v909, <8 x i32> poison, <8 x i32> zeroinitializer
  %v911 = add <8 x i32> %v910, zeroinitializer
  %v912 = add <8 x i32> %v911, %v911
  br label %b870

b871:                                             ; preds = %entry
  %v913 = call i8 @llvm.abs.i8(i8 %v855, i1 false)
  %v914 = shufflevector <16 x i8> %v861, <16 x i8> %v858, <16 x i32> <i32 22, i32 10, i32 27, i32 1, i32 20, i32 1, i32 20, i32 29, i32 1, i32 6, i32 4, i32 28, i32 12, i32 15, i32 19, i32 0>
  %v915 = and i64 %v867, 7
  %v916 = getelementptr inbounds i32, ptr @g1, i64 %v915
  %v917 = load i32, ptr %v916, align 4
  br label %b870

b870:                                             ; preds = %b871, %b891, %b873, %b872
  %v918 = phi <2 x i64> [ %v880, %b872 ], [ zeroinitializer, %b873 ], [ zeroinitializer, %b891 ], [ <i64 5000289814212488037, i64 -1>, %b871 ]
  %v919 = phi <2 x i64> [ %v880, %b872 ], [ splat (i64 9223372036854775807), %b873 ], [ <i64 9223372036854775807, i64 524288>, %b891 ], [ <i64 -9223372036854775808, i64 -1>, %b871 ]
  %v920 = call i64 @llvm.cttz.i64(i64 %v862, i1 false)
  %v921 = lshr i64 %v862, 1
  %v922 = sdiv i64 %v921, 10000
  %v923 = trunc i32 %v852 to i8
  %v924 = insertelement <8 x i8> poison, i8 %v923, i32 0
  %v925 = shufflevector <8 x i8> %v924, <8 x i8> poison, <8 x i32> zeroinitializer
  %v926 = add <8 x i8> %v925, <i8 1, i8 84, i8 -1, i8 -1, i8 -1, i8 4, i8 -1, i8 109>
  %v927 = shufflevector <8 x i8> %v926, <8 x i8> %v926, <8 x i32> <i32 14, i32 0, i32 7, i32 14, i32 2, i32 12, i32 2, i32 4>
  %v928 = call i32 @llvm.ctpop.i32(i32 %v852)
  br i1 %v868, label %b929, label %b931

b929:                                             ; preds = %b870
  br i1 %v868, label %b932, label %b933

b932:                                             ; preds = %b929
  %v935 = trunc i32 %v852 to i16
  br label %b934

b933:                                             ; preds = %b929
  br i1 %v868, label %b936, label %b938

b936:                                             ; preds = %b933
  %v941 = sext i1 %v866 to i16
  %v942 = insertelement <16 x i16> poison, i16 %v941, i32 0
  %v943 = shufflevector <16 x i16> %v942, <16 x i16> poison, <16 x i32> zeroinitializer
  %v944 = add <16 x i16> %v943, <i16 1, i16 -7304, i16 0, i16 -1, i16 8192, i16 14950, i16 32767, i16 -32768, i16 11821, i16 0, i16 -21157, i16 32767, i16 32767, i16 -32768, i16 -32768, i16 64>
  %v945 = and i64 %v920, 7
  %v946 = or i64 %v945, 1
  %v947 = mul i64 %v946, 3
  br label %b939

b939:                                             ; preds = %b939, %b936
  %i948 = phi i64 [ 0, %b936 ], [ %v954, %b939 ]
  %c949 = phi i32 [ %v852, %b936 ], [ %v852, %b939 ]
  %c950 = phi i64 [ %v922, %b936 ], [ %i948, %b939 ]
  %c951 = phi <16 x i16> [ %v944, %b936 ], [ %c951, %b939 ]
  %v952 = sub i32 %v852, %v928
  %v953 = trunc <8 x i16> <i16 2, i16 32, i16 -1, i16 4, i16 24102, i16 -1, i16 -1, i16 2> to <8 x i8>
  %v954 = add i64 %i948, 3
  %v955 = icmp ult i64 %v954, %v947
  br i1 %v955, label %b939, label %b940

b940:                                             ; preds = %b939
  %v956 = phi i64 [ %c950, %b939 ]
  %v957 = phi i64 [ %c950, %b939 ]
  %v958 = phi i16 [ %v853, %b939 ]
  %v959 = and i32 %v928, 31
  %v960 = lshr i32 %v928, %v959
  br label %b938

b938:                                             ; preds = %b940, %b933
  %v961 = phi i64 [ %v920, %b933 ], [ %v957, %b940 ]
  br i1 %v868, label %b962, label %b964

b962:                                             ; preds = %b938
  %v965 = icmp ult i32 %v852, %v852
  %v966 = select i1 %v965, i32 %v852, i32 %v852
  br label %b964

b964:                                             ; preds = %b962, %b938
  %v967 = phi i1 [ %v866, %b938 ], [ %v866, %b962 ]
  %v968 = sub i64 %v862, 144115188075855872
  %v969 = or i64 %v961, %v867
  %v970 = or <8 x i16> %v865, zeroinitializer
  br label %b934

b934:                                             ; preds = %b964, %b932
  %v971 = phi i16 [ %v853, %b932 ], [ %v853, %b964 ]
  %v972 = phi i16 [ %v853, %b932 ], [ %v853, %b964 ]
  %v973 = zext <32 x i8> <i8 94, i8 127, i8 -1, i8 -128, i8 2, i8 16, i8 0, i8 -1, i8 -1, i8 -128, i8 -1, i8 4, i8 -1, i8 -128, i8 -1, i8 -128, i8 56, i8 -128, i8 127, i8 2, i8 3, i8 64, i8 1, i8 4, i8 2, i8 127, i8 1, i8 -128, i8 8, i8 -1, i8 -1, i8 -82> to <32 x i32>
  %v974 = or i128 %v854, 1
  %v975 = urem i128 %v854, %v974
  br label %b931

b931:                                             ; preds = %b934, %b870
  %v976 = phi i128 [ %v854, %b870 ], [ %v854, %b934 ]
  store i32 -2147483648, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 1), align 4
  %v977 = trunc i64 %v867 to i32
  %v978 = insertelement <8 x i32> poison, i32 %v977, i32 0
  %v979 = shufflevector <8 x i32> %v978, <8 x i32> poison, <8 x i32> zeroinitializer
  %v980 = add <8 x i32> %v979, zeroinitializer
  %v981 = add <8 x i32> %v980, %v980
  %v982 = call i64 @llvm.fshr.i64(i64 %v922, i64 %v922, i64 %v867)
  br i1 %v868, label %b983, label %b984

b983:                                             ; preds = %b931
  %v986 = trunc i64 %v867 to i32
  %v987 = insertelement <4 x i32> poison, i32 %v986, i32 0
  %v988 = shufflevector <4 x i32> %v987, <4 x i32> poison, <4 x i32> zeroinitializer
  %v989 = add <4 x i32> %v988, <i32 -650224836, i32 -1, i32 -1, i32 -2001684366>
  %v990 = call <4 x i32> @llvm.abs.v4i32(<4 x i32> %v989, i1 false)
  br label %b985

b984:                                             ; preds = %b931
  %v991 = add i64 %v922, %v920
  br label %b985

b985:                                             ; preds = %b984, %b983
  %v992 = phi i32 [ %v986, %b983 ], [ %v852, %b984 ]
  %v993 = sub i16 %v853, -32768
  %v994 = load i128, ptr @g2, align 16
  %v995 = add i64 %v920, %v867
  %v996 = zext i8 %v923 to i32
  %v997 = insertelement <4 x i32> poison, i32 %v996, i32 0
  %v998 = shufflevector <4 x i32> %v997, <4 x i32> poison, <4 x i32> zeroinitializer
  %v999 = add <4 x i32> %v998, <i32 512, i32 -1, i32 -1, i32 -2147483648>
  %v1000 = icmp sle <4 x i32> %v999, %v999
  %v1001 = select <4 x i1> %v1000, <4 x i32> %v999, <4 x i32> %v999
  %v1002 = and i64 %v982, 31
  %v1003 = getelementptr inbounds i1, ptr @g3, i64 %v1002
  %v1004 = load i1, ptr %v1003, align 1
  br i1 true, label %b1005, label %b1007

b1005:                                            ; preds = %b985
  %v1008 = icmp sgt i128 %v994, %v854
  %v1009 = and i64 0, 7
  %v1010 = getelementptr inbounds i32, ptr @g1, i64 %v1009
  store i32 0, ptr %v1010, align 4
  %v1011 = sub <16 x i8> %v861, %v861
  %v1012 = insertelement <4 x i64> poison, i64 %v982, i32 0
  %v1013 = shufflevector <4 x i64> %v1012, <4 x i64> poison, <4 x i32> zeroinitializer
  %v1014 = add <4 x i64> %v1013, <i64 -1, i64 -9223372036854775808, i64 -9223372036854775808, i64 281474976710656>
  %v1015 = add <4 x i64> %v1014, <i64 72057594037927936, i64 -6323271741253528196, i64 -1, i64 2>
  br label %b1007

b1007:                                            ; preds = %b1005, %b985
  %v1016 = phi i1 [ true, %b985 ], [ %v868, %b1005 ]
  %v1017 = or i64 %v982, %v982
  %v1018 = trunc i64 %v995 to i32
  %v1019 = insertelement <2 x i32> poison, i32 %v1018, i32 0
  %v1020 = shufflevector <2 x i32> %v1019, <2 x i32> poison, <2 x i32> zeroinitializer
  %v1021 = add <2 x i32> %v1020, splat (i32 -1)
  %v1022 = sext <2 x i32> %v1021 to <2 x i64>
  %v1023 = or i64 -1, %v982
  %v1024 = and i64 %v982, 3
  %v1025 = getelementptr inbounds i128, ptr @g2, i64 %v1024
  %v1026 = load i128, ptr %v1025, align 16
  %v1027 = sext i1 %v866 to i32
  %v1028 = insertelement <3 x i32> poison, i32 %v1027, i32 0
  %v1029 = shufflevector <3 x i32> %v1028, <3 x i32> poison, <3 x i32> zeroinitializer
  %v1030 = add <3 x i32> %v1029, <i32 -1, i32 2147483647, i32 -2147483648>
  ret <3 x i32> %v1030
}

define i32 @main() {
entry:
  %v1031 = call i64 @f0(i64 1, i32 -2147483648, i64 2, <8 x i16> <i16 0, i16 512, i16 -1, i16 -1, i16 32, i16 2048, i16 -1, i16 30834>, i1 false, i32 -2147483648)
  %v1032 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v1033 = mul i64 %v1032, 6364136223846793005
  %v1034 = xor i64 %v1033, %v1031
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1034)
  %v1035 = call i32 @f1(i64 9223372036854775807, i32 0, <4 x i64> <i64 -1, i64 -6937458634521275989, i64 4194304, i64 2199023255552>, <32 x i8> zeroinitializer, i64 -4390762573241425408, i64 2192060662003891981)
  %v1036 = zext i32 %v1035 to i64
  %v1037 = call i64 @llvm.fshl.i64(i64 %v1034, i64 %v1034, i64 7)
  %v1038 = mul i64 %v1037, 6364136223846793005
  %v1039 = xor i64 %v1038, %v1036
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1039)
  %v1040 = call i128 @f2(<3 x i32> zeroinitializer, i64 -1, i64 3196600788038740541, i8 127, <4 x i16> <i16 2, i16 16384, i16 32767, i16 32767>, i8 82)
  %v1041 = lshr i128 %v1040, 64
  %v1042 = trunc i128 %v1041 to i64
  %v1043 = trunc i128 %v1040 to i64
  %v1044 = xor i64 %v1042, %v1043
  %v1045 = call i64 @llvm.fshl.i64(i64 %v1039, i64 %v1039, i64 7)
  %v1046 = mul i64 %v1045, 6364136223846793005
  %v1047 = xor i64 %v1046, %v1044
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1047)
  %v1048 = call i128 @f2(<3 x i32> zeroinitializer, i64 9223372036854775807, i64 4, i8 -128, <4 x i16> <i16 -1, i16 0, i16 -32768, i16 32767>, i8 4)
  %v1049 = lshr i128 %v1048, 64
  %v1050 = trunc i128 %v1049 to i64
  %v1051 = trunc i128 %v1048 to i64
  %v1052 = xor i64 %v1050, %v1051
  %v1053 = call i64 @llvm.fshl.i64(i64 %v1047, i64 %v1047, i64 7)
  %v1054 = mul i64 %v1053, 6364136223846793005
  %v1055 = xor i64 %v1054, %v1052
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1055)
  %v1056 = call i128 @f3(i32 1, i64 -1, <8 x i32> <i32 1720085700, i32 1233479333, i32 2147483647, i32 -2147483648, i32 2, i32 -1, i32 2147483647, i32 -1>, i1 false, <2 x i32> <i32 2147483647, i32 -1>, i64 -9223372036854775808, <3 x i32> <i32 2147483647, i32 2147483647, i32 268435456>)
  %v1057 = lshr i128 %v1056, 64
  %v1058 = trunc i128 %v1057 to i64
  %v1059 = trunc i128 %v1056 to i64
  %v1060 = xor i64 %v1058, %v1059
  %v1061 = call i64 @llvm.fshl.i64(i64 %v1055, i64 %v1055, i64 7)
  %v1062 = mul i64 %v1061, 6364136223846793005
  %v1063 = xor i64 %v1062, %v1060
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1063)
  %v1064 = call i8 @f4(<32 x i8> <i8 127, i8 127, i8 127, i8 -1, i8 -1, i8 64, i8 -1, i8 -128, i8 63, i8 127, i8 2, i8 -128, i8 -1, i8 30, i8 -128, i8 127, i8 1, i8 8, i8 1, i8 -1, i8 -128, i8 -61, i8 -1, i8 -19, i8 114, i8 2, i8 127, i8 127, i8 84, i8 64, i8 -128, i8 16>)
  %v1065 = zext i8 %v1064 to i64
  %v1066 = call i64 @llvm.fshl.i64(i64 %v1063, i64 %v1063, i64 7)
  %v1067 = mul i64 %v1066, 6364136223846793005
  %v1068 = xor i64 %v1067, %v1065
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1068)
  %v1069 = call i8 @f4(<32 x i8> <i8 32, i8 -1, i8 -128, i8 104, i8 2, i8 127, i8 -34, i8 -128, i8 -128, i8 -1, i8 -128, i8 32, i8 109, i8 127, i8 -52, i8 -1, i8 16, i8 127, i8 -2, i8 127, i8 -110, i8 -128, i8 127, i8 -128, i8 127, i8 -1, i8 127, i8 -1, i8 32, i8 -120, i8 -128, i8 -128>)
  %v1070 = zext i8 %v1069 to i64
  %v1071 = call i64 @llvm.fshl.i64(i64 %v1068, i64 %v1068, i64 7)
  %v1072 = mul i64 %v1071, 6364136223846793005
  %v1073 = xor i64 %v1072, %v1070
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1073)
  %v1074 = call <3 x i32> @f5()
  %v1075 = extractelement <3 x i32> %v1074, i32 0
  %v1076 = zext i32 %v1075 to i64
  %v1077 = call i64 @llvm.fshl.i64(i64 %v1073, i64 %v1073, i64 7)
  %v1078 = mul i64 %v1077, 6364136223846793005
  %v1079 = xor i64 %v1078, %v1076
  %v1080 = extractelement <3 x i32> %v1074, i32 1
  %v1081 = zext i32 %v1080 to i64
  %v1082 = call i64 @llvm.fshl.i64(i64 %v1079, i64 %v1079, i64 7)
  %v1083 = mul i64 %v1082, 6364136223846793005
  %v1084 = xor i64 %v1083, %v1081
  %v1085 = extractelement <3 x i32> %v1074, i32 2
  %v1086 = zext i32 %v1085 to i64
  %v1087 = call i64 @llvm.fshl.i64(i64 %v1084, i64 %v1084, i64 7)
  %v1088 = mul i64 %v1087, 6364136223846793005
  %v1089 = xor i64 %v1088, %v1086
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1089)
  %v1090 = load i32, ptr @g0, align 4
  %v1091 = zext i32 %v1090 to i64
  %v1092 = call i64 @llvm.fshl.i64(i64 %v1089, i64 %v1089, i64 7)
  %v1093 = mul i64 %v1092, 6364136223846793005
  %v1094 = xor i64 %v1093, %v1091
  %v1095 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 1), align 4
  %v1096 = zext i32 %v1095 to i64
  %v1097 = call i64 @llvm.fshl.i64(i64 %v1094, i64 %v1094, i64 7)
  %v1098 = mul i64 %v1097, 6364136223846793005
  %v1099 = xor i64 %v1098, %v1096
  %v1100 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 2), align 4
  %v1101 = zext i32 %v1100 to i64
  %v1102 = call i64 @llvm.fshl.i64(i64 %v1099, i64 %v1099, i64 7)
  %v1103 = mul i64 %v1102, 6364136223846793005
  %v1104 = xor i64 %v1103, %v1101
  %v1105 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 3), align 4
  %v1106 = zext i32 %v1105 to i64
  %v1107 = call i64 @llvm.fshl.i64(i64 %v1104, i64 %v1104, i64 7)
  %v1108 = mul i64 %v1107, 6364136223846793005
  %v1109 = xor i64 %v1108, %v1106
  %v1110 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 4), align 4
  %v1111 = zext i32 %v1110 to i64
  %v1112 = call i64 @llvm.fshl.i64(i64 %v1109, i64 %v1109, i64 7)
  %v1113 = mul i64 %v1112, 6364136223846793005
  %v1114 = xor i64 %v1113, %v1111
  %v1115 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 5), align 4
  %v1116 = zext i32 %v1115 to i64
  %v1117 = call i64 @llvm.fshl.i64(i64 %v1114, i64 %v1114, i64 7)
  %v1118 = mul i64 %v1117, 6364136223846793005
  %v1119 = xor i64 %v1118, %v1116
  %v1120 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 6), align 4
  %v1121 = zext i32 %v1120 to i64
  %v1122 = call i64 @llvm.fshl.i64(i64 %v1119, i64 %v1119, i64 7)
  %v1123 = mul i64 %v1122, 6364136223846793005
  %v1124 = xor i64 %v1123, %v1121
  %v1125 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 7), align 4
  %v1126 = zext i32 %v1125 to i64
  %v1127 = call i64 @llvm.fshl.i64(i64 %v1124, i64 %v1124, i64 7)
  %v1128 = mul i64 %v1127, 6364136223846793005
  %v1129 = xor i64 %v1128, %v1126
  %v1130 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 8), align 4
  %v1131 = zext i32 %v1130 to i64
  %v1132 = call i64 @llvm.fshl.i64(i64 %v1129, i64 %v1129, i64 7)
  %v1133 = mul i64 %v1132, 6364136223846793005
  %v1134 = xor i64 %v1133, %v1131
  %v1135 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 9), align 4
  %v1136 = zext i32 %v1135 to i64
  %v1137 = call i64 @llvm.fshl.i64(i64 %v1134, i64 %v1134, i64 7)
  %v1138 = mul i64 %v1137, 6364136223846793005
  %v1139 = xor i64 %v1138, %v1136
  %v1140 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 10), align 4
  %v1141 = zext i32 %v1140 to i64
  %v1142 = call i64 @llvm.fshl.i64(i64 %v1139, i64 %v1139, i64 7)
  %v1143 = mul i64 %v1142, 6364136223846793005
  %v1144 = xor i64 %v1143, %v1141
  %v1145 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 11), align 4
  %v1146 = zext i32 %v1145 to i64
  %v1147 = call i64 @llvm.fshl.i64(i64 %v1144, i64 %v1144, i64 7)
  %v1148 = mul i64 %v1147, 6364136223846793005
  %v1149 = xor i64 %v1148, %v1146
  %v1150 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 12), align 4
  %v1151 = zext i32 %v1150 to i64
  %v1152 = call i64 @llvm.fshl.i64(i64 %v1149, i64 %v1149, i64 7)
  %v1153 = mul i64 %v1152, 6364136223846793005
  %v1154 = xor i64 %v1153, %v1151
  %v1155 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 13), align 4
  %v1156 = zext i32 %v1155 to i64
  %v1157 = call i64 @llvm.fshl.i64(i64 %v1154, i64 %v1154, i64 7)
  %v1158 = mul i64 %v1157, 6364136223846793005
  %v1159 = xor i64 %v1158, %v1156
  %v1160 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 14), align 4
  %v1161 = zext i32 %v1160 to i64
  %v1162 = call i64 @llvm.fshl.i64(i64 %v1159, i64 %v1159, i64 7)
  %v1163 = mul i64 %v1162, 6364136223846793005
  %v1164 = xor i64 %v1163, %v1161
  %v1165 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 15), align 4
  %v1166 = zext i32 %v1165 to i64
  %v1167 = call i64 @llvm.fshl.i64(i64 %v1164, i64 %v1164, i64 7)
  %v1168 = mul i64 %v1167, 6364136223846793005
  %v1169 = xor i64 %v1168, %v1166
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1169)
  %v1170 = load i32, ptr @g1, align 4
  %v1171 = zext i32 %v1170 to i64
  %v1172 = call i64 @llvm.fshl.i64(i64 %v1169, i64 %v1169, i64 7)
  %v1173 = mul i64 %v1172, 6364136223846793005
  %v1174 = xor i64 %v1173, %v1171
  %v1175 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 1), align 4
  %v1176 = zext i32 %v1175 to i64
  %v1177 = call i64 @llvm.fshl.i64(i64 %v1174, i64 %v1174, i64 7)
  %v1178 = mul i64 %v1177, 6364136223846793005
  %v1179 = xor i64 %v1178, %v1176
  %v1180 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 2), align 4
  %v1181 = zext i32 %v1180 to i64
  %v1182 = call i64 @llvm.fshl.i64(i64 %v1179, i64 %v1179, i64 7)
  %v1183 = mul i64 %v1182, 6364136223846793005
  %v1184 = xor i64 %v1183, %v1181
  %v1185 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 3), align 4
  %v1186 = zext i32 %v1185 to i64
  %v1187 = call i64 @llvm.fshl.i64(i64 %v1184, i64 %v1184, i64 7)
  %v1188 = mul i64 %v1187, 6364136223846793005
  %v1189 = xor i64 %v1188, %v1186
  %v1190 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 4), align 4
  %v1191 = zext i32 %v1190 to i64
  %v1192 = call i64 @llvm.fshl.i64(i64 %v1189, i64 %v1189, i64 7)
  %v1193 = mul i64 %v1192, 6364136223846793005
  %v1194 = xor i64 %v1193, %v1191
  %v1195 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 5), align 4
  %v1196 = zext i32 %v1195 to i64
  %v1197 = call i64 @llvm.fshl.i64(i64 %v1194, i64 %v1194, i64 7)
  %v1198 = mul i64 %v1197, 6364136223846793005
  %v1199 = xor i64 %v1198, %v1196
  %v1200 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 6), align 4
  %v1201 = zext i32 %v1200 to i64
  %v1202 = call i64 @llvm.fshl.i64(i64 %v1199, i64 %v1199, i64 7)
  %v1203 = mul i64 %v1202, 6364136223846793005
  %v1204 = xor i64 %v1203, %v1201
  %v1205 = load i32, ptr getelementptr inbounds ([8 x i32], ptr @g1, i64 0, i64 7), align 4
  %v1206 = zext i32 %v1205 to i64
  %v1207 = call i64 @llvm.fshl.i64(i64 %v1204, i64 %v1204, i64 7)
  %v1208 = mul i64 %v1207, 6364136223846793005
  %v1209 = xor i64 %v1208, %v1206
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1209)
  %v1210 = load i128, ptr @g2, align 16
  %v1211 = lshr i128 %v1210, 64
  %v1212 = trunc i128 %v1211 to i64
  %v1213 = trunc i128 %v1210 to i64
  %v1214 = xor i64 %v1212, %v1213
  %v1215 = call i64 @llvm.fshl.i64(i64 %v1209, i64 %v1209, i64 7)
  %v1216 = mul i64 %v1215, 6364136223846793005
  %v1217 = xor i64 %v1216, %v1214
  %v1218 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 1), align 16
  %v1219 = lshr i128 %v1218, 64
  %v1220 = trunc i128 %v1219 to i64
  %v1221 = trunc i128 %v1218 to i64
  %v1222 = xor i64 %v1220, %v1221
  %v1223 = call i64 @llvm.fshl.i64(i64 %v1217, i64 %v1217, i64 7)
  %v1224 = mul i64 %v1223, 6364136223846793005
  %v1225 = xor i64 %v1224, %v1222
  %v1226 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 2), align 16
  %v1227 = lshr i128 %v1226, 64
  %v1228 = trunc i128 %v1227 to i64
  %v1229 = trunc i128 %v1226 to i64
  %v1230 = xor i64 %v1228, %v1229
  %v1231 = call i64 @llvm.fshl.i64(i64 %v1225, i64 %v1225, i64 7)
  %v1232 = mul i64 %v1231, 6364136223846793005
  %v1233 = xor i64 %v1232, %v1230
  %v1234 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g2, i64 0, i64 3), align 16
  %v1235 = lshr i128 %v1234, 64
  %v1236 = trunc i128 %v1235 to i64
  %v1237 = trunc i128 %v1234 to i64
  %v1238 = xor i64 %v1236, %v1237
  %v1239 = call i64 @llvm.fshl.i64(i64 %v1233, i64 %v1233, i64 7)
  %v1240 = mul i64 %v1239, 6364136223846793005
  %v1241 = xor i64 %v1240, %v1238
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1241)
  %v1242 = load i1, ptr @g3, align 1
  %v1243 = sext i1 %v1242 to i64
  %v1244 = call i64 @llvm.fshl.i64(i64 %v1241, i64 %v1241, i64 7)
  %v1245 = mul i64 %v1244, 6364136223846793005
  %v1246 = xor i64 %v1245, %v1243
  %v1247 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 1), align 1
  %v1248 = sext i1 %v1247 to i64
  %v1249 = call i64 @llvm.fshl.i64(i64 %v1246, i64 %v1246, i64 7)
  %v1250 = mul i64 %v1249, 6364136223846793005
  %v1251 = xor i64 %v1250, %v1248
  %v1252 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 2), align 1
  %v1253 = sext i1 %v1252 to i64
  %v1254 = call i64 @llvm.fshl.i64(i64 %v1251, i64 %v1251, i64 7)
  %v1255 = mul i64 %v1254, 6364136223846793005
  %v1256 = xor i64 %v1255, %v1253
  %v1257 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 3), align 1
  %v1258 = sext i1 %v1257 to i64
  %v1259 = call i64 @llvm.fshl.i64(i64 %v1256, i64 %v1256, i64 7)
  %v1260 = mul i64 %v1259, 6364136223846793005
  %v1261 = xor i64 %v1260, %v1258
  %v1262 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 4), align 1
  %v1263 = sext i1 %v1262 to i64
  %v1264 = call i64 @llvm.fshl.i64(i64 %v1261, i64 %v1261, i64 7)
  %v1265 = mul i64 %v1264, 6364136223846793005
  %v1266 = xor i64 %v1265, %v1263
  %v1267 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 5), align 1
  %v1268 = sext i1 %v1267 to i64
  %v1269 = call i64 @llvm.fshl.i64(i64 %v1266, i64 %v1266, i64 7)
  %v1270 = mul i64 %v1269, 6364136223846793005
  %v1271 = xor i64 %v1270, %v1268
  %v1272 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 6), align 1
  %v1273 = sext i1 %v1272 to i64
  %v1274 = call i64 @llvm.fshl.i64(i64 %v1271, i64 %v1271, i64 7)
  %v1275 = mul i64 %v1274, 6364136223846793005
  %v1276 = xor i64 %v1275, %v1273
  %v1277 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 7), align 1
  %v1278 = sext i1 %v1277 to i64
  %v1279 = call i64 @llvm.fshl.i64(i64 %v1276, i64 %v1276, i64 7)
  %v1280 = mul i64 %v1279, 6364136223846793005
  %v1281 = xor i64 %v1280, %v1278
  %v1282 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 8), align 1
  %v1283 = sext i1 %v1282 to i64
  %v1284 = call i64 @llvm.fshl.i64(i64 %v1281, i64 %v1281, i64 7)
  %v1285 = mul i64 %v1284, 6364136223846793005
  %v1286 = xor i64 %v1285, %v1283
  %v1287 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 9), align 1
  %v1288 = sext i1 %v1287 to i64
  %v1289 = call i64 @llvm.fshl.i64(i64 %v1286, i64 %v1286, i64 7)
  %v1290 = mul i64 %v1289, 6364136223846793005
  %v1291 = xor i64 %v1290, %v1288
  %v1292 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 10), align 1
  %v1293 = sext i1 %v1292 to i64
  %v1294 = call i64 @llvm.fshl.i64(i64 %v1291, i64 %v1291, i64 7)
  %v1295 = mul i64 %v1294, 6364136223846793005
  %v1296 = xor i64 %v1295, %v1293
  %v1297 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 11), align 1
  %v1298 = sext i1 %v1297 to i64
  %v1299 = call i64 @llvm.fshl.i64(i64 %v1296, i64 %v1296, i64 7)
  %v1300 = mul i64 %v1299, 6364136223846793005
  %v1301 = xor i64 %v1300, %v1298
  %v1302 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 12), align 1
  %v1303 = sext i1 %v1302 to i64
  %v1304 = call i64 @llvm.fshl.i64(i64 %v1301, i64 %v1301, i64 7)
  %v1305 = mul i64 %v1304, 6364136223846793005
  %v1306 = xor i64 %v1305, %v1303
  %v1307 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 13), align 1
  %v1308 = sext i1 %v1307 to i64
  %v1309 = call i64 @llvm.fshl.i64(i64 %v1306, i64 %v1306, i64 7)
  %v1310 = mul i64 %v1309, 6364136223846793005
  %v1311 = xor i64 %v1310, %v1308
  %v1312 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 14), align 1
  %v1313 = sext i1 %v1312 to i64
  %v1314 = call i64 @llvm.fshl.i64(i64 %v1311, i64 %v1311, i64 7)
  %v1315 = mul i64 %v1314, 6364136223846793005
  %v1316 = xor i64 %v1315, %v1313
  %v1317 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 15), align 1
  %v1318 = sext i1 %v1317 to i64
  %v1319 = call i64 @llvm.fshl.i64(i64 %v1316, i64 %v1316, i64 7)
  %v1320 = mul i64 %v1319, 6364136223846793005
  %v1321 = xor i64 %v1320, %v1318
  %v1322 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 16), align 1
  %v1323 = sext i1 %v1322 to i64
  %v1324 = call i64 @llvm.fshl.i64(i64 %v1321, i64 %v1321, i64 7)
  %v1325 = mul i64 %v1324, 6364136223846793005
  %v1326 = xor i64 %v1325, %v1323
  %v1327 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 17), align 1
  %v1328 = sext i1 %v1327 to i64
  %v1329 = call i64 @llvm.fshl.i64(i64 %v1326, i64 %v1326, i64 7)
  %v1330 = mul i64 %v1329, 6364136223846793005
  %v1331 = xor i64 %v1330, %v1328
  %v1332 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 18), align 1
  %v1333 = sext i1 %v1332 to i64
  %v1334 = call i64 @llvm.fshl.i64(i64 %v1331, i64 %v1331, i64 7)
  %v1335 = mul i64 %v1334, 6364136223846793005
  %v1336 = xor i64 %v1335, %v1333
  %v1337 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 19), align 1
  %v1338 = sext i1 %v1337 to i64
  %v1339 = call i64 @llvm.fshl.i64(i64 %v1336, i64 %v1336, i64 7)
  %v1340 = mul i64 %v1339, 6364136223846793005
  %v1341 = xor i64 %v1340, %v1338
  %v1342 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 20), align 1
  %v1343 = sext i1 %v1342 to i64
  %v1344 = call i64 @llvm.fshl.i64(i64 %v1341, i64 %v1341, i64 7)
  %v1345 = mul i64 %v1344, 6364136223846793005
  %v1346 = xor i64 %v1345, %v1343
  %v1347 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 21), align 1
  %v1348 = sext i1 %v1347 to i64
  %v1349 = call i64 @llvm.fshl.i64(i64 %v1346, i64 %v1346, i64 7)
  %v1350 = mul i64 %v1349, 6364136223846793005
  %v1351 = xor i64 %v1350, %v1348
  %v1352 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 22), align 1
  %v1353 = sext i1 %v1352 to i64
  %v1354 = call i64 @llvm.fshl.i64(i64 %v1351, i64 %v1351, i64 7)
  %v1355 = mul i64 %v1354, 6364136223846793005
  %v1356 = xor i64 %v1355, %v1353
  %v1357 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 23), align 1
  %v1358 = sext i1 %v1357 to i64
  %v1359 = call i64 @llvm.fshl.i64(i64 %v1356, i64 %v1356, i64 7)
  %v1360 = mul i64 %v1359, 6364136223846793005
  %v1361 = xor i64 %v1360, %v1358
  %v1362 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 24), align 1
  %v1363 = sext i1 %v1362 to i64
  %v1364 = call i64 @llvm.fshl.i64(i64 %v1361, i64 %v1361, i64 7)
  %v1365 = mul i64 %v1364, 6364136223846793005
  %v1366 = xor i64 %v1365, %v1363
  %v1367 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 25), align 1
  %v1368 = sext i1 %v1367 to i64
  %v1369 = call i64 @llvm.fshl.i64(i64 %v1366, i64 %v1366, i64 7)
  %v1370 = mul i64 %v1369, 6364136223846793005
  %v1371 = xor i64 %v1370, %v1368
  %v1372 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 26), align 1
  %v1373 = sext i1 %v1372 to i64
  %v1374 = call i64 @llvm.fshl.i64(i64 %v1371, i64 %v1371, i64 7)
  %v1375 = mul i64 %v1374, 6364136223846793005
  %v1376 = xor i64 %v1375, %v1373
  %v1377 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 27), align 1
  %v1378 = sext i1 %v1377 to i64
  %v1379 = call i64 @llvm.fshl.i64(i64 %v1376, i64 %v1376, i64 7)
  %v1380 = mul i64 %v1379, 6364136223846793005
  %v1381 = xor i64 %v1380, %v1378
  %v1382 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 28), align 1
  %v1383 = sext i1 %v1382 to i64
  %v1384 = call i64 @llvm.fshl.i64(i64 %v1381, i64 %v1381, i64 7)
  %v1385 = mul i64 %v1384, 6364136223846793005
  %v1386 = xor i64 %v1385, %v1383
  %v1387 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 29), align 1
  %v1388 = sext i1 %v1387 to i64
  %v1389 = call i64 @llvm.fshl.i64(i64 %v1386, i64 %v1386, i64 7)
  %v1390 = mul i64 %v1389, 6364136223846793005
  %v1391 = xor i64 %v1390, %v1388
  %v1392 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 30), align 1
  %v1393 = sext i1 %v1392 to i64
  %v1394 = call i64 @llvm.fshl.i64(i64 %v1391, i64 %v1391, i64 7)
  %v1395 = mul i64 %v1394, 6364136223846793005
  %v1396 = xor i64 %v1395, %v1393
  %v1397 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g3, i64 0, i64 31), align 1
  %v1398 = sext i1 %v1397 to i64
  %v1399 = call i64 @llvm.fshl.i64(i64 %v1396, i64 %v1396, i64 7)
  %v1400 = mul i64 %v1399, 6364136223846793005
  %v1401 = xor i64 %v1400, %v1398
  %11 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1401)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <16 x i8> @llvm.abs.v16i8(<16 x i8>, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.ctlz.v2i64(<2 x i64>, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i32> @llvm.abs.v4i32(<4 x i32>, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i64> @llvm.umin.v4i64(<4 x i64>, <4 x i64>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i8> @llvm.cttz.v8i8(<8 x i8>, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.ctpop.i1(i1) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.abs.i128(i128, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.bitreverse.i128(i128) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ctlz.i128(i128, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctlz.i16(i16, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.umin.i16(i16, i16) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshr.i32(i32, i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshr.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smin.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.vector.reduce.mul.v2i64(<2 x i64>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.vector.reduce.xor.v2i64(<2 x i64>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.abs.i8(i8, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.uadd.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #2

; uselistorder directives
uselistorder ptr @printf, { 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.bitreverse.i128, { 1, 0 }
uselistorder ptr @llvm.abs.i32, { 2, 1, 0 }
uselistorder ptr @llvm.bitreverse.i32, { 2, 1, 0 }
uselistorder ptr @llvm.ctpop.i32, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.memcpy.p0.p0.i64, { 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.memset.p0.i64, { 3, 2, 1, 0 }

attributes #0 = { noinline }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
