sw_vers -productVersion
clang -w -fno-objc-arc -framework Foundation p.m -o p >/dev/null 2>&1 || { echo "compile failed"; exit 1; }
for kind in s2w w2s; do
    for step in control-live nothing lookup enumerate count dictionary insert1 insert100 remove removeAll release; do
        ./p "$kind" "$step" 2>/dev/null || echo "CASE $kind:$step = exit=$?"
    done
done
