sw_vers -productVersion
bash textutil.sh
clang -w -framework AppKit pb.m -o pb 2>/dev/null && ./pb; echo "pb exit $?"
printf 'x\n' > a.txt
for a in "-help" "-help -convert txt -stdout a.txt" "-convert txt -help -stdout a.txt" "-convert txt -stdout a.txt -help" "-convert txt -stdout missing.txt a.txt"; do echo "\$ $a"; textutil $a > o 2> e; echo "exit $?, $(wc -l < o) lines out, $(wc -l < e) lines err"; head -1 o | cut -c1-60; head -1 e | cut -c1-80; done
textutil -convert rtfd -output r.rtfd a.txt; ls r.rtfd; ln -s r.rtfd l.rtfd; textutil -convert txt -stdout r.rtfd; textutil -convert txt -stdout l.rtfd; echo "link $?"
