# Zakerly – خطة تنفيذ المرحلة الثانية

آخر تحديث: 2026-12-03 · الحالة: مسودة للمراجعة قبل البدء

الخطة دي هي النسخة التقنية من عرض العميل (`docs/client-proposal/zakerly-phase2-proposal.pdf`)، بنفس الخمس مراحل ونفس المدد (27 يوم عمل).

| # | المرحلة | المدة | يعتمد على |
|---|---|---|---|
| 0 | تجهيز قبل البدء | نصف يوم | — |
| 1 | نظام الـ Coins وتعديل طرق الدفع | 5 أيام | 0 |
| 2 | تطوير الـ AI | 8 أيام | 1 |
| 3 | اتعلم مهارة جديدة | 6 أيام | 2 |
| 4 | تابع أبناءك | 5 أيام | 1 |
| 5 | الاختبار النهائي والنشر (السيرفر + Google Play) | 3 أيام | الكل |

## الوضع الحالي في الكود (اللي الخطة مبنية عليه)

- **الاشتراك:** `User.plan` (`free`/`premium`) + `premiumUntil`، و`PremiumGuard` بيقفل `ai.controller.ts` و`ai-files.controller.ts` بس. الدفع Paymob فقط (شهري/سنوي)، والأسعار من `platform-settings`.
- **حدود الباقة المجانية:** `freeSubjectLimit` في `subjects.service.ts`، وحدود الـ AI بالساعة والشهر في `ai-rate-limiter.service.ts` (Redis).
- **الـ AI:** نوع واحد من الـ jobs (study pack) بيطلع 3 أنواع artifacts: `summary` و`flashcards` و`questions`. المصادر: صور (Textract OCR ثم موديل OpenAI-compatible) وPDF (Gemini مباشرة، والملف متخزن في GridFS). مفيش صوت، ولا اختبار تفاعلي، ولا شرح، ولا حل مسائل، ولا تصدير PDF.
- **المواد:** `Subject` + `Chapter` (فيها `completed`) + `StudySchedule` (وقت، أيام، تذكير) + `ScheduleCompletion`. يعني 70% من «اتعلم مهارة» موجود كبنية.
- **النقاط:** `User.totalPoints` (مهام) + `Streak.points` (milestones).
- **الأدمن:** صفحات `PlatformSettingsPage` و`PaymentsPage` و`SubscriptionsPage` و`AiSettingsPage` و`UserDetailPage` موجودة.

---

## المرحلة 0: تجهيز قبل البدء

1. **رفع تعديلات السيرفر على GitHub.** السيرفر عليه تعديلات Paymob (reconciliation + checkout attempts) مش موجودة في الريبو، وهي الآن مطبقة محلياً بدون commit. المرحلة 1 هتعدل نفس الملفات، فلازم تتعمل لها commit و PR الأول، وبعدها السيرفر يبقى `git status` نضيف.
2. **إجابات العميل على الأسئلة المفتوحة** (آخر الملف)، خصوصاً طرق الدفع وشكل الباقات.
3. **Branch لكل مرحلة:** `feat/coins`، `feat/ai-v2`، `feat/skills`، `feat/parents`.

---

## المرحلة 1: نظام الـ Coins وتعديل طرق الدفع (5 أيام)

**الفكرة:** نلغي فكرة free/premium. كل الخصائص مفتوحة للكل، والـ AI بس هو اللي بيستهلك Coins.

### Backend

موديول جديد `modules/coins`:

| Collection | الحقول الأساسية |
|---|---|
| `coin_packages` | `nameAr`, `nameEn`, `priceCents`, `currency`, `coins`, `isActive`, `sortOrder`, `badge` (اختياري: «الأكثر مبيعاً») |
| `coin_transactions` (ledger) | `userId`, `type` (`purchase`/`grant`/`spend`/`refund`/`admin_adjust`), `amount` (بالسالب للخصم), `balanceAfter`, `feature`, `refId`, `idempotencyKey` (unique) |

