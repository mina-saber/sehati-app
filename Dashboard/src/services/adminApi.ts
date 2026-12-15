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
    .filter((v) => Number.isFinite(v) && v > 0);
  const avgConfidencePct =
    scores.length > 0
      ? Math.round((scores.reduce((a, b) => a + b, 0) / scores.length) * 1000) / 10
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
      is_verified: input.isVerified ?? true,
      is_active: true,
      source: 'admin_console',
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
    fiberG: null,
    sugarG: null,
    sodiumMg: null,
    imageUrl: null,
    isVerified: Boolean(data.is_verified),
    isActive: true,
    source: 'admin_console',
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
    source: 'user_submission_approved',
  };

  let targetProductId: number;
  let existingProduct: { id: number } | null = null;
  if (cleanBarcode) {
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
