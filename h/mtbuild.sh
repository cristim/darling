# mtbuild.sh asan|tsan
cd $(dirname $0); ulimit -c 0
[ $1 = tsan ] && S=-fsanitize=thread || S="-fsanitize=address,undefined -fno-sanitize-recover=all"
timeout 400 systemd-run --user --scope -q -p MemoryMax=2G -p MemorySwapMax=0 -- g++ -std=c++20 -w -fpermissive -O1 -g $S mt.cpp -o bin_mt_$1 -lpthread
