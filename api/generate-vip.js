import crypto from "crypto";
import admin from "firebase-admin";

function initFirebaseAdmin() {
  if (admin.apps.length) return admin.app();

  // Option A : JSON complet dans une variable d'env (recommandé sur Vercel)
  if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
    const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
    return admin.initializeApp({
      credential: admin.credential.cert(serviceAccount),
    });
  }

  // Option B : 3 variables séparées
  const projectId = process.env.FIREBASE_PROJECT_ID;
  const clientEmail = process.env.FIREBASE_CLIENT_EMAIL;
  const privateKey = process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, "\n");

  if (!projectId || !clientEmail || !privateKey) {
    throw new Error("Variables Firebase Admin manquantes sur Vercel");
  }

  return admin.initializeApp({
    credential: admin.credential.cert({ projectId, clientEmail, privateKey }),
  });
}

function generateCode(prefix = "FIESTA") {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  const bytes = crypto.randomBytes(6);
  let part = "";
  for (let i = 0; i < bytes.length; i++) {
    part += alphabet[bytes[i] % alphabet.length];
  }
  return `${prefix}-${part.slice(0, 3)}-${part.slice(3)}`;
}

function getDiscordWebhook({ days, maxUses }) {
  const uses = Number(maxUses) || 1;
  if (uses > 1 && process.env.DISCORD_WEBHOOK_VIP_MULTI) {
    return { bucket: "MULTI", url: process.env.DISCORD_WEBHOOK_VIP_MULTI };
  }

  const byDays = {
    1: ["J1", process.env.DISCORD_WEBHOOK_VIP_J1],
    2: ["J2", process.env.DISCORD_WEBHOOK_VIP_J2],
    3: ["J3", process.env.DISCORD_WEBHOOK_VIP_J3],
    7: ["J7", process.env.DISCORD_WEBHOOK_VIP_J7],
    30: ["J30", process.env.DISCORD_WEBHOOK_VIP_J30],
    365: ["J365", process.env.DISCORD_WEBHOOK_VIP_J365],
  };

  const match = byDays[Number(days)];
  if (match?.[1]) {
    return { bucket: match[0], url: match[1] };
  }

  if (process.env.DISCORD_VIP_LOGS_WEBHOOK) {
    return { bucket: `J${Number(days) || 0}`, url: process.env.DISCORD_WEBHOOK_VIP_LOGS_WEBHOOK };
  }

  return null;
}

async function sendDiscordGeneratedCode({ code, days, seconds, maxUses, prefix }) {
  const target = getDiscordWebhook({ days, maxUses });
  if (!target?.url) return;

  const uses = Number(maxUses) || 1;
  const durationLabel =
    Number(seconds) > 0
      ? `${Number(seconds)}s (test)`
      : Number(days) <= 0
        ? "À vie"
        : `${Number(days)}j`;

  const suffix = uses > 1 ? ` *(max ${uses} usages)*` : "";
  const content = `🆕 **Nouveau code VIP (${target.bucket} · ${durationLabel} · ${prefix}) :** \`${code}\`${suffix}`;

  await fetch(target.url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ content }),
  }).catch(() => {});
}

export default async function handler(req, res) {
  if (req.method !== "POST") {
    return res.status(405).json({ error: "Method not allowed" });
  }

  const adminKey = req.headers["x-admin-key"];
  if (!process.env.VIP_ADMIN_KEY || adminKey !== process.env.VIP_ADMIN_KEY) {
    return res.status(401).json({ error: "Non autorisé" });
  }

  try {
    initFirebaseAdmin();
    const db = admin.firestore();

    const {
      days = 30,
      seconds = 0,
      maxUses = 1,
      prefix = "FIESTA",
    } = req.body ?? {};

    const cleanPrefix = String(prefix).trim().toUpperCase() || "FIESTA";
    const numDays = Number(days) || 0;
    const numSeconds = Number(seconds) || 0;
    const numMaxUses = Number(maxUses) || 1;

    for (let attempt = 0; attempt < 5; attempt++) {
      const code = generateCode(cleanPrefix);
      const ref = db.collection("vip_codes").doc(code);

      try {
        await db.runTransaction(async (tx) => {
          const snap = await tx.get(ref);
          if (snap.exists) {
            throw new Error("COLLISION");
          }
          tx.set(ref, {
            code,
            active: true,
            days: numDays,
            seconds: numSeconds,
            maxUses: numMaxUses,
            usedCount: 0,
            redeemedBy: [],
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        });

        await sendDiscordGeneratedCode({
          code,
          days: numDays,
          seconds: numSeconds,
          maxUses: numMaxUses,
          prefix: cleanPrefix,
        });

        return res.status(200).json({ code });
      } catch (err) {
        if (err?.message !== "COLLISION") {
          throw err;
        }
      }
    }

    return res.status(500).json({ error: "Impossible de générer un code unique" });
  } catch (err) {
    return res.status(500).json({
      error: "Erreur Firestore",
      detail: err?.message || "unknown",
    });
  }
}