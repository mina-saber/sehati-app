import React, { useEffect, useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { useLanguage } from '../context/LanguageContext';
import { useToast } from '../context/ToastContext';

export function AdminLoginPage() {
  const navigate = useNavigate();
  const location = useLocation();
  const { signIn, isAdmin, loading, authError } = useAuth();
  const { lang, toggleLang, t } = useLanguage();
  const { showToast } = useToast();

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const destination =
    (location.state as { from?: string } | null)?.from || '/admin';

  useEffect(() => {
    if (!loading && isAdmin) {
      navigate(destination, { replace: true });
    }
  }, [isAdmin, loading, navigate, destination]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg(null);

    const trimmedEmail = email.trim();
    if (!trimmedEmail || !trimmedEmail.includes('@')) {
      setErrorMsg(
        t(
          'Please enter a valid administrator email address.',
          'يرجى إدخال بريد إلكتروني صحيح لحساب الأدمن.'
        )
      );
      return;
    }
    if (password.length < 6) {
      setErrorMsg(
        t(
          'Password must be at least 6 characters.',
          'كلمة المرور يجب أن تكون 6 أحرف على الأقل.'
        )
      );
      return;
    }

    setSubmitting(true);
    const result = await signIn(trimmedEmail, password);
    setSubmitting(false);

    if (!result.ok) {
      setErrorMsg(
        result.error ||
          t('Unable to sign in.', 'تعذر تسجيل الدخول، تأكد من البيانات.')
      );
      return;
    }

    showToast(
      t('Signed in to SEHATI Admin Console', 'تم تسجيل الدخول إلى لوحة تحكم SEHATI')
    );
    navigate(destination, { replace: true });
  };

  return (
    <div className="min-h-screen bg-[#f2f5f2] text-[#131b2e] flex items-center justify-center p-4 sm:p-6 lg:p-8 relative overflow-hidden">
      {/* Subtle ambient glow */}
      <div
        aria-hidden="true"
        className="pointer-events-none absolute -bottom-40 left-1/2 -translate-x-1/2 w-[900px] h-[420px] rounded-full bg-[#b8f09c]/35 blur-3xl"
      />

      <div className="relative z-10 w-full max-w-6xl grid grid-cols-1 lg:grid-cols-12 gap-6 items-stretch">
        {/* Left Botanical Emerald Card */}
        <section className="lg:col-span-7 rounded-[28px] overflow-hidden relative shadow-[0_20px_50px_rgba(2,44,25,0.18)] min-h-[520px] lg:min-h-[640px] flex flex-col justify-between p-7 sm:p-9 text-white animate-fade-up">
          <img
            src="/sehati_login_bg.jpg"
            alt=""
            className="absolute inset-0 w-full h-full object-cover"
          />
          <div
            aria-hidden="true"
            className="absolute inset-0 bg-gradient-to-br from-[#064e2e]/88 via-[#075e38]/80 to-[#022b18]/94"
          />

          {/* Top Bar */}
          <div className="relative z-10 flex items-center justify-between gap-3">
            <Link to="/" className="inline-flex items-center gap-2.5 group">
              <div className="w-10 h-10 rounded-xl bg-white/15 backdrop-blur-sm border border-white/20 flex items-center justify-center p-1.5 group-hover:scale-105 transition-transform">
                <img
                  src="/sehati_logo.png"
                  alt="SEHATI"
                  className="w-full h-full object-contain"
                />
              </div>
              <span className="font-headline-md text-[22px] font-bold tracking-tight">
                {t('SEHATI', 'صحتي SEHATI')}
              </span>
            </Link>

            <button
              type="button"
              onClick={toggleLang}
              className="px-4 py-1.5 rounded-full bg-white/12 hover:bg-white/20 border border-white/20 text-sm font-medium backdrop-blur-xs transition-colors cursor-pointer"
            >
              {lang === 'en' ? 'عربي' : 'English'}
            </button>
          </div>

          {/* Main Copy */}
          <div className="relative z-10 space-y-5 my-auto py-8">
            <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full bg-white/14 border border-white/20 text-xs font-medium backdrop-blur-xs">
              <span className="w-2 h-2 rounded-full bg-[#68dba9] animate-pulse" />
              <span>{t('SEHATI Platform • Live', 'منصة صحتي • نشطة الآن')}</span>
            </div>

            <div className="space-y-3 max-w-lg">
              <h1 className="font-display-lg text-[32px] sm:text-[40px] leading-[1.14] font-bold tracking-tight">
                {t(
                  'Every meal, verified with intelligence.',
                  'كل وجبة، مفهومة بدقة وذكاء.'
                )}
              </h1>
              <p className="text-body-lg text-white/80 leading-relaxed">
                {t(
                  'AI food recognition, packaged barcode submissions, and user nutrition reports—reviewed before anything goes live.',
                  'التعرف على الطعام بالذكاء الاصطناعي، وطلبات الباركود، وبلاغات المستخدمين تُراجع بدقة قبل نشرها في التطبيق.'
                )}
              </p>
            </div>

            {/* 3 Feature Highlights */}
            <div className="space-y-3 pt-1">
              {[
                {
                  icon: 'verified_user',
                  title: t('Verified nutrition catalog', 'كتالوج غذائي موثق'),
                  sub: t(
                    'Every barcode submission and label edit passes admin review.',
                    'كل طلب إضافة منتج أو تعديل يمر عبر مراجعة الإدارة.'
                  ),
                },
                {
                  icon: 'lock',
                  title: t('Privacy-first health logs', 'خصوصية كاملة للبيانات الصحية'),
                  sub: t(
                    'Personal nutrition and weight records stay protected by RLS.',
                    'سجلات التغذية والوزن محمية بصلاحيات وصول دقيقة.'
                  ),
                },
                {
                  icon: 'language',
                  title: t('Arabic & English, fully RTL', 'عربي وإنجليزي بدعم كامل للاتجاهين'),
                  sub: t(
                    'One workspace that mirrors cleanly in both languages.',
                    'واجهة واحدة تنعكس بسلاسة بين العربية والإنجليزية.'
                  ),
                },
              ].map((item) => (
                <div key={item.title} className="flex items-start gap-3">
                  <div className="w-9 h-9 rounded-full bg-white/10 border border-white/15 flex items-center justify-center shrink-0 mt-0.5">
                    <span className="material-symbols-outlined text-[18px] text-[#85f8c4]">
                      {item.icon}
                    </span>
                  </div>
                  <div>
                    <p className="text-body-md font-semibold text-white leading-snug">
                      {item.title}
                    </p>
                    <p className="text-body-sm text-white/75">{item.sub}</p>
                  </div>
                </div>
              ))}
            </div>

            {/* 3 Pill Tags */}
            <div className="flex flex-wrap gap-2 pt-1">
              {[
                { icon: 'photo_camera', text: t('Food Vision AI', 'التعرف بالصور') },
                { icon: 'monitoring', text: t('ML Weight Forecast', 'توقع الوزن') },
                { icon: 'barcode_scanner', text: t('Verified Barcodes', 'باركود موثق') },
              ].map((pill) => (
                <span
                  key={pill.text}
                  className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-white/10 border border-white/15 text-xs font-medium text-white/90"
                >
                  <span className="material-symbols-outlined text-[14px] text-[#85f8c4]">
                    {pill.icon}
                  </span>
                  {pill.text}
                </span>
              ))}
            </div>
          </div>

          {/* Bottom 3 Glass Cards */}
          <div className="relative z-10 grid grid-cols-1 sm:grid-cols-3 gap-3">
            <div className="p-3.5 rounded-2xl bg-black/22 border border-white/12 backdrop-blur-xs">
              <p className="text-xs font-semibold text-white">
                {t('Capture → Review → Publish', 'استقبال → مراجعة → اعتماد')}
              </p>
              <p className="text-[11px] text-white/70 mt-1 leading-relaxed">
                {t(
                  'Submissions and reports pass admin moderation first.',
                  'الطلبات والبلاغات تمر بالمراجعة قبل التفعيل.'
                )}
              </p>
            </div>
            <div className="p-3.5 rounded-2xl bg-black/22 border border-white/12 backdrop-blur-xs">
              <p className="text-xs font-semibold text-white">
                {t('Admin RBAC Portal', 'بوابة إدارة محمية')}
              </p>
              <p className="text-[11px] text-white/70 mt-1 leading-relaxed">
                {t(
                  'Super Admin & Nutrition Moderator access control.',
                  'دخول مخصص للأدمن والمشرفين المصرح لهم.'
                )}
              </p>
            </div>
            <div className="p-3.5 rounded-2xl bg-black/22 border border-white/12 backdrop-blur-xs">
              <p className="text-xs font-semibold text-white">
                {t('Flutter • Supabase • ML', 'موبايل • سحابة • ذكاء اصطناعي')}
              </p>
              <p className="text-[11px] text-white/70 mt-1 leading-relaxed">
                {t(
                  'Unified ecosystem syncing mobile and web console.',
                  'تزامن مباشر بين تطبيق الموبايل ولوحة الإدارة.'
                )}
              </p>
            </div>
          </div>
        </section>

        {/* Right Clean White Login Card */}
        <section className="lg:col-span-5 flex flex-col justify-center animate-fade-up-delay-1">
          <div className="mb-3 px-1">
            <Link
              to="/"
              className="inline-flex items-center gap-1.5 text-body-sm font-medium text-[#4a5568] hover:text-[#006948] transition-colors"
            >
              <span className="material-symbols-outlined text-[16px]">arrow_back</span>
              <span>{t('Back to home', 'العودة للرئيسية')}</span>
            </Link>
          </div>

          <div className="rounded-[28px] bg-white border border-black/6 shadow-[0_20px_50px_rgba(19,27,46,0.08)] p-7 sm:p-9 space-y-6 flex-1 flex flex-col justify-between">
            <div className="space-y-5">
              <div>
                <h2 className="font-headline-md text-[26px] font-bold text-[#131b2e] tracking-tight">
                  {t('Welcome back', 'مرحباً بعودتك')}
                </h2>
                <p className="text-body-md text-[#5b6472] mt-1 leading-relaxed">
                  {t(
                    'Sign in to manage nutrition products, user reports, and AI monitoring across SEHATI.',
                    'سجّل الدخول لإدارة المنتجات الغذائية ومراجعة البلاغات ومراقبة الذكاء الاصطناعي.'
                  )}
                </p>
              </div>

              {(errorMsg || authError) && (
                <div className="animate-scale-in flex items-start gap-2.5 p-3.5 rounded-xl bg-error-container/75 text-on-error-container text-body-sm">
                  <span className="material-symbols-outlined text-[18px] shrink-0 mt-0.5">
                    error
                  </span>
                  <span>{errorMsg || authError}</span>
                </div>
              )}

              <form onSubmit={handleSubmit} className="space-y-4">
                <div className="space-y-1.5">
                  <label
                    htmlFor="admin-email"
                    className="block text-body-sm font-semibold text-[#131b2e]"
                  >
                    {t('Email', 'البريد الإلكتروني')}
                  </label>
                  <input
                    id="admin-email"
                    type="email"
                    autoComplete="email"
                    required
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="admin@sehati.app"
                    className="w-full px-4 py-3 rounded-xl bg-[#eef2f6] border border-transparent text-body-md text-[#131b2e] placeholder:text-[#8b95a5] focus:outline-none focus:bg-white focus:border-[#105c38] focus:ring-3 focus:ring-[#105c38]/12 transition-all"
                  />
                  <span className="block text-[11px] text-[#7a8494]">
                    {t('Authorized administrator email', 'البريد الإلكتروني المعتمد للإدارة')}
                  </span>
                </div>

                <div className="space-y-1.5">
                  <label
                    htmlFor="admin-password"
                    className="block text-body-sm font-semibold text-[#131b2e]"
                  >
                    {t('Password', 'كلمة المرور')}
                  </label>
                  <div className="relative">
                    <input
                      id="admin-password"
                      type={showPassword ? 'text' : 'password'}
                      autoComplete="current-password"
                      required
                      value={password}
                      onChange={(e) => setPassword(e.target.value)}
                      placeholder="••••••••••••"
                      className="w-full px-4 pr-11 py-3 rounded-xl bg-[#eef2f6] border border-transparent text-body-md text-[#131b2e] placeholder:text-[#8b95a5] focus:outline-none focus:bg-white focus:border-[#105c38] focus:ring-3 focus:ring-[#105c38]/12 transition-all"
                    />
                    <button
                      type="button"
                      onClick={() => setShowPassword((prev) => !prev)}
                      className="absolute right-3 top-1/2 -translate-y-1/2 text-[#6d7785] hover:text-[#131b2e] cursor-pointer p-1"
                      aria-label={showPassword ? 'Hide password' : 'Show password'}
                    >
                      <span className="material-symbols-outlined text-[18px]">
                        {showPassword ? 'visibility_off' : 'visibility'}
                      </span>
                    </button>
                  </div>
                </div>

                <button
                  type="submit"
                  disabled={submitting}
                  className="w-full inline-flex items-center justify-center gap-2 py-3.5 rounded-full bg-[#24b457] hover:bg-[#1b9e49] text-white font-semibold text-body-md shadow-[0_8px_20px_rgba(36,180,87,0.28)] hover:-translate-y-0.5 disabled:opacity-60 disabled:hover:translate-y-0 transition-all cursor-pointer mt-2"
                >
                  {submitting ? (
                    <>
                      <span className="w-4 h-4 rounded-full border-2 border-white/30 border-t-white animate-spin" />
                      <span>{t('Signing In...', 'جارٍ الدخول...')}</span>
                    </>
                  ) : (
                    <span>{t('Sign In', 'تسجيل الدخول')}</span>
                  )}
                </button>
              </form>

              <div className="flex items-center justify-center gap-1.5 text-[11px] text-[#7a8494] pt-1">
                <span className="material-symbols-outlined text-[14px]">lock</span>
                <span>
                  {t(
                    'Encrypted sign-in • your session stays protected',
                    'تسجيل دخول مشفر • جلستك محمية بالكامل'
                  )}
                </span>
              </div>
            </div>

            <div className="pt-5 mt-5 border-t border-black/6 flex items-center justify-between text-[11px] text-[#7a8494]">
              <div className="flex items-center gap-4">
                <Link to="/#features" className="hover:text-[#105c38] transition-colors">
                  {t('Platform Overview', 'عن المنصة')}
                </Link>
                <Link to="/#workflow" className="hover:text-[#105c38] transition-colors">
                  {t('How It Works', 'آلية العمل')}
                </Link>
              </div>
              <span>SEHATI v2.4</span>
            </div>
          </div>
        </section>
      </div>
    </div>
  );
}
