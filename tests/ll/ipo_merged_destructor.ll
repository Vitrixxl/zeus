; @a and @b are the same code: the list of constructors must follow the one that stays. Returns 3.
@n = internal global i32 1, align 4
@llvm.global_ctors = appending global [2 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @a, ptr null }, { i32, ptr, ptr } { i32 65535, ptr @b, ptr null }]
define internal void @a() {
  %x = load i32, ptr @n, align 4
  %y = add i32 %x, 1
  store i32 %y, ptr @n, align 4
  ret void
}
define internal void @b() {
  %x = load i32, ptr @n, align 4
  %y = add i32 %x, 1
  store i32 %y, ptr @n, align 4
  ret void
}
define i32 @main() {
  %x = load i32, ptr @n, align 4
  ret i32 %x
}
