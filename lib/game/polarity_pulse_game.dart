import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'player.dart';
import 'gate_spawner.dart';
import 'gate.dart';
import 'dynamic_background.dart';

// ── Scoring thresholds for level-up ──
const List<int> levelThresholds = [0, 5, 12, 22, 35, 52];
// Speed multipliers per level (gate speed factor)
const List<double> levelSpeedMult = [1.0, 1.25, 1.55, 1.9, 2.3, 2.8];
// Spawn interval per level (seconds)
const List<double> levelSpawnInterval = [3.0, 2.5, 2.1, 1.7, 1.4, 1.1];

class PolarityPulseGame extends FlameGame
    with HasCollisionDetection, TapCallbacks, DoubleTapCallbacks {
  // ── Game state ──
  bool isGameOver = false;
  bool isRespawning = false;

  // ── Notifiers for HUD ──
  ValueNotifier<int> scoreNotifier = ValueNotifier(0);
  ValueNotifier<int> healthNotifier = ValueNotifier(3);
  ValueNotifier<int> levelNotifier = ValueNotifier(1);

  // ── Internal ──
  static const int maxHealth = 3;
  late Player player;
  late DynamicBackground _background;
  late GateSpawner _gateSpawner;

  double get currentSpeedMult {
    final lvl = (levelNotifier.value - 1).clamp(0, levelSpeedMult.length - 1);
    return levelSpeedMult[lvl];
  }

  double get currentSpawnInterval {
    final lvl = (levelNotifier.value - 1).clamp(0, levelSpawnInterval.length - 1);
    return levelSpawnInterval[lvl];
  }

  @override
  Color backgroundColor() => Colors.black;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _background = DynamicBackground();
    add(_background);

    player = Player();
    add(player);

    _gateSpawner = GateSpawner();
    add(_gateSpawner);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (isGameOver || isRespawning) return;
    player.flipGravity();
  }

  @override
  void onDoubleTapDown(DoubleTapDownEvent event) {
    if (isGameOver || isRespawning) return;
    player.togglePolarity();
  }

  void increaseScore() {
    scoreNotifier.value += 1;
    _checkLevelUp();
  }

  void _checkLevelUp() {
    final score = scoreNotifier.value;
    int newLevel = 1;
    for (int i = levelThresholds.length - 1; i >= 0; i--) {
      if (score >= levelThresholds[i]) {
        newLevel = i + 1;
        break;
      }
    }
    if (newLevel != levelNotifier.value) {
      levelNotifier.value = newLevel;
      _background.changeTheme(newLevel - 1);
      _gateSpawner.updateInterval(currentSpawnInterval);
      overlays.add('levelUp');
      Future.delayed(const Duration(seconds: 2), () {
        overlays.remove('levelUp');
      });
    }
  }

  /// Called when player hits something dangerous.
  void takeDamage() {
    if (isGameOver || isRespawning) return;
    healthNotifier.value -= 1;

    if (healthNotifier.value <= 0) {
      healthNotifier.value = 0;
      _triggerGameOver();
    } else {
      _triggerRespawn();
    }
  }

  void _triggerRespawn() {
    isRespawning = true;

    // Screen flash
    camera.viewfinder.add(
      MoveByEffect(
        Vector2(12, 8),
        EffectController(duration: 0.04, alternate: true, repeatCount: 3),
      ),
    );

    // Clear gates
    children.whereType<Gate>().forEach((gate) => gate.removeFromParent());

    // Reset player position with invincibility
    Future.delayed(const Duration(milliseconds: 300), () {
      if (isMounted) {
        player.respawn();
        isRespawning = false;
      }
    });
  }

  void _triggerGameOver() {
    if (isGameOver) return;
    isGameOver = true;

    camera.viewfinder.add(
      MoveByEffect(
        Vector2(18, 12),
        EffectController(duration: 0.06, alternate: true, repeatCount: 5),
      )..onComplete = () {
          pauseEngine();
          overlays.add('gameOver');
        },
    );
  }

  void resetGame() {
    scoreNotifier.value = 0;
    healthNotifier.value = maxHealth;
    levelNotifier.value = 1;
    isGameOver = false;
    isRespawning = false;

    overlays.remove('gameOver');
    overlays.remove('levelUp');

    _background.changeTheme(0);
    _gateSpawner.updateInterval(levelSpawnInterval[0]);

    player.position = Vector2(size.x / 2, size.y * 0.5);
    player.velocity.setZero();
    player.polarity = Polarity.red;
    player.isGravityRight = true;
    player.isInvincible = false;
    player.updateVisuals();

    children.whereType<Gate>().forEach((gate) => gate.removeFromParent());
    resumeEngine();
  }
}
