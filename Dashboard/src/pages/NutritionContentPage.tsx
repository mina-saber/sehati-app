import React, { useEffect, useMemo, useState } from 'react';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import { createMealWithRecipe, fetchMealsAndRecipes } from '../services/adminApi';

interface ArticleItem {
  id: string;
  title: string;
  pillar: string;
  readTime: string;
  lang: string;
  author: string;
  credential: string;
  initials: string;
  reads: string;
  status: 'Published' | 'Draft (Review)';
  modified: string;
  img?: string;
  summary: string;
}

const INITIAL_ARTICLES: ArticleItem[] = [
  {
    id: 'a1',
    title: 'Understanding Macronutrient Ratios for Sustainable Weight Loss',
    pillar: 'Weight Management',
    readTime: '5 min read',
    lang: 'EN + AR',
    author: 'SEHATI Clinical Team',
    credential: 'Dietary Board Lead',
    initials: 'SC',
    reads: '48,210',
    status: 'Published',
    modified: 'Oct 12, 2024',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCPPRDGRL6xyKJXIzkldL1wbLhwsJAa3c3dTK-hmTYRz4b1ul40x6RfCIRuuCNt6k-iYaibM4FsCAkkHDimWhuA1YVm2PkHG-F4KCWYQoAROTmpLrAorumw3rjnAbfpbPj261B30XK_Gl0tjTITqxSgQzd9Io_MooDi2RhOyAteNg8z4dLBoGHu1HM6AgyYfKB7gtK3FUUNNZqJbqpOscpLWRBucKTr69UCtGK-Fero',
    summary:
      'Caloric restriction alone often leads to muscle catabolism and metabolic slowdown. By calibrating your macronutrient distribution, your body preserves lean tissue while mobilizing stored lipid reserves...',
  },
  {
    id: 'a2',
    title: 'The Definitive Guide to Dietary Fiber & Gut Health',
    pillar: 'Macronutrients',
    readTime: '7 min read',
    lang: 'EN',
    author: 'Dr. Reem Al-Fassi',
    credential: 'Gastroenterologist MD',
    initials: 'RA',
    reads: '34,180',
    status: 'Published',
    modified: 'Oct 08, 2024',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBl5v-a1wVQG9O4EnBlcoPn-_LkNiqzPX2AwDTakfjgC3nNxnjEO9LSkatvHN0F78MKvSlbG-SRMkw-Bq8UZHN8pga2jVx_xBXpAdFK-xMapZTcYFGtyThWHzLNs42Mvir4uSNXaT80weV1gd8JI2lhsJVzdni1MsFzATYIgFd5qU_Q860zl_I50S3BhRM_GMjxPpauGrd1LGVW7sZ3_HILco4LcY99NThJOUo4TlDI',
    summary:
      'Soluble and insoluble fibers modulate glycemic response, support short-chain fatty acid production, and improve satiety signaling across daily meal windows.',
  },
  {
    id: 'a3',
    title: 'Optimizing Protein Intake Around Resistance Training',
    pillar: 'Fitness & Muscle',
    readTime: '4 min read',
    lang: 'EN + AR',
    author: 'Sports Nutrition Specialist',
    credential: 'Performance Lead',
    initials: 'SN',
    reads: '29,400',
    status: 'Published',
    modified: 'Sep 28, 2024',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuD5k44iiPRrzp0Z3-Mq6o1JU1Q0dNVJ3sKY3r6i21XbxDyl75ONlQPvKpz8W8Aux5TqvCveWeZInjkpSkjZnea-HpFxHhahPfWHa1016b7R8dnxU7Z6tWuBe6ehFxVDlVQagl-dxGH828qMpQ3BdWwAXthSJOSMwiwOdW8d1euLTtlO3cg63kLnU1jut8yzyrgXYCeuRJba7fpq5S8LInl8MrA9xL2mLbQfgXSW4cXq',
    summary:
      'Distributing 25–40g of leucine-rich protein every 3–4 hours maximizes myofibrillar protein synthesis and speeds muscular recovery.',
  },
  {
    id: 'a4',
    title: 'Intermittent Fasting & Caloric Deficits: Myths vs Science',
    pillar: 'Weight Management',
    readTime: '8 min read',
    lang: 'EN',
    author: 'Nutrition Research Lead',
    credential: 'Metabolic PhD',
    initials: 'NL',
    reads: '—',
    status: 'Draft (Review)',
    modified: 'Yesterday, 18:42',
    summary:
      'Time-restricted feeding aligns circadian insulin sensitivity, though total weekly energy balance remains the primary driver of fat mass reduction.',
  },
];

