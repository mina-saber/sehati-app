-- ============================================================================
-- SEHATI Egyptian Food Recognition Catalog (24 Model Classes)
-- Links EfficientNet-B0 `classes.json` labels (`model_label`) to `public.meals`
-- so `food-analyze` Edge Function can resolve nutritional values directly.
-- ============================================================================

ALTER TABLE public.meals
  ADD COLUMN IF NOT EXISTS model_label text,
  ADD COLUMN IF NOT EXISTS title_ar text,
  ADD COLUMN IF NOT EXISTS serving_grams integer NOT NULL DEFAULT 300;

DROP INDEX IF EXISTS public.meals_model_label_uidx;

CREATE UNIQUE INDEX meals_model_label_uidx
  ON public.meals (model_label);

INSERT INTO public.meals (
  model_label,
  title,
  title_ar,
  description,
  slot_type,
  prep_time_minutes,
  serving_grams,
  calories,
  protein_g,
  carbs_g,
  fat_g,
  is_public
)
VALUES
  ('bamia', 'Okra Stew (Bamia)', 'بامية باللحمة', 'Traditional Egyptian tomato okra stew cooked with tender beef.', 'lunch', 45, 300, 340, 18, 28, 16, true),
  ('basbousa', 'Basbousa', 'بسبوسة', 'Baked semolina cake soaked in light sugar syrup.', 'snack', 35, 120, 410, 5, 62, 16, true),
  ('fatta', 'Egyptian Fatta', 'فتة مصرية', 'Crispy toasted bread layered with rice, garlic vinegar sauce, and beef.', 'lunch', 50, 380, 640, 28, 68, 27, true),
  ('feteer_meshaltet', 'Feteer Meshaltet', 'فطير مشلتت', 'Flaky multi-layered Egyptian pastry baked with ghee.', 'breakfast', 40, 180, 590, 11, 64, 32, true),
  ('ful_medames', 'Ful Medames', 'فول مدمس', 'Slow-cooked fava beans seasoned with cumin, lemon, and olive oil.', 'breakfast', 15, 250, 280, 15, 38, 7, true),
  ('hamam_mahshi', 'Stuffed Pigeon (Hamam Mahshi)', 'حمام محشي', 'Roasted pigeon stuffed with spiced freekeh or rice.', 'dinner', 60, 300, 560, 34, 45, 26, true),
  ('hawawshi', 'Hawawshi', 'حواوشي', 'Spiced minced beef stuffed and baked inside baladi pita bread.', 'lunch', 30, 240, 520, 24, 46, 26, true),
  ('hommos_el_sham', 'Hommos El Sham', 'حمص الشام', 'Warm spiced chickpea broth with tomato, garlic, cumin, and lemon.', 'snack', 25, 250, 210, 11, 34, 3, true),
  ('kebda_eskandarani', 'Alexandrian Liver (Kebda Eskandarani)', 'كبدة إسكندراني', 'Pan-seared beef liver with green chili, garlic, and cumin.', 'dinner', 20, 200, 390, 31, 14, 23, true),
  ('kofta', 'Grilled Kofta', 'كفتة مشوية', 'Charcoal-grilled spiced beef and lamb skewers.', 'dinner', 25, 200, 440, 32, 6, 31, true),
  ('koshari', 'Egyptian Koshari', 'كشري مصري', 'Rice, brown lentils, pasta, chickpeas, tomato sauce, and crispy onions.', 'lunch', 40, 400, 610, 18, 102, 14, true),
  ('macaroni_bechamel', 'Macaroni Bechamel', 'مكرونة بالبشاميل', 'Baked penne pasta with spiced minced beef and creamy bechamel sauce.', 'lunch', 50, 350, 620, 26, 62, 29, true),
  ('mahshi_koromb', 'Stuffed Cabbage (Mahshi Koromb)', 'محشي كرنب', 'Cabbage rolls stuffed with herbed rice and tomato sauce.', 'lunch', 55, 320, 430, 10, 68, 13, true),
  ('molokhia', 'Molokhia', 'ملوخية', 'Traditional jute mallow soup finished with garlic and coriander tasha.', 'lunch', 25, 280, 240, 12, 14, 15, true),
  ('moussaka', 'Egyptian Moussaka', 'مسقعة', 'Roasted eggplant baked with tomato garlic sauce and peppers.', 'lunch', 35, 300, 360, 11, 26, 23, true),
  ('qatayef', 'Qatayef', 'قطايف', 'Folded sweet pancakes stuffed with nuts or cream and lightly syruped.', 'snack', 25, 130, 380, 7, 56, 14, true),
  ('renga', 'Smoked Herring (Renga)', 'رنجة', 'Smoked herring fillet served with lemon juice and olive oil.', 'lunch', 10, 200, 350, 30, 4, 24, true),
  ('roz_be_laban', 'Rice Pudding (Roz Be Laban)', 'رز بلبن', 'Creamy Egyptian rice pudding simmered with milk and vanilla.', 'snack', 30, 200, 290, 7, 48, 8, true),
  ('samak_mashwi', 'Grilled Fish (Samak Mashwi)', 'سمك مشوي', 'Bran-coated grilled tilapia marinated with garlic, cumin, and lemon.', 'dinner', 30, 260, 340, 42, 4, 17, true),
  ('shakshuka', 'Shakshuka', 'شكشوكة', 'Eggs poached in spiced tomato, onion, and bell pepper sauce.', 'breakfast', 20, 260, 310, 17, 16, 20, true),
  ('shorbet_ads', 'Lentil Soup (Shorbet Ads)', 'شوربة عدس', 'Warm red lentil soup blended with carrots, onions, and cumin.', 'dinner', 30, 300, 260, 14, 38, 6, true),
  ('taameya', 'Egyptian Falafel (Taameya)', 'طعمية', 'Crispy fava bean patties blended with fresh herbs and sesame.', 'breakfast', 20, 150, 330, 13, 32, 17, true),
  ('warak_enab', 'Stuffed Grape Leaves (Warak Enab)', 'ورق عنب', 'Tender grape leaves rolled with seasoned rice, herbs, and lemon.', 'lunch', 55, 280, 410, 8, 62, 14, true),
  ('zalabia', 'Zalabia', 'زلابية', 'Golden crispy fried dough balls glazed with light syrup or powdered sugar.', 'snack', 25, 120, 420, 5, 64, 16, true)
ON CONFLICT (model_label) DO UPDATE SET
  title = EXCLUDED.title,
  title_ar = EXCLUDED.title_ar,
  description = EXCLUDED.description,
  slot_type = EXCLUDED.slot_type,
  prep_time_minutes = EXCLUDED.prep_time_minutes,
  serving_grams = EXCLUDED.serving_grams,
  calories = EXCLUDED.calories,
  protein_g = EXCLUDED.protein_g,
  carbs_g = EXCLUDED.carbs_g,
  fat_g = EXCLUDED.fat_g,
  is_public = true;
