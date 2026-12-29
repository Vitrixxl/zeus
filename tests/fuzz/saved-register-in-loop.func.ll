; ModuleID = '/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus/target/bench/fuzz/reduce-1831995-1/best.ll'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@arr_0 = external global [16 x i16], align 16
@arr_1 = external global [16 x [16 x i8]], align 16
@arr_2 = external global [16 x i8], align 16
@arr_3 = external global [16 x [16 x [16 x i64]]], align 16
@arr_8 = external global [17 x i8], align 16
@arr_9 = external global [17 x i64], align 16
@arr_10 = external global [17 x i64], align 16
@arr_11 = external global [17 x i8], align 16
@arr_12 = external global [17 x [17 x [17 x i16]]], align 16
@arr_14 = external global [17 x i16], align 16
@arr_19 = external global [17 x i8], align 16
@arr_5 = external global [16 x [16 x i64]], align 16
@arr_6 = external global [16 x [16 x i64]], align 16
@arr_7 = external global [16 x [16 x i64]], align 16
@arr_13 = external global [17 x [17 x [17 x i16]]], align 16
@arr_21 = external global [17 x [17 x [17 x [17 x i32]]]], align 16
@arr_22 = external global [17 x [17 x i8]], align 16

; Function Attrs: nounwind sspstrong uwtable
define void @init() #0 {
  %1 = alloca i64, align 8
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca i64, align 8
  %20 = alloca i64, align 8
  %21 = alloca i64, align 8
  %22 = alloca i64, align 8
  %23 = alloca i64, align 8
  %24 = alloca i64, align 8
  %25 = alloca i64, align 8
  %26 = alloca i64, align 8
  %27 = alloca i64, align 8
  %28 = alloca i64, align 8
  %29 = alloca i64, align 8
  %30 = alloca i64, align 8
  %31 = alloca i64, align 8
  %32 = alloca i64, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #2
  store i64 0, ptr %1, align 8, !tbaa !9
  br label %33

33:                                               ; preds = %40, %0
  %34 = load i64, ptr %1, align 8, !tbaa !9
  %35 = icmp ult i64 %34, 16
  br i1 %35, label %37, label %36

36:                                               ; preds = %33
  call void @llvm.lifetime.end.p0(ptr %1) #2
  br label %43

37:                                               ; preds = %33
  %38 = load i64, ptr %1, align 8, !tbaa !9
  %39 = getelementptr inbounds nuw [16 x i16], ptr @arr_0, i64 0, i64 %38
  store i16 24793, ptr %39, align 2, !tbaa !11
  br label %40

40:                                               ; preds = %37
  %41 = load i64, ptr %1, align 8, !tbaa !9
  %42 = add i64 %41, 1
  store i64 %42, ptr %1, align 8, !tbaa !9
  br label %33, !llvm.loop !13

43:                                               ; preds = %36
  call void @llvm.lifetime.start.p0(ptr %2) #2
  store i64 0, ptr %2, align 8, !tbaa !9
  br label %44

44:                                               ; preds = %62, %43
  %45 = load i64, ptr %2, align 8, !tbaa !9
  %46 = icmp ult i64 %45, 16
  br i1 %46, label %48, label %47

47:                                               ; preds = %44
  store i32 5, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %2) #2
  br label %65

48:                                               ; preds = %44
  call void @llvm.lifetime.start.p0(ptr %4) #2
  store i64 0, ptr %4, align 8, !tbaa !9
  br label %49

49:                                               ; preds = %58, %48
  %50 = load i64, ptr %4, align 8, !tbaa !9
  %51 = icmp ult i64 %50, 16
  br i1 %51, label %53, label %52

52:                                               ; preds = %49
  store i32 8, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #2
  br label %61

53:                                               ; preds = %49
  %54 = load i64, ptr %2, align 8, !tbaa !9
  %55 = getelementptr inbounds nuw [16 x [16 x i8]], ptr @arr_1, i64 0, i64 %54
  %56 = load i64, ptr %4, align 8, !tbaa !9
  %57 = getelementptr inbounds nuw [16 x i8], ptr %55, i64 0, i64 %56
  store i8 -99, ptr %57, align 1, !tbaa !15
  br label %58

58:                                               ; preds = %53
  %59 = load i64, ptr %4, align 8, !tbaa !9
  %60 = add i64 %59, 1
  store i64 %60, ptr %4, align 8, !tbaa !9
  br label %49, !llvm.loop !16

61:                                               ; preds = %52
  br label %62

