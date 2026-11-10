// Avis de FedaPay (webhook) : « transaction.approved », « declined », « canceled »…
// À déployer sans vérification de jeton Supabase (FedaPay n'en a pas) : la sécurité vient de
// la signature X-FEDAPAY-SIGNATURE, puis de la relecture de la transaction chez FedaPay.
// Le compte FedaPay peut recevoir d'autres paiements : les transactions inconnues sont ignorées.

import { signatureValide } from "../_partage/fedapay.ts";
import { json, mode, type Paiement, serviceSupabase, synchroniserPaiement } from "../_partage/paiements.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ erreur: "methode" }, 405);
  const contenu = await req.text();
  const valide = await signatureValide(
    contenu,
    req.headers.get("x-fedapay-signature"),
    Deno.env.get("FEDAPAY_SECRET_WEBHOOK") ?? "",
  );
  if (!valide) return json({ erreur: "signature" }, 400);

  const evenement = JSON.parse(contenu);
  const id = Number(evenement?.entity?.id);
  if (!String(evenement?.name ?? "").startsWith("transaction.") || !id) return json({ ignore: true });

  const db = serviceSupabase();
  const { data: p } = await db.from("paiements_abonnement")
    .select("id, boutique_id, montant, mode, fedapay_id, statut")
    .eq("fedapay_id", id).eq("mode", mode).maybeSingle();
  if (!p) return json({ ignore: true }); // paiement d'une autre activité sur le même compte

  try {
    return json(await synchroniserPaiement(db, p as Paiement));
  } catch (e) {
    console.error(e);
    return json({ erreur: "temporaire" }, 500); // FedaPay réessaiera
  }
});
