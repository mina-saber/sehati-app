# تعليمات تطوير مشروع SEHATI باستخدام Flutter

## 1. نبذة عن المشروع

نحن نعمل على تطوير مشروع **SEHATI – AI-Powered Smart Nutrition and Weight Management App**، وهو تطبيق ذكي للتغذية وإدارة الوزن.

المرحلة الحالية من المشروع مخصصة لتنفيذ واجهات المستخدم وتجربة المستخدم (UI/UX) باستخدام Flutter، بناءً على التصميمات والصور المرجعية التي سيتم توفيرها لكل عضو.

يتم تنفيذ المشروع بواسطة فريق مكون من 10 أعضاء، وكل عضو مسؤول عن مجموعة محددة من الشاشات.

الهدف هو تنفيذ جميع الشاشات وتجهيزها بحيث يمكن دمجها لاحقًا في تطبيق واحد متكامل.

---

## 2. طبيعة المشروع والقيود المطلوبة

**المشروع في هذه المرحلة UI/UX ONLY.**

يجب الالتزام بالآتي:

- عدم تنفيذ أي Backend.
- عدم استخدام REST APIs.
- عدم استخدام HTTP أو Dio لإرسال واستقبال البيانات.
- عدم استخدام Firebase.
- عدم الاتصال بأي Database حقيقية، سواء محلية أو خارجية.
- عدم تنفيذ وظائف الذكاء الاصطناعي أو Machine Learning الفعلية.
- عدم تنفيذ نظام Authentication حقيقي.
- عدم ربط التطبيق بأي خدمات خارجية.

بدلًا من ذلك، يجب استخدام بيانات تجريبية محلية (Mock/Dummy Data) مكتوبة باستخدام Dart.

لكن يجب أن تكون الواجهات تفاعلية قدر الإمكان، وتشمل:

- الأزرار والتفاعلات الخاصة بها.
- حقول إدخال البيانات.
- التحقق من صحة المدخلات (Form Validation).
- القوائم الديناميكية باستخدام بيانات تجريبية.
- تغيير حالة عناصر الواجهة (Local UI State).
- Dialogs وBottom Sheets عند الحاجة.
- التفاعلات التي توضح طريقة استخدام التطبيق.

يجب أن يبدو التطبيق وكأنه تطبيق حقيقي من ناحية التصميم والتفاعل، حتى وإن لم يكن متصلًا بـ Backend.

---

## 3. قواعد تقسيم العمل بين أعضاء الفريق

تم تقسيم المشروع إلى مجموعة من الـ Feature Folders.

كل عضو مسؤول عن فولدر محدد، ويجب عليه تنفيذ جميع الأعمال المتعلقة بالشاشات الموجودة داخل هذا الفولدر فقط.

**هذه قاعدة أساسية لا يجوز مخالفتها.**

على سبيل المثال:

إذا كان العضو مسؤولًا عن فولدر `profile`، واستلم تصميمات شاشات Profile وSettings، فيجب عليه:

1. مراجعة الصور وفهم كل شاشة.
2. تحديد اسم كل شاشة والملف الذي سيتم وضع الكود داخله.
3. كتابة كود الشاشات داخل `profile/screens/`.
4. وضع الـ Widgets الخاصة بهذه الشاشات داخل `profile/widgets/`.
5. وضع البيانات التجريبية داخل `profile/data/`.
6. وضع الصور التي يحتاجها داخل `assets/images/profile/`.

**مهم جدًا:**

- لا تقم بإنشاء كود أي شاشة خارج الفولدر المسؤول عنه.
- لا تقم بتعديل فولدرات الأعضاء الآخرين.
- لا تقم بنقل أو إعادة تسمية ملفات تخص أعضاء آخرين.
- لا تقم بإنشاء نسخة مكررة من أي شاشة داخل Feature أخرى.
- لا تقم بتعديل الملفات المشتركة إلا بعد التنسيق مع المسؤول عنها.

المرجع الأساسي لتحديد مكان كتابة الكود هو جدول توزيع الشاشات والفولدرات، وليس اسم الصورة أو مكان إرسالها.

---

## 4. قواعد الصور والموارد البصرية (Images and Visual Assets)

سيتم توفير لوجو المشروع الأساسي فقط بشكل مسبق.

**كل عضو مسؤول عن توفير الصور التي تحتاجها الشاشات المسندة إليه.**

يشمل ذلك:

- صور الواجهات.
- الصور التوضيحية (Illustrations).
- صور المنتجات والأطعمة عند الحاجة.
- صور المستخدمين أو العناصر المستخدمة في التصميم.
- أي صور أخرى يحتاجها التصميم المرجعي.