62:                                               ; preds = %61
  %63 = load i64, ptr %2, align 8, !tbaa !9
  %64 = add i64 %63, 1
  store i64 %64, ptr %2, align 8, !tbaa !9
  br label %44, !llvm.loop !17

65:                                               ; preds = %47
  call void @llvm.lifetime.start.p0(ptr %5) #2
  store i64 0, ptr %5, align 8, !tbaa !9
  br label %66

66:                                               ; preds = %73, %65
  %67 = load i64, ptr %5, align 8, !tbaa !9
  %68 = icmp ult i64 %67, 16
  br i1 %68, label %70, label %69

69:                                               ; preds = %66
  store i32 11, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #2
  br label %76

70:                                               ; preds = %66
  %71 = load i64, ptr %5, align 8, !tbaa !9
  %72 = getelementptr inbounds nuw [16 x i8], ptr @arr_2, i64 0, i64 %71
  store i8 1, ptr %72, align 1, !tbaa !18
  br label %73

73:                                               ; preds = %70
  %74 = load i64, ptr %5, align 8, !tbaa !9
  %75 = add i64 %74, 1
  store i64 %75, ptr %5, align 8, !tbaa !9
  br label %66, !llvm.loop !20

76:                                               ; preds = %69
  call void @llvm.lifetime.start.p0(ptr %6) #2
  store i64 0, ptr %6, align 8, !tbaa !9
  br label %77

77:                                               ; preds = %106, %76
  %78 = load i64, ptr %6, align 8, !tbaa !9
  %79 = icmp ult i64 %78, 16
  br i1 %79, label %81, label %80

80:                                               ; preds = %77
  store i32 14, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #2
  br label %109

81:                                               ; preds = %77
  call void @llvm.lifetime.start.p0(ptr %7) #2
  store i64 0, ptr %7, align 8, !tbaa !9
  br label %82

82:                                               ; preds = %102, %81
  %83 = load i64, ptr %7, align 8, !tbaa !9
  %84 = icmp ult i64 %83, 16
  br i1 %84, label %86, label %85

85:                                               ; preds = %82
  store i32 17, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #2
  br label %105

86:                                               ; preds = %82
  call void @llvm.lifetime.start.p0(ptr %8) #2
  store i64 0, ptr %8, align 8, !tbaa !9
  br label %87

87:                                               ; preds = %98, %86
  %88 = load i64, ptr %8, align 8, !tbaa !9
  %89 = icmp ult i64 %88, 16
  br i1 %89, label %91, label %90

90:                                               ; preds = %87
  store i32 20, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #2
  br label %101

91:                                               ; preds = %87
  %92 = load i64, ptr %6, align 8, !tbaa !9
  %93 = getelementptr inbounds nuw [16 x [16 x [16 x i64]]], ptr @arr_3, i64 0, i64 %92
  %94 = load i64, ptr %7, align 8, !tbaa !9
  %95 = getelementptr inbounds nuw [16 x [16 x i64]], ptr %93, i64 0, i64 %94
  %96 = load i64, ptr %8, align 8, !tbaa !9
  %97 = getelementptr inbounds nuw [16 x i64], ptr %95, i64 0, i64 %96
  store i64 -664518592282191176, ptr %97, align 8, !tbaa !21
  br label %98

98:                                               ; preds = %91
  %99 = load i64, ptr %8, align 8, !tbaa !9
  %100 = add i64 %99, 1
  store i64 %100, ptr %8, align 8, !tbaa !9
  br label %87, !llvm.loop !23

101:                                              ; preds = %90
  br label %102

102:                                              ; preds = %101
  %103 = load i64, ptr %7, align 8, !tbaa !9
  %104 = add i64 %103, 1
  store i64 %104, ptr %7, align 8, !tbaa !9
  br label %82, !llvm.loop !24

105:                                              ; preds = %85
  br label %106

106:                                              ; preds = %105
  %107 = load i64, ptr %6, align 8, !tbaa !9
  %108 = add i64 %107, 1
  store i64 %108, ptr %6, align 8, !tbaa !9
  br label %77, !llvm.loop !25

109:                                              ; preds = %80
  call void @llvm.lifetime.start.p0(ptr %9) #2
  store i64 0, ptr %9, align 8, !tbaa !9
  br label %110

110:                                              ; preds = %124, %109
  %111 = load i64, ptr %9, align 8, !tbaa !9
  %112 = icmp ult i64 %111, 17
  br i1 %112, label %114, label %113

