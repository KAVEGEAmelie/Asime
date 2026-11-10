// Montants et message WhatsApp de la commande (cahier des charges §9.2).

/** 1500 → « 1 500 » (espace insécable : un montant ne se coupe pas). */
export function milliers(montant: number): string {
  return Math.round(montant)
    .toString()
    .replace(/\B(?=(\d{3})+(?!\d))/g, " ");
}

export const fcfa = (montant: number) => `${milliers(montant)} F`;

export type LigneCommande = { nom: string; prix: number; quantite: number };

export type Position = { lat: number; lng: number };

export type Finalisation = {
  prenom: string;
  remise: "retrait" | "livraison";
  adresse: string;
  note: string;
  /** Position GPS de la cliente pour la livraison (facultative). */
  position: Position | null;
  /** Numéro WhatsApp de la cliente (facultatif) : la vendeuse la retrouve dans ses clientes. */
  telephone: string;
};

/** Lien Google Maps vers la position (s'ouvre aussi dans les autres cartes). */
export function lienCarte(p: Position): string {
  return `https://maps.google.com/?q=${p.lat.toFixed(6)},${p.lng.toFixed(6)}`;
}

/** Livraison possible avec un quartier, une position, ou les deux. */
export function livraisonComplete(f: Finalisation): boolean {
  return f.remise === "retrait" || f.adresse.trim().length > 0 || f.position !== null;
}

/** Adresse enregistrée avec la commande : « Tokoin · https://maps… » (200 caractères max). */
export function adresseEnvoyee(f: Finalisation): string | null {
  if (f.remise !== "livraison") return null;
  const quartier = f.adresse.trim().slice(0, 120);
  if (!f.position) return quartier;
  return `${quartier || "Position GPS"} · ${lienCarte(f.position)}`;
}

export function totalDe(lignes: LigneCommande[]): number {
  return lignes.reduce((total, l) => total + l.prix * l.quantite, 0);
}

/**
 * « Bonjour Les Crêpes d'Afi ! Je voudrais commander :
 *   2 × Crêpe chocolat (2 000 F) … Total : 2 500 F
 *   Livraison à Tokoin — Kossiwa
 *   Commande n° A7K2 »
 */
export function messageWhatsApp(boutique: string, lignes: LigneCommande[], f: Finalisation, numero: string): string {
  const articles = lignes.map((l) => `${l.quantite} × ${l.nom} (${fcfa(l.prix * l.quantite)})`);
  const lieu = f.adresse.trim() || "ma position";
  const remise = f.remise === "livraison" ? `Livraison à ${lieu}` : "Je passe la récupérer";
  const position = f.remise === "livraison" && f.position ? [`📍 Ma position : ${lienCarte(f.position)}`] : [];
  return [
    `Bonjour ${boutique} ! Je voudrais commander :`,
    ...articles,
    `Total : ${fcfa(totalDe(lignes))}`,
    `${remise} — ${f.prenom.trim()}`,
    ...position,
    ...(f.note.trim() ? [`Note : ${f.note.trim()}`] : []),
    `Commande n° ${numero}`,
  ].join("\n");
}

/** Lien wa.me vers le numéro de la boutique (+22890000000 → 22890000000). */
export function lienWhatsApp(numero: string, texte: string): string {
  return `https://wa.me/${numero.replace(/\D/g, "")}?text=${encodeURIComponent(texte)}`;
}

/** Erreurs de la fonction serveur envoyer_panier, en mots simples. */
export function messageErreur(code: string): string {
  if (code.includes("commandes_indisponibles")) return "Cette boutique ne prend plus de commandes pour le moment.";
  if (code.includes("produit_indisponible")) return "Un produit de ton panier n'est plus disponible. Retire-le puis réessaie.";
  if (code.includes("trop_de_paniers")) return "Beaucoup de commandes en ce moment. Réessaie dans quelques minutes.";
  if (code.includes("adresse_obligatoire")) return "Indique ton quartier ou ton adresse pour la livraison.";
  if (code.includes("prenom_invalide")) return "Indique ton prénom.";
  return "La commande n'a pas pu être envoyée. Vérifie ta connexion et réessaie.";
}
