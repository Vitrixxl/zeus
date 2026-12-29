#!/usr/bin/env python3
"""bis.py PROGRAMME [none|O2] [args zllc] : trouve le fichier puis la fonction que zllc compile mal (le reste par clang -O0/llc)."""
import subprocess as sp, sys, os, shutil, re, concurrent.futures as cf
R=os.path.dirname(os.path.abspath(__file__))
while not os.path.exists(R+'/Cargo.lock'): R=os.path.dirname(R)
os.chdir(R); prog=sys.argv[1]; opt=sys.argv[2] if len(sys.argv)>2 else 'none'; extra=sys.argv[3:]
os.environ['PATH']=R+'/outils/llvm/usr/bin:'+os.environ['PATH']; os.environ['LD_LIBRARY_PATH']=R+'/outils/llvm/usr/lib'
Z=os.environ.get('ZLLC',R+'/target/x64/fast/examples/zllc')
D=f'{R}/target/x64/bis-{prog}'; shutil.rmtree(D,ignore_errors=True); os.makedirs(D)
def run(c,t=120,**k):
    try: return sp.run(c,stdout=sp.PIPE,stderr=sp.PIPE,timeout=t,**k)
    except sp.TimeoutExpired: return sp.CompletedProcess(c,124,b'',b'')
bcs=[l.split()[1] for l in run(['bench/zeus-bench','--bitcode','--only',prog]).stdout.decode().splitlines() if len(l.split())==2]
cmd=run(['bench/zeus-bench','--only',prog,'--config','O2','--build'],300).stdout.decode().splitlines()[0].split('\t')[2]
cd,exe=cmd.split(' && ',1)[0],cmd.split(' && ',1)[1]
man=open('corpus/programs.txt').read()
ld=['-lm','-lpthread']
def ll(k):
    o=f'{D}/{k}.ll'; run(['llvm-dis',bcs[k],'-o',o] if opt=='none' else ['opt','-'+opt,'-S',bcs[k],'-o',o]); return o
with cf.ThreadPoolExecutor(5) as ex: lls=list(ex.map(ll,range(len(bcs))))
def L(k): run(['clang','-w','-c','-O0' if opt=='none' else '-O1',lls[k],'-o',f'{D}/{k}.l.o']); return f'{D}/{k}.l.o'
def zc(k):
    r=run([Z,*extra,'-keep',lls[k],'-o',f'{D}/{k}.z.o']); return f'{D}/{k}.z.o'
with cf.ThreadPoolExecutor(5) as ex: lo=list(ex.map(L,range(len(bcs)))); zo=list(ex.map(zc,range(len(bcs))))
def link(objs,name):
    r=run(['clang++','-w',*objs,'-o',f'{D}/{name}',*ld]); 
    if r.returncode: return None
    c=cd+' && '+exe.replace(re.match(r'\S+',exe).group(0),f'{D}/{name}',1)
    r=run(['bash','-c',c],60); os.path.exists(f'{D}/{name}') and os.remove(f'{D}/{name}'); return (r.returncode,r.stdout)
ref=link(lo,'ref'); print('ref',ref and ref[0])
if ref is None: sys.exit('reference: edition des liens impossible')
def bad(k): return link([zo[j] if j==k else lo[j] for j in range(len(bcs))],f't{k}')!=ref
with cf.ThreadPoolExecutor(5) as ex: b=[k for k,x in enumerate(ex.map(bad,range(len(bcs)))) if x]
print('fichiers fautifs',[os.path.basename(bcs[k]) for k in b])
for k in b[:3]:
    names=[x for x in run(['llvm-nm','--defined-only','--format=just-symbols',bcs[k]]).stdout.decode().split()]
    text=open(lls[k]).read(); fn=[m.group(1).strip('"') for m in re.finditer(r'^define [^@]*@("[^"]+"|[\w.$-]+)\(',text,re.M) if 'available_externally' not in m.group(0)]
    def test(S,tag):
        a=[f'-func={f}' for f in S]
        run(['llvm-extract',*a,lls[k],'-S','-o',f'{D}/{tag}.a.ll']); run(['llvm-extract','-delete',*a,lls[k],'-S','-o',f'{D}/{tag}.b.ll'])
        run([Z,*extra,'-keep',f'{D}/{tag}.a.ll','-o',f'{D}/{tag}.a.o']); run(['clang','-w','-c','-O0',f'{D}/{tag}.b.ll','-o',f'{D}/{tag}.b.o'])
        return link([o for j,o in enumerate(lo) if j!=k]+[f'{D}/{tag}.a.o',f'{D}/{tag}.b.o'],tag)!=ref
    S=fn
    if not test(S,'all'): print(k,'le decoupage efface le defaut'); continue
    while len(S)>1:
        h=len(S)//2
        with cf.ThreadPoolExecutor(2) as ex: x,y=ex.map(lambda a:test(*a),[(S[:h],'x'),(S[h:],'y')])
        if x: S=S[:h]
        elif y: S=S[h:]
        else: print('il faut les deux moities',len(S)); break
    print(os.path.basename(bcs[k]),'->',S if len(S)<6 else len(S))
    if len(S)==1: test(S,'f'); print(f'   {D}/f.a.ll'); shutil.copy(f'{D}/f.a.ll',f'{D}/{k}.f.ll')
