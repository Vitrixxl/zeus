/* Random signatures under preserve_none, preserve_most, ms_abi (with a va_list), regcall and C, structures and __int128 included, and a chain of musttail calls: a.c calls, b.c is called.
   One of the two is always compiled by clang: both must agree on every register. (Made by a script.) */
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
typedef unsigned long u; typedef struct { long a, b; } P; typedef struct { double x; long y; } D; typedef struct { int a; } S; typedef struct { long v[4]; } B; typedef struct { char c[3]; } T;
extern u acc; void mix(u); u noise(u);
__attribute__((preserve_none)) __attribute__((noinline)) short f0(_Bool p0, _Bool p1, void* p2);
__attribute__((regcall)) __attribute__((noinline)) short f1(int p0, unsigned long p1, float p2, long p3, long p4, unsigned char p5, int p6, unsigned short p7, unsigned p8, unsigned p9, int p10, unsigned p11, float p12, float p13, _Bool p14, short p15);
__attribute__((ms_abi)) __attribute__((noinline)) char f2(unsigned p0, char p1, short p2, unsigned short p3, long p4, ...);
 __attribute__((noinline)) long f3(P p0, S p1, unsigned short p2, unsigned short p3, double p4, unsigned p5, unsigned short p6, B p7, T p8, long p9, _Bool p10, S p11);
__attribute__((ms_abi)) __attribute__((noinline)) _Bool f4(D p0, _Bool p1, unsigned short p2, unsigned short p3, int p4, ...);
__attribute__((preserve_none)) __attribute__((noinline)) P f5(unsigned short p0, T p1, short p2, D p3, B p4, unsigned p5, __int128 p6, P p7, S p8, void* p9, B p10, S p11);
__attribute__((ms_abi)) __attribute__((noinline)) D f6(_Bool p0);
__attribute__((ms_abi)) __attribute__((noinline)) long f7(short p0, int p1, T p2, _Bool p3, B p4, char p5, P p6, S p7, char p8, double p9, double p10, T p11, _Bool p12, double p13, void* p14, void* p15, ...);
 __attribute__((noinline)) void* f8(unsigned short p0, P p1, unsigned short p2, unsigned char p3, long p4);
