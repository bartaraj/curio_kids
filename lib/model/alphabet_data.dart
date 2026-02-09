// lib/alphabet_data.dart

import 'package:flutter/material.dart';

// lib/model/alphabet_data.dart

class FlashCardItem {
  final String letter;
  final String word;
  final String imagePath; // Path to your asset image (e.g., 'assets/apple.png')
  final Color color;

  const FlashCardItem({
    required this.letter,
    required this.word,
    required this.imagePath,
    required this.color,
  });
  bool get isLottie => imagePath.endsWith('.json');
}

// Example data for the full alphabet
final List<FlashCardItem> kFlashCards = [
  FlashCardItem(
    letter: 'A',
    word: 'Ant',
    imagePath: 'assets/lottie/ant.json',
    color: Colors.red.shade400,
  ),
  FlashCardItem(
    letter: 'B',
    word: 'Ball',
    imagePath: 'assets/lottie/soccer-ball.json',
    color: Colors.blue.shade400,
  ),
  FlashCardItem(
    letter: 'C',
    word: 'Cat',
    imagePath: 'assets/lottie/cute-cat.json',
    color: Colors.green.shade600,
  ),
  FlashCardItem(
    letter: 'D',
    word: 'Dog',
    imagePath: 'assets/lottie/dog.json',
    color: Colors.orange.shade600,
  ),
  FlashCardItem(
    letter: 'E',
    word: 'Elephant',
    imagePath: 'assets/lottie/elephant.json',
    color: Colors.purple.shade400,
  ),
  FlashCardItem(
    letter: 'F',
    word: 'Fish',
    imagePath: 'assets/lottie/fish.json',
    color: Colors.teal.shade400,
  ),
  FlashCardItem(
    letter: 'G',
    word: 'Goat',
    imagePath: 'assets/lottie/goat.json',
    color: Colors.deepPurple.shade400,
  ),
  FlashCardItem(
    letter: 'H',
    word: 'Hen',
    imagePath: 'assets/lottie/hen.json',
    color: Colors.brown.shade400,
  ),
  FlashCardItem(
    letter: 'I',
    word: 'Ice Cream',
    imagePath: 'assets/lottie/icecream.json',
    color: Colors.pink.shade300,
  ),
  FlashCardItem(
    letter: 'J',
    word: 'Juice',
    imagePath: 'assets/juice.png',
    color: Colors.amber.shade700,
  ),
  FlashCardItem(
    letter: 'K',
    word: 'Kite',
    imagePath: 'assets/lottie/kite.json',
    color: Colors.cyan.shade600,
  ),
  FlashCardItem(
    letter: 'L',
    word: 'Lion',
    imagePath: 'assets/lottie/lion.json',
    color: Colors.orangeAccent.shade400,
  ),
  FlashCardItem(
    letter: 'M',
    word: 'Monkey',
    imagePath: 'assets/lottie/monkey.json',
    color: Colors.brown.shade600,
  ),
  FlashCardItem(
    letter: 'N',
    word: 'Nest',
    imagePath: 'assets/lottie/nest.json',
    color: Colors.green.shade800,
  ),
  FlashCardItem(
    letter: 'O',
    word: 'Orange',
    imagePath: 'assets/orange.png',
    color: Colors.deepOrange.shade500,
  ),
  FlashCardItem(
    letter: 'P',
    word: 'Parrot',
    imagePath: 'assets/lottie/parrot.json',
    color: Colors.pink.shade200,
  ),
  FlashCardItem(
    letter: 'Q',
    word: 'Queen',
    imagePath: 'assets/queen.png',
    color: Colors.purpleAccent.shade400,
  ),
  FlashCardItem(
    letter: 'R',
    word: 'Rabbit',
    imagePath: 'assets/lottie/rabbit.json',
    color: Colors.indigo.shade400,
  ),
  FlashCardItem(
    letter: 'S',
    word: 'Sun',
    imagePath: 'assets/lottie/sun.json',
    color: Colors.amber.shade600,
  ),
  FlashCardItem(
    letter: 'T',
    word: 'Tree',
    imagePath: 'assets/tree.png',
    color: Colors.green.shade700,
  ),
  FlashCardItem(
    letter: 'U',
    word: 'Umbrella',
    imagePath: 'assets/lottie/umbrella.json',
    color: Colors.redAccent.shade200,
  ),
  FlashCardItem(
    letter: 'V',
    word: 'Van',
    imagePath: 'assets/lottie/van.json',
    color: Colors.blueGrey.shade500,
  ),
  FlashCardItem(
    letter: 'W',
    word: 'Water',
    imagePath: 'assets/lottie/water.json',
    color: Colors.blue.shade600,
  ),
  FlashCardItem(
    letter: 'X',
    word: 'Xylophone',
    imagePath: 'assets/xylophone.png',
    color: Colors.pinkAccent.shade100,
  ),
  FlashCardItem(
    letter: 'Y',
    word: 'Yo-Yo',
    imagePath: 'assets/yoyo.png',
    color: Colors.yellow.shade800,
  ),
  FlashCardItem(
    letter: 'Z',
    word: 'Zebra',
    imagePath: 'assets/zebra.png',
    color: Colors.black87,
  ),
];
// --- Global Constants ---
const double kBasePieceThickness = 50.0;
const double kBasePieceLength = 250.0;
const double kPuzzleAreaSize = 350.0; // The size of the Stack area

