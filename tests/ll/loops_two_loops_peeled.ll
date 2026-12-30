; csmith 1340016625, whole-program mode. The first turn of both loops is copied, the second loop first: there, `(a ^ k) ^ k` becomes `a`, a value of the first loop that nothing read out
; of it before, and is not even an operand of something new. The way that leaves from the copy of the first loop's first turn had no value for it.
@fmt = private constant [6 x i8] c"%lld\0A\00"
@stop = global [4 x i32] [i32 0, i32 1, i32 1, i32 0]
declare i32 @printf(ptr, ...)

define i64 @f(ptr %stops, i32 %n, i64 %start, i64 %later, i32 %turns) noinline {
entry:
  br label %one
one:
  %i = phi i32 [ 0, %entry ], [ %n, %next ]
  %a = phi i64 [ 5, %entry ], [ %later, %next ]
  %x = xor i64 %a, -265565752912057414
  %at = getelementptr i32, ptr %stops, i32 %i
  %go = load i32, ptr %at
  %out = icmp eq i32 %go, 0
  br i1 %out, label %between, label %next
next:
  store i32 0, ptr @stop
  %more = icmp ult i32 %i, 1
  br i1 %more, label %one, label %none
none:
  ret i64 -1
between:
  br label %two
two:
  %first = phi i32 [ 1, %between ], [ 0, %two ]
  %b = phi i64 [ %x, %between ], [ %y, %two ]
  %k = phi i32 [ 0, %between ], [ %l, %two ]
  %y = xor i64 %b, -265565752912057414
  %l = add i32 %k, 1
  %again = icmp ult i32 %l, %turns
  br i1 %again, label %two, label %after
after:
  %z = icmp eq i32 %first, 0
  br i1 %z, label %late, label %early
late:
  ret i64 %b
early:
  ret i64 %y
}

define i32 @main() {
  br label %loop
loop:
  %t = phi i32 [ 1, %0 ], [ %u, %loop ]
  %r = call i64 @f(ptr @stop, i32 3, i64 7, i64 77, i32 %t)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %r)
  %from = getelementptr i32, ptr @stop, i32 1
  %q = call i64 @f(ptr %from, i32 2, i64 7, i64 77, i32 %t)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %q)
  %u = add i32 %t, 1
  %c = icmp ult i32 %u, 6
  br i1 %c, label %loop, label %end
end:
  ret i32 0
}
