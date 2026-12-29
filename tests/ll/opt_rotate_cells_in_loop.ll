; Three cells rotate in a loop. Replacing the first load by a phi must not hide the store of its value, which is reached around the
; loop: found in Whetstone. Returns 0.
@e = global [4 x double] zeroinitializer
define i32 @f(i64 %n) noinline {
  store double 1.0, ptr getelementptr (i8, ptr @e, i64 8)
  store double 2.0, ptr getelementptr (i8, ptr @e, i64 16)
  store double 3.0, ptr getelementptr (i8, ptr @e, i64 24)
  br label %head
head:
  %i = phi i64 [ 0, %0 ], [ %i1, %body ]
  %c = icmp ult i64 %i, %n
  br i1 %c, label %body, label %end
body:
  %a = load double, ptr getelementptr (i8, ptr @e, i64 16)
  store double %a, ptr getelementptr (i8, ptr @e, i64 8)
  %b = load double, ptr getelementptr (i8, ptr @e, i64 24)
  store double %b, ptr getelementptr (i8, ptr @e, i64 16)
  store double %a, ptr getelementptr (i8, ptr @e, i64 24)
  %i1 = add i64 %i, 1
  br label %head
end:
  %x = load double, ptr getelementptr (i8, ptr @e, i64 8)
  %y = load double, ptr getelementptr (i8, ptr @e, i64 16)
  %z = load double, ptr getelementptr (i8, ptr @e, i64 24)
  %x10 = fmul double %x, 100.0
  %y10 = fmul double %y, 10.0
  %s = fadd double %x10, %y10
  %t = fadd double %s, %z
  %r = fptosi double %t to i32
  ret i32 %r
}
define i32 @main() {
  %a = call i32 @f(i64 0)
  %b = call i32 @f(i64 1)
  %c = call i32 @f(i64 2)
  %d = call i32 @f(i64 3)
  %a1 = xor i32 %a, 123
  %b1 = xor i32 %b, 232
  %c1 = xor i32 %c, 323
  %d1 = xor i32 %d, 232
  %o1 = or i32 %a1, %b1
  %o2 = or i32 %c1, %d1
  %o = or i32 %o1, %o2
  %z = icmp ne i32 %o, 0
  %r = zext i1 %z to i32
  ret i32 %r
}
