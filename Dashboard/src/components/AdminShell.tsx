import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { NavLink, useLocation, useNavigate } from 'react-router-dom';
import { SEARCHABLE_ENTITIES, type HeaderNotification } from '../data/mockData';
import { useAuth } from '../context/AuthContext';
import { useLanguage } from '../context/LanguageContext';
import { useToast } from '../context/ToastContext';
import { fetchAdminNotifications, fetchSidebarBadgeCounts } from '../services/adminApi';

interface NavItem {
  label: string;
  labelAr: string;
  to: string;
  icon: string;
  badge?: string;
  badgeClass?: string;
  pulse?: boolean;
  subtitle?: string;
}

const NAV_GROUPS: { title: string; titleAr: string; items: NavItem[] }[] = [
  {
    title: 'Core Overview',
    titleAr: 'النظرة العامة',
    items: [
      { label: 'Admin Dashboard', labelAr: 'لوحة التحكم', to: '/admin', icon: 'grid_view' },
      { label: 'Reports & Analytics', labelAr: 'التقارير والتحليلات', to: '/admin/reports-analytics', icon: 'trending_up' },
    ],
  },
  {
    title: 'User & Safety',
    titleAr: 'المستخدمون والأمان',
    items: [
      { label: 'User Management', labelAr: 'إدارة المستخدمين', to: '/admin/users', icon: 'group' },
      {
        label: 'Reports Management',
        labelAr: 'إدارة البلاغات',
        to: '/admin/reports-management',
        icon: 'flag',
        badge: '0 pending',
        badgeClass: 'bg-error-container text-on-error-container',
      },
      { label: 'Activity Logs', labelAr: 'سجل العمليات', to: '/admin/activity-logs', icon: 'description' },
    ],
  },
  {
    title: 'Food & Nutrition',
    titleAr: 'الغذاء والتغذية',
    items: [
      { label: 'Food & Products', labelAr: 'المنتجات الغذائية', to: '/admin/food-products', icon: 'restaurant' },
      {
        label: 'Product Submissions',
        labelAr: 'طلبات إضافة المنتجات',
        to: '/admin/product-submissions',
        icon: 'barcode_scanner',
        badge: '0 new',
        badgeClass: 'bg-secondary-container text-on-secondary-container',
      },
      { label: 'Nutrition Content', labelAr: 'الوجبات والوصفات', to: '/admin/nutrition-content', icon: 'menu_book' },
      { label: 'Meal Plans', labelAr: 'خطط الوجبات', to: '/admin/meal-plans', icon: 'calendar_today' },
      { label: 'Tips & Recommendations', labelAr: 'النصائح والتوصيات', to: '/admin/tips-recommendations', icon: 'lightbulb' },
    ],
  },
  {
    title: 'Engine & System',
    titleAr: 'الذكاء والنظام',
    items: [
      { label: 'AI Monitoring', labelAr: 'مراقبة الذكاء الاصطناعي', to: '/admin/ai-monitoring', icon: 'memory', pulse: true },
      { label: 'Roles & Permissions', labelAr: 'الأدوار والصلاحيات', to: '/admin/roles-permissions', icon: 'admin_panel_settings' },
      { label: 'System Settings', labelAr: 'إعدادات النظام', to: '/admin/system-settings', icon: 'settings' },
    ],
  },
];

