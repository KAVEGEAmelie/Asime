import type { Metadata } from "next";

export const metadata: Metadata = { title: "Conditions et confidentialité" };

// Version provisoire, à faire valider (juriste, IPDCP) avant le lancement.
export default function Conditions() {
  return (
    <main className="texte">
      <h1>Conditions et confidentialité</h1>
      <p style={{ color: "var(--gris)" }}>Version provisoire du 3 novembre 2026.</p>

      <h2>1. Ce qu&apos;est Asime</h2>
      <p>
        Asime est une application qui aide les vendeuses à gérer leurs commandes, leur catalogue, leurs clientes et leurs
        paiements, et un menu en ligne où leurs clientes composent une commande et l&apos;envoient par WhatsApp. Asime
        n&apos;encaisse pas l&apos;argent des commandes : le paiement se fait directement entre la cliente et la vendeuse.
      </p>

      <h2>2. Utiliser Asime</h2>
      <ul>
        <li>La vendeuse se connecte avec son numéro de téléphone et un code reçu par SMS, puis protège l&apos;appli par un code PIN.</li>
        <li>Elle est responsable des produits, des prix et des informations qu&apos;elle publie dans son menu.</li>
        <li>Il est interdit d&apos;utiliser Asime pour vendre des produits illégaux, pour tromper des clientes ou pour envoyer des messages non désirés.</li>
        <li>Copier, revendre ou modifier l&apos;application est interdit.</li>
        <li>L&apos;offre Gratuite a des limites (produits, commandes par mois) ; l&apos;offre Pro est payante. Les prix sont affichés dans l&apos;appli avant tout paiement.</li>
      </ul>

      <h2>3. Les données que nous gardons</h2>
      <ul>
        <li>
          <strong>Pour la vendeuse :</strong> son numéro de connexion, son prénom, les informations de sa boutique, son
          catalogue, ses commandes, ses paiements et les avis qu&apos;elle envoie.
        </li>
        <li>
          <strong>Pour ses clientes :</strong> seulement le nom, le numéro de téléphone et une note, saisis par la vendeuse
          pour suivre ses commandes, et le prénom donné dans le menu en ligne.
        </li>
        <li>Le menu en ligne garde le panier et le prénom dans le navigateur de la cliente, pas sur nos serveurs, jusqu&apos;à l&apos;envoi de la commande.</li>
      </ul>

      <h2>4. Pourquoi, et qui y a accès</h2>
      <ul>
        <li>Ces données servent uniquement à faire fonctionner Asime pour la vendeuse.</li>
        <li>Chaque vendeuse ne voit que les données de sa propre boutique.</li>
        <li>Le menu en ligne montre seulement le catalogue, jamais les clientes, les commandes ni les chiffres de la boutique.</li>
        <li>Les données sont hébergées chez notre prestataire Supabase. Elles ne sont ni vendues, ni utilisées pour de la publicité.</li>
      </ul>

      <h2>5. Tes droits</h2>
      <ul>
        <li>La vendeuse peut exporter ses données (commandes, clientes, paiements) depuis Profil &gt; Exporter mes données.</li>
        <li>Elle peut supprimer son compte depuis Profil &gt; Supprimer mon compte : la boutique et toutes ses données sont effacées.</li>
        <li>Une cliente qui veut faire corriger ou supprimer ses informations peut le demander à sa vendeuse, ou nous écrire.</li>
        <li>
          Asime respecte la loi togolaise n° 2019-014 relative à la protection des données à caractère personnel. Tu peux
          aussi t&apos;adresser à l&apos;Instance de protection des données à caractère personnel (IPDCP).
        </li>
      </ul>

      <h2>6. Nous contacter</h2>
      <p>Depuis l&apos;appli : Profil &gt; Donner mon avis. Une adresse de contact sera indiquée ici avant le lancement.</p>
    </main>
  );
}
