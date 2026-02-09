import 'package:flutter/material.dart';
import 'dart:ui'; // Needed for Canvas and drawing utilities

// ----------------------------------------------------
// 1. Data Models
// ----------------------------------------------------

// Represents a single coloring page (outline image)
class OutlineItem {
  final String name;
  final String imagePath;

  OutlineItem({required this.name, required this.imagePath});
}

// Represents a single continuous stroke drawn by the user
class Stroke {
  final List<Offset> points;
  final Color color;
  final double width;

  Stroke(this.points, this.color, this.width);
}

// ----------------------------------------------------
// 2. CustomPainter: Handles drawing the user's strokes
// ----------------------------------------------------
class DrawingPainter extends CustomPainter {
  final List<Stroke> strokes;

  DrawingPainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw the user's strokes (the coloring)
    for (var stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke.width
        ..style = PaintingStyle.stroke;

      // Draw lines between all points in the stroke
      for (int i = 0; i < stroke.points.length - 1; i++) {
        // Ensure points exist before drawing the line
        if (stroke.points[i] != null && stroke.points[i + 1] != null) {
          canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) {
    // Only repaint if the list of strokes has changed
    return oldDelegate.strokes != strokes;
  }
}

// ----------------------------------------------------
// 3. Main Game Screen
// ----------------------------------------------------
class DynamicColoringGame extends StatefulWidget {
  const DynamicColoringGame({super.key});

  @override
  State<DynamicColoringGame> createState() => _DynamicColoringGameState();
}

class _DynamicColoringGameState extends State<DynamicColoringGame> {
  // --- Dynamic Outline List ---
  // IMPORTANT: Replace these paths with the actual paths to your image assets!
  final List<OutlineItem> _outlineItems = [
    OutlineItem(
      name: 'Apple',
      imagePath: 'assets/images/outline/apple_outline.png',
    ),
  ];

  // --- State Management ---
  int _currentOutlineIndex = 0;
  List<Stroke> _strokes = [];
  Color _currentColor = Colors.red;
  final double _strokeWidth = 15.0; // Thick stroke for toddlers

  final List<Color> _colorPalette = [
    Colors.red,
    Colors.blue,
    Colors.yellow,
    Colors.green,
    Colors.purple,
    Colors.orange,
    Colors.brown,
    Colors.pink,
    Colors.black,
    Colors.white,
  ];

  // --- Handlers ---

  void _changeOutline(int delta) {
    setState(() {
      // Calculate new index and wrap around
      _currentOutlineIndex =
          (_currentOutlineIndex + delta) % _outlineItems.length;
      if (_currentOutlineIndex < 0) {
        _currentOutlineIndex += _outlineItems.length;
      }
      _clearCanvas(); // Always clear when switching outlines
    });
  }

  void _clearCanvas() {
    setState(() {
      _strokes = [];
    });
  }

  void _onPanStart(DragStartDetails details) {
    // Start a new stroke with the current color and width
    // Needs context to convert global position to local position
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);

    setState(() {
      _strokes.add(Stroke([localPosition], _currentColor, _strokeWidth));
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    // Add the new point to the current (last) stroke
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);

    setState(() {
      // Add the new point to the last stroke in the list
      _strokes.last.points.add(localPosition);
    });
  }

  // FIX: This method is now correctly defined to match the GestureDetector signature
  void _onPanEnd(DragEndDetails details) {
    // No action needed here, but the method must exist for the GestureDetector.
  }

  // --- UI/Widget Build ---

  @override
  Widget build(BuildContext context) {
    final currentItem = _outlineItems[_currentOutlineIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('${currentItem.name} Coloring'),
        backgroundColor: Colors.cyan.shade100,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear, color: Colors.black),
            onPressed: _clearCanvas,
            tooltip: 'Clear Drawing',
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          const SizedBox(height: 10),

          // --- Outline Navigation and Prompt ---
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 30),
                onPressed: () => _changeOutline(-1),
              ),
              Expanded(
                child: Text(
                  'Color the ${currentItem.name}!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyan.shade700,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 30),
                onPressed: () => _changeOutline(1),
              ),
            ],
          ),

          // 2. The Coloring Area (CustomPainter)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Stack(
                children: [
                  // The CustomPaint area where the user's strokes are drawn
                  Positioned.fill(
                    child: GestureDetector(
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      // FIX: Referencing the function directly
                      onPanEnd: _onPanEnd,
                      child: Container(
                        color: Colors.white, // Drawing background
                        child: CustomPaint(
                          painter: DrawingPainter(strokes: _strokes),
                        ),
                      ),
                    ),
                  ),

                  // The Outline Image (Sits on top of the drawing layer)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: Image.asset(
                          currentItem.imagePath, // Dynamic Image Path
                          fit: BoxFit.contain,
                          width: 350,
                          height: 350,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Color Palette Selector
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            color: Colors.grey.shade200,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 10,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: _colorPalette.length,
              itemBuilder: (context, index) {
                final color = _colorPalette[index];
                return ColorSwatchButton(
                  color: color,
                  isSelected: color == _currentColor,
                  onTap: () => setState(() => _currentColor = color),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 4. Custom Widget for Color Swatch Button
// ----------------------------------------------------
class ColorSwatchButton extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const ColorSwatchButton({
    required this.color,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Colors.black : Colors.transparent,
            width: isSelected ? 4.0 : 0.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              offset: Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
        width: 40,
        height: 40,
      ),
    );
  }
}
