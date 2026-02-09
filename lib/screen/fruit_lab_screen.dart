// import 'dart:math';
// import 'package:curiokids/model/animal_model.dart';
// import 'package:flutter/material.dart';
// import 'package:curiokids/model/fruit_model.dart';

// class FruitLabScreen extends StatefulWidget {
//   const FruitLabScreen({super.key});

//   @override
//   State<FruitLabScreen> createState() => _FruitLabScreenState();
// }

// class _FruitLabScreenState extends State<FruitLabScreen> {
//   AppMode _currentMode = AppMode.hub;
//   FruitItem? _selectedFruit;

//   void _navigateToDeepDive(FruitItem fruit) {
//     setState(() {
//       _selectedFruit = fruit;
//       _currentMode = AppMode.deepDive;
//     });
//   }

//   void _navigateToGame() {
//     setState(() => _currentMode = AppMode.game);
//   }

//   void _navigateToHub() {
//     setState(() {
//       _currentMode = AppMode.hub;
//       _selectedFruit = null;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('FRUIT LAB'),
//         backgroundColor: Colors.orange[200],
//         actions: [
//           IconButton(
//             icon: Icon(
//               _currentMode == AppMode.hub ? Icons.star : Icons.home,
//               size: 32,
//             ),
//             onPressed: _currentMode == AppMode.hub
//                 ? _navigateToGame
//                 : _navigateToHub,
//           ),
//         ],
//       ),
//       body: _buildCurrentScreen(),
//     );
//   }

//   Widget _buildCurrentScreen() {
//     switch (_currentMode) {
//       case AppMode.hub:
//         return MainHubWidget(
//           fruitList: fruitList,
//           onFruitTap: _navigateToDeepDive,
//         );
//       case AppMode.deepDive:
//         return DeepDiveWidget(
//           fruit: _selectedFruit!,
//           index: fruitList.indexOf(_selectedFruit!),
//           onNext: _navigateToDeepDive,
//         );
//       case AppMode.game:
//         return const GameScreenWidget();
//     }
//   }
// }

// /* -------------------------------- HUB -------------------------------- */

// class MainHubWidget extends StatelessWidget {
//   final List<FruitItem> fruitList;
//   final Function(FruitItem) onFruitTap;

//   const MainHubWidget({
//     super.key,
//     required this.fruitList,
//     required this.onFruitTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: GridView.builder(
//         padding: const EdgeInsets.all(30),
//         itemCount: fruitList.length,
//         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 2,
//           crossAxisSpacing: 20,
//           mainAxisSpacing: 20,
//         ),
//         itemBuilder: (context, index) {
//           return _BouncyFruitCard(
//             fruit: fruitList[index],
//             onTap: () => onFruitTap(fruitList[index]),
//             color: Colors.primaries[index % Colors.primaries.length].shade100,
//           );
//         },
//       ),
//     );
//   }
// }

// class _BouncyFruitCard extends StatefulWidget {
//   final FruitItem fruit;
//   final VoidCallback onTap;
//   final Color color;

//   const _BouncyFruitCard({
//     required this.fruit,
//     required this.onTap,
//     required this.color,
//   });

//   @override
//   State<_BouncyFruitCard> createState() => _BouncyFruitCardState();
// }

// class _BouncyFruitCardState extends State<_BouncyFruitCard> {
//   bool pressed = false;

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTapDown: (_) => setState(() => pressed = true),
//       onTapUp: (_) {
//         setState(() => pressed = false);
//         widget.onTap();
//       },
//       onTapCancel: () => setState(() => pressed = false),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         curve: Curves.easeOutBack,
//         transform: Matrix4.identity()..scale(pressed ? 0.9 : 1.0),
//         decoration: BoxDecoration(
//           color: widget.color,
//           borderRadius: BorderRadius.circular(30),
//           boxShadow: const [BoxShadow(blurRadius: 10, offset: Offset(0, 6))],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.asset(widget.fruit.imagePath, height: 90),
//             const SizedBox(height: 10),
//             Text(
//               widget.fruit.name,
//               style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// /* ------------------------------ LEARN -------------------------------- */

// class DeepDiveWidget extends StatelessWidget {
//   final FruitItem fruit;
//   final int index;
//   final Function(FruitItem) onNext;

//   const DeepDiveWidget({
//     super.key,
//     required this.fruit,
//     required this.index,
//     required this.onNext,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           GestureDetector(
//             onTap: () => speakName(fruit.name),
//             child: AnimatedScale(
//               scale: 1.05,
//               duration: const Duration(milliseconds: 300),
//               child: Image.asset(fruit.imagePath, height: 260),
//             ),
//           ),
//           const SizedBox(height: 20),
//           Text(
//             fruit.name,
//             style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w900),
//           ),
//         ],
//       ),
//     );
//   }
// }

