top=$PWD
for p in vm mr mi mb; do
  echo "######## $p"; mkdir -p w-$p; cp ours.c test.c textutil.sh pb.m wb.m rb.m $p.sh w-$p/; (cd w-$p && bash $p.sh)
done
