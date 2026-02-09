// // lib/explore_screen.dart
// import 'package:curiokids/model/animal_model.dart';
// import 'package:flutter/material.dart';
// // NOTE: For real TTS, you must install flutter_tts in pubspec.yaml
// // import 'package:flutter_tts/flutter_tts.dart';
// import 'package:curiokids/model/number_data.dart';
// import 'dart:math';

// enum AppScreen { explore, game }

// class NumberMainAppWrapper extends StatefulWidget {
//   const NumberMainAppWrapper({super.key});

//   @override
//   State<NumberMainAppWrapper> createState() => _NumberMainAppWrapperState();
// }

// class _NumberMainAppWrapperState extends State<NumberMainAppWrapper> {
//   AppScreen _currentScreen = AppScreen.explore;

//   void _startGame() {
//     setState(() => _currentScreen = AppScreen.game);
//   }

//   void _goExplore() {
//     setState(() => _currentScreen = AppScreen.explore);
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_currentScreen == AppScreen.explore) {
//       return NumberExploreScreen(numbers: allNumbers, onStartGame: _startGame);
//     } else {
//       return CountMatchGame(onGoExplore: _goExplore);
//     }
//   }
// }
// // lib/explore_screen.dart

// class NumberExploreScreen extends StatefulWidget {
//   final List<Number> numbers;
//   final VoidCallback onStartGame;

//   const NumberExploreScreen({
//     super.key,
//     required this.numbers,
//     required this.onStartGame,
//   });

//   @override
//   State<NumberExploreScreen> createState() => _NumberExploreScreenState();
// }

// class _NumberExploreScreenState extends State<NumberExploreScreen> {
//   final PageController _pageController = PageController();
//   int _currentPage = 0;
//   bool _isCounting = false;

//   // Key list to control the stars on the current page
//   late List<GlobalKey<_AnimatedStarState>> _starKeys;

//   // Timing to match your TTS speed
//   final Duration _countDuration = const Duration(milliseconds: 600);

//   @override
//   void initState() {
//     super.initState();
//     _initializeKeys();
//   }

//   void _initializeKeys() {
//     _starKeys = List.generate(
//       widget.numbers[_currentPage].value,
//       (index) => GlobalKey<_AnimatedStarState>(),
//     );
//   }

//   // This is the core function that counts 1, 2, 3...
//   void _startAutoCount() async {
//     if (_isCounting) return;
//     setState(() => _isCounting = true);

//     for (int i = 0; i < widget.numbers[_currentPage].value; i++) {
//       // 1. Trigger the Scale Animation
//       _starKeys[i].currentState?.triggerAnimation();

//       // 2. TTS would speak the specific number here
//       // flutterTts.speak((i + 1).toString());
//       print("TTS: ${i + 1}");
//       speakName("${i + 1}");

//       // 3. Wait before the next star
//       await Future.delayed(_countDuration);
//     }

//     setState(() => _isCounting = false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final number = widget.numbers[_currentPage];

//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text(
//           '✨ Learn the Numbers',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: Colors.indigo,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.play_circle_filled, size: 30),
//             onPressed: widget.onStartGame,
//             tooltip: 'Start Counting Game',
//           ),
//           const SizedBox(width: 10),
//         ],
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: PageView.builder(
//               controller: _pageController,
//               itemCount: widget.numbers.length,
//               onPageChanged: (index) {
//                 setState(() {
//                   _currentPage = index;
//                   _initializeKeys(); // Reset keys for the new quantity
//                 });
//                 // Auto-count when the child swipes to a new number
//                 Future.delayed(
//                   const Duration(milliseconds: 300),
//                   _startAutoCount,
//                 );
//               },
//               itemBuilder: (context, index) {
//                 return _buildNumberPage(widget.numbers[index]);
//               },
//             ),
//           ),

//           // Navigation / Start Game Button
//           Padding(
//             padding: const EdgeInsets.all(20.0),
//             child: ElevatedButton(
//               onPressed: widget.onStartGame,
//               child: const Text("Ready to Play?"),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNumberPage(Number number) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           number.value.toString(),
//           style: TextStyle(
//             fontSize: 120,
//             fontWeight: FontWeight.bold,
//             color: number.color,
//           ),
//         ),
//         const SizedBox(height: 40),

//         // This is the animated grid of stars
//         Wrap(
//           spacing: 15,
//           runSpacing: 15,
//           alignment: WrapAlignment.center,
//           children: List.generate(number.value, (index) {
//             return AnimatedStar(
//               key: _starKeys[index], // Assign the key here
//               color: number.color,
//               icon: number.visualIcon,
//             );
//           }),
//         ),

//         const SizedBox(height: 50),
//         ElevatedButton.icon(
//           onPressed: _isCounting ? null : _startAutoCount,
//           icon: const Icon(Icons.play_arrow),
//           label: const Text("Count Again"),
//         ),
//       ],
//     );
//   }
// }

// class AnimatedStar extends StatefulWidget {
//   final Color color;
//   final IconData icon;

//   // Use a unique Key to control the animation from the parent
//   const AnimatedStar({super.key, required this.color, required this.icon});

//   @override
//   State<AnimatedStar> createState() => _AnimatedStarState();
// }

// class _AnimatedStarState extends State<AnimatedStar>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _scaleAnimation;

//   @override
//   void initState() {
//     super.initState();
//     // Duration matches the visual part of the count cycle (e.g., 400ms)
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );

//     // Animation curve: 1.0 -> 1.3 (scale up) -> 1.0 (scale down)
//     _scaleAnimation = TweenSequence<double>([
//       TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
//       TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
//     ]).animate(_controller);
//   }

//   // Public method to be called from the game screen logic
//   void triggerAnimation() {
//     _controller.forward(from: 0.0);
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ScaleTransition(
//       scale: _scaleAnimation,
//       child: Icon(widget.icon, size: 50, color: widget.color),
//     );
//   }
// }

// class CountMatchGame extends StatefulWidget {
//   final VoidCallback onGoExplore;

//   const CountMatchGame({super.key, required this.onGoExplore});

//   @override
//   State<CountMatchGame> createState() => _CountMatchGameState();
// }

// class _CountMatchGameState extends State<CountMatchGame> {
//   late int _targetCount;
//   late List<Number> _options;
//   String _message = 'How many items do you see?';
//   Color _messageColor = Colors.blue;
//   int _score = 0;
//   final int _numberOfOptions = 4;

//   late List<GlobalKey<_AnimatedStarState>> _starKeys;
//   final Duration _ttsWaitDuration = const Duration(
//     milliseconds: 600,
//   ); // Time to wait for TTS + animation
//   bool _isCounting = false;

//   // Conceptual list for TTS:
//   final List<String> _numberNames = [
//     'One',
//     'Two',
//     'Three',
//     'Four',
//     'Five',
//     'Six',
//     'Seven',
//     'Eight',
//     'Nine',
//     'Ten',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _startNewRound();
//   }

//   void _startNewRound() {
//     // 1. Choose a random count (1 to 10)
//     _targetCount = Random().nextInt(10) + 1;
//     final targetNumber = allNumbers.firstWhere((n) => n.value == _targetCount);

//     // 2. Initialize keys for the animated items
//     _starKeys = List.generate(
//       _targetCount,
//       (index) => GlobalKey<_AnimatedStarState>(),
//     );

//     // 3. Select options
//     final List<Number> shuffledNumbers = List.of(allNumbers)..shuffle();
//     _options = shuffledNumbers
//         .where((n) => n.value != _targetCount)
//         .take(_numberOfOptions - 1)
//         .toList();
//     _options.add(targetNumber);
//     _options.shuffle();

//     // 4. Reset prompt
//     _message = 'How many ${targetNumber.name}s do you see?';
//     _messageColor = Colors.indigo;
//     _isCounting = false;
//   }

//   void _startCountingAnimation() async {
//     if (_isCounting) return;
//     _isCounting = true;

//     // Prepare message
//     setState(() {
//       _message = "Listen and Count!";
//       _messageColor = Colors.purple;
//     });

//     await Future.delayed(const Duration(milliseconds: 300));

//     // Loop for sequential TTS and Animation
//     for (int i = 0; i < _targetCount; i++) {
//       final String spokenWord = _numberNames[i];

//       // A. Trigger the visual pulse
//       _starKeys[i].currentState?.triggerAnimation();

//       // B. *** CONCEPTUAL TTS: SPEAK THE NUMBER NAME ***
//       // flutterTts.speak(spokenWord);
//       print('TTS triggered for: $spokenWord'); // Console log for confirmation

//       // C. Wait for TTS and animation to complete
//       await Future.delayed(_ttsWaitDuration);
//     }

//     // Counting finished
//     setState(() {
//       _isCounting = false;
//       _message = 'Which number matches the count?';
//       _messageColor = Colors.blue;
//     });
//   }

//   void _checkAnswer(int selectedValue) {
//     if (_isCounting) return;

//     if (selectedValue == _targetCount) {
//       setState(() {
//         _message = '🎉 Correct! That is $_targetCount!';
//         _messageColor = Colors.green;
//         _score++;
//       });
//       Future.delayed(const Duration(seconds: 2), () {
//         setState(() => _startNewRound());
//       });
//     } else {
//       setState(() {
//         _message = 'Try counting them again!';
//         _messageColor = Colors.red;
//       });
//       Future.delayed(
//         const Duration(milliseconds: 500),
//         () => _startCountingAnimation(),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final targetNumber = allNumbers.firstWhere((n) => n.value == _targetCount);

//     return Scaffold(
//       backgroundColor: Colors.pink[50],
//       appBar: AppBar(
//         title: const Text('Count and Match!'),
//         backgroundColor: Colors.redAccent,
//         foregroundColor: Colors.white,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: widget.onGoExplore,
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             children: [
//               Text(
//                 'Score: $_score',
//                 style: const TextStyle(fontSize: 24, color: Colors.blueGrey),
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 _message,
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: _messageColor,
//                 ),
//               ),
//               const SizedBox(height: 30),

//               // Counting Visual Area
//               Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
//                 ),
//                 child: Wrap(
//                   spacing: 15.0,
//                   runSpacing: 15.0,
//                   children: List.generate(_targetCount, (index) {
//                     return AnimatedStar(
//                       key: _starKeys[index],
//                       color: targetNumber.color,
//                       icon: targetNumber.visualIcon,
//                     );
//                   }),
//                 ),
//               ),

//               const SizedBox(height: 20),
//               // Count Button
//               ElevatedButton.icon(
//                 onPressed: _isCounting ? null : _startCountingAnimation,
//                 icon: const Icon(Icons.volume_up, size: 30),
//                 label: Text(
//                   _isCounting ? 'Counting...' : 'Count For Me!',
//                   style: const TextStyle(fontSize: 22),
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.teal,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 15,
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 40),

//               // Answer Options
//               Wrap(
//                 alignment: WrapAlignment.center,
//                 spacing: 15.0,
//                 runSpacing: 15.0,
//                 children: _options.map((number) {
//                   return SizedBox(
//                     width: MediaQuery.of(context).size.width / 2.3,
//                     child: ElevatedButton(
//                       onPressed: _isCounting
//                           ? null
//                           : () => _checkAnswer(number.value),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: number.color.withOpacity(0.8),
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 20),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       child: Text(
//                         number.value.toString(),
//                         style: const TextStyle(
//                           fontSize: 40,
//                           fontWeight: FontWeight.w900,
//                         ),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
