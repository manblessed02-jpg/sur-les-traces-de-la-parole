import 'package:flutter/material.dart';
import '../engine/game_engine.dart';
import '../models/biblical_card.dart';
import '../models/pawn.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';

/// Écran de configuration : Mode Solo (vs IA) ou Multijoueur local (2 à 6 joueurs),
/// choix Compétition/Coopération et filtre de difficulté des cartes.
class SetupScreen extends StatefulWidget {
  final bool soloMode;

  const SetupScreen({super.key, this.soloMode = false});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late int _playerCount;
  AiDifficulty _aiDifficulty = AiDifficulty.intermediaire;
  GameRuleMode _ruleMode = GameRuleMode.competition;
  DifficultyLevel? _difficultyFilter;

  late final List<TextEditingController> _nameControllers;
  late final List<bool> _isAiSlot;

  final List<PawnType> _selectedPawns = [
    PawnType.lampe,
    PawnType.livre,
    PawnType.colombe,
    PawnType.couronne,
    PawnType.ancre,
    PawnType.olivier,
  ];

  @override
  void initState() {
    super.initState();
    _playerCount = 2;
    _isAiSlot = [
      false,
      widget.soloMode,
      widget.soloMode,
      widget.soloMode,
      widget.soloMode,
      widget.soloMode,
    ];
    _nameControllers = [
      TextEditingController(text: 'Joueur 1'),
      TextEditingController(text: widget.soloMode ? 'IA Sagesse' : 'Joueur 2'),
      TextEditingController(text: widget.soloMode ? 'IA Parcours' : 'Joueur 3'),
      TextEditingController(text: widget.soloMode ? 'IA Lumière' : 'Joueur 4'),
      TextEditingController(text: widget.soloMode ? 'IA Grâce' : 'Joueur 5'),
      TextEditingController(text: widget.soloMode ? 'IA Espérance' : 'Joueur 6'),
    ];
  }

  @override
  void dispose() {
    for (final c in _nameControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _startGame() {
    final activePawns = _selectedPawns.take(_playerCount).toList();
    if (activePawns.toSet().length != _playerCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chaque joueur doit choisir un pion différent.'),
          backgroundColor: AppTheme.bordeaux,
        ),
      );
      return;
    }

    final players = List.generate(_playerCount, (i) {
      final rawName = _nameControllers[i].text.trim();
      final isAi = _isAiSlot[i];
      final name = rawName.isEmpty
          ? (isAi ? 'Ordinateur $i' : 'Joueur ${i + 1}')
          : rawName;
      return Player(
        id: 'p_${i + 1}',
        nom: name,
        pawn: GamePawn.fromType(_selectedPawns[i]),
        isAi: isAi,
        aiDifficulty: isAi ? _aiDifficulty : null,
      );
    });

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          players: players,
          ruleMode: _ruleMode,
          difficultyFilter: _difficultyFilter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAnyAi = _isAiSlot.take(_playerCount).any((e) => e);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.soloMode
              ? 'Mode Solo contre l\'IA'
              : 'Configuration multijoueur local',
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Nombre de participants (2 à 6)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.vertProfond,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [2, 3, 4, 5, 6].map((count) {
                            final selected = _playerCount == count;
                            return ChoiceChip(
                              label: Text('$count joueurs'),
                              selected: selected,
                              selectedColor: AppTheme.vertProfond,
                              labelStyle: TextStyle(
                                color: selected
                                    ? AppTheme.ivoire
                                    : AppTheme.texteSombre,
                                fontWeight: FontWeight.w700,
                              ),
                              onSelected: (_) =>
                                  setState(() => _playerCount = count),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Mode de jeu',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.vertProfond,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<GameRuleMode>(
                          segments: GameRuleMode.values
                              .map((m) => ButtonSegment(
                                    value: m,
                                    label: Text(m.label),
                                  ))
                              .toList(),
                          selected: {_ruleMode},
                          onSelectionChanged: (val) =>
                              setState(() => _ruleMode = val.first),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _ruleMode == GameRuleMode.cooperation
                              ? 'Coopération : tous les joueurs unissent leurs points pour atteindre l\'objectif collectif !'
                              : 'Compétition : le premier à atteindre l\'objectif ou 2 familles complètes gagne.',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.texteDoux,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Niveau des cartes bibliques',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.vertProfond,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ChoiceChip(
                              label: const Text('Toutes'),
                              selected: _difficultyFilter == null,
                              selectedColor: AppTheme.bleuRoyal,
                              labelStyle: TextStyle(
                                color: _difficultyFilter == null
                                    ? Colors.white
                                    : AppTheme.texteSombre,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) =>
                                  setState(() => _difficultyFilter = null),
                            ),
                            ...DifficultyLevel.values.map((lvl) {
                              final sel = _difficultyFilter == lvl;
                              return ChoiceChip(
                                label: Text(lvl.label),
                                selected: sel,
                                selectedColor: AppTheme.bleuRoyal,
                                labelStyle: TextStyle(
                                  color:
                                      sel ? Colors.white : AppTheme.texteSombre,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) =>
                                    setState(() => _difficultyFilter = lvl),
                              );
                            }),
                          ],
                        ),
                        if (hasAnyAi) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Niveau de l\'intelligence artificielle',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.vertProfond,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SegmentedButton<AiDifficulty>(
                            segments: AiDifficulty.values
                                .map((d) => ButtonSegment(
                                      value: d,
                                      label: Text(d.label),
                                    ))
                                .toList(),
                            selected: {_aiDifficulty},
                            onSelectionChanged: (val) {
                              setState(() => _aiDifficulty = val.first);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < _playerCount; i++) ...[
                  _buildPlayerConfigCard(i),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _startGame,
                  icon: const Icon(Icons.casino_rounded),
                  label: const Text('Commencer la partie'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerConfigCard(int index) {
    final currentPawn = GamePawn.fromType(_selectedPawns[index]);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: currentPawn.color,
                  foregroundColor: Colors.white,
                  child: Icon(currentPawn.icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _nameControllers[index],
                    decoration: InputDecoration(
                      labelText: _isAiSlot[index]
                          ? 'Nom de l\'adversaire IA'
                          : 'Nom du joueur ${index + 1}',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                if (index > 0) ...[
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('IA'),
                    selected: _isAiSlot[index],
                    onSelected: (val) {
                      setState(() {
                        _isAiSlot[index] = val;
                        if (val &&
                            _nameControllers[index].text.startsWith('Joueur')) {
                          _nameControllers[index].text = 'IA $index';
                        } else if (!val &&
                            _nameControllers[index].text.startsWith('IA')) {
                          _nameControllers[index].text = 'Joueur ${index + 1}';
                        }
                      });
                    },
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Choisis le pion :',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.texteDoux,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: GamePawn.allPawns.map((pawn) {
                final isSelected = _selectedPawns[index] == pawn.type;
                return ChoiceChip(
                  avatar: Icon(
                    pawn.icon,
                    size: 18,
                    color: isSelected ? Colors.white : pawn.color,
                  ),
                  label: Text(pawn.nom),
                  selected: isSelected,
                  selectedColor: pawn.color,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.texteSombre,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedPawns[index] = pawn.type;
                    });
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
