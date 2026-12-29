; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-18/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-18/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [16 x i16] [i16 -32768, i16 -14634, i16 32767, i16 7281, i16 -1, i16 -1, i16 -18802, i16 32767, i16 30365, i16 18690, i16 -32768, i16 25595, i16 3558, i16 32767, i16 -27254, i16 5301]
@g1 = global [16 x i32] [i32 -2147483648, i32 0, i32 -1, i32 1361213774, i32 1024, i32 -1, i32 65536, i32 0, i32 65481280, i32 -1, i32 1428464895, i32 268435456, i32 -2147483648, i32 -1, i32 -1, i32 -1]
@g2 = global [64 x i64] [i64 0, i64 -1, i64 9223372036854775807, i64 8587873560779830093, i64 2, i64 9223372036854775807, i64 32, i64 9223372036854775807, i64 -2649490790209043125, i64 8137967528947005430, i64 -9223372036854775808, i64 1, i64 1, i64 -1, i64 -9223372036854775808, i64 -9223372036854775808, i64 -1, i64 2, i64 35184372088832, i64 9223372036854775807, i64 9223372036854775807, i64 1, i64 3, i64 1, i64 -9223372036854775808, i64 -8904117943596929242, i64 -9223372036854775808, i64 9223372036854775807, i64 -9223372036854775808, i64 -1, i64 9223372036854775807, i64 9223372036854775807, i64 -1, i64 -1, i64 9223372036854775807, i64 -9223372036854775808, i64 -6869872330136761329, i64 8, i64 281474976710656, i64 -9223372036854775808, i64 -9223372036854775808, i64 -1, i64 0, i64 9223372036854775807, i64 8, i64 0, i64 -9223372036854775808, i64 2, i64 33554432, i64 9223372036854775807, i64 -9223372036854775808, i64 9034583868061516229, i64 5241855974498718458, i64 0, i64 -8776990920070505222, i64 8388608, i64 9223372036854775807, i64 2, i64 -1, i64 4096, i64 -1940997254530998113, i64 3, i64 9223372036854775807, i64 9223372036854775807]
@g3 = global [4 x i1] [i1 false, i1 true, i1 false, i1 false]
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: noinline
define i1 @f0(i32 %p0, <4 x i32> %p1, i64 %p2, i8 %p3, i64 %p4, <3 x i32> %p5) #0 {
entry:
  %v1 = sext i8 %p3 to i16
  %v2 = sub i16 %v1, %v1
  %v3 = mul i32 %p0, %p0
  %v4 = call i8 @llvm.umin.i8(i8 %p3, i8 %p3)
  %v5 = sext i8 %v4 to i16
  %v6 = insertelement <8 x i16> poison, i16 %v5, i32 0
  %v7 = shufflevector <8 x i16> %v6, <8 x i16> poison, <8 x i32> zeroinitializer
  %v8 = add <8 x i16> %v7, <i16 -32768, i16 3, i16 -23753, i16 32767, i16 5242, i16 32767, i16 -17253, i16 -32768>
  %v9 = call i16 @llvm.vector.reduce.mul.v8i16(<8 x i16> %v8)
  %v10 = trunc i16 %v9 to i1
  br i1 %v10, label %b11, label %b12

b11:                                              ; preds = %entry
  %v14 = add i1 %v10, %v10
  %v15 = lshr i64 33554432, 1
  %v16 = srem i64 %v15, 34359738368
  br label %b13

b12:                                              ; preds = %entry
  %v17 = and i64 %p4, 15
  switch i64 %v17, label %b19 [
    i64 15, label %b20
    i64 0, label %b21
    i64 4, label %b22
    i64 10, label %b23
    i64 8, label %b20
    i64 3, label %b21
  ]

b20:                                              ; preds = %b12, %b12
  %v24 = and i64 %p4, 63
  %v25 = getelementptr inbounds i64, ptr @g2, i64 %v24
  %v26 = load i64, ptr %v25, align 8
  %v27 = mul i32 %v3, %v3
  br label %b18

b21:                                              ; preds = %b12, %b12
  %v28 = trunc i32 %v3 to i8
  %v29 = insertelement <16 x i8> poison, i8 %v28, i32 0
  %v30 = shufflevector <16 x i8> %v29, <16 x i8> poison, <16 x i32> zeroinitializer
  %v31 = add <16 x i8> %v30, <i8 127, i8 -1, i8 -128, i8 -128, i8 28, i8 127, i8 -1, i8 0, i8 64, i8 -128, i8 2, i8 113, i8 127, i8 127, i8 2, i8 64>
  %v32 = icmp sgt <16 x i8> %v31, %v31
  %v33 = select <16 x i1> %v32, <16 x i8> %v31, <16 x i8> %v31
  %v34 = trunc i64 %p4 to i32
  %v35 = insertelement <8 x i32> poison, i32 %v34, i32 0
  %v36 = shufflevector <8 x i32> %v35, <8 x i32> poison, <8 x i32> zeroinitializer
  %v37 = add <8 x i32> %v36, <i32 -1, i32 2147483647, i32 2065880979, i32 2097152, i32 -1, i32 0, i32 2048, i32 2>
  %v38 = lshr <8 x i32> %v37, splat (i32 2)
  %v39 = lshr <8 x i32> <i32 8192, i32 -2147483648, i32 0, i32 2147483647, i32 -2147483648, i32 -2147483648, i32 -2147483648, i32 -2147483648>, splat (i32 2)
  %v40 = add nuw <8 x i32> %v38, %v39
  %v41 = sub nsw <8 x i32> %v38, %v39
  %v42 = sub i32 %v34, 0
  br label %b18

b22:                                              ; preds = %b12
  %v43 = urem i16 %v1, 12472
  %v44 = zext i16 %v5 to i32
  %v45 = insertelement <2 x i32> poison, i32 %v44, i32 0
  %v46 = shufflevector <2 x i32> %v45, <2 x i32> poison, <2 x i32> zeroinitializer
  %v47 = add <2 x i32> %v46, zeroinitializer
  %v48 = and <2 x i32> %v47, %v47
  %v49 = trunc i32 %p0 to i16
  %v50 = sitofp i16 %v49 to double
  %v51 = fsub double %v50, %v50
  br label %b18

b23:                                              ; preds = %b12
  br label %b18

b19:                                              ; preds = %b12
  %v52 = sext i16 %v2 to i64
  %v53 = insertelement <2 x i64> poison, i64 %v52, i32 0
  %v54 = shufflevector <2 x i64> %v53, <2 x i64> poison, <2 x i32> zeroinitializer
  %v55 = add <2 x i64> %v54, <i64 2, i64 -1>
  %v56 = trunc <2 x i64> %v55 to <2 x i32>
  br label %b18

