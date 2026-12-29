; `v & -21` is computed in the slot its family shares, so no instruction defines it in a register: the edge into the inner loop that brings it back
; is its only reload (x64: a value `made` in its slot was never given to `color`, and that reload was dropped; `tests/fuzz/crash-yarpgen-1543028806.ll`).
@fmt = private constant [12 x i8] c"%llx %x %x\0A\00"
@big = global [64 x [11 x [8 x i64]]] zeroinitializer
@bytes = global [16 x [11 x i8]] zeroinitializer
@seen = global i64 0
@last = global i64 0
declare i16 @llvm.umin.i16(i16, i16)
declare i32 @printf(ptr, ...)
define i64 @f(i32 %a, i1 %b, i8 %c, i64 %d, ptr %tab, i64 %i, i64 %k, i64 %l, ptr %big, i64 %m, i64 %start, i32 %turns) noinline {
entry:
  br label %outer
outer:
  %t = phi i32 [ 0, %entry ], [ %t1, %next ]
  %o = phi i8 [ 0, %entry ], [ %o1, %next ]
  %h = phi i16 [ 7, %entry ], [ %h1, %next ]
  %v = phi i64 [ %start, %entry ], [ %w, %next ]
  %o1 = or i8 %o, %c
  %p = getelementptr [2 x i8], ptr %tab, i64 %i
  %q = load i16, ptr %p, align 2
  %h1 = call i16 @llvm.umin.i16(i16 %h, i16 %q)
  %e = sext i16 %q to i32
  %g0 = srem i32 %e, %turns
  %g = add i32 %g0, %t
  %more = icmp sgt i32 %g, %a
  br i1 %more, label %inner.pre, label %next
inner.pre:
  %gep = getelementptr [11 x i8], ptr @bytes, i64 %k
  %x = and i64 %v, -21
  br label %inner
inner:
  %n = phi i32 [ 0, %inner.pre ], [ %n1, %inner.end ]
  br i1 %b, label %deep.pre, label %inner.end
deep.pre:
  br label %deep
deep:
  %l0 = phi i64 [ %start, %deep.pre ], [ %m0, %deep ]
  %z = phi i64 [ 0, %deep.pre ], [ %z1, %deep ]
  %b1 = getelementptr [968 x i8], ptr %big, i64 %l
  %sel = select i1 %b, i64 133781595, i64 0
  %b2 = getelementptr [88 x i8], ptr %b1, i64 %m
  %b3 = getelementptr [8 x i8], ptr %b2, i64 %i
  store volatile i64 %sel, ptr %b3, align 8
  store volatile i8 %c, ptr %gep, align 1
  %m0 = add i64 %l0, %l
  store volatile i64 %m0, ptr @last
  %z1 = add i64 %z, 1
  %zc = icmp ult i64 %z1, %d
  br i1 %zc, label %deep, label %inner.end
inner.end:
  store volatile i64 %x, ptr @seen, align 8
  %n1 = add i32 %n, 1
  %nc = icmp ult i32 %n1, 2
  br i1 %nc, label %inner, label %next
next:
  %w = phi i64 [ 0, %outer ], [ %x, %inner.end ]
  store volatile i64 %d, ptr @last, align 8
  %t1 = add i32 %t, 1
  %tc = icmp slt i32 %t1, %turns
  br i1 %tc, label %outer, label %out
out:
  %r8 = zext i8 %o1 to i64
  %h8 = zext i16 %h1 to i64
  %r7 = add i64 %r8, %h8
  %y = load i64, ptr @seen, align 8
  %r6 = mul i64 %y, 3
  %r5 = add i64 %r6, %w
  %r = xor i64 %r5, %r7
  ret i64 %r
}
@tab = global [4 x i16] [i16 1, i16 2, i16 3, i16 4]
define i32 @main() {
  %a = call i64 @f(i32 -5, i1 true, i8 2, i64 3, ptr @tab, i64 1, i64 2, i64 1, ptr @big, i64 2, i64 u0x90345678DEADBEEF, i32 3)
  %b = call i64 @f(i32 3, i1 true, i8 2, i64 3, ptr @tab, i64 1, i64 2, i64 1, ptr @big, i64 2, i64 u0x90345678DEADBEEF, i32 3)
  %c = call i64 @f(i32 -5, i1 false, i8 64, i64 3, ptr @tab, i64 1, i64 2, i64 1, ptr @big, i64 2, i64 -1, i32 1)
  %b0 = trunc i64 %b to i32
  %c0 = trunc i64 %c to i32
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %a, i32 %b0, i32 %c0)
  ret i32 0
}
