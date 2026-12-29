; One value crosses the only call (a handler of an interpreter: rs-wasmi 0.84, 6 % of its cycles; ss-evalloop). clang: `push rbx`, `pop rbx`. Zeus stored it
; before the call and loaded it after: the budget of saved registers (x64, `live::budget`) forgot the store, and asked for a gain of a quarter.
declare i64 @work(i64)
define tailcc void @handler(ptr %pc, i64 %x) {
  %r = call i64 @work(i64 %x)
  %next = getelementptr i8, ptr %pc, i64 8
  %f = load ptr, ptr %next
  musttail call tailcc void %f(ptr %next, i64 %r)
  ret void
}
