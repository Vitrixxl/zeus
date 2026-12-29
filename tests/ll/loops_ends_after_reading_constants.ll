; A loop that ends when two constant strings differ: run at compile time (Dhrystone: one turn). And the same with tables that say how far to go,
; with an index that leaves the table (undefined, but not ours to read), and with a string that is not constant.
@s1 = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, 1'ST STRING\00", align 1
@s2 = private unnamed_addr constant [31 x i8] c"DHRYSTONE PROGRAM, 2'ND STRING\00", align 1
@next = private unnamed_addr constant [8 x i32] [i32 3, i32 6, i32 0, i32 5, i32 7, i32 1, i32 4, i32 2], align 4
@var = global [8 x i32] [i32 3, i32 6, i32 0, i32 5, i32 7, i32 1, i32 4, i32 2], align 4
@fmt = private constant [13 x i8] c"%d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @differ() noinline {
  br label %l
l:
  %c = phi i8 [ undef, %0 ], [ %c1, %l ]
  %i = phi i32 [ 1, %0 ], [ %i1, %l ]
  %x = sext i32 %i to i64
  %p = getelementptr inbounds i8, ptr @s1, i64 %x
  %a = load i8, ptr %p, align 1
  %q = getelementptr inbounds i8, ptr @s2, i64 %x
  %q1 = getelementptr inbounds i8, ptr %q, i64 1
  %b = load i8, ptr %q1, align 1
  %d = icmp ne i8 %a, %b
  %c1 = select i1 %d, i8 65, i8 %c
  %z = zext i1 %d to i32
  %i1 = add nsw i32 %i, %z
  %e = icmp slt i32 %i1, 2
  br i1 %e, label %l, label %o
o:
  %r = sext i8 %c1 to i32
  ret i32 %r
}
define i32 @chain(ptr %count) noinline {
  br label %l
l:
  %i = phi i32 [ 0, %0 ], [ %n, %l ]
  %k = phi i32 [ 0, %0 ], [ %k1, %l ]
  %k1 = add i32 %k, 1
  store i32 %k1, ptr %count
  %x = zext i32 %i to i64
  %p = getelementptr inbounds [4 x i8], ptr @next, i64 %x
  %n = load i32, ptr %p, align 4
  %e = icmp ne i32 %n, 0
  br i1 %e, label %l, label %o
o:
  ret i32 %k1
}
define i32 @changes(ptr %count) noinline {
  br label %l
l:
  %i = phi i32 [ 0, %0 ], [ %n, %l ]
  %k = phi i32 [ 0, %0 ], [ %k1, %l ]
  %k1 = add i32 %k, 1
  store i32 %k1, ptr %count
  %x = zext i32 %i to i64
  %p = getelementptr inbounds [4 x i8], ptr @var, i64 %x
  %n = load i32, ptr %p, align 4
  %e = icmp ne i32 %n, 0
  br i1 %e, label %l, label %o
o:
  ret i32 %k1
}
define i32 @main() {
  %m = alloca i32
  %a = call i32 @differ()
  %b = call i32 @chain(ptr %m)
  %c = call i32 @changes(ptr %m)
  store i32 0, ptr getelementptr (i8, ptr @var, i64 20)
  %d = call i32 @changes(ptr %m)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d)
  ret i32 0
}
