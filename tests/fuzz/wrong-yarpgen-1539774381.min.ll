; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-23/best.ll'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@seed = global i64 0, align 8
@var_0 = global i32 2037277897, align 4
@var_1 = global i16 25377, align 2
@var_2 = global i32 -714169789, align 4
@var_3 = global i64 2675316487549387591, align 8
@var_4 = global i64 -3967305539560409229, align 8
@var_5 = global i64 7969089198520984047, align 8
@var_6 = global i16 9649, align 2
@var_7 = global i32 2005106045, align 4
@var_8 = global i8 1, align 1
@var_9 = global i32 -992123599, align 4
@zero = global i32 0, align 4
@arr_0 = global [16 x i16] zeroinitializer, align 16
@arr_1 = global [16 x [16 x i8]] zeroinitializer, align 16
@arr_2 = global [16 x i8] zeroinitializer, align 16
@arr_3 = global [16 x [16 x [16 x i64]]] zeroinitializer, align 16
@arr_8 = global [17 x i8] zeroinitializer, align 16
@arr_9 = global [17 x i64] zeroinitializer, align 16
@arr_10 = global [17 x i64] zeroinitializer, align 16
@arr_11 = global [17 x i8] zeroinitializer, align 16
@arr_12 = global [17 x [17 x [17 x i16]]] zeroinitializer, align 16
@arr_14 = global [17 x i16] zeroinitializer, align 16
@arr_19 = global [17 x i8] zeroinitializer, align 16
@.str = constant [6 x i8] c"%llu\0A\00", align 1
@var_10 = global i64 413002026271803050, align 8
@arr_5 = global [16 x [16 x i64]] zeroinitializer, align 16
@arr_6 = global [16 x [16 x i64]] zeroinitializer, align 16
@arr_7 = global [16 x [16 x i64]] zeroinitializer, align 16
@var_11 = global i16 -31451, align 2
@var_12 = global i16 -9379, align 2
@var_13 = global i8 -73, align 1
@var_14 = global i8 0, align 1
@var_15 = global i64 -4949048851441650215, align 8
@var_16 = global i8 -38, align 1
@arr_13 = global [17 x [17 x [17 x i16]]] zeroinitializer, align 16
@var_17 = global i16 -24172, align 2
@arr_21 = global [17 x [17 x [17 x [17 x i32]]]] zeroinitializer, align 16
@arr_22 = global [17 x [17 x i8]] zeroinitializer, align 16
@var_18 = global i16 -17745, align 2
@var_19 = global i32 -1186766218, align 4

; Function Attrs: nounwind sspstrong uwtable
define void @hash(ptr noundef %0, i64 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store ptr %0, ptr %3, align 8, !tbaa !9
  store i64 %1, ptr %4, align 8, !tbaa !12
  %5 = load i64, ptr %4, align 8, !tbaa !12
  %6 = add i64 %5, 2654435769
  %7 = load ptr, ptr %3, align 8, !tbaa !9
  %8 = load i64, ptr %7, align 8, !tbaa !12
  %9 = shl i64 %8, 6
  %10 = add i64 %6, %9
  %11 = load ptr, ptr %3, align 8, !tbaa !9
  %12 = load i64, ptr %11, align 8, !tbaa !12
  %13 = lshr i64 %12, 2
  %14 = add i64 %10, %13
  %15 = load ptr, ptr %3, align 8, !tbaa !9
  %16 = load i64, ptr %15, align 8, !tbaa !12
  %17 = xor i64 %16, %14
  store i64 %17, ptr %15, align 8, !tbaa !12
  ret void
}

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
  call void @llvm.lifetime.start.p0(ptr %1) #3
  store i64 0, ptr %1, align 8, !tbaa !14
  br label %33

33:                                               ; preds = %40, %0
  %34 = load i64, ptr %1, align 8, !tbaa !14
  %35 = icmp ult i64 %34, 16
  br i1 %35, label %37, label %36

36:                                               ; preds = %33
  call void @llvm.lifetime.end.p0(ptr %1) #3
  br label %43

37:                                               ; preds = %33
  %38 = load i64, ptr %1, align 8, !tbaa !14
  %39 = getelementptr inbounds nuw [16 x i16], ptr @arr_0, i64 0, i64 %38
  store i16 24793, ptr %39, align 2, !tbaa !16
  br label %40

40:                                               ; preds = %37
  %41 = load i64, ptr %1, align 8, !tbaa !14
  %42 = add i64 %41, 1
  store i64 %42, ptr %1, align 8, !tbaa !14
  br label %33, !llvm.loop !18

43:                                               ; preds = %36
  call void @llvm.lifetime.start.p0(ptr %2) #3
  store i64 0, ptr %2, align 8, !tbaa !14
  br label %44

44:                                               ; preds = %62, %43
  %45 = load i64, ptr %2, align 8, !tbaa !14
  %46 = icmp ult i64 %45, 16
  br i1 %46, label %48, label %47

47:                                               ; preds = %44
  store i32 5, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %2) #3
  br label %65

48:                                               ; preds = %44
  call void @llvm.lifetime.start.p0(ptr %4) #3
  store i64 0, ptr %4, align 8, !tbaa !14
  br label %49

49:                                               ; preds = %58, %48
  %50 = load i64, ptr %4, align 8, !tbaa !14
  %51 = icmp ult i64 %50, 16
  br i1 %51, label %53, label %52

52:                                               ; preds = %49
  store i32 8, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #3
  br label %61

53:                                               ; preds = %49
  %54 = load i64, ptr %2, align 8, !tbaa !14
  %55 = getelementptr inbounds nuw [16 x [16 x i8]], ptr @arr_1, i64 0, i64 %54
  %56 = load i64, ptr %4, align 8, !tbaa !14
  %57 = getelementptr inbounds nuw [16 x i8], ptr %55, i64 0, i64 %56
  store i8 -99, ptr %57, align 1, !tbaa !20
  br label %58

58:                                               ; preds = %53
  %59 = load i64, ptr %4, align 8, !tbaa !14
  %60 = add i64 %59, 1
  store i64 %60, ptr %4, align 8, !tbaa !14
  br label %49, !llvm.loop !21

61:                                               ; preds = %52
  br label %62

62:                                               ; preds = %61
  %63 = load i64, ptr %2, align 8, !tbaa !14
  %64 = add i64 %63, 1
  store i64 %64, ptr %2, align 8, !tbaa !14
  br label %44, !llvm.loop !22

65:                                               ; preds = %47
  call void @llvm.lifetime.start.p0(ptr %5) #3
  store i64 0, ptr %5, align 8, !tbaa !14
  br label %66

66:                                               ; preds = %73, %65
  %67 = load i64, ptr %5, align 8, !tbaa !14
  %68 = icmp ult i64 %67, 16
  br i1 %68, label %70, label %69

69:                                               ; preds = %66
  store i32 11, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #3
  br label %76

70:                                               ; preds = %66
  %71 = load i64, ptr %5, align 8, !tbaa !14
  %72 = getelementptr inbounds nuw [16 x i8], ptr @arr_2, i64 0, i64 %71
  store i8 1, ptr %72, align 1, !tbaa !23
  br label %73

73:                                               ; preds = %70
  %74 = load i64, ptr %5, align 8, !tbaa !14
  %75 = add i64 %74, 1
  store i64 %75, ptr %5, align 8, !tbaa !14
  br label %66, !llvm.loop !25

76:                                               ; preds = %69
  call void @llvm.lifetime.start.p0(ptr %6) #3
  store i64 0, ptr %6, align 8, !tbaa !14
  br label %77

77:                                               ; preds = %106, %76
  %78 = load i64, ptr %6, align 8, !tbaa !14
  %79 = icmp ult i64 %78, 16
  br i1 %79, label %81, label %80

80:                                               ; preds = %77
  store i32 14, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #3
  br label %109

81:                                               ; preds = %77
  call void @llvm.lifetime.start.p0(ptr %7) #3
  store i64 0, ptr %7, align 8, !tbaa !14
  br label %82

82:                                               ; preds = %102, %81
  %83 = load i64, ptr %7, align 8, !tbaa !14
  %84 = icmp ult i64 %83, 16
  br i1 %84, label %86, label %85

85:                                               ; preds = %82
  store i32 17, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #3
  br label %105

86:                                               ; preds = %82
  call void @llvm.lifetime.start.p0(ptr %8) #3
  store i64 0, ptr %8, align 8, !tbaa !14
  br label %87

87:                                               ; preds = %98, %86
  %88 = load i64, ptr %8, align 8, !tbaa !14
  %89 = icmp ult i64 %88, 16
  br i1 %89, label %91, label %90

90:                                               ; preds = %87
  store i32 20, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #3
  br label %101

91:                                               ; preds = %87
  %92 = load i64, ptr %6, align 8, !tbaa !14
  %93 = getelementptr inbounds nuw [16 x [16 x [16 x i64]]], ptr @arr_3, i64 0, i64 %92
  %94 = load i64, ptr %7, align 8, !tbaa !14
  %95 = getelementptr inbounds nuw [16 x [16 x i64]], ptr %93, i64 0, i64 %94
  %96 = load i64, ptr %8, align 8, !tbaa !14
  %97 = getelementptr inbounds nuw [16 x i64], ptr %95, i64 0, i64 %96
  store i64 -664518592282191176, ptr %97, align 8, !tbaa !12
  br label %98

98:                                               ; preds = %91
  %99 = load i64, ptr %8, align 8, !tbaa !14
  %100 = add i64 %99, 1
  store i64 %100, ptr %8, align 8, !tbaa !14
  br label %87, !llvm.loop !26

101:                                              ; preds = %90
  br label %102

102:                                              ; preds = %101
  %103 = load i64, ptr %7, align 8, !tbaa !14
  %104 = add i64 %103, 1
  store i64 %104, ptr %7, align 8, !tbaa !14
  br label %82, !llvm.loop !27

105:                                              ; preds = %85
  br label %106

106:                                              ; preds = %105
  %107 = load i64, ptr %6, align 8, !tbaa !14
  %108 = add i64 %107, 1
  store i64 %108, ptr %6, align 8, !tbaa !14
  br label %77, !llvm.loop !28

109:                                              ; preds = %80
  call void @llvm.lifetime.start.p0(ptr %9) #3
  store i64 0, ptr %9, align 8, !tbaa !14
  br label %110

110:                                              ; preds = %124, %109
  %111 = load i64, ptr %9, align 8, !tbaa !14
  %112 = icmp ult i64 %111, 17
  br i1 %112, label %114, label %113

113:                                              ; preds = %110
  store i32 23, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %9) #3
  br label %127

114:                                              ; preds = %110
  %115 = load i64, ptr %9, align 8, !tbaa !14
  %116 = urem i64 %115, 2
  %117 = icmp eq i64 %116, 0
  %118 = zext i1 %117 to i64
  %119 = select i1 %117, i32 1, i32 1
  %120 = icmp ne i32 %119, 0
  %121 = load i64, ptr %9, align 8, !tbaa !14
  %122 = getelementptr inbounds nuw [17 x i8], ptr @arr_8, i64 0, i64 %121
  %123 = zext i1 %120 to i8
  store i8 %123, ptr %122, align 1, !tbaa !23
  br label %124

124:                                              ; preds = %114
  %125 = load i64, ptr %9, align 8, !tbaa !14
  %126 = add i64 %125, 1
  store i64 %126, ptr %9, align 8, !tbaa !14
  br label %110, !llvm.loop !29

127:                                              ; preds = %113
  call void @llvm.lifetime.start.p0(ptr %10) #3
  store i64 0, ptr %10, align 8, !tbaa !14
  br label %128

128:                                              ; preds = %135, %127
  %129 = load i64, ptr %10, align 8, !tbaa !14
  %130 = icmp ult i64 %129, 17
  br i1 %130, label %132, label %131

131:                                              ; preds = %128
  store i32 26, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %10) #3
  br label %138

132:                                              ; preds = %128
  %133 = load i64, ptr %10, align 8, !tbaa !14
  %134 = getelementptr inbounds nuw [17 x i64], ptr @arr_9, i64 0, i64 %133
  store i64 8067777059786506720, ptr %134, align 8, !tbaa !12
  br label %135

135:                                              ; preds = %132
  %136 = load i64, ptr %10, align 8, !tbaa !14
  %137 = add i64 %136, 1
  store i64 %137, ptr %10, align 8, !tbaa !14
  br label %128, !llvm.loop !30

138:                                              ; preds = %131
  call void @llvm.lifetime.start.p0(ptr %11) #3
  store i64 0, ptr %11, align 8, !tbaa !14
  br label %139

139:                                              ; preds = %151, %138
  %140 = load i64, ptr %11, align 8, !tbaa !14
  %141 = icmp ult i64 %140, 17
  br i1 %141, label %143, label %142

142:                                              ; preds = %139
  store i32 29, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %11) #3
  br label %154

143:                                              ; preds = %139
  %144 = load i64, ptr %11, align 8, !tbaa !14
  %145 = urem i64 %144, 2
  %146 = icmp eq i64 %145, 0
  %147 = zext i1 %146 to i64
  %148 = select i1 %146, i64 4914385011926591075, i64 -8212262204961076923
  %149 = load i64, ptr %11, align 8, !tbaa !14
  %150 = getelementptr inbounds nuw [17 x i64], ptr @arr_10, i64 0, i64 %149
  store i64 %148, ptr %150, align 8, !tbaa !12
  br label %151

