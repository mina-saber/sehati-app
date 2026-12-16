import { supabase } from '../lib/supabase';

export interface OverviewMetrics {
  totalUsers: number;
  activeUsers: number;
  totalFoodLogs: number;
  totalScans: number;
  pendingSubmissions: number;
  pendingReports: number;
  verifiedProducts: number;
  avgConfidencePct: number;
}

export interface LiveSubmissionRow {
  id: string;
  submittedBy: string;
  barcode: string;
  productName: string;
  brand: string;
  servingDescription: string;
  servingGrams: number;
  calories: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  ocrConfidence: number;
  imageUrl: string | null;
  status: string;
  reviewNotes: string | null;
  approvedProductId?: number | null;
  createdAt: string;
}

export interface LiveReportRow {
  id: string;
  reporterUserId: string | null;
  reporterName: string;
  reportType: string;
  severity: string;
  targetEntity: string;
  targetId: string | null;
  description: string;
  status: string;
  resolutionNotes: string | null;
  createdAt: string;
  expectedValues: Record<string, unknown> | null;
}

export interface LiveAuditRow {
  id: string;
  actorUserId: string | null;
  actorRole: string | null;
  actionType: string;
  targetEntity: string;
  targetId: string | null;
  metadata: Record<string, unknown> | null;
  createdAt: string;
}

export interface LiveUserRow {
  id: string;
  fullName: string;
  email: string;
  avatarUrl: string | null;
  biologicalSex: string;
  age: number;
  heightCm: number;
  currentWeightKg: number;
  baselineWeightKg: number;
  activityLevel: string;
  status: string;
  streakDays: number;
  roleId: number;
  createdAt: string;
  goalFocus?: string;
  dailyCalorieTarget?: number;
  targetWeightKg?: number;
}

export interface LiveFoodProductRow {
  id: string;
  name: string;
  brand: string | null;
  barcode: string | null;
  servingDescription: string | null;
  servingGrams: number | null;
  calories: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  fiberG: number | null;
  sugarG: number | null;
  sodiumMg: number | null;
  imageUrl: string | null;
  isVerified: boolean;
  isActive: boolean;
  source: string | null;
  updatedAt: string;
}

export interface LiveAiScanRow {
  id: string;
  userId: string;
  imageUrl: string | null;
  modelVersion: string | null;
  detectedTitle: string | null;
  confidenceScore: number | null;
  estimatedGrams: number | null;
  calories: number | null;
  proteinG: number | null;
  carbsG: number | null;
  fatG: number | null;
  userCorrected: boolean;
  status: string;
  errorCode: string | null;
  createdAt: string;
}

export interface LiveWeightPredictionRow {
  id: string;
  userId: string;
  modelVersion: string | null;
  horizonDays: number;
  startWeightKg: number;
  predictedWeightKg: number;
  uncertaintyMarginKg: number | null;
  dailyDeficitKcal: number | null;
  targetDate: string;
  createdAt: string;
}

export interface LiveMealRow {
  id: string;
  title: string;
  description: string | null;
  slotType: string | null;
  prepTimeMinutes: number | null;
  calories: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  imageUrl: string | null;
  dietaryTags: string[];
  isPublic: boolean;
  createdAt: string;
  recipeInstructions?: string | null;
}

export interface LiveMealPlanRow {
  id: string;
  title: string;
  description: string | null;
  dietaryPreset: string | null;
  dailyCalorieTarget: number;
  isTemplate: boolean;
  createdAt: string;
}

export interface LiveRecommendationRow {
  id: string;
  category: string;
  title: string;
  description: string;
  reason: string | null;
  isGlobal: boolean;
  createdAt: string;
}

export interface LiveRoleRow {
  id: number;
  slug: string;
  name: string;
  description: string | null;
}

export interface LivePermissionRow {
  id: number;
  code: string;
  description: string | null;
}

export interface LiveAppSettingRow {
  key: string;
  value: Record<string, unknown>;
  description: string | null;
  updatedAt: string;
}

export function formatRelativeTime(iso: string): string {
  const diffMs = Date.now() - new Date(iso).getTime();
  if (!Number.isFinite(diffMs) || diffMs < 0) return 'Just now';
  const mins = Math.floor(diffMs / 60000);
  if (mins < 1) return 'Just now';
  if (mins < 60) return `${mins} min${mins === 1 ? '' : 's'} ago`;
  const hrs = Math.floor(mins / 60);
  if (hrs < 24) return `${hrs} hr${hrs === 1 ? '' : 's'} ago`;
  const days = Math.floor(hrs / 24);
  return `${days}d ago`;
}

export async function logAdminAction(params: {
  actionType: string;
  targetEntity: string;
  targetId?: string | null;
  metadata?: Record<string, unknown>;
}): Promise<void> {
  try {
    const {
      data: { user },
    } = await supabase.auth.getUser();
    if (!user) return;
    await supabase.from('activity_audit_logs').insert({
      actor_user_id: user.id,
      actor_role: 'super_admin',
      action_type: params.actionType,
      target_entity: params.targetEntity,
      target_id: params.targetId ?? null,
      metadata: params.metadata ?? {},
    });
  } catch {
    // Non-blocking audit log
  }
}

export async function fetchSidebarBadgeCounts(): Promise<{
  pendingSubmissions: number;
  pendingReports: number;
}> {
  const [subRes, repRes] = await Promise.all([
    supabase
      .from('product_submissions')
      .select('id', { count: 'exact', head: true })
      .eq('status', 'pending'),
    supabase
      .from('user_reports')
      .select('id', { count: 'exact', head: true })
      .in('status', ['pending', 'open', 'in_progress']),
  ]);
  return {
    pendingSubmissions: subRes.count ?? 0,
    pendingReports: repRes.count ?? 0,
  };
}

