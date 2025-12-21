import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'score_page.dart';

class WordSearchPage extends StatefulWidget {
  final String category;
  const WordSearchPage({super.key, required this.category});

  @override
  State<WordSearchPage> createState() => _WordSearchPageState();
}

class _WordSearchPageState extends State<WordSearchPage> with TickerProviderStateMixin {
  List<dynamic> questions = [];
  Set<String> foundWords = {};
  List<List<String>> gridLetters = [];
  int gridSize = 15;
  List<Offset> selectedCells = [];
  List<Offset> _selectedCenters = [];
  bool isDragging = false;

  final GlobalKey _gridKey = GlobalKey();
  double _gridRenderSize = 0;
  Offset _gridTopLeftGlobal = Offset.zero;

  late AnimationController _pulseController;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _confettiController = ConfettiController(duration: const Duration(seconds: 1));
    _loadAndStart();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadAndStart() async {
    final fileName = widget.category.toLowerCase() + '.json';
    final data = await rootBundle.loadString('assets/$fileName');
    questions = List.from(json.decode(data));

    int longest = 0;
    for (var q in questions) {
      final a = q['answer'].toString().toUpperCase();
      longest = max(longest, a.length);
    }
    gridSize = max(8, longest + 2);
    _generateGrid();

    WidgetsBinding.instance.addPostFrameCallback((_) => _updateGridMetrics());
    setState(() {});
  }

  void _updateGridMetrics() {
    final box = _gridKey.currentContext?.findRenderObject();
    if (box is RenderBox) {
      _gridRenderSize = min(box.size.width, box.size.height);
      _gridTopLeftGlobal = box.localToGlobal(Offset.zero);
    }
  }

