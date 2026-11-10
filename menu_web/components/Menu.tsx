"use client";

import Link from "next/link";
import { useMemo, useState, useSyncExternalStore } from "react";
import {
  adresseEnvoyee,
  type Finalisation,
  fcfa,
  livraisonComplete,
  lienWhatsApp,
  messageErreur,
  messageWhatsApp,
  totalDe,
} from "@/lib/commande";
import { type Boutique, type Produit, SUPABASE_CLE, SUPABASE_URL, urlPhoto } from "@/lib/menu";

/** Le panier est gardé dans le navigateur de la cliente pendant 24 heures (cahier §9.3). */
const DUREE_PANIER = 24 * 60 * 60 * 1000;
type Panier = Record<string, number>;

const VIDE: Panier = {};

// Le panier vit dans le stockage du navigateur ; React le lit comme une source externe
// (vide côté serveur, rempli dès l'arrivée dans le navigateur).
const auditeurs = new Set<() => void>();
let enMemoire: Record<string, Panier> = {}; // si le stockage est refusé (navigation privée)
let cache: { slug: string; brut: string | null; panier: Panier } = { slug: "", brut: null, panier: VIDE };

function lirePanier(slug: string): Panier {
  let brut: string | null;
  try {
    brut = localStorage.getItem(`asime-panier-${slug}`);
  } catch {
    return enMemoire[slug] ?? VIDE;
  }
  if (slug === cache.slug && brut === cache.brut) return cache.panier;
  let panier = VIDE;
  try {
    const lu = JSON.parse(brut ?? "null");
    if (lu && Date.now() - lu.le <= DUREE_PANIER) panier = lu.articles ?? VIDE;
  } catch {}
  cache = { slug, brut, panier };
  return panier;
}

function garderPanier(slug: string, panier: Panier) {
  try {
    if (Object.keys(panier).length === 0) localStorage.removeItem(`asime-panier-${slug}`);
    else localStorage.setItem(`asime-panier-${slug}`, JSON.stringify({ le: Date.now(), articles: panier }));
  } catch {
    enMemoire = { ...enMemoire, [slug]: panier };
  }
  auditeurs.forEach((f) => f());
}

function abonner(f: () => void) {
  auditeurs.add(f);
  window.addEventListener("storage", f); // panier changé dans un autre onglet
  return () => {
    auditeurs.delete(f);
    window.removeEventListener("storage", f);
  };
}

function lireTelephone(): string {
  try {
    return localStorage.getItem("asime-telephone") ?? "";
  } catch {
    return "";
  }
}

function lirePrenom(): string {
  try {
    return localStorage.getItem("asime-prenom") ?? "";
  } catch {
    return "";
  }
}

