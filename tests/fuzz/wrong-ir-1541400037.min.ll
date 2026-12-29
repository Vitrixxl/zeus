; ModuleID = 'llvm-link'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g1 = global [16 x i64] [i64 9223372036854775807, i64 35184372088832, i64 -1, i64 -5420599927807324596, i64 6046558288622111697, i64 -4636210512834018506, i64 16384, i64 -1, i64 5918506677915947437, i64 1, i64 -9223372036854775808, i64 1, i64 0, i64 1, i64 9223372036854775807, i64 -8141502194765677438]
@g2 = global [4 x i64] [i64 2, i64 4194304, i64 9223372036854775807, i64 -9223372036854775808]
@fmt = constant [6 x i8] c"%llx\0A\00"
@g0 = global [8 x i33] [i33 -4294967296, i33 -4294967296, i33 4194304, i33 -2089589100, i33 -1, i33 -3518400441, i33 -4294967296, i33 -1]

define i32 @f0(i33 %p0, <16 x i16> %p1, i1 %p2, i48 %p3) {
entry:
  %v1 = zext i1 %p2 to i128
  %v2 = lshr i128 %v1, 2
  %v3 = lshr i128 %v1, 2
  %v4 = add nuw i128 %v2, %v3
  %v5 = sub nsw i128 %v2, %v3
  %v6 = trunc i128 %v1 to i8
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v6, i64 95, i1 false)
  %v7 = trunc <8 x i16> <i16 0, i16 -1818, i16 -30465, i16 0, i16 -8662, i16 0, i16 32767, i16 2> to <8 x i8>
  %v8 = trunc i128 %v1 to i32
  %v9 = insertelement <2 x i32> poison, i32 %v8, i32 0
  %v10 = shufflevector <2 x i32> %v9, <2 x i32> poison, <2 x i32> zeroinitializer
  %v11 = add <2 x i32> %v10, <i32 -2147483648, i32 2147483647>
  %v12 = shufflevector <2 x i32> %v11, <2 x i32> %v11, <2 x i32> <i32 1, i32 0>
  %v13 = trunc i8 %v6 to i7
  %v14 = add i7 %v13, %v13
  %v15 = sext i7 %v14 to i16
  %v16 = insertelement <4 x i16> poison, i16 %v15, i32 0
  %v17 = shufflevector <4 x i16> %v16, <4 x i16> poison, <4 x i32> zeroinitializer
  %v18 = add <4 x i16> %v17, <i16 -32768, i16 0, i16 32767, i16 1>
  %v19 = or <4 x i16> %v18, %v18
  %v20 = trunc i128 %v4 to i64
  %v21 = and i64 %v20, 3
  %v22 = getelementptr inbounds i64, ptr @g2, i64 %v21
  %v23 = load i64, ptr %v22, align 8
  %v24 = and i32 %v8, 31
  %v25 = lshr i32 -2147483648, %v24
  %v26 = trunc i128 %v4 to i32
  %v27 = insertelement <8 x i32> poison, i32 %v26, i32 0
  %v28 = shufflevector <8 x i32> %v27, <8 x i32> poison, <8 x i32> zeroinitializer
  %v29 = add <8 x i32> %v28, zeroinitializer
  %v30 = shufflevector <8 x i32> %v29, <8 x i32> %v29, <8 x i32> <i32 11, i32 4, i32 6, i32 2, i32 7, i32 5, i32 15, i32 6>
  %v31 = add i128 %v5, 3
  %v32 = insertelement <4 x i32> poison, i32 %v25, i32 0
  %v33 = shufflevector <4 x i32> %v32, <4 x i32> poison, <4 x i32> zeroinitializer
  %v34 = add <4 x i32> %v33, zeroinitializer
  %v35 = icmp sle <4 x i32> %v34, %v34
  %v36 = select <4 x i1> %v35, <4 x i32> %v34, <4 x i32> %v34
  %v37 = and i64 %v23, 3
  %v38 = getelementptr inbounds i64, ptr @g2, i64 %v37
  store i64 %v23, ptr %v38, align 8
  %v39 = xor i64 %v23, %v20
  %v40 = trunc i128 %v31 to i8
  %v41 = insertelement <16 x i8> poison, i8 %v40, i32 0
  %v42 = shufflevector <16 x i8> %v41, <16 x i8> poison, <16 x i32> zeroinitializer
  %v43 = add <16 x i8> %v42, <i8 -128, i8 -1, i8 127, i8 127, i8 3, i8 -128, i8 1, i8 1, i8 109, i8 -1, i8 -128, i8 -1, i8 62, i8 127, i8 127, i8 -1>
  %v44 = icmp ugt <16 x i8> %v43, %v43
  %v45 = select <16 x i1> %v44, <16 x i8> %v43, <16 x i8> %v43
  %v46 = lshr i32 %v8, 2
  %v47 = lshr i32 %v26, 2
  %v48 = add nuw nsw i32 %v46, %v47
  %v49 = sub nsw i32 %v46, %v47
  %v50 = add i32 %v25, %v25
  %v51 = add i64 %v39, %v23
  %v52 = icmp ugt i32 %v48, %v26
  %v53 = trunc i128 %v1 to i16
  %v54 = insertelement <8 x i16> poison, i16 %v53, i32 0
  %v55 = shufflevector <8 x i16> %v54, <8 x i16> poison, <8 x i32> zeroinitializer
  %v56 = add <8 x i16> %v55, zeroinitializer
  %v57 = shufflevector <8 x i16> %v56, <8 x i16> %v56, <8 x i32> <i32 0, i32 9, i32 2, i32 11, i32 4, i32 13, i32 6, i32 15>
  %v58 = add i32 0, %v48
  %v59 = and i32 %v26, 31
  %v60 = ashr i32 %v8, %v59
  %v61 = zext i1 %p2 to i17
  %v62 = sub i17 %v61, %v61
  %v63 = sext i32 %v49 to i64
  %v64 = insertelement <4 x i64> poison, i64 %v63, i32 0
  %v65 = shufflevector <4 x i64> %v64, <4 x i64> poison, <4 x i32> zeroinitializer
  %v66 = add <4 x i64> %v65, zeroinitializer
  %v67 = shufflevector <4 x i64> <i64 -9223372036854775808, i64 4345684069462995934, i64 9223372036854775807, i64 -1>, <4 x i64> %v66, <4 x i32> <i32 0, i32 4, i32 1, i32 5>
  %v68 = add i16 %v53, %v15
  %v69 = mul i32 1, %v49
  %v72 = and i64 %v23, 7
  %v73 = or i64 %v72, 1
  %v74 = mul i64 %v73, 2
  br label %b70

