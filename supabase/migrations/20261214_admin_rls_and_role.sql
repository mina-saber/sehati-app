-- ============================================================================
-- SEHATI Admin Dashboard RBAC & RLS Setup
-- Ensures minasaber7777@gmail.com has super_admin role (role_id = 4) and
-- enables safe admin access across Dashboard-managed tables via public.is_admin().
-- ============================================================================

-- 1. Promote primary admin account (idempotent)
UPDATE public.user_profiles
SET role_id = 4
WHERE lower(email) = 'minasaber7777@gmail.com';

-- 2. Security-definer helper checking admin / super_admin membership
--    Uses SECURITY DEFINER + STABLE to avoid RLS recursion on user_profiles.
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.user_profiles up
    WHERE up.id = auth.uid()
      AND up.role_id IN (3, 4)
      AND COALESCE(up.status, 'active') <> 'suspended'
  );
$$;

REVOKE ALL ON FUNCTION public.is_admin() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;

-- 3. Idempotent admin policies across Dashboard tables
DO $$
DECLARE
  t text;
  admin_tables text[] := ARRAY[
    'user_profiles',
    'user_goals',
    'roles',
    'permissions',
    'role_permissions',
    'food_products',
    'product_submissions',
    'food_ingredients',
    'meals',
    'meal_ingredients',
    'recipes',
    'meal_plans',
    'meal_plan_items',
    'recommendations',
    'user_reports',
    'ai_scan_sessions',
    'weight_predictions',
    'activity_audit_logs',
    'app_settings',
    'food_logs',
    'daily_nutrition_summaries',
    'physical_activity_logs',
    'weight_records'
  ];
BEGIN
  FOREACH t IN ARRAY admin_tables LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', t);
    EXECUTE format('DROP POLICY IF EXISTS "admin_full_access" ON public.%I;', t);
    EXECUTE format(
      'CREATE POLICY "admin_full_access" ON public.%I FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());',
      t
    );
  END LOOP;
END
$$;