151:                                              ; preds = %143
  %152 = load i64, ptr %11, align 8, !tbaa !14
  %153 = add i64 %152, 1
  store i64 %153, ptr %11, align 8, !tbaa !14
  br label %139, !llvm.loop !31

154:                                              ; preds = %142
  call void @llvm.lifetime.start.p0(ptr %12) #3
  store i64 0, ptr %12, align 8, !tbaa !14
  br label %155

155:                                              ; preds = %162, %154
  %156 = load i64, ptr %12, align 8, !tbaa !14
  %157 = icmp ult i64 %156, 17
  br i1 %157, label %159, label %158

158:                                              ; preds = %155
  store i32 32, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %12) #3
  br label %165

159:                                              ; preds = %155
  %160 = load i64, ptr %12, align 8, !tbaa !14
  %161 = getelementptr inbounds nuw [17 x i8], ptr @arr_11, i64 0, i64 %160
  store i8 0, ptr %161, align 1, !tbaa !23
  br label %162

162:                                              ; preds = %159
  %163 = load i64, ptr %12, align 8, !tbaa !14
  %164 = add i64 %163, 1
  store i64 %164, ptr %12, align 8, !tbaa !14
  br label %155, !llvm.loop !32

165:                                              ; preds = %158
  call void @llvm.lifetime.start.p0(ptr %13) #3
  store i64 0, ptr %13, align 8, !tbaa !14
  br label %166

166:                                              ; preds = %195, %165
  %167 = load i64, ptr %13, align 8, !tbaa !14
  %168 = icmp ult i64 %167, 17
  br i1 %168, label %170, label %169

169:                                              ; preds = %166
  store i32 35, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %13) #3
  br label %198

170:                                              ; preds = %166
  call void @llvm.lifetime.start.p0(ptr %14) #3
  store i64 0, ptr %14, align 8, !tbaa !14
  br label %171

171:                                              ; preds = %191, %170
  %172 = load i64, ptr %14, align 8, !tbaa !14
  %173 = icmp ult i64 %172, 17
  br i1 %173, label %175, label %174

174:                                              ; preds = %171
  store i32 38, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %14) #3
  br label %194

175:                                              ; preds = %171
  call void @llvm.lifetime.start.p0(ptr %15) #3
  store i64 0, ptr %15, align 8, !tbaa !14
  br label %176

176:                                              ; preds = %187, %175
  %177 = load i64, ptr %15, align 8, !tbaa !14
  %178 = icmp ult i64 %177, 17
  br i1 %178, label %180, label %179

179:                                              ; preds = %176
  store i32 41, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %15) #3
  br label %190

180:                                              ; preds = %176
  %181 = load i64, ptr %13, align 8, !tbaa !14
  %182 = getelementptr inbounds nuw [17 x [17 x [17 x i16]]], ptr @arr_12, i64 0, i64 %181
  %183 = load i64, ptr %14, align 8, !tbaa !14
  %184 = getelementptr inbounds nuw [17 x [17 x i16]], ptr %182, i64 0, i64 %183
  %185 = load i64, ptr %15, align 8, !tbaa !14
  %186 = getelementptr inbounds nuw [17 x i16], ptr %184, i64 0, i64 %185
  store i16 7611, ptr %186, align 2, !tbaa !16
  br label %187

187:                                              ; preds = %180
  %188 = load i64, ptr %15, align 8, !tbaa !14
  %189 = add i64 %188, 1
  store i64 %189, ptr %15, align 8, !tbaa !14
  br label %176, !llvm.loop !33

190:                                              ; preds = %179
  br label %191

191:                                              ; preds = %190
  %192 = load i64, ptr %14, align 8, !tbaa !14
  %193 = add i64 %192, 1
  store i64 %193, ptr %14, align 8, !tbaa !14
  br label %171, !llvm.loop !34

194:                                              ; preds = %174
  br label %195

195:                                              ; preds = %194
  %196 = load i64, ptr %13, align 8, !tbaa !14
  %197 = add i64 %196, 1
  store i64 %197, ptr %13, align 8, !tbaa !14
  br label %166, !llvm.loop !35

198:                                              ; preds = %169
  call void @llvm.lifetime.start.p0(ptr %16) #3
  store i64 0, ptr %16, align 8, !tbaa !14
  br label %199

199:                                              ; preds = %212, %198
  %200 = load i64, ptr %16, align 8, !tbaa !14
  %201 = icmp ult i64 %200, 17
  br i1 %201, label %203, label %202

202:                                              ; preds = %199
  store i32 44, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %16) #3
  br label %215

203:                                              ; preds = %199
  %204 = load i64, ptr %16, align 8, !tbaa !14
  %205 = urem i64 %204, 2
  %206 = icmp eq i64 %205, 0
  %207 = zext i1 %206 to i64
  %208 = select i1 %206, i32 7042, i32 57776
  %209 = trunc i32 %208 to i16
  %210 = load i64, ptr %16, align 8, !tbaa !14
  %211 = getelementptr inbounds nuw [17 x i16], ptr @arr_14, i64 0, i64 %210
  store i16 %209, ptr %211, align 2, !tbaa !16
  br label %212

212:                                              ; preds = %203
  %213 = load i64, ptr %16, align 8, !tbaa !14
  %214 = add i64 %213, 1
  store i64 %214, ptr %16, align 8, !tbaa !14
  br label %199, !llvm.loop !36

215:                                              ; preds = %202
  call void @llvm.lifetime.start.p0(ptr %17) #3
  store i64 0, ptr %17, align 8, !tbaa !14
  br label %216

216:                                              ; preds = %230, %215
  %217 = load i64, ptr %17, align 8, !tbaa !14
  %218 = icmp ult i64 %217, 17
  br i1 %218, label %220, label %219

219:                                              ; preds = %216
  store i32 47, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %17) #3
  br label %233

220:                                              ; preds = %216
  %221 = load i64, ptr %17, align 8, !tbaa !14
  %222 = urem i64 %221, 2
  %223 = icmp eq i64 %222, 0
  %224 = zext i1 %223 to i64
  %225 = select i1 %223, i32 1, i32 0
  %226 = icmp ne i32 %225, 0
  %227 = load i64, ptr %17, align 8, !tbaa !14
  %228 = getelementptr inbounds nuw [17 x i8], ptr @arr_19, i64 0, i64 %227
  %229 = zext i1 %226 to i8
  store i8 %229, ptr %228, align 1, !tbaa !23
  br label %230

230:                                              ; preds = %220
  %231 = load i64, ptr %17, align 8, !tbaa !14
  %232 = add i64 %231, 1
  store i64 %232, ptr %17, align 8, !tbaa !14
  br label %216, !llvm.loop !37

233:                                              ; preds = %219
  call void @llvm.lifetime.start.p0(ptr %18) #3
  store i64 0, ptr %18, align 8, !tbaa !14
  br label %234

234:                                              ; preds = %252, %233
  %235 = load i64, ptr %18, align 8, !tbaa !14
  %236 = icmp ult i64 %235, 16
  br i1 %236, label %238, label %237

237:                                              ; preds = %234
  store i32 50, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %18) #3
  br label %255

238:                                              ; preds = %234
  call void @llvm.lifetime.start.p0(ptr %19) #3
  store i64 0, ptr %19, align 8, !tbaa !14
  br label %239

239:                                              ; preds = %248, %238
  %240 = load i64, ptr %19, align 8, !tbaa !14
  %241 = icmp ult i64 %240, 16
  br i1 %241, label %243, label %242

242:                                              ; preds = %239
  store i32 53, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %19) #3
  br label %251

243:                                              ; preds = %239
  %244 = load i64, ptr %18, align 8, !tbaa !14
  %245 = getelementptr inbounds nuw [16 x [16 x i64]], ptr @arr_5, i64 0, i64 %244
  %246 = load i64, ptr %19, align 8, !tbaa !14
  %247 = getelementptr inbounds nuw [16 x i64], ptr %245, i64 0, i64 %246
  store i64 4907507950795768915, ptr %247, align 8, !tbaa !12
  br label %248

248:                                              ; preds = %243
  %249 = load i64, ptr %19, align 8, !tbaa !14
  %250 = add i64 %249, 1
  store i64 %250, ptr %19, align 8, !tbaa !14
  br label %239, !llvm.loop !38

251:                                              ; preds = %242
  br label %252

252:                                              ; preds = %251
  %253 = load i64, ptr %18, align 8, !tbaa !14
  %254 = add i64 %253, 1
  store i64 %254, ptr %18, align 8, !tbaa !14
  br label %234, !llvm.loop !39

255:                                              ; preds = %237
  call void @llvm.lifetime.start.p0(ptr %20) #3
  store i64 0, ptr %20, align 8, !tbaa !14
  br label %256

256:                                              ; preds = %274, %255
  %257 = load i64, ptr %20, align 8, !tbaa !14
  %258 = icmp ult i64 %257, 16
  br i1 %258, label %260, label %259

259:                                              ; preds = %256
  store i32 56, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %20) #3
  br label %277

260:                                              ; preds = %256
  call void @llvm.lifetime.start.p0(ptr %21) #3
  store i64 0, ptr %21, align 8, !tbaa !14
  br label %261

261:                                              ; preds = %270, %260
  %262 = load i64, ptr %21, align 8, !tbaa !14
  %263 = icmp ult i64 %262, 16
  br i1 %263, label %265, label %264

264:                                              ; preds = %261
  store i32 59, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %21) #3
  br label %273

265:                                              ; preds = %261
  %266 = load i64, ptr %20, align 8, !tbaa !14
  %267 = getelementptr inbounds nuw [16 x [16 x i64]], ptr @arr_6, i64 0, i64 %266
  %268 = load i64, ptr %21, align 8, !tbaa !14
  %269 = getelementptr inbounds nuw [16 x i64], ptr %267, i64 0, i64 %268
  store i64 1540980353550433875, ptr %269, align 8, !tbaa !12
  br label %270

270:                                              ; preds = %265
  %271 = load i64, ptr %21, align 8, !tbaa !14
  %272 = add i64 %271, 1
  store i64 %272, ptr %21, align 8, !tbaa !14
  br label %261, !llvm.loop !40

273:                                              ; preds = %264
  br label %274

274:                                              ; preds = %273
  %275 = load i64, ptr %20, align 8, !tbaa !14
  %276 = add i64 %275, 1
  store i64 %276, ptr %20, align 8, !tbaa !14
  br label %256, !llvm.loop !41

277:                                              ; preds = %259
  call void @llvm.lifetime.start.p0(ptr %22) #3
  store i64 0, ptr %22, align 8, !tbaa !14
  br label %278

278:                                              ; preds = %296, %277
  %279 = load i64, ptr %22, align 8, !tbaa !14
  %280 = icmp ult i64 %279, 16
  br i1 %280, label %282, label %281

281:                                              ; preds = %278
  store i32 62, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %22) #3
  br label %299

282:                                              ; preds = %278
  call void @llvm.lifetime.start.p0(ptr %23) #3
  store i64 0, ptr %23, align 8, !tbaa !14
  br label %283

283:                                              ; preds = %292, %282
  %284 = load i64, ptr %23, align 8, !tbaa !14
  %285 = icmp ult i64 %284, 16
  br i1 %285, label %287, label %286

286:                                              ; preds = %283
  store i32 65, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %23) #3
  br label %295

287:                                              ; preds = %283
  %288 = load i64, ptr %22, align 8, !tbaa !14
  %289 = getelementptr inbounds nuw [16 x [16 x i64]], ptr @arr_7, i64 0, i64 %288
  %290 = load i64, ptr %23, align 8, !tbaa !14
  %291 = getelementptr inbounds nuw [16 x i64], ptr %289, i64 0, i64 %290
  store i64 -6664957982276887872, ptr %291, align 8, !tbaa !12
  br label %292

292:                                              ; preds = %287
  %293 = load i64, ptr %23, align 8, !tbaa !14
  %294 = add i64 %293, 1
  store i64 %294, ptr %23, align 8, !tbaa !14
  br label %283, !llvm.loop !42

295:                                              ; preds = %286
  br label %296

296:                                              ; preds = %295
  %297 = load i64, ptr %22, align 8, !tbaa !14
  %298 = add i64 %297, 1
  store i64 %298, ptr %22, align 8, !tbaa !14
  br label %278, !llvm.loop !43

299:                                              ; preds = %281
  call void @llvm.lifetime.start.p0(ptr %24) #3
  store i64 0, ptr %24, align 8, !tbaa !14
  br label %300

300:                                              ; preds = %335, %299
  %301 = load i64, ptr %24, align 8, !tbaa !14
  %302 = icmp ult i64 %301, 17
  br i1 %302, label %304, label %303

303:                                              ; preds = %300
  store i32 68, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %24) #3
  br label %338

304:                                              ; preds = %300
  call void @llvm.lifetime.start.p0(ptr %25) #3
  store i64 0, ptr %25, align 8, !tbaa !14
  br label %305

