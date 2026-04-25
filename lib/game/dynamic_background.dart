import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'polarity_pulse_game.dart';

// ─────────────────────────────────────────────
// Level theme definitions
// ─────────────────────────────────────────────
class LevelTheme {
  final String name;
  final Color bgTop;
  final Color bgBottom;
  final Color nebula1;
  final Color nebula2;
  final Color starColor1;
  final Color starColor2;
  final Color accentColor;

  const LevelTheme({
    required this.name,
    required this.bgTop,
    required this.bgBottom,
    required this.nebula1,
    required this.nebula2,
    required this.starColor1,
    required this.starColor2,
    required this.accentColor,
  });
}

const List<LevelTheme> levelThemes = [
  LevelTheme(
    name: 'DEEP SPACE',
    bgTop: Color(0xFF020418),
    bgBottom: Color(0xFF0A0A2E),
    nebula1: Color(0xFF1A0A4A),
    nebula2: Color(0xFF0D2060),
    starColor1: Color(0xFF88AAFF),
    starColor2: Color(0xFFCCDDFF),
    accentColor: Color(0xFF4466FF),
  ),
  LevelTheme(
    name: 'CRIMSON NEBULA',
    bgTop: Color(0xFF1A0000),
    bgBottom: Color(0xFF300A00),
    nebula1: Color(0xFF4A0010),
    nebula2: Color(0xFF601800),
    starColor1: Color(0xFFFF8866),
    starColor2: Color(0xFFFFCC99),
    accentColor: Color(0xFFFF4422),
  ),
  LevelTheme(
    name: 'TOXIC VOID',
    bgTop: Color(0xFF001A08),
    bgBottom: Color(0xFF002A10),
    nebula1: Color(0xFF00401A),
    nebula2: Color(0xFF003A30),
    starColor1: Color(0xFF44FF88),
    starColor2: Color(0xFF88FFAA),
    accentColor: Color(0xFF00FF88),
  ),
  LevelTheme(
    name: 'SOLAR STORM',
    bgTop: Color(0xFF1A1000),
    bgBottom: Color(0xFF2A1800),
    nebula1: Color(0xFF4A2800),
    nebula2: Color(0xFF3A3000),
    starColor1: Color(0xFFFFDD44),
    starColor2: Color(0xFFFFAA22),
    accentColor: Color(0xFFFFAA00),
  ),
  LevelTheme(
    name: 'CRYSTAL DIMENSION',
    bgTop: Color(0xFF001A1A),
    bgBottom: Color(0xFF1A0020),
    nebula1: Color(0xFF003050),
    nebula2: Color(0xFF300040),
    starColor1: Color(0xFF00FFFF),
    starColor2: Color(0xFFFF66FF),
    accentColor: Color(0xFF00FFCC),
  ),
  LevelTheme(
    name: 'VOID SINGULARITY',
    bgTop: Color(0xFF000000),
    bgBottom: Color(0xFF050010),
    nebula1: Color(0xFF1A0030),
    nebula2: Color(0xFF000A30),
    starColor1: Color(0xFFFFFFFF),
    starColor2: Color(0xFFAA88FF),
    accentColor: Color(0xFF9900FF),
  ),
];

// ─────────────────────────────────────────────
// Data classes
// ─────────────────────────────────────────────
class _NebulaBlob {
  double cx, cy, radius, phase, speed;
  Color color;
  _NebulaBlob({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.phase,
    required this.speed,
    required this.color,
  });
}

class _Star {
  double x, y, radius, speed, twinklePhase;
  Color color;
  _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.twinklePhase,
    required this.color,
  });
}

// ─────────────────────────────────────────────
// DynamicBackground component
// ─────────────────────────────────────────────
class DynamicBackground extends Component with HasGameReference<PolarityPulseGame> {
  int _curTheme = 0;
  int _tgtTheme = 0;
  double _transition = 1.0;
  static const double _transSpeed = 0.5;

