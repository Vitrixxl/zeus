.intel_syntax noprefix
.text
.globl call_at
call_at:
 push rbp
 mov rbp, rsp
 push rbx
 push r12
 push r13
 push r14
 push r15
 push rdx
 mov r11, rdi
 mov r10, rsi
 mov rbx, [rdx]
 mov r12, [rdx+8]
 mov r13, [rdx+16]
 mov r14, [rdx+24]
 mov r15, [rdx+32]
 and rsp, -16
 sub rsp, r10
 push 8
 push 7
 mov edi, 1
 mov esi, 2
 mov edx, 3
 mov ecx, 4
 mov r8d, 5
 mov r9d, 6
 xor eax, eax
 call r11
 mov rdx, [rbp-48]
 mov [rdx], rbx
 mov [rdx+8], r12
 mov [rdx+16], r13
 mov [rdx+24], r14
 mov [rdx+32], r15
 lea rsp, [rbp-40]
 pop r15
 pop r14
 pop r13
 pop r12
 pop rbx
 pop rbp
 ret
.section .note.GNU-stack,"",@progbits
