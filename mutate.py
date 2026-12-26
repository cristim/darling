# mutate.py SRC list | SRC NAME: apply one change to the copy. All must fail a GraphDescriptionTests test on Linux.
import sys
A='Sources/OpenAttributeGraphCxx/Attribute/OAGAttribute.cpp'; D='Sources/OpenAttributeGraphCxx/Graph/GraphDescription.cpp'; G='Sources/OpenAttributeGraph/Graph/Graph.swift'
M={
'shows-invalidated':(A,'        if (entry->subgraphInvalid) continue;\n        if (entry->parent != OAGAttributeNil) {','        if (entry->parent != OAGAttributeNil) {'),
}
if sys.argv[2]=='list': print(*M); sys.exit()
f,a,b=M[sys.argv[2]]; p=sys.argv[1]+'/'+f; s=open(p).read()
if s.count(a)!=1: print('BAD MUTATION',sys.argv[2],s.count(a)); sys.exit(1)
open(p,'w').write(s.replace(a,b))
