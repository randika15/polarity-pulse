import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class Starfield extends Component {
  @override
  Future<void> onLoad() async {
    super.onLoad();
    final random = Random();
    
    final colors = [Colors.redAccent, Colors.cyanAccent, Colors.purpleAccent, Colors.yellowAccent, Colors.white];
    // Create 3 layers of colorful stars moving slower for playability
    for (int i = 0; i < 50; i++) {
      add(Star(speed: 20.0 + random.nextDouble() * 10.0, radius: 1.5, color: colors[random.nextInt(colors.length)].withOpacity(0.3)));
    }
    for (int i = 0; i < 30; i++) {
      add(Star(speed: 40.0 + random.nextDouble() * 20.0, radius: 2.5, color: colors[random.nextInt(colors.length)].withOpacity(0.6)));
    }
    for (int i = 0; i < 15; i++) {
      add(Star(speed: 80.0 + random.nextDouble() * 30.0, radius: 4.0, color: colors[random.nextInt(colors.length)]));
    }
  }
}

class Star extends CircleComponent with HasGameReference {
  final double speed;

  Star({required this.speed, required double radius, required Color color})
      : super(radius: radius, paint: Paint()..color = color);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    final random = Random();
    position = Vector2(
      random.nextDouble() * game.size.x,
      random.nextDouble() * game.size.y,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y -= speed * dt; // move up to simulate falling
    if (position.y < 0) {
      position.y = game.size.y;
      position.x = Random().nextDouble() * game.size.x;
    }
  }
}