export async function fetchOverviewDashboardData(): Promise<{
  metrics: OverviewMetrics;
  recentSubmissions: LiveSubmissionRow[];
  recentReports: LiveReportRow[];
  recentLogs: LiveAuditRow[];
}> {
  const [
    usersTotal,
    usersActive,
    logsTotal,
    scansRes,
    pendingSubsCount,
    pendingRepsCount,
    verifiedFoodsCount,
    subsRows,
    repsRows,
    auditRows,
  ] = await Promise.all([
    supabase.from('user_profiles').select('id', { count: 'exact', head: true }),
    supabase
      .from('user_profiles')
      .select('id', { count: 'exact', head: true })
      .eq('status', 'active'),
    supabase.from('food_logs').select('id', { count: 'exact', head: true }),
    supabase
      .from('ai_scan_sessions')
      .select('confidence_score', { count: 'exact' })
      .limit(100),
    supabase
      .from('product_submissions')
      .select('id', { count: 'exact', head: true })
      .eq('status', 'pending'),
    supabase
      .from('user_reports')
      .select('id', { count: 'exact', head: true })
      .in('status', ['pending', 'open', 'in_progress']),
    supabase
      .from('food_products')
      .select('id', { count: 'exact', head: true })
      .eq('is_verified', true),
    supabase
      .from('product_submissions')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(5),
    supabase
      .from('user_reports')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(5),
    supabase
      .from('activity_audit_logs')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(5),
  ]);

  const scores = (scansRes.data ?? [])
    .map((r) => Number(r.confidence_score))
    .filter((v) => Number.isFinite(v) && v > 0)
    .map((v) => (v <= 1 ? v * 100 : v));
  const avgConfidencePct =
    scores.length > 0
      ? Math.round((scores.reduce((a, b) => a + b, 0) / scores.length) * 10) / 10
      : 0;

  return {
    metrics: {
      totalUsers: usersTotal.count ?? 0,
      activeUsers: usersActive.count ?? 0,
      totalFoodLogs: logsTotal.count ?? 0,
      totalScans: scansRes.count ?? 0,
      pendingSubmissions: pendingSubsCount.count ?? 0,
      pendingReports: pendingRepsCount.count ?? 0,
      verifiedProducts: verifiedFoodsCount.count ?? 0,
      avgConfidencePct,
    },
    recentSubmissions: (subsRows.data ?? []).map(mapSubmissionRow),
    recentReports: (repsRows.data ?? []).map(mapReportRow),
    recentLogs: (auditRows.data ?? []).map(mapAuditRow),
  };
}

export async function fetchUsers(): Promise<LiveUserRow[]> {
  const [{ data: profiles, error }, { data: goals }] = await Promise.all([
    supabase
      .from('user_profiles')
      .select('*')
      .order('created_at', { ascending: false }),
    supabase
      .from('user_goals')
      .select('user_id, goal_focus, daily_calorie_target, target_weight_kg, is_active')
      .eq('is_active', true),
  ]);
  if (error) throw new Error(error.message);

  const goalByUser = new Map<
    string,
    { goal_focus?: string; daily_calorie_target?: number; target_weight_kg?: number }
  >();
  for (const g of goals ?? []) {
    goalByUser.set(String(g.user_id), g);
  }

  return (profiles ?? []).map((row) => {
    const g = goalByUser.get(String(row.id));
    return {
      id: String(row.id),
      fullName: String(row.full_name || 'SEHATI Member'),
      email: String(row.email || ''),
      avatarUrl: (row.avatar_url as string | null) ?? null,
      biologicalSex: String(row.biological_sex || 'female'),
      age: Number(row.age ?? 28),
      heightCm: Number(row.height_cm ?? 168),
      currentWeightKg: Number(row.current_weight_kg ?? 65),
      baselineWeightKg: Number(row.baseline_weight_kg ?? row.current_weight_kg ?? 65),
      activityLevel: String(row.activity_level || 'light'),
      status: String(row.status || 'active'),
      streakDays: Number(row.streak_days ?? 0),
      roleId: Number(row.role_id ?? 1),
      createdAt: String(row.created_at),
      goalFocus: g?.goal_focus ? String(g.goal_focus) : undefined,
      dailyCalorieTarget: g?.daily_calorie_target
        ? Number(g.daily_calorie_target)
        : undefined,
      targetWeightKg: g?.target_weight_kg ? Number(g.target_weight_kg) : undefined,
    };
  });
}

export async function updateUserStatus(
  userId: string,
  nextStatus: 'active' | 'suspended'
): Promise<void> {
  const { error } = await supabase
    .from('user_profiles')
    .update({ status: nextStatus })
    .eq('id', userId);
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: nextStatus === 'suspended' ? 'user_suspended' : 'user_reactivated',
    targetEntity: 'user_profiles',
    targetId: userId,
    metadata: { status: nextStatus },
  });
}

export async function updateUserRole(userId: string, roleId: number): Promise<void> {
  const { error } = await supabase
    .from('user_profiles')
    .update({ role_id: roleId })
    .eq('id', userId);
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: 'user_role_updated',
    targetEntity: 'user_profiles',
    targetId: userId,
    metadata: { role_id: roleId },
  });
}

export async function fetchFoodProducts(): Promise<LiveFoodProductRow[]> {
  const { data, error } = await supabase
    .from('food_products')
    .select('*')
    .order('updated_at', { ascending: false });
  if (error) throw new Error(error.message);
  return (data ?? []).map((row) => ({
    id: String(row.id),
    name: String(row.name),
    brand: (row.brand as string | null) ?? null,
    barcode: (row.barcode as string | null) ?? null,
    servingDescription: (row.serving_description as string | null) ?? null,
    servingGrams: row.serving_grams != null ? Number(row.serving_grams) : null,
    calories: Number(row.calories ?? 0),
    proteinG: Number(row.protein_g ?? 0),
    carbsG: Number(row.carbs_g ?? 0),
    fatG: Number(row.fat_g ?? 0),
    fiberG: row.fiber_g != null ? Number(row.fiber_g) : null,
    sugarG: row.sugar_g != null ? Number(row.sugar_g) : null,
    sodiumMg: row.sodium_mg != null ? Number(row.sodium_mg) : null,
    imageUrl: (row.image_url as string | null) ?? null,
    isVerified: Boolean(row.is_verified),
    isActive: row.is_active !== false,
    source: (row.source as string | null) ?? null,
    updatedAt: String(row.updated_at ?? row.created_at),
  }));
}

export async function uploadProductImage(file: File): Promise<string> {
  const ext = file.name.split('.').pop()?.toLowerCase() || 'jpg';
  const safeExt = ['png', 'jpg', 'jpeg', 'webp'].includes(ext) ? ext : 'jpg';
  const path = `catalog/${Date.now()}_${Math.random().toString(36).slice(2, 8)}.${safeExt}`;
  const { error } = await supabase.storage.from('product-images').upload(path, file, {
    contentType: file.type || 'image/jpeg',
    upsert: false,
  });
  if (error) throw new Error(error.message);
  const { data } = supabase.storage.from('product-images').getPublicUrl(path);
  return data.publicUrl;
}

