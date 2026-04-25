import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game/polarity_pulse_game.dart';
import 'widgets/hud_overlay.dart';
import 'widgets/game_over_overlay.dart';
import 'widgets/level_up_overlay.dart';

void main() {
  runApp(const PolarityPulseApp());
}

class PolarityPulseApp extends StatelessWidget {
  const PolarityPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Polarity Pulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'Arial',
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final PolarityPulseGame _game;

  @override
  void initState() {
    super.initState();
    _game = PolarityPulseGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<PolarityPulseGame>(
        game: _game,
        overlayBuilderMap: {
          'hud': (context, game) => HudOverlay(game: game),
          'gameOver': (context, game) => GameOverOverlay(game: game),
          'levelUp': (context, game) => LevelUpOverlay(game: game),
        },
        initialActiveOverlays: const ['hud'],
      ),
    );
  }
}
