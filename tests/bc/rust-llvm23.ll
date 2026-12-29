; ModuleID = 'rust-llvm23.bc'
source_filename = "small.680e6901f3b656d7-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@_RNvCs8VT82BshTwx_5small4HITS = global [4 x i8] c"\03\00\00\00", align 4, !guid !0
@alloc_427cf7da6bbe57bf2fdbddfa3078c1f8 = private unnamed_addr constant [4 x i8] c"zero", align 1, !guid !1
@alloc_63575c3e000160dea70bdb05edf17349 = private unnamed_addr constant [3 x i8] c"one", align 1, !guid !2
@alloc_80d50ed61378d4c0475b14ececaeff7e = private unnamed_addr constant [4 x i8] c"many", align 1, !guid !3
@_RNvCs8VT82BshTwx_5small5NAMES = local_unnamed_addr constant <{ ptr, [8 x i8], ptr, [8 x i8], ptr, [8 x i8] }> <{ ptr @alloc_427cf7da6bbe57bf2fdbddfa3078c1f8, [8 x i8] c"\04\00\00\00\00\00\00\00", ptr @alloc_63575c3e000160dea70bdb05edf17349, [8 x i8] c"\03\00\00\00\00\00\00\00", ptr @alloc_80d50ed61378d4c0475b14ececaeff7e, [8 x i8] c"\04\00\00\00\00\00\00\00" }>, align 8, !guid !4

; Function Attrs: mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: read) uwtable
define noundef double @area(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(16) %s) unnamed_addr #0 !guid !9 {
start:
  %0 = load i32, ptr %s, align 8, !range !10, !noundef !11
  switch i32 %0, label %default.unreachable1 [
    i32 0, label %bb5
    i32 1, label %bb3
    i32 2, label %bb2
  ]

default.unreachable1:                             ; preds = %start
  unreachable

bb3:                                              ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %s, i64 8
  %r = load double, ptr %1, align 8, !noundef !11
  %_4 = fmul double %r, 3.250000e+00
  %2 = fmul double %r, %_4
  br label %bb5

bb2:                                              ; preds = %start
  %3 = getelementptr inbounds nuw i8, ptr %s, i64 4
  %w = load float, ptr %3, align 4, !noundef !11
  %4 = getelementptr inbounds nuw i8, ptr %s, i64 8
  %h = load float, ptr %4, align 8, !noundef !11
  %_7 = fmul float %w, %h
  %5 = fpext float %_7 to double
  br label %bb5

bb5:                                              ; preds = %bb2, %bb3, %start
  %_0.sroa.0.0 = phi double [ %5, %bb2 ], [ %2, %bb3 ], [ 0.000000e+00, %start ]
  ret double %_0.sroa.0.0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(none) uwtable
define { i32, i32 } @checked(i32 noundef %a, i32 noundef %b) unnamed_addr #1 !guid !12 {
start:
  %0 = tail call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %a, i32 %b)
  %_9.1 = extractvalue { i32, i1 } %0, 1
  br i1 %_9.1, label %bb1, label %bb4, !prof !13

bb4:                                              ; preds = %start
  %_9.0 = extractvalue { i32, i1 } %0, 0
  %1 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %_9.0, i32 -100)
  %_14.0 = extractvalue { i32, i1 } %1, 0
  %_14.1 = extractvalue { i32, i1 } %1, 1
  %not._14.1 = xor i1 %_14.1, true
  %. = zext i1 %not._14.1 to i32
  br label %bb1

bb1:                                              ; preds = %bb4, %start
  %_0.sroa.4.1 = phi i32 [ %_14.0, %bb4 ], [ undef, %start ]
  %_0.sroa.0.1 = phi i32 [ %., %bb4 ], [ 0, %start ]
  %2 = insertvalue { i32, i32 } poison, i32 %_0.sroa.0.1, 0
  %3 = insertvalue { i32, i32 } %2, i32 %_0.sroa.4.1, 1
  ret { i32, i32 } %3
}

; Function Attrs: mustprogress norecurse nounwind nonlazybind willreturn uwtable
define { ptr, i64 } @hit(i64 noundef %n) unnamed_addr #2 !guid !14 {
start:
  %_4 = trunc i64 %n to i32
  %_2 = atomicrmw add ptr @_RNvCs8VT82BshTwx_5small4HITS, i32 %_4 seq_cst, align 4
  %_6 = urem i64 %n, 3
  %0 = getelementptr inbounds nuw [16 x i8], ptr @_RNvCs8VT82BshTwx_5small5NAMES, i64 %_6
  %_0.0 = load ptr, ptr %0, align 8, !nonnull !11, !noundef !11
  %1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %_0.1 = load i64, ptr %1, align 8, !noundef !11
  %2 = insertvalue { ptr, i64 } poison, ptr %_0.0, 0
  %3 = insertvalue { ptr, i64 } %2, i64 %_0.1, 1
  ret { ptr, i64 } %3
}

