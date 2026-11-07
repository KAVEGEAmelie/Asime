import type { Metadata, Viewport } from "next";
import localFont from "next/font/local";
import "./globals.css";

// Seule la police des titres est téléchargée : le texte utilise celle du téléphone (page légère en 3G).
const bricolage = localFont({
  src: "./polices/BricolageGrotesque-ExtraBold.ttf",
  weight: "800",
  variable: "--police-titre",
  display: "swap",
});

// Adresse publique du site : celle que Vercel donne au domaine de production
// (asime-mocha.vercel.app aujourd'hui, asime.tg une fois le domaine branché).
const adresseSite = process.env.VERCEL_PROJECT_PRODUCTION_URL
  ? `https://${process.env.VERCEL_PROJECT_PRODUCTION_URL}`
  : "https://asime.tg";

export const metadata: Metadata = {
  metadataBase: new URL(adresseSite),
  title: { default: "Asime", template: "%s · Asime" },
  description: "Commande en ligne chez ta vendeuse, puis envoie ta commande sur WhatsApp.",
};

export const viewport: Viewport = {
  themeColor: "#A3195B",
  width: "device-width",
  initialScale: 1,
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="fr" className={bricolage.variable}>
      <body>{children}</body>
    </html>
  );
}
