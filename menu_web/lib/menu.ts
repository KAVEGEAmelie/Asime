// Lecture du menu public dans Supabase (fonctions de supabase/006_menu_prive.sql).
// Une seule boutique à la fois, par son lien exact : la liste des boutiques n'est pas lisible.

export const SUPABASE_URL = process.env.NEXT_PUBLIC_SUPABASE_URL!;
export const SUPABASE_CLE = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;

/** Le menu change dans l'appli : la page est refaite au plus toutes les 60 secondes. */
const FRAICHEUR = 60;

export type Boutique = {
  slug: string;
  nom: string;
  description: string | null;
  logo_path: string | null;
  whatsapp: string;
  ville: string | null;
  zones: string | null;
  horaires: string | null;
  /** Offre Gratuite : « Fait avec Asime » en bas du menu. */
  mention_appam: boolean;
  /** Faux quand l'offre Gratuite a atteint ses 30 commandes du mois. */
  commandes_ouvertes: boolean;
};

export type Produit = {
  produit_id: string;
  nom: string;
  description: string | null;
  prix: number;
  categorie: string | null;
  photo_path: string | null;
  disponible: boolean;
  position: number;
};

async function appeler<T>(fonction: string, slug: string): Promise<T[]> {
  const url = `${SUPABASE_URL}/rest/v1/rpc/${fonction}?p_slug=${encodeURIComponent(slug)}`;
  const reponse = await fetch(url, {
    headers: { apikey: SUPABASE_CLE, Authorization: `Bearer ${SUPABASE_CLE}` },
    next: { revalidate: FRAICHEUR },
  });
  if (!reponse.ok) throw new Error(`${fonction} : ${reponse.status}`);
  return reponse.json();
}

/** La boutique du lien (actuel ou ancien : comparer son slug pour rediriger), ou null. */
export async function lireBoutique(slug: string): Promise<Boutique | null> {
  if (!/^[a-z0-9-]{3,40}$/.test(slug)) return null;
  const lignes = await appeler<Boutique>("menu_boutique", slug);
  return lignes[0] ?? null;
}

export async function lireProduits(slug: string): Promise<Produit[]> {
  return appeler<Produit>("menu_produits_de", slug);
}

export function urlPhoto(chemin: string): string {
  return `${SUPABASE_URL}/storage/v1/object/public/photos/${chemin}`;
}
