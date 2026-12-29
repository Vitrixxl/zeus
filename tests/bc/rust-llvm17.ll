; ModuleID = 'rust-llvm17.bc'
source_filename = "small.f168a684c022d209-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%"Shape::Circle" = type { [1 x i64], double }
%"Shape::Rect" = type { [1 x i32], float, float }

@_ZN5small4HITS17h583fdbf240faf2f1E = global <{ [4 x i8] }> <{ [4 x i8] c"\03\00\00\00" }>, align 4
@alloc_427cf7da6bbe57bf2fdbddfa3078c1f8 = private unnamed_addr constant <{ [4 x i8] }> <{ [4 x i8] c"zero" }>, align 1
@alloc_63575c3e000160dea70bdb05edf17349 = private unnamed_addr constant <{ [3 x i8] }> <{ [3 x i8] c"one" }>, align 1
@alloc_80d50ed61378d4c0475b14ececaeff7e = private unnamed_addr constant <{ [4 x i8] }> <{ [4 x i8] c"many" }>, align 1
@_ZN5small5NAMES17hc6f8adbc5438a052E = local_unnamed_addr constant <{ ptr, [8 x i8], ptr, [8 x i8], ptr, [8 x i8] }> <{ ptr @alloc_427cf7da6bbe57bf2fdbddfa3078c1f8, [8 x i8] c"\04\00\00\00\00\00\00\00", ptr @alloc_63575c3e000160dea70bdb05edf17349, [8 x i8] c"\03\00\00\00\00\00\00\00", ptr @alloc_80d50ed61378d4c0475b14ececaeff7e, [8 x i8] c"\04\00\00\00\00\00\00\00" }>, align 8

; Function Attrs: mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: read)
define noundef double @area(ptr noalias noundef readonly align 8 captures(none) dereferenceable(16) %s) unnamed_addr #0 {
start:
  %0 = load i32, ptr %s, align 8, !range !3, !noundef !4
  %_2 = zext i32 %0 to i64
  switch i64 %_2, label %bb2 [
    i64 0, label %bb5
    i64 1, label %bb4
    i64 2, label %bb1
  ]

bb2:                                              ; preds = %start
  unreachable

bb4:                                              ; preds = %start
  %1 = getelementptr inbounds %"Shape::Circle", ptr %s, i64 0, i32 1
  %r = load double, ptr %1, align 8, !noundef !4
  %_4 = fmul double %r, 3.250000e+00
  %2 = fmul double %r, %_4
  br label %bb5

bb1:                                              ; preds = %start
  %3 = getelementptr inbounds %"Shape::Rect", ptr %s, i64 0, i32 1
  %w = load float, ptr %3, align 4, !noundef !4
  %4 = getelementptr inbounds %"Shape::Rect", ptr %s, i64 0, i32 2
  %h = load float, ptr %4, align 8, !noundef !4
  %_7 = fmul float %w, %h
  %5 = fpext float %_7 to double
  br label %bb5

bb5:                                              ; preds = %bb1, %bb4, %start
  %_0.0 = phi double [ %5, %bb1 ], [ %2, %bb4 ], [ 0.000000e+00, %start ]
  ret double %_0.0
}

; Function Attrs: mustprogress nofree nosync nounwind nonlazybind willreturn memory(none)
define noundef i32 @wide(i128 noundef %x) unnamed_addr #1 {
start:
  switch i128 %x, label %bb1 [
    i128 0, label %bb5
    i128 5, label %bb3
    i128 1208925819614629174706176, label %bb4
  ]

bb1:                                              ; preds = %start
  %0 = tail call i128 @llvm.ctlz.i128(i128 %x, i1 false), !range !5
  %1 = trunc i128 %0 to i32
  br label %bb5

bb3:                                              ; preds = %start
  br label %bb5

bb4:                                              ; preds = %start
  br label %bb5

bb5:                                              ; preds = %bb4, %bb3, %bb1, %start
  %_0.0 = phi i32 [ %1, %bb1 ], [ 3, %bb4 ], [ 2, %bb3 ], [ 1, %start ]
  ret i32 %_0.0
}