b70:                                              ; preds = %b91, %entry
  %i75 = phi i64 [ 0, %entry ], [ %v133, %b91 ]
  %c76 = phi i32 [ %v60, %entry ], [ %v60, %b91 ]
  %c77 = phi <8 x i8> [ %v7, %entry ], [ %c77, %b91 ]
  %v78 = sext i8 %v6 to i64
  %v79 = insertelement <2 x i64> poison, i64 %v78, i32 0
  %v80 = shufflevector <2 x i64> %v79, <2 x i64> poison, <2 x i32> zeroinitializer
  %v81 = add <2 x i64> %v80, <i64 -6953499145565820746, i64 -6167313168053338376>
  %v82 = or <2 x i64> %v81, splat (i64 1)
  %v83 = lshr <2 x i64> %v81, splat (i64 1)
  %v84 = srem <2 x i64> %v83, %v82
  %v85 = call { i16, i1 } @llvm.ssub.with.overflow.i16(i16 %v53, i16 %v53)
  %v86 = extractvalue { i16, i1 } %v85, 0
  %v87 = extractvalue { i16, i1 } %v85, 1
  %v88 = trunc i64 %v39 to i32
  br i1 %v52, label %b89, label %b90

b89:                                              ; preds = %b70
  %v92 = and i64 9223372036854775807, 7
  %v93 = getelementptr inbounds i33, ptr @g0, i64 %v92
  %v94 = load i33, ptr %v93, align 8
  br i1 %p2, label %b95, label %b97

b95:                                              ; preds = %b89
  %v98 = and i32 1, 1
  %v99 = extractelement <2 x i64> %v84, i32 %v98
  %v100 = and <8 x i16> <i16 -32768, i16 -1, i16 1, i16 0, i16 -6867, i16 256, i16 -1, i16 32767>, splat (i16 15)
  %v101 = ashr <8 x i16> <i16 32767, i16 1, i16 32767, i16 -1, i16 -1, i16 2, i16 -32768, i16 2>, %v100
  %v102 = and i64 %i75, 7
  %v103 = getelementptr inbounds i33, ptr @g0, i64 %v102
  %v104 = load i33, ptr %v103, align 8
  br label %b97

b97:                                              ; preds = %b95, %b89
  %v105 = phi i33 [ 1, %b89 ], [ %v94, %b95 ]
  %v106 = lshr i64 %i75, 1
  %v107 = sdiv i64 %v106, 1
  br i1 %v52, label %b108, label %b110

b108:                                             ; preds = %b97
  br i1 %v52, label %b111, label %b112

b111:                                             ; preds = %b108
  %v114 = or i8 %v40, 1
  %v115 = lshr i8 %v40, 1
  %v116 = srem i8 %v115, %v114
  %v117 = shufflevector <2 x i32> %v12, <2 x i32> %v12, <2 x i32> <i32 0, i32 2>
  %v118 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 2), align 8
  %v119 = lshr i33 %v105, 2
  %v120 = lshr i33 %p0, 2
  %v121 = add nuw nsw i33 %v119, %v120
  %v122 = sub nsw i33 %v119, %v120
  br label %b113

b112:                                             ; preds = %b108
  %v123 = and i64 %i75, 15
  %v124 = getelementptr inbounds i64, ptr @g1, i64 %v123
  store i64 %v20, ptr %v124, align 8
  br label %b113

b113:                                             ; preds = %b112, %b111
  %v125 = phi i64 [ 9223372036854775807, %b111 ], [ %v78, %b112 ]
  %v126 = phi i8 [ %v6, %b111 ], [ %v40, %b112 ]
  %v127 = and i64 %v78, 7
  %v128 = getelementptr inbounds i33, ptr @g0, i64 %v127
  store i33 4294967295, ptr %v128, align 8
  br label %b110

