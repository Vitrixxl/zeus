; ModuleID = 'llvm-link'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g1 = global [16 x i32] [i32 2097152, i32 2147483647, i32 -1, i32 2147483647, i32 -1852652997, i32 2147483647, i32 256, i32 -1, i32 -2147483648, i32 2147483647, i32 -2147483648, i32 2147483647, i32 -2147483648, i32 -1, i32 1, i32 -2147483648]
@g2 = global [4 x i64] [i64 8388608, i64 2, i64 9223372036854775807, i64 653487221665033373]
@g3 = global [64 x i32] [i32 0, i32 -2147483648, i32 -1, i32 711003741, i32 2147483647, i32 2147483647, i32 -2147483648, i32 1987936045, i32 -1, i32 0, i32 2147483647, i32 -2147483648, i32 978408418, i32 2147483647, i32 -1, i32 16, i32 1073741824, i32 211582467, i32 1, i32 32, i32 1, i32 -2147483648, i32 -1, i32 2147483647, i32 2147483647, i32 -2147483648, i32 -1147348399, i32 -2147483648, i32 1, i32 2147483647, i32 2147483647, i32 0, i32 -231707957, i32 1937326310, i32 -173692522, i32 2, i32 -2147483648, i32 -2147483648, i32 -1, i32 64, i32 1417296082, i32 1024, i32 1073741824, i32 2147483647, i32 2045933145, i32 -2147483648, i32 2147483647, i32 -2147483648, i32 -1, i32 -1, i32 1563196582, i32 8, i32 -1, i32 -2147483648, i32 -1, i32 1, i32 2048, i32 -2147483648, i32 1240670348, i32 -1723102204, i32 2147483647, i32 524288, i32 2147483647, i32 -2147483648]
@fmt = constant [6 x i8] c"%llx\0A\00"
@g0 = global [64 x i33] [i33 1973999997, i33 -4294967296, i33 512, i33 256, i33 4294967295, i33 -1, i33 3, i33 2229540076, i33 3, i33 4123599775, i33 4294967295, i33 -1, i33 -2790450576, i33 4294967295, i33 3276946814, i33 3874841372, i33 0, i33 0, i33 4294967295, i33 8, i33 -4294967296, i33 4294967295, i33 -4294967296, i33 536870912, i33 8192, i33 4294967295, i33 3, i33 -1, i33 64, i33 -1, i33 -4294967296, i33 536870912, i33 4294967295, i33 -4294967296, i33 -4294967296, i33 -1, i33 -1, i33 1, i33 -1, i33 -573575412, i33 -4000669545, i33 -4294967296, i33 -4294967296, i33 -4294967296, i33 -4294967296, i33 -4294967296, i33 -1, i33 0, i33 4294967295, i33 -2224731386, i33 1024, i33 -1, i33 -4294967296, i33 -1, i33 -1, i33 -1, i33 4294967295, i33 1040433198, i33 3, i33 2, i33 4294967295, i33 0, i33 4294967295, i33 -1914796446]

define i32 @f0(i8 %p0, i64 %p1, i32 %p2, i64 %p3, i32 %p4, i16 %p5) {
entry:
  %v1 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 14), align 4
  %v2 = mul i64 %p1, %p3
  %v3 = and i32 536870912, %p4
  %v4 = sub i64 %v2, %v2
  %v5 = xor i16 %p5, %p5
  %v6 = xor i8 %p0, %p0
  %v7 = sub i8 %v6, %p0
  %v8 = zext i8 %v7 to i24
  %v9 = lshr i24 %v8, 2
  %v10 = lshr i24 %v8, 2
  %v11 = add nsw i24 %v9, %v10
  %v12 = sub nsw i24 %v9, %v10
  %v13 = icmp sle i32 %p2, -2147483648
  %v14 = select i1 %v13, i32 %p2, i32 %v3
  %v15 = icmp eq i1 %v13, %v13
  %v16 = select i1 %v15, i1 %v15, i1 %v15
  %v17 = zext i24 %v8 to i64
  %v18 = and i64 %v17, 15
  %v19 = getelementptr inbounds i32, ptr @g1, i64 %v18
  %v20 = load i32, ptr %v19, align 4
  %v21 = sub i32 %v14, %v14
  %v22 = icmp ule i32 64, %v3
  %v23 = select i1 %v22, i32 2147483647, i32 %v3
  %v24 = add i64 %v17, %v17
  %v25 = and i64 %p3, 3
  %v26 = getelementptr inbounds i64, ptr @g2, i64 %v25
  store i64 %v24, ptr %v26, align 8
  %v27 = sext i24 %v12 to i128
  %v28 = trunc i128 %v27 to i64
  %v29 = call i64 @llvm.bitreverse.i64(i64 %v4)
  %v30 = and i64 %v28, 63
  %v31 = getelementptr inbounds i32, ptr @g3, i64 %v30
  %v32 = load i32, ptr %v31, align 4
  %v33 = and i1 false, %v16
  %v34 = and i64 140737488355328, 3
  %v35 = getelementptr inbounds i64, ptr @g2, i64 %v34
  store i64 %v24, ptr %v35, align 8
  %v36 = add i32 %v32, %v23
  %v37 = mul i32 %v32, %v32
  %v38 = and i32 %p2, 31
  %v39 = ashr i32 %v32, %v38
  %v40 = call i64 @llvm.usub.sat.i64(i64 %v2, i64 %v29)
  %v41 = xor i64 -9223372036854775808, %v2
  %v42 = and i64 %p1, 15
  %v43 = getelementptr inbounds i32, ptr @g1, i64 %v42
  store i32 2147483647, ptr %v43, align 4
  %v44 = icmp eq i64 %v40, %v17
  %v45 = and i64 %v28, 63
  %v46 = getelementptr inbounds i32, ptr @g3, i64 %v45
  %v47 = load i32, ptr %v46, align 4
  br i1 %v13, label %b48, label %b49

b48:                                              ; preds = %entry
  %v51 = zext i32 %v36 to i64
  call void @llvm.memset.p0.i64(ptr @g2, i8 -128, i64 27, i1 false)
  %v52 = add i128 %v27, %v27
  br label %b50

b49:                                              ; preds = %entry
  br label %b50

b50:                                              ; preds = %b49, %b48
  %v53 = phi i128 [ %v52, %b48 ], [ %v27, %b49 ]
  %v54 = phi i64 [ %v41, %b48 ], [ %v29, %b49 ]
  %v55 = phi i128 [ %v52, %b48 ], [ -1, %b49 ]
  ret i32 %v39
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

; Function Attrs: alwaysinline
define i16 @f1() #2 {
entry:
  %v56 = xor i64 5607079145961331779, 0
  %v57 = trunc i64 %v56 to i1
  br i1 %v57, label %b58, label %b59

b58:                                              ; preds = %entry
  br label %b61

b61:                                              ; preds = %b70, %b58
  %i63 = phi i64 [ 0, %b58 ], [ %v76, %b70 ]
  %c64 = phi i64 [ %v56, %b58 ], [ %i63, %b70 ]
  %c65 = phi i8 [ 0, %b58 ], [ %c65, %b70 ]
  %c66 = phi i32 [ -2147483648, %b58 ], [ %v73, %b70 ]
  %v67 = trunc i64 2 to i16
  %v68 = trunc i32 %c66 to i24
  %v69 = or i24 %v68, %v68
  br i1 %v57, label %b62, label %b70

b70:                                              ; preds = %b61
  %v71 = and i64 %v56, 15
  %v72 = getelementptr inbounds i32, ptr @g1, i64 %v71
  store i32 %c66, ptr %v72, align 4
  %v73 = add i32 %c66, %c66
  %v74 = and i64 -9223372036854775808, 63
  %v75 = lshr i64 %i63, %v74
  %v76 = add i64 %i63, 1
  %v77 = icmp ult i64 %v76, 31
  br i1 %v77, label %b61, label %b62

b62:                                              ; preds = %b70, %b61
  %v78 = phi i8 [ %c65, %b61 ], [ %c65, %b70 ]
  %v79 = phi i64 [ %c64, %b61 ], [ %i63, %b70 ]
  %v80 = sext i64 %v79 to i128
  %v81 = sext i1 %v57 to i48
  %v82 = or i48 1, %v81
  %v83 = call i32 @llvm.abs.i32(i32 -1, i1 false)
  %v84 = and i64 %v79, 3
  %v85 = getelementptr inbounds i64, ptr @g2, i64 %v84
  store i64 %v79, ptr %v85, align 8
  br label %b60

b59:                                              ; preds = %entry
  %v86 = and i64 %v56, 63
  %v87 = getelementptr inbounds i32, ptr @g3, i64 %v86
  %v88 = load i32, ptr %v87, align 4
  %v89 = add i1 %v57, %v57
  br label %b60

b60:                                              ; preds = %b59, %b62
  %v90 = phi i48 [ %v82, %b62 ], [ 140737488355327, %b59 ]
  %v91 = phi i32 [ %v83, %b62 ], [ %v88, %b59 ]
  %v92 = phi i32 [ %v83, %b62 ], [ %v88, %b59 ]
  %v93 = and i64 %v56, 63
  %v94 = ashr i64 %v56, %v93
  %v95 = sext i32 %v91 to i63
  %v96 = add i63 %v95, %v95
  %v97 = call i7 @llvm.smin.i7(i7 1, i7 63)
  %v98 = and i64 %v94, 15
  %v99 = getelementptr inbounds i32, ptr @g1, i64 %v98
  store i32 %v92, ptr %v99, align 4
  call void @llvm.memset.p0.i64(ptr @g3, i8 127, i64 41, i1 false)
  %v100 = and i64 %v94, 15
  %v101 = getelementptr inbounds i32, ptr @g1, i64 %v100
  %v102 = load i32, ptr %v101, align 4
  %v103 = zext i7 %v97 to i24
  %v104 = lshr i24 %v103, 2
  %v105 = lshr i24 %v103, 2
  %v106 = add nuw nsw i24 %v104, %v105
  %v107 = sub nsw i24 %v104, %v105
  %v108 = and i64 %v56, 15
  %v109 = getelementptr inbounds i32, ptr @g1, i64 %v108
  store i32 %v102, ptr %v109, align 4
  %v110 = add i64 -1, %v94
  %v111 = icmp eq i1 false, %v57
  %v112 = lshr i64 %v110, 2
  %v113 = lshr i64 %v56, 2
  %v114 = add nsw i64 %v112, %v113
  %v115 = sub nsw i64 %v112, %v113
  %v116 = trunc i64 %v115 to i32
  %v117 = add i32 %v116, %v91
  %v118 = zext i64 %v94 to i128
  %v119 = sub i128 %v118, %v118
  %v120 = sub i128 %v118, %v118
  %v121 = icmp slt i64 %v114, %v114
  %v122 = and i64 %v115, %v110
  br i1 %v57, label %b123, label %b124

b123:                                             ; preds = %b60
  %v126 = add i64 %v115, %v114
  %v127 = sext i7 %v97 to i33
  %v128 = and i33 %v127, 31
  %v129 = ashr i33 %v127, %v128
  br i1 %v57, label %b130, label %b132

b130:                                             ; preds = %b123
  %v133 = trunc i32 %v102 to i17
  %v134 = and i17 %v133, %v133
  br label %b132

b132:                                             ; preds = %b130, %b123
  %v135 = phi i17 [ -16259, %b123 ], [ %v134, %b130 ]
  %v136 = phi i17 [ -29005, %b123 ], [ %v133, %b130 ]
  %v137 = phi i17 [ -65536, %b123 ], [ %v133, %b130 ]
  %v138 = and i64 %v115, 63
  %v139 = getelementptr inbounds i32, ptr @g3, i64 %v138
  %v140 = load i32, ptr %v139, align 4
  store i64 %v122, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 2), align 8
  br label %b125