- الرصيد في `User.coinBalance` (رقم، default 0). الخصم بعملية واحدة atomic: `updateOne({_id, coinBalance: {$gte: cost}}, {$inc: {coinBalance: -cost}})`. لو مرجعش تعديل يبقى الرصيد مش كافي. كده مفيش race condition ولا رصيد بالسالب.
- كل حركة بتتسجل في الـ ledger بـ `idempotencyKey` فريد (مثلاً `spend:<jobId>` أو `purchase:<paymobTxId>`)، فالـ webhook لو اتكرر مش هيضيف Coins مرتين.
- **تكلفة الخصائص:** حقل `aiFeatureCosts` في `platform_settings`: `{ study_pack, exam_questions, quiz, explain, solve, audio_surcharge }`، وحقل `welcomeCoins` للمستخدم الجديد. الاتنين يطلعوا في `GET /platform-settings/public`.
- **Endpoints:**
  - `GET /coins/packages` · `GET /coins/balance` · `GET /coins/transactions?cursor=`
  - Admin: CRUD للباقات، `POST /admin/users/:id/coins/adjust` (بسبب إجباري ويتسجل في الـ audit log).

**تعديل الدفع (Paymob):**
- `POST /paymob/checkout` ياخد `packageId` بدل `plan`. `paymob-checkout-attempt.schema.ts`: نضيف `packageId` و`coins`، ونخلي `plan` اختياري للسجلات القديمة.
- `verifyAmount` في `paymob.service.ts` يقارن بسعر الباقة بدل السعر الشهري/السنوي.
- الـ webhook و`confirm-sdk` و`reconcile` ينادوا `CoinsService.creditPurchase()` بدل `subscriptionsService.applyEvent()`.
- `payment-event.schema.ts`: نضيف `packageId` و`coins`.
- **طرق الدفع الجديدة «حسب الاتفاق»:** تتحدد بعد رد العميل (السؤال 1). لو المقصود محافظ إلكترونية/فوري عن طريق Paymob، فده integration IDs إضافية في نفس الـ flow. لو بوابة تانية، ده شغل زيادة.

**فتح الخصائص:**
- نشيل `PremiumGuard` من كنترولرز الـ AI ونحط `CoinsGuard`/منطق الخصم في الـ service.
- نشيل فحص `freeSubjectLimit` من `subjects.service.ts`.
- `ai-rate-limiter`: نلغي الحد الشهري (الـ Coins هي الحد)، ونسيب الحد بالساعة كحماية من سوء الاستخدام.
- **الخصم والاسترجاع:** الخصم وقت إنشاء الـ job (`AiJob.coinCost` + `coinTxId`). لو الـ job فشل، الـ worker يعمل `refund` تلقائي بـ `idempotencyKey = refund:<jobId>`.

**Migration (سكريبت مرة واحدة):**
- `coinBalance = welcomeCoins` لكل المستخدمين الحاليين.
- المشتركين الـ premium الحاليين ياخدوا منحة تعويضية (العدد من العميل، السؤال 3).
- جداول `subscriptions` تفضل للقراءة بس (سجل تاريخي). `GET /subscription/me` يفضل شغال عشان النسخ القديمة من التطبيق ما تقعش.

### Flutter (`focusly/`)

- `features/subscription` → `features/coins`: صفحة **متجر الـ Coins** بدل `paywall_page.dart` (كروت الباقات)، وصفحة **المحفظة** (الرصيد + سجل الحركات).
- شيل `core/premium/premium_status.dart` وكل الـ gating المبني عليه.
- Chip للرصيد في الـ home وفي `ai_notes_hub_page.dart`. كل زر AI مكتوب عليه تكلفته.
- Bottom sheet «رصيدك مش كافي» بزر يودي للمتجر، وبيظهر لما السيرفر يرجع `402 INSUFFICIENT_COINS`.
- بعد الدفع: `reconcile` ثم تحديث الرصيد.

### Admin (`focaly-admin/`)

- صفحة جديدة **Packages** (CRUD + تفعيل/إيقاف + ترتيب).
- `PlatformSettingsPage`: جدول تكلفة كل خاصية AI + `welcomeCoins`. نشيل حقول السعر الشهري/السنوي وحدود الباقة المجانية.
- `UserDetailPage`: الرصيد + سجل الحركات + تعديل يدوي.
- `PaymentsPage`: عمود الباقة وعدد الـ Coins.

### اختبارات

- Unit: خصم متزامن (طلبين في نفس اللحظة برصيد يكفي واحد بس)، idempotency للـ webhook، refund عند فشل الـ job، `verifyAmount` بسعر الباقة.
- تعديل `paymob-webhook-security.spec.ts` و`paymob-reconciliation.spec.ts` على الـ flow الجديد.

**معيار القبول:** شراء باقة يزود الرصيد مرة واحدة بالظبط، استخدام AI يخصم التكلفة المحددة، تغيير التكلفة من الأدمن يظهر في التطبيق بدون تحديث.

