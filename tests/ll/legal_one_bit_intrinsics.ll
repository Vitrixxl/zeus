; Integer intrinsics on i1 have no instruction: they are plain logic. Returns 119.
declare i1 @llvm.ctpop.i1(i1)
declare i1 @llvm.ctlz.i1(i1, i1)
declare i1 @llvm.umin.i1(i1, i1)
declare i1 @llvm.smin.i1(i1, i1)
declare i1 @llvm.usub.sat.i1(i1, i1)
declare i1 @llvm.sadd.sat.i1(i1, i1)
declare i1 @llvm.fshr.i1(i1, i1, i1)

define internal i32 @bits(i1 %a, i1 %b) noinline {
  %r0 = call i1 @llvm.ctpop.i1(i1 %a)
  %r1 = call i1 @llvm.ctlz.i1(i1 %b, i1 false)
  %r2 = call i1 @llvm.umin.i1(i1 %a, i1 %a)
  %r3 = call i1 @llvm.smin.i1(i1 %b, i1 %b)
  %r4 = call i1 @llvm.usub.sat.i1(i1 %a, i1 %b)
  %r5 = call i1 @llvm.sadd.sat.i1(i1 %a, i1 %a)
  %r6 = call i1 @llvm.fshr.i1(i1 %b, i1 %a, i1 %b)
  %x0 = zext i1 %r0 to i32
  %x1 = select i1 %r1, i32 2, i32 0
  %x2 = select i1 %r2, i32 4, i32 0
  %x3 = select i1 %r3, i32 8, i32 0
  %x4 = select i1 %r4, i32 16, i32 0
  %x5 = select i1 %r5, i32 32, i32 0
  %x6 = select i1 %r6, i32 64, i32 0
  %s1 = or i32 %x0, %x1
  %s2 = or i32 %s1, %x2
  %s3 = or i32 %s2, %x3
  %s4 = or i32 %s3, %x4
  %s5 = or i32 %s4, %x5
  %s6 = or i32 %s5, %x6
  ret i32 %s6
}

define i32 @main() {
  %r = call i32 @bits(i1 true, i1 false)
  ret i32 %r
}
