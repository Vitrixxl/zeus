; Two loops with one header: the short way back only moves in the text, the long one also starts a new piece (serde_json's strings: twelve instructions a
; character instead of six). And an interpreter whose three ways back each change something else.
@text = private constant [60 x i8] c"plain \22quoted\22 and\\escaped\0Anew line \01\02 the end \22 of it all\00\00"
@special = internal global [256 x i8] zeroinitializer
@fmt = private constant [10 x i8] c"%d %d %d\0A\00"
@acc = global i32 0
declare i32 @printf(ptr, ...)
define void @piece(ptr %p, i64 %n, i32 %c) noinline {
  %a = load i32, ptr @acc
  %z = icmp eq i64 %n, 0
  %f = load i8, ptr %p
  %g = zext i8 %f to i32
  %h = select i1 %z, i32 77, i32 %g
  %m = mul i32 %a, 31
  %t = trunc i64 %n to i32
  %x = add i32 %m, %t
  %y = mul i32 %x, 17
  %w = add i32 %y, %c
  %v = xor i32 %w, %h
  store i32 %v, ptr @acc
  ret void
}
define i32 @pieces(ptr %s, i64 %n) noinline {
entry:
  br label %head
head:
  %start = phi i64 [ 0, %entry ], [ %start, %plain ], [ %next, %found ]
  %i = phi i64 [ 0, %entry ], [ %i1, %plain ], [ %next, %found ]
  %count = phi i32 [ 0, %entry ], [ %count, %plain ], [ %c1, %found ]
  %e = icmp uge i64 %i, %n
  br i1 %e, label %out, label %look
look:
  %p = getelementptr i8, ptr %s, i64 %i
  %b = load i8, ptr %p
  %x = zext i8 %b to i64
  %q = getelementptr [256 x i8], ptr @special, i64 0, i64 %x
  %k = load i8, ptr %q
  %z = icmp eq i8 %k, 0
  br i1 %z, label %plain, label %found
plain:
  %i1 = add i64 %i, 1
  br label %head
found:
  %len = sub i64 %i, %start
  %sp = getelementptr i8, ptr %s, i64 %start
  %kc = zext i8 %k to i32
  call void @piece(ptr %sp, i64 %len, i32 %kc)
  %next = add i64 %i, 1
  %c1 = add i32 %count, 1
  br label %head
out:
  %rest = sub i64 %n, %start
  %t = trunc i64 %rest to i32
  %r = mul i32 %t, 100
  %u = add i32 %r, %count
  ret i32 %u
}
define i32 @machine(ptr %code, i32 %max) noinline {
entry:
  br label %h
h:
  %pc = phi i64 [ 0, %entry ], [ %p1, %inc ], [ %p2, %push ], [ %p3, %jump ]
  %x = phi i32 [ 1, %entry ], [ %x1, %inc ], [ %x, %push ], [ %x, %jump ]
  %sp = phi i32 [ 0, %entry ], [ %sp, %inc ], [ %s1, %push ], [ %sp, %jump ]
  %n = phi i32 [ 0, %entry ], [ %n1, %inc ], [ %n1, %push ], [ %n1, %jump ]
  %n1 = add i32 %n, 1
  %e = icmp ugt i32 %n1, %max
  br i1 %e, label %out, label %go
go:
  %a = getelementptr i8, ptr %code, i64 %pc
  %o = load i8, ptr %a
  %k = and i8 %o, 3
  switch i8 %k, label %inc [ i8 1, label %push
                             i8 2, label %jump ]
inc:
  %oz = zext i8 %o to i32
  %m = mul i32 %x, 7
  %x1 = add i32 %m, %oz
  %p1 = add i64 %pc, 1
  br label %h
push:
  %s1 = add i32 %sp, %x
  %p2 = add i64 %pc, 1
  br label %h
jump:
  %q = add i64 %pc, 5
  %p3 = urem i64 %q, 29
  br label %h
out:
  %r = xor i32 %x, %sp
  ret i32 %r
}
define i32 @main() {
  store i8 1, ptr getelementptr (i8, ptr @special, i64 34)
  store i8 2, ptr getelementptr (i8, ptr @special, i64 92)
  store i8 3, ptr getelementptr (i8, ptr @special, i64 10)
  store i8 4, ptr getelementptr (i8, ptr @special, i64 1)
  store i8 4, ptr getelementptr (i8, ptr @special, i64 2)
  %a = call i32 @pieces(ptr @text, i64 58)
  %b = load i32, ptr @acc
  %c = call i32 @machine(ptr @text, i32 200)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c)
  ret i32 0
}
