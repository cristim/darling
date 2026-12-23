#!/bin/bash
# after: every host test on the merged branch; before: the changed tests on the sources before the change
cd cocotron; rc=0
for t in creation missing-row edge-tile g1-readers indexed scanline; do
  if out=$(sh tests/onyx2d-image-$t.sh 2>&1); then echo "ok after $t: $(tail -1 <<<"$out")"; else echo "FAILED after $t"; tail -30 <<<"$out"; rc=1; fi
done
cc -Wall -Wextra -fsanitize=address,undefined -o /tmp/plan tests/print-page-plan.c && /tmp/plan && echo "ok after plan" || { echo "FAILED after plan"; rc=1; }
bash tests/appkit-print-operation-nesting.sh && echo "ok after nesting" || { echo "FAILED after nesting"; rc=1; }
# mutations: each must make its test fail
mutate() { # name file sed-expression test-command
  cp "$2" /tmp/keep; sed -i "$3" "$2"
  if cmp -s "$2" /tmp/keep; then echo "FAILED mutation $1 changed nothing"; rc=1
  elif out=$(eval "$4" 2>&1); then echo "FAILED mutation $1 survived"; rc=1
  else echo "ok mutation $1 caught: $(grep -m1 -iE 'fail|line|error' <<<"$out")"; fi
  cp /tmp/keep "$2"
}
I=Onyx2D/O2Image.m; P=AppKit/NSPrintPagePlan.h; plan='cc -o /tmp/plan tests/print-page-plan.c && /tmp/plan'
mutate mask-zero $I 's/self->_isMask ? 0xFF : 0/0/' 'sh tests/onyx2d-image-missing-row.sh'
mutate image-ff $I 's/self->_isMask ? 0xFF : 0/0xFF/' 'sh tests/onyx2d-image-missing-row.sh'
mutate no-length-check $I 's/scanlineAtY(image, height - 1) == NULL/0/' 'sh tests/onyx2d-image-creation.sh'
mutate no-known-check $I 's/O2DataProviderKnowsLength(dataProvider) && //' 'sh tests/onyx2d-image-creation.sh'
mutate first-row-only $I 's/scanlineAtY(image, height - 1)/scanlineAtY(image, 0)/' 'sh tests/onyx2d-image-creation.sh'
mutate no-release $I '/== NULL) {$/{n;s/\[image release\];//}' 'sh tests/onyx2d-image-creation.sh'
mutate no-empty-stop $P 's/ && hasPage(context, span.first + count)//' "$plan"
mutate ignores-count $P 's/count < span.count && //' "timeout 20 bash -c '$plan'"
exit $rc