const ROUTE_BREADCRUMB: Record<string, { domain: string; domainAr: string; page: string; pageAr: string }> = {
  '/admin': { domain: 'Core Overview', domainAr: 'النظرة العامة', page: 'Admin Dashboard', pageAr: 'لوحة التحكم' },
  '/admin/reports-analytics': { domain: 'Core Overview', domainAr: 'النظرة العامة', page: 'Reports & Analytics', pageAr: 'التقارير والتحليلات' },
  '/admin/users': { domain: 'User & Safety', domainAr: 'المستخدمون والأمان', page: 'User Management', pageAr: 'إدارة المستخدمين' },
  '/admin/reports-management': { domain: 'User & Safety', domainAr: 'المستخدمون والأمان', page: 'Reports Management', pageAr: 'إدارة البلاغات' },
  '/admin/activity-logs': { domain: 'User & Safety', domainAr: 'المستخدمون والأمان', page: 'Activity Logs', pageAr: 'سجل العمليات' },
  '/admin/food-products': { domain: 'Food & Nutrition', domainAr: 'الغذاء والتغذية', page: 'Food & Products', pageAr: 'المنتجات الغذائية' },
  '/admin/product-submissions': { domain: 'Food & Nutrition', domainAr: 'الغذاء والتغذية', page: 'Product Submissions', pageAr: 'طلبات إضافة المنتجات' },
  '/admin/nutrition-content': { domain: 'Food & Nutrition', domainAr: 'الغذاء والتغذية', page: 'Nutrition Content', pageAr: 'الوجبات والوصفات' },
  '/admin/meal-plans': { domain: 'Food & Nutrition', domainAr: 'الغذاء والتغذية', page: 'Meal Plans', pageAr: 'خطط الوجبات' },
  '/admin/tips-recommendations': { domain: 'Food & Nutrition', domainAr: 'الغذاء والتغذية', page: 'Tips & Recommendations', pageAr: 'النصائح والتوصيات' },
  '/admin/ai-monitoring': { domain: 'Engine & System', domainAr: 'الذكاء والنظام', page: 'AI Monitoring', pageAr: 'مراقبة الذكاء الاصطناعي' },
  '/admin/roles-permissions': { domain: 'Engine & System', domainAr: 'الذكاء والنظام', page: 'Roles & Permissions', pageAr: 'الأدوار والصلاحيات' },
  '/admin/system-settings': { domain: 'Engine & System', domainAr: 'الذكاء والنظام', page: 'System Settings', pageAr: 'إعدادات النظام' },
  '/admin/shell-architecture': { domain: 'Workspace', domainAr: 'مساحة العمل', page: 'Web Admin Shell Architecture', pageAr: 'معمارية الواجهة' },
  '/admin/mobile-profile-preview': { domain: 'Companion App', domainAr: 'تطبيق الموبايل', page: 'Mobile Profile & Settings', pageAr: 'معاينة بروفايل التطبيق' },
};

