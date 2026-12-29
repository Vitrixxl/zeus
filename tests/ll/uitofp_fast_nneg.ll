; LLVM prints the fast-math flags before nneg. Must be read (found by nest: "type 'nneg' is not supported").
define float @f(i32 %x) {
  %r = uitofp contract nneg i32 %x to float
  ret float %r
}
