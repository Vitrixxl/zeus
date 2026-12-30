; The partition of `core::slice::sort` (rs-sort, 6 % of its instructions): the comparison chooses an address and is added to a count. clang: `cmp; cmovb; adc`. Zeus made it twice,
; with a `lea` in between that was still written as an addition, which was taken for something that overwrites the flags (x64, `reuse.rs`).
define i64 @step(ptr %from, ptr %a, ptr %b, i64 %pivot, i64 %n) {
  %x = load i64, ptr %from
  %c = icmp ult i64 %x, %pivot
  %b8 = getelementptr i8, ptr %b, i64 -8
  %to = select i1 %c, ptr %a, ptr %b8
  %p = getelementptr i64, ptr %to, i64 %n
  store i64 %x, ptr %p
  %z = zext i1 %c to i64
  %m = add i64 %n, %z
  ret i64 %m
}
