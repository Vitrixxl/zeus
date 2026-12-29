; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-11/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-11/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [16 x i32] [i32 2147483647, i32 3, i32 -2147483648, i32 683629560, i32 2147483647, i32 -609569784, i32 2, i32 -2147483648, i32 -137493664, i32 -1, i32 1768556373, i32 128, i32 -277561602, i32 2147483647, i32 -2147483648, i32 2]
@g1 = global [32 x i8] c"\01\7F\7F\03\01\00\87@\07\80\80\FF\7F\B7\00\80\7F\02\80\1F\FF\03\7F\1D\94\FF\80\01\C6\E6\80\80"
@g2 = global [8 x i8] c"\BF@\80\80\01\03\FF\01"
@g3 = global [16 x i128] [i128 3, i128 -5372833719408692518, i128 9223372036854775807, i128 -1, i128 -1, i128 -5151152067467196752, i128 -1, i128 9223372036854775807, i128 -9223372036854775808, i128 3, i128 -7463854805540800471, i128 -1, i128 0, i128 -1, i128 -9223372036854775808, i128 -1472146744030721531]
@g4 = global [16 x i32] [i32 -830919601, i32 1, i32 -1743013058, i32 -1, i32 2048, i32 -1, i32 -2147483648, i32 2147483647, i32 -176169032, i32 968817127, i32 -2147483648, i32 0, i32 -2147483648, i32 -1, i32 -2147483648, i32 -1]
@g5 = global [64 x i1] [i1 true, i1 true, i1 true, i1 false, i1 false, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 false, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 true, i1 true, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false, i1 true, i1 true, i1 true, i1 false, i1 false, i1 true, i1 true]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i8 @f0(i32 %p0, i32 %p1, i64 %p2, i32 %p3, i128 %p4) {
entry:
  %v1 = and i64 %p2, 15
  %v2 = getelementptr inbounds i32, ptr @g0, i64 %v1
  %v3 = load i32, ptr %v2, align 4
  %v4 = and i64 %p2, 15
  %v5 = getelementptr inbounds i32, ptr @g4, i64 %v4
  %v6 = load i32, ptr %v5, align 4
  store i128 %p4, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 12), align 16
  %v7 = trunc i32 %v3 to i1
  %v8 = call i1 @llvm.fshr.i1(i1 true, i1 true, i1 %v7)
  %v9 = icmp uge i32 %p1, %p0
  %v10 = trunc i64 %p2 to i32
  %v11 = insertelement <3 x i32> poison, i32 %v10, i32 0
  %v12 = shufflevector <3 x i32> %v11, <3 x i32> poison, <3 x i32> zeroinitializer
  %v13 = add <3 x i32> %v12, <i32 1, i32 1, i32 -1>
  %v14 = select i1 %v9, <3 x i32> %v13, <3 x i32> %v13
  %v15 = and i64 %p2, 15
  %v16 = getelementptr inbounds i32, ptr @g4, i64 %v15
  store i32 %v6, ptr %v16, align 4
  %v17 = and i64 %p2, 7
  %v18 = getelementptr inbounds i8, ptr @g2, i64 %v17
  %v19 = load i8, ptr %v18, align 1
  %v20 = and i32 -386521174, 15
  switch i32 %v20, label %b22 [
    i32 7, label %b23
    i32 6, label %b24
    i32 15, label %b25
    i32 8, label %b26
  ]

b23:                                              ; preds = %entry
  %v27 = icmp uge i64 0, %p2
  %v28 = trunc i32 %v10 to i16
  %v29 = insertelement <8 x i16> poison, i16 %v28, i32 0
  %v30 = shufflevector <8 x i16> %v29, <8 x i16> poison, <8 x i32> zeroinitializer
  %v31 = add <8 x i16> %v30, zeroinitializer
  %v32 = icmp ugt <8 x i16> %v31, %v31
  %v33 = select <8 x i1> %v32, <8 x i16> %v31, <8 x i16> %v31
  br label %b21

b24:                                              ; preds = %entry
  %v34 = add i8 %v19, %v19
  store i128 %p4, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 9), align 16
  br label %b21

b25:                                              ; preds = %entry
  %v35 = lshr i32 %p1, 2
  %v36 = lshr i32 %v3, 2
  %v37 = add nuw i32 %v35, %v36
  %v38 = sub nsw i32 %v35, %v36
  %v39 = insertelement <2 x i32> poison, i32 %p1, i32 0
  %v40 = shufflevector <2 x i32> %v39, <2 x i32> poison, <2 x i32> zeroinitializer
  %v41 = add <2 x i32> %v40, zeroinitializer
  %v42 = icmp uge <2 x i32> <i32 -2147483648, i32 -1>, %v41
  br label %b21

b26:                                              ; preds = %entry
  %v43 = trunc i128 %p4 to i64
  %v44 = insertelement <4 x i64> poison, i64 %v43, i32 0
  %v45 = shufflevector <4 x i64> %v44, <4 x i64> poison, <4 x i32> zeroinitializer
  %v46 = add <4 x i64> %v45, zeroinitializer
  %v47 = call <4 x i64> @llvm.smax.v4i64(<4 x i64> %v46, <4 x i64> %v46)
  br label %b21

b22:                                              ; preds = %entry
  br label %b21

b21:                                              ; preds = %b22, %b26, %b25, %b24, %b23
  %v48 = phi i1 [ %v8, %b23 ], [ %v9, %b24 ], [ %v9, %b25 ], [ %v9, %b26 ], [ %v9, %b22 ]
  %v49 = phi <8 x i16> [ %v31, %b23 ], [ <i16 32767, i16 512, i16 1, i16 -32768, i16 2048, i16 -32768, i16 -1, i16 1591>, %b24 ], [ <i16 -1, i16 -7778, i16 11943, i16 3, i16 1, i16 32767, i16 -32768, i16 -1>, %b25 ], [ zeroinitializer, %b26 ], [ <i16 1, i16 -1, i16 -32768, i16 -32768, i16 32767, i16 -1, i16 -1, i16 -1>, %b22 ]
  %v50 = phi i16 [ %v28, %b23 ], [ -1, %b24 ], [ 2, %b25 ], [ 0, %b26 ], [ 32767, %b22 ]
  ret i8 %v19
}

; Function Attrs: alwaysinline
define <8 x i16> @f1(i64 %p0, i64 %p1, i32 %p2, <16 x i16> %p3, i64 %p4, i64 %p5, i8 %p6) #0 {
entry:
  %v51 = trunc i8 %p6 to i1
  br i1 %v51, label %b52, label %b53

b52:                                              ; preds = %entry
  %v55 = trunc i64 %p5 to i8
  %v56 = insertelement <32 x i8> poison, i8 %v55, i32 0
  %v57 = shufflevector <32 x i8> %v56, <32 x i8> poison, <32 x i32> zeroinitializer
  %v58 = add <32 x i8> %v57, <i8 127, i8 -105, i8 -128, i8 1, i8 -128, i8 4, i8 -128, i8 -1, i8 -1, i8 127, i8 -128, i8 -128, i8 3, i8 1, i8 127, i8 127, i8 8, i8 127, i8 64, i8 0, i8 85, i8 3, i8 1, i8 1, i8 127, i8 16, i8 -128, i8 2, i8 127, i8 93, i8 1, i8 -1>
  %v59 = zext <32 x i8> %v58 to <32 x i16>
  %v60 = trunc i64 %p1 to i32
  %v61 = insertelement <4 x i32> poison, i32 %v60, i32 0
  %v62 = shufflevector <4 x i32> %v61, <4 x i32> poison, <4 x i32> zeroinitializer
  %v63 = add <4 x i32> %v62, <i32 4194304, i32 -2147483648, i32 -92185478, i32 1>
  %v64 = shufflevector <4 x i32> %v63, <4 x i32> %v63, <4 x i32> <i32 3, i32 2, i32 1, i32 0>
  br label %b54

b53:                                              ; preds = %entry
  %v65 = xor i1 true, %v51
  br label %b54

b54:                                              ; preds = %b53, %b52
  %v66 = phi <32 x i16> [ %v59, %b52 ], [ <i16 0, i16 16384, i16 409, i16 -1, i16 -32768, i16 3, i16 -32768, i16 -32768, i16 -32768, i16 -32768, i16 -1, i16 32767, i16 -11839, i16 1, i16 32767, i16 2, i16 0, i16 -32768, i16 19301, i16 0, i16 -32768, i16 32767, i16 8192, i16 2, i16 2048, i16 27550, i16 8192, i16 3, i16 2, i16 -32768, i16 -1, i16 -1>, %b53 ]
  %v67 = icmp sle i32 %p2, %p2
  %v68 = icmp ule i64 %p4, %p4
  %v69 = select i1 %v68, i64 %p5, i64 %p1
  %v70 = call i8 @llvm.ctpop.i8(i8 %p6)
  %v71 = and i64 %p1, 15
  switch i64 %v71, label %b73 [
    i64 7, label %b74
    i64 5, label %b75
    i64 13, label %b76
    i64 8, label %b74
    i64 3, label %b75
    i64 15, label %b76
  ]

b74:                                              ; preds = %b54, %b54
  %v77 = and i64 %v69, 15
  switch i64 %v77, label %b79 [
    i64 8, label %b80
    i64 15, label %b81
    i64 6, label %b82
    i64 5, label %b83
    i64 14, label %b80
    i64 10, label %b81
    i64 9, label %b82
    i64 3, label %b83
    i64 0, label %b80
  ]

b80:                                              ; preds = %b74, %b74, %b74
  %v84 = call i64 @llvm.abs.i64(i64 %p1, i1 false)
  br label %b78

b81:                                              ; preds = %b74, %b74
  %v85 = and i64 %p4, 7
  %v86 = getelementptr inbounds i8, ptr @g2, i64 %v85
  store i8 %v70, ptr %v86, align 1
  %v87 = and i64 %p5, 15
  %v88 = getelementptr inbounds i32, ptr @g4, i64 %v87
  store i32 %p2, ptr %v88, align 4
  br label %b78

b82:                                              ; preds = %b74, %b74
  %v89 = insertelement <2 x i32> poison, i32 %p2, i32 0
  %v90 = shufflevector <2 x i32> %v89, <2 x i32> poison, <2 x i32> zeroinitializer
  %v91 = add <2 x i32> %v90, zeroinitializer
  %v92 = or <2 x i32> <i32 0, i32 -1>, splat (i32 1)
  %v93 = urem <2 x i32> %v91, %v92
  %v94 = or i8 %p6, 1
  %v95 = lshr i8 %v70, 1
  %v96 = srem i8 %v95, %v94
  br label %b78

b83:                                              ; preds = %b74, %b74
  %v97 = mul i32 %p2, %p2
  %v98 = sext i1 %v51 to i8
  %v99 = insertelement <8 x i8> poison, i8 %v98, i32 0
  %v100 = shufflevector <8 x i8> %v99, <8 x i8> poison, <8 x i32> zeroinitializer
  %v101 = add <8 x i8> %v100, <i8 127, i8 -128, i8 -114, i8 -1, i8 -1, i8 127, i8 64, i8 2>
  %v102 = call i8 @llvm.vector.reduce.add.v8i8(<8 x i8> %v101)
  br label %b78

b79:                                              ; preds = %b74
  %v103 = lshr i64 %p1, 2
  %v104 = lshr i64 %p4, 2
  %v105 = add nuw i64 %v103, %v104
  %v106 = sub nsw i64 %v103, %v104
  %v107 = sub i32 %p2, %p2
  br label %b78

b78:                                              ; preds = %b79, %b83, %b82, %b81, %b80
  %v108 = phi i64 [ %v84, %b80 ], [ %p4, %b81 ], [ %p5, %b82 ], [ %v69, %b83 ], [ %v106, %b79 ]
  %v109 = phi i64 [ %p5, %b80 ], [ %p5, %b81 ], [ %v69, %b82 ], [ %p5, %b83 ], [ %v105, %b79 ]
  br label %b72

b75:                                              ; preds = %b54, %b54
  %v110 = and <16 x i16> %p3, splat (i16 15)
  %v111 = ashr <16 x i16> %p3, %v110
  br label %b72

b76:                                              ; preds = %b54, %b54
  %v112 = and i64 %p1, 63
  %v113 = getelementptr inbounds i1, ptr @g5, i64 %v112
  store i1 %v68, ptr %v113, align 1
  br label %b72

b73:                                              ; preds = %b54
  %v114 = mul i32 %p2, %p2
  %v115 = and i64 %p0, 31
  %v116 = getelementptr inbounds i8, ptr @g1, i64 %v115
  %v117 = load i8, ptr %v116, align 1
  store i8 %p6, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 5), align 1
  br label %b72

b72:                                              ; preds = %b73, %b76, %b75, %b78
  %v118 = phi i64 [ %v69, %b78 ], [ %v69, %b75 ], [ %p4, %b76 ], [ %p4, %b73 ]
  %v119 = sub i32 %p2, -2147483648
  %v120 = and i64 %p5, 15
  %v121 = getelementptr inbounds i128, ptr @g3, i64 %v120
  %v122 = load i128, ptr %v121, align 16
  br i1 %v67, label %b123, label %b124

b123:                                             ; preds = %b72
  %v126 = and i64 %p4, 7
  %v127 = getelementptr inbounds i8, ptr @g2, i64 %v126
  store i8 %v70, ptr %v127, align 1
  %v130 = insertelement <2 x i64> poison, i64 %p5, i32 0
  %v131 = shufflevector <2 x i64> %v130, <2 x i64> poison, <2 x i32> zeroinitializer
  %v132 = add <2 x i64> %v131, <i64 -9223372036854775808, i64 2097152>
  %v133 = zext i8 %p6 to i32
  %v134 = insertelement <2 x i32> poison, i32 %v133, i32 0
  %v135 = shufflevector <2 x i32> %v134, <2 x i32> poison, <2 x i32> zeroinitializer
  %v136 = add <2 x i32> %v135, zeroinitializer
  br label %b128

