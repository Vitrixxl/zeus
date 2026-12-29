; `match a.cmp(&b)` of Rust: a switch on llvm.ucmp or llvm.scmp becomes jumps on the comparison itself (the search in a B-tree node compared three times).
; Every way to share targets between the three answers, with phis, on several widths.
@fmt = private constant [6 x i8] c"%llx\0A\00"
@sum = global i64 7
declare i32 @printf(ptr, ...)
define void @note(i64 %x) noinline {
  %s = load i64, ptr @sum
  %m = mul i64 %s, 1000003
  %n = xor i64 %m, %x
  store i64 %n, ptr @sum
  ret void
}
define i64 @f0(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %c i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f1(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %c ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f2(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f3(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f4(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f5(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f6(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f7(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f8(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f9(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f10(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %u i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f11(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f12(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f13(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f14(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %u [ i8 0, label %u i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f15(i8 %x, i8 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i8(i8 %x, i8 %y)
  switch i8 %o, label %a [ i8 0, label %u i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f16(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %c i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f17(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %c ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f18(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f19(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f20(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f21(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f22(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f23(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f24(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f25(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f26(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %u i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f27(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f28(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f29(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f30(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %u [ i8 0, label %u i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f31(i16 %x, i16 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i16(i16 %x, i16 %y)
  switch i8 %o, label %a [ i8 0, label %u i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f32(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %c i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f33(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %c ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f34(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f35(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f36(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f37(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f38(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f39(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f40(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f41(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f42(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %u i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f43(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f44(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f45(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f46(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %u i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f47(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %u i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f48(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %c i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f49(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %c ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f50(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f51(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f52(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f53(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f54(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f55(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f56(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f57(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f58(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %u i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f59(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f60(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f61(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f62(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %u [ i8 0, label %u i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f63(i32 %x, i32 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i32(i32 %x, i32 %y)
  switch i8 %o, label %a [ i8 0, label %u i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f64(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %c i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f65(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %c ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f66(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f67(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f68(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f69(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f70(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f71(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f72(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f73(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f74(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %u i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f75(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f76(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f77(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f78(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %u i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f79(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.ucmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %u i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f80(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %c i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f81(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %c ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
c:
  %pc = phi i64 [ 30, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ], [ %pc, %c ]
  ret i64 %r
}
define i64 @f82(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f83(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f84(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f85(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ], [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f86(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f87(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f88(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %a i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f89(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %a i8 1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ], [ 10, %entry ], [ 10, %entry ]
  br label %end
end:
  %r = phi i64 [ %pa, %a ]
  ret i64 %r
}
define i64 @f90(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %b i8 1, label %u i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f91(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %b i8 1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f92(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f93(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %a i8 1, label %b i8 -1, label %u ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f94(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %u [ i8 0, label %u i8 1, label %b i8 -1, label %a ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
define i64 @f95(i64 %x, i64 %y) noinline {
entry:
  %o = call i8 @llvm.scmp.i8.i64(i64 %x, i64 %y)
  switch i8 %o, label %a [ i8 0, label %u i8 1, label %b ]
a:
  %pa = phi i64 [ 10, %entry ]
  br label %end
b:
  %pb = phi i64 [ 20, %entry ]
  br label %end
u:
  unreachable
end:
  %r = phi i64 [ %pa, %a ], [ %pb, %b ]
  ret i64 %r
}
declare i8 @llvm.scmp.i8.i8(i8, i8)
declare i8 @llvm.ucmp.i8.i16(i16, i16)
declare i8 @llvm.ucmp.i8.i32(i32, i32)
declare i8 @llvm.scmp.i8.i32(i32, i32)
declare i8 @llvm.ucmp.i8.i64(i64, i64)
declare i8 @llvm.scmp.i8.i64(i64, i64)
define i32 @main() {
  %v0 = call i64 @f0(i8 1, i8 2)
  call void @note(i64 %v0)
  %v1 = call i64 @f0(i8 2, i8 2)
  call void @note(i64 %v1)
  %v2 = call i64 @f0(i8 3, i8 2)
  call void @note(i64 %v2)
  %v3 = call i64 @f0(i8 -1, i8 1)
  call void @note(i64 %v3)
  %v4 = call i64 @f0(i8 1, i8 -1)
  call void @note(i64 %v4)
  %v5 = call i64 @f0(i8 -5, i8 -5)
  call void @note(i64 %v5)
  %v6 = call i64 @f1(i8 1, i8 2)
  call void @note(i64 %v6)
  %v7 = call i64 @f1(i8 2, i8 2)
  call void @note(i64 %v7)
  %v8 = call i64 @f1(i8 3, i8 2)
  call void @note(i64 %v8)
  %v9 = call i64 @f1(i8 -1, i8 1)
  call void @note(i64 %v9)
  %v10 = call i64 @f1(i8 1, i8 -1)
  call void @note(i64 %v10)
  %v11 = call i64 @f1(i8 -5, i8 -5)
  call void @note(i64 %v11)
  %v12 = call i64 @f2(i8 1, i8 2)
  call void @note(i64 %v12)
  %v13 = call i64 @f2(i8 2, i8 2)
  call void @note(i64 %v13)
  %v14 = call i64 @f2(i8 3, i8 2)
  call void @note(i64 %v14)
  %v15 = call i64 @f2(i8 -1, i8 1)
  call void @note(i64 %v15)
  %v16 = call i64 @f2(i8 1, i8 -1)
  call void @note(i64 %v16)
  %v17 = call i64 @f2(i8 -5, i8 -5)
  call void @note(i64 %v17)
  %v18 = call i64 @f3(i8 1, i8 2)
  call void @note(i64 %v18)
  %v19 = call i64 @f3(i8 2, i8 2)
  call void @note(i64 %v19)
  %v20 = call i64 @f3(i8 3, i8 2)
  call void @note(i64 %v20)
  %v21 = call i64 @f3(i8 -1, i8 1)
  call void @note(i64 %v21)
  %v22 = call i64 @f3(i8 1, i8 -1)
  call void @note(i64 %v22)
  %v23 = call i64 @f3(i8 -5, i8 -5)
  call void @note(i64 %v23)
  %v24 = call i64 @f4(i8 1, i8 2)
  call void @note(i64 %v24)
  %v25 = call i64 @f4(i8 2, i8 2)
  call void @note(i64 %v25)
  %v26 = call i64 @f4(i8 3, i8 2)
  call void @note(i64 %v26)
  %v27 = call i64 @f4(i8 -1, i8 1)
  call void @note(i64 %v27)
  %v28 = call i64 @f4(i8 1, i8 -1)
  call void @note(i64 %v28)
  %v29 = call i64 @f4(i8 -5, i8 -5)
  call void @note(i64 %v29)
  %v30 = call i64 @f5(i8 1, i8 2)
  call void @note(i64 %v30)
  %v31 = call i64 @f5(i8 2, i8 2)
  call void @note(i64 %v31)
  %v32 = call i64 @f5(i8 3, i8 2)
  call void @note(i64 %v32)
  %v33 = call i64 @f5(i8 -1, i8 1)
  call void @note(i64 %v33)
  %v34 = call i64 @f5(i8 1, i8 -1)
  call void @note(i64 %v34)
  %v35 = call i64 @f5(i8 -5, i8 -5)
  call void @note(i64 %v35)
  %v36 = call i64 @f6(i8 1, i8 2)
  call void @note(i64 %v36)
  %v37 = call i64 @f6(i8 2, i8 2)
  call void @note(i64 %v37)
  %v38 = call i64 @f6(i8 3, i8 2)
  call void @note(i64 %v38)
  %v39 = call i64 @f6(i8 -1, i8 1)
  call void @note(i64 %v39)
  %v40 = call i64 @f6(i8 1, i8 -1)
  call void @note(i64 %v40)
  %v41 = call i64 @f6(i8 -5, i8 -5)
  call void @note(i64 %v41)
  %v42 = call i64 @f7(i8 1, i8 2)
  call void @note(i64 %v42)
  %v43 = call i64 @f7(i8 2, i8 2)
  call void @note(i64 %v43)
  %v44 = call i64 @f7(i8 3, i8 2)
  call void @note(i64 %v44)
  %v45 = call i64 @f7(i8 -1, i8 1)
  call void @note(i64 %v45)
  %v46 = call i64 @f7(i8 1, i8 -1)
  call void @note(i64 %v46)
  %v47 = call i64 @f7(i8 -5, i8 -5)
  call void @note(i64 %v47)
  %v48 = call i64 @f8(i8 1, i8 2)
  call void @note(i64 %v48)
  %v49 = call i64 @f8(i8 2, i8 2)
  call void @note(i64 %v49)
  %v50 = call i64 @f8(i8 3, i8 2)
  call void @note(i64 %v50)
  %v51 = call i64 @f8(i8 -1, i8 1)
  call void @note(i64 %v51)
  %v52 = call i64 @f8(i8 1, i8 -1)
  call void @note(i64 %v52)
  %v53 = call i64 @f8(i8 -5, i8 -5)
  call void @note(i64 %v53)
  %v54 = call i64 @f9(i8 1, i8 2)
  call void @note(i64 %v54)
  %v55 = call i64 @f9(i8 2, i8 2)
  call void @note(i64 %v55)
  %v56 = call i64 @f9(i8 3, i8 2)
  call void @note(i64 %v56)
  %v57 = call i64 @f9(i8 -1, i8 1)
  call void @note(i64 %v57)
  %v58 = call i64 @f9(i8 1, i8 -1)
  call void @note(i64 %v58)
  %v59 = call i64 @f9(i8 -5, i8 -5)
  call void @note(i64 %v59)
  %v60 = call i64 @f10(i8 1, i8 2)
  call void @note(i64 %v60)
  %v61 = call i64 @f10(i8 2, i8 2)
  call void @note(i64 %v61)
  %v62 = call i64 @f10(i8 -1, i8 1)
  call void @note(i64 %v62)
  %v63 = call i64 @f10(i8 -5, i8 -5)
  call void @note(i64 %v63)
  %v64 = call i64 @f11(i8 1, i8 2)
  call void @note(i64 %v64)
  %v65 = call i64 @f11(i8 2, i8 2)
  call void @note(i64 %v65)
  %v66 = call i64 @f11(i8 -1, i8 1)
  call void @note(i64 %v66)
  %v67 = call i64 @f11(i8 -5, i8 -5)
  call void @note(i64 %v67)
  %v68 = call i64 @f12(i8 2, i8 2)
  call void @note(i64 %v68)
  %v69 = call i64 @f12(i8 3, i8 2)
  call void @note(i64 %v69)
  %v70 = call i64 @f12(i8 1, i8 -1)
  call void @note(i64 %v70)
  %v71 = call i64 @f12(i8 -5, i8 -5)
  call void @note(i64 %v71)
  %v72 = call i64 @f13(i8 2, i8 2)
  call void @note(i64 %v72)
  %v73 = call i64 @f13(i8 3, i8 2)
  call void @note(i64 %v73)
  %v74 = call i64 @f13(i8 1, i8 -1)
  call void @note(i64 %v74)
  %v75 = call i64 @f13(i8 -5, i8 -5)
  call void @note(i64 %v75)
  %v76 = call i64 @f14(i8 1, i8 2)
  call void @note(i64 %v76)
  %v77 = call i64 @f14(i8 3, i8 2)
  call void @note(i64 %v77)
  %v78 = call i64 @f14(i8 -1, i8 1)
  call void @note(i64 %v78)
  %v79 = call i64 @f14(i8 1, i8 -1)
  call void @note(i64 %v79)
  %v80 = call i64 @f15(i8 1, i8 2)
  call void @note(i64 %v80)
  %v81 = call i64 @f15(i8 3, i8 2)
  call void @note(i64 %v81)
  %v82 = call i64 @f15(i8 -1, i8 1)
  call void @note(i64 %v82)
  %v83 = call i64 @f15(i8 1, i8 -1)
  call void @note(i64 %v83)
  %v84 = call i64 @f16(i16 1, i16 2)
  call void @note(i64 %v84)
  %v85 = call i64 @f16(i16 2, i16 2)
  call void @note(i64 %v85)
  %v86 = call i64 @f16(i16 3, i16 2)
  call void @note(i64 %v86)
  %v87 = call i64 @f16(i16 -1, i16 1)
  call void @note(i64 %v87)
  %v88 = call i64 @f16(i16 1, i16 -1)
  call void @note(i64 %v88)
  %v89 = call i64 @f16(i16 -5, i16 -5)
  call void @note(i64 %v89)
  %v90 = call i64 @f17(i16 1, i16 2)
  call void @note(i64 %v90)
  %v91 = call i64 @f17(i16 2, i16 2)
  call void @note(i64 %v91)
  %v92 = call i64 @f17(i16 3, i16 2)
  call void @note(i64 %v92)
  %v93 = call i64 @f17(i16 -1, i16 1)
  call void @note(i64 %v93)
  %v94 = call i64 @f17(i16 1, i16 -1)
  call void @note(i64 %v94)
  %v95 = call i64 @f17(i16 -5, i16 -5)
  call void @note(i64 %v95)
  %v96 = call i64 @f18(i16 1, i16 2)
  call void @note(i64 %v96)
  %v97 = call i64 @f18(i16 2, i16 2)
  call void @note(i64 %v97)
  %v98 = call i64 @f18(i16 3, i16 2)
  call void @note(i64 %v98)
  %v99 = call i64 @f18(i16 -1, i16 1)
  call void @note(i64 %v99)
  %v100 = call i64 @f18(i16 1, i16 -1)
  call void @note(i64 %v100)
  %v101 = call i64 @f18(i16 -5, i16 -5)
  call void @note(i64 %v101)
  %v102 = call i64 @f19(i16 1, i16 2)
  call void @note(i64 %v102)
  %v103 = call i64 @f19(i16 2, i16 2)
  call void @note(i64 %v103)
  %v104 = call i64 @f19(i16 3, i16 2)
  call void @note(i64 %v104)
  %v105 = call i64 @f19(i16 -1, i16 1)
  call void @note(i64 %v105)
  %v106 = call i64 @f19(i16 1, i16 -1)
  call void @note(i64 %v106)
  %v107 = call i64 @f19(i16 -5, i16 -5)
  call void @note(i64 %v107)
  %v108 = call i64 @f20(i16 1, i16 2)
  call void @note(i64 %v108)
  %v109 = call i64 @f20(i16 2, i16 2)
  call void @note(i64 %v109)
  %v110 = call i64 @f20(i16 3, i16 2)
  call void @note(i64 %v110)
  %v111 = call i64 @f20(i16 -1, i16 1)
  call void @note(i64 %v111)
  %v112 = call i64 @f20(i16 1, i16 -1)
  call void @note(i64 %v112)
  %v113 = call i64 @f20(i16 -5, i16 -5)
  call void @note(i64 %v113)
  %v114 = call i64 @f21(i16 1, i16 2)
  call void @note(i64 %v114)
  %v115 = call i64 @f21(i16 2, i16 2)
  call void @note(i64 %v115)
  %v116 = call i64 @f21(i16 3, i16 2)
  call void @note(i64 %v116)
  %v117 = call i64 @f21(i16 -1, i16 1)
  call void @note(i64 %v117)
  %v118 = call i64 @f21(i16 1, i16 -1)
  call void @note(i64 %v118)
  %v119 = call i64 @f21(i16 -5, i16 -5)
  call void @note(i64 %v119)
  %v120 = call i64 @f22(i16 1, i16 2)
  call void @note(i64 %v120)
  %v121 = call i64 @f22(i16 2, i16 2)
  call void @note(i64 %v121)
  %v122 = call i64 @f22(i16 3, i16 2)
  call void @note(i64 %v122)
  %v123 = call i64 @f22(i16 -1, i16 1)
  call void @note(i64 %v123)
  %v124 = call i64 @f22(i16 1, i16 -1)
  call void @note(i64 %v124)
  %v125 = call i64 @f22(i16 -5, i16 -5)
  call void @note(i64 %v125)
  %v126 = call i64 @f23(i16 1, i16 2)
  call void @note(i64 %v126)
  %v127 = call i64 @f23(i16 2, i16 2)
  call void @note(i64 %v127)
  %v128 = call i64 @f23(i16 3, i16 2)
  call void @note(i64 %v128)
  %v129 = call i64 @f23(i16 -1, i16 1)
  call void @note(i64 %v129)
  %v130 = call i64 @f23(i16 1, i16 -1)
  call void @note(i64 %v130)
  %v131 = call i64 @f23(i16 -5, i16 -5)
  call void @note(i64 %v131)
  %v132 = call i64 @f24(i16 1, i16 2)
  call void @note(i64 %v132)
  %v133 = call i64 @f24(i16 2, i16 2)
  call void @note(i64 %v133)
  %v134 = call i64 @f24(i16 3, i16 2)
  call void @note(i64 %v134)
  %v135 = call i64 @f24(i16 -1, i16 1)
  call void @note(i64 %v135)
  %v136 = call i64 @f24(i16 1, i16 -1)
  call void @note(i64 %v136)
  %v137 = call i64 @f24(i16 -5, i16 -5)
  call void @note(i64 %v137)
  %v138 = call i64 @f25(i16 1, i16 2)
  call void @note(i64 %v138)
  %v139 = call i64 @f25(i16 2, i16 2)
  call void @note(i64 %v139)
  %v140 = call i64 @f25(i16 3, i16 2)
  call void @note(i64 %v140)
  %v141 = call i64 @f25(i16 -1, i16 1)
  call void @note(i64 %v141)
  %v142 = call i64 @f25(i16 1, i16 -1)
  call void @note(i64 %v142)
  %v143 = call i64 @f25(i16 -5, i16 -5)
  call void @note(i64 %v143)
  %v144 = call i64 @f26(i16 1, i16 2)
  call void @note(i64 %v144)
  %v145 = call i64 @f26(i16 2, i16 2)
  call void @note(i64 %v145)
  %v146 = call i64 @f26(i16 1, i16 -1)
  call void @note(i64 %v146)
  %v147 = call i64 @f26(i16 -5, i16 -5)
  call void @note(i64 %v147)
  %v148 = call i64 @f27(i16 1, i16 2)
  call void @note(i64 %v148)
  %v149 = call i64 @f27(i16 2, i16 2)
  call void @note(i64 %v149)
  %v150 = call i64 @f27(i16 1, i16 -1)
  call void @note(i64 %v150)
  %v151 = call i64 @f27(i16 -5, i16 -5)
  call void @note(i64 %v151)
  %v152 = call i64 @f28(i16 2, i16 2)
  call void @note(i64 %v152)
  %v153 = call i64 @f28(i16 3, i16 2)
  call void @note(i64 %v153)
  %v154 = call i64 @f28(i16 -1, i16 1)
  call void @note(i64 %v154)
  %v155 = call i64 @f28(i16 -5, i16 -5)
  call void @note(i64 %v155)
  %v156 = call i64 @f29(i16 2, i16 2)
  call void @note(i64 %v156)
  %v157 = call i64 @f29(i16 3, i16 2)
  call void @note(i64 %v157)
  %v158 = call i64 @f29(i16 -1, i16 1)
  call void @note(i64 %v158)
  %v159 = call i64 @f29(i16 -5, i16 -5)
  call void @note(i64 %v159)
  %v160 = call i64 @f30(i16 1, i16 2)
  call void @note(i64 %v160)
  %v161 = call i64 @f30(i16 3, i16 2)
  call void @note(i64 %v161)
  %v162 = call i64 @f30(i16 -1, i16 1)
  call void @note(i64 %v162)
  %v163 = call i64 @f30(i16 1, i16 -1)
  call void @note(i64 %v163)
  %v164 = call i64 @f31(i16 1, i16 2)
  call void @note(i64 %v164)
  %v165 = call i64 @f31(i16 3, i16 2)
  call void @note(i64 %v165)
  %v166 = call i64 @f31(i16 -1, i16 1)
  call void @note(i64 %v166)
  %v167 = call i64 @f31(i16 1, i16 -1)
  call void @note(i64 %v167)
  %v168 = call i64 @f32(i32 1, i32 2)
  call void @note(i64 %v168)
  %v169 = call i64 @f32(i32 2, i32 2)
  call void @note(i64 %v169)
  %v170 = call i64 @f32(i32 3, i32 2)
  call void @note(i64 %v170)
  %v171 = call i64 @f32(i32 -1, i32 1)
  call void @note(i64 %v171)
  %v172 = call i64 @f32(i32 1, i32 -1)
  call void @note(i64 %v172)
  %v173 = call i64 @f32(i32 -5, i32 -5)
  call void @note(i64 %v173)
  %v174 = call i64 @f33(i32 1, i32 2)
  call void @note(i64 %v174)
  %v175 = call i64 @f33(i32 2, i32 2)
  call void @note(i64 %v175)
  %v176 = call i64 @f33(i32 3, i32 2)
  call void @note(i64 %v176)
  %v177 = call i64 @f33(i32 -1, i32 1)
  call void @note(i64 %v177)
  %v178 = call i64 @f33(i32 1, i32 -1)
  call void @note(i64 %v178)
  %v179 = call i64 @f33(i32 -5, i32 -5)
  call void @note(i64 %v179)
  %v180 = call i64 @f34(i32 1, i32 2)
  call void @note(i64 %v180)
  %v181 = call i64 @f34(i32 2, i32 2)
  call void @note(i64 %v181)
  %v182 = call i64 @f34(i32 3, i32 2)
  call void @note(i64 %v182)
  %v183 = call i64 @f34(i32 -1, i32 1)
  call void @note(i64 %v183)
  %v184 = call i64 @f34(i32 1, i32 -1)
  call void @note(i64 %v184)
  %v185 = call i64 @f34(i32 -5, i32 -5)
  call void @note(i64 %v185)
  %v186 = call i64 @f35(i32 1, i32 2)
  call void @note(i64 %v186)
  %v187 = call i64 @f35(i32 2, i32 2)
  call void @note(i64 %v187)
  %v188 = call i64 @f35(i32 3, i32 2)
  call void @note(i64 %v188)
  %v189 = call i64 @f35(i32 -1, i32 1)
  call void @note(i64 %v189)
  %v190 = call i64 @f35(i32 1, i32 -1)
  call void @note(i64 %v190)
  %v191 = call i64 @f35(i32 -5, i32 -5)
  call void @note(i64 %v191)
  %v192 = call i64 @f36(i32 1, i32 2)
  call void @note(i64 %v192)
  %v193 = call i64 @f36(i32 2, i32 2)
  call void @note(i64 %v193)
  %v194 = call i64 @f36(i32 3, i32 2)
  call void @note(i64 %v194)
  %v195 = call i64 @f36(i32 -1, i32 1)
  call void @note(i64 %v195)
  %v196 = call i64 @f36(i32 1, i32 -1)
  call void @note(i64 %v196)
  %v197 = call i64 @f36(i32 -5, i32 -5)
  call void @note(i64 %v197)
  %v198 = call i64 @f37(i32 1, i32 2)
  call void @note(i64 %v198)
  %v199 = call i64 @f37(i32 2, i32 2)
  call void @note(i64 %v199)
  %v200 = call i64 @f37(i32 3, i32 2)
  call void @note(i64 %v200)
  %v201 = call i64 @f37(i32 -1, i32 1)
  call void @note(i64 %v201)
  %v202 = call i64 @f37(i32 1, i32 -1)
  call void @note(i64 %v202)
  %v203 = call i64 @f37(i32 -5, i32 -5)
  call void @note(i64 %v203)
  %v204 = call i64 @f38(i32 1, i32 2)
  call void @note(i64 %v204)
  %v205 = call i64 @f38(i32 2, i32 2)
  call void @note(i64 %v205)
  %v206 = call i64 @f38(i32 3, i32 2)
  call void @note(i64 %v206)
  %v207 = call i64 @f38(i32 -1, i32 1)
  call void @note(i64 %v207)
  %v208 = call i64 @f38(i32 1, i32 -1)
  call void @note(i64 %v208)
  %v209 = call i64 @f38(i32 -5, i32 -5)
  call void @note(i64 %v209)
  %v210 = call i64 @f39(i32 1, i32 2)
  call void @note(i64 %v210)
  %v211 = call i64 @f39(i32 2, i32 2)
  call void @note(i64 %v211)
  %v212 = call i64 @f39(i32 3, i32 2)
  call void @note(i64 %v212)
  %v213 = call i64 @f39(i32 -1, i32 1)
  call void @note(i64 %v213)
  %v214 = call i64 @f39(i32 1, i32 -1)
  call void @note(i64 %v214)
  %v215 = call i64 @f39(i32 -5, i32 -5)
  call void @note(i64 %v215)
  %v216 = call i64 @f40(i32 1, i32 2)
  call void @note(i64 %v216)
  %v217 = call i64 @f40(i32 2, i32 2)
  call void @note(i64 %v217)
  %v218 = call i64 @f40(i32 3, i32 2)
  call void @note(i64 %v218)
  %v219 = call i64 @f40(i32 -1, i32 1)
  call void @note(i64 %v219)
  %v220 = call i64 @f40(i32 1, i32 -1)
  call void @note(i64 %v220)
  %v221 = call i64 @f40(i32 -5, i32 -5)
  call void @note(i64 %v221)
  %v222 = call i64 @f41(i32 1, i32 2)
  call void @note(i64 %v222)
  %v223 = call i64 @f41(i32 2, i32 2)
  call void @note(i64 %v223)
  %v224 = call i64 @f41(i32 3, i32 2)
  call void @note(i64 %v224)
  %v225 = call i64 @f41(i32 -1, i32 1)
  call void @note(i64 %v225)
  %v226 = call i64 @f41(i32 1, i32 -1)
  call void @note(i64 %v226)
  %v227 = call i64 @f41(i32 -5, i32 -5)
  call void @note(i64 %v227)
  %v228 = call i64 @f42(i32 1, i32 2)
  call void @note(i64 %v228)
  %v229 = call i64 @f42(i32 2, i32 2)
  call void @note(i64 %v229)
  %v230 = call i64 @f42(i32 1, i32 -1)
  call void @note(i64 %v230)
  %v231 = call i64 @f42(i32 -5, i32 -5)
  call void @note(i64 %v231)
  %v232 = call i64 @f43(i32 1, i32 2)
  call void @note(i64 %v232)
  %v233 = call i64 @f43(i32 2, i32 2)
  call void @note(i64 %v233)
  %v234 = call i64 @f43(i32 1, i32 -1)
  call void @note(i64 %v234)
  %v235 = call i64 @f43(i32 -5, i32 -5)
  call void @note(i64 %v235)
  %v236 = call i64 @f44(i32 2, i32 2)
  call void @note(i64 %v236)
  %v237 = call i64 @f44(i32 3, i32 2)
  call void @note(i64 %v237)
  %v238 = call i64 @f44(i32 -1, i32 1)
  call void @note(i64 %v238)
  %v239 = call i64 @f44(i32 -5, i32 -5)
  call void @note(i64 %v239)
  %v240 = call i64 @f45(i32 2, i32 2)
  call void @note(i64 %v240)
  %v241 = call i64 @f45(i32 3, i32 2)
  call void @note(i64 %v241)
  %v242 = call i64 @f45(i32 -1, i32 1)
  call void @note(i64 %v242)
  %v243 = call i64 @f45(i32 -5, i32 -5)
  call void @note(i64 %v243)
  %v244 = call i64 @f46(i32 1, i32 2)
  call void @note(i64 %v244)
  %v245 = call i64 @f46(i32 3, i32 2)
  call void @note(i64 %v245)
  %v246 = call i64 @f46(i32 -1, i32 1)
  call void @note(i64 %v246)
  %v247 = call i64 @f46(i32 1, i32 -1)
  call void @note(i64 %v247)
  %v248 = call i64 @f47(i32 1, i32 2)
  call void @note(i64 %v248)
  %v249 = call i64 @f47(i32 3, i32 2)
  call void @note(i64 %v249)
  %v250 = call i64 @f47(i32 -1, i32 1)
  call void @note(i64 %v250)
  %v251 = call i64 @f47(i32 1, i32 -1)
  call void @note(i64 %v251)
  %v252 = call i64 @f48(i32 1, i32 2)
  call void @note(i64 %v252)
  %v253 = call i64 @f48(i32 2, i32 2)
  call void @note(i64 %v253)
  %v254 = call i64 @f48(i32 3, i32 2)
  call void @note(i64 %v254)
  %v255 = call i64 @f48(i32 -1, i32 1)
  call void @note(i64 %v255)
  %v256 = call i64 @f48(i32 1, i32 -1)
  call void @note(i64 %v256)
  %v257 = call i64 @f48(i32 -5, i32 -5)
  call void @note(i64 %v257)
  %v258 = call i64 @f49(i32 1, i32 2)
  call void @note(i64 %v258)
  %v259 = call i64 @f49(i32 2, i32 2)
  call void @note(i64 %v259)
  %v260 = call i64 @f49(i32 3, i32 2)
  call void @note(i64 %v260)
  %v261 = call i64 @f49(i32 -1, i32 1)
  call void @note(i64 %v261)
  %v262 = call i64 @f49(i32 1, i32 -1)
  call void @note(i64 %v262)
  %v263 = call i64 @f49(i32 -5, i32 -5)
  call void @note(i64 %v263)
  %v264 = call i64 @f50(i32 1, i32 2)
  call void @note(i64 %v264)
  %v265 = call i64 @f50(i32 2, i32 2)
  call void @note(i64 %v265)
  %v266 = call i64 @f50(i32 3, i32 2)
  call void @note(i64 %v266)
  %v267 = call i64 @f50(i32 -1, i32 1)
  call void @note(i64 %v267)
  %v268 = call i64 @f50(i32 1, i32 -1)
  call void @note(i64 %v268)
  %v269 = call i64 @f50(i32 -5, i32 -5)
  call void @note(i64 %v269)
  %v270 = call i64 @f51(i32 1, i32 2)
  call void @note(i64 %v270)
  %v271 = call i64 @f51(i32 2, i32 2)
  call void @note(i64 %v271)
  %v272 = call i64 @f51(i32 3, i32 2)
  call void @note(i64 %v272)
  %v273 = call i64 @f51(i32 -1, i32 1)
  call void @note(i64 %v273)
  %v274 = call i64 @f51(i32 1, i32 -1)
  call void @note(i64 %v274)
  %v275 = call i64 @f51(i32 -5, i32 -5)
  call void @note(i64 %v275)
  %v276 = call i64 @f52(i32 1, i32 2)
  call void @note(i64 %v276)
  %v277 = call i64 @f52(i32 2, i32 2)
  call void @note(i64 %v277)
  %v278 = call i64 @f52(i32 3, i32 2)
  call void @note(i64 %v278)
  %v279 = call i64 @f52(i32 -1, i32 1)
  call void @note(i64 %v279)
  %v280 = call i64 @f52(i32 1, i32 -1)
  call void @note(i64 %v280)
  %v281 = call i64 @f52(i32 -5, i32 -5)
  call void @note(i64 %v281)
  %v282 = call i64 @f53(i32 1, i32 2)
  call void @note(i64 %v282)
  %v283 = call i64 @f53(i32 2, i32 2)
  call void @note(i64 %v283)
  %v284 = call i64 @f53(i32 3, i32 2)
  call void @note(i64 %v284)
  %v285 = call i64 @f53(i32 -1, i32 1)
  call void @note(i64 %v285)
  %v286 = call i64 @f53(i32 1, i32 -1)
  call void @note(i64 %v286)
  %v287 = call i64 @f53(i32 -5, i32 -5)
  call void @note(i64 %v287)
  %v288 = call i64 @f54(i32 1, i32 2)
  call void @note(i64 %v288)
  %v289 = call i64 @f54(i32 2, i32 2)
  call void @note(i64 %v289)
  %v290 = call i64 @f54(i32 3, i32 2)
  call void @note(i64 %v290)
  %v291 = call i64 @f54(i32 -1, i32 1)
  call void @note(i64 %v291)
  %v292 = call i64 @f54(i32 1, i32 -1)
  call void @note(i64 %v292)
  %v293 = call i64 @f54(i32 -5, i32 -5)
  call void @note(i64 %v293)
  %v294 = call i64 @f55(i32 1, i32 2)
  call void @note(i64 %v294)
  %v295 = call i64 @f55(i32 2, i32 2)
  call void @note(i64 %v295)
  %v296 = call i64 @f55(i32 3, i32 2)
  call void @note(i64 %v296)
  %v297 = call i64 @f55(i32 -1, i32 1)
  call void @note(i64 %v297)
  %v298 = call i64 @f55(i32 1, i32 -1)
  call void @note(i64 %v298)
  %v299 = call i64 @f55(i32 -5, i32 -5)
  call void @note(i64 %v299)
  %v300 = call i64 @f56(i32 1, i32 2)
  call void @note(i64 %v300)
  %v301 = call i64 @f56(i32 2, i32 2)
  call void @note(i64 %v301)
  %v302 = call i64 @f56(i32 3, i32 2)
  call void @note(i64 %v302)
  %v303 = call i64 @f56(i32 -1, i32 1)
  call void @note(i64 %v303)
  %v304 = call i64 @f56(i32 1, i32 -1)
  call void @note(i64 %v304)
  %v305 = call i64 @f56(i32 -5, i32 -5)
  call void @note(i64 %v305)
  %v306 = call i64 @f57(i32 1, i32 2)
  call void @note(i64 %v306)
  %v307 = call i64 @f57(i32 2, i32 2)
  call void @note(i64 %v307)
  %v308 = call i64 @f57(i32 3, i32 2)
  call void @note(i64 %v308)
  %v309 = call i64 @f57(i32 -1, i32 1)
  call void @note(i64 %v309)
  %v310 = call i64 @f57(i32 1, i32 -1)
  call void @note(i64 %v310)
  %v311 = call i64 @f57(i32 -5, i32 -5)
  call void @note(i64 %v311)
  %v312 = call i64 @f58(i32 1, i32 2)
  call void @note(i64 %v312)
  %v313 = call i64 @f58(i32 2, i32 2)
  call void @note(i64 %v313)
  %v314 = call i64 @f58(i32 -1, i32 1)
  call void @note(i64 %v314)
  %v315 = call i64 @f58(i32 -5, i32 -5)
  call void @note(i64 %v315)
  %v316 = call i64 @f59(i32 1, i32 2)
  call void @note(i64 %v316)
  %v317 = call i64 @f59(i32 2, i32 2)
  call void @note(i64 %v317)
  %v318 = call i64 @f59(i32 -1, i32 1)
  call void @note(i64 %v318)
  %v319 = call i64 @f59(i32 -5, i32 -5)
  call void @note(i64 %v319)
  %v320 = call i64 @f60(i32 2, i32 2)
  call void @note(i64 %v320)
  %v321 = call i64 @f60(i32 3, i32 2)
  call void @note(i64 %v321)
  %v322 = call i64 @f60(i32 1, i32 -1)
  call void @note(i64 %v322)
  %v323 = call i64 @f60(i32 -5, i32 -5)
  call void @note(i64 %v323)
  %v324 = call i64 @f61(i32 2, i32 2)
  call void @note(i64 %v324)
  %v325 = call i64 @f61(i32 3, i32 2)
  call void @note(i64 %v325)
  %v326 = call i64 @f61(i32 1, i32 -1)
  call void @note(i64 %v326)
  %v327 = call i64 @f61(i32 -5, i32 -5)
  call void @note(i64 %v327)
  %v328 = call i64 @f62(i32 1, i32 2)
  call void @note(i64 %v328)
  %v329 = call i64 @f62(i32 3, i32 2)
  call void @note(i64 %v329)
  %v330 = call i64 @f62(i32 -1, i32 1)
  call void @note(i64 %v330)
  %v331 = call i64 @f62(i32 1, i32 -1)
  call void @note(i64 %v331)
  %v332 = call i64 @f63(i32 1, i32 2)
  call void @note(i64 %v332)
  %v333 = call i64 @f63(i32 3, i32 2)
  call void @note(i64 %v333)
  %v334 = call i64 @f63(i32 -1, i32 1)
  call void @note(i64 %v334)
  %v335 = call i64 @f63(i32 1, i32 -1)
  call void @note(i64 %v335)
  %v336 = call i64 @f64(i64 1, i64 2)
  call void @note(i64 %v336)
  %v337 = call i64 @f64(i64 2, i64 2)
  call void @note(i64 %v337)
  %v338 = call i64 @f64(i64 3, i64 2)
  call void @note(i64 %v338)
  %v339 = call i64 @f64(i64 -1, i64 1)
  call void @note(i64 %v339)
  %v340 = call i64 @f64(i64 1, i64 -1)
  call void @note(i64 %v340)
  %v341 = call i64 @f64(i64 -5, i64 -5)
  call void @note(i64 %v341)
  %v342 = call i64 @f65(i64 1, i64 2)
  call void @note(i64 %v342)
  %v343 = call i64 @f65(i64 2, i64 2)
  call void @note(i64 %v343)
  %v344 = call i64 @f65(i64 3, i64 2)
  call void @note(i64 %v344)
  %v345 = call i64 @f65(i64 -1, i64 1)
  call void @note(i64 %v345)
  %v346 = call i64 @f65(i64 1, i64 -1)
  call void @note(i64 %v346)
  %v347 = call i64 @f65(i64 -5, i64 -5)
  call void @note(i64 %v347)
  %v348 = call i64 @f66(i64 1, i64 2)
  call void @note(i64 %v348)
  %v349 = call i64 @f66(i64 2, i64 2)
  call void @note(i64 %v349)
  %v350 = call i64 @f66(i64 3, i64 2)
  call void @note(i64 %v350)
  %v351 = call i64 @f66(i64 -1, i64 1)
  call void @note(i64 %v351)
  %v352 = call i64 @f66(i64 1, i64 -1)
  call void @note(i64 %v352)
  %v353 = call i64 @f66(i64 -5, i64 -5)
  call void @note(i64 %v353)
  %v354 = call i64 @f67(i64 1, i64 2)
  call void @note(i64 %v354)
  %v355 = call i64 @f67(i64 2, i64 2)
  call void @note(i64 %v355)
  %v356 = call i64 @f67(i64 3, i64 2)
  call void @note(i64 %v356)
  %v357 = call i64 @f67(i64 -1, i64 1)
  call void @note(i64 %v357)
  %v358 = call i64 @f67(i64 1, i64 -1)
  call void @note(i64 %v358)
  %v359 = call i64 @f67(i64 -5, i64 -5)
  call void @note(i64 %v359)
  %v360 = call i64 @f68(i64 1, i64 2)
  call void @note(i64 %v360)
  %v361 = call i64 @f68(i64 2, i64 2)
  call void @note(i64 %v361)
  %v362 = call i64 @f68(i64 3, i64 2)
  call void @note(i64 %v362)
  %v363 = call i64 @f68(i64 -1, i64 1)
  call void @note(i64 %v363)
  %v364 = call i64 @f68(i64 1, i64 -1)
  call void @note(i64 %v364)
  %v365 = call i64 @f68(i64 -5, i64 -5)
  call void @note(i64 %v365)
  %v366 = call i64 @f69(i64 1, i64 2)
  call void @note(i64 %v366)
  %v367 = call i64 @f69(i64 2, i64 2)
  call void @note(i64 %v367)
  %v368 = call i64 @f69(i64 3, i64 2)
  call void @note(i64 %v368)
  %v369 = call i64 @f69(i64 -1, i64 1)
  call void @note(i64 %v369)
  %v370 = call i64 @f69(i64 1, i64 -1)
  call void @note(i64 %v370)
  %v371 = call i64 @f69(i64 -5, i64 -5)
  call void @note(i64 %v371)
  %v372 = call i64 @f70(i64 1, i64 2)
  call void @note(i64 %v372)
  %v373 = call i64 @f70(i64 2, i64 2)
  call void @note(i64 %v373)
  %v374 = call i64 @f70(i64 3, i64 2)
  call void @note(i64 %v374)
  %v375 = call i64 @f70(i64 -1, i64 1)
  call void @note(i64 %v375)
  %v376 = call i64 @f70(i64 1, i64 -1)
  call void @note(i64 %v376)
  %v377 = call i64 @f70(i64 -5, i64 -5)
  call void @note(i64 %v377)
  %v378 = call i64 @f71(i64 1, i64 2)
  call void @note(i64 %v378)
  %v379 = call i64 @f71(i64 2, i64 2)
  call void @note(i64 %v379)
  %v380 = call i64 @f71(i64 3, i64 2)
  call void @note(i64 %v380)
  %v381 = call i64 @f71(i64 -1, i64 1)
  call void @note(i64 %v381)
  %v382 = call i64 @f71(i64 1, i64 -1)
  call void @note(i64 %v382)
  %v383 = call i64 @f71(i64 -5, i64 -5)
  call void @note(i64 %v383)
  %v384 = call i64 @f72(i64 1, i64 2)
  call void @note(i64 %v384)
  %v385 = call i64 @f72(i64 2, i64 2)
  call void @note(i64 %v385)
  %v386 = call i64 @f72(i64 3, i64 2)
  call void @note(i64 %v386)
  %v387 = call i64 @f72(i64 -1, i64 1)
  call void @note(i64 %v387)
  %v388 = call i64 @f72(i64 1, i64 -1)
  call void @note(i64 %v388)
  %v389 = call i64 @f72(i64 -5, i64 -5)
  call void @note(i64 %v389)
  %v390 = call i64 @f73(i64 1, i64 2)
  call void @note(i64 %v390)
  %v391 = call i64 @f73(i64 2, i64 2)
  call void @note(i64 %v391)
  %v392 = call i64 @f73(i64 3, i64 2)
  call void @note(i64 %v392)
  %v393 = call i64 @f73(i64 -1, i64 1)
  call void @note(i64 %v393)
  %v394 = call i64 @f73(i64 1, i64 -1)
  call void @note(i64 %v394)
  %v395 = call i64 @f73(i64 -5, i64 -5)
  call void @note(i64 %v395)
  %v396 = call i64 @f74(i64 1, i64 2)
  call void @note(i64 %v396)
  %v397 = call i64 @f74(i64 2, i64 2)
  call void @note(i64 %v397)
  %v398 = call i64 @f74(i64 1, i64 -1)
  call void @note(i64 %v398)
  %v399 = call i64 @f74(i64 -5, i64 -5)
  call void @note(i64 %v399)
  %v400 = call i64 @f75(i64 1, i64 2)
  call void @note(i64 %v400)
  %v401 = call i64 @f75(i64 2, i64 2)
  call void @note(i64 %v401)
  %v402 = call i64 @f75(i64 1, i64 -1)
  call void @note(i64 %v402)
  %v403 = call i64 @f75(i64 -5, i64 -5)
  call void @note(i64 %v403)
  %v404 = call i64 @f76(i64 2, i64 2)
  call void @note(i64 %v404)
  %v405 = call i64 @f76(i64 3, i64 2)
  call void @note(i64 %v405)
  %v406 = call i64 @f76(i64 -1, i64 1)
  call void @note(i64 %v406)
  %v407 = call i64 @f76(i64 -5, i64 -5)
  call void @note(i64 %v407)
  %v408 = call i64 @f77(i64 2, i64 2)
  call void @note(i64 %v408)
  %v409 = call i64 @f77(i64 3, i64 2)
  call void @note(i64 %v409)
  %v410 = call i64 @f77(i64 -1, i64 1)
  call void @note(i64 %v410)
  %v411 = call i64 @f77(i64 -5, i64 -5)
  call void @note(i64 %v411)
  %v412 = call i64 @f78(i64 1, i64 2)
  call void @note(i64 %v412)
  %v413 = call i64 @f78(i64 3, i64 2)
  call void @note(i64 %v413)
  %v414 = call i64 @f78(i64 -1, i64 1)
  call void @note(i64 %v414)
  %v415 = call i64 @f78(i64 1, i64 -1)
  call void @note(i64 %v415)
  %v416 = call i64 @f79(i64 1, i64 2)
  call void @note(i64 %v416)
  %v417 = call i64 @f79(i64 3, i64 2)
  call void @note(i64 %v417)
  %v418 = call i64 @f79(i64 -1, i64 1)
  call void @note(i64 %v418)
  %v419 = call i64 @f79(i64 1, i64 -1)
  call void @note(i64 %v419)
  %v420 = call i64 @f80(i64 1, i64 2)
  call void @note(i64 %v420)
  %v421 = call i64 @f80(i64 2, i64 2)
  call void @note(i64 %v421)
  %v422 = call i64 @f80(i64 3, i64 2)
  call void @note(i64 %v422)
  %v423 = call i64 @f80(i64 -1, i64 1)
  call void @note(i64 %v423)
  %v424 = call i64 @f80(i64 1, i64 -1)
  call void @note(i64 %v424)
  %v425 = call i64 @f80(i64 -5, i64 -5)
  call void @note(i64 %v425)
  %v426 = call i64 @f81(i64 1, i64 2)
  call void @note(i64 %v426)
  %v427 = call i64 @f81(i64 2, i64 2)
  call void @note(i64 %v427)
  %v428 = call i64 @f81(i64 3, i64 2)
  call void @note(i64 %v428)
  %v429 = call i64 @f81(i64 -1, i64 1)
  call void @note(i64 %v429)
  %v430 = call i64 @f81(i64 1, i64 -1)
  call void @note(i64 %v430)
  %v431 = call i64 @f81(i64 -5, i64 -5)
  call void @note(i64 %v431)
  %v432 = call i64 @f82(i64 1, i64 2)
  call void @note(i64 %v432)
  %v433 = call i64 @f82(i64 2, i64 2)
  call void @note(i64 %v433)
  %v434 = call i64 @f82(i64 3, i64 2)
  call void @note(i64 %v434)
  %v435 = call i64 @f82(i64 -1, i64 1)
  call void @note(i64 %v435)
  %v436 = call i64 @f82(i64 1, i64 -1)
  call void @note(i64 %v436)
  %v437 = call i64 @f82(i64 -5, i64 -5)
  call void @note(i64 %v437)
  %v438 = call i64 @f83(i64 1, i64 2)
  call void @note(i64 %v438)
  %v439 = call i64 @f83(i64 2, i64 2)
  call void @note(i64 %v439)
  %v440 = call i64 @f83(i64 3, i64 2)
  call void @note(i64 %v440)
  %v441 = call i64 @f83(i64 -1, i64 1)
  call void @note(i64 %v441)
  %v442 = call i64 @f83(i64 1, i64 -1)
  call void @note(i64 %v442)
  %v443 = call i64 @f83(i64 -5, i64 -5)
  call void @note(i64 %v443)
  %v444 = call i64 @f84(i64 1, i64 2)
  call void @note(i64 %v444)
  %v445 = call i64 @f84(i64 2, i64 2)
  call void @note(i64 %v445)
  %v446 = call i64 @f84(i64 3, i64 2)
  call void @note(i64 %v446)
  %v447 = call i64 @f84(i64 -1, i64 1)
  call void @note(i64 %v447)
  %v448 = call i64 @f84(i64 1, i64 -1)
  call void @note(i64 %v448)
  %v449 = call i64 @f84(i64 -5, i64 -5)
  call void @note(i64 %v449)
  %v450 = call i64 @f85(i64 1, i64 2)
  call void @note(i64 %v450)
  %v451 = call i64 @f85(i64 2, i64 2)
  call void @note(i64 %v451)
  %v452 = call i64 @f85(i64 3, i64 2)
  call void @note(i64 %v452)
  %v453 = call i64 @f85(i64 -1, i64 1)
  call void @note(i64 %v453)
  %v454 = call i64 @f85(i64 1, i64 -1)
  call void @note(i64 %v454)
  %v455 = call i64 @f85(i64 -5, i64 -5)
  call void @note(i64 %v455)
  %v456 = call i64 @f86(i64 1, i64 2)
  call void @note(i64 %v456)
  %v457 = call i64 @f86(i64 2, i64 2)
  call void @note(i64 %v457)
  %v458 = call i64 @f86(i64 3, i64 2)
  call void @note(i64 %v458)
  %v459 = call i64 @f86(i64 -1, i64 1)
  call void @note(i64 %v459)
  %v460 = call i64 @f86(i64 1, i64 -1)
  call void @note(i64 %v460)
  %v461 = call i64 @f86(i64 -5, i64 -5)
  call void @note(i64 %v461)
  %v462 = call i64 @f87(i64 1, i64 2)
  call void @note(i64 %v462)
  %v463 = call i64 @f87(i64 2, i64 2)
  call void @note(i64 %v463)
  %v464 = call i64 @f87(i64 3, i64 2)
  call void @note(i64 %v464)
  %v465 = call i64 @f87(i64 -1, i64 1)
  call void @note(i64 %v465)
  %v466 = call i64 @f87(i64 1, i64 -1)
  call void @note(i64 %v466)
  %v467 = call i64 @f87(i64 -5, i64 -5)
  call void @note(i64 %v467)
  %v468 = call i64 @f88(i64 1, i64 2)
  call void @note(i64 %v468)
  %v469 = call i64 @f88(i64 2, i64 2)
  call void @note(i64 %v469)
  %v470 = call i64 @f88(i64 3, i64 2)
  call void @note(i64 %v470)
  %v471 = call i64 @f88(i64 -1, i64 1)
  call void @note(i64 %v471)
  %v472 = call i64 @f88(i64 1, i64 -1)
  call void @note(i64 %v472)
  %v473 = call i64 @f88(i64 -5, i64 -5)
  call void @note(i64 %v473)
  %v474 = call i64 @f89(i64 1, i64 2)
  call void @note(i64 %v474)
  %v475 = call i64 @f89(i64 2, i64 2)
  call void @note(i64 %v475)
  %v476 = call i64 @f89(i64 3, i64 2)
  call void @note(i64 %v476)
  %v477 = call i64 @f89(i64 -1, i64 1)
  call void @note(i64 %v477)
  %v478 = call i64 @f89(i64 1, i64 -1)
  call void @note(i64 %v478)
  %v479 = call i64 @f89(i64 -5, i64 -5)
  call void @note(i64 %v479)
  %v480 = call i64 @f90(i64 1, i64 2)
  call void @note(i64 %v480)
  %v481 = call i64 @f90(i64 2, i64 2)
  call void @note(i64 %v481)
  %v482 = call i64 @f90(i64 -1, i64 1)
  call void @note(i64 %v482)
  %v483 = call i64 @f90(i64 -5, i64 -5)
  call void @note(i64 %v483)
  %v484 = call i64 @f91(i64 1, i64 2)
  call void @note(i64 %v484)
  %v485 = call i64 @f91(i64 2, i64 2)
  call void @note(i64 %v485)
  %v486 = call i64 @f91(i64 -1, i64 1)
  call void @note(i64 %v486)
  %v487 = call i64 @f91(i64 -5, i64 -5)
  call void @note(i64 %v487)
  %v488 = call i64 @f92(i64 2, i64 2)
  call void @note(i64 %v488)
  %v489 = call i64 @f92(i64 3, i64 2)
  call void @note(i64 %v489)
  %v490 = call i64 @f92(i64 1, i64 -1)
  call void @note(i64 %v490)
  %v491 = call i64 @f92(i64 -5, i64 -5)
  call void @note(i64 %v491)
  %v492 = call i64 @f93(i64 2, i64 2)
  call void @note(i64 %v492)
  %v493 = call i64 @f93(i64 3, i64 2)
  call void @note(i64 %v493)
  %v494 = call i64 @f93(i64 1, i64 -1)
  call void @note(i64 %v494)
  %v495 = call i64 @f93(i64 -5, i64 -5)
  call void @note(i64 %v495)
  %v496 = call i64 @f94(i64 1, i64 2)
  call void @note(i64 %v496)
  %v497 = call i64 @f94(i64 3, i64 2)
  call void @note(i64 %v497)
  %v498 = call i64 @f94(i64 -1, i64 1)
  call void @note(i64 %v498)
  %v499 = call i64 @f94(i64 1, i64 -1)
  call void @note(i64 %v499)
  %v500 = call i64 @f95(i64 1, i64 2)
  call void @note(i64 %v500)
  %v501 = call i64 @f95(i64 3, i64 2)
  call void @note(i64 %v501)
  %v502 = call i64 @f95(i64 -1, i64 1)
  call void @note(i64 %v502)
  %v503 = call i64 @f95(i64 1, i64 -1)
  call void @note(i64 %v503)
  %s = load i64, ptr @sum
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %s)
  ret i32 0
}
