; 64-bit lanes whose factors fit in 32 bits need one pmuludq (XXH3's inner loop, tests/perf): the zeros are seen through casts, masks and shuffles.
; @wide has factors that only look small. Prints the lanes; LLVM gives the reference.
@fmt = private constant [21 x i8] c"%016lx %016lx %016lx\00"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
@nl = private constant [1 x i8] zeroinitializer
define <2 x i64> @small(<2 x i64> %x) noinline {
  %v = bitcast <2 x i64> %x to <4 x i32>
  %lo = and <2 x i64> %x, <i64 4294967295, i64 4294967295>
  %hi = and <4 x i32> %v, <i32 0, i32 -1, i32 poison, i32 -1>
  %s = shufflevector <4 x i32> %hi, <4 x i32> poison, <4 x i32> <i32 1, i32 0, i32 3, i32 0>
  %h = bitcast <4 x i32> %s to <2 x i64>
  %m = mul <2 x i64> %lo, %h
  ret <2 x i64> %m
}
define <2 x i64> @wide(<2 x i64> %x) noinline {
  %v = bitcast <2 x i64> %x to <4 x i32>
  %lo = and <2 x i64> %x, <i64 4294967295, i64 8589934591>
  %hi = and <4 x i32> %v, <i32 0, i32 65535, i32 1, i32 -1>
  %s = shufflevector <4 x i32> %hi, <4 x i32> poison, <4 x i32> <i32 1, i32 0, i32 3, i32 2>
  %h = bitcast <4 x i32> %s to <2 x i64>
  %m = mul <2 x i64> %lo, %h
  ret <2 x i64> %m
}
define <2 x i64> @other(<2 x i64> %x, <2 x i32> %y) noinline {
  %a = lshr <2 x i64> %x, <i64 32, i64 32>
  %b = zext <2 x i32> %y to <2 x i64>
  %c = or <2 x i64> %b, <i64 1, i64 7>
  %m = mul <2 x i64> %a, %c
  %d = or <2 x i64> %b, <i64 1, i64 4294967296>
  %n = mul <2 x i64> %a, %d
  %r = xor <2 x i64> %m, %n
  ret <2 x i64> %r
}
define void @show(<2 x i64> %v) noinline {
  %a = extractelement <2 x i64> %v, i64 0
  %b = extractelement <2 x i64> %v, i64 1
  %s = add i64 %a, %b
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %a, i64 %b, i64 %s)
  call i32 @puts(ptr @nl)
  ret void
}
define i32 @main() {
  %x = load volatile <2 x i64>, ptr @data
  %y = load volatile <2 x i32>, ptr @data
  %a = call <2 x i64> @small(<2 x i64> %x)
  call void @show(<2 x i64> %a)
  %b = call <2 x i64> @wide(<2 x i64> %x)
  call void @show(<2 x i64> %b)
  %c = call <2 x i64> @other(<2 x i64> %x, <2 x i32> %y)
  call void @show(<2 x i64> %c)
  ret i32 0
}
@data = global <2 x i64> <i64 -2401053092306725256, i64 -1147797409030816546>
