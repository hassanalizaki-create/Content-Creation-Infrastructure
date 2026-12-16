#!/usr/bin/env bash
# 03 — تكبير صورة ٤ أضعاف
# الاستخدام: bash Visuals/templates/03_upscale_4x.sh in.png [out.png]
# لو عندك realesrgan-ncnn-vulkan أو upscayl-cli بيستخدمهم (تكبير بالذكاء الاصطناعي)،
# وإلا بيرجع لتكبير ImageMagick التقليدي (أسرع، جودة أقل في التفاصيل).
set -euo pipefail

IN="${1:-}"; OUT="${2:-}"
if [[ -z "$IN" ]]; then
  echo "الاستخدام: bash $0 <صورة> [خرج]" >&2
  exit 1
fi
[[ -f "$IN" ]] || { echo "الصورة مش موجودة: $IN" >&2; exit 1; }
[[ -z "$OUT" ]] && OUT="${IN%.*}_4x.png"

BIN=""
for c in realesrgan-ncnn-vulkan upscayl-cli; do
  if command -v "$c" >/dev/null 2>&1; then BIN="$c"; break; fi
done

if [[ -n "$BIN" ]]; then
  echo "بستخدم $BIN (تكبير بالذكاء الاصطناعي)..." >&2
  if [[ "$BIN" == "realesrgan-ncnn-vulkan" ]]; then
    "$BIN" -i "$IN" -o "$OUT" -n realesrgan-x4plus -s 4
  else
    "$BIN" --input "$IN" --output "$OUT" --scale 4
  fi
else
  echo "مفيش أداة تكبير بالـAI — هستخدم ImageMagick (تكبير تقليدي)." >&2
  echo "لو عايز جودة أعلى: نزّل Upscayl من https://github.com/upscayl/upscayl" >&2
  if command -v magick >/dev/null 2>&1; then IM="magick"; else IM="convert"; fi
  "$IM" "$IN" -filter Lanczos -resize 400% -unsharp 0x1+0.8+0 "$OUT"
fi

echo "تم: $OUT"
