; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-12/best.ll'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@seed = global i64 0, align 8
@var_1 = global i8 -89, align 1
@var_7 = global i8 -64, align 1
@var_8 = global i8 33, align 1
@zero = global i32 0, align 4
@arr_1 = global [11 x [11 x i8]] zeroinitializer, align 16
@arr_13 = global [11 x [11 x [11 x i64]]] zeroinitializer, align 16
@arr_16 = global [11 x [11 x [11 x [11 x [11 x [11 x i64]]]]]] zeroinitializer, align 16
@.str = constant [6 x i8] c"%llu\0A\00", align 1
@var_10 = global i16 14126, align 2
@var_11 = global i8 1, align 1
@var_12 = global i16 10565, align 2
@arr_4 = global [11 x i16] zeroinitializer, align 16
@var_13 = global i64 1140820543251675065, align 8
@var_14 = global i8 52, align 1
@var_15 = global i64 -5651228532516090253, align 8
@arr_12 = global [11 x i64] zeroinitializer, align 16
@arr_17 = global [11 x [11 x [11 x i16]]] zeroinitializer, align 16
@var_16 = global i64 8563884399769127752, align 8
@arr_18 = global [11 x i32] zeroinitializer, align 16
@var_17 = global i16 11655, align 2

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
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #3
  store i64 0, ptr %1, align 8, !tbaa !14
  br label %19

19:                                               ; preds = %37, %0
  %20 = load i64, ptr %1, align 8, !tbaa !14
  %21 = icmp ult i64 %20, 11
  br i1 %21, label %23, label %22

22:                                               ; preds = %19
  store i32 2, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %1) #3
  br label %40

23:                                               ; preds = %19
  call void @llvm.lifetime.start.p0(ptr %3) #3
  store i64 0, ptr %3, align 8, !tbaa !14
  br label %24

24:                                               ; preds = %33, %23
  %25 = load i64, ptr %3, align 8, !tbaa !14
  %26 = icmp ult i64 %25, 11
  br i1 %26, label %28, label %27

27:                                               ; preds = %24
  store i32 5, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #3
  br label %36

28:                                               ; preds = %24
  %29 = load i64, ptr %1, align 8, !tbaa !14
  %30 = getelementptr inbounds nuw [11 x [11 x i8]], ptr @arr_1, i64 0, i64 %29
  %31 = load i64, ptr %3, align 8, !tbaa !14
  %32 = getelementptr inbounds nuw [11 x i8], ptr %30, i64 0, i64 %31
  store i8 25, ptr %32, align 1, !tbaa !16
  br label %33

33:                                               ; preds = %28
  %34 = load i64, ptr %3, align 8, !tbaa !14
  %35 = add i64 %34, 1
  store i64 %35, ptr %3, align 8, !tbaa !14
  br label %24, !llvm.loop !17

36:                                               ; preds = %27
  br label %37

37:                                               ; preds = %36
  %38 = load i64, ptr %1, align 8, !tbaa !14
  %39 = add i64 %38, 1
  store i64 %39, ptr %1, align 8, !tbaa !14
  br label %19, !llvm.loop !19

40:                                               ; preds = %22
  call void @llvm.lifetime.start.p0(ptr %4) #3
  store i64 0, ptr %4, align 8, !tbaa !14
  br label %41

41:                                               ; preds = %70, %40
  %42 = load i64, ptr %4, align 8, !tbaa !14
  %43 = icmp ult i64 %42, 11
  br i1 %43, label %45, label %44

44:                                               ; preds = %41
  store i32 8, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #3
  br label %73

45:                                               ; preds = %41
  call void @llvm.lifetime.start.p0(ptr %5) #3
  store i64 0, ptr %5, align 8, !tbaa !14
  br label %46

46:                                               ; preds = %66, %45
  %47 = load i64, ptr %5, align 8, !tbaa !14
  %48 = icmp ult i64 %47, 11
  br i1 %48, label %50, label %49

49:                                               ; preds = %46
  store i32 11, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #3
  br label %69

50:                                               ; preds = %46
  call void @llvm.lifetime.start.p0(ptr %6) #3
  store i64 0, ptr %6, align 8, !tbaa !14
  br label %51

51:                                               ; preds = %62, %50
  %52 = load i64, ptr %6, align 8, !tbaa !14
  %53 = icmp ult i64 %52, 11
  br i1 %53, label %55, label %54

54:                                               ; preds = %51
  store i32 14, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #3
  br label %65

55:                                               ; preds = %51
  %56 = load i64, ptr %4, align 8, !tbaa !14
  %57 = getelementptr inbounds nuw [11 x [11 x [11 x i64]]], ptr @arr_13, i64 0, i64 %56
  %58 = load i64, ptr %5, align 8, !tbaa !14
  %59 = getelementptr inbounds nuw [11 x [11 x i64]], ptr %57, i64 0, i64 %58
  %60 = load i64, ptr %6, align 8, !tbaa !14
  %61 = getelementptr inbounds nuw [11 x i64], ptr %59, i64 0, i64 %60
  store i64 -1691507648427465560, ptr %61, align 8, !tbaa !12
  br label %62