b124:                                             ; preds = %b60
  %v141 = call i32 @f0(i8 2, i64 64, i32 %v117, i64 -116320840039143633, i32 %v102, i16 32767)
  %v142 = icmp slt i32 1, %v117
  %v143 = select i1 %v142, i32 %v116, i32 %v117
  br label %b125

b125:                                             ; preds = %b124, %b132
  %v144 = phi i32 [ %v117, %b132 ], [ %v141, %b124 ]
  %v145 = phi i33 [ %v129, %b132 ], [ 268435456, %b124 ]
  %v146 = phi i33 [ %v129, %b132 ], [ 945645417, %b124 ]
  %v147 = zext i7 %v97 to i17
  %v148 = add i17 8, %v147
  %v149 = zext i32 %v144 to i64
  %v150 = icmp ult i32 %v144, %v117
  %v151 = and i64 %v149, 63
  %v152 = getelementptr inbounds i33, ptr @g0, i64 %v151
  store i33 %v146, ptr %v152, align 8
  %v153 = trunc i64 %v114 to i8
  %v154 = call i32 @f0(i8 %v153, i64 %v114, i32 %v144, i64 %v149, i32 %v92, i16 -17153)
  %v155 = trunc i24 %v107 to i16
  %v156 = call i32 @f0(i8 %v153, i64 %v115, i32 %v144, i64 137438953472, i32 %v117, i16 %v155)
  %v157 = add i16 %v155, %v155
  %v158 = call i8 @llvm.abs.i8(i8 %v153, i1 false)
  %v159 = or i64 %v115, %v122
  call void @llvm.memset.p0.i64(ptr @g2, i8 8, i64 25, i1 false)
  %v160 = call i64 @llvm.bswap.i64(i64 %v149)
  %v161 = mul i64 %v159, %v159
  %v162 = and i64 %v94, 15
  %v163 = getelementptr inbounds i32, ptr @g1, i64 %v162
  %v164 = load i32, ptr %v163, align 4
  %v165 = and i16 %v157, %v157
  %v166 = sub i48 %v90, %v90
  %v167 = or i32 %v164, 1
  %v168 = lshr i32 -1, 1
  %v169 = sdiv i32 %v168, %v167
  %v170 = add i33 %v146, 1
  %v171 = call i64 @llvm.usub.sat.i64(i64 %v159, i64 -1)
  br label %b172

b172:                                             ; preds = %b179, %b125
  %i174 = phi i8 [ 0, %b125 ], [ %v186, %b179 ]
  %c175 = phi i1 [ %v121, %b125 ], [ %c175, %b179 ]
  %v176 = call i1 @llvm.fshr.i1(i1 %v150, i1 %c175, i1 %v111)
  br i1 %c175, label %b177, label %b179

b177:                                             ; preds = %b172
  %v180 = sub i64 %v171, %v161
  %v181 = xor i32 %v156, %v156
  %v182 = call i16 @llvm.bswap.i16(i16 %v155)
  %v183 = icmp ne i32 %v181, %v144
  %v184 = select i1 %v183, i64 %v171, i64 %v161
  br label %b179

b179:                                             ; preds = %b177, %b172
  %v185 = phi i32 [ %v169, %b172 ], [ %v169, %b177 ]
  %v186 = add i8 %i174, 2
  %v187 = icmp ult i8 %v186, 2
  br i1 %v187, label %b172, label %b173

b173:                                             ; preds = %b179
  %v188 = phi i1 [ %v150, %b179 ]
  %v189 = call i32 @llvm.abs.i32(i32 %v169, i1 false)
  %v190 = or i32 %v164, 1
  %v191 = udiv i32 %v189, %v190
  %v192 = and i64 %v161, 3
  %v193 = getelementptr inbounds i64, ptr @g2, i64 %v192
  store i64 %v149, ptr %v193, align 8
  %v194 = icmp sgt i8 %v158, %v153
  %v195 = select i1 %v194, i8 %v153, i8 %v158
  %v196 = and i64 4459459510833464014, 6564766506794823700
  br i1 %v194, label %b197, label %b198

b197:                                             ; preds = %b173
  store i64 %v171, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 3), align 8
  br label %b199

b198:                                             ; preds = %b173
  br label %b199

b199:                                             ; preds = %b198, %b197
  %v200 = phi i32 [ %v169, %b197 ], [ %v191, %b198 ]
  %v201 = phi i32 [ %v189, %b197 ], [ %v169, %b198 ]
  %v202 = phi i32 [ %v191, %b197 ], [ %v189, %b198 ]
  ret i16 %v155
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i7 @llvm.smin.i7(i7, i7) #0

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.abs.i8(i8, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.fshr.i1(i1, i1, i1) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bswap.i16(i16) #0

define i32 @f2() {
entry:
  %v203 = and i33 -1, 31
  %v204 = shl i33 2, %v203
  %v205 = zext i33 %v204 to i64
  %v206 = and i64 %v205, 63
  %v207 = getelementptr inbounds i32, ptr @g3, i64 %v206
  %v208 = trunc i64 %v205 to i32
  store i32 %v208, ptr %v207, align 4
  %v209 = sub i32 %v208, %v208
  %v210 = load i64, ptr @g2, align 8
  store i32 %v208, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 45), align 4
  %v211 = icmp ult i32 -2147483648, %v209
  %v212 = select i1 %v211, i32 %v208, i32 %v209
  %v213 = trunc i64 %v205 to i16
  %v214 = sub i64 %v210, %v210
  %v215 = trunc i33 %v204 to i8
  %v216 = sub i8 1, %v215
  %v217 = and i64 %v205, 63
  %v218 = getelementptr inbounds i33, ptr @g0, i64 %v217
  store i33 %v204, ptr %v218, align 8
  %v219 = and i16 %v213, 15
  %v220 = lshr i16 1, %v219
  %v221 = or i64 %v210, 1
  %v222 = lshr i64 %v214, 1
  %v223 = srem i64 %v222, %v221
  %v224 = icmp ne i1 %v211, %v211
  %v225 = lshr i128 9223372036854775807, 1
  %v226 = srem i128 %v225, 9007199254740992
  %v227 = and i64 %v214, %v210
  store i32 %v209, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 9), align 4
  %v228 = and i64 %v205, 63
  %v229 = getelementptr inbounds i33, ptr @g0, i64 %v228
  %v230 = load i33, ptr %v229, align 8
  store i64 %v223, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 2), align 8
  switch i32 %v212, label %b232 [
    i32 10, label %b233
    i32 12, label %b233
    i32 5, label %b233
    i32 4, label %b233
    i32 14, label %b233
    i32 6, label %b233
  ]

b233:                                             ; preds = %entry, %entry, %entry, %entry, %entry, %entry
  %v234 = icmp ule i8 %v216, %v216
  %v235 = select i1 %v234, i64 %v223, i64 %v227
  br label %b231

b232:                                             ; preds = %entry
  %v236 = call i32 @f0(i8 %v215, i64 %v214, i32 %v212, i64 %v210, i32 %v212, i16 %v213)
  %v237 = call i16 @f1()
  %v238 = and i1 %v224, false
  %v239 = lshr i1 %v224, %v238
  br label %b231

b231:                                             ; preds = %b232, %b233
  %v240 = phi i64 [ %v223, %b233 ], [ %v227, %b232 ]
  %v241 = phi i1 [ %v224, %b233 ], [ %v211, %b232 ]
  %v242 = call i64 @llvm.ctpop.i64(i64 %v223)
  %v243 = mul i64 %v242, %v210
  %v244 = and i16 %v220, 15
  switch i16 %v244, label %b246 [
    i16 13, label %b247
    i16 8, label %b248
  ]

b247:                                             ; preds = %b231
  %v250 = icmp sge i17 -65536, -65536
  %v251 = trunc i64 %v205 to i17
  %v252 = select i1 %v250, i17 %v251, i17 %v251
  %v253 = and i32 %v212, 15
  switch i32 %v253, label %b255 [
    i32 0, label %b256
    i32 1, label %b257
  ]

b256:                                             ; preds = %b247
  %v260 = sub i128 %v226, %v226
  %v261 = call i64 @llvm.ctlz.i64(i64 %v227, i1 false)
  br label %b254

b257:                                             ; preds = %b247
  %v262 = call i128 @llvm.umin.i128(i128 %v226, i128 %v226)
  %v263 = and i64 %v227, 63
  %v264 = getelementptr inbounds i32, ptr @g3, i64 %v263
  %v265 = load i32, ptr %v264, align 4
  br label %b254

b255:                                             ; preds = %b247
  %v266 = and i8 %v216, %v216
  br label %b254

b254:                                             ; preds = %b255, %b257, %b256
  %v267 = phi i128 [ %v226, %b256 ], [ 1590340253126666612, %b257 ], [ %v226, %b255 ]
  %v268 = phi i128 [ %v260, %b256 ], [ %v262, %b257 ], [ %v226, %b255 ]
  %v269 = phi i128 [ %v260, %b256 ], [ %v262, %b257 ], [ %v226, %b255 ]
  br label %b245

b248:                                             ; preds = %b231
  %v270 = call i33 @llvm.smin.i33(i33 %v204, i33 %v204)
  %v271 = call i8 @llvm.smin.i8(i8 %v216, i8 0)
  br label %b245

b246:                                             ; preds = %b231
  %v272 = trunc i64 %v205 to i17
  %v273 = icmp sgt i17 -1, %v272
  %v274 = select i1 %v273, i17 %v272, i17 %v272
  %v275 = call i32 @llvm.ctpop.i32(i32 %v209)
  br i1 %v211, label %b276, label %b277

b276:                                             ; preds = %b246
  %v279 = sub i32 %v208, %v212
  %v280 = and i16 %v220, 15
  %v281 = shl i16 %v220, %v280
  %v282 = mul i64 %v240, %v242
  br i1 %v211, label %b283, label %b284

b283:                                             ; preds = %b276
  %v286 = trunc i64 %v282 to i24
  %v287 = and i24 8163171, %v286
  %v288 = trunc i16 %v281 to i7
  %v289 = mul i7 1, %v288
  %v290 = sext i1 %v211 to i48
  %v291 = sub i48 %v290, %v290
  %v292 = and i16 27367, 15
  %v293 = shl i16 %v213, %v292
  %v294 = or i32 %v275, 1
  %v295 = lshr i32 %v212, 1
  %v296 = srem i32 %v295, %v294
  br label %b285

b284:                                             ; preds = %b276
  %v297 = and i64 %v243, 63
  %v298 = getelementptr inbounds i33, ptr @g0, i64 %v297
  %v299 = load i33, ptr %v298, align 8
  %v300 = icmp ule i32 %v212, 8192
  %v301 = select i1 %v300, i32 %v209, i32 %v209
  %v302 = trunc i64 %v227 to i7
  %v303 = icmp eq i7 %v302, 1
  br i1 %v241, label %b304, label %b305

b304:                                             ; preds = %b284
  %v307 = call i16 @f1()
  %v308 = trunc i64 %v210 to i24
  %v309 = mul i24 %v308, 8388607
  %v310 = and i64 %v282, 63
  %v311 = getelementptr inbounds i33, ptr @g0, i64 %v310
  %v312 = load i33, ptr %v311, align 8
  %v313 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 53), align 4
  br label %b306

