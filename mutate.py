# mutate.py SRC list | SRC NAME: apply one change to the copy. All must fail a GraphDescriptionTests test on Linux.
import sys
A='Sources/OpenAttributeGraphCxx/Attribute/OAGAttribute.cpp'; D='Sources/OpenAttributeGraphCxx/Graph/GraphDescription.cpp'; G='Sources/OpenAttributeGraph/Graph/Graph.swift'
M={
'given-up-input-in-graph':(A,'            if (!is_listed_locked(entry, observer)) continue;\n            const bool changed','            if (!is_current_input(observer, entry)) continue;\n            const bool changed'),
'given-up-input-in-stack':(A,'        if (!is_listed_locked(entry, observer)) continue;\n        const auto','        const auto'),
'listed-ignores-running':(A,'(rule->updating ? rule->previousUpdate : rule->update)','rule->update'),
'changed-ignores-run':(A,'? observer->known.previousGeneration : observer->known.generation;','? observer->known.generation : observer->known.generation;'),
'shows-invalidated':(A,'        if (entry->subgraphInvalid) continue;\n        if (entry->parent != OAGAttributeNil) {','        if (entry->parent != OAGAttributeNil) {'),
'no-indirects':(A,'            snapshot.indirects.push_back(','            if (false) snapshot.indirects.push_back('),
'edges-unsorted':(A,'            return lhs.second->readAs < rhs.second->readAs;','            return lhs.second->readAs > rhs.second->readAs;'),
'not-stale-while-running':(A,'is_stale_locked(entry) || entry->updating || entry->refreshing, entry->updating, {}};','is_stale_locked(entry), entry->updating, {}};'),
'values-always':(A,'        if (values && entry->hasValue)','        if (entry->hasValue)'),
'no-red-edge':(D,'            if (input.changed) text += " color=red";\n',''),
'no-offset':(D,'            if (input.through) text +=','            if (false) text +='),
'dashed-lost':(D,'node.hasValue ? "bold" : "dashed"','"bold"'),
'no-running-colour':(D,'        if (node.updating) text += " fillcolor=cyan";\n',''),
'only-innermost':(D,'max_frames == 0 ? 1 : static_cast<size_t>(max_frames)','size_t{1}'),
'inputs-in-every-frame':(D,'if (i != 0 || frame.inputs.empty()) continue;','if (frame.inputs.empty()) continue;'),
'stack-changed-lost':(D,'input.changed ? ", changed\\n" : "\\n"','"\\n"'),
'external-by-type':(D,'if ((node.typeFlags & OAGAttributeTypeFlagsExternal) != 0)','if (false)'),
'reads-become-inputs':(G,'return Graph.withoutUpdate { String(describing: value) }','return String(describing: value)'),
}
if sys.argv[2]=='list': print(*M); sys.exit()
f,a,b=M[sys.argv[2]]; p=sys.argv[1]+'/'+f; s=open(p).read()
if s.count(a)!=1: print('BAD MUTATION',sys.argv[2],s.count(a)); sys.exit(1)
open(p,'w').write(s.replace(a,b))
