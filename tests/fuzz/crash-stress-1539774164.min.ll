; ModuleID = '<bc file>'

define void @autogen_SD1539774164() {
BB:
  %A4 = alloca <8 x i32>, align 32
  store <4 x i64> zeroinitializer, ptr %A4, align 32
  br label %CF308

CF308:                                            ; preds = %CF308, %BB
  br i1 false, label %CF308, label %CF309

CF309:                                            ; preds = %CF309, %CF308
  br i1 false, label %CF309, label %CF310

CF310:                                            ; preds = %CF310, %CF309
  %L258 = load <2 x i16>, ptr %A4, align 4
  store i32 0, ptr %A4, align 4
  br label %CF310
}