b18:                                              ; preds = %b19, %b23, %b22, %b21, %b20
  %v57 = phi i64 [ %v26, %b20 ], [ %p4, %b21 ], [ %p2, %b22 ], [ %p2, %b23 ], [ %v52, %b19 ]
  %v58 = add i32 %p0, %p0
  %v59 = add i64 %p4, 9223372036854775807
  br label %b13

b13:                                              ; preds = %b18, %b11
  %v60 = phi i1 [ %v10, %b11 ], [ %v10, %b18 ]
  %v61 = phi i1 [ %v14, %b11 ], [ %v10, %b18 ]
  %v62 = phi i1 [ %v14, %b11 ], [ %v10, %b18 ]
  %v63 = or i64 %p2, %p4
  %v64 = and i64 %p4, 15
  %v65 = getelementptr inbounds i16, ptr @g0, i64 %v64
  store i16 %v5, ptr %v65, align 2
  %v66 = and i64 %p4, 15
  %v67 = getelementptr inbounds i16, ptr @g0, i64 %v66
  %v68 = load i16, ptr %v67, align 2
  %v69 = sext i32 %v3 to i64
  %v70 = insertelement <2 x i64> poison, i64 %v69, i32 0
  %v71 = shufflevector <2 x i64> %v70, <2 x i64> poison, <2 x i32> zeroinitializer
  %v72 = add <2 x i64> %v71, splat (i64 -1)
  %v73 = and <2 x i64> %v72, splat (i64 63)
  %v74 = ashr <2 x i64> %v72, %v73
  br label %b75

b75:                                              ; preds = %b75, %b13
  %i77 = phi i32 [ 0, %b13 ], [ %v80, %b75 ]
  %c78 = phi i8 [ %p3, %b13 ], [ %v4, %b75 ]
  %v79 = add i32 %p0, %p0
  %v80 = add i32 %i77, 3
  %v81 = icmp ne i32 %v80, 120
  br i1 %v81, label %b75, label %b76

b76:                                              ; preds = %b75
  %v82 = phi i32 [ %v3, %b75 ]
  %v83 = phi i32 [ %v3, %b75 ]
  %v84 = sext i16 %v1 to i32
  %v85 = insertelement <2 x i32> poison, i32 %v84, i32 0
  %v86 = shufflevector <2 x i32> %v85, <2 x i32> poison, <2 x i32> zeroinitializer
  %v87 = add <2 x i32> %v86, zeroinitializer
  %v88 = icmp eq <2 x i32> zeroinitializer, %v87
  %v89 = select <2 x i1> %v88, <2 x i32> %v87, <2 x i32> %v87
  %v90 = lshr i32 %v82, 1
  %v91 = sdiv i32 %v90, 94406020
  %v92 = call <3 x i32> @llvm.abs.v3i32(<3 x i32> %p5, i1 false)
  %v93 = zext i1 %v10 to i16
  %v94 = sitofp i16 %v93 to double
  %v95 = insertelement <2 x double> poison, double %v94, i32 0
  %v96 = shufflevector <2 x double> %v95, <2 x double> poison, <2 x i32> zeroinitializer
  %v97 = fadd <2 x double> %v96, <double -1.500000e+00, double 1.000000e+00>
  %v98 = fcmp ole <2 x double> %v97, %v97
  %v99 = select <2 x i1> %v98, <2 x double> %v97, <2 x double> %v97
  %v100 = xor i64 %p2, %v63
  %v101 = trunc i32 %p0 to i8
  %v102 = insertelement <32 x i8> poison, i8 %v101, i32 0
  %v103 = shufflevector <32 x i8> %v102, <32 x i8> poison, <32 x i32> zeroinitializer
  %v104 = add <32 x i8> %v103, <i8 1, i8 -128, i8 2, i8 68, i8 8, i8 127, i8 127, i8 1, i8 43, i8 -1, i8 127, i8 -1, i8 127, i8 -1, i8 127, i8 -128, i8 -128, i8 127, i8 16, i8 127, i8 2, i8 -1, i8 -128, i8 -128, i8 127, i8 3, i8 127, i8 -128, i8 127, i8 -128, i8 2, i8 3>
  %v105 = call <32 x i8> @llvm.ctlz.v32i8(<32 x i8> %v104, i1 false)
  %v106 = sext i64 %v63 to i128
  %v107 = sub i128 %v106, %v106
  %v108 = sub i32 %v83, %v91
  %v109 = call { i32, i1 } @llvm.uadd.with.overflow.i32(i32 %v83, i32 %v91)
  %v110 = extractvalue { i32, i1 } %v109, 0
  %v111 = extractvalue { i32, i1 } %v109, 1
  %v112 = fmul double 1.000000e+06, %v94
  %v113 = sub i64 %v69, %p4
  %v114 = trunc i16 %v1 to i8
  %v115 = insertelement <16 x i8> poison, i8 %v114, i32 0
  %v116 = shufflevector <16 x i8> %v115, <16 x i8> poison, <16 x i32> zeroinitializer
  %v117 = add <16 x i8> %v116, <i8 1, i8 -128, i8 127, i8 127, i8 3, i8 -128, i8 64, i8 -128, i8 -128, i8 127, i8 2, i8 -128, i8 78, i8 -38, i8 8, i8 1>
  %v118 = and i32 %v110, 15
  %v119 = insertelement <16 x i8> %v117, i8 %v101, i32 %v118
  %v120 = or <16 x i8> %v117, %v119
  %v121 = icmp ne i128 %v107, %v106
  %v122 = and i64 %v63, 15
  %v123 = getelementptr inbounds i32, ptr @g1, i64 %v122
  store i32 2147483647, ptr %v123, align 4
  %v124 = sub i128 %v107, %v106
  %v125 = mul <3 x i32> %p5, %v92
  %v126 = and i64 %v113, 15
  %v127 = getelementptr inbounds i32, ptr @g1, i64 %v126
  store i32 %v84, ptr %v127, align 4
  ret i1 true
}

; Function Attrs: alwaysinline
define i32 @f1(i64 %p0, <8 x i16> %p1, <2 x i64> %p2, i16 %p3, <16 x i8> %p4, <16 x i8> %p5, <4 x i64> %p6) #1 {
entry:
  %v128 = zext i16 %p3 to i32
  %v129 = insertelement <4 x i32> poison, i32 %v128, i32 0
  %v130 = shufflevector <4 x i32> %v129, <4 x i32> poison, <4 x i32> zeroinitializer
  %v131 = add <4 x i32> %v130, <i32 1, i32 -2147483648, i32 -1, i32 2147483647>
  %v132 = trunc i16 %p3 to i8
  %v133 = call i1 @f0(i32 2147483647, <4 x i32> %v131, i64 %p0, i8 %v132, i64 %p0, <3 x i32> <i32 185519034, i32 524288, i32 -2147483648>)
  %v134 = lshr i8 %v132, 2
  %v135 = lshr i8 %v132, 2
  %v136 = add nuw i8 %v134, %v135
  %v137 = sub nsw i8 %v134, %v135
  %v138 = xor i32 %v128, %v128
  br i1 %v133, label %b139, label %b141

