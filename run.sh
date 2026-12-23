sw_vers -productVersion
printf 'x\n' > a.txt; textutil -convert rtfd -output r.rtfd a.txt; ls r.rtfd; textutil -info r.rtfd; echo "exit $?"; echo abc | textutil -info -stdin; echo "exit $?"
textutil -convert txt -output o.txt missing.txt a.txt; echo "exit $?"; ls
