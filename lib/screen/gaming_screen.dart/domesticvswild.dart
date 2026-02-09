// lib/screen/animal_game_screen.dart

import 'package:audioplayers/audioplayers.dart';
import 'package:curiokids/screen/reward_animation_widget.dart';
import 'package:flutter/material.dart';
import 'package:curiokids/model/animal_model.dart'; // Import the data model

final List<Animal> allAnimalsForGame = getClassificationAnimals();

// --- Main Game Widget ---
class DomesticVsWild extends StatefulWidget {
  const DomesticVsWild({super.key});

  @override
  State<DomesticVsWild> createState() => _DomesticVsWildState();
}

class _DomesticVsWildState extends State<DomesticVsWild> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<Animal> domesticAnimalsInBarn = [];
  final List<Animal> wildAnimalsInJungle = [];
  // Initialize the draggable list using the data loaded above
  List<Animal> draggableAnimals = List.from(allAnimalsForGame);

  AnimalType? activeDragTarget;
  bool showRewardAnimation = false; // State for reward animation

  void _handleDrop(Animal animal, AnimalType targetType) {
    setState(() {
      if (animal.type == targetType) {
        // Correct Drop Logic
        if (targetType == AnimalType.domestic) {
          domesticAnimalsInBarn.add(animal);
        } else {
          wildAnimalsInJungle.add(animal);
        }

        draggableAnimals.removeWhere((a) => a.name == animal.name);
        activeDragTarget = null;

        // Trigger Reward Animation
        _audioPlayer.play(AssetSource('sounds/correct.mp3'));
        showRewardAnimation = true;
        Future.delayed(const Duration(milliseconds: 1500), () {
          setState(() {
            showRewardAnimation = false; // Hide animation after 1.5 seconds
          });
        });
      } else {
        // Incorrect Drop Logic
        activeDragTarget = null;
        // TODO: Implement a gentle shake or error sound here
        print('Wrong! Try again.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Use Stack to layer the animation on top of the main UI
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.lightBlue.shade50,
          appBar: AppBar(
            title: const Text('Sort the Animals!'),
            centerTitle: true,
            backgroundColor: Colors.lightBlue.shade50,
            elevation: 0,
          ),
          body: Column(
            children: [
              // Draggable Items Area
              Expanded(
                flex: 2,
                child: Center(
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    children: draggableAnimals.map((animal) {
                      return Draggable<Animal>(
                        data: animal,
                        feedback: AnimalCard(animal: animal, size: 60),
                        childWhenDragging: Opacity(
                          opacity: 0.2,
                          child: AnimalCard(animal: animal, size: 80),
                        ),
                        child: AnimalCard(animal: animal, size: 80),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // Drag Targets Area
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    // Domestic Animals Target
                    Expanded(
                      child: AnimalTarget(
                        title: 'Domestic Animals (Barn)',
                        color: Colors.lightGreen.shade200,
                        animalType: AnimalType.domestic,
                        activeDragTarget: activeDragTarget,
                        onAccept: (animal) =>
                            _handleDrop(animal, AnimalType.domestic),
                        onHover: (isHovering) {
                          setState(() {
                            activeDragTarget = isHovering
                                ? AnimalType.domestic
                                : null;
                          });
                        },
                        sortedAnimals: domesticAnimalsInBarn,
                        imagePath: 'assets/images/animals/domestic_animals.png',
                      ),
                    ),

                    // Wild Animals Target
                    Expanded(
                      child: AnimalTarget(
                        title: 'Wild Animals (Jungle)',
                        color: Colors.orange.shade200,
                        animalType: AnimalType.wild,
                        activeDragTarget: activeDragTarget,
                        onAccept: (animal) =>
                            _handleDrop(animal, AnimalType.wild),
                        onHover: (isHovering) {
                          setState(() {
                            activeDragTarget = isHovering
                                ? AnimalType.wild
                                : null;
                          });
                        },
                        sortedAnimals: wildAnimalsInJungle,
                        imagePath: 'assets/images/animals/wild_animals.png',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Reward Animation Layer (Conditional)
        if (showRewardAnimation) const Center(child: RewardAnimationWidget()),
      ],
    );
  }
}

// --- Reusable Widget for the Draggable Animal Card ---
class AnimalCard extends StatelessWidget {
  final Animal animal;
  final double size;

  const AnimalCard({required this.animal, this.size = 80, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Image.asset(
          // Use Image.asset for actual images
          animal.imagePath,
          height: size * 0.7,
          fit: BoxFit.contain,
          // Fallback to text if image fails (using placeholder image path for now)
          errorBuilder: (context, error, stackTrace) {
            return Text(
              animal.name[0], // Use first letter as a fallback
              style: TextStyle(fontSize: size * 0.5, color: Colors.red),
            );
          },
        ),
      ),
    );
  }
}

// --- Reusable Widget for the Drag Target (Habitat) ---
class AnimalTarget extends StatelessWidget {
  final String title;
  final Color color;
  final AnimalType animalType;
  final AnimalType? activeDragTarget;
  final Function(Animal) onAccept;
  final Function(bool) onHover;
  final List<Animal> sortedAnimals;
  final String imagePath;
  const AnimalTarget({
    required this.title,
    required this.color,
    required this.animalType,
    required this.activeDragTarget,
    required this.onAccept,
    required this.onHover,
    required this.sortedAnimals,
    required this.imagePath,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool shouldGlow = activeDragTarget == animalType;

    return DragTarget<Animal>(
      onWillAcceptWithDetails: (details) {
        onHover(true);
        return true;
      },
      onAcceptWithDetails: (details) {
        onAccept(details.data);
        onHover(false);
      },
      onLeave: (data) => onHover(false),

      builder: (context, candidateData, rejectedData) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            // color: color,
            image: DecorationImage(
              image: AssetImage(imagePath),
              fit: BoxFit.contain,
            ),
            // borderRadius: BorderRadius.circular(20),
            // // The GLOW effect
            // boxShadow: shouldGlow
            //     ? [
            //         BoxShadow(
            //           color: Colors.yellow.withOpacity(0.8),
            //           blurRadius: 20,
            //           spreadRadius: 5,
            //         ),
            //       ]
            //     : [],
            // border: Border.all(
            //   color: shouldGlow ? Colors.yellow.shade700 : color,
            //   width: 3,
            // ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Image.asset(imagePath),
              // Text(
              //   title,
              //   textAlign: TextAlign.center,
              //   style: const TextStyle(
              //     fontSize: 18,
              //     fontWeight: FontWeight.bold,
              //     color: Colors.black87,
              //   ),
              // ),
              // const SizedBox(height: 10),
              // Display sorted animals as images
              // Wrap(
              //   spacing: 4,
              //   runSpacing: 4,
              //   children: sortedAnimals.map((animal) {
              //     return Padding(
              //       padding: const EdgeInsets.all(2.0),
              //       child: Image.asset(animal.imagePath, height: 30, width: 30),
              //     );
              //   }).toList(),
              // ),
            ],
          ),
        );
      },
    );
  }
}
