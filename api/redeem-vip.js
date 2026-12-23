import admin from 'firebase-admin';

function getAdminApp() {
  if (admin.apps.length > 0) return admin.app();

  const rawJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  if (!rawJson) {
    throw new Error('Missing FIREBASE_SERVICE_ACCOUNT_JSON');
  }

  const serviceAccount = JSON.parse(rawJson);
  return admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });
}

async function sendDiscordLog({ title, description, color = 0x1ec45c }) {
  const webhookUrl = process.env.DISCORD_VIP_LOGS_WEBHOOK;
  if (!webhookUrl) return;

  await fetch(webhookUrl, {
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
  }).catch(() => {});
}

export default async function handler(req, res) {
  if (req.method === 'OPTIONS') {
    res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    return res.status(204).end();
  }

  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const authHeader = req.headers.authorization || '';
  if (!authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing bearer token' });
  }

  const idToken = authHeader.slice('Bearer '.length).trim();

  try {
    const app = getAdminApp();
    const auth = admin.auth(app);
    const db = admin.firestore(app);

    const decoded = await auth.verifyIdToken(idToken);
    if (!decoded.email_verified) {
      return res.status(403).json({ error: 'Email not verified' });
    }

    const body = typeof req.body === 'string' ? JSON.parse(req.body) : (req.body || {});
    const code = String(body.code || '').trim().toUpperCase();
    if (!code) {
      return res.status(400).json({ error: 'Missing code' });
    }

    const codeRef = db.collection('vip_codes').doc(code);
    const userRef = db.collection('users').doc(decoded.uid);

    const result = await db.runTransaction(async (tx) => {
      const codeSnap = await tx.get(codeRef);
      if (!codeSnap.exists) {
        return { status: 404, error: 'Code VIP introuvable.' };
      }

      const data = codeSnap.data() || {};
      if (data.used === true) {
        return { status: 409, error: 'Ce code VIP a déjà été utilisé.' };
      }

      const days = typeof data.days === 'number' ? Math.trunc(data.days) : 0;
      const seconds = typeof data.seconds === 'number' ? Math.trunc(data.seconds) : 0;

      let expiryMs = 0;
      if (seconds > 0) {
        expiryMs = Date.now() + seconds * 1000;
      } else if (days > 0) {
        expiryMs = Date.now() + days * 24 * 60 * 60 * 1000;
      }

      tx.update(codeRef, {
        used: true,
        usedAt: admin.firestore.FieldValue.serverTimestamp(),
        usedBy: decoded.uid,
      });

      tx.set(
        userRef,
        {
          isVip: true,
          vipExpiryMs: expiryMs,
          email: decoded.email || null,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true }
      );

      return { status: 200, days, seconds, expiryMs };
    });

    if (result.status !== 200) {
      return res.status(result.status).json({ error: result.error });
    }

    const durationLabel =
      result.seconds > 0
        ? `${result.seconds} s (test)`
        : result.days <= 0
          ? 'À vie'
          : `${result.days} jour${result.days > 1 ? 's' : ''}`;

    await sendDiscordLog({
      title: '🔑 Code VIP activé',
      description:
        `Code : \`${code}\`\n` +
        `Durée : **${durationLabel}**\n` +
        `Utilisateur : \`${decoded.email || decoded.uid}\``,
    });

    return res.status(200).json({
      ok: true,
      days: result.days,
      seconds: result.seconds,
      expiryMs: result.expiryMs,
    });
  } catch (err) {
    return res.status(500).json({ error: 'Redeem failed' });
  }
}