; `while (a[i] < x) i++;` reads the old i when it stops: it was kept beside the next one, with two copies and a jump at each turn (quicksort). Counting
; first needs one register. Pointers, 8 to 64 bits, steps down, a variable that starts from a constant, one read by another variable of the loop.
@a = global [12 x i32] [i32 -9, i32 1, i32 4, i32 6, i32 7, i32 11, i32 15, i32 19, i32 28, i32 30, i32 99, i32 200], align 16
@fmt = private constant [25 x i8] c"%d %d %d %d %d %d %d %d\0A\00"
@txt = private constant [15 x i8] c"   some  text \00"
declare i32 @printf(ptr, ...)
define i32 @up(i32 %x, i32 %from) noinline {
entry:
  br label %l
l:
  %i = phi i32 [ %from, %entry ], [ %j, %b ]
  %s = sext i32 %i to i64
  %p = getelementptr i32, ptr @a, i64 %s
  %v = load i32, ptr %p
  %c = icmp slt i32 %v, %x
  br i1 %c, label %b, label %o
b:
  %j = add nsw i32 %i, 1
  br label %l
o:
  %m = mul i32 %i, 1000
  %r = add i32 %m, %v
  ret i32 %r
}
define i32 @down(i32 %x) noinline {
entry:
  br label %l
l:
  %p = phi ptr [ getelementptr (i8, ptr @a, i64 44), %entry ], [ %q, %l ]
  %n = phi i32 [ 0, %entry ], [ %n1, %l ]
  %v = load i32, ptr %p
  %q = getelementptr inbounds i8, ptr %p, i64 -4
  %n1 = add i32 %n, 1
  %c = icmp sgt i32 %v, %x
  br i1 %c, label %l, label %o
o:
  %w = load i32, ptr %p
  %d = ptrtoint ptr %p to i64
  %e = sub i64 %d, ptrtoint (ptr @a to i64)
  %f = trunc i64 %e to i32
  %m = mul i32 %w, 100
  %g = add i32 %m, %f
  %h = xor i32 %g, %n
  ret i32 %h
}
define i32 @spaces(ptr %t) noinline {
entry:
  br label %l
l:
  %p = phi ptr [ %t, %entry ], [ %q, %l ]
  %last = phi ptr [ null, %entry ], [ %p, %l ]
  %k = phi i8 [ -2, %entry ], [ %k1, %l ]
  %v = load i8, ptr %p
  %q = getelementptr i8, ptr %p, i64 1
  %k1 = add i8 %k, 1
  %c = icmp eq i8 %v, 32
  br i1 %c, label %l, label %o
o:
  %a = ptrtoint ptr %p to i64
  %b = ptrtoint ptr %last to i64
  %d = sub i64 %a, %b
  %e = trunc i64 %d to i32
  %f = sext i8 %k to i32
  %g = mul i32 %e, 10
  %h = add i32 %g, %f
  ret i32 %h
}
; Two ways out, one of which reads the next value.
define i64 @both(i64 %x, i64 %n) noinline {
entry:
  br label %l
l:
  %i = phi i64 [ 3, %entry ], [ %j, %m ]
  %q = mul i64 %i, %i
  %c = icmp ugt i64 %q, %x
  br i1 %c, label %a, label %m
m:
  %j = add i64 %i, 7
  %e = icmp ugt i64 %j, %n
  br i1 %e, label %b, label %l
a:
  %r = mul i64 %i, 3
  ret i64 %r
b:
  %s = add i64 %i, %j
  ret i64 %s
}
define i32 @main() {
  %a = call i32 @up(i32 12, i32 0)
  %b = call i32 @up(i32 12, i32 6)
  %c = call i32 @up(i32 -50, i32 0)
  %d = call i32 @down(i32 20)
  %e = call i32 @down(i32 500)
  %f = call i32 @spaces(ptr @txt)
  %g = call i64 @both(i64 1000, i64 5000)
  %h = call i64 @both(i64 100000, i64 50)
  %gt = trunc i64 %g to i32
  %ht = trunc i64 %h to i32
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d, i32 %e, i32 %f, i32 %gt, i32 %ht)
  ret i32 0
}
