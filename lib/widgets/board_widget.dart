import 'package:flutter/material.dart';
import '../models/board_tile.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';

/// Plateau carré de 40 cases inspiré du visuel de référence :
/// fond parchemin ivoire, parcours sinueux de cases arrondies colorées par
/// famille biblique, médaillons thématiques illustrés, niveaux de maîtrise et
/// pions sans superposition.
class GameBoardWidget extends StatefulWidget {
  final List<BoardTile> tiles;
  final List<Player> players;
  final String currentPlayerId;
  final Player? Function(int tileIndex) ownerOfTile;
  final void Function(BoardTile tile) onTileTap;

  const GameBoardWidget({
    super.key,
    required this.tiles,
    required this.players,
    required this.currentPlayerId,
    required this.ownerOfTile,
    required this.onTileTap,
  });

  @override
  State<GameBoardWidget> createState() => _GameBoardWidgetState();
}

class _GameBoardWidgetState extends State<GameBoardWidget>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformController =
      TransformationController();
  late final AnimationController _pulseController;

  static const List<Offset> _pathCoords = [
    Offset(0.42, 0.22), // 0: DÉPART
    Offset(0.32, 0.14), // 1
    Offset(0.22, 0.10), // 2
    Offset(0.11, 0.10), // 3
    Offset(0.10, 0.21), // 4
    Offset(0.18, 0.29), // 5
    Offset(0.10, 0.39), // 6
    Offset(0.10, 0.50), // 7
    Offset(0.19, 0.58), // 8
    Offset(0.11, 0.68), // 9
    Offset(0.11, 0.80), // 10
    Offset(0.19, 0.89), // 11
    Offset(0.30, 0.89), // 12
    Offset(0.35, 0.78), // 13
    Offset(0.35, 0.66), // 14
    Offset(0.35, 0.54), // 15
    Offset(0.45, 0.48), // 16
    Offset(0.47, 0.60), // 17
    Offset(0.47, 0.72), // 18
    Offset(0.47, 0.84), // 19
    Offset(0.58, 0.89), // 20
    Offset(0.69, 0.89), // 21
    Offset(0.80, 0.89), // 22
    Offset(0.89, 0.84), // 23
    Offset(0.89, 0.72), // 24
    Offset(0.79, 0.65), // 25
    Offset(0.68, 0.68), // 26
    Offset(0.66, 0.56), // 27
    Offset(0.76, 0.50), // 28
    Offset(0.88, 0.52), // 29
    Offset(0.89, 0.40), // 30
    Offset(0.89, 0.28), // 31
    Offset(0.89, 0.16), // 32
    Offset(0.80, 0.10), // 33
    Offset(0.69, 0.10), // 34
    Offset(0.64, 0.21), // 35
    Offset(0.74, 0.29), // 36
    Offset(0.64, 0.36), // 37
    Offset(0.54, 0.30), // 38
    Offset(0.53, 0.17), // 39
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _transformController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final boardSize = constraints.maxWidth < constraints.maxHeight
                ? constraints.maxWidth
                : constraints.maxHeight;

            return Center(
              child: SizedBox(
                width: boardSize,
                height: boardSize,
                child: InteractiveViewer(
                  transformationController: _transformController,
                  minScale: 1.0,
                  maxScale: 3.0,
                  boundaryMargin: const EdgeInsets.all(24),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const RadialGradient(
                        center: Alignment.center,
                        radius: 0.9,
                        colors: [
                          Color(0xFFFDFBF7),
                          AppTheme.ivoire,
                          Color(0xFFF0E6D2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.vertProfond,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.22),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: _buildWindingBoard(boardSize),
                  ),
                ),
              ),
            );
          },
        ),
        Positioned(
          right: 8,
          bottom: 8,
          child: FloatingActionButton.small(
            heroTag: 'resetZoomBtn',
            backgroundColor: AppTheme.vertProfond.withOpacity(0.92),
            foregroundColor: AppTheme.ivoire,
            tooltip: 'Recentrer le plateau',
            onPressed: _resetZoom,
            child: const Icon(Icons.center_focus_strong),
          ),
        ),
      ],
    );
  }

  Widget _buildWindingBoard(double boardSize) {
    final tileSize = (boardSize * 0.088).clamp(24.0, 48.0);

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _PathLinePainter(coords: _pathCoords),
          ),
        ),
        _buildMedallion(
          boardSize,
          const Offset(0.24, 0.20),
          Icons.water,
          'Création & Noé',
          const Color(0xFF2D6A4F),
        ),
        _buildMedallion(
          boardSize,
          const Offset(0.22, 0.44),
          Icons.terrain,
          'Patriarches',
          const Color(0xFFD4AF37),
        ),
        _buildMedallion(
          boardSize,
          const Offset(0.24, 0.74),
          Icons.waves,
          'Exode & Loi',
          const Color(0xFFC25E3E),
        ),
        _buildMedallion(
          boardSize,
          const Offset(0.58, 0.76),
          Icons.auto_stories,
          'Rois & Prophètes',
          const Color(0xFF722F37),
        ),
        _buildMedallion(
          boardSize,
          const Offset(0.77, 0.76),
          Icons.brightness_high,
          'Évangiles',
          const Color(0xFF1E3A8A),
        ),
        _buildMedallion(
          boardSize,
          const Offset(0.77, 0.40),
          Icons.local_fire_department,
          'Pentecôte & Église',
          const Color(0xFF0F766E),
        ),
        _buildCenterDeckBadge(boardSize),
        for (int i = 0; i < widget.tiles.length; i++)
          _buildTileNode(widget.tiles[i], _pathCoords[i], boardSize, tileSize),
      ],
    );
  }

  Widget _buildMedallion(
    double boardSize,
    Offset normPos,
    IconData icon,
    String label,
    Color color,
  ) {
    final size = (boardSize * 0.11).clamp(32.0, 56.0);
    return Positioned(
      left: normPos.dx * boardSize - size / 2,
      top: normPos.dy * boardSize - size / 2,
      width: size,
      child: Opacity(
        opacity: 0.85,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size * 0.68,
              height: size * 0.68,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.6), width: 1.2),
              ),
              child: Icon(icon, size: size * 0.38, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: (boardSize * 0.019).clamp(6.0, 9.0),
                fontWeight: FontWeight.w700,
                color: AppTheme.texteDoux,
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterDeckBadge(double boardSize) {
    final w = (boardSize * 0.21).clamp(68.0, 120.0);
    final h = (boardSize * 0.13).clamp(42.0, 74.0);
    return Positioned(
      left: boardSize * 0.49 - w / 2,
      top: boardSize * 0.37 - h / 2,
      width: w,
      height: h,
      child: Transform.rotate(
        angle: -0.06,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppTheme.vertProfond,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.orDoux, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 6,
                offset: const Offset(2, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: (h * 0.32).clamp(12.0, 22.0),
                color: AppTheme.orClair,
              ),
              const SizedBox(height: 2),
              Text(
                'SUR LES TRACES\nDE LA PAROLE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: (w * 0.085).clamp(6.0, 9.5),
                  fontWeight: FontWeight.w900,
                  color: AppTheme.ivoire,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTileNode(
    BoardTile tile,
    Offset normPos,
    double boardSize,
    double tileSize,
  ) {
    final owner = widget.ownerOfTile(tile.index);
    final masteryLevel = owner?.tileMasteryLevels[tile.index] ?? 0;
    final playersHere =
        widget.players.where((p) => p.position == tile.index).toList();
    final isStart = tile.index == 0;
    final nodeSize = isStart ? tileSize * 1.22 : tileSize;

    return Positioned(
      left: normPos.dx * boardSize - nodeSize / 2,
      top: normPos.dy * boardSize - nodeSize / 2,
      width: nodeSize,
      height: nodeSize,
      child: GestureDetector(
        onTap: () => widget.onTileTap(tile),
        child: Container(
          decoration: BoxDecoration(
            color: isStart
                ? AppTheme.vertProfond
                : (tile.isCorner ? AppTheme.orDoux : tile.familyColor),
            shape: isStart ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isStart ? null : BorderRadius.circular(7),
            border: Border.all(
              color: owner != null ? owner.pawn.color : AppTheme.ivoire,
              width: owner != null ? 2.4 : 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 3,
                offset: const Offset(1, 2),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isStart ? 'DÉPART' : '${tile.index + 1}',
                      style: TextStyle(
                        fontSize: (nodeSize * 0.24).clamp(6.5, 10.5),
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                    if (!isStart)
                      Text(
                        tile.nom,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: (nodeSize * 0.17).clamp(5.0, 7.5),
                          color: Colors.white.withOpacity(0.95),
                          fontWeight: FontWeight.w600,
                          height: 1.0,
                        ),
                      ),
                  ],
                ),
              ),
              // Indicateur du niveau de maîtrise (1 à 5) en haut à droite
              if (masteryLevel > 0)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppTheme.orClair,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'N$masteryLevel',
                      style: TextStyle(
                        fontSize: (nodeSize * 0.18).clamp(5.0, 7.5),
                        fontWeight: FontWeight.w900,
                        color: AppTheme.vertProfond,
                      ),
                    ),
                  ),
                ),
              if (playersHere.isNotEmpty)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 1,
                    children: playersHere.map((p) {
                      final isActive = p.id == widget.currentPlayerId;
                      return AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final scale = isActive
                              ? 1.0 + (_pulseController.value * 0.22)
                              : 1.0;
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: (nodeSize * 0.36).clamp(9.0, 16.0),
                              height: (nodeSize * 0.36).clamp(9.0, 16.0),
                              decoration: BoxDecoration(
                                color: p.pawn.color,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 1),
                              ),
                              child: Icon(
                                p.pawn.icon,
                                size: (nodeSize * 0.24).clamp(6.0, 11.0),
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PathLinePainter extends CustomPainter {
  final List<Offset> coords;

  _PathLinePainter({required this.coords});

  @override
  void paint(Canvas canvas, Size size) {
    if (coords.length < 2) return;
    final paint = Paint()
      ..color = AppTheme.orDoux.withOpacity(0.55)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(coords[0].dx * size.width, coords[0].dy * size.height);
    for (int i = 1; i < coords.length; i++) {
      path.lineTo(coords[i].dx * size.width, coords[i].dy * size.height);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PathLinePainter oldDelegate) => false;
}
