; @add only touches memory through its arguments, until they are replaced by the one variable every caller gives. Its calls then do
; touch @v, and the loads around them must see it. Returns 12.
@v = internal global i32 4, align 4
define internal void @add(ptr %p) noinline {
  %x = load i32, ptr %p, align 4
  %y = add i32 %x, 2
  store i32 %y, ptr %p, align 4
  ret void
}
define i32 @main() {
  %a = load i32, ptr @v, align 4
  call void @add(ptr @v)
  %b = load i32, ptr @v, align 4
  call void @add(ptr @v)
  %c = load i32, ptr @v, align 4
  %d = add i32 %a, %c
  store i32 %b, ptr @v, align 4
  ret i32 %d
}
