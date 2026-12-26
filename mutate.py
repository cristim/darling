# mutate.py SRC list | SRC NAME: apply one change to the copy. The comment names the test that must fail
# (GraphEntryPointTests unless said otherwise).
import sys
O='Sources/OpenAttributeGraph/'
A='Sources/OpenAttributeGraphCxx/Attribute/OAGAttribute.cpp'; K='Sources/OpenAttributeGraphCxx/Graph/OAGClosure.cpp'
T=O+'Attribute/Attribute/Attribute.swift'; Y=O+'Attribute/Attribute/AnyAttribute.swift'; E=O+'Attribute/Attribute/External.swift'
G=O+'Graph/Graph.swift'; R=O+'Attribute/Rule/Rule.swift'; S=O+'Attribute/Rule/StatefulRule.swift'
OPT=O+'Attribute/Optional/AnyOptionalAttribute.swift'
M={
'initial-value-not-evaluated':(A,'        entry->needsEvaluation = false;\n        entry->evaluated = true;\n','        entry->needsEvaluation = false;\n'),
'optional-keeps-dead':(OPT,'identifier = __OAGWeakAttributeGetAttribute(weakAttribute)','identifier = weakAttribute._details.identifier'),
'external-mode':(E,'public struct _External {}\n\nextension _External: _AttributeBody {\n    @_alwaysEmitIntoClient\n    public static var comparisonMode: ComparisonMode { .equatableAlways }','public struct _External {}\n\nextension _External: _AttributeBody {\n    @_alwaysEmitIntoClient\n    public static var comparisonMode: ComparisonMode { .equatableUnlessPOD }'),
'external-description':(E,'"External value"','"External"'),
}
if sys.argv[2]=='list': print(*M); sys.exit()
f,a,b=M[sys.argv[2]]; p=sys.argv[1]+'/'+f; s=open(p).read()
if s.count(a)!=1: print('BAD MUTATION',sys.argv[2],s.count(a)); sys.exit(1)
open(p,'w').write(s.replace(a,b))
