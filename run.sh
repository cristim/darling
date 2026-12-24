sw_vers -productVersion
clang -w -framework Cocoa -framework CoreServices -o t t.m && ./t | grep -vE "^(pid|willF|didF|openF|file)"; echo "exit ${PIPESTATUS[0]}"