export async function createFoodProduct(input: {
  name: string;
  brand?: string;
  barcode?: string;
  servingDescription?: string;
  servingGrams?: number;
  calories: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  fiberG?: number | null;
  sugarG?: number | null;
  sodiumMg?: number | null;
  imageUrl?: string | null;
  isVerified?: boolean;
}): Promise<LiveFoodProductRow> {
  const {
    data: { user },
  } = await supabase.auth.getUser();
  const { data, error } = await supabase
    .from('food_products')
    .insert({
      name: input.name.trim(),
      brand: input.brand?.trim() || null,
      barcode: input.barcode?.trim() || null,
      serving_description: input.servingDescription?.trim() || '100g',
      serving_grams: input.servingGrams ?? 100,
      calories: input.calories,
      protein_g: input.proteinG,
      carbs_g: input.carbsG,
      fat_g: input.fatG,
      fiber_g: input.fiberG ?? null,
      sugar_g: input.sugarG ?? null,
      sodium_mg: input.sodiumMg ?? null,
      image_url: input.imageUrl?.trim() || null,
      is_verified: input.isVerified ?? true,
      is_active: true,
      source: 'official',
      created_by: user?.id ?? null,
    })
    .select()
    .single();
  if (error) throw new Error(error.message);

  await logAdminAction({
    actionType: 'food_product_created',
    targetEntity: 'food_products',
    targetId: String(data.id),
    metadata: { name: input.name, calories: input.calories },
  });

  return {
    id: String(data.id),
    name: String(data.name),
    brand: (data.brand as string | null) ?? null,
    barcode: (data.barcode as string | null) ?? null,
    servingDescription: (data.serving_description as string | null) ?? null,
    servingGrams: data.serving_grams != null ? Number(data.serving_grams) : null,
    calories: Number(data.calories ?? 0),
    proteinG: Number(data.protein_g ?? 0),
    carbsG: Number(data.carbs_g ?? 0),
    fatG: Number(data.fat_g ?? 0),
    fiberG: data.fiber_g != null ? Number(data.fiber_g) : null,
    sugarG: data.sugar_g != null ? Number(data.sugar_g) : null,
    sodiumMg: data.sodium_mg != null ? Number(data.sodium_mg) : null,
    imageUrl: (data.image_url as string | null) ?? null,
    isVerified: Boolean(data.is_verified),
    isActive: true,
    source: 'official',
    updatedAt: String(data.updated_at ?? data.created_at),
  };
}

export async function updateFoodProduct(
  productId: string,
  input: {
    name: string;
    brand?: string;
    barcode?: string;
    servingDescription?: string;
    servingGrams?: number;
    calories: number;
    proteinG: number;
    carbsG: number;
    fatG: number;
    fiberG?: number | null;
    sugarG?: number | null;
    sodiumMg?: number | null;
    imageUrl?: string | null;
    isVerified?: boolean;
  }
): Promise<LiveFoodProductRow> {
  const { data, error } = await supabase
    .from('food_products')
    .update({
      name: input.name.trim(),
      brand: input.brand?.trim() || null,
      barcode: input.barcode?.trim() || null,
      serving_description: input.servingDescription?.trim() || '100g',
      serving_grams: input.servingGrams ?? 100,
      calories: input.calories,
      protein_g: input.proteinG,
      carbs_g: input.carbsG,
      fat_g: input.fatG,
      fiber_g: input.fiberG ?? null,
      sugar_g: input.sugarG ?? null,
      sodium_mg: input.sodiumMg ?? null,
      image_url: input.imageUrl?.trim() || null,
      is_verified: input.isVerified ?? true,
      updated_at: new Date().toISOString(),
    })
    .eq('id', productId)
    .select()
    .single();
  if (error) throw new Error(error.message);

  await logAdminAction({
    actionType: 'food_product_updated',
    targetEntity: 'food_products',
    targetId: String(data.id),
    metadata: { name: input.name, calories: input.calories },
  });

  return {
    id: String(data.id),
    name: String(data.name),
    brand: (data.brand as string | null) ?? null,
    barcode: (data.barcode as string | null) ?? null,
    servingDescription: (data.serving_description as string | null) ?? null,
    servingGrams: data.serving_grams != null ? Number(data.serving_grams) : null,
    calories: Number(data.calories ?? 0),
    proteinG: Number(data.protein_g ?? 0),
    carbsG: Number(data.carbs_g ?? 0),
    fatG: Number(data.fat_g ?? 0),
    fiberG: data.fiber_g != null ? Number(data.fiber_g) : null,
    sugarG: data.sugar_g != null ? Number(data.sugar_g) : null,
    sodiumMg: data.sodium_mg != null ? Number(data.sodium_mg) : null,
    imageUrl: (data.image_url as string | null) ?? null,
    isVerified: Boolean(data.is_verified),
    isActive: data.is_active !== false,
    source: (data.source as string | null) ?? 'official',
    updatedAt: String(data.updated_at ?? data.created_at),
  };
}

export async function toggleFoodProductActive(
  productId: string,
  isActive: boolean
): Promise<void> {
  const { error } = await supabase
    .from('food_products')
    .update({ is_active: isActive })
    .eq('id', productId);
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: isActive ? 'food_product_enabled' : 'food_product_disabled',
    targetEntity: 'food_products',
    targetId: productId,
    metadata: { is_active: isActive },
  });
}

export async function fetchProductSubmissions(): Promise<LiveSubmissionRow[]> {
  const { data, error } = await supabase
    .from('product_submissions')
    .select('*')
    .order('created_at', { ascending: false });
  if (error) throw new Error(error.message);
  return (data ?? []).map(mapSubmissionRow);
}

export async function approveProductSubmission(
  sub: LiveSubmissionRow,
  notes?: string
): Promise<void> {
  const {
    data: { user },
  } = await supabase.auth.getUser();

  const cleanBarcode = sub.barcode?.trim() || null;
  const productPayload = {
    name: sub.productName.trim(),
    brand: sub.brand?.trim() || null,
    barcode: cleanBarcode,
    serving_description: sub.servingDescription?.trim() || '1 serving',
    serving_grams: Number.isFinite(sub.servingGrams) && sub.servingGrams > 0 ? sub.servingGrams : 100,
    calories: Math.max(0, Math.round(sub.calories)),
    protein_g: Math.max(0, Number(sub.proteinG) || 0),
    carbs_g: Math.max(0, Number(sub.carbsG) || 0),
    fat_g: Math.max(0, Number(sub.fatG) || 0),
    image_url: sub.imageUrl,
    is_verified: true,
    is_active: true,
    source: 'official',
  };

  let targetProductId: number;
  let existingProduct: { id: number } | null =
    sub.approvedProductId != null ? { id: sub.approvedProductId } : null;
  if (!existingProduct && cleanBarcode) {
    const { data: found } = await supabase
      .from('food_products')
      .select('id')
      .eq('barcode', cleanBarcode)
      .limit(1)
      .maybeSingle();
    if (found && typeof found.id === 'number') {
      existingProduct = found;
    }
  }

  if (existingProduct) {
    const { data: updatedProduct, error: updErr } = await supabase
      .from('food_products')
      .update(productPayload)
      .eq('id', existingProduct.id)
      .select('id')
      .single();
    if (updErr) throw new Error(updErr.message);
    targetProductId = updatedProduct.id;
  } else {
    const { data: createdProduct, error: prodErr } = await supabase
      .from('food_products')
      .insert({
        ...productPayload,
        created_by: user?.id ?? null,
      })
      .select('id')
      .single();
    if (prodErr) throw new Error(prodErr.message);
    targetProductId = createdProduct.id;
  }

  const { error: subErr } = await supabase
    .from('product_submissions')
    .update({
      product_name: productPayload.name,
      brand: productPayload.brand,
      barcode: productPayload.barcode,
      serving_description: productPayload.serving_description,
      serving_grams: productPayload.serving_grams,
      calories: productPayload.calories,
      protein_g: productPayload.protein_g,
      carbs_g: productPayload.carbs_g,
      fat_g: productPayload.fat_g,
      status: 'approved',
      reviewed_by: user?.id ?? null,
      review_notes: notes?.trim() || 'Approved and published to verified catalog.',
      reviewed_at: new Date().toISOString(),
      approved_product_id: targetProductId,
    })
    .eq('id', sub.id);

  if (subErr) throw new Error(subErr.message);

  await logAdminAction({
    actionType: 'product_submission_approved',
    targetEntity: 'product_submissions',
    targetId: sub.id,
    metadata: {
      product_name: productPayload.name,
      barcode: productPayload.barcode,
      approved_product_id: targetProductId,
    },
  });
}