b128:                                             ; preds = %b149, %b123
  %i137 = phi i64 [ 0, %b123 ], [ %v155, %b149 ]
  %c138 = phi i32 [ %v119, %b123 ], [ %v133, %b149 ]
  %c139 = phi <2 x i64> [ %v132, %b123 ], [ %c139, %b149 ]
  %c140 = phi <2 x i32> [ %v136, %b123 ], [ %v136, %b149 ]
  %v141 = call i8 @f0(i32 %v133, i32 %p2, i64 %v118, i32 %p2, i128 %v122)
  %v142 = icmp slt i128 %v122, %v122
  %v143 = select i1 %v142, i128 1, i128 %v122
  %v144 = and i64 -1, 15
  %v145 = getelementptr inbounds i32, ptr @g0, i64 %v144
  store i32 %c138, ptr %v145, align 4
  %v146 = call i64 @llvm.abs.i64(i64 %v118, i1 false)
  %v147 = or <2 x i32> %c140, splat (i32 1)
  %v148 = urem <2 x i32> %c140, %v147
  br i1 %v67, label %b129, label %b149

b149:                                             ; preds = %b128
  %v150 = trunc i64 %p0 to i16
  %v151 = insertelement <8 x i16> poison, i16 %v150, i32 0
  %v152 = shufflevector <8 x i16> %v151, <8 x i16> poison, <8 x i32> zeroinitializer
  %v153 = add <8 x i16> %v152, <i16 1, i16 -1, i16 2, i16 32767, i16 -3762, i16 -32768, i16 -32768, i16 -1>
  %v154 = mul <8 x i16> <i16 8224, i16 -1, i16 -1, i16 -19851, i16 -32768, i16 1, i16 -19514, i16 2>, %v153
  %v155 = add i64 %i137, 3
  %v156 = icmp ult i64 %v155, 54
  br i1 %v156, label %b128, label %b129

b129:                                             ; preds = %b149, %b128
  %v157 = phi <2 x i64> [ %v132, %b128 ], [ %c139, %b149 ]
  br i1 %v68, label %b158, label %b159

b158:                                             ; preds = %b129
  %v161 = icmp ne i32 %p2, 4194304
  %v162 = select i1 %v161, i32 %p2, i32 %p2
  br label %b160

b159:                                             ; preds = %b129
  %v163 = call i128 @llvm.fshl.i128(i128 9223372036854775807, i128 9223372036854775807, i128 %v122)
  br label %b160

b160:                                             ; preds = %b159, %b158
  %v164 = phi i1 [ %v68, %b158 ], [ %v67, %b159 ]
  %v165 = phi i32 [ %v162, %b158 ], [ %v119, %b159 ]
  %v166 = phi i1 [ %v161, %b158 ], [ true, %b159 ]
  br label %b125

b124:                                             ; preds = %b72
  %v167 = lshr i32 -310669814, 1
  %v168 = srem i32 %v167, 100
  %v169 = and i32 %v119, %v119
  br label %b125

b125:                                             ; preds = %b124, %b160
  %v170 = phi i32 [ %v119, %b160 ], [ %v169, %b124 ]
  %v171 = icmp eq i32 %v119, %v170
  %v172 = select i1 %v171, i32 %v119, i32 %v119
  %v173 = trunc i32 %p2 to i8
  %v174 = insertelement <16 x i8> poison, i8 %v173, i32 0
  %v175 = shufflevector <16 x i8> %v174, <16 x i8> poison, <16 x i32> zeroinitializer
  %v176 = add <16 x i8> %v175, zeroinitializer
  %v177 = mul <16 x i8> zeroinitializer, %v176
  %v178 = sub <16 x i16> %p3, %p3
  %v179 = icmp sgt i1 %v67, %v171
  %v180 = select i1 %v179, i1 %v179, i1 %v68
  %v181 = zext i32 %v172 to i128
  %v182 = add i64 %p5, 3
  %v183 = mul i64 %v182, %v118
  %v184 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 6), align 4
  %v185 = udiv i32 1543329140, 2
  %v186 = add i32 %v184, %v185
  %v187 = call i8 @f0(i32 %v184, i32 %v185, i64 %v182, i32 %v186, i128 %v181)
  br i1 false, label %b188, label %b189

b188:                                             ; preds = %b125
  br i1 %v180, label %b191, label %b192

b191:                                             ; preds = %b188
  %v194 = and i32 %v185, 31
  %v195 = ashr i32 %p2, %v194
  %v196 = icmp slt <16 x i8> %v177, %v177
  %v197 = select <16 x i1> %v196, <16 x i8> %v177, <16 x i8> %v176
  %v198 = and i64 %v69, 15
  %v199 = getelementptr inbounds i32, ptr @g4, i64 %v198
  store i32 %v184, ptr %v199, align 4
  br label %b193

b192:                                             ; preds = %b188
  %v200 = xor i64 %p1, %v183
  %v201 = or i32 %v186, %v170
  %v202 = trunc i32 %v201 to i8
  %v203 = insertelement <32 x i8> poison, i8 %v202, i32 0
  %v204 = shufflevector <32 x i8> %v203, <32 x i8> poison, <32 x i32> zeroinitializer
  %v205 = add <32 x i8> %v204, <i8 1, i8 -128, i8 127, i8 2, i8 -1, i8 -1, i8 -101, i8 -81, i8 1, i8 0, i8 -128, i8 50, i8 118, i8 -128, i8 1, i8 3, i8 127, i8 2, i8 -15, i8 4, i8 -1, i8 127, i8 127, i8 8, i8 8, i8 -1, i8 127, i8 2, i8 87, i8 2, i8 89, i8 -1>
  %v206 = shufflevector <32 x i8> %v205, <32 x i8> %v205, <32 x i32> <i32 31, i32 30, i32 29, i32 28, i32 27, i32 26, i32 25, i32 24, i32 23, i32 22, i32 21, i32 20, i32 19, i32 18, i32 17, i32 16, i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %v207 = sub i8 %v70, %v187
  %v208 = mul i64 %v69, %v183
  br label %b193

b193:                                             ; preds = %b192, %b191
  %v209 = phi i32 [ %v185, %b191 ], [ %v186, %b192 ]
  %v210 = phi i32 [ %v186, %b191 ], [ %v186, %b192 ]
  %v211 = trunc i64 %v182 to i32
  %v212 = insertelement <3 x i32> poison, i32 %v211, i32 0
  %v213 = shufflevector <3 x i32> %v212, <3 x i32> poison, <3 x i32> zeroinitializer
  %v214 = add <3 x i32> %v213, zeroinitializer
  %v215 = xor <3 x i32> %v214, %v214
  %v216 = zext i64 %v182 to i128
  %v217 = and i32 %v209, %v210
  %v218 = sext i8 %v173 to i64
  %v219 = insertelement <2 x i64> poison, i64 %v218, i32 0
  %v220 = shufflevector <2 x i64> %v219, <2 x i64> poison, <2 x i32> zeroinitializer
  %v221 = add <2 x i64> %v220, <i64 -1, i64 9223372036854775807>
  %v222 = call <2 x i64> @llvm.abs.v2i64(<2 x i64> %v221, i1 false)
  br label %b190

b189:                                             ; preds = %b125
  %v223 = icmp ult i32 %v186, %v185
  %v224 = and i64 %v118, 15
  %v225 = getelementptr inbounds i32, ptr @g4, i64 %v224
  %v226 = load i32, ptr %v225, align 4
  %v227 = sub i32 %v185, %p2
  call void @llvm.memset.p0.i64(ptr @g0, i8 %v173, i64 32, i1 false)
  br label %b190

b190:                                             ; preds = %b189, %b193
  %v228 = phi i32 [ %v210, %b193 ], [ %v227, %b189 ]
  %v229 = phi <2 x i64> [ %v221, %b193 ], [ <i64 -9223372036854775808, i64 7182042478114122451>, %b189 ]
  %v230 = phi <2 x i64> [ %v222, %b193 ], [ <i64 -2471807922175166509, i64 -1>, %b189 ]
  %v231 = zext i1 %v179 to i16
  %v232 = insertelement <8 x i16> poison, i16 %v231, i32 0
  %v233 = shufflevector <8 x i16> %v232, <8 x i16> poison, <8 x i32> zeroinitializer
  %v234 = add <8 x i16> %v233, <i16 8192, i16 3, i16 1, i16 -1, i16 -21441, i16 32767, i16 0, i16 -1>
  ret <8 x i16> %v234
}

; Function Attrs: noinline
define i1 @f2(i8 %p0) #1 {
entry:
  %v235 = zext i8 %p0 to i64
  %v236 = and i64 %v235, 63
  %v237 = ashr i64 -9223372036854775808, %v236
  %v238 = trunc i64 %v235 to i16
  %v239 = insertelement <16 x i16> poison, i16 %v238, i32 0
  %v240 = shufflevector <16 x i16> %v239, <16 x i16> poison, <16 x i32> zeroinitializer
  %v241 = add <16 x i16> %v240, zeroinitializer
  %v242 = sub <16 x i16> %v241, %v241
  %v243 = call i64 @llvm.bitreverse.i64(i64 %v235)
  %v244 = sext i8 %p0 to i64
  %v245 = insertelement <4 x i64> poison, i64 %v244, i32 0
  %v246 = shufflevector <4 x i64> %v245, <4 x i64> poison, <4 x i32> zeroinitializer
  %v247 = add <4 x i64> %v246, <i64 3, i64 1303772395491816015, i64 3, i64 -1>
  %v248 = icmp ugt <4 x i64> %v247, %v247
  %v249 = trunc i64 %v237 to i1
  %v250 = xor i1 %v249, %v249
  %v251 = and i1 %v250, false
  %v252 = ashr i1 %v250, %v251
  %v253 = call i8 @llvm.ctpop.i8(i8 %p0)
  %v254 = sext i8 %p0 to i32
  %v255 = insertelement <8 x i32> zeroinitializer, i32 %v254, i32 1
  %v256 = add i64 %v243, %v244
  %v257 = xor i64 -1, %v243
  %v258 = sext i1 %v250 to i32
  %v259 = insertelement <2 x i32> poison, i32 %v258, i32 0
  %v260 = shufflevector <2 x i32> %v259, <2 x i32> poison, <2 x i32> zeroinitializer
  %v261 = add <2 x i32> %v260, zeroinitializer
  %v262 = call <2 x i32> @llvm.bitreverse.v2i32(<2 x i32> %v261)
  %v263 = trunc i64 %v256 to i16
  %v264 = insertelement <8 x i16> poison, i16 %v263, i32 0
  %v265 = shufflevector <8 x i16> %v264, <8 x i16> poison, <8 x i32> zeroinitializer
  %v266 = add <8 x i16> %v265, <i16 -32768, i16 -32768, i16 -32768, i16 -1, i16 32767, i16 12845, i16 256, i16 3>
  %v267 = icmp sle <8 x i16> %v266, %v266
  %v268 = select <8 x i1> %v267, <8 x i16> %v266, <8 x i16> %v266
  store i32 %v254, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 2), align 4
  %v269 = or i64 %v244, 9223372036854775807
  %v270 = trunc i64 %v235 to i32
  %v271 = insertelement <4 x i32> poison, i32 %v270, i32 0
  %v272 = shufflevector <4 x i32> %v271, <4 x i32> poison, <4 x i32> zeroinitializer
  %v273 = add <4 x i32> %v272, <i32 1, i32 2147483647, i32 3, i32 1>
  %v274 = or <4 x i32> %v273, splat (i32 1)
  %v275 = lshr <4 x i32> zeroinitializer, splat (i32 1)
  %v276 = srem <4 x i32> %v275, %v274
  %v277 = zext i64 %v257 to i128
  store i128 %v277, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 4), align 16
  %v278 = trunc i32 %v254 to i8
  %v279 = insertelement <8 x i8> poison, i8 %v278, i32 0
  %v280 = shufflevector <8 x i8> %v279, <8 x i8> poison, <8 x i32> zeroinitializer
  %v281 = add <8 x i8> %v280, zeroinitializer
  %v282 = mul <8 x i8> %v281, %v281
  %v283 = and i8 4, 15
  switch i8 %v283, label %b285 [
    i8 9, label %b286
    i8 0, label %b287
    i8 13, label %b288
    i8 4, label %b289
    i8 3, label %b286
    i8 1, label %b287
    i8 12, label %b288
  ]

b286:                                             ; preds = %entry, %entry
  %v290 = and i64 %v269, 15
  %v291 = getelementptr inbounds i32, ptr @g0, i64 %v290
  store i32 %v270, ptr %v291, align 4
  %v292 = lshr i32 %v258, 2
  %v293 = lshr i32 %v258, 2
  %v294 = add nsw i32 %v292, %v293
  %v295 = sub nsw i32 %v292, %v293
  br label %b284

b287:                                             ; preds = %entry, %entry
  %v296 = trunc i64 %v243 to i8
  %v297 = insertelement <16 x i8> poison, i8 %v296, i32 0
  %v298 = shufflevector <16 x i8> %v297, <16 x i8> poison, <16 x i32> zeroinitializer
  %v299 = add <16 x i8> %v298, <i8 1, i8 -1, i8 127, i8 -1, i8 2, i8 0, i8 127, i8 -128, i8 -86, i8 -128, i8 -128, i8 16, i8 127, i8 -128, i8 2, i8 -1>
  %v300 = sub <16 x i8> %v299, %v299
  %v301 = and i64 -9223372036854775808, 15
  %v302 = getelementptr inbounds i128, ptr @g3, i64 %v301
  store i128 %v277, ptr %v302, align 16
  br label %b284

