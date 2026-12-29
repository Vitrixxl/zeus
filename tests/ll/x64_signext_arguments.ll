; What `signext` promises to code from another compiler: 32 bits. A constant argument of a tail call was zero-extended (255), and an
; i1 was never extended.
; expected: -1 -1 -1 -1
@fmt = private constant [13 x i8] c"%d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
module asm ".text"
module asm "same: movl %edi, %eax"
module asm "ret"
module asm "asked: subq $8, %rsp"
module asm "call bit"
module asm "addq $8, %rsp"
module asm "ret"
declare i32 @same(i8 signext)
declare i32 @asked(i32)
define i32 @tail() noinline {
  %r = tail call i32 @same(i8 signext -1)
  ret i32 %r
}
define i32 @one(i32 %x) noinline {
  %c = icmp eq i32 %x, 7
  %r = call i32 @same(i1 signext %c)
  %s = add i32 %r, 0
  ret i32 %s
}
define i32 @one_tail(i32 %x) noinline {
  %c = icmp eq i32 %x, 7
  %r = tail call i32 @same(i1 signext %c)
  ret i32 %r
}
define signext i1 @bit(i32 %x) noinline {
  %c = icmp eq i32 %x, 7
  ret i1 %c
}
@llvm.used = appending global [1 x ptr] [ptr @bit], section "llvm.metadata"
define i32 @main() {
  %a = call i32 @tail()
  %b = call i32 @one(i32 7)
  %c = call i32 @one_tail(i32 7)
  %d = call i32 @asked(i32 7)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d)
  ret i32 0
}
