import React, { useEffect, useMemo, useState } from 'react';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import {
  createCustomRole,
  downloadTextFile,
  fetchRolesAndPermissions,
  fetchUsers,
  formatRelativeTime,
  updateUserRole,
  upsertAppSetting,
  type LiveRoleRow,
  type LiveUserRow,
} from '../services/adminApi';

const PERMISSION_ROWS = [
  { module: 'User Management', scope: 'View, suspend, deactivate, GDPR export', icon: 'group', superAdmin: 'Full Access', nutritionist: 'Read-Only', moderator: 'No Access', support: 'Lookup Only' },
  { module: 'Product Submissions', scope: 'Review community labels, verify barcodes', icon: 'inventory_2', superAdmin: 'Full Access', nutritionist: 'Full Access', moderator: 'Full Access', support: 'Read-Only' },
  { module: 'Food & Products Database', scope: 'Direct nutrient calculation, USDA sync', icon: 'nutrition', superAdmin: 'Full Access', nutritionist: 'Full Access', moderator: 'Review Only', support: 'No Access' },
  { module: 'Nutrition Content & Recipes', scope: 'Publish clinical articles & meal libraries', icon: 'menu_book', superAdmin: 'Full Access', nutritionist: 'Full Access', moderator: 'Draft Only', support: 'No Access' },
  { module: 'Meal Plans Management', scope: 'Curate and assign metabolic protocols', icon: 'calendar_today', superAdmin: 'Full Access', nutritionist: 'Full Access', moderator: 'No Access', support: 'No Access' },
  { module: 'AI Monitoring & Telemetry', scope: 'Inspect vision scanner models, retraining loops', icon: 'memory', superAdmin: 'Full Access', nutritionist: 'Read-Only', moderator: 'No Access', support: 'No Access' },
  { module: 'Reports Management', scope: 'User safety complaints & mislabel flags', icon: 'flag', superAdmin: 'Full Access', nutritionist: 'Clinical Flags', moderator: 'Full Access', support: 'Triage Only' },
  { module: 'Roles & Permissions', scope: 'RBAC policy mapping, grant delegation', icon: 'verified_user', superAdmin: 'Full Access', nutritionist: 'No Access', moderator: 'No Access', support: 'No Access' },
  { module: 'System Settings & API Keys', scope: 'Webhooks, environment secrets, caching', icon: 'settings', superAdmin: 'Full Access', nutritionist: 'No Access', moderator: 'No Access', support: 'No Access' },
  { module: 'Activity Logs', scope: 'Comprehensive audit trail & mutation logs', icon: 'assignment', superAdmin: 'Full Access', nutritionist: 'Team Only', moderator: 'No Access', support: 'No Access' },
];

function badgeStyle(val: string) {
  if (val === 'Full Access') return 'bg-primary-container text-on-primary-container font-semibold';
  if (val === 'No Access') return 'bg-surface-container-low text-outline';
  if (val.includes('Only') || val === 'Clinical Flags')
    return 'bg-secondary-container text-on-secondary-container';
  return 'bg-surface-container-high text-on-surface';
}

