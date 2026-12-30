; Inline assembly with MMX registers, and with addresses made of 32-bit registers: both refused, both in FFmpeg.
target triple = "x86_64-unknown-linux-gnu"
@.s = constant [16 x i8] c"%lld %lld %lld\0A\00"
@a = global [8 x i8] c"\01\02\03\04\05\06\07\08"
@b = global [8 x i8] c"\0A\14\1E\28\32\3C\46\50"
@c = global [8 x i8] zeroinitializer
declare i32 @printf(ptr, ...)
define i32 @main() {
  call void asm sideeffect "movq $1, %mm0\0A\09movq $2, %mm1\0A\09paddb %mm1, %mm0\0A\09psllw $$1, %mm0\0A\09pshufw $$0x1b, %mm0, %mm0\0A\09movq %mm0, $0\0A\09emms", "=*m,*m,*m,~{mm0},~{mm1},~{memory},~{dirflag},~{fpsr},~{flags}"(ptr elementtype([8 x i8]) @c, ptr elementtype([8 x i8]) @a, ptr elementtype([8 x i8]) @b)
  %x = load i64, ptr @c
  %y = call i32 asm "lea 3(${1:k}, ${2:k}, 2), $0", "=r,r,r,~{dirflag},~{fpsr},~{flags}"(i64 -4294967290, i64 5)
  %z = zext i32 %y to i64
  %w = call i64 asm "movq $1, %mm3\0A\09pmovmskb %mm3, ${0:k}\0A\09emms", "=r,r,~{mm3},~{dirflag},~{fpsr},~{flags}"(i64 -9187201950435737472)
  call i32 (ptr, ...) @printf(ptr @.s, i64 %x, i64 %z, i64 %w)
  ret i32 0
}
