; `.symver` on a function that is not defined here asks for that version of it elsewhere, whatever name the code calls it by: the usual way to build a program that runs with an older libc. Was
; refused.
module asm ".symver old_memcpy,memcpy@GLIBC_2.2.5"
@fmt = private constant [4 x i8] c"%s\0A\00"
@from = private constant [6 x i8] c"hello\00"
declare ptr @old_memcpy(ptr, ptr, i64)
declare i32 @printf(ptr, ...)
define i32 @main() {
  %a = alloca [6 x i8]
  %r = call ptr @old_memcpy(ptr %a, ptr @from, i64 6)
  call i32 (ptr, ...) @printf(ptr @fmt, ptr %r)
  ret i32 0
}
