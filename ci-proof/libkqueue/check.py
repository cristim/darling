# Applies the expected results to the log of dup-close.sh.
import re, sys
log = open(sys.argv[1], errors='replace').read()
lines = log.splitlines()
bad = []
seen = dict.fromkeys(('source', 'head', 'committed mutation', 'prev', 'new', 'tsan', 'library mutation', 'leak without fix', 'parent', 'pt-head', 'pt-before'), 0)
sums = [re.match(r'source (?:before|after): (\S+) HEAD (\S+) dirty=(\d+)', l) for l in lines]
sums = [m.groups() for m in sums if m]
seen['source'] = len(sums)
if len(sums) != 2 or sums[0] != sums[1] or sums[0][2] != '0':
    bad.append('source changed or dirty: %r' % sums)
mutant = None
def close():
    if mutant and not mutant[1]:
        bad.append('library mutation not caught: ' + mutant[0])
for l in lines:
    if re.search(r'BUILD FAILED|not applied|^EMPTY |DID NOT FINISH', l):
        bad.append(l)
    if l.startswith('mutation '):
        close()
        mutant = [l, False]
        seen['library mutation'] += 1
    elif l.startswith("== #414's own tests"):
        close()
        mutant = None
    rc = re.search(r' rc=(\d+)', l)
    if l.startswith('[head] '):
        seen['head'] += 1
        if rc.group(1) != '0':
            bad.append(l)
    elif l.startswith('[pt-head] '):
        seen['pt-head'] += 1
        if rc.group(1) != '0':
            bad.append(l)
    elif l.startswith(('[pt-parent] ', '[pt-mid] ', '[pt-old] ', '[pt-int] ')):
        seen['pt-before'] += 1
        if rc.group(1) != '1' or not re.search(r' fails=[1-9]', l):
            bad.append(l)
    elif l.startswith('[parent] '):
        seen['parent'] += 1
        if rc.group(1) != '1' or not re.search(r' fails=[1-9]', l):
            bad.append(l)
    elif re.match(r'\[(common|linux)/', l):
        seen['committed mutation'] += 1
        if not re.search(r' fails=[1-9]', l):
            bad.append('committed test did not catch: ' + l)
    elif re.match(r'\[prev-main probe (held|prefork|forkheld)\]', l):
        seen['prev'] += 1
        if rc.group(1) != '1':
            bad.append(l)
    elif l.startswith('[new-'):
        seen['new'] += 1
        churn = re.search(r' failed (\d+) of 25', l)
        if (churn.group(1) if churn else rc.group(1)) != '0' or 'SUMMARY' in l:
            bad.append(l)
        most = re.search(r'most open at the end (\d+)', l)
        if churn and (not most or int(most.group(1)) > 100):
            bad.append('descriptors pile up: ' + l)
    elif l.startswith('[before-414 churn.c]'):
        # without the fix the descriptors of refused registrations pile up, or the cause is another one
        seen['leak without fix'] += 1
        most = re.search(r'most open at the end (\d+)', l)
        if most and int(most.group(1)) <= 100 and ' failed 0 ' in l:
            bad.append(l)
    elif l.startswith('[tsan '):
        seen['tsan'] += 1
        # a report makes TSan exit with 66; some lines also count the reports
        if rc.group(1) != '0' or ('reports=' in l and not re.search(r'reports=0?$', l)):
            bad.append(l)
    elif l.startswith('[wm '):
        if mutant and rc.group(1) != '0':
            mutant[1] = True
close()
if 'DONE' not in lines:
    bad.append('script did not finish')
for name, n in seen.items():
    if not n:
        bad.append('no result for: ' + name)
print('checked:', seen)
for b in bad:
    print('UNEXPECTED', b)
print('VERDICT: FAIL' if bad else 'VERDICT: PASS')
sys.exit(1 if bad else 0)
