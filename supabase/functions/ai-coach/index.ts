import "https://deno.land/std@0.224.0/http/server.ts";

// Ambient declaration so local IDE TypeScript checks recognize Supabase's Deno global.
declare const Deno: {
  env: { get(key: string): string | undefined };
  serve(handler: (req: Request) => Response | Promise<Response>): void;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

function jsonResponse(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function decodeBase64(base64: string): Uint8Array {
  const cleaned = base64.replace(/^data:[^;]+;base64,/, "").trim();
  const binary = atob(cleaned);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes;
}

function encodeBase64(bytes: Uint8Array): string {
  const chunkSize = 0x8000;
  let binary = "";
  for (let i = 0; i < bytes.length; i += chunkSize) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunkSize));
  }
  return btoa(binary);
}

function buildCalibratedFallback(
  message: string,
  ctx: Record<string, unknown>,
  isArabic: boolean,
): string {
  const lower = message.toLowerCase();
  const remainingKcal = Math.max(0, Number(ctx.remaining_calories ?? 550));
  const remainingProtein = Math.max(0, Number(ctx.remaining_protein_g ?? 35));
  const waterLiters = Number(ctx.water_liters ?? 1.5);
  const targetWater = Number(ctx.water_target_liters ?? 2.4);

  if (lower.includes("protein") || message.includes("بروتين")) {
    return isArabic
      ? `متبقي لك اليوم حوالي ${remainingProtein} جم بروتين ضمن ${remainingKcal} سعرة متبقية. يمكنك إضافة 150 جم صدر دجاج مشوي أو زبادي يوناني (~25-35 جم بروتين صافي).`
      : `You have around ${remainingProtein}g of protein left today within your ${remainingKcal} kcal budget. A 150g grilled chicken or Greek yogurt bowl adds ~25–35g clean protein.`;
  }
  if (
    lower.includes("water") ||
    lower.includes("hydrat") ||
    message.includes("ماء") ||
    message.includes("مياه")
  ) {
    const leftL = Math.max(0, targetWater - waterLiters).toFixed(1);
    return isArabic
      ? `سجّلت حتى الآن ${waterLiters.toFixed(1)} لتر من أصل ${targetWater.toFixed(1)} لتر (متبقي ${leftL} لتر). حاول شرب كوب 250 مل قبل وجبتك القادمة.`
      : `You have logged ${waterLiters.toFixed(1)} L out of ${targetWater.toFixed(1)} L today (${leftL} L remaining). Try drinking 250 ml before your next meal.`;
  }
  if (
    lower.includes("dinner") ||
    lower.includes("eat") ||
    message.includes("وجبة") ||
    message.includes("عشاء")
  ) {
    return isArabic
      ? `مع تبقي ${remainingKcal} سعرة و${remainingProtein} جم بروتين، يُفضّل اختيار وجبة غنية بالبروتين والألياف مثل سمك مشوي مع سلطة أو شاورما دجاج خفيفة.`
      : `With ~${remainingKcal} kcal and ${remainingProtein}g protein remaining today, choose a lean-protein + high-fiber option such as grilled fish, chicken quinoa bowl, or cottage cheese salad.`;
  }

  return isArabic
    ? `بناءً على سجل اليوم، متبقي لك ${remainingKcal} سعرة و${remainingProtein} جم بروتين. ملحوظة: SEHATI Coach يقدم إرشادات غذائية عامة وليس بديلاً عن الاستشارة الطبية.`
    : `Based on today's log, you have ${remainingKcal} kcal and ${remainingProtein}g protein remaining. Note: SEHATI Coach offers general nutrition guidance and does not replace medical advice.`;
}

