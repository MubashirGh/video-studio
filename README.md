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
في آخر التثبيت يشتغل فحص يتأكد أن كل شيء يعمل وأن الثقيل كله على D. وتقدر تعيده متى شئت:
`powershell -ExecutionPolicy Bypass -File tools\check-studio.ps1`

**المحركات الثقيلة على ويندوز (كرت شاشة):** شغّل `powershell -ExecutionPolicy Bypass -File setup-engines.ps1`.
يثبّت في `D:\video-studio-tools`: ComfyUI مع LTX-Video و Wan 2.1، و VoiceStudio (صوت عربي محلي)،
و Blender 5.3 مع Blender MCP، و Manim، و vork، و EffectCraft، و Motion Canvas،
و earshot كاملًا مع faster-whisper و Piper. كل شيء عند النسخة المفحوصة في
`docs/security-review-2026-11-29.md`، وقياس الاستخدام موقوف.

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
| VoiceStudio المحلي | أفضل عربي محلي (فصحى ولهجات) بلا رصيد، على كرت الشاشة. نموذجه غير تجاري: للاستخدام الشخصي |
| صوت مجاني محلي | Piper بصوت عربي (مثبّت مع المحركات، أو `--with-local-voice`) |
| مزوّد آخر | برنامج أو مستودع تسميه، بعد فحص أمني |
| تسجيلك | ترفع الملف |

كلها تنتهي بملفين: `voice/voice.wav` و `voice/words.json`، فتظهر النصوص لحظة نطقها.

## المحتويات

- `.claude/skills/video-director/`: مهارة المخرج (وضع سريع، وبوابة لغوية قبل الصوت، وميزانية مؤثرات، وإيماءات شرح).
- `install.sh`: يثبّت المهارات (أكثر من 50)، كل واحدة عند النسخة التي رُوجعت أمنيًا، مع earshot و Moodreel و rea-video.
- `setup-engines.ps1`: المحركات الثقيلة على ويندوز في `D:\video-studio-tools`.
- `templates/health-card/`: مشروع Remotion جاهز: `src/Moves.tsx` (الحركات)، و `src/Annotate.tsx` (إيماءات الشرح بـ Rough.js)،
  والخط، ومكتبات الحركة وثلاثي الأبعاد مثبّتة النسخ.
- `templates/motion-canvas/`: مشروع Motion Canvas جاهز.
- `tools/`: `comfy-ltx.py` و `comfy-wan.py` (لقطات مولّدة)، و `depth-parallax.py` (صورة إلى حركة كاميرا بعمق).
- `docs/toolkit.html`: جدول شامل لكل الأدوات. `docs/security-review-2026-11-29.md`: نتيجة الفحص الأمني.

## المهارات المثبتة

| المهارات | المصدر |
|---|---|
| grill-me، grilling | mattpocock/skills |
| 14 مهارة Remotion | remotion-dev/skills |
| hyperframes، hyperframes-cli، reverse-any-video | heygen-com/hyperframes |
| 8 مهارات GSAP | greensock/gsap-skills |
| earshot-earshot، earshot-real-sound + أداة earshot (مع الاستماع) | Leonxlnx/earshot |
| moodreel + الأداة في `MOODREEL_HOME` (افتراضيًا `D:\video-studio-tools\apps\moodreel`) | gnipbao/moodreel |
| anidoodle، papercraft، line-art-animation، lemo-opuscar | مستودعاتها |
| motion-design، sakuga-vfx، video-use | مستودعاتها |
| taste-skill، hallmark، unslop، theme-factory، web-artifacts-builder | مستودعاتها |
| cinetic، huashu-motion، video-explainer | Leonxlnx، alchaincyf، petergyang |
| anatomy، kubai-icons (3 أنماط)، pixelfx | wheresryan22، kubai087، patch-gg |
| rea-video + أداته، vork، impeccable | JuneYaooo، voyager-so، pbakaus |

لتحديث مهارة إلى نسخة أحدث: افحصها أولًا، ثم غيّر رقم النسخة (commit) في `install.sh` أو `setup-engines.ps1`.

## التحديث على جهاز آخر

المستودع على GitHub هو المرجع الوحيد. أي تعديل يُحفظ ويُرفع هنا، وكل جهاز يسحبه.

**جهاز جديد (ويندوز):**
1. شغّل `setup-windows.ps1`: يثبّت الأساسيات، وينسخ المستودع، ويثبّت المهارات.
2. شغّل `setup-engines.ps1` إذا فيه كرت شاشة: المحركات الثقيلة (عشرات الجيجات).

**جهاز مثبّت عليه سابقًا:** شغّل `setup-windows.ps1` مرة ثانية، فهو يسحب آخر نسخة (`git pull`) ثم يثبّت الناقص.
بعده `setup-engines.ps1`، وهو يتخطى الموجود.

**ملاحظات:**
- **مكان الأدوات:** إذا ما فيه قرص D:، تروح الأدوات إلى `%USERPROFILE%\video-studio-tools`. ولمكان آخر:
  `$env:VIDEO_STUDIO_TOOLS='E:\video-studio-tools'` قبل التشغيل.
- **كرت RTX 50:** شغّل `$env:TORCH_INDEX='cu128'` قبل `setup-engines.ps1`. باقي كروت NVIDIA تعمل بالإعداد الافتراضي.
- **ما لا يُرفع إلى GitHub:** مفاتيح الحسابات وتسجيلات الدخول (ElevenLabs، Hugging Face)، والنماذج والبيئات،
  ومجلد الفيديوهات `videos/`. هذي تُنشأ على كل جهاز.

## ملاحظات

- الاستخدام شخصي، وكل التراخيص تسمح به. Remotion مجاني للأفراد والشركات حتى 3 موظفين.
- **غير تجاري:** VoiceStudio (OmniVoice)، و Depth Anything V2 Large، وأدلة Lemo-Opuscar. لفيديو جهة عمل استخدم البدائل.
- **مرفوض بعد الفحص:** tldraw (علامة مائية إجبارية)، و @motion-canvas/ffmpeg. **محذوف:** Idol.
  **لم يُثبّت:** HunyuanVideo (45 جيجا ذاكرة كرت)، و 3d-model-anything (يحتاج آيفون برو)، و OpenMontage.
- **قياس الاستخدام موقوف** في كل الأدوات بمتغيرات في حساب المستخدم (القائمة في تقرير الفحص الأمني).

## الترخيص

كود هذا المستودع مرخّص بـ MIT (انظر `LICENSE`). الأدوات والمهارات التي يثبّتها تبقى على تراخيص أصحابها:
- خط Cairo: SIL Open Font License 1.1.
- Remotion: مجاني للأفراد والشركات الصغيرة، والشركات الأكبر تحتاج رخصة شركة ([الشروط](https://github.com/remotion-dev/remotion/blob/main/LICENSE.md)).
- نموذج VoiceStudio المحلي: للاستخدام الشخصي غير التجاري.
- بقية الأدوات: تراخيصها في `docs/toolkit.html` و `docs/security-review-2026-11-29.md`.
