import React, { useCallback, useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { SmartImage } from '../components/SmartImage';
import { useLanguage } from '../context/LanguageContext';
import { useToast } from '../context/ToastContext';
import {
  approveProductSubmission,
  fetchProductSubmissions,
  formatRelativeTime,
  rejectProductSubmission,
  type LiveSubmissionRow,
} from '../services/adminApi';

interface EditableFields {
  productName: string;
  brand: string;
  barcode: string;
  servingDescription: string;
  servingGrams: string;
  calories: string;
  proteinG: string;
  carbsG: string;
  fatG: string;
}

type StatusFilter = 'all' | 'pending' | 'approved' | 'rejected';

export function ProductSubmissionsPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const { t } = useLanguage();
  const [rows, setRows] = useState<LiveSubmissionRow[]>([]);
  const [statusFilter, setStatusFilter] = useState<StatusFilter>('all');
  const [search, setSearch] = useState('');
  const [selectedId, setSelectedId] = useState('');
  const [notes, setNotes] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [draft, setDraft] = useState<EditableFields | null>(null);

  const loadSubmissions = useCallback(async () => {
    try {
      const fetched = await fetchProductSubmissions();
      setRows(fetched);
      if (fetched.length > 0) {
        setSelectedId((prev) =>
          prev && fetched.some((r) => r.id === prev) ? prev : fetched[0].id
        );
      } else {
        setSelectedId('');
      }
    } catch (err) {
      showToast(
        t(
          `Failed to load submissions: ${String(err)}`,
          `فشل تحميل طلبات المنتجات: ${String(err)}`
        ),
        'error'
      );
    }
  }, [showToast, t]);

  useEffect(() => {
    void loadSubmissions();
  }, [loadSubmissions]);

  const counts = useMemo(() => {
    let pending = 0;
    let approved = 0;
    let rejected = 0;
    for (const r of rows) {
      if (r.status === 'approved') approved++;
      else if (r.status === 'rejected') rejected++;
      else pending++;
    }
    return { pending, approved, rejected, total: rows.length };
  }, [rows]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return rows.filter((row) => {
      if (statusFilter !== 'all' && row.status !== statusFilter) return false;
      if (
        q &&
        !row.productName.toLowerCase().includes(q) &&
        !(row.brand || '').toLowerCase().includes(q) &&
        !(row.barcode || '').toLowerCase().includes(q)
      ) {
        return false;
      }
      return true;
    });
  }, [rows, statusFilter, search]);

  const active = useMemo(
    () =>
      filtered.find((r) => r.id === selectedId) ??
      rows.find((r) => r.id === selectedId) ??
      filtered[0] ??
      null,
    [filtered, rows, selectedId]
  );

  useEffect(() => {
    if (!active) {
      setDraft(null);
      return;
    }
    setDraft({
      productName: active.productName,
      brand: active.brand || '',
      barcode: active.barcode || '',
      servingDescription: active.servingDescription || '1 serving',
      servingGrams: String(active.servingGrams || 100),
      calories: String(active.calories ?? 0),
      proteinG: String(active.proteinG ?? 0),
      carbsG: String(active.carbsG ?? 0),
      fatG: String(active.fatG ?? 0),
    });
    setNotes(active.reviewNotes || '');
  }, [active]);

  const updateDraftField = (key: keyof EditableFields, value: string) => {
    setDraft((prev) => (prev ? { ...prev, [key]: value } : prev));
  };

  const handleApprove = async () => {
    if (!active || !draft || submitting) return;
    if (draft.productName.trim().length < 2) {
      showToast(
        t('Product name must be at least 2 characters.', 'يجب أن يكون اسم المنتج حرفين على الأقل.'),
        'warning'
      );
      return;
    }

    const calories = Number(draft.calories);
    if (!Number.isFinite(calories) || calories < 0) {
      showToast(t('Enter valid calories.', 'أدخل سعرات صحيحة.'), 'warning');
      return;
    }

    const editedSubmission: LiveSubmissionRow = {
      ...active,
      productName: draft.productName.trim(),
      brand: draft.brand.trim(),
      barcode: draft.barcode.trim(),
      servingDescription: draft.servingDescription.trim() || '1 serving',
      servingGrams: Number(draft.servingGrams) || 100,
      calories: Math.round(calories),
      proteinG: Number(draft.proteinG) || 0,
      carbsG: Number(draft.carbsG) || 0,
      fatG: Number(draft.fatG) || 0,
    };

    const wasApproved = active.status === 'approved';
    setSubmitting(true);
    try {
      await approveProductSubmission(editedSubmission, notes);
      showToast(
        wasApproved
          ? t(
              `Saved updates for "${editedSubmission.productName}" in catalog.`,
              `تم حفظ تعديلات "${editedSubmission.productName}" في القاعدة.`
            )
          : t(
              `"${editedSubmission.productName}" approved and published to catalog.`,
              `تم قبول "${editedSubmission.productName}" ونشره في قاعدة المنتجات.`
            ),
        'success'
      );
      await loadSubmissions();
    } catch (err) {
      showToast(t(`Approval failed: ${String(err)}`, `فشل القبول: ${String(err)}`), 'error');
    } finally {
      setSubmitting(false);
    }
  };

  const handleReject = async () => {
    if (!active || submitting) return;
    setSubmitting(true);
    try {
      await rejectProductSubmission(
        active.id,
        notes.trim() || 'Rejected after nutrition review.'
      );
      showToast(
        t(
          `"${active.productName}" rejected.`,
          `تم رفض "${active.productName}".`
        ),
        'warning'
      );
      await loadSubmissions();
    } catch (err) {
      showToast(t(`Rejection failed: ${String(err)}`, `فشل الرفض: ${String(err)}`), 'error');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="px-4 lg:px-space-lg py-space-lg flex flex-col w-full gap-space-lg max-w-[1600px] mx-auto">
      {/* Header */}
      <div className="flex flex-col xl:flex-row xl:items-end justify-between gap-space-md pb-space-xs">
        <div className="flex flex-col gap-space-xs">
          <div className="flex items-center gap-space-xs flex-wrap">
            <span className="px-space-xs py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-label-sm">
              {counts.pending} {t('Awaiting Review', 'بانتظار المراجعة')}
            </span>
            <span className="px-space-xs py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm">
              {t('Live Moderation Queue', 'مراجعة حية من Supabase')}
            </span>
          </div>
          <h1 className="font-headline-md text-headline-md text-on-surface tracking-tight">
            {t('Product Submissions Moderation', 'مراجعة طلبات المنتجات والباركود')}
          </h1>
          <p className="font-body-md text-body-md text-on-surface-variant max-w-2xl">
            {t(
              'Review missing barcode products submitted by mobile users, edit any nutrition values if needed, and approve or reject adding them to the verified catalog.',
              'راجع المنتجات المفقودة المرسلة من مستخدمي التطبيق عبر الباركود، عدّل البيانات الغذائية إذا لزم الأمر، واقبل نشرها في القاعدة الرسمية أو ارفضها.'
            )}
          </p>
        </div>

        <button
          type="button"
          onClick={() =>
            void loadSubmissions().then(() =>
              showToast(t('Refreshed product submission queue.', 'تم تحديث قائمة الطلبات.'), 'info')
            )
          }
          className="h-10 px-space-md rounded-xl bg-surface-container text-on-surface hover:bg-surface-container-high font-label-md flex items-center gap-2 cursor-pointer self-start xl:self-auto"
        >
          <span className="material-symbols-outlined text-[18px]">sync</span>
          <span>{t('Refresh Queue', 'تحديث القائمة')}</span>
        </button>
      </div>

      {/* Live Queue KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-space-md">
        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              {t('Pending Review', 'قيد المراجعة')}
            </span>
            <span className="material-symbols-outlined text-primary-container text-[24px]">
              pending_actions
            </span>
          </div>
          <div className="mt-space-md flex items-baseline gap-space-xs">
            <span className="font-metric-display text-metric-display text-on-surface">
              {counts.pending}
            </span>
            <span className="font-label-sm text-primary font-semibold">
              {t('Requests', 'طلب')}
            </span>
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              {t('Approved & Published', 'مقبول ومنشور')}
            </span>
            <span className="material-symbols-outlined text-primary text-[24px]">verified</span>
          </div>
          <div className="mt-space-md flex items-baseline gap-space-xs">
            <span className="font-metric-display text-metric-display text-on-surface">
              {counts.approved}
            </span>
            <span className="font-label-sm text-primary font-semibold">
              {t('In Catalog', 'في القاعدة')}
            </span>
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              {t('Rejected', 'مرفوض')}
            </span>
            <span className="material-symbols-outlined text-error text-[24px]">
              cancel
            </span>
          </div>
          <div className="mt-space-md flex items-baseline gap-space-xs">
            <span className="font-metric-display text-metric-display text-on-surface">
              {counts.rejected}
            </span>
            <span className="font-label-sm text-error font-semibold">
              {t('Declined', 'مرفوضة')}
            </span>
          </div>
        </div>

        <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div className="flex items-center justify-between">
            <span className="font-label-sm uppercase tracking-wider text-outline">
              {t('Total Submissions', 'إجمالي الطلبات')}
            </span>
            <span className="material-symbols-outlined text-tertiary text-[24px]">
              inventory_2
            </span>
          </div>
          <div className="mt-space-md flex items-baseline gap-space-xs">
            <span className="font-metric-display text-metric-display text-on-surface">
              {counts.total}
            </span>
            <span className="font-label-sm text-tertiary font-semibold">
              {t('Records', 'سجل')}
            </span>
          </div>
        </div>
      </div>

      {/* Filter Bar */}
      <div className="p-space-md rounded-xl bg-surface-container-lowest shadow-sm border border-[#E2E8F0]/80 flex flex-col md:flex-row items-stretch md:items-center justify-between gap-space-md">
        <div className="flex items-center gap-space-xs overflow-x-auto">
          {(
            [
              { id: 'all', label: `${t('All', 'الكل')} (${counts.total})` },
              { id: 'pending', label: `${t('Pending', 'قيد المراجعة')} (${counts.pending})` },
              { id: 'approved', label: `${t('Approved', 'مقبول')} (${counts.approved})` },
              { id: 'rejected', label: `${t('Rejected', 'مرفوض')} (${counts.rejected})` },
            ] as const
          ).map((tab) => (
            <button
              key={tab.id}
              type="button"
              onClick={() => setStatusFilter(tab.id)}
              className={`px-space-md py-2 rounded-full font-label-sm whitespace-nowrap cursor-pointer transition-colors ${
                statusFilter === tab.id
                  ? 'bg-primary-container text-on-primary-container shadow-sm'
                  : 'bg-surface-container text-on-surface-variant hover:text-on-surface'
              }`}
            >
              {tab.label}
            </button>
          ))}
        </div>
        <div className="relative flex items-center w-full md:w-72">
          <span className="material-symbols-outlined absolute left-3 text-outline text-[18px]">
            search
          </span>
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full h-10 pl-9 pr-3 bg-surface-container rounded-xl font-body-sm text-on-surface placeholder:text-outline focus:outline-none"
            placeholder={t('Search product, brand, barcode...', 'ابحث بالاسم أو البراند أو الباركود...')}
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
              {t('No product submissions match this filter.', 'لا توجد طلبات منتجات مطابقة للبحث.')}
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
                    {item.imageUrl ? (
                      <SmartImage
                        src={item.imageUrl}
                        alt={item.productName}
                        className="w-12 h-12 rounded-xl object-cover shrink-0"
                      />
                    ) : (
                      <div className="w-12 h-12 rounded-xl bg-surface-container flex items-center justify-center shrink-0 text-outline">
                        <span className="material-symbols-outlined text-[22px]">
                          qr_code_2
                        </span>
                      </div>
                    )}
                    <div className="flex flex-col min-w-0">
                      <span className="font-title-sm text-on-surface truncate">
                        {item.productName}
                      </span>
                      <span className="font-body-sm text-on-surface-variant truncate">
                        {item.brand || t('No brand', 'بدون علامة تجارية')} •{' '}
                        {formatRelativeTime(item.createdAt)}
                      </span>
                      <div className="flex items-center gap-space-xs mt-1.5 flex-wrap">
                        <span className="px-2 py-0.5 rounded-md bg-surface-container font-label-sm text-outline">
                          {item.barcode ? `UPC: ${item.barcode}` : t('No Barcode', 'بدون باركود')}
                        </span>
                        <span
                          className={`px-2 py-0.5 rounded-md font-label-sm ${
                            item.status === 'approved'
                              ? 'bg-primary-fixed text-on-primary-fixed'
                              : item.status === 'rejected'
                              ? 'bg-error-container text-on-error-container'
                              : 'bg-secondary-container text-on-secondary-container'
                          }`}
                        >
                          {item.status === 'approved'
                            ? t('Approved', 'مقبول')
                            : item.status === 'rejected'
                            ? t('Rejected', 'مرفوض')
                            : t('Pending', 'قيد المراجعة')}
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
        {active && draft && (
          <div className="lg:col-span-7 flex flex-col gap-space-md">
            <div className="p-space-lg rounded-xl bg-surface-container-lowest shadow-md border border-[#E2E8F0] flex flex-col gap-space-lg">
              <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
                <div>
                  <div className="flex items-center gap-2 flex-wrap">
                    <span className="font-headline-sm text-on-surface">{active.productName}</span>
                    <span
                      className={`px-2 py-0.5 rounded-full font-label-sm ${
                        active.status === 'approved'
                          ? 'bg-primary-fixed text-on-primary-fixed'
                          : active.status === 'rejected'
                          ? 'bg-error-container text-on-error-container'
                          : 'bg-secondary-container text-on-secondary-container'
                      }`}
                    >
                      {active.status}
                    </span>
                  </div>
                  <p className="font-body-sm text-on-surface-variant mt-0.5">
                    #{active.id} • {t('Submitted by', 'مُرسل من')} {active.submittedBy.slice(0, 8)} •{' '}
                    {formatRelativeTime(active.createdAt)}
                  </p>
                </div>
              </div>

              {/* Packaging Photo */}
              <div className="rounded-xl bg-surface-container-low p-space-md flex flex-col gap-space-sm">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <span className="material-symbols-outlined text-tertiary text-[20px]">
                      photo_camera
                    </span>
                    <span className="font-title-sm text-on-surface">
                      {t('Submitted Packaging / Nutrition Label Photo', 'صورة العبوة / جدول القيم الغذائية')}
                    </span>
                  </div>
                </div>
                {active.imageUrl ? (
                  <div className="relative w-full h-60 rounded-xl overflow-hidden bg-inverse-surface flex items-center justify-center">
                    <SmartImage
                      src={active.imageUrl}
                      alt={active.productName}
                      className="w-full h-full object-contain"
                    />
                  </div>
                ) : (
                  <div className="w-full h-36 rounded-xl border border-dashed border-outline/40 flex flex-col items-center justify-center gap-1 text-outline">
                    <span className="material-symbols-outlined text-[28px]">image_not_supported</span>
                    <span className="font-body-sm">
                      {t('No packaging photo attached by user.', 'لم يقم المستخدم بإرفاق صورة للعبوة.')}
                    </span>
                  </div>
                )}
              </div>

              {/* Editable Review Form */}
              <div className="rounded-xl bg-surface-container-low p-space-md flex flex-col gap-space-md">
                <div className="flex items-center justify-between">
                  <span className="font-title-sm text-on-surface">
                    {t('Review & Edit Product Data Before Publishing', 'مراجعة وتعديل بيانات المنتج قبل النشر')}
                  </span>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-space-sm">
                  <label className="flex flex-col gap-1">
                    <span className="font-label-sm text-on-surface-variant">
                      {t('Product Name', 'اسم المنتج')}
                    </span>
                    <input
                      value={draft.productName}
                      onChange={(e) => updateDraftField('productName', e.target.value)}
                      className="h-10 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm text-on-surface"
                    />
                  </label>
                  <label className="flex flex-col gap-1">
                    <span className="font-label-sm text-on-surface-variant">
                      {t('Brand', 'العلامة التجارية')}
                    </span>
                    <input
                      value={draft.brand}
                      onChange={(e) => updateDraftField('brand', e.target.value)}
                      className="h-10 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm text-on-surface"
                    />
                  </label>
                  <label className="flex flex-col gap-1">
                    <span className="font-label-sm text-on-surface-variant">
                      {t('Barcode (EAN / UPC)', 'الباركود')}
                    </span>
                    <input
                      value={draft.barcode}
                      onChange={(e) => updateDraftField('barcode', e.target.value)}
                      className="h-10 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm text-on-surface"
                    />
                  </label>
                  <label className="flex flex-col gap-1">
                    <span className="font-label-sm text-on-surface-variant">
                      {t('Serving Label', 'وصف الحصة')}
                    </span>
                    <input
                      value={draft.servingDescription}
                      onChange={(e) => updateDraftField('servingDescription', e.target.value)}
                      className="h-10 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm text-on-surface"
                    />
                  </label>
                </div>

                <div className="grid grid-cols-2 sm:grid-cols-5 gap-space-sm">
                  <label className="flex flex-col gap-1">
                    <span className="font-label-sm text-on-surface-variant">
                      {t('Grams (g)', 'الوزن (جم)')}
                    </span>
                    <input
                      type="number"
                      value={draft.servingGrams}
                      onChange={(e) => updateDraftField('servingGrams', e.target.value)}
                      className="h-10 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm text-on-surface"
                    />
                  </label>
                  <label className="flex flex-col gap-1">
                    <span className="font-label-sm text-on-surface-variant">
                      {t('Calories', 'السعرات')}
                    </span>
                    <input
                      type="number"
                      value={draft.calories}
                      onChange={(e) => updateDraftField('calories', e.target.value)}
                      className="h-10 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm text-on-surface"
                    />
                  </label>
                  <label className="flex flex-col gap-1">
                    <span className="font-label-sm text-on-surface-variant">
                      {t('Protein (g)', 'بروتين')}
                    </span>
                    <input
                      type="number"
                      step="0.1"
                      value={draft.proteinG}
                      onChange={(e) => updateDraftField('proteinG', e.target.value)}
                      className="h-10 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm text-on-surface"
                    />
                  </label>
                  <label className="flex flex-col gap-1">
                    <span className="font-label-sm text-on-surface-variant">
                      {t('Carbs (g)', 'كارب')}
                    </span>
                    <input
                      type="number"
                      step="0.1"
                      value={draft.carbsG}
                      onChange={(e) => updateDraftField('carbsG', e.target.value)}
                      className="h-10 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm text-on-surface"
                    />
                  </label>
                  <label className="flex flex-col gap-1">
                    <span className="font-label-sm text-on-surface-variant">
                      {t('Fat (g)', 'دهون')}
                    </span>
                    <input
                      type="number"
                      step="0.1"
                      value={draft.fatG}
                      onChange={(e) => updateDraftField('fatG', e.target.value)}
                      className="h-10 px-3 rounded-lg bg-surface-container-lowest border border-[#E2E8F0] font-body-sm text-on-surface"
                    />
                  </label>
                </div>
              </div>

              {/* Moderator Notes */}
              <div className="flex flex-col gap-space-xs">
                <label className="font-label-sm text-on-surface font-semibold">
                  {t('Moderator Review Notes (visible to user)', 'ملاحظات المراجع (تظهر للمستخدم)')}
                </label>
                <textarea
                  value={notes}
                  onChange={(e) => setNotes(e.target.value)}
                  className="w-full p-space-md bg-surface-container rounded-xl font-body-sm text-on-surface placeholder:text-outline focus:outline-none focus:ring-2 focus:ring-primary h-20 resize-none"
                  placeholder={t(
                    'Optional notes or rejection reason...',
                    'ملاحظات اختيارية أو سبب الرفض...'
                  )}
                />
              </div>

              {/* Action Bar */}
              {active.status === 'approved' ? (
                <div className="flex flex-col gap-space-sm p-space-md rounded-xl bg-primary-fixed/40 border border-primary/20">
                  <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
                    <div className="flex items-center gap-2.5 text-on-primary-fixed">
                      <span className="material-symbols-outlined text-primary text-[22px]">
                        verified
                      </span>
                      <div className="flex flex-col">
                        <span className="font-label-md font-semibold">
                          {t('Approved & Published in Catalog', 'تم القبول والنشر في قاعدة المنتجات')}
                        </span>
                        <span className="font-body-sm text-on-surface-variant">
                          {t(
                            'You can edit any fields above and save updates anytime.',
                            'يمكنك تعديل أي بيانات بالأعلى وحفظ التحديثات في أي وقت.'
                          )}
                        </span>
                      </div>
                    </div>
                  </div>
                  <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-end gap-space-sm pt-1">
                    <button
                      type="button"
                      onClick={() => navigate('/admin/food-products')}
                      className="h-10 px-space-md rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface hover:bg-surface-container font-label-sm flex items-center justify-center gap-1.5 cursor-pointer"
                    >
                      <span>{t('View in Food Catalog', 'عرض في قاعدة المنتجات')}</span>
                      <span className="material-symbols-outlined text-[18px]">arrow_forward</span>
                    </button>
                    <button
                      type="button"
                      disabled={submitting}
                      onClick={() => void handleApprove()}
                      className="h-10 px-space-lg rounded-xl bg-primary text-on-primary hover:bg-primary-container font-label-sm flex items-center justify-center gap-1.5 shadow-sm cursor-pointer disabled:opacity-50"
                    >
                      <span className="material-symbols-outlined text-[18px]">save</span>
                      <span>
                        {submitting
                          ? t('Saving...', 'جاري الحفظ...')
                          : t('Save Changes', 'حفظ التعديلات')}
                      </span>
                    </button>
                  </div>
                </div>
              ) : active.status === 'rejected' ? (
                <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-space-md p-space-md rounded-xl bg-error-container/50 border border-error/20">
                  <div className="flex items-center gap-2.5 text-on-error-container">
                    <span className="material-symbols-outlined text-error text-[22px]">
                      cancel
                    </span>
                    <div className="flex flex-col">
                      <span className="font-label-md font-semibold">
                        {t('Submission Rejected', 'تم رفض الطلب')}
                      </span>
                      <span className="font-body-sm opacity-80">
                        {t(
                          'This submission was rejected and excluded from the catalog.',
                          'تم رفض هذا الطلب ولم يُنشر في قاعدة المنتجات.'
                        )}
                      </span>
                    </div>
                  </div>
                  <button
                    type="button"
                    disabled={submitting}
                    onClick={() => void handleApprove()}
                    className="h-10 px-space-md rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface hover:bg-surface-container font-label-sm flex items-center justify-center gap-1.5 cursor-pointer shrink-0 disabled:opacity-50"
                  >
                    <span className="material-symbols-outlined text-[18px] text-primary">
                      verified
                    </span>
                    <span>{t('Re-approve & Publish', 'إعادة القبول والنشر')}</span>
                  </button>
                </div>
              ) : (
                <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-space-md">
                  <button
                    type="button"
                    disabled={submitting}
                    onClick={() => void handleReject()}
                    className="h-11 px-space-md rounded-xl bg-error-container text-on-error-container hover:opacity-90 font-label-md flex items-center justify-center gap-2 cursor-pointer disabled:opacity-50"
                  >
                    <span className="material-symbols-outlined text-[18px]">close</span>
                    <span>{t('Reject Submission', 'رفض الطلب')}</span>
                  </button>
                  <button
                    type="button"
                    disabled={submitting}
                    onClick={() => void handleApprove()}
                    className="h-11 px-space-lg rounded-xl bg-primary text-on-primary hover:bg-primary-container font-label-md flex items-center justify-center gap-2 shadow-md cursor-pointer disabled:opacity-50"
                  >
                    <span className="material-symbols-outlined text-[20px]">verified</span>
                    <span>
                      {submitting
                        ? t('Publishing...', 'جاري النشر...')
                        : t('Approve & Publish to Catalog', 'قبول ونشر في القاعدة')}
                    </span>
                  </button>
                </div>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
