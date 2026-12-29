; Without memory(none) on the call, assembly may write memory: it stays, `sideeffect` or not. Only the second one can go.
target triple = "x86_64-pc-linux-gnu"
define void @stays() {
  call void asm "movl $$1, 8(%rdi)", ""()
  ret void
}
define void @goes() {
  %x = call i32 asm "movl $$1, $0", "=r"() memory(none) nounwind willreturn
  ret void
}
