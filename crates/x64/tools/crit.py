# crit.py TRACE ASM EXE [n] : replays a trace of step.c with a model of the fast core (latencies, stores read back, window of 512, 6 a cycle) and prints the critical path,
# by instruction. PATHOF=address: the path itself, from one pass there to the next. See crit.sh.
import sys,re,struct,collections
T,A,EXE=sys.argv[1:4]; top=int(sys.argv[4]) if len(sys.argv)>4 else 40
base=None
for l in open(T+'.map'):
    p=l.split()
    if len(p)>5 and p[5]==EXE: base=int(p[0].split('-')[0],16); break
G=['rax','rcx','rdx','rbx','rsp','rbp','rsi','rdi']+['r%d'%k for k in range(8,16)]; num={}
for k,n in enumerate(G):
    num[n]=k
    if k<4: num['e'+n[1:]]=k; num[n[1:]]=k; num[n[1]+'l']=k; num[n[1]+'h']=k
    elif k<8: num['e'+n[1:]]=k; num[n[1:]]=k; num[n[1:]+'l']=k
    else:
        for s in 'dwb': num[n+s]=k
for k in range(16): num['xmm%d'%k]=20+k; num['ymm%d'%k]=20+k
FL=40; SZ={'BYTE':1,'WORD':2,'DWORD':4,'QWORD':8,'XMMWORD':16,'YMMWORD':32}
text={};fn={};F=''
for l in open(A):
    m=re.match(r'([0-9a-f]+) <(.*)>:',l)
    if m: F=m.group(2); continue
    m=re.match(r' *([0-9a-f]+):\t(\S+)\s*(.*)',l)
    if m:
        o,x=m.group(2),re.sub(r' *[#<].*','',m.group(3)).strip()
        if o in('lock','rep','repz','data16','bnd','notrack'): o,_,x=x.partition(' '); x=x.strip()
        a=int(m.group(1),16); text[a]=(o,x); fn[a]=F