b288:                                             ; preds = %entry, %entry
  %v303 = and i64 %v269, 15
  %v304 = getelementptr inbounds i32, ptr @g4, i64 %v303
  store i32 %v258, ptr %v304, align 4
  br label %b284

b289:                                             ; preds = %entry
  %v305 = xor i32 -1, %v258
  br label %b284

b285:                                             ; preds = %entry
  %v306 = and i64 %v257, 15
  %v307 = getelementptr inbounds i32, ptr @g4, i64 %v306
  store i32 %v270, ptr %v307, align 4
  %v308 = trunc i128 %v277 to i8
  %v309 = insertelement <16 x i8> poison, i8 %v308, i32 0
  %v310 = shufflevector <16 x i8> %v309, <16 x i8> poison, <16 x i32> zeroinitializer
  %v311 = add <16 x i8> %v310, <i8 -1, i8 2, i8 32, i8 -128, i8 32, i8 127, i8 -1, i8 1, i8 -128, i8 -1, i8 -128, i8 -1, i8 -128, i8 60, i8 -128, i8 -128>
  %v312 = shufflevector <16 x i8> %v311, <16 x i8> %v311, <16 x i32> <i32 0, i32 17, i32 2, i32 19, i32 4, i32 21, i32 6, i32 23, i32 8, i32 25, i32 10, i32 27, i32 12, i32 29, i32 14, i32 31>
  br label %b284

b284:                                             ; preds = %b285, %b289, %b288, %b287, %b286
  %v313 = phi i32 [ %v294, %b286 ], [ 32768, %b287 ], [ %v270, %b288 ], [ %v270, %b289 ], [ %v270, %b285 ]
  %v314 = icmp slt <4 x i32> %v276, %v273
  %v315 = select <4 x i1> %v314, <4 x i32> %v273, <4 x i32> %v276
  %v316 = lshr <2 x i32> %v262, splat (i32 2)
  %v317 = lshr <2 x i32> %v261, splat (i32 2)
  %v318 = add nsw <2 x i32> %v316, %v317
  %v319 = sub nsw <2 x i32> %v316, %v317
  %v320 = icmp ugt i32 %v258, %v254
  %v321 = select i1 %v320, i32 %v258, i32 %v254
  %v322 = or i16 %v238, 1
  %v323 = urem i16 %v238, %v322
  %v324 = and i64 %v269, 63
  %v325 = getelementptr inbounds i1, ptr @g5, i64 %v324
  store i1 %v249, ptr %v325, align 1
  %v326 = and i1 %v250, false
  %v327 = shl i1 false, %v326
  %v328 = and <4 x i32> <i32 -1, i32 1641252467, i32 268435456, i32 2147483647>, splat (i32 31)
  %v329 = shl <4 x i32> %v315, %v328
  %v330 = and i64 %v269, 15
  %v331 = getelementptr inbounds i32, ptr @g4, i64 %v330
  %v332 = load i32, ptr %v331, align 4
  %v333 = and i32 %v313, 1
  %v334 = insertelement <2 x i32> %v318, i32 %v332, i32 %v333
  %v335 = call i1 @llvm.ctpop.i1(i1 %v250)
  %v336 = and i64 %v269, 31
  %v337 = getelementptr inbounds i8, ptr @g1, i64 %v336
  %v338 = load i8, ptr %v337, align 1
  %v339 = and i1 %v250, false
  %v340 = ashr i1 %v249, %v339
  %v341 = xor i64 2089865686516476408, %v257
  %v342 = icmp ult <4 x i64> %v247, %v247
  %v343 = icmp sge i64 %v244, %v256
  %v344 = and i64 4533174054896531358, 15
  %v345 = getelementptr inbounds i32, ptr @g0, i64 %v344
  %v346 = load i32, ptr %v345, align 4
  %v347 = trunc i128 %v277 to i8
  %v348 = trunc i128 %v277 to i64
  %v349 = insertelement <2 x i64> poison, i64 %v348, i32 0
  %v350 = shufflevector <2 x i64> %v349, <2 x i64> poison, <2 x i32> zeroinitializer
  %v351 = add <2 x i64> %v350, zeroinitializer
  %v352 = sub <2 x i64> %v351, %v351
  %v353 = add i32 %v321, %v313
  br label %b354

b354:                                             ; preds = %b364, %b284
  %i356 = phi i32 [ 0, %b284 ], [ %v389, %b364 ]
  %c357 = phi i16 [ %v238, %b284 ], [ %v238, %b364 ]
  %c358 = phi i8 [ %v347, %b284 ], [ %c358, %b364 ]
  %v359 = add i64 %v257, %v257
  %v360 = call i64 @llvm.usub.sat.i64(i64 %v348, i64 %v269)
  br i1 %v249, label %b355, label %b361

b361:                                             ; preds = %b354
  br i1 %v250, label %b362, label %b363

b362:                                             ; preds = %b361
  %v365 = and i64 %v235, 63
  %v366 = getelementptr inbounds i1, ptr @g5, i64 %v365
  store i1 %v327, ptr %v366, align 1
  %v367 = insertelement <32 x i8> poison, i8 %p0, i32 0
  %v368 = shufflevector <32 x i8> %v367, <32 x i8> poison, <32 x i32> zeroinitializer
  %v369 = add <32 x i8> %v368, zeroinitializer
  %v370 = shufflevector <32 x i8> %v369, <32 x i8> <i8 127, i8 -128, i8 -128, i8 1, i8 28, i8 1, i8 16, i8 0, i8 1, i8 -128, i8 3, i8 -128, i8 16, i8 -48, i8 -128, i8 1, i8 -1, i8 -128, i8 127, i8 -128, i8 18, i8 3, i8 127, i8 3, i8 115, i8 24, i8 -128, i8 -48, i8 -1, i8 -128, i8 -1, i8 -34>, <32 x i32> <i32 31, i32 30, i32 29, i32 28, i32 27, i32 26, i32 25, i32 24, i32 23, i32 22, i32 21, i32 20, i32 19, i32 18, i32 17, i32 16, i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %v371 = insertelement <4 x i64> %v247, i64 %v348, i32 0
  br label %b364

b363:                                             ; preds = %b361
  %v372 = icmp sgt i64 %v360, -1
  %v373 = select i1 %v372, i64 %v359, i64 %v348
  %v374 = call i16 @llvm.uadd.sat.i16(i16 %v323, i16 %v323)
  %v375 = call i8 @llvm.vector.reduce.smin.v8i8(<8 x i8> %v281)
  br i1 %v340, label %b376, label %b378

b376:                                             ; preds = %b363
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g4, i64 50, i1 false)
  %v379 = trunc i64 %v360 to i32
  br label %b378

b378:                                             ; preds = %b376, %b363
  %v380 = phi i32 [ %v353, %b363 ], [ %v379, %b376 ]
  %v381 = phi i32 [ %v346, %b363 ], [ %i356, %b376 ]
  br label %b364

b364:                                             ; preds = %b378, %b362
  %v382 = phi <4 x i64> [ %v247, %b362 ], [ %v247, %b378 ]
  %v383 = phi <32 x i8> [ %v369, %b362 ], [ <i8 0, i8 2, i8 0, i8 -1, i8 127, i8 1, i8 2, i8 127, i8 83, i8 -128, i8 8, i8 104, i8 127, i8 -128, i8 1, i8 32, i8 127, i8 -128, i8 2, i8 -1, i8 127, i8 -128, i8 1, i8 -1, i8 16, i8 32, i8 -84, i8 0, i8 64, i8 -1, i8 127, i8 -1>, %b378 ]
  %v384 = phi <32 x i8> [ %v370, %b362 ], [ zeroinitializer, %b378 ]
  %v385 = call i32 @llvm.ssub.sat.i32(i32 %v346, i32 -1)
  %v386 = and i64 %v256, 15
  %v387 = getelementptr inbounds i32, ptr @g4, i64 %v386
  %v388 = load i32, ptr %v387, align 4
  %v389 = add i32 %i356, 1
  %v390 = icmp ne i32 %v389, 32
  br i1 %v390, label %b354, label %b355

b355:                                             ; preds = %b364, %b354
  %v391 = phi i32 [ 1617547626, %b354 ], [ %v385, %b364 ]
  %v392 = phi i32 [ %i356, %b354 ], [ %i356, %b364 ]
  %v393 = phi i16 [ %v263, %b354 ], [ %v323, %b364 ]
  ret i1 %v340
}

; Function Attrs: alwaysinline
define <8 x i32> @f3(i128 %p0, i64 %p1, i64 %p2, i64 %p3, <4 x i16> %p4, i64 %p5, i32 %p6) #0 {
entry:
  %v394 = trunc i64 %p2 to i8
  call void @llvm.memset.p0.i64(ptr @g1, i8 %v394, i64 28, i1 false)
  %v395 = trunc i64 %p5 to i16
  %v396 = icmp sgt i16 %v395, %v395
  %v397 = call i32 @llvm.smax.i32(i32 %p6, i32 %p6)
  %v398 = zext i32 %v397 to i64
  %v399 = insertelement <4 x i64> poison, i64 %v398, i32 0
  %v400 = shufflevector <4 x i64> %v399, <4 x i64> poison, <4 x i32> zeroinitializer
  %v401 = add <4 x i64> %v400, <i64 -1691899404736072813, i64 4503599627370496, i64 9223372036854775807, i64 0>
  %v402 = trunc <4 x i64> %v401 to <4 x i32>
  %v403 = icmp ugt i8 %v394, %v394
  %v404 = call i64 @llvm.ssub.sat.i64(i64 %p2, i64 %v398)
  %v405 = icmp sgt i32 %p6, 0
  %v406 = select i1 %v405, i16 %v395, i16 %v395
  %v407 = trunc i64 %p2 to i32
  %v408 = insertelement <8 x i32> poison, i32 %v407, i32 0
  %v409 = shufflevector <8 x i32> %v408, <8 x i32> poison, <8 x i32> zeroinitializer
  %v410 = add <8 x i32> %v409, <i32 1764418413, i32 -795306875, i32 4096, i32 70518756, i32 2147483647, i32 -1908837452, i32 68723899, i32 -2147483648>
  %v411 = add <8 x i32> %v410, %v410
  %v412 = call i64 @llvm.umin.i64(i64 %p3, i64 %p3)
  %v413 = insertelement <32 x i8> poison, i8 %v394, i32 0
  %v414 = shufflevector <32 x i8> %v413, <32 x i8> poison, <32 x i32> zeroinitializer
  %v415 = add <32 x i8> %v414, <i8 1, i8 -128, i8 -128, i8 -128, i8 -105, i8 127, i8 -1, i8 -128, i8 -49, i8 1, i8 127, i8 35, i8 -128, i8 -1, i8 127, i8 127, i8 32, i8 -128, i8 127, i8 -128, i8 -128, i8 72, i8 -20, i8 -128, i8 -128, i8 0, i8 90, i8 127, i8 94, i8 -1, i8 -128, i8 127>
  %v416 = insertelement <32 x i8> %v415, i8 %v394, i32 6
  %v417 = icmp eq i32 %p6, %p6
  %v418 = select i1 %v417, i32 %v397, i32 %v407
  %v419 = call i1 @f2(i8 %v394)
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g4, i64 4, i1 false)
  %v420 = and i64 %p5, 31
  %v421 = getelementptr inbounds i8, ptr @g1, i64 %v420
  store i8 %v394, ptr %v421, align 1
  %v422 = call i16 @llvm.ssub.sat.i16(i16 %v406, i16 %v395)
  %v423 = add i32 %v418, %v418
  %v424 = trunc i64 %v398 to i16
  %v425 = insertelement <8 x i16> poison, i16 %v424, i32 0
  %v426 = shufflevector <8 x i16> %v425, <8 x i16> poison, <8 x i32> zeroinitializer
  %v427 = add <8 x i16> %v426, <i16 8642, i16 32, i16 32767, i16 -32768, i16 1024, i16 3, i16 32011, i16 -1>
  %v428 = add <8 x i16> %v427, %v427
  %v429 = icmp ugt i32 -1, %v423
  %v430 = add <2 x i32> <i32 32, i32 0>, <i32 -1, i32 2>
  %v431 = and i16 %v395, 15
  %v432 = shl i16 %v395, %v431
  %v433 = trunc i32 %v423 to i8
  %v434 = insertelement <8 x i8> poison, i8 %v433, i32 0
  %v435 = shufflevector <8 x i8> %v434, <8 x i8> poison, <8 x i32> zeroinitializer
  %v436 = add <8 x i8> %v435, <i8 2, i8 -1, i8 64, i8 -1, i8 32, i8 -1, i8 -95, i8 127>
  %v437 = add <8 x i8> %v436, %v436
  %v438 = and i64 %v412, 7
  %v439 = getelementptr inbounds i8, ptr @g2, i64 %v438
  %v440 = load i8, ptr %v439, align 1
  %v441 = zext i1 %v429 to i8
  %v442 = insertelement <16 x i8> poison, i8 %v441, i32 0
  %v443 = shufflevector <16 x i8> %v442, <16 x i8> poison, <16 x i32> zeroinitializer
  %v444 = add <16 x i8> %v443, zeroinitializer
  %v445 = or <16 x i8> zeroinitializer, splat (i8 1)
  %v446 = urem <16 x i8> %v444, %v445
  %v447 = icmp eq i32 %v407, %v397
  %v448 = select i1 %v447, i32 %v407, i32 %v397
  %v449 = and i64 342517933340931169, 15
  %v450 = getelementptr inbounds i32, ptr @g4, i64 %v449
  %v451 = load i32, ptr %v450, align 4
  %v452 = add i16 %v432, %v424
  %v453 = mul i64 %p5, %p5
  switch i32 %v448, label %b455 [
    i32 2, label %b456
    i32 11, label %b457
    i32 4, label %b458
  ]