113:                                              ; preds = %110
  store i32 23, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %9) #2
  br label %127

114:                                              ; preds = %110
  %115 = load i64, ptr %9, align 8, !tbaa !9
  %116 = urem i64 %115, 2
  %117 = icmp eq i64 %116, 0
  %118 = zext i1 %117 to i64
  %119 = select i1 %117, i32 1, i32 1
  %120 = icmp ne i32 %119, 0
  %121 = load i64, ptr %9, align 8, !tbaa !9
  %122 = getelementptr inbounds nuw [17 x i8], ptr @arr_8, i64 0, i64 %121
  %123 = zext i1 %120 to i8
  store i8 %123, ptr %122, align 1, !tbaa !18
  br label %124

124:                                              ; preds = %114
  %125 = load i64, ptr %9, align 8, !tbaa !9
  %126 = add i64 %125, 1
  store i64 %126, ptr %9, align 8, !tbaa !9
  br label %110, !llvm.loop !26

127:                                              ; preds = %113
  call void @llvm.lifetime.start.p0(ptr %10) #2
  store i64 0, ptr %10, align 8, !tbaa !9
  br label %128

128:                                              ; preds = %135, %127
  %129 = load i64, ptr %10, align 8, !tbaa !9
  %130 = icmp ult i64 %129, 17
  br i1 %130, label %132, label %131

131:                                              ; preds = %128
  store i32 26, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %10) #2
  br label %138

132:                                              ; preds = %128
  %133 = load i64, ptr %10, align 8, !tbaa !9
  %134 = getelementptr inbounds nuw [17 x i64], ptr @arr_9, i64 0, i64 %133
  store i64 8067777059786506720, ptr %134, align 8, !tbaa !21
  br label %135

135:                                              ; preds = %132
  %136 = load i64, ptr %10, align 8, !tbaa !9
  %137 = add i64 %136, 1
  store i64 %137, ptr %10, align 8, !tbaa !9
  br label %128, !llvm.loop !27

138:                                              ; preds = %131
  call void @llvm.lifetime.start.p0(ptr %11) #2
  store i64 0, ptr %11, align 8, !tbaa !9
  br label %139

139:                                              ; preds = %151, %138
  %140 = load i64, ptr %11, align 8, !tbaa !9
  %141 = icmp ult i64 %140, 17
  br i1 %141, label %143, label %142

142:                                              ; preds = %139
  store i32 29, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %11) #2
  br label %154

143:                                              ; preds = %139
  %144 = load i64, ptr %11, align 8, !tbaa !9
  %145 = urem i64 %144, 2
  %146 = icmp eq i64 %145, 0
  %147 = zext i1 %146 to i64
  %148 = select i1 %146, i64 4914385011926591075, i64 -8212262204961076923
  %149 = load i64, ptr %11, align 8, !tbaa !9
  %150 = getelementptr inbounds nuw [17 x i64], ptr @arr_10, i64 0, i64 %149
  store i64 %148, ptr %150, align 8, !tbaa !21
  br label %151

151:                                              ; preds = %143
  %152 = load i64, ptr %11, align 8, !tbaa !9
  %153 = add i64 %152, 1
  store i64 %153, ptr %11, align 8, !tbaa !9
  br label %139, !llvm.loop !28

154:                                              ; preds = %142
  call void @llvm.lifetime.start.p0(ptr %12) #2
  store i64 0, ptr %12, align 8, !tbaa !9
  br label %155

155:                                              ; preds = %162, %154
  %156 = load i64, ptr %12, align 8, !tbaa !9
  %157 = icmp ult i64 %156, 17
  br i1 %157, label %159, label %158

158:                                              ; preds = %155
  store i32 32, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %12) #2
  br label %165

159:                                              ; preds = %155
  %160 = load i64, ptr %12, align 8, !tbaa !9
  %161 = getelementptr inbounds nuw [17 x i8], ptr @arr_11, i64 0, i64 %160
  store i8 0, ptr %161, align 1, !tbaa !18
  br label %162

162:                                              ; preds = %159
  %163 = load i64, ptr %12, align 8, !tbaa !9
  %164 = add i64 %163, 1
  store i64 %164, ptr %12, align 8, !tbaa !9
  br label %155, !llvm.loop !29

165:                                              ; preds = %158
  call void @llvm.lifetime.start.p0(ptr %13) #2
  store i64 0, ptr %13, align 8, !tbaa !9
  br label %166

