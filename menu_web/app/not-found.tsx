import Link from "next/link";

export default function Introuvable() {
  return (
    <main className="simple">
      <img src="/logo.png" alt="Asime" />
      <h1>Cette boutique n&apos;existe pas</h1>
      <p>Vérifie le lien que la vendeuse t&apos;a envoyé : une lettre a peut-être été oubliée.</p>
      <p>
        <Link href="/">Découvrir Asime</Link>
      </p>
    </main>
  );
}