; Function Attrs: nofree norecurse nosync nounwind nonlazybind memory(argmem: read)
define noundef i32 @sum(ptr noalias noundef nonnull readonly align 4 captures(none) %v.0, i64 noundef %v.1) unnamed_addr #2 personality ptr @rust_eh_personality {
start:
  %0 = icmp eq i64 %v.1, 0
  br i1 %0, label %"_ZN91_$LT$core..slice..iter..Iter$LT$T$GT$$u20$as$u20$core..iter..traits..iterator..Iterator$GT$4fold17h8ebf4243f791e895E.exit", label %bb9.i.preheader

bb9.i.preheader:                                  ; preds = %start
  %min.iters.check = icmp ult i64 %v.1, 8
  br i1 %min.iters.check, label %bb9.i.preheader3, label %vector.ph

vector.ph:                                        ; preds = %bb9.i.preheader
  %n.vec = and i64 %v.1, -8
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %vec.phi = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %3, %vector.body ]
  %vec.phi1 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %4, %vector.body ]
  %1 = getelementptr inbounds i32, ptr %v.0, i64 %index
  %wide.load = load <4 x i32>, ptr %1, align 4
  %2 = getelementptr inbounds i32, ptr %1, i64 4
  %wide.load2 = load <4 x i32>, ptr %2, align 4
  %3 = add <4 x i32> %wide.load, %vec.phi
  %4 = add <4 x i32> %wide.load2, %vec.phi1
  %index.next = add nuw i64 %index, 8
  %5 = icmp eq i64 %index.next, %n.vec
  br i1 %5, label %middle.block, label %vector.body, !llvm.loop !6

middle.block:                                     ; preds = %vector.body
  %bin.rdx = add <4 x i32> %4, %3
  %6 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %bin.rdx)
  %cmp.n = icmp eq i64 %n.vec, %v.1
  br i1 %cmp.n, label %"_ZN91_$LT$core..slice..iter..Iter$LT$T$GT$$u20$as$u20$core..iter..traits..iterator..Iterator$GT$4fold17h8ebf4243f791e895E.exit", label %bb9.i.preheader3

bb9.i.preheader3:                                 ; preds = %middle.block, %bb9.i.preheader
  %acc.0.i.ph = phi i32 [ 0, %bb9.i.preheader ], [ %6, %middle.block ]
  %i.0.i.ph = phi i64 [ 0, %bb9.i.preheader ], [ %n.vec, %middle.block ]
  br label %bb9.i

bb9.i:                                            ; preds = %bb9.i, %bb9.i.preheader3
  %acc.0.i = phi i32 [ %_0.i.i, %bb9.i ], [ %acc.0.i.ph, %bb9.i.preheader3 ]
  %i.0.i = phi i64 [ %_32.i, %bb9.i ], [ %i.0.i.ph, %bb9.i.preheader3 ]
  %_54.i = getelementptr inbounds i32, ptr %v.0, i64 %i.0.i
  %_54.val.i = load i32, ptr %_54.i, align 4, !noundef !4
  %_0.i.i = add i32 %_54.val.i, %acc.0.i
  %_32.i = add nuw i64 %i.0.i, 1
  %_34.i = icmp eq i64 %_32.i, %v.1
  br i1 %_34.i, label %"_ZN91_$LT$core..slice..iter..Iter$LT$T$GT$$u20$as$u20$core..iter..traits..iterator..Iterator$GT$4fold17h8ebf4243f791e895E.exit", label %bb9.i, !llvm.loop !9

"_ZN91_$LT$core..slice..iter..Iter$LT$T$GT$$u20$as$u20$core..iter..traits..iterator..Iterator$GT$4fold17h8ebf4243f791e895E.exit": ; preds = %bb9.i, %middle.block, %start
  %_0.0.i = phi i32 [ 0, %start ], [ %6, %middle.block ], [ %_0.i.i, %bb9.i ]
  ret i32 %_0.0.i
}

