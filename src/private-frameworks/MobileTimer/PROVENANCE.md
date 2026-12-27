# MobileTimer.framework provenance

There is no public documentation. The names come from the import records of applications that use the framework.
Behavior was observed with `dlsym`, public types and the public Objective-C runtime on macOS 26.7.3 (x86_64, hosted
runner):
[run 52051818330](https://github.com/cristim/darling/actions/runs/52051818330),
[run 52054267793](https://github.com/cristim/darling/actions/runs/52054267793),
[run 52054448597](https://github.com/cristim/darling/actions/runs/52054448597),
[run 52054865729](https://github.com/cristim/darling/actions/runs/52054865729),
[run 52054983844](https://github.com/cristim/darling/actions/runs/52054983844).

| Fact | Status |
|---|---|
| Names and superclasses of the classes | from the imported names, measured |
| Methods of the classes | unknown, they are stubs that log every message that their superclass does not have |
| Texts of the four `MTTimerManager...` constants | guessed from their names; macOS only told whether a guess is equal, [run 52054267793](https://github.com/cristim/darling/actions/runs/52054267793) |
| Texts of the other 15 constants | unknown. They are not equal to our guesses, so here they are the names of the constants |
| `FormatTime` | the argument and the number of digits were measured, [run 52054448597](https://github.com/cristim/darling/actions/runs/52054448597); the text was only compared with a guess, [run 52054983844](https://github.com/cristim/darling/actions/runs/52054983844) |
| `DetailDateMaskToString` | macOS gave a text for each bit, a short one for all seven and an empty one for 0, [run 52054865729](https://github.com/cristim/darling/actions/runs/52054865729). The wording here is Darling's own. That bit 0 is Monday is inferred from the lengths of the texts |
| `DateMaskToString` | macOS gave the same lengths in [run 52054267793](https://github.com/cristim/darling/actions/runs/52054267793) but nil in [run 52054865729](https://github.com/cristim/darling/actions/runs/52054865729). What makes the difference is unknown, here it is the same as `DetailDateMaskToString` |
| `MTCurrentDateProvider` | measured: always the same block, which gives the current date |
| `MTLogForCategory` | measured: an own log for each of 0, 1, 2, 5 and 10. That there are 11, and nil for other numbers, are guesses; what they mean is unknown |
| `MTIdiomIpad`, `MTShouldHandleForBedtime` | macOS gave NO and YES on the runner, here they are constant |
| `ResetTimeFormatter` | returned on macOS; it does nothing here |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
