#!/usr/bin/env bash
# 06 — الخط الكامل: موضوع → فيديو نهائي بترجمة محروقة
# الاستخدام: bash Video_Automation/templates/06_full_pipeline.sh "موضوع الفيديو" project/scenes
# المتطلبات: Ollama + Piper + faster-whisper + ffmpeg
# بيتوقف عند أي خطوة ناقصة ويقول لك السبب — مش بيكمّل بملفات ناقصة.
set -euo pipefail

TOPIC="${1:-}"; SCENES="${2:-}"
if [[ -z "$TOPIC" || -z "$SCENES" ]]; then
  echo "الاستخدام: bash $0 \"موضوع الفيديو\" <مجلد-المشاهد>" >&2
  exit 1
fi
[[ -d "$SCENES" ]] || { echo "مجلد المشاهد مش موجود: $SCENES" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PROJECT="project"
mkdir -p "$PROJECT" output

step() { printf '\n=== %s ===\n' "$1"; }

step "١/٦ بريف وسكريبت"
bash "$ROOT/Scripts/templates/01_idea_to_brief.sh" "$TOPIC" > "$PROJECT/brief.md"
echo "البريف جاهز: $PROJECT/brief.md — راجعه قبل ما تكمّل."
read -r -p "تحب تكمّل؟ (y/n) " GO
[[ "$GO" == "y" ]] || { echo "وقفت. عدّل البريف وبعدين شغّل الأمر تاني."; exit 0; }

# ناخد قسم السكريبت من البريف
awk '/^## السكريبت/{flag=1; next} /^## /{flag=0} flag' "$PROJECT/brief.md" > "$PROJECT/script.txt"
if [[ ! -s "$PROJECT/script.txt" ]]; then
  echo "مفيش قسم '## السكريبت' في البريف — استخدم الملف كله كسكريبت."
  cp "$PROJECT/brief.md" "$PROJECT/script.txt"
fi

step "٢/٦ تعليق صوتي"
bash "$ROOT/Audio/templates/01_tts_piper.sh" "$PROJECT/script.txt" "$PROJECT/voice.wav"

step "٣/٦ تنضيف الصوت"
bash "$ROOT/Audio/templates/03_clean_voice.sh" "$PROJECT/voice.wav" "$PROJECT/voice_clean.wav"

step "٤/٦ ترجمة متزامنة"
bash "$ROOT/Audio/templates/02_transcribe.sh" "$PROJECT/voice_clean.wav" ar
echo "راجع $PROJECT/voice_clean.srt وصحّح أي كلمة غلط قبل الحرق."

step "٥/٦ تجميع المشاهد"
bash "$ROOT/Video_Automation/templates/01_images_to_video.sh" "$SCENES" "$PROJECT/voice_clean.wav" output/slideshow.mp4

step "٦/٦ حرق الترجمة"
bash "$ROOT/Video_Automation/templates/02_burn_subs.sh" output/slideshow.mp4 "$PROJECT/voice_clean.srt" output/final.mp4

echo
echo "الفيديو النهائي: output/final.mp4"
