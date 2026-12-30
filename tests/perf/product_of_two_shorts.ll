; `(int)a * b` on shorts, `(a * b + 16384) >> 15`, a clamp and a narrowing: every codec (rs-skia 3 %, stb-image 3 %). clang: `pmaddwd` with zeros above one factor,
; `packssdw` that saturates. Zeus multiplied 32-bit lanes with two `pmuludq` and four shuffles, clamped with six operations, and brought the signs down with three
; shifts (legal, `shorts.rs`): 41 instructions a turn, 21 now.
define void @q15(ptr noalias %r, ptr %a, ptr %b, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %p = getelementptr i16, ptr %a, i64 %i
  %q = getelementptr i16, ptr %b, i64 %i
  %x = load <8 x i16>, ptr %p, align 2
  %y = load <8 x i16>, ptr %q, align 2
  %xx = sext <8 x i16> %x to <8 x i32>
  %yy = sext <8 x i16> %y to <8 x i32>
  %m = mul nsw <8 x i32> %xx, %yy
  %s = add nsw <8 x i32> %m, splat (i32 16384)
  %t = ashr <8 x i32> %s, splat (i32 15)
  %h = call <8 x i32> @llvm.smin.v8i32(<8 x i32> %t, <8 x i32> splat (i32 32767))
  %l = call <8 x i32> @llvm.smax.v8i32(<8 x i32> %h, <8 x i32> splat (i32 -32768))
  %z = trunc <8 x i32> %l to <8 x i16>
  %o = getelementptr i16, ptr %r, i64 %i
  store <8 x i16> %z, ptr %o, align 2
  %j = add i64 %i, 8
  %c = icmp ult i64 %j, %n
  br i1 %c, label %loop, label %out
out:
  ret void
}
declare <8 x i32> @llvm.smin.v8i32(<8 x i32>, <8 x i32>)
declare <8 x i32> @llvm.smax.v8i32(<8 x i32>, <8 x i32>)
