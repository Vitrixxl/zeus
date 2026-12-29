; A switch on i128 becomes comparisons: the phi of a target gets one entry per comparison that jumps there. Returns 9.
@v = global i128 7
define i32 @main() {
  %x = load volatile i128, ptr @v
  switch i128 %x, label %d [ i128 1, label %a
    i128 -2, label %d
    i128 7, label %a
    i128 18446744073709551616, label %b ]
a:
  %p = phi i32 [ 9, %0 ], [ 9, %0 ]
  ret i32 %p
b:
  ret i32 2
d:
  ret i32 3
}