---

## المرحلة 2: تطوير الـ AI (8 أيام)

### Backend (`modules/ai`)

**تعميم الـ job:**
- `AiJob.type`: `study_pack` (الحالي) | `exam_questions` | `quiz` | `explain` | `solve`.
- حقول جديدة: `audioKeys[]`، `sourceJobId` (عشان يعمل اختبار أو أسئلة على ملف اترفع قبل كده من غير ما يرفعه تاني)، `coinCost`، `coinTxId`.
- `POST /ai/jobs` عام بالـ `type`. `POST /ai/notes/jobs` يفضل كـ alias لـ `study_pack` للتوافق.
- `AiArtifact.type` يزيد: `exam_questions`، `quiz`، `explanation`، `solution`.

**المصادر:**

| المصدر | المعالجة |
|---|---|
| PDF | زي ما هو (Gemini، GridFS) |
| صوت (جديد) | رفع على GridFS عن طريق `ai-files.controller.ts` (mp3/m4a/wav/ogg، حد أقصى ~20MB أو 30 دقيقة)، ويتبعت لـ Gemini كـ `inline_data` بنفس مسار الـ PDF. مفيش provider جديد. |
| صورة | `study_pack` يفضل Textract → موديل نصي. `explain` و`solve` الصورة تروح للموديل مباشرة (vision) لأن الـ OCR بيبوظ المعادلات والرسومات. |

**الخصائص الجديدة:**
- **أسئلة الامتحان المتوقعة** (`exam_questions`): أسئلة مقالية وقصيرة مع إجابات نموذجية، مرتبة بالأهمية.
- **اختبار تفاعلي** (`quiz`): JSON فيه أسئلة MCQ وصح/غلط، لكل سؤال `options`، `correctIndex`، `explanation`. Collection جديدة `quiz_attempts` (`userId`, `artifactId`, `answers[]`, `score`, `total`). التصحيح على السيرفر. Endpoints: `POST /ai/quizzes/:artifactId/attempts` و`GET /ai/quizzes/:artifactId/attempts`.
- **اشرحلي** (`explain`): شرح مبسط بلغة المصدر (Markdown)، مع أمثلة.
- **حل لي** (`solve`): حل خطوة بخطوة (Markdown + LaTeX للمعادلات) والإجابة النهائية في الآخر.
- Prompt لكل نوع في ملف منفصل `modules/ai/prompts/`، و`ai.worker.ts` (646 سطر) يتقسم لـ handler لكل نوع بدل ما يكبر أكتر.
- الخصم/الاسترجاع بالـ Coins من المرحلة 1، مع `audio_surcharge` لو المصدر صوت.

**ملف الـ PDF للملخص:** يتولد **في التطبيق** (Flutter `pdf` + `printing`) بخط Cairo ودعم RTL. السبب: مفيش حمل على السيرفر (puppeteer تقيل على الـ VPS)، وبيشتغل offline، وبيفتح share sheet مباشرة.

### Flutter (`features/ai`)

- إعادة تصميم `ai_notes_hub_page.dart`: خمس أزرار رئيسية (لخّصلي · أسئلة امتحان · اختبرني · اشرحلي · حل لي) وكل زر عليه تكلفته.
- Source picker موحد: كاميرا، معرض، ملف PDF، ملف صوتي (`file_picker` موجود).
- صفحات جديدة: **Quiz player** (سؤال بسؤال) + **صفحة النتيجة** (الدرجة ومراجعة الأخطاء بالشرح)، **عارض الشرح/الحل** (`flutter_markdown` + `flutter_math_fork`).
- `ai_artifact_viewer_page.dart`: زر «تحميل PDF» للملخص والـ Flash Cards والأسئلة، وزر «اختبرني على الملف ده» (بيستخدم `sourceJobId`).
- Packages جديدة: `pdf`, `printing`, `flutter_markdown`, `flutter_math_fork`.

### Admin

- `AiSettingsPage`: prompt override لكل نوع job، وحدود الصوت (الحجم/المدة).

### اختبارات

- Unit: parsing لـ JSON الاختبار (ومنها الـ output المقطوع)، التصحيح، ملكية `sourceJobId`، رفض ملف صوت أكبر من الحد.
- يدوي: ملف عربي، ملف إنجليزي، صورة بخط اليد، مسألة رياضة فيها كسور وجذور، تسجيل صوتي 10 دقايق.