  void _generateGrid() {
    gridLetters = List.generate(gridSize, (_) => List.generate(gridSize, (_) => ''));
    final rand = Random();
    final directions = [
      [0, 1],
      [1, 0],
      [1, 1],
      [-1, 1],
      [0, -1],
      [-1, 0],
      [-1, -1],
      [1, -1],
    ];

    for (var q in questions) {
      final word = q['answer'].toString().toUpperCase();
      for (int attempt = 0; attempt < 200; attempt++) {
        final dir = directions[rand.nextInt(directions.length)];
        final dr = dir[0], dc = dir[1];
        final row = rand.nextInt(gridSize);
        final col = rand.nextInt(gridSize);

        bool ok = true;
        for (int i = 0; i < word.length; i++) {
          final r = row + dr * i;
          final c = col + dc * i;
          if (r < 0 || r >= gridSize || c < 0 || c >= gridSize) {
            ok = false;
            break;
          }
          if (gridLetters[r][c] != '' && gridLetters[r][c] != word[i]) {
            ok = false;
            break;
          }
        }
        if (!ok) continue;

        for (int i = 0; i < word.length; i++) {
          gridLetters[row + dr * i][col + dc * i] = word[i];
        }
        break;
      }
    }

    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (gridLetters[r][c] == '') {
          gridLetters[r][c] = letters[rand.nextInt(26)];
        }
      }
    }
  }

  Offset? _globalToCell(Offset globalPos) {
    final local = globalPos - _gridTopLeftGlobal;
    if (local.dx < 0 || local.dy < 0) return null;
    if (local.dx > _gridRenderSize || local.dy > _gridRenderSize) return null;
    final cellSize = _gridRenderSize / gridSize;
    final col = (local.dx / cellSize).floor();
    final row = (local.dy / cellSize).floor();
    if (col < 0 || col >= gridSize || row < 0 || row >= gridSize) return null;
    return Offset(col.toDouble(), row.toDouble());
  }

  Offset _cellCenterLocal(Offset cell) {
    final cellSize = _gridRenderSize / gridSize;
    return Offset((cell.dx + 0.5) * cellSize, (cell.dy + 0.5) * cellSize);
  }

  void _onPanStart(DragStartDetails d) {
    _updateGridMetrics();
    final cell = _globalToCell(d.globalPosition);
    if (cell != null) {
      setState(() {
        selectedCells = [cell];
        _selectedCenters = [_cellCenterLocal(cell)];
        isDragging = true;
      });
    }
  }

  void _onPanUpdate(DragUpdateDetails d) {
    final cell = _globalToCell(d.globalPosition);
    if (cell == null) return;
    final last = selectedCells.isEmpty ? null : selectedCells.last;
    if (last == null || last != cell) {
      setState(() {
        selectedCells.add(cell);
        _selectedCenters.add(_cellCenterLocal(cell));
      });
    }
  }

  void _onPanEnd(DragEndDetails d) => _finishSelection();

  void _finishSelection() {
    if (selectedCells.isEmpty) {
      setState(() {
        isDragging = false;
        _selectedCenters.clear();
      });
      return;
    }

    final buffer = StringBuffer();
    for (var cell in selectedCells) {
      buffer.write(gridLetters[cell.dy.toInt()][cell.dx.toInt()]);
    }
    final selectedWord = buffer.toString();
    String? match;
    for (var q in questions) {
      final answer = q['answer'].toString().toUpperCase();
      if (selectedWord == answer || selectedWord.split('').reversed.join() == answer) {
        match = answer;
        break;
      }
    }
    if (match != null && !foundWords.contains(match)) {
      _onWordFound(match);
    }

    setState(() {
      selectedCells.clear();
      _selectedCenters.clear();
      isDragging = false;
      if (foundWords.length == questions.length) _goToScorePage();
    });
  }

  void _onWordFound(String word) {
    foundWords.add(word);
    _confettiController.play();
    _pulseController.forward(from: 0);
    setState(() {});
  }

  void _goToScorePage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ScorePage(
          totalWords: questions.length,
          foundWords: foundWords.length,
          onRestart: _restartGame,
        ),
      ),
    );
  }

  void _restartGame() {
    foundWords.clear();
    _generateGrid();
    setState(() {});
  }

  bool _cellBelongsToFound(Offset cell) {
    for (var w in foundWords) {
      if (_cellsForWord(w).any((c) => c.dx == cell.dx && c.dy == cell.dy)) return true;
    }
    return false;
  }

  List<Offset> _cellsForWord(String word) {
    final w = word.toUpperCase();
    final dirs = [
      [0, 1],
      [1, 0],
      [1, 1],
      [-1, 1],
      [0, -1],
      [-1, 0],
      [-1, -1],
      [1, -1]
    ];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        for (var d in dirs) {
          final dr = d[0], dc = d[1];
          bool ok = true;
          for (int i = 0; i < w.length; i++) {
            final rr = r + dr * i, cc = c + dc * i;
            if (rr < 0 || rr >= gridSize || cc < 0 || cc >= gridSize || gridLetters[rr][cc] != w[i]) {
              ok = false;
              break;
            }
          }
          if (ok) {
            return [for (int i = 0; i < w.length; i++) Offset((c + dc * i).toDouble(), (r + dr * i).toDouble())];
          }
        }
      }
    }
    return [];
  }

  void _showHint() {
    final unfound = questions.where((q) => !foundWords.contains(q['answer'].toString().toUpperCase())).toList();
    if (unfound.isEmpty) return;
    final q = unfound[Random().nextInt(unfound.length)];
    final firstLetter = q['answer'].toString()[0].toUpperCase();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Hint: starts with '$firstLetter'"),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateGridMetrics());
    if (gridLetters.isEmpty || questions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          // Animated Gradient Background
          AnimatedContainer(
            duration: const Duration(seconds: 5),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blueAccent, Colors.cyanAccent, Colors.lightBlueAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                // Word list
                SizedBox(
                  height: 110,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: questions.map((q) {
                      final word = q['answer'].toString().toUpperCase();
                      final found = foundWords.contains(word);
                      return WordCard(word: word, question: q['question'].toString(), found: found);
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                // Grid
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: min(MediaQuery.of(context).size.width - 32, 400),
                      height: min(MediaQuery.of(context).size.width - 32, 400),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Container(
                              key: _gridKey,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
                                ],
                              ),
                              child: GestureDetector(
                                onPanStart: _onPanStart,
                                onPanUpdate: _onPanUpdate,
                                onPanEnd: _onPanEnd,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: GridView.builder(
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: gridSize * gridSize,
                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: gridSize,
                                      crossAxisSpacing: 4,
                                      mainAxisSpacing: 4,
                                    ),
                                    itemBuilder: (context, index) {
                                      final r = index ~/ gridSize;
                                      final c = index % gridSize;
                                      final cell = Offset(c.toDouble(), r.toDouble());
                                      final isSelected = selectedCells.contains(cell);
                                      final isFound = _cellBelongsToFound(cell);
                                      return GridCell(
                                        letter: gridLetters[r][c],
                                        isSelected: isSelected,
                                        isFound: isFound,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _SelectionLinePainter(_selectedCenters),))),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Hint button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Drag across letters to select a word.",
                          style: TextStyle(color: Colors.white, fontSize: 14)),
                      ElevatedButton.icon(
                        onPressed: _showHint,
                        icon: const Icon(Icons.lightbulb_outline),
                        label: const Text("Hint"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: ConfettiWidget(
        confettiController: _confettiController,
        blastDirection: -pi / 2,
        emissionFrequency: 0.05,
        numberOfParticles: 25,
        maxBlastForce: 30,
        minBlastForce: 10,
        shouldLoop: false,
        colors: const [Colors.green, Colors.blue, Colors.red, Colors.yellow],
      ),
    );
  }
}

// Word card widget
class WordCard extends StatelessWidget {
  final String word;
  final String question;
  final bool found;
  const WordCard({super.key, required this.word, required this.question, required this.found});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: found
            ? const LinearGradient(colors: [Colors.greenAccent, Colors.green])
            : LinearGradient(colors: [Colors.white, Colors.blue.shade100]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(2, 2))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(question,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: found ? Colors.white : Colors.blueGrey)),
          const SizedBox(height: 6),
          Text(word,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: found ? Colors.white : Colors.black87)),
        ],
      ),
    );
  }
}

