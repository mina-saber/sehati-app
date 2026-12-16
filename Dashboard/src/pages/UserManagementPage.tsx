import React, { useEffect, useMemo, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import { type AdminUser } from '../data/mockData';
import {
  fetchUsers,
  formatRelativeTime,
  updateUserStatus,
  type LiveUserRow,
} from '../services/adminApi';

function mapLiveUserToAdminUser(u: LiveUserRow): AdminUser {
  const initials = u.fullName
    .split(/\s+/)
    .map((p) => p[0] || '')
    .join('')
    .slice(0, 2)
    .toUpperCase() || 'U';
  const goalMap: Record<string, AdminUser['goal']> = {
    lose: 'Weight Loss',
    gain: 'Muscle Gain',
    maintain: 'Maintenance',
  };
  const activityMap: Record<string, AdminUser['activityLevel']> = {
    sedentary: 'Sedentary',
    light: 'Light',
    moderate: 'Moderate',
    active: 'Very Active',
    very_active: 'Very Active',
  };
  const goal = goalMap[(u.goalFocus || '').toLowerCase()] ?? 'Undefined';
  return {
    id: u.id,
    name: u.fullName,
    email: u.email,
    avatar: u.avatarUrl ?? undefined,
    initials,
    joined: new Date(u.createdAt).toLocaleDateString(),
    joinedAgo: formatRelativeTime(u.createdAt),
    age: u.age,
    gender: u.biologicalSex.toLowerCase().startsWith('m') ? 'M' : 'F',
    heightCm: Math.round(u.heightCm),
    goal,
    goalDetail: u.targetWeightKg
      ? `${goal} (${u.targetWeightKg} kg target)`
      : `${goal} (${u.currentWeightKg} kg)`,
    targetWeightKg: u.targetWeightKg,
    currentWeightKg: u.currentWeightKg,
    baselineWeightKg: u.baselineWeightKg,
    caloriesTarget: u.dailyCalorieTarget,
    streakDays: u.streakDays,
    activityLevel: activityMap[u.activityLevel.toLowerCase()] ?? 'Light',
    status: u.status.toLowerCase() === 'suspended' ? 'Suspended' : 'Active',
  };
}

export function UserManagementPage() {
  const { showToast } = useToast();
  const [searchParams] = useSearchParams();
  const [users, setUsers] = useState<AdminUser[]>([]);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [goalFilter, setGoalFilter] = useState('');
  const [activityFilter, setActivityFilter] = useState('');
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [drawerUserId, setDrawerUserId] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    fetchUsers()
      .then((rows) => {
        if (!active) return;
        const mapped = rows.map(mapLiveUserToAdminUser);
        setUsers(mapped);
        if (mapped.length > 0) {
          setDrawerUserId((prev) => prev ?? mapped[0].id);
        }
      })
      .catch((err) => {
        if (active) showToast(`Failed to load users: ${String(err)}`, 'error');
      });
    const totalUsersCount = users.length;
  const activeUsersCount = users.filter((u) => u.status === 'Active').length;
  const inactiveUsersCount = users.filter((u) => u.status === 'Inactive').length;
  const suspendedUsersCount = users.filter((u) => u.status === 'Suspended').length;
  const activePct = totalUsersCount > 0 ? Math.round((activeUsersCount / totalUsersCount) * 1000) / 10 : 0;
  const inactivePct = totalUsersCount > 0 ? Math.round((inactiveUsersCount / totalUsersCount) * 1000) / 10 : 0;
  const suspendedPct = totalUsersCount > 0 ? Math.round((suspendedUsersCount / totalUsersCount) * 1000) / 10 : 0;

  return () => {
      active = false;
    };
  }, [showToast]);

  useEffect(() => {
    const qUser = searchParams.get('user');
    if (qUser) {
      const match = users.find((u) => u.name.toLowerCase().includes(qUser.toLowerCase()));
      if (match) setDrawerUserId(match.id);
    }
  }, [searchParams, users]);

  const filteredUsers = useMemo(() => {
    const q = search.trim().toLowerCase();
    return users.filter((u) => {
      if (
        q &&
        !u.name.toLowerCase().includes(q) &&
        !u.email.toLowerCase().includes(q) &&
        !u.id.toLowerCase().includes(q)
      ) {
        return false;
      }
      if (statusFilter && u.status.toLowerCase() !== statusFilter) return false;
      if (goalFilter) {
        const mapped =
          goalFilter === 'weight-loss'
            ? 'Weight Loss'
            : goalFilter === 'muscle-gain'
            ? 'Muscle Gain'
            : 'Maintenance';
        if (u.goal !== mapped) return false;
      }
      if (activityFilter) {
        const mapped =
          activityFilter === 'sedentary'
            ? 'Sedentary'
            : activityFilter === 'light'
            ? 'Light'
            : activityFilter === 'moderate'
            ? 'Moderate'
            : 'Very Active';
        if (u.activityLevel !== mapped) return false;
      }
      return true;
    });
  }, [users, search, statusFilter, goalFilter, activityFilter]);

  const drawerUser = useMemo(
    () => users.find((u) => u.id === drawerUserId) ?? null,
    [users, drawerUserId]
  );

  const toggleSelect = (id: string) => {
    setSelectedIds((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]
    );
  };

  const toggleSelectAll = () => {
    if (selectedIds.length === filteredUsers.length) {
      setSelectedIds([]);
    } else {
      setSelectedIds(filteredUsers.map((u) => u.id));
    }
  };

  const handleToggleAccountStatus = async (id: string, nextStatus: 'Active' | 'Suspended') => {
    try {
      await updateUserStatus(id, nextStatus === 'Suspended' ? 'suspended' : 'active');
      setUsers((prev) =>
        prev.map((u) =>
          u.id === id
            ? {
                ...u,
                status: nextStatus,
                inactiveNote: nextStatus === 'Suspended' ? 'Suspended by Admin' : undefined,
              }
            : u
        )
      );
      showToast(
        `Account ${id.slice(0, 8)} marked as ${nextStatus}.`,
        nextStatus === 'Suspended' ? 'warning' : 'success'
      );
    } catch (err) {
      showToast(`Unable to update account status: ${String(err)}`, 'error');
    }
  };

  const resetFilters = () => {
    setSearch('');
    setStatusFilter('');
    setGoalFilter('');
    setActivityFilter('');
    showToast('Filters reset.', 'info');
  };

  const totalUsersCount = users.length;
  const activeUsersCount = users.filter((u) => u.status === 'Active').length;
  const inactiveUsersCount = users.filter((u) => u.status === 'Inactive').length;
  const suspendedUsersCount = users.filter((u) => u.status === 'Suspended').length;
  const activePct = totalUsersCount > 0 ? Math.round((activeUsersCount / totalUsersCount) * 1000) / 10 : 0;
  const inactivePct = totalUsersCount > 0 ? Math.round((inactiveUsersCount / totalUsersCount) * 1000) / 10 : 0;
  const suspendedPct = totalUsersCount > 0 ? Math.round((suspendedUsersCount / totalUsersCount) * 1000) / 10 : 0;

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full max-w-[1600px] mx-auto">
      {/* Top Context Header */}
      <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-space-md mb-space-lg">
        <div className="flex flex-col gap-1">
          <div className="flex items-center gap-space-xs text-outline font-label-sm uppercase tracking-wider">
            <span>User &amp; Safety</span>
            <span className="material-symbols-outlined text-[14px]">chevron_right</span>
            <span className="text-primary font-bold">User Directory &amp; Governance</span>
          </div>
          <h1 className="font-headline-md text-headline-md text-on-surface tracking-tight">
            User Management
          </h1>
          <p className="font-body-md text-body-md text-on-surface-variant max-w-3xl">
            Search, monitor, activate, and moderate registered SEHATI application users, metabolic
            goals, biometric tracking compliance, and security records.
          </p>
        </div>
      </div>

      {/* Summary Mini-KPI Strip */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-space-md mb-space-lg">
        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex items-center justify-between">
          <div className="flex flex-col">
            <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
              Total Users
            </span>
            <div className="flex items-baseline gap-2 mt-1">
              <span className="font-metric-display text-metric-display text-on-surface font-bold leading-none">
                {totalUsersCount.toLocaleString()}
              </span>
              <span className="font-label-sm text-label-sm text-primary flex items-center">
                Live DB
              </span>
            </div>
            <span className="font-body-sm text-body-sm text-on-surface-variant mt-1">
              Registered accounts
            </span>
          </div>
          <div className="w-12 h-12 rounded-xl bg-surface-container flex items-center justify-center text-primary">
            <span className="material-symbols-outlined text-[24px]">group</span>
          </div>
        </div>

        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex items-center justify-between">
          <div className="flex flex-col">
            <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
              Active Accounts
            </span>
            <div className="flex items-baseline gap-2 mt-1">
              <span className="font-metric-display text-metric-display text-on-surface font-bold leading-none">
                {activeUsersCount.toLocaleString()}
              </span>
              <span className="font-label-sm text-label-sm text-primary font-semibold">{activePct}%</span>
            </div>
            <span className="font-body-sm text-body-sm text-on-surface-variant mt-1">
              Active in Supabase
            </span>
          </div>
          <div className="w-12 h-12 rounded-xl bg-primary-fixed text-on-primary-fixed flex items-center justify-center">
            <span className="material-symbols-outlined text-[24px]">vital_signs</span>
          </div>
        </div>

        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex items-center justify-between">
          <div className="flex flex-col">
            <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
              Inactive Accounts
            </span>
            <div className="flex items-baseline gap-2 mt-1">
              <span className="font-metric-display text-metric-display text-on-surface font-bold leading-none">
                {inactiveUsersCount.toLocaleString()}
              </span>
              <span className="font-label-sm text-label-sm text-outline font-semibold">{inactivePct}%</span>
            </div>
            <span className="font-body-sm text-body-sm text-on-surface-variant mt-1">
              Inactive user profiles
            </span>
          </div>
          <div className="w-12 h-12 rounded-xl bg-surface-container-high text-on-surface-variant flex items-center justify-center">
            <span className="material-symbols-outlined text-[24px]">bedtime</span>
          </div>
        </div>

        <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex items-center justify-between">
          <div className="flex flex-col">
            <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
              Suspended Accounts
            </span>
            <div className="flex items-baseline gap-2 mt-1">
              <span className="font-metric-display text-metric-display text-error font-bold leading-none">
                {suspendedUsersCount.toLocaleString()}
              </span>
              <span className="font-label-sm text-label-sm text-error font-semibold">{suspendedPct}%</span>
            </div>
            <span className="font-body-sm text-body-sm text-on-surface-variant mt-1">
              Terms violation or security lock
            </span>
          </div>
          <div className="w-12 h-12 rounded-xl bg-error-container text-on-error-container flex items-center justify-center">
            <span className="material-symbols-outlined text-[24px]">gavel</span>
          </div>
        </div>
      </div>

      {/* Main Work Area: Table + Slide-over Profile Drawer */}
      <div className="relative w-full flex flex-col xl:flex-row gap-space-lg items-start">
        <div className="w-full flex-1 flex flex-col gap-space-md min-w-0">
          {/* Toolbar Filter Bar */}
          <div className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col xl:flex-row items-stretch xl:items-center justify-between gap-space-md">
            <div className="relative flex-1 min-w-[240px]">
              <span className="material-symbols-outlined absolute left-3.5 top-1/2 -translate-y-1/2 text-outline text-[20px]">
                search
              </span>
              <input
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="w-full h-11 pl-11 pr-4 bg-surface rounded-xl font-body-md text-on-surface placeholder:text-outline focus:outline-none focus:ring-2 focus:ring-primary shadow-inner"
                placeholder="Search users by name, email, or User ID..."
                type="text"
              />
            </div>

            <div className="flex flex-wrap items-center gap-space-sm">
              <div className="relative">
                <select
                  value={statusFilter}
                  onChange={(e) => setStatusFilter(e.target.value)}
                  className="appearance-none h-11 pl-3.5 pr-8 bg-surface rounded-xl font-label-md text-label-md text-on-surface focus:outline-none focus:ring-2 focus:ring-primary shadow-sm cursor-pointer"
                >
                  <option value="">Status: All Statuses</option>
                  <option value="active">Active Only</option>
                  <option value="inactive">Inactive Only</option>
                  <option value="suspended">Suspended Only</option>
                </select>
                <span className="material-symbols-outlined pointer-events-none absolute right-2.5 top-1/2 -translate-y-1/2 text-outline text-[18px]">
                  expand_more
                </span>
              </div>

              <div className="relative">
                <select
                  value={goalFilter}
                  onChange={(e) => setGoalFilter(e.target.value)}
                  className="appearance-none h-11 pl-3.5 pr-8 bg-surface rounded-xl font-label-md text-label-md text-on-surface focus:outline-none focus:ring-2 focus:ring-primary shadow-sm cursor-pointer"
                >
                  <option value="">Goal: All Goals</option>
                  <option value="weight-loss">Weight Loss</option>
                  <option value="maintenance">Maintenance</option>
                  <option value="muscle-gain">Muscle Gain</option>
                </select>
                <span className="material-symbols-outlined pointer-events-none absolute right-2.5 top-1/2 -translate-y-1/2 text-outline text-[18px]">
                  expand_more
                </span>
              </div>

              <div className="relative">
                <select
                  value={activityFilter}
                  onChange={(e) => setActivityFilter(e.target.value)}
                  className="appearance-none h-11 pl-3.5 pr-8 bg-surface rounded-xl font-label-md text-label-md text-on-surface focus:outline-none focus:ring-2 focus:ring-primary shadow-sm cursor-pointer"
                >
                  <option value="">Activity: All Levels</option>
                  <option value="sedentary">Sedentary</option>
                  <option value="light">Light</option>
                  <option value="moderate">Moderate</option>
                  <option value="very-active">Very Active</option>
                </select>
                <span className="material-symbols-outlined pointer-events-none absolute right-2.5 top-1/2 -translate-y-1/2 text-outline text-[18px]">
                  expand_more
                </span>
              </div>

              <button
                type="button"
                onClick={resetFilters}
                className="h-11 px-space-sm rounded-xl text-outline hover:text-on-surface hover:bg-surface transition-colors flex items-center gap-1 font-label-md text-label-md cursor-pointer"
              >
                <span className="material-symbols-outlined text-[18px]">restart_alt</span>
                <span>Reset</span>
              </button>

              <div className="h-11 flex items-center px-space-sm rounded-xl bg-surface-container text-on-surface font-label-sm text-label-sm">
                <span>Bulk: {selectedIds.length} Selected</span>
              </div>
            </div>
          </div>

          {/* Users Table */}
          <div className="bg-surface-container-lowest rounded-xl shadow-sm border border-[#E2E8F0]/80 overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse">
                <thead>
                  <tr className="bg-surface-container-low text-on-surface-variant font-label-sm text-label-sm uppercase tracking-wider">
                    <th className="py-3.5 px-4 w-12 text-center">
                      <input
                        checked={
                          filteredUsers.length > 0 && selectedIds.length === filteredUsers.length
                        }
                        onChange={toggleSelectAll}
                        className="w-4 h-4 rounded text-primary accent-primary cursor-pointer align-middle"
                        type="checkbox"
                      />
                    </th>
                    <th className="py-3.5 px-4 min-w-[210px]">User &amp; Identity</th>
                    <th className="py-3.5 px-4">User ID &amp; Joined</th>
                    <th className="py-3.5 px-4">Primary Nutrition Goal</th>
                    <th className="py-3.5 px-4">Caloric Target / Weight</th>
                    <th className="py-3.5 px-4">Logging Streak</th>
                    <th className="py-3.5 px-4">Status</th>
                    <th className="py-3.5 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-surface-container">
                  {filteredUsers.map((u) => {
                    const isSelected = drawerUserId === u.id;
                    const totalUsersCount = users.length;
  const activeUsersCount = users.filter((u) => u.status === 'Active').length;
  const inactiveUsersCount = users.filter((u) => u.status === 'Inactive').length;
  const suspendedUsersCount = users.filter((u) => u.status === 'Suspended').length;
  const activePct = totalUsersCount > 0 ? Math.round((activeUsersCount / totalUsersCount) * 1000) / 10 : 0;
  const inactivePct = totalUsersCount > 0 ? Math.round((inactiveUsersCount / totalUsersCount) * 1000) / 10 : 0;
  const suspendedPct = totalUsersCount > 0 ? Math.round((suspendedUsersCount / totalUsersCount) * 1000) / 10 : 0;

  return (
                      <tr
                        key={u.id}
                        onClick={() => setDrawerUserId(u.id)}
                        className={`cursor-pointer transition-colors group ${
                          isSelected
                            ? 'bg-primary-fixed/15'
                            : u.status === 'Suspended'
                            ? 'hover:bg-error-container/10'
                            : 'hover:bg-surface'
                        }`}
                      >
                        <td
                          className="py-4 px-4 text-center"
                          onClick={(e) => e.stopPropagation()}
                        >
                          <input
                            checked={selectedIds.includes(u.id)}
                            onChange={() => toggleSelect(u.id)}
                            className="w-4 h-4 rounded text-primary accent-primary cursor-pointer align-middle"
                            type="checkbox"
                          />
                        </td>
                        <td className="py-4 px-4">
                          <div className="flex items-center gap-3">
                            <SmartImage
                              src={u.avatar}
                              alt={u.name}
                              className={`w-10 h-10 rounded-full object-cover shadow-sm ${
                                u.status === 'Suspended' ? 'bg-error-container text-on-error-container' : ''
                              }`}
                              fallbackText={u.initials}
                              fallbackBg={
                                u.status === 'Suspended'
                                  ? 'bg-error-container text-on-error-container'
                                  : 'bg-surface-container-high text-on-surface-variant'
                              }
                            />
                            <div className="flex flex-col min-w-0">
                              <div className="flex items-center gap-1.5">
                                <span className="font-title-sm text-title-sm text-on-surface font-semibold group-hover:text-primary transition-colors truncate">
                                  {u.name}
                                </span>
                                {u.status === 'Suspended' && (
                                  <span className="material-symbols-outlined text-error text-[16px]">
                                    warning
                                  </span>
                                )}
                              </div>
                              <span className="font-body-sm text-body-sm text-on-surface-variant truncate">
                                {u.email}
                              </span>
                            </div>
                          </div>
                        </td>
                        <td className="py-4 px-4">
                          <div className="flex flex-col">
                            <span className="font-label-md text-label-md text-on-surface font-mono">
                              {u.id}
                            </span>
                            <span className="font-body-sm text-body-sm text-outline">{u.joined}</span>
                          </div>
                        </td>
                        <td className="py-4 px-4">
                          {u.goal === 'Undefined' ? (
                            <span className="font-body-sm text-body-sm text-outline italic">
                              Undefined
                            </span>
                          ) : (
                            <div
                              className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full font-label-sm text-label-sm ${
                                u.goal === 'Muscle Gain'
                                  ? 'bg-tertiary-fixed text-on-tertiary-fixed'
                                  : u.goal === 'Maintenance'
                                  ? 'bg-surface-container-high text-on-surface-variant'
                                  : 'bg-secondary-container/60 text-on-secondary-container'
                              }`}
                            >
                              <span className="material-symbols-outlined text-[14px]">
                                {u.goal === 'Muscle Gain'
                                  ? 'fitness_center'
                                  : u.goal === 'Maintenance'
                                  ? 'balance'
                                  : 'trending_down'}
                              </span>
                              <span>{u.goalDetail}</span>
                            </div>
                          )}
                        </td>
                        <td className="py-4 px-4">
                          {u.caloriesTarget ? (
                            <div className="flex flex-col">
                              <span className="font-title-sm text-title-sm text-on-surface font-semibold">
                                {u.caloriesTarget.toLocaleString()} kcal
                              </span>
                              <span className="font-body-sm text-body-sm text-outline">
                                Current: {u.currentWeightKg} kg
                              </span>
                            </div>
                          ) : (
                            <span className="font-body-sm text-outline">—</span>
                          )}
                        </td>
                        <td className="py-4 px-4">
                          {u.status === 'Inactive' ? (
                            <span className="font-body-sm text-body-sm text-outline italic">
                              {u.inactiveNote}
                            </span>
                          ) : u.status === 'Suspended' ? (
                            <span className="font-body-sm text-body-sm text-error font-medium">
                              0 Days
                            </span>
                          ) : (
                            <div className="flex flex-col gap-1">
                              <div className="flex items-center gap-1 text-primary font-label-md text-label-md font-semibold">
                                <span className="material-symbols-outlined text-[16px]">
                                  local_fire_department
                                </span>
                                <span>{u.streakDays} Days Active</span>
                              </div>
                              {u.streakBadge && (
                                <span className="font-label-sm text-[10px] px-1.5 py-0.5 rounded bg-primary-fixed text-on-primary-fixed w-fit">
                                  {u.streakBadge}
                                </span>
                              )}
                            </div>
                          )}
                        </td>
                        <td className="py-4 px-4">
                          {u.status === 'Active' && (
                            <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-label-sm font-semibold">
                              <span className="w-1.5 h-1.5 rounded-full bg-primary animate-pulse" />
                              Active
                            </span>
                          )}
                          {u.status === 'Inactive' && (
                            <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-surface-container-high text-on-surface-variant font-label-sm text-label-sm font-semibold">
                              <span className="w-1.5 h-1.5 rounded-full bg-outline" />
                              Inactive
                            </span>
                          )}
                          {u.status === 'Suspended' && (
                            <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-error-container text-on-error-container font-label-sm text-label-sm font-semibold">
                              <span className="w-1.5 h-1.5 rounded-full bg-error" />
                              Suspended
                            </span>
                          )}
                        </td>
                        <td
                          className="py-4 px-4 text-right"
                          onClick={(e) => e.stopPropagation()}
                        >
                          <div className="flex items-center justify-end gap-1">
                            {u.status === 'Active' ? (
                              <button
                                type="button"
                                onClick={() => setDrawerUserId(u.id)}
                                className="px-2.5 py-1 rounded-lg bg-surface-container text-primary font-label-sm text-label-sm hover:bg-primary hover:text-on-primary transition-all cursor-pointer"
                              >
                                View Details
                              </button>
                            ) : (
                              <button
                                type="button"
                                onClick={() => handleToggleAccountStatus(u.id, 'Active')}
                                className="px-2.5 py-1 rounded-lg bg-primary/10 text-primary font-label-sm text-label-sm hover:bg-primary hover:text-on-primary transition-all cursor-pointer"
                              >
                                Activate
                              </button>
                            )}
                          </div>
                        </td>
                      </tr>
                    );
                  })}
                  {filteredUsers.length === 0 && (
                    <tr>
                      <td colSpan={8} className="py-12 text-center text-outline font-body-md">
                        No users match your active filters.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>

            <div className="px-space-md py-4 bg-surface-container-lowest flex flex-col sm:flex-row items-center justify-between gap-space-md border-t border-surface-container">
              <div className="font-body-sm text-body-sm text-on-surface-variant">
                Showing <span className="font-semibold text-on-surface">{filteredUsers.length}</span>{' '}
                of <span className="font-semibold text-on-surface">{users.length}</span> registered users
              </div>
            </div>
          </div>
        </div>

        {/* Contextual Slide-over Drawer / Inspector */}
        {drawerUser && (
          <div className="w-full xl:w-[420px] flex-shrink-0 bg-surface-container-lowest rounded-2xl shadow-xl border border-[#E2E8F0] p-space-lg flex flex-col gap-space-md sticky top-20">
            <div className="flex items-center justify-between pb-space-sm border-b border-surface-container">
              <div className="flex items-center gap-space-xs">
                <span
                  className={`px-2 py-0.5 rounded-full font-label-sm text-[11px] font-semibold ${
                    drawerUser.status === 'Suspended'
                      ? 'bg-error-container text-on-error-container'
                      : 'bg-primary-fixed text-on-primary-fixed'
                  }`}
                >
                  {drawerUser.status} Member
                </span>
                <span className="font-body-sm text-body-sm text-outline">ID {drawerUser.id}</span>
              </div>
              <button
                type="button"
                onClick={() => setDrawerUserId(null)}
                className="p-1 rounded-lg text-outline hover:text-on-surface hover:bg-surface-container transition-colors cursor-pointer"
                title="Close drawer"
              >
                <span className="material-symbols-outlined text-[20px]">close</span>
              </button>
            </div>

            <div className="flex items-start gap-space-md">
              <div className="relative">
                <SmartImage
                  src={drawerUser.avatar}
                  alt={drawerUser.name}
                  className="w-16 h-16 rounded-2xl object-cover shadow-md ring-2 ring-primary"
                  fallbackText={drawerUser.initials}
                  fallbackBg="bg-primary/10 text-primary text-lg"
                />
                <span className="absolute -bottom-1 -right-1 w-5 h-5 rounded-full bg-primary flex items-center justify-center text-on-primary">
                  <span className="material-symbols-outlined text-[12px]">verified</span>
                </span>
              </div>
              <div className="flex flex-col min-w-0">
                <h2 className="font-headline-sm text-headline-sm text-on-surface font-bold leading-tight">
                  {drawerUser.name}
                </h2>
                <span className="font-body-sm text-body-sm text-on-surface-variant truncate">
                  {drawerUser.email}
                </span>
                <span className="font-label-sm text-[11px] text-outline mt-1">
                  Joined {drawerUser.joined} ({drawerUser.joinedAgo})
                </span>
              </div>
            </div>

            <div className="grid grid-cols-3 gap-2 p-space-sm rounded-xl bg-surface-container-low text-center">
              <div className="flex flex-col">
                <span className="font-label-sm text-[11px] text-outline uppercase tracking-wider">
                  Age / Gender
                </span>
                <span className="font-title-sm text-title-sm text-on-surface font-semibold mt-0.5">
                  {drawerUser.age} • {drawerUser.gender}
                </span>
              </div>
              <div className="flex flex-col">
                <span className="font-label-sm text-[11px] text-outline uppercase tracking-wider">
                  Height
                </span>
                <span className="font-title-sm text-title-sm text-on-surface font-semibold mt-0.5">
                  {drawerUser.heightCm} cm
                </span>
              </div>
              <div className="flex flex-col">
                <span className="font-label-sm text-[11px] text-outline uppercase tracking-wider">
                  Current Wt
                </span>
                <span className="font-title-sm text-title-sm text-primary font-bold mt-0.5">
                  {drawerUser.currentWeightKg ? `${drawerUser.currentWeightKg} kg` : '—'}
                </span>
              </div>
            </div>

            {drawerUser.baselineWeightKg && drawerUser.targetWeightKg && drawerUser.currentWeightKg && (
              <div className="p-space-md rounded-xl bg-surface flex flex-col gap-2">
                <div className="flex items-center justify-between">
                  <span className="font-label-md text-label-md text-on-surface font-semibold">
                    Weight Journey
                  </span>
                  <span className="font-label-sm text-label-sm text-primary font-bold">
                    {(drawerUser.currentWeightKg - drawerUser.baselineWeightKg).toFixed(1)} kg
                  </span>
                </div>
                <div className="flex items-center justify-between text-outline font-body-sm text-[11px]">
                  <span>Baseline: {drawerUser.baselineWeightKg} kg</span>
                  <span>Target: {drawerUser.targetWeightKg} kg</span>
                </div>
                <div className="w-full h-2.5 bg-surface-container rounded-full overflow-hidden">
                  <div className="h-full bg-primary rounded-full" style={{ width: '52%' }} />
                </div>
              </div>
            )}

            {drawerUser.caloriesTarget && (
              <div className="flex flex-col gap-space-xs">
                <div className="flex items-center justify-between">
                  <span className="font-label-md text-label-md text-on-surface font-semibold">
                    Daily Calorie &amp; Macro Target
                  </span>
                  <span className="font-label-sm text-label-sm text-on-surface-variant">
                    {drawerUser.caloriesTarget.toLocaleString()} kcal/day
                  </span>
                </div>
                <div className="grid grid-cols-3 gap-2">
                  <div className="p-2.5 rounded-xl bg-surface-container-low flex flex-col">
                    <span className="font-label-sm text-[10px] text-outline uppercase font-semibold">
                      Protein
                    </span>
                    <span className="font-title-sm text-title-sm text-on-surface font-bold">
                      {drawerUser.proteinG}g
                    </span>
                  </div>
                  <div className="p-2.5 rounded-xl bg-surface-container-low flex flex-col">
                    <span className="font-label-sm text-[10px] text-outline uppercase font-semibold">
                      Carbs
                    </span>
                    <span className="font-title-sm text-title-sm text-on-surface font-bold">
                      {drawerUser.carbsG}g
                    </span>
                  </div>
                  <div className="p-2.5 rounded-xl bg-surface-container-low flex flex-col">
                    <span className="font-label-sm text-[10px] text-outline uppercase font-semibold">
                      Fats
                    </span>
                    <span className="font-title-sm text-title-sm text-on-surface font-bold">
                      {drawerUser.fatsG}g
                    </span>
                  </div>
                </div>
              </div>
            )}

            {drawerUser.recentMeals && drawerUser.recentMeals.length > 0 && (
              <div className="flex flex-col gap-2">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-1.5">
                    <span className="material-symbols-outlined text-tertiary text-[18px]">
                      auto_awesome
                    </span>
                    <span className="font-label-md text-label-md text-on-surface font-semibold">
                      Recent Vision Scans ({drawerUser.recentScansCount} total)
                    </span>
                  </div>
                </div>
                <div className="flex flex-col gap-2">
                  {drawerUser.recentMeals.map((meal) => (
                    <div
                      key={meal.name}
                      className="p-2.5 rounded-xl bg-surface flex items-center justify-between"
                    >
                      <div className="flex items-center gap-2.5">
                        <div className="w-9 h-9 rounded-lg bg-surface-container flex items-center justify-center text-primary">
                          <span className="material-symbols-outlined text-[20px]">{meal.icon}</span>
                        </div>
                        <div className="flex flex-col">
                          <span className="font-label-md text-label-md text-on-surface font-semibold">
                            {meal.name}
                          </span>
                          <span className="font-body-sm text-[11px] text-outline">
                            {meal.time} • Conf: {meal.confidence}
                          </span>
                        </div>
                      </div>
                      <span className="font-label-md text-label-md text-on-surface font-mono font-semibold">
                        {meal.kcal} kcal
                      </span>
                    </div>
                  ))}
                </div>
              </div>
            )}

            <div className="mt-auto pt-space-md border-t border-surface-container flex flex-col gap-2">
              <span className="font-label-sm text-label-sm uppercase tracking-wider text-outline">
                Account Governance
              </span>
              <div className="grid grid-cols-2 gap-2">
                <button
                  type="button"
                  onClick={() => showToast(`Password reset link sent to ${drawerUser.email}`)}
                  className="py-2.5 px-3 rounded-xl bg-surface text-on-surface font-label-md text-label-md hover:bg-surface-container-high transition-colors flex items-center justify-center gap-1.5 cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[18px] text-outline">
                    lock_reset
                  </span>
                  <span>Reset Password</span>
                </button>
                <button
                  type="button"
                  onClick={() => showToast(`Exported GDPR log bundle for ${drawerUser.id}`)}
                  className="py-2.5 px-3 rounded-xl bg-surface text-on-surface font-label-md text-label-md hover:bg-surface-container-high transition-colors flex items-center justify-center gap-1.5 cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[18px] text-outline">download</span>
                  <span>Export Logs</span>
                </button>
              </div>
              {drawerUser.status === 'Suspended' ? (
                <button
                  type="button"
                  onClick={() => handleToggleAccountStatus(drawerUser.id, 'Active')}
                  className="w-full py-2.5 px-3 rounded-xl bg-primary text-on-primary font-label-md text-label-md hover:bg-primary-container transition-all flex items-center justify-center gap-1.5 cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[18px]">check_circle</span>
                  <span>Reactivate Account</span>
                </button>
              ) : (
                <button
                  type="button"
                  onClick={() => handleToggleAccountStatus(drawerUser.id, 'Suspended')}
                  className="w-full py-2.5 px-3 rounded-xl bg-error-container text-on-error-container font-label-md text-label-md hover:bg-error hover:text-on-error transition-all flex items-center justify-center gap-1.5 cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[18px]">block</span>
                  <span>Suspend Account (Terms Review)</span>
                </button>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
