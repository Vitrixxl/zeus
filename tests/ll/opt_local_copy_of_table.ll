; `let t = TABLE; t[i]`: a local copy of a constant that is only read. Zeus copied the 256 bytes at each read (miniz_oxide, regex); clang reads the constant.
; Also what must not be shared: a copy that is written afterwards, a read whose alignment is only the variable's, two different sources.
@table = private unnamed_addr constant [16 x i32] [i32 3, i32 1, i32 4, i32 1, i32 5, i32 9, i32 2, i32 6, i32 5, i32 3, i32 5, i32 8, i32 9, i32 7, i32 9, i32 3], align 4
@other = private unnamed_addr constant [16 x i32] [i32 2, i32 7, i32 1, i32 8, i32 2, i32 8, i32 1, i32 8, i32 2, i32 8, i32 4, i32 5, i32 9, i32 0, i32 4, i32 5], align 4
@bytes = private unnamed_addr constant [33 x i8] c"abcdefghijklmnopqrstuvwxyz0123456", align 1
@fmt = private constant [12 x i8] c"%d %d %d %d\00"

declare i32 @printf(ptr, ...)
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare void @llvm.lifetime.start.p0(ptr)
declare void @llvm.lifetime.end.p0(ptr)

define i32 @read(i64 %i) noinline {
  %t = alloca [16 x i32], align 16
  call void @llvm.lifetime.start.p0(ptr %t)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %t, ptr align 4 @table, i64 64, i1 false)
  %p = getelementptr inbounds [16 x i32], ptr %t, i64 0, i64 %i
  %v = load i32, ptr %p, align 4
  call void @llvm.lifetime.end.p0(ptr %t)
  ret i32 %v
}

define i32 @written(i64 %i, i64 %j) noinline {
  %t = alloca [16 x i32], align 16
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %t, ptr align 4 @table, i64 64, i1 false)
  %q = getelementptr inbounds [16 x i32], ptr %t, i64 0, i64 %j
  store i32 100, ptr %q, align 4
  %p = getelementptr inbounds [16 x i32], ptr %t, i64 0, i64 %i
  %v = load i32, ptr %p, align 4
  ret i32 %v
}

define i32 @one_of_two(i1 %c, i64 %i) noinline {
  %t = alloca [16 x i32], align 16
  br i1 %c, label %a, label %b
a:
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %t, ptr align 4 @table, i64 64, i1 false)
  br label %e
b:
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %t, ptr align 4 @other, i64 64, i1 false)
  br label %e
e:
  %p = getelementptr inbounds [16 x i32], ptr %t, i64 0, i64 %i
  %v = load i32, ptr %p, align 4
  ret i32 %v
}

define i32 @aligned(i64 %i) noinline {
  %t = alloca [32 x i8], align 16
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %t, ptr align 1 getelementptr (i8, ptr @bytes, i64 1), i64 32, i1 false)
  %p = getelementptr inbounds [2 x <16 x i8>], ptr %t, i64 0, i64 %i
  %v = load <16 x i8>, ptr %p, align 16
  %w = bitcast <16 x i8> %v to <4 x i32>
  %s = call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %w)
  ret i32 %s
}
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>)

; Dhrystone: two constant strings copied, then compared at each turn of a loop. (0.13 of clang's speed.)
@s1 = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, 1'ST STRING\00", align 1
@s2 = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, 2'ND STRING\00", align 1
declare i32 @strcmp(ptr nocapture readonly, ptr nocapture readonly) nounwind willreturn memory(argmem: read)
define i32 @strings() noinline {
  %a = alloca [31 x i8], align 16
  %b = alloca [31 x i8], align 16
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %a, ptr align 1 @s1, i64 31, i1 false)
  br label %l
l:
  %i = phi i32 [ 0, %0 ], [ %n, %l ]
  %s = phi i32 [ 0, %0 ], [ %t, %l ]
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %b, ptr align 1 @s2, i64 31, i1 false)
  %c = call i32 @strcmp(ptr nocapture readonly %a, ptr nocapture readonly %b)
  %g = icmp sgt i32 %c, 0
  %z = select i1 %g, i32 1, i32 2
  %t = add i32 %s, %z
  %n = add i32 %i, 1
  %e = icmp eq i32 %n, 10
  br i1 %e, label %o, label %l
o:
  ret i32 %t
}

define i32 @main() {
  br label %l
l:
  %i = phi i64 [ 0, %0 ], [ %n, %l ]
  %a = call i32 @read(i64 %i)
  %b = call i32 @written(i64 %i, i64 5)
  %c = trunc i64 %i to i1
  %d = call i32 @one_of_two(i1 %c, i64 %i)
  %h = lshr i64 %i, 3
  %e = call i32 @aligned(i64 %h)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %d, i32 %e)
  %n = add i64 %i, 1
  %z = icmp eq i64 %n, 16
  br i1 %z, label %o, label %l
o:
  %str = call i32 @strings()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %str, i32 0, i32 0, i32 0)
  ret i32 0
}
