#!/usr/bin/env bash
# 02 — صورة → كل مقاسات المنصات مرة واحدة (ImageMagick)
# الاستخدام: bash Visuals/templates/02_thumbnail_export.sh cover.png [مجلد-الخرج]
set -euo pipefail

IN="${1:-}"; OUT_DIR="${2:-}"
if [[ -z "$IN" ]]; then
  echo "الاستخدام: bash $0 <صورة> [مجلد-الخرج]" >&2
  exit 1
fi
[[ -f "$IN" ]] || { echo "الصورة مش موجودة: $IN" >&2; exit 1; }

if command -v magick >/dev/null 2>&1; then IM="magick"
elif command -v convert >/dev/null 2>&1; then IM="convert"
else echo "محتاج ImageMagick: sudo apt install imagemagick" >&2; exit 1; fi

[[ -z "$OUT_DIR" ]] && OUT_DIR="$(dirname "$IN")"
mkdir -p "$OUT_DIR"
STEM="$(basename "${IN%.*}")"

export_one() {  # $1=اسم  $2=عرض  $3=ارتفاع
  "$IM" "$IN" -auto-orient \
    -resize "${2}x${3}^" -gravity center -extent "${2}x${3}" \
    -strip -quality 90 "$OUT_DIR/${STEM}_$1.png"
  echo "  $OUT_DIR/${STEM}_$1.png  ($2x$3)"
}

echo "بصدّر المقاسات:"
export_one "16x9"   1920 1080
export_one "9x16"   1080 1920
export_one "1x1"    1080 1080
export_one "thumb"  1280  720
echo "تم."
