; wanted: exit 98
; zeus -O2 -c a.ll -o a.o    -> panic crates/opt/src/alias.rs:396, "the len is 417 but the index is 418" (captured_before: self.ord[at])
; `strcat(p, "constant")` is written out as strlen and a copy; a load after it asks what those new instructions do to a variable whose address
; went to a call, and they have no place yet in the order the alias analysis took before. PostgreSQL's server (EncodeInterval).
target triple = "x86_64-pc-linux-gnu"
@s = constant [3 x i8] c" 0\00"
@where = global ptr null
@fp = global ptr @fill
declare i64 @strlen(ptr) ; without it strcat is left alone
declare ptr @strcat(ptr, ptr)
define void @fill(ptr %p) noinline {
  store i8 98, ptr %p
  ret void
}
define i32 @f(ptr %buf) noinline {
  %a = alloca i8
  %g = load volatile ptr, ptr @fp
  call void %g(ptr %a)
  store ptr %buf, ptr @where
  %w = load volatile ptr, ptr @where
  %x = call ptr @strcat(ptr %w, ptr @s)
  %v = load i8, ptr %a
  %r = zext i8 %v to i32
  ret i32 %r
}
define i32 @main() {
  %b = alloca [16 x i8]
  store i8 0, ptr %b
  %r = call i32 @f(ptr %b)
  ret i32 %r
}
