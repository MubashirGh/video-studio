# video-studio

هذا المستودع استوديو فيديو شخصي يعمل بالكود. المستخدم يكتب بالعربية، والفيديوهات عربية RTL.

- أي طلب فيديو أو مقطع أو ريلز أو أنيميشن: استخدم مهارة `video-director` (في `.claude/skills/`).
- إذا لم تجد مهارات grilling أو remotion-* أو earshot-earshot أو moodreel أو cinetic: شغّل `bash install.sh` مرة واحدة،
  ثم كمّل. السكربت يثبّت كل مهارة عند النسخة التي رُوجعت أمنيًا.
- المحركات الثقيلة (ComfyUI و VoiceStudio و Blender و Manim وأداة العمق) في مجلد الأدوات `%VIDEO_STUDIO_TOOLS%`
  (افتراضيًا `D:\video-studio-tools`). إذا كانت ناقصة على جهاز ويندوز فيه كرت شاشة: `setup-engines.ps1`.
- كل فيديو جديد في مجلد خاص تحت `videos/<اسم-قصير>/`، يبدأ بنسخة من `templates/health-card`.
- لا تطلب مفاتيح سرية أو توكنات في المحادثة. صوت ElevenLabs يمر عبر موصل ElevenLabs في claude.ai.
- لا تثبّت مستودعًا أو أداة أو نموذجًا جديدًا قبل فحص أمني وموافقة المستخدم، ثم سجّله في `docs/security-review-*.md`
  وثبّت نسخته في `install.sh` أو `setup-engines.ps1`.
- نزّل النماذج والبيئات الثقيلة في مجلد الأدوات لا على قرص النظام. لا تفتح جلسة Claude داخل `%VIDEO_STUDIO_TOOLS%\apps\*`.
