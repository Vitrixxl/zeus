; Two sums of 256 bits as compilers write them: 128-bit additions with the carry of the word before (`add256`), and comparisons (`overflowing_add` of Rust, bignums
; in C). One `add` and `adc` after it. Zeus saved each carry in a register (`setb`) and put it back (`add cl, -1`): 36 instructions for three words against 15 now
; and 20 for clang. The corpus has few of them in hot code (floats of rs-json); a bignum has nothing else.
define void @add3(ptr %r, ptr %a, ptr %b) {
  %a0 = load i64, ptr %a
  %b0 = load i64, ptr %b
  %s0 = add i64 %a0, %b0
  %c0 = icmp ult i64 %s0, %a0
  store i64 %s0, ptr %r
  %pa1 = getelementptr i64, ptr %a, i64 1
  %pb1 = getelementptr i64, ptr %b, i64 1
  %a1 = load i64, ptr %pa1
  %b1 = load i64, ptr %pb1
  %w0 = zext i1 %c0 to i64
  %t1 = add i64 %a1, %b1
  %x1 = icmp ult i64 %t1, %a1
  %s1 = add i64 %t1, %w0
  %y1 = icmp ult i64 %s1, %t1
  %c1 = or i1 %x1, %y1
  %pr1 = getelementptr i64, ptr %r, i64 1
  store i64 %s1, ptr %pr1
  %pa2 = getelementptr i64, ptr %a, i64 2
  %pb2 = getelementptr i64, ptr %b, i64 2
  %a2 = load i64, ptr %pa2
  %b2 = load i64, ptr %pb2
  %w1 = zext i1 %c1 to i64
  %t2 = add i64 %a2, %b2
  %s2 = add i64 %t2, %w1
  %pr2 = getelementptr i64, ptr %r, i64 2
  store i64 %s2, ptr %pr2
  ret void
}
; n += a < b: `cmp; adc`.
define i32 @count(i32 %n, i32 %a, i32 %b) {
  %c = icmp ult i32 %a, %b
  %z = zext i1 %c to i32
  %m = add i32 %n, %z
  ret i32 %m
}
