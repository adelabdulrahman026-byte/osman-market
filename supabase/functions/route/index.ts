// route — server-side proxy for routing and address lookups.
// The Geoapify key stays on the server; the app only receives results.
//
// POST /functions/v1/route   Authorization: Bearer <supabase user token>
//   { "action": "route",   "origin": [lat,lng], "destination": [lat,lng] }
//   { "action": "search",  "query": "شارع ...", "near": [lat,lng] }
//   { "action": "reverse", "point": [lat,lng] }

const KEY = Deno.env.get('GEOAPIFY_KEY') ?? '';

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });

const cache = new Map<string, { at: number; body: unknown }>();
const TTL_MS = 5 * 60 * 1000;

function pair(v: unknown): [number, number] | null {
  if (!Array.isArray(v) || v.length !== 2) return null;
  const lat = Number(v[0]);
  const lng = Number(v[1]);
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) return null;
  if (Math.abs(lat) > 90 || Math.abs(lng) > 180) return null;
  return [lat, lng];
}

function districtOf(p: Record<string, unknown>): string {
  for (const k of ['district', 'suburb', 'city_district', 'neighbourhood', 'quarter']) {
    const v = p?.[k];
    if (typeof v === 'string' && v.trim().length > 0) return v.trim();
  }
  return '';
}

async function route(origin: [number, number], destination: [number, number]) {
  const cacheKey = `r|${origin.join(',')}|${destination.join(',')}`;
  const hit = cache.get(cacheKey);
  if (hit && Date.now() - hit.at < TTL_MS) return json(hit.body);

  const url = new URL('https://api.geoapify.com/v1/routing');
  url.searchParams.set('waypoints', `${origin[0]},${origin[1]}|${destination[0]},${destination[1]}`);
  url.searchParams.set('mode', 'drive');
  url.searchParams.set('format', 'geojson');
  url.searchParams.set('details', 'instruction_details');
  url.searchParams.set('units', 'metric');
  url.searchParams.set('apiKey', KEY);

  let upstream: Response;
  try {
    upstream = await fetch(url, { headers: { Accept: 'application/json' } });
  } catch {
    return json({ error: 'routing_unreachable' }, 502);
  }
  if (upstream.status === 429) return json({ error: 'routing_quota' }, 503);
  if (!upstream.ok) return json({ error: 'routing_failed', status: upstream.status }, 502);

  const data = await upstream.json();
  const feature = data?.features?.[0];
  const props = feature?.properties;
  if (!props?.legs?.length) return json({ error: 'no_route' }, 404);

  let geometry: number[][] = feature?.geometry?.coordinates ?? [];
  if (feature?.geometry?.type === 'MultiLineString') geometry = geometry.flat();

  const steps: Record<string, unknown>[] = [];
  for (const leg of props.legs) {
    for (const s of leg.steps ?? []) {
      const ins = s.instruction ?? {};
      steps.push({
        type: ins.type ?? 'Straight',
        street: (ins.streets && ins.streets[0]) || '',
        distance_m: Math.round(s.distance ?? 0),
        time_s: Math.round(s.time ?? 0),
        from_index: s.from_index ?? 0,
        to_index: s.to_index ?? 0,
      });
    }
  }

  const out = {
    distance_m: Math.round(props.distance ?? 0),
    time_s: Math.round(props.time ?? 0),
    geometry,
    steps,
    attribution: 'Powered by Geoapify',
  };
  cache.set(cacheKey, { at: Date.now(), body: out });
  return json(out);
}

async function search(query: string, near: [number, number] | null) {
  const url = new URL('https://api.geoapify.com/v1/geocode/search');
  url.searchParams.set('text', query);
  url.searchParams.set('filter', 'countrycode:eg');
  url.searchParams.set('lang', 'ar');
  url.searchParams.set('limit', '5');
  url.searchParams.set('apiKey', KEY);
  if (near) url.searchParams.set('bias', `proximity:${near[1]},${near[0]}`);

  const upstream = await fetch(url, { headers: { Accept: 'application/json' } });
  if (upstream.status === 429) return json({ error: 'routing_quota' }, 503);
  if (!upstream.ok) return json({ error: 'search_failed', status: upstream.status }, 502);
  const data = await upstream.json();
  const results = (data?.features ?? []).map((f: Record<string, any>) => {
    const p = f.properties ?? {};
    return {
      formatted: p.formatted ?? '',
      district: districtOf(p),
      street: p.street ?? '',
      lat: f.geometry?.coordinates?.[1] ?? 0,
      lng: f.geometry?.coordinates?.[0] ?? 0,
    };
  });
  return json({ results });
}

async function reverse(point: [number, number]) {
  const url = new URL('https://api.geoapify.com/v1/geocode/reverse');
  url.searchParams.set('lat', String(point[0]));
  url.searchParams.set('lon', String(point[1]));
  url.searchParams.set('lang', 'ar');
  url.searchParams.set('limit', '1');
  url.searchParams.set('apiKey', KEY);

  const upstream = await fetch(url, { headers: { Accept: 'application/json' } });
  if (upstream.status === 429) return json({ error: 'routing_quota' }, 503);
  if (!upstream.ok) return json({ error: 'reverse_failed', status: upstream.status }, 502);
  const data = await upstream.json();
  const f = data?.features?.[0];
  const p = f?.properties ?? {};
  return json({
    formatted: p.formatted ?? '',
    district: districtOf(p),
    distance_m: Math.round(p.distance ?? 0),
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  if (!KEY) return json({ error: 'not_configured' }, 500);

  const auth = req.headers.get('Authorization') ?? '';
  if (!auth.toLowerCase().startsWith('bearer ')) return json({ error: 'unauthorized' }, 401);
  const userRes = await fetch(`${Deno.env.get('SUPABASE_URL')}/auth/v1/user`, {
    headers: { Authorization: auth, apikey: Deno.env.get('SUPABASE_ANON_KEY') ?? '' },
  });
  if (!userRes.ok) return json({ error: 'unauthorized' }, 401);

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }

  const action = String(body?.action ?? 'route');
  if (action === 'route') {
    const origin = pair(body?.origin);
    const destination = pair(body?.destination);
    if (!origin || !destination) return json({ error: 'bad_coordinates' }, 400);
    return await route(origin, destination);
  }
  if (action === 'search') {
    const query = String(body?.query ?? '').trim();
    if (query.length < 3) return json({ results: [] });
    return await search(query, pair(body?.near));
  }
  if (action === 'reverse') {
    const point = pair(body?.point);
    if (!point) return json({ error: 'bad_coordinates' }, 400);
    return await reverse(point);
  }
  return json({ error: 'unknown_action' }, 400);
});
