import 'package:flutter/material.dart';
import 'categories_page.dart';
import 'dart:math';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final List<Map<String, dynamic>> categories = [
    {"title": "Animals", "color": Colors.orange, "icon": Icons.pets},
    {"title": "Fruits", "color": Colors.redAccent, "icon": Icons.local_florist},
    {"title": "Science", "color": Colors.green, "icon": Icons.science},
    {"title": "Sports", "color": Colors.blueAccent, "icon": Icons.sports_soccer},
  ];

  late AnimationController _playBtnController;
  late AnimationController _floatingLettersController;
  final Random _random = Random();
  final List<Offset> _lettersOffset = [];

  @override
  void initState() {
    super.initState();

    // Pulsing Play Button (size + glow)
    _playBtnController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);

    // Floating letters
    _floatingLettersController =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat();

    // Random letter positions
    for (int i = 0; i < 20; i++) {
      _lettersOffset.add(Offset(_random.nextDouble(), _random.nextDouble()));
    }
  }

  @override
  void dispose() {
    _playBtnController.dispose();
    _floatingLettersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.lightBlueAccent, Colors.blueAccent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Floating letters
          AnimatedBuilder(
            animation: _floatingLettersController,
            builder: (context, child) {
              return CustomPaint(
                size: size,
                painter: FloatingLettersPainter(
                  lettersOffset: _lettersOffset,
                  animationValue: _floatingLettersController.value,
                ),
              );
            },
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),
                const Text(
                  "WORD QUIZ PUZZLE",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(2, 2))
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // ✅ Hero Play Button with glow + ripple effect
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _playBtnController,
                      builder: (context, child) {
                        double scale =
                            1 + 0.05 * sin(_playBtnController.value * 2 * pi);
                        double glow = 8 + 12 * _playBtnController.value;
                        return Transform.scale(
                          scale: scale,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const CategoriesPage()),
                                );
                              },
                              splashColor: Colors.white24,
                              highlightColor: Colors.white12,
                              child: Container(
                                width: 250,
                                height: 70,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Colors.purple,
                                      Colors.deepPurpleAccent
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.purpleAccent.withOpacity(0.6),
                                      blurRadius: glow,
                                      spreadRadius: 2,
                                    ),
                                    const BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 8,
                                        offset: Offset(0, 4))
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.play_arrow,
                                        size: 40, color: Colors.white),
                                    SizedBox(width: 10),
                                    Text(
                                      "PLAY NOW!",
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        shadows: [
                                          Shadow(
                                              color: Colors.black26,
                                              blurRadius: 4,
                                              offset: Offset(2, 2))
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const Text(
                  "Tap the big button to start !",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 20),
                ),

                const SizedBox(height: 30),

                // Daily Challenge Preview
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => CategoriesPage()));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Colors.pinkAccent, Colors.orangeAccent]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(2, 4))
                      ],
                    ),
                    child: Column(
                      children: const [
                        Text(
                          "🔥 Daily Challenge",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Find the hidden word: PLANET",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Categories Grid
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 3 / 2,
                    ),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CategoriesPage()),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: cat["color"],
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(2, 4))
                            ],
                          ),
                          child: Stack(
                            children: [
                              Center(
                                  child: Icon(cat["icon"],
                                      size: 48, color: Colors.white)),
                              Positioned(
                                bottom: 8,
                                left: 8,
                                right: 8,
                                child: Text(
                                  cat["title"],
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Floating letters painter
class FloatingLettersPainter extends CustomPainter {
  final List<Offset> lettersOffset;
  final double animationValue;

  FloatingLettersPainter(
      {required this.lettersOffset, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (int i = 0; i < lettersOffset.length; i++) {
      final dx = lettersOffset[i].dx * size.width +
          sin(animationValue * 2 * pi + i) * 10;
      final dy = lettersOffset[i].dy * size.height -
          (animationValue * size.height * 0.5) % size.height;
      final textPainter = TextPainter(
        text: TextSpan(
            text: letters[i % letters.length],
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            )),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(covariant FloatingLettersPainter oldDelegate) => true;
}
