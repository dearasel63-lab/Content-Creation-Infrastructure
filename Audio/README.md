# Audio — الصوت: من نص لكلام، ومن كلام لنص

كل أدوات الفولدر ده مجانية ومفتوحة المصدر، وبعضها بيشتغل على جهازك بدون إنترنت.

## ١) edge-tts — تحويل النص لكلام عربي سريع

بيحوّل النص المكتوب لصوت عربي طبيعي في ثواني، من غير كارت شاشة ومن غير مفتاح API.

- اللينك: https://github.com/rany2/edge-tts
- الرخصة: GPL-3.0
- مكانه في شغلك: ده أسرع طريق للتعليق الصوتي في الحلقات. الأصوات المصرية المتاحة منه: `ar-EG-SalmaNeural` (صوت ست) و`ar-EG-ShakirNeural` (صوت راجل).

```bash
pip install edge-tts
edge-tts --voice ar-EG-SalmaNeural --file script.txt --write-media ep01-voice.mp3
```

ملاحظة بصراحة: الأصوات دي بتيجي من خدمة مايكروسوفت المجانية، فمحتاج إنترنت وقت التوليد، وممكن الخدمة تتغيّر في أي وقت. الكود نفسه مفتوح ومجاني.

## ٢) piper (piper1-gpl) — كلام على جهازك بدون إنترنت

بيحوّل النص لكلام على جهازك بالكامل، سريع وخفيف، وفيه أصوات عربية جاهزة.

- اللينك: https://github.com/OHF-Voice/piper1-gpl
- الرخصة: GPL-3.0
- مكانه في شغلك: لما تكون مش متصل بالنت أو عايز نفس الصوت بالظبط في كل حلقة. الأصوات العربية المتاحة: `ar_JO-kareem-low` و`ar_JO-kareem-medium` و`ar_JO-clartts-medium`.

```bash
pip install piper-tts
```

## ٣) coqui-ai-TTS (فرع idiap) — تقليد الصوت

بيقلّد صوت حد من تسجيل قصير (حوالي ٦ ثواني) ويقرأ بيه أي نص، وموديل XTTS v2 بيدعم العربي.

- اللينك: https://github.com/idiap/coqui-ai-TTS
- الرخصة: MPL-2.0
- مكانه في شغلك: لما تحب الحلقة تكون بصوتك أنت من غير ما تسجّل كل حلقة من جديد. سجّل دقيقة من صوتك مرة واحدة، وبعدها اكتب النص بس.

```bash
pip install coqui-tts
```

```python
from TTS.api import TTS
tts = TTS("tts_models/multilingual/multi-dataset/xtts_v2")
tts.tts_to_file(text="أهلاً بيكم في حلقة جديدة", speaker_wav="my_voice.wav", language="ar", file_path="ep01.wav")
```

ملاحظة بصراحة: بيشتغل على المعالج العادي، لكن أسرع بكتير لو عندك كارت شاشة. والمستودع الأصلي بتاع Coqui بطّل التطوير، فبنستخدم الفرع النشط.

## ٤) faster-whisper — من كلام لنص بتوقيت كل كلمة

بيحوّل الكلام العربي لمكتوب، وبيقول كل كلمة بدأت وانتهت في أي ثانية.

- اللينك: https://github.com/SYSTRAN/faster-whisper
- الرخصة: MIT
- مكانه في شغلك: ده اللي بيطلّع السبتايتل. التوقيت الدقيق لكل كلمة هو اللي بيخلّي السبتايتل يطلع مع الصوت مظبوط. السكربت الجاهز `Scripts/make_subtitles.py` بيستخدمه.

```bash
pip install faster-whisper
python3 Scripts/make_subtitles.py ep01-voice.mp3 ep01.srt small
```

الموديلات: `tiny` و`base` و`small` و`medium` و`large-v3`. كل ما تكبر، الدقة تزيد والسرعة تقل. ابدأ بـ `small`.

## أي واحد أختار؟

| الحالة | الأداة |
|---|---|
| عايز أسرع نتيجة بجودة كويسة | edge-tts |
| عايز الحلقة بصوتي | coqui-ai-TTS (XTTS) |
| مش عندي إنترنت أو عايز نفس الصوت دايمًا | piper |
| عايز السبتايتل | faster-whisper |
