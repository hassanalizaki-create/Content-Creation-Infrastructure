#!/usr/bin/env bash
# 04 — ترجمة ملف ترجمة SRT (Argos Translate، offline)
# الاستخدام: bash Video_Automation/templates/04_translate_srt.sh ar.srt ar en
#            (الترتيب: الملف، اللغة-الهدف، اللغة-المصدر)
#            bash Video_Automation/templates/04_translate_srt.sh ar.srt ar en --install
# الخرج: <اسم-الملف>.<اللغة-الهدف>.srt
set -euo pipefail

SRT="${1:-}"; TGT="${2:-ar}"; SRC="${3:-en}"; MODE="${4:-}"
if [[ -z "$SRT" ]]; then
  echo "الاستخدام: bash $0 <ملف.srt> [هدف=ar] [مصدر=en] [--install]" >&2
  exit 1
fi
[[ -f "$SRT" ]] || { echo "الملف مش موجود: $SRT" >&2; exit 1; }

export SRT_FILE="$SRT" TGT_LANG="$TGT" SRC_LANG="$SRC" DO_INSTALL="$MODE"

python3 - <<'PY'
import os, sys

try:
    import srt
except ImportError:
    sys.exit("محتاج حزمة srt: pip install srt")
try:
    import argostranslate.package as apkg
    import argostranslate.translate as atr
except ImportError:
    sys.exit("محتاج Argos Translate: pip install argostranslate")

path = os.environ["SRT_FILE"]; tgt = os.environ["TGT_LANG"]; src = os.environ["SRC_LANG"]
do_install = os.environ.get("DO_INSTALL") == "--install"

def langs():
    return atr.get_installed_languages()

fl = next((l for l in langs() if l.code == src), None)
tl = next((l for l in langs() if l.code == tgt), None)

if fl is None or tl is None:
    print(f"حزمة اللغة مش متسطّبة: {src} → {tgt}", file=sys.stderr)
    if not do_install:
        print(f"شغّل نفس الأمر مع --install في الآخر عشان ينزّلها (محتاج إنترنت مرة واحدة).", file=sys.stderr)
        sys.exit(2)
    print("بنزّل حزمة اللغة...", file=sys.stderr)
    apkg.update_package_index()
    pkg = next((p for p in apkg.get_available_packages()
                if p.from_code == src and p.to_code == tgt), None)
    if pkg is None:
        sys.exit(f"مفيش حزمة {src} → {tgt} متاحة")
    apkg.install_from_path(pkg.download())
    fl = next((l for l in langs() if l.code == src), None)
    tl = next((l for l in langs() if l.code == tgt), None)
    if fl is None or tl is None:
        sys.exit("التسطيب تم بس اللغة لسه مش ظاهرة — جرّب تشغّل الأمر تاني")

tr = fl.get_translation(tl)
subs = list(srt.parse(open(path, encoding="utf-8").read()))
print(f"بترجم {len(subs)} سطر...", file=sys.stderr)
for sub in subs:
    sub.content = tr.translate(sub.content)
out = os.path.splitext(path)[0] + f".{tgt}.srt"
open(out, "w", encoding="utf-8").write(srt.compose(subs))
print(f"تم: {out}", file=sys.stderr)
PY
