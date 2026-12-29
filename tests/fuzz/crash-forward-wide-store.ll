; opt/fold.rs:89: a narrow load after a wider constant vector store.

define void @autogen_SD1539797634() {
BB:
  %A1 = alloca <8 x i64>, align 64
  store i16 0, ptr %A1, align 2
  br label %CF280

CF280:                                            ; preds = %CF280, %BB
  %L17 = load i16, ptr %A1, align 2
  store <8 x float> zeroinitializer, ptr %A1, align 32
  br label %CF280
}
