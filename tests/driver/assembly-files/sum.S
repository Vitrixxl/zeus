#define ADD(a, b) lea (a, b), %rax
#ifdef __ASSEMBLER__
.text
.globl sum
.type sum, @function
sum:
  ADD(%rdi, %rsi)
  call back@PLT
  ret
#endif
.section .note.GNU-stack,"",%progbits
