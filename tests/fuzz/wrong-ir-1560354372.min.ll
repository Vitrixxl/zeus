; ModuleID = 'llvm-link'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [32 x i32] [i32 -1, i32 256, i32 -1, i32 -1, i32 4096, i32 2, i32 -2147483648, i32 -2147483648, i32 -1, i32 1140339198, i32 722941917, i32 268435456, i32 0, i32 -2147483648, i32 2048, i32 2, i32 -2147483648, i32 818455960, i32 -2147483648, i32 2147483647, i32 -2147483648, i32 77413253, i32 2, i32 1048576, i32 2147483647, i32 2147483647, i32 2147483647, i32 8388608, i32 2, i32 0, i32 2, i32 -2147483648]
@g1 = global [32 x i8] c"\FF\10\FF\08\02\03\D4\FFU\7F\FF\80\B3\D3@\FF\00\7F\02\7F\02B\1C\00\83\02\02\04\00\80\80\7F"
@g2 = global [32 x i64] [i64 9223372036854775807, i64 8, i64 -1, i64 70368744177664, i64 0, i64 9223372036854775807, i64 9223372036854775807, i64 0, i64 -9223372036854775808, i64 2, i64 -6241559605275833203, i64 -9223372036854775808, i64 1152419905713762075, i64 -9223372036854775808, i64 -1, i64 9223372036854775807, i64 9223372036854775807, i64 68719476736, i64 9223372036854775807, i64 -9223372036854775808, i64 -1, i64 -1, i64 9223372036854775807, i64 -9223372036854775808, i64 9223372036854775807, i64 -9223372036854775808, i64 9223372036854775807, i64 -1, i64 0, i64 9223372036854775807, i64 -9223372036854775808, i64 -8629603498915620498]
@fmt = constant [6 x i8] c"%llx\0A\00"
@g3 = global [16 x float] [float 1.000000e+00, float -1.500000e+00, float 5.000000e-01, float -7.250000e+00, float -0.000000e+00, float 1.024000e+03, float 0.000000e+00, float 1.024000e+03, float 1.024000e+03, float -1.500000e+00, float 1.000000e+00, float 1.000000e+06, float -1.500000e+00, float 1.000000e+00, float 0.000000e+00, float 5.000000e-01]

define i32 @f0() {
entry:
  %v1 = fsub double -0.000000e+00, 3.000000e+00
  %v2 = sub i33 64, 33554432
  %v3 = zext i33 %v2 to i64
  %v4 = and i64 %v3, 31
  %v5 = getelementptr inbounds i64, ptr @g2, i64 %v4
  store i64 %v3, ptr %v5, align 8
  %v6 = trunc i64 %v3 to i8
  %v7 = call i8 @llvm.bitreverse.i8(i8 %v6)
  %v8 = trunc i64 9223372036854775807 to i16
  %v9 = uitofp i16 %v8 to double
  %v10 = icmp eq i64 %v3, %v3
  %v11 = sext i8 %v6 to i128
  %v12 = icmp uge i128 5173808471406390716, %v11
  %v13 = select i1 %v12, i128 %v11, i128 %v11
  %v14 = fmul double %v1, %v9
  %v15 = and i8 %v7, %v7
  %v16 = zext i1 %v12 to i16
  %v17 = uitofp i16 %v16 to float
  %v18 = fmul float %v17, %v17
  %v19 = and i64 %v3, 15
  %v20 = getelementptr inbounds float, ptr @g3, i64 %v19
  store float %v17, ptr %v20, align 4
  %v21 = and i64 %v3, 31
  %v22 = getelementptr inbounds i8, ptr @g1, i64 %v21
  %v23 = load i8, ptr %v22, align 1
  %v24 = fmul double %v9, %v14
  %v25 = fdiv double %v9, %v1
  %v26 = sext i8 %v6 to i32
  %v27 = call i32 @llvm.abs.i32(i32 %v26, i1 false)
  %v28 = add i32 %v26, %v26
  %v29 = fsub float 1.000000e+06, %v17
  %v30 = fcmp une double 0.000000e+00, %v9
  %v31 = select i1 %v30, double %v14, double %v14
  %v32 = and i64 %v3, 31
  %v33 = getelementptr inbounds i32, ptr @g0, i64 %v32
  store i32 %v27, ptr %v33, align 4
  %v34 = and i64 %v3, 15
  %v35 = getelementptr inbounds float, ptr @g3, i64 %v34
  store float %v17, ptr %v35, align 4
  %v36 = trunc i32 %v27 to i7
  %v37 = sub i7 %v36, %v36
  %v38 = call i32 @llvm.fptosi.sat.i32.f32(float %v29)
  %v39 = fmul float %v29, %v18
  %v40 = and i64 %v3, 0
  %v41 = and i64 %v40, 31
  %v42 = getelementptr inbounds i64, ptr @g2, i64 %v41
  %v43 = load i64, ptr %v42, align 8
  %v44 = fadd double %v24, %v1
  %v45 = trunc i64 %v3 to i16
  %v46 = sitofp i16 %v45 to float
  %v47 = fcmp ule float %v29, %v29
  %v48 = lshr i64 %v40, 2
  %v49 = lshr i64 %v40, 2
  %v50 = add nuw nsw i64 %v48, %v49
  %v51 = sub nsw i64 %v48, %v49
  %v52 = and i64 %v40, 31
  %v53 = getelementptr inbounds i32, ptr @g0, i64 %v52
  store i32 %v26, ptr %v53, align 4
  %v54 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 19), align 4
  %v55 = fmul double %v31, %v1
  %v56 = and i64 2, %v43
  %v57 = mul i16 %v45, %v8
  %v58 = call i1 @llvm.fshl.i1(i1 true, i1 true, i1 %v47)
  %v59 = add i64 %v51, %v43
  %v60 = sub i64 %v56, %v51
  %v61 = fadd double %v9, %v55
  %v62 = fadd double %v55, %v61
  %v63 = fmul double %v31, %v44
  %v64 = and i64 %v56, 31
  %v65 = getelementptr inbounds i64, ptr @g2, i64 %v64
  store i64 3, ptr %v65, align 8
  %v66 = or i64 -9223372036854775808, %v60
  %v67 = sext i16 %v57 to i48
  %v68 = and i48 %v67, 31
  %v69 = lshr i48 %v67, %v68
  %v70 = call double @llvm.fabs.f64(double %v55)
  %v71 = call double @llvm.sqrt.f64(double %v70)
  ret i32 %v27
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.bitreverse.i8(i8) #0

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fptosi.sat.i32.f32(float) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.fshl.i1(i1, i1, i1) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.sqrt.f64(double) #0

