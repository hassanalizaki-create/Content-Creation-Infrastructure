#!/usr/bin/env bash
# 02 — صوت/فيديو → ترجمة SRT + نص TXT
# الاستخدام: bash Audio/templates/02_transcribe.sh voice.wav
#            bash Audio/templates/02_transcribe.sh video.mp4 en
# مخرجات: <اسم-الملف>.srt و <اسم-الملف>.txt جنب الملف الأصلي
# الموديل: WHISPER_MODEL=small|medium|large-v3   (افتراضي: small)
set -euo pipefail

IN="${1:-}"; LANG_CODE="${2:-ar}"
if [[ -z "$IN" ]]; then
  echo "الاستخدام: bash $0 <ملف-صوت-أو-فيديو> [كود-اللغة=ar]" >&2
  exit 1
fi
[[ -f "$IN" ]] || { echo "الملف مش موجود: $IN" >&2; exit 1; }

export WHISPER_IN="$IN" WHISPER_LANG="$LANG_CODE" WHISPER_MODEL="${WHISPER_MODEL:-small}"

python3 - <<'PY'
import os, sys
try:
    from faster_whisper import WhisperModel
except ImportError:
    sys.exit("محتاج faster-whisper: pip install faster-whisper")

path = os.environ["WHISPER_IN"]
lang = os.environ["WHISPER_LANG"]
name = os.environ["WHISPER_MODEL"]

def ts(sec):
    ms = int(round(sec * 1000))
    h, ms = divmod(ms, 3600000)
    m, ms = divmod(ms, 60000)
    s, ms = divmod(ms, 1000)
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"

print(f"بنفرّغ: {path}  (موديل: {name}، لغة: {lang})", file=sys.stderr)
model = WhisperModel(name, device="cpu", compute_type="int8")
segments, info = model.transcribe(path, language=lang, beam_size=5, vad_filter=True)

base = os.path.splitext(path)[0]
srt_path, txt_path = base + ".srt", base + ".txt"
count = 0
with open(srt_path, "w", encoding="utf-8") as srt, open(txt_path, "w", encoding="utf-8") as txt:
    for i, seg in enumerate(segments, 1):
        text = seg.text.strip()
        if not text:
            continue
        srt.write(f"{i}\n{ts(seg.start)} --> {ts(seg.end)}\n{text}\n\n")
        txt.write(text + "\n")
        count += 1

print(f"تم: {count} مقطع → {srt_path} و {txt_path}", file=sys.stderr)
PY
