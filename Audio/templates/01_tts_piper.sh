#!/usr/bin/env bash
# 01 — نص → تعليق صوتي (Piper محلي، مجاني، من غير إنترنت بعد تنزيل الصوت)
# الاستخدام: bash Audio/templates/01_tts_piper.sh script.txt output/voice.wav
# الصوت: افتراضي عربي ar_JO-kareem-medium — غيّره بـ PIPER_VOICE=/path/to/voice.onnx
# سرعة الكلام: LENGTH_SCALE=1.1 (أبطأ) أو 0.9 (أسرع)
set -euo pipefail

IN="${1:-}"; OUT="${2:-}"
if [[ -z "$IN" || -z "$OUT" ]]; then
  echo "الاستخدام: bash $0 <ملف-النص.txt> <الخرج.wav>" >&2
  exit 1
fi
[[ -f "$IN" ]] || { echo "ملف النص مش موجود: $IN" >&2; exit 1; }
[[ -s "$IN" ]] || { echo "ملف النص فاضي: $IN" >&2; exit 1; }

VOICE="${PIPER_VOICE:-$HOME/.local/share/piper-voices/ar_JO-kareem-medium.onnx}"
LENGTH_SCALE="${LENGTH_SCALE:-1.0}"

if ! command -v piper >/dev/null 2>&1; then
  echo "Piper مش متسطّب: pip install piper-tts" >&2
  exit 1
fi
if [[ ! -f "$VOICE" ]]; then
  cat >&2 <<MSG
ملف الصوت مش موجود: $VOICE
نزّل ar_JO-kareem-medium.onnx و ar_JO-kareem-medium.onnx.json من صفحة rhasspy/piper-voices
(مجلد ar/ar_JO/kareem/medium) وحطهم في: ~/.local/share/piper-voices/
أو حدّد صوت تاني: PIPER_VOICE=/path/to/voice.onnx bash $0 ...
MSG
  exit 1
fi

mkdir -p "$(dirname "$OUT")"
TMP_WAV="$OUT"
TMP_CLEAN=0
if [[ "$OUT" != *.wav ]]; then TMP_WAV="$(mktemp -u /tmp/tts_XXXXXX.wav)"; TMP_CLEAN=1; fi

piper --model "$VOICE" --length-scale "$LENGTH_SCALE" --input-file "$IN" --output-file "$TMP_WAV"

if [[ "$TMP_CLEAN" == "1" ]]; then
  if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "انتجت WAV في $TMP_WAV — سطّب ffmpeg لو عايز تحويل لصيغة تانية" >&2
    exit 1
  fi
  ffmpeg -y -loglevel error -i "$TMP_WAV" "$OUT"
  rm -f "$TMP_WAV"
fi

DUR=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT" 2>/dev/null || echo "?")
echo "تم: $OUT (مدة الصوت: ${DUR} ثانية)"