62:                                               ; preds = %55
  %63 = load i64, ptr %6, align 8, !tbaa !14
  %64 = add i64 %63, 1
  store i64 %64, ptr %6, align 8, !tbaa !14
  br label %51, !llvm.loop !20

65:                                               ; preds = %54
  br label %66

66:                                               ; preds = %65
  %67 = load i64, ptr %5, align 8, !tbaa !14
  %68 = add i64 %67, 1
  store i64 %68, ptr %5, align 8, !tbaa !14
  br label %46, !llvm.loop !21

69:                                               ; preds = %49
  br label %70

70:                                               ; preds = %69
  %71 = load i64, ptr %4, align 8, !tbaa !14
  %72 = add i64 %71, 1
  store i64 %72, ptr %4, align 8, !tbaa !14
  br label %41, !llvm.loop !22

73:                                               ; preds = %44
  call void @llvm.lifetime.start.p0(ptr %7) #3
  store i64 0, ptr %7, align 8, !tbaa !14
  br label %74

74:                                               ; preds = %141, %73
  %75 = load i64, ptr %7, align 8, !tbaa !14
  %76 = icmp ult i64 %75, 11
  br i1 %76, label %78, label %77

77:                                               ; preds = %74
  store i32 17, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #3
  br label %144

78:                                               ; preds = %74
  call void @llvm.lifetime.start.p0(ptr %8) #3
  store i64 0, ptr %8, align 8, !tbaa !14
  br label %79

79:                                               ; preds = %137, %78
  %80 = load i64, ptr %8, align 8, !tbaa !14
  %81 = icmp ult i64 %80, 11
  br i1 %81, label %83, label %82

82:                                               ; preds = %79
  store i32 20, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #3
  br label %140

83:                                               ; preds = %79
  call void @llvm.lifetime.start.p0(ptr %9) #3
  store i64 0, ptr %9, align 8, !tbaa !14
  br label %84

84:                                               ; preds = %133, %83
  %85 = load i64, ptr %9, align 8, !tbaa !14
  %86 = icmp ult i64 %85, 11
  br i1 %86, label %88, label %87

87:                                               ; preds = %84
  store i32 23, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %9) #3
  br label %136

88:                                               ; preds = %84
  call void @llvm.lifetime.start.p0(ptr %10) #3
  store i64 0, ptr %10, align 8, !tbaa !14
  br label %89

89:                                               ; preds = %129, %88
  %90 = load i64, ptr %10, align 8, !tbaa !14
  %91 = icmp ult i64 %90, 11
  br i1 %91, label %93, label %92

92:                                               ; preds = %89
  store i32 26, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %10) #3
  br label %132

93:                                               ; preds = %89
  call void @llvm.lifetime.start.p0(ptr %11) #3
  store i64 0, ptr %11, align 8, !tbaa !14
  br label %94

94:                                               ; preds = %125, %93
  %95 = load i64, ptr %11, align 8, !tbaa !14
  %96 = icmp ult i64 %95, 11
  br i1 %96, label %98, label %97

97:                                               ; preds = %94
  store i32 29, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %11) #3
  br label %128

98:                                               ; preds = %94
  call void @llvm.lifetime.start.p0(ptr %12) #3
  store i64 0, ptr %12, align 8, !tbaa !14
  br label %99

99:                                               ; preds = %121, %98
  %100 = load i64, ptr %12, align 8, !tbaa !14
  %101 = icmp ult i64 %100, 11
  br i1 %101, label %103, label %102

102:                                              ; preds = %99
  store i32 32, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %12) #3
  br label %124

103:                                              ; preds = %99
  %104 = load i64, ptr %12, align 8, !tbaa !14
  %105 = urem i64 %104, 2
  %106 = icmp eq i64 %105, 0
  %107 = zext i1 %106 to i64
  %108 = select i1 %106, i64 -8593874941486147928, i64 -8274420974492037698
  %109 = load i64, ptr %7, align 8, !tbaa !14
  %110 = getelementptr inbounds nuw [11 x [11 x [11 x [11 x [11 x [11 x i64]]]]]], ptr @arr_16, i64 0, i64 %109
  %111 = load i64, ptr %8, align 8, !tbaa !14
  %112 = getelementptr inbounds nuw [11 x [11 x [11 x [11 x [11 x i64]]]]], ptr %110, i64 0, i64 %111
  %113 = load i64, ptr %9, align 8, !tbaa !14
  %114 = getelementptr inbounds nuw [11 x [11 x [11 x [11 x i64]]]], ptr %112, i64 0, i64 %113
  %115 = load i64, ptr %10, align 8, !tbaa !14
  %116 = getelementptr inbounds nuw [11 x [11 x [11 x i64]]], ptr %114, i64 0, i64 %115
  %117 = load i64, ptr %11, align 8, !tbaa !14
  %118 = getelementptr inbounds nuw [11 x [11 x i64]], ptr %116, i64 0, i64 %117
  %119 = load i64, ptr %12, align 8, !tbaa !14
  %120 = getelementptr inbounds nuw [11 x i64], ptr %118, i64 0, i64 %119
  store i64 %108, ptr %120, align 8, !tbaa !12
  br label %121

