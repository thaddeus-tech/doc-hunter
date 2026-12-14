#!/usr/bin/env bash
set -uo pipefail
CMD="${1:-help}"; A2="${2:-}"; A3="${3:-}"

case "$CMD" in
  doc2pdf)
    [ -f "$A2" ] || { echo "Usage: ./doc-hunter.sh doc2pdf <file.docx>"; exit 1; }
    python "$HOME/doc-hunter/doc2pdf.py" "$A2" ;;
  pdf2doc)
    [ -f "$A2" ] || { echo "Usage: ./doc-hunter.sh pdf2doc <file.pdf>"; exit 1; }
    python "$HOME/doc-hunter/pdf2doc.py" "$A2" ;;
  zip)
    [ -e "$A2" ] || { echo "Usage: ./doc-hunter.sh zip <file_or_folder> [out.zip]"; exit 1; }
    OUT="${A3:-$(basename "$A2").zip}"
    zip -r -q "$OUT" "$A2"; echo "✅ Created: $OUT" ;;
  unzip)
    [ -f "$A2" ] || { echo "Usage: ./doc-hunter.sh unzip <file.zip> [dest]"; exit 1; }
    DEST="${A3:-${A2%.zip}}"; mkdir -p "$DEST"
    unzip -q -o "$A2" -d "$DEST"; echo "✅ Extracted to: $DEST" ;;
  apkinfo)
    [ -f "$A2" ] || { echo "Usage: ./doc-hunter.sh apkinfo <file.apk>"; exit 1; }
    echo "📦 $(basename "$A2") ($(du -h "$A2" | cut -f1))"
    if command -v aapt >/dev/null 2>&1; then aapt dump badging "$A2" | head -n 12; else unzip -l "$A2" | head -n 15; fi ;;
  apk2xapk)
    [ -f "$A2" ] || { echo "Usage: ./doc-hunter.sh apk2xapk <file.apk>"; exit 1; }
    OUT="${A2%.apk}.xapk"; TMP=$(mktemp -d); PKG="unknown"; VC="1"; VN="1.0"; MIN="21"
    if command -v aapt >/dev/null 2>&1; then
      INFO=$(aapt dump badging "$A2" 2>/dev/null)
      PKG=$(echo "$INFO" | grep -oP "package: name='\K[^']+" | head -1 || echo unknown)
      VC=$(echo "$INFO" | grep -oP "versionCode='\K[^']+" | head -1 || echo 1)
      VN=$(echo "$INFO" | grep -oP "versionName='\K[^']+" | head -1 || echo 1.0)
      MIN=$(echo "$INFO" | grep -oP "sdkVersion:'\K[^']+" | head -1 || echo 21)
    fi
    cp "$A2" "$TMP/$(basename "$A2")"
    printf '{"xapk_version":2,"package_name":"%s","version_code":"%s","version_name":"%s","min_sdk_version":"%s","split_apks":[{"file":"%s","id":"base"}]}\n' \
      "$PKG" "$VC" "$VN" "$MIN" "$(basename "$A2")" > "$TMP/manifest.json"
    (cd "$TMP" && zip -r -q - .) > "$OUT"; rm -rf "$TMP"; echo "✅ Created: $OUT" ;;
  xapk2apk)
    [ -f "$A2" ] || { echo "Usage: ./doc-hunter.sh xapk2apk <file.xapk> [dest]"; exit 1; }
    DEST="${A3:-${A2%.xapk}_extracted}"; mkdir -p "$DEST"
    unzip -q -o "$A2" -d "$DEST"; echo "✅ Extracted to: $DEST"
    find "$DEST" -name "*.apk" | sed 's/^/  📱 /' ;;
  apkextract)
    [ -f "$A2" ] || { echo "Usage: ./doc-hunter.sh apkextract <file.apk> [dest]"; exit 1; }
    DEST="${A3:-${A2%.apk}_apk}"; mkdir -p "$DEST"
    unzip -q -o "$A2" -d "$DEST"; echo "✅ Extracted APK to: $DEST" ;;
  *) echo "Unknown extra command: $CMD"; exit 1 ;;
esac
