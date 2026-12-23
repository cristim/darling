#!/bin/bash
cd cocotron; rc=0; t=tests/onyx2d-image-destination-no-encoder-host.sh; D=Onyx2D/O2ImageDestination.m
bash $t && echo "ok after" || { echo "FAILED after"; rc=1; }
git show HEAD~3:$D > /tmp/old.m; cp $D /tmp/new.m
try() { if out=$(timeout 60 bash $t 2>&1); then echo "FAILED $1 not caught"; rc=1; else echo "ok $1 caught: $(grep -m1 -E 'FAIL|ERROR|error' <<<"$out")"; fi; }
cp /tmp/old.m $D; try before; cp /tmp/new.m $D
mutate() { sed -i "$2" $D; cmp -s $D /tmp/new.m && { echo "FAILED $1 changed nothing"; rc=1; } || try "$1"; cp /tmp/new.m $D; }
mutate no-null-type 's/if (fileTypeForUTI(type) == O2ImageFileUnknown)/if (0)/'
mutate no-image-flag 's/ && self->_hasImage;/;/'
mutate png-ignores-flag 's/written = written && !/written = !/'
mutate switch-on-written 's/switch (self->_encoder != NULL ? /switch (written ? /'
mutate add-null-guard 's/if (self == NULL || image == NULL)/if (image == NULL)/'
mutate null-image 's/if (self == NULL || image == NULL)/if (self == NULL)/'
exit $rc
