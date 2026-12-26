#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -Wall -include objc/runtime.h more.m -framework Foundation -o more || exit 1
one() { echo "@ $*"; perl -e 'alarm 10; exec @ARGV' ./more "$@" 2>&1 | grep -v '^$' | head -8 | cut -c1-300; echo "status ${PIPESTATUS[0]}"; }
for n in nil "" 4155552671 +14155552671 14155552671 5551234 +442079460958 911 "(415) 555-2671" someone@example.com; do one phone "$n" us; done
one phone 4155552671 nil; one phone 4155552671 US; one phone 02079460958 gb; one phone +14155552671 gb; one phone "" nil
for s in 0 1 2 3 4 5; do one phone-style 4155552671 us $s; one phone-style +442079460958 us $s; done
one phone-filter 4155552671 us; one phone-filter 02079460958 gb
for n in nil "" 4155552671 +14155552671 +442079460958 +49301234567 5551234 +33142685300 011442079460958; do one guess "$n"; done
one live-type
for t in nil "" com.apple.live-photo com.apple.live-photo-bundle com.apple.private.live-photo-bundle com.apple.photo.livephoto public.jpeg; do one is-live "$t"; done
B=$(mktemp -d); mkdir -p "$B/a.photoslibrary" "$B/b.photoslibrary/database" "$B/plain" "$B/c.photolibrary" "$B/d.aplibrary" "$B/e.migratedphotolibrary" "$HOME/.Trash/t.photoslibrary"; touch "$B/b.photoslibrary/database/Photos.sqlite" "$B/f.photoslibrary" "$B/file.txt"
for p in nil "$B/a.photoslibrary" "$B/b.photoslibrary" "$B/plain" "$B/c.photolibrary" "$B/d.aplibrary" "$B/e.migratedphotolibrary" "$B/f.photoslibrary" "$B/file.txt" "$B/missing.photoslibrary"; do one PFIsPotentialPhotoLibraryAtURL "$p"; done
for p in nil "$B/a.photoslibrary" "$B/plain" "$HOME/.Trash/t.photoslibrary" "$HOME/.Trash/missing.photoslibrary"; do one PFIsLibraryURLInTrash "$p"; done
exit 0