### مكان حفظ الصور

جميع صور المشروع ستكون داخل فولدر مركزي واحد على مستوى المشروع:

`assets/images/`

وسيكون داخل هذا الفولدر مجلد فرعي مستقل لكل Feature.

يجب على كل عضو وضع الصور الخاصة بشاشاته داخل المجلد الفرعي الخاص بالـ Feature المسؤول عنها.

**مثال:**

إذا كنت مسؤولًا عن Feature باسم `profile`، فيجب وضع الصور الخاصة بك داخل:

`assets/images/profile/`

وإذا كنت مسؤولًا عن Feature باسم `food_scanner`، فيجب وضع الصور الخاصة بك داخل:

`assets/images/food_scanner/`

### قواعد يجب الالتزام بها

1. راجع التصميمات وحدد الصور المطلوبة لكل شاشة.
2. ابحث عن الصور المناسبة أو أنشئها عند الحاجة.
3. ضع كل صورة داخل مجلد الـ Feature المسؤول عنها في `assets/images/`.
4. استخدم أسماء واضحة ومنظمة للصور.
5. لا تضع صورك داخل مجلد Feature آخر.
6. لا تنشئ مجلد `assets` داخل `lib/features/`.
7. لا تضع صورًا جديدة مباشرة داخل `assets/images/` الأساسي.
8. لا تحذف أو تعدّل صورًا تخص أعضاء آخرين.
9. تأكد من استخدام مسارات الصور الصحيحة داخل Flutter.

### استثناء خاص بلوجو المشروع

سيكون هناك لوجو واحد فقط للمشروع موجود مسبقًا في الفولدر الأساسي:

```text
assets/
└── images/
    └── sehati_logo.png
```

هذا هو الاستثناء الوحيد المسموح بوضع صورة فيه مباشرة داخل `assets/images/` دون مجلد Feature فرعي.

يمكن لجميع الأعضاء استخدام لوجو SEHATI عند الحاجة، دون إنشاء نسخ إضافية منه.

### الشكل النهائي لتنظيم الصور

```text
assets/
└── images/
    ├── sehati_logo.png
    │
    ├── onboarding/
    ├── authentication/
    ├── user_setup/
    ├── dashboard/
    ├── food_scanner/
    ├── food_diary/
    ├── nutrition_planner/
    ├── health_tracking/
    ├── progress_tracking/
    ├── ai_assistant/
    └── profile/
```

### ملاحظة تقنية مهمة

ملف `pubspec.yaml` ملف مشترك على مستوى المشروع، ويجب تسجيل مسارات الصور التي يستخدمها كل عضو فيه.

لذلك يجب التنسيق مع مسؤول دمج المشروع (Integration Owner) عند إضافة مسارات جديدة، وعدم حذف أو استبدال تسجيلات الأعضاء الآخرين.

---

## 5. قواعد Git وGitHub وإدارة الفروع

كل عضو لديه Git Branch مستقل، واسم الـ Branch يجب أن يكون مطابقًا تمامًا لاسم الفولدر المسؤول عنه.

| اسم الفولدر | اسم الـ Branch |
|---|---|
| `onboarding` | `onboarding` |
| `authentication` | `authentication` |
| `user_setup` | `user_setup` |
| `dashboard` | `dashboard` |
| `food_scanner` | `food_scanner` |
| `food_diary` | `food_diary` |
| `nutrition_planner` | `nutrition_planner` |
| `health_tracking` | `health_tracking` |
| `progress_tracking` | `progress_tracking` |
| `ai_assistant` | `ai_assistant` |
| `profile` | `profile` |

### قبل البدء في كتابة الكود

1. افحص حالة Git الحالية.
2. تأكد من اسم الـ Branch الحالي.
3. تأكد أن الـ Branch يطابق الفولدر المسؤول عنه.
4. إذا لم تكن على الـ Branch الصحيح، لا تبدأ تعديل الملفات.
5. إذا لم يكن الـ Branch موجودًا، أبلغ المسؤول قبل إنشائه أو استخدام أي Branch آخر.
6. لا تعمل مباشرة على `main`.

### قبل تنفيذ Push

1. راجع جميع الملفات التي تم تعديلها.
2. تأكد أن التعديلات تخص الـ Feature المسؤول عنها فقط.
3. لا تضف تعديلات غير مرتبطة بمهمتك.
4. نفذ Push على الـ Branch الخاص بك فقط.
5. لا ترفع التعديلات على Branch عضو آخر.

بعد الانتهاء، يجب إنشاء Pull Request لدمج التعديلات في `main`.

---

## 6. هيكل المشروع (Project Structure)

يعتمد المشروع على أسلوب **Feature-Based Architecture**.

