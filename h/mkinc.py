import sys,re
s=open(sys.argv[1]).read()
s=re.sub(r'^#include [<"].*\n','',s,flags=re.M)
s=s.replace('#if OPENATTRIBUTEGRAPH_TEST_HOOKS','#if 0')
open(sys.argv[2],'w').write(s)
