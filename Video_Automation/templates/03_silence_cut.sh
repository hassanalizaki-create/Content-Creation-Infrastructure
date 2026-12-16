#!/usr/bin/env bash
# 03 — قص السكتات والأجزاء الساكنة تلقائيًا
# الاستخدام: bash Video_Automation/templates/03_silence_cut.sh raw.mp4 [out.mp4]
# إعدادات: NOISE=-35dB  MINDUR=0.6  PAD=0.15
set -euo pipefail

IN="${1:-}"; OUT="${2:-}"
if [[ -z "$IN" ]]; then
  echo "الاستخدام: bash $0 <فيديو> [الخرج]" >&2
  exit 1
fi
[[ -f "$IN" ]] || { echo "الفيديو مش موجود: $IN" >&2; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "محتاج ffmpeg" >&2; exit 1; }
[[ -z "$OUT" ]] && OUT="$(dirname "$IN")/$(basename "${IN%.*}")_cut.mp4"

NOISE="${NOISE:--35dB}"; MINDUR="${MINDUR:-0.6}"; PAD="${PAD:-0.15}"
export NOISE MINDUR PAD

# ١) نلاقي فترات السكوت
echo "بدوّر على السكتات..." >&2
LOG=$(mktemp); trap 'rm -f "$LOG"' EXIT
ffmpeg -hide_banner -i "$IN" -af "silencedetect=noise=${NOISE}:d=${MINDUR}" -f null - 2> "$LOG" || true

# ٢) نبني فلتر القص من الفترات
FILTER=$(python3 - "$IN" "$LOG" <<'PY'
import os, re, subprocess, sys

path, log = sys.argv[1], sys.argv[2]
noise, mindur, pad = os.environ["NOISE"], float(os.environ["MINDUR"]), float(os.environ["PAD"])

dur = float(subprocess.check_output([
    "ffprobe", "-v", "error", "-show_entries", "format=duration",
    "-of", "default=nw=1:nk=1", path]).decode().strip())

text = open(log, encoding="utf-8", errors="ignore").read()
starts = [float(x) for x in re.findall(r"silence_start: ([0-9.]+)", text)]
ends   = [float(x) for x in re.findall(r"silence_end: ([0-9.]+)", text)]
if len(ends) < len(starts):
    ends.append(dur)

silences = [(s, e) for s, e in zip(starts, ends) if e - s >= mindur]
if not silences:
    print("NONE")
    sys.exit(0)

keep, cursor = [], 0.0
for s, e in silences:
    a, b = cursor, max(cursor, s + pad)
    if b - a > 0.05:
        keep.append((a, b))
    cursor = min(dur, e - pad)
if dur - cursor > 0.05:
    keep.append((cursor, dur))
if not keep:
    print("NONE")
    sys.exit(0)

expr = "+".join(f"between(t,{a:.3f},{b:.3f})" for a, b in keep)
print(f"select='{expr}',setpts=N/FRAME_RATE/TB|aselect='{expr}',asetpts=N/SR/TB")
print(f"{sum(b-a for a,b in keep):.2f}", file=sys.stderr)
PY
)

if [[ "$FILTER" == "NONE" || -z "$FILTER" ]]; then
  echo "مفيش سكتات كفاية للقص — بنسخ الملف زي ما هو."
  cp "$IN" "$OUT"
  exit 0
fi

VF="${FILTER%%|*}"; AF="${FILTER##*|}"
echo "بقص..." >&2
ffmpeg -y -loglevel error -i "$IN" \
  -filter_complex "[0:v]${VF}[v];[0:a]${AF}[a]" \
  -map "[v]" -map "[a]" \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -c:a aac -b:a 192k \
  -movflags +faststart "$OUT"

echo "تم: $OUT"
