// lib/widget/question_overlay.dart
import 'package:flutter/material.dart';
import 'package:curiokids/model/math_question.dart';

class QuestionOverlay extends StatelessWidget {
  final MathQuestion question;
  final Function(int selectedAnswer) onAnswerSelected;

  const QuestionOverlay({
    super.key,
    required this.question,
    required this.onAnswerSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54, // Dark background to focus on the quiz
      alignment: Alignment.center,
      child: Card(
        margin: const EdgeInsets.all(30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Question Text
              Text(
                'TIME FOR MATH! What is:',
                style: TextStyle(fontSize: 18, color: Colors.blueGrey.shade700),
              ),
              const SizedBox(height: 10),
              Text(
                question.questionText,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 25),
              // Option Buttons
              Wrap(
                spacing: 15,
                runSpacing: 15,
                alignment: WrapAlignment.center,
                children: question.options.map((option) {
                  return SizedBox(
                    width: 120,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () => onAnswerSelected(option),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: Text(option.toString()),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
