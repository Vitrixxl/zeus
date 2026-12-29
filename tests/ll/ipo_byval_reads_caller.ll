; Passing a struct byval reads it, whatever the callee does with its copy: @g only writes for itself, but the stores to %s must
; stay. Returns 7.
define internal void @g(ptr %out, ptr byval([16 x i8]) align 8 %p) noinline {
  %v = load i64, ptr %p, align 8
  store i64 %v, ptr %out, align 8
  ret void
}
define i32 @main() {
  %s = alloca [16 x i8], align 8
  %r = alloca i64, align 8
  store i64 7, ptr %s, align 8
  call void @g(ptr %r, ptr byval([16 x i8]) align 8 %s)
  %x = load i64, ptr %r, align 8
  %y = trunc i64 %x to i32
  ret i32 %y
}
