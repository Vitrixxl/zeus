; `if (i < 0) i = 0; if (i > 88) i = 88;` on an index that the next turn starts from (ms-telecomm-adpcm, 9 %). Both bounds are compared with i, at once: add, cmp,
; cmovl, cmovg, one after the other. Zeus compared the second one with the result of the first, and with `cmova`, two operations where `cmovg` is one
; (x64, `intrin::unclamped`).
define i32 @index(ptr %t, ptr %p, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 0, %entry ], [ %hi, %loop ]
  %q = getelementptr i32, ptr %p, i64 %i
  %d = load i32, ptr %q
  %y = add nsw i32 %x, %d
  %lo = call i32 @llvm.smax.i32(i32 %y, i32 0)
  %hi = call i32 @llvm.umin.i32(i32 %lo, i32 88)
  store i32 %hi, ptr %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i32 %hi
}
declare i32 @llvm.smax.i32(i32, i32)
declare i32 @llvm.umin.i32(i32, i32)
