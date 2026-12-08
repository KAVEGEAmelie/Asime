# Asime — appli mobile (Flutter, Android + iOS)

## 1. Installer le projet

```bash
cd appam_app
flutter create . --org tg.asime --platforms android,ios
flutter pub add supabase_flutter go_router
```

`flutter create .` génère les dossiers `android/` et `ios/` sans toucher au code de `lib/`.
Supprime ensuite `test/widget_test.dart` (il teste l'appli d'exemple de Flutter, pas la nôtre).

## 2. Ajouter les polices

Télécharge sur Google Fonts les versions *static* de :
- Bricolage Grotesque → `BricolageGrotesque-ExtraBold.ttf`
- Plus Jakarta Sans → `PlusJakartaSans-Medium.ttf`, `-Bold.ttf`, `-ExtraBold.ttf`

Place-les dans `assets/fonts/` (noms exacts ci-dessus).

## 3. Créer la base Supabase

1. Crée un projet sur supabase.com.
2. Ouvre **SQL Editor**, colle `supabase/schema.sql`, clique **Run**.
   Fais de même avec `supabase/002_conformite_cahier.sql`, puis `supabase/003_activite_autre.sql`, puis `supabase/004_photos.sql` (stockage des photos et suppression du compte), puis `supabase/005_avis.sql` (avis des vendeuses), puis `supabase/006_menu_prive.sql` (menu lisible boutique par boutique, anciens liens), `supabase/007_abonnement_pro.sql` (paiement Pro FedaPay), `supabase/008_commandes_menu.sql` (commandes du menu créées automatiquement) et `supabase/009_alertes_commandes.sql` (alerte « Nouvelle commande » appli fermée, voir section 5).
3. Récupère l'URL du projet et la clé `anon` dans **Project Settings > API**.

## 4. Connexion avec Google (gratuite, sans SMS)

Les vendeuses se connectent avec le compte Google de leur téléphone, puis un code PIN.