121:                                              ; preds = %103
  %122 = load i64, ptr %12, align 8, !tbaa !14
  %123 = add i64 %122, 1
  store i64 %123, ptr %12, align 8, !tbaa !14
  br label %99, !llvm.loop !23

124:                                              ; preds = %102
  br label %125

125:                                              ; preds = %124
  %126 = load i64, ptr %11, align 8, !tbaa !14
  %127 = add i64 %126, 1
  store i64 %127, ptr %11, align 8, !tbaa !14
  br label %94, !llvm.loop !24

128:                                              ; preds = %97
  br label %129

129:                                              ; preds = %128
  %130 = load i64, ptr %10, align 8, !tbaa !14
  %131 = add i64 %130, 1
  store i64 %131, ptr %10, align 8, !tbaa !14
  br label %89, !llvm.loop !25

132:                                              ; preds = %92
  br label %133

133:                                              ; preds = %132
  %134 = load i64, ptr %9, align 8, !tbaa !14
  %135 = add i64 %134, 1
  store i64 %135, ptr %9, align 8, !tbaa !14
  br label %84, !llvm.loop !26

136:                                              ; preds = %87
  br label %137

137:                                              ; preds = %136
  %138 = load i64, ptr %8, align 8, !tbaa !14
  %139 = add i64 %138, 1
  store i64 %139, ptr %8, align 8, !tbaa !14
  br label %79, !llvm.loop !27

140:                                              ; preds = %82
  br label %141

141:                                              ; preds = %140
  %142 = load i64, ptr %7, align 8, !tbaa !14
  %143 = add i64 %142, 1
  store i64 %143, ptr %7, align 8, !tbaa !14
  br label %74, !llvm.loop !28

144:                                              ; preds = %77
  call void @llvm.lifetime.start.p0(ptr %13) #3
  store i64 0, ptr %13, align 8, !tbaa !14
  br label %145

145:                                              ; preds = %152, %144
  %146 = load i64, ptr %13, align 8, !tbaa !14
  %147 = icmp ult i64 %146, 11
  br i1 %147, label %149, label %148

148:                                              ; preds = %145
  store i32 35, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %13) #3
  br label %155

149:                                              ; preds = %145
  %150 = load i64, ptr %13, align 8, !tbaa !14
  %151 = getelementptr inbounds nuw [11 x i16], ptr @arr_4, i64 0, i64 %150
  store i16 30770, ptr %151, align 2, !tbaa !29
  br label %152

152:                                              ; preds = %149
  %153 = load i64, ptr %13, align 8, !tbaa !14
  %154 = add i64 %153, 1
  store i64 %154, ptr %13, align 8, !tbaa !14
  br label %145, !llvm.loop !31

155:                                              ; preds = %148
  call void @llvm.lifetime.start.p0(ptr %14) #3
  store i64 0, ptr %14, align 8, !tbaa !14
  br label %156

156:                                              ; preds = %163, %155
  %157 = load i64, ptr %14, align 8, !tbaa !14
  %158 = icmp ult i64 %157, 11
  br i1 %158, label %160, label %159

159:                                              ; preds = %156
  store i32 38, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %14) #3
  br label %166

160:                                              ; preds = %156
  %161 = load i64, ptr %14, align 8, !tbaa !14
  %162 = getelementptr inbounds nuw [11 x i64], ptr @arr_12, i64 0, i64 %161
  store i64 3405815384386201408, ptr %162, align 8, !tbaa !12
  br label %163

163:                                              ; preds = %160
  %164 = load i64, ptr %14, align 8, !tbaa !14
  %165 = add i64 %164, 1
  store i64 %165, ptr %14, align 8, !tbaa !14
  br label %156, !llvm.loop !32

166:                                              ; preds = %159
  call void @llvm.lifetime.start.p0(ptr %15) #3
  store i64 0, ptr %15, align 8, !tbaa !14
  br label %167

167:                                              ; preds = %202, %166
  %168 = load i64, ptr %15, align 8, !tbaa !14
  %169 = icmp ult i64 %168, 11
  br i1 %169, label %171, label %170

170:                                              ; preds = %167
  store i32 41, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %15) #3
  br label %205

171:                                              ; preds = %167
  call void @llvm.lifetime.start.p0(ptr %16) #3
  store i64 0, ptr %16, align 8, !tbaa !14
  br label %172

172:                                              ; preds = %198, %171
  %173 = load i64, ptr %16, align 8, !tbaa !14
  %174 = icmp ult i64 %173, 11
  br i1 %174, label %176, label %175

175:                                              ; preds = %172
  store i32 44, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %16) #3
  br label %201

176:                                              ; preds = %172
  call void @llvm.lifetime.start.p0(ptr %17) #3
  store i64 0, ptr %17, align 8, !tbaa !14
  br label %177

177:                                              ; preds = %194, %176
  %178 = load i64, ptr %17, align 8, !tbaa !14
  %179 = icmp ult i64 %178, 11
  br i1 %179, label %181, label %180

180:                                              ; preds = %177
  store i32 47, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %17) #3
  br label %197

