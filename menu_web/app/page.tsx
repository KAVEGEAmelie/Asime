import Link from "next/link";

export default function Accueil() {
  return (
    <main className="simple">
      <img src="/logo.png" alt="Asime" />
      <h1>Ton business, rangé dans ton téléphone.</h1>
      <p>
        Asime aide les vendeuses à gérer leurs commandes, leur catalogue, leurs clientes et leurs paiements, et à partager
        leur menu en un lien WhatsApp.
      </p>
      <p>
        Tu es cliente ? Ouvre le lien du menu que ta vendeuse t&apos;a envoyé, choisis tes articles, puis envoie ta
        commande sur WhatsApp.
      </p>
      <p style={{ marginTop: 20 }}>L&apos;appli Asime arrive bientôt sur le Play Store.</p>
      <p style={{ marginTop: 28, fontSize: 13 }}>
        <Link href="/conditions">Conditions et confidentialité</Link>
      </p>
    </main>
  );
}
