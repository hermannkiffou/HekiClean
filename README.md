# Heki Clean

Application mobile de pressing à domicile de **Heki Africa** : ramassage, lavage/pressing, livraison.
Flutter · Clean Architecture · Riverpod · go_router. L'authentification appelle le backend Spring Boot ; le catalogue et les commandes utilisent encore les sources de données simulées.

## Lancer
```bash
flutter pub get
flutter run
flutter test
```
Flutter 3.47.1 / Dart 3.13.1.

## Identité visuelle (reprise du site Heki Africa)
- Police **Outfit** (400 à 800), embarquée dans `assets/fonts/` — aucune dépendance réseau.
- Couleurs : bleu `#102753`, or `#F7C528`, or doux `#FDF0BF`, crème `#F4F7FC`.
- Boutons pilule, cartes à bordure de 2 px, icônes qui s'illuminent à tour de rôle (animation « pulse »), mode sombre.
- Typographie agrandie de 8 % : facteur `kFontScale` dans `core/theme/app_theme.dart`.
- Navigation : barre « bulles » (`core/widgets/bubble_nav_bar.dart`), inspirée de `animated_bubble_navigation_bar` (MIT). Couleurs modifiables par paramètres.
- Chargements : SpinKit **PulsingGrid** (`HekiLoader`). Sur un bouton, le bouton disparaît et le loader prend sa place.

## Paiement et logistique
- Moyens : Orange Money, MTN Mobile Money, Wave, **espèces au ramassage**, espèces à la livraison.
- Frais de **logistique** (ramassage et livraison) : 1 000 FCFA, ajoutés au total (`CalculateOrderPricing.logisticsFee`).

## Architecture
Chaque fonctionnalité suit les trois couches ; les dépendances vont toujours vers le **domain**.

```
lib/
  core/            # thème, routeur, widgets partagés, utilitaires, erreurs
  features/
    auth/ catalog/ cart/ checkout/ orders/ home/ profile/
      domain/        # entités, interfaces de repositories, use cases (Dart pur)
      data/          # sources distantes (auth) et simulées (autres fonctions), repositories
      presentation/  # providers Riverpod (+ injection), pages, widgets
```
- **Brancher les autres fonctions à l'API** : remplacer leurs sources simulées — le domaine et l'interface restent séparés des appels réseau.
- Les entités n'embarquent pas d'`IconData` : le domaine porte une `iconKey`, traduite dans la présentation.

## Parcours
Splash → Onboarding → Connexion/Inscription → Accueil → Catalogue (filtre par service)
→ Panier → Ramassage & livraison (adresse, dates, créneaux) → Paiement → Suivi (timeline)
→ Historique → Profil (adresses, paiements, mode sombre).

## Android
`android/` est celui de ton projet : seuls le nom (« Heki Clean ») et les icônes de lancement ont été modifiés.
Pour iOS, les icônes restent à générer.
# API d'authentification

L'application appelle les routes Spring Boot `/api/v1/auth/register`, `/login` et `/logout`. L'URL de base est configurable à la compilation avec `HEKI_API_BASE_URL` ; par défaut, elle cible `http://10.0.2.2:8080/api/v1` pour un émulateur Android.

Pour construire une APK de test branchée sur le backend déployé :

```bash
./tool/build_apk_render.sh
```

Le script vérifie que l'URL Render est bien embarquée dans l'APK. Sans ce
`--dart-define`, l'app vise l'émulateur (`10.0.2.2`) et reste injoignable
depuis un téléphone.

Pour un téléphone physique en développement local, passe l'adresse IP du PC
qui exécute Spring Boot, par exemple :

```bash
flutter run --dart-define=HEKI_API_BASE_URL=http://192.168.1.20:8080/api/v1
```

Remplace `192.168.1.20` par l'adresse du PC. Le téléphone et le PC doivent être sur le même réseau. Les requêtes HTTP en clair ne sont autorisées que dans la variante Android debug ; les versions de production doivent utiliser l'URL HTTPS du backend déployé.

Le jeton et les informations de session sont conservés dans le stockage sécurisé de l'appareil. Au lancement, la session est restaurée si son jeton n'est pas expiré.
