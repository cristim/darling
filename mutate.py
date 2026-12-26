# mutate.py SRC list | SRC NAME: apply one change to the copy. The comment names the test that must fail
# (GraphEntryPointTests unless said otherwise).
import sys
O='Sources/OpenAttributeGraph/'
A='Sources/OpenAttributeGraphCxx/Attribute/OAGAttribute.cpp'; K='Sources/OpenAttributeGraphCxx/Graph/OAGClosure.cpp'
T=O+'Attribute/Attribute/Attribute.swift'; Y=O+'Attribute/Attribute/AnyAttribute.swift'; E=O+'Attribute/Attribute/External.swift'
G=O+'Graph/Graph.swift'; R=O+'Attribute/Rule/Rule.swift'; S=O+'Attribute/Rule/StatefulRule.swift'
OPT=O+'Attribute/Optional/AnyOptionalAttribute.swift'
M={
# SubgraphReleaseTests.aTypedAttributeHasTheSameOptionalSubgraph
'typed-subgraph-nil':(T,'public var subgraphOrNil: Subgraph? { identifier.subgraphOrNil }','public var subgraphOrNil: Subgraph? { nil }'),
# visitBodyGivesTheVisitorTheBodyOfARuleAndOfAnExternal
'visit-next-type':(Y,'let id = info.type.pointee.self_id','let id = info.type.advanced(by: 1).pointee.self_id'),
# creatingAnAttributeWithoutACurrentSubgraphAborts
'create-without-subgraph':(A,'return create_attribute(index, body, value, required_subgraph());','return create_attribute(index, body, value, OAGSubgraphGetCurrent());'),
# creatingAnIndirectAttributeWithoutACurrentSubgraphAborts
'indirect-without-subgraph':(A,'    required_subgraph();\n    return create_offset_attribute','    return create_offset_attribute'),
# anInitializerWithoutACurrentSubgraphNamesTheBodyType
'message-names-value':(T,'with no subgraph: \\(Body.self)','with no subgraph: \\(Value.self)'),
# aRetainedClosureLivesUntilItIsReleased
'closure-not-retained':(K,'    swift_retain(context);\n',''),
'closure-not-released':(K,'    swift_release(const_cast<void *>(closure.context));\n',''),
# anInvalidatingMutationKeepsTheValueUntilTheNextRun
'mutate-drops-value':(A,'        mark_modified_locked(entry);\n','        invalidate_value_locked(entry).destroy();\n'),
'no-modified-bit':(A,'    entry->selfModified = true;\n',''),
'modified-not-reported':(A,'        if (entry->selfModified) state |= OAGValueStateSelfModified;\n',''),
'modified-not-cleared':(A,'            entry->selfModified = false;\n',''),
'modified-readers-not-told':(A,'        if (!entry->updating) mark_stale_locked(entry);\n        invalidateObservers(entry);\n','        if (!entry->updating) mark_stale_locked(entry);\n'),
'modified-not-stale':(A,'        if (!entry->updating) mark_stale_locked(entry);\n',''),
# aMutationBeforeTheFirstRunMarksItToo
'modified-before-first-run':(A,'    entry->selfModified = true;\n','    entry->selfModified = entry->hasValue;\n'),
# aCancelledRunLeavesTheBodyMarkedUntilTheRuleIsCleaned
'cancel-clears-modified':(A,'        if (cancelled) {\n            leave_cancelled_locked','        entry->selfModified = false;\n        if (cancelled) {\n            leave_cancelled_locked'),
# aStatefulRuleWithAnInitialValueDoesNotRunUntilItIsStale, aRuleWithAnInitialValueIsNewsToItsReader
'initial-value-dirty':(A,'if (entry->external || value != nullptr) {','if (entry->external) {'),
'initial-value-not-evaluated':(A,'        entry->needsEvaluation = false;\n        entry->evaluated = true;\n','        entry->needsEvaluation = false;\n'),
# anOptionalAttributeOfAWeakOneIsEmptyOnceItIsGone (AttributeNameTests)
'optional-keeps-dead':(OPT,'identifier = __OAGWeakAttributeGetAttribute(weakAttribute)','identifier = weakAttribute._details.identifier'),
# theExternalBodyTypeDescribesItself (AttributeNameTests)
'external-mode':(E,'public struct _External {}\n\nextension _External: _AttributeBody {\n    @_alwaysEmitIntoClient\n    public static var comparisonMode: ComparisonMode { .equatableAlways }','public struct _External {}\n\nextension _External: _AttributeBody {\n    @_alwaysEmitIntoClient\n    public static var comparisonMode: ComparisonMode { .equatableUnlessPOD }'),
'external-description':(E,'"External value"','"External"'),
# aRegisteredDependencyIsAnInputThatWasNotEvaluated
'register-not-handed':(A,'            observer->handed = owner->update;\n            // An idle','            // An idle'),
'register-not-known':(A,'            if (owner->updating) observer->known.observe(entry->generation, owner->update);\n',''),
# aRegistrationLastsOneEvaluation
'registration-stays':(A,'            observer->registered = true;\n',''),
# nothingIsRegisteredWhereReadsAreHidden
'register-while-hidden':(A,'const OAGAttribute reader = current_reader();\n    pthread_mutex_lock','const OAGAttribute reader = updatingAttribute;\n    pthread_mutex_lock'),
# registeringOutsideAnUpdateAborts, aRuleRegisteringItselfAborts
'register-outside-allowed':(A,'if (updatingAttribute == OAGAttributeNil || updatingAttribute == attribute) {','if (updatingAttribute == attribute && attribute != OAGAttributeNil) {'),
'register-self-allowed':(A,'if (updatingAttribute == OAGAttributeNil || updatingAttribute == attribute) {','if (updatingAttribute == OAGAttributeNil) {'),
# withoutUpdateHidesTheCurrentAttributeAndTheReads
'without-update-shows-current':(A,'std::exchange(updatingAttribute, OAGAttributeNil);\n    function','updatingAttribute;\n    function'),
'without-update-shows-reads':(A,'const void *update = OAGGraphClearUpdate();\n    const OAGAttribute previous','const void *update = pthread_getspecific(OAG::Graph::current_key());\n    const OAGAttribute previous'),
'without-update-not-restored':(A,'    OAGGraphSetUpdate(update);\n}','}'),
'current-not-restored':(A,'    function(context);\n    updatingAttribute = previous;\n','    function(context);\n'),
# theCEntryPointInstallsTheMainThreadHandler
'c-handler-dropped':(G,'    graph.withMainThreadHandler(handler, do: body)\n}','    body()\n}'),
# theBodyCountsAsChangedInTheRunAfterAnInvalidatingMutation
'rule-body-unchanged':(R,'{ AnyAttribute.current!.valueState.contains(.selfModified) }','{ false }'),
'stateful-body-unchanged':(S,'{ AnyAttribute.current!.valueState.contains(.selfModified) }','{ false }'),
# aRegisteredDependencyIsAnInputThatWasNotEvaluated
'register-evaluates':(A,'        if (observer->registered && !entry->hasValue) continue;\n',''),
# aMutationOfAnAttributeWithoutAValueStillCountsAsAChange
'modified-needs-value':(A,'    entry->selfModified = true;\n','    if (!entry->hasValue) return;\n    entry->selfModified = true;\n'),
# aRunningRuleThatMutatesItsBodyDoesNotRunAgain
'modified-running-rule':(A,'if (!entry->updating) mark_stale_locked','mark_stale_locked'),
# aCancelledRunRunsAgainForTheChangeThatStartedIt
'cancel-drops-registrations':(A,'        if (cancelled) {\n            leave_cancelled_locked','        if (cancelled) {\n            drop_given_up_inputs(entry);\n            leave_cancelled_locked'),
# aReadInputStaysAfterItsRegistration
'read-keeps-registered':(A,'                observer->registered = false;\n',''),
# aRegistrationForAnIdleRuleLeavesTheChangeToItsNextRun
'idle-registration-observes':(A,'if (owner->updating) observer->known.observe','observer->known.observe'),
# visitBodyAbortsForAnOffsetAttribute, visitBodyAbortsForAnIndirectAttribute
'visit-nil-type':(Y,',\n              unsafeBitCast(info.type.pointee.self_id, to: Int.self) != 0\n',' \n'),
# anExternalValueSetAfterAMutationIsNotMarked
'external-set-keeps-modified':(A,'entry->needsEvaluation = entry->selfModified = false;','entry->needsEvaluation = false;'),
# aCancelledRunLeavesTheBodyMarkedUntilTheRuleIsCleaned
'cleaned-rule-stays-modified':(A,'rule->needsEvaluation = rule->cancelled = rule->selfModified = false;','rule->needsEvaluation = rule->cancelled = false;'),
# aMutationBeforeTheFirstRunMarksItToo
'mark-not-counted-as-modified':(A,'const bool modified = wasStale || entry->selfModified;','const bool modified = wasStale;'),
# aNewlyRegisteredInputIsNewsAlsoIfItNeverRan
'new-registration-not-news':(A,'            changed = true;\n        // A rule that is not running','        // A rule that is not running'),
# withoutUpdateHidesTheCurrentAttributeAndTheReads (throughSwift)
'swift-without-update-shows-current':(G,'        OAGGraphWithoutUpdate { result = body() }\n','        let update = clearUpdate()\n        result = body()\n        setUpdate(update)\n'),
# visitBodyAbortsForADestroyedAttribute
'visit-destroyed':(Y,'        guard Int(bitPattern: info.type) != 0,\n              unsafeBitCast','        guard unsafeBitCast'),
# anInvalidationInWithoutUpdateTellsTheHostOnlyOutsideARule
'hidden-rule-tells-host':(A,' || OAG::Graph::updates_are_hidden();\n    if (inRule',';\n    if (inRule'),
}
if sys.argv[2]=='list': print(*M); sys.exit()
f,a,b=M[sys.argv[2]]; p=sys.argv[1]+'/'+f; s=open(p).read()
if s.count(a)!=1: print('BAD MUTATION',sys.argv[2],s.count(a)); sys.exit(1)
open(p,'w').write(s.replace(a,b))
