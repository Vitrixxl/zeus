; last = (last * 3877 + 29573) % 139968;  with a signed `last` that starts at 42 (ss-sh-random, 1.15 times clang's cycles and 1.9 times its instructions).
; By induction 0 <= last < 139968: the product cannot overflow, and clang uses the unsigned remainder, on fewer bits. Zeus corrects the sign at each turn.
; For opt: the range of a phi whose way back is `srem (x >= 0), C`.
define i64 @random(i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %x = phi i64 [ 42, %entry ], [ %r, %loop ]
  %a = mul nsw i64 %x, 3877
  %b = add nsw i64 %a, 29573
  %r = srem i64 %b, 139968
  %j = add i64 %i, 1
  %c = icmp ult i64 %j, %n
  br i1 %c, label %loop, label %out
out:
  ret i64 %r
}
