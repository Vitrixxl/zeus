; A list made in a loop: each block's address goes to the next turn through a phi, from an instruction that comes after it. The pass that puts small blocks
; on the stack (and the one that removes those nobody reads) did not see it: all the blocks became one.
@fmt = private constant [7 x i8] c"%d %d\0A\00"
declare i32 @printf(ptr, ...)
declare noalias ptr @malloc(i64)
define i32 @list(i32 %n) noinline {
entry:
  br label %l
l:
  %prev = phi ptr [ null, %entry ], [ %here, %l ]
  %i = phi i32 [ 0, %entry ], [ %j, %l ]
  %a = call ptr @malloc(i64 32)
  %here = getelementptr i8, ptr %a, i64 8
  store i32 %i, ptr %here
  %nx = getelementptr i8, ptr %a, i64 16
  store ptr %prev, ptr %nx
  %j = add i32 %i, 1
  %c = icmp ult i32 %j, %n
  br i1 %c, label %l, label %walk
walk:
  %p = phi ptr [ %here, %l ], [ %q, %walk ]
  %s = phi i32 [ 0, %l ], [ %t, %walk ]
  %v = load i32, ptr %p
  %m = mul i32 %s, 7
  %t = add i32 %m, %v
  %pn = getelementptr i8, ptr %p, i64 8
  %q = load ptr, ptr %pn
  %z = icmp eq ptr %q, null
  br i1 %z, label %o, label %walk
o:
  ret i32 %t
}
; Only the phi around the loop keeps the block.
define i32 @last(i32 %n) noinline {
entry:
  br label %l
l:
  %prev = phi ptr [ null, %entry ], [ %here, %k ]
  %i = phi i32 [ 0, %entry ], [ %j, %k ]
  %s = phi i32 [ 0, %entry ], [ %t, %k ]
  %a = call ptr @malloc(i64 32)
  %here = getelementptr i8, ptr %a, i64 8
  store i32 %i, ptr %here
  %z = icmp eq ptr %prev, null
  br i1 %z, label %k, label %r
r:
  %v = load i32, ptr %prev
  br label %k
k:
  %w = phi i32 [ 100, %l ], [ %v, %r ]
  %m = mul i32 %s, 7
  %t = add i32 %m, %w
  %j = add i32 %i, 1
  %c = icmp ult i32 %j, %n
  br i1 %c, label %l, label %o
o:
  ret i32 %t
}
define i32 @main() {
  %a = call i32 @list(i32 5)
  %b = call i32 @last(i32 6)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b)
  ret i32 0
}