**معيار القبول:** كل نوع مصدر (ملف/صورة/صوت) يطلع ملخص + Flash Cards + أسئلة، الـ PDF يفتح بعربي سليم، الاختبار يتصحح صح، وكل خاصية تخصم تكلفتها وترجعها لو فشلت.

---

## المرحلة 3: اتعلم مهارة جديدة (6 أيام)

**الفكرة:** الكورس هو `Subject` بنوع مختلف، مش موديول جديد. كده الفصول والجدول والتذكير والـ AI كلهم يشتغلوا من غير تكرار كود.

### Backend

- `Subject`: نضيف `kind: 'academic' | 'skill'` (default `academic`) و`description`. فلتر `?kind=` في `GET /subjects`، والقايمة العادية ترجع `academic` بس عشان الكورسات ما تختلطش بالمواد.
- الفصول: `Chapter` زي ما هو (`completed` + `progressPercent` محسوب).
- الجدول: `StudySchedule` زي ما هو (وقت البداية، المدة = `endAt - startAt`، الأيام، التذكير).
- **النقاط (الجديد الفعلي):**
  - `pointsPerSession` و`pointsPerChapter` في `platform_settings`.
  - عند تسجيل `ScheduleCompletion` أو إتمام فصل: `$inc` على `User.totalPoints` + event للـ streak. الحماية من التكرار: unique index على `(scheduleId, date)` في `schedule_completions`، وللفصل نمنح النقاط مرة واحدة بس (`Chapter.pointsAwarded`)، فإلغاء الإتمام وإعادته ما يديش نقاط تاني.
  - الـ response يرجع `pointsEarned` عشان التطبيق يعرضها.
- الـ AI: شغال تلقائي لأن الـ jobs والـ artifacts مربوطة بـ `subjectId`/`chapterId`.

### Flutter

- Feature جديدة `features/skills` (بتعيد استخدام repositories المواد):
  - مدخل من الـ home: كارت «اتعلم مهارة جديدة».
  - صفحة تعريفية بوصف الخدمة (أول مرة) ثم قايمة الكورسات.
  - إضافة كورس (الاسم + وصف اختياري + لون/أيقونة).
  - صفحة الكورس: الفصول مع نسبة الإتمام، جدول المذاكرة (إعادة استخدام `subject_study_schedule_section.dart`)، وتبويب AI بكل خصائص المرحلة 2.
  - Animation/Toast «+10 نقاط» بعد كل جلسة أو فصل.
- Routes: `/skills`، `/skills/:id`.

### Admin

- `PlatformSettingsPage`: حقول النقاط. `AnalyticsPage`: عدد الكورسات (اختياري).

**معيار القبول:** إنشاء كورس بفصول وجدول، التذكير يوصل في ميعاده، النقاط تتضاف مرة واحدة لكل جلسة/فصل، والـ AI شغال من جوه الكورس.

---

## المرحلة 4: تابع أبناءك (5 أيام)

**الافتراض:** ملفات الأبناء جوه حساب ولي الأمر، والابن ملوش login خاص. (لو العميل عايز حساب مستقل للابن، راجع السؤال 4: ده بيغير التقدير.)

### Backend

موديول جديد `modules/children`:

- `children`: `parentUserId` (index)، `name`، `grade` (اختياري)، `color`/`avatar`، `isArchived`.
- `Subject` و`StudySchedule`: حقل `childId` nullable + index. **كل الاستعلامات الحالية تتفلتر بـ `childId: null`** عشان بيانات الأبناء ما تظهرش في مواد ولي الأمر نفسه (ده أهم نقطة regression في المرحلة).
- **الدروس:** `StudySchedule.entryType: 'study' | 'lesson'` + `location` و`teacherName` اختياريين. كده جدول المذاكرة وجدول الدروس في نفس البنية ونفس التذكيرات.
- Endpoints:
  - `GET/POST/PATCH/DELETE /children`
  - `GET /children/:id/overview` (المواد + جدول الأسبوع + نسبة الالتزام)
  - المواد والجداول الحالية تقبل `childId` اختياري، مع فحص إن الابن تابع للمستخدم.
- التذكيرات تروح لجهاز ولي الأمر وفيها اسم الابن («درس الرياضيات – أحمد بعد 15 دقيقة»).
- حذف ابن = أرشفة + أرشفة مواده وإيقاف جداوله.

### Flutter

