; opt (combine): a branch on a constant cuts off a cycle with two heads. It was still visited, with values of blocks already removed: panic in
; Dom::dominates (csmith 1559935210). Prints nothing, returns 7.
target triple = "x86_64-pc-linux-gnu"
define i32 @f(i1 %c) noinline {
  %a = alloca i32, align 4
  %t = icmp ne i32 1, 0
  br i1 %t, label %r, label %s
r:
  ret i32 7
s:
  %z = trunc i64 0 to i32
  store i32 %z, ptr %a, align 4
  br i1 %c, label %k, label %h
k:
  store i32 0, ptr %a, align 4
  br label %e
h:
  br i1 %c, label %two, label %one
one:
  br i1 %c, label %two, label %e
two:
  br label %one
e:
  %v = load i32, ptr %a, align 4
  ret i32 %v
}
define i32 @main() {
  %x = call i32 @f(i1 true)
  ret i32 %x
}
