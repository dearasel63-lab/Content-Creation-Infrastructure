#!/usr/bin/env bash
# =============================================================
# stills_to_video.sh
# بيحوّل مجموعة صور ثابتة لفيديو عمودي 1080×1920 بحركة زووم هادية.
#
# الاستخدام:
#   ./stills_to_video.sh <الصوت> <الخروج.mp4> <صورة1> <صورة2> ...
#
# مثال:
#   ./stills_to_video.sh Audio/ep01.mp3 /tmp/ep01.mp4 Visuals/01.png Visuals/02.png
#
# إيه اللي بيحصل:
#   - مدة الصوت بتتقسم على عدد الصور، فكل صورة تاخد نفس المدة.
#   - صورة ورا صورة: زووم داخل، وبعدها زووم خارج، بالتبادل.
#   - الصور بتتقص تلقائي لمقاس 1080×1920 من النص.
#   - الصوت بيتحط على الفيديو في الآخر.
#
# محتاج: ffmpeg و ffprobe (بييجوا مع بعض).
# =============================================================
set -euo pipefail

if [ "$#" -lt 3 ]; then
  echo "الاستخدام: $0 <الصوت> <الخروج.mp4> <صورة1> <صورة2> ..."
  echo "مثال: $0 Audio/ep01.mp3 out.mp4 Visuals/01.png Visuals/02.png"
  exit 1
fi

AUDIO="$1"
OUT="$2"
mkdir -p "$(dirname "$OUT")"  # ينشئ فولدر الخروج لو مش موجود
shift 2
IMAGES=("$@")

if [ ! -f "$AUDIO" ]; then echo "مش لاقي ملف الصوت: $AUDIO"; exit 1; fi
for img in "${IMAGES[@]}"; do
  if [ ! -f "$img" ]; then echo "مش لاقي الصورة: $img"; exit 1; fi
done

FPS=30
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$AUDIO")
N=${#IMAGES[@]}
PER=$(awk -v d="$DUR" -v n="$N" 'BEGIN { printf "%.3f", d / n }')
FRAMES=$(awk -v p="$PER" -v f="$FPS" 'BEGIN { n = int(p * f + 0.5); if (n < 1) n = 1; printf "%d", n }')

echo "مدة الصوت: ${DUR} ثانية | عدد الصور: $N | مدة كل صورة: ${PER} ثانية"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

i=0
for img in "${IMAGES[@]}"; do
  if [ $((i % 2)) -eq 0 ]; then
    # زووم داخل (الصورة بتقرّب)
    ZOOM="min(zoom+0.0010,1.12)"
  else
    # زووم خارج (الصورة بتبعد)
    ZOOM="if(lte(zoom,1.0),1.12,max(1.001,zoom-0.0010))"
  fi
  ffmpeg -hide_banner -loglevel error -y -loop 1 -t "$PER" -i "$img" \
    -vf "scale=1620:2880:force_original_aspect_ratio=increase,crop=1620:2880,zoompan=z='${ZOOM}':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=${FRAMES}:s=1080x1920:fps=${FPS},format=yuv420p" \
    -frames:v "$FRAMES" -c:v libx264 -preset medium -crf 20 \
    "$TMP/part_$(printf '%03d' "$i").mp4"
  i=$((i+1))
done

# ترتيب المقاطع في ملف قايمة، وبعدين لحمهم مع الصوت
for f in "$TMP"/part_*.mp4; do printf "file '%s'\n" "$f"; done > "$TMP/list.txt"

ffmpeg -hide_banner -loglevel error -y -f concat -safe 0 -i "$TMP/list.txt" -i "$AUDIO" \
  -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart "$OUT"

echo "تم. الفيديو: $OUT"
