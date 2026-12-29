; Fills of a known size, up to 256 bytes written directly (bullet's constructors: 144 bytes; box2d: 176): the bytes around must not move.
@fmt = private constant [11 x i8] c"%d %d %d \0A\00"
@area = global [600 x i8] zeroinitializer, align 16
declare i32 @printf(ptr, ...)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
define void @f1(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 1, i1 false)
  ret void
}
define void @z1(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 1, i1 false)
  ret void
}
define void @f3(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 3, i1 false)
  ret void
}
define void @z3(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 3, i1 false)
  ret void
}
define void @f7(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 7, i1 false)
  ret void
}
define void @z7(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 7, i1 false)
  ret void
}
define void @f15(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 15, i1 false)
  ret void
}
define void @z15(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 15, i1 false)
  ret void
}
define void @f16(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 16, i1 false)
  ret void
}
define void @z16(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 16, i1 false)
  ret void
}
define void @f17(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 17, i1 false)
  ret void
}
define void @z17(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 17, i1 false)
  ret void
}
define void @f31(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 31, i1 false)
  ret void
}
define void @z31(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 31, i1 false)
  ret void
}
define void @f33(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 33, i1 false)
  ret void
}
define void @z33(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 33, i1 false)
  ret void
}
define void @f63(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 63, i1 false)
  ret void
}
define void @z63(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 63, i1 false)
  ret void
}
define void @f65(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 65, i1 false)
  ret void
}
define void @z65(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 65, i1 false)
  ret void
}
define void @f100(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 100, i1 false)
  ret void
}
define void @z100(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 100, i1 false)
  ret void
}
define void @f127(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 127, i1 false)
  ret void
}
define void @z127(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 127, i1 false)
  ret void
}
define void @f128(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 128, i1 false)
  ret void
}
define void @z128(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 128, i1 false)
  ret void
}
define void @f129(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 129, i1 false)
  ret void
}
define void @z129(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 129, i1 false)
  ret void
}
define void @f144(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 144, i1 false)
  ret void
}
define void @z144(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 144, i1 false)
  ret void
}
define void @f150(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 150, i1 false)
  ret void
}
define void @z150(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 150, i1 false)
  ret void
}
define void @f176(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 176, i1 false)
  ret void
}
define void @z176(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 176, i1 false)
  ret void
}
define void @f204(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 204, i1 false)
  ret void
}
define void @z204(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 204, i1 false)
  ret void
}
define void @f240(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 240, i1 false)
  ret void
}
define void @z240(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 240, i1 false)
  ret void
}
define void @f255(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 255, i1 false)
  ret void
}
define void @z255(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 255, i1 false)
  ret void
}
define void @f256(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 256, i1 false)
  ret void
}
define void @z256(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 256, i1 false)
  ret void
}
define void @f257(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 257, i1 false)
  ret void
}
define void @z257(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 257, i1 false)
  ret void
}
define void @f300(ptr %p, i8 %b) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 %b, i64 300, i1 false)
  ret void
}
define void @z300(ptr %p) noinline {
  call void @llvm.memset.p0.i64(ptr %p, i8 0, i64 300, i1 false)
  ret void
}
define i32 @hash() noinline {
  br label %l
l:
  %i = phi i64 [ 0, %0 ], [ %j, %l ]
  %h = phi i32 [ 7, %0 ], [ %k, %l ]
  %p = getelementptr i8, ptr @area, i64 %i
  %v = load i8, ptr %p
  %w = zext i8 %v to i32
  %m = mul i32 %h, 16777619
  %k = xor i32 %m, %w
  %j = add i64 %i, 1
  %c = icmp eq i64 %j, 600
  br i1 %c, label %o, label %l
o:
  ret i32 %k
}
define i32 @main() {
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f1(ptr getelementptr (i8, ptr @area, i64 1), i8 0)
  %a1 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z1(ptr getelementptr (i8, ptr @area, i64 1))
  %b1 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 1, i32 %a1, i32 %b1)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f3(ptr getelementptr (i8, ptr @area, i64 2), i8 11)
  %a3 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z3(ptr getelementptr (i8, ptr @area, i64 4))
  %b3 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 3, i32 %a3, i32 %b3)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f7(ptr getelementptr (i8, ptr @area, i64 3), i8 22)
  %a7 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z7(ptr getelementptr (i8, ptr @area, i64 7))
  %b7 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 7, i32 %a7, i32 %b7)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f15(ptr getelementptr (i8, ptr @area, i64 4), i8 33)
  %a15 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z15(ptr getelementptr (i8, ptr @area, i64 10))
  %b15 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 15, i32 %a15, i32 %b15)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f16(ptr getelementptr (i8, ptr @area, i64 5), i8 44)
  %a16 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z16(ptr getelementptr (i8, ptr @area, i64 13))
  %b16 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 16, i32 %a16, i32 %b16)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f17(ptr getelementptr (i8, ptr @area, i64 6), i8 55)
  %a17 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z17(ptr getelementptr (i8, ptr @area, i64 16))
  %b17 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 17, i32 %a17, i32 %b17)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f31(ptr getelementptr (i8, ptr @area, i64 7), i8 66)
  %a31 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z31(ptr getelementptr (i8, ptr @area, i64 3))
  %b31 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 31, i32 %a31, i32 %b31)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f33(ptr getelementptr (i8, ptr @area, i64 8), i8 77)
  %a33 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z33(ptr getelementptr (i8, ptr @area, i64 6))
  %b33 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 33, i32 %a33, i32 %b33)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f63(ptr getelementptr (i8, ptr @area, i64 9), i8 88)
  %a63 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z63(ptr getelementptr (i8, ptr @area, i64 9))
  %b63 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 63, i32 %a63, i32 %b63)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f65(ptr getelementptr (i8, ptr @area, i64 10), i8 99)
  %a65 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z65(ptr getelementptr (i8, ptr @area, i64 12))
  %b65 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 65, i32 %a65, i32 %b65)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f100(ptr getelementptr (i8, ptr @area, i64 11), i8 110)
  %a100 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z100(ptr getelementptr (i8, ptr @area, i64 15))
  %b100 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 100, i32 %a100, i32 %b100)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f127(ptr getelementptr (i8, ptr @area, i64 12), i8 121)
  %a127 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z127(ptr getelementptr (i8, ptr @area, i64 2))
  %b127 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 127, i32 %a127, i32 %b127)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f128(ptr getelementptr (i8, ptr @area, i64 13), i8 5)
  %a128 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z128(ptr getelementptr (i8, ptr @area, i64 5))
  %b128 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 128, i32 %a128, i32 %b128)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f129(ptr getelementptr (i8, ptr @area, i64 14), i8 16)
  %a129 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z129(ptr getelementptr (i8, ptr @area, i64 8))
  %b129 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 129, i32 %a129, i32 %b129)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f144(ptr getelementptr (i8, ptr @area, i64 15), i8 27)
  %a144 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z144(ptr getelementptr (i8, ptr @area, i64 11))
  %b144 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 144, i32 %a144, i32 %b144)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f150(ptr getelementptr (i8, ptr @area, i64 16), i8 38)
  %a150 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z150(ptr getelementptr (i8, ptr @area, i64 14))
  %b150 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 150, i32 %a150, i32 %b150)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f176(ptr getelementptr (i8, ptr @area, i64 1), i8 49)
  %a176 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z176(ptr getelementptr (i8, ptr @area, i64 1))
  %b176 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 176, i32 %a176, i32 %b176)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f204(ptr getelementptr (i8, ptr @area, i64 2), i8 60)
  %a204 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z204(ptr getelementptr (i8, ptr @area, i64 4))
  %b204 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 204, i32 %a204, i32 %b204)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f240(ptr getelementptr (i8, ptr @area, i64 3), i8 71)
  %a240 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z240(ptr getelementptr (i8, ptr @area, i64 7))
  %b240 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 240, i32 %a240, i32 %b240)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f255(ptr getelementptr (i8, ptr @area, i64 4), i8 82)
  %a255 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z255(ptr getelementptr (i8, ptr @area, i64 10))
  %b255 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 255, i32 %a255, i32 %b255)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f256(ptr getelementptr (i8, ptr @area, i64 5), i8 93)
  %a256 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z256(ptr getelementptr (i8, ptr @area, i64 13))
  %b256 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 256, i32 %a256, i32 %b256)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f257(ptr getelementptr (i8, ptr @area, i64 6), i8 104)
  %a257 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z257(ptr getelementptr (i8, ptr @area, i64 16))
  %b257 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 257, i32 %a257, i32 %b257)
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @f300(ptr getelementptr (i8, ptr @area, i64 7), i8 115)
  %a300 = call i32 @hash()
  call void @llvm.memset.p0.i64(ptr @area, i8 85, i64 600, i1 false)
  call void @z300(ptr getelementptr (i8, ptr @area, i64 3))
  %b300 = call i32 @hash()
  call i32 (ptr, ...) @printf(ptr @fmt, i32 300, i32 %a300, i32 %b300)
  ret i32 0
}
