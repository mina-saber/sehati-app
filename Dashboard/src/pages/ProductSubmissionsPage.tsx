import React, { useCallback, useEffect, useMemo, useState } from 'react';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import {
  approveProductSubmission,
  fetchProductSubmissions,
  formatRelativeTime,
  rejectProductSubmission,
  type LiveSubmissionRow,
} from '../services/adminApi';

interface SubmissionItem {
  id: string;
  title: string;
  submittedBy: string;
  upc: string;
  matchPct: number;
  type: 'Barcode Scan Upload' | 'Manual Nutrition Label' | 'Custom Recipe';
  status: 'Pending Review' | 'Approved' | 'Rejected' | 'Needs Clarification';
  img: string;
  labelImg: string;
  category: string;
  serving: string;
  kcal: number;
  protein: string;
  carbs: string;
  fat: string;
  badgeNote?: string;
}

const INITIAL_SUBMISSIONS: SubmissionItem[] = [
  {
    id: '#SUB-2024-8842',
    title: 'NutriCrunch Almond Protein Bar',
    submittedBy: 'Sarah Jenkins • 14 mins ago',
    upc: '08910472',
    matchPct: 94,
    type: 'Barcode Scan Upload',
    status: 'Pending Review',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuC0Qr5W9qzni1i0zxXiG7PaAbIJBkjwWpnaEmF_DC-UnJDPyW6j24B6-CMJCzaDc4Vjc9_hQ1eR5eRjpmk4zWqTCN2IdfvmKGRlNXb_SegSCPZ60e9qVrWTJk68JASbkJ8XqUU6hJgmH2CUqk6gSGBdXshctYhB6pLcdTHaMJ00DEVpaN5ZRJ4ZHDwyOpD4s6Up1f7vKAgZAvbJvzOreuBAGJ5nIuTxhrsctexyBACU',
    labelImg:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAAlkRR72S2kG5JM4M16iMb1iRyB0ScxwQlnNMRWxj2mQbAo8b_3aKvLHaJIw1tQLBZcp9llh9my5DuMdYXoITEDL7JHxfW3XndpiFxiuAGjETMMprVodiRQmUAJSlkU9HiRBAV4v_e6JRNhFvgB0LjCnlvUwV5OBF75eLJ-8NLjd9zjso_0FnZBJ01v8vm2w9dqsB3qzz2yL6YKYzklHkQ5WDjqZcG2aVFCcRsU2nn',
    category: 'Snack Bars & Healthy Bites',
    serving: '1 bar (50g)',
    kcal: 210,
    protein: '15.0g',
    carbs: '18.0g (Fiber 6g, Sugar 4g)',
    fat: '9.0g',
  },
  {
    id: '#SUB-2024-8839',
    title: 'Silk Unsweetened Oat Milk',
    submittedBy: 'User #US-4402 • 1 hr ago',
    upc: '40012948',
    matchPct: 97,
    type: 'Barcode Scan Upload',
    status: 'Pending Review',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAiIszOACPKzP_Oy5-7g-GTDioweaF5Ss0l3iklY30Wqxmd_V8brP8egxtQpZM8ZCkaaheBK7_VAzZ4EwZvMlIv7zgD-0UcSsLGWy_Fx3ZuVXsUqCvYQjPPLbDrcBDWX20FUoaLsZD6NG6uuOE3lfNNh53Tor4ZGamaMv2Cu9umU5IAG7BrtIbSkaZ4XJpRERv7P0MqNB9dRA6UNwMExlOBRAlp8vPRB-6TrkS2cnWo',
    labelImg:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAAlkRR72S2kG5JM4M16iMb1iRyB0ScxwQlnNMRWxj2mQbAo8b_3aKvLHaJIw1tQLBZcp9llh9my5DuMdYXoITEDL7JHxfW3XndpiFxiuAGjETMMprVodiRQmUAJSlkU9HiRBAV4v_e6JRNhFvgB0LjCnlvUwV5OBF75eLJ-8NLjd9zjso_0FnZBJ01v8vm2w9dqsB3qzz2yL6YKYzklHkQ5WDjqZcG2aVFCcRsU2nn',
    category: 'Dairy Alternatives',
    serving: '240ml (1 cup)',
    kcal: 60,
    protein: '2.0g',
    carbs: '9.0g (Fiber 1g, Sugar 0g)',
    fat: '1.5g',
  },
  {
    id: '#SUB-2024-8835',
    title: 'Matcha Green Tea Latte Mix',
    submittedBy: 'Elena R. • 3 hrs ago',
    upc: '61900241',
    matchPct: 78,
    type: 'Manual Nutrition Label',
    status: 'Pending Review',
    badgeNote: 'Low OCR Contrast',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCooC3s7_ecHN496RStSyLC1b34GEcuKJ-ZLKX-nQJb3AZJMfRgiLAqfeYrPNnhRqwA-53UC2VTf83N3MT5CsUecgMY_6DYw-Hxw-P7CpxCL7tXWtk4MnEiaoiAb2Hvu8pV5f757-gEm4_A6gb7Wokvfd4cfKI_-9f3pI4gdrS7owErUTsMS9DlqE4xCCByb7vFYso-THbmGxNCFx4tXdrcKWPXfcZt2BOy2hwG04rF',
    labelImg:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAAlkRR72S2kG5JM4M16iMb1iRyB0ScxwQlnNMRWxj2mQbAo8b_3aKvLHaJIw1tQLBZcp9llh9my5DuMdYXoITEDL7JHxfW3XndpiFxiuAGjETMMprVodiRQmUAJSlkU9HiRBAV4v_e6JRNhFvgB0LjCnlvUwV5OBF75eLJ-8NLjd9zjso_0FnZBJ01v8vm2w9dqsB3qzz2yL6YKYzklHkQ5WDjqZcG2aVFCcRsU2nn',
    category: 'Beverages & Teas',
    serving: '12g (1 scoop)',
    kcal: 45,
    protein: '1.5g',
    carbs: '9.0g (Sugar 6g)',
    fat: '0.5g',
  },
  {
    id: '#SUB-2024-8831',
    title: 'Whole Grain Sourdough Loaf',
    submittedBy: 'Marcus V. • 5 hrs ago',
    upc: '77291033',
    matchPct: 91,
    type: 'Custom Recipe',
    status: 'Pending Review',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDYb_-X2pyM06ydslkRJ06qm7oo69zDikFiG3dRmjVeO72ONR0dk-GSBP1mPhkKHWxFJY860rzzPvc_I0eP85uh0ZN-zbgNUN7FyRNpyJKUM8tjzvrFhTAAgh28m-bzeWR5DLfre-UlYEMRIA1scRBIv4LvSrYi-Il8PXcDCGNedM42W29O_4UpSsciRgjErPh8Zu1D7pjJXE0JzsfnkjvFiaPqzRjnGtc5h3YfQpTz',
    labelImg:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAAlkRR72S2kG5JM4M16iMb1iRyB0ScxwQlnNMRWxj2mQbAo8b_3aKvLHaJIw1tQLBZcp9llh9my5DuMdYXoITEDL7JHxfW3XndpiFxiuAGjETMMprVodiRQmUAJSlkU9HiRBAV4v_e6JRNhFvgB0LjCnlvUwV5OBF75eLJ-8NLjd9zjso_0FnZBJ01v8vm2w9dqsB3qzz2yL6YKYzklHkQ5WDjqZcG2aVFCcRsU2nn',
    category: 'Artisan Bakery',
    serving: '55g (1 slice)',
    kcal: 135,
    protein: '5.5g',
    carbs: '26.0g (Fiber 3.2g)',
    fat: '0.8g',
  },
];

