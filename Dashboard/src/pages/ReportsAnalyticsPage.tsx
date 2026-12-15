import React, { useEffect, useState } from 'react';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import { fetchOverviewDashboardData } from '../services/adminApi';

const POPULAR_MEALS = [
  {
    rank: 1,
    name: 'Mediterranean Salmon Quinoa Bowl',
    tags: 'Pescatarian • High Protein',
    kcal: '540 kcal',
    macros: '42P / 38C / 18F',
    logs: '14,290',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuA65ov1woQONFVaqSFKM1oG4VRkYKbbGeMgn3-NaUNBPBUytPA3CXNra-vI_pQ39sIuzr3JLrrJAazWs12VzXIqHFjV-lNjvV0vEAyUWvPKYB8ZRB_ODP_vQ3W-YRvyFPWmlp58dB0WCkGsM5sCQzlLtOy9hn4gtQLHEmMri2l1t6hVKGd8gIjwgRhyo5EYpo5kEqRr0JDsUhUOMAIB6YxrY7gBY6FkLEbry3WFdZD2',
  },
  {
    rank: 2,
    name: 'Avocado Poached Egg Toast',
    tags: 'Vegetarian • Healthy Fats',
    kcal: '420 kcal',
    macros: '18P / 34C / 24F',
    logs: '11,840',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCy0GiEPrtP7CwEHWVRbSJjzb4pyb6bier_-Q-1IwKY40XW973K_hEnOBfERN4QZOk1kWkSG4N8-CSXCTf8IBsMwEPFfqgXwUrSjTdtmSZhXkLnSiOD1ZTt-VG4HFQrpjjMSOA0iwpfoCyRaoJ9HK5fURx2YYC3P8850B9NA2FZcUPCDVL4lBXMAu3wMj3oIroxZFrHYeNn7FA4mLhHhpjF8zQYVkqTGi5_KAicbCKU',
  },
  {
    rank: 3,
    name: 'Greek Grilled Chicken Salad',
    tags: 'Low Carb • Keto Friendly',
    kcal: '380 kcal',
    macros: '46P / 12C / 14F',
    logs: '9,750',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDsN8pXqHT4kutVNq6SzJnm4U8y2RxYRXisMYmbe22-vtHzopmYmrPlHSDymnXz4KOmKbJJhSnLZgKulYHLJQt7cwt4LpWvEuDNW8Q9cT7q_TRPgJqSyKyEHdjFp6ZouF4jQIMe0goaKrSucAzUNFM2V64hn38Vd5loonbNVtVPXd5tqgSQ_Jz6XBal0wk9CeQ_roAnjR4k_aTmPZCW8ktkTiooNKYi5EyoUjlN1a4G',
  },
  {
    rank: 4,
    name: 'Overnight Oats with Berries & Chia',
    tags: 'High Fiber • Pre-workout',
    kcal: '350 kcal',
    macros: '14P / 58C / 8F',
    logs: '8,610',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDPm0EyfIBX9a8BL9hbaIxeyFX_2hSC0CRNy2FHkF418xDfxKgkf9V8UOIQdWSGt0KvSUl_gHSHNMyGFxuzoaOBN01cWgCLRUM74l06tlYwQ4qdL3eeyLgHUR7qi0e-7ZfHTVLHyMa1OJYKd1U1Z5LSD2Gn_E9yOPfRzmh3JpX3CbGFqg4ysCOC9bqW8yjrUoly0hG-ch3cmL7hNgSvb6gN7ZoQwuo3RT6CwAtuDzq7',
  },
  {
    rank: 5,
    name: 'Lean Beef Stir-Fry with Broccoli',
    tags: 'Iron Rich • Recovery',
    kcal: '510 kcal',
    macros: '48P / 44C / 12F',
    logs: '6,420',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCm82_1X7s0Z-vAxEIRajkLCFv87uoDKvTyFOzSpNVYTda1jupwI2O5mdkyo-VUXcjYmN-jV8DcpYNjxW8yyUstQh0RrK9WorDUdt2JLgPR0QoV5eaNNWYKq3jpl7a35uGJHTrxJYx0svPBIw2lR7VelaF01_xdZNkY4-62i7cuRm9BLv4ymcoMUR6EOPZcDlGL96MV6tmYEZOKz2pmqxfFyWQrtjDmGOtpdFdt7hx-',
  },
];

