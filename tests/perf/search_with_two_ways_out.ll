; for (;;) { if (a[i] == x) break; if (a[i + 1] == x) break; i += 2; } with the counter as address: `add i, 16; jne` is one operation for the processor, that waits for the
; unit that takes jumps, and the loads of the next turn wait for it. Wanted: `add; test; jne`, 1.2 cycles a turn instead of 1.8 on the fast cores (ms-em3d 22 % faster).
; Seen with `zllc` on this file: the loop passes may choose another counter. Only with a jump out in the middle, and in a short loop: elsewhere the instruction is lost.
target triple = "x86_64-unknown-linux-gnu"

define i1 @find(ptr %end, i64 %from, ptr %x) {
b:
  br label %l
l:
  %i = phi i64 [ %from, %b ], [ %j, %m ]
  %p = getelementptr i8, ptr %end, i64 %i
  %v = load ptr, ptr %p
  %c = icmp eq ptr %v, %x
  br i1 %c, label %e, label %k
k:
  %q = getelementptr i8, ptr %p, i64 8
  %w = load ptr, ptr %q
  %d = icmp eq ptr %w, %x
  br i1 %d, label %e, label %m
m:
  %j = add i64 %i, 16
  %z = icmp ne i64 %j, 0
  br i1 %z, label %l, label %e
e:
  %r = phi i1 [ true, %l ], [ true, %k ], [ false, %m ]
  ret i1 %r
}
