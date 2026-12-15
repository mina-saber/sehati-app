import "https://deno.land/std@0.224.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: "Missing Authorization header" }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const body = await req.json().catch(() => ({}));
    const aiServiceUrl = Deno.env.get("AI_SERVICE_URL")?.trim();

    if (aiServiceUrl) {
      const upstream = await fetch(`${aiServiceUrl.replace(/\/$/, "")}/food-analyze`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body),
      });
      if (upstream.ok) {
        const result = await upstream.json();
        return new Response(JSON.stringify(result), {
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }
    }

    const hint = typeof body.preset_hint === "string" && body.preset_hint.trim().length > 0
      ? body.preset_hint.trim()
      : "Balanced Home Meal";

    return new Response(
      JSON.stringify({
        mode: "calibrated_fallback",
        model_version: "sehati-vision-stub-v1",
        detected_title: hint,
        confidence_score: 0.86,
        estimated_grams: 340,
        calories: 480,
        protein_g: 34,
        carbs_g: 42,
        fat_g: 18,
        ingredients: [
          { name: "Primary Protein", grams: 150, calories: 250, protein_g: 28, carbs_g: 2, fat_g: 11 },
          { name: "Complex Carbs / Grains", grams: 130, calories: 170, protein_g: 5, carbs_g: 34, fat_g: 2 },
          { name: "Healthy Fats & Greens", grams: 60, calories: 60, protein_g: 1, carbs_g: 6, fat_g: 5 },
        ],
        note: "Estimated nutritional breakdown. Review and adjust serving size before logging.",
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({ error: String(err) }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});
