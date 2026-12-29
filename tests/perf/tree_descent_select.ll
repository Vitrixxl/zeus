; The descent of std::map::find (std::_Rb_tree::_M_lower_bound). Which child comes next is a coin toss: clang -O3 loads
; `n + 16 + 8 * (key < k)` and picks the result with a cmov, without any branch but the end of the loop. Zeus must do the same.
define ptr @lower_bound(ptr %root, ptr %end, i64 %k) {
entry:
  %e = icmp eq ptr %root, null
  br i1 %e, label %out, label %loop
loop:
  %n = phi ptr [ %root, %entry ], [ %next, %join ]
  %best = phi ptr [ %end, %entry ], [ %b, %join ]
  %kp = getelementptr i8, ptr %n, i64 32
  %key = load i64, ptr %kp, align 8
  %c = icmp ult i64 %key, %k
  br i1 %c, label %right, label %left
right:
  %rp = getelementptr i8, ptr %n, i64 24
  %r = load ptr, ptr %rp, align 8
  br label %join
left:
  %lp = getelementptr i8, ptr %n, i64 16
  %l = load ptr, ptr %lp, align 8
  br label %join
join:
  %next = phi ptr [ %r, %right ], [ %l, %left ]
  %b = phi ptr [ %best, %right ], [ %n, %left ]
  %z = icmp eq ptr %next, null
  br i1 %z, label %out, label %loop
out:
  %res = phi ptr [ %end, %entry ], [ %b, %join ]
  ret ptr %res
}
