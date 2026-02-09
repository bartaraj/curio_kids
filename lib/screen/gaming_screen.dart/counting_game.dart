import 'package:flutter/material.dart';
import 'package:curiokids/model/number_data.dart';
import 'dart:math';

class AnimatedStar extends StatefulWidget {
  final Color color;
  final IconData icon;

  const AnimatedStar({super.key, required this.color, required this.icon});

  @override
  State<AnimatedStar> createState() => _AnimatedStarState();
}

class _AnimatedStarState extends State<AnimatedStar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(_controller);
  }

  void triggerAnimation() => _controller.forward(from: 0);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Icon(widget.icon, size: 48, color: widget.color),
    );
  }
}

// =======================================================

class CountingNumberGame extends StatefulWidget {
  const CountingNumberGame({super.key});

  @override
  State<CountingNumberGame> createState() => _CountingNumberGameState();
}

class _CountingNumberGameState extends State<CountingNumberGame> {
  late int _targetCount;
  late List<Number> _options;

  String _message = 'How many items do you see?';
  Color _messageColor = Colors.indigo;
  int _score = 0;
  bool _isCounting = false;

  late List<GlobalKey<_AnimatedStarState>> _starKeys;

  final List<String> _numberNames = [
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
  ];

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  void _startNewRound() {
    _targetCount = Random().nextInt(10) + 1;
    final target = allNumbers.firstWhere((n) => n.value == _targetCount);

    _starKeys = List.generate(
      _targetCount,
      (_) => GlobalKey<_AnimatedStarState>(),
    );

    _options = List.of(allNumbers)
      ..shuffle()
      ..removeWhere((n) => n.value == _targetCount);
    _options = _options.take(3).toList()
      ..add(target)
      ..shuffle();

    setState(() {
      _message = 'How many ${target.name}s do you see?';
      _messageColor = Colors.indigo;
      _isCounting = false;
    });
  }

  Future<void> _startCountingAnimation() async {
    if (_isCounting) return;
    _isCounting = true;

    setState(() {
      _message = 'Listen and count!';
      _messageColor = Colors.deepPurple;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    for (int i = 0; i < _targetCount; i++) {
      _starKeys[i].currentState?.triggerAnimation();
      debugPrint('TTS: ${_numberNames[i]}');
      await Future.delayed(const Duration(milliseconds: 600));
    }

    setState(() {
      _isCounting = false;
      _message = 'Which number is correct?';
      _messageColor = Colors.indigo;
    });
  }

  void _checkAnswer(int value) {
    if (_isCounting) return;

    if (value == _targetCount) {
      setState(() {
        _score++;
        _message = '🎉 Correct!';
        _messageColor = Colors.green;
      });
      Future.delayed(const Duration(seconds: 2), _startNewRound);
    } else {
      setState(() {
        _message = 'Oops! Let’s count again!';
        _messageColor = Colors.red;
      });
      Future.delayed(
        const Duration(milliseconds: 600),
        _startCountingAnimation,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = allNumbers.firstWhere((n) => n.value == _targetCount);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF1F7), Color(0xFFFFE4EC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                /// SCORE BAR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(
                      label: Text(
                        'Score $_score',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    const Icon(Icons.star, color: Colors.amber, size: 30),
                  ],
                ),

                const SizedBox(height: 12),

                /// MESSAGE CARD
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8),
                    ],
                  ),
                  child: Text(
                    _message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: _messageColor,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// COUNTING AREA
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 12),
                      ],
                    ),
                    child: Center(
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: List.generate(_targetCount, (i) {
                          return AnimatedStar(
                            key: _starKeys[i],
                            icon: target.visualIcon,
                            color: target.color,
                          );
                        }),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// COUNT BUTTON
                // ElevatedButton.icon(
                //   onPressed: _isCounting ? null : _startCountingAnimation,
                //   icon: const Icon(Icons.volume_up, size: 30),
                //   label: Text(
                //     _isCounting ? 'Counting...' : 'Count for me!',
                //     style: const TextStyle(fontSize: 22),
                //   ),
                //   style: ElevatedButton.styleFrom(
                //     backgroundColor: Colors.teal,
                //     padding: const EdgeInsets.symmetric(
                //       horizontal: 24,
                //       vertical: 14,
                //     ),
                //     shape: RoundedRectangleBorder(
                //       borderRadius: BorderRadius.circular(16),
                //     ),
                //   ),
                // ),
                const SizedBox(height: 20),

                /// ANSWER OPTIONS
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: _options.map((n) {
                    return SizedBox(
                      width: MediaQuery.of(context).size.width / 2.3,
                      child: ElevatedButton(
                        onPressed: _isCounting
                            ? null
                            : () => _checkAnswer(n.value),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: n.color,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          n.value.toString(),
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
