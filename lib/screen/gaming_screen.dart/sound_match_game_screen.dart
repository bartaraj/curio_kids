import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:curiokids/model/animal_model.dart';
import 'package:curiokids/screen/reward_animation_widget.dart';

/// Filtered list: Only includes animals that have a valid sound file assigned.

class SoundMatchGameScreen extends StatefulWidget {
  const SoundMatchGameScreen({super.key});

  @override
  State<SoundMatchGameScreen> createState() => _SoundMatchGameScreenState();
}

class _SoundMatchGameScreenState extends State<SoundMatchGameScreen> {
  late final List<Animal> allSoundMatchAnimals;
  final AudioPlayer _audioPlayer = AudioPlayer();

  late Animal _targetAnimal;
  late List<Animal> _options;

  int currentQuestionIndex = 0;
  bool isPlaying = false;
  bool showRewardAnimation = false;

  Animal? _selectedAnswer;
  bool _isAnswerCorrect = false;

  @override
  void initState() {
    super.initState();
    allSoundMatchAnimals = getSoundMatchAnimals();
    print("the sound match animals are${allSoundMatchAnimals}");
    _loadNewQuestion();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _loadNewQuestion() {
    if (allSoundMatchAnimals.isEmpty) return;

    if (currentQuestionIndex >= allSoundMatchAnimals.length) {
      return; // UI will handle Game Over state
    }

    _targetAnimal = allSoundMatchAnimals[currentQuestionIndex];

    // Generate 3 distractors from the full pool (excluding target)
    final otherAnimals = allSoundMatchAnimals
        .where((a) => a.name != _targetAnimal.name)
        .toList();
    otherAnimals.shuffle();
    final distractors = otherAnimals.take(3).toList();

    // Create the 4-option grid and scramble
    _options = [...distractors, _targetAnimal];
    _options.shuffle();

    setState(() {
      _selectedAnswer = null;
      _isAnswerCorrect = false;
      showRewardAnimation = false;
    });

    // Auto-play the sound with a slight delay so the UI can settle
    Future.delayed(const Duration(milliseconds: 600), _playSound);
  }

  Future<void> _playSound() async {
    if (_targetAnimal.soundPath == null) return;

    setState(() => isPlaying = true);

    try {
      await _audioPlayer.stop(); // Stop any currently playing sound
      await _audioPlayer.play(AssetSource(_targetAnimal.soundPath!));

      // Wait for audio to finish to toggle the icon back
      _audioPlayer.onPlayerComplete.first.then((_) {
        if (mounted) setState(() => isPlaying = false);
      });
    } catch (e) {
      debugPrint('Audio Playback Error: $e');
      if (mounted) setState(() => isPlaying = false);
    }
  }

  void _handleAnswerTap(Animal selectedAnimal) {
    if (_selectedAnswer != null || showRewardAnimation) return;

    final isCorrect = selectedAnimal.name == _targetAnimal.name;

    setState(() {
      _selectedAnswer = selectedAnimal;
      _isAnswerCorrect = isCorrect;
    });

    if (isCorrect) {
      _triggerSuccess();
    } else {
      _triggerFailure();
    }
  }

  void _triggerSuccess() {
    setState(() => showRewardAnimation = true);

    // Play success chime
    _audioPlayer.play(AssetSource('sounds/correct.mp3'));

    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          currentQuestionIndex++;
          _loadNewQuestion();
        });
      }
    });
  }

  void _triggerFailure() {
    _audioPlayer.play(
      AssetSource('sounds/wrong.mp3'),
    ); // Optional: add a 'wrong' sound

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _selectedAnswer = null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Try again! Listen closely!'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 1),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // 1. Check for Empty List Error
    if (allSoundMatchAnimals.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No animals with sounds found.")),
      );
    }

    // 2. Check for Game Completion
    if (currentQuestionIndex >= allSoundMatchAnimals.length) {
      return _buildGameOverScreen();
    }

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(
              'Sound Match (${currentQuestionIndex + 1}/${allSoundMatchAnimals.length})',
            ),
            backgroundColor: Colors.teal,
            centerTitle: true,
          ),
          body: Container(
            color: Colors.teal.withOpacity(0.05),
            child: Column(
              children: [
                const SizedBox(height: 30),

                // --- Audio Playback Section ---
                Text(
                  "What animal makes this sound?",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Spacer(),

                GestureDetector(
                  onTap: isPlaying ? null : _playSound,
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isPlaying
                          ? Colors.orange.shade100
                          : Colors.teal.shade100,
                      border: Border.all(
                        color: isPlaying ? Colors.orange : Colors.teal,
                        width: 5,
                      ),
                    ),
                    child: Icon(
                      isPlaying
                          ? Icons.graphic_eq_rounded
                          : Icons.volume_up_rounded,
                      size: 100,
                      color: isPlaying ? Colors.orange : Colors.teal,
                    ),
                  ),
                ),

                const Spacer(),

                // --- Options Grid ---
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          childAspectRatio: 1.3,
                        ),
                    itemCount: _options.length,
                    itemBuilder: (context, index) {
                      final animal = _options[index];
                      return _buildAnimalCard(animal);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        if (showRewardAnimation) const Center(child: RewardAnimationWidget()),
      ],
    );
  }

  Widget _buildAnimalCard(Animal animal) {
    bool isSelected = _selectedAnswer == animal;
    Color cardColor = Colors.white;
    Color borderColor = Colors.grey.shade300;

    if (isSelected) {
      cardColor = _isAnswerCorrect ? Colors.green.shade50 : Colors.red.shade50;
      borderColor = _isAnswerCorrect ? Colors.green : Colors.red;
    }

    return GestureDetector(
      onTap: () => _handleAnswerTap(animal),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: isSelected ? 4 : 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              animal.imagePath,
              height: 60,
              errorBuilder: (c, e, s) => const Icon(Icons.pets, size: 40),
            ),
            const SizedBox(height: 8),
            Text(
              animal.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("🎉", style: TextStyle(fontSize: 80)),
            const Text(
              "Great Job!",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Text("You matched all the sounds!"),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("Back to Library"),
            ),
          ],
        ),
      ),
    );
  }
}
