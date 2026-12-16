import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { useLanguage } from '../context/LanguageContext';
import { useToast } from '../context/ToastContext';

type PillarKey = 'vision' | 'barcode' | 'forecast' | 'coach';

const FEATURES = [
  {
    icon: 'photo_camera',
    tagEn: 'Deep Learning',
    tagAr: 'تعلم عميق',
    titleEn: 'AI Food Recognition',
    titleAr: 'التعرف على الطعام بالذكاء الاصطناعي',
    descEn:
      'Snap or upload a meal photo to identify dishes, ingredients, portions, and macros—with manual review before saving.',
    descAr:
      'التقط أو ارفع صورة لوجبتك ليقوم الذكاء الاصطناعي بالتعرف على الطبق والمكونات وتقدير السعرات مع إمكانية التعديل قبل الحفظ.',
  },
  {
    icon: 'qr_code_scanner',
    tagEn: 'Verified Catalog',
    tagAr: 'كتالوج موثق',
    titleEn: 'Food Barcode Scanner',
    titleAr: 'قارئ الباركود للمنتجات',
    descEn:
      'Scan packaged items for instant verified nutrition facts, or submit missing products for nutrition moderator approval.',
    descAr:
      'امسح باركود أي منتج معبأ لعرض القيم الغذائية فوراً، أو أرسل طلب إضافته ليتم مراجعته واعتماده.',
  },
  {
    icon: 'pie_chart',
    tagEn: 'Daily Sync',
    tagAr: 'تتبع يومي',
    titleEn: 'Calories, Macros & Hydration',
    titleAr: 'السعرات والماكروز وشرب المياه',
    descEn:
      'Monitor daily calorie budgets, protein, carbs, fats, water intake, and active burn across clean weekly summaries.',
    descAr:
      'تابع السعرات المستهلكة والمتبقية والبروتين والكربوهيدرات والدهون والنشاط البدني في ملخصات يومية وأسبوعية.',
  },
  {
    icon: 'calendar_month',
    tagEn: 'Goal-Aligned',
    tagAr: 'مخصص لهدفك',
    titleEn: 'Personalized Meal Planning',
    titleAr: 'خطط وجبات مخصصة',
    descEn:
      'Receive meal schedules calibrated to your BMR/TDEE, dietary preferences, and allergens—synced directly with your diary.',
    descAr:
      'احصل على خطط وجبات متوافقة مع احتياجاتك اليومية وتفضيلاتك الغذائية، ومربوطة مباشرة بسجل الطعام.',
  },
  {
    icon: 'monitoring',
    tagEn: 'Predictive ML',
    tagAr: 'تنبؤ ذكي',
    titleEn: 'ML Weight Forecasting',
    titleAr: 'التنبؤ باتجاه الوزن',
    descEn:
      'Visualize likely weight trajectories from your caloric trend, activity logs, and weigh-ins with clear uncertainty bounds.',
    descAr:
      'شاهد توقعات تغير وزنك مستقبلاً اعتماداً على تاريخ السعرات والنشاط وسجل الوزن بهامش دقة واضح.',
  },
  {
    icon: 'smart_toy',
    tagEn: 'Text & Voice',
    tagAr: 'صوت ونص',
    titleEn: 'AI Nutrition Assistant',
    titleAr: 'المساعد الغذائي الذكي',
    descEn:
      'Ask questions by text or voice about your meals, daily targets, and recommendations using your personal profile context.',
    descAr:
      'اسأل المساعد بالكتابة أو الصوت عن وجباتك وسعراتك واحصل على إرشادات مبنية على بياناتك الصحية.',
  },
];

const APK_DOWNLOAD_URL =
  ((import.meta as unknown as { env?: Record<string, string | undefined> }).env?.VITE_APK_DOWNLOAD_URL)?.trim() ||
  '/downloads/sehati-android-arm64.apk';

