import React, { useEffect, useMemo, useState } from 'react';
import { useToast } from '../context/ToastContext';
import {
  createGlobalRecommendation,
  fetchRecommendations,
} from '../services/adminApi';

interface TipItem {
  id: string;
  title: string;
  desc: string;
  category: 'Healthy Alternatives' | 'Meal Nudge' | 'Daily Wisdom';
  trigger: string;
  goal: string;
  engagement: string;
  helpful: string;
  status: 'Active' | 'Paused';
  icon: string;
  iconCls: string;
}

const INITIAL_TIPS: TipItem[] = [
  {
    id: 't1',
    title: 'Smart Swap: Greek Yogurt for Sour Cream',
    desc: 'Boost protein by 9g and cut saturated fat by 65% in dips and sauces.',
    category: 'Healthy Alternatives',
    trigger: 'High Saturated Fat',
    goal: 'All Goals',
    engagement: '84%',
    helpful: '1,420 helpful',
    status: 'Active',
    icon: 'swap_horiz',
    iconCls: 'bg-secondary-container text-on-secondary-container',
  },
  {
    id: 't2',
    title: 'Post-Workout Protein Timing',
    desc: 'Fuel muscle recovery by adding 20-30g protein within 45 minutes of training.',
    category: 'Meal Nudge',
    trigger: 'Post-Workout > 45m',
    goal: 'Muscle Gain',
    engagement: '78%',
    helpful: '892 helpful',
    status: 'Active',
    icon: 'fitness_center',
    iconCls: 'bg-tertiary-fixed text-on-tertiary-fixed',
  },
  {
    id: 't3',
    title: 'Hydration Boost Before Calorie Decisions',
    desc: 'Drink a full 350ml glass of water before starting your morning meal log.',
    category: 'Daily Wisdom',
    trigger: 'Morning (8:00 AM)',
    goal: 'Weight Loss',
    engagement: '71%',
    helpful: '2,109 helpful',
    status: 'Active',
    icon: 'water_drop',
    iconCls: 'bg-surface-container-high text-primary',
  },
  {
    id: 't4',
    title: 'Sodium Awareness on Packaged Meals',
    desc: 'Notice high sodium? Counterbalance with extra potassium-rich greens.',
    category: 'Meal Nudge',
    trigger: 'Sodium > 800mg',
    goal: 'Heart Healthy',
    engagement: '65%',
    helpful: '643 helpful',
    status: 'Active',
    icon: 'warning',
    iconCls: 'bg-error-container text-on-error-container',
  },
  {
    id: 't5',
    title: 'High-Volume Veggies for Calorie Deficits',
    desc: 'Use cauliflower rice or zucchini spirals to stay full on limited calories.',
    category: 'Healthy Alternatives',
    trigger: 'Remaining < 300 kcal',
    goal: 'Weight Loss',
    engagement: '89%',
    helpful: '3,890 helpful',
    status: 'Active',
    icon: 'eco',
    iconCls: 'bg-secondary-container text-on-secondary-container',
  },
];

