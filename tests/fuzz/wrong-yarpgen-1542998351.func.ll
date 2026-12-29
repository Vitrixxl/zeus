; ModuleID = '<bc file>'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@var_19 = external global i8, align 1
@var_20 = external global i64, align 8
@arr_2 = external global [11 x i32], align 16
@arr_3 = external global [11 x [11 x i16]], align 16
@arr_8 = external global [11 x i8], align 1
@arr_12 = external global [11 x [11 x [11 x i8]]], align 16
@var_21 = external global i8, align 1
@var_22 = external global i16, align 2
@arr_17 = external global [11 x [11 x [11 x i8]]], align 16
@arr_18 = external global [11 x i8], align 8
@var_23 = external global i16, align 2
@arr_19 = external global [11 x i8], align 8
@var_24 = external global i16, align 2
@var_25 = external global i8, align 1
@arr_26 = external global [15 x [15 x i16]], align 16
@arr_31 = external global [15 x [15 x i16]], align 16
@var_26 = external global i8, align 1
@var_27 = external global i16, align 2
@arr_32 = external global [15 x i32], align 16
@var_28 = external global i32, align 4
@arr_33 = external global [15 x i32], align 16
@arr_34 = external global [15 x i8], align 8
@var_29 = external global i32, align 4
@var_30 = external global i16, align 2
@var_31 = external global i16, align 2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: read, inaccessiblemem: none, target_mem: none) uwtable
define dso_local void @test(i8 noundef signext %0, i32 noundef %1, i1 noundef zeroext %2, i64 noundef %3, i8 noundef zeroext %4, i64 noundef %5, i64 %6, i64 noundef %7, i1 noundef zeroext %8, i1 noundef zeroext %9, i32 noundef %10, i32 %11, ptr nofree noundef readonly captures(none) %12, ptr nofree noundef readonly captures(none) %13, ptr nofree noundef readonly captures(none) %14, ptr nofree noundef readonly captures(none) %15, ptr nofree noundef readonly captures(none) %16, ptr nofree noundef readonly captures(none) %17, ptr nofree noundef readonly captures(none) %18, ptr nofree noundef readonly captures(none) %19, ptr nofree noundef readonly captures(none) %20, ptr nofree noundef readonly captures(none) %21, ptr nofree noundef readonly captures(none) %22, ptr nofree noundef readonly captures(none) %23, ptr nofree noundef readonly captures(none) %24, ptr nofree noundef readonly captures(none) %25, ptr nofree noundef readonly captures(none) %26, ptr nofree noundef readonly captures(none) %27) #0 {
  %29 = icmp ne i32 %10, 0
  %.neg = sext i1 %29 to i32
  %30 = load i8, ptr @var_19, align 1, !tbaa !9, !range !11, !noundef !12
  %31 = zext nneg i8 %30 to i32
  %32 = sub nsw i32 0, %31
  %33 = icmp ne i32 %.neg, %32
  %34 = zext i1 %33 to i8
  store i8 %34, ptr @var_19, align 1, !tbaa !9
  store i64 %3, ptr @var_20, align 8, !tbaa !13
  %35 = sext i32 %10 to i64
  %36 = zext i1 %9 to i64
  %37 = tail call i64 @llvm.smin.i64(i64 %35, i64 %36)
  %.not = icmp eq i64 %37, 0
  br i1 %.not, label %264, label %.preheader189

.preheader189:                                    ; preds = %28
  %38 = trunc i64 %5 to i16
  %39 = trunc i64 %3 to i16
  %40 = add i16 %39, 10545
  %41 = select i1 %8, i16 10, i16 9
  br label %60

