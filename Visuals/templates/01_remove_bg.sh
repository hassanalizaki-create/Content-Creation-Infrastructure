#!/usr/bin/env bash
# 01 — إزالة الخلفية من مجلد صور (rembg)
# الاستخدام: bash Visuals/templates/01_remove_bg.sh images/ output/
# موديل خفيف: MODEL=u2netp (أسرع) | افتراضي: u2net (أدق)
set -euo pipefail

IN_DIR="${1:-}"; OUT_DIR="${2:-}"
if [[ -z "$IN_DIR" || -z "$OUT_DIR" ]]; then
  echo "الاستخدام: bash $0 <مجلد-الصور> <مجلد-الخرج>" >&2
  exit 1
fi
[[ -d "$IN_DIR" ]] || { echo "المجلد مش موجود: $IN_DIR" >&2; exit 1; }
command -v rembg >/dev/null 2>&1 || { echo "محتاج rembg: pip install rembg" >&2; exit 1; }

MODEL="${MODEL:-u2net}"
mkdir -p "$OUT_DIR"

echo "بشيل الخلفية من صور $IN_DIR (موديل: $MODEL)..." >&2
rembg p -m "$MODEL" "$IN_DIR" "$OUT_DIR"

COUNT=$(find "$OUT_DIR" -type f -name '*.png' | wc -l | tr -d ' ')
echo "تم: $COUNT صورة PNG بخلفية شفافة في $OUT_DIR"
