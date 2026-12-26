# mutate.py SRC list | SRC NAME: apply one change to the copy. The comment names the test that must fail
# (RuleEvaluationTests unless said otherwise).
import sys
A='Sources/OpenAttributeGraphCxx/Attribute/OAGAttribute.cpp'; G='Sources/OpenAttributeGraph/Graph/Graph.swift'
M={
# currentWasModifiedIsSetOnlyAfterTheBodyWasMutated
'modified-on-any-rerun':(A,'const bool modified = entry->selfModified;','const bool modified = rerun || entry->selfModified;'),
# currentWasModifiedIsSetOnlyAfterTheBodyWasMutated, GraphEntryPointTests.aMutationBeforeTheFirstRunMarksItToo
'modified-not-set':(A,'        updatingRunModified = modified;\n',''),
# GraphUpdateTests.aCallbackForARuleFurtherOutSeesThatItWasModified
'run-not-recorded':(A,'        entry->runModified = modified;\n',''),
'callback-not-told':(A,'    updatingRunModified = entry != nullptr && entry->updating && entry->runModified;\n',''),
# theThreadOfTheHandlerSeesWhetherTheRuleWasModified
'handler-flag-not-read':(G,'var modified = AnyAttribute.currentWasModified\n','var modified = false\n'),
'handler-flag-not-swapped':(A,'    std::swap(updatingRunModified, *modified);\n',''),
'handler-flag-not-restored':(G,'            _ = OAGGraphExchangeUpdatingAttribute(outerAttribute, &subgraph, &modified)\n','            var kept = AnyAttribute.currentWasModified\n            _ = OAGGraphExchangeUpdatingAttribute(outerAttribute, &subgraph, &kept)\n'),
}
if sys.argv[2]=='list': print(*M); sys.exit()
f,a,b=M[sys.argv[2]]; p=sys.argv[1]+'/'+f; s=open(p).read()
if s.count(a)!=1: print('BAD MUTATION',sys.argv[2],s.count(a)); sys.exit(1)
open(p,'w').write(s.replace(a,b))