class I: pass
def dec(a):
    i=I(); o,x=text[a]; i.R=[];i.W=[];i.mem=None;i.ld=i.st=False;i.lat=1;i.free=False;i.t=o+' '+x
    ops=[y.strip() for y in re.split(r',(?![^\[]*\])',x)] if x else []
    def reg(s): return num.get(s)
    def addr(s):
        m=re.match(r'(?:(\w+) PTR )?(?:(\w\w):)?\[(.*)\]$',s) or re.match(r'(?:(\w+) PTR )?(fs|gs):()(0x\w+)$',s)
        if not m: return None
        e=m.group(3); b=x_=None; sc=1; d=0
        for sg,t in re.findall(r'([+-]?)([^+-]+)',e):
            if '*' in t: r,s2=t.split('*'); x_=num[r]; sc=int(s2)
            elif t in num:
                if b is None: b=num[t]
                else: x_=num[t]
            elif t in('rip','riz','eiz'): b=None if t!='rip' else -1
            else: d+=int(t,16)*(-1 if sg=='-' else 1)
        return (b,x_,sc,d,SZ.get(m.group(1),8),m.group(2)=='fs')
    M=[addr(s) if '[' in s else None for s in ops]; r=[reg(s) if '[' not in s else None for s in ops]
    for m in M:
        if m: i.mem=m
    def rd(k):
        if k<len(ops):
            if M[k] is not None: i.ld=True
            elif r[k] is not None: i.R.append(r[k])
    def wr(k):
        if M[k] is not None: i.st=True
        elif r[k] is not None: i.W.append(r[k])
    narrow=ops and (ops[0].endswith('l') or ops[0].endswith('b') or re.fullmatch(r'[a-ds][ixp]|r\d+w|[abcd]x',ops[0] or '')) and '[' not in ops[0]
    if o in('nop','endbr64','int3','cs','ud2','hlt','vzeroupper','xchg') and o!='xchg' : pass
    elif o=='push': rd(0); i.st=True; i.mem=('push',); i.R.append(4) if False else None
    elif o=='pop': i.ld=True; i.mem=('pop',); wr(0); i.lat=0
    elif o=='ret' : i.ld=True; i.mem=('pop',)
    elif o=='call': rd(0); i.call=1; i.st=True; i.mem=i.mem
    elif o=='leave': i.R+= [5]; i.W+=[5]
    elif o=='lea':
        m=i.mem; i.R+=[q for q in m[:2] if q not in(None,-1)]; wr(0); i.lat=2 if m[1] is not None and m[2]>1 else 1; i.mem=None
        if narrow: pass
    elif o in('mov','movabs','movaps','movups','movapd','movupd','movdqa','movdqu','movq','movd','movsd','movss','movzx','movsx','movsxd','lddqu','movhps','movlps'):
        rd(1); wr(0)
        if o=='mov' and r[0] is not None and r[1] is not None and not narrow and ops[0][0] in'er': i.free=True; i.lat=0
        if o in('movaps','movups','movapd','movdqa','movdqu') and r[0] is not None and r[1] is not None: i.lat=0
        if o=='mov' and len(ops)>1 and M[1] is None and r[1] is None: i.lat=0
        if o in('movq','movd') and r[0] is not None and r[1] is not None: i.lat=3
        if narrow and r[0] is not None: i.R.append(r[0])
        if o in('movhps','movlps'): i.R.append(r[0]) if r[0] is not None else None
    elif o in('xor','xorps','xorpd','pxor','sub','pcmpeqd') and len(ops)==2 and ops[0]==ops[1]: wr(0); i.lat=0; i.W+= [FL] if o in('xor','sub') else []
    elif o in('add','sub','and','or','xor','adc','sbb','shl','shr','sar','rol','ror','inc','dec','neg','not','btr','bts','btc','bsf','bsr','tzcnt','popcnt','bswap','lzcnt'):
        rd(0); rd(1); wr(0)
        if o in('adc','sbb'): i.R.append(FL)
        if o!='not': i.W.append(FL)
        if o in('add','sub','inc','dec') and r[0] is not None and '[' not in x and ops[0][0]=='r' and ops[0] in G and (len(ops)==1 or re.match(r'0x|\d',ops[1])): i.lat=0
        if o in('bsf','bsr','tzcnt','popcnt','lzcnt'): i.lat=3
        if o in('shl','shr','sar') and len(ops)>1 and ops[1]=='cl': i.lat=1
    elif o=='imul':
        (rd(0) if len(ops)==2 else None); rd(1);
        if len(ops)==1: rd(0); i.R.append(0); i.W+=[0,2]
        else: wr(0)
        i.lat=3; i.W.append(FL)
    elif o in('mul','div','idiv'): rd(0); i.R+=[0,2]; i.W+=[0,2,FL]; i.lat=4 if o=='mul' else 12
    elif o in('cmp','test','bt','ucomisd','comisd','ucomiss','ptest'): rd(0); rd(1); i.W.append(FL)
    elif o.startswith('set'): i.R.append(FL); wr(0); i.R+= [r[0]] if r[0] is not None else []
    elif o.startswith('cmov'): i.R.append(FL); rd(0); rd(1); wr(0)
    elif o[0]=='j': (i.R.append(FL) if o!='jmp' else None); rd(0)
    elif o in('cdqe','cwde'): i.R.append(0); i.W.append(0)
    elif o in('cdq','cqo'): i.R.append(0); i.W.append(2)
    else:
        for k in range(len(ops)): rd(k)
        if ops: wr(0)
        i.lat=4 if o[-2:] in('sd','ss','pd','ps') and o[:3] in('add','sub','mul','cvt') else 14 if o[:3] in('div','sqr') else 1
    if i.mem and i.mem[0] not in('push','pop'): i.AR=[q for q in i.mem[:2] if q not in(None,-1)]
    else: i.AR=[]
    return i
