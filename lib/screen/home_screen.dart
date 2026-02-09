// // lib/screen/home_screen.dart

// import 'package:curiokids/screen/gaming_screen.dart/alphabet_sequence_game_screen.dart';
// import 'package:curiokids/screen/gaming_screen.dart/character_feeding_screen.dart';
// import 'package:curiokids/screen/coloring_screen.dart';
// import 'package:curiokids/screen/explore_animal.dart';
// import 'package:curiokids/screen/fruit_lab_screen.dart';
// import 'package:curiokids/screen/learning_screen/magic_flash_card_screen.dart';
// import 'package:curiokids/screen/math_race_screen.dart';
// import 'package:curiokids/screen/gaming_screen.dart/memory_match_game_screen.dart';
// import 'package:curiokids/screen/number_drag_match_screen.dart';
// import 'package:curiokids/screen/number_learning_screen.dart';
// import 'package:curiokids/screen/number_tracing_screen.dart';
// import 'package:curiokids/screen/simple_shape_game.dart';
// import 'package:curiokids/screen/gaming_screen.dart/sound_match_game_screen.dart';
// import 'package:curiokids/screen/gaming_screen.dart/word_runner_game.dart';
// import 'package:flutter/material.dart';
// import 'package:curiokids/screen/gaming_screen.dart/domesticvswild.dart';
// import 'package:curiokids/screen/gaming_screen.dart/drag_spelling_game_screen.dart';

// class HomeScreen extends StatelessWidget {
//   HomeScreen({super.key});

//   // Data model for the games
//   final List<Map<String, dynamic>> _games = const [
//     {
//       'title': 'Animal Sorting',
//       'subtitle': 'Drag & Drop Classification',
//       'icon': Icons.pets,
//       'destination': DomesticVsWild(),
//     },
//     {
//       'title': 'Spelling Puzzle',
//       'subtitle': 'Drag Letters to Spell',
//       'icon': Icons.spellcheck,
//       'destination': DragSpellingGameScreen(),
//     },
//     {
//       'title': 'Sound Match',
//       'subtitle': 'Listen and Match Sounds',
//       'icon': Icons.volume_up_rounded,
//       'destination': SoundMatchGameScreen(),
//     },
//     {
//       'title': 'Alphabet Sequence',
//       'subtitle': 'Put the ABCs in Order',
//       'icon': Icons.linear_scale,
//       'destination': AlphabetSequenceGameScreen(),
//     },
//     {
//       'title': 'Memory Match',
//       'subtitle': 'Find the Matching Cards',
//       'icon': Icons.copy_all,
//       'destination': MemoryMatchGameScreen(),
//     },
//     {
//       'title': 'Number Match',
//       'subtitle': 'Drag Numbers to Slots',
//       'icon': Icons.format_list_numbered,
//       'destination': NumberDragMatchScreen(),
//     },
//     {
//       'title': 'Healthy Food',
//       'subtitle': 'Feed the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': CharacterFeedingScreen(),
//     },
//     {
//       'title': 'Maths Race',
//       'subtitle': 'Run the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': MathRaceScreen(),
//     },
//     {
//       'title': 'Word Runner Race',
//       'subtitle': 'Run the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': WordRunnerGame(),
//     },
//     {
//       'title': 'Number Tracing',
//       'subtitle': 'Run the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': NumberTracingScreen(),
//     },
//     {
//       'title': 'Shape Game',
//       'subtitle': 'Run the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': SimpleShapeGame(),
//     },
//     {
//       'title': 'Color',
//       'subtitle': 'Run the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': DynamicColoringGame(),
//     },
//     {
//       'title': 'Letter Puzzle Screen',
//       'subtitle': 'Run the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': MagicFlashCardScreen(),
//     },
//     {
//       'title': 'Fruit ',
//       'subtitle': 'Run the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': FruitLabScreen(),
//     },
//     {
//       'title': 'Animals ',
//       'subtitle': 'Run the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': MainAppWrapper(),
//     },
//     {
//       'title': 'Number ',
//       'subtitle': 'Run the Character!',
//       'icon': Icons.restaurant_menu,
//       'destination': NumberMainAppWrapper(),
//     },
//   ];

//   // Helper method to create distinct colors for the buttons
//   Color _getButtonColor(int index) {
//     const List<Color> colors = [
//       Color(0xFF4CAF50), // Green
//       Color(0xFFFF9800), // Orange
//       Color(0xFF2196F3), // Blue
//       Color(0xFFE91E63), // Pink
//       Color(0xFFFFC107), // Amber
//       Color(0xFF9C27B0), // Purple
//       Color(0xFF00BCD4), // Cyan
//     ];
//     return colors[index % colors.length];
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.lightBlue.shade50,
//       appBar: AppBar(
//         title: const Text(
//           'CurioKids Game Hub',
//           style: TextStyle(fontWeight: FontWeight.w900),
//         ),
//         backgroundColor: Colors.deepPurple,
//         foregroundColor: Colors.white,
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.start,
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             // Header Section
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(Icons.star, color: Colors.amber, size: 36),
//                 const SizedBox(width: 10),

//                 // 💥 FIX: Wrap the Text widget in an Expanded widget
//                 // to prevent horizontal overflow in the Row.
//                 Expanded(
//                   child: Text(
//                     'Choose Your Adventure!',
//                     style: TextStyle(
//                       fontSize: 32,
//                       fontWeight: FontWeight.w900,
//                       color: Colors.deepPurple.shade700,
//                       shadows: [
//                         Shadow(
//                           offset: const Offset(2, 2),
//                           blurRadius: 3.0,
//                           color: Colors.deepPurple.withOpacity(0.3),
//                         ),
//                       ],
//                     ),
//                     // Use ellipsis to handle potential overflow on smaller screens
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 1,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 30),

//             // Grid View for Games
//             GridView.builder(
//               physics: const NeverScrollableScrollPhysics(),
//               shrinkWrap: true,
//               itemCount: _games.length,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 childAspectRatio: 0.9,
//                 crossAxisSpacing: 20,
//                 mainAxisSpacing: 20,
//               ),
//               itemBuilder: (context, index) {
//                 final game = _games[index];
//                 return _buildGameGridTile(
//                   context: context,
//                   title: game['title'],
//                   subtitle: game['subtitle'],
//                   icon: game['icon'],
//                   color: _getButtonColor(index),
//                   destination: game['destination'],
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildGameGridTile({
//     required BuildContext context,
//     required String title,
//     required String subtitle,
//     required IconData icon,
//     required Color color,
//     required Widget destination,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: color,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: color.withOpacity(0.4),
//             spreadRadius: 1,
//             blurRadius: 8,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(20),
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (context) => destination),
//             );
//           },
//           child: Padding(
//             padding: const EdgeInsets.all(15.0),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Icon (big and prominent)
//                 Icon(icon, size: 50, color: Colors.white),

//                 // Title - Fixed for overflow with ellipsis
//                 Text(
//                   title,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.w900,
//                     color: Colors.white,
//                   ),
//                 ),

//                 // Subtitle/Description - Fixed for overflow with ellipsis
//                 Text(
//                   subtitle,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.white.withOpacity(0.8),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
