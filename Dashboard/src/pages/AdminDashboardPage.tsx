import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useToast } from '../context/ToastContext';

type RangeKey = '7 Days' | '30 Days' | '90 Days' | '12 Months';

const RANGE_DATA: Record<
  RangeKey,
  {
    aiRate: string;
    aiPct: string;
    manualRate: string;
    manualPct: string;
    labels: string[];
    primaryPath: string;
    secondaryPath: string;
  }
> = {
  '7 Days': {
    aiRate: '19,120 / day',
    aiPct: '(60.4%)',
    manualRate: '12,530 / day',
    manualPct: '(39.6%)',
    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Today'],
    primaryPath: 'M0,145 C110,120 220,95 340,75 C460,55 580,45 800,22',
    secondaryPath: 'M0,180 C120,175 240,160 360,140 C480,120 620,115 800,98',
  },
  '30 Days': {
    aiRate: '18,420 / day',
    aiPct: '(58.2%)',
    manualRate: '13,220 / day',
    manualPct: '(41.8%)',
    labels: ['Oct 01', 'Oct 07', 'Oct 14', 'Oct 21', 'Oct 28 (Today)'],
    primaryPath: 'M0,130 C80,110 160,85 260,70 C350,55 430,90 520,60 C610,30 700,50 800,25',
    secondaryPath: 'M0,170 C90,165 170,185 260,150 C340,115 420,135 510,120 C600,105 680,125 800,90',
  },
  '90 Days': {
    aiRate: '16,940 / day',
    aiPct: '(55.8%)',
    manualRate: '13,410 / day',
    manualPct: '(44.2%)',
    labels: ['Aug', 'Late Aug', 'Sep', 'Late Sep', 'Oct (Today)'],
    primaryPath: 'M0,165 C100,150 200,125 320,105 C440,85 560,65 800,32',
    secondaryPath: 'M0,185 C100,180 220,170 360,155 C480,140 620,120 800,105',
  },
  '12 Months': {
    aiRate: '14,800 / day',
    aiPct: '(52.9%)',
    manualRate: '13,180 / day',
    manualPct: '(47.1%)',
    labels: ['Q1', 'Q2', 'Q3', 'Q4 (Current)'],
    primaryPath: 'M0,210 C150,185 300,140 480,95 C620,65 720,42 800,20',
    secondaryPath: 'M0,205 C160,190 320,175 480,150 C620,135 720,120 800,100',
  },
};

