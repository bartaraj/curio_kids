// lib/model/animal_data.dart

import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum AnimalType { domestic, wild }

// The Animal Class (Your structure with classification and spelling getters)
class Animal {
  final String name;
  final String imagePath;
  final AnimalType type;
  final String? soundPath;
  bool isDraggedAway;

  List<String> get correctLetters => name.toUpperCase().split('');

  List<String> get draggableLetters {
    final letters = List<String>.from(correctLetters);
    // Add 3-4 random distractor letters
    final distractorPool = 'AEIOUSTR';
    final random = Random();

    for (int i = 0; i < 3; i++) {
      letters.add(distractorPool[random.nextInt(distractorPool.length)]);
    }

    letters.shuffle(); // Scramble the entire list for the spelling game
    return letters;
  }

  Animal({
    required this.name,
    required this.imagePath,
    required this.type,
    this.soundPath = null,
    this.isDraggedAway = false,
  });
}

// --- THE SINGLE SOURCE OF TRUTH (Data List) ---
final List<Animal> allAnimals = [
  // IMPORTANT: Ensure your assets/images/ files (e.g., dog.jpg, lion.png) exist in your project!
  Animal(
    name: 'DOG',
    imagePath: 'assets/images/dog.jpg',
    type: AnimalType.domestic,
    soundPath: 'sounds/dog_bark.mp3',
  ),
  Animal(
    name: 'LION',
    imagePath: 'assets/images/lion.png',
    type: AnimalType.wild,
    soundPath: 'sounds/lion.mp3',
  ),
  Animal(
    name: 'COW',
    imagePath: 'assets/images/cow.png',
    type: AnimalType.domestic,
    soundPath: 'sounds/cow.mp3',
  ),
  Animal(
    name: 'ELEPHANT',
    imagePath: 'assets/images/elephant.png',
    type: AnimalType.wild,
    soundPath: 'sounds/elephant.mp3',
  ),
  Animal(
    name: 'CAT',
    imagePath: 'assets/images/cat.png',
    type: AnimalType.domestic,
    soundPath: 'sounds/cat.mp3',
  ),
  Animal(
    name: 'FISH',
    imagePath: 'assets/images/fish.png',
    type: AnimalType.domestic,
  ),
  Animal(
    name: 'PIG',
    imagePath: 'assets/images/pig.png',
    type: AnimalType.domestic,
    soundPath: 'sounds/pig.mp3',
  ),
  Animal(
    name: 'RABBIT',
    imagePath: 'assets/images/rabbit.png',
    type: AnimalType.domestic,
  ),
  Animal(
    name: 'PANDA',
    imagePath: 'assets/images/panda.png',
    type: AnimalType.wild,
  ),
  Animal(
    name: 'ZEBRA',
    imagePath: 'assets/images/zebra.png',
    type: AnimalType.wild,
  ),
  Animal(
    name: 'GIRAFFE',
    imagePath: 'assets/images/giraffe.png',
    type: AnimalType.wild,
  ),
  Animal(
    name: 'MONKEY',
    imagePath: 'assets/images/monkey.png',
    type: AnimalType.wild,
  ),
  Animal(
    name: 'FOX',
    imagePath: 'assets/images/fox.png',
    type: AnimalType.wild,
  ),
  // Animal(
  //   name: 'ZEBRA',
  //   imagePath: 'assets/images/zebra.png',
  //   type: AnimalType.wild,
  //   soundPath: 'assets/sounds/dog_bark.mp3',
  // ),
];

// --- Helper Functions to get data for specific games ---

// For the Classification Game

List<Animal> animalData() {
  return allAnimals;
}

List<Animal> getClassificationAnimals() {
  // Returns the entire list as all animals are used for classification
  // Create a modifiable copy and shuffle it
  final shuffledAnimals = List<Animal>.from(allAnimals)..shuffle();

  // Return the first 5 from the shuffled list
  return shuffledAnimals.take(8).toList();
}

// For the Spelling Game
List<Animal> getSpellingWords() {
  // Create a modifiable copy and shuffle it
  final shuffledAnimals = List<Animal>.from(allAnimals)..shuffle();

  // Return the first 5 from the shuffled list
  return shuffledAnimals.take(5).toList();
}

List<Animal> getSoundMatchAnimals() {
  return allAnimals
      .where(
        (animal) => animal.soundPath != null && animal.soundPath!.isNotEmpty,
      )
      .toList();
}

List<String> getMatchingContentPaths() {
  // Create a shuffled, modifiable copy of the Animal objects
  final shuffledAnimals = List<Animal>.from(allAnimals)..shuffle();

  // 2. Take the first 8 random animals.
  final selectedAnimals = shuffledAnimals.take(8).toList();

  // 3. Transform the List<Animal> into a List<String>
  //    containing only the 'contentPath' property.
  final List<String> contentPaths = selectedAnimals
      .map((animal) => animal.imagePath) // Select the specific property
      .toList();

  return contentPaths;
}

List<String> getAnimalNames() {
  // Create a shuffled, modifiable copy of the Animal objects
  final shuffledAnimals = List<Animal>.from(allAnimals)..shuffle();

  // 2. Take the first 8 random animals.
  final selectedAnimals = shuffledAnimals.take(8).toList();

  // 3. Transform the List<Animal> into a List<String>
  //    containing only the 'contentPath' property.
  final List<String> animalNames = selectedAnimals
      .map((animal) => animal.name) // Select the specific property
      .toList();

  return animalNames;
}

void playAnimalSound(String soundpath) {
  AudioPlayer().play(AssetSource(soundpath));
}

void speakName(String name) {
  FlutterTts().speak(name);
}
