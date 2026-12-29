; The value of a table that the instructions already make (a row of 8-bit choices): `linear` replaced it by itself, and the compilation never ended.
; Found by yarpgen 1567442336, reduced. Reads through null: never called.
define void @test.spec0(i8 %v226, i8 %v51, i1 %v1135) {
b0:
  %v227 = icmp ne i8 %v226, 0
  %v2283 = zext i1 %v227 to i8
  %v1136 = select i1 %v1135, i8 0, i8 1
  %v1138 = icmp ugt i8 %v226, %v1136
  %v1139 = select i1 %v1138, i8 0, i8 1
  %v1142 = icmp ugt i8 %v226, %v1139
  %v1143 = select i1 %v1142, i8 0, i8 1
  %v1146 = icmp ugt i8 %v51, %v1143
  %v1147 = select i1 %v1146, i8 0, i8 %v226
  %v1150 = icmp ugt i8 1, %v1147
  %v1151 = select i1 %v1150, i8 0, i8 %v226
  %v1154 = icmp ugt i8 %v226, %v1151
  %v1155 = select i1 %v1154, i8 0, i8 1
  %v1158 = icmp ugt i8 %v226, %v1155
  %v1159 = select i1 %v1158, i8 0, i8 1
  %v1162 = icmp ugt i8 %v51, %v1159
  %v1163 = select i1 %v1162, i8 0, i8 %v226
  %v1166 = icmp ugt i8 1, %v1163
  %v1167 = select i1 %v1166, i8 0, i8 1
  %v1170 = icmp ugt i8 %v2283, %v1167
  %v1171 = select i1 %v1170, i8 0, i8 %v51
  %v1174 = icmp ugt i8 1, %v1171
  %v1178 = select i1 %v1174, i8 0, i8 %v226
  store i8 %v1178, ptr null, align 1
  ret void
}
@fmt = private constant [4 x i8] c"ok\0A\00"
declare i32 @printf(ptr, ...)
define i32 @main() {
  call i32 (ptr, ...) @printf(ptr @fmt)
  ret i32 0
}
