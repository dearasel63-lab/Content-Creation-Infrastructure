#!/usr/bin/env bash
# =============================================================
# burn_subtitles.sh
# بيحرق السبتايتل جوه الفيديو (مش ملف منفصل)، فيبان على أي موبايل.
#
# الاستخدام:
#   ./burn_subtitles.sh <الفيديو> <السبتايتل.srt|.ass> <الخروج.mp4> [حجم_الخط] [اسم_الخط]
#
# مثال:
#   ./burn_subtitles.sh /tmp/ep01.mp4 Audio/ep01.ass Output/ep01.mp4
#   ./burn_subtitles.sh /tmp/ep01.mp4 Audio/ep01.srt Output/ep01.mp4 64 Amiri
#
# ملاحظات:
#   - لو الملف .ass بيتحرق زي ما هو (الخط والمقاس جواه).
#   - لو .srt السكربت بيحط خط عربي ومقاس ولون تلقائي.
#   - الخط العربي لازم يكون متسطّب على الجهاز. المقترح: Amiri أو Noto Naskh Arabic.
#   - على ويندوز: شغّل من Git Bash، واكتب المسارات زي /c/Users/...
# =============================================================
set -euo pipefail

if [ "$#" -lt 3 ]; then
  echo "الاستخدام: $0 <الفيديو> <السبتايتل.srt|.ass> <الخروج.mp4> [حجم_الخط=72] [اسم_الخط=Amiri]"
  exit 1
fi

IN="$1"
SUBS="$2"
OUT="$3"
mkdir -p "$(dirname "$OUT")"  # ينشئ فولدر الخروج لو مش موجود
SIZE="${4:-72}"
FONT="${5:-Amiri}"

if [ ! -f "$IN" ]; then echo "مش لاقي الفيديو: $IN"; exit 1; fi
if [ ! -f "$SUBS" ]; then echo "مش لاقي السبتايتل: $SUBS"; exit 1; fi

# ffmpeg محتاج يهرب النقطتين والشرطة المايلة اللي في مسار الملف جوه الفلتر
ESC=$(printf '%s' "$SUBS" | sed -e 's/\\/\\\\/g' -e 's/:/\\:/g' -e "s/'/\\\\'/g")

case "$SUBS" in
  *.ass|*.ssa)
    VF="subtitles=${ESC}"
    ;;
  *)
    VF="subtitles=${ESC}:original_size=1080x1920:force_style='FontName=${FONT},FontSize=${SIZE},PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,BorderStyle=1,Outline=3,Shadow=0,Alignment=2,MarginV=240'"
    ;;
esac

ffmpeg -hide_banner -loglevel error -y -i "$IN" -vf "$VF" \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -c:a copy -movflags +faststart "$OUT"

echo "تم. الفيديو بالسبتايتل: $OUT"
