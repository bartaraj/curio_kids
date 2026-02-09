// lib/widget/character_runner.dart
import 'package:flutter/material.dart';

class CharacterRunner extends StatefulWidget {
  final String name;
  final Color color;
  final IconData icon;
  final double speed;
  final String spriteKey;

  const CharacterRunner({
    super.key,
    required this.name,
    required this.color,
    required this.icon,
    required this.speed,
    required this.spriteKey,
  });

  @override
  State<CharacterRunner> createState() => _CharacterRunnerState();
}

class _CharacterRunnerState extends State<CharacterRunner>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<int> _frameAnimation;
  int _currentFrameIndex = 0;

  // IMPORTANT: Ensure this matches the number of sprite frames you have (e.g., run_01, run_02, run_03)
  static const int _numberOfFrames = 3;

  String _getFrameAssetPath(int frameIndex) {
    // Path example: 'assets/images/character/user_run_01.png'
    final frameNumber = frameIndex + 1;
    return 'assets/images/character/${widget.spriteKey}_run_0${frameNumber}.png';
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500), // Initial guess duration
    );

    _frameAnimation =
        IntTween(
          begin: 0,
          end: _numberOfFrames - 1,
        ).animate(_animationController)..addListener(() {
          final newIndex = _frameAnimation.value;
          if (newIndex != _currentFrameIndex) {
            setState(() {
              _currentFrameIndex = newIndex;
            });
          }
        });

    _updateAnimationSpeed();
    _animationController.repeat();
  }

  @override
  void didUpdateWidget(covariant CharacterRunner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speed != widget.speed) {
      _updateAnimationSpeed();
    }
  }

  void _updateAnimationSpeed() {
    // Base duration for a run cycle at the default speed (5.0)
    const int baseDurationMs =
        800; // 800ms for one full cycle is a good, visible speed
    const double referenceSpeed = 5.0; // The starting speed

    // Calculate speed factor: (Slower Speed / Actual Speed) = Higher Factor (Slower Duration)
    final double speedFactor = referenceSpeed / widget.speed.clamp(1.0, 15.0);

    // Calculate new duration, clamped to prevent extreme speeds
    final int newDurationMs = (baseDurationMs * speedFactor)
        .clamp(150, 2000) // Minimum 150ms cycle, Maximum 2000ms
        .round();

    _animationController.duration = Duration(milliseconds: newDurationMs);

    if (widget.speed > 0) {
      if (!_animationController.isAnimating) {
        _animationController.repeat();
      }
    } else {
      _animationController.stop();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageWidget = Image.asset(
      _getFrameAssetPath(_currentFrameIndex),
      width: 350,
      height: 350,
      fit: BoxFit.contain,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              // BoxShadow(
              //   color: widget.color.withOpacity(0.5),
              //   blurRadius: 4,
              //   offset: const Offset(0, 3),
              // ),
            ],
          ),
          child: imageWidget,
        ),
        const SizedBox(height: 4),
        Text(
          '${widget.name} (${widget.speed.toStringAsFixed(1)}x)',
          style: TextStyle(
            color: widget.color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
