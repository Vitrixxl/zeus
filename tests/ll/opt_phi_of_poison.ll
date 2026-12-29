; opt (combine): a phi of poison and x is x only where x dominates the phi. Must stay valid (found by crates/nest/tools/fuzz.py, seed 3704).
target triple = "x86_64-pc-linux-gnu"
define float @kernel(i1 %v261, ptr %p) {
b0:
  br i1 %v261, label %b21, label %b24

b21:                                              ; preds = %b0
  %v268.pre = load float, ptr %p, align 4
  br label %b24

b24:                                              ; preds = %b21, %b0
  %v277 = phi float [ poison, %b0 ], [ %v268.pre, %b21 ]
  ret float %v277
}