181:                                              ; preds = %177
  %182 = load i64, ptr %15, align 8, !tbaa !14
  %183 = urem i64 %182, 2
  %184 = icmp eq i64 %183, 0
  %185 = zext i1 %184 to i64
  %186 = select i1 %184, i32 27821, i32 23031
  %187 = trunc i32 %186 to i16
  %188 = load i64, ptr %15, align 8, !tbaa !14
  %189 = getelementptr inbounds nuw [11 x [11 x [11 x i16]]], ptr @arr_17, i64 0, i64 %188
  %190 = load i64, ptr %16, align 8, !tbaa !14
  %191 = getelementptr inbounds nuw [11 x [11 x i16]], ptr %189, i64 0, i64 %190
  %192 = load i64, ptr %17, align 8, !tbaa !14
  %193 = getelementptr inbounds nuw [11 x i16], ptr %191, i64 0, i64 %192
  store i16 %187, ptr %193, align 2, !tbaa !29
  br label %194

194:                                              ; preds = %181
  %195 = load i64, ptr %17, align 8, !tbaa !14
  %196 = add i64 %195, 1
  store i64 %196, ptr %17, align 8, !tbaa !14
  br label %177, !llvm.loop !33

197:                                              ; preds = %180
  br label %198

198:                                              ; preds = %197
  %199 = load i64, ptr %16, align 8, !tbaa !14
  %200 = add i64 %199, 1
  store i64 %200, ptr %16, align 8, !tbaa !14
  br label %172, !llvm.loop !34

201:                                              ; preds = %175
  br label %202

202:                                              ; preds = %201
  %203 = load i64, ptr %15, align 8, !tbaa !14
  %204 = add i64 %203, 1
  store i64 %204, ptr %15, align 8, !tbaa !14
  br label %167, !llvm.loop !35

205:                                              ; preds = %170
  call void @llvm.lifetime.start.p0(ptr %18) #3
  store i64 0, ptr %18, align 8, !tbaa !14
  br label %206

206:                                              ; preds = %213, %205
  %207 = load i64, ptr %18, align 8, !tbaa !14
  %208 = icmp ult i64 %207, 11
  br i1 %208, label %210, label %209

209:                                              ; preds = %206
  store i32 50, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %18) #3
  br label %216

210:                                              ; preds = %206
  %211 = load i64, ptr %18, align 8, !tbaa !14
  %212 = getelementptr inbounds nuw [11 x i32], ptr @arr_18, i64 0, i64 %211
  store i32 -308906617, ptr %212, align 4, !tbaa !36
  br label %213

213:                                              ; preds = %210
  %214 = load i64, ptr %18, align 8, !tbaa !14
  %215 = add i64 %214, 1
  store i64 %215, ptr %18, align 8, !tbaa !14
  br label %206, !llvm.loop !37

216:                                              ; preds = %209
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind sspstrong uwtable
define void @checksum() #0 {
  %1 = alloca i64, align 8
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = load i16, ptr @var_10, align 2, !tbaa !29
  %9 = zext i16 %8 to i64
  call void @hash(ptr noundef @seed, i64 noundef %9)
  %10 = load i8, ptr @var_11, align 1, !tbaa !38, !range !40, !noundef !41
  %11 = trunc i8 %10 to i1
  %12 = zext i1 %11 to i64
  call void @hash(ptr noundef @seed, i64 noundef %12)
  %13 = load i16, ptr @var_12, align 2, !tbaa !29
  %14 = zext i16 %13 to i64
  call void @hash(ptr noundef @seed, i64 noundef %14)
  %15 = load i64, ptr @var_13, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %15)
  %16 = load i8, ptr @var_14, align 1, !tbaa !16
  %17 = sext i8 %16 to i64
  call void @hash(ptr noundef @seed, i64 noundef %17)
  %18 = load i64, ptr @var_15, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %18)
  %19 = load i64, ptr @var_16, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %19)
  %20 = load i16, ptr @var_17, align 2, !tbaa !29
  %21 = zext i16 %20 to i64
  call void @hash(ptr noundef @seed, i64 noundef %21)
  call void @llvm.lifetime.start.p0(ptr %1) #3
  store i64 0, ptr %1, align 8, !tbaa !14
  br label %22

22:                                               ; preds = %31, %0
  %23 = load i64, ptr %1, align 8, !tbaa !14
  %24 = icmp ult i64 %23, 11
  br i1 %24, label %26, label %25

25:                                               ; preds = %22
  call void @llvm.lifetime.end.p0(ptr %1) #3
  br label %34

26:                                               ; preds = %22
  %27 = load i64, ptr %1, align 8, !tbaa !14
  %28 = getelementptr inbounds nuw [11 x i16], ptr @arr_4, i64 0, i64 %27
  %29 = load i16, ptr %28, align 2, !tbaa !29
  %30 = zext i16 %29 to i64
  call void @hash(ptr noundef @seed, i64 noundef %30)
  br label %31

31:                                               ; preds = %26
  %32 = load i64, ptr %1, align 8, !tbaa !14
  %33 = add i64 %32, 1
  store i64 %33, ptr %1, align 8, !tbaa !14
  br label %22, !llvm.loop !42

34:                                               ; preds = %25
  call void @llvm.lifetime.start.p0(ptr %2) #3
  store i64 0, ptr %2, align 8, !tbaa !14
  br label %35

35:                                               ; preds = %43, %34
  %36 = load i64, ptr %2, align 8, !tbaa !14
  %37 = icmp ult i64 %36, 11
  br i1 %37, label %39, label %38

