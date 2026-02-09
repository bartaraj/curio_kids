import 'package:flutter/material.dart';
// Import your animal data file
import 'package:curiokids/model/animal_model.dart';

class LearnAnimalScreen extends StatefulWidget {
  const LearnAnimalScreen({super.key});

  @override
  State<LearnAnimalScreen> createState() => _LearnAnimalScreenState();
}

class _LearnAnimalScreenState extends State<LearnAnimalScreen> {
  // Use a PageController to manage the swipe/carousel
  void initState() {
    animals = animalData();
    super.initState();
  }

  late final List<Animal> animals;

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.yellow[50], // Light, friendly background
      appBar: AppBar(
        title: const Text(
          '🦁 Explore Animals',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.lightGreen,
      ),
      body: Column(
        children: [
          // 1. The main carousel area (takes up most vertical space)
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: animals.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
                // In a real app, this is where you would trigger the TTS/Audio:
                // playAnimalName(widget.animals[index].name);
                // playAnimalSound(widget.animals[index].sound);
              },
              itemBuilder: (context, index) {
                final animal = animals[index];
                return _buildAnimalCard(animal, screenSize);
              },
            ),
          ),

          // 2. Navigation dots and current animal name
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              children: [
                // Animal Name Display
                Text(
                  animals[_currentPage].name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.deepOrange,
                  ),
                ),
                const SizedBox(height: 10),
                // Dots Indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(animals.length, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4.0),
                      width: 10.0,
                      height: 10.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentPage == index
                            ? Colors.lightGreen[800]
                            : Colors.lightGreen[200],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimalCard(Animal animal, Size screenSize) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // BIG Visual of the Animal
        GestureDetector(
          onTap: () => speakName(animal.name),
          child: Container(
            width: screenSize.width * 0.8,
            height: screenSize.width * 0.6,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.lightGreen, width: 8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Image.asset(animal.imagePath, width: screenSize.width * 0.5),
          ),
        ),
        const SizedBox(height: 30),
        // Sound and Fact Button
        ElevatedButton.icon(
          onPressed: () async {
            // In a real app, this triggers the sound!
            // playAnimalSound(animal.sound);
            speakName(animal.name);
            Future.delayed(Duration(seconds: 4));
            playAnimalSound(animal.soundPath!);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'The ${animal.name} says ${animal.soundPath}!',
                  style: TextStyle(fontSize: 20),
                ),
                duration: const Duration(milliseconds: 1500),
                backgroundColor: Colors.blueAccent,
              ),
            );
          },
          icon: const Icon(Icons.volume_up, size: 30),
          label: Text(
            'Hear the ${animal.name.toUpperCase()}!',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ],
    );
  }
}
