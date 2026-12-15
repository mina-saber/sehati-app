import { createClient } from '@supabase/supabase-js';

// Public client credentials (safe to ship in frontend; RLS enforces authorization).
export const SUPABASE_URL = 'https://xkbydqebdakcxblwxauq.supabase.co';
export const SUPABASE_PUBLISHABLE_KEY =
  'sb_publishable_hcCx9F75Iu5WhPkYMnTPJg_2i27VhLk';

export const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: {
    persistSession: true,
    autoRefreshToken: true,
    detectSessionInUrl: true,
  },
});
