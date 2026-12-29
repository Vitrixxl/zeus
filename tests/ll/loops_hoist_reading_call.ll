; loops (licm): a call that only reads memory, in a loop that writes nothing, runs once (LLVM's test-suite, Olden/treeadd: 30 times slower than
; clang). Not when the loop writes. In @tested a test that does not change must first leave the loop. Prints 6 6 / 51 / 3 0.
target triple = "x86_64-pc-linux-gnu"
%t = type { i64, ptr, ptr }
@c = global %t { i64 3, ptr null, ptr null }
@b = global %t { i64 2, ptr null, ptr null }
@a = global %t { i64 1, ptr @b, ptr @c }
@f1 = constant [11 x i8] c"%lld %lld\0A\00"
@f2 = constant [6 x i8] c"%lld\0A\00"
declare i32 @printf(ptr, ...)
define i64 @sum(ptr %p) noinline nounwind {
  %z = icmp eq ptr %p, null
  br i1 %z, label %end, label %go
go:
  %lp = getelementptr i8, ptr %p, i64 8
  %l = load ptr, ptr %lp
  %x = call i64 @sum(ptr %l)
  %rp = getelementptr i8, ptr %p, i64 16
  %r = load ptr, ptr %rp
  %y = call i64 @sum(ptr %r)
  %v = load i64, ptr %p
  %s = add i64 %x, %y
  %s2 = add i64 %s, %v
  br label %end
end:
  %q = phi i64 [ 0, %0 ], [ %s2, %go ]
  ret i64 %q
}
define i64 @again(ptr %p, i32 %n) noinline nounwind {
  br label %l
l:
  %i = phi i32 [ 0, %0 ], [ %i1, %l ]
  %r = call i64 @sum(ptr %p)
  %i1 = add i32 %i, 1
  %e = icmp slt i32 %i1, %n
  br i1 %e, label %l, label %x
x:
  ret i64 %r
}
define i64 @writes(ptr %p, i32 %n) noinline nounwind {
  br label %l
l:
  %i = phi i32 [ 0, %0 ], [ %i1, %l ]
  %t = phi i64 [ 0, %0 ], [ %t1, %l ]
  %r = call i64 @sum(ptr %p)
  %t1 = add i64 %t, %r
  %v = load i64, ptr %p
  %v1 = add i64 %v, 1
  store i64 %v1, ptr %p
  %i1 = add i32 %i, 1
  %e = icmp slt i32 %i1, %n
  br i1 %e, label %l, label %x
x:
  ret i64 %t1
}
define i64 @tested(ptr %p, i32 %n) noinline nounwind {
  br label %l
l:
  %i = phi i32 [ 0, %0 ], [ %i1, %j ]
  %z = icmp eq ptr %p, null
  br i1 %z, label %j, label %go
go:
  %s = call i64 @sum(ptr %p)
  br label %j
j:
  %r = phi i64 [ 0, %l ], [ %s, %go ]
  %i1 = add i32 %i, 1
  %e = icmp slt i32 %i1, %n
  br i1 %e, label %l, label %x
x:
  ret i64 %r
}
define i32 @main() {
  %a = call i64 @again(ptr @a, i32 100)
  %b = call i64 @again(ptr @a, i32 1)
  %1 = call i32 (ptr, ...) @printf(ptr @f1, i64 %a, i64 %b)
  %c = call i64 @writes(ptr @a, i32 5)
  %d = call i64 @writes(ptr @a, i32 1)
  %e = add i64 %c, %d
  %2 = call i32 (ptr, ...) @printf(ptr @f2, i64 %e)
  %g = call i64 @tested(ptr @c, i32 100)
  %h = call i64 @tested(ptr null, i32 100)
  %3 = call i32 (ptr, ...) @printf(ptr @f1, i64 %g, i64 %h)
  ret i32 0
}
