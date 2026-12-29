; The attribute group and the flags that follow the last declaration are not its own: abs would be taken for noreturn. Returns 5.
define i32 @main() {
  %r = call i32 @abs(i32 -5)
  ret i32 %r
}
declare i32 @abs(i32)
attributes #0 = { noreturn memory(none) }
!llvm.module.flags = !{!0}
!0 = !{i32 8, !"PIC Level", i32 2}