export function AdminDashboardPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const [range, setRange] = useState<RangeKey>('30 Days');
  const [quickActionOpen, setQuickActionOpen] = useState(false);

  const chart = RANGE_DATA[range];

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full gap-space-lg max-w-[1600px] mx-auto">
      {/* Operational Header Area */}
      <div className="flex flex-col xl:flex-row xl:items-end justify-between gap-space-md">
        <div className="flex flex-col max-w-2xl">
          <div className="flex items-center gap-space-xs mb-1">
            <span className="font-label-sm text-label-sm uppercase tracking-wider text-primary">
              Core Overview
            </span>
            <span className="text-outline-variant text-[12px]">•</span>
            <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
              Real-Time Metrics
            </span>
          </div>
          <h1 className="font-display-lg text-display-lg text-on-surface tracking-tight">
            Admin Dashboard
          </h1>
          <p className="font-body-md text-body-md text-on-surface-variant mt-1">
            Operational overview of SEHATI smart nutrition tracking, food AI recognition pipeline,
            and user activity metrics.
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
            onClick={() => showToast(`Exported Admin Summary (${range}) as CSV.`)}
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
          onClick={() => navigate('/users')}
          className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow cursor-pointer"
        >
          <div className="absolute -right-4 -top-4 w-24 h-24 bg-primary-fixed/20 rounded-full blur-xl pointer-events-none" />
          <div className="flex items-start justify-between">
            <div className="flex flex-col">
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-on-surface-variant">
                Total Registered Users{' '}
                <span className="ml-1 px-1.5 py-0.5 rounded bg-surface-container text-outline text-[10px] font-normal normal-case">
                  Sample Data
                </span>
              </span>
              <span className="font-metric-display text-metric-display text-on-surface mt-1">
                42,850
              </span>
            </div>
            <div className="w-10 h-10 rounded-xl bg-primary-fixed/50 flex items-center justify-center text-primary">
              <span className="material-symbols-outlined text-[22px]">group</span>
            </div>
          </div>
          <div className="mt-4 pt-3 flex items-center justify-between text-on-surface-variant">
            <div className="flex items-center gap-1 font-label-sm text-label-sm text-primary">
              <span className="material-symbols-outlined text-[16px]">trending_up</span>
              <span>+12.4%</span>
              <span className="text-outline font-normal">vs last mo</span>
            </div>
            <span className="font-body-sm text-body-sm text-outline">38,210 Active</span>
          </div>
        </div>

        <div
          onClick={() => navigate('/ai-monitoring')}
          className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow cursor-pointer"
        >
          <div className="absolute -right-4 -top-4 w-24 h-24 bg-secondary-fixed/20 rounded-full blur-xl pointer-events-none" />
          <div className="flex items-start justify-between">
            <div className="flex flex-col">
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-on-surface-variant">
                Daily Food Scans{' '}
                <span className="ml-1 px-1.5 py-0.5 rounded bg-surface-container text-outline text-[10px] font-normal normal-case">
                  Sample Data
                </span>
              </span>
              <span className="font-metric-display text-metric-display text-on-surface mt-1">
                18,420
              </span>
            </div>
            <div className="w-10 h-10 rounded-xl bg-secondary-fixed/50 flex items-center justify-center text-secondary">
              <span className="material-symbols-outlined text-[22px]">center_focus_strong</span>
            </div>
          </div>
          <div className="mt-4 pt-3 flex items-center justify-between text-on-surface-variant">
            <div className="flex items-center gap-1 font-label-sm text-label-sm text-secondary">
              <span className="material-symbols-outlined text-[16px]">trending_up</span>
              <span>+8.6%</span>
            </div>
            <span className="font-body-sm text-body-sm text-outline">98.2% AI confidence</span>
          </div>
        </div>

        <div
          onClick={() => navigate('/reports-analytics')}
          className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow cursor-pointer"
        >
          <div className="absolute -right-4 -top-4 w-24 h-24 bg-tertiary-fixed/40 rounded-full blur-xl pointer-events-none" />
          <div className="flex items-start justify-between">
            <div className="flex flex-col">
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-on-surface-variant">
                Daily Food Logs{' '}
                <span className="ml-1 px-1.5 py-0.5 rounded bg-surface-container text-outline text-[10px] font-normal normal-case">
                  Sample Data
                </span>
              </span>
              <span className="font-metric-display text-metric-display text-on-surface mt-1">
                31,640
              </span>
            </div>
            <div className="w-10 h-10 rounded-xl bg-tertiary-fixed flex items-center justify-center text-tertiary">
              <span className="material-symbols-outlined text-[22px]">menu_book</span>
            </div>
          </div>
          <div className="mt-4 pt-3 flex items-center justify-between text-on-surface-variant">
            <div className="flex items-center gap-1 font-label-sm text-label-sm text-tertiary">
              <span className="material-symbols-outlined text-[16px]">trending_up</span>
              <span>+15.2%</span>
            </div>
            <span className="font-body-sm text-body-sm text-outline">3.4 logs / user</span>
          </div>
        </div>

        <div
          onClick={() => navigate('/reports-management')}
          className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between relative overflow-hidden group hover:shadow-md transition-shadow cursor-pointer"
        >
          <div className="absolute -right-4 -top-4 w-24 h-24 bg-error-container/40 rounded-full blur-xl pointer-events-none" />
          <div className="flex items-start justify-between">
            <div className="flex flex-col">
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-on-surface-variant">
                Moderation Queue{' '}
                <span className="ml-1 px-1.5 py-0.5 rounded bg-surface-container text-outline text-[10px] font-normal normal-case">
                  Sample Data
                </span>
              </span>
              <div className="flex items-baseline gap-2 mt-1">
                <span className="font-metric-display text-metric-display text-on-surface">
                  15 Items
                </span>
              </div>
            </div>
            <div className="w-10 h-10 rounded-xl bg-error-container flex items-center justify-center text-on-error-container">
              <span className="material-symbols-outlined text-[22px]">pending_actions</span>
            </div>
          </div>
          <div className="mt-4 pt-3 flex items-center justify-between">
            <span className="px-2 py-0.5 rounded-full bg-error-container text-on-error-container font-label-sm text-[11px] font-semibold">
              Action Needed
            </span>
            <span className="font-body-sm text-body-sm text-outline">12 Products • 3 Reports</span>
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
                  <span className="px-2 py-0.5 bg-surface-container text-outline rounded text-[11px] font-label-sm">
                    Illustrative Sample Data
                  </span>
                </div>
                <p className="font-body-sm text-body-sm text-on-surface-variant mt-0.5">
                  Automated visual AI detections vs manual nutrition input over selected period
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
                    {chart.aiRate}
                  </span>
                  <span className="font-body-sm text-body-sm text-outline">{chart.aiPct}</span>
                </div>
              </div>
              <div className="flex items-center gap-space-xs">
                <span className="w-3 h-3 rounded-full bg-tertiary-container inline-block" />
                <div className="flex items-baseline gap-1.5">
                  <span className="font-label-md text-label-md text-on-surface">
                    Manual Food Entries
                  </span>
                  <span className="font-body-sm text-body-sm text-tertiary font-semibold">
                    {chart.manualRate}
                  </span>
                  <span className="font-body-sm text-body-sm text-outline">{chart.manualPct}</span>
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
                <line stroke="#bccac0" strokeWidth="1" x1="0" x2="800" y1="250" y2="250" />

                <path
                  d={`${chart.secondaryPath} L800,250 L0,250 Z`}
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
                  d={`${chart.primaryPath} L800,250 L0,250 Z`}
                  fill="url(#primaryAreaGrad)"
                />
                <path
                  d={chart.primaryPath}
                  fill="none"
                  stroke="#006948"
                  strokeLinecap="round"
                  strokeWidth="3.5"
                />
                <circle cx="520" cy="60" fill="#006948" r="5" stroke="#ffffff" strokeWidth="2" />
                <circle cx="520" cy="120" fill="#6063ee" r="5" stroke="#ffffff" strokeWidth="2" />
                <circle cx="800" cy="25" fill="#006948" r="5" stroke="#ffffff" strokeWidth="2" />
              </svg>
              <div className="flex justify-between text-outline font-label-sm text-[11px] pt-2 px-1">
                {chart.labels.map((lbl) => (
                  <span key={lbl}>{lbl}</span>
                ))}
              </div>
            </div>

            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 p-space-sm bg-surface-container-low rounded-xl">
              <div className="flex items-center gap-2 flex-wrap">
                <span className="material-symbols-outlined text-primary text-[20px]">insights</span>
                <span className="font-body-sm text-body-sm text-on-surface">
                  AI recognition logs jumped <strong>+22.4%</strong> following the v2.4 mobile update
                  release.
                </span>
              </div>
              <button
                type="button"
                onClick={() => navigate('/ai-monitoring')}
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
                  15 pending
                </span>
              </div>
              <div className="flex items-center gap-space-xs">
                <span className="font-body-sm text-body-sm text-outline">Auto-syncing every 30s</span>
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
                  <tr
                    onClick={() => navigate('/product-submissions')}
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
                          Organic Oat Milk Barista Edition
                        </span>
                        <span className="font-body-sm text-body-sm text-outline">
                          Barcode: 890124801 • 240ml
                        </span>
                      </div>
                    </td>
                    <td className="py-3.5 px-space-md whitespace-nowrap">
                      <div className="flex items-center gap-2">
                        <div className="w-6 h-6 rounded-full bg-surface-container-highest flex items-center justify-center font-label-sm text-[10px]">
                          US
                        </div>
                        <span className="font-body-sm text-body-sm text-on-surface">User #US-8821</span>
                      </div>
                    </td>
                    <td className="py-3.5 px-space-md whitespace-nowrap">
                      <span className="px-2.5 py-1 rounded-full bg-secondary-fixed text-on-secondary-fixed font-label-sm text-[11px] font-medium">
                        Pending Review
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md whitespace-nowrap font-body-sm text-body-sm text-outline">
                      14 mins ago
                    </td>
                    <td className="py-3.5 px-space-lg text-right whitespace-nowrap">
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          navigate('/product-submissions');
                        }}
                        className="px-3.5 py-1.5 rounded-lg bg-surface-container hover:bg-primary hover:text-on-primary text-on-surface font-label-sm text-label-sm transition-colors cursor-pointer"
                      >
                        Review
                      </button>
                    </td>
                  </tr>

                  <tr
                    onClick={() => navigate('/reports-management')}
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
                          Inaccurate Calorie Count on Granola Bar
                        </span>
                        <span className="font-body-sm text-body-sm text-error">
                          Claims 420 kcal vs label 190 kcal
                        </span>
                      </div>
                    </td>
                    <td className="py-3.5 px-space-md whitespace-nowrap">
                      <div className="flex items-center gap-2">
                        <div className="w-6 h-6 rounded-full bg-surface-container-highest flex items-center justify-center font-label-sm text-[10px]">
                          SJ
                        </div>
                        <span className="font-body-sm text-body-sm text-on-surface">Sarah Jenkins</span>
                      </div>
                    </td>
                    <td className="py-3.5 px-space-md whitespace-nowrap">
                      <span className="px-2.5 py-1 rounded-full bg-error text-on-error font-label-sm text-[11px] font-medium">
                        High Priority
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md whitespace-nowrap font-body-sm text-body-sm text-outline">
                      32 mins ago
                    </td>
                    <td className="py-3.5 px-space-lg text-right whitespace-nowrap">
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          navigate('/reports-management');
                        }}
                        className="px-3.5 py-1.5 rounded-lg bg-error hover:bg-on-error-container text-on-error font-label-sm text-label-sm transition-colors shadow-sm cursor-pointer"
                      >
                        Review
                      </button>
                    </td>
                  </tr>

                  <tr
                    onClick={() => navigate('/product-submissions')}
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
                          Greek Style High Protein Quark
                        </span>
                        <span className="font-body-sm text-body-sm text-outline">
                          Barcode: 501824109 • 200g
                        </span>
                      </div>
                    </td>
                    <td className="py-3.5 px-space-md whitespace-nowrap">
                      <div className="flex items-center gap-2">
                        <div className="w-6 h-6 rounded-full bg-surface-container-highest flex items-center justify-center font-label-sm text-[10px]">
                          US
                        </div>
                        <span className="font-body-sm text-body-sm text-on-surface">User #US-4402</span>
                      </div>
                    </td>
                    <td className="py-3.5 px-space-md whitespace-nowrap">
                      <span className="px-2.5 py-1 rounded-full bg-secondary-fixed text-on-secondary-fixed font-label-sm text-[11px] font-medium">
                        Pending Review
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md whitespace-nowrap font-body-sm text-body-sm text-outline">
                      1 hr ago
                    </td>
                    <td className="py-3.5 px-space-lg text-right whitespace-nowrap">
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          navigate('/product-submissions');
                        }}
                        className="px-3.5 py-1.5 rounded-lg bg-surface-container hover:bg-primary hover:text-on-primary text-on-surface font-label-sm text-label-sm transition-colors cursor-pointer"
                      >
                        Review
                      </button>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>

            <div className="p-space-md bg-surface-container-low/50 flex items-center justify-between">
              <span className="font-body-sm text-body-sm text-outline">
                Displaying top 3 triage tasks
              </span>
              <button
                type="button"
                onClick={() => navigate('/product-submissions')}
                className="font-label-sm text-label-sm text-primary hover:text-primary-container flex items-center gap-1 font-semibold cursor-pointer"
              >
                View all 15 pending items in queue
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
                Healthy • Sample Data
              </span>
            </div>
            <div className="flex flex-col gap-space-sm pt-1">
              <div className="flex flex-col gap-1">
                <div className="flex items-center justify-between font-label-sm text-label-sm">
                  <span className="text-on-surface-variant">Inference Latency</span>
                  <span className="text-primary font-semibold">142ms avg</span>
                </div>
                <div className="w-full h-2 rounded-full bg-surface-container overflow-hidden">
                  <div className="h-full bg-primary rounded-full" style={{ width: '28%' }} />
                </div>
              </div>
              <div className="flex flex-col gap-1">
                <div className="flex items-center justify-between font-label-sm text-label-sm">
                  <span className="text-on-surface-variant">OCR Nutrition Accuracy</span>
                  <span className="text-secondary font-semibold">98.6%</span>
                </div>
                <div className="w-full h-2 rounded-full bg-surface-container overflow-hidden">
                  <div className="h-full bg-secondary rounded-full" style={{ width: '98.6%' }} />
                </div>
              </div>
              <div className="grid grid-cols-2 gap-space-sm pt-2">
                <div className="p-3 bg-surface-container-low rounded-xl flex flex-col">
                  <span className="font-label-sm text-label-sm text-outline">Model Uptime</span>
                  <span className="font-title-sm text-title-sm text-on-surface mt-0.5">99.98%</span>
                  <span className="font-body-sm text-[11px] text-primary">Last 30 days</span>
                </div>
                <div className="p-3 bg-surface-container-low rounded-xl flex flex-col">
                  <span className="font-label-sm text-label-sm text-outline">Model Health</span>
                  <span className="font-title-sm text-title-sm text-on-surface mt-0.5">Optimal</span>
                  <span className="font-body-sm text-[11px] text-primary">Illustrative</span>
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
                onClick={() => navigate('/activity-logs')}
                className="font-label-sm text-label-sm text-primary hover:underline cursor-pointer"
              >
                View all
              </button>
            </div>
            <div className="flex flex-col gap-space-md">
              <div className="flex items-start gap-space-sm">
                <div className="w-8 h-8 rounded-full bg-primary-fixed/50 flex items-center justify-center text-primary shrink-0 mt-0.5">
                  <span className="material-symbols-outlined text-[16px]">verified</span>
                </div>
                <div className="flex flex-col">
                  <p className="font-body-sm text-body-sm text-on-surface leading-tight">
                    <strong>Admin #02</strong> approved 4 new verified foods into USDA sync database.
                  </p>
                  <span className="font-body-sm text-[11px] text-outline mt-1">12 mins ago</span>
                </div>
              </div>
              <div className="flex items-start gap-space-sm">
                <div className="w-8 h-8 rounded-full bg-secondary-fixed/50 flex items-center justify-center text-secondary shrink-0 mt-0.5">
                  <span className="material-symbols-outlined text-[16px]">check_circle</span>
                </div>
                <div className="flex flex-col">
                  <p className="font-body-sm text-body-sm text-on-surface leading-tight">
                    System resolved reported calorie flag on <strong>Item #9021</strong>{' '}
                    automatically.
                  </p>
                  <span className="font-body-sm text-[11px] text-outline mt-1">45 mins ago</span>
                </div>
              </div>
              <div className="flex items-start gap-space-sm">
                <div className="w-8 h-8 rounded-full bg-surface-container flex items-center justify-center text-on-surface-variant shrink-0 mt-0.5">
                  <span className="material-symbols-outlined text-[16px]">cloud_sync</span>
                </div>
                <div className="flex flex-col">
                  <p className="font-body-sm text-body-sm text-on-surface leading-tight">
                    Daily automated backup of food taxonomy schema completed successfully.
                  </p>
                  <span className="font-body-sm text-[11px] text-outline mt-1">2 hours ago</span>
                </div>
              </div>
            </div>
          </div>

          {/* Quick Platform Shortcuts */}
          <div className="bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-sm">
            <h3 className="font-title-sm text-title-sm text-on-surface mb-1">Platform Operations</h3>
            <button
              type="button"
              onClick={() => navigate('/product-submissions')}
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
              <span className="material-symbols-outlined text-outline text-[18px]">
                chevron_right
              </span>
            </button>
            <button
              type="button"
              onClick={() => navigate('/product-submissions')}
              className="w-full flex items-center justify-between p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-colors text-left cursor-pointer"
            >
              <div className="flex items-center gap-space-sm">
                <span className="material-symbols-outlined text-secondary text-[20px]">
                  fact_check
                </span>
                <div className="flex flex-col">
                  <span className="font-label-md text-label-md text-on-surface">
                    Review Pending Submissions
                  </span>
                  <span className="font-body-sm text-[11px] text-outline">
                    12 awaiting moderation
                  </span>
                </div>
              </div>
              <span className="px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-[11px]">
                12
              </span>
            </button>
            <button
              type="button"
              onClick={() => navigate('/reports-management')}
              className="w-full flex items-center justify-between p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-colors text-left cursor-pointer"
            >
              <div className="flex items-center gap-space-sm">
                <span className="material-symbols-outlined text-tertiary text-[20px]">flag</span>
                <span className="font-label-md text-label-md text-on-surface">
                  Manage User Reports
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
        <span className="text-outline text-[11px]">SEHATI Web Admin • Illustrative Sample Data</span>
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
                { label: 'Add Verified Food Item', sub: 'Open Food & Products catalog', icon: 'restaurant', to: '/food-products' },
                { label: 'Publish Nutrition Article', sub: 'Open Nutrition Content CMS', icon: 'article', to: '/nutrition-content' },
                { label: 'Create Meal Plan Template', sub: 'Open Meal Plans builder', icon: 'calendar_month', to: '/meal-plans' },
                { label: 'Inspect AI Error Stream', sub: 'Open AI Monitoring telemetry', icon: 'memory', to: '/ai-monitoring' },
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
