# The tree code of OAGSubgraph.cpp without Core Foundation: no create, dealloc, current subgraph or tree records.
import sys, re
s = open(sys.argv[1]).read()
s = re.sub(r'^#include [<"].*\n', '', s, flags=re.M)
def cut(s, a, b):
    i = s.index(a); j = s.index(b, i)
    return s[:i] + s[j:]
s = cut(s, 'namespace {\nCFRuntimeClass', '// The subgraphs of a graph context leave with it.')
s = cut(s, 'CFTypeID OAGSubgraphGetTypeID', 'void OAGSubgraphInvalidate(')
s = cut(s, 'OAGGraphRef OAGSubgraphGetGraph', 'void OAGSubgraphAddChild(')
s = s[:s.index('#if !OAG_TARGET_OS_WASI')]
open(sys.argv[2], 'w').write(s)
