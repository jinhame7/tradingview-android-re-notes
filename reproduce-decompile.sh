#!/usr/bin/env bash
# Regenerate the jadx decompiled tree locally from your own copy of the APK bundle.
# Needs: JDK 17+, jadx 1.5.2 on PATH (https://github.com/skylot/jadx/releases), unzip.
set -euo pipefail
APKM="${1:?usage: reproduce-decompile.sh <tradingview.apkm>}"
mkdir -p bundle dex jadx-dex
unzip -o -q "$APKM" -d bundle
unzip -o -q bundle/base.apk 'classes*.dex' -d dex
for d in dex/classes*.dex; do
  n=$(basename "$d" .dex)
  echo "=== $n"
  jadx --no-res --threads-count 4 -d "jadx-dex/$n" "$d" || true  # jadx exits 1 when some classes have errors
  echo "$n files: $(find "jadx-dex/$n" -name '*.java' | wc -l)"
done
echo "Done. Total Java files: $(find jadx-dex -name '*.java' | wc -l)"
