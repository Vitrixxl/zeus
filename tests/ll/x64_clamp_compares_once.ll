; min(max(x, lo), hi) and the reverse, or umin(smax(x, lo), hi), when the next turn starts from it: x64 compares x itself to both bounds (`intrin::unclamped`). Bounds in the wrong order,
; equal, at the ends of the type; signed and unsigned, 8 to 64 bits. Prints a sum for each.
@fmt = private constant [9 x i8] c"%s %llx\0A\00"
declare i32 @printf(ptr, ...)
define i64 @s8_0_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 -123)
  %z = call i8 @llvm.smin.i8(i8 %y, i8 118)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_0_0 = private constant [7 x i8] c"s8_0_0\00"
define i64 @s8_0_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smin.i8(i8 %u, i8 118)
  %z = call i8 @llvm.smax.i8(i8 %y, i8 -123)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_0_1 = private constant [7 x i8] c"s8_0_1\00"
define i64 @s8_1_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 7)
  %z = call i8 @llvm.smin.i8(i8 %y, i8 7)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_1_0 = private constant [7 x i8] c"s8_1_0\00"
define i64 @s8_1_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smin.i8(i8 %u, i8 7)
  %z = call i8 @llvm.smax.i8(i8 %y, i8 7)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_1_1 = private constant [7 x i8] c"s8_1_1\00"
define i64 @s8_2_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 9)
  %z = call i8 @llvm.smin.i8(i8 %y, i8 3)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_2_0 = private constant [7 x i8] c"s8_2_0\00"
define i64 @s8_2_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smin.i8(i8 %u, i8 3)
  %z = call i8 @llvm.smax.i8(i8 %y, i8 9)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_2_1 = private constant [7 x i8] c"s8_2_1\00"
define i64 @s8_3_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 -128)
  %z = call i8 @llvm.smin.i8(i8 %y, i8 127)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_3_0 = private constant [7 x i8] c"s8_3_0\00"
define i64 @s8_3_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smin.i8(i8 %u, i8 127)
  %z = call i8 @llvm.smax.i8(i8 %y, i8 -128)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_3_1 = private constant [7 x i8] c"s8_3_1\00"
define i64 @s8_4_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 0)
  %z = call i8 @llvm.smin.i8(i8 %y, i8 88)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_4_0 = private constant [7 x i8] c"s8_4_0\00"
define i64 @s8_4_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smin.i8(i8 %u, i8 88)
  %z = call i8 @llvm.smax.i8(i8 %y, i8 0)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns8_4_1 = private constant [7 x i8] c"s8_4_1\00"
define i64 @u8_0_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umax.i8(i8 %u, i8 5)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 -10)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_0_0 = private constant [7 x i8] c"u8_0_0\00"
define i64 @u8_0_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umin.i8(i8 %u, i8 -10)
  %z = call i8 @llvm.umax.i8(i8 %y, i8 5)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_0_1 = private constant [7 x i8] c"u8_0_1\00"
define i64 @u8_1_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umax.i8(i8 %u, i8 7)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 7)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_1_0 = private constant [7 x i8] c"u8_1_0\00"
define i64 @u8_1_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umin.i8(i8 %u, i8 7)
  %z = call i8 @llvm.umax.i8(i8 %y, i8 7)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_1_1 = private constant [7 x i8] c"u8_1_1\00"
define i64 @u8_2_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umax.i8(i8 %u, i8 9)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 3)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_2_0 = private constant [7 x i8] c"u8_2_0\00"
define i64 @u8_2_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umin.i8(i8 %u, i8 3)
  %z = call i8 @llvm.umax.i8(i8 %y, i8 9)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_2_1 = private constant [7 x i8] c"u8_2_1\00"
define i64 @u8_3_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umax.i8(i8 %u, i8 0)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 -1)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_3_0 = private constant [7 x i8] c"u8_3_0\00"
define i64 @u8_3_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umin.i8(i8 %u, i8 -1)
  %z = call i8 @llvm.umax.i8(i8 %y, i8 0)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_3_1 = private constant [7 x i8] c"u8_3_1\00"