export default function Menu({ boutique, produits }: { boutique: Boutique; produits: Produit[] }) {
  const panier = useSyncExternalStore(abonner, () => lirePanier(boutique.slug), () => VIDE);
  const [filtre, setFiltre] = useState<string | null>(null);
  const [finaliser, setFinaliser] = useState(false);

  const parId = useMemo(() => new Map(produits.map((p) => [p.produit_id, p])), [produits]);
  // Un produit devenu épuisé ou retiré du menu sort du panier.
  const lignes = Object.entries(panier)
    .map(([id, quantite]) => ({ produit: parId.get(id), quantite }))
    .filter((l): l is { produit: Produit; quantite: number } => !!l.produit?.disponible && l.quantite > 0)
    .map((l) => ({ id: l.produit.produit_id, nom: l.produit.nom, prix: l.produit.prix, quantite: l.quantite }));
  const total = totalDe(lignes);
  const nombre = lignes.reduce((n, l) => n + l.quantite, 0);

  const categories = [...new Set(produits.map((p) => p.categorie).filter((c): c is string => !!c))];
  const affiches = filtre ? produits.filter((p) => p.categorie === filtre) : produits;

  function changer(id: string, ecart: number) {
    const quantite = Math.max(0, Math.min(99, (panier[id] ?? 0) + ecart));
    const apres = { ...panier, [id]: quantite };
    if (quantite === 0) delete apres[id];
    garderPanier(boutique.slug, apres);
  }

  return (
    <main className="page">
      <header className="entete">
        <div className="logo titre" aria-hidden>
          {boutique.logo_path ? <img src={urlPhoto(boutique.logo_path)} alt="" /> : boutique.nom.trim()[0]?.toUpperCase()}
        </div>
        <div>
          <h1>{boutique.nom}</h1>
          {boutique.ville && <div className="ville">{boutique.ville}</div>}
        </div>
      </header>
      {boutique.description && <p className="description">{boutique.description}</p>}
      <div className="infos">
        {boutique.horaires && <span className="pastille ouverte">● {boutique.horaires}</span>}
        {boutique.zones && <span className="pastille">Livraison : {boutique.zones}</span>}
      </div>
      {!boutique.commandes_ouvertes && (
        <p className="fermee">Commandes temporairement indisponibles. Tu peux quand même regarder le menu.</p>
      )}

      {categories.length > 1 && (
        <nav className="filtres" aria-label="Catégories">
          <button className="filtre" aria-pressed={filtre === null} onClick={() => setFiltre(null)}>
            Tout
          </button>
          {categories.map((c) => (
            <button key={c} className="filtre" aria-pressed={filtre === c} onClick={() => setFiltre(c)}>
              {c}
            </button>
          ))}
        </nav>
      )}

      {produits.length === 0 ? (
        <p className="description">Le menu arrive bientôt.</p>
      ) : (
        <section className="grille">
          {affiches.map((p) => (
            <article key={p.produit_id} className={`produit${p.disponible ? "" : " epuise"}`}>
              <div className="photo">
                {p.photo_path ? <img src={urlPhoto(p.photo_path)} alt={p.nom} loading="lazy" /> : <span aria-hidden>🛍️</span>}
              </div>
              <h3>{p.nom}</h3>
              {p.description && <p className="desc">{p.description}</p>}
              <div className="bas">
                <span className="prix">{fcfa(p.prix)}</span>
                {!p.disponible ? (
                  <span className="epuise-mot">Épuisé aujourd&apos;hui</span>
                ) : !boutique.commandes_ouvertes ? null : panier[p.produit_id] ? (
                  <span className="quantite">
                    <button className="moins" aria-label={`Retirer un ${p.nom}`} onClick={() => changer(p.produit_id, -1)}>
                      −
                    </button>
                    {panier[p.produit_id]}
                    <button className="plus" aria-label={`Ajouter un ${p.nom}`} onClick={() => changer(p.produit_id, 1)}>
                      +
                    </button>
                  </span>
                ) : (
                  <button className="plus" aria-label={`Ajouter ${p.nom}`} onClick={() => changer(p.produit_id, 1)}>
                    +
                  </button>
                )}
              </div>
            </article>
          ))}
        </section>
      )}

      <footer className="pied">
        {boutique.mention_appam && (
          <p>
            Fait avec <Link href="/">Asime</Link>
          </p>
        )}
        <p>
          <Link href="/conditions">Conditions et confidentialité</Link>
        </p>
      </footer>

      {nombre > 0 && boutique.commandes_ouvertes && (
        <div className="barre">
          <button className="bouton" onClick={() => setFinaliser(true)}>
            Commander sur WhatsApp · {fcfa(total)}
          </button>
        </div>
      )}

      {finaliser && (
        <Finaliser
          boutique={boutique}
          lignes={lignes}
          onFermer={() => setFinaliser(false)}
          onEnvoyee={() => garderPanier(boutique.slug, {})}
        />
      )}
    </main>
  );
}

type Ligne = { id: string; nom: string; prix: number; quantite: number };