export function ReportsAnalyticsPage() {
  const { showToast } = useToast();
  const [dateRange, setDateRange] = useState('Last 30 Days');
  const [cohort, setCohort] = useState('Cohort: All Users (Global)');
  const [liveTotals, setLiveTotals] = useState<{ activeUsers: number; totalFoodLogs: number } | null>(null);

  useEffect(() => {
    let active = true;
    fetchOverviewDashboardData()
      .then((res) => {
        if (active) {
          setLiveTotals({
            activeUsers: res.metrics.activeUsers,
            totalFoodLogs: res.metrics.totalFoodLogs,
          });
        }
      })
      .catch(() => {});
    return () => {
      active = false;
    };
  }, []);
  const [modalOpen, setModalOpen] = useState(false);
  const [reportTitle, setReportTitle] = useState('Q4 Metabolic Cohort Adherence Deep Dive');
  const [reportFormat, setReportFormat] = useState('Executive PDF (Illustrated)');
  const [scheduledReports, setScheduledReports] = useState([
    {
      name: 'Weekly Executive Nutritional Summary',
      desc: 'Includes cohort adherence, macro shifts, intake velocity',
      cadence: 'Mondays @ 08:00 UTC',
      audience: 'Leadership & Medical Board (8)',
      status: 'Scheduled',
      icon: 'summarize',
      iconBg: 'bg-primary-fixed text-on-primary-fixed',
    },
    {
      name: 'Monthly Platform Growth & Retention Cohort Report',
      desc: 'Retention curves, scanner usage depth, churn prediction',
      cadence: 'Monthly on 1st @ 00:00 UTC',
      audience: 'Product & Growth Guild (14)',
      status: 'Ready (Nov 1 Run)',
      icon: 'analytics',
      iconBg: 'bg-secondary-fixed text-on-secondary-fixed',
    },
    {
      name: 'Clinical Compliance & Guideline Adherence Audit',
      desc: 'FDA/Health Authority protocol verification data dump',
      cadence: 'Bi-Weekly Thursdays',
      audience: 'Quality Assurance & Legal (5)',
      status: 'Active',
      icon: 'verified_user',
      iconBg: 'bg-tertiary-fixed text-on-tertiary-fixed',
    },
  ]);

  const handleCompileExport = () => {
    setScheduledReports((prev) => [
      {
        name: reportTitle || 'Custom Analytics Digest',
        desc: `Compiled in ${reportFormat}`,
        cadence: 'On-Demand Run',
        audience: 'System Admin (1)',
        status: 'Ready (Just Now)',
        icon: 'summarize',
        iconBg: 'bg-primary-fixed text-on-primary-fixed',
      },
      ...prev,
    ]);
    setModalOpen(false);
    showToast(`Compiled "${reportTitle}" (${reportFormat}).`);
  };

  return (
    <div className="flex flex-col w-full p-4 lg:p-space-lg gap-space-xl max-w-[1600px] mx-auto">
      {/* Header */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-space-md">
        <div className="flex flex-col gap-space-xs max-w-2xl">
          <div className="flex items-center gap-2">
            <span className="px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-label-sm uppercase tracking-wider">
              Live Platform Telemetry
            </span>
            <span className="w-1.5 h-1.5 rounded-full bg-outline-variant" />
            <span className="font-body-sm text-body-sm text-outline">Refreshed 4 mins ago</span>
          </div>
          <h1 className="font-display-lg text-display-lg text-on-surface tracking-tight">
            System Reports &amp; Usage Analytics
          </h1>
          <p className="font-body-md text-body-md text-on-surface-variant">
            Macro-level platform metrics, active meal logging frequency, feature adoption rates, and
            aggregate nutritional trends across the SEHATI user ecosystem.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-space-sm">
          <div className="relative">
            <select
              value={dateRange}
              onChange={(e) => {
                setDateRange(e.target.value);
                showToast(`Analytics window updated to ${e.target.value}`, 'info');
              }}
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
              value={cohort}
              onChange={(e) => setCohort(e.target.value)}
              className="h-11 pl-4 pr-10 rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0] text-on-surface font-label-md text-label-md appearance-none cursor-pointer hover:bg-surface-container-low transition-colors outline-none focus:ring-1 focus:ring-primary"
            >
              <option>Cohort: All Users (Global)</option>
              <option>Cohort: Active Weight Loss</option>
              <option>Cohort: Muscle Gain / Hypertrophy</option>
              <option>Cohort: Clinical Nutrition Trials</option>
            </select>
            <span className="material-symbols-outlined absolute right-3 top-3 pointer-events-none text-outline text-[18px]">
              tune
            </span>
          </div>

          <button
            type="button"
            onClick={() => showToast(`Exported ${cohort} report (${dateRange}).`)}
            className="h-11 px-space-md rounded-xl bg-primary text-on-primary font-label-md text-label-md flex items-center gap-space-xs hover:bg-primary-container shadow-md transition-all active:scale-95 cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">download</span>
            <span>Export Report</span>
          </button>
        </div>
      </div>

      {/* 4 KPI Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-space-md">
        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow">
          <div className="flex items-center justify-between">
            <span className="font-label-sm text-label-sm text-outline uppercase tracking-wider">
              Monthly Active Users
            </span>
            <div className="w-8 h-8 rounded-lg bg-surface-container-high flex items-center justify-center text-primary">
              <span className="material-symbols-outlined text-[20px]">group</span>
            </div>
          </div>
          <div className="my-space-md">
            <div className="font-metric-display text-metric-display text-on-surface font-bold tracking-tight">
              {liveTotals ? liveTotals.activeUsers.toLocaleString() : '—'}
            </div>
            <div className="flex items-center gap-2 mt-1">
              <span className="inline-flex items-center text-primary font-label-sm text-label-sm font-semibold">
                <span className="material-symbols-outlined text-[16px]">arrow_upward</span>14.8%
              </span>
              <span className="font-body-sm text-body-sm text-outline">vs prior 30 days</span>
            </div>
          </div>
          <div className="pt-space-sm bg-surface-container-low px-3 py-2 rounded-lg flex items-center justify-between">
            <span className="font-body-sm text-body-sm text-on-surface-variant">
              DAU/MAU Stickiness
            </span>
            <span className="font-label-sm text-label-sm text-primary font-bold">62.4%</span>
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow">
          <div className="flex items-center justify-between">
            <span className="font-label-sm text-label-sm text-outline uppercase tracking-wider">
              Logged Meals Month
            </span>
            <div className="w-8 h-8 rounded-lg bg-secondary-container/40 flex items-center justify-center text-secondary">
              <span className="material-symbols-outlined text-[20px]">restaurant</span>
            </div>
          </div>
          <div className="my-space-md">
            <div className="font-metric-display text-metric-display text-on-surface font-bold tracking-tight">
              {liveTotals ? liveTotals.totalFoodLogs.toLocaleString() : '—'}
            </div>
            <div className="flex items-center gap-2 mt-1">
              <span className="inline-flex items-center text-primary font-label-sm text-label-sm font-semibold">
                <span className="material-symbols-outlined text-[16px]">arrow_upward</span>18.2%
              </span>
              <span className="font-body-sm text-body-sm text-outline">velocity expansion</span>
            </div>
          </div>
          <div className="pt-space-sm bg-surface-container-low px-3 py-2 rounded-lg flex items-center justify-between">
            <span className="font-body-sm text-body-sm text-on-surface-variant">Daily Cadence</span>
            <span className="font-label-sm text-label-sm text-secondary font-bold">
              3.2 meals/user
            </span>
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow">
          <div className="flex items-center justify-between">
            <span className="font-label-sm text-label-sm text-outline uppercase tracking-wider">
              Feature Adoption
            </span>
            <div className="w-8 h-8 rounded-lg bg-tertiary-fixed flex items-center justify-center text-tertiary">
              <span className="material-symbols-outlined text-[20px]">bolt</span>
            </div>
          </div>
          <div className="my-space-md">
            <div className="font-metric-display text-metric-display text-on-surface font-bold tracking-tight">
              84.2%
            </div>
            <div className="flex items-center gap-2 mt-1">
              <span className="font-body-sm text-body-sm text-outline">
                Food Scanner Vision engine
              </span>
            </div>
          </div>
          <div className="space-y-1.5 pt-space-xs">
            <div className="flex items-center justify-between font-body-sm text-body-sm">
              <span className="text-on-surface-variant">AI Coach: 71.5%</span>
              <span className="text-on-surface-variant">Planner: 58.0%</span>
            </div>
            <div className="w-full bg-surface-container h-1.5 rounded-full overflow-hidden flex">
              <div className="bg-tertiary h-full rounded-full" style={{ width: '84%' }} />
              <div className="bg-tertiary-container h-full rounded-full -ml-1 opacity-70" style={{ width: '14%' }} />
            </div>
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow">
          <div className="flex items-center justify-between">
            <span className="font-label-sm text-label-sm text-outline uppercase tracking-wider">
              Avg Target Adherence
            </span>
            <div className="w-8 h-8 rounded-lg bg-primary-fixed flex items-center justify-center text-on-primary-fixed">
              <span className="material-symbols-outlined text-[20px]">verified</span>
            </div>
          </div>
          <div className="my-space-md">
            <div className="font-metric-display text-metric-display text-on-surface font-bold tracking-tight">
              78.6%
            </div>
            <div className="flex items-center gap-2 mt-1">
              <span className="inline-flex items-center text-primary font-label-sm text-label-sm font-semibold">
                <span className="material-symbols-outlined text-[16px]">check_circle</span>Clinical
                Peak
              </span>
              <span className="font-body-sm text-body-sm text-outline">±10% Target Window</span>
            </div>
          </div>
          <div className="pt-space-sm bg-surface-container-low px-3 py-2 rounded-lg flex items-center justify-between">
            <span className="font-body-sm text-body-sm text-on-surface-variant">
              Deviations Under Target
            </span>
            <span className="font-label-sm text-label-sm text-outline font-bold">12.1%</span>
          </div>
        </div>
      </div>

      {/* Charts + Cohort Adherence */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-space-lg">
        <div className="lg:col-span-8 p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
            <div>
              <h2 className="font-title-md text-title-md text-on-surface font-bold">
                Daily Active Loggers vs Food Scan Volume
              </h2>
              <p className="font-body-sm text-body-sm text-outline">
                30-day cyclic volume correlation showing weekend logging shifts and camera scans
              </p>
            </div>
            <div className="flex items-center gap-space-md">
              <div className="flex items-center gap-2">
                <span className="w-3 h-3 rounded-full bg-primary" />
                <span className="font-body-sm text-body-sm text-on-surface-variant">
                  Active Loggers
                </span>
              </div>
              <div className="flex items-center gap-2">
                <span className="w-3 h-3 rounded-full bg-tertiary" />
                <span className="font-body-sm text-body-sm text-on-surface-variant">AI Scans</span>
              </div>
            </div>
          </div>

          <div className="w-full h-72 pt-space-md relative flex flex-col justify-end">
            <svg className="w-full h-56 overflow-visible" preserveAspectRatio="none" viewBox="0 0 600 200">
              <defs>
                <linearGradient id="raPrimaryGrad" x1="0" x2="0" y1="0" y2="1">
                  <stop offset="0%" stopColor="#006948" stopOpacity="0.25" />
                  <stop offset="100%" stopColor="#006948" stopOpacity="0.0" />
                </linearGradient>
                <linearGradient id="raTertiaryGrad" x1="0" x2="0" y1="0" y2="1">
                  <stop offset="0%" stopColor="#4648d4" stopOpacity="0.25" />
                  <stop offset="100%" stopColor="#4648d4" stopOpacity="0.0" />
                </linearGradient>
              </defs>
              <line stroke="#eaedff" strokeDasharray="4" strokeWidth="1" x1="0" x2="600" y1="40" y2="40" />
              <line stroke="#eaedff" strokeDasharray="4" strokeWidth="1" x1="0" x2="600" y1="90" y2="90" />
              <line stroke="#eaedff" strokeDasharray="4" strokeWidth="1" x1="0" x2="600" y1="140" y2="140" />
              <line stroke="#bccac0" strokeWidth="1" x1="0" x2="600" y1="190" y2="190" />
              <path
                d="M 0,160 Q 40,150 75,130 T 150,110 T 225,140 T 300,90 T 375,115 T 450,70 T 525,85 T 600,40 L 600,200 L 0,200 Z"
                fill="url(#raPrimaryGrad)"
              />
              <path
                d="M 0,160 Q 40,150 75,130 T 150,110 T 225,140 T 300,90 T 375,115 T 450,70 T 525,85 T 600,40"
                fill="none"
                stroke="#006948"
                strokeLinecap="round"
                strokeWidth="3"
              />
              <path
                d="M 0,180 Q 45,175 80,160 T 160,140 T 230,170 T 310,120 T 380,145 T 460,95 T 530,110 T 600,60 L 600,200 L 0,200 Z"
                fill="url(#raTertiaryGrad)"
              />
              <path
                d="M 0,180 Q 45,175 80,160 T 160,140 T 230,170 T 310,120 T 380,145 T 460,95 T 530,110 T 600,60"
                fill="none"
                stroke="#4648d4"
                strokeDasharray="4 2"
                strokeLinecap="round"
                strokeWidth="2.5"
              />
              <circle className="animate-pulse" cx="450" cy="70" fill="#006948" r="5" />
              <circle cx="600" cy="40" fill="#006948" r="6" />
              <circle cx="600" cy="60" fill="#4648d4" r="5" />
            </svg>
            <div className="flex justify-between items-center pt-2 text-outline font-body-sm text-body-sm">
              <span>Day 1</span>
              <span>Day 7</span>
              <span>Day 14</span>
              <span>Day 21</span>
              <span>Day 28</span>
              <span className="font-bold text-on-surface">Today (Peak)</span>
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-space-sm pt-space-xs">
            <div className="p-3 rounded-lg bg-surface-container-low flex flex-col">
              <span className="font-body-sm text-body-sm text-outline">Weekend Spike Avg</span>
              <span className="font-title-sm text-title-sm text-on-surface font-semibold">
                +22.4% vs Weekdays
              </span>
            </div>
            <div className="p-3 rounded-lg bg-surface-container-low flex flex-col">
              <span className="font-body-sm text-body-sm text-outline">
                Vision Classifier Latency
              </span>
              <span className="font-title-sm text-title-sm text-tertiary font-semibold">184 ms</span>
            </div>
            <div className="p-3 rounded-lg bg-surface-container-low flex flex-col">
              <span className="font-body-sm text-body-sm text-outline">Auto-Classify Success</span>
              <span className="font-title-sm text-title-sm text-primary font-semibold">
                96.8% Accuracy
              </span>
            </div>
          </div>
        </div>

        {/* Macronutrient Adherence */}
        <div className="lg:col-span-4 p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-md">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="font-title-md text-title-md text-on-surface font-bold">
                Macronutrient Adherence
              </h2>
              <p className="font-body-sm text-body-sm text-outline">
                Target vs Actual across active cohorts
              </p>
            </div>
            <span className="material-symbols-outlined text-outline">pie_chart</span>
          </div>

          <div className="space-y-space-md">
            {[
              { name: 'Weight Loss Cohort', pct: 92, target: '1,650 kcal', actual: '1,620 kcal', bar: 'bg-primary', pill: 'bg-primary-fixed text-on-primary-fixed' },
              { name: 'Muscle Gain Cohort', pct: 88, target: '2,800 kcal', actual: '2,690 kcal', bar: 'bg-secondary', pill: 'bg-secondary-fixed text-on-secondary-fixed' },
              { name: 'Balanced Health Cohort', pct: 95, target: '2,100 kcal', actual: '2,140 kcal', bar: 'bg-primary-container', pill: 'bg-primary-fixed text-on-primary-fixed' },
            ].map((c) => (
              <div key={c.name} className="p-3 rounded-xl bg-surface-container-low flex flex-col gap-2">
                <div className="flex items-center justify-between">
                  <span className="font-label-md text-label-md text-on-surface">{c.name}</span>
                  <span className={`px-2 py-0.5 rounded-full font-label-sm text-label-sm font-bold ${c.pill}`}>
                    {c.pct}% Match
                  </span>
                </div>
                <div className="flex items-baseline justify-between font-body-sm text-body-sm">
                  <span className="text-outline">
                    Target: <strong className="text-on-surface">{c.target}</strong>
                  </span>
                  <span className="text-outline">
                    Actual: <strong className="text-primary">{c.actual}</strong>
                  </span>
                </div>
                <div className="w-full bg-surface-container h-2 rounded-full overflow-hidden">
                  <div className={`${c.bar} h-full rounded-full`} style={{ width: `${c.pct}%` }} />
                </div>
              </div>
            ))}
          </div>

          <div className="p-3 rounded-xl bg-surface-container-high/60 flex items-center gap-space-sm">
            <span className="material-symbols-outlined text-primary text-[20px]">insights</span>
            <span className="font-body-sm text-body-sm text-on-surface-variant">
              Macro drift is lowest among user groups paired with automated reminders.
            </span>
          </div>
        </div>
      </div>

      {/* Food Categories + Popular Logged Meals */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-space-lg">
        <div className="lg:col-span-5 p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-md">
          <div>
            <div className="flex items-center justify-between">
              <h2 className="font-title-md text-title-md text-on-surface font-bold">
                Food Categories &amp; Health Trends
              </h2>
              <span className="material-symbols-outlined text-outline">eco</span>
            </div>
            <p className="font-body-sm text-body-sm text-outline mt-1">
              Ecosystem intake categorized by clinical nutritional utility
            </p>
          </div>
          <div className="space-y-4">
            {[
              { label: 'Lean Poultry & Seafood', pct: 28, color: 'bg-primary' },
              { label: 'Fresh Produce & Greens', pct: 24, color: 'bg-secondary' },
              { label: 'Complex Whole Grains', pct: 19, color: 'bg-tertiary' },
              { label: 'Healthy Fats & Nuts', pct: 14, color: 'bg-secondary-fixed-dim' },
              { label: 'High-Sugar & Processed', pct: 15, color: 'bg-error', note: '(-4.2% MoM)' },
            ].map((cat) => (
              <div key={cat.label}>
                <div className="flex justify-between items-center mb-1">
                  <span className="font-body-md text-body-md text-on-surface font-medium flex items-center gap-1.5">
                    <span className={`w-2.5 h-2.5 rounded-full ${cat.color}`} />
                    {cat.label}
                  </span>
                  <div className="flex items-center gap-1.5">
                    <span className={`font-label-sm text-label-sm font-bold ${cat.note ? 'text-error' : 'text-on-surface'}`}>
                      {cat.pct}%
                    </span>
                    {cat.note && (
                      <span className="text-primary font-body-sm text-body-sm">{cat.note}</span>
                    )}
                  </div>
                </div>
                <div className="w-full bg-surface-container-high h-2.5 rounded-full overflow-hidden">
                  <div className={`${cat.color} h-full rounded-full`} style={{ width: `${cat.pct}%` }} />
                </div>
              </div>
            ))}
          </div>
          <div className="p-3 rounded-xl bg-surface-container-low flex items-center justify-between">
            <div className="flex items-center gap-2">
              <span className="material-symbols-outlined text-primary text-[20px]">trending_down</span>
              <span className="font-body-sm text-body-sm text-on-surface">
                Ultra-processed foods down 4.2%
              </span>
            </div>
            <span className="px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-label-sm">
              Favorable Shift
            </span>
          </div>
        </div>

        {/* Popular Logged Meals */}
        <div className="lg:col-span-7 p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-md">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="font-title-md text-title-md text-on-surface font-bold">
                Most Popular Logged Meals
              </h2>
              <p className="font-body-sm text-body-sm text-outline">
                Top community nutrition dishes ranked by real-time tracking frequency
              </p>
            </div>
            <span className="material-symbols-outlined text-outline">star</span>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left">
              <thead>
                <tr className="bg-surface-container-low text-outline font-label-sm text-label-sm uppercase tracking-wider">
                  <th className="py-2.5 px-3 rounded-l-lg">Rank &amp; Dish</th>
                  <th className="py-2.5 px-3">Est. Calories</th>
                  <th className="py-2.5 px-3">Macro Distribution</th>
                  <th className="py-2.5 px-3 text-right rounded-r-lg">Total Logs</th>
                </tr>
              </thead>
              <tbody>
                {POPULAR_MEALS.map((meal) => (
                  <tr
                    key={meal.rank}
                    className="hover:bg-surface-container-low/70 transition-colors"
                  >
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
                        <SmartImage
                          src={meal.img}
                          alt={meal.name}
                          className="w-10 h-10 rounded-lg object-cover shrink-0"
                        />
                        <div className="flex flex-col">
                          <span className="font-label-md text-label-md text-on-surface">
                            {meal.name}
                          </span>
                          <span className="font-body-sm text-body-sm text-outline">{meal.tags}</span>
                        </div>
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
                        {meal.logs}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* Scheduled Reports */}
      <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
          <div className="flex flex-col gap-1">
            <div className="flex items-center gap-2">
              <span className="material-symbols-outlined text-primary text-[22px]">schedule_send</span>
              <h2 className="font-title-md text-title-md text-on-surface font-bold">
                Automated Scheduled Reports &amp; Clinical Digests
              </h2>
            </div>
            <p className="font-body-sm text-body-sm text-outline">
              Configure and oversee recurring platform telemetry packages dispatched to medical
              directors and executive stakeholders.
            </p>
          </div>
          <button
            type="button"
            onClick={() => setModalOpen(true)}
            className="h-10 px-space-md rounded-xl bg-surface-container-high text-on-surface font-label-md text-label-md flex items-center gap-2 hover:bg-primary hover:text-on-primary transition-all cursor-pointer shrink-0"
          >
            <span className="material-symbols-outlined text-[18px]">add_circle</span>
            <span>Create Custom Report</span>
          </button>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left">
            <thead>
              <tr className="bg-surface-container-low text-outline font-label-sm text-label-sm uppercase tracking-wider">
                <th className="py-3 px-4 rounded-l-lg">Report Configuration Name</th>
                <th className="py-3 px-4">Cadence &amp; Schedule</th>
                <th className="py-3 px-4">Target Audience / Recipients</th>
                <th className="py-3 px-4">Current Status</th>
                <th className="py-3 px-4 text-right rounded-r-lg">Actions</th>
              </tr>
            </thead>
            <tbody>
              {scheduledReports.map((rep) => (
                <tr
                  key={rep.name}
                  className="hover:bg-surface-container-low/60 transition-colors"
                >
                  <td className="py-3.5 px-4">
                    <div className="flex items-center gap-3">
                      <div className={`w-8 h-8 rounded-lg flex items-center justify-center ${rep.iconBg}`}>
                        <span className="material-symbols-outlined text-[18px]">{rep.icon}</span>
                      </div>
                      <div>
                        <span className="font-label-md text-label-md text-on-surface block">
                          {rep.name}
                        </span>
                        <span className="font-body-sm text-body-sm text-outline">{rep.desc}</span>
                      </div>
                    </div>
                  </td>
                  <td className="py-3.5 px-4 font-body-md text-body-md text-on-surface">
                    {rep.cadence}
                  </td>
                  <td className="py-3.5 px-4">
                    <span className="px-2.5 py-1 rounded-full bg-surface-container font-body-sm text-body-sm text-on-surface">
                      {rep.audience}
                    </span>
                  </td>
                  <td className="py-3.5 px-4">
                    <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-label-sm font-semibold">
                      <span className="w-1.5 h-1.5 rounded-full bg-primary" />
                      {rep.status}
                    </span>
                  </td>
                  <td className="py-3.5 px-4 text-right">
                    <div className="flex items-center justify-end gap-1">
                      <button
                        type="button"
                        onClick={() => showToast(`Executed "${rep.name}" digest dispatch.`)}
                        className="p-1.5 rounded-lg hover:bg-surface-container text-outline hover:text-on-surface cursor-pointer"
                        title="Run Now"
                      >
                        <span className="material-symbols-outlined text-[18px]">play_arrow</span>
                      </button>
                      <button
                        type="button"
                        onClick={() => showToast(`Downloaded "${rep.name}" bundle.`)}
                        className="p-1.5 rounded-lg hover:bg-surface-container text-outline hover:text-on-surface cursor-pointer"
                        title="Download"
                      >
                        <span className="material-symbols-outlined text-[18px]">download</span>
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Create Custom Report Modal */}
      {modalOpen && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-inverse-surface/40 backdrop-blur-sm p-4"
          onClick={() => setModalOpen(false)}
        >
          <div
            className="bg-surface-container-lowest rounded-2xl max-w-lg w-full p-space-lg shadow-2xl border border-[#E2E8F0] flex flex-col gap-space-md"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center justify-between">
              <h3 className="font-headline-sm text-headline-sm text-on-surface">
                Generate Custom Analytics Report
              </h3>
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                className="text-outline hover:text-on-surface cursor-pointer"
              >
                <span className="material-symbols-outlined">close</span>
              </button>
            </div>
            <p className="font-body-md text-body-md text-on-surface-variant">
              Compile personalized macro metrics, user cohort behaviors, and vision log datasets into
              an authenticated PDF or CSV export.
            </p>
            <div className="space-y-3">
              <div>
                <label className="block font-label-sm text-label-sm text-on-surface mb-1">
                  Report Title
                </label>
                <input
                  value={reportTitle}
                  onChange={(e) => setReportTitle(e.target.value)}
                  className="w-full h-10 px-3 rounded-lg bg-surface-container-low text-on-surface font-body-md text-body-md outline-none focus:ring-1 focus:ring-primary"
                  type="text"
                />
              </div>
              <div>
                <label className="block font-label-sm text-label-sm text-on-surface mb-1">
                  Primary Cohort Focus
                </label>
                <select className="w-full h-10 px-3 rounded-lg bg-surface-container-low text-on-surface font-body-md text-body-md outline-none focus:ring-1 focus:ring-primary">
                  <option>All Active Cohorts</option>
                  <option>Weight Loss (&gt;10% Deficit)</option>
                  <option>Hypertrophy &amp; High-Protein</option>
                  <option>Gestational Diabetes Tracking</option>
                </select>
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block font-label-sm text-label-sm text-on-surface mb-1">
                    Format
                  </label>
                  <select
                    value={reportFormat}
                    onChange={(e) => setReportFormat(e.target.value)}
                    className="w-full h-10 px-3 rounded-lg bg-surface-container-low text-on-surface font-body-md text-body-md outline-none focus:ring-1 focus:ring-primary"
                  >
                    <option>Executive PDF (Illustrated)</option>
                    <option>Raw CSV (Tabular Datasets)</option>
                    <option>JSON Telemetry Bundle</option>
                  </select>
                </div>
                <div>
                  <label className="block font-label-sm text-label-sm text-on-surface mb-1">
                    Compression
                  </label>
                  <select className="w-full h-10 px-3 rounded-lg bg-surface-container-low text-on-surface font-body-md text-body-md outline-none focus:ring-1 focus:ring-primary">
                    <option>Standard Resolution</option>
                    <option>Vector Clinical Print</option>
                  </select>
                </div>
              </div>
            </div>
            <div className="flex items-center justify-end gap-space-sm pt-space-sm">
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                className="px-space-md py-2 rounded-lg bg-surface-container-high text-on-surface font-label-md text-label-md hover:bg-surface-container cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={handleCompileExport}
                className="px-space-md py-2 rounded-lg bg-primary text-on-primary font-label-md text-label-md flex items-center gap-1.5 hover:bg-primary-container cursor-pointer"
              >
                <span className="material-symbols-outlined text-[18px]">instant_mix</span>
                <span>Compile &amp; Export</span>
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
