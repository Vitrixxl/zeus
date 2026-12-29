#include <llvm-c/Core.h>
#include <llvm-c/Target.h>
#include <stdio.h>
#define P(v) do{char*s=LLVMPrintValueToString(v);puts(s);LLVMDisposeMessage(s);}while(0)
static void ops(const char*n,LLVMValueRef v){printf("%s: %d ops:",n,LLVMGetNumOperands(v));for(int i=0;i<LLVMGetNumOperands(v);i++){LLVMValueRef o=LLVMGetOperand(v,i);if(!o){printf(" null;");continue;}if(LLVMValueIsBasicBlock(o))printf(" bb %s;",LLVMGetValueName(o));else{char*s=LLVMPrintValueToString(o);printf(" [%.40s];",s);}}puts("");}
int main(){
 LLVMContextRef c=LLVMContextCreate();LLVMModuleRef m=LLVMModuleCreateWithNameInContext("m\"x",c);LLVMBuilderRef b=LLVMCreateBuilderInContext(c);
 LLVMTypeRef i32=LLVMInt32TypeInContext(c),i64=LLVMInt64TypeInContext(c),i8=LLVMInt8TypeInContext(c),ptr=LLVMPointerTypeInContext(c,0),dbl=LLVMDoubleTypeInContext(c),v=LLVMVoidTypeInContext(c),i1=LLVMInt1TypeInContext(c);
 LLVMTypeRef ps[]={i32,ptr,dbl,i1};LLVMTypeRef ft=LLVMFunctionType(i32,ps,4,0);
 LLVMValueRef f=LLVMAddFunction(m,"f",ft);LLVMValueRef f2=LLVMAddFunction(m,"f",ft);
 LLVMBasicBlockRef e=LLVMAppendBasicBlockInContext(c,f,"entry"),x=LLVMAppendBasicBlockInContext(c,f,"x"),y=LLVMAppendBasicBlockInContext(c,f,"x"),z=LLVMAppendBasicBlockInContext(c,f,"");
 LLVMPositionBuilderAtEnd(b,e);
 LLVMValueRef a0=LLVMGetParam(f,0),a1=LLVMGetParam(f,1),a2=LLVMGetParam(f,2),a3=LLVMGetParam(f,3);
 LLVMSetValueName2(a0,"x",1);
 LLVMValueRef s1=LLVMBuildAdd(b,a0,a0,"x");LLVMValueRef s2=LLVMBuildAdd(b,s1,a0,"");
 LLVMValueRef br=LLVMBuildCondBr(b,a3,x,y);ops("condbr",br);
 LLVMPositionBuilderAtEnd(b,x);LLVMValueRef sw=LLVMBuildSwitch(b,a0,y,2);LLVMAddCase(sw,LLVMConstInt(i32,5,0),z);LLVMAddCase(sw,LLVMConstInt(i32,6,0),y);ops("switch",sw);P(sw);
 LLVMPositionBuilderAtEnd(b,y);LLVMValueRef args[]={a0,a1,a2,a3};LLVMValueRef inv=LLVMBuildInvoke2(b,ft,f2,args,4,z,x,"inv");ops("invoke",inv);
 LLVMPositionBuilderAtEnd(b,z);LLVMValueRef ib=LLVMBuildIndirectBr(b,a1,2);LLVMAddDestination(ib,x);LLVMAddDestination(ib,y);ops("ibr",ib);
 P(LLVMConstReal(dbl,1.0));P(LLVMConstReal(dbl,0.1));P(LLVMConstReal(LLVMFloatTypeInContext(c),0.1));P(LLVMConstReal(LLVMHalfTypeInContext(c),0.1));P(LLVMConstReal(LLVMX86FP80TypeInContext(c),0.1));P(LLVMConstReal(LLVMFP128TypeInContext(c),0.1));P(LLVMConstReal(LLVMBFloatTypeInContext(c),1.5));P(LLVMConstReal(LLVMPPCFP128TypeInContext(c),0.1));P(LLVMConstReal(dbl,1e300));P(LLVMConstReal(dbl,1.0/0.0));P(LLVMConstReal(dbl,-0.0));P(LLVMConstReal(LLVMFloatTypeInContext(c),1e10));P(LLVMConstReal(LLVMFloatTypeInContext(c),0.5));P(LLVMConstReal(LLVMHalfTypeInContext(c),1));P(LLVMConstReal(LLVMX86FP80TypeInContext(c),1));P(LLVMConstReal(dbl,0.0/0.0));P(LLVMConstReal(dbl,123456789.0));
 LLVMValueRef vv[]={LLVMConstInt(i32,7,0),LLVMConstInt(i32,7,0)};P(LLVMConstVector(vv,2));vv[1]=LLVMConstInt(i32,8,0);P(LLVMConstVector(vv,2));P(LLVMConstArray2(i32,vv,2));P(LLVMConstStructInContext(c,vv,2,0));P(LLVMConstStringInContext2(c,"a\"b\n",4,0));
 LLVMValueRef g=LLVMAddGlobal(m,LLVMArrayType2(i64,4),"g");LLVMValueRef ix[]={LLVMConstInt(i32,0,0),LLVMConstInt(i32,2,0)};P(LLVMConstGEP2(LLVMArrayType2(i64,4),g,ix,2));P(LLVMConstPtrToInt(g,i64));P(LLVMConstAdd(LLVMConstPtrToInt(g,i64),LLVMConstInt(i64,5,0)));P(LLVMConstTrunc(LLVMConstPtrToInt(g,i64),i8));P(LLVMSizeOf(i64));P(LLVMAlignOf(i64));P(LLVMConstNeg(LLVMConstInt(i32,5,0)));P(LLVMConstIntToPtr(LLVMConstInt(i64,8,0),ptr));P(LLVMConstPtrToInt(LLVMConstNull(ptr),i64));
 LLVMDumpModule(m);
 LLVMBuilderRef b2=LLVMCreateBuilderInContext(c);LLVMPositionBuilderBefore(b2,s2);
 LLVMValueRef t[]={LLVMConstInt(i64,3,0),a0};
 LLVMBuildLoad2(b2,i64,a1,"ld");LLVMBuildLoad2(b2,i32,a1,"");LLVMBuildStore(b2,a2,a1);LLVMBuildAlloca(b2,i32,"al");LLVMBuildArrayAlloca(b2,i64,a0,"al");LLVMBuildMalloc(b2,i64,"m");LLVMBuildArrayMalloc(b2,i64,a0,"ma");LLVMBuildFree(b2,a1);LLVMBuildMemCpy(b2,a1,8,a1,4,LLVMConstInt(i64,64,0));LLVMBuildMemMove(b2,a1,8,a1,4,LLVMConstInt(i32,64,0));LLVMBuildMemSet(b2,a1,LLVMConstInt(i8,0,0),LLVMConstInt(i64,64,0),4);LLVMBuildGlobalString(b2,"hello","str");LLVMBuildGlobalStringPtr(b2,"hello","");LLVMBuildPtrDiff2(b2,i64,a1,a1,"pd");LLVMBuildIsNull(b2,a1,"isn");LLVMBuildNeg(b2,a0,"neg");LLVMBuildNot(b2,a0,"not");LLVMBuildFNeg(b2,a2,"fneg");LLVMBuildFence(b2,LLVMAtomicOrderingSequentiallyConsistent,1,"");LLVMBuildAtomicRMW(b2,LLVMAtomicRMWBinOpAdd,a1,a0,LLVMAtomicOrderingAcquire,0);LLVMBuildAtomicCmpXchg(b2,a1,a0,a0,LLVMAtomicOrderingAcquireRelease,LLVMAtomicOrderingAcquire,1);LLVMBuildVAArg(b2,a1,i32,"va");LLVMBuildSelect(b2,a3,a0,a0,"sel");LLVMBuildFreeze(b2,a0,"fr");LLVMBuildGEP2(b2,i64,a1,t,1,"gep");LLVMBuildInBoundsGEP2(b2,i64,a1,t+1,1,"gep");LLVMBuildStructGEP2(b2,LLVMStructTypeInContext(c,ps,3,1),a1,2,"sg");
 LLVMValueRef call=LLVMBuildCall2(b2,ft,f2,args,4,"call");LLVMSetTailCall(call,1);ops("call",call);
 LLVMValueRef sq=LLVMAddFunction(m,"llvm.sqrt.f64",LLVMFunctionType(dbl,&dbl,1,0));LLVMBuildCall2(b2,LLVMFunctionType(dbl,&dbl,1,0),sq,&a2,1,"sq");
 LLVMTypeRef st=LLVMStructCreateNamed(c,"foo bar");LLVMTypeRef st2=LLVMStructCreateNamed(c,"foo bar");LLVMTypeRef st3=LLVMStructCreateNamed(c,"");LLVMStructSetBody(st,ps,2,0);LLVMAddGlobal(m,st,"gs");LLVMAddGlobal(m,st2,"gs2");LLVMAddGlobal(m,st3,"gs3");LLVMSetInitializer(LLVMAddGlobal(m,st,"gs"),LLVMConstNull(st));
 LLVMSetDataLayout(m,"e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128");LLVMSetTarget(m,"x86_64-pc-linux-gnu");
 LLVMBuildLoad2(b2,i64,a1,"ld");LLVMBuildAlloca(b2,st,"al");LLVMBuildLoad2(b2,LLVMIntTypeInContext(c,24),a1,"");
 char*s=LLVMPrintModuleToString(m);puts(s);
}
