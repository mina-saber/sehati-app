import React, { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import {
  fetchUserReports,
  formatRelativeTime,
  updateReportStatus as updateLiveReportStatus,
} from '../services/adminApi';

interface ReportItem {
  id: string;
  time: string;
  category: 'Food Inaccuracy' | 'Barcode Mismatch' | 'Reported Account' | 'Vision AI Log';
  severity: 'High' | 'Medium' | 'Low';
  entityName: string;
  entityMeta: string;
  entityIcon: string;
  reporter: string;
  reason: string;
  status: 'Pending Triage' | 'Under Review' | 'Resolved' | 'Dismissed';
  assigned: string;
  dbSpec?: { kcal: number; sugar: string; carbs: string; protein: string };
  userEvidence?: { kcal: number; sugar: string; carbs: string; protein: string; delta: string };
  evidenceImg?: string;
}

const INITIAL_REPORTS: ReportItem[] = [
  {
    id: '#REP-2024-881',
    time: '12 mins ago',
    category: 'Food Inaccuracy',
    severity: 'High',
    entityName: 'Almond Granola Bar',
    entityMeta: 'NutriCrunch • Barcode: 08910472',
    entityIcon: 'nutrition',
    reporter: 'Sarah Jenkins',
    reason: 'Sugar content reported as 2g on label, but actual packaging states 14g added sugar. Caloric discrepancy +85 kcal.',
    status: 'Pending Triage',
    assigned: 'Unassigned',
    dbSpec: { kcal: 155, sugar: '2g', carbs: '18g', protein: '4g' },
    userEvidence: { kcal: 240, sugar: '14g (+12g)', carbs: '32g (+14g)', protein: '5g', delta: '+85 kcal Delta' },
    evidenceImg:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCASP1X6r5WKiqvtNV-gH9_mnhK9FkOY67Dl2PraOwPxoCPpE47fGjdO5EZNX8SbndJkXIgnqp0uS671mk7AvwcJK0budup0aZYpCKRYwQ-augplDpVOGFU7vOgj8Wf_rtP22IjVrsg5KoRnatgh3DIamT1gxKS5ST38FSir1JWQFk3YHR4T4rPa1L5q9qld6rUfTjPgZ03jMXF0d5JFxJdthlPIaOANLFPW3_yPZLa',
  },
  {
    id: '#REP-2024-879',
    time: '45 mins ago',
    category: 'Barcode Mismatch',
    severity: 'Medium',
    entityName: 'Greek 0% Yogurt Tub 500g',
    entityMeta: 'Barcode: 400129481',
    entityIcon: 'barcode_scanner',
    reporter: 'Marcus Vance',
    reason: 'Barcode scans as Plain Whole Milk Kefir instead of Greek Yogurt.',
    status: 'Under Review',
    assigned: 'Admin #01',
    dbSpec: { kcal: 150, sugar: '11g', carbs: '12g', protein: '8g' },
    userEvidence: { kcal: 90, sugar: '5g', carbs: '5g', protein: '18g', delta: 'SKU Mismatch' },
  },
  {
    id: '#REP-2024-876',
    time: '2 hrs ago',
    category: 'Reported Account',
    severity: 'High',
    entityName: 'Tyler Brooks (#US-652011)',
    entityMeta: 'Active since Jan 2024',
    entityIcon: 'person_alert',
    reporter: 'Auto Security Bot',
    reason: 'Excessive automated API scan requests and spam submission flags.',
    status: 'Pending Triage',
    assigned: 'Admin #03',
  },
  {
    id: '#REP-2024-870',
    time: 'Yesterday, 16:30',
    category: 'Vision AI Log',
    severity: 'Low',
    entityName: 'Grilled Salmon & Asparagus',
    entityMeta: 'Vision Scan ID: #VS-901',
    entityIcon: 'psychology',
    reporter: 'Elena Rostova',
    reason: 'AI recognized salmon as grilled chicken breast portion.',
    status: 'Resolved',
    assigned: 'AI QA Team',
  },
  {
    id: '#REP-2024-868',
    time: 'Yesterday, 11:15',
    category: 'Food Inaccuracy',
    severity: 'Medium',
    entityName: 'Organic Hass Avocado',
    entityMeta: '150g USDA Standard Spec',
    entityIcon: 'eco',
    reporter: 'Amira Al-Mansoor',
    reason: 'Portion size grammage default was set to 50g instead of standard 150g whole fruit.',
    status: 'Resolved',
    assigned: 'Admin #02',
  },
];

export function ReportsManagementPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const [reports, setReports] = useState<ReportItem[]>([]);
  const [tab, setTab] = useState('All Reports');
  const [search, setSearch] = useState('');
  const [severityFilter, setSeverityFilter] = useState('All');
  const [selectedId, setSelectedId] = useState<string>('');
  const [drawerOpen, setDrawerOpen] = useState(true);
  const [checkedIds, setCheckedIds] = useState<string[]>([]);

  useEffect(() => {
    let active = true;
    fetchUserReports()
      .then((rows) => {
        if (!active) return;
        const mapped: ReportItem[] = rows.map((row) => {
          const cat: ReportItem['category'] =
            row.reportType.includes('barcode')
              ? 'Barcode Mismatch'
              : row.reportType.includes('account')
              ? 'Reported Account'
              : row.reportType.includes('ai') || row.reportType.includes('scan')
              ? 'Vision AI Log'
              : 'Food Inaccuracy';
          const sev: ReportItem['severity'] =
            row.severity.toLowerCase() === 'high'
              ? 'High'
              : row.severity.toLowerCase() === 'low'
              ? 'Low'
              : 'Medium';
          const st: ReportItem['status'] =
            row.status === 'resolved'
              ? 'Resolved'
              : row.status === 'dismissed'
              ? 'Dismissed'
              : row.status === 'in_progress'
              ? 'Under Review'
              : 'Pending Triage';
          return {
            id: row.id,
            time: formatRelativeTime(row.createdAt),
            category: cat,
            severity: sev,
            entityName: row.targetEntity || 'User Report',
            entityMeta: row.reportType,
            entityIcon: cat === 'Vision AI Log' ? 'psychology' : cat === 'Barcode Mismatch' ? 'barcode_scanner' : 'flag',
            reporter: row.reporterName,
            reason: row.description || 'Submitted via mobile app',
            status: st,
            assigned: 'Admin Queue',
          };
        });
        setReports(mapped);
        if (mapped.length > 0) setSelectedId((prev) => prev || mapped[0].id);
      })
      .catch((err) => {
        if (active) showToast(`Failed to load reports: ${String(err)}`, 'error');
      });
    return () => {
      active = false;
    };
  }, [showToast]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return reports.filter((r) => {
      if (tab === 'Food & Nutrition Inaccuracies' && r.category !== 'Food Inaccuracy') return false;
      if (tab === 'Barcode Mismatch' && r.category !== 'Barcode Mismatch') return false;
      if (tab === 'Account & Abuse Flags' && r.category !== 'Reported Account') return false;
      if (tab === 'Resolved Archive' && r.status !== 'Resolved') return false;
      if (severityFilter !== 'All' && r.severity !== severityFilter) return false;
      if (
        q &&
        !r.id.toLowerCase().includes(q) &&
        !r.entityName.toLowerCase().includes(q) &&
        !r.reporter.toLowerCase().includes(q)
      ) {
        return false;
      }
      return true;
    });
  }, [reports, tab, search, severityFilter]);

  const activeReport = reports.find((r) => r.id === selectedId) ?? filtered[0] ?? reports[0];

  const updateReportStatus = async (id: string, status: ReportItem['status']) => {
    const dbStatus =
      status === 'Resolved'
        ? 'resolved'
        : status === 'Dismissed'
        ? 'dismissed'
        : status === 'Under Review'
        ? 'in_progress'
        : 'pending';
    try {
      await updateLiveReportStatus(id, dbStatus);
      setReports((prev) => prev.map((r) => (r.id === id ? { ...r, status } : r)));
      showToast(`Report ${id.slice(0, 8)} marked as ${status}.`);
    } catch (err) {
      showToast(`Failed to update report: ${String(err)}`, 'error');
    }
  };

  const toggleChecked = (id: string) => {
    setCheckedIds((prev) => (prev.includes(id) ? prev.filter((c) => c !== id) : [...prev, id]));
  };

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full relative max-w-[1600px] mx-auto">
      {/* Header */}
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-space-md mb-space-lg">
        <div>
          <div className="flex items-center gap-space-xs text-on-surface-variant font-body-sm mb-1">
            <span>SEHATI Admin</span>
            <span className="material-symbols-outlined text-[14px]">chevron_right</span>
            <span>User &amp; Safety</span>
            <span className="material-symbols-outlined text-[14px]">chevron_right</span>
            <span className="text-primary font-body-md-medium">Reports Management</span>
          </div>
          <h1 className="font-headline-md text-headline-md text-on-surface">Reports Management</h1>
          <p className="font-body-md text-body-md text-on-surface-variant mt-0.5">
            Triage, investigate, and resolve user-submitted complaints, inaccurate food item flags,
            barcode errors, and reported accounts.
          </p>
        </div>
        <div className="flex items-center gap-space-sm self-start md:self-auto">
          <button
            type="button"
            onClick={() => showToast('Triage queue auto-assignment rules opened.', 'info')}
            className="h-10 px-space-md rounded-xl bg-surface-container-low text-on-surface font-label-md text-label-md hover:bg-surface-container flex items-center gap-space-xs transition-colors shadow-sm cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px] text-outline">tune</span>
            <span>Triage Queue Settings</span>
          </button>
          <button
            type="button"
            onClick={() => {
              const newId = `#REP-2024-${Math.floor(885 + Math.random() * 100)}`;
              setReports((prev) => [
                {
                  id: newId,
                  time: 'Just now',
                  category: 'Food Inaccuracy',
                  severity: 'Medium',
                  entityName: 'Internal QA Audit Item',
                  entityMeta: 'Manual Admin Escalation',
                  entityIcon: 'flag',
                  reporter: 'System Admin',
                  reason: 'Internal nutritional label consistency verification requested.',
                  status: 'Pending Triage',
                  assigned: 'Admin #01',
                },
                ...prev,
              ]);
              setSelectedId(newId);
              setDrawerOpen(true);
              showToast(`Created internal incident ${newId}.`);
            }}
            className="h-10 px-space-md rounded-xl bg-secondary text-on-secondary font-label-md text-label-md hover:bg-secondary/90 flex items-center gap-space-xs transition-colors shadow-sm cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">add_moderator</span>
            <span>+ Create Internal Incident</span>
          </button>
        </div>
      </div>

      {/* KPI Ribbon */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-space-md mb-space-lg">
        <div className="p-space-md rounded-2xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
                Pending Triage
              </span>
              <div className="flex items-baseline gap-2 mt-1">
                <span className="font-metric-display text-metric-display text-on-surface">
                  {reports.filter((r) => r.status === 'Pending Triage').length + 1}
                </span>
                <span className="font-body-md text-on-surface-variant">Reports</span>
              </div>
            </div>
            <span className="px-2.5 py-1 rounded-full bg-error-container text-on-error-container font-label-sm text-label-sm flex items-center gap-1">
              <span className="w-1.5 h-1.5 rounded-full bg-error animate-ping" />
              Immediate Action
            </span>
          </div>
          <div className="mt-4 pt-2 text-on-surface-variant font-body-sm flex items-center gap-1">
            <span className="material-symbols-outlined text-[16px] text-error">timer</span>
            Avg response time: 24 mins
          </div>
        </div>

        <div className="p-space-md rounded-2xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
                In Progress
              </span>
              <div className="flex items-baseline gap-2 mt-1">
                <span className="font-metric-display text-metric-display text-on-surface">8</span>
                <span className="font-body-md text-on-surface-variant">Reports</span>
              </div>
            </div>
            <span className="px-2.5 py-1 rounded-full bg-tertiary-fixed text-on-tertiary-fixed font-label-sm text-label-sm">
              Assigned to Admins
            </span>
          </div>
          <div className="mt-4 pt-2 text-on-surface-variant font-body-sm flex items-center justify-between">
            <span>4 Staff actively reviewing</span>
            <span className="text-tertiary font-medium">Stable</span>
          </div>
        </div>

        <div className="p-space-md rounded-2xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
                Resolved Today
              </span>
              <div className="flex items-baseline gap-2 mt-1">
                <span className="font-metric-display text-metric-display text-on-surface">24</span>
                <span className="font-body-md text-on-surface-variant">Reports</span>
              </div>
            </div>
            <span className="px-2.5 py-1 rounded-full bg-primary-fixed text-on-primary-fixed-variant font-label-sm text-label-sm">
              +14% speed
            </span>
          </div>
          <div className="mt-4 pt-2 text-on-surface-variant font-body-sm flex items-center justify-between">
            <span>100% verified DB patches</span>
            <span className="text-primary font-medium">Optimal</span>
          </div>
        </div>

        <div className="p-space-md rounded-2xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
                Flagged Items (30d)
              </span>
              <div className="flex items-baseline gap-2 mt-1">
                <span className="font-metric-display text-metric-display text-on-surface">182</span>
                <span className="font-body-md text-on-surface-variant">Reports</span>
              </div>
            </div>
            <span className="px-2.5 py-1 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-label-sm">
              94% satisfaction
            </span>
          </div>
          <div className="mt-4 pt-2 text-on-surface-variant font-body-sm flex items-center justify-between">
            <span>128 foods revised</span>
            <span className="font-medium">Audited</span>
          </div>
        </div>
      </div>

      {/* Category Tabs & Filters */}
      <div className="bg-surface-container-lowest rounded-2xl shadow-sm border border-[#E2E8F0]/80 p-space-md mb-space-md">
        <div className="flex items-center gap-2 overflow-x-auto pb-space-sm mb-space-md">
          {[
            'All Reports',
            'Food & Nutrition Inaccuracies',
            'Barcode Mismatch',
            'Account & Abuse Flags',
            'Resolved Archive',
          ].map((t) => (
            <button
              key={t}
              type="button"
              onClick={() => setTab(t)}
              className={`px-4 py-2 rounded-xl font-label-md text-label-md whitespace-nowrap transition-colors cursor-pointer ${
                tab === t
                  ? 'bg-primary text-on-primary shadow-sm'
                  : 'bg-surface-container text-on-surface-variant hover:text-on-surface'
              }`}
            >
              {t}
            </button>
          ))}
        </div>

        <div className="flex flex-col xl:flex-row items-stretch xl:items-center justify-between gap-space-sm">
          <div className="relative flex-1 max-w-xl">
            <span className="material-symbols-outlined absolute left-3.5 top-1/2 -translate-y-1/2 text-outline text-[20px]">
              search
            </span>
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full h-11 pl-11 pr-4 bg-surface-container-low rounded-xl font-body-md text-body-md text-on-surface placeholder:text-outline focus:outline-none focus:ring-2 focus:ring-primary shadow-inner"
              placeholder="Search by report ID, food name, or user..."
              type="text"
            />
          </div>
          <div className="flex items-center gap-space-xs">
            <select
              value={severityFilter}
              onChange={(e) => setSeverityFilter(e.target.value)}
              className="h-11 px-3 bg-surface-container-low text-on-surface rounded-xl font-body-md cursor-pointer focus:outline-none"
            >
              <option value="All">Severity: All</option>
              <option value="High">High</option>
              <option value="Medium">Medium</option>
              <option value="Low">Low</option>
            </select>
            <button
              type="button"
              onClick={() => {
                setSearch('');
                setSeverityFilter('All');
                setTab('All Reports');
              }}
              className="h-11 w-11 rounded-xl bg-surface-container-low text-on-surface-variant hover:text-on-surface flex items-center justify-center cursor-pointer"
              title="Clear filters"
            >
              <span className="material-symbols-outlined text-[20px]">filter_alt_off</span>
            </button>
          </div>
        </div>
      </div>

      {/* Dual Panel: Table + Resolution Flyout */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-space-md items-start">
        <div
          className={`${
            drawerOpen ? 'lg:col-span-8' : 'lg:col-span-12'
          } flex flex-col bg-surface-container-lowest rounded-2xl shadow-sm border border-[#E2E8F0]/80 overflow-hidden`}
        >
          <div className="flex flex-wrap items-center gap-space-sm px-4 py-3 border-b border-[#E2E8F0]/80 bg-surface-container-low/50">
            <label className="flex items-center gap-2 font-label-sm text-label-sm text-on-surface cursor-pointer">
              <input
                type="checkbox"
                className="w-4 h-4 accent-primary cursor-pointer"
                aria-label="Select all visible reports"
                checked={filtered.length > 0 && filtered.every((r) => checkedIds.includes(r.id))}
                onChange={(e) => setCheckedIds(e.target.checked ? filtered.map((r) => r.id) : [])}
              />
              <span>Select All Visible ({filtered.length})</span>
            </label>
            <span className="text-outline font-body-sm text-[12px]">
              | {checkedIds.length} item{checkedIds.length === 1 ? '' : 's'} selected
            </span>
            <div className="flex items-center gap-2 ml-auto">
              <button
                type="button"
                disabled={checkedIds.length === 0}
                onClick={() => {
                  showToast(`Assigned ${checkedIds.length} report(s) to Admin #01.`);
                  setCheckedIds([]);
                }}
                className="h-9 px-3 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-sm text-label-sm flex items-center gap-1.5 hover:bg-surface-container-high transition-colors disabled:opacity-40 disabled:cursor-not-allowed cursor-pointer"
              >
                <span className="material-symbols-outlined text-[16px]">assign_later</span>
                <span>Assign Admin</span>
              </button>
              <button
                type="button"
                disabled={checkedIds.length === 0}
                onClick={() => {
                  setReports((prev) =>
                    prev.map((r) =>
                      checkedIds.includes(r.id) ? { ...r, status: 'Dismissed' } : r
                    )
                  );
                  showToast(`Dismissed ${checkedIds.length} report(s).`, 'warning');
                  setCheckedIds([]);
                }}
                className="h-9 px-3 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-sm text-label-sm flex items-center gap-1.5 hover:bg-surface-container-high transition-colors disabled:opacity-40 disabled:cursor-not-allowed cursor-pointer"
              >
                <span className="material-symbols-outlined text-[16px]">quiz</span>
                <span>Bulk Dismiss</span>
              </button>
            </div>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-surface-container/60 text-outline uppercase font-label-sm text-[11px] tracking-wider">
                  <th className="py-3 px-4 w-10" />
                  <th className="py-3 px-4">Report ID / Time</th>
                  <th className="py-3 px-3">Category &amp; Severity</th>
                  <th className="py-3 px-3">Flagged Entity</th>
                  <th className="py-3 px-3">Reported By &amp; Reason</th>
                  <th className="py-3 px-3">Status</th>
                  <th className="py-3 px-3">Assigned</th>
                  <th className="py-3 pr-4 pl-2 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="text-on-surface font-body-md text-body-md divide-y divide-surface-container">
                {filtered.map((r) => (
                  <tr
                    key={r.id}
                    onClick={() => {
                      setSelectedId(r.id);
                      setDrawerOpen(true);
                    }}
                    className={`cursor-pointer transition-colors ${
                      selectedId === r.id ? 'bg-primary/5' : 'hover:bg-surface-container-low'
                    }`}
                  >
                    <td className="py-3.5 px-4" onClick={(e) => e.stopPropagation()}>
                      <input
                        type="checkbox"
                        className="w-4 h-4 accent-primary cursor-pointer"
                        aria-label={`Select ${r.id}`}
                        checked={checkedIds.includes(r.id)}
                        onChange={() => toggleChecked(r.id)}
                      />
                    </td>
                    <td className="py-3.5 px-4 whitespace-nowrap">
                      <span className="font-title-sm text-primary font-semibold block">{r.id}</span>
                      <span className="text-outline font-body-sm text-[11px]">{r.time}</span>
                    </td>
                    <td className="py-3.5 px-3 whitespace-nowrap">
                      <div className="flex flex-col gap-1 items-start">
                        <span className="px-2 py-0.5 rounded-md bg-surface-container text-on-surface font-label-sm text-[11px]">
                          {r.category}
                        </span>
                        <span
                          className={`px-2 py-0.5 rounded-full font-label-sm text-[10px] font-semibold ${
                            r.severity === 'High'
                              ? 'bg-error-container text-on-error-container'
                              : r.severity === 'Medium'
                              ? 'bg-secondary-container text-on-secondary-container'
                              : 'bg-surface-container-highest text-on-surface-variant'
                          }`}
                        >
                          {r.severity}
                        </span>
                      </div>
                    </td>
                    <td className="py-3.5 px-3 min-w-[180px]">
                      <div className="flex items-center gap-2">
                        <div className="w-9 h-9 rounded-xl bg-surface-container flex items-center justify-center shrink-0">
                          <span className="material-symbols-outlined text-primary text-[20px]">
                            {r.entityIcon}
                          </span>
                        </div>
                        <div className="min-w-0">
                          <span className="font-body-md-medium text-on-surface block truncate">
                            {r.entityName}
                          </span>
                          <span className="text-on-surface-variant font-body-sm text-[11px] block truncate">
                            {r.entityMeta}
                          </span>
                        </div>
                      </div>
                    </td>
                    <td className="py-3.5 px-3 max-w-[220px]">
                      <span className="font-body-md-medium text-on-surface block truncate">
                        {r.reporter}
                      </span>
                      <span className="text-on-surface-variant font-body-sm text-[12px] line-clamp-2">
                        {r.reason}
                      </span>
                    </td>
                    <td className="py-3.5 px-3 whitespace-nowrap">
                      <span
                        className={`px-2.5 py-1 rounded-full font-label-sm text-[11px] font-medium inline-flex items-center gap-1 ${
                          r.status === 'Pending Triage'
                            ? 'bg-error-container text-on-error-container'
                            : r.status === 'Under Review'
                            ? 'bg-tertiary-fixed text-on-tertiary-fixed'
                            : r.status === 'Resolved'
                            ? 'bg-primary-fixed text-on-primary-fixed-variant'
                            : 'bg-surface-container text-outline'
                        }`}
                      >
                        {r.status}
                      </span>
                    </td>
                    <td className="py-3.5 px-3 whitespace-nowrap font-body-sm text-on-surface">
                      {r.assigned}
                    </td>
                    <td
                      className="py-3.5 pr-4 pl-2 text-right whitespace-nowrap"
                      onClick={(e) => e.stopPropagation()}
                    >
                      <button
                        type="button"
                        onClick={() => {
                          setSelectedId(r.id);
                          setDrawerOpen(true);
                        }}
                        className="h-8 px-2.5 rounded-lg bg-primary text-on-primary font-label-sm text-label-sm hover:bg-primary-container cursor-pointer"
                      >
                        Triage
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <div className="px-space-md py-3 flex flex-wrap items-center justify-between gap-space-md border-t border-[#E2E8F0]/80 bg-surface-container-low/50">
            <span className="font-body-sm text-body-sm text-on-surface-variant">
              Showing <span className="font-semibold text-on-surface">1 to {filtered.length}</span> of{' '}
              <span className="font-semibold text-on-surface">35</span> open reports
            </span>
            <div className="flex items-center gap-1">
              <button
                type="button"
                className="w-8 h-8 rounded-lg bg-primary text-on-primary font-label-sm font-semibold cursor-pointer"
              >
                1
              </button>
              <button
                type="button"
                onClick={() => showToast('Loaded page 2 of reports queue (Sample)', 'info')}
                className="w-8 h-8 rounded-lg text-on-surface hover:bg-surface-container-high font-label-sm cursor-pointer"
              >
                2
              </button>
              <button
                type="button"
                onClick={() => showToast('Loaded page 3 of reports queue (Sample)', 'info')}
                className="w-8 h-8 rounded-lg text-on-surface hover:bg-surface-container-high font-label-sm cursor-pointer"
              >
                3
              </button>
            </div>
          </div>
        </div>

        {/* Right Resolution Detail Flyout */}
        {drawerOpen && activeReport && (
          <div className="lg:col-span-4 bg-surface-container-lowest rounded-2xl shadow-md border border-[#E2E8F0] p-space-md flex flex-col gap-space-md sticky top-20">
            <div className="flex items-start justify-between pb-space-xs">
              <div className="flex flex-col">
                <div className="flex items-center gap-2 mb-1">
                  <span className="px-2 py-0.5 rounded-full bg-error-container text-on-error-container font-label-sm text-[10px] font-semibold">
                    {activeReport.severity} Severity
                  </span>
                  <span className="text-outline font-body-sm text-[11px]">{activeReport.id}</span>
                </div>
                <h2 className="font-title-md text-title-md text-on-surface font-semibold leading-tight">
                  Resolve Discrepancy
                </h2>
                <span className="text-on-surface-variant font-body-sm text-body-sm">
                  {activeReport.entityName}
                </span>
              </div>
              <button
                type="button"
                onClick={() => setDrawerOpen(false)}
                className="p-1 rounded-lg text-outline hover:text-on-surface hover:bg-surface-container cursor-pointer"
              >
                <span className="material-symbols-outlined text-[20px]">close</span>
              </button>
            </div>

            <div className="p-space-sm rounded-xl bg-surface-container-low flex items-center justify-between">
              <div className="flex items-center gap-2.5">
                <div className="w-8 h-8 rounded-full bg-secondary-container text-on-secondary-container font-label-md flex items-center justify-center font-bold">
                  {activeReport.reporter
                    .split(' ')
                    .map((n) => n[0])
                    .join('')
                    .slice(0, 2)}
                </div>
                <div className="flex flex-col">
                  <span className="font-body-md-medium text-on-surface">
                    {activeReport.reporter}
                  </span>
                  <span className="text-on-surface-variant font-body-sm text-[11px]">
                    {activeReport.category} • {activeReport.time}
                  </span>
                </div>
              </div>
              <button
                type="button"
                onClick={() => navigate('/admin/users')}
                className="text-primary hover:underline font-label-sm text-[11px] flex items-center gap-0.5 cursor-pointer"
              >
                <span>Profile</span>
                <span className="material-symbols-outlined text-[14px]">open_in_new</span>
              </button>
            </div>

            {activeReport.dbSpec && activeReport.userEvidence ? (
              <div className="flex flex-col gap-2">
                <div className="flex items-center justify-between">
                  <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
                    Database vs Reported Spec
                  </span>
                  <span className="text-[11px] font-label-sm text-error bg-error-container/50 px-2 py-0.5 rounded-full">
                    {activeReport.userEvidence.delta}
                  </span>
                </div>
                <div className="grid grid-cols-2 gap-2">
                  <div className="p-3 rounded-xl bg-surface-container-low flex flex-col gap-1.5">
                    <span className="text-on-surface-variant font-label-sm text-[11px]">
                      Current Database
                    </span>
                    <span className="text-2xl font-metric-display text-on-surface">
                      {activeReport.dbSpec.kcal}{' '}
                      <span className="text-sm font-normal text-outline">kcal</span>
                    </span>
                    <span className="text-on-surface-variant font-body-sm text-[12px]">
                      Sugar: <strong className="text-on-surface">{activeReport.dbSpec.sugar}</strong>
                    </span>
                    <span className="text-on-surface-variant font-body-sm text-[12px]">
                      Carbs: <strong className="text-on-surface">{activeReport.dbSpec.carbs}</strong>
                    </span>
                    <span className="text-on-surface-variant font-body-sm text-[12px]">
                      Protein: <strong className="text-on-surface">{activeReport.dbSpec.protein}</strong>
                    </span>
                  </div>
                  <div className="p-3 rounded-xl bg-primary-fixed/20 flex flex-col gap-1.5">
                    <span className="text-primary font-label-sm text-[11px] font-semibold">
                      User Evidence
                    </span>
                    <span className="text-2xl font-metric-display text-error">
                      {activeReport.userEvidence.kcal}{' '}
                      <span className="text-sm font-normal text-on-surface-variant">kcal</span>
                    </span>
                    <span className="text-error font-body-md-medium text-[12px]">
                      Sugar: <strong>{activeReport.userEvidence.sugar}</strong>
                    </span>
                    <span className="text-on-surface font-body-sm text-[12px]">
                      Carbs: <strong>{activeReport.userEvidence.carbs}</strong>
                    </span>
                    <span className="text-on-surface font-body-sm text-[12px]">
                      Protein: <strong>{activeReport.userEvidence.protein}</strong>
                    </span>
                  </div>
                </div>
              </div>
            ) : (
              <div className="p-3 rounded-xl bg-surface-container-low font-body-sm text-on-surface-variant">
                {activeReport.reason}
              </div>
            )}

            {activeReport.evidenceImg && (
              <div className="flex flex-col gap-1.5">
                <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
                  Attached Packaging Photo
                </span>
                <div className="relative w-full h-36 rounded-xl overflow-hidden bg-surface-container">
                  <SmartImage
                    src={activeReport.evidenceImg}
                    alt="Packaging Nutrition Label"
                    className="w-full h-full object-cover"
                  />
                  <div className="absolute inset-0 bg-gradient-to-t from-inverse-surface/80 via-transparent to-transparent flex items-end p-2.5">
                    <span className="text-inverse-on-surface text-[11px] font-label-sm">
                      User Scan OCR: 98% Match • Batch #LOT-992
                    </span>
                  </div>
                </div>
              </div>
            )}

            <div className="flex flex-col gap-2 pt-space-xs">
              <button
                type="button"
                onClick={() => updateReportStatus(activeReport.id, 'Resolved')}
                className="w-full h-11 px-space-md rounded-xl bg-primary text-on-primary font-label-md text-label-md hover:bg-primary/90 flex items-center justify-center gap-2 shadow-sm cursor-pointer"
              >
                <span className="material-symbols-outlined text-[18px]">check_circle</span>
                <span>Resolve Report</span>
              </button>
              <div className="grid grid-cols-2 gap-2">
                <button
                  type="button"
                  onClick={() => updateReportStatus(activeReport.id, 'Under Review')}
                  className="h-10 px-2 rounded-xl bg-tertiary-fixed text-on-tertiary-fixed font-label-sm text-label-sm hover:bg-surface-container-high flex items-center justify-center gap-1 cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[16px]">pending_actions</span>
                  <span>In Progress</span>
                </button>
                <button
                  type="button"
                  onClick={() => updateReportStatus(activeReport.id, 'Dismissed')}
                  className="h-10 px-2 rounded-xl bg-surface-container text-error hover:bg-error-container font-label-sm text-label-sm flex items-center justify-center gap-1 cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[16px]">cancel</span>
                  <span>Dismiss</span>
                </button>
              </div>
              <button
                type="button"
                onClick={() => navigate('/admin/users')}
                className="w-full h-9 px-space-md rounded-xl bg-surface-container-low text-on-surface-variant hover:bg-surface-container font-label-sm text-label-sm flex items-center justify-center gap-1.5 cursor-pointer"
              >
                <span className="material-symbols-outlined text-[16px]">manage_accounts</span>
                <span>Review Account</span>
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
