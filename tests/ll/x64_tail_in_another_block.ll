; The call and the return are in two blocks: a jump to the callee, when the callee returns what we return (opt, `leaves::returns`). `deep` goes 40000 calls
; down; `other` returns something else than its call, `after` does something after it, `local` gives away an address in its own frame.
@fmt = private constant [13 x i8] c"%d %d %d %d\0A\00"
@seen = global i32 0
declare i32 @printf(ptr, ...)
define i32 @deep(i32 %n, i32 %s) noinline {
  %c = icmp eq i32 %n, 0
  br i1 %c, label %out, label %more
more:
  %m = add i32 %n, -1
  %t = add i32 %s, %n
  %r = tail call i32 @deep2(i32 %m, i32 %t)
  br label %out
out:
  %v = phi i32 [ %s, %0 ], [ %r, %more ]
  ret i32 %v
}
define i32 @deep2(i32 %n, i32 %s) noinline {
  %x = xor i32 %s, 5
  %r = tail call i32 @deep(i32 %n, i32 %x)
  ret i32 %r
}
define void @void(i32 %n) noinline {
  switch i32 %n, label %out [ i32 0, label %a
    i32 1, label %b ]
a:
  tail call void @set(i32 3)
  br label %out
b:
  tail call void @set(i32 4)
  br label %out
out:
  ret void
}
define void @set(i32 %x) noinline {
  %o = load i32, ptr @seen
  %m = mul i32 %o, 10
  %n = add i32 %m, %x
  store i32 %n, ptr @seen
  ret void
}
define i32 @other(i32 %n) noinline {
  %c = icmp slt i32 %n, 9
  br i1 %c, label %a, label %out
a:
  %r = tail call i32 @deep2(i32 %n, i32 1)
  br label %out
out:
  %v = phi i32 [ 7, %a ], [ 8, %0 ]
  ret i32 %v
}
define i32 @after(i32 %n) noinline {
  %c = icmp slt i32 %n, 9
  br i1 %c, label %a, label %out
a:
  %r = tail call i32 @deep2(i32 %n, i32 1)
  br label %out
out:
  %v = phi i32 [ %r, %a ], [ 8, %0 ]
  %w = add i32 %v, 1
  ret i32 %w
}
define i32 @read(ptr %p) noinline {
  %v = load i32, ptr %p
  ret i32 %v
}
define i32 @local(i32 %n) noinline {
  %p = alloca i32
  store i32 %n, ptr %p
  %c = icmp slt i32 %n, 9
  br i1 %c, label %a, label %out
a:
  %r = call i32 @read(ptr %p)
  br label %out
out:
  %v = phi i32 [ %r, %a ], [ 8, %0 ]
  ret i32 %v
}
define i32 @main() {
  %a = call i32 @deep(i32 20000, i32 1)
  call void @void(i32 0)
  call void @void(i32 1)
  call void @void(i32 2)
  %s = load i32, ptr @seen
  %b = call i32 @other(i32 3)
  %c = call i32 @after(i32 3)
  %d = call i32 @local(i32 6)
  %e = mul i32 %d, 100
  %f = add i32 %e, %b
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %s, i32 %f, i32 %c)
  ret i32 0
}