define i64 @u8_4_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umax.i8(i8 %u, i8 0)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 88)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_4_0 = private constant [7 x i8] c"u8_4_0\00"
define i64 @u8_4_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.umin.i8(i8 %u, i8 88)
  %z = call i8 @llvm.umax.i8(i8 %y, i8 0)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu8_4_1 = private constant [7 x i8] c"u8_4_1\00"
define i64 @s16_0_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 -32763)
  %z = call i16 @llvm.smin.i16(i16 %y, i16 32758)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_0_0 = private constant [8 x i8] c"s16_0_0\00"
define i64 @s16_0_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smin.i16(i16 %u, i16 32758)
  %z = call i16 @llvm.smax.i16(i16 %y, i16 -32763)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_0_1 = private constant [8 x i8] c"s16_0_1\00"
define i64 @s16_1_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 7)
  %z = call i16 @llvm.smin.i16(i16 %y, i16 7)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_1_0 = private constant [8 x i8] c"s16_1_0\00"
define i64 @s16_1_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smin.i16(i16 %u, i16 7)
  %z = call i16 @llvm.smax.i16(i16 %y, i16 7)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_1_1 = private constant [8 x i8] c"s16_1_1\00"
define i64 @s16_2_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 9)
  %z = call i16 @llvm.smin.i16(i16 %y, i16 3)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_2_0 = private constant [8 x i8] c"s16_2_0\00"
define i64 @s16_2_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smin.i16(i16 %u, i16 3)
  %z = call i16 @llvm.smax.i16(i16 %y, i16 9)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_2_1 = private constant [8 x i8] c"s16_2_1\00"
define i64 @s16_3_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 -32768)
  %z = call i16 @llvm.smin.i16(i16 %y, i16 32767)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_3_0 = private constant [8 x i8] c"s16_3_0\00"
define i64 @s16_3_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smin.i16(i16 %u, i16 32767)
  %z = call i16 @llvm.smax.i16(i16 %y, i16 -32768)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_3_1 = private constant [8 x i8] c"s16_3_1\00"
define i64 @s16_4_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 0)
  %z = call i16 @llvm.smin.i16(i16 %y, i16 88)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_4_0 = private constant [8 x i8] c"s16_4_0\00"
define i64 @s16_4_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smin.i16(i16 %u, i16 88)
  %z = call i16 @llvm.smax.i16(i16 %y, i16 0)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns16_4_1 = private constant [8 x i8] c"s16_4_1\00"
define i64 @u16_0_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umax.i16(i16 %u, i16 5)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 -10)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_0_0 = private constant [8 x i8] c"u16_0_0\00"
define i64 @u16_0_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umin.i16(i16 %u, i16 -10)
  %z = call i16 @llvm.umax.i16(i16 %y, i16 5)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_0_1 = private constant [8 x i8] c"u16_0_1\00"
define i64 @u16_1_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umax.i16(i16 %u, i16 7)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 7)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_1_0 = private constant [8 x i8] c"u16_1_0\00"
define i64 @u16_1_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umin.i16(i16 %u, i16 7)
  %z = call i16 @llvm.umax.i16(i16 %y, i16 7)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_1_1 = private constant [8 x i8] c"u16_1_1\00"
define i64 @u16_2_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umax.i16(i16 %u, i16 9)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 3)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_2_0 = private constant [8 x i8] c"u16_2_0\00"
define i64 @u16_2_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umin.i16(i16 %u, i16 3)
  %z = call i16 @llvm.umax.i16(i16 %y, i16 9)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_2_1 = private constant [8 x i8] c"u16_2_1\00"
define i64 @u16_3_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umax.i16(i16 %u, i16 0)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 -1)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_3_0 = private constant [8 x i8] c"u16_3_0\00"
define i64 @u16_3_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umin.i16(i16 %u, i16 -1)
  %z = call i16 @llvm.umax.i16(i16 %y, i16 0)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_3_1 = private constant [8 x i8] c"u16_3_1\00"
