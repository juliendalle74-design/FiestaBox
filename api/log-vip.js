export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const webhookUrl = process.env.DISCORD_VIP_LOGS_WEBHOOK;
  if (!webhookUrl) {
    return res.status(500).json({ error: 'Webhook not configured' });
  }

  // Vérification basique de présence du Bearer token Firebase Auth envoyé par Flutter
  const authHeader = req.headers.authorization || '';
  if (!authHeader.startsWith('Bearer ') || authHeader.length < 20) {
    return res.status(401).json({ error: 'Unauthorized' });
  }

  try {
    const body = typeof req.body === 'string' ? JSON.parse(req.body) : (req.body || {});
    const { title, description, color = 0x1ec45c } = body;

    if (!title || !description) {
      return res.status(400).json({ error: 'Missing title or description' });
    }

    const discordRes = await fetch(webhookUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        embeds: [
          {
            title: String(title).slice(0, 256),
            description: String(description).slice(0, 4000),
            color: Number(color) || 0x1ec45c,
            timestamp: new Date().toISOString(),
          },
        ],
      }),
    });

    if (!discordRes.ok) {
      return res.status(502).json({ error: 'Discord webhook rejected' });
    }

    return res.status(200).json({ ok: true });
  } catch (err) {
    return res.status(500).json({ error: 'Failed to send log' });
  }
}