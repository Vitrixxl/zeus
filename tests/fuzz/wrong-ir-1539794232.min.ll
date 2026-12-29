; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-10/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-10/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [64 x i128] [i128 4171246562002304671, i128 9223372036854775807, i128 -5662347649502036286, i128 -1949180611088490123, i128 -1, i128 -1, i128 9223372036854775807, i128 9223372036854775807, i128 2048, i128 -1, i128 -1, i128 -1574172020745739796, i128 -897899690546048293, i128 4129019114582964018, i128 -9223372036854775808, i128 0, i128 -1, i128 -1, i128 9223372036854775807, i128 9223372036854775807, i128 -9223372036854775808, i128 -1, i128 2, i128 -1, i128 2251799813685248, i128 9223372036854775807, i128 9223372036854775807, i128 9223372036854775807, i128 2665221415192579522, i128 33554432, i128 2097152, i128 2, i128 -9223372036854775808, i128 128, i128 252065295069111315, i128 -9223372036854775808, i128 -1, i128 9223372036854775807, i128 2422026798354003862, i128 33554432, i128 8192, i128 -1, i128 -4607923998326693562, i128 -3380612947273498329, i128 -9223372036854775808, i128 -3694357134609206166, i128 2, i128 2, i128 -1, i128 3440981995109434981, i128 17179869184, i128 9223372036854775807, i128 -1439405129824030051, i128 -1, i128 67108864, i128 -9053884573125265455, i128 7709457641335820185, i128 4503599627370496, i128 938997893408418688, i128 -1, i128 3905702267065195812, i128 2, i128 0, i128 -1]
@g1 = global [4 x i64] [i64 -1, i64 -9223372036854775808, i64 -9223372036854775808, i64 9223372036854775807]
@g2 = global [64 x i32] [i32 8388608, i32 3, i32 2147483647, i32 3, i32 2147483647, i32 2, i32 65536, i32 2147483647, i32 -1971163359, i32 -1, i32 -2147483648, i32 1, i32 1, i32 65536, i32 1, i32 -2147483648, i32 1024, i32 1245876504, i32 2097152, i32 -684618351, i32 1480052652, i32 -212065016, i32 -2147483648, i32 2, i32 -2147483648, i32 2147483647, i32 -2147483648, i32 -686045714, i32 -626095383, i32 2147483647, i32 524288, i32 -162701103, i32 -2147483648, i32 1619343301, i32 3, i32 2147483647, i32 -1, i32 2, i32 2147483647, i32 -1, i32 -1, i32 -2147483648, i32 -1, i32 2147483647, i32 -1, i32 472856455, i32 -1, i32 722092669, i32 1, i32 -1, i32 0, i32 0, i32 0, i32 -2147483648, i32 512, i32 -1, i32 -1862576289, i32 67108864, i32 -1, i32 -1, i32 -1, i32 617835288, i32 2147483647, i32 1073741824]
@g3 = global [8 x i1] [i1 false, i1 false, i1 false, i1 true, i1 true, i1 false, i1 false, i1 false]
@g4 = global [64 x double] [double 1.000000e+06, double -1.500000e+00, double 1.000000e+00, double -7.250000e+00, double 5.000000e-01, double 5.000000e-01, double -0.000000e+00, double 1.000000e+00, double -1.500000e+00, double 5.000000e-01, double 1.000000e+00, double 1.000000e+00, double -1.500000e+00, double -1.500000e+00, double 1.024000e+03, double 0.000000e+00, double -1.500000e+00, double -0.000000e+00, double -0.000000e+00, double 1.000000e+06, double 3.000000e+00, double 1.000000e+06, double -7.250000e+00, double 3.000000e+00, double 0.000000e+00, double 3.000000e+00, double -1.500000e+00, double 3.000000e+00, double -0.000000e+00, double 1.000000e+06, double -0.000000e+00, double 3.000000e+00, double 0.000000e+00, double 0.000000e+00, double 1.000000e+06, double 1.000000e+06, double -1.500000e+00, double 1.000000e+06, double 1.000000e+06, double -7.250000e+00, double -1.500000e+00, double 3.000000e+00, double -1.500000e+00, double 1.000000e+00, double 1.000000e+06, double -0.000000e+00, double 1.024000e+03, double -7.250000e+00, double 1.000000e+00, double 0.000000e+00, double 1.000000e+00, double 5.000000e-01, double 1.000000e+00, double 1.000000e+00, double 3.000000e+00, double 1.000000e+06, double -7.250000e+00, double 5.000000e-01, double -1.500000e+00, double 0.000000e+00, double -7.250000e+00, double -7.250000e+00, double 1.000000e+06, double 5.000000e-01]
@g5 = global [32 x double] [double -0.000000e+00, double 5.000000e-01, double 5.000000e-01, double 1.000000e+06, double -0.000000e+00, double 1.000000e+06, double -0.000000e+00, double -7.250000e+00, double 5.000000e-01, double -1.500000e+00, double 5.000000e-01, double 1.000000e+06, double 1.000000e+06, double 1.000000e+06, double 3.000000e+00, double 1.000000e+06, double 1.000000e+00, double -7.250000e+00, double 1.000000e+00, double -0.000000e+00, double 1.024000e+03, double 1.000000e+06, double 5.000000e-01, double 3.000000e+00, double -7.250000e+00, double -0.000000e+00, double -7.250000e+00, double 1.000000e+06, double 1.000000e+00, double 1.024000e+03, double 1.000000e+00, double 0.000000e+00]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i64 @f0(i64 %p0, i64 %p1, i64 %p2, i32 %p3) {
entry:
  %v1 = trunc i64 %p0 to i1
  %v2 = icmp uge i1 %v1, %v1
  %v3 = select i1 %v2, i1 %v2, i1 %v1
  %v4 = and i64 %p1, 63
  %v5 = getelementptr inbounds i32, ptr @g2, i64 %v4
  store i32 %p3, ptr %v5, align 4
  %v6 = add i32 2147483647, %p3
  %v7 = fadd double -1.500000e+00, 1.000000e+00
  %v8 = mul i64 %p0, %p2
  %v11 = trunc i32 %v6 to i16
  %v12 = and i32 %p3, 7
  %v13 = or i32 %v12, 1
  %v14 = mul i32 %v13, 3
  br label %b9

b9:                                               ; preds = %b9, %entry
  %i15 = phi i32 [ 0, %entry ], [ %v28, %b9 ]
  %c16 = phi double [ %v7, %entry ], [ %v27, %b9 ]
  %c17 = phi i16 [ %v11, %entry ], [ %v11, %b9 ]
  %c18 = phi double [ %v7, %entry ], [ %v23, %b9 ]
  %v19 = and i64 %p1, 63
  %v20 = getelementptr inbounds i32, ptr @g2, i64 %v19
  store i32 %v6, ptr %v20, align 4
  %v21 = and i64 -9223372036854775808, 63
  %v22 = getelementptr inbounds double, ptr @g4, i64 %v21
  store double %c18, ptr %v22, align 8
  %v23 = fdiv double %v7, %v7
  %v24 = and i64 %p1, 63
  %v25 = getelementptr inbounds double, ptr @g4, i64 %v24
  store double %v23, ptr %v25, align 8
  %v26 = call i1 @llvm.umin.i1(i1 %v3, i1 %v2)
  %v27 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 20), align 8
  %v28 = add i32 %i15, 3
  %v29 = icmp ne i32 %v28, %v14
  br i1 %v29, label %b9, label %b10

b10:                                              ; preds = %b9
  %v30 = phi i1 [ %v2, %b9 ]
  %v31 = mul i32 %v6, %p3
  br i1 %v2, label %b32, label %b33

b32:                                              ; preds = %b10
  %v35 = and i64 %p1, 63
  %v36 = getelementptr inbounds i128, ptr @g0, i64 %v35
  %v37 = zext i64 %v8 to i128
  store i128 %v37, ptr %v36, align 16
  br label %b34

b33:                                              ; preds = %b10
  %v38 = and i64 -9223372036854775808, 3
  %v39 = getelementptr inbounds i64, ptr @g1, i64 %v38
  %v40 = load i64, ptr %v39, align 8
  %v41 = sext i1 %v3 to i16
  %v42 = uitofp i16 %v41 to float
  %v43 = call i64 @llvm.fptosi.sat.i64.f32(float %v42)
  br label %b34

b34:                                              ; preds = %b33, %b32
  %v44 = phi i128 [ %v37, %b32 ], [ 6972833649263531594, %b33 ]
  %v45 = phi i128 [ %v37, %b32 ], [ 2816518579502734840, %b33 ]
  %v46 = icmp eq i1 %v3, %v3
  %v47 = sub i64 2471669972069651868, %p0
  %v48 = fneg double 1.024000e+03
  %v49 = call double @llvm.fabs.f64(double %v48)
  %v50 = call double @llvm.sqrt.f64(double %v49)
  store double %v7, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 23), align 8
  %v51 = trunc i64 %p0 to i16
  %v52 = sitofp i16 %v51 to float
  %v53 = fsub float %v52, %v52
  %v54 = fcmp ueq float %v53, %v52
  %v55 = and i128 %v45, 127
  %v56 = lshr i128 %v45, %v55
  br i1 %v30, label %b57, label %b58

b57:                                              ; preds = %b34
  %v60 = xor i1 %v30, %v3
  br label %b59

b58:                                              ; preds = %b34
  %v61 = fmul double -7.250000e+00, %v48
  br label %b62

b62:                                              ; preds = %b62, %b58
  %i64 = phi i32 [ 0, %b58 ], [ %v74, %b62 ]
  %c65 = phi i1 [ %v3, %b58 ], [ %v54, %b62 ]
  %c66 = phi i64 [ -9223372036854775808, %b58 ], [ %v72, %b62 ]
  %c67 = phi i64 [ -1, %b58 ], [ %c68, %b62 ]
  %c68 = phi i64 [ %v47, %b58 ], [ %p2, %b62 ]
  %v69 = fdiv float %v52, %v53
  %v70 = call float @llvm.rint.f32(float %v53)
  %v71 = fmul double %v48, %v7
  %v72 = add i64 %v47, %v47
  %v73 = call i64 @llvm.bitreverse.i64(i64 %c67)
  %v74 = add i32 %i64, 3
  %v75 = icmp ne i32 %v74, 45
  br i1 %v75, label %b62, label %b63

b63:                                              ; preds = %b62
  %v76 = phi float [ %v69, %b62 ]
  %v77 = phi i64 [ %c68, %b62 ]
  %v78 = and i32 %v31, 3
  %v79 = call i16 @llvm.fptoui.sat.i16.f32(float 3.000000e+00)
  br label %b59

b59:                                              ; preds = %b63, %b57
  %v80 = phi i1 [ %v60, %b57 ], [ %v30, %b63 ]
  %v81 = phi i1 [ %v54, %b57 ], [ %v46, %b63 ]
  %v82 = phi i1 [ %v54, %b57 ], [ %v30, %b63 ]
  %v83 = icmp sge i16 %v51, %v51
  %v84 = fadd double %v50, %v7
  %v85 = and i64 %p1, %p1
  %v86 = fcmp ugt double %v84, %v7
  %v87 = select i1 %v86, double %v7, double %v48
  %v88 = fneg double %v87
  %v89 = call i1 @llvm.fshl.i1(i1 %v80, i1 %v80, i1 %v82)
  br i1 %v30, label %b90, label %b92

b90:                                              ; preds = %b59
  %v93 = call double @llvm.trunc.f64(double %v88)
  %v94 = fadd double %v87, %v88
  %v95 = fdiv double %v88, %v87
  br label %b92

b92:                                              ; preds = %b90, %b59
  %v96 = phi double [ %v88, %b59 ], [ %v93, %b90 ]
  %v97 = add i32 %v31, 262144
  %v98 = and i64 %v47, 63
  %v99 = getelementptr inbounds i32, ptr @g2, i64 %v98
  store i32 %v31, ptr %v99, align 4
  %v100 = fadd double %v50, %v96
  %v101 = xor i32 %p3, %v97
  %v102 = trunc i64 %v47 to i32
  %v103 = and i8 -128, 15
  switch i8 %v103, label %b105 [
    i8 12, label %b106
    i8 13, label %b107
    i8 3, label %b108
    i8 10, label %b106
    i8 1, label %b107
    i8 7, label %b108
    i8 9, label %b106
  ]

b106:                                             ; preds = %b92, %b92, %b92
  %v109 = fmul double %v88, %v96
  %v110 = xor i64 %v47, %v47
  %v111 = and i64 %v110, 31
  %v112 = getelementptr inbounds double, ptr @g5, i64 %v111
  store double %v88, ptr %v112, align 8
  br label %b104

b107:                                             ; preds = %b92, %b92
  %v113 = fneg double %v96
  br label %b104

b108:                                             ; preds = %b92, %b92
  %v114 = trunc i64 %v8 to i16
  %v115 = sitofp i16 %v114 to float
  br label %b104

b105:                                             ; preds = %b92
  %v116 = and i64 %v85, 7
  %v117 = getelementptr inbounds i1, ptr @g3, i64 %v116
  store i1 %v83, ptr %v117, align 1
  br label %b104

b104:                                             ; preds = %b105, %b108, %b107, %b106
  %v118 = phi double [ %v96, %b106 ], [ %v96, %b107 ], [ %v88, %b108 ], [ %v88, %b105 ]
  %v119 = sub i32 %v31, %v101
  %v120 = and i64 %v8, 63
  %v121 = ashr i64 %p1, %v120
  %v122 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 63), align 16
  %v123 = add i64 %v47, %p0
  %v124 = add i32 %v102, %v101
  %v125 = lshr i16 %v51, 2
  %v126 = lshr i16 %v51, 2
  %v127 = add nuw nsw i16 %v125, %v126
  %v128 = sub nsw i16 %v125, %v126
  %v129 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 60), align 8
  %v130 = and i64 %v123, 3
  %v131 = getelementptr inbounds i64, ptr @g1, i64 %v130
  %v132 = load i64, ptr %v131, align 8
  call void @llvm.memcpy.p0.p0.i64(ptr @g0, ptr @g2, i64 191, i1 false)
  %v133 = add i64 %v123, %v123
  br i1 %v81, label %b134, label %b136

b134:                                             ; preds = %b104
  %v137 = fcmp one float 3.000000e+00, 1.000000e+00
  %v138 = select i1 %v137, float %v53, float %v53
  %v139 = and i64 %v123, 3
  %v140 = getelementptr inbounds i64, ptr @g1, i64 %v139
  store i64 %v123, ptr %v140, align 8
  br label %b136

b136:                                             ; preds = %b134, %b104
  %v141 = phi float [ %v53, %b104 ], [ -7.250000e+00, %b134 ]
  %v142 = call double @llvm.fabs.f64(double %v129)
  %v143 = mul i64 %v132, -1
  %v144 = fcmp ugt double %v142, %v48
  %v145 = select i1 %v144, double %v118, double %v118
  ret i64 -7605396180351673031
}

; Function Attrs: noinline
define i64 @f1(float %p0, i128 %p1, i16 %p2, double %p3, double %p4, double %p5, double %p6) #0 {
entry:
  %v146 = and i64 9223372036854775807, 63
  %v147 = getelementptr inbounds i32, ptr @g2, i64 %v146
  %v148 = load i32, ptr %v147, align 4
  %v149 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 4), align 4
  %v150 = trunc i128 %p1 to i64
  %v151 = and i64 %v150, 15
  switch i64 %v151, label %b153 [
    i64 15, label %b154
    i64 2, label %b154
    i64 14, label %b154
    i64 9, label %b154
    i64 10, label %b154
    i64 5, label %b154
  ]

b154:                                             ; preds = %entry, %entry, %entry, %entry, %entry, %entry
  %v155 = call float @llvm.rint.f32(float %p0)
  %v156 = call i64 @f0(i64 %v150, i64 %v150, i64 %v150, i32 %v149)
  br label %b152

b153:                                             ; preds = %entry
  %v157 = trunc i64 %v150 to i1
  br i1 %v157, label %b158, label %b159

b158:                                             ; preds = %b153
  %v161 = trunc i64 %v150 to i8
  %v162 = icmp sle i8 %v161, %v161
  %v163 = select i1 %v162, i8 %v161, i8 %v161
  %v164 = call i8 @llvm.fptoui.sat.i8.f64(double %p6)
  %v165 = and i8 %v164, 15
  switch i8 %v165, label %b167 [
    i8 5, label %b168
    i8 10, label %b168
    i8 8, label %b168
    i8 15, label %b168
    i8 6, label %b168
  ]

b168:                                             ; preds = %b158, %b158, %b158, %b158, %b158
  %v169 = urem i16 -32768, 10000
  br label %b166

b167:                                             ; preds = %b158
  %v170 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 7), align 4
  br label %b166

b166:                                             ; preds = %b167, %b168
  %v171 = phi i16 [ %p2, %b168 ], [ %p2, %b167 ]
  %v172 = phi i16 [ 32767, %b168 ], [ %p2, %b167 ]
  %v173 = call float @llvm.fabs.f32(float %p0)
  br label %b160

b159:                                             ; preds = %b153
  %v174 = and i64 %v150, 63
  %v175 = getelementptr inbounds i128, ptr @g0, i64 %v174
  %v176 = load i128, ptr %v175, align 16
  %v177 = call i32 @llvm.fshl.i32(i32 %v149, i32 %v149, i32 %v148)
  br label %b160

b160:                                             ; preds = %b159, %b166
  %v178 = phi i16 [ %p2, %b166 ], [ %p2, %b159 ]
  %v179 = phi i1 [ %v162, %b166 ], [ false, %b159 ]
  br label %b152

b152:                                             ; preds = %b160, %b154
  %v180 = phi i64 [ %v150, %b154 ], [ 9223372036854775807, %b160 ]
  %v181 = trunc i64 %v180 to i1
  %v182 = and i1 %v181, false
  %v183 = lshr i1 %v181, %v182
  %v184 = and i64 %v150, 3
  %v185 = getelementptr inbounds i64, ptr @g1, i64 %v184
  %v186 = load i64, ptr %v185, align 8
  br i1 %v181, label %b187, label %b189

b187:                                             ; preds = %b152
  %v190 = fsub double 1.024000e+03, %p5
  br label %b189

