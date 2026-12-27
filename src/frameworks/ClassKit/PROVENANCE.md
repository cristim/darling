# ClassKit.framework provenance

Apple documents this framework. Here it only has names that applications import, without the documented behavior.
Behavior was observed with `dlsym`, public types and the public Objective-C runtime on macOS 26 (x86_64, hosted
runner).

| Fact | Status |
|---|---|
| Names and superclasses of the classes | from the imported names, measured, [run 52118576416](https://github.com/cristim/darling/actions/runs/52118576416). Not imported, only measured as superclasses: `CLSDataObserver`, `CLSObject` |
| Methods of the classes | not implemented: they are stubs that log every message that their superclass does not have |
| Text of `CLSPredicateKeyPathParent` | guessed from the name and the length; macOS only told that the guess is equal, [run 52121903713](https://github.com/cristim/darling/actions/runs/52121903713) |
| Value of `CLSContextThumbnailMaximumAllowedDimension` | read, [run 52121118617](https://github.com/cristim/darling/actions/runs/52121118617) |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
