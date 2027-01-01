sw_vers -productVersion
clang -w -fno-objc-arc -framework Foundation p.m -o p >/dev/null 2>&1 || { echo "compile failed"; exit 1; }
for kind in s2w w2s hash; do
    for live in 1 0; do
        for query in counts enumerate representation compare twoDead copy lookup; do
            ./p "$kind" "$live" "$query" 2>/dev/null || echo " exit=$?"
        done
    done
done
