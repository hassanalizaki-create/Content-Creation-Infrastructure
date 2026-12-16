# ٤) Video_Automation — المونتاج والإنتاج

المرحلة دي هدفها: تحويل الصور والصوت والترجمة لملف فيديو نهائي جاهز للرفع — بأوامر تتكرر في كل مشروع.

---

## الأدوات

| الأداة | الترخيص | الوظيفة | إمتى تستخدمها |
|---|---|---|---|
| [FFmpeg](https://github.com/FFmpeg/FFmpeg) | LGPL-2.1+ / GPL حسب البناء | قص، دمج، ترجمة، تصدير | ٩٠٪ من الشغل اليومي |
| [MoviePy](https://github.com/Zulko/moviepy) | MIT | مونتاج بالبايثون | منطق وتتابع وطبقات |
| [Auto-Editor](https://github.com/WyattBlue/auto-editor) | Unlicense | قص السكتات تلقائيًا | تسجيل طويل عايز تختصره |
| [ManimCE](https://github.com/ManimCommunity/manim) | MIT | أنيميشن شرح | رسم بياني أو معادلة عايزة تتحرك |
| [Blender](https://github.com/blender/blender) | GPL-3.0 | 3D وموشن + محرر فيديو | مشاهد ثلاثية الأبعاد |
| [srt](https://github.com/cdown/srt) | MIT | تعديل ملفات الترجمة بالكود | إعادة توقيت أو دمج ترجمتين |

---

## الشرح المختصر

**FFmpeg** — لو هتتعلم أداة واحدة بس من المستودع كله، يبقى دي. بتعمل كل حاجة: تقص، تدمج، تسرّع، تحرق ترجمة، تضغط، تحوّل صيغة، تسحب صوت، تستخرج إطار. كل القوالب هنا مبنية عليه.

**MoviePy** — لما العملية فيها شرط أو تكرار أو طبقات (لوجو فوق، نص متحرك، تتابع مشاهد مختلفة). أبطأ من FFmpeg المباشر، بس أوضح في المنطق.

**Auto-Editor** — بيحلل الصوت وبيشيل الأجزاء الساكنة تلقائيًا. تسجيل ٢٠ دقيقة بيتحول لـ١٢ دقيقة من غير ما تقص بإيدك.

**ManimCE** — أنيميشن الشرح الرياضي/التقني. منحنى، معادلة، تحول — بشكل احترافي. تعلّمه بياخد وقت، بس نتيجته مميزة.

---

## القوالب

| القالب | بيعمل إيه |
|---|---|
| `templates/01_images_to_video.sh` | صور + صوت → MP4 (مع حركة زووم خفيفة اختيارية) |
| `templates/02_burn_subs.sh` | حرق ترجمة عربية بخط واضح ومقاس مظبوط |
| `templates/03_silence_cut.sh` | قص السكتات (Auto-Editor أو FFmpeg) |
| `templates/04_translate_srt.sh` | ترجمة SRT للعربي أو منه (Argos) |
| `templates/05_compose_moviepy.py` | تجميع مشاهد + صوت + لوجو + نص افتتاحي |
| `templates/06_full_pipeline.sh` | الخط الكامل: موضوع → فيديو نهائي بترجمة |

## المتطلبات

```bash
sudo apt install ffmpeg          # لينكس
winget search ffmpeg             # ويندوز
pip install moviepy srt auto-editor
```

## إعدادات تصدير آمنة (تشتغل على كل المنصات)

```bash
ffmpeg -i in.mp4 \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -movflags +faststart \
  out.mp4
```

- `-crf 20`: جودة عالية وحجم معقول (كل ما الرقم يقل، الجودة والحجم يزيدوا).
- `-pix_fmt yuv420p`: بيخلي الفيديو يتفتح على أي مشغل ومنصة.
- `+faststart`: بيخلي الرفع والمعاينة أسرع.

## ملاحظة عن الترجمة العربية

FFmpeg بيستخدم libass لحرق الترجمة، وهو بيعالج اتجاه العربي وتشكيل الحروف تلقائيًا. المهم إن الخط نفسه يكون فيه الحروف والتراكيب العربية كاملة.

اتجرّب فعليًا على نفس النص: **Noto Naskh Arabic** طلع سليم، و**Noto Sans Arabic** ساب مربع مكان تركيبة "لأ"، و**Noto Kufi Arabic** طلع مربعات. عشان كده القالب بيستخدم Naskh افتراضيًا — ولو غيّرت الخط، جرّب سطر فيه "لا" و"لأ" قبل ما تحرق فيديو كامل.

```bash
FONT_NAME="Noto Naskh Arabic" bash Video_Automation/templates/02_burn_subs.sh in.mp4 ar.srt
```
