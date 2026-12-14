#!/usr/bin/env bash
# =============================================================
# check_setup.sh
# فحص سريع: هل الأدوات اللي السكربتات محتاجاها متسطّبة على الجهاز؟
# الاستخدام: ./check_setup.sh
# =============================================================
set -uo pipefail

ok=0
missing=0

check_cmd() {
  local cmd="$1" label="$2" hint="$3"
  if command -v "$cmd" >/dev/null 2>&1; then
    printf '  [تمام] %-12s %s\n' "$cmd" "$label"
    ok=$((ok+1))
  else
    printf '  [ناقص] %-12s %s\n' "$cmd" "$label"
    printf '           التسطيب: %s\n' "$hint"
    missing=$((missing+1))
  fi
}

check_py() {
  local module="$1" label="$2" hint="$3"
  if python3 -c "import $module" >/dev/null 2>&1; then
    printf '  [تمام] %-12s %s\n' "$module" "$label"
    ok=$((ok+1))
  else
    printf '  [ناقص] %-12s %s\n' "$module" "$label"
    printf '           التسطيب: %s\n' "$hint"
    missing=$((missing+1))
  fi
}

echo "أدوات أساسية (من غيرها مفيش فيديو):"
check_cmd ffmpeg "تجميع الفيديو وحرق السبتايتل" "sudo apt install ffmpeg  أو  نزّل نسخة ويندوز من ffmpeg.org"
check_cmd ffprobe "قراءة مدة ومقاس الملفات" "بييجي مع ffmpeg"
check_cmd python3 "تشغيل سكربتات بايثون" "sudo apt install python3"

echo
echo "أدوات اختيارية (على حسب اللي بتستخدمه):"
check_py faster_whisper "تحويل الكلام لسبتايتل" "pip install faster-whisper"
check_cmd edge-tts "تحويل النص لصوت عربي" "pip install edge-tts"
check_cmd piper "كلام على الجهاز بدون إنترنت" "pip install piper-tts"
check_cmd auto-editor "قص السكات تلقائيًا" "pip install auto-editor"

echo
echo "خطوط عربية على الجهاز:"
if command -v fc-list >/dev/null 2>&1; then
  fonts=$(fc-list :lang=ar family 2>/dev/null | sort -u | head -5)
  if [ -n "$fonts" ]; then
    printf '%s\n' "$fonts" | sed 's/^/  - /'
  else
    echo "  مفيش خط عربي متسطّب. سطّب خط Amiri أو Noto Naskh Arabic."
  fi
else
  echo "  مش قادر أفحص الخطوط (أداة fc-list مش موجودة). اتأكد إن عندك خط عربي زي Amiri."
fi

echo
echo "النتيجة: $ok تمام | $missing ناقص"
if [ "$missing" -gt 0 ]; then
  echo "سطّب الناقص وبعدين جرّب تاني."
else
  echo "كله جاهز."
fi
