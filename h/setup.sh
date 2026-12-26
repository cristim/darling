# setup.sh WORKTREE: generate the includes from the sources, then: sh build.sh cached|fuzz|fuzz2; sh ccases.sh;
# sh run.sh fuzz 0 32 1000; python3 mut.py. release and two also need -DINC='"attr_cur.inc"' -DNEW.
cd $(dirname $0)
python3 mkinc.py $1/Sources/OpenAttributeGraphCxx/Attribute/OAGAttribute.cpp attr_cur.inc
python3 mkdefer.py $1/Sources/OpenAttributeGraphCxx/Graph/OAGGraph.cpp defer.inc
for f in attr.inc attr_h.inc attr_v2.inc attr_cur.orig; do cp attr_cur.inc $f; done
cp defer.inc defer_d7b9b1c.inc
python3 mksub.py $1/Sources/OpenAttributeGraphCxx/Graph/OAGSubgraph.cpp sub.inc
