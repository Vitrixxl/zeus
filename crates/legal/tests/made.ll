define internal {i64, i64} @zeus.umul.wide(i64 %a, i64 %b) alwaysinline {
 %x = zext i64 %a to i128
 %y = zext i64 %b to i128
 %p = mul i128 %x, %y
 %l = trunc i128 %p to i64
 %s = lshr i128 %p, 64
 %h = trunc i128 %s to i64
 %r = insertvalue {i64, i64} poison, i64 %l, 0
 %q = insertvalue {i64, i64} %r, i64 %h, 1
 ret {i64, i64} %q
}
define internal {i64, i64} @zeus.smul.wide(i64 %a, i64 %b) alwaysinline {
 %x = sext i64 %a to i128
 %y = sext i64 %b to i128
 %p = mul i128 %x, %y
 %l = trunc i128 %p to i64
 %s = lshr i128 %p, 64
 %h = trunc i128 %s to i64
 %r = insertvalue {i64, i64} poison, i64 %l, 0
 %q = insertvalue {i64, i64} %r, i64 %h, 1
 ret {i64, i64} %q
}
define internal <2 x i64> @zeus.pmuludq.128(<2 x i64> %a, <2 x i64> %b) alwaysinline {
 %x = and <2 x i64> %a, splat (i64 4294967295)
 %y = and <2 x i64> %b, splat (i64 4294967295)
 %p = mul <2 x i64> %x, %y
 ret <2 x i64> %p
}
define internal <4 x i64> @zeus.pmuludq.256(<4 x i64> %a, <4 x i64> %b) alwaysinline {
 %x = and <4 x i64> %a, splat (i64 4294967295)
 %y = and <4 x i64> %b, splat (i64 4294967295)
 %p = mul <4 x i64> %x, %y
 ret <4 x i64> %p
}
define internal <2 x i64> @zeus.pmuldq.128(<2 x i64> %a, <2 x i64> %b) alwaysinline {
 %s = shl <2 x i64> %a, splat (i64 32)
 %x = ashr <2 x i64> %s, splat (i64 32)
 %t = shl <2 x i64> %b, splat (i64 32)
 %y = ashr <2 x i64> %t, splat (i64 32)
 %p = mul <2 x i64> %x, %y
 ret <2 x i64> %p
}
define internal <4 x i64> @zeus.pmuldq.256(<4 x i64> %a, <4 x i64> %b) alwaysinline {
 %s = shl <4 x i64> %a, splat (i64 32)
 %x = ashr <4 x i64> %s, splat (i64 32)
 %t = shl <4 x i64> %b, splat (i64 32)
 %y = ashr <4 x i64> %t, splat (i64 32)
 %p = mul <4 x i64> %x, %y
 ret <4 x i64> %p
}