define i64 @f2(float %p0, i64 %p1, double %p2) {
entry:
  %v173 = trunc i64 %p1 to i8
  %v174 = and i8 %v173, 15
  switch i8 %v174, label %b176 [
    i8 15, label %b177
    i8 7, label %b178
    i8 5, label %b177
  ]

b177:                                             ; preds = %entry, %entry
  %v179 = and i64 %p1, 31
  %v180 = getelementptr inbounds i32, ptr @g0, i64 %v179
  %v181 = trunc i64 %p1 to i32
  store i32 %v181, ptr %v180, align 4
  br label %b175

b178:                                             ; preds = %entry
  br label %b182

b182:                                             ; preds = %b190, %b178
  %i184 = phi i64 [ 0, %b178 ], [ %v193, %b190 ]
  %c185 = phi float [ %p0, %b178 ], [ %c185, %b190 ]
  %c186 = phi float [ %p0, %b178 ], [ %c185, %b190 ]
  %c187 = phi double [ %p2, %b178 ], [ %c187, %b190 ]
  %v188 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 21), align 1
  %v189 = trunc i64 %i184 to i1
  br i1 %v189, label %b183, label %b190

b190:                                             ; preds = %b182
  %v191 = call i64 @llvm.ssub.sat.i64(i64 9223372036854775807, i64 %i184)
  %v192 = and i64 %i184, %v191
  %v193 = add i64 %i184, 3
  %v194 = icmp ne i64 %v193, 30
  br i1 %v194, label %b182, label %b183

b183:                                             ; preds = %b190, %b182
  %v195 = phi i1 [ false, %b182 ], [ %v189, %b190 ]
  %v196 = phi i8 [ %v188, %b182 ], [ %v188, %b190 ]
  %v197 = phi i64 [ %p1, %b182 ], [ %v192, %b190 ]
  %v198 = call i32 @f0()
  %v199 = and i64 %p1, 31
  %v200 = getelementptr inbounds i8, ptr @g1, i64 %v199
  store i8 %v196, ptr %v200, align 1
  br label %b175

b176:                                             ; preds = %entry
  %v201 = zext i8 %v173 to i32
  %v202 = and i32 %v201, 31
  %v203 = ashr i32 -805800918, %v202
  br label %b175

b175:                                             ; preds = %b176, %b183, %b177
  %v204 = phi i32 [ %v181, %b177 ], [ %v198, %b183 ], [ %v201, %b176 ]
  %v205 = trunc i64 %p1 to i1
  br i1 %v205, label %b206, label %b207

b206:                                             ; preds = %b175
  %v209 = zext i8 %v173 to i16
  %v210 = add i16 %v209, %v209
  %v211 = add i32 %v204, %v204
  %v212 = lshr i32 %v211, 2
  %v213 = lshr i32 %v204, 2
  %v214 = add nsw i32 %v212, %v213
  %v215 = sub nsw i32 %v212, %v213
  %v216 = or i64 %p1, 1
  %v217 = urem i64 %p1, %v216
  %v218 = sext i64 %p1 to i128
  %v219 = add i128 %v218, %v218
  br label %b208

b207:                                             ; preds = %b175
  %v220 = and i32 %v204, 31
  %v221 = ashr i32 %v204, %v220
  %v222 = mul i32 %v221, %v221
  %v223 = zext i64 %p1 to i128
  %v224 = call i128 @f1(i128 %v223, i5 2, i32 %v204)
  %v225 = call float @llvm.fabs.f32(float %p0)
  %v226 = fdiv double 1.000000e+00, %p2
  br label %b208

b208:                                             ; preds = %b207, %b206
  %v227 = phi i128 [ %v218, %b206 ], [ %v224, %b207 ]
  %v228 = phi i32 [ %v211, %b206 ], [ %v204, %b207 ]
  %v229 = fadd double %p2, %p2
  %v230 = sext i8 %v173 to i17
  %v231 = add i17 -1, %v230
  %v232 = fcmp one double %p2, 5.000000e-01
  %v233 = xor i64 3, 9223372036854775807
  %v234 = call i1 @llvm.umin.i1(i1 %v205, i1 %v232)
  store float %p0, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 13), align 4
  %v235 = call i64 @llvm.fptosi.sat.i64.f32(float %p0)
  %v236 = and i32 %v204, 31
  %v237 = ashr i32 %v204, %v236
  %v238 = xor i32 %v204, %v237
  %v239 = and i64 2097152, 31
  %v240 = getelementptr inbounds i64, ptr @g2, i64 %v239
  store i64 %p1, ptr %v240, align 8
  %v241 = fcmp ord double %v229, %p2
  %v242 = select i1 %v241, double %p2, double %p2
  %v243 = fptrunc double %v242 to float
  %v244 = zext i1 %v234 to i5
  %v245 = and i5 %v244, 3
  %v246 = ashr i5 %v244, %v245
  %v247 = call double @llvm.rint.f64(double 3.000000e+00)
  br i1 %v232, label %b248, label %b249

b248:                                             ; preds = %b208
  %v251 = and i64 %v233, 15
  %v252 = getelementptr inbounds float, ptr @g3, i64 %v251
  store float %p0, ptr %v252, align 4
  %v253 = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %v204, i32 %v237)
  %v254 = extractvalue { i32, i1 } %v253, 0
  %v255 = extractvalue { i32, i1 } %v253, 1
  br label %b250

b249:                                             ; preds = %b208
  %v256 = fmul double %v247, 1.024000e+03
  br label %b250

b250:                                             ; preds = %b249, %b248
  %v257 = phi i32 [ %v237, %b248 ], [ %v238, %b249 ]
  %v258 = call i32 @f0()
  %v259 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 8), align 4
  %v260 = xor i1 %v241, %v234
  %v261 = call i32 @f0()
  %v262 = and i64 %p1, 31
  %v263 = getelementptr inbounds i8, ptr @g1, i64 %v262
  %v264 = load i8, ptr %v263, align 1
  %v265 = sext i8 %v173 to i16
  %v266 = uitofp i16 %v265 to double
  %v267 = lshr i64 %v233, 2
  %v268 = lshr i64 %v233, 2
  %v269 = add nuw i64 %v267, %v268
  %v270 = sub nsw i64 %v267, %v268
  %v271 = fcmp oge double 0.000000e+00, %v266
  %v272 = select i1 %v271, double %p2, double %v229
  %v273 = fadd float %p0, %v259
  %v274 = fcmp oge double %v247, %v272
  %v275 = icmp uge i64 %v233, %v235
  %v276 = and i64 %v270, %v270
  %v277 = call float @llvm.fabs.f32(float %v273)
  call void @llvm.memset.p0.i64(ptr @g0, i8 51, i64 128, i1 false)
  br label %b278