const MEALS_CATALOG = [
  {
    name: 'Mediterranean Salmon Quinoa Bowl',
    type: 'Clinical Meal • High Protein',
    ingredients: 'Salmon fillet, quinoa, cucumber, cherry tomatoes, kalamata olives, feta',
    serving: '380g / 1 bowl',
    kcal: 520,
    p: 42,
    c: 38,
    f: 18,
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCPPRDGRL6xyKJXIzkldL1wbLhwsJAa3c3dTK-hmTYRz4b1ul40x6RfCIRuuCNt6k-iYaibM4FsCAkkHDimWhuA1YVm2PkHG-F4KCWYQoAROTmpLrAorumw3rjnAbfpbPj261B30XK_Gl0tjTITqxSgQzd9Io_MooDi2RhOyAteNg8z4dLBoGHu1HM6AgyYfKB7gtK3FUUNNZqJbqpOscpLWRBucKTr69UCtGK-Fero',
  },
  {
    name: 'Greek Grilled Chicken Salad',
    type: 'Recipe • Keto / Low Carb',
    ingredients: 'Herb grilled chicken breast, romaine lettuce, oregano, extra virgin olive oil',
    serving: '320g / 1 plate',
    kcal: 410,
    p: 46,
    c: 12,
    f: 16,
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBl5v-a1wVQG9O4EnBlcoPn-_LkNiqzPX2AwDTakfjgC3nNxnjEO9LSkatvHN0F78MKvSlbG-SRMkw-Bq8UZHN8pga2jVx_xBXpAdFK-xMapZTcYFGtyThWHzLNs42Mvir4uSNXaT80weV1gd8JI2lhsJVzdni1MsFzATYIgFd5qU_Q860zl_I50S3BhRM_GMjxPpauGrd1LGVW7sZ3_HILco4LcY99NThJOUo4TlDI',
  },
  {
    name: 'Avocado Poached Egg Toast',
    type: 'Breakfast Meal • Heart Healthy',
    ingredients: 'Sourdough rye bread, 2 free-range eggs, crushed hass avocado, chia seeds',
    serving: '210g / 2 slices',
    kcal: 360,
    p: 18,
    c: 28,
    f: 20,
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDg4Fnx9PDwLROXIO4oH8yDMLDubcnWDlyYwpiEg_t5q_oZHk-aDKo_Madq7ixEKe2nrJz4Cyzfv-vmKoYvQQmLGxZ-9nb_wQl2K9CzFyO8T8TqNTbniU94d78x3NTdySbWE__NkbGweQIe7BJsJa6YTTdAD45MeqIuK1UKB_mkPUlrX7VSKQHe4ohOAyPO2PWhIzW5O_fPkQQDs9snvggDW8SFedwytO2WrYueF9wF',
  },
];

