; The aggregate an invoke returns goes to a phi of its normal destination: it can only be taken apart on that edge. Returns 42.
declare i32 @__gxx_personality_v0(...)

define internal { i64, i32 } @pair(i64 %x) noinline {
  %a = insertvalue { i64, i32 } poison, i64 %x, 0
  %b = insertvalue { i64, i32 } %a, i32 2, 1
  ret { i64, i32 } %b
}

define i32 @main(i32 %n, ptr %v) personality ptr @__gxx_personality_v0 {
entry:
  %c = icmp sgt i32 %n, 0
  br i1 %c, label %go, label %join
go:
  %r = invoke { i64, i32 } @pair(i64 40) to label %join unwind label %bad
bad:
  %l = landingpad { ptr, i32 } cleanup
  resume { ptr, i32 } %l
join:
  %p = phi { i64, i32 } [ %r, %go ], [ zeroinitializer, %entry ]
  %x = extractvalue { i64, i32 } %p, 0
  %y = extractvalue { i64, i32 } %p, 1
  %z = trunc i64 %x to i32
  %s = add i32 %z, %y
  ret i32 %s
}
