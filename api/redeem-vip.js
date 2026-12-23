export default function handler(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  if (req.method === 'OPTIONS') return res.status(200).end();

  const code = String(req.query.code || '').trim().toUpperCase();
  if (!code) {
    return res.status(400).json({ ok: false, error: 'Code manquant.' });
  }

  const rawCodes = process.env.VIP_CODES || '';
  const validCodes = rawCodes
    .split(',')
    .map((c) => c.trim().toUpperCase())
    .filter(Boolean);

  if (validCodes.includes(code)) {
    return res.status(200).json({ ok: true });
  }

  return res.status(403).json({ ok: false, error: 'Code VIP invalide.' });
}