export function LandingPage() {
  const { isAdmin } = useAuth();
  const { lang, toggleLang, t } = useLanguage();
  const { showToast } = useToast();
  const [showApkModal, setShowApkModal] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [activePillar, setActivePillar] = useState<PillarKey>('vision');

  const triggerApkFileDownload = () => {
    const link = document.createElement('a');
    link.href = APK_DOWNLOAD_URL;
    link.setAttribute('download', 'SEHATI-v1.0.0-arm64.apk');
    document.body.appendChild(link);
    link.click();
    link.remove();
  };

  const handleDownloadApk = () => {
    setShowApkModal(true);
    triggerApkFileDownload();
    showToast(
      t(
        'Starting SEHATI Android APK (v1.0.0 • 90.2 MB) download...',
        'جاري تحميل تطبيق SEHATI أندرويد (الإصدار 1.0.0 • 90.2 ميجا)...'
      )
    );
  };

  const pillars: {
    key: PillarKey;
    icon: string;
    labelEn: string;
    labelAr: string;
    badgeEn: string;
    badgeAr: string;
    titleEn: string;
    titleAr: string;
    summaryEn: string;
    summaryAr: string;
    stats: { labelEn: string; labelAr: string; value: string }[];
  }[] = [
    {
      key: 'vision',
      icon: 'photo_camera',
      labelEn: 'AI Food Vision',
      labelAr: 'التعرف بالصور',
      badgeEn: 'Deep Learning • 94.6% Confidence',
      badgeAr: 'تعلم عميق • دقة 94.6%',
      titleEn: 'Instant Dish & Ingredient Detection',
      titleAr: 'تحليل فوري للوجبات والمكونات',
      summaryEn:
        'Capture or upload a meal photo. SEHATI detects the dish, breaks down components, estimates grams, and lets you adjust portions before saving.',
      summaryAr:
        'صوّر أو ارفع صورة الطبق، وسيقوم SEHATI بالتعرف على الوجبة وتقدير المكونات والأوزان مع إتاحة التعديل قبل الحفظ.',
      stats: [
        { labelEn: 'Detected Dish', labelAr: 'الطبق المكتشف', value: 'Salmon Quinoa Bowl' },
        { labelEn: 'Estimated Energy', labelAr: 'السعرات المقدرة', value: '520 kcal' },
        { labelEn: 'Macro Split', labelAr: 'توزيع الماكروز', value: '42P / 38C / 18F' },
      ],
    },
    {
      key: 'barcode',
      icon: 'qr_code_scanner',
      labelEn: 'Barcode Scanner',
      labelAr: 'مسح الباركود',
      badgeEn: 'Verified Nutrition DB',
      badgeAr: 'قاعدة بيانات موثقة',
      titleEn: 'Packaged Product Scanner & Review',
      titleAr: 'فحص المنتجات المعبأة ومراجعتها',
      summaryEn:
        'Scan any packaged product barcode for instant macro labels. Missing items can be submitted directly for admin verification.',
      summaryAr:
        'امسح باركود أي منتج معبأ لعرض القيم الغذائية فوراً، وإذا لم يكن مسجلاً يمكنك إرساله للمراجعة الإدارية.',
      stats: [
        { labelEn: 'Lookup Speed', labelAr: 'سرعة البحث', value: '< 250 ms' },
        { labelEn: 'Data Integrity', labelAr: 'جودة البيانات', value: 'Admin Verified' },
        { labelEn: 'Submissions', labelAr: 'طلبات الإضافة', value: 'Moderated' },
      ],
    },
    {
      key: 'forecast',
      icon: 'monitoring',
      labelEn: 'ML Weight Forecast',
      labelAr: 'توقع الوزن',
      badgeEn: 'Predictive Analytics',
      badgeAr: 'تحليلات تنبؤية',
      titleEn: 'Data-Driven Weight Trajectory Estimates',
      titleAr: 'تقدير مسار الوزن بالبيانات التاريخية',
      summaryEn:
        'Combines your calorie intake, burned activity energy, and weigh-in trend to project future milestones with transparent uncertainty bounds.',
      summaryAr:
        'يدمج سجل سعراتك والنشاط البدني وتاريخ وزنك لتقدير الوزن المتوقع خلال الأسابيع القادمة بهامش دقة واضح.',
      stats: [
        { labelEn: 'Horizon', labelAr: 'فترة التوقع', value: '28 Days' },
        { labelEn: 'Projected Delta', labelAr: 'التغير المتوقع', value: '-1.6 kg' },
        { labelEn: 'Margin', labelAr: 'هامش الدقة', value: '± 0.4 kg' },
      ],
    },
    {
      key: 'coach',
      icon: 'smart_toy',
      labelEn: 'AI Coach',
      labelAr: 'المساعد الذكي',
      badgeEn: 'Text & Voice Assistant',
      badgeAr: 'دعم صوتي ونصي',
      titleEn: 'Context-Aware Personal Nutrition Guide',
      titleAr: 'مساعد شخصي يفهم سجلّك الغذائي',
      summaryEn:
        'Ask questions by text or voice about today’s remaining calories, protein targets, or meal swaps—grounded in your live profile.',
      summaryAr:
        'اسأل المساعد بالكتابة أو الصوت عن السعرات المتبقية أو بدائل الوجبات المناسبة لهدفك استناداً لبياناتك اليومية.',
      stats: [
        { labelEn: 'Input Modes', labelAr: 'طرق التواصل', value: 'Text + Voice' },
        { labelEn: 'Context', labelAr: 'السياق الشخصي', value: 'Profile Synced' },
        { labelEn: 'Guidance', labelAr: 'الإرشاد', value: 'Personalized' },
      ],
    },
  ];

  const currentPillar = pillars.find((p) => p.key === activePillar) ?? pillars[0];

  return (
    <div className="min-h-screen bg-[#fafaf7] text-[#111712] flex flex-col overflow-x-hidden">
      {/* Floating Pill Navbar (matching reference) */}
      <div className="fixed top-3 sm:top-4 left-0 right-0 z-30 px-3 sm:px-4">
        <header className="max-w-6xl mx-auto rounded-full bg-[#e9ede5]/92 backdrop-blur-md border border-black/8 shadow-[0_6px_24px_rgba(17,23,18,0.08)] px-3 sm:px-5 py-2 flex items-center justify-between gap-2 sm:gap-3">
          <Link to="/" className="flex items-center gap-2 sm:gap-2.5 group min-w-0">
            <div className="w-8 h-8 rounded-full bg-[#105c38] flex items-center justify-center p-1 shadow-xs group-hover:scale-105 transition-transform shrink-0">
              <img
                src="/sehati_logo.png"
                alt="SEHATI"
                className="w-full h-full object-contain"
              />
            </div>
            <span className="font-headline-md text-[15px] sm:text-[17px] font-bold tracking-tight text-[#111712] truncate">
              {t('SEHATI', 'صحتي SEHATI')}
            </span>
          </Link>

          <nav className="hidden md:flex items-center gap-7 text-body-sm font-medium text-[#344036]">
            <a href="#features" className="hover:text-[#105c38] transition-colors">
              {t('Features', 'المميزات')}
            </a>
            <a href="#platform" className="hover:text-[#105c38] transition-colors">
              {t('Platform', 'المنصة')}
            </a>
            <a href="#workflow" className="hover:text-[#105c38] transition-colors">
              {t('Workflow', 'آلية العمل')}
            </a>
            <button
              type="button"
              onClick={handleDownloadApk}
              className="hover:text-[#105c38] transition-colors cursor-pointer"
            >
              {t('Mobile', 'التطبيق')}
            </button>
          </nav>

          <div className="flex items-center gap-1.5 sm:gap-2 shrink-0">
            <button
              type="button"
              onClick={toggleLang}
              className="px-2.5 sm:px-3 py-1.5 rounded-full bg-white/80 hover:bg-white border border-black/8 text-[11px] sm:text-xs font-semibold text-[#111712] transition-colors cursor-pointer"
            >
              {lang === 'en' ? 'عربي' : 'EN'}
            </button>

            <Link
              to={isAdmin ? '/admin' : '/login'}
              className="px-3 sm:px-4 py-1.5 sm:py-2 rounded-full bg-[#111712] hover:bg-[#232b24] text-white text-[11px] sm:text-body-sm font-semibold transition-colors shadow-xs whitespace-nowrap"
            >
              {isAdmin
                ? t('Open Console', 'لوحة التحكم')
                : t('Admin Login', 'دخول الأدمن')}
            </Link>

            <button
              type="button"
              onClick={() => setMobileMenuOpen((prev) => !prev)}
              className="md:hidden w-8 h-8 rounded-full bg-white/80 hover:bg-white border border-black/8 flex items-center justify-center text-[#111712] transition-colors cursor-pointer"
              aria-label={t('Toggle navigation menu', 'فتح قائمة التنقل')}
              aria-expanded={mobileMenuOpen}
            >
              <span className="material-symbols-outlined text-[18px]">
                {mobileMenuOpen ? 'close' : 'menu'}
              </span>
            </button>
          </div>
        </header>

        {mobileMenuOpen && (
          <div className="md:hidden max-w-6xl mx-auto mt-2 rounded-3xl bg-[#e9ede5]/95 backdrop-blur-md border border-black/8 shadow-[0_12px_32px_rgba(17,23,18,0.12)] p-3 flex flex-col gap-1 text-body-sm font-semibold text-[#344036]">
            <a
              href="#features"
              onClick={() => setMobileMenuOpen(false)}
              className="px-4 py-2.5 rounded-2xl hover:bg-white/70 hover:text-[#105c38] transition-colors"
            >
              {t('Features', 'المميزات')}
            </a>
            <a
              href="#platform"
              onClick={() => setMobileMenuOpen(false)}
              className="px-4 py-2.5 rounded-2xl hover:bg-white/70 hover:text-[#105c38] transition-colors"
            >
              {t('Platform', 'المنصة')}
            </a>
            <a
              href="#workflow"
              onClick={() => setMobileMenuOpen(false)}
              className="px-4 py-2.5 rounded-2xl hover:bg-white/70 hover:text-[#105c38] transition-colors"
            >
              {t('Workflow', 'آلية العمل')}
            </a>
            <button
              type="button"
              onClick={() => {
                setMobileMenuOpen(false);
                handleDownloadApk();
              }}
              className="px-4 py-2.5 rounded-2xl hover:bg-white/70 hover:text-[#105c38] transition-colors text-start flex items-center justify-between cursor-pointer"
            >
              <span>{t('Download Android APK', 'تحميل تطبيق الأندرويد')}</span>
              <span className="text-[11px] font-bold text-[#105c38]">v1.0.0</span>
            </button>
          </div>
        )}
      </div>

      <main className="flex-1">
        {/* Full-Bleed Editorial Hero Section with Floating Lime Card */}
        <section className="relative min-h-[540px] sm:min-h-[650px] flex items-center pt-24 pb-12 sm:pb-16 overflow-hidden">
          <img
            src="/sehati_hero_bg.jpg"
            alt="Fresh whole nutrition ingredients"
            className="absolute inset-0 w-full h-full object-cover"
          />
          <div
            aria-hidden="true"
            className="absolute inset-0 bg-gradient-to-t from-black/25 via-black/10 to-black/20"
          />

          <div className="relative z-10 max-w-6xl w-full mx-auto px-4 sm:px-6 lg:px-8">
            <div className="max-w-[520px] rounded-[24px] sm:rounded-[28px] bg-[#b8f062] text-[#111712] p-6 sm:p-10 shadow-[0_24px_60px_rgba(0,0,0,0.22)] space-y-4 sm:space-y-5 animate-fade-up">
              <span className="inline-block text-[11px] font-bold uppercase tracking-[0.14em] text-[#283a16]">
                {t('WEB + ANDROID', 'لوحة الويب + تطبيق أندرويد')}
              </span>

              <h1 className="font-display-lg text-[28px] sm:text-[44px] leading-[1.14] sm:leading-[1.1] tracking-[-0.03em] font-extrabold text-[#111712]">
                {t(
                  'Take control of your nutrition. Calmly.',
                  'تحكم في تغذيتك ووزنك. بكل هدوء ووضوح.'
                )}
              </h1>

              <p className="text-body-md sm:text-body-lg text-[#283a16] leading-relaxed">
                {t(
                  'Open the admin console now, or take SEHATI into your daily routine with AI food scanning, meal planning, and the Android APK.',
                  'استخدم لوحة التحكم الآن، أو اجعل SEHATI مساعدك اليومي عبر مسح الوجبات بالذكاء الاصطناعي وتطبيق الأندرويد.'
                )}
              </p>

              <div className="flex flex-col sm:flex-row sm:flex-wrap items-stretch sm:items-center gap-2.5 sm:gap-3 pt-1">
                <Link
                  to={isAdmin ? '/admin' : '/login'}
                  className="inline-flex items-center justify-center w-full sm:w-auto px-5 py-2.5 rounded-full bg-[#111712] hover:bg-[#242d25] text-white text-body-sm font-semibold transition-all hover:-translate-y-0.5 shadow-sm"
                >
                  {isAdmin
                    ? t('Open Admin Console', 'فتح لوحة التحكم')
                    : t('Admin Sign In', 'دخول الأدمن')}
                </Link>

                <button
                  type="button"
                  onClick={handleDownloadApk}
                  className="inline-flex items-center justify-center flex-wrap gap-1.5 w-full sm:w-auto px-5 py-2.5 rounded-full border border-[#111712]/40 hover:border-[#111712] hover:bg-black/5 text-[#111712] text-body-sm font-semibold transition-all cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[18px]">download</span>
                  <span>{t('Download Android APK', 'تحميل تطبيق الأندرويد APK')}</span>
                  <span className="text-[11px] opacity-75">• v1.0.0</span>
                </button>
              </div>
            </div>
          </div>
        </section>

        {/* Interactive Platform Explorer */}
        <section id="platform" className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-12 sm:py-16">
          <div className="flex flex-col xl:flex-row xl:items-end justify-between gap-6 mb-8">
            <div className="max-w-xl">
              <span className="text-label-sm uppercase tracking-widest text-[#105c38] font-bold">
                {t('SEHATI PLATFORM', 'منصة صحتي المتكاملة')}
              </span>
              <h2 className="text-headline-md sm:text-[32px] font-bold text-[#111712] mt-2 tracking-tight">
                {t(
                  'Four intelligent engines working as one.',
                  'أربعة محركات ذكية تعمل في تناغم واحد.'
                )}
              </h2>
            </div>

            <div className="grid grid-cols-2 sm:inline-flex items-center gap-1.5 bg-[#edf1e9] p-1.5 rounded-2xl sm:rounded-full shrink-0 w-full sm:w-auto">
              {pillars.map((p) => {
                const isActive = p.key === activePillar;
                return (
                  <button
                    key={p.key}
                    type="button"
                    onClick={() => setActivePillar(p.key)}
                    className={`inline-flex items-center justify-center gap-1.5 px-3 sm:px-3.5 py-2 rounded-xl sm:rounded-full text-xs sm:text-body-sm font-semibold whitespace-nowrap shrink-0 transition-all cursor-pointer ${
                      isActive
                        ? 'bg-[#111712] text-white shadow-xs'
                        : 'text-[#344036] hover:text-[#111712]'
                    }`}
                  >
                    <span className="material-symbols-outlined text-[16px]">{p.icon}</span>
                    <span className="truncate">{t(p.labelEn, p.labelAr)}</span>
                  </button>
                );
              })}
            </div>
          </div>

          <div
            key={currentPillar.key}
            className="animate-scale-in rounded-[22px] sm:rounded-[28px] bg-white border border-black/6 shadow-sm p-5 sm:p-9 grid grid-cols-1 lg:grid-cols-12 gap-6 sm:gap-8 items-center"
          >
            <div className="lg:col-span-7 space-y-3.5">
              <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-[#e4f7c8] text-[#1d3b09] text-label-sm font-semibold">
                <span className="material-symbols-outlined text-[15px]">{currentPillar.icon}</span>
                {t(currentPillar.badgeEn, currentPillar.badgeAr)}
              </span>
              <h3 className="text-title-lg sm:text-headline-md text-[#111712] font-bold">
                {t(currentPillar.titleEn, currentPillar.titleAr)}
              </h3>
              <p className="text-body-md sm:text-body-lg text-[#4a554c] leading-relaxed">
                {t(currentPillar.summaryEn, currentPillar.summaryAr)}
              </p>
            </div>

            <div className="lg:col-span-5 space-y-2.5 sm:space-y-3">
              {currentPillar.stats.map((st) => (
                <div
                  key={st.labelEn}
                  className="px-3.5 sm:px-4 py-3 sm:py-3.5 rounded-2xl bg-[#f4f7f1] border border-black/5 flex items-center justify-between gap-3"
                >
                  <span className="text-xs sm:text-body-sm font-medium text-[#4a554c]">
                    {t(st.labelEn, st.labelAr)}
                  </span>
                  <span className="text-xs sm:text-title-sm font-bold text-[#105c38] text-end">{st.value}</span>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* Core Features Grid */}
        <section id="features" className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 pb-12 sm:pb-16">
          <div className="max-w-2xl mb-9">
            <span className="text-label-sm uppercase tracking-widest text-[#105c38] font-bold">
              {t('CORE CAPABILITIES', 'المميزات الأساسية')}
            </span>
            <h2 className="text-headline-md sm:text-[32px] font-bold text-[#111712] mt-2 tracking-tight">
              {t(
                'Built for effortless daily nutrition.',
                'مصمم لتجربة تغذية يومية بسيطة ودقيقة.'
              )}
            </h2>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
            {FEATURES.map((item) => (
              <article
                key={item.titleEn}
                className="group rounded-[24px] bg-white border border-black/6 p-6 shadow-xs hover:shadow-md hover:-translate-y-1 transition-all duration-300 space-y-3.5"
              >
                <div className="flex items-center justify-between gap-3">
                  <div className="w-11 h-11 rounded-2xl bg-[#e4f7c8] text-[#105c38] flex items-center justify-center group-hover:scale-105 transition-transform">
                    <span className="material-symbols-outlined text-[22px]">{item.icon}</span>
                  </div>
                  <span className="px-2.5 py-1 rounded-full bg-[#f4f7f1] text-[#4a554c] text-[11px] font-semibold">
                    {t(item.tagEn, item.tagAr)}
                  </span>
                </div>
                <h3 className="text-title-md font-bold text-[#111712]">
                  {t(item.titleEn, item.titleAr)}
                </h3>
                <p className="text-body-md text-[#4a554c] leading-relaxed">
                  {t(item.descEn, item.descAr)}
                </p>
              </article>
            ))}
          </div>
        </section>

        {/* Workflow */}
        <section id="workflow" className="bg-[#f1f4ec] border-t border-black/5 py-12 sm:py-16">
          <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="max-w-2xl mb-9">
              <span className="text-label-sm uppercase tracking-widest text-[#105c38] font-bold">
                {t('HOW IT WORKS', 'آلية العمل')}
              </span>
              <h2 className="text-headline-md sm:text-[30px] font-bold text-[#111712] mt-2">
                {t(
                  'From meal photo to actionable weight insight.',
                  'من صورة وجبتك إلى رؤية واضحة لتقدم وزنك.'
                )}
              </h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
              {[
                {
                  step: '01',
                  icon: 'center_focus_strong',
                  en: 'Capture or Scan',
                  ar: 'صوّر أو امسح الباركود',
                  bodyEn:
                    'Snap a dish photo, scan a barcode, or log manually in seconds.',
                  bodyAr:
                    'التقط صورة للوجبة، امسح الباركود، أو سجّل الطعام يدوياً في ثوانٍ.',
                },
                {
                  step: '02',
                  icon: 'auto_awesome',
                  en: 'Sync & Personalize',
                  ar: 'مزامنة وتخصيص الخطة',
                  bodyEn:
                    'Daily macros, meal plans, and AI coach context update automatically.',
                  bodyAr:
                    'تتحدث الماكروز وخطط الوجبات والمساعد الذكي تلقائياً بناءً على سجلك.',
                },
                {
                  step: '03',
                  icon: 'trending_up',
                  en: 'Predict & Improve',
                  ar: 'توقّع وحافظ على التقدم',
                  bodyEn:
                    'Compare planned vs. actual intake and review ML weight trend projections.',
                  bodyAr:
                    'قارن وجباتك المخططة بالفعل وشاهد توقعات تغير الوزن بالتعلم الآلي.',
                },
              ].map((s) => (
                <div
                  key={s.step}
                  className="rounded-[24px] bg-white border border-black/6 p-6 space-y-3"
                >
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-bold text-[#105c38]">
                      {t(`STEP ${s.step}`, `الخطوة ${s.step}`)}
                    </span>
                    <span className="material-symbols-outlined text-[20px] text-[#105c38]">
                      {s.icon}
                    </span>
                  </div>
                  <h3 className="text-title-md font-bold text-[#111712]">
                    {t(s.en, s.ar)}
                  </h3>
                  <p className="text-body-md text-[#4a554c] leading-relaxed">
                    {t(s.bodyEn, s.bodyAr)}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </section>
      </main>

      {/* Signature Lime-Green Editorial Footer (matching Reference 2) */}
      <footer className="bg-[#a2ea42] text-[#111712] pt-12 overflow-hidden">
        <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 space-y-6 pb-8">
          <p className="text-body-sm text-[#243810]">
            © 2026 SEHATI —{' '}
            {t(
              'AI-powered nutrition & weight intelligence.',
              'منصة التغذية الذكية وإدارة الوزن بالذكاء الاصطناعي.'
            )}
          </p>

          <div className="flex flex-wrap items-center gap-x-6 gap-y-2 text-body-sm font-medium text-[#111712]">
            <Link to={isAdmin ? '/admin' : '/login'} className="hover:underline">
              {isAdmin ? t('Admin Console', 'لوحة التحكم') : t('Admin Login', 'دخول الأدمن')}
            </Link>
            <a href="#features" className="hover:underline">
              {t('Features', 'المميزات')}
            </a>
            <a href="#platform" className="hover:underline">
              {t('Platform', 'المنصة')}
            </a>
            <a href="#workflow" className="hover:underline">
              {t('Workflow', 'آلية العمل')}
            </a>
            <button
              type="button"
              onClick={handleDownloadApk}
              className="hover:underline cursor-pointer"
            >
              {t('Download Android APK', 'تحميل تطبيق الأندرويد APK')}
            </button>
            <button
              type="button"
              onClick={toggleLang}
              className="hover:underline cursor-pointer"
            >
              {lang === 'en' ? 'العربية' : 'English'}
            </button>
          </div>
        </div>

        {/* Giant Edge-to-Edge Wordmark */}
        <div
          aria-hidden="true"
          className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 select-none leading-[0.82] font-headline-md font-extrabold tracking-[-0.045em] text-[#111712] text-[clamp(52px,19vw,210px)] -mb-2 sm:-mb-3"
        >
          SEHATI
        </div>
      </footer>

      {/* Download Release APK Modal */}
      {showApkModal && (
        <div
          className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4"
          onClick={() => setShowApkModal(false)}
        >
          <div
            className="animate-scale-in w-full max-w-md max-h-[90vh] overflow-y-auto rounded-3xl bg-white border border-black/8 shadow-2xl p-5 sm:p-6 space-y-4"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-start justify-between gap-3">
              <div className="flex items-center gap-3">
                <div className="w-11 h-11 rounded-2xl bg-[#b8f062] text-[#111712] flex items-center justify-center">
                  <span className="material-symbols-outlined text-[24px]">android</span>
                </div>
                <div>
                  <h3 className="text-title-md font-bold text-[#111712]">
                    {t('SEHATI Android APK (v1.0.0)', 'تطبيق أندرويد SEHATI APK')}
                  </h3>
                  <p className="text-body-sm text-[#4a554c]">
                    {t('Release build • arm64-v8a • 90.2 MB', 'نسخة الإصدار الرسمي • arm64-v8a • 90.2 ميجا')}
                  </p>
                </div>
              </div>
              <button
                type="button"
                onClick={() => setShowApkModal(false)}
                className="p-1.5 rounded-lg text-[#4a554c] hover:bg-black/5 cursor-pointer"
                aria-label="Close modal"
              >
                <span className="material-symbols-outlined text-[20px]">close</span>
              </button>
            </div>

            <div className="rounded-2xl bg-[#f4f7f1] p-4 text-body-md text-[#344036] leading-relaxed space-y-2">
              <p>
                {t(
                  'Your download has started automatically. Includes on-device Egyptian food AI vision, weight forecast, barcode scanner, and Arabic/English voice coach.',
                  'بدأ التحميل تلقائياً. تتضمن النسخة نموذج الذكاء الاصطناعي للتعرف على الأكلات المصرية، توقع الوزن، ماسح الباركود، والمساعد الصوتي بالعربي والإنجليزي.'
                )}
              </p>
              <p className="text-body-sm text-[#4a554c]">
                {t(
                  'Tip: If Android prompts you, enable "Install from unknown sources" to complete installation.',
                  'ملاحظة: عند التثبيت على أندرويد، فعّل خيار السماح بالتثبيت من مصادر غير معروفة إذا طُلب منك.'
                )}
              </p>
            </div>

            <div className="flex flex-col-reverse sm:flex-row items-stretch sm:items-center justify-end gap-2">
              <button
                type="button"
                onClick={() => setShowApkModal(false)}
                className="w-full sm:w-auto px-4 py-2.5 rounded-full bg-black/5 text-[#111712] text-body-sm font-semibold hover:bg-black/10 transition-colors cursor-pointer text-center"
              >
                {t('Close', 'إغلاق')}
              </button>
              <a
                href={APK_DOWNLOAD_URL}
                download="SEHATI-v1.0.0-arm64.apk"
                className="w-full sm:w-auto inline-flex items-center justify-center gap-1.5 px-5 py-2.5 rounded-full bg-[#111712] text-white text-body-sm font-semibold hover:bg-[#232b24] transition-colors cursor-pointer"
              >
                <span className="material-symbols-outlined text-[18px]">download</span>
                <span>{t('Download APK', 'تحميل الـ APK')}</span>
              </a>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
