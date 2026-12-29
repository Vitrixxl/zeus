; ipo (drop_copies): the body of an `available_externally` function is a copy to inline; the real one is elsewhere. It was written in the object
; as a definition: "duplicate symbol" at link for std::string's destructor in two files. Prints 65 0: the C library's toupper leaves no trace.
target triple = "x86_64-pc-linux-gnu"
@copied = global i32 0
@fmt = constant [7 x i8] c"%d %d\0A\00"
declare i32 @printf(ptr, ...)
define available_externally i32 @toupper(i32 %c) noinline {
  store volatile i32 1, ptr @copied
  %r = sub i32 %c, 32
  ret i32 %r
}
define i32 @main(i32 %n, ptr %v) {
  %c = add i32 %n, 96
  %r = call i32 @toupper(i32 %c)
  %k = load volatile i32, ptr @copied
  %x = call i32 (ptr, ...) @printf(ptr @fmt, i32 %r, i32 %k)
  ret i32 0
}