```text
sehati_app/
│
├── assets/
│   ├── fonts/
│   │   └── README.md
│   └── images/
│       ├── sehati_logo.png
│       ├── onboarding/
│       ├── authentication/
│       ├── user_setup/
│       ├── dashboard/
│       ├── food_scanner/
│       ├── food_diary/
│       ├── nutrition_planner/
│       ├── health_tracking/
│       ├── progress_tracking/
│       ├── ai_assistant/
│       └── profile/
│
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart
│   │   └── app_routes.dart
│   ├── core/
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   ├── app_colors.dart
│   │   │   ├── app_shadows.dart
│   │   │   └── app_text_styles.dart
│   │   ├── constants/
│   │   │   └── app_constants.dart
│   │   └── widgets/
│   │       ├── custom_button.dart
│   │       ├── custom_text_field.dart
│   │       ├── custom_app_bar.dart
│   │       └── sehati_card.dart
│   ├── features/
│   │   └── <feature_name>/   (onboarding, authentication, user_setup, dashboard, food_scanner, food_diary, nutrition_planner, health_tracking, progress_tracking, ai_assistant, profile)
│   │       ├── AGENT_INSTRUCTIONS.md
│   │       ├── screens/
│   │       ├── widgets/
│   │       └── data/
│   └── shared/
│       ├── models/
│       └── mock_data/
├── test/
│   └── widget_test.dart
├── PROJECT_GUIDELINES.md
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

**مهم:** لا يتم إنشاء مجلد `assets` داخل أي Feature في `lib/features/`. جميع الصور موجودة في المسار المركزي `assets/images/` ومقسمة حسب اسم الـ Feature.

---

## 7. توزيع الشاشات والمسؤوليات

| العضو | الفولدر | الشاشات |
|---|---|---|
| أبرام | `onboarding` | `screen_01_splash_screen`، `screen_02_onboarding` |
| ياسين باهي | `authentication` | `screen_03_sign_in`، `screen_04_sign_up`، `screen_05_forgot_password` |
| محمد علي | `user_setup` | `screen_06_personal_profile_setup`، `screen_07_health_and_goals_setup` |
| مينا صابر | `dashboard` | `screen_08_ai_personalized_plan`، `screen_09_home_dashboard` |
| جرجس عطية | `food_scanner` | `screen_10_food_scanner`، `screen_11_food_analysis_result` |
| فادي موسى | `food_diary` | `screen_12_add_food_manually`، `screen_13_food_diary` |
| أحمد عاطف | `nutrition_planner` | `screen_14_nutrition_details`، `screen_15_meal_planner` |
| عصام | `health_tracking` | `screen_16_healthy_alternatives`، `screen_17_weight_tracker` |
| محمد السيد (حماصة) | `progress_tracking` | `screen_18_progress_and_prediction`، `screen_19_activity_tracker` |
| محمد رمضان | `ai_assistant` | `screen_20_ai_nutrition_assistant`، `screen_21_notifications` |
| مينا صابر | `profile` | `screen_22_profile_and_settings`، `screen_23_settings` |

مينا صابر هو العضو الوحيد المسؤول عن فولدرين: `dashboard` و`profile`.

---

## 8. قواعد تنفيذ الشاشات من التصميمات والصور المرجعية

1. افحص كل صورة بعناية.
2. حدد الشاشة التي تمثلها الصورة.
3. ارجع إلى جدول توزيع الشاشات لتحديد الـ Feature المسؤولة عنها.
4. حدد جميع العناصر المرئية المطلوبة.
5. حدد الصور المطلوبة داخل التصميم.
6. جهز الصور المناسبة وضعها داخل المجلد المركزي الخاص بالـ Feature في `assets/images/[FEATURE_NAME]/`.
7. نفذ التصميم داخل ملف الشاشة المحدد.
8. اجعل التصميم قريبًا قدر الإمكان من الصورة المرجعية.
9. حافظ على الألوان والمسافات والخطوط والأحجام والأيقونات.
10. تأكد من توافق التصميم مع أحجام شاشات الموبايل المختلفة.

لا تخمن وظيفة أي عنصر غير واضح في التصميم؛ اطلب توضيحًا عند الحاجة.

---

## 9. قواعد الـ Navigation والدمج

- لا تعدل `main.dart`.
- لا تعدل `app_routes.dart`.
- لا تنشئ نقطة تشغيل مستقلة للتطبيق.
- لا تنفذ Navigation عام بطريقة تتعارض مع نظام المسارات المركزي.
- استخدم Callbacks عند الحاجة إلى طلب الانتقال لشاشة أخرى.
- وضح لمسؤول الـ Navigation الانتقالات التي تحتاجها شاشاتك.

---

## 10. معايير جودة الكود

- كتابة كود Dart وFlutter منظم وسهل القراءة.
- استخدام أسماء واضحة للملفات والمتغيرات والدوال.
- الالتزام بقواعد تسمية Flutter.
- استخدام `const` عندما يكون مناسبًا.
- إنشاء Widgets قابلة لإعادة الاستخدام عند الحاجة.
- تجنب تكرار الكود.
- فصل الواجهة عن البيانات التجريبية.
- عدم وضع جميع تفاصيل الشاشة داخل ملف واحد ضخم.
- عدم إضافة Packages غير ضرورية.
- عدم تعديل Dependencies الموجودة دون تنسيق.

---

## 11. أهم التعليمات التي يجب عدم مخالفتها

1. اعمل فقط داخل Feature Folder المسؤول عنه فيما يخص الكود.
2. استخدم Git Branch المطابق تمامًا لاسم الفولدر.
3. لا تعدل ملفات الأعضاء الآخرين.
4. لا تعدل الملفات المشتركة دون إذن وتنسيق.
5. أنت مسؤول عن توفير جميع الصور الخاصة بشاشاتك.
6. ضع الصور داخل `assets/images/[FEATURE_NAME]/` فقط.
7. لا تضع صورًا جديدة مباشرة في `assets/images/` الأساسي؛ الاستثناء الوحيد هو لوجو SEHATI الموجود مسبقًا.
8. استخدم Mock Data محلية فقط.
9. لا تنفذ Backend أو APIs أو Firebase أو Database حقيقية.
10. لا تنشئ شاشات إضافية خارج نطاق مسؤوليتك.
11. افحص المشروع والـ Git Branch قبل إجراء أي تعديل.
12. لا تنشئ مجلد `assets` داخل `lib/features/`.

---

## 12. نظام التصميم والثيم الموحد (Design System & Theme)

تم توحيد جميع قيم التصميم مركزيًا داخل `lib/core/` لاستخدامها في جميع الـ Features دون إنشاء Theme منفصل:

- **الألوان (`AppColors` في `lib/core/theme/app_colors.dart`):**
  - Brand: `primary` (`#059669`)، `primaryContainer` (`#D1FAE5`)، `primaryDark` (`#047857`)، `secondary` (`#0D9488`)، `secondaryContainer` (`#CCFBF1`)، `accentAI` (`#6366F1`)، `accentAIContainer` (`#EEF2FF`).
  - Surfaces & Text: `background` (`#F8FAFC`)، `surface` (`#FFFFFF`)، `surfaceVariant` (`#F1F5F9`)، `textPrimary` (`#0F172A`)، `textSecondary` (`#475569`)، `textMuted` (`#94A3B8`)، `border` (`#E2E8F0`)، `error` (`#EF4444`).
  - Macros: `macroProtein` (`#3B82F6`)، `macroCarbs` (`#F59E0B`)، `macroFat` (`#EC4899`)، `macroCalories` (`#059669`).
