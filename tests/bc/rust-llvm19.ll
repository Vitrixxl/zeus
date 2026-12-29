; ModuleID = 'rust-llvm19.bc'
source_filename = "small.6a163354a825251f-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@_ZN5small4HITS17h9e6d9d8c8b4bc166E = global <{ [4 x i8] }> <{ [4 x i8] c"\03\00\00\00" }>, align 4
@alloc_427cf7da6bbe57bf2fdbddfa3078c1f8 = private unnamed_addr constant <{ [4 x i8] }> <{ [4 x i8] c"zero" }>, align 1
@alloc_63575c3e000160dea70bdb05edf17349 = private unnamed_addr constant <{ [3 x i8] }> <{ [3 x i8] c"one" }>, align 1
@alloc_80d50ed61378d4c0475b14ececaeff7e = private unnamed_addr constant <{ [4 x i8] }> <{ [4 x i8] c"many" }>, align 1
@_ZN5small5NAMES17h0fe6682a61d9a581E = local_unnamed_addr constant <{ ptr, [8 x i8], ptr, [8 x i8], ptr, [8 x i8] }> <{ ptr @alloc_427cf7da6bbe57bf2fdbddfa3078c1f8, [8 x i8] c"\04\00\00\00\00\00\00\00", ptr @alloc_63575c3e000160dea70bdb05edf17349, [8 x i8] c"\03\00\00\00\00\00\00\00", ptr @alloc_80d50ed61378d4c0475b14ececaeff7e, [8 x i8] c"\04\00\00\00\00\00\00\00" }>, align 8

; Function Attrs: mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: read)
define noundef double @area(ptr noalias noundef readonly align 8 captures(none) dereferenceable(16) %s) unnamed_addr #0 {
start:
  %0 = load i32, ptr %s, align 8, !range !3, !noundef !4
  switch i32 %0, label %default.unreachable1 [
    i32 0, label %bb5
    i32 1, label %bb3
    i32 2, label %bb2
  ]

default.unreachable1:                             ; preds = %start
  unreachable

bb3:                                              ; preds = %start
  %1 = getelementptr inbounds i8, ptr %s, i64 8
  %r = load double, ptr %1, align 8, !noundef !4
  %_4 = fmul double %r, 3.250000e+00
  %2 = fmul double %r, %_4
  br label %bb5

bb2:                                              ; preds = %start
  %3 = getelementptr inbounds i8, ptr %s, i64 4
  %w = load float, ptr %3, align 4, !noundef !4
  %4 = getelementptr inbounds i8, ptr %s, i64 8
  %h = load float, ptr %4, align 8, !noundef !4
  %_7 = fmul float %w, %h
  %5 = fpext float %_7 to double
  br label %bb5

bb5:                                              ; preds = %bb2, %bb3, %start
  %_0.sroa.0.0 = phi double [ %5, %bb2 ], [ %2, %bb3 ], [ 0.000000e+00, %start ]
  ret double %_0.sroa.0.0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(none)
define noundef range(i32 0, 129) i32 @wide(i128 noundef %x) unnamed_addr #1 {
start:
  switch i128 %x, label %bb1 [
    i128 0, label %bb5
    i128 5, label %bb3
    i128 1208925819614629174706176, label %bb2
  ]

bb1:                                              ; preds = %start
  %0 = tail call range(i128 0, 129) i128 @llvm.ctlz.i128(i128 %x, i1 false)
  %1 = trunc nuw nsw i128 %0 to i32
  br label %bb5

bb3:                                              ; preds = %start
  br label %bb5

bb2:                                              ; preds = %start
  br label %bb5

bb5:                                              ; preds = %bb2, %bb3, %bb1, %start
  %_0.sroa.0.0 = phi i32 [ %1, %bb1 ], [ 3, %bb2 ], [ 2, %bb3 ], [ 1, %start ]
  ret i32 %_0.sroa.0.0
}

; Function Attrs: nofree norecurse nosync nounwind nonlazybind memory(argmem: read)
define noundef i32 @sum(ptr noalias noundef nonnull readonly align 4 captures(none) %v.0, i64 noundef %v.1) unnamed_addr #2 personality ptr @rust_eh_personality {
start:
  %0 = icmp eq i64 %v.1, 0
  br i1 %0, label %"_ZN91_$LT$core..slice..iter..Iter$LT$T$GT$$u20$as$u20$core..iter..traits..iterator..Iterator$GT$4fold17h38b2687bfaa547afE.exit", label %bb10.i.preheader

bb10.i.preheader:                                 ; preds = %start
  %min.iters.check = icmp ult i64 %v.1, 8
  br i1 %min.iters.check, label %bb10.i.preheader3, label %vector.ph

