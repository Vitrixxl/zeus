; Addresses built on null are numbers until they are used: LSR wrote `trunc i64 to ptr` when it read such a counter as an address.
@row = global [64 x [8 x i8]] zeroinitializer, align 8
@fmt = private constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
define void @fill(i64 %from, i64 %rows) noinline {
entry:
  br label %outer
outer:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %r = getelementptr [8 x i8], ptr null, i64 %i
  br label %inner
inner:
  %j = phi i64 [ 0, %outer ], [ %j1, %inner ]
  %q = getelementptr [2 x i8], ptr %r, i64 %j
  %q2 = getelementptr i8, ptr %q, i64 %from
  store i16 1, ptr %q2, align 2
  %j1 = add i64 %j, 1
  %z = icmp eq i64 %j, 3
  br i1 %z, label %next, label %inner
next:
  %i1 = add i64 %i, 1
  %e = icmp eq i64 %i1, %rows
  br i1 %e, label %out, label %outer
out:
  ret void
}
; Never called: as the random program had it, reduced.
define void @reduced() {
entry:
  br label %outer
outer:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %r = getelementptr [126 x i8], ptr null, i64 %i
  br label %inner
next:
  %i1 = add i64 %i, 1
  br label %outer
inner:
  %j = phi i64 [ 0, %outer ], [ %j1, %inner ]
  %q = getelementptr [2 x i8], ptr %r, i64 %j
  store i16 1, ptr %q, align 2
  %j1 = add i64 %j, 1
  %z = icmp eq i64 %j, 63
  br i1 %z, label %next, label %inner
}
define i32 @main() {
  %p = ptrtoint ptr @row to i64
  call void @fill(i64 %p, i64 40)
  br label %l
l:
  %i = phi i64 [ 0, %0 ], [ %n, %l ]
  %s = phi i32 [ 0, %0 ], [ %t, %l ]
  %q = getelementptr i8, ptr @row, i64 %i
  %v = load i8, ptr %q
  %w = zext i8 %v to i32
  %t = add i32 %s, %w
  %n = add i64 %i, 1
  %c = icmp eq i64 %n, 512
  br i1 %c, label %o, label %l
o:
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %t)
  ret i32 0
}
