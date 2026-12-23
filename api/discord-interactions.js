import crypto from "crypto";

function getRawBody(req) {
  return new Promise((resolve, reject) => {
    if (typeof req.rawBody === "string" || Buffer.isBuffer(req.rawBody)) {
      return resolve(Buffer.from(req.rawBody));
    }
    const chunks = [];
    req.on("data", (c) => chunks.push(c));
    req.on("end", () => resolve(Buffer.concat(chunks)));
    req.on("error", reject);
  });
}

function verifyDiscordSignature(rawBody, signature, timestamp, publicKeyHex) {
  if (!signature || !timestamp || !publicKeyHex) return false;
  try {
    const spkiPrefix = Buffer.from("302a300506032b6570032100", "hex");
    const key = crypto.createPublicKey({
      key: Buffer.concat([spkiPrefix, Buffer.from(publicKeyHex, "hex")]),
      format: "der",
      type: "spki",
    });
    const msg = Buffer.concat([Buffer.from(timestamp), rawBody]);
    return crypto.verify(null, msg, key, Buffer.from(signature, "hex"));
  } catch {
    return false;
  }
}

export default async function handler(req, res) {
  if (req.method !== "POST") return res.status(405).end();

  const rawBody = await getRawBody(req);
  const sig = req.headers["x-signature-ed25519"];
  const ts = req.headers["x-signature-timestamp"];

  if (!verifyDiscordSignature(rawBody, sig, ts, process.env.DISCORD_PUBLIC_KEY)) {
    return res.status(401).send("Invalid signature");
  }

  const interaction = JSON.parse(rawBody.toString("utf8"));

  if (interaction.type === 1) {
    return res.status(200).json({ type: 1 });
  }

  if (interaction.type === 2 && interaction.data?.name === "vip-gen") {
    const callerId = interaction.member?.user?.id || interaction.user?.id;
    const allowedIds = (process.env.DISCORD_ADMIN_USER_ID || "")
      .split(",")
      .map((s) => s.trim())
      .filter(Boolean);

    if (!allowedIds.includes(String(callerId))) {
      return res.status(200).json({
        type: 4,
        data: { content: "Commande reservee a l'admin.", flags: 64 },
      });
    }

    const opts = Object.fromEntries(
      (interaction.data.options || []).map((o) => [o.name, o.value])
    );

    const days = Number(opts.jours ?? 1);
    const maxUses = Number(opts.max_uses ?? 1);
    const count = Math.min(Math.max(Number(opts.quantite ?? 1), 1), 10);
    const prefix = String(opts.prefix ?? `J${days}`).toUpperCase();

    const baseUrl = process.env.VERCEL_PROJECT_PRODUCTION_URL
      ? `https://${process.env.VERCEL_PROJECT_PRODUCTION_URL}`
      : "https://fiesta-box.vercel.app";

    const codes = [];
    for (let i = 0; i < count; i++) {
      const r = await fetch(`${baseUrl}/api/generate-vip`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-admin-key": process.env.VIP_ADMIN_KEY,
        },
        body: JSON.stringify({ days, maxUses, prefix }),
      });
      const json = await r.json().catch(() => ({}));
      if (r.ok && json.code) codes.push(json.code);
    }

    const msg = codes.length
      ? `**${codes.length} code(s) genere(s)** (${days}j, max ${maxUses}) :\n${codes.map((c) => `\`${c}\``).join("\n")}`
      : "Echec de generation (verifie VIP_ADMIN_KEY ou les logs Vercel).";

    return res.status(200).json({
      type: 4,
      data: { content: msg, flags: 64 },
    });
  }

  return res.status(200).json({ type: 4, data: { content: "Commande inconnue.", flags: 64 } });
}