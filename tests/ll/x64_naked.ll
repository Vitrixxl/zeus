; A naked function is its assembly and nothing else: no prologue, no epilogue, no register saved although it overwrites rbx.
; `swap` is Crystal's Fiber::swapcontext: it leaves with another stack than the one it came with.
; expected: 1 2 3 4 / 7 / 9
@fmt = private constant [17 x i8] c"%d %d %d %d / %d\00"
@end = private constant [7 x i8] c" / %d\0A\00"
declare i32 @printf(ptr, ...)
@main_top = global ptr null
@fiber_top = global ptr null
@stack = global [65536 x i8] zeroinitializer, align 16
@seen = global i32 0
define void @swap(ptr %from, ptr %to) naked noinline {
  call void asm sideeffect "\0Apushq %rdi // because of the first resume\0Apushq %rbx\0Apushq %rbp\0Apushq %r12\0Apushq %r13\0Apushq %r14\0Apushq %r15\0Amovq %rsp, 0(%rdi)\0Amovq 0(%rsi), %rsp\0Apopq %r15\0Apopq %r14\0Apopq %r13\0Apopq %r12\0Apopq %rbp\0Apopq %rbx\0Apopq %rdi", ""()
  ret void
}
define void @fiber() noinline {
  %a = load i32, ptr @seen
  %b = add i32 %a, 1
  store i32 %b, ptr @seen
  call void @swap(ptr @fiber_top, ptr @main_top)
  store i32 3, ptr @seen
  call void @swap(ptr @fiber_top, ptr @main_top)
  unreachable
}
define i32 @seven() naked noinline "frame-pointer"="all" {
  call void asm sideeffect "movl $$7, %eax\0Aret", "~{eax}"()
  unreachable
}
define void @breaks_rbx() naked noinline uwtable {
  call void asm sideeffect "xchgq %rbx, %rax\0Amovq %rax, %rbx", "~{rax},~{rbx}"()
  ret void
}
define i32 @main() {
  %top = getelementptr i8, ptr @stack, i64 65464
  %ret = getelementptr i8, ptr %top, i64 56
  store ptr @fiber, ptr %ret
  store ptr %top, ptr @fiber_top
  %v = load i32, ptr @seen
  %v0 = add i32 %v, 1
  call void @swap(ptr @main_top, ptr @fiber_top)
  %w = load i32, ptr @seen
  %w1 = add i32 %w, 1
  call void @swap(ptr @main_top, ptr @fiber_top)
  %x = load i32, ptr @seen
  %y = add i32 %x, 1
  %s = call i32 @seven()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %v0, i32 %w1, i32 %x, i32 %y, i32 %s)
  call void @breaks_rbx()
  call i32 (ptr, ...) @printf(ptr @end, i32 9)
  ret i32 0
}
