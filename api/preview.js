export default async function handler(req, res) {
  // Autorise Chrome local, Vercel et l'app mobile
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');

  if (req.method === 'OPTIONS') {
    return res.status(200).end();
  }

  const q = (req.query.q || '').toString().trim();
  if (!q) {
    return res.status(400).json({ previewUrl: null, error: 'Missing q' });
  }

  const cleanQuery = q.replace(/[’‘]/g, "'");

  // 1. Deezer API en priorité (MP3 tout frais, zéro expiration)
  try {
    const deezerUrl = `https://api.deezer.com/search?q=${encodeURIComponent(cleanQuery)}&limit=1`;
    const deezerRes = await fetch(deezerUrl);
    if (deezerRes.ok) {
      const data = await deezerRes.json();
      const first = (data.data || [])[0];
      if (first && first.preview) {
        return res.status(200).json({ previewUrl: first.preview, source: 'deezer' });
      }
    }
  } catch (e) {
    console.error('Deezer error:', e);
  }

  // 2. Fallback iTunes Search API (store FR)
  try {
    const itunesUrl = `https://itunes.apple.com/search?term=${encodeURIComponent(cleanQuery)}&country=FR&media=music&entity=song&limit=3`;
    const itunesRes = await fetch(itunesUrl);
    if (itunesRes.ok) {
      const data = await itunesRes.json();
      const firstWithPreview = (data.results || []).find((r) => r.previewUrl);
      if (firstWithPreview) {
        return res.status(200).json({ previewUrl: firstWithPreview.previewUrl, source: 'itunes' });
      }
    }
  } catch (e) {
    console.error('iTunes error:', e);
  }

  return res.status(200).json({ previewUrl: null });
}