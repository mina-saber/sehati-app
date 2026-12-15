import React, { useEffect, useMemo, useState } from 'react';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import {
  createMealPlanTemplate,
  fetchMealPlanTemplates,
} from '../services/adminApi';

interface MealPlanTemplate {
  id: string;
  code: string;
  title: string;
  subtitle: string;
  badge: string;
  kcal: number;
  users: string;
  protein: { g: number; pct: number };
  carbs: { g: number; pct: number };
  fats: { g: number; pct: number };
  recipesCount: number;
  mealsPerDay: string;
  rating: string;
  icon: string;
  iconBg: string;
  dietary: string;
  goal: string;
}

const INITIAL_PLANS: MealPlanTemplate[] = [
  {
    id: 'p1',
    code: 'PLN-MED-802',
    title: 'High-Protein Mediterranean Cut',
    subtitle: 'Standardized 7-Day Cycle · Weight Loss Protocol',
    badge: 'Active In App',
    kcal: 1800,
    users: '12,400 active users',
    protein: { g: 140, pct: 31 },
    carbs: { g: 160, pct: 36 },
    fats: { g: 60, pct: 33 },
    recipesCount: 28,
    mealsPerDay: '4 Meals/day',
    rating: '4.9 Rating',
    icon: 'set_meal',
    iconBg: 'bg-primary/10 text-primary',
    dietary: 'Mediterranean',
    goal: 'Weight Loss',
  },
  {
    id: 'p2',
    code: 'PLN-HYP-410',
    title: 'Clean Bulk & Hypertrophy Foundation',
    subtitle: '14-Day Cycle · Muscle Building Surplus',
    badge: 'Active',
    kcal: 2600,
    users: '8,210 active users',
    protein: { g: 190, pct: 29 },
    carbs: { g: 290, pct: 45 },
    fats: { g: 75, pct: 26 },
    recipesCount: 42,
    mealsPerDay: '5 Meals/day',
    rating: '4.7 Rating',
    icon: 'fitness_center',
    iconBg: 'bg-orange-500/10 text-orange-600',
    dietary: 'High Protein',
    goal: 'Muscle Gain',
  },
  {
    id: 'p3',
    code: 'PLN-MET-190',
    title: 'Metabolic Balance & Calorie Deficit',
    subtitle: '7-Day Cycle · Rapid Loss & Blood Sugar Support',
    badge: 'Active',
    kcal: 1500,
    users: '7,120 active users',
    protein: { g: 110, pct: 30 },
    carbs: { g: 140, pct: 37 },
    fats: { g: 45, pct: 33 },
    recipesCount: 21,
    mealsPerDay: '3 Meals + 1 Snack',
    rating: '4.8 Rating',
    icon: 'balance',
    iconBg: 'bg-teal-500/10 text-secondary',
    dietary: 'Balanced Deficit',
    goal: 'Weight Loss',
  },
  {
    id: 'p4',
    code: 'PLN-PLT-504',
    title: 'Plant-Powered Endurance & Longevity',
    subtitle: 'Vegetarian Whole-Food · Cardiovascular Support',
    badge: 'Active',
    kcal: 2000,
    users: '4,720 active users',
    protein: { g: 100, pct: 20 },
    carbs: { g: 240, pct: 55 },
    fats: { g: 55, pct: 25 },
    recipesCount: 35,
    mealsPerDay: '4 Meals/day',
    rating: '4.6 Rating',
    icon: 'eco',
    iconBg: 'bg-emerald-500/10 text-primary',
    dietary: 'Plant-Based / Veg',
    goal: 'Maintenance',
  },
];