.preheader:                                       ; preds = %60
  %var_21.promoted210 = load i8, ptr @var_21, align 1
  %var_24.promoted = load i16, ptr @var_24, align 2
  %42 = add nsw i64 %3, -2345796667782387407
  %43 = add nsw i64 %35, 873629745
  %44 = icmp slt i64 %42, %43
  %45 = getelementptr inbounds nuw i8, ptr %13, i64 20
  %46 = trunc i32 %10 to i16
  %47 = add i16 %46, -30679
  %48 = icmp slt i16 %47, 11
  %49 = add nsw i64 %3, -31724
  %50 = add i64 %7, -5818326884185952968
  %51 = zext i8 %4 to i64
  %52 = add nsw i64 %51, -174
  %53 = icmp ult i64 %50, %52
  %54 = getelementptr inbounds nuw i8, ptr %19, i64 80
  %55 = sext i16 %47 to i64
  %56 = sub i64 %51, %7
  %57 = add nuw nsw i64 %51, 5818326884185952793
  %xtraiter = and i64 %56, 1
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  %58 = add i64 %7, -5818326884185952967
  %59 = icmp eq i64 %57, %7
  br label %73

60:                                               ; preds = %60, %.preheader189
  %.0170190 = phi i16 [ 2, %.preheader189 ], [ %64, %60 ]
  %61 = zext nneg i16 %.0170190 to i64
  %62 = getelementptr inbounds nuw [4 x i8], ptr @arr_2, i64 %61
  store i32 0, ptr %62, align 4, !tbaa !15
  %63 = getelementptr inbounds nuw [22 x i8], ptr @arr_3, i64 %61
  store i16 %38, ptr %63, align 2, !tbaa !16
  %64 = add i16 %40, %.0170190
  %65 = icmp ugt i16 %41, %64
  br i1 %65, label %60, label %.preheader, !llvm.loop !18

66:                                               ; preds = %168
  %.not180 = icmp eq i8 %0, 0
  %67 = xor i1 %.not180, true
  %68 = or i1 %9, %67
  br i1 %68, label %.lr.ph226, label %._crit_edge227

.lr.ph226:                                        ; preds = %66
  %69 = getelementptr inbounds nuw i8, ptr %23, i64 9
  %70 = icmp ne i32 %1, 0
  %71 = trunc i64 %3 to i32
  %72 = zext i1 %.not180 to i64
  br label %203

73:                                               ; preds = %168, %.preheader
  %74 = phi i64 [ 2, %.preheader ], [ %171, %168 ]
  %.0171215 = phi i16 [ 2, %.preheader ], [ %170, %168 ]
  %.us-phi212214 = phi i8 [ %var_21.promoted210, %.preheader ], [ %.us-phi211, %168 ]
  %75 = phi i16 [ %var_24.promoted, %.preheader ], [ %169, %168 ]
  %76 = zext nneg i16 %.0171215 to i64
  %77 = getelementptr inbounds nuw [2 x i8], ptr %13, i64 %76
  %78 = load i16, ptr %77, align 2, !tbaa !16
  %.not183 = icmp eq i16 %78, 0
  br i1 %.not183, label %79, label %84

79:                                               ; preds = %73
  %80 = getelementptr [2 x i8], ptr %12, i64 %76
  %81 = getelementptr i8, ptr %80, i64 -4
  %82 = load i16, ptr %81, align 2, !tbaa !16
  %.not184 = icmp eq i16 %82, 0
  %83 = zext i1 %.not184 to i8
  br label %84

84:                                               ; preds = %79, %73
  %85 = phi i8 [ 1, %73 ], [ %83, %79 ]
  %86 = getelementptr inbounds nuw i8, ptr @arr_8, i64 %76
  store i8 %85, ptr %86, align 1, !tbaa !9
  br i1 %44, label %.lr.ph, label %102

.lr.ph:                                           ; preds = %84
  %87 = tail call i16 @llvm.umax.i16(i16 %78, i16 -2890)
  %88 = getelementptr inbounds nuw [121 x i8], ptr @arr_12, i64 %76
  %89 = getelementptr inbounds nuw i8, ptr %88, i64 11
  %90 = getelementptr inbounds nuw i8, ptr %89, i64 %76
  %91 = getelementptr inbounds nuw [484 x i8], ptr %18, i64 %76
  %92 = getelementptr inbounds nuw i8, ptr %91, i64 88
  %93 = getelementptr inbounds nuw [4 x i8], ptr %92, i64 %76
  %94 = load i32, ptr %93, align 4, !tbaa !15
  %.not188 = icmp eq i32 %94, 0
  br i1 %.not188, label %.lr.ph.split.us.preheader, label %.lr.ph.split

