; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-8/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-8/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [32 x i64] [i64 2793335851947605550, i64 -9223372036854775808, i64 1, i64 36028797018963968, i64 4, i64 3, i64 -7319128085739208589, i64 -1, i64 65536, i64 1, i64 9223372036854775807, i64 1, i64 16777216, i64 -1, i64 2, i64 281474976710656, i64 8, i64 9223372036854775807, i64 -9223372036854775808, i64 2048, i64 1, i64 70368744177664, i64 -9223372036854775808, i64 -1, i64 9223372036854775807, i64 -9223372036854775808, i64 256, i64 1891036944286499977, i64 6805277606724854876, i64 -1, i64 -3314940114503702552, i64 8796093022208]
@g1 = global [32 x i5] [i5 -16, i5 8, i5 -1, i5 -1, i5 2, i5 -16, i5 1, i5 3, i5 -1, i5 2, i5 1, i5 15, i5 3, i5 15, i5 -5, i5 3, i5 -16, i5 15, i5 2, i5 0, i5 -1, i5 -1, i5 15, i5 15, i5 4, i5 -1, i5 0, i5 0, i5 0, i5 15, i5 -15, i5 15]
@g2 = global [32 x i64] [i64 2, i64 6798624509747952632, i64 4194304, i64 -7173778794235217399, i64 2, i64 9175664671855880413, i64 -9223372036854775808, i64 562949953421312, i64 -1, i64 17592186044416, i64 33554432, i64 -1, i64 0, i64 0, i64 1, i64 4096, i64 -462197976228830449, i64 4520133196861081337, i64 1, i64 5841818291782365829, i64 2147483648, i64 2, i64 3252075922454814385, i64 2, i64 -9223372036854775808, i64 -9223372036854775808, i64 -1, i64 -9223372036854775808, i64 562949953421312, i64 1, i64 -1, i64 3]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i32 @f0(i64 %p0, i1 %p1, i8 %p2, i64 %p3, i64 %p4, i32 %p5) {
entry:
  br label %b1

b1:                                               ; preds = %b37, %entry
  %i3 = phi i8 [ 0, %entry ], [ %v73, %b37 ]
  %c4 = phi i64 [ %p0, %entry ], [ %v35, %b37 ]
  %v5 = and i64 %p4, 31
  %v6 = getelementptr inbounds i64, ptr @g2, i64 %v5
  store i64 %c4, ptr %v6, align 8
  %v7 = zext i8 %i3 to i16
  %v8 = and i16 %v7, 15
  %v9 = lshr i16 -1, %v8
  %v10 = call i16 @llvm.umax.i16(i16 %v9, i16 %v9)
  %v11 = and i32 %p5, 31
  %v12 = lshr i32 %p5, %v11
  br i1 %p1, label %b13, label %b14

b13:                                              ; preds = %b1
  %v16 = trunc i32 %p5 to i5
  %v17 = sext i5 %v16 to i64
  br label %b15

b14:                                              ; preds = %b1
  br i1 %p1, label %b18, label %b19

b18:                                              ; preds = %b14
  %v21 = and i64 %p0, 31
  %v22 = getelementptr inbounds i5, ptr @g1, i64 %v21
  %v23 = load i5, ptr %v22, align 1
  br label %b20

b19:                                              ; preds = %b14
  store i64 %p3, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 21), align 8
  %v24 = sext i16 %v7 to i128
  %v25 = sub i128 %v24, %v24
  %v26 = call { i128, i1 } @llvm.umul.with.overflow.i128(i128 %v24, i128 %v24)
  %v27 = extractvalue { i128, i1 } %v26, 0
  %v28 = extractvalue { i128, i1 } %v26, 1
  br label %b20

b20:                                              ; preds = %b19, %b18
  %v29 = phi i5 [ %v23, %b18 ], [ -16, %b19 ]
  %v30 = phi i5 [ %v23, %b18 ], [ 1, %b19 ]
  %v31 = and i64 %p3, 31
  %v32 = getelementptr inbounds i64, ptr @g0, i64 %v31
  %v33 = load i64, ptr %v32, align 8
  br label %b15

b15:                                              ; preds = %b20, %b13
  %v34 = phi i5 [ %v16, %b13 ], [ %v30, %b20 ]
  %v35 = phi i64 [ -5449975412144477854, %b13 ], [ %c4, %b20 ]
  %v36 = and i32 %p5, 15
  switch i32 %v36, label %b38 [
    i32 9, label %b39
    i32 7, label %b40
    i32 8, label %b41
    i32 13, label %b39
    i32 3, label %b40
    i32 14, label %b41
  ]

b39:                                              ; preds = %b15, %b15
  %v42 = and i64 %p3, 31
  %v43 = getelementptr inbounds i5, ptr @g1, i64 %v42
  %v44 = load i5, ptr %v43, align 1
  %v45 = trunc i8 %i3 to i7
  %v46 = mul i7 %v45, %v45
  br label %b37

b40:                                              ; preds = %b15, %b15
  %v47 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %p3, i64 %v35)
  %v48 = extractvalue { i64, i1 } %v47, 0
  %v49 = extractvalue { i64, i1 } %v47, 1
  br i1 %p1, label %b50, label %b52

b50:                                              ; preds = %b40
  %v53 = icmp ugt i32 2147483647, %v12
  %v54 = select i1 %v53, i16 %v7, i16 %v7
  %v55 = sub i1 %v53, %p1
  br label %b52

b52:                                              ; preds = %b50, %b40
  %v56 = phi i1 [ true, %b40 ], [ %v49, %b50 ]
  %v57 = phi i1 [ %p1, %b40 ], [ true, %b50 ]
  br label %b37

b41:                                              ; preds = %b15, %b15
  br i1 %p1, label %b58, label %b60

b58:                                              ; preds = %b41
  %v61 = icmp sle i32 %p5, %v12
  %v62 = select i1 %v61, i32 %p5, i32 %p5
  br label %b60

b60:                                              ; preds = %b58, %b41
  %v63 = phi i32 [ %p5, %b41 ], [ %p5, %b58 ]
  %v64 = lshr i32 %v63, 1
  %v65 = srem i32 %v64, 16384
  %v66 = or i32 %v63, 1
  %v67 = lshr i32 735605194, 1
  %v68 = sdiv i32 %v67, %v66
  br label %b37

b38:                                              ; preds = %b15
  %v69 = add i16 %v7, %v7
  br label %b37

b37:                                              ; preds = %b38, %b60, %b52, %b39
  %v70 = phi i5 [ %v34, %b39 ], [ %v34, %b52 ], [ %v34, %b60 ], [ %v34, %b38 ]
  %v71 = phi i5 [ %v34, %b39 ], [ %v34, %b52 ], [ -16, %b60 ], [ %v34, %b38 ]
  %v72 = phi i7 [ %v46, %b39 ], [ -61, %b52 ], [ 1, %b60 ], [ -6, %b38 ]
  %v73 = add i8 %i3, 2
  %v74 = icmp ult i8 %v73, 10
  br i1 %v74, label %b1, label %b2

b2:                                               ; preds = %b37
  %v75 = phi i16 [ 1, %b37 ]
  %v76 = phi i5 [ %v34, %b37 ]
  %v77 = icmp ule i64 %p4, %p0
  %v78 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 23), align 8
  %v79 = mul i64 %v78, %p3
  %v80 = and i64 %v79, 63
  %v81 = shl i64 %v79, %v80
  %v82 = and i64 %v78, 31
  %v83 = getelementptr inbounds i64, ptr @g0, i64 %v82
  %v84 = load i64, ptr %v83, align 8
  %v85 = zext i8 %p2 to i128
  %v86 = icmp slt i128 -1, %v85
  %v87 = select i1 %v86, i128 16384, i128 %v85
  br i1 %p1, label %b88, label %b89

b88:                                              ; preds = %b2
  %v91 = call i8 @llvm.umin.i8(i8 %p2, i8 %p2)
  call void @llvm.memcpy.p0.p0.i64(ptr @g2, ptr @g0, i64 256, i1 false)
  %v92 = and i64 %v81, %v78
  br i1 %v86, label %b93, label %b94

