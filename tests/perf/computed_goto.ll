; The dispatch of an interpreter with computed gotos: each operation must end with its own `movzbl; jmp *table(,%r,8)`, as with clang -O3. Zeus went
; back to one place (`jmp; lea table; nop; movzbl; mov; jmp *%r`), because the address of the table was made again there.
@table = internal constant [3 x ptr] [ptr blockaddress(@run, %inc), ptr blockaddress(@run, %dbl), ptr blockaddress(@run, %end)]
define i64 @run(ptr %code, i64 %x) {
entry:
  br label %next
next:
  %pc = phi ptr [ %code, %entry ], [ %pc1, %inc ], [ %pc1, %dbl ]
  %v = phi i64 [ %x, %entry ], [ %a, %inc ], [ %b, %dbl ]
  %op = load i8, ptr %pc
  %pc1 = getelementptr i8, ptr %pc, i64 1
  %i = zext i8 %op to i64
  %p = getelementptr ptr, ptr @table, i64 %i
  %t = load ptr, ptr %p
  indirectbr ptr %t, [label %inc, label %dbl, label %end]
inc:
  %a = add i64 %v, 1
  br label %next
dbl:
  %b = shl i64 %v, 1
  br label %next
end:
  ret i64 %v
}