166:                                              ; preds = %195, %165
  %167 = load i64, ptr %13, align 8, !tbaa !9
  %168 = icmp ult i64 %167, 17
  br i1 %168, label %170, label %169

169:                                              ; preds = %166
  store i32 35, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %13) #2
  br label %198

170:                                              ; preds = %166
  call void @llvm.lifetime.start.p0(ptr %14) #2
  store i64 0, ptr %14, align 8, !tbaa !9
  br label %171

171:                                              ; preds = %191, %170
  %172 = load i64, ptr %14, align 8, !tbaa !9
  %173 = icmp ult i64 %172, 17
  br i1 %173, label %175, label %174

174:                                              ; preds = %171
  store i32 38, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %14) #2
  br label %194

175:                                              ; preds = %171
  call void @llvm.lifetime.start.p0(ptr %15) #2
  store i64 0, ptr %15, align 8, !tbaa !9
  br label %176

176:                                              ; preds = %187, %175
  %177 = load i64, ptr %15, align 8, !tbaa !9
  %178 = icmp ult i64 %177, 17
  br i1 %178, label %180, label %179

179:                                              ; preds = %176
  store i32 41, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %15) #2
  br label %190

180:                                              ; preds = %176
  %181 = load i64, ptr %13, align 8, !tbaa !9
  %182 = getelementptr inbounds nuw [17 x [17 x [17 x i16]]], ptr @arr_12, i64 0, i64 %181
  %183 = load i64, ptr %14, align 8, !tbaa !9
  %184 = getelementptr inbounds nuw [17 x [17 x i16]], ptr %182, i64 0, i64 %183
  %185 = load i64, ptr %15, align 8, !tbaa !9
  %186 = getelementptr inbounds nuw [17 x i16], ptr %184, i64 0, i64 %185
  store i16 7611, ptr %186, align 2, !tbaa !11
  br label %187

187:                                              ; preds = %180
  %188 = load i64, ptr %15, align 8, !tbaa !9
  %189 = add i64 %188, 1
  store i64 %189, ptr %15, align 8, !tbaa !9
  br label %176, !llvm.loop !30

190:                                              ; preds = %179
  br label %191

191:                                              ; preds = %190
  %192 = load i64, ptr %14, align 8, !tbaa !9
  %193 = add i64 %192, 1
  store i64 %193, ptr %14, align 8, !tbaa !9
  br label %171, !llvm.loop !31

194:                                              ; preds = %174
  br label %195

195:                                              ; preds = %194
  %196 = load i64, ptr %13, align 8, !tbaa !9
  %197 = add i64 %196, 1
  store i64 %197, ptr %13, align 8, !tbaa !9
  br label %166, !llvm.loop !32

198:                                              ; preds = %169
  call void @llvm.lifetime.start.p0(ptr %16) #2
  store i64 0, ptr %16, align 8, !tbaa !9
  br label %199

199:                                              ; preds = %212, %198
  %200 = load i64, ptr %16, align 8, !tbaa !9
  %201 = icmp ult i64 %200, 17
  br i1 %201, label %203, label %202

202:                                              ; preds = %199
  store i32 44, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %16) #2
  br label %215

203:                                              ; preds = %199
  %204 = load i64, ptr %16, align 8, !tbaa !9
  %205 = urem i64 %204, 2
  %206 = icmp eq i64 %205, 0
  %207 = zext i1 %206 to i64
  %208 = select i1 %206, i32 7042, i32 57776
  %209 = trunc i32 %208 to i16
  %210 = load i64, ptr %16, align 8, !tbaa !9
  %211 = getelementptr inbounds nuw [17 x i16], ptr @arr_14, i64 0, i64 %210
  store i16 %209, ptr %211, align 2, !tbaa !11
  br label %212

212:                                              ; preds = %203
  %213 = load i64, ptr %16, align 8, !tbaa !9
  %214 = add i64 %213, 1
  store i64 %214, ptr %16, align 8, !tbaa !9
  br label %199, !llvm.loop !33

215:                                              ; preds = %202
  call void @llvm.lifetime.start.p0(ptr %17) #2
  store i64 0, ptr %17, align 8, !tbaa !9
  br label %216

216:                                              ; preds = %230, %215
  %217 = load i64, ptr %17, align 8, !tbaa !9
  %218 = icmp ult i64 %217, 17
  br i1 %218, label %220, label %219

219:                                              ; preds = %216
  store i32 47, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %17) #2
  br label %233

