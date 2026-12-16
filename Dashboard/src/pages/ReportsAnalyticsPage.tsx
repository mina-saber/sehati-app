import React, { useEffect, useState } from 'react';
import { useLanguage } from '../context/LanguageContext';
import { useToast } from '../context/ToastContext';
import {
  downloadTextFile,
  fetchLiveReportsAnalytics,
  type LiveReportsAnalytics,
} from '../services/adminApi';

const RANGE_TO_DAYS: Record<string, number> = {
  Today: 1,
  'Last 7 Days': 7,
  'Last 30 Days': 30,
  'Last Quarter': 90,
};

export function ReportsAnalyticsPage() {
  const { showToast } = useToast();
  const { t } = useLanguage();
  const [dateRange, setDateRange] = useState('Last 30 Days');
  const [cohortFilter, setCohortFilter] = useState('All Users (Global)');
  const [loading, setLoading] = useState(true);
  const [analytics, setAnalytics] = useState<LiveReportsAnalytics>({
    totalUsers: 0,
    activeUsers: 0,
    totalFoodLogs: 0,
    totalScans: 0,
    mealsPerUser: '0.0',
    aiScanSharePct: 0,
    cohorts: [],
    sourceBreakdown: [],
    popularMeals: [],
    primaryPath: 'M0,240 L800,240',
    secondaryPath: 'M0,240 L800,240',
    chartLabels: ['—', 'Today'],
  });

  useEffect(() => {
    let active = true;
    setLoading(true);
    fetchLiveReportsAnalytics(RANGE_TO_DAYS[dateRange] ?? 30)
      .then((res) => {
        if (active) setAnalytics(res);
      })
      .catch((err) => {
        if (active) showToast(`Failed to load analytics: ${String(err)}`, 'error');
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [dateRange, showToast]);

  const displayedCohorts =
    cohortFilter === 'All Users (Global)'
      ? analytics.cohorts
      : analytics.cohorts.filter((c) => c.name === cohortFilter);

  const activeRatePct =
    analytics.totalUsers > 0
      ? Math.round((analytics.activeUsers / analytics.totalUsers) * 1000) / 10
      : 0;

  const avgAdherencePct = (() => {
    const valid = analytics.cohorts.filter((c) => c.pct > 0);
    if (valid.length === 0) return 0;
    return Math.round(valid.reduce((acc, c) => acc + c.pct, 0) / valid.length);
  })();

  const handleExportReport = () => {
    const lines = [
      'SEHATI Live Analytics Export',
      `Window,${dateRange}`,
      `Total Users,${analytics.totalUsers}`,
      `Active Users,${analytics.activeUsers}`,
      `Logged Meals,${analytics.totalFoodLogs}`,
      `AI Vision Scans,${analytics.totalScans}`,
      `AI Share %,${analytics.aiScanSharePct}`,
      '',
      'Cohort,Users,Target Calories,Actual Avg Calories,Match %',
      ...displayedCohorts.map(
        (c) => `${c.name},${c.usersCount},"${c.targetKcal}","${c.actualKcal}",${c.pct}%`
      ),
      '',
      'Rank,Popular Dish,Avg Calories,Avg Macros,Total Logs',
      ...analytics.popularMeals.map(
        (m) => `${m.rank},"${m.name.replace(/"/g, '""')}","${m.kcal}","${m.macros}",${m.logsCount}`
      ),
    ];
    downloadTextFile(`sehati_analytics_${RANGE_TO_DAYS[dateRange] ?? 30}d.csv`, lines.join('\n'));
    showToast(`Exported live ${cohortFilter} report (${dateRange}) as CSV.`);
  };

  return (
    <div className="flex flex-col w-full p-4 lg:p-space-lg gap-space-xl max-w-[1600px] mx-auto">
      {/* Header */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-space-md">
        <div className="flex flex-col gap-space-xs max-w-2xl">
          <div className="flex items-center gap-2">
            <span className="px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-label-sm uppercase tracking-wider">
              {loading ? t('Syncing...', 'جارٍ التحديث...') : t('Live Supabase Telemetry', 'بيانات حية من Supabase')}
            </span>
          </div>
          <h1 className="font-display-lg text-display-lg text-on-surface tracking-tight">
            {t('System Reports & Usage Analytics', 'التقارير والتحليلات المباشرة')}
          </h1>
          <p className="font-body-md text-body-md text-on-surface-variant">
            {t(
              'Real platform activity metrics, meal logging frequency, cohort adherence, and top dishes aggregated directly from Supabase.',
              'مقاييس حقيقية لنشاط المنصة ومعدل تسجيل الوجبات والتزام الأهداف مجمعة مباشرة من قاعدة البيانات.'
            )}
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-space-sm">
          <div className="relative">
            <select
              value={dateRange}
              onChange={(e) => setDateRange(e.target.value)}
              className="h-11 pl-10 pr-8 rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0] text-on-surface font-label-md text-label-md appearance-none cursor-pointer focus:outline-none"
            >
              <option>Today</option>
              <option>Last 7 Days</option>
              <option>Last 30 Days</option>
              <option>Last Quarter</option>
            </select>
            <span className="material-symbols-outlined text-[18px] text-outline absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none">
              calendar_today
            </span>
            <span className="material-symbols-outlined text-[18px] text-outline absolute right-2.5 top-1/2 -translate-y-1/2 pointer-events-none">
              expand_more
            </span>
          </div>

          <div className="relative">
            <select
              value={cohortFilter}
              onChange={(e) => setCohortFilter(e.target.value)}
              className="h-11 pl-4 pr-10 rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0] text-on-surface font-label-md text-label-md appearance-none cursor-pointer hover:bg-surface-container-low transition-colors outline-none focus:ring-1 focus:ring-primary"
            >
              <option value="All Users (Global)">Cohort: All Users (Global)</option>
              <option value="Weight Loss">Cohort: Weight Loss</option>
              <option value="Muscle Gain">Cohort: Muscle Gain</option>
              <option value="Maintenance">Cohort: Maintenance</option>
            </select>
            <span className="material-symbols-outlined absolute right-3 top-3 pointer-events-none text-outline text-[18px]">
              tune
            </span>
          </div>

          <button
            type="button"
            onClick={handleExportReport}
            className="h-11 px-space-md rounded-xl bg-primary text-on-primary font-label-md text-label-md flex items-center gap-space-xs hover:bg-primary-container shadow-md transition-all active:scale-95 cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">download</span>
            <span>Export CSV</span>
          </button>
        </div>
      </div>

      {/* 4 Live KPI Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-space-md">
        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm text-label-sm text-outline uppercase tracking-wider">
              Active Users
            </span>
            <div className="w-8 h-8 rounded-lg bg-surface-container-high flex items-center justify-center text-primary">
              <span className="material-symbols-outlined text-[20px]">group</span>
            </div>
          </div>
          <div className="my-space-md">
            <div className="font-metric-display text-metric-display text-on-surface font-bold tracking-tight">
              {analytics.activeUsers.toLocaleString()}
            </div>
            <span className="font-body-sm text-body-sm text-outline">
              of {analytics.totalUsers.toLocaleString()} registered accounts
            </span>
          </div>
          <div className="pt-space-sm bg-surface-container-low px-3 py-2 rounded-lg flex items-center justify-between">
            <span className="font-body-sm text-body-sm text-on-surface-variant">Active Rate</span>
            <span className="font-label-sm text-label-sm text-primary font-bold">{activeRatePct}%</span>
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm text-label-sm text-outline uppercase tracking-wider">
              Logged Meals ({dateRange})
            </span>
            <div className="w-8 h-8 rounded-lg bg-secondary-container/40 flex items-center justify-center text-secondary">
              <span className="material-symbols-outlined text-[20px]">restaurant</span>
            </div>
          </div>
          <div className="my-space-md">
            <div className="font-metric-display text-metric-display text-on-surface font-bold tracking-tight">
              {analytics.totalFoodLogs.toLocaleString()}
            </div>
            <span className="font-body-sm text-body-sm text-outline">Verified entries in food_logs</span>
          </div>
          <div className="pt-space-sm bg-surface-container-low px-3 py-2 rounded-lg flex items-center justify-between">
            <span className="font-body-sm text-body-sm text-on-surface-variant">Avg / Active User</span>
            <span className="font-label-sm text-label-sm text-secondary font-bold">
              {analytics.mealsPerUser} logs
            </span>
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm text-label-sm text-outline uppercase tracking-wider">
              AI Food Scanner Share
            </span>
            <div className="w-8 h-8 rounded-lg bg-tertiary-fixed flex items-center justify-center text-tertiary">
              <span className="material-symbols-outlined text-[20px]">bolt</span>
            </div>
          </div>
          <div className="my-space-md">
            <div className="font-metric-display text-metric-display text-on-surface font-bold tracking-tight">
              {analytics.aiScanSharePct}%
            </div>
            <span className="font-body-sm text-body-sm text-outline">
              {analytics.totalScans.toLocaleString()} AI vision scans in range
            </span>
          </div>
          <div className="w-full bg-surface-container h-1.5 rounded-full overflow-hidden">
            <div
              className="bg-tertiary h-full rounded-full"
              style={{ width: `${Math.min(100, analytics.aiScanSharePct)}%` }}
            />
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm text-label-sm text-outline uppercase tracking-wider">
              Avg Cohort Calorie Match
            </span>
            <div className="w-8 h-8 rounded-lg bg-primary-fixed flex items-center justify-center text-on-primary-fixed">
              <span className="material-symbols-outlined text-[20px]">verified</span>
            </div>
          </div>
          <div className="my-space-md">
            <div className="font-metric-display text-metric-display text-on-surface font-bold tracking-tight">
              {avgAdherencePct > 0 ? `${avgAdherencePct}%` : '—'}
            </div>
            <span className="font-body-sm text-body-sm text-outline">
              Actual intake vs active goal target
            </span>
          </div>
          <div className="pt-space-sm bg-surface-container-low px-3 py-2 rounded-lg flex items-center justify-between">
            <span className="font-body-sm text-body-sm text-on-surface-variant">Active Goals</span>
            <span className="font-label-sm text-label-sm text-primary font-bold">
              {analytics.cohorts.reduce((a, b) => a + b.usersCount, 0)} users
            </span>
          </div>
        </div>
      </div>

      {/* Live Trend Chart + Goal Cohorts */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-space-lg">
        <div className="lg:col-span-8 p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
            <div>
              <h2 className="font-title-md text-title-md text-on-surface font-bold">
                Food Logs vs AI Vision Scan Volume ({dateRange})
              </h2>
              <p className="font-body-sm text-body-sm text-outline">
                Plotted directly from Supabase `ai_scan_sessions` and `food_logs`
              </p>
            </div>
            <div className="flex items-center gap-space-md">
              <div className="flex items-center gap-2">
                <span className="w-3 h-3 rounded-full bg-primary" />
                <span className="font-body-sm text-body-sm text-on-surface-variant">AI Scans</span>
              </div>
              <div className="flex items-center gap-2">
                <span className="w-3 h-3 rounded-full bg-tertiary" />
                <span className="font-body-sm text-body-sm text-on-surface-variant">Manual / Other</span>
              </div>
            </div>
          </div>

          <div className="w-full h-72 pt-space-md relative flex flex-col justify-end">
            <svg className="w-full h-56 overflow-visible" preserveAspectRatio="none" viewBox="0 0 800 260">
              <line stroke="#eaedff" strokeDasharray="4" strokeWidth="1" x1="0" x2="800" y1="40" y2="40" />
              <line stroke="#eaedff" strokeDasharray="4" strokeWidth="1" x1="0" x2="800" y1="105" y2="105" />
              <line stroke="#eaedff" strokeDasharray="4" strokeWidth="1" x1="0" x2="800" y1="170" y2="170" />
              <line stroke="#bccac0" strokeWidth="1" x1="0" x2="800" y1="240" y2="240" />
              <path d={analytics.secondaryPath} fill="none" stroke="#4648d4" strokeDasharray="4 2" strokeLinecap="round" strokeWidth="2.5" />
              <path d={analytics.primaryPath} fill="none" stroke="#006948" strokeLinecap="round" strokeWidth="3" />
            </svg>
            <div className="flex justify-between items-center pt-2 text-outline font-body-sm text-body-sm">
              {analytics.chartLabels.map((lbl, idx) => (
                <span key={`${lbl}-${idx}`}>{lbl}</span>
              ))}
            </div>
          </div>
        </div>

        {/* Live Goal Cohorts */}
        <div className="lg:col-span-4 p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-md">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="font-title-md text-title-md text-on-surface font-bold">
                Caloric Target Adherence
              </h2>
              <p className="font-body-sm text-body-sm text-outline">
                Real target vs logged average per active goal cohort
              </p>
            </div>
            <span className="material-symbols-outlined text-outline">pie_chart</span>
          </div>

          <div className="space-y-space-md">
            {displayedCohorts.length === 0 ? (
              <p className="font-body-sm text-outline py-6 text-center">
                No active user goal cohorts recorded yet.
              </p>
            ) : (
              displayedCohorts.map((c) => (
                <div key={c.name} className="p-3 rounded-xl bg-surface-container-low flex flex-col gap-2">
                  <div className="flex items-center justify-between">
                    <span className="font-label-md text-label-md text-on-surface">
                      {c.name} ({c.usersCount})
                    </span>
                    <span className="px-2 py-0.5 rounded-full font-label-sm text-label-sm font-bold bg-primary-fixed text-on-primary-fixed">
                      {c.pct > 0 ? `${c.pct}% Match` : 'No logs'}
                    </span>
                  </div>
                  <div className="flex items-baseline justify-between font-body-sm text-body-sm">
                    <span className="text-outline">
                      Target: <strong className="text-on-surface">{c.targetKcal}</strong>
                    </span>
                    <span className="text-outline">
                      Logged: <strong className="text-primary">{c.actualKcal}</strong>
                    </span>
                  </div>
                  <div className="w-full bg-surface-container h-2 rounded-full overflow-hidden">
                    <div className="bg-primary h-full rounded-full" style={{ width: `${c.pct}%` }} />
                  </div>
                </div>
              ))
            )}
          </div>
        </div>
      </div>

      {/* Input Source Breakdown + Live Popular Logged Meals */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-space-lg">
        <div className="lg:col-span-5 p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-md">
          <div>
            <div className="flex items-center justify-between">
              <h2 className="font-title-md text-title-md text-on-surface font-bold">
                Logging Sources Breakdown
              </h2>
              <span className="material-symbols-outlined text-outline">eco</span>
            </div>
            <p className="font-body-sm text-body-sm text-outline mt-1">
              Live share of how users record food in Supabase ({analytics.totalFoodLogs} entries)
            </p>
          </div>
          <div className="space-y-4">
            {analytics.sourceBreakdown.map((cat) => (
              <div key={cat.label}>
                <div className="flex justify-between items-center mb-1">
                  <span className="font-body-md text-body-md text-on-surface font-medium flex items-center gap-1.5">
                    <span className={`w-2.5 h-2.5 rounded-full ${cat.color}`} />
                    {cat.label}
                  </span>
                  <span className="font-label-sm text-label-sm font-bold text-on-surface">
                    {cat.count} ({cat.pct}%)
                  </span>
                </div>
                <div className="w-full bg-surface-container-high h-2.5 rounded-full overflow-hidden">
                  <div className={`${cat.color} h-full rounded-full`} style={{ width: `${cat.pct}%` }} />
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Popular Logged Meals */}
        <div className="lg:col-span-7 p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-md">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="font-title-md text-title-md text-on-surface font-bold">
                Most Popular Logged Meals ({dateRange})
              </h2>
              <p className="font-body-sm text-body-sm text-outline">
                Top dishes ranked by real count in `food_logs`
              </p>
            </div>
            <span className="material-symbols-outlined text-outline">star</span>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left">
              <thead>
                <tr className="bg-surface-container-low text-outline font-label-sm text-label-sm uppercase tracking-wider">
                  <th className="py-2.5 px-3 rounded-l-lg">Rank &amp; Dish</th>
                  <th className="py-2.5 px-3">Avg Calories</th>
                  <th className="py-2.5 px-3">Avg Macros</th>
                  <th className="py-2.5 px-3 text-right rounded-r-lg">Total Logs</th>
                </tr>
              </thead>
              <tbody>
                {analytics.popularMeals.length === 0 ? (
                  <tr>
                    <td colSpan={4} className="py-8 text-center font-body-sm text-outline">
                      No meals logged in this window yet.
                    </td>
                  </tr>
                ) : (
                  analytics.popularMeals.map((meal) => (
                    <tr key={meal.name} className="hover:bg-surface-container-low/70 transition-colors">
                      <td className="py-3 px-3">
                        <div className="flex items-center gap-3">
                          <span
                            className={`w-6 h-6 rounded-full flex items-center justify-center font-label-sm text-label-sm font-bold shrink-0 ${
                              meal.rank === 1
                                ? 'bg-primary text-on-primary'
                                : 'bg-surface-container-high text-on-surface'
                            }`}
                          >
                            {meal.rank}
                          </span>
                          <span className="font-label-md text-label-md text-on-surface">{meal.name}</span>
                        </div>
                      </td>
                      <td className="py-3 px-3 font-body-md text-body-md text-on-surface whitespace-nowrap">
                        {meal.kcal}
                      </td>
                      <td className="py-3 px-3 whitespace-nowrap">
                        <span className="font-body-sm text-body-sm text-outline">{meal.macros}</span>
                      </td>
                      <td className="py-3 px-3 text-right">
                        <span
                          className={`font-label-md text-label-md font-bold ${
                            meal.rank === 1 ? 'text-primary' : 'text-on-surface'
                          }`}
                        >
                          {meal.logsCount}
                        </span>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
}
