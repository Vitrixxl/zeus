; if (!a) return 0; if (!b) return 0; if (!c) return 0; ... Wanted: one `xor eax, eax` before the first test. Seen before: one before each. (ms-pathfinder)
target triple = "x86_64-unknown-linux-gnu"
declare i32 @g(ptr, ptr, ptr)

define i32 @f(ptr %a, ptr %b, ptr %c) {
  %1 = icmp eq ptr %a, null
  br i1 %1, label %no, label %x
x:
  %2 = icmp eq ptr %b, null
  br i1 %2, label %no, label %y
y:
  %3 = icmp eq ptr %c, null
  br i1 %3, label %no, label %z
z:
  %4 = call i32 @g(ptr %a, ptr %b, ptr %c)
  %5 = add i32 %4, 1
  br label %no
no:
  %r = phi i32 [ 0, %0 ], [ 0, %x ], [ 0, %y ], [ %5, %z ]
  ret i32 %r
}