raw=open(T,'rb').read(); n=len(raw)//144; D={}
ready=[(0,-1)]*41; done=[0]*n; ret=[0]*n; disp=[0]*n; pred=[(-1,'')]*n; com=[0]*n; mem={}; st={}; ids=[0]*n; miss=0; lastcom=0
for k in range(n):
    s=struct.unpack_from('<18Q',raw,144*k); a=s[0]-base; ids[k]=a
    d=0;p=(-1,'')
    if k>=6 and disp[k-6]+1>d: d=disp[k-6]+1; p=(k-6,'width')
    if k and disp[k-1]>d: d=disp[k-1]; p=(k-1,'order')
    if k>=512 and ret[k-512]>d: d=ret[k-512]; p=(k-512,'window')
    disp[k]=d
    if a not in text: miss+=1; done[k]=d; ret[k]=max(ret[k-1],d) if k else d; pred[k]=p; continue
    i=D.get(a) or D.setdefault(a,dec(a)); t=d
    for q in i.R:
        r=ready[q]
        if r[0]>t: t,p=r[0],(r[1],'')
    if i.mem or i.ld or i.st:
        ta=d;pa=p if t==d else (p if False else (-1,''))
        if i.mem and i.mem[0]=='push': ad=s[5]-8; sz=8
        elif i.mem and i.mem[0]=='pop': ad=s[5]; sz=8
        elif i.t.startswith('call'): ad=s[5]-8; sz=8
        else:
            b,x,sc,dd,sz,fs=i.mem; ad=dd+(s[1+b] if b not in(None,-1) else 0)+(s[1+x]*sc if x is not None else 0)+(s[17] if fs else 0)
            if b==-1: ad+=a+4+base
            ad&=(1<<64)-1
        tb=d;pb=(-1,'')
        for q in i.AR:
            r=ready[q]
            if r[0]>tb: tb,pb=r[0],(r[1],'address')
        if i.ld:
            src={mem.get(ad+z) for z in range(sz)}; L=tb+(5 if i.mem[0]!='pop' else 1); lp=pb
            if len(src)==1:
                q=src.pop()
                if q is not None and com[q]>tb and done[q]+(4 if i.mem[0]!='pop' else 0)>L: L=done[q]+(4 if i.mem[0]!='pop' else 0); lp=(q,'forwarded')
            else:
                q=max((z for z in src if z is not None))
                if com[q]>tb and com[q]+8>L: L=com[q]+8; lp=(q,'BLOCKED')
            if L>t: t,p=L,(lp if lp[0]>=0 else (k-6 if k>=6 else -1,'load'))
        if i.st and not i.ld and pb[0]>=0 and tb>t: t,p=tb,pb
    done[k]=t+(i.lat if not(i.ld and i.lat<=1 and i.t.startswith('mov')) else 0); pred[k]=p
    ret[k]=max(ret[k-1] if k else 0,done[k]);
    if k>=8: ret[k]=max(ret[k],ret[k-8]+1)
    if i.st: lastcom=max(lastcom+1,ret[k]+1); com[k]=lastcom
    if i.st:
        for z in range(sz): mem[ad+z]=k
    for q in i.W: ready[q]=(done[k],k)
    if i.t.startswith(('push','pop','call','ret')): pass
print(f'{n} instructions ({miss} elsewhere), {ret[n-1]} cycles, {n/ret[n-1]:.2f} a cycle')
k=max(range(n),key=lambda q:done[q]); W=collections.Counter(); K=collections.Counter(); N=collections.Counter(); how=collections.defaultdict(collections.Counter)
while k>=0:
    q,w=pred[k]; c=done[k]-(done[q] if q>=0 and w not in('width','order','window','load') else disp[k] if q<0 else (ret[q] if w=='window' else disp[q]))
    W[ids[k]]+=c; K[w]+=c; N[ids[k]]+=1; how[ids[k]][w]+=1
    if q>=k: break
    k=q
import os
if os.environ.get('PATHOF'):
    # the path between two passes at one address
    at=int(os.environ['PATHOF'],16); P=[]; q=max(range(n),key=lambda z:done[z])
    while q>=0:
        P.append(q); z=pred[q][0]
        if z>=q: break
        q=z
    P.reverse(); w=[k for k,q in enumerate(P) if ids[q]==at]; a0,a1=w[len(w)//2],w[len(w)//2+1]; last=done[P[a0]]
    for q in P[a0:a1+1]:
        if done[q]!=last or q==P[a0]: print('%6d %4d %-9s %6d %-22s %x %s'%(done[q],done[q]-last,pred[q][1],q,fn.get(ids[q],'?')[:22],ids[q],' '.join(D[ids[q]].t.split())[:58] if ids[q] in D else '?'))
        last=done[q]
    sys.exit()
print({k or 'data':v for k,v in K.most_common()}); tot=sum(W.values())
for a,c in W.most_common(top): print('%6.2f%% %6d x%-5d %-24s %x %s  %s'%(100*c/tot,c,N[a],fn.get(a,'?')[:24],a,' '.join(D[a].t.split())[:60] if a in D else '?',dict(how[a])))