; Function Attrs: mustprogress nofree nosync nounwind nonlazybind willreturn memory(none)
define { i32, i32 } @checked(i32 noundef %a, i32 noundef %b) unnamed_addr #1 {
start:
  %0 = tail call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %a, i32 %b)
  %_10.1 = extractvalue { i32, i1 } %0, 1
  br i1 %_10.1, label %bb5, label %bb2

bb2:                                              ; preds = %start
  %_10.0 = extractvalue { i32, i1 } %0, 0
  %1 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %_10.0, i32 -100)
  %_16.0 = extractvalue { i32, i1 } %1, 0
  %_16.1 = extractvalue { i32, i1 } %1, 1
  %not._16.1 = xor i1 %_16.1, true
  %. = zext i1 %not._16.1 to i32
  br label %bb5

bb5:                                              ; preds = %bb2, %start
  %_0.sroa.4.1 = phi i32 [ %_16.0, %bb2 ], [ undef, %start ]
  %_0.sroa.0.1 = phi i32 [ %., %bb2 ], [ 0, %start ]
  %2 = insertvalue { i32, i32 } poison, i32 %_0.sroa.0.1, 0
  %3 = insertvalue { i32, i32 } %2, i32 %_0.sroa.4.1, 1
  ret { i32, i32 } %3
}

; Function Attrs: mustprogress nofree norecurse nounwind nonlazybind willreturn memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none)
define { ptr, i64 } @hit(i64 noundef %n) unnamed_addr #3 {
start:
  %val = trunc i64 %n to i32
  %0 = atomicrmw add ptr @_ZN5small4HITS17h583fdbf240faf2f1E, i32 %val seq_cst, align 4
  %_6 = urem i64 %n, 3
  %1 = getelementptr inbounds [3 x { ptr, i64 }], ptr @_ZN5small5NAMES17hc6f8adbc5438a052E, i64 0, i64 %_6
  %_0.0 = load ptr, ptr %1, align 8, !nonnull !4, !align !10, !noundef !4
  %2 = getelementptr inbounds [3 x { ptr, i64 }], ptr @_ZN5small5NAMES17hc6f8adbc5438a052E, i64 0, i64 %_6, i32 1
  %_0.1 = load i64, ptr %2, align 8, !noundef !4
  %3 = insertvalue { ptr, i64 } poison, ptr %_0.0, 0
  %4 = insertvalue { ptr, i64 } %3, i64 %_0.1, 1
  ret { ptr, i64 } %4
}

; Function Attrs: mustprogress nofree nosync nounwind nonlazybind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define void @swap(ptr noalias noundef align 8 captures(none) dereferenceable(16) %a, ptr noalias noundef align 8 captures(none) dereferenceable(16) %b) unnamed_addr #4 {
start:
  tail call void @llvm.experimental.noalias.scope.decl(metadata !11)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !14)
  %0 = load <2 x i64>, ptr %a, align 8, !alias.scope !11, !noalias !14
  %1 = load <2 x i64>, ptr %b, align 8, !alias.scope !14, !noalias !11
  store <2 x i64> %1, ptr %a, align 8, !alias.scope !11, !noalias !14
  store <2 x i64> %0, ptr %b, align 8, !alias.scope !14, !noalias !11
  ret void
}

; Function Attrs: nonlazybind
declare i32 @rust_eh_personality(...) unnamed_addr #5

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i128 @llvm.ctlz.i128(i128, i1 immarg) #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32) #7

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #7

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #8

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>) #7

attributes #0 = { mustprogress nofree norecurse nosync nounwind nonlazybind willreturn memory(argmem: read) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #1 = { mustprogress nofree nosync nounwind nonlazybind willreturn memory(none) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #2 = { nofree norecurse nosync nounwind nonlazybind memory(argmem: read) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #3 = { mustprogress nofree norecurse nounwind nonlazybind willreturn memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #4 = { mustprogress nofree nosync nounwind nonlazybind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) "probe-stack"="inline-asm" "target-cpu"="x86-64" }
attributes #5 = { nonlazybind "target-cpu"="x86-64" }
attributes #6 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }

