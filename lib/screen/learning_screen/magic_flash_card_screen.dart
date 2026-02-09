// lib/magic_flash_card_screen.dart
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:curiokids/model/alphabet_data.dart';
import 'package:lottie/lottie.dart'; // Ensure this path is correct

class MagicFlashCardScreen extends StatefulWidget {
  const MagicFlashCardScreen({super.key});

  @override
  State<MagicFlashCardScreen> createState() => _MagicFlashCardScreenState();
}

class _MagicFlashCardScreenState extends State<MagicFlashCardScreen> {
  // --- State Variables ---
  final flutterTts = FlutterTts();

  int _currentIndex = 0;
  bool _isRevealed =
      false; // Controls the card state (Front: Letter, Back: Image)
  final AudioPlayer _audioPlayer = AudioPlayer();

  // --- Sound Placeholder ---
  void _playCardSound(String letter, String word) async {
    // 1. Play the letter sound (e.g., "A")
    // await _audioPlayer.play(AssetSource('${letter.toLowerCase()}.mp3'));

    // 2. Play the phrase (e.g., "is for Apple")
    // await _audioPlayer.play(AssetSource('${word.toLowerCase()}.mp3'));
    flutterTts.speak('$letter for $word');
    print('Sound triggered: $letter is for $word');
  }

  void _playLetterSound(String letter) async {
    // 1. Play the letter sound (e.g., "A")
    // await _audioPlayer.play(AssetSource('${letter.toLowerCase()}.mp3'));

    // 2. Play the phrase (e.g., "is for Apple")
    // await _audioPlayer.play(AssetSource('${word.toLowerCase()}.mp3'));
    flutterTts.speak('$letter');
  }

  // --- Interaction Handlers ---

  void _handleCardTap() {
    setState(() {
      _isRevealed = !_isRevealed;
    });

    if (_isRevealed) {
      final currentCard = kFlashCards[_currentIndex];
      _playCardSound(currentCard.letter, currentCard.word);
    }
  }

  void _goToNextCard() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % kFlashCards.length;
      _isRevealed = false; // Reset card to the front (Letter)
    });
  }

  // --- UI Builders ---

  // The content shown when the card is NOT revealed (The Letter)
  Widget _buildCardFront(FlashCardItem card) {
    _playLetterSound(card.letter);
    return Container(
      alignment: Alignment.center,
      color: Colors.white,
      child: Text(
        card.letter,
        style: TextStyle(
          fontSize: 200,
          fontWeight: FontWeight.w900,
          color: card.color,
        ),
      ),
    );
  }

  // The content shown when the card IS revealed (The Image/Word)
  Widget _buildCardBack(FlashCardItem card) {
    return Container(
      // color: card.color.withOpacity(0.1), // Soft background when revealed
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          card.isLottie
              ? Lottie.asset(
                  height: 200,
                  card.imagePath,
                  repeat: true,
                  reverse: true,
                  animate: true,
                )
              : Icon(Icons.image, size: 80, color: card.color),
          // // Placeholder for the image (Ensure assets are configured)
          // Container(
          //   height: 200,
          //   width: 200,
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     borderRadius: BorderRadius.circular(15),
          //     boxShadow: const [
          //       BoxShadow(color: Colors.black26, blurRadius: 8),
          //     ],
          //   ),
          //   child: card.isLottie
          //       ? Lottie.asset(
          //           card.imagePath,
          //           repeat: true,
          //           reverse: true,
          //           animate: true,
          //         )
          //       : Icon(
          //           Icons.image,
          //           size: 80,
          //           color: card.color,
          //         ), // Replace with Image.asset(card.imagePath)
          // ),
          const SizedBox(height: 30),
          Text(
            card.word.toUpperCase(),
            style: TextStyle(
              fontSize: 55,
              fontWeight: FontWeight.bold,
              color: card.color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kFlashCards.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('No flash card data available.')),
      );
    }

    final currentCard = kFlashCards[_currentIndex];
    final nextCard = kFlashCards[(_currentIndex + 1) % kFlashCards.length];

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Magic Flash Cards'),
        backgroundColor: currentCard.color,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // --- 1. The Magic Flash Card ---
            GestureDetector(
              onTap: _handleCardTap,
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  width: 350,
                  height: 450,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: currentCard.color, width: 6),
                  ),
                  // AnimatedSwitcher handles the smooth "magic" transition on tap
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      // Use a ScaleTransition for a simple pop/fade effect
                      return ScaleTransition(scale: animation, child: child);

                      // For a flip effect, you would use:
                      // final rotate = Tween(begin: 1.0, end: 0.0).animate(animation);
                      // return RotationTransition(turns: rotate, child: child);
                    },
                    // Display the front or back based on state
                    child: _isRevealed
                        ? _buildCardBack(currentCard)
                        : _buildCardFront(currentCard),
                  ),
                ),
              ),
            ),

            // --- 2. Navigation Button ---
            ElevatedButton.icon(
              onPressed: _goToNextCard,
              icon: const Icon(Icons.arrow_forward_ios),
              label: Text(
                _isRevealed
                    ? 'NEXT CARD (${nextCard.letter})'
                    : 'Tap Card to Reveal',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: currentCard.color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
