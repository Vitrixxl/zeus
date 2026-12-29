; A binary search whose table does not fit in the caches (ms-xsbench, awfy-cd, sort): with `cmov` each load waits for the one before, with a jump the
; processor goes on with a guess, right half of the time, and loads ahead. LLVM's X86CmovConversion has the rule, `x64/isel/guess.rs` now too: a choice in
; an innermost loop is a jump again when its condition comes long after the two values and the loop waits for it.
define i64 @grid(ptr %a, i64 %n, double %x) {
entry:
  br label %loop
loop:
  %lo = phi i64 [ 0, %entry ], [ %lo1, %loop ]
  %hi = phi i64 [ %n, %entry ], [ %hi1, %loop ]
  %len = phi i64 [ %n, %entry ], [ %len1, %loop ]
  %half = lshr i64 %len, 1
  %mid = add i64 %lo, %half
  %p = getelementptr double, ptr %a, i64 %mid
  %v = load double, ptr %p
  %c = fcmp ogt double %v, %x
  %hi1 = select i1 %c, i64 %mid, i64 %hi
  %lo1 = select i1 %c, i64 %lo, i64 %mid
  %len1 = sub i64 %hi1, %lo1
  %go = icmp sgt i64 %len1, 1
  br i1 %go, label %loop, label %out
out:
  ret i64 %lo1
}
