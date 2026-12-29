; A function compiled by clang returns i1 in %al with anything in the upper bits: they must be masked after the call.
; Without the mask: fffffffffffffffa and 6.
module asm ".globl given"
module asm "given: movl $6, %eax"
module asm "ret"
declare i1 @given()
@fmt = constant [6 x i8] c"%llx\0A\00"
declare i32 @printf(ptr, ...)
define i32 @main() {
 %c1 = call i1 @given()
 %c = sext i1 %c1 to i64
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %c)
 %z = zext i1 %c1 to i64
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %z)
 ret i32 0
}
