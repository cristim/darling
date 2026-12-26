# run.sh NAME FIRST CHUNKS SIZE: CHUNKS chunks of SIZE seeds, 4 at a time
cd $(dirname $0); ulimit -c 0; mkdir -p out
seq 0 $(($3-1)) | systemd-run --user --scope --quiet --expand-environment=no -p MemoryMax=2G -p MemorySwapMax=0 -- timeout 75 xargs -P4 -I{} sh -c "timeout 70 ./bin_$1 \$(($2+{}*$4)) \$(($2+({}+1)*$4)) > out/$1.{} 2>/dev/null"
echo "$1 chunks $(grep -l '^programs' out/$1.* | wc -l)/$3 bad $(cat out/$1.* | awk '/^programs/{s+=$4}END{print s+0}') $(cat out/$1.* | grep -h ^BAD | head -5 | tr '\n' ';')"