305:                                              ; preds = %331, %304
  %306 = load i64, ptr %25, align 8, !tbaa !14
  %307 = icmp ult i64 %306, 17
  br i1 %307, label %309, label %308

308:                                              ; preds = %305
  store i32 71, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %25) #3
  br label %334

309:                                              ; preds = %305
  call void @llvm.lifetime.start.p0(ptr %26) #3
  store i64 0, ptr %26, align 8, !tbaa !14
  br label %310

310:                                              ; preds = %327, %309
  %311 = load i64, ptr %26, align 8, !tbaa !14
  %312 = icmp ult i64 %311, 17
  br i1 %312, label %314, label %313

313:                                              ; preds = %310
  store i32 74, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %26) #3
  br label %330

314:                                              ; preds = %310
  %315 = load i64, ptr %26, align 8, !tbaa !14
  %316 = urem i64 %315, 2
  %317 = icmp eq i64 %316, 0
  %318 = zext i1 %317 to i64
  %319 = select i1 %317, i32 48038, i32 10105
  %320 = trunc i32 %319 to i16
  %321 = load i64, ptr %24, align 8, !tbaa !14
  %322 = getelementptr inbounds nuw [17 x [17 x [17 x i16]]], ptr @arr_13, i64 0, i64 %321
  %323 = load i64, ptr %25, align 8, !tbaa !14
  %324 = getelementptr inbounds nuw [17 x [17 x i16]], ptr %322, i64 0, i64 %323
  %325 = load i64, ptr %26, align 8, !tbaa !14
  %326 = getelementptr inbounds nuw [17 x i16], ptr %324, i64 0, i64 %325
  store i16 %320, ptr %326, align 2, !tbaa !16
  br label %327

327:                                              ; preds = %314
  %328 = load i64, ptr %26, align 8, !tbaa !14
  %329 = add i64 %328, 1
  store i64 %329, ptr %26, align 8, !tbaa !14
  br label %310, !llvm.loop !44

330:                                              ; preds = %313
  br label %331

331:                                              ; preds = %330
  %332 = load i64, ptr %25, align 8, !tbaa !14
  %333 = add i64 %332, 1
  store i64 %333, ptr %25, align 8, !tbaa !14
  br label %305, !llvm.loop !45

334:                                              ; preds = %308
  br label %335

335:                                              ; preds = %334
  %336 = load i64, ptr %24, align 8, !tbaa !14
  %337 = add i64 %336, 1
  store i64 %337, ptr %24, align 8, !tbaa !14
  br label %300, !llvm.loop !46

338:                                              ; preds = %303
  call void @llvm.lifetime.start.p0(ptr %27) #3
  store i64 0, ptr %27, align 8, !tbaa !14
  br label %339

339:                                              ; preds = %384, %338
  %340 = load i64, ptr %27, align 8, !tbaa !14
  %341 = icmp ult i64 %340, 17
  br i1 %341, label %343, label %342

342:                                              ; preds = %339
  store i32 77, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %27) #3
  br label %387

343:                                              ; preds = %339
  call void @llvm.lifetime.start.p0(ptr %28) #3
  store i64 0, ptr %28, align 8, !tbaa !14
  br label %344

344:                                              ; preds = %380, %343
  %345 = load i64, ptr %28, align 8, !tbaa !14
  %346 = icmp ult i64 %345, 17
  br i1 %346, label %348, label %347

347:                                              ; preds = %344
  store i32 80, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %28) #3
  br label %383

348:                                              ; preds = %344
  call void @llvm.lifetime.start.p0(ptr %29) #3
  store i64 0, ptr %29, align 8, !tbaa !14
  br label %349

349:                                              ; preds = %376, %348
  %350 = load i64, ptr %29, align 8, !tbaa !14
  %351 = icmp ult i64 %350, 17
  br i1 %351, label %353, label %352

352:                                              ; preds = %349
  store i32 83, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %29) #3
  br label %379

353:                                              ; preds = %349
  call void @llvm.lifetime.start.p0(ptr %30) #3
  store i64 0, ptr %30, align 8, !tbaa !14
  br label %354

354:                                              ; preds = %372, %353
  %355 = load i64, ptr %30, align 8, !tbaa !14
  %356 = icmp ult i64 %355, 17
  br i1 %356, label %358, label %357

357:                                              ; preds = %354
  store i32 86, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %30) #3
  br label %375

358:                                              ; preds = %354
  %359 = load i64, ptr %30, align 8, !tbaa !14
  %360 = urem i64 %359, 2
  %361 = icmp eq i64 %360, 0
  %362 = zext i1 %361 to i64
  %363 = select i1 %361, i32 2095950082, i32 1326709986
  %364 = load i64, ptr %27, align 8, !tbaa !14
  %365 = getelementptr inbounds nuw [17 x [17 x [17 x [17 x i32]]]], ptr @arr_21, i64 0, i64 %364
  %366 = load i64, ptr %28, align 8, !tbaa !14
  %367 = getelementptr inbounds nuw [17 x [17 x [17 x i32]]], ptr %365, i64 0, i64 %366
  %368 = load i64, ptr %29, align 8, !tbaa !14
  %369 = getelementptr inbounds nuw [17 x [17 x i32]], ptr %367, i64 0, i64 %368
  %370 = load i64, ptr %30, align 8, !tbaa !14
  %371 = getelementptr inbounds nuw [17 x i32], ptr %369, i64 0, i64 %370
  store i32 %363, ptr %371, align 4, !tbaa !47
  br label %372

372:                                              ; preds = %358
  %373 = load i64, ptr %30, align 8, !tbaa !14
  %374 = add i64 %373, 1
  store i64 %374, ptr %30, align 8, !tbaa !14
  br label %354, !llvm.loop !48

375:                                              ; preds = %357
  br label %376

376:                                              ; preds = %375
  %377 = load i64, ptr %29, align 8, !tbaa !14
  %378 = add i64 %377, 1
  store i64 %378, ptr %29, align 8, !tbaa !14
  br label %349, !llvm.loop !49

379:                                              ; preds = %352
  br label %380

380:                                              ; preds = %379
  %381 = load i64, ptr %28, align 8, !tbaa !14
  %382 = add i64 %381, 1
  store i64 %382, ptr %28, align 8, !tbaa !14
  br label %344, !llvm.loop !50

383:                                              ; preds = %347
  br label %384

384:                                              ; preds = %383
  %385 = load i64, ptr %27, align 8, !tbaa !14
  %386 = add i64 %385, 1
  store i64 %386, ptr %27, align 8, !tbaa !14
  br label %339, !llvm.loop !51

387:                                              ; preds = %342
  call void @llvm.lifetime.start.p0(ptr %31) #3
  store i64 0, ptr %31, align 8, !tbaa !14
  br label %388

388:                                              ; preds = %413, %387
  %389 = load i64, ptr %31, align 8, !tbaa !14
  %390 = icmp ult i64 %389, 17
  br i1 %390, label %392, label %391

391:                                              ; preds = %388
  store i32 89, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %31) #3
  br label %416

392:                                              ; preds = %388
  call void @llvm.lifetime.start.p0(ptr %32) #3
  store i64 0, ptr %32, align 8, !tbaa !14
  br label %393

393:                                              ; preds = %409, %392
  %394 = load i64, ptr %32, align 8, !tbaa !14
  %395 = icmp ult i64 %394, 17
  br i1 %395, label %397, label %396

396:                                              ; preds = %393
  store i32 92, ptr %3, align 4
  call void @llvm.lifetime.end.p0(ptr %32) #3
  br label %412

397:                                              ; preds = %393
  %398 = load i64, ptr %31, align 8, !tbaa !14
  %399 = urem i64 %398, 2
  %400 = icmp eq i64 %399, 0
  %401 = zext i1 %400 to i64
  %402 = select i1 %400, i32 1, i32 0
  %403 = icmp ne i32 %402, 0
  %404 = load i64, ptr %31, align 8, !tbaa !14
  %405 = getelementptr inbounds nuw [17 x [17 x i8]], ptr @arr_22, i64 0, i64 %404
  %406 = load i64, ptr %32, align 8, !tbaa !14
  %407 = getelementptr inbounds nuw [17 x i8], ptr %405, i64 0, i64 %406
  %408 = zext i1 %403 to i8
  store i8 %408, ptr %407, align 1, !tbaa !23
  br label %409

409:                                              ; preds = %397
  %410 = load i64, ptr %32, align 8, !tbaa !14
  %411 = add i64 %410, 1
  store i64 %411, ptr %32, align 8, !tbaa !14
  br label %393, !llvm.loop !52

412:                                              ; preds = %396
  br label %413

413:                                              ; preds = %412
  %414 = load i64, ptr %31, align 8, !tbaa !14
  %415 = add i64 %414, 1
  store i64 %415, ptr %31, align 8, !tbaa !14
  br label %388, !llvm.loop !53

416:                                              ; preds = %391
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind sspstrong uwtable
define void @checksum() #0 {
  %1 = alloca i64, align 8
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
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
  %17 = load i64, ptr @var_10, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %17)
  %18 = load i16, ptr @var_11, align 2, !tbaa !16
  %19 = sext i16 %18 to i64
  call void @hash(ptr noundef @seed, i64 noundef %19)
  %20 = load i16, ptr @var_12, align 2, !tbaa !16
  %21 = zext i16 %20 to i64
  call void @hash(ptr noundef @seed, i64 noundef %21)
  %22 = load i8, ptr @var_13, align 1, !tbaa !20
  %23 = zext i8 %22 to i64
  call void @hash(ptr noundef @seed, i64 noundef %23)
  %24 = load i8, ptr @var_14, align 1, !tbaa !23, !range !54, !noundef !55
  %25 = trunc i8 %24 to i1
  %26 = zext i1 %25 to i64
  call void @hash(ptr noundef @seed, i64 noundef %26)
  %27 = load i64, ptr @var_15, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %27)
  %28 = load i8, ptr @var_16, align 1, !tbaa !20
  %29 = sext i8 %28 to i64
  call void @hash(ptr noundef @seed, i64 noundef %29)
  %30 = load i16, ptr @var_17, align 2, !tbaa !16
  %31 = zext i16 %30 to i64
  call void @hash(ptr noundef @seed, i64 noundef %31)
  %32 = load i16, ptr @var_18, align 2, !tbaa !16
  %33 = zext i16 %32 to i64
  call void @hash(ptr noundef @seed, i64 noundef %33)
  %34 = load i32, ptr @var_19, align 4, !tbaa !47
  %35 = sext i32 %34 to i64
  call void @hash(ptr noundef @seed, i64 noundef %35)
  call void @llvm.lifetime.start.p0(ptr %1) #3
  store i64 0, ptr %1, align 8, !tbaa !14
  br label %36

36:                                               ; preds = %55, %0
  %37 = load i64, ptr %1, align 8, !tbaa !14
  %38 = icmp ult i64 %37, 16
  br i1 %38, label %40, label %39

39:                                               ; preds = %36
  store i32 2, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %1) #3
  br label %58

40:                                               ; preds = %36
  call void @llvm.lifetime.start.p0(ptr %3) #3
  store i64 0, ptr %3, align 8, !tbaa !14
  br label %41

41:                                               ; preds = %51, %40
  %42 = load i64, ptr %3, align 8, !tbaa !14
  %43 = icmp ult i64 %42, 16
  br i1 %43, label %45, label %44

44:                                               ; preds = %41
  store i32 5, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #3
  br label %54

45:                                               ; preds = %41
  %46 = load i64, ptr %1, align 8, !tbaa !14
  %47 = getelementptr inbounds nuw [16 x [16 x i64]], ptr @arr_5, i64 0, i64 %46
  %48 = load i64, ptr %3, align 8, !tbaa !14
  %49 = getelementptr inbounds nuw [16 x i64], ptr %47, i64 0, i64 %48
  %50 = load i64, ptr %49, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %50)
  br label %51

51:                                               ; preds = %45
  %52 = load i64, ptr %3, align 8, !tbaa !14
  %53 = add i64 %52, 1
  store i64 %53, ptr %3, align 8, !tbaa !14
  br label %41, !llvm.loop !56

54:                                               ; preds = %44
  br label %55

55:                                               ; preds = %54
  %56 = load i64, ptr %1, align 8, !tbaa !14
  %57 = add i64 %56, 1
  store i64 %57, ptr %1, align 8, !tbaa !14
  br label %36, !llvm.loop !57

58:                                               ; preds = %39
  call void @llvm.lifetime.start.p0(ptr %4) #3
  store i64 0, ptr %4, align 8, !tbaa !14
  br label %59

59:                                               ; preds = %78, %58
  %60 = load i64, ptr %4, align 8, !tbaa !14
  %61 = icmp ult i64 %60, 16
  br i1 %61, label %63, label %62

62:                                               ; preds = %59
  store i32 8, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #3
  br label %81

63:                                               ; preds = %59
  call void @llvm.lifetime.start.p0(ptr %5) #3
  store i64 0, ptr %5, align 8, !tbaa !14
  br label %64

64:                                               ; preds = %74, %63
  %65 = load i64, ptr %5, align 8, !tbaa !14
  %66 = icmp ult i64 %65, 16
  br i1 %66, label %68, label %67