export async function rejectProductSubmission(
  submissionId: string,
  reason: string
): Promise<void> {
  const {
    data: { user },
  } = await supabase.auth.getUser();
  const { error } = await supabase
    .from('product_submissions')
    .update({
      status: 'rejected',
      reviewed_by: user?.id ?? null,
      review_notes: reason || 'Rejected by moderator.',
      reviewed_at: new Date().toISOString(),
    })
    .eq('id', submissionId);
  if (error) throw new Error(error.message);

  await logAdminAction({
    actionType: 'product_submission_rejected',
    targetEntity: 'product_submissions',
    targetId: submissionId,
    metadata: { reason },
  });
}

export async function fetchUserReports(): Promise<LiveReportRow[]> {
  const { data, error } = await supabase
    .from('user_reports')
    .select('*')
    .order('created_at', { ascending: false });
  if (error) throw new Error(error.message);
  return (data ?? []).map(mapReportRow);
}

export async function updateReportStatus(
  reportId: string,
  status: 'pending' | 'in_progress' | 'resolved' | 'dismissed',
  resolutionNotes?: string
): Promise<void> {
  const {
    data: { user },
  } = await supabase.auth.getUser();
  const payload: Record<string, unknown> = {
    status,
    resolution_notes: resolutionNotes ?? null,
  };
  if (status === 'resolved' || status === 'dismissed') {
    payload.resolved_by = user?.id ?? null;
    payload.resolved_at = new Date().toISOString();
  }
  const { error } = await supabase
    .from('user_reports')
    .update(payload)
    .eq('id', reportId);
  if (error) throw new Error(error.message);

  await logAdminAction({
    actionType: `report_${status}`,
    targetEntity: 'user_reports',
    targetId: reportId,
    metadata: { status, resolution_notes: resolutionNotes },
  });
}

export async function fetchAiMonitoringData(): Promise<{
  scans: LiveAiScanRow[];
  predictions: LiveWeightPredictionRow[];
}> {
  const [scansRes, predRes] = await Promise.all([
    supabase
      .from('ai_scan_sessions')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(50),
    supabase
      .from('weight_predictions')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(50),
  ]);
  if (scansRes.error) throw new Error(scansRes.error.message);
  if (predRes.error) throw new Error(predRes.error.message);

  return {
    scans: (scansRes.data ?? []).map((row) => ({
      id: String(row.id),
      userId: String(row.user_id),
      imageUrl: (row.image_url as string | null) ?? null,
      modelVersion: (row.model_version as string | null) ?? null,
      detectedTitle: (row.detected_title as string | null) ?? null,
      confidenceScore:
        row.confidence_score != null ? Number(row.confidence_score) : null,
      estimatedGrams:
        row.estimated_grams != null ? Number(row.estimated_grams) : null,
      calories: row.calories != null ? Number(row.calories) : null,
      proteinG: row.protein_g != null ? Number(row.protein_g) : null,
      carbsG: row.carbs_g != null ? Number(row.carbs_g) : null,
      fatG: row.fat_g != null ? Number(row.fat_g) : null,
      userCorrected: Boolean(row.user_corrected),
      status: String(row.status || 'completed'),
      errorCode: (row.error_code as string | null) ?? null,
      createdAt: String(row.created_at),
    })),
    predictions: (predRes.data ?? []).map((row) => ({
      id: String(row.id),
      userId: String(row.user_id),
      modelVersion: (row.model_version as string | null) ?? null,
      horizonDays: Number(row.horizon_days ?? 30),
      startWeightKg: Number(row.start_weight_kg ?? 0),
      predictedWeightKg: Number(row.predicted_weight_kg ?? 0),
      uncertaintyMarginKg:
        row.uncertainty_margin_kg != null
          ? Number(row.uncertainty_margin_kg)
          : null,
      dailyDeficitKcal:
        row.daily_deficit_kcal != null ? Number(row.daily_deficit_kcal) : null,
      targetDate: String(row.target_date),
      createdAt: String(row.created_at),
    })),
  };
}

export async function fetchMealsAndRecipes(): Promise<LiveMealRow[]> {
  const [{ data: meals, error }, { data: recipes }] = await Promise.all([
    supabase.from('meals').select('*').order('created_at', { ascending: false }),
    supabase.from('recipes').select('meal_id, instructions'),
  ]);
  if (error) throw new Error(error.message);

  const recipeMap = new Map<string, string>();
  for (const r of recipes ?? []) {
    if (r.meal_id && r.instructions) {
      recipeMap.set(String(r.meal_id), String(r.instructions));
    }
  }

  return (meals ?? []).map((row) => ({
    id: String(row.id),
    title: String(row.title),
    description: (row.description as string | null) ?? null,
    slotType: (row.slot_type as string | null) ?? null,
    prepTimeMinutes:
      row.prep_time_minutes != null ? Number(row.prep_time_minutes) : null,
    calories: Number(row.calories ?? 0),
    proteinG: Number(row.protein_g ?? 0),
    carbsG: Number(row.carbs_g ?? 0),
    fatG: Number(row.fat_g ?? 0),
    imageUrl: (row.image_url as string | null) ?? null,
    dietaryTags: Array.isArray(row.dietary_tags)
      ? row.dietary_tags.map(String)
      : [],
    isPublic: row.is_public !== false,
    createdAt: String(row.created_at),
    recipeInstructions: recipeMap.get(String(row.id)) ?? null,
  }));
}

export async function createMealWithRecipe(input: {
  title: string;
  description?: string;
  slotType: string;
  prepTimeMinutes: number;
  calories: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  instructions?: string;
}): Promise<void> {
  const {
    data: { user },
  } = await supabase.auth.getUser();
  const { data: meal, error } = await supabase
    .from('meals')
    .insert({
      title: input.title.trim(),
      description: input.description?.trim() || null,
      slot_type: input.slotType,
      prep_time_minutes: input.prepTimeMinutes,
      calories: input.calories,
      protein_g: input.proteinG,
      carbs_g: input.carbsG,
      fat_g: input.fatG,
      is_public: true,
      created_by: user?.id ?? null,
    })
    .select('id')
    .single();
  if (error) throw new Error(error.message);

  if (input.instructions && input.instructions.trim().length > 0) {
    await supabase.from('recipes').insert({
      meal_id: meal.id,
      instructions: input.instructions.trim(),
      servings: 1,
    });
  }

  await logAdminAction({
    actionType: 'meal_created',
    targetEntity: 'meals',
    targetId: String(meal.id),
    metadata: { title: input.title },
  });
}

