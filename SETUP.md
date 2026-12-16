# التجهيز — SETUP

الهدف: تشغّل أي قالب في المستودع من غير ما تفتح ١٠ صفحات تنزيل. نفّذ مرة واحدة بس.

---

## ١) الأساسيات

| الحاجة | ليه | لينكس (Ubuntu/Debian) | ويندوز |
|---|---|---|---|
| Python 3.11 أو 3.12 | كل أدوات بايثون | `sudo apt install python3 python3-venv python3-pip` | `winget search Python.Python` بعدين `winget install Python.Python.3.12` |
| FFmpeg | المونتاج والتصدير | `sudo apt install ffmpeg` | `winget search ffmpeg` بعدين `winget install Gyan.FFmpeg` |
| Git | نسخ المستودع | `sudo apt install git` | `winget install Git.Git` |
| خط عربي | الترجمة المحروقة | `sudo apt install fonts-noto-core` (فيه **Noto Naskh Arabic** — ده اللي اتجرّب وسليم) | "Arial" أو "Traditional Arabic" |

بعد التنزيل، اتأكد:

```bash
python3 --version      # 3.11 أو أحدث
ffmpeg -version        # أول سطر فيه رقم الإصدار
fc-list :lang=ar | head -3   # لازم يطلّع خطوط عربية (لينكس)
```

> `winget search <اسم>` الأول دايماً — أسامي الحزم بتتغير، والبحث بيوريك الاسم الصحيح عندك.

---

## ٢) بيئة بايثون

```bash
cd Content-Creation-Infrastructure
python3 -m venv .venv
source .venv/bin/activate        # ويندوز: .venv\Scripts\activate
python -m pip install --upgrade pip
```

> لو حصل تعارض في النسخ بين الأدوات، اعمل بيئة منفصلة لكل مرحلة (`.venv-audio`، `.venv-visual`). مش لازم كل حاجة في بيئة واحدة.

---

## ٣) الحزم — أسماء متحققة من PyPI

| الأداة | الأمر | ملاحظة |
|---|---|---|
| تفريغ الصوت | `pip install faster-whisper` | v1.2.1 — الأسرع على CPU |
| تفريغ + توقيت كلمة بكلمة | `pip install whisperx` | v3.8.6 — بينزّل PyTorch (حجم كبير) |
| تعليق صوتي | `pip install piper-tts` | v1.8.0 |
| تعليق صوتي (بديل) | `pip install kokoro` | v0.9.4 — إنجليزي بالأساس |
| تنظيف صوت | `pip install deepfilternet` | v0.5.6 |
| فصل موسيقى | `pip install demucs` | v4.1.0 |
| مؤثرات صوت | `pip install pedalboard` | v0.9.26 |
| ترجمة | `pip install argostranslate` | v1.11.0 — نزّل الحزمة اللغوية مرة واحدة |
| إزالة خلفية | `pip install rembg` | v2.0.88 — بيحتاج Python 3.11+ |
| مونتاج | `pip install moviepy` | v2.2.1 |
| قص السكتات | `pip install auto-editor` | v31.12.0 |
| ترجمة/توقيت SRT | `pip install srt` | v3.5.3 |
| أنيميشن شرح | `pip install manim` | v0.22.1 |
| سحب محتوى ويب | `pip install trafilatura` | v2.4.0 |
| تحويل ملفات لنص | `pip install markitdown` | v0.1.9 |
| سحب صفحات للـLLM | `pip install crawl4ai` | يحتاج تنزيل متصفح ليه |

---

## ٤) الموديل المحلي (Scripts)

Ollama مش حزمة بايثون: نزّله من [ollama.com/download](https://ollama.com/download) للمنصة بتاعتك، وبعدين:

```bash
ollama pull qwen3:4b        # ~2.5GB — كفاية للسكريبت والملخصات
ollama run qwen3:4b "اكتب لي ٥ أفكار فيديو عن تنظيم الوقت"
```

موديل أكبر لو عندك رام كفاية: `ollama pull qwen3:8b`. شوف اللي متاح عندك بـ `ollama list`.

---

## ٥) موديلات Whisper (أول مرة بس)

```bash
# quick Arabic transcription - the model downloads on first run
faster-whisper voice.wav --model small --language ar --output_format srt
```

موديلات أكبر = دقة أعلى وسرعة أقل: `small` → `medium` → `large-v3`.

---

## ٦) صوت Piper العربي

```bash
# download the Arabic voice files once (from the project page on Hugging Face)
mkdir -p ~/.local/share/piper-voices && cd ~/.local/share/piper-voices
# الملفات المطلوبة لصوت ar_JO-kareem-medium:
#   ar_JO-kareem-medium.onnx
#   ar_JO-kareem-medium.onnx.json
# حمّلها يدويًا من صفحة rhasspy/piper-voices (مجلد ar/ar_JO/kareem/medium)

piper --model ~/.local/share/piper-voices/ar_JO-kareem-medium.onnx \
      --output_file test.wav < script.txt
```

---

## ٧) كارت الشاشة (اختياري)

كل حاجة فوق بتشتغل على CPU. اللي محتاج GPU فعلاً: ComfyUI، LTX-Video، Wan2.2، وWhisper `large` بسرعة. لو عندك NVIDIA، سطّب CUDA من موقع NVIDIA الرسمي وبعدين `pip install torch --index-url https://download.pytorch.org/whl/cu124` (اختار نسخة CUDA اللي عندك).

---

## ٨) فحص سريع إن كل حاجة تمام

```bash
bash Scripts/templates/check_env.sh
```

السكربت ده بيقول لك كل أداة متسطّبة ولا لأ — من غير ما ينزّل أي حاجة.
