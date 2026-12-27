# CommonUtilities.framework provenance

There is no public documentation. The names come from the import records of applications that use the framework.
Behavior was observed with `dlsym`, public types and the public Objective-C runtime on macOS 26.7.3 (x86_64, hosted
runner):
[run 52046144232](https://github.com/cristim/darling/actions/runs/52046144232),
[run 52046289378](https://github.com/cristim/darling/actions/runs/52046289378),
[run 52046408473](https://github.com/cristim/darling/actions/runs/52046408473),
[run 52046964800](https://github.com/cristim/darling/actions/runs/52046964800).

| Fact | Status |
|---|---|
| `CUTWeakLinkClass`, `CUTWeakLinkSymbol`: arguments and results | measured with names and paths of public and private frameworks, unknown names and nil |
| Order of the two directories | guess |
| `CUTWeakLinkSymbol` without a symbol name | macOS crashes, here the result is NULL |
| The same calls to the functions that are not stubs, built on the Mac | gave the same results as macOS, [run 52046964800](https://github.com/cristim/darling/actions/runs/52046964800) |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
