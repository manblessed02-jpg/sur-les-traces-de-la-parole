import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Deux dés numériques avec rendu en volume (ivoire, points vert foncé,
/// coins arrondis, ombres réalistes et animation de rotation et de chute).
class AnimatedDicePair extends StatefulWidget {
  final int die1;
  final int die2;
  final bool isRolling;

  const AnimatedDicePair({
    super.key,
    required this.die1,
    required this.die2,
    required this.isRolling,
  });

  @override
  State<AnimatedDicePair> createState() => _AnimatedDicePairState();
}

class _AnimatedDicePairState extends State<AnimatedDicePair>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    if (widget.isRolling) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedDicePair oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRolling && !oldWidget.isRolling) {
      _controller.forward(from: 0);
    } else if (!widget.isRolling && oldWidget.isRolling) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = widget.isRolling ? _controller.value : 0.0;
        final angle1 = widget.isRolling ? sin(t * pi * 4) * 0.45 : 0.0;
        final angle2 = widget.isRolling ? cos(t * pi * 4) * 0.45 : 0.0;
        final dropY = widget.isRolling ? -sin(t * pi).abs() * 14.0 : 0.0;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(0, dropY),
              child: Transform.rotate(
                angle: angle1,
                child: _SingleDie(value: widget.die1),
              ),
            ),
            const SizedBox(width: 16),
            Transform.translate(
              offset: Offset(0, dropY * 0.8),
              child: Transform.rotate(
                angle: angle2,
                child: _SingleDie(value: widget.die2),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SingleDie extends StatelessWidget {
  final int value;

  const _SingleDie({required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            AppTheme.ivoire,
            Color(0xFFEAE0CC),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.orDoux.withOpacity(0.85),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.28),
            blurRadius: 8,
            offset: const Offset(3, 5),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.7),
            blurRadius: 2,
            offset: const Offset(-1, -1),
          ),
        ],
      ),
      child: _buildPips(value),
    );
  }

  Widget _buildPips(int val) {
    // Grille 3x3 pour disposer les points de 1 à 6
    const Map<int, List<int>> pipPositions = {
      1: [4],
      2: [0, 8],
      3: [0, 4, 8],
      4: [0, 2, 6, 8],
      5: [0, 2, 4, 6, 8],
      6: [0, 2, 3, 5, 6, 8],
    };

    final active = pipPositions[val] ?? [4];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
      ),
      itemCount: 9,
      itemBuilder: (context, index) {
        if (!active.contains(index)) {
          return const SizedBox.shrink();
        }
        return Center(
          child: Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: AppTheme.vertProfond,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 1,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
