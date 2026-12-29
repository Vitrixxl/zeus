; `_mm_mulhi_epu16` and `_mm_mulhi_epi16` as rustc and clang write them: one instruction, Zeus made about twenty (zmij, the floats of serde_json).
; And products that only look like one: another shift, mixed signs, a constant that needs 17 bits.
@fmt = private constant [6 x i8] c"%llx\0A\00"
@a = global <8 x i16> <i16 -1, i16 1, i16 -32768, i16 32767, i16 1234, i16 -4321, i16 0, i16 255>
@b = global <8 x i16> <i16 -1, i16 -1, i16 -32768, i16 -32768, i16 28841, i16 5243, i16 -7, i16 256>
declare i32 @printf(ptr, ...)
define void @show(<8 x i16> %v) noinline {
  %w = bitcast <8 x i16> %v to <2 x i64>
  %x = extractelement <2 x i64> %w, i64 0
  %y = extractelement <2 x i64> %w, i64 1
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %x)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %y)
  ret void
}
define <8 x i16> @unsigned(<8 x i16> %x, <8 x i16> %y) noinline {
  %p = zext <8 x i16> %x to <8 x i32>
  %q = zext <8 x i16> %y to <8 x i32>
  %m = mul nuw <8 x i32> %p, %q
  %h = lshr <8 x i32> %m, splat (i32 16)
  %t = trunc nuw <8 x i32> %h to <8 x i16>
  ret <8 x i16> %t
}
define <8 x i16> @signed(<8 x i16> %x, <8 x i16> %y) noinline {
  %p = sext <8 x i16> %x to <8 x i32>
  %q = sext <8 x i16> %y to <8 x i32>
  %m = mul nsw <8 x i32> %p, %q
  %h = lshr <8 x i32> %m, splat (i32 16)
  %t = trunc <8 x i32> %h to <8 x i16>
  ret <8 x i16> %t
}
define <8 x i16> @constant(<8 x i16> %x) noinline {
  %p = zext <8 x i16> %x to <8 x i32>
  %m = mul nuw <8 x i32> %p, splat (i32 52429)
  %h = lshr <8 x i32> %m, splat (i32 16)
  %t = trunc nuw <8 x i32> %h to <8 x i16>
  ret <8 x i16> %t
}
define <8 x i16> @signed_constant(<8 x i16> %x) noinline {
  %p = sext <8 x i16> %x to <8 x i32>
  %m = mul nsw <8 x i32> %p, splat (i32 -21555)
  %h = ashr <8 x i32> %m, splat (i32 16)
  %t = trunc <8 x i32> %h to <8 x i16>
  ret <8 x i16> %t
}
define <8 x i16> @not_these(<8 x i16> %x, <8 x i16> %y) noinline {
  %p = sext <8 x i16> %x to <8 x i32>
  %q = zext <8 x i16> %y to <8 x i32>
  %m = mul <8 x i32> %p, %q
  %h = lshr <8 x i32> %m, splat (i32 16)
  %t = trunc <8 x i32> %h to <8 x i16>
  %m2 = mul <8 x i32> %q, splat (i32 70000)
  %h2 = lshr <8 x i32> %m2, splat (i32 16)
  %t2 = trunc <8 x i32> %h2 to <8 x i16>
  %m3 = mul <8 x i32> %p, splat (i32 40000)
  %h3 = lshr <8 x i32> %m3, splat (i32 16)
  %t3 = trunc <8 x i32> %h3 to <8 x i16>
  %m4 = mul <8 x i32> %q, splat (i32 99)
  %h4 = lshr <8 x i32> %m4, splat (i32 15)
  %t4 = trunc <8 x i32> %h4 to <8 x i16>
  %r = xor <8 x i16> %t, %t2
  %s = add <8 x i16> %t3, %t4
  %u = xor <8 x i16> %r, %s
  ret <8 x i16> %u
}
define i32 @main() {
  %x = load <8 x i16>, ptr @a
  %y = load <8 x i16>, ptr @b
  %u = call <8 x i16> @unsigned(<8 x i16> %x, <8 x i16> %y)
  call void @show(<8 x i16> %u)
  %s = call <8 x i16> @signed(<8 x i16> %x, <8 x i16> %y)
  call void @show(<8 x i16> %s)
  %c = call <8 x i16> @constant(<8 x i16> %x)
  call void @show(<8 x i16> %c)
  %d = call <8 x i16> @signed_constant(<8 x i16> %x)
  call void @show(<8 x i16> %d)
  %n = call <8 x i16> @not_these(<8 x i16> %x, <8 x i16> %y)
  call void @show(<8 x i16> %n)
  ret i32 0
}
