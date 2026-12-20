# Follow-up: stacked UIKit branches carry the wrong selectors

Checked 2026-10-09 in messages-20261008/uikit-next with
`git grep -nE 'isFixed\b|isFlexible\b' <branch> -- src/frameworks/UIKit`.
Fix commit: c429d2953 on fix/uikit-1-spacing-selectors (tip of pr/uikit-1-layout c6379730a + 1).

## Affected branches (7 hits each, identical in the three files below)

pr/uikit-1-layout (the PR1 base), pr/uikit-2-geometry, pr/uikit-3-context,
pr/uikit-4-item, pr/uikit-5-color, pr/uikit-7-image, pr/uikit-8-bitmap,
pr/uikit-9-scene, pr/uikit-10-responder, feat/uikit-next (contains PR1, 13
commits on top), feature/uikit-scene-configuration, backup/uikit-prefix-scrub,
backup/uikit-chain-unscrubbed, backup/uikit-with-native-proof.
(uikit-6 is not present as a remote branch here.)

Files, same lines everywhere:
- include/UIKit/UICollectionViewCompositionalLayout.h:37-38 (properties)
- src/UICollectionViewCompositionalLayout.m:122-123 (getters)
- tests/layout-values.m:33,34,38 (assertions)
No other file in any of these branches references the old names.

## Recipe

Preferred: after PR1 is updated with c429d2953, rebase the stack onto it, bottom to top:

    git rebase --onto fix/uikit-1-spacing-selectors pr/uikit-1-layout pr/uikit-2-geometry
    # then each next branch onto the rewritten previous one, ending with feat/uikit-next

Expected conflicts (trial merge-tree against pr/uikit-2-geometry, -10-responder and
feat/uikit-next): only src/frameworks/UIKit/README.md and
tests/build-layout-values.py (later PRs edit the same hunks as the --arch change
and the README paragraph). The header, the .m and tests/layout-values.m apply
cleanly. Resolve by keeping both sides: later branches' additions plus
`--arch`/`target` in the script, and the README selector note.

Minimal alternative if the stack cannot be rebased: on each branch run

    sed -i 's/\bisFixed\b/isFixedSpacing/; s/\bisFlexible\b/isFlexibleSpacing/' \
      src/frameworks/UIKit/include/UIKit/UICollectionViewCompositionalLayout.h \
      src/frameworks/UIKit/src/UICollectionViewCompositionalLayout.m
    sed -i 's/\.isFixed\b/.isFixedSpacing/g; s/\.isFlexible\b/.isFlexibleSpacing/g' \
      src/frameworks/UIKit/tests/layout-values.m

then verify `git grep -nE 'isFixed\b|isFlexible\b'` is empty. Do not use `\bisFixed\b`
alone on header lines if a branch has added an unrelated `isFixed...` symbol; none does today.

Backup/native-proof branches should be fixed only if they are meant to be pushed.
Re-check every selector in PR2-10 against the ObjC DocC names (navigatorTitle in
developer.apple.com/tutorials/data/documentation/uikit/<class>.json), as the reviewer asked.
