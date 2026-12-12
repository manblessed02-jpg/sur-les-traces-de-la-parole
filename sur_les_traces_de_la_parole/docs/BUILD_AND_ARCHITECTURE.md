# Guide d'installation, de compilation et d'architecture (Budget 0 F)

## 1. Architecture technique du projet

```text
sur_les_traces_de_la_parole/
├── lib/
│   ├── main.dart                     # Point d'entrée (SplashScreen)
│   ├── theme/app_theme.dart          # Palette officielle (vert profond, or doux, ivoire...)
│   ├── models/                       # Modèles de données purs
│   │   ├── board_tile.dart           # Case du plateau (40 cases, 8 familles)
│   │   ├── pawn.dart                 # 6 pions originaux
│   │   ├── player.dart               # Joueur (humain ou IA, niveaux 1..5)
│   │   ├── biblical_card.dart        # Carte biblique (catégories A..F, niveaux 1..3)
│   │   ├── event_card.dart           # Carte Événement
│   │   ├── game_room.dart            # Salle multijoueur synchronisée
│   │   └── user_profile.dart         # Profil joueur
│   ├── data/
│   │   ├── board_data.dart           # 40 cases vérifiées (LSG 1910)
│   │   ├── events_data.dart          # 8 cartes Événement
│   │   ├── cards_data.dart           # Agrégation des 204 cartes
│   │   └── cards/cards_cat_[a..f].dart
│   ├── engine/
│   │   ├── game_engine.dart          # Moteur de règles pur (testable unitairement)
│   │   └── ai_controller.dart        # IA à 3 niveaux (Débutant, Intermédiaire, Expert)
│   ├── services/
│   │   ├── multiplayer_service.dart  # Interface multijoueur + boucle locale
│   │   ├── sound_service.dart        # Sons discrets et haptique
│   │   └── storage_service.dart      # Historique, stats, versets et badges
│   ├── widgets/                      # Composants réutilisables (plateau, dés, cartes, enchères)
│   └── screens/                      # Écrans de l'application (11 écrans)
├── test/
│   ├── game_engine_test.dart
│   ├── multiplayer_test.dart
│   └── progression_test.dart
└── firebase/
    ├── firestore.rules               # Règles de sécurité Firestore
    └── functions/index.ts            # Cloud Function anti-triche
```

---

## 2. Prérequis gratuits (Budget 0 F)

1. **Flutter SDK** (gratuit, open-source) : https://docs.flutter.dev/get-started/install
2. **VS Code** (gratuit) avec l'extension **Flutter** + **Dart**.
3. **Android Studio** (gratuit) pour installer le **Android SDK** et un émulateur Android.

Vérifier l'installation dans un terminal :
```bash
flutter doctor
```

---

## 3. Initialiser et tester le projet

```bash
cd sur_les_traces_de_la_parole
flutter create . --platforms=android,ios
flutter pub get
flutter analyze
flutter test
```
> Note : `flutter create . --platforms=android,ios` génère proprement les dossiers natifs `android/` et `ios/` adaptés à ta version locale de Flutter sans écraser `lib/` ni `test/`.

---

## 4. Compilation Android (APK gratuit)

### Sur ton ordinateur
```bash
# Tester sur téléphone branché en USB (mode développeur) ou émulateur
flutter run

# Générer un fichier APK installable sur n'importe quel téléphone Android
flutter build apk --release
```
L'APK généré se trouve dans :
`build/app/outputs/flutter-apk/app-release.apk`

### Alternative gratuite sans PC puissant (GitHub Actions)
Tu peux pousser le dossier sur un dépôt **GitHub** (gratuit) et utiliser un workflow `subosito/flutter-action@v2` pour compiler `app-release.apk` gratuitement dans le cloud.

---

## 5. Compilation iOS (iPhone / iPad)

La compilation iOS nécessite **macOS** et **Xcode** (gratuit sur le Mac App Store) :
```bash
cd sur_les_traces_de_la_parole
flutter build ios --release
```
Puis ouvre `ios/Runner.xcworkspace` dans Xcode pour installer sur ton iPhone (gratuit avec un compte Apple personnel en mode développement) ou publier sur l'App Store.
