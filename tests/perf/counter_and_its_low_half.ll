; for (int i = 0; i < t->n; i++) if (t->e[i]) f(t->e[i]); the bound is read again at each turn. The counter is 64 bits wide, the test asks for its low half.
; Wanted at the end of a turn: `inc; cmp r32, [mem]; jl`. Seen before: two `lea` of the same step and a copy. (awfy-storage, ss-st-quicksort, espresso)
target triple = "x86_64-unknown-linux-gnu"
declare void @f(ptr)

define void @destroy(ptr %t) {
b:
  %n = load i32, ptr %t
  %c0 = icmp sgt i32 %n, 0
  br i1 %c0, label %l, label %e
l:
  %i = phi i64 [ 0, %b ], [ %j, %k ]
  %low = trunc nuw i64 %i to i32
  %p = getelementptr inbounds { i32, [1 x ptr] }, ptr %t, i64 0, i32 1, i64 %i
  %x = load ptr, ptr %p
  %z = icmp eq ptr %x, null
  br i1 %z, label %k, label %call
call:
  call void @f(ptr %x)
  br label %k
k:
  %u = add nuw nsw i32 %low, 1
  %m = load i32, ptr %t
  %c = icmp slt i32 %u, %m
  %j = add nuw i64 %i, 1
  br i1 %c, label %l, label %e
e:
  ret void
}
