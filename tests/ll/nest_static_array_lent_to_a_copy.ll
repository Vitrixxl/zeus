; irgen 3956612192. A hot loop is copied to a function of its own for processors with AVX2, which gets the address of a static array as an argument, and names the same array. The array was still
; marked as "nobody else knows its address" (`Symbol::unescaped`), so the two could not overlap for `licm`, which wrote them back in the wrong order. In every version before.
@fmt = private constant [6 x i8] c"%lld\0A\00"
@a = internal global [64 x i64] zeroinitializer, align 16
@b = internal global [64 x i64] zeroinitializer, align 16
declare i32 @printf(ptr, ...)

; What is written last wins: a[k] is a[2] when k is 2.
define void @f(i64 %k, i64 %x) noinline {
entry:
  %p = getelementptr [64 x i64], ptr @a, i64 0, i64 %k
  br label %outer
outer:
  %j = phi i64 [ 0, %entry ], [ %j2, %next ]
  br label %inner
inner:
  %i = phi i64 [ 0, %outer ], [ %i2, %inner ]
  store i64 77, ptr getelementptr ([64 x i64], ptr @a, i64 0, i64 2)
  store i64 %x, ptr getelementptr ([64 x i64], ptr @a, i64 0, i64 3)
  store i64 -5, ptr %p
  %i2 = add i64 %i, 1
  %c = icmp ult i64 %i2, 9
  br i1 %c, label %inner, label %next
next:
  %o = getelementptr [64 x i64], ptr @b, i64 0, i64 %j
  %v = load i64, ptr %o
  %w = add i64 %v, %j
  store i64 %w, ptr %o
  %j2 = add i64 %j, 1
  %d = icmp ult i64 %j2, 37
  br i1 %d, label %outer, label %end
end:
  ret void
}

define i32 @main() {
  br label %l
l:
  %k = phi i64 [ 0, %0 ], [ %k2, %l ]
  call void @f(i64 %k, i64 9)
  %x = load i64, ptr getelementptr ([64 x i64], ptr @a, i64 0, i64 2)
  %y = load i64, ptr getelementptr ([64 x i64], ptr @a, i64 0, i64 3)
  %z = load i64, ptr getelementptr ([64 x i64], ptr @b, i64 0, i64 33)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %x)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %y)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %z)
  %k2 = add i64 %k, 1
  %c = icmp ult i64 %k2, 5
  br i1 %c, label %l, label %e
e:
  ret i32 0
}
