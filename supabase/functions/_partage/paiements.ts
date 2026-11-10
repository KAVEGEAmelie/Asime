// Vérification d'un paiement d'abonnement auprès de FedaPay, puis activation de Pro.
// Partagé par abonnement-pro (retour dans l'appli) et fedapay-webhook (avis de FedaPay).

import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2.49.4";
import { estEchouee, estPayee, lireTransaction, type Mode, urlApi } from "./fedapay.ts";

export const mode = (Deno.env.get("FEDAPAY_MODE") === "live" ? "live" : "sandbox") as Mode;

export function serviceSupabase(): SupabaseClient {
  return createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
    auth: { persistSession: false },
  });
}

/** Appel à l'API FedaPay avec la clé secrète (rangée dans les secrets Supabase). */
export async function fedapay(chemin: string, init: RequestInit = {}): Promise<Record<string, unknown>> {
  const reponse = await fetch(`${urlApi(mode)}${chemin}`, {
    ...init,
    headers: {
      Authorization: `Bearer ${Deno.env.get("FEDAPAY_CLE_SECRETE")}`,
      "Content-Type": "application/json",
      ...init.headers,
    },
  });
  const json = await reponse.json().catch(() => ({}));
  if (!reponse.ok) throw new Error(`FedaPay ${chemin} : ${reponse.status} ${JSON.stringify(json).slice(0, 300)}`);
  return json;
}

export type Paiement = {
  id: string;
  boutique_id: string;
  montant: number;
  mode: Mode;
  fedapay_id: number | null;
  statut: string;
};

/**
 * Relit l'état du paiement chez FedaPay (seule source de vérité) et met à jour Asime :
 * payé avec le bon montant → Pro activé (une seule fois) ; refusé ou annulé → noté.
 */
export async function synchroniserPaiement(
  db: SupabaseClient,
  p: Paiement,
): Promise<{ statut: string; fin: string | null }> {
  if (p.statut !== "en_attente" || !p.fedapay_id || p.mode !== mode) {
    return { statut: p.statut, fin: null };
  }
  const t = lireTransaction(await fedapay(`/transactions/${p.fedapay_id}`));

  if (estPayee(t)) {
    if (t.amount !== p.montant) {
      console.error(`Montant inattendu pour ${p.id} : ${t.amount} au lieu de ${p.montant}`);
      return { statut: "en_attente", fin: null };
    }
    const { data: fin, error } = await db.rpc("activer_pro", { p_paiement: p.id });
    if (error) throw error;
    return { statut: "approuve", fin: fin as string };
  }

  const echec = estEchouee(t);
  if (echec) {
    await db.from("paiements_abonnement").update({ statut: echec, traite_le: new Date().toISOString() })
      .eq("id", p.id).eq("statut", "en_attente");
    return { statut: echec, fin: null };
  }
  return { statut: "en_attente", fin: null };
}

export function json(corps: unknown, statut = 200): Response {
  return new Response(JSON.stringify(corps), { status: statut, headers: { "Content-Type": "application/json" } });
}
