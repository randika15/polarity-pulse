import 'package:flutter/material.dart';
import 'dart:ui';
import '../game/polarity_pulse_game.dart';
import '../game/dynamic_background.dart';

class LevelUpOverlay extends StatefulWidget {
  final PolarityPulseGame game;
  const LevelUpOverlay({super.key, required this.game});

  @override
  State<LevelUpOverlay> createState() => _LevelUpOverlayState();
}

class _LevelUpOverlayState extends State<LevelUpOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _scale = Tween(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.4));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final level = widget.game.levelNotifier.value;
    final theme = levelThemes[(level - 1).clamp(0, levelThemes.length - 1)];

    return IgnorePointer(
      child: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.accentColor, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: theme.accentColor.withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_upward_rounded,
                      color: theme.accentColor, size: 32),
                  const SizedBox(height: 4),
                  Text(
                    'LEVEL $level',
                    style: TextStyle(
                      color: theme.accentColor,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      shadows: [Shadow(color: theme.accentColor, blurRadius: 16)],
                    ),
                  ),
                  Text(
                    theme.name,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