export async function fetchMealPlanTemplates(): Promise<LiveMealPlanRow[]> {
  const { data, error } = await supabase
    .from('meal_plans')
    .select('*')
    .eq('is_template', true)
    .order('created_at', { ascending: false });
  if (error) throw new Error(error.message);
  return (data ?? []).map((row) => ({
    id: String(row.id),
    title: String(row.title),
    description: (row.description as string | null) ?? null,
    dietaryPreset: (row.dietary_preset as string | null) ?? null,
    dailyCalorieTarget: Number(row.daily_calorie_target ?? 1800),
    isTemplate: Boolean(row.is_template),
    createdAt: String(row.created_at),
  }));
}

export async function createMealPlanTemplate(input: {
  title: string;
  description?: string;
  dietaryPreset: string;
  dailyCalorieTarget: number;
}): Promise<void> {
  const {
    data: { user },
  } = await supabase.auth.getUser();
  const { data, error } = await supabase
    .from('meal_plans')
    .insert({
      title: input.title.trim(),
      description: input.description?.trim() || null,
      dietary_preset: input.dietaryPreset,
      daily_calorie_target: input.dailyCalorieTarget,
      is_template: true,
      created_by: user?.id ?? null,
    })
    .select('id')
    .single();
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: 'meal_plan_template_created',
    targetEntity: 'meal_plans',
    targetId: String(data.id),
    metadata: { title: input.title, daily_calorie_target: input.dailyCalorieTarget },
  });
}

export async function fetchRecommendations(): Promise<LiveRecommendationRow[]> {
  const { data, error } = await supabase
    .from('recommendations')
    .select('*')
    .order('created_at', { ascending: false })
    .limit(50);
  if (error) throw new Error(error.message);
  return (data ?? []).map((row) => ({
    id: String(row.id),
    category: String(row.category || 'nutrition_tip'),
    title: String(row.title),
    description: String(row.description || ''),
    reason: (row.reason as string | null) ?? null,
    isGlobal: Boolean(row.is_global),
    createdAt: String(row.created_at),
  }));
}

export async function createGlobalRecommendation(input: {
  category: string;
  title: string;
  description: string;
  reason?: string;
}): Promise<void> {
  const { data, error } = await supabase
    .from('recommendations')
    .insert({
      category: input.category,
      title: input.title.trim(),
      description: input.description.trim(),
      reason: input.reason?.trim() || null,
      is_global: true,
    })
    .select('id')
    .single();
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: 'recommendation_created',
    targetEntity: 'recommendations',
    targetId: String(data.id),
    metadata: { title: input.title, category: input.category },
  });
}

export async function fetchRolesAndPermissions(): Promise<{
  roles: LiveRoleRow[];
  permissions: LivePermissionRow[];
  rolePermissions: { roleId: number; permissionId: number }[];
  staff: LiveUserRow[];
}> {
  const [rolesRes, permsRes, rpRes, staffRes] = await Promise.all([
    supabase.from('roles').select('*').order('id'),
    supabase.from('permissions').select('*').order('id'),
    supabase.from('role_permissions').select('role_id, permission_id'),
    supabase
      .from('user_profiles')
      .select('*')
      .in('role_id', [2, 3, 4])
      .order('role_id', { ascending: false }),
  ]);
  if (rolesRes.error) throw new Error(rolesRes.error.message);

  return {
    roles: (rolesRes.data ?? []).map((r) => ({
      id: Number(r.id),
      slug: String(r.slug),
      name: String(r.name),
      description: (r.description as string | null) ?? null,
    })),
    permissions: (permsRes.data ?? []).map((p) => ({
      id: Number(p.id),
      code: String(p.code),
      description: (p.description as string | null) ?? null,
    })),
    rolePermissions: (rpRes.data ?? []).map((rp) => ({
      roleId: Number(rp.role_id),
      permissionId: Number(rp.permission_id),
    })),
    staff: (staffRes.data ?? []).map((row) => ({
      id: String(row.id),
      fullName: String(row.full_name || 'Staff Member'),
      email: String(row.email || ''),
      avatarUrl: (row.avatar_url as string | null) ?? null,
      biologicalSex: String(row.biological_sex || 'female'),
      age: Number(row.age ?? 28),
      heightCm: Number(row.height_cm ?? 168),
      currentWeightKg: Number(row.current_weight_kg ?? 65),
      baselineWeightKg: Number(row.baseline_weight_kg ?? 65),
      activityLevel: String(row.activity_level || 'light'),
      status: String(row.status || 'active'),
      streakDays: Number(row.streak_days ?? 0),
      roleId: Number(row.role_id ?? 1),
      createdAt: String(row.created_at),
    })),
  };
}

export async function fetchActivityLogs(): Promise<LiveAuditRow[]> {
  const { data, error } = await supabase
    .from('activity_audit_logs')
    .select('*')
    .order('created_at', { ascending: false })
    .limit(100);
  if (error) throw new Error(error.message);
  return (data ?? []).map(mapAuditRow);
}

export async function fetchAppSettings(): Promise<LiveAppSettingRow[]> {
  const { data, error } = await supabase
    .from('app_settings')
    .select('*')
    .order('key');
  if (error) throw new Error(error.message);
  return (data ?? []).map((row) => ({
    key: String(row.key),
    value: (row.value as Record<string, unknown>) ?? {},
    description: (row.description as string | null) ?? null,
    updatedAt: String(row.updated_at),
  }));
}

export async function upsertAppSetting(
  key: string,
  value: Record<string, unknown>,
  description?: string
): Promise<void> {
  const {
    data: { user },
  } = await supabase.auth.getUser();
  const { error } = await supabase.from('app_settings').upsert({
    key,
    value,
    description: description ?? null,
    updated_by: user?.id ?? null,
    updated_at: new Date().toISOString(),
  });
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: 'app_setting_updated',
    targetEntity: 'app_settings',
    targetId: key,
    metadata: value,
  });
}

function mapSubmissionRow(row: Record<string, unknown>): LiveSubmissionRow {
  return {
    id: String(row.id),
    submittedBy: String(row.submitted_by ?? ''),
    barcode: String(row.barcode ?? ''),
    productName: String(row.product_name ?? 'Submitted Product'),
    brand: String(row.brand ?? ''),
    servingDescription: String(row.serving_description ?? '1 serving'),
    servingGrams: Number(row.serving_grams ?? 100),
    calories: Number(row.calories ?? 0),
    proteinG: Number(row.protein_g ?? 0),
    carbsG: Number(row.carbs_g ?? 0),
    fatG: Number(row.fat_g ?? 0),
    ocrConfidence: Number(row.ocr_confidence ?? 0.9),
    imageUrl: (row.image_url as string | null) ?? null,
    status: String(row.status ?? 'pending'),
    reviewNotes: (row.review_notes as string | null) ?? null,
    approvedProductId:
      row.approved_product_id != null ? Number(row.approved_product_id) : null,
    createdAt: String(row.created_at ?? new Date().toISOString()),
  };
}

