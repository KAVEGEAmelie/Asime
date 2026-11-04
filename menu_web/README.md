# Asime — menu public

Page web que les clientes ouvrent avec le lien de la vendeuse (`asime.tg/crepes-afi`) :
elles composent leur panier et l'envoient sur WhatsApp (cahier des charges, section 9).
Next.js, hébergé sur Vercel. Les données viennent de Supabase, boutique par boutique
(fonctions de `supabase/006_menu_prive.sql`).

## Pages

- `/[lien]` : le menu d'une boutique. Ancien lien → redirection vers le nouveau ; majuscules corrigées ;
  lien inconnu → « Cette boutique n'existe pas ». Refaite au plus toutes les 60 secondes.
- `/conditions` : conditions et confidentialité (version provisoire, à faire valider).
- `/` : présentation d'Asime.

## Travailler sur le site

```bash
cp .env.example .env.local   # puis y mettre l'URL et la clé « anon » de Supabase
npm install
npm run dev                  # http://localhost:3000/afrikmodes
npm test && npm run lint && npm run build
```

## Mettre en ligne sur Vercel

1. Créer un compte sur vercel.com avec le compte GitHub (« Continue with GitHub »).
2. **Add New… > Project**, choisir le dépôt `KAVEGEAmelie/Asime`.
3. **Root Directory** : `menu_web` (important : le reste du dépôt est l'appli mobile).
4. **Environment Variables** : `NEXT_PUBLIC_SUPABASE_URL` et `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   (les mêmes que dans `env.json` de l'appli), puis **Deploy**.
5. Le site répond à une adresse du type `asime-xxxx.vercel.app`. Une fois le domaine `asime.tg` acheté :
   **Settings > Domains > Add** `asime.tg`, et suivre les indications DNS chez le registraire.

Chaque envoi sur GitHub (branche `main`) remet le site à jour automatiquement.