220:                                              ; preds = %216
  %221 = load i64, ptr %17, align 8, !tbaa !9
  %222 = urem i64 %221, 2
  %223 = icmp eq i64 %222, 0
  %224 = zext i1 %223 to i64
  %225 = select i1 %223, i32 1, i32 0
  %226 = icmp ne i32 %225, 0
  %227 = load i64, ptr %17, align 8, !tbaa !9
  %228 = getelementptr inbounds nuw [17 x i8], ptr @arr_19, i64 0, i64 %227
  %229 = zext i1 %226 to i8
  store i8 %229, ptr %228, align 1, !tbaa !18
  br label %230

230:                                              ; preds = %220
  %231 = load i64, ptr %17, align 8, !tbaa !9
  %232 = add i64 %231, 1
  store i64 %232, ptr %17, align 8, !tbaa !9
  br label %216, !llvm.loop !34

233:                                              ; preds = %219
  call void @llvm.lifetime.start.p0(ptr %18) #2
  store i64 0, ptr %18, align 8, !tbaa !9
  br label %234

234:                                              ; preds = %252, %233
  %235 = load i64, ptr %18, align 8, !tbaa !9
  %236 = icmp ult i64 %235, 16
  br i1 %236, label %238, label %237

237:                                              ; preds = %234
  store i32 50, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %18) #2
  br label %255

238:                                              ; preds = %234
  call void @llvm.lifetime.start.p0(ptr %19) #2
  store i64 0, ptr %19, align 8, !tbaa !9
  br label %239

239:                                              ; preds = %248, %238
  %240 = load i64, ptr %19, align 8, !tbaa !9
  %241 = icmp ult i64 %240, 16
  br i1 %241, label %243, label %242

242:                                              ; preds = %239
  store i32 53, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %19) #2
  br label %251

243:                                              ; preds = %239
  %244 = load i64, ptr %18, align 8, !tbaa !9
  %245 = getelementptr inbounds nuw [16 x [16 x i64]], ptr @arr_5, i64 0, i64 %244
  %246 = load i64, ptr %19, align 8, !tbaa !9
  %247 = getelementptr inbounds nuw [16 x i64], ptr %245, i64 0, i64 %246
  store i64 4907507950795768915, ptr %247, align 8, !tbaa !21
  br label %248

248:                                              ; preds = %243
  %249 = load i64, ptr %19, align 8, !tbaa !9
  %250 = add i64 %249, 1
  store i64 %250, ptr %19, align 8, !tbaa !9
  br label %239, !llvm.loop !35

251:                                              ; preds = %242
  br label %252

252:                                              ; preds = %251
  %253 = load i64, ptr %18, align 8, !tbaa !9
  %254 = add i64 %253, 1
  store i64 %254, ptr %18, align 8, !tbaa !9
  br label %234, !llvm.loop !36

255:                                              ; preds = %237
  call void @llvm.lifetime.start.p0(ptr %20) #2
  store i64 0, ptr %20, align 8, !tbaa !9
  br label %256

256:                                              ; preds = %274, %255
  %257 = load i64, ptr %20, align 8, !tbaa !9
  %258 = icmp ult i64 %257, 16
  br i1 %258, label %260, label %259

259:                                              ; preds = %256
  store i32 56, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %20) #2
  br label %277

260:                                              ; preds = %256
  call void @llvm.lifetime.start.p0(ptr %21) #2
  store i64 0, ptr %21, align 8, !tbaa !9
  br label %261

261:                                              ; preds = %270, %260
  %262 = load i64, ptr %21, align 8, !tbaa !9
  %263 = icmp ult i64 %262, 16
  br i1 %263, label %265, label %264

264:                                              ; preds = %261
  store i32 59, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %21) #2
  br label %273

265:                                              ; preds = %261
  %266 = load i64, ptr %20, align 8, !tbaa !9
  %267 = getelementptr inbounds nuw [16 x [16 x i64]], ptr @arr_6, i64 0, i64 %266
  %268 = load i64, ptr %21, align 8, !tbaa !9
  %269 = getelementptr inbounds nuw [16 x i64], ptr %267, i64 0, i64 %268
  store i64 1540980353550433875, ptr %269, align 8, !tbaa !21
  br label %270

270:                                              ; preds = %265
  %271 = load i64, ptr %21, align 8, !tbaa !9
  %272 = add i64 %271, 1
  store i64 %272, ptr %21, align 8, !tbaa !9
  br label %261, !llvm.loop !37

273:                                              ; preds = %264
  br label %274

