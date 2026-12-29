#!/bin/bash
# reduce.sh fichier.ll motif : reduit avec llvm-reduce tant que zllc dit le motif
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd /tmp; cat > /tmp/int$$.sh <<X
#!/bin/bash
timeout 10 $ZLLC $3 \$1 -o /dev/null 2>&1 | grep -q "$2"
X
chmod +x /tmp/int$$.sh; llvm-reduce --test=/tmp/int$$.sh $1 -o ${1%.ll}.red.ll >/dev/null 2>&1; cat ${1%.ll}.red.ll; rm /tmp/int$$.sh
