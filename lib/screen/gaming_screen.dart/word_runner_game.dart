import 'package:audioplayers/audioplayers.dart';
import 'package:curiokids/model/animal_model.dart';
import 'package:curiokids/model/food_model.dart';
import 'package:flutter/material.dart';
import 'dart:math';

// --- Enums and Data Models ---

enum Lane { left, center, right }

class LetterToken {
  final String letter;
  final bool isTarget;
  final Lane lane;
  final double yPosition; // Vertical position (0.0=track top, 1.0=track bottom)

  LetterToken({
    required this.letter,
    required this.isTarget,
    required this.lane,
    required this.yPosition,
  });
}

class WordManager {
  List<String> animal = getAnimalNames();
  List<String> food = getFoodNames();
  late final List<String> wordList = animal + food;
  late String currentWord;
  late List<String> remainingLetters;

  WordManager() {
    _selectNewWord();
  }

  void _selectNewWord() {
    final random = Random();
    currentWord = wordList[random.nextInt(wordList.length)];
    remainingLetters = currentWord.split('');
  }

  String get nextLetter =>
      remainingLetters.isNotEmpty ? remainingLetters.first : '';
  bool get isWordComplete => remainingLetters.isEmpty;

  bool collectLetter(String letter) {
    if (letter == nextLetter) {
      remainingLetters.removeAt(0);
      return true;
    }
    return false;
  }

  void nextRound() {
    _selectNewWord();
  }
}

// --- Track Painter (Custom Road Drawing) ---

class TrackPainter extends CustomPainter {
  final double trackVerticalOffset; // Where the road starts (e.g., 0.3)
  final double animationValue; // Used to scroll the lane dashes

  TrackPainter({
    required this.trackVerticalOffset,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final trackColor = Paint()..color = Colors.grey.shade600;
    final laneLine = Paint()
      ..color = Colors.white
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke;

    final double roadStart = size.height * trackVerticalOffset;

    // 1. Draw the Road Background
    canvas.drawRect(
      Rect.fromLTRB(0, roadStart, size.width, size.height),
      trackColor,
    );

    // 2. Draw Lane Divider Lines
    final double x1 = size.width / 3;
    final double x2 = 2 * size.width / 3;

    const double dashHeight = 15;
    const double dashSpace = 25;

    // Use the animationValue to make the dashes appear to scroll
    double startY = roadStart + (animationValue * (dashHeight + dashSpace));

    for (
      double y = startY - (dashHeight + dashSpace);
      y < size.height;
      y += dashHeight + dashSpace
    ) {
      // Draw dash on line 1
      canvas.drawLine(Offset(x1, y), Offset(x1, y + dashHeight), laneLine);
      // Draw dash on line 2
      canvas.drawLine(Offset(x2, y), Offset(x2, y + dashHeight), laneLine);
    }
  }

  @override
  bool shouldRepaint(covariant TrackPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

// --- Main Game Widget ---

class WordRunnerGame extends StatefulWidget {
  const WordRunnerGame({super.key});

  @override
  State<WordRunnerGame> createState() => _WordRunnerGameState();
}

class _WordRunnerGameState extends State<WordRunnerGame>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  int _score = 0;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final WordManager _wordManager = WordManager();
  // 💡 RESTORED: Discrete lane tracking for the character
  Lane _currentLane = Lane.center;
  List<LetterToken> _onScreenTokens = [];
  String _message = 'Tap left/right to switch lanes!';

  // Game Tuning Constants
  static const double _trackVerticalOffset = 0.30;
  static double _scrollSpeed = 0.004;
  static const double _baseTokenSize = 50.0;
  static const double _maxScale = 1.5;
  // static const double _characterSize = 80.0;
  static const double _characterSize = 150.0;
  final bgmContext = AudioContext(
    android: AudioContextAndroid(
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.gain,
    ),
  );

  final sfxContext = AudioContext(
    android: AudioContextAndroid(
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.gainTransientMayDuck,
    ),
  );

  @override
  void initState() {
    super.initState();

    _audioPlayer.setAudioContext(bgmContext);
    _sfxPlayer.setAudioContext(sfxContext);
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    _animationController.addListener(_handleGameLoop);
    _generateTokens();

    // --- 1. SFX Cache Setup ---
    // Create cache linked to the SFX player

    // IMPORTANT: Pre-load all SFX files now.
    // We must list every file the SFX player will use.
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
    _sfxPlayer.setReleaseMode(ReleaseMode.stop); // ✅ IMPORTANT

    _audioPlayer.play(
      AssetSource("sounds/game_sound/game_background_music.mp3"),
    );

    // NOTE: PlayerMode.lowLatency is often managed implicitly by AudioCache/AssetSource
    // but it's good practice to ensure it's set if using raw AudioPlayer methods later.
    // For now, let AudioCache manage the playback using the player.
    // _sfxPlayer.setPlayerMode(PlayerMode.lowLatency); // <-- Can remove this line for AssetSource
  }

  @override
  void dispose() {
    _audioPlayer.stop(); // Stop BGM
    _audioPlayer.dispose();

    // 🟢 CLEANUP: Dispose of the SFX player
    _sfxPlayer.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _wordManager.nextRound(); // Start with a fresh word
      _onScreenTokens.clear(); // Clear all tokens from the screen
      _currentLane = Lane.center; // Center the player
      _score = 0;
      _scrollSpeed = 0.004;
      _message = 'GAME OVER! Try again. Next Word: ${_wordManager.currentWord}';
    });

    // Rerun the game loop (and thus _generateTokens)
    _animationController.repeat();
  }

