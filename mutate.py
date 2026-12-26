import sys
A='Sources/OpenAttributeGraphCxx/Attribute/OAGAttribute.cpp'; U='Sources/OpenAttributeGraphCxx/Graph/OAGSubgraph.cpp'; G='Sources/OpenAttributeGraphCxx/Graph/Graph.cpp'; O='Sources/OpenAttributeGraphCxx/Graph/OAGGraph.cpp'; C='Sources/OpenAttributeGraphCxx/Graph/GraphContext.cpp'; W='Sources/OpenAttributeGraph/Graph/Graph.swift'
M={
'restore-any-update':(A,'if (seen->update == rule->update) seen->generation','seen->generation'),
'own-deadline-only':(C,'result = std::min(result, context->get_deadline());','result = context->get_deadline();'),
'inputs-without-value':(A,'const bool run = !entry->hasValue || update_inputs_locked(entry);','const bool run = update_inputs_locked(entry);'),
}
if sys.argv[2]=='list': print(*M); sys.exit()
f,a,b=M[sys.argv[2]]; p=sys.argv[1]+'/'+f; s=open(p).read()
if s.count(a)!=1: print('BAD MUTATION',sys.argv[2],s.count(a)); sys.exit(1)
open(p,'w').write(s.replace(a,b))