  final List<_NebulaBlob> _blobs = [];
  final List<_Star> _stars = [];
  final Random _rng = Random();
  double _time = 0.0;
  bool _initialized = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _init();
  }

  void _init() {
    if (_initialized) return;
    final w = game.size.x;
    final h = game.size.y;
    if (w <= 0 || h <= 0) return;
    _initialized = true;
    _generateBlobs(w, h);
    _generateStars(w, h);
  }

  void _generateBlobs(double w, double h) {
    _blobs.clear();
    final theme = levelThemes[_curTheme];
    for (int i = 0; i < 6; i++) {
      _blobs.add(_NebulaBlob(
        cx: _rng.nextDouble() * w,
        cy: _rng.nextDouble() * h,
        radius: 80 + _rng.nextDouble() * 160,
        phase: _rng.nextDouble() * pi * 2,
        speed: 0.15 + _rng.nextDouble() * 0.2,
        color: i % 2 == 0 ? theme.nebula1 : theme.nebula2,
      ));
    }
  }

  void _generateStars(double w, double h) {
    _stars.clear();
    final theme = levelThemes[_curTheme];
    for (int i = 0; i < 90; i++) {
      _stars.add(_Star(
        x: _rng.nextDouble() * w,
        y: _rng.nextDouble() * h,
        radius: 0.6 + _rng.nextDouble() * 2.2,
        speed: 12 + _rng.nextDouble() * 55,
        twinklePhase: _rng.nextDouble() * pi * 2,
        color: i % 2 == 0 ? theme.starColor1 : theme.starColor2,
      ));
    }
  }

  void changeTheme(int levelIndex) {
    final idx = levelIndex.clamp(0, levelThemes.length - 1);
    if (idx == _tgtTheme) return;
    _curTheme = _tgtTheme;
    _tgtTheme = idx;
    _transition = 0.0;

    final theme = levelThemes[idx];
    for (int i = 0; i < _blobs.length; i++) {
      _blobs[i].color = i % 2 == 0 ? theme.nebula1 : theme.nebula2;
    }
    for (int i = 0; i < _stars.length; i++) {
      _stars[i].color = i % 2 == 0 ? theme.starColor1 : theme.starColor2;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_initialized) _init();
    _time += dt;

    if (_transition < 1.0) {
      _transition = (_transition + dt * _transSpeed).clamp(0.0, 1.0);
    }

    final w = game.size.x;
    final h = game.size.y;
    for (var star in _stars) {
      star.y -= star.speed * dt;
      star.twinklePhase += dt * 1.8;
      if (star.y < 0) {
        star.y = h;
        star.x = _rng.nextDouble() * w;
      }
    }
  }

  // Helper: clamp opacity to [0,1]
  static double _clamp(double v) => v.clamp(0.0, 1.0);

  // Create a color with alpha, avoiding deprecated withOpacity
  static Color _withAlpha(Color c, double alpha) {
    return c.withValues(alpha: _clamp(alpha));
  }

  @override
  void render(Canvas canvas) {
    final w = game.size.x;
    final h = game.size.y;
    if (w <= 0 || h <= 0) return;

    final curT = levelThemes[_curTheme];
    final tgtT = levelThemes[_tgtTheme];
    final t = _clamp(_transition);

    final bgTop = Color.lerp(curT.bgTop, tgtT.bgTop, t)!;
    final bgBot = Color.lerp(curT.bgBottom, tgtT.bgBottom, t)!;

    final rect = Rect.fromLTWH(0, 0, w, h);

    // ── 1. Gradient background ──
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [bgTop, bgBot],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // ── 2. Nebula blobs ──
    for (var blob in _blobs) {
      final pulse = _clamp(0.6 + 0.4 * sin(_time * blob.speed + blob.phase));
      final r = blob.radius * pulse;
      if (r <= 1) continue;

      final blobRect = Rect.fromCircle(center: Offset(blob.cx, blob.cy), radius: r);
      final nebulaColor = _withAlpha(blob.color, 0.30 * pulse);
      final nebulaPaint = Paint()
        ..shader = RadialGradient(
          colors: [nebulaColor, const Color(0x00000000)],
          stops: const [0.0, 1.0],
        ).createShader(blobRect);
      canvas.drawCircle(Offset(blob.cx, blob.cy), r, nebulaPaint);
    }

    // ── 3. Scanline shimmer ──
    final shimmer = Paint()
      ..color = const Color(0x04FFFFFF)
      ..style = PaintingStyle.fill;
    for (double y = 0; y < h; y += 5) {
      canvas.drawRect(Rect.fromLTWH(0, y, w, 1), shimmer);
    }

    // ── 4. Stars ──
    for (var star in _stars) {
      final tw = _clamp(0.4 + 0.6 * sin(star.twinklePhase));
      final starPaint = Paint()..color = _withAlpha(star.color, tw * 0.9);
      canvas.drawCircle(Offset(star.x, star.y), star.radius, starPaint);

      if (star.radius > 1.4) {
        final glowPaint = Paint()..color = _withAlpha(star.color, 0.12 * tw);
        canvas.drawCircle(Offset(star.x, star.y), star.radius * 4, glowPaint);
      }
    }

    // ── 5. Bottom vignette ──
    final vigPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0x00000000), const Color(0x99000000)],
      ).createShader(rect);
    canvas.drawRect(rect, vigPaint);

    // ── 6. Edge vignettes ──
    _drawEdge(canvas, w, h);
  }

  void _drawEdge(Canvas canvas, double w, double h) {
    const vigColor = Color(0x55000000);
    const transparent = Color(0x00000000);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.12),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [vigColor, transparent],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.12)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * 0.08, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [vigColor, transparent],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.08, h)),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.92, 0, w * 0.08, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [vigColor, transparent],
        ).createShader(Rect.fromLTWH(w * 0.92, 0, w * 0.08, h)),
    );
  }
}
