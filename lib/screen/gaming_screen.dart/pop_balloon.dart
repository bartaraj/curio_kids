import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class BalloonPopGame extends StatefulWidget {
  const BalloonPopGame({super.key});
  @override
  State<BalloonPopGame> createState() => _BalloonPopGameState();
}

class _BalloonPopGameState extends State<BalloonPopGame>
    with TickerProviderStateMixin {
  late AudioPlayer _audioplayer;
  int score = 0;
  final int winningScore = 7;
  bool hasWon = false;
  final List<BalloonModel> balloons = [];
  final Random random = Random();
  late AnimationController _mainController;

  @override
  void initState() {
    super.initState();
    // Main loop to update balloon positions
    _audioplayer = AudioPlayer();
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _mainController.addListener(_updateBalloons);

    // Spawn initial balloons
    for (int i = 0; i < 5; i++) {
      _spawnBalloon();
    }
  }

  void _spawnBalloon() {
    setState(() {
      balloons.add(
        BalloonModel(
          x: random.nextDouble() * 300, // Random horizontal position
          y: 600 + random.nextDouble() * 200, // Start below screen
          color: Colors.primaries[random.nextInt(Colors.primaries.length)],
          speed: 2.0 + random.nextDouble() * 3.0,
          size: 60.0 + random.nextDouble() * 40.0,
        ),
      );
    });
  }

  void _updateBalloons() {
    if (hasWon) return;

    setState(() {
      for (var balloon in balloons) {
        balloon.y -= balloon.speed; // Move up
        // If balloon goes off top, reset to bottom
        if (balloon.y < -100) {
          balloon.y = 700;
          balloon.x = random.nextDouble() * 300;
        }
      }
    });
  }

  void _popBalloon(int index) {
    _audioplayer.play(AssetSource('sounds/game_sound/balloon_pop.mp3'));
    if (hasWon) return;

    setState(() {
      score++;
      balloons.removeAt(index);
      _spawnBalloon(); // Replace with a new one

      if (score >= winningScore) {
        hasWon = true;
      }
    });
  }

  void _resetGame() {
    setState(() {
      score = 0;
      hasWon = false;
      balloons.clear();
      for (int i = 0; i < 5; i++) _spawnBalloon();
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Sky
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.lightBlueAccent, Colors.white],
              ),
            ),
          ),

          // Balloons
          ...balloons.asMap().entries.map((entry) {
            int idx = entry.key;
            BalloonModel b = entry.value;
            return Positioned(
              left: b.x,
              top: b.y,
              child: GestureDetector(
                onTap: () => _popBalloon(idx),
                child: Column(
                  children: [
                    Container(
                      width: b.size,
                      height: b.size * 1.2,
                      decoration: BoxDecoration(
                        color: b.color,
                        borderRadius: BorderRadius.all(
                          Radius.elliptical(b.size, b.size * 1.2),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(5, 5),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 2,
                      height: 40,
                      color: Colors.brown[300],
                    ), // String
                  ],
                ),
              ),
            );
          }).toList(),

          // Score Display
          Positioned(
            top: 50,
            left: 20,
            child: Text(
              "Balloons Popped: $score / $winningScore",
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),

          // Win Overlay
          if (hasWon)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "🎈 YOU WIN! 🎈",
                      style: TextStyle(
                        fontSize: 50,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _resetGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                      ),
                      child: const Text(
                        "Play Again",
                        style: TextStyle(fontSize: 20, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BalloonModel {
  double x, y, speed, size;
  Color color;
  BalloonModel({
    required this.x,
    required this.y,
    required this.color,
    required this.speed,
    required this.size,
  });
}
