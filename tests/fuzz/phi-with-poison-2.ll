; Same mistake as phi-with-poison.ll; here the value taken is a constant expression, folded away since: "operand is removed".
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
define dso_local void @test() {
.lr.ph80.preheader:
  %lcmp.mod.not = icmp eq i32 0, 0
  br i1 %lcmp.mod.not, label %.prol.loopexit, label %.prol.preheader
.prol.preheader:                                  ; preds = %.prol.preheader, %.lr.ph80.preheader
  %0 = sub i16 0, 0
  br i1 true, label %.prol.loopexit, label %.prol.preheader
.prol.loopexit:                                   ; preds = %.prol.preheader, %.lr.ph80.preheader
  %.lcssa.unr = phi i16 [ poison, %.lr.ph80.preheader ], [ %0, %.prol.preheader ]
  store i16 %.lcssa.unr, ptr null, align 2
  ret void
}
