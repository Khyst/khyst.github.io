#!/usr/bin/env bash
# Build slide PDFs from HTML with headless Chrome/Edge.
#   bash slides/_src/build_pdf.sh                      -> 모든 덱 (공통 포트폴리오, POSTECH RLLab, KAIST RIRO)
#   bash slides/_src/build_pdf.sh portfolio|rllab|riro -> 해당 덱만
#   bash slides/_src/build_pdf.sh in.html out.pdf      -> 임의 파일
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $# -eq 0 || "${1:-}" == "rllab" || "${1:-}" == "riro" || "${1:-}" == "portfolio" ]]; then
  decks=()
  [[ $# -eq 0 || "$1" == "rllab" ]] && decks+=("rllab_postech.html:portfolio_slids_kimyonghun_rllab_postech.pdf")
  [[ $# -eq 0 || "$1" == "riro"  ]] && decks+=("riro_kaist.html:portfolio_slids_kimyonghun_riro_kaist.pdf")
  [[ $# -eq 0 || "$1" == "portfolio" ]] && decks+=("portfolio.html:portfolio_slides_kimyonghun.pdf")
  for d in "${decks[@]}"; do
    bash "${BASH_SOURCE[0]}" "$DIR/${d%%:*}" "$DIR/../${d##*:}"
  done
  exit 0
fi

SRC="$1"
OUT="${2:?출력 PDF 경로를 지정하세요}"

# Find Chrome / Edge / Chromium
CANDIDATES=(
  "/c/Program Files/Google/Chrome/Application/chrome.exe"
  "/c/Program Files (x86)/Google/Chrome/Application/chrome.exe"
  "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
  "/c/Program Files/Microsoft/Edge/Application/msedge.exe"
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  "$(command -v google-chrome 2>/dev/null || true)"
  "$(command -v chromium 2>/dev/null || true)"
  "$(command -v chromium-browser 2>/dev/null || true)"
)
BROWSER=""
for c in "${CANDIDATES[@]}"; do
  if [[ -n "$c" && -x "$c" ]]; then BROWSER="$c"; break; fi
done
if [[ -z "$BROWSER" ]]; then
  echo "Chrome/Edge를 찾을 수 없습니다." >&2; exit 1
fi

[[ -f "$SRC" ]] || { echo "입력 파일 없음: $SRC" >&2; exit 1; }
mkdir -p "$(dirname "$OUT")"
OUT_ABS="$(cd "$(dirname "$OUT")" && pwd)/$(basename "$OUT")"
SRC_ABS="$(cd "$(dirname "$SRC")" && pwd)/$(basename "$SRC")"

# On Windows (Git Bash), Chrome needs Windows-style paths
if command -v cygpath >/dev/null 2>&1; then
  SRC_URL="file:///$(cygpath -m "$SRC_ABS")"
  OUT_ARG="$(cygpath -w "$OUT_ABS")"
else
  SRC_URL="file://$SRC_ABS"
  OUT_ARG="$OUT_ABS"
fi

BEFORE=$(stat -c %Y "$OUT_ABS" 2>/dev/null || echo 0)

"$BROWSER" --headless=new --disable-gpu --no-pdf-header-footer \
  --allow-file-access-from-files --virtual-time-budget=5000 \
  --print-to-pdf="$OUT_ARG" "$SRC_URL" >/dev/null 2>&1 || true

AFTER=$(stat -c %Y "$OUT_ABS" 2>/dev/null || echo 0)
if [[ "$AFTER" -le "$BEFORE" ]]; then
  echo "PDF 생성 실패 (PDF가 다른 프로그램에서 열려 있으면 닫고 다시 실행하세요)" >&2; exit 1
fi

PAGES=$(grep -ac "/Type /Page$\|/Type /Page[^s]" "$OUT_ABS" || true)
echo "완료: $OUT_ABS (${PAGES}쪽)"