274:                                              ; preds = %273
  %275 = load i64, ptr %20, align 8, !tbaa !9
  %276 = add i64 %275, 1
  store i64 %276, ptr %20, align 8, !tbaa !9
  br label %256, !llvm.loop !38

277:                                              ; preds = %259
  call void @llvm.lifetime.start.p0(ptr %22) #2
  store i64 0, ptr %22, align 8, !tbaa !9
  br label %278

278:                                              ; preds = %296, %277
  %279 = load i64, ptr %22, align 8, !tbaa !9
  %280 = icmp ult i64 %279, 16
  br i1 %280, label %282, label %281

281:                                              ; preds = %278
  store i32 62, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %22) #2
  br label %299

282:                                              ; preds = %278
  call void @llvm.lifetime.start.p0(ptr %23) #2
  store i64 0, ptr %23, align 8, !tbaa !9
  br label %283

283:                                              ; preds = %292, %282
  %284 = load i64, ptr %23, align 8, !tbaa !9
  %285 = icmp ult i64 %284, 16
  br i1 %285, label %287, label %286

286:                                              ; preds = %283
  store i32 65, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %23) #2
  br label %295

287:                                              ; preds = %283
  %288 = load i64, ptr %22, align 8, !tbaa !9
  %289 = getelementptr inbounds nuw [16 x [16 x i64]], ptr @arr_7, i64 0, i64 %288
  %290 = load i64, ptr %23, align 8, !tbaa !9
  %291 = getelementptr inbounds nuw [16 x i64], ptr %289, i64 0, i64 %290
  store i64 -6664957982276887872, ptr %291, align 8, !tbaa !21
  br label %292

292:                                              ; preds = %287
  %293 = load i64, ptr %23, align 8, !tbaa !9
  %294 = add i64 %293, 1
  store i64 %294, ptr %23, align 8, !tbaa !9
  br label %283, !llvm.loop !39

295:                                              ; preds = %286
  br label %296

296:                                              ; preds = %295
  %297 = load i64, ptr %22, align 8, !tbaa !9
  %298 = add i64 %297, 1
  store i64 %298, ptr %22, align 8, !tbaa !9
  br label %278, !llvm.loop !40

299:                                              ; preds = %281
  call void @llvm.lifetime.start.p0(ptr %24) #2
  store i64 0, ptr %24, align 8, !tbaa !9
  br label %300

300:                                              ; preds = %335, %299
  %301 = load i64, ptr %24, align 8, !tbaa !9
  %302 = icmp ult i64 %301, 17
  br i1 %302, label %304, label %303

303:                                              ; preds = %300
  store i32 68, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %24) #2
  br label %338

304:                                              ; preds = %300
  call void @llvm.lifetime.start.p0(ptr %25) #2
  store i64 0, ptr %25, align 8, !tbaa !9
  br label %305

305:                                              ; preds = %331, %304
  %306 = load i64, ptr %25, align 8, !tbaa !9
  %307 = icmp ult i64 %306, 17
  br i1 %307, label %309, label %308

308:                                              ; preds = %305
  store i32 71, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %25) #2
  br label %334

309:                                              ; preds = %305
  call void @llvm.lifetime.start.p0(ptr %26) #2
  store i64 0, ptr %26, align 8, !tbaa !9
  br label %310

310:                                              ; preds = %327, %309
  %311 = load i64, ptr %26, align 8, !tbaa !9
  %312 = icmp ult i64 %311, 17
  br i1 %312, label %314, label %313

313:                                              ; preds = %310
  store i32 74, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %26) #2
  br label %330

314:                                              ; preds = %310
  %315 = load i64, ptr %26, align 8, !tbaa !9
  %316 = urem i64 %315, 2
  %317 = icmp eq i64 %316, 0
  %318 = zext i1 %317 to i64
  %319 = select i1 %317, i32 48038, i32 10105
  %320 = trunc i32 %319 to i16
  %321 = load i64, ptr %24, align 8, !tbaa !9
  %322 = getelementptr inbounds nuw [17 x [17 x [17 x i16]]], ptr @arr_13, i64 0, i64 %321
  %323 = load i64, ptr %25, align 8, !tbaa !9
  %324 = getelementptr inbounds nuw [17 x [17 x i16]], ptr %322, i64 0, i64 %323
  %325 = load i64, ptr %26, align 8, !tbaa !9
  %326 = getelementptr inbounds nuw [17 x i16], ptr %324, i64 0, i64 %325
  store i16 %320, ptr %326, align 2, !tbaa !11
  br label %327

