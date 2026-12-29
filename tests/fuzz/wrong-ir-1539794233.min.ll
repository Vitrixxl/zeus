; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-9/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-9/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [8 x i64] [i64 562949953421312, i64 1073741824, i64 34359738368, i64 9223372036854775807, i64 256, i64 9223372036854775807, i64 -9223372036854775808, i64 -9223372036854775808]
@g1 = global [8 x i64] [i64 -1, i64 128, i64 -9223372036854775808, i64 -1657450141100430660, i64 9223372036854775807, i64 -1, i64 -9223372036854775808, i64 9223372036854775807]
@g2 = global [64 x i1] [i1 false, i1 false, i1 false, i1 true, i1 false, i1 false, i1 true, i1 false, i1 false, i1 true, i1 false, i1 false, i1 true, i1 true, i1 false, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 false, i1 false, i1 false, i1 false, i1 false, i1 true, i1 false, i1 false, i1 false, i1 true, i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 true, i1 true, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true, i1 true, i1 true, i1 false, i1 false, i1 false, i1 false, i1 true, i1 true, i1 true, i1 true, i1 false, i1 false, i1 true, i1 false]
@g3 = global [16 x i32] [i32 0, i32 -1, i32 -1, i32 205104345, i32 -1540488132, i32 2, i32 2147483647, i32 -1, i32 2147483647, i32 2147483647, i32 1, i32 0, i32 -2147483648, i32 -2147483648, i32 2, i32 -131600472]
@g4 = global [4 x i128] [i128 2, i128 9223372036854775807, i128 -1, i128 -9223372036854775808]
@g5 = global [32 x i1] [i1 true, i1 true, i1 false, i1 true, i1 false, i1 true, i1 true, i1 true, i1 true, i1 false, i1 false, i1 false, i1 true, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 false, i1 false]
@fmt = constant [6 x i8] c"%llx\0A\00"

define <8 x i8> @f0(i64 %p0, i32 %p1) {
entry:
  %v1 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 6), align 8
  %v2 = trunc i64 %v1 to i8
  %v3 = insertelement <16 x i8> poison, i8 %v2, i32 0
  %v4 = shufflevector <16 x i8> %v3, <16 x i8> poison, <16 x i32> zeroinitializer
  %v5 = add <16 x i8> %v4, <i8 -1, i8 -128, i8 0, i8 0, i8 4, i8 127, i8 -1, i8 -41, i8 2, i8 -128, i8 67, i8 -128, i8 54, i8 127, i8 -128, i8 127>
  %v6 = add <16 x i8> %v5, %v5
  %v7 = and i64 %v1, 7
  %v8 = getelementptr inbounds i64, ptr @g0, i64 %v7
  %v9 = load i64, ptr %v8, align 8
  %v10 = or i32 %p1, %p1
  %v11 = trunc i64 %v9 to i32
  %v12 = insertelement <8 x i32> poison, i32 %v11, i32 0
  %v13 = shufflevector <8 x i32> %v12, <8 x i32> poison, <8 x i32> zeroinitializer
  %v14 = add <8 x i32> %v13, <i32 -2147483648, i32 2147483647, i32 -1, i32 16384, i32 -1, i32 -2147483648, i32 1086680569, i32 8>
  %v15 = lshr <8 x i32> %v14, splat (i32 2)
  %v16 = lshr <8 x i32> zeroinitializer, splat (i32 2)
  %v17 = add nsw <8 x i32> %v15, %v16
  %v18 = sub nsw <8 x i32> %v15, %v16
  store i64 %p0, ptr getelementptr inbounds ([8 x i64], ptr @g1, i64 0, i64 5), align 8
  %v19 = call i32 @llvm.vector.reduce.smin.v3i32(<3 x i32> <i32 16, i32 1, i32 1024>)
  %v20 = insertelement <4 x i32> poison, i32 %v11, i32 0
  %v21 = shufflevector <4 x i32> %v20, <4 x i32> poison, <4 x i32> zeroinitializer
  %v22 = add <4 x i32> %v21, <i32 2147483647, i32 2147483647, i32 -2147483648, i32 2147483647>
  %v23 = call <4 x i32> @llvm.ssub.sat.v4i32(<4 x i32> %v22, <4 x i32> %v22)
  %v26 = insertelement <8 x i8> poison, i8 %v2, i32 0
  %v27 = shufflevector <8 x i8> %v26, <8 x i8> poison, <8 x i32> zeroinitializer
  %v28 = add <8 x i8> %v27, <i8 -128, i8 -1, i8 127, i8 -1, i8 -1, i8 -113, i8 -21, i8 4>
  %v29 = and i64 9223372036854775807, 7
  %v30 = or i64 %v29, 1
  %v31 = mul i64 %v30, 1
  br label %b24

b24:                                              ; preds = %b24, %entry
  %i32 = phi i64 [ 0, %entry ], [ %v43, %b24 ]
  %c33 = phi i64 [ %p0, %entry ], [ %i32, %b24 ]
  %c34 = phi <8 x i8> [ %v28, %entry ], [ %v28, %b24 ]
  %v35 = trunc i64 %v9 to i32
  %v36 = insertelement <3 x i32> poison, i32 %v35, i32 0
  %v37 = shufflevector <3 x i32> %v36, <3 x i32> poison, <3 x i32> zeroinitializer
  %v38 = add <3 x i32> %v37, <i32 -1, i32 -2147483648, i32 -2147483648>
  %v39 = call i32 @llvm.vector.reduce.and.v3i32(<3 x i32> %v38)
  %v40 = or i64 %v1, 1
  %v41 = lshr i64 %v9, 1
  %v42 = srem i64 %v41, %v40
  %v43 = add i64 %i32, 1
  %v44 = icmp ult i64 %v43, %v31
  br i1 %v44, label %b24, label %b25

b25:                                              ; preds = %b24
  %v45 = phi i64 [ %v42, %b24 ]
  %v46 = and i64 %v45, 63
  %v47 = shl i64 %v45, %v46
  %v48 = trunc i32 %v10 to i16
  %v49 = call i16 @llvm.bitreverse.i16(i16 %v48)
  %v50 = and i64 %v47, 63
  %v51 = getelementptr inbounds i1, ptr @g2, i64 %v50
  %v52 = trunc i32 %p1 to i1
  store i1 %v52, ptr %v51, align 1
  %v53 = icmp sle i8 %v2, %v2
  %v54 = call i32 @llvm.fshr.i32(i32 %v19, i32 %v11, i32 2147483647)
  %v55 = icmp sle i64 %v45, %v45
  %v56 = select i1 %v55, i64 %v9, i64 9223372036854775807
  %v57 = and i64 -9223372036854775808, 15
  %v58 = getelementptr inbounds i32, ptr @g3, i64 %v57
  %v59 = load i32, ptr %v58, align 4
  %v60 = trunc i32 %p1 to i8
  %v61 = insertelement <8 x i8> poison, i8 %v60, i32 0
  %v62 = shufflevector <8 x i8> %v61, <8 x i8> poison, <8 x i32> zeroinitializer
  %v63 = add <8 x i8> %v62, <i8 127, i8 -1, i8 127, i8 1, i8 7, i8 127, i8 1, i8 -1>
  %v64 = call i8 @llvm.vector.reduce.xor.v8i8(<8 x i8> %v63)
  %v65 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 14), align 4
  %v66 = sub <2 x i64> zeroinitializer, splat (i64 -1)
  %v67 = sub i64 %v9, %v56
  %v68 = add i64 %v67, %v67
  %v69 = add i32 %v54, %v19
  br i1 %v55, label %b70, label %b72

b70:                                              ; preds = %b25
  %v73 = sub i32 %v54, %v69
  br i1 %v55, label %b74, label %b75

b74:                                              ; preds = %b70
  %v77 = mul i64 8, %v56
  %v78 = insertelement <3 x i32> poison, i32 %v19, i32 0
  %v79 = shufflevector <3 x i32> %v78, <3 x i32> poison, <3 x i32> zeroinitializer
  %v80 = add <3 x i32> %v79, <i32 16777216, i32 524288, i32 512>
  %v81 = add <3 x i32> %v80, %v80
  %v82 = trunc i64 %p0 to i32
  br label %b76

b75:                                              ; preds = %b70
  %v83 = sub i128 9223372036854775807, -9223372036854775808
  %v84 = trunc i64 %v67 to i32
  %v85 = and i64 %v47, 7
  %v86 = getelementptr inbounds i64, ptr @g1, i64 %v85
  %v87 = load i64, ptr %v86, align 8
  br label %b76

b76:                                              ; preds = %b75, %b74
  %v88 = phi i32 [ %v73, %b74 ], [ %v69, %b75 ]
  %v89 = and i16 32767, 15
  switch i16 %v89, label %b91 [
    i16 4, label %b92
    i16 11, label %b93
    i16 0, label %b94
    i16 12, label %b95
    i16 6, label %b92
  ]

b92:                                              ; preds = %b76, %b76
  %v96 = mul i32 -1, %p1
  %v99 = and i32 %v10, 7
  %v100 = or i32 %v99, 1
  %v101 = mul i32 %v100, 3
  br label %b97

b97:                                              ; preds = %b137, %b92
  %i102 = phi i32 [ 0, %b92 ], [ %v141, %b137 ]
  %c103 = phi i64 [ %v67, %b92 ], [ -1, %b137 ]
  %c104 = phi i32 [ %v59, %b92 ], [ %v73, %b137 ]
  %v105 = and i64 %v47, 7
  %v106 = getelementptr inbounds i64, ptr @g0, i64 %v105
  %v107 = load i64, ptr %v106, align 8
  store i32 %v69, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 3), align 4
  %v108 = sub i32 %v88, 536870912
  %v109 = trunc i32 %v10 to i16
  %v110 = insertelement <16 x i16> poison, i16 %v109, i32 0
  %v111 = shufflevector <16 x i16> %v110, <16 x i16> poison, <16 x i32> zeroinitializer
  %v112 = add <16 x i16> %v111, zeroinitializer
  %v113 = and <16 x i16> <i16 -1, i16 16, i16 2, i16 25207, i16 2, i16 -9633, i16 1, i16 32767, i16 -1, i16 16, i16 -29084, i16 32767, i16 32767, i16 -1, i16 8192, i16 -32768>, %v112
  %v114 = or i16 %v49, %v109
  %v117 = and i32 2147483647, 7
  %v118 = or i32 %v117, 1
  %v119 = mul i32 %v118, 2
  br label %b115

b115:                                             ; preds = %b115, %b97
  %i120 = phi i32 [ 0, %b97 ], [ %v127, %b115 ]
  %c121 = phi i64 [ %v68, %b97 ], [ %v45, %b115 ]
  %v122 = call i1 @llvm.usub.sat.i1(i1 true, i1 %v55)
  %v123 = trunc i32 %i102 to i16
  %v124 = zext i8 %v2 to i16
  %v125 = and i1 %v52, false
  %v126 = lshr i1 %v52, %v125
  %v127 = add i32 %i120, 2
  %v128 = icmp ult i32 %v127, %v119
  br i1 %v128, label %b115, label %b116

b116:                                             ; preds = %b115
  %v129 = phi i16 [ 32767, %b115 ]
  %v130 = phi i1 [ %v126, %b115 ]
  %v131 = trunc i64 %v107 to i16
  %v132 = insertelement <8 x i16> poison, i16 %v131, i32 0
  %v133 = shufflevector <8 x i16> %v132, <8 x i16> poison, <8 x i32> zeroinitializer
  %v134 = add <8 x i16> %v133, <i16 3, i16 -32768, i16 -1, i16 -32746, i16 -1, i16 -1, i16 32767, i16 -32768>
  %v135 = and i32 %v54, 7
  %v136 = extractelement <8 x i16> %v134, i32 %v135
  br i1 false, label %b98, label %b137

b137:                                             ; preds = %b116
  %v138 = sext i64 %v45 to i128
  %v139 = or i128 %v138, 1
  %v140 = udiv i128 9223372036854775807, %v139
  %v141 = add i32 %i102, 3
  %v142 = icmp ne i32 %v141, %v101
  br i1 %v142, label %b97, label %b98