function mapReportRow(row: Record<string, unknown>): LiveReportRow {
  return {
    id: String(row.id),
    reporterUserId: (row.reporter_user_id as string | null) ?? null,
    reporterName: row.reporter_user_id
      ? `User ${String(row.reporter_user_id).slice(0, 8)}`
      : 'System Monitor',
    reportType: String(row.report_type ?? 'food_inaccuracy'),
    severity: String(row.severity ?? 'medium'),
    targetEntity: String(row.target_entity ?? 'food_products'),
    targetId: (row.target_id as string | null) ?? null,
    description: String(row.description ?? ''),
    status: String(row.status ?? 'pending'),
    resolutionNotes: (row.resolution_notes as string | null) ?? null,
    createdAt: String(row.created_at ?? new Date().toISOString()),
    expectedValues: (row.expected_values as Record<string, unknown> | null) ?? null,
  };
}

function mapAuditRow(row: Record<string, unknown>): LiveAuditRow {
  return {
    id: String(row.id),
    actorUserId: (row.actor_user_id as string | null) ?? null,
    actorRole: (row.actor_role as string | null) ?? 'admin',
    actionType: String(row.action_type ?? 'action'),
    targetEntity: String(row.target_entity ?? 'system'),
    targetId: (row.target_id as string | null) ?? null,
    metadata: (row.metadata as Record<string, unknown> | null) ?? null,
    createdAt: String(row.created_at ?? new Date().toISOString()),
  };
}

export function downloadTextFile(filename: string, content: string, mimeType = 'text/csv;charset=utf-8'): void {
  const blob = new Blob([content], { type: mimeType });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  URL.revokeObjectURL(url);
}

export interface LiveHeaderNotification {
  id: string;
  title: string;
  detail: string;
  time: string;
  type: 'report' | 'submission' | 'ai' | 'system';
  route: string;
  unread: boolean;
}

export async function fetchAdminNotifications(): Promise<LiveHeaderNotification[]> {
  const [subsRes, repsRes, aiRes, auditRes] = await Promise.all([
    supabase
      .from('product_submissions')
      .select('id, product_name, brand, ocr_confidence, created_at')
      .eq('status', 'pending')
      .order('created_at', { ascending: false })
      .limit(3),
    supabase
      .from('user_reports')
      .select('id, report_type, target_entity, description, created_at')
      .in('status', ['pending', 'open', 'in_progress'])
      .order('created_at', { ascending: false })
      .limit(3),
    supabase
      .from('ai_scan_sessions')
      .select('id, detected_title, confidence_score, error_code, status, user_corrected, created_at')
      .or('status.neq.completed,user_corrected.eq.true')
      .order('created_at', { ascending: false })
      .limit(3),
    supabase
      .from('activity_audit_logs')
      .select('id, action_type, target_entity, actor_role, created_at')
      .order('created_at', { ascending: false })
      .limit(2),
  ]);

  const items: LiveHeaderNotification[] = [];

  for (const r of repsRes.data ?? []) {
    items.push({
      id: `rep-${r.id}`,
      title: `Pending Report (${String(r.report_type || 'flag').replace(/_/g, ' ')})`,
      detail: String(r.description || r.target_entity || 'User report awaiting triage'),
      time: formatRelativeTime(String(r.created_at)),
      type: 'report',
      route: '/admin/reports-management',
      unread: true,
    });
  }

  for (const s of subsRes.data ?? []) {
    items.push({
      id: `sub-${s.id}`,
      title: `Product Submission: ${String(s.product_name)}`,
      detail: `${String(s.brand || 'Packaged item')} • OCR ${Math.round(Number(s.ocr_confidence ?? 0.9) * 100)}%`,
      time: formatRelativeTime(String(s.created_at)),
      type: 'submission',
      route: '/admin/product-submissions',
      unread: true,
    });
  }

  for (const a of aiRes.data ?? []) {
    items.push({
      id: `ai-${a.id}`,
      title: `AI Scan Notice: ${String(a.detected_title || 'Meal Scan')}`,
      detail: a.error_code
        ? String(a.error_code)
        : a.user_corrected
        ? 'Corrected by mobile user'
        : `Status: ${String(a.status)}`,
      time: formatRelativeTime(String(a.created_at)),
      type: 'ai',
      route: '/admin/ai-monitoring',
      unread: true,
    });
  }

  for (const l of auditRes.data ?? []) {
    items.push({
      id: `log-${l.id}`,
      title: `${String(l.actor_role || 'Admin')}: ${String(l.action_type).replace(/_/g, ' ')}`,
      detail: `Target: ${String(l.target_entity)}`,
      time: formatRelativeTime(String(l.created_at)),
      type: 'system',
      route: '/admin/activity-logs',
      unread: false,
    });
  }

  return items;
}

export interface OverviewChartSeries {
  aiTotal: number;
  manualTotal: number;
  aiRateLabel: string;
  aiPctLabel: string;
  manualRateLabel: string;
  manualPctLabel: string;
  labels: string[];
  primaryPath: string;
  secondaryPath: string;
  lastPointPrimary: { x: number; y: number };
  lastPointSecondary: { x: number; y: number };
}

function buildSvgPolylinePath(values: number[], width = 800, base = 240, height = 210): {
  path: string;
  lastPoint: { x: number; y: number };
} {
  const maxVal = Math.max(1, ...values);
  const count = Math.max(2, values.length);
  const pts = values.map((v, i) => {
    const x = Math.round((i / (count - 1)) * width);
    const y = Math.round(base - (v / maxVal) * height);
    return { x, y };
  });
  const path = pts.map((p, idx) => `${idx === 0 ? 'M' : 'L'}${p.x},${p.y}`).join(' ');
  return { path, lastPoint: pts[pts.length - 1] };
}

