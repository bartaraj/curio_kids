import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

void main() => runApp(const MaterialApp(home: PNGColoringScreen()));

class PNGColoringScreen extends StatefulWidget {
  const PNGColoringScreen({super.key});

  @override
  _PNGColoringScreenState createState() => _PNGColoringScreenState();
}

class _PNGColoringScreenState extends State<PNGColoringScreen> {
  img.Image? _decodedImage;
  ui.Image? _displayImage;
  bool _isLoading = true;
  Color _selectedColor = Colors.red;

  @override
  void initState() {
    super.initState();
    _initImage();
  }

  Future<void> _initImage() async {
    final ByteData data = await rootBundle.load(
      'assets/images/outline/apple_outline.png',
    );
    final Uint8List bytes = data.buffer.asUint8List();
    _decodedImage = img.decodePng(bytes);
    _updateDisplayImage();
  }

  Future<void> _updateDisplayImage() async {
    if (_decodedImage == null) return;
    // Encode the current state of pixels back to a format Flutter can show
    final Uint8List pngBytes = Uint8List.fromList(
      img.encodePng(_decodedImage!),
    );
    final ui.Codec codec = await ui.instantiateImageCodec(pngBytes);
    final ui.FrameInfo fi = await codec.getNextFrame();
    setState(() {
      _displayImage = fi.image;
      _isLoading = false;
    });
  }

  void _floodFill(int x, int y, Color newColor) {
    if (_decodedImage == null) return;

    final startPixel = _decodedImage!.getPixel(x, y);

    // Original pixel values
    final num startR = startPixel.r;
    final num startG = startPixel.g;
    final num startB = startPixel.b;
    final num startA = startPixel.a;

    final int newR = newColor.red;
    final int newG = newColor.green;
    final int newB = newColor.blue;

    // 1. Check if we are tapping a border or the same color
    if (_isBorder(startPixel) ||
        (startR == newR && startG == newG && startB == newB))
      return;

    List<Point> queue = [Point(x, y)];

    // Optimization: Use a typed list for faster pixel access if needed
    while (queue.isNotEmpty) {
      Point p = queue.removeLast();

      if (p.x < 0 ||
          p.x >= _decodedImage!.width ||
          p.y < 0 ||
          p.y >= _decodedImage!.height)
        continue;

      final currentPixel = _decodedImage!.getPixel(p.x, p.y);

      // 2. TOLERANCE CHECK
      // We allow a small difference (threshold) to handle anti-aliasing or off-white pixels
      if (_isSimilar(currentPixel, startR, startG, startB, startA)) {
        _decodedImage!.setPixelRgba(p.x, p.y, newR, newG, newB, 255);

        queue.add(Point(p.x + 1, p.y));
        queue.add(Point(p.x - 1, p.y));
        queue.add(Point(p.x, p.y + 1));
        queue.add(Point(p.x, p.y - 1));
      }
    }
    _updateDisplayImage();
  }

  // Check if current pixel color is "close enough" to the start color
  bool _isSimilar(img.Pixel pixel, num r, num g, num b, num a) {
    const int threshold = 20; // Increase this if it's still not filling
    return (pixel.r - r).abs() < threshold &&
        (pixel.g - g).abs() < threshold &&
        (pixel.b - b).abs() < threshold &&
        (pixel.a - a).abs() < threshold;
  }

  bool _isBorder(img.Pixel pixel) {
    // If the pixel is dark (the outline), consider it a border
    // We also check alpha; if it's fully transparent, it's NOT a border
    return pixel.r < 60 && pixel.g < 60 && pixel.b < 60 && pixel.a > 100;
  }

  // Border detection: Checks if pixel is dark (black lines of the PNG)

  void _handleTap(TapDownDetails details, Size widgetSize) {
    if (_decodedImage == null) return;

    // Calculate the scale between the widget on screen and the actual image resolution
    double scaleX = _decodedImage!.width / widgetSize.width;
    double scaleY = _decodedImage!.height / widgetSize.height;

    int px = (details.localPosition.dx * scaleX).toInt();
    int py = (details.localPosition.dy * scaleY).toInt();

    // Check bounds before calling flood fill
    if (px >= 0 &&
        px < _decodedImage!.width &&
        py >= 0 &&
        py < _decodedImage!.height) {
      _floodFill(px, py, _selectedColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Flood Fill Painter")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // We use the constraints to ensure the tap matches the image
                        return GestureDetector(
                          onTapDown: (details) => _handleTap(
                            details,
                            Size(constraints.maxWidth, constraints.maxHeight),
                          ),
                          child: RawImage(
                            image: _displayImage,
                            fit: BoxFit.contain,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                _buildPalette(),
              ],
            ),
    );
  }

  Widget _buildPalette() {
    List<Color> colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.orange,
      Colors.purple,
      Colors.white,
    ];
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(vertical: 15),
      color: Colors.grey[200],
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: colors.length,
        itemBuilder: (context, i) => GestureDetector(
          onTap: () => setState(() => _selectedColor = colors[i]),
          child: Container(
            width: 50,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: colors[i],
              shape: BoxShape.circle,
              border: Border.all(
                color: _selectedColor == colors[i]
                    ? Colors.black
                    : Colors.white,
                width: 3,
              ),
            ),
            child: colors[i] == Colors.white
                ? const Icon(Icons.auto_fix_high, color: Colors.grey)
                : null,
          ),
        ),
      ),
    );
  }
}

class Point {
  final int x, y;
  Point(this.x, this.y);
}
