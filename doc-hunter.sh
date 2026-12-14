#!/usr/bin/env bash
set -uo pipefail

CMD="${1:-help}"
A2="${2:-}"
A3="${3:-}"

case "$CMD" in
  doc2pdf|pdf2doc|zip|unzip|apk2xapk|xapk2apk|apkinfo|apkextract)
    bash "$HOME/doc-hunter/doc-hunter-extra.sh" "$@"
    exit $?
    ;;
esac

DIR="${A2:-$HOME/storage/shared/Documents}"
[ -d "$DIR" ] || DIR="$HOME"

case "$CMD" in
  list)
    find "$DIR" -maxdepth 4 -type f \( -iname '*.pdf' -o -iname '*.txt' -o -iname '*.md' -o -iname '*.doc*' -o -iname '*.csv' -o -iname '*.json' -o -iname '*.xls*' \) -printf '%TY-%Tm-%Td %10s  %p\n' 2>/dev/null | sort -r | head -n 200
    ;;
  search)
    [ -n "$A2" ] || { echo "Usage: ./doc-hunter.sh search <word> [folder]"; exit 1; }
    KW="$A2"; DIR="${A3:-$HOME/storage/shared/Documents}"; [ -d "$DIR" ] || DIR="$HOME"
    grep -rIl --include='*.txt' --include='*.md' --include='*.csv' --include='*.json' -i -- "$KW" "$DIR" 2>/dev/null | while read -r f; do
      echo "📄 $f"; grep -i -n -- "$KW" "$f" | head -n 3 | sed 's/^/   /'
    done
    if command -v pdftotext >/dev/null 2>&1; then
      find "$DIR" -iname '*.pdf' -type f 2>/dev/null | while read -r pdf; do
        pdftotext "$pdf" - 2>/dev/null | grep -qi -- "$KW" && echo "📕 $pdf"
      done
    fi
    ;;
  stats)
    find "$DIR" -type f 2>/dev/null | sed 's/.*\.//' | tr '[:upper:]' '[:lower:]' | sort | uniq -c | sort -rn | head -n 15
    du -sh "$DIR" 2>/dev/null
    ;;
  dedupe)
    TMP=$(mktemp)
    find "$DIR" -type f -size +100k -exec sha256sum {} + 2>/dev/null | sort > "$TMP"
    awk '{print $1}' "$TMP" | uniq -d > "${TMP}.d"
    if [ -s "${TMP}.d" ]; then
      while read -r h; do grep "^$h" "$TMP" | awk '{$1=""; print $0}'; done < "${TMP}.d"
    else echo "✅ No duplicates"; fi
    rm -f "$TMP" "${TMP}.d"
    ;;
  help|*)
    cat << 'H'
📚 doc-hunter
  list [folder]
  search <word> [folder]
  stats [folder]
  dedupe [folder]
  doc2pdf <file.docx>
  pdf2doc <file.pdf>
  zip <file_or_folder> [out.zip]
  unzip <file.zip> [dest]
  apkinfo <file.apk>
  apk2xapk <file.apk>
  xapk2apk <file.xapk>
  apkextract <file.apk>
H
    ;;
esac
