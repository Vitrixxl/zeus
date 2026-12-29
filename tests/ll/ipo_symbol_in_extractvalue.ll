; The only thing that names @s is an extractvalue of a constant: it is used all the same. Returns 104.
@s = private constant [3 x i8] c"hi\00", align 1
define i32 @main() {
  %p = extractvalue { ptr, i64 } { ptr @s, i64 2 }, 0
  %c = load i8, ptr %p, align 1
  %r = zext i8 %c to i32
  ret i32 %r
}
