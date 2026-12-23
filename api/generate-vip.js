import crypto from "crypto";
import admin from "firebase-admin";

// Initialise firebase-admin selon ta config existante dans /api/redeem-vip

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

  const {
    days = 30,
    seconds = 0,
    maxUses = 1,
    prefix = "FIESTA",
  } = req.body ?? {};

  const db = admin.firestore();

  for (let attempt = 0; attempt < 5; attempt++) {
    const code = generateCode(prefix);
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
        return res.status(500).json({ error: "Erreur Firestore" });
      }
    }
  }

  return res.status(500).json({ error: "Impossible de générer un code unique" });
}