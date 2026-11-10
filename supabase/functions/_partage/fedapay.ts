// FedaPay pour les fonctions serveur d'Asime (paiement de l'offre Pro, cahier §10.4).
// Aucune dépendance : fetch et WebCrypto, disponibles dans les fonctions Supabase.

export type Mode = "sandbox" | "live";

export function urlApi(mode: Mode): string {
  return mode === "live" ? "https://api.fedapay.com/v1" : "https://sandbox-api.fedapay.com/v1";
}

export type Transaction = { id: number; status: string; amount: number; reference?: string };

/** FedaPay renvoie la transaction sous « v1/transaction » (ou directement selon la version). */
export function lireTransaction(json: Record<string, unknown>): Transaction {
  const t = (json["v1/transaction"] ?? json["transaction"] ?? json) as Transaction;
  if (typeof t?.id !== "number") throw new Error("Réponse FedaPay inattendue");
  return t;
}

/** Une transaction payée : acceptée, ou déjà reversée sur le compte de la marchande. */
export function estPayee(t: Transaction): boolean {
  return t.status === "approved" || t.status === "transferred";
}

export function estEchouee(t: Transaction): "refuse" | "annule" | null {
  if (t.status === "declined") return "refuse";
  if (t.status === "canceled" || t.status === "refunded") return "annule";
  return null;
}

async function hmacHex(secret: string, message: string): Promise<string> {
  const cle = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign("HMAC", cle, new TextEncoder().encode(message));
  return [...new Uint8Array(signature)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

function egal(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let difference = 0;
  for (let i = 0; i < a.length; i++) difference |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return difference === 0;
}

/**
 * Vérifie l'en-tête X-FEDAPAY-SIGNATURE (« t=1700000000,s=abc… »), comme la bibliothèque
 * officielle : HMAC-SHA256 de « t.contenu » avec le secret du webhook, 5 minutes de tolérance.
 */
export async function signatureValide(
  contenu: string,
  entete: string | null,
  secret: string,
  maintenant = Math.floor(Date.now() / 1000),
  tolerance = 300,
): Promise<boolean> {
  if (!entete || !secret) return false;
  let horodatage = -1;
  const signatures: string[] = [];
  for (const morceau of entete.split(",")) {
    const [cle, valeur] = morceau.split("=");
    if (cle === "t") horodatage = parseInt(valeur, 10);
    if (cle === "s" && valeur) signatures.push(valeur);
  }
  if (horodatage < 0 || signatures.length === 0) return false;
  if (Math.abs(maintenant - horodatage) > tolerance) return false;
  const attendue = await hmacHex(secret, `${horodatage}.${contenu}`);
  return signatures.some((s) => egal(s, attendue));
}
