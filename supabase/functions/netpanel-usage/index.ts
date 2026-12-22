// Afterryu Control: authenticated usage-event endpoint.
// Records quota usage only for an administrator's own service records.
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function getPublishableKey(): string | null {
  const keysJson = Deno.env.get("SUPABASE_PUBLISHABLE_KEYS");
  if (keysJson) {
    try {
      const keys = JSON.parse(keysJson);
      if (typeof keys?.default === "string") return keys.default;
    } catch { /* use legacy anon key if available */ }
  }
  return Deno.env.get("SUPABASE_ANON_KEY") ?? null;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") {
    return Response.json({ error: "Method not allowed" }, { status: 405, headers: corsHeaders });
  }
  const url = Deno.env.get("SUPABASE_URL");
  const publishableKey = getPublishableKey();
  const authorization = req.headers.get("Authorization");
  if (!url || !publishableKey || !authorization?.startsWith("Bearer ")) {
    return Response.json({ error: "Missing service configuration or user session" }, {
      status: 401, headers: corsHeaders,
    });
  }
  let payload: { customer_id?: string; amount_gb?: number; source?: string };
  try { payload = await req.json(); }
  catch {
    return Response.json({ error: "Invalid JSON body" }, { status: 400, headers: corsHeaders });
  }
  const customerId = payload.customer_id;
  const amountGb = payload.amount_gb;
  const source = payload.source ?? "manual";
  if (
    typeof customerId !== "string" ||
    !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(customerId) ||
    typeof amountGb !== "number" || !Number.isFinite(amountGb) || amountGb <= 0 ||
    !["manual", "authorized_server_api", "import"].includes(source)
  ) {
    return Response.json({ error: "Invalid customer, amount, or source" }, {
      status: 400, headers: corsHeaders,
    });
  }
  const headers = {
    apikey: publishableKey,
    Authorization: authorization,
    "Content-Type": "application/json",
  };
  const userResponse = await fetch(`${url}/auth/v1/user`, { headers });
  if (!userResponse.ok) {
    return Response.json({ error: "Unauthenticated" }, { status: 401, headers: corsHeaders });
  }
  const user = await userResponse.json();
  if (!user?.id) {
    return Response.json({ error: "Unauthenticated" }, { status: 401, headers: corsHeaders });
  }
  const insertResponse = await fetch(`${url}/rest/v1/netpanel_usage_events`, {
    method: "POST",
    headers: { ...headers, Prefer: "return=representation" },
    body: JSON.stringify({
      customer_id: customerId, recorded_by: user.id, amount_gb: amountGb, source,
    }),
  });
  const result = await insertResponse.text();
  if (!insertResponse.ok) {
    return new Response(result || JSON.stringify({ error: "Usage event rejected" }), {
      status: insertResponse.status,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
  return new Response(result, {
    status: 201, headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
});
