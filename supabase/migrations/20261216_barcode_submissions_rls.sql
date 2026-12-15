-- ============================================================================
-- SEHATI Barcode Scanning, Product Submissions RLS & Product Images Storage
-- Idempotent migration: safe to re-run in Supabase SQL Editor.
-- ============================================================================

-- 1. Index for fast barcode lookups on active products
CREATE INDEX IF NOT EXISTS idx_food_products_barcode
  ON public.food_products (barcode)
  WHERE barcode IS NOT NULL;

-- 2. Allow mobile users (and public catalog reads) to look up active products
ALTER TABLE public.food_products ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "food_products_select_active" ON public.food_products;
CREATE POLICY "food_products_select_active"
  ON public.food_products
  FOR SELECT
  TO authenticated, anon
  USING (is_active = true);

-- 3. Allow authenticated mobile users to submit missing products and track their own submissions
ALTER TABLE public.product_submissions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "product_submissions_insert_own" ON public.product_submissions;
CREATE POLICY "product_submissions_insert_own"
  ON public.product_submissions
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = submitted_by);

DROP POLICY IF EXISTS "product_submissions_select_own" ON public.product_submissions;
CREATE POLICY "product_submissions_select_own"
  ON public.product_submissions
  FOR SELECT
  TO authenticated
  USING (auth.uid() = submitted_by);

-- 4. Public bucket for user-submitted packaged product / nutrition label photos
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'product-images',
  'product-images',
  true,
  5242880,
  ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO UPDATE
SET public = true,
    file_size_limit = 5242880,
    allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/webp'];

DROP POLICY IF EXISTS "product_images_public_read" ON storage.objects;
CREATE POLICY "product_images_public_read"
  ON storage.objects
  FOR SELECT
  TO public
  USING (bucket_id = 'product-images');

DROP POLICY IF EXISTS "product_images_auth_upload" ON storage.objects;
CREATE POLICY "product_images_auth_upload"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'product-images');
