import 'package:audioplayers/audioplayers.dart';
import 'package:curiokids/model/food_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

final List<FoodItem> foodOptions = getfoods();

class CharacterFeedingScreen extends StatefulWidget {
  const CharacterFeedingScreen({super.key});

  @override
  State<CharacterFeedingScreen> createState() => _CharacterFeedingScreenState();
}

class _CharacterFeedingScreenState extends State<CharacterFeedingScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  static const double _foodSize = 90;

  int _level = 1;
  int _stars = 0;
  int _targetStars = 3;

  late List<FoodItem> _availableFoods;

  String _characterResponse = 'Feed me healthy food 🍎';
  Color _responseColor = Colors.black;

  final GlobalKey _mouthKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _availableFoods = List.from(foodOptions);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  // ================= GAME LOGIC =================

  void _handleFoodInteraction(FoodItem food, Offset globalOffset) {
    final box = _mouthKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    final local = box.globalToLocal(globalOffset);
    final mouthRect = Rect.fromLTWH(0, 0, box.size.width, box.size.height);

    if (!mouthRect.contains(local)) return;

    setState(() {
      _availableFoods.remove(food);
    });

    if (food.isHealthy) {
      HapticFeedback.lightImpact();
      _audioPlayer.play(AssetSource('sounds/yummy.mp3'));

      setState(() {
        _stars++;
        _characterResponse = 'Yummy! Great choice 👍';
        _responseColor = Colors.green.shade700;
      });

      _checkLevelComplete();
    } else {
      HapticFeedback.mediumImpact();
      _audioPlayer.play(AssetSource('sounds/nono.mp3'));

      setState(() {
        _characterResponse = 'Oops! That food is unhealthy ❌';
        _responseColor = Colors.red.shade700;
      });
    }
  }

  void _checkLevelComplete() {
    if (_stars >= _targetStars) {
      Future.delayed(const Duration(milliseconds: 300), () {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('🎉 Level Complete!'),
            content: const Text(
              'Great job choosing healthy food!',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _nextLevel();
                },
                child: const Text(
                  'Next Level ➡️',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        );
      });
    }
  }

  void _nextLevel() {
    setState(() {
      _level++;
      _stars = 0;
      _targetStars += 2;
      _availableFoods = List.from(foodOptions);
      _characterResponse = 'Level $_level! Feed healthy food 💪';
      _responseColor = Colors.black;
    });
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final trayHeight = size.height * 0.32;

    return Scaffold(
      body: Stack(
        children: [
          /// BACKGROUND
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/backgrounds/feeding_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          /// TOP BAR
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  backgroundColor: Colors.blue.shade100,
                  label: Text(
                    'Level $_level',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  backgroundColor: Colors.yellow.shade200,
                  label: Text(
                    '⭐ $_stars / $_targetStars',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// CHARACTER AREA
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: trayHeight,
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 110),

                  /// SPEECH BUBBLE
                  Container(
                    width: size.width * 0.7,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _responseColor == Colors.green.shade700
                            ? [Colors.green.shade200, Colors.green.shade50]
                            : _responseColor == Colors.red.shade700
                            ? [Colors.red.shade200, Colors.red.shade50]
                            : [Colors.white, Colors.white],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _responseColor, width: 3),
                    ),
                    child: Text(
                      _characterResponse,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: _responseColor,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// CHARACTER IMAGE
                  Expanded(
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Image.asset(
                          _responseColor == Colors.green.shade700
                              ? 'assets/images/character_happy.png'
                              : _responseColor == Colors.red.shade700
                              ? 'assets/images/character_sad.png'
                              : 'assets/images/character_normal.png',
                          key: _mouthKey,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// FOOD TRAY
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: trayHeight,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 10),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 50,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 10),

                  /// FOOD LIST
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: _availableFoods.map((food) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Draggable<FoodItem>(
                              data: food,
                              feedback: FoodImageWidget(
                                food: food,
                                size: _foodSize,
                                isDragging: true,
                              ),
                              childWhenDragging: SizedBox(
                                width: _foodSize,
                                height: _foodSize,
                              ),
                              child: FoodImageWidget(
                                food: food,
                                size: _foodSize,
                                isDragging: false,
                              ),
                              onDragEnd: (details) {
                                _handleFoodInteraction(food, details.offset);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// FOOD IMAGE
class FoodImageWidget extends StatelessWidget {
  final FoodItem food;
  final bool isDragging;
  final double size;

  const FoodImageWidget({
    super.key,
    required this.food,
    required this.isDragging,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: isDragging ? 0.1 : 0,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDragging ? 0.4 : 0.2),
              blurRadius: isDragging ? 10 : 5,
            ),
          ],
        ),
        child: Image.asset(food.imagePath),
      ),
    );
  }
}
