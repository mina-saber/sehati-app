-- ============================================================================
-- SEHATI Real Meal Planner & Healthy Swaps RLS
-- Idempotent migration: safe to re-run in Supabase SQL Editor.
-- ============================================================================

-- 1. Allow mobile users to read public meals from public.meals
ALTER TABLE public.meals ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "meals_select_public" ON public.meals;
CREATE POLICY "meals_select_public"
  ON public.meals
  FOR SELECT
  TO authenticated, anon
  USING (is_public = true);

-- 2. Allow authenticated users to manage their own meal plans & plan items
ALTER TABLE public.meal_plans ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "meal_plans_manage_own" ON public.meal_plans;
CREATE POLICY "meal_plans_manage_own"
  ON public.meal_plans
  FOR ALL
  TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

ALTER TABLE public.meal_plan_items ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "meal_plan_items_manage_own" ON public.meal_plan_items;
CREATE POLICY "meal_plan_items_manage_own"
  ON public.meal_plan_items
  FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.meal_plans mp
      WHERE mp.id = meal_plan_items.meal_plan_id
        AND mp.user_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.meal_plans mp
      WHERE mp.id = meal_plan_items.meal_plan_id
        AND mp.user_id = auth.uid()
    )
  );

-- 3. Allow authenticated users to read global & personal recommendations
ALTER TABLE public.recommendations ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "recommendations_select_visible" ON public.recommendations;
CREATE POLICY "recommendations_select_visible"
  ON public.recommendations
  FOR SELECT
  TO authenticated
  USING (is_global = true OR user_id = auth.uid());
