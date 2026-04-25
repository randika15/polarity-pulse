import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math';
import '../game/polarity_pulse_game.dart';
import '../game/dynamic_background.dart';

class GameOverOverlay extends StatefulWidget {
  final PolarityPulseGame game;
  const GameOverOverlay({super.key, required this.game});

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay>
    with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _fadeAnim;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween(begin: 0.9, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final score = widget.game.scoreNotifier.value;
    final level = widget.game.levelNotifier.value;
    final theme = levelThemes[(level - 1).clamp(0, levelThemes.length - 1)];

    return FadeTransition(
      opacity: _fadeAnim,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
        child: Container(
          color: Colors.black.withOpacity(0.6),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: _GameOverCard(
                score: score,
                level: level,
                theme: theme,
                pulseAnim: _pulseAnim,
                onRestart: () => widget.game.resetGame(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameOverCard extends StatelessWidget {
  final int score;
  final int level;
  final LevelTheme theme;
  final Animation<double> pulseAnim;
  final VoidCallback onRestart;

  const _GameOverCard({
    required this.score,
    required this.level,
    required this.theme,
    required this.pulseAnim,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: min(MediaQuery.of(context).size.width * 0.85, 400),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: theme.accentColor.withOpacity(0.7), width: 2),
        boxShadow: [
          BoxShadow(
            color: theme.accentColor.withOpacity(0.35),
            blurRadius: 40,
            spreadRadius: 4,
          ),
          BoxShadow(
            color: Colors.redAccent.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── GAME OVER title ──
          AnimatedBuilder(
            animation: pulseAnim,
            builder: (_, __) => Transform.scale(
              scale: pulseAnim.value,
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => LinearGradient(
                  colors: [Colors.redAccent, Colors.orangeAccent],
                ).createShader(bounds),
                child: const Text(
                  'GAME OVER',
                  style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4.0,
                    shadows: [Shadow(color: Colors.redAccent, blurRadius: 20)],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 6),
          Text(
            'Better luck next time!',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
              letterSpacing: 1.0,
            ),
          ),

          const SizedBox(height: 28),

          // ── Stats row ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatBox(
                label: 'SCORE',
                value: '$score',
                color: Colors.cyanAccent,
                icon: Icons.bolt_rounded,
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white12,
              ),
              _StatBox(
                label: 'LEVEL',
                value: '$level',
                color: theme.accentColor,
                icon: Icons.star_rounded,
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white12,
              ),
              _StatBox(
                label: 'ZONE',
                value: theme.name.split(' ').first,
                color: Colors.purpleAccent,
                icon: Icons.explore_rounded,
              ),
            ],
          ),

          const SizedBox(height: 32),

          // ── Restart button ──
          _RestartButton(onRestart: onRestart, accentColor: theme.accentColor),

          const SizedBox(height: 12),
          Text(
            'TAP = FLIP GRAVITY  •  DOUBLE TAP = CHANGE POLARITY',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 9,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 26,
            fontWeight: FontWeight.w900,
            shadows: [Shadow(color: color, blurRadius: 8)],
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 10,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class _RestartButton extends StatefulWidget {
  final VoidCallback onRestart;
  final Color accentColor;
  const _RestartButton({required this.onRestart, required this.accentColor});

  @override
  State<_RestartButton> createState() => _RestartButtonState();
}

class _RestartButtonState extends State<_RestartButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverCtrl;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _hoverCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
  }

  @override
  void dispose() {
    _hoverCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _hovered = true);
        _hoverCtrl.forward();
      },
      onTapUp: (_) {
        setState(() => _hovered = false);
        _hoverCtrl.reverse();
        widget.onRestart();
      },
      onTapCancel: () {
        setState(() => _hovered = false);
        _hoverCtrl.reverse();
      },
      child: AnimatedBuilder(
        animation: _hoverCtrl,
        builder: (_, __) {
          final scale = 1.0 - _hoverCtrl.value * 0.04;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.accentColor,
                    Color.lerp(widget.accentColor, Colors.white, 0.2)!,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: widget.accentColor.withOpacity(_hovered ? 0.6 : 0.4),
                    blurRadius: _hovered ? 24 : 16,
                    spreadRadius: _hovered ? 2 : 0,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.replay_rounded, color: Colors.black, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'PLAY AGAIN',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