define i64 @u16_4_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umax.i16(i16 %u, i16 0)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 88)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_4_0 = private constant [8 x i8] c"u16_4_0\00"
define i64 @u16_4_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.umin.i16(i16 %u, i16 88)
  %z = call i16 @llvm.umax.i16(i16 %y, i16 0)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu16_4_1 = private constant [8 x i8] c"u16_4_1\00"
define i64 @s32_0_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 -2147483643)
  %z = call i32 @llvm.smin.i32(i32 %y, i32 2147483638)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_0_0 = private constant [8 x i8] c"s32_0_0\00"
define i64 @s32_0_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smin.i32(i32 %u, i32 2147483638)
  %z = call i32 @llvm.smax.i32(i32 %y, i32 -2147483643)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_0_1 = private constant [8 x i8] c"s32_0_1\00"
define i64 @s32_1_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 7)
  %z = call i32 @llvm.smin.i32(i32 %y, i32 7)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_1_0 = private constant [8 x i8] c"s32_1_0\00"
define i64 @s32_1_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smin.i32(i32 %u, i32 7)
  %z = call i32 @llvm.smax.i32(i32 %y, i32 7)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_1_1 = private constant [8 x i8] c"s32_1_1\00"
define i64 @s32_2_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 9)
  %z = call i32 @llvm.smin.i32(i32 %y, i32 3)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_2_0 = private constant [8 x i8] c"s32_2_0\00"
define i64 @s32_2_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smin.i32(i32 %u, i32 3)
  %z = call i32 @llvm.smax.i32(i32 %y, i32 9)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_2_1 = private constant [8 x i8] c"s32_2_1\00"
define i64 @s32_3_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 -2147483648)
  %z = call i32 @llvm.smin.i32(i32 %y, i32 2147483647)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_3_0 = private constant [8 x i8] c"s32_3_0\00"
define i64 @s32_3_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smin.i32(i32 %u, i32 2147483647)
  %z = call i32 @llvm.smax.i32(i32 %y, i32 -2147483648)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_3_1 = private constant [8 x i8] c"s32_3_1\00"
define i64 @s32_4_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 0)
  %z = call i32 @llvm.smin.i32(i32 %y, i32 88)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_4_0 = private constant [8 x i8] c"s32_4_0\00"
define i64 @s32_4_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smin.i32(i32 %u, i32 88)
  %z = call i32 @llvm.smax.i32(i32 %y, i32 0)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns32_4_1 = private constant [8 x i8] c"s32_4_1\00"
define i64 @u32_0_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umax.i32(i32 %u, i32 5)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 -10)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_0_0 = private constant [8 x i8] c"u32_0_0\00"
define i64 @u32_0_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umin.i32(i32 %u, i32 -10)
  %z = call i32 @llvm.umax.i32(i32 %y, i32 5)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_0_1 = private constant [8 x i8] c"u32_0_1\00"
define i64 @u32_1_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umax.i32(i32 %u, i32 7)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 7)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_1_0 = private constant [8 x i8] c"u32_1_0\00"
define i64 @u32_1_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umin.i32(i32 %u, i32 7)
  %z = call i32 @llvm.umax.i32(i32 %y, i32 7)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_1_1 = private constant [8 x i8] c"u32_1_1\00"
define i64 @u32_2_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umax.i32(i32 %u, i32 9)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 3)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_2_0 = private constant [8 x i8] c"u32_2_0\00"
define i64 @u32_2_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umin.i32(i32 %u, i32 3)
  %z = call i32 @llvm.umax.i32(i32 %y, i32 9)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_2_1 = private constant [8 x i8] c"u32_2_1\00"
define i64 @u32_3_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umax.i32(i32 %u, i32 0)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 -1)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_3_0 = private constant [8 x i8] c"u32_3_0\00"
define i64 @u32_3_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umin.i32(i32 %u, i32 -1)
  %z = call i32 @llvm.umax.i32(i32 %y, i32 0)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_3_1 = private constant [8 x i8] c"u32_3_1\00"