b110:                                             ; preds = %b113, %b97
  %v129 = phi i64 [ %v78, %b97 ], [ %v125, %b113 ]
  br label %b91

b90:                                              ; preds = %b70
  br label %b91

b91:                                              ; preds = %b90, %b110
  %v130 = phi i33 [ -4294967296, %b110 ], [ %p0, %b90 ]
  %v131 = phi i64 [ %v78, %b110 ], [ %i75, %b90 ]
  %v132 = phi i64 [ %v129, %b110 ], [ %i75, %b90 ]
  %v133 = add i64 %i75, 2
  %v134 = icmp ult i64 %v133, %v74
  br i1 %v134, label %b70, label %b71

b71:                                              ; preds = %b91
  %v135 = phi i64 [ %v131, %b91 ]
  %v136 = phi i32 [ -1, %b91 ]
  %v137 = mul i1 %v52, %v52
  %v138 = mul i64 %v23, %v135
  %v139 = shufflevector <4 x i16> %v18, <4 x i16> <i16 2048, i16 -32768, i16 -32768, i16 -1>, <4 x i32> <i32 0, i32 5, i32 2, i32 7>
  %v140 = and i16 %v15, 15
  switch i16 %v140, label %b142 [
    i16 8, label %b143
    i16 11, label %b143
    i16 6, label %b143
  ]

b143:                                             ; preds = %b71, %b71, %b71
  %v144 = zext i16 %v15 to i64
  %v145 = insertelement <2 x i64> poison, i64 %v144, i32 0
  %v146 = shufflevector <2 x i64> %v145, <2 x i64> poison, <2 x i32> zeroinitializer
  %v147 = add <2 x i64> %v146, <i64 8702479796525680644, i64 1>
  %v148 = call <2 x i64> @llvm.bitreverse.v2i64(<2 x i64> %v147)
  br label %b141

b142:                                             ; preds = %b71
  br label %b141

b141:                                             ; preds = %b142, %b143
  %v149 = phi <2 x i64> [ %v148, %b143 ], [ zeroinitializer, %b142 ]
  %v150 = phi <2 x i64> [ %v147, %b143 ], [ zeroinitializer, %b142 ]
  %v151 = phi <2 x i64> [ %v148, %b143 ], [ <i64 2, i64 8796093022208>, %b142 ]
  ret i32 %v49
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.ssub.with.overflow.i16(i16, i16) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.bitreverse.v2i64(<2 x i64>) #1

; Function Attrs: alwaysinline
define i64 @f1(<2 x i32> %p0, i1 %p1, i32 %p2, i64 %p3) #2 {
entry:
  %v152 = xor i64 -1, 9223372036854775807
  %v153 = and i64 %v152, 3
  %v154 = getelementptr inbounds i64, ptr @g2, i64 %v153
  %v155 = load i64, ptr %v154, align 8
  %v156 = and i64 -9223372036854775808, 3
  %v157 = getelementptr inbounds i64, ptr @g2, i64 %v156
  store i64 562949953421312, ptr %v157, align 8
  %v158 = and i64 %v152, 15
  %v159 = getelementptr inbounds i64, ptr @g1, i64 %v158
  %v160 = load i64, ptr %v159, align 8
  %v161 = zext i1 %p1 to i128
  %v162 = lshr i128 %v161, 2
  %v163 = lshr i128 %v161, 2
  %v164 = add nuw nsw i128 %v162, %v163
  %v165 = sub nsw i128 %v162, %v163
  %v166 = icmp ugt i64 -1, %p3
  %v167 = trunc i64 %v160 to i16
  %v168 = select i1 %v166, i16 %v167, i16 %v167
  %v169 = and i64 %v160, 7
  %v170 = getelementptr inbounds i33, ptr @g0, i64 %v169
  %v171 = load i33, ptr %v170, align 8
  %v172 = trunc i32 %p2 to i17
  %v173 = sub i17 %v172, -65536
  %v174 = icmp ule i64 %v155, %v152
  %v175 = select i1 %v174, i64 %v155, i64 %v155
  %v176 = trunc i128 %v165 to i64
  %v177 = insertelement <2 x i64> poison, i64 %v176, i32 0
  %v178 = shufflevector <2 x i64> %v177, <2 x i64> poison, <2 x i32> zeroinitializer
  %v179 = add <2 x i64> %v178, <i64 1, i64 -9223372036854775808>
  %v180 = icmp eq <2 x i64> %v179, %v179
  %v181 = trunc i33 %v171 to i8
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v181, i64 128, i1 false)
  %v182 = and i64 %v160, %v176
  %v183 = and i32 %p2, %p2
  %v184 = and i8 %v181, 7
  %v185 = shl i8 %v181, %v184
  %v186 = and i64 %v175, 63
  %v187 = lshr i64 %v182, %v186
  %v188 = sext i8 %v181 to i32
  %v189 = insertelement <8 x i32> poison, i32 %v188, i32 0
  %v190 = shufflevector <8 x i32> %v189, <8 x i32> poison, <8 x i32> zeroinitializer
  %v191 = add <8 x i32> %v190, <i32 3, i32 -1993456061, i32 -2147483648, i32 2147483647, i32 0, i32 3, i32 -1, i32 131072>
  %v192 = call i32 @llvm.vector.reduce.xor.v8i32(<8 x i32> %v191)
  %v193 = and i64 1, 7
  %v194 = getelementptr inbounds i33, ptr @g0, i64 %v193
  store i33 %v171, ptr %v194, align 8
  %v195 = zext i1 %p1 to i16
  %v196 = insertelement <16 x i16> poison, i16 %v195, i32 0
  %v197 = shufflevector <16 x i16> %v196, <16 x i16> poison, <16 x i32> zeroinitializer
  %v198 = add <16 x i16> %v197, zeroinitializer
  %v199 = shufflevector <16 x i16> %v198, <16 x i16> %v198, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %v200 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 4), align 8
  %v201 = and i64 %v187, 3
  %v202 = getelementptr inbounds i64, ptr @g2, i64 %v201
  %v203 = load i64, ptr %v202, align 8
  br i1 %v174, label %b204, label %b206

