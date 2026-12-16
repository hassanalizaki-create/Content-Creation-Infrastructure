# 🎬 البنية التحتية لصناعة المحتوى — Content Creation Infrastructure

مستودع واحد فيه **كل الأدوات المجانية المفتوحة المصدر** اللي محتاجها عشان تطلع فيديو من الفكرة للتصدير، مقسّم على ٤ مراحل، ومعاه **قوالب تشغيل جاهزة** تستخدمها على طول.

الفكرة بسيطة: بدل ما تدور كل مرة على أداة وتجرّب وتقارن، كل حاجة هنا متحقق منها وموثّقة، ومفيش فيها اشتراك ولا مفتاح ولا أداة مدفوعة.

---

## إيه اللي جوه؟

| المجلد | المرحلة | بيغطي إيه |
|---|---|---|
| [`Scripts/`](Scripts/) | ١. الفكرة والبحث والسكريبت | تشغيل موديل لغوي محلي، بحث ويب، سحب محتوى المواقع، تحويل الملفات لنص |
| [`Audio/`](Audio/) | ٢. الصوت | تعليق صوتي (TTS)، تفريغ صوت لنص، تنظيف الصوت، فصل الصوت عن الموسيقى، ترجمة |
| [`Visuals/`](Visuals/) | ٣. المرئيات | توليد صور، إزالة خلفية، تكبير جودة، معالجة بالدفعات |
| [`Video_Automation/`](Video_Automation/) | ٤. المونتاج والإنتاج | FFmpeg وMoviePy وقص السكتات وحرق الترجمة والتصدير |

ومعاهم في الجذر:

- [`WORKFLOWS.md`](WORKFLOWS.md) — وصفات كاملة من أول الفكرة لآخر MP4، جاهزة للنسخ.
- [`SETUP.md`](SETUP.md) — تنزيل وتجهيز كل حاجة خطوة بخطوة (ويندوز ولينكس).
- [`LICENSES.md`](LICENSES.md) — رخصة كل أداة، وتنبيهات رخص الموديلات.

---

## إزاي تبدأ في ٣ خطوات

**١) نزّل المستودع** (حط رابط المستودع بتاعك مكان `REPO-URL`):

```bash
git clone https://github.com/hassanalizaki-create/Content-Creation-Infrastructure.git
cd Content-Creation-Infrastructure
```