vector.ph:                                        ; preds = %bb10.i.preheader
  %n.vec = and i64 %v.1, -8
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %vec.phi = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %3, %vector.body ]
  %vec.phi1 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %4, %vector.body ]
  %1 = getelementptr inbounds i32, ptr %v.0, i64 %index
  %2 = getelementptr inbounds i8, ptr %1, i64 16
  %wide.load = load <4 x i32>, ptr %1, align 4
  %wide.load2 = load <4 x i32>, ptr %2, align 4
  %3 = add <4 x i32> %wide.load, %vec.phi
  %4 = add <4 x i32> %wide.load2, %vec.phi1
  %index.next = add nuw i64 %index, 8
  %5 = icmp eq i64 %index.next, %n.vec
  br i1 %5, label %middle.block, label %vector.body, !llvm.loop !5

middle.block:                                     ; preds = %vector.body
  %bin.rdx = add <4 x i32> %4, %3
  %6 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %bin.rdx)
  %cmp.n = icmp eq i64 %n.vec, %v.1
  br i1 %cmp.n, label %"_ZN91_$LT$core..slice..iter..Iter$LT$T$GT$$u20$as$u20$core..iter..traits..iterator..Iterator$GT$4fold17h38b2687bfaa547afE.exit", label %bb10.i.preheader3

bb10.i.preheader3:                                ; preds = %middle.block, %bb10.i.preheader
  %acc.sroa.0.0.i.ph = phi i32 [ 0, %bb10.i.preheader ], [ %6, %middle.block ]
  %i.sroa.0.0.i.ph = phi i64 [ 0, %bb10.i.preheader ], [ %n.vec, %middle.block ]
  br label %bb10.i

bb10.i:                                           ; preds = %bb10.i, %bb10.i.preheader3
  %acc.sroa.0.0.i = phi i32 [ %_0.i.i, %bb10.i ], [ %acc.sroa.0.0.i.ph, %bb10.i.preheader3 ]
  %i.sroa.0.0.i = phi i64 [ %_30.i, %bb10.i ], [ %i.sroa.0.0.i.ph, %bb10.i.preheader3 ]
  %_40.i = getelementptr inbounds i32, ptr %v.0, i64 %i.sroa.0.0.i
  %_40.val.i = load i32, ptr %_40.i, align 4, !noundef !4
  %_0.i.i = add i32 %_40.val.i, %acc.sroa.0.0.i
  %_30.i = add nuw i64 %i.sroa.0.0.i, 1
  %_32.i = icmp eq i64 %_30.i, %v.1
  br i1 %_32.i, label %"_ZN91_$LT$core..slice..iter..Iter$LT$T$GT$$u20$as$u20$core..iter..traits..iterator..Iterator$GT$4fold17h38b2687bfaa547afE.exit", label %bb10.i, !llvm.loop !8

"_ZN91_$LT$core..slice..iter..Iter$LT$T$GT$$u20$as$u20$core..iter..traits..iterator..Iterator$GT$4fold17h38b2687bfaa547afE.exit": ; preds = %bb10.i, %middle.block, %start
  %_0.sroa.0.0.i = phi i32 [ 0, %start ], [ %6, %middle.block ], [ %_0.i.i, %bb10.i ]
  ret i32 %_0.sroa.0.0.i
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(none)
define { i32, i32 } @checked(i32 noundef %a, i32 noundef %b) unnamed_addr #1 {
start:
  %0 = tail call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %a, i32 %b)
  %_8.1 = extractvalue { i32, i1 } %0, 1
  br i1 %_8.1, label %bb1, label %bb4, !prof !9

bb4:                                              ; preds = %start
  %_8.0 = extractvalue { i32, i1 } %0, 0
  %1 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %_8.0, i32 -100)
  %_13.0 = extractvalue { i32, i1 } %1, 0
  %_13.1 = extractvalue { i32, i1 } %1, 1
  %not._13.1 = xor i1 %_13.1, true
  %. = zext i1 %not._13.1 to i32
  br label %bb1

bb1:                                              ; preds = %bb4, %start
  %_0.sroa.4.1 = phi i32 [ %_13.0, %bb4 ], [ undef, %start ]
  %_0.sroa.0.1 = phi i32 [ %., %bb4 ], [ 0, %start ]
  %2 = insertvalue { i32, i32 } poison, i32 %_0.sroa.0.1, 0
  %3 = insertvalue { i32, i32 } %2, i32 %_0.sroa.4.1, 1
  ret { i32, i32 } %3
}