export function TipsRecommendationsPage() {
  const { showToast } = useToast();
  const [tips, setTips] = useState<TipItem[]>([]);
  const [catTab, setCatTab] = useState('All Tips');
  const [search, setSearch] = useState('');
  const [triggerFilter, setTriggerFilter] = useState('All');
  const [statusFilter, setStatusFilter] = useState('All');
  const [checkedIds, setCheckedIds] = useState<string[]>([]);
  const [selectedId, setSelectedId] = useState('');
  const [addOpen, setAddOpen] = useState(false);
  const [newTitle, setNewTitle] = useState('');
  const [newDesc, setNewDesc] = useState('');

  useEffect(() => {
    let active = true;
    fetchRecommendations()
      .then((rows) => {
        if (!active) return;
        const mapped: TipItem[] = rows.map((r) => ({
          id: r.id,
          title: r.title,
          desc: r.description,
          category:
            r.category.includes('swap') || r.category.includes('alternative')
              ? 'Healthy Alternatives'
              : r.category.includes('nudge')
              ? 'Meal Nudge'
              : 'Daily Wisdom',
          trigger: r.reason || (r.isGlobal ? 'Global Tip' : 'Personalized'),
          goal: 'All Goals',
          engagement: 'Live',
          helpful: r.isGlobal ? 'Global' : 'User-specific',
          status: 'Active',
          icon: 'lightbulb',
          iconCls: 'bg-primary-fixed text-on-primary-fixed',
        }));
        setTips(mapped);
        if (mapped.length > 0) setSelectedId((prev) => prev || mapped[0].id);
      })
      .catch((err) => {
        if (active) showToast(`Failed to load recommendations: ${String(err)}`, 'error');
      });
    return () => {
      active = false;
    };
  }, [showToast]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return tips.filter((t) => {
      if (catTab === 'Daily Nutrition Wisdom' && t.category !== 'Daily Wisdom') return false;
      if (catTab === 'Contextual Meal Nudges' && t.category !== 'Meal Nudge') return false;
      if (catTab === 'Healthy Alternatives & Swaps' && t.category !== 'Healthy Alternatives')
        return false;
      if (catTab === 'Hydration & Habits') {
        const haystack = `${t.title} ${t.desc} ${t.trigger}`.toLowerCase();
        if (!haystack.includes('hydration') && !haystack.includes('water')) return false;
      }
      if (triggerFilter !== 'All' && t.trigger !== triggerFilter) return false;
      if (statusFilter !== 'All' && t.status !== statusFilter) return false;
      if (q && !t.title.toLowerCase().includes(q) && !t.desc.toLowerCase().includes(q)) return false;
      return true;
    });
  }, [tips, catTab, search, triggerFilter, statusFilter]);

  const catCount = (tab: string) => {
    if (tab === 'All Tips') return tips.length;
    return tips.filter((t) => {
      if (tab === 'Daily Nutrition Wisdom') return t.category === 'Daily Wisdom';
      if (tab === 'Contextual Meal Nudges') return t.category === 'Meal Nudge';
      if (tab === 'Healthy Alternatives & Swaps') return t.category === 'Healthy Alternatives';
      if (tab === 'Hydration & Habits') {
        const haystack = `${t.title} ${t.desc} ${t.trigger}`.toLowerCase();
        return haystack.includes('hydration') || haystack.includes('water');
      }
      return true;
    }).length;
  };

  const toggleChecked = (id: string) =>
    setCheckedIds((prev) => (prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id]));

  const activeTip = tips.find((t) => t.id === selectedId) ?? tips[0];

  const handleAddTip = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newTitle.trim()) return;
    try {
      await createGlobalRecommendation({
        category: 'daily_wisdom',
        title: newTitle.trim(),
        description: newDesc.trim() || 'Smart contextual recommendation delivered in-app.',
        reason: 'Published from SEHATI Admin Console',
      });
      const rows = await fetchRecommendations();
      const mapped: TipItem[] = rows.map((r) => ({
        id: r.id,
        title: r.title,
        desc: r.description,
        category:
          r.category.includes('swap') || r.category.includes('alternative')
            ? 'Healthy Alternatives'
            : r.category.includes('nudge')
            ? 'Meal Nudge'
            : 'Daily Wisdom',
        trigger: r.reason || (r.isGlobal ? 'Global Tip' : 'Personalized'),
        goal: 'All Goals',
        engagement: 'Live',
        helpful: r.isGlobal ? 'Global' : 'User-specific',
        status: 'Active',
        icon: 'lightbulb',
        iconCls: 'bg-primary-fixed text-on-primary-fixed',
      }));
      setTips(mapped);
      if (mapped.length > 0) setSelectedId(mapped[0].id);
      setNewTitle('');
      setNewDesc('');
      setAddOpen(false);
      showToast(`Published "${newTitle.trim()}" to Supabase Recommendations.`);
    } catch (err) {
      showToast(`Failed to publish tip: ${String(err)}`, 'error');
    }
  };

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full gap-space-lg max-w-[1600px] mx-auto">
      {/* Header */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-space-md">
        <div className="flex flex-col gap-1">
          <div className="flex items-center gap-space-xs text-on-surface-variant font-body-sm">
            <span>SEHATI Admin</span>
            <span className="material-symbols-outlined text-[14px]">chevron_right</span>
            <span>Food &amp; Nutrition</span>
            <span className="material-symbols-outlined text-[14px]">chevron_right</span>
            <span className="text-primary font-body-md-medium">Tips &amp; Recommendations</span>
          </div>
          <div className="flex items-center gap-space-sm mt-0.5">
            <h1 className="font-headline-md text-on-surface tracking-tight">
              Tips &amp; Recommendations Curation
            </h1>
            <span className="px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-[11px] font-semibold">
              Live Rules Engine
            </span>
          </div>
          <p className="font-body-md text-on-surface-variant max-w-3xl">
            Manage smart daily coaching tips, contextual meal insights, behavioral nudges, and
            healthy food alternatives delivered by the SEHATI recommendation engine.
          </p>
        </div>

        <div className="flex items-center gap-space-sm shrink-0">
          <button
            type="button"
            onClick={() => showToast('Priority queue order synced to edge nodes.', 'info')}
            className="h-11 px-4 rounded-xl bg-surface-container-high hover:bg-surface-container-highest text-on-surface font-label-md flex items-center gap-2 shadow-sm cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">low_priority</span>
            <span>Re-order Queue</span>
          </button>
          <button
            type="button"
            onClick={() => setAddOpen(true)}
            className="h-11 px-5 rounded-xl bg-primary hover:bg-primary-container text-on-primary font-label-md flex items-center gap-2 shadow-md cursor-pointer"
          >
            <span className="material-symbols-outlined text-[20px]">add_circle</span>
            <span>+ Add New Tip / Nudge</span>
          </button>
        </div>
      </div>

      {/* KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-space-md">
        <div className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm border border-[#E2E8F0]/80">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              Rotation Queue
            </span>
            <span className="material-symbols-outlined text-primary">view_carousel</span>
          </div>
          <div className="mt-4 flex items-baseline gap-2">
            <span className="font-metric-display text-on-surface">142</span>
            <span className="font-label-md text-primary">Tips Active</span>
          </div>
          <span className="font-body-sm text-primary mt-2 block">+12 this week • 98.6% health</span>
        </div>

        <div className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm border border-[#E2E8F0]/80">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              User Engagement
            </span>
            <span className="material-symbols-outlined text-secondary">touch_app</span>
          </div>
          <div className="mt-4 flex items-baseline gap-2">
            <span className="font-metric-display text-on-surface">68.4%</span>
            <span className="font-body-md text-on-surface-variant">read rate</span>
          </div>
          <span className="font-body-sm text-secondary font-semibold mt-2 block">
            41.2k opens / day
          </span>
        </div>

        <div className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm border border-[#E2E8F0]/80">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              Contextual Rules
            </span>
            <span className="material-symbols-outlined text-tertiary">bolt</span>
          </div>
          <div className="mt-4 flex items-baseline gap-2">
            <span className="font-metric-display text-on-surface">24</span>
            <span className="font-label-md text-tertiary">Trigger Nodes</span>
          </div>
          <span className="font-body-sm text-on-surface-variant mt-2 block">
            Low-Protein • High Sodium
          </span>
        </div>

        <div className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm border border-[#E2E8F0]/80">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              Food Alternatives
            </span>
            <span className="material-symbols-outlined text-primary">sync_alt</span>
          </div>
          <div className="mt-4 flex items-baseline gap-2">
            <span className="font-metric-display text-on-surface">310</span>
            <span className="font-body-md text-on-surface-variant">swap pairs</span>
          </div>
          <span className="font-body-sm text-primary mt-2 block">92% nutrition parity</span>
        </div>
      </div>

      {/* Category & Search */}
      <div className="bg-surface-container-lowest p-space-md rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-sm">
        <div className="flex flex-wrap items-center gap-2 pb-2 border-b border-surface-container-high/60">
          {[
            'All Tips',
            'Daily Nutrition Wisdom',
            'Contextual Meal Nudges',
            'Healthy Alternatives & Swaps',
            'Hydration & Habits',
          ].map((c) => (
            <button
              key={c}
              type="button"
              onClick={() => setCatTab(c)}
              className={`inline-flex items-center gap-2 px-4 py-2 rounded-full font-label-md transition-colors cursor-pointer ${
                catTab === c
                  ? 'bg-primary-container text-on-primary-container shadow-sm'
                  : 'bg-surface-container-low text-on-surface hover:bg-surface-container'
              }`}
            >
              {c}
              <span
                className={`px-1.5 py-0.5 rounded-full font-label-sm text-[10px] ${
                  catTab === c ? 'bg-surface-container-lowest text-on-surface' : 'bg-surface-container text-on-surface-variant'
                }`}
              >
                {catCount(c)}
              </span>
            </button>
          ))}
        </div>

        <div className="grid grid-cols-1 md:grid-cols-12 gap-space-sm items-center">
          <div className="md:col-span-6 relative">
            <span className="material-symbols-outlined absolute left-3.5 top-1/2 -translate-y-1/2 text-outline text-[20px]">
              search
            </span>
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full h-11 pl-11 pr-4 bg-surface-container-low rounded-xl font-body-md text-on-surface placeholder:text-outline focus:outline-none"
              placeholder="Search tips by keyword, trigger condition, or dietary context..."
              type="text"
            />
          </div>
          <div className="md:col-span-3">
            <select
              value={triggerFilter}
              onChange={(e) => setTriggerFilter(e.target.value)}
              className="w-full h-11 px-3.5 bg-surface-container-low text-on-surface font-body-md rounded-xl cursor-pointer focus:outline-none"
            >
              <option value="All">Trigger: All Triggers</option>
              {[...new Set(tips.map((t) => t.trigger))].map((tr) => (
                <option key={tr} value={tr}>
                  Trigger: {tr}
                </option>
              ))}
            </select>
          </div>
          <div className="md:col-span-2">
            <select
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
              className="w-full h-11 px-3.5 bg-surface-container-low text-on-surface font-body-md rounded-xl cursor-pointer focus:outline-none"
            >
              <option value="All">Status: All</option>
              <option value="Active">Status: Active</option>
              <option value="Paused">Status: Paused</option>
            </select>
          </div>
          <div className="md:col-span-1 flex justify-end">
            <button
              type="button"
              onClick={() => showToast('Advanced rule filters opened (Demo mode).', 'info')}
              className="w-11 h-11 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
              aria-label="Advanced filters"
            >
              <span className="material-symbols-outlined text-[20px]">filter_list</span>
            </button>
          </div>
        </div>
      </div>

      {/* Main Split: Table + Live Mobile Simulation */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-space-lg items-start">
        <div className="lg:col-span-8 bg-surface-container-lowest rounded-xl shadow-sm border border-[#E2E8F0]/80 overflow-hidden">
          <div className="flex items-center justify-between px-4 py-3 border-b border-surface-container-high/40">
            <div className="flex items-center gap-2">
              <h2 className="font-title-sm text-on-surface">Curated Queue</h2>
              <span className="px-2 py-0.5 rounded-full bg-surface-container text-on-surface-variant font-label-sm text-[11px]">
                Displaying {filtered.length} of 142 items
              </span>
            </div>
            <div className="flex items-center gap-1">
              <button
                type="button"
                onClick={() => showToast('Queue exported as CSV.', 'success')}
                className="w-8 h-8 rounded-lg bg-surface hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
                aria-label="Export queue"
              >
                <span className="material-symbols-outlined text-[16px]">download</span>
              </button>
              <button
                type="button"
                onClick={() => showToast('Queue display settings opened (Demo mode).', 'info')}
                className="w-8 h-8 rounded-lg bg-surface hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
                aria-label="Queue settings"
              >
                <span className="material-symbols-outlined text-[16px]">tune</span>
              </button>
            </div>
          </div>

          {checkedIds.length > 0 && (
            <div className="flex items-center justify-between gap-2 px-4 py-2.5 bg-primary-fixed/20 border-b border-surface-container-high/40">
              <span className="font-label-md text-on-surface">
                <span className="inline-flex items-center justify-center min-w-6 h-6 px-1.5 rounded-full bg-primary text-on-primary font-label-sm text-[11px] mr-2">
                  {checkedIds.length}
                </span>
                item(s) selected
              </span>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => {
                    setTips((prev) =>
                      prev.map((item) =>
                        checkedIds.includes(item.id) ? { ...item, status: 'Active' } : item
                      )
                    );
                    showToast(`${checkedIds.length} tip(s) activated.`, 'success');
                    setCheckedIds([]);
                  }}
                  className="px-3 h-8 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-sm hover:bg-surface-container cursor-pointer"
                >
                  Activate Selected
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setTips((prev) =>
                      prev.map((item) =>
                        checkedIds.includes(item.id) ? { ...item, status: 'Paused' } : item
                      )
                    );
                    showToast(`${checkedIds.length} tip(s) paused.`, 'warning');
                    setCheckedIds([]);
                  }}
                  className="px-3 h-8 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-sm hover:bg-surface-container cursor-pointer"
                >
                  Pause Selected
                </button>
              </div>
            </div>
          )}

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-surface-container-low font-label-sm text-outline uppercase tracking-wider">
                  <th className="py-3 px-4 w-10">
                    <input
                      type="checkbox"
                      checked={filtered.length > 0 && checkedIds.length === filtered.length}
                      onChange={() =>
                        setCheckedIds(
                          checkedIds.length === filtered.length
                            ? []
                            : filtered.map((t) => t.id)
                        )
                      }
                      className="w-4 h-4 accent-[#006948] cursor-pointer"
                      aria-label="Select all visible tips"
                    />
                  </th>
                  <th className="py-3 px-3 min-w-[220px]">Tip &amp; Message Title</th>
                  <th className="py-3 px-3">Category</th>
                  <th className="py-3 px-3">Trigger Condition</th>
                  <th className="py-3 px-3">Target Goal</th>
                  <th className="py-3 px-3 text-right">Engagement</th>
                  <th className="py-3 px-3 text-center">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-surface-container-high/30 font-body-sm text-on-surface">
                {filtered.map((tip) => (
                  <tr
                    key={tip.id}
                    onClick={() => setSelectedId(tip.id)}
                    className={`cursor-pointer transition-colors ${
                      activeTip.id === tip.id
                        ? 'bg-primary-fixed/15'
                        : 'hover:bg-surface-container-low/50'
                    }`}
                  >
                    <td className="py-3.5 px-4" onClick={(e) => e.stopPropagation()}>
                      <input
                        type="checkbox"
                        checked={checkedIds.includes(tip.id)}
                        onChange={() => toggleChecked(tip.id)}
                        className="w-4 h-4 accent-[#006948] cursor-pointer"
                        aria-label={`Select ${tip.title}`}
                      />
                    </td>
                    <td className="py-3.5 px-3">
                      <div className="flex items-start gap-2.5">
                        <div
                          className={`w-8 h-8 rounded-lg flex items-center justify-center shrink-0 mt-0.5 ${tip.iconCls}`}
                        >
                          <span className="material-symbols-outlined text-[18px]">{tip.icon}</span>
                        </div>
                        <div className="min-w-0">
                          <span className="font-body-md-medium text-on-surface block truncate">
                            {tip.title}
                          </span>
                          <span className="text-on-surface-variant text-[12px] block truncate max-w-[260px]">
                            {tip.desc}
                          </span>
                        </div>
                      </div>
                    </td>
                    <td className="py-3.5 px-3 whitespace-nowrap">
                      <span className="px-2.5 py-1 rounded-md bg-secondary-container/40 text-on-secondary-container font-label-sm text-[11px]">
                        {tip.category}
                      </span>
                    </td>
                    <td className="py-3.5 px-3 whitespace-nowrap text-on-surface-variant">
                      {tip.trigger}
                    </td>
                    <td className="py-3.5 px-3 whitespace-nowrap">
                      <span className="px-2 py-0.5 rounded bg-surface-container text-on-surface-variant font-label-sm text-[11px]">
                        {tip.goal}
                      </span>
                    </td>
                    <td className="py-3.5 px-3 text-right">
                      <span className="font-label-md text-primary font-semibold block">
                        {tip.engagement}
                      </span>
                      <span className="text-[10px] text-on-surface-variant">{tip.helpful}</span>
                    </td>
                    <td className="py-3.5 px-3 text-center">
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          setTips((prev) =>
                            prev.map((item) =>
                              item.id === tip.id
                                ? { ...item, status: item.status === 'Active' ? 'Paused' : 'Active' }
                                : item
                            )
                          );
                        }}
                        className={`inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full font-label-sm text-[11px] font-semibold cursor-pointer ${
                          tip.status === 'Active'
                            ? 'bg-primary-fixed-dim/30 text-on-primary-fixed-variant'
                            : 'bg-surface-container text-outline'
                        }`}
                      >
                        <span
                          className={`w-1.5 h-1.5 rounded-full ${
                            tip.status === 'Active' ? 'bg-primary' : 'bg-outline'
                          }`}
                        />
                        {tip.status}
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <div className="flex items-center justify-between flex-wrap gap-2 px-4 py-3 border-t border-surface-container-high/40">
            <div className="flex items-center gap-2 font-body-sm text-on-surface-variant">
              <span>Rows per page:</span>
              <select className="h-8 px-2 bg-surface-container-low rounded-lg text-on-surface font-label-sm cursor-pointer focus:outline-none">
                <option>25</option>
                <option>50</option>
                <option>100</option>
              </select>
              <span>
                Showing 1-{filtered.length} of 142 recommendations
              </span>
            </div>
            <div className="flex items-center gap-1">
              <button
                type="button"
                onClick={() => showToast('You are already on page 1.', 'info')}
                className="w-9 h-9 rounded-lg bg-surface-container-low text-on-surface-variant flex items-center justify-center cursor-pointer"
                aria-label="Previous page"
              >
                <span className="material-symbols-outlined text-[18px]">chevron_left</span>
              </button>
              {[1, 2, 3].map((pg) => (
                <button
                  key={pg}
                  type="button"
                  onClick={() => showToast(`Page ${pg} is a demo placeholder.`, 'info')}
                  className={`w-9 h-9 rounded-lg font-label-sm cursor-pointer ${
                    pg === 1
                      ? 'bg-primary text-on-primary font-semibold shadow-sm'
                      : 'bg-surface-container-low text-on-surface-variant hover:bg-surface-container'
                  }`}
                >
                  {pg}
                </button>
              ))}
              <span className="px-1 font-label-sm text-outline">…</span>
              <button
                type="button"
                onClick={() => showToast('Page 6 is a demo placeholder.', 'info')}
                className="w-9 h-9 rounded-lg bg-surface-container-low text-on-surface-variant hover:bg-surface-container font-label-sm cursor-pointer"
              >
                6
              </button>
              <button
                type="button"
                onClick={() => showToast('Next page is a demo placeholder.', 'info')}
                className="w-9 h-9 rounded-lg bg-surface-container-low text-on-surface-variant flex items-center justify-center cursor-pointer"
                aria-label="Next page"
              >
                <span className="material-symbols-outlined text-[18px]">chevron_right</span>
              </button>
            </div>
          </div>
        </div>

        {/* Right: Mobile Feed Simulation */}
        {activeTip && (
          <div className="lg:col-span-4 bg-surface-container-lowest rounded-xl p-space-md shadow-sm border border-[#E2E8F0] flex flex-col gap-space-md sticky top-20">
            <div className="flex items-center justify-between pb-2 border-b border-surface-container-high/60">
              <div className="flex items-center gap-2">
                <span className="material-symbols-outlined text-[18px] text-tertiary">
                  smartphone
                </span>
                <span className="font-title-sm text-on-surface">Mobile Feed Simulation</span>
              </div>
              <span className="px-2 py-0.5 rounded-full bg-tertiary-fixed text-on-tertiary-fixed font-label-sm text-[10px]">
                iOS / Android v2.4
              </span>
            </div>

            <div className="bg-surface-container-high/40 p-4 rounded-2xl flex flex-col items-center">
              <div className="w-full max-w-[300px] bg-surface rounded-2xl shadow-md p-4 flex flex-col gap-3">
                <div className="flex items-center justify-between text-on-surface-variant font-label-sm text-[11px]">
                  <span className="font-semibold text-primary flex items-center gap-1">
                    <span className="material-symbols-outlined text-[14px]">auto_awesome</span>
                    SEHATI Nudge
                  </span>
                  <span>Just now</span>
                </div>
                <div className="flex items-start gap-3">
                  <div
                    className={`w-10 h-10 rounded-xl flex items-center justify-center shrink-0 ${activeTip.iconCls}`}
                  >
                    <span className="material-symbols-outlined text-[20px]">{activeTip.icon}</span>
                  </div>
                  <div>
                    <h4 className="font-title-sm text-on-surface leading-snug">{activeTip.title}</h4>
                    <p className="font-body-sm text-on-surface-variant mt-1">{activeTip.desc}</p>
                  </div>
                </div>
                <div className="flex items-center justify-between pt-2 border-t border-surface-container text-[11px]">
                  <span className="text-outline">Trigger: {activeTip.trigger}</span>
                  <button
                    type="button"
                    onClick={() => showToast(`Simulated test push for "${activeTip.title}".`)}
                    className="px-2.5 py-1 rounded-lg bg-primary text-on-primary font-label-sm cursor-pointer"
                  >
                    Test Nudge
                  </button>
                </div>
              </div>
            </div>

            <div className="flex items-center justify-between font-body-sm text-on-surface-variant">
              <span>
                A/B Variant: <span className="text-on-surface font-medium">Copy Test A (Default)</span>
              </span>
              <button
                type="button"
                onClick={() => showToast('Previewing Variant B copy in the feed simulation.', 'info')}
                className="font-label-sm text-tertiary font-semibold hover:underline cursor-pointer"
              >
                Preview Variant B
              </button>
            </div>

            <div className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm border border-[#E2E8F0] flex flex-col gap-space-sm">
              <div className="flex items-start justify-between pb-2 border-b border-surface-container-high/60">
                <div className="flex items-center gap-2">
                  <span className="material-symbols-outlined text-[18px] text-primary">
                    account_tree
                  </span>
                  <span className="font-title-sm text-on-surface">Rule Logic Node #42</span>
                </div>
                <span className="px-2 py-0.5 rounded-full bg-surface-container text-outline font-label-sm text-[10px] uppercase">
                  Engine: FastEval
                </span>
              </div>

              <div className="bg-primary-fixed/20 rounded-xl p-3">
                <div className="flex items-center justify-between mb-1.5">
                  <span className="font-label-sm text-[10px] uppercase tracking-wider text-primary font-bold">
                    Condition 01 (IF)
                  </span>
                  <span className="font-label-sm text-[10px] text-on-surface-variant">
                    Telemetry: LogEvent
                  </span>
                </div>
                <code className="font-mono text-[11px] text-on-surface leading-relaxed block">
                  'logged_mealfat.saturated_g' &gt; 8.0g OR 'food_tags' contains "sour_cream"
                </code>
              </div>

              <div className="text-center">
                <span className="px-2.5 py-0.5 rounded-full bg-surface-container text-outline font-label-sm text-[10px] uppercase font-bold">
                  AND
                </span>
              </div>

              <div className="bg-primary-fixed/20 rounded-xl p-3">
                <div className="flex items-center justify-between mb-1.5">
                  <span className="font-label-sm text-[10px] uppercase tracking-wider text-primary font-bold">
                    Condition 02 (AND)
                  </span>
                  <span className="font-label-sm text-[10px] text-on-surface-variant">
                    User Profile
                  </span>
                </div>
                <code className="font-mono text-[11px] text-on-surface leading-relaxed block">
                  'user.daily_dairy_allergy' == false AND 'tipHistory.shown_last_48h' == 0
                </code>
              </div>

              <div className="bg-secondary-container/40 rounded-xl p-3">
                <div className="flex items-center justify-between mb-1.5">
                  <span className="font-label-sm text-[10px] uppercase tracking-wider text-on-secondary-container font-bold">
                    Action (THEN)
                  </span>
                  <span className="font-label-sm text-[10px] text-on-secondary-container">
                    Priority: 90 / 100
                  </span>
                </div>
                <p className="font-body-sm text-[12px] text-on-secondary-container">
                  Push notification modal with high-contrast macro comparison swap.
                </p>
              </div>

              <div className="flex items-center gap-2 pt-1">
                <button
                  type="button"
                  onClick={() =>
                    showToast('Dry-run executed with sample user profile: rule matched.', 'success')
                  }
                  className="flex-1 h-10 rounded-xl bg-surface-container-high hover:bg-surface-container-highest text-on-surface font-label-md flex items-center justify-center gap-1.5 cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[16px]">science</span>
                  Test with Sample User
                </button>
                <button
                  type="button"
                  onClick={() => showToast('Rule logic JSON copied to clipboard.', 'success')}
                  className="w-10 h-10 rounded-xl bg-surface hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
                  aria-label="Copy rule logic"
                >
                  <span className="material-symbols-outlined text-[18px]">content_copy</span>
                </button>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Category Impact & Acceptance */}
      <div className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm border border-[#E2E8F0]/80">
        <div className="flex items-start justify-between flex-wrap gap-2 mb-space-md">
          <div>
            <h2 className="font-title-md text-on-surface">
              Recommendation Category Impact &amp; Acceptance
            </h2>
            <p className="font-body-sm text-on-surface-variant mt-0.5">
              Live metrics of mobile users adopting recommended alternatives into active meal logs.
            </p>
          </div>
          <div className="flex items-center gap-4 font-label-sm text-on-surface-variant">
            <span className="flex items-center gap-1.5">
              <span className="w-3 h-3 rounded-sm bg-primary inline-block" />
              Accepted &amp; Logged
            </span>
            <span className="flex items-center gap-1.5">
              <span className="w-3 h-3 rounded-sm bg-surface-container-high inline-block" />
              Dismissed / Ignored
            </span>
          </div>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-space-md">
          {[
            { name: 'Greek Yogurt Swaps', pct: 84, weekly: '1,240 weekly replacements' },
            { name: 'Cauliflower Rice Substitutes', pct: 76, weekly: '940 weekly replacements' },
            { name: 'Sparkling Water for Soda', pct: 89, weekly: '2,810 weekly replacements' },
            { name: 'Almond Flour for White', pct: 62, weekly: '512 weekly replacements' },
          ].map((m) => (
            <div key={m.name} className="bg-surface-container-low/60 rounded-xl p-3 border border-[#E2E8F0]/60">
              <div className="flex items-start justify-between gap-2 mb-2">
                <span className="font-body-sm text-on-surface leading-snug">{m.name}</span>
                <span className="font-label-md text-primary font-bold whitespace-nowrap">
                  {m.pct}% Success
                </span>
              </div>
              <div className="h-1.5 w-full rounded-full bg-surface-container-high overflow-hidden mb-2">
                <div className="h-full rounded-full bg-primary" style={{ width: `${m.pct}%` }} />
              </div>
              <span className="font-body-sm text-[11px] text-on-surface-variant">{m.weekly}</span>
            </div>
          ))}
        </div>
      </div>

      {/* Add Tip Modal */}
      {addOpen && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex items-center justify-center p-4"
          onClick={() => setAddOpen(false)}
        >
          <form
            onSubmit={handleAddTip}
            onClick={(e) => e.stopPropagation()}
            className="bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] w-full max-w-md p-space-lg flex flex-col gap-space-md"
          >
            <div className="flex items-center justify-between">
              <h3 className="font-headline-sm text-on-surface">Add New Tip / Nudge</h3>
              <button
                type="button"
                onClick={() => setAddOpen(false)}
                className="p-1 rounded-lg text-outline hover:bg-surface-container cursor-pointer"
              >
                <span className="material-symbols-outlined">close</span>
              </button>
            </div>
            <div>
              <label className="block font-label-sm mb-1">Tip Title *</label>
              <input
                required
                value={newTitle}
                onChange={(e) => setNewTitle(e.target.value)}
                placeholder="e.g. Pair Iron-Rich Greens with Vitamin C"
                className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
              />
            </div>
            <div>
              <label className="block font-label-sm mb-1">Coaching Message</label>
              <textarea
                rows={3}
                value={newDesc}
                onChange={(e) => setNewDesc(e.target.value)}
                placeholder="Concise actionable nutrition tip..."
                className="w-full p-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
              />
            </div>
            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setAddOpen(false)}
                className="px-4 py-2 rounded-xl bg-surface-container text-on-surface font-label-md cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="px-4 py-2 rounded-xl bg-primary text-on-primary font-label-md cursor-pointer"
              >
                Add Tip
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