b189:                                             ; preds = %b187, %b152
  %v191 = phi double [ %p5, %b152 ], [ %p6, %b187 ]
  %v192 = phi double [ %p6, %b152 ], [ %p6, %b187 ]
  %v193 = phi double [ %p6, %b152 ], [ 5.000000e-01, %b187 ]
  %v194 = and i64 %v186, 63
  %v195 = getelementptr inbounds double, ptr @g4, i64 %v194
  %v196 = load double, ptr %v195, align 8
  %v197 = fmul double %v191, %v193
  %v198 = and i64 %v180, 63
  %v199 = getelementptr inbounds double, ptr @g4, i64 %v198
  store double %v193, ptr %v199, align 8
  %v200 = zext i1 %v183 to i8
  %v201 = and i8 %v200, 15
  switch i8 %v201, label %b203 [
    i8 4, label %b204
    i8 3, label %b204
    i8 5, label %b204
    i8 12, label %b204
  ]

b204:                                             ; preds = %b189, %b189, %b189, %b189
  switch i32 %v148, label %b206 [
    i32 5, label %b207
    i32 2, label %b208
    i32 0, label %b207
    i32 10, label %b208
    i32 15, label %b207
  ]

b207:                                             ; preds = %b204, %b204, %b204
  %v209 = lshr i16 %p2, 2
  %v210 = lshr i16 %p2, 2
  %v211 = add nsw i16 %v209, %v210
  %v212 = sub nsw i16 %v209, %v210
  %v213 = fadd double %v192, %p6
  br label %b205

b208:                                             ; preds = %b204, %b204
  %v214 = fdiv double %p4, %v193
  %v215 = call double @llvm.rint.f64(double %v196)
  br i1 %v183, label %b216, label %b218

b216:                                             ; preds = %b208
  %v219 = mul i128 %p1, %p1
  %v220 = fmul double %v196, %p5
  br label %b218

b218:                                             ; preds = %b216, %b208
  %v221 = phi i128 [ %p1, %b208 ], [ %v219, %b216 ]
  %v222 = phi i128 [ %p1, %b208 ], [ %p1, %b216 ]
  %v223 = phi double [ 5.000000e-01, %b208 ], [ %v215, %b216 ]
  br label %b205

b206:                                             ; preds = %b204
  %v224 = and i64 %v186, 3
  %v225 = getelementptr inbounds i64, ptr @g1, i64 %v224
  %v226 = load i64, ptr %v225, align 8
  br label %b205

b205:                                             ; preds = %b206, %b218, %b207
  %v227 = phi i16 [ %v212, %b207 ], [ %p2, %b218 ], [ -32768, %b206 ]
  br label %b202

b203:                                             ; preds = %b189
  %v228 = fcmp ugt double %p6, %v196
  %v229 = icmp sgt i64 %v180, %v180
  %v230 = select i1 %v229, float %p0, float %p0
  %v231 = and i64 %v180, -9223372036854775808
  br label %b202

b202:                                             ; preds = %b203, %b205
  %v232 = phi i16 [ %p2, %b205 ], [ %p2, %b203 ]
  %v233 = phi i16 [ %p2, %b205 ], [ %p2, %b203 ]
  %v234 = call double @llvm.rint.f64(double 5.000000e-01)
  %v235 = and i64 %v186, 3
  %v236 = getelementptr inbounds i64, ptr @g1, i64 %v235
  %v237 = load i64, ptr %v236, align 8
  %v238 = mul i64 %v186, %v186
  %v239 = fdiv double %p4, %v197
  %v240 = or i8 %v200, %v200
  br i1 true, label %b241, label %b243

b241:                                             ; preds = %b202
  %v244 = fmul double %v197, %v234
  br i1 %v183, label %b245, label %b246

b245:                                             ; preds = %b241
  %v248 = add i32 1, 512
  %v249 = and i16 %v232, 15
  switch i16 %v249, label %b251 [
    i16 5, label %b252
    i16 12, label %b253
    i16 10, label %b254
    i16 4, label %b252
    i16 7, label %b253
    i16 8, label %b254
  ]

b252:                                             ; preds = %b245, %b245
  store double %v234, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 13), align 8
  %v255 = and i64 %v237, 3
  %v256 = getelementptr inbounds i64, ptr @g1, i64 %v255
  store i64 %v180, ptr %v256, align 8
  %v257 = call float @llvm.ceil.f32(float %p0)
  br label %b250

b253:                                             ; preds = %b245, %b245
  %v258 = call i8 @llvm.umin.i8(i8 %v200, i8 %v200)
  br label %b250

b254:                                             ; preds = %b245, %b245
  br label %b250

b251:                                             ; preds = %b245
  %v259 = call i64 @llvm.bswap.i64(i64 %v180)
  %v260 = and i64 %v237, 63
  %v261 = getelementptr inbounds double, ptr @g4, i64 %v260
  store double %p3, ptr %v261, align 8
  br label %b250

b250:                                             ; preds = %b251, %b254, %b253, %b252
  %v262 = phi float [ %p0, %b252 ], [ %p0, %b253 ], [ %p0, %b254 ], [ %p0, %b251 ]
  %v263 = phi float [ %v257, %b252 ], [ %p0, %b253 ], [ %p0, %b254 ], [ %p0, %b251 ]
  %v264 = fcmp oeq double %v197, %p5
  %v265 = fsub double 1.000000e+00, %v197
  br label %b247

b246:                                             ; preds = %b241
  br i1 false, label %b266, label %b267

b266:                                             ; preds = %b246
  %v269 = and i64 -1, 31
  %v270 = getelementptr inbounds double, ptr @g5, i64 %v269
  store double %v234, ptr %v270, align 8
  br label %b268

b267:                                             ; preds = %b246
  %v271 = and i64 %v180, 3
  %v272 = getelementptr inbounds i64, ptr @g1, i64 %v271
  store i64 %v180, ptr %v272, align 8
  %v273 = icmp sgt i32 2, %v148
  br i1 %v181, label %b274, label %b276

b274:                                             ; preds = %b267
  %v277 = and i64 %v150, 3
  %v278 = getelementptr inbounds i64, ptr @g1, i64 %v277
  store i64 %v186, ptr %v278, align 8
  br label %b276

b276:                                             ; preds = %b274, %b267
  %v279 = phi i32 [ %v148, %b267 ], [ %v149, %b274 ]
  %v280 = phi i32 [ %v149, %b267 ], [ %v148, %b274 ]
  %v281 = phi i32 [ %v149, %b267 ], [ %v149, %b274 ]
  %v282 = fsub float %p0, %p0
  br label %b268

b268:                                             ; preds = %b276, %b266
  %v283 = phi float [ -1.500000e+00, %b266 ], [ 3.000000e+00, %b276 ]
  %v284 = phi i32 [ -1644183249, %b266 ], [ %v280, %b276 ]
  %v285 = phi i32 [ %v148, %b266 ], [ %v280, %b276 ]
  %v286 = and i64 %v180, 3
  %v287 = getelementptr inbounds i64, ptr @g1, i64 %v286
  store i64 %v186, ptr %v287, align 8
  br label %b247

b247:                                             ; preds = %b268, %b250
  %v288 = phi float [ %v263, %b250 ], [ %v283, %b268 ]
  br label %b243

b243:                                             ; preds = %b247, %b202
  %v289 = phi double [ %v197, %b202 ], [ %v234, %b247 ]
  ret i64 9223372036854775807
}

define double @f2(double %p0) {
entry:
  %v290 = add i32 -2147483648, -2147483648
  %v291 = zext i32 %v290 to i64
  %v292 = mul i64 %v291, %v291
  %v293 = fneg double %p0
  %v294 = trunc i64 %v292 to i16
  %v295 = sitofp i16 %v294 to float
  %v296 = fcmp uno float %v295, %v295
  %v297 = select i1 %v296, float %v295, float 5.000000e-01
  %v298 = icmp ule i64 %v291, %v291
  %v299 = lshr i128 3061421926214304002, 1
  %v300 = sdiv i128 %v299, 2
  %v301 = trunc i128 %v300 to i8
  %v302 = call { i8, i1 } @llvm.smul.with.overflow.i8(i8 2, i8 %v301)
  %v303 = extractvalue { i8, i1 } %v302, 0
  %v304 = extractvalue { i8, i1 } %v302, 1
  %v305 = or i64 %v292, %v291
  %v306 = icmp slt i64 %v305, %v291
  %v307 = select i1 %v306, double %p0, double %v293
  %v308 = fadd double %v307, %p0
  %v309 = call double @llvm.fma.f64(double %v308, double %v293, double %p0)
  %v310 = call i16 @llvm.fptoui.sat.i16.f32(float %v297)
  br i1 %v304, label %b311, label %b313

b311:                                             ; preds = %entry
  %v314 = and i64 %v292, 63
  %v315 = getelementptr inbounds i128, ptr @g0, i64 %v314
  %v316 = load i128, ptr %v315, align 16
  %v317 = and i64 %v291, 63
  %v318 = getelementptr inbounds double, ptr @g4, i64 %v317
  %v319 = load double, ptr %v318, align 8
  %v320 = add i128 %v316, %v316
  br label %b313

b313:                                             ; preds = %b311, %entry
  %v321 = phi double [ %v309, %entry ], [ %v308, %b311 ]
  %v322 = phi double [ %v309, %entry ], [ -7.250000e+00, %b311 ]
  %v323 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %v290, i32 %v290)
  %v324 = extractvalue { i32, i1 } %v323, 0
  %v325 = extractvalue { i32, i1 } %v323, 1
  %v326 = call i8 @llvm.fptoui.sat.i8.f32(float %v295)
  %v327 = and i64 %v291, 63
  %v328 = ashr i64 %v305, %v327
  %v329 = call i8 @llvm.ctpop.i8(i8 %v303)
  %v330 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 6), align 8
  %v331 = add i32 %v324, %v324
  %v332 = and i64 -9223372036854775808, 31
  %v333 = getelementptr inbounds double, ptr @g5, i64 %v332
  %v334 = load double, ptr %v333, align 8
  %v335 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 44), align 4
  %v336 = call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %v335, i32 %v335)
  %v337 = extractvalue { i32, i1 } %v336, 0
  %v338 = extractvalue { i32, i1 } %v336, 1
  %v339 = trunc i64 9223372036854775807 to i16
  %v340 = sitofp i16 %v339 to double
  %v341 = and i32 %v335, 31
  %v342 = shl i32 %v324, %v341
  %v343 = lshr i8 %v329, 1
  %v344 = srem i8 %v343, 20
  %v345 = lshr i32 %v337, 2
  %v346 = lshr i32 %v335, 2
  %v347 = add nsw i32 %v345, %v346
  %v348 = sub nsw i32 %v345, %v346
  %v349 = call i64 @f0(i64 %v291, i64 -1, i64 %v328, i32 %v342)
  %v350 = and i8 %v301, 7
  %v351 = lshr i8 -128, %v350
  %v352 = call i32 @llvm.bswap.i32(i32 %v331)
  %v353 = fneg float -7.250000e+00
  %v354 = call i64 @f1(float %v297, i128 %v300, i16 %v294, double %v322, double %v340, double 1.024000e+03, double %v330)
  %v355 = fcmp one float 0.000000e+00, -1.500000e+00
  %v356 = add i64 %v349, %v354
  br i1 %v325, label %b357, label %b359

b357:                                             ; preds = %b313
  %v360 = call i64 @f1(float %v295, i128 %v300, i16 %v294, double %v330, double %v322, double %v340, double %v322)
  %v361 = and i64 %v349, 63
  %v362 = getelementptr inbounds i128, ptr @g0, i64 %v361
  store i128 %v300, ptr %v362, align 16
  %v363 = add i8 %v351, %v301
  %v364 = fadd double 1.024000e+03, 1.024000e+03
  %v365 = xor i128 %v300, %v300
  br label %b359

b359:                                             ; preds = %b357, %b313
  %v366 = phi i128 [ %v300, %b313 ], [ %v300, %b357 ]
  %v367 = and i64 %v305, 3
  %v368 = getelementptr inbounds i64, ptr @g1, i64 %v367
  store i64 %v354, ptr %v368, align 8
  %v369 = call i32 @llvm.cttz.i32(i32 %v348, i1 false)
  ret double %v330
}

; Function Attrs: alwaysinline
define i1 @f3(double %p0, i32 %p1, i64 %p2, i32 %p3) #1 {
entry:
  %v370 = and i64 %p2, 63
  %v371 = getelementptr inbounds i32, ptr @g2, i64 %v370
  %v372 = load i32, ptr %v371, align 4
  br i1 true, label %b373, label %b375

b373:                                             ; preds = %entry
  %v376 = and i64 %p2, %p2
  %v377 = and i64 %p2, 31
  %v378 = getelementptr inbounds double, ptr @g5, i64 %v377
  store double 1.024000e+03, ptr %v378, align 8
  br label %b375

b375:                                             ; preds = %b373, %entry
  %v379 = phi i64 [ -9177466113496886905, %entry ], [ %v376, %b373 ]
  %v380 = phi i64 [ %p2, %entry ], [ %p2, %b373 ]
  %v381 = and i64 %v379, 63
  %v382 = getelementptr inbounds i32, ptr @g2, i64 %v381
  %v383 = load i32, ptr %v382, align 4
  %v384 = call i8 @llvm.abs.i8(i8 127, i1 false)
  %v385 = trunc i32 %v383 to i16
  %v386 = sitofp i16 %v385 to float
  %v387 = fneg float 3.000000e+00
  %v388 = fmul double 0.000000e+00, 1.000000e+00
  %v389 = and i64 %v380, 63
  %v390 = getelementptr inbounds double, ptr @g4, i64 %v389
  store double %v388, ptr %v390, align 8
  %v391 = fpext float %v386 to double
  %v392 = fmul float %v387, %v387
  %v393 = sext i64 %v379 to i128
  %v394 = call i64 @f1(float %v387, i128 %v393, i16 %v385, double %v391, double %v391, double %v388, double %v391)
  %v395 = and i64 %p2, 3
  %v396 = getelementptr inbounds i64, ptr @g1, i64 %v395
  %v397 = load i64, ptr %v396, align 8
  %v398 = and i64 %v379, 63
  %v399 = getelementptr inbounds i32, ptr @g2, i64 %v398
  %v400 = load i32, ptr %v399, align 4
  %v401 = mul i32 %v372, -2147483648
  %v402 = call i32 @llvm.umax.i32(i32 %p1, i32 %v400)
  %v403 = and i64 %v397, 7
  %v404 = getelementptr inbounds i1, ptr @g3, i64 %v403
  %v405 = trunc i64 %v397 to i1
  store i1 %v405, ptr %v404, align 1
  %v406 = and i64 1, 3
  %v407 = getelementptr inbounds i64, ptr @g1, i64 %v406
  store i64 %v379, ptr %v407, align 8
  %v408 = call i16 @llvm.fptosi.sat.i16.f64(double %v388)
  %v409 = mul i32 %v400, %v400
  %v410 = and i64 %v380, 31
  %v411 = getelementptr inbounds double, ptr @g5, i64 %v410
  %v412 = load double, ptr %v411, align 8
  %v415 = and i64 %v379, 7
  %v416 = or i64 %v415, 1
  %v417 = mul i64 %v416, 3
  br label %b413

b413:                                             ; preds = %b426, %b375
  %i418 = phi i64 [ 0, %b375 ], [ %v434, %b426 ]
  %c419 = phi float [ %v392, %b375 ], [ %v386, %b426 ]
  %c420 = phi double [ %p0, %b375 ], [ %v412, %b426 ]
  %v421 = call i64 @f0(i64 %v380, i64 -1, i64 -1, i32 %v409)
  %v422 = add i64 -9223372036854775808, %i418
  %v423 = and i64 %v397, 63
  %v424 = getelementptr inbounds i32, ptr @g2, i64 %v423
  %v425 = load i32, ptr %v424, align 4
  br i1 %v405, label %b414, label %b426

b426:                                             ; preds = %b413
  %v427 = and i64 %v421, 31
  %v428 = getelementptr inbounds double, ptr @g5, i64 %v427
  %v429 = load double, ptr %v428, align 8
  %v430 = and i64 %p2, 3
  %v431 = getelementptr inbounds i64, ptr @g1, i64 %v430
  %v432 = load i64, ptr %v431, align 8
  %v433 = call i64 @f1(float %v392, i128 %v393, i16 %v385, double %v391, double %v429, double %c420, double %v412)
  %v434 = add i64 %i418, 3
  %v435 = icmp ne i64 %v434, %v417
  br i1 %v435, label %b413, label %b414

b414:                                             ; preds = %b426, %b413
  %v436 = phi double [ %v391, %b413 ], [ %v429, %b426 ]
  %v437 = phi i32 [ %v425, %b413 ], [ %v409, %b426 ]
  %v438 = sub i64 %v380, %v379
  %v439 = and i64 %v380, 63
  %v440 = getelementptr inbounds i128, ptr @g0, i64 %v439
  %v441 = load i128, ptr %v440, align 16
  %v442 = add i8 %v384, %v384
  %v443 = fcmp uno float %v392, %v386
  %v444 = fmul float %v392, %v386
  %v445 = call i64 @f0(i64 %v380, i64 %v380, i64 %p2, i32 %v402)
  %v446 = fadd float %v386, %v386
  %v447 = and i64 1, 63
  %v448 = getelementptr inbounds i32, ptr @g2, i64 %v447
  %v449 = load i32, ptr %v448, align 4
  %v450 = and i64 %v445, 63
  %v451 = getelementptr inbounds i32, ptr @g2, i64 %v450
  %v452 = load i32, ptr %v451, align 4
  %v453 = mul i32 33554432, %v452
  %v454 = fneg double %p0
  ret i1 %v405
}

define i128 @f4(i1 %p0, i32 %p1, i64 %p2, i64 %p3, i16 %p4, float %p5) {
entry:
  %v455 = trunc i32 %p1 to i8
  %v456 = and i8 %v455, 7
  %v457 = ashr i8 %v455, %v456
  %v458 = and i64 %p3, 63
  %v459 = getelementptr inbounds double, ptr @g4, i64 %v458
  %v460 = load double, ptr %v459, align 8
  %v461 = call i64 @llvm.ssub.sat.i64(i64 %p2, i64 %p3)
  %v462 = fmul double %v460, %v460
  %v463 = and i64 %p2, 63
  %v464 = ashr i64 %p2, %v463
  %v465 = fsub double %v462, %v460
  %v466 = and i64 %v461, 63
  %v467 = getelementptr inbounds double, ptr @g4, i64 %v466
  store double %v462, ptr %v467, align 8
  br i1 %p0, label %b468, label %b469

b468:                                             ; preds = %entry
  store i1 %p0, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 4), align 1
  store i1 %p0, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 7), align 1
  %v471 = fcmp une double %v465, %v465
  br label %b470

