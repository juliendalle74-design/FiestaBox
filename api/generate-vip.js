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

    for (let attempt = 0; attempt < 5; attempt++) {
      const code = generateCode(String(prefix).toUpperCase());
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
            days: Number(days) || 0,
            seconds: Number(seconds) || 0,
            maxUses: Number(maxUses) || 1,
            usedCount: 0,
            redeemedBy: [],
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
          });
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