; `jmp [table + 8 * i]`: only if the address is still there when the registers of the caller are back, and if nothing was written in the table since it was read.
@.f = private constant [4 x i8] c"%d\0A\00"
@t = global [2 x ptr] [ptr @one, ptr @two]
declare i32 @printf(ptr, ...)
define i32 @one(i32 %a, ptr %p) noinline {
  %r = add i32 %a, 100
  ret i32 %r
}
define i32 @two(i32 %a, ptr %p) noinline {
  %r = mul i32 %a, 3
  ret i32 %r
}
define i32 @plain(i32 %a, ptr %p, i64 %i) noinline {
  %q = getelementptr ptr, ptr %p, i64 %i
  %f = load ptr, ptr %q
  %r = tail call i32 %f(i32 %a, ptr %p)
  ret i32 %r
}
; The function is read before the table changes.
define i32 @changed(i32 %a, ptr %p, i64 %i) noinline {
  %q = getelementptr ptr, ptr %p, i64 %i
  %f = load ptr, ptr %q
  store ptr @two, ptr %q
  %r = tail call i32 %f(i32 %a, ptr %p)
  ret i32 %r
}
; The table lives across a call: in a register that the caller wants back.
define i32 @kept(i32 %a, ptr %p, i64 %i) noinline {
  %c = call i32 (ptr, ...) @printf(ptr @.f, i32 %a)
  %b = add i32 %a, %c
  %q = getelementptr ptr, ptr %p, i64 %i
  %f = load ptr, ptr %q
  %r = tail call i32 %f(i32 %b, ptr null)
  ret i32 %r
}
; The table is in the frame.
define i32 @local(i32 %a, i64 %i) noinline {
  %l = alloca [2 x ptr]
  store ptr @two, ptr %l
  %l1 = getelementptr ptr, ptr %l, i64 1
  store ptr @one, ptr %l1
  %q = getelementptr ptr, ptr %l, i64 %i
  %f = load ptr, ptr %q
  %r = tail call i32 %f(i32 %a, ptr null)
  ret i32 %r
}
define i32 @main() {
  %a = call i32 @plain(i32 5, ptr @t, i64 0)
  %a1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %a)
  %b = call i32 @plain(i32 5, ptr @t, i64 1)
  %b1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %b)
  %c = call i32 @kept(i32 7, ptr @t, i64 1)
  %c1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %c)
  %d = call i32 @local(i32 9, i64 0)
  %d1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %d)
  %e = call i32 @changed(i32 11, ptr @t, i64 0)
  %e1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %e)
  %f = call i32 @changed(i32 11, ptr @t, i64 0)
  %f1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %f)
  ret i32 0
}