**٢) جهّز البيئة مرة واحدة** (Python + FFmpeg — التفاصيل في SETUP.md):

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install faster-whisper rembg moviepy
```

```bash
sudo apt install ffmpeg        # لينكس
winget install Gyan.FFmpeg     # ويندوز
```

**٣) جرّب أسرع قالب: نص → تعليق صوتي**

```bash
bash Audio/templates/01_tts_piper.sh script.txt output/voice.wav
```

> نصيحة: ابدأ بأداة واحدة بس من كل مرحلة. الأربعة مع بعض مش لازم يكونوا شغالين في يوم واحد.

---

## قواعد المستودع (ثابتة)

1. **مجاني ومفتوح المصدر بس** — التراخيص المسموح بيها: MIT، Apache-2.0، BSD، MPL-2.0، GPL/AGPL، Unlicense. مفيش أداة مدفوعة، ولا اشتراك، ولا خدمة بتطلب كارت.
2. **مفيش أسرار** — مفيش توكنات ولا مفاتيح ولا ملفات `.env` داخل المستودع. لو احتجت مفتاح لأي حاجة، يبقى في جهازك بره المستودع.
3. **مفيش أوامر عشوائية** — كل أمر هنا مكتوب بالكامل ومفهوم. مفيش `curl | bash` ولا سكربت تنزيل وتشغيل في نفس السطر.
4. **ترشيد الاستهلاك** — كل اختيار ليه بديل بيشتغل على CPU. مش لازم كارت شاشة غالي عشان تبدأ.
5. **كل حاجة متحقق منها** — اسم كل أداة ورابطها ورخصتها وتاريخ آخر تحديث اتراجعوا من GitHub API يوم **١٦ ديسمبر ٢٠٢٦**. الأرقام (النجوم/التواريخ) بتتغير، فالرابط هو المرجع.

---

## ١) Scripts — الفكرة والبحث والسكريبت

| الأداة | الرخصة | ⭐ | آخر تحديث | بتعمل إيه |
|---|---|---|---|---|
| [Ollama](https://github.com/ollama/ollama) | MIT | 190k | 2026-12-16 | تشغّل موديل لغوي على جهازك بأمر واحد — دماغ السكريبت والأفكار |
| [llama.cpp](https://github.com/ggml-org/llama.cpp) | MIT | 139k | 2026-12-16 | نفس الفكرة بأداء أعلى وتحكم أدق، بيشتغل على CPU بكويس |
| [Fabric](https://github.com/danielmiessler/Fabric) | MIT | 45k | 2026-12-16 | مكتبة "أنماط" برومبت جاهزة (تلخيص، استخراج أفكار، إعادة صياغة) |
| [Crawl4AI](https://github.com/unclecode/crawl4ai) | Apache-2.0 | 89k | 2026-11-30 | يسحب صفحات ويب ويحوّلها Markdown نضيف يصلح للـLLM |
| [Trafilatura](https://github.com/adbar/trafilatura) | Apache-2.0 | 7k | 2026-12-15 | استخراج النص الأساسي من أي مقالة من غير إعلانات ولا قوائم |
| [MarkItDown](https://github.com/microsoft/markitdown) | MIT | 202k | 2026-12-14 | يحوّل PDF/Word/PowerPoint/Excel لـ Markdown تقدر تلخّصه |
| [SearXNG](https://github.com/searxng/searxng) | AGPL-3.0 | 41k | 2026-12-12 | محرك بحث تجميعي تشغّله على جهازك، من غير تتبّع |

**إزاي بيشتغلوا مع بعض:** Ollama هو الدماغ. Trafilatura/Crawl4AI بيجيبوا له المادة الخام من النت. MarkItDown بيحوّل أي ملف عندك لنص. Fabric بيدي الصيغة الجاهزة للسؤال. SearXNG بديل بحث محلي لو مش عايز تستخدم جوجل.

```bash
# example: raw material -> summary
trafilatura -u "https://example.com/article" > notes.md
ollama run qwen3:8b "لخّص الملاحظات دي في ١٠ نقاط، وبعدين اقترح ٣ أفكار فيديو: $(cat notes.md)"
```

اقرأ التفاصيل في [`Scripts/README.md`](Scripts/README.md).

---

## ٢) Audio — التعليق الصوتي والتفريغ

| الأداة | الرخصة | ⭐ | آخر تحديث | بتعمل إيه |
|---|---|---|---|---|
| [Piper](https://github.com/OHF-Voice/piper1-gpl) | GPL-3.0 | 6.6k | 2026-12-15 | تعليق صوتي محلي سريع، **وفيه صوت عربي** (`ar_JO-kareem`) |
| [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) | Apache-2.0 | 17k | 2026-12-16 | تفريغ + تعليق صوتي + تمييز المتحدثين، كله على الجهاز |
| [Coqui TTS (fork)](https://github.com/idiap/coqui-ai-TTS) | MPL-2.0 | 2.4k | 2026-12-15 | TTS متعدد اللغات وأصوات مقلّدة (راجع رخصة كل موديل قبل الاستخدام) |
| [Chatterbox](https://github.com/resemble-ai/chatterbox) | MIT | 29k | 2026-11-04 | TTS بجودة عالية جدًا وتقليد صوت — إنجليزي بالأساس |
| [faster-whisper](https://github.com/SYSTRAN/faster-whisper) | MIT | 28k | 2026-11-25 | تفريغ سريع وخفيف (بيشتغل على CPU) — الخيار الافتراضي للتفريغ |
| [whisper.cpp](https://github.com/ggml-org/whisper.cpp) | MIT | 56k | 2026-12-11 | تفريغ من غير بايثون خالص، أخف استهلاك |
| [WhisperX](https://github.com/m-bain/whisperX) | BSD-2 | 27k | 2026-11-21 | تفريغ + **توقيت لكل كلمة** — ده اللي بيعمل ترجمة متزامنة حلوة |
| [DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) | MIT | 5.2k | 2026-11-06 | يشيل ضوضاء المروحة والإيكو من التسجيل |
| [RNNoise](https://github.com/xiph/rnnoise) | BSD-3 | 6k | 2025-02-22 | إزالة ضوضاء خفيفة وسريعة جدًا |
| [Demucs](https://github.com/adefossez/demucs) | MIT | 3.7k | 2026-10-26 | يفصل الكلام عن الموسيقى (stem separation) |
| [Pedalboard](https://github.com/spotify/pedalboard) | GPL-3.0 | 6.6k | 2026-11-09 | مؤثرات صوت بالكود: EQ، كومبريسور، ريفيرب |
| [Argos Translate](https://github.com/argosopentech/argos-translate) | MIT | 6.7k | 2026-11-28 | ترجمة offline — تترجم ملف الترجمة لغة تانية من غير إنترنت |

**إزاي بيشتغلوا مع بعض:** اكتب السكريبت → Piper يقول الصوت → لو التسجيل فيه ضوضاء، DeepFilterNet ينضفه → لو محتاج تترجم، WhisperX يطلّع التوقيت وArgos يترجم النص.

اقرأ التفاصيل في [`Audio/README.md`](Audio/README.md).

---

## ٣) Visuals — الصور والمرئيات

| الأداة | الرخصة | ⭐ | آخر تحديث | بتعمل إيه |
|---|---|---|---|---|
| [ComfyUI](https://github.com/Comfy-Org/ComfyUI) | GPL-3.0 | 152k | 2026-12-16 | واجهة ومحرك توليد صور/فيديو بالعُقد — أقوى وأمرن خيار مجاني |
| [Diffusers](https://github.com/huggingface/diffusers) | Apache-2.0 | 35k | 2026-12-16 | نفس القدرة من بايثون من غير واجهة |
| [rembg](https://github.com/danielgatis/rembg) | MIT | 26k | 2026-12-15 | إزالة الخلفية من الصور بجودة عالية، بالدفعات |
| [Upscayl](https://github.com/upscayl/upscayl) | AGPL-3.0 | 54k | 2026-12-14 | تكبير الصور بالذكاء الاصطناعي (واجهة سهلة) |
| [Pillow](https://github.com/python-pillow/Pillow) | MIT-CMU | 14k | 2026-12-16 | قص/تحجيم/كتابة نص على الصور بالكود |
| [OpenCV](https://github.com/opencv/opencv) | Apache-2.0 | 92k | 2026-12-16 | معالجة صور وفيديو برمجيًا (إطارات، كشف، رسم) |
| [ImageMagick](https://github.com/ImageMagick/ImageMagick) | ImageMagick (شبه Apache) | 18k | 2026-12-16 | دفعات تحويل وضغط وتصدير بأحجام المنصات في أمر واحد |
| [LTX-Video](https://github.com/Lightricks/LTX-Video) | Apache-2.0 | 12k | 2026-11-02 | توليد فيديو قصير من نص أو صورة |
| [Wan2.2](https://github.com/Wan-Video/Wan2.2) | Apache-2.0 | 20k | 2026-09-21 | توليد فيديو مفتوح بجودة عالية |

**تنبيه استهلاك:** ComfyUI وLTX/Wan محتاجين كارت شاشة محترم (8GB VRAM فما فوق مريح). لو جهازك عادي: استخدم rembg + Pillow + ImageMagick + صور جاهزة، وهتلاقي نفسك بتخلص فيديو كامل من غير موديلات توليد.

اقرأ التفاصيل في [`Visuals/README.md`](Visuals/README.md).

---

## ٤) Video_Automation — المونتاج والإنتاج

| الأداة | الرخصة | ⭐ | آخر تحديث | بتعمل إيه |
|---|---|---|---|---|
| [FFmpeg](https://github.com/FFmpeg/FFmpeg) | LGPL-2.1+ (حسب البناء) | 70k | 2026-12-16 | العمود الفقري: قص، دمج، تسريع، ترجمة محروقة، تصدير لأي منصة |
| [MoviePy](https://github.com/Zulko/moviepy) | MIT | 15k | 2026-08-26 | مونتاج بالبايثون: تتابع مشاهد، نصوص، صوت، مؤثرات |
| [Auto-Editor](https://github.com/WyattBlue/auto-editor) | Unlicense | 6.5k | 2026-12-15 | يقص السكتات والأجزاء الساكنة تلقائيًا — بيوفر ساعات |
| [ManimCE](https://github.com/ManimCommunity/manim) | MIT | 44k | 2026-12-13 | أنيميشن شرح رياضي/تقني احترافي |
| [Blender](https://github.com/blender/blender) | GPL-3.0 | 24k | 2026-12-16 | 3D وموشن متقدم + محرر فيديو |
| [srt (بايثون)](https://github.com/cdown/srt) | MIT | 0.5k | 2024-03-19 | قراءة وتعديل وإعادة توقيت ملفات الترجمة بالكود |

**إزاي بيشتغلوا مع بعض:** FFmpeg بيعمل ٩٠٪ من الشغل. MoviePy لما تحتاج منطق (شرط، تتابع، طبقات). Auto-Editor يقص التسجيل الطويل قبل أي حاجة. Manim/Blender للرسوم اللي بتشرح.

اقرأ التفاصيل في [`Video_Automation/README.md`](Video_Automation/README.md).

---

## خريطة القوالب الجاهزة

كل قالب بيشتغل لوحده، وبيقول لك بالعربي إيه اللي ناقص لو الأداة مش متسطّبة.

| القالب | الأمر | المدخل → المخرج |
|---|---|---|
| فكرة → بريف | `Scripts/templates/01_idea_to_brief.sh "الموضوع"` | موضوع → ملف Markdown فيه بريف وسكريبت |
| بحث → ملاحظات | `Scripts/templates/02_research_notes.sh <رابط>` | رابط → ملاحظات Markdown |
| نص → صوت | `Audio/templates/01_tts_piper.sh script.txt out.wav` | نص → WAV |
| صوت → نص/ترجمة | `Audio/templates/02_transcribe.sh voice.wav` | صوت → SRT + TXT |
| تنظيف صوت | `Audio/templates/03_clean_voice.sh in.wav out.wav` | تسجيل خام → صوت نضيف بمستوى صوت ثابت |
| فصل موسيقى | `Audio/templates/04_separate_music.sh song.mp3` | أغنية/فيديو → كلام + موسيقى |
| إزالة خلفية | `Visuals/templates/01_remove_bg.sh img/` | صور → PNG بخلفية شفافة |
| تصدير مصغرات | `Visuals/templates/02_thumbnail_export.sh in.png` | صورة → 16:9 + 9:16 + مربع |
| تكبير صورة | `Visuals/templates/03_upscale_4x.sh in.png` | صورة → ٤ أضعاف الدقة |
| صور + صوت → فيديو | `Video_Automation/templates/01_images_to_video.sh img/ voice.wav` | مشاهد + تعليق → MP4 |
| حرق الترجمة | `Video_Automation/templates/02_burn_subs.sh in.mp4 ar.srt` | فيديو + SRT → MP4 بترجمة عربية |
| قص السكتات | `Video_Automation/templates/03_silence_cut.sh raw.mp4` | تسجيل طويل → نسخة مقصوصة |
| ترجمة ملف ترجمة | `Video_Automation/templates/04_translate_srt.sh ar.srt en` | SRT عربي → SRT إنجليزي |
| تجميع بـMoviePy | `Video_Automation/templates/05_compose_moviepy.py` | مشاهد + صوت + لوجو → MP4 |
| **الخط الكامل** | `Video_Automation/templates/06_full_pipeline.sh` | سكريبت + مشاهد → فيديو نهائي مترجم |

---

## ترشيد الاستهلاك — إعدادات تخلي أي لابتوب يمشي

| الحاجة | الاختيار الخفيف |
|---|---|
| موديل لغوي | موديل ٣–٨ مليار بارامتر بكمّية 4-bit (`qwen3:4b`، `llama3.2:3b`) — كفاية لسكريبت وملخصات |
| تفريغ صوت | `faster-whisper` بموديل `small` أو `medium` ونوع `int8` |
| تعليق صوتي | Piper (أخف بكتير من أي موديل تاني) |
| إزالة خلفية | `rembg` بموديل `u2netp` بدل `u2net` |
| مونتاج | FFmpeg مباشرة بدل MoviePy في العمليات البسيطة (أسرع ٥–١٠ مرات) |
| صور | 1080p كفاية للمنصات، مفيش داعي لـ4K |

---

## ملاحظات لازم تعرفها

- **رخصة الأداة ≠ رخصة الموديل.** كود Coqui TTS رخصته MPL-2.0، لكن موديل XTTS-v2 أوزانُه برخصة تمنع الاستخدام التجاري. لو المحتوى بيكسب فلوس، اتأكد من رخصة الأوزان نفسها قبل ما تستخدمها.
- **أدوات التوليد بتحتاج موارد.** ComfyUI وLTX/Wan وWhisper large كلهم بيحبوا كارت شاشة. البدائل الخفيفة موجودة في الجدول اللي فوق.
- **مفيش حاجة هنا بتحمّل حاجة من غير ما تعرف.** كل قالب بيقول لك بالظبط هو بينفّذ إيه.
- **النسخ الاحتياطي:** كل مخرجاتك في مجلد `output/` وهو مستثنى من Git (`.gitignore`) — مش هتترفع مع الكود.

---

## حالة الاختبار

مش كل حاجة هنا اتجرّبت بنفس القدر، وده الوضع بالظبط (الاختبارات اتعملت على FFmpeg 8.1 وMoviePy 2.1 يوم ١٦ ديسمبر ٢٠٢٦):

| القالب | الحالة |
|---|---|
| `01_images_to_video.sh` | ✅ اشتغل: ٣ صور + صوت → MP4 1080x1920 |
| `02_burn_subs.sh` | ✅ اشتغل: ترجمة إنجليزية وعربية محروقة على الفيديو (اتفحص الإطار بالعين) |
| `03_silence_cut.sh` | ✅ اشتغل: ١٠ ثواني → ٦.٦ ثانية بعد شيل السكتات |
| `05_compose_moviepy.py` | ✅ اشتغل: مشاهد + صوت + لوجو → MP4 |
| `02_thumbnail_export.sh` | ✅ اشتغل: ١٦:٩ و٩:١٦ ومربع ومصغر |
| `03_upscale_4x.sh` | ✅ اشتغل بالمسار الاحتياطي (ImageMagick) |
| `03_clean_voice.sh` | ✅ اشتغل: تنضيف وتثبيت مستوى الصوت |
| `02_research_notes.sh` | ✅ اشتغل على ملف محلي (MarkItDown) |
| `01_tts_piper.sh` | ⚠️ محتاج صوت Piper (~60MB) قبل ما يشتغل كامل |
| `02_transcribe.sh` | ⚠️ محتاج موديل Whisper أول مرة |
| `01_remove_bg.sh` / `04_separate_music.sh` / `04_translate_srt.sh` | ⚠️ محتاجين موديلات/حزم لغات — الكود جاهز |
| `01_idea_to_brief.sh` / `06_full_pipeline.sh` | ⚠️ محتاجين Ollama + Piper شغالين |

**المعنى:** اللي اتجرّب بيشتغل زي ما هو. الباقي جاهز بس محتاج ينزّل موديله أول مرة — وكل قالب بيقول لك بالظبط إيه الناقص.

---

## حالة التحقق

| البند | القيمة |
|---|---|
| تاريخ مراجعة الأدوات | ١٦ ديسمبر ٢٠٢٦ |
| طريقة المراجعة | GitHub REST API (اسم المستودع، الرخصة، آخر push، عدد النجوم) + PyPI لأسماء حزم بايثون |
| عدد الأدوات الموثّقة | ٣٤ أداة |
| أدوات مدفوعة | صفر |

رخصة المحتوى في المستودع: [MIT](LICENSE).
