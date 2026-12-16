#!/usr/bin/env bash
# 01 — صور + تعليق صوتي → فيديو MP4
# الاستخدام: bash Video_Automation/templates/01_images_to_video.sh scenes/ voice.wav [out.mp4]
# إعدادات: WIDTH=1080 HEIGHT=1920 DUR=4   (DUR = ثواني كل صورة)
# ملاحظة: الصور بتترتب أبجديًا — سمّيها 01.png 02.png 03.png
set -euo pipefail

IMG_DIR="${1:-}"; AUDIO="${2:-}"; OUT="${3:-output/video.mp4}"
if [[ -z "$IMG_DIR" || -z "$AUDIO" ]]; then
  echo "الاستخدام: bash $0 <مجلد-الصور> <ملف-الصوت> [الخرج]" >&2
  exit 1
fi
[[ -d "$IMG_DIR" ]] || { echo "المجلد مش موجود: $IMG_DIR" >&2; exit 1; }
[[ -f "$AUDIO" ]] || { echo "الصوت مش موجود: $AUDIO" >&2; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "محتاج ffmpeg: sudo apt install ffmpeg" >&2; exit 1; }

WIDTH="${WIDTH:-1080}"; HEIGHT="${HEIGHT:-1920}"; DUR="${DUR:-4}"
mkdir -p "$(dirname "$OUT")"

LIST=$(mktemp)
trap 'rm -f "$LIST"' EXIT

COUNT=0
while IFS= read -r img; do
  printf "file '%s'\nduration %s\n" "$img" "$DUR" >> "$LIST"
  COUNT=$((COUNT+1))
done < <(find "$IMG_DIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) | sort)

if [[ "$COUNT" -eq 0 ]]; then
  echo "مفيش صور في $IMG_DIR (png/jpg/webp)" >&2
  exit 1
fi
# آخر صورة بتتكرر عشان concat demuxer يقرأ مدة آخر مشهد صح
LAST_IMG=$(find "$IMG_DIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) | sort | tail -1)
printf "file '%s'\n" "$LAST_IMG" >> "$LIST"

echo "بجمّع $COUNT مشهد في فيديو ${WIDTH}x${HEIGHT}..." >&2
ffmpeg -y -loglevel error \
  -f concat -safe 0 -i "$LIST" \
  -i "$AUDIO" \
  -vf "scale=${WIDTH}:${HEIGHT}:force_original_aspect_ratio=decrease,pad=${WIDTH}:${HEIGHT}:(ow-iw)/2:(oh-ih)/2:color=black,setsar=1,format=yuv420p" \
  -r 30 -c:v libx264 -preset medium -crf 20 \
  -c:a aac -b:a 192k -shortest -movflags +faststart \
  "$OUT"

DUR_OUT=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT")
echo "تم: $OUT (مدة الفيديو: ${DUR_OUT} ثانية)"
