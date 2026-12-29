; An 8-bit counter from -26 to 22 goes around zero: 49 turns. nest counted 22 - 230 of them in 64 bits, and the loop never ended.
; Also a bound that is one short of the first test, and one that the counter has already passed: 256 and 253 turns.
@g = global ptr null
@n = global i32 5
@c = global i8 0
@a = global [300 x i32] zeroinitializer, align 16
@fmt = private constant [10 x i8] c"%d %d %d\0A\00"
declare i32 @printf(ptr, ...)

define void @constant() noinline {
entry:
  br label %l
l:
  %i = phi i8 [ -26, %entry ], [ %j, %l ]
  %k = phi i32 [ 0, %entry ], [ %k1, %l ]
  store ptr @c, ptr @g, align 8
  store i32 0, ptr @n, align 4
  %j = add i8 %i, 1
  %k1 = add i32 %k, 3
  store i8 %j, ptr @c, align 1
  %z = icmp ne i8 %i, 22
  br i1 %z, label %l, label %o
o:
  store i32 %k1, ptr @n, align 4
  ret void
}

define i32 @from(ptr %p, i8 %start, i8 %end) noinline {
entry:
  br label %l
l:
  %i = phi i8 [ %start, %entry ], [ %j, %l ]
  %x = zext i8 %i to i64
  %q = getelementptr i32, ptr %p, i64 %x
  %v = load i32, ptr %q, align 4
  %w = add i32 %v, 1
  store i32 %w, ptr %q, align 4
  %j = add i8 %i, 1
  %z = icmp ne i8 %j, %end
  br i1 %z, label %l, label %o
o:
  ret i32 0
}

define i32 @zero(ptr %p, i8 %end) noinline {
entry:
  br label %l
l:
  %i = phi i8 [ 0, %entry ], [ %j, %l ]
  %x = zext i8 %i to i64
  %q = getelementptr i32, ptr %p, i64 %x
  %v = load i32, ptr %q, align 4
  %w = add i32 %v, 1
  store i32 %w, ptr %q, align 4
  %j = add i8 %i, 1
  %z = icmp ne i8 %j, %end
  br i1 %z, label %l, label %o
o:
  ret i32 0
}

define i32 @five(ptr %p, i8 %end) noinline {
entry:
  br label %l
l:
  %i = phi i8 [ 5, %entry ], [ %j, %l ]
  %x = zext i8 %i to i64
  %q = getelementptr i32, ptr %p, i64 %x
  %v = load i32, ptr %q, align 4
  %w = add i32 %v, 1
  store i32 %w, ptr %q, align 4
  %j = add i8 %i, 1
  %z = icmp ne i8 %j, %end
  br i1 %z, label %l, label %o
o:
  ret i32 0
}

define i32 @sum(ptr %p, i64 %n) noinline {
entry:
  br label %l
l:
  %i = phi i64 [ 0, %entry ], [ %j, %l ]
  %s = phi i32 [ 0, %entry ], [ %t, %l ]
  %q = getelementptr i32, ptr %p, i64 %i
  %v = load i32, ptr %q, align 4
  %t = add i32 %s, %v
  %j = add i64 %i, 1
  %z = icmp ult i64 %j, %n
  br i1 %z, label %l, label %o
o:
  ret i32 %t
}

define i32 @main() {
  call void @constant()
  %a = load i8, ptr @c
  %b = load i32, ptr @n
  %d = sext i8 %a to i32
  %r0 = call i32 (ptr, ...) @printf(ptr @fmt, i32 %d, i32 %b, i32 0)
  call i32 @zero(ptr @a, i8 0)
  %s1 = call i32 @sum(ptr @a, i64 300)
  call i32 @five(ptr @a, i8 2)
  %s2 = call i32 @sum(ptr @a, i64 300)
  call i32 @from(ptr @a, i8 -56, i8 55)
  %s3 = call i32 @sum(ptr @a, i64 300)
  %r1 = call i32 (ptr, ...) @printf(ptr @fmt, i32 %s1, i32 %s2, i32 %s3)
  call i32 @zero(ptr @a, i8 77)
  %s4 = call i32 @sum(ptr @a, i64 300)
  call i32 @five(ptr @a, i8 5)
  %s5 = call i32 @sum(ptr @a, i64 300)
  call i32 @from(ptr @a, i8 9, i8 9)
  %s6 = call i32 @sum(ptr @a, i64 300)
  %r2 = call i32 (ptr, ...) @printf(ptr @fmt, i32 %s4, i32 %s5, i32 %s6)
  ret i32 0
}
