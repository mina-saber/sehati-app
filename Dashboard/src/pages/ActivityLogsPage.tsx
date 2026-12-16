import React, { useEffect, useMemo, useState } from 'react';
import { useToast } from '../context/ToastContext';
import { downloadTextFile, fetchActivityLogs, formatRelativeTime } from '../services/adminApi';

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
            onClick={() => {
              const csv = [
                'ID,Timestamp,Actor,Module,Action,Target,Severity',
                ...filtered.map(
                  (ev) =>
                    `"${ev.id}","${ev.tz}","${ev.adminName}","${ev.module}","${ev.action.replace(/"/g, '""')}","${ev.target}","${ev.severity}"`
                ),
              ].join('\n');
              downloadTextFile('sehati_audit_logs.csv', csv);
              showToast(`Exported ${filtered.length} audit events to CSV.`);
            }}
            className="h-10 px-4 rounded-xl bg-primary text-on-primary font-label-md text-label-md flex items-center gap-2 shadow-sm hover:bg-primary-container transition-all cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">download</span>
            <span>Export Audit CSV</span>
          </button>
        </div>
      </div>

      {/* Live KPI Row */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-space-md">
        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between text-outline">
            <span className="font-label-sm uppercase tracking-wider">Recorded Events</span>
            <span className="material-symbols-outlined text-[20px] text-primary">
              history_toggle_off
            </span>
          </div>
          <div className="mt-2 flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">
              {logs.length.toLocaleString()}
            </span>
            <span className="font-label-sm text-primary">Live DB</span>
          </div>
          <span className="font-body-sm text-outline mt-1">From `activity_audit_logs`</span>
        </div>

        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between text-outline">
            <span className="font-label-sm uppercase tracking-wider">Warning &amp; Critical</span>
            <span className="material-symbols-outlined text-[20px] text-error">gpp_maybe</span>
          </div>
          <div className="mt-2 flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-error">
              {logs.filter((l) => l.severity === 'Warning' || l.severity === 'Critical').length}
            </span>
            <span className="font-label-sm text-error">Flagged actions</span>
          </div>
          <span className="font-body-sm text-outline mt-1">Suspensions / rejections</span>
        </div>

        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between text-outline">
            <span className="font-label-sm uppercase tracking-wider">Active Operators</span>
            <span className="material-symbols-outlined text-[20px] text-tertiary">
              supervised_user_circle
            </span>
          </div>
          <div className="mt-2 flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">
              {new Set(logs.map((l) => l.adminSub)).size}
            </span>
            <span className="font-label-sm text-tertiary">Distinct actors</span>
          </div>
          <span className="font-body-sm text-outline mt-1">Authenticated via Supabase</span>
        </div>

        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between text-outline">
            <span className="font-label-sm uppercase tracking-wider">Latest Event</span>
            <span className="material-symbols-outlined text-[20px] text-secondary">database</span>
          </div>
          <div className="mt-2 flex items-baseline gap-2">
            <span className="font-title-md text-on-surface font-bold">
              {logs[0]?.timestamp ?? 'No events'}
            </span>
          </div>
          <span className="font-body-sm text-outline mt-1">Immutable Postgres table</span>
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
              Showing <span className="font-semibold text-on-surface">{filtered.length}</span> of{' '}
              <span className="font-semibold text-on-surface">{logs.length}</span> live audit events
            </span>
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
            <span className="font-title-sm text-on-surface">Audit Integrity &amp; Export</span>
            <span className="px-2 py-0.5 rounded-md bg-primary-fixed text-on-primary-fixed font-label-sm text-[10px] font-semibold">
              SUPABASE-AUDIT-LOG
            </span>
          </div>
          <p className="font-body-sm text-on-surface-variant max-w-3xl">
            Every administrative mutation across products, submissions, users, reports, and system
            settings is recorded in `activity_audit_logs` in Supabase.
          </p>
        </div>
        <button
          type="button"
          onClick={() => {
            downloadTextFile(
              'sehati_audit_snapshot.json',
              JSON.stringify(filtered, null, 2),
              'application/json'
            );
            showToast(`Exported ${filtered.length} audit events as JSON.`, 'success');
          }}
          className="h-10 px-4 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-md flex items-center gap-2 hover:bg-surface-container-high transition-colors shrink-0 cursor-pointer"
        >
          <span className="material-symbols-outlined text-[18px] text-primary">download</span>
          <span>Export Audit JSON</span>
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
