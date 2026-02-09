// lib/screen/reward_animation_widget.dart

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class RewardAnimationWidget extends StatelessWidget {
  const RewardAnimationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      // Use Material to block underlying taps
      color: Colors.black.withOpacity(0.1), // Dim the background slightly
      child: Center(
        // IMPORTANT: Replace 'assets/lottie/confetti.json' with your Lottie file path
        child: Lottie.asset(
          'assets/lottie/Confetti.json',
          width: 300,
          height: 300,
          repeat: false, // Ensure it plays only once
        ),
      ),
    );
  }
}
