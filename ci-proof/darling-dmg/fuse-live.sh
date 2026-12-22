#!/usr/bin/env bash
# usage: fuse-live.sh <darling-dmg binary> <directory>: mounts a test image, opens the refused file, reads the other.
bin=$1 o=$2
mnt=$o/mnt
mkdir -p "$mnt"
mountpoint -q "$mnt" && { echo "$mnt is already mounted, not touching it"; exit 1; }
python3 -I "$(dirname "$0")/mkiso.py" "$o/live.iso"
"$bin" "$o/live.iso" "$mnt" -f > "$o/fuse.log" 2>&1 &
pid=$!
for _ in $(seq 50); do mountpoint -q "$mnt" && break; sleep 0.1; done
if ! mountpoint -q "$mnt"; then
	echo "not mounted:"; cat "$o/fuse.log"; kill "$pid" 2>/dev/null; exit 1
fi
echo "bad:  $(timeout 10 cat "$mnt/bad" 2>&1)"
echo "good: $(timeout 10 cat "$mnt/good" 2>&1)"
fusermount -u "$mnt"
wait "$pid"