b93:                                              ; preds = %b88
  %v96 = add i64 %v92, %v78
  %v97 = call i1 @llvm.ctpop.i1(i1 %p1)
  br i1 false, label %b98, label %b100

b98:                                              ; preds = %b93
  %v101 = sub i32 %p5, %p5
  br i1 %v97, label %b102, label %b104

b102:                                             ; preds = %b98
  %v105 = lshr i32 %p5, 2
  %v106 = lshr i32 1, 2
  %v107 = add nuw nsw i32 %v105, %v106
  %v108 = sub nsw i32 %v105, %v106
  br label %b104

b104:                                             ; preds = %b102, %b98
  %v109 = phi i32 [ %v101, %b98 ], [ %v108, %b102 ]
  %v110 = icmp uge i16 %v75, %v75
  %v111 = select i1 %v110, i16 %v75, i16 %v75
  %v112 = and i64 %v92, 31
  %v113 = getelementptr inbounds i5, ptr @g1, i64 %v112
  store i5 %v76, ptr %v113, align 1
  br label %b100

b100:                                             ; preds = %b104, %b93
  %v114 = phi i32 [ %p5, %b93 ], [ %p5, %b104 ]
  %v115 = phi i16 [ %v75, %b93 ], [ %v111, %b104 ]
  %v116 = or i16 %v75, %v115
  br label %b95

b94:                                              ; preds = %b88
  %v117 = call i16 @llvm.bswap.i16(i16 %v75)
  br label %b95

b95:                                              ; preds = %b94, %b100
  %v118 = phi i32 [ %p5, %b100 ], [ %p5, %b94 ]
  %v119 = phi i16 [ %v115, %b100 ], [ %v75, %b94 ]
  %v120 = phi i64 [ %v92, %b100 ], [ %v81, %b94 ]
  br label %b90

b89:                                              ; preds = %b2
  %v121 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 25), align 8
  br label %b90

b90:                                              ; preds = %b89, %b95
  %v122 = phi i64 [ %v120, %b95 ], [ %v121, %b89 ]
  %v123 = phi i32 [ %p5, %b95 ], [ %p5, %b89 ]
  %v124 = and i64 %v81, 31
  %v125 = getelementptr inbounds i64, ptr @g2, i64 %v124
  %v126 = load i64, ptr %v125, align 8
  %v127 = and i16 %v75, 15
  %v128 = ashr i16 %v75, %v127
  %v129 = add i64 %v81, %v122
  call void @llvm.memcpy.p0.p0.i64(ptr @g2, ptr @g0, i64 256, i1 false)
  %v130 = zext i8 %p2 to i128
  %v131 = and i64 %v84, 31
  %v132 = getelementptr inbounds i64, ptr @g0, i64 %v131
  store i64 %v84, ptr %v132, align 8
  %v133 = and i64 %v84, 31
  %v134 = getelementptr inbounds i64, ptr @g0, i64 %v133
  store i64 %v126, ptr %v134, align 8
  %v137 = and i32 %v123, 7
  %v138 = or i32 %v137, 1
  %v139 = mul i32 %v138, 3
  br label %b135

b135:                                             ; preds = %b135, %b90
  %i140 = phi i32 [ 0, %b90 ], [ %v143, %b135 ]
  %c141 = phi i1 [ %p1, %b90 ], [ false, %b135 ]
  store i64 %v129, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 22), align 8
  %v142 = and i1 true, %v77
  %v143 = add i32 %i140, 3
  %v144 = icmp ne i32 %v143, %v139
  br i1 %v144, label %b135, label %b136

b136:                                             ; preds = %b135
  %v145 = phi i1 [ %v86, %b135 ]
  %v146 = and i32 %p5, 31
  %v147 = ashr i32 %v123, %v146
  %v148 = trunc i64 %v81 to i48
  %v149 = trunc i48 %v148 to i5
  %v150 = add i16 %v75, %v75
  %v151 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 12), align 8
  br i1 %p1, label %b152, label %b153

b152:                                             ; preds = %b136
  store i64 %v151, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 9), align 8
  %v155 = add i32 %p5, %p5
  br label %b154

b153:                                             ; preds = %b136
  %v156 = sub i32 64, %v147
  %v157 = and i64 %v126, 63
  %v158 = lshr i64 %p0, %v157
  %v159 = xor i32 %p5, %v156
  br label %b154

b154:                                             ; preds = %b153, %b152
  %v160 = phi i32 [ %v123, %b152 ], [ %v159, %b153 ]
  %v161 = phi i32 [ %v123, %b152 ], [ %v147, %b153 ]
  %v162 = phi i32 [ %v155, %b152 ], [ %v156, %b153 ]
  %v163 = and i64 %v151, 63
  %v164 = lshr i64 2, %v163
  store i64 -1, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 2), align 8
  %v165 = xor i64 %v164, %v129
  %v166 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 15), align 8
  %v167 = call i16 @llvm.ctpop.i16(i16 %v128)
  %v168 = icmp ugt i32 %v147, %v161
  %v169 = select i1 %v168, i16 %v75, i16 %v150
  %v170 = and i64 %v165, 31
  %v171 = getelementptr inbounds i64, ptr @g2, i64 %v170
  %v172 = load i64, ptr %v171, align 8
  br i1 %v145, label %b173, label %b174

b173:                                             ; preds = %b154
  %v176 = icmp uge i32 %v160, -1376754154
  %v177 = select i1 %v176, i32 %p5, i32 %v162
  %v178 = icmp sgt i32 %v177, %v161
  %v179 = select i1 %v178, i32 %v162, i32 %v177
  br label %b175

b174:                                             ; preds = %b154
  %v180 = sub i32 %v123, %v160
  br i1 %v168, label %b181, label %b182

b181:                                             ; preds = %b174
  %v184 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 7), align 8
  br label %b183

b182:                                             ; preds = %b174
  %v185 = mul i5 %v76, %v149
  %v186 = add i1 %v86, %v168
  br label %b183

b183:                                             ; preds = %b182, %b181
  %v187 = phi i64 [ 3, %b181 ], [ %v165, %b182 ]
  %v188 = phi i64 [ %v166, %b181 ], [ %v166, %b182 ]
  %v189 = and i32 %p5, %v162
  %v190 = and i32 %v180, 15
  switch i32 %v190, label %b192 [
    i32 12, label %b193
    i32 3, label %b194
    i32 9, label %b195
    i32 13, label %b196
    i32 8, label %b193
    i32 2, label %b194
  ]

b193:                                             ; preds = %b183, %b183
  %v197 = call i32 @llvm.bitreverse.i32(i32 %v180)
  %v198 = lshr i128 %v85, 2
  %v199 = lshr i128 %v130, 2
  %v200 = add nsw i128 %v198, %v199
  %v201 = sub nsw i128 %v198, %v199
  br label %b191

b194:                                             ; preds = %b183, %b183
  br label %b191

b195:                                             ; preds = %b183
  %v202 = call i64 @llvm.smax.i64(i64 %v166, i64 %v188)
  %v203 = call i32 @llvm.ctpop.i32(i32 -2147483648)
  %v204 = add i64 %v202, %v84
  br label %b191

b196:                                             ; preds = %b183
  %v205 = and i1 %v168, %v145
  %v206 = mul i32 %v180, %v189
  br label %b191

b192:                                             ; preds = %b183
  %v207 = and i64 %v166, 31
  %v208 = getelementptr inbounds i5, ptr @g1, i64 %v207
  %v209 = load i5, ptr %v208, align 1
  br label %b191

b191:                                             ; preds = %b192, %b196, %b195, %b194, %b193
  %v210 = phi i128 [ %v130, %b193 ], [ %v85, %b194 ], [ %v85, %b195 ], [ %v130, %b196 ], [ %v87, %b192 ]
  br label %b175

b175:                                             ; preds = %b191, %b173
  %v211 = phi i1 [ %v176, %b173 ], [ %v145, %b191 ]
  ret i32 %v161
}

