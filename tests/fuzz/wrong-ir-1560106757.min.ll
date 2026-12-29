; ModuleID = 'llvm-link'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [32 x float] [float 0.000000e+00, float 1.000000e+00, float 5.000000e-01, float 0.000000e+00, float -0.000000e+00, float 0.000000e+00, float 5.000000e-01, float 0.000000e+00, float 1.024000e+03, float 5.000000e-01, float 1.024000e+03, float 1.000000e+06, float 1.000000e+00, float 3.000000e+00, float 3.000000e+00, float 1.000000e+06, float 1.024000e+03, float 1.000000e+06, float -0.000000e+00, float -0.000000e+00, float 5.000000e-01, float 1.000000e+06, float -7.250000e+00, float 1.000000e+00, float -0.000000e+00, float 1.000000e+00, float 1.024000e+03, float 5.000000e-01, float -7.250000e+00, float 1.000000e+06, float 5.000000e-01, float 0.000000e+00]
@g2 = global [8 x float] [float -7.250000e+00, float -7.250000e+00, float -1.500000e+00, float -0.000000e+00, float 5.000000e-01, float 0.000000e+00, float -0.000000e+00, float 1.000000e+00]
@fmt = constant [6 x i8] c"%llx\0A\00"
@g1 = global [32 x i128] [i128 9223372036854775807, i128 3, i128 9223372036854775807, i128 64, i128 9223372036854775807, i128 9223372036854775807, i128 -429221521633698327, i128 0, i128 3, i128 18014398509481984, i128 2199023255552, i128 1, i128 -9223372036854775808, i128 9223372036854775807, i128 1755654691268639097, i128 9223372036854775807, i128 -9223372036854775808, i128 -1, i128 2, i128 -1, i128 -1204208897283002396, i128 2674206558526188924, i128 -5196486348990467776, i128 -1, i128 9223372036854775807, i128 33554432, i128 4405087664917752657, i128 -9223372036854775808, i128 9223372036854775807, i128 -1, i128 9223372036854775807, i128 -1]

