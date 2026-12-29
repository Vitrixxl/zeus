; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-271192-18/best.ll"

define void @autogen_SD1539794454() {
BB:
  %A2 = alloca <4 x i64>, align 32
  br label %CF

CF:                                               ; preds = %CF, %BB
  br i1 false, label %CF, label %CF212

CF212:                                            ; preds = %CF212, %CF
  %L108 = load <4 x i8>, ptr %A2, align 4
  store i1 false, ptr %A2, align 1
  store <16 x i16> zeroinitializer, ptr %A2, align 32
  br label %CF212
}