; Function Attrs: alwaysinline
define i64 @f1(i17 %p0, i1 %p1, i128 %p2, i32 %p3, i32 %p4) #0 {
entry:
  %v214 = trunc i128 %p2 to i24
  br label %b212

b212:                                             ; preds = %b243, %entry
  %i215 = phi i64 [ 0, %entry ], [ %v244, %b243 ]
  %c216 = phi i64 [ 7965212425144819978, %entry ], [ %v220, %b243 ]
  %c217 = phi i1 [ %p1, %entry ], [ true, %b243 ]
  %c218 = phi i24 [ %v214, %entry ], [ %v214, %b243 ]
  %v219 = sext i1 %p1 to i7
  %v220 = zext i7 %v219 to i64
  %v221 = and i1 %p1, false
  %v222 = lshr i1 false, %v221
  br i1 true, label %b223, label %b224

b223:                                             ; preds = %b212
  %v226 = trunc i32 %p4 to i8
  %v227 = call i32 @f0(i64 %v220, i1 %c217, i8 %v226, i64 %i215, i64 %c216, i32 %p3)
  %v228 = icmp ne i64 %c216, %c216
  %v229 = select i1 %v228, i32 %p4, i32 %p3
  %v230 = zext i64 %c216 to i128
  br label %b225

b224:                                             ; preds = %b212
  %v231 = or i128 %p2, 1
  %v232 = lshr i128 %p2, 1
  %v233 = sdiv i128 %v232, %v231
  %v234 = and i64 %i215, 31
  %v235 = getelementptr inbounds i64, ptr @g2, i64 %v234
  store i64 %c216, ptr %v235, align 8
  br label %b225

b225:                                             ; preds = %b224, %b223
  %v236 = phi i1 [ %v222, %b223 ], [ %v222, %b224 ]
  %v237 = sext i1 %v222 to i8
  %v238 = sub i8 %v237, %v237
  %v239 = lshr i32 %p3, 1
  %v240 = srem i32 %v239, 506037982
  %v241 = sub i32 -1552012105, %p4
  %v242 = add i8 109, %v237
  br i1 %v222, label %b213, label %b243

b243:                                             ; preds = %b225
  call void @llvm.memset.p0.i64(ptr @g2, i8 %v242, i64 256, i1 false)
  %v244 = add i64 %i215, 1
  %v245 = icmp ult i64 %v244, 34
  br i1 %v245, label %b212, label %b213

b213:                                             ; preds = %b243, %b225
  %v246 = phi i24 [ %v214, %b225 ], [ %v214, %b243 ]
  %v247 = phi i32 [ %v240, %b225 ], [ -1588567991, %b243 ]
  %v248 = phi i32 [ %p4, %b225 ], [ %p4, %b243 ]
  %v249 = zext i1 %p1 to i64
  %v250 = and i64 %v249, 31
  %v251 = getelementptr inbounds i64, ptr @g0, i64 %v250
  store i64 %v249, ptr %v251, align 8
  %v252 = add i32 %p4, %v248
  %v253 = and i64 %v249, 31
  %v254 = getelementptr inbounds i64, ptr @g0, i64 %v253
  %v255 = load i64, ptr %v254, align 8
  %v256 = and i128 %p2, -5883831575363490346
  %v257 = or i24 %v246, %v246
  ret i64 %v255
}

define i64 @f2(i128 %p0, i5 %p1, i32 %p2, i64 %p3, i24 %p4) {
entry:
  br i1 false, label %b258, label %b260

b258:                                             ; preds = %entry
  %v261 = and i32 %p2, 31
  %v262 = lshr i32 %p2, %v261
  %v263 = trunc i24 %p4 to i1
  %v264 = icmp ugt i1 %v263, true
  store i64 %p3, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 16), align 8
  %v265 = and i64 -1, 31
  %v266 = getelementptr inbounds i64, ptr @g0, i64 %v265
  %v267 = load i64, ptr %v266, align 8
  br label %b260

b260:                                             ; preds = %b258, %entry
  %v268 = phi i1 [ false, %entry ], [ %v263, %b258 ]
  %v269 = lshr i64 -1, 2
  %v270 = lshr i64 %p3, 2
  %v271 = add nsw i64 %v269, %v270
  %v272 = sub nsw i64 %v269, %v270
  %v273 = and i1 %v268, false
  %v274 = lshr i1 %v268, %v273
  %v275 = zext i1 %v274 to i63
  %v276 = trunc i63 %v275 to i32
  %v277 = and i64 %v271, 63
  %v278 = ashr i64 %v272, %v277
  %v279 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %v278, i64 %v272)
  %v280 = extractvalue { i64, i1 } %v279, 0
  %v281 = extractvalue { i64, i1 } %v279, 1
  br i1 %v268, label %b282, label %b284

b282:                                             ; preds = %b260
  %v285 = lshr i32 %p2, 2
  %v286 = lshr i32 %v276, 2
  %v287 = add nuw nsw i32 %v285, %v286
  %v288 = sub nsw i32 %v285, %v286
  %v289 = and i64 %p3, 31
  %v290 = getelementptr inbounds i64, ptr @g0, i64 %v289
  %v291 = load i64, ptr %v290, align 8
  %v292 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %v288, i32 %v287)
  %v293 = extractvalue { i32, i1 } %v292, 0
  %v294 = extractvalue { i32, i1 } %v292, 1
  %v295 = trunc i64 %v271 to i8
  %v296 = lshr i8 %v295, 1
  %v297 = srem i8 %v296, 32
  %v298 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 26), align 1
  br label %b284

b284:                                             ; preds = %b282, %b260
  %v299 = phi i8 [ 2, %b260 ], [ %v297, %b282 ]
  %v300 = phi i64 [ %v280, %b260 ], [ %v291, %b282 ]
  %v301 = and i64 %v278, 31
  %v302 = getelementptr inbounds i64, ptr @g2, i64 %v301
  %v303 = load i64, ptr %v302, align 8
  %v304 = and i64 %v303, 31
  %v305 = getelementptr inbounds i5, ptr @g1, i64 %v304
  %v306 = load i5, ptr %v305, align 1
  %v307 = and i64 %v300, 31
  %v308 = getelementptr inbounds i64, ptr @g0, i64 %v307
  store i64 %p3, ptr %v308, align 8
  %v309 = and i64 1048576, 31
  %v310 = getelementptr inbounds i5, ptr @g1, i64 %v309
  store i5 %v306, ptr %v310, align 1
  %v311 = and i64 %v280, %v303
  %v312 = icmp ule i64 %v300, %v278
  %v313 = or i32 %v276, %p2
  %v314 = sub i1 %v274, %v281
  %v315 = sub i64 %v311, %v300
  %v316 = and i32 2147483647, 31
  %v317 = lshr i32 %v276, %v316
  %v318 = sub i64 %v271, %v272
  %v319 = sub i64 %v311, -1
  %v320 = trunc i64 %v303 to i17
  %v321 = call i17 @llvm.smax.i17(i17 %v320, i17 %v320)
  %v322 = icmp sge i5 %v306, %v306
  %v323 = select i1 %v322, i32 %v276, i32 %p2
  call void @llvm.memset.p0.i64(ptr @g2, i8 %v299, i64 47, i1 false)
  %v324 = icmp ne i32 %p2, %v276
  %v325 = select i1 %v324, i24 %p4, i24 %p4
  %v326 = and i32 %p2, 31
  %v327 = shl i32 %v313, %v326
  %v328 = sext i17 %v320 to i33
  %v329 = add i33 %v328, %v328
  %v330 = sub i32 %v327, %v317
  %v331 = call i63 @llvm.ctlz.i63(i63 %v275, i1 false)
  %v332 = trunc i64 %v319 to i16
  %v333 = add i16 32767, %v332
  %v334 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %v315, i64 %v311)
  %v335 = extractvalue { i64, i1 } %v334, 0
  %v336 = extractvalue { i64, i1 } %v334, 1
  %v337 = sub i8 %v299, 2
  %v338 = trunc i128 %p0 to i16
  %v339 = or i1 %v322, %v322
  %v340 = add i64 -9223372036854775808, %v335
  %v341 = call i32 @llvm.ctpop.i32(i32 %v317)
  store i64 %v335, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 3), align 8
  %v342 = and i1 %v312, %v336
  %v343 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 4), align 1
  %v344 = sub i64 %v278, %v319
  %v345 = and i16 %v332, 15
  %v346 = ashr i16 %v332, %v345
  %v347 = call i64 @llvm.uadd.sat.i64(i64 %v340, i64 %v278)
  %v348 = add i32 %v323, %v330
  %v349 = icmp sgt i32 %v327, %v276
  %v350 = select i1 %v349, i32 %v330, i32 %v330
  %v351 = call i64 @llvm.fshl.i64(i64 %v335, i64 4976502378904235580, i64 %v347)
  %v352 = and i64 %v344, 31
  %v353 = getelementptr inbounds i5, ptr @g1, i64 %v352
  %v354 = load i5, ptr %v353, align 1
  ret i64 %v278
}