; Function Attrs: mustprogress nofree norecurse nounwind nonlazybind willreturn memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none)
define { ptr, i64 } @hit(i64 noundef %n) unnamed_addr #3 {
start:
  %_4 = trunc i64 %n to i32
  %0 = atomicrmw add ptr @_ZN5small4HITS17h9e6d9d8c8b4bc166E, i32 %_4 seq_cst, align 4
  %_6 = urem i64 %n, 3
  %1 = getelementptr inbounds { ptr, i64 }, ptr @_ZN5small5NAMES17h0fe6682a61d9a581E, i64 %_6
  %_0.0 = load ptr, ptr %1, align 8, !nonnull !4, !align !10, !noundef !4
  %2 = getelementptr inbounds i8, ptr %1, i64 8
  %_0.1 = load i64, ptr %2, align 8, !noundef !4
  %3 = insertvalue { ptr, i64 } poison, ptr %_0.0, 0
  %4 = insertvalue { ptr, i64 } %3, i64 %_0.1, 1
  ret { ptr, i64 } %4
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: readwrite)
define void @swap(ptr noalias noundef align 8 captures(none) dereferenceable(16) %a, ptr noalias noundef align 8 captures(none) dereferenceable(16) %b) unnamed_addr #4 personality ptr @rust_eh_personality {
start:
  %a.i.i.i = alloca [16 x i8], align 8
  call void @llvm.lifetime.start.p0(ptr %a.i.i.i)
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %a.i.i.i, ptr noundef nonnull align 8 dereferenceable(16) %a, i64 16, i1 false)
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %a, ptr noundef nonnull align 8 dereferenceable(16) %b, i64 16, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %b, ptr noundef nonnull align 8 dereferenceable(16) %a.i.i.i, i64 16, i1 false)
  call void @llvm.lifetime.end.p0(ptr %a.i.i.i)
  ret void
}

; Function Attrs: nonlazybind
declare i32 @rust_eh_personality(...) unnamed_addr #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #6

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ctlz.i128(i128, i1 immarg) #7

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32) #8

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #8

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #6

attributes #0 = { mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: read) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #1 = { mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(none) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #2 = { nofree norecurse nosync nounwind nonlazybind memory(argmem: read) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #3 = { mustprogress nofree norecurse nounwind nonlazybind willreturn memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #4 = { mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: readwrite) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #5 = { nonlazybind "target-cpu"="x86-64" }
attributes #6 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #7 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.module.flags = !{!0, !1}
!llvm.ident = !{!2}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 2, !"RtLibUseGOT", i32 1}
!2 = !{!"rustc version 1.85.1 (4eb161250 2025-03-15)"}
!3 = !{i32 0, i32 3}
!4 = !{}
!5 = distinct !{!5, !6, !7}
!6 = !{!"llvm.loop.isvectorized", i32 1}
!7 = !{!"llvm.loop.unroll.runtime.disable"}
!8 = distinct !{!8, !7, !6}
!9 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!10 = !{i64 1}

^0 = module: (path: "rust-llvm19.bc", hash: (2159693595, 2231900249, 882711295, 2637046475, 2208523809))
^1 = gv: (name: "alloc_80d50ed61378d4c0475b14ececaeff7e", summaries: (variable: (module: ^0, flags: (linkage: private, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 1, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1)))) ; guid = 1192356766475434347
^2 = gv: (name: "swap", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 7, funcFlags: (readNone: 0, readOnly: 0, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0), refs: (^13)))) ; guid = 1444067132171067888
^3 = gv: (name: "_ZN5small4HITS17h9e6d9d8c8b4bc166E", summaries: (variable: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 1, constant: 0)))) ; guid = 2475915490521425220
^4 = gv: (name: "llvm.memcpy.p0.p0.i64") ; guid = 2699563562842851132
^5 = gv: (name: "hit", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 10, funcFlags: (readNone: 0, readOnly: 0, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0), refs: (^3, ^19)))) ; guid = 2838106236613334000
^6 = gv: (name: "llvm.lifetime.start.p0") ; guid = 4736283418132453162
^7 = gv: (name: "alloc_427cf7da6bbe57bf2fdbddfa3078c1f8", summaries: (variable: (module: ^0, flags: (linkage: private, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 1, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1)))) ; guid = 5878392164841704168
^8 = gv: (name: "llvm.smul.with.overflow.i32") ; guid = 8885377767807808301
^9 = gv: (name: "checked", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 15, funcFlags: (readNone: 1, readOnly: 0, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 9020075254552892215
^10 = gv: (name: "llvm.ctlz.i128") ; guid = 9391776347848240241
^11 = gv: (name: "llvm.sadd.with.overflow.i32") ; guid = 10553262824061260096
^12 = gv: (name: "llvm.lifetime.end.p0") ; guid = 13244677477227836793
^13 = gv: (name: "rust_eh_personality") ; guid = 14807195490537628141
^14 = gv: (name: "alloc_63575c3e000160dea70bdb05edf17349", summaries: (variable: (module: ^0, flags: (linkage: private, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 1, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1)))) ; guid = 15590552739287124565
^15 = gv: (name: "area", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 17, funcFlags: (readNone: 0, readOnly: 1, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 16071117726431019595
^16 = gv: (name: "sum", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 35, funcFlags: (readNone: 0, readOnly: 1, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0), refs: (^13)))) ; guid = 16473111255225950749
^17 = gv: (name: "llvm.vector.reduce.add.v4i32") ; guid = 16711401006643563310
^18 = gv: (name: "wide", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 8, funcFlags: (readNone: 1, readOnly: 0, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 17314698543853280951
^19 = gv: (name: "_ZN5small5NAMES17h0fe6682a61d9a581E", summaries: (variable: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1), refs: (^7, ^14, ^1)))) ; guid = 18405336036910428045
^20 = blockcount: 0
