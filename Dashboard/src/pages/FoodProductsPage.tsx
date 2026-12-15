import React, { useEffect, useMemo, useState } from 'react';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import {
  createFoodProduct,
  fetchFoodProducts,
  formatRelativeTime,
} from '../services/adminApi';

interface FoodItem {
  id: string;
  sku: string;
  name: string;
  brand: string;
  category: string;
  barcode: string;
  serving: string;
  servingDetail: string;
  kcal: number;
  protein: number;
  carbs: number;
  netCarbs?: number;
  fats: number;
  fiber?: string;
  status: 'Verified' | 'Needs Review' | 'Community';
  img?: string;
  icon?: string;
  verifiedBy: string;
  lastAudit: string;
  micros: { label: string; value: string }[];
}

const INITIAL_FOODS: FoodItem[] = [
  {
    id: '1',
    sku: '#SKU-99214-US',
    name: 'Organic Hass Avocado',
    brand: 'Naturals Fresh Co. • Whole Foods',
    category: 'Healthy Fats & Oils',
    barcode: '033383002159',
    serving: '100g (1/2 fruit)',
    servingDetail: '100 grams (edible portion)',
    kcal: 160,
    protein: 2,
    carbs: 9,
    netCarbs: 1.8,
    fats: 15,
    fiber: '6.7g (24% DV)',
    status: 'Verified',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAPRyiK3gWwmTFx6Vy7zjp2IrOFLxCOe520VMOb2DGVzlRpsOkg38NjDAoJKXzFfoAQ9XT81ehbaakIg31fiKG_HRASfXD_U_IBl5Ibyxx1dRaxlQHi2BqeD-HfP0zzXk7PaanKoXp3f0rWy9_dylZAOQqoWIL70DG5rI5cpaAGN4YH9BmNDCKVks6mlDdCWPRDPH9LXYHN91hU1XyD4BS9uOGccT4MmpMuw3h5P0af',
    verifiedBy: 'Dr. Elena Rostova, RD',
    lastAudit: 'Yesterday, 14:22 UTC',
    micros: [
      { label: 'Potassium (K)', value: '485 mg' },
      { label: 'Folate (B9)', value: '81 μg' },
      { label: 'Vitamin E', value: '2.07 mg' },
      { label: 'Vitamin K1', value: '21 μg' },
    ],
  },
  {
    id: '2',
    sku: '#SKU-52010-GR',
    name: 'Greek 0% Plain Yogurt',
    brand: 'Fage Total • Dairy',
    category: 'Dairy & Alternatives',
    barcode: '520105401021',
    serving: '170g (1 cup)',
    servingDetail: '170 grams (1 container)',
    kcal: 90,
    protein: 18,
    carbs: 5,
    fats: 0,
    status: 'Verified',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCXkKCWscsDPmcrjCn3SyfSIRJHVHopeEyMaTxxzY7BDvvx9BxkvrGB4J2twfOL2Z8yJgw_hiRdLqsOvqvjjrA5MovQ0oHaARcLswru-j-kyGQu2OjULdHzDJmbgpX8qMP3y531F00XTwxtrCxJLdvHAYU84EPWULIuT3232nJmwSkw5q720QEN942KwULuJ9Tn7Ds7qPNyUYM9n5NaGCWr6oMSmSCVfk-l-FJAgyea',
    verifiedBy: 'SEHATI Clinical Board',
    lastAudit: '3 days ago',
    micros: [
      { label: 'Calcium (Ca)', value: '187 mg' },
      { label: 'Vitamin B12', value: '1.2 μg' },
      { label: 'Phosphorus', value: '230 mg' },
      { label: 'Sodium', value: '65 mg' },
    ],
  },
  {
    id: '3',
    sku: '#SKU-71430-SF',
    name: 'Grilled Atlantic Salmon Fillet',
    brand: 'Wild Harvest • Seafood',
    category: 'Lean Proteins',
    barcode: '071430005421',
    serving: '150g (cooked)',
    servingDetail: '150 grams cooked fillet',
    kcal: 280,
    protein: 34,
    carbs: 0,
    fats: 14,
    status: 'Verified',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuA06dmtggd2sJ_Fc6A5yukhbxxVHckDE4vxH-DEMHpjq703uVaBQsmxkrNMbTBRmwJyr0gnJ5aWZHYdGocbk6RZ5BVgodPhFt_8UNm4eYtC3r_9J6u-xUe1inJwHR7SFHkMjbZ0Mg7nHUmVad2-CbVypqE_utqo3_HJhhvoSwVDm7ky-yRD1Kx4YEwHPAuODa5a5tmDcjgaqwslQFnfVWvIEQEFJWnW_DGZRlmvWyN1',
    verifiedBy: 'Dr. Reem Al-Fassi, RD',
    lastAudit: 'Oct 18, 2024',
    micros: [
      { label: 'Omega-3 EPA/DHA', value: '2.4 g' },
      { label: 'Vitamin D3', value: '570 IU' },
      { label: 'Selenium', value: '62 μg' },
      { label: 'Potassium', value: '628 mg' },
    ],
  },
  {
    id: '4',
    sku: '#SKU-39978-GR',
    name: 'Organic Rolled Oats',
    brand: "Bob's Red Mill • Grains",
    category: 'Whole Grains',
    barcode: '039978001153',
    serving: '40g (dry)',
    servingDetail: '40 grams (1/2 cup dry)',
    kcal: 150,
    protein: 5,
    carbs: 27,
    fats: 2.5,
    fiber: '4.0g (14% DV)',
    status: 'Verified',
    icon: 'grain',
    verifiedBy: 'USDA Sync Engine',
    lastAudit: 'Oct 14, 2024',
    micros: [
      { label: 'Manganese', value: '1.4 mg' },
      { label: 'Magnesium', value: '56 mg' },
      { label: 'Iron', value: '1.7 mg' },
      { label: 'Zinc', value: '1.5 mg' },
    ],
  },
  {
    id: '5',
    sku: '#SKU-89240-NB',
    name: 'Almond Butter Unsweetened',
    brand: 'Artisana • Nut Butters',
    category: 'Healthy Fats & Oils',
    barcode: '892404000129',
    serving: '32g (2 tbsp)',
    servingDetail: '32 grams (2 tablespoons)',
    kcal: 190,
    protein: 7,
    carbs: 6,
    fats: 17,
    status: 'Needs Review',
    icon: 'cookie',
    verifiedBy: 'Pending QA Review',
    lastAudit: 'Flagged 2h ago',
    micros: [
      { label: 'Vitamin E', value: '7.8 mg' },
      { label: 'Magnesium', value: '89 mg' },
      { label: 'Calcium', value: '111 mg' },
      { label: 'Sodium', value: '0 mg' },
    ],
  },
  {
    id: '6',
    sku: '#SKU-41220-PM',
    name: 'Quinoa Mediterranean Bowl Mix',
    brand: 'Urban Herbivore • Prepared Foods',
    category: 'Whole Grains',
    barcode: '041220993810',
    serving: '240g (1 pack)',
    servingDetail: '240 grams prepared bowl',
    kcal: 320,
    protein: 12,
    carbs: 44,
    fats: 11,
    status: 'Community',
    icon: 'ramen_dining',
    verifiedBy: 'Community Contributed',
    lastAudit: 'Oct 21, 2024',
    micros: [
      { label: 'Dietary Fiber', value: '7.2 g' },
      { label: 'Sodium', value: '410 mg' },
      { label: 'Iron', value: '3.1 mg' },
      { label: 'Potassium', value: '420 mg' },
    ],
  },
];