__attribute__((preserve_none)) __attribute__((noinline)) B f9(void);
__attribute__((preserve_most)) __attribute__((noinline)) P f10(_Bool p0, unsigned short p1, unsigned char p2, int p3, long p4, char p5, unsigned long p6, _Bool p7);
__attribute__((ms_abi)) __attribute__((noinline)) double f11(unsigned p0, unsigned long p1, long p2, float p3, long p4, ...);
__attribute__((preserve_none)) __attribute__((noinline)) short f0(_Bool p0, _Bool p1, void* p2) {
  u s = 17;
  s = s*31 + (u)p0;
  s = s*31 + (u)p1;
  s = s*31 + (u)p2;
  double q = (double)(s & 4095), w = q * 0.5 + 1; u z = s ^ 0x55;
  char buf[40]; memset(buf, (int)s, 40); mix((u)buf[s % 40]); s += buf[(s >> 3) % 40] + z; char big[5000]; big[s % 5000] = (char)s; mix((u)big[s % 5000]); s += (u)(w*2);
  s = s*5 + (u)p0; s = s*5 + (u)p1; s = s*5 + (u)p2;
  mix(s);
  return (short)(s);
}
__attribute__((regcall)) __attribute__((noinline)) short f1(int p0, unsigned long p1, float p2, long p3, long p4, unsigned char p5, int p6, unsigned short p7, unsigned p8, unsigned p9, int p10, unsigned p11, float p12, float p13, _Bool p14, short p15) {
  u s = 17;
  s = s*31 + (u)p0;
  s = s*31 + (u)p1;
  s = s*31 + (u)(long)(p2*8);
  s = s*31 + (u)p3;
  s = s*31 + (u)p4;
  s = s*31 + (u)p5;
  s = s*31 + (u)p6;
  s = s*31 + (u)p7;
  s = s*31 + (u)p8;
  s = s*31 + (u)p9;
  s = s*31 + (u)p10;
  s = s*31 + (u)p11;
  s = s*31 + (u)(long)(p12*8);
  s = s*31 + (u)(long)(p13*8);
  s = s*31 + (u)p14;
  s = s*31 + (u)p15;
  double q = (double)(s & 4095), w = q * 0.5 + 1; u z = s ^ 0x55;
  if (s & 1) { short y = f0((_Bool)(s*3+z), (_Bool)(s*4+z), (void*)(s*5+z)); s += (u)y; s += z + (u)(q*2) + (u)w; }
  s = s*5 + (u)p1; s = s*5 + (u)p3; s = s*5 + (u)p5; s = s*5 + (u)p7; s = s*5 + (u)p8; s = s*5 + (u)p10; s = s*5 + (u)p11; s = s*5 + (u)(long)(p12*8); s = s*5 + (u)p14; s = s*5 + (u)p15;
  mix(s);
  return (short)(s);
}
__attribute__((ms_abi)) __attribute__((noinline)) char f2(unsigned p0, char p1, short p2, unsigned short p3, long p4, ...) {
  u s = 17;
  s = s*31 + (u)p0;
  s = s*31 + (u)p1;
  s = s*31 + (u)p2;
  s = s*31 + (u)p3;
  s = s*31 + (u)p4;
  __builtin_ms_va_list l; __builtin_ms_va_start(l, p4); s += (u)__builtin_va_arg(l, int); s = s*3 + (u)(long)(__builtin_va_arg(l, double)*2); s = s*3 + __builtin_va_arg(l, long); s = s*3 + (u)__builtin_va_arg(l, int); __builtin_ms_va_end(l);
  double q = (double)(s & 4095), w = q * 0.5 + 1; u z = s ^ 0x55;
  for (int i = 0; i < 3; i++) { mix(s + i); s = s*7 + z; q += w; } s += (u)(q*4);
  s = s*5 + (u)p0; s = s*5 + (u)p1; s = s*5 + (u)p2; s = s*5 + (u)p4;
  mix(s);
  return (char)(s);
}
 __attribute__((noinline)) long f3(P p0, S p1, unsigned short p2, unsigned short p3, double p4, unsigned p5, unsigned short p6, B p7, T p8, long p9, _Bool p10, S p11) {
  u s = 17;
  s = s*31 + ((u)p0.a*3+p0.b);
  s = s*31 + (u)p1.a;
  s = s*31 + (u)p2;
  s = s*31 + (u)p3;
  s = s*31 + (u)(long)(p4*8);
  s = s*31 + (u)p5;
  s = s*31 + (u)p6;
  s = s*31 + ((u)p7.v[0]+p7.v[1]*3+p7.v[2]*5+p7.v[3]*7);
  s = s*31 + (u)(p8.c[0]*7+p8.c[1]*5+p8.c[2]);
  s = s*31 + (u)p9;
  s = s*31 + (u)p10;
  s = s*31 + (u)p11.a;
  s = s*5 + ((u)p0.a*3+p0.b); s = s*5 + (u)p3; s = s*5 + ((u)p7.v[0]+p7.v[1]*3+p7.v[2]*5+p7.v[3]*7); s = s*5 + (u)(p8.c[0]*7+p8.c[1]*5+p8.c[2]); s = s*5 + (u)p9; s = s*5 + (u)p10;
  mix(s);
  return (long)(s);
}
__attribute__((ms_abi)) __attribute__((noinline)) _Bool f4(D p0, _Bool p1, unsigned short p2, unsigned short p3, int p4, ...) {
  u s = 17;
  s = s*31 + ((u)(long)(p0.x*4)+p0.y);
  s = s*31 + (u)p1;
  s = s*31 + (u)p2;
  s = s*31 + (u)p3;
  s = s*31 + (u)p4;
  __builtin_ms_va_list l; __builtin_ms_va_start(l, p4); s += (u)__builtin_va_arg(l, int); s = s*3 + (u)(long)(__builtin_va_arg(l, double)*2); s = s*3 + __builtin_va_arg(l, long); s = s*3 + (u)__builtin_va_arg(l, int); __builtin_ms_va_end(l);
  double q = (double)(s & 4095), w = q * 0.5 + 1; u z = s ^ 0x55;
  for (int i = 0; i < 3; i++) { mix(s + i); s = s*7 + z; q += w; } s += (u)(q*4);
  s = s*5 + (u)p3;
  mix(s);
  return (_Bool)(s);
}
__attribute__((preserve_none)) __attribute__((noinline)) P f5(unsigned short p0, T p1, short p2, D p3, B p4, unsigned p5, __int128 p6, P p7, S p8, void* p9, B p10, S p11) {
  u s = 17;
  s = s*31 + (u)p0;
  s = s*31 + (u)(p1.c[0]*7+p1.c[1]*5+p1.c[2]);
  s = s*31 + (u)p2;
  s = s*31 + ((u)(long)(p3.x*4)+p3.y);
  s = s*31 + ((u)p4.v[0]+p4.v[1]*3+p4.v[2]*5+p4.v[3]*7);
  s = s*31 + (u)p5;
  s = s*31 + ((u)p6+(u)(p6>>64)*3);
  s = s*31 + ((u)p7.a*3+p7.b);
  s = s*31 + (u)p8.a;
  s = s*31 + (u)p9;
  s = s*31 + ((u)p10.v[0]+p10.v[1]*3+p10.v[2]*5+p10.v[3]*7);
  s = s*31 + (u)p11.a;
  double q = (double)(s & 4095), w = q * 0.5 + 1; u z = s ^ 0x55;
  if (s & 1) { short y = f0((_Bool)(s*3+z), (_Bool)(s*4+z), (void*)(s*5+z)); s += (u)y; s += z + (u)(q*2) + (u)w; }
  mix(s);
  return (P){(long)(s),(long)(s)*5};
}
__attribute__((ms_abi)) __attribute__((noinline)) D f6(_Bool p0) {
  u s = 17;
  s = s*31 + (u)p0;
  double q = (double)(s & 4095), w = q * 0.5 + 1; u z = s ^ 0x55;
  s += noise(s); s += z + (u)(q*2) + (u)(w*4);
  
  mix(s);
  return (D){((long)(s)&255)*0.5,(long)(s)};
}
__attribute__((ms_abi)) __attribute__((noinline)) long f7(short p0, int p1, T p2, _Bool p3, B p4, char p5, P p6, S p7, char p8, double p9, double p10, T p11, _Bool p12, double p13, void* p14, void* p15, ...) {
  u s = 17;
  s = s*31 + (u)p0;
  s = s*31 + (u)p1;
  s = s*31 + (u)(p2.c[0]*7+p2.c[1]*5+p2.c[2]);
  s = s*31 + (u)p3;
  s = s*31 + ((u)p4.v[0]+p4.v[1]*3+p4.v[2]*5+p4.v[3]*7);
  s = s*31 + (u)p5;
  s = s*31 + ((u)p6.a*3+p6.b);
  s = s*31 + (u)p7.a;
  s = s*31 + (u)p8;
  s = s*31 + (u)(long)(p9*8);
  s = s*31 + (u)(long)(p10*8);
  s = s*31 + (u)(p11.c[0]*7+p11.c[1]*5+p11.c[2]);
  s = s*31 + (u)p12;
  s = s*31 + (u)(long)(p13*8);
  s = s*31 + (u)p14;
  s = s*31 + (u)p15;
  __builtin_ms_va_list l; __builtin_ms_va_start(l, p15); s += (u)__builtin_va_arg(l, int); s = s*3 + (u)(long)(__builtin_va_arg(l, double)*2); s = s*3 + __builtin_va_arg(l, long); s = s*3 + (u)__builtin_va_arg(l, int); __builtin_ms_va_end(l);
  double q = (double)(s & 4095), w = q * 0.5 + 1; u z = s ^ 0x55;
  for (int i = 0; i < 3; i++) { mix(s + i); s = s*7 + z; q += w; } s += (u)(q*4);
  s = s*5 + (u)(p2.c[0]*7+p2.c[1]*5+p2.c[2]); s = s*5 + ((u)p4.v[0]+p4.v[1]*3+p4.v[2]*5+p4.v[3]*7); s = s*5 + (u)p7.a; s = s*5 + (u)p8; s = s*5 + (u)(long)(p9*8); s = s*5 + (u)(long)(p10*8);
  mix(s);
  return (long)(s);
}
 __attribute__((noinline)) void* f8(unsigned short p0, P p1, unsigned short p2, unsigned char p3, long p4) {
  u s = 17;
  s = s*31 + (u)p0;
  s = s*31 + ((u)p1.a*3+p1.b);
  s = s*31 + (u)p2;
  s = s*31 + (u)p3;
  s = s*31 + (u)p4;
  mix(s);
  return (void*)(s);
}
__attribute__((preserve_none)) __attribute__((noinline)) B f9(void) {
  u s = 17;
  mix(s);
  return (B){{(long)(s),(long)(s)+1,(long)(s)*2,~(long)(s)}};
}
__attribute__((preserve_most)) __attribute__((noinline)) P f10(_Bool p0, unsigned short p1, unsigned char p2, int p3, long p4, char p5, unsigned long p6, _Bool p7) {
  u s = 17;
  s = s*31 + (u)p0;
  s = s*31 + (u)p1;
  s = s*31 + (u)p2;
  s = s*31 + (u)p3;
  s = s*31 + (u)p4;
  s = s*31 + (u)p5;
  s = s*31 + (u)p6;
  s = s*31 + (u)p7;
  s = s*5 + (u)p0; s = s*5 + (u)p1; s = s*5 + (u)p3; s = s*5 + (u)p4;
  mix(s);
  return (P){(long)(s),(long)(s)*5};
}
__attribute__((ms_abi)) __attribute__((noinline)) double f11(unsigned p0, unsigned long p1, long p2, float p3, long p4, ...) {
  u s = 17;
  s = s*31 + (u)p0;
  s = s*31 + (u)p1;
  s = s*31 + (u)p2;
  s = s*31 + (u)(long)(p3*8);
  s = s*31 + (u)p4;
  __builtin_ms_va_list l; __builtin_ms_va_start(l, p4); s += (u)__builtin_va_arg(l, int); s = s*3 + (u)(long)(__builtin_va_arg(l, double)*2); s = s*3 + __builtin_va_arg(l, long); s = s*3 + (u)__builtin_va_arg(l, int); __builtin_ms_va_end(l);
  double q = (double)(s & 4095), w = q * 0.5 + 1; u z = s ^ 0x55;
  s += noise(s); s += z + (u)(q*2) + (u)(w*4);
  s = s*5 + (u)p1; s = s*5 + (u)(long)(p3*8); s = s*5 + (u)p4;
  mix(s);
  return (double)(((long)(s)&1023)*0.25);
}
typedef struct { long pc, sp, a, b, c, d, n; double f; } VM; struct op; typedef __attribute__((preserve_none)) u (*fn)(const unsigned char*, u, u, u, u, u, u, u, const void*, double);
extern const fn tab[4];
#define OP(N, E) __attribute__((preserve_none, noinline)) u op##N(const unsigned char*pc, u a, u b, u c, u d, u e, u f, u n, const void*t, double x) { E; if (!--n) return a + b*3 + c*5 + d*7 + e*11 + f*13 + (u)(x*4); __attribute__((musttail)) return ((const fn*)t)[*pc & 3](pc + 1, a, b, c, d, e, f, n, t, x); }
OP(0, a += b ^ c) OP(1, if (a & 64) mix(a); b = b*3 + d; x += 0.5) OP(2, c += e; e = f; f = a) OP(3, d = noise(d) + a; x *= 0.5)
const fn tab[4] = {op0, op1, op2, op3};
u run(const unsigned char*p, u n) { return op0(p, 1, 2, 3, 4, 5, 6, n, tab, 1.5); }