function Finaliser({
  boutique,
  lignes,
  onFermer,
  onEnvoyee,
}: {
  boutique: Boutique;
  lignes: Ligne[];
  onFermer: () => void;
  onEnvoyee: () => void;
}) {
  // Le prénom est retenu pour la prochaine commande (cette fenêtre ne s'ouvre que dans le navigateur).
  const [f, setF] = useState<Finalisation>(() => ({
    prenom: lirePrenom(),
    telephone: lireTelephone(),
    remise: "retrait",
    adresse: "",
    note: "",
    position: null,
  }));
  const [gps, setGps] = useState<"repos" | "recherche" | "refus" | "indisponible">("repos");
  const [occupe, setOccupe] = useState(false);
  const [erreur, setErreur] = useState<string | null>(null);

  const pret = f.prenom.trim().length > 0 && livraisonComplete(f);

  /** Position GPS du téléphone de la cliente (le navigateur demande son accord). */
  function localiser() {
    if (!navigator.geolocation) return setGps("indisponible");
    setGps("recherche");
    navigator.geolocation.getCurrentPosition(
      (p) => {
        setF((avant) => ({ ...avant, position: { lat: p.coords.latitude, lng: p.coords.longitude } }));
        setGps("repos");
      },
      (e) => setGps(e.code === e.PERMISSION_DENIED ? "refus" : "indisponible"),
      { enableHighAccuracy: true, timeout: 15000, maximumAge: 60000 },
    );
  }

  async function envoyer() {
    setOccupe(true);
    setErreur(null);
    try {
      // Le serveur relit les prix, vérifie la disponibilité et donne le numéro court (A7K2).
      const champs: Record<string, unknown> = {
        p_slug: boutique.slug,
        p_prenom: f.prenom.trim(),
        p_remise: f.remise,
        p_adresse: adresseEnvoyee(f),
        p_note: f.note.trim() || null,
        p_articles: lignes.map((l) => ({ produit_id: l.id, quantite: l.quantite })),
      };
      const envoyerPanier = (corps: Record<string, unknown>) =>
        fetch(`${SUPABASE_URL}/rest/v1/rpc/envoyer_panier`, {
          method: "POST",
          headers: {
            apikey: SUPABASE_CLE,
            Authorization: `Bearer ${SUPABASE_CLE}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify(corps),
        });
      const telephone = f.telephone.trim();
      let reponse = await envoyerPanier(telephone ? { ...champs, p_telephone: telephone } : champs);
      // Base pas encore à jour (supabase/008 sans le numéro) : la commande passe quand même.
      if (reponse.status === 404 && telephone) reponse = await envoyerPanier(champs);
      const resultat = await reponse.json();
      if (!reponse.ok) throw new Error(resultat?.message ?? "");
      try {
        localStorage.setItem("asime-prenom", f.prenom.trim());
        localStorage.setItem("asime-telephone", f.telephone.trim());
      } catch {}
      onEnvoyee();
      window.location.href = lienWhatsApp(boutique.whatsapp, messageWhatsApp(boutique.nom, lignes, f, resultat as string));
    } catch (e) {
      setErreur(messageErreur(e instanceof Error ? e.message : ""));
      setOccupe(false);
    }
  }

  return (
    <div className="voile" onClick={onFermer} role="presentation">
      <div className="feuille" role="dialog" aria-modal aria-labelledby="titre-finaliser" onClick={(e) => e.stopPropagation()}>
        <h2 id="titre-finaliser">Ma commande</h2>
        <div className="recap">
          {lignes.map((l) => (
            <div className="ligne" key={l.id}>
              <span>
                {l.quantite} × {l.nom}
              </span>
              <span>{fcfa(l.prix * l.quantite)}</span>
            </div>
          ))}
          <div className="ligne total">
            <span>Total</span>
            <span>{fcfa(totalDe(lignes))}</span>
          </div>
        </div>

        <label htmlFor="prenom">Ton prénom</label>
        <input
          id="prenom"
          type="text"
          maxLength={40}
          autoComplete="given-name"
          value={f.prenom}
          onChange={(e) => setF({ ...f, prenom: e.target.value })}
        />

        <label htmlFor="telephone">Ton numéro WhatsApp (facultatif)</label>
        <input
          id="telephone"
          type="tel"
          inputMode="tel"
          maxLength={20}
          autoComplete="tel"
          placeholder="Ex. 90 12 34 56"
          value={f.telephone}
          onChange={(e) => setF({ ...f, telephone: e.target.value })}
        />
        <p className="aide">Pour que la vendeuse te reconnaisse et te réponde facilement.</p>

        <label>Retrait ou livraison</label>
        <div className="choix">
          <button aria-pressed={f.remise === "retrait"} onClick={() => setF({ ...f, remise: "retrait" })}>
            Je passe la récupérer
          </button>
          <button aria-pressed={f.remise === "livraison"} onClick={() => setF({ ...f, remise: "livraison" })}>
            Livraison
          </button>
        </div>
        {f.remise === "livraison" && (
          <>
            <label htmlFor="adresse">Quartier ou adresse</label>
            <input
              id="adresse"
              type="text"
              maxLength={200}
              placeholder={boutique.zones ? `Ex. ${boutique.zones.split(",")[0].trim()}` : "Ex. Tokoin"}
              value={f.adresse}
              onChange={(e) => setF({ ...f, adresse: e.target.value })}
            />
            <div className="position">
              {f.position ? (
                <>
                  <span className="position-ok">📍 Position ajoutée</span>
                  <button type="button" className="lien" onClick={() => setF({ ...f, position: null })}>
                    Retirer
                  </button>
                </>
              ) : (
                <button type="button" className="bouton secondaire" onClick={localiser} disabled={gps === "recherche"}>
                  {gps === "recherche" ? "Recherche de ta position…" : "📍 Envoyer ma position"}
                </button>
              )}
            </div>
            {gps === "refus" && (
              <p className="aide">Position refusée. Autorise la localisation pour ce site, ou écris ton quartier.</p>
            )}
            {gps === "indisponible" && (
              <p className="aide">Position introuvable. Active la localisation du téléphone, ou écris ton quartier.</p>
            )}
            {!f.position && gps === "repos" && (
              <p className="aide">La vendeuse recevra un lien vers la carte pour te livrer plus facilement.</p>
            )}
          </>
        )}

        <label htmlFor="note">Note (facultatif)</label>
        <textarea
          id="note"
          rows={2}
          maxLength={200}
          placeholder="Ex. sans piment"
          value={f.note}
          onChange={(e) => setF({ ...f, note: e.target.value })}
        />

        {erreur && <p className="erreur">{erreur}</p>}
        <div className="actions">
          <button className="bouton" disabled={!pret || occupe} onClick={envoyer}>
            {occupe ? "Envoi…" : "Envoyer sur WhatsApp"}
          </button>
          <button className="bouton secondaire" onClick={onFermer}>
            Continuer mes achats
          </button>
        </div>
      </div>
    </div>
  );
}
