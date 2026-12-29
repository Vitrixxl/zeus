; An integer of 184 bits read from a constant (bit fields of a 23-byte structure): opt read it through 128 bits and stopped.
@g = internal constant [25 x i8] c"\CE\0C\00\E8\83\FF\D7\03\D8\17&\02\00p\ED\01\00\E8\09\00T\17\00\01\00", align 1
@fmt = private constant [7 x i8] c"%d %d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @main() {
  %x = load i184, ptr @g, align 1
  %a = trunc i184 %x to i32
  %h = lshr i184 %x, 160
  %b = trunc i184 %h to i32
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b)
  ret i32 0
}