b98:                                              ; preds = %b137, %b116
  %v143 = phi i1 [ %v55, %b116 ], [ %v130, %b137 ]
  %v144 = phi i1 [ false, %b116 ], [ %v55, %b137 ]
  %v145 = sext i8 %v64 to i16
  %v146 = insertelement <16 x i16> poison, i16 %v145, i32 0
  %v147 = shufflevector <16 x i16> %v146, <16 x i16> poison, <16 x i32> zeroinitializer
  %v148 = add <16 x i16> %v147, <i16 8192, i16 22615, i16 -13914, i16 -32768, i16 32767, i16 1, i16 -1, i16 2, i16 32767, i16 1, i16 25768, i16 -1, i16 32, i16 32, i16 32767, i16 -5320>
  %v149 = xor <16 x i16> %v148, %v148
  br label %b90

b93:                                              ; preds = %b76
  br i1 %v53, label %b150, label %b152

b150:                                             ; preds = %b93
  br i1 %v52, label %b153, label %b154

b153:                                             ; preds = %b150
  %v156 = trunc <8 x i32> %v14 to <8 x i8>
  %v157 = zext i1 %v52 to i16
  %v158 = insertelement <16 x i16> poison, i16 %v157, i32 0
  %v159 = shufflevector <16 x i16> %v158, <16 x i16> poison, <16 x i32> zeroinitializer
  %v160 = add <16 x i16> %v159, <i16 32767, i16 -1, i16 -32768, i16 32767, i16 -9562, i16 -32768, i16 32767, i16 14958, i16 0, i16 -32768, i16 -32768, i16 -32768, i16 2, i16 -3353, i16 11560, i16 -32768>
  %v161 = or <16 x i16> %v160, splat (i16 1)
  %v162 = lshr <16 x i16> zeroinitializer, splat (i16 1)
  %v163 = srem <16 x i16> %v162, %v161
  %v164 = add i64 %v68, %v68
  %v165 = call i16 @llvm.ctlz.i16(i16 %v157, i1 false)
  br label %b155

b154:                                             ; preds = %b150
  %v166 = or <4 x i32> %v22, %v23
  br label %b155

b155:                                             ; preds = %b154, %b153
  %v167 = phi i64 [ 8192, %b153 ], [ %v68, %b154 ]
  %v168 = phi <8 x i8> [ %v63, %b153 ], [ zeroinitializer, %b154 ]
  %v169 = and i16 %v48, 15
  %v170 = lshr i16 %v49, %v169
  %v171 = and i64 %v68, 63
  %v172 = getelementptr inbounds i1, ptr @g2, i64 %v171
  %v173 = load i1, ptr %v172, align 1
  br label %b152

b152:                                             ; preds = %b155, %b93
  %v174 = phi i1 [ %v53, %b93 ], [ %v53, %b155 ]
  %v175 = icmp eq i32 %v69, 795137495
  %v176 = insertelement <4 x i64> poison, i64 %p0, i32 0
  %v177 = shufflevector <4 x i64> %v176, <4 x i64> poison, <4 x i32> zeroinitializer
  %v178 = add <4 x i64> %v177, <i64 -1712647879680536343, i64 -9223372036854775808, i64 3613299014883620196, i64 -1>
  %v179 = call <4 x i64> @llvm.smax.v4i64(<4 x i64> zeroinitializer, <4 x i64> %v178)
  br label %b90

b94:                                              ; preds = %b76
  %v180 = insertelement <4 x i16> <i16 32767, i16 8, i16 -32768, i16 22522>, i16 450, i32 1
  br i1 %v53, label %b181, label %b183

b181:                                             ; preds = %b94
  %v184 = call <4 x i32> @llvm.cttz.v4i32(<4 x i32> %v23, i1 false)
  %v185 = add i1 %v53, %v55
  br label %b183

b183:                                             ; preds = %b181, %b94
  %v186 = phi i1 [ %v52, %b94 ], [ %v53, %b181 ]
  %v187 = phi i1 [ false, %b94 ], [ %v53, %b181 ]
  %v188 = phi i1 [ true, %b94 ], [ %v55, %b181 ]
  br label %b90

b95:                                              ; preds = %b76
  br label %b90

b91:                                              ; preds = %b76
  br label %b90

b90:                                              ; preds = %b91, %b95, %b183, %b152, %b98
  %v189 = phi i1 [ false, %b98 ], [ %v55, %b152 ], [ %v188, %b183 ], [ %v55, %b95 ], [ %v53, %b91 ]
  br label %b72

b72:                                              ; preds = %b90, %b25
  %v190 = phi i1 [ %v53, %b25 ], [ %v55, %b90 ]
  ret <8 x i8> %v63
}

; Function Attrs: alwaysinline
define <16 x i16> @f1(i64 %p0, i1 %p1, <2 x i32> %p2, i64 %p3, i1 %p4, i64 %p5) #0 {
entry:
  %v191 = and i64 %p3, 63
  %v192 = lshr i64 %p0, %v191
  %v193 = trunc i64 %p3 to i16
  %v194 = insertelement <8 x i16> poison, i16 %v193, i32 0
  %v195 = shufflevector <8 x i16> %v194, <8 x i16> poison, <8 x i32> zeroinitializer
  %v196 = add <8 x i16> %v195, zeroinitializer
  %v197 = icmp ule <8 x i16> %v196, <i16 -1, i16 -32768, i16 1, i16 16384, i16 32767, i16 -1, i16 1, i16 -1>
  %v198 = and i64 32768, 3
  %v199 = getelementptr inbounds i128, ptr @g4, i64 %v198
  store i128 9223372036854775807, ptr %v199, align 16
  %v200 = sext i1 %p1 to i32
  %v201 = xor i32 %v200, 2
  %v202 = zext i64 %v192 to i128
  %v203 = call { i128, i1 } @llvm.umul.with.overflow.i128(i128 562949953421312, i128 %v202)
  %v204 = extractvalue { i128, i1 } %v203, 0
  %v205 = extractvalue { i128, i1 } %v203, 1
  %v208 = and i16 %v193, 7
  %v209 = or i16 %v208, 1
  %v210 = mul i16 %v209, 2
  br label %b206

b206:                                             ; preds = %b206, %entry
  %i211 = phi i16 [ 0, %entry ], [ %v219, %b206 ]
  %c212 = phi i1 [ %p1, %entry ], [ %v205, %b206 ]
  %c213 = phi i32 [ %v200, %entry ], [ %c214, %b206 ]
  %c214 = phi i32 [ %v201, %entry ], [ %c213, %b206 ]
  %v215 = xor i1 %c212, %p4
  %v216 = icmp ugt i64 %p5, %p3
  %v217 = select i1 %v216, i64 %p0, i64 %p5
  %v218 = call i8 @llvm.vector.reduce.and.v16i8(<16 x i8> <i8 0, i8 3, i8 -128, i8 -1, i8 3, i8 127, i8 -1, i8 -1, i8 3, i8 -128, i8 -1, i8 -1, i8 3, i8 115, i8 -1, i8 -1>)
  %v219 = add i16 %i211, 2
  %v220 = icmp ne i16 %v219, %v210
  br i1 %v220, label %b206, label %b207

b207:                                             ; preds = %b206
  %v221 = phi i1 [ %c212, %b206 ]
  %v222 = zext <8 x i8> <i8 2, i8 -128, i8 -29, i8 0, i8 -128, i8 -128, i8 -2, i8 8> to <8 x i32>
  %v223 = add i32 %v201, %v200
  %v224 = or i32 %v201, 1
  %v225 = urem i32 272817988, %v224
  %v226 = zext i1 %v205 to i8
  %v227 = mul i8 %v226, %v226
  %v228 = and i8 %v226, 7
  %v229 = shl i8 %v226, %v228
  %v230 = and i64 %p5, 15
  switch i64 %v230, label %b232 [
    i64 8, label %b233
    i64 14, label %b234
    i64 5, label %b233
    i64 11, label %b234
    i64 12, label %b233
    i64 9, label %b234
    i64 3, label %b233
  ]

b233:                                             ; preds = %b207, %b207, %b207, %b207
  %v235 = trunc i128 %v204 to i8
  %v236 = insertelement <32 x i8> poison, i8 %v235, i32 0
  %v237 = shufflevector <32 x i8> %v236, <32 x i8> poison, <32 x i32> zeroinitializer
  %v238 = add <32 x i8> %v237, <i8 16, i8 127, i8 4, i8 1, i8 3, i8 127, i8 2, i8 -128, i8 -128, i8 1, i8 -1, i8 -1, i8 37, i8 -128, i8 -128, i8 127, i8 1, i8 3, i8 8, i8 127, i8 117, i8 -22, i8 -1, i8 3, i8 127, i8 127, i8 127, i8 1, i8 -128, i8 -128, i8 64, i8 37>
  %v239 = and i32 %v201, 31
  %v240 = insertelement <32 x i8> %v238, i8 %v229, i32 %v239
  %v241 = add i64 -1, %p0
  %v242 = and i64 %p5, 7
  %v243 = getelementptr inbounds i64, ptr @g0, i64 %v242
  store i64 -5756824893944525617, ptr %v243, align 8
  br label %b231

b234:                                             ; preds = %b207, %b207, %b207
  %v244 = mul i32 %v201, 3
  %v245 = icmp uge <8 x i16> <i16 -11392, i16 -32768, i16 32767, i16 -3494, i16 -1, i16 -13080, i16 32767, i16 32767>, %v196
  %v246 = select <8 x i1> %v245, <8 x i16> %v196, <8 x i16> %v196
  %v247 = call i32 @llvm.bitreverse.i32(i32 %v223)
  br label %b231

b232:                                             ; preds = %b207
  %v248 = zext i8 %v227 to i16
  %v249 = insertelement <16 x i16> poison, i16 %v248, i32 0
  %v250 = shufflevector <16 x i16> %v249, <16 x i16> poison, <16 x i32> zeroinitializer
  %v251 = add <16 x i16> %v250, <i16 3, i16 1, i16 256, i16 -1, i16 32767, i16 32767, i16 32767, i16 -1, i16 3, i16 -32768, i16 32767, i16 16384, i16 18014, i16 0, i16 64, i16 2>
  %v252 = lshr <16 x i16> %v251, splat (i16 2)
  %v253 = lshr <16 x i16> %v251, splat (i16 2)
  %v254 = add nuw <16 x i16> %v252, %v253
  %v255 = sub nsw <16 x i16> %v252, %v253
  %v256 = sub i32 %v225, %v225
  %v257 = and i32 %v201, 3
  %v258 = insertelement <4 x i16> <i16 2, i16 -32768, i16 -32768, i16 3>, i16 %v193, i32 %v257
  br label %b231

b231:                                             ; preds = %b232, %b234, %b233
  %v259 = phi i64 [ %v241, %b233 ], [ %v192, %b234 ], [ %p5, %b232 ]
  %v260 = call i64 @llvm.bitreverse.i64(i64 %v192)
  %v261 = and i32 2147483647, 7
  %v262 = extractelement <8 x i16> %v196, i32 %v261
  %v263 = icmp sgt i64 %v260, %v192
  %v264 = sub i64 %p0, %p0
  %v265 = trunc i16 %v262 to i8
  %v266 = insertelement <32 x i8> poison, i8 %v265, i32 0
  %v267 = shufflevector <32 x i8> %v266, <32 x i8> poison, <32 x i32> zeroinitializer
  %v268 = add <32 x i8> %v267, <i8 -128, i8 -128, i8 127, i8 -72, i8 127, i8 -1, i8 -1, i8 127, i8 -128, i8 -128, i8 -103, i8 4, i8 1, i8 127, i8 8, i8 49, i8 -128, i8 -1, i8 -1, i8 2, i8 127, i8 32, i8 -36, i8 -128, i8 127, i8 -1, i8 -1, i8 3, i8 -45, i8 -1, i8 -128, i8 -1>
  %v269 = and <32 x i8> %v268, splat (i8 7)
  %v270 = lshr <32 x i8> <i8 2, i8 -128, i8 1, i8 -1, i8 -128, i8 -1, i8 -52, i8 1, i8 -1, i8 -1, i8 -1, i8 1, i8 1, i8 -62, i8 8, i8 -1, i8 32, i8 127, i8 3, i8 3, i8 1, i8 -1, i8 -128, i8 -128, i8 -1, i8 16, i8 127, i8 65, i8 -1, i8 4, i8 -96, i8 127>, %v269
  %v271 = and i8 %v226, 15
  switch i8 %v271, label %b273 [
    i8 10, label %b274
    i8 2, label %b275
    i8 5, label %b276
    i8 6, label %b277
    i8 1, label %b274
    i8 3, label %b275
  ]

