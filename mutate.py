# mutate.py SRC list | SRC NAME: apply one change to the copy. All must fail a TraceTests test on Linux.
import sys
T='Sources/OpenAttributeGraphCxx/Graph/OAGGraphTracing.cpp'; G='Sources/OpenAttributeGraphCxx/Graph/OAGGraph.cpp'
M={
'oldest-first':(T,'for (auto entry = snapshot.rbegin(); entry != snapshot.rend(); ++entry)','for (auto entry = snapshot.begin(); entry != snapshot.end(); ++entry)'),
'removed-still-hears':(T,'if (registered) body(*entry);','(void)registered; body(*entry);'),
'every-graph-hears':(T,'        if (entry.graph == graph) snapshot.push_back(entry);','        snapshot.push_back(entry);'),
'reads-become-inputs':(T,'    const CallbackScope scope;\n    for (auto entry','    for (auto entry'),
'set-keeps-old':(T,'    end_set_traces(graph);\n    add_trace(graph, trace, context, true);','    add_trace(graph, trace, context, true);'),
'reset-ends-added':(T,'return entry.set && entry.graph == data;','return entry.graph == data;'),
'closing-graph-takes-traces':(T,'if (!graph->context.get_graph().has_open_contexts()) return id;',''),
'shared-close-ends':(T,'    if (data->has_open_contexts()) return;\n',''),
'closing-told-twice':(T,'    if (graph->context.is_closing()) return;\n',''),
'no-destroy':(T,'if (entry.trace->destroy_graph != nullptr) entry.trace','if (false) entry.trace'),
'no-end':(T,'if (entry.trace->end_trace != nullptr) entry.trace','if (false) entry.trace'),
'release-silent':(G,'if (!storage->context.isInvalid()) OAGTracesCloseContext(storage);',''),
'level-ignored-custom':(T,'entry.trace->events < OAGTraceEventsCustom || ',''),
'level-ignored-named':(T,'entry.trace->events < OAGTraceEventsNamed || ',''),
'level-ignored-enabled':(T,'enabled || entry.trace->events < OAGTraceEventsNamed','enabled'),
'enabled-last-wins':(T,'if (enabled || entry.trace','if (entry.trace'),
'names-shared':(T,'    namedEvents.push_back(std::move(event));','    if (namedEvents.empty() || namedEvents.back().name != event.name) namedEvents.push_back(std::move(event));'),
'subsystem-lost':(T,'event->subsystem ? event->subsystem->c_str() : nullptr','event->subsystem ? nullptr : nullptr'),
}
if sys.argv[2]=='list': print(*M); sys.exit()
f,a,b=M[sys.argv[2]]; p=sys.argv[1]+'/'+f; s=open(p).read()
if s.count(a)!=1: print('BAD MUTATION',sys.argv[2],s.count(a)); sys.exit(1)
open(p,'w').write(s.replace(a,b))
