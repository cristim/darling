# CloudDocs.framework provenance

There is no public documentation. The names come from the import records of applications that use the framework.
Behavior was observed with `dlsym`, public types and the public Objective-C runtime on macOS 26.7.3 (x86_64, hosted
runner):
[run 52078406984](https://github.com/cristim/darling/actions/runs/52078406984),
[run 52078550729](https://github.com/cristim/darling/actions/runs/52078550729),
[run 52078769341](https://github.com/cristim/darling/actions/runs/52078769341).

| Fact | Status |
|---|---|
| Text of `BRCloudDocsErrorDomain` | guessed; macOS only told that the guess is equal, [run 52078406984](https://github.com/cristim/darling/actions/runs/52078406984) |
| `BRLoggedInUserHasManagedAppleID` | crashes when it is called without arguments, [run 52078550729](https://github.com/cristim/darling/actions/runs/52078550729). They are not known, here it logs, writes nothing and returns NULL |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
