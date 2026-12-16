-- ============================================================================
-- SEHATI Permanent Account Deletion RPC
-- Allows an authenticated user to permanently delete their account and all
-- associated nutrition, health, AI scan, and profile records.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.delete_my_account()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_uid uuid := auth.uid();
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  DELETE FROM public.food_logs WHERE user_id = v_uid;
  DELETE FROM public.weight_records WHERE user_id = v_uid;
  DELETE FROM public.physical_activity_logs WHERE user_id = v_uid;
  DELETE FROM public.daily_nutrition_summaries WHERE user_id = v_uid;
  DELETE FROM public.chat_messages WHERE user_id = v_uid;
  DELETE FROM public.ai_scan_sessions WHERE user_id = v_uid;
  DELETE FROM public.weight_predictions WHERE user_id = v_uid;
  DELETE FROM public.meal_plans WHERE user_id = v_uid;
  DELETE FROM public.user_goals WHERE user_id = v_uid;
  DELETE FROM public.user_reports WHERE reporter_user_id = v_uid;
  DELETE FROM public.product_submissions WHERE submitted_by = v_uid;
  DELETE FROM public.user_profiles WHERE id = v_uid;
  DELETE FROM auth.users WHERE id = v_uid;
END;
$$;

REVOKE ALL ON FUNCTION public.delete_my_account() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.delete_my_account() TO authenticated;
