; `if (--p->count <= 0) free(p)`: clang -O3 writes `decl (%rdi); jle`. Zeus loaded the count, stored it less one and compared the old value: 5
; instructions, at every release of a value in an interpreter (js-richards) or a Rust `Rc`.
declare void @free(ptr)
define void @release(ptr %p) {
  %x = load i32, ptr %p, align 4
  %d = add nsw i32 %x, -1
  store i32 %d, ptr %p, align 4
  %c = icmp slt i32 %x, 2
  br i1 %c, label %last, label %out
last:
  tail call void @free(ptr %p)
  ret void
out:
  ret void
}
