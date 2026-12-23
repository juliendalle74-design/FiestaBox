let adminAppMod;
let adminAuthMod;
let adminFirestoreMod;

async function getAdminModules() {
  if (!adminAppMod) {
    [adminAppMod, adminAuthMod, adminFirestoreMod] = await Promise.all([
      import('firebase-admin/app'),
      import('firebase-admin/auth'),
      import('firebase-admin/firestore'),
    ]);
  }
  return {
    appMod: adminAppMod,
    authMod: adminAuthMod,
    firestoreMod: adminFirestoreMod,
  };
}

async function getAdminApp() {
  const { appMod } = await getAdminModules();
  if (appMod.getApps().length > 0) return appMod.getApp();

  let rawJson = (process.env.FIREBASE_SERVICE_ACCOUNT_JSON || '').trim();
  if (!rawJson) {
    throw new Error('Missing FIREBASE_SERVICE_ACCOUNT_JSON');
  }

  if (
    (rawJson.startsWith("'") && rawJson.endsWith("'")) ||
    (rawJson.startsWith('"') && rawJson.endsWith('"'))
  ) {
    rawJson = rawJson.slice(1, -1);
  }

  const serviceAccount = JSON.parse(rawJson);
  if (typeof serviceAccount.private_key === 'string') {
    serviceAccount.private_key = serviceAccount.private_key.replace(/\\n/g, '\n');
  }

  return appMod.initializeApp({
    credential: appMod.cert(serviceAccount),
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

function toMillis(value) {
  if (!value) return 0;
  if (typeof value === 'number') return value;
  if (typeof value.toMillis === 'function') return value.toMillis();
  const parsed = Date.parse(String(value));
  return Number.isNaN(parsed) ? 0 : parsed;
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
    const { authMod, firestoreMod } = await getAdminModules();
    const app = await getAdminApp();
    const auth = authMod.getAuth(app);
    const db = firestoreMod.getFirestore(app);
    const { FieldValue } = firestoreMod;

    const decoded = await auth.verifyIdToken(idToken);
    if (!decoded.email_verified) {
      return res.status(403).json({ error: 'Email not verified' });
    }

    const body = typeof req.body === 'string' ? JSON.parse(req.body) : (req.body || {});
    const code = String(body.code || '')
      .trim()
      .replace(/^"+|"+$/g, '')
      .toUpperCase();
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

      if (data.active === false) {
        return { status: 410, error: 'Ce code VIP est désactivé.' };
      }

      const expiresAtMs = toMillis(data.expiresAt);
      if (expiresAtMs > 0 && Date.now() > expiresAtMs) {
        return { status: 410, error: 'Ce code VIP a expiré.' };
      }

      const maxUses = typeof data.maxUses === 'number' && data.maxUses > 0 ? Math.trunc(data.maxUses) : 1;
      const usedCount = typeof data.usedCount === 'number' && data.usedCount >= 0 ? Math.trunc(data.usedCount) : 0;
      const isMultiUse = data.multiUse === true || maxUses > 1;
      const redemptionRef = codeRef.collection('redemptions').doc(decoded.uid);

      if (isMultiUse) {
        const redemptionSnap = await tx.get(redemptionRef);
        if (redemptionSnap.exists) {
          return { status: 409, error: 'Tu as déjà utilisé ce code VIP.' };
        }
        if (usedCount >= maxUses || data.used === true) {
          return { status: 409, error: 'Ce code VIP a déjà atteint sa limite.' };
        }
      } else if (data.used === true || usedCount >= maxUses) {
        return { status: 409, error: 'Ce code VIP a déjà été utilisé.' };
      }

      const days = typeof data.days === 'number' ? Math.trunc(data.days) : 0;
      const seconds = typeof data.seconds === 'number' ? Math.trunc(data.seconds) : 0;

      // Cumule si l'utilisateur a déjà un VIP actif non expiré
      const userSnap = await tx.get(userRef);
      const userData = userSnap.exists ? (userSnap.data() || {}) : {};
      const currentExpiryMs =
        userData.isVip === true &&
        typeof userData.vipExpiryMs === 'number' &&
        userData.vipExpiryMs > Date.now()
          ? userData.vipExpiryMs
          : 0;
      const baseTimeMs = Math.max(Date.now(), currentExpiryMs);

      let expiryMs = 0;
      if (seconds > 0) {
        expiryMs = baseTimeMs + seconds * 1000;
      } else if (days > 0) {
        expiryMs = baseTimeMs + days * 24 * 60 * 60 * 1000;
      }

      const nextUsedCount = usedCount + 1;

      if (isMultiUse) {
        tx.set(redemptionRef, {
          uid: decoded.uid,
          email: decoded.email || null,
          redeemedAt: FieldValue.serverTimestamp(),
        });
        tx.set(
          codeRef,
          {
            usedCount: nextUsedCount,
            redemptionCount: FieldValue.increment(1),
            lastUsedAt: FieldValue.serverTimestamp(),
            lastUsedBy: decoded.uid,
            ...(nextUsedCount >= maxUses ? { used: true, usedAt: FieldValue.serverTimestamp() } : {}),
          },
          { merge: true }
        );
      } else {
        tx.update(codeRef, {
          used: true,
          usedCount: nextUsedCount,
          usedAt: FieldValue.serverTimestamp(),
          usedBy: decoded.uid,
        });
      }

      tx.set(
        userRef,
        {
          isVip: true,
          vipExpiryMs: expiryMs,
          email: decoded.email || null,
          updatedAt: FieldValue.serverTimestamp(),
        },
        { merge: true }
      );

      return { status: 200, days, seconds, expiryMs, isMultiUse };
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
        `Code : \`${code}\`${result.isMultiUse ? ' *(multi-comptes)*' : ''}\n` +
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
    console.error('redeem-vip 500:', err?.code || '', err?.stack || err?.message || err);
    return res.status(500).json({
      error: 'Une erreur est survenue, veuillez réessayer.',
    });
  }
}