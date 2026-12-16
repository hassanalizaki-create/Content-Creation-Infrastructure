#!/usr/bin/env bash
# 03 — تنضيف الصوت: إزالة ضوضاء + مستوى صوت ثابت
# الاستخدام: bash Audio/templates/03_clean_voice.sh in.wav out.wav
# خيارات:
#   bash Audio/templates/03_clean_voice.sh in.wav out.wav --deep   (DeepFilterNet لو متسطّب — أقوى في الضوضاء)
#   LUFS=-14 bash ...                                              (مستوى أعلى للمنصات)
set -euo pipefail

IN="${1:-}"; OUT="${2:-}"; MODE="${3:-}"
if [[ -z "$IN" || -z "$OUT" ]]; then
  echo "الاستخدام: bash $0 <دخل> <خرج> [--deep]" >&2
  exit 1
fi
[[ -f "$IN" ]] || { echo "الملف مش موجود: $IN" >&2; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "محتاج ffmpeg: sudo apt install ffmpeg" >&2; exit 1; }

LUFS="${LUFS:--16}"
mkdir -p "$(dirname "$OUT")"
SRC="$IN"
TMP=""
cleanup() { [[ -n "$TMP" && -f "$TMP" ]] && rm -f "$TMP"; }
trap cleanup EXIT

if [[ "$MODE" == "--deep" ]]; then
  if command -v deepFilter >/dev/null 2>&1; then
    TMPDIR_DF=$(mktemp -d)
    echo "بشغّل DeepFilterNet..." >&2
    deepFilter "$IN" -o "$TMPDIR_DF" >/dev/null 2>&1 || echo "تنبيه: DeepFilterNet فشل، هنكمل بـ FFmpeg بس" >&2
    CAND=$(find "$TMPDIR_DF" -name '*_DeepFilterNet3.wav' -o -name '*.wav' | head -1)
    if [[ -n "${CAND:-}" ]]; then SRC="$CAND"; TMP="$CAND"; fi
  else
    echo "تنبيه: deepFilter مش متسطّب (pip install deepfilternet) — هنكمل بـ FFmpeg بس" >&2
  fi
fi

# highpass يشيل دمدمة الميكروفون، lowpass يشيل الهس، afftdn يشيل الضوضاء الثابتة، loudnorm يثبّت المستوى
ffmpeg -y -loglevel error -i "$SRC" -vn \
  -af "highpass=f=80,lowpass=f=12000,afftdn=nf=-25,loudnorm=I=${LUFS}:TP=-1.5:LRA=11" \
  -ar 48000 -ac 1 "$OUT"

echo "تم: $OUT (مستوى ${LUFS} LUFS، مونو 48kHz)"
