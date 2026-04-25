import 'package:flame/components.dart';
import 'package:flame/timer.dart' as flame_timer;
import 'gate.dart';
import 'polarity_pulse_game.dart';
import 'player.dart';
import 'dart:math';

class GateSpawner extends Component with HasGameReference<PolarityPulseGame> {
  late flame_timer.Timer _timer;
  final Random random = Random();

  GateSpawner() {
    _timer = flame_timer.Timer(3.0, onTick: _spawnGate, repeat: true);
  }

  void updateInterval(double interval) {
    _timer = flame_timer.Timer(interval, onTick: _spawnGate, repeat: true);
    _timer.start();
  }

  @override
  void onMount() {
    super.onMount();
    _timer.start();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!game.isGameOver && !game.isRespawning) {
      _timer.update(dt);
    }
  }

  void _spawnGate() {
    final polarity = random.nextBool() ? Polarity.red : Polarity.blue;
    final gate = Gate(
      polarity: polarity,
      position: Vector2(0, game.size.y),
    );
    game.add(gate);
  }
}