327:                                              ; preds = %314
  %328 = load i64, ptr %26, align 8, !tbaa !9
  %329 = add i64 %328, 1
  store i64 %329, ptr %26, align 8, !tbaa !9
  br label %310, !llvm.loop !41

330:                                              ; preds = %313
  br label %331

331:                                              ; preds = %330
  %332 = load i64, ptr %25, align 8, !tbaa !9
  %333 = add i64 %332, 1
  store i64 %333, ptr %25, align 8, !tbaa !9
  br label %305, !llvm.loop !42

334:                                              ; preds = %308
  br label %335

335:                                              ; preds = %334
  %336 = load i64, ptr %24, align 8, !tbaa !9
  %337 = add i64 %336, 1
  store i64 %337, ptr %24, align 8, !tbaa !9
  br label %300, !llvm.loop !43

338:                                              ; preds = %303
  call void @llvm.lifetime.start.p0(ptr %27) #2
  store i64 0, ptr %27, align 8, !tbaa !9
  br label %339

339:                                              ; preds = %384, %338
  %340 = load i64, ptr %27, align 8, !tbaa !9
  %341 = icmp ult i64 %340, 17
  br i1 %341, label %343, label %342

342:                                              ; preds = %339
  store i32 77, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %27) #2
  br label %387

343:                                              ; preds = %339
  call void @llvm.lifetime.start.p0(ptr %28) #2
  store i64 0, ptr %28, align 8, !tbaa !9
  br label %344

344:                                              ; preds = %380, %343
  %345 = load i64, ptr %28, align 8, !tbaa !9
  %346 = icmp ult i64 %345, 17
  br i1 %346, label %348, label %347

347:                                              ; preds = %344
  store i32 80, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %28) #2
  br label %383

348:                                              ; preds = %344
  call void @llvm.lifetime.start.p0(ptr %29) #2
  store i64 0, ptr %29, align 8, !tbaa !9
  br label %349

349:                                              ; preds = %376, %348
  %350 = load i64, ptr %29, align 8, !tbaa !9
  %351 = icmp ult i64 %350, 17
  br i1 %351, label %353, label %352

352:                                              ; preds = %349
  store i32 83, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %29) #2
  br label %379

353:                                              ; preds = %349
  call void @llvm.lifetime.start.p0(ptr %30) #2
  store i64 0, ptr %30, align 8, !tbaa !9
  br label %354

354:                                              ; preds = %372, %353
  %355 = load i64, ptr %30, align 8, !tbaa !9
  %356 = icmp ult i64 %355, 17
  br i1 %356, label %358, label %357

357:                                              ; preds = %354
  store i32 86, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %30) #2
  br label %375

358:                                              ; preds = %354
  %359 = load i64, ptr %30, align 8, !tbaa !9
  %360 = urem i64 %359, 2
  %361 = icmp eq i64 %360, 0
  %362 = zext i1 %361 to i64
  %363 = select i1 %361, i32 2095950082, i32 1326709986
  %364 = load i64, ptr %27, align 8, !tbaa !9
  %365 = getelementptr inbounds nuw [17 x [17 x [17 x [17 x i32]]]], ptr @arr_21, i64 0, i64 %364
  %366 = load i64, ptr %28, align 8, !tbaa !9
  %367 = getelementptr inbounds nuw [17 x [17 x [17 x i32]]], ptr %365, i64 0, i64 %366
  %368 = load i64, ptr %29, align 8, !tbaa !9
  %369 = getelementptr inbounds nuw [17 x [17 x i32]], ptr %367, i64 0, i64 %368
  %370 = load i64, ptr %30, align 8, !tbaa !9
  %371 = getelementptr inbounds nuw [17 x i32], ptr %369, i64 0, i64 %370
  store i32 %363, ptr %371, align 4, !tbaa !44
  br label %372

372:                                              ; preds = %358
  %373 = load i64, ptr %30, align 8, !tbaa !9
  %374 = add i64 %373, 1
  store i64 %374, ptr %30, align 8, !tbaa !9
  br label %354, !llvm.loop !45

375:                                              ; preds = %357
  br label %376

376:                                              ; preds = %375
  %377 = load i64, ptr %29, align 8, !tbaa !9
  %378 = add i64 %377, 1
  store i64 %378, ptr %29, align 8, !tbaa !9
  br label %349, !llvm.loop !46

379:                                              ; preds = %352
  br label %380