async function handleStt(
  body: Record<string, unknown>,
  deepgramKey: string | undefined,
): Promise<Response> {
  if (!deepgramKey) {
    return jsonResponse({ error: "DEEPGRAM_API_KEY is not configured" }, 503);
  }
  const audioBase64 = String(body.audio_base64 ?? "");
  if (!audioBase64) {
    return jsonResponse({ error: "Missing audio_base64 payload" }, 400);
  }
  const mimeType = String(body.mime_type ?? "audio/wav").trim() || "audio/wav";
  const lang = String(body.language ?? "en").trim().toLowerCase() === "ar"
    ? "ar"
    : "en";
  const altLang = lang === "ar" ? "en" : "ar";
  const audioBytes = decodeBase64(audioBase64);

  const transcribeWith = async (
    model: string,
    languageParam: string,
  ): Promise<{ transcript: string; confidence: number; language: string } | null> => {
    const params = new URLSearchParams({
      model,
      smart_format: "true",
      punctuate: "true",
      language: languageParam,
    });

    const requestBody = new Blob([audioBytes.slice().buffer], { type: mimeType });
    const resp = await fetch(
      `https://api.deepgram.com/v1/listen?${params.toString()}`,
      {
        method: "POST",
        headers: {
          Authorization: `Token ${deepgramKey}`,
          "Content-Type": mimeType,
        },
        body: requestBody,
      },
    );
    if (!resp.ok) return null;
    const data = await resp.json();
    const alt = data?.results?.channels?.[0]?.alternatives?.[0];
    const transcript = String(alt?.transcript ?? "").trim();
    const confidence = Number(alt?.confidence ?? 0);
    return { transcript, confidence, language: languageParam };
  };

  let best =
    (await transcribeWith("nova-3", lang)) ??
    (await transcribeWith("nova-2", lang));

  if (!best || !best.transcript || best.confidence < 0.45) {
    const fallback =
      (await transcribeWith("nova-3", altLang)) ??
      (await transcribeWith("nova-2", altLang));
    if (
      fallback &&
      fallback.transcript &&
      (!best || !best.transcript || fallback.confidence > best.confidence)
    ) {
      best = fallback;
    }
  }

  return jsonResponse({
    mode: "deepgram_stt",
    transcript: best?.transcript ?? "",
    detected_language: best?.language ?? lang,
  });
}

async function handleTts(
  body: Record<string, unknown>,
  deepgramKey: string | undefined,
): Promise<Response> {
  if (!deepgramKey) {
    return jsonResponse({ error: "DEEPGRAM_API_KEY is not configured" }, 503);
  }
  const text = String(body.text ?? "").trim();
  if (!text) {
    return jsonResponse({ error: "Missing text for TTS" }, 400);
  }
  const clippedText = text.slice(0, 1500);
  const voiceModel = String(body.voice_model ?? "aura-2-thalia-en").trim();

  let resp = await fetch(
    `https://api.deepgram.com/v1/speak?model=${encodeURIComponent(voiceModel)}&encoding=mp3`,
    {
      method: "POST",
      headers: {
        Authorization: `Token ${deepgramKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ text: clippedText }),
    },
  );

  if (!resp.ok && voiceModel !== "aura-asteria-en") {
    resp = await fetch(
      "https://api.deepgram.com/v1/speak?model=aura-asteria-en&encoding=mp3",
      {
        method: "POST",
        headers: {
          Authorization: `Token ${deepgramKey}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ text: clippedText }),
      },
    );
  }

  if (!resp.ok) {
    const errText = await resp.text();
    return jsonResponse({ error: `Deepgram TTS failed (${resp.status}): ${errText}` }, 502);
  }

  const audioBuffer = new Uint8Array(await resp.arrayBuffer());
  return jsonResponse({
    mode: "deepgram_tts",
    audio_base64: encodeBase64(audioBuffer),
    content_type: "audio/mpeg",
  });
}

