# استوديو الفيديو

صنع فيديوهات عربية بالكود مع Claude: تكتب فكرتك، فيسألك خطوة بخطوة حتى يكتمل التصور،
ثم يبني الفيديو ويرسله لك MP4.

## الاستخدام

افتح جلسة Claude Code على هذا المستودع واكتب طلبك عادي:

> أبي فيديو عن رحلتنا للعُلا

مهارة **video-director** تشتغل تلقائيًا (أو اكتب `/video-director`) وتمشي معك بالترتيب:
الفكرة ← الشكل ← الأداة ← السكربت ← الصوت ← لقطات للموافقة ← الفيديو ← التعديلات.
عندك سؤال في أي لحظة؟ اسأله، يجاوبك ثم يكمل.

## التثبيت

**في الجلسات السحابية (claude.ai/code أو تبويب Code في تطبيق سطح المكتب):** البيئة
`video-studio` تشغّل `install.sh` تلقائيًا في بداية كل جلسة. لا تحتاج تسوي شيئًا.

**على ويندوز (مرة واحدة):** افتح PowerShell، والصق محتوى ملف `setup-windows.ps1` كاملًا.
يثبّت Git و Node.js و Python و ffmpeg و uv، وينسخ المستودع إلى `C:\Users\<اسمك>\video-studio`،
ثم يثبّت كل المهارات والأدوات. بعدها: تطبيق Claude ← Code ← Local ← مجلد `video-studio`.

**على macOS أو Linux:**

```bash
git clone https://github.com/MubashirGh/video-studio.git
```
```bash
bash video-studio/install.sh
```

المتطلبات: git، و Node.js 22+، و Python 3.11+، و ffmpeg. و uv اختياري (لـ Moodreel).

خيارات السكربت:
- `--project`: يثبّت المهارات داخل المشروع الحالي فقط.
- `--with-local-voice`: صوت عربي مجاني يعمل على الجهاز (Piper) وأداة توقيت الكلمات (faster-whisper).

## الصوت

| الخيار | الطريقة |
|---|---|
| ElevenLabs | عبر موصل ElevenLabs في claude.ai: يولّد الصوت ثم يعطي توقيت كل كلمة. مجرَّب |
| صوت مجاني محلي | Piper بصوت عربي، يحتاج `--with-local-voice` |
| مزوّد آخر | برنامج أو مستودع تسميه، بعد فحص أمني |
| تسجيلك | ترفع الملف |

كلها تنتهي بملفين: `voice/voice.wav` و `voice/words.json`، فتظهر النصوص لحظة نطقها.

## المحتويات

- `.claude/skills/video-director/`: مهارة المخرج.
- `install.sh`: يثبّت 43 مهارة، كل واحدة عند النسخة التي رُوجعت أمنيًا، مع earshot و Moodreel.
- `templates/health-card/`: مشروع Remotion جاهز فيه مكتبة الحركات `src/Moves.tsx` والخط والمؤثرات.
- `docs/toolkit.html`: جدول شامل لكل الأدوات. افتحه في المتصفح.

## المهارات المثبتة

| المهارات | المصدر |
|---|---|
| grill-me، grilling | mattpocock/skills |
| 14 مهارة Remotion | remotion-dev/skills |
| hyperframes، hyperframes-cli، reverse-any-video | heygen-com/hyperframes |
| 8 مهارات GSAP | greensock/gsap-skills |
| earshot-earshot، earshot-real-sound + أداة earshot | Leonxlnx/earshot |
| moodreel + الأداة في `~/moodreel` | gnipbao/moodreel |
| anidoodle، papercraft، line-art-animation، lemo-opuscar | مستودعاتها |
| motion-design، sakuga-vfx، video-use | مستودعاتها |
| taste-skill، hallmark، unslop، theme-factory، web-artifacts-builder | مستودعاتها |

لتحديث مهارة إلى نسخة أحدث: افحصها أولًا، ثم غيّر رقم النسخة (commit) في `install.sh`.

## ملاحظات

- الاستخدام شخصي، وكل التراخيص تسمح به. Remotion مجاني للأفراد والشركات حتى 3 موظفين.
- لم يُثبَّت عمدًا: Impeccable (يشغّل برنامجًا مغلقًا بعد كل تعديل)، و OpenMontage (ثقيل
  ويعتمد على خدمات مدفوعة). Blender MCP يحتاج Blender على جهازك.