export function AdminShell({ children }: { children: React.ReactNode }) {
  const location = useLocation();
  const navigate = useNavigate();
  const { profile, signOut } = useAuth();
  const { lang, isRtl, toggleLang, t } = useLanguage();
  const { showToast } = useToast();

  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');
  const [notifOpen, setNotifOpen] = useState(false);
  const [profileOpen, setProfileOpen] = useState(false);
  const [notifications, setNotifications] = useState<HeaderNotification[]>([]);
  const [badgeCounts, setBadgeCounts] = useState({ pendingSubmissions: 0, pendingReports: 0 });
  const readIdsRef = useRef<Set<string>>(new Set());
  const lastFetchedAtRef = useRef<number>(0);

  const searchInputRef = useRef<HTMLInputElement>(null);
  const notifRef = useRef<HTMLDivElement>(null);
  const profileRef = useRef<HTMLDivElement>(null);

  const unreadCount = notifications.filter((n) => n.unread).length;
  const crumb = ROUTE_BREADCRUMB[location.pathname] ?? {
    domain: 'Workspace',
    domainAr: 'مساحة العمل',
    page: 'Console',
    pageAr: 'لوحة التحكم',
  };

  const refreshHeaderData = useCallback((force = false) => {
    const now = Date.now();
    if (!force && now - lastFetchedAtRef.current < 45_000) return;
    lastFetchedAtRef.current = now;
    void fetchSidebarBadgeCounts()
      .then((counts) => setBadgeCounts(counts))
      .catch(() => {});
    void fetchAdminNotifications()
      .then((items) =>
        setNotifications(
          items.map((item) =>
            readIdsRef.current.has(item.id) ? { ...item, unread: false } : item
          )
        )
      )
      .catch(() => {});
  }, []);

  useEffect(() => {
    refreshHeaderData(true);
    const timer = window.setInterval(() => refreshHeaderData(true), 60_000);
    return () => window.clearInterval(timer);
  }, [refreshHeaderData]);

  useEffect(() => {
    setSidebarOpen(false);
    setNotifOpen(false);
    setProfileOpen(false);
  }, [location.pathname]);

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        setSearchOpen((prev) => !prev);
      }
      if (e.key === 'Escape') {
        setSearchOpen(false);
        setNotifOpen(false);
        setProfileOpen(false);
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, []);

  useEffect(() => {
    if (searchOpen) {
      setTimeout(() => searchInputRef.current?.focus(), 40);
    } else {
      setSearchQuery('');
    }
  }, [searchOpen]);

  useEffect(() => {
    const onClickOutside = (e: MouseEvent) => {
      if (notifRef.current && !notifRef.current.contains(e.target as Node)) {
        setNotifOpen(false);
      }
      if (profileRef.current && !profileRef.current.contains(e.target as Node)) {
        setProfileOpen(false);
      }
    };
    document.addEventListener('mousedown', onClickOutside);
    return () => document.removeEventListener('mousedown', onClickOutside);
  }, []);

  const searchResults = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    if (!q) return SEARCHABLE_ENTITIES.slice(0, 8);
    return SEARCHABLE_ENTITIES.filter(
      (item) => item.label.toLowerCase().includes(q) || item.sub.toLowerCase().includes(q)
    );
  }, [searchQuery]);

  const markAllRead = () => {
    setNotifications((prev) =>
      prev.map((n) => {
        readIdsRef.current.add(n.id);
        return { ...n, unread: false };
      })
    );
    showToast('All system notifications marked as read.', 'info');
  };

  return (
    <div className="min-h-screen bg-surface text-on-surface flex">
      {/* Mobile Backdrop */}
      {sidebarOpen && (
        <div
          className="fixed inset-0 bg-inverse-surface/40 backdrop-blur-xs z-40 lg:hidden"
          onClick={() => setSidebarOpen(false)}
        />
      )}

      {/* Persistent 4-Domain Sidebar */}
      <aside
        className={`fixed top-0 h-screen w-72 bg-surface-container-lowest border-[#E2E8F0] shadow-[0_1px_8px_rgba(0,0,0,0.04)] z-50 flex flex-col justify-between overflow-y-auto transition-transform duration-200 ${
          isRtl
            ? `right-0 border-l ${sidebarOpen ? 'translate-x-0' : 'translate-x-full lg:translate-x-0'}`
            : `left-0 border-r ${sidebarOpen ? 'translate-x-0' : '-translate-x-full lg:translate-x-0'}`
        }`}
      >
        <div className="flex flex-col">
          {/* Brand Logo Header */}
          <div className="h-16 px-space-md flex items-center justify-between gap-space-sm border-b border-[#E2E8F0]/70">
            <button
              type="button"
              onClick={() => navigate('/admin')}
              className="flex items-center gap-space-sm text-left group"
            >
              <img
                src="/sehati_logo.png"
                alt="SEHATI Logo"
                className="w-9 h-9 rounded-xl object-contain shadow-sm shrink-0 bg-primary-fixed/20 p-0.5"
              />
              <div className="flex flex-col">
                <span className="font-title-sm text-title-sm text-on-surface leading-tight group-hover:text-primary transition-colors">
                  SEHATI
                </span>
                <span className="font-label-sm text-[10px] text-on-surface-variant uppercase tracking-wider leading-none">
                  Admin Console
                </span>
              </div>
            </button>
            <button
              type="button"
              onClick={() => navigate('/admin/shell-architecture')}
              title="Inspect Web Shell Architecture Spec"
              className="px-2 py-0.5 rounded-full bg-surface-container hover:bg-secondary-container hover:text-on-secondary-container text-on-surface-variant font-label-sm text-[10px] transition-colors cursor-pointer"
            >
              v2.4
            </button>
          </div>

          {/* Navigation Groups */}
          <nav className="flex flex-col gap-space-sm px-space-sm py-space-sm">
            {NAV_GROUPS.map((group) => (
              <div key={group.title} className="flex flex-col gap-1">
                <span className="px-space-sm pt-space-xs pb-1 font-label-sm text-[11px] uppercase tracking-wider text-outline">
                  {t(group.title, group.titleAr)}
                </span>
                {group.items.map((item) => (
                  <NavLink
                    key={item.to}
                    to={item.to}
                    end={item.to === '/admin'}
                    className={({ isActive }) =>
                      `flex items-center justify-between px-space-sm py-2 rounded-xl transition-all ${
                        isActive
                          ? 'bg-primary-container text-on-primary-container font-semibold shadow-sm'
                          : 'text-on-surface-variant hover:bg-surface-container-high hover:text-on-surface'
                      }`
                    }
                  >
                    {({ isActive }) => (
                      <>
                        <div className="flex items-center gap-space-sm min-w-0">
                          <span
                            className={`material-symbols-outlined text-[20px] ${
                              isActive ? 'text-on-primary-container' : ''
                            }`}
                          >
                            {item.icon}
                          </span>
                          <span className="font-body-md-medium text-body-md-medium truncate">
                            {t(item.label, item.labelAr)}
                          </span>
                        </div>
                        {(() => {
                          const liveBadge =
                            item.to === '/admin/reports-management'
                              ? `${badgeCounts.pendingReports} pending`
                              : item.to === '/admin/product-submissions'
                              ? `${badgeCounts.pendingSubmissions} new`
                              : item.badge;
                          if (!liveBadge) return null;
                          return (
                            <span
                              className={`px-2 py-0.5 rounded-full font-label-sm text-[11px] shrink-0 ${
                                isActive
                                  ? 'bg-white/20 text-white'
                                  : item.badgeClass ?? 'bg-surface-container text-on-surface'
                              }`}
                            >
                              {liveBadge}
                            </span>
                          );
                        })()}
                        {item.pulse && (
                          <span
                            className={`h-2 w-2 rounded-full animate-pulse shrink-0 ${
                              isActive ? 'bg-white' : 'bg-primary-fixed-dim'
                            }`}
                          />
                        )}
                      </>
                    )}
                  </NavLink>
                ))}
              </div>
            ))}
          </nav>
        </div>

        {/* Sidebar Footer Status */}
        <div className="p-space-sm mt-space-sm">
          <div className="p-space-sm rounded-xl bg-surface-container-low flex items-center justify-between border border-[#E2E8F0]/70">
            <div className="flex items-center gap-space-xs">
              <span className="h-2.5 w-2.5 rounded-full bg-primary inline-block" />
              <div className="flex flex-col">
                <span className="font-label-sm text-[11px] text-on-surface">System Active</span>
                <span className="font-body-sm text-[11px] text-on-surface-variant">
                  All Nodes Green
                </span>
              </div>
            </div>
            <button
              type="button"
              onClick={() => navigate('/admin/shell-architecture')}
              className="text-outline hover:text-primary transition-colors p-1 rounded-lg hover:bg-surface-container"
              title="Web Admin Shell Architecture & Docs"
            >
              <span className="material-symbols-outlined text-[20px]">help_outline</span>
            </button>
          </div>
        </div>
      </aside>

      {/* Main Content Wrapper */}
      <div
        className={`flex-1 min-h-screen flex flex-col bg-surface w-full ${
          isRtl ? 'lg:pr-72' : 'lg:pl-72'
        }`}
      >
        {/* Top Navigation Header */}
        <header
          className={`fixed top-0 left-0 right-0 h-16 bg-surface/85 backdrop-blur-xl border-b border-[#E2E8F0]/80 shadow-[0_1px_8px_rgba(0,0,0,0.04)] z-30 px-4 lg:px-space-lg flex items-center justify-between gap-space-md ${
            isRtl ? 'lg:right-72' : 'lg:left-72'
          }`}
        >
          <div className="flex items-center gap-3 min-w-0">
            <button
              type="button"
              onClick={() => setSidebarOpen(true)}
              className="lg:hidden p-2 rounded-xl text-on-surface-variant hover:bg-surface-container-high"
              aria-label="Open menu"
            >
              <span className="material-symbols-outlined text-[22px]">menu</span>
            </button>
            <div className="hidden sm:flex items-center gap-space-xs text-on-surface-variant font-body-sm truncate">
              <button
                type="button"
                onClick={() => navigate('/admin')}
                className="text-primary font-body-md-medium hover:underline cursor-pointer"
              >
                {t('SEHATI Admin', 'إدارة صحتي')}
              </button>
              <span className="material-symbols-outlined text-[16px]">chevron_right</span>
              <span className="text-on-surface-variant truncate">
                {t(crumb.domain, crumb.domainAr)}
              </span>
              <span className="material-symbols-outlined text-[16px]">chevron_right</span>
              <span className="text-on-surface font-body-md-medium truncate">
                {t(crumb.page, crumb.pageAr)}
              </span>
            </div>
          </div>

          {/* Search Bar Trigger */}
          <div className="flex-1 max-w-md mx-2 lg:mx-space-md">
            <button
              type="button"
              onClick={() => setSearchOpen(true)}
              className="w-full h-10 pl-3.5 pr-2.5 bg-surface-container-low hover:bg-surface-container border border-[#E2E8F0] rounded-xl flex items-center justify-between gap-2 text-left transition-colors cursor-pointer"
            >
              <div className="flex items-center gap-2 min-w-0">
                <span className="material-symbols-outlined text-outline text-[20px]">search</span>
                <span className="font-body-sm text-outline truncate">
                  {t('Search foods, users, audits, or logs...', 'ابحث عن المنتجات أو المستخدمين أو السجلات...')}
                </span>
              </div>
              <span className="hidden sm:inline-block px-2 py-0.5 rounded-md bg-surface-container-lowest font-label-sm text-[11px] text-on-surface-variant shadow-xs shrink-0">
                Ctrl + K
              </span>
            </button>
          </div>

          {/* Right Action Cluster */}
          <div className="flex items-center gap-2 sm:gap-space-sm shrink-0">
            <button
              type="button"
              onClick={toggleLang}
              className="inline-flex items-center gap-1.5 px-2.5 py-1.5 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] hover:border-primary/40 text-on-surface font-label-sm transition-colors cursor-pointer"
              title={t('Switch to Arabic', 'التبديل للإنجليزية')}
            >
              <span className="material-symbols-outlined text-[16px] text-primary">translate</span>
              <span>{lang === 'en' ? 'عربي' : 'EN'}</span>
            </button>

            <button
              type="button"
              onClick={() => navigate('/admin/ai-monitoring')}
              className="hidden xl:flex items-center gap-space-xs px-space-sm py-1.5 rounded-full bg-tertiary-fixed hover:bg-tertiary-fixed-dim/60 text-on-tertiary-fixed font-label-sm text-label-sm transition-colors cursor-pointer"
            >
              <span className="material-symbols-outlined text-[16px] text-tertiary">
                auto_awesome
              </span>
              <span>{t('Vision Engine Online', 'محرك الرؤية نشط')}</span>
            </button>

            {/* Notifications Popover */}
            <div className="relative" ref={notifRef}>
              <button
                type="button"
                onClick={() => {
                  setNotifOpen((p) => {
                    const next = !p;
                    if (next) refreshHeaderData(false);
                    return next;
                  });
                }}
                className="relative p-2 rounded-xl text-on-surface-variant hover:bg-surface-container-high hover:text-on-surface transition-colors cursor-pointer"
                title="System Notifications"
              >
                <span className="material-symbols-outlined text-[22px]">notifications</span>
                {unreadCount > 0 && (
                  <span className="absolute top-1 right-1 h-4 min-w-[16px] px-1 rounded-full bg-error text-on-error font-label-sm text-[10px] flex items-center justify-center">
                    {unreadCount}
                  </span>
                )}
              </button>

              {notifOpen && (
                <div className="absolute right-0 mt-2 w-80 sm:w-96 bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] overflow-hidden z-50">
                  <div className="px-4 py-3 bg-surface-container-low flex items-center justify-between border-b border-[#E2E8F0]">
                    <div className="flex items-center gap-2">
                      <span className="font-title-sm text-title-sm text-on-surface">
                        System Notifications
                      </span>
                      <span className="px-2 py-0.5 rounded-full bg-error-container text-on-error-container font-label-sm text-[10px]">
                        {unreadCount} unread
                      </span>
                    </div>
                    <button
                      type="button"
                      onClick={markAllRead}
                      className="font-label-sm text-[11px] text-primary hover:underline cursor-pointer"
                    >
                      Mark all read
                    </button>
                  </div>
                  <div className="max-h-80 overflow-y-auto divide-y divide-[#E2E8F0]/60">
                    {notifications.map((n) => (
                      <button
                        key={n.id}
                        type="button"
                        onClick={() => {
                          readIdsRef.current.add(n.id);
                          setNotifications((prev) =>
                            prev.map((item) =>
                              item.id === n.id ? { ...item, unread: false } : item
                            )
                          );
                          setNotifOpen(false);
                          navigate(n.route);
                        }}
                        className={`w-full text-left px-4 py-3 hover:bg-surface-container-low transition-colors flex items-start gap-3 cursor-pointer ${
                          n.unread ? 'bg-primary-fixed/10' : ''
                        }`}
                      >
                        <div
                          className={`w-8 h-8 rounded-lg flex items-center justify-center shrink-0 mt-0.5 ${
                            n.type === 'report'
                              ? 'bg-error-container text-on-error-container'
                              : n.type === 'submission'
                              ? 'bg-secondary-container text-on-secondary-container'
                              : n.type === 'ai'
                              ? 'bg-tertiary-fixed text-on-tertiary-fixed'
                              : 'bg-surface-container text-on-surface'
                          }`}
                        >
                          <span className="material-symbols-outlined text-[16px]">
                            {n.type === 'report'
                              ? 'flag'
                              : n.type === 'submission'
                              ? 'barcode_scanner'
                              : n.type === 'ai'
                              ? 'smart_toy'
                              : 'security'}
                          </span>
                        </div>
                        <div className="min-w-0 flex-1">
                          <div className="flex items-center justify-between gap-2">
                            <span className="font-label-sm text-on-surface truncate">
                              {n.title}
                            </span>
                            {n.unread && (
                              <span className="w-2 h-2 rounded-full bg-primary shrink-0" />
                            )}
                          </div>
                          <p className="font-body-sm text-on-surface-variant line-clamp-2 mt-0.5">
                            {n.detail}
                          </p>
                          <span className="font-body-sm text-[11px] text-outline mt-1 block">
                            {n.time}
                          </span>
                        </div>
                      </button>
                    ))}
                  </div>
                </div>
              )}
            </div>

            <button
              type="button"
              onClick={() => navigate('/admin/nutrition-content')}
              className="hidden sm:flex p-2 rounded-xl text-on-surface-variant hover:bg-surface-container-high hover:text-on-surface transition-colors cursor-pointer"
              title="Nutrition Library & Content"
            >
              <span className="material-symbols-outlined text-[22px]">menu_book</span>
            </button>

            {/* Admin Profile Dropdown */}
            <div className="relative" ref={profileRef}>
              <button
                type="button"
                onClick={() => setProfileOpen((p) => !p)}
                className="flex items-center gap-space-sm pl-space-xs border-l border-[#E2E8F0] hover:bg-surface-container-low rounded-xl py-1 pr-2 transition-colors cursor-pointer"
              >
                <div className="w-8 h-8 rounded-full bg-primary flex items-center justify-center">
                  <span className="material-symbols-outlined text-on-primary text-[18px]">
                    admin_panel_settings
                  </span>
                </div>
                <div className="hidden md:flex flex-col text-left">
                  <span className="font-label-md text-label-md text-on-surface leading-tight">
                    {profile?.fullName || 'System Admin'}
                  </span>
                  <span className="font-body-sm text-[11px] text-on-surface-variant leading-none">
                    {profile?.email || 'admin@sehati.app'}
                  </span>
                </div>
                <span className="material-symbols-outlined text-outline text-[18px]">
                  expand_more
                </span>
              </button>

              {profileOpen && (
                <div className="absolute right-0 mt-2 w-64 bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] p-2 z-50">
                  <div className="px-3 py-2 border-b border-[#E2E8F0] mb-1">
                    <p className="font-label-md text-on-surface">
                      {profile?.fullName || 'System Administrator'}
                    </p>
                    <p className="font-body-sm text-outline">
                      {profile?.roleName || 'Administrator'} • Supabase Auth
                    </p>
                  </div>
                  <button
                    type="button"
                    onClick={() => navigate('/')}
                    className="w-full px-3 py-2 rounded-xl hover:bg-surface-container-low text-left flex items-center gap-2.5 font-body-sm text-on-surface cursor-pointer"
                  >
                    <span className="material-symbols-outlined text-[18px] text-primary">
                      public
                    </span>
                    <span>Public Landing Page</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => navigate('/admin/system-settings')}
                    className="w-full px-3 py-2 rounded-xl hover:bg-surface-container-low text-left flex items-center gap-2.5 font-body-sm text-on-surface cursor-pointer"
                  >
                    <span className="material-symbols-outlined text-[18px] text-primary">
                      settings
                    </span>
                    <span>System Settings</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => navigate('/admin/roles-permissions')}
                    className="w-full px-3 py-2 rounded-xl hover:bg-surface-container-low text-left flex items-center gap-2.5 font-body-sm text-on-surface cursor-pointer"
                  >
                    <span className="material-symbols-outlined text-[18px] text-secondary">
                      verified_user
                    </span>
                    <span>Roles &amp; Permissions</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => navigate('/admin/mobile-profile-preview')}
                    className="w-full px-3 py-2 rounded-xl hover:bg-surface-container-low text-left flex items-center gap-2.5 font-body-sm text-on-surface cursor-pointer"
                  >
                    <span className="material-symbols-outlined text-[18px] text-tertiary">
                      smartphone
                    </span>
                    <span>Mobile Profile Settings View</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => navigate('/admin/shell-architecture')}
                    className="w-full px-3 py-2 rounded-xl hover:bg-surface-container-low text-left flex items-center gap-2.5 font-body-sm text-on-surface cursor-pointer"
                  >
                    <span className="material-symbols-outlined text-[18px] text-outline">
                      desktop_windows
                    </span>
                    <span>Shell Architecture Spec</span>
                  </button>
                  <div className="border-t border-[#E2E8F0] mt-1 pt-1">
                    <button
                      type="button"
                      onClick={async () => {
                        setProfileOpen(false);
                        await signOut();
                        showToast('Signed out of Admin Console.', 'info');
                        navigate('/login', { replace: true });
                      }}
                      className="w-full px-3 py-2 rounded-xl hover:bg-error-container/40 text-left flex items-center gap-2.5 font-body-sm text-error cursor-pointer"
                    >
                      <span className="material-symbols-outlined text-[18px]">logout</span>
                      <span>Sign Out</span>
                    </button>
                  </div>
                </div>
              )}
            </div>
          </div>
        </header>

        {/* Main Viewport */}
        <main className="w-full pt-16 bg-surface flex-1">{children}</main>
      </div>

      {/* Global Command Search Modal (Ctrl+K) */}
      {searchOpen && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex items-start justify-center pt-20 p-4"
          onClick={() => setSearchOpen(false)}
        >
          <div
            className="bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] w-full max-w-xl overflow-hidden"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center gap-3 px-4 py-3 border-b border-[#E2E8F0]">
              <span className="material-symbols-outlined text-primary text-[22px]">search</span>
              <input
                ref={searchInputRef}
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                placeholder="Jump to module, user, food barcode, report, or AI error..."
                className="flex-1 bg-transparent text-on-surface font-body-md focus:outline-none placeholder:text-outline"
              />
              <kbd className="px-2 py-0.5 rounded bg-surface-container text-outline font-mono text-[11px]">
                ESC
              </kbd>
            </div>
            <div className="max-h-80 overflow-y-auto p-2 flex flex-col gap-1">
              {searchResults.length === 0 ? (
                <div className="py-8 text-center text-outline font-body-sm">
                  No matching SEHATI records found for "{searchQuery}".
                </div>
              ) : (
                searchResults.map((item) => (
                  <button
                    key={item.label}
                    type="button"
                    onClick={() => {
                      setSearchOpen(false);
                      navigate(item.route);
                    }}
                    className="w-full px-3 py-2.5 rounded-xl hover:bg-surface-container-low flex items-center justify-between gap-3 text-left transition-colors cursor-pointer"
                  >
                    <div className="flex items-center gap-3 min-w-0">
                      <div className="w-8 h-8 rounded-lg bg-surface-container flex items-center justify-center text-primary shrink-0">
                        <span className="material-symbols-outlined text-[18px]">{item.icon}</span>
                      </div>
                      <div className="min-w-0">
                        <p className="font-label-md text-on-surface truncate">{item.label}</p>
                        <p className="font-body-sm text-outline truncate">{item.sub}</p>
                      </div>
                    </div>
                    <span className="material-symbols-outlined text-outline text-[18px]">
                      arrow_forward
                    </span>
                  </button>
                ))
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