67:                                               ; preds = %64
  store i32 11, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #3
  br label %77

68:                                               ; preds = %64
  %69 = load i64, ptr %4, align 8, !tbaa !14
  %70 = getelementptr inbounds nuw [16 x [16 x i64]], ptr @arr_6, i64 0, i64 %69
  %71 = load i64, ptr %5, align 8, !tbaa !14
  %72 = getelementptr inbounds nuw [16 x i64], ptr %70, i64 0, i64 %71
  %73 = load i64, ptr %72, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %73)
  br label %74

74:                                               ; preds = %68
  %75 = load i64, ptr %5, align 8, !tbaa !14
  %76 = add i64 %75, 1
  store i64 %76, ptr %5, align 8, !tbaa !14
  br label %64, !llvm.loop !58

77:                                               ; preds = %67
  br label %78

78:                                               ; preds = %77
  %79 = load i64, ptr %4, align 8, !tbaa !14
  %80 = add i64 %79, 1
  store i64 %80, ptr %4, align 8, !tbaa !14
  br label %59, !llvm.loop !59

81:                                               ; preds = %62
  call void @llvm.lifetime.start.p0(ptr %6) #3
  store i64 0, ptr %6, align 8, !tbaa !14
  br label %82

82:                                               ; preds = %101, %81
  %83 = load i64, ptr %6, align 8, !tbaa !14
  %84 = icmp ult i64 %83, 16
  br i1 %84, label %86, label %85

85:                                               ; preds = %82
  store i32 14, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #3
  br label %104

86:                                               ; preds = %82
  call void @llvm.lifetime.start.p0(ptr %7) #3
  store i64 0, ptr %7, align 8, !tbaa !14
  br label %87

87:                                               ; preds = %97, %86
  %88 = load i64, ptr %7, align 8, !tbaa !14
  %89 = icmp ult i64 %88, 16
  br i1 %89, label %91, label %90

90:                                               ; preds = %87
  store i32 17, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #3
  br label %100

91:                                               ; preds = %87
  %92 = load i64, ptr %6, align 8, !tbaa !14
  %93 = getelementptr inbounds nuw [16 x [16 x i64]], ptr @arr_7, i64 0, i64 %92
  %94 = load i64, ptr %7, align 8, !tbaa !14
  %95 = getelementptr inbounds nuw [16 x i64], ptr %93, i64 0, i64 %94
  %96 = load i64, ptr %95, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %96)
  br label %97

97:                                               ; preds = %91
  %98 = load i64, ptr %7, align 8, !tbaa !14
  %99 = add i64 %98, 1
  store i64 %99, ptr %7, align 8, !tbaa !14
  br label %87, !llvm.loop !60

100:                                              ; preds = %90
  br label %101

101:                                              ; preds = %100
  %102 = load i64, ptr %6, align 8, !tbaa !14
  %103 = add i64 %102, 1
  store i64 %103, ptr %6, align 8, !tbaa !14
  br label %82, !llvm.loop !61

104:                                              ; preds = %85
  call void @llvm.lifetime.start.p0(ptr %8) #3
  store i64 0, ptr %8, align 8, !tbaa !14
  br label %105

105:                                              ; preds = %136, %104
  %106 = load i64, ptr %8, align 8, !tbaa !14
  %107 = icmp ult i64 %106, 17
  br i1 %107, label %109, label %108

108:                                              ; preds = %105
  store i32 20, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #3
  br label %139

109:                                              ; preds = %105
  call void @llvm.lifetime.start.p0(ptr %9) #3
  store i64 0, ptr %9, align 8, !tbaa !14
  br label %110

110:                                              ; preds = %132, %109
  %111 = load i64, ptr %9, align 8, !tbaa !14
  %112 = icmp ult i64 %111, 17
  br i1 %112, label %114, label %113

113:                                              ; preds = %110
  store i32 23, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %9) #3
  br label %135

114:                                              ; preds = %110
  call void @llvm.lifetime.start.p0(ptr %10) #3
  store i64 0, ptr %10, align 8, !tbaa !14
  br label %115

115:                                              ; preds = %128, %114
  %116 = load i64, ptr %10, align 8, !tbaa !14
  %117 = icmp ult i64 %116, 17
  br i1 %117, label %119, label %118

118:                                              ; preds = %115
  store i32 26, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %10) #3
  br label %131

119:                                              ; preds = %115
  %120 = load i64, ptr %8, align 8, !tbaa !14
  %121 = getelementptr inbounds nuw [17 x [17 x [17 x i16]]], ptr @arr_13, i64 0, i64 %120
  %122 = load i64, ptr %9, align 8, !tbaa !14
  %123 = getelementptr inbounds nuw [17 x [17 x i16]], ptr %121, i64 0, i64 %122
  %124 = load i64, ptr %10, align 8, !tbaa !14
  %125 = getelementptr inbounds nuw [17 x i16], ptr %123, i64 0, i64 %124
  %126 = load i16, ptr %125, align 2, !tbaa !16
  %127 = zext i16 %126 to i64
  call void @hash(ptr noundef @seed, i64 noundef %127)
  br label %128

128:                                              ; preds = %119
  %129 = load i64, ptr %10, align 8, !tbaa !14
  %130 = add i64 %129, 1
  store i64 %130, ptr %10, align 8, !tbaa !14
  br label %115, !llvm.loop !62

131:                                              ; preds = %118
  br label %132

132:                                              ; preds = %131
  %133 = load i64, ptr %9, align 8, !tbaa !14
  %134 = add i64 %133, 1
  store i64 %134, ptr %9, align 8, !tbaa !14
  br label %110, !llvm.loop !63

135:                                              ; preds = %113
  br label %136

136:                                              ; preds = %135
  %137 = load i64, ptr %8, align 8, !tbaa !14
  %138 = add i64 %137, 1
  store i64 %138, ptr %8, align 8, !tbaa !14
  br label %105, !llvm.loop !64

139:                                              ; preds = %108
  call void @llvm.lifetime.start.p0(ptr %11) #3
  store i64 0, ptr %11, align 8, !tbaa !14
  br label %140

140:                                              ; preds = %182, %139
  %141 = load i64, ptr %11, align 8, !tbaa !14
  %142 = icmp ult i64 %141, 17
  br i1 %142, label %144, label %143

143:                                              ; preds = %140
  store i32 29, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %11) #3
  br label %185

144:                                              ; preds = %140
  call void @llvm.lifetime.start.p0(ptr %12) #3
  store i64 0, ptr %12, align 8, !tbaa !14
  br label %145

145:                                              ; preds = %178, %144
  %146 = load i64, ptr %12, align 8, !tbaa !14
  %147 = icmp ult i64 %146, 17
  br i1 %147, label %149, label %148

148:                                              ; preds = %145
  store i32 32, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %12) #3
  br label %181

149:                                              ; preds = %145
  call void @llvm.lifetime.start.p0(ptr %13) #3
  store i64 0, ptr %13, align 8, !tbaa !14
  br label %150

150:                                              ; preds = %174, %149
  %151 = load i64, ptr %13, align 8, !tbaa !14
  %152 = icmp ult i64 %151, 17
  br i1 %152, label %154, label %153

153:                                              ; preds = %150
  store i32 35, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %13) #3
  br label %177

154:                                              ; preds = %150
  call void @llvm.lifetime.start.p0(ptr %14) #3
  store i64 0, ptr %14, align 8, !tbaa !14
  br label %155

155:                                              ; preds = %170, %154
  %156 = load i64, ptr %14, align 8, !tbaa !14
  %157 = icmp ult i64 %156, 17
  br i1 %157, label %159, label %158

158:                                              ; preds = %155
  store i32 38, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %14) #3
  br label %173

159:                                              ; preds = %155
  %160 = load i64, ptr %11, align 8, !tbaa !14
  %161 = getelementptr inbounds nuw [17 x [17 x [17 x [17 x i32]]]], ptr @arr_21, i64 0, i64 %160
  %162 = load i64, ptr %12, align 8, !tbaa !14
  %163 = getelementptr inbounds nuw [17 x [17 x [17 x i32]]], ptr %161, i64 0, i64 %162
  %164 = load i64, ptr %13, align 8, !tbaa !14
  %165 = getelementptr inbounds nuw [17 x [17 x i32]], ptr %163, i64 0, i64 %164
  %166 = load i64, ptr %14, align 8, !tbaa !14
  %167 = getelementptr inbounds nuw [17 x i32], ptr %165, i64 0, i64 %166
  %168 = load i32, ptr %167, align 4, !tbaa !47
  %169 = sext i32 %168 to i64
  call void @hash(ptr noundef @seed, i64 noundef %169)
  br label %170

170:                                              ; preds = %159
  %171 = load i64, ptr %14, align 8, !tbaa !14
  %172 = add i64 %171, 1
  store i64 %172, ptr %14, align 8, !tbaa !14
  br label %155, !llvm.loop !65

173:                                              ; preds = %158
  br label %174

174:                                              ; preds = %173
  %175 = load i64, ptr %13, align 8, !tbaa !14
  %176 = add i64 %175, 1
  store i64 %176, ptr %13, align 8, !tbaa !14
  br label %150, !llvm.loop !66

177:                                              ; preds = %153
  br label %178

178:                                              ; preds = %177
  %179 = load i64, ptr %12, align 8, !tbaa !14
  %180 = add i64 %179, 1
  store i64 %180, ptr %12, align 8, !tbaa !14
  br label %145, !llvm.loop !67

181:                                              ; preds = %148
  br label %182

182:                                              ; preds = %181
  %183 = load i64, ptr %11, align 8, !tbaa !14
  %184 = add i64 %183, 1
  store i64 %184, ptr %11, align 8, !tbaa !14
  br label %140, !llvm.loop !68

185:                                              ; preds = %143
  call void @llvm.lifetime.start.p0(ptr %15) #3
  store i64 0, ptr %15, align 8, !tbaa !14
  br label %186

186:                                              ; preds = %207, %185
  %187 = load i64, ptr %15, align 8, !tbaa !14
  %188 = icmp ult i64 %187, 17
  br i1 %188, label %190, label %189

189:                                              ; preds = %186
  store i32 41, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %15) #3
  br label %210

190:                                              ; preds = %186
  call void @llvm.lifetime.start.p0(ptr %16) #3
  store i64 0, ptr %16, align 8, !tbaa !14
  br label %191

191:                                              ; preds = %203, %190
  %192 = load i64, ptr %16, align 8, !tbaa !14
  %193 = icmp ult i64 %192, 17
  br i1 %193, label %195, label %194

194:                                              ; preds = %191
  store i32 44, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %16) #3
  br label %206

195:                                              ; preds = %191
  %196 = load i64, ptr %15, align 8, !tbaa !14
  %197 = getelementptr inbounds nuw [17 x [17 x i8]], ptr @arr_22, i64 0, i64 %196
  %198 = load i64, ptr %16, align 8, !tbaa !14
  %199 = getelementptr inbounds nuw [17 x i8], ptr %197, i64 0, i64 %198
  %200 = load i8, ptr %199, align 1, !tbaa !23, !range !54, !noundef !55
  %201 = trunc i8 %200 to i1
  %202 = zext i1 %201 to i64
  call void @hash(ptr noundef @seed, i64 noundef %202)
  br label %203

203:                                              ; preds = %195
  %204 = load i64, ptr %16, align 8, !tbaa !14
  %205 = add i64 %204, 1
  store i64 %205, ptr %16, align 8, !tbaa !14
  br label %191, !llvm.loop !69

206:                                              ; preds = %194
  br label %207

207:                                              ; preds = %206
  %208 = load i64, ptr %15, align 8, !tbaa !14
  %209 = add i64 %208, 1
  store i64 %209, ptr %15, align 8, !tbaa !14
  br label %186, !llvm.loop !70

