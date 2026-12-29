; zeus -O1 --verify: invalid IR after opt early. `phi [poison, A], [%0, B]` may become %0 only where %0 dominates the phi.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
define dso_local void @test(i1 %lcmp.mod.not) {
.lr.ph80.preheader:
  br i1 %lcmp.mod.not, label %.prol.loopexit, label %.prol.preheader
.prol.preheader:                                  ; preds = %.prol.preheader, %.lr.ph80.preheader
  %0 = phi i16 [ 1, %.prol.preheader ], [ 0, %.lr.ph80.preheader ]
  br i1 %lcmp.mod.not, label %.prol.loopexit, label %.prol.preheader
.prol.loopexit:                                   ; preds = %.prol.preheader, %.lr.ph80.preheader
  %.lcssa.unr = phi i16 [ poison, %.lr.ph80.preheader ], [ %0, %.prol.preheader ]
  store i16 %.lcssa.unr, ptr null, align 2
  ret void
}
