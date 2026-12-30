; What compares two keys gives -1, 0 or 1, of which the callers read the sign: the answers must stay those of the comparison itself.
; wanted: exit 0
@keys = global [6 x i32] [i32 -2147483648, i32 -1, i32 0, i32 1, i32 2147483647, i32 7]

define i32 @cmp(i32 %a, i32 %b) {
  %e = icmp eq i32 %a, %b
  br i1 %e, label %same, label %other
same:
  br label %end
other:
  %l = icmp slt i32 %a, %b
  %s = select i1 %l, i32 -1, i32 1
  br label %end
end:
  %r = phi i32 [ 0, %same ], [ %s, %other ]
  ret i32 %r
}

define i32 @side(i32 %a, i32 %b) noinline {
  %c = call i32 @cmp(i32 %a, i32 %b)
  %n = icmp slt i32 %c, 0
  br i1 %n, label %left, label %rest
left:
  ret i32 10
rest:
  %p = icmp sgt i32 %c, 0
  br i1 %p, label %right, label %same
right:
  ret i32 20
same:
  ret i32 30
}

define i64 @index(i32 %a, i32 %b) noinline {
  %c = call i32 @cmp(i32 %a, i32 %b)
  %n = icmp slt i32 %c, 0
  %z = zext i1 %n to i64
  %x = xor i64 %z, 1
  %k = lshr i32 3, %c
  %m = mul i32 %c, 5
  %q = sub i32 9, %m
  %w = zext i32 %q to i64
  %t = icmp eq i32 %c, -1
  %kk = select i1 %t, i32 3, i32 %k
  %y = zext i32 %kk to i64
  %r1 = add i64 %x, %w
  %r2 = shl i64 %y, 8
  %r = add i64 %r1, %r2
  ret i64 %r
}

define i32 @main() {
entry:
  br label %outer
outer:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %bad0 = phi i32 [ 0, %entry ], [ %bad3, %next ]
  %pi = getelementptr i32, ptr @keys, i64 %i
  %a = load volatile i32, ptr %pi
  br label %inner
inner:
  %j = phi i64 [ 0, %outer ], [ %j1, %inner ]
  %bad = phi i32 [ %bad0, %outer ], [ %bad3, %inner ]
  %pj = getelementptr i32, ptr @keys, i64 %j
  %b = load volatile i32, ptr %pj
  %lt = icmp slt i32 %a, %b
  %gt = icmp sgt i32 %a, %b
  %w0 = select i1 %gt, i32 20, i32 30
  %want = select i1 %lt, i32 10, i32 %w0
  %got = call i32 @side(i32 %a, i32 %b)
  %d = icmp ne i32 %got, %want
  %x0 = select i1 %gt, i64 261, i64 778
  %xw = select i1 %lt, i64 782, i64 %x0
  %xg = call i64 @index(i32 %a, i32 %b)
  %f = icmp ne i64 %xg, %xw
  %d1 = zext i1 %d to i32
  %f1 = zext i1 %f to i32
  %bad1 = add i32 %bad, %d1
  %bad3 = add i32 %bad1, %f1
  %j1 = add i64 %j, 1
  %je = icmp eq i64 %j1, 6
  br i1 %je, label %next, label %inner
next:
  %i1 = add i64 %i, 1
  %ie = icmp eq i64 %i1, 6
  br i1 %ie, label %done, label %outer
done:
  ret i32 %bad3
}
