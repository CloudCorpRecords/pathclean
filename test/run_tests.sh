#!/usr/bin/env bash
set -u; export LC_ALL=C; cd "$(dirname "$0")/.." || exit 1
T=./pathclean; fail=0; count=0
pass(){ count=$((count+1)); echo "PASS $1"; }
bad(){ count=$((count+1)); echo "FAIL $1"; fail=1; }
has(){ if printf '%s\n' "$2" | grep -qF "$3"; then pass "$1"; else bad "$1"; fi; }
got=$("$T" --no-check '/usr/bin:/usr/bin/::relative/bin:/opt/x:~/bin:/')
exp='cleaned: /usr/bin:/opt/x:/
kept: 3
dropped: 4
entries:
  keep: /usr/bin
  drop duplicate: /usr/bin/
  drop empty (means current directory): (empty)
  drop relative: relative/bin
  keep: /opt/x
  drop relative (unexpanded tilde): ~/bin
  keep: /'
[ "$got" = "$exp" ] && pass "exact no-check report" || { bad "exact no-check report"; printf '%s\n' "$got"; }
tmp=$(mktemp -d); mkdir "$tmp/a" "$tmp/b"
r=$("$T" "$tmp/a:$tmp/missing:$tmp/b:$tmp/a")
has "existing kept in order" "$r" "cleaned: $tmp/a:$tmp/b"
has "missing dropped" "$r" "drop missing: $tmp/missing"
has "file is not a directory" "$("$T" "$tmp/a:/etc/hosts")" "drop missing: /etc/hosts"
rm -rf "$tmp"
has "keep-relative" "$("$T" --no-check --keep-relative 'rel:/x')" "cleaned: rel:/x"
has "dot is relative" "$("$T" --no-check '.:/x')" "drop relative: ."
has "empty list" "$("$T" --no-check '')" "kept: 0"
has "trailing slash dedupe" "$("$T" --no-check '/a///:/a')" "kept: 1"
has "order preserved" "$("$T" --no-check '/z:/a:/m')" "cleaned: /z:/a:/m"
has "defaults to PATH" "$(PATH=/only/this /bin/bash "$T" --no-check)" "cleaned: /only/this"
"$T" --nope 2>/dev/null; [ $? -eq 2 ] && pass "unknown option exits 2" || bad "unknown option exits 2"
out=$(printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"path_clean","arguments":{"list":"/a:/a:rel","check":false}}}' | "$T" mcp)
has "mcp initialize" "$out" '"name":"pathclean"'
has "mcp tools/list" "$out" '"name":"path_clean"'
has "mcp tools/call" "$out" 'cleaned: /a'
has "mcp verdict" "$out" 'drop duplicate'
echo "$count checks"
[ "$fail" = 0 ] && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"; exit "$fail"
