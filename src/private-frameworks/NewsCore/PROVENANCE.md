# NewsCore.framework provenance

There is no public documentation. The names come from the import records of News and Stocks. Behavior was observed with `dlsym`,
public types and the public Objective-C runtime on macOS 26.7.3 (x86_64, hosted runner). No headers, instruction listings, or
method or instance variable lists were read.

| Fact | Status |
|---|---|
| Superclasses of the 69 imported classes and of the four others | measured, [run 52032006205](https://github.com/cristim/darling/actions/runs/52032006205) and [run 52038952467](https://github.com/cristim/darling/actions/runs/52038952467) |
| Text of the 57 strings | measured, [run 52032006205](https://github.com/cristim/darling/actions/runs/52032006205) and [run 52038655472](https://github.com/cristim/darling/actions/runs/52038655472) |
| Results of the functions in `NewsCoreFunctions.m`, except the stubs | measured with chosen arguments, [run 52038655472](https://github.com/cristim/darling/actions/runs/52038655472), and the test, [run 52038952467](https://github.com/cristim/darling/actions/runs/52038952467) |
| Their signatures | inferred from the names and confirmed by sensible results |
| `FCRandom` is `random()` divided by 2^31 - 1 | measured, same runs |
| `FCCheckedDynamicCast` | no difference from `FCDynamicCast` was seen; there may be one |
| Which account actions the numbers 3 and 6 stand for | unknown; the numbers from -2 to 24 were measured |
| Places in the home directory | measured; that they are in `NSHomeDirectory()` in a sandboxed app too is a guess |
| Time that is already over in `FCDispatchGroupNotifyWithTimeout` | the block gets YES on macOS; with an empty group both are due at once, and which one comes first here is open |
| The 12 log objects | on macOS they are empty until the framework is used; here they are made at once. Subsystem and categories are guesses |
| Methods of the classes | unknown, they are stubs that log every message that their superclass does not have |
| `FCOperation` | an operation finishes without doing anything; what it calls in its subclasses on macOS is unknown |
| `FCAggregateFetchResultWithFetchResults`, `FCUpdateSharedAudioPlaybackState`, `FCThumbnailForHeadlineMinimumSize`, `FCURLForContainerizedUserAccountDocumentDirectory` | unknown, they log the call and return nil |
| `FCPersonalizationBaselineClicksMultiplerForTagID` | unknown, it logs the call and returns 1; that it returns a number is a guess from the name |
| Two Swift names (`NewsCore.Assembly` and its conformance to `TeaFoundation.BundleType`) | missing, they need TeaFoundation |
| Dylib versions `1.0.0`, 64-bit only | guess |
