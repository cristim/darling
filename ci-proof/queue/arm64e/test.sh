. "$(dirname "$0")/../common.sh"
head_is 3fdb4eb10
SDK=$T/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk
X=(-I "$INC" -I "$I/include" -I "$I/private-include" -idirafter "/usr/include/$(uname -m)-linux-gnu")
python3 -B "$W/tests/arm64e-elf-callbacks.py" "$SDK" "${X[@]}" >"$OUT/head.log" 2>&1
r=$?; echo "head rc=$r (want 0)"; tail -40 "$OUT/head.log" | cut -c1-300; [ $r = 0 ] || fail "head"
M=$OUT/mut; mkdir -p "$M"
git -C "$W" archive HEAD Onyx2D CoreGraphics CoreText AppKit QuartzCore OpenGL CoreData tests/arm64e-elf-callbacks.py | tar x -C "$M"
sed -i 's/if (setjmp(\*png_set_longjmp_fn(png_ptr, ELFCALLS_STRIP(longjmp), sizeof(jmp_buf))))/if (setjmp(png_jmpbuf(png_ptr)))/' "$M/Onyx2D/O2Encoder_PNG.m"
[ "$(grep -c 'setjmp(png_jmpbuf(png_ptr))' "$M/Onyx2D/O2Encoder_PNG.m")" = 1 ] || fail "mutation not applied"
python3 -B "$M/tests/arm64e-elf-callbacks.py" "$SDK" "${X[@]}" >"$OUT/mut.log" 2>&1
r=$?; echo "mutation rc=$r (want 1)"; grep '^FAIL' "$OUT/mut.log" | cut -c1-200
[ $r = 1 ] && grep -q 'O2PNGEncoderWriteImage: longjmp is not stripped' "$OUT/mut.log" || fail "mutation not caught"
verdict