b456:                                             ; preds = %entry
  %v459 = call i8 @llvm.fshl.i8(i8 %v440, i8 %v394, i8 %v394)
  %v460 = or i16 %v452, 1
  %v461 = udiv i16 %v424, %v460
  %v462 = icmp slt <8 x i32> %v411, %v411
  br label %b454

b457:                                             ; preds = %entry
  br i1 %v419, label %b463, label %b464

b463:                                             ; preds = %b457
  %v466 = and i1 %v419, %v429
  br label %b465

b464:                                             ; preds = %b457
  %v467 = and i1 %v419, false
  %v468 = ashr i1 %v419, %v467
  %v469 = and i32 %v448, 15
  %v470 = insertelement <16 x i16> <i16 -1, i16 2, i16 -11909, i16 -32768, i16 -1, i16 8192, i16 3, i16 32767, i16 32767, i16 0, i16 302, i16 -32768, i16 -14077, i16 32767, i16 -1, i16 -32768>, i16 %v422, i32 %v469
  %v471 = and i64 %v398, 63
  %v472 = getelementptr inbounds i1, ptr @g5, i64 %v471
  %v473 = load i1, ptr %v472, align 1
  br label %b465

b465:                                             ; preds = %b464, %b463
  %v474 = phi i1 [ %v466, %b463 ], [ %v468, %b464 ]
  %v475 = phi i1 [ %v429, %b463 ], [ %v468, %b464 ]
  %v476 = phi i1 [ %v466, %b463 ], [ %v468, %b464 ]
  br label %b454

b458:                                             ; preds = %entry
  %v477 = sub i64 %p1, %v404
  br label %b454

b455:                                             ; preds = %entry
  %v478 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 51), align 1
  %v479 = insertelement <2 x i64> poison, i64 %p1, i32 0
  %v480 = shufflevector <2 x i64> %v479, <2 x i64> poison, <2 x i32> zeroinitializer
  %v481 = add <2 x i64> %v480, <i64 9223372036854775807, i64 -1>
  %v482 = sub <2 x i64> %v481, %v481
  br label %b454

b454:                                             ; preds = %b455, %b458, %b465, %b456
  %v483 = phi <8 x i1> [ %v462, %b456 ], [ <i1 false, i1 false, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true>, %b465 ], [ zeroinitializer, %b458 ], [ <i1 true, i1 false, i1 false, i1 false, i1 false, i1 true, i1 true, i1 true>, %b455 ]
  %v484 = phi <8 x i1> [ %v462, %b456 ], [ <i1 true, i1 true, i1 true, i1 true, i1 false, i1 false, i1 false, i1 true>, %b465 ], [ <i1 false, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 true>, %b458 ], [ zeroinitializer, %b455 ]
  %v485 = phi <8 x i1> [ %v462, %b456 ], [ <i1 true, i1 true, i1 true, i1 false, i1 false, i1 false, i1 false, i1 false>, %b465 ], [ <i1 false, i1 false, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false>, %b458 ], [ <i1 true, i1 true, i1 false, i1 false, i1 true, i1 false, i1 true, i1 true>, %b455 ]
  %v486 = call i1 @f2(i8 %v433)
  %v487 = call i64 @llvm.ctpop.i64(i64 %v398)
  %v488 = and i16 %v422, 15
  %v489 = ashr i16 %v406, %v488
  %v490 = zext i8 %v440 to i32
  %v491 = insertelement <3 x i32> poison, i32 %v490, i32 0
  %v492 = shufflevector <3 x i32> %v491, <3 x i32> poison, <3 x i32> zeroinitializer
  %v493 = add <3 x i32> %v492, <i32 2147483647, i32 1, i32 -1>
  %v494 = icmp eq <3 x i32> %v493, %v493
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g2, i64 2, i1 false)
  %v495 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 25), align 1
  br i1 %v447, label %b496, label %b497

b496:                                             ; preds = %b454
  %v499 = and <8 x i16> %v427, splat (i16 15)
  %v500 = ashr <8 x i16> %v427, %v499
  br label %b498

b497:                                             ; preds = %b454
  %v501 = or i8 %v441, %v433
  %v502 = zext i1 %v417 to i64
  %v503 = insertelement <2 x i64> poison, i64 %v502, i32 0
  %v504 = shufflevector <2 x i64> %v503, <2 x i64> poison, <2 x i32> zeroinitializer
  %v505 = add <2 x i64> %v504, zeroinitializer
  %v506 = or <2 x i64> zeroinitializer, %v505
  %v507 = sub i16 %v432, %v452
  %v508 = sub <3 x i32> zeroinitializer, %v493
  br i1 true, label %b509, label %b511

b509:                                             ; preds = %b497
  %v512 = shufflevector <2 x i64> %v505, <2 x i64> %v505, <2 x i32> <i32 2, i32 1>
  %v515 = and i32 %v448, 7
  %v516 = or i32 %v515, 1
  %v517 = mul i32 %v516, 2
  br label %b513

b513:                                             ; preds = %b513, %b509
  %i518 = phi i32 [ 0, %b509 ], [ %v525, %b513 ]
  %c519 = phi i32 [ %v448, %b509 ], [ %v490, %b513 ]
  %c520 = phi i64 [ %v412, %b509 ], [ %v487, %b513 ]
  %c521 = phi i32 [ %v423, %b509 ], [ %v490, %b513 ]
  %c522 = phi i128 [ %p0, %b509 ], [ %c522, %b513 ]
  %v523 = icmp ult i64 %v487, %c520
  %v524 = select i1 %v523, <4 x i16> %p4, <4 x i16> %p4
  %v525 = add i32 %i518, 2
  %v526 = icmp ne i32 %v525, %v517
  br i1 %v526, label %b513, label %b514

b514:                                             ; preds = %b513
  %v527 = phi i128 [ %p0, %b513 ]
  %v528 = phi i32 [ %c521, %b513 ]
  br label %b511

b511:                                             ; preds = %b514, %b497
  %v529 = phi <2 x i64> [ %v505, %b497 ], [ %v512, %b514 ]
  %v530 = phi <2 x i64> [ %v506, %b497 ], [ %v506, %b514 ]
  %v531 = phi i128 [ %p0, %b497 ], [ %v527, %b514 ]
  br label %b498

b498:                                             ; preds = %b511, %b496
  %v532 = phi <8 x i16> [ %v427, %b496 ], [ %v427, %b511 ]
  %v533 = phi <8 x i16> [ %v427, %b496 ], [ %v428, %b511 ]
  %v534 = phi <8 x i16> [ %v427, %b496 ], [ %v428, %b511 ]
  ret <8 x i32> %v410
}

define i8 @f4(i64 %p0, i64 %p1, i64 %p2, i64 %p3, <2 x i64> %p4, i32 %p5, <2 x i64> %p6) {
entry:
  %v535 = and i64 %p0, 15
  %v536 = getelementptr inbounds i32, ptr @g4, i64 %v535
  store i32 %p5, ptr %v536, align 4
  %v537 = trunc i64 %p3 to i32
  %v538 = insertelement <2 x i32> poison, i32 %v537, i32 0
  %v539 = shufflevector <2 x i32> %v538, <2 x i32> poison, <2 x i32> zeroinitializer
  %v540 = add <2 x i32> %v539, <i32 512, i32 -1>
  %v541 = icmp sle <2 x i32> %v540, %v540
  %v542 = select <2 x i1> %v541, <2 x i32> %v540, <2 x i32> %v540
  %v543 = or i32 %v537, 1
  %v544 = lshr i32 %p5, 1
  %v545 = srem i32 %v544, %v543
  %v546 = and i64 %p3, 15
  %v547 = getelementptr inbounds i32, ptr @g4, i64 %v546
  %v548 = load i32, ptr %v547, align 4
  br label %b549

b549:                                             ; preds = %b549, %entry
  %i551 = phi i64 [ 0, %entry ], [ %v557, %b549 ]
  %c552 = phi i32 [ %v537, %entry ], [ %v537, %b549 ]
  %c553 = phi i32 [ %v537, %entry ], [ %c554, %b549 ]
  %c554 = phi i32 [ %v537, %entry ], [ 131072, %b549 ]
  %v555 = sext i32 %p5 to i128
  %v556 = call i8 @f0(i32 %c552, i32 %c553, i64 %p3, i32 %c554, i128 %v555)
  %v557 = add i64 %i551, 2
  %v558 = icmp ult i64 %v557, 80
  br i1 %v558, label %b549, label %b550

b550:                                             ; preds = %b549
  %v559 = phi i32 [ %c552, %b549 ]
  %v560 = phi i32 [ %c552, %b549 ]
  %v561 = icmp ult i64 %p2, %p0
  %v562 = and i1 %v561, false
  %v563 = ashr i1 %v561, %v562
  br i1 %v563, label %b564, label %b566

b564:                                             ; preds = %b550
  switch i8 127, label %b568 [
    i8 12, label %b569
    i8 4, label %b569
    i8 1, label %b569
    i8 13, label %b569
    i8 10, label %b569
    i8 5, label %b569
    i8 14, label %b569
    i8 6, label %b569
  ]

b569:                                             ; preds = %b564, %b564, %b564, %b564, %b564, %b564, %b564, %b564
  %v570 = and i64 %p0, 15
  %v571 = getelementptr inbounds i32, ptr @g0, i64 %v570
  store i32 %v537, ptr %v571, align 4
  br label %b567

b568:                                             ; preds = %b564
  %v572 = and i64 %p3, 15
  %v573 = getelementptr inbounds i32, ptr @g0, i64 %v572
  store i32 %v560, ptr %v573, align 4
  %v574 = trunc i64 %p2 to i8
  %v575 = add i8 %v574, %v574
  br label %b567

b567:                                             ; preds = %b568, %b569
  %v576 = phi i8 [ 2, %b569 ], [ %v574, %b568 ]
  %v577 = phi i8 [ -128, %b569 ], [ %v575, %b568 ]
  %v578 = phi i8 [ 86, %b569 ], [ %v575, %b568 ]
  br label %b566

b566:                                             ; preds = %b567, %b550
  %v579 = phi i8 [ -128, %b550 ], [ %v577, %b567 ]
  ret i8 %v579
}

