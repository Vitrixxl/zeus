#!/bin/bash
# mix.sh a.o b.o : histogramme des formes d'instructions, tri par ecart
f(){ objdump -d --no-show-raw-insn -M intel $1 | grep -P "^ +[0-9a-f]+:\t" | cut -f2- | sed -E 's/<.*>//; s/#.*//; s/[a-z]+ PTR //; s/\[[^]]*(rsp|rbp)[^]]*\]/STK/g; s/\[rip[^]]*\]/RIP/; s/\[[^]]*\]/MEM/g; s/\b0x[0-9a-f]+\b/N/g; s/\b[0-9]+\b/N/g; s/\b(r[0-9]+[dwb]?|[re]?[abcd]x|[re]?[sd]i|[re]?bp|rsp|[abcds][lh]|[sd]il|bpl)\b/R/g; s/xmm[0-9]+/X/g; s/ymm[0-9]+/Y/g; s/ +/ /g; s/ $//' | sort | uniq -c | awk '{c=$1;$1="";print c"\t"$0}'; }
f $1 > /tmp/m1.$$; f $2 > /tmp/m2.$$
awk -F'\t' 'NR==FNR{a[$2]=$1;next}{b[$2]=$1}END{for(k in a)if(!(k in b))b[k]=0;for(k in b)printf "%d\t%d\t%d\t%s\n",a[k]-b[k],a[k],b[k],k}' /tmp/m1.$$ /tmp/m2.$$ | sort -rn > /tmp/m.$$; awk -F'\t' '{x+=$2;y+=$3}END{print "total",x,y}' /tmp/m.$$; head -${3:-28} /tmp/m.$$; echo ...; tail -${3:-28} /tmp/m.$$; rm /tmp/m*.$$
