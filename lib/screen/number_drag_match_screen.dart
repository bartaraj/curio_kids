// // lib/screen/number_drag_match_screen.dart

// import 'package:curiokids/model/animal_model.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'dart:math';

// // =======================================================
// // NOTE: HELPER FUNCTION FOR IMAGE ASSETS
// // Mock implementation to provide a list of asset paths.
// // Ensure 'assets/lion.png' (or another image) is available.
// // =======================================================

// // --- Data Model for the Quiz Question ---
// // Retaining this simple data structure for the new quiz format
// class QuizQuestion {
//   final String itemPath; // The image asset path (e.g., 'assets/lion.png')
//   final int correctCount; // The number of items to display
//   final List<int> optionNumbers; // The 4 options (including the correct one)

//   QuizQuestion({
//     required this.itemPath,
//     required this.correctCount,
//     required this.optionNumbers,
//   });
// }

// // =======================================================
// // CLASS NAME REMAINS UNCHANGED: NumberDragMatchScreen
// // =======================================================
// class NumberDragMatchScreen extends StatefulWidget {
//   const NumberDragMatchScreen({super.key});

//   @override
//   // State name also remains unchanged
//   State<NumberDragMatchScreen> createState() => _NumberDragMatchScreenState();
// }

// class _NumberDragMatchScreenState extends State<NumberDragMatchScreen> {
//   final List<String> _iconPaths = getMatchingContentPaths();
//   QuizQuestion? _currentQuestion;
//   int _currentLevel = 2; // Start at Level 2 as shown in the image
//   int? _selectedAnswer;
//   bool _isAnswered = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadNewQuestion();
//   }

//   // --- Game Logic (Quiz) ---

//   void _loadNewQuestion() {
//     final random = Random();

//     // 1. Determine the count (1 to 5 for early levels)
//     int maxCount = min(10, _currentLevel + 2);
//     final correctCount = random.nextInt(maxCount) + 1;

//     // 2. Select the item image
//     final itemPath =
//         _iconPaths[0]; // Always using the first path ('assets/lion.png')

//     // 3. Generate 3 unique incorrect options
//     Set<int> options = {correctCount};
//     while (options.length < 4) {
//       // Options within 1-9, excluding the correct count
//       int potentialOption = random.nextInt(9) + 1;
//       if (potentialOption != correctCount) {
//         options.add(potentialOption);
//       }
//     }

//     // 4. Create and shuffle the options
//     final optionNumbers = options.toList()..shuffle(random);

//     setState(() {
//       _currentQuestion = QuizQuestion(
//         itemPath: itemPath,
//         correctCount: correctCount,
//         optionNumbers: optionNumbers,
//       );
//       _selectedAnswer = null;
//       _isAnswered = false;
//     });
//   }

//   void _handleAnswer(int selectedNumber) {
//     if (_isAnswered) return;

//     setState(() {
//       _selectedAnswer = selectedNumber;
//       _isAnswered = true;
//     });

//     final isCorrect = selectedNumber == _currentQuestion!.correctCount;

//     if (isCorrect) {
//       HapticFeedback.lightImpact();
//       Future.delayed(const Duration(milliseconds: 1000), () {
//         _currentLevel++;
//         _loadNewQuestion();
//       });
//     } else {
//       HapticFeedback.heavyImpact();
//       Future.delayed(const Duration(milliseconds: 1500), () {
//         // Allow user to try again
//         setState(() {
//           _isAnswered = false;
//           _selectedAnswer = null;
//         });
//       });
//     }
//   }

//   // --- UI Builders ---

//   // Build the main display of the items to be counted
//   Widget _buildItemDisplay(QuizQuestion question) {
//     final List<Widget> items = List.generate(
//       question.correctCount,
//       (index) => Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: Image.asset(
//           question.itemPath,
//           height: 100, // Large size for the main visual element
//         ),
//       ),
//     );

//     // Specifically handle the 3-item layout from the image (V-shape)
//     if (question.correctCount == 3) {
//       return Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: items.take(2).toList(),
//           ),
//           items.skip(2).first,
//         ],
//       );
//     }

//     // Default: Wrap all items
//     return Wrap(alignment: WrapAlignment.center, children: items);
//   }

