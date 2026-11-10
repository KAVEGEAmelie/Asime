// Lancer avec : npm test
import assert from "node:assert/strict";
import { test } from "node:test";
import {
  adresseEnvoyee,
  fcfa,
  lienWhatsApp,
  livraisonComplete,
  messageErreur,
  messageWhatsApp,
  milliers,
  totalDe,
} from "./commande.ts";

const lignes = [
  { nom: "Crêpe chocolat", prix: 1000, quantite: 2 },
  { nom: "Jus bissap", prix: 500, quantite: 1 },
];

test("montants avec espace insécable", () => {
  assert.equal(milliers(1500), "1 500");
  assert.equal(milliers(1250000), "1 250 000");
  assert.equal(fcfa(500), "500 F");
  assert.equal(totalDe(lignes), 2500);
});

test("message WhatsApp d'une livraison (cahier §9.2)", () => {
  const m = messageWhatsApp("Les Crêpes d'Afi", lignes, { prenom: " Kossiwa ", remise: "livraison", adresse: "Tokoin", note: "", position: null, telephone: "" }, "A7K2");
  assert.equal(
    m,
    [
      "Bonjour Les Crêpes d'Afi ! Je voudrais commander :",
      "2 × Crêpe chocolat (2 000 F)",
      "1 × Jus bissap (500 F)",
      "Total : 2 500 F",
      "Livraison à Tokoin — Kossiwa",
      "Commande n° A7K2",
    ].join("\n"),
  );
});

test("retrait avec note", () => {
  const m = messageWhatsApp("Afi", lignes, { prenom: "Ama", remise: "retrait", adresse: "", note: "sans sucre", position: null, telephone: "" }, "B3XM");
  assert.match(m, /Je passe la récupérer — Ama\nNote : sans sucre\nCommande n° B3XM$/);
});

test("lien wa.me vers le numéro de la boutique", () => {
  assert.equal(lienWhatsApp("+228 90 00 00 00", "Bonjour & merci"), "https://wa.me/22890000000?text=Bonjour%20%26%20merci");
});

test("erreurs du serveur en mots simples", () => {
  assert.match(messageErreur("commandes_indisponibles"), /ne prend plus de commandes/);
  assert.match(messageErreur("quelque chose d'inconnu"), /Vérifie ta connexion/);
});

test("livraison avec position GPS", () => {
  const position = { lat: 6.137778, lng: 1.212222 };
  const f = { prenom: "Afi", remise: "livraison" as const, adresse: "", note: "", position, telephone: "" };
  assert.ok(livraisonComplete(f));
  assert.ok(!livraisonComplete({ ...f, position: null }));
  assert.equal(adresseEnvoyee(f), "Position GPS · https://maps.google.com/?q=6.137778,1.212222");
  assert.equal(adresseEnvoyee({ ...f, adresse: "Tokoin" }), "Tokoin · https://maps.google.com/?q=6.137778,1.212222");
  const m = messageWhatsApp("Afi", lignes, f, "C9QT");
  assert.match(m, /Livraison à ma position — Afi\n📍 Ma position : https:\/\/maps\.google\.com\/\?q=6\.137778,1\.212222\n/);
});
