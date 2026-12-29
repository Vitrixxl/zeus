// Cycles of the kernel alone, in place of PolyBench's timer.
#include <stdio.h>
#include <string.h>
#include <time.h>
#include "cycles.h"
static double start, stop;
void polybench_timer_start(void) { start = cycles(); }
void polybench_timer_stop(void) { stop = cycles(); }
void polybench_timer_print(void) { printf("%.0f\n", stop - start); }
