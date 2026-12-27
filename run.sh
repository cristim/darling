r=0; for t in nav pk puf; do echo "== $t"; bash $t.sh && echo "== $t ok" || { echo "FAIL $t"; r=1; }; done; echo "== end"; exit $r
