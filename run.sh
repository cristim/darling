#!/bin/bash
# how textutil behaves, from the outside
sw_vers; uname -m
d=$(mktemp -d); cd "$d"
r() { echo "\$ textutil $*"; textutil "$@" > o 2> e < /dev/null; echo "exit $?"; [ -s o ] && { echo "out:"; head -c 900 o | cat -v; echo; }; [ -s e ] && { echo "err:"; head -4 e | cut -c1-200; }; rm -f o e; }
f() { for x in "$@"; do [ -e "$x" ] && { echo "file $x: $(head -c 400 "$x" | cat -v)"; }; done; }
printf 'Hello caf\xc3\xa9\nsecond line\n' > a.txt; printf 'second file\n' > b.txt; printf 'Latin caf\xe9\n' > l1.txt; printf '\xff\xfeH\x00i\x00\n\x00' > u16.txt
printf '{\\rtf1\\ansi\\ansicpg1252{\\fonttbl{\\f0 Helvetica;}}{\\info{\\title My title}{\\author Some One}}\\f0\\fs24 Plain \\b bold\\b0  end\\par\nNext}' > c.rtf
printf '<html><head><title>T</title></head><body><p>One <b>two</b></p><p>caf&eacute;</p></body></html>' > d.html; cp c.rtf noext; cp a.txt README; mkdir sub
echo "## arguments"; r; r -help | head -3; r -bogus a.txt; r a.txt; r -convert; r -convert txt; r -convert bogus a.txt; r -info; r -convert txt missing.rtf; r -info missing.rtf; r -convert txt sub
echo "## info"; r -info a.txt; r -info c.rtf; r -info d.html; r -info a.txt c.rtf; r -info noext; r -info l1.txt; r -info u16.txt
echo "## convert"; r -convert txt c.rtf; f c.txt; r -convert txt d.html; f d.txt; r -convert txt noext; f noext.txt; r -convert rtf a.txt; f a.rtf; r -convert txt a.txt; f a.txt
r -convert txt c.rtf missing.rtf d.html; r -convert txt -stdout c.rtf; r -convert txt -stdout c.rtf d.html; r -convert txt -output x.out c.rtf; f x.out; r -convert txt -output y.out c.rtf d.html; f y.out; r -convert txt -extension foo c.rtf; f c.foo; r -convert txt -extension .bar c.rtf; ls; r -convert txt -output nodir/x c.rtf
r -convert txt -encoding UTF-16 -stdout a.txt; r -convert txt -encoding iso-8859-1 -stdout a.txt; r -convert txt -encoding bogus -stdout a.txt; r -convert txt -encoding US-ASCII -stdout a.txt; r -convert txt -encoding 4 -stdout a.txt; r -convert txt -inputencoding iso-8859-1 -stdout l1.txt; r -convert txt -stdout l1.txt; r -convert txt -stdout u16.txt; r -convert txt -format html -stdout a.txt; r -convert txt -format txt -stdout d.html; r -convert txt -format bogus -stdout d.html
r -convert rtf -stdout a.txt; r -convert rtf -font Times -fontsize 10 -stdout a.txt; r -convert rtfd c.rtf; ls -R c.rtfd; r -convert rtfd -stdout c.rtf; r -convert rtfd -output z.rtfd c.rtf; ls z.rtfd; r -convert txt -output fromd.txt c.rtfd; f fromd.txt; r -convert html -stdout b.txt | head -30
r -convert rtf -title NewT -author Me -stdout b.txt; r -convert rtf -strip -stdout c.rtf; r -strip c.rtf
echo "## stdin"; printf 'from stdin\n' > in; for a in "-convert rtf" "-convert txt -stdout" "-convert txt -output s.out" "-info"; do echo "\$ textutil -stdin $a"; textutil -stdin $a < in 2>&1 | head -c 500 | cat -v; echo "exit ${PIPESTATUS[0]}"; done; f s.out; ls; echo "\$ -stdin rtf"; textutil -stdin -convert txt -stdout < c.rtf | cat -v
echo "## cat"; mkdir k; cp a.txt b.txt c.rtf k; cd k; r -cat txt a.txt b.txt c.rtf; ls; f out.txt; r -cat txt -output j.txt a.txt b.txt; f j.txt; r -cat txt -stdout a.txt missing b.txt; r -cat rtf a.txt b.txt; ls; r -cat txt a.txt; ls; r -cat txt; r -cat txt -convert rtf a.txt; r -info -convert txt a.txt; cp a.txt ./-x.txt; r -convert txt -stdout -- -x.txt; r -convert txt a.txt -stdout; r -convert TXT -stdout a.txt; chmod 000 b.txt; r -convert txt -stdout b.txt
