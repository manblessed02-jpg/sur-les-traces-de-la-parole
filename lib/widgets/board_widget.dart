import 'package:flutter/material.dart';
import '../models/board_tile.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';

/// Plateau carré ordonné de 40 cases (style Monopoly classique, 4 côtés de 10 cases)
/// avec identité visuelle bois sculpté, bordure carmin, carte biblique centrale
/// (montagnes, Jourdain, mer turquoise) et cases ivoire ultra-lisibles.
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
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.boisTable,
            AppTheme.boisClair,
            AppTheme.boisTable,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(6),
      child: Stack(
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
                    maxScale: 3.5,
                    boundaryMargin: const EdgeInsets.all(24),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.boisTable,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppTheme.bordureCarmin,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.45),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: _buildSquareBoard(boardSize - 8),
                      ),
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
              backgroundColor: AppTheme.boisTable.withOpacity(0.92),
              foregroundColor: AppTheme.orClair,
              tooltip: 'Recentrer le plateau',
              onPressed: _resetZoom,
              child: const Icon(Icons.center_focus_strong),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSquareBoard(double innerSize) {
    // 2 coins (ratio 1.45) + 9 cases latérales (ratio 1.0) = 11.9 unités
    final edge = innerSize / 11.9;
    final corner = edge * 1.45;
    final centerSpan = edge * 9;

    return Stack(
      children: [
        // Centre illustré (carte biblique 3D : montagnes, Jourdain, mer turquoise)
        Positioned(
          left: corner,
          top: corner,
          width: centerSpan,
          height: centerSpan,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _BiblicalTerrainPainter(),
                ),
              ),
              Center(
                child: _buildCenterPlaque(centerSpan),
              ),
            ],
          ),
        ),
        // Les 40 cases ordonnées sur les 4 côtés
        for (final tile in widget.tiles)
          _buildOrderedTile(tile, innerSize, edge, corner),
      ],
    );
  }

  Widget _buildCenterPlaque(double centerSpan) {
    final plaqueWidth = (centerSpan * 0.64).clamp(110.0, 260.0);
    return Container(
      width: plaqueWidth,
      padding: EdgeInsets.symmetric(
        horizontal: centerSpan * 0.04,
        vertical: centerSpan * 0.035,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.boisTable, AppTheme.boisClair],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.orDoux, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: (centerSpan * 0.11).clamp(18.0, 38.0),
            color: AppTheme.orClair,
          ),
          const SizedBox(height: 4),
          Text(
            'SUR LES TRACES\nDE LA PAROLE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: (centerSpan * 0.052).clamp(9.0, 17.0),
              fontWeight: FontWeight.w900,
              color: AppTheme.ivoire,
              letterSpacing: 0.6,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Appuie sur une case ou pince pour zoomer',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: (centerSpan * 0.028).clamp(6.5, 10.5),
              color: AppTheme.orClair.withOpacity(0.92),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderedTile(
    BoardTile tile,
    double innerSize,
    double edge,
    double corner,
  ) {
    final i = tile.index;
    late double left;
    late double top;
    late double width;
    late double height;
    late _TileSide side;

    if (i == 0) {
      // Coin bas-droite : DÉPART
      left = innerSize - corner;
      top = innerSize - corner;
      width = corner;
      height = corner;
      side = _TileSide.corner;
    } else if (i >= 1 && i <= 9) {
      // Côté bas (droite -> gauche)
      left = corner + (9 - i) * edge;
      top = innerSize - corner;
      width = edge;
      height = corner;
      side = _TileSide.bottom;
    } else if (i == 10) {
      // Coin bas-gauche : TEMPS DE RÉFLEXION
      left = 0;
      top = innerSize - corner;
      width = corner;
      height = corner;
      side = _TileSide.corner;
    } else if (i >= 11 && i <= 19) {
      // Côté gauche (bas -> haut)
      left = 0;
      top = corner + (19 - i) * edge;
      width = corner;
      height = edge;
      side = _TileSide.left;
    } else if (i == 20) {
      // Coin haut-gauche : ENTRAIDE
      left = 0;
      top = 0;
      width = corner;
      height = corner;
      side = _TileSide.corner;
    } else if (i >= 21 && i <= 29) {
      // Côté haut (gauche -> droite)
      left = corner + (i - 21) * edge;
      top = 0;
      width = edge;
      height = corner;
      side = _TileSide.top;
    } else if (i == 30) {
      // Coin haut-droite : MISSION BIBLIQUE
      left = innerSize - corner;
      top = 0;
      width = corner;
      height = corner;
      side = _TileSide.corner;
    } else {
      // Côté droit (haut -> bas) : 31 à 39
      left = innerSize - corner;
      top = corner + (i - 31) * edge;
      width = corner;
      height = edge;
      side = _TileSide.right;
    }

    final owner = widget.ownerOfTile(i);
    final masteryLevel = owner?.tileMasteryLevels[i] ?? 0;
    final playersHere =
        widget.players.where((p) => p.position == i).toList();
    final isHorizontalSide = side == _TileSide.left || side == _TileSide.right;
    final minDim = width < height ? width : height;

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: GestureDetector(
        onTap: () => widget.onTileTap(tile),
        child: Container(
          decoration: BoxDecoration(
            color: side == _TileSide.corner
                ? (i == 0 ? AppTheme.vertProfond : AppTheme.bordureCarmin)
                : AppTheme.ivoire,
            border: Border.all(
              color: owner != null ? owner.pawn.color : AppTheme.boisTable,
              width: owner != null ? 2.2 : 0.9,
            ),
          ),
          child: Stack(
            children: [
              if (side == _TileSide.corner)
                _buildCornerContent(tile, minDim)
              else
                _buildEdgeContent(tile, side, isHorizontalSide, minDim),
              // Niveau de maîtrise (N1..N5)
              if (masteryLevel > 0)
                Positioned(
                  right: 1.5,
                  top: 1.5,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 2.5, vertical: 0.5),
                    decoration: BoxDecoration(
                      color: AppTheme.orDoux,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'N$masteryLevel',
                      style: TextStyle(
                        fontSize: (minDim * 0.20).clamp(5.0, 8.0),
                        fontWeight: FontWeight.w900,
                        color: AppTheme.boisTable,
                      ),
                    ),
                  ),
                ),
              // Pions des joueurs présents
              if (playersHere.isNotEmpty)
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 1,
                    runSpacing: 1,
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
                              width: (minDim * 0.38).clamp(9.0, 17.0),
                              height: (minDim * 0.38).clamp(9.0, 17.0),
                              decoration: BoxDecoration(
                                color: p.pawn.color,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 1.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.4),
                                    blurRadius: 2,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Icon(
                                p.pawn.icon,
                                size: (minDim * 0.24).clamp(6.0, 11.0),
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

  Widget _buildCornerContent(BoardTile tile, double cornerSize) {
    final IconData icon;
    switch (tile.index) {
      case 0:
        icon = Icons.flag_rounded;
        break;
      case 10:
        icon = Icons.self_improvement;
        break;
      case 20:
        icon = Icons.volunteer_activism;
        break;
      default:
        icon = Icons.explore;
    }
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: (cornerSize * 0.30).clamp(11.0, 22.0),
            color: AppTheme.orClair,
          ),
          const SizedBox(height: 2),
          Text(
            tile.nom,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: (cornerSize * 0.14).clamp(5.5, 9.0),
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEdgeContent(
    BoardTile tile,
    _TileSide side,
    bool isHorizontalSide,
    double minDim,
  ) {
    final bandThickness = (minDim * 0.22).clamp(5.0, 10.0);
    final numberFont = (minDim * 0.21).clamp(5.2, 8.2);
    final titleFont = (minDim * 0.19).clamp(4.8, 7.6);

    final band = Container(
      width: isHorizontalSide ? bandThickness : double.infinity,
      height: isHorizontalSide ? double.infinity : bandThickness,
      color: tile.familyColor,
    );

    final body = Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.5, vertical: 1),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${tile.index + 1}',
              style: TextStyle(
                fontSize: numberFont,
                fontWeight: FontWeight.w900,
                color: tile.familyColor,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              tile.nom,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: titleFont,
                fontWeight: FontWeight.w700,
                color: AppTheme.texteSombre,
                height: 1.02,
              ),
            ),
            if (tile.isTerritoire) ...[
              const SizedBox(height: 1),
              Text(
                '${tile.acquisitionCost}p',
                style: TextStyle(
                  fontSize: (minDim * 0.17).clamp(4.5, 7.0),
                  fontWeight: FontWeight.w800,
                  color: AppTheme.boisClair,
                  height: 1.0,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (isHorizontalSide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: side == _TileSide.left ? [body, band] : [band, body],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: side == _TileSide.bottom ? [band, body] : [body, band],
    );
  }
}

enum _TileSide { bottom, left, top, right, corner }

/// Peintre du terrain biblique illustré au centre du plateau :
/// fond sable chaud/ocre, mer turquoise au sud, montagnes rocheuses au nord,
/// fleuve Jourdain et quadrillage cartographique.
class _BiblicalTerrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final basePaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.0, -0.1),
        radius: 0.9,
        colors: [
          Color(0xFFF6D08A),
          AppTheme.sableChaud,
          Color(0xFFD5A062),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, basePaint);

    // Mer de Galilée / Méditerranée (zone inférieure)
    final seaPath = Path()
      ..moveTo(0, size.height * 0.76)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.70,
        size.width * 0.56,
        size.height * 0.84,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.92,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final seaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppTheme.merGalilee.withOpacity(0.48),
          AppTheme.merGalilee.withOpacity(0.78),
        ],
      ).createShader(rect);
    canvas.drawPath(seaPath, seaPaint);

    // Fleuve Jourdain
    final riverPaint = Paint()
      ..color = AppTheme.merGalilee.withOpacity(0.40)
      ..strokeWidth = size.width * 0.03
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final riverPath = Path()
      ..moveTo(size.width * 0.82, size.height * 0.08)
      ..quadraticBezierTo(
        size.width * 0.68,
        size.height * 0.36,
        size.width * 0.50,
        size.height * 0.56,
      )
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.72,
        size.width * 0.24,
        size.height * 0.85,
      );
    canvas.drawPath(riverPath, riverPaint);

    // Relief montagneux au nord
    final mountainPaint = Paint()
      ..color = AppTheme.montagneRoche.withOpacity(0.30)
      ..style = PaintingStyle.fill;
    final mountainPath = Path()
      ..moveTo(size.width * 0.16, size.height * 0.18)
      ..lineTo(size.width * 0.28, size.height * 0.04)
      ..lineTo(size.width * 0.40, size.height * 0.14)
      ..lineTo(size.width * 0.50, size.height * 0.02)
      ..lineTo(size.width * 0.62, size.height * 0.13)
      ..lineTo(size.width * 0.74, size.height * 0.05)
      ..lineTo(size.width * 0.84, size.height * 0.18)
      ..close();
    canvas.drawPath(mountainPath, mountainPaint);

    // Quadrillage cartographique discret
    final gridPaint = Paint()
      ..color = AppTheme.boisTable.withOpacity(0.14)
      ..strokeWidth = 0.8;
    const divisions = 6;
    for (int i = 1; i < divisions; i++) {
      final dx = size.width * (i / divisions);
      final dy = size.height * (i / divisions);
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BiblicalTerrainPainter oldDelegate) => false;
}
