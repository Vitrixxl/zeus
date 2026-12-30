; A block of data copied right after one of its fields was written (the counter of ChaCha20): the 16 bytes around the field are copied by fields, or they would
; wait for the store (x64, `around_fields`; 19 % on ChaCha20). In a loop, two fields side by side, one byte, a field across two pieces, copies that overlap nothing.
@.f = private constant [16 x i8] c"%08x %08x %08x\0A\00"
@in = global [80 x i8] zeroinitializer, align 16
@out = global [80 x i8] zeroinitializer, align 16
declare i32 @printf(ptr, ...)
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
define i32 @sum(ptr %p) noinline {
entry:
  br label %l
l:
  %i = phi i64 [ 0, %entry ], [ %j, %l ]
  %h = phi i32 [ 17, %entry ], [ %h2, %l ]
  %q = getelementptr i8, ptr %p, i64 %i
  %b = load i8, ptr %q
  %z = zext i8 %b to i32
  %h1 = mul i32 %h, 31
  %h2 = add i32 %h1, %z
  %j = add i64 %i, 1
  %e = icmp eq i64 %j, 80
  br i1 %e, label %o, label %l
o:
  ret i32 %h2
}
define i32 @blocks(i32 %n, i32 %c) noinline {
entry:
  %x = alloca [16 x i32], align 16
  %k = getelementptr i8, ptr @in, i64 48
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %j, %loop ]
  %s = phi i32 [ 0, %entry ], [ %s2, %loop ]
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %x, ptr align 16 @in, i64 64, i1 false)
  %p = getelementptr [16 x i32], ptr %x, i64 0, i32 12
  %v = load i32, ptr %p
  %q = getelementptr [16 x i32], ptr %x, i64 0, i32 13
  %w = load i32, ptr %q
  %s1 = xor i32 %s, %v
  %s2 = add i32 %s1, %w
  %t = add i32 %i, %c
  store i32 %t, ptr %k
  %j = add i32 %i, 1
  %e = icmp eq i32 %j, %n
  br i1 %e, label %out, label %loop
out:
  ret i32 %s2
}
define void @two(i32 %a, i16 %b) noinline {
  %p = getelementptr i8, ptr @in, i64 20
  store i32 %a, ptr %p
  %q = getelementptr i8, ptr @in, i64 26
  store i16 %b, ptr %q
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 @out, ptr align 4 @in, i64 32, i1 false)
  ret void
}
define void @byte(i8 %a) noinline {
  %p = getelementptr i8, ptr @in, i64 15
  store i8 %a, ptr %p
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 @out, ptr align 4 @in, i64 48, i1 false)
  ret void
}
define void @middle(i32 %a) noinline {
  %p = getelementptr i8, ptr @in, i64 20
  store i32 %a, ptr %p
  %from = getelementptr i8, ptr @in, i64 6
  %to = getelementptr i8, ptr @out, i64 3
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %to, ptr align 1 %from, i64 32, i1 false)
  ret void
}
define void @across(i32 %a) noinline {
  %p = getelementptr i8, ptr @in, i64 13
  store i32 %a, ptr %p, align 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 @out, ptr align 4 @in, i64 64, i1 false)
  ret void
}
define void @show() noinline {
  %a = call i32 @sum(ptr @in)
  %b = call i32 @sum(ptr @out)
  %x = call i32 (ptr, ...) @printf(ptr @.f, i32 %a, i32 %b, i32 0)
  ret void
}
define i32 @main() {
  br label %l
l:
  %i = phi i64 [ 0, %0 ], [ %j, %l ]
  %t = trunc i64 %i to i8
  %m = mul i8 %t, 37
  %q = getelementptr i8, ptr @in, i64 %i
  store i8 %m, ptr %q
  %j = add i64 %i, 1
  %e = icmp eq i64 %j, 80
  br i1 %e, label %z, label %l
z:
  %r = call i32 @blocks(i32 9, i32 1000003)
  %r2 = call i32 @blocks(i32 1, i32 5)
  %x = call i32 (ptr, ...) @printf(ptr @.f, i32 %r, i32 %r2, i32 1)
  call void @two(i32 305419896, i16 -21555)
  call void @show()
  call void @byte(i8 -91)
  call void @show()
  call void @middle(i32 -559038737)
  call void @show()
  call void @across(i32 19088743)
  call void @show()
  ret i32 0
}
