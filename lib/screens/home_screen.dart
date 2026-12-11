import 'package:flutter/material.dart';
import '../data/cards_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';
import 'history_screen.dart';
import 'library_screen.dart';
import 'online_lobby_screen.dart';
import 'profile_screen.dart';
import 'rules_screen.dart';
import 'settings_screen.dart';
import 'setup_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService.instance;

  Future<void> _resumeSavedGame() async {
    final saved = _storage.loadActiveGame();
    if (saved == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(savedEngineJson: saved),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasSaved = _storage.hasSavedGame();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.boisTable,
              AppTheme.vertProfond,
              AppTheme.ivoire,
            ],
            stops: [0.0, 0.36, 0.36],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.ivoire,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.bordureCarmin, width: 3.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.32),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        size: 56,
                        color: AppTheme.boisTable,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'SUR LES TRACES\nDE LA PAROLE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.ivoire,
                        letterSpacing: 1.1,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppTheme.orDoux.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.orDoux),
                      ),
                      child: const Text(
                        '« Lance les dés, ouvre ta Bible, découvre les trésors de la Parole ! »',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.orClair,
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (hasSaved) ...[
                              ElevatedButton.icon(
                                onPressed: _resumeSavedGame,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.orDoux,
                                  foregroundColor: AppTheme.boisTable,
                                ),
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Continuer la partie'),
                              ),
                              const SizedBox(height: 10),
                            ],
                            ElevatedButton.icon(
                              onPressed: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const SetupScreen(soloMode: true),
                                  ),
                                );
                                if (mounted) setState(() {});
                              },
                              icon: const Icon(Icons.smart_toy_outlined),
                              label: const Text('Mode Solo (contre l\'IA)'),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              onPressed: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const SetupScreen(soloMode: false),
                                  ),
                                );
                                if (mounted) setState(() {});
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.ocreTerritoire,
                              ),
                              icon: const Icon(Icons.groups_rounded),
                              label: const Text('Multijoueur local (2 à 6)'),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const OnlineLobbyScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.merGalilee,
                              ),
                              icon: const Icon(Icons.wifi_tethering),
                              label: const Text('Jouer avec des amis (En ligne)'),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const LibraryScreen(),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.boisTable,
                                side: const BorderSide(
                                    color: AppTheme.boisClair, width: 1.5),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Icons.library_books_outlined),
                              label: Text(
                                'Bibliothèque biblique (${CardsData.initialCards.length} cartes)',
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _MiniNavButton(
                                  icon: Icons.emoji_events_outlined,
                                  label: 'Badges',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const ProfileScreen(),
                                    ),
                                  ),
                                ),
                                _MiniNavButton(
                                  icon: Icons.history,
                                  label: 'Historique',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const HistoryScreen(),
                                    ),
                                  ),
                                ),
                                _MiniNavButton(
                                  icon: Icons.help_outline,
                                  label: 'Règles',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const RulesScreen(),
                                    ),
                                  ),
                                ),
                                _MiniNavButton(
                                  icon: Icons.settings_outlined,
                                  label: 'Paramètres',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const SettingsScreen(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MiniNavButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.boisTable, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.boisTable,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
