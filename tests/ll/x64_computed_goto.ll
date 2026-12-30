; An interpreter: `goto *table[op]` at the end of each piece, joined behind phis of addresses and of numbers (legal: `jumps.rs`). The number of the operation is read by one
; piece after a call, another table is used by the first jump of `other`, whose jumps must stay as they are.
@fmt = private constant [12 x i8] c"%lld %lld \0A\00"
@code = constant [12 x i8] c"\01\02\03\01\04\02\01\03\04\01\02\00"
@table = internal constant [5 x ptr] [ptr blockaddress(@run, %stop), ptr blockaddress(@run, %inc), ptr blockaddress(@run, %dbl), ptr blockaddress(@run, %num), ptr blockaddress(@run, %num)]
@first = internal constant [2 x ptr] [ptr blockaddress(@other, %a), ptr blockaddress(@other, %b)]
@second = internal constant [2 x ptr] [ptr blockaddress(@other, %b), ptr blockaddress(@other, %stop)]
declare i32 @printf(ptr, ...)
define i64 @mix(i64 %x) noinline {
  %y = mul i64 %x, 2654435761
  %z = lshr i64 %y, 7
  ret i64 %z
}
define i64 @run(ptr %pc, i64 %x) noinline {
entry:
  %o0 = load i8, ptr %pc
  %i0 = zext i8 %o0 to i64
  %n0 = zext i8 %o0 to i32
  %q0 = getelementptr i8, ptr %pc, i64 1
  %e0 = getelementptr [5 x ptr], ptr @table, i64 0, i64 %i0
  %a0 = load ptr, ptr %e0
  br label %go
go:
  %a = phi ptr [ %a0, %entry ], [ %a1, %inc ], [ %a2, %dbl ], [ %a3, %num ]
  %n = phi i32 [ %n0, %entry ], [ %n1, %inc ], [ %n2, %dbl ], [ %n3, %num ]
  %p = phi ptr [ %q0, %entry ], [ %q1, %inc ], [ %q2, %dbl ], [ %q3, %num ]
  %s = phi i64 [ %x, %entry ], [ %s1, %inc ], [ %s2, %dbl ], [ %s3, %num ]
  indirectbr ptr %a, [label %stop, label %inc, label %dbl, label %num]
inc:
  %s1 = add i64 %s, 1
  %o1 = load i8, ptr %p
  %i1 = zext i8 %o1 to i64
  %n1 = zext i8 %o1 to i32
  %q1 = getelementptr i8, ptr %p, i64 1
  %e1 = getelementptr [5 x ptr], ptr @table, i64 0, i64 %i1
  %a1 = load ptr, ptr %e1
  br label %go
dbl:
  %s2 = shl i64 %s, 1
  %o2 = load i8, ptr %p
  %i2 = zext i8 %o2 to i64
  %n2 = zext i8 %o2 to i32
  %q2 = getelementptr i8, ptr %p, i64 1
  %e2 = getelementptr [5 x ptr], ptr @table, i64 0, i64 %i2
  %a2 = load ptr, ptr %e2
  br label %go
num:
  %m = call i64 @mix(i64 %s)
  %w = zext i32 %n to i64
  %s3 = add i64 %m, %w
  %o3 = load i8, ptr %p
  %i3 = zext i8 %o3 to i64
  %n3 = zext i8 %o3 to i32
  %q3 = getelementptr i8, ptr %p, i64 1
  %e3 = getelementptr [5 x ptr], ptr @table, i64 0, i64 %i3
  %a3 = load ptr, ptr %e3
  br label %go
stop:
  %nn = zext i32 %n to i64
  %r = add i64 %s, %nn
  ret i64 %r
}
define i64 @other(i64 %k) noinline {
entry:
  %e0 = getelementptr [2 x ptr], ptr @first, i64 0, i64 %k
  %a0 = load ptr, ptr %e0
  br label %go
go:
  %x = phi ptr [ %a0, %entry ], [ %a1, %a ], [ %a2, %b ]
  %s = phi i64 [ 1, %entry ], [ %s1, %a ], [ %s2, %b ]
  indirectbr ptr %x, [label %a, label %b, label %stop]
a:
  %s1 = mul i64 %s, 5
  %a1 = load ptr, ptr @second
  br label %go
b:
  %s2 = add i64 %s, 7
  %e2 = getelementptr [2 x ptr], ptr @second, i64 0, i64 1
  %a2 = load ptr, ptr %e2
  br label %go
stop:
  ret i64 %s
}
define i32 @main() {
  %a = call i64 @run(ptr @code, i64 41)
  %b = call i64 @other(i64 0)
  %c = call i64 @other(i64 1)
  %d = mul i64 %b, 1000
  %e = add i64 %d, %c
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %a, i64 %e)
  ret i32 0
}
