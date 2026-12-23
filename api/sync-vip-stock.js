import { getFirestore } from 'firebase-admin/firestore';
import { initializeApp, getApps, cert } from 'firebase-admin/app';

function getAdminDb() {
  if (!getApps().length) {
    let raw = (process.env.FIREBASE_SERVICE_ACCOUNT_JSON || '').trim();
    if ((raw.startsWith("'") && raw.endsWith("'")) || (raw.startsWith('"') && raw.endsWith('"'))) {
      raw = raw.slice(1, -1);
    }
    const sa = JSON.parse(raw);
    if (typeof sa.private_key === 'string') sa.private_key = sa.private_key.replace(/\\n/g, '\n');
    initializeApp({ credential: cert(sa) });
  }
  return getFirestore();
}

const WEBHOOK_BY_KEY = {
  j1: process.env.DISCORD_WEBHOOK_VIP_J1,
  j2: process.env.DISCORD_WEBHOOK_VIP_J2,
  j3: process.env.DISCORD_WEBHOOK_VIP_J3,
  j7: process.env.DISCORD_WEBHOOK_VIP_J7,
  j30: process.env.DISCORD_WEBHOOK_VIP_J30,
  j365: process.env.DISCORD_WEBHOOK_VIP_J365,
  multi: process.env.DISCORD_WEBHOOK_VIP_MULTI,
};

function getBucketKey(data) {
  const maxUses = Number(data.maxUses || 1);
  if (data.multiUse === true || maxUses > 1) return 'multi';
  const days = Number(data.days || 0);
  if (days === 1) return 'j1';
  if (days === 2) return 'j2';
  if (days === 3) return 'j3';
  if (days === 7) return 'j7';
  if (days === 30) return 'j30';
  if (days === 365) return 'j365';
  return null;
}

async function postDiscord(url, content) {
  if (!url) return;
  await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ content }),
  });
}

export default async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Method not allowed' });

  const adminKey = req.headers['x-admin-key'];
  if (!process.env.VIP_ADMIN_KEY || adminKey !== process.env.VIP_ADMIN_KEY) {
    return res.status(401).json({ error: 'Non autorisé' });
  }

  try {
    const db = getAdminDb();
    const snap = await db.collection('vip_codes').where('active', '==', true).get();

    const buckets = { j1: [], j2: [], j3: [], j7: [], j30: [], j365: [], multi: [] };

    snap.forEach((doc) => {
      const d = doc.data() || {};
      const maxUses = Number(d.maxUses || 1);
      const usedCount = Number(d.usedCount || 0);
      const isConsumed = d.used === true || usedCount >= maxUses;
      if (isConsumed) return;

      const bucket = getBucketKey(d);
      if (!bucket) return;

      const cleanCode = String(d.code || doc.id).replace(/^"+|"+$/g, '');
      buckets[bucket].push(
        maxUses > 1 ? `\`${cleanCode}\` (${usedCount}/${maxUses})` : `\`${cleanCode}\``
      );
    });

    for (const [key, codes] of Object.entries(buckets)) {
      const url = WEBHOOK_BY_KEY[key];
      if (!url) continue;

      const text = codes.length
        ? `**Stock VIP disponible (${key.toUpperCase()}) — ${codes.length} code(s) :**\n${codes.join('\n')}`
        : `**Stock VIP disponible (${key.toUpperCase()}) :** aucun code libre.`;

      for (let i = 0; i < text.length; i += 1900) {
        await postDiscord(url, text.slice(i, i + 1900));
      }
    }

    return res.status(200).json({
      ok: true,
      counts: Object.fromEntries(Object.entries(buckets).map(([k, v]) => [k, v.length])),
    });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Erreur sync stock Discord' });
  }
}
