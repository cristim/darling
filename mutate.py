# mutate.py SRC list | SRC NAME: apply one change to the copy (run.sh syncs it back afterwards)
import sys
A='Sources/OpenAttributeGraphCxx/Attribute/OAGAttribute.cpp'; U='Sources/OpenAttributeGraphCxx/Graph/OAGSubgraph.cpp'; G='Sources/OpenAttributeGraphCxx/Graph/Graph.cpp'; O='Sources/OpenAttributeGraphCxx/Graph/OAGGraph.cpp'; C='Sources/OpenAttributeGraphCxx/Graph/GraphContext.cpp'; W='Sources/OpenAttributeGraph/Graph/Graph.swift'
CATCH='            scope.catches_cancel = true;\n'
M={
'settled-survives-clean-run':(A,'if (unsettle || !rule->needsEvaluation) rule->settled = false;','if (unsettle) rule->settled = false;'),
'refreshing-not-updating':(A,'if (entry->updating || entry->refreshing) state |=','if (entry->updating) state |='),
'no-news-restored':(A,'if (seen->update == rule->update) seen->generation = seen->previousGeneration;',''),
'only-read-restored':(A,'for (Seen *seen : {&observer->read, &observer->known})','for (Seen *seen : {&observer->read})'),
'only-known-restored':(A,'for (Seen *seen : {&observer->read, &observer->known})','for (Seen *seen : {&observer->known})'),
'restore-any-update':(A,'if (seen->update == rule->update) seen->generation','seen->generation'),
'cancelled-not-stale':(A,'rule->needsEvaluation = rule->cancelled = true;','rule->cancelled = true;'),
'cancelled-not-marked':(A,'rule->needsEvaluation = rule->cancelled = true;','rule->needsEvaluation = true;'),
'outer-not-told-run':(A,'if (bool *outer = cancelled ? OAG::Graph::cancel_flag() : nullptr) *outer = true;',''),
'outer-not-told-input':(A,'if (bool *outer = OAG::Graph::cancel_flag()) *outer = true;',''),
'run-does-not-catch':(A,'            OAG::Graph::UpdateScope scope(entry->data, entry->graph);\n'+CATCH,'            OAG::Graph::UpdateScope scope(entry->data, entry->graph);\n'),
'input-does-not-catch':(A,'            OAG::Graph::UpdateScope scope(rule->data, rule->graph, false);\n'+CATCH,'            OAG::Graph::UpdateScope scope(rule->data, rule->graph, false);\n'),
'input-cancel-runs':(A,'*outer = true;\n            return false;','*outer = true;'),
'no-news-still-runs':(A,'if (!rule->cancelled || has_news_locked(rule)) return true;','return true;'),
'settled-is-dirty':(A,'(!entry->needsEvaluation || entry->settled)','!entry->needsEvaluation'),
'oldest-first':(U,'for (auto attribute = dirty.rbegin(); attribute != dirty.rend(); ++attribute)','for (auto attribute = dirty.begin(); attribute != dirty.end(); ++attribute)'),
'innermost-only':(G,'if (scope->catches_cancel) return &scope->cancelled;','return &scope->cancelled;'),
'no-callback-flag':(G,'return innermost != nullptr ? &innermost->cancelled : nullptr;','return nullptr;'),
'deadline-after':(G,'now() >= scope->_graph','now() < scope->_graph'),
'own-deadline-only':(C,'result = std::min(result, context->get_deadline());','result = context->get_deadline();'),
'ifneeded-forgets':(O,'cancelled = cancelled || OAG::Graph::deadline_passed();','cancelled = OAG::Graph::deadline_passed();'),
'deadline-not-restored':(W,'        defer { __OAGGraphSetDeadline(self, previous) }\n','        _ = previous\n'),
'inputs-not-first':(A,'const bool run = !entry->hasValue || update_inputs_locked(entry);','const bool run = true;'),
'inputs-without-value':(A,'const bool run = !entry->hasValue || update_inputs_locked(entry);','const bool run = update_inputs_locked(entry);'),
'old-inputs-too':(A,'observer->known.update != rule->update || !is_stale_locked(input)','!is_stale_locked(input)'),
'marked-stays-cancelled':(A,'    rule->needsEvaluation = true;\n    rule->cancelled = false;\n','    rule->needsEvaluation = true;\n'),
'marked-stays-settled':(A,'    if (unsettle || !rule->needsEvaluation) rule->settled = false;\n',''),
'own-store-unsettles':(A,'mark_stale_locked(rule, stored == nullptr);','mark_stale_locked(rule);'),
'invalidated-stays-cancelled':(A,'entry->cancelled = entry->settled = false;','entry->settled = false;'),
'external-stays-settled':(A,'entry->cancelled = entry->settled = false;','entry->cancelled = false;'),
'uncounted-not-kept':(A,'observer->uncounted = uncountedRerun;',''),
'refreshing-not-set':(A,'entry->refreshing = true;',''),
'refreshing-counts-as-running':(A,'entry->refreshing = true;','entry->refreshing = entry->updating = true;'),
'refreshing-is-dirty':(A,'entry->updating || entry->refreshing || (','entry->updating || ('),
'read-order':(A,'    std::sort(stale.begin(), stale.end());\n',''),
'invalidated-input-runs':(A,'if (input->subgraphInvalid) continue;',''),
'settle-keeps-marks':(A,'        if (entry->settled) clear_marks_above(entry);\n',''),
'own-store-keeps-marks-of-settled':(A,'    for (auto *rule : settled) clear_marks_above(rule);\n','    (void)settled;\n'),
'no-settle':(U,'if (visit.cancelled) OAGAttributesSettle(*attribute);',''),
'always-settle':(U,'if (visit.cancelled) OAGAttributesSettle','OAGAttributesSettle'),
'subgraph-does-not-catch':(U,'visit.catches_cancel = true;',''),
}
if sys.argv[2]=='list': print(*M); sys.exit()
f,a,b=M[sys.argv[2]]; p=sys.argv[1]+'/'+f; s=open(p).read()
if s.count(a)!=1: print('BAD MUTATION',sys.argv[2],s.count(a)); sys.exit(1)
open(p,'w').write(s.replace(a,b))
