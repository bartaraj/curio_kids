import 'package:flutter/material.dart';

class MastermindGame extends StatefulWidget {
  const MastermindGame({super.key});
  @override
  State<MastermindGame> createState() => _MastermindGameState();
}

class _MastermindGameState extends State<MastermindGame> {
  late String secretCode;
  List<String?> currentGuess = List.filled(3, null); // 3-digit as per image
  final List<Map<String, dynamic>> hints = [];
  bool isGameOver = false;

  @override
  void initState() {
    super.initState();
    _generateSecretCode();
  }

  void _generateSecretCode() {
    // Generates 3 unique random digits
    List<int> digits = List.generate(10, (i) => i)..shuffle();
    secretCode = digits.sublist(0, 3).join();
    hints.clear();
    currentGuess = List.filled(3, null);
    isGameOver = false;
    setState(() {});
  }

  String _getClueMessage(int rightPlace, int wrongPlace) {
    if (rightPlace == 1 && wrongPlace == 0)
      return "One number is correct and well placed";
    if (rightPlace == 0 && wrongPlace == 1)
      return "One number is correct but wrongly placed";
    if (rightPlace == 0 && wrongPlace == 2)
      return "Two numbers are correct but wrongly placed";
    if (rightPlace == 0 && wrongPlace == 0) return "Nothing is correct";
    return "$rightPlace well placed, $wrongPlace wrongly placed";
  }

  void _submitGuess() {
    if (currentGuess.contains(null)) return;
    String guess = currentGuess.join();

    int rightPlace = 0;
    int wrongPlace = 0;

    for (int i = 0; i < 3; i++) {
      if (guess[i] == secretCode[i]) {
        rightPlace++;
      } else if (secretCode.contains(guess[i])) {
        wrongPlace++;
      }
    }

    setState(() {
      hints.insert(0, {
        'code': guess,
        'clue': _getClueMessage(rightPlace, wrongPlace),
      });
      if (rightPlace == 3) isGameOver = true;
      currentGuess = List.filled(3, null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5E6CA), // Vintage paper color
      appBar: AppBar(
        title: const Text("Crack the Code?"),
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          const Icon(Icons.lock, size: 80, color: Colors.black),
          _buildLockInput(),
          if (!isGameOver) _buildDigitPicker(),
          if (isGameOver)
            Text(
              "Success! The Code was $secretCode",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              "HINTS",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Colors.white,
                backgroundColor: Colors.green,
                // padding: EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: hints.length,
              itemBuilder: (context, index) => _buildHintCard(hints[index]),
            ),
          ),
          if (isGameOver)
            ElevatedButton(
              onPressed: _generateSecretCode,
              child: const Text("Play Again"),
            ),
        ],
      ),
    );
  }

  Widget _buildLockInput() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children:
            List.generate(
              3,
              (index) => DragTarget<String>(
                onAccept: (data) => setState(() => currentGuess[index] = data),
                builder: (context, _, __) => Container(
                  width: 70,
                  height: 70,
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    border: Border.all(width: 2),
                    color: Colors.white,
                  ),
                  child: Center(
                    child: Text(
                      currentGuess[index] ?? "",
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            )..add(
              IconButton(
                onPressed: currentGuess.contains(null) ? null : _submitGuess,
                icon: const Icon(
                  Icons.check_circle,
                  size: 50,
                  color: Colors.green,
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildDigitPicker() {
    return Wrap(
      spacing: 8,
      children: List.generate(
        10,
        (i) => Draggable<String>(
          data: i.toString(),
          feedback: _digitCircle(i.toString(), true),
          child: _digitCircle(i.toString(), false),
        ),
      ),
    );
  }

  Widget _digitCircle(String val, bool dragging) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dragging ? Colors.grey : Colors.white,
          border: Border.all(),
        ),
        child: Center(
          child: Text(
            val,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildHintCard(Map<String, dynamic> hint) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(),
            color: Colors.white.withOpacity(0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: hint['code']
                .split('')
                .map<Widget>(
                  (char) => Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(border: Border.all()),
                    child: Center(
                      child: Text(
                        char,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 15),
          child: Text(
            hint['clue'],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
