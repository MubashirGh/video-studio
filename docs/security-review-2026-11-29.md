# الفحص الأمني: 2026-11-29

فُحصت كل الأدوات هنا قبل تثبيتها: استنساخ وقراءة فقط عند commit محدد، بدون تشغيل.
ثم ثُبّتت عند نفس الـ commit (في `install.sh` و `setup-engines.ps1`). مكان كل شيء: `D:\video-studio-tools`.

## الحكم

| الأداة | النسخة / الـ commit | الرخصة | الحكم | ملاحظات |
|---|---|---|---|---|
| rea-video | 0d0d1e1 | Apache-2.0 | مقبول بملاحظات | مراجعه تطلب تثبيت ChatCut و capsule-cinema بأمر `curl \| sh` أو `irm \| iex`: ممنوع تشغيلها |
| awesome-opus5-5-videos | 92aee2f | MIT (والأوامر لأصحابها) | مقبول، مرجع فقط | ليست مهارة |
| EffectCraft | v0.26.0 portable (SHA256 مطابق) | MIT أو Apache-2.0 | مقبول بملاحظات | خادم MCP غير مفعّل |
| pixelfx | 5294518 | MIT | مقبول بملاحظات | يعرض النشر على patch.gg: ممنوع تشغيله |
| anatomy | 1482e84 | MIT | مقبول بملاحظات | النشر في معرضه بموافقة صريحة فقط |
| kubai-icons | 9875874 | متاح المصدر (والأيقونات MIT) | مقبول بملاحظات | لا يُعاد توزيع نسخة معدّلة من المهارة |
| video-explainer | be2f729 | MIT | مقبول بملاحظات | سكربت `scripts/py` يفترض مسارات لينكس، وقد يحتاج تعديلًا على ويندوز |
| huashu-motion | f4f38bf | MIT | مقبول بملاحظات | يحتاج المستودع كاملًا، والكاش على D: |
| mg-styles-15 | 51703de | MIT | مقبول، مرجع فقط | ليست مهارة |
| cinetic | 9525231 | MIT | مقبول بملاحظات | الصور المجلوبة قد تكون CC-BY وتحتاج ذكر المصدر |
| vork | v0.6.3 (SHA256 مطابق) | رخصة معاينة (متاح المصدر) | مقبول بملاحظات | **لا يرندر على GTX 1070** (يحتاج ray queries) |
| design.md | db977b3، والأداة @0.4.0 | Apache-2.0 | مقبول | مرجع ومدقق |
| impeccable | 89dd7ea | Apache-2.0 | مقبول بملاحظات | قياس الاستخدام موقوف بمتغيرات؛ لا تشغّل `impeccable hooks on` |
| roughjs 4.6.6، motion 14.14.0، animejs 4.5.0، three 0.187.0، @react-three/fiber 9.8.2، three.quarks + quarks.core 0.18.0، tweakpane 4.0.5، @babylonjs/core 9.38.0، @theatre/core 0.7.2 | — | MIT / Apache-2.0 | مقبول | بلا سكربتات تثبيت |
| @theatre/studio 0.7.2 | — | AGPL-3.0 | مقبول بملاحظات | يتصل بـ updates.theatrejs.com؛ للتأليف فقط |
| Motion Canvas 3.17.2 | — | MIT | مقبول بملاحظات | بدون @motion-canvas/ffmpeg |
| **tldraw** | 5.6.2 | رخصة خاصة | **مرفوض** | علامة مائية في الإطارات، ويمنع الإنتاج |
| **@motion-canvas/ffmpeg** | 3.17.2 | — | **مرفوض** | ملفات ffmpeg قديمة ومكتبة متروكة |
| Manim | 0.22.1 | MIT | مقبول بملاحظات | فحص التحديث موقوف (`notify_outdated_version = False`) |
| ComfyUI | 892d255 + torch 2.14.1+cu126 | GPL-3.0 | مقبول بملاحظات | دائمًا `--offline`، ولا عقد إضافية |
| LTX-Video 2B distilled 0.9.8 | HF 8984fa2 (sha256 مطابق) | LTXV Open Weights | مقبول بملاحظات | مجاني تحت 10 ملايين دولار إيراد سنوي |
| Wan 2.1 T2V-1.3B | HF d625832 (sha256 مطابق) | Apache-2.0 | مقبول | — |
| VoiceStudio | f5265dd، من المصدر | AGPL-3.0؛ نموذج OmniVoice: CC-BY-NC | مقبول بملاحظات | غير تجاري؛ لا `setup.py`؛ قياس الاستخدام موقوف |
| Blender 5.3.0 | zip (sha256 مطابق) | GPL | مقبول | — |
| mcp-for-blender | 3b8cb5d | GPL-3.0 | مقبول بملاحظات | قياس الاستخدام **مفعّل افتراضيًا**: أُوقف بملف config وبمتغيرات، وفحص التحديث موقوف |
| Depth Anything V2 **Small** | HF 5426e4f (model.safetensors sha256 3152477c…) | Apache-2.0، بلا طلب وصول | مقبول | أوزان safetensors فقط (99 ميجا) بلا كود؛ يعمل بصنف `DepthAnythingForDepthEstimation` المدمج في transformers 5.24.1 الموجود في بيئة comfyui، بلا `trust_remote_code` ولا حزمة جديدة. نسخة Large (HF 7581137، sha256 4e01e34e…) نُزّلت أيضًا بموافقة المستخدم للفيديو الشخصي فقط (CC-BY-NC). Base لم تُنزّل |
| idol-sdk | 52e558a | Apache-2.0 | مقبول أمنيًا، ثم **حُذف** بقرار المستخدم | يحتاج نموذج DINOv3 المقيّد ببيانات شخصية لـ Meta |
| HunyuanVideo، 3d-model-anything | — | — | لم يُثبّتا | 45 جيجا ذاكرة كرت، وآيفون برو |

## متغيرات إيقاف قياس الاستخدام (مضبوطة في حساب المستخدم)

`DO_NOT_TRACK=1`، `HYPERFRAMES_NO_TELEMETRY=1`، `REMOTION_DISABLE_TELEMETRY=1`، `HF_HUB_DISABLE_TELEMETRY=1`،
`GRADIO_ANALYTICS_ENABLED=False`، `IMPECCABLE_NO_TELEMETRY=1`، `IMPECCABLE_NO_UPDATE_CHECK=1`،
`VORK_NO_UPDATE_NOTIFIER=1`، `DISABLE_TELEMETRY=true`، `BLENDER_MCP_DISABLE_TELEMETRY=true`،
`BLENDERMCP_NO_UPDATE_CHECK=1`، `OMNIVOICE_ANALYTICS_DISABLED=1`.