- Feature جديدة `features/children`:
  - مدخل من الـ home/profile: «تابع أبناءك».
  - قايمة الأبناء + إضافة/تعديل.
  - صفحة الابن: تبويب **المواد**، تبويب **الجدول الأسبوعي** (مذاكرة ودروس بلونين)، تبويب **المتابعة** (نسبة الالتزام بالجدول).
  - إعادة استخدام `create_schedule_sheet.dart` مع اختيار النوع (مذاكرة/درس).
- Routes: `/children`، `/children/:id`.

### اختبارات

- Unit: مستخدم ما يقدرش يقرا/يعدل ابن مستخدم تاني، قايمة المواد العادية ما ترجعش مواد الأبناء، حذف ابن يوقف تذكيراته.

**معيار القبول:** ولي أمر يضيف ابنين بمواد وجداول مختلفة، التذكيرات توصل باسم الابن، وبياناته الشخصية ما تختلطش ببيانات الأبناء.

---

## المرحلة 5: الاختبار النهائي والنشر (3 أيام)

1. **Regression كامل** على staging build: تسجيل، مواد، جداول، pomodoro، streaks، ثم كل الجديد (coins → AI → skills → children).
2. `npm test` و`npm run lint` في `focaly-backend`، و`flutter analyze` + `flutter test` في `focusly`.
3. **نشر السيرفر** (`/var/opt/focusly2`):
   - Backup لقاعدة البيانات.
   - `git pull` (بعد ما المرحلة 0 تنضف السيرفر) → `npm ci` → `npm run build`.
   - تشغيل سكريبت الـ migration (الرصيد الابتدائي + منحة المشتركين).
   - `pm2 restart focaly-api focaly-worker` ثم مراجعة الـ logs.
   - نشر الأدمن.
4. **Google Play:** رفع رقم الـ build، تحديث وصف التطبيق والصور (`docs/play-store-listing.md`)، رفع على internal testing للعميل ثم production.
5. **النسخ القديمة:** الـ API القديم (`/subscription/me`، `/ai/notes/jobs`) يفضل شغال. لو النسخة القديمة هتتلخبط من غياب الـ premium، نفعّل force update بحد أدنى للنسخة.
6. تسليم العميل: بيانات تجربة + قايمة الاختبار من ملف العرض.

---

## المخاطر

| الخطر | التعامل |
|---|---|
| الـ webhook يتكرر أو يتأخر فالـ Coins تتضاف مرتين أو ما تتضافش | `idempotencyKey` unique في الـ ledger + الـ reconcile الموجود |
| تكلفة الـ AI الفعلية (خصوصاً الصوت والـ vision) أعلى من سعر الـ Coins | حدود حجم/مدة، وتسعير الـ Coins يتحسب مع العميل على تكلفة الـ tokens الفعلية قبل الإطلاق |
| سياسة Google Play: بيع Coins رقمية بدفع خارجي (Paymob) ممكن يترفض في المراجعة | نفس وضع الاشتراك الحالي، بس لازم العميل يكون عارف. البديل Google Play Billing |
| فلتر `childId: null` يتنسي في استعلام فتتخلط البيانات | الفلتر يتحط في الـ repository مش في الـ service، واختبار unit صريح |
| `ai.worker.ts` يكبر ويبقى صعب الصيانة | تقسيمه لـ handlers في أول المرحلة 2 قبل إضافة أي نوع جديد |
| حل مسائل غلط من الـ AI | تنبيه ثابت في صفحة الحل إن الإجابة مولدة آلياً وتتراجع |

## أسئلة مفتوحة للعميل

1. **طرق الدفع «المتفق عليها» إيه بالظبط؟** (محافظ إلكترونية؟ فوري؟ InstaPay؟ بوابة غير Paymob؟)
2. **الباقات:** شراء Coins مرة واحدة (الافتراض في الخطة)، ولا اشتراك شهري بيجدد الرصيد؟ وهل الـ Coins ليها مدة صلاحية؟
3. **المشتركين الحاليين:** ياخدوا كام Coin تعويض عن باقي اشتراكهم؟ والمستخدم الجديد ياخد كام Coin هدية؟
4. **تابع أبناءك:** ملفات جوه حساب ولي الأمر (الافتراض)، ولا الابن ليه حساب مستقل على موبايله وولي الأمر بيتابعه؟
5. **التسجيل الصوتي:** رفع ملف جاهز بس (الافتراض)، ولا تسجيل من جوه التطبيق كمان؟
6. **أسعار الـ Coins وتكلفة كل خاصية:** القيم الابتدائية اللي هتتحط في الأدمن.
