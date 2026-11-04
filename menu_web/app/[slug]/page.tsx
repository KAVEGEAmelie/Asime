import type { Metadata } from "next";
import { notFound, permanentRedirect } from "next/navigation";
import Menu from "@/components/Menu";
import { lireBoutique, lireProduits, urlPhoto } from "@/lib/menu";

// Les boutiques se créent tous les jours : chaque lien est rendu à sa première visite,
// puis gardé en cache et refait au plus toutes les 60 secondes (lib/menu.ts).
export const revalidate = 60;

export async function generateMetadata({ params }: PageProps<"/[slug]">): Promise<Metadata> {
  const { slug } = await params;
  const boutique = await lireBoutique(slug);
  if (!boutique) return { title: "Boutique introuvable" };
  const description = boutique.description ?? `Commande en ligne chez ${boutique.nom}, puis envoie ta commande sur WhatsApp.`;
  const image = boutique.logo_path ? urlPhoto(boutique.logo_path) : "/logo.png";
  // Aperçu du lien dans WhatsApp : logo, nom de la boutique, « Commande en ligne ».
  return {
    title: `${boutique.nom} · Commande en ligne`,
    description,
    alternates: { canonical: `/${boutique.slug}` },
    openGraph: {
      title: `${boutique.nom} · Commande en ligne`,
      description,
      url: `/${boutique.slug}`,
      siteName: "Asime",
      images: [{ url: image, width: 256, height: 256 }],
      locale: "fr_FR",
      type: "website",
    },
  };
}

export default async function PageBoutique({ params }: PageProps<"/[slug]">) {
  const { slug } = await params;
  // Lien tapé avec des majuscules (« Afrikmodes ») : on le corrige.
  if (slug !== slug.toLowerCase()) permanentRedirect(`/${slug.toLowerCase()}`);
  const boutique = await lireBoutique(slug);
  if (!boutique) notFound();
  // Ancien lien (la boutique a changé de nom) : on emmène vers le nouveau.
  if (boutique.slug !== slug) permanentRedirect(`/${boutique.slug}`);
  const produits = await lireProduits(boutique.slug);
  return <Menu boutique={boutique} produits={produits} />;
}