210:                                              ; preds = %189
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define i32 @main() #0 {
  call void @init()
  %1 = load i32, ptr @var_0, align 4, !tbaa !47
  %2 = load i16, ptr @var_1, align 2, !tbaa !16
  %3 = load i32, ptr @var_2, align 4, !tbaa !47
  %4 = load i64, ptr @var_3, align 8, !tbaa !12
  %5 = load i64, ptr @var_4, align 8, !tbaa !12
  %6 = load i64, ptr @var_5, align 8, !tbaa !12
  %7 = load i16, ptr @var_6, align 2, !tbaa !16
  %8 = load i32, ptr @var_7, align 4, !tbaa !47
  %9 = load i8, ptr @var_8, align 1, !tbaa !23, !range !54, !noundef !55
  %10 = trunc i8 %9 to i1
  %11 = load i32, ptr @var_9, align 4, !tbaa !47
  %12 = load i32, ptr @zero, align 4, !tbaa !47
  call void @test(i32 noundef %1, i16 noundef zeroext %2, i32 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i16 noundef signext %7, i32 noundef %8, i1 noundef zeroext %10, i32 noundef %11, i32 noundef %12, ptr noundef @arr_0, ptr noundef @arr_1, ptr noundef @arr_2, ptr noundef @arr_3, ptr noundef @arr_8, ptr noundef @arr_9, ptr noundef @arr_10, ptr noundef @arr_11, ptr noundef @arr_12, ptr noundef @arr_14, ptr noundef @arr_19)
  call void @checksum()
  %13 = load i64, ptr @seed, align 8, !tbaa !12
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %13)
  ret i32 0
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind sspstrong uwtable
define void @test(i32 noundef %0, i16 noundef zeroext %1, i32 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i16 noundef signext %6, i32 noundef %7, i1 noundef zeroext %8, i32 noundef %9, i32 noundef %10, ptr noundef %11, ptr noundef %12, ptr noundef %13, ptr noundef %14, ptr noundef %15, ptr noundef %16, ptr noundef %17, ptr noundef %18, ptr noundef %19, ptr noundef %20, ptr noundef %21) #0 {
  %23 = alloca i32, align 4
  %24 = alloca i16, align 2
  %25 = alloca i32, align 4
  %26 = alloca i64, align 8
  %27 = alloca i64, align 8
  %28 = alloca i64, align 8
  %29 = alloca i16, align 2
  %30 = alloca i32, align 4
  %31 = alloca i8, align 1
  %32 = alloca i32, align 4
  %33 = alloca i32, align 4
  %34 = alloca ptr, align 8
  %35 = alloca ptr, align 8
  %36 = alloca ptr, align 8
  %37 = alloca ptr, align 8
  %38 = alloca ptr, align 8
  %39 = alloca ptr, align 8
  %40 = alloca ptr, align 8
  %41 = alloca ptr, align 8
  %42 = alloca ptr, align 8
  %43 = alloca ptr, align 8
  %44 = alloca ptr, align 8
  %45 = alloca i64, align 8
  %46 = alloca i64, align 8
  %47 = alloca i64, align 8
  %48 = alloca i32, align 4
  %49 = alloca i32, align 4
  %50 = alloca i8, align 1
  %51 = alloca i32, align 4
  %52 = alloca i64, align 8
  %53 = alloca i64, align 8
  %54 = alloca i64, align 8
  %55 = alloca i32, align 4
  %56 = alloca i32, align 4
  %57 = alloca i32, align 4
  %58 = alloca i32, align 4
  %59 = alloca i32, align 4
  %60 = alloca i64, align 8
  %61 = alloca i64, align 8
  %62 = alloca i64, align 8
  %63 = alloca i64, align 8
  %64 = alloca i64, align 8
  %65 = alloca i64, align 8
  %66 = alloca i16, align 2
  %67 = alloca i16, align 2
  %68 = alloca i32, align 4
  %69 = alloca i8, align 1
  %70 = alloca i8, align 1
  %71 = alloca i8, align 1
  %72 = alloca i8, align 1
  %73 = alloca i8, align 1
  %74 = alloca i8, align 1
  %75 = alloca i32, align 4
  %76 = alloca i64, align 8
  %77 = alloca i64, align 8
  %78 = alloca i64, align 8
  %79 = alloca i32, align 4
  %80 = alloca i64, align 8
  %81 = alloca i32, align 4
  %82 = alloca i32, align 4
  %83 = alloca i32, align 4
  %84 = alloca i32, align 4
  %85 = alloca i32, align 4
  %86 = alloca i32, align 4
  %87 = alloca i32, align 4
  store i32 %0, ptr %23, align 4, !tbaa !47
  store i16 %1, ptr %24, align 2, !tbaa !16
  store i32 %2, ptr %25, align 4, !tbaa !47
  store i64 %3, ptr %26, align 8, !tbaa !12
  store i64 %4, ptr %27, align 8, !tbaa !12
  store i64 %5, ptr %28, align 8, !tbaa !12
  store i16 %6, ptr %29, align 2, !tbaa !16
  store i32 %7, ptr %30, align 4, !tbaa !47
  %88 = zext i1 %8 to i8
  store i8 %88, ptr %31, align 1, !tbaa !23
  store i32 %9, ptr %32, align 4, !tbaa !47
  store i32 %10, ptr %33, align 4, !tbaa !47
  store ptr %11, ptr %34, align 8, !tbaa !71
  store ptr %12, ptr %35, align 8, !tbaa !73
  store ptr %13, ptr %36, align 8, !tbaa !75
  store ptr %14, ptr %37, align 8, !tbaa !9
  store ptr %15, ptr %38, align 8, !tbaa !75
  store ptr %16, ptr %39, align 8, !tbaa !9
  store ptr %17, ptr %40, align 8, !tbaa !9
  store ptr %18, ptr %41, align 8, !tbaa !75
  store ptr %19, ptr %42, align 8, !tbaa !71
  store ptr %20, ptr %43, align 8, !tbaa !71
  store ptr %21, ptr %44, align 8, !tbaa !75
  %89 = load i16, ptr %24, align 2, !tbaa !16
  %90 = zext i16 %89 to i32
  %91 = sext i32 %90 to i64
  %92 = load i64, ptr @var_10, align 8, !tbaa !12
  %93 = xor i64 %92, %91
  store i64 %93, ptr @var_10, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %45) #3
  store i64 1, ptr %45, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %46) #3
  store i64 -8490223136389613010, ptr %46, align 8, !tbaa !12
  %94 = load i64, ptr %45, align 8, !tbaa !12
  %95 = load i64, ptr %46, align 8, !tbaa !12
  %96 = icmp ugt i64 %94, %95
  br i1 %96, label %97, label %99

97:                                               ; preds = %22
  %98 = load i64, ptr %45, align 8, !tbaa !12
  br label %101

99:                                               ; preds = %22
  %100 = load i64, ptr %46, align 8, !tbaa !12
  br label %101

101:                                              ; preds = %99, %97
  %102 = phi i64 [ %98, %97 ], [ %100, %99 ]
  store i64 %102, ptr %47, align 8, !tbaa !12
  call void @llvm.lifetime.end.p0(ptr %46) #3
  call void @llvm.lifetime.end.p0(ptr %45) #3
  %103 = load i64, ptr %47, align 8, !tbaa !12
  %104 = icmp ne i64 %103, 0
  br i1 %104, label %105, label %107

105:                                              ; preds = %101
  %106 = load i32, ptr %32, align 4, !tbaa !47
  br label %108

107:                                              ; preds = %101
  br label %108

108:                                              ; preds = %107, %105
  %109 = phi i32 [ %106, %105 ], [ 5390, %107 ]
  %110 = icmp ne i32 %109, 0
  br i1 %110, label %111, label %705

111:                                              ; preds = %108
  call void @llvm.lifetime.start.p0(ptr %48) #3
  %112 = load i16, ptr %24, align 2, !tbaa !16
  %113 = zext i16 %112 to i32
  %114 = sub nsw i32 %113, 25375
  store i32 %114, ptr %48, align 4, !tbaa !47
  br label %115

115:                                              ; preds = %335, %111
  %116 = load i32, ptr %48, align 4, !tbaa !47
  %117 = load i32, ptr %32, align 4, !tbaa !47
  %118 = add nsw i32 %117, 992123612
  %119 = icmp slt i32 %116, %118
  br i1 %119, label %121, label %120

120:                                              ; preds = %115
  store i32 2, ptr %49, align 4
  call void @llvm.lifetime.end.p0(ptr %48) #3
  br label %342

121:                                              ; preds = %115
  call void @llvm.lifetime.start.p0(ptr %50) #3
  call void @llvm.lifetime.start.p0(ptr %51) #3
  call void @llvm.lifetime.start.p0(ptr %52) #3
  store i64 14, ptr %52, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %53) #3
  store i64 -2134515179, ptr %53, align 8, !tbaa !12
  %122 = load i64, ptr %52, align 8, !tbaa !12
  %123 = load i64, ptr %53, align 8, !tbaa !12
  %124 = icmp ugt i64 %122, %123
  br i1 %124, label %125, label %127

125:                                              ; preds = %121
  %126 = load i64, ptr %52, align 8, !tbaa !12
  br label %129

127:                                              ; preds = %121
  %128 = load i64, ptr %53, align 8, !tbaa !12
  br label %129

129:                                              ; preds = %127, %125
  %130 = phi i64 [ %126, %125 ], [ %128, %127 ]
  store i64 %130, ptr %54, align 8, !tbaa !12
  call void @llvm.lifetime.end.p0(ptr %53) #3
  call void @llvm.lifetime.end.p0(ptr %52) #3
  %131 = load i64, ptr %54, align 8, !tbaa !12
  %132 = icmp ne i64 %131, 0
  br i1 %132, label %133, label %155

133:                                              ; preds = %129
  call void @llvm.lifetime.start.p0(ptr %55) #3
  %134 = load ptr, ptr %35, align 8, !tbaa !73
  %135 = load i32, ptr %48, align 4, !tbaa !47
  %136 = sext i32 %135 to i64
  %137 = getelementptr inbounds [16 x i8], ptr %134, i64 %136
  %138 = load i32, ptr %48, align 4, !tbaa !47
  %139 = sub nsw i32 %138, 2
  %140 = sext i32 %139 to i64
  %141 = getelementptr inbounds [16 x i8], ptr %137, i64 0, i64 %140
  %142 = load i8, ptr %141, align 1, !tbaa !20
  %143 = zext i8 %142 to i32
  store i32 %143, ptr %55, align 4, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %56) #3
  %144 = load i32, ptr %23, align 4, !tbaa !47
  store i32 %144, ptr %56, align 4, !tbaa !47
  %145 = load i32, ptr %55, align 4, !tbaa !47
  %146 = load i32, ptr %56, align 4, !tbaa !47
  %147 = icmp ugt i32 %145, %146
  br i1 %147, label %148, label %150

148:                                              ; preds = %133
  %149 = load i32, ptr %55, align 4, !tbaa !47
  br label %152

150:                                              ; preds = %133
  %151 = load i32, ptr %56, align 4, !tbaa !47
  br label %152

152:                                              ; preds = %150, %148
  %153 = phi i32 [ %149, %148 ], [ %151, %150 ]
  store i32 %153, ptr %57, align 4, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %56) #3
  call void @llvm.lifetime.end.p0(ptr %55) #3
  %154 = load i32, ptr %57, align 4, !tbaa !47
  br label %164

155:                                              ; preds = %129
  %156 = load ptr, ptr %36, align 8, !tbaa !75
  %157 = load i32, ptr %48, align 4, !tbaa !47
  %158 = add nsw i32 %157, 3
  %159 = sext i32 %158 to i64
  %160 = getelementptr inbounds i8, ptr %156, i64 %159
  %161 = load i8, ptr %160, align 1, !tbaa !23, !range !54, !noundef !55
  %162 = trunc i8 %161 to i1
  %163 = zext i1 %162 to i32
  br label %164

164:                                              ; preds = %155, %152
  %165 = phi i32 [ %154, %152 ], [ %163, %155 ]
  store i32 %165, ptr %51, align 4, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %58) #3
  %166 = load ptr, ptr %34, align 8, !tbaa !71
  %167 = load i32, ptr %48, align 4, !tbaa !47
  %168 = sub nsw i32 %167, 1
  %169 = sext i32 %168 to i64
  %170 = getelementptr inbounds i16, ptr %166, i64 %169
  %171 = load i16, ptr %170, align 2, !tbaa !16
  %172 = sext i16 %171 to i32
  store i32 %172, ptr %58, align 4, !tbaa !47
  %173 = load i32, ptr %51, align 4, !tbaa !47
  %174 = load i32, ptr %58, align 4, !tbaa !47
  %175 = icmp ult i32 %173, %174
  br i1 %175, label %176, label %178

176:                                              ; preds = %164
  %177 = load i32, ptr %51, align 4, !tbaa !47
  br label %180

178:                                              ; preds = %164
  %179 = load i32, ptr %58, align 4, !tbaa !47
  br label %180

180:                                              ; preds = %178, %176
  %181 = phi i32 [ %177, %176 ], [ %179, %178 ]
  store i32 %181, ptr %59, align 4, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %58) #3
  call void @llvm.lifetime.end.p0(ptr %51) #3
  %182 = load i32, ptr %59, align 4, !tbaa !47
  %183 = icmp ne i32 %182, 0
  %184 = zext i1 %183 to i32
  %185 = sub nsw i32 %184, 1
  %186 = icmp ne i32 %185, 0
  %187 = zext i1 %186 to i8
  store i8 %187, ptr %50, align 1, !tbaa !23
  br label %188

188:                                              ; preds = %319, %180
  %189 = load i8, ptr %50, align 1, !tbaa !23, !range !54, !noundef !55
  %190 = trunc i8 %189 to i1
  %191 = zext i1 %190 to i32
  %192 = load i64, ptr %26, align 8, !tbaa !12
  %193 = icmp ne i64 %192, 0
  %194 = zext i1 %193 to i32
  %195 = icmp slt i32 %191, %194
  br i1 %195, label %197, label %196

196:                                              ; preds = %188
  store i32 5, ptr %49, align 4
  call void @llvm.lifetime.end.p0(ptr %50) #3
  br label %326