b139:                                             ; preds = %entry
  %v142 = trunc i32 %v128 to i1
  %v143 = and i64 %p0, 63
  %v144 = lshr i64 %p0, %v143
  %v145 = insertelement <3 x i32> poison, i32 %v128, i32 0
  %v146 = shufflevector <3 x i32> %v145, <3 x i32> poison, <3 x i32> zeroinitializer
  %v147 = add <3 x i32> %v146, <i32 85530489, i32 -1189079268, i32 2147483647>
  %v148 = lshr <3 x i32> %v147, splat (i32 2)
  %v149 = lshr <3 x i32> %v147, splat (i32 2)
  %v150 = add nuw nsw <3 x i32> %v148, %v149
  %v151 = sub nsw <3 x i32> %v148, %v149
  %v152 = and i64 %p0, 3
  %v153 = getelementptr inbounds i1, ptr @g3, i64 %v152
  store i1 %v133, ptr %v153, align 1
  %v154 = trunc i64 %p0 to i16
  %v155 = sitofp i16 %v154 to double
  %v156 = fmul double %v155, -0.000000e+00
  br label %b141

b141:                                             ; preds = %b139, %entry
  %v157 = phi <3 x i32> [ <i32 0, i32 -475683005, i32 -2147483648>, %entry ], [ %v147, %b139 ]
  store i32 %v128, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 5), align 4
  %v158 = and i64 1, 15
  %v159 = getelementptr inbounds i32, ptr @g1, i64 %v158
  store i32 -2147483648, ptr %v159, align 4
  %v160 = and i64 %p0, 15
  %v161 = getelementptr inbounds i16, ptr @g0, i64 %v160
  store i16 %p3, ptr %v161, align 2
  %v162 = and <3 x i32> %v157, splat (i32 31)
  %v163 = ashr <3 x i32> %v157, %v162
  %v164 = add i32 %v128, %v128
  %v165 = and i64 %p0, 15
  %v166 = getelementptr inbounds i32, ptr @g1, i64 %v165
  store i32 %v128, ptr %v166, align 4
  %v167 = extractelement <16 x i8> %p5, i32 6
  %v168 = call i32 @llvm.vector.reduce.umax.v4i32(<4 x i32> %v131)
  %v169 = sub <4 x i32> <i32 -1, i32 -2147483648, i32 2147483647, i32 606442404>, %v131
  %v170 = call i1 @f0(i32 %v128, <4 x i32> %v169, i64 %p0, i8 %v132, i64 %p0, <3 x i32> %v163)
  %v171 = and i64 %p0, 15
  %v172 = getelementptr inbounds i16, ptr @g0, i64 %v171
  %v173 = load i16, ptr %v172, align 2
  %v174 = sext i8 %v137 to i16
  %v175 = sitofp i16 %v174 to double
  %v176 = fsub double %v175, %v175
  %v177 = icmp ult i64 %p0, %p0
  %v178 = sext i8 %v132 to i16
  %v179 = sitofp i16 %v178 to float
  %v180 = fmul float 1.000000e+06, %v179
  %v181 = icmp eq i64 %p0, -1
  %v182 = sext i16 %v178 to i32
  %v183 = insertelement <2 x i32> poison, i32 %v182, i32 0
  %v184 = shufflevector <2 x i32> %v183, <2 x i32> poison, <2 x i32> zeroinitializer
  %v185 = add <2 x i32> %v184, <i32 -2147483648, i32 562112211>
  %v186 = select i1 %v181, <2 x i32> %v185, <2 x i32> %v185
  %v187 = call i1 @f0(i32 %v164, <4 x i32> %v131, i64 %p0, i8 %v136, i64 %p0, <3 x i32> zeroinitializer)
  %v188 = call <2 x i64> @llvm.ctpop.v2i64(<2 x i64> %p2)
  store i64 %p0, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 45), align 8
  %v189 = icmp sge i32 %v138, %v168
  %v190 = select i1 %v189, i32 798777138, i32 %v138
  %v191 = icmp sge i16 %p3, %p3
  %v192 = add i64 %p0, -9223372036854775808
  br i1 %v170, label %b193, label %b194

b193:                                             ; preds = %b141
  %v196 = shufflevector <8 x i16> %p1, <8 x i16> %p1, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  br label %b195

b194:                                             ; preds = %b141
  %v197 = and i64 %p0, 3
  %v198 = getelementptr inbounds i1, ptr @g3, i64 %v197
  store i1 %v191, ptr %v198, align 1
  %v199 = insertelement <8 x i8> poison, i8 %v137, i32 0
  %v200 = shufflevector <8 x i8> %v199, <8 x i8> poison, <8 x i32> zeroinitializer
  %v201 = add <8 x i8> %v200, zeroinitializer
  %v202 = call <8 x i8> @llvm.ctpop.v8i8(<8 x i8> %v201)
  %v203 = and <3 x i32> %v163, splat (i32 31)
  %v204 = shl <3 x i32> %v163, %v203
  %v205 = zext i1 %v191 to i16
  %v206 = uitofp i16 %v205 to float
  %v207 = insertelement <4 x float> poison, float %v206, i32 0
  %v208 = shufflevector <4 x float> %v207, <4 x float> poison, <4 x i32> zeroinitializer
  %v209 = fadd <4 x float> %v208, <float 1.000000e+06, float 1.000000e+00, float 5.000000e-01, float 0.000000e+00>
  %v210 = fmul <4 x float> %v209, %v209
  br label %b195

