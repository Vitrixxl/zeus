; nest (SLP): x0 * k + x1 * k + x2 * k + x3 * k is (x0 + x1 + x2 + x3) * k: one multiplication, and a plain sum of four neighbours, by one vector. clang -O3 does
; it, Zeus multiplied four times. ss-adobe-loop_unroll: 0.71 of clang -O3 to 0.94.
define i32 @sum(ptr %p, i32 %s) {
  %p1 = getelementptr i8, ptr %p, i64 4
  %p2 = getelementptr i8, ptr %p, i64 8
  %p3 = getelementptr i8, ptr %p, i64 12
  %x0 = load i32, ptr %p, align 4
  %x1 = load i32, ptr %p1, align 4
  %x2 = load i32, ptr %p2, align 4
  %x3 = load i32, ptr %p3, align 4
  %m0 = mul i32 %x0, 269850533
  %m1 = mul i32 %x1, 269850533
  %m2 = mul i32 %x2, 269850533
  %m3 = mul i32 %x3, 269850533
  %a0 = add i32 %s, %m0
  %a1 = add i32 %a0, %m1
  %a2 = add i32 %a1, %m2
  %a3 = add i32 %a2, %m3
  %a4 = add i32 %a3, 1759984208
  ret i32 %a4
}