197:                                              ; preds = %188
  %198 = load ptr, ptr %34, align 8, !tbaa !71
  %199 = load i32, ptr %48, align 4, !tbaa !47
  %200 = sext i32 %199 to i64
  %201 = getelementptr inbounds i16, ptr %198, i64 %200
  %202 = load i16, ptr %201, align 2, !tbaa !16
  %203 = sext i16 %202 to i64
  %204 = load i32, ptr %48, align 4, !tbaa !47
  %205 = sext i32 %204 to i64
  %206 = getelementptr inbounds [16 x [16 x i64]], ptr @arr_5, i64 0, i64 %205
  %207 = load i8, ptr %50, align 1, !tbaa !23, !range !54, !noundef !55
  %208 = trunc i8 %207 to i1
  %209 = zext i1 %208 to i64
  %210 = getelementptr inbounds nuw [16 x i64], ptr %206, i64 0, i64 %209
  store i64 %203, ptr %210, align 8, !tbaa !12
  %211 = load ptr, ptr %37, align 8, !tbaa !9
  %212 = load i32, ptr %48, align 4, !tbaa !47
  %213 = sext i32 %212 to i64
  %214 = getelementptr inbounds [16 x [16 x i64]], ptr %211, i64 %213
  %215 = load i32, ptr %48, align 4, !tbaa !47
  %216 = sext i32 %215 to i64
  %217 = getelementptr inbounds [16 x [16 x i64]], ptr %214, i64 0, i64 %216
  %218 = load i32, ptr %48, align 4, !tbaa !47
  %219 = sext i32 %218 to i64
  %220 = getelementptr inbounds [16 x i64], ptr %217, i64 0, i64 %219
  %221 = load i64, ptr %220, align 8, !tbaa !12
  %222 = load i32, ptr %48, align 4, !tbaa !47
  %223 = sext i32 %222 to i64
  %224 = getelementptr inbounds [16 x [16 x i64]], ptr @arr_6, i64 0, i64 %223
  %225 = load i32, ptr %48, align 4, !tbaa !47
  %226 = sext i32 %225 to i64
  %227 = getelementptr inbounds [16 x i64], ptr %224, i64 0, i64 %226
  store i64 %221, ptr %227, align 8, !tbaa !12
  %228 = load i64, ptr %28, align 8, !tbaa !12
  %229 = load i32, ptr %48, align 4, !tbaa !47
  %230 = add nsw i32 %229, 3
  %231 = sext i32 %230 to i64
  %232 = getelementptr inbounds [16 x [16 x i64]], ptr @arr_7, i64 0, i64 %231
  %233 = load i8, ptr %50, align 1, !tbaa !23, !range !54, !noundef !55
  %234 = trunc i8 %233 to i1
  %235 = zext i1 %234 to i64
  %236 = getelementptr inbounds nuw [16 x i64], ptr %232, i64 0, i64 %235
  store i64 %228, ptr %236, align 8, !tbaa !12
  %237 = load ptr, ptr %37, align 8, !tbaa !9
  %238 = load i8, ptr %50, align 1, !tbaa !23, !range !54, !noundef !55
  %239 = trunc i8 %238 to i1
  %240 = zext i1 %239 to i64
  %241 = getelementptr inbounds nuw [16 x [16 x i64]], ptr %237, i64 %240
  %242 = load i8, ptr %50, align 1, !tbaa !23, !range !54, !noundef !55
  %243 = trunc i8 %242 to i1
  %244 = zext i1 %243 to i64
  %245 = getelementptr inbounds nuw [16 x [16 x i64]], ptr %241, i64 0, i64 %244
  %246 = getelementptr inbounds nuw [16 x i64], ptr %245, i64 0, i64 15
  %247 = load i64, ptr %246, align 8, !tbaa !12
  %248 = icmp ne i64 %247, 0
  br i1 %248, label %249, label %257

249:                                              ; preds = %197
  %250 = load ptr, ptr %36, align 8, !tbaa !75
  %251 = load i32, ptr %48, align 4, !tbaa !47
  %252 = sext i32 %251 to i64
  %253 = getelementptr inbounds i8, ptr %250, i64 %252
  %254 = load i8, ptr %253, align 1, !tbaa !23, !range !54, !noundef !55
  %255 = trunc i8 %254 to i1
  %256 = zext i1 %255 to i32
  br label %272

257:                                              ; preds = %197
  %258 = load ptr, ptr %37, align 8, !tbaa !9
  %259 = load i8, ptr %50, align 1, !tbaa !23, !range !54, !noundef !55
  %260 = trunc i8 %259 to i1
  %261 = zext i1 %260 to i64
  %262 = getelementptr inbounds nuw [16 x [16 x i64]], ptr %258, i64 %261
  %263 = load i32, ptr %48, align 4, !tbaa !47
  %264 = sext i32 %263 to i64
  %265 = getelementptr inbounds [16 x [16 x i64]], ptr %262, i64 0, i64 %264
  %266 = load i32, ptr %48, align 4, !tbaa !47
  %267 = sext i32 %266 to i64
  %268 = getelementptr inbounds [16 x i64], ptr %265, i64 0, i64 %267
  %269 = load i64, ptr %268, align 8, !tbaa !12
  %270 = icmp ugt i64 26684, %269
  %271 = zext i1 %270 to i32
  br label %272

272:                                              ; preds = %257, %249
  %273 = phi i32 [ %256, %249 ], [ %271, %257 ]
  %274 = trunc i32 %273 to i16
  store i16 %274, ptr @var_11, align 2, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %60) #3
  %275 = load ptr, ptr %36, align 8, !tbaa !75
  %276 = load i32, ptr %48, align 4, !tbaa !47
  %277 = sext i32 %276 to i64
  %278 = getelementptr inbounds i8, ptr %275, i64 %277
  %279 = load i8, ptr %278, align 1, !tbaa !23, !range !54, !noundef !55
  %280 = trunc i8 %279 to i1
  %281 = zext i1 %280 to i64
  store i64 %281, ptr %60, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %61) #3
  call void @llvm.lifetime.start.p0(ptr %62) #3
  %282 = load i64, ptr %27, align 8, !tbaa !12
  store i64 %282, ptr %62, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %63) #3
  store i64 62960, ptr %63, align 8, !tbaa !12
  %283 = load i64, ptr %62, align 8, !tbaa !12
  %284 = load i64, ptr %63, align 8, !tbaa !12
  %285 = icmp ult i64 %283, %284
  br i1 %285, label %286, label %288

286:                                              ; preds = %272
  %287 = load i64, ptr %62, align 8, !tbaa !12
  br label %290

288:                                              ; preds = %272
  %289 = load i64, ptr %63, align 8, !tbaa !12
  br label %290

290:                                              ; preds = %288, %286
  %291 = phi i64 [ %287, %286 ], [ %289, %288 ]
  store i64 %291, ptr %64, align 8, !tbaa !12
  call void @llvm.lifetime.end.p0(ptr %63) #3
  call void @llvm.lifetime.end.p0(ptr %62) #3
  %292 = load i64, ptr %64, align 8, !tbaa !12
  %293 = icmp ne i64 %292, 0
  br i1 %293, label %294, label %296

294:                                              ; preds = %290
  %295 = load i64, ptr %27, align 8, !tbaa !12
  br label %301

296:                                              ; preds = %290
  %297 = load i16, ptr %24, align 2, !tbaa !16
  %298 = zext i16 %297 to i32
  %299 = xor i32 %298, -1
  %300 = sext i32 %299 to i64
  br label %301

301:                                              ; preds = %296, %294
  %302 = phi i64 [ %295, %294 ], [ %300, %296 ]
  store i64 %302, ptr %61, align 8, !tbaa !12
  %303 = load i64, ptr %60, align 8, !tbaa !12
  %304 = load i64, ptr %61, align 8, !tbaa !12
  %305 = icmp ugt i64 %303, %304
  br i1 %305, label %306, label %308

306:                                              ; preds = %301
  %307 = load i64, ptr %60, align 8, !tbaa !12
  br label %310

308:                                              ; preds = %301
  %309 = load i64, ptr %61, align 8, !tbaa !12
  br label %310

310:                                              ; preds = %308, %306
  %311 = phi i64 [ %307, %306 ], [ %309, %308 ]
  store i64 %311, ptr %65, align 8, !tbaa !12
  call void @llvm.lifetime.end.p0(ptr %61) #3
  call void @llvm.lifetime.end.p0(ptr %60) #3
  %312 = load i64, ptr %65, align 8, !tbaa !12
  %313 = trunc i64 %312 to i16
  %314 = zext i16 %313 to i32
  %315 = load i16, ptr @var_12, align 2, !tbaa !16
  %316 = zext i16 %315 to i32
  %317 = and i32 %316, %314
  %318 = trunc i32 %317 to i16
  store i16 %318, ptr @var_12, align 2, !tbaa !16
  br label %319

319:                                              ; preds = %310
  %320 = load i8, ptr %50, align 1, !tbaa !23, !range !54, !noundef !55
  %321 = trunc i8 %320 to i1
  %322 = zext i1 %321 to i32
  %323 = add nsw i32 %322, 1
  %324 = icmp ne i32 %323, 0
  %325 = zext i1 %324 to i8
  store i8 %325, ptr %50, align 1, !tbaa !23
  br label %188, !llvm.loop !77

326:                                              ; preds = %196
  br label %327

327:                                              ; preds = %326
  %328 = load i32, ptr %23, align 4, !tbaa !47
  %329 = icmp ne i32 %328, 0
  br i1 %329, label %330, label %332

330:                                              ; preds = %327
  %331 = load i64, ptr %27, align 8, !tbaa !12
  br label %335

332:                                              ; preds = %327
  %333 = load i32, ptr %30, align 4, !tbaa !47
  %334 = sext i32 %333 to i64
  br label %335

335:                                              ; preds = %332, %330
  %336 = phi i64 [ %331, %330 ], [ %334, %332 ]
  %337 = trunc i64 %336 to i16
  %338 = zext i16 %337 to i32
  %339 = sub nsw i32 %338, 63344
  %340 = load i32, ptr %48, align 4, !tbaa !47
  %341 = add nsw i32 %340, %339
  store i32 %341, ptr %48, align 4, !tbaa !47
  br label %115, !llvm.loop !78

342:                                              ; preds = %120
  %343 = load i16, ptr %24, align 2, !tbaa !16
  %344 = icmp ne i16 %343, 0
  br i1 %344, label %345, label %349

345:                                              ; preds = %342
  %346 = load i8, ptr %31, align 1, !tbaa !23, !range !54, !noundef !55
  %347 = trunc i8 %346 to i1
  %348 = zext i1 %347 to i32
  br label %350

349:                                              ; preds = %342
  br label %350

350:                                              ; preds = %349, %345
  %351 = phi i32 [ %348, %345 ], [ 60136, %349 ]
  %352 = xor i32 %351, -1
  %353 = trunc i32 %352 to i8
  store i8 %353, ptr @var_13, align 1, !tbaa !20
  %354 = load i32, ptr %30, align 4, !tbaa !47
  %355 = icmp ne i32 %354, 0
  br i1 %355, label %356, label %358

356:                                              ; preds = %350
  %357 = load i32, ptr %30, align 4, !tbaa !47
  br label %361

358:                                              ; preds = %350
  %359 = load i16, ptr %24, align 2, !tbaa !16
  %360 = zext i16 %359 to i32
  br label %361

361:                                              ; preds = %358, %356
  %362 = phi i32 [ %357, %356 ], [ %360, %358 ]
  %363 = icmp ne i32 %362, 0
  br i1 %363, label %364, label %383

364:                                              ; preds = %361
  %365 = load i32, ptr %25, align 4, !tbaa !47
  %366 = icmp ne i32 %365, 0
  %367 = zext i1 %366 to i8
  store i8 %367, ptr @var_14, align 1, !tbaa !23
  call void @llvm.lifetime.start.p0(ptr %66) #3
  store i16 1, ptr %66, align 2, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %67) #3
  store i16 13924, ptr %67, align 2, !tbaa !16
  %368 = load i16, ptr %66, align 2, !tbaa !16
  %369 = sext i16 %368 to i32
  %370 = load i16, ptr %67, align 2, !tbaa !16
  %371 = sext i16 %370 to i32
  %372 = icmp slt i32 %369, %371
  br i1 %372, label %373, label %376

373:                                              ; preds = %364
  %374 = load i16, ptr %66, align 2, !tbaa !16
  %375 = sext i16 %374 to i32
  br label %379

376:                                              ; preds = %364
  %377 = load i16, ptr %67, align 2, !tbaa !16
  %378 = sext i16 %377 to i32
  br label %379

379:                                              ; preds = %376, %373
  %380 = phi i32 [ %375, %373 ], [ %378, %376 ]
  store i32 %380, ptr %68, align 4, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %67) #3
  call void @llvm.lifetime.end.p0(ptr %66) #3
  %381 = load i32, ptr %68, align 4, !tbaa !47
  %382 = sext i32 %381 to i64
  store i64 %382, ptr @var_15, align 8, !tbaa !12
  br label %383

383:                                              ; preds = %379, %361
  call void @llvm.lifetime.start.p0(ptr %69) #3
  %384 = load i16, ptr %24, align 2, !tbaa !16
  %385 = icmp ne i16 %384, 0
  br i1 %385, label %386, label %391

386:                                              ; preds = %383
  %387 = load i8, ptr %31, align 1, !tbaa !23, !range !54, !noundef !55
  %388 = trunc i8 %387 to i1
  %389 = zext i1 %388 to i32
  %390 = sext i32 %389 to i64
  br label %392

