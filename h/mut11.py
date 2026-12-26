# Removes each review fix once, rebuilds the reviewer's cases and prints which of them fail.
import subprocess, shutil
def sh(c): return subprocess.run(c, shell=True, capture_output=True, text=True).stdout.strip()
src = open('attr_cur.inc').read(); shutil.copy('attr_cur.inc', 'attr_cur.good')
def cut(name, old, new=''):
    assert src.count(old) == 1, (name, src.count(old))
    return name, src.replace(old, new)
muts = [
 cut('1 trivially destructible holder', 'static_assert(std::is_trivially_destructible_v<ThreadUses>);\nthread_local ThreadUses ownUses;',
     'struct OwnUses : ThreadUses { ~OwnUses() { volatile uintptr_t *m = reinterpret_cast<uintptr_t *>(&more); *m = 16; *const_cast<volatile uint32_t *>(&count) = 1000; } };\nthread_local OwnUses ownUses;'),
 cut('2 cached read holds owner', '        hold_locked(entry->queue);\n    }\n    if (source != nullptr)', '    }\n    if (source != nullptr)'),
 cut('3 exists holds', '        hold_locked(entry->queue);\n        if (entry->parent == OAGAttributeNil) break;', '        if (entry->parent == OAGAttributeNil) break;'),
 cut('4 rule holds inputs', 'for (const auto &record : entry->inputs) hold_locked(record.first->queue);'),
 cut('5 release holds graph queue', 'if (!graph->context.isInvalid()) OAGAttributesUseGraph(&graph->context.get_graph());'),
 cut('overflow not held', 'uses->more->push_back(queue);', 'return;'),
 cut('8 search again', 'if (!added) return {key, found};', 'return {key, found};'),
]
for name, text in muts:
    open('attr_cur.inc', 'w').write(text)
    err = sh("sh build.sh rev 2>&1 | grep -m2 'error:'")
    print(f"{name}: {err or sh('sh cases.sh rev')}", flush=True)
    shutil.copy('attr_cur.good', 'attr_cur.inc')