38:                                               ; preds = %35
  call void @llvm.lifetime.end.p0(ptr %2) #3
  br label %46

39:                                               ; preds = %35
  %40 = load i64, ptr %2, align 8, !tbaa !14
  %41 = getelementptr inbounds nuw [11 x i64], ptr @arr_12, i64 0, i64 %40
  %42 = load i64, ptr %41, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %42)
  br label %43

43:                                               ; preds = %39
  %44 = load i64, ptr %2, align 8, !tbaa !14
  %45 = add i64 %44, 1
  store i64 %45, ptr %2, align 8, !tbaa !14
  br label %35, !llvm.loop !43

46:                                               ; preds = %38
  call void @llvm.lifetime.start.p0(ptr %3) #3
  store i64 0, ptr %3, align 8, !tbaa !14
  br label %47

47:                                               ; preds = %78, %46
  %48 = load i64, ptr %3, align 8, !tbaa !14
  %49 = icmp ult i64 %48, 11
  br i1 %49, label %51, label %50

50:                                               ; preds = %47
  store i32 8, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #3
  br label %81

51:                                               ; preds = %47
  call void @llvm.lifetime.start.p0(ptr %5) #3
  store i64 0, ptr %5, align 8, !tbaa !14
  br label %52

52:                                               ; preds = %74, %51
  %53 = load i64, ptr %5, align 8, !tbaa !14
  %54 = icmp ult i64 %53, 11
  br i1 %54, label %56, label %55

55:                                               ; preds = %52
  store i32 11, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #3
  br label %77

56:                                               ; preds = %52
  call void @llvm.lifetime.start.p0(ptr %6) #3
  store i64 0, ptr %6, align 8, !tbaa !14
  br label %57

57:                                               ; preds = %70, %56
  %58 = load i64, ptr %6, align 8, !tbaa !14
  %59 = icmp ult i64 %58, 11
  br i1 %59, label %61, label %60

60:                                               ; preds = %57
  store i32 14, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #3
  br label %73

61:                                               ; preds = %57
  %62 = load i64, ptr %3, align 8, !tbaa !14
  %63 = getelementptr inbounds nuw [11 x [11 x [11 x i16]]], ptr @arr_17, i64 0, i64 %62
  %64 = load i64, ptr %5, align 8, !tbaa !14
  %65 = getelementptr inbounds nuw [11 x [11 x i16]], ptr %63, i64 0, i64 %64
  %66 = load i64, ptr %6, align 8, !tbaa !14
  %67 = getelementptr inbounds nuw [11 x i16], ptr %65, i64 0, i64 %66
  %68 = load i16, ptr %67, align 2, !tbaa !29
  %69 = zext i16 %68 to i64
  call void @hash(ptr noundef @seed, i64 noundef %69)
  br label %70

70:                                               ; preds = %61
  %71 = load i64, ptr %6, align 8, !tbaa !14
  %72 = add i64 %71, 1
  store i64 %72, ptr %6, align 8, !tbaa !14
  br label %57, !llvm.loop !44

73:                                               ; preds = %60
  br label %74

74:                                               ; preds = %73
  %75 = load i64, ptr %5, align 8, !tbaa !14
  %76 = add i64 %75, 1
  store i64 %76, ptr %5, align 8, !tbaa !14
  br label %52, !llvm.loop !45

77:                                               ; preds = %55
  br label %78

78:                                               ; preds = %77
  %79 = load i64, ptr %3, align 8, !tbaa !14
  %80 = add i64 %79, 1
  store i64 %80, ptr %3, align 8, !tbaa !14
  br label %47, !llvm.loop !46

81:                                               ; preds = %50
  call void @llvm.lifetime.start.p0(ptr %7) #3
  store i64 0, ptr %7, align 8, !tbaa !14
  br label %82

82:                                               ; preds = %91, %81
  %83 = load i64, ptr %7, align 8, !tbaa !14
  %84 = icmp ult i64 %83, 11
  br i1 %84, label %86, label %85

85:                                               ; preds = %82
  store i32 17, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #3
  br label %94

86:                                               ; preds = %82
  %87 = load i64, ptr %7, align 8, !tbaa !14
  %88 = getelementptr inbounds nuw [11 x i32], ptr @arr_18, i64 0, i64 %87
  %89 = load i32, ptr %88, align 4, !tbaa !36
  %90 = sext i32 %89 to i64
  call void @hash(ptr noundef @seed, i64 noundef %90)
  br label %91

91:                                               ; preds = %86
  %92 = load i64, ptr %7, align 8, !tbaa !14
  %93 = add i64 %92, 1
  store i64 %93, ptr %7, align 8, !tbaa !14
  br label %82, !llvm.loop !47

