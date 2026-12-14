#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تحويل صوت الحلقة لملف سبتايتل SRT بتوقيت كل جملة (باستخدام faster-whisper).

الاستخدام:
    python3 make_subtitles.py <الصوت> <الخروج.srt> [الموديل]

مثال:
    python3 make_subtitles.py Audio/ep01-voice.mp3 Audio/ep01.srt small

الموديلات من الأصغر للأكبر: tiny, base, small, medium, large-v3
كل ما تكبر، الدقة تزيد والوقت يطول. ابدأ بـ small.

التسطيب (مرة واحدة):
    pip install faster-whisper
"""

import sys


def fmt_time(t):
    if t < 0:
        t = 0
    h = int(t // 3600)
    m = int((t % 3600) // 60)
    s = int(t % 60)
    ms = int(round((t - int(t)) * 1000))
    if ms >= 1000:
        s += 1
        ms -= 1000
    return "%02d:%02d:%02d,%03d" % (h, m, s, ms)


def main():
    if len(sys.argv) < 3:
        print("الاستخدام: python3 make_subtitles.py <الصوت> <الخروج.srt> [الموديل=small]")
        sys.exit(1)

    audio_path = sys.argv[1]
    out_path = sys.argv[2]
    model_name = sys.argv[3] if len(sys.argv) > 3 else "small"

    try:
        from faster_whisper import WhisperModel
    except ImportError:
        print("محتاج تسطّب faster-whisper الأول:")
        print("    pip install faster-whisper")
        sys.exit(1)

    print("بجهّز الموديل %s ... (أول مرة بينزّل الموديل من الإنترنت)" % model_name)
    model = WhisperModel(model_name, device="cpu", compute_type="int8")

    print("بسمع الصوت ...")
    segments, info = model.transcribe(
        audio_path,
        language="ar",
        word_timestamps=True,
        vad_filter=True,
    )

    # بنقسّم الكلام لسطور قصيرة مناسبة لشاشة الموبايل:
    # أقصى ٧ كلمات أو ٣.٥ ثانية للسطر، وبنقطع عند علامات الترقيم.
    MAX_WORDS = 7
    MAX_SECONDS = 3.5
    cues = []
    buf = []

    def flush():
        if not buf:
            return
        start = buf[0][0]
        end = buf[-1][1]
        text = " ".join(word for _, _, word in buf)
        if end <= start:
            end = start + 1.0
        cues.append((start, end, text))
        buf.clear()

    for seg in segments:
        words = getattr(seg, "words", None)
        if not words:
            text = (seg.text or "").strip()
            if text:
                cues.append((seg.start, max(seg.end, seg.start + 1.0), text))
            continue
        for w in words:
            word = (w.word or "").strip()
            if not word:
                continue
            if buf:
                too_long = (w.end - buf[0][0]) > MAX_SECONDS
                too_many = len(buf) >= MAX_WORDS
                if too_long or too_many:
                    flush()
            buf.append((w.start, w.end, word))
            if word.endswith(("؟", "!", ".", "،", ":", "؛")):
                flush()
    flush()

    with open(out_path, "w", encoding="utf-8") as fh:
        for i, (start, end, text) in enumerate(cues, 1):
            fh.write("%d\n%s --> %s\n%s\n\n" % (i, fmt_time(start), fmt_time(end), text))

    total = cues[-1][1] if cues else 0
    print("تم. عدد السطور: %d | مدة الكلام: %.1f ثانية" % (len(cues), total))
    print("الملف: %s" % out_path)
    print("افتح الملف وراجع العربي، وصحّح أي كلمة غلط قبل الحرق.")


if __name__ == "__main__":
    main()
