; The children of a quadtree by direction (ms-perimeter): two switches lead to the same four blocks, each reads one field of the same node. One read, of a field chosen by a table;
; the paths where the direction is none of the four read nothing. `last` has a default of its own.
@fmt = private constant [6 x i8] c"%lld\0A\00"
@node = global [6 x i64] [i64 10, i64 20, i64 30, i64 40, i64 50, i64 60]
declare i32 @printf(ptr, ...)

define i64 @child(ptr %n, i32 %d, i1 %other) noinline {
  br i1 %other, label %one, label %two
one:
  switch i32 %d, label %none [ i32 0, label %a  i32 1, label %b  i32 3, label %d1  i32 2, label %c ]
two:
  switch i32 %d, label %none [ i32 0, label %d1  i32 1, label %c  i32 3, label %a  i32 2, label %b ]
a:
  %pa = getelementptr inbounds i8, ptr %n, i64 16
  %xa = load i64, ptr %pa
  br label %join
b:
  %xb = load i64, ptr %n
  br label %join
c:
  %pc = getelementptr inbounds i8, ptr %n, i64 32
  %xc = load i64, ptr %pc
  br label %join
d1:
  %pd = getelementptr inbounds i8, ptr %n, i64 24
  %xd = load i64, ptr %pd
  br label %join
join:
  %x = phi i64 [ %xa, %a ], [ %xb, %b ], [ %xc, %c ], [ %xd, %d1 ]
  ret i64 %x
none:
  ret i64 -1
}

; Something is written before the read in one of the blocks: they stay.
define i64 @written(ptr %n, i32 %d) noinline {
  switch i32 %d, label %none [ i32 0, label %a  i32 1, label %b  i32 2, label %c ]
a:
  %pa = getelementptr inbounds i8, ptr %n, i64 16
  store i64 7, ptr %pa
  %xa = load i64, ptr %pa
  br label %join
b:
  %xb = load i64, ptr %n
  br label %join
c:
  %pc = getelementptr inbounds i8, ptr %n, i64 32
  %xc = load i64, ptr %pc
  store i64 9, ptr %pc
  br label %join
join:
  %x = phi i64 [ %xa, %a ], [ %xb, %b ], [ %xc, %c ]
  ret i64 %x
none:
  ret i64 -1
}

define i64 @on_nothing(i32 %d) noinline {
  switch i32 %d, label %none [ i32 0, label %join  i32 1, label %b  i32 2, label %c ]
none:
  switch i32 undef, label %b [ i32 3, label %c  i32 4, label %b ]
b:
  br label %join
c:
  br label %join
join:
  %x = phi i64 [ 300, %0 ], [ 5, %b ], [ 70000, %c ]
  ret i64 %x
}

define i32 @main() {
  br label %loop
loop:
  %d = phi i32 [ -1, %0 ], [ %e, %loop ]
  %x = call i64 @child(ptr @node, i32 %d, i1 true)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %x)
  %y = call i64 @child(ptr @node, i32 %d, i1 false)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %y)
  %z = call i64 @written(ptr @node, i32 %d)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %z)
  %w = call i64 @written(ptr @node, i32 %d)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %w)
  %in = icmp ult i32 %d, 3
  %k = select i1 %in, i32 %d, i32 0
  %v = call i64 @on_nothing(i32 %k)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %v)
  %e = add i32 %d, 1
  %m = icmp slt i32 %e, 6
  br i1 %m, label %loop, label %end
end:
  ret i32 0
}
