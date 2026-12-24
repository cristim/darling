sw_vers -productVersion; uname -m; ls -l /usr/bin/lockf; cd "$(mktemp -d)"
r() { echo "\$ $*"; "$@" > out 2>&1 < /dev/null; s=$?; head -4 out; echo "= $s"; }
exec 8> lock
r lockf -t 0 8
r lockf -t 0 8
echo "- another open of the locked file"
exec 9> lock
r lockf -t 0 9
r lockf -s -t 0 9
r lockf -t 1 9
r flock -n 9
echo "- a subshell of the holder"; (r lockf -t 0 8)
echo "- after the holder closes"; exec 8>&-
r lockf -t 0 9
r lockf 9
exec 9>&-
echo "- options and bad arguments"; exec 8> lock 7< lock
r lockf -k -t 0 8; r lockf -n -t 0 8; r lockf -w -t 0 8; r lockf -p -t 0 8; r lockf -t 0 77; r lockf -t 0 abc; r lockf -t 0 8x; r lockf -t 0 -- -1; r lockf -t 0 99999999999; r lockf -t 0 ''; r lockf -t 0 08; r lockf -t 0 0x8; r lockf; r lockf -t 0
exec 8>&-; r lockf -t 0 7
echo "- a pipe"; echo | r lockf -t 0 0
sh -c 'echo x | (lockf -t 0 0; echo "= $?")' 2>&1
echo "- waiting"; exec 8> l2; lockf -t 0 8; (exec 9> l2; s=$SECONDS; r lockf -t 5 9; echo "waited $((SECONDS - s > 0))") & sleep 2; exec 8>&-; wait
echo "- file form"; r lockf -t 0 f1 echo held; r ls f1; r lockf -k f1 echo held; r ls f1