; Function Attrs: noinline
define i48 @f3(i64 %p0, i1 %p1, i64 %p2, i16 %p3) #1 {
entry:
  br i1 %p1, label %b355, label %b356

b355:                                             ; preds = %entry
  %v358 = and i64 %p2, 31
  %v359 = getelementptr inbounds i64, ptr @g2, i64 %v358
  %v360 = load i64, ptr %v359, align 8
  %v361 = or i64 %v360, %v360
  %v362 = sext i1 %p1 to i32
  %v363 = icmp ult i32 %v362, %v362
  %v364 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 30), align 8
  br label %b357

b356:                                             ; preds = %entry
  %v365 = call i64 @llvm.cttz.i64(i64 %p0, i1 false)
  %v366 = or i64 %p0, 1
  %v367 = lshr i64 %p0, 1
  %v368 = srem i64 %v367, %v366
  %v369 = trunc i64 %v368 to i8
  %v370 = or i8 %v369, 1
  %v371 = lshr i8 %v369, 1
  %v372 = srem i8 %v371, %v370
  %v373 = icmp slt i8 %v369, %v372
  %v374 = select i1 %v373, i8 %v369, i8 %v372
  %v375 = and i64 %p2, 31
  %v376 = getelementptr inbounds i5, ptr @g1, i64 %v375
  %v377 = load i5, ptr %v376, align 1
  br label %b357

b357:                                             ; preds = %b356, %b355
  %v378 = phi i32 [ %v362, %b355 ], [ 1, %b356 ]
  %v379 = or i1 false, false
  %v380 = mul i64 %p2, %p2
  %v381 = and i64 %v380, 31
  %v382 = getelementptr inbounds i5, ptr @g1, i64 %v381
  %v383 = load i5, ptr %v382, align 1
  %v384 = call i1 @llvm.ctpop.i1(i1 %v379)
  %v385 = trunc i32 %v378 to i8
  %v386 = add i8 %v385, %v385
  %v387 = call i32 @f0(i64 %p0, i1 %v379, i8 %v386, i64 %p0, i64 %v380, i32 %v378)
  %v388 = zext i64 %v380 to i128
  %v389 = sext i1 %p1 to i24
  %v390 = call i64 @f2(i128 %v388, i5 %v383, i32 %v387, i64 %v380, i24 %v389)
  %v391 = and i32 0, 31
  %v392 = shl i32 %v378, %v391
  %v393 = add i64 %p2, 17179869184
  %v394 = zext i32 %v378 to i64
  %v395 = xor i64 %v394, 9223372036854775807
  %v396 = add i63 448087426927419439, 144115188075855872
  %v397 = mul i1 %p1, %p1
  %v400 = and i64 %v395, 7
  %v401 = or i64 %v400, 1
  %v402 = mul i64 %v401, 3
  br label %b398

b398:                                             ; preds = %b408, %b357
  %i403 = phi i64 [ 0, %b357 ], [ %v418, %b408 ]
  %c404 = phi i32 [ %v392, %b357 ], [ 4194304, %b408 ]
  %c405 = phi i32 [ %v378, %b357 ], [ %v392, %b408 ]
  br i1 %v397, label %b406, label %b408

b406:                                             ; preds = %b398
  %v409 = icmp slt i8 %v385, %v385
  %v410 = select i1 %v409, i8 %v386, i8 %v386
  br label %b408

b408:                                             ; preds = %b406, %b398
  %v411 = phi i8 [ %v385, %b398 ], [ %v385, %b406 ]
  %v412 = call i64 @llvm.bitreverse.i64(i64 %v393)
  %v413 = add i64 %v412, %i403
  %v414 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 26), align 1
  %v415 = and i64 %v413, 31
  %v416 = getelementptr inbounds i64, ptr @g0, i64 %v415
  %v417 = load i64, ptr %v416, align 8
  %v418 = add i64 %i403, 3
  %v419 = icmp ult i64 %v418, %v402
  br i1 %v419, label %b398, label %b399

b399:                                             ; preds = %b408
  %v420 = phi i8 [ %v385, %b408 ]
  %v421 = phi i64 [ %v413, %b408 ]
  %v422 = phi i8 [ %v385, %b408 ]
  %v423 = zext i32 %v392 to i33
  %v424 = sub i33 1958294124, %v423
  %v425 = and i8 -128, 15
  switch i8 %v425, label %b427 [
    i8 6, label %b428
    i8 15, label %b429
    i8 9, label %b430
    i8 10, label %b431
    i8 13, label %b428
    i8 2, label %b429
  ]

b428:                                             ; preds = %b399, %b399
  %v432 = icmp ugt i64 %v421, %v394
  %v433 = and i64 %p2, 31
  %v434 = getelementptr inbounds i64, ptr @g0, i64 %v433
  store i64 %v421, ptr %v434, align 8
  br label %b426

b429:                                             ; preds = %b399, %b399
  %v435 = sub i8 %v386, %v386
  br label %b426

b430:                                             ; preds = %b399
  %v436 = and i64 %v393, 31
  %v437 = getelementptr inbounds i64, ptr @g0, i64 %v436
  store i64 %v394, ptr %v437, align 8
  %v438 = and i64 %v395, 31
  %v439 = getelementptr inbounds i64, ptr @g0, i64 %v438
  store i64 %v393, ptr %v439, align 8
  br label %b426

b431:                                             ; preds = %b399
  %v440 = or i32 %v387, %v392
  %v441 = icmp ne i8 %v386, %v385
  %v442 = select i1 %v441, i64 %v393, i64 %v394
  %v443 = zext i32 %v440 to i48
  %v444 = or i48 %v443, %v443
  br label %b426

b427:                                             ; preds = %b399
  %v445 = sext i16 %p3 to i17
  %v446 = icmp ugt i17 %v445, %v445
  %v447 = select i1 %v446, i17 -65536, i17 %v445
  %v448 = and i64 %v380, 31
  %v449 = getelementptr inbounds i64, ptr @g0, i64 %v448
  store i64 %v394, ptr %v449, align 8
  %v450 = lshr i64 %v394, 2
  %v451 = lshr i64 137438953472, 2
  %v452 = add nuw nsw i64 %v450, %v451
  %v453 = sub nsw i64 %v450, %v451
  br label %b426

b426:                                             ; preds = %b427, %b431, %b430, %b429, %b428
  %v454 = phi i1 [ %v384, %b428 ], [ %v384, %b429 ], [ %v397, %b430 ], [ %v397, %b431 ], [ %v384, %b427 ]
  %v455 = phi i1 [ %v432, %b428 ], [ %v397, %b429 ], [ %v379, %b430 ], [ true, %b431 ], [ %v384, %b427 ]
  %v456 = phi i1 [ %v384, %b428 ], [ %v384, %b429 ], [ %v379, %b430 ], [ false, %b431 ], [ %v384, %b427 ]
  %v457 = add i32 %v378, %v378
  %v458 = lshr i64 %v393, 2
  %v459 = lshr i64 %v394, 2
  %v460 = add nsw i64 %v458, %v459
  %v461 = sub nsw i64 %v458, %v459
  %v462 = icmp sgt i1 %v454, %v454
  %v463 = select i1 %v462, i16 %p3, i16 %p3
  %v464 = zext i8 %v422 to i32
  %v465 = lshr i64 %v421, 2
  %v466 = lshr i64 %v460, 2
  %v467 = add nuw nsw i64 %v465, %v466
  %v468 = sub nsw i64 %v465, %v466
  %v469 = add i1 %v397, false
  %v470 = sext i1 %v454 to i7
  %v471 = call i7 @llvm.abs.i7(i7 %v470, i1 false)
  %v472 = and i32 4096, 31
  %v473 = ashr i32 %v392, %v472
  %v474 = or i32 2097152, %v473
  %v477 = and i64 %v460, 7
  %v478 = or i64 %v477, 1
  %v479 = mul i64 %v478, 3
  br label %b475

