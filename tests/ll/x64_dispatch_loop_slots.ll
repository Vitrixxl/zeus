; An interpreter loop with 16 variables that live across it, most of them only read by one operation: they stay in the slot they share with the phis they
; go through, are stored on the edges that change them, and come back where they are read (x64: spill.rs). Calls take the registers in some of the
; operations. Runs the same program as switch and as computed goto; prints every variable. LLVM gives the reference.
@fmt = private constant [4 x i8] c"%d \00"
@nl = private constant [1 x i8] zeroinitializer
@code = constant [18 x i8] c"\00\01\02\03\04\05\01\03\00\06\02\05\04\00\01\06\03\07"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
define i32 @mix(i32 %a, i32 %b) noinline {
  %c = mul i32 %a, 31
  %d = xor i32 %c, %b
  ret i32 %d
}
define void @run_switch(ptr %out, i32 %x) noinline {
entry:
  %i0 = mul i32 %x, 3
  %i1 = mul i32 %x, 4
  %i2 = mul i32 %x, 5
  %i3 = mul i32 %x, 6
  %i4 = mul i32 %x, 7
  %i5 = mul i32 %x, 8
  %i6 = mul i32 %x, 9
  %i7 = mul i32 %x, 10
  %i8 = mul i32 %x, 11
  %i9 = mul i32 %x, 12
  %i10 = mul i32 %x, 13
  %i11 = mul i32 %x, 14
  %i12 = mul i32 %x, 15
  %i13 = mul i32 %x, 16
  %i14 = mul i32 %x, 17
  %i15 = mul i32 %x, 18
  br label %head
head:
  %pc = phi ptr [ @code, %entry ], [ %pc1, %merge ]
  %n = phi i32 [ 0, %entry ], [ %n2, %merge ]
  %v0 = phi i32 [ %i0, %entry ], [ %w0, %merge ]
  %v1 = phi i32 [ %i1, %entry ], [ %w1, %merge ]
  %v2 = phi i32 [ %i2, %entry ], [ %w2, %merge ]
  %v3 = phi i32 [ %i3, %entry ], [ %w3, %merge ]
  %v4 = phi i32 [ %i4, %entry ], [ %w4, %merge ]
  %v5 = phi i32 [ %i5, %entry ], [ %w5, %merge ]
  %v6 = phi i32 [ %i6, %entry ], [ %w6, %merge ]
  %v7 = phi i32 [ %i7, %entry ], [ %w7, %merge ]
  %v8 = phi i32 [ %i8, %entry ], [ %w8, %merge ]
  %v9 = phi i32 [ %i9, %entry ], [ %w9, %merge ]
  %v10 = phi i32 [ %i10, %entry ], [ %w10, %merge ]
  %v11 = phi i32 [ %i11, %entry ], [ %w11, %merge ]
  %v12 = phi i32 [ %i12, %entry ], [ %w12, %merge ]
  %v13 = phi i32 [ %i13, %entry ], [ %w13, %merge ]
  %v14 = phi i32 [ %i14, %entry ], [ %w14, %merge ]
  %v15 = phi i32 [ %i15, %entry ], [ %w15, %merge ]
  %op = load i8, ptr %pc
  %pc1 = getelementptr i8, ptr %pc, i64 1
  switch i8 %op, label %stop [i8 0, label %op0 i8 1, label %op1 i8 2, label %op2 i8 3, label %op3 i8 4, label %op4 i8 5, label %op5 i8 6, label %op6]
op0:
  %a0 = add i32 %v0, %v1
  br label %merge
op1:
  %a1 = call i32 @mix(i32 %v2, i32 %v3)
  br label %merge
op2:
  %b2 = xor i32 %v4, %v5
  %c2 = add i32 %b2, %v0
  br label %merge
op3:
  %q3 = icmp slt i32 %v6, %v7
  br i1 %q3, label %op3a, label %merge
op3a:
  %a3 = call i32 @mix(i32 %v8, i32 %v9)
  %b3 = call i32 @mix(i32 %a3, i32 %v10)
  br label %merge
op4:
  br label %in
in:
  %k = phi i32 [ 0, %op4 ], [ %k1, %in ]
  %s = phi i32 [ %v11, %op4 ], [ %s1, %in ]
  %s0 = add i32 %s, %v12
  %s1 = xor i32 %s0, %k
  %k1 = add i32 %k, 1
  %q4 = icmp ult i32 %k1, 5
  br i1 %q4, label %in, label %merge
op5:
  %a5 = sub i32 %v13, %v14
  br label %merge
op6:
  %a6 = call i32 @mix(i32 %v15, i32 %n)
  br label %merge
merge:
  %n1 = phi i32 [ %n, %op0 ], [ %n, %op1 ], [ %n, %op2 ], [ %n, %op3 ], [ %n, %op3a ], [ %n, %in ], [ %n, %op5 ], [ %n, %op6 ]
  %w0 = phi i32 [ %a0, %op0 ], [ %v0, %op1 ], [ %v0, %op2 ], [ %v0, %op3 ], [ %v0, %op3a ], [ %v0, %in ], [ %v0, %op5 ], [ %v0, %op6 ]
  %w1 = phi i32 [ %v1, %op0 ], [ %a1, %op1 ], [ %v1, %op2 ], [ %v1, %op3 ], [ %v1, %op3a ], [ %v1, %in ], [ %v1, %op5 ], [ %v1, %op6 ]
  %w2 = phi i32 [ %v2, %op0 ], [ %v2, %op1 ], [ %c2, %op2 ], [ %v2, %op3 ], [ %v2, %op3a ], [ %v2, %in ], [ %v2, %op5 ], [ %v2, %op6 ]
  %w3 = phi i32 [ %v3, %op0 ], [ %v3, %op1 ], [ %v3, %op2 ], [ %v3, %op3 ], [ %a3, %op3a ], [ %v3, %in ], [ %v3, %op5 ], [ %v3, %op6 ]
  %w4 = phi i32 [ %v4, %op0 ], [ %v4, %op1 ], [ %v4, %op2 ], [ %v4, %op3 ], [ %v4, %op3a ], [ %v4, %in ], [ %v4, %op5 ], [ %v4, %op6 ]
  %w5 = phi i32 [ %v5, %op0 ], [ %v5, %op1 ], [ %b2, %op2 ], [ %v5, %op3 ], [ %v5, %op3a ], [ %v5, %in ], [ %v5, %op5 ], [ %v5, %op6 ]
  %w6 = phi i32 [ %v6, %op0 ], [ %v6, %op1 ], [ %v6, %op2 ], [ %v6, %op3 ], [ %v6, %op3a ], [ %v6, %in ], [ %v6, %op5 ], [ %v6, %op6 ]
  %w7 = phi i32 [ %v7, %op0 ], [ %v7, %op1 ], [ %v7, %op2 ], [ %v7, %op3 ], [ %b3, %op3a ], [ %v7, %in ], [ %v7, %op5 ], [ %v7, %op6 ]
  %w8 = phi i32 [ %v8, %op0 ], [ %v8, %op1 ], [ %v8, %op2 ], [ %v8, %op3 ], [ %v8, %op3a ], [ %v8, %in ], [ %v8, %op5 ], [ %v8, %op6 ]
  %w9 = phi i32 [ %v9, %op0 ], [ %v9, %op1 ], [ %v9, %op2 ], [ %v9, %op3 ], [ %v9, %op3a ], [ %v9, %in ], [ %v9, %op5 ], [ %v9, %op6 ]
  %w10 = phi i32 [ %v10, %op0 ], [ %v10, %op1 ], [ %v10, %op2 ], [ %v10, %op3 ], [ %v10, %op3a ], [ %v10, %in ], [ %v10, %op5 ], [ %v10, %op6 ]
  %w11 = phi i32 [ %v11, %op0 ], [ %v11, %op1 ], [ %v11, %op2 ], [ %v11, %op3 ], [ %v11, %op3a ], [ %s1, %in ], [ %v11, %op5 ], [ %v11, %op6 ]
  %w12 = phi i32 [ %v12, %op0 ], [ %v12, %op1 ], [ %v12, %op2 ], [ %v12, %op3 ], [ %v12, %op3a ], [ %v12, %in ], [ %v12, %op5 ], [ %v12, %op6 ]
  %w13 = phi i32 [ %v13, %op0 ], [ %v13, %op1 ], [ %v13, %op2 ], [ %v13, %op3 ], [ %v13, %op3a ], [ %v13, %in ], [ %a5, %op5 ], [ %v13, %op6 ]
  %w14 = phi i32 [ %v14, %op0 ], [ %v14, %op1 ], [ %v14, %op2 ], [ %v14, %op3 ], [ %v14, %op3a ], [ %v14, %in ], [ %v13, %op5 ], [ %v14, %op6 ]
  %w15 = phi i32 [ %v15, %op0 ], [ %v15, %op1 ], [ %v15, %op2 ], [ %v15, %op3 ], [ %v15, %op3a ], [ %v15, %in ], [ %v15, %op5 ], [ %a6, %op6 ]
  %n2 = add i32 %n1, 1
  br label %head
stop:
  %p0 = getelementptr i32, ptr %out, i64 0
  store i32 %v0, ptr %p0
  %p1 = getelementptr i32, ptr %out, i64 1
  store i32 %v1, ptr %p1
  %p2 = getelementptr i32, ptr %out, i64 2
  store i32 %v2, ptr %p2
  %p3 = getelementptr i32, ptr %out, i64 3
  store i32 %v3, ptr %p3
  %p4 = getelementptr i32, ptr %out, i64 4
  store i32 %v4, ptr %p4
  %p5 = getelementptr i32, ptr %out, i64 5
  store i32 %v5, ptr %p5
  %p6 = getelementptr i32, ptr %out, i64 6
  store i32 %v6, ptr %p6
  %p7 = getelementptr i32, ptr %out, i64 7
  store i32 %v7, ptr %p7
  %p8 = getelementptr i32, ptr %out, i64 8
  store i32 %v8, ptr %p8
  %p9 = getelementptr i32, ptr %out, i64 9
  store i32 %v9, ptr %p9
  %p10 = getelementptr i32, ptr %out, i64 10
  store i32 %v10, ptr %p10
  %p11 = getelementptr i32, ptr %out, i64 11
  store i32 %v11, ptr %p11
  %p12 = getelementptr i32, ptr %out, i64 12
  store i32 %v12, ptr %p12
  %p13 = getelementptr i32, ptr %out, i64 13
  store i32 %v13, ptr %p13
  %p14 = getelementptr i32, ptr %out, i64 14
  store i32 %v14, ptr %p14
  %p15 = getelementptr i32, ptr %out, i64 15
  store i32 %v15, ptr %p15
  %pn = getelementptr i32, ptr %out, i64 16
  store i32 %n, ptr %pn
  ret void
}
define void @run_goto(ptr %out, i32 %x) noinline {
entry:
  %i0 = mul i32 %x, 3
  %i1 = mul i32 %x, 4
  %i2 = mul i32 %x, 5
  %i3 = mul i32 %x, 6
  %i4 = mul i32 %x, 7
  %i5 = mul i32 %x, 8
  %i6 = mul i32 %x, 9
  %i7 = mul i32 %x, 10
  %i8 = mul i32 %x, 11
  %i9 = mul i32 %x, 12
  %i10 = mul i32 %x, 13
  %i11 = mul i32 %x, 14
  %i12 = mul i32 %x, 15
  %i13 = mul i32 %x, 16
  %i14 = mul i32 %x, 17
  %i15 = mul i32 %x, 18
  br label %head
head:
  %pc = phi ptr [ @code, %entry ], [ %pc1, %merge ]
  %n = phi i32 [ 0, %entry ], [ %n2, %merge ]
  %v0 = phi i32 [ %i0, %entry ], [ %w0, %merge ]
  %v1 = phi i32 [ %i1, %entry ], [ %w1, %merge ]
  %v2 = phi i32 [ %i2, %entry ], [ %w2, %merge ]
  %v3 = phi i32 [ %i3, %entry ], [ %w3, %merge ]
  %v4 = phi i32 [ %i4, %entry ], [ %w4, %merge ]
  %v5 = phi i32 [ %i5, %entry ], [ %w5, %merge ]
  %v6 = phi i32 [ %i6, %entry ], [ %w6, %merge ]
  %v7 = phi i32 [ %i7, %entry ], [ %w7, %merge ]
  %v8 = phi i32 [ %i8, %entry ], [ %w8, %merge ]
  %v9 = phi i32 [ %i9, %entry ], [ %w9, %merge ]
  %v10 = phi i32 [ %i10, %entry ], [ %w10, %merge ]
  %v11 = phi i32 [ %i11, %entry ], [ %w11, %merge ]
  %v12 = phi i32 [ %i12, %entry ], [ %w12, %merge ]
  %v13 = phi i32 [ %i13, %entry ], [ %w13, %merge ]
  %v14 = phi i32 [ %i14, %entry ], [ %w14, %merge ]
  %v15 = phi i32 [ %i15, %entry ], [ %w15, %merge ]
  %op = load i8, ptr %pc
  %pc1 = getelementptr i8, ptr %pc, i64 1
  %ix = zext i8 %op to i64
  %tp = getelementptr ptr, ptr @labels, i64 %ix
  %to = load ptr, ptr %tp
  indirectbr ptr %to, [label %op0, label %op1, label %op2, label %op3, label %op4, label %op5, label %op6, label %stop]
op0:
  %a0 = add i32 %v0, %v1
  br label %merge
op1:
  %a1 = call i32 @mix(i32 %v2, i32 %v3)
  br label %merge
op2:
  %b2 = xor i32 %v4, %v5
  %c2 = add i32 %b2, %v0
  br label %merge
op3:
  %q3 = icmp slt i32 %v6, %v7
  br i1 %q3, label %op3a, label %merge
op3a:
  %a3 = call i32 @mix(i32 %v8, i32 %v9)
  %b3 = call i32 @mix(i32 %a3, i32 %v10)
  br label %merge
op4:
  br label %in
in:
  %k = phi i32 [ 0, %op4 ], [ %k1, %in ]
  %s = phi i32 [ %v11, %op4 ], [ %s1, %in ]
  %s0 = add i32 %s, %v12
  %s1 = xor i32 %s0, %k
  %k1 = add i32 %k, 1
  %q4 = icmp ult i32 %k1, 5
  br i1 %q4, label %in, label %merge
op5:
  %a5 = sub i32 %v13, %v14
  br label %merge
op6:
  %a6 = call i32 @mix(i32 %v15, i32 %n)
  br label %merge
merge:
  %n1 = phi i32 [ %n, %op0 ], [ %n, %op1 ], [ %n, %op2 ], [ %n, %op3 ], [ %n, %op3a ], [ %n, %in ], [ %n, %op5 ], [ %n, %op6 ]
  %w0 = phi i32 [ %a0, %op0 ], [ %v0, %op1 ], [ %v0, %op2 ], [ %v0, %op3 ], [ %v0, %op3a ], [ %v0, %in ], [ %v0, %op5 ], [ %v0, %op6 ]
  %w1 = phi i32 [ %v1, %op0 ], [ %a1, %op1 ], [ %v1, %op2 ], [ %v1, %op3 ], [ %v1, %op3a ], [ %v1, %in ], [ %v1, %op5 ], [ %v1, %op6 ]
  %w2 = phi i32 [ %v2, %op0 ], [ %v2, %op1 ], [ %c2, %op2 ], [ %v2, %op3 ], [ %v2, %op3a ], [ %v2, %in ], [ %v2, %op5 ], [ %v2, %op6 ]
  %w3 = phi i32 [ %v3, %op0 ], [ %v3, %op1 ], [ %v3, %op2 ], [ %v3, %op3 ], [ %a3, %op3a ], [ %v3, %in ], [ %v3, %op5 ], [ %v3, %op6 ]
  %w4 = phi i32 [ %v4, %op0 ], [ %v4, %op1 ], [ %v4, %op2 ], [ %v4, %op3 ], [ %v4, %op3a ], [ %v4, %in ], [ %v4, %op5 ], [ %v4, %op6 ]
  %w5 = phi i32 [ %v5, %op0 ], [ %v5, %op1 ], [ %b2, %op2 ], [ %v5, %op3 ], [ %v5, %op3a ], [ %v5, %in ], [ %v5, %op5 ], [ %v5, %op6 ]
  %w6 = phi i32 [ %v6, %op0 ], [ %v6, %op1 ], [ %v6, %op2 ], [ %v6, %op3 ], [ %v6, %op3a ], [ %v6, %in ], [ %v6, %op5 ], [ %v6, %op6 ]
  %w7 = phi i32 [ %v7, %op0 ], [ %v7, %op1 ], [ %v7, %op2 ], [ %v7, %op3 ], [ %b3, %op3a ], [ %v7, %in ], [ %v7, %op5 ], [ %v7, %op6 ]
  %w8 = phi i32 [ %v8, %op0 ], [ %v8, %op1 ], [ %v8, %op2 ], [ %v8, %op3 ], [ %v8, %op3a ], [ %v8, %in ], [ %v8, %op5 ], [ %v8, %op6 ]
  %w9 = phi i32 [ %v9, %op0 ], [ %v9, %op1 ], [ %v9, %op2 ], [ %v9, %op3 ], [ %v9, %op3a ], [ %v9, %in ], [ %v9, %op5 ], [ %v9, %op6 ]
  %w10 = phi i32 [ %v10, %op0 ], [ %v10, %op1 ], [ %v10, %op2 ], [ %v10, %op3 ], [ %v10, %op3a ], [ %v10, %in ], [ %v10, %op5 ], [ %v10, %op6 ]
  %w11 = phi i32 [ %v11, %op0 ], [ %v11, %op1 ], [ %v11, %op2 ], [ %v11, %op3 ], [ %v11, %op3a ], [ %s1, %in ], [ %v11, %op5 ], [ %v11, %op6 ]
  %w12 = phi i32 [ %v12, %op0 ], [ %v12, %op1 ], [ %v12, %op2 ], [ %v12, %op3 ], [ %v12, %op3a ], [ %v12, %in ], [ %v12, %op5 ], [ %v12, %op6 ]
  %w13 = phi i32 [ %v13, %op0 ], [ %v13, %op1 ], [ %v13, %op2 ], [ %v13, %op3 ], [ %v13, %op3a ], [ %v13, %in ], [ %a5, %op5 ], [ %v13, %op6 ]
  %w14 = phi i32 [ %v14, %op0 ], [ %v14, %op1 ], [ %v14, %op2 ], [ %v14, %op3 ], [ %v14, %op3a ], [ %v14, %in ], [ %v13, %op5 ], [ %v14, %op6 ]
  %w15 = phi i32 [ %v15, %op0 ], [ %v15, %op1 ], [ %v15, %op2 ], [ %v15, %op3 ], [ %v15, %op3a ], [ %v15, %in ], [ %v15, %op5 ], [ %a6, %op6 ]
  %n2 = add i32 %n1, 1
  br label %head
stop:
  %p0 = getelementptr i32, ptr %out, i64 0
  store i32 %v0, ptr %p0
  %p1 = getelementptr i32, ptr %out, i64 1
  store i32 %v1, ptr %p1
  %p2 = getelementptr i32, ptr %out, i64 2
  store i32 %v2, ptr %p2
  %p3 = getelementptr i32, ptr %out, i64 3
  store i32 %v3, ptr %p3
  %p4 = getelementptr i32, ptr %out, i64 4
  store i32 %v4, ptr %p4
  %p5 = getelementptr i32, ptr %out, i64 5
  store i32 %v5, ptr %p5
  %p6 = getelementptr i32, ptr %out, i64 6
  store i32 %v6, ptr %p6
  %p7 = getelementptr i32, ptr %out, i64 7
  store i32 %v7, ptr %p7
  %p8 = getelementptr i32, ptr %out, i64 8
  store i32 %v8, ptr %p8
  %p9 = getelementptr i32, ptr %out, i64 9
  store i32 %v9, ptr %p9
  %p10 = getelementptr i32, ptr %out, i64 10
  store i32 %v10, ptr %p10
  %p11 = getelementptr i32, ptr %out, i64 11
  store i32 %v11, ptr %p11
  %p12 = getelementptr i32, ptr %out, i64 12
  store i32 %v12, ptr %p12
  %p13 = getelementptr i32, ptr %out, i64 13
  store i32 %v13, ptr %p13
  %p14 = getelementptr i32, ptr %out, i64 14
  store i32 %v14, ptr %p14
  %p15 = getelementptr i32, ptr %out, i64 15
  store i32 %v15, ptr %p15
  %pn = getelementptr i32, ptr %out, i64 16
  store i32 %n, ptr %pn
  ret void
}
@labels = internal constant [8 x ptr] [ptr blockaddress(@run_goto, %op0), ptr blockaddress(@run_goto, %op1), ptr blockaddress(@run_goto, %op2), ptr blockaddress(@run_goto, %op3), ptr blockaddress(@run_goto, %op4), ptr blockaddress(@run_goto, %op5), ptr blockaddress(@run_goto, %op6), ptr blockaddress(@run_goto, %stop)]
define void @show(ptr %a) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %p = getelementptr i32, ptr %a, i64 %i
  %v = load i32, ptr %p
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %v)
  %j = add i64 %i, 1
  %c = icmp ult i64 %j, 17
  br i1 %c, label %loop, label %out
out:
  call i32 @puts(ptr @nl)
  ret void
}
define i32 @main() {
  %a = alloca [17 x i32]
  call void @run_switch(ptr %a, i32 7)
  call void @show(ptr %a)
  call void @run_goto(ptr %a, i32 -12345)
  call void @show(ptr %a)
  ret i32 0
}
