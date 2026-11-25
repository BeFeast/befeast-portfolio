#!/usr/bin/env bash
# Renders public/og.png (1200×630): paper background, BeFeast wordmark, tagline in Archivo.
# Requires rsvg-convert. Archivo is picked up from public/fonts via a throwaway fontconfig.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/fonts.conf" <<CONF
<?xml version="1.0"?><!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig><dir>$PWD/public/fonts</dir><dir>$1</dir><cachedir>$tmp/cache</cachedir></fontconfig>
CONF
paths=$(grep -o '<path[^>]*/>' public/brand/befeast-wordmark-colour.svg | tr -d '\n')
cat > "$tmp/og.svg" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630" viewBox="0 0 1200 630">
  <rect width="1200" height="630" fill="#F6F9FF"/>
  <g transform="translate(120 150) scale(1.15)">${paths}</g>
  <line x1="140" y1="372" x2="1060" y2="372" stroke="#DCE4F1" stroke-width="2"/>
  <text x="140" y="440" font-family="Archivo" font-weight="600" font-size="44" letter-spacing="-1.5" fill="#163065">Small studio. Real products.</text>
  <text x="140" y="490" font-family="Archivo" font-weight="500" font-size="22" fill="#73809A">portfolio.befeast.com</text>
</svg>
SVG
FONTCONFIG_FILE="$tmp/fonts.conf" rsvg-convert -w 1200 -h 630 "$tmp/og.svg" -o public/og.png
echo "wrote public/og.png ($(stat -c %s public/og.png) bytes)"