// /* ------------------------------ GAME -------------------------------- */

// class GameScreenWidget extends StatefulWidget {
//   const GameScreenWidget({super.key});

//   @override
//   State<GameScreenWidget> createState() => _GameScreenWidgetState();
// }

// class _GameScreenWidgetState extends State<GameScreenWidget> {
//   late FruitItem _target;
//   late List<FruitItem> _options;
//   String? _message;

//   @override
//   void initState() {
//     super.initState();
//     _newRound();
//   }

//   void _newRound() {
//     final shuffled = List<FruitItem>.from(fruitList)..shuffle();

//     _options = shuffled.take(4).toList();
//     _target = _options[Random().nextInt(_options.length)];

//     setState(() {
//       _message = null; // ✅ THIS IS CRITICAL
//     });

//     speakName("Find the ${_target.name}");
//   }

//   void _check(FruitItem selectedFruit) {
//     if (_message != null) return;

//     if (selectedFruit.name == _target.name) {
//       setState(() {
//         _message = '🎉 Correct! You found the ${_target.name}!';
//         // _score++;
//       });

//       Future.delayed(const Duration(seconds: 2), () {
//         if (!mounted) return;
//         _newRound(); // ❗ NO setState here
//       });
//     } else {
//       setState(() {
//         _message = '❌ Try again! That was ${selectedFruit.name}.';
//       });

//       Future.delayed(const Duration(seconds: 1), () {
//         if (!mounted) return;
//         setState(() {
//           _message = null;
//         });
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.yellow[100]!, Colors.lightGreen[100]!],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 // SCORE
//                 Text(
//                   'Score: ',
//                   style: TextStyle(
//                     fontSize: 26,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.green[800],
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // QUESTION
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(18),
//                   ),
//                   child: Text(
//                     'Find the ${_target.name}',
//                     style: const TextStyle(
//                       fontSize: 32,
//                       fontWeight: FontWeight.w900,
//                       color: Colors.orange,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),

//                 const SizedBox(height: 30),

//                 // OPTIONS GRID (VISIBLE FIX)
//                 GridView.builder(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: 2,
//                     mainAxisSpacing: 20,
//                     crossAxisSpacing: 20,
//                     childAspectRatio: 0.9,
//                   ),
//                   itemCount: _options.length,
//                   itemBuilder: (context, index) {
//                     final fruit = _options[index];
//                     return GestureDetector(
//                       onTap: _message == null ? () => _check(fruit) : null,
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 300),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(color: Colors.orange, width: 3),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black12,
//                               blurRadius: 6,
//                               offset: Offset(0, 4),
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Image.asset(
//                               fruit.imagePath,
//                               height: 90,
//                               fit: BoxFit.contain,
//                             ),
//                             const SizedBox(height: 10),
//                             Text(
//                               fruit.name,
//                               style: const TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),

//                 const SizedBox(height: 30),

//                 // FEEDBACK
//                 AnimatedOpacity(
//                   opacity: _message == null ? 0 : 1,
//                   duration: const Duration(milliseconds: 300),
//                   child: _message == null
//                       ? const SizedBox()
//                       : Container(
//                           padding: const EdgeInsets.all(14),
//                           decoration: BoxDecoration(
//                             color: _message!.contains('Correct')
//                                 ? Colors.green
//                                 : Colors.red,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Text(
//                             _message!,
//                             style: const TextStyle(
//                               fontSize: 20,
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                         ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _GameFruitButton extends StatefulWidget {
//   final FruitItem fruit;
//   final VoidCallback onTap;

//   const _GameFruitButton({required this.fruit, required this.onTap});

//   @override
//   State<_GameFruitButton> createState() => _GameFruitButtonState();
// }

// class _GameFruitButtonState extends State<_GameFruitButton> {
//   bool pressed = false;

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTapDown: (_) => setState(() => pressed = true),
//       onTapUp: (_) {
//         setState(() => pressed = false);
//         widget.onTap();
//       },
//       onTapCancel: () => setState(() => pressed = false),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         curve: Curves.easeOutBack,
//         transform: Matrix4.identity()..scale(pressed ? 0.85 : 1),
//         width: 150,
//         height: 170,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(30),
//           boxShadow: const [BoxShadow(blurRadius: 10, offset: Offset(0, 6))],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.asset(widget.fruit.imagePath, height: 90),
//             const SizedBox(height: 10),
//             Text(
//               widget.fruit.name,
//               style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
