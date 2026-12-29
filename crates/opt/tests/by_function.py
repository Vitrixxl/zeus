"""Instructions by function, two builds of count.py side by side. usage: by_function.py PROGRAM F2 Z2 [LINES]"""
import subprocess,sys,os,shlex
root=os.path.abspath(os.path.join(os.path.dirname(__file__),"../../.."))
env=dict(os.environ,PATH=root+"/outils/llvm/usr/bin:/usr/bin",LD_LIBRARY_PATH=root+"/outils/llvm/usr/lib")

sys.path.insert(0,root+"/crates/opt/tests")
src=open(root+"/crates/opt/tests/count.py").read().split("args, exe, only")[0]
g={"__file__":root+"/crates/opt/tests/count.py"}
exec(src,g)
progs=g["parse"]()
n=sys.argv[1]; modes=sys.argv[2:4] or ["F2","Z2"]
p=progs[n]; d=root+"/corpus/"+p.get("dir","")
a=[w.replace("{corpus}",root+"/corpus").replace("{dir}",d) for w in shlex.split(p.get("run",""))]
w=f"{root}/target/opt/count/{n}"
r=[]
ps=[]
for i,m in enumerate(modes):
    ps.append(subprocess.Popen(["perf","record","-F","5000","-o",f"{w}/{m}.pd","-e","cpu_core/instructions/u","taskset","-c",str(4+i),f"{w}/{m}.exe"]+a,cwd=w,env=env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)); ps[-1].wait()

for m in modes:
    o=subprocess.run(["perf","report","-i",f"{w}/{m}.pd","--no-children","-n","-t",";","--percent-limit","0","-F","period,sym"],env=env,capture_output=True,text=True).stdout
    t={}
    for l in o.splitlines():
        if ";" in l and not l.startswith("#"):
            x=l.split(";"); 
            try: t[x[1].split("]")[-1].strip()]=t.get(x[1].split("]")[-1].strip(),0)+int(x[0])
            except: pass
    r.append(t)
keys=sorted(set(r[0])|set(r[1]),key=lambda k:-abs(r[1].get(k,0)-r[0].get(k,0)))
for k in keys[:int(sys.argv[4]) if len(sys.argv)>4 else 12]:
    print(f"{r[0].get(k,0)/1e6:9.1f} {r[1].get(k,0)/1e6:9.1f} {(r[1].get(k,0)-r[0].get(k,0))/1e6:+8.1f}  {k}")
