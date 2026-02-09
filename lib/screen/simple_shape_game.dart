import 'package:flutter/material.dart';
import 'dart:math';

// ----------------------------------------------------
// 1. Shape Data Model (ShapeItem)
// ----------------------------------------------------

class ShapeItem {
  final String name;
  final IconData icon; // IconData for the visual representation
  final bool isTarget;

  ShapeItem({required this.name, required this.icon, this.isTarget = false});

  // FIX: Added the copyWith method here to resolve the 'undefined_method' error.
  ShapeItem copyWith({bool? isTarget}) {
    return ShapeItem(
      // FIX: Used 'this.' to explicitly reference class fields
      name: this.name,
      icon: this.icon,
      isTarget: isTarget ?? this.isTarget,
    );
  }
}

// ----------------------------------------------------
// 2. Main Game Screen (SimpleShapeGame)
// ----------------------------------------------------

class SimpleShapeGame extends StatefulWidget {
  const SimpleShapeGame({super.key});

  @override
  State<SimpleShapeGame> createState() => _SimpleShapeGameState();
}

class _SimpleShapeGameState extends State<SimpleShapeGame> {
  // A list of all available shapes
  final List<ShapeItem> _allShapes = [
    ShapeItem(name: 'CIRCLE', icon: Icons.circle),
    ShapeItem(name: 'SQUARE', icon: Icons.crop_square),
    ShapeItem(name: 'TRIANGLE', icon: Icons.change_history),
    ShapeItem(name: 'STAR', icon: Icons.star),
    ShapeItem(name: 'HEART', icon: Icons.favorite),
  ];

  late String _targetShapeName;
  late List<ShapeItem> _currentOptions;
  String? _feedbackMessage;
  Color _promptColor = Colors.blueGrey;

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  // --- Game Logic ---

  void _startNewRound() {
    // 1. Select a random shape as the target
    final targetShape = _allShapes[Random().nextInt(_allShapes.length)];
    _targetShapeName = targetShape.name;

    // 2. Select 3 other non-target shapes
    final otherShapes = _allShapes
        .where((shape) => shape.name != _targetShapeName)
        .toList();
    otherShapes.shuffle();
    final options = otherShapes.take(3).toList();

    // 3. Create the final list of 4 options (including the target)
    _currentOptions = [
      targetShape.copyWith(isTarget: true), // Mark the target for logic
      ...options,
    ];
    _currentOptions.shuffle(); // Randomize the positions

    _feedbackMessage = "Find the ${_targetShapeName}!";
    _promptColor = Colors.blueGrey;
  }

  // Handling the user's selection
  void _handleShapeTap(ShapeItem selectedShape) {
    if (selectedShape.name == _targetShapeName) {
      // Correct Answer!
      setState(() {
        _feedbackMessage = "YES! That's a ${selectedShape.name}!";
        _promptColor = Colors.green.shade700;
      });
      // Start a new round after a short delay
      Future.delayed(const Duration(seconds: 2), () {
        setState(() {
          _startNewRound();
        });
      });
    } else {
      // Incorrect Answer
      setState(() {
        _feedbackMessage = "Oops! Try again. Find the $_targetShapeName.";
        _promptColor = Colors.red.shade700;
      });
    }
  }

  // --- UI/Widget Build ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shape Detective'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 1. Target Prompt Area
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.yellow.shade100,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                _feedbackMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: _promptColor, // Color changes based on feedback
                ),
              ),
            ),

            // 2. Shape Options Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.0,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: _currentOptions.length,
                itemBuilder: (context, index) {
                  final shape = _currentOptions[index]; // The ShapeItem object!
                  return ShapeOptionButton(
                    shape: shape,
                    onTap: () => _handleShapeTap(shape),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// 3. Custom Button Widget (ShapeOptionButton)
// ----------------------------------------------------

class ShapeOptionButton extends StatelessWidget {
  final ShapeItem shape;
  final VoidCallback onTap;

  const ShapeOptionButton({
    required this.shape,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.deepPurpleAccent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              offset: Offset(0, 4),
              blurRadius: 4,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // FIX: Access icon via 'shape.icon'
            Icon(
              shape.icon,
              color: Colors.white,
              size: 80, // Large icon for toddlers
            ),
            const SizedBox(height: 10),
            // FIX: Access name via 'shape.name'
            Text(
              shape.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
