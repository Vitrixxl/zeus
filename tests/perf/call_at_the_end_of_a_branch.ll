; `if (x) f(x);` at the end of a function (any destructor, rs-trees 3 %, lua-cd and rs-syn 1 to 2 %): clang jumps to f, and the function has no frame. Zeus called
; it and returned after it, because the return was in another block (opt, `leaves::returns`).
declare void @f(ptr)
define void @drop(ptr %p) {
  %x = load ptr, ptr %p
  %c = icmp eq ptr %x, null
  br i1 %c, label %out, label %some
some:
  tail call void @f(ptr %x)
  br label %out
out:
  ret void
}