define i8 @f1(i32 %p0, i64 %p1, i32 %p2, double %p3, i32 %p4, i32 %p5, i1 %p6) {
entry:
  %v187 = and i64 %p1, 31
  %v188 = getelementptr inbounds float, ptr @g0, i64 %v187
  %v189 = trunc i32 %p4 to i16
  %v190 = sitofp i16 %v189 to float
  store float %v190, ptr %v188, align 4
  %v191 = or i32 %p0, 1
  %v192 = udiv i32 %p2, %v191
  %v193 = and i64 %p1, 7
  %v194 = getelementptr inbounds float, ptr @g2, i64 %v193
  %v195 = load float, ptr %v194, align 4
  store float %v195, ptr getelementptr inbounds ([8 x float], ptr @g2, i64 0, i64 3), align 4
  %v196 = add i64 %p1, %p1
  %v197 = fcmp ogt double %p3, %p3
  %v198 = lshr i16 %v189, 2
  %v199 = lshr i16 1024, 2
  %v200 = add nuw nsw i16 %v198, %v199
  %v201 = sub nsw i16 %v198, %v199
  %v202 = fcmp ult double %p3, %p3
  %v203 = select i1 %v202, i64 %p1, i64 %p1
  %v204 = fadd double %p3, %p3
  %v205 = or i1 %v202, %v197
  %v206 = fneg float %v190
  %v207 = and i64 %v196, 31
  %v208 = getelementptr inbounds float, ptr @g0, i64 %v207
  store float %v190, ptr %v208, align 4
  %v209 = and i32 3, 31
  %v210 = lshr i32 %p2, %v209
  %v211 = trunc i32 %v210 to i8
  %v212 = call i32 @f0(float %v190, i32 %p4, i8 %v211)
  br i1 %v205, label %b213, label %b215

b213:                                             ; preds = %entry
  %v216 = fadd double %v204, %v204
  %v217 = add i64 %v196, 3
  br label %b215

b215:                                             ; preds = %b213, %entry
  %v218 = phi double [ %v204, %entry ], [ %p3, %b213 ]
  %v219 = phi i64 [ 288230376151711744, %entry ], [ %v196, %b213 ]
  %v220 = call double @llvm.fabs.f64(double %v204)
  %v221 = call i64 @llvm.smin.i64(i64 %p1, i64 %p1)
  %v222 = fdiv float 1.000000e+00, %v190
  %v223 = and i64 %v221, 31
  %v224 = getelementptr inbounds i128, ptr @g1, i64 %v223
  %v225 = load i128, ptr %v224, align 16
  %v226 = sub i32 %v192, %p5
  %v227 = fadd double %v220, %p3
  %v228 = trunc i32 %p5 to i16
  %v229 = sitofp i16 %v228 to float
  %v230 = fcmp ord double %v227, %v218
  br label %b231

b231:                                             ; preds = %b242, %b215
  %i233 = phi i32 [ 0, %b215 ], [ %v246, %b242 ]
  %c234 = phi double [ %v204, %b215 ], [ 1.024000e+03, %b242 ]
  %c235 = phi i32 [ %v210, %b215 ], [ %v212, %b242 ]
  %c236 = phi double [ %v227, %b215 ], [ %v227, %b242 ]
  %v237 = call i16 @llvm.fptoui.sat.i16.f64(double 1.000000e+06)
  %v238 = call i32 @llvm.fshl.i32(i32 %c235, i32 %c235, i32 %p0)
  %v239 = icmp sgt i8 %v211, %v211
  %v240 = add i64 576460752303423488, %v203
  %v241 = udiv i16 %v200, 13423
  br i1 true, label %b232, label %b242

b242:                                             ; preds = %b231
  %v243 = and i64 %v219, 31
  %v244 = getelementptr inbounds float, ptr @g0, i64 %v243
  store float %v206, ptr %v244, align 4
  %v245 = call i1 @llvm.umax.i1(i1 %v239, i1 %v205)
  %v246 = add i32 %i233, 2
  %v247 = icmp ne i32 %v246, 30
  br i1 %v247, label %b231, label %b232

b232:                                             ; preds = %b242, %b231
  %v248 = phi i1 [ %v239, %b231 ], [ %v245, %b242 ]
  %v249 = phi i32 [ %v238, %b231 ], [ %v238, %b242 ]
  %v250 = mul i32 %v249, %v210
  %v251 = icmp sgt i32 %v212, -1
  %v252 = trunc i32 %p0 to i16
  %v253 = sitofp i16 %v252 to double
  store float %v222, ptr getelementptr inbounds ([8 x float], ptr @g2, i64 0, i64 3), align 4
  %v254 = call double @llvm.roundeven.f64(double %v218)
  %v255 = mul i64 %v219, -1530425590195416121
  %v256 = fmul float %v229, %v195
  %v257 = trunc i64 %v203 to i16
  %v258 = uitofp i16 %v257 to double
  %v259 = sub i32 %p4, %v212
  %v260 = and i64 %v203, 7
  %v261 = getelementptr inbounds float, ptr @g2, i64 %v260
  store float %v206, ptr %v261, align 4
  %v262 = sub i128 %v225, %v225
  %v263 = icmp sgt i8 %v211, %v211
  %v264 = select i1 %v263, i8 %v211, i8 -1
  %v265 = add i32 %v250, %p0
  %v266 = call i128 @llvm.abs.i128(i128 %v225, i1 false)
  %v267 = sub i32 %v226, %v259
  %v268 = and i64 %v221, 31
  %v269 = getelementptr inbounds i128, ptr @g1, i64 %v268
  %v270 = load i128, ptr %v269, align 16
  %v271 = lshr i64 %v203, 1
  %v272 = srem i64 %v271, 10000
  %v273 = add i64 %v255, -9223372036854775808
  br label %b274

b274:                                             ; preds = %b287, %b232
  %i276 = phi i32 [ 0, %b232 ], [ %v300, %b287 ]
  %c277 = phi float [ %v229, %b232 ], [ %v299, %b287 ]
  %c278 = phi double [ %v258, %b232 ], [ %c278, %b287 ]
  %c279 = phi float [ %v222, %b232 ], [ %v299, %b287 ]
  %c280 = phi i32 [ %v265, %b232 ], [ %v267, %b287 ]
  %v281 = fadd double %p3, -0.000000e+00
  %v282 = add i64 %v221, %v272
  %v283 = icmp uge i128 %v262, %v270
  %v284 = select i1 %v283, float %v229, float %c277
  br i1 %v263, label %b285, label %b286

b285:                                             ; preds = %b274
  %v288 = fneg float %c279
  %v289 = fcmp uno double %c278, %v281
  %v290 = select i1 %v289, double %v220, double %c278
  %v291 = lshr i32 %c280, 1
  %v292 = sdiv i32 %v291, 17
  %v293 = and i64 %v255, 31
  %v294 = getelementptr inbounds float, ptr @g0, i64 %v293
  %v295 = load float, ptr %v294, align 4
  %v296 = and i64 %v255, 31
  %v297 = getelementptr inbounds float, ptr @g0, i64 %v296
  %v298 = load float, ptr %v297, align 4
  br label %b287

b286:                                             ; preds = %b274
  br label %b287

b287:                                             ; preds = %b286, %b285
  %v299 = phi float [ %v288, %b285 ], [ %c277, %b286 ]
  %v300 = add i32 %i276, 3
  %v301 = icmp ne i32 %v300, 108
  br i1 %v301, label %b274, label %b275

b275:                                             ; preds = %b287
  %v302 = phi i32 [ %i276, %b287 ]
  %v303 = phi float [ %v284, %b287 ]
  %v304 = phi i32 [ %c280, %b287 ]
  ret i8 %v264
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smin.i64(i64, i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fptoui.sat.i16.f64(double) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.umax.i1(i1, i1) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.roundeven.f64(double) #0

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.abs.i128(i128, i1 immarg) #1

define float @f2(float %p0, float %p1) {
entry:
  %v305 = and i64 0, 31
  %v306 = getelementptr inbounds float, ptr @g0, i64 %v305
  %v307 = load float, ptr %v306, align 4
  store i128 1, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 3), align 16
  %v308 = call i64 @llvm.abs.i64(i64 -9223372036854775808, i1 false)
  %v309 = call i64 @llvm.bitreverse.i64(i64 %v308)
  %v310 = and i64 %v309, 31
  %v311 = getelementptr inbounds i128, ptr @g1, i64 %v310
  store i128 3550038858298725353, ptr %v311, align 16
  %v312 = fadd float %p0, 5.000000e-01
  %v313 = trunc i64 %v308 to i16
  %v314 = or i16 %v313, 1
  %v315 = urem i16 0, %v314
  %v316 = fsub float %v307, 3.000000e+00
  %v317 = sext i64 %v308 to i128
  %v318 = add i128 %v317, %v317
  %v319 = call i64 @llvm.ctpop.i64(i64 %v309)
  %v320 = add i64 %v308, %v309
  %v321 = trunc i64 %v319 to i16
  %v322 = uitofp i16 %v321 to double
  %v323 = fadd double 1.000000e+00, %v322
  %v324 = fmul double %v322, %v322
  %v325 = trunc i128 %v318 to i1
  br i1 %v325, label %b326, label %b328

b326:                                             ; preds = %entry
  %v329 = fcmp ugt float %p1, %v307
  %v330 = select i1 %v329, float %v307, float %v316
  %v331 = trunc i16 %v315 to i8
  %v332 = or i8 %v331, %v331
  %v333 = fdiv float %v307, %v316
  %v334 = zext i8 %v332 to i32
  %v335 = mul i32 %v334, %v334
  br label %b328

b328:                                             ; preds = %b326, %entry
  %v336 = phi i32 [ 2147483647, %entry ], [ %v334, %b326 ]
  %v337 = call { i16, i1 } @llvm.umul.with.overflow.i16(i16 %v315, i16 %v313)
  %v338 = extractvalue { i16, i1 } %v337, 0
  %v339 = extractvalue { i16, i1 } %v337, 1
  %v340 = icmp uge i64 %v308, %v309
  %v341 = select i1 %v340, i64 %v319, i64 %v320
  %v342 = trunc i128 %v317 to i16
  %v343 = sitofp i16 %v342 to double
  %v344 = fmul double %v323, %v322
  br i1 %v339, label %b345, label %b347

b345:                                             ; preds = %b328
  %v348 = and i64 %v319, 31
  %v349 = getelementptr inbounds float, ptr @g0, i64 %v348
  store float 3.000000e+00, ptr %v349, align 4
  %v350 = and i64 %v320, 31
  %v351 = getelementptr inbounds float, ptr @g0, i64 %v350
  %v352 = load float, ptr %v351, align 4
  %v353 = and i32 %v336, 15
  switch i32 %v353, label %b355 [
    i32 2, label %b356
    i32 0, label %b357
    i32 7, label %b356
    i32 9, label %b357
    i32 4, label %b356
  ]

b356:                                             ; preds = %b345, %b345, %b345
  %v358 = trunc i16 %v338 to i8
  %v359 = add i8 %v358, %v358
  %v360 = and i64 %v319, 7
  %v361 = getelementptr inbounds float, ptr @g2, i64 %v360
  store float %p1, ptr %v361, align 4
  %v362 = or i32 %v336, 1
  %v363 = lshr i32 -2147483648, 1
  %v364 = sdiv i32 %v363, %v362
  br label %b354

b357:                                             ; preds = %b345, %b345
  %v365 = trunc i64 %v320 to i32
  br label %b354

b355:                                             ; preds = %b345
  %v366 = call i32 @llvm.bitreverse.i32(i32 %v336)
  %v367 = call double @llvm.fabs.f64(double %v344)
  br label %b354

b354:                                             ; preds = %b355, %b357, %b356
  %v368 = phi i8 [ %v358, %b356 ], [ 1, %b357 ], [ 2, %b355 ]
  %v369 = add i1 %v339, %v339
  br label %b347

b347:                                             ; preds = %b354, %b328
  %v370 = phi float [ %v312, %b328 ], [ %v316, %b354 ]
  %v371 = phi i1 [ %v325, %b328 ], [ %v339, %b354 ]
  %v372 = phi i8 [ 3, %b328 ], [ 16, %b354 ]
  %v373 = and i64 %v341, 31
  %v374 = getelementptr inbounds float, ptr @g0, i64 %v373
  %v375 = load float, ptr %v374, align 4
  br i1 true, label %b376, label %b377

b376:                                             ; preds = %b347
  %v379 = sub i64 %v309, %v319
  %v380 = fpext float 1.024000e+03 to double
  br label %b378

b377:                                             ; preds = %b347
  br label %b378

b378:                                             ; preds = %b377, %b376
  %v381 = phi i64 [ %v320, %b376 ], [ %v320, %b377 ]
  ret float %v312
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.umul.with.overflow.i16(i16, i16) #0

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #0

define i32 @main() {
entry:
  %v382 = call i32 @f0(float 5.000000e-01, i32 -2147483648, i8 -1)
  %v383 = zext i32 %v382 to i64
  %v384 = call i64 @llvm.fshl.i64(i64 1, i64 1, i64 7)
  %v385 = mul i64 %v384, 6364136223846793005
  %v386 = xor i64 %v385, %v383
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v386)
  %v387 = call i8 @f1(i32 -1, i64 -9223372036854775808, i32 -1, double 1.000000e+00, i32 2147483647, i32 65536, i1 true)
  %v388 = zext i8 %v387 to i64
  %v389 = call i64 @llvm.fshl.i64(i64 %v386, i64 %v386, i64 7)
  %v390 = mul i64 %v389, 6364136223846793005
  %v391 = xor i64 %v390, %v388
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v391)
  %v392 = call i8 @f1(i32 -1, i64 9223372036854775807, i32 -2147483648, double 1.000000e+06, i32 -2147483648, i32 -1, i1 true)
  %v393 = zext i8 %v392 to i64
  %v394 = call i64 @llvm.fshl.i64(i64 %v391, i64 %v391, i64 7)
  %v395 = mul i64 %v394, 6364136223846793005
  %v396 = xor i64 %v395, %v393
  %2 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v396)
  %v397 = call float @f2(float 1.000000e+00, float 1.024000e+03)
  %v398 = fcmp uno float %v397, %v397
  %v399 = select i1 %v398, float 1.000000e+00, float %v397
  %v400 = bitcast float %v399 to i32
  %v401 = zext i32 %v400 to i64
  %v402 = call i64 @llvm.fshl.i64(i64 %v396, i64 %v396, i64 7)
  %v403 = mul i64 %v402, 6364136223846793005
  %v404 = xor i64 %v403, %v401
  %3 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v404)
  %v405 = call float @f2(float 1.024000e+03, float 0.000000e+00)
  %v406 = fcmp uno float %v405, %v405
  %v407 = select i1 %v406, float 1.000000e+00, float %v405
  %v408 = bitcast float %v407 to i32
  %v409 = zext i32 %v408 to i64
  %v410 = call i64 @llvm.fshl.i64(i64 %v404, i64 %v404, i64 7)
  %v411 = mul i64 %v410, 6364136223846793005
  %v412 = xor i64 %v411, %v409
  %4 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v412)
  %v413 = load float, ptr @g0, align 4
  %v414 = fcmp uno float %v413, %v413
  %v415 = select i1 %v414, float 1.000000e+00, float %v413
  %v416 = bitcast float %v415 to i32
  %v417 = zext i32 %v416 to i64
  %v418 = call i64 @llvm.fshl.i64(i64 %v412, i64 %v412, i64 7)
  %v419 = mul i64 %v418, 6364136223846793005
  %v420 = xor i64 %v419, %v417
  %v421 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 1), align 4
  %v422 = fcmp uno float %v421, %v421
  %v423 = select i1 %v422, float 1.000000e+00, float %v421
  %v424 = bitcast float %v423 to i32
  %v425 = zext i32 %v424 to i64
  %v426 = call i64 @llvm.fshl.i64(i64 %v420, i64 %v420, i64 7)
  %v427 = mul i64 %v426, 6364136223846793005
  %v428 = xor i64 %v427, %v425
  %v429 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 2), align 4
  %v430 = fcmp uno float %v429, %v429
  %v431 = select i1 %v430, float 1.000000e+00, float %v429
  %v432 = bitcast float %v431 to i32
  %v433 = zext i32 %v432 to i64
  %v434 = call i64 @llvm.fshl.i64(i64 %v428, i64 %v428, i64 7)
  %v435 = mul i64 %v434, 6364136223846793005
  %v436 = xor i64 %v435, %v433
  %v437 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 3), align 4
  %v438 = fcmp uno float %v437, %v437
  %v439 = select i1 %v438, float 1.000000e+00, float %v437
  %v440 = bitcast float %v439 to i32
  %v441 = zext i32 %v440 to i64
  %v442 = call i64 @llvm.fshl.i64(i64 %v436, i64 %v436, i64 7)
  %v443 = mul i64 %v442, 6364136223846793005
  %v444 = xor i64 %v443, %v441
  %v445 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 4), align 4
  %v446 = fcmp uno float %v445, %v445
  %v447 = select i1 %v446, float 1.000000e+00, float %v445
  %v448 = bitcast float %v447 to i32
  %v449 = zext i32 %v448 to i64
  %v450 = call i64 @llvm.fshl.i64(i64 %v444, i64 %v444, i64 7)
  %v451 = mul i64 %v450, 6364136223846793005
  %v452 = xor i64 %v451, %v449
  %v453 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 5), align 4
  %v454 = fcmp uno float %v453, %v453
  %v455 = select i1 %v454, float 1.000000e+00, float %v453
  %v456 = bitcast float %v455 to i32
  %v457 = zext i32 %v456 to i64
  %v458 = call i64 @llvm.fshl.i64(i64 %v452, i64 %v452, i64 7)
  %v459 = mul i64 %v458, 6364136223846793005
  %v460 = xor i64 %v459, %v457
  %v461 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 6), align 4
  %v462 = fcmp uno float %v461, %v461
  %v463 = select i1 %v462, float 1.000000e+00, float %v461
  %v464 = bitcast float %v463 to i32
  %v465 = zext i32 %v464 to i64
  %v466 = call i64 @llvm.fshl.i64(i64 %v460, i64 %v460, i64 7)
  %v467 = mul i64 %v466, 6364136223846793005
  %v468 = xor i64 %v467, %v465
  %v469 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 7), align 4
  %v470 = fcmp uno float %v469, %v469
  %v471 = select i1 %v470, float 1.000000e+00, float %v469
  %v472 = bitcast float %v471 to i32
  %v473 = zext i32 %v472 to i64
  %v474 = call i64 @llvm.fshl.i64(i64 %v468, i64 %v468, i64 7)
  %v475 = mul i64 %v474, 6364136223846793005
  %v476 = xor i64 %v475, %v473
  %v477 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 8), align 4
  %v478 = fcmp uno float %v477, %v477
  %v479 = select i1 %v478, float 1.000000e+00, float %v477
  %v480 = bitcast float %v479 to i32
  %v481 = zext i32 %v480 to i64
  %v482 = call i64 @llvm.fshl.i64(i64 %v476, i64 %v476, i64 7)
  %v483 = mul i64 %v482, 6364136223846793005
  %v484 = xor i64 %v483, %v481
  %v485 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 9), align 4
  %v486 = fcmp uno float %v485, %v485
  %v487 = select i1 %v486, float 1.000000e+00, float %v485
  %v488 = bitcast float %v487 to i32
  %v489 = zext i32 %v488 to i64
  %v490 = call i64 @llvm.fshl.i64(i64 %v484, i64 %v484, i64 7)
  %v491 = mul i64 %v490, 6364136223846793005
  %v492 = xor i64 %v491, %v489
  %v493 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 10), align 4
  %v494 = fcmp uno float %v493, %v493
  %v495 = select i1 %v494, float 1.000000e+00, float %v493
  %v496 = bitcast float %v495 to i32
  %v497 = zext i32 %v496 to i64
  %v498 = call i64 @llvm.fshl.i64(i64 %v492, i64 %v492, i64 7)
  %v499 = mul i64 %v498, 6364136223846793005
  %v500 = xor i64 %v499, %v497
  %v501 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 11), align 4
  %v502 = fcmp uno float %v501, %v501
  %v503 = select i1 %v502, float 1.000000e+00, float %v501
  %v504 = bitcast float %v503 to i32
  %v505 = zext i32 %v504 to i64
  %v506 = call i64 @llvm.fshl.i64(i64 %v500, i64 %v500, i64 7)
  %v507 = mul i64 %v506, 6364136223846793005
  %v508 = xor i64 %v507, %v505
  %v509 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 12), align 4
  %v510 = fcmp uno float %v509, %v509
  %v511 = select i1 %v510, float 1.000000e+00, float %v509
  %v512 = bitcast float %v511 to i32
  %v513 = zext i32 %v512 to i64
  %v514 = call i64 @llvm.fshl.i64(i64 %v508, i64 %v508, i64 7)
  %v515 = mul i64 %v514, 6364136223846793005
  %v516 = xor i64 %v515, %v513
  %v517 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 13), align 4
  %v518 = fcmp uno float %v517, %v517
  %v519 = select i1 %v518, float 1.000000e+00, float %v517
  %v520 = bitcast float %v519 to i32
  %v521 = zext i32 %v520 to i64
  %v522 = call i64 @llvm.fshl.i64(i64 %v516, i64 %v516, i64 7)
  %v523 = mul i64 %v522, 6364136223846793005
  %v524 = xor i64 %v523, %v521
  %v525 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 14), align 4
  %v526 = fcmp uno float %v525, %v525
  %v527 = select i1 %v526, float 1.000000e+00, float %v525
  %v528 = bitcast float %v527 to i32
  %v529 = zext i32 %v528 to i64
  %v530 = call i64 @llvm.fshl.i64(i64 %v524, i64 %v524, i64 7)
  %v531 = mul i64 %v530, 6364136223846793005
  %v532 = xor i64 %v531, %v529
  %v533 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 15), align 4
  %v534 = fcmp uno float %v533, %v533
  %v535 = select i1 %v534, float 1.000000e+00, float %v533
  %v536 = bitcast float %v535 to i32
  %v537 = zext i32 %v536 to i64
  %v538 = call i64 @llvm.fshl.i64(i64 %v532, i64 %v532, i64 7)
  %v539 = mul i64 %v538, 6364136223846793005
  %v540 = xor i64 %v539, %v537
  %v541 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 16), align 4
  %v542 = fcmp uno float %v541, %v541
  %v543 = select i1 %v542, float 1.000000e+00, float %v541
  %v544 = bitcast float %v543 to i32
  %v545 = zext i32 %v544 to i64
  %v546 = call i64 @llvm.fshl.i64(i64 %v540, i64 %v540, i64 7)
  %v547 = mul i64 %v546, 6364136223846793005
  %v548 = xor i64 %v547, %v545
  %v549 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 17), align 4
  %v550 = fcmp uno float %v549, %v549
  %v551 = select i1 %v550, float 1.000000e+00, float %v549
  %v552 = bitcast float %v551 to i32
  %v553 = zext i32 %v552 to i64
  %v554 = call i64 @llvm.fshl.i64(i64 %v548, i64 %v548, i64 7)
  %v555 = mul i64 %v554, 6364136223846793005
  %v556 = xor i64 %v555, %v553
  %v557 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 18), align 4
  %v558 = fcmp uno float %v557, %v557
  %v559 = select i1 %v558, float 1.000000e+00, float %v557
  %v560 = bitcast float %v559 to i32
  %v561 = zext i32 %v560 to i64
  %v562 = call i64 @llvm.fshl.i64(i64 %v556, i64 %v556, i64 7)
  %v563 = mul i64 %v562, 6364136223846793005
  %v564 = xor i64 %v563, %v561
  %v565 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 19), align 4
  %v566 = fcmp uno float %v565, %v565
  %v567 = select i1 %v566, float 1.000000e+00, float %v565
  %v568 = bitcast float %v567 to i32
  %v569 = zext i32 %v568 to i64
  %v570 = call i64 @llvm.fshl.i64(i64 %v564, i64 %v564, i64 7)
  %v571 = mul i64 %v570, 6364136223846793005
  %v572 = xor i64 %v571, %v569
  %v573 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 20), align 4
  %v574 = fcmp uno float %v573, %v573
  %v575 = select i1 %v574, float 1.000000e+00, float %v573
  %v576 = bitcast float %v575 to i32
  %v577 = zext i32 %v576 to i64
  %v578 = call i64 @llvm.fshl.i64(i64 %v572, i64 %v572, i64 7)
  %v579 = mul i64 %v578, 6364136223846793005
  %v580 = xor i64 %v579, %v577
  %v581 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 21), align 4
  %v582 = fcmp uno float %v581, %v581
  %v583 = select i1 %v582, float 1.000000e+00, float %v581
  %v584 = bitcast float %v583 to i32
  %v585 = zext i32 %v584 to i64
  %v586 = call i64 @llvm.fshl.i64(i64 %v580, i64 %v580, i64 7)
  %v587 = mul i64 %v586, 6364136223846793005
  %v588 = xor i64 %v587, %v585
  %v589 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 22), align 4
  %v590 = fcmp uno float %v589, %v589
  %v591 = select i1 %v590, float 1.000000e+00, float %v589
  %v592 = bitcast float %v591 to i32
  %v593 = zext i32 %v592 to i64
  %v594 = call i64 @llvm.fshl.i64(i64 %v588, i64 %v588, i64 7)
  %v595 = mul i64 %v594, 6364136223846793005
  %v596 = xor i64 %v595, %v593
  %v597 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 23), align 4
  %v598 = fcmp uno float %v597, %v597
  %v599 = select i1 %v598, float 1.000000e+00, float %v597
  %v600 = bitcast float %v599 to i32
  %v601 = zext i32 %v600 to i64
  %v602 = call i64 @llvm.fshl.i64(i64 %v596, i64 %v596, i64 7)
  %v603 = mul i64 %v602, 6364136223846793005
  %v604 = xor i64 %v603, %v601
  %v605 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 24), align 4
  %v606 = fcmp uno float %v605, %v605
  %v607 = select i1 %v606, float 1.000000e+00, float %v605
  %v608 = bitcast float %v607 to i32
  %v609 = zext i32 %v608 to i64
  %v610 = call i64 @llvm.fshl.i64(i64 %v604, i64 %v604, i64 7)
  %v611 = mul i64 %v610, 6364136223846793005
  %v612 = xor i64 %v611, %v609
  %v613 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 25), align 4
  %v614 = fcmp uno float %v613, %v613
  %v615 = select i1 %v614, float 1.000000e+00, float %v613
  %v616 = bitcast float %v615 to i32
  %v617 = zext i32 %v616 to i64
  %v618 = call i64 @llvm.fshl.i64(i64 %v612, i64 %v612, i64 7)
  %v619 = mul i64 %v618, 6364136223846793005
  %v620 = xor i64 %v619, %v617
  %v621 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 26), align 4
  %v622 = fcmp uno float %v621, %v621
  %v623 = select i1 %v622, float 1.000000e+00, float %v621
  %v624 = bitcast float %v623 to i32
  %v625 = zext i32 %v624 to i64
  %v626 = call i64 @llvm.fshl.i64(i64 %v620, i64 %v620, i64 7)
  %v627 = mul i64 %v626, 6364136223846793005
  %v628 = xor i64 %v627, %v625
  %v629 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 27), align 4
  %v630 = fcmp uno float %v629, %v629
  %v631 = select i1 %v630, float 1.000000e+00, float %v629
  %v632 = bitcast float %v631 to i32
  %v633 = zext i32 %v632 to i64
  %v634 = call i64 @llvm.fshl.i64(i64 %v628, i64 %v628, i64 7)
  %v635 = mul i64 %v634, 6364136223846793005
  %v636 = xor i64 %v635, %v633
  %v637 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 28), align 4
  %v638 = fcmp uno float %v637, %v637
  %v639 = select i1 %v638, float 1.000000e+00, float %v637
  %v640 = bitcast float %v639 to i32
  %v641 = zext i32 %v640 to i64
  %v642 = call i64 @llvm.fshl.i64(i64 %v636, i64 %v636, i64 7)
  %v643 = mul i64 %v642, 6364136223846793005
  %v644 = xor i64 %v643, %v641
  %v645 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 29), align 4
  %v646 = fcmp uno float %v645, %v645
  %v647 = select i1 %v646, float 1.000000e+00, float %v645
  %v648 = bitcast float %v647 to i32
  %v649 = zext i32 %v648 to i64
  %v650 = call i64 @llvm.fshl.i64(i64 %v644, i64 %v644, i64 7)
  %v651 = mul i64 %v650, 6364136223846793005
  %v652 = xor i64 %v651, %v649
  %v653 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 30), align 4
  %v654 = fcmp uno float %v653, %v653
  %v655 = select i1 %v654, float 1.000000e+00, float %v653
  %v656 = bitcast float %v655 to i32
  %v657 = zext i32 %v656 to i64
  %v658 = call i64 @llvm.fshl.i64(i64 %v652, i64 %v652, i64 7)
  %v659 = mul i64 %v658, 6364136223846793005
  %v660 = xor i64 %v659, %v657
  %v661 = load float, ptr getelementptr inbounds ([32 x float], ptr @g0, i64 0, i64 31), align 4
  %v662 = fcmp uno float %v661, %v661
  %v663 = select i1 %v662, float 1.000000e+00, float %v661
  %v664 = bitcast float %v663 to i32
  %v665 = zext i32 %v664 to i64
  %v666 = call i64 @llvm.fshl.i64(i64 %v660, i64 %v660, i64 7)
  %v667 = mul i64 %v666, 6364136223846793005
  %v668 = xor i64 %v667, %v665
  %5 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v668)
  %v669 = load i128, ptr @g1, align 16
  %v670 = lshr i128 %v669, 64
  %v671 = trunc i128 %v670 to i64
  %v672 = trunc i128 %v669 to i64
  %v673 = xor i64 %v671, %v672
  %v674 = call i64 @llvm.fshl.i64(i64 %v668, i64 %v668, i64 7)
  %v675 = mul i64 %v674, 6364136223846793005
  %v676 = xor i64 %v675, %v673
  %v677 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 1), align 16
  %v678 = lshr i128 %v677, 64
  %v679 = trunc i128 %v678 to i64
  %v680 = trunc i128 %v677 to i64
  %v681 = xor i64 %v679, %v680
  %v682 = call i64 @llvm.fshl.i64(i64 %v676, i64 %v676, i64 7)
  %v683 = mul i64 %v682, 6364136223846793005
  %v684 = xor i64 %v683, %v681
  %v685 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 2), align 16
  %v686 = lshr i128 %v685, 64
  %v687 = trunc i128 %v686 to i64
  %v688 = trunc i128 %v685 to i64
  %v689 = xor i64 %v687, %v688
  %v690 = call i64 @llvm.fshl.i64(i64 %v684, i64 %v684, i64 7)
  %v691 = mul i64 %v690, 6364136223846793005
  %v692 = xor i64 %v691, %v689
  %v693 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 3), align 16
  %v694 = lshr i128 %v693, 64
  %v695 = trunc i128 %v694 to i64
  %v696 = trunc i128 %v693 to i64
  %v697 = xor i64 %v695, %v696
  %v698 = call i64 @llvm.fshl.i64(i64 %v692, i64 %v692, i64 7)
  %v699 = mul i64 %v698, 6364136223846793005
  %v700 = xor i64 %v699, %v697
  %v701 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 4), align 16
  %v702 = lshr i128 %v701, 64
  %v703 = trunc i128 %v702 to i64
  %v704 = trunc i128 %v701 to i64
  %v705 = xor i64 %v703, %v704
  %v706 = call i64 @llvm.fshl.i64(i64 %v700, i64 %v700, i64 7)
  %v707 = mul i64 %v706, 6364136223846793005
  %v708 = xor i64 %v707, %v705
  %v709 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 5), align 16
  %v710 = lshr i128 %v709, 64
  %v711 = trunc i128 %v710 to i64
  %v712 = trunc i128 %v709 to i64
  %v713 = xor i64 %v711, %v712
  %v714 = call i64 @llvm.fshl.i64(i64 %v708, i64 %v708, i64 7)
  %v715 = mul i64 %v714, 6364136223846793005
  %v716 = xor i64 %v715, %v713
  %v717 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 6), align 16
  %v718 = lshr i128 %v717, 64
  %v719 = trunc i128 %v718 to i64
  %v720 = trunc i128 %v717 to i64
  %v721 = xor i64 %v719, %v720
  %v722 = call i64 @llvm.fshl.i64(i64 %v716, i64 %v716, i64 7)
  %v723 = mul i64 %v722, 6364136223846793005
  %v724 = xor i64 %v723, %v721
  %v725 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 7), align 16
  %v726 = lshr i128 %v725, 64
  %v727 = trunc i128 %v726 to i64
  %v728 = trunc i128 %v725 to i64
  %v729 = xor i64 %v727, %v728
  %v730 = call i64 @llvm.fshl.i64(i64 %v724, i64 %v724, i64 7)
  %v731 = mul i64 %v730, 6364136223846793005
  %v732 = xor i64 %v731, %v729
  %v733 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 8), align 16
  %v734 = lshr i128 %v733, 64
  %v735 = trunc i128 %v734 to i64
  %v736 = trunc i128 %v733 to i64
  %v737 = xor i64 %v735, %v736
  %v738 = call i64 @llvm.fshl.i64(i64 %v732, i64 %v732, i64 7)
  %v739 = mul i64 %v738, 6364136223846793005
  %v740 = xor i64 %v739, %v737
  %v741 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 9), align 16
  %v742 = lshr i128 %v741, 64
  %v743 = trunc i128 %v742 to i64
  %v744 = trunc i128 %v741 to i64
  %v745 = xor i64 %v743, %v744
  %v746 = call i64 @llvm.fshl.i64(i64 %v740, i64 %v740, i64 7)
  %v747 = mul i64 %v746, 6364136223846793005
  %v748 = xor i64 %v747, %v745
  %v749 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 10), align 16
  %v750 = lshr i128 %v749, 64
  %v751 = trunc i128 %v750 to i64
  %v752 = trunc i128 %v749 to i64
  %v753 = xor i64 %v751, %v752
  %v754 = call i64 @llvm.fshl.i64(i64 %v748, i64 %v748, i64 7)
  %v755 = mul i64 %v754, 6364136223846793005
  %v756 = xor i64 %v755, %v753
  %v757 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 11), align 16
  %v758 = lshr i128 %v757, 64
  %v759 = trunc i128 %v758 to i64
  %v760 = trunc i128 %v757 to i64
  %v761 = xor i64 %v759, %v760
  %v762 = call i64 @llvm.fshl.i64(i64 %v756, i64 %v756, i64 7)
  %v763 = mul i64 %v762, 6364136223846793005
  %v764 = xor i64 %v763, %v761
  %v765 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 12), align 16
  %v766 = lshr i128 %v765, 64
  %v767 = trunc i128 %v766 to i64
  %v768 = trunc i128 %v765 to i64
  %v769 = xor i64 %v767, %v768
  %v770 = call i64 @llvm.fshl.i64(i64 %v764, i64 %v764, i64 7)
  %v771 = mul i64 %v770, 6364136223846793005
  %v772 = xor i64 %v771, %v769
  %v773 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 13), align 16
  %v774 = lshr i128 %v773, 64
  %v775 = trunc i128 %v774 to i64
  %v776 = trunc i128 %v773 to i64
  %v777 = xor i64 %v775, %v776
  %v778 = call i64 @llvm.fshl.i64(i64 %v772, i64 %v772, i64 7)
  %v779 = mul i64 %v778, 6364136223846793005
  %v780 = xor i64 %v779, %v777
  %v781 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 14), align 16
  %v782 = lshr i128 %v781, 64
  %v783 = trunc i128 %v782 to i64
  %v784 = trunc i128 %v781 to i64
  %v785 = xor i64 %v783, %v784
  %v786 = call i64 @llvm.fshl.i64(i64 %v780, i64 %v780, i64 7)
  %v787 = mul i64 %v786, 6364136223846793005
  %v788 = xor i64 %v787, %v785
  %v789 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 15), align 16
  %v790 = lshr i128 %v789, 64
  %v791 = trunc i128 %v790 to i64
  %v792 = trunc i128 %v789 to i64
  %v793 = xor i64 %v791, %v792
  %v794 = call i64 @llvm.fshl.i64(i64 %v788, i64 %v788, i64 7)
  %v795 = mul i64 %v794, 6364136223846793005
  %v796 = xor i64 %v795, %v793
  %v797 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 16), align 16
  %v798 = lshr i128 %v797, 64
  %v799 = trunc i128 %v798 to i64
  %v800 = trunc i128 %v797 to i64
  %v801 = xor i64 %v799, %v800
  %v802 = call i64 @llvm.fshl.i64(i64 %v796, i64 %v796, i64 7)
  %v803 = mul i64 %v802, 6364136223846793005
  %v804 = xor i64 %v803, %v801
  %v805 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 17), align 16
  %v806 = lshr i128 %v805, 64
  %v807 = trunc i128 %v806 to i64
  %v808 = trunc i128 %v805 to i64
  %v809 = xor i64 %v807, %v808
  %v810 = call i64 @llvm.fshl.i64(i64 %v804, i64 %v804, i64 7)
  %v811 = mul i64 %v810, 6364136223846793005
  %v812 = xor i64 %v811, %v809
  %v813 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 18), align 16
  %v814 = lshr i128 %v813, 64
  %v815 = trunc i128 %v814 to i64
  %v816 = trunc i128 %v813 to i64
  %v817 = xor i64 %v815, %v816
  %v818 = call i64 @llvm.fshl.i64(i64 %v812, i64 %v812, i64 7)
  %v819 = mul i64 %v818, 6364136223846793005
  %v820 = xor i64 %v819, %v817
  %v821 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 19), align 16
  %v822 = lshr i128 %v821, 64
  %v823 = trunc i128 %v822 to i64
  %v824 = trunc i128 %v821 to i64
  %v825 = xor i64 %v823, %v824
  %v826 = call i64 @llvm.fshl.i64(i64 %v820, i64 %v820, i64 7)
  %v827 = mul i64 %v826, 6364136223846793005
  %v828 = xor i64 %v827, %v825
  %v829 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 20), align 16
  %v830 = lshr i128 %v829, 64
  %v831 = trunc i128 %v830 to i64
  %v832 = trunc i128 %v829 to i64
  %v833 = xor i64 %v831, %v832
  %v834 = call i64 @llvm.fshl.i64(i64 %v828, i64 %v828, i64 7)
  %v835 = mul i64 %v834, 6364136223846793005
  %v836 = xor i64 %v835, %v833
  %v837 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 21), align 16
  %v838 = lshr i128 %v837, 64
  %v839 = trunc i128 %v838 to i64
  %v840 = trunc i128 %v837 to i64
  %v841 = xor i64 %v839, %v840
  %v842 = call i64 @llvm.fshl.i64(i64 %v836, i64 %v836, i64 7)
  %v843 = mul i64 %v842, 6364136223846793005
  %v844 = xor i64 %v843, %v841
  %v845 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 22), align 16
  %v846 = lshr i128 %v845, 64
  %v847 = trunc i128 %v846 to i64
  %v848 = trunc i128 %v845 to i64
  %v849 = xor i64 %v847, %v848
  %v850 = call i64 @llvm.fshl.i64(i64 %v844, i64 %v844, i64 7)
  %v851 = mul i64 %v850, 6364136223846793005
  %v852 = xor i64 %v851, %v849
  %v853 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 23), align 16
  %v854 = lshr i128 %v853, 64
  %v855 = trunc i128 %v854 to i64
  %v856 = trunc i128 %v853 to i64
  %v857 = xor i64 %v855, %v856
  %v858 = call i64 @llvm.fshl.i64(i64 %v852, i64 %v852, i64 7)
  %v859 = mul i64 %v858, 6364136223846793005
  %v860 = xor i64 %v859, %v857
  %v861 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 24), align 16
  %v862 = lshr i128 %v861, 64
  %v863 = trunc i128 %v862 to i64
  %v864 = trunc i128 %v861 to i64
  %v865 = xor i64 %v863, %v864
  %v866 = call i64 @llvm.fshl.i64(i64 %v860, i64 %v860, i64 7)
  %v867 = mul i64 %v866, 6364136223846793005
  %v868 = xor i64 %v867, %v865
  %v869 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 25), align 16
  %v870 = lshr i128 %v869, 64
  %v871 = trunc i128 %v870 to i64
  %v872 = trunc i128 %v869 to i64
  %v873 = xor i64 %v871, %v872
  %v874 = call i64 @llvm.fshl.i64(i64 %v868, i64 %v868, i64 7)
  %v875 = mul i64 %v874, 6364136223846793005
  %v876 = xor i64 %v875, %v873
  %v877 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 26), align 16
  %v878 = lshr i128 %v877, 64
  %v879 = trunc i128 %v878 to i64
  %v880 = trunc i128 %v877 to i64
  %v881 = xor i64 %v879, %v880
  %v882 = call i64 @llvm.fshl.i64(i64 %v876, i64 %v876, i64 7)
  %v883 = mul i64 %v882, 6364136223846793005
  %v884 = xor i64 %v883, %v881
  %v885 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 27), align 16
  %v886 = lshr i128 %v885, 64
  %v887 = trunc i128 %v886 to i64
  %v888 = trunc i128 %v885 to i64
  %v889 = xor i64 %v887, %v888
  %v890 = call i64 @llvm.fshl.i64(i64 %v884, i64 %v884, i64 7)
  %v891 = mul i64 %v890, 6364136223846793005
  %v892 = xor i64 %v891, %v889
  %v893 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 28), align 16
  %v894 = lshr i128 %v893, 64
  %v895 = trunc i128 %v894 to i64
  %v896 = trunc i128 %v893 to i64
  %v897 = xor i64 %v895, %v896
  %v898 = call i64 @llvm.fshl.i64(i64 %v892, i64 %v892, i64 7)
  %v899 = mul i64 %v898, 6364136223846793005
  %v900 = xor i64 %v899, %v897
  %v901 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 29), align 16
  %v902 = lshr i128 %v901, 64
  %v903 = trunc i128 %v902 to i64
  %v904 = trunc i128 %v901 to i64
  %v905 = xor i64 %v903, %v904
  %v906 = call i64 @llvm.fshl.i64(i64 %v900, i64 %v900, i64 7)
  %v907 = mul i64 %v906, 6364136223846793005
  %v908 = xor i64 %v907, %v905
  %v909 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 30), align 16
  %v910 = lshr i128 %v909, 64
  %v911 = trunc i128 %v910 to i64
  %v912 = trunc i128 %v909 to i64
  %v913 = xor i64 %v911, %v912
  %v914 = call i64 @llvm.fshl.i64(i64 %v908, i64 %v908, i64 7)
  %v915 = mul i64 %v914, 6364136223846793005
  %v916 = xor i64 %v915, %v913
  %v917 = load i128, ptr getelementptr inbounds ([32 x i128], ptr @g1, i64 0, i64 31), align 16
  %v918 = lshr i128 %v917, 64
  %v919 = trunc i128 %v918 to i64
  %v920 = trunc i128 %v917 to i64
  %v921 = xor i64 %v919, %v920
  %v922 = call i64 @llvm.fshl.i64(i64 %v916, i64 %v916, i64 7)
  %v923 = mul i64 %v922, 6364136223846793005
  %v924 = xor i64 %v923, %v921
  %6 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v924)
  %v925 = load float, ptr @g2, align 4
  %v926 = fcmp uno float %v925, %v925
  %v927 = select i1 %v926, float 1.000000e+00, float %v925
  %v928 = bitcast float %v927 to i32
  %v929 = zext i32 %v928 to i64
  %v930 = call i64 @llvm.fshl.i64(i64 %v924, i64 %v924, i64 7)
  %v931 = mul i64 %v930, 6364136223846793005
  %v932 = xor i64 %v931, %v929
  %v933 = load float, ptr getelementptr inbounds ([8 x float], ptr @g2, i64 0, i64 1), align 4
  %v934 = fcmp uno float %v933, %v933
  %v935 = select i1 %v934, float 1.000000e+00, float %v933
  %v936 = bitcast float %v935 to i32
  %v937 = zext i32 %v936 to i64
  %v938 = call i64 @llvm.fshl.i64(i64 %v932, i64 %v932, i64 7)
  %v939 = mul i64 %v938, 6364136223846793005
  %v940 = xor i64 %v939, %v937
  %v941 = load float, ptr getelementptr inbounds ([8 x float], ptr @g2, i64 0, i64 2), align 4
  %v942 = fcmp uno float %v941, %v941
  %v943 = select i1 %v942, float 1.000000e+00, float %v941
  %v944 = bitcast float %v943 to i32
  %v945 = zext i32 %v944 to i64
  %v946 = call i64 @llvm.fshl.i64(i64 %v940, i64 %v940, i64 7)
  %v947 = mul i64 %v946, 6364136223846793005
  %v948 = xor i64 %v947, %v945
  %v949 = load float, ptr getelementptr inbounds ([8 x float], ptr @g2, i64 0, i64 3), align 4
  %v950 = fcmp uno float %v949, %v949
  %v951 = select i1 %v950, float 1.000000e+00, float %v949
  %v952 = bitcast float %v951 to i32
  %v953 = zext i32 %v952 to i64
  %v954 = call i64 @llvm.fshl.i64(i64 %v948, i64 %v948, i64 7)
  %v955 = mul i64 %v954, 6364136223846793005
  %v956 = xor i64 %v955, %v953
  %v957 = load float, ptr getelementptr inbounds ([8 x float], ptr @g2, i64 0, i64 4), align 4
  %v958 = fcmp uno float %v957, %v957
  %v959 = select i1 %v958, float 1.000000e+00, float %v957
  %v960 = bitcast float %v959 to i32
  %v961 = zext i32 %v960 to i64
  %v962 = call i64 @llvm.fshl.i64(i64 %v956, i64 %v956, i64 7)
  %v963 = mul i64 %v962, 6364136223846793005
  %v964 = xor i64 %v963, %v961
  %v965 = load float, ptr getelementptr inbounds ([8 x float], ptr @g2, i64 0, i64 5), align 4
  %v966 = fcmp uno float %v965, %v965
  %v967 = select i1 %v966, float 1.000000e+00, float %v965
  %v968 = bitcast float %v967 to i32
  %v969 = zext i32 %v968 to i64
  %v970 = call i64 @llvm.fshl.i64(i64 %v964, i64 %v964, i64 7)
  %v971 = mul i64 %v970, 6364136223846793005
  %v972 = xor i64 %v971, %v969
  %v973 = load float, ptr getelementptr inbounds ([8 x float], ptr @g2, i64 0, i64 6), align 4
  %v974 = fcmp uno float %v973, %v973
  %v975 = select i1 %v974, float 1.000000e+00, float %v973
  %v976 = bitcast float %v975 to i32
  %v977 = zext i32 %v976 to i64
  %v978 = call i64 @llvm.fshl.i64(i64 %v972, i64 %v972, i64 7)
  %v979 = mul i64 %v978, 6364136223846793005
  %v980 = xor i64 %v979, %v977
  %v981 = load float, ptr getelementptr inbounds ([8 x float], ptr @g2, i64 0, i64 7), align 4
  %v982 = fcmp uno float %v981, %v981
  %v983 = select i1 %v982, float 1.000000e+00, float %v981
  %v984 = bitcast float %v983 to i32
  %v985 = zext i32 %v984 to i64
  %v986 = call i64 @llvm.fshl.i64(i64 %v980, i64 %v980, i64 7)
  %v987 = mul i64 %v986, 6364136223846793005
  %v988 = xor i64 %v987, %v985
  %7 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v988)
  ret i32 0
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

declare i32 @printf(ptr, ...)

define i32 @f0(i16 %v4) {
entry:
  %v5 = uitofp i16 %v4 to double
  %v6 = fdiv double %v5, 0.000000e+00
  %v9 = fcmp uno double %v5, %v6
  %v11 = select i1 %v9, i64 9223372036854775807, i64 0
  %v17 = and i64 %v11, 31
  %v18 = getelementptr i128, ptr @g1, i64 %v17
  store i128 1, ptr %v18, align 16
  ret i32 0
}

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
