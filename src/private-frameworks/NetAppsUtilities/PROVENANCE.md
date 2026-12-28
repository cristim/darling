# NetAppsUtilities: where the facts about NAScheduler come from

Clean-room: no Apple code, header or disassembly was read. The other parts of this framework state their source in the
header.

| Fact | Source |
|---|---|
| `+globalAsyncScheduler` | The Home application sent it when it ran in Darling |
| `+mainThreadScheduler`, `+immediateScheduler`, `-performBlock:`, `-afterDelay:performBlock:`, `cancel` | Our guesses, which exist on macOS 26 ([run](https://github.com/cristim/darling/actions/runs/52210445692)) |
| Each class method returns the same object every time, which is not an `NAScheduler` | The same run |
| On which thread a block runs, whether it ran before the method returned, and that a delayed block can be canceled except with the immediate scheduler | The same run |
| Priority of the global queue; `performBlock:` of the main thread's scheduler on another thread | guess, marked `GUESS:` |

`performCancelableBlock:` exists on macOS too. It is missing here, because the block's parameters are not known.