.lr.ph.split.us.preheader:                        ; preds = %.lr.ph
  %95 = icmp ne i8 %.us-phi212214, 0
  br label %.lr.ph.split.us

.lr.ph.split.us:                                  ; preds = %.lr.ph.split.us, %.lr.ph.split.us.preheader
  %.0173191.us = phi i64 [ %96, %.lr.ph.split.us ], [ %42, %.lr.ph.split.us.preheader ]
  %96 = add nsw i64 %.0173191.us, 2
  %97 = icmp slt i64 %96, %43
  br i1 %97, label %.lr.ph.split.us, label %._crit_edge.split.us, !llvm.loop !20

._crit_edge.split.us:                             ; preds = %.lr.ph.split.us
  %98 = zext i1 %95 to i8
  br label %._crit_edge

.lr.ph.split:                                     ; preds = %.lr.ph
  %99 = load i16, ptr %45, align 2, !tbaa !16
  %100 = icmp ne i16 %99, 0
  %101 = zext i1 %100 to i8
  br label %118

._crit_edge:                                      ; preds = %118, %._crit_edge.split.us
  %.us-phi = phi i8 [ %98, %._crit_edge.split.us ], [ %122, %118 ]
  %.0173191.pn = phi i64 [ %.0173191.us, %._crit_edge.split.us ], [ %.0173191, %118 ]
  %.pn.in = getelementptr inbounds [2 x i8], ptr %15, i64 %.0173191.pn
  %.pn = load i16, ptr %.pn.in, align 2, !tbaa !16
  %.us-phi194.in = icmp ugt i16 %87, %.pn
  %.us-phi194 = zext i1 %.us-phi194.in to i8
  store i8 %.us-phi194, ptr %90, align 1, !tbaa !9
  store i8 %.us-phi, ptr @var_21, align 1, !tbaa !9
  br label %102

102:                                              ; preds = %._crit_edge, %84
  %.us-phi211 = phi i8 [ %.us-phi, %._crit_edge ], [ %.us-phi212214, %84 ]
  br i1 %48, label %.lr.ph203, label %._crit_edge204

.lr.ph203:                                        ; preds = %102
  %103 = add nuw nsw i64 %74, 1
  %104 = getelementptr inbounds nuw [2 x i8], ptr %15, i64 %103
  %105 = getelementptr inbounds nuw [44 x i8], ptr %20, i64 %76
  %106 = getelementptr inbounds nuw [121 x i8], ptr @arr_17, i64 %76
  %invariant.gep = getelementptr i8, ptr %106, i64 %76
  %107 = getelementptr inbounds nuw i8, ptr @arr_18, i64 %76
  %108 = getelementptr [22 x i8], ptr %17, i64 %76
  %109 = getelementptr i8, ptr %108, i64 -22
  %110 = getelementptr inbounds nuw [2 x i8], ptr %109, i64 %76
  %111 = getelementptr [484 x i8], ptr %16, i64 %76
  %112 = getelementptr i8, ptr %111, i64 -968
  %113 = getelementptr inbounds nuw [44 x i8], ptr %112, i64 %76
  %114 = getelementptr inbounds nuw [4 x i8], ptr %113, i64 %103
  %115 = getelementptr i8, ptr %14, i64 %76
  %116 = getelementptr i8, ptr %115, i64 -2
  %117 = getelementptr inbounds nuw i8, ptr @arr_19, i64 %76
  br label %139

