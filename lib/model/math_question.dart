// lib/model/math_question.dart
import 'dart:math';

class MathQuestion {
  final String questionText; // e.g., "5 + 8 = ?"
  final int correctAnswer;
  final List<int> options;

  MathQuestion({
    required this.questionText,
    required this.correctAnswer,
    required this.options,
  });

  // Factory constructor to generate a new question
  factory MathQuestion.generate() {
    final random = Random();

    // Simple Addition/Subtraction within 10-50 result range
    final num1 = random.nextInt(40) + 10;
    final num2 = random.nextInt(10) + 1;

    // Decide on operation: 0 for addition, 1 for subtraction
    final operation = random.nextInt(2);

    int correctAnswer;
    String questionText;

    if (operation == 0) {
      correctAnswer = num1 + num2;
      questionText = '$num1 + $num2 = ?';
    } else {
      // Ensure result is not negative for subtraction
      final finalNum1 = max(num1, num2);
      final finalNum2 = min(num1, num2);
      correctAnswer = finalNum1 - finalNum2;
      questionText = '$finalNum1 - $finalNum2 = ?';
    }

    // Generate 3 incorrect options (distractors)
    Set<int> optionSet = {correctAnswer};
    while (optionSet.length < 4) {
      int distractor;
      // Generate distractors close to the correct answer but not too far
      distractor =
          correctAnswer + (random.nextInt(3) * 2 - 1); // e.g., +1, -1, +3, -3
      if (distractor <= 0) distractor = 1; // Keep numbers positive
      optionSet.add(distractor);
    }

    List<int> options = optionSet.toList();
    options.shuffle(random); // Randomize option order

    return MathQuestion(
      questionText: questionText,
      correctAnswer: correctAnswer,
      options: options,
    );
  }
}