function buildOverviewChartSeriesFromRows(
  scans: { created_at?: unknown }[],
  logs: { created_at?: unknown; source_type?: unknown }[],
  days: number
): OverviewChartSeries {
  const since = new Date();
  since.setDate(since.getDate() - Math.max(0, days - 1));

  const bucketCount = days <= 7 ? 7 : 6;
  const aiBuckets = new Array<number>(bucketCount).fill(0);
  const manualBuckets = new Array<number>(bucketCount).fill(0);
  const labels: string[] = [];

  const startMs = since.getTime();
  const spanMs = Math.max(1, Date.now() - startMs);

  for (let i = 0; i < bucketCount; i++) {
    const d = new Date(startMs + (i / (bucketCount - 1)) * spanMs);
    labels.push(
      i === bucketCount - 1
        ? 'Today'
        : d.toLocaleDateString(undefined, { month: 'short', day: 'numeric' })
    );
  }

  for (const row of scans) {
    const t = new Date(String(row.created_at)).getTime();
    if (!Number.isFinite(t)) continue;
    const idx = Math.min(
      bucketCount - 1,
      Math.max(0, Math.floor(((t - startMs) / spanMs) * bucketCount))
    );
    aiBuckets[idx]++;
  }

  let manualTotal = 0;
  for (const row of logs) {
    if (String(row.source_type) === 'ai_scan') continue;
    manualTotal++;
    const t = new Date(String(row.created_at)).getTime();
    if (!Number.isFinite(t)) continue;
    const idx = Math.min(
      bucketCount - 1,
      Math.max(0, Math.floor(((t - startMs) / spanMs) * bucketCount))
    );
    manualBuckets[idx]++;
  }

  const aiTotal = scans.length;
  const combined = Math.max(1, aiTotal + manualTotal);
  const aiPct = Math.round((aiTotal / combined) * 1000) / 10;
  const manualPct = Math.round((manualTotal / combined) * 1000) / 10;
  const aiPerDay = (aiTotal / Math.max(1, days)).toFixed(1);
  const manualPerDay = (manualTotal / Math.max(1, days)).toFixed(1);

  const primary = buildSvgPolylinePath(aiBuckets);
  const secondary = buildSvgPolylinePath(manualBuckets);

  return {
    aiTotal,
    manualTotal,
    aiRateLabel: `${aiTotal} total (${aiPerDay}/day)`,
    aiPctLabel: `(${aiPct}%)`,
    manualRateLabel: `${manualTotal} total (${manualPerDay}/day)`,
    manualPctLabel: `(${manualPct}%)`,
    labels,
    primaryPath: primary.path,
    secondaryPath: secondary.path,
    lastPointPrimary: primary.lastPoint,
    lastPointSecondary: secondary.lastPoint,
  };
}

export async function fetchOverviewChartSeries(days: number): Promise<OverviewChartSeries> {
  const since = new Date();
  since.setDate(since.getDate() - (days - 1));
  const sinceIso = since.toISOString();

  const [scansRes, logsRes] = await Promise.all([
    supabase.from('ai_scan_sessions').select('created_at').gte('created_at', sinceIso),
    supabase.from('food_logs').select('created_at, source_type').gte('created_at', sinceIso),
  ]);

  return buildOverviewChartSeriesFromRows(scansRes.data ?? [], logsRes.data ?? [], days);
}

export interface LiveReportsAnalytics {
  totalUsers: number;
  activeUsers: number;
  totalFoodLogs: number;
  totalScans: number;
  mealsPerUser: string;
  aiScanSharePct: number;
  cohorts: {
    name: string;
    usersCount: number;
    pct: number;
    targetKcal: string;
    actualKcal: string;
  }[];
  sourceBreakdown: { label: string; count: number; pct: number; color: string }[];
  popularMeals: {
    rank: number;
    name: string;
    kcal: string;
    macros: string;
    logsCount: number;
  }[];
  primaryPath: string;
  secondaryPath: string;
  chartLabels: string[];
}

export async function fetchLiveReportsAnalytics(days: number): Promise<LiveReportsAnalytics> {
  const since = new Date();
  since.setDate(since.getDate() - Math.max(1, days - 1));
  const sinceDate = since.toISOString().split('T')[0];

  const [profilesRes, goalsRes, logsRes, scansRes] = await Promise.all([
    supabase.from('user_profiles').select('id, status'),
    supabase.from('user_goals').select('user_id, goal_focus, daily_calorie_target').eq('is_active', true),
    supabase
      .from('food_logs')
      .select('user_id, logged_date, created_at, custom_name, calories, protein_g, carbs_g, fat_g, source_type, food_products(name), meals(title)')
      .gte('logged_date', sinceDate)
      .limit(1000),
    supabase.from('ai_scan_sessions').select('created_at').gte('created_at', since.toISOString()),
  ]);

  const profiles = profilesRes.data ?? [];
  const totalUsers = profiles.length;
  const activeUsers = profiles.filter((p) => String(p.status ?? 'active').toLowerCase() === 'active').length;
  const logs = logsRes.data ?? [];
  const scans = scansRes.data ?? [];

  const totalFoodLogs = logs.length;
  const totalScans = scans.length;
  const mealsPerUser = activeUsers > 0 ? (totalFoodLogs / activeUsers).toFixed(1) : '0.0';
  const aiLogsCount = logs.filter((l) => String(l.source_type) === 'ai_scan').length;
  const barcodeLogsCount = logs.filter((l) => String(l.source_type) === 'barcode').length;
  const mealPlanLogsCount = logs.filter((l) => String(l.source_type) === 'meal_plan').length;
  const manualLogsCount = totalFoodLogs - aiLogsCount - barcodeLogsCount - mealPlanLogsCount;
  const aiScanSharePct = totalFoodLogs > 0 ? Math.round((aiLogsCount / totalFoodLogs) * 1000) / 10 : 0;

  const sourceBreakdown = [
    { label: 'Manual & Search Logs', count: manualLogsCount, color: 'bg-primary' },
    { label: 'AI Food Scanner', count: aiLogsCount, color: 'bg-secondary' },
    { label: 'Barcode Scanner', count: barcodeLogsCount, color: 'bg-tertiary' },
    { label: 'Meal Planner', count: mealPlanLogsCount, color: 'bg-secondary-fixed-dim' },
  ].map((s) => ({
    ...s,
    pct: totalFoodLogs > 0 ? Math.round((s.count / totalFoodLogs) * 100) : 0,
  }));

  // Aggregate logs per user per day for cohort adherence
  const userDailyTotals = new Map<string, Map<string, number>>();
  const dishAgg = new Map<string, { count: number; calSum: number; pSum: number; cSum: number; fSum: number }>();

  for (const row of logs as Record<string, unknown>[]) {
    const uid = String(row.user_id ?? '');
    const d = String(row.logged_date ?? '');
    const cal = Number(row.calories ?? 0);
    if (uid && d) {
      if (!userDailyTotals.has(uid)) userDailyTotals.set(uid, new Map());
      const byDay = userDailyTotals.get(uid)!;
      byDay.set(d, (byDay.get(d) ?? 0) + cal);
    }

    const fp = row.food_products as { name?: string } | null;
    const ml = row.meals as { title?: string } | null;
    const dishName =
      (typeof row.custom_name === 'string' && row.custom_name.trim()) ||
      fp?.name ||
      ml?.title ||
      'Logged Food';
    const prev = dishAgg.get(dishName) ?? { count: 0, calSum: 0, pSum: 0, cSum: 0, fSum: 0 };
    dishAgg.set(dishName, {
      count: prev.count + 1,
      calSum: prev.calSum + cal,
      pSum: prev.pSum + Number(row.protein_g ?? 0),
      cSum: prev.cSum + Number(row.carbs_g ?? 0),
      fSum: prev.fSum + Number(row.fat_g ?? 0),
    });
  }

  const popularMeals = Array.from(dishAgg.entries())
    .sort((a, b) => b[1].count - a[1].count)
    .slice(0, 5)
    .map(([name, agg], i) => ({
      rank: i + 1,
      name,
      kcal: `${Math.round(agg.calSum / agg.count)} kcal`,
      macros: `${Math.round(agg.pSum / agg.count)}P / ${Math.round(agg.cSum / agg.count)}C / ${Math.round(agg.fSum / agg.count)}F`,
      logsCount: agg.count,
    }));

  const cohortMap: Record<string, { users: number; targetSum: number; actualSum: number; actualDays: number }> = {
    'Weight Loss': { users: 0, targetSum: 0, actualSum: 0, actualDays: 0 },
    'Muscle Gain': { users: 0, targetSum: 0, actualSum: 0, actualDays: 0 },
    'Maintenance': { users: 0, targetSum: 0, actualSum: 0, actualDays: 0 },
  };
  for (const g of goalsRes.data ?? []) {
    const focus = String(g.goal_focus ?? 'maintain').toLowerCase();
    const key = focus === 'lose' ? 'Weight Loss' : focus === 'gain' ? 'Muscle Gain' : 'Maintenance';
    const bucket = cohortMap[key];
    bucket.users++;
    bucket.targetSum += Number(g.daily_calorie_target ?? 2000);
    const uid = String(g.user_id ?? '');
    const daysMap = userDailyTotals.get(uid);
    if (daysMap) {
      for (const total of daysMap.values()) {
        bucket.actualSum += total;
        bucket.actualDays++;
      }
    }
  }

  const cohorts = Object.entries(cohortMap).map(([name, c]) => {
    const avgTarget = c.users > 0 ? Math.round(c.targetSum / c.users) : 0;
    const avgActual = c.actualDays > 0 ? Math.round(c.actualSum / c.actualDays) : 0;
    const pct =
      avgTarget > 0 && avgActual > 0
        ? Math.max(0, Math.min(100, Math.round((1 - Math.abs(avgTarget - avgActual) / avgTarget) * 100)))
        : 0;
    return {
      name,
      usersCount: c.users,
      pct,
      targetKcal: avgTarget > 0 ? `${avgTarget.toLocaleString()} kcal` : '—',
      actualKcal: avgActual > 0 ? `${avgActual.toLocaleString()} kcal` : 'No logs yet',
    };
  });

  const series = buildOverviewChartSeriesFromRows(scans, logs, days);

  return {
    totalUsers,
    activeUsers,
    totalFoodLogs,
    totalScans,
    mealsPerUser,
    aiScanSharePct,
    cohorts,
    sourceBreakdown,
    popularMeals,
    primaryPath: series.primaryPath,
    secondaryPath: series.secondaryPath,
    chartLabels: series.labels,
  };
}