define i64 @u32_4_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umax.i32(i32 %u, i32 0)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 88)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_4_0 = private constant [8 x i8] c"u32_4_0\00"
define i64 @u32_4_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.umin.i32(i32 %u, i32 88)
  %z = call i32 @llvm.umax.i32(i32 %y, i32 0)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu32_4_1 = private constant [8 x i8] c"u32_4_1\00"
define i64 @s64_0_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 -9223372036854775803)
  %z = call i64 @llvm.smin.i64(i64 %y, i64 9223372036854775798)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_0_0 = private constant [8 x i8] c"s64_0_0\00"
define i64 @s64_0_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smin.i64(i64 %u, i64 9223372036854775798)
  %z = call i64 @llvm.smax.i64(i64 %y, i64 -9223372036854775803)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_0_1 = private constant [8 x i8] c"s64_0_1\00"
define i64 @s64_1_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 7)
  %z = call i64 @llvm.smin.i64(i64 %y, i64 7)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_1_0 = private constant [8 x i8] c"s64_1_0\00"
define i64 @s64_1_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smin.i64(i64 %u, i64 7)
  %z = call i64 @llvm.smax.i64(i64 %y, i64 7)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_1_1 = private constant [8 x i8] c"s64_1_1\00"
define i64 @s64_2_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 9)
  %z = call i64 @llvm.smin.i64(i64 %y, i64 3)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_2_0 = private constant [8 x i8] c"s64_2_0\00"
define i64 @s64_2_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smin.i64(i64 %u, i64 3)
  %z = call i64 @llvm.smax.i64(i64 %y, i64 9)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_2_1 = private constant [8 x i8] c"s64_2_1\00"
define i64 @s64_3_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 -9223372036854775808)
  %z = call i64 @llvm.smin.i64(i64 %y, i64 9223372036854775807)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_3_0 = private constant [8 x i8] c"s64_3_0\00"
define i64 @s64_3_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smin.i64(i64 %u, i64 9223372036854775807)
  %z = call i64 @llvm.smax.i64(i64 %y, i64 -9223372036854775808)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_3_1 = private constant [8 x i8] c"s64_3_1\00"
define i64 @s64_4_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 0)
  %z = call i64 @llvm.smin.i64(i64 %y, i64 88)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_4_0 = private constant [8 x i8] c"s64_4_0\00"
define i64 @s64_4_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smin.i64(i64 %u, i64 88)
  %z = call i64 @llvm.smax.i64(i64 %y, i64 0)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@ns64_4_1 = private constant [8 x i8] c"s64_4_1\00"
define i64 @u64_0_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umax.i64(i64 %u, i64 5)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 -10)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_0_0 = private constant [8 x i8] c"u64_0_0\00"
define i64 @u64_0_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umin.i64(i64 %u, i64 -10)
  %z = call i64 @llvm.umax.i64(i64 %y, i64 5)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_0_1 = private constant [8 x i8] c"u64_0_1\00"
define i64 @u64_1_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umax.i64(i64 %u, i64 7)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 7)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_1_0 = private constant [8 x i8] c"u64_1_0\00"
define i64 @u64_1_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umin.i64(i64 %u, i64 7)
  %z = call i64 @llvm.umax.i64(i64 %y, i64 7)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_1_1 = private constant [8 x i8] c"u64_1_1\00"
define i64 @u64_2_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umax.i64(i64 %u, i64 9)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 3)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_2_0 = private constant [8 x i8] c"u64_2_0\00"
define i64 @u64_2_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umin.i64(i64 %u, i64 3)
  %z = call i64 @llvm.umax.i64(i64 %y, i64 9)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_2_1 = private constant [8 x i8] c"u64_2_1\00"
define i64 @u64_3_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umax.i64(i64 %u, i64 0)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 -1)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_3_0 = private constant [8 x i8] c"u64_3_0\00"
define i64 @u64_3_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umin.i64(i64 %u, i64 -1)
  %z = call i64 @llvm.umax.i64(i64 %y, i64 0)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_3_1 = private constant [8 x i8] c"u64_3_1\00"
