# URLSession TLS limits and HTTP authentication against loopback servers: before, after, mutations.
. "$(dirname "$0")/../common.sh"
head_is 064d22a
O=$OUT; export TMPDIR=$O
T=$W/src/URL/NSURLSessionTLS.c; A=$W/src/URL/NSURLSessionHTTPAuth.c; U=$W/src/URL/NSURLSessionUploadStream.c
I=$W/private_include/CFNetwork
rc=0
for n in valid:IP:127.0.0.1 wronghost:DNS:test.invalid; do
  name=${n%%:*}
  openssl req -x509 -newkey rsa:2048 -nodes -days 3 -subj "/CN=$name" -addext "subjectAltName=${n#*:}" \
    -keyout "$O/$name.key" -out "$O/$name.pem" 2>/dev/null || exit 1
done
pids=()
serve() { python3 -I "$W/tests/urlsession-test-server.py" "$@" 2>>"$O/server.log" & pids+=($!); }
trap 'kill "${pids[@]}" 2>/dev/null' EXIT
serve 8801 "$O/valid.pem" "$O/valid.key" 1.2
serve 8802 "$O/valid.pem" "$O/valid.key" 1.3
serve 8803 "$O/wronghost.pem" "$O/wronghost.key"
serve 8804
serve 8805
sleep 2
tls() { gcc -O2 -Wall -I"$I" "$W/tests/nsurlsession-tls-versions.c" "$1" -lcurl -o "$O/$2" 2>"$O/$2.build" || return 200
  timeout 60 "$O/$2" "$O/valid.pem" "$O/wronghost.pem" 8801 8802 8803 >"$O/$2.log" 2>&1; }
auth() { gcc -O2 -Wall -I"$I" "$W/tests/nsurlsession-http-auth.c" "$1" "$U" -lcurl -o "$O/$2" 2>"$O/$2.build" || return 200
  timeout 90 "$O/$2" 8804 8805 >"$O/$2.log" 2>&1; }
R=$OUT/curl764
# Darling's libcurl for the host.
if [ ! -f "$R/lib/.libs/libcurl.a" ]; then
  mkdir -p "$R" && (cd "$R" && CFLAGS="-O1 -w -std=gnu99 -fpermissive" "$C/configure" --disable-shared --without-ssl --without-librtmp --without-zlib --without-brotli --without-nghttp2 --without-libidn2 --without-libpsl \
    --disable-ldap --disable-ftp --disable-file --disable-dict --disable-telnet --disable-tftp --disable-pop3 --disable-imap --disable-smtp --disable-gopher --disable-rtsp --disable-smb --disable-manual >configure.log 2>&1 && make -C lib -j4 >make.log 2>&1) ||
    { echo "libcurl 7.64.1 build failed"; tail -5 "$R/configure.log"; tail -20 "$R/make.log"; exit 1; }
fi
auth764() { gcc -O2 -w -DCURL_STATICLIB -I"$R/include" -I"$C/include" -I"$I" "$W/tests/nsurlsession-http-auth.c" "$1" "$U" "$R/lib/.libs/libcurl.a" -lpthread -o "$O/$2" 2>"$O/$2.build" || return 200
  timeout 90 "$O/$2" 8804 8805 >"$O/$2.log" 2>&1; }