1. Sur [console.cloud.google.com](https://console.cloud.google.com) : crée un projet, puis
   **API et services > Écran de consentement OAuth** (type « Externe », nom « Asime »).
2. **Identifiants > Créer des identifiants > ID client OAuth** :
   - type **Application Web** (nom « Asime Supabase ») : garde son **ID client** et son **code secret** ;
   - type **Android**, nom de package `tg.asime.app`, avec l'empreinte **SHA-1** de la clé de signature
     (`keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android`
     pour la clé de test ; crée un 2ᵉ client Android avec la SHA-1 de la clé du Play Store pour la version publiée).
3. Dans Supabase : **Authentication > Sign In / Providers > Google** : active-le, colle l'ID client
   et le code secret du client **Web**, coche **Skip nonce checks**, enregistre.
4. Mets l'ID client **Web** dans `env.json` (`GOOGLE_WEB_CLIENT_ID`).

## 5. Alertes « Nouvelle commande » (gratuites, même appli fermée)

Les rappels (résumé du soir, dettes, abonnement) sont programmés sur le téléphone et ne demandent rien.
L'alerte « Nouvelle commande » passe par Firebase Cloud Messaging (gratuit, sans limite) :
commande du menu → ligne dans `paniers_menu` → déclencheur (009) → fonction `notifier-commande` → téléphones de la boutique.
Sans Firebase, l'appli vérifie les commandes toutes les 2 minutes, mais seulement quand elle est ouverte.

1. Sur [console.firebase.google.com](https://console.firebase.google.com) : **Ajouter un projet** en choisissant
   le projet Google Cloud de la section 4 (offre gratuite Spark).
2. **Ajouter une application > Android**, nom de package `tg.asime.app`. Pas besoin de télécharger
   `google-services.json` : recopie seulement dans `env.json`, depuis **Paramètres du projet > Général** :
   `FIREBASE_API_KEY` (clé d'API Web), `FIREBASE_APP_ID` (ID de l'application), `FIREBASE_SENDER_ID`
   (onglet Cloud Messaging, ID de l'expéditeur), `FIREBASE_PROJECT_ID`.
3. **Paramètres du projet > Comptes de service > Générer une nouvelle clé privée** : un fichier JSON
   **secret** (jamais dans Git, jamais dans l'appli). Dans Supabase, **Edge Functions > Secrets** :
   nouveau secret `FIREBASE_COMPTE_SERVICE`, valeur = tout le contenu du fichier.
4. Dans Supabase **SQL Editor** : colle `supabase/009_alertes_commandes.sql`, **Run**.
   (Si ton projet Supabase n'est pas celui de l'adresse écrite dans ce fichier, change l'adresse.)
5. Déploie la fonction **sans vérification de jeton** (la base l'appelle sans session), au choix :
   - dans Supabase, **Edge Functions > Deploy a new function > Via Editor** : nom `notifier-commande`,
     colle tout `supabase/functions/notifier-commande/index.ts`, **Deploy**, puis dans ses **Details**
     décoche **Verify JWT** et enregistre ;
   - ou en ligne de commande : `npx supabase functions deploy notifier-commande --no-verify-jwt --project-ref <ref du projet>`

## 6. Lancer l'appli

Crée `env.json` à la racine (jamais dans Git) :

```json
{
  "SUPABASE_URL": "https://xxx.supabase.co",
  "SUPABASE_ANON_KEY": "xxx",
  "GOOGLE_WEB_CLIENT_ID": "xxx.apps.googleusercontent.com",
  "FIREBASE_API_KEY": "xxx",
  "FIREBASE_APP_ID": "1:xxx:android:xxx",
  "FIREBASE_SENDER_ID": "xxx",
  "FIREBASE_PROJECT_ID": "xxx"
}
```

```bash
flutter run --dart-define-from-file=env.json
```

Ne mets jamais ces clés dans le code ni dans Git.

## 7. Publier

- **Android** : `flutter build appbundle --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env.json`
  - Il faut d'abord une clé de signature, **à garder précieusement** (perdue, l'appli ne peut plus être mise à jour) :
    `keytool -genkey -v -keystore asime.jks -keyalg RSA -keysize 2048 -validity 10000 -alias asime`
  - puis `android/key.properties` (jamais dans Git) avec `storeFile=`, `storePassword=`, `keyAlias=asime`, `keyPassword=`.
    Sans ce fichier, le build du Play Store s'arrête avec un message.
- **iOS** : nécessite un Mac avec Xcode (ou un service cloud comme Codemagic) et un compte Apple Developer.
  Apple exige alors aussi « Se connecter avec Apple » à côté de Google.

## Structure

```
lib/
  main.dart                 démarrage + Supabase
  app/theme.dart            couleurs et textes (identiques à Figma)
  app/router.dart           navigation à 4 onglets
  shared/widgets/           composants réutilisables (barre de navigation…)
  features/<écran>/         un dossier par fonctionnalité
supabase/schema.sql         tables, index, sécurité (RLS), menu public
```

## Documents (dossier `docs/`)

- `Asime — Cahier des charges.pdf` : version 2, à jour avec l'appli (source : `docs/sources/cahier_des_charges.html`).
- `Asime — Écrans de l'appli.pdf` : vrais écrans de l'appli (source : `docs/sources/ecrans.html`).
- Les fichiers `App-Am — Cahier des charges.pdf` et `Asi — maquettes.pdf` sont les versions d'origine, gardées pour mémoire.

Pour refaire les captures d'écran puis les PDF :

```bash
DOC=1 flutter test test/captures_doc_test.dart && cp build/doc/*.png docs/sources/ecrans/
google-chrome --headless=new --allow-file-access-from-files --no-pdf-header-footer \
  --print-to-pdf="docs/Asime — Écrans de l'appli.pdf" "file://$PWD/docs/sources/ecrans.html"
google-chrome --headless=new --allow-file-access-from-files --no-pdf-header-footer \
  --print-to-pdf="docs/Asime — Cahier des charges.pdf" "file://$PWD/docs/sources/cahier_des_charges.html"
```
