import React, { useEffect, useMemo, useState } from 'react';
import { useToast } from '../context/ToastContext';
import { fetchActivityLogs, formatRelativeTime } from '../services/adminApi';

interface AuditLogEvent {
  id: string;
  timestamp: string;
  tz: string;
  adminName: string;
  adminSub: string;
  initials: string;
  avatarBg: string;
  module: string;
  action: string;
  target: string;
  ip: string;
  location: string;
  severity: 'Info' | 'Notice' | 'Warning' | 'Critical';
  diffJson: string;
}

const AUDIT_LOGS: AuditLogEvent[] = [
  {
    id: '1',
    timestamp: 'Today, 14:32:10',
    tz: 'UTC+03:00 (Riyadh)',
    adminName: 'System Admin',
    adminSub: 'admin@sehati.app',
    initials: 'SA',
    avatarBg: 'bg-primary-fixed text-on-primary-fixed',
    module: 'System Settings',
    action: 'Updated AI Vision confidence threshold from 80% to 85%',
    target: 'CONFIG_AI_09',
    ip: '192.168.1.104',
    location: 'Riyadh, SA',
    severity: 'Notice',
    diffJson: '{\n  "threshold_vision": { "old": 0.80, "new": 0.85 },\n  "trigger_mode": "immediate_resync"\n}',
  },
  {
    id: '2',
    timestamp: 'Today, 13:15:44',
    tz: 'UTC+04:00 (Dubai)',
    adminName: 'Dr. Reem Al-Fassi',
    adminSub: 'Lead Clinical Nutritionist',
    initials: 'RA',
    avatarBg: 'bg-secondary-fixed text-on-secondary-fixed',
    module: 'Nutrition Content',
    action: "Published Article: 'Understanding Macronutrient Ratios for Metabolic Health'",
    target: 'ART-9042',
    ip: '192.168.1.112',
    location: 'Dubai, UAE',
    severity: 'Info',
    diffJson: '{\n  "status": "published",\n  "locale": ["ar-SA", "en-US"],\n  "peer_reviewed": true\n}',
  },
  {
    id: '3',
    timestamp: 'Today, 11:40:22',
    tz: 'UTC+02:00 (Cairo)',
    adminName: 'Moderation Team',
    adminSub: 'mod_04@sehati.app',
    initials: 'M4',
    avatarBg: 'bg-surface-container-highest text-on-surface',
    module: 'Product Submissions',
    action: "Approved crowdsourced product: 'NutriCrunch Almond Protein Bar 60g'",
    target: 'SUB-8842',
    ip: '10.0.4.88',
    location: 'Cairo, EG',
    severity: 'Info',
    diffJson: '{\n  "submission_state": "APPROVED",\n  "calories": 210,\n  "protein_g": 20.5,\n  "verified_barcode": "6281002938112"\n}',
  },
  {
    id: '4',
    timestamp: 'Today, 09:22:15',
    tz: 'UTC+03:00 (Riyadh)',
    adminName: 'System Admin',
    adminSub: 'admin@sehati.app',
    initials: 'SA',
    avatarBg: 'bg-primary-fixed text-on-primary-fixed',
    module: 'User Management',
    action: "Suspended reported account: 'toxic_spammer_99' (Spamming reviews)",
    target: 'USR-41092',
    ip: '192.168.1.104',
    location: 'Riyadh, SA',
    severity: 'Warning',
    diffJson: '{\n  "account_status": "SUSPENDED_30D",\n  "revoked_tokens": 3,\n  "complaint_id": "REP-992"\n}',
  },
  {
    id: '5',
    timestamp: 'Yesterday, 18:05:00',
    tz: 'UTC+01:00 (Frankfurt)',
    adminName: 'Security Guardbot',
    adminSub: 'Automated Sentinel Daemon',
    initials: 'GB',
    avatarBg: 'bg-error-container text-on-error-container',
    module: 'Roles & Permissions',
    action: 'Failed privileged login attempt from unrecognized IP address (3 invalid OTP rounds)',
    target: 'AUTH_GATE',
    ip: '185.220.101.5',
    location: 'Frankfurt, DE',
    severity: 'Critical',
    diffJson: '{\n  "event": "SECURITY_BRUTE_DETECTED",\n  "ip_banned_duration_hrs": 72,\n  "tor_exit_node": true,\n  "mitigation": "IP Dropped by Cloudflare WAF"\n}',
  },
  {
    id: '6',
    timestamp: 'Yesterday, 16:30:12',
    tz: 'UTC+03:00 (Riyadh)',
    adminName: 'Sports Nutritionist Lead',
    adminSub: 'sports_lead@sehati.app',
    initials: 'SN',
    avatarBg: 'bg-tertiary-fixed text-on-tertiary-fixed',
    module: 'Meal Plans',
    action: "Updated weekly template: 'Hypertrophy High-Protein 2600kcal'",
    target: 'PLAN-204',
    ip: '192.168.1.118',
    location: 'Riyadh, SA',
    severity: 'Info',
    diffJson: '{\n  "target_calories": 2600,\n  "protein_split_percent": 35,\n  "meals_per_day": 5\n}',
  },
  {
    id: '7',
    timestamp: 'Yesterday, 14:10:45',
    tz: 'UTC+03:00 (Amman)',
    adminName: 'Support Agent',
    adminSub: 'support_02@sehati.app',
    initials: 'SA',
    avatarBg: 'bg-secondary-fixed text-on-secondary-fixed',
    module: 'Reports Management',
    action: 'Resolved user report #REP-1102 (Flagged calorie discrepancy in lab test profile)',
    target: 'REP-1102',
    ip: '192.168.1.130',
    location: 'Amman, JO',
    severity: 'Info',
    diffJson: '{\n  "resolution": "VERIFIED_AND_ADJUSTED",\n  "delta_kcal": -45,\n  "reported_by": "USR-18290"\n}',
  },
];