118:                                              ; preds = %118, %.lr.ph.split
  %.0173191 = phi i64 [ %42, %.lr.ph.split ], [ %123, %118 ]
  %119 = phi i8 [ %.us-phi212214, %.lr.ph.split ], [ %122, %118 ]
  %120 = or i8 %119, %101
  %121 = icmp ne i8 %120, 0
  %122 = zext i1 %121 to i8
  %123 = add nsw i64 %.0173191, 2
  %124 = icmp slt i64 %123, %43
  br i1 %124, label %118, label %._crit_edge, !llvm.loop !20

._crit_edge204:                                   ; preds = %154, %102
  br i1 %53, label %.lr.ph207, label %168

.lr.ph207:                                        ; preds = %._crit_edge204
  %125 = getelementptr [2 x i8], ptr %12, i64 %76
  %126 = getelementptr i8, ptr %125, i64 -4
  %127 = getelementptr inbounds nuw [44 x i8], ptr %21, i64 %76
  br i1 %lcmp.mod.not, label %.prol.loopexit, label %.prol.preheader

.prol.preheader:                                  ; preds = %.lr.ph207
  %128 = load i16, ptr %126, align 2, !tbaa !16
  %.not185.prol = icmp eq i16 %128, 0
  br i1 %.not185.prol, label %131, label %129

129:                                              ; preds = %.prol.preheader
  %130 = load i64, ptr %54, align 8, !tbaa !13
  br label %.prol.loopexit.unr-lcssa

131:                                              ; preds = %.prol.preheader
  %132 = getelementptr [4 x i8], ptr %127, i64 %50
  %133 = getelementptr i8, ptr %132, i64 -4
  %134 = load i32, ptr %133, align 4, !tbaa !15
  %135 = zext i32 %134 to i64
  br label %.prol.loopexit.unr-lcssa

.prol.loopexit.unr-lcssa:                         ; preds = %131, %129
  %136 = phi i64 [ %130, %129 ], [ %135, %131 ]
  %137 = trunc i64 %136 to i16
  %138 = sub i16 %75, %137
  store i16 %138, ptr @var_24, align 2, !tbaa !16
  br label %.prol.loopexit

.prol.loopexit:                                   ; preds = %.prol.loopexit.unr-lcssa, %.lr.ph207
  %.lcssa239.unr = phi i16 [ poison, %.lr.ph207 ], [ %138, %.prol.loopexit.unr-lcssa ]
  %.unr = phi i16 [ %75, %.lr.ph207 ], [ %138, %.prol.loopexit.unr-lcssa ]
  %.0172205.unr = phi i64 [ %50, %.lr.ph207 ], [ %58, %.prol.loopexit.unr-lcssa ]
  br i1 %59, label %._crit_edge208, label %.lr.ph207.new

139:                                              ; preds = %154, %.lr.ph203
  %indvars.iv = phi i64 [ %55, %.lr.ph203 ], [ %indvars.iv.next, %154 ]
  %140 = load i16, ptr %104, align 2, !tbaa !16
  %141 = add i16 %140, -21991
  store i16 %141, ptr @var_22, align 2, !tbaa !16
  %142 = getelementptr inbounds [4 x i8], ptr %105, i64 %indvars.iv
  %143 = load i32, ptr %142, align 4, !tbaa !15
  %144 = add i32 %143, 1
  %145 = zext i32 %144 to i64
  %146 = icmp sgt i64 %49, %145
  %gep = getelementptr [11 x i8], ptr %invariant.gep, i64 %indvars.iv
  %147 = zext i1 %146 to i8
  store i8 %147, ptr %gep, align 1, !tbaa !9
  store i8 -4, ptr %107, align 1, !tbaa !21
  %148 = load i16, ptr %110, align 2, !tbaa !16
  %.not187 = icmp eq i16 %148, 0
  br i1 %.not187, label %151, label %149

149:                                              ; preds = %139
  %150 = load i32, ptr %114, align 4, !tbaa !15
  br label %154

151:                                              ; preds = %139
  %152 = load i8, ptr %115, align 1, !tbaa !9, !range !11, !noundef !12
  %153 = zext nneg i8 %152 to i32
  br label %154