94:                                               ; preds = %85
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define i32 @main() #0 {
  call void @init()
  %1 = load i8, ptr @var_1, align 1, !tbaa !16
  %2 = load i8, ptr @var_7, align 1, !tbaa !16
  %3 = load i8, ptr @var_8, align 1, !tbaa !16
  %4 = load i32, ptr @zero, align 4, !tbaa !36
  call void @test(i8 noundef signext %1, i8 noundef signext %2, i8 noundef signext %3, i32 noundef %4, ptr noundef @arr_1, ptr noundef @arr_13, ptr noundef @arr_16)
  call void @checksum()
  %5 = load i64, ptr @seed, align 8, !tbaa !12
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %5)
  ret i32 0
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind sspstrong uwtable
define void @test(i8 noundef signext %0, i8 noundef signext %1, i8 noundef signext %2, i32 noundef %3, ptr noundef %4, ptr noundef %5, ptr noundef %6) #0 {
  %8 = alloca i8, align 1
  %9 = alloca i8, align 1
  %10 = alloca i8, align 1
  %11 = alloca i32, align 4
  %12 = alloca ptr, align 8
  %13 = alloca ptr, align 8
  %14 = alloca ptr, align 8
  %15 = alloca i8, align 1
  %16 = alloca i8, align 1
  %17 = alloca i32, align 4
  %18 = alloca i16, align 2
  %19 = alloca i8, align 1
  %20 = alloca i32, align 4
  store i8 %0, ptr %8, align 1, !tbaa !16
  store i8 %1, ptr %9, align 1, !tbaa !16
  store i8 %2, ptr %10, align 1, !tbaa !16
  store i32 %3, ptr %11, align 4, !tbaa !36
  store ptr %4, ptr %12, align 8, !tbaa !48
  store ptr %5, ptr %13, align 8, !tbaa !9
  store ptr %6, ptr %14, align 8, !tbaa !9
  %21 = load i8, ptr %9, align 1, !tbaa !16
  %22 = sext i8 %21 to i16
  store i16 %22, ptr @var_10, align 2, !tbaa !29
  %23 = load i8, ptr %10, align 1, !tbaa !16
  %24 = sext i8 %23 to i32
  %25 = icmp ne i32 %24, 0
  %26 = zext i1 %25 to i8
  store i8 %26, ptr @var_11, align 1, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %15) #3
  store i8 0, ptr %15, align 1, !tbaa !16
  br label %27

27:                                               ; preds = %53, %7
  %28 = load i8, ptr %15, align 1, !tbaa !16
  %29 = zext i8 %28 to i32
  %30 = load i8, ptr %8, align 1, !tbaa !16
  %31 = zext i8 %30 to i32
  %32 = sub nsw i32 %31, 156
  %33 = icmp slt i32 %29, %32
  br i1 %33, label %35, label %34

34:                                               ; preds = %27
  call void @llvm.lifetime.end.p0(ptr %15) #3
  br label %58

35:                                               ; preds = %27
  %36 = load i16, ptr @var_12, align 2, !tbaa !29
  %37 = zext i16 %36 to i32
  %38 = sub nsw i32 %37, 1
  %39 = trunc i32 %38 to i16
  store i16 %39, ptr @var_12, align 2, !tbaa !29
  %40 = load ptr, ptr %12, align 8, !tbaa !48
  %41 = load i8, ptr %15, align 1, !tbaa !16
  %42 = zext i8 %41 to i64
  %43 = getelementptr inbounds nuw [11 x i8], ptr %40, i64 %42
  %44 = load i8, ptr %15, align 1, !tbaa !16
  %45 = zext i8 %44 to i64
  %46 = getelementptr inbounds nuw [11 x i8], ptr %43, i64 0, i64 %45
  %47 = load i8, ptr %46, align 1, !tbaa !16
  %48 = zext i8 %47 to i32
  %49 = trunc i32 %48 to i16
  %50 = load i8, ptr %15, align 1, !tbaa !16
  %51 = zext i8 %50 to i64
  %52 = getelementptr inbounds nuw [11 x i16], ptr @arr_4, i64 0, i64 %51
  store i16 %49, ptr %52, align 2, !tbaa !29
  br label %53

53:                                               ; preds = %35
  %54 = load i8, ptr %15, align 1, !tbaa !16
  %55 = zext i8 %54 to i32
  %56 = add nsw i32 %55, 2
  %57 = trunc i32 %56 to i8
  store i8 %57, ptr %15, align 1, !tbaa !16
  br label %27, !llvm.loop !50

58:                                               ; preds = %34
  call void @llvm.lifetime.start.p0(ptr %16) #3
  store i8 0, ptr %16, align 1, !tbaa !16
  br label %59

59:                                               ; preds = %180, %58
  %60 = load i8, ptr %16, align 1, !tbaa !16
  %61 = zext i8 %60 to i32
  %62 = load i8, ptr %8, align 1, !tbaa !16
  %63 = zext i8 %62 to i32
  %64 = sub nsw i32 %63, 156
  %65 = icmp slt i32 %61, %64
  br i1 %65, label %67, label %66

66:                                               ; preds = %59
  store i32 5, ptr %17, align 4
  call void @llvm.lifetime.end.p0(ptr %16) #3
  br label %185

