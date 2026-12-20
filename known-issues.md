# Known issues

## Darling Applications viewer + Cocotron on Wayland

### Applications viewer fixes landed (branch fix/applications-grid-icon-flip)
- Grid icons are mirrored around their own rect so rows below the first
  render upright and in place (commit 18d875e23, completing the flip fix
  landed in b23a5318b).
- Decoded app icons are cached in an NSCache across grid refreshes, so
  re-listing avoids re-reading each bundle and re-decoding its PNG/ICNS
  (commit ab2ff9068), removing the 20-30ms per-icon first-draw cost on
  scroll.
- The grid scrolls by one cell row per wheel notch instead of the coarse
  default step (commit 61c6d146a), and grid double-clicks launch by grid
  index rather than by table selection (commit 44fa9a5ca).

### TextEdit cursor drift with arrow keys (OPEN, not yet fixed)
- Symptom: in TextEdit, after using arrow keys within a line, the typing cursor
  drifts further and further from the typed text as more characters are typed on
  that line. A new line starts back at the correct position, then drifts right
  again as you type. Clicking inside a word lands the cursor in the middle of
  characters rather than at a character boundary.
- Suspected cause: NSLayoutManager/NSTextView glyph-to-character index mapping.
  Cocotron has no per-glyph char-index table on the fly; placement likely assumes
  fixed/avg glyph width (see `suggestEntryLocationForPoint:` and
  `characterIndexForGlyphAtIndex:` in `AppKit/NSTextView.subproj/NSLayoutManager.m`
  and NSTextView mouse/arrow handling).
- Confirmed NOT caused by the FreeType glyph-raster cache (commit 38757104):
  `showGlyphs:` advance semantics are byte-identical (`cached->advance >> 6`).
- TextEdit typing works on Wayland but not X11 (separate, also open).

## Found while reviewing the darling-lol port PRs (2026-10)

Existing defects that the reviews read past. None is introduced by the PRs
that surfaced them, and all entries describe master; the stored -1 watch in the
FSEvents entry is fixed by VibeDarling/darling#1227 once it merges.

- `src/frameworks/CoreServices/src/LaunchServices/LSOpen.m:35`:
  `LSOpenURLsWithRole` is a stub that prints a STUB message and returns
  `unimpErr`.
- `src/frameworks/VideoToolbox/src/VideoToolbox.m:35-36`:
  `kVTProfileLevel_H264_Baseline_AutoLevel` and `kVTProfileLevel_H264_Main_AutoLevel`
  share the value "AutoLevel", so an encoder cannot tell them apart.
