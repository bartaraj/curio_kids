import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// --- Data Model (Unchanged) ---
class MathQuestion {
  final String question;
  final int correctAnswer;
  final List<int> options;

  MathQuestion({
    required this.question,
    required this.correctAnswer,
    required this.options,
  });
}

// --- Track Painter (Custom Road Drawing) (Unchanged) ---
class TrackPainter extends CustomPainter {
  final double trackVerticalOffset;
  final double trackOffset;

  TrackPainter({required this.trackVerticalOffset, required this.trackOffset});

  @override
  void paint(Canvas canvas, Size size) {
    final trackColor = Paint()..color = Colors.grey.shade600;
    final laneLine = Paint()
      ..color = const Color.fromARGB(255, 255, 255, 255)
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke;
    final borderLine = Paint()
      ..color = Colors.brown.shade700
      ..strokeWidth = 8.0
      ..style = PaintingStyle.stroke;

    final double roadStart = size.height * trackVerticalOffset;
    final double trackWidth = size.width * 0.95;
    final double trackLeft = size.width * (1.0 - 0.95) / 2;

    // 1. Draw the Road Background
    canvas.drawRect(
      Rect.fromLTRB(trackLeft, roadStart, trackLeft + trackWidth, size.height),
      trackColor,
    );

    // 2. Draw Lane Divider Lines
    final double x1 =
        trackLeft + trackWidth * 0.25; // Adjusted line positions for 2 lanes
    final double x2 = trackLeft + trackWidth * 0.75;

    const double dashHeight = 50;
    const double dashSpace = 50;
    const double segmentLength = dashHeight + dashSpace;

    // Calculate the start Y position based on the scrolling offset
    double startY = roadStart + (trackOffset % segmentLength);

    // Draw lines only down the middle of the road (one set of dashes)
    for (
      double y = startY - segmentLength;
      y < size.height;
      y += segmentLength
    ) {
      canvas.drawLine(
        Offset(trackLeft + trackWidth / 2, y),
        Offset(trackLeft + trackWidth / 2, y + dashHeight),
        laneLine,
      );
    }

    // 3. Draw Track Borders (Optional, matching old border)
    canvas.drawLine(
      Offset(trackLeft, roadStart),
      Offset(trackLeft, size.height),
      borderLine,
    );
    canvas.drawLine(
      Offset(trackLeft + trackWidth, roadStart),
      Offset(trackLeft + trackWidth, size.height),
      borderLine,
    );
  }

  @override
  bool shouldRepaint(covariant TrackPainter oldDelegate) {
    return oldDelegate.trackOffset != trackOffset;
  }
}

// --- Main Screen Widget ---

class MathRaceScreen extends StatefulWidget {
  const MathRaceScreen({super.key});

  @override
  State<MathRaceScreen> createState() => _MathRaceScreenState();
}

