; nest: a loop worth a second version runs straight into another loop that uses its result. Must stay valid (zstd, ZSTD_compress_frameChunk).
target triple = "x86_64-unknown-linux-gnu"
define i64 @f(ptr %p, ptr %q, i64 %n) {
entry:
  br label %sum
sum:
  %i = phi i64 [ 0, %entry ], [ %i1, %sum ]
  %s = phi i32 [ 0, %entry ], [ %s1, %sum ]
  %a = getelementptr i32, ptr %p, i64 %i
  %x = load i32, ptr %a
  %s1 = add i32 %s, %x
  %i1 = add nuw nsw i64 %i, 1
  %c = icmp ult i64 %i1, %n
  br i1 %c, label %sum, label %next
next:
  %j = phi i64 [ 0, %sum ], [ %j1, %next ]
  %t = phi i64 [ 0, %sum ], [ %t1, %next ]
  %b = getelementptr i64, ptr %q, i64 %j
  %y = load volatile i64, ptr %b
  %w = zext i32 %s1 to i64
  %z = xor i64 %y, %w
  %t1 = add i64 %t, %z
  %j1 = add nuw nsw i64 %j, 1
  %d = icmp ult i64 %j1, %n
  br i1 %d, label %next, label %end
end:
  ret i64 %t1
}