- **الخطوط (`AppTextStyles` في `lib/core/theme/app_text_styles.dart`):**
  - `PlusJakartaSans` للعناوين والأرقام والـ Labels (مع `metricDisplay` و`FontFeature.tabularFigures()`).
  - `Inter` لنصوص المحتوى والـ Body.
  - الخطوط مهيأة للتحميل المحلي Offline عبر `assets/fonts/` عند توفر ملفات `.ttf` وتفعيلها في `pubspec.yaml`.
- **المسافات والحواف (`AppSpacing` و`AppRadius` في `lib/core/constants/app_constants.dart`):**
  - شبكة 8pt (`4, 8, 12, 16, 24, 32`) وهامش شاشة افتراضي `20px`.
  - الحواف: `16px` للـ TextFields والـ Buttons والـ Cards، و`24px` للـ Bottom Sheets، و`9999px` للـ Pills/Badges/Chips.
- **الظلال والارتفاعات (`AppShadows` في `lib/core/theme/app_shadows.dart`):**
  - 4 مستويات (`level0`, `level1`, `level2`, `level3AI`) مع حد خفيف `1px` بلون `#E2E8F0` للكروت.
- **العناصر المشتركة (`lib/core/widgets/`):**
  - `CustomButton`، `CustomTextField`، `CustomAppBar`، `SehatiCard`.
- **الثيم العام (`AppTheme.lightTheme` في `lib/core/theme/app_theme.dart`):**
  - مربوط مركزيًا في `SehatiApp` داخل `lib/app/app.dart`، مع تعريف ثوابت المسارات الـ 23 في `AppRoutes` داخل `lib/app/app_routes.dart`.