export function NutritionContentPage() {
  const { showToast } = useToast();
  const [articles, setArticles] = useState<ArticleItem[]>(INITIAL_ARTICLES);
  const [activeCategory, setActiveCategory] = useState('Nutrition Articles');
  const [search, setSearch] = useState('');
  const [selectedArticleId, setSelectedArticleId] = useState('a1');
  const [createModalOpen, setCreateModalOpen] = useState(false);

  const [formTitle, setFormTitle] = useState('Understanding Macronutrient Ratios for Sustainable Weight Loss');
  const [formPillar, setFormPillar] = useState('Weight Management');
  const [formAuthor, setFormAuthor] = useState('SEHATI Clinical Team');
  const [formSummary, setFormSummary] = useState(
    'Calibrating macronutrient distribution preserves lean tissue while optimizing lipid mobilization.'
  );
  const [formType, setFormType] = useState<'Nutrition Article' | 'Clinical Guide'>('Nutrition Article');
  const [formReadTime, setFormReadTime] = useState('5 min read');
  const [formLangEn, setFormLangEn] = useState(true);
  const [formLangAr, setFormLangAr] = useState(true);
  const [formGoal, setFormGoal] = useState('Fat Loss & Metabolic Conditioning');
  const [formTags, setFormTags] = useState('#macros, #protein, #diet, #weightloss');
  const [mealsCatalog, setMealsCatalog] = useState(MEALS_CATALOG);

  useEffect(() => {
    let active = true;
    fetchMealsAndRecipes()
      .then((rows) => {
        if (!active || rows.length === 0) return;
        setMealsCatalog(
          rows.map((m) => ({
            name: m.title,
            type: `${m.slotType || 'Meal'} • ${m.dietaryTags.join(', ') || 'Balanced'}`,
            ingredients: m.recipeInstructions || m.description || 'Verified SEHATI meal',
            serving: m.prepTimeMinutes ? `${m.prepTimeMinutes} min prep` : '1 serving',
            kcal: m.calories,
            p: m.proteinG,
            c: m.carbsG,
            f: m.fatG,
            img: m.imageUrl || MEALS_CATALOG[0].img,
          }))
        );
      })
      .catch(() => {});
    return () => {
      active = false;
    };
  }, []);

  const filteredArticles = useMemo(() => {
    const q = search.trim().toLowerCase();
    return articles.filter((a) => !q || a.title.toLowerCase().includes(q) || a.pillar.toLowerCase().includes(q));
  }, [articles, search]);

  const previewArticle = articles.find((a) => a.id === selectedArticleId) ?? articles[0];

  const handlePublishArticle = async (asDraft: boolean) => {
    const title = formTitle.trim() || 'New Clinical Nutrition Guide';
    const newArt: ArticleItem = {
      id: `a-${Date.now()}`,
      title,
      pillar: formPillar,
      readTime: formReadTime.trim() || '5 min read',
      lang: formLangEn && formLangAr ? 'EN + AR' : formLangEn ? 'EN' : formLangAr ? 'AR' : 'EN',
      author: formAuthor.trim() || 'SEHATI Clinical Team',
      credential: 'Clinical Board',
      initials: 'SC',
      reads: asDraft ? '—' : '120',
      status: asDraft ? 'Draft (Review)' : 'Published',
      modified: 'Just now',
      img: articles[0].img,
      summary: formSummary,
    };
    if (!asDraft) {
      try {
        await createMealWithRecipe({
          title,
          description: formSummary,
          slotType: 'lunch',
          prepTimeMinutes: 15,
          calories: 420,
          proteinG: 32,
          carbsG: 40,
          fatG: 14,
          instructions: formSummary,
        });
      } catch {
        // Continue updating local preview if guide is article-only
      }
    }
    setArticles((prev) => [newArt, ...prev]);
    setSelectedArticleId(newArt.id);
    setCreateModalOpen(false);
    showToast(asDraft ? 'Saved article as Draft.' : `Published "${newArt.title}" to SEHATI App.`);
  };

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full gap-space-lg max-w-[1600px] mx-auto">
      {/* Header */}
      <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-space-md">
        <div className="flex flex-col gap-1">
          <div className="flex items-center gap-2">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              Food &amp; Nutrition
            </span>
            <span className="text-outline text-xs">/</span>
            <span className="font-label-sm uppercase tracking-wider text-primary font-semibold">
              Nutrition Content
            </span>
          </div>
          <h1 className="font-headline-md text-headline-md text-on-surface tracking-tight">
            Nutrition Content Management
          </h1>
          <p className="font-body-md text-on-surface-variant max-w-3xl">
            Manage curated clinical meals, healthy recipes, educational articles, and evidence-based
            nutrition guides served across the SEHATI mobile ecosystem.
          </p>
        </div>

        <div className="flex items-center gap-space-sm shrink-0 flex-wrap">
          <button
            type="button"
            onClick={() => setCreateModalOpen(true)}
            className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-primary text-on-primary hover:bg-primary-container transition-all shadow-md font-label-md cursor-pointer"
          >
            <span className="material-symbols-outlined text-[20px]">add_circle</span>
            <span>+ Create Article/Guide</span>
          </button>
        </div>
      </div>

      {/* Category Tabs */}
      <div className="flex items-center gap-2 p-1.5 bg-surface-container-low rounded-2xl w-full max-w-2xl border border-[#E2E8F0] shadow-sm overflow-x-auto">
        {[
          { name: 'Meals', count: 42, icon: 'lunch_dining' },
          { name: 'Recipes', count: 58, icon: 'skillet' },
          { name: 'Nutrition Articles', count: 91, icon: 'article' },
          { name: 'Nutrition Guides', count: 35, icon: 'menu_book' },
        ].map((tab) => {
          const isAct = activeCategory === tab.name;
          return (
            <button
              key={tab.name}
              type="button"
              onClick={() => setActiveCategory(tab.name)}
              className={`flex-1 py-2.5 px-3 rounded-xl font-label-md text-sm font-semibold transition-all flex items-center justify-center gap-2 whitespace-nowrap cursor-pointer ${
                isAct
                  ? 'bg-[#059669] text-white shadow-sm'
                  : 'text-on-surface-variant hover:text-on-surface hover:bg-surface-container'
              }`}
            >
              <span className="material-symbols-outlined text-[18px]">{tab.icon}</span>
              <span>{tab.name}</span>
              <span
                className={`px-1.5 py-0.5 rounded-md text-xs ${
                  isAct ? 'bg-emerald-700/80 text-white' : 'bg-surface-container-high text-on-surface-variant'
                }`}
              >
                {tab.count}
              </span>
            </button>
          );
        })}
      </div>

      {/* KPI Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-space-md">
        <div className="p-space-lg rounded-2xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm uppercase tracking-wider text-outline block mb-1">
                Published Guides &amp; Meals
              </span>
              <div className="flex items-baseline gap-2">
                <span className="font-metric-display text-metric-display text-on-surface font-bold">
                  186
                </span>
                <span className="font-label-sm text-primary font-semibold">Live in app</span>
              </div>
            </div>
            <div className="w-10 h-10 rounded-xl bg-primary/10 text-primary flex items-center justify-center">
              <span className="material-symbols-outlined text-[22px]">auto_stories</span>
            </div>
          </div>
          <span className="mt-4 font-body-sm text-on-surface-variant">
            98.4% clinical validation score
          </span>
        </div>

        <div className="p-space-lg rounded-2xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm uppercase tracking-wider text-outline block mb-1">
                Drafts &amp; In-Review
              </span>
              <div className="flex items-baseline gap-2">
                <span className="font-metric-display text-metric-display text-on-surface font-bold">
                  5
                </span>
                <span className="font-label-sm text-tertiary font-semibold">Pending approval</span>
              </div>
            </div>
            <div className="w-10 h-10 rounded-xl bg-tertiary-container/20 text-tertiary flex items-center justify-center">
              <span className="material-symbols-outlined text-[22px]">pending_actions</span>
            </div>
          </div>
          <span className="mt-4 font-body-sm text-on-surface-variant">
            2 scheduled for next release
          </span>
        </div>

        <div className="p-space-lg rounded-2xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm uppercase tracking-wider text-outline block mb-1">
                Total Reader Views
              </span>
              <div className="flex items-baseline gap-2">
                <span className="font-metric-display text-metric-display text-on-surface font-bold">
                  420.5k
                </span>
                <span className="font-label-sm text-secondary font-semibold">+18.4%</span>
              </div>
            </div>
            <div className="w-10 h-10 rounded-xl bg-secondary-container/30 text-secondary flex items-center justify-center">
              <span className="material-symbols-outlined text-[22px]">visibility</span>
            </div>
          </div>
          <span className="mt-4 font-body-sm text-on-surface-variant">
            Mobile impressions this month
          </span>
        </div>

        <div className="p-space-lg rounded-2xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-start justify-between">
            <div>
              <span className="font-label-sm uppercase tracking-wider text-outline block mb-1">
                Top Health Pillar
              </span>
              <span className="font-title-sm text-on-surface font-bold block">
                Weight &amp; High-Protein
              </span>
              <span className="font-label-sm text-primary font-semibold">34% of read time</span>
            </div>
            <div className="w-10 h-10 rounded-xl bg-primary-fixed text-on-primary-fixed flex items-center justify-center">
              <span className="material-symbols-outlined text-[22px]">pie_chart</span>
            </div>
          </div>
          <div className="w-full bg-surface-container h-2 rounded-full overflow-hidden flex mt-3">
            <div className="bg-primary h-full" style={{ width: '34%' }} />
            <div className="bg-secondary-container h-full" style={{ width: '28%' }} />
            <div className="bg-tertiary-container h-full" style={{ width: '22%' }} />
          </div>
        </div>
      </div>

      {/* Main Split Layout: Tables + Mobile App Preview */}
      <div className="grid grid-cols-1 2xl:grid-cols-12 gap-space-lg items-start">
        <div className="2xl:col-span-8 flex flex-col gap-space-lg">
          {/* Meals & Recipes Catalog */}
          <div className="bg-surface-container-lowest rounded-2xl p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="flex items-center justify-between pb-3 border-b border-surface-container">
              <div>
                <h2 className="font-title-md text-on-surface font-semibold">
                  Meals &amp; Recipes Catalog
                </h2>
                <p className="font-body-sm text-on-surface-variant">
                  Clinically approved whole meals and recipes with precise macro metrics.
                </p>
              </div>
              <span className="px-2.5 py-0.5 rounded-full bg-primary/10 text-primary font-label-sm text-xs">
                100 Active Items
              </span>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left font-body-md">
                <thead>
                  <tr className="bg-surface-container text-on-surface-variant font-label-sm uppercase tracking-wider">
                    <th className="py-3 px-3">Meal / Recipe Name</th>
                    <th className="py-3 px-3">Ingredients</th>
                    <th className="py-3 px-3">Serving</th>
                    <th className="py-3 px-3">Macronutrients</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-surface-container font-body-sm">
                  {mealsCatalog.map((m) => (
                    <tr key={m.name} className="hover:bg-surface-container-low/60">
                      <td className="py-3 px-3">
                        <div className="flex items-center gap-3">
                          <SmartImage
                            src={m.img}
                            alt={m.name}
                            className="w-11 h-11 rounded-xl object-cover shrink-0"
                          />
                          <div>
                            <span className="font-label-md text-on-surface block">{m.name}</span>
                            <span className="text-[11px] text-on-surface-variant">{m.type}</span>
                          </div>
                        </div>
                      </td>
                      <td className="py-3 px-3 max-w-[200px] text-xs text-on-surface-variant">
                        {m.ingredients}
                      </td>
                      <td className="py-3 px-3 whitespace-nowrap">
                        <span className="px-2 py-1 rounded-lg bg-surface-container text-xs font-medium">
                          {m.serving}
                        </span>
                      </td>
                      <td className="py-3 px-3">
                        <div className="flex items-center gap-1 flex-wrap">
                          <span className="px-2 py-0.5 rounded bg-surface-container-high font-label-sm text-[11px]">
                            {m.kcal} kcal
                          </span>
                          <span className="px-2 py-0.5 rounded bg-emerald-100 text-emerald-800 font-label-sm text-[11px]">
                            P: {m.p}g
                          </span>
                          <span className="px-2 py-0.5 rounded bg-amber-100 text-amber-900 font-label-sm text-[11px]">
                            C: {m.c}g
                          </span>
                          <span className="px-2 py-0.5 rounded bg-blue-100 text-blue-800 font-label-sm text-[11px]">
                            F: {m.f}g
                          </span>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {/* Search & Articles Table */}
          <div className="bg-surface-container-lowest p-space-md rounded-2xl shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="relative">
              <span className="material-symbols-outlined absolute left-3 top-2.5 text-outline text-[20px]">
                search
              </span>
              <input
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="w-full h-11 pl-10 pr-4 bg-surface-container-low rounded-xl font-body-md text-on-surface placeholder:text-outline focus:outline-none"
                placeholder="Search articles by title, author, or pillar..."
                type="text"
              />
            </div>

            <div className="overflow-x-auto">
              <table className="w-full text-left font-body-md">
                <thead>
                  <tr className="bg-surface-container text-on-surface-variant font-label-sm uppercase tracking-wider">
                    <th className="py-3 px-4">Article Title &amp; Pillar</th>
                    <th className="py-3 px-4">Author</th>
                    <th className="py-3 px-4 text-right">App Reads</th>
                    <th className="py-3 px-4 text-center">Status</th>
                    <th className="py-3 px-4 text-center">Preview</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-surface-container">
                  {filteredArticles.map((art) => (
                    <tr
                      key={art.id}
                      onClick={() => setSelectedArticleId(art.id)}
                      className={`cursor-pointer transition-colors ${
                        previewArticle.id === art.id
                          ? 'bg-primary-fixed/15'
                          : 'hover:bg-surface-container-low/50'
                      }`}
                    >
                      <td className="py-3.5 px-4">
                        <div className="flex items-start gap-3">
                          <SmartImage
                            src={art.img}
                            alt={art.title}
                            fallbackIcon="article"
                            className="w-11 h-11 rounded-xl object-cover shrink-0"
                          />
                          <div>
                            <span className="font-title-sm text-on-surface font-semibold line-clamp-1">
                              {art.title}
                            </span>
                            <div className="flex items-center gap-2 mt-1 text-xs text-on-surface-variant">
                              <span className="px-2 py-0.5 rounded bg-secondary-container/40 text-on-secondary-container font-label-sm text-[11px]">
                                {art.pillar}
                              </span>
                              <span>{art.readTime}</span>
                              <span>• {art.lang}</span>
                            </div>
                          </div>
                        </div>
                      </td>
                      <td className="py-3.5 px-4 text-sm">
                        <span className="font-medium block">{art.author}</span>
                        <span className="text-xs text-outline">{art.credential}</span>
                      </td>
                      <td className="py-3.5 px-4 text-right tabular-nums font-medium">
                        {art.reads}
                      </td>
                      <td className="py-3.5 px-4 text-center">
                        <span
                          className={`px-2.5 py-1 rounded-full font-label-sm text-[11px] ${
                            art.status === 'Published'
                              ? 'bg-primary-fixed text-on-primary-fixed'
                              : 'bg-tertiary-fixed text-on-tertiary-fixed'
                          }`}
                        >
                          {art.status}
                        </span>
                      </td>
                      <td className="py-3.5 px-4 text-center">
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            setSelectedArticleId(art.id);
                          }}
                          className="p-1.5 rounded-lg text-primary bg-primary/10 hover:bg-primary/20 cursor-pointer"
                          title="Mobile Preview"
                        >
                          <span className="material-symbols-outlined text-[18px]">smartphone</span>
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>

        {/* Right: Interactive Live Mobile Preview */}
        <div className="2xl:col-span-4 flex flex-col gap-space-md">
          <div className="bg-surface-container-lowest rounded-3xl p-space-md shadow-md border border-[#E2E8F0] flex flex-col">
            <div className="flex items-center justify-between pb-3 mb-3">
              <div className="flex items-center gap-2">
                <span className="w-2.5 h-2.5 rounded-full bg-primary animate-pulse" />
                <span className="font-title-sm text-on-surface font-semibold">Live App Preview</span>
                <span className="px-2 py-0.5 rounded-full bg-surface-container font-label-sm text-[10px]">
                  iOS / Android
                </span>
              </div>
            </div>

            {/* Phone Shell */}
            <div className="w-full max-w-[340px] mx-auto bg-inverse-surface rounded-[40px] p-3 shadow-xl flex flex-col">
              <div className="w-28 h-4 bg-black rounded-full mx-auto mb-2 flex items-center justify-end px-2">
                <div className="w-2 h-2 rounded-full bg-inverse-surface/80" />
              </div>
              <div className="w-full bg-surface rounded-[30px] overflow-hidden flex flex-col max-h-[540px] overflow-y-auto">
                <div className="h-12 px-4 bg-surface/90 backdrop-blur-md flex items-center justify-between sticky top-0 z-10">
                  <span className="material-symbols-outlined text-[18px]">arrow_back</span>
                  <span className="font-label-sm text-[12px] text-on-surface-variant font-semibold">
                    SEHATI Learning
                  </span>
                  <span className="material-symbols-outlined text-[18px] text-primary icon-filled">
                    bookmark
                  </span>
                </div>
                <div className="w-full h-40 relative overflow-hidden shrink-0">
                  <SmartImage
                    src={previewArticle.img}
                    alt={previewArticle.title}
                    fallbackIcon="article"
                    className="w-full h-full object-cover"
                  />
                  <div className="absolute inset-0 bg-gradient-to-t from-black/70 via-transparent to-transparent" />
                  <div className="absolute bottom-3 left-3 right-3 flex items-center justify-between text-white">
                    <span className="px-2.5 py-0.5 rounded-full bg-primary/90 font-label-sm text-[10px]">
                      {previewArticle.pillar}
                    </span>
                    <span className="font-label-sm text-[11px]">{previewArticle.readTime}</span>
                  </div>
                </div>
                <div className="p-4 flex flex-col gap-3">
                  <h3 className="font-headline-sm text-on-surface leading-snug">
                    {previewArticle.title}
                  </h3>
                  <div className="flex items-center gap-2 py-2 border-y border-surface-container-high/60">
                    <div className="w-8 h-8 rounded-full bg-primary-fixed text-on-primary-fixed flex items-center justify-center font-bold text-xs">
                      {previewArticle.initials}
                    </div>
                    <div>
                      <span className="font-label-md text-on-surface block leading-none">
                        {previewArticle.author}
                      </span>
                      <span className="font-body-sm text-[11px] text-on-surface-variant">
                        Validated by Clinical Nutrition Board
                      </span>
                    </div>
                  </div>
                  <p className="font-body-md text-[13px] leading-relaxed text-on-surface-variant">
                    {previewArticle.summary}
                  </p>
                  <div className="p-3 rounded-2xl bg-primary-fixed/30 flex items-start gap-2">
                    <span className="material-symbols-outlined text-primary text-[18px]">
                      lightbulb
                    </span>
                    <span className="text-xs text-on-surface-variant">
                      Aim for 1.6g to 2.2g of bioavailable protein per kg of target weight.
                    </span>
                  </div>
                </div>
              </div>
              <div className="w-32 h-1 bg-white/40 rounded-full mx-auto mt-2" />
            </div>

            <div className="flex items-center gap-2 mt-4">
              <button
                type="button"
                onClick={() => {
                  setArticles((prev) =>
                    prev.map((a) =>
                      a.id === previewArticle.id ? { ...a, status: 'Draft (Review)' } : a
                    )
                  );
                  showToast('Reverted article to Draft.', 'info');
                }}
                className="flex-1 py-2 rounded-xl bg-surface-container text-on-surface hover:bg-surface-container-high font-label-sm text-xs font-semibold cursor-pointer"
              >
                Revert to Draft
              </button>
              <button
                type="button"
                onClick={() => {
                  setArticles((prev) =>
                    prev.map((a) =>
                      a.id === previewArticle.id ? { ...a, status: 'Published' } : a
                    )
                  );
                  showToast(`Pushed mobile update for "${previewArticle.title}".`);
                }}
                className="flex-1 py-2 rounded-xl bg-primary text-on-primary hover:bg-primary-container font-label-sm text-xs font-semibold shadow-sm cursor-pointer"
              >
                Push Mobile Update
              </button>
            </div>
          </div>
        </div>
      </div>

      {/* Create Article / Guide Modal */}
      {createModalOpen && (
        <div
          className="fixed inset-0 bg-inverse-surface/50 backdrop-blur-sm z-50 flex items-center justify-center p-4 overflow-y-auto"
          onClick={() => setCreateModalOpen(false)}
        >
          <div
            className="bg-surface-container-lowest rounded-2xl shadow-2xl w-full max-w-2xl overflow-hidden border border-[#E2E8F0] flex flex-col max-h-[90vh]"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="px-6 py-4 border-b border-[#E2E8F0]/80 flex items-start justify-between gap-4">
              <div>
                <h2 className="font-headline-sm text-on-surface font-bold">
                  Create New Article / Nutrition Guide
                </h2>
                <p className="font-body-sm text-on-surface-variant mt-0.5">
                  Author and publish peer-reviewed clinical educational content for SEHATI mobile
                  companion app.
                </p>
              </div>
              <button
                type="button"
                onClick={() => setCreateModalOpen(false)}
                className="p-1.5 rounded-lg text-outline hover:bg-surface-container cursor-pointer"
              >
                <span className="material-symbols-outlined text-[20px]">close</span>
              </button>
            </div>
            <div className="p-6 overflow-y-auto flex flex-col gap-4">
              {/* Content Type Segmented Control */}
              <div className="flex flex-col gap-1.5">
                <span className="font-label-sm text-[11px] uppercase tracking-wider text-outline">
                  Content Type
                </span>
                <div className="grid grid-cols-2 gap-2 p-1 rounded-xl bg-surface-container">
                  {(['Nutrition Article', 'Clinical Guide'] as const).map((t) => (
                    <button
                      key={t}
                      type="button"
                      onClick={() => setFormType(t)}
                      className={`h-10 rounded-lg font-label-md flex items-center justify-center gap-2 transition-colors cursor-pointer ${
                        formType === t
                          ? 'bg-primary text-on-primary shadow-sm'
                          : 'text-on-surface-variant hover:text-on-surface'
                      }`}
                    >
                      <span className="material-symbols-outlined text-[18px]">
                        {t === 'Nutrition Article' ? 'article' : 'menu_book'}
                      </span>
                      <span>{t}</span>
                    </button>
                  ))}
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
                <div className="sm:col-span-2">
                  <label className="font-label-sm text-on-surface block mb-1">Article Title *</label>
                  <input
                    value={formTitle}
                    onChange={(e) => setFormTitle(e.target.value)}
                    className="w-full px-3.5 py-2.5 rounded-xl bg-surface-container-low font-body-md text-on-surface focus:outline-none focus:ring-2 focus:ring-primary"
                  />
                </div>
                <div>
                  <label className="font-label-sm text-on-surface block mb-1">Pillar / Category</label>
                  <select
                    value={formPillar}
                    onChange={(e) => setFormPillar(e.target.value)}
                    className="w-full px-3.5 py-2.5 rounded-xl bg-surface-container-low font-body-md text-on-surface focus:outline-none cursor-pointer"
                  >
                    <option>Weight Management</option>
                    <option>Macronutrients</option>
                    <option>Fitness &amp; Muscle</option>
                    <option>Meal Prep Basics</option>
                  </select>
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 items-end">
                <div>
                  <label className="font-label-sm text-on-surface block mb-1">
                    Primary Author / Credential
                  </label>
                  <input
                    value={formAuthor}
                    onChange={(e) => setFormAuthor(e.target.value)}
                    className="w-full px-3.5 py-2.5 rounded-xl bg-surface-container-low font-body-md text-on-surface focus:outline-none focus:ring-2 focus:ring-primary"
                  />
                </div>
                <div>
                  <label className="font-label-sm text-on-surface block mb-1">
                    Estimated Read Time
                  </label>
                  <input
                    value={formReadTime}
                    onChange={(e) => setFormReadTime(e.target.value)}
                    className="w-full px-3.5 py-2.5 rounded-xl bg-surface-container-low font-body-md text-on-surface focus:outline-none focus:ring-2 focus:ring-primary"
                  />
                </div>
                <div>
                  <label className="font-label-sm text-on-surface block mb-1">Target Languages</label>
                  <div className="flex items-center gap-2">
                    <button
                      type="button"
                      onClick={() => setFormLangEn((p) => !p)}
                      className={`px-3 py-2.5 rounded-xl font-label-sm flex items-center gap-1.5 border transition-colors cursor-pointer ${
                        formLangEn
                          ? 'bg-secondary-container text-on-secondary-container border-transparent'
                          : 'bg-surface-container-low text-on-surface-variant border-[#E2E8F0]'
                      }`}
                    >
                      <span className="material-symbols-outlined text-[16px]">
                        {formLangEn ? 'check_box' : 'check_box_outline_blank'}
                      </span>
                      English (EN)
                    </button>
                    <button
                      type="button"
                      onClick={() => setFormLangAr((p) => !p)}
                      className={`px-3 py-2.5 rounded-xl font-label-sm flex items-center gap-1.5 border transition-colors cursor-pointer ${
                        formLangAr
                          ? 'bg-primary-fixed text-on-primary-fixed border-transparent'
                          : 'bg-surface-container-low text-on-surface-variant border-[#E2E8F0]'
                      }`}
                    >
                      <span className="material-symbols-outlined text-[16px]">
                        {formLangAr ? 'check_box' : 'check_box_outline_blank'}
                      </span>
                      Arabic (ع)
                    </button>
                  </div>
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label className="font-label-sm text-on-surface block mb-1">Target Health Goal</label>
                  <select
                    value={formGoal}
                    onChange={(e) => setFormGoal(e.target.value)}
                    className="w-full px-3.5 py-2.5 rounded-xl bg-surface-container-low font-body-md text-on-surface focus:outline-none cursor-pointer"
                  >
                    <option>Fat Loss &amp; Metabolic Conditioning</option>
                    <option>Muscle Gain &amp; Performance</option>
                    <option>General Wellness &amp; Maintenance</option>
                    <option>Clinical Weight Restoration</option>
                  </select>
                </div>
                <div>
                  <label className="font-label-sm text-on-surface block mb-1">Primary Mobile Tags</label>
                  <input
                    value={formTags}
                    onChange={(e) => setFormTags(e.target.value)}
                    className="w-full px-3.5 py-2.5 rounded-xl bg-surface-container-low font-body-md text-on-surface focus:outline-none focus:ring-2 focus:ring-primary"
                  />
                </div>
              </div>

              {/* Cover / Header Image Dropzone */}
              <div className="flex flex-col gap-1.5">
                <span className="font-label-sm text-on-surface">Cover / Header Image</span>
                <button
                  type="button"
                  onClick={() => showToast('Cover image picker opened (Demo mode).', 'info')}
                  className="w-full py-6 px-4 rounded-xl border-2 border-dashed border-[#E2E8F0] bg-surface-container-low/60 hover:bg-surface-container flex flex-col items-center gap-1.5 transition-colors cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[28px] text-primary">
                    add_photo_alternate
                  </span>
                  <span className="font-label-md text-on-surface">
                    Click to upload cover photo or drag &amp; drop
                  </span>
                  <span className="font-body-sm text-[11px] text-outline">
                    PNG, JPG, or WEBP up to 10MB • Recommended ratio 16:9 for mobile feed
                  </span>
                </button>
              </div>

              <div>
                <label className="font-label-sm text-on-surface block mb-1">
                  Executive Summary / Key Takeaway
                </label>
                <textarea
                  rows={3}
                  value={formSummary}
                  onChange={(e) => setFormSummary(e.target.value)}
                  className="w-full px-3.5 py-2.5 rounded-xl bg-surface-container-low font-body-md text-on-surface focus:outline-none focus:ring-2 focus:ring-primary resize-none"
                />
              </div>
            </div>
            <div className="px-6 py-4 bg-surface-container-low border-t border-[#E2E8F0]/80 flex flex-wrap items-center justify-end gap-3">
              <button
                type="button"
                onClick={() => setCreateModalOpen(false)}
                className="px-4 py-2 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-md hover:bg-surface-container-high cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => handlePublishArticle(true)}
                className="px-4 py-2 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface font-label-md hover:bg-surface-container-high cursor-pointer"
              >
                Save as Draft
              </button>
              <button
                type="button"
                onClick={() => handlePublishArticle(false)}
                className="px-5 py-2 rounded-xl bg-primary hover:bg-primary-container text-on-primary font-label-md flex items-center gap-2 shadow-md cursor-pointer"
              >
                <span className="material-symbols-outlined text-[18px]">publish</span>
                <span>Publish Article / Guide</span>
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
