; In assembly, LLVM takes `//` as a comment up to the end of the line (Crystal's Fiber::swapcontext), `;` and quotes included, and
; `/*/` does not end the comment it starts.
; expected: 42
@fmt = private constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
module asm ".text // of the module"
module asm "two: movl $2, %eax // movl $3, %eax ; movl $4, %eax"
module asm "ret"
declare i32 @two()
define i32 @main() {
  %a = call i32 @two()
  %b = call i32 asm sideeffect "movl $1, $0 // the first; movl $$1, $0 \22\0Aaddl $$8, $0//no space\0A// alone\0A/*/ addl $$1, $0 */ addl $$32, $0", "=&r,r,~{flags}"(i32 %a)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %b)
  ret i32 0
}
