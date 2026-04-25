import 'package:flutter/material.dart';
import 'dart:math';
import '../game/polarity_pulse_game.dart';
import '../game/dynamic_background.dart';

class HudOverlay extends StatelessWidget {
  final PolarityPulseGame game;
  const HudOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── Top bar ──
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _TopBar(game: game),
        ),
        // ── Health hearts bottom-left ──
        Positioned(
          bottom: 24,
          left: 20,
          child: _HealthBar(game: game),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────
// Top bar: Level (left) | Score (center) | Polarity hint (right)
// ──────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final PolarityPulseGame game;
  const _TopBar({required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withOpacity(0.7), Colors.transparent],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Level badge
          ValueListenableBuilder<int>(
            valueListenable: game.levelNotifier,
            builder: (_, level, __) {
              final theme = levelThemes[(level - 1).clamp(0, levelThemes.length - 1)];
              return _GlassBadge(
                label: 'LEVEL',
                value: '$level',
                accentColor: theme.accentColor,
                icon: Icons.star_rounded,
              );
            },
          ),
          // Score
          ValueListenableBuilder<int>(
            valueListenable: game.scoreNotifier,
            builder: (_, score, __) {
              return ValueListenableBuilder<int>(
                valueListenable: game.levelNotifier,
                builder: (_, level, __) {
                  final theme = levelThemes[(level - 1).clamp(0, levelThemes.length - 1)];
                  return _ScoreBadge(score: score, accentColor: theme.accentColor);
                },
              );
            },
          ),
          // Theme name
          ValueListenableBuilder<int>(
            valueListenable: game.levelNotifier,
            builder: (_, level, __) {
              final theme = levelThemes[(level - 1).clamp(0, levelThemes.length - 1)];
              return _GlassBadge(
                label: theme.name,
                value: '',
                accentColor: theme.accentColor,
                icon: Icons.blur_on_rounded,
                compact: true,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GlassBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;
  final IconData icon;
  final bool compact;

  const _GlassBadge({
    required this.label,
    required this.value,
    required this.accentColor,
    required this.icon,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentColor.withOpacity(0.5), width: 1.5),
          boxShadow: [
            BoxShadow(color: accentColor.withOpacity(0.25), blurRadius: 12, spreadRadius: 1),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: accentColor, size: 14),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: accentColor.withOpacity(0.85),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                if (value.isNotEmpty)
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  final int score;
  final Color accentColor;
  const _ScoreBadge({required this.score, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.65),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accentColor.withOpacity(0.6), width: 2),
          boxShadow: [
            BoxShadow(color: accentColor.withOpacity(0.3), blurRadius: 20, spreadRadius: 2),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SCORE',
              style: TextStyle(
                color: accentColor.withOpacity(0.8),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.5,
              ),
            ),
            Text(
              '$score',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                height: 1.0,
                shadows: [Shadow(color: Colors.white38, blurRadius: 8)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Health bar with animated heart icons
// ──────────────────────────────────────────────
class _HealthBar extends StatelessWidget {
  final PolarityPulseGame game;
  const _HealthBar({required this.game});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: game.healthNotifier,
      builder: (_, health, __) {
        return ValueListenableBuilder<int>(
          valueListenable: game.levelNotifier,
          builder: (_, level, __) {
            final theme = levelThemes[(level - 1).clamp(0, levelThemes.length - 1)];
            return Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.redAccent.withOpacity(0.4), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(health > 0 ? 0.2 : 0.0),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'HP ',
                      style: TextStyle(
                        color: theme.accentColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    ...List.generate(PolarityPulseGame.maxHealth, (i) {
                      final filled = i < health;
                      return Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: _HeartIcon(filled: filled, index: i),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HeartIcon extends StatefulWidget {
  final bool filled;
  final int index;
  const _HeartIcon({required this.filled, required this.index});

  @override
  State<_HeartIcon> createState() => _HeartIconState();
}

class _HeartIconState extends State<_HeartIcon> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600 + widget.index * 120),
    )..repeat(reverse: true);
    _scale = Tween(begin: 1.0, end: 1.18).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (_, __) => Transform.scale(
        scale: widget.filled ? _scale.value : 1.0,
        child: Icon(
          widget.filled ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
          color: widget.filled ? Colors.redAccent : Colors.white24,
          size: 28,
          shadows: widget.filled
              ? const [Shadow(color: Colors.redAccent, blurRadius: 10)]
              : null,
        ),
      ),
    );
  }
}
