#!/usr/bin/env bash
# Stamp the app before hashing the offline cache, including manual re-runs.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GITHUB_SHA:?}" "${GITHUB_RUN_NUMBER:?}" "${GITHUB_RUN_ATTEMPT:?}"
version="v${GITHUB_RUN_NUMBER}.${GITHUB_RUN_ATTEMPT}"
grep -q '<span id="version">' index.html
sed -i -E "s|(<span id=\"version\">)[^<]*|\1${version}|" index.html
mkdir -p info
cat >info/version.txt <<EOF
GreenCorner Beat
部署时间：$(TZ=Asia/Shanghai date '+%Y-%m-%d %H:%M:%S %:z')
版本号：${version} (${GITHUB_SHA:0:12})
EOF

# Keep the text readable without JS. Revalidate separately on return visits
# because GitHub Pages can serve a cached index.html after a deployment.
cat >info/index.html <<EOF
<!doctype html>
<html lang="zh-CN">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>GreenCorner Beat · 部署信息</title>
<pre id="info">$(cat info/version.txt)</pre>
<script>
async function refreshVersion() {
  if (document.hidden) return;
  try {
    const response = await fetch('./version.txt?t=' + Date.now(), {cache: 'no-store'});
    if (response.ok) document.getElementById('info').textContent = await response.text();
  } catch {
    // Leave the embedded deployment details in place when offline.
  }
}
window.addEventListener('pageshow', refreshVersion);
window.addEventListener('online', refreshVersion);
document.addEventListener('visibilitychange', refreshVersion);
setInterval(refreshVersion, 60000);
</script>
</html>
EOF
