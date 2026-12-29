; `count(t) { if (!t) return 0; return 1 + count(t->left) + count(t->right); }`: the test is made before the call too, and half of the calls go.
; With a value that is a parameter, a test through memory, an invoke, a function that returns nothing, one that does something before its test.
%node = type { ptr, ptr, i32 }
@fmt = private constant [16 x i8] c"%d %d %d %d %d\0A\00"
@sum = global i32 0
@calls = global i32 0
declare i32 @printf(ptr, ...)
declare noalias ptr @calloc(i64, i64)
declare i32 @__gxx_personality_v0(...)

define ptr @make(i32 %d) {
  %z = icmp eq i32 %d, 0
  br i1 %z, label %n, label %y
n:
  ret ptr null
y:
  %p = call ptr @calloc(i64 1, i64 24)
  %e = add i32 %d, -1
  %l = call ptr @make(i32 %e)
  store ptr %l, ptr %p
  %h = lshr i32 %d, 1
  %r = call ptr @make(i32 %h)
  %q = getelementptr %node, ptr %p, i32 0, i32 1
  store ptr %r, ptr %q
  %w = getelementptr %node, ptr %p, i32 0, i32 2
  store i32 %d, ptr %w
  ret ptr %p
}
define i32 @count(ptr %p) {
  %z = icmp eq ptr %p, null
  br i1 %z, label %n, label %y
y:
  %l = load ptr, ptr %p
  %a = call i32 @count(ptr %l)
  %q = getelementptr %node, ptr %p, i32 0, i32 1
  %r = load ptr, ptr %q
  %b = call i32 @count(ptr %r)
  %s = add i32 %a, %b
  %t = add i32 %s, 1
  br label %n
n:
  %v = phi i32 [ 0, %0 ], [ %t, %y ]
  ret i32 %v
}
; The value is the other parameter, and depends on the call before.
define i32 @fold(ptr %p, i32 %acc) {
  %z = icmp ne ptr %p, null
  br i1 %z, label %y, label %n
n:
  ret i32 %acc
y:
  %l = load ptr, ptr %p
  %a = call i32 @fold(ptr %l, i32 %acc)
  %w = getelementptr %node, ptr %p, i32 0, i32 2
  %x = load i32, ptr %w
  %m = mul i32 %a, 31
  %b = add i32 %m, %x
  %q = getelementptr %node, ptr %p, i32 0, i32 1
  %r = load ptr, ptr %q
  %c = call i32 @fold(ptr %r, i32 %b)
  %d = xor i32 %c, 5
  ret i32 %d
}
define void @walk(ptr %pp) {
  %p = load ptr, ptr %pp
  %z = icmp eq ptr %p, null
  br i1 %z, label %n, label %y
n:
  ret void
y:
  call void @walk(ptr %p)
  %w = getelementptr %node, ptr %p, i32 0, i32 2
  %x = load i32, ptr %w
  %s = load i32, ptr @sum
  %m = mul i32 %s, 17
  %t = add i32 %m, %x
  store i32 %t, ptr @sum
  %q = getelementptr %node, ptr %p, i32 0, i32 1
  tail call void @walk(ptr %q)
  ret void
}
define i32 @thrower(ptr %p) personality ptr @__gxx_personality_v0 {
  %z = icmp eq ptr %p, null
  br i1 %z, label %n, label %y
n:
  ret i32 3
y:
  %l = load ptr, ptr %p
  %a = invoke i32 @thrower(ptr %l) to label %k unwind label %u
k:
  %q = getelementptr %node, ptr %p, i32 0, i32 1
  %r = load ptr, ptr %q
  %b = invoke i32 @thrower(ptr %r) to label %k2 unwind label %u
k2:
  %m = mul i32 %a, 7
  %s = add i32 %m, %b
  ret i32 %s
u:
  %w = phi i32 [ 1, %y ], [ 2, %k ]
  %x = landingpad { ptr, i32 } cleanup
  store i32 %w, ptr @sum
  resume { ptr, i32 } %x
}
; Counts its calls before the test: they must all happen.
define i32 @counted(ptr %p) {
  %c = load i32, ptr @calls
  %c1 = add i32 %c, 1
  store i32 %c1, ptr @calls
  %z = icmp eq ptr %p, null
  br i1 %z, label %n, label %y
n:
  ret i32 0
y:
  %l = load ptr, ptr %p
  %a = call i32 @counted(ptr %l)
  %q = getelementptr %node, ptr %p, i32 0, i32 1
  %r = load ptr, ptr %q
  %b = call i32 @counted(ptr %r)
  %s = add i32 %a, %b
  %t = add i32 %s, 1
  ret i32 %t
}
define i32 @main() {
  %t = call ptr @make(i32 12)
  %root = alloca ptr
  store ptr %t, ptr %root
  %a = call i32 @count(ptr %t)
  %b = call i32 @fold(ptr %t, i32 9)
  call void @walk(ptr %root)
  %c = load i32, ptr @sum
  %d = call i32 @thrower(ptr %t)
  %e = call i32 @counted(ptr %t)
  %f = load i32, ptr @calls
  %g = add i32 %e, %f
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d, i32 %g)
  ret i32 0
}
