import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:word_quiz_puzzle/home/page/home_page.dart';


class ScorePage extends StatefulWidget {
  final int totalWords;
  final int foundWords;
  final VoidCallback onRestart;

  const ScorePage({
    super.key,
    required this.totalWords,
    required this.foundWords,
    required this.onRestart,
  });

  @override
  State<ScorePage> createState() => _ScorePageState();
}

class _ScorePageState extends State<ScorePage> with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _scoreController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2))
          ..play();

    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  String getMessage() {
    double percentage = (widget.foundWords / widget.totalWords) * 100;
    if (percentage == 100) return "Perfect! 🎉";
    if (percentage >= 75) return "Great Job! 👍";
    if (percentage >= 50) return "Good Effort! 🙂";
    return "Keep Practicing! 💪";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.lightBlueAccent, Colors.blueAccent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Confetti effect
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              maxBlastForce: 20,
              minBlastForce: 5,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.3,
            ),
          ),

          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Colors.yellow,
                  size: 100,
                ),
                const SizedBox(height: 20),
                Text(
                  getMessage(),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(2, 2),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Animated Score
                AnimatedBuilder(
                  animation: _scoreController,
                  builder: (context, child) {
                    int animatedScore =
                        (widget.foundWords * _scoreController.value).toInt();
                    return Text(
                      "Words Found: $animatedScore / ${widget.totalWords}",
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 30),

                // Progress Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: LinearProgressIndicator(
                    value: widget.foundWords / widget.totalWords,
                    minHeight: 20,
                    backgroundColor: Colors.white30,
                    color: Colors.yellow.shade700,
                  ),
                ),
                const SizedBox(height: 40),

                // Buttons
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const HomePage()), // replace with your home page
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade700,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  child: const Text("Home"),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: widget.onRestart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  child: const Text("Play Again"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
