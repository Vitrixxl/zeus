; Addresses shared by a loop with more of them than registers: each is made again where it is read, and not made above the loop for nobody (x64, `finish::read_later`).
; One is still read from its register by the block that comes next.
@.f = private constant [11 x i8] c"%lld %lld\0A\00"
@code = global [24 x i8] c"\00\01\02\03\04\05\06\07\08\09\0A\0B\0C\0D\0E\0F\10\11\03\07\0B\0F\02\12"
declare i32 @printf(ptr, ...)
@g0 = global i64 1
@g1 = global i64 2
@g2 = global i64 5
@g3 = global i64 10
@g4 = global i64 17
@g5 = global i64 26
@g6 = global i64 37
@g7 = global i64 50
@g8 = global i64 65
@g9 = global i64 82
@g10 = global i64 101
@g11 = global i64 122
@g12 = global i64 145
@g13 = global i64 170
@g14 = global i64 197
@g15 = global i64 226
@g16 = global i64 257
@g17 = global i64 290
define i64 @run(ptr %p, i64 %a) noinline {
entry:
  br label %loop
loop:
  %q = phi ptr [ %p, %entry ], [ %q1, %next ]
  %s = phi i64 [ %a, %entry ], [ %s1, %next ]
  %t = phi i64 [ 7, %entry ], [ %t1, %next ]
  %c = load i8, ptr %q
  %q1 = getelementptr i8, ptr %q, i64 1
  switch i8 %c, label %out [
    i8 0, label %op0
    i8 1, label %op1
    i8 2, label %op2
    i8 3, label %op3
    i8 4, label %op4
    i8 5, label %op5
    i8 6, label %op6
    i8 7, label %op7
    i8 8, label %op8
    i8 9, label %op9
    i8 10, label %op10
    i8 11, label %op11
    i8 12, label %op12
    i8 13, label %op13
    i8 14, label %op14
    i8 15, label %op15
    i8 16, label %op16
    i8 17, label %op17
  ]
op0:
  %v0 = load i64, ptr @g0
  %w0 = load i64, ptr @g3
  %x0 = add i64 %s, %v0
  %y0 = xor i64 %x0, %w0
  %z0 = icmp eq i64 %y0, ptrtoint (ptr @g7 to i64)
  %u0 = zext i1 %z0 to i64
  store i64 %y0, ptr @g1
  br label %next
op1:
  %v1 = load i64, ptr @g1
  %w1 = load i64, ptr @g8
  %x1 = xor i64 %s, %v1
  %y1 = add i64 %x1, %w1
  %z1 = icmp eq i64 %y1, ptrtoint (ptr @g8 to i64)
  %u1 = zext i1 %z1 to i64
  store i64 %y1, ptr @g8
  br label %next
op2:
  %v2 = load i64, ptr @g2
  %w2 = load i64, ptr @g13
  %x2 = sub i64 %s, %v2
  %y2 = mul i64 %x2, %w2
  %z2 = icmp eq i64 %y2, ptrtoint (ptr @g9 to i64)
  %u2 = zext i1 %z2 to i64
  store i64 %y2, ptr @g15
  br label %next
op3:
  %v3 = load i64, ptr @g3
  %w3 = load i64, ptr @g0
  %x3 = add i64 %s, %v3
  %y3 = xor i64 %x3, %w3
  %z3 = icmp eq i64 %y3, ptrtoint (ptr @g10 to i64)
  %u3 = zext i1 %z3 to i64
  store i64 %y3, ptr @g4
  br label %next
op4:
  %v4 = load i64, ptr @g4
  %w4 = load i64, ptr @g5
  %x4 = xor i64 %s, %v4
  %y4 = add i64 %x4, %w4
  %z4 = icmp eq i64 %y4, ptrtoint (ptr @g11 to i64)
  %u4 = zext i1 %z4 to i64
  store i64 %y4, ptr @g11
  br label %next
op5:
  %v5 = load i64, ptr @g5
  %w5 = load i64, ptr @g10
  %x5 = sub i64 %s, %v5
  %y5 = mul i64 %x5, %w5
  %z5 = icmp eq i64 %y5, ptrtoint (ptr @g12 to i64)
  %u5 = zext i1 %z5 to i64
  store i64 %y5, ptr @g0
  br label %next
op6:
  %v6 = load i64, ptr @g6
  %w6 = load i64, ptr @g15
  %x6 = add i64 %s, %v6
  %y6 = xor i64 %x6, %w6
  %z6 = icmp eq i64 %y6, ptrtoint (ptr @g13 to i64)
  %u6 = zext i1 %z6 to i64
  store i64 %y6, ptr @g7
  br label %next
op7:
  %v7 = load i64, ptr @g7
  %w7 = load i64, ptr @g2
  %x7 = xor i64 %s, %v7
  %y7 = add i64 %x7, %w7
  %z7 = icmp eq i64 %y7, ptrtoint (ptr @g14 to i64)
  %u7 = zext i1 %z7 to i64
  store i64 %y7, ptr @g14
  br label %next
op8:
  %v8 = load i64, ptr @g8
  %w8 = load i64, ptr @g7
  %x8 = sub i64 %s, %v8
  %y8 = mul i64 %x8, %w8
  %z8 = icmp eq i64 %y8, ptrtoint (ptr @g15 to i64)
  %u8 = zext i1 %z8 to i64
  store i64 %y8, ptr @g3
  br label %next
op9:
  %v9 = load i64, ptr @g9
  %w9 = load i64, ptr @g12
  %x9 = add i64 %s, %v9
  %y9 = xor i64 %x9, %w9
  %z9 = icmp eq i64 %y9, ptrtoint (ptr @g16 to i64)
  %u9 = zext i1 %z9 to i64
  store i64 %y9, ptr @g10
  br label %next
op10:
  %v10 = load i64, ptr @g10
  %w10 = load i64, ptr @g17
  %x10 = xor i64 %s, %v10
  %y10 = add i64 %x10, %w10
  %z10 = icmp eq i64 %y10, ptrtoint (ptr @g17 to i64)
  %u10 = zext i1 %z10 to i64
  store i64 %y10, ptr @g17
  br label %next
op11:
  %v11 = load i64, ptr @g11
  %w11 = load i64, ptr @g4
  %x11 = sub i64 %s, %v11
  %y11 = mul i64 %x11, %w11
  %z11 = icmp eq i64 %y11, ptrtoint (ptr @g0 to i64)
  %u11 = zext i1 %z11 to i64
  store i64 %y11, ptr @g6
  br label %next
op12:
  %v12 = load i64, ptr @g12
  %w12 = load i64, ptr @g9
  %x12 = add i64 %s, %v12
  %y12 = xor i64 %x12, %w12
  %z12 = icmp eq i64 %y12, ptrtoint (ptr @g1 to i64)
  %u12 = zext i1 %z12 to i64
  store i64 %y12, ptr @g13
  br label %next
op13:
  %v13 = load i64, ptr @g13
  %w13 = load i64, ptr @g14
  %x13 = xor i64 %s, %v13
  %y13 = add i64 %x13, %w13
  %z13 = icmp eq i64 %y13, ptrtoint (ptr @g2 to i64)
  %u13 = zext i1 %z13 to i64
  store i64 %y13, ptr @g2
  br label %next
op14:
  %v14 = load i64, ptr @g14
  %w14 = load i64, ptr @g1
  %x14 = sub i64 %s, %v14
  %y14 = mul i64 %x14, %w14
  %z14 = icmp eq i64 %y14, ptrtoint (ptr @g3 to i64)
  %u14 = zext i1 %z14 to i64
  store i64 %y14, ptr @g9
  br label %next
op15:
  %v15 = load i64, ptr @g15
  %w15 = load i64, ptr @g6
  %x15 = add i64 %s, %v15
  %y15 = xor i64 %x15, %w15
  %z15 = icmp eq i64 %y15, ptrtoint (ptr @g4 to i64)
  %u15 = zext i1 %z15 to i64
  store i64 %y15, ptr @g16
  br label %next
op16:
  %v16 = load i64, ptr @g16
  %w16 = load i64, ptr @g11
  %x16 = xor i64 %s, %v16
  %y16 = add i64 %x16, %w16
  %z16 = icmp eq i64 %y16, ptrtoint (ptr @g5 to i64)
  %u16 = zext i1 %z16 to i64
  store i64 %y16, ptr @g5
  br label %next
op17:
  %v17 = load i64, ptr @g17
  %w17 = load i64, ptr @g16
  %x17 = sub i64 %s, %v17
  %y17 = mul i64 %x17, %w17
  %z17 = icmp eq i64 %y17, ptrtoint (ptr @g6 to i64)
  %u17 = zext i1 %z17 to i64
  store i64 %y17, ptr @g12
  br label %next
next:
  %s1 = phi i64 [ %y0, %op0 ], [ %y1, %op1 ], [ %y2, %op2 ], [ %y3, %op3 ], [ %y4, %op4 ], [ %y5, %op5 ], [ %y6, %op6 ], [ %y7, %op7 ], [ %y8, %op8 ], [ %y9, %op9 ], [ %y10, %op10 ], [ %y11, %op11 ], [ %y12, %op12 ], [ %y13, %op13 ], [ %y14, %op14 ], [ %y15, %op15 ], [ %y16, %op16 ], [ %y17, %op17 ]
  %t1 = phi i64 [ %u0, %op0 ], [ %u1, %op1 ], [ %u2, %op2 ], [ %u3, %op3 ], [ %u4, %op4 ], [ %u5, %op5 ], [ %u6, %op6 ], [ %u7, %op7 ], [ %u8, %op8 ], [ %u9, %op9 ], [ %u10, %op10 ], [ %u11, %op11 ], [ %u12, %op12 ], [ %u13, %op13 ], [ %u14, %op14 ], [ %u15, %op15 ], [ %u16, %op16 ], [ %u17, %op17 ]
  br label %loop
out:
  %r = add i64 %s, %t
  ret i64 %r
}
define i32 @main() {
  br label %l
l:
  %i = phi i64 [ 0, %0 ], [ %j, %l ]
  %a = call i64 @run(ptr @code, i64 %i)
  %b = getelementptr i8, ptr @code, i64 %i
  %d = call i64 @run(ptr %b, i64 %a)
  %x = call i32 (ptr, ...) @printf(ptr @.f, i64 %a, i64 %d)
  %j = add i64 %i, 1
  %e = icmp eq i64 %j, 9
  br i1 %e, label %z, label %l
z:
  ret i32 0
}
