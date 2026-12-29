#include <stdarg.h>
#include <string.h>
#include <xmmintrin.h>
// Stores its variable arguments every 32 bytes, as their letters say.
void va_take(char *o, const char *f, ...) {
    va_list l;
    va_start(l, f);
    for (; *f; f++, o += 32) {
        switch (*f) {
        case 'i': { int x = va_arg(l, int); memcpy(o, &x, 4); break; }
        case 'l': { long x = va_arg(l, long); memcpy(o, &x, 8); break; }
        case 'q': { __int128 x = va_arg(l, __int128); memcpy(o, &x, 16); break; }
        case 'd': { double x = va_arg(l, double); if (x != x) x = 0; memcpy(o, &x, 8); break; }
        case 'v': { __m128 x = va_arg(l, __m128); memcpy(o, &x, 16); break; }
        case 'x': { long double x = va_arg(l, long double); if (x != x) x = 0; memcpy(o, &x, 10); break; }
        }
    }
    va_end(l);
}
