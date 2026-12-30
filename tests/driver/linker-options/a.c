int wrapped(int x) { return x + 1; } int plain(void) { return 5; } extern int later; int get(void) { return later; } int later = 4; int unused_one(void) { return 77; }