; Function Attrs: nofree norecurse nosync nounwind nonlazybind memory(argmem: read) uwtable
define noundef i32 @sum(ptr noalias nofree noundef nonnull readonly align 4 captures(none) %v.0, i64 noundef range(i64 0, 2305843009213693952) %v.1) unnamed_addr #3 personality ptr @rust_eh_personality !guid !15 {
start:
  %0 = icmp eq i64 %v.1, 0
  br i1 %0, label %_RINvXs2J_NtNtCs5MAHND4r0ph_4core5slice4iterINtB7_4IterlENtNtNtNtBb_4iter6traits8iterator8Iterator4foldlNCNvCs8VT82BshTwx_5small3sum0EB1H_.exit, label %bb8.i.preheader

bb8.i.preheader:                                  ; preds = %start
  %min.iters.check = icmp samesign ult i64 %v.1, 8
  br i1 %min.iters.check, label %bb8.i.preheader3, label %vector.ph

vector.ph:                                        ; preds = %bb8.i.preheader
  %n.vec = and i64 %v.1, 2305843009213693944
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %vec.phi = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %3, %vector.body ]
  %vec.phi1 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %4, %vector.body ]
  %1 = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %index
  %2 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %wide.load = load <4 x i32>, ptr %1, align 4
  %wide.load2 = load <4 x i32>, ptr %2, align 4
  %3 = add <4 x i32> %wide.load, %vec.phi
  %4 = add <4 x i32> %wide.load2, %vec.phi1
  %index.next = add nuw i64 %index, 8
  %5 = icmp eq i64 %index.next, %n.vec
  br i1 %5, label %middle.block, label %vector.body, !llvm.loop !16

middle.block:                                     ; preds = %vector.body
  %bin.rdx = add <4 x i32> %4, %3
  %6 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %bin.rdx)
  %cmp.n = icmp eq i64 %v.1, %n.vec
  br i1 %cmp.n, label %_RINvXs2J_NtNtCs5MAHND4r0ph_4core5slice4iterINtB7_4IterlENtNtNtNtBb_4iter6traits8iterator8Iterator4foldlNCNvCs8VT82BshTwx_5small3sum0EB1H_.exit, label %bb8.i.preheader3

bb8.i.preheader3:                                 ; preds = %middle.block, %bb8.i.preheader
  %i.sroa.0.0.i.ph = phi i64 [ 0, %bb8.i.preheader ], [ %n.vec, %middle.block ]
  %acc.sroa.0.0.i.ph = phi i32 [ 0, %bb8.i.preheader ], [ %6, %middle.block ]
  br label %bb8.i

bb8.i:                                            ; preds = %bb8.i, %bb8.i.preheader3
  %i.sroa.0.0.i = phi i64 [ %_27.i, %bb8.i ], [ %i.sroa.0.0.i.ph, %bb8.i.preheader3 ]
  %acc.sroa.0.0.i = phi i32 [ %_0.i.i, %bb8.i ], [ %acc.sroa.0.0.i.ph, %bb8.i.preheader3 ]
  %_45.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %i.sroa.0.0.i
  %_45.val.i = load i32, ptr %_45.i, align 4, !noundef !11
  %_0.i.i = add i32 %_45.val.i, %acc.sroa.0.0.i
  %_27.i = add nuw nsw i64 %i.sroa.0.0.i, 1
  %_28.i = icmp eq i64 %_27.i, %v.1
  br i1 %_28.i, label %_RINvXs2J_NtNtCs5MAHND4r0ph_4core5slice4iterINtB7_4IterlENtNtNtNtBb_4iter6traits8iterator8Iterator4foldlNCNvCs8VT82BshTwx_5small3sum0EB1H_.exit, label %bb8.i, !llvm.loop !19

_RINvXs2J_NtNtCs5MAHND4r0ph_4core5slice4iterINtB7_4IterlENtNtNtNtBb_4iter6traits8iterator8Iterator4foldlNCNvCs8VT82BshTwx_5small3sum0EB1H_.exit: ; preds = %bb8.i, %middle.block, %start
  %_0.sroa.0.0.i = phi i32 [ 0, %start ], [ %6, %middle.block ], [ %_0.i.i, %bb8.i ]
  ret i32 %_0.sroa.0.0.i
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) uwtable
define void @swap(ptr noalias nofree noundef align 8 captures(none) dereferenceable(16) %a, ptr noalias nofree noundef align 8 captures(none) dereferenceable(16) %b) unnamed_addr #4 personality ptr @rust_eh_personality !guid !20 {
start:
  %0 = load <2 x i64>, ptr %b, align 8, !alias.scope !21, !noalias !11
  %1 = load <2 x i64>, ptr %a, align 8, !alias.scope !25, !noalias !11
  store <2 x i64> %0, ptr %a, align 8, !alias.scope !25, !noalias !11
  store <2 x i64> %1, ptr %b, align 8, !alias.scope !21, !noalias !11
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(none) uwtable
define noundef range(i32 0, 129) i32 @wide(i128 noundef %x) unnamed_addr #1 !guid !28 {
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

; Function Attrs: nonlazybind
declare i32 @rust_eh_personality(...) unnamed_addr #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32) #6

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ctlz.i128(i128, i1 immarg) #7

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>) #6