b475:                                             ; preds = %b475, %b426
  %i480 = phi i64 [ 0, %b426 ], [ %v486, %b475 ]
  %c481 = phi i64 [ %v395, %b426 ], [ %v421, %b475 ]
  %c482 = phi i33 [ %v423, %b426 ], [ %v423, %b475 ]
  %c483 = phi i16 [ %p3, %b426 ], [ %p3, %b475 ]
  %c484 = phi i8 [ %v385, %b426 ], [ %v420, %b475 ]
  %v485 = trunc i32 %v473 to i8
  %v486 = add i64 %i480, 3
  %v487 = icmp ult i64 %v486, %v479
  br i1 %v487, label %b475, label %b476

b476:                                             ; preds = %b475
  %v488 = phi i16 [ %v463, %b475 ]
  %v489 = phi i16 [ -1, %b475 ]
  %v490 = or i32 %v473, 1
  %v491 = lshr i32 -1207665380, 1
  %v492 = sdiv i32 %v491, %v490
  br i1 %v456, label %b493, label %b494

b493:                                             ; preds = %b476
  %v496 = add i64 9223372036854775807, %v468
  %v497 = and i64 %v467, 31
  %v498 = getelementptr inbounds i64, ptr @g2, i64 %v497
  %v499 = load i64, ptr %v498, align 8
  %v500 = and i64 %v499, 31
  %v501 = getelementptr inbounds i5, ptr @g1, i64 %v500
  %v502 = load i5, ptr %v501, align 1
  br label %b495

b494:                                             ; preds = %b476
  %v503 = and i64 262144, 31
  %v504 = getelementptr inbounds i5, ptr @g1, i64 %v503
  store i5 %v383, ptr %v504, align 1
  %v505 = or i32 -2147483648, %v457
  %v506 = and i64 %v390, 31
  %v507 = getelementptr inbounds i64, ptr @g2, i64 %v506
  %v508 = load i64, ptr %v507, align 8
  br label %b495

b495:                                             ; preds = %b494, %b493
  %v509 = phi i64 [ %v499, %b493 ], [ %v468, %b494 ]
  %v510 = phi i5 [ %v502, %b493 ], [ %v383, %b494 ]
  %v511 = and i64 %v395, 31
  %v512 = getelementptr inbounds i64, ptr @g2, i64 %v511
  store i64 -1, ptr %v512, align 8
  call void @llvm.memset.p0.i64(ptr @g2, i8 %v422, i64 204, i1 false)
  %v513 = and i16 -32768, 15
  switch i16 %v513, label %b515 [
    i16 14, label %b516
    i16 3, label %b517
    i16 13, label %b518
    i16 0, label %b519
    i16 15, label %b516
    i16 8, label %b517
    i16 10, label %b518
    i16 6, label %b519
  ]

b516:                                             ; preds = %b495, %b495
  %v520 = sub i32 561291204, %v474
  br label %b514

b517:                                             ; preds = %b495, %b495
  br label %b514

b518:                                             ; preds = %b495, %b495
  br label %b514

b519:                                             ; preds = %b495, %b495
  br label %b514

b515:                                             ; preds = %b495
  br label %b514

b514:                                             ; preds = %b515, %b519, %b518, %b517, %b516
  %v521 = phi i32 [ %v492, %b516 ], [ %v474, %b517 ], [ %v473, %b518 ], [ %v492, %b519 ], [ %v474, %b515 ]
  %v522 = zext i32 %v474 to i48
  ret i48 %v522
}

