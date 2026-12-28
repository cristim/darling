# AppStoreKit draft: state

## Second stage: a loadable library (in progress)
- deps/: sources of JetEngine a030d0fd59, JetUI 630186741f, GameCenterUI 094ac29e83, AppState (darling-swift 392dfcaebb). tables.py reads the types from them.
- generate: draft.py ... gen2/C --tier C (4432 Swift names). Build: build/make.sh gen2/C <new dir>, python3 -I build/apiprobe_ask.py <dir> appstorekit-lib.
- missing from JetEngine: AnyPresenter, IntentModel, JSIncident, JSStack (+Prerequisite): stand-in library per module.
- run 1: d8e7f35158: all compile, AppStoreKit did not link. JetEngine gap: MetricsFieldExclusionRequest is not Hashable (retroactive conformance in layout.py SUPPORT).
- run 2: 99a5d206e6 (build/run2.log), has a dynamic-lookup fallback link and prints undefined names.

# First stage (done)

Draft only: no feature branch, no PR. Pushed to cristim/darling backup/appstorekit-draft (push.py, never force).
Final output: gen/C (all), gen/A (no stand-ins). All 4 allowed hosted runs are used.

## Result (run cda1250fc3, both CPUs)
- tier C: 4438 of 4451 matched raw (stand-ins for JetEngine gaps, AppState, GameCenterUI, AMSUI, FeatureFlags, private ObjC).
- tier A: 3612 of 3613 (real JetEngine branch sources only). No declaration removed by the compile loop.
- missing: 12 C/ObjC names and PageGrid.DirectionalValue.zero (ours mangles `RszlE`, the list `RszrlE`).
- planted fault (AdamId struct to class, one Interpolator label): compare.py against the clean names exits 1, 38 missing.

## Commands
- generate: `python3 -B draft.py ../names-AppStoreKit.tsv <new dir> --tier C` (and `--tier A`), under systemd-run MemoryMax=3G.
- a real body: `// body: <raw name>` ... `// end` in hand/<file>.swift, then generate again.
- modules: `python3 -B modules.py ../names-AppStoreKit.tsv modules.tsv`
- probe: `DEPS=<dir with je/ ju/> bash mkprobe.sh <dir with A/ C/> probe/runN`, in probe/: `python3 -I ../../../../bin/apiprobe.py runN appstore-kit-draft`.
- DEPS: swift/ sources of feat/jetengine-swift (d8a6a5b1a0) and feat/jetui-swift (be512cc000) plus JetUI.h.
  tables.py lists the types those commits have: update it when the branches grow.

## Decisions
- open only with Mu/Tq/fc or an imported metaclass; a member without thunk or descriptor is final.
- superclasses only for the 7 classes with an imported metaclass (NSView, NSObject for ShelfContextMenu): guesses.
- raw values, default arguments, payload labels of one-value cases ('value' assumed) are not in the names.
- protocols with conformers here get stopped default implementations (extra exports, not in the list).
