import React, { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import {
  createFoodProduct,
  downloadTextFile,
  fetchFoodProducts,
  fetchSidebarBadgeCounts,
  formatRelativeTime,
  recalculateFoodCalories,
  updateFoodProduct,
  updateFoodProductsBulk,
  uploadProductImage,
  type LiveFoodProductRow,
} from '../services/adminApi';

function resolveFoodPhoto(name: string, dbImageUrl?: string | null): string | undefined {
  if (dbImageUrl && dbImageUrl.trim().length > 0) return dbImageUrl.trim();
  const n = name.toLowerCase();
  if (n.includes('yogurt') || n.includes('زبادي')) return '/foods/greek_yogurt.jpg';
  if (n.includes('chicken') || n.includes('دجاج') || n.includes('فراخ'))
    return '/foods/grilled_chicken_breast.jpg';
  if (n.includes('avocado') || n.includes('أفوكادو')) return '/foods/hass_avocado.jpg';
  if (n.includes('oat') || n.includes('chia') || n.includes('شوفان'))
    return '/foods/oatmeal_bowl.jpg';
  if (n.includes('rice') || n.includes('أرز') || n.includes('رز'))
    return '/foods/steamed_jasmine_rice.jpg';
  if (n.includes('granola') || n.includes('almond') || n.includes('bar') || n.includes('nut'))
    return '/foods/greek_yogurt_walnuts.jpg';
  return undefined;
}

interface FoodItem {
  id: string;
  sku: string;
  name: string;
  brand: string;
  category: string;
  barcode: string;
  serving: string;
  servingGrams: number;
  servingDetail: string;
  kcal: number;
  protein: number;
  carbs: number;
  netCarbs?: number;
  fats: number;
  fiber?: string;
  fiberG: number;
  sugarG: number;
  sodiumMg: number;
  rawImageUrl: string;
  status: 'Verified' | 'Needs Review' | 'Community';
  img?: string;
  icon?: string;
  verifiedBy: string;
  lastAudit: string;
  micros: { label: string; value: string }[];
}

function mapFoodRowToItem(row: LiveFoodProductRow): FoodItem {
  const grams = row.servingGrams ?? 100;
  return {
    id: row.id,
    sku: `#PRD-${row.id.slice(0, 6).toUpperCase()}`,
    name: row.name,
    brand: row.brand || 'SEHATI Catalog',
    category: row.isVerified ? 'Verified Partner' : 'Community Verified',
    barcode: row.barcode || 'N/A',
    serving: row.servingDescription || '100g',
    servingGrams: grams,
    servingDetail: `${grams}g standard portion`,
    kcal: row.calories,
    protein: row.proteinG,
    carbs: row.carbsG,
    fats: row.fatG,
    fiber: row.fiberG != null ? `${row.fiberG}g` : undefined,
    fiberG: row.fiberG ?? 0,
    sugarG: row.sugarG ?? 0,
    sodiumMg: row.sodiumMg ?? 0,
    rawImageUrl: row.imageUrl ?? '',
    status:
      row.source === 'community' || row.source === 'user'
        ? 'Community'
        : row.isVerified
        ? 'Verified'
        : 'Needs Review',
    img: resolveFoodPhoto(row.name, row.imageUrl),
    icon: 'restaurant',
    verifiedBy: row.source || 'SEHATI Admin',
    lastAudit: formatRelativeTime(row.updatedAt),
    micros: [
      { label: 'Fiber', value: `${row.fiberG ?? 0} g` },
      { label: 'Sugar', value: `${row.sugarG ?? 0} g` },
      { label: 'Sodium', value: `${row.sodiumMg ?? 0} mg` },
    ],
  };
}

export function FoodProductsPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const [foods, setFoods] = useState<FoodItem[]>([]);
  const [pendingSubmissionsCount, setPendingSubmissionsCount] = useState(0);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All Categories');
  const [statusFilter, setStatusFilter] = useState('All Statuses');
  const [selectedId, setSelectedId] = useState('');
  const [checkedIds, setCheckedIds] = useState<string[]>([]);
  const [editorOpen, setEditorOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [savingFood, setSavingFood] = useState(false);
  const [uploadingImg, setUploadingImg] = useState(false);
  const [formName, setFormName] = useState('');
  const [formBrand, setFormBrand] = useState('');
  const [formBarcode, setFormBarcode] = useState('');
  const [formServing, setFormServing] = useState('1 serving');
  const [formGrams, setFormGrams] = useState('100');
  const [formKcal, setFormKcal] = useState('210');
  const [formProtein, setFormProtein] = useState('12');
  const [formCarbs, setFormCarbs] = useState('22');
  const [formFats, setFormFats] = useState('7');
  const [formFiber, setFormFiber] = useState('0');
  const [formSugar, setFormSugar] = useState('0');
  const [formSodium, setFormSodium] = useState('0');
  const [formImageUrl, setFormImageUrl] = useState('');
  const [formVerified, setFormVerified] = useState(true);

  useEffect(() => {
    let active = true;
    Promise.all([fetchFoodProducts(), fetchSidebarBadgeCounts()])
      .then(([rows, counts]) => {
        if (!active) return;
        setPendingSubmissionsCount(counts.pendingSubmissions);
        const mapped = rows.map(mapFoodRowToItem);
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

  const openAddModal = () => {
    setEditingId(null);
    setFormName('');
    setFormBrand('');
    setFormBarcode('');
    setFormServing('100g');
    setFormGrams('100');
    setFormKcal('210');
    setFormProtein('12');
    setFormCarbs('22');
    setFormFats('7');
    setFormFiber('0');
    setFormSugar('0');
    setFormSodium('0');
    setFormImageUrl('');
    setFormVerified(true);
    setEditorOpen(true);
  };

  const openEditModal = (food: FoodItem) => {
    setEditingId(food.id);
    setFormName(food.name);
    setFormBrand(food.brand);
    setFormBarcode(food.barcode === 'N/A' ? '' : food.barcode);
    setFormServing(food.serving);
    setFormGrams(String(food.servingGrams || 100));
    setFormKcal(String(food.kcal));
    setFormProtein(String(food.protein));
    setFormCarbs(String(food.carbs));
    setFormFats(String(food.fats));
    setFormFiber(String(food.fiberG ?? 0));
    setFormSugar(String(food.sugarG ?? 0));
    setFormSodium(String(food.sodiumMg ?? 0));
    setFormImageUrl(food.rawImageUrl);
    setFormVerified(food.status === 'Verified');
    setEditorOpen(true);
  };

  const handleImageFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploadingImg(true);
    try {
      const publicUrl = await uploadProductImage(file);
      setFormImageUrl(publicUrl);
      showToast('Uploaded food photo to Supabase Storage.');
    } catch (err) {
      showToast(`Image upload failed: ${String(err)}`, 'error');
    } finally {
      setUploadingImg(false);
    }
  };

  const handleSaveFood = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!formName.trim() || savingFood) return;
    setSavingFood(true);
    const payload = {
      name: formName.trim(),
      brand: formBrand.trim() || 'SEHATI Catalog',
      barcode: formBarcode.trim() || undefined,
      servingDescription: formServing.trim() || '100g',
      servingGrams: Number(formGrams) || 100,
      calories: Math.max(0, Math.round(Number(formKcal) || 0)),
      proteinG: Math.max(0, Number(formProtein) || 0),
      carbsG: Math.max(0, Number(formCarbs) || 0),
      fatG: Math.max(0, Number(formFats) || 0),
      fiberG: Number(formFiber) || 0,
      sugarG: Number(formSugar) || 0,
      sodiumMg: Number(formSodium) || 0,
      imageUrl: formImageUrl.trim() || null,
      isVerified: formVerified,
    };

    try {
      if (editingId) {
        const updatedRow = await updateFoodProduct(editingId, payload);
        const mapped = mapFoodRowToItem(updatedRow);
        setFoods((prev) => prev.map((f) => (f.id === editingId ? mapped : f)));
        setSelectedId(mapped.id);
        showToast(`Updated "${mapped.name}" in Supabase Food Catalog.`);
      } else {
        const createdRow = await createFoodProduct(payload);
        const mapped = mapFoodRowToItem(createdRow);
        setFoods((prev) => [mapped, ...prev]);
        setSelectedId(mapped.id);
        showToast(`Saved "${mapped.name}" to Supabase Food Catalog.`);
      }
      setEditorOpen(false);
    } catch (err) {
      showToast(`Unable to save food item: ${String(err)}`, 'error');
    } finally {
      setSavingFood(false);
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
            <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm text-[11px]">
              <span className="material-symbols-outlined text-[13px]">dataset</span>
              Live Supabase Catalog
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
            onClick={() => {
              const csv = [
                'Name,Brand,Barcode,Serving,Calories,ProteinG,CarbsG,FatG,Status',
                ...foods.map(
                  (f) =>
                    `"${f.name.replace(/"/g, '""')}","${f.brand.replace(/"/g, '""')}","${f.barcode}","${f.serving}",${f.kcal},${f.protein},${f.carbs},${f.fats},${f.status}`
                ),
              ].join('\n');
              downloadTextFile('sehati_food_catalog.csv', csv);
              showToast(`Exported ${foods.length} catalog items as CSV.`);
            }}
            className="flex items-center gap-space-xs px-4 py-2.5 rounded-xl bg-surface-container-lowest text-on-surface hover:bg-surface-container-high font-label-md shadow-sm border border-[#E2E8F0] transition-all cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px] text-outline">file_download</span>
            <span>Export Catalog</span>
          </button>
          <button
            type="button"
            onClick={openAddModal}
            className="flex items-center gap-space-xs px-4 py-2.5 rounded-xl bg-primary text-on-primary hover:bg-primary-container font-label-md shadow-md transition-all cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">add_circle</span>
            <span>Add New Food Item</span>
          </button>
        </div>
      </div>

      {/* Live KPI Row */}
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
            <span className="font-metric-display text-metric-display text-on-surface">
              {foods.length.toLocaleString()}
            </span>
            <span className="font-body-sm text-on-surface-variant">items</span>
          </div>
          <span className="font-body-sm text-primary mt-2">From `food_products`</span>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between mb-space-sm">
            <span className="font-label-sm text-on-surface-variant uppercase tracking-wider">
              With Barcode
            </span>
            <div className="w-9 h-9 rounded-xl bg-secondary-fixed text-on-secondary-fixed flex items-center justify-center">
              <span className="material-symbols-outlined text-[20px]">qr_code_scanner</span>
            </div>
          </div>
          <div className="flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">
              {foods.filter((f) => f.barcode !== 'N/A' && f.barcode.trim().length > 0).length}
            </span>
            <span className="font-body-sm text-on-surface-variant">barcodes</span>
          </div>
          {(() => {
            const withBarcode = foods.filter((f) => f.barcode !== 'N/A' && f.barcode.trim().length > 0).length;
            const pct = foods.length > 0 ? Math.round((withBarcode / foods.length) * 100) : 0;
            return (
              <div className="flex items-center gap-2 mt-2">
                <div className="w-24 h-2 bg-surface-container rounded-full overflow-hidden">
                  <div className="h-full bg-secondary rounded-full" style={{ width: `${pct}%` }} />
                </div>
                <span className="font-label-sm text-on-surface-variant">{pct}% coverage</span>
              </div>
            );
          })()}
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between mb-space-sm">
            <span className="font-label-sm text-on-surface-variant uppercase tracking-wider">
              Verified Products
            </span>
            <div className="w-9 h-9 rounded-xl bg-tertiary-fixed text-on-tertiary-fixed flex items-center justify-center">
              <span className="material-symbols-outlined text-[20px]">verified</span>
            </div>
          </div>
          <div className="flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-on-surface">
              {foods.filter((f) => f.status === 'Verified').length}
            </span>
            <span className="font-body-sm text-on-surface-variant">verified</span>
          </div>
          <span className="font-body-sm text-on-surface-variant mt-2">
            Approved in catalog
          </span>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between mb-space-sm">
            <span className="font-label-sm text-on-surface-variant uppercase tracking-wider">
              Pending Submissions
            </span>
            <div className="w-9 h-9 rounded-xl bg-error-container text-on-error-container flex items-center justify-center">
              <span className="material-symbols-outlined text-[20px]">rate_review</span>
            </div>
          </div>
          <div className="flex items-baseline gap-2">
            <span className="font-metric-display text-metric-display text-error">
              {pendingSubmissionsCount}
            </span>
            <span className="font-body-sm text-on-surface-variant">in queue</span>
          </div>
          <span className="font-label-sm text-error mt-2 flex items-center gap-1.5">
            {pendingSubmissionsCount > 0 ? 'Awaiting admin review' : 'Queue clear'}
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
            <option>Verified Partner</option>
            <option>Community Verified</option>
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
                  onClick={async () => {
                    const selectedFoods = foods.filter((f) => checkedIds.includes(f.id));
                    try {
                      const updated = await recalculateFoodCalories(
                        selectedFoods.map((f) => ({
                          id: f.id,
                          proteinG: f.protein,
                          carbsG: f.carbs,
                          fatG: f.fats,
                        }))
                      );
                      const kcalById = new Map(updated.map((u) => [u.id, u.calories]));
                      setFoods((prev) =>
                        prev.map((f) =>
                          kcalById.has(f.id)
                            ? { ...f, kcal: kcalById.get(f.id)!, lastAudit: 'Just now' }
                            : f
                        )
                      );
                      showToast(`Recalculated & saved macros for ${checkedIds.length} item(s).`);
                      setCheckedIds([]);
                    } catch (err) {
                      showToast(`Failed to recalculate macros: ${String(err)}`, 'error');
                    }
                  }}
                  className="px-3 py-2 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-md hover:bg-surface-container-high transition-colors cursor-pointer"
                >
                  Batch Recalculate Macros
                </button>
                <button
                  type="button"
                  onClick={async () => {
                    try {
                      await updateFoodProductsBulk(checkedIds, { isVerified: true });
                      setFoods((prev) =>
                        prev.map((f) =>
                          checkedIds.includes(f.id)
                            ? { ...f, status: 'Verified', lastAudit: 'Just now' }
                            : f
                        )
                      );
                      showToast(`Marked ${checkedIds.length} item(s) as Clinically Verified.`);
                      setCheckedIds([]);
                    } catch (err) {
                      showToast(`Failed to verify items: ${String(err)}`, 'error');
                    }
                  }}
                  className="px-3 py-2 rounded-xl bg-primary/10 text-primary font-label-md hover:bg-primary/20 transition-colors cursor-pointer"
                >
                  Mark as Clinically Verified
                </button>
                <button
                  type="button"
                  onClick={async () => {
                    try {
                      await updateFoodProductsBulk(checkedIds, { isActive: false });
                      setFoods((prev) => prev.filter((f) => !checkedIds.includes(f.id)));
                      showToast(`Archived ${checkedIds.length} item(s) in Supabase.`, 'warning');
                      setCheckedIds([]);
                    } catch (err) {
                      showToast(`Failed to archive items: ${String(err)}`, 'error');
                    }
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
                onClick={() => openEditModal(activeFood)}
                className="w-full py-2.5 px-3 rounded-xl bg-primary text-on-primary font-label-md hover:bg-primary-container shadow-sm flex items-center justify-center gap-1.5 cursor-pointer"
              >
                <span className="material-symbols-outlined text-[18px]">edit</span>
                <span>Edit Item</span>
              </button>
              <button
                type="button"
                onClick={async () => {
                  const nextVerified = activeFood.status !== 'Verified';
                  try {
                    await updateFoodProductsBulk([activeFood.id], { isVerified: nextVerified });
                    setFoods((prev) =>
                      prev.map((f) =>
                        f.id === activeFood.id
                          ? {
                              ...f,
                              status: nextVerified ? 'Verified' : 'Needs Review',
                              lastAudit: 'Just now',
                            }
                          : f
                      )
                    );
                    showToast(
                      nextVerified
                        ? `Marked "${activeFood.name}" as Verified.`
                        : `Flagged "${activeFood.name}" for review.`,
                      nextVerified ? 'success' : 'warning'
                    );
                  } catch (err) {
                    showToast(`Failed to update verification: ${String(err)}`, 'error');
                  }
                }}
                className="w-full py-2.5 px-3 rounded-xl bg-surface-container text-on-surface font-label-md hover:bg-surface-container-high flex items-center justify-center gap-1.5 cursor-pointer"
              >
                <span className="material-symbols-outlined text-[18px]">
                  {activeFood.status === 'Verified' ? 'flag' : 'verified'}
                </span>
                <span>{activeFood.status === 'Verified' ? 'Flag Review' : 'Verify Item'}</span>
              </button>
            </div>

            <button
              type="button"
              onClick={() => navigate('/admin/activity-logs')}
              className="font-label-md text-primary hover:underline flex items-center justify-center gap-1 cursor-pointer"
            >
              <span>View Complete Clinical Audit Trail</span>
              <span className="material-symbols-outlined text-[16px]">arrow_forward</span>
            </button>
          </div>
        )}
      </div>

      {/* Add / Edit Food Modal */}
      {editorOpen && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto"
          onClick={() => setEditorOpen(false)}
        >
          <form
            onSubmit={handleSaveFood}
            onClick={(e) => e.stopPropagation()}
            className="bg-surface-container-lowest rounded-2xl shadow-2xl border border-[#E2E8F0] w-full max-w-2xl p-space-lg flex flex-col gap-space-md max-h-[90vh] overflow-y-auto"
          >
            <div className="flex items-center justify-between">
              <h3 className="font-headline-sm text-on-surface">
                {editingId ? 'Edit Food Item' : 'Add New Food Item'}
              </h3>
              <button
                type="button"
                onClick={() => setEditorOpen(false)}
                className="p-1 rounded-lg text-outline hover:bg-surface-container cursor-pointer"
              >
                <span className="material-symbols-outlined">close</span>
              </button>
            </div>

            {/* Image Preview & Upload */}
            <div className="flex flex-col sm:flex-row items-center gap-space-md p-3 rounded-xl bg-surface-container-low border border-[#E2E8F0]/70">
              <SmartImage
                src={formImageUrl.trim() || resolveFoodPhoto(formName) || ''}
                alt={formName || 'Food preview'}
                fallbackIcon="restaurant"
                className="w-20 h-20 rounded-xl object-cover shrink-0 bg-surface-container"
              />
              <div className="flex-1 w-full flex flex-col gap-2">
                <div className="flex items-center justify-between gap-2 flex-wrap">
                  <span className="font-label-sm text-on-surface">Product Photo</span>
                  <label className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-primary/10 text-primary hover:bg-primary/20 font-label-sm cursor-pointer">
                    <span className="material-symbols-outlined text-[16px]">upload</span>
                    <span>{uploadingImg ? 'Uploading...' : 'Upload Image'}</span>
                    <input
                      type="file"
                      accept="image/png,image/jpeg,image/webp"
                      disabled={uploadingImg}
                      onChange={handleImageFileChange}
                      className="hidden"
                    />
                  </label>
                </div>
                <input
                  value={formImageUrl}
                  onChange={(e) => setFormImageUrl(e.target.value)}
                  placeholder="https://... (auto-filled after upload, or paste URL)"
                  className="w-full h-9 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block font-label-sm mb-1">Food Item Name *</label>
                <input
                  required
                  value={formName}
                  onChange={(e) => setFormName(e.target.value)}
                  placeholder="e.g. Greek Yogurt Plain 0%"
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div>
                <label className="block font-label-sm mb-1">Brand / Source</label>
                <input
                  value={formBrand}
                  onChange={(e) => setFormBrand(e.target.value)}
                  placeholder="e.g. Chobani / SEHATI Kitchen"
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div>
                <label className="block font-label-sm mb-1">Barcode (EAN / UPC)</label>
                <input
                  value={formBarcode}
                  onChange={(e) => setFormBarcode(e.target.value)}
                  placeholder="e.g. 6223000762042"
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low font-mono focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div className="grid grid-cols-2 gap-2">
                <div>
                  <label className="block font-label-sm mb-1">Serving Label</label>
                  <input
                    value={formServing}
                    onChange={(e) => setFormServing(e.target.value)}
                    placeholder="100g / 1 cup"
                    className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                  />
                </div>
                <div>
                  <label className="block font-label-sm mb-1">Grams (g)</label>
                  <input
                    type="number"
                    value={formGrams}
                    onChange={(e) => setFormGrams(e.target.value)}
                    className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                  />
                </div>
              </div>
            </div>

            <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
              <div>
                <label className="block font-label-sm mb-1">Calories (kcal)</label>
                <input
                  type="number"
                  value={formKcal}
                  onChange={(e) => setFormKcal(e.target.value)}
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div>
                <label className="block font-label-sm mb-1">Protein (g)</label>
                <input
                  type="number"
                  step="0.1"
                  value={formProtein}
                  onChange={(e) => setFormProtein(e.target.value)}
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div>
                <label className="block font-label-sm mb-1">Carbs (g)</label>
                <input
                  type="number"
                  step="0.1"
                  value={formCarbs}
                  onChange={(e) => setFormCarbs(e.target.value)}
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div>
                <label className="block font-label-sm mb-1">Fats (g)</label>
                <input
                  type="number"
                  step="0.1"
                  value={formFats}
                  onChange={(e) => setFormFats(e.target.value)}
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
            </div>

            <div className="grid grid-cols-3 gap-3">
              <div>
                <label className="block font-label-sm mb-1">Fiber (g)</label>
                <input
                  type="number"
                  step="0.1"
                  value={formFiber}
                  onChange={(e) => setFormFiber(e.target.value)}
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div>
                <label className="block font-label-sm mb-1">Sugar (g)</label>
                <input
                  type="number"
                  step="0.1"
                  value={formSugar}
                  onChange={(e) => setFormSugar(e.target.value)}
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div>
                <label className="block font-label-sm mb-1">Sodium (mg)</label>
                <input
                  type="number"
                  step="1"
                  value={formSodium}
                  onChange={(e) => setFormSodium(e.target.value)}
                  className="w-full h-10 px-3 rounded-xl bg-surface-container-low focus:outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
            </div>

            <label className="flex items-center gap-2 font-body-sm text-on-surface cursor-pointer">
              <input
                type="checkbox"
                checked={formVerified}
                onChange={(e) => setFormVerified(e.target.checked)}
                className="w-4 h-4 accent-primary cursor-pointer"
              />
              <span>Clinically Verified (shown with Verified badge in app)</span>
            </label>

            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setEditorOpen(false)}
                className="px-4 py-2 rounded-xl bg-surface-container text-on-surface font-label-md cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="submit"
                disabled={savingFood || uploadingImg}
                className="px-5 py-2 rounded-xl bg-primary text-on-primary font-label-md cursor-pointer disabled:opacity-50"
              >
                {savingFood
                  ? 'Saving...'
                  : editingId
                  ? 'Save Changes'
                  : 'Save Food Item'}
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
