#define _GNU_SOURCE
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <ucontext.h>
#include <dlfcn.h>
#include <unistd.h>
static char st[65536];
static void h(int s,siginfo_t*i,void*c){ucontext_t*u=c;greg_t*g=u->uc_mcontext.gregs;unsigned long ip=g[REG_RIP];
 FILE*f=fopen("/proc/self/maps","r");unsigned long base=0;char l[512];while(fgets(l,512,f)){unsigned long a,b;if(sscanf(l,"%lx-%lx",&a,&b)==2){if(!base)base=a;if(ip>=a&&ip<b)break;}}
 fprintf(stderr,"SIG %d addr %p ip %#lx (file %#lx)\n",s,i->si_addr,ip,ip-base);
 const char*n[]={"r8","r9","r10","r11","r12","r13","r14","r15","rdi","rsi","rbp","rbx","rdx","rax","rcx","rsp"};
 for(int k=0;k<16;k++)fprintf(stderr,"%s=%#llx%s",n[k],(unsigned long long)g[k],k%4==3?"\n":" ");
 {unsigned long*p=(unsigned long*)g[REG_RSP];for(int k=0;k<8;k++)fprintf(stderr,"[rsp+%d]=%#lx (file %#lx)\n",8*k,p[k],p[k]-base);} _exit(139);}
__attribute__((constructor)) static void i(void){stack_t s={st,0,sizeof st};sigaltstack(&s,0);struct sigaction a={0};a.sa_sigaction=h;a.sa_flags=SA_SIGINFO|SA_ONSTACK;sigaction(SIGSEGV,&a,0);sigaction(SIGILL,&a,0);sigaction(SIGBUS,&a,0);sigaction(SIGFPE,&a,0);sigaction(SIGTRAP,&a,0);}