class _MathRaceScreenState extends State<MathRaceScreen>
    with SingleTickerProviderStateMixin {
  double _userDistance = 0.0;
  double _opponentDistance = 0.0;
  double _trackOffset = 0.0;

  late AnimationController _animationController;

  // Game constants
  static const double _raceLength = 100.0;
  static const double _baseSpeed = 0.005;
  static const double _userBoost =
      1.0; // Increased boost for meaningful distance change
  static const double _opponentBoost = 1.0; // Increased boost
  static const double _trackVerticalOffset = 0.15; // Road starts 15% down
  static const double _distanceToPixelScale =
      50.0; // 1 distance unit = 50 pixels movement

  bool _showQuestion = false;
  late MathQuestion _currentQuestion;
  final Random _random = Random();
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _generateQuestion();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    _timer = Timer.periodic(const Duration(milliseconds: 16), _updateRace);
  }

  // --- Game Logic ---

  void _updateRace(Timer timer) {
    final double previousUserDistance = _userDistance;

    // 1. Update Distances - ONLY increase distance if NO question is showing
    if (!_showQuestion) {
      // <--- KEY CHANGE: Pause base speed movement
      _userDistance += _baseSpeed;
      _opponentDistance += _baseSpeed;
    }

    _userDistance = _userDistance.clamp(0.0, _raceLength);
    _opponentDistance = _opponentDistance.clamp(0.0, _raceLength);

    // 2. Update Track Offset (Scroll track based on User's movement)
    // The track scrolling should still happen regardless of the question state
    // to give the illusion of constant speed/motion, but it should only reflect
    // the user's *actual* forward movement.
    final double distanceGained = _userDistance - previousUserDistance;
    if (distanceGained > 0) {
      _trackOffset += distanceGained * _distanceToPixelScale;
    }

    // We only call setState if there's a game state change (question/win) or a significant distance change
    if (!_showQuestion && _random.nextDouble() < 0.005) {
      // Increased question frequency for testing
      setState(() {
        _showQuestion = true;
      });
    }

    // Check game end conditions
    if (_userDistance >= _raceLength || _opponentDistance >= _raceLength) {
      _timer.cancel();
      String winner = _userDistance >= _raceLength
          ? "You Win!"
          : "Opponent Wins!";
      _showResultDialog(winner);
    }

    // Ensure UI updates occur, particularly when distance changes
    if (distanceGained > 0 || _showQuestion) {
      // Use setState to ensure progress bars and runner positions update
      setState(() {});
    }
  }

  void _generateQuestion() {
    int a = _random.nextInt(10) + 1;
    int b = _random.nextInt(10) + 1;
    int correctAnswer = a + b;

    List<int> options = [correctAnswer];

    while (options.length < 4) {
      int wrong = _random.nextInt(20) + 1;
      if (!options.contains(wrong) && (wrong != correctAnswer)) {
        options.add(wrong);
      }
    }
    options.shuffle();

    _currentQuestion = MathQuestion(
      question: "$a + $b = ?",
      correctAnswer: correctAnswer,
      options: options,
    );
  }

  void _answerQuestion(int answer) {
    setState(() {
      if (answer == _currentQuestion.correctAnswer) {
        _userDistance += _userBoost;
      } else {
        _opponentDistance += _opponentBoost;
      }
      _userDistance = _userDistance.clamp(0.0, _raceLength);
      _opponentDistance = _opponentDistance.clamp(0.0, _raceLength);

      _showQuestion = false;
      _generateQuestion();
    });
  }

  void _showResultDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          message,
          style: TextStyle(
            color: message == "You Win!" ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          "Final Score: You: ${_userDistance.toStringAsFixed(1)} | Opponent: ${_opponentDistance.toStringAsFixed(1)}",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetRace();
            },
            child: const Text("Play Again"),
          ),
        ],
      ),
    );
  }

  void _resetRace() {
    setState(() {
      _userDistance = 0.0;
      _opponentDistance = 0.0;
      _trackOffset = 0.0;
      _showQuestion = false;
    });
    _generateQuestion();
    _timer = Timer.periodic(const Duration(milliseconds: 16), _updateRace);
  }

  @override
  void dispose() {
    _timer.cancel();
    _animationController.dispose();
    super.dispose();
  }

  // --- UI / Widgets ---

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Runner positions are FIXED vertically on the screen
    const double runnerVerticalPosition = 0.5;

    // The relative position of the opponent to the user based on score difference
    final double distanceDifference = _opponentDistance - _userDistance;

    // Convert the distance difference to a vertical pixel offset
    final double opponentRelativeVerticalOffset =
        distanceDifference * _distanceToPixelScale;

    // Track width and left position
    const double trackWidthFraction = 0.85;
    final double trackWidth = size.width * trackWidthFraction;
    final double trackLeft = size.width * (1.0 - trackWidthFraction) / 2;
    const double runnerSize = 50.0; // Size of the Icon

    return Scaffold(
      appBar: AppBar(
        title: const Text("🚀 Math Race Challenge (Animated)"),
        backgroundColor: Colors.lightGreen.shade700,
      ),
      body: Stack(
        children: [
          // --- Animated Track Background (CustomPainter) ---
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return CustomPaint(
                size: size,
                painter: TrackPainter(
                  trackVerticalOffset: _trackVerticalOffset,
                  // The trackOffset updates in _updateRace, causing the scrolling illusion
                  trackOffset: _trackOffset,
                ),
              );
            },
          ),

          // --- User Runner (Blue) - Fixed Vertical Position ---
          Positioned(
            top: size.height * runnerVerticalPosition,
            left:
                trackLeft +
                trackWidth * 0.25 -
                (runnerSize / 2), // Centered in the left lane
            child: Column(
              children: [
                const Icon(
                  Icons.accessibility_new,
                  size: runnerSize,
                  color: Colors.blue,
                ),
                Text(
                  "You: ${_userDistance.toStringAsFixed(1)}",
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // --- Opponent Runner (Red) - Positioned Relative to User ---
          Positioned(
            // Vertical position moves based on the difference from the user
            top:
                size.height * runnerVerticalPosition -
                opponentRelativeVerticalOffset,
            left:
                trackLeft +
                trackWidth * 0.75 -
                (runnerSize / 2), // Centered in the right lane
            child: Column(
              children: [
                const Icon(
                  Icons.directions_run,
                  size: runnerSize,
                  color: Colors.red,
                ),
                Text(
                  "Opponent: ${_opponentDistance.toStringAsFixed(1)}",
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // --- Question Overlay (MODIFIED: Now a partial overlay at the top) ---
          if (_showQuestion)
            Positioned(
              top:
                  size.height *
                  _trackVerticalOffset, // Start question card at the top of the road
              left: 0,
              right: 0,
              // Add a semi-transparent background to dim the track
              child: Container(
                color: Colors.black.withOpacity(0.5),
                padding: const EdgeInsets.only(top: 20, bottom: 20),
                child: Center(
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 30),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _currentQuestion.question,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: _currentQuestion.options
                                .map(
                                  (opt) => ElevatedButton(
                                    onPressed: () => _answerQuestion(opt),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange.shade400,
                                      minimumSize: const Size(120, 50),
                                    ),
                                    child: Text(
                                      "$opt",
                                      style: const TextStyle(
                                        fontSize: 22,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // --- Progress Indicator (Unchanged) ---
          Positioned(
            bottom: 10,
            left: 20,
            right: 20,
            child: Column(
              children: [
                const Text(
                  "Race Progress: Keep going!",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (_userDistance / _raceLength).clamp(0.0, 1.0),
                        backgroundColor: Colors.grey.shade300,
                        color: Colors.blue,
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (_opponentDistance / _raceLength).clamp(
                          0.0,
                          1.0,
                        ),
                        backgroundColor: Colors.grey.shade300,
                        color: Colors.red,
                        minHeight: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
