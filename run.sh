clang -w -fobjc-arc m.m -framework AppKit -o b && ./b
echo "RC $?"
exit 0