67:                                               ; preds = %59
  %68 = load ptr, ptr %12, align 8, !tbaa !48
  %69 = load i8, ptr %16, align 1, !tbaa !16
  %70 = zext i8 %69 to i64
  %71 = getelementptr inbounds nuw [11 x i8], ptr %68, i64 %70
  %72 = load i8, ptr %16, align 1, !tbaa !16
  %73 = zext i8 %72 to i64
  %74 = getelementptr inbounds nuw [11 x i8], ptr %71, i64 0, i64 %73
  %75 = load i8, ptr %74, align 1, !tbaa !16
  %76 = zext i8 %75 to i64
  %77 = load i64, ptr @var_13, align 8, !tbaa !12
  %78 = and i64 %77, %76
  store i64 %78, ptr @var_13, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %18) #3
  store i16 0, ptr %18, align 2, !tbaa !29
  br label %79

79:                                               ; preds = %144, %67
  %80 = load i16, ptr %18, align 2, !tbaa !29
  %81 = zext i16 %80 to i32
  %82 = icmp slt i32 %81, 11
  br i1 %82, label %84, label %83

83:                                               ; preds = %79
  store i32 8, ptr %17, align 4
  call void @llvm.lifetime.end.p0(ptr %18) #3
  br label %149

84:                                               ; preds = %79
  %85 = load i8, ptr @var_14, align 1, !tbaa !16
  %86 = sext i8 %85 to i32
  %87 = xor i32 %86, 0
  %88 = trunc i32 %87 to i8
  store i8 %88, ptr @var_14, align 1, !tbaa !16
  store i64 4294967295, ptr @var_15, align 8, !tbaa !12
  %89 = load i8, ptr %16, align 1, !tbaa !16
  %90 = zext i8 %89 to i64
  %91 = getelementptr inbounds nuw [11 x i64], ptr @arr_12, i64 0, i64 %90
  store i64 1, ptr %91, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %19) #3
  store i8 0, ptr %19, align 1, !tbaa !38
  br label %92

92:                                               ; preds = %136, %84
  %93 = load i8, ptr %19, align 1, !tbaa !38, !range !40, !noundef !41
  %94 = trunc i8 %93 to i1
  %95 = zext i1 %94 to i32
  %96 = icmp slt i32 %95, 1
  br i1 %96, label %98, label %97

97:                                               ; preds = %92
  store i32 11, ptr %17, align 4
  call void @llvm.lifetime.end.p0(ptr %19) #3
  br label %143

98:                                               ; preds = %92
  call void @llvm.lifetime.start.p0(ptr %20) #3
  %99 = load ptr, ptr %13, align 8, !tbaa !9
  %100 = load i8, ptr %16, align 1, !tbaa !16
  %101 = zext i8 %100 to i64
  %102 = getelementptr inbounds nuw [11 x [11 x i64]], ptr %99, i64 %101
  %103 = load i8, ptr %16, align 1, !tbaa !16
  %104 = zext i8 %103 to i64
  %105 = getelementptr inbounds nuw [11 x [11 x i64]], ptr %102, i64 0, i64 %104
  %106 = load i8, ptr %16, align 1, !tbaa !16
  %107 = zext i8 %106 to i64
  %108 = getelementptr inbounds nuw [11 x i64], ptr %105, i64 0, i64 %107
  %109 = load i64, ptr %108, align 8, !tbaa !12
  %110 = trunc i64 %109 to i32
  %111 = sub i32 %110, 2023744680
  store i32 %111, ptr %20, align 4, !tbaa !36
  br label %112

112:                                              ; preds = %132, %98
  %113 = load i32, ptr %20, align 4, !tbaa !36
  %114 = icmp ult i32 %113, 11
  br i1 %114, label %116, label %115

115:                                              ; preds = %112
  store i32 14, ptr %17, align 4
  call void @llvm.lifetime.end.p0(ptr %20) #3
  br label %135

116:                                              ; preds = %112
  %117 = load i8, ptr %9, align 1, !tbaa !16
  %118 = sext i8 %117 to i16
  %119 = load i8, ptr %19, align 1, !tbaa !38, !range !40, !noundef !41
  %120 = trunc i8 %119 to i1
  %121 = zext i1 %120 to i64
  %122 = getelementptr inbounds nuw [11 x [11 x [11 x i16]]], ptr @arr_17, i64 0, i64 %121
  %123 = load i16, ptr %18, align 2, !tbaa !29
  %124 = zext i16 %123 to i64
  %125 = getelementptr inbounds nuw [11 x [11 x i16]], ptr %122, i64 0, i64 %124
  %126 = load i8, ptr %19, align 1, !tbaa !38, !range !40, !noundef !41
  %127 = trunc i8 %126 to i1
  %128 = zext i1 %127 to i64
  %129 = getelementptr inbounds nuw [11 x i16], ptr %125, i64 0, i64 %128
  store i16 %118, ptr %129, align 2, !tbaa !29
  %130 = load i64, ptr @var_16, align 8, !tbaa !12
  %131 = or i64 %130, 6840736162741242031
  store i64 %131, ptr @var_16, align 8, !tbaa !12
  br label %132

132:                                              ; preds = %116
  %133 = load i32, ptr %20, align 4, !tbaa !36
  %134 = add i32 %133, 2
  store i32 %134, ptr %20, align 4, !tbaa !36
  br label %112, !llvm.loop !51

135:                                              ; preds = %115
  br label %136

