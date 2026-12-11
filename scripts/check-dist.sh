#!/usr/bin/env bash
# Fails if the built site references LAN or internal hosts.
# Allowed *.oklabs.uk hosts are the products that are public through Cloudflare.
set -euo pipefail
cd "$(dirname "$0")/.."
[ -d dist ] || { echo "dist/ missing — run npm run build first" >&2; exit 2; }
allow='^(karaoke|sonereli|scribe)[.]oklabs[.]uk$'
files=(--include='*.html' --include='*.xml' --include='*.txt')
fail=0
if grep -rEin '\b(10[.][0-9]+|172[.](1[6-9]|2[0-9]|3[01])|192[.]168)[.][0-9]+[.][0-9]+\b|[.](lan|local|internal)\b|localhost:[0-9]+' dist "${files[@]}"; then
  echo "FAIL: internal host found in dist/" >&2; fail=1
fi
if grep -rEioh '[a-z0-9.-]*oklabs[.]uk\b' dist "${files[@]}" | grep -Eiv "$allow"; then
  echo "FAIL: non-allowlisted oklabs.uk host in dist/" >&2; fail=1
fi
if grep -rEn '<script' dist --include='*.html'; then
  echo "FAIL: client script found in dist/ (site is meant to ship no JS)" >&2; fail=1
fi
[ $fail -eq 0 ] && echo "check-dist: OK (no internal hosts, no client JS)"
exit $fail
