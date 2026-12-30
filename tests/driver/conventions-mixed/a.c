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
u run(const unsigned char*, u);
u acc = 1; __attribute__((noinline)) void mix(u x) { acc = acc*1000003 ^ x; __asm__ volatile("" : : : "rax","rcx","rdx","rsi","rdi","r8","r9","r10","r11","xmm0","xmm1","xmm2","xmm3","xmm4","xmm5","xmm6","xmm7","xmm8","xmm9","xmm10","xmm11","xmm12","xmm13","xmm14","xmm15"); }
__attribute__((noinline)) u noise(u x) { mix(x); return x*9 + 1; }
__attribute__((noinline)) u all(u k) {
  u i0 = k*3, i1 = k ^ 77, i2 = k + 5, i3 = k*k, i4 = ~k, i5 = k*11, i6 = k*13; double d0 = k*0.5, d1 = k*0.25 + 1, d2 = k + 2.0, d3 = k*1.5, d4 = k*3.0, d5 = k + 0.75, d6 = k*0.125, d7 = k + 9.0; u s = k;
  { short y = f0((_Bool)(k*88), (_Bool)(k*92), (void*)(s >> 2)); s = s*31 + (u)y; } s += i6 + (u)(d1*8);
  { short y = f1((int)(i1 + 11), (unsigned long)(k*55), (float)(((long)(s >> 2)&1023)*0.25), (long)(k*26), (long)(484), (unsigned char)(k*23), (int)(i1 + 35), (unsigned short)(k*40), (unsigned)(s >> 5), (unsigned)(s >> 4), (int)(k*52), (unsigned)(s >> 6), (float)(((long)(k*67)&1023)*0.25), (float)(((long)(s >> 1)&1023)*0.25), (_Bool)(s >> 4), (short)(i3 + 36)); s = s*31 + (u)y; } s += i6 + (u)(d1*8);
  { char y = f2((unsigned)(s >> 4), (char)(i4 + 68), (short)(i1 + 46), (unsigned short)(s >> 2), (long)(k*72), (int)i1, d2, (long)i3, (int)k); s = s*31 + (u)y; } s += i4 + (u)(d1*8);
  { long y = f3((P){(long)(124),(long)(124)*5}, (S){(int)(i6 + 34)}, (unsigned short)(548), (unsigned short)(s >> 1), (double)(((long)(s >> 2)&1023)*0.25), (unsigned)(i2 + 54), (unsigned short)(k*25), (B){{(long)(s >> 7),(long)(s >> 7)+1,(long)(s >> 7)*2,~(long)(s >> 7)}}, (T){{(char)(i6 + 37),(char)((i6 + 37)>>8),(char)((i6 + 37)>>3)}}, (long)(s >> 1), (_Bool)(i3 + 32), (S){(int)(s >> 5)}); s = s*31 + (u)y; } s += i1 + (u)(d3*8);
  { _Bool y = (*(__typeof__(f4)*volatile[]){f4}[0])((D){((long)(k*71)&255)*0.5,(long)(k*71)}, (_Bool)(k*63), (unsigned short)(k*20), (unsigned short)(977), (int)(29), (int)i1, d2, (long)i3, (int)k); s = s*31 + (u)y; } s += i2 + (u)(d4*8);
  { P y = f5((unsigned short)(i4 + 41), (T){{(char)(k*25),(char)((k*25)>>8),(char)((k*25)>>3)}}, (short)(k*91), (D){((long)(s >> 1)&255)*0.5,(long)(s >> 1)}, (B){{(long)(s >> 2),(long)(s >> 2)+1,(long)(s >> 2)*2,~(long)(s >> 2)}}, (unsigned)(k*54), ((__int128)(long)(k*73)<<64|(u)(k*73)*77), (P){(long)(396),(long)(396)*5}, (S){(int)(i1 + 2)}, (void*)(s >> 8), (B){{(long)(s >> 1),(long)(s >> 1)+1,(long)(s >> 1)*2,~(long)(s >> 1)}}, (S){(int)(s >> 3)}); s = s*31 + ((u)y.a*3+y.b); } s += i6 + (u)(d0*8);
  { D y = f6((_Bool)(i2 + 41)); s = s*31 + ((u)(long)(y.x*4)+y.y); } s += i0 + (u)(d0*8);
  { long y = f7((short)(152), (int)(i2 + 72), (T){{(char)(i5 + 69),(char)((i5 + 69)>>8),(char)((i5 + 69)>>3)}}, (_Bool)(i0 + 91), (B){{(long)(105),(long)(105)+1,(long)(105)*2,~(long)(105)}}, (char)(851), (P){(long)(k*35),(long)(k*35)*5}, (S){(int)(s >> 8)}, (char)(k*35), (double)(((long)(689)&1023)*0.25), (double)(((long)(k*76)&1023)*0.25), (T){{(char)(435),(char)((435)>>8),(char)((435)>>3)}}, (_Bool)(s >> 6), (double)(((long)(938)&1023)*0.25), (void*)(k*43), (void*)(586), (int)i1, d2, (long)i3, (int)k); s = s*31 + (u)y; } s += i0 + (u)(d2*8);
  { void* y = f8((unsigned short)(409), (P){(long)(642),(long)(642)*5}, (unsigned short)(686), (unsigned char)(k*95), (long)(387)); s = s*31 + (u)y; } s += i2 + (u)(d1*8);
  { B y = f9(); s = s*31 + ((u)y.v[0]+y.v[1]*3+y.v[2]*5+y.v[3]*7); } s += i5 + (u)(d3*8);
  { P y = f10((_Bool)(k*63), (unsigned short)(567), (unsigned char)(574), (int)(k*13), (long)(k*39), (char)(159), (unsigned long)(k*26), (_Bool)(k*50)); s = s*31 + ((u)y.a*3+y.b); } s += i0 + (u)(d1*8);
  { double y = f11((unsigned)(s >> 8), (unsigned long)(458), (long)(623), (float)(((long)(k*34)&1023)*0.25), (long)(s >> 3), (int)i1, d2, (long)i3, (int)k); s = s*31 + (u)(long)(y*8); } s += i5 + (u)(d6*8);
  return s + i0 + i1*3 + i2*5 + i3*7 + i4*9 + i5*11 + i6*13 + (u)((d0 + d1*2 + d2*3 + d3*4 + d4*5 + d5*6 + d6*7 + d7*8)*8);
}
int main(void) { unsigned char p[600]; for (int i = 0; i < 600; i++) p[i] = (unsigned char)(i*7 ^ i>>2); u s = 0; for (u k = 1; k < 30; k++) { s = s*131 + all(k); s = s*131 + run(p, k*17); if (k < 4) printf("%lx %lx\n", s, acc); } printf("%lx %lx\n", s, acc); return 0; }
