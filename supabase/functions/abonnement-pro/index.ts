// Paiement de l'offre Pro depuis l'appli (cahier §10.4).
//   { action: "payer", duree_mois: 1 | 3 | 12 } → { paiement_id, url } : page de paiement FedaPay
//   { action: "verifier", paiement_id }         → { statut, fin }       : état après le retour
// La vendeuse doit être connectée : le prix et la boutique sont lus par le serveur, jamais reçus de l'appli.

import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import { lireTransaction } from "../_partage/fedapay.ts";
import { fedapay, json, mode, type Paiement, serviceSupabase, synchroniserPaiement } from "../_partage/paiements.ts";

const PAIEMENTS_PAR_HEURE = 10;

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ erreur: "methode" }, 405);

  // Qui appelle ? (jeton de connexion de la vendeuse)
  const jeton = req.headers.get("Authorization") ?? "";
  const utilisatrice = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: jeton } },
    auth: { persistSession: false },
  });
  const { data: { user } } = await utilisatrice.auth.getUser();
  if (!user) return json({ erreur: "non_connectee" }, 401);

  const db = serviceSupabase();
  const { data: boutique } = await db.from("boutiques").select("id, nom").eq("owner_id", user.id).maybeSingle();
  if (!boutique) return json({ erreur: "sans_boutique" }, 403);

  const corps = await req.json().catch(() => ({}));

  try {
    if (corps.action === "payer") {
      const { data: tarif } = await db.from("tarifs_pro").select("duree_mois, montant")
        .eq("duree_mois", Number(corps.duree_mois)).eq("actif", true).maybeSingle();
      if (!tarif) return json({ erreur: "duree_invalide" }, 400);

      const depuis = new Date(Date.now() - 3600_000).toISOString();
      const { count } = await db.from("paiements_abonnement").select("id", { count: "exact", head: true })
        .eq("boutique_id", boutique.id).gte("created_at", depuis);
      if ((count ?? 0) >= PAIEMENTS_PAR_HEURE) return json({ erreur: "trop_de_paiements" }, 429);

      const { data: paiement, error } = await db.from("paiements_abonnement")
        .insert({ boutique_id: boutique.id, duree_mois: tarif.duree_mois, montant: tarif.montant, mode })
        .select("id").single();
      if (error) throw error;

      const retour = Deno.env.get("ASIME_URL_RETOUR") ?? "https://asime-mocha.vercel.app/paiement-termine";
      const transaction = lireTransaction(await fedapay("/transactions", {
        method: "POST",
        body: JSON.stringify({
          description: `Asime Pro · ${tarif.duree_mois} mois · ${boutique.nom}`.slice(0, 120),
          amount: tarif.montant,
          currency: { iso: "XOF" },
          callback_url: retour,
          custom_metadata: { paiement_id: paiement.id, boutique_id: boutique.id },
        }),
      }));
      await db.from("paiements_abonnement").update({ fedapay_id: transaction.id }).eq("id", paiement.id);

      const lien = await fedapay(`/transactions/${transaction.id}/token`, { method: "POST" });
      return json({ paiement_id: paiement.id, url: lien.url });
    }

    if (corps.action === "verifier") {
      const { data: p } = await db.from("paiements_abonnement")
        .select("id, boutique_id, montant, mode, fedapay_id, statut")
        .eq("id", String(corps.paiement_id)).eq("boutique_id", boutique.id).maybeSingle();
      if (!p) return json({ erreur: "paiement_inconnu" }, 404);
      return json(await synchroniserPaiement(db, p as Paiement));
    }

    return json({ erreur: "action_inconnue" }, 400);
  } catch (e) {
    console.error(e);
    return json({ erreur: "fedapay_indisponible" }, 502);
  }
});
