; A 64-bit counter and its low half, stepped together: one register, whatever the counter does above 32 bits, and a step that goes down.
target triple = "x86_64-unknown-linux-gnu"

@fmt = private constant [17 x i8] c"%s %lld %d %lld\0A\00"
@a = private constant [3 x i8] c"up\00"
@b = private constant [5 x i8] c"down\00"
@c = private constant [5 x i8] c"wide\00"
@d = private constant [6 x i8] c"after\00"
@n = global i32 7
declare i32 @printf(ptr, ...)

; The bound is read again at each turn; the old value is still read after the step.
define i64 @up(i64 %from) noinline {
b:
  br label %l
l:
  %i = phi i64 [ %from, %b ], [ %j, %l ]
  %s = phi i64 [ 0, %b ], [ %s2, %l ]
  %t = trunc i64 %i to i32
  %u = add i32 %t, 1
  %m = load volatile i32, ptr @n
  %x = mul i64 %i, 3
  %s1 = add i64 %s, %x
  %w = zext i32 %u to i64
  %s2 = xor i64 %s1, %w
  %c = icmp slt i32 %u, %m
  %j = add i64 %i, 1
  br i1 %c, label %l, label %e
e:
  %r = add i64 %s2, %j
  ret i64 %r
}
; The low step is read before the counter's, and only on the way out.
define i32 @down(ptr %p, ptr %q, i64 %from) noinline {
b:
  br label %l
l:
  %i = phi i64 [ %from, %b ], [ %j, %k ]
  %t = trunc nsw i64 %i to i32
  %pi = getelementptr i32, ptr %p, i64 %i
  %qi = getelementptr i32, ptr %q, i64 %i
  %x = load i32, ptr %pi
  %y = load i32, ptr %qi
  %z = and i32 %x, %y
  %f = icmp ne i32 %z, 0
  br i1 %f, label %e, label %k
k:
  %u = add nsw i32 %t, -1
  %c = icmp sgt i64 %i, 1
  %j = add nsw i64 %i, -1
  br i1 %c, label %l, label %e
e:
  %r = phi i32 [ %t, %l ], [ %u, %k ]
  ret i32 %r
}
; The counter's step is made first, in a block before.
define i64 @after(i64 %from, i32 %stop) noinline {
b:
  br label %l
l:
  %i = phi i64 [ %from, %b ], [ %j, %o ]
  %s = phi i64 [ 0, %b ], [ %s2, %o ]
  %j = add i64 %i, 5
  %odd = and i64 %i, 1
  %c0 = icmp eq i64 %odd, 0
  br i1 %c0, label %o, label %q
q:
  %s1 = add i64 %s, %i
  br label %o
o:
  %s0 = phi i64 [ %s, %l ], [ %s1, %q ]
  %t = trunc i64 %i to i32
  %u = add i32 %t, 5
  %w = sext i32 %u to i64
  %s2 = add i64 %s0, %w
  %c = icmp eq i32 %u, %stop
  br i1 %c, label %e, label %l
e:
  ret i64 %s2
}
; The value on the way out goes through a block of its own; it is read by a phi only.
define i32 @partition(ptr %a, i32 %hi, i32 %x) noinline {
b:
  %h = sext i32 %hi to i64
  %ph = getelementptr i32, ptr %a, i64 %h
  %v0 = load i32, ptr %ph
  %c0 = icmp slt i32 %x, %v0
  br i1 %c0, label %l, label %m
l:
  %i = phi i64 [ %j, %l ], [ %h, %b ]
  %t = trunc nsw i64 %i to i32
  %u = add nsw i32 %t, -1
  %g = getelementptr i32, ptr %a, i64 %i
  %p = getelementptr i8, ptr %g, i64 -4
  %v = load i32, ptr %p
  %c = icmp slt i32 %x, %v
  %j = add i64 %i, -1
  br i1 %c, label %l, label %out
out:
  br label %m
m:
  %q = phi ptr [ %ph, %b ], [ %p, %out ]
  %r = phi i32 [ %hi, %b ], [ %u, %out ]
  %w = load i32, ptr %q
  %r10 = mul i32 %r, 100
  %z = add i32 %r10, %w
  ret i32 %z
}
@row = constant [6 x i32] [i32 3, i32 9, i32 8, i32 2, i32 7, i32 30]
define i32 @main() {
  %p = alloca [8 x i32]
  %q = alloca [8 x i32]
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 32, i1 false)
  call void @llvm.memset.p0.i64(ptr %q, i8 0, i64 32, i1 false)
  %u0 = call i64 @up(i64 0)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @a, i64 %u0, i32 0, i64 0)
  %u1 = call i64 @up(i64 4294967293)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @c, i64 %u1, i32 0, i64 0)
  %d0 = call i32 @down(ptr %p, ptr %q, i64 7)
  %p3 = getelementptr i32, ptr %p, i64 3
  %q3 = getelementptr i32, ptr %q, i64 3
  store i32 6, ptr %p3
  store i32 2, ptr %q3
  %d1 = call i32 @down(ptr %p, ptr %q, i64 7)
  %d2 = call i32 @down(ptr %p, ptr %q, i64 2)
  %dd = zext i32 %d2 to i64
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @b, i64 %dd, i32 %d0, i64 0)
  %dl = sext i32 %d1 to i64
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @b, i64 %dl, i32 %d1, i64 1)
  %e0 = call i64 @after(i64 4294967290, i32 19)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @d, i64 %e0, i32 0, i64 0)
  %f0 = call i32 @partition(ptr @row, i32 5, i32 5)
  %f1 = call i32 @partition(ptr @row, i32 5, i32 29)
  %f2 = call i32 @partition(ptr @row, i32 0, i32 9)
  %f2w = zext i32 %f2 to i64
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @b, i64 %f2w, i32 %f0, i64 2)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr @b, i64 %f2w, i32 %f1, i64 3)
  ret i32 0
}
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
