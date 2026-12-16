# وصفات جاهزة — WORKFLOWS

أربع وصفات كاملة من أول الفكرة لآخر ملف. كل أمر بيشتغل من جذر المستودع، وكل قالب بيقول لك لو ناقصه أداة.

---

## الوصفة ١: فيديو شرح من غير كاميرا (Faceless)

**المخرَج:** فيديو ٩:١٦ بصوت عربي وترجمة محروقة ومشاهد ثابتة/بطاقات نصية.

```bash
# 0) working folders
mkdir -p project/voice project/scenes output

# ١) فكرة → بريف وسكريبت
bash Scripts/templates/01_idea_to_brief.sh "إزاي تنظم يومك في ٣ خطوات" > project/brief.md
#    راجع البريف بنفسك، وعدّل السكريبت لحد ما يبقى كلامك انت

# ٢) سكريبت → تعليق صوتي
bash Audio/templates/01_tts_piper.sh project/script.txt project/voice/voice.wav

# ٣) تنضيف الصوت (لو محتاج)
bash Audio/templates/03_clean_voice.sh project/voice/voice.wav project/voice/voice_clean.wav

# ٤) الصوت → ترجمة متزامنة
bash Audio/templates/02_transcribe.sh project/voice/voice_clean.wav
#    بينتج project/voice/voice_clean.srt — راجع النص وصحّح أي كلمة غلط

# ٥) جهّز مشاهدك في project/scenes (صور 1080x1920، واحدة لكل فكرة)
#    تقدر تعملها بـ Pillow أو من ComfyUI أو من مكتبة صور

# ٦) مشاهد + صوت → فيديو
bash Video_Automation/templates/01_images_to_video.sh project/scenes project/voice/voice_clean.wav

# ٧) حرق الترجمة
bash Video_Automation/templates/02_burn_subs.sh output/slideshow.mp4 project/voice/voice_clean.srt

# ٨) مصغّر
bash Visuals/templates/02_thumbnail_export.sh project/scenes/01.png
```

**نصايح:** خلّي كل مشهد ٣–٥ ثواني. لو الصوت طويل، اعمل وقفة قصيرة بين الجمل في السكريبت (نقطة وسطر جديد) عشان الترجمة تتقطّع صح.

---

## الوصفة ٢: فيديو بالكاميرا (توكينج هيد) في أسرع وقت

**المخرَج:** تسجيل خام طويل → فيديو مقصوص بصوت نضيف وترجمة.

```bash
# 1) cut silences and dead air
bash Video_Automation/templates/03_silence_cut.sh raw/take01.mp4

# ٢) تنضيف الصوت
bash Audio/templates/03_clean_voice.sh output/take01_cut.mp4 output/take01_clean.mp4

# ٣) ترجمة (بالتوقيت الدقيق)
bash Audio/templates/02_transcribe.sh output/take01_clean.mp4

# ٤) تصحيح الترجمة يدويًا — الخطوة دي أهم من كل اللي قبلها
#    افتح الـSRT في أي محرر نصوص وصحّح

# ٥) حرق الترجمة
bash Video_Automation/templates/02_burn_subs.sh output/take01_clean.mp4 output/take01.srt
```

**نصيحة:** Auto-Editor بيشيل السكتات، بس بيرجع يتأكد إنه مش بيقطع كلام. جرّبه على نسخة من الملف الأول.

---

## الوصفة ٣: مقطع طويل → شورتس ٩:١٦

```bash
# 1) transcribe the long video to find the best moments
bash Audio/templates/02_transcribe.sh long.mp4

# ٢) اختار المقاطع من الـSRT واكتب أوقاتها في clips.txt (سطر لكل مقطع: 00:02:15 00:03:02)
while read -r start end; do
  ffmpeg -ss "$start" -to "$end" -i long.mp4 \
         -vf "crop=ih*9/16:ih,scale=1080:1920" \
         -c:v libx264 -crf 20 -c:a aac "output/short_${start//:/}.mp4"
done < clips.txt

# ٣) ترجمة لكل مقطع
for f in output/short_*.mp4; do bash Audio/templates/02_transcribe.sh "$f"; done
```

---

## الوصفة ٤: ترجمة فيديو موجود للعربي أو منه

```bash
# 1) transcribe with accurate timing
bash Audio/templates/02_transcribe.sh video.mp4

# ٢) ترجمة ملف الترجمة (ar أو en)
bash Video_Automation/templates/04_translate_srt.sh output/video.srt ar

# ٣) حرق الترجمة المترجمة
bash Video_Automation/templates/02_burn_subs.sh video.mp4 output/video_ar.srt
```

> أول مرة بس: `argostranslate` بينزّل حزمة اللغة. لو الحزمة مش موجودة، القالب بيقول لك الأمر بالظبط.

---

## الوصفة ٥: الخط الكامل بأمر واحد

```bash
bash Video_Automation/templates/06_full_pipeline.sh \
  "موضوع الفيديو" project/scenes
```

بيمشي على: بريف → سكريبت → صوت → ترجمة → فيديو → حرق ترجمة، وبيوقف عند أي خطوة ناقصة ويقول لك السبب. استخدمه كبداية، وبعدها نفّذ الخطوات يدوي عشان تتحكم في كل تفصيلة.
