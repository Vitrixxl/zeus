/* Runs CoreMark, compiled to WebAssembly, in the interpreter. usage: wasm3_bench ms-per-clock-call file.wasm */
#include "common.h"
#include "wasm3.h"

static uint32_t now, step;
/* A clock that always advances the same way: CoreMark then does the same number of iterations every time. */
static const void *clock_ms(IM3Runtime rt, IM3ImportContext ctx, uint64_t *sp, void *mem) {
  *(uint32_t *)sp = now += step;
  return NULL;
}
#define TRY(x) do { M3Result r_ = (x); if (r_) return printf("%s\n", r_), 1; } while (0)
int main(int argc, char **argv) {
  size_t n;
  step = atoi(argv[1]);
  unsigned char *code = load(argv[2], &n);
  IM3Environment env = m3_NewEnvironment();
  IM3Runtime rt = m3_NewRuntime(env, 64 * 1024, NULL);
  IM3Module mod;
  IM3Function f;
  TRY(m3_ParseModule(env, &mod, code, n));
  TRY(m3_LoadModule(rt, mod));
  TRY(m3_LinkRawFunction(mod, "env", "clock_ms", "i()", clock_ms));
  TRY(m3_FindFunction(&f, rt, "run"));
  TRY(m3_CallV(f));
  float score = 0;
  TRY(m3_GetResultsV(f, &score));
  printf("%.3f after %u calls of the clock\n", score, now / step);
}
