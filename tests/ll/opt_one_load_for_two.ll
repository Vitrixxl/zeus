; opt (flow): `c ? *p : *q` is one load of a chosen address. Neighbours, far apart, the same place, with an index; volatile loads stay two.
; Prints 20 10 / 20 99 / 7 7 / 30 20 / 20 10 for c = 1 then 0.
target triple = "x86_64-pc-linux-gnu"
@t = global [4 x i64] [i64 10, i64 20, i64 30, i64 40], align 16
@u = global i64 99
@s = global i64 7
@fmt = constant [11 x i8] c"%lld %lld\0A\00"
declare i32 @printf(ptr, ...)
define i64 @near(ptr %p, i1 %c) noinline {
  br i1 %c, label %y, label %n
y:
  %a = getelementptr i8, ptr %p, i64 8
  %v = load i64, ptr %a, align 8
  br label %m
n:
  %w = load i64, ptr %p, align 16
  br label %m
m:
  %r = phi i64 [ %v, %y ], [ %w, %n ]
  ret i64 %r
}
define i64 @far(ptr %p, ptr %q, i1 %c) noinline {
  br i1 %c, label %y, label %n
y:
  %a = getelementptr i8, ptr %p, i64 8
  %v = load i64, ptr %a, align 8
  br label %m
n:
  %w = load i64, ptr %q, align 8
  br label %m
m:
  %r = phi i64 [ %v, %y ], [ %w, %n ]
  ret i64 %r
}
define i64 @same(ptr %p, i1 %c) noinline {
  br i1 %c, label %y, label %n
y:
  %v = load i64, ptr %p, align 8
  br label %m
n:
  %w = load i64, ptr %p, align 1
  br label %m
m:
  %r = phi i64 [ %v, %y ], [ %w, %n ]
  ret i64 %r
}
define i64 @index(ptr %p, i64 %i, i1 %c) noinline {
  br i1 %c, label %y, label %n
y:
  %i1 = add i64 %i, 1
  %a = getelementptr i64, ptr %p, i64 %i1
  %v = load i64, ptr %a, align 8
  br label %m
n:
  %b = getelementptr i64, ptr %p, i64 %i
  %w = load i64, ptr %b, align 8
  br label %m
m:
  %r = phi i64 [ %v, %y ], [ %w, %n ]
  ret i64 %r
}
define i64 @volatile(ptr %p, i1 %c) noinline {
  br i1 %c, label %y, label %n
y:
  %a = getelementptr i8, ptr %p, i64 8
  %v = load volatile i64, ptr %a, align 8
  br label %m
n:
  %w = load volatile i64, ptr %p, align 8
  br label %m
m:
  %r = phi i64 [ %v, %y ], [ %w, %n ]
  ret i64 %r
}
define void @show(i64 %a, i64 %b) noinline {
  %x = call i32 (ptr, ...) @printf(ptr @fmt, i64 %a, i64 %b)
  ret void
}
define i32 @main() {
  %a = call i64 @near(ptr @t, i1 true)
  %b = call i64 @near(ptr @t, i1 false)
  call void @show(i64 %a, i64 %b)
  %c = call i64 @far(ptr @t, ptr @u, i1 true)
  %d = call i64 @far(ptr @t, ptr @u, i1 false)
  call void @show(i64 %c, i64 %d)
  %e = call i64 @same(ptr @s, i1 true)
  %f = call i64 @same(ptr @s, i1 false)
  call void @show(i64 %e, i64 %f)
  %g = call i64 @index(ptr @t, i64 1, i1 true)
  %h = call i64 @index(ptr @t, i64 1, i1 false)
  call void @show(i64 %g, i64 %h)
  %i = call i64 @volatile(ptr @t, i1 true)
  %j = call i64 @volatile(ptr @t, i1 false)
  call void @show(i64 %i, i64 %j)
  ret i32 0
}