b195:                                             ; preds = %b194, %b193
  %v211 = phi <8 x i16> [ %p1, %b193 ], [ %p1, %b194 ]
  %v212 = phi <8 x i16> [ %v196, %b193 ], [ zeroinitializer, %b194 ]
  %v213 = phi <8 x i16> [ %v196, %b193 ], [ %p1, %b194 ]
  %v214 = trunc i32 %v190 to i16
  %v215 = insertelement <16 x i16> poison, i16 %v214, i32 0
  %v216 = shufflevector <16 x i16> %v215, <16 x i16> poison, <16 x i32> zeroinitializer
  %v217 = add <16 x i16> %v216, zeroinitializer
  %v218 = and <16 x i16> %v217, splat (i16 15)
  %v219 = ashr <16 x i16> <i16 -1, i16 -32768, i16 32, i16 -32768, i16 -6831, i16 -1, i16 -21667, i16 32, i16 -32768, i16 -1, i16 3, i16 0, i16 0, i16 27014, i16 10020, i16 -32768>, %v218
  %v220 = and i64 %p0, 3
  %v221 = getelementptr inbounds i1, ptr @g3, i64 %v220
  %v222 = load i1, ptr %v221, align 1
  %v223 = and i64 %p0, 15
  %v224 = getelementptr inbounds i16, ptr @g0, i64 %v223
  %v225 = load i16, ptr %v224, align 2
  %v226 = icmp ult <16 x i8> %p5, %p4
  %v227 = call i8 @llvm.fptoui.sat.i8.f32(float %v180)
  %v228 = add i8 %v167, %v132
  %v229 = insertelement <8 x i32> poison, i32 %v182, i32 0
  %v230 = shufflevector <8 x i32> %v229, <8 x i32> poison, <8 x i32> zeroinitializer
  %v231 = add <8 x i32> %v230, <i32 -1253902535, i32 1024, i32 2147483647, i32 2147483647, i32 -2147483648, i32 2147483647, i32 536870912, i32 256>
  %v232 = call <8 x i32> @llvm.abs.v8i32(<8 x i32> %v231, i1 false)
  %v233 = sext i8 %v228 to i32
  %v234 = and i64 %p0, 15
  %v235 = getelementptr inbounds i16, ptr @g0, i64 %v234
  %v236 = load i16, ptr %v235, align 2
  %v237 = icmp sge <16 x i16> <i16 256, i16 32767, i16 32767, i16 1024, i16 8954, i16 -1795, i16 1, i16 -17901, i16 3, i16 -1, i16 16, i16 -32768, i16 -29382, i16 2, i16 4096, i16 4>, %v219
  br i1 %v222, label %b238, label %b239

b238:                                             ; preds = %b195
  %v241 = or i32 %v168, %v182
  %v242 = and i64 %v192, 3
  %v243 = getelementptr inbounds i1, ptr @g3, i64 %v242
  %v244 = load i1, ptr %v243, align 1
  %v245 = sext i1 %v133 to i16
  %v246 = insertelement <4 x i16> poison, i16 %v245, i32 0
  %v247 = shufflevector <4 x i16> %v246, <4 x i16> poison, <4 x i32> zeroinitializer
  %v248 = add <4 x i16> %v247, zeroinitializer
  %v249 = call i16 @llvm.vector.reduce.and.v4i16(<4 x i16> %v248)
  %v250 = icmp uge i64 -1, %v192
  %v251 = select i1 %v250, i64 8589934592, i64 %p0
  %v252 = icmp ult <3 x i32> %v157, %v157
  br label %b240

b239:                                             ; preds = %b195
  %v253 = and i64 %v192, %v192
  br label %b240

b240:                                             ; preds = %b239, %b238
  %v254 = phi <3 x i1> [ %v252, %b238 ], [ zeroinitializer, %b239 ]
  %v255 = phi i32 [ %v190, %b238 ], [ 134217728, %b239 ]
  %v256 = phi i1 [ true, %b238 ], [ false, %b239 ]
  %v257 = call i64 @llvm.abs.i64(i64 %p0, i1 false)
  %v258 = call i1 @f0(i32 %v190, <4 x i32> %v131, i64 %v192, i8 %v228, i64 %v192, <3 x i32> %v157)
  br label %b259

b259:                                             ; preds = %b278, %b240
  %i261 = phi i32 [ 0, %b240 ], [ %v279, %b278 ]
  %c262 = phi <4 x i32> [ %v131, %b240 ], [ <i32 -1, i32 16, i32 -1, i32 32768>, %b278 ]
  %c263 = phi i32 [ %v182, %b240 ], [ %v233, %b278 ]
  %c264 = phi i64 [ %p0, %b240 ], [ %v257, %b278 ]
  %v267 = and i64 %v192, 7
  %v268 = or i64 %v267, 1
  %v269 = mul i64 %v268, 3
  br label %b265

b265:                                             ; preds = %b265, %b259
  %i270 = phi i64 [ 0, %b259 ], [ %v273, %b265 ]
  %c271 = phi double [ %v175, %b259 ], [ %c271, %b265 ]
  %v272 = extractelement <2 x i32> <i32 2, i32 -2147483648>, i32 1
  %v273 = add i64 %i270, 3
  %v274 = icmp ne i64 %v273, %v269
  br i1 %v274, label %b265, label %b266

b266:                                             ; preds = %b265
  %v275 = phi i32 [ 512, %b265 ]
  %v276 = phi i32 [ %v272, %b265 ]
  %v277 = phi i64 [ %i270, %b265 ]
  br i1 %v222, label %b260, label %b278

b278:                                             ; preds = %b266
  %v279 = add i32 %i261, 3
  %v280 = icmp ne i32 %v279, 54
  br i1 %v280, label %b259, label %b260

b260:                                             ; preds = %b278, %b266
  %v281 = phi <4 x i32> [ %v131, %b266 ], [ %v169, %b278 ]
  %v282 = phi i64 [ %c264, %b266 ], [ %v257, %b278 ]
  ret i32 %v190
}