b305:                                             ; preds = %b284
  %v314 = lshr i16 %v281, 2
  %v315 = lshr i16 %v213, 2
  %v316 = add nsw i16 %v314, %v315
  %v317 = sub nsw i16 %v314, %v315
  %v318 = lshr i32 %v279, 2
  %v319 = lshr i32 %v279, 2
  %v320 = add nuw nsw i32 %v318, %v319
  %v321 = sub nsw i32 %v318, %v319
  br label %b306

b306:                                             ; preds = %b305, %b304
  %v322 = phi i33 [ %v230, %b304 ], [ %v299, %b305 ]
  br label %b285

b285:                                             ; preds = %b306, %b283
  %v323 = phi i48 [ %v290, %b283 ], [ -1, %b306 ]
  %v324 = phi i7 [ %v289, %b283 ], [ %v302, %b306 ]
  br label %b278

b277:                                             ; preds = %b246
  br label %b278

b278:                                             ; preds = %b277, %b285
  %v325 = phi i64 [ %v243, %b285 ], [ %v240, %b277 ]
  %v326 = phi i16 [ %v213, %b285 ], [ %v213, %b277 ]
  %v327 = phi i64 [ -9223372036854775808, %b285 ], [ %v242, %b277 ]
  br label %b245

b245:                                             ; preds = %b278, %b248, %b254
  %v328 = phi i128 [ %v269, %b254 ], [ %v226, %b248 ], [ 8388608, %b278 ]
  %v329 = phi i17 [ %v252, %b254 ], [ 31540, %b248 ], [ %v274, %b278 ]
  ret i32 %v208
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #0

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.umin.i128(i128, i128) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i33 @llvm.smin.i33(i33, i33) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.smin.i8(i8, i8) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #0

; Function Attrs: noinline
define i64 @f4(i48 %p0, i33 %p1, i128 %p2, i64 %p3) #4 {
entry:
  %v513 = trunc i48 %p0 to i8
  %v514 = and i8 %v513, 7
  %v515 = shl i8 %v513, %v514
  %v516 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 1), align 8
  %v517 = trunc i48 %p0 to i32
  %v518 = mul i32 %v517, %v517
  switch i8 %v513, label %b520 [
    i8 4, label %b521
    i8 9, label %b522
    i8 11, label %b523
    i8 13, label %b524
    i8 1, label %b521
    i8 15, label %b522
  ]

b521:                                             ; preds = %entry, %entry
  %v525 = trunc i64 %p3 to i16
  %v526 = zext i16 %v525 to i64
  %v527 = and i64 %v526, 15
  %v528 = getelementptr inbounds i32, ptr @g1, i64 %v527
  store i32 %v518, ptr %v528, align 4
  br label %b519

b522:                                             ; preds = %entry, %entry
  %v529 = trunc i32 %v518 to i16
  %v530 = icmp sle i16 %v529, %v529
  %v531 = select i1 %v530, i16 %v529, i16 %v529
  %v532 = sext i48 %p0 to i63
  %v533 = icmp slt i63 %v532, %v532
  br label %b519

b523:                                             ; preds = %entry
  %v534 = sub i32 %v517, -432720763
  br label %b519

b524:                                             ; preds = %entry
  %v535 = zext i8 %v513 to i16
  %v536 = mul i16 %v535, %v535
  br label %b519

b520:                                             ; preds = %entry
  %v537 = trunc i64 %v516 to i1
  %v538 = sub i1 %v537, true
  %v539 = and i1 false, false
  %v540 = lshr i1 %v538, %v539
  br label %b519

b519:                                             ; preds = %b520, %b524, %b523, %b522, %b521
  %v541 = phi i16 [ %v525, %b521 ], [ %v529, %b522 ], [ -1, %b523 ], [ %v536, %b524 ], [ 0, %b520 ]
  %v542 = phi i64 [ %v516, %b521 ], [ %p3, %b522 ], [ %p3, %b523 ], [ %p3, %b524 ], [ %v516, %b520 ]
  %v543 = and i64 %v516, 3
  %v544 = getelementptr inbounds i64, ptr @g2, i64 %v543
  %v545 = load i64, ptr %v544, align 8
  %v546 = call i64 @llvm.sadd.sat.i64(i64 %p3, i64 %p3)
  %v547 = call i64 @llvm.umax.i64(i64 %v546, i64 %v542)
  %v548 = call i32 @llvm.bswap.i32(i32 %v517)
  %v549 = trunc i64 %v542 to i1
  br i1 %v549, label %b550, label %b551

b550:                                             ; preds = %b519
  %v553 = call i32 @llvm.umax.i32(i32 %v517, i32 3)
  %v554 = add i16 %v541, %v541
  %v555 = sub i8 %v513, %v513
  br label %b552

b551:                                             ; preds = %b519
  %v556 = sub i64 %v546, %v547
  br label %b552

b552:                                             ; preds = %b551, %b550
  %v557 = phi i16 [ %v541, %b550 ], [ %v541, %b551 ]
  %v558 = phi i16 [ %v554, %b550 ], [ %v541, %b551 ]
  %v559 = phi i32 [ %v518, %b550 ], [ %v518, %b551 ]
  %v560 = and i32 %v548, 31
  %v561 = shl i32 %v517, %v560
  %v562 = trunc i32 %v548 to i24
  %v563 = icmp slt i24 8388607, %v562
  %v566 = trunc i33 %p1 to i7
  br label %b564

b564:                                             ; preds = %b575, %b552
  %i567 = phi i64 [ 0, %b552 ], [ %v664, %b575 ]
  %c568 = phi i16 [ %v557, %b552 ], [ %v541, %b575 ]
  %c569 = phi i32 [ %v517, %b552 ], [ %v651, %b575 ]
  %c570 = phi i64 [ %v542, %b552 ], [ %v516, %b575 ]
  %c571 = phi i7 [ %v566, %b552 ], [ %c571, %b575 ]
  %v572 = and i64 %v547, 63
  %v573 = getelementptr inbounds i32, ptr @g3, i64 %v572
  store i32 %v559, ptr %v573, align 4
  br label %b574

b574:                                             ; preds = %b616, %b564
  %i576 = phi i8 [ 0, %b564 ], [ %v649, %b616 ]
  %c577 = phi i32 [ %v548, %b564 ], [ %v517, %b616 ]
  %c578 = phi i64 [ %i567, %b564 ], [ %c578, %b616 ]
  %c579 = phi i16 [ %v557, %b564 ], [ %v557, %b616 ]
  %v580 = sub i64 %c570, %p3
  %v581 = call i64 @llvm.umax.i64(i64 %v545, i64 %c570)
  switch i32 %c577, label %b583 [
    i32 6, label %b584
    i32 5, label %b584
    i32 0, label %b584
    i32 14, label %b584
    i32 2, label %b584
  ]

b584:                                             ; preds = %b574, %b574, %b574, %b574, %b574
  %v585 = trunc i64 %c578 to i63
  %v586 = or i63 %v585, 1
  %v587 = udiv i63 %v585, %v586
  br label %b582

b583:                                             ; preds = %b574
  %v588 = and i32 %v561, 31
  %v589 = lshr i32 %v561, %v588
  store i32 0, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 4), align 4
  %v590 = add i32 %c569, %c569
  br label %b582

b582:                                             ; preds = %b583, %b584
  %v591 = phi i63 [ %v585, %b584 ], [ 3, %b583 ]
  br i1 %v563, label %b592, label %b593

b592:                                             ; preds = %b582
  %v595 = and i64 %v581, 3
  %v596 = getelementptr inbounds i64, ptr @g2, i64 %v595
  %v597 = load i64, ptr %v596, align 8
  %v598 = add i63 %v591, %v591
  %v599 = and i64 %v597, 15
  %v600 = getelementptr inbounds i32, ptr @g1, i64 %v599
  store i32 %c577, ptr %v600, align 4
  br label %b594

b593:                                             ; preds = %b582
  %v601 = and i32 %v517, 31
  %v602 = shl i32 %v548, %v601
  br i1 %v563, label %b603, label %b605

b603:                                             ; preds = %b593
  %v606 = or i32 %v559, %v602
  %v607 = or i64 %p3, 1
  %v608 = lshr i64 %v545, 1
  %v609 = srem i64 %v608, %v607
  br label %b605

b605:                                             ; preds = %b603, %b593
  %v610 = phi i64 [ 72057594037927936, %b593 ], [ %v581, %b603 ]
  br label %b594

b594:                                             ; preds = %b605, %b592
  %v611 = phi i63 [ %v591, %b592 ], [ %v591, %b605 ]
  %v612 = icmp ugt i1 %v549, %v549
  %v613 = select i1 %v612, i1 %v612, i1 %v563
  br i1 %v563, label %b614, label %b615

b614:                                             ; preds = %b594
  %v617 = and i64 %c578, 63
  %v618 = getelementptr inbounds i32, ptr @g3, i64 %v617
  store i32 %v561, ptr %v618, align 4
  %v619 = sub i32 %v561, %c577
  br i1 %v612, label %b620, label %b621

b620:                                             ; preds = %b614
  %v623 = mul i64 %v580, %v580
  %v624 = or i64 -1, 1
  %v625 = urem i64 %v581, %v624
  %v626 = and i64 %v623, 9223372036854775807
  %v627 = or i64 %v516, %v623
  %v628 = and i64 -9223372036854775808, 15
  %v629 = getelementptr inbounds i32, ptr @g1, i64 %v628
  %v630 = load i32, ptr %v629, align 4
  br label %b622

b621:                                             ; preds = %b614
  %v631 = mul i64 %v516, %c578
  %v632 = trunc i128 %p2 to i1
  %v633 = call i32 @f0(i8 %i576, i64 %v516, i32 %v561, i64 %v631, i32 %c569, i16 %c568)
  %v634 = and i32 %v548, -1
  %v635 = sext i8 %v513 to i17
  %v636 = mul i17 %v635, %v635
  br label %b622

b622:                                             ; preds = %b621, %b620
  %v637 = phi i64 [ %v625, %b620 ], [ %v580, %b621 ]
  br label %b616

b615:                                             ; preds = %b594
  %v638 = sext i8 %i576 to i64
  %v639 = sub i32 %c569, %c569
  %v640 = trunc i63 %v591 to i17
  %v641 = and i17 %v640, 15
  %v642 = shl i17 1, %v641
  %v643 = icmp ule i1 %v613, %v563
  %v644 = select i1 %v643, i8 %v513, i8 %v515
  %v645 = add i128 %p2, %p2
  br label %b616

b616:                                             ; preds = %b615, %b622
  %v646 = phi i64 [ %v581, %b622 ], [ %v580, %b615 ]
  %v647 = phi i32 [ %c577, %b622 ], [ %c569, %b615 ]
  %v648 = phi i32 [ %c577, %b622 ], [ %c577, %b615 ]
  %v649 = add i8 %i576, 3
  %v650 = icmp ult i8 %v649, 21
  br i1 %v650, label %b574, label %b575

b575:                                             ; preds = %b616
  %v651 = phi i32 [ %v647, %b616 ]
  %v652 = phi i64 [ %v580, %b616 ]
  %v653 = and i64 %i567, 63
  %v654 = getelementptr inbounds i33, ptr @g0, i64 %v653
  %v655 = load i33, ptr %v654, align 8
  %v656 = add i32 %v561, %v651
  %v657 = xor i1 %v563, false
  %v658 = and i64 %c570, 3
  %v659 = getelementptr inbounds i64, ptr @g2, i64 %v658
  store i64 %v652, ptr %v659, align 8
  %v660 = and i32 %v561, 31
  %v661 = shl i32 %c569, %v660
  %v662 = icmp uge i33 %p1, 2689782498
  %v663 = select i1 %v662, i33 %p1, i33 %p1
  %v664 = add i64 %i567, 2
  %v665 = icmp ult i64 %v664, 20
  br i1 %v665, label %b564, label %b565

