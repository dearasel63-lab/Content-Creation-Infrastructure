#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تحويل ملف سبتايتل SRT لملف ASS مناسب لفيديو عمودي 1080×1920 بخط عربي.

الاستخدام:
    python3 srt_to_ass.py <الداخل.srt> <الخارج.ass> [اسم_الخط] [حجم_الخط] [المسافة_من_تحت]

مثال:
    python3 srt_to_ass.py Audio/ep01.srt Audio/ep01.ass Amiri 72 240

ليه ASS وليس SRT؟
لأن صيغة ASS بتحدد الخط والمقاس والمسافة من تحت بدقة، ومكتبة libass
(اللي ffmpeg بيستخدمها) بتظبط شكل الحروف العربية واتجاهها من اليمين للشمال.
"""

import os
import re
import shutil
import subprocess
import sys

HEADER = """[Script Info]
; الملف ده اتولد بسكربت Scripts/srt_to_ass.py
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes
YCbCr Matrix: TV.709

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Default,{font},{size},&H00FFFFFF,&H000000FF,&H00000000,&H80000000,0,0,0,0,100,100,0,0,1,4,0,2,80,80,{margin},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""

# لو الخط المطلوب مش متسطّب، السكربت بيدوّر على أي خط عربي متاح على الجهاز
# عشان السبتايتل ما يطلعش مربعات فاضية.
PREFERRED_FONTS = [
    "Amiri",
    "Noto Naskh Arabic",
    "Noto Kufi Arabic",
    "Traditional Arabic",
    "Simplified Arabic",
    "Segoe UI",
    "Tahoma",
    "Arial",
]


def installed_arabic_fonts():
    """بيرجّع أسماء الخطوط اللي بتدعم العربي على الجهاز (فاضي لو مش قادر يفحص)."""
    if not shutil.which("fc-list"):
        return []
    try:
        out = subprocess.run(
            ["fc-list", ":lang=ar", "family"],
            capture_output=True, text=True, timeout=15,
        ).stdout
    except Exception:
        return []
    names = set()
    for line in out.splitlines():
        for part in line.split(","):
            part = part.strip()
            if part:
                names.add(part)
    return sorted(names)


def resolve_font(requested):
    """لو الخط المطلوب مش موجود، بيرجّع أفضل خط عربي متاح."""
    available = installed_arabic_fonts()
    if not available:
        return requested, None
    low = {name.lower() for name in available}
    if requested.lower() in low:
        return requested, None
    for candidate in PREFERRED_FONTS:
        if candidate.lower() in low:
            return candidate, requested
    return available[0], requested


TIME_RE = re.compile(
    r"(\d+):(\d{1,2}):(\d{1,2})[,.](\d{1,3})\s*-->\s*(\d+):(\d{1,2}):(\d{1,2})[,.](\d{1,3})"
)
TAG_RE = re.compile(r"<[^>]+>")


def to_seconds(h, m, s, ms):
    return int(h) * 3600 + int(m) * 60 + int(s) + int(ms.ljust(3, "0")) / 1000.0


def ass_time(seconds):
    if seconds < 0:
        seconds = 0
    h = int(seconds // 3600)
    m = int((seconds % 3600) // 60)
    s = seconds % 60
    return "%d:%02d:%05.2f" % (h, m, s)


def clean_text(raw, rtl=False):
    text = TAG_RE.sub("", raw)
    # الأقواس المعقوفة في ASS معناها أوامر تنسيق، فبنشيلها من النص
    text = text.replace("{", "").replace("}", "")
    lines = [ln.strip() for ln in text.replace("\r", "").split("\n")]
    lines = [ln for ln in lines if ln]
    if rtl:
        lines = ["\u200f" + ln for ln in lines]
    return "\\N".join(lines)


def parse_srt(path):
    with open(path, "r", encoding="utf-8-sig", errors="replace") as fh:
        content = fh.read().replace("\r\n", "\n")
    cues = []
    for block in re.split(r"\n\s*\n", content):
        block = block.strip("\n")
        if not block.strip():
            continue
        match = TIME_RE.search(block)
        if not match:
            continue
        start = to_seconds(*match.group(1, 2, 3, 4))
        end = to_seconds(*match.group(5, 6, 7, 8))
        text = block[match.end():].strip("\n")
        if end <= start:
            end = start + 1.0
        cues.append((start, end, text))
    return cues


def main():
    if len(sys.argv) < 3:
        print("الاستخدام: python3 srt_to_ass.py <الداخل.srt> <الخارج.ass> [الخط=Amiri] [الحجم=72] [المسافة=240]")
        sys.exit(1)

    src = sys.argv[1]
    dst = sys.argv[2]
    font = sys.argv[3] if len(sys.argv) > 3 else "Amiri"
    size = sys.argv[4] if len(sys.argv) > 4 else "72"
    margin = sys.argv[5] if len(sys.argv) > 5 else "240"
    rtl = os.environ.get("SRT_RTL", "") == "1"

    if not os.path.isfile(src):
        print("مش لاقي الملف: %s" % src)
        sys.exit(1)

    font, replaced_from = resolve_font(font)
    if replaced_from:
        print("تنبيه: الخط %s مش متسطّب على الجهاز، فهستخدم %s بدله." % (replaced_from, font))

    cues = parse_srt(src)
    if not cues:
        print("مفيش جُمَل في الملف. تأكد إنه SRT فيه توقيتات زي 00:00:01,000 --> 00:00:03,000")
        sys.exit(1)

    out = [HEADER.format(font=font, size=size, margin=margin)]
    written = 0
    for start, end, text in cues:
        body = clean_text(text, rtl=rtl)
        if not body:
            continue
        out.append(
            "Dialogue: 0,%s,%s,Default,,0,0,0,,%s\n"
            % (ass_time(start), ass_time(end), body)
        )
        written += 1

    with open(dst, "w", encoding="utf-8") as fh:
        fh.write("".join(out))

    print("تم. عدد الجُمَل: %d | الملف: %s" % (written, dst))
    print("الخط: %s | الحجم: %s | المسافة من تحت: %s" % (font, size, margin))


if __name__ == "__main__":
    main()