define i32 @main() {
entry:
  %v523 = call i32 @f0(i64 -3305981406130620799, i1 false, i8 47, i64 0, i64 9223372036854775807, i32 -1)
  %v524 = zext i32 %v523 to i64
  %v525 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v526 = mul i64 %v525, 6364136223846793005
  %v527 = xor i64 %v526, %v524
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v527)
  %v528 = call i32 @f0(i64 2, i1 false, i8 -1, i64 0, i64 -1, i32 2048)
  %v529 = zext i32 %v528 to i64
  %v530 = call i64 @llvm.fshl.i64(i64 %v527, i64 %v527, i64 7)
  %v531 = mul i64 %v530, 6364136223846793005
  %v532 = xor i64 %v531, %v529
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v532)
  %v533 = call i64 @f1(i17 65535, i1 false, i128 9223372036854775807, i32 2147483647, i32 2)
  %v534 = call i64 @llvm.fshl.i64(i64 %v532, i64 %v532, i64 7)
  %v535 = mul i64 %v534, 6364136223846793005
  %v536 = xor i64 %v535, %v533
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v536)
  %v537 = call i64 @f2(i128 -9223372036854775808, i5 1, i32 -2147483648, i64 1048576, i24 -8231579)
  %v538 = call i64 @llvm.fshl.i64(i64 %v536, i64 %v536, i64 7)
  %v539 = mul i64 %v538, 6364136223846793005
  %v540 = xor i64 %v539, %v537
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v540)
  %v541 = call i64 @f2(i128 -1, i5 2, i32 1, i64 1, i24 -1)
  %v542 = call i64 @llvm.fshl.i64(i64 %v540, i64 %v540, i64 7)
  %v543 = mul i64 %v542, 6364136223846793005
  %v544 = xor i64 %v543, %v541
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v544)
  %v545 = call i48 @f3(i64 -5847297329066309621, i1 true, i64 -9223372036854775808, i16 3)
  %v546 = zext i48 %v545 to i64
  %v547 = call i64 @llvm.fshl.i64(i64 %v544, i64 %v544, i64 7)
  %v548 = mul i64 %v547, 6364136223846793005
  %v549 = xor i64 %v548, %v546
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v549)
  %v550 = load i64, ptr @g0, align 8
  %v551 = call i64 @llvm.fshl.i64(i64 %v549, i64 %v549, i64 7)
  %v552 = mul i64 %v551, 6364136223846793005
  %v553 = xor i64 %v552, %v550
  %v554 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 1), align 8
  %v555 = call i64 @llvm.fshl.i64(i64 %v553, i64 %v553, i64 7)
  %v556 = mul i64 %v555, 6364136223846793005
  %v557 = xor i64 %v556, %v554
  %v558 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 2), align 8
  %v559 = call i64 @llvm.fshl.i64(i64 %v557, i64 %v557, i64 7)
  %v560 = mul i64 %v559, 6364136223846793005
  %v561 = xor i64 %v560, %v558
  %v562 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 3), align 8
  %v563 = call i64 @llvm.fshl.i64(i64 %v561, i64 %v561, i64 7)
  %v564 = mul i64 %v563, 6364136223846793005
  %v565 = xor i64 %v564, %v562
  %v566 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 4), align 8
  %v567 = call i64 @llvm.fshl.i64(i64 %v565, i64 %v565, i64 7)
  %v568 = mul i64 %v567, 6364136223846793005
  %v569 = xor i64 %v568, %v566
  %v570 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 5), align 8
  %v571 = call i64 @llvm.fshl.i64(i64 %v569, i64 %v569, i64 7)
  %v572 = mul i64 %v571, 6364136223846793005
  %v573 = xor i64 %v572, %v570
  %v574 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 6), align 8
  %v575 = call i64 @llvm.fshl.i64(i64 %v573, i64 %v573, i64 7)
  %v576 = mul i64 %v575, 6364136223846793005
  %v577 = xor i64 %v576, %v574
  %v578 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 7), align 8
  %v579 = call i64 @llvm.fshl.i64(i64 %v577, i64 %v577, i64 7)
  %v580 = mul i64 %v579, 6364136223846793005
  %v581 = xor i64 %v580, %v578
  %v582 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 8), align 8
  %v583 = call i64 @llvm.fshl.i64(i64 %v581, i64 %v581, i64 7)
  %v584 = mul i64 %v583, 6364136223846793005
  %v585 = xor i64 %v584, %v582
  %v586 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 9), align 8
  %v587 = call i64 @llvm.fshl.i64(i64 %v585, i64 %v585, i64 7)
  %v588 = mul i64 %v587, 6364136223846793005
  %v589 = xor i64 %v588, %v586
  %v590 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 10), align 8
  %v591 = call i64 @llvm.fshl.i64(i64 %v589, i64 %v589, i64 7)
  %v592 = mul i64 %v591, 6364136223846793005
  %v593 = xor i64 %v592, %v590
  %v594 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 11), align 8
  %v595 = call i64 @llvm.fshl.i64(i64 %v593, i64 %v593, i64 7)
  %v596 = mul i64 %v595, 6364136223846793005
  %v597 = xor i64 %v596, %v594
  %v598 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 12), align 8
  %v599 = call i64 @llvm.fshl.i64(i64 %v597, i64 %v597, i64 7)
  %v600 = mul i64 %v599, 6364136223846793005
  %v601 = xor i64 %v600, %v598
  %v602 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 13), align 8
  %v603 = call i64 @llvm.fshl.i64(i64 %v601, i64 %v601, i64 7)
  %v604 = mul i64 %v603, 6364136223846793005
  %v605 = xor i64 %v604, %v602
  %v606 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 14), align 8
  %v607 = call i64 @llvm.fshl.i64(i64 %v605, i64 %v605, i64 7)
  %v608 = mul i64 %v607, 6364136223846793005
  %v609 = xor i64 %v608, %v606
  %v610 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 15), align 8
  %v611 = call i64 @llvm.fshl.i64(i64 %v609, i64 %v609, i64 7)
  %v612 = mul i64 %v611, 6364136223846793005
  %v613 = xor i64 %v612, %v610
  %v614 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 16), align 8
  %v615 = call i64 @llvm.fshl.i64(i64 %v613, i64 %v613, i64 7)
  %v616 = mul i64 %v615, 6364136223846793005
  %v617 = xor i64 %v616, %v614
  %v618 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 17), align 8
  %v619 = call i64 @llvm.fshl.i64(i64 %v617, i64 %v617, i64 7)
  %v620 = mul i64 %v619, 6364136223846793005
  %v621 = xor i64 %v620, %v618
  %v622 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 18), align 8
  %v623 = call i64 @llvm.fshl.i64(i64 %v621, i64 %v621, i64 7)
  %v624 = mul i64 %v623, 6364136223846793005
  %v625 = xor i64 %v624, %v622
  %v626 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 19), align 8
  %v627 = call i64 @llvm.fshl.i64(i64 %v625, i64 %v625, i64 7)
  %v628 = mul i64 %v627, 6364136223846793005
  %v629 = xor i64 %v628, %v626
  %v630 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 20), align 8
  %v631 = call i64 @llvm.fshl.i64(i64 %v629, i64 %v629, i64 7)
  %v632 = mul i64 %v631, 6364136223846793005
  %v633 = xor i64 %v632, %v630
  %v634 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 21), align 8
  %v635 = call i64 @llvm.fshl.i64(i64 %v633, i64 %v633, i64 7)
  %v636 = mul i64 %v635, 6364136223846793005
  %v637 = xor i64 %v636, %v634
  %v638 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 22), align 8
  %v639 = call i64 @llvm.fshl.i64(i64 %v637, i64 %v637, i64 7)
  %v640 = mul i64 %v639, 6364136223846793005
  %v641 = xor i64 %v640, %v638
  %v642 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 23), align 8
  %v643 = call i64 @llvm.fshl.i64(i64 %v641, i64 %v641, i64 7)
  %v644 = mul i64 %v643, 6364136223846793005
  %v645 = xor i64 %v644, %v642
  %v646 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 24), align 8
  %v647 = call i64 @llvm.fshl.i64(i64 %v645, i64 %v645, i64 7)
  %v648 = mul i64 %v647, 6364136223846793005
  %v649 = xor i64 %v648, %v646
  %v650 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 25), align 8
  %v651 = call i64 @llvm.fshl.i64(i64 %v649, i64 %v649, i64 7)
  %v652 = mul i64 %v651, 6364136223846793005
  %v653 = xor i64 %v652, %v650
  %v654 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 26), align 8
  %v655 = call i64 @llvm.fshl.i64(i64 %v653, i64 %v653, i64 7)
  %v656 = mul i64 %v655, 6364136223846793005
  %v657 = xor i64 %v656, %v654
  %v658 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 27), align 8
  %v659 = call i64 @llvm.fshl.i64(i64 %v657, i64 %v657, i64 7)
  %v660 = mul i64 %v659, 6364136223846793005
  %v661 = xor i64 %v660, %v658
  %v662 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 28), align 8
  %v663 = call i64 @llvm.fshl.i64(i64 %v661, i64 %v661, i64 7)
  %v664 = mul i64 %v663, 6364136223846793005
  %v665 = xor i64 %v664, %v662
  %v666 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 29), align 8
  %v667 = call i64 @llvm.fshl.i64(i64 %v665, i64 %v665, i64 7)
  %v668 = mul i64 %v667, 6364136223846793005
  %v669 = xor i64 %v668, %v666
  %v670 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 30), align 8
  %v671 = call i64 @llvm.fshl.i64(i64 %v669, i64 %v669, i64 7)
  %v672 = mul i64 %v671, 6364136223846793005
  %v673 = xor i64 %v672, %v670
  %v674 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g0, i64 0, i64 31), align 8
  %v675 = call i64 @llvm.fshl.i64(i64 %v673, i64 %v673, i64 7)
  %v676 = mul i64 %v675, 6364136223846793005
  %v677 = xor i64 %v676, %v674
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v677)
  %v678 = load i5, ptr @g1, align 1
  %v679 = sext i5 %v678 to i64
  %v680 = call i64 @llvm.fshl.i64(i64 %v677, i64 %v677, i64 7)
  %v681 = mul i64 %v680, 6364136223846793005
  %v682 = xor i64 %v681, %v679
  %v683 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 1), align 1
  %v684 = sext i5 %v683 to i64
  %v685 = call i64 @llvm.fshl.i64(i64 %v682, i64 %v682, i64 7)
  %v686 = mul i64 %v685, 6364136223846793005
  %v687 = xor i64 %v686, %v684
  %v688 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 2), align 1
  %v689 = sext i5 %v688 to i64
  %v690 = call i64 @llvm.fshl.i64(i64 %v687, i64 %v687, i64 7)
  %v691 = mul i64 %v690, 6364136223846793005
  %v692 = xor i64 %v691, %v689
  %v693 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 3), align 1
  %v694 = sext i5 %v693 to i64
  %v695 = call i64 @llvm.fshl.i64(i64 %v692, i64 %v692, i64 7)
  %v696 = mul i64 %v695, 6364136223846793005
  %v697 = xor i64 %v696, %v694
  %v698 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 4), align 1
  %v699 = sext i5 %v698 to i64
  %v700 = call i64 @llvm.fshl.i64(i64 %v697, i64 %v697, i64 7)
  %v701 = mul i64 %v700, 6364136223846793005
  %v702 = xor i64 %v701, %v699
  %v703 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 5), align 1
  %v704 = sext i5 %v703 to i64
  %v705 = call i64 @llvm.fshl.i64(i64 %v702, i64 %v702, i64 7)
  %v706 = mul i64 %v705, 6364136223846793005
  %v707 = xor i64 %v706, %v704
  %v708 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 6), align 1
  %v709 = sext i5 %v708 to i64
  %v710 = call i64 @llvm.fshl.i64(i64 %v707, i64 %v707, i64 7)
  %v711 = mul i64 %v710, 6364136223846793005
  %v712 = xor i64 %v711, %v709
  %v713 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 7), align 1
  %v714 = sext i5 %v713 to i64
  %v715 = call i64 @llvm.fshl.i64(i64 %v712, i64 %v712, i64 7)
  %v716 = mul i64 %v715, 6364136223846793005
  %v717 = xor i64 %v716, %v714
  %v718 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 8), align 1
  %v719 = sext i5 %v718 to i64
  %v720 = call i64 @llvm.fshl.i64(i64 %v717, i64 %v717, i64 7)
  %v721 = mul i64 %v720, 6364136223846793005
  %v722 = xor i64 %v721, %v719
  %v723 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 9), align 1
  %v724 = sext i5 %v723 to i64
  %v725 = call i64 @llvm.fshl.i64(i64 %v722, i64 %v722, i64 7)
  %v726 = mul i64 %v725, 6364136223846793005
  %v727 = xor i64 %v726, %v724
  %v728 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 10), align 1
  %v729 = sext i5 %v728 to i64
  %v730 = call i64 @llvm.fshl.i64(i64 %v727, i64 %v727, i64 7)
  %v731 = mul i64 %v730, 6364136223846793005
  %v732 = xor i64 %v731, %v729
  %v733 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 11), align 1
  %v734 = sext i5 %v733 to i64
  %v735 = call i64 @llvm.fshl.i64(i64 %v732, i64 %v732, i64 7)
  %v736 = mul i64 %v735, 6364136223846793005
  %v737 = xor i64 %v736, %v734
  %v738 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 12), align 1
  %v739 = sext i5 %v738 to i64
  %v740 = call i64 @llvm.fshl.i64(i64 %v737, i64 %v737, i64 7)
  %v741 = mul i64 %v740, 6364136223846793005
  %v742 = xor i64 %v741, %v739
  %v743 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 13), align 1
  %v744 = sext i5 %v743 to i64
  %v745 = call i64 @llvm.fshl.i64(i64 %v742, i64 %v742, i64 7)
  %v746 = mul i64 %v745, 6364136223846793005
  %v747 = xor i64 %v746, %v744
  %v748 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 14), align 1
  %v749 = sext i5 %v748 to i64
  %v750 = call i64 @llvm.fshl.i64(i64 %v747, i64 %v747, i64 7)
  %v751 = mul i64 %v750, 6364136223846793005
  %v752 = xor i64 %v751, %v749
  %v753 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 15), align 1
  %v754 = sext i5 %v753 to i64
  %v755 = call i64 @llvm.fshl.i64(i64 %v752, i64 %v752, i64 7)
  %v756 = mul i64 %v755, 6364136223846793005
  %v757 = xor i64 %v756, %v754
  %v758 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 16), align 1
  %v759 = sext i5 %v758 to i64
  %v760 = call i64 @llvm.fshl.i64(i64 %v757, i64 %v757, i64 7)
  %v761 = mul i64 %v760, 6364136223846793005
  %v762 = xor i64 %v761, %v759
  %v763 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 17), align 1
  %v764 = sext i5 %v763 to i64
  %v765 = call i64 @llvm.fshl.i64(i64 %v762, i64 %v762, i64 7)
  %v766 = mul i64 %v765, 6364136223846793005
  %v767 = xor i64 %v766, %v764
  %v768 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 18), align 1
  %v769 = sext i5 %v768 to i64
  %v770 = call i64 @llvm.fshl.i64(i64 %v767, i64 %v767, i64 7)
  %v771 = mul i64 %v770, 6364136223846793005
  %v772 = xor i64 %v771, %v769
  %v773 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 19), align 1
  %v774 = sext i5 %v773 to i64
  %v775 = call i64 @llvm.fshl.i64(i64 %v772, i64 %v772, i64 7)
  %v776 = mul i64 %v775, 6364136223846793005
  %v777 = xor i64 %v776, %v774
  %v778 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 20), align 1
  %v779 = sext i5 %v778 to i64
  %v780 = call i64 @llvm.fshl.i64(i64 %v777, i64 %v777, i64 7)
  %v781 = mul i64 %v780, 6364136223846793005
  %v782 = xor i64 %v781, %v779
  %v783 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 21), align 1
  %v784 = sext i5 %v783 to i64
  %v785 = call i64 @llvm.fshl.i64(i64 %v782, i64 %v782, i64 7)
  %v786 = mul i64 %v785, 6364136223846793005
  %v787 = xor i64 %v786, %v784
  %v788 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 22), align 1
  %v789 = sext i5 %v788 to i64
  %v790 = call i64 @llvm.fshl.i64(i64 %v787, i64 %v787, i64 7)
  %v791 = mul i64 %v790, 6364136223846793005
  %v792 = xor i64 %v791, %v789
  %v793 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 23), align 1
  %v794 = sext i5 %v793 to i64
  %v795 = call i64 @llvm.fshl.i64(i64 %v792, i64 %v792, i64 7)
  %v796 = mul i64 %v795, 6364136223846793005
  %v797 = xor i64 %v796, %v794
  %v798 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 24), align 1
  %v799 = sext i5 %v798 to i64
  %v800 = call i64 @llvm.fshl.i64(i64 %v797, i64 %v797, i64 7)
  %v801 = mul i64 %v800, 6364136223846793005
  %v802 = xor i64 %v801, %v799
  %v803 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 25), align 1
  %v804 = sext i5 %v803 to i64
  %v805 = call i64 @llvm.fshl.i64(i64 %v802, i64 %v802, i64 7)
  %v806 = mul i64 %v805, 6364136223846793005
  %v807 = xor i64 %v806, %v804
  %v808 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 26), align 1
  %v809 = sext i5 %v808 to i64
  %v810 = call i64 @llvm.fshl.i64(i64 %v807, i64 %v807, i64 7)
  %v811 = mul i64 %v810, 6364136223846793005
  %v812 = xor i64 %v811, %v809
  %v813 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 27), align 1
  %v814 = sext i5 %v813 to i64
  %v815 = call i64 @llvm.fshl.i64(i64 %v812, i64 %v812, i64 7)
  %v816 = mul i64 %v815, 6364136223846793005
  %v817 = xor i64 %v816, %v814
  %v818 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 28), align 1
  %v819 = sext i5 %v818 to i64
  %v820 = call i64 @llvm.fshl.i64(i64 %v817, i64 %v817, i64 7)
  %v821 = mul i64 %v820, 6364136223846793005
  %v822 = xor i64 %v821, %v819
  %v823 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 29), align 1
  %v824 = sext i5 %v823 to i64
  %v825 = call i64 @llvm.fshl.i64(i64 %v822, i64 %v822, i64 7)
  %v826 = mul i64 %v825, 6364136223846793005
  %v827 = xor i64 %v826, %v824
  %v828 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 30), align 1
  %v829 = sext i5 %v828 to i64
  %v830 = call i64 @llvm.fshl.i64(i64 %v827, i64 %v827, i64 7)
  %v831 = mul i64 %v830, 6364136223846793005
  %v832 = xor i64 %v831, %v829
  %v833 = load i5, ptr getelementptr inbounds ([32 x i5], ptr @g1, i64 0, i64 31), align 1
  %v834 = sext i5 %v833 to i64
  %v835 = call i64 @llvm.fshl.i64(i64 %v832, i64 %v832, i64 7)
  %v836 = mul i64 %v835, 6364136223846793005
  %v837 = xor i64 %v836, %v834
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v837)
  %v838 = load i64, ptr @g2, align 8
  %v839 = call i64 @llvm.fshl.i64(i64 %v837, i64 %v837, i64 7)
  %v840 = mul i64 %v839, 6364136223846793005
  %v841 = xor i64 %v840, %v838
  %v842 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 1), align 8
  %v843 = call i64 @llvm.fshl.i64(i64 %v841, i64 %v841, i64 7)
  %v844 = mul i64 %v843, 6364136223846793005
  %v845 = xor i64 %v844, %v842
  %v846 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 2), align 8
  %v847 = call i64 @llvm.fshl.i64(i64 %v845, i64 %v845, i64 7)
  %v848 = mul i64 %v847, 6364136223846793005
  %v849 = xor i64 %v848, %v846
  %v850 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 3), align 8
  %v851 = call i64 @llvm.fshl.i64(i64 %v849, i64 %v849, i64 7)
  %v852 = mul i64 %v851, 6364136223846793005
  %v853 = xor i64 %v852, %v850
  %v854 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 4), align 8
  %v855 = call i64 @llvm.fshl.i64(i64 %v853, i64 %v853, i64 7)
  %v856 = mul i64 %v855, 6364136223846793005
  %v857 = xor i64 %v856, %v854
  %v858 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 5), align 8
  %v859 = call i64 @llvm.fshl.i64(i64 %v857, i64 %v857, i64 7)
  %v860 = mul i64 %v859, 6364136223846793005
  %v861 = xor i64 %v860, %v858
  %v862 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 6), align 8
  %v863 = call i64 @llvm.fshl.i64(i64 %v861, i64 %v861, i64 7)
  %v864 = mul i64 %v863, 6364136223846793005
  %v865 = xor i64 %v864, %v862
  %v866 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 7), align 8
  %v867 = call i64 @llvm.fshl.i64(i64 %v865, i64 %v865, i64 7)
  %v868 = mul i64 %v867, 6364136223846793005
  %v869 = xor i64 %v868, %v866
  %v870 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 8), align 8
  %v871 = call i64 @llvm.fshl.i64(i64 %v869, i64 %v869, i64 7)
  %v872 = mul i64 %v871, 6364136223846793005
  %v873 = xor i64 %v872, %v870
  %v874 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 9), align 8
  %v875 = call i64 @llvm.fshl.i64(i64 %v873, i64 %v873, i64 7)
  %v876 = mul i64 %v875, 6364136223846793005
  %v877 = xor i64 %v876, %v874
  %v878 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 10), align 8
  %v879 = call i64 @llvm.fshl.i64(i64 %v877, i64 %v877, i64 7)
  %v880 = mul i64 %v879, 6364136223846793005
  %v881 = xor i64 %v880, %v878
  %v882 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 11), align 8
  %v883 = call i64 @llvm.fshl.i64(i64 %v881, i64 %v881, i64 7)
  %v884 = mul i64 %v883, 6364136223846793005
  %v885 = xor i64 %v884, %v882
  %v886 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 12), align 8
  %v887 = call i64 @llvm.fshl.i64(i64 %v885, i64 %v885, i64 7)
  %v888 = mul i64 %v887, 6364136223846793005
  %v889 = xor i64 %v888, %v886
  %v890 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 13), align 8
  %v891 = call i64 @llvm.fshl.i64(i64 %v889, i64 %v889, i64 7)
  %v892 = mul i64 %v891, 6364136223846793005
  %v893 = xor i64 %v892, %v890
  %v894 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 14), align 8
  %v895 = call i64 @llvm.fshl.i64(i64 %v893, i64 %v893, i64 7)
  %v896 = mul i64 %v895, 6364136223846793005
  %v897 = xor i64 %v896, %v894
  %v898 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 15), align 8
  %v899 = call i64 @llvm.fshl.i64(i64 %v897, i64 %v897, i64 7)
  %v900 = mul i64 %v899, 6364136223846793005
  %v901 = xor i64 %v900, %v898
  %v902 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 16), align 8
  %v903 = call i64 @llvm.fshl.i64(i64 %v901, i64 %v901, i64 7)
  %v904 = mul i64 %v903, 6364136223846793005
  %v905 = xor i64 %v904, %v902
  %v906 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 17), align 8
  %v907 = call i64 @llvm.fshl.i64(i64 %v905, i64 %v905, i64 7)
  %v908 = mul i64 %v907, 6364136223846793005
  %v909 = xor i64 %v908, %v906
  %v910 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 18), align 8
  %v911 = call i64 @llvm.fshl.i64(i64 %v909, i64 %v909, i64 7)
  %v912 = mul i64 %v911, 6364136223846793005
  %v913 = xor i64 %v912, %v910
  %v914 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 19), align 8
  %v915 = call i64 @llvm.fshl.i64(i64 %v913, i64 %v913, i64 7)
  %v916 = mul i64 %v915, 6364136223846793005
  %v917 = xor i64 %v916, %v914
  %v918 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 20), align 8
  %v919 = call i64 @llvm.fshl.i64(i64 %v917, i64 %v917, i64 7)
  %v920 = mul i64 %v919, 6364136223846793005
  %v921 = xor i64 %v920, %v918
  %v922 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 21), align 8
  %v923 = call i64 @llvm.fshl.i64(i64 %v921, i64 %v921, i64 7)
  %v924 = mul i64 %v923, 6364136223846793005
  %v925 = xor i64 %v924, %v922
  %v926 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 22), align 8
  %v927 = call i64 @llvm.fshl.i64(i64 %v925, i64 %v925, i64 7)
  %v928 = mul i64 %v927, 6364136223846793005
  %v929 = xor i64 %v928, %v926
  %v930 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 23), align 8
  %v931 = call i64 @llvm.fshl.i64(i64 %v929, i64 %v929, i64 7)
  %v932 = mul i64 %v931, 6364136223846793005
  %v933 = xor i64 %v932, %v930
  %v934 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 24), align 8
  %v935 = call i64 @llvm.fshl.i64(i64 %v933, i64 %v933, i64 7)
  %v936 = mul i64 %v935, 6364136223846793005
  %v937 = xor i64 %v936, %v934
  %v938 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 25), align 8
  %v939 = call i64 @llvm.fshl.i64(i64 %v937, i64 %v937, i64 7)
  %v940 = mul i64 %v939, 6364136223846793005
  %v941 = xor i64 %v940, %v938
  %v942 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 26), align 8
  %v943 = call i64 @llvm.fshl.i64(i64 %v941, i64 %v941, i64 7)
  %v944 = mul i64 %v943, 6364136223846793005
  %v945 = xor i64 %v944, %v942
  %v946 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 27), align 8
  %v947 = call i64 @llvm.fshl.i64(i64 %v945, i64 %v945, i64 7)
  %v948 = mul i64 %v947, 6364136223846793005
  %v949 = xor i64 %v948, %v946
  %v950 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 28), align 8
  %v951 = call i64 @llvm.fshl.i64(i64 %v949, i64 %v949, i64 7)
  %v952 = mul i64 %v951, 6364136223846793005
  %v953 = xor i64 %v952, %v950
  %v954 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 29), align 8
  %v955 = call i64 @llvm.fshl.i64(i64 %v953, i64 %v953, i64 7)
  %v956 = mul i64 %v955, 6364136223846793005
  %v957 = xor i64 %v956, %v954
  %v958 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 30), align 8
  %v959 = call i64 @llvm.fshl.i64(i64 %v957, i64 %v957, i64 7)
  %v960 = mul i64 %v959, 6364136223846793005
  %v961 = xor i64 %v960, %v958
  %v962 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 31), align 8
  %v963 = call i64 @llvm.fshl.i64(i64 %v961, i64 %v961, i64 7)
  %v964 = mul i64 %v963, 6364136223846793005
  %v965 = xor i64 %v964, %v962
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v965)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.ctpop.i1(i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bswap.i16(i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctpop.i16(i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.umax.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i17 @llvm.smax.i17(i17, i17) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i63 @llvm.ctlz.i63(i63, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smax.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.uadd.sat.i64(i64, i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i7 @llvm.abs.i7(i7, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.umin.i8(i8, i8) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i128, i1 } @llvm.umul.with.overflow.i128(i128, i128) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #2

; uselistorder directives
uselistorder ptr @printf, { 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.ctpop.i1, { 1, 0 }
uselistorder ptr @llvm.ctpop.i32, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.memcpy.p0.p0.i64, { 1, 0 }
uselistorder ptr @llvm.memset.p0.i64, { 2, 1, 0 }
uselistorder ptr @llvm.usub.with.overflow.i64, { 1, 0 }

attributes #0 = { alwaysinline }
attributes #1 = { noinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