b204:                                             ; preds = %entry
  %v207 = trunc i128 %v165 to i16
  %v208 = insertelement <8 x i16> poison, i16 %v207, i32 0
  %v209 = shufflevector <8 x i16> %v208, <8 x i16> poison, <8 x i32> zeroinitializer
  %v210 = add <8 x i16> %v209, <i16 2, i16 32767, i16 20850, i16 8497, i16 1024, i16 32767, i16 -32768, i16 -12139>
  %v211 = zext <8 x i16> %v210 to <8 x i64>
  %v212 = and i16 -32768, 15
  %v213 = shl i16 %v168, %v212
  %v214 = sub i64 %v187, %v182
  br label %b206

b206:                                             ; preds = %b204, %entry
  %v215 = phi <8 x i16> [ <i16 -1, i16 0, i16 14018, i16 32767, i16 22089, i16 50, i16 25125, i16 512>, %entry ], [ %v210, %b204 ]
  %v216 = phi i16 [ 6167, %entry ], [ %v195, %b204 ]
  %v217 = phi i16 [ %v195, %entry ], [ %v213, %b204 ]
  %v218 = call i8 @llvm.usub.sat.i8(i8 -1, i8 -1)
  ret i64 %v152
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.xor.v8i32(<8 x i32>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.usub.sat.i8(i8, i8) #1

define i64 @f2(<8 x i16> %p0, i32 %p1) {
entry:
  %v219 = icmp ule i32 %p1, %p1
  %v220 = sext i32 %p1 to i64
  %v221 = insertelement <2 x i64> poison, i64 %v220, i32 0
  %v222 = shufflevector <2 x i64> %v221, <2 x i64> poison, <2 x i32> zeroinitializer
  %v223 = add <2 x i64> %v222, <i64 33554432, i64 0>
  %v224 = mul <2 x i64> %v223, %v223
  %v225 = sext i1 %v219 to i32
  %v226 = insertelement <2 x i32> poison, i32 %v225, i32 0
  %v227 = shufflevector <2 x i32> %v226, <2 x i32> poison, <2 x i32> zeroinitializer
  %v228 = add <2 x i32> %v227, <i32 -1, i32 2147483647>
  %v229 = call i64 @f1(<2 x i32> %v228, i1 %v219, i32 %p1, i64 %v220)
  %v230 = sext i64 %v229 to i128
  %v231 = trunc i128 %v230 to i32
  %v232 = zext i1 %v219 to i8
  %v233 = or i8 %v232, 1
  %v234 = lshr i8 %v232, 1
  %v235 = srem i8 %v234, %v233
  %v236 = icmp ugt i64 %v229, %v220
  %v237 = zext i8 %v232 to i16
  %v238 = insertelement <16 x i16> poison, i16 %v237, i32 0
  %v239 = shufflevector <16 x i16> %v238, <16 x i16> poison, <16 x i32> zeroinitializer
  %v240 = add <16 x i16> %v239, <i16 1, i16 -1, i16 -1, i16 -6377, i16 32767, i16 26076, i16 -32768, i16 -1, i16 1, i16 0, i16 128, i16 -18604, i16 -1, i16 -1, i16 -11457, i16 -6524>
  %v241 = select i1 %v236, <16 x i16> <i16 -23534, i16 1, i16 -1, i16 32767, i16 512, i16 32767, i16 2, i16 32767, i16 -32768, i16 0, i16 -1, i16 -32768, i16 16384, i16 32767, i16 32767, i16 16>, <16 x i16> %v240
  br i1 %v236, label %b242, label %b243

b242:                                             ; preds = %entry
  %v245 = mul i32 %v225, %p1
  %v246 = shufflevector <16 x i16> %v240, <16 x i16> %v240, <16 x i32> <i32 14, i32 16, i32 28, i32 24, i32 11, i32 16, i32 24, i32 14, i32 13, i32 4, i32 16, i32 2, i32 27, i32 27, i32 9, i32 10>
  br i1 %v219, label %b247, label %b248

b247:                                             ; preds = %b242
  %v250 = mul <2 x i32> %v228, <i32 2097152, i32 2147483647>
  br label %b249

b248:                                             ; preds = %b242
  %v251 = call i64 @llvm.ctlz.i64(i64 %v220, i1 false)
  %v252 = and i64 %v251, 7
  %v253 = getelementptr inbounds i33, ptr @g0, i64 %v252
  %v254 = load i33, ptr %v253, align 8
  %v255 = trunc i64 %v229 to i8
  %v256 = insertelement <16 x i8> poison, i8 %v255, i32 0
  %v257 = shufflevector <16 x i8> %v256, <16 x i8> poison, <16 x i32> zeroinitializer
  %v258 = add <16 x i8> %v257, <i8 127, i8 0, i8 -128, i8 2, i8 8, i8 -68, i8 -1, i8 1, i8 127, i8 32, i8 16, i8 -1, i8 0, i8 3, i8 127, i8 -1>
  %v259 = call <16 x i8> @llvm.bitreverse.v16i8(<16 x i8> <i8 -110, i8 -6, i8 -116, i8 -1, i8 -1, i8 0, i8 -1, i8 0, i8 -1, i8 127, i8 16, i8 -128, i8 -128, i8 1, i8 2, i8 0>)
  %v260 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 12), align 8
  br label %b249

b249:                                             ; preds = %b248, %b247
  %v261 = phi <2 x i32> [ %v250, %b247 ], [ <i32 1, i32 -1>, %b248 ]
  %v262 = phi <2 x i32> [ %v250, %b247 ], [ %v228, %b248 ]
  %v263 = phi <2 x i32> [ %v250, %b247 ], [ %v228, %b248 ]
  %v264 = trunc i32 %v245 to i8
  %v265 = insertelement <16 x i8> poison, i8 %v264, i32 0
  %v266 = shufflevector <16 x i8> %v265, <16 x i8> poison, <16 x i32> zeroinitializer
  %v267 = add <16 x i8> %v266, zeroinitializer
  %v268 = icmp ule <16 x i8> %v267, %v267
  br label %b244

b243:                                             ; preds = %entry
  %v269 = zext i8 %v235 to i24
  %v270 = or i24 %v269, 1
  %v271 = lshr i24 %v269, 1
  %v272 = srem i24 %v271, %v270
  %v273 = sext i32 %p1 to i63
  %v274 = icmp slt i63 %v273, %v273
  %v275 = select i1 %v274, i63 %v273, i63 2
  %v276 = icmp ule i63 2, %v273
  %v277 = select i1 %v276, i8 %v232, i8 %v232
  %v278 = trunc i64 %v229 to i32
  %v279 = insertelement <8 x i32> poison, i32 %v278, i32 0
  %v280 = shufflevector <8 x i32> %v279, <8 x i32> poison, <8 x i32> zeroinitializer
  %v281 = add <8 x i32> %v280, <i32 -1431613705, i32 1713328461, i32 2147483647, i32 1, i32 8192, i32 3, i32 3, i32 -1>
  %v282 = icmp sge <8 x i32> <i32 1024, i32 4, i32 -2147483648, i32 -1, i32 2147483647, i32 -1, i32 -2147483648, i32 -1>, %v281
  %v283 = select <8 x i1> %v282, <8 x i32> %v281, <8 x i32> zeroinitializer
  br i1 %v274, label %b284, label %b285

b284:                                             ; preds = %b243
  %v287 = call i64 @llvm.smax.i64(i64 %v220, i64 %v220)
  %v288 = call i128 @llvm.umax.i128(i128 %v230, i128 %v230)
  %v289 = and i32 %p1, 15
  switch i32 %v289, label %b291 [
    i32 0, label %b292
    i32 14, label %b293
    i32 7, label %b294
    i32 3, label %b295
    i32 15, label %b292
  ]

b292:                                             ; preds = %b284, %b284
  %v296 = lshr i32 %v278, 1
  %v297 = sdiv i32 %v296, 10000
  %v298 = sext i1 %v276 to i16
  %v299 = insertelement <4 x i16> poison, i16 %v298, i32 0
  %v300 = shufflevector <4 x i16> %v299, <4 x i16> poison, <4 x i32> zeroinitializer
  %v301 = add <4 x i16> %v300, <i16 1, i16 16384, i16 -32768, i16 -32768>
  %v302 = call <4 x i16> @llvm.usub.sat.v4i16(<4 x i16> %v301, <4 x i16> %v301)
  br label %b290

b293:                                             ; preds = %b284
  %v303 = mul <2 x i32> %v228, %v228
  %v304 = add <8 x i16> %p0, %p0
  br label %b290

b294:                                             ; preds = %b284
  br label %b290

b295:                                             ; preds = %b284
  br label %b290

b291:                                             ; preds = %b284
  br label %b290

b290:                                             ; preds = %b291, %b295, %b294, %b293, %b292
  %v305 = phi i32 [ %v297, %b292 ], [ %v278, %b293 ], [ %v278, %b294 ], [ %v278, %b295 ], [ %v225, %b291 ]
  %v306 = phi <4 x i16> [ %v302, %b292 ], [ <i16 256, i16 4, i16 -11523, i16 3>, %b293 ], [ <i16 -1638, i16 -1, i16 -17452, i16 9537>, %b294 ], [ <i16 32767, i16 -32768, i16 22914, i16 -32768>, %b295 ], [ <i16 0, i16 -10922, i16 32767, i16 -32768>, %b291 ]
  br label %b286

b285:                                             ; preds = %b243
  br label %b286

b286:                                             ; preds = %b285, %b290
  %v307 = phi <4 x i16> [ %v306, %b290 ], [ <i16 10064, i16 -1, i16 -1, i16 -32768>, %b285 ]
  br label %b244

b244:                                             ; preds = %b286, %b249
  %v308 = phi <2 x i32> [ %v262, %b249 ], [ %v228, %b286 ]
  %v309 = phi <2 x i32> [ %v263, %b249 ], [ %v228, %b286 ]
  %v310 = phi <16 x i8> [ %v267, %b249 ], [ <i8 -1, i8 -128, i8 127, i8 -128, i8 127, i8 8, i8 -128, i8 -128, i8 127, i8 127, i8 0, i8 -1, i8 3, i8 2, i8 -42, i8 8>, %b286 ]
  ret i64 %v220
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <16 x i8> @llvm.bitreverse.v16i8(<16 x i8>) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smax.i64(i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.umax.i128(i128, i128) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i16> @llvm.usub.sat.v4i16(<4 x i16>, <4 x i16>) #1

define i64 @f4(i32 %p0, i64 %p1, i32 %p2, i128 %p3, <32 x i8> %p4, i16 %p5) {
entry:
  %v383 = and i64 %p1, 7
  %v384 = getelementptr inbounds i33, ptr @g0, i64 %v383
  %v385 = trunc i64 %p1 to i33
  store i33 %v385, ptr %v384, align 8
  %v386 = and i64 %p1, 7
  %v387 = getelementptr inbounds i33, ptr @g0, i64 %v386
  store i33 %v385, ptr %v387, align 8
  %v388 = trunc i33 %v385 to i32
  %v389 = insertelement <8 x i32> poison, i32 %v388, i32 0
  %v390 = shufflevector <8 x i32> %v389, <8 x i32> poison, <8 x i32> zeroinitializer
  %v391 = add <8 x i32> %v390, <i32 1, i32 536870912, i32 33554432, i32 33554432, i32 -2147483648, i32 873287533, i32 1790254158, i32 -2147483648>
  %v392 = sub <8 x i32> %v391, %v391
  %v393 = sext <16 x i16> <i16 0, i16 -3707, i16 2048, i16 -23512, i16 -13024, i16 5097, i16 -32768, i16 32767, i16 16384, i16 32767, i16 -32768, i16 12350, i16 -1, i16 -1, i16 32767, i16 32767> to <16 x i32>
  %v394 = trunc i33 %v385 to i32
  %v395 = insertelement <4 x i32> poison, i32 %v394, i32 0
  %v396 = shufflevector <4 x i32> %v395, <4 x i32> poison, <4 x i32> zeroinitializer
  %v397 = add <4 x i32> %v396, <i32 2147483647, i32 8388608, i32 -1, i32 2147483647>
  %v398 = xor <4 x i32> %v397, %v397
  %v399 = trunc i16 %p5 to i8
  %v400 = icmp ule i32 %p0, %p2
  %v401 = select i1 %v400, i32 %p2, i32 %p2
  %v402 = and i64 %p1, 3
  %v403 = getelementptr inbounds i64, ptr @g2, i64 %v402
  %v404 = load i64, ptr %v403, align 8
  %v405 = xor i128 %p3, %p3
  %v406 = trunc i128 %p3 to i32
  %v407 = insertelement <2 x i32> poison, i32 %v406, i32 0
  %v408 = shufflevector <2 x i32> %v407, <2 x i32> poison, <2 x i32> zeroinitializer
  %v409 = add <2 x i32> %v408, <i32 3, i32 -2147483648>
  %v410 = shufflevector <2 x i32> %v409, <2 x i32> %v409, <2 x i32> <i32 0, i32 3>
  ret i64 %v404
}

define i32 @main() {
entry:
  %v411 = call i32 @f0(i33 8388608, <16 x i16> <i16 -1, i16 1, i16 -14115, i16 2, i16 1, i16 -1, i16 32767, i16 32767, i16 -32768, i16 4, i16 3, i16 -32768, i16 -32768, i16 512, i16 32767, i16 0>, i1 true, i48 64)
  %v412 = zext i32 %v411 to i64
  %v413 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v414 = mul i64 %v413, 6364136223846793005
  %v415 = xor i64 %v414, %v412
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v415)
  %v416 = call i64 @f1(<2 x i32> zeroinitializer, i1 true, i32 536870912, i64 -1)
  %v417 = call i64 @llvm.fshl.i64(i64 %v415, i64 %v415, i64 7)
  %v418 = mul i64 %v417, 6364136223846793005
  %v419 = xor i64 %v418, %v416
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v419)
  %v420 = call i64 @f1(<2 x i32> <i32 -2147483648, i32 2147483647>, i1 false, i32 -1, i64 9223372036854775807)
  %v421 = call i64 @llvm.fshl.i64(i64 %v419, i64 %v419, i64 7)
  %v422 = mul i64 %v421, 6364136223846793005
  %v423 = xor i64 %v422, %v420
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v423)
  %v424 = call i64 @f2(<8 x i16> <i16 16384, i16 -32768, i16 -1, i16 9306, i16 32767, i16 -32768, i16 32767, i16 32767>, i32 -1)
  %v425 = call i64 @llvm.fshl.i64(i64 %v423, i64 %v423, i64 7)
  %v426 = mul i64 %v425, 6364136223846793005
  %v427 = xor i64 %v426, %v424
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v427)
  %v428 = call i32 @f3(i128 2, i128 3, <8 x i8> <i8 -1, i8 -1, i8 -1, i8 111, i8 -1, i8 16, i8 -128, i8 -128>, i32 2147483647)
  %v429 = zext i32 %v428 to i64
  %v430 = call i64 @llvm.fshl.i64(i64 %v427, i64 %v427, i64 7)
  %v431 = mul i64 %v430, 6364136223846793005
  %v432 = xor i64 %v431, %v429
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v432)
  %v433 = call i64 @f4(i32 3, i64 9223372036854775807, i32 2, i128 -9223372036854775808, <32 x i8> <i8 64, i8 100, i8 -128, i8 8, i8 -128, i8 1, i8 -1, i8 -128, i8 -128, i8 -1, i8 -48, i8 0, i8 -1, i8 2, i8 0, i8 -1, i8 -1, i8 71, i8 4, i8 -1, i8 -128, i8 -128, i8 21, i8 2, i8 73, i8 127, i8 -29, i8 -1, i8 127, i8 1, i8 -92, i8 -128>, i16 -32768)
  %v434 = call i64 @llvm.fshl.i64(i64 %v432, i64 %v432, i64 7)
  %v435 = mul i64 %v434, 6364136223846793005
  %v436 = xor i64 %v435, %v433
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v436)
  %v437 = load i33, ptr @g0, align 8
  %v438 = sext i33 %v437 to i64
  %v439 = call i64 @llvm.fshl.i64(i64 %v436, i64 %v436, i64 7)
  %v440 = mul i64 %v439, 6364136223846793005
  %v441 = xor i64 %v440, %v438
  %v442 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g0, i64 0, i64 1), align 8
  %v443 = sext i33 %v442 to i64
  %v444 = call i64 @llvm.fshl.i64(i64 %v441, i64 %v441, i64 7)
  %v445 = mul i64 %v444, 6364136223846793005
  %v446 = xor i64 %v445, %v443
  %v447 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g0, i64 0, i64 2), align 8
  %v448 = sext i33 %v447 to i64
  %v449 = call i64 @llvm.fshl.i64(i64 %v446, i64 %v446, i64 7)
  %v450 = mul i64 %v449, 6364136223846793005
  %v451 = xor i64 %v450, %v448
  %v452 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g0, i64 0, i64 3), align 8
  %v453 = sext i33 %v452 to i64
  %v454 = call i64 @llvm.fshl.i64(i64 %v451, i64 %v451, i64 7)
  %v455 = mul i64 %v454, 6364136223846793005
  %v456 = xor i64 %v455, %v453
  %v457 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g0, i64 0, i64 4), align 8
  %v458 = sext i33 %v457 to i64
  %v459 = call i64 @llvm.fshl.i64(i64 %v456, i64 %v456, i64 7)
  %v460 = mul i64 %v459, 6364136223846793005
  %v461 = xor i64 %v460, %v458
  %v462 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g0, i64 0, i64 5), align 8
  %v463 = sext i33 %v462 to i64
  %v464 = call i64 @llvm.fshl.i64(i64 %v461, i64 %v461, i64 7)
  %v465 = mul i64 %v464, 6364136223846793005
  %v466 = xor i64 %v465, %v463
  %v467 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g0, i64 0, i64 6), align 8
  %v468 = sext i33 %v467 to i64
  %v469 = call i64 @llvm.fshl.i64(i64 %v466, i64 %v466, i64 7)
  %v470 = mul i64 %v469, 6364136223846793005
  %v471 = xor i64 %v470, %v468
  %v472 = load i33, ptr getelementptr inbounds ([8 x i33], ptr @g0, i64 0, i64 7), align 8
  %v473 = sext i33 %v472 to i64
  %v474 = call i64 @llvm.fshl.i64(i64 %v471, i64 %v471, i64 7)
  %v475 = mul i64 %v474, 6364136223846793005
  %v476 = xor i64 %v475, %v473
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v476)
  %v477 = load i64, ptr @g1, align 8
  %v478 = call i64 @llvm.fshl.i64(i64 %v476, i64 %v476, i64 7)
  %v479 = mul i64 %v478, 6364136223846793005
  %v480 = xor i64 %v479, %v477
  %v481 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 1), align 8
  %v482 = call i64 @llvm.fshl.i64(i64 %v480, i64 %v480, i64 7)
  %v483 = mul i64 %v482, 6364136223846793005
  %v484 = xor i64 %v483, %v481
  %v485 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 2), align 8
  %v486 = call i64 @llvm.fshl.i64(i64 %v484, i64 %v484, i64 7)
  %v487 = mul i64 %v486, 6364136223846793005
  %v488 = xor i64 %v487, %v485
  %v489 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 3), align 8
  %v490 = call i64 @llvm.fshl.i64(i64 %v488, i64 %v488, i64 7)
  %v491 = mul i64 %v490, 6364136223846793005
  %v492 = xor i64 %v491, %v489
  %v493 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 4), align 8
  %v494 = call i64 @llvm.fshl.i64(i64 %v492, i64 %v492, i64 7)
  %v495 = mul i64 %v494, 6364136223846793005
  %v496 = xor i64 %v495, %v493
  %v497 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 5), align 8
  %v498 = call i64 @llvm.fshl.i64(i64 %v496, i64 %v496, i64 7)
  %v499 = mul i64 %v498, 6364136223846793005
  %v500 = xor i64 %v499, %v497
  %v501 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 6), align 8
  %v502 = call i64 @llvm.fshl.i64(i64 %v500, i64 %v500, i64 7)
  %v503 = mul i64 %v502, 6364136223846793005
  %v504 = xor i64 %v503, %v501
  %v505 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 7), align 8
  %v506 = call i64 @llvm.fshl.i64(i64 %v504, i64 %v504, i64 7)
  %v507 = mul i64 %v506, 6364136223846793005
  %v508 = xor i64 %v507, %v505
  %v509 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 8), align 8
  %v510 = call i64 @llvm.fshl.i64(i64 %v508, i64 %v508, i64 7)
  %v511 = mul i64 %v510, 6364136223846793005
  %v512 = xor i64 %v511, %v509
  %v513 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 9), align 8
  %v514 = call i64 @llvm.fshl.i64(i64 %v512, i64 %v512, i64 7)
  %v515 = mul i64 %v514, 6364136223846793005
  %v516 = xor i64 %v515, %v513
  %v517 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 10), align 8
  %v518 = call i64 @llvm.fshl.i64(i64 %v516, i64 %v516, i64 7)
  %v519 = mul i64 %v518, 6364136223846793005
  %v520 = xor i64 %v519, %v517
  %v521 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 11), align 8
  %v522 = call i64 @llvm.fshl.i64(i64 %v520, i64 %v520, i64 7)
  %v523 = mul i64 %v522, 6364136223846793005
  %v524 = xor i64 %v523, %v521
  %v525 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 12), align 8
  %v526 = call i64 @llvm.fshl.i64(i64 %v524, i64 %v524, i64 7)
  %v527 = mul i64 %v526, 6364136223846793005
  %v528 = xor i64 %v527, %v525
  %v529 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 13), align 8
  %v530 = call i64 @llvm.fshl.i64(i64 %v528, i64 %v528, i64 7)
  %v531 = mul i64 %v530, 6364136223846793005
  %v532 = xor i64 %v531, %v529
  %v533 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 14), align 8
  %v534 = call i64 @llvm.fshl.i64(i64 %v532, i64 %v532, i64 7)
  %v535 = mul i64 %v534, 6364136223846793005
  %v536 = xor i64 %v535, %v533
  %v537 = load i64, ptr getelementptr inbounds ([16 x i64], ptr @g1, i64 0, i64 15), align 8
  %v538 = call i64 @llvm.fshl.i64(i64 %v536, i64 %v536, i64 7)
  %v539 = mul i64 %v538, 6364136223846793005
  %v540 = xor i64 %v539, %v537
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v540)
  %v541 = load i64, ptr @g2, align 8
  %v542 = call i64 @llvm.fshl.i64(i64 %v540, i64 %v540, i64 7)
  %v543 = mul i64 %v542, 6364136223846793005
  %v544 = xor i64 %v543, %v541
  %v545 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 1), align 8
  %v546 = call i64 @llvm.fshl.i64(i64 %v544, i64 %v544, i64 7)
  %v547 = mul i64 %v546, 6364136223846793005
  %v548 = xor i64 %v547, %v545
  %v549 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 2), align 8
  %v550 = call i64 @llvm.fshl.i64(i64 %v548, i64 %v548, i64 7)
  %v551 = mul i64 %v550, 6364136223846793005
  %v552 = xor i64 %v551, %v549
  %v553 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 3), align 8
  %v554 = call i64 @llvm.fshl.i64(i64 %v552, i64 %v552, i64 7)
  %v555 = mul i64 %v554, 6364136223846793005
  %v556 = xor i64 %v555, %v553
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v556)
  ret i32 0
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #1

declare i32 @printf(ptr, ...)

define i32 @f3() {
entry:
  %v311 = trunc i32 1 to i16
  %v357 = zext i16 %v311 to i33
  store i33 %v357, ptr @g0, align 8
  ret i32 0
}

attributes #0 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { alwaysinline }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
