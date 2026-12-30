; A function made for its constant arguments wrote in the global whose copy it had been given by value.
; wanted: exit 0
%S = type { i64, i64, i64, i64, i64, i64 }
@g = global %S { i64 1, i64 2, i64 3, i64 4, i64 5, i64 6 }
@h = global %S { i64 10, i64 20, i64 30, i64 40, i64 50, i64 60 }
@o = global [64 x i64] zeroinitializer
define i64 @use(ptr byval(%S) align 8 %s, i64 %k) noinline {
entry:
  %f = getelementptr i8, ptr %s, i64 40
  %w = icmp eq i64 %k, 3
  br i1 %w, label %three, label %other
three:
  br label %loop
loop:
  %i = phi i64 [ 0, %three ], [ %i1, %loop ]
  %j = and i64 %i, 3
  %p = getelementptr i64, ptr %s, i64 %j
  %x = load i64, ptr %p
  %y = mul i64 %x, 7
  %q = getelementptr [64 x i64], ptr @o, i64 0, i64 %i
  store i64 %y, ptr %q
  %i1 = add i64 %i, 1
  %e = icmp eq i64 %i1, 64
  br i1 %e, label %done, label %loop
other:
  %a = load i64, ptr %f
  %b = udiv i64 %a, %k
  %c = urem i64 %a, 5
  %d = xor i64 %b, %c
  %e1 = mul i64 %d, 13
  %e2 = xor i64 %e1, %b
  %e3 = mul i64 %e2, 11
  %e4 = xor i64 %e3, %c
  %e5 = mul i64 %e4, 17
  %e6 = xor i64 %e5, %e3
  %e7 = mul i64 %e6, 19
  %e8 = xor i64 %e7, %e5
  store i64 %e8, ptr @o
  br label %done
done:
  store i64 0, ptr %f
  %r = load i64, ptr %s
  store i64 77, ptr %s
  %z = load i64, ptr %f
  %t = add i64 %r, %z
  ret i64 %t
}
define i32 @main() {
  %a = call i64 @use(ptr byval(%S) align 8 @g, i64 3)
  %b = call i64 @use(ptr byval(%S) align 8 @h, i64 9)
  %c = call i64 @use(ptr byval(%S) align 8 @g, i64 3)
  %s1 = add i64 %a, %b
  %s2 = add i64 %s1, %c
  %w1 = icmp ne i64 %s2, 12
  %g5 = load i64, ptr getelementptr (i8, ptr @g, i64 40)
  %w2 = icmp ne i64 %g5, 6
  %h0 = load i64, ptr @h
  %w3 = icmp ne i64 %h0, 10
  %x1 = or i1 %w1, %w2
  %x2 = or i1 %x1, %w3
  %r = zext i1 %x2 to i32
  ret i32 %r
}
