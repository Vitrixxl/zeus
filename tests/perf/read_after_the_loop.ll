; A search that is left in the middle of a turn: the place found is i, or i + 1, and the counter has been stepped. Zeus computed i + 1 at each turn for a phi after the loop,
; and kept the old i in a register of its own, with a copy and a jump at the end of each turn (lodepng 5 % fewer instructions, rs-markdown 2 %, coremark, zlib 1 %). Now computed on
; the way out, and i is the next one less its step (x64, `isel/exits.rs`).
define i64 @find(ptr %a, i64 %n, ptr %t) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i2, %more ]
  %p = getelementptr i8, ptr %a, i64 %i
  %x = load i8, ptr %p
  %xx = zext i8 %x to i64
  %tx = getelementptr i8, ptr %t, i64 %xx
  %hit = load i8, ptr %tx
  %c = icmp eq i8 %hit, 0
  br i1 %c, label %second, label %out
second:
  %i1 = add i64 %i, 1
  %q = getelementptr i8, ptr %a, i64 %i1
  %y = load i8, ptr %q
  %yy = zext i8 %y to i64
  %ty = getelementptr i8, ptr %t, i64 %yy
  %hit2 = load i8, ptr %ty
  %d = icmp eq i8 %hit2, 0
  %i3 = add i64 %i, 1
  br i1 %d, label %more, label %out
more:
  %i2 = add i64 %i, 2
  %e = icmp ult i64 %i2, %n
  br i1 %e, label %loop, label %out
out:
  %r = phi i64 [ %i, %loop ], [ %i3, %second ], [ %i, %more ]
  ret i64 %r
}
