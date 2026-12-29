; `store i1 true` must write the byte 1, not 0xff: another load, or memory read as i8, sees it.
@g = global [4 x i1] [i1 false, i1 true, i1 false, i1 true]
@fmt = constant [6 x i8] c"%llx\0A\00"
declare i32 @printf(ptr, ...)
define void @put(ptr %p, i1 %v) noinline { store i1 %v, ptr %p
 ret void }
define i64 @get(ptr %p) noinline { %v = load i1, ptr %p
 %s = sext i1 %v to i64
 ret i64 %s }
define void @puttrue(ptr %p) noinline { store i1 true, ptr %p
 ret void }
define i32 @main() {
 %b1 = load i8, ptr getelementptr inbounds (i8, ptr @g, i64 1)
 %b1z = zext i8 %b1 to i64
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %b1z)
 %x = call i64 @get(ptr getelementptr inbounds (i8, ptr @g, i64 1))
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %x)
 call void @put(ptr @g, i1 true)
 %b0 = load i8, ptr @g
 %b0z = zext i8 %b0 to i64
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %b0z)
 call void @puttrue(ptr @g)
 %c0 = load i8, ptr @g
 %c0z = zext i8 %c0 to i64
 call i32 (ptr, ...) @printf(ptr @fmt, i64 %c0z)
 ret i32 0
}