b274:                                             ; preds = %b231, %b231
  %v278 = zext i1 %v263 to i16
  %v279 = insertelement <16 x i16> poison, i16 %v278, i32 0
  %v280 = shufflevector <16 x i16> %v279, <16 x i16> poison, <16 x i32> zeroinitializer
  %v281 = add <16 x i16> %v280, <i16 4096, i16 -6561, i16 32767, i16 -32768, i16 -32768, i16 1, i16 -32768, i16 1, i16 1, i16 -1, i16 -1, i16 1, i16 1, i16 -32345, i16 0, i16 31821>
  %v282 = zext <16 x i16> %v281 to <16 x i32>
  store i1 false, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 19), align 1
  %v283 = call i16 @llvm.abs.i16(i16 %v262, i1 false)
  br label %b272

b275:                                             ; preds = %b231, %b231
  br label %b272

b276:                                             ; preds = %b231
  br label %b272

b277:                                             ; preds = %b231
  br label %b272

b273:                                             ; preds = %b231
  br label %b272

b272:                                             ; preds = %b273, %b277, %b276, %b275, %b274
  %v284 = phi i16 [ %v262, %b274 ], [ %v262, %b275 ], [ %v193, %b276 ], [ %v262, %b277 ], [ %v262, %b273 ]
  %v285 = phi i16 [ %v278, %b274 ], [ %v262, %b275 ], [ %v193, %b276 ], [ %v262, %b277 ], [ %v193, %b273 ]
  %v286 = insertelement <16 x i16> poison, i16 %v285, i32 0
  %v287 = shufflevector <16 x i16> %v286, <16 x i16> poison, <16 x i32> zeroinitializer
  %v288 = add <16 x i16> %v287, <i16 32767, i16 8192, i16 -1, i16 3, i16 32767, i16 -32768, i16 0, i16 32, i16 32767, i16 -32768, i16 0, i16 9752, i16 32767, i16 32767, i16 2048, i16 32767>
  ret <16 x i16> %v288
}

define i32 @f2(i64 %p0, i64 %p1, i64 %p2, i64 %p3) {
entry:
  %v289 = trunc i64 %p1 to i32
  %v290 = insertelement <8 x i32> poison, i32 %v289, i32 0
  %v291 = shufflevector <8 x i32> %v290, <8 x i32> poison, <8 x i32> zeroinitializer
  %v292 = add <8 x i32> %v291, <i32 2147483647, i32 -1, i32 -2147483648, i32 1930736200, i32 64, i32 3, i32 32, i32 3>
  %v293 = call i32 @llvm.vector.reduce.mul.v8i32(<8 x i32> %v292)
  %v296 = trunc i64 %p2 to i16
  %v297 = and i16 %v296, 7
  %v298 = or i16 %v297, 1
  %v299 = mul i16 %v298, 1
  br label %b294

b294:                                             ; preds = %b294, %entry
  %i300 = phi i16 [ 0, %entry ], [ %v312, %b294 ]
  %c301 = phi i64 [ %p2, %entry ], [ %p1, %b294 ]
  %c302 = phi i32 [ %v289, %entry ], [ %v293, %b294 ]
  %c303 = phi <4 x i64> [ <i64 1, i64 -9223372036854775808, i64 9223372036854775807, i64 -6074043036466975974>, %entry ], [ %c303, %b294 ]
  %v304 = sub i64 %c301, %p1
  %v305 = trunc i16 %i300 to i8
  %v306 = insertelement <32 x i8> poison, i8 %v305, i32 0
  %v307 = shufflevector <32 x i8> %v306, <32 x i8> poison, <32 x i32> zeroinitializer
  %v308 = add <32 x i8> %v307, <i8 121, i8 127, i8 -126, i8 -128, i8 99, i8 -13, i8 32, i8 -1, i8 -1, i8 -1, i8 -128, i8 8, i8 127, i8 -49, i8 4, i8 4, i8 2, i8 28, i8 79, i8 4, i8 -128, i8 -11, i8 71, i8 127, i8 127, i8 -128, i8 -1, i8 127, i8 127, i8 1, i8 50, i8 8>
  %v309 = call <32 x i8> @llvm.ctpop.v32i8(<32 x i8> %v308)
  %v310 = xor i8 %v305, %v305
  %v311 = add i8 %v310, %v305
  %v312 = add i16 %i300, 1
  %v313 = icmp ult i16 %v312, %v299
  br i1 %v313, label %b294, label %b295

b295:                                             ; preds = %b294
  %v314 = phi i8 [ %v305, %b294 ]
  %v315 = trunc i32 %v289 to i16
  %v316 = or i16 %v315, %v315
  %v317 = trunc i64 %p0 to i1
  %v318 = sub i1 %v317, %v317
  %v319 = and i128 -1, 1024
  %v320 = or i32 256, %v293
  %v321 = and i64 %p1, 7
  %v322 = getelementptr inbounds i64, ptr @g0, i64 %v321
  %v323 = load i64, ptr %v322, align 8
  %v324 = lshr i32 %v293, 2
  %v325 = lshr i32 %v320, 2
  %v326 = add nuw nsw i32 %v324, %v325
  %v327 = sub nsw i32 %v324, %v325
  %v328 = xor <2 x i64> <i64 -9223372036854775808, i64 9223372036854775807>, zeroinitializer
  %v329 = and i8 %v314, 15
  switch i8 %v329, label %b331 [
    i8 8, label %b332
    i8 11, label %b333
    i8 6, label %b334
    i8 7, label %b332
  ]

b332:                                             ; preds = %b295, %b295
  %v335 = and i8 %v314, %v314
  %v336 = mul i32 %v326, %v293
  br label %b330

b333:                                             ; preds = %b295
  %v337 = call i8 @llvm.smin.i8(i8 %v314, i8 %v314)
  %v338 = xor i128 %v319, %v319
  br label %b330

b334:                                             ; preds = %b295
  %v339 = and i64 %p2, %p1
  %v340 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 29), align 1
  store i64 0, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 3), align 8
  br label %b330

b331:                                             ; preds = %b295
  %v341 = and i64 %p2, 15
  %v342 = getelementptr inbounds i32, ptr @g3, i64 %v341
  %v343 = load i32, ptr %v342, align 4
  %v344 = and i64 %p3, 31
  %v345 = getelementptr inbounds i1, ptr @g5, i64 %v344
  store i1 %v317, ptr %v345, align 1
  %v346 = and i64 %p2, 3
  %v347 = getelementptr inbounds i128, ptr @g4, i64 %v346
  store i128 %v319, ptr %v347, align 16
  br label %b330

b330:                                             ; preds = %b331, %b334, %b333, %b332
  %v348 = phi i32 [ %v326, %b332 ], [ %v327, %b333 ], [ 3, %b334 ], [ %v343, %b331 ]
  %v349 = phi i8 [ %v314, %b332 ], [ %v314, %b333 ], [ %v314, %b334 ], [ %v314, %b331 ]
  %v350 = phi i32 [ %v327, %b332 ], [ %v327, %b333 ], [ %v327, %b334 ], [ %v327, %b331 ]
  %v351 = and i16 %v315, 15
  switch i16 %v351, label %b353 [
    i16 10, label %b354
    i16 0, label %b354
  ]

b354:                                             ; preds = %b330, %b330
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g4, i64 51, i1 false)
  br label %b352

b353:                                             ; preds = %b330
  %v355 = insertelement <3 x i32> poison, i32 %v320, i32 0
  %v356 = shufflevector <3 x i32> %v355, <3 x i32> poison, <3 x i32> zeroinitializer
  %v357 = add <3 x i32> %v356, <i32 1708890754, i32 993462683, i32 131072>
  %v358 = lshr <3 x i32> zeroinitializer, splat (i32 2)
  %v359 = lshr <3 x i32> %v357, splat (i32 2)
  %v360 = add nuw <3 x i32> %v358, %v359
  %v361 = sub nsw <3 x i32> %v358, %v359
  %v362 = and i8 %v349, %v349
  br label %b352

b352:                                             ; preds = %b353, %b354
  %v363 = phi <3 x i32> [ <i32 2147483647, i32 2147483647, i32 -1>, %b354 ], [ %v357, %b353 ]
  %v364 = trunc i32 %v289 to i16
  %v365 = insertelement <8 x i16> poison, i16 %v364, i32 0
  %v366 = shufflevector <8 x i16> %v365, <8 x i16> poison, <8 x i32> zeroinitializer
  %v367 = add <8 x i16> %v366, <i16 -32768, i16 4, i16 25468, i16 -1, i16 29797, i16 32767, i16 -1, i16 -1>
  %v368 = or <8 x i16> %v367, splat (i16 1)
  %v369 = lshr <8 x i16> %v367, splat (i16 1)
  %v370 = srem <8 x i16> %v369, %v368
  %v371 = call <8 x i8> @f0(i64 %p3, i32 %v350)
  %v372 = zext i8 %v349 to i16
  %v373 = trunc <4 x i64> zeroinitializer to <4 x i32>
  %v374 = icmp ule i64 %p0, %p3
  %v375 = select i1 %v374, i64 %p0, i64 %p3
  %v376 = icmp sge i32 %v293, %v326
  %v377 = select i1 %v376, i8 %v349, i8 %v349
  %v378 = call <8 x i8> @f0(i64 %v375, i32 %v350)
  %v379 = add i64 %v375, %v375
  %v380 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 1), align 8
  br i1 true, label %b381, label %b382

b381:                                             ; preds = %b352
  %v384 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 1), align 8
  %v385 = and i64 %v323, 15
  %v386 = getelementptr inbounds i32, ptr @g3, i64 %v385
  %v387 = load i32, ptr %v386, align 4
  %v388 = add i64 %v380, 72057594037927936
  %v389 = and i64 %p2, 63
  %v390 = getelementptr inbounds i1, ptr @g2, i64 %v389
  %v391 = load i1, ptr %v390, align 1
  br label %b383

b382:                                             ; preds = %b352
  %v392 = trunc i64 %v380 to i32
  %v393 = trunc i128 %v319 to i32
  %v394 = insertelement <2 x i32> poison, i32 %v393, i32 0
  %v395 = shufflevector <2 x i32> %v394, <2 x i32> poison, <2 x i32> zeroinitializer
  %v396 = add <2 x i32> %v395, <i32 -1, i32 0>
  %v397 = call <16 x i16> @f1(i64 %p3, i1 %v317, <2 x i32> %v396, i64 %p3, i1 false, i64 %v379)
  br label %b383

b383:                                             ; preds = %b382, %b381
  %v398 = phi i64 [ -1, %b381 ], [ %v375, %b382 ]
  %v399 = lshr i64 %v379, 2
  %v400 = lshr i64 %v323, 2
  %v401 = add nuw i64 %v399, %v400
  %v402 = sub nsw i64 %v399, %v400
  %v403 = call i32 @llvm.cttz.i32(i32 -1, i1 false)
  br i1 %v317, label %b404, label %b405

b404:                                             ; preds = %b383
  call void @llvm.memcpy.p0.p0.i64(ptr @g1, ptr @g3, i64 51, i1 false)
  br i1 %v317, label %b407, label %b408

b407:                                             ; preds = %b404
  store i1 %v318, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 61), align 1
  %v410 = and i64 %v401, 7
  %v411 = getelementptr inbounds i64, ptr @g0, i64 %v410
  %v412 = load i64, ptr %v411, align 8
  %v413 = mul i64 %v323, %v402
  %v414 = icmp ule <2 x i64> <i64 3, i64 -9223372036854775808>, zeroinitializer
  %v415 = select <2 x i1> %v414, <2 x i64> %v328, <2 x i64> %v328
  %v416 = call <8 x i8> @f0(i64 %v375, i32 %v327)
  br label %b409

