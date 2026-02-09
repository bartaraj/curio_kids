import 'package:curiokids/model/learning_menu_model.dart';
import 'package:flutter/material.dart';

class GamingGrid extends StatelessWidget {
  final List<LearningMenuModel> category = [
    LearningMenuModel(
      title: 'Alphabet Sequence Game',
      color: Colors.green,
      visualIcon: Icons.format_list_numbered,
      path: '/alphabet sequence game',
    ),
    LearningMenuModel(
      title: 'Drag & Drop',
      color: Colors.lightBlue,
      visualIcon: Icons.touch_app,
      path: '/spelling game',
    ),
    LearningMenuModel(
      title: 'Domestic Vs Wild',
      color: Colors.teal,
      visualIcon: Icons.forest,
      path: '/domestic vs wild',
    ),
    LearningMenuModel(
      title: 'Memory Match',
      color: Colors.purpleAccent,
      visualIcon: Icons.extension,
      path: '/memory match',
    ),
    LearningMenuModel(
      title: 'Sound Match',
      color: Colors.pinkAccent,
      visualIcon: Icons.graphic_eq,
      path: '/sound match',
    ),
    LearningMenuModel(
      title: 'Word Runner',
      color: Colors.orangeAccent,
      visualIcon: Icons.rocket_launch,
      path: '/word runner',
    ),
    LearningMenuModel(
      title: 'Healthy and Unhealthy Food',
      color: Colors.orangeAccent,
      visualIcon: Icons.rocket_launch,
      path: '/healthy vs unhealthy',
    ),

    LearningMenuModel(
      title: 'Counting Game',
      color: Colors.orangeAccent,
      visualIcon: Icons.rocket_launch,
      path: '/counting game',
    ),
    LearningMenuModel(
      title: 'Tic Tac Toe',
      color: Colors.orangeAccent,
      visualIcon: Icons.rocket_launch,
      path: '/tic tac toe',
    ),
    LearningMenuModel(
      title: 'Pop Balloon',
      color: Colors.orangeAccent,
      visualIcon: Icons.rocket_launch,
      path: '/balloon pop game',
    ),
    LearningMenuModel(
      title: 'Hangman',
      color: Colors.orangeAccent,
      visualIcon: Icons.rocket_launch,
      path: '/hangman',
    ),
    LearningMenuModel(
      title: 'Secret Code',
      color: Colors.orangeAccent,
      visualIcon: Icons.rocket_launch,
      path: '/master mind',
    ),
  ];
  GamingGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('game_menu'),
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          "FEATURED GAMES",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 15),

        // 1. Featured Big Game (WordRunner)
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, '/word runner');
          },
          child: _buildHeroGameCard(
            "Word Runner",
            "Catch the flying letters!",
            Icons.bolt,
            Colors.orangeAccent,
          ),
        ),

        const SizedBox(height: 30),
        const Text(
          "ALL GAMES",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 15),

        // 2. Scrolling Grid for "Other Games"
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1.1,
          ),
          itemCount: category.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, category[index].path);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: category[index].color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        category[index].visualIcon,
                        color: category[index].color,
                        size: 35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      category[index].title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        // GridView.count(
        //   shrinkWrap: true,
        //   physics: const NeverScrollableScrollPhysics(),
        //   crossAxisCount: 2,
        //   crossAxisSpacing: 15,
        //   mainAxisSpacing: 15,
        //   childAspectRatio: 1.1,
        //   children: [
        //     _buildMiniGameCard(
        //       "Sequence",
        //       Icons.format_list_numbered,
        //       Colors.green,
        //     ),
        //     _buildMiniGameCard(
        //       "Drag & Drop",
        //       Icons.touch_app,
        //       Colors.lightBlue,
        //     ),
        //     _buildMiniGameCard(
        //       "Color Mix",
        //       Icons.color_lens,
        //       Colors.pinkAccent,
        //     ),
        //     _buildMiniGameCard(
        //       "Shadow Match",
        //       Icons.wb_sunny,
        //       Colors.purpleAccent,
        //     ),
        //     _buildMiniGameCard("Voice Fun", Icons.mic, Colors.teal),
        //     _buildMiniGameCard(
        //       "Balloon Pop",
        //       Icons.bubble_chart,
        //       Colors.redAccent,
        //     ),
        //   ],
        // ),
      ],
    );
  }
}

Widget _buildHeroGameCard(
  String title,
  String sub,
  IconData icon,
  Color color,
) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      children: [
        Icon(icon, size: 60, color: Colors.white),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(sub, style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const Icon(Icons.play_circle_fill, size: 50, color: Colors.white),
      ],
    ),
  );
}

Widget _buildMiniGameCard(String title, IconData icon, Color color) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(25),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
      ],
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 35),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ],
    ),
  );
}
