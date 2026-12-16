#!/usr/bin/env bash
# 02 — مادة خام → ملاحظات Markdown
# الاستخدام:
#   bash Scripts/templates/02_research_notes.sh "https://example.com/article" > notes.md
#   bash Scripts/templates/02_research_notes.sh book.pdf > notes.md
set -euo pipefail

INPUT="${1:-}"
if [[ -z "$INPUT" ]]; then
  echo "الاستخدام: bash $0 <رابط-أو-ملف>" >&2
  exit 1
fi

case "$INPUT" in
  http://*|https://*)
    python3 - "$INPUT" <<'PY'
import sys
try:
    import trafilatura
except ImportError:
    sys.exit("محتاج trafilatura: pip install trafilatura")
url = sys.argv[1]
html = trafilatura.fetch_url(url)
if not html:
    sys.exit(f"مش قادر أسحب الصفحة (ممكن تحجب السكربتات): {url}")
text = trafilatura.extract(html, include_comments=False, include_tables=True, url=url)
if not text:
    sys.exit("مفيش نص واضح في الصفحة دي")
print(f"# مصدر: {url}\n")
print(text)
PY
    ;;
  *)
    if [[ ! -f "$INPUT" ]]; then
      echo "الملف مش موجود: $INPUT" >&2
      exit 1
    fi
    if command -v markitdown >/dev/null 2>&1; then
      markitdown "$INPUT"
    elif python3 -c "import markitdown" >/dev/null 2>&1; then
      python3 -m markitdown "$INPUT"
    else
      echo "محتاج MarkItDown: pip install 'markitdown[all]'" >&2
      exit 1
    fi
    ;;
esac
