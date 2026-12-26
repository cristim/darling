import sys
s=open(sys.argv[1]).read()
i=s.index('bool OAGGraphBeginDeferringSubgraphInvalidation'); j=s.index('#if OAG_TARGET_OS_DARWIN',i)
open(sys.argv[2],'w').write(s[i:j])
