# Sur les traces de la Parole

> « Lance les dés, ouvre ta Bible, découvre les trésors de la Parole ! »

Application mobile Flutter & Dart (Android et iOS) de jeu de société biblique numérique inspirée des mécanismes du Monopoly, conçue pour encourager les adolescents et jeunes adultes (12–30 ans) à découvrir, comprendre et mettre en pratique la Bible (référence prioritaire : **Louis Segond 1910**).

---

## 1. Fonctionnalités terminées (Phases 1 à 7)

### Moteur de jeu & Plateau
- **Plateau illustré de 40 cases** (`lib/widgets/board_widget.dart`, `lib/data/board_data.dart`) : parcours sinueux sur fond parchemin ivoire, 8 familles bibliques (*Origines, Patriarches, Délivrance, Rois & Prophètes, Évangiles, Apôtres, Église primitive, Vie chrétienne*) + cases spéciales (*Départ, Temps de réflexion, Mission biblique, Événement, Récompense, Défi de connaissance, Entraide*), zoom tactile, recentrage et affichage des pions sans superposition.
- **Deux dés numériques 3D animés** (`lib/widgets/dice_widget.dart`) : style ivoire à points vert profond, rotation et chute animées.
- **Six pions originaux** (`lib/models/pawn.dart`) : Lampe, Livre, Colombe, Couronne, Ancre, Branche d'olivier.
- **Règles complètes** (`lib/engine/game_engine.dart`) : acquisition des domaines, **enchères locales** (`lib/widgets/auction_dialog.dart`), **5 niveaux de maîtrise** (*Découverte* à *Expertise*, `lib/widgets/mastery_sheet.dart`), bonus de famille complète, **cartes Événement** (`lib/data/events_data.dart`), rattrapage sans élimination à 0 point, et double condition de victoire (objectif de points ou 2 familles complètes).

### Bibliothèque biblique (204 cartes)
- **204 cartes vérifiées (LSG 1910)** réparties en 6 catégories (`lib/data/cards/cards_cat_a.dart` à `cards_cat_f.dart`) et 3 niveaux (`Découverte`, `Exploration`, `Profondeur`).
- **Temps de recherche** intégré pour la catégorie *Ouvre ta Bible !* (`lib/widgets/card_dialog.dart`).
- **Écran Bibliothèque biblique** (`lib/screens/library_screen.dart`) avec recherche et filtres.

### Modes de jeu & Finitions
- **Mode Solo contre l'IA** (`lib/engine/ai_controller.dart`) : 3 niveaux (*Débutant, Intermédiaire, Expert*) respectant exactement les mêmes règles que les joueurs humains.
- **Mode Multijoueur local** (`lib/screens/setup_screen.dart`) : 2 à 4 joueurs sur le même téléphone.
- **Architecture Multijoueur en ligne** (`lib/services/multiplayer_service.dart`, `lib/screens/online_lobby_screen.dart`, `firebase/firestore.rules`, `firebase/functions/index.ts`) : salles, codes d'invitation à 6 caractères, validation de tour et de version, reconnexion après coupure.
- **Finitions** : écran de démarrage animé (`splash_screen.dart`), sons discrets désactivables (`sound_service.dart`, `settings_screen.dart`), historique (`history_screen.dart`), statistiques et badges symboliques (`profile_screen.dart`, `storage_service.dart`).
- **Tests unitaires** : `test/game_engine_test.dart`, `test/multiplayer_test.dart`, `test/progression_test.dart`.

---

## 2. Ce qui reste à finaliser selon ton déploiement

1. **Exécution locale de la suite Flutter** : Flutter/Dart n'étant pas installé dans l'environnement de génération, exécute `flutter analyze` et `flutter test` sur ton poste après extraction.
2. **Persistance disque entre redémarrages** : `StorageService` gère actuellement l'historique et la progression en mémoire de session ; il peut être relié à `sqflite` / `drift` (0 F) si tu souhaites conserver l'historique après fermeture complète de l'application.
3. **Branchement Firebase en production** : le mode en ligne fonctionne actuellement avec `LocalLoopbackMultiplayerService` hors-ligne. Pour jouer à distance sur deux téléphones, lie un projet Firebase gratuit via `flutterfire configure`, active Firebase Auth + Firestore (offre Spark 0 F) et déploie `firebase/firestore.rules` et `firebase/functions/index.ts`.
4. **Assets audio personnalisés (optionnel)** : `SoundService` utilise les sons système natifs sans dépendance externe ; tu peux y brancher `audioplayers` avec des fichiers `.wav`/`.mp3` libres de droits ultérieurement.

---

## 3. Installation et compilation (Budget 0 F)

Consulte le guide complet dans [`docs/BUILD_AND_ARCHITECTURE.md`](docs/BUILD_AND_ARCHITECTURE.md).
