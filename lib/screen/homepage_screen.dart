import 'package:curiokids/screen/widgets/gaming_grid.dart';
import 'package:curiokids/screen/widgets/learning_grid.dart';
import 'package:flutter/material.dart';

class HomePageScreen extends StatefulWidget {
  const HomePageScreen({super.key});

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {
  bool isPlayMode = false; // Toggle state

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isPlayMode
          ? const Color(0xFFFFF9E5)
          : const Color(0xFFF8FBFF),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopProfileSection(),
            _buildModeToggle(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  );
                },
                child: isPlayMode ? GamingGrid() : LearningGridMenu(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // --- UI Components ---

  Widget _buildTopProfileSection() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hello, John!",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey.shade900,
                ),
              ),
              const Text(
                "Ready for fun?",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
          const CircleAvatar(
            radius: 25,
            backgroundColor: Colors.blueAccent,
            child: Icon(Icons.face, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => isPlayMode = false),
              child: Container(
                decoration: BoxDecoration(
                  color: !isPlayMode ? Colors.blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                ),
                alignment: Alignment.center,
                child: Text(
                  "LEARN",
                  style: TextStyle(
                    color: !isPlayMode ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => isPlayMode = true),
              child: Container(
                decoration: BoxDecoration(
                  color: isPlayMode ? Colors.orange : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                ),
                alignment: Alignment.center,
                child: Text(
                  "PLAY",
                  style: TextStyle(
                    color: isPlayMode ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Learning Section ---
  Widget _buildLearningGrid() {
    final categories = [
      {'title': 'ABC', 'color': Colors.orange, 'icon': Icons.abc},
      {'title': '123', 'color': Colors.purple, 'icon': Icons.numbers},
      {'title': 'Fruits', 'color': Colors.red, 'icon': Icons.apple},
      {'title': 'Animals', 'color': Colors.green, 'icon': Icons.pets},
    ];

    return GridView.builder(
      key: const ValueKey('learn_grid'),
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                categories[index]['icon'] as IconData,
                size: 50,
                color: categories[index]['color'] as Color,
              ),
              const SizedBox(height: 10),
              Text(
                categories[index]['title'] as String,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Games Section ---
  Widget _buildGameMenu() {
    final games = [
      {
        'title': 'WordRunner',
        'color': Colors.orangeAccent,
        'icon': Icons.directions_run,
        'desc': 'Catch the letters!',
      },
      {
        'title': 'Sequence',
        'color': Colors.lightGreen,
        'icon': Icons.sort,
        'desc': 'Put them in order',
      },
      {
        'title': 'Drag & Drop',
        'color': Colors.lightBlue,
        'icon': Icons.touch_app,
        'desc': 'Complete the word',
      },
    ];

    return ListView.builder(
      key: const ValueKey('game_list'),
      padding: const EdgeInsets.all(20),
      itemCount: games.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: games[index]['color'] as Color,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              Icon(
                games[index]['icon'] as IconData,
                color: Colors.white,
                size: 40,
              ),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    games[index]['title'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    games[index]['desc'] as String,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
              const Spacer(),
              const Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.star), label: "Awards"),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Parent"),
      ],
    );
  }
}