391:                                              ; preds = %383
  br label %392

392:                                              ; preds = %391, %386
  %393 = phi i64 [ %390, %386 ], [ 8585740288, %391 ]
  %394 = icmp ne i64 %393, 0
  br i1 %394, label %395, label %397

395:                                              ; preds = %392
  %396 = load i32, ptr %32, align 4, !tbaa !47
  br label %400

397:                                              ; preds = %392
  %398 = load i16, ptr %24, align 2, !tbaa !16
  %399 = zext i16 %398 to i32
  br label %400

400:                                              ; preds = %397, %395
  %401 = phi i32 [ %396, %395 ], [ %399, %397 ]
  %402 = sext i32 %401 to i64
  %403 = load i64, ptr %27, align 8, !tbaa !12
  %404 = add i64 %402, %403
  %405 = trunc i64 %404 to i8
  %406 = zext i8 %405 to i32
  %407 = sub nsw i32 %406, 161
  %408 = trunc i32 %407 to i8
  store i8 %408, ptr %69, align 1, !tbaa !20
  br label %409

409:                                              ; preds = %697, %400
  %410 = load i8, ptr %69, align 1, !tbaa !20
  %411 = zext i8 %410 to i32
  %412 = load i8, ptr %31, align 1, !tbaa !23, !range !54, !noundef !55
  %413 = trunc i8 %412 to i1
  %414 = zext i1 %413 to i8
  %415 = zext i8 %414 to i32
  %416 = add nsw i32 %415, 13
  %417 = icmp slt i32 %411, %416
  br i1 %417, label %419, label %418

418:                                              ; preds = %409
  store i32 8, ptr %49, align 4
  call void @llvm.lifetime.end.p0(ptr %69) #3
  br label %702

419:                                              ; preds = %409
  call void @llvm.lifetime.start.p0(ptr %70) #3
  store i8 0, ptr %70, align 1, !tbaa !20
  br label %420

420:                                              ; preds = %685, %419
  %421 = load i8, ptr %70, align 1, !tbaa !20
  %422 = sext i8 %421 to i32
  %423 = icmp slt i32 %422, 17
  br i1 %423, label %425, label %424

424:                                              ; preds = %420
  store i32 11, ptr %49, align 4
  call void @llvm.lifetime.end.p0(ptr %70) #3
  br label %696

425:                                              ; preds = %420
  call void @llvm.lifetime.start.p0(ptr %71) #3
  %426 = load i8, ptr @var_16, align 1, !tbaa !20
  store i8 %426, ptr %71, align 1, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr %72) #3
  call void @llvm.lifetime.start.p0(ptr %73) #3
  %427 = load ptr, ptr %38, align 8, !tbaa !75
  %428 = load i8, ptr %70, align 1, !tbaa !20
  %429 = sext i8 %428 to i64
  %430 = getelementptr inbounds i8, ptr %427, i64 %429
  %431 = load i8, ptr %430, align 1, !tbaa !23, !range !54, !noundef !55
  %432 = trunc i8 %431 to i1
  %433 = zext i1 %432 to i8
  store i8 %433, ptr %73, align 1, !tbaa !23
  call void @llvm.lifetime.start.p0(ptr %74) #3
  %434 = load ptr, ptr %41, align 8, !tbaa !75
  %435 = load i8, ptr %69, align 1, !tbaa !20
  %436 = zext i8 %435 to i32
  %437 = sub nsw i32 %436, 1
  %438 = sext i32 %437 to i64
  %439 = getelementptr inbounds i8, ptr %434, i64 %438
  %440 = load i8, ptr %439, align 1, !tbaa !23, !range !54, !noundef !55
  %441 = trunc i8 %440 to i1
  %442 = zext i1 %441 to i8
  store i8 %442, ptr %74, align 1, !tbaa !23
  %443 = load i8, ptr %73, align 1, !tbaa !23, !range !54, !noundef !55
  %444 = trunc i8 %443 to i1
  %445 = zext i1 %444 to i32
  %446 = load i8, ptr %74, align 1, !tbaa !23, !range !54, !noundef !55
  %447 = trunc i8 %446 to i1
  %448 = zext i1 %447 to i32
  %449 = icmp slt i32 %445, %448
  br i1 %449, label %450, label %454

450:                                              ; preds = %425
  %451 = load i8, ptr %73, align 1, !tbaa !23, !range !54, !noundef !55
  %452 = trunc i8 %451 to i1
  %453 = zext i1 %452 to i32
  br label %458

454:                                              ; preds = %425
  %455 = load i8, ptr %74, align 1, !tbaa !23, !range !54, !noundef !55
  %456 = trunc i8 %455 to i1
  %457 = zext i1 %456 to i32
  br label %458

458:                                              ; preds = %454, %450
  %459 = phi i32 [ %453, %450 ], [ %457, %454 ]
  store i32 %459, ptr %75, align 4, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %74) #3
  call void @llvm.lifetime.end.p0(ptr %73) #3
  %460 = load i32, ptr %75, align 4, !tbaa !47
  %461 = sext i32 %460 to i64
  call void @llvm.lifetime.start.p0(ptr %76) #3
  %462 = load ptr, ptr %42, align 8, !tbaa !71
  %463 = load i8, ptr %69, align 1, !tbaa !20
  %464 = zext i8 %463 to i64
  %465 = getelementptr inbounds nuw [17 x [17 x i16]], ptr %462, i64 %464
  %466 = load i8, ptr %69, align 1, !tbaa !20
  %467 = zext i8 %466 to i64
  %468 = getelementptr inbounds nuw [17 x [17 x i16]], ptr %465, i64 0, i64 %467
  %469 = load i8, ptr %70, align 1, !tbaa !20
  %470 = sext i8 %469 to i64
  %471 = getelementptr inbounds [17 x i16], ptr %468, i64 0, i64 %470
  %472 = load i16, ptr %471, align 2, !tbaa !16
  %473 = icmp ne i16 %472, 0
  br i1 %473, label %474, label %480

474:                                              ; preds = %458
  %475 = load ptr, ptr %40, align 8, !tbaa !9
  %476 = load i8, ptr %70, align 1, !tbaa !20
  %477 = sext i8 %476 to i64
  %478 = getelementptr inbounds i64, ptr %475, i64 %477
  %479 = load i64, ptr %478, align 8, !tbaa !12
  br label %489

480:                                              ; preds = %458
  %481 = load ptr, ptr %41, align 8, !tbaa !75
  %482 = load i8, ptr %69, align 1, !tbaa !20
  %483 = zext i8 %482 to i64
  %484 = getelementptr inbounds nuw i8, ptr %481, i64 %483
  %485 = load i8, ptr %484, align 1, !tbaa !23, !range !54, !noundef !55
  %486 = trunc i8 %485 to i1
  %487 = zext i1 %486 to i32
  %488 = sext i32 %487 to i64
  br label %489

489:                                              ; preds = %480, %474
  %490 = phi i64 [ %479, %474 ], [ %488, %480 ]
  store i64 %490, ptr %76, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %77) #3
  store i64 -1, ptr %77, align 8, !tbaa !12
  %491 = load i64, ptr %76, align 8, !tbaa !12
  %492 = load i64, ptr %77, align 8, !tbaa !12
  %493 = icmp ugt i64 %491, %492
  br i1 %493, label %494, label %496

494:                                              ; preds = %489
  %495 = load i64, ptr %76, align 8, !tbaa !12
  br label %498

496:                                              ; preds = %489
  %497 = load i64, ptr %77, align 8, !tbaa !12
  br label %498

498:                                              ; preds = %496, %494
  %499 = phi i64 [ %495, %494 ], [ %497, %496 ]
  store i64 %499, ptr %78, align 8, !tbaa !12
  call void @llvm.lifetime.end.p0(ptr %77) #3
  call void @llvm.lifetime.end.p0(ptr %76) #3
  %500 = load i64, ptr %78, align 8, !tbaa !12
  %501 = sub i64 %461, %500
  %502 = trunc i64 %501 to i8
  store i8 %502, ptr %72, align 1, !tbaa !20
  %503 = load i8, ptr %71, align 1, !tbaa !20
  %504 = sext i8 %503 to i32
  %505 = load i8, ptr %72, align 1, !tbaa !20
  %506 = sext i8 %505 to i32
  %507 = icmp slt i32 %504, %506
  br i1 %507, label %508, label %511

508:                                              ; preds = %498
  %509 = load i8, ptr %71, align 1, !tbaa !20
  %510 = sext i8 %509 to i32
  br label %514

511:                                              ; preds = %498
  %512 = load i8, ptr %72, align 1, !tbaa !20
  %513 = sext i8 %512 to i32
  br label %514

514:                                              ; preds = %511, %508
  %515 = phi i32 [ %510, %508 ], [ %513, %511 ]
  store i32 %515, ptr %79, align 4, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %72) #3
  call void @llvm.lifetime.end.p0(ptr %71) #3
  %516 = load i32, ptr %79, align 4, !tbaa !47
  %517 = trunc i32 %516 to i8
  store i8 %517, ptr @var_16, align 1, !tbaa !20
  %518 = load i8, ptr %69, align 1, !tbaa !20
  %519 = zext i8 %518 to i64
  %520 = getelementptr inbounds nuw [17 x [17 x [17 x i16]]], ptr @arr_13, i64 0, i64 %519
  %521 = load i8, ptr %70, align 1, !tbaa !20
  %522 = sext i8 %521 to i64
  %523 = getelementptr inbounds [17 x [17 x i16]], ptr %520, i64 0, i64 %522
  %524 = load i8, ptr %69, align 1, !tbaa !20
  %525 = zext i8 %524 to i64
  %526 = getelementptr inbounds nuw [17 x i16], ptr %523, i64 0, i64 %525
  store i16 0, ptr %526, align 2, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %80) #3
  store i64 0, ptr %80, align 8, !tbaa !12
  br label %527

527:                                              ; preds = %647, %514
  %528 = load i64, ptr %80, align 8, !tbaa !12
  %529 = load i16, ptr %29, align 2, !tbaa !16
  %530 = sext i16 %529 to i64
  %531 = sub i64 %530, 9632
  %532 = icmp ult i64 %528, %531
  br i1 %532, label %534, label %533

533:                                              ; preds = %527
  store i32 14, ptr %49, align 4
  call void @llvm.lifetime.end.p0(ptr %80) #3
  br label %656

534:                                              ; preds = %527
  call void @llvm.lifetime.start.p0(ptr %81) #3
  %535 = load i16, ptr %29, align 2, !tbaa !16
  %536 = sext i16 %535 to i32
  %537 = sext i32 %536 to i64
  %538 = mul i64 6803031670109266333, %537
  %539 = trunc i64 %538 to i32
  %540 = sub nsw i32 %539, 997666445
  store i32 %540, ptr %81, align 4, !tbaa !47
  br label %541

541:                                              ; preds = %627, %534
  %542 = load i32, ptr %81, align 4, !tbaa !47
  %543 = icmp slt i32 %542, 17
  br i1 %543, label %545, label %544

544:                                              ; preds = %541
  store i32 17, ptr %49, align 4
  call void @llvm.lifetime.end.p0(ptr %81) #3
  br label %646

545:                                              ; preds = %541
  %546 = load ptr, ptr %38, align 8, !tbaa !75
  %547 = load i8, ptr %69, align 1, !tbaa !20
  %548 = zext i8 %547 to i64
  %549 = getelementptr inbounds nuw i8, ptr %546, i64 %548
  %550 = load i8, ptr %549, align 1, !tbaa !23, !range !54, !noundef !55
  %551 = trunc i8 %550 to i1
  %552 = zext i1 %551 to i32
  %553 = load ptr, ptr %44, align 8, !tbaa !75
  %554 = load i8, ptr %69, align 1, !tbaa !20
  %555 = zext i8 %554 to i64
  %556 = getelementptr inbounds nuw i8, ptr %553, i64 %555
  %557 = load i8, ptr %556, align 1, !tbaa !23, !range !54, !noundef !55
  %558 = trunc i8 %557 to i1
  %559 = zext i1 %558 to i32
  %560 = xor i32 %552, %559
  %561 = icmp ne i32 %560, 0
  br i1 %561, label %562, label %581

562:                                              ; preds = %545
  %563 = load ptr, ptr %38, align 8, !tbaa !75
  %564 = load i8, ptr %69, align 1, !tbaa !20
  %565 = zext i8 %564 to i64
  %566 = getelementptr inbounds nuw i8, ptr %563, i64 %565
  %567 = load i8, ptr %566, align 1, !tbaa !23, !range !54, !noundef !55
  %568 = trunc i8 %567 to i1
  br i1 %568, label %569, label %570

569:                                              ; preds = %562
  br label %579

570:                                              ; preds = %562
  %571 = load ptr, ptr %38, align 8, !tbaa !75
  %572 = load i8, ptr %69, align 1, !tbaa !20
  %573 = zext i8 %572 to i64
  %574 = getelementptr inbounds nuw i8, ptr %571, i64 %573
  %575 = load i8, ptr %574, align 1, !tbaa !23, !range !54, !noundef !55
  %576 = trunc i8 %575 to i1
  %577 = zext i1 %576 to i32
  %578 = sext i32 %577 to i64
  br label %579

