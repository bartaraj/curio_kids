// lib/screen/memory_match_game_screen.dart

import 'package:flutter/material.dart';
import 'dart:math';
import 'package:curiokids/model/memory_card_model.dart';
import 'package:curiokids/model/animal_model.dart';

// Data model for a single card in the game

class MemoryMatchGameScreen extends StatefulWidget {
  const MemoryMatchGameScreen({super.key});

  @override
  State<MemoryMatchGameScreen> createState() => _MemoryMatchGameScreenState();
}

class _MemoryMatchGameScreenState extends State<MemoryMatchGameScreen> {
  // A list of items to use for the pairs (e.g., letters, numbers, simple shapes)
  // final List<String> _possibleContents = [
  //   'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J',
  //   // In a real app, these would be image asset paths like 'assets/icons/apple.png'
  // ];
  final _possibleContents = getMatchingContentPaths();

  List<MemoryCard> _cards = [];
  List<int> _flippedIndices =
      []; // Stores indices of the 1 or 2 cards currently flipped
  bool _isChecking =
      false; // Flag to prevent rapid clicking during the check delay
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _loadNewGame(8); // Start with 8 cards (4 pairs)
  }

  // Generates a new game board with 'cardCount' cards (must be an even number)
  void _loadNewGame(int cardCount) {
    if (cardCount % 2 != 0) return; // Ensure an even number of cards

    final random = Random();

    // Select the required number of unique contents for the pairs
    _possibleContents.shuffle(random);
    final selectedContents = _possibleContents.take(cardCount ~/ 2).toList();

    // Create the pairs
    List<MemoryCard> newCards = [];
    for (int i = 0; i < selectedContents.length; i++) {
      final content = selectedContents[i];
      // Create two cards with the same content and ID
      newCards.add(MemoryCard(id: i, content: content));
      newCards.add(MemoryCard(id: i, content: content));
    }

    // Shuffle the cards and reset game state
    newCards.shuffle(random);

    setState(() {
      _cards = newCards;
      _flippedIndices = [];
      _isChecking = false;
      _score = 0;
    });
  }

  void _handleCardTap(int index) {
    // Ignore taps if a check is in progress or if the card is already flipped/matched
    if (_isChecking || _cards[index].isFlipped || _cards[index].isMatched) {
      return;
    }

    setState(() {
      // 1. Flip the card
      _cards[index] = _cards[index].copyWith(isFlipped: true);
      _flippedIndices.add(index);
    });

    // 2. Check for a match if two cards are flipped
    if (_flippedIndices.length == 2) {
      _isChecking = true;
      _checkForMatch();
    }
  }

  void _checkForMatch() {
    final index1 = _flippedIndices[0];
    final index2 = _flippedIndices[1];
    final card1 = _cards[index1];
    final card2 = _cards[index2];

    if (card1.id == card2.id) {
      // It's a match!
      Future.delayed(const Duration(milliseconds: 500), () {
        setState(() {
          // Permanently set the cards as matched
          _cards[index1] = card1.copyWith(isMatched: true, isFlipped: true);
          _cards[index2] = card2.copyWith(isMatched: true, isFlipped: true);
          _score += 10;
          _flippedIndices.clear();
          _isChecking = false;
        });
        _checkGameEnd();
      });
    } else {
      // No match, flip them back after a delay
      Future.delayed(const Duration(milliseconds: 1000), () {
        setState(() {
          // Flip both cards back down
          _cards[index1] = card1.copyWith(isFlipped: false);
          _cards[index2] = card2.copyWith(isFlipped: false);
          _flippedIndices.clear();
          _isChecking = false;
        });
      });
    }
  }

  void _checkGameEnd() {
    if (_cards.every((card) => card.isMatched)) {
      // Game Over!
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🎉 Congratulations! You matched all pairs! Final Score: $_score',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      // Automatically load a new, slightly harder game after a delay
      Future.delayed(const Duration(milliseconds: 3000), () {
        int newCardCount = (_cards.length + 2) <= _possibleContents.length * 2
            ? _cards.length + 2
            : 8; // Max 20, reset to 8 if max reached
        _loadNewGame(newCardCount);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine the grid layout: 4x2, 4x3, 4x4, etc.
    final cardCount = _cards.length;
    final columns = cardCount <= 12 ? 4 : 5;
    final rows = cardCount ~/ columns;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Match Game'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text(
                'Score: $_score',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Find the matching pairs!',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),

              // Grid for the Cards
              Expanded(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(), // Keep grid fixed
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio:
                        0.8, // Make cards slightly taller than wide
                  ),
                  itemCount: cardCount,
                  itemBuilder: (context, index) {
                    return _buildCard(index);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(int index) {
    final card = _cards[index];
    final isFlipped = card.isFlipped;
    final isMatched = card.isMatched;

    return GestureDetector(
      onTap: () => _handleCardTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isMatched
              ? Colors
                    .green
                    .shade200 // Matched cards have a soft green background
              : isFlipped
              ? Colors
                    .white // Flipped cards are white/content color
              : Colors.deepPurple, // Face-down card color
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isMatched
                ? Colors.green.shade700
                : Colors.deepPurple.shade700,
            width: isMatched ? 3.0 : 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: isFlipped
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.asset(card.content, fit: BoxFit.contain),
                )
              : const Text(
                  '?', // Face-down indicator
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