export async function updateFoodProductsBulk(
  productIds: string[],
  patch: { isVerified?: boolean; isActive?: boolean }
): Promise<void> {
  if (productIds.length === 0) return;
  const payload: Record<string, unknown> = {
    updated_at: new Date().toISOString(),
  };
  if (patch.isVerified !== undefined) payload.is_verified = patch.isVerified;
  if (patch.isActive !== undefined) payload.is_active = patch.isActive;

  const { error } = await supabase
    .from('food_products')
    .update(payload)
    .in('id', productIds);
  if (error) throw new Error(error.message);

  await logAdminAction({
    actionType:
      patch.isActive === false
        ? 'food_products_archived'
        : patch.isVerified === true
        ? 'food_products_verified'
        : 'food_products_flagged',
    targetEntity: 'food_products',
    targetId: productIds[0],
    metadata: { count: productIds.length, ...patch },
  });
}

export async function recalculateFoodCalories(
  items: { id: string; proteinG: number; carbsG: number; fatG: number }[]
): Promise<{ id: string; calories: number }[]> {
  if (items.length === 0) return [];
  const nowIso = new Date().toISOString();
  const results = await Promise.all(
    items.map(async (item) => {
      const kcal = Math.max(0, Math.round(item.proteinG * 4 + item.carbsG * 4 + item.fatG * 9));
      const { error } = await supabase
        .from('food_products')
        .update({ calories: kcal, updated_at: nowIso })
        .eq('id', item.id);
      if (error) throw new Error(error.message);
      return { id: item.id, calories: kcal };
    })
  );
  await logAdminAction({
    actionType: 'food_products_calories_recalculated',
    targetEntity: 'food_products',
    targetId: items[0]?.id ?? null,
    metadata: { count: items.length },
  });
  return results;
}

export async function updateMealVisibility(mealId: string, isPublic: boolean): Promise<void> {
  const { error } = await supabase
    .from('meals')
    .update({ is_public: isPublic })
    .eq('id', mealId);
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: isPublic ? 'meal_published' : 'meal_reverted_draft',
    targetEntity: 'meals',
    targetId: mealId,
    metadata: { is_public: isPublic },
  });
}

export async function updateMealPlanTemplate(
  id: string,
  input: { title: string; dailyCalorieTarget: number; description?: string }
): Promise<void> {
  const { error } = await supabase
    .from('meal_plans')
    .update({
      title: input.title.trim(),
      daily_calorie_target: input.dailyCalorieTarget,
      description: input.description?.trim() || null,
    })
    .eq('id', id);
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: 'meal_plan_template_updated',
    targetEntity: 'meal_plans',
    targetId: id,
    metadata: { title: input.title, daily_calorie_target: input.dailyCalorieTarget },
  });
}

export async function createInternalReport(input: {
  reportType: string;
  severity: string;
  targetEntity: string;
  description: string;
}): Promise<LiveReportRow> {
  const {
    data: { user },
  } = await supabase.auth.getUser();
  const { data, error } = await supabase
    .from('user_reports')
    .insert({
      reporter_user_id: user?.id ?? null,
      report_type: input.reportType,
      severity: input.severity,
      target_entity: input.targetEntity,
      description: input.description.trim(),
      status: 'pending',
    })
    .select('*')
    .single();
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: 'internal_report_created',
    targetEntity: 'user_reports',
    targetId: String(data.id),
    metadata: { report_type: input.reportType, severity: input.severity },
  });
  return mapReportRow(data);
}

export async function toggleRecommendationGlobal(id: string, isGlobal: boolean): Promise<void> {
  const { error } = await supabase
    .from('recommendations')
    .update({ is_global: isGlobal })
    .eq('id', id);
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: isGlobal ? 'recommendation_activated' : 'recommendation_paused',
    targetEntity: 'recommendations',
    targetId: id,
    metadata: { is_global: isGlobal },
  });
}

export async function createCustomRole(name: string, description?: string): Promise<LiveRoleRow> {
  const clean = name.trim();
  const slug = clean
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '_')
    .replace(/^_+|_+$/g, '') || `role_${Date.now()}`;
  const { data, error } = await supabase
    .from('roles')
    .insert({
      slug,
      name: clean,
      description: description?.trim() || clean,
    })
    .select('id, slug, name, description')
    .single();
  if (error) throw new Error(error.message);
  await logAdminAction({
    actionType: 'role_created',
    targetEntity: 'roles',
    targetId: String(data.id),
    metadata: { slug, name: clean, description: description || clean },
  });
  return {
    id: Number(data.id),
    slug: String(data.slug),
    name: String(data.name),
    description: (data.description as string | null) ?? null,
  };
}
