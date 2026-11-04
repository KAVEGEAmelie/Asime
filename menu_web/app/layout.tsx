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

export const metadata: Metadata = {
  metadataBase: new URL(process.env.NEXT_PUBLIC_SITE_URL ?? "https://asime.tg"),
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
