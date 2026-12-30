; `register unsigned long sp asm("rsp")`, as garbage collectors and coroutines write it: was refused.
; wanted: 1
@fmt = private constant [4 x i8] c"%d\0A\00"
declare i64 @llvm.read_register.i64(metadata)
declare i32 @printf(ptr, ...)
define i1 @near() noinline {
  %a = alloca i64
  %s = call i64 @llvm.read_register.i64(metadata !0)
  %p = ptrtoint ptr %a to i64
  store volatile i64 1, ptr %a
  %d = sub i64 %p, %s
  %c = add i64 %d, 256
  %n = icmp ult i64 %c, 1024
  ret i1 %n
}
define i32 @main() {
  %n = call i1 @near()
  %z = zext i1 %n to i32
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %z)
  ret i32 0
}
!0 = !{!"rsp"}
