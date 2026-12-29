; The address of %m goes through a phi into another one that comes first in the code: the store to %m is not dead. Returns 0.
@g = global i32 7
define i32 @f(i32 %n, i32 %k) noinline {
  %m = alloca i32
  %l = alloca i32
  store i32 41, ptr %m
  store i32 5, ptr %l
  br label %outer
outer:
  %i = phi i32 [ 0, %0 ], [ %i1, %latch ]
  %q = phi ptr [ %l, %0 ], [ %p, %latch ]
  %c = icmp ult i32 %i, %n
  br i1 %c, label %inner, label %end
inner:
  %j = phi i32 [ 0, %outer ], [ %j1, %step ]
  %p = phi ptr [ @g, %outer ], [ %m, %step ]
  %d = icmp ult i32 %j, %k
  br i1 %d, label %step, label %latch
step:
  %j1 = add i32 %j, 1
  br label %inner
latch:
  %i1 = add i32 %i, 1
  br label %outer
end:
  %x = load i32, ptr %q
  ret i32 %x
}
define i32 @main() {
  %a = call i32 @f(i32 2, i32 2)
  %b = call i32 @f(i32 2, i32 0)
  %c = call i32 @f(i32 0, i32 0)
  %a1 = sub i32 %a, 41
  %b1 = sub i32 %b, 7
  %c1 = sub i32 %c, 5
  %o = or i32 %a1, %b1
  %r = or i32 %o, %c1
  ret i32 %r
}
