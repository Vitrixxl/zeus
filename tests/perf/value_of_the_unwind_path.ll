; The exception is alive across the clean-up of the second field, together with %p. %p deserves a saved register, the exception does not: a second push and
; pop on every call for a path that is never taken (every `drop` of Rust, every destructor of C++). A cold value goes in memory there, or in the register
; that %p leaves (x64, `color::place`): one push, as clang. Without it, the budget of `pointer_across_one_call.ll` gave a second register.
declare void @drop(ptr)
declare i32 @rust_eh_personality(...)
define void @pair(ptr %p) personality ptr @rust_eh_personality {
  invoke void @drop(ptr %p) to label %ok unwind label %pad
ok:
  %q = getelementptr i8, ptr %p, i64 8
  tail call void @drop(ptr %q)
  ret void
pad:
  %e = landingpad { ptr, i32 } cleanup
  %q2 = getelementptr i8, ptr %p, i64 8
  call void @drop(ptr %q2)
  resume { ptr, i32 } %e
}
