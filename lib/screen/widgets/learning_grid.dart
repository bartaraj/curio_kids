import 'package:curiokids/model/learning_menu_model.dart';
import 'package:flutter/material.dart';

class LearningGridMenu extends StatelessWidget {
  List<LearningMenuModel> categories = [
    LearningMenuModel(
      title: 'ABC',
      color: Colors.orange,
      visualIcon: Icons.abc,
      path: '/learn alphabet',
    ),
    LearningMenuModel(
      title: '123',
      color: Colors.purple,
      visualIcon: Icons.numbers,
      path: '/learn number',
    ),

    LearningMenuModel(
      title: 'Fruits',
      color: Colors.red,
      visualIcon: Icons.apple,
      path: '/learn fruit',
    ),
    LearningMenuModel(
      title: 'Animals',
      color: Colors.green,
      visualIcon: Icons.pets,
      path: '/learn animal',
    ),
    LearningMenuModel(
      title: 'Coloring',
      color: Colors.green,
      visualIcon: Icons.format_paint_sharp,
      path: '/learn coloring',
    ),
  ];
  LearningGridMenu({super.key});

  @override
  Widget build(BuildContext context) {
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
        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, categories[index].path);
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  categories[index].visualIcon as IconData,
                  size: 50,
                  color: categories[index].color as Color,
                ),
                const SizedBox(height: 10),
                Text(
                  categories[index].title as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
