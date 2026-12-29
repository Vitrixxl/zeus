; `while (l >>= 1)` is read as `l > 1`: with what `l` becomes, the old value need not live past the shift. Prints
; 19232 1 57 7.
target triple = "x86_64-pc-linux-gnu"
@.str = private unnamed_addr constant [15 x i8] c"%lu %lu %d %d\0A\00", align 1
define i64 @flip(i64 %0, i32 %1) {
  %3 = add i32 %1, -1
  %4 = zext nneg i32 %3 to i64
  %5 = shl nuw i64 1, %4
  br label %6
6:                                                
  %7 = phi i64 [ 0, %2 ], [ %13, %6 ]
  %8 = phi i64 [ 1, %2 ], [ %15, %6 ]
  %9 = phi i64 [ %5, %2 ], [ %14, %6 ]
  %10 = and i64 %8, %0
  %11 = icmp eq i64 %10, 0
  %12 = select i1 %11, i64 0, i64 %9
  %13 = or i64 %12, %7
  %14 = lshr i64 %9, 1
  %15 = shl i64 %8, 1
  %16 = icmp eq i64 %14, 0
  br i1 %16, label %17, label %6
17:                                               
  ret i64 %13
}
define i32 @digits(i32 %0) {
  br label %2
2:                                                
  %3 = phi i32 [ %0, %1 ], [ %7, %2 ]
  %4 = phi i32 [ 0, %1 ], [ %6, %2 ]
  %5 = urem i32 %3, 10
  %6 = add i32 %4, %5
  %7 = udiv i32 %3, 10
  %8 = icmp ult i32 %3, 10
  br i1 %8, label %9, label %2
9:                                                
  ret i32 %6
}
define i32 @main() {
  %1 = call i64 @flip(i64 1234, i32 16)
  %2 = call i64 @flip(i64 1, i32 1)
  %3 = call i32 @digits(i32 -1)
  %4 = call i32 @digits(i32 7)
  %5 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %1, i64 %2, i32 %3, i32 %4)
  ret i32 0
}
declare i32 @printf(ptr readonly captures(none), ...)
