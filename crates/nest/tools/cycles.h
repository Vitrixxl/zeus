// User-mode cycles of this thread: not disturbed by what else runs on the machine, nor by the frequency.
#include <linux/perf_event.h>
#include <sys/ioctl.h>
#include <sys/syscall.h>
#include <unistd.h>
static int cycles_fd = -1;
static double cycles(void) {
  if (cycles_fd == -1) {
    struct perf_event_attr a;
    memset(&a, 0, sizeof a);
    a.size = sizeof a; a.type = PERF_TYPE_HARDWARE; a.config = PERF_COUNT_HW_CPU_CYCLES; a.exclude_kernel = 1; a.exclude_hv = 1;
    cycles_fd = (int)syscall(SYS_perf_event_open, &a, 0, -1, -1, 0);
  }
  unsigned long long n = 0;
  if (cycles_fd >= 0 && read(cycles_fd, &n, 8) == 8) return (double)n;
  struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e9 + t.tv_nsec;
}