const DAY_MEALS = [
  {
    slot: 'Breakfast · 08:00',
    icon: 'wb_twilight',
    kcal: 420,
    name: 'Greek Yogurt Berry Parfait',
    desc: '0% Greek yogurt, blueberries, pumpkin seeds, raw honey',
    macros: 'P: 34g · C: 38g · F: 12g',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDMlwdQXgwAkg_5b5v38hsgHeFIXKk4tdVczT4cc7dTl3Gv85xQITK9LXOY-lzHbMJTJbyfi519PY-huim4StUM5y5WF45xIJKjaStEJhV4p9GHGc_Um6TGU_naZiROADlVKWkmB0Np58Z_Xlkl9IxaiMqzyauwyXdUUFatg7C5A3VfgTURu7cFM-G-04sh5EKMUjEjAUJjjBPZl2qQ0IO9rDNcLuYww5-terb7SoQS',
  },
  {
    slot: 'Lunch · 12:30',
    icon: 'sunny',
    kcal: 590,
    name: 'Grilled Salmon Quinoa Bowl',
    desc: 'Atlantic salmon, organic tri-color quinoa, spinach, olive oil',
    macros: 'P: 46g · C: 48g · F: 22g',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCiiJuuPwuMc6K63bjDiudeHS4W11H_cB_z5gkSuc9Lg_YTwz8NcShHUEQHgbpN_jsIOTu4jwBfcrGJn3i9ajpET-oS76vUDUeiu3R3MfBwQ0t_126aZE7r6an3IqMBeLM7M_WW1TGtUL-Dw10_ZDZEelODgpNnN1_-pzjXOPAXt-ctX84SdoniI65ohvCFxsKN0yq5BNlvM7mMpD0sEZg7MsLIdO_guEac0ljH2sWT',
  },
  {
    slot: 'Snack · 16:00',
    icon: 'bakery_dining',
    kcal: 250,
    name: 'Crisp Apple & Almond Butter',
    desc: 'Honeycrisp apple slices with 2 tbsp raw roasted almond butter',
    macros: 'P: 7g · C: 28g · F: 14g',
  },
  {
    slot: 'Dinner · 19:30',
    icon: 'nightlight',
    kcal: 540,
    name: 'Lemon Herb Chicken & Greens',
    desc: 'Free-range chicken breast, asparagus, steamed broccoli, herbs',
    macros: 'P: 53g · C: 18g · F: 12g',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCwvTKDUMH0mN_Wf3gLknS3VOdXjVkR2asBWzlNLR-N0oQoSKuXVlfYS8CP79MVI5KllrWAY9N3xby69A1dp85aOou45PcaCkezqvn96n2RIKEo0s2k02u75Z53PybZBllxIjm_iqLkX2hRvSRkOSYki-sujtK-yaWiUR-whHUz-WWSS89Y7rQSd8-Pv_P2BHAULP_GCcblNbOOCIVySOR8TFmUIAXC4cMPNxYMPXc-',
  },
];