define i64 @u64_4_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umax.i64(i64 %u, i64 0)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 88)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_4_0 = private constant [8 x i8] c"u64_4_0\00"
define i64 @u64_4_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.umin.i64(i64 %u, i64 88)
  %z = call i64 @llvm.umax.i64(i64 %y, i64 0)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nu64_4_1 = private constant [8 x i8] c"u64_4_1\00"
declare i8 @llvm.smin.i8(i8, i8)
declare i8 @llvm.smax.i8(i8, i8)
declare i8 @llvm.umin.i8(i8, i8)
declare i8 @llvm.umax.i8(i8, i8)
declare i16 @llvm.smin.i16(i16, i16)
declare i16 @llvm.smax.i16(i16, i16)
declare i16 @llvm.umin.i16(i16, i16)
declare i16 @llvm.umax.i16(i16, i16)
declare i32 @llvm.smin.i32(i32, i32)
declare i32 @llvm.smax.i32(i32, i32)
declare i32 @llvm.umin.i32(i32, i32)
declare i32 @llvm.umax.i32(i32, i32)
declare i64 @llvm.smin.i64(i64, i64)
declare i64 @llvm.smax.i64(i64, i64)
declare i64 @llvm.umin.i64(i64, i64)
declare i64 @llvm.umax.i64(i64, i64)
define i64 @x8_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 0)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 88)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx8_0 = private constant [5 x i8] c"x8_0\00"
define i64 @x8_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 -5)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 88)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx8_1 = private constant [5 x i8] c"x8_1\00"
define i64 @x8_2(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 3)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 3)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx8_2 = private constant [5 x i8] c"x8_2\00"
define i64 @x8_3(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 9)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 3)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx8_3 = private constant [5 x i8] c"x8_3\00"
define i64 @x8_4(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 0)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 -1)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx8_4 = private constant [5 x i8] c"x8_4\00"
define i64 @x8_5(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i8 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 39
  %d = trunc i64 %w to i8
  %e = xor i8 %d, 42
  %u = add i8 %x, %e
  %y = call i8 @llvm.smax.i8(i8 %u, i8 1)
  %z = call i8 @llvm.umin.i8(i8 %y, i8 127)
  %q = zext i8 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx8_5 = private constant [5 x i8] c"x8_5\00"
define i64 @x16_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 0)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 88)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx16_0 = private constant [6 x i8] c"x16_0\00"
define i64 @x16_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 -5)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 88)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx16_1 = private constant [6 x i8] c"x16_1\00"
define i64 @x16_2(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 3)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 3)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx16_2 = private constant [6 x i8] c"x16_2\00"
define i64 @x16_3(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 9)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 3)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx16_3 = private constant [6 x i8] c"x16_3\00"
define i64 @x16_4(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 0)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 -1)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx16_4 = private constant [6 x i8] c"x16_4\00"
define i64 @x16_5(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i16 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 9365
  %d = trunc i64 %w to i16
  %e = xor i16 %d, 10922
  %u = add i16 %x, %e
  %y = call i16 @llvm.smax.i16(i16 %u, i16 1)
  %z = call i16 @llvm.umin.i16(i16 %y, i16 32767)
  %q = zext i16 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx16_5 = private constant [6 x i8] c"x16_5\00"
define i64 @x32_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 0)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 88)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx32_0 = private constant [6 x i8] c"x32_0\00"
define i64 @x32_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 -5)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 88)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx32_1 = private constant [6 x i8] c"x32_1\00"
define i64 @x32_2(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 3)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 3)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx32_2 = private constant [6 x i8] c"x32_2\00"
define i64 @x32_3(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 9)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 3)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx32_3 = private constant [6 x i8] c"x32_3\00"
define i64 @x32_4(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 0)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 -1)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx32_4 = private constant [6 x i8] c"x32_4\00"
define i64 @x32_5(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i32 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 613566759
  %d = trunc i64 %w to i32
  %e = xor i32 %d, 715827882
  %u = add i32 %x, %e
  %y = call i32 @llvm.smax.i32(i32 %u, i32 1)
  %z = call i32 @llvm.umin.i32(i32 %y, i32 2147483647)
  %q = zext i32 %z to i64
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx32_5 = private constant [6 x i8] c"x32_5\00"
define i64 @x64_0(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 0)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 88)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx64_0 = private constant [6 x i8] c"x64_0\00"
define i64 @x64_1(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 -5)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 88)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx64_1 = private constant [6 x i8] c"x64_1\00"
define i64 @x64_2(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 3)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 3)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx64_2 = private constant [6 x i8] c"x64_2\00"
define i64 @x64_3(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 9)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 3)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx64_3 = private constant [6 x i8] c"x64_3\00"
define i64 @x64_4(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 0)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 -1)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx64_4 = private constant [6 x i8] c"x64_4\00"
define i64 @x64_5(i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %x = phi i64 [ 1, %entry ], [ %z, %loop ]
  %s = phi i64 [ 0, %entry ], [ %s2, %loop ]
  %w = mul i64 %i, 2635249153387078805
  %d = add i64 %w, 0
  %e = xor i64 %d, 3074457345618258602
  %u = add i64 %x, %e
  %y = call i64 @llvm.smax.i64(i64 %u, i64 1)
  %z = call i64 @llvm.umin.i64(i64 %y, i64 9223372036854775807)
  %q = add i64 %z, 0
  %s1 = mul i64 %s, 31
  %s2 = add i64 %s1, %q
  %i1 = add i64 %i, 1
  %c = icmp eq i64 %i1, %n
  br i1 %c, label %out, label %loop
out:
  ret i64 %s2
}
@nx64_5 = private constant [6 x i8] c"x64_5\00"
define i32 @main() {
  %rs8_0_0 = call i64 @s8_0_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_0_0, i64 %rs8_0_0)
  %rs8_0_1 = call i64 @s8_0_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_0_1, i64 %rs8_0_1)
  %rs8_1_0 = call i64 @s8_1_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_1_0, i64 %rs8_1_0)
  %rs8_1_1 = call i64 @s8_1_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_1_1, i64 %rs8_1_1)
  %rs8_2_0 = call i64 @s8_2_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_2_0, i64 %rs8_2_0)
  %rs8_2_1 = call i64 @s8_2_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_2_1, i64 %rs8_2_1)
  %rs8_3_0 = call i64 @s8_3_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_3_0, i64 %rs8_3_0)
  %rs8_3_1 = call i64 @s8_3_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_3_1, i64 %rs8_3_1)
  %rs8_4_0 = call i64 @s8_4_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_4_0, i64 %rs8_4_0)
  %rs8_4_1 = call i64 @s8_4_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns8_4_1, i64 %rs8_4_1)
  %ru8_0_0 = call i64 @u8_0_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_0_0, i64 %ru8_0_0)
  %ru8_0_1 = call i64 @u8_0_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_0_1, i64 %ru8_0_1)
  %ru8_1_0 = call i64 @u8_1_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_1_0, i64 %ru8_1_0)
  %ru8_1_1 = call i64 @u8_1_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_1_1, i64 %ru8_1_1)
  %ru8_2_0 = call i64 @u8_2_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_2_0, i64 %ru8_2_0)
  %ru8_2_1 = call i64 @u8_2_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_2_1, i64 %ru8_2_1)
  %ru8_3_0 = call i64 @u8_3_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_3_0, i64 %ru8_3_0)
  %ru8_3_1 = call i64 @u8_3_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_3_1, i64 %ru8_3_1)
  %ru8_4_0 = call i64 @u8_4_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_4_0, i64 %ru8_4_0)
  %ru8_4_1 = call i64 @u8_4_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu8_4_1, i64 %ru8_4_1)
  %rs16_0_0 = call i64 @s16_0_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_0_0, i64 %rs16_0_0)
  %rs16_0_1 = call i64 @s16_0_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_0_1, i64 %rs16_0_1)
  %rs16_1_0 = call i64 @s16_1_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_1_0, i64 %rs16_1_0)
  %rs16_1_1 = call i64 @s16_1_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_1_1, i64 %rs16_1_1)
  %rs16_2_0 = call i64 @s16_2_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_2_0, i64 %rs16_2_0)
  %rs16_2_1 = call i64 @s16_2_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_2_1, i64 %rs16_2_1)
  %rs16_3_0 = call i64 @s16_3_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_3_0, i64 %rs16_3_0)
  %rs16_3_1 = call i64 @s16_3_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_3_1, i64 %rs16_3_1)
  %rs16_4_0 = call i64 @s16_4_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_4_0, i64 %rs16_4_0)
  %rs16_4_1 = call i64 @s16_4_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns16_4_1, i64 %rs16_4_1)
  %ru16_0_0 = call i64 @u16_0_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_0_0, i64 %ru16_0_0)
  %ru16_0_1 = call i64 @u16_0_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_0_1, i64 %ru16_0_1)
  %ru16_1_0 = call i64 @u16_1_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_1_0, i64 %ru16_1_0)
  %ru16_1_1 = call i64 @u16_1_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_1_1, i64 %ru16_1_1)
  %ru16_2_0 = call i64 @u16_2_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_2_0, i64 %ru16_2_0)
  %ru16_2_1 = call i64 @u16_2_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_2_1, i64 %ru16_2_1)
  %ru16_3_0 = call i64 @u16_3_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_3_0, i64 %ru16_3_0)
  %ru16_3_1 = call i64 @u16_3_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_3_1, i64 %ru16_3_1)
  %ru16_4_0 = call i64 @u16_4_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_4_0, i64 %ru16_4_0)
  %ru16_4_1 = call i64 @u16_4_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu16_4_1, i64 %ru16_4_1)
  %rs32_0_0 = call i64 @s32_0_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_0_0, i64 %rs32_0_0)
  %rs32_0_1 = call i64 @s32_0_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_0_1, i64 %rs32_0_1)
  %rs32_1_0 = call i64 @s32_1_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_1_0, i64 %rs32_1_0)
  %rs32_1_1 = call i64 @s32_1_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_1_1, i64 %rs32_1_1)
  %rs32_2_0 = call i64 @s32_2_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_2_0, i64 %rs32_2_0)
  %rs32_2_1 = call i64 @s32_2_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_2_1, i64 %rs32_2_1)
  %rs32_3_0 = call i64 @s32_3_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_3_0, i64 %rs32_3_0)
  %rs32_3_1 = call i64 @s32_3_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_3_1, i64 %rs32_3_1)
  %rs32_4_0 = call i64 @s32_4_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_4_0, i64 %rs32_4_0)
  %rs32_4_1 = call i64 @s32_4_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns32_4_1, i64 %rs32_4_1)
  %ru32_0_0 = call i64 @u32_0_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_0_0, i64 %ru32_0_0)
  %ru32_0_1 = call i64 @u32_0_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_0_1, i64 %ru32_0_1)
  %ru32_1_0 = call i64 @u32_1_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_1_0, i64 %ru32_1_0)
  %ru32_1_1 = call i64 @u32_1_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_1_1, i64 %ru32_1_1)
  %ru32_2_0 = call i64 @u32_2_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_2_0, i64 %ru32_2_0)
  %ru32_2_1 = call i64 @u32_2_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_2_1, i64 %ru32_2_1)
  %ru32_3_0 = call i64 @u32_3_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_3_0, i64 %ru32_3_0)
  %ru32_3_1 = call i64 @u32_3_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_3_1, i64 %ru32_3_1)
  %ru32_4_0 = call i64 @u32_4_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_4_0, i64 %ru32_4_0)
  %ru32_4_1 = call i64 @u32_4_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu32_4_1, i64 %ru32_4_1)
  %rs64_0_0 = call i64 @s64_0_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_0_0, i64 %rs64_0_0)
  %rs64_0_1 = call i64 @s64_0_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_0_1, i64 %rs64_0_1)
  %rs64_1_0 = call i64 @s64_1_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_1_0, i64 %rs64_1_0)
  %rs64_1_1 = call i64 @s64_1_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_1_1, i64 %rs64_1_1)
  %rs64_2_0 = call i64 @s64_2_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_2_0, i64 %rs64_2_0)
  %rs64_2_1 = call i64 @s64_2_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_2_1, i64 %rs64_2_1)
  %rs64_3_0 = call i64 @s64_3_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_3_0, i64 %rs64_3_0)
  %rs64_3_1 = call i64 @s64_3_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_3_1, i64 %rs64_3_1)
  %rs64_4_0 = call i64 @s64_4_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_4_0, i64 %rs64_4_0)
  %rs64_4_1 = call i64 @s64_4_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @ns64_4_1, i64 %rs64_4_1)
  %ru64_0_0 = call i64 @u64_0_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_0_0, i64 %ru64_0_0)
  %ru64_0_1 = call i64 @u64_0_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_0_1, i64 %ru64_0_1)
  %ru64_1_0 = call i64 @u64_1_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_1_0, i64 %ru64_1_0)
  %ru64_1_1 = call i64 @u64_1_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_1_1, i64 %ru64_1_1)
  %ru64_2_0 = call i64 @u64_2_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_2_0, i64 %ru64_2_0)
  %ru64_2_1 = call i64 @u64_2_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_2_1, i64 %ru64_2_1)
  %ru64_3_0 = call i64 @u64_3_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_3_0, i64 %ru64_3_0)
  %ru64_3_1 = call i64 @u64_3_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_3_1, i64 %ru64_3_1)
  %ru64_4_0 = call i64 @u64_4_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_4_0, i64 %ru64_4_0)
  %ru64_4_1 = call i64 @u64_4_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nu64_4_1, i64 %ru64_4_1)
  %rx8_0 = call i64 @x8_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx8_0, i64 %rx8_0)
  %rx8_1 = call i64 @x8_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx8_1, i64 %rx8_1)
  %rx8_2 = call i64 @x8_2(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx8_2, i64 %rx8_2)
  %rx8_3 = call i64 @x8_3(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx8_3, i64 %rx8_3)
  %rx8_4 = call i64 @x8_4(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx8_4, i64 %rx8_4)
  %rx8_5 = call i64 @x8_5(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx8_5, i64 %rx8_5)
  %rx16_0 = call i64 @x16_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx16_0, i64 %rx16_0)
  %rx16_1 = call i64 @x16_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx16_1, i64 %rx16_1)
  %rx16_2 = call i64 @x16_2(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx16_2, i64 %rx16_2)
  %rx16_3 = call i64 @x16_3(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx16_3, i64 %rx16_3)
  %rx16_4 = call i64 @x16_4(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx16_4, i64 %rx16_4)
  %rx16_5 = call i64 @x16_5(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx16_5, i64 %rx16_5)
  %rx32_0 = call i64 @x32_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx32_0, i64 %rx32_0)
  %rx32_1 = call i64 @x32_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx32_1, i64 %rx32_1)
  %rx32_2 = call i64 @x32_2(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx32_2, i64 %rx32_2)
  %rx32_3 = call i64 @x32_3(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx32_3, i64 %rx32_3)
  %rx32_4 = call i64 @x32_4(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx32_4, i64 %rx32_4)
  %rx32_5 = call i64 @x32_5(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx32_5, i64 %rx32_5)
  %rx64_0 = call i64 @x64_0(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx64_0, i64 %rx64_0)
  %rx64_1 = call i64 @x64_1(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx64_1, i64 %rx64_1)
  %rx64_2 = call i64 @x64_2(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx64_2, i64 %rx64_2)
  %rx64_3 = call i64 @x64_3(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx64_3, i64 %rx64_3)
  %rx64_4 = call i64 @x64_4(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx64_4, i64 %rx64_4)
  %rx64_5 = call i64 @x64_5(i64 700)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @nx64_5, i64 %rx64_5)
  ret i32 0
}
