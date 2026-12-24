sw_vers -productVersion
clang -w -o p p.c && perl -e "alarm 20; exec @ARGV" ./p; echo "exit $?"
