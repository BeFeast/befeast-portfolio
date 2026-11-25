#!/usr/bin/env bash
# Prints an HTTP status table for every external link in dist/index.html.
# Usage: scripts/check-links.sh [dist/index.html]
set -euo pipefail
cd "$(dirname "$0")/.."
f="${1:-dist/index.html}"
printf '%-6s %s\n' CODE URL
grep -oE 'href="https?://[^"]+"' "$f" | sed -E 's/^href="//; s/"$//' | sort -u | while read -r u; do
  code=$(curl -sS -o /dev/null -L --max-time 20 -A 'Mozilla/5.0 (befeast-portfolio link check)' -w '%{http_code}' "$u" || echo ERR)
  printf '%-6s %s\n' "$code" "$u"
done
