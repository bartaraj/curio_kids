import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:xml/xml.dart';
import 'package:screenshot/screenshot.dart';
import 'package:gal/gal.dart';

List<String> paths = [
  'humanpaint.svg',
  'bird.svg',
  'cat.svg',
  'dog.svg',
  'human_image.svg',
];

class SVGFillScreen extends StatefulWidget {
  const SVGFillScreen({super.key});

  @override
  _SVGFillScreenState createState() => _SVGFillScreenState();
}

class _SVGFillScreenState extends State<SVGFillScreen> {
  late String drawingPath;
  final ScreenshotController screenshotController = ScreenshotController();
  final TransformationController _transformationController =
      TransformationController();

  List<Path> svgPaths = [];
  Map<int, Color> pathColors = {};
  Color selectedColor = Colors.redAccent;
  bool isLoading = true;
  Rect bounds = Rect.zero;

  @override
  void initState() {
    super.initState();
    int rand = Random().nextInt(paths.length - 1);
    drawingPath = paths[rand];
    loadSvgFromAssets();
  }

  Future<void> loadSvgFromAssets() async {
    try {
      final String svgString = await rootBundle.loadString(
        'assets/images/outline/$drawingPath',
      );
      final document = XmlDocument.parse(svgString);
      final paths = document.findAllElements('path');

      List<Path> extractedPaths = [];
      int index = 0;
      Rect combinedBounds = Rect.zero;

      for (var element in paths) {
        String? dData = element.getAttribute('d');
        if (dData != null) {
          Path p = parseSvgPathData(dData);
          extractedPaths.add(p);
          pathColors[index] = Colors.white;

          if (index == 0) {
            combinedBounds = p.getBounds();
          } else {
            combinedBounds = combinedBounds.expandToInclude(p.getBounds());
          }
          index++;
        }
      }
      setState(() {
        svgPaths = extractedPaths;
        bounds = combinedBounds;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading SVG: $e");
    }
  }

  // Centering Logic: Maps SVG center to Screen center
  Matrix4 _getInitialTransform(Size canvasSize) {
    if (bounds.isEmpty) return Matrix4.identity();

    double scaleX = canvasSize.width / bounds.width;
    double scaleY = canvasSize.height / bounds.height;
    // Scale to 85% of screen size to ensure it's "Enlarged" but has padding
    double scale = (scaleX < scaleY ? scaleX : scaleY) * 0.85;

    double tx = (canvasSize.width / 2) - (bounds.center.dx * scale);
    double ty = (canvasSize.height / 2) - (bounds.center.dy * scale);

    return Matrix4.identity()
      ..translate(tx, ty)
      ..scale(scale);
  }

  void _handleTap(TapDownDetails details, Size size) {
    // 1. Get the combined transform (Zoom + Initial Centering)
    final Matrix4 totalTransform =
        _transformationController.value * _getInitialTransform(size);

    // 2. Correctly invert the matrix (Fixes the 'inverted' getter error)
    final Matrix4 inverse = Matrix4.inverted(totalTransform);

    // 3. Map screen touch point to the SVG's local coordinate space
    final Offset localTap = MatrixUtils.transformPoint(
      inverse,
      details.localPosition,
    );

    for (int i = svgPaths.length - 1; i >= 0; i--) {
      if (svgPaths[i].contains(localTap)) {
        setState(() {
          pathColors[i] = selectedColor;
        });
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Toddler Paint"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_out_map),
            onPressed: () =>
                _transformationController.value = Matrix4.identity(),
            tooltip: "Reset Zoom",
          ),
          IconButton(icon: const Icon(Icons.save_alt), onPressed: _saveImage),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      Size canvasSize = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      return GestureDetector(
                        onTapDown: (details) => _handleTap(details, canvasSize),
                        child: InteractiveViewer(
                          transformationController: _transformationController,
                          minScale: 0.5,
                          maxScale:
                              6.0, // High zoom for small details like eyes/fingers
                          child: Screenshot(
                            controller: screenshotController,
                            child: Container(
                              width: canvasSize.width,
                              height: canvasSize.height,
                              color: Colors.white,
                              child: CustomPaint(
                                painter: ColoringPainter(
                                  paths: svgPaths,
                                  colors: pathColors,
                                  matrix: _getInitialTransform(canvasSize),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                _buildPalette(),
              ],
            ),
    );
  }

  Future<void> _saveImage() async {
    final bytes = await screenshotController.capture();
    if (bytes != null) {
      await Gal.putImageBytes(bytes);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Masterpiece saved to gallery!")),
        );
      }
    }
  }

  Widget _buildPalette() {
    List<Color> palette = [
      Colors.redAccent,
      Colors.blueAccent,
      Colors.greenAccent,
      Colors.yellow,
      Colors.orangeAccent,
      Colors.purpleAccent,
      Colors.pinkAccent,
      Colors.brown,
      Colors.white,
    ];
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: const Border(top: BorderSide(color: Colors.black12)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: palette.length,
        itemBuilder: (context, i) => GestureDetector(
          onTap: () => setState(() => selectedColor = palette[i]),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 60,
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
            decoration: BoxDecoration(
              color: palette[i],
              shape: BoxShape.circle,
              border: Border.all(
                color: selectedColor == palette[i]
                    ? Colors.black
                    : Colors.white,
                width: 4,
              ),
              boxShadow: [
                if (selectedColor == palette[i])
                  const BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
              ],
            ),
            child: palette[i] == Colors.white
                ? const Icon(Icons.auto_fix_high, color: Colors.grey)
                : null,
          ),
        ),
      ),
    );
  }
}

class ColoringPainter extends CustomPainter {
  final List<Path> paths;
  final Map<int, Color> colors;
  final Matrix4 matrix;

  ColoringPainter({
    required this.paths,
    required this.colors,
    required this.matrix,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Apply the centering and initial scaling to the entire canvas
    canvas.transform(matrix.storage);

    final Paint fillPaint = Paint()..style = PaintingStyle.fill;
    final Paint strokePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < paths.length; i++) {
      fillPaint.color = colors[i] ?? Colors.white;
      canvas.drawPath(paths[i], fillPaint);
      canvas.drawPath(paths[i], strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant ColoringPainter oldDelegate) => true;
}
