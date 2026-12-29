; if (a[i] > a[i+1]) swap(a[i], a[i+1]);  i++    (ss-st-bubblesort, 1.5 times clang's cycles; the same in ss-reedsolomon: `if (x) s[j] ^= ...` with j fixed in the
; loop). On both ways out of the `if` the next turn's a[i] is known: what was stored there, or what was loaded. clang keeps it in a register and loads
; one element a turn; Zeus loads it back right after the store. For loops/carry.rs (or the PRE of combine, across the way back of a loop).
define void @pass(ptr %a, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %next ]
  %p = getelementptr i32, ptr %a, i64 %i
  %x = load i32, ptr %p
  %j = add nuw nsw i64 %i, 1
  %q = getelementptr i32, ptr %a, i64 %j
  %y = load i32, ptr %q
  %c = icmp sgt i32 %x, %y
  br i1 %c, label %swap, label %next
swap:
  store i32 %y, ptr %p
  store i32 %x, ptr %q
  br label %next
next:
  %d = icmp ult i64 %j, %n
  br i1 %d, label %loop, label %out
out:
  ret void
}