export function FoodProductsPage() {
  const { showToast } = useToast();
  const [foods, setFoods] = useState<FoodItem[]>([]);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All Categories');
  const [statusFilter, setStatusFilter] = useState('All Statuses');
  const [selectedId, setSelectedId] = useState('');
  const [checkedIds, setCheckedIds] = useState<string[]>([]);
  const [addModalOpen, setAddModalOpen] = useState(false);
  const [newName, setNewName] = useState('');
  const [newBrand, setNewBrand] = useState('');
  const [newKcal, setNewKcal] = useState('210');

  useEffect(() => {
    let active = true;
    fetchFoodProducts()
      .then((rows) => {
        if (!active) return;
        const mapped: FoodItem[] = rows.map((row) => ({
          id: row.id,
          sku: `#PRD-${row.id.slice(0, 6).toUpperCase()}`,
          name: row.name,
          brand: row.brand || 'SEHATI Catalog',
          category: row.source === 'user_submission_approved' ? 'Community Verified' : 'Verified Partner',
          barcode: row.barcode || 'N/A',
          serving: `${row.servingDescription || '100g'}`,
          servingDetail: `${row.servingGrams ?? 100}g standard portion`,
          kcal: row.calories,
          protein: row.proteinG,
          carbs: row.carbsG,
          fats: row.fatG,
          fiber: row.fiberG != null ? `${row.fiberG}g` : undefined,
          status: row.isVerified ? 'Verified' : 'Needs Review',
          img: row.imageUrl ?? undefined,
          icon: 'restaurant',
          verifiedBy: row.source || 'SEHATI Admin',
          lastAudit: formatRelativeTime(row.updatedAt),
          micros: [
            { label: 'Fiber', value: `${row.fiberG ?? 0} g` },
            { label: 'Sugar', value: `${row.sugarG ?? 0} g` },
            { label: 'Sodium', value: `${row.sodiumMg ?? 0} mg` },
          ],
        }));
        setFoods(mapped);
        if (mapped.length > 0) setSelectedId((prev) => prev || mapped[0].id);
      })
      .catch((err) => {
        if (active) showToast(`Failed to load food products: ${String(err)}`, 'error');
      });
    return () => {
      active = false;
    };
  }, [showToast]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return foods.filter((f) => {
      if (categoryFilter !== 'All Categories' && f.category !== categoryFilter) return false;
      if (statusFilter === 'Verified (Clinical)' && f.status !== 'Verified') return false;
      if (statusFilter === 'Needs Review' && f.status !== 'Needs Review') return false;
      if (statusFilter === 'Community Contributed' && f.status !== 'Community') return false;
      if (
        q &&
        !f.name.toLowerCase().includes(q) &&
        !f.brand.toLowerCase().includes(q) &&
        !f.barcode.includes(q)
      ) {
        return false;
      }
      return true;
    });
  }, [foods, search, categoryFilter, statusFilter]);

  const activeFood = foods.find((f) => f.id === selectedId) ?? foods[0];

  const toggleChecked = (id: string) => {
    setCheckedIds((prev) => (prev.includes(id) ? prev.filter((c) => c !== id) : [...prev, id]));
  };

  const handleCreateFood = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newName.trim()) return;
    try {
      const created = await createFoodProduct({
        name: newName.trim(),
        brand: newBrand.trim() || 'SEHATI Verified Partner',
        calories: Number(newKcal) || 200,
        proteinG: 12,
        carbsG: 22,
        fatG: 7,
      });
      const item: FoodItem = {
        id: created.id,
        sku: `#PRD-${created.id.slice(0, 6).toUpperCase()}`,
        name: created.name,
        brand: created.brand || 'SEHATI Verified Partner',
        category: 'Verified Partner',
        barcode: created.barcode || 'N/A',
        serving: created.servingDescription || '100g',
        servingDetail: '100 grams standard portion',
        kcal: created.calories,
        protein: created.proteinG,
        carbs: created.carbsG,
        fats: created.fatG,
        status: 'Verified',
        icon: 'restaurant',
        verifiedBy: 'System Admin',
        lastAudit: 'Just now',
        micros: [
          { label: 'Fiber', value: '0 g' },
          { label: 'Sodium', value: '0 mg' },
        ],
      };
      setFoods((prev) => [item, ...prev]);
      setSelectedId(item.id);
      setNewName('');
      setNewBrand('');
      setAddModalOpen(false);
      showToast(`Saved "${item.name}" to Supabase Food Catalog.`);
    } catch (err) {
      showToast(`Unable to add food item: ${String(err)}`, 'error');
    }
  };

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full gap-space-lg max-w-[1600px] mx-auto">
      {/* Header */}
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-space-md">
        <div className="flex flex-col">
          <div className="flex items-center gap-space-xs text-on-surface-variant font-body-sm mb-1">
            <span>SEHATI Admin</span>
            <span className="material-symbols-outlined text-[14px]">chevron_right</span>
            <span>Food &amp; Nutrition</span>
            <span className="material-symbols-outlined text-[14px]">chevron_right</span>
            <span className="text-primary font-body-md-medium">Food &amp; Products</span>
          </div>
          <div className="flex items-center gap-space-sm">
            <h1 className="font-headline-md text-headline-md text-on-surface tracking-tight">
              Food &amp; Products
            </h1>
            <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-[11px]">
              <span className="material-symbols-outlined text-[13px]">dataset</span>
              Sample Data Mode
            </span>
          </div>
          <p className="font-body-md text-body-md text-on-surface-variant mt-0.5 max-w-2xl">
            Search, verify, curate, and manage the central food database, nutritional labels,
            barcode registry, and macro profiles.
          </p>
        </div>

        <div className="flex items-center gap-space-sm shrink-0">
          <button
            type="button"
            onClick={() => showToast('Exported 124,580 catalog SKUs (CSV).')}
            className="flex items-center gap-space-xs px-4 py-2.5 rounded-xl bg-surface-container-lowest text-on-surface hover:bg-surface-container-high font-label-md shadow-sm border border-[#E2E8F0] transition-all cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px] text-outline">file_download</span>
            <span>Export Catalog</span>
          </button>
          <button
            type="button"
            onClick={() => setAddModalOpen(true)}
            className="flex items-center gap-space-xs px-4 py-2.5 rounded-xl bg-primary text-on-primary hover:bg-primary-container font-label-md shadow-md transition-all cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">add_circle</span>
            <span>Add New Food Item</span>
          </button>
        </div>
      </div>

      {/* KPI Row */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-space-md">
        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between mb-space-sm">
            <span className="font-label-sm text-on-surface-variant uppercase tracking-wider">
              Total Food Catalog
            </span>
            <div className="w-9 h-9 rounded-xl bg-primary-fixed text-on-primary-fixed flex items-center justify-center">
              <span className="material-symbols-outlined text-[20px]">restaurant_menu</span>
            </div>
          </div>
          <div className="flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">124,580</span>
            <span className="font-body-sm text-on-surface-variant">SKUs</span>
          </div>
          <span className="font-body-sm text-primary mt-2">+1,240 added this month</span>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between mb-space-sm">
            <span className="font-label-sm text-on-surface-variant uppercase tracking-wider">
              Barcode Verified
            </span>
            <div className="w-9 h-9 rounded-xl bg-secondary-fixed text-on-secondary-fixed flex items-center justify-center">
              <span className="material-symbols-outlined text-[20px]">qr_code_scanner</span>
            </div>
          </div>
          <div className="flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">98,420</span>
            <span className="font-body-sm text-on-surface-variant">items</span>
          </div>
          <div className="flex items-center gap-2 mt-2">
            <div className="w-24 h-2 bg-surface-container rounded-full overflow-hidden">
              <div className="h-full bg-secondary rounded-full" style={{ width: '79%' }} />
            </div>
            <span className="font-label-sm text-on-surface-variant">79% coverage</span>
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between mb-space-sm">
            <span className="font-label-sm text-on-surface-variant uppercase tracking-wider">
              Nutritionist Audited
            </span>
            <div className="w-9 h-9 rounded-xl bg-tertiary-fixed text-on-tertiary-fixed flex items-center justify-center">
              <span className="material-symbols-outlined text-[20px]">verified</span>
            </div>
          </div>
          <div className="flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">45,120</span>
            <span className="font-body-sm text-on-surface-variant">certified</span>
          </div>
          <span className="font-body-sm text-on-surface-variant mt-2">
            Peer-reviewed by clinical team
          </span>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between mb-space-sm">
            <span className="font-label-sm text-on-surface-variant uppercase tracking-wider">
              Pending Community QA
            </span>
            <div className="w-9 h-9 rounded-xl bg-error-container text-on-error-container flex items-center justify-center">
              <span className="material-symbols-outlined text-[20px]">rate_review</span>
            </div>
          </div>
          <div className="flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-error">38</span>
            <span className="font-body-sm text-on-surface-variant">in queue</span>
          </div>
          <span className="font-label-sm text-error mt-2 flex items-center gap-1.5">
            <span className="w-2 h-2 rounded-full bg-error animate-ping" />
            Action required within 48h
          </span>
        </div>
      </div>

      {/* Filter Bar */}
      <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 grid grid-cols-1 lg:grid-cols-12 gap-space-sm items-center">
        <div className="lg:col-span-6 relative">
          <span className="material-symbols-outlined absolute left-3.5 top-1/2 -translate-y-1/2 text-outline text-[20px]">
            search
          </span>
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full h-11 pl-11 pr-4 bg-surface-container-low rounded-xl font-body-md text-on-surface placeholder:text-outline focus:outline-none focus:ring-2 focus:ring-primary"
            placeholder="Search by food name, brand, or barcode (e.g. Avocado, Greek Yogurt, 033383...)"
            type="text"
          />
        </div>
        <div className="lg:col-span-3">
          <select
            value={categoryFilter}
            onChange={(e) => setCategoryFilter(e.target.value)}
            className="w-full h-11 px-3.5 bg-surface-container-low rounded-xl font-body-md text-on-surface cursor-pointer focus:outline-none"
          >
            <option>All Categories</option>
            <option>Healthy Fats &amp; Oils</option>
            <option>Dairy &amp; Alternatives</option>
            <option>Lean Proteins</option>
            <option>Whole Grains</option>
          </select>
        </div>
        <div className="lg:col-span-3">
          <select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
            className="w-full h-11 px-3.5 bg-surface-container-low rounded-xl font-body-md text-on-surface cursor-pointer focus:outline-none"
          >
            <option>All Statuses</option>
            <option>Verified (Clinical)</option>
            <option>Needs Review</option>
            <option>Community Contributed</option>
          </select>
        </div>
      </div>

      {/* Main Content Split: Table + Side Inspection Drawer */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-space-lg items-start">
        <div className="xl:col-span-8 bg-surface-container-lowest rounded-xl shadow-sm border border-[#E2E8F0]/80 overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-surface-container-low text-outline font-label-sm tracking-wider uppercase">
                  <th className="py-3.5 px-4 w-10">
                    <input
                      type="checkbox"
                      aria-label="Select all visible foods"
                      className="w-4 h-4 accent-primary cursor-pointer"
                      checked={filtered.length > 0 && filtered.every((f) => checkedIds.includes(f.id))}
                      onChange={(e) =>
                        setCheckedIds(e.target.checked ? filtered.map((f) => f.id) : [])
                      }
                    />
                  </th>
                  <th className="py-3.5 px-4">Food Item &amp; Brand</th>
                  <th className="py-3.5 px-3">Barcode</th>
                  <th className="py-3.5 px-3">Serving</th>
                  <th className="py-3.5 px-3 text-right">Calories</th>
                  <th className="py-3.5 px-4">Macros (P / C / F)</th>
                  <th className="py-3.5 px-3">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-surface-container font-body-md text-on-surface">
                {filtered.map((item) => {
                  const total = Math.max(1, item.protein + item.carbs + item.fats);
                  return (
                    <tr
                      key={item.id}
                      onClick={() => setSelectedId(item.id)}
                      className={`cursor-pointer transition-colors group ${
                        activeFood.id === item.id ? 'bg-primary/5' : 'hover:bg-surface-container-low'
                      }`}
                    >
                      <td className="py-3.5 px-4" onClick={(e) => e.stopPropagation()}>
                        <input
                          type="checkbox"
                          aria-label={`Select ${item.name}`}
                          className="w-4 h-4 accent-primary cursor-pointer"
                          checked={checkedIds.includes(item.id)}
                          onChange={() => toggleChecked(item.id)}
                        />
                      </td>
                      <td className="py-3.5 px-4">
                        <div className="flex items-center gap-space-sm min-w-0">
                          <SmartImage
                            src={item.img}
                            alt={item.name}
                            fallbackIcon={item.icon ?? 'restaurant'}
                            className="w-10 h-10 rounded-xl object-cover shrink-0 shadow-sm"
                          />
                          <div className="flex flex-col min-w-0">
                            <span className="font-title-sm text-on-surface truncate group-hover:text-primary">
                              {item.name}
                            </span>
                            <span className="font-body-sm text-on-surface-variant truncate">
                              {item.brand}
                            </span>
                          </div>
                        </div>
                      </td>
                      <td className="py-3.5 px-3">
                        <span className="font-mono text-[12px] px-2 py-0.5 rounded bg-surface-container text-on-surface-variant">
                          {item.barcode}
                        </span>
                      </td>
                      <td className="py-3.5 px-3 font-body-sm">{item.serving}</td>
                      <td className="py-3.5 px-3 text-right font-title-sm font-semibold whitespace-nowrap">
                        {item.kcal} <span className="font-body-sm text-outline font-normal">kcal</span>
                      </td>
                      <td className="py-3.5 px-4">
                        <div className="flex flex-col gap-1 w-32">
                          <div className="flex items-center justify-between text-[11px] font-label-sm">
                            <span className="text-tertiary font-semibold">{item.protein}g P</span>
                            <span className="text-secondary font-semibold">{item.carbs}g C</span>
                            <span className="text-error font-semibold">{item.fats}g F</span>
                          </div>
                          <div className="h-1.5 w-full bg-surface-container rounded-full flex overflow-hidden">
                            <div
                              className="bg-tertiary h-full"
                              style={{ width: `${(item.protein / total) * 100}%` }}
                            />
                            <div
                              className="bg-secondary h-full"
                              style={{ width: `${(item.carbs / total) * 100}%` }}
                            />
                            <div
                              className="bg-error h-full"
                              style={{ width: `${(item.fats / total) * 100}%` }}
                            />
                          </div>
                        </div>
                      </td>
                      <td className="py-3.5 px-3 whitespace-nowrap">
                        <span
                          className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-full font-label-sm text-[11px] ${
                            item.status === 'Verified'
                              ? 'bg-primary/10 text-primary'
                              : item.status === 'Needs Review'
                              ? 'bg-error-container text-on-error-container'
                              : 'bg-tertiary-fixed text-on-tertiary-fixed'
                          }`}
                        >
                          {item.status}
                        </span>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
          {checkedIds.length > 0 && (
            <div className="flex flex-wrap items-center justify-between gap-space-sm px-4 py-3 border-t border-[#E2E8F0]/80 bg-surface-container-low">
              <span className="flex items-center gap-2 font-body-md-medium text-on-surface">
                <span className="w-6 h-6 rounded-full bg-primary text-on-primary font-label-sm text-[12px] flex items-center justify-center">
                  {checkedIds.length}
                </span>
                Item{checkedIds.length > 1 ? 's' : ''} selected for bulk action
              </span>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => {
                    showToast(`Batch recalculating macros for ${checkedIds.length} items.`);
                    setCheckedIds([]);
                  }}
                  className="px-3 py-2 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-md hover:bg-surface-container-high transition-colors cursor-pointer"
                >
                  Batch Recalculate Macros
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setFoods((prev) =>
                      prev.map((f) =>
                        checkedIds.includes(f.id) ? { ...f, status: 'Verified', lastAudit: 'Just now' } : f
                      )
                    );
                    showToast(`Marked ${checkedIds.length} item(s) as Clinically Verified.`);
                    setCheckedIds([]);
                  }}
                  className="px-3 py-2 rounded-xl bg-primary/10 text-primary font-label-md hover:bg-primary/20 transition-colors cursor-pointer"
                >
                  Mark as Clinically Verified
                </button>
                <button
                  type="button"
                  onClick={() => {
                    showToast(`Archived ${checkedIds.length} item(s).`, 'warning');
                    setCheckedIds([]);
                  }}
                  className="px-3 py-2 rounded-xl text-error font-label-md hover:bg-error-container/40 transition-colors cursor-pointer"
                >
                  Archive Selected
                </button>
              </div>
            </div>
          )}
        </div>

        {/* Right Side Inspection Drawer */}
        {activeFood && (
          <div className="xl:col-span-4 bg-surface-container-lowest rounded-xl shadow-md border border-[#E2E8F0] p-space-lg flex flex-col gap-space-md sticky top-20">
            <div className="flex items-start justify-between gap-space-sm">
              <div className="flex flex-col">
                <span className="font-label-sm text-[11px] text-primary uppercase tracking-wider font-semibold">
                  Active Record Inspection
                </span>
                <h2 className="font-headline-sm text-on-surface mt-0.5">{activeFood.name}</h2>
                <span className="font-body-sm text-on-surface-variant">
                  Database ID: {activeFood.sku}
                </span>
              </div>
              <span className="inline-flex items-center gap-1 px-3 py-1 rounded-full bg-primary/10 text-primary font-label-sm">
                <span className="material-symbols-outlined text-[14px]">verified</span>
                {activeFood.status}
              </span>
            </div>

            <div className="relative h-44 rounded-xl overflow-hidden shadow-inner bg-surface-container">
              <SmartImage
                src={activeFood.img}
                alt={activeFood.name}
                fallbackIcon={activeFood.icon ?? 'restaurant'}
                className="w-full h-full object-cover"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-inverse-surface/80 via-transparent to-transparent flex items-end p-space-md">
                <div className="flex items-center justify-between w-full text-inverse-on-surface">
                  <div className="flex flex-col">
                    <span className="font-label-sm text-[11px] opacity-80 uppercase">
                      Standard Reference Serving
                    </span>
                    <span className="font-title-sm font-semibold">{activeFood.servingDetail}</span>
                  </div>
                  <div className="flex items-baseline gap-1 bg-inverse-surface/60 backdrop-blur-md px-3 py-1.5 rounded-xl">
                    <span className="font-headline-sm font-bold text-primary-fixed">
                      {activeFood.kcal}
                    </span>
                    <span className="font-label-sm text-[11px]">kcal</span>
                  </div>
                </div>
              </div>
            </div>

            <div className="p-space-md rounded-xl bg-surface-container-low flex flex-col gap-space-sm">
              <div className="flex items-center justify-between">
                <span className="font-title-sm text-on-surface">Macronutrient Profile</span>
                <span className="font-label-sm text-outline">Per 100g serving</span>
              </div>
              <div className="grid grid-cols-3 gap-2 text-center pt-1">
                <div className="p-2.5 rounded-xl bg-surface-container-lowest flex flex-col items-center">
                  <span className="font-label-sm text-[11px] text-tertiary uppercase">Protein</span>
                  <span className="font-title-md font-bold mt-0.5">{activeFood.protein}g</span>
                </div>
                <div className="p-2.5 rounded-xl bg-surface-container-lowest flex flex-col items-center">
                  <span className="font-label-sm text-[11px] text-secondary uppercase">Carbs</span>
                  <span className="font-title-md font-bold mt-0.5">{activeFood.carbs}g</span>
                </div>
                <div className="p-2.5 rounded-xl bg-surface-container-lowest flex flex-col items-center">
                  <span className="font-label-sm text-[11px] text-error uppercase">Fats</span>
                  <span className="font-title-md font-bold mt-0.5">{activeFood.fats}g</span>
                </div>
              </div>
            </div>

            <div className="flex flex-col gap-2">
              <span className="font-label-sm text-outline uppercase tracking-wider">
                Key Micronutrients
              </span>
              <div className="grid grid-cols-2 gap-2 text-body-sm">
                {activeFood.micros.map((m) => (
                  <div
                    key={m.label}
                    className="flex items-center justify-between p-2 rounded-lg bg-surface-container-low"
                  >
                    <span className="text-on-surface-variant">{m.label}</span>
                    <span className="font-body-md-medium text-on-surface">{m.value}</span>
                  </div>
                ))}
              </div>
            </div>

            <div className="flex flex-col gap-2 p-space-sm rounded-xl bg-surface-container-low/70 text-body-sm">
              <div className="flex items-center justify-between">
                <span className="text-on-surface-variant">Global Barcode:</span>
                <span className="font-mono font-medium">{activeFood.barcode}</span>
              </div>
              <div className="flex items-center justify-between">
                <span className="text-on-surface-variant">Verified By:</span>
                <span className="font-body-md-medium">{activeFood.verifiedBy}</span>
              </div>
              <div className="flex items-center justify-between">
                <span className="text-on-surface-variant">Last Audit:</span>
                <span>{activeFood.lastAudit}</span>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-space-sm">
              <button
                type="button"
                onClick={() => {
                  setFoods((prev) =>
                    prev.map((f) =>
                      f.id === activeFood.id ? { ...f, status: 'Verified', lastAudit: 'Just now' } : f
                    )
                  );
                  showToast(`Marked "${activeFood.name}" as Clinically Verified.`);
                }}
                className="w-full py-2.5 px-3 rounded-xl bg-primary text-on-primary font-label-md hover:bg-primary-container shadow-sm flex items-center justify-center gap-1.5 cursor-pointer"
              >
                <span className="material-symbols-outlined text-[18px]">verified</span>
                <span>Verify Item</span>
              </button>
              <button
                type="button"
                onClick={() => {
                  setFoods((prev) =>
                    prev.map((f) =>
                      f.id === activeFood.id ? { ...f, status: 'Needs Review' } : f
                    )
                  );
                  showToast(`Flagged "${activeFood.name}" for nutritionist review.`, 'warning');
                }}
                className="w-full py-2.5 px-3 rounded-xl bg-surface-container text-on-surface font-label-md hover:bg-surface-container-high flex items-center justify-center gap-1.5 cursor-pointer"
              >
                <span className="material-symbols-outlined text-[18px]">flag</span>
                <span>Flag Review</span>
              </button>
            </div>

            <button
              type="button"
              onClick={() => showToast(`Opening complete clinical audit trail for "${activeFood.name}"...`)}
              className="font-label-md text-primary hover:underline flex items-center justify-center gap-1 cursor-pointer"
            >
              <span>View Complete Clinical Audit Trail</span>
              <span className="material-symbols-outlined text-[16px]">arrow_forward</span>
            </button>
          </div>
        )}
      </div>

      {/* Add Food Modal */}
      {addModalOpen && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex items-center justify-center p-4"
          onClick={() => setAddModalOpen(false)}
        >
          <form
            onSubmit={handleCreateFood}
            onClick={(e) => e.stopPropagation()}
            className="bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] w-full max-w-md p-space-lg flex flex-col gap-space-md"
          >
            <div className="flex items-center justify-between">
              <h3 className="font-headline-sm text-on-surface">Add New Food Item</h3>
              <button
                type="button"
                onClick={() => setAddModalOpen(false)}
                className="p-1 rounded-lg text-outline hover:bg-surface-container cursor-pointer"
              >
                <span className="material-symbols-outlined">close</span>
              </button>
            </div>
            <div>
              <label className="block font-label-sm mb-1">Food Item Name *</label>
              <input
                required
                value={newName}
                onChange={(e) => setNewName(e.target.value)}
                placeholder="e.g. Organic Chia Pudding"
                className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
              />
            </div>
            <div>
              <label className="block font-label-sm mb-1">Brand / Source</label>
              <input
                value={newBrand}
                onChange={(e) => setNewBrand(e.target.value)}
                placeholder="e.g. SEHATI Whole Foods"
                className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
              />
            </div>
            <div>
              <label className="block font-label-sm mb-1">Calories (kcal per 100g)</label>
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
                onClick={() => setAddModalOpen(false)}
                className="px-4 py-2 rounded-xl bg-surface-container text-on-surface font-label-md cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="px-4 py-2 rounded-xl bg-primary text-on-primary font-label-md cursor-pointer"
              >
                Save Food Item
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
