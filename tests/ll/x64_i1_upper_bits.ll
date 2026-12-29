; An i1 without zeroext, received as a result, in a register or on the stack, only has its bit 0: LLVM leaves anything above it.
; `given` returns 6, `pass` calls `reg` with 6 and `stack` with 6 as their last argument.
; expected: 0 0 | 0 0
@fmt = private constant [13 x i8] c"%lx %lx | %s\00"
@two = private constant [7 x i8] c"%d %d\0A\00"
declare i32 @printf(ptr, ...)
module asm ".text"
module asm ".globl given"
module asm "given: movl $6, %eax"
module asm "ret"
module asm ".globl to_reg"
module asm "to_reg: movl $6, %edi"
module asm "jmp reg"
module asm ".globl to_stack"
module asm "to_stack: pushq $6"
module asm "call stack"
module asm "popq %rcx"
module asm "ret"
declare i1 @given()
declare i32 @to_reg()
declare i32 @to_stack()
@llvm.used = appending global [2 x ptr] [ptr @reg, ptr @stack], section "llvm.metadata"
define i32 @reg(i1 %x) noinline {
  %z = zext i1 %x to i32
  ret i32 %z
}
define i32 @stack(i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f, i1 %x) noinline {
  %z = zext i1 %x to i32
  ret i32 %z
}
define i32 @main() {
  %c = call i1 @given()
  %s = sext i1 %c to i64
  %z = zext i1 %c to i64
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %s, i64 %z, ptr @none)
  %r = call i32 @to_reg()
  %t = call i32 @to_stack()
  call i32 (ptr, ...) @printf(ptr @two, i32 %r, i32 %t)
  ret i32 0
}
@none = private constant [1 x i8] zeroinitializer