b408:                                             ; preds = %b404
  %v417 = icmp ugt i8 %v314, %v377
  %v418 = trunc i16 %v372 to i8
  %v419 = insertelement <16 x i8> poison, i8 %v418, i32 0
  %v420 = shufflevector <16 x i8> %v419, <16 x i8> poison, <16 x i32> zeroinitializer
  %v421 = add <16 x i8> %v420, <i8 -61, i8 3, i8 127, i8 127, i8 127, i8 114, i8 127, i8 127, i8 32, i8 -128, i8 8, i8 127, i8 0, i8 3, i8 -39, i8 -1>
  %v422 = select i1 %v417, <16 x i8> %v421, <16 x i8> %v421
  %v423 = and i64 %v398, 15
  switch i64 %v423, label %b425 [
    i64 9, label %b426
    i64 0, label %b427
    i64 10, label %b428
    i64 2, label %b429
    i64 1, label %b426
  ]

b426:                                             ; preds = %b408, %b408
  %v430 = and i64 %v401, 15
  %v431 = getelementptr inbounds i32, ptr @g3, i64 %v430
  store i32 %v350, ptr %v431, align 4
  br label %b424

b427:                                             ; preds = %b408
  br label %b424

b428:                                             ; preds = %b408
  br label %b424

b429:                                             ; preds = %b408
  br label %b424

b425:                                             ; preds = %b408
  br label %b424

b424:                                             ; preds = %b425, %b429, %b428, %b427, %b426
  %v432 = phi i32 [ %v350, %b426 ], [ -1208216982, %b427 ], [ %v350, %b428 ], [ %v348, %b429 ], [ %v403, %b425 ]
  %v433 = phi i32 [ %v348, %b426 ], [ %v350, %b427 ], [ %v348, %b428 ], [ %v348, %b429 ], [ %v350, %b425 ]
  br label %b409

b409:                                             ; preds = %b424, %b407
  %v434 = phi i64 [ %v412, %b407 ], [ %v402, %b424 ]
  %v435 = phi <2 x i64> [ %v328, %b407 ], [ <i64 3, i64 -9223372036854775808>, %b424 ]
  %v436 = phi <2 x i1> [ %v414, %b407 ], [ <i1 false, i1 true>, %b424 ]
  br label %b406

b405:                                             ; preds = %b383
  br label %b406

b406:                                             ; preds = %b405, %b409
  %v437 = phi <2 x i1> [ %v436, %b409 ], [ zeroinitializer, %b405 ]
  %v438 = phi <2 x i1> [ %v436, %b409 ], [ <i1 true, i1 false>, %b405 ]
  %v439 = phi <2 x i64> [ %v435, %b409 ], [ %v328, %b405 ]
  ret i32 %v327
}