define i32 @main() {
entry:
  %v283 = call i1 @f0(i32 2147483647, <4 x i32> <i32 2147483647, i32 2, i32 -1, i32 -1>, i64 -9223372036854775808, i8 127, i64 -1, <3 x i32> <i32 -1, i32 692073742, i32 2147483647>)
  %v284 = sext i1 %v283 to i64
  %v285 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v286 = mul i64 %v285, 6364136223846793005
  %v287 = xor i64 %v286, %v284
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v287)
  %v288 = call i1 @f0(i32 2147483647, <4 x i32> zeroinitializer, i64 9223372036854775807, i8 126, i64 1, <3 x i32> <i32 -2147483648, i32 1, i32 -1>)
  %v289 = sext i1 %v288 to i64
  %v290 = call i64 @llvm.fshl.i64(i64 %v287, i64 %v287, i64 7)
  %v291 = mul i64 %v290, 6364136223846793005
  %v292 = xor i64 %v291, %v289
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v292)
  %v293 = call i32 @f1(i64 1, <8 x i16> <i16 -1, i16 32767, i16 2910, i16 0, i16 -1, i16 -15537, i16 1, i16 2>, <2 x i64> <i64 9223372036854775807, i64 2305843009213693952>, i16 2, <16 x i8> <i8 44, i8 2, i8 -1, i8 8, i8 32, i8 -1, i8 125, i8 -128, i8 127, i8 -128, i8 -1, i8 92, i8 127, i8 127, i8 -1, i8 127>, <16 x i8> <i8 -128, i8 -1, i8 127, i8 -128, i8 127, i8 1, i8 -1, i8 64, i8 127, i8 70, i8 -1, i8 127, i8 -128, i8 -108, i8 -128, i8 -113>, <4 x i64> zeroinitializer)
  %v294 = zext i32 %v293 to i64
  %v295 = call i64 @llvm.fshl.i64(i64 %v292, i64 %v292, i64 7)
  %v296 = mul i64 %v295, 6364136223846793005
  %v297 = xor i64 %v296, %v294
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v297)
  %v298 = load i16, ptr @g0, align 2
  %v299 = zext i16 %v298 to i64
  %v300 = call i64 @llvm.fshl.i64(i64 %v297, i64 %v297, i64 7)
  %v301 = mul i64 %v300, 6364136223846793005
  %v302 = xor i64 %v301, %v299
  %v303 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 1), align 2
  %v304 = zext i16 %v303 to i64
  %v305 = call i64 @llvm.fshl.i64(i64 %v302, i64 %v302, i64 7)
  %v306 = mul i64 %v305, 6364136223846793005
  %v307 = xor i64 %v306, %v304
  %v308 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 2), align 2
  %v309 = zext i16 %v308 to i64
  %v310 = call i64 @llvm.fshl.i64(i64 %v307, i64 %v307, i64 7)
  %v311 = mul i64 %v310, 6364136223846793005
  %v312 = xor i64 %v311, %v309
  %v313 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 3), align 2
  %v314 = zext i16 %v313 to i64
  %v315 = call i64 @llvm.fshl.i64(i64 %v312, i64 %v312, i64 7)
  %v316 = mul i64 %v315, 6364136223846793005
  %v317 = xor i64 %v316, %v314
  %v318 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 4), align 2
  %v319 = zext i16 %v318 to i64
  %v320 = call i64 @llvm.fshl.i64(i64 %v317, i64 %v317, i64 7)
  %v321 = mul i64 %v320, 6364136223846793005
  %v322 = xor i64 %v321, %v319
  %v323 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 5), align 2
  %v324 = zext i16 %v323 to i64
  %v325 = call i64 @llvm.fshl.i64(i64 %v322, i64 %v322, i64 7)
  %v326 = mul i64 %v325, 6364136223846793005
  %v327 = xor i64 %v326, %v324
  %v328 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 6), align 2
  %v329 = zext i16 %v328 to i64
  %v330 = call i64 @llvm.fshl.i64(i64 %v327, i64 %v327, i64 7)
  %v331 = mul i64 %v330, 6364136223846793005
  %v332 = xor i64 %v331, %v329
  %v333 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 7), align 2
  %v334 = zext i16 %v333 to i64
  %v335 = call i64 @llvm.fshl.i64(i64 %v332, i64 %v332, i64 7)
  %v336 = mul i64 %v335, 6364136223846793005
  %v337 = xor i64 %v336, %v334
  %v338 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 8), align 2
  %v339 = zext i16 %v338 to i64
  %v340 = call i64 @llvm.fshl.i64(i64 %v337, i64 %v337, i64 7)
  %v341 = mul i64 %v340, 6364136223846793005
  %v342 = xor i64 %v341, %v339
  %v343 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 9), align 2
  %v344 = zext i16 %v343 to i64
  %v345 = call i64 @llvm.fshl.i64(i64 %v342, i64 %v342, i64 7)
  %v346 = mul i64 %v345, 6364136223846793005
  %v347 = xor i64 %v346, %v344
  %v348 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 10), align 2
  %v349 = zext i16 %v348 to i64
  %v350 = call i64 @llvm.fshl.i64(i64 %v347, i64 %v347, i64 7)
  %v351 = mul i64 %v350, 6364136223846793005
  %v352 = xor i64 %v351, %v349
  %v353 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 11), align 2
  %v354 = zext i16 %v353 to i64
  %v355 = call i64 @llvm.fshl.i64(i64 %v352, i64 %v352, i64 7)
  %v356 = mul i64 %v355, 6364136223846793005
  %v357 = xor i64 %v356, %v354
  %v358 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 12), align 2
  %v359 = zext i16 %v358 to i64
  %v360 = call i64 @llvm.fshl.i64(i64 %v357, i64 %v357, i64 7)
  %v361 = mul i64 %v360, 6364136223846793005
  %v362 = xor i64 %v361, %v359
  %v363 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 13), align 2
  %v364 = zext i16 %v363 to i64
  %v365 = call i64 @llvm.fshl.i64(i64 %v362, i64 %v362, i64 7)
  %v366 = mul i64 %v365, 6364136223846793005
  %v367 = xor i64 %v366, %v364
  %v368 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 14), align 2
  %v369 = zext i16 %v368 to i64
  %v370 = call i64 @llvm.fshl.i64(i64 %v367, i64 %v367, i64 7)
  %v371 = mul i64 %v370, 6364136223846793005
  %v372 = xor i64 %v371, %v369
  %v373 = load i16, ptr getelementptr inbounds ([16 x i16], ptr @g0, i64 0, i64 15), align 2
  %v374 = zext i16 %v373 to i64
  %v375 = call i64 @llvm.fshl.i64(i64 %v372, i64 %v372, i64 7)
  %v376 = mul i64 %v375, 6364136223846793005
  %v377 = xor i64 %v376, %v374
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v377)
  %v378 = load i32, ptr @g1, align 4
  %v379 = zext i32 %v378 to i64
  %v380 = call i64 @llvm.fshl.i64(i64 %v377, i64 %v377, i64 7)
  %v381 = mul i64 %v380, 6364136223846793005
  %v382 = xor i64 %v381, %v379
  %v383 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 1), align 4
  %v384 = zext i32 %v383 to i64
  %v385 = call i64 @llvm.fshl.i64(i64 %v382, i64 %v382, i64 7)
  %v386 = mul i64 %v385, 6364136223846793005
  %v387 = xor i64 %v386, %v384
  %v388 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 2), align 4
  %v389 = zext i32 %v388 to i64
  %v390 = call i64 @llvm.fshl.i64(i64 %v387, i64 %v387, i64 7)
  %v391 = mul i64 %v390, 6364136223846793005
  %v392 = xor i64 %v391, %v389
  %v393 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 3), align 4
  %v394 = zext i32 %v393 to i64
  %v395 = call i64 @llvm.fshl.i64(i64 %v392, i64 %v392, i64 7)
  %v396 = mul i64 %v395, 6364136223846793005
  %v397 = xor i64 %v396, %v394
  %v398 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 4), align 4
  %v399 = zext i32 %v398 to i64
  %v400 = call i64 @llvm.fshl.i64(i64 %v397, i64 %v397, i64 7)
  %v401 = mul i64 %v400, 6364136223846793005
  %v402 = xor i64 %v401, %v399
  %v403 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 5), align 4
  %v404 = zext i32 %v403 to i64
  %v405 = call i64 @llvm.fshl.i64(i64 %v402, i64 %v402, i64 7)
  %v406 = mul i64 %v405, 6364136223846793005
  %v407 = xor i64 %v406, %v404
  %v408 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 6), align 4
  %v409 = zext i32 %v408 to i64
  %v410 = call i64 @llvm.fshl.i64(i64 %v407, i64 %v407, i64 7)
  %v411 = mul i64 %v410, 6364136223846793005
  %v412 = xor i64 %v411, %v409
  %v413 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 7), align 4
  %v414 = zext i32 %v413 to i64
  %v415 = call i64 @llvm.fshl.i64(i64 %v412, i64 %v412, i64 7)
  %v416 = mul i64 %v415, 6364136223846793005
  %v417 = xor i64 %v416, %v414
  %v418 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 8), align 4
  %v419 = zext i32 %v418 to i64
  %v420 = call i64 @llvm.fshl.i64(i64 %v417, i64 %v417, i64 7)
  %v421 = mul i64 %v420, 6364136223846793005
  %v422 = xor i64 %v421, %v419
  %v423 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 9), align 4
  %v424 = zext i32 %v423 to i64
  %v425 = call i64 @llvm.fshl.i64(i64 %v422, i64 %v422, i64 7)
  %v426 = mul i64 %v425, 6364136223846793005
  %v427 = xor i64 %v426, %v424
  %v428 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 10), align 4
  %v429 = zext i32 %v428 to i64
  %v430 = call i64 @llvm.fshl.i64(i64 %v427, i64 %v427, i64 7)
  %v431 = mul i64 %v430, 6364136223846793005
  %v432 = xor i64 %v431, %v429
  %v433 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 11), align 4
  %v434 = zext i32 %v433 to i64
  %v435 = call i64 @llvm.fshl.i64(i64 %v432, i64 %v432, i64 7)
  %v436 = mul i64 %v435, 6364136223846793005
  %v437 = xor i64 %v436, %v434
  %v438 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 12), align 4
  %v439 = zext i32 %v438 to i64
  %v440 = call i64 @llvm.fshl.i64(i64 %v437, i64 %v437, i64 7)
  %v441 = mul i64 %v440, 6364136223846793005
  %v442 = xor i64 %v441, %v439
  %v443 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 13), align 4
  %v444 = zext i32 %v443 to i64
  %v445 = call i64 @llvm.fshl.i64(i64 %v442, i64 %v442, i64 7)
  %v446 = mul i64 %v445, 6364136223846793005
  %v447 = xor i64 %v446, %v444
  %v448 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 14), align 4
  %v449 = zext i32 %v448 to i64
  %v450 = call i64 @llvm.fshl.i64(i64 %v447, i64 %v447, i64 7)
  %v451 = mul i64 %v450, 6364136223846793005
  %v452 = xor i64 %v451, %v449
  %v453 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g1, i64 0, i64 15), align 4
  %v454 = zext i32 %v453 to i64
  %v455 = call i64 @llvm.fshl.i64(i64 %v452, i64 %v452, i64 7)
  %v456 = mul i64 %v455, 6364136223846793005
  %v457 = xor i64 %v456, %v454
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v457)
  %v458 = load i64, ptr @g2, align 8
  %v459 = call i64 @llvm.fshl.i64(i64 %v457, i64 %v457, i64 7)
  %v460 = mul i64 %v459, 6364136223846793005
  %v461 = xor i64 %v460, %v458
  %v462 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 1), align 8
  %v463 = call i64 @llvm.fshl.i64(i64 %v461, i64 %v461, i64 7)
  %v464 = mul i64 %v463, 6364136223846793005
  %v465 = xor i64 %v464, %v462
  %v466 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 2), align 8
  %v467 = call i64 @llvm.fshl.i64(i64 %v465, i64 %v465, i64 7)
  %v468 = mul i64 %v467, 6364136223846793005
  %v469 = xor i64 %v468, %v466
  %v470 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 3), align 8
  %v471 = call i64 @llvm.fshl.i64(i64 %v469, i64 %v469, i64 7)
  %v472 = mul i64 %v471, 6364136223846793005
  %v473 = xor i64 %v472, %v470
  %v474 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 4), align 8
  %v475 = call i64 @llvm.fshl.i64(i64 %v473, i64 %v473, i64 7)
  %v476 = mul i64 %v475, 6364136223846793005
  %v477 = xor i64 %v476, %v474
  %v478 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 5), align 8
  %v479 = call i64 @llvm.fshl.i64(i64 %v477, i64 %v477, i64 7)
  %v480 = mul i64 %v479, 6364136223846793005
  %v481 = xor i64 %v480, %v478
  %v482 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 6), align 8
  %v483 = call i64 @llvm.fshl.i64(i64 %v481, i64 %v481, i64 7)
  %v484 = mul i64 %v483, 6364136223846793005
  %v485 = xor i64 %v484, %v482
  %v486 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 7), align 8
  %v487 = call i64 @llvm.fshl.i64(i64 %v485, i64 %v485, i64 7)
  %v488 = mul i64 %v487, 6364136223846793005
  %v489 = xor i64 %v488, %v486
  %v490 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 8), align 8
  %v491 = call i64 @llvm.fshl.i64(i64 %v489, i64 %v489, i64 7)
  %v492 = mul i64 %v491, 6364136223846793005
  %v493 = xor i64 %v492, %v490
  %v494 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 9), align 8
  %v495 = call i64 @llvm.fshl.i64(i64 %v493, i64 %v493, i64 7)
  %v496 = mul i64 %v495, 6364136223846793005
  %v497 = xor i64 %v496, %v494
  %v498 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 10), align 8
  %v499 = call i64 @llvm.fshl.i64(i64 %v497, i64 %v497, i64 7)
  %v500 = mul i64 %v499, 6364136223846793005
  %v501 = xor i64 %v500, %v498
  %v502 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 11), align 8
  %v503 = call i64 @llvm.fshl.i64(i64 %v501, i64 %v501, i64 7)
  %v504 = mul i64 %v503, 6364136223846793005
  %v505 = xor i64 %v504, %v502
  %v506 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 12), align 8
  %v507 = call i64 @llvm.fshl.i64(i64 %v505, i64 %v505, i64 7)
  %v508 = mul i64 %v507, 6364136223846793005
  %v509 = xor i64 %v508, %v506
  %v510 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 13), align 8
  %v511 = call i64 @llvm.fshl.i64(i64 %v509, i64 %v509, i64 7)
  %v512 = mul i64 %v511, 6364136223846793005
  %v513 = xor i64 %v512, %v510
  %v514 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 14), align 8
  %v515 = call i64 @llvm.fshl.i64(i64 %v513, i64 %v513, i64 7)
  %v516 = mul i64 %v515, 6364136223846793005
  %v517 = xor i64 %v516, %v514
  %v518 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 15), align 8
  %v519 = call i64 @llvm.fshl.i64(i64 %v517, i64 %v517, i64 7)
  %v520 = mul i64 %v519, 6364136223846793005
  %v521 = xor i64 %v520, %v518
  %v522 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 16), align 8
  %v523 = call i64 @llvm.fshl.i64(i64 %v521, i64 %v521, i64 7)
  %v524 = mul i64 %v523, 6364136223846793005
  %v525 = xor i64 %v524, %v522
  %v526 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 17), align 8
  %v527 = call i64 @llvm.fshl.i64(i64 %v525, i64 %v525, i64 7)
  %v528 = mul i64 %v527, 6364136223846793005
  %v529 = xor i64 %v528, %v526
  %v530 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 18), align 8
  %v531 = call i64 @llvm.fshl.i64(i64 %v529, i64 %v529, i64 7)
  %v532 = mul i64 %v531, 6364136223846793005
  %v533 = xor i64 %v532, %v530
  %v534 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 19), align 8
  %v535 = call i64 @llvm.fshl.i64(i64 %v533, i64 %v533, i64 7)
  %v536 = mul i64 %v535, 6364136223846793005
  %v537 = xor i64 %v536, %v534
  %v538 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 20), align 8
  %v539 = call i64 @llvm.fshl.i64(i64 %v537, i64 %v537, i64 7)
  %v540 = mul i64 %v539, 6364136223846793005
  %v541 = xor i64 %v540, %v538
  %v542 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 21), align 8
  %v543 = call i64 @llvm.fshl.i64(i64 %v541, i64 %v541, i64 7)
  %v544 = mul i64 %v543, 6364136223846793005
  %v545 = xor i64 %v544, %v542
  %v546 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 22), align 8
  %v547 = call i64 @llvm.fshl.i64(i64 %v545, i64 %v545, i64 7)
  %v548 = mul i64 %v547, 6364136223846793005
  %v549 = xor i64 %v548, %v546
  %v550 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 23), align 8
  %v551 = call i64 @llvm.fshl.i64(i64 %v549, i64 %v549, i64 7)
  %v552 = mul i64 %v551, 6364136223846793005
  %v553 = xor i64 %v552, %v550
  %v554 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 24), align 8
  %v555 = call i64 @llvm.fshl.i64(i64 %v553, i64 %v553, i64 7)
  %v556 = mul i64 %v555, 6364136223846793005
  %v557 = xor i64 %v556, %v554
  %v558 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 25), align 8
  %v559 = call i64 @llvm.fshl.i64(i64 %v557, i64 %v557, i64 7)
  %v560 = mul i64 %v559, 6364136223846793005
  %v561 = xor i64 %v560, %v558
  %v562 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 26), align 8
  %v563 = call i64 @llvm.fshl.i64(i64 %v561, i64 %v561, i64 7)
  %v564 = mul i64 %v563, 6364136223846793005
  %v565 = xor i64 %v564, %v562
  %v566 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 27), align 8
  %v567 = call i64 @llvm.fshl.i64(i64 %v565, i64 %v565, i64 7)
  %v568 = mul i64 %v567, 6364136223846793005
  %v569 = xor i64 %v568, %v566
  %v570 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 28), align 8
  %v571 = call i64 @llvm.fshl.i64(i64 %v569, i64 %v569, i64 7)
  %v572 = mul i64 %v571, 6364136223846793005
  %v573 = xor i64 %v572, %v570
  %v574 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 29), align 8
  %v575 = call i64 @llvm.fshl.i64(i64 %v573, i64 %v573, i64 7)
  %v576 = mul i64 %v575, 6364136223846793005
  %v577 = xor i64 %v576, %v574
  %v578 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 30), align 8
  %v579 = call i64 @llvm.fshl.i64(i64 %v577, i64 %v577, i64 7)
  %v580 = mul i64 %v579, 6364136223846793005
  %v581 = xor i64 %v580, %v578
  %v582 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 31), align 8
  %v583 = call i64 @llvm.fshl.i64(i64 %v581, i64 %v581, i64 7)
  %v584 = mul i64 %v583, 6364136223846793005
  %v585 = xor i64 %v584, %v582
  %v586 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 32), align 8
  %v587 = call i64 @llvm.fshl.i64(i64 %v585, i64 %v585, i64 7)
  %v588 = mul i64 %v587, 6364136223846793005
  %v589 = xor i64 %v588, %v586
  %v590 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 33), align 8
  %v591 = call i64 @llvm.fshl.i64(i64 %v589, i64 %v589, i64 7)
  %v592 = mul i64 %v591, 6364136223846793005
  %v593 = xor i64 %v592, %v590
  %v594 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 34), align 8
  %v595 = call i64 @llvm.fshl.i64(i64 %v593, i64 %v593, i64 7)
  %v596 = mul i64 %v595, 6364136223846793005
  %v597 = xor i64 %v596, %v594
  %v598 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 35), align 8
  %v599 = call i64 @llvm.fshl.i64(i64 %v597, i64 %v597, i64 7)
  %v600 = mul i64 %v599, 6364136223846793005
  %v601 = xor i64 %v600, %v598
  %v602 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 36), align 8
  %v603 = call i64 @llvm.fshl.i64(i64 %v601, i64 %v601, i64 7)
  %v604 = mul i64 %v603, 6364136223846793005
  %v605 = xor i64 %v604, %v602
  %v606 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 37), align 8
  %v607 = call i64 @llvm.fshl.i64(i64 %v605, i64 %v605, i64 7)
  %v608 = mul i64 %v607, 6364136223846793005
  %v609 = xor i64 %v608, %v606
  %v610 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 38), align 8
  %v611 = call i64 @llvm.fshl.i64(i64 %v609, i64 %v609, i64 7)
  %v612 = mul i64 %v611, 6364136223846793005
  %v613 = xor i64 %v612, %v610
  %v614 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 39), align 8
  %v615 = call i64 @llvm.fshl.i64(i64 %v613, i64 %v613, i64 7)
  %v616 = mul i64 %v615, 6364136223846793005
  %v617 = xor i64 %v616, %v614
  %v618 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 40), align 8
  %v619 = call i64 @llvm.fshl.i64(i64 %v617, i64 %v617, i64 7)
  %v620 = mul i64 %v619, 6364136223846793005
  %v621 = xor i64 %v620, %v618
  %v622 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 41), align 8
  %v623 = call i64 @llvm.fshl.i64(i64 %v621, i64 %v621, i64 7)
  %v624 = mul i64 %v623, 6364136223846793005
  %v625 = xor i64 %v624, %v622
  %v626 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 42), align 8
  %v627 = call i64 @llvm.fshl.i64(i64 %v625, i64 %v625, i64 7)
  %v628 = mul i64 %v627, 6364136223846793005
  %v629 = xor i64 %v628, %v626
  %v630 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 43), align 8
  %v631 = call i64 @llvm.fshl.i64(i64 %v629, i64 %v629, i64 7)
  %v632 = mul i64 %v631, 6364136223846793005
  %v633 = xor i64 %v632, %v630
  %v634 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 44), align 8
  %v635 = call i64 @llvm.fshl.i64(i64 %v633, i64 %v633, i64 7)
  %v636 = mul i64 %v635, 6364136223846793005
  %v637 = xor i64 %v636, %v634
  %v638 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 45), align 8
  %v639 = call i64 @llvm.fshl.i64(i64 %v637, i64 %v637, i64 7)
  %v640 = mul i64 %v639, 6364136223846793005
  %v641 = xor i64 %v640, %v638
  %v642 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 46), align 8
  %v643 = call i64 @llvm.fshl.i64(i64 %v641, i64 %v641, i64 7)
  %v644 = mul i64 %v643, 6364136223846793005
  %v645 = xor i64 %v644, %v642
  %v646 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 47), align 8
  %v647 = call i64 @llvm.fshl.i64(i64 %v645, i64 %v645, i64 7)
  %v648 = mul i64 %v647, 6364136223846793005
  %v649 = xor i64 %v648, %v646
  %v650 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 48), align 8
  %v651 = call i64 @llvm.fshl.i64(i64 %v649, i64 %v649, i64 7)
  %v652 = mul i64 %v651, 6364136223846793005
  %v653 = xor i64 %v652, %v650
  %v654 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 49), align 8
  %v655 = call i64 @llvm.fshl.i64(i64 %v653, i64 %v653, i64 7)
  %v656 = mul i64 %v655, 6364136223846793005
  %v657 = xor i64 %v656, %v654
  %v658 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 50), align 8
  %v659 = call i64 @llvm.fshl.i64(i64 %v657, i64 %v657, i64 7)
  %v660 = mul i64 %v659, 6364136223846793005
  %v661 = xor i64 %v660, %v658
  %v662 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 51), align 8
  %v663 = call i64 @llvm.fshl.i64(i64 %v661, i64 %v661, i64 7)
  %v664 = mul i64 %v663, 6364136223846793005
  %v665 = xor i64 %v664, %v662
  %v666 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 52), align 8
  %v667 = call i64 @llvm.fshl.i64(i64 %v665, i64 %v665, i64 7)
  %v668 = mul i64 %v667, 6364136223846793005
  %v669 = xor i64 %v668, %v666
  %v670 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 53), align 8
  %v671 = call i64 @llvm.fshl.i64(i64 %v669, i64 %v669, i64 7)
  %v672 = mul i64 %v671, 6364136223846793005
  %v673 = xor i64 %v672, %v670
  %v674 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 54), align 8
  %v675 = call i64 @llvm.fshl.i64(i64 %v673, i64 %v673, i64 7)
  %v676 = mul i64 %v675, 6364136223846793005
  %v677 = xor i64 %v676, %v674
  %v678 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 55), align 8
  %v679 = call i64 @llvm.fshl.i64(i64 %v677, i64 %v677, i64 7)
  %v680 = mul i64 %v679, 6364136223846793005
  %v681 = xor i64 %v680, %v678
  %v682 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 56), align 8
  %v683 = call i64 @llvm.fshl.i64(i64 %v681, i64 %v681, i64 7)
  %v684 = mul i64 %v683, 6364136223846793005
  %v685 = xor i64 %v684, %v682
  %v686 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 57), align 8
  %v687 = call i64 @llvm.fshl.i64(i64 %v685, i64 %v685, i64 7)
  %v688 = mul i64 %v687, 6364136223846793005
  %v689 = xor i64 %v688, %v686
  %v690 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 58), align 8
  %v691 = call i64 @llvm.fshl.i64(i64 %v689, i64 %v689, i64 7)
  %v692 = mul i64 %v691, 6364136223846793005
  %v693 = xor i64 %v692, %v690
  %v694 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 59), align 8
  %v695 = call i64 @llvm.fshl.i64(i64 %v693, i64 %v693, i64 7)
  %v696 = mul i64 %v695, 6364136223846793005
  %v697 = xor i64 %v696, %v694
  %v698 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 60), align 8
  %v699 = call i64 @llvm.fshl.i64(i64 %v697, i64 %v697, i64 7)
  %v700 = mul i64 %v699, 6364136223846793005
  %v701 = xor i64 %v700, %v698
  %v702 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 61), align 8
  %v703 = call i64 @llvm.fshl.i64(i64 %v701, i64 %v701, i64 7)
  %v704 = mul i64 %v703, 6364136223846793005
  %v705 = xor i64 %v704, %v702
  %v706 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 62), align 8
  %v707 = call i64 @llvm.fshl.i64(i64 %v705, i64 %v705, i64 7)
  %v708 = mul i64 %v707, 6364136223846793005
  %v709 = xor i64 %v708, %v706
  %v710 = load i64, ptr getelementptr inbounds ([64 x i64], ptr @g2, i64 0, i64 63), align 8
  %v711 = call i64 @llvm.fshl.i64(i64 %v709, i64 %v709, i64 7)
  %v712 = mul i64 %v711, 6364136223846793005
  %v713 = xor i64 %v712, %v710
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v713)
  %v714 = load i1, ptr @g3, align 1
  %v715 = sext i1 %v714 to i64
  %v716 = call i64 @llvm.fshl.i64(i64 %v713, i64 %v713, i64 7)
  %v717 = mul i64 %v716, 6364136223846793005
  %v718 = xor i64 %v717, %v715
  %v719 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g3, i64 0, i64 1), align 1
  %v720 = sext i1 %v719 to i64
  %v721 = call i64 @llvm.fshl.i64(i64 %v718, i64 %v718, i64 7)
  %v722 = mul i64 %v721, 6364136223846793005
  %v723 = xor i64 %v722, %v720
  %v724 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g3, i64 0, i64 2), align 1
  %v725 = sext i1 %v724 to i64
  %v726 = call i64 @llvm.fshl.i64(i64 %v723, i64 %v723, i64 7)
  %v727 = mul i64 %v726, 6364136223846793005
  %v728 = xor i64 %v727, %v725
  %v729 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g3, i64 0, i64 3), align 1
  %v730 = sext i1 %v729 to i64
  %v731 = call i64 @llvm.fshl.i64(i64 %v728, i64 %v728, i64 7)
  %v732 = mul i64 %v731, 6364136223846793005
  %v733 = xor i64 %v732, %v730
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v733)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.ctpop.v2i64(<2 x i64>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <3 x i32> @llvm.abs.v3i32(<3 x i32>, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <32 x i8> @llvm.ctlz.v32i8(<32 x i8>, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i32> @llvm.abs.v8i32(<8 x i32>, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x i8> @llvm.ctpop.v8i8(<8 x i8>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.vector.reduce.and.v4i16(<4 x i16>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.vector.reduce.mul.v8i16(<8 x i16>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.umax.v4i32(<4 x i32>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fptoui.sat.i8.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.umin.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.uadd.with.overflow.i32(i32, i32) #2

; uselistorder directives
uselistorder ptr @printf, { 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { noinline }
attributes #1 = { alwaysinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
