import 'package:flutter/material.dart';

class HangmanGame extends StatefulWidget {
  const HangmanGame({super.key});

  @override
  State<HangmanGame> createState() => _HangmanGameState();
}

class _HangmanGameState extends State<HangmanGame> {
  final String targetWord = "FLUTTER"; // You can randomize this from a list
  List<String> guessedLetters = [];
  int mistakes = 0;
  final int maxMistakes = 6;

  void _handleGuess(String letter) {
    if (guessedLetters.contains(letter) || mistakes >= maxMistakes) return;

    setState(() {
      guessedLetters.add(letter);
      if (!targetWord.contains(letter)) {
        mistakes++;
      }
    });

    _checkGameOver();
  }

  void _checkGameOver() {
    bool isWin = targetWord.split('').every((l) => guessedLetters.contains(l));
    if (isWin) {
      _showDialog("You Won! 🎉");
    } else if (mistakes >= maxMistakes) {
      _showDialog("Game Over! 💀", wordReveal: targetWord);
    }
  }

  void _showDialog(String title, {String? wordReveal}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(
          wordReveal != null ? "The word was: $wordReveal" : "Great job!",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _resetGame();
            },
            child: const Text("Play Again"),
          ),
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      guessedLetters = [];
      mistakes = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Flutter Hangman")),
      body: Column(
        children: [
          // 1. Visual Hangman Section
          Expanded(
            flex: 3,
            child: Center(
              child: CustomPaint(
                size: const Size(200, 200),
                painter: HangmanPainter(mistakes),
              ),
            ),
          ),

          // 2. Word Display Section
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              targetWord
                  .split('')
                  .map((l) => guessedLetters.contains(l) ? l : "_")
                  .join(" "),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
          ),

          // 3. Keyboard Section
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split('').map((letter) {
                  bool isGuessed = guessedLetters.contains(letter);
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isGuessed ? Colors.grey : Colors.indigo,
                    ),
                    onPressed: isGuessed ? null : () => _handleGuess(letter),
                    child: Text(letter),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 4. Drawing the Hangman
class HangmanPainter extends CustomPainter {
  final int mistakes;
  HangmanPainter(this.mistakes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;

    // Gallows
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      paint,
    ); // Base
    canvas.drawLine(Offset(20, size.height), Offset(20, 0), paint); // Upright
    canvas.drawLine(
      Offset(20, 0),
      Offset(size.width / 2, 0),
      paint,
    ); // Top beam
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, 20),
      paint,
    ); // Rope

    // Stick Figure
    if (mistakes > 0)
      canvas.drawCircle(Offset(size.width / 2, 40), 20, paint); // Head
    if (mistakes > 1)
      canvas.drawLine(
        Offset(size.width / 2, 60),
        Offset(size.width / 2, 120),
        paint,
      ); // Body
    if (mistakes > 2)
      canvas.drawLine(
        Offset(size.width / 2, 70),
        Offset(size.width / 2 - 30, 100),
        paint,
      ); // Left Arm
    if (mistakes > 3)
      canvas.drawLine(
        Offset(size.width / 2, 70),
        Offset(size.width / 2 + 30, 100),
        paint,
      ); // Right Arm
    if (mistakes > 4)
      canvas.drawLine(
        Offset(size.width / 2, 120),
        Offset(size.width / 2 - 30, 160),
        paint,
      ); // Left Leg
    if (mistakes > 5)
      canvas.drawLine(
        Offset(size.width / 2, 120),
        Offset(size.width / 2 + 30, 160),
        paint,
      ); // Right Leg
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