380:                                              ; preds = %379
  %381 = load i64, ptr %28, align 8, !tbaa !9
  %382 = add i64 %381, 1
  store i64 %382, ptr %28, align 8, !tbaa !9
  br label %344, !llvm.loop !47

383:                                              ; preds = %347
  br label %384

384:                                              ; preds = %383
  %385 = load i64, ptr %27, align 8, !tbaa !9
  %386 = add i64 %385, 1
  store i64 %386, ptr %27, align 8, !tbaa !9
  br label %339, !llvm.loop !48

387:                                              ; preds = %342
  call void @llvm.lifetime.start.p0(ptr %31) #2
  store i64 0, ptr %31, align 8, !tbaa !9
  br label %388

388:                                              ; preds = %413, %387
  %389 = load i64, ptr %31, align 8, !tbaa !9
  %390 = icmp ult i64 %389, 17
  br i1 %390, label %392, label %391

391:                                              ; preds = %388
  store i32 89, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %31) #2
  br label %416

392:                                              ; preds = %388
  call void @llvm.lifetime.start.p0(ptr %32) #2
  store i64 0, ptr %32, align 8, !tbaa !9
  br label %393

393:                                              ; preds = %409, %392
  %394 = load i64, ptr %32, align 8, !tbaa !9
  %395 = icmp ult i64 %394, 17
  br i1 %395, label %397, label %396

396:                                              ; preds = %393
  store i32 92, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %32) #2
  br label %412

397:                                              ; preds = %393
  %398 = load i64, ptr %31, align 8, !tbaa !9
  %399 = urem i64 %398, 2
  %400 = icmp eq i64 %399, 0
  %401 = zext i1 %400 to i64
  %402 = select i1 %400, i32 1, i32 0
  %403 = icmp ne i32 %402, 0
  %404 = load i64, ptr %31, align 8, !tbaa !9
  %405 = getelementptr inbounds nuw [17 x [17 x i8]], ptr @arr_22, i64 0, i64 %404
  %406 = load i64, ptr %32, align 8, !tbaa !9
  %407 = getelementptr inbounds nuw [17 x i8], ptr %405, i64 0, i64 %406
  %408 = zext i1 %403 to i8
  store i8 %408, ptr %407, align 1, !tbaa !18
  br label %409

409:                                              ; preds = %397
  %410 = load i64, ptr %32, align 8, !tbaa !9
  %411 = add i64 %410, 1
  store i64 %411, ptr %32, align 8, !tbaa !9
  br label %393, !llvm.loop !49

412:                                              ; preds = %396
  br label %413

413:                                              ; preds = %412
  %414 = load i64, ptr %31, align 8, !tbaa !9
  %415 = add i64 %414, 1
  store i64 %415, ptr %31, align 8, !tbaa !9
  br label %388, !llvm.loop !50

416:                                              ; preds = %391
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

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
!10 = !{!"long", !4, i64 0}
!11 = !{!12, !12, i64 0}
!12 = !{!"short", !4, i64 0}
!13 = distinct !{!13, !14}
!14 = !{!"llvm.loop.mustprogress"}
!15 = !{!4, !4, i64 0}
!16 = distinct !{!16, !14}
!17 = distinct !{!17, !14}
!18 = !{!19, !19, i64 0}
!19 = !{!"_Bool", !4, i64 0}
!20 = distinct !{!20, !14}
!21 = !{!22, !22, i64 0}
!22 = !{!"long long", !4, i64 0}
!23 = distinct !{!23, !14}
!24 = distinct !{!24, !14}
!25 = distinct !{!25, !14}
!26 = distinct !{!26, !14}
!27 = distinct !{!27, !14}
!28 = distinct !{!28, !14}
!29 = distinct !{!29, !14}
!30 = distinct !{!30, !14}
!31 = distinct !{!31, !14}
!32 = distinct !{!32, !14}
!33 = distinct !{!33, !14}
!34 = distinct !{!34, !14}
!35 = distinct !{!35, !14}
!36 = distinct !{!36, !14}
!37 = distinct !{!37, !14}
!38 = distinct !{!38, !14}
!39 = distinct !{!39, !14}
!40 = distinct !{!40, !14}
!41 = distinct !{!41, !14}
!42 = distinct !{!42, !14}
!43 = distinct !{!43, !14}
!44 = !{!3, !3, i64 0}
!45 = distinct !{!45, !14}
!46 = distinct !{!46, !14}
!47 = distinct !{!47, !14}
!48 = distinct !{!48, !14}
!49 = distinct !{!49, !14}
!50 = distinct !{!50, !14}
