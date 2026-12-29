; ir (is_removable): assembly without `sideeffect` may still write memory unless the call says memory(none) or memory(read). It was deleted as
; soon as its result was unused (Crystal's Fiber::swapcontext). Prints 1 5.
target triple = "x86_64-pc-linux-gnu"
@a = global i32 0
@b = global i32 5
@fmt = constant [7 x i8] c"%d %d\0A\00"
declare i32 @printf(ptr, ...)
define void @stays(ptr %p) noinline {
  call void asm "movl $$1, ($0)", "r"(ptr %p) nounwind
  ret void
}
define void @goes(ptr %p) noinline {
  %x = call i32 asm "movl $$1, $0", "=r"() memory(none) nounwind willreturn
  ret void
}
define i32 @main() {
  call void @stays(ptr @a)
  call void @goes(ptr @b)
  %a = load i32, ptr @a
  %b = load i32, ptr @b
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b)
  ret i32 0
}