define i32 @main() {
entry:
  %v580 = call i8 @f0(i32 -1, i32 -2147483648, i64 3, i32 2147483647, i128 -1)
  %v581 = zext i8 %v580 to i64
  %v582 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v583 = mul i64 %v582, 6364136223846793005
  %v584 = xor i64 %v583, %v581
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v584)
  %v585 = call <8 x i16> @f1(i64 -1, i64 -1, i32 -1055076982, <16 x i16> <i16 -1, i16 8, i16 1, i16 -32768, i16 2, i16 -26803, i16 32767, i16 -1, i16 -1, i16 3, i16 8192, i16 -32768, i16 4, i16 128, i16 32767, i16 -32768>, i64 4951906331842830331, i64 2251799813685248, i8 -1)
  %v586 = extractelement <8 x i16> %v585, i32 0
  %v587 = zext i16 %v586 to i64
  %v588 = call i64 @llvm.fshl.i64(i64 %v584, i64 %v584, i64 7)
  %v589 = mul i64 %v588, 6364136223846793005
  %v590 = xor i64 %v589, %v587
  %v591 = extractelement <8 x i16> %v585, i32 1
  %v592 = zext i16 %v591 to i64
  %v593 = call i64 @llvm.fshl.i64(i64 %v590, i64 %v590, i64 7)
  %v594 = mul i64 %v593, 6364136223846793005
  %v595 = xor i64 %v594, %v592
  %v596 = extractelement <8 x i16> %v585, i32 2
  %v597 = zext i16 %v596 to i64
  %v598 = call i64 @llvm.fshl.i64(i64 %v595, i64 %v595, i64 7)
  %v599 = mul i64 %v598, 6364136223846793005
  %v600 = xor i64 %v599, %v597
  %v601 = extractelement <8 x i16> %v585, i32 3
  %v602 = zext i16 %v601 to i64
  %v603 = call i64 @llvm.fshl.i64(i64 %v600, i64 %v600, i64 7)
  %v604 = mul i64 %v603, 6364136223846793005
  %v605 = xor i64 %v604, %v602
  %v606 = extractelement <8 x i16> %v585, i32 4
  %v607 = zext i16 %v606 to i64
  %v608 = call i64 @llvm.fshl.i64(i64 %v605, i64 %v605, i64 7)
  %v609 = mul i64 %v608, 6364136223846793005
  %v610 = xor i64 %v609, %v607
  %v611 = extractelement <8 x i16> %v585, i32 5
  %v612 = zext i16 %v611 to i64
  %v613 = call i64 @llvm.fshl.i64(i64 %v610, i64 %v610, i64 7)
  %v614 = mul i64 %v613, 6364136223846793005
  %v615 = xor i64 %v614, %v612
  %v616 = extractelement <8 x i16> %v585, i32 6
  %v617 = zext i16 %v616 to i64
  %v618 = call i64 @llvm.fshl.i64(i64 %v615, i64 %v615, i64 7)
  %v619 = mul i64 %v618, 6364136223846793005
  %v620 = xor i64 %v619, %v617
  %v621 = extractelement <8 x i16> %v585, i32 7
  %v622 = zext i16 %v621 to i64
  %v623 = call i64 @llvm.fshl.i64(i64 %v620, i64 %v620, i64 7)
  %v624 = mul i64 %v623, 6364136223846793005
  %v625 = xor i64 %v624, %v622
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v625)
  %v626 = call i1 @f2(i8 16)
  %v627 = sext i1 %v626 to i64
  %v628 = call i64 @llvm.fshl.i64(i64 %v625, i64 %v625, i64 7)
  %v629 = mul i64 %v628, 6364136223846793005
  %v630 = xor i64 %v629, %v627
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v630)
  %v631 = call i1 @f2(i8 -1)
  %v632 = sext i1 %v631 to i64
  %v633 = call i64 @llvm.fshl.i64(i64 %v630, i64 %v630, i64 7)
  %v634 = mul i64 %v633, 6364136223846793005
  %v635 = xor i64 %v634, %v632
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v635)
  %v636 = call <8 x i32> @f3(i128 -9223372036854775808, i64 4503599627370496, i64 9223372036854775807, i64 9223372036854775807, <4 x i16> <i16 -1, i16 1024, i16 -32768, i16 13024>, i64 -1, i32 0)
  %v637 = extractelement <8 x i32> %v636, i32 0
  %v638 = zext i32 %v637 to i64
  %v639 = call i64 @llvm.fshl.i64(i64 %v635, i64 %v635, i64 7)
  %v640 = mul i64 %v639, 6364136223846793005
  %v641 = xor i64 %v640, %v638
  %v642 = extractelement <8 x i32> %v636, i32 1
  %v643 = zext i32 %v642 to i64
  %v644 = call i64 @llvm.fshl.i64(i64 %v641, i64 %v641, i64 7)
  %v645 = mul i64 %v644, 6364136223846793005
  %v646 = xor i64 %v645, %v643
  %v647 = extractelement <8 x i32> %v636, i32 2
  %v648 = zext i32 %v647 to i64
  %v649 = call i64 @llvm.fshl.i64(i64 %v646, i64 %v646, i64 7)
  %v650 = mul i64 %v649, 6364136223846793005
  %v651 = xor i64 %v650, %v648
  %v652 = extractelement <8 x i32> %v636, i32 3
  %v653 = zext i32 %v652 to i64
  %v654 = call i64 @llvm.fshl.i64(i64 %v651, i64 %v651, i64 7)
  %v655 = mul i64 %v654, 6364136223846793005
  %v656 = xor i64 %v655, %v653
  %v657 = extractelement <8 x i32> %v636, i32 4
  %v658 = zext i32 %v657 to i64
  %v659 = call i64 @llvm.fshl.i64(i64 %v656, i64 %v656, i64 7)
  %v660 = mul i64 %v659, 6364136223846793005
  %v661 = xor i64 %v660, %v658
  %v662 = extractelement <8 x i32> %v636, i32 5
  %v663 = zext i32 %v662 to i64
  %v664 = call i64 @llvm.fshl.i64(i64 %v661, i64 %v661, i64 7)
  %v665 = mul i64 %v664, 6364136223846793005
  %v666 = xor i64 %v665, %v663
  %v667 = extractelement <8 x i32> %v636, i32 6
  %v668 = zext i32 %v667 to i64
  %v669 = call i64 @llvm.fshl.i64(i64 %v666, i64 %v666, i64 7)
  %v670 = mul i64 %v669, 6364136223846793005
  %v671 = xor i64 %v670, %v668
  %v672 = extractelement <8 x i32> %v636, i32 7
  %v673 = zext i32 %v672 to i64
  %v674 = call i64 @llvm.fshl.i64(i64 %v671, i64 %v671, i64 7)
  %v675 = mul i64 %v674, 6364136223846793005
  %v676 = xor i64 %v675, %v673
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v676)
  %v677 = call i8 @f4(i64 8192, i64 1, i64 -9223372036854775808, i64 -9223372036854775808, <2 x i64> <i64 -1, i64 3>, i32 178935030, <2 x i64> splat (i64 -1))
  %v678 = zext i8 %v677 to i64
  %v679 = call i64 @llvm.fshl.i64(i64 %v676, i64 %v676, i64 7)
  %v680 = mul i64 %v679, 6364136223846793005
  %v681 = xor i64 %v680, %v678
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v681)
  %v682 = call i8 @f4(i64 1, i64 -9223372036854775808, i64 -1, i64 3, <2 x i64> <i64 0, i64 -9223372036854775808>, i32 4, <2 x i64> zeroinitializer)
  %v683 = zext i8 %v682 to i64
  %v684 = call i64 @llvm.fshl.i64(i64 %v681, i64 %v681, i64 7)
  %v685 = mul i64 %v684, 6364136223846793005
  %v686 = xor i64 %v685, %v683
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v686)
  %v687 = load i32, ptr @g0, align 4
  %v688 = zext i32 %v687 to i64
  %v689 = call i64 @llvm.fshl.i64(i64 %v686, i64 %v686, i64 7)
  %v690 = mul i64 %v689, 6364136223846793005
  %v691 = xor i64 %v690, %v688
  %v692 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 1), align 4
  %v693 = zext i32 %v692 to i64
  %v694 = call i64 @llvm.fshl.i64(i64 %v691, i64 %v691, i64 7)
  %v695 = mul i64 %v694, 6364136223846793005
  %v696 = xor i64 %v695, %v693
  %v697 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 2), align 4
  %v698 = zext i32 %v697 to i64
  %v699 = call i64 @llvm.fshl.i64(i64 %v696, i64 %v696, i64 7)
  %v700 = mul i64 %v699, 6364136223846793005
  %v701 = xor i64 %v700, %v698
  %v702 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 3), align 4
  %v703 = zext i32 %v702 to i64
  %v704 = call i64 @llvm.fshl.i64(i64 %v701, i64 %v701, i64 7)
  %v705 = mul i64 %v704, 6364136223846793005
  %v706 = xor i64 %v705, %v703
  %v707 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 4), align 4
  %v708 = zext i32 %v707 to i64
  %v709 = call i64 @llvm.fshl.i64(i64 %v706, i64 %v706, i64 7)
  %v710 = mul i64 %v709, 6364136223846793005
  %v711 = xor i64 %v710, %v708
  %v712 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 5), align 4
  %v713 = zext i32 %v712 to i64
  %v714 = call i64 @llvm.fshl.i64(i64 %v711, i64 %v711, i64 7)
  %v715 = mul i64 %v714, 6364136223846793005
  %v716 = xor i64 %v715, %v713
  %v717 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 6), align 4
  %v718 = zext i32 %v717 to i64
  %v719 = call i64 @llvm.fshl.i64(i64 %v716, i64 %v716, i64 7)
  %v720 = mul i64 %v719, 6364136223846793005
  %v721 = xor i64 %v720, %v718
  %v722 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 7), align 4
  %v723 = zext i32 %v722 to i64
  %v724 = call i64 @llvm.fshl.i64(i64 %v721, i64 %v721, i64 7)
  %v725 = mul i64 %v724, 6364136223846793005
  %v726 = xor i64 %v725, %v723
  %v727 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 8), align 4
  %v728 = zext i32 %v727 to i64
  %v729 = call i64 @llvm.fshl.i64(i64 %v726, i64 %v726, i64 7)
  %v730 = mul i64 %v729, 6364136223846793005
  %v731 = xor i64 %v730, %v728
  %v732 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 9), align 4
  %v733 = zext i32 %v732 to i64
  %v734 = call i64 @llvm.fshl.i64(i64 %v731, i64 %v731, i64 7)
  %v735 = mul i64 %v734, 6364136223846793005
  %v736 = xor i64 %v735, %v733
  %v737 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 10), align 4
  %v738 = zext i32 %v737 to i64
  %v739 = call i64 @llvm.fshl.i64(i64 %v736, i64 %v736, i64 7)
  %v740 = mul i64 %v739, 6364136223846793005
  %v741 = xor i64 %v740, %v738
  %v742 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 11), align 4
  %v743 = zext i32 %v742 to i64
  %v744 = call i64 @llvm.fshl.i64(i64 %v741, i64 %v741, i64 7)
  %v745 = mul i64 %v744, 6364136223846793005
  %v746 = xor i64 %v745, %v743
  %v747 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 12), align 4
  %v748 = zext i32 %v747 to i64
  %v749 = call i64 @llvm.fshl.i64(i64 %v746, i64 %v746, i64 7)
  %v750 = mul i64 %v749, 6364136223846793005
  %v751 = xor i64 %v750, %v748
  %v752 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 13), align 4
  %v753 = zext i32 %v752 to i64
  %v754 = call i64 @llvm.fshl.i64(i64 %v751, i64 %v751, i64 7)
  %v755 = mul i64 %v754, 6364136223846793005
  %v756 = xor i64 %v755, %v753
  %v757 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 14), align 4
  %v758 = zext i32 %v757 to i64
  %v759 = call i64 @llvm.fshl.i64(i64 %v756, i64 %v756, i64 7)
  %v760 = mul i64 %v759, 6364136223846793005
  %v761 = xor i64 %v760, %v758
  %v762 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g0, i64 0, i64 15), align 4
  %v763 = zext i32 %v762 to i64
  %v764 = call i64 @llvm.fshl.i64(i64 %v761, i64 %v761, i64 7)
  %v765 = mul i64 %v764, 6364136223846793005
  %v766 = xor i64 %v765, %v763
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v766)
  %v767 = load i8, ptr @g1, align 1
  %v768 = zext i8 %v767 to i64
  %v769 = call i64 @llvm.fshl.i64(i64 %v766, i64 %v766, i64 7)
  %v770 = mul i64 %v769, 6364136223846793005
  %v771 = xor i64 %v770, %v768
  %v772 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 1), align 1
  %v773 = zext i8 %v772 to i64
  %v774 = call i64 @llvm.fshl.i64(i64 %v771, i64 %v771, i64 7)
  %v775 = mul i64 %v774, 6364136223846793005
  %v776 = xor i64 %v775, %v773
  %v777 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 2), align 1
  %v778 = zext i8 %v777 to i64
  %v779 = call i64 @llvm.fshl.i64(i64 %v776, i64 %v776, i64 7)
  %v780 = mul i64 %v779, 6364136223846793005
  %v781 = xor i64 %v780, %v778
  %v782 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 3), align 1
  %v783 = zext i8 %v782 to i64
  %v784 = call i64 @llvm.fshl.i64(i64 %v781, i64 %v781, i64 7)
  %v785 = mul i64 %v784, 6364136223846793005
  %v786 = xor i64 %v785, %v783
  %v787 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 4), align 1
  %v788 = zext i8 %v787 to i64
  %v789 = call i64 @llvm.fshl.i64(i64 %v786, i64 %v786, i64 7)
  %v790 = mul i64 %v789, 6364136223846793005
  %v791 = xor i64 %v790, %v788
  %v792 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 5), align 1
  %v793 = zext i8 %v792 to i64
  %v794 = call i64 @llvm.fshl.i64(i64 %v791, i64 %v791, i64 7)
  %v795 = mul i64 %v794, 6364136223846793005
  %v796 = xor i64 %v795, %v793
  %v797 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 6), align 1
  %v798 = zext i8 %v797 to i64
  %v799 = call i64 @llvm.fshl.i64(i64 %v796, i64 %v796, i64 7)
  %v800 = mul i64 %v799, 6364136223846793005
  %v801 = xor i64 %v800, %v798
  %v802 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 7), align 1
  %v803 = zext i8 %v802 to i64
  %v804 = call i64 @llvm.fshl.i64(i64 %v801, i64 %v801, i64 7)
  %v805 = mul i64 %v804, 6364136223846793005
  %v806 = xor i64 %v805, %v803
  %v807 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 8), align 1
  %v808 = zext i8 %v807 to i64
  %v809 = call i64 @llvm.fshl.i64(i64 %v806, i64 %v806, i64 7)
  %v810 = mul i64 %v809, 6364136223846793005
  %v811 = xor i64 %v810, %v808
  %v812 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 9), align 1
  %v813 = zext i8 %v812 to i64
  %v814 = call i64 @llvm.fshl.i64(i64 %v811, i64 %v811, i64 7)
  %v815 = mul i64 %v814, 6364136223846793005
  %v816 = xor i64 %v815, %v813
  %v817 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 10), align 1
  %v818 = zext i8 %v817 to i64
  %v819 = call i64 @llvm.fshl.i64(i64 %v816, i64 %v816, i64 7)
  %v820 = mul i64 %v819, 6364136223846793005
  %v821 = xor i64 %v820, %v818
  %v822 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 11), align 1
  %v823 = zext i8 %v822 to i64
  %v824 = call i64 @llvm.fshl.i64(i64 %v821, i64 %v821, i64 7)
  %v825 = mul i64 %v824, 6364136223846793005
  %v826 = xor i64 %v825, %v823
  %v827 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 12), align 1
  %v828 = zext i8 %v827 to i64
  %v829 = call i64 @llvm.fshl.i64(i64 %v826, i64 %v826, i64 7)
  %v830 = mul i64 %v829, 6364136223846793005
  %v831 = xor i64 %v830, %v828
  %v832 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 13), align 1
  %v833 = zext i8 %v832 to i64
  %v834 = call i64 @llvm.fshl.i64(i64 %v831, i64 %v831, i64 7)
  %v835 = mul i64 %v834, 6364136223846793005
  %v836 = xor i64 %v835, %v833
  %v837 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 14), align 1
  %v838 = zext i8 %v837 to i64
  %v839 = call i64 @llvm.fshl.i64(i64 %v836, i64 %v836, i64 7)
  %v840 = mul i64 %v839, 6364136223846793005
  %v841 = xor i64 %v840, %v838
  %v842 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 15), align 1
  %v843 = zext i8 %v842 to i64
  %v844 = call i64 @llvm.fshl.i64(i64 %v841, i64 %v841, i64 7)
  %v845 = mul i64 %v844, 6364136223846793005
  %v846 = xor i64 %v845, %v843
  %v847 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 16), align 1
  %v848 = zext i8 %v847 to i64
  %v849 = call i64 @llvm.fshl.i64(i64 %v846, i64 %v846, i64 7)
  %v850 = mul i64 %v849, 6364136223846793005
  %v851 = xor i64 %v850, %v848
  %v852 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 17), align 1
  %v853 = zext i8 %v852 to i64
  %v854 = call i64 @llvm.fshl.i64(i64 %v851, i64 %v851, i64 7)
  %v855 = mul i64 %v854, 6364136223846793005
  %v856 = xor i64 %v855, %v853
  %v857 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 18), align 1
  %v858 = zext i8 %v857 to i64
  %v859 = call i64 @llvm.fshl.i64(i64 %v856, i64 %v856, i64 7)
  %v860 = mul i64 %v859, 6364136223846793005
  %v861 = xor i64 %v860, %v858
  %v862 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 19), align 1
  %v863 = zext i8 %v862 to i64
  %v864 = call i64 @llvm.fshl.i64(i64 %v861, i64 %v861, i64 7)
  %v865 = mul i64 %v864, 6364136223846793005
  %v866 = xor i64 %v865, %v863
  %v867 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 20), align 1
  %v868 = zext i8 %v867 to i64
  %v869 = call i64 @llvm.fshl.i64(i64 %v866, i64 %v866, i64 7)
  %v870 = mul i64 %v869, 6364136223846793005
  %v871 = xor i64 %v870, %v868
  %v872 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 21), align 1
  %v873 = zext i8 %v872 to i64
  %v874 = call i64 @llvm.fshl.i64(i64 %v871, i64 %v871, i64 7)
  %v875 = mul i64 %v874, 6364136223846793005
  %v876 = xor i64 %v875, %v873
  %v877 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 22), align 1
  %v878 = zext i8 %v877 to i64
  %v879 = call i64 @llvm.fshl.i64(i64 %v876, i64 %v876, i64 7)
  %v880 = mul i64 %v879, 6364136223846793005
  %v881 = xor i64 %v880, %v878
  %v882 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 23), align 1
  %v883 = zext i8 %v882 to i64
  %v884 = call i64 @llvm.fshl.i64(i64 %v881, i64 %v881, i64 7)
  %v885 = mul i64 %v884, 6364136223846793005
  %v886 = xor i64 %v885, %v883
  %v887 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 24), align 1
  %v888 = zext i8 %v887 to i64
  %v889 = call i64 @llvm.fshl.i64(i64 %v886, i64 %v886, i64 7)
  %v890 = mul i64 %v889, 6364136223846793005
  %v891 = xor i64 %v890, %v888
  %v892 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 25), align 1
  %v893 = zext i8 %v892 to i64
  %v894 = call i64 @llvm.fshl.i64(i64 %v891, i64 %v891, i64 7)
  %v895 = mul i64 %v894, 6364136223846793005
  %v896 = xor i64 %v895, %v893
  %v897 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 26), align 1
  %v898 = zext i8 %v897 to i64
  %v899 = call i64 @llvm.fshl.i64(i64 %v896, i64 %v896, i64 7)
  %v900 = mul i64 %v899, 6364136223846793005
  %v901 = xor i64 %v900, %v898
  %v902 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 27), align 1
  %v903 = zext i8 %v902 to i64
  %v904 = call i64 @llvm.fshl.i64(i64 %v901, i64 %v901, i64 7)
  %v905 = mul i64 %v904, 6364136223846793005
  %v906 = xor i64 %v905, %v903
  %v907 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 28), align 1
  %v908 = zext i8 %v907 to i64
  %v909 = call i64 @llvm.fshl.i64(i64 %v906, i64 %v906, i64 7)
  %v910 = mul i64 %v909, 6364136223846793005
  %v911 = xor i64 %v910, %v908
  %v912 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 29), align 1
  %v913 = zext i8 %v912 to i64
  %v914 = call i64 @llvm.fshl.i64(i64 %v911, i64 %v911, i64 7)
  %v915 = mul i64 %v914, 6364136223846793005
  %v916 = xor i64 %v915, %v913
  %v917 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 30), align 1
  %v918 = zext i8 %v917 to i64
  %v919 = call i64 @llvm.fshl.i64(i64 %v916, i64 %v916, i64 7)
  %v920 = mul i64 %v919, 6364136223846793005
  %v921 = xor i64 %v920, %v918
  %v922 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 31), align 1
  %v923 = zext i8 %v922 to i64
  %v924 = call i64 @llvm.fshl.i64(i64 %v921, i64 %v921, i64 7)
  %v925 = mul i64 %v924, 6364136223846793005
  %v926 = xor i64 %v925, %v923
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v926)
  %v927 = load i8, ptr @g2, align 1
  %v928 = zext i8 %v927 to i64
  %v929 = call i64 @llvm.fshl.i64(i64 %v926, i64 %v926, i64 7)
  %v930 = mul i64 %v929, 6364136223846793005
  %v931 = xor i64 %v930, %v928
  %v932 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 1), align 1
  %v933 = zext i8 %v932 to i64
  %v934 = call i64 @llvm.fshl.i64(i64 %v931, i64 %v931, i64 7)
  %v935 = mul i64 %v934, 6364136223846793005
  %v936 = xor i64 %v935, %v933
  %v937 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 2), align 1
  %v938 = zext i8 %v937 to i64
  %v939 = call i64 @llvm.fshl.i64(i64 %v936, i64 %v936, i64 7)
  %v940 = mul i64 %v939, 6364136223846793005
  %v941 = xor i64 %v940, %v938
  %v942 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 3), align 1
  %v943 = zext i8 %v942 to i64
  %v944 = call i64 @llvm.fshl.i64(i64 %v941, i64 %v941, i64 7)
  %v945 = mul i64 %v944, 6364136223846793005
  %v946 = xor i64 %v945, %v943
  %v947 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 4), align 1
  %v948 = zext i8 %v947 to i64
  %v949 = call i64 @llvm.fshl.i64(i64 %v946, i64 %v946, i64 7)
  %v950 = mul i64 %v949, 6364136223846793005
  %v951 = xor i64 %v950, %v948
  %v952 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 5), align 1
  %v953 = zext i8 %v952 to i64
  %v954 = call i64 @llvm.fshl.i64(i64 %v951, i64 %v951, i64 7)
  %v955 = mul i64 %v954, 6364136223846793005
  %v956 = xor i64 %v955, %v953
  %v957 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 6), align 1
  %v958 = zext i8 %v957 to i64
  %v959 = call i64 @llvm.fshl.i64(i64 %v956, i64 %v956, i64 7)
  %v960 = mul i64 %v959, 6364136223846793005
  %v961 = xor i64 %v960, %v958
  %v962 = load i8, ptr getelementptr inbounds ([8 x i8], ptr @g2, i64 0, i64 7), align 1
  %v963 = zext i8 %v962 to i64
  %v964 = call i64 @llvm.fshl.i64(i64 %v961, i64 %v961, i64 7)
  %v965 = mul i64 %v964, 6364136223846793005
  %v966 = xor i64 %v965, %v963
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v966)
  %v967 = load i128, ptr @g3, align 16
  %v968 = lshr i128 %v967, 64
  %v969 = trunc i128 %v968 to i64
  %v970 = trunc i128 %v967 to i64
  %v971 = xor i64 %v969, %v970
  %v972 = call i64 @llvm.fshl.i64(i64 %v966, i64 %v966, i64 7)
  %v973 = mul i64 %v972, 6364136223846793005
  %v974 = xor i64 %v973, %v971
  %v975 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 1), align 16
  %v976 = lshr i128 %v975, 64
  %v977 = trunc i128 %v976 to i64
  %v978 = trunc i128 %v975 to i64
  %v979 = xor i64 %v977, %v978
  %v980 = call i64 @llvm.fshl.i64(i64 %v974, i64 %v974, i64 7)
  %v981 = mul i64 %v980, 6364136223846793005
  %v982 = xor i64 %v981, %v979
  %v983 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 2), align 16
  %v984 = lshr i128 %v983, 64
  %v985 = trunc i128 %v984 to i64
  %v986 = trunc i128 %v983 to i64
  %v987 = xor i64 %v985, %v986
  %v988 = call i64 @llvm.fshl.i64(i64 %v982, i64 %v982, i64 7)
  %v989 = mul i64 %v988, 6364136223846793005
  %v990 = xor i64 %v989, %v987
  %v991 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 3), align 16
  %v992 = lshr i128 %v991, 64
  %v993 = trunc i128 %v992 to i64
  %v994 = trunc i128 %v991 to i64
  %v995 = xor i64 %v993, %v994
  %v996 = call i64 @llvm.fshl.i64(i64 %v990, i64 %v990, i64 7)
  %v997 = mul i64 %v996, 6364136223846793005
  %v998 = xor i64 %v997, %v995
  %v999 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 4), align 16
  %v1000 = lshr i128 %v999, 64
  %v1001 = trunc i128 %v1000 to i64
  %v1002 = trunc i128 %v999 to i64
  %v1003 = xor i64 %v1001, %v1002
  %v1004 = call i64 @llvm.fshl.i64(i64 %v998, i64 %v998, i64 7)
  %v1005 = mul i64 %v1004, 6364136223846793005
  %v1006 = xor i64 %v1005, %v1003
  %v1007 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 5), align 16
  %v1008 = lshr i128 %v1007, 64
  %v1009 = trunc i128 %v1008 to i64
  %v1010 = trunc i128 %v1007 to i64
  %v1011 = xor i64 %v1009, %v1010
  %v1012 = call i64 @llvm.fshl.i64(i64 %v1006, i64 %v1006, i64 7)
  %v1013 = mul i64 %v1012, 6364136223846793005
  %v1014 = xor i64 %v1013, %v1011
  %v1015 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 6), align 16
  %v1016 = lshr i128 %v1015, 64
  %v1017 = trunc i128 %v1016 to i64
  %v1018 = trunc i128 %v1015 to i64
  %v1019 = xor i64 %v1017, %v1018
  %v1020 = call i64 @llvm.fshl.i64(i64 %v1014, i64 %v1014, i64 7)
  %v1021 = mul i64 %v1020, 6364136223846793005
  %v1022 = xor i64 %v1021, %v1019
  %v1023 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 7), align 16
  %v1024 = lshr i128 %v1023, 64
  %v1025 = trunc i128 %v1024 to i64
  %v1026 = trunc i128 %v1023 to i64
  %v1027 = xor i64 %v1025, %v1026
  %v1028 = call i64 @llvm.fshl.i64(i64 %v1022, i64 %v1022, i64 7)
  %v1029 = mul i64 %v1028, 6364136223846793005
  %v1030 = xor i64 %v1029, %v1027
  %v1031 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 8), align 16
  %v1032 = lshr i128 %v1031, 64
  %v1033 = trunc i128 %v1032 to i64
  %v1034 = trunc i128 %v1031 to i64
  %v1035 = xor i64 %v1033, %v1034
  %v1036 = call i64 @llvm.fshl.i64(i64 %v1030, i64 %v1030, i64 7)
  %v1037 = mul i64 %v1036, 6364136223846793005
  %v1038 = xor i64 %v1037, %v1035
  %v1039 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 9), align 16
  %v1040 = lshr i128 %v1039, 64
  %v1041 = trunc i128 %v1040 to i64
  %v1042 = trunc i128 %v1039 to i64
  %v1043 = xor i64 %v1041, %v1042
  %v1044 = call i64 @llvm.fshl.i64(i64 %v1038, i64 %v1038, i64 7)
  %v1045 = mul i64 %v1044, 6364136223846793005
  %v1046 = xor i64 %v1045, %v1043
  %v1047 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 10), align 16
  %v1048 = lshr i128 %v1047, 64
  %v1049 = trunc i128 %v1048 to i64
  %v1050 = trunc i128 %v1047 to i64
  %v1051 = xor i64 %v1049, %v1050
  %v1052 = call i64 @llvm.fshl.i64(i64 %v1046, i64 %v1046, i64 7)
  %v1053 = mul i64 %v1052, 6364136223846793005
  %v1054 = xor i64 %v1053, %v1051
  %v1055 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 11), align 16
  %v1056 = lshr i128 %v1055, 64
  %v1057 = trunc i128 %v1056 to i64
  %v1058 = trunc i128 %v1055 to i64
  %v1059 = xor i64 %v1057, %v1058
  %v1060 = call i64 @llvm.fshl.i64(i64 %v1054, i64 %v1054, i64 7)
  %v1061 = mul i64 %v1060, 6364136223846793005
  %v1062 = xor i64 %v1061, %v1059
  %v1063 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 12), align 16
  %v1064 = lshr i128 %v1063, 64
  %v1065 = trunc i128 %v1064 to i64
  %v1066 = trunc i128 %v1063 to i64
  %v1067 = xor i64 %v1065, %v1066
  %v1068 = call i64 @llvm.fshl.i64(i64 %v1062, i64 %v1062, i64 7)
  %v1069 = mul i64 %v1068, 6364136223846793005
  %v1070 = xor i64 %v1069, %v1067
  %v1071 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 13), align 16
  %v1072 = lshr i128 %v1071, 64
  %v1073 = trunc i128 %v1072 to i64
  %v1074 = trunc i128 %v1071 to i64
  %v1075 = xor i64 %v1073, %v1074
  %v1076 = call i64 @llvm.fshl.i64(i64 %v1070, i64 %v1070, i64 7)
  %v1077 = mul i64 %v1076, 6364136223846793005
  %v1078 = xor i64 %v1077, %v1075
  %v1079 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 14), align 16
  %v1080 = lshr i128 %v1079, 64
  %v1081 = trunc i128 %v1080 to i64
  %v1082 = trunc i128 %v1079 to i64
  %v1083 = xor i64 %v1081, %v1082
  %v1084 = call i64 @llvm.fshl.i64(i64 %v1078, i64 %v1078, i64 7)
  %v1085 = mul i64 %v1084, 6364136223846793005
  %v1086 = xor i64 %v1085, %v1083
  %v1087 = load i128, ptr getelementptr inbounds ([16 x i128], ptr @g3, i64 0, i64 15), align 16
  %v1088 = lshr i128 %v1087, 64
  %v1089 = trunc i128 %v1088 to i64
  %v1090 = trunc i128 %v1087 to i64
  %v1091 = xor i64 %v1089, %v1090
  %v1092 = call i64 @llvm.fshl.i64(i64 %v1086, i64 %v1086, i64 7)
  %v1093 = mul i64 %v1092, 6364136223846793005
  %v1094 = xor i64 %v1093, %v1091
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1094)
  %v1095 = load i32, ptr @g4, align 4
  %v1096 = zext i32 %v1095 to i64
  %v1097 = call i64 @llvm.fshl.i64(i64 %v1094, i64 %v1094, i64 7)
  %v1098 = mul i64 %v1097, 6364136223846793005
  %v1099 = xor i64 %v1098, %v1096
  %v1100 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 1), align 4
  %v1101 = zext i32 %v1100 to i64
  %v1102 = call i64 @llvm.fshl.i64(i64 %v1099, i64 %v1099, i64 7)
  %v1103 = mul i64 %v1102, 6364136223846793005
  %v1104 = xor i64 %v1103, %v1101
  %v1105 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 2), align 4
  %v1106 = zext i32 %v1105 to i64
  %v1107 = call i64 @llvm.fshl.i64(i64 %v1104, i64 %v1104, i64 7)
  %v1108 = mul i64 %v1107, 6364136223846793005
  %v1109 = xor i64 %v1108, %v1106
  %v1110 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 3), align 4
  %v1111 = zext i32 %v1110 to i64
  %v1112 = call i64 @llvm.fshl.i64(i64 %v1109, i64 %v1109, i64 7)
  %v1113 = mul i64 %v1112, 6364136223846793005
  %v1114 = xor i64 %v1113, %v1111
  %v1115 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 4), align 4
  %v1116 = zext i32 %v1115 to i64
  %v1117 = call i64 @llvm.fshl.i64(i64 %v1114, i64 %v1114, i64 7)
  %v1118 = mul i64 %v1117, 6364136223846793005
  %v1119 = xor i64 %v1118, %v1116
  %v1120 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 5), align 4
  %v1121 = zext i32 %v1120 to i64
  %v1122 = call i64 @llvm.fshl.i64(i64 %v1119, i64 %v1119, i64 7)
  %v1123 = mul i64 %v1122, 6364136223846793005
  %v1124 = xor i64 %v1123, %v1121
  %v1125 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 6), align 4
  %v1126 = zext i32 %v1125 to i64
  %v1127 = call i64 @llvm.fshl.i64(i64 %v1124, i64 %v1124, i64 7)
  %v1128 = mul i64 %v1127, 6364136223846793005
  %v1129 = xor i64 %v1128, %v1126
  %v1130 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 7), align 4
  %v1131 = zext i32 %v1130 to i64
  %v1132 = call i64 @llvm.fshl.i64(i64 %v1129, i64 %v1129, i64 7)
  %v1133 = mul i64 %v1132, 6364136223846793005
  %v1134 = xor i64 %v1133, %v1131
  %v1135 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 8), align 4
  %v1136 = zext i32 %v1135 to i64
  %v1137 = call i64 @llvm.fshl.i64(i64 %v1134, i64 %v1134, i64 7)
  %v1138 = mul i64 %v1137, 6364136223846793005
  %v1139 = xor i64 %v1138, %v1136
  %v1140 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 9), align 4
  %v1141 = zext i32 %v1140 to i64
  %v1142 = call i64 @llvm.fshl.i64(i64 %v1139, i64 %v1139, i64 7)
  %v1143 = mul i64 %v1142, 6364136223846793005
  %v1144 = xor i64 %v1143, %v1141
  %v1145 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 10), align 4
  %v1146 = zext i32 %v1145 to i64
  %v1147 = call i64 @llvm.fshl.i64(i64 %v1144, i64 %v1144, i64 7)
  %v1148 = mul i64 %v1147, 6364136223846793005
  %v1149 = xor i64 %v1148, %v1146
  %v1150 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 11), align 4
  %v1151 = zext i32 %v1150 to i64
  %v1152 = call i64 @llvm.fshl.i64(i64 %v1149, i64 %v1149, i64 7)
  %v1153 = mul i64 %v1152, 6364136223846793005
  %v1154 = xor i64 %v1153, %v1151
  %v1155 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 12), align 4
  %v1156 = zext i32 %v1155 to i64
  %v1157 = call i64 @llvm.fshl.i64(i64 %v1154, i64 %v1154, i64 7)
  %v1158 = mul i64 %v1157, 6364136223846793005
  %v1159 = xor i64 %v1158, %v1156
  %v1160 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 13), align 4
  %v1161 = zext i32 %v1160 to i64
  %v1162 = call i64 @llvm.fshl.i64(i64 %v1159, i64 %v1159, i64 7)
  %v1163 = mul i64 %v1162, 6364136223846793005
  %v1164 = xor i64 %v1163, %v1161
  %v1165 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 14), align 4
  %v1166 = zext i32 %v1165 to i64
  %v1167 = call i64 @llvm.fshl.i64(i64 %v1164, i64 %v1164, i64 7)
  %v1168 = mul i64 %v1167, 6364136223846793005
  %v1169 = xor i64 %v1168, %v1166
  %v1170 = load i32, ptr getelementptr inbounds ([16 x i32], ptr @g4, i64 0, i64 15), align 4
  %v1171 = zext i32 %v1170 to i64
  %v1172 = call i64 @llvm.fshl.i64(i64 %v1169, i64 %v1169, i64 7)
  %v1173 = mul i64 %v1172, 6364136223846793005
  %v1174 = xor i64 %v1173, %v1171
  %11 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1174)
  %v1175 = load i1, ptr @g5, align 1
  %v1176 = sext i1 %v1175 to i64
  %v1177 = call i64 @llvm.fshl.i64(i64 %v1174, i64 %v1174, i64 7)
  %v1178 = mul i64 %v1177, 6364136223846793005
  %v1179 = xor i64 %v1178, %v1176
  %v1180 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 1), align 1
  %v1181 = sext i1 %v1180 to i64
  %v1182 = call i64 @llvm.fshl.i64(i64 %v1179, i64 %v1179, i64 7)
  %v1183 = mul i64 %v1182, 6364136223846793005
  %v1184 = xor i64 %v1183, %v1181
  %v1185 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 2), align 1
  %v1186 = sext i1 %v1185 to i64
  %v1187 = call i64 @llvm.fshl.i64(i64 %v1184, i64 %v1184, i64 7)
  %v1188 = mul i64 %v1187, 6364136223846793005
  %v1189 = xor i64 %v1188, %v1186
  %v1190 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 3), align 1
  %v1191 = sext i1 %v1190 to i64
  %v1192 = call i64 @llvm.fshl.i64(i64 %v1189, i64 %v1189, i64 7)
  %v1193 = mul i64 %v1192, 6364136223846793005
  %v1194 = xor i64 %v1193, %v1191
  %v1195 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 4), align 1
  %v1196 = sext i1 %v1195 to i64
  %v1197 = call i64 @llvm.fshl.i64(i64 %v1194, i64 %v1194, i64 7)
  %v1198 = mul i64 %v1197, 6364136223846793005
  %v1199 = xor i64 %v1198, %v1196
  %v1200 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 5), align 1
  %v1201 = sext i1 %v1200 to i64
  %v1202 = call i64 @llvm.fshl.i64(i64 %v1199, i64 %v1199, i64 7)
  %v1203 = mul i64 %v1202, 6364136223846793005
  %v1204 = xor i64 %v1203, %v1201
  %v1205 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 6), align 1
  %v1206 = sext i1 %v1205 to i64
  %v1207 = call i64 @llvm.fshl.i64(i64 %v1204, i64 %v1204, i64 7)
  %v1208 = mul i64 %v1207, 6364136223846793005
  %v1209 = xor i64 %v1208, %v1206
  %v1210 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 7), align 1
  %v1211 = sext i1 %v1210 to i64
  %v1212 = call i64 @llvm.fshl.i64(i64 %v1209, i64 %v1209, i64 7)
  %v1213 = mul i64 %v1212, 6364136223846793005
  %v1214 = xor i64 %v1213, %v1211
  %v1215 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 8), align 1
  %v1216 = sext i1 %v1215 to i64
  %v1217 = call i64 @llvm.fshl.i64(i64 %v1214, i64 %v1214, i64 7)
  %v1218 = mul i64 %v1217, 6364136223846793005
  %v1219 = xor i64 %v1218, %v1216
  %v1220 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 9), align 1
  %v1221 = sext i1 %v1220 to i64
  %v1222 = call i64 @llvm.fshl.i64(i64 %v1219, i64 %v1219, i64 7)
  %v1223 = mul i64 %v1222, 6364136223846793005
  %v1224 = xor i64 %v1223, %v1221
  %v1225 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 10), align 1
  %v1226 = sext i1 %v1225 to i64
  %v1227 = call i64 @llvm.fshl.i64(i64 %v1224, i64 %v1224, i64 7)
  %v1228 = mul i64 %v1227, 6364136223846793005
  %v1229 = xor i64 %v1228, %v1226
  %v1230 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 11), align 1
  %v1231 = sext i1 %v1230 to i64
  %v1232 = call i64 @llvm.fshl.i64(i64 %v1229, i64 %v1229, i64 7)
  %v1233 = mul i64 %v1232, 6364136223846793005
  %v1234 = xor i64 %v1233, %v1231
  %v1235 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 12), align 1
  %v1236 = sext i1 %v1235 to i64
  %v1237 = call i64 @llvm.fshl.i64(i64 %v1234, i64 %v1234, i64 7)
  %v1238 = mul i64 %v1237, 6364136223846793005
  %v1239 = xor i64 %v1238, %v1236
  %v1240 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 13), align 1
  %v1241 = sext i1 %v1240 to i64
  %v1242 = call i64 @llvm.fshl.i64(i64 %v1239, i64 %v1239, i64 7)
  %v1243 = mul i64 %v1242, 6364136223846793005
  %v1244 = xor i64 %v1243, %v1241
  %v1245 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 14), align 1
  %v1246 = sext i1 %v1245 to i64
  %v1247 = call i64 @llvm.fshl.i64(i64 %v1244, i64 %v1244, i64 7)
  %v1248 = mul i64 %v1247, 6364136223846793005
  %v1249 = xor i64 %v1248, %v1246
  %v1250 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 15), align 1
  %v1251 = sext i1 %v1250 to i64
  %v1252 = call i64 @llvm.fshl.i64(i64 %v1249, i64 %v1249, i64 7)
  %v1253 = mul i64 %v1252, 6364136223846793005
  %v1254 = xor i64 %v1253, %v1251
  %v1255 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 16), align 1
  %v1256 = sext i1 %v1255 to i64
  %v1257 = call i64 @llvm.fshl.i64(i64 %v1254, i64 %v1254, i64 7)
  %v1258 = mul i64 %v1257, 6364136223846793005
  %v1259 = xor i64 %v1258, %v1256
  %v1260 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 17), align 1
  %v1261 = sext i1 %v1260 to i64
  %v1262 = call i64 @llvm.fshl.i64(i64 %v1259, i64 %v1259, i64 7)
  %v1263 = mul i64 %v1262, 6364136223846793005
  %v1264 = xor i64 %v1263, %v1261
  %v1265 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 18), align 1
  %v1266 = sext i1 %v1265 to i64
  %v1267 = call i64 @llvm.fshl.i64(i64 %v1264, i64 %v1264, i64 7)
  %v1268 = mul i64 %v1267, 6364136223846793005
  %v1269 = xor i64 %v1268, %v1266
  %v1270 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 19), align 1
  %v1271 = sext i1 %v1270 to i64
  %v1272 = call i64 @llvm.fshl.i64(i64 %v1269, i64 %v1269, i64 7)
  %v1273 = mul i64 %v1272, 6364136223846793005
  %v1274 = xor i64 %v1273, %v1271
  %v1275 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 20), align 1
  %v1276 = sext i1 %v1275 to i64
  %v1277 = call i64 @llvm.fshl.i64(i64 %v1274, i64 %v1274, i64 7)
  %v1278 = mul i64 %v1277, 6364136223846793005
  %v1279 = xor i64 %v1278, %v1276
  %v1280 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 21), align 1
  %v1281 = sext i1 %v1280 to i64
  %v1282 = call i64 @llvm.fshl.i64(i64 %v1279, i64 %v1279, i64 7)
  %v1283 = mul i64 %v1282, 6364136223846793005
  %v1284 = xor i64 %v1283, %v1281
  %v1285 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 22), align 1
  %v1286 = sext i1 %v1285 to i64
  %v1287 = call i64 @llvm.fshl.i64(i64 %v1284, i64 %v1284, i64 7)
  %v1288 = mul i64 %v1287, 6364136223846793005
  %v1289 = xor i64 %v1288, %v1286
  %v1290 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 23), align 1
  %v1291 = sext i1 %v1290 to i64
  %v1292 = call i64 @llvm.fshl.i64(i64 %v1289, i64 %v1289, i64 7)
  %v1293 = mul i64 %v1292, 6364136223846793005
  %v1294 = xor i64 %v1293, %v1291
  %v1295 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 24), align 1
  %v1296 = sext i1 %v1295 to i64
  %v1297 = call i64 @llvm.fshl.i64(i64 %v1294, i64 %v1294, i64 7)
  %v1298 = mul i64 %v1297, 6364136223846793005
  %v1299 = xor i64 %v1298, %v1296
  %v1300 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 25), align 1
  %v1301 = sext i1 %v1300 to i64
  %v1302 = call i64 @llvm.fshl.i64(i64 %v1299, i64 %v1299, i64 7)
  %v1303 = mul i64 %v1302, 6364136223846793005
  %v1304 = xor i64 %v1303, %v1301
  %v1305 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 26), align 1
  %v1306 = sext i1 %v1305 to i64
  %v1307 = call i64 @llvm.fshl.i64(i64 %v1304, i64 %v1304, i64 7)
  %v1308 = mul i64 %v1307, 6364136223846793005
  %v1309 = xor i64 %v1308, %v1306
  %v1310 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 27), align 1
  %v1311 = sext i1 %v1310 to i64
  %v1312 = call i64 @llvm.fshl.i64(i64 %v1309, i64 %v1309, i64 7)
  %v1313 = mul i64 %v1312, 6364136223846793005
  %v1314 = xor i64 %v1313, %v1311
  %v1315 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 28), align 1
  %v1316 = sext i1 %v1315 to i64
  %v1317 = call i64 @llvm.fshl.i64(i64 %v1314, i64 %v1314, i64 7)
  %v1318 = mul i64 %v1317, 6364136223846793005
  %v1319 = xor i64 %v1318, %v1316
  %v1320 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 29), align 1
  %v1321 = sext i1 %v1320 to i64
  %v1322 = call i64 @llvm.fshl.i64(i64 %v1319, i64 %v1319, i64 7)
  %v1323 = mul i64 %v1322, 6364136223846793005
  %v1324 = xor i64 %v1323, %v1321
  %v1325 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 30), align 1
  %v1326 = sext i1 %v1325 to i64
  %v1327 = call i64 @llvm.fshl.i64(i64 %v1324, i64 %v1324, i64 7)
  %v1328 = mul i64 %v1327, 6364136223846793005
  %v1329 = xor i64 %v1328, %v1326
  %v1330 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 31), align 1
  %v1331 = sext i1 %v1330 to i64
  %v1332 = call i64 @llvm.fshl.i64(i64 %v1329, i64 %v1329, i64 7)
  %v1333 = mul i64 %v1332, 6364136223846793005
  %v1334 = xor i64 %v1333, %v1331
  %v1335 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 32), align 1
  %v1336 = sext i1 %v1335 to i64
  %v1337 = call i64 @llvm.fshl.i64(i64 %v1334, i64 %v1334, i64 7)
  %v1338 = mul i64 %v1337, 6364136223846793005
  %v1339 = xor i64 %v1338, %v1336
  %v1340 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 33), align 1
  %v1341 = sext i1 %v1340 to i64
  %v1342 = call i64 @llvm.fshl.i64(i64 %v1339, i64 %v1339, i64 7)
  %v1343 = mul i64 %v1342, 6364136223846793005
  %v1344 = xor i64 %v1343, %v1341
  %v1345 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 34), align 1
  %v1346 = sext i1 %v1345 to i64
  %v1347 = call i64 @llvm.fshl.i64(i64 %v1344, i64 %v1344, i64 7)
  %v1348 = mul i64 %v1347, 6364136223846793005
  %v1349 = xor i64 %v1348, %v1346
  %v1350 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 35), align 1
  %v1351 = sext i1 %v1350 to i64
  %v1352 = call i64 @llvm.fshl.i64(i64 %v1349, i64 %v1349, i64 7)
  %v1353 = mul i64 %v1352, 6364136223846793005
  %v1354 = xor i64 %v1353, %v1351
  %v1355 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 36), align 1
  %v1356 = sext i1 %v1355 to i64
  %v1357 = call i64 @llvm.fshl.i64(i64 %v1354, i64 %v1354, i64 7)
  %v1358 = mul i64 %v1357, 6364136223846793005
  %v1359 = xor i64 %v1358, %v1356
  %v1360 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 37), align 1
  %v1361 = sext i1 %v1360 to i64
  %v1362 = call i64 @llvm.fshl.i64(i64 %v1359, i64 %v1359, i64 7)
  %v1363 = mul i64 %v1362, 6364136223846793005
  %v1364 = xor i64 %v1363, %v1361
  %v1365 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 38), align 1
  %v1366 = sext i1 %v1365 to i64
  %v1367 = call i64 @llvm.fshl.i64(i64 %v1364, i64 %v1364, i64 7)
  %v1368 = mul i64 %v1367, 6364136223846793005
  %v1369 = xor i64 %v1368, %v1366
  %v1370 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 39), align 1
  %v1371 = sext i1 %v1370 to i64
  %v1372 = call i64 @llvm.fshl.i64(i64 %v1369, i64 %v1369, i64 7)
  %v1373 = mul i64 %v1372, 6364136223846793005
  %v1374 = xor i64 %v1373, %v1371
  %v1375 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 40), align 1
  %v1376 = sext i1 %v1375 to i64
  %v1377 = call i64 @llvm.fshl.i64(i64 %v1374, i64 %v1374, i64 7)
  %v1378 = mul i64 %v1377, 6364136223846793005
  %v1379 = xor i64 %v1378, %v1376
  %v1380 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 41), align 1
  %v1381 = sext i1 %v1380 to i64
  %v1382 = call i64 @llvm.fshl.i64(i64 %v1379, i64 %v1379, i64 7)
  %v1383 = mul i64 %v1382, 6364136223846793005
  %v1384 = xor i64 %v1383, %v1381
  %v1385 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 42), align 1
  %v1386 = sext i1 %v1385 to i64
  %v1387 = call i64 @llvm.fshl.i64(i64 %v1384, i64 %v1384, i64 7)
  %v1388 = mul i64 %v1387, 6364136223846793005
  %v1389 = xor i64 %v1388, %v1386
  %v1390 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 43), align 1
  %v1391 = sext i1 %v1390 to i64
  %v1392 = call i64 @llvm.fshl.i64(i64 %v1389, i64 %v1389, i64 7)
  %v1393 = mul i64 %v1392, 6364136223846793005
  %v1394 = xor i64 %v1393, %v1391
  %v1395 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 44), align 1
  %v1396 = sext i1 %v1395 to i64
  %v1397 = call i64 @llvm.fshl.i64(i64 %v1394, i64 %v1394, i64 7)
  %v1398 = mul i64 %v1397, 6364136223846793005
  %v1399 = xor i64 %v1398, %v1396
  %v1400 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 45), align 1
  %v1401 = sext i1 %v1400 to i64
  %v1402 = call i64 @llvm.fshl.i64(i64 %v1399, i64 %v1399, i64 7)
  %v1403 = mul i64 %v1402, 6364136223846793005
  %v1404 = xor i64 %v1403, %v1401
  %v1405 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 46), align 1
  %v1406 = sext i1 %v1405 to i64
  %v1407 = call i64 @llvm.fshl.i64(i64 %v1404, i64 %v1404, i64 7)
  %v1408 = mul i64 %v1407, 6364136223846793005
  %v1409 = xor i64 %v1408, %v1406
  %v1410 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 47), align 1
  %v1411 = sext i1 %v1410 to i64
  %v1412 = call i64 @llvm.fshl.i64(i64 %v1409, i64 %v1409, i64 7)
  %v1413 = mul i64 %v1412, 6364136223846793005
  %v1414 = xor i64 %v1413, %v1411
  %v1415 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 48), align 1
  %v1416 = sext i1 %v1415 to i64
  %v1417 = call i64 @llvm.fshl.i64(i64 %v1414, i64 %v1414, i64 7)
  %v1418 = mul i64 %v1417, 6364136223846793005
  %v1419 = xor i64 %v1418, %v1416
  %v1420 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 49), align 1
  %v1421 = sext i1 %v1420 to i64
  %v1422 = call i64 @llvm.fshl.i64(i64 %v1419, i64 %v1419, i64 7)
  %v1423 = mul i64 %v1422, 6364136223846793005
  %v1424 = xor i64 %v1423, %v1421
  %v1425 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 50), align 1
  %v1426 = sext i1 %v1425 to i64
  %v1427 = call i64 @llvm.fshl.i64(i64 %v1424, i64 %v1424, i64 7)
  %v1428 = mul i64 %v1427, 6364136223846793005
  %v1429 = xor i64 %v1428, %v1426
  %v1430 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 51), align 1
  %v1431 = sext i1 %v1430 to i64
  %v1432 = call i64 @llvm.fshl.i64(i64 %v1429, i64 %v1429, i64 7)
  %v1433 = mul i64 %v1432, 6364136223846793005
  %v1434 = xor i64 %v1433, %v1431
  %v1435 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 52), align 1
  %v1436 = sext i1 %v1435 to i64
  %v1437 = call i64 @llvm.fshl.i64(i64 %v1434, i64 %v1434, i64 7)
  %v1438 = mul i64 %v1437, 6364136223846793005
  %v1439 = xor i64 %v1438, %v1436
  %v1440 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 53), align 1
  %v1441 = sext i1 %v1440 to i64
  %v1442 = call i64 @llvm.fshl.i64(i64 %v1439, i64 %v1439, i64 7)
  %v1443 = mul i64 %v1442, 6364136223846793005
  %v1444 = xor i64 %v1443, %v1441
  %v1445 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 54), align 1
  %v1446 = sext i1 %v1445 to i64
  %v1447 = call i64 @llvm.fshl.i64(i64 %v1444, i64 %v1444, i64 7)
  %v1448 = mul i64 %v1447, 6364136223846793005
  %v1449 = xor i64 %v1448, %v1446
  %v1450 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 55), align 1
  %v1451 = sext i1 %v1450 to i64
  %v1452 = call i64 @llvm.fshl.i64(i64 %v1449, i64 %v1449, i64 7)
  %v1453 = mul i64 %v1452, 6364136223846793005
  %v1454 = xor i64 %v1453, %v1451
  %v1455 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 56), align 1
  %v1456 = sext i1 %v1455 to i64
  %v1457 = call i64 @llvm.fshl.i64(i64 %v1454, i64 %v1454, i64 7)
  %v1458 = mul i64 %v1457, 6364136223846793005
  %v1459 = xor i64 %v1458, %v1456
  %v1460 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 57), align 1
  %v1461 = sext i1 %v1460 to i64
  %v1462 = call i64 @llvm.fshl.i64(i64 %v1459, i64 %v1459, i64 7)
  %v1463 = mul i64 %v1462, 6364136223846793005
  %v1464 = xor i64 %v1463, %v1461
  %v1465 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 58), align 1
  %v1466 = sext i1 %v1465 to i64
  %v1467 = call i64 @llvm.fshl.i64(i64 %v1464, i64 %v1464, i64 7)
  %v1468 = mul i64 %v1467, 6364136223846793005
  %v1469 = xor i64 %v1468, %v1466
  %v1470 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 59), align 1
  %v1471 = sext i1 %v1470 to i64
  %v1472 = call i64 @llvm.fshl.i64(i64 %v1469, i64 %v1469, i64 7)
  %v1473 = mul i64 %v1472, 6364136223846793005
  %v1474 = xor i64 %v1473, %v1471
  %v1475 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 60), align 1
  %v1476 = sext i1 %v1475 to i64
  %v1477 = call i64 @llvm.fshl.i64(i64 %v1474, i64 %v1474, i64 7)
  %v1478 = mul i64 %v1477, 6364136223846793005
  %v1479 = xor i64 %v1478, %v1476
  %v1480 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 61), align 1
  %v1481 = sext i1 %v1480 to i64
  %v1482 = call i64 @llvm.fshl.i64(i64 %v1479, i64 %v1479, i64 7)
  %v1483 = mul i64 %v1482, 6364136223846793005
  %v1484 = xor i64 %v1483, %v1481
  %v1485 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 62), align 1
  %v1486 = sext i1 %v1485 to i64
  %v1487 = call i64 @llvm.fshl.i64(i64 %v1484, i64 %v1484, i64 7)
  %v1488 = mul i64 %v1487, 6364136223846793005
  %v1489 = xor i64 %v1488, %v1486
  %v1490 = load i1, ptr getelementptr inbounds ([64 x i1], ptr @g5, i64 0, i64 63), align 1
  %v1491 = sext i1 %v1490 to i64
  %v1492 = call i64 @llvm.fshl.i64(i64 %v1489, i64 %v1489, i64 7)
  %v1493 = mul i64 %v1492, 6364136223846793005
  %v1494 = xor i64 %v1493, %v1491
  %12 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1494)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i32> @llvm.bitreverse.v2i32(<2 x i32>) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.abs.v2i64(<2 x i64>, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x i64> @llvm.smax.v4i64(<4 x i64>, <4 x i64>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.ctpop.i1(i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.fshr.i1(i1, i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.fshl.i128(i128, i128, i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ssub.sat.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.uadd.sat.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ssub.sat.i32(i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ssub.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ctpop.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshl.i8(i8, i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.add.v8i8(<8 x i8>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.smin.v8i8(<8 x i8>) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; uselistorder directives
uselistorder ptr @printf, { 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.abs.i64, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 172, 171, 170, 169, 168, 167, 166, 165, 164, 163, 162, 161, 160, 159, 158, 157, 156, 155, 154, 153, 152, 151, 150, 149, 148, 147, 146, 145, 144, 143, 142, 141, 140, 139, 138, 137, 136, 135, 134, 133, 132, 131, 130, 129, 128, 127, 126, 125, 124, 123, 122, 121, 120, 119, 118, 117, 116, 115, 114, 113, 112, 111, 110, 109, 108, 107, 106, 105, 104, 103, 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.ctpop.i8, { 1, 0 }
uselistorder ptr @llvm.memcpy.p0.p0.i64, { 2, 1, 0 }
uselistorder ptr @llvm.memset.p0.i64, { 1, 0 }

attributes #0 = { alwaysinline }
attributes #1 = { noinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
