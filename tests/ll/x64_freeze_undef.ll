; `freeze` of an undefined value is one value for all its users: each used to read a register of its own. And an i1 with an undefined
; input is still 0 or 1, not what its register held.
; expected: 0 0
@fmt = private constant [7 x i8] c"%d %d\0A\00"
@zero = global i32 0
declare i32 @printf(ptr, ...)
define i32 @twice() noinline {
  call void asm sideeffect "movl $$77, %eax; movl $$78, %ecx; movl $$79, %edx; movl $$80, %esi", "~{eax},~{ecx},~{edx},~{esi}"()
  %f = freeze i32 undef
  %g = add i32 %f, 1
  %h = sub i32 %g, %f
  %i = sub i32 %h, 1
  ret i32 %i
}
define i32 @bit(i32 %x) noinline {
  %c = icmp eq i32 %x, 0
  call void asm sideeffect "movl $$78, %eax; movl $$78, %ecx; movl $$78, %edx; movl $$78, %esi; movl $$78, %edi", "~{eax},~{ecx},~{edx},~{esi},~{edi}"()
  br i1 %c, label %join, label %other
other:
  %d = icmp sgt i32 %x, 5
  br label %join
join:
  %p = phi i1 [ undef, %0 ], [ %d, %other ]
  %f = freeze i1 %p
  %z = zext i1 %f to i32
  %t = lshr i32 %z, 1
  ret i32 %t
}
define i32 @main() {
  %a = call i32 @twice()
  %x = load i32, ptr @zero
  %b = call i32 @bit(i32 %x)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b)
  ret i32 0
}
