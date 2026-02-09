import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:curiokids/screen/reward_animation_widget.dart';
import 'dart:math';
import 'package:vibration/vibration.dart';

// Represents a single slot in the sequence puzzle
class LetterSlot {
  final String correctLetter;
  String? userLetter;
  final bool isMissing; // True if this slot needs to be filled

  LetterSlot(this.correctLetter, {this.userLetter, required this.isMissing});
}

class AlphabetSequenceGameScreen extends StatefulWidget {
  const AlphabetSequenceGameScreen({super.key});

  @override
  State<AlphabetSequenceGameScreen> createState() =>
      _AlphabetSequenceGameScreenState();
}

class _AlphabetSequenceGameScreenState
    extends State<AlphabetSequenceGameScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<LetterSlot> sequenceSlots = [];
  List<String> availableLetters = [];
  bool showRewardAnimation = false;
  int currentLevel = 1;

  @override
  void initState() {
    super.initState();
    _loadNewSequence();
  }

  void _loadNewSequence() {
    final random = Random();

    // Determine the start letter (A=0, B=1, etc. up to T=19 to ensure space)
    final startCharCode = 'A'.codeUnitAt(0) + random.nextInt(20);

    // Sequence length (4 or 5 letters)
    final sequenceLength = 4 + random.nextInt(2);

    // Determine how many letters will be missing (1 or 2)
    final missingCount = currentLevel < 3 ? 1 : 2;

    // 1. Generate the full sequence (e.g., 'E', 'F', 'G', 'H')
    List<String> fullSequence = List.generate(
      sequenceLength,
      (i) => String.fromCharCode(startCharCode + i),
    );

    List<String> lettersToFind = [];
    List<int> missingIndices = [];

    // 2. Randomly select indices to make missing
    List<int> indices = List.generate(sequenceLength, (i) => i)..shuffle();
    missingIndices = indices.take(missingCount).toList();
    missingIndices.sort();

    // 3. Populate slots and extract letters to find
    sequenceSlots = List.generate(sequenceLength, (index) {
      final letter = fullSequence[index];
      final isMissing = missingIndices.contains(index);

      if (isMissing) {
        lettersToFind.add(letter);
        return LetterSlot(letter, isMissing: true);
      } else {
        return LetterSlot(letter, isMissing: false, userLetter: letter);
      }
    });

    // 4. Generate draggable pool (letters to find + 1-2 distractors)
    List<String> distractors = [];
    const distractorPool = 'BFGHJKMPQRTVWXYZ'; // Common distractors
    while (distractors.length < 2) {
      String randomLetter =
          distractorPool[random.nextInt(distractorPool.length)];
      if (!lettersToFind.contains(randomLetter) &&
          !distractors.contains(randomLetter)) {
        distractors.add(randomLetter);
      }
    }

    availableLetters = [...lettersToFind, ...distractors];
    availableLetters.shuffle();

    setState(() {
      showRewardAnimation = false;
    });
  }

  void _handleDrop(String letter, int slotIndex) {
    // Only accept drops on missing slots
    if (!sequenceSlots[slotIndex].isMissing) return;

    setState(() {
      // 1. If a letter is already in the slot, return it to the available pool
      if (sequenceSlots[slotIndex].userLetter != null) {
        availableLetters.add(sequenceSlots[slotIndex].userLetter!);
      }

      // 2. Place the new letter in the slot and remove it from the pool
      sequenceSlots[slotIndex].userLetter = letter;
      availableLetters.remove(letter);

      // 3. Check for completion only if all missing slots are filled
      if (sequenceSlots
          .where((s) => s.isMissing)
          .every((s) => s.userLetter != null)) {
        _checkAnswer();
      }
    });
  }

  void _checkAnswer() {
    bool correct = true;
    for (var slot in sequenceSlots) {
      // We only check the slots the user had to fill
      if (slot.isMissing && slot.userLetter != slot.correctLetter) {
        correct = false;
        break;
      }
    }

    if (correct) {
      _triggerSuccess();
    } else {
      _showErrorFeedback(); // <-- Triggers the return-to-pool logic
    }
  }

  void _triggerSuccess() {
    setState(() {
      showRewardAnimation = true;
      currentLevel++; // Increase difficulty slightly
    });
    _audioPlayer.play(AssetSource('sounds/correct.mp3'));

    Future.delayed(const Duration(milliseconds: 1500), () {
      _loadNewSequence();
    });
  }

  // 🛑 FIX: Returns all incorrectly placed letters back to the pool.
  void _showErrorFeedback() {
    // 1. Process all slots
    Vibration.vibrate(duration: 300);

    for (var slot in sequenceSlots) {
      if (slot.isMissing && slot.userLetter != null) {
        // Return the letter to the available pool
        // We use add/remove logic in _handleDrop, but here we enforce adding back.
        availableLetters.add(slot.userLetter!);

        // Clear the slot
        slot.userLetter = null;
      }
    }

    setState(() {}); // Trigger rebuild to reflect changes

    // 2. Show the visual error message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Not quite the correct order. The letters have been returned. Try again!',
        ),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Fill the Alphabet Sequence'),
            centerTitle: true,
            backgroundColor: Colors.pink,
          ),
          body: Column(
            children: [
              const SizedBox(height: 40),

              // 1. Instruction and Level
              Text(
                'Level $currentLevel: What letters come next?',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // 2. The Sequence Slots (Consider changing this to Row for better alignment)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: List.generate(
                    sequenceSlots.length,
                    (index) => _buildDropTargetSlot(index),
                  ),
                ),
              ),

              const SizedBox(height: 60),

              const Text(
                'Drag the letters below:',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const SizedBox(height: 20),

              // 3. Draggable Letters Pool
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: availableLetters.map((letter) {
                      return _buildDraggableLetter(letter);
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Reward Animation Layer
        if (showRewardAnimation) const Center(child: RewardAnimationWidget()),
      ],
    );
  }

  // --- Widget Builders ---

  // Creates the individual letter tile that can be dragged
  Widget _buildDraggableLetter(String letter) {
    return Draggable<String>(
      data: letter,
      feedback: LetterTile(
        letter: letter,
        color: Colors.pink.shade300,
        isDraggable: true,
      ),
      childWhenDragging: const SizedBox(
        width: 50,
        height: 50,
      ), // Shrink placeholder
      child: LetterTile(
        letter: letter,
        color: Colors.pink.shade500,
        isDraggable: true,
      ),
    );
  }

  // Creates the drop target slot
  Widget _buildDropTargetSlot(int index) {
    final slot = sequenceSlots[index];

    // If the slot is *not* missing, just display the letter and return.
    if (!slot.isMissing) {
      return LetterTile(
        letter: slot.correctLetter,
        color: Colors.green.shade700,
        isDraggable: false,
      );
    }

    // This is a missing slot: make it a DragTarget
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => true,
      onAcceptWithDetails: (details) {
        _handleDrop(details.data, index);
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: slot.userLetter != null
                ? Colors.yellow.shade100
                : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: candidateData.isNotEmpty
                  ? Colors.yellow.shade700
                  : Colors.pink.shade400,
              width: candidateData.isNotEmpty ? 3 : 2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            slot.userLetter ?? '?', // Placeholder question mark
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: slot.userLetter != null
                  ? Colors.pink.shade900
                  : Colors.grey,
            ),
          ),
        );
      },
    );
  }
}

// --- Reusable Widget for a Letter Tile (Used for Draggable and Fixed letters) ---
class LetterTile extends StatelessWidget {
  final String letter;
  final Color color;
  final bool isDraggable; // Helps differentiate the style

  const LetterTile({
    required this.letter,
    required this.color,
    required this.isDraggable,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        boxShadow: isDraggable
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 3,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
