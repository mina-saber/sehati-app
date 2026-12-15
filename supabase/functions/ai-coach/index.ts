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
      const upstream = await fetch(`${aiServiceUrl.replace(/\/$/, "")}/ai-coach`, {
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

    const message = String(body.message ?? "").trim();
    const lower = message.toLowerCase();
    const ctx = (body.context_snapshot ?? {}) as Record<string, unknown>;
    const remainingKcal = Number(ctx.remaining_calories ?? 550);
    const remainingProtein = Number(ctx.remaining_protein_g ?? 35);
    const waterLiters = Number(ctx.water_liters ?? 1.5);
    const targetWater = Number(ctx.water_target_liters ?? 2.4);

    let replyText: string;
    if (lower.includes("protein") || lower.includes("بروتين")) {
      replyText =
        `You have around ${Math.max(0, remainingProtein)}g of protein left today. ` +
        `A 150g grilled chicken or Greek yogurt bowl adds ~25–35g clean protein without overshooting your ${Math.max(0, remainingKcal)} kcal budget.`;
    } else if (lower.includes("water") || lower.includes("hydrat") || lower.includes("مياه")) {
      const leftL = Math.max(0, targetWater - waterLiters).toFixed(1);
      replyText =
        `You have logged ${waterLiters.toFixed(1)} L out of ${targetWater.toFixed(1)} L today (${leftL} L remaining). ` +
        `Try spacing 250 ml before your next meal to hit your hydration goal smoothly.`;
    } else if (lower.includes("dinner") || lower.includes("eat") || lower.includes("وجبة") || lower.includes("عشاء")) {
      replyText =
        `With ~${Math.max(0, remainingKcal)} kcal and ${Math.max(0, remainingProtein)}g protein remaining today, ` +
        `choose a lean-protein + high-fiber option (such as grilled salmon, chicken quinoa bowl, or cottage cheese salad).`;
    } else {
      replyText =
        `Based on today's log, you have ${Math.max(0, remainingKcal)} kcal and ${Math.max(0, remainingProtein)}g protein remaining. ` +
        `Note: SEHATI Coach offers general nutrition guidance and does not replace medical advice.`;
    }

    return new Response(
      JSON.stringify({
        mode: "calibrated_fallback",
        reply: replyText,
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