b565:                                             ; preds = %b575
  %v666 = phi i32 [ %v661, %b575 ]
  %v667 = or i32 %v517, 1
  %v668 = lshr i32 %v548, 1
  %v669 = sdiv i32 %v668, %v667
  %v670 = and i64 %v545, 15
  %v671 = getelementptr inbounds i32, ptr @g1, i64 %v670
  %v672 = load i32, ptr %v671, align 4
  %v673 = lshr i32 %v669, 2
  %v674 = lshr i32 67108864, 2
  %v675 = add nuw nsw i32 %v673, %v674
  %v676 = sub nsw i32 %v673, %v674
  %v677 = icmp slt i128 %p2, %p2
  %v678 = select i1 %v677, i128 %p2, i128 %p2
  %v679 = add i8 %v513, %v513
  %v680 = and i64 %v546, 63
  %v681 = shl i64 %v542, %v680
  %v682 = call i32 @llvm.smin.i32(i32 %v559, i32 %v666)
  %v683 = add i64 %v681, %v547
  %v684 = trunc i32 %v682 to i1
  %v685 = and i32 %v672, 31
  %v686 = lshr i32 %v675, %v685
  %v687 = call i24 @llvm.umax.i24(i24 %v562, i24 %v562)
  %v688 = icmp eq i8 %v515, %v679
  %v689 = select i1 %v688, i32 %v682, i32 %v561
  %v690 = and i64 %v681, 3
  %v691 = getelementptr inbounds i64, ptr @g2, i64 %v690
  %v692 = load i64, ptr %v691, align 8
  %v693 = and i64 %v681, 3
  %v694 = getelementptr inbounds i64, ptr @g2, i64 %v693
  %v695 = load i64, ptr %v694, align 8
  %v696 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 6), align 4
  %v697 = trunc i64 %v692 to i32
  %v698 = add i64 %v681, -1
  %v699 = call i64 @llvm.usub.sat.i64(i64 %v698, i64 %v698)
  %v700 = and i32 134217728, %v689
  %v701 = or i64 9223372036854775807, %v547
  %v702 = sub i64 %v542, %v683
  %v703 = xor i128 -9223372036854775808, %p2
  %v704 = and i64 %v698, 63
  %v705 = getelementptr inbounds i33, ptr @g0, i64 %v704
  store i33 -1, ptr %v705, align 8
  %v706 = icmp ne i64 %v692, 3
  %v707 = select i1 %v706, i64 %v699, i64 %v542
  ret i64 %v701
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.sadd.sat.i64(i64, i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i24 @llvm.umax.i24(i24, i24) #0

define i8 @f5(i16 %p0, i128 %p1, i32 %p2, i32 %p3, i1 %p4, i64 %p5, i1 %p6) {
entry:
  br i1 %p6, label %b708, label %b709

b708:                                             ; preds = %entry
  %v711 = add i1 %p4, %p4
  %v712 = and i64 %p5, 63
  %v713 = ashr i64 %p5, %v712
  br label %b710

b709:                                             ; preds = %entry
  %v714 = trunc i64 %p5 to i48
  %v715 = and i64 %p5, 63
  %v716 = getelementptr inbounds i33, ptr @g0, i64 %v715
  %v717 = load i33, ptr %v716, align 8
  %v718 = and i64 9223372036854775807, 63
  %v719 = getelementptr inbounds i33, ptr @g0, i64 %v718
  store i33 %v717, ptr %v719, align 8
  %v720 = and i64 2, 15
  %v721 = getelementptr inbounds i32, ptr @g1, i64 %v720
  %v722 = load i32, ptr %v721, align 4
  %v723 = add i64 %p5, %p5
  br label %b710

b710:                                             ; preds = %b709, %b708
  %v724 = phi i1 [ %p4, %b708 ], [ %p6, %b709 ]
  %v725 = add i32 %p2, %p2
  %v726 = zext i1 %p6 to i7
  %v727 = or i7 %v726, %v726
  %v728 = add i16 %p0, %p0
  br i1 %p6, label %b729, label %b731

b729:                                             ; preds = %b710
  %v732 = add i16 6507, %v728
  %v733 = mul i32 %p3, %p3
  %v734 = and i1 %p6, %p6
  %v735 = mul i32 2147483647, %v725
  br label %b731

b731:                                             ; preds = %b729, %b710
  %v736 = phi i32 [ %p3, %b710 ], [ %v733, %b729 ]
  %v737 = phi i16 [ %p0, %b710 ], [ %v732, %b729 ]
  %v738 = call i64 @llvm.ctlz.i64(i64 %p5, i1 false)
  %v739 = and i16 %v737, 15
  switch i16 %v739, label %b741 [
    i16 15, label %b742
    i16 7, label %b743
    i16 6, label %b744
    i16 0, label %b745
  ]

b742:                                             ; preds = %b731
  br i1 %p6, label %b746, label %b747

b746:                                             ; preds = %b742
  %v749 = and i64 %v738, 63
  %v750 = getelementptr inbounds i32, ptr @g3, i64 %v749
  store i32 %v736, ptr %v750, align 4
  br label %b748

b747:                                             ; preds = %b742
  br i1 %p4, label %b751, label %b752

b751:                                             ; preds = %b747
  %v754 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 55), align 8
  %v755 = or i128 %p1, 1
  %v756 = lshr i128 %p1, 1
  %v757 = sdiv i128 %v756, %v755
  %v758 = call i32 @llvm.ctpop.i32(i32 %v736)
  br label %b753

b752:                                             ; preds = %b747
  %v759 = and i32 %p2, 31
  %v760 = shl i32 %p3, %v759
  %v761 = and i64 %p5, 63
  %v762 = getelementptr inbounds i33, ptr @g0, i64 %v761
  %v763 = trunc i128 %p1 to i33
  store i33 %v763, ptr %v762, align 8
  %v764 = and i64 %p5, 3
  %v765 = getelementptr inbounds i64, ptr @g2, i64 %v764
  store i64 %p5, ptr %v765, align 8
  %v766 = icmp slt i1 %p6, %p4
  %v767 = select i1 %v766, i64 -1, i64 %v738
  br label %b753

b753:                                             ; preds = %b752, %b751
  %v768 = phi i32 [ %v736, %b751 ], [ %v736, %b752 ]
  %v769 = phi i32 [ %v736, %b751 ], [ %v760, %b752 ]
  %v770 = phi i128 [ %p1, %b751 ], [ %p1, %b752 ]
  %v771 = lshr i64 %p5, 2
  %v772 = lshr i64 %p5, 2
  %v773 = add nuw i64 %v771, %v772
  %v774 = sub nsw i64 %v771, %v772
  %v775 = icmp ule i64 %v773, %v773
  %v776 = select i1 %v775, i1 %p4, i1 %v775
  %v777 = trunc i128 %p1 to i32
  %v778 = and i64 %p5, 3
  %v779 = getelementptr inbounds i64, ptr @g2, i64 %v778
  store i64 %v774, ptr %v779, align 8
  br label %b748

b748:                                             ; preds = %b753, %b746
  %v780 = phi i128 [ %p1, %b746 ], [ %p1, %b753 ]
  %v781 = phi i128 [ %p1, %b746 ], [ %v770, %b753 ]
  br label %b740

b743:                                             ; preds = %b731
  %v782 = add i64 %p5, %v738
  br label %b740

b744:                                             ; preds = %b731
  %v783 = call i16 @llvm.abs.i16(i16 %v728, i1 false)
  %v784 = icmp sle i64 %p5, %p5
  %v785 = select i1 %v784, i64 %p5, i64 %p5
  %v786 = mul i17 3, 2
  br label %b740

b745:                                             ; preds = %b731
  %v787 = or i64 %p5, 1
  %v788 = lshr i64 %v738, 1
  %v789 = sdiv i64 %v788, %v787
  %v790 = icmp sge i8 -128, 64
  br label %b740

b741:                                             ; preds = %b731
  %v793 = and i64 %v738, 7
  %v794 = or i64 %v793, 1
  %v795 = mul i64 %v794, 3
  br label %b791

b791:                                             ; preds = %b791, %b741
  %i796 = phi i64 [ 0, %b741 ], [ %v804, %b791 ]
  %c797 = phi i128 [ %p1, %b741 ], [ %p1, %b791 ]
  %c798 = phi i8 [ 3, %b741 ], [ %c798, %b791 ]
  %c799 = phi i32 [ %v736, %b741 ], [ %c799, %b791 ]
  %c800 = phi i64 [ %v738, %b741 ], [ %v738, %b791 ]
  %v801 = or i32 %p3, 1
  %v802 = lshr i32 %p3, 1
  %v803 = sdiv i32 %v802, %v801
  %v804 = add i64 %i796, 3
  %v805 = icmp ult i64 %v804, %v795
  br i1 %v805, label %b791, label %b792

b792:                                             ; preds = %b791
  %v806 = phi i8 [ 127, %b791 ]
  %v807 = phi i8 [ %c798, %b791 ]
  br label %b740

b740:                                             ; preds = %b792, %b745, %b744, %b743, %b748
  %v808 = phi i128 [ %p1, %b748 ], [ %p1, %b743 ], [ %p1, %b744 ], [ %p1, %b745 ], [ 9223372036854775807, %b792 ]
  %v809 = sext i7 %v726 to i8
  ret i8 %v809
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.abs.i16(i16, i1 immarg) #3

define i32 @main() {
entry:
  %v810 = call i32 @f0(i8 2, i64 -9223372036854775808, i32 -2147483648, i64 9223372036854775807, i32 2097152, i16 0)
  %v811 = zext i32 %v810 to i64
  %v812 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v813 = mul i64 %v812, 6364136223846793005
  %v814 = xor i64 %v813, %v811
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v814)
  %v815 = call i16 @f1()
  %v816 = zext i16 %v815 to i64
  %v817 = call i64 @llvm.fshl.i64(i64 %v814, i64 %v814, i64 7)
  %v818 = mul i64 %v817, 6364136223846793005
  %v819 = xor i64 %v818, %v816
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v819)
  %v820 = call i32 @f2()
  %v821 = zext i32 %v820 to i64
  %v822 = call i64 @llvm.fshl.i64(i64 %v819, i64 %v819, i64 7)
  %v823 = mul i64 %v822, 6364136223846793005
  %v824 = xor i64 %v823, %v821
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v824)
  %v825 = call i128 @f3(i16 4135)
  %v826 = lshr i128 %v825, 64
  %v827 = trunc i128 %v826 to i64
  %v828 = trunc i128 %v825 to i64
  %v829 = xor i64 %v827, %v828
  %v830 = call i64 @llvm.fshl.i64(i64 %v824, i64 %v824, i64 7)
  %v831 = mul i64 %v830, 6364136223846793005
  %v832 = xor i64 %v831, %v829
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v832)
  %v833 = call i64 @f4(i48 68719476736, i33 -1, i128 -5223322058430256303, i64 -1)
  %v834 = call i64 @llvm.fshl.i64(i64 %v832, i64 %v832, i64 7)
  %v835 = mul i64 %v834, 6364136223846793005
  %v836 = xor i64 %v835, %v833
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v836)
  %v837 = call i64 @f4(i48 2, i33 4294967295, i128 3, i64 8564881617780639464)
  %v838 = call i64 @llvm.fshl.i64(i64 %v836, i64 %v836, i64 7)
  %v839 = mul i64 %v838, 6364136223846793005
  %v840 = xor i64 %v839, %v837
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v840)
  %v841 = call i8 @f5(i16 -1, i128 1, i32 625994869, i32 2147483647, i1 false, i64 -9223372036854775808, i1 true)
  %v842 = zext i8 %v841 to i64
  %v843 = call i64 @llvm.fshl.i64(i64 %v840, i64 %v840, i64 7)
  %v844 = mul i64 %v843, 6364136223846793005
  %v845 = xor i64 %v844, %v842
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v845)
  %v846 = load i33, ptr @g0, align 8
  %v847 = sext i33 %v846 to i64
  %v848 = call i64 @llvm.fshl.i64(i64 %v845, i64 %v845, i64 7)
  %v849 = mul i64 %v848, 6364136223846793005
  %v850 = xor i64 %v849, %v847
  %v851 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 1), align 8
  %v852 = sext i33 %v851 to i64
  %v853 = call i64 @llvm.fshl.i64(i64 %v850, i64 %v850, i64 7)
  %v854 = mul i64 %v853, 6364136223846793005
  %v855 = xor i64 %v854, %v852
  %v856 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 2), align 8
  %v857 = sext i33 %v856 to i64
  %v858 = call i64 @llvm.fshl.i64(i64 %v855, i64 %v855, i64 7)
  %v859 = mul i64 %v858, 6364136223846793005
  %v860 = xor i64 %v859, %v857
  %v861 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 3), align 8
  %v862 = sext i33 %v861 to i64
  %v863 = call i64 @llvm.fshl.i64(i64 %v860, i64 %v860, i64 7)
  %v864 = mul i64 %v863, 6364136223846793005
  %v865 = xor i64 %v864, %v862
  %v866 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 4), align 8
  %v867 = sext i33 %v866 to i64
  %v868 = call i64 @llvm.fshl.i64(i64 %v865, i64 %v865, i64 7)
  %v869 = mul i64 %v868, 6364136223846793005
  %v870 = xor i64 %v869, %v867
  %v871 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 5), align 8
  %v872 = sext i33 %v871 to i64
  %v873 = call i64 @llvm.fshl.i64(i64 %v870, i64 %v870, i64 7)
  %v874 = mul i64 %v873, 6364136223846793005
  %v875 = xor i64 %v874, %v872
  %v876 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 6), align 8
  %v877 = sext i33 %v876 to i64
  %v878 = call i64 @llvm.fshl.i64(i64 %v875, i64 %v875, i64 7)
  %v879 = mul i64 %v878, 6364136223846793005
  %v880 = xor i64 %v879, %v877
  %v881 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 7), align 8
  %v882 = sext i33 %v881 to i64
  %v883 = call i64 @llvm.fshl.i64(i64 %v880, i64 %v880, i64 7)
  %v884 = mul i64 %v883, 6364136223846793005
  %v885 = xor i64 %v884, %v882
  %v886 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 8), align 8
  %v887 = sext i33 %v886 to i64
  %v888 = call i64 @llvm.fshl.i64(i64 %v885, i64 %v885, i64 7)
  %v889 = mul i64 %v888, 6364136223846793005
  %v890 = xor i64 %v889, %v887
  %v891 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 9), align 8
  %v892 = sext i33 %v891 to i64
  %v893 = call i64 @llvm.fshl.i64(i64 %v890, i64 %v890, i64 7)
  %v894 = mul i64 %v893, 6364136223846793005
  %v895 = xor i64 %v894, %v892
  %v896 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 10), align 8
  %v897 = sext i33 %v896 to i64
  %v898 = call i64 @llvm.fshl.i64(i64 %v895, i64 %v895, i64 7)
  %v899 = mul i64 %v898, 6364136223846793005
  %v900 = xor i64 %v899, %v897
  %v901 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 11), align 8
  %v902 = sext i33 %v901 to i64
  %v903 = call i64 @llvm.fshl.i64(i64 %v900, i64 %v900, i64 7)
  %v904 = mul i64 %v903, 6364136223846793005
  %v905 = xor i64 %v904, %v902
  %v906 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 12), align 8
  %v907 = sext i33 %v906 to i64
  %v908 = call i64 @llvm.fshl.i64(i64 %v905, i64 %v905, i64 7)
  %v909 = mul i64 %v908, 6364136223846793005
  %v910 = xor i64 %v909, %v907
  %v911 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 13), align 8
  %v912 = sext i33 %v911 to i64
  %v913 = call i64 @llvm.fshl.i64(i64 %v910, i64 %v910, i64 7)
  %v914 = mul i64 %v913, 6364136223846793005
  %v915 = xor i64 %v914, %v912
  %v916 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 14), align 8
  %v917 = sext i33 %v916 to i64
  %v918 = call i64 @llvm.fshl.i64(i64 %v915, i64 %v915, i64 7)
  %v919 = mul i64 %v918, 6364136223846793005
  %v920 = xor i64 %v919, %v917
  %v921 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 15), align 8
  %v922 = sext i33 %v921 to i64
  %v923 = call i64 @llvm.fshl.i64(i64 %v920, i64 %v920, i64 7)
  %v924 = mul i64 %v923, 6364136223846793005
  %v925 = xor i64 %v924, %v922
  %v926 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 16), align 8
  %v927 = sext i33 %v926 to i64
  %v928 = call i64 @llvm.fshl.i64(i64 %v925, i64 %v925, i64 7)
  %v929 = mul i64 %v928, 6364136223846793005
  %v930 = xor i64 %v929, %v927
  %v931 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 17), align 8
  %v932 = sext i33 %v931 to i64
  %v933 = call i64 @llvm.fshl.i64(i64 %v930, i64 %v930, i64 7)
  %v934 = mul i64 %v933, 6364136223846793005
  %v935 = xor i64 %v934, %v932
  %v936 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 18), align 8
  %v937 = sext i33 %v936 to i64
  %v938 = call i64 @llvm.fshl.i64(i64 %v935, i64 %v935, i64 7)
  %v939 = mul i64 %v938, 6364136223846793005
  %v940 = xor i64 %v939, %v937
  %v941 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 19), align 8
  %v942 = sext i33 %v941 to i64
  %v943 = call i64 @llvm.fshl.i64(i64 %v940, i64 %v940, i64 7)
  %v944 = mul i64 %v943, 6364136223846793005
  %v945 = xor i64 %v944, %v942
  %v946 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 20), align 8
  %v947 = sext i33 %v946 to i64
  %v948 = call i64 @llvm.fshl.i64(i64 %v945, i64 %v945, i64 7)
  %v949 = mul i64 %v948, 6364136223846793005
  %v950 = xor i64 %v949, %v947
  %v951 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 21), align 8
  %v952 = sext i33 %v951 to i64
  %v953 = call i64 @llvm.fshl.i64(i64 %v950, i64 %v950, i64 7)
  %v954 = mul i64 %v953, 6364136223846793005
  %v955 = xor i64 %v954, %v952
  %v956 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 22), align 8
  %v957 = sext i33 %v956 to i64
  %v958 = call i64 @llvm.fshl.i64(i64 %v955, i64 %v955, i64 7)
  %v959 = mul i64 %v958, 6364136223846793005
  %v960 = xor i64 %v959, %v957
  %v961 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 23), align 8
  %v962 = sext i33 %v961 to i64
  %v963 = call i64 @llvm.fshl.i64(i64 %v960, i64 %v960, i64 7)
  %v964 = mul i64 %v963, 6364136223846793005
  %v965 = xor i64 %v964, %v962
  %v966 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 24), align 8
  %v967 = sext i33 %v966 to i64
  %v968 = call i64 @llvm.fshl.i64(i64 %v965, i64 %v965, i64 7)
  %v969 = mul i64 %v968, 6364136223846793005
  %v970 = xor i64 %v969, %v967
  %v971 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 25), align 8
  %v972 = sext i33 %v971 to i64
  %v973 = call i64 @llvm.fshl.i64(i64 %v970, i64 %v970, i64 7)
  %v974 = mul i64 %v973, 6364136223846793005
  %v975 = xor i64 %v974, %v972
  %v976 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 26), align 8
  %v977 = sext i33 %v976 to i64
  %v978 = call i64 @llvm.fshl.i64(i64 %v975, i64 %v975, i64 7)
  %v979 = mul i64 %v978, 6364136223846793005
  %v980 = xor i64 %v979, %v977
  %v981 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 27), align 8
  %v982 = sext i33 %v981 to i64
  %v983 = call i64 @llvm.fshl.i64(i64 %v980, i64 %v980, i64 7)
  %v984 = mul i64 %v983, 6364136223846793005
  %v985 = xor i64 %v984, %v982
  %v986 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 28), align 8
  %v987 = sext i33 %v986 to i64
  %v988 = call i64 @llvm.fshl.i64(i64 %v985, i64 %v985, i64 7)
  %v989 = mul i64 %v988, 6364136223846793005
  %v990 = xor i64 %v989, %v987
  %v991 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 29), align 8
  %v992 = sext i33 %v991 to i64
  %v993 = call i64 @llvm.fshl.i64(i64 %v990, i64 %v990, i64 7)
  %v994 = mul i64 %v993, 6364136223846793005
  %v995 = xor i64 %v994, %v992
  %v996 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 30), align 8
  %v997 = sext i33 %v996 to i64
  %v998 = call i64 @llvm.fshl.i64(i64 %v995, i64 %v995, i64 7)
  %v999 = mul i64 %v998, 6364136223846793005
  %v1000 = xor i64 %v999, %v997
  %v1001 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 31), align 8
  %v1002 = sext i33 %v1001 to i64
  %v1003 = call i64 @llvm.fshl.i64(i64 %v1000, i64 %v1000, i64 7)
  %v1004 = mul i64 %v1003, 6364136223846793005
  %v1005 = xor i64 %v1004, %v1002
  %v1006 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 32), align 8
  %v1007 = sext i33 %v1006 to i64
  %v1008 = call i64 @llvm.fshl.i64(i64 %v1005, i64 %v1005, i64 7)
  %v1009 = mul i64 %v1008, 6364136223846793005
  %v1010 = xor i64 %v1009, %v1007
  %v1011 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 33), align 8
  %v1012 = sext i33 %v1011 to i64
  %v1013 = call i64 @llvm.fshl.i64(i64 %v1010, i64 %v1010, i64 7)
  %v1014 = mul i64 %v1013, 6364136223846793005
  %v1015 = xor i64 %v1014, %v1012
  %v1016 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 34), align 8
  %v1017 = sext i33 %v1016 to i64
  %v1018 = call i64 @llvm.fshl.i64(i64 %v1015, i64 %v1015, i64 7)
  %v1019 = mul i64 %v1018, 6364136223846793005
  %v1020 = xor i64 %v1019, %v1017
  %v1021 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 35), align 8
  %v1022 = sext i33 %v1021 to i64
  %v1023 = call i64 @llvm.fshl.i64(i64 %v1020, i64 %v1020, i64 7)
  %v1024 = mul i64 %v1023, 6364136223846793005
  %v1025 = xor i64 %v1024, %v1022
  %v1026 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 36), align 8
  %v1027 = sext i33 %v1026 to i64
  %v1028 = call i64 @llvm.fshl.i64(i64 %v1025, i64 %v1025, i64 7)
  %v1029 = mul i64 %v1028, 6364136223846793005
  %v1030 = xor i64 %v1029, %v1027
  %v1031 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 37), align 8
  %v1032 = sext i33 %v1031 to i64
  %v1033 = call i64 @llvm.fshl.i64(i64 %v1030, i64 %v1030, i64 7)
  %v1034 = mul i64 %v1033, 6364136223846793005
  %v1035 = xor i64 %v1034, %v1032
  %v1036 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 38), align 8
  %v1037 = sext i33 %v1036 to i64
  %v1038 = call i64 @llvm.fshl.i64(i64 %v1035, i64 %v1035, i64 7)
  %v1039 = mul i64 %v1038, 6364136223846793005
  %v1040 = xor i64 %v1039, %v1037
  %v1041 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 39), align 8
  %v1042 = sext i33 %v1041 to i64
  %v1043 = call i64 @llvm.fshl.i64(i64 %v1040, i64 %v1040, i64 7)
  %v1044 = mul i64 %v1043, 6364136223846793005
  %v1045 = xor i64 %v1044, %v1042
  %v1046 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 40), align 8
  %v1047 = sext i33 %v1046 to i64
  %v1048 = call i64 @llvm.fshl.i64(i64 %v1045, i64 %v1045, i64 7)
  %v1049 = mul i64 %v1048, 6364136223846793005
  %v1050 = xor i64 %v1049, %v1047
  %v1051 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 41), align 8
  %v1052 = sext i33 %v1051 to i64
  %v1053 = call i64 @llvm.fshl.i64(i64 %v1050, i64 %v1050, i64 7)
  %v1054 = mul i64 %v1053, 6364136223846793005
  %v1055 = xor i64 %v1054, %v1052
  %v1056 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 42), align 8
  %v1057 = sext i33 %v1056 to i64
  %v1058 = call i64 @llvm.fshl.i64(i64 %v1055, i64 %v1055, i64 7)
  %v1059 = mul i64 %v1058, 6364136223846793005
  %v1060 = xor i64 %v1059, %v1057
  %v1061 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 43), align 8
  %v1062 = sext i33 %v1061 to i64
  %v1063 = call i64 @llvm.fshl.i64(i64 %v1060, i64 %v1060, i64 7)
  %v1064 = mul i64 %v1063, 6364136223846793005
  %v1065 = xor i64 %v1064, %v1062
  %v1066 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 44), align 8
  %v1067 = sext i33 %v1066 to i64
  %v1068 = call i64 @llvm.fshl.i64(i64 %v1065, i64 %v1065, i64 7)
  %v1069 = mul i64 %v1068, 6364136223846793005
  %v1070 = xor i64 %v1069, %v1067
  %v1071 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 45), align 8
  %v1072 = sext i33 %v1071 to i64
  %v1073 = call i64 @llvm.fshl.i64(i64 %v1070, i64 %v1070, i64 7)
  %v1074 = mul i64 %v1073, 6364136223846793005
  %v1075 = xor i64 %v1074, %v1072
  %v1076 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 46), align 8
  %v1077 = sext i33 %v1076 to i64
  %v1078 = call i64 @llvm.fshl.i64(i64 %v1075, i64 %v1075, i64 7)
  %v1079 = mul i64 %v1078, 6364136223846793005
  %v1080 = xor i64 %v1079, %v1077
  %v1081 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 47), align 8
  %v1082 = sext i33 %v1081 to i64
  %v1083 = call i64 @llvm.fshl.i64(i64 %v1080, i64 %v1080, i64 7)
  %v1084 = mul i64 %v1083, 6364136223846793005
  %v1085 = xor i64 %v1084, %v1082
  %v1086 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 48), align 8
  %v1087 = sext i33 %v1086 to i64
  %v1088 = call i64 @llvm.fshl.i64(i64 %v1085, i64 %v1085, i64 7)
  %v1089 = mul i64 %v1088, 6364136223846793005
  %v1090 = xor i64 %v1089, %v1087
  %v1091 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 49), align 8
  %v1092 = sext i33 %v1091 to i64
  %v1093 = call i64 @llvm.fshl.i64(i64 %v1090, i64 %v1090, i64 7)
  %v1094 = mul i64 %v1093, 6364136223846793005
  %v1095 = xor i64 %v1094, %v1092
  %v1096 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 50), align 8
  %v1097 = sext i33 %v1096 to i64
  %v1098 = call i64 @llvm.fshl.i64(i64 %v1095, i64 %v1095, i64 7)
  %v1099 = mul i64 %v1098, 6364136223846793005
  %v1100 = xor i64 %v1099, %v1097
  %v1101 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 51), align 8
  %v1102 = sext i33 %v1101 to i64
  %v1103 = call i64 @llvm.fshl.i64(i64 %v1100, i64 %v1100, i64 7)
  %v1104 = mul i64 %v1103, 6364136223846793005
  %v1105 = xor i64 %v1104, %v1102
  %v1106 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 52), align 8
  %v1107 = sext i33 %v1106 to i64
  %v1108 = call i64 @llvm.fshl.i64(i64 %v1105, i64 %v1105, i64 7)
  %v1109 = mul i64 %v1108, 6364136223846793005
  %v1110 = xor i64 %v1109, %v1107
  %v1111 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 53), align 8
  %v1112 = sext i33 %v1111 to i64
  %v1113 = call i64 @llvm.fshl.i64(i64 %v1110, i64 %v1110, i64 7)
  %v1114 = mul i64 %v1113, 6364136223846793005
  %v1115 = xor i64 %v1114, %v1112
  %v1116 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 54), align 8
  %v1117 = sext i33 %v1116 to i64
  %v1118 = call i64 @llvm.fshl.i64(i64 %v1115, i64 %v1115, i64 7)
  %v1119 = mul i64 %v1118, 6364136223846793005
  %v1120 = xor i64 %v1119, %v1117
  %v1121 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 55), align 8
  %v1122 = sext i33 %v1121 to i64
  %v1123 = call i64 @llvm.fshl.i64(i64 %v1120, i64 %v1120, i64 7)
  %v1124 = mul i64 %v1123, 6364136223846793005
  %v1125 = xor i64 %v1124, %v1122
  %v1126 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 56), align 8
  %v1127 = sext i33 %v1126 to i64
  %v1128 = call i64 @llvm.fshl.i64(i64 %v1125, i64 %v1125, i64 7)
  %v1129 = mul i64 %v1128, 6364136223846793005
  %v1130 = xor i64 %v1129, %v1127
  %v1131 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 57), align 8
  %v1132 = sext i33 %v1131 to i64
  %v1133 = call i64 @llvm.fshl.i64(i64 %v1130, i64 %v1130, i64 7)
  %v1134 = mul i64 %v1133, 6364136223846793005
  %v1135 = xor i64 %v1134, %v1132
  %v1136 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 58), align 8
  %v1137 = sext i33 %v1136 to i64
  %v1138 = call i64 @llvm.fshl.i64(i64 %v1135, i64 %v1135, i64 7)
  %v1139 = mul i64 %v1138, 6364136223846793005
  %v1140 = xor i64 %v1139, %v1137
  %v1141 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 59), align 8
  %v1142 = sext i33 %v1141 to i64
  %v1143 = call i64 @llvm.fshl.i64(i64 %v1140, i64 %v1140, i64 7)
  %v1144 = mul i64 %v1143, 6364136223846793005
  %v1145 = xor i64 %v1144, %v1142
  %v1146 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 60), align 8
  %v1147 = sext i33 %v1146 to i64
  %v1148 = call i64 @llvm.fshl.i64(i64 %v1145, i64 %v1145, i64 7)
  %v1149 = mul i64 %v1148, 6364136223846793005
  %v1150 = xor i64 %v1149, %v1147
  %v1151 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 61), align 8
  %v1152 = sext i33 %v1151 to i64
  %v1153 = call i64 @llvm.fshl.i64(i64 %v1150, i64 %v1150, i64 7)
  %v1154 = mul i64 %v1153, 6364136223846793005
  %v1155 = xor i64 %v1154, %v1152
  %v1156 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 62), align 8
  %v1157 = sext i33 %v1156 to i64
  %v1158 = call i64 @llvm.fshl.i64(i64 %v1155, i64 %v1155, i64 7)
  %v1159 = mul i64 %v1158, 6364136223846793005
  %v1160 = xor i64 %v1159, %v1157
  %v1161 = load i33, ptr getelementptr inbounds ([64 x i33], ptr @g0, i64 0, i64 63), align 8
  %v1162 = sext i33 %v1161 to i64
  %v1163 = call i64 @llvm.fshl.i64(i64 %v1160, i64 %v1160, i64 7)
  %v1164 = mul i64 %v1163, 6364136223846793005
  %v1165 = xor i64 %v1164, %v1162
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1165)
  %v1166 = load i32, ptr @g1, align 4
  %v1167 = zext i32 %v1166 to i64
  %v1168 = call i64 @llvm.fshl.i64(i64 %v1165, i64 %v1165, i64 7)
  %v1169 = mul i64 %v1168, 6364136223846793005
  %v1170 = xor i64 %v1169, %v1167
  %v1171 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 1), align 4
  %v1172 = zext i32 %v1171 to i64
  %v1173 = call i64 @llvm.fshl.i64(i64 %v1170, i64 %v1170, i64 7)
  %v1174 = mul i64 %v1173, 6364136223846793005
  %v1175 = xor i64 %v1174, %v1172
  %v1176 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 2), align 4
  %v1177 = zext i32 %v1176 to i64
  %v1178 = call i64 @llvm.fshl.i64(i64 %v1175, i64 %v1175, i64 7)
  %v1179 = mul i64 %v1178, 6364136223846793005
  %v1180 = xor i64 %v1179, %v1177
  %v1181 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 3), align 4
  %v1182 = zext i32 %v1181 to i64
  %v1183 = call i64 @llvm.fshl.i64(i64 %v1180, i64 %v1180, i64 7)
  %v1184 = mul i64 %v1183, 6364136223846793005
  %v1185 = xor i64 %v1184, %v1182
  %v1186 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 4), align 4
  %v1187 = zext i32 %v1186 to i64
  %v1188 = call i64 @llvm.fshl.i64(i64 %v1185, i64 %v1185, i64 7)
  %v1189 = mul i64 %v1188, 6364136223846793005
  %v1190 = xor i64 %v1189, %v1187
  %v1191 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 5), align 4
  %v1192 = zext i32 %v1191 to i64
  %v1193 = call i64 @llvm.fshl.i64(i64 %v1190, i64 %v1190, i64 7)
  %v1194 = mul i64 %v1193, 6364136223846793005
  %v1195 = xor i64 %v1194, %v1192
  %v1196 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 6), align 4
  %v1197 = zext i32 %v1196 to i64
  %v1198 = call i64 @llvm.fshl.i64(i64 %v1195, i64 %v1195, i64 7)
  %v1199 = mul i64 %v1198, 6364136223846793005
  %v1200 = xor i64 %v1199, %v1197
  %v1201 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 7), align 4
  %v1202 = zext i32 %v1201 to i64
  %v1203 = call i64 @llvm.fshl.i64(i64 %v1200, i64 %v1200, i64 7)
  %v1204 = mul i64 %v1203, 6364136223846793005
  %v1205 = xor i64 %v1204, %v1202
  %v1206 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 8), align 4
  %v1207 = zext i32 %v1206 to i64
  %v1208 = call i64 @llvm.fshl.i64(i64 %v1205, i64 %v1205, i64 7)
  %v1209 = mul i64 %v1208, 6364136223846793005
  %v1210 = xor i64 %v1209, %v1207
  %v1211 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 9), align 4
  %v1212 = zext i32 %v1211 to i64
  %v1213 = call i64 @llvm.fshl.i64(i64 %v1210, i64 %v1210, i64 7)
  %v1214 = mul i64 %v1213, 6364136223846793005
  %v1215 = xor i64 %v1214, %v1212
  %v1216 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 10), align 4
  %v1217 = zext i32 %v1216 to i64
  %v1218 = call i64 @llvm.fshl.i64(i64 %v1215, i64 %v1215, i64 7)
  %v1219 = mul i64 %v1218, 6364136223846793005
  %v1220 = xor i64 %v1219, %v1217
  %v1221 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 11), align 4
  %v1222 = zext i32 %v1221 to i64
  %v1223 = call i64 @llvm.fshl.i64(i64 %v1220, i64 %v1220, i64 7)
  %v1224 = mul i64 %v1223, 6364136223846793005
  %v1225 = xor i64 %v1224, %v1222
  %v1226 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 12), align 4
  %v1227 = zext i32 %v1226 to i64
  %v1228 = call i64 @llvm.fshl.i64(i64 %v1225, i64 %v1225, i64 7)
  %v1229 = mul i64 %v1228, 6364136223846793005
  %v1230 = xor i64 %v1229, %v1227
  %v1231 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 13), align 4
  %v1232 = zext i32 %v1231 to i64
  %v1233 = call i64 @llvm.fshl.i64(i64 %v1230, i64 %v1230, i64 7)
  %v1234 = mul i64 %v1233, 6364136223846793005
  %v1235 = xor i64 %v1234, %v1232
  %v1236 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 14), align 4
  %v1237 = zext i32 %v1236 to i64
  %v1238 = call i64 @llvm.fshl.i64(i64 %v1235, i64 %v1235, i64 7)
  %v1239 = mul i64 %v1238, 6364136223846793005
  %v1240 = xor i64 %v1239, %v1237
  %v1241 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 15), align 4
  %v1242 = zext i32 %v1241 to i64
  %v1243 = call i64 @llvm.fshl.i64(i64 %v1240, i64 %v1240, i64 7)
  %v1244 = mul i64 %v1243, 6364136223846793005
  %v1245 = xor i64 %v1244, %v1242
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1245)
  %v1246 = load i64, ptr @g2, align 8
  %v1247 = call i64 @llvm.fshl.i64(i64 %v1245, i64 %v1245, i64 7)
  %v1248 = mul i64 %v1247, 6364136223846793005
  %v1249 = xor i64 %v1248, %v1246
  %v1250 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 1), align 8
  %v1251 = call i64 @llvm.fshl.i64(i64 %v1249, i64 %v1249, i64 7)
  %v1252 = mul i64 %v1251, 6364136223846793005
  %v1253 = xor i64 %v1252, %v1250
  %v1254 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 2), align 8
  %v1255 = call i64 @llvm.fshl.i64(i64 %v1253, i64 %v1253, i64 7)
  %v1256 = mul i64 %v1255, 6364136223846793005
  %v1257 = xor i64 %v1256, %v1254
  %v1258 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g2, i64 0, i64 3), align 8
  %v1259 = call i64 @llvm.fshl.i64(i64 %v1257, i64 %v1257, i64 7)
  %v1260 = mul i64 %v1259, 6364136223846793005
  %v1261 = xor i64 %v1260, %v1258
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1261)
  %v1262 = load i32, ptr @g3, align 4
  %v1263 = zext i32 %v1262 to i64
  %v1264 = call i64 @llvm.fshl.i64(i64 %v1261, i64 %v1261, i64 7)
  %v1265 = mul i64 %v1264, 6364136223846793005
  %v1266 = xor i64 %v1265, %v1263
  %v1267 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 1), align 4
  %v1268 = zext i32 %v1267 to i64
  %v1269 = call i64 @llvm.fshl.i64(i64 %v1266, i64 %v1266, i64 7)
  %v1270 = mul i64 %v1269, 6364136223846793005
  %v1271 = xor i64 %v1270, %v1268
  %v1272 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 2), align 4
  %v1273 = zext i32 %v1272 to i64
  %v1274 = call i64 @llvm.fshl.i64(i64 %v1271, i64 %v1271, i64 7)
  %v1275 = mul i64 %v1274, 6364136223846793005
  %v1276 = xor i64 %v1275, %v1273
  %v1277 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 3), align 4
  %v1278 = zext i32 %v1277 to i64
  %v1279 = call i64 @llvm.fshl.i64(i64 %v1276, i64 %v1276, i64 7)
  %v1280 = mul i64 %v1279, 6364136223846793005
  %v1281 = xor i64 %v1280, %v1278
  %v1282 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 4), align 4
  %v1283 = zext i32 %v1282 to i64
  %v1284 = call i64 @llvm.fshl.i64(i64 %v1281, i64 %v1281, i64 7)
  %v1285 = mul i64 %v1284, 6364136223846793005
  %v1286 = xor i64 %v1285, %v1283
  %v1287 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 5), align 4
  %v1288 = zext i32 %v1287 to i64
  %v1289 = call i64 @llvm.fshl.i64(i64 %v1286, i64 %v1286, i64 7)
  %v1290 = mul i64 %v1289, 6364136223846793005
  %v1291 = xor i64 %v1290, %v1288
  %v1292 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 6), align 4
  %v1293 = zext i32 %v1292 to i64
  %v1294 = call i64 @llvm.fshl.i64(i64 %v1291, i64 %v1291, i64 7)
  %v1295 = mul i64 %v1294, 6364136223846793005
  %v1296 = xor i64 %v1295, %v1293
  %v1297 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 7), align 4
  %v1298 = zext i32 %v1297 to i64
  %v1299 = call i64 @llvm.fshl.i64(i64 %v1296, i64 %v1296, i64 7)
  %v1300 = mul i64 %v1299, 6364136223846793005
  %v1301 = xor i64 %v1300, %v1298
  %v1302 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 8), align 4
  %v1303 = zext i32 %v1302 to i64
  %v1304 = call i64 @llvm.fshl.i64(i64 %v1301, i64 %v1301, i64 7)
  %v1305 = mul i64 %v1304, 6364136223846793005
  %v1306 = xor i64 %v1305, %v1303
  %v1307 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 9), align 4
  %v1308 = zext i32 %v1307 to i64
  %v1309 = call i64 @llvm.fshl.i64(i64 %v1306, i64 %v1306, i64 7)
  %v1310 = mul i64 %v1309, 6364136223846793005
  %v1311 = xor i64 %v1310, %v1308
  %v1312 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 10), align 4
  %v1313 = zext i32 %v1312 to i64
  %v1314 = call i64 @llvm.fshl.i64(i64 %v1311, i64 %v1311, i64 7)
  %v1315 = mul i64 %v1314, 6364136223846793005
  %v1316 = xor i64 %v1315, %v1313
  %v1317 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 11), align 4
  %v1318 = zext i32 %v1317 to i64
  %v1319 = call i64 @llvm.fshl.i64(i64 %v1316, i64 %v1316, i64 7)
  %v1320 = mul i64 %v1319, 6364136223846793005
  %v1321 = xor i64 %v1320, %v1318
  %v1322 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 12), align 4
  %v1323 = zext i32 %v1322 to i64
  %v1324 = call i64 @llvm.fshl.i64(i64 %v1321, i64 %v1321, i64 7)
  %v1325 = mul i64 %v1324, 6364136223846793005
  %v1326 = xor i64 %v1325, %v1323
  %v1327 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 13), align 4
  %v1328 = zext i32 %v1327 to i64
  %v1329 = call i64 @llvm.fshl.i64(i64 %v1326, i64 %v1326, i64 7)
  %v1330 = mul i64 %v1329, 6364136223846793005
  %v1331 = xor i64 %v1330, %v1328
  %v1332 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 14), align 4
  %v1333 = zext i32 %v1332 to i64
  %v1334 = call i64 @llvm.fshl.i64(i64 %v1331, i64 %v1331, i64 7)
  %v1335 = mul i64 %v1334, 6364136223846793005
  %v1336 = xor i64 %v1335, %v1333
  %v1337 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 15), align 4
  %v1338 = zext i32 %v1337 to i64
  %v1339 = call i64 @llvm.fshl.i64(i64 %v1336, i64 %v1336, i64 7)
  %v1340 = mul i64 %v1339, 6364136223846793005
  %v1341 = xor i64 %v1340, %v1338
  %v1342 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 16), align 4
  %v1343 = zext i32 %v1342 to i64
  %v1344 = call i64 @llvm.fshl.i64(i64 %v1341, i64 %v1341, i64 7)
  %v1345 = mul i64 %v1344, 6364136223846793005
  %v1346 = xor i64 %v1345, %v1343
  %v1347 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 17), align 4
  %v1348 = zext i32 %v1347 to i64
  %v1349 = call i64 @llvm.fshl.i64(i64 %v1346, i64 %v1346, i64 7)
  %v1350 = mul i64 %v1349, 6364136223846793005
  %v1351 = xor i64 %v1350, %v1348
  %v1352 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 18), align 4
  %v1353 = zext i32 %v1352 to i64
  %v1354 = call i64 @llvm.fshl.i64(i64 %v1351, i64 %v1351, i64 7)
  %v1355 = mul i64 %v1354, 6364136223846793005
  %v1356 = xor i64 %v1355, %v1353
  %v1357 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 19), align 4
  %v1358 = zext i32 %v1357 to i64
  %v1359 = call i64 @llvm.fshl.i64(i64 %v1356, i64 %v1356, i64 7)
  %v1360 = mul i64 %v1359, 6364136223846793005
  %v1361 = xor i64 %v1360, %v1358
  %v1362 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 20), align 4
  %v1363 = zext i32 %v1362 to i64
  %v1364 = call i64 @llvm.fshl.i64(i64 %v1361, i64 %v1361, i64 7)
  %v1365 = mul i64 %v1364, 6364136223846793005
  %v1366 = xor i64 %v1365, %v1363
  %v1367 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 21), align 4
  %v1368 = zext i32 %v1367 to i64
  %v1369 = call i64 @llvm.fshl.i64(i64 %v1366, i64 %v1366, i64 7)
  %v1370 = mul i64 %v1369, 6364136223846793005
  %v1371 = xor i64 %v1370, %v1368
  %v1372 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 22), align 4
  %v1373 = zext i32 %v1372 to i64
  %v1374 = call i64 @llvm.fshl.i64(i64 %v1371, i64 %v1371, i64 7)
  %v1375 = mul i64 %v1374, 6364136223846793005
  %v1376 = xor i64 %v1375, %v1373
  %v1377 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 23), align 4
  %v1378 = zext i32 %v1377 to i64
  %v1379 = call i64 @llvm.fshl.i64(i64 %v1376, i64 %v1376, i64 7)
  %v1380 = mul i64 %v1379, 6364136223846793005
  %v1381 = xor i64 %v1380, %v1378
  %v1382 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 24), align 4
  %v1383 = zext i32 %v1382 to i64
  %v1384 = call i64 @llvm.fshl.i64(i64 %v1381, i64 %v1381, i64 7)
  %v1385 = mul i64 %v1384, 6364136223846793005
  %v1386 = xor i64 %v1385, %v1383
  %v1387 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 25), align 4
  %v1388 = zext i32 %v1387 to i64
  %v1389 = call i64 @llvm.fshl.i64(i64 %v1386, i64 %v1386, i64 7)
  %v1390 = mul i64 %v1389, 6364136223846793005
  %v1391 = xor i64 %v1390, %v1388
  %v1392 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 26), align 4
  %v1393 = zext i32 %v1392 to i64
  %v1394 = call i64 @llvm.fshl.i64(i64 %v1391, i64 %v1391, i64 7)
  %v1395 = mul i64 %v1394, 6364136223846793005
  %v1396 = xor i64 %v1395, %v1393
  %v1397 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 27), align 4
  %v1398 = zext i32 %v1397 to i64
  %v1399 = call i64 @llvm.fshl.i64(i64 %v1396, i64 %v1396, i64 7)
  %v1400 = mul i64 %v1399, 6364136223846793005
  %v1401 = xor i64 %v1400, %v1398
  %v1402 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 28), align 4
  %v1403 = zext i32 %v1402 to i64
  %v1404 = call i64 @llvm.fshl.i64(i64 %v1401, i64 %v1401, i64 7)
  %v1405 = mul i64 %v1404, 6364136223846793005
  %v1406 = xor i64 %v1405, %v1403
  %v1407 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 29), align 4
  %v1408 = zext i32 %v1407 to i64
  %v1409 = call i64 @llvm.fshl.i64(i64 %v1406, i64 %v1406, i64 7)
  %v1410 = mul i64 %v1409, 6364136223846793005
  %v1411 = xor i64 %v1410, %v1408
  %v1412 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 30), align 4
  %v1413 = zext i32 %v1412 to i64
  %v1414 = call i64 @llvm.fshl.i64(i64 %v1411, i64 %v1411, i64 7)
  %v1415 = mul i64 %v1414, 6364136223846793005
  %v1416 = xor i64 %v1415, %v1413
  %v1417 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 31), align 4
  %v1418 = zext i32 %v1417 to i64
  %v1419 = call i64 @llvm.fshl.i64(i64 %v1416, i64 %v1416, i64 7)
  %v1420 = mul i64 %v1419, 6364136223846793005
  %v1421 = xor i64 %v1420, %v1418
  %v1422 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 32), align 4
  %v1423 = zext i32 %v1422 to i64
  %v1424 = call i64 @llvm.fshl.i64(i64 %v1421, i64 %v1421, i64 7)
  %v1425 = mul i64 %v1424, 6364136223846793005
  %v1426 = xor i64 %v1425, %v1423
  %v1427 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 33), align 4
  %v1428 = zext i32 %v1427 to i64
  %v1429 = call i64 @llvm.fshl.i64(i64 %v1426, i64 %v1426, i64 7)
  %v1430 = mul i64 %v1429, 6364136223846793005
  %v1431 = xor i64 %v1430, %v1428
  %v1432 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 34), align 4
  %v1433 = zext i32 %v1432 to i64
  %v1434 = call i64 @llvm.fshl.i64(i64 %v1431, i64 %v1431, i64 7)
  %v1435 = mul i64 %v1434, 6364136223846793005
  %v1436 = xor i64 %v1435, %v1433
  %v1437 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 35), align 4
  %v1438 = zext i32 %v1437 to i64
  %v1439 = call i64 @llvm.fshl.i64(i64 %v1436, i64 %v1436, i64 7)
  %v1440 = mul i64 %v1439, 6364136223846793005
  %v1441 = xor i64 %v1440, %v1438
  %v1442 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 36), align 4
  %v1443 = zext i32 %v1442 to i64
  %v1444 = call i64 @llvm.fshl.i64(i64 %v1441, i64 %v1441, i64 7)
  %v1445 = mul i64 %v1444, 6364136223846793005
  %v1446 = xor i64 %v1445, %v1443
  %v1447 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 37), align 4
  %v1448 = zext i32 %v1447 to i64
  %v1449 = call i64 @llvm.fshl.i64(i64 %v1446, i64 %v1446, i64 7)
  %v1450 = mul i64 %v1449, 6364136223846793005
  %v1451 = xor i64 %v1450, %v1448
  %v1452 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 38), align 4
  %v1453 = zext i32 %v1452 to i64
  %v1454 = call i64 @llvm.fshl.i64(i64 %v1451, i64 %v1451, i64 7)
  %v1455 = mul i64 %v1454, 6364136223846793005
  %v1456 = xor i64 %v1455, %v1453
  %v1457 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 39), align 4
  %v1458 = zext i32 %v1457 to i64
  %v1459 = call i64 @llvm.fshl.i64(i64 %v1456, i64 %v1456, i64 7)
  %v1460 = mul i64 %v1459, 6364136223846793005
  %v1461 = xor i64 %v1460, %v1458
  %v1462 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 40), align 4
  %v1463 = zext i32 %v1462 to i64
  %v1464 = call i64 @llvm.fshl.i64(i64 %v1461, i64 %v1461, i64 7)
  %v1465 = mul i64 %v1464, 6364136223846793005
  %v1466 = xor i64 %v1465, %v1463
  %v1467 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 41), align 4
  %v1468 = zext i32 %v1467 to i64
  %v1469 = call i64 @llvm.fshl.i64(i64 %v1466, i64 %v1466, i64 7)
  %v1470 = mul i64 %v1469, 6364136223846793005
  %v1471 = xor i64 %v1470, %v1468
  %v1472 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 42), align 4
  %v1473 = zext i32 %v1472 to i64
  %v1474 = call i64 @llvm.fshl.i64(i64 %v1471, i64 %v1471, i64 7)
  %v1475 = mul i64 %v1474, 6364136223846793005
  %v1476 = xor i64 %v1475, %v1473
  %v1477 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 43), align 4
  %v1478 = zext i32 %v1477 to i64
  %v1479 = call i64 @llvm.fshl.i64(i64 %v1476, i64 %v1476, i64 7)
  %v1480 = mul i64 %v1479, 6364136223846793005
  %v1481 = xor i64 %v1480, %v1478
  %v1482 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 44), align 4
  %v1483 = zext i32 %v1482 to i64
  %v1484 = call i64 @llvm.fshl.i64(i64 %v1481, i64 %v1481, i64 7)
  %v1485 = mul i64 %v1484, 6364136223846793005
  %v1486 = xor i64 %v1485, %v1483
  %v1487 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 45), align 4
  %v1488 = zext i32 %v1487 to i64
  %v1489 = call i64 @llvm.fshl.i64(i64 %v1486, i64 %v1486, i64 7)
  %v1490 = mul i64 %v1489, 6364136223846793005
  %v1491 = xor i64 %v1490, %v1488
  %v1492 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 46), align 4
  %v1493 = zext i32 %v1492 to i64
  %v1494 = call i64 @llvm.fshl.i64(i64 %v1491, i64 %v1491, i64 7)
  %v1495 = mul i64 %v1494, 6364136223846793005
  %v1496 = xor i64 %v1495, %v1493
  %v1497 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 47), align 4
  %v1498 = zext i32 %v1497 to i64
  %v1499 = call i64 @llvm.fshl.i64(i64 %v1496, i64 %v1496, i64 7)
  %v1500 = mul i64 %v1499, 6364136223846793005
  %v1501 = xor i64 %v1500, %v1498
  %v1502 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 48), align 4
  %v1503 = zext i32 %v1502 to i64
  %v1504 = call i64 @llvm.fshl.i64(i64 %v1501, i64 %v1501, i64 7)
  %v1505 = mul i64 %v1504, 6364136223846793005
  %v1506 = xor i64 %v1505, %v1503
  %v1507 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 49), align 4
  %v1508 = zext i32 %v1507 to i64
  %v1509 = call i64 @llvm.fshl.i64(i64 %v1506, i64 %v1506, i64 7)
  %v1510 = mul i64 %v1509, 6364136223846793005
  %v1511 = xor i64 %v1510, %v1508
  %v1512 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 50), align 4
  %v1513 = zext i32 %v1512 to i64
  %v1514 = call i64 @llvm.fshl.i64(i64 %v1511, i64 %v1511, i64 7)
  %v1515 = mul i64 %v1514, 6364136223846793005
  %v1516 = xor i64 %v1515, %v1513
  %v1517 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 51), align 4
  %v1518 = zext i32 %v1517 to i64
  %v1519 = call i64 @llvm.fshl.i64(i64 %v1516, i64 %v1516, i64 7)
  %v1520 = mul i64 %v1519, 6364136223846793005
  %v1521 = xor i64 %v1520, %v1518
  %v1522 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 52), align 4
  %v1523 = zext i32 %v1522 to i64
  %v1524 = call i64 @llvm.fshl.i64(i64 %v1521, i64 %v1521, i64 7)
  %v1525 = mul i64 %v1524, 6364136223846793005
  %v1526 = xor i64 %v1525, %v1523
  %v1527 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 53), align 4
  %v1528 = zext i32 %v1527 to i64
  %v1529 = call i64 @llvm.fshl.i64(i64 %v1526, i64 %v1526, i64 7)
  %v1530 = mul i64 %v1529, 6364136223846793005
  %v1531 = xor i64 %v1530, %v1528
  %v1532 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 54), align 4
  %v1533 = zext i32 %v1532 to i64
  %v1534 = call i64 @llvm.fshl.i64(i64 %v1531, i64 %v1531, i64 7)
  %v1535 = mul i64 %v1534, 6364136223846793005
  %v1536 = xor i64 %v1535, %v1533
  %v1537 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 55), align 4
  %v1538 = zext i32 %v1537 to i64
  %v1539 = call i64 @llvm.fshl.i64(i64 %v1536, i64 %v1536, i64 7)
  %v1540 = mul i64 %v1539, 6364136223846793005
  %v1541 = xor i64 %v1540, %v1538
  %v1542 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 56), align 4
  %v1543 = zext i32 %v1542 to i64
  %v1544 = call i64 @llvm.fshl.i64(i64 %v1541, i64 %v1541, i64 7)
  %v1545 = mul i64 %v1544, 6364136223846793005
  %v1546 = xor i64 %v1545, %v1543
  %v1547 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 57), align 4
  %v1548 = zext i32 %v1547 to i64
  %v1549 = call i64 @llvm.fshl.i64(i64 %v1546, i64 %v1546, i64 7)
  %v1550 = mul i64 %v1549, 6364136223846793005
  %v1551 = xor i64 %v1550, %v1548
  %v1552 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 58), align 4
  %v1553 = zext i32 %v1552 to i64
  %v1554 = call i64 @llvm.fshl.i64(i64 %v1551, i64 %v1551, i64 7)
  %v1555 = mul i64 %v1554, 6364136223846793005
  %v1556 = xor i64 %v1555, %v1553
  %v1557 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 59), align 4
  %v1558 = zext i32 %v1557 to i64
  %v1559 = call i64 @llvm.fshl.i64(i64 %v1556, i64 %v1556, i64 7)
  %v1560 = mul i64 %v1559, 6364136223846793005
  %v1561 = xor i64 %v1560, %v1558
  %v1562 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 60), align 4
  %v1563 = zext i32 %v1562 to i64
  %v1564 = call i64 @llvm.fshl.i64(i64 %v1561, i64 %v1561, i64 7)
  %v1565 = mul i64 %v1564, 6364136223846793005
  %v1566 = xor i64 %v1565, %v1563
  %v1567 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 61), align 4
  %v1568 = zext i32 %v1567 to i64
  %v1569 = call i64 @llvm.fshl.i64(i64 %v1566, i64 %v1566, i64 7)
  %v1570 = mul i64 %v1569, 6364136223846793005
  %v1571 = xor i64 %v1570, %v1568
  %v1572 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 62), align 4
  %v1573 = zext i32 %v1572 to i64
  %v1574 = call i64 @llvm.fshl.i64(i64 %v1571, i64 %v1571, i64 7)
  %v1575 = mul i64 %v1574, 6364136223846793005
  %v1576 = xor i64 %v1575, %v1573
  %v1577 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g3, i64 0, i64 63), align 4
  %v1578 = zext i32 %v1577 to i64
  %v1579 = call i64 @llvm.fshl.i64(i64 %v1576, i64 %v1576, i64 7)
  %v1580 = mul i64 %v1579, 6364136223846793005
  %v1581 = xor i64 %v1580, %v1578
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1581)
  ret i32 0
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

declare i32 @printf(ptr, ...)

define i128 @f3(i16 %p0) {
entry:
  %v337 = zext i16 %p0 to i33
  store i33 %v337, ptr @g0, align 8
  ret i128 0
}

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { alwaysinline }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { noinline }