!llvm.module.flags = !{!0, !1}
!llvm.ident = !{!2}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 2, !"RtLibUseGOT", i32 1}
!2 = !{!"rustc version 1.75.0 (82e1608df 2023-12-21)"}
!3 = !{i32 0, i32 3}
!4 = !{}
!5 = !{i128 0, i128 129}
!6 = distinct !{!6, !7, !8}
!7 = !{!"llvm.loop.isvectorized", i32 1}
!8 = !{!"llvm.loop.unroll.runtime.disable"}
!9 = distinct !{!9, !8, !7}
!10 = !{i64 1}
!11 = !{!12}
!12 = distinct !{!12, !13, !"_ZN4core3mem4swap17hcb6d47bfbdf69562E: %x"}
!13 = distinct !{!13, !"_ZN4core3mem4swap17hcb6d47bfbdf69562E"}
!14 = !{!15}
!15 = distinct !{!15, !13, !"_ZN4core3mem4swap17hcb6d47bfbdf69562E: %y"}

^0 = module: (path: "rust-llvm17.bc", hash: (2627219381, 1980070757, 1166931552, 3339082302, 3155244042))
^1 = gv: (name: "swap", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 7, funcFlags: (readNone: 0, readOnly: 0, noRecurse: 0, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 1444067132171067888
^2 = gv: (name: "hit", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 10, funcFlags: (readNone: 0, readOnly: 0, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0), refs: (^4, ^9)))) ; guid = 2838106236613334000
^3 = gv: (name: "alloc_427cf7da6bbe57bf2fdbddfa3078c1f8", summaries: (variable: (module: ^0, flags: (linkage: private, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 1, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1)))) ; guid = 3515712386577981986
^4 = gv: (name: "_ZN5small4HITS17h583fdbf240faf2f1E", summaries: (variable: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 1, constant: 0)))) ; guid = 7780796571453261764
^5 = gv: (name: "llvm.experimental.noalias.scope.decl") ; guid = 8095543252637616711
^6 = gv: (name: "llvm.smul.with.overflow.i32") ; guid = 8885377767807808301
^7 = gv: (name: "checked", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 15, funcFlags: (readNone: 1, readOnly: 0, noRecurse: 0, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 9020075254552892215
^8 = gv: (name: "llvm.ctlz.i128") ; guid = 9391776347848240241
^9 = gv: (name: "_ZN5small5NAMES17hc6f8adbc5438a052E", summaries: (variable: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1), refs: (^3, ^15, ^17)))) ; guid = 9612229521990370225
^10 = gv: (name: "llvm.sadd.with.overflow.i32") ; guid = 10553262824061260096
^11 = gv: (name: "rust_eh_personality") ; guid = 14807195490537628141
^12 = gv: (name: "area", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 18, funcFlags: (readNone: 0, readOnly: 1, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 16071117726431019595
^13 = gv: (name: "sum", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 35, funcFlags: (readNone: 0, readOnly: 1, noRecurse: 1, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0), refs: (^11)))) ; guid = 16473111255225950749
^14 = gv: (name: "llvm.vector.reduce.add.v4i32") ; guid = 16711401006643563310
^15 = gv: (name: "alloc_63575c3e000160dea70bdb05edf17349", summaries: (variable: (module: ^0, flags: (linkage: private, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 1, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1)))) ; guid = 17003124887191798381
^16 = gv: (name: "wide", summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), insts: 8, funcFlags: (readNone: 1, readOnly: 0, noRecurse: 0, returnDoesNotAlias: 0, noInline: 0, alwaysInline: 0, noUnwind: 1, mayThrow: 0, hasUnknownCall: 0, mustBeUnreachable: 0)))) ; guid = 17314698543853280951
^17 = gv: (name: "alloc_80d50ed61378d4c0475b14ececaeff7e", summaries: (variable: (module: ^0, flags: (linkage: private, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 1, canAutoHide: 0, importType: definition, noRenameOnPromotion: 0), varFlags: (readonly: 1, writeonly: 0, constant: 1)))) ; guid = 17933759736595225913
^18 = blockcount: 0
