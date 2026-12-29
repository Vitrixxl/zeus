; The bits of a number in the other order, written by hand on 16, 32 and 64 bits: `llvm.bitreverse`. And two that are not: one mask is wrong, and
; only the bits of each byte are reversed.
@fmt = private constant [11 x i8] c"%x %llx %x\00"
@nl = private constant [2 x i8] c"\0A\00"
declare i32 @printf(ptr, ...)
define i32 @r32(i32 %x) noinline {
  %a0 = lshr i32 %x, 1
  %b0 = and i32 %a0, 1431655765
  %c0 = and i32 %x, 1431655765
  %d0 = shl i32 %c0, 1
  %e0 = or i32 %b0, %d0
  %a1 = lshr i32 %e0, 2
  %b1 = and i32 %a1, 858993459
  %c1 = and i32 %e0, 858993459
  %d1 = shl i32 %c1, 2
  %e1 = or i32 %b1, %d1
  %a2 = lshr i32 %e1, 4
  %b2 = and i32 %a2, 252645135
  %c2 = and i32 %e1, 252645135
  %d2 = shl i32 %c2, 4
  %e2 = or i32 %b2, %d2
  %m0 = and i32 %e2, 255
  %s0 = shl i32 %m0, 24
  %m1 = and i32 %e2, 65280
  %s1 = shl i32 %m1, 8
  %o1 = or i32 %s0, %s1
  %m2 = and i32 %e2, 16711680
  %s2 = lshr i32 %m2, 8
  %o2 = or i32 %o1, %s2
  %m3 = and i32 %e2, -16777216
  %s3 = lshr i32 %m3, 24
  %o3 = or i32 %o2, %s3
  ret i32 %o3
}
define i64 @r64(i64 %x) noinline {
  %a0 = lshr i64 %x, 1
  %b0 = and i64 %a0, 6148914691236517205
  %c0 = and i64 %x, 6148914691236517205
  %d0 = shl i64 %c0, 1
  %e0 = or i64 %b0, %d0
  %a1 = lshr i64 %e0, 2
  %b1 = and i64 %a1, 3689348814741910323
  %c1 = and i64 %e0, 3689348814741910323
  %d1 = shl i64 %c1, 2
  %e1 = or i64 %b1, %d1
  %a2 = lshr i64 %e1, 4
  %b2 = and i64 %a2, 1085102592571150095
  %c2 = and i64 %e1, 1085102592571150095
  %d2 = shl i64 %c2, 4
  %e2 = or i64 %b2, %d2
  %m0 = and i64 %e2, 255
  %s0 = shl i64 %m0, 56
  %m1 = and i64 %e2, 65280
  %s1 = shl i64 %m1, 40
  %o1 = or i64 %s0, %s1
  %m2 = and i64 %e2, 16711680
  %s2 = shl i64 %m2, 24
  %o2 = or i64 %o1, %s2
  %m3 = and i64 %e2, 4278190080
  %s3 = shl i64 %m3, 8
  %o3 = or i64 %o2, %s3
  %m4 = and i64 %e2, 1095216660480
  %s4 = lshr i64 %m4, 8
  %o4 = or i64 %o3, %s4
  %m5 = and i64 %e2, 280375465082880
  %s5 = lshr i64 %m5, 24
  %o5 = or i64 %o4, %s5
  %m6 = and i64 %e2, 71776119061217280
  %s6 = lshr i64 %m6, 40
  %o6 = or i64 %o5, %s6
  %m7 = and i64 %e2, -72057594037927936
  %s7 = lshr i64 %m7, 56
  %o7 = or i64 %o6, %s7
  ret i64 %o7
}
define i16 @r16(i16 %x) noinline {
  %a0 = lshr i16 %x, 1
  %b0 = and i16 %a0, 21845
  %c0 = and i16 %x, 21845
  %d0 = shl i16 %c0, 1
  %e0 = or i16 %b0, %d0
  %a1 = lshr i16 %e0, 2
  %b1 = and i16 %a1, 13107
  %c1 = and i16 %e0, 13107
  %d1 = shl i16 %c1, 2
  %e1 = or i16 %b1, %d1
  %a2 = lshr i16 %e1, 4
  %b2 = and i16 %a2, 3855
  %c2 = and i16 %e1, 3855
  %d2 = shl i16 %c2, 4
  %e2 = or i16 %b2, %d2
  %m0 = and i16 %e2, 255
  %s0 = shl i16 %m0, 8
  %m1 = and i16 %e2, -256
  %s1 = lshr i16 %m1, 8
  %o1 = or i16 %s0, %s1
  ret i16 %o1
}
define i32 @wide(i32 %x) noinline {
  %a0 = lshr i32 %x, 16
  %b0 = and i32 %a0, 65535
  %c0 = and i32 %x, 65535
  %d0 = shl i32 %c0, 16
  %e0 = or i32 %b0, %d0
  %a1 = lshr i32 %e0, 8
  %b1 = and i32 %a1, 16711935
  %c1 = and i32 %e0, 16711935
  %d1 = shl i32 %c1, 8
  %e1 = or i32 %b1, %d1
  %a2 = lshr i32 %e1, 4
  %b2 = and i32 %a2, 252645135
  %c2 = and i32 %e1, 252645135
  %d2 = shl i32 %c2, 4
  %e2 = or i32 %b2, %d2
  %a3 = lshr i32 %e2, 2
  %b3 = and i32 %a3, 858993459
  %c3 = and i32 %e2, 858993459
  %d3 = shl i32 %c3, 2
  %e3 = or i32 %b3, %d3
  %a4 = lshr i32 %e3, 1
  %b4 = and i32 %a4, 1431655765
  %c4 = and i32 %e3, 1431655765
  %d4 = shl i32 %c4, 1
  %e4 = or i32 %b4, %d4
  ret i32 %e4
}
define i32 @bad(i32 %x) noinline {
  %a0 = lshr i32 %x, 1
  %b0 = and i32 %a0, 1431655765
  %c0 = and i32 %x, 1431655765
  %d0 = shl i32 %c0, 1
  %e0 = or i32 %b0, %d0
  %a1 = lshr i32 %e0, 2
  %b1 = and i32 %a1, 858993443
  %c1 = and i32 %e0, 858993443
  %d1 = shl i32 %c1, 2
  %e1 = or i32 %b1, %d1
  %a2 = lshr i32 %e1, 4
  %b2 = and i32 %a2, 252645135
  %c2 = and i32 %e1, 252645135
  %d2 = shl i32 %c2, 4
  %e2 = or i32 %b2, %d2
  %m0 = and i32 %e2, 255
  %s0 = shl i32 %m0, 24
  %m1 = and i32 %e2, 65280
  %s1 = shl i32 %m1, 8
  %o1 = or i32 %s0, %s1
  %m2 = and i32 %e2, 16711680
  %s2 = lshr i32 %m2, 8
  %o2 = or i32 %o1, %s2
  %m3 = and i32 %e2, -16777216
  %s3 = lshr i32 %m3, 24
  %o3 = or i32 %o2, %s3
  ret i32 %o3
}
define i32 @each(i32 %x) noinline {
  %a0 = lshr i32 %x, 1
  %b0 = and i32 %a0, 1431655765
  %c0 = and i32 %x, 1431655765
  %d0 = shl i32 %c0, 1
  %e0 = or i32 %b0, %d0
  %a1 = lshr i32 %e0, 2
  %b1 = and i32 %a1, 858993459
  %c1 = and i32 %e0, 858993459
  %d1 = shl i32 %c1, 2
  %e1 = or i32 %b1, %d1
  %a2 = lshr i32 %e1, 4
  %b2 = and i32 %a2, 252645135
  %c2 = and i32 %e1, 252645135
  %d2 = shl i32 %c2, 4
  %e2 = or i32 %b2, %d2
  ret i32 %e2
}
define void @show(i32 %x, i64 %y) noinline {
  %a = call i32 @r32(i32 %x)
  %b = call i64 @r64(i64 %y)
  %t = trunc i32 %x to i16
  %c = call i16 @r16(i16 %t)
  %cz = zext i16 %c to i32
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i64 %b, i32 %cz)
  call i32 (ptr, ...) @printf(ptr @nl)
  %d = call i32 @wide(i32 %x)
  %e = call i32 @bad(i32 %x)
  %ez = zext i32 %e to i64
  %f = call i32 @each(i32 %x)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %d, i64 %ez, i32 %f)
  call i32 (ptr, ...) @printf(ptr @nl)
  ret void
}
define i32 @main() {
  call void @show(i32 1, i64 1)
  call void @show(i32 305419896, i64 81985529216486895)
  call void @show(i32 -559038737, i64 -2401053088876216593)
  ret i32 0
}
