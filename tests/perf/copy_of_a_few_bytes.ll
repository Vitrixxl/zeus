; 65 million calls to memcpy, memmove and memcmp in the corpus, most of 2 to 16 bytes. Through the C library: a jump through a table, and everything alive goes to a saved register or
; to memory. `__zeus_copy` and `__zeus_compare` (legal, `copies.rs`): in the program, they change rax and the vector registers only (and r11). tinyxml2 5 %, sort-stable 4, md4c 3,
; json-cpp, rs-markdown 2 to 3.
define i64 @append(ptr %to, ptr %from, i64 %n, i64 %x, i64 %y) {
  call void @llvm.memcpy.p0.p0.i64(ptr %to, ptr %from, i64 %n, i1 false)
  %s = add i64 %x, %n
  %t = xor i64 %s, %y
  ret i64 %t
}
declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