//   // Build the colorful multiple-choice buttons (The core aesthetic change)
//   Widget _buildOptionButton(int number) {
//     // Map colors specifically to the numbers 1, 2, 3, 4 as seen in the image
//     final colorMap = {
//       4: const Color(0xFF7B1FA2), // Deep Purple
//       3: const Color(0xFFE65100), // Deep Orange/Brown
//       2: const Color(0xFF388E3C), // Deep Green
//       1: const Color(0xFFFBC02D), // Deep Yellow
//     };

//     Color baseColor = colorMap[number] ?? Colors.blue.shade600;

//     final isCorrect = number == _currentQuestion!.correctCount;
//     final isSelected = number == _selectedAnswer;

//     Color backgroundColor = baseColor;
//     Color shadowColor = baseColor;
//     Color numberColor = Colors.white;

//     if (_isAnswered) {
//       if (isCorrect) {
//         // Highlight correct answer in green
//         backgroundColor = Colors.green.shade600;
//         shadowColor = Colors.green.shade800;
//       } else if (isSelected && !isCorrect) {
//         // Highlight incorrect selected answer in red
//         backgroundColor = Colors.red.shade600;
//         shadowColor = Colors.red.shade800;
//       } else {
//         // Dim incorrect, unselected answers slightly
//         backgroundColor = baseColor.withOpacity(0.8);
//         shadowColor = baseColor.withOpacity(0.9);
//       }
//     }

//     return GestureDetector(
//       onTap: _isAnswered ? null : () => _handleAnswer(number),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         width: 80,
//         height: 80,
//         margin: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: backgroundColor,
//           borderRadius: BorderRadius.circular(25), // Highly rounded corners
//           boxShadow: [
//             BoxShadow(
//               color: shadowColor,
//               offset: const Offset(0, 10), // Lifted shadow effect
//               blurRadius: 0,
//             ),
//           ],
//         ),
//         child: Center(
//           child: Text(
//             number.toString(),
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 40,
//               fontWeight: FontWeight.w900,
//               height: 1.0, // Ensure perfect centering
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_currentQuestion == null) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     return Scaffold(
//       body: Container(
//         // Background color matching the image style
//         decoration: const BoxDecoration(
//           color: Color(0xFFFFF7F7), // Very light background
//         ),
//         child: Column(
//           children: [
//             // Custom AppBar Area
//             Padding(
//               padding: const EdgeInsets.only(top: 40.0, left: 16, right: 16),
//               child: Row(
//                 children: [
//                   // Back button
//                   IconButton(
//                     icon: const Icon(
//                       Icons.arrow_back_ios,
//                       color: Color(0xFFB71C1C),
//                     ),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                   const Spacer(),
//                   // Level text
//                   Text(
//                     'Level $_currentLevel',
//                     style: const TextStyle(
//                       color: Color(0xFFB71C1C),
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const Spacer(flex: 2),
//                 ],
//               ),
//             ),

//             // Question Text
//             Padding(
//               padding: const EdgeInsets.only(top: 40.0, bottom: 30),
//               child: Text(
//                 'Count the lion?', // Fixed text matching the image
//                 style: TextStyle(
//                   fontSize: 30,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.blueGrey.shade800,
//                 ),
//               ),
//             ),

//             // Items to Count
//             // NOTE: The itemPath refers to 'assets/lion.png'
//             _buildItemDisplay(_currentQuestion!),

//             const Spacer(),

//             // Option Buttons Grid
//             SizedBox(
//               height: 330, // Fixed height to prevent overflow on small screens
//               child: Wrap(
//                 alignment: WrapAlignment.center,
//                 runAlignment: WrapAlignment.center,
//                 children: _currentQuestion!.optionNumbers
//                     .map(_buildOptionButton)
//                     .toList(),
//               ),
//             ),

//             const Spacer(),

//             // Next Button Area (Decorative Red Bar)
//             Container(
//               height: 80,
//               width: double.infinity,
//               decoration: const BoxDecoration(
//                 color: Color(0xFFB71C1C), // Deep red color
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(25),
//                   topRight: Radius.circular(25),
//                 ),
//               ),
//               child: Center(
//                 child: Text(
//                   _isAnswered ? 'Next' : 'Next',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
