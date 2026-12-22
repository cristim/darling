. "$(dirname "$0")/../common.sh"
. "$q/x11/expect.sh"
head_is d53bcb9cd844f31a57f2b21f5690fd605e769a2f
export TMPDIR=$OUT
S=$q/x11
expect pass "modmap test, after" "$W/tests/x11-modifier-map.sh"
python3 -I "$S/oldmap.py" "$W" "$OUT/old" || fail "old mapping"
expect fail "modmap test, before (base functions)" "$OUT/old/tests/x11-modifier-map.sh"
mutate() {
	local d=$OUT/mut
	rm -rf "$d"; mkdir -p "$d/tests" "$d/CoreGraphics/X11.backend"
	cp "$W"/tests/x11-modifier-map.{c,sh} "$d/tests/"
	python3 -I "$q/replace.py" "$W/CoreGraphics/X11.backend/X11ModifierMap.h" "$d/CoreGraphics/X11.backend/X11ModifierMap.h" "$2" "$3" || { fail "$1: not applied"; return; }
	expect fail "mutation: $1" "$d/tests/x11-modifier-map.sh"
}
mutate "ignore the key's own bits" 'map->keyMask[keycode] != 0)' '0)'
mutate "Super before AltGr" '(found & X11ModifierThirdLevel))' '(found & X11ModifierThirdLevel) && !(found & X11ModifierOption))'
mutate "other held keys forgotten" '(others & mask)' '0'
mutate "held key not found" '*mask = held->mask[keycode];
    return True;' '*mask = held->mask[keycode];
    return False;'
mutate "no usual meaning" 'map->meaning[bit] = usual[bit];' 'map->meaning[bit] = 0;'
mutate "Caps_Lock toggles whatever the bit" ' && (mask & LockMask) != 0' ''
mutate "Caps_Lock never toggles" 'return symbol == XK_Caps_Lock && (mask & LockMask) != 0;' 'return False;'
mutate "lock key flips all its bits" 'state ^ (mask & LockMask)' 'state ^ mask'
mutate "second column unread" 'symbol = lookup(context, keycode, 1);' 'symbol = NoSymbol;'
mutate "Num Lock unknown" 'case XK_Num_Lock: return X11ModifierNumLock;' ''
mutate "no fallback bit" 'return 1u << bit;' 'return 0;'
mutate "Mode_switch unknown" 'case XK_Mode_switch:' ''
# the new test against the header of the previous version of the change
mkdir -p "$OUT/prev/tests" "$OUT/prev/CoreGraphics/X11.backend"
cp "$W"/tests/x11-modifier-map.{c,sh} "$OUT/prev/tests/"
cp "$S/X11ModifierMap.prev.h" "$OUT/prev/CoreGraphics/X11.backend/X11ModifierMap.h"
expect fail "modmap test on the previous header" "$OUT/prev/tests/x11-modifier-map.sh"
verdict
