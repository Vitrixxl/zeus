; `if (x[i] > most) most = x[i];` with -ffast-math: the choice was a branch, only the comparison says that NaN and the sign of zeros do not matter. Prints
; 98 -86.
target triple = "x86_64-pc-linux-gnu"
@x = global [100 x float] zeroinitializer, align 16
@.str = private constant [7 x i8] c"%g %g\0A\00"
define float @most(ptr %x, i64 %n) noinline {
b0:
  %a = load float, ptr %x, align 4
  br label %b1
b1:
  %i = phi i64 [ 1, %b0 ], [ %j, %b1 ]
  %m = phi float [ %a, %b0 ], [ %s, %b1 ]
  %p = getelementptr inbounds [4 x i8], ptr %x, i64 %i
  %v = load float, ptr %p, align 4
  %c = fcmp fast olt float %m, %v
  %s = select i1 %c, float %v, float %m
  %j = add nuw nsw i64 %i, 1
  %d = icmp ult i64 %j, %n
  br i1 %d, label %b1, label %b2
b2:
  ret float %s
}
define float @least(ptr %x, i64 %n) noinline {
b0:
  %a = load float, ptr %x, align 4
  br label %b1
b1:
  %i = phi i64 [ 1, %b0 ], [ %j, %b1 ]
  %m = phi float [ %a, %b0 ], [ %s, %b1 ]
  %p = getelementptr inbounds [4 x i8], ptr %x, i64 %i
  %v = load float, ptr %p, align 4
  %c = fcmp fast oge float %v, %m
  %s = select i1 %c, float %m, float %v
  %j = add nuw nsw i64 %i, 1
  %d = icmp ult i64 %j, %n
  br i1 %d, label %b1, label %b2
b2:
  ret float %s
}
define i32 @main() {
b0:
  br label %b1
b1:
  %i = phi i64 [ 0, %b0 ], [ %j, %b1 ]
  %k = mul i64 %i, 37
  %r = urem i64 %k, 99
  %t = and i64 %i, 1
  %u = icmp eq i64 %t, 0
  %g = sub i64 0, %r
  %h = select i1 %u, i64 %r, i64 %g
  %v = sitofp i64 %h to float
  %p = getelementptr inbounds [4 x i8], ptr @x, i64 %i
  store float %v, ptr %p, align 4
  %j = add nuw nsw i64 %i, 1
  %d = icmp ult i64 %j, 100
  br i1 %d, label %b1, label %b2
b2:
  %a = call float @most(ptr @x, i64 100)
  %b = call float @least(ptr @x, i64 100)
  %e = fpext float %a to double
  %f = fpext float %b to double
  %o = call i32 (ptr, ...) @printf(ptr @.str, double %e, double %f)
  ret i32 0
}
declare i32 @printf(ptr, ...)