b469:                                             ; preds = %entry
  %v472 = and i64 %v461, 7
  %v473 = getelementptr inbounds i1, ptr @g3, i64 %v472
  store i1 %p0, ptr %v473, align 1
  br i1 %p0, label %b474, label %b475

b474:                                             ; preds = %b469
  %v477 = and i64 %p3, 63
  %v478 = getelementptr inbounds double, ptr @g4, i64 %v477
  %v479 = load double, ptr %v478, align 8
  %v480 = mul i64 %v461, %v464
  br label %b476

b475:                                             ; preds = %b469
  %v481 = and i64 %p3, 63
  %v482 = getelementptr inbounds i128, ptr @g0, i64 %v481
  %v483 = sext i8 %v455 to i128
  store i128 %v483, ptr %v482, align 16
  br label %b476

b476:                                             ; preds = %b475, %b474
  %v484 = phi double [ %v462, %b474 ], [ %v462, %b475 ]
  %v485 = phi i64 [ %v480, %b474 ], [ %p3, %b475 ]
  %v486 = phi i64 [ %v461, %b474 ], [ %v461, %b475 ]
  br label %b470

b470:                                             ; preds = %b476, %b468
  %v487 = phi i1 [ %v471, %b468 ], [ false, %b476 ]
  br i1 %p0, label %b488, label %b489

b488:                                             ; preds = %b470
  %v491 = trunc i32 %p1 to i16
  %v492 = uitofp i16 %v491 to double
  br i1 %p0, label %b493, label %b494

b493:                                             ; preds = %b488
  %v496 = fcmp ole double 0.000000e+00, %v492
  %v497 = fdiv double %v460, %v492
  switch i16 %p4, label %b499 [
    i16 9, label %b500
    i16 6, label %b501
    i16 15, label %b502
    i16 11, label %b503
    i16 0, label %b500
    i16 12, label %b501
    i16 7, label %b502
  ]

b500:                                             ; preds = %b493, %b493
  %v504 = and i64 %v461, 63
  %v505 = getelementptr inbounds double, ptr @g4, i64 %v504
  %v506 = load double, ptr %v505, align 8
  br label %b498

b501:                                             ; preds = %b493, %b493
  %v507 = fadd float %p5, %p5
  %v508 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %p1, i32 -1)
  %v509 = extractvalue { i32, i1 } %v508, 0
  %v510 = extractvalue { i32, i1 } %v508, 1
  br label %b498

b502:                                             ; preds = %b493, %b493
  %v511 = fadd float %p5, %p5
  br label %b498

b503:                                             ; preds = %b493
  %v512 = mul i8 %v457, %v455
  %v513 = mul i32 %p1, %p1
  %v514 = and i64 %v461, 63
  %v515 = getelementptr inbounds i32, ptr @g2, i64 %v514
  %v516 = load i32, ptr %v515, align 4
  br label %b498

b499:                                             ; preds = %b493
  %v517 = fptrunc double %v465 to float
  br label %b498

b498:                                             ; preds = %b499, %b503, %b502, %b501, %b500
  %v518 = phi double [ %v497, %b500 ], [ %v465, %b501 ], [ %v465, %b502 ], [ %v465, %b503 ], [ %v497, %b499 ]
  br label %b495

b494:                                             ; preds = %b488
  %v519 = fsub float %p5, %p5
  %v520 = fadd float %v519, %p5
  %v521 = icmp slt i64 %p3, %p2
  %v522 = select i1 %v521, i32 %p1, i32 %p1
  br label %b495

b495:                                             ; preds = %b494, %b498
  %v523 = phi double [ %v497, %b498 ], [ %v465, %b494 ]
  %v524 = phi i1 [ %v487, %b498 ], [ %v521, %b494 ]
  %v525 = phi i1 [ %v487, %b498 ], [ %v521, %b494 ]
  br label %b490

b489:                                             ; preds = %b470
  br label %b490

b490:                                             ; preds = %b489, %b495
  %v526 = phi double [ -7.250000e+00, %b495 ], [ %v460, %b489 ]
  %v527 = sext i64 %v464 to i128
  ret i128 %v527
}

; Function Attrs: alwaysinline
define float @f5(float %p0, double %p1, i1 %p2, i32 %p3, double %p4, i1 %p5, i1 %p6) #1 {
entry:
  %v528 = xor i1 %p2, %p6
  %v529 = call i64 @llvm.bitreverse.i64(i64 -9223372036854775808)
  %v530 = call double @llvm.trunc.f64(double %p4)
  %v531 = icmp uge i32 %p3, %p3
  %v532 = select i1 %v531, i32 %p3, i32 %p3
  %v533 = and i64 %v529, 7
  %v534 = getelementptr inbounds i1, ptr @g3, i64 %v533
  store i1 %p6, ptr %v534, align 1
  %v535 = call double @llvm.trunc.f64(double %p4)
  %v538 = sext i32 %p3 to i128
  br label %b536

b536:                                             ; preds = %b536, %entry
  %i539 = phi i16 [ 0, %entry ], [ %v546, %b536 ]
  %c540 = phi i32 [ %v532, %entry ], [ %p3, %b536 ]
  %c541 = phi i128 [ %v538, %entry ], [ %v538, %b536 ]
  %c542 = phi i32 [ %v532, %entry ], [ %v532, %b536 ]
  store i1 %p5, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 7), align 1
  %v543 = trunc i32 %c540 to i16
  %v544 = uitofp i16 %v543 to float
  %v545 = fdiv float %p0, %v544
  %v546 = add i16 %i539, 2
  %v547 = icmp ult i16 %v546, 28
  br i1 %v547, label %b536, label %b537

b537:                                             ; preds = %b536
  %v548 = phi i128 [ %c541, %b536 ]
  %v549 = phi float [ %p0, %b536 ]
  %v550 = phi float [ %p0, %b536 ]
  %v551 = call i8 @llvm.fptosi.sat.i8.f64(double %v535)
  %v552 = call double @llvm.trunc.f64(double %v535)
  %v553 = add i32 %p3, %p3
  %v554 = call double @llvm.fabs.f64(double %v535)
  %v555 = call double @llvm.sqrt.f64(double %v554)
  %v556 = sext i64 %v529 to i128
  %v557 = fcmp uge float %p0, %p0
  %v558 = select i1 %v557, float -7.250000e+00, float 0.000000e+00
  %v559 = and i64 %v529, 63
  %v560 = getelementptr inbounds double, ptr @g4, i64 %v559
  %v561 = load double, ptr %v560, align 8
  %v562 = fadd float %v550, %v550
  %v563 = fptrunc double -0.000000e+00 to float
  %v564 = fadd float %v550, %v550
  %v565 = call double @llvm.fma.f64(double 0.000000e+00, double %v535, double %v535)
  %v566 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 57), align 4
  %v567 = and i64 %v529, 63
  %v568 = getelementptr inbounds i32, ptr @g2, i64 %v567
  store i32 %v532, ptr %v568, align 4
  %v569 = and i64 %v529, 3
  %v570 = getelementptr inbounds i64, ptr @g1, i64 %v569
  store i64 3, ptr %v570, align 8
  %v571 = mul i64 %v529, %v529
  %v572 = fmul double %p1, %v565
  %v573 = fmul double %v565, %v561
  br i1 false, label %b574, label %b576

b574:                                             ; preds = %b537
  br label %b576

b576:                                             ; preds = %b574, %b537
  %v577 = phi i32 [ -2147483648, %b537 ], [ %v553, %b574 ]
  %v578 = phi i32 [ %v566, %b537 ], [ %v566, %b574 ]
  %v579 = icmp sgt i32 %v577, %v578
  %v580 = select i1 %v579, i32 33554432, i32 %v577
  %v581 = fmul float %v562, %v558
  %v582 = or i1 %p2, %p2
  %v583 = call i128 @f4(i1 %v582, i32 %v578, i64 %v571, i64 %v571, i16 -1, float %v562)
  %v584 = zext i1 %v531 to i16
  %v585 = or i16 %v584, 1
  %v586 = lshr i16 %v584, 1
  %v587 = sdiv i16 %v586, %v585
  %v588 = and i64 %v529, 63
  %v589 = getelementptr inbounds i32, ptr @g2, i64 %v588
  %v590 = load i32, ptr %v589, align 4
  %v591 = and i64 %v529, 63
  %v592 = getelementptr inbounds i128, ptr @g0, i64 %v591
  %v593 = load i128, ptr %v592, align 16
  %v594 = sext i1 %v582 to i16
  %v595 = sitofp i16 %v594 to double
  %v596 = fmul float 1.000000e+06, %p0
  br label %b597

b597:                                             ; preds = %b609, %b576
  %i599 = phi i8 [ 0, %b576 ], [ %v618, %b609 ]
  %c600 = phi i64 [ %v529, %b576 ], [ %c600, %b609 ]
  %c601 = phi double [ %v595, %b576 ], [ -7.250000e+00, %b609 ]
  %v602 = and i64 %v529, 3
  %v603 = getelementptr inbounds i64, ptr @g1, i64 %v602
  store i64 %v529, ptr %v603, align 8
  %v604 = and i64 %v571, 3
  %v605 = getelementptr inbounds i64, ptr @g1, i64 %v604
  %v606 = load i64, ptr %v605, align 8
  br i1 %p6, label %b607, label %b608

b607:                                             ; preds = %b597
  br i1 %v531, label %b610, label %b611

b610:                                             ; preds = %b607
  br label %b612

b611:                                             ; preds = %b607
  br label %b612

b612:                                             ; preds = %b611, %b610
  %v613 = phi i32 [ %v578, %b610 ], [ 2147483647, %b611 ]
  %v614 = phi i32 [ %v580, %b610 ], [ %v580, %b611 ]
  br label %b609

b608:                                             ; preds = %b597
  br label %b609

b609:                                             ; preds = %b608, %b612
  %v615 = phi i32 [ %v590, %b612 ], [ %v580, %b608 ]
  %v616 = phi i32 [ %v614, %b612 ], [ %v580, %b608 ]
  %v617 = phi i32 [ %v613, %b612 ], [ %v578, %b608 ]
  %v618 = add i8 %i599, 3
  %v619 = icmp ne i8 %v618, 87
  br i1 %v619, label %b597, label %b598

b598:                                             ; preds = %b609
  %v620 = phi i32 [ %v615, %b609 ]
  ret float %v550
}

