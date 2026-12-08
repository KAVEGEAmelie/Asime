// Alerte « Nouvelle commande » aux téléphones de la boutique (cahier §10.3), même appli fermée.
// Appelée par le déclencheur de paniers_menu (supabase/009) avec { panier_id }.
//
// À déployer SANS vérification de jeton Supabase (la base l'appelle sans session).
// Pas besoin de secret partagé : le panier est relu dans la base avec la clé de service,
// seule une commande réelle de moins de 10 minutes déclenche une alerte, et une seule fois
// (notifie_le) ; un appel répété ou inventé ne fait donc rien.

//
// Tout est dans ce fichier : il peut être collé tel quel dans Supabase > Edge Functions > Deploy a new function.

import { createClient } from "npm:@supabase/supabase-js@2.49.4";

// ---------- Firebase Cloud Messaging (API HTTP v1) ----------
// Le compte de service Firebase (fichier JSON) est rangé dans le secret FIREBASE_COMPTE_SERVICE.

type CompteService = { project_id: string; client_email: string; private_key: string };

let jetonEnCache: { valeur: string; expire: number } | null = null;

function compteService(): CompteService {
  const brut = Deno.env.get("FIREBASE_COMPTE_SERVICE");
  if (!brut) throw new Error("Secret FIREBASE_COMPTE_SERVICE manquant");
  return JSON.parse(brut) as CompteService;
}

function base64url(donnees: Uint8Array | string): string {
  const octets = typeof donnees === "string" ? new TextEncoder().encode(donnees) : donnees;
  let binaire = "";
  for (const o of octets) binaire += String.fromCharCode(o);
  return btoa(binaire).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

async function cleSignature(pem: string): Promise<CryptoKey> {
  const corps = pem.replace(/-----[^-]+-----/g, "").replace(/\s+/g, "");
  const der = Uint8Array.from(atob(corps), (c) => c.charCodeAt(0));
  return await crypto.subtle.importKey("pkcs8", der, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"]);
}

/** Jeton d'accès Google (1 h), gardé en mémoire tant que la fonction reste chaude. */
async function jetonAcces(compte: CompteService): Promise<string> {
  const maintenant = Math.floor(Date.now() / 1000);
  if (jetonEnCache && jetonEnCache.expire > maintenant + 60) return jetonEnCache.valeur;

  const entete = base64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const contenu = base64url(JSON.stringify({
    iss: compte.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: maintenant,
    exp: maintenant + 3600,
  }));
  const aSigner = `${entete}.${contenu}`;
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", await cleSignature(compte.private_key), new TextEncoder().encode(aSigner));
  const assertion = `${aSigner}.${base64url(new Uint8Array(signature))}`;

  const reponse = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }),
  });
  const json = await reponse.json();
  if (!reponse.ok) throw new Error(`Jeton Google refusé : ${reponse.status} ${JSON.stringify(json).slice(0, 300)}`);
  jetonEnCache = { valeur: json.access_token, expire: maintenant + Number(json.expires_in ?? 3600) };
  return jetonEnCache.valeur;
}

type Alerte = { titre: string; texte: string; donnees: Record<string, string>; regroupement: string };

/**
 * Envoie l'alerte à un téléphone, désigné par son identifiant d'installation Firebase (FID),
 * que l'appli reçoit par register()/onRegistered (push.dart).
 * Renvoie « perime » si l'identifiant n'est plus valable (appli désinstallée…).
 */
async function envoyer(compte: CompteService, fid: string, alerte: Alerte): Promise<"ok" | "perime" | "erreur"> {
  const reponse = await fetch(`https://fcm.googleapis.com/v1/projects/${compte.project_id}/messages:send`, {
    method: "POST",
    headers: { Authorization: `Bearer ${await jetonAcces(compte)}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      message: {
        fid,
        notification: { title: alerte.titre, body: alerte.texte },
        data: alerte.donnees,
        android: {
          priority: "high",
          notification: {
            // Mêmes valeurs que dans l'appli (notifications.dart) et AndroidManifest.xml.
            channel_id: "asime_commandes",
            icon: "ic_notification",
            color: "#A3195B",
            tag: alerte.regroupement,
          },
        },
        apns: { payload: { aps: { sound: "default" } } },
      },
    }),
  });
  if (reponse.ok) return "ok";
  const erreur = await reponse.text();
  // 404 / UNREGISTERED : téléphone qui n'est plus inscrit. Les autres erreurs sont seulement notées,
  // pour ne jamais effacer un téléphone valable à cause d'une panne passagère.
  if (reponse.status === 404 || erreur.includes("UNREGISTERED")) {
    return "perime";
  }
  console.error(`FCM ${reponse.status} : ${erreur.slice(0, 300)}`);
  return "erreur";
}

// ---------- Alerte ----------

function json(corps: unknown, statut = 200): Response {
  return new Response(JSON.stringify(corps), { status: statut, headers: { "Content-Type": "application/json" } });
}

/** 37500 → « 37 500 F », comme dans l'appli (format.dart). */
function fcfa(montant: number): string {
  return `${String(montant).replace(/\B(?=(\d{3})+(?!\d))/g, " ")} F`;
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ erreur: "methode" }, 405);
  const { panier_id: panierId } = await req.json().catch(() => ({}));
  if (typeof panierId !== "string" || !UUID.test(panierId)) return json({ erreur: "panier" }, 400);

  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
    auth: { persistSession: false },
  });

  // Marqué « notifié » en une seule requête : deux appels simultanés ne peuvent pas alerter deux fois.
  const ilYa10Minutes = new Date(Date.now() - 10 * 60 * 1000).toISOString();
  const { data: panier, error } = await db.from("paniers_menu")
    .update({ notifie_le: new Date().toISOString() })
    .eq("id", panierId)
    .is("notifie_le", null)
    .gte("created_at", ilYa10Minutes)
    .select("id, boutique_id, numero, prenom, total")
    .maybeSingle();
  if (error) {
    console.error(`Panier ${panierId} : ${error.message}`);
    return json({ erreur: "base" }, 500);
  }
  if (!panier) return json({ ignore: true });

  const { data: appareils } = await db.from("appareils").select("jeton").eq("boutique_id", panier.boutique_id);
  if (!appareils?.length) return json({ envoyes: 0 });

  const compte = compteService();
  const alerte = {
    titre: "Nouvelle commande",
    texte: `Nouvelle commande de ${panier.prenom} · ${fcfa(panier.total)}`,
    donnees: { type: "commande", panier_id: panier.id, numero: panier.numero },
    regroupement: `commande-${panier.numero}`,
  };

  let envoyes = 0;
  const perimes: string[] = [];
  for (const { jeton } of appareils) {
    const resultat = await envoyer(compte, jeton, alerte);
    if (resultat === "ok") envoyes++;
    if (resultat === "perime") perimes.push(jeton);
  }
  if (perimes.length) await db.from("appareils").delete().in("jeton", perimes);

  return json({ envoyes, perimes: perimes.length });
});
