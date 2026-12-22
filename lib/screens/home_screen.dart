import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/cards_data.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'bible_reader_screen.dart';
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
  static const String _lumenPwaUrl = 'https://manblessed02-jpg.github.io/lumen/';
  static const String _lumenApkUrl =
      'https://github.com/manblessed02-jpg/lumen/releases/latest';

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

  void _showLumenDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.ivoire,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.orDoux, width: 1.5),
        ),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFFD99B26)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Découvrir LUMEN',
                style: TextStyle(
                  color: Color(0xFF1D5B66),
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'LUMEN — Guidé par la Parole propose 32 études doctrinales en 4 parcours pour éclairer les passages bibliques à la lumière de l’œuvre accomplie de Christ, avec narration vocale et illustrations animées.',
              style: TextStyle(fontSize: 13.5, height: 1.4),
            ),
            SizedBox(height: 12),
            Text(
              'Choisissez un lien à copier pour l’ouvrir dans votre navigateur :',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.texteDoux,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: _lumenPwaUrl));
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Lien Web (PWA) de LUMEN copié !'),
                ),
              );
            },
            icon: const Icon(Icons.public, size: 18),
            label: const Text('Copier Web (PWA)'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: _lumenApkUrl));
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Lien APK Android de LUMEN copié !'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1D5B66),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Copier APK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSaved = _storage.hasSavedGame();
    final musicOn = SoundService.instance.musicEnabled;

    return Scaffold(
      backgroundColor: AppTheme.ivoire,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Banderole illustrée en arrière-plan de la zone d'en-tête
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/home_banner.jpg'),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                foregroundDecoration: null,
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.42),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppTheme.ivoire,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppTheme.bordureCarmin, width: 3.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/app_logo.png',
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'SUR LES TRACES\nDE LA PAROLE',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.ivoire,
                              letterSpacing: 1.1,
                              height: 1.15,
                              shadows: [
                                Shadow(
                                  color: Colors.black87,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Tooltip(
                        message: musicOn
                            ? 'Couper la musique'
                            : 'Activer la musique',
                        child: Material(
                          color: Colors.black.withOpacity(0.45),
                          shape: CircleBorder(
                            side: BorderSide(
                              color: AppTheme.orDoux.withOpacity(0.75),
                              width: 1.2,
                            ),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () async {
                              await SoundService.instance
                                  .setMusicEnabled(!musicOn);
                              if (mounted) setState(() {});
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                musicOn
                                    ? Icons.music_note_rounded
                                    : Icons.music_off_rounded,
                                size: 20,
                                color: musicOn
                                    ? AppTheme.orClair
                                    : AppTheme.ivoire.withOpacity(0.7),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    children: [
                      // Slogan parfaitement visible avec fort contraste
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.vertProfond,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppTheme.orDoux, width: 1.6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          '« Lance les dés, ouvre ta Bible, découvre les trésors de la Parole ! »',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.orClair,
                            fontSize: 13.5,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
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
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const BibleReaderScreen(),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.vertProfond,
                                  side: const BorderSide(
                                      color: AppTheme.vertProfond, width: 1.5),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(Icons.menu_book_rounded),
                                label: const Text(
                                  'Bible & Commentaires (LSG 1910)',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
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
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: _showLumenDialog,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF1D5B66),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        icon: const Icon(
                          Icons.auto_awesome,
                          size: 18,
                          color: Color(0xFFD99B26),
                        ),
                        label: const Text(
                          'Découvrir aussi LUMEN — Guidé par la Parole',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Conçu par le Pasteur DOUKROU JEAN-VICTORIA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.texteDoux,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