export function MealPlansPage() {
  const { showToast } = useToast();
  const [plans, setPlans] = useState<MealPlanTemplate[]>([]);
  const [search, setSearch] = useState('');
  const [dietFilter, setDietFilter] = useState('All');
  const [goalFilter, setGoalFilter] = useState('All');
  const [kcalFilter, setKcalFilter] = useState('All');
  const [sortBy, setSortBy] = useState('subscribers');
  const [selectedPlanId, setSelectedPlanId] = useState('');
  const [activeDay, setActiveDay] = useState(1);
  const [createOpen, setCreateOpen] = useState(false);
  const [newTitle, setNewTitle] = useState('');
  const [newKcal, setNewKcal] = useState('1900');

  useEffect(() => {
    let active = true;
    fetchMealPlanTemplates()
      .then((rows) => {
        if (!active) return;
        const mapped: MealPlanTemplate[] = rows.map((r) => ({
          id: r.id,
          code: `PLN-${r.id.slice(0, 6).toUpperCase()}`,
          title: r.title,
          subtitle: r.description || `${r.dietaryPreset || 'Balanced'} · Live Template`,
          badge: 'Active In App',
          kcal: r.dailyCalorieTarget,
          users: 'Live DB Template',
          protein: { g: Math.round((r.dailyCalorieTarget * 0.3) / 4), pct: 30 },
          carbs: { g: Math.round((r.dailyCalorieTarget * 0.4) / 4), pct: 40 },
          fats: { g: Math.round((r.dailyCalorieTarget * 0.3) / 9), pct: 30 },
          recipesCount: 4,
          mealsPerDay: '4 Meals/day',
          rating: '5.0',
          icon: 'set_meal',
          iconBg: 'bg-primary/10 text-primary',
          dietary: r.dietaryPreset || 'Balanced',
          goal: 'Weight Loss',
        }));
        setPlans(mapped);
        if (mapped.length > 0) setSelectedPlanId((prev) => prev || mapped[0].id);
      })
      .catch((err) => {
        if (active) showToast(`Failed to load meal plans: ${String(err)}`, 'error');
      });
    return () => {
      active = false;
    };
  }, [showToast]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    const list = plans.filter((p) => {
      if (dietFilter !== 'All' && p.dietary !== dietFilter) return false;
      if (goalFilter !== 'All' && p.goal !== goalFilter) return false;
      if (kcalFilter === 'under1500' && p.kcal >= 1500) return false;
      if (kcalFilter === '1500-1800' && (p.kcal < 1500 || p.kcal > 1800)) return false;
      if (kcalFilter === '1800-2200' && (p.kcal < 1800 || p.kcal > 2200)) return false;
      if (kcalFilter === 'over2200' && p.kcal <= 2200) return false;
      if (
        q &&
        !p.title.toLowerCase().includes(q) &&
        !p.subtitle.toLowerCase().includes(q) &&
        !p.dietary.toLowerCase().includes(q)
      ) {
        return false;
      }
      return true;
    });
    return [...list].sort((a, b) => {
      if (sortBy === 'rating') return parseFloat(b.rating) - parseFloat(a.rating);
      if (sortBy === 'kcal') return a.kcal - b.kcal;
      const toNum = (s: string) => Number(s.replace(/[^0-9]/g, ''));
      return toNum(b.users) - toNum(a.users);
    });
  }, [plans, search, dietFilter, goalFilter, kcalFilter, sortBy]);

  const activePlan = plans.find((p) => p.id === selectedPlanId) ?? plans[0];

  const handleCreateTemplate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newTitle.trim()) return;
    const kcalVal = Number(newKcal) || 1900;
    try {
      await createMealPlanTemplate({
        title: newTitle.trim(),
        description: '7-Day Cycle · Created from Admin Console',
        dietaryPreset: 'High Protein',
        dailyCalorieTarget: kcalVal,
      });
      const rows = await fetchMealPlanTemplates();
      const mapped: MealPlanTemplate[] = rows.map((r) => ({
        id: r.id,
        code: `PLN-${r.id.slice(0, 6).toUpperCase()}`,
        title: r.title,
        subtitle: r.description || `${r.dietaryPreset || 'Balanced'} · Live Template`,
        badge: 'Active In App',
        kcal: r.dailyCalorieTarget,
        users: 'Live DB Template',
        protein: { g: Math.round((r.dailyCalorieTarget * 0.3) / 4), pct: 30 },
        carbs: { g: Math.round((r.dailyCalorieTarget * 0.4) / 4), pct: 40 },
        fats: { g: Math.round((r.dailyCalorieTarget * 0.3) / 9), pct: 30 },
        recipesCount: 4,
        mealsPerDay: '4 Meals/day',
        rating: '5.0',
        icon: 'set_meal',
        iconBg: 'bg-primary/10 text-primary',
        dietary: r.dietaryPreset || 'Balanced',
        goal: 'Weight Loss',
      }));
      setPlans(mapped);
      if (mapped.length > 0) setSelectedPlanId(mapped[0].id);
      setNewTitle('');
      setCreateOpen(false);
      showToast(`Saved meal plan template "${newTitle.trim()}" to Supabase.`);
    } catch (err) {
      showToast(`Failed to create meal plan: ${String(err)}`, 'error');
    }
  };

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full max-w-[1600px] mx-auto">
      {/* Header */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-space-md mb-space-lg">
        <div className="flex flex-col">
          <div className="flex items-center gap-space-xs text-outline font-label-sm uppercase tracking-wider mb-1">
            <span>Food &amp; Nutrition</span>
            <span className="material-symbols-outlined text-[14px]">chevron_right</span>
            <span className="text-primary font-semibold">Meal Plans</span>
          </div>
          <div className="flex items-center gap-space-sm flex-wrap">
            <h1 className="font-headline-md text-headline-md text-on-surface">
              Meal Plans Management
            </h1>
            <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-[11px] font-semibold">
              <span className="material-symbols-outlined text-[13px]">dataset</span>
              Sample Data Mode
            </span>
            <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-tertiary-fixed text-on-tertiary-fixed font-label-sm text-[11px]">
              <span className="material-symbols-outlined text-[13px] text-tertiary">psychology</span>
              Vision AI Engine Sync
            </span>
          </div>
          <p className="font-body-md text-on-surface-variant mt-1 max-w-3xl">
            Create, curate, and configure standardized meal plan templates and AI baseline dietary
            frameworks for SEHATI users across metabolic targets.
          </p>
        </div>
        <div className="flex items-center gap-space-sm shrink-0">
          <button
            type="button"
            onClick={() => showToast('Exported 28 Meal Plan templates as JSON.')}
            className="inline-flex items-center justify-center gap-space-xs px-4 h-[44px] rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface hover:bg-surface-container-high font-label-md shadow-sm cursor-pointer"
          >
            <span className="material-symbols-outlined text-[20px] text-on-surface-variant">
              file_download
            </span>
            Export Library
          </button>
          <button
            type="button"
            onClick={() => setCreateOpen(true)}
            className="inline-flex items-center justify-center gap-space-xs px-5 h-[44px] rounded-xl bg-primary text-on-primary hover:bg-primary/90 font-label-md shadow-md cursor-pointer"
          >
            <span className="material-symbols-outlined text-[20px]">add</span>
            Create Meal Plan Template
          </button>
        </div>
      </div>

      {/* KPI Row */}
      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-space-md mb-space-lg">
        <div className="bg-surface-container-lowest rounded-2xl p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm text-outline uppercase tracking-wider block mb-1">
                Active Plan Templates
              </span>
              <div className="flex items-baseline gap-2">
                <span className="font-metric-display text-on-surface">{24 + plans.length}</span>
                <span className="font-label-sm text-primary font-semibold">+3 this mo</span>
              </div>
            </div>
            <div className="w-10 h-10 rounded-xl bg-surface-container flex items-center justify-center text-primary">
              <span className="material-symbols-outlined text-[22px]">calendar_month</span>
            </div>
          </div>
          <span className="mt-4 font-body-sm text-on-surface-variant">4 archived templates</span>
        </div>

        <div className="bg-surface-container-lowest rounded-2xl p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm text-outline uppercase tracking-wider block mb-1">
                Subscribed Mobile Users
              </span>
              <div className="flex items-baseline gap-2">
                <span className="font-metric-display text-on-surface">32,450</span>
                <span className="font-label-sm text-primary font-semibold">+14.2%</span>
              </div>
            </div>
            <div className="w-10 h-10 rounded-xl bg-surface-container flex items-center justify-center text-secondary">
              <span className="material-symbols-outlined text-[22px]">groups</span>
            </div>
          </div>
          <span className="mt-4 font-body-sm text-on-surface-variant">65% D-1 Active</span>
        </div>

        <div className="bg-surface-container-lowest rounded-2xl p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm text-outline uppercase tracking-wider block mb-1">
                Avg. Adherence Score
              </span>
              <div className="flex items-baseline gap-2">
                <span className="font-metric-display text-on-surface">84.6%</span>
                <span className="font-label-sm text-primary font-semibold">+2.8%</span>
              </div>
            </div>
            <div className="w-10 h-10 rounded-xl bg-surface-container flex items-center justify-center text-tertiary">
              <span className="material-symbols-outlined text-[22px]">verified</span>
            </div>
          </div>
          <span className="mt-4 font-body-sm text-primary font-medium">Clinically Optimal</span>
        </div>

        <div className="bg-surface-container-lowest rounded-2xl p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm text-outline uppercase tracking-wider block mb-1">
                Highest Rated Template
              </span>
              <div className="flex items-baseline gap-2">
                <span className="font-metric-display text-on-surface">4.9</span>
                <span className="font-body-sm text-on-surface-variant">/ 5.0</span>
              </div>
            </div>
            <div className="w-10 h-10 rounded-xl bg-surface-container flex items-center justify-center text-amber-600">
              <span className="material-symbols-outlined text-[22px] icon-filled">
                military_tech
              </span>
            </div>
          </div>
          <span className="mt-4 font-body-sm text-on-surface font-medium">
            High Protein Mediter. (1,480 reviews)
          </span>
        </div>
      </div>

      {/* Filters */}
      <div className="bg-surface-container-lowest rounded-2xl p-space-md shadow-sm border border-[#E2E8F0]/80 mb-space-lg flex flex-col gap-space-md">
        <div className="grid grid-cols-1 md:grid-cols-12 gap-space-sm items-center">
          <div className="md:col-span-5 relative flex items-center">
            <span className="material-symbols-outlined absolute left-3.5 text-outline text-[20px]">
              search
            </span>
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full h-11 pl-11 pr-4 bg-surface rounded-xl font-body-md text-on-surface placeholder:text-outline focus:outline-none"
              placeholder="Search plans by goal, calorie bracket, or dietary preference..."
              type="text"
            />
          </div>
          <div className="md:col-span-3">
            <select
              value={kcalFilter}
              onChange={(e) => setKcalFilter(e.target.value)}
              className="w-full h-11 px-3.5 bg-surface text-on-surface font-body-md rounded-xl cursor-pointer focus:outline-none"
            >
              <option value="All">Calorie Bracket: All</option>
              <option value="under1500">Under 1,500 kcal</option>
              <option value="1500-1800">1,500 - 1,800 kcal (Moderate)</option>
              <option value="1800-2200">1,800 - 2,200 kcal</option>
              <option value="over2200">Over 2,200 kcal</option>
            </select>
          </div>
          <div className="md:col-span-2">
            <select
              value={goalFilter}
              onChange={(e) => setGoalFilter(e.target.value)}
              className="w-full h-11 px-3.5 bg-surface text-on-surface font-body-md rounded-xl cursor-pointer focus:outline-none"
            >
              <option value="All">Goal: All Targets</option>
              <option value="Weight Loss">Weight Loss</option>
              <option value="Muscle Gain">Muscle Gain</option>
              <option value="Maintenance">Maintenance</option>
            </select>
          </div>
          <div className="md:col-span-2 flex justify-end items-center gap-1">
            <button
              type="button"
              onClick={() => showToast('Sort options opened (Demo mode).', 'info')}
              className="w-11 h-11 rounded-xl bg-surface hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
              aria-label="Sort"
            >
              <span className="material-symbols-outlined text-[20px]">swap_vert</span>
            </button>
            <button
              type="button"
              onClick={() => showToast('Advanced filters opened (Demo mode).', 'info')}
              className="w-11 h-11 rounded-xl bg-surface hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
              aria-label="Advanced filters"
            >
              <span className="material-symbols-outlined text-[20px]">tune</span>
            </button>
            <button
              type="button"
              onClick={() => {
                setSearch('');
                setDietFilter('All');
                setGoalFilter('All');
                setKcalFilter('All');
              }}
              className="px-3 h-11 rounded-xl bg-surface hover:bg-surface-container text-error font-label-sm flex items-center gap-1 cursor-pointer"
            >
              <span className="material-symbols-outlined text-[16px]">clear_all</span>
              Reset
            </button>
          </div>
        </div>

        <div className="flex items-center gap-2 overflow-x-auto pb-1">
          <span className="font-label-sm text-outline shrink-0 mr-1 uppercase tracking-wider">
            Dietary Filter:
          </span>
          {[
            'All',
            'Mediterranean',
            'High Protein',
            'Balanced Deficit',
            'Plant-Based / Veg',
            'Low Carb & Keto',
            'Heart Healthy',
          ].map((chip) => {
            const count =
              chip === 'All'
                ? plans.length
                : plans.filter((p) => p.dietary === chip).length;
            return (
              <button
                key={chip}
                type="button"
                onClick={() => setDietFilter(chip)}
                className={`px-3.5 py-1.5 rounded-full font-label-sm whitespace-nowrap cursor-pointer transition-colors ${
                  dietFilter === chip
                    ? 'bg-primary-container text-on-primary-container font-semibold shadow-sm'
                    : 'bg-surface text-on-surface-variant hover:bg-surface-container-high'
                }`}
              >
                {chip} ({count})
              </button>
            );
          })}
        </div>
      </div>

      {/* Main Split: Plan Cards + Schedule Inspector */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-space-lg items-start">
        <div className="lg:col-span-7 xl:col-span-8 flex flex-col gap-space-md">
          <div className="flex items-center justify-between flex-wrap gap-2">
            <h2 className="font-title-md text-on-surface">
              Curated Templates{' '}
              <span className="font-body-sm font-normal text-on-surface-variant">
                ({filtered.length} match{filtered.length === 1 ? '' : 'es'})
              </span>
            </h2>
            <div className="flex items-center gap-2 font-body-sm text-on-surface-variant">
              <span>Sort by:</span>
              <select
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value)}
                className="h-9 px-3 bg-surface-container-lowest border border-[#E2E8F0] rounded-xl text-on-surface font-label-sm cursor-pointer focus:outline-none"
              >
                <option value="subscribers">Active Subscribers</option>
                <option value="rating">Rating</option>
                <option value="kcal">Calories (Low to High)</option>
              </select>
            </div>
          </div>
          {filtered.map((plan) => (
            <div
              key={plan.id}
              onClick={() => setSelectedPlanId(plan.id)}
              className={`bg-surface-container-lowest rounded-2xl p-space-md transition-all cursor-pointer ${
                activePlan.id === plan.id
                  ? 'shadow-md ring-2 ring-primary/30'
                  : 'shadow-sm hover:shadow-md border border-[#E2E8F0]/60'
              }`}
            >
              <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 pb-3 mb-3 bg-surface/60 rounded-xl p-3">
                <div className="flex items-center gap-space-sm">
                  <div
                    className={`w-12 h-12 rounded-xl flex items-center justify-center shrink-0 ${plan.iconBg}`}
                  >
                    <span className="material-symbols-outlined text-[26px]">{plan.icon}</span>
                  </div>
                  <div>
                    <div className="flex items-center gap-2 flex-wrap">
                      <h3 className="font-title-md text-on-surface">{plan.title}</h3>
                      <span className="px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-[11px] font-semibold">
                        {plan.badge}
                      </span>
                    </div>
                    <span className="font-body-sm text-on-surface-variant">{plan.subtitle}</span>
                  </div>
                </div>
                <div className="flex sm:flex-col items-end justify-between text-right">
                  <span className="font-metric-display text-[22px] leading-tight text-on-surface font-bold">
                    {plan.kcal.toLocaleString()}{' '}
                    <span className="font-label-sm text-[12px] font-normal text-on-surface-variant">
                      kcal/day
                    </span>
                  </span>
                  <span className="font-body-sm text-primary font-medium">{plan.users}</span>
                </div>
              </div>

              <div className="mb-4">
                <div className="flex items-center justify-between text-on-surface-variant font-body-sm mb-1.5 flex-wrap gap-2">
                  <span className="font-label-sm uppercase tracking-wider text-outline">
                    Target Macronutrients
                  </span>
                  <div className="flex items-center gap-3 font-label-sm">
                    <span>
                      P: {plan.protein.g}g ({plan.protein.pct}%)
                    </span>
                    <span>
                      C: {plan.carbs.g}g ({plan.carbs.pct}%)
                    </span>
                    <span>
                      F: {plan.fats.g}g ({plan.fats.pct}%)
                    </span>
                  </div>
                </div>
                <div className="h-2 w-full rounded-full bg-surface-container overflow-hidden flex">
                  <div className="bg-blue-500 h-full" style={{ width: `${plan.protein.pct}%` }} />
                  <div className="bg-amber-500 h-full" style={{ width: `${plan.carbs.pct}%` }} />
                  <div className="bg-pink-500 h-full" style={{ width: `${plan.fats.pct}%` }} />
                </div>
              </div>

              <div className="flex flex-wrap items-center justify-between gap-3">
                <div className="flex flex-wrap items-center gap-1.5">
                  <span className="px-2.5 py-1 rounded-lg bg-surface font-label-sm text-[11px] text-on-surface-variant">
                    {plan.recipesCount} Curated Recipes
                  </span>
                  <span className="px-2.5 py-1 rounded-lg bg-surface font-label-sm text-[11px] text-on-surface-variant">
                    {plan.mealsPerDay}
                  </span>
                  <span className="px-2.5 py-1 rounded-lg bg-surface font-label-sm text-[11px] text-on-surface-variant">
                    {plan.rating}
                  </span>
                </div>
                <button
                  type="button"
                  onClick={(e) => {
                    e.stopPropagation();
                    setSelectedPlanId(plan.id);
                  }}
                  className="px-3 h-9 rounded-xl bg-surface hover:bg-surface-container text-on-surface font-label-sm flex items-center gap-1 cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[16px]">visibility</span>
                  View Schedule
                </button>
                <div className="flex items-center gap-1.5">
                  <button
                    type="button"
                    onClick={(e) => {
                      e.stopPropagation();
                      showToast(`Opened editor for ${plan.title} (${plan.code}).`, 'info');
                    }}
                    className="px-3 h-9 rounded-xl bg-surface hover:bg-surface-container text-on-surface font-label-sm flex items-center gap-1 cursor-pointer"
                  >
                    <span className="material-symbols-outlined text-[16px]">edit</span>
                    Edit
                  </button>
                  <button
                    type="button"
                    onClick={(e) => {
                      e.stopPropagation();
                      showToast(`More actions for ${plan.code} (Demo mode).`, 'info');
                    }}
                    className="w-9 h-9 rounded-xl bg-surface hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
                    aria-label="More actions"
                  >
                    <span className="material-symbols-outlined text-[18px]">more_vert</span>
                  </button>
                </div>
              </div>
            </div>
          ))}

          <div className="flex items-center justify-between flex-wrap gap-2 pt-1">
            <span className="font-body-sm text-on-surface-variant">
              Showing 1-{filtered.length} of 28 meal plan templates
            </span>
            <div className="flex items-center gap-1">
              <button
                type="button"
                onClick={() => showToast('You are already on page 1.', 'info')}
                className="w-9 h-9 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] text-on-surface-variant flex items-center justify-center cursor-pointer"
                aria-label="Previous page"
              >
                <span className="material-symbols-outlined text-[18px]">chevron_left</span>
              </button>
              {[1, 2, 3].map((pg) => (
                <button
                  key={pg}
                  type="button"
                  onClick={() => showToast(`Page ${pg} is a demo placeholder (Sample Data Mode).`, 'info')}
                  className={`w-9 h-9 rounded-lg font-label-sm cursor-pointer ${
                    pg === 1
                      ? 'bg-primary text-on-primary font-semibold shadow-sm'
                      : 'bg-surface-container-lowest border border-[#E2E8F0] text-on-surface-variant hover:bg-surface-container'
                  }`}
                >
                  {pg}
                </button>
              ))}
              <span className="px-1 font-label-sm text-outline">…</span>
              <button
                type="button"
                onClick={() => showToast('Page 7 is a demo placeholder (Sample Data Mode).', 'info')}
                className="w-9 h-9 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] text-on-surface-variant hover:bg-surface-container font-label-sm cursor-pointer"
              >
                7
              </button>
              <button
                type="button"
                onClick={() => showToast('Next page is a demo placeholder (Sample Data Mode).', 'info')}
                className="w-9 h-9 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] text-on-surface-variant flex items-center justify-center cursor-pointer"
                aria-label="Next page"
              >
                <span className="material-symbols-outlined text-[18px]">chevron_right</span>
              </button>
            </div>
          </div>
        </div>

        {/* Right: Day Schedule Inspector */}
        {activePlan && (
          <div className="lg:col-span-5 xl:col-span-4 flex flex-col gap-space-md sticky top-20">
            <div className="bg-surface-container-lowest rounded-2xl p-space-md shadow-md border border-[#E2E8F0]">
              <div className="flex items-start justify-between pb-space-sm mb-space-sm">
                <div>
                  <div className="flex items-center gap-1.5 mb-1">
                    <span className="px-2 py-0.5 rounded bg-primary-fixed text-on-primary-fixed font-label-sm text-[10px] uppercase font-bold">
                      Template Inspector
                    </span>
                    <span className="font-body-sm text-[11px] text-outline">
                      ID: {activePlan.code}
                    </span>
                  </div>
                  <h2 className="font-title-md text-on-surface">{activePlan.title}</h2>
                  <span className="font-body-sm text-on-surface-variant">
                    Day {activeDay} of 7 Weekly Rotation
                  </span>
                </div>
                <div className="flex items-center gap-1 shrink-0">
                  <button
                    type="button"
                    onClick={() => showToast(`Template ID ${activePlan.code} copied to clipboard.`, 'success')}
                    className="w-8 h-8 rounded-lg bg-surface hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
                    aria-label="Copy template ID"
                  >
                    <span className="material-symbols-outlined text-[16px]">content_copy</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => showToast('Inspector closed. Select a template to reopen.', 'info')}
                    className="w-8 h-8 rounded-lg bg-surface hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
                    aria-label="Close inspector"
                  >
                    <span className="material-symbols-outlined text-[16px]">close</span>
                  </button>
                </div>
              </div>

              <div className="flex items-center gap-1 bg-surface p-1 rounded-xl mb-space-md overflow-x-auto">
                {[1, 2, 3, 4, 5, 6, 7].map((d) => (
                  <button
                    key={d}
                    type="button"
                    onClick={() => setActiveDay(d)}
                    className={`px-3 py-1.5 rounded-lg font-label-sm shrink-0 cursor-pointer ${
                      activeDay === d
                        ? 'bg-surface-container-lowest text-primary font-semibold shadow-xs'
                        : 'text-on-surface-variant hover:text-on-surface'
                    }`}
                  >
                    Day {d}
                  </button>
                ))}
              </div>

              <div className="flex flex-col gap-3 mb-space-md">
                {DAY_MEALS.map((meal) => (
                  <div key={meal.slot} className="bg-surface rounded-xl p-3 flex flex-col gap-2">
                    <div className="flex items-center justify-between">
                      <span className="font-label-sm text-[11px] uppercase tracking-wider text-primary font-bold flex items-center gap-1">
                        <span className="material-symbols-outlined text-[14px]">{meal.icon}</span>
                        {meal.slot}
                      </span>
                      <span className="font-label-sm text-on-surface font-bold">
                        {meal.kcal} kcal
                      </span>
                    </div>
                    <div className="flex items-center gap-3">
                      <SmartImage
                        src={meal.img}
                        alt={meal.name}
                        fallbackIcon="nutrition"
                        className="w-12 h-12 rounded-xl object-cover shrink-0"
                      />
                      <div className="min-w-0 flex-1">
                        <h4 className="font-title-sm text-on-surface truncate">{meal.name}</h4>
                        <p className="font-body-sm text-[12px] text-on-surface-variant truncate">
                          {meal.desc}
                        </p>
                        <div className="mt-0.5 font-body-sm text-[11px] text-outline">
                          {meal.macros}
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>

              <div className="bg-surface-container rounded-xl p-space-sm mb-space-md">
                <div className="flex items-center justify-between mb-2">
                  <span className="font-label-sm text-on-surface font-semibold">
                    Day {activeDay} Summary
                  </span>
                  <span className="font-title-sm text-primary font-bold">
                    {activePlan.kcal.toLocaleString()} kcal (100%)
                  </span>
                </div>
                <div className="grid grid-cols-3 gap-2 text-center">
                  <div className="bg-surface-container-lowest p-2 rounded-lg">
                    <span className="font-body-sm text-[11px] text-on-surface-variant block">
                      Protein
                    </span>
                    <span className="font-label-md font-bold text-blue-600">
                      {activePlan.protein.g}g
                    </span>
                  </div>
                  <div className="bg-surface-container-lowest p-2 rounded-lg">
                    <span className="font-body-sm text-[11px] text-on-surface-variant block">
                      Carbs
                    </span>
                    <span className="font-label-md font-bold text-amber-600">
                      {activePlan.carbs.g}g
                    </span>
                  </div>
                  <div className="bg-surface-container-lowest p-2 rounded-lg">
                    <span className="font-body-sm text-[11px] text-on-surface-variant block">
                      Fats
                    </span>
                    <span className="font-label-md font-bold text-pink-600">
                      {activePlan.fats.g}g
                    </span>
                  </div>
                </div>
              </div>

              <div className="mb-space-md">
                <span className="font-label-sm text-[11px] uppercase tracking-wider text-outline block mb-2">
                  Dietary Verification &amp; Tags
                </span>
                <div className="flex flex-wrap gap-1.5">
                  {['Non-Dairy Alt. Ready', 'Gluten Sensitive', 'Nut Safe Opt-in', 'High Fiber (>33g)'].map(
                    (tag) => (
                      <span
                        key={tag}
                        className="px-2.5 py-1 rounded-lg bg-surface font-label-sm text-[11px] text-on-surface-variant"
                      >
                        {tag}
                      </span>
                    )
                  )}
                </div>
              </div>

              <div className="flex items-center gap-2 mb-space-md">
                <button
                  type="button"
                  onClick={() => showToast(`Opened Day ${activeDay} schedule editor for ${activePlan.code}.`)}
                  className="flex-1 h-11 rounded-xl bg-primary text-on-primary font-label-md flex items-center justify-center gap-1.5 hover:bg-primary/90 shadow-sm cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[18px]">edit_calendar</span>
                  Edit Day {activeDay} Schedule
                </button>
                <button
                  type="button"
                  onClick={() => showToast('Day schedule duplicated to clipboard (Demo mode).', 'info')}
                  className="w-11 h-11 rounded-xl bg-surface hover:bg-surface-container text-on-surface-variant flex items-center justify-center cursor-pointer"
                  aria-label="Duplicate schedule"
                >
                  <span className="material-symbols-outlined text-[20px]">content_copy</span>
                </button>
              </div>
            </div>

            <div className="bg-secondary-container/40 rounded-2xl p-space-md">
              <div className="flex items-center gap-2.5 mb-2">
                <div className="w-9 h-9 rounded-xl bg-tertiary text-on-tertiary flex items-center justify-center shrink-0">
                  <span className="material-symbols-outlined text-[20px]">auto_awesome</span>
                </div>
                <h3 className="font-title-sm text-on-surface">Auto-Substitution Engine</h3>
              </div>
              <p className="font-body-sm text-on-surface-variant mb-3">
                Users can dynamically swap any meal in this plan with 18 matched recipes that align
                with identical macro tolerances (±5%).
              </p>
              <button
                type="button"
                onClick={() => showToast('Macro tolerance configuration opened (Demo mode).', 'info')}
                className="font-label-md text-tertiary font-semibold hover:underline cursor-pointer"
              >
                Configure Macro Tolerances →
              </button>
            </div>
          </div>
        )}
      </div>

      {/* Create Template Modal */}
      {createOpen && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex items-center justify-center p-4"
          onClick={() => setCreateOpen(false)}
        >
          <form
            onSubmit={handleCreateTemplate}
            onClick={(e) => e.stopPropagation()}
            className="bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] w-full max-w-md p-space-lg flex flex-col gap-space-md"
          >
            <div className="flex items-center justify-between">
              <h3 className="font-headline-sm text-on-surface">Create Meal Plan Template</h3>
              <button
                type="button"
                onClick={() => setCreateOpen(false)}
                className="p-1 rounded-lg text-outline hover:bg-surface-container cursor-pointer"
              >
                <span className="material-symbols-outlined">close</span>
              </button>
            </div>
            <div>
              <label className="block font-label-sm mb-1">Template Name *</label>
              <input
                required
                value={newTitle}
                onChange={(e) => setNewTitle(e.target.value)}
                placeholder="e.g. Low-Glycemic Mediterranean Reset"
                className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
              />
            </div>
            <div>
              <label className="block font-label-sm mb-1">Daily Caloric Target (kcal)</label>
              <input
                type="number"
                value={newKcal}
                onChange={(e) => setNewKcal(e.target.value)}
                className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
              />
            </div>
            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setCreateOpen(false)}
                className="px-4 py-2 rounded-xl bg-surface-container text-on-surface font-label-md cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="px-4 py-2 rounded-xl bg-primary text-on-primary font-label-md cursor-pointer"
              >
                Create Template
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
