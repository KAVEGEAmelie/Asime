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
   Fais de même avec `supabase/002_conformite_cahier.sql`, puis `supabase/003_activite_autre.sql`, puis `supabase/004_photos.sql` (stockage des photos et suppression du compte), puis `supabase/005_avis.sql` (avis des vendeuses), puis `supabase/006_menu_prive.sql` (menu lisible boutique par boutique, anciens liens), `supabase/007_abonnement_pro.sql` (paiement Pro FedaPay) et `supabase/008_commandes_menu.sql` (commandes du menu créées automatiquement).
3. Récupère l'URL du projet et la clé `anon` dans **Project Settings > API**.

## 4. Lancer l'appli

```bash
flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=xxx
```

Ne mets jamais ces clés dans le code ni dans Git.

## 5. Publier

- **Android** : `flutter build appbundle --obfuscate --split-debug-info=build/symbols`
- **iOS** : nécessite un Mac avec Xcode (ou un service cloud comme Codemagic) et un compte Apple Developer.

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
