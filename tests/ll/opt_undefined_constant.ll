; Bytes of a constant that have no value (Rust's `MaybeUninit`, the unused end of an enum): Zeus read zeros there, so that an empty array was first filled,
; 2 KB for each position in shakmaty. The bytes that do have one must still be copied: at the start, in the middle, at the end.
@none = private unnamed_addr constant [2048 x i8] undef, align 4
@head = private unnamed_addr constant <{ [9 x i8], [55 x i8] }> <{ [9 x i8] c"\01\02\03\04\05\06\07\08\09", [55 x i8] undef }>, align 1
@middle = private unnamed_addr constant <{ [19 x i8], [2 x i8], [43 x i8] }> <{ [19 x i8] undef, [2 x i8] c"\0A\0B", [43 x i8] undef }>, align 1
@tail = private unnamed_addr constant <{ [56 x i8], [8 x i8] }> <{ [56 x i8] undef, [8 x i8] c"\11\12\13\14\15\16\17\18" }>, align 1
@zero_then_none = private unnamed_addr constant <{ [8 x i8], [8 x i8] }> <{ [8 x i8] zeroinitializer, [8 x i8] undef }>, align 8
@none_then_zero = private unnamed_addr constant <{ [8 x i8], [8 x i8] }> <{ [8 x i8] undef, [8 x i8] zeroinitializer }>, align 8
@zeros = private unnamed_addr constant [16 x i8] zeroinitializer, align 8
@fmt = private constant [13 x i8] c"%d %d %d %d\0A\00"
@out = global [2048 x i8] zeroinitializer, align 16

declare i32 @printf(ptr, ...)
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)

define i32 @sum(ptr %p, i64 %a, i64 %b) noinline {
  br label %l
l:
  %i = phi i64 [ %a, %0 ], [ %n, %l ]
  %s = phi i32 [ 0, %0 ], [ %t, %l ]
  %q = getelementptr i8, ptr %p, i64 %i
  %x = load i8, ptr %q
  %z = zext i8 %x to i32
  %m = mul i32 %s, 31
  %t = add i32 %m, %z
  %n = add i64 %i, 1
  %c = icmp ult i64 %n, %b
  br i1 %c, label %l, label %o
o:
  ret i32 %t
}

define void @empty(ptr %p, i32 %v) noinline {
  %t = alloca [2052 x i8], align 4
  store i32 1, ptr %t
  %q = getelementptr i8, ptr %t, i64 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %q, ptr align 4 @none, i64 2048, i1 false)
  store i32 %v, ptr %q
  %n = load i32, ptr %t
  %w = load i32, ptr %q
  %s = add i32 %n, %w
  store i32 %s, ptr %p
  ret void
}

define i32 @main() {
  call void @empty(ptr @out, i32 41)
  %e = load i32, ptr @out
  call void @llvm.memset.p0.i64(ptr @out, i8 7, i64 64, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr @out, ptr @head, i64 64, i1 false)
  %a = call i32 @sum(ptr @out, i64 0, i64 9)
  call void @llvm.memcpy.p0.p0.i64(ptr @out, ptr @middle, i64 64, i1 false)
  %b = call i32 @sum(ptr @out, i64 19, i64 21)
  call void @llvm.memcpy.p0.p0.i64(ptr @out, ptr @tail, i64 64, i1 false)
  %c = call i32 @sum(ptr @out, i64 56, i64 64)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %e, i32 %a, i32 %b, i32 %c)
  call void @llvm.memset.p0.i64(ptr @out, i8 7, i64 64, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr @out, ptr @zero_then_none, i64 16, i1 false)
  %f = call i32 @sum(ptr @out, i64 0, i64 8)
  call void @llvm.memset.p0.i64(ptr @out, i8 7, i64 64, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr @out, ptr @none_then_zero, i64 16, i1 false)
  %g = call i32 @sum(ptr @out, i64 8, i64 16)
  call void @llvm.memset.p0.i64(ptr @out, i8 7, i64 64, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr @out, ptr @zeros, i64 16, i1 false)
  %h = call i32 @sum(ptr @out, i64 0, i64 16)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %f, i32 %g, i32 %h, i32 0)
  ret i32 0
}
