extern int shared_var; int common_v; int from_b(int x) { shared_var++; common_v++; return x * 2; }
