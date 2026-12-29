; loops (indvars): the counter made for the second loop reads what the first one leaves, after the readers of each loop were listed. The first
; loop was removed all the same: panic in dce.rs, index 4294967295 (tests/fuzz/crash-dce-index.ll). Prints -1 0 2.
target triple = "x86_64-pc-linux-gnu"
@g_24 = global i64 0, align 8
@p = global i32 7
@q = global i32 -1
@fmt = constant [12 x i8] c"%d %d %lld\0A\00"
declare i32 @printf(ptr, ...)
define i32 @main() {
  %r = call i16 @func_8()
  %a = load i32, ptr @p
  %b = load i32, ptr @q
  %c = load i64, ptr @g_24
  %d = call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i64 %c)
  ret i32 0
}
define i16 @func_8() {
  store i32 0, ptr @p, align 4
  br label %1
1:                                                ; preds = %4, %0
  %2 = load i32, ptr @p, align 4
  %3 = icmp sge i32 %2, 0
  br i1 %3, label %4, label %7
4:                                                ; preds = %1
  %5 = load i32, ptr @p, align 4
  %6 = sub i32 %5, 1
  store i32 %6, ptr @p, align 4
  br label %1
7:                                                ; preds = %1
  br label %8
8:                                                ; preds = %11, %7
  %9 = load i64, ptr @g_24, align 8
  %10 = icmp ule i64 %9, 1
  br i1 %10, label %11, label %24
11:                                               ; preds = %8
  %12 = load i32, ptr @p, align 4
  %13 = trunc i32 %12 to i16
  %14 = call i16 @safe_rshift_func_uint16_t_u_s(i16 %13, i32 12)
  %15 = trunc i16 %14 to i8
  %16 = load i64, ptr @g_24, align 8
  %17 = trunc i64 %16 to i8
  %18 = call i8 @safe_mul_func_int8_t_s_s(i8 %15, i8 %17)
  %19 = sext i8 %18 to i32
  %20 = load i32, ptr @q, align 4
  %21 = and i32 %20, %19
  store i32 %21, ptr @q, align 4
  %22 = load i64, ptr @g_24, align 8
  %23 = add i64 %22, 1
  store i64 %23, ptr @g_24, align 8
  br label %8
24:                                               ; preds = %8
  ret i16 0
}
define i8 @safe_mul_func_int8_t_s_s(i8 %0, i8 %1) {
  %3 = sext i8 %0 to i32
  %4 = sext i8 %1 to i32
  %5 = mul i32 %3, %4
  %6 = trunc i32 %5 to i8
  ret i8 %6
}
define i16 @safe_rshift_func_uint16_t_u_s(i16 %0, i32 %1) {
  %3 = zext i16 %0 to i32
  %4 = ashr i32 %3, %1
  %5 = trunc i32 %4 to i16
  ret i16 %5
}
