import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useLanguage } from '../context/LanguageContext';
import { useToast } from '../context/ToastContext';
import {
  downloadTextFile,
  fetchOverviewChartSeries,
  fetchOverviewDashboardData,
  formatRelativeTime,
  type LiveAuditRow,
  type LiveReportRow,
  type LiveSubmissionRow,
  type OverviewChartSeries,
  type OverviewMetrics,
} from '../services/adminApi';

type RangeKey = '7 Days' | '30 Days' | '90 Days' | '12 Months';

const RANGE_DAYS: Record<RangeKey, number> = {
  '7 Days': 7,
  '30 Days': 30,
  '90 Days': 90,
  '12 Months': 365,
};

export function AdminDashboardPage() {
  const navigate = useNavigate();
  const { t } = useLanguage();
  const { showToast } = useToast();
  const [range, setRange] = useState<RangeKey>('30 Days');
  const [quickActionOpen, setQuickActionOpen] = useState(false);
  const [loading, setLoading] = useState(true);
  const [metrics, setMetrics] = useState<OverviewMetrics>({
    totalUsers: 0,
    activeUsers: 0,
    totalFoodLogs: 0,
    totalScans: 0,
    pendingSubmissions: 0,
    pendingReports: 0,
    verifiedProducts: 0,
    avgConfidencePct: 0,
  });
  const [recentSubmissions, setRecentSubmissions] = useState<LiveSubmissionRow[]>([]);
  const [recentReports, setRecentReports] = useState<LiveReportRow[]>([]);
  const [recentLogs, setRecentLogs] = useState<LiveAuditRow[]>([]);
  const [chart, setChart] = useState<OverviewChartSeries>({
    aiTotal: 0,
    manualTotal: 0,
    aiRateLabel: '0 total',
    aiPctLabel: '(0%)',
    manualRateLabel: '0 total',
    manualPctLabel: '(0%)',
    labels: ['—', 'Today'],
    primaryPath: 'M0,240 L800,240',
    secondaryPath: 'M0,240 L800,240',
    lastPointPrimary: { x: 800, y: 240 },
    lastPointSecondary: { x: 800, y: 240 },
  });

  useEffect(() => {
    let active = true;
    fetchOverviewDashboardData()
      .then((res) => {
        if (!active) return;
        setMetrics(res.metrics);
        setRecentSubmissions(res.recentSubmissions);
        setRecentReports(res.recentReports);
        setRecentLogs(res.recentLogs);
      })
      .catch((err) => {
        if (active) showToast(`Failed to load live dashboard metrics: ${String(err)}`, 'error');
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [showToast]);

  useEffect(() => {
    let active = true;
    fetchOverviewChartSeries(RANGE_DAYS[range])
      .then((series) => {
        if (active) setChart(series);
      })
      .catch(() => {});
    return () => {
      active = false;
    };
  }, [range]);

  const pendingTotal = metrics.pendingSubmissions + metrics.pendingReports;

  const handleExportSummary = () => {
    const csv = [
      'Metric,Value',
      `Range,${range}`,
      `Total Users,${metrics.totalUsers}`,
      `Active Users,${metrics.activeUsers}`,
      `Total Food Logs,${metrics.totalFoodLogs}`,
      `Total AI Scans,${metrics.totalScans}`,
      `Mean Vision Confidence %,${metrics.avgConfidencePct}`,
      `Verified Products,${metrics.verifiedProducts}`,
      `Pending Submissions,${metrics.pendingSubmissions}`,
      `Pending Reports,${metrics.pendingReports}`,
      `AI Scans in Range,${chart.aiTotal}`,
      `Manual Logs in Range,${chart.manualTotal}`,
    ].join('\n');
    downloadTextFile(`sehati_admin_summary_${RANGE_DAYS[range]}d.csv`, csv);
    showToast(`Exported live Admin Summary (${range}) as CSV.`);
  };

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full gap-space-lg max-w-[1600px] mx-auto">
      {/* Operational Header Area */}
      <div className="flex flex-col xl:flex-row xl:items-end justify-between gap-space-md">
        <div className="flex flex-col max-w-2xl">
          <div className="flex items-center gap-space-xs mb-1">
            <span className="font-label-sm text-label-sm uppercase tracking-wider text-primary">
              {t('Core Overview', 'النظرة العامة')}
            </span>
            <span className="text-outline-variant text-[12px]">•</span>
            <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
              {t('Real-Time Metrics', 'بيانات لحظية')}
            </span>
          </div>
          <h1 className="font-display-lg text-display-lg text-on-surface tracking-tight">
            {t('Admin Dashboard', 'لوحة تحكم الإدارة')}
          </h1>
          <p className="font-body-md text-body-md text-on-surface-variant mt-1">
            {t(
              'Operational overview of SEHATI smart nutrition tracking, food AI recognition pipeline, and user activity metrics.',
              'نظرة تشغيلية شاملة على متابعة التغذية، نماذج التعرف على الطعام، ونشاط المستخدمين في SEHATI.'
            )}
          </p>
        </div>

        {/* Header Action Controls */}
        <div className="flex flex-wrap items-center gap-space-sm">
          <div className="relative">
            <select
              value={range}
              onChange={(e) => setRange(e.target.value as RangeKey)}
              className="appearance-none h-10 pl-9 pr-8 bg-surface-container-lowest hover:bg-surface-container-low rounded-xl font-label-md text-label-md text-on-surface shadow-sm cursor-pointer focus:outline-none border border-[#E2E8F0]"
            >
              <option value="7 Days">Last 7 Days</option>
              <option value="30 Days">Last 30 Days</option>
              <option value="90 Days">Last 90 Days</option>
              <option value="12 Months">Last 12 Months</option>
            </select>
            <span className="material-symbols-outlined text-[18px] text-primary absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none">
              calendar_month
            </span>
            <span className="material-symbols-outlined text-[16px] text-outline absolute right-2.5 top-1/2 -translate-y-1/2 pointer-events-none">
              expand_more
            </span>
          </div>
          <button
            type="button"
            onClick={handleExportSummary}
            className="h-10 flex items-center gap-space-xs bg-surface-container-lowest hover:bg-surface-container-low text-on-surface px-space-md rounded-xl font-label-md text-label-md shadow-sm border border-[#E2E8F0] transition-colors cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px] text-outline">download</span>
            <span>Export Summary</span>
          </button>
          <button
            type="button"
            onClick={() => setQuickActionOpen(true)}
            className="h-10 flex items-center gap-space-xs bg-primary hover:bg-primary-container text-on-primary px-space-md rounded-xl font-label-md text-label-md shadow-md transition-all cursor-pointer"
          >
            <span className="material-symbols-outlined text-[20px]">add</span>
            <span>Quick Action</span>
          </button>
        </div>
      </div>

      {/* High-Density SaaS KPI Matrix */}
      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-space-md">
        <div
          onClick={() => navigate('/admin/users')}
          className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow cursor-pointer"
        >
          <div className="absolute -right-4 -top-4 w-24 h-24 bg-primary-fixed/20 rounded-full blur-xl pointer-events-none" />
          <div className="flex items-start justify-between">
            <div className="flex flex-col">
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-on-surface-variant">
                {t('Total Registered Users', 'إجمالي المستخدمين')}{' '}
                <span className="ml-1 px-1.5 py-0.5 rounded bg-primary-fixed/40 text-primary text-[10px] font-semibold normal-case">
                  {loading ? t('Loading...', 'جارٍ التحميل...') : t('Live DB', 'مباشر')}
                </span>
              </span>
              <span className="font-metric-display text-metric-display text-on-surface mt-1">
                {metrics.totalUsers.toLocaleString()}
              </span>
            </div>
            <div className="w-10 h-10 rounded-xl bg-primary-fixed/50 flex items-center justify-center text-primary">
              <span className="material-symbols-outlined text-[22px]">group</span>
            </div>
          </div>
          <div className="mt-4 pt-3 flex items-center justify-between text-on-surface-variant">
            <div className="flex items-center gap-1 font-label-sm text-label-sm text-primary">
              <span className="material-symbols-outlined text-[16px]">verified_user</span>
              <span>{metrics.activeUsers} Active</span>
            </div>
            <span className="font-body-sm text-body-sm text-outline">
              {metrics.verifiedProducts} Verified Foods
            </span>
          </div>
        </div>

        <div
          onClick={() => navigate('/admin/ai-monitoring')}
          className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow cursor-pointer"
        >
          <div className="absolute -right-4 -top-4 w-24 h-24 bg-secondary-fixed/20 rounded-full blur-xl pointer-events-none" />
          <div className="flex items-start justify-between">
            <div className="flex flex-col">
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-on-surface-variant">
                {t('AI Food Scans', 'عمليات المسح بالـ AI')}{' '}
                <span className="ml-1 px-1.5 py-0.5 rounded bg-secondary-fixed/50 text-secondary text-[10px] font-semibold normal-case">
                  {t('Live DB', 'مباشر')}
                </span>
              </span>
              <span className="font-metric-display text-metric-display text-on-surface mt-1">
                {metrics.totalScans.toLocaleString()}
              </span>
            </div>
            <div className="w-10 h-10 rounded-xl bg-secondary-fixed/50 flex items-center justify-center text-secondary">
              <span className="material-symbols-outlined text-[22px]">center_focus_strong</span>
            </div>
          </div>
          <div className="mt-4 pt-3 flex items-center justify-between text-on-surface-variant">
            <div className="flex items-center gap-1 font-label-sm text-label-sm text-secondary">
              <span className="material-symbols-outlined text-[16px]">auto_awesome</span>
              <span>{metrics.avgConfidencePct > 0 ? `${metrics.avgConfidencePct}% avg conf.` : 'Ready'}</span>
            </div>
            <span className="font-body-sm text-body-sm text-outline">Vision sessions</span>
          </div>
        </div>

        <div
          onClick={() => navigate('/admin/reports-analytics')}
          className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow cursor-pointer"
        >
          <div className="absolute -right-4 -top-4 w-24 h-24 bg-tertiary-fixed/40 rounded-full blur-xl pointer-events-none" />
          <div className="flex items-start justify-between">
            <div className="flex flex-col">
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-on-surface-variant">
                {t('Total Food Logs', 'إجمالي الوجبات المسجلة')}{' '}
                <span className="ml-1 px-1.5 py-0.5 rounded bg-tertiary-fixed text-tertiary text-[10px] font-semibold normal-case">
                  {t('Live DB', 'مباشر')}
                </span>
              </span>
              <span className="font-metric-display text-metric-display text-on-surface mt-1">
                {metrics.totalFoodLogs.toLocaleString()}
              </span>
            </div>
            <div className="w-10 h-10 rounded-xl bg-tertiary-fixed flex items-center justify-center text-tertiary">
              <span className="material-symbols-outlined text-[22px]">menu_book</span>
            </div>
          </div>
          <div className="mt-4 pt-3 flex items-center justify-between text-on-surface-variant">
            <div className="flex items-center gap-1 font-label-sm text-label-sm text-tertiary">
              <span className="material-symbols-outlined text-[16px]">insights</span>
              <span>Diary Sync</span>
            </div>
            <span className="font-body-sm text-body-sm text-outline">Supabase `food_logs`</span>
          </div>
        </div>

        <div
          onClick={() => navigate('/admin/reports-management')}
          className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow cursor-pointer"
        >
          <div className="absolute -right-4 -top-4 w-24 h-24 bg-error-container/40 rounded-full blur-xl pointer-events-none" />
          <div className="flex items-start justify-between">
            <div className="flex flex-col">
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-on-surface-variant">
                {t('Moderation Queue', 'قائمة المراجعة')}{' '}
                <span className="ml-1 px-1.5 py-0.5 rounded bg-surface-container text-on-surface text-[10px] font-semibold normal-case">
                  {t('Live DB', 'مباشر')}
                </span>
              </span>
              <div className="flex items-baseline gap-2 mt-1">
                <span className="font-metric-display text-metric-display text-on-surface">
                  {pendingTotal} {pendingTotal === 1 ? 'Item' : 'Items'}
                </span>
              </div>
            </div>
            <div className="w-10 h-10 rounded-xl bg-error-container flex items-center justify-center text-on-error-container">
              <span className="material-symbols-outlined text-[22px]">pending_actions</span>
            </div>
          </div>
          <div className="mt-4 pt-3 flex items-center justify-between">
            <span className="px-2 py-0.5 rounded-full bg-error-container text-on-error-container font-label-sm text-[11px] font-semibold">
              {pendingTotal > 0 ? 'Action Needed' : 'All Clear'}
            </span>
            <span className="font-body-sm text-body-sm text-outline">
              {metrics.pendingSubmissions} Products • {metrics.pendingReports} Reports
            </span>
          </div>
        </div>
      </div>

      {/* Main Dual-Column Canvas Grid */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-space-lg items-start">
        {/* Primary Column (8 cols) */}
        <div className="xl:col-span-8 flex flex-col gap-space-lg">
          {/* Chart Card */}
          <div className="bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md relative overflow-hidden">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
              <div>
                <div className="flex items-center gap-2 flex-wrap">
                  <h2 className="font-title-md text-title-md text-on-surface">
                    Food Recognition &amp; Logging Activity
                  </h2>
                  <span className="px-2 py-0.5 bg-surface-container text-on-surface-variant rounded text-[11px] font-label-sm">
                    Dual Stream
                  </span>
                  <span className="px-2 py-0.5 bg-primary-fixed text-on-primary-fixed rounded text-[11px] font-label-sm">
                    {t('Live DB', 'مباشر')}
                  </span>
                </div>
                <p className="font-body-sm text-body-sm text-on-surface-variant mt-0.5">
                  Automated visual AI detections vs non-AI nutrition entries from Supabase ({range})
                </p>
              </div>
              <div className="flex items-center bg-surface-container-low p-1 rounded-xl">
                {(['7 Days', '30 Days', '90 Days', '12 Months'] as RangeKey[]).map((key) => (
                  <button
                    key={key}
                    type="button"
                    onClick={() => setRange(key)}
                    className={`px-3 py-1 font-label-sm text-label-sm rounded-lg transition-colors cursor-pointer ${
                      range === key
                        ? 'bg-surface-container-lowest text-primary font-semibold shadow-sm'
                        : 'text-on-surface-variant hover:text-on-surface'
                    }`}
                  >
                    {key}
                  </button>
                ))}
              </div>
            </div>

            {/* Metric Stream Legends */}
            <div className="flex flex-wrap items-center gap-space-lg py-2">
              <div className="flex items-center gap-space-xs">
                <span className="w-3 h-3 rounded-full bg-primary inline-block" />
                <div className="flex items-baseline gap-1.5">
                  <span className="font-label-md text-label-md text-on-surface">AI Vision Scans</span>
                  <span className="font-body-sm text-body-sm text-primary font-semibold">
                    {chart.aiRateLabel}
                  </span>
                  <span className="font-body-sm text-body-sm text-outline">{chart.aiPctLabel}</span>
                </div>
              </div>
              <div className="flex items-center gap-space-xs">
                <span className="w-3 h-3 rounded-full bg-tertiary-container inline-block" />
                <div className="flex items-baseline gap-1.5">
                  <span className="font-label-md text-label-md text-on-surface">
                    Manual / Other Entries
                  </span>
                  <span className="font-body-sm text-body-sm text-tertiary font-semibold">
                    {chart.manualRateLabel}
                  </span>
                  <span className="font-body-sm text-body-sm text-outline">{chart.manualPctLabel}</span>
                </div>
              </div>
            </div>

            {/* SVG Visualizer Area Chart */}
            <div className="w-full h-72 relative flex flex-col">
              <svg
                className="w-full flex-1 overflow-visible"
                preserveAspectRatio="none"
                viewBox="0 0 800 260"
              >
                <defs>
                  <linearGradient id="primaryAreaGrad" x1="0" x2="0" y1="0" y2="1">
                    <stop offset="0%" stopColor="#006948" stopOpacity="0.28" />
                    <stop offset="100%" stopColor="#006948" stopOpacity="0.00" />
                  </linearGradient>
                  <linearGradient id="tertiaryAreaGrad" x1="0" x2="0" y1="0" y2="1">
                    <stop offset="0%" stopColor="#6063ee" stopOpacity="0.20" />
                    <stop offset="100%" stopColor="#6063ee" stopOpacity="0.00" />
                  </linearGradient>
                </defs>
                <line stroke="#eaedff" strokeDasharray="4 4" strokeWidth="1" x1="0" x2="800" y1="20" y2="20" />
                <line stroke="#eaedff" strokeDasharray="4 4" strokeWidth="1" x1="0" x2="800" y1="80" y2="80" />
                <line stroke="#eaedff" strokeDasharray="4 4" strokeWidth="1" x1="0" x2="800" y1="140" y2="140" />
                <line stroke="#eaedff" strokeDasharray="4 4" strokeWidth="1" x1="0" x2="800" y1="200" y2="200" />
                <line stroke="#bccac0" strokeWidth="1" x1="0" x2="800" y1="240" y2="240" />

                <path
                  d={`${chart.secondaryPath} L800,240 L0,240 Z`}
                  fill="url(#tertiaryAreaGrad)"
                />
                <path
                  d={chart.secondaryPath}
                  fill="none"
                  stroke="#6063ee"
                  strokeLinecap="round"
                  strokeWidth="3"
                />
                <path
                  d={`${chart.primaryPath} L800,240 L0,240 Z`}
                  fill="url(#primaryAreaGrad)"
                />
                <path
                  d={chart.primaryPath}
                  fill="none"
                  stroke="#006948"
                  strokeLinecap="round"
                  strokeWidth="3.5"
                />
                <circle
                  cx={chart.lastPointPrimary.x}
                  cy={chart.lastPointPrimary.y}
                  fill="#006948"
                  r="5"
                  stroke="#ffffff"
                  strokeWidth="2"
                />
                <circle
                  cx={chart.lastPointSecondary.x}
                  cy={chart.lastPointSecondary.y}
                  fill="#6063ee"
                  r="5"
                  stroke="#ffffff"
                  strokeWidth="2"
                />
              </svg>
              <div className="flex justify-between text-outline font-label-sm text-[11px] pt-2 px-1">
                {chart.labels.map((lbl, idx) => (
                  <span key={`${lbl}-${idx}`}>{lbl}</span>
                ))}
              </div>
            </div>

            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 p-space-sm bg-surface-container-low rounded-xl">
              <div className="flex items-center gap-2 flex-wrap">
                <span className="material-symbols-outlined text-primary text-[20px]">insights</span>
                <span className="font-body-sm text-body-sm text-on-surface">
                  Recorded <strong>{chart.aiTotal}</strong> AI vision scans and{' '}
                  <strong>{chart.manualTotal}</strong> manual/barcode logs in the selected {range} window.
                </span>
              </div>
              <button
                type="button"
                onClick={() => navigate('/admin/ai-monitoring')}
                className="font-label-sm text-label-sm text-primary cursor-pointer hover:underline shrink-0"
              >
                Detailed Pipeline Analysis →
              </button>
            </div>
          </div>

          {/* Moderation & Triage Table */}
          <div className="bg-surface-container-lowest rounded-xl shadow-sm border border-[#E2E8F0]/80 overflow-hidden flex flex-col">
            <div className="p-space-lg pb-space-sm flex items-center justify-between">
              <div className="flex items-center gap-space-xs">
                <h2 className="font-title-md text-title-md text-on-surface">
                  Recent Items Requiring Admin Review
                </h2>
                <span className="px-2 py-0.5 rounded-full bg-error-container text-on-error-container font-label-sm text-[11px] font-semibold">
                  {pendingTotal} pending
                </span>
              </div>
              <div className="flex items-center gap-space-xs">
                <span className="font-body-sm text-body-sm text-outline">Live Supabase Queue</span>
                <span className="w-2 h-2 rounded-full bg-primary-fixed-dim animate-ping" />
              </div>
            </div>

            <div className="overflow-x-auto w-full">
              <table className="w-full text-left border-collapse">
                <thead>
                  <tr className="bg-surface-container-low text-on-surface-variant font-label-sm text-label-sm uppercase tracking-wider">
                    <th className="py-3 px-space-lg">Type</th>
                    <th className="py-3 px-space-md">Item Subject</th>
                    <th className="py-3 px-space-md">Submitted / Reported By</th>
                    <th className="py-3 px-space-md">Status</th>
                    <th className="py-3 px-space-md">Received</th>
                    <th className="py-3 px-space-lg text-right">Action</th>
                  </tr>
                </thead>
                <tbody className="text-on-surface font-body-md text-body-md">
                  {recentSubmissions.slice(0, 3).map((sub) => (
                    <tr
                      key={sub.id}
                      onClick={() => navigate('/admin/product-submissions')}
                      className="hover:bg-surface-container-low/60 transition-colors cursor-pointer"
                    >
                      <td className="py-3.5 px-space-lg whitespace-nowrap">
                        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/50 text-on-secondary-container font-label-sm text-[11px]">
                          <span className="material-symbols-outlined text-[14px]">barcode_scanner</span>
                          Product
                        </span>
                      </td>
                      <td className="py-3.5 px-space-md">
                        <div className="flex flex-col">
                          <span className="font-body-md-medium text-body-md-medium text-on-surface">
                            {sub.productName}
                          </span>
                          <span className="font-body-sm text-body-sm text-outline">
                            Barcode: {sub.barcode || 'N/A'} • {sub.calories} kcal
                          </span>
                        </div>
                      </td>
                      <td className="py-3.5 px-space-md whitespace-nowrap">
                        <span className="font-body-sm text-body-sm text-on-surface">
                          User {sub.submittedBy.slice(0, 8)}
                        </span>
                      </td>
                      <td className="py-3.5 px-space-md whitespace-nowrap">
                        <span className="px-2.5 py-1 rounded-full bg-secondary-fixed text-on-secondary-fixed font-label-sm text-[11px] font-medium capitalize">
                          {sub.status}
                        </span>
                      </td>
                      <td className="py-3.5 px-space-md whitespace-nowrap font-body-sm text-body-sm text-outline">
                        {formatRelativeTime(sub.createdAt)}
                      </td>
                      <td className="py-3.5 px-space-lg text-right whitespace-nowrap">
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            navigate('/admin/product-submissions');
                          }}
                          className="px-3.5 py-1.5 rounded-lg bg-surface-container hover:bg-primary hover:text-on-primary text-on-surface font-label-sm text-label-sm transition-colors cursor-pointer"
                        >
                          Review
                        </button>
                      </td>
                    </tr>
                  ))}

                  {recentReports.slice(0, 2).map((rep) => (
                    <tr
                      key={rep.id}
                      onClick={() => navigate('/admin/reports-management')}
                      className="hover:bg-surface-container-low/60 transition-colors bg-error-container/10 cursor-pointer"
                    >
                      <td className="py-3.5 px-space-lg whitespace-nowrap">
                        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-error-container text-on-error-container font-label-sm text-[11px]">
                          <span className="material-symbols-outlined text-[14px]">flag</span>
                          User Report
                        </span>
                      </td>
                      <td className="py-3.5 px-space-md">
                        <div className="flex flex-col">
                          <span className="font-body-md-medium text-body-md-medium text-on-surface">
                            {rep.targetEntity} ({rep.reportType})
                          </span>
                          <span className="font-body-sm text-body-sm text-error line-clamp-1">
                            {rep.description}
                          </span>
                        </div>
                      </td>
                      <td className="py-3.5 px-space-md whitespace-nowrap">
                        <span className="font-body-sm text-body-sm text-on-surface">
                          {rep.reporterName}
                        </span>
                      </td>
                      <td className="py-3.5 px-space-md whitespace-nowrap">
                        <span className="px-2.5 py-1 rounded-full bg-error text-on-error font-label-sm text-[11px] font-medium capitalize">
                          {rep.severity}
                        </span>
                      </td>
                      <td className="py-3.5 px-space-md whitespace-nowrap font-body-sm text-body-sm text-outline">
                        {formatRelativeTime(rep.createdAt)}
                      </td>
                      <td className="py-3.5 px-space-lg text-right whitespace-nowrap">
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            navigate('/admin/reports-management');
                          }}
                          className="px-3.5 py-1.5 rounded-lg bg-error hover:bg-on-error-container text-on-error font-label-sm text-label-sm transition-colors shadow-sm cursor-pointer"
                        >
                          Review
                        </button>
                      </td>
                    </tr>
                  ))}

                  {recentSubmissions.length === 0 && recentReports.length === 0 && (
                    <tr>
                      <td colSpan={6} className="py-8 text-center font-body-sm text-outline">
                        {loading
                          ? 'Loading live moderation queue...'
                          : 'Queue is clear — no product submissions or user reports yet.'}
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>

            <div className="p-space-md bg-surface-container-low/50 flex items-center justify-between">
              <span className="font-body-sm text-body-sm text-outline">
                Synced with Supabase moderation tables
              </span>
              <button
                type="button"
                onClick={() => navigate('/admin/product-submissions')}
                className="font-label-sm text-label-sm text-primary hover:text-primary-container flex items-center gap-1 font-semibold cursor-pointer"
              >
                Open submissions queue ({metrics.pendingSubmissions} pending)
                <span className="material-symbols-outlined text-[16px]">arrow_forward</span>
              </button>
            </div>
          </div>
        </div>

        {/* Secondary Column (4 cols) */}
        <div className="xl:col-span-4 flex flex-col gap-space-lg">
          {/* AI Pipeline Telemetry Card */}
          <div className="bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <span className="material-symbols-outlined text-tertiary text-[22px]">memory</span>
                <h3 className="font-title-sm text-title-sm text-on-surface">AI Recognition Engine</h3>
              </div>
              <span className="px-2.5 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-[11px]">
                Live Telemetry
              </span>
            </div>
            <div className="flex flex-col gap-space-sm pt-1">
              <div className="flex flex-col gap-1">
                <div className="flex items-center justify-between font-label-sm text-label-sm">
                  <span className="text-on-surface-variant">Mean Vision Confidence</span>
                  <span className="text-primary font-semibold">
                    {metrics.avgConfidencePct > 0 ? `${metrics.avgConfidencePct}%` : 'No scans yet'}
                  </span>
                </div>
                <div className="w-full h-2 rounded-full bg-surface-container overflow-hidden">
                  <div
                    className="h-full bg-primary rounded-full"
                    style={{ width: `${Math.min(100, metrics.avgConfidencePct || 15)}%` }}
                  />
                </div>
              </div>
              <div className="grid grid-cols-2 gap-space-sm pt-2">
                <div className="p-3 bg-surface-container-low rounded-xl flex flex-col">
                  <span className="font-label-sm text-label-sm text-outline">Total Scans</span>
                  <span className="font-title-sm text-title-sm text-on-surface mt-0.5">
                    {metrics.totalScans}
                  </span>
                  <span className="font-body-sm text-[11px] text-primary">Logged sessions</span>
                </div>
                <div className="p-3 bg-surface-container-low rounded-xl flex flex-col">
                  <span className="font-label-sm text-label-sm text-outline">Catalog Items</span>
                  <span className="font-title-sm text-title-sm text-on-surface mt-0.5">
                    {metrics.verifiedProducts}
                  </span>
                  <span className="font-body-sm text-[11px] text-primary">Verified foods</span>
                </div>
              </div>
            </div>
          </div>

          {/* Admin Activity Stream */}
          <div className="bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="flex items-center justify-between">
              <h3 className="font-title-sm text-title-sm text-on-surface">Admin Activity Stream</h3>
              <button
                type="button"
                onClick={() => navigate('/admin/activity-logs')}
                className="font-label-sm text-label-sm text-primary hover:underline cursor-pointer"
              >
                View all
              </button>
            </div>
            <div className="flex flex-col gap-space-md">
              {recentLogs.length === 0 ? (
                <p className="font-body-sm text-body-sm text-outline">
                  No administrative audit logs recorded yet.
                </p>
              ) : (
                recentLogs.map((log) => (
                  <div key={log.id} className="flex items-start gap-space-sm">
                    <div className="w-8 h-8 rounded-full bg-primary-fixed/50 flex items-center justify-center text-primary shrink-0 mt-0.5">
                      <span className="material-symbols-outlined text-[16px]">verified</span>
                    </div>
                    <div className="flex flex-col">
                      <p className="font-body-sm text-body-sm text-on-surface leading-tight">
                        <strong>{log.actorRole || 'Admin'}</strong>: {log.actionType.replace(/_/g, ' ')} on{' '}
                        <strong>{log.targetEntity}</strong>
                      </p>
                      <span className="font-body-sm text-[11px] text-outline mt-1">
                        {formatRelativeTime(log.createdAt)}
                      </span>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>

          {/* Quick Platform Shortcuts */}
          <div className="bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-sm">
            <h3 className="font-title-sm text-title-sm text-on-surface mb-1">Platform Operations</h3>
            <button
              type="button"
              onClick={() => navigate('/admin/product-submissions')}
              className="w-full flex items-center justify-between p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-colors text-left cursor-pointer"
            >
              <div className="flex items-center gap-space-sm">
                <span className="material-symbols-outlined text-primary text-[20px]">
                  barcode_scanner
                </span>
                <span className="font-label-md text-label-md text-on-surface">
                  Review Product Submissions
                </span>
              </div>
              <span className="px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-[11px]">
                {metrics.pendingSubmissions}
              </span>
            </button>
            <button
              type="button"
              onClick={() => navigate('/admin/reports-management')}
              className="w-full flex items-center justify-between p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-colors text-left cursor-pointer"
            >
              <div className="flex items-center gap-space-sm">
                <span className="material-symbols-outlined text-tertiary text-[20px]">flag</span>
                <span className="font-label-md text-label-md text-on-surface">
                  Manage User Reports
                </span>
              </div>
              <span className="px-2 py-0.5 rounded-full bg-error-container text-on-error-container font-label-sm text-[11px]">
                {metrics.pendingReports}
              </span>
            </button>
            <button
              type="button"
              onClick={() => navigate('/admin/users')}
              className="w-full flex items-center justify-between p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-colors text-left cursor-pointer"
            >
              <div className="flex items-center gap-space-sm">
                <span className="material-symbols-outlined text-secondary text-[20px]">group</span>
                <span className="font-label-md text-label-md text-on-surface">
                  Manage Users &amp; Roles
                </span>
              </div>
              <span className="material-symbols-outlined text-outline text-[18px]">
                chevron_right
              </span>
            </button>
          </div>
        </div>
      </div>

      {/* Audit Footer */}
      <div className="flex flex-col sm:flex-row items-center justify-between py-space-sm px-space-md bg-surface-container-low rounded-xl text-on-surface-variant font-body-sm text-body-sm gap-2">
        <div className="flex items-center gap-2">
          <span className="material-symbols-outlined text-[18px] text-outline">info</span>
          <span>All administrative operations are stored in the Activity Logs.</span>
        </div>
        <span className="text-outline text-[11px]">SEHATI Web Admin • Connected to Supabase</span>
      </div>

      {/* Quick Action Modal */}
      {quickActionOpen && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex items-center justify-center p-4"
          onClick={() => setQuickActionOpen(false)}
        >
          <div
            className="bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] w-full max-w-md p-space-lg flex flex-col gap-space-md"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center justify-between">
              <h3 className="font-headline-sm text-headline-sm text-on-surface">
                Quick Admin Action
              </h3>
              <button
                type="button"
                onClick={() => setQuickActionOpen(false)}
                className="p-1.5 rounded-lg text-outline hover:bg-surface-container cursor-pointer"
              >
                <span className="material-symbols-outlined text-[20px]">close</span>
              </button>
            </div>
            <div className="grid grid-cols-1 gap-2.5">
              {[
                { label: 'Add Verified Food Item', sub: 'Open Food & Products catalog', icon: 'restaurant', to: '/admin/food-products' },
                { label: 'Publish Nutrition Article', sub: 'Open Nutrition Content CMS', icon: 'article', to: '/admin/nutrition-content' },
                { label: 'Create Meal Plan Template', sub: 'Open Meal Plans builder', icon: 'calendar_month', to: '/admin/meal-plans' },
                { label: 'Inspect AI Error Stream', sub: 'Open AI Monitoring telemetry', icon: 'memory', to: '/admin/ai-monitoring' },
              ].map((a) => (
                <button
                  key={a.label}
                  type="button"
                  onClick={() => {
                    setQuickActionOpen(false);
                    navigate(a.to);
                  }}
                  className="p-3 rounded-xl bg-surface-container-low hover:bg-surface-container flex items-center justify-between text-left transition-colors cursor-pointer"
                >
                  <div className="flex items-center gap-3">
                    <div className="w-9 h-9 rounded-lg bg-primary/10 text-primary flex items-center justify-center">
                      <span className="material-symbols-outlined text-[20px]">{a.icon}</span>
                    </div>
                    <div>
                      <p className="font-label-md text-on-surface">{a.label}</p>
                      <p className="font-body-sm text-outline">{a.sub}</p>
                    </div>
                  </div>
                  <span className="material-symbols-outlined text-outline text-[18px]">
                    arrow_forward
                  </span>
                </button>
              ))}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
