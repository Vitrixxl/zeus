; opt/dce.rs:11: index 4294967295. A value replaced twice, or a dead one kept in use.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@g_24 = external global i64, align 8
define i16 @func_8() {
  store i32 0, ptr poison, align 4
  br label %1
1:                                                ; preds = %4, %0
  %2 = load i32, ptr poison, align 4
  %3 = icmp sge i32 %2, 0
  br i1 %3, label %4, label %7
4:                                                ; preds = %1
  %5 = load i32, ptr poison, align 4
  %6 = sub i32 %5, 1
  store i32 %6, ptr poison, align 4
  br label %1
7:                                                ; preds = %1
  br label %8
8:                                                ; preds = %11, %7
  %9 = load i64, ptr @g_24, align 8
  %10 = icmp ule i64 %9, 1
  br i1 %10, label %11, label %24
11:                                               ; preds = %8
  %12 = load i32, ptr poison, align 4
  %13 = trunc i32 %12 to i16
  %14 = call i16 @safe_rshift_func_uint16_t_u_s(i16 %13, i32 12)
  %15 = trunc i16 %14 to i8
  %16 = load i64, ptr @g_24, align 8
  %17 = trunc i64 %16 to i8
  %18 = call i8 @safe_mul_func_int8_t_s_s(i8 %15, i8 %17)
  %19 = sext i8 %18 to i32
  %20 = load i32, ptr null, align 4
  %21 = and i32 %20, %19
  store i32 %21, ptr null, align 4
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