- `src/frameworks/CoreVideo/src/CVPixelBuffer.c:467,490`: transfer function code
  point 13 (sRGB) has no string in `CVTransferFunctionGetStringForIntegerCodePoint`
  and `CVTransferFunctionGetIntegerCodePointForString` (needs the constant added
  by VibeDarling/darling#1217).
- `src/frameworks/CoreServices/src/CarbonCore/UnicodeUtilities.cpp`
  (`UCKeyTranslate`): returns raw `UCKeyOutput` values, including state and
  sequence markers, as characters.
- `src/frameworks/CoreServices/src/FSEvents/FSEventsImpl.m`: when
  `inotify_add_watch` fails for a path, the watch descriptor -1 is stored in the
  watch map, so an inotify queue overflow (which reports `wd == -1`) is
  attributed as an event on the last unwatchable path; and a path that does not
  exist when the stream starts is never watched later.
- `src/sandbox/sandbox.c`: `sandbox_init`, `sandbox_init_with_parameters`,
  `sandbox_init_with_extensions` and `sandbox_wakeup_daemon` write `*errorbuf`
  without a NULL check (a NULL `errorbuf` crashes) and also on success. The first
  three return 0 after setting the error string "Not implemented"
  (`sandbox_wakeup_daemon` returns -1), so the stubs report success together with
  an error message. VibeDarling/darling#1212 adds the NULL guards while
  deliberately keeping `return 0`.

## Advertised macOS version: stale prefixes and values left at their old source

The default macOS version is 26.6 (darling-xnu kern.osproductversion,
`CoreServices/SystemVersion.plist`, `DARLING_DEFAULT_OS_VERSION` in
`src/startup/darling.c`); `tests/os-version-agree.rb` checks that they agree.

### Prefix created before the 26.6 default reports 26.0 (OPEN)
- Symptom: `sw_vers`, CoreFoundation and NSProcessInfo say 26.0 while
  `sysctl kern.osproductversion` says 26.6, so code that reads different sources
  disagrees about the OS.
- Cause: `ensureSystemVersion` writes `SystemVersion.plist` into a prefix only when
  it has none, so existing prefixes keep the version they were created with.
- Workaround: `darling os-version reset` writes the installed launcher's current
  default into the prefix; rerun it after an upgrade that changes the default
  (the prefix goes stale again at the next bump, as with `darling os-version set
  26.6`, which pins that value). A fresh prefix, or one created with
  `DARLING_OS_VERSION=26.6`, is correct.

### Values not moved with the version (OPEN, follow-up)
- `iOSSupportVersion` is "19.0" for every macOS 26 (`getIOSSupportVersion` in
  `src/startup/darling.c`); this is very likely wrong for macOS 26 and predates the
  26.6 change.
- `kern.osversion` is "20G1120", a macOS 11 build id, while `ProductBuildVersion`
  is "Darling" (darling-xnu `emulation/CMakeLists.txt`).
- `src/tools/system_profiler.c` falls back to build "25A5279f", a 26.0 beta id, when
  the plist is unreadable.
- `kCFCoreFoundationVersionNumber` is 1153.18 (`src/external/corefoundation/CFVersion.c`),
  a macOS 10.14 era value.

## Cocotron AppKit (found 2026-11-23 while writing guest tests; all OPEN)
- Deallocating an `NSTreeController` that has content crashes (SIGSEGV in a message send from AppKit, `tree-content` step of a
  step-by-step probe; an empty tree controller is fine). Guest tests that use a tree with content end with `_exit` for now.
- `NSArrayController -addObject:` on a controller made with `initWithContent:nil` throws `NSRangeException`:
  `-insertObject:atArrangedObjectIndex:` appends to `_content` and then inserts into `_arrangedObjects` at the old count.
- `NSTableView -dealloc` frees the realloc'ed `_rowHeights` with `NSZoneFree(NULL, ...)` and the `realloc` result is not checked.
- View-based table/outline cell views are added as subviews by `-_drawCellViewAtColumn:row:` and never removed on reload or
  collapse, so a delegate that makes a fresh view per call leaves orphans.
- `NSOutlineView` expand/collapse does not remap `_selectedRowIndexes`; collapsing an item above the selection moves the
  selection to other items.
- `NSObjectController -init` calls `[super init]` instead of `-initWithContent:nil`, so a controller made with `-init` has no object
  class (`-newObject` answers nil), is not editable and has no observed-keys set.
- `NSObjectController` has no `-encodeWithCoder:` writing `NSObjectClassName`; archiving a controller loses its object class.
- `NSTextContentManager -offsetFromLocation:toLocation:` answers 0 for locations that are not Cocotron's own offset locations, so a
  foreign text range becomes one empty segment at 0 in `-[NSTextLayoutManager enumerateTextSegmentsInRange:...]`.
- `NSTextStorage -edited:range:changeInLength:` inside a `beginEditing` group only unions the ranges: a later edit before an
  earlier one does not shift the earlier range, so the edited range handed to delegates and layout managers can be wrong.
- `+[NSFont fontWithName:size:]` and `+fontWithName:matrix:` still make a font of size 0 for size 0 (Apple answers the default
  user font size), so text in such a font is not drawn; `+menuFontOfSize:0` / `+menuBarFontOfSize:0` pass 0 on in the same way.
  Negative and NaN sizes give a negative or NaN font matrix.
- Notes under Darling hangs or crashes in a small share of launches (about 1 in 8 in 2026-11-23 runs go45..go69): (a) the main thread
  waits in a Core Data `dispatch_sync` while a CoreSpotlight reindex batch never finishes (runs where "Reindexing all searchable
  items" is logged more often than "Finished reindexing"; good runs fail the batch fast because com.apple.spotlight.IndexAgent is
  not found), (b) go69: SIGSEGV on the dispatch manager thread inside `sys_workq_kernreturn` (darling-xnu
  `bsdthread/workq_kernreturn.c`), wild fault address, unrelated to the Cocotron changes. Neither is analysed yet.
- Workqueue crash detail (go69 and go76, 2 of the last ~8 Notes launches): SIGSEGV on the dispatch manager thread at the same two
  instruction sites inside `sys_workq_kernreturn`, reached from `_pthread_workqueue_addthreads` via a dispatch timer source, with a
  wild fault address (stack-looking, 0xffff7d.. / 0xfffebb..). The request path (`WQOPS_QUEUE_REQTHREADS`) reads `parked_thread`
  entries that live on the parked threads' stacks, so a stale list entry (a parked thread that left without being dequeued, or an
  entry linked twice) would give exactly this; the wait/wake code was read once and looked consistent, the cause is not found.
