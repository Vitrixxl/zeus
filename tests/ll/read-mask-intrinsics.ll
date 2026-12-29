; cttz.elts and extract.last.active on every mask of 8 lanes, the empty one included. Returns 57.
@m = global i8 0
define i32 @main() {
  br label %l
l:
  %i = phi i32 [ 0, %0 ], [ %n, %l ]
  %h = phi i32 [ 0, %0 ], [ %h4, %l ]
  %t = trunc i32 %i to i8
  store volatile i8 %t, ptr @m
  %b = load volatile i8, ptr @m
  %v = bitcast i8 %b to <8 x i1>
  %a = call i64 @llvm.experimental.cttz.elts.i64.v8i1(<8 x i1> %v, i1 false)
  %a2 = trunc i64 %a to i32
  %w = sext <8 x i1> %v to <8 x i16>
  %c = call i16 @llvm.experimental.cttz.elts.i16.v8i16(<8 x i16> %w, i1 false)
  %c2 = zext i16 %c to i32
  %x = call i32 @llvm.experimental.vector.extract.last.active.v8i32(<8 x i32> <i32 10, i32 11, i32 12, i32 13, i32 14, i32 15, i32 16, i32 17>, <8 x i1> %v, i32 -1)
  %h1 = mul i32 %h, 31
  %h2 = add i32 %h1, %a2
  %h3 = xor i32 %h2, %x
  %h4 = add i32 %h3, %c2
  %n = add i32 %i, 1
  %e = icmp eq i32 %n, 256
  br i1 %e, label %o, label %l
o:
  %s = lshr i32 %h4, 20
  %r = and i32 %s, 127
  ret i32 %r
}
