import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'package:flame/particles.dart';
import 'dart:math';
import 'polarity_pulse_game.dart';
import 'gate.dart';

enum Polarity { red, blue }

class Player extends CircleComponent
    with HasGameReference<PolarityPulseGame>, CollisionCallbacks {
  bool isGravityRight = true;
  Polarity polarity = Polarity.red;
  final Vector2 velocity = Vector2.zero();
  bool isInvincible = false;

  static const double accelerationRate = 1200.0;
  static const double damping = 0.95;
  static const double invincibilityDuration = 2.0; // seconds

  double _invincibilityTimer = 0.0;
  double _blinkTimer = 0.0;
  bool _visible = true;

  Player() : super(radius: 15.0, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    position = Vector2(game.size.x / 2, game.size.y * 0.5);
    updateVisuals();
    add(CircleHitbox());
  }

  void flipGravity() {
    isGravityRight = !isGravityRight;
  }

  void togglePolarity() {
    polarity = polarity == Polarity.red ? Polarity.blue : Polarity.red;
    updateVisuals();
  }

  void updateVisuals() {
    final color =
        polarity == Polarity.red ? Colors.redAccent.shade100 : Colors.cyanAccent.shade100;
    paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
  }

  void respawn() {
    position = Vector2(game.size.x / 2, game.size.y * 0.5);
    velocity.setZero();
    polarity = Polarity.red;
    isGravityRight = true;
    updateVisuals();
    isInvincible = true;
    _invincibilityTimer = invincibilityDuration;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.isGameOver) return;

    // ── Invincibility countdown ──
    if (isInvincible) {
      _invincibilityTimer -= dt;
      _blinkTimer += dt;
      // Blink every 0.1s
      if (_blinkTimer >= 0.1) {
        _blinkTimer = 0;
        _visible = !_visible;
      }
      if (_invincibilityTimer <= 0) {
        isInvincible = false;
        _visible = true;
      }
    }

    opacity = _visible ? 1.0 : 0.2;

    double acceleration = isGravityRight ? accelerationRate : -accelerationRate;
    velocity.x += acceleration * dt;
    velocity.x *= damping;

    position.x += velocity.x * dt;
    position.x = position.x.clamp(radius, game.size.x - radius);

    // Trailing particle (clone paint to avoid shared-state issues)
    if (Random().nextDouble() > 0.25) {
      final particlePaint = Paint()
        ..color = paint.color
        ..style = PaintingStyle.fill;
      game.add(
        ParticleSystemComponent(
          position: position.clone(),
          particle: CircleParticle(
            radius: 3.0,
            paint: particlePaint,
            lifespan: 0.35,
          ),
        ),
      );
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (game.isGameOver || isInvincible) return;

    if (other is GateSolidPart) {
      game.takeDamage();
    } else if (other is GateGap) {
      if (other.polarity != polarity) {
        game.takeDamage();
      } else if (!other.passed) {
        game.increaseScore();
        other.passed = true;
      }
    }
  }
}
