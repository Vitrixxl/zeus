; long s += (int)a[i] * w  with shorts (ms-telecomm-gsm, 40 such products a turn). clang extends both factors to 64 bits, w before the loop, and multiplies
; there. Zeus multiplies on 32 bits and extends each product: one `movslq` more by product. For opt/combine: `sext (mul nsw (sext a), (sext w))` is
; `mul nsw (sext a), (sext w)` in the wide type (the product of two i16 always fits, with or without nsw).
define i64 @dot(ptr %a, i16 %w0, i64 %n) {
entry:
  %w = sext i16 %w0 to i32
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %s = phi i64 [ 0, %entry ], [ %t, %loop ]
  %p = getelementptr i16, ptr %a, i64 %i
  %x = load i16, ptr %p
  %y = sext i16 %x to i32
  %m = mul nsw i32 %y, %w
  %e = sext i32 %m to i64
  %t = add nsw i64 %s, %e
  %j = add i64 %i, 3
  %c = icmp ult i64 %j, %n
  br i1 %c, label %loop, label %out
out:
  ret i64 %t
}