report() { echo "== $1 exit=$2"; cat "$O/$1.build" 2>/dev/null | head -12; grep -v '^$' "$O/$1.log" | head -25; }
# Before: no version limit is applied and no credential is sent.
sed '/uint16_t minimum = /,/return setopt(easy, CURLOPT_SSLVERSION, value);/c\    return CURLE_OK;' "$T" >"$O/tls-before.c"
sed '/^int _NSURLSessionAuthApply/,/^}/{/^{/a\    return 0;
}' "$A" >"$O/auth-before.c"
tls "$O/tls-before.c" tls-before; r=$?; report tls-before $r; [ $r = 1 ] || rc=1
auth "$O/auth-before.c" auth-before; r=$?; report auth-before $r; [ $r = 1 ] || rc=1
tls "$T" tls-after; r=$?; report tls-after $r; [ $r = 0 ] || rc=1
auth "$A" auth-after; r=$?; report auth-after $r; [ $r = 0 ] || rc=1
auth764 "$A" auth764; r=$?; report auth764 $r; [ $r = 0 ] || rc=1
# The stream body test of #46, after the merge.
S=$W/tests/nsurlsession-upload-stream.c
gcc -O2 -w -I"$I" "$S" "$U" -lcurl -o "$O/stream" 2>"$O/stream.build" && timeout 90 "$O/stream" http://127.0.0.1:8804 >"$O/stream.log" 2>&1; r=$?; report stream $r; [ $r = 0 ] || rc=1
gcc -O2 -w -DCURL_STATICLIB -I"$R/include" -I"$C/include" -I"$I" "$S" "$U" "$R/lib/.libs/libcurl.a" -lpthread -o "$O/stream764" 2>"$O/stream764.build" && timeout 90 "$O/stream764" http://127.0.0.1:8804 >"$O/stream764.log" 2>&1; r=$?; report stream764 $r; [ $r = 0 ] || rc=1
mutate() { # runner source name sed-expression
  sed "$4" "$2" >"$O/m.c"
  if cmp -s "$2" "$O/m.c"; then echo "mutation $3: NOT APPLIED"; rc=1; return; fi
  $1 "$O/m.c" "m-$3"; r=$?
  if [ $r = 0 ]; then echo "mutation $3: SURVIVED"; rc=1
  elif [ $r = 200 ]; then echo "mutation $3: BUILD ERROR"; rc=1
  else echo "mutation $3: caught ($r): $(grep -m2 -E 'FAIL|failures' "$O/m-$3.log" | tr '\n' ';')"; fi
}
mutate tls "$T" peer-off 's/CURLOPT_SSL_VERIFYPEER, 1L/CURLOPT_SSL_VERIFYPEER, 0L/'
mutate tls "$T" host-off 's/CURLOPT_SSL_VERIFYHOST, 2L/CURLOPT_SSL_VERIFYHOST, 0L/'
mutate tls "$T" min-lowered 's/value = CURL_SSLVERSION_TLSv1_3;/value = CURL_SSLVERSION_TLSv1_2;/'
mutate tls "$T" lower-minimum 's/versions.minimum > versions.legacyMinimum ?/versions.minimum < versions.legacyMinimum ?/'
mutate tls "$T" unknown-minimum-ignored 's/minimum > 0x0304)/minimum > 0xffff)/'
mutate tls "$T" maximum-13-named 's/if (maximum == 0x0303)/if (maximum == 0x0304) value |= CURL_SSLVERSION_MAX_TLSv1_3; else if (maximum == 0x0303)/'
mutate tls "$T" higher-maximum 's/versions.legacyMaximum < maximum))/versions.legacyMaximum > maximum))/'
mutate tls "$T" maximum-dropped 's/value |= CURL_SSLVERSION_MAX_TLSv1_2;/value |= 0;/'
mutate tls "$T" old-maximum-allowed 's/maximum < 0x0301)/maximum < 0x0001)/'
mutate tls "$T" securetransport-allowed 's/session->backend == CURLSSLBACKEND_SECURETRANSPORT)/0)/'
mutate tls "$T" legacy-maximum-ignored 's/versions.legacyMaximum == _NSURLSessionTLSUnsupported)/0)/'
mutate tls "$T" refusal-too-broad 's/ \&\& minimumOf(versions) == 0x0304;/;/'
mutate auth "$A" second-digest 's/if (\*digestSeen)$/if (0)/'
mutate auth "$A" any-scheme 's/strcasecmp(asked.scheme, target.scheme) != 0 ||/0 ||/'
mutate auth "$A" any-host 's/strcasecmp(asked.host, target.host) != 0 ||/0 ||/'
mutate auth "$A" any-port 's/asked.port != target.port)/0)/'
mutate auth "$A" colon-user 's/method == _NSURLSessionAuthBasic \&\& \*p == .:./0/'
mutate auth "$A" control-user 's/(unsigned char)\*p < . . || \*p == 0x7f ||/0 ||/'
mutate auth "$A" digest-as-basic 's/(long)CURLAUTH_DIGEST :/(long)CURLAUTH_BASIC :/'
mutate auth "$A" basic-first 's/challenges\[index - 1\].method < pending->method/challenges[index - 1].method > pending->method/'
mutate auth "$A" no-nonce-needed 's/\&\& !pending->nonce))/\&\& 0))/'
mutate auth "$A" any-algorithm 's/pending.usable \&= strcasecmp(text, "MD5") == 0 ||/pending.usable \&= 1 ||/'
mutate auth "$A" long-realm 's/pending.usable \&= fits;/;/'
mutate auth "$A" no-token68 's/p = end;$/;/'
mutate auth "$A" duplicates 's/strcmp(challenges\[index\].realm, pending->realm) == 0)/0)/'
mutate auth "$A" no-digest-round 's/if (!\*expected || status != 401)/if (1)/'
mutate auth "$A" proxy-as-digest 's/status != 401)/status < 400)/'
mutate auth "$A" round-repeats 's/\*expected = 0;/;/'
verdict
