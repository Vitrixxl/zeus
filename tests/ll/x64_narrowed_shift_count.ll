; x64: a 64-bit shift of a number known to fit in 32 bits is done on 32 bits, where a count of 48 is one of 16. Returns 0.
define internal i64 @high(i64 %x) noinline {
  %z = and i64 %x, 4294967295
  %s = lshr i64 %z, 48
  ret i64 %s
}

define i32 @main() {
  %r = call i64 @high(i64 4294967295)
  %t = trunc i64 %r to i32
  %u = and i32 %t, 127
  ret i32 %u
}
