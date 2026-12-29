; x64: to swap registers on an edge, %rbx is used as a scratch without being saved. Built with -march=x86-64-v3, a caller that keeps something
; in %rbx breaks (3mm, sum32). Property: no write to a callee-saved register that the prologue did not save.
target triple = "x86_64-unknown-linux-gnu"
define dso_local i32 @sum32(ptr  %v0, i32 noundef %v1) noinline {
b0:
  %v43 = icmp sgt i32 %v1, 0
  br i1 %v43, label %b6, label %b2
b6:
  %v55 = zext nneg i32 %v1 to i64
  %v59 = icmp ult i32 %v1, 8
  br i1 %v59, label %b8, label %b10
b2:
  %v46 = phi i32 [ 0, %b0 ], [ %v116, %b18 ]
  ret i32 %v46
b3:
  %v52 = phi i64 [ %v117, %b8 ], [ %v56, %b3 ]
  %v48 = phi i32 [ %v118, %b8 ], [ %v27, %b3 ]
  %v24 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v52
  %v25 = load i32, ptr %v24, align 4
  %v27 = add nsw i32 %v25, %v48
  %v56 = add i64 %v52, 1
  %v17 = icmp sgt i64 %v55, %v56
  br i1 %v17, label %b3, label %b18, !prof !0
b8:
  %v117 = phi i64 [ 0, %b6 ], [ %v111, %b14 ]
  %v118 = phi i32 [ 0, %b6 ], [ %v112, %b14 ]
  br label %b3
b10:
  %v62 = icmp ult i32 %v1, 32
  br i1 %v62, label %b15, label %b11
b11:
  %v65 = and i64 %v55, 2147483616
  br label %b12
b12:
  %v73 = phi <8 x i32> [ zeroinitializer, %b11 ], [ %v85, %b12 ]
  %v72 = phi <8 x i32> [ zeroinitializer, %b11 ], [ %v84, %b12 ]
  %v71 = phi <8 x i32> [ zeroinitializer, %b11 ], [ %v83, %b12 ]
  %v70 = phi <8 x i32> [ zeroinitializer, %b11 ], [ %v82, %b12 ]
  %v68 = phi i64 [ 0, %b11 ], [ %v69, %b12 ]
  %v69 = add nuw i64 %v68, 32
  %v74 = getelementptr [4 x i8], ptr %v0, i64 %v68
  %v75 = load <8 x i32>, ptr %v74, align 4
  %v76 = getelementptr i8, ptr %v74, i64 32
  %v77 = load <8 x i32>, ptr %v76, align 4
  %v78 = getelementptr i8, ptr %v74, i64 64
  %v79 = load <8 x i32>, ptr %v78, align 4
  %v80 = getelementptr i8, ptr %v74, i64 96
  %v81 = load <8 x i32>, ptr %v80, align 4
  %v82 = add nsw <8 x i32> %v70, %v75
  %v83 = add nsw <8 x i32> %v71, %v77
  %v84 = add nsw <8 x i32> %v72, %v79
  %v85 = add nsw <8 x i32> %v73, %v81
  %v86 = icmp ne i64 %v65, %v69
  br i1 %v86, label %b12, label %b13
b13:
  %v88 = add <8 x i32> %v82, %v83
  %v89 = add <8 x i32> %v84, %v85
  %v90 = add <8 x i32> %v88, %v89
  %v91 = call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %v90)
  %v92 = sub nsw i64 %v55, %v65
  %v93 = icmp ult i64 %v92, 8
  br i1 %v93, label %b14, label %b15
b14:
  %v111 = phi i64 [ %v65, %b13 ], [ %v98, %b17 ]
  %v112 = phi i32 [ %v91, %b13 ], [ %v109, %b17 ]
  %v114 = icmp ne i64 %v55, %v111
  br i1 %v114, label %b8, label %b18
b15:
  %v95 = phi i64 [ 0, %b10 ], [ %v65, %b13 ]
  %v96 = phi i32 [ 0, %b10 ], [ %v91, %b13 ]
  %v98 = and i64 %v55, 2147483640
  %v99 = insertelement <8 x i32> zeroinitializer, i32 %v96, i32 0
  br label %b16
b16:
  %v103 = phi <8 x i32> [ %v99, %b15 ], [ %v106, %b16 ]
  %v101 = phi i64 [ %v95, %b15 ], [ %v102, %b16 ]
  %v102 = add nuw i64 %v101, 8
  %v104 = getelementptr [4 x i8], ptr %v0, i64 %v101
  %v105 = load <8 x i32>, ptr %v104, align 4
  %v106 = add nsw <8 x i32> %v103, %v105
  %v107 = icmp ne i64 %v98, %v102
  br i1 %v107, label %b16, label %b17
b17:
  %v109 = call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %v106)
  br label %b14
b18:
  %v116 = phi i32 [ %v112, %b14 ], [ %v27, %b3 ]
  br label %b2
}
declare i32 @llvm.vector.reduce.add.v8i32(<8 x i32>)
!0 = !{!"branch_weights", i32 49152, i32 16384}