class PuzzlePiece {
  final String id; // e.g., 'A_Side1', 'A_Bar'
  final Color color;
  final double width;
  final double height;
  final double rotation; // In radians
  final Alignment targetAlignment; // Where this piece should snap

  const PuzzlePiece({
    required this.id,
    required this.color,
    this.width = kBasePieceThickness,
    this.height = kBasePieceLength,
    this.rotation = 0.0,
    required this.targetAlignment,
  });
}

// Map containing data for the alphabet. You must populate the rest!
final Map<String, List<PuzzlePiece>> alphabetPuzzles = {
  // --- I (1 PIECE) --- Simple Vertical Line
  'I': [
    const PuzzlePiece(
      id: 'I_V',
      color: Colors.blueAccent,
      height: 300,
      targetAlignment: Alignment.center,
    ),
  ],

  // --- L (2 PIECES) --- Vertical and Horizontal
  'L': [
    const PuzzlePiece(
      id: 'L_V',
      color: Colors.redAccent,
      height: 300,
      targetAlignment: Alignment(-0.3, 0.0),
    ),
    const PuzzlePiece(
      id: 'L_H',
      color: Colors.deepOrange,
      width: 200,
      height: 50,
      targetAlignment: Alignment(0.3, 0.4),
    ),
  ],

  // --- A (3 PIECES) --- Two Slanted Sides and a Bar
  'A': [
    // Slanted Side 1 (Rotated)
    const PuzzlePiece(
      id: 'A_Side1',
      color: Colors.purple,
      height: 250,
      rotation: 0.4, // Rotate ~23 degrees left
      targetAlignment: Alignment(0.35, -0.2),
    ),
    // Slanted Side 2 (Rotated)
    const PuzzlePiece(
      id: 'A_Side2',
      color: Colors.pinkAccent,
      height: 250,
      rotation: -0.4, // Rotate ~23 degrees right
      targetAlignment: Alignment(-0.35, -0.2),
    ),
    // Horizontal Bar
    const PuzzlePiece(
      id: 'A_Bar',
      color: Colors.lightGreen,
      width: 180,
      height: 50,
      rotation: 0.0,
      targetAlignment: Alignment(0.0, -0.1),
    ),
  ],

  // --- Z (You need to define 23 more letters here!) ---
  'Z': [
    // Example piece definition for Z
    // ...
  ],
};
