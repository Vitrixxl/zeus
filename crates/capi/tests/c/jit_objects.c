// ORC on objects made by gcc: linking, process symbols, thread-local variables, exceptions, removal.
#include "common.h"
#include <llvm-c/LLJIT.h>
#include <pthread.h>
#include <unistd.h>
static char dir[] = "/tmp/zeusjitXXXXXX";
static LLVMMemoryBufferRef obj(const char *name, const char *src, const char *cc) {
  char p[300], cmd[900]; sprintf(p, "%s/%s", dir, name); FILE *f = fopen(p, "w"); fputs(src, f); fclose(f);
  sprintf(cmd, "%s -w -c %s -o %s.o", cc, p, p); if (system(cmd)) exit(9);
  strcat(p, ".o"); LLVMMemoryBufferRef b; char *e; if (LLVMCreateMemoryBufferWithContentsOfFile(p, &b, &e)) { puts(e); exit(8); } return b;
}
static void ok(const char *w, LLVMErrorRef e) { if (e) { char *s = LLVMGetErrorMessage(e); printf("%s: %s\n", w, s); LLVMDisposeErrorMessage(s); } else printf("%s: ok\n", w); }
static void *(*th)(void *);
int host(int x) { return x * 3; }
static LLVMErrorRef gen(LLVMOrcDefinitionGeneratorRef g, void *ctx, LLVMOrcLookupStateRef *s, LLVMOrcLookupKind k, LLVMOrcJITDylibRef jd, LLVMOrcJITDylibLookupFlags fl, LLVMOrcCLookupSet set, size_t n) {
  for (size_t i = 0; i < n; i++) if (!strcmp(LLVMOrcSymbolStringPoolEntryStr(set[i].Name), "made_up")) { LLVMOrcRetainSymbolStringPoolEntry(set[i].Name); LLVMOrcCSymbolMapPair p = {set[i].Name, {(uint64_t)host, {LLVMJITSymbolGenericFlagsExported | LLVMJITSymbolGenericFlagsCallable, 0}}}; return LLVMOrcJITDylibDefine(jd, LLVMOrcAbsoluteSymbols(&p, 1)); }
  return 0;
}
int main() {
  setvbuf(stdout, 0, _IOLBF, 0); mkdtemp(dir); LLVMInitializeX86TargetInfo(); LLVMInitializeX86Target(); LLVMInitializeX86TargetMC(); LLVMInitializeX86AsmPrinter();
  LLVMOrcLLJITRef j; ok("create", LLVMOrcCreateLLJIT(&j, 0)); printf("%s %d %s\n", LLVMOrcLLJITGetTripleString(j), LLVMOrcLLJITGetGlobalPrefix(j), LLVMOrcLLJITGetDataLayoutStr(j)); LLVMOrcJITDylibRef jd = LLVMOrcLLJITGetMainJITDylib(j);
  ok("a", LLVMOrcLLJITAddObjectFile(j, jd, obj("a.c", "#include <stdio.h>\n#include <math.h>\nextern int other(int); extern int table[]; static int st[4] = {1,2,3,4}; int com; const char *names[] = {\"zero\", \"one\", \"two\"}; int *pt = &st[2]; double sq(double x) { return sqrt(x) + 0.5; }\nint sw(int x) { switch (x) { case 0: return 5; case 1: return 77; case 2: return 9; case 3: return -4; case 4: return 8; case 5: return 1234; } return 0; }\nint run(int x) { com += x; fprintf(stdout, \"in run %d %s %d %d\\n\", x, names[x % 3], *pt, com); fflush(stdout); return other(x) + table[1] + sw(x); }", "gcc -O2 -fPIC")));
  ok("b", LLVMOrcLLJITAddObjectFile(j, jd, obj("b.c", "extern double sq(double); int table[3] = {10, 20, 30}; int other(int x) { return (int)sq(x * x); } __attribute__((weak)) int wk(void) { return 1; } extern int gone(void) __attribute__((weak)); int has(void) { return gone ? 1 : 0; }", "gcc -O1 -fPIC")));
  LLVMOrcExecutorAddress a; ok("lookup", LLVMOrcLLJITLookup(j, &a, "run")); int (*run)(int) = (void *)a; for (int i = 0; i < 7; i++) printf("%d\n", run(i)); ok("lookup", LLVMOrcLLJITLookup(j, &a, "has")); printf("has %d\n", ((int (*)(void))a)());
  ok("missing", LLVMOrcLLJITLookup(j, &a, "nowhere")); printf("%d\n", a == 0);
  ok("dup", LLVMOrcLLJITAddObjectFile(j, jd, obj("d.c", "int other(int x) { return 0; }", "gcc"))); ok("undef", LLVMOrcLLJITAddObjectFile(j, jd, obj("u.c", "extern int nothere(void); int u(void) { return nothere(); }", "gcc -fPIC")));
  LLVMOrcExecutionSessionSetErrorReporter(LLVMOrcLLJITGetExecutionSession(j), 0, 0);
  printf("cxx lib %d\n", LLVMLoadLibraryPermanently("libstdc++.so.6"));
  ok("e", LLVMOrcLLJITAddObjectFile(j, jd, obj("e.cpp", "#include <stdexcept>\n#include <string>\n#include <vector>\nstruct D { int *p; ~D() { ++*p; } }; int thrower(int x) { if (x > 2) throw std::runtime_error(\"big \" + std::to_string(x)); return x; }\nextern \"C\" int tr(int x) { int n = 0; try { D d{&n}; std::vector<int> v(x, 3); return thrower(x) + v.size(); } catch (const std::exception &e) { return 100 * n + std::string(e.what()).size(); } }", "g++ -O2 -fPIC")));
  ok("lookup", LLVMOrcLLJITLookup(j, &a, "tr")); if (a) for (int i = 0; i < 5; i++) printf("tr %d\n", ((int (*)(int))a)(i));
  LLVMOrcResourceTrackerRef rt = LLVMOrcJITDylibCreateResourceTracker(jd); for (int i = 1; i <= 2; i++) { char s[100]; sprintf(s, "int ver(void) { return %d; }", i); ok("rt", LLVMOrcLLJITAddObjectFileWithRT(j, rt, obj("v.c", s, "gcc"))); ok("lookup", LLVMOrcLLJITLookup(j, &a, "ver")); printf("ver %d\n", ((int (*)(void))a)()); ok("remove", LLVMOrcResourceTrackerRemove(rt)); LLVMOrcReleaseResourceTracker(rt); ok("gone", LLVMOrcLLJITLookup(j, &a, "ver")); rt = LLVMOrcJITDylibCreateResourceTracker(jd); } LLVMOrcReleaseResourceTracker(rt);
  LLVMOrcCSymbolMapPair p = {LLVMOrcLLJITMangleAndIntern(j, "host_fn"), {(uint64_t)host, {LLVMJITSymbolGenericFlagsExported | LLVMJITSymbolGenericFlagsCallable, 0}}}; ok("abs", LLVMOrcJITDylibDefine(jd, LLVMOrcAbsoluteSymbols(&p, 1))); LLVMOrcJITDylibAddGenerator(jd, LLVMOrcCreateCustomCAPIDefinitionGenerator(gen, 0, 0)); ok("h", LLVMOrcLLJITAddObjectFile(j, jd, obj("h.c", "extern int host_fn(int), made_up(int); int h(int x) { return host_fn(x) + made_up(1); }", "gcc -fPIC"))); ok("lookup", LLVMOrcLLJITLookup(j, &a, "h")); if (a) printf("h %d\n", ((int (*)(int))a)(5));
  ok("dispose", LLVMOrcDisposeLLJIT(j)); char cmd[100]; sprintf(cmd, "rm -r %s", dir); system(cmd); return 0;
}
