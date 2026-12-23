#!/bin/bash
# Copyright (C) 2026 Lubos Dolezel
#
# textutil: options, output names, messages and exit codes.
failures=0
work=$(mktemp -d) && cd "$work" || exit 1
trap 'cd / && rm -rf "$work"' EXIT

check() { # <what> <expected> <got>
	if [ "$2" = "$3" ]; then
		echo "PASS: $1"
	else
		printf 'FAIL: %s\n  expected: %q\n  got:      %q\n' "$1" "$2" "$3"
		failures=$((failures + 1))
	fi
}
run() { # sets out, err and code
	out=$(textutil "$@" 2> err < /dev/null; echo "code $?")
	code=${out##*code } out=${out%code *} err=$(grep -E '^(Error|Invalid|No|Multiple) ' err | head -1)
}

printf 'Hello caf\xc3\xa9\nsecond line\n' > a.txt
printf 'second file\n' > b.txt
printf '\xff\xfeH\x00i\x00' > utf16.txt
printf '{\\rtf1\\ansi{\\fonttbl{\\f0 Helvetica;}}\\f0\\fs24 Plain \\b bold\\b0  end\\par\nNext}' > c.rtf
printf '<html><body><p>One <b>two</b></p></body></html>' > d.html
cp c.rtf noext

run -convert txt c.rtf
check "rtf to txt" "Plain bold end
Next code 0" "$(cat c.txt) code $code"
run -convert txt noext
check "RTF without an extension" "Plain bold end" "$(head -1 noext.txt)"
run -convert txt -stdout d.html
check "html to standard output" "One two code 0" "$(echo $out) code $code"
run -convert rtf a.txt
check "txt to rtf" "{\\rtf1 code 0" "$(head -c 6 a.rtf) code $code"
run -convert txt -output back.txt a.rtf
check "txt to rtf and back" "$(cat a.txt)" "$(cat back.txt)"
printf 'if (a) { b; } C:\\dir\n' > code.txt
run -convert rtf code.txt
run -convert txt -output code2.txt code.rtf
check "braces, backslash and semicolon" "$(cat code.txt)" "$(cat code2.txt)"
sed "s/Helvetica/No Such Font/" c.rtf > font.rtf
out=$(env -u DISPLAY -u WAYLAND_DISPLAY textutil -convert txt -stdout font.rtf 2> /dev/null; echo "code $?")
check "a missing font, without a display" "Plain bold end Next code 0" "$(echo ${out/code/ code})"
run -convert rtfd c.rtf
check "rtf to rtfd" "TXT.rtf" "$(ls c.rtfd)"
run -convert txt -output fromd.txt c.rtfd
check "rtfd to txt" "$(cat c.txt)" "$(cat fromd.txt)"
run -convert txt -stdout utf16.txt
check "UTF-16 with a byte order mark" "Hi" "$(echo $out)"

run -convert txt -output first.txt c.rtf d.html
check "-output is for the first file" "Plain bold end/One two" "$(head -1 first.txt)/$(head -1 d.txt)"
run -convert txt -extension .foo c.rtf
check "-extension" "c..foo" "$(ls | grep foo)"
run -cat txt a.txt b.txt c.rtf
check "-cat" "$(cat a.txt b.txt c.txt)" "$(cat out.txt)"
run -convert TXT -stdout -- b.txt
check "format in upper case, --" "second file" "$(echo $out)"
run -convert txt -encoding iso-8859-1 -output latin1.txt a.txt
check "-encoding" "$(printf 'Hello caf\xe9\n' | od -An -tx1)" "$(head -1 latin1.txt | od -An -tx1)"
run -convert txt -encoding UTF-16 -output u16.txt a.txt
check "UTF-16 output has a byte order mark" "ff fe 48 00" "$(echo $(head -c 4 u16.txt | od -An -tx1))"
run -convert txt -inputencoding iso-8859-1 -output utf8.txt latin1.txt
check "-inputencoding" "$(cat a.txt)" "$(cat utf8.txt)"
check "-stdin" "from stdin" "$(echo from stdin | textutil -stdin -convert txt -stdout)"

run -info a.txt
check "-info" "File:  a.txt
  Type:  plain text
  Size:  24 bytes
  Length:  23 characters
  Contents:  Hello café..." "${out%$'\n'}"

touch empty.txt
run -info empty.txt
check "-info, an empty file" "File:  empty.txt
  Type:  plain text
  Size:  0 bytes
  Length:  0 characters" "${out%$'\n'}"
run -convert txt -encoding 4abc -stdout a.txt
check "-encoding with a number" "Hello café second line" "$(echo $out)"

run
check "no command" "0" "$code"
run -convert txt missing.txt b.txt
check "a missing file" "Error reading missing.txt. code 0" "${err%%.  *}. code $code"
run -convert txt -output none.txt missing.txt b.txt
check "a missing first file takes -output" "no output, second file" "$([ -e none.txt ] || echo no output), $(cat b.txt)"
mkdir folder
run -convert txt folder
check "a folder" "Error reading folder. code 0" "${err%%.  *}. code $code"
run -convert txt -output nowhere/x.txt a.txt
check "a missing output folder" "Error writing nowhere/x.txt. code 1" "${err%%.  *}. code $code"
run -cat txt -output none.txt b.txt missing.txt
check "a missing file with -cat" "code 1, no output" "code $code, $([ -e none.txt ] || echo no output)"
run -convert txt
check "no files" "No input files specified. code 1" "$err code $code"
run -convert bogus a.txt
check "unknown format" "Invalid output format. code 1" "$err code $code"
run -convert txt -encoding bogus a.txt
check "unknown encoding" "Invalid output encoding. code 1" "$err code $code"
run -convert txt -encoding US-ASCII -stdout a.txt
check "a character the encoding lacks" "Error writing to stdout. code 1" "${err%%.  *}. code $code"
run -info -convert txt a.txt
check "two commands" "Multiple commands specified. code 1" "$err code $code"
run -convert rtfd -stdout c.rtf
check "rtfd to standard output" "1" "$code"

[ $failures = 0 ] && echo PASSED
exit $((failures != 0))
