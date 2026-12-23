#!/bin/sh
# shows what the trust service and securityd logged
ps ax 2>/dev/null | grep -E 'trustd|securityd|secd' | grep -v grep
for f in /var/log/system.log /private/var/log/asl.log; do [ -r "$f" ] && { echo "== $f"; grep -iE 'trustd|securityd|crash|abort|corecrypto' "$f" | tail -n 80; }; done
syslog 2>/dev/null | grep -iE 'trustd|securityd|crash|abort' | tail -n 80
ls -la /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null
exit 0
