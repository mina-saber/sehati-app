import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useToast } from '../context/ToastContext';

export function ShellArchitecturePage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const [viewMode, setViewMode] = useState<'grid' | 'tokens'>('grid');
  const [entityQuery, setEntityQuery] = useState('');

  const rowVisible = (title: string) =>
    title.toLowerCase().includes(entityQuery.trim().toLowerCase());

  return (
    <div className="p-4 lg:p-space-xl max-w-[1440px] mx-auto w-full space-y-space-xl">
      {/* Workspace Header */}
      <header className="flex flex-col gap-space-md">
        <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-space-md">
          <div className="space-y-space-xs">
            <div className="flex flex-wrap items-center gap-space-sm">
              <h1 className="font-display-lg text-display-lg text-on-surface tracking-tight">
                SEHATI Web Admin Shell Architecture
              </h1>
              <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-surface-container-high text-tertiary font-label-sm text-label-sm font-semibold border border-[#E2E8F0]">
                <span className="material-symbols-outlined text-[16px]">desktop_windows</span>
                Desktop 1440px Grid
              </span>
              <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/50 text-secondary font-label-sm text-label-sm font-semibold">
                <span className="w-1.5 h-1.5 rounded-full bg-secondary animate-pulse" />4 Core
                Domains Configured
              </span>
            </div>
            <p className="font-body-md text-body-md text-on-surface-variant max-w-3xl">
              Clean administrative navigation framework for SEHATI nutrition tracking, food
              recognition, weight &amp; calorie monitoring, activity tracking, and meal plans.
            </p>
          </div>
          <div className="flex items-center gap-space-sm shrink-0">
            <button
              type="button"
              onClick={() => showToast('Layout specs exported for SEHATI Admin Framework.')}
              className="h-[44px] px-space-md rounded-xl bg-surface-container-lowest border border-[#E2E8F0] hover:bg-surface-container text-on-surface font-label-md text-label-md flex items-center gap-space-xs transition-colors shadow-sm cursor-pointer"
            >
              <span className="material-symbols-outlined text-[18px]">download</span>
              <span>Export Layout Specs</span>
            </button>
            <button
              type="button"
              onClick={() => navigate('/admin')}
              className="h-[44px] px-space-md rounded-xl bg-primary hover:bg-primary-container text-on-primary font-label-md text-label-md flex items-center gap-space-xs transition-colors shadow-md cursor-pointer"
            >
              <span className="material-symbols-outlined text-[18px]">grid_view</span>
              <span>Open Live Dashboard</span>
            </button>
          </div>
        </div>
      </header>

      {/* Reports Distinction Explainer Box */}
      <section className="grid grid-cols-1 md:grid-cols-2 gap-space-md p-space-md rounded-xl bg-surface-container-lowest border border-[#E2E8F0] shadow-sm">
        <div
          onClick={() => navigate('/admin/reports-management')}
          className="flex items-start gap-space-sm p-space-sm rounded-lg bg-surface-container-low/60 border border-[#E2E8F0]/70 hover:border-error/40 cursor-pointer transition-colors"
        >
          <div className="w-9 h-9 rounded-lg bg-error-container/40 text-error flex items-center justify-center shrink-0 mt-0.5">
            <span className="material-symbols-outlined text-[20px]">flag</span>
          </div>
          <div className="space-y-0.5">
            <div className="flex items-center gap-2">
              <h4 className="font-title-sm text-title-sm text-on-surface">Reports Management</h4>
              <span className="px-2 py-0.5 rounded-full bg-error-container text-on-error-container font-label-sm text-[10px] font-semibold">
                User-Safety Queue
              </span>
            </div>
            <p className="font-body-sm text-body-sm text-on-surface-variant">
              Handles user-submitted reports, complaints, mislabeled or incorrect food item flags,
              and reported accounts requiring admin triage.
            </p>
          </div>
        </div>

        <div
          onClick={() => navigate('/admin/reports-analytics')}
          className="flex items-start gap-space-sm p-space-sm rounded-lg bg-surface-container-low/60 border border-[#E2E8F0]/70 hover:border-tertiary/40 cursor-pointer transition-colors"
        >
          <div className="w-9 h-9 rounded-lg bg-tertiary-container/30 text-tertiary flex items-center justify-center shrink-0 mt-0.5">
            <span className="material-symbols-outlined text-[20px]">analytics</span>
          </div>
          <div className="space-y-0.5">
            <div className="flex items-center gap-2">
              <h4 className="font-title-sm text-title-sm text-on-surface">Reports &amp; Analytics</h4>
              <span className="px-2 py-0.5 rounded-full bg-tertiary-fixed text-on-tertiary-fixed-variant font-label-sm text-[10px] font-semibold">
                System Insights
              </span>
            </div>
            <p className="font-body-sm text-body-sm text-on-surface-variant">
              Comprehensive system-wide statistics, active user analytics, calorie &amp; nutrient
              feature adoption trends, and logging volume metrics.
            </p>
          </div>
        </div>
      </section>

      {/* 4 Architectural Pillars */}
      <section className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-space-md">
        <div className="bg-surface-container-lowest p-space-lg rounded-xl border border-[#E2E8F0] shadow-sm flex flex-col justify-between">
          <div>
            <div className="w-10 h-10 rounded-xl bg-surface-container flex items-center justify-center text-primary mb-space-md">
              <span className="material-symbols-outlined text-[24px]">account_tree</span>
            </div>
            <span className="font-label-sm text-[11px] uppercase tracking-wider text-on-surface-variant font-semibold">
              Pillar 01 • Architecture
            </span>
            <h3 className="font-title-md text-title-md text-on-surface mt-1">4-Domain Sidebar</h3>
            <p className="font-body-sm text-body-sm text-on-surface-variant mt-space-xs">
              Persistent sidebar organized into 4 logical groups without top-level clutter.
            </p>
          </div>
          <div className="mt-space-lg pt-space-sm space-y-2 border-t border-[#E2E8F0]/70 text-body-sm">
            <div className="flex justify-between">
              <span className="text-on-surface-variant">Core Overview</span>
              <span className="font-semibold">2 Views</span>
            </div>
            <div className="flex justify-between">
              <span className="text-on-surface-variant">User &amp; Safety</span>
              <span className="font-semibold">3 Views + Drill-down</span>
            </div>
            <div className="flex justify-between">
              <span className="text-on-surface-variant">Food &amp; Nutrition</span>
              <span className="font-semibold">5 Views</span>
            </div>
            <div className="flex justify-between">
              <span className="text-on-surface-variant">Engine &amp; System</span>
              <span className="font-semibold">3 Views</span>
            </div>
          </div>
        </div>

        <div className="bg-surface-container-lowest p-space-lg rounded-xl border border-[#E2E8F0] shadow-sm flex flex-col justify-between">
          <div>
            <div className="w-10 h-10 rounded-xl bg-secondary-container/40 flex items-center justify-center text-secondary mb-space-md">
              <span className="material-symbols-outlined text-[24px]">contact_page</span>
            </div>
            <span className="font-label-sm text-[11px] uppercase tracking-wider text-secondary font-semibold">
              Pillar 02 • Drill-Down Pattern
            </span>
            <h3 className="font-title-md text-title-md text-on-surface mt-1">
              Contextual User Details
            </h3>
            <p className="font-body-sm text-body-sm text-on-surface-variant mt-space-xs">
              &apos;User Details&apos; is excluded from primary sidebar navigation and accessed
              contextually by clicking any user row.
            </p>
          </div>
          <div className="mt-space-lg space-y-2">
            <div className="flex items-center gap-space-xs p-2 rounded-lg bg-surface-container-low border border-[#E2E8F0]/60">
              <span className="material-symbols-outlined text-[18px] text-primary">touch_app</span>
              <span className="font-label-sm text-[11px]">Click User Row → Opens User Details</span>
            </div>
            <div className="flex items-center gap-space-xs p-2 rounded-lg bg-surface-container-low border border-[#E2E8F0]/60">
              <span className="material-symbols-outlined text-[18px] text-secondary">
                manage_accounts
              </span>
              <span className="font-label-sm text-[11px]">
                Nutritional Goals, Calorie Intake, Logs
              </span>
            </div>
            <div className="flex items-center gap-space-xs p-2 rounded-lg bg-surface-container-low border border-[#E2E8F0]/60">
              <span className="material-symbols-outlined text-[18px] text-tertiary">arrow_back</span>
              <span className="font-label-sm text-[11px]">
                Full Breadcrumb Return to Master Table
              </span>
            </div>
          </div>
        </div>

        <div className="bg-surface-container-lowest p-space-lg rounded-xl border border-[#E2E8F0] shadow-sm flex flex-col justify-between">
          <div>
            <div className="w-10 h-10 rounded-xl bg-tertiary-container/15 flex items-center justify-center text-tertiary mb-space-md">
              <span className="material-symbols-outlined text-[24px]">speed</span>
            </div>
            <span className="font-label-sm text-[11px] uppercase tracking-wider text-tertiary font-semibold">
              Pillar 03 • AI Monitoring
            </span>
            <h3 className="font-title-md text-title-md text-on-surface mt-1">
              Food AI Pipeline Status
            </h3>
            <p className="font-body-sm text-body-sm text-on-surface-variant mt-space-xs">
              Live telemetry tracking food image recognition latency, nutritional label parsing, and
              database queries.
            </p>
          </div>
          <div className="mt-space-lg space-y-space-xs">
            <div className="flex items-center justify-between">
              <span className="font-body-sm text-on-surface-variant">Vision Latency</span>
              <span className="font-label-md text-tertiary font-semibold">142ms avg</span>
            </div>
            <div className="w-full bg-surface-container h-1.5 rounded-full overflow-hidden">
              <div className="bg-tertiary h-full rounded-full" style={{ width: '82%' }} />
            </div>
            <div className="flex items-center justify-between text-body-sm text-on-surface-variant pt-1">
              <span>Food Scans Processed</span>
              <span className="text-on-surface font-semibold">312.8k / mo</span>
            </div>
          </div>
        </div>

        <div className="bg-surface-container-lowest p-space-lg rounded-xl border border-[#E2E8F0] shadow-sm flex flex-col justify-between">
          <div>
            <div className="w-10 h-10 rounded-xl bg-surface-container flex items-center justify-center text-primary mb-space-md">
              <span className="material-symbols-outlined text-[24px]">view_quilt</span>
            </div>
            <span className="font-label-sm text-[11px] uppercase tracking-wider text-on-surface-variant font-semibold">
              Pillar 04 • Ergonomics
            </span>
            <h3 className="font-title-md text-title-md text-on-surface mt-1">1440px Data Density</h3>
            <p className="font-body-sm text-body-sm text-on-surface-variant mt-space-xs">
              Standard desktop resolution optimizing scannability across user logs, food catalogs,
              and meal plans.
            </p>
          </div>
          <div className="mt-space-lg grid grid-cols-2 gap-2">
            <div className="p-2.5 rounded-lg bg-surface-container-low text-center border border-[#E2E8F0]/70">
              <span className="font-label-sm block text-on-surface-variant">Canvas Target</span>
              <span className="font-headline-sm text-on-surface font-bold">1440px</span>
            </div>
            <div className="p-2.5 rounded-lg bg-surface-container-low text-center border border-[#E2E8F0]/70">
              <span className="font-label-sm block text-on-surface-variant">Clean Borders</span>
              <span className="font-headline-sm text-on-surface font-bold">#E2E8F0</span>
            </div>
          </div>
        </div>
      </section>

      {/* Live Component Showcase */}
      <div className="space-y-space-lg">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-space-sm">
          <div>
            <h2 className="font-headline-sm text-headline-sm text-on-surface">
              Data-Dense Workspace View (Sample Demonstration)
            </h2>
            <p className="font-body-sm text-body-sm text-on-surface-variant">
              Demonstrating layout components engineered for the SEHATI admin ecosystem (Vital
              Health-Tech design system).
            </p>
          </div>
          <div className="inline-flex p-1 rounded-xl bg-surface-container self-start border border-[#E2E8F0]">
            <button
              type="button"
              onClick={() => setViewMode('grid')}
              className={`px-3 py-1.5 rounded-lg font-label-sm text-label-sm cursor-pointer ${
                viewMode === 'grid'
                  ? 'bg-surface-container-lowest shadow-sm text-on-surface font-semibold'
                  : 'text-on-surface-variant hover:text-on-surface'
              }`}
            >
              Interactive Grid
            </button>
            <button
              type="button"
              onClick={() => setViewMode('tokens')}
              className={`px-3 py-1.5 rounded-lg font-label-sm text-label-sm cursor-pointer ${
                viewMode === 'tokens'
                  ? 'bg-surface-container-lowest shadow-sm text-on-surface font-semibold'
                  : 'text-on-surface-variant hover:text-on-surface'
              }`}
            >
              Design Tokens
            </button>
          </div>
        </div>

        {viewMode === 'tokens' ? (
          <div className="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-6 gap-space-md bg-surface-container-lowest p-space-lg rounded-xl border border-[#E2E8F0]">
            {[
              { name: 'Primary', hex: '#006948', bg: 'bg-primary text-on-primary' },
              { name: 'Primary Container', hex: '#00855d', bg: 'bg-primary-container text-on-primary-container' },
              { name: 'Secondary Teal', hex: '#006a61', bg: 'bg-secondary text-on-secondary' },
              { name: 'Tertiary AI', hex: '#4648d4', bg: 'bg-tertiary text-on-tertiary' },
              { name: 'Surface Canvas', hex: '#faf8ff', bg: 'bg-surface text-on-surface border border-[#E2E8F0]' },
              { name: 'Error Alert', hex: '#ba1a1a', bg: 'bg-error text-on-error' },
            ].map((tk) => (
              <div key={tk.name} className="rounded-xl overflow-hidden border border-[#E2E8F0]">
                <div className={`h-16 p-3 flex items-end font-label-sm ${tk.bg}`}>{tk.name}</div>
                <div className="p-2.5 bg-surface-container-lowest font-mono text-xs text-on-surface">
                  {tk.hex}
                </div>
              </div>
            ))}
          </div>
        ) : (
          <div className="bg-surface-container-lowest rounded-xl border border-[#E2E8F0] shadow-sm overflow-hidden flex flex-col">
            <div className="px-space-md py-space-sm border-b border-[#E2E8F0] flex flex-wrap items-center gap-2">
              <div className="relative flex items-center flex-1 min-w-[220px]">
                <span className="material-symbols-outlined absolute left-3 text-outline text-[18px]">
                  search
                </span>
                <input
                  value={entityQuery}
                  onChange={(e) => setEntityQuery(e.target.value)}
                  placeholder="Filter entities across SEHATI modules..."
                  className="w-full h-10 pl-10 pr-4 rounded-xl bg-surface-container-low font-body-sm text-on-surface placeholder:text-outline outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <select className="h-10 px-3 rounded-xl bg-surface-container-low font-label-sm text-on-surface cursor-pointer outline-none">
                <option>Domain: All Modules</option>
                <option>Food &amp; Products</option>
                <option>User Management</option>
                <option>Reports Management</option>
              </select>
              <select className="h-10 px-3 rounded-xl bg-surface-container-low font-label-sm text-on-surface cursor-pointer outline-none">
                <option>Status: All Records</option>
                <option>Verified</option>
                <option>Requires Review</option>
              </select>
              <span className="inline-flex items-center gap-1.5 h-10 px-3 rounded-xl bg-surface-container-low font-label-sm text-on-surface-variant">
                <span className="material-symbols-outlined text-[16px]">calendar_today</span>
                Last 30 Days
              </span>
              <button
                type="button"
                onClick={() => showToast('Advanced entity filters opened (Demo mode).', 'info')}
                className="w-10 h-10 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
                aria-label="Advanced filters"
              >
                <span className="material-symbols-outlined text-[18px]">filter_list</span>
              </button>
            </div>
            <div className="px-space-md py-2.5 bg-surface-container-low/70 border-b border-[#E2E8F0] flex items-center justify-between text-body-sm text-[12px] text-on-surface-variant">
              <div className="flex items-center gap-1.5">
                <span className="material-symbols-outlined text-primary text-[16px]">info</span>
                <span>
                  <strong>Navigation Pattern:</strong> Clicking a user row opens the contextual{' '}
                  <strong>User Details</strong> view.
                </span>
              </div>
              <span className="font-mono text-[11px] bg-surface-container px-2 py-0.5 rounded text-on-surface font-medium">
                Illustrative Sample Data
              </span>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse">
                <thead>
                  <tr className="bg-surface-container-low/50 text-on-surface-variant font-label-sm text-label-sm border-b border-[#E2E8F0]">
                    <th className="py-3 px-space-md w-10">
                      <input type="checkbox" className="w-4 h-4 accent-[#006948] cursor-pointer" aria-label="Select all" />
                    </th>
                    <th className="py-3 px-space-md">Target Entity</th>
                    <th className="py-3 px-space-md">Module Scope</th>
                    <th className="py-3 px-space-md">Status</th>
                    <th className="py-3 px-space-md">Confidence / Detail</th>
                    <th className="py-3 px-space-md">Last Updated</th>
                    <th className="py-3 px-space-md text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[#E2E8F0] font-body-sm">
                  <tr
                    onClick={() => navigate('/admin/food-products')}
                    className={`hover:bg-surface-container-low/50 cursor-pointer ${
                      rowVisible('Organic Hass Avocado') ? '' : 'hidden'
                    }`}
                  >
                    <td className="py-3.5 px-space-md" onClick={(e) => e.stopPropagation()}>
                      <input type="checkbox" className="w-4 h-4 accent-[#006948] cursor-pointer" aria-label="Select row" />
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className="font-body-md-medium text-on-surface block">
                        Organic Hass Avocado (150g)
                      </span>
                      <span className="text-[11px] text-on-surface-variant">
                        BARCODE: 8901030829141 • 240 kcal
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className="px-2 py-0.5 rounded-md bg-surface-container font-label-sm text-[11px]">
                        Food &amp; Products
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container/40 text-secondary font-label-sm text-[11px] font-semibold">
                        Verified Accurate
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md font-semibold text-tertiary">99.4%</td>
                    <td className="py-3.5 px-space-md text-on-surface-variant">Today, 14:22</td>
                    <td className="py-3.5 px-space-md text-right">
                      <span className="text-primary font-label-sm">Inspect →</span>
                    </td>
                  </tr>
                  <tr
                    onClick={() => navigate('/admin/users?user=sarah')}
                    className={`hover:bg-primary-fixed/10 cursor-pointer ${
                      rowVisible('Sarah Jenkins') ? '' : 'hidden'
                    }`}
                  >
                    <td className="py-3.5 px-space-md" onClick={(e) => e.stopPropagation()}>
                      <input type="checkbox" className="w-4 h-4 accent-[#006948] cursor-pointer" aria-label="Select row" />
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className="font-body-md-medium text-on-surface block font-semibold">
                        Sarah Jenkins (Drill-down Demo)
                      </span>
                      <span className="text-[11px] text-on-surface-variant">
                        sarah.wellness@sehati.app • Calorie Goal: 1,750 kcal
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className="px-2 py-0.5 rounded-md bg-surface-container font-label-sm text-[11px]">
                        User Management
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-primary-fixed/30 text-on-primary-fixed-variant font-label-sm text-[11px] font-semibold">
                        Active Tracker
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md text-on-surface-variant">
                      Logged 28 days • Streak 12d
                    </td>
                    <td className="py-3.5 px-space-md text-on-surface-variant">Yesterday, 09:10</td>
                    <td className="py-3.5 px-space-md text-right">
                      <span className="text-primary font-label-sm">View Details →</span>
                    </td>
                  </tr>
                  <tr
                    onClick={() => navigate('/admin/reports-management')}
                    className={`hover:bg-error-container/10 cursor-pointer ${
                      rowVisible('Incorrect Calorie Flag') ? '' : 'hidden'
                    }`}
                  >
                    <td className="py-3.5 px-space-md" onClick={(e) => e.stopPropagation()}>
                      <input type="checkbox" className="w-4 h-4 accent-[#006948] cursor-pointer" aria-label="Select row" />
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className="font-body-md-medium text-error block font-semibold">
                        Incorrect Calorie Flag: Almond Granola Bar
                      </span>
                      <span className="text-[11px] text-on-surface-variant">
                        REPORT: REP-2024-881 • User report on inaccurate sugar content
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className="px-2 py-0.5 rounded-md bg-surface-container font-label-sm text-[11px]">
                        Reports Management
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-error-container text-on-error-container font-label-sm text-[11px] font-semibold">
                        Requires Review (3 pending)
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md text-on-surface-variant">Reported by 2 users</td>
                    <td className="py-3.5 px-space-md text-on-surface-variant">12 mins ago</td>
                    <td className="py-3.5 px-space-md text-right">
                      <span className="text-primary font-label-sm">Open Report →</span>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
            <div className="flex items-center justify-between flex-wrap gap-2 px-space-md py-3 border-t border-[#E2E8F0]">
              <span className="font-body-sm text-on-surface-variant">
                Showing 1 to 3 of 428 sample workspace records
              </span>
              <div className="flex items-center gap-1">
                <button
                  type="button"
                  onClick={() => showToast('You are already on page 1.', 'info')}
                  className="w-8 h-8 rounded-lg bg-surface-container-low text-on-surface-variant flex items-center justify-center cursor-pointer"
                  aria-label="First page"
                >
                  <span className="material-symbols-outlined text-[16px]">first_page</span>
                </button>
                {[1, 2, 3].map((pg) => (
                  <button
                    key={pg}
                    type="button"
                    onClick={() => showToast(`Page ${pg} is a demo placeholder.`, 'info')}
                    className={`w-8 h-8 rounded-lg font-label-sm cursor-pointer ${
                      pg === 1
                        ? 'bg-primary text-on-primary font-semibold'
                        : 'bg-surface-container-low text-on-surface-variant hover:bg-surface-container'
                    }`}
                  >
                    {pg}
                  </button>
                ))}
                <span className="px-1 font-label-sm text-outline">…</span>
                <button
                  type="button"
                  onClick={() => showToast('Page 24 is a demo placeholder.', 'info')}
                  className="w-8 h-8 rounded-lg bg-surface-container-low text-on-surface-variant hover:bg-surface-container font-label-sm cursor-pointer"
                >
                  24
                </button>
                <button
                  type="button"
                  onClick={() => showToast('Next page is a demo placeholder.', 'info')}
                  className="w-8 h-8 rounded-lg bg-surface-container-low text-on-surface-variant flex items-center justify-center cursor-pointer"
                  aria-label="Last page"
                >
                  <span className="material-symbols-outlined text-[16px]">last_page</span>
                </button>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* System Notification Tray Integration */}
      <section className="p-space-lg rounded-2xl bg-secondary-container/40 border border-[#E2E8F0] flex flex-col md:flex-row items-start md:items-center justify-between gap-space-md">
        <div className="flex items-start gap-space-md">
          <div className="w-11 h-11 rounded-xl bg-surface-container-lowest text-secondary flex items-center justify-center shrink-0 shadow-sm">
            <span className="material-symbols-outlined text-[24px]">notifications</span>
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h3 className="font-title-md text-on-surface">System Notification Tray Integration</h3>
              <span className="px-2 py-0.5 rounded-full bg-surface-container-lowest text-on-surface-variant font-label-sm text-[10px]">
                4 Illustrative Alerts
              </span>
            </div>
            <p className="font-body-sm text-on-surface-variant mt-0.5 max-w-2xl">
              The shell header houses a centralized alert stream for user report submissions,
              pending product verifications, and AI model health events.
            </p>
          </div>
        </div>
        <div className="flex items-center gap-space-sm shrink-0">
          <button
            type="button"
            onClick={() => showToast('Simulated alert push sent to the notification tray.', 'info')}
            className="h-11 px-space-md rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-md hover:bg-surface-container cursor-pointer"
          >
            Simulate Alert Push
          </button>
          <button
            type="button"
            onClick={() => showToast('Notification rule configuration opened (Demo mode).', 'info')}
            className="h-11 px-space-md rounded-xl bg-primary text-on-primary font-label-md hover:bg-primary/90 shadow-sm flex items-center gap-1.5 cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">tune</span>
            Configure Rules
          </button>
        </div>
      </section>

      {/* Confirmation Banner */}
      <footer className="p-space-lg rounded-2xl bg-primary text-on-primary shadow-lg shadow-primary/10 flex flex-col md:flex-row items-center justify-between gap-space-lg">
        <div className="flex items-start gap-space-md max-w-3xl">
          <div className="w-12 h-12 rounded-2xl bg-on-primary/10 text-on-primary flex items-center justify-center shrink-0 mt-0.5">
            <span className="material-symbols-outlined text-[28px]">domain_verification</span>
          </div>
          <div className="space-y-1">
            <div className="flex items-center gap-2">
              <h3 className="font-title-md text-title-md text-on-primary">
                SEHATI Shell Architecture Standardized
              </h3>
              <span className="px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-[11px] font-bold">
                VERIFIED SPEC
              </span>
            </div>
            <p className="font-body-md text-body-md text-on-primary/80 leading-relaxed">
              All 4 functional domains (Core Overview, User &amp; Safety, Food &amp; Nutrition,
              Engine &amp; System) are aligned. User Details is accessed via contextual user record
              drill-down.
            </p>
          </div>
        </div>
        <button
          type="button"
          onClick={() => showToast('Shell layout confirmed and saved.')}
          className="h-12 px-space-lg rounded-xl bg-surface-container-lowest text-primary font-label-md text-label-md hover:bg-primary-fixed transition-colors shadow-md cursor-pointer shrink-0"
        >
          Confirm Shell Architecture
        </button>
      </footer>
    </div>
  );
}
