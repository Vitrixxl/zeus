; The nets of a cell, then the cells of each net (ms-ks): once the loops are laid out, the header of the outer one follows the block that goes back to
; it. Aligning that header put `nop`s on the path of every turn, up to a quarter of the instructions. What is aligned must be a block that is jumped
; to and hardly fallen into: here the one that loads the next net.
define float @cost(ptr %nets, ptr %cells, ptr %weights, i64 %k) {
entry:
  br label %net
net:
  %o = phi ptr [ %nets, %entry ], [ %on, %after ]
  %s = phi float [ 0.0, %entry ], [ %s3, %after ]
  %ip = getelementptr i8, ptr %o, i64 8
  %i = load i64, ptr %ip
  %wp = getelementptr float, ptr %weights, i64 %i
  %w = load float, ptr %wp
  %hp = getelementptr ptr, ptr %cells, i64 %i
  %h = load ptr, ptr %hp
  %z = icmp eq ptr %h, null
  br i1 %z, label %after, label %loop
loop:
  %p = phi ptr [ %n, %step ], [ %h, %net ]
  %t = phi float [ %t2, %step ], [ %s, %net ]
  %vp = getelementptr i8, ptr %p, i64 8
  %v = load i64, ptr %vp
  %c = icmp eq i64 %v, %k
  br i1 %c, label %hit, label %step
hit:
  %t1 = fadd float %t, %w
  br label %step
step:
  %t2 = phi float [ %t1, %hit ], [ %t, %loop ]
  %n = load ptr, ptr %p
  %e = icmp eq ptr %n, null
  br i1 %e, label %after, label %loop
after:
  %s3 = phi float [ %s, %net ], [ %t2, %step ]
  %on = load ptr, ptr %o
  %oe = icmp eq ptr %on, null
  br i1 %oe, label %out, label %net
out:
  ret float %s3
}