b278:                                             ; preds = %b278, %b250
  %i280 = phi i64 [ 0, %b250 ], [ %v295, %b278 ]
  %c281 = phi float [ %p0, %b250 ], [ %v273, %b278 ]
  %c282 = phi i64 [ %v270, %b250 ], [ %v276, %b278 ]
  %v283 = fcmp ord double %v242, %v272
  %v284 = select i1 %v283, double 1.000000e+00, double %v242
  %v285 = and i64 %v276, 15
  %v286 = getelementptr inbounds float, ptr @g3, i64 %v285
  %v287 = load float, ptr %v286, align 4
  %v288 = fmul double %v284, %v272
  %v289 = fcmp ole double %p2, %v272
  %v290 = select i1 %v289, i32 %v257, i32 %v237
  %v291 = fdiv double %v284, %v272
  %v292 = fsub double %v247, %v266
  %v293 = call i32 @llvm.ctlz.i32(i32 %v238, i1 false)
  %v294 = fadd float %p0, 5.000000e-01
  %v295 = add i64 %i280, 1
  %v296 = icmp ne i64 %v295, 14
  br i1 %v296, label %b278, label %b279

b279:                                             ; preds = %b278
  %v297 = phi float [ %v287, %b278 ]
  %v298 = phi i64 [ %i280, %b278 ]
  %v299 = phi double [ %v291, %b278 ]
  %v300 = add i16 %v265, %v265
  %v301 = fadd double 1.024000e+03, -1.500000e+00
  %v302 = fadd double %v299, %v272
  %v303 = icmp ule i64 %v298, %v269
  %v304 = select i1 %v303, i64 %p1, i64 %v276
  br i1 %v303, label %b305, label %b306

b305:                                             ; preds = %b279
  %v308 = sext i1 %v275 to i63
  %v309 = mul i63 1, %v308
  br label %b307

b306:                                             ; preds = %b279
  store i8 %v173, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 9), align 1
  br label %b307

b307:                                             ; preds = %b306, %b305
  %v310 = phi i63 [ %v308, %b305 ], [ 0, %b306 ]
  %v311 = phi i63 [ %v309, %b305 ], [ -3497263429335612807, %b306 ]
  %v312 = sub i64 9223372036854775807, %v233
  %v313 = call i32 @f0()
  %v314 = and i64 %v269, 31
  %v315 = getelementptr inbounds i32, ptr @g0, i64 %v314
  store i32 -1, ptr %v315, align 4
  %v316 = or i64 -1057314663831716997, %v298
  %v317 = add i1 false, %v303
  %v318 = mul i64 -9223372036854775808, -1
  ret i64 %v316
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ssub.sat.i64(i64, i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.umin.i1(i1, i1) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fptosi.sat.i64.f32(float) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.rint.f64(double) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32) #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #1

