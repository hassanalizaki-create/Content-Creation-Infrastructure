#!/usr/bin/env bash
# فحص سريع: إيه المتسطّب وإيه الناقص — من غير ما ينزّل أي حاجة
set -uo pipefail

ok=0; missing=0
line() { printf '  %-38s %s\n' "$1" "$2"; }

echo "أدوات سطر الأوامر:"
for c in ffmpeg ffprobe ollama magick convert piper rembg auto-editor demucs deepFilter; do
  if command -v "$c" >/dev/null 2>&1; then line "$c" "✅ $(command -v "$c")"; ok=$((ok+1))
  else line "$c" "— مش موجود"; missing=$((missing+1)); fi
done

echo
echo "حزم بايثون:"
for m in faster_whisper whisperx piper rembg moviepy trafilatura markitdown argostranslate srt PIL cv2 numpy; do
  if python3 -c "import $m" >/dev/null 2>&1; then line "$m" "✅"; ok=$((ok+1))
  else line "$m" "— مش موجود"; missing=$((missing+1)); fi
done

echo
echo "الخلاصة: $ok موجود، $missing ناقص."
echo "أوامر التسطيب في SETUP.md — ومش لازم كل حاجة تكون موجودة، كل قالب بيقول لك إيه اللي ناقصه."