579:                                              ; preds = %570, %569
  %580 = phi i64 [ -1594285041115134445, %569 ], [ %578, %570 ]
  br label %586

581:                                              ; preds = %545
  %582 = load i32, ptr %23, align 4, !tbaa !47
  %583 = icmp ne i32 %582, 0
  %584 = zext i1 %583 to i32
  %585 = sext i32 %584 to i64
  br label %586

586:                                              ; preds = %581, %579
  %587 = phi i64 [ %580, %579 ], [ %585, %581 ]
  %588 = trunc i64 %587 to i16
  store i16 %588, ptr @var_17, align 2, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %82) #3
  %589 = load i16, ptr %24, align 2, !tbaa !16
  %590 = zext i16 %589 to i32
  store i32 %590, ptr %82, align 4, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %83) #3
  %591 = load i32, ptr %23, align 4, !tbaa !47
  %592 = icmp ne i32 %591, 0
  br i1 %592, label %593, label %600

593:                                              ; preds = %586
  %594 = load ptr, ptr %43, align 8, !tbaa !71
  %595 = load i8, ptr %69, align 1, !tbaa !20
  %596 = zext i8 %595 to i64
  %597 = getelementptr inbounds nuw i16, ptr %594, i64 %596
  %598 = load i16, ptr %597, align 2, !tbaa !16
  %599 = zext i16 %598 to i32
  br label %602

600:                                              ; preds = %586
  %601 = load i32, ptr %25, align 4, !tbaa !47
  br label %602

602:                                              ; preds = %600, %593
  %603 = phi i32 [ %599, %593 ], [ %601, %600 ]
  %604 = sub i32 0, %603
  store i32 %604, ptr %83, align 4, !tbaa !47
  %605 = load i32, ptr %82, align 4, !tbaa !47
  %606 = load i32, ptr %83, align 4, !tbaa !47
  %607 = icmp ult i32 %605, %606
  br i1 %607, label %608, label %610

608:                                              ; preds = %602
  %609 = load i32, ptr %82, align 4, !tbaa !47
  br label %612

610:                                              ; preds = %602
  %611 = load i32, ptr %83, align 4, !tbaa !47
  br label %612

612:                                              ; preds = %610, %608
  %613 = phi i32 [ %609, %608 ], [ %611, %610 ]
  store i32 %613, ptr %84, align 4, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %83) #3
  call void @llvm.lifetime.end.p0(ptr %82) #3
  %614 = load i32, ptr %84, align 4, !tbaa !47
  %615 = load i8, ptr %69, align 1, !tbaa !20
  %616 = zext i8 %615 to i64
  %617 = getelementptr inbounds nuw [17 x [17 x [17 x [17 x i32]]]], ptr @arr_21, i64 0, i64 %616
  %618 = load i8, ptr %69, align 1, !tbaa !20
  %619 = zext i8 %618 to i64
  %620 = getelementptr inbounds nuw [17 x [17 x [17 x i32]]], ptr %617, i64 0, i64 %619
  %621 = load i8, ptr %69, align 1, !tbaa !20
  %622 = zext i8 %621 to i64
  %623 = getelementptr inbounds nuw [17 x [17 x i32]], ptr %620, i64 0, i64 %622
  %624 = load i8, ptr %69, align 1, !tbaa !20
  %625 = zext i8 %624 to i64
  %626 = getelementptr inbounds nuw [17 x i32], ptr %623, i64 0, i64 %625
  store i32 %614, ptr %626, align 4, !tbaa !47
  br label %627

627:                                              ; preds = %612
  %628 = load ptr, ptr %42, align 8, !tbaa !71
  %629 = load i64, ptr %80, align 8, !tbaa !12
  %630 = getelementptr inbounds nuw [17 x [17 x i16]], ptr %628, i64 %629
  %631 = load i8, ptr %69, align 1, !tbaa !20
  %632 = zext i8 %631 to i32
  %633 = sub nsw i32 %632, 2
  %634 = sext i32 %633 to i64
  %635 = getelementptr inbounds [17 x [17 x i16]], ptr %630, i64 0, i64 %634
  %636 = load i8, ptr %69, align 1, !tbaa !20
  %637 = zext i8 %636 to i32
  %638 = sub nsw i32 %637, 2
  %639 = sext i32 %638 to i64
  %640 = getelementptr inbounds [17 x i16], ptr %635, i64 0, i64 %639
  %641 = load i16, ptr %640, align 2, !tbaa !16
  %642 = zext i16 %641 to i32
  %643 = sub nsw i32 %642, 7608
  %644 = load i32, ptr %81, align 4, !tbaa !47
  %645 = add nsw i32 %644, %643
  store i32 %645, ptr %81, align 4, !tbaa !47
  br label %541, !llvm.loop !79

646:                                              ; preds = %544
  br label %647

647:                                              ; preds = %646
  %648 = load ptr, ptr %39, align 8, !tbaa !9
  %649 = load i8, ptr %69, align 1, !tbaa !20
  %650 = zext i8 %649 to i64
  %651 = getelementptr inbounds nuw i64, ptr %648, i64 %650
  %652 = load i64, ptr %651, align 8, !tbaa !12
  %653 = sub i64 %652, 8067777059786506716
  %654 = load i64, ptr %80, align 8, !tbaa !12
  %655 = add i64 %654, %653
  store i64 %655, ptr %80, align 8, !tbaa !12
  br label %527, !llvm.loop !80

656:                                              ; preds = %533
  %657 = load ptr, ptr %40, align 8, !tbaa !9
  %658 = load i8, ptr %69, align 1, !tbaa !20
  %659 = zext i8 %658 to i64
  %660 = getelementptr inbounds nuw i64, ptr %657, i64 %659
  %661 = load i64, ptr %660, align 8, !tbaa !12
  %662 = icmp ne i64 %661, 0
  %663 = zext i1 %662 to i32
  %664 = xor i32 %663, -1
  %665 = icmp ne i32 %664, 0
  br i1 %665, label %666, label %674

666:                                              ; preds = %656
  %667 = load ptr, ptr %41, align 8, !tbaa !75
  %668 = load i8, ptr %69, align 1, !tbaa !20
  %669 = zext i8 %668 to i64
  %670 = getelementptr inbounds nuw i8, ptr %667, i64 %669
  %671 = load i8, ptr %670, align 1, !tbaa !23, !range !54, !noundef !55
  %672 = trunc i8 %671 to i1
  %673 = zext i1 %672 to i32
  br label %675

674:                                              ; preds = %656
  br label %675

675:                                              ; preds = %674, %666
  %676 = phi i32 [ %673, %666 ], [ 93, %674 ]
  %677 = icmp ne i32 %676, 0
  %678 = load i8, ptr %69, align 1, !tbaa !20
  %679 = zext i8 %678 to i64
  %680 = getelementptr inbounds nuw [17 x [17 x i8]], ptr @arr_22, i64 0, i64 %679
  %681 = load i8, ptr %69, align 1, !tbaa !20
  %682 = zext i8 %681 to i64
  %683 = getelementptr inbounds nuw [17 x i8], ptr %680, i64 0, i64 %682
  %684 = zext i1 %677 to i8
  store i8 %684, ptr %683, align 1, !tbaa !23
  br label %685

685:                                              ; preds = %675
  %686 = load ptr, ptr %40, align 8, !tbaa !9
  %687 = getelementptr inbounds nuw i64, ptr %686, i64 1
  %688 = load i64, ptr %687, align 8, !tbaa !12
  %689 = trunc i64 %688 to i8
  %690 = sext i8 %689 to i32
  %691 = sub nsw i32 %690, 65
  %692 = load i8, ptr %70, align 1, !tbaa !20
  %693 = sext i8 %692 to i32
  %694 = add nsw i32 %693, %691
  %695 = trunc i32 %694 to i8
  store i8 %695, ptr %70, align 1, !tbaa !20
  br label %420, !llvm.loop !81

696:                                              ; preds = %424
  br label %697

697:                                              ; preds = %696
  %698 = load i8, ptr %69, align 1, !tbaa !20
  %699 = zext i8 %698 to i32
  %700 = add nsw i32 %699, 4
  %701 = trunc i32 %700 to i8
  store i8 %701, ptr %69, align 1, !tbaa !20
  br label %409, !llvm.loop !82

702:                                              ; preds = %418
  %703 = load i32, ptr %25, align 4, !tbaa !47
  %704 = trunc i32 %703 to i16
  store i16 %704, ptr @var_18, align 2, !tbaa !16
  br label %705

705:                                              ; preds = %702, %108
  call void @llvm.lifetime.start.p0(ptr %85) #3
  store i32 93, ptr %85, align 4, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %86) #3
  %706 = load i32, ptr %30, align 4, !tbaa !47
  %707 = icmp ne i32 %706, 0
  br i1 %707, label %708, label %709

708:                                              ; preds = %705
  br label %711

709:                                              ; preds = %705
  %710 = load i32, ptr %30, align 4, !tbaa !47
  br label %711

711:                                              ; preds = %709, %708
  %712 = phi i32 [ -28006, %708 ], [ %710, %709 ]
  store i32 %712, ptr %86, align 4, !tbaa !47
  %713 = load i32, ptr %85, align 4, !tbaa !47
  %714 = load i32, ptr %86, align 4, !tbaa !47
  %715 = icmp sgt i32 %713, %714
  br i1 %715, label %716, label %718

716:                                              ; preds = %711
  %717 = load i32, ptr %85, align 4, !tbaa !47
  br label %720

718:                                              ; preds = %711
  %719 = load i32, ptr %86, align 4, !tbaa !47
  br label %720

720:                                              ; preds = %718, %716
  %721 = phi i32 [ %717, %716 ], [ %719, %718 ]
  store i32 %721, ptr %87, align 4, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %86) #3
  call void @llvm.lifetime.end.p0(ptr %85) #3
  %722 = load i32, ptr %87, align 4, !tbaa !47
  store i32 %722, ptr @var_19, align 4, !tbaa !47
  ret void
}

; uselistorder directives
uselistorder ptr @llvm.lifetime.start.p0, { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45 }
uselistorder ptr @llvm.lifetime.end.p0, { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45 }

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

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
!10 = !{!"p1 long long", !11, i64 0}
!11 = !{!"any pointer", !4, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"long long", !4, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"long", !4, i64 0}
!16 = !{!17, !17, i64 0}
!17 = !{!"short", !4, i64 0}
!18 = distinct !{!18, !19}
!19 = !{!"llvm.loop.mustprogress"}
!20 = !{!4, !4, i64 0}
!21 = distinct !{!21, !19}
!22 = distinct !{!22, !19}
!23 = !{!24, !24, i64 0}
!24 = !{!"_Bool", !4, i64 0}
!25 = distinct !{!25, !19}
!26 = distinct !{!26, !19}
!27 = distinct !{!27, !19}
!28 = distinct !{!28, !19}
!29 = distinct !{!29, !19}
!30 = distinct !{!30, !19}
!31 = distinct !{!31, !19}
!32 = distinct !{!32, !19}
!33 = distinct !{!33, !19}
!34 = distinct !{!34, !19}
!35 = distinct !{!35, !19}
!36 = distinct !{!36, !19}
!37 = distinct !{!37, !19}
!38 = distinct !{!38, !19}
!39 = distinct !{!39, !19}
!40 = distinct !{!40, !19}
!41 = distinct !{!41, !19}
!42 = distinct !{!42, !19}
!43 = distinct !{!43, !19}
!44 = distinct !{!44, !19}
!45 = distinct !{!45, !19}
!46 = distinct !{!46, !19}
!47 = !{!3, !3, i64 0}
!48 = distinct !{!48, !19}
!49 = distinct !{!49, !19}
!50 = distinct !{!50, !19}
!51 = distinct !{!51, !19}
!52 = distinct !{!52, !19}
!53 = distinct !{!53, !19}
!54 = !{i8 0, i8 2}
!55 = !{}
!56 = distinct !{!56, !19}
!57 = distinct !{!57, !19}
!58 = distinct !{!58, !19}
!59 = distinct !{!59, !19}
!60 = distinct !{!60, !19}
!61 = distinct !{!61, !19}
!62 = distinct !{!62, !19}
!63 = distinct !{!63, !19}
!64 = distinct !{!64, !19}
!65 = distinct !{!65, !19}
!66 = distinct !{!66, !19}
!67 = distinct !{!67, !19}
!68 = distinct !{!68, !19}
!69 = distinct !{!69, !19}
!70 = distinct !{!70, !19}
!71 = !{!72, !72, i64 0}
!72 = !{!"p1 short", !11, i64 0}
!73 = !{!74, !74, i64 0}
!74 = !{!"p1 omnipotent char", !11, i64 0}
!75 = !{!76, !76, i64 0}
!76 = !{!"p1 _Bool", !11, i64 0}
!77 = distinct !{!77, !19}
!78 = distinct !{!78, !19}
!79 = distinct !{!79, !19}
!80 = distinct !{!80, !19}
!81 = distinct !{!81, !19}
!82 = distinct !{!82, !19}
