# ١) Scripts — الفكرة والبحث والسكريبت

المرحلة دي هدفها: تطلع من "موضوع" لـ **سكريبت مكتوب ومظبوط**، بمواد خام حقيقية مش من دماغك.

---

## الأدوات

| الأداة | الترخيص | الوظيفة | إمتى تستخدمها |
|---|---|---|---|
| [Ollama](https://github.com/ollama/ollama) | MIT | تشغيل موديل لغوي محلي بأمر واحد | الافتراضي للكتابة والتلخيص وتوليد الأفكار |
| [llama.cpp](https://github.com/ggml-org/llama.cpp) | MIT | نفس المحرك بأداء أعلى وتحكم أدق | لو Ollama بطيء أو عايز تظبط إعدادات الموديل |
| [Fabric](https://github.com/danielmiessler/Fabric) | MIT | أنماط برومبت جاهزة (تلخيص، أفكار، إعادة صياغة) | بدل ما تكتب برومبت من الصفر كل مرة |
| [Trafilatura](https://github.com/adbar/trafilatura) | Apache-2.0 | استخراج نص المقالة من غير إعلانات | بحث سريع: رابط → نص نضيف |
| [Crawl4AI](https://github.com/unclecode/crawl4ai) | Apache-2.0 | سحب صفحات كاملة كـ Markdown | لما تحتاج تسحب عشرين صفحة مرة واحدة |
| [MarkItDown](https://github.com/microsoft/markitdown) | MIT | تحويل PDF/Word/PPT/Excel لـ Markdown | عندك ملفات مرجعية وعايز تلخّصها |
| [SearXNG](https://github.com/searxng/searxng) | AGPL-3.0 | محرك بحث تجميعي على جهازك | بحث من غير تتبّع ولا إعلانات |

---

## الشرح المختصر لكل أداة

**Ollama** — بتنزّله، وبعدين `ollama pull qwen3:4b` و`ollama run`. بيشتغل من غير إنترنت بعد ما الموديل ينزل، ومفيش أي فلوس ولا مفتاح API. ده أهم أداة في المستودع لأنها الدماغ.

**llama.cpp** — نفس العيلة بس C++ خالص. بتستخدمه لو عايز تسطّب موديل بصيغة GGUF بنفسك أو تشغّله على جهاز ضعيف بإعدادات محددة.

**Fabric** — مش موديل، ده مجموعة أوامر جاهزة (`fabric -p summarize`) لكل نمط كتابة. بيوفر وقت كبير في المهام المتكررة.

**Trafilatura** — أمر واحد: `trafilatura -u <رابط>`. بيرجّع نص المقالة بس، من غير قوائم ولا إعلانات. أسرع طريقة تجيب مادة لسكريبت.

**Crawl4AI** — لما الموضوع محتاج بحث أوسع: بيسحب مجموعة صفحات ويطلع Markdown منظم يصلح يتحط في الموديل.

**MarkItDown** — عندك كتاب PDF أو عرض تقديمي؟ `markitdown file.pdf > file.md` وبقى نص تقدر تلخّصه.

**SearXNG** — بديل بحث محلي. تسطّبه مرة وتستخدمه من المتصفح، نتايجه مجمّعة من محركات كتير من غير حساب ولا تتبّع.

---

## القوالب

| القالب | بيعمل إيه |
|---|---|
| `templates/01_idea_to_brief.sh` | موضوع → بريف محتوى + سكريبت كامل (Ollama) |
| `templates/02_research_notes.sh` | رابط أو ملف → ملاحظات Markdown (Trafilatura / MarkItDown) |
| `templates/03_script_outline_prompt.md` | برومبت جاهز لهيكل السكريبت — انسخه في أي موديل |
| `templates/check_env.sh` | يقول لك كل أداة متسطّبة ولا لأ |

## المتطلبات

```bash
# Ollama from its official site: https://ollama.com/download
ollama pull qwen3:4b
pip install trafilatura markitdown
```

## طريقة الشغل المقترحة

1. اكتب الموضوع في سطر واحد.
2. `02_research_notes.sh` على أهم رابطين أو تلاتة.
3. `01_idea_to_brief.sh` مع الملاحظات.
4. عدّل السكريبت بنفسك — **ده أهم خطوة**. الموديل بيكتب مسودة، انت اللي بتخليها كلامك.