154:                                              ; preds = %151, %149
  %155 = phi i32 [ %150, %149 ], [ %153, %151 ]
  %156 = load i8, ptr %116, align 1, !tbaa !9, !range !11, !noundef !12
  %157 = xor i8 %156, -1
  %158 = sext i8 %157 to i32
  %159 = tail call i32 @llvm.smax.i32(i32 %155, i32 %158)
  %160 = trunc i32 %159 to i16
  store i16 %160, ptr @var_23, align 2, !tbaa !16
  store i8 0, ptr %117, align 1, !tbaa !9
  %indvars.iv.next = add nsw i64 %indvars.iv, 2
  %161 = icmp slt i64 %indvars.iv, 9
  br i1 %161, label %139, label %._crit_edge204, !llvm.loop !22

._crit_edge208:                                   ; preds = %195, %.prol.loopexit
  %.lcssa239 = phi i16 [ %.lcssa239.unr, %.prol.loopexit ], [ %198, %195 ]
  %.0172205.lcssa = phi i64 [ %50, %.prol.loopexit ], [ %186, %195 ]
  %162 = getelementptr inbounds nuw [4 x i8], ptr %127, i64 %.0172205.lcssa
  %163 = load i32, ptr %162, align 4, !tbaa !15
  %164 = load i16, ptr %77, align 2, !tbaa !16
  %165 = zext i16 %164 to i32
  %166 = tail call i32 @llvm.smax.i32(i32 %163, i32 %165)
  %.not186 = icmp eq i32 %166, 0
  %167 = zext i1 %.not186 to i8
  store i8 %167, ptr @var_25, align 1, !tbaa !9
  br label %168

168:                                              ; preds = %._crit_edge208, %._crit_edge204
  %169 = phi i16 [ %.lcssa239, %._crit_edge208 ], [ %75, %._crit_edge204 ]
  %170 = add i16 %40, %.0171215
  %171 = zext i16 %170 to i64
  %172 = icmp ugt i16 %41, %170
  br i1 %172, label %73, label %66, !llvm.loop !23

.lr.ph207.new:                                    ; preds = %195, %.prol.loopexit
  %173 = phi i16 [ %198, %195 ], [ %.unr, %.prol.loopexit ]
  %.0172205 = phi i64 [ %199, %195 ], [ %.0172205.unr, %.prol.loopexit ]
  %174 = load i16, ptr %126, align 2, !tbaa !16
  %.not185 = icmp eq i16 %174, 0
  br i1 %.not185, label %177, label %175

175:                                              ; preds = %.lr.ph207.new
  %176 = load i64, ptr %54, align 8, !tbaa !13
  br label %182

177:                                              ; preds = %.lr.ph207.new
  %178 = getelementptr [4 x i8], ptr %127, i64 %.0172205
  %179 = getelementptr i8, ptr %178, i64 -4
  %180 = load i32, ptr %179, align 4, !tbaa !15
  %181 = zext i32 %180 to i64
  br label %182

182:                                              ; preds = %177, %175
  %183 = phi i64 [ %176, %175 ], [ %181, %177 ]
  %184 = trunc i64 %183 to i16
  %185 = sub i16 %173, %184
  store i16 %185, ptr @var_24, align 2, !tbaa !16
  %186 = add nuw i64 %.0172205, 1
  %187 = load i16, ptr %126, align 2, !tbaa !16
  %.not185.1 = icmp eq i16 %187, 0
  br i1 %.not185.1, label %190, label %188

188:                                              ; preds = %182
  %189 = load i64, ptr %54, align 8, !tbaa !13
  br label %195

190:                                              ; preds = %182
  %191 = getelementptr [4 x i8], ptr %127, i64 %186
  %192 = getelementptr i8, ptr %191, i64 -4
  %193 = load i32, ptr %192, align 4, !tbaa !15
  %194 = zext i32 %193 to i64
  br label %195

