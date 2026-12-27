# Home.framework provenance

A private framework of macOS. Here it has 115 of the 120 names that the Home application imports, in the version for Mac
Catalyst. Behavior was observed with `dlsym`, public types and the public Objective-C runtime on macOS 26 (x86_64, hosted
runner).

| Fact | Status |
|---|---|
| Names, kinds and superclasses of the classes | from the imported names, measured, [run 52131187722](https://github.com/cristim/darling/actions/runs/52131187722). Not imported, only measured as superclasses: `HFItemBuilder`, `HFAbstractBaseActionSetBuilder`, `HFStatusItem`, `HFAccessoryProfileItem`, `HFItemProvider`, `HFEventBuilder`, `HFTriggerBuilder` |
| Methods of the classes | not known: they log every message that their superclass does not have |
| 49 texts | guessed from the names; macOS only told that the guesses are equal, [run 52131187722](https://github.com/cristim/darling/actions/runs/52131187722), [run 52131900787](https://github.com/cristim/darling/actions/runs/52131900787) |
| 14 texts, `NAME(...)` in `Home.m` | unknown, only the lengths were recorded, [run 52131187722](https://github.com/cristim/darling/actions/runs/52131187722). Here they are the names of the constants |
| `HFForce...`, `HFStoreStagingURLString` | called without arguments: no and nil, [run 52131900787](https://github.com/cristim/darling/actions/runs/52131900787) |
| `HFLocalizedString` | an unknown key gives itself, nil an empty text, [run 52131900787](https://github.com/cristim/darling/actions/runs/52131900787). Translations are missing |
| `HFLogForCategory` | a different log for each number that was tried up to 79, none from 84, [run 52131900787](https://github.com/cristim/darling/actions/runs/52131900787). Names of the logs: guess |
| `NSStringFromHMHomeManagerDataSyncState` | a text for every number from 0 to 9, [run 52131900787](https://github.com/cristim/darling/actions/runs/52131900787). Only lengths were recorded, the texts here are our own |
| Five Swift names | missing: three extend `NAFuture`, which Darling does not have, two would need a Swift part of this framework |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