  void _generateTokens() {
    final random = Random();

    if (_wordManager.isWordComplete) return;

    // --- 1. Spawn Target Letter (Max one on screen at a time) ---
    final hasTargetOnScreen = _onScreenTokens.any((token) => token.isTarget);

    if (!hasTargetOnScreen) {
      Lane targetLane = Lane.values[random.nextInt(3)];
      _onScreenTokens.add(
        LetterToken(
          letter: _wordManager.nextLetter,
          isTarget: true,
          lane: targetLane,
          yPosition: 0.0,
        ),
      );
    }

    // -----------------------------------------------------------
    // 🟢 FIX: Decoy spawning logic - Spawn multiple decoys reliably
    // -----------------------------------------------------------

    // Try to spawn 2 decoys.
    // We use a loop so that if the first decoy attempt fails (e.g., due to lane overlap),
    // we still attempt a second one.
    for (int i = 0; i < 2; i++) {
      // 40% chance to skip spawning a decoy in this slot, providing some variation
      if (random.nextDouble() < 0.6) continue;

      String decoy = String.fromCharCode(
        'A'.codeUnitAt(0) + random.nextInt(26),
      );
      Lane decoyLane = Lane.values[random.nextInt(3)];

      // Ensure the decoy doesn't share the starting lane with the new Target Letter
      // if a target was just spawned.
      bool laneAlreadyOccupied = _onScreenTokens.any(
        (t) => t.lane == decoyLane,
      );

      // Only spawn if the lane is not already taken by a token spawned in this same frame
      if (!laneAlreadyOccupied) {
        _onScreenTokens.add(
          LetterToken(
            letter: decoy,
            isTarget: false,
            lane: decoyLane,
            yPosition: 0.0,
          ),
        );
      }
    }
  }

  void _handleGameLoop() {
    setState(() {
      _onScreenTokens.removeWhere((token) => token.yPosition > 1.0);

      _onScreenTokens = _onScreenTokens.map((token) {
        double newYPos = token.yPosition + _scrollSpeed;

        // --- Collision Check (Restored to check current lane against token lane) ---
        // 1. Check Vertical proximity (Collision Zone: 0.8 to 0.9)
        if (newYPos > 0.8 && (token.yPosition < 0.9)) {
          // 2. Check Horizontal overlap (Only collide if runner is in the token's lane)
          if (token.lane == _currentLane) {
            _handleCollision(token);
            newYPos = 1.1; // Remove token instantly after collision
          }
        }

        return LetterToken(
          letter: token.letter,
          isTarget: token.isTarget,
          lane: token.lane,
          yPosition: newYPos,
        );
      }).toList();

      if (_animationController.value < 0.01) {
        _generateTokens();
      }
    });
  }

  // --- Collision Logic (Unchanged) ---

  Future<void> _handleCollision(LetterToken token) async {
    bool correct = _wordManager.collectLetter(token.letter);

    if (correct) {
      // Case 1: Collected the correct required letter

      _sfxPlayer.play(AssetSource('sounds/game_sound/game_win.mp3'));
      setState(() {
        _score += 1; // 🟢 SCORE: Add 10 points for each correct letter
        _scrollSpeed += 0.0001;
      });

      _message = 'YAY! Collected: ${token.letter}!';
      if (_wordManager.isWordComplete) {
        setState(() {
          _score += 5;
        });
        _message = 'WORD COMPLETE! ${_wordManager.currentWord}!';
        _animationController.stop();
        Future.delayed(const Duration(seconds: 2), () {
          _wordManager.nextRound();
          _message = 'Next Word: ${_wordManager.currentWord}';
          _onScreenTokens.clear();
          _animationController.repeat();
        });
      }
    } else {
      // Case 2: Collected a Decoy OR missed the required letter

      if (token.isTarget) {
        // It was the required letter, but the player missed it (happens if the letter is removed for passing the runner, but this line is redundant if using collision only for collecting)
        _message = 'MISSED! Needed ${token.letter}';
      } else {
        // 🟢 FAILURE CONDITION: Collected a decoy token
        _sfxPlayer.play(AssetSource('sounds/game_sound/game_lose.mp3'));

        _message =
            'OOPS! You collected a DECOY letter: ${token.letter}! Game Over.';
        _animationController.stop();
        Future.delayed(const Duration(seconds: 2), () {
          _resetGame(); // ⬅️ Call the new reset method
        });
      }
    }
  }
  // --- 💡 RESTORED Input Handling: Snap Lane Switching ---