export function RolesPermissionsPage() {
  const { showToast } = useToast();
  const [matrixSearch, setMatrixSearch] = useState('');
  const [activeTab, setActiveTab] = useState<'staff' | 'policies'>('staff');
  const [createRoleOpen, setCreateRoleOpen] = useState(false);
  const [newRoleName, setNewRoleName] = useState('');
  const [assignModalOpen, setAssignModalOpen] = useState(false);
  const [editingUserId, setEditingUserId] = useState('');
  const [editingRoleId, setEditingRoleId] = useState(3);
  const [rolesList, setRolesList] = useState<LiveRoleRow[]>([]);
  const [allUsers, setAllUsers] = useState<LiveUserRow[]>([]);
  const [ipWhitelist, setIpWhitelist] = useState(true);
  const [staffSearch, setStaffSearch] = useState('');
  const [staffList, setStaffList] = useState<
    {
      id: string;
      roleId: number;
      name: string;
      email: string;
      role: string;
      roleCls: string;
      tfa: string;
      active: string;
      img?: string;
      initials?: string;
    }[]
  >([]);

  const loadRbacData = async () => {
    const [{ roles, staff }, users] = await Promise.all([
      fetchRolesAndPermissions(),
      fetchUsers(),
    ]);
    setRolesList(roles);
    setAllUsers(users);
    const roleById = new Map(roles.map((r) => [r.id, r]));
    setStaffList(
      staff.map((u) => {
        const role = roleById.get(u.roleId);
        const initials =
          u.fullName
            .split(/\s+/)
            .map((p) => p[0] || '')
            .join('')
            .slice(0, 2)
            .toUpperCase() || 'AD';
        return {
          id: u.id,
          roleId: u.roleId,
          name: u.fullName,
          email: u.email,
          role: role?.name || 'Administrator',
          roleCls:
            u.roleId === 4
              ? 'bg-error-container text-on-error-container'
              : 'bg-primary-fixed text-on-primary-fixed',
          tfa: 'Supabase Auth',
          active: formatRelativeTime(u.createdAt),
          img: u.avatarUrl ?? undefined,
          initials,
        };
      })
    );
  };

  useEffect(() => {
    let active = true;
    loadRbacData().catch((err) => {
      if (active) showToast(`Failed to load RBAC data: ${String(err)}`, 'error');
    });
    return () => {
      active = false;
    };
  }, [showToast]);

  const filteredStaff = useMemo(() => {
    const q = staffSearch.trim().toLowerCase();
    if (!q) return staffList;
    return staffList.filter(
      (s) => s.name.toLowerCase().includes(q) || s.email.toLowerCase().includes(q)
    );
  }, [staffList, staffSearch]);

  const filteredMatrix = useMemo(() => {
    const q = matrixSearch.trim().toLowerCase();
    return PERMISSION_ROWS.filter(
      (r) => !q || r.module.toLowerCase().includes(q) || r.scope.toLowerCase().includes(q)
    );
  }, [matrixSearch]);

  return (
    <div className="p-4 lg:p-space-lg max-w-[1560px] mx-auto w-full flex flex-col gap-space-xl">
      {/* Header */}
      <div className="flex flex-col md:flex-row md:items-end justify-between gap-space-md">
        <div className="flex flex-col gap-space-xs max-w-3xl">
          <div className="flex items-center gap-space-sm text-outline font-label-sm">
            <span className="px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm">
              Security Layer 4
            </span>
            <span>•</span>
            <span className="text-secondary font-medium">Zero-Trust Enforced</span>
          </div>
          <h1 className="font-headline-md text-headline-md text-on-surface font-bold tracking-tight">
            Roles &amp; Access Permissions (RBAC)
          </h1>
          <p className="font-body-md text-on-surface-variant">
            Define administrative roles, manage role-based access control, enforce least privilege,
            and configure fine-grained module permissions for staff.
          </p>
        </div>
        <div className="flex items-center gap-space-sm shrink-0">
          <button
            type="button"
            onClick={() => setActiveTab('policies')}
            className="h-11 px-space-md rounded-xl bg-surface-container-high hover:bg-surface-container-highest text-on-surface font-label-md flex items-center gap-2 shadow-sm cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">verified_user</span>
            <span>Audit Policy Settings</span>
          </button>
          <button
            type="button"
            onClick={() => setCreateRoleOpen(true)}
            className="h-11 px-space-lg rounded-xl bg-primary hover:bg-primary-container text-on-primary font-label-md flex items-center gap-2 shadow-md cursor-pointer"
          >
            <span className="material-symbols-outlined text-[20px]">add_moderator</span>
            <span>Create New Role</span>
          </button>
        </div>
      </div>

      {/* 4 Role Tier Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-space-md">
        {[
          {
            title: 'Super Administrator',
            tier: 'Tier 0 • Root',
            tierCls: 'bg-error text-on-error',
            icon: 'admin_panel_settings',
            iconCls: 'bg-error-container text-on-error-container',
            desc: 'Unrestricted master privileges across core infrastructure, DB & secrets.',
            staff: `${staffList.filter((s) => s.role.toLowerCase().includes('admin') || s.role.toLowerCase().includes('super')).length} users`,
            scope: 'All Modules',
            guard: 'Supabase Auth',
          },
          {
            title: 'Clinical Nutritionist & Editor',
            tier: 'Tier 1 • Medical',
            tierCls: 'bg-primary-container text-on-primary-container',
            icon: 'clinical_notes',
            iconCls: 'bg-primary-fixed text-on-primary-fixed',
            desc: 'Content, personalized meal plans, guidelines and dietary approval rules.',
            staff: `${staffList.filter((s) => s.role.toLowerCase().includes('nutrition')).length} users`,
            scope: 'Nutrition Modules',
            guard: 'Supabase Auth',
          },
          {
            title: 'Moderation Specialist',
            tier: 'Tier 2 • Ops',
            tierCls: 'bg-surface-container-high text-on-surface',
            icon: 'policy',
            iconCls: 'bg-secondary-fixed text-on-secondary-fixed',
            desc: 'Reviews community submissions, nutrition labels, and reported logs.',
            staff: `${staffList.filter((s) => s.role.toLowerCase().includes('moderat')).length} users`,
            scope: 'Moderation Queues',
            guard: 'Supabase Auth',
          },
          {
            title: 'Support & Operations Agent',
            tier: 'Tier 3 • Support',
            tierCls: 'bg-surface-container-high text-on-surface',
            icon: 'headset_mic',
            iconCls: 'bg-tertiary-fixed text-on-tertiary-fixed',
            desc: 'Read-only account triage, diagnostic lookups, ticket troubleshooting.',
            staff: `${staffList.filter((s) => s.role.toLowerCase().includes('support')).length} users`,
            scope: 'Masked Lookups',
            guard: 'Supabase Auth',
          },
        ].map((r) => (
          <div
            key={r.title}
            className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between"
          >
            <div className="flex flex-col gap-space-sm">
              <div className="flex items-center justify-between">
                <div className={`w-10 h-10 rounded-xl flex items-center justify-center ${r.iconCls}`}>
                  <span className="material-symbols-outlined text-[22px]">{r.icon}</span>
                </div>
                <span className={`px-2.5 py-0.5 rounded-full font-label-sm font-semibold ${r.tierCls}`}>
                  {r.tier}
                </span>
              </div>
              <div>
                <h3 className="font-title-md text-on-surface font-bold">{r.title}</h3>
                <p className="font-body-sm text-on-surface-variant mt-0.5">{r.desc}</p>
              </div>
            </div>
            <div className="mt-space-lg pt-space-sm flex flex-col gap-space-xs bg-surface-container-low/60 -mx-space-md -mb-space-md p-space-md rounded-b-xl text-body-sm">
              <div className="flex justify-between">
                <span className="text-outline">Assigned Staff</span>
                <span className="font-label-md font-bold">{r.staff}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-outline">Module Scope</span>
                <span className="font-label-md text-primary font-semibold">{r.scope}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-outline">Security Guardrail</span>
                <span className="font-medium">{r.guard}</span>
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Granular Permission Matrix */}
      <div className="bg-surface-container-lowest rounded-xl shadow-sm border border-[#E2E8F0]/80 overflow-hidden flex flex-col">
        <div className="p-space-lg bg-surface-container-low/40 flex flex-col sm:flex-row sm:items-center justify-between gap-space-md">
          <div>
            <h2 className="font-title-md text-on-surface font-bold">
              Administrative Permission Matrix
            </h2>
            <p className="font-body-sm text-outline mt-0.5">
              Granular functional capability mapping across active SEHATI modules.
            </p>
          </div>
          <div className="flex items-center gap-space-sm">
            <input
              value={matrixSearch}
              onChange={(e) => setMatrixSearch(e.target.value)}
              className="h-9 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm outline-none focus:ring-1 focus:ring-primary w-48"
              placeholder="Filter modules..."
              type="text"
            />
            <button
              type="button"
              onClick={() => {
                const csv = [
                  'Module,Scope,Super Admin,Clinical Nutritionist,Moderation Specialist,Support Agent',
                  ...filteredMatrix.map(
                    (r) => `"${r.module}","${r.scope}","${r.superAdmin}","${r.nutritionist}","${r.moderator}","${r.support}"`
                  ),
                ].join('\n');
                downloadTextFile('sehati_rbac_matrix.csv', csv);
                showToast('Exported RBAC Permission Matrix (CSV).');
              }}
              className="h-9 px-3 rounded-lg bg-surface-container text-on-surface hover:bg-surface-container-high font-label-sm flex items-center gap-1.5 cursor-pointer"
            >
              <span className="material-symbols-outlined text-[16px]">file_download</span>
              <span>Export Matrix</span>
            </button>
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="bg-surface-container-low/70 text-on-surface-variant font-label-sm uppercase tracking-wider">
                <th className="py-space-md px-space-lg">Module &amp; Scope</th>
                <th className="py-space-md px-space-md text-center">Super Admin</th>
                <th className="py-space-md px-space-md text-center">Clinical Nutritionist</th>
                <th className="py-space-md px-space-md text-center">Moderation Specialist</th>
                <th className="py-space-md px-space-md text-center">Support Agent</th>
              </tr>
            </thead>
            <tbody className="font-body-md text-on-surface divide-y divide-surface-container">
              {filteredMatrix.map((row) => (
                <tr key={row.module} className="hover:bg-surface-container-low/40">
                  <td className="py-3 px-space-lg">
                    <div className="flex items-center gap-space-sm">
                      <div className="w-8 h-8 rounded-lg bg-surface-container flex items-center justify-center text-primary">
                        <span className="material-symbols-outlined text-[18px]">{row.icon}</span>
                      </div>
                      <div>
                        <span className="font-label-md text-on-surface block">{row.module}</span>
                        <span className="font-body-sm text-outline">{row.scope}</span>
                      </div>
                    </div>
                  </td>
                  <td className="py-3 px-space-md text-center">
                    <span className={`px-2.5 py-1 rounded-full font-label-sm ${badgeStyle(row.superAdmin)}`}>
                      {row.superAdmin}
                    </span>
                  </td>
                  <td className="py-3 px-space-md text-center">
                    <span className={`px-2.5 py-1 rounded-full font-label-sm ${badgeStyle(row.nutritionist)}`}>
                      {row.nutritionist}
                    </span>
                  </td>
                  <td className="py-3 px-space-md text-center">
                    <span className={`px-2.5 py-1 rounded-full font-label-sm ${badgeStyle(row.moderator)}`}>
                      {row.moderator}
                    </span>
                  </td>
                  <td className="py-3 px-space-md text-center">
                    <span className={`px-2.5 py-1 rounded-full font-label-sm ${badgeStyle(row.support)}`}>
                      {row.support}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Staff Assignments & Security Policies Tabs */}
      <div className="bg-surface-container-lowest rounded-xl shadow-sm border border-[#E2E8F0]/80 overflow-hidden flex flex-col">
        <div className="px-space-lg pt-space-md flex items-center justify-between bg-surface-container-low/30 border-b border-surface-container">
          <div className="flex items-center gap-space-xs">
            <button
              type="button"
              onClick={() => setActiveTab('staff')}
              className={`px-space-md py-2.5 font-label-md relative cursor-pointer ${
                activeTab === 'staff' ? 'text-primary font-bold border-b-2 border-primary' : 'text-on-surface-variant'
              }`}
            >
              Assigned Staff Members ({staffList.length})
            </button>
            <button
              type="button"
              onClick={() => setActiveTab('policies')}
              className={`px-space-md py-2.5 font-label-md relative cursor-pointer ${
                activeTab === 'policies' ? 'text-primary font-bold border-b-2 border-primary' : 'text-on-surface-variant'
              }`}
            >
              Security &amp; Session Policies
            </button>
          </div>
          <span className="px-2.5 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm font-semibold">
            Compliant
          </span>
        </div>

        {activeTab === 'staff' ? (
          <div className="overflow-x-auto">
            <div className="px-space-lg py-3 flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm border-b border-surface-container">
              <div className="flex items-baseline gap-2">
                <span className="font-title-md text-title-md text-on-surface font-semibold">
                  Active Operators
                </span>
                <span className="font-body-sm text-[11px] text-outline">
                  (Filtered to active authenticated staff)
                </span>
              </div>
              <div className="flex items-center gap-space-sm">
                <input
                  value={staffSearch}
                  onChange={(e) => setStaffSearch(e.target.value)}
                  placeholder="Search staff by name or email..."
                  className="h-10 w-56 px-3.5 rounded-xl bg-surface-container-low font-body-sm text-on-surface placeholder:text-outline focus:outline-none focus:ring-2 focus:ring-primary"
                  type="text"
                />
                <button
                  type="button"
                  onClick={() => {
                    if (allUsers.length > 0) {
                      setEditingUserId(allUsers[0].id);
                      setEditingRoleId(allUsers[0].roleId || 3);
                    }
                    setAssignModalOpen(true);
                  }}
                  className="h-10 px-space-md rounded-xl bg-secondary text-on-secondary font-label-md text-label-md hover:bg-secondary/90 flex items-center gap-1.5 transition-colors cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[18px]">person_add</span>
                  <span>Assign Staff</span>
                </button>
              </div>
            </div>
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-surface-container-low/60 text-on-surface-variant font-label-sm uppercase tracking-wider">
                  <th className="py-3 px-space-lg">Staff Member</th>
                  <th className="py-3 px-space-md">Role Assigned</th>
                  <th className="py-3 px-space-md">2FA Status</th>
                  <th className="py-3 px-space-md">Last Active</th>
                  <th className="py-3 px-space-lg text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-surface-container">
                {filteredStaff.map((s) => (
                  <tr key={s.email} className="hover:bg-surface-container-low/30">
                    <td className="py-3.5 px-space-lg">
                      <div className="flex items-center gap-3">
                        <SmartImage
                          src={s.img}
                          alt={s.name}
                          fallbackText={s.initials}
                          className="w-9 h-9 rounded-full object-cover"
                        />
                        <div>
                          <span className="font-label-md text-on-surface font-semibold block">
                            {s.name}
                          </span>
                          <span className="font-body-sm text-outline">{s.email}</span>
                        </div>
                      </div>
                    </td>
                    <td className="py-3.5 px-space-md">
                      <span className={`px-2.5 py-1 rounded-full font-label-sm font-semibold ${s.roleCls}`}>
                        {s.role}
                      </span>
                    </td>
                    <td className="py-3.5 px-space-md text-primary font-label-sm">{s.tfa}</td>
                    <td className="py-3.5 px-space-md text-outline font-body-sm">{s.active}</td>
                    <td className="py-3.5 px-space-lg text-right">
                      <button
                        type="button"
                        onClick={() => {
                          setEditingUserId(s.id);
                          setEditingRoleId(s.roleId);
                          setAssignModalOpen(true);
                        }}
                        className="px-2.5 py-1 rounded-lg hover:bg-surface-container text-primary font-label-sm font-semibold cursor-pointer"
                      >
                        Edit Role
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : (
          <div className="p-space-lg grid grid-cols-1 md:grid-cols-3 gap-space-md">
            <div className="p-space-md rounded-xl bg-surface-container-low flex flex-col justify-between gap-3">
              <div>
                <h4 className="font-title-sm text-on-surface font-bold">
                  Inactivity Session Timeout
                </h4>
                <p className="font-body-sm text-on-surface-variant mt-1">
                  Automatically invalidate active admin session tokens after 30 minutes idle.
                </p>
              </div>
              <span className="font-label-sm text-primary">Active Enforced (30m)</span>
            </div>
            <div className="p-space-md rounded-xl bg-surface-container-low flex flex-col justify-between gap-3">
              <div>
                <h4 className="font-title-sm text-on-surface font-bold">Mandatory 2FA Policy</h4>
                <p className="font-body-sm text-on-surface-variant mt-1">
                  Prevent portal login without valid TOTP, WebAuthn, or Hardware security key.
                </p>
              </div>
              <span className="font-label-sm text-secondary">Strict 100% Enforced</span>
            </div>
            <div className="p-space-md rounded-xl bg-surface-container-low flex flex-col justify-between gap-3">
              <div className="flex items-center justify-between">
                <h4 className="font-title-sm text-on-surface font-bold">Corporate IP Whitelist</h4>
                <input
                  type="checkbox"
                  checked={ipWhitelist}
                  onChange={async (e) => {
                    const next = e.target.checked;
                    setIpWhitelist(next);
                    try {
                      await upsertAppSetting('corporate_ip_whitelist', { enabled: next });
                      showToast(`Corporate IP Whitelist ${next ? 'enabled' : 'disabled'} in Supabase.`);
                    } catch (err) {
                      showToast(`Failed to save policy: ${String(err)}`, 'error');
                    }
                  }}
                  className="w-4 h-4 accent-primary cursor-pointer"
                />
              </div>
              <p className="font-body-sm text-on-surface-variant">
                Restrict administrative access to designated corporate VPN gateways.
              </p>
              <span className="font-label-sm text-outline">3 CIDR Blocks Active</span>
            </div>
          </div>
        )}
      </div>

      {/* Create Role Modal */}
      {createRoleOpen && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex items-center justify-center p-4"
          onClick={() => setCreateRoleOpen(false)}
        >
          <div
            className="bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] w-full max-w-md p-space-lg flex flex-col gap-space-md"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="font-headline-sm text-on-surface">Create Custom RBAC Role</h3>
            <input
              value={newRoleName}
              onChange={(e) => setNewRoleName(e.target.value)}
              placeholder="e.g. Regional Dietary Reviewer"
              className="w-full h-11 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
            />
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setCreateRoleOpen(false)}
                className="px-4 py-2 rounded-xl bg-surface-container text-on-surface font-label-md cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={async () => {
                  if (!newRoleName.trim()) {
                    showToast('Enter a role name.', 'warning');
                    return;
                  }
                  try {
                    const created = await createCustomRole(newRoleName.trim());
                    setRolesList((prev) => [...prev, created]);
                    showToast(`Created RBAC role "${created.name}" in Supabase.`);
                    setNewRoleName('');
                    setCreateRoleOpen(false);
                  } catch (err) {
                    showToast(`Failed to create role: ${String(err)}`, 'error');
                  }
                }}
                className="px-4 py-2 rounded-xl bg-primary text-on-primary font-label-md cursor-pointer"
              >
                Save Role
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Assign / Edit Staff Role Modal */}
      {assignModalOpen && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex items-center justify-center p-4"
          onClick={() => setAssignModalOpen(false)}
        >
          <div
            className="bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] w-full max-w-md p-space-lg flex flex-col gap-space-md"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="font-headline-sm text-on-surface">Assign / Update Staff Role</h3>
            <div>
              <label className="block font-label-sm mb-1 text-on-surface-variant">
                Select User Account
              </label>
              <select
                value={editingUserId}
                onChange={(e) => setEditingUserId(e.target.value)}
                className="w-full h-11 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
              >
                {allUsers.map((u) => (
                  <option key={u.id} value={u.id}>
                    {u.fullName} ({u.email})
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="block font-label-sm mb-1 text-on-surface-variant">Role</label>
              <select
                value={editingRoleId}
                onChange={(e) => setEditingRoleId(Number(e.target.value))}
                className="w-full h-11 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
              >
                {rolesList.length > 0 ? (
                  rolesList.map((r) => (
                    <option key={r.id} value={r.id}>
                      {r.name} {r.description ? `— ${r.description}` : ''}
                    </option>
                  ))
                ) : (
                  <>
                    <option value={1}>user</option>
                    <option value={2}>moderator</option>
                    <option value={3}>admin</option>
                    <option value={4}>super_admin</option>
                  </>
                )}
              </select>
            </div>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setAssignModalOpen(false)}
                className="px-4 py-2 rounded-xl bg-surface-container text-on-surface font-label-md cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={async () => {
                  if (!editingUserId) return;
                  try {
                    await updateUserRole(editingUserId, editingRoleId);
                    await loadRbacData();
                    setAssignModalOpen(false);
                    showToast('Staff role updated in Supabase.');
                  } catch (err) {
                    showToast(`Failed to update role: ${String(err)}`, 'error');
                  }
                }}
                className="px-4 py-2 rounded-xl bg-primary text-on-primary font-label-md cursor-pointer"
              >
                Update Role
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
