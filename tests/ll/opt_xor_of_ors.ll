; (p | z) ^ (q | z) is (p ^ q) & ~z, not (p ^ q) | z. Returns 0.
define i32 @f(i32 %z) noinline {
  %a = or i32 85, %z
  %b = or i32 %z, 3
  %r = xor i32 %a, %b
  ret i32 %r
}
define i32 @main() {
  %a = call i32 @f(i32 0)
  %b = call i32 @f(i32 6)
  %c = call i32 @f(i32 255)
  %a1 = sub i32 %a, 86
  %b1 = sub i32 %b, 80
  %o = or i32 %a1, %b1
  %r = or i32 %o, %c
  ret i32 %r
}
