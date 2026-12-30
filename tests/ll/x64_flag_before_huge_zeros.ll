; The flags that say what the processor can do stay near the code, not with 2.6 GB of zeros that no 32-bit distance crosses: in .data (legal, `newer::prepare`).
@huge = global [2600000000 x i8] zeroinitializer
@fmt = private constant [7 x i8] c"%f %d\0A\00"
declare i32 @printf(ptr, ...)
declare double @llvm.floor.f64(double)
declare i32 @llvm.ctpop.i32(i32)
define i32 @main(i32 %n, ptr %v) {
  store volatile i8 1, ptr @huge
  %x = sitofp i32 %n to double
  %y = fmul double %x, 2.75
  %f = call double @llvm.floor.f64(double %y)
  %m = mul i32 %n, 1234567
  %k = call i32 @llvm.ctpop.i32(i32 %m)
  %r = call i32 (ptr, ...) @printf(ptr @fmt, double %f, i32 %k)
  ret i32 0
}
