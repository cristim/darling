# MapsSync.framework provenance

There is no public documentation. The names come from the import records of applications that use the framework.
Behavior was observed with `dlsym`, public types and the public Objective-C runtime on macOS 26.7.3 (x86_64, hosted
runner):
[run 52059600122](https://github.com/cristim/darling/actions/runs/52059600122),
[run 52059781268](https://github.com/cristim/darling/actions/runs/52059781268).

| Fact | Status |
|---|---|
| Names and superclasses of the classes | from the imported names, measured |
| Methods of the classes | unknown, they are stubs that log every message that their superclass does not have |
| `MapsSyncObject`, `MapsSyncRequest` | the measured superclasses. On macOS they are Swift classes of the module `MapsSync` |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
