; Constants of more than 64 or 128 bits made by the optimizer. csmith 1340001785: a structure of 20 bytes read as an i160, put together from its pieces, needs shift amounts of that
; type. irgen 1340014782 and 3956598607: two bytes of an i128, taken apart and put back, were shifted by a constant built as if it had 64 bits.
@fmt = private constant [6 x i8] c"%llx\0A\00"
@g = internal global { i32, [16 x i8] } { i32 919055528, [16 x i8] c"\12..\FF\FFC\00d\00\08\02\08\03\C8N\FD" }
@g0 = global [4 x i128] [i128 1, i128 -170141183460469231731687303715884105727, i128 339, i128 4]
@g2 = internal global [4 x <4 x i16>] [<4 x i16> <i16 3, i16 32767, i16 4096, i16 -1>, <4 x i16> zeroinitializer, <4 x i16> zeroinitializer, <4 x i16> <i16 32767, i16 32767, i16 -32768, i16 -1>]
declare i32 @printf(ptr, ...)
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)

define void @show(i64 %x) noinline {
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %x)
  ret void
}

define void @structure(i32 %x) noinline {
  %s = alloca [20 x i8], align 4
  call void @llvm.memcpy.p0.p0.i64(ptr %s, ptr @g, i64 20, i1 false)
  store i32 %x, ptr %s
  %a = load i160, ptr %s
  %l = trunc i160 %a to i64
  call void @show(i64 %l)
  %b = lshr i160 %a, 100
  %h = trunc i160 %b to i64
  call void @show(i64 %h)
  %n = xor i160 %a, -1
  %c = lshr i160 %n, 96
  %i = trunc i160 %c to i64
  call void @show(i64 %i)
  ret void
}

define void @halves() noinline {
  call void @llvm.memcpy.p0.p0.i64(ptr @g2, ptr @g0, i64 28, i1 false)
  ret void
}

define i32 @main() {
  call void @structure(i32 77)
  call void @halves()
  %x = load i128, ptr getelementptr inbounds ([4 x i128], ptr @g0, i64 0, i64 1), align 16
  %y = trunc i128 %x to i64
  call void @show(i64 %y)
  %v = load <4 x i16>, ptr getelementptr inbounds ([4 x <4 x i16>], ptr @g2, i64 0, i64 2), align 8
  %e = extractelement <4 x i16> %v, i32 1
  %z = zext i16 %e to i64
  call void @show(i64 %z)
  %w = load <4 x i16>, ptr getelementptr inbounds ([4 x <4 x i16>], ptr @g2, i64 0, i64 3), align 8
  %d = extractelement <4 x i16> %w, i32 1
  %u = zext i16 %d to i64
  call void @show(i64 %u)
  ret i32 0
}