define i32 @main() {
entry:
  %v319 = call i32 @f0()
  %v320 = zext i32 %v319 to i64
  %v321 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v322 = mul i64 %v321, 6364136223846793005
  %v323 = xor i64 %v322, %v320
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v323)
  %v324 = call i32 @f0()
  %v325 = zext i32 %v324 to i64
  %v326 = call i64 @llvm.fshl.i64(i64 %v323, i64 %v323, i64 7)
  %v327 = mul i64 %v326, 6364136223846793005
  %v328 = xor i64 %v327, %v325
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v328)
  %v329 = call i128 @f1(i128 3, i5 15, i32 -1)
  %v330 = lshr i128 %v329, 64
  %v331 = trunc i128 %v330 to i64
  %v332 = trunc i128 %v329 to i64
  %v333 = xor i64 %v331, %v332
  %v334 = call i64 @llvm.fshl.i64(i64 %v328, i64 %v328, i64 7)
  %v335 = mul i64 %v334, 6364136223846793005
  %v336 = xor i64 %v335, %v333
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v336)
  %v337 = call i128 @f1(i128 -1, i5 15, i32 8192)
  %v338 = lshr i128 %v337, 64
  %v339 = trunc i128 %v338 to i64
  %v340 = trunc i128 %v337 to i64
  %v341 = xor i64 %v339, %v340
  %v342 = call i64 @llvm.fshl.i64(i64 %v336, i64 %v336, i64 7)
  %v343 = mul i64 %v342, 6364136223846793005
  %v344 = xor i64 %v343, %v341
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v344)
  %v345 = call i64 @f2(float -0.000000e+00, i64 16777216, double 3.000000e+00)
  %v346 = call i64 @llvm.fshl.i64(i64 %v344, i64 %v344, i64 7)
  %v347 = mul i64 %v346, 6364136223846793005
  %v348 = xor i64 %v347, %v345
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v348)
  %v349 = call i64 @f2(float 1.024000e+03, i64 16777216, double 1.000000e+00)
  %v350 = call i64 @llvm.fshl.i64(i64 %v348, i64 %v348, i64 7)
  %v351 = mul i64 %v350, 6364136223846793005
  %v352 = xor i64 %v351, %v349
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v352)
  %v353 = load i32, ptr @g0, align 4
  %v354 = zext i32 %v353 to i64
  %v355 = call i64 @llvm.fshl.i64(i64 %v352, i64 %v352, i64 7)
  %v356 = mul i64 %v355, 6364136223846793005
  %v357 = xor i64 %v356, %v354
  %v358 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 1), align 4
  %v359 = zext i32 %v358 to i64
  %v360 = call i64 @llvm.fshl.i64(i64 %v357, i64 %v357, i64 7)
  %v361 = mul i64 %v360, 6364136223846793005
  %v362 = xor i64 %v361, %v359
  %v363 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 2), align 4
  %v364 = zext i32 %v363 to i64
  %v365 = call i64 @llvm.fshl.i64(i64 %v362, i64 %v362, i64 7)
  %v366 = mul i64 %v365, 6364136223846793005
  %v367 = xor i64 %v366, %v364
  %v368 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 3), align 4
  %v369 = zext i32 %v368 to i64
  %v370 = call i64 @llvm.fshl.i64(i64 %v367, i64 %v367, i64 7)
  %v371 = mul i64 %v370, 6364136223846793005
  %v372 = xor i64 %v371, %v369
  %v373 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 4), align 4
  %v374 = zext i32 %v373 to i64
  %v375 = call i64 @llvm.fshl.i64(i64 %v372, i64 %v372, i64 7)
  %v376 = mul i64 %v375, 6364136223846793005
  %v377 = xor i64 %v376, %v374
  %v378 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 5), align 4
  %v379 = zext i32 %v378 to i64
  %v380 = call i64 @llvm.fshl.i64(i64 %v377, i64 %v377, i64 7)
  %v381 = mul i64 %v380, 6364136223846793005
  %v382 = xor i64 %v381, %v379
  %v383 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 6), align 4
  %v384 = zext i32 %v383 to i64
  %v385 = call i64 @llvm.fshl.i64(i64 %v382, i64 %v382, i64 7)
  %v386 = mul i64 %v385, 6364136223846793005
  %v387 = xor i64 %v386, %v384
  %v388 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 7), align 4
  %v389 = zext i32 %v388 to i64
  %v390 = call i64 @llvm.fshl.i64(i64 %v387, i64 %v387, i64 7)
  %v391 = mul i64 %v390, 6364136223846793005
  %v392 = xor i64 %v391, %v389
  %v393 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 8), align 4
  %v394 = zext i32 %v393 to i64
  %v395 = call i64 @llvm.fshl.i64(i64 %v392, i64 %v392, i64 7)
  %v396 = mul i64 %v395, 6364136223846793005
  %v397 = xor i64 %v396, %v394
  %v398 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 9), align 4
  %v399 = zext i32 %v398 to i64
  %v400 = call i64 @llvm.fshl.i64(i64 %v397, i64 %v397, i64 7)
  %v401 = mul i64 %v400, 6364136223846793005
  %v402 = xor i64 %v401, %v399
  %v403 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 10), align 4
  %v404 = zext i32 %v403 to i64
  %v405 = call i64 @llvm.fshl.i64(i64 %v402, i64 %v402, i64 7)
  %v406 = mul i64 %v405, 6364136223846793005
  %v407 = xor i64 %v406, %v404
  %v408 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 11), align 4
  %v409 = zext i32 %v408 to i64
  %v410 = call i64 @llvm.fshl.i64(i64 %v407, i64 %v407, i64 7)
  %v411 = mul i64 %v410, 6364136223846793005
  %v412 = xor i64 %v411, %v409
  %v413 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 12), align 4
  %v414 = zext i32 %v413 to i64
  %v415 = call i64 @llvm.fshl.i64(i64 %v412, i64 %v412, i64 7)
  %v416 = mul i64 %v415, 6364136223846793005
  %v417 = xor i64 %v416, %v414
  %v418 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 13), align 4
  %v419 = zext i32 %v418 to i64
  %v420 = call i64 @llvm.fshl.i64(i64 %v417, i64 %v417, i64 7)
  %v421 = mul i64 %v420, 6364136223846793005
  %v422 = xor i64 %v421, %v419
  %v423 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 14), align 4
  %v424 = zext i32 %v423 to i64
  %v425 = call i64 @llvm.fshl.i64(i64 %v422, i64 %v422, i64 7)
  %v426 = mul i64 %v425, 6364136223846793005
  %v427 = xor i64 %v426, %v424
  %v428 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 15), align 4
  %v429 = zext i32 %v428 to i64
  %v430 = call i64 @llvm.fshl.i64(i64 %v427, i64 %v427, i64 7)
  %v431 = mul i64 %v430, 6364136223846793005
  %v432 = xor i64 %v431, %v429
  %v433 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 16), align 4
  %v434 = zext i32 %v433 to i64
  %v435 = call i64 @llvm.fshl.i64(i64 %v432, i64 %v432, i64 7)
  %v436 = mul i64 %v435, 6364136223846793005
  %v437 = xor i64 %v436, %v434
  %v438 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 17), align 4
  %v439 = zext i32 %v438 to i64
  %v440 = call i64 @llvm.fshl.i64(i64 %v437, i64 %v437, i64 7)
  %v441 = mul i64 %v440, 6364136223846793005
  %v442 = xor i64 %v441, %v439
  %v443 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 18), align 4
  %v444 = zext i32 %v443 to i64
  %v445 = call i64 @llvm.fshl.i64(i64 %v442, i64 %v442, i64 7)
  %v446 = mul i64 %v445, 6364136223846793005
  %v447 = xor i64 %v446, %v444
  %v448 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 19), align 4
  %v449 = zext i32 %v448 to i64
  %v450 = call i64 @llvm.fshl.i64(i64 %v447, i64 %v447, i64 7)
  %v451 = mul i64 %v450, 6364136223846793005
  %v452 = xor i64 %v451, %v449
  %v453 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 20), align 4
  %v454 = zext i32 %v453 to i64
  %v455 = call i64 @llvm.fshl.i64(i64 %v452, i64 %v452, i64 7)
  %v456 = mul i64 %v455, 6364136223846793005
  %v457 = xor i64 %v456, %v454
  %v458 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 21), align 4
  %v459 = zext i32 %v458 to i64
  %v460 = call i64 @llvm.fshl.i64(i64 %v457, i64 %v457, i64 7)
  %v461 = mul i64 %v460, 6364136223846793005
  %v462 = xor i64 %v461, %v459
  %v463 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 22), align 4
  %v464 = zext i32 %v463 to i64
  %v465 = call i64 @llvm.fshl.i64(i64 %v462, i64 %v462, i64 7)
  %v466 = mul i64 %v465, 6364136223846793005
  %v467 = xor i64 %v466, %v464
  %v468 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 23), align 4
  %v469 = zext i32 %v468 to i64
  %v470 = call i64 @llvm.fshl.i64(i64 %v467, i64 %v467, i64 7)
  %v471 = mul i64 %v470, 6364136223846793005
  %v472 = xor i64 %v471, %v469
  %v473 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 24), align 4
  %v474 = zext i32 %v473 to i64
  %v475 = call i64 @llvm.fshl.i64(i64 %v472, i64 %v472, i64 7)
  %v476 = mul i64 %v475, 6364136223846793005
  %v477 = xor i64 %v476, %v474
  %v478 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 25), align 4
  %v479 = zext i32 %v478 to i64
  %v480 = call i64 @llvm.fshl.i64(i64 %v477, i64 %v477, i64 7)
  %v481 = mul i64 %v480, 6364136223846793005
  %v482 = xor i64 %v481, %v479
  %v483 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 26), align 4
  %v484 = zext i32 %v483 to i64
  %v485 = call i64 @llvm.fshl.i64(i64 %v482, i64 %v482, i64 7)
  %v486 = mul i64 %v485, 6364136223846793005
  %v487 = xor i64 %v486, %v484
  %v488 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 27), align 4
  %v489 = zext i32 %v488 to i64
  %v490 = call i64 @llvm.fshl.i64(i64 %v487, i64 %v487, i64 7)
  %v491 = mul i64 %v490, 6364136223846793005
  %v492 = xor i64 %v491, %v489
  %v493 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 28), align 4
  %v494 = zext i32 %v493 to i64
  %v495 = call i64 @llvm.fshl.i64(i64 %v492, i64 %v492, i64 7)
  %v496 = mul i64 %v495, 6364136223846793005
  %v497 = xor i64 %v496, %v494
  %v498 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 29), align 4
  %v499 = zext i32 %v498 to i64
  %v500 = call i64 @llvm.fshl.i64(i64 %v497, i64 %v497, i64 7)
  %v501 = mul i64 %v500, 6364136223846793005
  %v502 = xor i64 %v501, %v499
  %v503 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 30), align 4
  %v504 = zext i32 %v503 to i64
  %v505 = call i64 @llvm.fshl.i64(i64 %v502, i64 %v502, i64 7)
  %v506 = mul i64 %v505, 6364136223846793005
  %v507 = xor i64 %v506, %v504
  %v508 = load i32, ptr getelementptr inbounds ([32 x i32], ptr @g0, i64 0, i64 31), align 4
  %v509 = zext i32 %v508 to i64
  %v510 = call i64 @llvm.fshl.i64(i64 %v507, i64 %v507, i64 7)
  %v511 = mul i64 %v510, 6364136223846793005
  %v512 = xor i64 %v511, %v509
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v512)
  %v513 = load i8, ptr @g1, align 1
  %v514 = zext i8 %v513 to i64
  %v515 = call i64 @llvm.fshl.i64(i64 %v512, i64 %v512, i64 7)
  %v516 = mul i64 %v515, 6364136223846793005
  %v517 = xor i64 %v516, %v514
  %v518 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 1), align 1
  %v519 = zext i8 %v518 to i64
  %v520 = call i64 @llvm.fshl.i64(i64 %v517, i64 %v517, i64 7)
  %v521 = mul i64 %v520, 6364136223846793005
  %v522 = xor i64 %v521, %v519
  %v523 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 2), align 1
  %v524 = zext i8 %v523 to i64
  %v525 = call i64 @llvm.fshl.i64(i64 %v522, i64 %v522, i64 7)
  %v526 = mul i64 %v525, 6364136223846793005
  %v527 = xor i64 %v526, %v524
  %v528 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 3), align 1
  %v529 = zext i8 %v528 to i64
  %v530 = call i64 @llvm.fshl.i64(i64 %v527, i64 %v527, i64 7)
  %v531 = mul i64 %v530, 6364136223846793005
  %v532 = xor i64 %v531, %v529
  %v533 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 4), align 1
  %v534 = zext i8 %v533 to i64
  %v535 = call i64 @llvm.fshl.i64(i64 %v532, i64 %v532, i64 7)
  %v536 = mul i64 %v535, 6364136223846793005
  %v537 = xor i64 %v536, %v534
  %v538 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 5), align 1
  %v539 = zext i8 %v538 to i64
  %v540 = call i64 @llvm.fshl.i64(i64 %v537, i64 %v537, i64 7)
  %v541 = mul i64 %v540, 6364136223846793005
  %v542 = xor i64 %v541, %v539
  %v543 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 6), align 1
  %v544 = zext i8 %v543 to i64
  %v545 = call i64 @llvm.fshl.i64(i64 %v542, i64 %v542, i64 7)
  %v546 = mul i64 %v545, 6364136223846793005
  %v547 = xor i64 %v546, %v544
  %v548 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 7), align 1
  %v549 = zext i8 %v548 to i64
  %v550 = call i64 @llvm.fshl.i64(i64 %v547, i64 %v547, i64 7)
  %v551 = mul i64 %v550, 6364136223846793005
  %v552 = xor i64 %v551, %v549
  %v553 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 8), align 1
  %v554 = zext i8 %v553 to i64
  %v555 = call i64 @llvm.fshl.i64(i64 %v552, i64 %v552, i64 7)
  %v556 = mul i64 %v555, 6364136223846793005
  %v557 = xor i64 %v556, %v554
  %v558 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 9), align 1
  %v559 = zext i8 %v558 to i64
  %v560 = call i64 @llvm.fshl.i64(i64 %v557, i64 %v557, i64 7)
  %v561 = mul i64 %v560, 6364136223846793005
  %v562 = xor i64 %v561, %v559
  %v563 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 10), align 1
  %v564 = zext i8 %v563 to i64
  %v565 = call i64 @llvm.fshl.i64(i64 %v562, i64 %v562, i64 7)
  %v566 = mul i64 %v565, 6364136223846793005
  %v567 = xor i64 %v566, %v564
  %v568 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 11), align 1
  %v569 = zext i8 %v568 to i64
  %v570 = call i64 @llvm.fshl.i64(i64 %v567, i64 %v567, i64 7)
  %v571 = mul i64 %v570, 6364136223846793005
  %v572 = xor i64 %v571, %v569
  %v573 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 12), align 1
  %v574 = zext i8 %v573 to i64
  %v575 = call i64 @llvm.fshl.i64(i64 %v572, i64 %v572, i64 7)
  %v576 = mul i64 %v575, 6364136223846793005
  %v577 = xor i64 %v576, %v574
  %v578 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 13), align 1
  %v579 = zext i8 %v578 to i64
  %v580 = call i64 @llvm.fshl.i64(i64 %v577, i64 %v577, i64 7)
  %v581 = mul i64 %v580, 6364136223846793005
  %v582 = xor i64 %v581, %v579
  %v583 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 14), align 1
  %v584 = zext i8 %v583 to i64
  %v585 = call i64 @llvm.fshl.i64(i64 %v582, i64 %v582, i64 7)
  %v586 = mul i64 %v585, 6364136223846793005
  %v587 = xor i64 %v586, %v584
  %v588 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 15), align 1
  %v589 = zext i8 %v588 to i64
  %v590 = call i64 @llvm.fshl.i64(i64 %v587, i64 %v587, i64 7)
  %v591 = mul i64 %v590, 6364136223846793005
  %v592 = xor i64 %v591, %v589
  %v593 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 16), align 1
  %v594 = zext i8 %v593 to i64
  %v595 = call i64 @llvm.fshl.i64(i64 %v592, i64 %v592, i64 7)
  %v596 = mul i64 %v595, 6364136223846793005
  %v597 = xor i64 %v596, %v594
  %v598 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 17), align 1
  %v599 = zext i8 %v598 to i64
  %v600 = call i64 @llvm.fshl.i64(i64 %v597, i64 %v597, i64 7)
  %v601 = mul i64 %v600, 6364136223846793005
  %v602 = xor i64 %v601, %v599
  %v603 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 18), align 1
  %v604 = zext i8 %v603 to i64
  %v605 = call i64 @llvm.fshl.i64(i64 %v602, i64 %v602, i64 7)
  %v606 = mul i64 %v605, 6364136223846793005
  %v607 = xor i64 %v606, %v604
  %v608 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 19), align 1
  %v609 = zext i8 %v608 to i64
  %v610 = call i64 @llvm.fshl.i64(i64 %v607, i64 %v607, i64 7)
  %v611 = mul i64 %v610, 6364136223846793005
  %v612 = xor i64 %v611, %v609
  %v613 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 20), align 1
  %v614 = zext i8 %v613 to i64
  %v615 = call i64 @llvm.fshl.i64(i64 %v612, i64 %v612, i64 7)
  %v616 = mul i64 %v615, 6364136223846793005
  %v617 = xor i64 %v616, %v614
  %v618 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 21), align 1
  %v619 = zext i8 %v618 to i64
  %v620 = call i64 @llvm.fshl.i64(i64 %v617, i64 %v617, i64 7)
  %v621 = mul i64 %v620, 6364136223846793005
  %v622 = xor i64 %v621, %v619
  %v623 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 22), align 1
  %v624 = zext i8 %v623 to i64
  %v625 = call i64 @llvm.fshl.i64(i64 %v622, i64 %v622, i64 7)
  %v626 = mul i64 %v625, 6364136223846793005
  %v627 = xor i64 %v626, %v624
  %v628 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 23), align 1
  %v629 = zext i8 %v628 to i64
  %v630 = call i64 @llvm.fshl.i64(i64 %v627, i64 %v627, i64 7)
  %v631 = mul i64 %v630, 6364136223846793005
  %v632 = xor i64 %v631, %v629
  %v633 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 24), align 1
  %v634 = zext i8 %v633 to i64
  %v635 = call i64 @llvm.fshl.i64(i64 %v632, i64 %v632, i64 7)
  %v636 = mul i64 %v635, 6364136223846793005
  %v637 = xor i64 %v636, %v634
  %v638 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 25), align 1
  %v639 = zext i8 %v638 to i64
  %v640 = call i64 @llvm.fshl.i64(i64 %v637, i64 %v637, i64 7)
  %v641 = mul i64 %v640, 6364136223846793005
  %v642 = xor i64 %v641, %v639
  %v643 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 26), align 1
  %v644 = zext i8 %v643 to i64
  %v645 = call i64 @llvm.fshl.i64(i64 %v642, i64 %v642, i64 7)
  %v646 = mul i64 %v645, 6364136223846793005
  %v647 = xor i64 %v646, %v644
  %v648 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 27), align 1
  %v649 = zext i8 %v648 to i64
  %v650 = call i64 @llvm.fshl.i64(i64 %v647, i64 %v647, i64 7)
  %v651 = mul i64 %v650, 6364136223846793005
  %v652 = xor i64 %v651, %v649
  %v653 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 28), align 1
  %v654 = zext i8 %v653 to i64
  %v655 = call i64 @llvm.fshl.i64(i64 %v652, i64 %v652, i64 7)
  %v656 = mul i64 %v655, 6364136223846793005
  %v657 = xor i64 %v656, %v654
  %v658 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 29), align 1
  %v659 = zext i8 %v658 to i64
  %v660 = call i64 @llvm.fshl.i64(i64 %v657, i64 %v657, i64 7)
  %v661 = mul i64 %v660, 6364136223846793005
  %v662 = xor i64 %v661, %v659
  %v663 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 30), align 1
  %v664 = zext i8 %v663 to i64
  %v665 = call i64 @llvm.fshl.i64(i64 %v662, i64 %v662, i64 7)
  %v666 = mul i64 %v665, 6364136223846793005
  %v667 = xor i64 %v666, %v664
  %v668 = load i8, ptr getelementptr inbounds ([32 x i8], ptr @g1, i64 0, i64 31), align 1
  %v669 = zext i8 %v668 to i64
  %v670 = call i64 @llvm.fshl.i64(i64 %v667, i64 %v667, i64 7)
  %v671 = mul i64 %v670, 6364136223846793005
  %v672 = xor i64 %v671, %v669
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v672)
  %v673 = load i64, ptr @g2, align 8
  %v674 = call i64 @llvm.fshl.i64(i64 %v672, i64 %v672, i64 7)
  %v675 = mul i64 %v674, 6364136223846793005
  %v676 = xor i64 %v675, %v673
  %v677 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 1), align 8
  %v678 = call i64 @llvm.fshl.i64(i64 %v676, i64 %v676, i64 7)
  %v679 = mul i64 %v678, 6364136223846793005
  %v680 = xor i64 %v679, %v677
  %v681 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 2), align 8
  %v682 = call i64 @llvm.fshl.i64(i64 %v680, i64 %v680, i64 7)
  %v683 = mul i64 %v682, 6364136223846793005
  %v684 = xor i64 %v683, %v681
  %v685 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 3), align 8
  %v686 = call i64 @llvm.fshl.i64(i64 %v684, i64 %v684, i64 7)
  %v687 = mul i64 %v686, 6364136223846793005
  %v688 = xor i64 %v687, %v685
  %v689 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 4), align 8
  %v690 = call i64 @llvm.fshl.i64(i64 %v688, i64 %v688, i64 7)
  %v691 = mul i64 %v690, 6364136223846793005
  %v692 = xor i64 %v691, %v689
  %v693 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 5), align 8
  %v694 = call i64 @llvm.fshl.i64(i64 %v692, i64 %v692, i64 7)
  %v695 = mul i64 %v694, 6364136223846793005
  %v696 = xor i64 %v695, %v693
  %v697 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 6), align 8
  %v698 = call i64 @llvm.fshl.i64(i64 %v696, i64 %v696, i64 7)
  %v699 = mul i64 %v698, 6364136223846793005
  %v700 = xor i64 %v699, %v697
  %v701 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 7), align 8
  %v702 = call i64 @llvm.fshl.i64(i64 %v700, i64 %v700, i64 7)
  %v703 = mul i64 %v702, 6364136223846793005
  %v704 = xor i64 %v703, %v701
  %v705 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 8), align 8
  %v706 = call i64 @llvm.fshl.i64(i64 %v704, i64 %v704, i64 7)
  %v707 = mul i64 %v706, 6364136223846793005
  %v708 = xor i64 %v707, %v705
  %v709 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 9), align 8
  %v710 = call i64 @llvm.fshl.i64(i64 %v708, i64 %v708, i64 7)
  %v711 = mul i64 %v710, 6364136223846793005
  %v712 = xor i64 %v711, %v709
  %v713 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 10), align 8
  %v714 = call i64 @llvm.fshl.i64(i64 %v712, i64 %v712, i64 7)
  %v715 = mul i64 %v714, 6364136223846793005
  %v716 = xor i64 %v715, %v713
  %v717 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 11), align 8
  %v718 = call i64 @llvm.fshl.i64(i64 %v716, i64 %v716, i64 7)
  %v719 = mul i64 %v718, 6364136223846793005
  %v720 = xor i64 %v719, %v717
  %v721 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 12), align 8
  %v722 = call i64 @llvm.fshl.i64(i64 %v720, i64 %v720, i64 7)
  %v723 = mul i64 %v722, 6364136223846793005
  %v724 = xor i64 %v723, %v721
  %v725 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 13), align 8
  %v726 = call i64 @llvm.fshl.i64(i64 %v724, i64 %v724, i64 7)
  %v727 = mul i64 %v726, 6364136223846793005
  %v728 = xor i64 %v727, %v725
  %v729 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 14), align 8
  %v730 = call i64 @llvm.fshl.i64(i64 %v728, i64 %v728, i64 7)
  %v731 = mul i64 %v730, 6364136223846793005
  %v732 = xor i64 %v731, %v729
  %v733 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 15), align 8
  %v734 = call i64 @llvm.fshl.i64(i64 %v732, i64 %v732, i64 7)
  %v735 = mul i64 %v734, 6364136223846793005
  %v736 = xor i64 %v735, %v733
  %v737 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 16), align 8
  %v738 = call i64 @llvm.fshl.i64(i64 %v736, i64 %v736, i64 7)
  %v739 = mul i64 %v738, 6364136223846793005
  %v740 = xor i64 %v739, %v737
  %v741 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 17), align 8
  %v742 = call i64 @llvm.fshl.i64(i64 %v740, i64 %v740, i64 7)
  %v743 = mul i64 %v742, 6364136223846793005
  %v744 = xor i64 %v743, %v741
  %v745 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 18), align 8
  %v746 = call i64 @llvm.fshl.i64(i64 %v744, i64 %v744, i64 7)
  %v747 = mul i64 %v746, 6364136223846793005
  %v748 = xor i64 %v747, %v745
  %v749 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 19), align 8
  %v750 = call i64 @llvm.fshl.i64(i64 %v748, i64 %v748, i64 7)
  %v751 = mul i64 %v750, 6364136223846793005
  %v752 = xor i64 %v751, %v749
  %v753 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 20), align 8
  %v754 = call i64 @llvm.fshl.i64(i64 %v752, i64 %v752, i64 7)
  %v755 = mul i64 %v754, 6364136223846793005
  %v756 = xor i64 %v755, %v753
  %v757 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 21), align 8
  %v758 = call i64 @llvm.fshl.i64(i64 %v756, i64 %v756, i64 7)
  %v759 = mul i64 %v758, 6364136223846793005
  %v760 = xor i64 %v759, %v757
  %v761 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 22), align 8
  %v762 = call i64 @llvm.fshl.i64(i64 %v760, i64 %v760, i64 7)
  %v763 = mul i64 %v762, 6364136223846793005
  %v764 = xor i64 %v763, %v761
  %v765 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 23), align 8
  %v766 = call i64 @llvm.fshl.i64(i64 %v764, i64 %v764, i64 7)
  %v767 = mul i64 %v766, 6364136223846793005
  %v768 = xor i64 %v767, %v765
  %v769 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 24), align 8
  %v770 = call i64 @llvm.fshl.i64(i64 %v768, i64 %v768, i64 7)
  %v771 = mul i64 %v770, 6364136223846793005
  %v772 = xor i64 %v771, %v769
  %v773 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 25), align 8
  %v774 = call i64 @llvm.fshl.i64(i64 %v772, i64 %v772, i64 7)
  %v775 = mul i64 %v774, 6364136223846793005
  %v776 = xor i64 %v775, %v773
  %v777 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 26), align 8
  %v778 = call i64 @llvm.fshl.i64(i64 %v776, i64 %v776, i64 7)
  %v779 = mul i64 %v778, 6364136223846793005
  %v780 = xor i64 %v779, %v777
  %v781 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 27), align 8
  %v782 = call i64 @llvm.fshl.i64(i64 %v780, i64 %v780, i64 7)
  %v783 = mul i64 %v782, 6364136223846793005
  %v784 = xor i64 %v783, %v781
  %v785 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 28), align 8
  %v786 = call i64 @llvm.fshl.i64(i64 %v784, i64 %v784, i64 7)
  %v787 = mul i64 %v786, 6364136223846793005
  %v788 = xor i64 %v787, %v785
  %v789 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 29), align 8
  %v790 = call i64 @llvm.fshl.i64(i64 %v788, i64 %v788, i64 7)
  %v791 = mul i64 %v790, 6364136223846793005
  %v792 = xor i64 %v791, %v789
  %v793 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 30), align 8
  %v794 = call i64 @llvm.fshl.i64(i64 %v792, i64 %v792, i64 7)
  %v795 = mul i64 %v794, 6364136223846793005
  %v796 = xor i64 %v795, %v793
  %v797 = load i64, ptr getelementptr inbounds ([32 x i64], ptr @g2, i64 0, i64 31), align 8
  %v798 = call i64 @llvm.fshl.i64(i64 %v796, i64 %v796, i64 7)
  %v799 = mul i64 %v798, 6364136223846793005
  %v800 = xor i64 %v799, %v797
  %8 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v800)
  %v801 = load float, ptr @g3, align 4
  %v802 = fcmp uno float %v801, %v801
  %v803 = select i1 %v802, float 1.000000e+00, float %v801
  %v804 = bitcast float %v803 to i32
  %v805 = zext i32 %v804 to i64
  %v806 = call i64 @llvm.fshl.i64(i64 %v800, i64 %v800, i64 7)
  %v807 = mul i64 %v806, 6364136223846793005
  %v808 = xor i64 %v807, %v805
  %v809 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 1), align 4
  %v810 = fcmp uno float %v809, %v809
  %v811 = select i1 %v810, float 1.000000e+00, float %v809
  %v812 = bitcast float %v811 to i32
  %v813 = zext i32 %v812 to i64
  %v814 = call i64 @llvm.fshl.i64(i64 %v808, i64 %v808, i64 7)
  %v815 = mul i64 %v814, 6364136223846793005
  %v816 = xor i64 %v815, %v813
  %v817 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 2), align 4
  %v818 = fcmp uno float %v817, %v817
  %v819 = select i1 %v818, float 1.000000e+00, float %v817
  %v820 = bitcast float %v819 to i32
  %v821 = zext i32 %v820 to i64
  %v822 = call i64 @llvm.fshl.i64(i64 %v816, i64 %v816, i64 7)
  %v823 = mul i64 %v822, 6364136223846793005
  %v824 = xor i64 %v823, %v821
  %v825 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 3), align 4
  %v826 = fcmp uno float %v825, %v825
  %v827 = select i1 %v826, float 1.000000e+00, float %v825
  %v828 = bitcast float %v827 to i32
  %v829 = zext i32 %v828 to i64
  %v830 = call i64 @llvm.fshl.i64(i64 %v824, i64 %v824, i64 7)
  %v831 = mul i64 %v830, 6364136223846793005
  %v832 = xor i64 %v831, %v829
  %v833 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 4), align 4
  %v834 = fcmp uno float %v833, %v833
  %v835 = select i1 %v834, float 1.000000e+00, float %v833
  %v836 = bitcast float %v835 to i32
  %v837 = zext i32 %v836 to i64
  %v838 = call i64 @llvm.fshl.i64(i64 %v832, i64 %v832, i64 7)
  %v839 = mul i64 %v838, 6364136223846793005
  %v840 = xor i64 %v839, %v837
  %v841 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 5), align 4
  %v842 = fcmp uno float %v841, %v841
  %v843 = select i1 %v842, float 1.000000e+00, float %v841
  %v844 = bitcast float %v843 to i32
  %v845 = zext i32 %v844 to i64
  %v846 = call i64 @llvm.fshl.i64(i64 %v840, i64 %v840, i64 7)
  %v847 = mul i64 %v846, 6364136223846793005
  %v848 = xor i64 %v847, %v845
  %v849 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 6), align 4
  %v850 = fcmp uno float %v849, %v849
  %v851 = select i1 %v850, float 1.000000e+00, float %v849
  %v852 = bitcast float %v851 to i32
  %v853 = zext i32 %v852 to i64
  %v854 = call i64 @llvm.fshl.i64(i64 %v848, i64 %v848, i64 7)
  %v855 = mul i64 %v854, 6364136223846793005
  %v856 = xor i64 %v855, %v853
  %v857 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 7), align 4
  %v858 = fcmp uno float %v857, %v857
  %v859 = select i1 %v858, float 1.000000e+00, float %v857
  %v860 = bitcast float %v859 to i32
  %v861 = zext i32 %v860 to i64
  %v862 = call i64 @llvm.fshl.i64(i64 %v856, i64 %v856, i64 7)
  %v863 = mul i64 %v862, 6364136223846793005
  %v864 = xor i64 %v863, %v861
  %v865 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 8), align 4
  %v866 = fcmp uno float %v865, %v865
  %v867 = select i1 %v866, float 1.000000e+00, float %v865
  %v868 = bitcast float %v867 to i32
  %v869 = zext i32 %v868 to i64
  %v870 = call i64 @llvm.fshl.i64(i64 %v864, i64 %v864, i64 7)
  %v871 = mul i64 %v870, 6364136223846793005
  %v872 = xor i64 %v871, %v869
  %v873 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 9), align 4
  %v874 = fcmp uno float %v873, %v873
  %v875 = select i1 %v874, float 1.000000e+00, float %v873
  %v876 = bitcast float %v875 to i32
  %v877 = zext i32 %v876 to i64
  %v878 = call i64 @llvm.fshl.i64(i64 %v872, i64 %v872, i64 7)
  %v879 = mul i64 %v878, 6364136223846793005
  %v880 = xor i64 %v879, %v877
  %v881 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 10), align 4
  %v882 = fcmp uno float %v881, %v881
  %v883 = select i1 %v882, float 1.000000e+00, float %v881
  %v884 = bitcast float %v883 to i32
  %v885 = zext i32 %v884 to i64
  %v886 = call i64 @llvm.fshl.i64(i64 %v880, i64 %v880, i64 7)
  %v887 = mul i64 %v886, 6364136223846793005
  %v888 = xor i64 %v887, %v885
  %v889 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 11), align 4
  %v890 = fcmp uno float %v889, %v889
  %v891 = select i1 %v890, float 1.000000e+00, float %v889
  %v892 = bitcast float %v891 to i32
  %v893 = zext i32 %v892 to i64
  %v894 = call i64 @llvm.fshl.i64(i64 %v888, i64 %v888, i64 7)
  %v895 = mul i64 %v894, 6364136223846793005
  %v896 = xor i64 %v895, %v893
  %v897 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 12), align 4
  %v898 = fcmp uno float %v897, %v897
  %v899 = select i1 %v898, float 1.000000e+00, float %v897
  %v900 = bitcast float %v899 to i32
  %v901 = zext i32 %v900 to i64
  %v902 = call i64 @llvm.fshl.i64(i64 %v896, i64 %v896, i64 7)
  %v903 = mul i64 %v902, 6364136223846793005
  %v904 = xor i64 %v903, %v901
  %v905 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 13), align 4
  %v906 = fcmp uno float %v905, %v905
  %v907 = select i1 %v906, float 1.000000e+00, float %v905
  %v908 = bitcast float %v907 to i32
  %v909 = zext i32 %v908 to i64
  %v910 = call i64 @llvm.fshl.i64(i64 %v904, i64 %v904, i64 7)
  %v911 = mul i64 %v910, 6364136223846793005
  %v912 = xor i64 %v911, %v909
  %v913 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 14), align 4
  %v914 = fcmp uno float %v913, %v913
  %v915 = select i1 %v914, float 1.000000e+00, float %v913
  %v916 = bitcast float %v915 to i32
  %v917 = zext i32 %v916 to i64
  %v918 = call i64 @llvm.fshl.i64(i64 %v912, i64 %v912, i64 7)
  %v919 = mul i64 %v918, 6364136223846793005
  %v920 = xor i64 %v919, %v917
  %v921 = load float, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 15), align 4
  %v922 = fcmp uno float %v921, %v921
  %v923 = select i1 %v922, float 1.000000e+00, float %v921
  %v924 = bitcast float %v923 to i32
  %v925 = zext i32 %v924 to i64
  %v926 = call i64 @llvm.fshl.i64(i64 %v920, i64 %v920, i64 7)
  %v927 = mul i64 %v926, 6364136223846793005
  %v928 = xor i64 %v927, %v925
  %9 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v928)
  ret i32 0
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

declare i32 @printf(ptr, ...)

define i128 @f1(i16 %v87) {
entry:
  %v88 = uitofp i16 %v87 to float
  %v89 = fdiv float 0.000000e+00, %v88
  %v106 = fcmp uno float %v89, %v88
  %v107 = select i1 %v106, float 1.000000e+00, float 0.000000e+00
  store float %v107, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 15), align 4
  ret i128 0
}

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
