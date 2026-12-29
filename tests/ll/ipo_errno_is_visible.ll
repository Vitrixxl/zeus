; errno = 0; sqrt(-1); return errno;  is 33 (EDOM). The table of the C library gives `sqrt` memory(argmem: readwrite, inaccessiblemem: readwrite),
; but the program can read errno: with no pointer among the arguments, the call then writes nothing it knows, and the load becomes 0.
declare double @sqrt(double)
declare ptr @__errno_location()
@in = global double -1.0
declare i64 @strtol(ptr, ptr, i32)
@many = constant [24 x i8] c"99999999999999999999999\00"
; The same with strtol, whose arguments do not lead to errno either: 34 (ERANGE).
define i32 @parse() noinline {
  %e = call ptr @__errno_location()
  store i32 0, ptr %e
  %r = call i64 @strtol(ptr @many, ptr null, i32 10)
  %n = load i32, ptr %e
  ret i32 %n
}
define i32 @main() {
  %p = call i32 @parse()
  %q = sub i32 %p, 34
  %e = call ptr @__errno_location()
  %x = load double, ptr @in
  store i32 0, ptr %e
  %r = call double @sqrt(double %x)
  %n = load i32, ptr %e
  store volatile double %r, ptr @in
  %z = add i32 %n, %q
  ret i32 %z
}
