# Removes each safety measure of the per-graph uses once, rebuilds and runs what should then fail.
import subprocess, shutil, sys
def sh(c): return subprocess.run(c, shell=True, capture_output=True, text=True).stdout.strip()
src = open('attr_cur.inc').read(); shutil.copy('attr_cur.inc', 'attr_cur.good')
def cut(name, old, new='', at=0):
    n = src.count(old); assert n > at, (name, old, n)
    i = -1
    for _ in range(at + 1): i = src.index(old, i + 1)
    return name, src[:i] + new + src[i + len(old):]
H = 'hold_locked(entry->queue);'
muts = [
 cut('nothing destroyed elsewhere while destroying', '!queue->destroying && ', ''),
 cut('hold at value', '    if (entry != nullptr) hold_locked(entry->queue);\n    // Attribute.unsafeBitCast', '    // Attribute.unsafeBitCast'),
 cut('hold while a rule runs', 'entry->needsEvaluation = false;\n        OAGAttributesBeginUse();\n        hold_locked(entry->queue);', 'entry->needsEvaluation = false;\n        OAGAttributesBeginUse();'),
 cut('hold for dependency', 'OAGAttributesBeginUse();\n        hold_locked(entry->queue);\n        pthread_mutex_unlock(&attributeLock);\n        get_value', 'OAGAttributesBeginUse();\n        pthread_mutex_unlock(&attributeLock);\n        get_value'),
 cut('hold in WithUpdate', 'if (entry != nullptr) hold_locked(entry->queue);\n    if (const auto *itself = findAttribute(attribute)) hold_locked(itself->queue);'),
 cut('hold in SetValue', 'if (owner != nullptr) hold_locked(owner->queue);'),
 cut('hold in MutateAttribute', 'hold_locked(entry->queue);\n    // The callback may access', '// The callback may access'),
 cut('hold in GetAttributeInfo', 'hold_locked(entry->queue);\n    const OAGAttributeInfo', 'const OAGAttributeInfo'),
 cut('hold in search', 'if (const auto *entry = findAttribute(id)) hold_locked(entry->queue);'),
 cut('hold in subgraph lists', 'hold_locked(entry->queue);\n        result.push_back', 'result.push_back'),
 cut('hold on invalidation', 'entry->queue->pending = true;\n        hold_locked(entry->queue);\n    }\n    pthread_mutex_unlock', 'entry->queue->pending = true;\n    }\n    pthread_mutex_unlock'),
 cut('hold on creation', '    hold_locked(entry->queue);\n    // An owner that was already', '    // An owner that was already'),
 cut('hold at deferral end', 'hold_locked(&graph.destruction);'),
 cut('release destroys', 'if (waiting == nullptr) return;', 'return;'),
 cut('handler borrows', 'return std::exchange(activeUses, static_cast<ThreadUses *>(uses));', 'return activeUses;'),
 cut('round is a use', 'activeUses = &uses;\n        ++uses.depth;\n        destroy_round_locked(round);\n        --uses.depth;\n        activeUses = nullptr;', 'destroy_round_locked(round);'),
 cut('keep blocks', 'if (is_due_locked(entry)) leave(entry->queue);'),
 cut('handler graph left', 'if (handlerGraph != nullptr) leave(waiting_in_graph_locked(handlerGraph));'),
 cut('handing over skipped', '(!queue->handingOver || queue == handed)', 'true'),
 cut('busy handler clears handing over', 'handover->queue->handingOver = false;\n        hold_locked', 'hold_locked'),
 cut('owner graph for graphless', 'if (entry->ownerSubgraph != nullptr) OAGSubgraphFindGraph(entry->ownerSubgraph, &graph);'),
 cut('released waits with owner', 'entry->queue = released->queue;', 'if (entry->queue == nullptr) entry->queue = &graphlessDestruction;'),
 cut('re-find after the rule', '        entry = findAttribute(attribute);\n        needsUpdate = entry != nullptr && hadValue', '        needsUpdate = hadValue'),
]
part, parts = int(sys.argv[1]), int(sys.argv[2])
print(len(muts), 'removals', flush=True)
for m in muts[part::parts]:
    name, text = m
    open('attr_cur.inc', 'w').write(text)
    r = sh("for n in uses tree cached; do sh build.sh $n 2>&1 | grep -m2 'error:'; done; sh ucases.sh; sh tcases.sh; rm -f tc.*; sh ccases.sh")
    r = ' | '.join(l for l in r.splitlines() if 'failing: none' not in l)
    if not r:
        sh("sh mtbuild.sh asan"); r = sh("rm -rf out; ASAN_OPTIONS=detect_leaks=0 sh run.sh fuzz2 0 8 500; ASAN_OPTIONS=detect_leaks=0 THREADS=4 sh run.sh mt_asan 0 8 250")
    print(f'{name}: {r or "NOTHING FAILED"}'[:220], flush=True)
    shutil.copy('attr_cur.good', 'attr_cur.inc')
    if '--one' in sys.argv: break
