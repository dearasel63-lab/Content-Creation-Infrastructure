#!/usr/bin/env bash
# =============================================================
# upscale.sh
# بيكبّر الصورة بمضاعف (2 أو 3 أو 4) بجودة عالية من غير ذكاء اصطناعي.
#
# الاستخدام:
#   ./upscale.sh <صورة_داخل> <صورة_خارج> [المضاعف=2] [الشحذ=0.8]
#
# مثال:
#   ./upscale.sh Visuals/01.png Visuals/01-big.png 2
#   ./upscale.sh Visuals/01.png Visuals/01-big.png 3 1.2
#
# ملاحظة: ده تكبير عادي (lanczos + شحذ) سريع جدًا وشغال على أي جهاز.
# لو عايز تكبير بالذكاء الاصطناعي استخدم برنامج Upscayl (مجاني، في فولدر Visuals).
# =============================================================
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "الاستخدام: $0 <صورة_داخل> <صورة_خارج> [المضاعف=2] [الشحذ=0.8]"
  exit 1
fi

IN="$1"
OUT="$2"
mkdir -p "$(dirname "$OUT")"  # ينشئ فولدر الخروج لو مش موجود
SCALE="${3:-2}"
SHARP="${4:-0.8}"

if [ ! -f "$IN" ]; then echo "مش لاقي الصورة: $IN"; exit 1; fi

W=$(ffprobe -v error -select_streams v:0 -show_entries stream=width -of csv=p=0 "$IN")
H=$(ffprobe -v error -select_streams v:0 -show_entries stream=height -of csv=p=0 "$IN")
NW=$((W * SCALE))
NH=$((H * SCALE))

echo "المقاس القديم: ${W}×${H} | الجديد: ${NW}×${NH}"

ffmpeg -hide_banner -loglevel error -y -i "$IN" \
  -vf "scale=${NW}:${NH}:flags=lanczos,unsharp=5:5:${SHARP}:5:5:0" "$OUT"

echo "تم. الصورة الجديدة: $OUT"
