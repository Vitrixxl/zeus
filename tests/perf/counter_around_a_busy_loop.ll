; The counter of an outer loop whose inner loop takes all the registers (ms-yacr2 0.81, himeno, zstd-19: 3 to 5 % of their instructions). It stays in memory:
; clang does `dec [rsp + 8]; jne`, Zeus loaded it, added, stored it again and jumped twice (x64, `spill::in_place`). (The total is needed in a register
; as soon as the next turn begins: it is still loaded and stored.)
define i64 @outer(ptr %p, i64 %n, i64 %m) {
entry:
  br label %row
row:
  %i = phi i64 [ %n, %entry ], [ %i1, %next ]
  %t = phi i64 [ 0, %entry ], [ %t1, %next ]
  %x = load volatile i64, ptr %p
  %t1 = add i64 %t, %x
  br label %cell
cell:
  %j = phi i64 [ 0, %row ], [ %j1, %cell ]
  call void asm sideeffect "", "~{rax},~{rcx},~{rdx},~{rbx},~{rsi},~{r8},~{r9},~{r10},~{r11},~{r12},~{r13},~{r14},~{r15},~{rbp}"()
  %j1 = add i64 %j, 1
  %c = icmp eq i64 %j1, %m
  br i1 %c, label %next, label %cell
next:
  %i1 = add i64 %i, -1
  %d = icmp eq i64 %i1, 0
  br i1 %d, label %out, label %row
out:
  ret i64 %t1
}
