# build.sh NAME: compile NAME.cpp (directed cases) or the fuzzer against attr_cur.inc
cd $(dirname $0); ulimit -c 0
sed "s/\"attr[a-z0-9_]*.inc\"/\"attr_cur.inc\"/" $1.cpp > $1_b.cpp
timeout 400 systemd-run --user --scope -q -p MemoryMax=2G -p MemorySwapMax=0 -- g++ -std=c++20 -w -fpermissive -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all $1_b.cpp -o bin_$1 -lpthread
