. "$(dirname "$0")/../common.sh"
. "$q/x11/expect.sh"
. "$q/x11/xserver.sh"
head_is 91b8393bec9ad62de13601c736d68a95d145e10f
export TMPDIR=$OUT
expect pass "modmap test, after" "$W/tests/x11-hotkey-modmap.sh"
python3 -I "$q/x11/hk-oldmap.py" "$W" "$OUT/hkold" || fail "old functions"
expect fail "modmap test, before (base functions)" "$OUT/hkold/tests/x11-hotkey-modmap.sh"
mutate() {
	local d=$OUT/hkmut
	rm -rf "$d"; mkdir -p "$d/tests" "$d/CoreGraphics/X11.backend"
	cp "$W"/tests/x11-hotkey-modmap.{c,sh} "$d/tests/"
	cp "$W/CoreGraphics/X11.backend/X11ModifierMap.h" "$d/CoreGraphics/X11.backend/"
	python3 -I "$q/replace.py" "$W/CoreGraphics/X11.backend/X11HotKey.h" "$d/CoreGraphics/X11.backend/X11HotKey.h" "$2" "$3" || { fail "$1: not applied"; return; }
	expect fail "mutation: $1" "$d/tests/x11-hotkey-modmap.sh"
}
mutate "one mask only" 'masks[count++] = (unsigned char) mask;' '{ masks[0] = (unsigned char) mask; count = 1; }'
mutate "other bits grabbed too" '(mask & ~relevant) == 0 && ' ''
mutate "empty mask when unmapped" 'return count;' 'if (count == 0) masks[count++] = 0; return count;'
mutate "bits without a key grabbed" 'relevant |= driven & (1u << bit);' 'relevant |= 1u << bit;'
mutate "Num Lock not a lock" '(X11ModifierCapsLock | X11ModifierNumLock)' 'X11ModifierCapsLock'
mutate "shared bit ignored" '
				&& !(map->meaning[bit] & X11HotKeyRelevantModifiers))' ')'
mutate "lock bits take part in matching" '(X11ModifiersForState(map, eventState) & X11HotKeyRelevantModifiers) == modifiers' 'X11ModifiersForState(map, eventState) == modifiers'
grab() {
	cc -Wall -Wextra "$W/tests/x11-hotkey-grab.c" -lX11 -lpthread -o "$OUT/grab" || return 1
	start_x 1280x720x24 || { echo "FAIL: Xvfb did not start"; return 1; }
	local out r
	out=$(DISPLAY=$own timeout 60 "$OUT/grab" 2>&1); r=$?
	echo "$out"
	grep -q '^SKIP' <<< "$out" && r=1
	stop_x
	return $r
}
expect pass "grab test on a private Xvfb" grab
keymap() {
	local out r; out=$(bash "$W/tests/x11-keymap-change.sh" 2>&1); r=$?
	echo "$out"
	[ $r = 0 ] && grep -q '^PASS: x11 keymap change' <<< "$out"
}
expect pass "keymap change test (private Xvfb)" keymap
# without the new grabs on a keymap change, that test must fail
rm -rf "$OUT/hkmut"; mkdir -p "$OUT/hkmut/tests" "$OUT/hkmut/CoreGraphics/X11.backend"
cp "$W"/tests/x11-keymap-change.{c,sh} "$OUT/hkmut/tests/"
python3 -I "$q/replace.py" "$W/CoreGraphics/X11.backend/CGSConnectionX11.m" "$OUT/hkmut/CoreGraphics/X11.backend/CGSConnectionX11.m" '		[self _updateHotKeyGrabs];
	}
}' '	}
}' || fail "no-regrab mutation not applied"
noregrab() { bash "$OUT/hkmut/tests/x11-keymap-change.sh"; }
expect fail "mutation: no new grabs on a keymap change" noregrab
verdict
