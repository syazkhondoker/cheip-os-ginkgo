#!/bin/sh
# Copy devices/xiaomi-ginkgo/kernel/*.patch into a pmaports kernel package
# and add them to its APKBUILD source list (default_prepare applies them).
# Usage: apply-kernel-patches.sh <pmaports-kernel-dir> <repo-dir>
set -eu
DST=$1
REPO=$2
PATCHES=$(cd "$REPO/devices/xiaomi-ginkgo/kernel" && ls *.patch)
for p in $PATCHES; do
	cp "$REPO/devices/xiaomi-ginkgo/kernel/$p" "$DST/"
done
python3 - "$DST/APKBUILD" "$PATCHES" <<'PY'
import re, sys
path, patches = sys.argv[1], sys.argv[2].split()
s = open(path).read()
m = re.search(r'source="(.*?)"', s, flags=re.S)
assert m, "no source= in APKBUILD"
body = m.group(1)
add = "".join("\t" + p + "\n" for p in patches if p not in body)
s = s[:m.start(1)] + body.rstrip("\n") + "\n" + add + '"' + s[m.end():]
s = re.sub(r'sha512sums="[^"]*"', 'sha512sums="SKIP"', s, flags=re.S)
open(path, 'w').write(s)
PY
