; The normal target of an invoke can be a loop header: its result is known there and after, as only back edges join. Returns 12.
declare i32 @__gxx_personality_v0(...)
define i32 @id(i32 %x) noinline {
  ret i32 %x
}
define i32 @main() personality ptr @__gxx_personality_v0 {
entry:
  %v = invoke i32 @id(i32 4) to label %loop unwind label %lp
loop:
  %i = phi i32 [ 0, %entry ], [ %n, %loop ]
  %s = phi i32 [ 0, %entry ], [ %t, %loop ]
  %t = add i32 %s, %v
  %n = add i32 %i, 1
  %c = icmp eq i32 %n, 3
  br i1 %c, label %out, label %loop
out:
  ret i32 %t
lp:
  %e = landingpad { ptr, i32 } cleanup
  ret i32 1
}