export function ProductSubmissionsPage() {
  const { showToast } = useToast();
  const [items, setItems] = useState<SubmissionItem[]>([]);
  const [rawMap, setRawMap] = useState<Record<string, LiveSubmissionRow>>({});
  const [typeTab, setTypeTab] = useState('All');
  const [search, setSearch] = useState('');
  const [selectedId, setSelectedId] = useState('');
  const [notes, setNotes] = useState('');

  const loadSubmissions = useCallback(async () => {
    try {
      const rows = await fetchProductSubmissions();
      const map: Record<string, LiveSubmissionRow> = {};
      const mapped: SubmissionItem[] = rows.map((row) => {
        map[row.id] = row;
        const statusLabel: SubmissionItem['status'] =
          row.status === 'approved'
            ? 'Approved'
            : row.status === 'rejected'
            ? 'Rejected'
            : 'Pending Review';
        return {
          id: row.id,
          title: row.productName,
          submittedBy: `${row.submittedBy.slice(0, 8)} • ${formatRelativeTime(row.createdAt)}`,
          upc: row.barcode || 'N/A',
          matchPct: Math.round((row.ocrConfidence || 0.9) * 100),
          type: row.barcode ? 'Barcode Scan Upload' : 'Manual Nutrition Label',
          status: statusLabel,
          img: row.imageUrl || INITIAL_SUBMISSIONS[0].img,
          labelImg: row.imageUrl || INITIAL_SUBMISSIONS[0].labelImg,
          category: row.brand || 'Packaged Food',
          serving: `${row.servingDescription} (${row.servingGrams}g)`,
          kcal: row.calories,
          protein: `${row.proteinG}g`,
          carbs: `${row.carbsG}g`,
          fat: `${row.fatG}g`,
        };
      });
      setRawMap(map);
      setItems(mapped);
      if (mapped.length > 0) {
        setSelectedId((prev) => prev || mapped[0].id);
      }
    } catch (err) {
      showToast(`Failed to load submissions: ${String(err)}`, 'error');
    }
  }, [showToast]);

  useEffect(() => {
    void loadSubmissions();
  }, [loadSubmissions]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return items.filter((item) => {
      if (typeTab !== 'All' && item.type !== typeTab) return false;
      if (q && !item.title.toLowerCase().includes(q) && !item.upc.includes(q)) return false;
      return true;
    });
  }, [items, typeTab, search]);

  const active = items.find((i) => i.id === selectedId) ?? filtered[0] ?? items[0];

  const handleDecision = async (status: SubmissionItem['status']) => {
    if (!active) return;
    try {
      if (status === 'Approved') {
        const raw = rawMap[active.id];
        if (raw) await approveProductSubmission(raw, notes);
      } else if (status === 'Rejected') {
        await rejectProductSubmission(active.id, notes || 'Rejected by moderator.');
      }
      setItems((prev) => prev.map((i) => (i.id === active.id ? { ...i, status } : i)));
      showToast(
        `Submission ${active.title} marked as ${status}.`,
        status === 'Rejected' ? 'warning' : 'success'
      );
      setNotes('');
    } catch (err) {
      showToast(`Action failed: ${String(err)}`, 'error');
    }
  };

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full gap-space-lg max-w-[1600px] mx-auto">
      {/* Hero Header */}
      <div className="flex flex-col xl:flex-row xl:items-end justify-between gap-space-md pb-space-xs">
        <div className="flex flex-col gap-space-xs">
          <div className="flex items-center gap-space-xs">
            <span className="px-space-xs py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm">
              12 Awaiting Review
            </span>
            <span className="px-space-xs py-0.5 rounded-full bg-surface-container-high text-on-surface-variant font-label-sm">
              Illustrative Sample Data
            </span>
          </div>
          <h1 className="font-headline-md text-headline-md text-on-surface tracking-tight">
            Product Submissions Moderation
          </h1>
          <p className="font-body-md text-body-md text-on-surface-variant max-w-2xl">
            Review, moderate, and approve new food items, barcode photos, and packaging nutrition
            labels submitted by SEHATI mobile users.
          </p>
        </div>

        <div className="flex items-center gap-space-sm flex-wrap">
          <div className="flex items-center gap-2 px-space-md py-2 rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]">
            <span className="relative flex h-2.5 w-2.5">
              <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-primary opacity-75" />
              <span className="relative inline-flex rounded-full h-2.5 w-2.5 bg-primary" />
            </span>
            <span className="font-label-sm text-on-surface">Queue SLA: &lt; 24h</span>
          </div>
          <button
            type="button"
            onClick={() => showToast('Batch actions: select queue items to moderate together.', 'info')}
            className="h-10 px-space-md rounded-xl bg-primary-container text-on-primary-container hover:bg-primary font-label-md flex items-center gap-2 cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">checklist</span>
            <span>Batch Actions</span>
          </button>
          <button
            type="button"
            onClick={() => void loadSubmissions().then(() => showToast('Refreshed product submission queue.', 'info'))}
            className="h-10 px-space-md rounded-xl bg-surface-container text-on-surface hover:bg-surface-container-high font-label-md flex items-center gap-2 cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">sync</span>
            <span>Refresh Feed</span>
          </button>
        </div>
      </div>

      {/* Queue KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-space-md">
        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              Pending Review
            </span>
            <span className="material-symbols-outlined text-primary-container text-[24px]">
              pending_actions
            </span>
          </div>
          <div className="mt-space-md flex items-baseline gap-space-xs">
            <span className="font-metric-display text-metric-display text-on-surface">
              {items.filter((i) => i.status === 'Pending Review').length}
            </span>
            <span className="font-label-sm text-primary font-semibold">Submissions</span>
          </div>
          <span className="mt-space-sm font-body-sm text-on-surface-variant">
            Average turnaround: 3.4 hrs
          </span>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              Approved This Week
            </span>
            <span className="material-symbols-outlined text-primary text-[24px]">verified</span>
          </div>
          <div className="mt-space-md flex items-baseline gap-space-xs">
            <span className="font-metric-display text-metric-display text-on-surface">184</span>
            <span className="font-label-sm text-primary font-semibold">+18.2%</span>
          </div>
          <span className="mt-space-sm font-body-sm text-on-surface-variant">
            Added to global nutritional index
          </span>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              Rejection Rate
            </span>
            <span className="material-symbols-outlined text-error text-[24px]">
              published_with_changes
            </span>
          </div>
          <div className="mt-space-md flex items-baseline gap-space-xs">
            <span className="font-metric-display text-metric-display text-on-surface">6.2%</span>
            <span className="font-label-sm text-error font-semibold">-1.1% vs avg</span>
          </div>
          <span className="mt-space-sm font-body-sm text-on-surface-variant">
            Mostly blurry photos &amp; duplicates
          </span>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              Active Reviewers
            </span>
            <span className="material-symbols-outlined text-tertiary text-[24px]">
              support_agent
            </span>
          </div>
          <div className="mt-space-md flex items-baseline gap-space-xs">
            <span className="font-metric-display text-metric-display text-on-surface">3</span>
            <span className="font-label-sm text-tertiary font-semibold">Admins On-Duty</span>
          </div>
          <span className="mt-space-sm font-body-sm text-on-surface-variant">
            Queue load balanced
          </span>
        </div>
      </div>

      {/* Filter Bar */}
      <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col md:flex-row items-stretch md:items-center justify-between gap-space-md">
        <div className="flex items-center gap-space-xs overflow-x-auto">
          {['All', 'Barcode Scan Upload', 'Manual Nutrition Label', 'Custom Recipe'].map((t) => (
            <button
              key={t}
              type="button"
              onClick={() => setTypeTab(t)}
              className={`px-space-md py-2 rounded-full font-label-sm whitespace-nowrap cursor-pointer transition-colors ${
                typeTab === t
                  ? 'bg-primary-container text-on-primary-container shadow-sm'
                  : 'bg-surface-container text-on-surface-variant hover:text-on-surface'
              }`}
            >
              {t === 'All' ? `All Submissions (${items.length})` : t}
            </button>
          ))}
        </div>
        <div className="relative flex items-center w-full md:w-64">
          <span className="material-symbols-outlined absolute left-3 text-outline text-[18px]">
            search
          </span>
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full h-10 pl-9 pr-3 bg-surface-container rounded-xl font-body-sm text-on-surface placeholder:text-outline focus:outline-none"
            placeholder="Search item, barcode..."
            type="text"
          />
        </div>
      </div>

      {/* Dual-Pane Workspace */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-space-lg items-start">
        {/* Left Queue */}
        <div className="lg:col-span-5 flex flex-col gap-space-md">
          {filtered.length === 0 && (
            <div className="p-space-lg rounded-xl bg-surface-container-lowest border border-[#E2E8F0]/60 text-center font-body-sm text-outline">
              No product submissions in queue.
            </div>
          )}
          {filtered.map((item) => {
            const isSel = active?.id === item.id;
            return (
              <div
                key={item.id}
                onClick={() => setSelectedId(item.id)}
                className={`p-space-md rounded-xl bg-surface-container-lowest cursor-pointer transition-all relative overflow-hidden ${
                  isSel
                    ? 'shadow-md ring-2 ring-primary/30'
                    : 'shadow-sm hover:shadow-md border border-[#E2E8F0]/60'
                }`}
              >
                {isSel && <div className="absolute left-0 top-0 bottom-0 w-1.5 bg-primary" />}
                <div className="flex items-start justify-between gap-space-sm pl-2">
                  <div className="flex gap-space-sm min-w-0">
                    <SmartImage
                      src={item.img}
                      alt={item.title}
                      className="w-12 h-12 rounded-xl object-cover shrink-0"
                    />
                    <div className="flex flex-col min-w-0">
                      <span className="font-title-sm text-on-surface truncate">{item.title}</span>
                      <span className="font-body-sm text-on-surface-variant truncate">
                        Submitted by {item.submittedBy}
                      </span>
                      <div className="flex items-center gap-space-xs mt-1.5 flex-wrap">
                        <span className="px-2 py-0.5 rounded-md bg-surface-container font-label-sm text-outline">
                          UPC: {item.upc}
                        </span>
                        <span
                          className={`px-2 py-0.5 rounded-md font-label-sm ${
                            item.status === 'Approved'
                              ? 'bg-primary-fixed text-on-primary-fixed'
                              : item.status === 'Rejected'
                              ? 'bg-error-container text-on-error-container'
                              : 'bg-secondary-container text-on-secondary-container'
                          }`}
                        >
                          {item.status === 'Pending Review'
                            ? `${item.matchPct}% OCR Match`
                            : item.status}
                        </span>
                      </div>
                    </div>
                  </div>
                  <span className="material-symbols-outlined text-primary text-[20px]">
                    chevron_right
                  </span>
                </div>
              </div>
            );
          })}
        </div>

        {/* Right Moderation Workspace */}
        {active && (
          <div className="lg:col-span-7 flex flex-col gap-space-md">
            <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-md border border-[#E2E8F0] flex flex-col gap-space-lg">
              <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
                <div>
                  <div className="flex items-center gap-2 flex-wrap">
                    <span className="font-headline-sm text-on-surface">{active.title}</span>
                    <span className="px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm">
                      {active.status}
                    </span>
                  </div>
                  <p className="font-body-sm text-on-surface-variant mt-0.5">
                    ID: {active.id} • Category: {active.category}
                  </p>
                </div>
              </div>

              {/* Packaging Scan & OCR HUD */}
              <div className="rounded-xl bg-surface-container-low p-space-md flex flex-col gap-space-sm">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <span className="material-symbols-outlined text-tertiary text-[20px]">
                      photo_camera
                    </span>
                    <span className="font-title-sm text-on-surface">
                      Packaging Scan &amp; Optical Verification
                    </span>
                  </div>
                  <span className="px-2 py-1 rounded-full bg-surface-container-highest font-label-sm text-on-surface">
                    OCR {active.matchPct}% Fidelity
                  </span>
                </div>
                <div className="relative w-full h-64 rounded-xl overflow-hidden bg-inverse-surface flex items-center justify-center">
                  <SmartImage
                    src={active.labelImg}
                    alt="Nutrition Facts Label"
                    className="w-full h-full object-cover opacity-85"
                  />
                  <div className="absolute inset-0 p-4 pointer-events-none flex flex-col justify-between">
                    <div className="self-start mt-4 ml-4 px-2 py-1 rounded bg-tertiary/80 text-white font-label-sm text-[11px]">
                      Calories: {active.kcal} kcal ({active.matchPct}%)
                    </div>
                    <div className="self-center px-3 py-1.5 rounded bg-primary/80 text-white font-label-sm text-[11px]">
                      P {active.protein} | C {active.carbs} | F {active.fat}
                    </div>
                    <div className="self-end px-2 py-1 rounded bg-secondary/80 text-white font-label-sm text-[11px]">
                      UPC {active.upc} Checksum OK
                    </div>
                  </div>
                </div>
              </div>

              {/* Integrity Verification Cards */}
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-space-md">
                <div className="p-space-md rounded-xl bg-surface-container-low flex items-center gap-space-md">
                  <div className="w-10 h-10 rounded-xl bg-secondary-fixed text-on-secondary-fixed flex items-center justify-center shrink-0">
                    <span className="material-symbols-outlined text-[20px]">barcode_scanner</span>
                  </div>
                  <div className="flex flex-col">
                    <span className="font-title-sm text-on-surface">UPC Checksum Verified</span>
                    <span className="font-body-sm text-on-surface-variant">
                      Code: {active.upc} • GS1 Standards
                    </span>
                  </div>
                </div>
                <div className="p-space-md rounded-xl bg-surface-container-low flex items-center gap-space-md">
                  <div className="w-10 h-10 rounded-xl bg-primary-fixed text-on-primary-fixed flex items-center justify-center shrink-0">
                    <span className="material-symbols-outlined text-[20px]">grid_view</span>
                  </div>
                  <div className="flex flex-col">
                    <span className="font-title-sm text-on-surface">
                      No Duplicate in Global Index
                    </span>
                    <span className="font-body-sm text-on-surface-variant">
                      Unique entry across 1.4M foods
                    </span>
                  </div>
                </div>
              </div>

              {/* Nutritional Mapping Audit */}
              <div className="rounded-xl overflow-hidden bg-surface-container-low">
                <div className="grid grid-cols-12 px-space-md py-2.5 bg-surface-container font-label-sm text-outline uppercase tracking-wider">
                  <div className="col-span-4">Metric / Nutrient</div>
                  <div className="col-span-4">OCR Extracted</div>
                  <div className="col-span-4">Proposed DB Record</div>
                </div>
                {[
                  { label: 'Serving Size', val: active.serving },
                  { label: 'Calories', val: `${active.kcal} kcal` },
                  { label: 'Protein', val: active.protein },
                  { label: 'Total Carbohydrates', val: active.carbs },
                  { label: 'Total Fat', val: active.fat },
                ].map((row) => (
                  <div
                    key={row.label}
                    className="grid grid-cols-12 px-space-md py-3 items-center border-t border-surface-container font-body-sm"
                  >
                    <div className="col-span-4 font-label-md text-on-surface">{row.label}</div>
                    <div className="col-span-4 text-on-surface-variant">{row.val}</div>
                    <div className="col-span-4 text-primary font-medium flex items-center gap-1">
                      <span>{row.val}</span>
                      <span className="material-symbols-outlined text-primary text-[16px]">
                        check
                      </span>
                    </div>
                  </div>
                ))}
              </div>

              {/* Moderator Notes */}
              <div className="flex flex-col gap-space-xs">
                <label className="font-label-sm text-on-surface font-semibold">
                  Moderator Annotation &amp; QA Audit Log
                </label>
                <textarea
                  value={notes}
                  onChange={(e) => setNotes(e.target.value)}
                  className="w-full p-space-md bg-surface-container rounded-xl font-body-sm text-on-surface placeholder:text-outline focus:outline-none focus:ring-2 focus:ring-primary h-20 resize-none"
                  placeholder="Optional notes for user notification or internal database auditing..."
                />
              </div>

              {/* Action Bar */}
              <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-space-md">
                <div className="flex items-center gap-space-sm flex-wrap">
                  <button
                    type="button"
                    onClick={() => handleDecision('Rejected')}
                    className="h-11 px-space-md rounded-xl bg-error-container text-on-error-container hover:opacity-90 font-label-md flex items-center gap-2 cursor-pointer"
                  >
                    <span className="material-symbols-outlined text-[18px]">close</span>
                    <span>Reject</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => handleDecision('Needs Clarification')}
                    className="h-11 px-space-md rounded-xl bg-surface-container text-on-surface hover:bg-surface-container-high font-label-md flex items-center gap-2 cursor-pointer"
                  >
                    <span className="material-symbols-outlined text-[18px]">contact_support</span>
                    <span>Request Photo</span>
                  </button>
                </div>
                <button
                  type="button"
                  onClick={() => handleDecision('Approved')}
                  className="h-11 px-space-lg rounded-xl bg-primary text-on-primary hover:bg-primary-container font-label-md flex items-center justify-center gap-2 shadow-md cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[20px]">verified</span>
                  <span>Approve &amp; Publish to Global DB</span>
                </button>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Moderator Compliance Policy */}
      <div className="p-space-md rounded-xl bg-surface-container-low border border-[#E2E8F0]/60 flex items-start gap-space-md">
        <div className="w-10 h-10 rounded-xl bg-secondary-container text-on-secondary-container flex items-center justify-center shrink-0">
          <span className="material-symbols-outlined text-[20px]">policy</span>
        </div>
        <div className="flex flex-col gap-0.5">
          <span className="font-title-sm text-on-surface">Moderator Compliance Policy</span>
          <span className="font-body-sm text-on-surface-variant">
            Products approved with verified OCR scans automatically get distributed to all SEHATI
            mobile client meal-loggers within 60 seconds via edge CDN synchronization.
          </span>
        </div>
      </div>
    </div>
  );
}
