#!/usr/bin/env bash
# 04 — فصل الكلام عن الموسيقى (Demucs)
# الاستخدام: bash Audio/templates/04_separate_music.sh song.mp3
# المخرج: separated/htdemucs/<اسم-الملف>/vocals.wav و other.wav
set -euo pipefail

IN="${1:-}"
if [[ -z "$IN" ]]; then
  echo "الاستخدام: bash $0 <ملف-صوت-أو-فيديو>" >&2
  exit 1
fi
[[ -f "$IN" ]] || { echo "الملف مش موجود: $IN" >&2; exit 1; }

if ! command -v demucs >/dev/null 2>&1 && ! python3 -c "import demucs" >/dev/null 2>&1; then
  echo "محتاج Demucs: pip install demucs" >&2
  exit 1
fi

echo "بفصل... (بياخد وقت على CPU، عادي)" >&2
if command -v demucs >/dev/null 2>&1; then
  demucs --two-stems=vocals "$IN"
else
  python3 -m demucs --two-stems=vocals "$IN"
fi

STEM="$(basename "${IN%.*}")"
echo
echo "المسارات جاهزة في: separated/htdemucs/$STEM/"
echo "  vocals.wav = الكلام"
echo "  other.wav  = الموسيقى والخلفية"
