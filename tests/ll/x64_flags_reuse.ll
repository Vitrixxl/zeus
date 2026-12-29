; A comparison whose answer is in the flags of an addition or subtraction above is not done again (x64: reuse.rs), and what it kept apart, a load,
; an operation and a store, becomes one instruction. `x + k` answers `x < -k`, and its neighbours -k - 1 and -k + 1, for signed predicates;
; the carry is the opposite for unsigned ones. Every pair of 8 edge values; prints a checksum by function, LLVM gives the reference.
define i32 @add_slt_0(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, -1
  store i32 %d, ptr %p
  %c = icmp slt i32 %x, 2
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_sge_1(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, -1
  store i32 %d, ptr %p
  %c = icmp sge i32 %x, 2
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_sle_2(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, -1
  store i32 %d, ptr %p
  %c = icmp sle i32 %x, 0
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_sgt_3(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, -1
  store i32 %d, ptr %p
  %c = icmp sgt i32 %x, 0
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_sgt_4(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, -1
  store i32 %d, ptr %p
  %c = icmp sgt i32 %x, 1
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_eq_5(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, -1
  store i32 %d, ptr %p
  %c = icmp eq i32 %x, 1
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_ult_6(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, -1
  store i32 %d, ptr %p
  %c = icmp ult i32 %x, 1
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_ult_7(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, 5
  store i32 %d, ptr %p
  %c = icmp ult i32 %x, -5
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_uge_8(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, 5
  store i32 %d, ptr %p
  %c = icmp uge i32 %x, -5
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_ugt_9(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, 5
  store i32 %d, ptr %p
  %c = icmp ugt i32 %x, -5
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_slt_10(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, 5
  store i32 %d, ptr %p
  %c = icmp slt i32 %x, -5
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_slt_11(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, 2147483647
  store i32 %d, ptr %p
  %c = icmp slt i32 %x, -2147483646
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @add_sgt_12(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, -2147483648
  store i32 %d, ptr %p
  %c = icmp sgt i32 %x, 2147483647
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @sub_slt(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = sub i32 %x, %y
  store i32 %d, ptr %p
  %c = icmp slt i32 %x, %y
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @sub_slt_swapped(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = sub i32 %x, %y
  store i32 %d, ptr %p
  %c = icmp slt i32 %y, %x
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @sub_ule(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = sub i32 %x, %y
  store i32 %d, ptr %p
  %c = icmp ule i32 %x, %y
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @sub_ule_swapped(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = sub i32 %x, %y
  store i32 %d, ptr %p
  %c = icmp ule i32 %y, %x
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @carry(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, %y
  store i32 %d, ptr %p
  %c = icmp ult i32 %d, %x
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @carry_swapped(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, %y
  store i32 %d, ptr %p
  %c = icmp uge i32 %y, %d
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @sum_negative(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, %y
  store i32 %d, ptr %p
  %c = icmp slt i32 %d, 0
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @sum_positive(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = add i32 %x, %y
  store i32 %d, ptr %p
  %c = icmp sgt i32 %d, 0
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @shift_zero(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %d = shl i32 %x, 3
  store i32 %d, ptr %p
  %c = icmp eq i32 %d, 0
  %r = select i1 %c, i32 3, i32 %y
  ret i32 %r
}
define i32 @twice(ptr %p, i32 %y) noinline {
  %x = load i32, ptr %p
  %c = icmp ult i32 %x, %y
  %z = zext i1 %c to i64
  %q = getelementptr i32, ptr @two, i64 %z
  %l = load i32, ptr %q
  %s = select i1 %c, i32 %x, i32 %l
  ret i32 %s
}
@two = global [2 x i32] [i32 11, i32 12]
@fmt = private constant [6 x i8] c"%08x\0A\00"
declare i32 @printf(ptr, ...)
@vals = constant [8 x i32] [i32 0, i32 1, i32 2, i32 3, i32 -1, i32 -2, i32 2147483647, i32 -2147483648]
@table = constant [23 x ptr] [ptr @add_slt_0, ptr @add_sge_1, ptr @add_sle_2, ptr @add_sgt_3, ptr @add_sgt_4, ptr @add_eq_5, ptr @add_ult_6, ptr @add_ult_7, ptr @add_uge_8, ptr @add_ugt_9, ptr @add_slt_10, ptr @add_slt_11, ptr @add_sgt_12, ptr @sub_slt, ptr @sub_slt_swapped, ptr @sub_ule, ptr @sub_ule_swapped, ptr @carry, ptr @carry_swapped, ptr @sum_negative, ptr @sum_positive, ptr @shift_zero, ptr @twice]
define i32 @main() {
entry:
  %p = alloca i32
  br label %outer
outer:
  %f = phi i64 [ 0, %entry ], [ %f1, %done ]
  %fp = getelementptr ptr, ptr @table, i64 %f
  %fn = load ptr, ptr %fp
  br label %loop
loop:
  %i = phi i64 [ 0, %outer ], [ %i1, %loop ]
  %h = phi i32 [ 0, %outer ], [ %h3, %loop ]
  %a = lshr i64 %i, 3
  %b = and i64 %i, 7
  %xp = getelementptr i32, ptr @vals, i64 %a
  %yp = getelementptr i32, ptr @vals, i64 %b
  %x = load i32, ptr %xp
  %y = load i32, ptr %yp
  store i32 %x, ptr %p
  %r = call i32 %fn(ptr %p, i32 %y)
  %s = load i32, ptr %p
  %h0 = mul i32 %h, 16777619
  %h1 = xor i32 %h0, %r
  %h2 = mul i32 %h1, 16777619
  %h3 = xor i32 %h2, %s
  %i1 = add i64 %i, 1
  %c = icmp ult i64 %i1, 64
  br i1 %c, label %loop, label %done
done:
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %h3)
  %f1 = add i64 %f, 1
  %d = icmp ult i64 %f1, 23
  br i1 %d, label %outer, label %end
end:
  ret i32 0
}
