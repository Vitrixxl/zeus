// step OUT SKIP_MS N PROGRAM ARGS... : lets PROGRAM run SKIP_MS, then N instructions one by one: rip, the 16 registers and fs of each to OUT; its map to OUT.map
#include <stdio.h>
#include <stdlib.h>
#include <signal.h>
#include <unistd.h>
#include <sys/ptrace.h>
#include <sys/user.h>
#include <sys/wait.h>
int main(int c, char **v) {
  int ms = atoi(v[2]), n = atoi(v[3]), st; pid_t p = fork();
  if (!p) { freopen("/dev/null", "w", stdout); execv(v[4], v + 4); _exit(127); }
  usleep(ms * 1000); if (ptrace(PTRACE_ATTACH, p, 0, 0)) { perror("attach"); kill(p, SIGKILL); return 1; } waitpid(p, &st, 0);
  char b[300]; snprintf(b, 300, "cat /proc/%d/maps > %s.map", p, v[1]); system(b);
  FILE *f = fopen(v[1], "wb"); struct user_regs_struct r;
  for (int i = 0; i < n; i++) { ptrace(PTRACE_GETREGS, p, 0, &r);
    unsigned long o[18] = {r.rip, r.rax, r.rcx, r.rdx, r.rbx, r.rsp, r.rbp, r.rsi, r.rdi, r.r8, r.r9, r.r10, r.r11, r.r12, r.r13, r.r14, r.r15, r.fs_base}; fwrite(o, 8, 18, f);
    ptrace(PTRACE_SINGLESTEP, p, 0, 0); waitpid(p, &st, 0); if (!WIFSTOPPED(st) || WSTOPSIG(st) != SIGTRAP) { fprintf(stderr, "stopped at %d\n", i); break; } }
  fclose(f); kill(p, SIGKILL); waitpid(p, &st, 0); return 0; }