// Grid cell widget
class GridCell extends StatelessWidget {
  final String letter;
  final bool isSelected;
  final bool isFound;

  const GridCell({super.key, required this.letter, this.isSelected = false, this.isFound = false});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1.0, end: isFound ? 1.1 : 1.0),
      duration: const Duration(milliseconds: 300),
      builder: (context, scale, _) {
        return Transform.scale(
          scale: scale,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: isFound
                  ? const LinearGradient(colors: [Colors.greenAccent, Colors.green])
                  : isSelected
                      ? const LinearGradient(colors: [Colors.lightBlueAccent, Colors.blueAccent])
                      : LinearGradient(colors: [Colors.grey.shade200, Colors.grey.shade300]),
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(1, 1))],
            ),
            child: Text(letter,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isFound || isSelected ? Colors.white : Colors.black87,
                )),
          ),
        );
      },
    );
  }
}

// Selection painter
class _SelectionLinePainter extends CustomPainter {
  final List<Offset> centers;
  _SelectionLinePainter(this.centers);

  @override
  void paint(Canvas canvas, Size size) {
    if (centers.isEmpty) return;
    final path = Path()..moveTo(centers.first.dx, centers.first.dy);
    for (int i = 1; i < centers.length; i++) {
      path.lineTo(centers[i].dx, centers[i].dy);
    }
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..color = Colors.blueAccent.withOpacity(0.15);
    final mainLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(colors: [Colors.cyanAccent, Colors.blueAccent])
          .createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, glow);
    canvas.drawPath(path, mainLine);
  }

  @override
  bool shouldRepaint(covariant _SelectionLinePainter oldDelegate) => oldDelegate.centers != centers;
}
