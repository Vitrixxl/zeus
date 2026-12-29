; An i128 that finds one register left goes to the stack at a multiple of 16, and the next integer takes the register. Returns 21.
define internal i64 @take(i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i128 %x, i64 %f, i128 %y) noinline {
  %l = trunc i128 %x to i64
  %hs = lshr i128 %x, 64
  %h = trunc i128 %hs to i64
  %m = trunc i128 %y to i64
  %s1 = add i64 %l, %h
  %s2 = add i64 %s1, %f
  %s3 = add i64 %s2, %m
  %s4 = add i64 %s3, %e
  ret i64 %s4
}

define i32 @main() {
  %x = shl i128 5, 64
  %y = or i128 %x, 3
  %r = call i64 @take(i64 0, i64 0, i64 0, i64 0, i64 1, i128 %y, i64 4, i128 8)
  %t = trunc i64 %r to i32
  ret i32 %t
}
