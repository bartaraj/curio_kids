// lib/screen/drag_spelling_game_screen.dart

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

// Import the unified data model
import 'package:curiokids/model/animal_model.dart';
// Assuming you have this widget defined for the reward
import 'package:curiokids/screen/reward_animation_widget.dart';
import 'package:vibration/vibration.dart';

// --- Game Data Loading ---
final List<Animal> spellingWords = getSpellingWords();

class DragSpellingGameScreen extends StatefulWidget {
  const DragSpellingGameScreen({super.key});

  @override
  State<DragSpellingGameScreen> createState() => _DragSpellingGameScreenState();
}

class _DragSpellingGameScreenState extends State<DragSpellingGameScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  int currentWordIndex = 0;
  List<String?> userAnswers = [];
  List<String> availableLetters = [];
  bool showRewardAnimation = false;

  @override
  void initState() {
    super.initState();
    _loadNewWord();
  }

  void _loadNewWord() {
    if (currentWordIndex >= spellingWords.length) {
      currentWordIndex = 0; // Loop for now
    }

    final word = spellingWords[currentWordIndex];
    setState(() {
      userAnswers = List.filled(word.name.length, null);
      availableLetters = word.draggableLetters;
      showRewardAnimation = false;
    });
  }

  // --- MODIFIED: Handle tapping an available letter option ---
  void _handleTapLetter(String tappedLetter) {
    // 1. Find the first empty slot
    final firstEmptySlotIndex = userAnswers.indexOf(null);

    if (firstEmptySlotIndex != -1) {
      final currentWord = spellingWords[currentWordIndex];
      // 2. Determine the correct letter for that specific slot
      final correctLetterForSlot = currentWord.name[firstEmptySlotIndex]
          .toUpperCase();

      // 3. Check for correctness
      if (tappedLetter == correctLetterForSlot) {
        // --- CORRECT TAP: Place the letter ---
        setState(() {
          userAnswers[firstEmptySlotIndex] = tappedLetter;
          availableLetters.remove(tappedLetter);

          // 4. Check for completion
          if (!userAnswers.contains(null)) {
            // Since we validated every tap, the answer MUST be correct here.
            _triggerSuccess();
          }
        });
      } else {
        // --- INCORRECT TAP: Do not place the letter, provide feedback ---
        Vibration.vibrate(duration: 300);

        _audioPlayer.play(
          AssetSource('sounds/incorrect_tap.mp3'),
        ); // Assuming a lighter error sound

        // Optional: Show a temporary visual indicator/shake animation on the slot
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('That letter doesn\'t go here. Try another!'),
            duration: Duration(milliseconds: 500),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // --- Handle tapping a letter that is already in a slot (to remove it) ---
  void _handleTapSlot(int slotIndex) {
    final letterInSlot = userAnswers[slotIndex];

    if (letterInSlot != null) {
      setState(() {
        // 1. Return the letter to the available pool
        availableLetters.add(letterInSlot);

        // 2. Clear the slot
        userAnswers[slotIndex] = null;

        // Sort the available letters so they don't appear randomly at the end
        availableLetters.sort();
      });
    }
  }

  // NOTE: _checkAnswer is now only triggered by success in _handleTapLetter
  void _checkAnswer() {
    // This function is now redundant as validation is per-tap in strict mode.
    // However, it can be kept for future non-strict modes.
  }

  void _triggerSuccess() {
    setState(() {
      showRewardAnimation = true;
    });
    _audioPlayer.play(AssetSource('sounds/correct.mp3'));

    Future.delayed(const Duration(milliseconds: 1500), () {
      setState(() {
        currentWordIndex++;
        _loadNewWord();
      });
    });
  }

  // NOTE: _showErrorFeedback is now redundant as errors are handled per-tap
  void _showErrorFeedback() {
    // This is no longer called in strict sequential mode.
  }

  @override
  Widget build(BuildContext context) {
    final currentWord = spellingWords[currentWordIndex];

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: const Text('Tap-to-Spell Game (Strict Mode)')),
          body: Column(
            children: [
              const SizedBox(height: 20),

              // 1. Image Hint Area
              Image.asset(currentWord.imagePath, height: 120),

              const SizedBox(height: 30),

              // 2. Drop Target Slots (Tap Targets)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    currentWord.name.length,
                    (index) => _buildAnswerSlot(index),
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // 3. Tappable Letters (Options Pool)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      // Renders only the letters currently available in the pool
                      children: availableLetters.map((letter) {
                        return _buildTappableLetter(letter);
                      }).toList(),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),

        // Reward Animation Layer (Conditional)
        if (showRewardAnimation) const Center(child: RewardAnimationWidget()),
      ],
    );
  }

  // --- Widget Builders ---

  // Creates the individual letter box that can be tapped
  Widget _buildTappableLetter(String letter) {
    // Determine if this letter is the correct one for the *next* available slot
    // This allows for visual hinting by changing its color/style
    final firstEmptySlotIndex = userAnswers.indexOf(null);
    bool isNextRequiredLetter = false;

    if (firstEmptySlotIndex != -1) {
      final currentWord = spellingWords[currentWordIndex];
      final correctLetterForSlot = currentWord.name[firstEmptySlotIndex]
          .toUpperCase();
      isNextRequiredLetter = letter == correctLetterForSlot;
    }

    return GestureDetector(
      onTap: () => _handleTapLetter(letter),
      child: LetterTile(
        letter: letter,
        size: 60,
        // Optional: Highlight the correct next letter in strict mode
        color: isNextRequiredLetter
            // ? Colors.blue.shade400
            ? Colors.deepOrange.shade400
            : Colors.deepOrange.shade400,
      ),
    );
  }

  // Creates the slot that displays the letter or an empty placeholder
  Widget _buildAnswerSlot(int index) {
    final letter = userAnswers[index];
    final currentWord = spellingWords[currentWordIndex];
    final correctLetter = currentWord.name[index].toUpperCase();

    // In Strict Mode, if a letter is present, it is guaranteed to be correct.
    final bool isCorrect = letter != null; // Simpler validation

    return GestureDetector(
      onTap: () => _handleTapSlot(index), // Tapping removes the letter
      child: Container(
        width: 50,
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 4.0),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // Color feedback: Light green if filled, gray if empty
          color: letter != null
              ? Colors
                    .green
                    .shade100 // Always correct if filled
              : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: letter != null
                ? Colors
                      .green // Always green border if filled
                : Colors.grey.shade500,
            width: 2,
          ),
        ),
        child: letter != null
            ? Text(
                letter,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800, // Always green text if filled
                ),
              )
            : const Text(
                '_',
                style: TextStyle(fontSize: 30, color: Colors.grey),
              ),
      ),
    );
  }
}

// --- Reusable Widget for a Letter Tile (Tappable item) ---
class LetterTile extends StatelessWidget {
  final String letter;
  final double size;
  final Color color;

  const LetterTile({
    required this.letter,
    this.size = 60,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }
}
