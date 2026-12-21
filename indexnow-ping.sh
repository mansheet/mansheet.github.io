#!/usr/bin/env bash
# IndexNow ping — يبعت كل روابط sitemap.xml لـ Bing وYandex وSeznam وNaver (جوجل مش من ضمنهم).
# التشغيل بعد الرفع فقط:
#   bash indexnow-ping.sh
#   bash indexnow-ping.sh https://example.com      # لو الدومين اتغير
set -euo pipefail
cd "$(dirname "$0")"

HOST_URL="${1:-https://mansheet.github.io}"
HOST="${HOST_URL#http://}"; HOST="${HOST#https://}"; HOST="${HOST%%/*}"; HOST_URL="https://$HOST"
KEY="98c74163211c2649c73ce8bdf45966a0"
KEY_LOCATION="$HOST_URL/$KEY.txt"
SITEMAP="${SITEMAP:-sitemap.xml}"
ENDPOINT="https://api.indexnow.org/indexnow"
TMP="${TMPDIR:-/tmp}"

[ -f "$SITEMAP" ] || { echo "مفيش $SITEMAP في المجلد ده." >&2; exit 1; }
[ -f "$KEY.txt" ] || { echo "مفيش ملف المفتاح $KEY.txt." >&2; exit 1; }

urls=$(grep -o '<loc>[^<]*</loc>' "$SITEMAP" | sed -e 's|</\?loc>||g')
count=$(printf '%s\n' "$urls" | grep -c . || true)
[ "$count" -gt 0 ] || { echo "مفيش روابط في $SITEMAP." >&2; exit 1; }

list=$(printf '%s\n' "$urls" | sed 's/.*/"&"/' | paste -sd, -)
printf '{"host":"%s","key":"%s","keyLocation":"%s","urlList":[%s]}' \
  "$HOST" "$KEY" "$KEY_LOCATION" "$list" > "$TMP/indexnow-payload.json"

echo "بعت $count رابط لـ $ENDPOINT (host: $HOST)"
code=$(curl -sS -o "$TMP/indexnow-response.txt" -w '%{http_code}' \
  -X POST "$ENDPOINT" \
  -H 'Content-Type: application/json; charset=utf-8' \
  --data-binary @"$TMP/indexnow-payload.json")
echo "HTTP $code"
# 200 = تمام، 202 = مقبول ومحتاج تحقق من ملكية المفتاح
cat "$TMP/indexnow-response.txt" 2>/dev/null || true
echo
