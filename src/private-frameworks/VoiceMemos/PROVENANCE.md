# VoiceMemos.framework provenance

There is no public documentation. The names come from the import records of applications that use the framework.
Behavior was observed with `dlsym`, public types and the public Objective-C runtime on macOS 26.7.3 (x86_64, hosted
runner):
[run 52061925522](https://github.com/cristim/darling/actions/runs/52061925522),
[run 52062072595](https://github.com/cristim/darling/actions/runs/52062072595),
[run 52062296725](https://github.com/cristim/darling/actions/runs/52062296725),
[run 52062447781](https://github.com/cristim/darling/actions/runs/52062447781),
[run 52062622735](https://github.com/cristim/darling/actions/runs/52062622735),
[run 52063733177](https://github.com/cristim/darling/actions/runs/52063733177),
[run 52064132190](https://github.com/cristim/darling/actions/runs/52064132190),
[run 52064369266](https://github.com/cristim/darling/actions/runs/52064369266),
[run 52064614269](https://github.com/cristim/darling/actions/runs/52064614269).

| Fact | Status |
|---|---|
| Names and superclasses of the classes | from the imported names, measured |
| Methods of the classes | unknown, they are stubs that log every message that their superclass does not have |
| Texts of 13 constants | guessed; macOS only told that the guesses are equal, [run 52061925522](https://github.com/cristim/darling/actions/runs/52061925522) and [run 52062072595](https://github.com/cristim/darling/actions/runs/52062072595) |
| Texts of the five `RCRecordingShareMetadataKey...` | unknown, 32 characters each. They are not equal to our guesses, so here they are the names of the constants |
| `kDefaultFetchBatchSize`, `kDefaultSpeechIsolatorValue`, the three ranges | read with `dlsym`, [run 52062072595](https://github.com/cristim/darling/actions/runs/52062072595). That the first one is an `NSInteger` is a guess |
| Functions of `RCTimeRange` | measured, [run 52062072595](https://github.com/cristim/darling/actions/runs/52062072595). Rounding: [run 52062447781](https://github.com/cristim/darling/actions/runs/52062447781), tolerance of `RCTimeRangeEqualToTimeRange`: [run 52062622735](https://github.com/cristim/darling/actions/runs/52062622735) |
| `NSStringFromRCTimeRange` | equal to a guess for times below 100, [run 52062622735](https://github.com/cristim/darling/actions/runs/52062622735). Texts for larger times are longer on macOS |
| `RCLocalizedDuration...`, `RCLocalizedPlaybackTime...` | equal to guesses or with the same digits and minus signs, from 0 to 45296.1 seconds, [run 52062296725](https://github.com/cristim/darling/actions/runs/52062296725), [run 52062447781](https://github.com/cristim/darling/actions/runs/52062447781) and [run 52062622735](https://github.com/cristim/darling/actions/runs/52062622735). The arguments for padding and hidden parts: [run 52063733177](https://github.com/cristim/darling/actions/runs/52063733177). The longest time: [run 52064132190](https://github.com/cristim/darling/actions/runs/52064132190). Negative times and NaN gave longer texts, here they count as 0 |
| `RCNormalizedDecibelValue` | 10^(dB / 12) fits the values from -160 to 20 dB, and further arguments change nothing, [run 52064369266](https://github.com/cristim/darling/actions/runs/52064369266) |
| `RCRecordingsDirectoryURL`, `RCCaptureDirectoryURL`, `RCCloudRecordingsStoreURL` | names of the folders guessed and equal, [run 52062296725](https://github.com/cristim/darling/actions/runs/52062296725) |
| `RCGenericError`, `RCGenericErrorWithUnderlyingError`, `OSLogForCategory` | measured, [run 52062072595](https://github.com/cristim/darling/actions/runs/52062072595). The subsystem of the logs is a guess |
| `RCDispatchNoSoonerThan` | measured with a later date, [run 52062447781](https://github.com/cristim/darling/actions/runs/52062447781), and with a past one and nil, [run 52062622735](https://github.com/cristim/darling/actions/runs/52062622735) |
| `RCObserveChangesToKeyPath` | measured: one call for each change, until the object is gone, [run 52062447781](https://github.com/cristim/darling/actions/runs/52062447781) and [run 52062622735](https://github.com/cristim/darling/actions/runs/52062622735). That the block takes no arguments is a guess |
| `RCObserveChangesToKeyPaths`, `RCCatchTranscriptionDecodingError`, `RCGetAudioConfiguration` | the arguments are not known, [run 52062296725](https://github.com/cristim/darling/actions/runs/52062296725). They do nothing here |
| The functions that give YES or NO | measured on the runner, [run 52062072595](https://github.com/cristim/darling/actions/runs/52062072595). `RCSpatialFeatureFlagIsEnabled` and `RCTranscriptionFeatureFlagIsEnabled` gave YES, here NO, as Darling has neither |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
