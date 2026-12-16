import React, { useEffect, useState } from 'react';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import { fetchUsers, type LiveUserRow } from '../services/adminApi';

export function MobileProfilePreviewPage() {
  const { showToast } = useToast();
  const [liveUser, setLiveUser] = useState<LiveUserRow | null>(null);
  const [language, setLanguage] = useState('English (US)');
  const [appearance, setAppearance] = useState('Light Mode');
  const [units, setUnits] = useState('Metric (kg, kcal)');
  const [weekDay, setWeekDay] = useState('Saturday (MENA)');
  const [activeSheet, setActiveSheet] = useState<string | null>(null);
  const [toggles, setToggles] = useState({
    meal: true,
    hydration: true,
    summary: true,
    milestones: true,
    coach: true,
  });

  useEffect(() => {
    let active = true;
    fetchUsers()
      .then((users) => {
        if (active && users.length > 0) setLiveUser(users[0]);
      })
      .catch(() => {
        // leave liveUser null if no users yet
      });
    return () => {
      active = false;
    };
  }, []);

  const displayName = liveUser?.fullName ?? 'SEHATI Member';
  const displayEmail = liveUser?.email ?? 'member@sehati.app';
  const displayInitials = displayName
    .split(' ')
    .map((p) => p[0])
    .filter(Boolean)
    .slice(0, 2)
    .join('')
    .toUpperCase() || 'SM';

  const flipToggle = (key: keyof typeof toggles) => {
    setToggles((prev) => {
      const next = !prev[key];
      showToast(`Reminder ${next ? 'enabled' : 'disabled'}.`, 'info');
      return { ...prev, [key]: next };
    });
  };

  return (
    <div className="px-4 lg:px-space-lg py-space-lg max-w-[1200px] mx-auto flex flex-col items-center gap-space-lg">
      <div className="w-full flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
        <div>
          <span className="font-label-sm uppercase tracking-wider text-primary">
            Screen 23 • Companion App Preview
          </span>
          <h1 className="font-headline-md text-on-surface">
            SEHATI Mobile Profile &amp; User Preferences
          </h1>
          <p className="font-body-sm text-on-surface-variant">
            Interactive mobile viewport simulation for end-user account, dietary profile, and
            notification preferences.
          </p>
        </div>
      </div>

      {/* Mobile Viewport Frame */}
      <div className="w-full max-w-[420px] bg-surface rounded-3xl shadow-xl border border-[#E2E8F0] p-4 space-y-space-md relative overflow-hidden">
        {/* Profile Hero Card */}
        <section className="bg-surface-container-lowest rounded-2xl shadow-sm p-4 relative overflow-hidden">
          <div className="flex items-start gap-3.5">
            <div className="relative flex-shrink-0">
              <SmartImage
                src={liveUser?.avatarUrl ?? ''}
                alt={displayName}
                fallbackText={displayInitials}
                className="w-16 h-16 rounded-2xl object-cover shadow-sm"
              />
              <div className="absolute -bottom-1 -right-1 w-5 h-5 rounded-full bg-primary flex items-center justify-center shadow-sm">
                <span className="material-symbols-outlined text-on-primary text-[13px]">
                  verified
                </span>
              </div>
            </div>
            <div className="flex-1 min-w-0">
              <h2 className="text-[18px] font-bold text-on-surface truncate">{displayName}</h2>
              <p className="text-[12px] text-outline truncate">{displayEmail}</p>
              <div className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-primary/10 text-primary mt-2">
                <span className="w-1.5 h-1.5 rounded-full bg-primary animate-pulse" />
                <span className="text-[11px] font-semibold">
                  {liveUser
                    ? `Goal: ${liveUser.goalFocus ?? 'Balanced'} • ${(liveUser.dailyCalorieTarget ?? 2000).toLocaleString()} kcal`
                    : 'SEHATI Live Sync'}
                </span>
              </div>
            </div>
          </div>

          <div className="flex items-center justify-between pt-3 mt-3.5 bg-surface-container-low/60 rounded-xl px-3 py-2">
            <span className="text-[11px] font-semibold text-outline">
              ID: <strong className="text-on-surface">{liveUser ? `#${liveUser.id.slice(0, 6).toUpperCase()}` : 'N/A'}</strong>
            </span>
            <button
              type="button"
              onClick={() => showToast('Profile editing unlocked')}
              className="inline-flex items-center gap-1 px-3 py-1.5 rounded-full bg-primary text-on-primary text-[12px] font-semibold cursor-pointer"
            >
              <span className="material-symbols-outlined text-[15px]">edit</span>
              <span>Edit Profile</span>
            </button>
          </div>
        </section>

        {/* Account Settings */}
        <section className="space-y-1.5">
          <div className="px-1 flex items-center justify-between">
            <h3 className="text-[11px] font-bold uppercase tracking-wider text-outline">
              Account Settings
            </h3>
            <span className="text-[11px] font-semibold text-primary bg-primary/10 px-2 py-0.5 rounded-full">
              Synced 2m ago
            </span>
          </div>
          <div className="bg-surface-container-lowest rounded-2xl shadow-sm overflow-hidden divide-y divide-surface-container">
            {[
              {
                icon: 'person',
                title: 'Personal Information',
                sub: liveUser
                  ? `${liveUser.biologicalSex} • ${liveUser.heightCm} cm • ${liveUser.currentWeightKg} kg • ${liveUser.activityLevel}`
                  : 'Profile measurements synced from user account',
                cls: 'bg-primary/10 text-primary',
              },
              {
                icon: 'restaurant_menu',
                title: 'Health & Dietary Profile',
                sub: liveUser
                  ? `${liveUser.goalFocus ?? 'Balanced'} • ${(liveUser.dailyCalorieTarget ?? 2000).toLocaleString()} kcal/day target`
                  : 'Caloric & macro preferences synced from DB',
                cls: 'bg-secondary-fixed text-on-secondary-fixed',
              },
              { icon: 'security', title: 'Password & Security', sub: 'Supabase Auth • Session Protected', cls: 'bg-tertiary-fixed text-on-tertiary-fixed' },
            ].map((row) => (
              <button
                key={row.title}
                type="button"
                onClick={() => showToast(`Opened ${row.title}`, 'info')}
                className="w-full px-4 py-3.5 flex items-center justify-between gap-3 text-left hover:bg-surface-container-low/50 cursor-pointer"
              >
                <div className="flex items-center gap-3 min-w-0">
                  <div className={`w-10 h-10 rounded-xl flex items-center justify-center shrink-0 ${row.cls}`}>
                    <span className="material-symbols-outlined text-[20px]">{row.icon}</span>
                  </div>
                  <div className="min-w-0">
                    <p className="text-[14px] font-semibold text-on-surface">{row.title}</p>
                    <p className="text-[12px] text-outline truncate">{row.sub}</p>
                  </div>
                </div>
                <span className="material-symbols-outlined text-outline text-[20px]">
                  chevron_right
                </span>
              </button>
            ))}
          </div>
        </section>

        {/* App Preferences */}
        <section className="space-y-1.5">
          <div className="px-1 flex items-center justify-between">
            <h3 className="text-[11px] font-bold uppercase tracking-wider text-outline">
              App Preferences
            </h3>
            <span className="text-[11px] font-semibold text-outline bg-surface-container px-2 py-0.5 rounded-full">
              Customizable
            </span>
          </div>
          <div className="bg-surface-container-lowest rounded-2xl shadow-sm overflow-hidden divide-y divide-surface-container">
            {[
              { key: 'language', icon: 'language', title: 'Language', val: language },
              { key: 'appearance', icon: 'palette', title: 'Appearance', val: appearance },
              { key: 'units', icon: 'straighten', title: 'Measurement Units', val: units },
              { key: 'weekDay', icon: 'calendar_today', title: 'First Day of Week', val: weekDay },
            ].map((pref) => (
              <button
                key={pref.key}
                type="button"
                onClick={() => setActiveSheet(pref.key)}
                className="w-full px-4 py-3 flex items-center justify-between gap-3 text-left hover:bg-surface-container-low/50 cursor-pointer"
              >
                <div className="flex items-center gap-3">
                  <div className="w-9 h-9 rounded-xl bg-surface-container flex items-center justify-center">
                    <span className="material-symbols-outlined text-[18px]">{pref.icon}</span>
                  </div>
                  <span className="text-[14px] font-semibold text-on-surface">{pref.title}</span>
                </div>
                <span className="px-2 py-0.5 rounded-full bg-surface-container text-on-surface text-[11px] font-semibold">
                  {pref.val}
                </span>
              </button>
            ))}
          </div>
        </section>

        {/* Notifications & Reminders */}
        <section className="space-y-1.5">
          <div className="px-1 flex items-center justify-between">
            <h3 className="text-[11px] font-bold uppercase tracking-wider text-outline">
              Notifications &amp; Reminders
            </h3>
            <span className="text-[11px] font-semibold text-primary bg-primary/10 px-2 py-0.5 rounded-full">
              {Object.values(toggles).filter(Boolean).length} Active
            </span>
          </div>
          <div className="bg-surface-container-lowest rounded-2xl shadow-sm p-2 space-y-1">
            {[
              { key: 'meal' as const, title: 'Meal Log Reminders', sub: 'Breakfast 8:00 AM • Lunch 1:00 PM' },
              { key: 'hydration' as const, title: 'Hydration Nudges', sub: 'Hourly 250ml prompt' },
              { key: 'summary' as const, title: 'Daily Nutrition Summary', sub: 'Evening metabolic review at 9:00 PM' },
              { key: 'milestones' as const, title: 'Goal Milestones', sub: 'Weekly weight trend & streak achievements' },
              { key: 'coach' as const, title: 'AI Coach Proactive Alerts', sub: 'Real-time macro balance & swap advice' },
            ].map((t) => (
              <div
                key={t.key}
                className="p-2.5 flex items-center justify-between gap-3 rounded-xl hover:bg-surface-container-low/40"
              >
                <div className="min-w-0">
                  <p className="text-[13px] font-semibold text-on-surface">{t.title}</p>
                  <p className="text-[11px] text-outline truncate">{t.sub}</p>
                </div>
                <button
                  type="button"
                  onClick={() => flipToggle(t.key)}
                  className={`w-11 h-6 rounded-full p-0.5 flex items-center transition-colors shrink-0 cursor-pointer ${
                    toggles[t.key] ? 'bg-primary justify-end' : 'bg-surface-container-highest justify-start'
                  }`}
                >
                  <span className="w-5 h-5 rounded-full bg-white shadow-sm" />
                </button>
              </div>
            ))}
          </div>
        </section>

        {/* Bottom Sheet Selector */}
        {activeSheet && (
          <div
            className="absolute inset-0 bg-inverse-surface/40 backdrop-blur-xs flex items-end z-20"
            onClick={() => setActiveSheet(null)}
          >
            <div
              className="w-full bg-surface-container-lowest rounded-t-3xl p-5 shadow-2xl space-y-3"
              onClick={(e) => e.stopPropagation()}
            >
              <div className="flex items-center justify-between">
                <h4 className="font-headline-sm text-on-surface capitalize">
                  Select {activeSheet}
                </h4>
                <button
                  type="button"
                  onClick={() => setActiveSheet(null)}
                  className="w-8 h-8 rounded-full bg-surface-container flex items-center justify-center cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[18px]">close</span>
                </button>
              </div>
              <div className="space-y-2">
                {(activeSheet === 'language'
                  ? ['English (US)', 'العربية (Arabic)', 'Français']
                  : activeSheet === 'appearance'
                  ? ['Light Mode', 'Dark Mode', 'System Default']
                  : activeSheet === 'units'
                  ? ['Metric (kg, kcal)', 'Imperial (lbs, oz)']
                  : ['Saturday (MENA)', 'Sunday (US)', 'Monday (ISO)']
                ).map((opt) => (
                  <button
                    key={opt}
                    type="button"
                    onClick={() => {
                      if (activeSheet === 'language') setLanguage(opt);
                      if (activeSheet === 'appearance') setAppearance(opt);
                      if (activeSheet === 'units') setUnits(opt);
                      if (activeSheet === 'weekDay') setWeekDay(opt);
                      showToast(`Updated to ${opt}`);
                      setActiveSheet(null);
                    }}
                    className="w-full p-3 rounded-xl bg-surface-container-low hover:bg-primary/10 text-left font-label-md text-on-surface cursor-pointer"
                  >
                    {opt}
                  </button>
                ))}
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
