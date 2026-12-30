static int mine __attribute__((used)) = 22;
int mine_b(void) { int r; __asm__("movl mine(%%rip), %0" : "=r"(r)); return r; }
