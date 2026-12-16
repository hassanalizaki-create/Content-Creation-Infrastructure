# ٢) Audio — التعليق الصوتي والتفريغ

المرحلة دي هدفها: صوت واضح (تعليق أو تسجيلك انت) + نص متزامن معاه.

---

## الأدوات

| الأداة | الترخيص | الوظيفة | إمتى تستخدمها |
|---|---|---|---|
| [Piper](https://github.com/OHF-Voice/piper1-gpl) | GPL-3.0 | تعليق صوتي محلي سريع | الافتراضي — وأخف خيار، وفيه صوت عربي |
| [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) | Apache-2.0 | تفريغ + تعليق + تمييز متحدثين على الجهاز | لو عايز كل حاجة في مكتبة واحدة |
| [Coqui TTS (fork)](https://github.com/idiap/coqui-ai-TTS) | MPL-2.0 | TTS متعدد اللغات وتقليد صوت | أصوات أكتر — بس راجع رخصة كل موديل |
| [Chatterbox](https://github.com/resemble-ai/chatterbox) | MIT | TTS عالي الجودة وتقليد صوت | محتوى إنجليزي بجودة عالية |
| [faster-whisper](https://github.com/SYSTRAN/faster-whisper) | MIT | تفريغ سريع على CPU | الافتراضي للتفريغ |
| [whisper.cpp](https://github.com/ggml-org/whisper.cpp) | MIT | تفريغ من غير بايثون | جهاز ضعيف أو سيرفر خفيف |
| [WhisperX](https://github.com/m-bain/whisperX) | BSD-2 | تفريغ + توقيت لكل كلمة | الترجمة المتزامنة الاحترافية |
| [DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) | MIT | إزالة ضوضاء الكلام | تسجيل فيه مروحة/شارع |
| [RNNoise](https://github.com/xiph/rnnoise) | BSD-3 | إزالة ضوضاء خفيفة | تنضيف سريع جدًا |
| [Demucs](https://github.com/adefossez/demucs) | MIT | فصل الكلام عن الموسيقى | عندك مقطع فيه موسيقى وعايز الكلام لوحده |
| [Pedalboard](https://github.com/spotify/pedalboard) | GPL-3.0 | EQ وكومبريسور وريفيرب بالكود | تحسين صوت نهائي بشكل مبرمج |
| [Argos Translate](https://github.com/argosopentech/argos-translate) | MIT | ترجمة offline | ترجمة ملف الترجمة للغة تانية |

---

## الشرح المختصر

**Piper** — أسرع طريق لتعليق صوتي من غير إنترنت. الأصوات بتتحمّل مرة واحدة كملفات صغيرة (~60MB). للعربي فيه `ar_JO-kareem-medium` (صوت رجالي أردني). سريع جدًا: دقيقة كلام بتطلع في ثواني على CPU.

**sherpa-onnx** — مكتبة واحدة بتعمل تفريغ وتعليق صوتي وتمييز المتحدثين، وبتشتغل على الموبايل كمان. لو عايز حل واحد بدل خمس أدوات.

**WhisperX** — الفرق بينه وبين faster-whisper إنه بيدي **وقت لكل كلمة**، وده اللي يخلي الترجمة تطلع في نفس اللحظة اللي الكلمة بتتقال فيها بدل ما تطلع جملة كاملة مرة واحدة.

**DeepFilterNet** — بيشيل ضوضاء الخلفية من الكلام. الفرق بين تسجيل "هاوي" وتسجيل "نضيف" غالبًا الأداة دي.

**Demucs** — بيفصل الملف الصوتي لمسارات: كلام، موسيقى، طبول. مفيد لو عندك مقطع وعايز تنضّف الكلام منه أو تستخدم الموسيقى لوحدها.

---

## القوالب

| القالب | بيعمل إيه |
|---|---|
| `templates/01_tts_piper.sh` | نص → WAV بصوت عربي (أو أي صوت عندك) |
| `templates/02_transcribe.sh` | صوت/فيديو → SRT + TXT (عربي افتراضيًا) |
| `templates/03_clean_voice.sh` | تنضيف + مستوى صوت ثابت (FFmpeg + DeepFilterNet اختياري) |
| `templates/04_separate_music.sh` | فصل الكلام عن الموسيقى (Demucs) |

## المتطلبات

```bash
pip install piper-tts faster-whisper
# اختياري:
pip install deepfilternet demucs argostranslate
```

## نصائح جودة الصوت

- سجّل في أوضة فيها سجاد وستاير — الصدى أخف من أوضة فاضية.
- خلي مستوى الصوت بين -16 و -14 LUFS (قالب التنضيف بيظبط ده تلقائي).
- سكريبت من غير جمل طويلة = تعليق صوتي أسهل في التنفيذ وترجمة أدق.
