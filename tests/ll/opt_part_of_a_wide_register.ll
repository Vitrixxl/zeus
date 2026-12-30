; 57 bytes of 64 are filled, then 25 bytes of 64 copied: the last register of the slot is written in part. The mask that keeps the rest of its 256 bits was computed on 128:
; all of the old value went away. Found with whole-program mode, where a variable of a module becomes a slot of `main` (irgen seed 2180466443), but it was there without it too.
@fmt = private constant [6 x i8] c"%llx\0A\00"
@from = global [64 x i8] c"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789+/"
declare i32 @printf(ptr, ...)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)

define void @show(<4 x i64> %x) noinline {
  %a = extractelement <4 x i64> %x, i32 0
  %b = extractelement <4 x i64> %x, i32 1
  %c = extractelement <4 x i64> %x, i32 2
  %d = extractelement <4 x i64> %x, i32 3
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %a)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %b)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %c)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %d)
  ret void
}

define void @fill(<4 x i64> %old, i8 %by) {
  %s = alloca [64 x i8], align 32
  %h = getelementptr i8, ptr %s, i64 32
  store <4 x i64> %old, ptr %h, align 32
  call void @llvm.memset.p0.i64(ptr %s, i8 %by, i64 57, i1 false)
  %x = load <4 x i64>, ptr %h, align 32
  call void @show(<4 x i64> %x)
  ret void
}

define void @copy(<4 x i64> %old, i64 %n) {
  %s = alloca [32 x i8], align 32
  store <4 x i64> %old, ptr %s, align 32
  %to = getelementptr i8, ptr %s, i64 3
  call void @llvm.memcpy.p0.p0.i64(ptr %to, ptr @from, i64 25, i1 false)
  %x = load <4 x i64>, ptr %s, align 32
  call void @show(<4 x i64> %x)
  ret void
}

define i32 @main() {
  call void @fill(<4 x i64> <i64 1234567890123456789, i64 -2, i64 81985529216486895, i64 9223372032559816704>, i8 127)
  call void @copy(<4 x i64> <i64 1234567890123456789, i64 -2, i64 81985529216486895, i64 9223372032559816704>, i64 0)
  ret i32 0
}
