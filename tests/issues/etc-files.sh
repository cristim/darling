# darling#1689: package scripts add their shell to /etc/shells. The files of /etc that are edited in place are the user's.
failures=0
for f in /etc/shells /etc/hosts; do
	before=$(wc -l < $f)
	if echo "# added by a test" >> $f && [ "$(tail -1 $f)" = "# added by a test" ] && [ $(wc -l < $f) -eq $((before + 1)) ] && [ $before -gt 0 ]; then
		echo "PASS $f: $before lines and the new one"
	else
		echo "FAIL $f"; ls -le $f; failures=$((failures + 1))
	fi
done
exit $failures
