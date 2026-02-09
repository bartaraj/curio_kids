import 'package:flutter/material.dart';
import 'package:curiokids/screen/widgets/bottom_nav_bar.dart';

class HomePageScreen extends StatefulWidget {
  const HomePageScreen({super.key});

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {
  bool isPlayMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isPlayMode ? const Color(0xFFF1F4FF) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopProfileSection(),
            _buildModeToggle(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: isPlayMode
                    ? _buildExpandedGameMenu()
                    : _buildLearningGrid(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // --- Profile & Toggle ---

  Widget _buildTopProfileSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hi, Explorer!",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              Text(
                "Level 5 Learner 🌟",
                style: TextStyle(
                  color: Colors.blueAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.orange.shade100,
            child: const Icon(Icons.face, size: 35),
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        children: [
          _toggleBtn(
            "LEARN",
            Icons.menu_book,
            !isPlayMode,
            Colors.blue,
            () => setState(() => isPlayMode = false),
          ),
          const SizedBox(width: 15),
          _toggleBtn(
            "PLAY",
            Icons.videogame_asset,
            isPlayMode,
            Colors.orange,
            () => setState(() => isPlayMode = true),
          ),
        ],
      ),
    );
  }

  Widget _toggleBtn(
    String text,
    IconData icon,
    bool active,
    Color color,
    VoidCallback tap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: tap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? color : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(20),
            boxShadow: active
                ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 8)]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: active ? Colors.white : Colors.grey),
              const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: active ? Colors.white : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- THE NEW SCROLLABLE GAME MENU ---

  Widget _buildExpandedGameMenu() {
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
        _buildHeroGameCard(
          "Word Runner",
          "Catch the flying letters!",
          Icons.bolt,
          Colors.orangeAccent,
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
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.1,
          children: [
            _buildMiniGameCard(
              "Sequence",
              Icons.format_list_numbered,
              Colors.green,
            ),
            _buildMiniGameCard(
              "Drag & Drop",
              Icons.touch_app,
              Colors.lightBlue,
            ),
            _buildMiniGameCard(
              "Color Mix",
              Icons.color_lens,
              Colors.pinkAccent,
            ),
            _buildMiniGameCard(
              "Shadow Match",
              Icons.wb_sunny,
              Colors.purpleAccent,
            ),
            _buildMiniGameCard("Voice Fun", Icons.mic, Colors.teal),
            _buildMiniGameCard(
              "Balloon Pop",
              Icons.bubble_chart,
              Colors.redAccent,
            ),
          ],
        ),
      ],
    );
  }

  // --- Card Styles ---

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

  // --- (Learning Grid stays the same as previous) ---
  Widget _buildLearningGrid() {
    return GridView.count(
      key: const ValueKey('learn_grid'),
      padding: const EdgeInsets.all(24),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      children: [
        _buildMiniGameCard("Alphabets", Icons.abc, Colors.blue),
        _buildMiniGameCard("Numbers", Icons.numbers, Colors.purple),
        _buildMiniGameCard("Shapes", Icons.category, Colors.teal),
        _buildMiniGameCard("Fruits", Icons.apple, Colors.red),
      ],
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
        BottomNavigationBarItem(
          icon: Icon(Icons.emoji_events),
          label: "Trophies",
        ),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Parent"),
      ],
    );
  }
}