136:                                              ; preds = %135
  %137 = load i8, ptr %19, align 1, !tbaa !38, !range !40, !noundef !41
  %138 = trunc i8 %137 to i1
  %139 = zext i1 %138 to i32
  %140 = add nsw i32 %139, 1
  %141 = icmp ne i32 %140, 0
  %142 = zext i1 %141 to i8
  store i8 %142, ptr %19, align 1, !tbaa !38
  br label %92, !llvm.loop !52

143:                                              ; preds = %97
  br label %144

144:                                              ; preds = %143
  %145 = load i16, ptr %18, align 2, !tbaa !29
  %146 = zext i16 %145 to i32
  %147 = add nsw i32 %146, 2
  %148 = trunc i32 %147 to i16
  store i16 %148, ptr %18, align 2, !tbaa !29
  br label %79, !llvm.loop !53

149:                                              ; preds = %83
  %150 = load ptr, ptr %14, align 8, !tbaa !9
  %151 = load i8, ptr %16, align 1, !tbaa !16
  %152 = zext i8 %151 to i64
  %153 = getelementptr inbounds nuw [11 x [11 x [11 x [11 x [11 x i64]]]]], ptr %150, i64 %152
  %154 = load i8, ptr %16, align 1, !tbaa !16
  %155 = zext i8 %154 to i64
  %156 = getelementptr inbounds nuw [11 x [11 x [11 x [11 x [11 x i64]]]]], ptr %153, i64 0, i64 %155
  %157 = load i8, ptr %16, align 1, !tbaa !16
  %158 = zext i8 %157 to i64
  %159 = getelementptr inbounds nuw [11 x [11 x [11 x [11 x i64]]]], ptr %156, i64 0, i64 %158
  %160 = load i8, ptr %16, align 1, !tbaa !16
  %161 = zext i8 %160 to i64
  %162 = getelementptr inbounds nuw [11 x [11 x [11 x i64]]], ptr %159, i64 0, i64 %161
  %163 = load i8, ptr %16, align 1, !tbaa !16
  %164 = zext i8 %163 to i64
  %165 = getelementptr inbounds nuw [11 x [11 x i64]], ptr %162, i64 0, i64 %164
  %166 = load i8, ptr %16, align 1, !tbaa !16
  %167 = zext i8 %166 to i64
  %168 = getelementptr inbounds nuw [11 x i64], ptr %165, i64 0, i64 %167
  %169 = load i64, ptr %168, align 8, !tbaa !12
  %170 = icmp ne i64 %169, 0
  %171 = xor i1 %170, true
  %172 = zext i1 %171 to i32
  %173 = load i8, ptr %16, align 1, !tbaa !16
  %174 = zext i8 %173 to i64
  %175 = getelementptr inbounds nuw [11 x i32], ptr @arr_18, i64 0, i64 %174
  store i32 %172, ptr %175, align 4, !tbaa !36
  %176 = load i16, ptr @var_17, align 2, !tbaa !29
  %177 = zext i16 %176 to i32
  %178 = sub nsw i32 %177, 61197
  %179 = trunc i32 %178 to i16
  store i16 %179, ptr @var_17, align 2, !tbaa !29
  br label %180

180:                                              ; preds = %149
  %181 = load i8, ptr %16, align 1, !tbaa !16
  %182 = zext i8 %181 to i32
  %183 = add nsw i32 %182, 2
  %184 = trunc i32 %183 to i8
  store i8 %184, ptr %16, align 1, !tbaa !16
  br label %59, !llvm.loop !54

185:                                              ; preds = %66
  ret void
}

; uselistorder directives
uselistorder ptr @llvm.lifetime.start.p0, { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11 }
uselistorder ptr @llvm.lifetime.end.p0, { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11 }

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
!16 = !{!4, !4, i64 0}
!17 = distinct !{!17, !18}
!18 = !{!"llvm.loop.mustprogress"}
!19 = distinct !{!19, !18}
!20 = distinct !{!20, !18}
!21 = distinct !{!21, !18}
!22 = distinct !{!22, !18}
!23 = distinct !{!23, !18}
!24 = distinct !{!24, !18}
!25 = distinct !{!25, !18}
!26 = distinct !{!26, !18}
!27 = distinct !{!27, !18}
!28 = distinct !{!28, !18}
!29 = !{!30, !30, i64 0}
!30 = !{!"short", !4, i64 0}
!31 = distinct !{!31, !18}
!32 = distinct !{!32, !18}
!33 = distinct !{!33, !18}
!34 = distinct !{!34, !18}
!35 = distinct !{!35, !18}
!36 = !{!3, !3, i64 0}
!37 = distinct !{!37, !18}
!38 = !{!39, !39, i64 0}
!39 = !{!"_Bool", !4, i64 0}
!40 = !{i8 0, i8 2}
!41 = !{}
!42 = distinct !{!42, !18}
!43 = distinct !{!43, !18}
!44 = distinct !{!44, !18}
!45 = distinct !{!45, !18}
!46 = distinct !{!46, !18}
!47 = distinct !{!47, !18}
!48 = !{!49, !49, i64 0}
!49 = !{!"p1 omnipotent char", !11, i64 0}
!50 = distinct !{!50, !18}
!51 = distinct !{!51, !18}
!52 = distinct !{!52, !18}
!53 = distinct !{!53, !18}
!54 = distinct !{!54, !18}
