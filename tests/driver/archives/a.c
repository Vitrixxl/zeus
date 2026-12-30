#include <stdio.h>
int from_b(int); int shared_var = 3; int from_a(int x) { return from_b(x) + shared_var; }