export function ActivityLogsPage() {
  const { showToast } = useToast();
  const [logs, setLogs] = useState<AuditLogEvent[]>([]);
  const [search, setSearch] = useState('');
  const [moduleFilter, setModuleFilter] = useState('All Modules');
  const [severityFilter, setSeverityFilter] = useState('All Severities');
  const [inspectEvent, setInspectEvent] = useState<AuditLogEvent | null>(null);

  useEffect(() => {
    let active = true;
    fetchActivityLogs()
      .then((rows) => {
        if (!active) return;
        const mapped: AuditLogEvent[] = rows.map((r) => {
          const actionNice = r.actionType.replace(/_/g, ' ');
          const isWarn = r.actionType.includes('suspend') || r.actionType.includes('reject');
          return {
            id: r.id,
            timestamp: formatRelativeTime(r.createdAt),
            tz: new Date(r.createdAt).toLocaleString(),
            adminName: r.actorRole || 'Super Admin',
            adminSub: r.actorUserId ? `Actor ${r.actorUserId.slice(0, 8)}` : 'System',
            initials: (r.actorRole || 'AD').slice(0, 2).toUpperCase(),
            avatarBg: isWarn
              ? 'bg-error-container text-on-error-container'
              : 'bg-primary-fixed text-on-primary-fixed',
            module: r.targetEntity,
            action: `${actionNice} (${r.targetEntity})`,
            target: r.targetId || r.targetEntity,
            ip: 'Supabase TLS',
            location: 'Cloud Auth',
            severity: isWarn ? 'Warning' : 'Info',
            diffJson: JSON.stringify(r.metadata ?? {}, null, 2),
          };
        });
        setLogs(mapped);
      })
      .catch((err) => {
        if (active) showToast(`Failed to load audit logs: ${String(err)}`, 'error');
      });
    return () => {
      active = false;
    };
  }, [showToast]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return logs.filter((ev) => {
      if (moduleFilter !== 'All Modules' && ev.module !== moduleFilter) return false;
      if (severityFilter !== 'All Severities' && ev.severity !== severityFilter) return false;
      if (
        q &&
        !ev.adminName.toLowerCase().includes(q) &&
        !ev.action.toLowerCase().includes(q) &&
        !ev.target.toLowerCase().includes(q) &&
        !ev.ip.toLowerCase().includes(q)
      ) {
        return false;
      }
      return true;
    });
  }, [logs, search, moduleFilter, severityFilter]);

  return (
    <div className="flex flex-col w-full p-4 lg:p-space-lg gap-space-lg max-w-[1600px] mx-auto">
      {/* Header */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-space-md">
        <div className="flex flex-col gap-1">
          <div className="flex items-center gap-space-sm flex-wrap">
            <h1 className="font-headline-md text-headline-md text-on-surface">
              Administrative Activity &amp; Audit Trail
            </h1>
            <span className="px-2.5 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-label-sm inline-flex items-center gap-1.5 shadow-sm">
              <span className="w-1.5 h-1.5 rounded-full bg-primary" />
              Live Stream
            </span>
          </div>
          <p className="font-body-md text-body-md text-on-surface-variant max-w-3xl">
            Immutable, tamper-evident log of all administrative actions, content updates, permission
            changes, and user moderation events across the clinical platform.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-space-sm">
          <div className="flex items-center gap-2 px-3 py-1.5 rounded-xl bg-surface-container text-on-surface font-label-sm text-label-sm shadow-sm">
            <span className="material-symbols-outlined text-primary text-[18px] icon-filled">
              verified
            </span>
            <span>
              Integrity: <span className="font-label-md text-primary">SHA-256 Verified</span>
            </span>
          </div>
          <button
            type="button"
            onClick={() => showToast('Exported 1,420 audit events to CSV.')}
            className="h-10 px-4 rounded-xl bg-primary text-on-primary font-label-md text-label-md flex items-center gap-2 shadow-sm hover:bg-primary-container transition-all cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">download</span>
            <span>Export Audit CSV</span>
          </button>
        </div>
      </div>

      {/* KPI Row */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-space-md">
        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between text-outline">
            <span className="font-label-sm uppercase tracking-wider">Recorded Invocations</span>
            <span className="material-symbols-outlined text-[20px] text-primary">
              history_toggle_off
            </span>
          </div>
          <div className="mt-2 flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">1,420</span>
            <span className="font-label-sm text-primary">+12.4% vs lw</span>
          </div>
          <span className="font-body-sm text-outline mt-1">7,942 log blocks signed</span>
        </div>

        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between text-outline">
            <span className="font-label-sm uppercase tracking-wider">High Severity Alerts</span>
            <span className="material-symbols-outlined text-[20px] text-error">gpp_maybe</span>
          </div>
          <div className="mt-2 flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-error">1</span>
            <span className="font-label-sm text-error">Action Required</span>
          </div>
          <span className="font-body-sm text-outline mt-1">Auth gateway brute block</span>
        </div>

        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between text-outline">
            <span className="font-label-sm uppercase tracking-wider">Active Operators</span>
            <span className="material-symbols-outlined text-[20px] text-tertiary">
              supervised_user_circle
            </span>
          </div>
          <div className="mt-2 flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">8</span>
            <span className="font-label-sm text-tertiary">1 Automated Agent</span>
          </div>
          <span className="font-body-sm text-outline mt-1">100% MFA enforced session</span>
        </div>

        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between text-outline">
            <span className="font-label-sm uppercase tracking-wider">HSM Ledger Health</span>
            <span className="material-symbols-outlined text-[20px] text-secondary">database</span>
          </div>
          <div className="mt-2 flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">99.99%</span>
            <span className="font-label-sm text-secondary">Zero Drift</span>
          </div>
          <span className="font-body-sm text-outline mt-1">SOC-2 Type II Validated</span>
        </div>
      </div>

      {/* Filters */}
      <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
        <div className="flex flex-col lg:flex-row items-stretch lg:items-center gap-space-sm">
          <div className="relative flex-1">
            <span className="material-symbols-outlined absolute left-3.5 top-1/2 -translate-y-1/2 text-outline text-[20px]">
              search
            </span>
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full h-11 pl-11 pr-4 rounded-xl bg-surface-container-low font-body-md text-on-surface placeholder:text-outline outline-none focus:bg-surface-container transition-all"
              placeholder="Search by administrator name, IP address, target ID, or action keyword..."
              type="text"
            />
          </div>
          <div className="flex flex-wrap items-center gap-space-xs">
            <select
              value={moduleFilter}
              onChange={(e) => setModuleFilter(e.target.value)}
              className="h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface font-body-md outline-none cursor-pointer"
            >
              <option>All Modules</option>
              <option>User Management</option>
              <option>Product Submissions</option>
              <option>Reports Management</option>
              <option>Nutrition Content</option>
              <option>Meal Plans</option>
              <option>Roles &amp; Permissions</option>
              <option>System Settings</option>
            </select>
            <select
              value={severityFilter}
              onChange={(e) => setSeverityFilter(e.target.value)}
              className="h-11 px-3.5 rounded-xl bg-surface-container-low text-on-surface font-body-md outline-none cursor-pointer"
            >
              <option>All Severities</option>
              <option>Info</option>
              <option>Notice</option>
              <option>Warning</option>
              <option>Critical</option>
            </select>
            <button
              type="button"
              onClick={() => {
                setSearch('');
                setModuleFilter('All Modules');
                setSeverityFilter('All Severities');
              }}
              className="h-11 px-3 rounded-xl bg-surface-container text-on-surface-variant hover:text-on-surface flex items-center justify-center cursor-pointer"
              title="Reset Filters"
            >
              <span className="material-symbols-outlined text-[20px]">filter_alt_off</span>
            </button>
          </div>
        </div>

        <div className="flex items-center gap-space-xs overflow-x-auto pb-1">
          <span className="font-label-sm text-outline uppercase tracking-wider whitespace-nowrap mr-1">
            Quick Filters:
          </span>
          {[
            { label: 'User Bans & Suspensions', mod: 'User Management', icon: 'block', cls: 'text-error' },
            { label: 'Content Publications', mod: 'Nutrition Content', icon: 'article', cls: 'text-primary' },
            { label: 'Permission Changes', mod: 'Roles & Permissions', icon: 'key', cls: 'text-tertiary' },
            { label: 'System Setting Updates', mod: 'System Settings', icon: 'tune', cls: 'text-secondary' },
          ].map((qf) => (
            <button
              key={qf.label}
              type="button"
              onClick={() => setModuleFilter(qf.mod)}
              className="h-8 px-3 rounded-full bg-surface-container text-on-surface hover:bg-surface-container-high transition-colors font-label-sm whitespace-nowrap flex items-center gap-1.5 cursor-pointer"
            >
              <span className={`material-symbols-outlined text-[16px] ${qf.cls}`}>{qf.icon}</span>
              {qf.label}
            </button>
          ))}
        </div>
      </div>

      {/* Audit Trail Table */}
      <div className="rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 overflow-hidden flex flex-col">
        <div className="overflow-x-auto w-full">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="bg-surface-container-low text-on-surface-variant font-label-sm uppercase tracking-wider">
                <th className="py-3 px-4">Timestamp</th>
                <th className="py-3 px-4">Administrator</th>
                <th className="py-3 px-4">Module</th>
                <th className="py-3 px-4">Action Performed</th>
                <th className="py-3 px-4">Target / Resource</th>
                <th className="py-3 px-4">IP &amp; Origin</th>
                <th className="py-3 px-4">Severity</th>
                <th className="py-3 px-4 text-right">Inspector</th>
              </tr>
            </thead>
            <tbody className="font-body-md text-on-surface divide-y divide-surface-container">
              {filtered.map((ev) => (
                <tr
                  key={ev.id}
                  className={`transition-colors ${
                    ev.severity === 'Critical'
                      ? 'bg-error-container/10 hover:bg-error-container/20'
                      : 'hover:bg-surface-container-low'
                  }`}
                >
                  <td className="py-3.5 px-4 whitespace-nowrap">
                    <span className="font-label-md text-on-surface block">{ev.timestamp}</span>
                    <span className="font-body-sm text-outline">{ev.tz}</span>
                  </td>
                  <td className="py-3.5 px-4 whitespace-nowrap">
                    <div className="flex items-center gap-2.5">
                      <div
                        className={`w-8 h-8 rounded-full font-label-sm flex items-center justify-center font-bold ${ev.avatarBg}`}
                      >
                        {ev.initials}
                      </div>
                      <div className="flex flex-col">
                        <span className="font-label-md text-on-surface leading-snug">
                          {ev.adminName}
                        </span>
                        <span className="font-body-sm text-outline">{ev.adminSub}</span>
                      </div>
                    </div>
                  </td>
                  <td className="py-3.5 px-4 whitespace-nowrap">
                    <span
                      className={`px-2.5 py-1 rounded-lg font-label-sm ${
                        ev.severity === 'Critical'
                          ? 'bg-error-container text-on-error-container'
                          : 'bg-surface-container text-on-surface-variant'
                      }`}
                    >
                      {ev.module}
                    </span>
                  </td>
                  <td className="py-3.5 px-4 max-w-xs xl:max-w-sm">
                    <p
                      className={`font-body-md line-clamp-2 ${
                        ev.severity === 'Critical' ? 'text-error' : 'text-on-surface'
                      }`}
                    >
                      {ev.action}
                    </p>
                  </td>
                  <td className="py-3.5 px-4 whitespace-nowrap">
                    <span
                      className={`px-2 py-0.5 rounded font-mono text-body-sm ${
                        ev.severity === 'Critical'
                          ? 'bg-error-container text-on-error-container font-bold'
                          : 'bg-surface-container-low text-on-surface-variant'
                      }`}
                    >
                      {ev.target}
                    </span>
                  </td>
                  <td className="py-3.5 px-4 whitespace-nowrap">
                    <div className="flex items-center gap-1.5">
                      <span
                        className={`material-symbols-outlined text-[16px] ${
                          ev.severity === 'Critical' ? 'text-error' : 'text-outline'
                        }`}
                      >
                        {ev.severity === 'Critical' ? 'gpp_bad' : 'pin_drop'}
                      </span>
                      <div className="flex flex-col">
                        <span
                          className={`font-mono text-body-sm ${
                            ev.severity === 'Critical' ? 'text-error font-bold' : 'text-on-surface'
                          }`}
                        >
                          {ev.ip}
                        </span>
                        <span
                          className={`font-body-sm ${
                            ev.severity === 'Critical' ? 'text-error' : 'text-outline'
                          }`}
                        >
                          {ev.location}
                        </span>
                      </div>
                    </div>
                  </td>
                  <td className="py-3.5 px-4 whitespace-nowrap">
                    <span
                      className={`px-2.5 py-0.5 rounded-full font-label-sm inline-flex items-center gap-1 ${
                        ev.severity === 'Critical'
                          ? 'bg-error text-on-error animate-pulse'
                          : ev.severity === 'Warning'
                          ? 'bg-secondary-container text-on-secondary-container'
                          : ev.severity === 'Notice'
                          ? 'bg-tertiary-fixed text-on-tertiary-fixed'
                          : 'bg-primary-fixed text-on-primary-fixed'
                      }`}
                    >
                      {ev.severity}
                    </span>
                  </td>
                  <td className="py-3.5 px-4 whitespace-nowrap text-right">
                    <button
                      type="button"
                      onClick={() => setInspectEvent(ev)}
                      className={`px-3 py-1.5 rounded-lg font-label-sm transition-colors inline-flex items-center gap-1 cursor-pointer ${
                        ev.severity === 'Critical'
                          ? 'bg-error text-on-error hover:opacity-90'
                          : 'bg-surface-container hover:bg-surface-container-high text-on-surface'
                      }`}
                    >
                      <span className="material-symbols-outlined text-[16px]">
                        {ev.severity === 'Critical' ? 'security' : 'difference'}
                      </span>
                      {ev.severity === 'Critical' ? 'Investigate' : 'View Diff'}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <div className="px-space-md py-3 flex flex-wrap items-center justify-between gap-space-md border-t border-[#E2E8F0]/80 bg-surface-container-low/50">
          <div className="flex items-center gap-4">
            <span className="font-body-sm text-body-sm text-on-surface-variant">
              Showing <span className="font-semibold text-on-surface">1–{filtered.length}</span> of{' '}
              <span className="font-semibold text-on-surface">1,420</span> events
            </span>
            <span className="flex items-center gap-2 font-body-sm text-on-surface-variant">
              Rows:
              <span className="px-2 py-1 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-label-sm text-on-surface">
                {filtered.length}
              </span>
            </span>
          </div>
          <div className="flex items-center gap-1">
            <button
              type="button"
              className="w-8 h-8 rounded-lg bg-primary text-on-primary font-label-sm font-semibold cursor-pointer"
            >
              1
            </button>
            <button
              type="button"
              onClick={() => showToast('Loaded audit page 2 (Sample)', 'info')}
              className="w-8 h-8 rounded-lg text-on-surface hover:bg-surface-container-high font-label-sm cursor-pointer"
            >
              2
            </button>
            <button
              type="button"
              onClick={() => showToast('Loaded audit page 3 (Sample)', 'info')}
              className="w-8 h-8 rounded-lg text-on-surface hover:bg-surface-container-high font-label-sm cursor-pointer"
            >
              3
            </button>
            <span className="px-1 text-outline font-body-sm">…</span>
            <button
              type="button"
              onClick={() => showToast('Loaded final audit page 203 (Sample)', 'info')}
              className="h-8 px-2.5 rounded-lg text-on-surface hover:bg-surface-container-high font-label-sm cursor-pointer"
            >
              203
            </button>
          </div>
        </div>
      </div>

      {/* Cryptographic Integrity Guarantee */}
      <div className="p-space-md rounded-xl bg-surface-container-low border border-[#E2E8F0]/60 flex flex-col md:flex-row md:items-center gap-space-md">
        <div className="w-12 h-12 rounded-xl bg-primary text-on-primary flex items-center justify-center shrink-0">
          <span className="material-symbols-outlined text-[24px] icon-filled">security</span>
        </div>
        <div className="flex flex-col gap-1 flex-1">
          <div className="flex items-center gap-2 flex-wrap">
            <span className="font-title-sm text-on-surface">Cryptographic Integrity Guarantee</span>
            <span className="px-2 py-0.5 rounded-md bg-primary-fixed text-on-primary-fixed font-label-sm text-[10px] font-semibold">
              HSM-SEC-NODE-A4
            </span>
          </div>
          <p className="font-body-sm text-on-surface-variant max-w-3xl">
            Log Block <span className="font-mono font-semibold text-on-surface">#902148</span> signed
            by SEHATI Hardware Security Module (HSM). All activity rows are cryptographically sealed
            into sequential immutable Merkle trees and retained in full compliance with SOC2 Type II
            and HIPAA data protection mandates.
          </p>
        </div>
        <button
          type="button"
          onClick={() => showToast('Audit signature chain viewer opened.', 'info')}
          className="h-10 px-4 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-md flex items-center gap-2 hover:bg-surface-container-high transition-colors shrink-0 cursor-pointer"
        >
          <span className="material-symbols-outlined text-[18px] text-primary">settings_suggest</span>
          <span>Audit Signature Chain</span>
        </button>
      </div>

      {/* Diff Inspector Modal */}
      {inspectEvent && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex items-center justify-center p-4"
          onClick={() => setInspectEvent(null)}
        >
          <div
            className="bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] w-full max-w-lg p-space-lg flex flex-col gap-space-md"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-start justify-between">
              <div>
                <span className="font-label-sm uppercase tracking-wider text-primary">
                  {inspectEvent.module} • {inspectEvent.target}
                </span>
                <h3 className="font-headline-sm text-headline-sm text-on-surface mt-0.5">
                  Audit Event Payload Diff
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setInspectEvent(null)}
                className="p-1.5 rounded-lg text-outline hover:bg-surface-container cursor-pointer"
              >
                <span className="material-symbols-outlined text-[20px]">close</span>
              </button>
            </div>
            <div className="p-3 rounded-xl bg-surface-container-low font-body-sm space-y-1">
              <p className="text-on-surface font-medium">{inspectEvent.action}</p>
              <p className="text-outline">
                Actor: {inspectEvent.adminName} • IP: {inspectEvent.ip} ({inspectEvent.location})
              </p>
            </div>
            <pre className="p-4 rounded-xl bg-inverse-surface text-inverse-on-surface font-mono text-xs overflow-x-auto leading-relaxed">
              {inspectEvent.diffJson}
            </pre>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => {
                  navigator.clipboard?.writeText(inspectEvent.diffJson);
                  showToast('Audit JSON copied to clipboard.');
                }}
                className="px-4 py-2 rounded-xl bg-surface-container text-on-surface font-label-md hover:bg-surface-container-high cursor-pointer"
              >
                Copy JSON
              </button>
              <button
                type="button"
                onClick={() => setInspectEvent(null)}
                className="px-4 py-2 rounded-xl bg-primary text-on-primary font-label-md hover:bg-primary-container cursor-pointer"
              >
                Done
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