195:                                              ; preds = %190, %188
  %196 = phi i64 [ %189, %188 ], [ %194, %190 ]
  %197 = trunc i64 %196 to i16
  %198 = sub i16 %185, %197
  store i16 %198, ptr @var_24, align 2, !tbaa !16
  %199 = add nuw i64 %.0172205, 2
  %exitcond.not.1 = icmp eq i64 %199, %52
  br i1 %exitcond.not.1, label %._crit_edge208, label %.lr.ph207.new, !llvm.loop !24

._crit_edge227:                                   ; preds = %263, %66
  %200 = zext i1 %2 to i16
  %201 = load i16, ptr @var_31, align 2, !tbaa !16
  %202 = or i16 %201, %200
  store i16 %202, ptr @var_31, align 2, !tbaa !16
  br label %264

203:                                              ; preds = %263, %.lr.ph226
  %.0169224 = phi i64 [ %72, %.lr.ph226 ], [ 1, %263 ]
  %204 = getelementptr inbounds nuw [30 x i8], ptr @arr_26, i64 %.0169224
  %205 = getelementptr inbounds nuw [2 x i8], ptr %204, i64 %.0169224
  store i16 1, ptr %205, align 2, !tbaa !16
  %206 = load i8, ptr %69, align 1, !tbaa !21
  %207 = load i8, ptr %23, align 1, !tbaa !21
  %208 = urem i8 %206, %207
  %.not181 = icmp eq i8 %208, 0
  br i1 %.not181, label %263, label %209

209:                                              ; preds = %203
  %210 = getelementptr inbounds nuw [2 x i8], ptr %24, i64 %.0169224
  %211 = load i16, ptr %210, align 2, !tbaa !16
  %212 = zext i16 %211 to i64
  %213 = getelementptr inbounds nuw i8, ptr %23, i64 %.0169224
  %invariant.gep216 = getelementptr [30 x i8], ptr %26, i64 %.0169224
  %invariant.gep218 = getelementptr [2 x i8], ptr %invariant.gep216, i64 %.0169224
  %214 = load i8, ptr %213, align 1, !tbaa !21
  %215 = zext i8 %214 to i64
  %216 = add nsw i64 %212, -2324
  %217 = icmp slt i64 %216, %215
  br i1 %217, label %.lr.ph222, label %._crit_edge223

.lr.ph222:                                        ; preds = %209
  %218 = add nsw i64 %212, -2441
  %219 = getelementptr inbounds nuw [30 x i8], ptr %24, i64 %.0169224
  %220 = getelementptr inbounds nuw [2 x i8], ptr %219, i64 %.0169224
  %221 = getelementptr inbounds nuw [15 x i8], ptr %22, i64 %.0169224
  %222 = getelementptr inbounds nuw i8, ptr %221, i64 %.0169224
  %223 = getelementptr inbounds nuw [30 x i8], ptr @arr_31, i64 %.0169224
  %224 = getelementptr inbounds nuw [2 x i8], ptr %223, i64 %.0169224
  %225 = getelementptr inbounds nuw i8, ptr %25, i64 %.0169224
  %226 = getelementptr inbounds nuw [4 x i8], ptr @arr_32, i64 %.0169224
  br label %241

._crit_edge223:                                   ; preds = %241, %209
  %227 = getelementptr inbounds nuw i8, ptr %25, i64 %.0169224
  %228 = load i8, ptr %227, align 1, !tbaa !21
  %229 = icmp ne i8 %228, 0
  %230 = zext i1 %229 to i32
  %231 = getelementptr inbounds nuw [4 x i8], ptr @arr_33, i64 %.0169224
  store i32 %230, ptr %231, align 4, !tbaa !15
  %232 = getelementptr inbounds nuw i8, ptr @arr_34, i64 %.0169224
  store i8 0, ptr %232, align 1, !tbaa !9
  %233 = getelementptr inbounds nuw [1800 x i8], ptr %27, i64 %.0169224
  %234 = getelementptr inbounds nuw [120 x i8], ptr %233, i64 %.0169224
  %235 = getelementptr inbounds nuw [8 x i8], ptr %234, i64 %.0169224
  %236 = load i64, ptr %235, align 8, !tbaa !13
  %237 = icmp eq i64 %236, 0
  %238 = zext i1 %237 to i32
  store i32 %238, ptr @var_29, align 4, !tbaa !15
  %239 = load i8, ptr %227, align 1, !tbaa !21
  %.not182 = icmp eq i8 %239, 0
  %240 = zext i1 %.not182 to i16
  store i16 %240, ptr @var_30, align 2, !tbaa !16
  br label %263

