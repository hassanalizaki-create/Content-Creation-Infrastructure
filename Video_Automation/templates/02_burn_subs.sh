#!/usr/bin/env bash
# 02 — حرق الترجمة على الفيديو (FFmpeg + libass)
# الاستخدام: bash Video_Automation/templates/02_burn_subs.sh in.mp4 ar.srt [out.mp4]
# الخط: FONT_NAME="Noto Naskh Arabic" (لينكس) | "Arial" أو "Traditional Arabic" (ويندوز)
# مهم: خط عربي كامل، وإلا الحروف هتطلع مربعات. Noto Naskh Arabic متجرّب وسليم.
# مقاس الخط: FONT_SIZE=22
set -euo pipefail

IN="${1:-}"; SRT="${2:-}"; OUT="${3:-}"
if [[ -z "$IN" || -z "$SRT" ]]; then
  echo "الاستخدام: bash $0 <فيديو> <ملف.srt> [الخرج]" >&2
  exit 1
fi
[[ -f "$IN" ]] || { echo "الفيديو مش موجود: $IN" >&2; exit 1; }
[[ -f "$SRT" ]] || { echo "ملف الترجمة مش موجود: $SRT" >&2; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "محتاج ffmpeg: sudo apt install ffmpeg" >&2; exit 1; }

[[ -z "$OUT" ]] && OUT="$(dirname "$IN")/$(basename "${IN%.*}")_sub.mp4"
FONT_NAME="${FONT_NAME:-Noto Naskh Arabic}"
FONT_SIZE="${FONT_SIZE:-22}"
mkdir -p "$(dirname "$OUT")"

# مسار الترجمة بيتحط بين علامات اقتباس واحدة جوه فلتر ffmpeg — من غير مسافات غريبة في اسم الملف
SRT_ABS="$(cd "$(dirname "$SRT")" && pwd)/$(basename "$SRT")"

echo "بحرق الترجمة بخط $FONT_NAME..." >&2
ffmpeg -y -loglevel error -i "$IN" \
  -vf "subtitles='${SRT_ABS}':force_style='FontName=${FONT_NAME},FontSize=${FONT_SIZE},PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,BorderStyle=1,Outline=2,Shadow=0,Alignment=2,MarginV=60'" \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
  -c:a copy -movflags +faststart "$OUT"

echo "تم: $OUT"
