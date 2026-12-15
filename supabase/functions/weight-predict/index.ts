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
      const upstream = await fetch(`${aiServiceUrl.replace(/\/$/, "")}/weight-predict`, {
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

    const currentWeight = Number(body.current_weight_kg ?? 65.0);
    const targetWeight = Number(body.target_weight_kg ?? currentWeight);
    const deficit = Math.max(150, Math.abs(Number(body.daily_deficit_kcal ?? 400)));
    const weeklyDeltaKg = Number(((deficit * 7) / 7700).toFixed(2));
    const direction = targetWeight < currentWeight ? -1 : (targetWeight > currentWeight ? 1 : 0);
    const horizonWeeks = 4;
    const predictedWeight = Number(
      (currentWeight + direction * weeklyDeltaKg * horizonWeeks).toFixed(1),
    );

    const trajectoryPoints = Array.from({ length: horizonWeeks + 1 }, (_, w) => ({
      week: w,
      weight_kg: Number((currentWeight + direction * weeklyDeltaKg * w).toFixed(1)),
    }));

    return new Response(
      JSON.stringify({
        mode: "calibrated_fallback",
        model_version: "sehati-energy-balance-v1",
        horizon_days: horizonWeeks * 7,
        predicted_weight_kg: predictedWeight,
        uncertainty_margin_kg: 0.4,
        trajectory_points: trajectoryPoints,
        disclaimer:
          "Estimated projection based on caloric trend; individual metabolic response varies.",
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
