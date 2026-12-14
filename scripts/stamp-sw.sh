#!/usr/bin/env bash
# Rewrites the cache version in sw.js to a hash of every precached file plus
# the service worker itself, so any content change yields a new worker and
# makes already-installed clients update.
set -euo pipefail
cd "$(dirname "$0")/.."

files=(index.html manifest.webmanifest icon-180.png icon-192.png icon-512.png maskable.png)
placeholder="$(grep -o "cacheName=cachePrefix+'[0-9a-f]*'" sw.js | head -n1)"
[ -n "$placeholder" ] || { echo "cache version line not found in sw.js" >&2; exit 1; }

# Hash the worker with the version blanked so the result is stable across runs.
version="$( { cat "${files[@]}"; sed "s/${placeholder//\//\\/}/cacheName=cachePrefix+''/" sw.js; } | shasum -a 256 | cut -c1-16)"
tmp="$(mktemp)"
sed "s/cacheName=cachePrefix+'[0-9a-f]*'/cacheName=cachePrefix+'${version}'/" sw.js > "$tmp"
cat "$tmp" > sw.js
rm -f "$tmp"
echo "sw.js cache version: ${version}"