- NSNib keeps every object of every instantiation in `_allObjects` for the nib's lifetime (Cocotron `AppKit/nib.subproj/NSNib.m`).
  A table that makes cell views from a registered nib (`makeViewWithIdentifier:owner:`, one instantiation per new cell view) therefore
  never deallocates them. Instantiation now handles only the objects it decoded itself (constraints are installed and `awakeFromNib`
  sent once), but the array still grows; clearing it at the start of an instantiation would release objects an app may reach only
  through assign-style outlets, so it was left alone.
- NSFileCoordinator claims made through the system Foundation never return under Darling: Darling's filecoordinationd
  (`src/external/foundation/services/filecoordinationd/daemon.m`) logs "received invalid message and/or invalid message sequence" for
  every client message, because the client speaks an NSXPC-style protocol (keys replysig, root, proxynum, sequence) and the daemon only
  its own DaemonMessageType* protocol. Notes held an @synchronized lock inside such a claim, which hung quitting. Worked around in
  Cocotron by registering NSFileCoordinatorDoesNothing=YES (commit "keep NSFileCoordinator from waiting on a daemon that does not
  answer"); the real fix is a daemon that answers.
- Constraint changes: Darling Foundation's `-[NSLayoutConstraint setConstant:]` and `-setPriority:` only store the value. Cocotron
  overrides both in an AppKit category (`AppKit/NSLayoutConstraint.m`) so the owning view re-solves; the clean fix is for Foundation to
  notify its owner (`src/NSLayoutConstraint.m:176/179`) and the category to go. Known gaps: a constant changed during the solver's own
  pass marks only the owner, not the views above it (rare); the "unowned guide rejects a constraint" check in
  `appkit-constraint-layout` passes without the change (Foundation already raised); switching an installed constraint between required
  and optional priority is not rejected as the documentation says it should be.
- NSTreeController dealloc with content crashes at teardown (seen by tests/appkit-tree-controller-reselect.m, which ends with `_exit`
  to avoid it). NSTableView `_setSelectedRowIndexes:` forces row 0 into the selection when allowsEmptySelection is NO even with zero rows.
  NSArrayController `setSelectionIndexes:` has the same equal-value early return as NSTreeController had (not changed: no app seen
  depending on it).

## Found 2026-12-08 (agy-notes2 Salvage 5 review + macOS 26.1.0 probes; OPEN)
- `darling-foundation` `src/NSString.m:1612-1635` (`_getBlockStart:end:contentsEnd:forRange:stopAtLineSeparators:`): when scanning forward without stopping on a separator, `idx` increments to `len` and calls `[self characterAtIndex: len]` before re-checking `idx >= len` (raises `NSRangeException` on `NSCheapMutableString`, triggers `__CFAssertIndexIsInStringBounds` + 2-byte heap OOB read on Unicode `__NSCFString`). Also `__NSCFString` (`darling-corefoundation/NSString.m:241-244`) overrides `getLineStart:end:contentsEnd:forRange:` via `CFStringGetLineBounds`, but does not override `getParagraphStart:end:contentsEnd:forRange:`.
- `darling-cocotron` `AppKit/NSMutableAttributedString.m:199-231` (`setBaseWritingDirection:range:`): checks `end > [self length]` BEFORE `[self beginEditing]`, whereas macOS 26.1.0 (`p4-out.txt`) leaves `NSTextStorage` in editing mode after an out-of-bounds `NSRangeException` in both `applyFontTraits:range:` and `setBaseWritingDirection:range:`.
- `darling-cocotron` `AppKit/NSFontManager.m:278` (`fontWithFamily:`): still calls `[NSFontFamily fontFamilyWithName: familyName]`, inventing non-standard target families when called via `convertFont:toFamily:`.