define i32 @main() {
entry:
  %v440 = call <8 x i8> @f0(i64 9223372036854775807, i32 -1117716449)
  %v441 = extractelement <8 x i8> %v440, i32 0
  %v442 = zext i8 %v441 to i64
  %v443 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v444 = mul i64 %v443, 6364136223846793005
  %v445 = xor i64 %v444, %v442
  %v446 = extractelement <8 x i8> %v440, i32 1
  %v447 = zext i8 %v446 to i64
  %v448 = call i64 @llvm.fshl.i64(i64 %v445, i64 %v445, i64 7)
  %v449 = mul i64 %v448, 6364136223846793005
  %v450 = xor i64 %v449, %v447
  %v451 = extractelement <8 x i8> %v440, i32 2
  %v452 = zext i8 %v451 to i64
  %v453 = call i64 @llvm.fshl.i64(i64 %v450, i64 %v450, i64 7)
  %v454 = mul i64 %v453, 6364136223846793005
  %v455 = xor i64 %v454, %v452
  %v456 = extractelement <8 x i8> %v440, i32 3
  %v457 = zext i8 %v456 to i64
  %v458 = call i64 @llvm.fshl.i64(i64 %v455, i64 %v455, i64 7)
  %v459 = mul i64 %v458, 6364136223846793005
  %v460 = xor i64 %v459, %v457
  %v461 = extractelement <8 x i8> %v440, i32 4
  %v462 = zext i8 %v461 to i64
  %v463 = call i64 @llvm.fshl.i64(i64 %v460, i64 %v460, i64 7)
  %v464 = mul i64 %v463, 6364136223846793005
  %v465 = xor i64 %v464, %v462
  %v466 = extractelement <8 x i8> %v440, i32 5
  %v467 = zext i8 %v466 to i64
  %v468 = call i64 @llvm.fshl.i64(i64 %v465, i64 %v465, i64 7)
  %v469 = mul i64 %v468, 6364136223846793005
  %v470 = xor i64 %v469, %v467
  %v471 = extractelement <8 x i8> %v440, i32 6
  %v472 = zext i8 %v471 to i64
  %v473 = call i64 @llvm.fshl.i64(i64 %v470, i64 %v470, i64 7)
  %v474 = mul i64 %v473, 6364136223846793005
  %v475 = xor i64 %v474, %v472
  %v476 = extractelement <8 x i8> %v440, i32 7
  %v477 = zext i8 %v476 to i64
  %v478 = call i64 @llvm.fshl.i64(i64 %v475, i64 %v475, i64 7)
  %v479 = mul i64 %v478, 6364136223846793005
  %v480 = xor i64 %v479, %v477
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v480)
  %v481 = call <8 x i8> @f0(i64 134217728, i32 -2147483648)
  %v482 = extractelement <8 x i8> %v481, i32 0
  %v483 = zext i8 %v482 to i64
  %v484 = call i64 @llvm.fshl.i64(i64 %v480, i64 %v480, i64 7)
  %v485 = mul i64 %v484, 6364136223846793005
  %v486 = xor i64 %v485, %v483
  %v487 = extractelement <8 x i8> %v481, i32 1
  %v488 = zext i8 %v487 to i64
  %v489 = call i64 @llvm.fshl.i64(i64 %v486, i64 %v486, i64 7)
  %v490 = mul i64 %v489, 6364136223846793005
  %v491 = xor i64 %v490, %v488
  %v492 = extractelement <8 x i8> %v481, i32 2
  %v493 = zext i8 %v492 to i64
  %v494 = call i64 @llvm.fshl.i64(i64 %v491, i64 %v491, i64 7)
  %v495 = mul i64 %v494, 6364136223846793005
  %v496 = xor i64 %v495, %v493
  %v497 = extractelement <8 x i8> %v481, i32 3
  %v498 = zext i8 %v497 to i64
  %v499 = call i64 @llvm.fshl.i64(i64 %v496, i64 %v496, i64 7)
  %v500 = mul i64 %v499, 6364136223846793005
  %v501 = xor i64 %v500, %v498
  %v502 = extractelement <8 x i8> %v481, i32 4
  %v503 = zext i8 %v502 to i64
  %v504 = call i64 @llvm.fshl.i64(i64 %v501, i64 %v501, i64 7)
  %v505 = mul i64 %v504, 6364136223846793005
  %v506 = xor i64 %v505, %v503
  %v507 = extractelement <8 x i8> %v481, i32 5
  %v508 = zext i8 %v507 to i64
  %v509 = call i64 @llvm.fshl.i64(i64 %v506, i64 %v506, i64 7)
  %v510 = mul i64 %v509, 6364136223846793005
  %v511 = xor i64 %v510, %v508
  %v512 = extractelement <8 x i8> %v481, i32 6
  %v513 = zext i8 %v512 to i64
  %v514 = call i64 @llvm.fshl.i64(i64 %v511, i64 %v511, i64 7)
  %v515 = mul i64 %v514, 6364136223846793005
  %v516 = xor i64 %v515, %v513
  %v517 = extractelement <8 x i8> %v481, i32 7
  %v518 = zext i8 %v517 to i64
  %v519 = call i64 @llvm.fshl.i64(i64 %v516, i64 %v516, i64 7)
  %v520 = mul i64 %v519, 6364136223846793005
  %v521 = xor i64 %v520, %v518
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v521)
  %v522 = call <16 x i16> @f1(i64 -9223372036854775808, i1 false, <2 x i32> <i32 2147483647, i32 -2147483648>, i64 1, i1 false, i64 -9223372036854775808)
  %v523 = extractelement <16 x i16> %v522, i32 0
  %v524 = zext i16 %v523 to i64
  %v525 = call i64 @llvm.fshl.i64(i64 %v521, i64 %v521, i64 7)
  %v526 = mul i64 %v525, 6364136223846793005
  %v527 = xor i64 %v526, %v524
  %v528 = extractelement <16 x i16> %v522, i32 1
  %v529 = zext i16 %v528 to i64
  %v530 = call i64 @llvm.fshl.i64(i64 %v527, i64 %v527, i64 7)
  %v531 = mul i64 %v530, 6364136223846793005
  %v532 = xor i64 %v531, %v529
  %v533 = extractelement <16 x i16> %v522, i32 2
  %v534 = zext i16 %v533 to i64
  %v535 = call i64 @llvm.fshl.i64(i64 %v532, i64 %v532, i64 7)
  %v536 = mul i64 %v535, 6364136223846793005
  %v537 = xor i64 %v536, %v534
  %v538 = extractelement <16 x i16> %v522, i32 3
  %v539 = zext i16 %v538 to i64
  %v540 = call i64 @llvm.fshl.i64(i64 %v537, i64 %v537, i64 7)
  %v541 = mul i64 %v540, 6364136223846793005
  %v542 = xor i64 %v541, %v539
  %v543 = extractelement <16 x i16> %v522, i32 4
  %v544 = zext i16 %v543 to i64
  %v545 = call i64 @llvm.fshl.i64(i64 %v542, i64 %v542, i64 7)
  %v546 = mul i64 %v545, 6364136223846793005
  %v547 = xor i64 %v546, %v544
  %v548 = extractelement <16 x i16> %v522, i32 5
  %v549 = zext i16 %v548 to i64
  %v550 = call i64 @llvm.fshl.i64(i64 %v547, i64 %v547, i64 7)
  %v551 = mul i64 %v550, 6364136223846793005
  %v552 = xor i64 %v551, %v549
  %v553 = extractelement <16 x i16> %v522, i32 6
  %v554 = zext i16 %v553 to i64
  %v555 = call i64 @llvm.fshl.i64(i64 %v552, i64 %v552, i64 7)
  %v556 = mul i64 %v555, 6364136223846793005
  %v557 = xor i64 %v556, %v554
  %v558 = extractelement <16 x i16> %v522, i32 7
  %v559 = zext i16 %v558 to i64
  %v560 = call i64 @llvm.fshl.i64(i64 %v557, i64 %v557, i64 7)
  %v561 = mul i64 %v560, 6364136223846793005
  %v562 = xor i64 %v561, %v559
  %v563 = extractelement <16 x i16> %v522, i32 8
  %v564 = zext i16 %v563 to i64
  %v565 = call i64 @llvm.fshl.i64(i64 %v562, i64 %v562, i64 7)
  %v566 = mul i64 %v565, 6364136223846793005
  %v567 = xor i64 %v566, %v564
  %v568 = extractelement <16 x i16> %v522, i32 9
  %v569 = zext i16 %v568 to i64
  %v570 = call i64 @llvm.fshl.i64(i64 %v567, i64 %v567, i64 7)
  %v571 = mul i64 %v570, 6364136223846793005
  %v572 = xor i64 %v571, %v569
  %v573 = extractelement <16 x i16> %v522, i32 10
  %v574 = zext i16 %v573 to i64
  %v575 = call i64 @llvm.fshl.i64(i64 %v572, i64 %v572, i64 7)
  %v576 = mul i64 %v575, 6364136223846793005
  %v577 = xor i64 %v576, %v574
  %v578 = extractelement <16 x i16> %v522, i32 11
  %v579 = zext i16 %v578 to i64
  %v580 = call i64 @llvm.fshl.i64(i64 %v577, i64 %v577, i64 7)
  %v581 = mul i64 %v580, 6364136223846793005
  %v582 = xor i64 %v581, %v579
  %v583 = extractelement <16 x i16> %v522, i32 12
  %v584 = zext i16 %v583 to i64
  %v585 = call i64 @llvm.fshl.i64(i64 %v582, i64 %v582, i64 7)
  %v586 = mul i64 %v585, 6364136223846793005
  %v587 = xor i64 %v586, %v584
  %v588 = extractelement <16 x i16> %v522, i32 13
  %v589 = zext i16 %v588 to i64
  %v590 = call i64 @llvm.fshl.i64(i64 %v587, i64 %v587, i64 7)
  %v591 = mul i64 %v590, 6364136223846793005
  %v592 = xor i64 %v591, %v589
  %v593 = extractelement <16 x i16> %v522, i32 14
  %v594 = zext i16 %v593 to i64
  %v595 = call i64 @llvm.fshl.i64(i64 %v592, i64 %v592, i64 7)
  %v596 = mul i64 %v595, 6364136223846793005
  %v597 = xor i64 %v596, %v594
  %v598 = extractelement <16 x i16> %v522, i32 15
  %v599 = zext i16 %v598 to i64
  %v600 = call i64 @llvm.fshl.i64(i64 %v597, i64 %v597, i64 7)
  %v601 = mul i64 %v600, 6364136223846793005
  %v602 = xor i64 %v601, %v599
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v602)
  %v603 = call <16 x i16> @f1(i64 -1, i1 false, <2 x i32> <i32 16384, i32 2>, i64 -8204252441339450126, i1 true, i64 9223372036854775807)
  %v604 = extractelement <16 x i16> %v603, i32 0
  %v605 = zext i16 %v604 to i64
  %v606 = call i64 @llvm.fshl.i64(i64 %v602, i64 %v602, i64 7)
  %v607 = mul i64 %v606, 6364136223846793005
  %v608 = xor i64 %v607, %v605
  %v609 = extractelement <16 x i16> %v603, i32 1
  %v610 = zext i16 %v609 to i64
  %v611 = call i64 @llvm.fshl.i64(i64 %v608, i64 %v608, i64 7)
  %v612 = mul i64 %v611, 6364136223846793005
  %v613 = xor i64 %v612, %v610
  %v614 = extractelement <16 x i16> %v603, i32 2
  %v615 = zext i16 %v614 to i64
  %v616 = call i64 @llvm.fshl.i64(i64 %v613, i64 %v613, i64 7)
  %v617 = mul i64 %v616, 6364136223846793005
  %v618 = xor i64 %v617, %v615
  %v619 = extractelement <16 x i16> %v603, i32 3
  %v620 = zext i16 %v619 to i64
  %v621 = call i64 @llvm.fshl.i64(i64 %v618, i64 %v618, i64 7)
  %v622 = mul i64 %v621, 6364136223846793005
  %v623 = xor i64 %v622, %v620
  %v624 = extractelement <16 x i16> %v603, i32 4
  %v625 = zext i16 %v624 to i64
  %v626 = call i64 @llvm.fshl.i64(i64 %v623, i64 %v623, i64 7)
  %v627 = mul i64 %v626, 6364136223846793005
  %v628 = xor i64 %v627, %v625
  %v629 = extractelement <16 x i16> %v603, i32 5
  %v630 = zext i16 %v629 to i64
  %v631 = call i64 @llvm.fshl.i64(i64 %v628, i64 %v628, i64 7)
  %v632 = mul i64 %v631, 6364136223846793005
  %v633 = xor i64 %v632, %v630
  %v634 = extractelement <16 x i16> %v603, i32 6
  %v635 = zext i16 %v634 to i64
  %v636 = call i64 @llvm.fshl.i64(i64 %v633, i64 %v633, i64 7)
  %v637 = mul i64 %v636, 6364136223846793005
  %v638 = xor i64 %v637, %v635
  %v639 = extractelement <16 x i16> %v603, i32 7
  %v640 = zext i16 %v639 to i64
  %v641 = call i64 @llvm.fshl.i64(i64 %v638, i64 %v638, i64 7)
  %v642 = mul i64 %v641, 6364136223846793005
  %v643 = xor i64 %v642, %v640
  %v644 = extractelement <16 x i16> %v603, i32 8
  %v645 = zext i16 %v644 to i64
  %v646 = call i64 @llvm.fshl.i64(i64 %v643, i64 %v643, i64 7)
  %v647 = mul i64 %v646, 6364136223846793005
  %v648 = xor i64 %v647, %v645
  %v649 = extractelement <16 x i16> %v603, i32 9
  %v650 = zext i16 %v649 to i64
  %v651 = call i64 @llvm.fshl.i64(i64 %v648, i64 %v648, i64 7)
  %v652 = mul i64 %v651, 6364136223846793005
  %v653 = xor i64 %v652, %v650
  %v654 = extractelement <16 x i16> %v603, i32 10
  %v655 = zext i16 %v654 to i64
  %v656 = call i64 @llvm.fshl.i64(i64 %v653, i64 %v653, i64 7)
  %v657 = mul i64 %v656, 6364136223846793005
  %v658 = xor i64 %v657, %v655
  %v659 = extractelement <16 x i16> %v603, i32 11
  %v660 = zext i16 %v659 to i64
  %v661 = call i64 @llvm.fshl.i64(i64 %v658, i64 %v658, i64 7)
  %v662 = mul i64 %v661, 6364136223846793005
  %v663 = xor i64 %v662, %v660
  %v664 = extractelement <16 x i16> %v603, i32 12
  %v665 = zext i16 %v664 to i64
  %v666 = call i64 @llvm.fshl.i64(i64 %v663, i64 %v663, i64 7)
  %v667 = mul i64 %v666, 6364136223846793005
  %v668 = xor i64 %v667, %v665
  %v669 = extractelement <16 x i16> %v603, i32 13
  %v670 = zext i16 %v669 to i64
  %v671 = call i64 @llvm.fshl.i64(i64 %v668, i64 %v668, i64 7)
  %v672 = mul i64 %v671, 6364136223846793005
  %v673 = xor i64 %v672, %v670
  %v674 = extractelement <16 x i16> %v603, i32 14
  %v675 = zext i16 %v674 to i64
  %v676 = call i64 @llvm.fshl.i64(i64 %v673, i64 %v673, i64 7)
  %v677 = mul i64 %v676, 6364136223846793005
  %v678 = xor i64 %v677, %v675
  %v679 = extractelement <16 x i16> %v603, i32 15
  %v680 = zext i16 %v679 to i64
  %v681 = call i64 @llvm.fshl.i64(i64 %v678, i64 %v678, i64 7)
  %v682 = mul i64 %v681, 6364136223846793005
  %v683 = xor i64 %v682, %v680
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v683)
  %v684 = call i32 @f2(i64 8797096101970971073, i64 68719476736, i64 9223372036854775807, i64 524288)
  %v685 = zext i32 %v684 to i64
  %v686 = call i64 @llvm.fshl.i64(i64 %v683, i64 %v683, i64 7)
  %v687 = mul i64 %v686, 6364136223846793005
  %v688 = xor i64 %v687, %v685
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v688)
  %v689 = call i32 @f2(i64 9223372036854775807, i64 9223372036854775807, i64 -9223372036854775808, i64 9223372036854775807)
  %v690 = zext i32 %v689 to i64
  %v691 = call i64 @llvm.fshl.i64(i64 %v688, i64 %v688, i64 7)
  %v692 = mul i64 %v691, 6364136223846793005
  %v693 = xor i64 %v692, %v690
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v693)
  %v694 = load i64, ptr @g0, align 8
  %v695 = call i64 @llvm.fshl.i64(i64 %v693, i64 %v693, i64 7)
  %v696 = mul i64 %v695, 6364136223846793005
  %v697 = xor i64 %v696, %v694
  %v698 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 1), align 8
  %v699 = call i64 @llvm.fshl.i64(i64 %v697, i64 %v697, i64 7)
  %v700 = mul i64 %v699, 6364136223846793005
  %v701 = xor i64 %v700, %v698
  %v702 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 2), align 8
  %v703 = call i64 @llvm.fshl.i64(i64 %v701, i64 %v701, i64 7)
  %v704 = mul i64 %v703, 6364136223846793005
  %v705 = xor i64 %v704, %v702
  %v706 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 3), align 8
  %v707 = call i64 @llvm.fshl.i64(i64 %v705, i64 %v705, i64 7)
  %v708 = mul i64 %v707, 6364136223846793005
  %v709 = xor i64 %v708, %v706
  %v710 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 4), align 8
  %v711 = call i64 @llvm.fshl.i64(i64 %v709, i64 %v709, i64 7)
  %v712 = mul i64 %v711, 6364136223846793005
  %v713 = xor i64 %v712, %v710
  %v714 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 5), align 8
  %v715 = call i64 @llvm.fshl.i64(i64 %v713, i64 %v713, i64 7)
  %v716 = mul i64 %v715, 6364136223846793005
  %v717 = xor i64 %v716, %v714
  %v718 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 6), align 8
  %v719 = call i64 @llvm.fshl.i64(i64 %v717, i64 %v717, i64 7)
  %v720 = mul i64 %v719, 6364136223846793005
  %v721 = xor i64 %v720, %v718
  %v722 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g0, i64 0, i64 7), align 8
  %v723 = call i64 @llvm.fshl.i64(i64 %v721, i64 %v721, i64 7)
  %v724 = mul i64 %v723, 6364136223846793005
  %v725 = xor i64 %v724, %v722
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v725)
  %v726 = load i64, ptr @g1, align 8
  %v727 = call i64 @llvm.fshl.i64(i64 %v725, i64 %v725, i64 7)
  %v728 = mul i64 %v727, 6364136223846793005
  %v729 = xor i64 %v728, %v726
  %v730 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g1, i64 0, i64 1), align 8
  %v731 = call i64 @llvm.fshl.i64(i64 %v729, i64 %v729, i64 7)
  %v732 = mul i64 %v731, 6364136223846793005
  %v733 = xor i64 %v732, %v730
  %v734 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g1, i64 0, i64 2), align 8
  %v735 = call i64 @llvm.fshl.i64(i64 %v733, i64 %v733, i64 7)
  %v736 = mul i64 %v735, 6364136223846793005
  %v737 = xor i64 %v736, %v734
  %v738 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g1, i64 0, i64 3), align 8
  %v739 = call i64 @llvm.fshl.i64(i64 %v737, i64 %v737, i64 7)
  %v740 = mul i64 %v739, 6364136223846793005
  %v741 = xor i64 %v740, %v738
  %v742 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g1, i64 0, i64 4), align 8
  %v743 = call i64 @llvm.fshl.i64(i64 %v741, i64 %v741, i64 7)
  %v744 = mul i64 %v743, 6364136223846793005
  %v745 = xor i64 %v744, %v742
  %v746 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g1, i64 0, i64 5), align 8
  %v747 = call i64 @llvm.fshl.i64(i64 %v745, i64 %v745, i64 7)
  %v748 = mul i64 %v747, 6364136223846793005
  %v749 = xor i64 %v748, %v746
  %v750 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g1, i64 0, i64 6), align 8
  %v751 = call i64 @llvm.fshl.i64(i64 %v749, i64 %v749, i64 7)
  %v752 = mul i64 %v751, 6364136223846793005
  %v753 = xor i64 %v752, %v750
  %v754 = load i64, ptr getelementptr inbounds ([8 x i64], ptr @g1, i64 0, i64 7), align 8
  %v755 = call i64 @llvm.fshl.i64(i64 %v753, i64 %v753, i64 7)
  %v756 = mul i64 %v755, 6364136223846793005
  %v757 = xor i64 %v756, %v754
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v757)
  %v758 = load i1, ptr @g2, align 1
  %v759 = sext i1 %v758 to i64
  %v760 = call i64 @llvm.fshl.i64(i64 %v757, i64 %v757, i64 7)
  %v761 = mul i64 %v760, 6364136223846793005
  %v762 = xor i64 %v761, %v759
  %v763 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 1), align 1
  %v764 = sext i1 %v763 to i64
  %v765 = call i64 @llvm.fshl.i64(i64 %v762, i64 %v762, i64 7)
  %v766 = mul i64 %v765, 6364136223846793005
  %v767 = xor i64 %v766, %v764
  %v768 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 2), align 1
  %v769 = sext i1 %v768 to i64
  %v770 = call i64 @llvm.fshl.i64(i64 %v767, i64 %v767, i64 7)
  %v771 = mul i64 %v770, 6364136223846793005
  %v772 = xor i64 %v771, %v769
  %v773 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 3), align 1
  %v774 = sext i1 %v773 to i64
  %v775 = call i64 @llvm.fshl.i64(i64 %v772, i64 %v772, i64 7)
  %v776 = mul i64 %v775, 6364136223846793005
  %v777 = xor i64 %v776, %v774
  %v778 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 4), align 1
  %v779 = sext i1 %v778 to i64
  %v780 = call i64 @llvm.fshl.i64(i64 %v777, i64 %v777, i64 7)
  %v781 = mul i64 %v780, 6364136223846793005
  %v782 = xor i64 %v781, %v779
  %v783 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 5), align 1
  %v784 = sext i1 %v783 to i64
  %v785 = call i64 @llvm.fshl.i64(i64 %v782, i64 %v782, i64 7)
  %v786 = mul i64 %v785, 6364136223846793005
  %v787 = xor i64 %v786, %v784
  %v788 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 6), align 1
  %v789 = sext i1 %v788 to i64
  %v790 = call i64 @llvm.fshl.i64(i64 %v787, i64 %v787, i64 7)
  %v791 = mul i64 %v790, 6364136223846793005
  %v792 = xor i64 %v791, %v789
  %v793 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 7), align 1
  %v794 = sext i1 %v793 to i64
  %v795 = call i64 @llvm.fshl.i64(i64 %v792, i64 %v792, i64 7)
  %v796 = mul i64 %v795, 6364136223846793005
  %v797 = xor i64 %v796, %v794
  %v798 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 8), align 1
  %v799 = sext i1 %v798 to i64
  %v800 = call i64 @llvm.fshl.i64(i64 %v797, i64 %v797, i64 7)
  %v801 = mul i64 %v800, 6364136223846793005
  %v802 = xor i64 %v801, %v799
  %v803 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 9), align 1
  %v804 = sext i1 %v803 to i64
  %v805 = call i64 @llvm.fshl.i64(i64 %v802, i64 %v802, i64 7)
  %v806 = mul i64 %v805, 6364136223846793005
  %v807 = xor i64 %v806, %v804
  %v808 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 10), align 1
  %v809 = sext i1 %v808 to i64
  %v810 = call i64 @llvm.fshl.i64(i64 %v807, i64 %v807, i64 7)
  %v811 = mul i64 %v810, 6364136223846793005
  %v812 = xor i64 %v811, %v809
  %v813 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 11), align 1
  %v814 = sext i1 %v813 to i64
  %v815 = call i64 @llvm.fshl.i64(i64 %v812, i64 %v812, i64 7)
  %v816 = mul i64 %v815, 6364136223846793005
  %v817 = xor i64 %v816, %v814
  %v818 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 12), align 1
  %v819 = sext i1 %v818 to i64
  %v820 = call i64 @llvm.fshl.i64(i64 %v817, i64 %v817, i64 7)
  %v821 = mul i64 %v820, 6364136223846793005
  %v822 = xor i64 %v821, %v819
  %v823 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 13), align 1
  %v824 = sext i1 %v823 to i64
  %v825 = call i64 @llvm.fshl.i64(i64 %v822, i64 %v822, i64 7)
  %v826 = mul i64 %v825, 6364136223846793005
  %v827 = xor i64 %v826, %v824
  %v828 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 14), align 1
  %v829 = sext i1 %v828 to i64
  %v830 = call i64 @llvm.fshl.i64(i64 %v827, i64 %v827, i64 7)
  %v831 = mul i64 %v830, 6364136223846793005
  %v832 = xor i64 %v831, %v829
  %v833 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 15), align 1
  %v834 = sext i1 %v833 to i64
  %v835 = call i64 @llvm.fshl.i64(i64 %v832, i64 %v832, i64 7)
  %v836 = mul i64 %v835, 6364136223846793005
  %v837 = xor i64 %v836, %v834
  %v838 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 16), align 1
  %v839 = sext i1 %v838 to i64
  %v840 = call i64 @llvm.fshl.i64(i64 %v837, i64 %v837, i64 7)
  %v841 = mul i64 %v840, 6364136223846793005
  %v842 = xor i64 %v841, %v839
  %v843 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 17), align 1
  %v844 = sext i1 %v843 to i64
  %v845 = call i64 @llvm.fshl.i64(i64 %v842, i64 %v842, i64 7)
  %v846 = mul i64 %v845, 6364136223846793005
  %v847 = xor i64 %v846, %v844
  %v848 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 18), align 1
  %v849 = sext i1 %v848 to i64
  %v850 = call i64 @llvm.fshl.i64(i64 %v847, i64 %v847, i64 7)
  %v851 = mul i64 %v850, 6364136223846793005
  %v852 = xor i64 %v851, %v849
  %v853 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 19), align 1
  %v854 = sext i1 %v853 to i64
  %v855 = call i64 @llvm.fshl.i64(i64 %v852, i64 %v852, i64 7)
  %v856 = mul i64 %v855, 6364136223846793005
  %v857 = xor i64 %v856, %v854
  %v858 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 20), align 1
  %v859 = sext i1 %v858 to i64
  %v860 = call i64 @llvm.fshl.i64(i64 %v857, i64 %v857, i64 7)
  %v861 = mul i64 %v860, 6364136223846793005
  %v862 = xor i64 %v861, %v859
  %v863 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 21), align 1
  %v864 = sext i1 %v863 to i64
  %v865 = call i64 @llvm.fshl.i64(i64 %v862, i64 %v862, i64 7)
  %v866 = mul i64 %v865, 6364136223846793005
  %v867 = xor i64 %v866, %v864
  %v868 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 22), align 1
  %v869 = sext i1 %v868 to i64
  %v870 = call i64 @llvm.fshl.i64(i64 %v867, i64 %v867, i64 7)
  %v871 = mul i64 %v870, 6364136223846793005
  %v872 = xor i64 %v871, %v869
  %v873 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 23), align 1
  %v874 = sext i1 %v873 to i64
  %v875 = call i64 @llvm.fshl.i64(i64 %v872, i64 %v872, i64 7)
  %v876 = mul i64 %v875, 6364136223846793005
  %v877 = xor i64 %v876, %v874
  %v878 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 24), align 1
  %v879 = sext i1 %v878 to i64
  %v880 = call i64 @llvm.fshl.i64(i64 %v877, i64 %v877, i64 7)
  %v881 = mul i64 %v880, 6364136223846793005
  %v882 = xor i64 %v881, %v879
  %v883 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 25), align 1
  %v884 = sext i1 %v883 to i64
  %v885 = call i64 @llvm.fshl.i64(i64 %v882, i64 %v882, i64 7)
  %v886 = mul i64 %v885, 6364136223846793005
  %v887 = xor i64 %v886, %v884
  %v888 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 26), align 1
  %v889 = sext i1 %v888 to i64
  %v890 = call i64 @llvm.fshl.i64(i64 %v887, i64 %v887, i64 7)
  %v891 = mul i64 %v890, 6364136223846793005
  %v892 = xor i64 %v891, %v889
  %v893 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 27), align 1
  %v894 = sext i1 %v893 to i64
  %v895 = call i64 @llvm.fshl.i64(i64 %v892, i64 %v892, i64 7)
  %v896 = mul i64 %v895, 6364136223846793005
  %v897 = xor i64 %v896, %v894
  %v898 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 28), align 1
  %v899 = sext i1 %v898 to i64
  %v900 = call i64 @llvm.fshl.i64(i64 %v897, i64 %v897, i64 7)
  %v901 = mul i64 %v900, 6364136223846793005
  %v902 = xor i64 %v901, %v899
  %v903 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 29), align 1
  %v904 = sext i1 %v903 to i64
  %v905 = call i64 @llvm.fshl.i64(i64 %v902, i64 %v902, i64 7)
  %v906 = mul i64 %v905, 6364136223846793005
  %v907 = xor i64 %v906, %v904
  %v908 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 30), align 1
  %v909 = sext i1 %v908 to i64
  %v910 = call i64 @llvm.fshl.i64(i64 %v907, i64 %v907, i64 7)
  %v911 = mul i64 %v910, 6364136223846793005
  %v912 = xor i64 %v911, %v909
  %v913 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 31), align 1
  %v914 = sext i1 %v913 to i64
  %v915 = call i64 @llvm.fshl.i64(i64 %v912, i64 %v912, i64 7)
  %v916 = mul i64 %v915, 6364136223846793005
  %v917 = xor i64 %v916, %v914
  %v918 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 32), align 1
  %v919 = sext i1 %v918 to i64
  %v920 = call i64 @llvm.fshl.i64(i64 %v917, i64 %v917, i64 7)
  %v921 = mul i64 %v920, 6364136223846793005
  %v922 = xor i64 %v921, %v919
  %v923 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 33), align 1
  %v924 = sext i1 %v923 to i64
  %v925 = call i64 @llvm.fshl.i64(i64 %v922, i64 %v922, i64 7)
  %v926 = mul i64 %v925, 6364136223846793005
  %v927 = xor i64 %v926, %v924
  %v928 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 34), align 1
  %v929 = sext i1 %v928 to i64
  %v930 = call i64 @llvm.fshl.i64(i64 %v927, i64 %v927, i64 7)
  %v931 = mul i64 %v930, 6364136223846793005
  %v932 = xor i64 %v931, %v929
  %v933 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 35), align 1
  %v934 = sext i1 %v933 to i64
  %v935 = call i64 @llvm.fshl.i64(i64 %v932, i64 %v932, i64 7)
  %v936 = mul i64 %v935, 6364136223846793005
  %v937 = xor i64 %v936, %v934
  %v938 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 36), align 1
  %v939 = sext i1 %v938 to i64
  %v940 = call i64 @llvm.fshl.i64(i64 %v937, i64 %v937, i64 7)
  %v941 = mul i64 %v940, 6364136223846793005
  %v942 = xor i64 %v941, %v939
  %v943 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 37), align 1
  %v944 = sext i1 %v943 to i64
  %v945 = call i64 @llvm.fshl.i64(i64 %v942, i64 %v942, i64 7)
  %v946 = mul i64 %v945, 6364136223846793005
  %v947 = xor i64 %v946, %v944
  %v948 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 38), align 1
  %v949 = sext i1 %v948 to i64
  %v950 = call i64 @llvm.fshl.i64(i64 %v947, i64 %v947, i64 7)
  %v951 = mul i64 %v950, 6364136223846793005
  %v952 = xor i64 %v951, %v949
  %v953 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 39), align 1
  %v954 = sext i1 %v953 to i64
  %v955 = call i64 @llvm.fshl.i64(i64 %v952, i64 %v952, i64 7)
  %v956 = mul i64 %v955, 6364136223846793005
  %v957 = xor i64 %v956, %v954
  %v958 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 40), align 1
  %v959 = sext i1 %v958 to i64
  %v960 = call i64 @llvm.fshl.i64(i64 %v957, i64 %v957, i64 7)
  %v961 = mul i64 %v960, 6364136223846793005
  %v962 = xor i64 %v961, %v959
  %v963 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 41), align 1
  %v964 = sext i1 %v963 to i64
  %v965 = call i64 @llvm.fshl.i64(i64 %v962, i64 %v962, i64 7)
  %v966 = mul i64 %v965, 6364136223846793005
  %v967 = xor i64 %v966, %v964
  %v968 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 42), align 1
  %v969 = sext i1 %v968 to i64
  %v970 = call i64 @llvm.fshl.i64(i64 %v967, i64 %v967, i64 7)
  %v971 = mul i64 %v970, 6364136223846793005
  %v972 = xor i64 %v971, %v969
  %v973 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 43), align 1
  %v974 = sext i1 %v973 to i64
  %v975 = call i64 @llvm.fshl.i64(i64 %v972, i64 %v972, i64 7)
  %v976 = mul i64 %v975, 6364136223846793005
  %v977 = xor i64 %v976, %v974
  %v978 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 44), align 1
  %v979 = sext i1 %v978 to i64
  %v980 = call i64 @llvm.fshl.i64(i64 %v977, i64 %v977, i64 7)
  %v981 = mul i64 %v980, 6364136223846793005
  %v982 = xor i64 %v981, %v979
  %v983 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 45), align 1
  %v984 = sext i1 %v983 to i64
  %v985 = call i64 @llvm.fshl.i64(i64 %v982, i64 %v982, i64 7)
  %v986 = mul i64 %v985, 6364136223846793005
  %v987 = xor i64 %v986, %v984
  %v988 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 46), align 1
  %v989 = sext i1 %v988 to i64
  %v990 = call i64 @llvm.fshl.i64(i64 %v987, i64 %v987, i64 7)
  %v991 = mul i64 %v990, 6364136223846793005
  %v992 = xor i64 %v991, %v989
  %v993 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 47), align 1
  %v994 = sext i1 %v993 to i64
  %v995 = call i64 @llvm.fshl.i64(i64 %v992, i64 %v992, i64 7)
  %v996 = mul i64 %v995, 6364136223846793005
  %v997 = xor i64 %v996, %v994
  %v998 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 48), align 1
  %v999 = sext i1 %v998 to i64
  %v1000 = call i64 @llvm.fshl.i64(i64 %v997, i64 %v997, i64 7)
  %v1001 = mul i64 %v1000, 6364136223846793005
  %v1002 = xor i64 %v1001, %v999
  %v1003 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 49), align 1
  %v1004 = sext i1 %v1003 to i64
  %v1005 = call i64 @llvm.fshl.i64(i64 %v1002, i64 %v1002, i64 7)
  %v1006 = mul i64 %v1005, 6364136223846793005
  %v1007 = xor i64 %v1006, %v1004
  %v1008 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 50), align 1
  %v1009 = sext i1 %v1008 to i64
  %v1010 = call i64 @llvm.fshl.i64(i64 %v1007, i64 %v1007, i64 7)
  %v1011 = mul i64 %v1010, 6364136223846793005
  %v1012 = xor i64 %v1011, %v1009
  %v1013 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 51), align 1
  %v1014 = sext i1 %v1013 to i64
  %v1015 = call i64 @llvm.fshl.i64(i64 %v1012, i64 %v1012, i64 7)
  %v1016 = mul i64 %v1015, 6364136223846793005
  %v1017 = xor i64 %v1016, %v1014
  %v1018 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 52), align 1
  %v1019 = sext i1 %v1018 to i64
  %v1020 = call i64 @llvm.fshl.i64(i64 %v1017, i64 %v1017, i64 7)
  %v1021 = mul i64 %v1020, 6364136223846793005
  %v1022 = xor i64 %v1021, %v1019
  %v1023 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 53), align 1
  %v1024 = sext i1 %v1023 to i64
  %v1025 = call i64 @llvm.fshl.i64(i64 %v1022, i64 %v1022, i64 7)
  %v1026 = mul i64 %v1025, 6364136223846793005
  %v1027 = xor i64 %v1026, %v1024
  %v1028 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 54), align 1
  %v1029 = sext i1 %v1028 to i64
  %v1030 = call i64 @llvm.fshl.i64(i64 %v1027, i64 %v1027, i64 7)
  %v1031 = mul i64 %v1030, 6364136223846793005
  %v1032 = xor i64 %v1031, %v1029
  %v1033 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 55), align 1
  %v1034 = sext i1 %v1033 to i64
  %v1035 = call i64 @llvm.fshl.i64(i64 %v1032, i64 %v1032, i64 7)
  %v1036 = mul i64 %v1035, 6364136223846793005
  %v1037 = xor i64 %v1036, %v1034
  %v1038 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 56), align 1
  %v1039 = sext i1 %v1038 to i64
  %v1040 = call i64 @llvm.fshl.i64(i64 %v1037, i64 %v1037, i64 7)
  %v1041 = mul i64 %v1040, 6364136223846793005
  %v1042 = xor i64 %v1041, %v1039
  %v1043 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 57), align 1
  %v1044 = sext i1 %v1043 to i64
  %v1045 = call i64 @llvm.fshl.i64(i64 %v1042, i64 %v1042, i64 7)
  %v1046 = mul i64 %v1045, 6364136223846793005
  %v1047 = xor i64 %v1046, %v1044
  %v1048 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 58), align 1
  %v1049 = sext i1 %v1048 to i64
  %v1050 = call i64 @llvm.fshl.i64(i64 %v1047, i64 %v1047, i64 7)
  %v1051 = mul i64 %v1050, 6364136223846793005
  %v1052 = xor i64 %v1051, %v1049
  %v1053 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 59), align 1
  %v1054 = sext i1 %v1053 to i64
  %v1055 = call i64 @llvm.fshl.i64(i64 %v1052, i64 %v1052, i64 7)
  %v1056 = mul i64 %v1055, 6364136223846793005
  %v1057 = xor i64 %v1056, %v1054
  %v1058 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 60), align 1
  %v1059 = sext i1 %v1058 to i64
  %v1060 = call i64 @llvm.fshl.i64(i64 %v1057, i64 %v1057, i64 7)
  %v1061 = mul i64 %v1060, 6364136223846793005
  %v1062 = xor i64 %v1061, %v1059
  %v1063 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 61), align 1
  %v1064 = sext i1 %v1063 to i64
  %v1065 = call i64 @llvm.fshl.i64(i64 %v1062, i64 %v1062, i64 7)
  %v1066 = mul i64 %v1065, 6364136223846793005
  %v1067 = xor i64 %v1066, %v1064
  %v1068 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 62), align 1
  %v1069 = sext i1 %v1068 to i64
  %v1070 = call i64 @llvm.fshl.i64(i64 %v1067, i64 %v1067, i64 7)
  %v1071 = mul i64 %v1070, 6364136223846793005
  %v1072 = xor i64 %v1071, %v1069
  %v1073 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g2, i64 0, i64 63), align 1
  %v1074 = sext i1 %v1073 to i64
  %v1075 = call i64 @llvm.fshl.i64(i64 %v1072, i64 %v1072, i64 7)
  %v1076 = mul i64 %v1075, 6364136223846793005
  %v1077 = xor i64 %v1076, %v1074
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1077)
  %v1078 = load i32, ptr @g3, align 4
  %v1079 = zext i32 %v1078 to i64
  %v1080 = call i64 @llvm.fshl.i64(i64 %v1077, i64 %v1077, i64 7)
  %v1081 = mul i64 %v1080, 6364136223846793005
  %v1082 = xor i64 %v1081, %v1079
  %v1083 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 1), align 4
  %v1084 = zext i32 %v1083 to i64
  %v1085 = call i64 @llvm.fshl.i64(i64 %v1082, i64 %v1082, i64 7)
  %v1086 = mul i64 %v1085, 6364136223846793005
  %v1087 = xor i64 %v1086, %v1084
  %v1088 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 2), align 4
  %v1089 = zext i32 %v1088 to i64
  %v1090 = call i64 @llvm.fshl.i64(i64 %v1087, i64 %v1087, i64 7)
  %v1091 = mul i64 %v1090, 6364136223846793005
  %v1092 = xor i64 %v1091, %v1089
  %v1093 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 3), align 4
  %v1094 = zext i32 %v1093 to i64
  %v1095 = call i64 @llvm.fshl.i64(i64 %v1092, i64 %v1092, i64 7)
  %v1096 = mul i64 %v1095, 6364136223846793005
  %v1097 = xor i64 %v1096, %v1094
  %v1098 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 4), align 4
  %v1099 = zext i32 %v1098 to i64
  %v1100 = call i64 @llvm.fshl.i64(i64 %v1097, i64 %v1097, i64 7)
  %v1101 = mul i64 %v1100, 6364136223846793005
  %v1102 = xor i64 %v1101, %v1099
  %v1103 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 5), align 4
  %v1104 = zext i32 %v1103 to i64
  %v1105 = call i64 @llvm.fshl.i64(i64 %v1102, i64 %v1102, i64 7)
  %v1106 = mul i64 %v1105, 6364136223846793005
  %v1107 = xor i64 %v1106, %v1104
  %v1108 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 6), align 4
  %v1109 = zext i32 %v1108 to i64
  %v1110 = call i64 @llvm.fshl.i64(i64 %v1107, i64 %v1107, i64 7)
  %v1111 = mul i64 %v1110, 6364136223846793005
  %v1112 = xor i64 %v1111, %v1109
  %v1113 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 7), align 4
  %v1114 = zext i32 %v1113 to i64
  %v1115 = call i64 @llvm.fshl.i64(i64 %v1112, i64 %v1112, i64 7)
  %v1116 = mul i64 %v1115, 6364136223846793005
  %v1117 = xor i64 %v1116, %v1114
  %v1118 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 8), align 4
  %v1119 = zext i32 %v1118 to i64
  %v1120 = call i64 @llvm.fshl.i64(i64 %v1117, i64 %v1117, i64 7)
  %v1121 = mul i64 %v1120, 6364136223846793005
  %v1122 = xor i64 %v1121, %v1119
  %v1123 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 9), align 4
  %v1124 = zext i32 %v1123 to i64
  %v1125 = call i64 @llvm.fshl.i64(i64 %v1122, i64 %v1122, i64 7)
  %v1126 = mul i64 %v1125, 6364136223846793005
  %v1127 = xor i64 %v1126, %v1124
  %v1128 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 10), align 4
  %v1129 = zext i32 %v1128 to i64
  %v1130 = call i64 @llvm.fshl.i64(i64 %v1127, i64 %v1127, i64 7)
  %v1131 = mul i64 %v1130, 6364136223846793005
  %v1132 = xor i64 %v1131, %v1129
  %v1133 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 11), align 4
  %v1134 = zext i32 %v1133 to i64
  %v1135 = call i64 @llvm.fshl.i64(i64 %v1132, i64 %v1132, i64 7)
  %v1136 = mul i64 %v1135, 6364136223846793005
  %v1137 = xor i64 %v1136, %v1134
  %v1138 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 12), align 4
  %v1139 = zext i32 %v1138 to i64
  %v1140 = call i64 @llvm.fshl.i64(i64 %v1137, i64 %v1137, i64 7)
  %v1141 = mul i64 %v1140, 6364136223846793005
  %v1142 = xor i64 %v1141, %v1139
  %v1143 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 13), align 4
  %v1144 = zext i32 %v1143 to i64
  %v1145 = call i64 @llvm.fshl.i64(i64 %v1142, i64 %v1142, i64 7)
  %v1146 = mul i64 %v1145, 6364136223846793005
  %v1147 = xor i64 %v1146, %v1144
  %v1148 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 14), align 4
  %v1149 = zext i32 %v1148 to i64
  %v1150 = call i64 @llvm.fshl.i64(i64 %v1147, i64 %v1147, i64 7)
  %v1151 = mul i64 %v1150, 6364136223846793005
  %v1152 = xor i64 %v1151, %v1149
  %v1153 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g3, i64 0, i64 15), align 4
  %v1154 = zext i32 %v1153 to i64
  %v1155 = call i64 @llvm.fshl.i64(i64 %v1152, i64 %v1152, i64 7)
  %v1156 = mul i64 %v1155, 6364136223846793005
  %v1157 = xor i64 %v1156, %v1154
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1157)
  %v1158 = load i128, ptr @g4, align 16
  %v1159 = lshr i128 %v1158, 64
  %v1160 = trunc i128 %v1159 to i64
  %v1161 = trunc i128 %v1158 to i64
  %v1162 = xor i64 %v1160, %v1161
  %v1163 = call i64 @llvm.fshl.i64(i64 %v1157, i64 %v1157, i64 7)
  %v1164 = mul i64 %v1163, 6364136223846793005
  %v1165 = xor i64 %v1164, %v1162
  %v1166 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g4, i64 0, i64 1), align 16
  %v1167 = lshr i128 %v1166, 64
  %v1168 = trunc i128 %v1167 to i64
  %v1169 = trunc i128 %v1166 to i64
  %v1170 = xor i64 %v1168, %v1169
  %v1171 = call i64 @llvm.fshl.i64(i64 %v1165, i64 %v1165, i64 7)
  %v1172 = mul i64 %v1171, 6364136223846793005
  %v1173 = xor i64 %v1172, %v1170
  %v1174 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g4, i64 0, i64 2), align 16
  %v1175 = lshr i128 %v1174, 64
  %v1176 = trunc i128 %v1175 to i64
  %v1177 = trunc i128 %v1174 to i64
  %v1178 = xor i64 %v1176, %v1177
  %v1179 = call i64 @llvm.fshl.i64(i64 %v1173, i64 %v1173, i64 7)
  %v1180 = mul i64 %v1179, 6364136223846793005
  %v1181 = xor i64 %v1180, %v1178
  %v1182 = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g4, i64 0, i64 3), align 16
  %v1183 = lshr i128 %v1182, 64
  %v1184 = trunc i128 %v1183 to i64
  %v1185 = trunc i128 %v1182 to i64
  %v1186 = xor i64 %v1184, %v1185
  %v1187 = call i64 @llvm.fshl.i64(i64 %v1181, i64 %v1181, i64 7)
  %v1188 = mul i64 %v1187, 6364136223846793005
  %v1189 = xor i64 %v1188, %v1186
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1189)
  %v1190 = load i1, ptr @g5, align 1
  %v1191 = sext i1 %v1190 to i64
  %v1192 = call i64 @llvm.fshl.i64(i64 %v1189, i64 %v1189, i64 7)
  %v1193 = mul i64 %v1192, 6364136223846793005
  %v1194 = xor i64 %v1193, %v1191
  %v1195 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 1), align 1
  %v1196 = sext i1 %v1195 to i64
  %v1197 = call i64 @llvm.fshl.i64(i64 %v1194, i64 %v1194, i64 7)
  %v1198 = mul i64 %v1197, 6364136223846793005
  %v1199 = xor i64 %v1198, %v1196
  %v1200 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 2), align 1
  %v1201 = sext i1 %v1200 to i64
  %v1202 = call i64 @llvm.fshl.i64(i64 %v1199, i64 %v1199, i64 7)
  %v1203 = mul i64 %v1202, 6364136223846793005
  %v1204 = xor i64 %v1203, %v1201
  %v1205 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 3), align 1
  %v1206 = sext i1 %v1205 to i64
  %v1207 = call i64 @llvm.fshl.i64(i64 %v1204, i64 %v1204, i64 7)
  %v1208 = mul i64 %v1207, 6364136223846793005
  %v1209 = xor i64 %v1208, %v1206
  %v1210 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 4), align 1
  %v1211 = sext i1 %v1210 to i64
  %v1212 = call i64 @llvm.fshl.i64(i64 %v1209, i64 %v1209, i64 7)
  %v1213 = mul i64 %v1212, 6364136223846793005
  %v1214 = xor i64 %v1213, %v1211
  %v1215 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 5), align 1
  %v1216 = sext i1 %v1215 to i64
  %v1217 = call i64 @llvm.fshl.i64(i64 %v1214, i64 %v1214, i64 7)
  %v1218 = mul i64 %v1217, 6364136223846793005
  %v1219 = xor i64 %v1218, %v1216
  %v1220 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 6), align 1
  %v1221 = sext i1 %v1220 to i64
  %v1222 = call i64 @llvm.fshl.i64(i64 %v1219, i64 %v1219, i64 7)
  %v1223 = mul i64 %v1222, 6364136223846793005
  %v1224 = xor i64 %v1223, %v1221
  %v1225 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 7), align 1
  %v1226 = sext i1 %v1225 to i64
  %v1227 = call i64 @llvm.fshl.i64(i64 %v1224, i64 %v1224, i64 7)
  %v1228 = mul i64 %v1227, 6364136223846793005
  %v1229 = xor i64 %v1228, %v1226
  %v1230 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 8), align 1
  %v1231 = sext i1 %v1230 to i64
  %v1232 = call i64 @llvm.fshl.i64(i64 %v1229, i64 %v1229, i64 7)
  %v1233 = mul i64 %v1232, 6364136223846793005
  %v1234 = xor i64 %v1233, %v1231
  %v1235 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 9), align 1
  %v1236 = sext i1 %v1235 to i64
  %v1237 = call i64 @llvm.fshl.i64(i64 %v1234, i64 %v1234, i64 7)
  %v1238 = mul i64 %v1237, 6364136223846793005
  %v1239 = xor i64 %v1238, %v1236
  %v1240 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 10), align 1
  %v1241 = sext i1 %v1240 to i64
  %v1242 = call i64 @llvm.fshl.i64(i64 %v1239, i64 %v1239, i64 7)
  %v1243 = mul i64 %v1242, 6364136223846793005
  %v1244 = xor i64 %v1243, %v1241
  %v1245 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 11), align 1
  %v1246 = sext i1 %v1245 to i64
  %v1247 = call i64 @llvm.fshl.i64(i64 %v1244, i64 %v1244, i64 7)
  %v1248 = mul i64 %v1247, 6364136223846793005
  %v1249 = xor i64 %v1248, %v1246
  %v1250 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 12), align 1
  %v1251 = sext i1 %v1250 to i64
  %v1252 = call i64 @llvm.fshl.i64(i64 %v1249, i64 %v1249, i64 7)
  %v1253 = mul i64 %v1252, 6364136223846793005
  %v1254 = xor i64 %v1253, %v1251
  %v1255 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 13), align 1
  %v1256 = sext i1 %v1255 to i64
  %v1257 = call i64 @llvm.fshl.i64(i64 %v1254, i64 %v1254, i64 7)
  %v1258 = mul i64 %v1257, 6364136223846793005
  %v1259 = xor i64 %v1258, %v1256
  %v1260 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 14), align 1
  %v1261 = sext i1 %v1260 to i64
  %v1262 = call i64 @llvm.fshl.i64(i64 %v1259, i64 %v1259, i64 7)
  %v1263 = mul i64 %v1262, 6364136223846793005
  %v1264 = xor i64 %v1263, %v1261
  %v1265 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 15), align 1
  %v1266 = sext i1 %v1265 to i64
  %v1267 = call i64 @llvm.fshl.i64(i64 %v1264, i64 %v1264, i64 7)
  %v1268 = mul i64 %v1267, 6364136223846793005
  %v1269 = xor i64 %v1268, %v1266
  %v1270 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 16), align 1
  %v1271 = sext i1 %v1270 to i64
  %v1272 = call i64 @llvm.fshl.i64(i64 %v1269, i64 %v1269, i64 7)
  %v1273 = mul i64 %v1272, 6364136223846793005
  %v1274 = xor i64 %v1273, %v1271
  %v1275 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 17), align 1
  %v1276 = sext i1 %v1275 to i64
  %v1277 = call i64 @llvm.fshl.i64(i64 %v1274, i64 %v1274, i64 7)
  %v1278 = mul i64 %v1277, 6364136223846793005
  %v1279 = xor i64 %v1278, %v1276
  %v1280 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 18), align 1
  %v1281 = sext i1 %v1280 to i64
  %v1282 = call i64 @llvm.fshl.i64(i64 %v1279, i64 %v1279, i64 7)
  %v1283 = mul i64 %v1282, 6364136223846793005
  %v1284 = xor i64 %v1283, %v1281
  %v1285 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 19), align 1
  %v1286 = sext i1 %v1285 to i64
  %v1287 = call i64 @llvm.fshl.i64(i64 %v1284, i64 %v1284, i64 7)
  %v1288 = mul i64 %v1287, 6364136223846793005
  %v1289 = xor i64 %v1288, %v1286
  %v1290 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 20), align 1
  %v1291 = sext i1 %v1290 to i64
  %v1292 = call i64 @llvm.fshl.i64(i64 %v1289, i64 %v1289, i64 7)
  %v1293 = mul i64 %v1292, 6364136223846793005
  %v1294 = xor i64 %v1293, %v1291
  %v1295 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 21), align 1
  %v1296 = sext i1 %v1295 to i64
  %v1297 = call i64 @llvm.fshl.i64(i64 %v1294, i64 %v1294, i64 7)
  %v1298 = mul i64 %v1297, 6364136223846793005
  %v1299 = xor i64 %v1298, %v1296
  %v1300 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 22), align 1
  %v1301 = sext i1 %v1300 to i64
  %v1302 = call i64 @llvm.fshl.i64(i64 %v1299, i64 %v1299, i64 7)
  %v1303 = mul i64 %v1302, 6364136223846793005
  %v1304 = xor i64 %v1303, %v1301
  %v1305 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 23), align 1
  %v1306 = sext i1 %v1305 to i64
  %v1307 = call i64 @llvm.fshl.i64(i64 %v1304, i64 %v1304, i64 7)
  %v1308 = mul i64 %v1307, 6364136223846793005
  %v1309 = xor i64 %v1308, %v1306
  %v1310 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 24), align 1
  %v1311 = sext i1 %v1310 to i64
  %v1312 = call i64 @llvm.fshl.i64(i64 %v1309, i64 %v1309, i64 7)
  %v1313 = mul i64 %v1312, 6364136223846793005
  %v1314 = xor i64 %v1313, %v1311
  %v1315 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 25), align 1
  %v1316 = sext i1 %v1315 to i64
  %v1317 = call i64 @llvm.fshl.i64(i64 %v1314, i64 %v1314, i64 7)
  %v1318 = mul i64 %v1317, 6364136223846793005
  %v1319 = xor i64 %v1318, %v1316
  %v1320 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 26), align 1
  %v1321 = sext i1 %v1320 to i64
  %v1322 = call i64 @llvm.fshl.i64(i64 %v1319, i64 %v1319, i64 7)
  %v1323 = mul i64 %v1322, 6364136223846793005
  %v1324 = xor i64 %v1323, %v1321
  %v1325 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 27), align 1
  %v1326 = sext i1 %v1325 to i64
  %v1327 = call i64 @llvm.fshl.i64(i64 %v1324, i64 %v1324, i64 7)
  %v1328 = mul i64 %v1327, 6364136223846793005
  %v1329 = xor i64 %v1328, %v1326
  %v1330 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 28), align 1
  %v1331 = sext i1 %v1330 to i64
  %v1332 = call i64 @llvm.fshl.i64(i64 %v1329, i64 %v1329, i64 7)
  %v1333 = mul i64 %v1332, 6364136223846793005
  %v1334 = xor i64 %v1333, %v1331
  %v1335 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 29), align 1
  %v1336 = sext i1 %v1335 to i64
  %v1337 = call i64 @llvm.fshl.i64(i64 %v1334, i64 %v1334, i64 7)
  %v1338 = mul i64 %v1337, 6364136223846793005
  %v1339 = xor i64 %v1338, %v1336
  %v1340 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 30), align 1
  %v1341 = sext i1 %v1340 to i64
  %v1342 = call i64 @llvm.fshl.i64(i64 %v1339, i64 %v1339, i64 7)
  %v1343 = mul i64 %v1342, 6364136223846793005
  %v1344 = xor i64 %v1343, %v1341
  %v1345 = load i1, ptr getelementptr inbounds ([32 x i1], ptr @g5, i64 0, i64 31), align 1
  %v1346 = sext i1 %v1345 to i64
  %v1347 = call i64 @llvm.fshl.i64(i64 %v1344, i64 %v1344, i64 7)
  %v1348 = mul i64 %v1347, 6364136223846793005
  %v1349 = xor i64 %v1348, %v1346
  %11 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1349)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <32 x i8> @llvm.ctpop.v32i8(<32 x i8>) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i32> @llvm.cttz.v4i32(<4 x i32>, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i32> @llvm.ssub.sat.v4i32(<4 x i32>, <4 x i32>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i64> @llvm.smax.v4i64(<4 x i64>, <4 x i64>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.usub.sat.i1(i1, i1) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.abs.i16(i16, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bitreverse.i16(i16) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctlz.i16(i16, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshr.i32(i32, i32, i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.and.v3i32(<3 x i32>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.mul.v8i32(<8 x i32>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.smin.v3i32(<3 x i32>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.smin.i8(i8, i8) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.and.v16i8(<16 x i8>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.xor.v8i8(<8 x i8>) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i128, i1 } @llvm.umul.with.overflow.i128(i128, i128) #1

; uselistorder directives
uselistorder ptr @printf, { 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 181, 180, 179, 178, 177, 176, 175, 174, 173, 172, 171, 170, 169, 168, 167, 166, 165, 164, 163, 162, 161, 160, 159, 158, 157, 156, 155, 154, 153, 152, 151, 150, 149, 148, 147, 146, 145, 144, 143, 142, 141, 140, 139, 138, 137, 136, 135, 134, 133, 132, 131, 130, 129, 128, 127, 126, 125, 124, 123, 122, 121, 120, 119, 118, 117, 116, 115, 114, 113, 112, 111, 110, 109, 108, 107, 106, 105, 104, 103, 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.memcpy.p0.p0.i64, { 1, 0 }

attributes #0 = { alwaysinline }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