attributes #0 = { mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: read) uwtable "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #1 = { mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(none) uwtable "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #2 = { mustprogress norecurse nounwind nonlazybind willreturn uwtable "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #3 = { nofree norecurse nosync nounwind nonlazybind memory(argmem: read) uwtable "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #4 = { mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) uwtable "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #5 = { nonlazybind "target-cpu"="x86-64" }
attributes #6 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.module.flags = !{!5, !6, !7}
!llvm.ident = !{!8}

!0 = !{i64 3465216257696120330}
!1 = !{i64 185250365088157020}
!2 = !{i64 4067246760925534502}
!3 = !{i64 6960876363515894330}
!4 = !{i64 -6283386166492114815}
!5 = !{i32 8, !"PIC Level", i32 2}
!6 = !{i32 2, !"RtLibUseGOT", i32 1}
!7 = !{i32 7, !"uwtable", i32 2}
!8 = !{!"rustc version 1.100.1 (20ddd0171 2026-11-25) (built from a source tarball)"}
!9 = !{i64 -2375626347278532021}
!10 = !{i32 0, i32 3}
!11 = !{}
!12 = !{i64 9020075254552892215}
!13 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!14 = !{i64 2838106236613334000}
!15 = !{i64 -1973632818483600867}
!16 = distinct !{!16, !17, !18}
!17 = !{!"llvm.loop.isvectorized", i32 1}
!18 = !{!"llvm.loop.unroll.runtime.disable"}
!19 = distinct !{!19, !18, !17}
!20 = !{i64 1444067132171067888}
!21 = !{!22, !24}
!22 = distinct !{!22, !23, !"_RINvNtCs5MAHND4r0ph_4core3ptr10swap_chunkKj8_ECs8VT82BshTwx_5small: %y:It1"}
!23 = distinct !{!23, !"_RINvNtCs5MAHND4r0ph_4core3ptr10swap_chunkKj8_ECs8VT82BshTwx_5small"}
!24 = distinct !{!24, !23, !"_RINvNtCs5MAHND4r0ph_4core3ptr10swap_chunkKj8_ECs8VT82BshTwx_5small: %y"}
!25 = !{!26, !27}
!26 = distinct !{!26, !23, !"_RINvNtCs5MAHND4r0ph_4core3ptr10swap_chunkKj8_ECs8VT82BshTwx_5small: %x:It1"}
!27 = distinct !{!27, !23, !"_RINvNtCs5MAHND4r0ph_4core3ptr10swap_chunkKj8_ECs8VT82BshTwx_5small: %x"}
!28 = !{i64 -1132045529856270665}

^0 = module: (path: "rust-llvm23.bc", hash: (1465224909, 2899987142, 519736710, 138014726, 2828549028))
^1 = gv: (name: "alloc_427cf7da6bbe57bf2fdbddfa3078c1f8", summaries: (variable: (module: ^0, flags: (linkage: private, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 1, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1)))) ; guid = 185250365088157020
^2 = gv: (name: "swap", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 5, funcFlags: (readNone: 0, readOnly: 0, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0), refs: (^12)))) ; guid = 1444067132171067888
^3 = gv: (name: "hit", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 10, funcFlags: (readNone: 0, readOnly: 0, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0), refs: (^4, ^11)))) ; guid = 2838106236613334000
^4 = gv: (name: "_RNvCs8VT82BshTwx_5small4HITS", summaries: (variable: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 1, constant: 0)))) ; guid = 3465216257696120330
^5 = gv: (name: "alloc_63575c3e000160dea70bdb05edf17349", summaries: (variable: (module: ^0, flags: (linkage: private, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 1, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1)))) ; guid = 4067246760925534502
^6 = gv: (name: "alloc_80d50ed61378d4c0475b14ececaeff7e", summaries: (variable: (module: ^0, flags: (linkage: private, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 1, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1)))) ; guid = 6960876363515894330
^7 = gv: (name: "llvm.smul.with.overflow.i32") ; guid = 8885377767807808301
^8 = gv: (name: "checked", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 15, funcFlags: (readNone: 1, readOnly: 0, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 9020075254552892215
^9 = gv: (name: "llvm.ctlz.i128") ; guid = 9391776347848240241
^10 = gv: (name: "llvm.sadd.with.overflow.i32") ; guid = 10553262824061260096
^11 = gv: (name: "_RNvCs8VT82BshTwx_5small5NAMES", summaries: (variable: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1), refs: (^1, ^5, ^6)))) ; guid = 12163357907217436801
^12 = gv: (name: "rust_eh_personality") ; guid = 14807195490537628141
^13 = gv: (name: "area", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 17, funcFlags: (readNone: 0, readOnly: 1, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 16071117726431019595
^14 = gv: (name: "sum", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 35, funcFlags: (readNone: 0, readOnly: 1, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0), refs: (^12)))) ; guid = 16473111255225950749
^15 = gv: (name: "llvm.vector.reduce.add.v4i32") ; guid = 16711401006643563310
^16 = gv: (name: "wide", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 8, funcFlags: (readNone: 1, readOnly: 0, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 17314698543853280951
^17 = blockcount: 0
