// lib/main.dart

import 'package:curiokids/screen/gaming_screen.dart/alphabet_sequence_game_screen.dart';
import 'package:curiokids/screen/gaming_screen.dart/character_feeding_screen.dart';
import 'package:curiokids/screen/gaming_screen.dart/counting_game.dart';
import 'package:curiokids/screen/gaming_screen.dart/domesticvswild.dart';
import 'package:curiokids/screen/gaming_screen.dart/drag_spelling_game_screen.dart';
import 'package:curiokids/screen/gaming_screen.dart/hangman.dart';
import 'package:curiokids/screen/gaming_screen.dart/memory_match_game_screen.dart';
import 'package:curiokids/screen/gaming_screen.dart/pop_balloon.dart';
import 'package:curiokids/screen/gaming_screen.dart/secret_code.dart';
import 'package:curiokids/screen/gaming_screen.dart/sound_match_game_screen.dart';
import 'package:curiokids/screen/gaming_screen.dart/tic_tac_toe.dart';
import 'package:curiokids/screen/gaming_screen.dart/word_runner_game.dart';
import 'package:curiokids/screen/homepage_screen.dart';
import 'package:curiokids/screen/learning_screen/learn_animal.dart';
import 'package:curiokids/screen/learning_screen/learn_coloring.dart';
import 'package:curiokids/screen/learning_screen/learn_fruits.dart';
import 'package:curiokids/screen/learning_screen/learn_number.dart';
import 'package:curiokids/screen/learning_screen/magic_flash_card_screen.dart';
import 'package:curiokids/screen/learning_screen/png_coloring_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 💡 You need this import

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([]).then((_) {
    // 3. Run the app after the orientation lock is set
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CurioKids',
      theme: ThemeData(
        // Clean default theme setup
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Set the game screen as the home page
      home: HomePageScreen(),
      routes: {
        '/learn number': (context) => const LearnNumberScreen(),
        '/learn alphabet': (context) => MagicFlashCardScreen(),
        '/learn fruit': (context) => LearnFruitScreen(),
        '/learn animal': (context) => LearnAnimalScreen(),
        '/alphabet sequence game': (context) => AlphabetSequenceGameScreen(),
        '/domestic vs wild': (context) => DomesticVsWild(),
        '/memory match': (context) => MemoryMatchGameScreen(),
        '/sound match': (context) => SoundMatchGameScreen(),
        '/word runner': (context) => WordRunnerGame(),
        '/healthy vs unhealthy': (context) => CharacterFeedingScreen(),
        '/spelling game': (context) => DragSpellingGameScreen(),
        '/counting game': (context) => CountingNumberGame(),
        '/learn coloring': (context) => SVGFillScreen(),
        '/tic tac toe': (context) => TicTacToe(),
        '/balloon pop game': (context) => BalloonPopGame(),
        '/master mind': (context) => MastermindGame(),
        '/hangman': (context) => HangmanGame(),
      },
    );
  }
}
