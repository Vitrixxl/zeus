; `bit ? x : -x` and `bits ? x : y` between floats, on bits of a number that changes at each turn: no jump (x64: `toss_select`; jumps were wrong half of
; the time in ss-perlin, 60 M mispredictions). Every way to write the test, a bit above 31, signed zeros and NaN. Prints checksums; LLVM is the reference.
@fmt = private constant [8 x i8] c"%016lx\0A\00"
@h = global i64 -7046029288634856825
@xs = global [4 x double] [double 1.5, double -0.0, double 0x7FF8000000000001, double -3.25]
declare i32 @printf(ptr, ...)
define i32 @main() {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %r = phi i64 [ 0, %entry ], [ %r9, %loop ]
  %a = load volatile i64, ptr @h
  %b = mul i64 %a, 6364136223846793005
  %c = add i64 %b, 1442695040888963407
  store volatile i64 %c, ptr @h
  %s = lshr i64 %c, 29
  %n = trunc i64 %s to i32
  %k = and i64 %i, 3
  %p = getelementptr double, ptr @xs, i64 %k
  %x = load volatile double, ptr %p
  %y = sitofp i32 %n to double
  %nx = fneg double %x
  %m1 = and i32 %n, 1
  %c1 = icmp eq i32 %m1, 0
  %v1 = select i1 %c1, double %x, double %nx
  %m2 = and i32 %n, 64
  %c2 = icmp ne i32 %m2, 0
  %v2 = select i1 %c2, double %x, double %nx
  %m3 = and i64 %c, 1099511627776
  %c3 = icmp eq i64 %m3, 1099511627776
  %v3 = select i1 %c3, double %nx, double %x
  %m4 = and i32 %n, 15
  %c4 = icmp ult i32 %m4, 8
  %v4 = select i1 %c4, double %x, double %y
  %m5 = and i32 %n, 13
  %c5 = icmp eq i32 %m5, 12
  %v5 = select i1 %c5, double %y, double %x
  %c6 = trunc i32 %n to i1
  %v6 = select i1 %c6, double 2.0, double %y
  %m7 = and i32 %n, 256
  %c7 = icmp eq i32 %m7, 0
  %v7 = select i1 %c7, double %y, double 0.0
  %xf = fptrunc double %y to float
  %nf = fneg float %xf
  %m8 = and i32 %n, 6
  %c8 = icmp ugt i32 %m8, 3
  %v8 = select i1 %c8, float %xf, float %nf
  %c9 = icmp slt i32 %m8, 4
  %v9 = select i1 %c9, float 0.5, float %xf
  %c10 = select i1 %c8, float %v9, float %v8
  %b1 = bitcast double %v1 to i64
  %b2 = bitcast double %v2 to i64
  %b3 = bitcast double %v3 to i64
  %b4 = bitcast double %v4 to i64
  %b5 = bitcast double %v5 to i64
  %b6 = bitcast double %v6 to i64
  %b7 = bitcast double %v7 to i64
  %f8 = bitcast float %v8 to i32
  %f9 = bitcast float %c10 to i32
  %b8 = zext i32 %f8 to i64
  %b9 = zext i32 %f9 to i64
  %r1 = mul i64 %r, 31
  %r2 = add i64 %r1, %b1
  %r3 = mul i64 %r2, 31
  %r4 = xor i64 %r3, %b2
  %r5 = mul i64 %r4, 31
  %r6 = add i64 %r5, %b3
  %q1 = mul i64 %r6, 31
  %q2 = xor i64 %q1, %b4
  %q3 = mul i64 %q2, 31
  %q4 = add i64 %q3, %b5
  %q5 = mul i64 %q4, 31
  %q6 = xor i64 %q5, %b6
  %q7 = mul i64 %q6, 31
  %q8 = add i64 %q7, %b7
  %r7 = mul i64 %q8, 31
  %r8 = xor i64 %r7, %b8
  %rr = mul i64 %r8, 31
  %r9 = add i64 %rr, %b9
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %r9)
  %j = add i64 %i, 1
  %e = icmp ult i64 %j, 40
  br i1 %e, label %loop, label %out
out:
  ret i32 0
}