241:                                              ; preds = %241, %.lr.ph222
  %.0220 = phi i64 [ %218, %.lr.ph222 ], [ %258, %241 ]
  %242 = load i16, ptr %220, align 2, !tbaa !16
  %243 = load i8, ptr %222, align 1, !tbaa !21
  %244 = zext i8 %243 to i16
  %245 = icmp ugt i16 %242, %244
  %246 = zext i1 %245 to i16
  store i16 %246, ptr %224, align 2, !tbaa !16
  store i8 1, ptr @var_26, align 1, !tbaa !21
  %gep219 = getelementptr [450 x i8], ptr %invariant.gep218, i64 %.0220
  %247 = load i16, ptr %gep219, align 2, !tbaa !16
  %248 = sext i16 %247 to i32
  %249 = load i8, ptr %225, align 1, !tbaa !21
  %250 = sext i8 %249 to i32
  %251 = srem i32 %248, %250
  %252 = trunc nsw i32 %251 to i16
  %253 = xor i16 %252, -1
  store i16 %253, ptr @var_27, align 2, !tbaa !16
  %254 = load i8, ptr %222, align 1, !tbaa !21
  %255 = icmp ne i8 %254, 0
  %256 = or i1 %70, %255
  %257 = zext i1 %256 to i32
  store i32 %257, ptr %226, align 4, !tbaa !15
  store i32 %71, ptr @var_28, align 4, !tbaa !15
  %258 = add nsw i64 %.0220, 3
  %259 = load i8, ptr %213, align 1, !tbaa !21
  %260 = zext i8 %259 to i64
  %261 = add nsw i64 %260, -117
  %262 = icmp slt i64 %258, %261
  br i1 %262, label %241, label %._crit_edge223, !llvm.loop !25

263:                                              ; preds = %._crit_edge223, %203
  br i1 %9, label %203, label %._crit_edge227, !llvm.loop !26

264:                                              ; preds = %._crit_edge227, %28
  ret void
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smin.i64(i64, i64) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.umax.i16(i16, i16) #1

attributes #0 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: read, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.ident = !{!0}
!llvm.errno.tbaa = !{!1}
!llvm.module.flags = !{!6, !7, !8}

!0 = !{!"clang version 23.1.7"}
!1 = !{!2, !3, i64 0}
!2 = !{!"__libc_errno", !3, i64 0}
!3 = !{!"int", !4, i64 0}
!4 = !{!"omnipotent char", !5, i64 0}
!5 = !{!"Simple C/C++ TBAA"}
!6 = !{i32 8, !"PIC Level", i32 2}
!7 = !{i32 7, !"PIE Level", i32 2}
!8 = !{i32 7, !"uwtable", i32 2}
!9 = !{!10, !10, i64 0}
!10 = !{!"_Bool", !4, i64 0}
!11 = !{i8 0, i8 2}
!12 = !{}
!13 = !{!14, !14, i64 0}
!14 = !{!"long long", !4, i64 0}
!15 = !{!3, !3, i64 0}
!16 = !{!17, !17, i64 0}
!17 = !{!"short", !4, i64 0}
!18 = distinct !{!18, !19}
!19 = !{!"llvm.loop.mustprogress"}
!20 = distinct !{!20, !19}
!21 = !{!4, !4, i64 0}
!22 = distinct !{!22, !19}
!23 = distinct !{!23, !19}
!24 = distinct !{!24, !19}
!25 = distinct !{!25, !19}
!26 = distinct !{!26, !19}
