; A constant vector of addresses, stored, passed, chosen, and in the initializer of a loop's counter: refused ("vector constant of AggConst").
@a = global i32 1
@b = global [4 x i32] [i32 10, i32 20, i32 30, i32 40]
@out = global [4 x ptr] zeroinitializer, align 16
@fmt = private constant [13 x i8] c"%d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define void @store() noinline {
  store <2 x ptr> <ptr @a, ptr getelementptr (i8, ptr @b, i64 4)>, ptr @out, align 16
  store <2 x ptr> <ptr getelementptr (i8, ptr @b, i64 12), ptr null>, ptr getelementptr (i8, ptr @out, i64 16), align 16
  ret void
}
define <2 x ptr> @choose(i1 %c) noinline {
  %r = select i1 %c, <2 x ptr> <ptr @a, ptr @b>, <2 x ptr> <ptr @b, ptr undef>
  ret <2 x ptr> %r
}
define i64 @walk(i64 %n) noinline {
entry:
  br label %l
l:
  %p = phi <2 x ptr> [ <ptr @b, ptr getelementptr (i8, ptr @b, i64 4)>, %entry ], [ %q, %l ]
  %i = phi i64 [ 0, %entry ], [ %j, %l ]
  %s = phi i64 [ 0, %entry ], [ %t, %l ]
  %x = extractelement <2 x ptr> %p, i32 0
  %y = extractelement <2 x ptr> %p, i32 1
  %u = load i32, ptr %x
  %v = load i32, ptr %y
  %w = add i32 %u, %v
  %z = sext i32 %w to i64
  %t = add i64 %s, %z
  %q = getelementptr i8, <2 x ptr> %p, <2 x i64> <i64 8, i64 8>
  %j = add i64 %i, 1
  %c = icmp ult i64 %j, %n
  br i1 %c, label %l, label %o
o:
  ret i64 %t
}
define <2 x ptr> @both() noinline {
  ret <2 x ptr> <ptr @a, ptr @b>
}
define <2 x i64> @numbers() noinline {
  %n = ptrtoint <2 x ptr> <ptr @b, ptr @b> to <2 x i64>
  ret <2 x i64> %n
}
define <2 x ptr> @frozen() noinline {
  %f = freeze <2 x ptr> <ptr @a, ptr undef>
  ret <2 x ptr> %f
}
define i32 @main() {
  %n = call <2 x i64> @numbers()
  %n0 = extractelement <2 x i64> %n, i32 0
  %n1 = extractelement <2 x i64> %n, i32 1
  %nd = sub i64 %n1, %n0
  %nt = trunc i64 %nd to i32
  %e = call <2 x ptr> @both()
  %e1 = extractelement <2 x ptr> %e, i32 1
  %f = call <2 x ptr> @frozen()
  %f0 = extractelement <2 x ptr> %f, i32 0
  %ev = load i32, ptr %e1
  %fv = load i32, ptr %f0
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %nt, i32 %ev, i32 %fv, i32 0)
  call void @store()
  %p = load ptr, ptr @out
  %q = load ptr, ptr getelementptr (i8, ptr @out, i64 8)
  %r = load ptr, ptr getelementptr (i8, ptr @out, i64 16)
  %x = load i32, ptr %p
  %y = load i32, ptr %q
  %z = load i32, ptr %r
  %s = call i64 @walk(i64 2)
  %t = trunc i64 %s to i32
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %x, i32 %y, i32 %z, i32 %t)
  %v = call <2 x ptr> @choose(i1 true)
  %v0 = extractelement <2 x ptr> %v, i32 1
  %w = call <2 x ptr> @choose(i1 false)
  %w0 = extractelement <2 x ptr> %w, i32 0
  %a0 = load i32, ptr %v0
  %b0 = load i32, ptr %w0
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a0, i32 %b0, i32 0, i32 0)
  ret i32 0
}
