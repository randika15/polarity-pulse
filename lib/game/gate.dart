import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'player.dart';
import 'polarity_pulse_game.dart';
import 'dart:math';

class Gate extends PositionComponent
    with HasGameReference<PolarityPulseGame>, CollisionCallbacks {
  // Base speed; actual speed is multiplied by game's currentSpeedMult
  static const double baseGateSpeed = 200.0;
  static const double gapSize = 200.0;
  static const double gateHeight = 30.0;

  final Polarity polarity;
  late final GateSolidPart leftWall;
  late final GateSolidPart rightWall;
  late final GateGap safeGap;

  // Capture speed at spawn time so gates don't accelerate mid-flight
  late final double _speed;

  Gate({required this.polarity, required super.position})
      : super(anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _speed = baseGateSpeed * game.currentSpeedMult;
    size = Vector2(game.size.x, gateHeight);

    final color = polarity == Polarity.red ? Colors.redAccent : Colors.blueAccent;
    final basePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final random = Random();
    const minGapX = 20.0;
    final maxGapX = size.x - gapSize - 20.0;
    final gapX = minGapX + random.nextDouble() * (maxGapX - minGapX);

    leftWall = GateSolidPart(
      position: Vector2(0, 0),
      size: Vector2(gapX, gateHeight),
      paint: basePaint,
      polarity: polarity,
    );

    rightWall = GateSolidPart(
      position: Vector2(gapX + gapSize, 0),
      size: Vector2(size.x - (gapX + gapSize), gateHeight),
      paint: basePaint,
      polarity: polarity,
    );

    safeGap = GateGap(
      position: Vector2(gapX, 0),
      size: Vector2(gapSize, gateHeight),
      polarity: polarity,
    );

    addAll([leftWall, rightWall, safeGap]);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.isGameOver) return;

    position.y -= _speed * dt;

    if (position.y + size.y < 0) {
      removeFromParent();
    }
  }
}

class GateSolidPart extends RectangleComponent with CollisionCallbacks {
  final Polarity polarity;

  GateSolidPart({
    required super.position,
    required super.size,
    required super.paint,
    required this.polarity,
  });

  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(RectangleHitbox()..collisionType = CollisionType.passive);

    // Decorative glow stripe
    final stripeColor = polarity == Polarity.red
        ? Colors.redAccent.withOpacity(0.6)
        : Colors.blueAccent.withOpacity(0.6);
    add(RectangleComponent(
      position: Vector2(0, size.y / 2 - 2),
      size: Vector2(size.x, 4),
      paint: Paint()
        ..color = stripeColor
        ..style = PaintingStyle.fill,
    ));
  }
}

class GateGap extends RectangleComponent with CollisionCallbacks {
  final Polarity polarity;
  bool passed = false;

  GateGap({
    required super.position,
    required super.size,
    required this.polarity,
  }) : super(paint: Paint()..color = Colors.transparent);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(RectangleHitbox()..collisionType = CollisionType.passive);
  }
}
