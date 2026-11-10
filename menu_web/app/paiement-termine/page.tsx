import type { Metadata } from "next";

export const metadata: Metadata = { title: "Paiement terminé", robots: { index: false } };

// Page où FedaPay renvoie la vendeuse après le paiement de l'offre Pro.
// L'activation est faite par le serveur ; l'appli vérifie au retour.
export default function PaiementTermine() {
  return (
    <main className="simple">
      <img src="/logo.png" alt="Asime" />
      <h1>Paiement terminé</h1>
      <p>Retourne dans l&apos;appli Asime : ton offre Pro s&apos;active dès que le paiement est confirmé.</p>
      <p>Si le paiement a échoué, tu peux réessayer depuis Profil &gt; Abonnement.</p>
    </main>
  );
}
