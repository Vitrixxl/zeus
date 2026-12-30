; A private variable that starts at 42 and only ever receives remainders of sums and products of itself is never negative: its remainder is the unsigned one, two instructions less in a chain that everything waits for. LLVM's IPSCCP knows the range of such variables. Prints
; 652307 72296980.
target triple = "x86_64-pc-linux-gnu"
@.str = private unnamed_addr constant [5 x i8] c"%ld \00", align 1
@.str.1 = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1
@next.last = internal unnamed_addr global i64 42, align 8
define i64 @many(i32 %0) {
  %2 = icmp sgt i32 %0, 0
  br i1 %2, label %5, label %3
3:                                                
  %4 = phi i64 [ 0, %1 ], [ %9, %5 ]
  ret i64 %4
5:                                                
  %6 = phi i32 [ %10, %5 ], [ 0, %1 ]
  %7 = phi i64 [ %9, %5 ], [ 0, %1 ]
  %8 = call fastcc i64 @next()
  %9 = add nuw nsw i64 %8, %7
  %10 = add nuw nsw i32 %6, 1
  %11 = icmp eq i32 %10, %0
  br i1 %11, label %3, label %5
}
define internal fastcc range(i64 0, 139968) i64 @next() unnamed_addr {
  %1 = load i64, ptr @next.last, align 8
  %2 = mul nuw nsw i64 %1, 3877
  %3 = add nuw nsw i64 %2, 29573
  %4 = urem i64 %3, 139968
  store i64 %4, ptr @next.last, align 8
  ret i64 %4
}
define i32 @main() {
  %1 = call i64 @many(i32 10)
  %2 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str, i64 %1)
  %3 = call i64 @many(i32 1000)
  %4 = call i32 (ptr, ...) @printf(ptr nonnull dereferenceable(1) @.str.1, i64 %3)
  ret i32 0
}
declare i32 @printf(ptr readonly captures(none), ...)