  void _switchLane(double dx, double trackWidth) {
    // If tap/swipe is in the left half, switch left, otherwise switch right.
    setState(() {
      if (dx < trackWidth / 2) {
        // Switch Left
        if (_currentLane == Lane.center)
          _currentLane = Lane.left;
        else if (_currentLane == Lane.right)
          _currentLane = Lane.center;
      } else {
        // Switch Right
        if (_currentLane == Lane.center)
          _currentLane = Lane.right;
        else if (_currentLane == Lane.left)
          _currentLane = Lane.center;
      }
    });
    _message = 'Run & Collect the next letter: ${_wordManager.nextLetter}';
  }

  // Helper to map Lane enum to a center position fraction
  double _getLaneXPosition(Lane lane) {
    switch (lane) {
      case Lane.left:
        return 0.166; // Center of 1st 1/3 section
      case Lane.center:
        return 0.5; // Center of 2nd 1/3 section
      case Lane.right:
        return 0.833; // Center of 3rd 1/3 section
    }
  }

  // --- UI Builder ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Word Runner Game (Snap)')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final trackWidth = constraints.maxWidth;
          final trackHeight = constraints.maxHeight;

          return GestureDetector(
            // 💡 RESTORED: Tap to switch lanes
            onTapDown: (details) =>
                _switchLane(details.localPosition.dx, trackWidth),
            onHorizontalDragEnd: (details) {
              // Also allows swiping to change lanes
              _switchLane(
                details.primaryVelocity! < 0 ? 0 : trackWidth,
                trackWidth,
              );
            },
            child: Container(
              width: trackWidth,
              height: trackHeight,
              color: Colors.lightBlue.shade100,
              child: Stack(
                children: [
                  CustomPaint(
                    size: Size(trackWidth, trackHeight),
                    painter: TrackPainter(
                      trackVerticalOffset: _trackVerticalOffset,
                      animationValue: _animationController.value,
                    ),
                  ),

                  _buildProgressDisplay(),

                  // Letters with Perspective Scaling
                  ..._onScreenTokens.map(
                    (token) => _buildToken(token, trackWidth, trackHeight),
                  ),

                  // Character is positioned based on the discrete lane
                  _buildCharacter(trackWidth),

                  _buildMessageOverlay(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- UI Builder Methods ---

  Widget _buildProgressDisplay() {
    return Positioned(
      top: 20,
      left: 0,
      right: 0,
      child: Center(
        child: Column(
          children: [
            Text(
              "Score: ${_score}",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              'Target Word: ${_wordManager.currentWord}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _wordManager.currentWord.split('').asMap().entries.map((
                entry,
              ) {
                final index = entry.key;
                final letter = entry.value;
                final collected =
                    index <
                    (_wordManager.currentWord.length -
                        _wordManager.remainingLetters.length);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: collected
                          ? Colors.blue.shade700
                          : Colors.grey.shade400,
                      decoration: collected
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToken(LetterToken token, double trackWidth, double trackHeight) {
    // 1. Calculate the Scaling Factor (Perspective)
    final double scaleFactor = 1.0 + (token.yPosition * (_maxScale - 1.0));

    // 2. Calculate the Road Dimensions
    final roadHeight = trackHeight * (1.0 - _trackVerticalOffset);
    final topOffset = trackHeight * _trackVerticalOffset;

    // 3. Calculate X position (Center of Lane, accounting for scaled size)
    final scaledSize = _baseTokenSize * scaleFactor;
    final left = _getLaneXPosition(token.lane) * trackWidth - (scaledSize / 2);

    // 4. Calculate Y position (Centered vertically on the calculated road position)
    final top = (token.yPosition * roadHeight) + topOffset - (scaledSize / 2);

    return Positioned(
      left: left,
      top: top,
      child: Transform.scale(
        scale: scaleFactor,
        child: Container(
          width: _baseTokenSize,
          height: _baseTokenSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: token.isTarget
                ? Colors.yellow.shade400
                : Colors.red.shade300,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: token.isTarget ? Colors.black : Colors.red.shade900,
              width: 3,
            ),
          ),
          child: Text(
            token.letter,
            style: TextStyle(
              fontSize: 24 / scaleFactor,
              fontWeight: FontWeight.bold,
              color: token.isTarget ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // 💡 RESTORED: Character position based on discrete lane snap
  Widget _buildCharacter(double trackWidth) {
    final targetX =
        _getLaneXPosition(_currentLane) * trackWidth - (_characterSize / 2);

    return AnimatedPositioned(
      // Smoothly animate the switch between the three lane positions
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      left: targetX,
      bottom: 20,
      child: Container(
        width: _characterSize,
        height: _characterSize,
        alignment: Alignment.center,
        // decoration: BoxDecoration(
        //   color: Colors.blue.shade600,
        //   borderRadius: BorderRadius.circular(15),
        //   // border: Border.all(color: Colors.blue.shade900, width: 3),
        // ),
        // child: const Text('🏃', style: TextStyle(fontSize: 40)),
        child: Image.asset("assets/images/character/character_running.png"),
      ),
    );
  }

  Widget _buildMessageOverlay() {
    return Positioned(
      bottom: 120,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            _message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// --- App Entry Point (Unchanged) ---