define i32 @main() {
entry:
  %v621 = call i64 @f0(i64 -1, i64 -9223372036854775808, i64 2, i32 86659359)
  %v622 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v623 = mul i64 %v622, 6364136223846793005
  %v624 = xor i64 %v623, %v621
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v624)
  %v625 = call i64 @f1(float 0.000000e+00, i128 1177147128341108828, i16 32767, double -1.500000e+00, double 3.000000e+00, double 1.000000e+00, double -0.000000e+00)
  %v626 = call i64 @llvm.fshl.i64(i64 %v624, i64 %v624, i64 7)
  %v627 = mul i64 %v626, 6364136223846793005
  %v628 = xor i64 %v627, %v625
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v628)
  %v629 = call double @f2(double 1.000000e+06)
  %v630 = fcmp uno double %v629, %v629
  %v631 = select i1 %v630, double 1.000000e+00, double %v629
  %v632 = bitcast double %v631 to i64
  %v633 = call i64 @llvm.fshl.i64(i64 %v628, i64 %v628, i64 7)
  %v634 = mul i64 %v633, 6364136223846793005
  %v635 = xor i64 %v634, %v632
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v635)
  %v636 = call i1 @f3(double 1.000000e+00, i32 1, i64 -9223372036854775808, i32 -2147483648)
  %v637 = sext i1 %v636 to i64
  %v638 = call i64 @llvm.fshl.i64(i64 %v635, i64 %v635, i64 7)
  %v639 = mul i64 %v638, 6364136223846793005
  %v640 = xor i64 %v639, %v637
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v640)
  %v641 = call i1 @f3(double -7.250000e+00, i32 0, i64 -1, i32 0)
  %v642 = sext i1 %v641 to i64
  %v643 = call i64 @llvm.fshl.i64(i64 %v640, i64 %v640, i64 7)
  %v644 = mul i64 %v643, 6364136223846793005
  %v645 = xor i64 %v644, %v642
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v645)
  %v646 = call i128 @f4(i1 false, i32 -2147483648, i64 4096, i64 -9223372036854775808, i16 0, float -0.000000e+00)
  %v647 = lshr i128 %v646, 64
  %v648 = trunc i128 %v647 to i64
  %v649 = trunc i128 %v646 to i64
  %v650 = xor i64 %v648, %v649
  %v651 = call i64 @llvm.fshl.i64(i64 %v645, i64 %v645, i64 7)
  %v652 = mul i64 %v651, 6364136223846793005
  %v653 = xor i64 %v652, %v650
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v653)
  %v654 = call float @f5(float 1.000000e+00, double -1.500000e+00, i1 false, i32 2147483647, double 1.000000e+06, i1 true, i1 true)
  %v655 = fcmp uno float %v654, %v654
  %v656 = select i1 %v655, float 1.000000e+00, float %v654
  %v657 = bitcast float %v656 to i32
  %v658 = zext i32 %v657 to i64
  %v659 = call i64 @llvm.fshl.i64(i64 %v653, i64 %v653, i64 7)
  %v660 = mul i64 %v659, 6364136223846793005
  %v661 = xor i64 %v660, %v658
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v661)
  %v662 = load i128, ptr @g0, align 16
  %v663 = lshr i128 %v662, 64
  %v664 = trunc i128 %v663 to i64
  %v665 = trunc i128 %v662 to i64
  %v666 = xor i64 %v664, %v665
  %v667 = call i64 @llvm.fshl.i64(i64 %v661, i64 %v661, i64 7)
  %v668 = mul i64 %v667, 6364136223846793005
  %v669 = xor i64 %v668, %v666
  %v670 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 1), align 16
  %v671 = lshr i128 %v670, 64
  %v672 = trunc i128 %v671 to i64
  %v673 = trunc i128 %v670 to i64
  %v674 = xor i64 %v672, %v673
  %v675 = call i64 @llvm.fshl.i64(i64 %v669, i64 %v669, i64 7)
  %v676 = mul i64 %v675, 6364136223846793005
  %v677 = xor i64 %v676, %v674
  %v678 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 2), align 16
  %v679 = lshr i128 %v678, 64
  %v680 = trunc i128 %v679 to i64
  %v681 = trunc i128 %v678 to i64
  %v682 = xor i64 %v680, %v681
  %v683 = call i64 @llvm.fshl.i64(i64 %v677, i64 %v677, i64 7)
  %v684 = mul i64 %v683, 6364136223846793005
  %v685 = xor i64 %v684, %v682
  %v686 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 3), align 16
  %v687 = lshr i128 %v686, 64
  %v688 = trunc i128 %v687 to i64
  %v689 = trunc i128 %v686 to i64
  %v690 = xor i64 %v688, %v689
  %v691 = call i64 @llvm.fshl.i64(i64 %v685, i64 %v685, i64 7)
  %v692 = mul i64 %v691, 6364136223846793005
  %v693 = xor i64 %v692, %v690
  %v694 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 4), align 16
  %v695 = lshr i128 %v694, 64
  %v696 = trunc i128 %v695 to i64
  %v697 = trunc i128 %v694 to i64
  %v698 = xor i64 %v696, %v697
  %v699 = call i64 @llvm.fshl.i64(i64 %v693, i64 %v693, i64 7)
  %v700 = mul i64 %v699, 6364136223846793005
  %v701 = xor i64 %v700, %v698
  %v702 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 5), align 16
  %v703 = lshr i128 %v702, 64
  %v704 = trunc i128 %v703 to i64
  %v705 = trunc i128 %v702 to i64
  %v706 = xor i64 %v704, %v705
  %v707 = call i64 @llvm.fshl.i64(i64 %v701, i64 %v701, i64 7)
  %v708 = mul i64 %v707, 6364136223846793005
  %v709 = xor i64 %v708, %v706
  %v710 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 6), align 16
  %v711 = lshr i128 %v710, 64
  %v712 = trunc i128 %v711 to i64
  %v713 = trunc i128 %v710 to i64
  %v714 = xor i64 %v712, %v713
  %v715 = call i64 @llvm.fshl.i64(i64 %v709, i64 %v709, i64 7)
  %v716 = mul i64 %v715, 6364136223846793005
  %v717 = xor i64 %v716, %v714
  %v718 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 7), align 16
  %v719 = lshr i128 %v718, 64
  %v720 = trunc i128 %v719 to i64
  %v721 = trunc i128 %v718 to i64
  %v722 = xor i64 %v720, %v721
  %v723 = call i64 @llvm.fshl.i64(i64 %v717, i64 %v717, i64 7)
  %v724 = mul i64 %v723, 6364136223846793005
  %v725 = xor i64 %v724, %v722
  %v726 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 8), align 16
  %v727 = lshr i128 %v726, 64
  %v728 = trunc i128 %v727 to i64
  %v729 = trunc i128 %v726 to i64
  %v730 = xor i64 %v728, %v729
  %v731 = call i64 @llvm.fshl.i64(i64 %v725, i64 %v725, i64 7)
  %v732 = mul i64 %v731, 6364136223846793005
  %v733 = xor i64 %v732, %v730
  %v734 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 9), align 16
  %v735 = lshr i128 %v734, 64
  %v736 = trunc i128 %v735 to i64
  %v737 = trunc i128 %v734 to i64
  %v738 = xor i64 %v736, %v737
  %v739 = call i64 @llvm.fshl.i64(i64 %v733, i64 %v733, i64 7)
  %v740 = mul i64 %v739, 6364136223846793005
  %v741 = xor i64 %v740, %v738
  %v742 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 10), align 16
  %v743 = lshr i128 %v742, 64
  %v744 = trunc i128 %v743 to i64
  %v745 = trunc i128 %v742 to i64
  %v746 = xor i64 %v744, %v745
  %v747 = call i64 @llvm.fshl.i64(i64 %v741, i64 %v741, i64 7)
  %v748 = mul i64 %v747, 6364136223846793005
  %v749 = xor i64 %v748, %v746
  %v750 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 11), align 16
  %v751 = lshr i128 %v750, 64
  %v752 = trunc i128 %v751 to i64
  %v753 = trunc i128 %v750 to i64
  %v754 = xor i64 %v752, %v753
  %v755 = call i64 @llvm.fshl.i64(i64 %v749, i64 %v749, i64 7)
  %v756 = mul i64 %v755, 6364136223846793005
  %v757 = xor i64 %v756, %v754
  %v758 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 12), align 16
  %v759 = lshr i128 %v758, 64
  %v760 = trunc i128 %v759 to i64
  %v761 = trunc i128 %v758 to i64
  %v762 = xor i64 %v760, %v761
  %v763 = call i64 @llvm.fshl.i64(i64 %v757, i64 %v757, i64 7)
  %v764 = mul i64 %v763, 6364136223846793005
  %v765 = xor i64 %v764, %v762
  %v766 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 13), align 16
  %v767 = lshr i128 %v766, 64
  %v768 = trunc i128 %v767 to i64
  %v769 = trunc i128 %v766 to i64
  %v770 = xor i64 %v768, %v769
  %v771 = call i64 @llvm.fshl.i64(i64 %v765, i64 %v765, i64 7)
  %v772 = mul i64 %v771, 6364136223846793005
  %v773 = xor i64 %v772, %v770
  %v774 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 14), align 16
  %v775 = lshr i128 %v774, 64
  %v776 = trunc i128 %v775 to i64
  %v777 = trunc i128 %v774 to i64
  %v778 = xor i64 %v776, %v777
  %v779 = call i64 @llvm.fshl.i64(i64 %v773, i64 %v773, i64 7)
  %v780 = mul i64 %v779, 6364136223846793005
  %v781 = xor i64 %v780, %v778
  %v782 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 15), align 16
  %v783 = lshr i128 %v782, 64
  %v784 = trunc i128 %v783 to i64
  %v785 = trunc i128 %v782 to i64
  %v786 = xor i64 %v784, %v785
  %v787 = call i64 @llvm.fshl.i64(i64 %v781, i64 %v781, i64 7)
  %v788 = mul i64 %v787, 6364136223846793005
  %v789 = xor i64 %v788, %v786
  %v790 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 16), align 16
  %v791 = lshr i128 %v790, 64
  %v792 = trunc i128 %v791 to i64
  %v793 = trunc i128 %v790 to i64
  %v794 = xor i64 %v792, %v793
  %v795 = call i64 @llvm.fshl.i64(i64 %v789, i64 %v789, i64 7)
  %v796 = mul i64 %v795, 6364136223846793005
  %v797 = xor i64 %v796, %v794
  %v798 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 17), align 16
  %v799 = lshr i128 %v798, 64
  %v800 = trunc i128 %v799 to i64
  %v801 = trunc i128 %v798 to i64
  %v802 = xor i64 %v800, %v801
  %v803 = call i64 @llvm.fshl.i64(i64 %v797, i64 %v797, i64 7)
  %v804 = mul i64 %v803, 6364136223846793005
  %v805 = xor i64 %v804, %v802
  %v806 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 18), align 16
  %v807 = lshr i128 %v806, 64
  %v808 = trunc i128 %v807 to i64
  %v809 = trunc i128 %v806 to i64
  %v810 = xor i64 %v808, %v809
  %v811 = call i64 @llvm.fshl.i64(i64 %v805, i64 %v805, i64 7)
  %v812 = mul i64 %v811, 6364136223846793005
  %v813 = xor i64 %v812, %v810
  %v814 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 19), align 16
  %v815 = lshr i128 %v814, 64
  %v816 = trunc i128 %v815 to i64
  %v817 = trunc i128 %v814 to i64
  %v818 = xor i64 %v816, %v817
  %v819 = call i64 @llvm.fshl.i64(i64 %v813, i64 %v813, i64 7)
  %v820 = mul i64 %v819, 6364136223846793005
  %v821 = xor i64 %v820, %v818
  %v822 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 20), align 16
  %v823 = lshr i128 %v822, 64
  %v824 = trunc i128 %v823 to i64
  %v825 = trunc i128 %v822 to i64
  %v826 = xor i64 %v824, %v825
  %v827 = call i64 @llvm.fshl.i64(i64 %v821, i64 %v821, i64 7)
  %v828 = mul i64 %v827, 6364136223846793005
  %v829 = xor i64 %v828, %v826
  %v830 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 21), align 16
  %v831 = lshr i128 %v830, 64
  %v832 = trunc i128 %v831 to i64
  %v833 = trunc i128 %v830 to i64
  %v834 = xor i64 %v832, %v833
  %v835 = call i64 @llvm.fshl.i64(i64 %v829, i64 %v829, i64 7)
  %v836 = mul i64 %v835, 6364136223846793005
  %v837 = xor i64 %v836, %v834
  %v838 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 22), align 16
  %v839 = lshr i128 %v838, 64
  %v840 = trunc i128 %v839 to i64
  %v841 = trunc i128 %v838 to i64
  %v842 = xor i64 %v840, %v841
  %v843 = call i64 @llvm.fshl.i64(i64 %v837, i64 %v837, i64 7)
  %v844 = mul i64 %v843, 6364136223846793005
  %v845 = xor i64 %v844, %v842
  %v846 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 23), align 16
  %v847 = lshr i128 %v846, 64
  %v848 = trunc i128 %v847 to i64
  %v849 = trunc i128 %v846 to i64
  %v850 = xor i64 %v848, %v849
  %v851 = call i64 @llvm.fshl.i64(i64 %v845, i64 %v845, i64 7)
  %v852 = mul i64 %v851, 6364136223846793005
  %v853 = xor i64 %v852, %v850
  %v854 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 24), align 16
  %v855 = lshr i128 %v854, 64
  %v856 = trunc i128 %v855 to i64
  %v857 = trunc i128 %v854 to i64
  %v858 = xor i64 %v856, %v857
  %v859 = call i64 @llvm.fshl.i64(i64 %v853, i64 %v853, i64 7)
  %v860 = mul i64 %v859, 6364136223846793005
  %v861 = xor i64 %v860, %v858
  %v862 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 25), align 16
  %v863 = lshr i128 %v862, 64
  %v864 = trunc i128 %v863 to i64
  %v865 = trunc i128 %v862 to i64
  %v866 = xor i64 %v864, %v865
  %v867 = call i64 @llvm.fshl.i64(i64 %v861, i64 %v861, i64 7)
  %v868 = mul i64 %v867, 6364136223846793005
  %v869 = xor i64 %v868, %v866
  %v870 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 26), align 16
  %v871 = lshr i128 %v870, 64
  %v872 = trunc i128 %v871 to i64
  %v873 = trunc i128 %v870 to i64
  %v874 = xor i64 %v872, %v873
  %v875 = call i64 @llvm.fshl.i64(i64 %v869, i64 %v869, i64 7)
  %v876 = mul i64 %v875, 6364136223846793005
  %v877 = xor i64 %v876, %v874
  %v878 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 27), align 16
  %v879 = lshr i128 %v878, 64
  %v880 = trunc i128 %v879 to i64
  %v881 = trunc i128 %v878 to i64
  %v882 = xor i64 %v880, %v881
  %v883 = call i64 @llvm.fshl.i64(i64 %v877, i64 %v877, i64 7)
  %v884 = mul i64 %v883, 6364136223846793005
  %v885 = xor i64 %v884, %v882
  %v886 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 28), align 16
  %v887 = lshr i128 %v886, 64
  %v888 = trunc i128 %v887 to i64
  %v889 = trunc i128 %v886 to i64
  %v890 = xor i64 %v888, %v889
  %v891 = call i64 @llvm.fshl.i64(i64 %v885, i64 %v885, i64 7)
  %v892 = mul i64 %v891, 6364136223846793005
  %v893 = xor i64 %v892, %v890
  %v894 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 29), align 16
  %v895 = lshr i128 %v894, 64
  %v896 = trunc i128 %v895 to i64
  %v897 = trunc i128 %v894 to i64
  %v898 = xor i64 %v896, %v897
  %v899 = call i64 @llvm.fshl.i64(i64 %v893, i64 %v893, i64 7)
  %v900 = mul i64 %v899, 6364136223846793005
  %v901 = xor i64 %v900, %v898
  %v902 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 30), align 16
  %v903 = lshr i128 %v902, 64
  %v904 = trunc i128 %v903 to i64
  %v905 = trunc i128 %v902 to i64
  %v906 = xor i64 %v904, %v905
  %v907 = call i64 @llvm.fshl.i64(i64 %v901, i64 %v901, i64 7)
  %v908 = mul i64 %v907, 6364136223846793005
  %v909 = xor i64 %v908, %v906
  %v910 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 31), align 16
  %v911 = lshr i128 %v910, 64
  %v912 = trunc i128 %v911 to i64
  %v913 = trunc i128 %v910 to i64
  %v914 = xor i64 %v912, %v913
  %v915 = call i64 @llvm.fshl.i64(i64 %v909, i64 %v909, i64 7)
  %v916 = mul i64 %v915, 6364136223846793005
  %v917 = xor i64 %v916, %v914
  %v918 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 32), align 16
  %v919 = lshr i128 %v918, 64
  %v920 = trunc i128 %v919 to i64
  %v921 = trunc i128 %v918 to i64
  %v922 = xor i64 %v920, %v921
  %v923 = call i64 @llvm.fshl.i64(i64 %v917, i64 %v917, i64 7)
  %v924 = mul i64 %v923, 6364136223846793005
  %v925 = xor i64 %v924, %v922
  %v926 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 33), align 16
  %v927 = lshr i128 %v926, 64
  %v928 = trunc i128 %v927 to i64
  %v929 = trunc i128 %v926 to i64
  %v930 = xor i64 %v928, %v929
  %v931 = call i64 @llvm.fshl.i64(i64 %v925, i64 %v925, i64 7)
  %v932 = mul i64 %v931, 6364136223846793005
  %v933 = xor i64 %v932, %v930
  %v934 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 34), align 16
  %v935 = lshr i128 %v934, 64
  %v936 = trunc i128 %v935 to i64
  %v937 = trunc i128 %v934 to i64
  %v938 = xor i64 %v936, %v937
  %v939 = call i64 @llvm.fshl.i64(i64 %v933, i64 %v933, i64 7)
  %v940 = mul i64 %v939, 6364136223846793005
  %v941 = xor i64 %v940, %v938
  %v942 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 35), align 16
  %v943 = lshr i128 %v942, 64
  %v944 = trunc i128 %v943 to i64
  %v945 = trunc i128 %v942 to i64
  %v946 = xor i64 %v944, %v945
  %v947 = call i64 @llvm.fshl.i64(i64 %v941, i64 %v941, i64 7)
  %v948 = mul i64 %v947, 6364136223846793005
  %v949 = xor i64 %v948, %v946
  %v950 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 36), align 16
  %v951 = lshr i128 %v950, 64
  %v952 = trunc i128 %v951 to i64
  %v953 = trunc i128 %v950 to i64
  %v954 = xor i64 %v952, %v953
  %v955 = call i64 @llvm.fshl.i64(i64 %v949, i64 %v949, i64 7)
  %v956 = mul i64 %v955, 6364136223846793005
  %v957 = xor i64 %v956, %v954
  %v958 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 37), align 16
  %v959 = lshr i128 %v958, 64
  %v960 = trunc i128 %v959 to i64
  %v961 = trunc i128 %v958 to i64
  %v962 = xor i64 %v960, %v961
  %v963 = call i64 @llvm.fshl.i64(i64 %v957, i64 %v957, i64 7)
  %v964 = mul i64 %v963, 6364136223846793005
  %v965 = xor i64 %v964, %v962
  %v966 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 38), align 16
  %v967 = lshr i128 %v966, 64
  %v968 = trunc i128 %v967 to i64
  %v969 = trunc i128 %v966 to i64
  %v970 = xor i64 %v968, %v969
  %v971 = call i64 @llvm.fshl.i64(i64 %v965, i64 %v965, i64 7)
  %v972 = mul i64 %v971, 6364136223846793005
  %v973 = xor i64 %v972, %v970
  %v974 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 39), align 16
  %v975 = lshr i128 %v974, 64
  %v976 = trunc i128 %v975 to i64
  %v977 = trunc i128 %v974 to i64
  %v978 = xor i64 %v976, %v977
  %v979 = call i64 @llvm.fshl.i64(i64 %v973, i64 %v973, i64 7)
  %v980 = mul i64 %v979, 6364136223846793005
  %v981 = xor i64 %v980, %v978
  %v982 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 40), align 16
  %v983 = lshr i128 %v982, 64
  %v984 = trunc i128 %v983 to i64
  %v985 = trunc i128 %v982 to i64
  %v986 = xor i64 %v984, %v985
  %v987 = call i64 @llvm.fshl.i64(i64 %v981, i64 %v981, i64 7)
  %v988 = mul i64 %v987, 6364136223846793005
  %v989 = xor i64 %v988, %v986
  %v990 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 41), align 16
  %v991 = lshr i128 %v990, 64
  %v992 = trunc i128 %v991 to i64
  %v993 = trunc i128 %v990 to i64
  %v994 = xor i64 %v992, %v993
  %v995 = call i64 @llvm.fshl.i64(i64 %v989, i64 %v989, i64 7)
  %v996 = mul i64 %v995, 6364136223846793005
  %v997 = xor i64 %v996, %v994
  %v998 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 42), align 16
  %v999 = lshr i128 %v998, 64
  %v1000 = trunc i128 %v999 to i64
  %v1001 = trunc i128 %v998 to i64
  %v1002 = xor i64 %v1000, %v1001
  %v1003 = call i64 @llvm.fshl.i64(i64 %v997, i64 %v997, i64 7)
  %v1004 = mul i64 %v1003, 6364136223846793005
  %v1005 = xor i64 %v1004, %v1002
  %v1006 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 43), align 16
  %v1007 = lshr i128 %v1006, 64
  %v1008 = trunc i128 %v1007 to i64
  %v1009 = trunc i128 %v1006 to i64
  %v1010 = xor i64 %v1008, %v1009
  %v1011 = call i64 @llvm.fshl.i64(i64 %v1005, i64 %v1005, i64 7)
  %v1012 = mul i64 %v1011, 6364136223846793005
  %v1013 = xor i64 %v1012, %v1010
  %v1014 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 44), align 16
  %v1015 = lshr i128 %v1014, 64
  %v1016 = trunc i128 %v1015 to i64
  %v1017 = trunc i128 %v1014 to i64
  %v1018 = xor i64 %v1016, %v1017
  %v1019 = call i64 @llvm.fshl.i64(i64 %v1013, i64 %v1013, i64 7)
  %v1020 = mul i64 %v1019, 6364136223846793005
  %v1021 = xor i64 %v1020, %v1018
  %v1022 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 45), align 16
  %v1023 = lshr i128 %v1022, 64
  %v1024 = trunc i128 %v1023 to i64
  %v1025 = trunc i128 %v1022 to i64
  %v1026 = xor i64 %v1024, %v1025
  %v1027 = call i64 @llvm.fshl.i64(i64 %v1021, i64 %v1021, i64 7)
  %v1028 = mul i64 %v1027, 6364136223846793005
  %v1029 = xor i64 %v1028, %v1026
  %v1030 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 46), align 16
  %v1031 = lshr i128 %v1030, 64
  %v1032 = trunc i128 %v1031 to i64
  %v1033 = trunc i128 %v1030 to i64
  %v1034 = xor i64 %v1032, %v1033
  %v1035 = call i64 @llvm.fshl.i64(i64 %v1029, i64 %v1029, i64 7)
  %v1036 = mul i64 %v1035, 6364136223846793005
  %v1037 = xor i64 %v1036, %v1034
  %v1038 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 47), align 16
  %v1039 = lshr i128 %v1038, 64
  %v1040 = trunc i128 %v1039 to i64
  %v1041 = trunc i128 %v1038 to i64
  %v1042 = xor i64 %v1040, %v1041
  %v1043 = call i64 @llvm.fshl.i64(i64 %v1037, i64 %v1037, i64 7)
  %v1044 = mul i64 %v1043, 6364136223846793005
  %v1045 = xor i64 %v1044, %v1042
  %v1046 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 48), align 16
  %v1047 = lshr i128 %v1046, 64
  %v1048 = trunc i128 %v1047 to i64
  %v1049 = trunc i128 %v1046 to i64
  %v1050 = xor i64 %v1048, %v1049
  %v1051 = call i64 @llvm.fshl.i64(i64 %v1045, i64 %v1045, i64 7)
  %v1052 = mul i64 %v1051, 6364136223846793005
  %v1053 = xor i64 %v1052, %v1050
  %v1054 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 49), align 16
  %v1055 = lshr i128 %v1054, 64
  %v1056 = trunc i128 %v1055 to i64
  %v1057 = trunc i128 %v1054 to i64
  %v1058 = xor i64 %v1056, %v1057
  %v1059 = call i64 @llvm.fshl.i64(i64 %v1053, i64 %v1053, i64 7)
  %v1060 = mul i64 %v1059, 6364136223846793005
  %v1061 = xor i64 %v1060, %v1058
  %v1062 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 50), align 16
  %v1063 = lshr i128 %v1062, 64
  %v1064 = trunc i128 %v1063 to i64
  %v1065 = trunc i128 %v1062 to i64
  %v1066 = xor i64 %v1064, %v1065
  %v1067 = call i64 @llvm.fshl.i64(i64 %v1061, i64 %v1061, i64 7)
  %v1068 = mul i64 %v1067, 6364136223846793005
  %v1069 = xor i64 %v1068, %v1066
  %v1070 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 51), align 16
  %v1071 = lshr i128 %v1070, 64
  %v1072 = trunc i128 %v1071 to i64
  %v1073 = trunc i128 %v1070 to i64
  %v1074 = xor i64 %v1072, %v1073
  %v1075 = call i64 @llvm.fshl.i64(i64 %v1069, i64 %v1069, i64 7)
  %v1076 = mul i64 %v1075, 6364136223846793005
  %v1077 = xor i64 %v1076, %v1074
  %v1078 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 52), align 16
  %v1079 = lshr i128 %v1078, 64
  %v1080 = trunc i128 %v1079 to i64
  %v1081 = trunc i128 %v1078 to i64
  %v1082 = xor i64 %v1080, %v1081
  %v1083 = call i64 @llvm.fshl.i64(i64 %v1077, i64 %v1077, i64 7)
  %v1084 = mul i64 %v1083, 6364136223846793005
  %v1085 = xor i64 %v1084, %v1082
  %v1086 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 53), align 16
  %v1087 = lshr i128 %v1086, 64
  %v1088 = trunc i128 %v1087 to i64
  %v1089 = trunc i128 %v1086 to i64
  %v1090 = xor i64 %v1088, %v1089
  %v1091 = call i64 @llvm.fshl.i64(i64 %v1085, i64 %v1085, i64 7)
  %v1092 = mul i64 %v1091, 6364136223846793005
  %v1093 = xor i64 %v1092, %v1090
  %v1094 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 54), align 16
  %v1095 = lshr i128 %v1094, 64
  %v1096 = trunc i128 %v1095 to i64
  %v1097 = trunc i128 %v1094 to i64
  %v1098 = xor i64 %v1096, %v1097
  %v1099 = call i64 @llvm.fshl.i64(i64 %v1093, i64 %v1093, i64 7)
  %v1100 = mul i64 %v1099, 6364136223846793005
  %v1101 = xor i64 %v1100, %v1098
  %v1102 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 55), align 16
  %v1103 = lshr i128 %v1102, 64
  %v1104 = trunc i128 %v1103 to i64
  %v1105 = trunc i128 %v1102 to i64
  %v1106 = xor i64 %v1104, %v1105
  %v1107 = call i64 @llvm.fshl.i64(i64 %v1101, i64 %v1101, i64 7)
  %v1108 = mul i64 %v1107, 6364136223846793005
  %v1109 = xor i64 %v1108, %v1106
  %v1110 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 56), align 16
  %v1111 = lshr i128 %v1110, 64
  %v1112 = trunc i128 %v1111 to i64
  %v1113 = trunc i128 %v1110 to i64
  %v1114 = xor i64 %v1112, %v1113
  %v1115 = call i64 @llvm.fshl.i64(i64 %v1109, i64 %v1109, i64 7)
  %v1116 = mul i64 %v1115, 6364136223846793005
  %v1117 = xor i64 %v1116, %v1114
  %v1118 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 57), align 16
  %v1119 = lshr i128 %v1118, 64
  %v1120 = trunc i128 %v1119 to i64
  %v1121 = trunc i128 %v1118 to i64
  %v1122 = xor i64 %v1120, %v1121
  %v1123 = call i64 @llvm.fshl.i64(i64 %v1117, i64 %v1117, i64 7)
  %v1124 = mul i64 %v1123, 6364136223846793005
  %v1125 = xor i64 %v1124, %v1122
  %v1126 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 58), align 16
  %v1127 = lshr i128 %v1126, 64
  %v1128 = trunc i128 %v1127 to i64
  %v1129 = trunc i128 %v1126 to i64
  %v1130 = xor i64 %v1128, %v1129
  %v1131 = call i64 @llvm.fshl.i64(i64 %v1125, i64 %v1125, i64 7)
  %v1132 = mul i64 %v1131, 6364136223846793005
  %v1133 = xor i64 %v1132, %v1130
  %v1134 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 59), align 16
  %v1135 = lshr i128 %v1134, 64
  %v1136 = trunc i128 %v1135 to i64
  %v1137 = trunc i128 %v1134 to i64
  %v1138 = xor i64 %v1136, %v1137
  %v1139 = call i64 @llvm.fshl.i64(i64 %v1133, i64 %v1133, i64 7)
  %v1140 = mul i64 %v1139, 6364136223846793005
  %v1141 = xor i64 %v1140, %v1138
  %v1142 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 60), align 16
  %v1143 = lshr i128 %v1142, 64
  %v1144 = trunc i128 %v1143 to i64
  %v1145 = trunc i128 %v1142 to i64
  %v1146 = xor i64 %v1144, %v1145
  %v1147 = call i64 @llvm.fshl.i64(i64 %v1141, i64 %v1141, i64 7)
  %v1148 = mul i64 %v1147, 6364136223846793005
  %v1149 = xor i64 %v1148, %v1146
  %v1150 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 61), align 16
  %v1151 = lshr i128 %v1150, 64
  %v1152 = trunc i128 %v1151 to i64
  %v1153 = trunc i128 %v1150 to i64
  %v1154 = xor i64 %v1152, %v1153
  %v1155 = call i64 @llvm.fshl.i64(i64 %v1149, i64 %v1149, i64 7)
  %v1156 = mul i64 %v1155, 6364136223846793005
  %v1157 = xor i64 %v1156, %v1154
  %v1158 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 62), align 16
  %v1159 = lshr i128 %v1158, 64
  %v1160 = trunc i128 %v1159 to i64
  %v1161 = trunc i128 %v1158 to i64
  %v1162 = xor i64 %v1160, %v1161
  %v1163 = call i64 @llvm.fshl.i64(i64 %v1157, i64 %v1157, i64 7)
  %v1164 = mul i64 %v1163, 6364136223846793005
  %v1165 = xor i64 %v1164, %v1162
  %v1166 = load i128, ptr getelementptr inbounds ([64 x i128], ptr @g0, i64 0, i64 63), align 16
  %v1167 = lshr i128 %v1166, 64
  %v1168 = trunc i128 %v1167 to i64
  %v1169 = trunc i128 %v1166 to i64
  %v1170 = xor i64 %v1168, %v1169
  %v1171 = call i64 @llvm.fshl.i64(i64 %v1165, i64 %v1165, i64 7)
  %v1172 = mul i64 %v1171, 6364136223846793005
  %v1173 = xor i64 %v1172, %v1170
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1173)
  %v1174 = load i64, ptr @g1, align 8
  %v1175 = call i64 @llvm.fshl.i64(i64 %v1173, i64 %v1173, i64 7)
  %v1176 = mul i64 %v1175, 6364136223846793005
  %v1177 = xor i64 %v1176, %v1174
  %v1178 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g1, i64 0, i64 1), align 8
  %v1179 = call i64 @llvm.fshl.i64(i64 %v1177, i64 %v1177, i64 7)
  %v1180 = mul i64 %v1179, 6364136223846793005
  %v1181 = xor i64 %v1180, %v1178
  %v1182 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g1, i64 0, i64 2), align 8
  %v1183 = call i64 @llvm.fshl.i64(i64 %v1181, i64 %v1181, i64 7)
  %v1184 = mul i64 %v1183, 6364136223846793005
  %v1185 = xor i64 %v1184, %v1182
  %v1186 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g1, i64 0, i64 3), align 8
  %v1187 = call i64 @llvm.fshl.i64(i64 %v1185, i64 %v1185, i64 7)
  %v1188 = mul i64 %v1187, 6364136223846793005
  %v1189 = xor i64 %v1188, %v1186
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1189)
  %v1190 = load i32, ptr @g2, align 4
  %v1191 = zext i32 %v1190 to i64
  %v1192 = call i64 @llvm.fshl.i64(i64 %v1189, i64 %v1189, i64 7)
  %v1193 = mul i64 %v1192, 6364136223846793005
  %v1194 = xor i64 %v1193, %v1191
  %v1195 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 1), align 4
  %v1196 = zext i32 %v1195 to i64
  %v1197 = call i64 @llvm.fshl.i64(i64 %v1194, i64 %v1194, i64 7)
  %v1198 = mul i64 %v1197, 6364136223846793005
  %v1199 = xor i64 %v1198, %v1196
  %v1200 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 2), align 4
  %v1201 = zext i32 %v1200 to i64
  %v1202 = call i64 @llvm.fshl.i64(i64 %v1199, i64 %v1199, i64 7)
  %v1203 = mul i64 %v1202, 6364136223846793005
  %v1204 = xor i64 %v1203, %v1201
  %v1205 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 3), align 4
  %v1206 = zext i32 %v1205 to i64
  %v1207 = call i64 @llvm.fshl.i64(i64 %v1204, i64 %v1204, i64 7)
  %v1208 = mul i64 %v1207, 6364136223846793005
  %v1209 = xor i64 %v1208, %v1206
  %v1210 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 4), align 4
  %v1211 = zext i32 %v1210 to i64
  %v1212 = call i64 @llvm.fshl.i64(i64 %v1209, i64 %v1209, i64 7)
  %v1213 = mul i64 %v1212, 6364136223846793005
  %v1214 = xor i64 %v1213, %v1211
  %v1215 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 5), align 4
  %v1216 = zext i32 %v1215 to i64
  %v1217 = call i64 @llvm.fshl.i64(i64 %v1214, i64 %v1214, i64 7)
  %v1218 = mul i64 %v1217, 6364136223846793005
  %v1219 = xor i64 %v1218, %v1216
  %v1220 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 6), align 4
  %v1221 = zext i32 %v1220 to i64
  %v1222 = call i64 @llvm.fshl.i64(i64 %v1219, i64 %v1219, i64 7)
  %v1223 = mul i64 %v1222, 6364136223846793005
  %v1224 = xor i64 %v1223, %v1221
  %v1225 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 7), align 4
  %v1226 = zext i32 %v1225 to i64
  %v1227 = call i64 @llvm.fshl.i64(i64 %v1224, i64 %v1224, i64 7)
  %v1228 = mul i64 %v1227, 6364136223846793005
  %v1229 = xor i64 %v1228, %v1226
  %v1230 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 8), align 4
  %v1231 = zext i32 %v1230 to i64
  %v1232 = call i64 @llvm.fshl.i64(i64 %v1229, i64 %v1229, i64 7)
  %v1233 = mul i64 %v1232, 6364136223846793005
  %v1234 = xor i64 %v1233, %v1231
  %v1235 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 9), align 4
  %v1236 = zext i32 %v1235 to i64
  %v1237 = call i64 @llvm.fshl.i64(i64 %v1234, i64 %v1234, i64 7)
  %v1238 = mul i64 %v1237, 6364136223846793005
  %v1239 = xor i64 %v1238, %v1236
  %v1240 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 10), align 4
  %v1241 = zext i32 %v1240 to i64
  %v1242 = call i64 @llvm.fshl.i64(i64 %v1239, i64 %v1239, i64 7)
  %v1243 = mul i64 %v1242, 6364136223846793005
  %v1244 = xor i64 %v1243, %v1241
  %v1245 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 11), align 4
  %v1246 = zext i32 %v1245 to i64
  %v1247 = call i64 @llvm.fshl.i64(i64 %v1244, i64 %v1244, i64 7)
  %v1248 = mul i64 %v1247, 6364136223846793005
  %v1249 = xor i64 %v1248, %v1246
  %v1250 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 12), align 4
  %v1251 = zext i32 %v1250 to i64
  %v1252 = call i64 @llvm.fshl.i64(i64 %v1249, i64 %v1249, i64 7)
  %v1253 = mul i64 %v1252, 6364136223846793005
  %v1254 = xor i64 %v1253, %v1251
  %v1255 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 13), align 4
  %v1256 = zext i32 %v1255 to i64
  %v1257 = call i64 @llvm.fshl.i64(i64 %v1254, i64 %v1254, i64 7)
  %v1258 = mul i64 %v1257, 6364136223846793005
  %v1259 = xor i64 %v1258, %v1256
  %v1260 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 14), align 4
  %v1261 = zext i32 %v1260 to i64
  %v1262 = call i64 @llvm.fshl.i64(i64 %v1259, i64 %v1259, i64 7)
  %v1263 = mul i64 %v1262, 6364136223846793005
  %v1264 = xor i64 %v1263, %v1261
  %v1265 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 15), align 4
  %v1266 = zext i32 %v1265 to i64
  %v1267 = call i64 @llvm.fshl.i64(i64 %v1264, i64 %v1264, i64 7)
  %v1268 = mul i64 %v1267, 6364136223846793005
  %v1269 = xor i64 %v1268, %v1266
  %v1270 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 16), align 4
  %v1271 = zext i32 %v1270 to i64
  %v1272 = call i64 @llvm.fshl.i64(i64 %v1269, i64 %v1269, i64 7)
  %v1273 = mul i64 %v1272, 6364136223846793005
  %v1274 = xor i64 %v1273, %v1271
  %v1275 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 17), align 4
  %v1276 = zext i32 %v1275 to i64
  %v1277 = call i64 @llvm.fshl.i64(i64 %v1274, i64 %v1274, i64 7)
  %v1278 = mul i64 %v1277, 6364136223846793005
  %v1279 = xor i64 %v1278, %v1276
  %v1280 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 18), align 4
  %v1281 = zext i32 %v1280 to i64
  %v1282 = call i64 @llvm.fshl.i64(i64 %v1279, i64 %v1279, i64 7)
  %v1283 = mul i64 %v1282, 6364136223846793005
  %v1284 = xor i64 %v1283, %v1281
  %v1285 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 19), align 4
  %v1286 = zext i32 %v1285 to i64
  %v1287 = call i64 @llvm.fshl.i64(i64 %v1284, i64 %v1284, i64 7)
  %v1288 = mul i64 %v1287, 6364136223846793005
  %v1289 = xor i64 %v1288, %v1286
  %v1290 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 20), align 4
  %v1291 = zext i32 %v1290 to i64
  %v1292 = call i64 @llvm.fshl.i64(i64 %v1289, i64 %v1289, i64 7)
  %v1293 = mul i64 %v1292, 6364136223846793005
  %v1294 = xor i64 %v1293, %v1291
  %v1295 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 21), align 4
  %v1296 = zext i32 %v1295 to i64
  %v1297 = call i64 @llvm.fshl.i64(i64 %v1294, i64 %v1294, i64 7)
  %v1298 = mul i64 %v1297, 6364136223846793005
  %v1299 = xor i64 %v1298, %v1296
  %v1300 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 22), align 4
  %v1301 = zext i32 %v1300 to i64
  %v1302 = call i64 @llvm.fshl.i64(i64 %v1299, i64 %v1299, i64 7)
  %v1303 = mul i64 %v1302, 6364136223846793005
  %v1304 = xor i64 %v1303, %v1301
  %v1305 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 23), align 4
  %v1306 = zext i32 %v1305 to i64
  %v1307 = call i64 @llvm.fshl.i64(i64 %v1304, i64 %v1304, i64 7)
  %v1308 = mul i64 %v1307, 6364136223846793005
  %v1309 = xor i64 %v1308, %v1306
  %v1310 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 24), align 4
  %v1311 = zext i32 %v1310 to i64
  %v1312 = call i64 @llvm.fshl.i64(i64 %v1309, i64 %v1309, i64 7)
  %v1313 = mul i64 %v1312, 6364136223846793005
  %v1314 = xor i64 %v1313, %v1311
  %v1315 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 25), align 4
  %v1316 = zext i32 %v1315 to i64
  %v1317 = call i64 @llvm.fshl.i64(i64 %v1314, i64 %v1314, i64 7)
  %v1318 = mul i64 %v1317, 6364136223846793005
  %v1319 = xor i64 %v1318, %v1316
  %v1320 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 26), align 4
  %v1321 = zext i32 %v1320 to i64
  %v1322 = call i64 @llvm.fshl.i64(i64 %v1319, i64 %v1319, i64 7)
  %v1323 = mul i64 %v1322, 6364136223846793005
  %v1324 = xor i64 %v1323, %v1321
  %v1325 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 27), align 4
  %v1326 = zext i32 %v1325 to i64
  %v1327 = call i64 @llvm.fshl.i64(i64 %v1324, i64 %v1324, i64 7)
  %v1328 = mul i64 %v1327, 6364136223846793005
  %v1329 = xor i64 %v1328, %v1326
  %v1330 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 28), align 4
  %v1331 = zext i32 %v1330 to i64
  %v1332 = call i64 @llvm.fshl.i64(i64 %v1329, i64 %v1329, i64 7)
  %v1333 = mul i64 %v1332, 6364136223846793005
  %v1334 = xor i64 %v1333, %v1331
  %v1335 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 29), align 4
  %v1336 = zext i32 %v1335 to i64
  %v1337 = call i64 @llvm.fshl.i64(i64 %v1334, i64 %v1334, i64 7)
  %v1338 = mul i64 %v1337, 6364136223846793005
  %v1339 = xor i64 %v1338, %v1336
  %v1340 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 30), align 4
  %v1341 = zext i32 %v1340 to i64
  %v1342 = call i64 @llvm.fshl.i64(i64 %v1339, i64 %v1339, i64 7)
  %v1343 = mul i64 %v1342, 6364136223846793005
  %v1344 = xor i64 %v1343, %v1341
  %v1345 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 31), align 4
  %v1346 = zext i32 %v1345 to i64
  %v1347 = call i64 @llvm.fshl.i64(i64 %v1344, i64 %v1344, i64 7)
  %v1348 = mul i64 %v1347, 6364136223846793005
  %v1349 = xor i64 %v1348, %v1346
  %v1350 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 32), align 4
  %v1351 = zext i32 %v1350 to i64
  %v1352 = call i64 @llvm.fshl.i64(i64 %v1349, i64 %v1349, i64 7)
  %v1353 = mul i64 %v1352, 6364136223846793005
  %v1354 = xor i64 %v1353, %v1351
  %v1355 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 33), align 4
  %v1356 = zext i32 %v1355 to i64
  %v1357 = call i64 @llvm.fshl.i64(i64 %v1354, i64 %v1354, i64 7)
  %v1358 = mul i64 %v1357, 6364136223846793005
  %v1359 = xor i64 %v1358, %v1356
  %v1360 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 34), align 4
  %v1361 = zext i32 %v1360 to i64
  %v1362 = call i64 @llvm.fshl.i64(i64 %v1359, i64 %v1359, i64 7)
  %v1363 = mul i64 %v1362, 6364136223846793005
  %v1364 = xor i64 %v1363, %v1361
  %v1365 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 35), align 4
  %v1366 = zext i32 %v1365 to i64
  %v1367 = call i64 @llvm.fshl.i64(i64 %v1364, i64 %v1364, i64 7)
  %v1368 = mul i64 %v1367, 6364136223846793005
  %v1369 = xor i64 %v1368, %v1366
  %v1370 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 36), align 4
  %v1371 = zext i32 %v1370 to i64
  %v1372 = call i64 @llvm.fshl.i64(i64 %v1369, i64 %v1369, i64 7)
  %v1373 = mul i64 %v1372, 6364136223846793005
  %v1374 = xor i64 %v1373, %v1371
  %v1375 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 37), align 4
  %v1376 = zext i32 %v1375 to i64
  %v1377 = call i64 @llvm.fshl.i64(i64 %v1374, i64 %v1374, i64 7)
  %v1378 = mul i64 %v1377, 6364136223846793005
  %v1379 = xor i64 %v1378, %v1376
  %v1380 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 38), align 4
  %v1381 = zext i32 %v1380 to i64
  %v1382 = call i64 @llvm.fshl.i64(i64 %v1379, i64 %v1379, i64 7)
  %v1383 = mul i64 %v1382, 6364136223846793005
  %v1384 = xor i64 %v1383, %v1381
  %v1385 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 39), align 4
  %v1386 = zext i32 %v1385 to i64
  %v1387 = call i64 @llvm.fshl.i64(i64 %v1384, i64 %v1384, i64 7)
  %v1388 = mul i64 %v1387, 6364136223846793005
  %v1389 = xor i64 %v1388, %v1386
  %v1390 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 40), align 4
  %v1391 = zext i32 %v1390 to i64
  %v1392 = call i64 @llvm.fshl.i64(i64 %v1389, i64 %v1389, i64 7)
  %v1393 = mul i64 %v1392, 6364136223846793005
  %v1394 = xor i64 %v1393, %v1391
  %v1395 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 41), align 4
  %v1396 = zext i32 %v1395 to i64
  %v1397 = call i64 @llvm.fshl.i64(i64 %v1394, i64 %v1394, i64 7)
  %v1398 = mul i64 %v1397, 6364136223846793005
  %v1399 = xor i64 %v1398, %v1396
  %v1400 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 42), align 4
  %v1401 = zext i32 %v1400 to i64
  %v1402 = call i64 @llvm.fshl.i64(i64 %v1399, i64 %v1399, i64 7)
  %v1403 = mul i64 %v1402, 6364136223846793005
  %v1404 = xor i64 %v1403, %v1401
  %v1405 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 43), align 4
  %v1406 = zext i32 %v1405 to i64
  %v1407 = call i64 @llvm.fshl.i64(i64 %v1404, i64 %v1404, i64 7)
  %v1408 = mul i64 %v1407, 6364136223846793005
  %v1409 = xor i64 %v1408, %v1406
  %v1410 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 44), align 4
  %v1411 = zext i32 %v1410 to i64
  %v1412 = call i64 @llvm.fshl.i64(i64 %v1409, i64 %v1409, i64 7)
  %v1413 = mul i64 %v1412, 6364136223846793005
  %v1414 = xor i64 %v1413, %v1411
  %v1415 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 45), align 4
  %v1416 = zext i32 %v1415 to i64
  %v1417 = call i64 @llvm.fshl.i64(i64 %v1414, i64 %v1414, i64 7)
  %v1418 = mul i64 %v1417, 6364136223846793005
  %v1419 = xor i64 %v1418, %v1416
  %v1420 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 46), align 4
  %v1421 = zext i32 %v1420 to i64
  %v1422 = call i64 @llvm.fshl.i64(i64 %v1419, i64 %v1419, i64 7)
  %v1423 = mul i64 %v1422, 6364136223846793005
  %v1424 = xor i64 %v1423, %v1421
  %v1425 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 47), align 4
  %v1426 = zext i32 %v1425 to i64
  %v1427 = call i64 @llvm.fshl.i64(i64 %v1424, i64 %v1424, i64 7)
  %v1428 = mul i64 %v1427, 6364136223846793005
  %v1429 = xor i64 %v1428, %v1426
  %v1430 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 48), align 4
  %v1431 = zext i32 %v1430 to i64
  %v1432 = call i64 @llvm.fshl.i64(i64 %v1429, i64 %v1429, i64 7)
  %v1433 = mul i64 %v1432, 6364136223846793005
  %v1434 = xor i64 %v1433, %v1431
  %v1435 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 49), align 4
  %v1436 = zext i32 %v1435 to i64
  %v1437 = call i64 @llvm.fshl.i64(i64 %v1434, i64 %v1434, i64 7)
  %v1438 = mul i64 %v1437, 6364136223846793005
  %v1439 = xor i64 %v1438, %v1436
  %v1440 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 50), align 4
  %v1441 = zext i32 %v1440 to i64
  %v1442 = call i64 @llvm.fshl.i64(i64 %v1439, i64 %v1439, i64 7)
  %v1443 = mul i64 %v1442, 6364136223846793005
  %v1444 = xor i64 %v1443, %v1441
  %v1445 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 51), align 4
  %v1446 = zext i32 %v1445 to i64
  %v1447 = call i64 @llvm.fshl.i64(i64 %v1444, i64 %v1444, i64 7)
  %v1448 = mul i64 %v1447, 6364136223846793005
  %v1449 = xor i64 %v1448, %v1446
  %v1450 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 52), align 4
  %v1451 = zext i32 %v1450 to i64
  %v1452 = call i64 @llvm.fshl.i64(i64 %v1449, i64 %v1449, i64 7)
  %v1453 = mul i64 %v1452, 6364136223846793005
  %v1454 = xor i64 %v1453, %v1451
  %v1455 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 53), align 4
  %v1456 = zext i32 %v1455 to i64
  %v1457 = call i64 @llvm.fshl.i64(i64 %v1454, i64 %v1454, i64 7)
  %v1458 = mul i64 %v1457, 6364136223846793005
  %v1459 = xor i64 %v1458, %v1456
  %v1460 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 54), align 4
  %v1461 = zext i32 %v1460 to i64
  %v1462 = call i64 @llvm.fshl.i64(i64 %v1459, i64 %v1459, i64 7)
  %v1463 = mul i64 %v1462, 6364136223846793005
  %v1464 = xor i64 %v1463, %v1461
  %v1465 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 55), align 4
  %v1466 = zext i32 %v1465 to i64
  %v1467 = call i64 @llvm.fshl.i64(i64 %v1464, i64 %v1464, i64 7)
  %v1468 = mul i64 %v1467, 6364136223846793005
  %v1469 = xor i64 %v1468, %v1466
  %v1470 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 56), align 4
  %v1471 = zext i32 %v1470 to i64
  %v1472 = call i64 @llvm.fshl.i64(i64 %v1469, i64 %v1469, i64 7)
  %v1473 = mul i64 %v1472, 6364136223846793005
  %v1474 = xor i64 %v1473, %v1471
  %v1475 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 57), align 4
  %v1476 = zext i32 %v1475 to i64
  %v1477 = call i64 @llvm.fshl.i64(i64 %v1474, i64 %v1474, i64 7)
  %v1478 = mul i64 %v1477, 6364136223846793005
  %v1479 = xor i64 %v1478, %v1476
  %v1480 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 58), align 4
  %v1481 = zext i32 %v1480 to i64
  %v1482 = call i64 @llvm.fshl.i64(i64 %v1479, i64 %v1479, i64 7)
  %v1483 = mul i64 %v1482, 6364136223846793005
  %v1484 = xor i64 %v1483, %v1481
  %v1485 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 59), align 4
  %v1486 = zext i32 %v1485 to i64
  %v1487 = call i64 @llvm.fshl.i64(i64 %v1484, i64 %v1484, i64 7)
  %v1488 = mul i64 %v1487, 6364136223846793005
  %v1489 = xor i64 %v1488, %v1486
  %v1490 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 60), align 4
  %v1491 = zext i32 %v1490 to i64
  %v1492 = call i64 @llvm.fshl.i64(i64 %v1489, i64 %v1489, i64 7)
  %v1493 = mul i64 %v1492, 6364136223846793005
  %v1494 = xor i64 %v1493, %v1491
  %v1495 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 61), align 4
  %v1496 = zext i32 %v1495 to i64
  %v1497 = call i64 @llvm.fshl.i64(i64 %v1494, i64 %v1494, i64 7)
  %v1498 = mul i64 %v1497, 6364136223846793005
  %v1499 = xor i64 %v1498, %v1496
  %v1500 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 62), align 4
  %v1501 = zext i32 %v1500 to i64
  %v1502 = call i64 @llvm.fshl.i64(i64 %v1499, i64 %v1499, i64 7)
  %v1503 = mul i64 %v1502, 6364136223846793005
  %v1504 = xor i64 %v1503, %v1501
  %v1505 = load i32, ptr getelementptr inbounds ([64 x i32], ptr @g2, i64 0, i64 63), align 4
  %v1506 = zext i32 %v1505 to i64
  %v1507 = call i64 @llvm.fshl.i64(i64 %v1504, i64 %v1504, i64 7)
  %v1508 = mul i64 %v1507, 6364136223846793005
  %v1509 = xor i64 %v1508, %v1506
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1509)
  %v1510 = load i1, ptr @g3, align 1
  %v1511 = sext i1 %v1510 to i64
  %v1512 = call i64 @llvm.fshl.i64(i64 %v1509, i64 %v1509, i64 7)
  %v1513 = mul i64 %v1512, 6364136223846793005
  %v1514 = xor i64 %v1513, %v1511
  %v1515 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 1), align 1
  %v1516 = sext i1 %v1515 to i64
  %v1517 = call i64 @llvm.fshl.i64(i64 %v1514, i64 %v1514, i64 7)
  %v1518 = mul i64 %v1517, 6364136223846793005
  %v1519 = xor i64 %v1518, %v1516
  %v1520 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 2), align 1
  %v1521 = sext i1 %v1520 to i64
  %v1522 = call i64 @llvm.fshl.i64(i64 %v1519, i64 %v1519, i64 7)
  %v1523 = mul i64 %v1522, 6364136223846793005
  %v1524 = xor i64 %v1523, %v1521
  %v1525 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 3), align 1
  %v1526 = sext i1 %v1525 to i64
  %v1527 = call i64 @llvm.fshl.i64(i64 %v1524, i64 %v1524, i64 7)
  %v1528 = mul i64 %v1527, 6364136223846793005
  %v1529 = xor i64 %v1528, %v1526
  %v1530 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 4), align 1
  %v1531 = sext i1 %v1530 to i64
  %v1532 = call i64 @llvm.fshl.i64(i64 %v1529, i64 %v1529, i64 7)
  %v1533 = mul i64 %v1532, 6364136223846793005
  %v1534 = xor i64 %v1533, %v1531
  %v1535 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 5), align 1
  %v1536 = sext i1 %v1535 to i64
  %v1537 = call i64 @llvm.fshl.i64(i64 %v1534, i64 %v1534, i64 7)
  %v1538 = mul i64 %v1537, 6364136223846793005
  %v1539 = xor i64 %v1538, %v1536
  %v1540 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 6), align 1
  %v1541 = sext i1 %v1540 to i64
  %v1542 = call i64 @llvm.fshl.i64(i64 %v1539, i64 %v1539, i64 7)
  %v1543 = mul i64 %v1542, 6364136223846793005
  %v1544 = xor i64 %v1543, %v1541
  %v1545 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g3, i64 0, i64 7), align 1
  %v1546 = sext i1 %v1545 to i64
  %v1547 = call i64 @llvm.fshl.i64(i64 %v1544, i64 %v1544, i64 7)
  %v1548 = mul i64 %v1547, 6364136223846793005
  %v1549 = xor i64 %v1548, %v1546
  %10 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1549)
  %v1550 = load double, ptr @g4, align 8
  %v1551 = fcmp uno double %v1550, %v1550
  %v1552 = select i1 %v1551, double 1.000000e+00, double %v1550
  %v1553 = bitcast double %v1552 to i64
  %v1554 = call i64 @llvm.fshl.i64(i64 %v1549, i64 %v1549, i64 7)
  %v1555 = mul i64 %v1554, 6364136223846793005
  %v1556 = xor i64 %v1555, %v1553
  %v1557 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 1), align 8
  %v1558 = fcmp uno double %v1557, %v1557
  %v1559 = select i1 %v1558, double 1.000000e+00, double %v1557
  %v1560 = bitcast double %v1559 to i64
  %v1561 = call i64 @llvm.fshl.i64(i64 %v1556, i64 %v1556, i64 7)
  %v1562 = mul i64 %v1561, 6364136223846793005
  %v1563 = xor i64 %v1562, %v1560
  %v1564 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 2), align 8
  %v1565 = fcmp uno double %v1564, %v1564
  %v1566 = select i1 %v1565, double 1.000000e+00, double %v1564
  %v1567 = bitcast double %v1566 to i64
  %v1568 = call i64 @llvm.fshl.i64(i64 %v1563, i64 %v1563, i64 7)
  %v1569 = mul i64 %v1568, 6364136223846793005
  %v1570 = xor i64 %v1569, %v1567
  %v1571 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 3), align 8
  %v1572 = fcmp uno double %v1571, %v1571
  %v1573 = select i1 %v1572, double 1.000000e+00, double %v1571
  %v1574 = bitcast double %v1573 to i64
  %v1575 = call i64 @llvm.fshl.i64(i64 %v1570, i64 %v1570, i64 7)
  %v1576 = mul i64 %v1575, 6364136223846793005
  %v1577 = xor i64 %v1576, %v1574
  %v1578 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 4), align 8
  %v1579 = fcmp uno double %v1578, %v1578
  %v1580 = select i1 %v1579, double 1.000000e+00, double %v1578
  %v1581 = bitcast double %v1580 to i64
  %v1582 = call i64 @llvm.fshl.i64(i64 %v1577, i64 %v1577, i64 7)
  %v1583 = mul i64 %v1582, 6364136223846793005
  %v1584 = xor i64 %v1583, %v1581
  %v1585 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 5), align 8
  %v1586 = fcmp uno double %v1585, %v1585
  %v1587 = select i1 %v1586, double 1.000000e+00, double %v1585
  %v1588 = bitcast double %v1587 to i64
  %v1589 = call i64 @llvm.fshl.i64(i64 %v1584, i64 %v1584, i64 7)
  %v1590 = mul i64 %v1589, 6364136223846793005
  %v1591 = xor i64 %v1590, %v1588
  %v1592 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 6), align 8
  %v1593 = fcmp uno double %v1592, %v1592
  %v1594 = select i1 %v1593, double 1.000000e+00, double %v1592
  %v1595 = bitcast double %v1594 to i64
  %v1596 = call i64 @llvm.fshl.i64(i64 %v1591, i64 %v1591, i64 7)
  %v1597 = mul i64 %v1596, 6364136223846793005
  %v1598 = xor i64 %v1597, %v1595
  %v1599 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 7), align 8
  %v1600 = fcmp uno double %v1599, %v1599
  %v1601 = select i1 %v1600, double 1.000000e+00, double %v1599
  %v1602 = bitcast double %v1601 to i64
  %v1603 = call i64 @llvm.fshl.i64(i64 %v1598, i64 %v1598, i64 7)
  %v1604 = mul i64 %v1603, 6364136223846793005
  %v1605 = xor i64 %v1604, %v1602
  %v1606 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 8), align 8
  %v1607 = fcmp uno double %v1606, %v1606
  %v1608 = select i1 %v1607, double 1.000000e+00, double %v1606
  %v1609 = bitcast double %v1608 to i64
  %v1610 = call i64 @llvm.fshl.i64(i64 %v1605, i64 %v1605, i64 7)
  %v1611 = mul i64 %v1610, 6364136223846793005
  %v1612 = xor i64 %v1611, %v1609
  %v1613 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 9), align 8
  %v1614 = fcmp uno double %v1613, %v1613
  %v1615 = select i1 %v1614, double 1.000000e+00, double %v1613
  %v1616 = bitcast double %v1615 to i64
  %v1617 = call i64 @llvm.fshl.i64(i64 %v1612, i64 %v1612, i64 7)
  %v1618 = mul i64 %v1617, 6364136223846793005
  %v1619 = xor i64 %v1618, %v1616
  %v1620 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 10), align 8
  %v1621 = fcmp uno double %v1620, %v1620
  %v1622 = select i1 %v1621, double 1.000000e+00, double %v1620
  %v1623 = bitcast double %v1622 to i64
  %v1624 = call i64 @llvm.fshl.i64(i64 %v1619, i64 %v1619, i64 7)
  %v1625 = mul i64 %v1624, 6364136223846793005
  %v1626 = xor i64 %v1625, %v1623
  %v1627 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 11), align 8
  %v1628 = fcmp uno double %v1627, %v1627
  %v1629 = select i1 %v1628, double 1.000000e+00, double %v1627
  %v1630 = bitcast double %v1629 to i64
  %v1631 = call i64 @llvm.fshl.i64(i64 %v1626, i64 %v1626, i64 7)
  %v1632 = mul i64 %v1631, 6364136223846793005
  %v1633 = xor i64 %v1632, %v1630
  %v1634 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 12), align 8
  %v1635 = fcmp uno double %v1634, %v1634
  %v1636 = select i1 %v1635, double 1.000000e+00, double %v1634
  %v1637 = bitcast double %v1636 to i64
  %v1638 = call i64 @llvm.fshl.i64(i64 %v1633, i64 %v1633, i64 7)
  %v1639 = mul i64 %v1638, 6364136223846793005
  %v1640 = xor i64 %v1639, %v1637
  %v1641 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 13), align 8
  %v1642 = fcmp uno double %v1641, %v1641
  %v1643 = select i1 %v1642, double 1.000000e+00, double %v1641
  %v1644 = bitcast double %v1643 to i64
  %v1645 = call i64 @llvm.fshl.i64(i64 %v1640, i64 %v1640, i64 7)
  %v1646 = mul i64 %v1645, 6364136223846793005
  %v1647 = xor i64 %v1646, %v1644
  %v1648 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 14), align 8
  %v1649 = fcmp uno double %v1648, %v1648
  %v1650 = select i1 %v1649, double 1.000000e+00, double %v1648
  %v1651 = bitcast double %v1650 to i64
  %v1652 = call i64 @llvm.fshl.i64(i64 %v1647, i64 %v1647, i64 7)
  %v1653 = mul i64 %v1652, 6364136223846793005
  %v1654 = xor i64 %v1653, %v1651
  %v1655 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 15), align 8
  %v1656 = fcmp uno double %v1655, %v1655
  %v1657 = select i1 %v1656, double 1.000000e+00, double %v1655
  %v1658 = bitcast double %v1657 to i64
  %v1659 = call i64 @llvm.fshl.i64(i64 %v1654, i64 %v1654, i64 7)
  %v1660 = mul i64 %v1659, 6364136223846793005
  %v1661 = xor i64 %v1660, %v1658
  %v1662 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 16), align 8
  %v1663 = fcmp uno double %v1662, %v1662
  %v1664 = select i1 %v1663, double 1.000000e+00, double %v1662
  %v1665 = bitcast double %v1664 to i64
  %v1666 = call i64 @llvm.fshl.i64(i64 %v1661, i64 %v1661, i64 7)
  %v1667 = mul i64 %v1666, 6364136223846793005
  %v1668 = xor i64 %v1667, %v1665
  %v1669 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 17), align 8
  %v1670 = fcmp uno double %v1669, %v1669
  %v1671 = select i1 %v1670, double 1.000000e+00, double %v1669
  %v1672 = bitcast double %v1671 to i64
  %v1673 = call i64 @llvm.fshl.i64(i64 %v1668, i64 %v1668, i64 7)
  %v1674 = mul i64 %v1673, 6364136223846793005
  %v1675 = xor i64 %v1674, %v1672
  %v1676 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 18), align 8
  %v1677 = fcmp uno double %v1676, %v1676
  %v1678 = select i1 %v1677, double 1.000000e+00, double %v1676
  %v1679 = bitcast double %v1678 to i64
  %v1680 = call i64 @llvm.fshl.i64(i64 %v1675, i64 %v1675, i64 7)
  %v1681 = mul i64 %v1680, 6364136223846793005
  %v1682 = xor i64 %v1681, %v1679
  %v1683 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 19), align 8
  %v1684 = fcmp uno double %v1683, %v1683
  %v1685 = select i1 %v1684, double 1.000000e+00, double %v1683
  %v1686 = bitcast double %v1685 to i64
  %v1687 = call i64 @llvm.fshl.i64(i64 %v1682, i64 %v1682, i64 7)
  %v1688 = mul i64 %v1687, 6364136223846793005
  %v1689 = xor i64 %v1688, %v1686
  %v1690 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 20), align 8
  %v1691 = fcmp uno double %v1690, %v1690
  %v1692 = select i1 %v1691, double 1.000000e+00, double %v1690
  %v1693 = bitcast double %v1692 to i64
  %v1694 = call i64 @llvm.fshl.i64(i64 %v1689, i64 %v1689, i64 7)
  %v1695 = mul i64 %v1694, 6364136223846793005
  %v1696 = xor i64 %v1695, %v1693
  %v1697 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 21), align 8
  %v1698 = fcmp uno double %v1697, %v1697
  %v1699 = select i1 %v1698, double 1.000000e+00, double %v1697
  %v1700 = bitcast double %v1699 to i64
  %v1701 = call i64 @llvm.fshl.i64(i64 %v1696, i64 %v1696, i64 7)
  %v1702 = mul i64 %v1701, 6364136223846793005
  %v1703 = xor i64 %v1702, %v1700
  %v1704 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 22), align 8
  %v1705 = fcmp uno double %v1704, %v1704
  %v1706 = select i1 %v1705, double 1.000000e+00, double %v1704
  %v1707 = bitcast double %v1706 to i64
  %v1708 = call i64 @llvm.fshl.i64(i64 %v1703, i64 %v1703, i64 7)
  %v1709 = mul i64 %v1708, 6364136223846793005
  %v1710 = xor i64 %v1709, %v1707
  %v1711 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 23), align 8
  %v1712 = fcmp uno double %v1711, %v1711
  %v1713 = select i1 %v1712, double 1.000000e+00, double %v1711
  %v1714 = bitcast double %v1713 to i64
  %v1715 = call i64 @llvm.fshl.i64(i64 %v1710, i64 %v1710, i64 7)
  %v1716 = mul i64 %v1715, 6364136223846793005
  %v1717 = xor i64 %v1716, %v1714
  %v1718 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 24), align 8
  %v1719 = fcmp uno double %v1718, %v1718
  %v1720 = select i1 %v1719, double 1.000000e+00, double %v1718
  %v1721 = bitcast double %v1720 to i64
  %v1722 = call i64 @llvm.fshl.i64(i64 %v1717, i64 %v1717, i64 7)
  %v1723 = mul i64 %v1722, 6364136223846793005
  %v1724 = xor i64 %v1723, %v1721
  %v1725 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 25), align 8
  %v1726 = fcmp uno double %v1725, %v1725
  %v1727 = select i1 %v1726, double 1.000000e+00, double %v1725
  %v1728 = bitcast double %v1727 to i64
  %v1729 = call i64 @llvm.fshl.i64(i64 %v1724, i64 %v1724, i64 7)
  %v1730 = mul i64 %v1729, 6364136223846793005
  %v1731 = xor i64 %v1730, %v1728
  %v1732 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 26), align 8
  %v1733 = fcmp uno double %v1732, %v1732
  %v1734 = select i1 %v1733, double 1.000000e+00, double %v1732
  %v1735 = bitcast double %v1734 to i64
  %v1736 = call i64 @llvm.fshl.i64(i64 %v1731, i64 %v1731, i64 7)
  %v1737 = mul i64 %v1736, 6364136223846793005
  %v1738 = xor i64 %v1737, %v1735
  %v1739 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 27), align 8
  %v1740 = fcmp uno double %v1739, %v1739
  %v1741 = select i1 %v1740, double 1.000000e+00, double %v1739
  %v1742 = bitcast double %v1741 to i64
  %v1743 = call i64 @llvm.fshl.i64(i64 %v1738, i64 %v1738, i64 7)
  %v1744 = mul i64 %v1743, 6364136223846793005
  %v1745 = xor i64 %v1744, %v1742
  %v1746 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 28), align 8
  %v1747 = fcmp uno double %v1746, %v1746
  %v1748 = select i1 %v1747, double 1.000000e+00, double %v1746
  %v1749 = bitcast double %v1748 to i64
  %v1750 = call i64 @llvm.fshl.i64(i64 %v1745, i64 %v1745, i64 7)
  %v1751 = mul i64 %v1750, 6364136223846793005
  %v1752 = xor i64 %v1751, %v1749
  %v1753 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 29), align 8
  %v1754 = fcmp uno double %v1753, %v1753
  %v1755 = select i1 %v1754, double 1.000000e+00, double %v1753
  %v1756 = bitcast double %v1755 to i64
  %v1757 = call i64 @llvm.fshl.i64(i64 %v1752, i64 %v1752, i64 7)
  %v1758 = mul i64 %v1757, 6364136223846793005
  %v1759 = xor i64 %v1758, %v1756
  %v1760 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 30), align 8
  %v1761 = fcmp uno double %v1760, %v1760
  %v1762 = select i1 %v1761, double 1.000000e+00, double %v1760
  %v1763 = bitcast double %v1762 to i64
  %v1764 = call i64 @llvm.fshl.i64(i64 %v1759, i64 %v1759, i64 7)
  %v1765 = mul i64 %v1764, 6364136223846793005
  %v1766 = xor i64 %v1765, %v1763
  %v1767 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 31), align 8
  %v1768 = fcmp uno double %v1767, %v1767
  %v1769 = select i1 %v1768, double 1.000000e+00, double %v1767
  %v1770 = bitcast double %v1769 to i64
  %v1771 = call i64 @llvm.fshl.i64(i64 %v1766, i64 %v1766, i64 7)
  %v1772 = mul i64 %v1771, 6364136223846793005
  %v1773 = xor i64 %v1772, %v1770
  %v1774 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 32), align 8
  %v1775 = fcmp uno double %v1774, %v1774
  %v1776 = select i1 %v1775, double 1.000000e+00, double %v1774
  %v1777 = bitcast double %v1776 to i64
  %v1778 = call i64 @llvm.fshl.i64(i64 %v1773, i64 %v1773, i64 7)
  %v1779 = mul i64 %v1778, 6364136223846793005
  %v1780 = xor i64 %v1779, %v1777
  %v1781 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 33), align 8
  %v1782 = fcmp uno double %v1781, %v1781
  %v1783 = select i1 %v1782, double 1.000000e+00, double %v1781
  %v1784 = bitcast double %v1783 to i64
  %v1785 = call i64 @llvm.fshl.i64(i64 %v1780, i64 %v1780, i64 7)
  %v1786 = mul i64 %v1785, 6364136223846793005
  %v1787 = xor i64 %v1786, %v1784
  %v1788 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 34), align 8
  %v1789 = fcmp uno double %v1788, %v1788
  %v1790 = select i1 %v1789, double 1.000000e+00, double %v1788
  %v1791 = bitcast double %v1790 to i64
  %v1792 = call i64 @llvm.fshl.i64(i64 %v1787, i64 %v1787, i64 7)
  %v1793 = mul i64 %v1792, 6364136223846793005
  %v1794 = xor i64 %v1793, %v1791
  %v1795 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 35), align 8
  %v1796 = fcmp uno double %v1795, %v1795
  %v1797 = select i1 %v1796, double 1.000000e+00, double %v1795
  %v1798 = bitcast double %v1797 to i64
  %v1799 = call i64 @llvm.fshl.i64(i64 %v1794, i64 %v1794, i64 7)
  %v1800 = mul i64 %v1799, 6364136223846793005
  %v1801 = xor i64 %v1800, %v1798
  %v1802 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 36), align 8
  %v1803 = fcmp uno double %v1802, %v1802
  %v1804 = select i1 %v1803, double 1.000000e+00, double %v1802
  %v1805 = bitcast double %v1804 to i64
  %v1806 = call i64 @llvm.fshl.i64(i64 %v1801, i64 %v1801, i64 7)
  %v1807 = mul i64 %v1806, 6364136223846793005
  %v1808 = xor i64 %v1807, %v1805
  %v1809 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 37), align 8
  %v1810 = fcmp uno double %v1809, %v1809
  %v1811 = select i1 %v1810, double 1.000000e+00, double %v1809
  %v1812 = bitcast double %v1811 to i64
  %v1813 = call i64 @llvm.fshl.i64(i64 %v1808, i64 %v1808, i64 7)
  %v1814 = mul i64 %v1813, 6364136223846793005
  %v1815 = xor i64 %v1814, %v1812
  %v1816 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 38), align 8
  %v1817 = fcmp uno double %v1816, %v1816
  %v1818 = select i1 %v1817, double 1.000000e+00, double %v1816
  %v1819 = bitcast double %v1818 to i64
  %v1820 = call i64 @llvm.fshl.i64(i64 %v1815, i64 %v1815, i64 7)
  %v1821 = mul i64 %v1820, 6364136223846793005
  %v1822 = xor i64 %v1821, %v1819
  %v1823 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 39), align 8
  %v1824 = fcmp uno double %v1823, %v1823
  %v1825 = select i1 %v1824, double 1.000000e+00, double %v1823
  %v1826 = bitcast double %v1825 to i64
  %v1827 = call i64 @llvm.fshl.i64(i64 %v1822, i64 %v1822, i64 7)
  %v1828 = mul i64 %v1827, 6364136223846793005
  %v1829 = xor i64 %v1828, %v1826
  %v1830 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 40), align 8
  %v1831 = fcmp uno double %v1830, %v1830
  %v1832 = select i1 %v1831, double 1.000000e+00, double %v1830
  %v1833 = bitcast double %v1832 to i64
  %v1834 = call i64 @llvm.fshl.i64(i64 %v1829, i64 %v1829, i64 7)
  %v1835 = mul i64 %v1834, 6364136223846793005
  %v1836 = xor i64 %v1835, %v1833
  %v1837 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 41), align 8
  %v1838 = fcmp uno double %v1837, %v1837
  %v1839 = select i1 %v1838, double 1.000000e+00, double %v1837
  %v1840 = bitcast double %v1839 to i64
  %v1841 = call i64 @llvm.fshl.i64(i64 %v1836, i64 %v1836, i64 7)
  %v1842 = mul i64 %v1841, 6364136223846793005
  %v1843 = xor i64 %v1842, %v1840
  %v1844 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 42), align 8
  %v1845 = fcmp uno double %v1844, %v1844
  %v1846 = select i1 %v1845, double 1.000000e+00, double %v1844
  %v1847 = bitcast double %v1846 to i64
  %v1848 = call i64 @llvm.fshl.i64(i64 %v1843, i64 %v1843, i64 7)
  %v1849 = mul i64 %v1848, 6364136223846793005
  %v1850 = xor i64 %v1849, %v1847
  %v1851 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 43), align 8
  %v1852 = fcmp uno double %v1851, %v1851
  %v1853 = select i1 %v1852, double 1.000000e+00, double %v1851
  %v1854 = bitcast double %v1853 to i64
  %v1855 = call i64 @llvm.fshl.i64(i64 %v1850, i64 %v1850, i64 7)
  %v1856 = mul i64 %v1855, 6364136223846793005
  %v1857 = xor i64 %v1856, %v1854
  %v1858 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 44), align 8
  %v1859 = fcmp uno double %v1858, %v1858
  %v1860 = select i1 %v1859, double 1.000000e+00, double %v1858
  %v1861 = bitcast double %v1860 to i64
  %v1862 = call i64 @llvm.fshl.i64(i64 %v1857, i64 %v1857, i64 7)
  %v1863 = mul i64 %v1862, 6364136223846793005
  %v1864 = xor i64 %v1863, %v1861
  %v1865 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 45), align 8
  %v1866 = fcmp uno double %v1865, %v1865
  %v1867 = select i1 %v1866, double 1.000000e+00, double %v1865
  %v1868 = bitcast double %v1867 to i64
  %v1869 = call i64 @llvm.fshl.i64(i64 %v1864, i64 %v1864, i64 7)
  %v1870 = mul i64 %v1869, 6364136223846793005
  %v1871 = xor i64 %v1870, %v1868
  %v1872 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 46), align 8
  %v1873 = fcmp uno double %v1872, %v1872
  %v1874 = select i1 %v1873, double 1.000000e+00, double %v1872
  %v1875 = bitcast double %v1874 to i64
  %v1876 = call i64 @llvm.fshl.i64(i64 %v1871, i64 %v1871, i64 7)
  %v1877 = mul i64 %v1876, 6364136223846793005
  %v1878 = xor i64 %v1877, %v1875
  %v1879 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 47), align 8
  %v1880 = fcmp uno double %v1879, %v1879
  %v1881 = select i1 %v1880, double 1.000000e+00, double %v1879
  %v1882 = bitcast double %v1881 to i64
  %v1883 = call i64 @llvm.fshl.i64(i64 %v1878, i64 %v1878, i64 7)
  %v1884 = mul i64 %v1883, 6364136223846793005
  %v1885 = xor i64 %v1884, %v1882
  %v1886 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 48), align 8
  %v1887 = fcmp uno double %v1886, %v1886
  %v1888 = select i1 %v1887, double 1.000000e+00, double %v1886
  %v1889 = bitcast double %v1888 to i64
  %v1890 = call i64 @llvm.fshl.i64(i64 %v1885, i64 %v1885, i64 7)
  %v1891 = mul i64 %v1890, 6364136223846793005
  %v1892 = xor i64 %v1891, %v1889
  %v1893 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 49), align 8
  %v1894 = fcmp uno double %v1893, %v1893
  %v1895 = select i1 %v1894, double 1.000000e+00, double %v1893
  %v1896 = bitcast double %v1895 to i64
  %v1897 = call i64 @llvm.fshl.i64(i64 %v1892, i64 %v1892, i64 7)
  %v1898 = mul i64 %v1897, 6364136223846793005
  %v1899 = xor i64 %v1898, %v1896
  %v1900 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 50), align 8
  %v1901 = fcmp uno double %v1900, %v1900
  %v1902 = select i1 %v1901, double 1.000000e+00, double %v1900
  %v1903 = bitcast double %v1902 to i64
  %v1904 = call i64 @llvm.fshl.i64(i64 %v1899, i64 %v1899, i64 7)
  %v1905 = mul i64 %v1904, 6364136223846793005
  %v1906 = xor i64 %v1905, %v1903
  %v1907 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 51), align 8
  %v1908 = fcmp uno double %v1907, %v1907
  %v1909 = select i1 %v1908, double 1.000000e+00, double %v1907
  %v1910 = bitcast double %v1909 to i64
  %v1911 = call i64 @llvm.fshl.i64(i64 %v1906, i64 %v1906, i64 7)
  %v1912 = mul i64 %v1911, 6364136223846793005
  %v1913 = xor i64 %v1912, %v1910
  %v1914 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 52), align 8
  %v1915 = fcmp uno double %v1914, %v1914
  %v1916 = select i1 %v1915, double 1.000000e+00, double %v1914
  %v1917 = bitcast double %v1916 to i64
  %v1918 = call i64 @llvm.fshl.i64(i64 %v1913, i64 %v1913, i64 7)
  %v1919 = mul i64 %v1918, 6364136223846793005
  %v1920 = xor i64 %v1919, %v1917
  %v1921 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 53), align 8
  %v1922 = fcmp uno double %v1921, %v1921
  %v1923 = select i1 %v1922, double 1.000000e+00, double %v1921
  %v1924 = bitcast double %v1923 to i64
  %v1925 = call i64 @llvm.fshl.i64(i64 %v1920, i64 %v1920, i64 7)
  %v1926 = mul i64 %v1925, 6364136223846793005
  %v1927 = xor i64 %v1926, %v1924
  %v1928 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 54), align 8
  %v1929 = fcmp uno double %v1928, %v1928
  %v1930 = select i1 %v1929, double 1.000000e+00, double %v1928
  %v1931 = bitcast double %v1930 to i64
  %v1932 = call i64 @llvm.fshl.i64(i64 %v1927, i64 %v1927, i64 7)
  %v1933 = mul i64 %v1932, 6364136223846793005
  %v1934 = xor i64 %v1933, %v1931
  %v1935 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 55), align 8
  %v1936 = fcmp uno double %v1935, %v1935
  %v1937 = select i1 %v1936, double 1.000000e+00, double %v1935
  %v1938 = bitcast double %v1937 to i64
  %v1939 = call i64 @llvm.fshl.i64(i64 %v1934, i64 %v1934, i64 7)
  %v1940 = mul i64 %v1939, 6364136223846793005
  %v1941 = xor i64 %v1940, %v1938
  %v1942 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 56), align 8
  %v1943 = fcmp uno double %v1942, %v1942
  %v1944 = select i1 %v1943, double 1.000000e+00, double %v1942
  %v1945 = bitcast double %v1944 to i64
  %v1946 = call i64 @llvm.fshl.i64(i64 %v1941, i64 %v1941, i64 7)
  %v1947 = mul i64 %v1946, 6364136223846793005
  %v1948 = xor i64 %v1947, %v1945
  %v1949 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 57), align 8
  %v1950 = fcmp uno double %v1949, %v1949
  %v1951 = select i1 %v1950, double 1.000000e+00, double %v1949
  %v1952 = bitcast double %v1951 to i64
  %v1953 = call i64 @llvm.fshl.i64(i64 %v1948, i64 %v1948, i64 7)
  %v1954 = mul i64 %v1953, 6364136223846793005
  %v1955 = xor i64 %v1954, %v1952
  %v1956 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 58), align 8
  %v1957 = fcmp uno double %v1956, %v1956
  %v1958 = select i1 %v1957, double 1.000000e+00, double %v1956
  %v1959 = bitcast double %v1958 to i64
  %v1960 = call i64 @llvm.fshl.i64(i64 %v1955, i64 %v1955, i64 7)
  %v1961 = mul i64 %v1960, 6364136223846793005
  %v1962 = xor i64 %v1961, %v1959
  %v1963 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 59), align 8
  %v1964 = fcmp uno double %v1963, %v1963
  %v1965 = select i1 %v1964, double 1.000000e+00, double %v1963
  %v1966 = bitcast double %v1965 to i64
  %v1967 = call i64 @llvm.fshl.i64(i64 %v1962, i64 %v1962, i64 7)
  %v1968 = mul i64 %v1967, 6364136223846793005
  %v1969 = xor i64 %v1968, %v1966
  %v1970 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 60), align 8
  %v1971 = fcmp uno double %v1970, %v1970
  %v1972 = select i1 %v1971, double 1.000000e+00, double %v1970
  %v1973 = bitcast double %v1972 to i64
  %v1974 = call i64 @llvm.fshl.i64(i64 %v1969, i64 %v1969, i64 7)
  %v1975 = mul i64 %v1974, 6364136223846793005
  %v1976 = xor i64 %v1975, %v1973
  %v1977 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 61), align 8
  %v1978 = fcmp uno double %v1977, %v1977
  %v1979 = select i1 %v1978, double 1.000000e+00, double %v1977
  %v1980 = bitcast double %v1979 to i64
  %v1981 = call i64 @llvm.fshl.i64(i64 %v1976, i64 %v1976, i64 7)
  %v1982 = mul i64 %v1981, 6364136223846793005
  %v1983 = xor i64 %v1982, %v1980
  %v1984 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 62), align 8
  %v1985 = fcmp uno double %v1984, %v1984
  %v1986 = select i1 %v1985, double 1.000000e+00, double %v1984
  %v1987 = bitcast double %v1986 to i64
  %v1988 = call i64 @llvm.fshl.i64(i64 %v1983, i64 %v1983, i64 7)
  %v1989 = mul i64 %v1988, 6364136223846793005
  %v1990 = xor i64 %v1989, %v1987
  %v1991 = load double, ptr getelementptr inbounds ([64 x double], ptr @g4, i64 0, i64 63), align 8
  %v1992 = fcmp uno double %v1991, %v1991
  %v1993 = select i1 %v1992, double 1.000000e+00, double %v1991
  %v1994 = bitcast double %v1993 to i64
  %v1995 = call i64 @llvm.fshl.i64(i64 %v1990, i64 %v1990, i64 7)
  %v1996 = mul i64 %v1995, 6364136223846793005
  %v1997 = xor i64 %v1996, %v1994
  %11 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1997)
  %v1998 = load double, ptr @g5, align 8
  %v1999 = fcmp uno double %v1998, %v1998
  %v2000 = select i1 %v1999, double 1.000000e+00, double %v1998
  %v2001 = bitcast double %v2000 to i64
  %v2002 = call i64 @llvm.fshl.i64(i64 %v1997, i64 %v1997, i64 7)
  %v2003 = mul i64 %v2002, 6364136223846793005
  %v2004 = xor i64 %v2003, %v2001
  %v2005 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 1), align 8
  %v2006 = fcmp uno double %v2005, %v2005
  %v2007 = select i1 %v2006, double 1.000000e+00, double %v2005
  %v2008 = bitcast double %v2007 to i64
  %v2009 = call i64 @llvm.fshl.i64(i64 %v2004, i64 %v2004, i64 7)
  %v2010 = mul i64 %v2009, 6364136223846793005
  %v2011 = xor i64 %v2010, %v2008
  %v2012 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 2), align 8
  %v2013 = fcmp uno double %v2012, %v2012
  %v2014 = select i1 %v2013, double 1.000000e+00, double %v2012
  %v2015 = bitcast double %v2014 to i64
  %v2016 = call i64 @llvm.fshl.i64(i64 %v2011, i64 %v2011, i64 7)
  %v2017 = mul i64 %v2016, 6364136223846793005
  %v2018 = xor i64 %v2017, %v2015
  %v2019 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 3), align 8
  %v2020 = fcmp uno double %v2019, %v2019
  %v2021 = select i1 %v2020, double 1.000000e+00, double %v2019
  %v2022 = bitcast double %v2021 to i64
  %v2023 = call i64 @llvm.fshl.i64(i64 %v2018, i64 %v2018, i64 7)
  %v2024 = mul i64 %v2023, 6364136223846793005
  %v2025 = xor i64 %v2024, %v2022
  %v2026 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 4), align 8
  %v2027 = fcmp uno double %v2026, %v2026
  %v2028 = select i1 %v2027, double 1.000000e+00, double %v2026
  %v2029 = bitcast double %v2028 to i64
  %v2030 = call i64 @llvm.fshl.i64(i64 %v2025, i64 %v2025, i64 7)
  %v2031 = mul i64 %v2030, 6364136223846793005
  %v2032 = xor i64 %v2031, %v2029
  %v2033 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 5), align 8
  %v2034 = fcmp uno double %v2033, %v2033
  %v2035 = select i1 %v2034, double 1.000000e+00, double %v2033
  %v2036 = bitcast double %v2035 to i64
  %v2037 = call i64 @llvm.fshl.i64(i64 %v2032, i64 %v2032, i64 7)
  %v2038 = mul i64 %v2037, 6364136223846793005
  %v2039 = xor i64 %v2038, %v2036
  %v2040 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 6), align 8
  %v2041 = fcmp uno double %v2040, %v2040
  %v2042 = select i1 %v2041, double 1.000000e+00, double %v2040
  %v2043 = bitcast double %v2042 to i64
  %v2044 = call i64 @llvm.fshl.i64(i64 %v2039, i64 %v2039, i64 7)
  %v2045 = mul i64 %v2044, 6364136223846793005
  %v2046 = xor i64 %v2045, %v2043
  %v2047 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 7), align 8
  %v2048 = fcmp uno double %v2047, %v2047
  %v2049 = select i1 %v2048, double 1.000000e+00, double %v2047
  %v2050 = bitcast double %v2049 to i64
  %v2051 = call i64 @llvm.fshl.i64(i64 %v2046, i64 %v2046, i64 7)
  %v2052 = mul i64 %v2051, 6364136223846793005
  %v2053 = xor i64 %v2052, %v2050
  %v2054 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 8), align 8
  %v2055 = fcmp uno double %v2054, %v2054
  %v2056 = select i1 %v2055, double 1.000000e+00, double %v2054
  %v2057 = bitcast double %v2056 to i64
  %v2058 = call i64 @llvm.fshl.i64(i64 %v2053, i64 %v2053, i64 7)
  %v2059 = mul i64 %v2058, 6364136223846793005
  %v2060 = xor i64 %v2059, %v2057
  %v2061 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 9), align 8
  %v2062 = fcmp uno double %v2061, %v2061
  %v2063 = select i1 %v2062, double 1.000000e+00, double %v2061
  %v2064 = bitcast double %v2063 to i64
  %v2065 = call i64 @llvm.fshl.i64(i64 %v2060, i64 %v2060, i64 7)
  %v2066 = mul i64 %v2065, 6364136223846793005
  %v2067 = xor i64 %v2066, %v2064
  %v2068 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 10), align 8
  %v2069 = fcmp uno double %v2068, %v2068
  %v2070 = select i1 %v2069, double 1.000000e+00, double %v2068
  %v2071 = bitcast double %v2070 to i64
  %v2072 = call i64 @llvm.fshl.i64(i64 %v2067, i64 %v2067, i64 7)
  %v2073 = mul i64 %v2072, 6364136223846793005
  %v2074 = xor i64 %v2073, %v2071
  %v2075 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 11), align 8
  %v2076 = fcmp uno double %v2075, %v2075
  %v2077 = select i1 %v2076, double 1.000000e+00, double %v2075
  %v2078 = bitcast double %v2077 to i64
  %v2079 = call i64 @llvm.fshl.i64(i64 %v2074, i64 %v2074, i64 7)
  %v2080 = mul i64 %v2079, 6364136223846793005
  %v2081 = xor i64 %v2080, %v2078
  %v2082 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 12), align 8
  %v2083 = fcmp uno double %v2082, %v2082
  %v2084 = select i1 %v2083, double 1.000000e+00, double %v2082
  %v2085 = bitcast double %v2084 to i64
  %v2086 = call i64 @llvm.fshl.i64(i64 %v2081, i64 %v2081, i64 7)
  %v2087 = mul i64 %v2086, 6364136223846793005
  %v2088 = xor i64 %v2087, %v2085
  %v2089 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 13), align 8
  %v2090 = fcmp uno double %v2089, %v2089
  %v2091 = select i1 %v2090, double 1.000000e+00, double %v2089
  %v2092 = bitcast double %v2091 to i64
  %v2093 = call i64 @llvm.fshl.i64(i64 %v2088, i64 %v2088, i64 7)
  %v2094 = mul i64 %v2093, 6364136223846793005
  %v2095 = xor i64 %v2094, %v2092
  %v2096 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 14), align 8
  %v2097 = fcmp uno double %v2096, %v2096
  %v2098 = select i1 %v2097, double 1.000000e+00, double %v2096
  %v2099 = bitcast double %v2098 to i64
  %v2100 = call i64 @llvm.fshl.i64(i64 %v2095, i64 %v2095, i64 7)
  %v2101 = mul i64 %v2100, 6364136223846793005
  %v2102 = xor i64 %v2101, %v2099
  %v2103 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 15), align 8
  %v2104 = fcmp uno double %v2103, %v2103
  %v2105 = select i1 %v2104, double 1.000000e+00, double %v2103
  %v2106 = bitcast double %v2105 to i64
  %v2107 = call i64 @llvm.fshl.i64(i64 %v2102, i64 %v2102, i64 7)
  %v2108 = mul i64 %v2107, 6364136223846793005
  %v2109 = xor i64 %v2108, %v2106
  %v2110 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 16), align 8
  %v2111 = fcmp uno double %v2110, %v2110
  %v2112 = select i1 %v2111, double 1.000000e+00, double %v2110
  %v2113 = bitcast double %v2112 to i64
  %v2114 = call i64 @llvm.fshl.i64(i64 %v2109, i64 %v2109, i64 7)
  %v2115 = mul i64 %v2114, 6364136223846793005
  %v2116 = xor i64 %v2115, %v2113
  %v2117 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 17), align 8
  %v2118 = fcmp uno double %v2117, %v2117
  %v2119 = select i1 %v2118, double 1.000000e+00, double %v2117
  %v2120 = bitcast double %v2119 to i64
  %v2121 = call i64 @llvm.fshl.i64(i64 %v2116, i64 %v2116, i64 7)
  %v2122 = mul i64 %v2121, 6364136223846793005
  %v2123 = xor i64 %v2122, %v2120
  %v2124 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 18), align 8
  %v2125 = fcmp uno double %v2124, %v2124
  %v2126 = select i1 %v2125, double 1.000000e+00, double %v2124
  %v2127 = bitcast double %v2126 to i64
  %v2128 = call i64 @llvm.fshl.i64(i64 %v2123, i64 %v2123, i64 7)
  %v2129 = mul i64 %v2128, 6364136223846793005
  %v2130 = xor i64 %v2129, %v2127
  %v2131 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 19), align 8
  %v2132 = fcmp uno double %v2131, %v2131
  %v2133 = select i1 %v2132, double 1.000000e+00, double %v2131
  %v2134 = bitcast double %v2133 to i64
  %v2135 = call i64 @llvm.fshl.i64(i64 %v2130, i64 %v2130, i64 7)
  %v2136 = mul i64 %v2135, 6364136223846793005
  %v2137 = xor i64 %v2136, %v2134
  %v2138 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 20), align 8
  %v2139 = fcmp uno double %v2138, %v2138
  %v2140 = select i1 %v2139, double 1.000000e+00, double %v2138
  %v2141 = bitcast double %v2140 to i64
  %v2142 = call i64 @llvm.fshl.i64(i64 %v2137, i64 %v2137, i64 7)
  %v2143 = mul i64 %v2142, 6364136223846793005
  %v2144 = xor i64 %v2143, %v2141
  %v2145 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 21), align 8
  %v2146 = fcmp uno double %v2145, %v2145
  %v2147 = select i1 %v2146, double 1.000000e+00, double %v2145
  %v2148 = bitcast double %v2147 to i64
  %v2149 = call i64 @llvm.fshl.i64(i64 %v2144, i64 %v2144, i64 7)
  %v2150 = mul i64 %v2149, 6364136223846793005
  %v2151 = xor i64 %v2150, %v2148
  %v2152 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 22), align 8
  %v2153 = fcmp uno double %v2152, %v2152
  %v2154 = select i1 %v2153, double 1.000000e+00, double %v2152
  %v2155 = bitcast double %v2154 to i64
  %v2156 = call i64 @llvm.fshl.i64(i64 %v2151, i64 %v2151, i64 7)
  %v2157 = mul i64 %v2156, 6364136223846793005
  %v2158 = xor i64 %v2157, %v2155
  %v2159 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 23), align 8
  %v2160 = fcmp uno double %v2159, %v2159
  %v2161 = select i1 %v2160, double 1.000000e+00, double %v2159
  %v2162 = bitcast double %v2161 to i64
  %v2163 = call i64 @llvm.fshl.i64(i64 %v2158, i64 %v2158, i64 7)
  %v2164 = mul i64 %v2163, 6364136223846793005
  %v2165 = xor i64 %v2164, %v2162
  %v2166 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 24), align 8
  %v2167 = fcmp uno double %v2166, %v2166
  %v2168 = select i1 %v2167, double 1.000000e+00, double %v2166
  %v2169 = bitcast double %v2168 to i64
  %v2170 = call i64 @llvm.fshl.i64(i64 %v2165, i64 %v2165, i64 7)
  %v2171 = mul i64 %v2170, 6364136223846793005
  %v2172 = xor i64 %v2171, %v2169
  %v2173 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 25), align 8
  %v2174 = fcmp uno double %v2173, %v2173
  %v2175 = select i1 %v2174, double 1.000000e+00, double %v2173
  %v2176 = bitcast double %v2175 to i64
  %v2177 = call i64 @llvm.fshl.i64(i64 %v2172, i64 %v2172, i64 7)
  %v2178 = mul i64 %v2177, 6364136223846793005
  %v2179 = xor i64 %v2178, %v2176
  %v2180 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 26), align 8
  %v2181 = fcmp uno double %v2180, %v2180
  %v2182 = select i1 %v2181, double 1.000000e+00, double %v2180
  %v2183 = bitcast double %v2182 to i64
  %v2184 = call i64 @llvm.fshl.i64(i64 %v2179, i64 %v2179, i64 7)
  %v2185 = mul i64 %v2184, 6364136223846793005
  %v2186 = xor i64 %v2185, %v2183
  %v2187 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 27), align 8
  %v2188 = fcmp uno double %v2187, %v2187
  %v2189 = select i1 %v2188, double 1.000000e+00, double %v2187
  %v2190 = bitcast double %v2189 to i64
  %v2191 = call i64 @llvm.fshl.i64(i64 %v2186, i64 %v2186, i64 7)
  %v2192 = mul i64 %v2191, 6364136223846793005
  %v2193 = xor i64 %v2192, %v2190
  %v2194 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 28), align 8
  %v2195 = fcmp uno double %v2194, %v2194
  %v2196 = select i1 %v2195, double 1.000000e+00, double %v2194
  %v2197 = bitcast double %v2196 to i64
  %v2198 = call i64 @llvm.fshl.i64(i64 %v2193, i64 %v2193, i64 7)
  %v2199 = mul i64 %v2198, 6364136223846793005
  %v2200 = xor i64 %v2199, %v2197
  %v2201 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 29), align 8
  %v2202 = fcmp uno double %v2201, %v2201
  %v2203 = select i1 %v2202, double 1.000000e+00, double %v2201
  %v2204 = bitcast double %v2203 to i64
  %v2205 = call i64 @llvm.fshl.i64(i64 %v2200, i64 %v2200, i64 7)
  %v2206 = mul i64 %v2205, 6364136223846793005
  %v2207 = xor i64 %v2206, %v2204
  %v2208 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 30), align 8
  %v2209 = fcmp uno double %v2208, %v2208
  %v2210 = select i1 %v2209, double 1.000000e+00, double %v2208
  %v2211 = bitcast double %v2210 to i64
  %v2212 = call i64 @llvm.fshl.i64(i64 %v2207, i64 %v2207, i64 7)
  %v2213 = mul i64 %v2212, 6364136223846793005
  %v2214 = xor i64 %v2213, %v2211
  %v2215 = load double, ptr getelementptr inbounds ([32 x double], ptr @g5, i64 0, i64 31), align 8
  %v2216 = fcmp uno double %v2215, %v2215
  %v2217 = select i1 %v2216, double 1.000000e+00, double %v2215
  %v2218 = bitcast double %v2217 to i64
  %v2219 = call i64 @llvm.fshl.i64(i64 %v2214, i64 %v2214, i64 7)
  %v2220 = mul i64 %v2219, 6364136223846793005
  %v2221 = xor i64 %v2220, %v2218
  %12 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v2221)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fma.f64(double, double, double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.rint.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.sqrt.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.trunc.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.ceil.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.rint.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.fshl.i1(i1, i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.umin.i1(i1, i1) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fptosi.sat.i16.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fptoui.sat.i16.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fptosi.sat.i64.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ssub.sat.i64(i64, i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.abs.i8(i8, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.ctpop.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fptosi.sat.i8.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fptoui.sat.i8.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fptoui.sat.i8.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.umin.i8(i8, i8) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.smul.with.overflow.i8(i8, i8) #2

; uselistorder directives
uselistorder ptr @printf, { 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.fabs.f64, { 2, 1, 0 }
uselistorder ptr @llvm.fma.f64, { 1, 0 }
uselistorder ptr @llvm.rint.f64, { 1, 0 }
uselistorder ptr @llvm.sqrt.f64, { 1, 0 }
uselistorder ptr @llvm.trunc.f64, { 3, 2, 1, 0 }
uselistorder ptr @llvm.rint.f32, { 1, 0 }
uselistorder ptr @llvm.fptoui.sat.i16.f32, { 1, 0 }
uselistorder ptr @llvm.bitreverse.i64, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 242, 241, 240, 239, 238, 237, 236, 235, 234, 233, 232, 231, 230, 229, 228, 227, 226, 225, 224, 223, 222, 221, 220, 219, 218, 217, 216, 215, 214, 213, 212, 211, 210, 209, 208, 207, 206, 205, 204, 203, 202, 201, 200, 199, 198, 197, 196, 195, 194, 193, 192, 191, 190, 189, 188, 187, 186, 185, 184, 183, 182, 181, 180, 179, 178, 177, 176, 175, 174, 173, 172, 171, 170, 169, 168, 167, 166, 165, 164, 163, 162, 161, 160, 159, 158, 157, 156, 155, 154, 153, 152, 151, 150, 149, 148, 147, 146, 145, 144, 143, 142, 141, 140, 139, 138, 137, 136, 135, 134, 133, 132, 131, 130, 129, 128, 127, 126, 125, 124, 123, 122, 121, 120, 119, 118, 117, 116, 115, 114, 113, 112, 111, 110, 109, 108, 107, 106, 105, 104, 103, 102, 101, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 }
uselistorder ptr @llvm.ssub.with.overflow.i32, { 1, 0 }

attributes #0 = { noinline }
attributes #1 = { alwaysinline }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
