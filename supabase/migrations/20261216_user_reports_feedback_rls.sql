-- ============================================================================
-- SEHATI User Reports & App Feedback RLS Policies
-- Allows authenticated mobile users to submit feedback & AI inaccuracy reports
-- to public.user_reports and view their own submitted reports.
-- ============================================================================

ALTER TABLE public.user_reports ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "user_reports_insert_own" ON public.user_reports;
CREATE POLICY "user_reports_insert_own"
  ON public.user_reports
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = reporter_user_id);

DROP POLICY IF EXISTS "user_reports_select_own" ON public.user_reports;
CREATE POLICY "user_reports_select_own"
  ON public.user_reports
  FOR SELECT
  TO authenticated
  USING (auth.uid() = reporter_user_id);