async function callGeminiChat(
  message: string,
  ctx: Record<string, unknown>,
  historyRaw: unknown,
  language: string,
  geminiKey: string,
): Promise<string | null> {
  const consumedKcal = Number(ctx.consumed_calories ?? 0);
  const targetKcal = Number(ctx.target_calories ?? 2000);
  const remainingKcal = Number(ctx.remaining_calories ?? (targetKcal - consumedKcal));
  const consumedProtein = Number(ctx.consumed_protein_g ?? 0);
  const targetProtein = Number(ctx.target_protein_g ?? 120);
  const remainingProtein = Number(ctx.remaining_protein_g ?? (targetProtein - consumedProtein));
  const waterLiters = Number(ctx.water_liters ?? 0);
  const waterTarget = Number(ctx.water_target_liters ?? 2.4);

  const systemPrompt =
    "You are SEHATI AI Coach, a warm, concise, practical nutrition & weight-management assistant inside the SEHATI app.\n" +
    `User's live daily balance: consumed ${consumedKcal}/${targetKcal} kcal (remaining: ${remainingKcal} kcal), ` +
    `protein ${consumedProtein}/${targetProtein}g (remaining: ${remainingProtein}g), ` +
    `hydration ${waterLiters.toFixed(1)}/${waterTarget.toFixed(1)} L.\n` +
    `Preferred UI language: ${language === "ar" ? "Arabic (Egyptian/Modern Standard Arabic)" : "English"}. ` +
    "Always reply in the same language the user used in their latest message (Arabic if Arabic script, otherwise English). " +
    "Keep answers focused, clear, actionable (2–4 short sentences or concise bullet points), and use their live numbers when relevant. " +
    "Never claim to be a doctor, never diagnose or prescribe clinical treatments; for medical symptoms or clinical conditions, advise consulting a physician or registered dietitian.";

  const contents: Array<{ role: string; parts: Array<{ text: string }> }> = [];
  if (Array.isArray(historyRaw)) {
    for (const item of historyRaw.slice(-8)) {
      if (item && typeof item === "object") {
        const rec = item as Record<string, unknown>;
        const t = String(rec.text ?? "").trim();
        if (!t) continue;
        const role = rec.role === "model" || rec.sender === "assistant" ? "model" : "user";
        contents.push({ role, parts: [{ text: t }] });
      }
    }
  }
  contents.push({ role: "user", parts: [{ text: message }] });

  const payload = {
    systemInstruction: { parts: [{ text: systemPrompt }] },
    contents,
    generationConfig: {
      temperature: 0.6,
      maxOutputTokens: 450,
    },
  };

  for (const modelName of [
    "gemini-3.5-flash-lite",
    "gemini-3-flash-preview",
    "gemini-flash-latest",
  ]) {
    const resp = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${modelName}:generateContent`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-goog-api-key": geminiKey,
        },
        body: JSON.stringify(payload),
      },
    );

    if (!resp.ok) {
      console.error(`Gemini ${modelName} status ${resp.status}:`, await resp.text());
      continue;
    }

    const data = await resp.json();
    const parts = data?.candidates?.[0]?.content?.parts;
    if (Array.isArray(parts)) {
      const text = parts
        .map((p: Record<string, unknown>) => String(p?.text ?? ""))
        .join("")
        .trim();
      if (text.length > 0) return text;
    }
  }
  return null;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonResponse({ error: "Missing Authorization header" }, 401);
    }

    const body = (await req.json().catch(() => ({}))) as Record<string, unknown>;
    const action = String(body.action ?? "chat").trim().toLowerCase();
    const deepgramKey = Deno.env.get("DEEPGRAM_API_KEY")?.trim();
    const geminiKey = Deno.env.get("GEMINI_API_KEY")?.trim();

    if (action === "stt") {
      return await handleStt(body, deepgramKey);
    }
    if (action === "tts") {
      return await handleTts(body, deepgramKey);
    }

    const message = String(body.message ?? "").trim();
    if (!message) {
      return jsonResponse({ error: "Missing message" }, 400);
    }

    const ctx = (body.context_snapshot ?? {}) as Record<string, unknown>;
    const hasArabicChars = /[\u0600-\u06FF]/.test(message);
    const language = hasArabicChars
      ? "ar"
      : String(body.language ?? "en").trim().toLowerCase();

    if (geminiKey) {
      const geminiReply = await callGeminiChat(
        message,
        ctx,
        body.history,
        language,
        geminiKey,
      );
      if (geminiReply) {
        return jsonResponse({
          mode: "gemini",
          reply: geminiReply,
        });
      }
    }

    const aiServiceUrl = Deno.env.get("AI_SERVICE_URL")?.trim();
    if (aiServiceUrl) {
      const upstream = await fetch(`${aiServiceUrl.replace(/\/$/, "")}/ai-coach`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body),
      });
      if (upstream.ok) {
        const result = await upstream.json();
        return jsonResponse(result);
      }
    }

    return jsonResponse({
      mode: "calibrated_fallback",
      reply: buildCalibratedFallback(message, ctx, language === "ar"),
    });
  } catch (err) {
    return jsonResponse({ error: String(err) }, 500);
  }
});
